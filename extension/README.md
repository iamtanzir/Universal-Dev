# Universal Dev — Browser Extension

যেকোনো পেজ থেকে এক ক্লিকে নোট সেভ। অফলাইন, ফ্রি, কোনো অ্যাকাউন্ট নেই।

## কোন কোন ব্রাউজার

| ব্রাউজার | প্যাকেজ | ইনস্টল |
|---|---|---|
| Chrome | `ud-chromium.zip` | `chrome://extensions` → Developer mode → Load unpacked |
| Edge | `ud-chromium.zip` | `edge://extensions` → Load unpacked |
| Brave | `ud-chromium.zip` | `brave://extensions` |
| Opera | `ud-chromium.zip` | `opera://extensions` |
| Vivaldi | `ud-chromium.zip` | `vivaldi://extensions` |
| Firefox | `ud-firefox.zip` | `about:debugging` → This Firefox → Load Temporary Add-on |
| Safari | Xcode দিয়ে | [SAFARI.md](SAFARI.md) |

> **Firefox permanent install:** `.zip` সরাসরি ইনস্টল হয় না — Mozilla-তে sign করাতে হয়
> (addons.mozilla.org, ফ্রি)। Temporary add-on হিসেবে test করা যায়।

## Build

```powershell
pwsh -File build.ps1
# → ..\dist\extension\ud-chromium.zip
# → ..\dist\extension\ud-firefox.zip
```

## ফিচার

- ✅ টুলবার popup — দ্রুত নোট লেখা
- ✅ কনটেক্সট মেনু — সিলেক্ট করা টেক্সট / পুরো পেজ সেভ
- ✅ `Alt+Shift+N` — popup খোলো
- ✅ "পেজ থেকে" বাটন — সিলেকশন টেনে আনে
- ✅ সার্চ, সম্পন্ন মার্ক, ডিলিট
- ✅ JSON export/import — অ্যাপের সাথে sync
- ✅ ডার্ক / লাইট / সিস্টেম থিম
- ✅ ব্যাজে বাকি নোটের সংখ্যা
- ✅ `chrome.storage.local` — সব ডিভাইসে অফলাইন

## ফাইল

| ফাইল | কাজ |
|---|---|
| `manifest.json` | Chromium family (MV3, service worker) |
| `ud-api.js` | `chrome.*` ↔ `browser.*` শিম — সব ব্রাউজারে এক কোড |
| `background.js` | কনটেক্সট মেনু + ব্যাজ |
| `popup.html` / `.css` / `.js` | UI + logic |
| `icons/` | 16/32/48/128 |
| `_locales/en/` | i18n stub |
| `build.ps1` | দুটো প্যাকেজ বানায় |

## অ্যাপের সাথে ডেটা বদল

এক্সটেনশনের **Export JSON** → ফাইল নামবে।
অ্যাপে **⋮ → Import JSON → ক্লিপবোর্ড থেকে** → একই নোট সব ডিভাইসে।

দুটোই `ud_notes_v1` স্কিমা ব্যবহার করে:

```json
{
  "id": "…",
  "text": "…",
  "done": false,
  "createdAt": "2026-11-23T09:30:00.000Z",
  "source": { "url": "https://…", "title": "…" }
}
```

## অনুমতি কেন লাগে

| Permission | কারণ |
|---|---|
| `storage` | নোট লোকালি রাখতে |
| `contextMenus` | রাইট-ক্লিক → সেভ |
| `activeTab` + `scripting` | "পেজ থেকে" বাটনে সিলেকশন পড়তে |
| `<all_urls>` (host) | যেকোনো সাইটে কাজ করতে |

কোনো নেটওয়ার্ক কল নেই — কোডে `fetch`/`XMLHttpRequest` একটাও নেই।

## লাইসেন্স

MIT © 2026 [Tanzir Ahmed](https://github.com/iamtanzir) · ক্রেডিট বাধ্যতামূলক ·
[☕ Support](https://www.supportkori.com/tanzirahmed)
