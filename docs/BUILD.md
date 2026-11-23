# Build guide — প্রতিটা প্ল্যাটফর্ম

## ০. এক নজরে

| Target | আউটপুট | Build host | যা লাগে |
|---|---|---|---|
| Android | `UniversalDev-android.apk` / `.aab` | Windows ✅ · Linux · macOS | Android SDK ✅ · JDK 17 ✅ |
| Windows | `UniversalDev-windows-x64.zip` (ভেতরে `.exe`) | Windows | MSVC Build Tools ⚠️ |
| Web (PWA) | `UniversalDev-web.zip` | যেকোনো OS | কিছুই না |
| Linux | `UniversalDev-linux-x64.tar.gz` | Linux | `libgtk-3-dev`, `clang`, `cmake`, `ninja` |
| macOS | `UniversalDev-macos.dmg` | **macOS** | Xcode |
| iOS | `UniversalDev-ios.ipa` | **macOS** | Xcode + Apple Developer |
| Chrome/Edge/Brave/Opera | `ud-chromium.zip` | যেকোনো OS | কিছুই না |
| Firefox | `ud-firefox.zip` | যেকোনো OS | কিছুই না |
| Safari | `.app` extension | **macOS** | Xcode |

**নিয়ম:** Apple-এর target (`.ipa`, `.dmg`, Safari extension) শুধু macOS-এ তৈরি হয়।
বাকি সব Windows থেকেই বানানো যায়।

---

## ১. একবারের সেটআপ (Windows)

### ১.১ Flutter PATH-এ

```powershell
$env:Path = "C:\Users\User\flutter\bin;" + $env:Path
flutter doctor -v
```

স্থায়ীভাবে রাখতে:

```powershell
[Environment]::SetEnvironmentVariable(
  "Path",
  [Environment]::GetEnvironmentVariable("Path","User") + ";C:\Users\User\flutter\bin",
  "User")
```

### ১.২ Android SDK

```powershell
[Environment]::SetEnvironmentVariable(
  "ANDROID_HOME", "$env:LOCALAPPDATA\Android\Sdk", "User")
```

যাচাই:

```powershell
flutter doctor --android-licenses
adb devices
```

### ১.৩ MSVC Build Tools (শুধু Windows `.exe`-এর জন্য)

Admin PowerShell-এ:

```powershell
winget install Microsoft.VisualStudio.2022.BuildTools `
  --override "--quiet --wait --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended"
