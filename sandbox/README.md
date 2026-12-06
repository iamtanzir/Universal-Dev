# Sandbox

Every Universal Dev build runs in an isolated sandbox. Nothing touches your host except the
final artifacts in `dist/`. **No web app** is ever built. **No Apple OS is required on your
machine** — Apple targets run in a sandboxed **macOS** runner.

## Two sandboxes

### A. Docker (Linux native + Android + Linux apps) — works on any OS

```powershell
$env:PROJECT_DIR = "C:\path\to\your\flutter\project"   # omit -> sample template
docker compose -f sandbox/docker-compose.yml build native-linux
docker compose -f sandbox/docker-compose.yml run --rm native-linux
```

The `Dockerfile` provisions Flutter + Android SDK/NDK + JDK + GTK automatically (**toolchain bypass**).

### B. CI sandbox (recommended) — full coverage incl. Apple, no local Mac

`.github/workflows/native.yml` spawns one isolated runner per platform:
`ubuntu-latest`, `windows-latest`, `macos-latest`. No web job. No extension job.

```powershell
git push origin main
```

Artifacts are uploaded and bundled. You don't need a Mac.

## Apple targets on a Linux host

`.ipa` and `.dmg` need Apple's `xcodebuild`/`codesign`, which exist **only on macOS**.
"No Apple OS on your machine" = Universal Dev provisions macOS in a sandbox
(GitHub Actions `macos-latest` runner, or a remote/cloud macOS builder, or a macOS VM image
you already own — but **not** something Universal Dev can synthesize from nothing on Linux).

- **Unsigned `.ipa`** can be produced and later signed; it still needs macOS to build.
- **Signed installs** need an Apple Developer cert; that's Apple, not Universal Dev.
- **Android / Windows / Linux** need no Apple tooling at all and build locally in the Linux sandbox.

## Toolchain bypass

You should never have to install Xcode, Android SDK/NDK, Visual Studio, CMake, Gradle, JDK,
Flutter, CocoaPods, or GTK by hand. The sandbox image + CI provision everything.

## Safety

Sandboxed, read-only app source mounted in, only `dist/` written out. No secrets baked into
images. Signing keys passed as CI secrets, never committed.
