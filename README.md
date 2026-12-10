# iFixRuntimeLogger — iOS diagnostic build

This repository contains a limited diagnostic tweak scaffold. It logs matching `HeroSkin` / `.bytes` file paths and basic read-size metadata. It does **not** dump file contents, decrypted buffers, authentication keys, tokens, or network responses.

## Build from Windows using GitHub Actions

1. Upload the project files to the root of your GitHub repository. Keep the `.github/workflows/build.yml` folder; GitHub must see the workflow at that exact path.
2. Open the repository's **Actions** tab.
3. Select **Build iOS diagnostic dylib**.
4. Click **Run workflow** and confirm **Run workflow**.
5. Wait for the run to finish with a green check.
6. Open the completed run, scroll to **Artifacts**, and download `iFixRuntimeLogger-arm64-dylib`.

A push to the `main` branch also starts a build automatically.

## Build details

The workflow uses a macOS GitHub-hosted runner and Theos to compile an arm64 iOS tweak. It downloads the upstream Facebook fishhook source during the workflow run, so the repository's local `fishhook.c` and `fishhook.h` are replaced in the runner only. The workflow artifact is the compiled dylib; this repository itself does not contain a prebuilt binary.

## Important limitations

- A successful compile does not prove that the tweak loads in a particular app or works with ESign. Runtime injection, signing, and compatibility must be tested separately.
- This is an arm64 diagnostic build, not a universal binary.
- The hooks only observe calls that pass through the imported `open`, `read`, `fopen`, and `fread` symbols. Memory-mapped I/O, direct syscalls, and custom readers may not appear.
- The logger is not designed to recover or expose iFix authentication secrets.
