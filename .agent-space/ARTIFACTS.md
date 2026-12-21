# Artifacts

Single source of truth for shipped files.
Rule: never register an artifact you did not hash yourself.

## Release v2.0.0 - locally hashed and verified

Built by `release.yml` on tag `v2.0.0` (run #22, commit 7028a96).
Each hash below was computed locally and **matched** the release's
`SHA256SUMS.txt` entry.

| Artifact | File | Version | Size (bytes) | SHA256 | Verified |
|---|---|---|---|---|---|
| Windows installer | `UniversalDev-Setup-v2.0.0.exe` | 2.0.0 | 1561145 | `1A8406E628CB699CBF32EDA92EBE47B1CE37E87BD83709D6972D62F3C23E585D` | hash MATCH + CI |
| Windows portable | `UniversalDev-Portable-v2.0.0.exe` | 2.0.0 | 6195712 | `12B205CE8E80AD2B997655C4CDCC0E2A1C7C7CE37641D6B7791584117D0D2A7B` | hash MATCH + CI |
| Windows zip | `UniversalDev-Windows-x64-v2.0.0.zip` | 2.0.0 | 1994580 | `C725A90989225C5453BD31D805C5ABA9C9942415A69D78E60BF36B610AC1FFF3` | hash MATCH + CI |
| macOS Apple Silicon | `UniversalDev-macOS-arm64-v2.0.0.dmg` | 2.0.0 | 2064270 | `A106A996CA86D12297BB053FF51D0AFA0B04596BA33EBCD90E21693E37645621` | hash MATCH + CI |
| macOS Intel | `UniversalDev-macOS-x64-v2.0.0.dmg` | 2.0.0 | 2157926 | `3E9005A6E3A93D58DFF8FCEDFCB7BE30133A29A45C1B24E8B47333F66C642705` | hash MATCH + CI |
| Linux deb | `UniversalDev-Linux-amd64-v2.0.0.deb` | 2.0.0 | 1943868 | `E6CE4D7188B5F69D2DBFBFE63991789661DCB28545018D3F33D6F38A07D4924F` | hash MATCH + CI |
| iOS unsigned | `UniversalDev-iOS-unsigned.ipa` | 2.0.0 | 6283945 | `FC6A52AD8C1FA6B410103C1B703F32EAFCDA58CBB9105BD85FEB30A91F8AD71F` | hash MATCH + CI |
| Web build | `UniversalDev-Web.zip` | 2.0.0 | 13937493 | `529B4E2751474CFB098E73599542F224775B41247256FE3515461D24FD4A1AC5` | hash MATCH + CI |
| Extension Chromium | `ud-chromium.zip` | 2.0.0 | 14713 | `7D25B63405F6C45B0D86B1A7EAC07FFA2BC27CF974EA4D13BC23B4985D0F4A3E` | hash MATCH + CI |
| Extension Firefox | `ud-firefox.zip` | 2.0.0 | 14774 | `B995F00781B2CA896E2A551A5CBE1504B8C23FD7E39506C316E9A23B8D80860B` | hash MATCH + CI |

## Release v2.0.0 - pending local hash

Not downloaded/hashed in this session; hashes exist in the release's
`SHA256SUMS.txt` (17 entries) but are not independently re-hashed here:

- `UniversalDev-Linux-x86_64-v2.0.0.AppImage` (76.7 MB)
- `UniversalDev-Linux-x64-v2.0.0.tar.gz`
- `UniversalDev-macOS-AppleSilicon-v2.0.0.zip`
- `UniversalDev-macOS-Intel-v2.0.0.zip`
- `UniversalDev-Android.apk` / `UniversalDev-Android.aab`
- `UniversalDev-Source.zip`
- `UniversalDev-All-Platform-Builds.zip` (183.3 MB)

Do not silently rebuild: new bytes = new hash = new registry line.
Release: https://github.com/iamtanzir/Universal-Dev/releases/tag/v2.0.0
