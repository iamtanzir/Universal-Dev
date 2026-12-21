# Release pipeline

`.github/workflows/release.yml` builds every platform and (on tags / manual
dispatch) publishes a GitHub Release.

## Triggers

| Event | What happens |
|---|---|
| push to `main` | all jobs build; the combined bundle is uploaded as a workflow artifact |
| push tag `v*` | same, plus a GitHub Release named after the tag |
| `workflow_dispatch` | same, plus a Release tagged `native-<run_id>-<attempt>` |

## Jobs

```
core ──┬── android ──┐
       ├── ios ──────┤
       └── desktop ──┴── publish
           (Windows / macOS both arches in ONE job / Linux)
```

- **core** (ubuntu): builds and runs the C/C++ sample, runs `flutter analyze`
  and `flutter test`, builds the web app, zips web + source.
- **android** (ubuntu): native `.apk` + `.aab` (release keystore if the secret
  exists, otherwise debug signing).
- **ios** (macOS): signed `.ipa` + `.xcarchive.zip` when the iOS secrets exist,
  otherwise an unsigned `.ipa`.
- **desktop** (matrix): Tauri 2.0 builds.
  - Windows: `UniversalDev-Setup-v<version>.exe`, `UniversalDev-Portable-v<version>.exe`, `UniversalDev-Windows-x64-v<version>.zip`
  - macOS: both architectures in **one** job (two sequential builds) →
    `UniversalDev-macOS-arm64-v<version>.dmg`, `UniversalDev-macOS-x64-v<version>.dmg` (+ `.zip`)
  - Linux: `UniversalDev-Linux-x86_64-v<version>.AppImage`, `.deb`, `.tar.gz`
- **publish** (ubuntu): flattens artifacts, writes `SHA256SUMS.txt`, builds
  `UniversalDev-All-Platform-Builds.zip`, uploads it, and creates the Release.

## Release assets

```
UniversalDev-Android.apk
UniversalDev-Android.aab
UniversalDev-iOS.ipa | UniversalDev-iOS-unsigned.ipa
UniversalDev-iOS.xcarchive.zip
UniversalDev-Setup-v<version>.exe
UniversalDev-Portable-v<version>.exe
UniversalDev-Windows-x64-v<version>.zip
UniversalDev-macOS-arm64-v<version>.dmg
UniversalDev-macOS-x64-v<version>.dmg
UniversalDev-macOS-AppleSilicon-v<version>.zip
UniversalDev-macOS-Intel-v<version>.zip
UniversalDev-Linux-x86_64-v<version>.AppImage
UniversalDev-Linux-amd64-v<version>.deb
UniversalDev-Linux-x64-v<version>.tar.gz
UniversalDev-Web.zip
UniversalDev-Source.zip
SHA256SUMS.txt
UniversalDev-All-Platform-Builds.zip
```

## Cutting a release

```bash
git tag v2.0.0
git push origin v2.0.0
```

CI does the rest. Watch it at
https://github.com/iamtanzir/Universal-Dev/actions

## Signing secrets

See [APPLE_SIGNING.md](APPLE_SIGNING.md). Without secrets you still get
**unsigned** artifacts. Signed/notarized Apple and signed Windows installers
appear only when the secrets are configured.

## Notes and limits

- macOS runners are the scarce pool: the desktop matrix runs **both macOS
  architectures in one job** to stay within the safe concurrent limit.
- Apple targets run on the sandboxed `macos-latest` runner; you never need
  Apple OS on your own machine.
- `NOT web-only`: web output ships **alongside** every native artifact.
- Checksums: verify with `sha256sum -c SHA256SUMS.txt`.
