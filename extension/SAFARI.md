# Safari-তে Universal Dev

Safari Web Extension বানাতে **macOS + Xcode** লাগে — Apple-এর সীমা, এড়ানোর উপায় নেই।

## ধাপ

### ১. প্রস্তুত

```bash
# একবার
xcode-select --install
brew install --cask xcode   # অথবা App Store থেকে Xcode
```

### ২. Chromium প্যাকেজ বানাও (macOS-এ)

```bash
cd extension
# build.ps1 PowerShell-এর; macOS-এ শুধু ফাইলগুলো কপি করলেই হয়
mkdir -p ../dist/extension/chromium
cp -R manifest.json popup.html popup.css popup.js background.js ud-api.js icons _locales ../dist/extension/chromium/
```

### ৩. Convert করো

```bash
xcrun safari-web-extension-converter ../dist/extension/chromium \
  --app-name "Universal Dev" \
  --bundle-identifier com.iamtanzir.universalDev.safari \
  --project-location ../safari \
  --force
```

এটা একটা Xcode project বানাবে (`../safari/Universal Dev/`)।

### ৪. Xcode-এ খুলে Run

```bash
open "../safari/Universal Dev/Universal Dev.xcodeproj"
```

- Scheme: **Universal Dev (macOS)** বা **(iOS)**
- Team সিলেক্ট করো
- **Run** → Safari খুলবে, extension enable করো

### ৫. Safari-তে চালু করো

Safari → **Settings** → **Extensions** → *Universal Dev* → ✓

### ৬. বিতরণ

| লক্ষ্য | কী লাগে |
|---|---|
| নিজের Mac-এ | উপরের ধাপই যথেষ্ট |
| App Store (macOS) | Apple Developer $99 + App Store Connect-এ submit |
| App Store (iOS) | একই project-এর iOS scheme + provisioning |
| অন্য কারো Mac-এ সরাসরি | `.app` notarize করে দিতে হবে |

## জানা দরকার

- Safari-তে `browser.*` API promise-ভিত্তিক — `ud-api.js` ইতিমধ্যেই হ্যান্ডল করে।
- `manifest.json`-এ `background.service_worker` Safari-তে সমর্থিত (Safari 16.4+)।
- Safari-তে `chrome.*` নেই — তাই সব কোড `UDApi` দিয়ে যায়।
- MV3 এ Safari-র কিছু API ভিন্ন; converter নিজেই compatibility warnings দেখাবে।

## বিকল্প (macOS ছাড়া)

Safari extension বানানো যাবে না, কিন্তু ব্যবহারকারী **Web app** (PWA) দিয়ে একই কাজ করতে পারবে —
`UniversalDev-web.zip` হোস্ট করলে Safari-তে "Add to Dock" / "Add to Home Screen" দিয়ে ইনস্টল হবে।
