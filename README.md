# iFixRuntimeLogger (source scaffold)

A diagnostic scaffold for observing file-open/read activity involving paths containing `HeroSkin` or `.bytes`.

## Important status

This archive is a **source scaffold**, not a compiled or verified iOS dylib. `fishhook.c` is deliberately a placeholder that returns an error; replace it with the upstream Facebook fishhook implementation before attempting a build. Therefore this archive will not install working hooks as-is.

## Build environment

Use a macOS build environment with Xcode/iOS SDK and Theos configured, then build with `make`. Windows alone does not provide Apple's iOS SDK or Xcode toolchain. A macOS GitHub Actions runner can be used for builds after the dependency is supplied.

## Scope

The intended logger reports matching file paths and read sizes only. It does not dump file contents, decrypted buffers, authentication keys, tokens, or network responses. Some I/O paths (memory mapping, direct syscalls, custom readers) will not be observed by these hooks.
