# Artifacts

Single source of truth for shipped files.
Rule: never register an artifact you did not hash yourself.

## Local build outputs (this session)

| Artifact | File | Version | Size | SHA256 | Built by | Verified |
|---|---|---|---|---|---|---|
| (none hashed yet) | — | 2.0.0 | — | — | — | — |

The QA commit ships source only (tests + CI wiring); there are no new binary
artifacts to register.

## Published delivery record

| Artifact set | Location | Version | Registered |
|---|---|---|---|
| All-platform release (19 assets: Android APK/AAB, iOS unsigned IPA, Windows Setup/Portable/zip, macOS arm64/x64 DMG + zips, Linux AppImage/deb/tar, Web zip, extension zips, Source zip, SHA256SUMS, All-Platform-Builds zip) | GitHub Release `native-48299815853-1` | 2.0.0 | Not hashed locally in this session -> HASH PENDING (verify with the release's SHA256SUMS.txt) |

Do not silently rebuild: new bytes = new hash = new registry line.
