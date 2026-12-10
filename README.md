# iFixRuntimeLogger (diagnostic source)

This project builds an arm64 iOS diagnostic tweak with Theos. It logs selected file paths containing `HeroSkin` or `.bytes`, plus basic `open`/`read`/`fopen`/`fread` activity. It does **not** dump file contents, decryption buffers, authentication keys, tokens, or network responses.

## Build from Windows using GitHub Actions

1. Upload the contents of this folder to the root of your GitHub repository. Make sure the hidden `.github/workflows/build.yml` file is included.
2. Open the repository's **Actions** tab.
3. Select **Build iOS diagnostic dylib** and choose **Run workflow** (or push a commit to `main`).
4. When the run succeeds, open the run summary and download the artifact named `iFixRuntimeLogger-arm64-dylib`.

The workflow installs Theos and the iOS SDK directly into separate directories. It does not use the third-party Theos setup action that previously failed while moving the SDK directory.

## Important limitations

- A successful compile only confirms that the dylib was built; it does not confirm compatibility with a specific game build, successful injection, or operation on-device.
- This logger only observes calls routed through the imported functions it hooks. Direct syscalls, memory-mapped I/O, custom readers, or statically linked routines may not appear.
- A dylib placed in an IPA does not load automatically. Loading requires a compatible, authorized injection and signing workflow.
- This project is for file-I/O diagnostics only, not for extracting iFix authentication secrets or bypassing game protections.

## Local build

On macOS with Xcode command-line tools and Homebrew:

```sh
brew install ldid
export THEOS="$HOME/theos"
git clone --recursive https://github.com/theos/theos.git "$THEOS"
mkdir -p "$THEOS/sdks"
git clone https://github.com/theos/sdks.git "$THEOS/sdks"
make
```
