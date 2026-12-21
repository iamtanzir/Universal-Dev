#!/usr/bin/env bash
# Build the Tauri 2.0 desktop shell for one Rust target and collect release
# assets under release/native-desktop/.
#
# Usage: build-tauri.sh <rust-target>
#
# Run on the matching OS with Rust and Tauri system prerequisites installed
# (the CI sandbox provisions them). Apple targets still need macOS *somewhere*
# for .dmg and for signed/notarized installs; that is the sandboxed macOS
# runner, never your own machine.
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT="$PWD"
TARGET="${1:?usage: build-tauri.sh <rust-target>}"
OUT="$ROOT/release/native-desktop"
VERSION="$(tr -d '[:space:]' < "$ROOT/VERSION" 2>/dev/null || echo 0.0.0)"
mkdir -p "$OUT"

# Tauri signs/notarizes macOS builds only when these are set; empty values
# must be unset, or the bundler treats them as an empty identity.
for v in APPLE_CERTIFICATE APPLE_CERTIFICATE_PASSWORD APPLE_SIGNING_IDENTITY \
         APPLE_ID APPLE_PASSWORD APPLE_TEAM_ID; do
  [ -n "${!v:-}" ] || unset "$v"
done

cd desktop
npm install --no-audit --no-fund

case "$TARGET" in
  *windows*)          BUNDLES=(--bundles nsis) ;;
  *apple-darwin*)     BUNDLES=(--bundles app,dmg) ;;
  *linux*)            BUNDLES=(--bundles appimage,deb) ;;
  *)                  BUNDLES=() ;;
esac

# linuxdeploy's AppImage needs this where FUSE is unavailable.
export APPIMAGE_EXTRACT_AND_RUN="${APPIMAGE_EXTRACT_AND_RUN:-1}"

# Retry: bundle tooling downloads (NSIS, linuxdeploy, AppRun) intermittently
# fail with HTTP 504 / download errors on GitHub runners.
for attempt in 1 2 3; do
  if npx tauri build --target "$TARGET" "${BUNDLES[@]}"; then
    break
  fi
  echo "tauri build attempt $attempt failed (transient download?); retrying in 20s"
  sleep 20
  if [ "$attempt" = 3 ]; then
    echo "tauri build failed after 3 attempts" >&2
    exit 1
  fi
done

BUILD="$PWD/src-tauri/target/$TARGET/release"

case "$TARGET" in
  x86_64-pc-windows-msvc)
    cp "$BUILD"/bundle/nsis/*.exe "$OUT/UniversalDev-Setup-v$VERSION.exe"
    cp "$BUILD/universal-dev.exe" "$OUT/UniversalDev-Portable-v$VERSION.exe"

    if [ -n "${WINDOWS_CERT_THUMBPRINT:-}" ]; then
      SIGNTOOL="$(ls "/c/Program Files (x86)/Windows Kits/10/bin/"*/x64/signtool.exe | sort -V | tail -n1)"
      for exe in "$OUT/UniversalDev-Portable-v$VERSION.exe" "$OUT/UniversalDev-Setup-v$VERSION.exe"; do
        "$SIGNTOOL" sign //sha1 "$WINDOWS_CERT_THUMBPRINT" //fd sha256 \
          //tr http://timestamp.digicert.com //td sha256 "$exe"
      done
    fi

    # Git Bash rewrites POSIX paths into the PowerShell command; pass native
    # Windows paths explicitly with cygpath.
    EXE_WIN="$(cygpath -w "$BUILD/universal-dev.exe")"
    ZIP_WIN="$(cygpath -w "$OUT/UniversalDev-Windows-x64-v$VERSION.zip")"
    powershell -NoProfile -Command \
      "Compress-Archive -Path '$EXE_WIN' -DestinationPath '$ZIP_WIN' -Force"
    ;;

  aarch64-apple-darwin|x86_64-apple-darwin)
    if [ "$TARGET" = aarch64-apple-darwin ]; then ARCH=arm64; LABEL=AppleSilicon; else ARCH=x64; LABEL=Intel; fi
    cp "$BUILD"/bundle/dmg/*.dmg "$OUT/UniversalDev-macOS-$ARCH-v$VERSION.dmg"
    # ditto handles the space in "Universal Dev.app" correctly (zip splits it).
    ditto -c -k --sequesterRsrc --keepParent \
      "$BUILD/bundle/macos/Universal Dev.app" "$OUT/UniversalDev-macOS-$LABEL-v$VERSION.zip"
    ;;

  x86_64-unknown-linux-gnu)
    cp "$BUILD"/bundle/appimage/*.AppImage "$OUT/UniversalDev-Linux-x86_64-v$VERSION.AppImage"
    cp "$BUILD"/bundle/deb/*.deb "$OUT/UniversalDev-Linux-amd64-v$VERSION.deb"
    ( cd "$BUILD" && tar czf "$OUT/UniversalDev-Linux-x64-v$VERSION.tar.gz" universal-dev )
    ;;

  *)
    echo "Unsupported target: $TARGET" >&2
    exit 2
    ;;
esac

echo "Release assets in $OUT:"
ls -lh "$OUT"
