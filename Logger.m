#import <Foundation/Foundation.h>
#import <dlfcn.h>
#import <fcntl.h>
#import <unistd.h>
#import <stdio.h>
#import <string.h>
#import <stdarg.h>
#import <pthread.h>
#import "fishhook.h"

static int (*orig_open)(const char *, int, ...);
static ssize_t (*orig_read)(int, void *, size_t);
static FILE *(*orig_fopen)(const char *, const char *);
static size_t (*orig_fread)(void *, size_t, size_t, FILE *);
static int (*orig_close)(int);

static int g_log_fd = -1;
static pthread_mutex_t g_log_lock = PTHREAD_MUTEX_INITIALIZER;
static NSMutableSet<NSNumber *> *g_tracked_fds;

static BOOL interesting_path(const char *path) {
    if (!path) return NO;
    return strstr(path, "HeroSkin") != NULL || strstr(path, ".bytes") != NULL;
}

static BOOL is_tracked_fd(int fd) {
    @synchronized (g_tracked_fds) {
        return [g_tracked_fds containsObject:@(fd)];
    }
}

static void track_fd(int fd) {
    if (fd < 0 || !g_tracked_fds) return;
    @synchronized (g_tracked_fds) {
        [g_tracked_fds addObject:@(fd)];
    }
}

static void untrack_fd(int fd) {
    if (!g_tracked_fds) return;
    @synchronized (g_tracked_fds) {
        [g_tracked_fds removeObject:@(fd)];
    }
}

// Writes only diagnostic metadata to the target app's Documents directory.
static void write_log(NSString *message) {
    if (g_log_fd < 0 || !message) return;

    NSString *line = [message stringByAppendingString:@"\n"];
    NSData *data = [line dataUsingEncoding:NSUTF8StringEncoding];
    if (!data.length) return;

    pthread_mutex_lock(&g_log_lock);
    const uint8_t *bytes = (const uint8_t *)data.bytes;
    size_t remaining = data.length;
    while (remaining > 0) {
        ssize_t written = write(g_log_fd, bytes, remaining);
        if (written <= 0) break;
        bytes += written;
        remaining -= (size_t)written;
    }
    pthread_mutex_unlock(&g_log_lock);
}

static int hooked_open(const char *path, int flags, ...) {
    int fd;
    if (flags & O_CREAT) {
        va_list args;
        va_start(args, flags);
        int mode = va_arg(args, int);
        va_end(args);
        fd = orig_open(path, flags, mode);
    } else {
        fd = orig_open(path, flags);
    }

    if (interesting_path(path)) {
        track_fd(fd);
        write_log([NSString stringWithFormat:@"[open] path=%s fd=%d flags=0x%x",
                   path, fd, flags]);
    }
    return fd;
}

static ssize_t hooked_read(int fd, void *buffer, size_t requested) {
    ssize_t result = orig_read(fd, buffer, requested);
    if (result >= 0 && is_tracked_fd(fd)) {
        write_log([NSString stringWithFormat:@"[read] fd=%d requested=%zu returned=%zd",
                   fd, requested, result]);
    }
    return result;
}

static FILE *hooked_fopen(const char *path, const char *mode) {
    FILE *file = orig_fopen(path, mode);
    if (file && interesting_path(path)) {
        int fd = fileno(file);
        track_fd(fd);
        write_log([NSString stringWithFormat:@"[fopen] path=%s mode=%s fd=%d",
                   path, mode ? mode : "", fd]);
    }
    return file;
}

static size_t hooked_fread(void *ptr, size_t size, size_t count, FILE *file) {
    size_t result = orig_fread(ptr, size, count, file);
    if (file && is_tracked_fd(fileno(file))) {
        write_log([NSString stringWithFormat:@"[fread] fd=%d size=%zu count=%zu returned_items=%zu",
                   fileno(file), size, count, result]);
    }
    return result;
}

static int hooked_close(int fd) {
    int result = orig_close(fd);
    untrack_fd(fd);
    return result;
}

__attribute__((constructor)) static void logger_init(void) {
    @autoreleasepool {
        g_tracked_fds = [[NSMutableSet alloc] init];

        struct rebinding bindings[] = {
            {"open",   (void *)hooked_open,  (void **)&orig_open},
            {"read",   (void *)hooked_read,  (void **)&orig_read},
            {"fopen",  (void *)hooked_fopen, (void **)&orig_fopen},
            {"fread",  (void *)hooked_fread, (void **)&orig_fread},
            {"close",  (void *)hooked_close, (void **)&orig_close}
        };
        rebind_symbols(bindings, sizeof(bindings) / sizeof(bindings[0]));

        NSString *documents = [NSHomeDirectory() stringByAppendingPathComponent:@"Documents"];
        NSError *directoryError = nil;
        [[NSFileManager defaultManager] createDirectoryAtPath:documents
                                  withIntermediateDirectories:YES
                                                   attributes:nil
                                                        error:&directoryError];

        NSString *logPath = [documents stringByAppendingPathComponent:@"iFixRuntimeLogger.log"];
        if (orig_open) {
            g_log_fd = orig_open(logPath.fileSystemRepresentation,
                                 O_WRONLY | O_CREAT | O_APPEND, 0644);
        }

        if (g_log_fd >= 0) {
            write_log(@"\n[iFixRuntimeLogger] initialized");
            write_log([NSString stringWithFormat:@"[iFixRuntimeLogger] log_path=%@", logPath]);
        }
    }
}