```

~3-5 GB, 10-20 মিনিট। এরপর **নতুন** টার্মিনাল খুলে `flutter doctor` — "Visual Studio - develop Windows apps" ✅ দেখাবে।

---

## ২. Build

### সব একসাথে (এই মেশিনে সম্ভব যা)

```powershell
pwsh -File tool\build.ps1
```

### একটা একটা

```powershell
pwsh -File tool\build.ps1 -Target apk
pwsh -File tool\build.ps1 -Target aab
pwsh -File tool\build.ps1 -Target exe
pwsh -File tool\build.ps1 -Target web
pwsh -File tool\build.ps1 -Target extension
```

### হাতে (Flutter CLI)

```powershell
cd app
flutter build apk --release              # এক ফাইল, সব ডিভাইস
flutter build apk --split-per-abi        # ABI অনুযায়ী ছোট ছোট
flutter build appbundle --release        # Play Store
flutter build windows --release
flutter build web --release --pwa-strategy offline-first
flutter build linux --release            # Linux host-এ
flutter build macos --release            # macOS host-এ
flutter build ipa --release              # macOS + signing
```

### Extension

```powershell
pwsh -File extension\build.ps1
# → dist\extension\ud-chromium.zip, ud-firefox.zip
```

---

## ৩. Release packaging

```powershell
pwsh -File tool\release.ps1
```

তৈরি করে:

```
dist/
├── UniversalDev-android.apk
├── UniversalDev-android.aab
├── UniversalDev-windows-x64.zip
├── UniversalDev-web.zip
├── extension/
│   ├── ud-chromium.zip
│   └── ud-firefox.zip
├── UniversalDev-source.zip          ← ফুল ক্লিন কোড
└── UniversalDev-all-platforms.zip   ← সব একসাথে
```

CI থেকে আসা `.ipa` / `.dmg` / Linux tar রিপো root-এ রাখলে release script নিজেই তুলে নেবে।

---

## ৪. macOS / iOS — তিনটা উপায়

### A. GitHub Actions (recommended, ফ্রি)

`.github/workflows/build.yml` আগে থেকেই সেট। শুধু push:

```powershell
git add .
git commit -m "release"
git push
```

GitHub → **Actions** → *Build Universal Dev (all platforms)* → **Run workflow**।
~20 মিনিটে সাতটা artifact: `android`, `ios`, `windows`, `macos`, `linux`, `web`, `extension`, আর সব মিলিয়ে `UniversalDev-all-platforms`।

Public repo → macOS minutes সম্পূর্ণ ফ্রি।

### B. VMware-এ macOS VM

VMware Workstation ইনস্টল করা আছে। সৎ সতর্কতা:

- **আইনি:** Apple EULA বলে macOS শুধু Apple হার্ডওয়্যারে। non-Apple PC-তে VM = EULA ভঙ্গ। ব্যক্তিগত শেখায় অনেকে করে, কিন্তু unsupported।
- **ধীর:** GPU/Metal acceleration নেই → Xcode UI ল্যাগি, `flutter build ipa` ২০-৬০ মিনিট।
- **ভাঙে:** macOS update-এ VMware patch লাগে।

ধাপ:

1. VMware → নতুন VM → Apple OS (unlocker patch লাগতে পারে)
2. macOS ISO → `.cdr` করে boot
3. RAM ≥ 8 GB · CPU ≥ 4 · Disk ≥ 80 GB · Hypervisor off
4. macOS-এ **Xcode** (App Store, 15+ GB)
5. `xcode-select --install` → `brew install cocoapods`
6. Flutter macOS zip → PATH
7. `flutter doctor` সব ✅ → `flutter build ipa`

### C. ভাড়া করা Mac

MacinCloud / MacStadium — GUI দরকার হলে।

> নিয়মিত iOS ডেভেলপমেন্ট করলে Mac mini M4 (~$599) সবচেয়ে সস্তা সমাধান। শুধু একবার `.dmg` বানাতে হলে Actions ব্যবহার করো।

---

## ৫. সাইনিং

### ৫.১ Android keystore (একবারই, সারা জীবন রাখো)

```powershell
keytool -genkey -v -keystore app\android\app\upload-keystore.jks `
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

`app/android/key.properties`:

```properties
storeFile=upload-keystore.jks
storePassword=তোমার_পাসওয়ার্ড
keyAlias=upload
keyPassword=তোমার_পাসওয়ার্ড
```

`app/android/app/build.gradle.kts` এ signing config আগে থেকেই wired।

### ৫.২ iOS

1. https://developer.apple.com/programs → $99/বছর
2. Certificates → **Apple Distribution** (.p12)
3. Identifiers → App ID: `com.iamtanzir.universalDev`
4. Profiles → App Store distribution
5. `app/ios/ExportOptions.plist` এ `YOUR_TEAM_ID` বদলাও

শুধু নিজের iPhone-এ টেস্ট: free provisioning (৭ দিনে expire)।

### ৫.৩ macOS DMG

Developer ID ছাড়াও DMG চলবে, কিন্তু অন্য Mac-এ Gatekeeper ব্লক করবে (ডান-ক্লিক → Open)।

```bash
codesign --deep --force --options runtime \
  --sign "Developer ID Application: নাম (TEAMID)" \
  "app/build/macos/Build/Products/Release/universal_dev.app"

xcrun notarytool submit UniversalDev-macos.dmg \
  --apple-id "you@example.com" --password "app-specific-password" \
  --team-id TEAMID --wait

xcrun stapler staple UniversalDev-macos.dmg
```

### ৫.৪ CI secrets

| Secret | কাজ |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | `base64 -w0 upload-keystore.jks` |
| `ANDROID_STORE_PASSWORD` | keystore পাসওয়ার্ড |
| `ANDROID_KEY_ALIAS` | `upload` |
| `ANDROID_KEY_PASSWORD` | key পাসওয়ার্ড |
| `APPLE_CERTIFICATE_BASE64` | `.p12` base64 |
| `APPLE_CERTIFICATE_PASSWORD` | `.p12` পাসওয়ার্ড |
| `APPLE_PROVISIONING_PROFILE_BASE64` | `.mobileprovision` base64 |
| `APPLE_TEAM_ID` | 10 অক্ষরের Team ID |
| `APPLE_ID` | Apple ID email |
| `APPLE_APP_PASSWORD` | app-specific password |

Base64 (Windows):

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("upload-keystore.jks")) |
  Set-Clipboard
```

---

## ৬. সমস্যা ও সমাধান

| এরর | সমাধান |
|---|---|
| `flutter: command not found` | `$env:Path = "C:\Users\User\flutter\bin;" + $env:Path` |
| `No Android SDK found` | `ANDROID_HOME` সেট করো |
| `Unable to find bundled Java version` | `flutter config --jdk-dir "$env:JAVA_HOME"` |
| `Visual Studio not installed` | §১.৩ |
| `Gradle task assembleRelease failed` | `cd app\android; .\gradlew.bat --stop` তারপর আবার |
| `CocoaPods not installed` | `brew install cocoapods` |
| `Signing for "Runner" requires a development team` | Xcode → Signing & Capabilities → Team |
| `package:flutter/material.dart is deprecated` | `package:material_ui/material_ui.dart` ব্যবহার করো (Flutter 3.47+) |
| Extension লোড হয় না | `manifest.json` বৈধ কিনা দেখো; `_locales` ফোল্ডার থাকতে হবে |
| Firefox-এ background কাজ করে না | `ud-firefox.zip` ব্যবহার করো, `ud-chromium.zip` না |
