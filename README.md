# iFixRuntimeLogger

Diagnostic iOS tweak source for recording file-open/read metadata for paths containing `HeroSkin` or `.bytes`.

## Log destination

The injected process writes to its own app sandbox:

`Documents/iFixRuntimeLogger.log`

The absolute path is resolved at runtime using `NSHomeDirectory()`. The logger records file paths, file descriptors, flags, and read sizes only. It does not dump file contents, decrypted buffers, authentication keys, tokens, or network payloads.

## Build

The GitHub Actions workflow builds an arm64 iOS dylib on a macOS runner and uploads it as an artifact. A successful workflow run is required before an artifact exists.

## Important limitations

- The logger only observes calls routed through the hooked imported `open`, `read`, `fopen`, `fread`, and `close` symbols.
- Direct syscalls, memory-mapped I/O, custom readers, or statically linked I/O may not be visible.
- The log is in the target app's private sandbox. It is not automatically visible in the iOS Files app. Access depends on the app's file-sharing configuration or an authorized device file-access method.
- This source has not been compiled or tested on a physical iPhone in this environment.
