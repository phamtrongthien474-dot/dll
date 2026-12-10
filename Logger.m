#import <Foundation/Foundation.h>
#import <dlfcn.h>
#import <fcntl.h>
#import <unistd.h>
#import <stdio.h>
#import <string.h>
#import <stdarg.h>
#import "fishhook.h"

static int (*orig_open)(const char *, int, ...);
static ssize_t (*orig_read)(int, void *, size_t);
static FILE *(*orig_fopen)(const char *, const char *);
static size_t (*orig_fread)(void *, size_t, size_t, FILE *);

static BOOL interesting(const char *p) {
    if (!p) return NO;
    return (strstr(p, "HeroSkin") != NULL || strstr(p, ".bytes") != NULL);
}
static void logPath(const char *tag, const char *p) {
    if (interesting(p)) NSLog(@"[iFixRuntimeLogger] %s path=%s", tag, p);
}
static int hooked_open(const char *p, int flags, ...) {
    int fd;
    if (flags & O_CREAT) {
        va_list ap; va_start(ap, flags); int mode = va_arg(ap, int); va_end(ap);
        fd = orig_open(p, flags, mode);
    } else fd = orig_open(p, flags);
    logPath("open", p);
    if (interesting(p)) NSLog(@"[iFixRuntimeLogger] open fd=%d", fd);
    return fd;
}
static ssize_t hooked_read(int fd, void *buf, size_t n) {
    ssize_t r = orig_read(fd, buf, n);
    if (r > 0) NSLog(@"[iFixRuntimeLogger] read fd=%d requested=%zu returned=%zd", fd, n, r);
    return r;
}
static FILE *hooked_fopen(const char *p, const char *m) {
    FILE *f = orig_fopen(p, m); logPath("fopen", p);
    if (interesting(p)) NSLog(@"[iFixRuntimeLogger] fopen handle=%p", f);
    return f;
}
static size_t hooked_fread(void *ptr, size_t size, size_t count, FILE *f) {
    size_t r = orig_fread(ptr, size, count, f);
    if (r) NSLog(@"[iFixRuntimeLogger] fread size=%zu count=%zu returned_items=%zu", size, count, r);
    return r;
}
__attribute__((constructor)) static void logger_init(void) {
    @autoreleasepool {
        struct rebinding b[] = {
            {"open", (void *)hooked_open, (void **)&orig_open},
            {"read", (void *)hooked_read, (void **)&orig_read},
            {"fopen", (void *)hooked_fopen, (void **)&orig_fopen},
            {"fread", (void *)hooked_fread, (void **)&orig_fread}
        };
        rebind_symbols(b, sizeof(b)/sizeof(b[0]));
        NSLog(@"[iFixRuntimeLogger] initialized");
    }
}
