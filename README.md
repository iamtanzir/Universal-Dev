# Universal Dev

**এক কোডবেস → Android · iOS · macOS · Windows · Linux · Web · সব ব্রাউজার।**
সম্পূর্ণ ফ্রি, ওপেন সোর্স, কোনো অ্যাকাউন্ট বা সাবস্ক্রিপশন নেই।

[![License: MIT](https://img.shields.io/badge/License-MIT-4f46e5.svg)](LICENSE)
[![Flutter](https://img.shields.io/badge/Flutter-3.50.1-02569B.svg)](https://flutter.dev)
[![Platforms](https://img.shields.io/badge/platforms-6-10b981.svg)](#downloads)

> **Developer:** [Tanzir Ahmed](https://github.com/iamtanzir)
> **Support:** [☕ Support for Buying Coffee](https://www.supportkori.com/tanzirahmed)

---

## Downloads

| Platform | ফাইল | কোথায় পাবে |
|---|---|---|
| Android | `UniversalDev-android.apk` | [`dist/`](dist/) |
| iOS | `UniversalDev-ios.ipa` | [`dist/`](dist/) — sideload দরকার |
| macOS | `UniversalDev-macos.dmg` | [`dist/`](dist/) |
| Windows | `UniversalDev-windows-x64.zip` | [`dist/`](dist/) |
| Linux | `UniversalDev-linux-x64.tar.gz` | [`dist/`](dist/) |
| Web | `UniversalDev-web.zip` | [`dist/`](dist/) — যেকোনো হোস্টে আপলোড করো |
| Chrome / Edge / Brave / Opera / Vivaldi | `ud-chromium.zip` | [`dist/extension/`](dist/extension/) |
| Firefox | `ud-firefox.zip` | [`dist/extension/`](dist/extension/) |
| Safari | `UniversalDev-Safari.app` | Xcode দিয়ে বানাতে হবে — [SAFARI.md](extension/SAFARI.md) |

সব ফাইল একসাথে: **`UniversalDev-all-platforms.zip`**

---

## Repository layout

```
Universal-Dev/
├── app/                       Flutter অ্যাপ — এক কোড, ৬ প্ল্যাটফর্ম
│   ├── lib/
│   │   ├── main.dart
│   │   ├── app.dart
│   │   ├── theme.dart
│   │   ├── models/note.dart
│   │   ├── services/
│   │   │   ├── storage_service.dart
│   │   │   ├── connectivity_service.dart
│   │   │   └── export_service.dart
│   │   ├── screens/
│   │   │   ├── notes_screen.dart
│   │   │   └── about_screen.dart
│   │   └── widgets/
│   ├── android/  ios/  macos/  windows/  linux/  web/
│   └── test/
├── extension/                 Universal browser extension (MV3)
│   ├── manifest.json          Chromium family
│   ├── build.ps1              → dist/extension/*.zip
│   └── SAFARI.md              Safari conversion guide
├── docs/
│   ├── BUILD.md               প্রতিটা প্ল্যাটফর্ম build + signing
│   └── RELEASE.md             রিলিজ চেকলিস্ট
├── dist/                      তৈরি হওয়া ইনস্টলেবল
├── tool/
│   ├── build.ps1              লোকাল build
│   └── release.ps1            সব zip একসাথে
└── .github/workflows/build.yml  CI — ৫টা OS runner
```

---

## Source থেকে চালাও

```bash
# Flutter PATH-এ আছে ধরে নিয়ে
cd app
flutter pub get
flutter run -d windows          # বা -d macos, -d chrome, -d emulator-5554
```

### Build

```powershell
pwsh -File tool\build.ps1                 # Windows-এ সম্ভব সব
pwsh -File tool\build.ps1 -Target apk
pwsh -File tool\build.ps1 -Target exe
pwsh -File extension\build.ps1            # ব্রাউজার এক্সটেনশন
pwsh -File tool\release.ps1               # সব zip একসাথে → dist/
```

`.ipa` আর `.dmg` শুধু macOS-এ তৈরি হয়। বিস্তারিত: **[docs/BUILD.md](docs/BUILD.md)**

---

## ফিচার

- ✅ সম্পূর্ণ অফলাইন — ডেটা ডিভাইসেই, কোনো সার্ভার নেই
- ✅ কোনো লগইন, ট্র্যাকিং, টেলিমেট্রি, বিজ্ঞাপন নেই
- ✅ ডার্ক / লাইট / সিস্টেম থিম
- ✅ সার্চ, ট্যাগ, JSON import/export
- ✅ ৬টা প্ল্যাটফর্ম + ৭টা ব্রাউজার
- ✅ ৫০০০ নোট পর্যন্ত, কোনো পেইড টিয়ার নেই

## ফ্রি বলতে কী বোঝায়

কোনো প্রো ভার্সন নেই, কোনো লিমিট নেই, কোনো ট্রায়াল নেই, কোনো ওয়াটারমার্ক নেই।
কোড MIT — তুমি চাইলে fork করো, বদলাও, বিক্রিও করো।

## সাপোর্ট

অ্যাপটা কাজে লাগলে এক কাপ কফি দিয়ে ডেভেলপারকে উৎসাহ দিতে পারো:
**[supportkori.com/tanzirahmed](https://www.supportkori.com/tanzirahmed)**

## লাইসেন্স

MIT © 2026 [Tanzir Ahmed](https://github.com/iamtanzir)

কোড fork/বদলানো/বিক্রি করা যাবে — কিন্তু **ক্রেডিট "Tanzir Ahmed" সবসময় থাকতে হবে**,
কোনো কপি, derivative, rebrand বা redistribution-এ সেটা সরানো/বদলানো যাবে না।
বিস্তারিত: [LICENSE](LICENSE) ও [NOTICE](NOTICE)।
