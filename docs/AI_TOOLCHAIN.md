# AI Toolchain — Universal Dev

এই ডক ব্যাখ্যা করে কীভাবে **Universal Dev**-এ AI ফিচার যোগ করা হয়েছে,
কোন টুলচেইন লাগে, এবং প্রতিটা প্ল্যাটফর্মে কীভাবে AI চালে।

## ১. মূল নীতি

- **১০০% ফ্রি, কোনো API key নেই, কোনো সার্ভার নেই।**
- AI চালে **Chrome-এর Built-in AI (Gemini Nano)** — ব্রাউজারেই মডেল ডাউনলোড হয় (~1.5GB, একবার)।
- Native অ্যাপে (Android/iOS/Windows/macOS/Linux) একই AI **সরাসরি চলে না** — সেখানে Web build (PWA) Chrome-এ চালালে চলে।
- সব জায়গায় **graceful fallback**: AI না থাকলে স্পষ্ট বার্তা দেখায়, ক্র্যাশ করে না।

---

## ২. ব্যবহৃত Chrome AI APIs

| API | কাজ | Chrome সংস্করণ |
|---|---|---|
| `LanguageModel` (Prompt API) | চ্যাট, প্রশ্ন, সারাংশ | 138+ |
| `Summarizer` | টেক্সট সারাংশ (key-points / tldr / headline) | 138+ |
| `Translator` | ভাষান্তর (en ↔ bn সহ ৫০+ জোড়া) | 138+ |
| `LanguageDetector` | ভাষা শনাক্ত | 138+ |
| `Writer` / `Rewriter` / `Proofreader` | লেখা বানানো / পুনর্লিখন / সংশোধন | 138+ |

ডকুমেন্টেশন:

- https://developer.chrome.com/docs/extensions/ai/build-with-ai
- https://developer.chrome.com/docs/ai/built-in
- https://developer.chrome.com/docs/ai/prompt-api

---

## ৩. Toolchain

### ৩.১ ব্রাউজার এক্সটেনশন (Chrome AI)

```
extension/
├── ai.js          ← Chrome AI shim (LanguageModel / Summarizer / Translator / Detector)
├── popup.html     ← UI (Notes + AI tabs)
├── popup.js       ← logic (chat, summarize, translate, detect)
└── popup.css      ← styles
```

**কীভাবে টেস্ট করবে:**

1. Chrome 138+ ইনস্টল করো
2. `chrome://flags/#optimization-guide-on-device-model` → **Enabled**
3. `chrome://flags/#prompt-api-for-gemini-nano` → **Enabled**
4. Chrome রিস্টার্ট করো
5. `chrome://components` → "Optimization Guide On Device Model" → **Check for update** (Gemini Nano ডাউনলোড হবে ~1.5GB)
6. `chrome://extensions` → Developer mode → **Load unpacked** → `extension/` ফোল্ডার
7. টুলবার আইকন → AI ট্যাব → চ্যাট শুরু

**প্রথমবার চালালে** মডেল ডাউনলোড হবে — popup-এ progress দেখাবে।

### ৩.২ Web app (PWA) — Chrome AI

```
app/web/
├── ai_bridge.js   ← JS bridge (window.UniversalDevAI)
└── index.html     ← loads ai_bridge.js before flutter_bootstrap.js
app/lib/
├── services/ai_service.dart   ← dart:js_interop binding
└── screens/ai_screen.dart     ← chat UI
```

**চালানো:**

```powershell
cd app
flutter build web --release --pwa-strategy offline-first
cd build/web
python -m http.server 8080   # বা npx serve
```

তারপর Chrome-এ `http://localhost:8080` খোলো।

### ৩.৩ Native apps (Android/iOS/Windows/macOS/Linux)

Chrome AI সেখানে **চলে না**। তাই:

- অ্যাপে AI ট্যাব দেখাবে "Chrome 138+ Web build-এ AI চালু হবে"
- সব অন্য ফিচার (নোট, থিম, import/export) সম্পূর্ণ অফলাইনে চলে
- যদি সত্যিই native-এ AI চাও → [MediaPipe LLM Inference](https://ai.google.dev/edge/mediapipe/solutions/genai/llm_inference) বা [llama.cpp](https://github.com/ggerganov/llama.cpp) ইন্টিগ্রেট করতে হবে (অনেক বড়, আলাদা প্রজেক্ট)

---

## ৪. কোড আর্কিটেকচার

```
┌─────────────────────────┐     ┌──────────────────────────┐
│  Chrome AI runtime      │     │  Flutter web build       │
│  (Gemini Nano, on-device)│     │  (dart:js_interop)       │
└──────────┬──────────────┘     └──────────┬───────────────┘
           │                              │
           │  window.UniversalDevAI       │
           │  (ai_bridge.js)              │
           └──────────────┬───────────────┘
                          │
                  app/lib/services/ai_service.dart
                          │
                  app/lib/screens/ai_screen.dart
```

**এক্সটেনশনের** জন্য `extension/ai.js` একই প্যাটার্ন — প্রতিটা API-র জন্য `availability()` চেক করে, তারপর `create()` + কল।

---

## ৫. নতুন AI ফিচার যোগ করার ধাপ

1. **Chrome AI docs** দেখো: https://developer.chrome.com/docs/ai/built-in
2. `extension/ai.js`-এ নতুন ফাংশন যোগ করো (shim)
3. `app/web/ai_bridge.js`-এ একই ফাংশন expose করো
4. `app/lib/services/ai_service.dart`-এ Dart binding যোগ করো
5. UI আপডেট করো (extension popup / Flutter screen)
6. `availability()` চেক করে graceful fallback রাখো
7. `flutter analyze` + `flutter test` চালাও

---

## ৬. সমস্যা ও সমাধান

| এরর | কারণ | সমাধান |
|---|---|---|
| `LanguageModel is not defined` | Chrome 138+ নেই বা flag off | §৩.১ ধাপ ২-৩ |
| `availability() === 'downloadable'` | Gemini Nano এখনো ডাউনলোড হয়নি | `chrome://components` → Check for update |
| `availability() === 'downloading'` | ডাউনলোড চলছে | অপেক্ষা করো, progress দেখাবে |
| `NotAllowedError` | origin trial / flag নেই | §৩.১ |
| Firefox/Safari-তে AI কাজ করে না | Chrome-only API | স্পষ্ট বার্তা দেখাও (graceful fallback) |
| Native app-এ AI নেই | Chrome runtime নেই | Web build ব্যবহার করো |
| `prompt()` খুব ধীর | প্রথম কলে মডেল warm-up | স্বাভাবিক; পরের কল দ্রুত |
| মডেল ডাউনলোড বড় (~1.5GB) | Gemini Nano full model | একবারই; তারপর অফলাইনে চলে |

---

## ৭. লাইসেন্স ও প্রাইভেসি

- Gemini Nano **ডিভাইসেই** চলে — কোনো ডেটা গুগলে যায় না।
- Chrome AI APIs ব্যবহারে কোনো API key বা বিলিং নেই।
- কোড MIT — fork, বদলাও, ব্যবহার করো।
- Chrome-এর নিজস্ব টেলিমেট্রি Chrome-এর সেটিংস দিয়ে বন্ধ করা যায়; Universal Dev নিজে কোনো টেলিমেট্রি পাঠায় না।
