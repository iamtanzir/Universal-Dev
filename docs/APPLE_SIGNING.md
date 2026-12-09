# Apple signing & notarization

How to get signed and notarized macOS/iOS builds. Based on
[codesigning.guide](https://codesigning.guide/) and [fastlane](https://fastlane.tools/).

> You do **not** need an Apple machine to *develop* or to produce **unsigned**
> artifacts. Signed `.dmg` / `.ipa` and notarization require Apple's tools on a
> macOS runner (the CI sandbox). This is Apple's requirement, not Universal Dev's.

## 1. Apple Developer Program

1. Enroll: https://developer.apple.com/programs ($99/year).
2. Find your **Team ID** at https://developer.apple.com/account → Membership
   (10 characters, e.g. `ABCDE12345`). This is `APPLE_TEAM_ID`.
3. Create an App ID (Identifiers) for `com.iamtanzir.universaldev`.

## 2. Certificates

| Use | Certificate |
|---|---|
| macOS outside the App Store (`.dmg`) | **Developer ID Application** |
| iOS App Store / ad-hoc (`.ipa`) | **Apple Distribution** (or Development for devices) |

Two common ways:

- **Xcode**: Settings → Accounts → Manage Certificates → “+”.
- **fastlane match** (recommended for teams):

```bash
# Gemfile
gem "fastlane"

# Matchfile
git_url("https://github.com/<you>/certificates")
storage_mode("git")
app_identifier("com.iamtanzir.universaldev")
username("you@example.com")

# create/fetch certificates + profiles
bundle exec fastlane match development --app_identifier com.iamtanzir.universaldev
bundle exec fastlane match appstore  --app_identifier com.iamtanzir.universaldev
```

`match` keeps the certificates in an encrypted repo so every machine and CI
gets the same identity (that is the codesigning.guide model).

## 3. Notarization credentials

Use an **app-specific password** (Apple ID → Sign-In and Security → App-Specific
Passwords), or an App Store Connect API key.

```bash
xcrun notarytool store-credentials "AC_PASSWORD" \
  --apple-id "you@example.com" \
  --team-id "ABCDE12345" \
  --password "abcd-efgh-ijkl-mnop"
```

## 4. CI secrets

| Secret | What it is |
|---|---|
| `APPLE_CERTIFICATE` | base64 of the Developer ID `.p12` |
| `APPLE_CERTIFICATE_PASSWORD` | password of that `.p12` |
| `APPLE_SIGNING_IDENTITY` | e.g. `Developer ID Application: Your Name (ABCDE12345)` |
| `APPLE_ID` | Apple ID email |
| `APPLE_PASSWORD` | app-specific password |
| `APPLE_TEAM_ID` | 10-char Team ID |
| `IOS_CERTIFICATE` | base64 of the Apple Distribution `.p12` (iOS) |
| `IOS_CERTIFICATE_PASSWORD` | its password |
| `IOS_PROVISIONING_PROFILE` | base64 of the `.mobileprovision` |
| `WINDOWS_CERTIFICATE` | base64 of a Windows code-signing `.pfx` (optional) |
| `WINDOWS_CERTIFICATE_PASSWORD` | its password |

Base64 a file:

```bash
base64 -w 0 cert.p12        # Linux
```

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("cert.p12"))   # Windows
```

## 5. Verify

```bash
# signature
codesign --verify --deep --strict --verbose=2 "Universal Dev.app"
codesign -dv --verbose=4 "Universal Dev.app" 2>&1 | grep Authority

# notarization
xcrun stapler validate UniversalDev-macOS-arm64.dmg
spctl --assess --type open --context context:primary-signature -v UniversalDev-macOS-arm64.dmg

# windows
powershell -c "Get-AuthenticodeSignature UniversalDev-Setup.exe"
```

## 6. Fastfile example

```ruby
default_platform(:mac)

platform :mac do
  lane :certs do
    match(type: "appstore")
  end

  lane :notarize do |options|
    app = options[:path]
    sh("ditto -c -k --sequesterRsrc --keepParent '#{app}' '#{app}.zip'")
    sh("xcrun notarytool submit '#{app}.zip' --keychain-profile AC_PASSWORD --wait")
    sh("xcrun stapler staple '#{app}'")
  end
end
```

## Links

- https://codesigning.guide/
- https://docs.fastlane.tools/actions/match/
- https://docs.fastlane.tools/actions/notarize/
- https://fastlane.tools/
- https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution
