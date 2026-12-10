---
name: apk-decompilation
description: Decompile an Android APK into readable Java, Smali, and resources using JADX, Apktool, and dex2jar + JD-GUI, including unpacking hardened/obfuscated apps, handling split APKs and native libraries, and troubleshooting failed decompiles. Use when asked to decompile or reverse engineer an APK, inspect an app's code/resources, recover source from a build, analyze malware, or when jadx/apktool/dex2jar output is empty, broken, or obfuscated.
metadata:
  origin: user
---

# APK ডিকম্পাইলেশন (APK Decompilation)

কোনো APK থেকে **হুবহু মূল সোর্স কোড** পাওয়া সম্ভব নয়। APK বানানোর সময়
Java/Kotlin সোর্স কম্পাইল হয়ে Dalvik bytecode (`.dex`) হয়, আর সংস্থান (resource)
বাইনারি XML-এ প্যাক হয়। ডিকম্পাইলার সেই bytecode-কে মানুষের পড়ার উপযোগী
**Java** বা **Smali**-এ ফিরিয়ে আনে — নাম, কমেন্ট, ফরম্যাটিং হারিয়ে যায়।

লক্ষ্য নির্ধারণ করুন আগে: `Java পড়া` (JADX) নাকি `modify + rebuild` (Apktool +
Smali)। দুটোই দরকার হলে দুটোই চালান।

## কখন ব্যবহার করবে

- নিজের বা অনুমতিপ্রাপ্ত APK-এর কোড/রিসোর্স দেখা
- রিলিজ বিল্ড থেকে হারানো সোর্স আংশিক উদ্ধার
- ম্যালওয়্যার/সন্দেহজনক অ্যাপ বিশ্লেষণ (নেটওয়ার্ক কল, permission, C2 endpoint)
- অ্যাপের manifest, permission, exported component, hardcoded key/URL খোঁজা
- APK patch করে rebuild/sign করা (Smali level)
- ডিকম্পাইল আউটপুট ফাঁকা/ভাঙা এলে troubleshoot

## পূর্বশর্ত

| জিনিস | প্রয়োজন | যাচাই |
|---|---|---|
| JDK | 8+ (JADX/dex2jar-এর জন্য) | `java -version` |
| JADX | Java সোর্স পড়তে | `jadx --version` |
| Apktool | Smali + resource + rebuild | `apktool --version` |
| dex2jar + JD-GUI | বিকল্প পথ | `d2j-dex2jar --help` |

Windows-এ সব টুল এক ফোল্ডারে রেখে PATH-এ যোগ করলে কমান্ড সহজ হয়। Scoop/Chocolatey
থাকলে: `scoop install jadx apktool` বা `choco install jadx apktool`.

## পদ্ধতি ১ — JADX (সবচেয়ে সহজ, পড়ার জন্য সেরা)

```bash
# পুরো APK → Java সোর্স
jadx -d out_java target.apk

# দ্রুত, কম কমেন্ট, বড় অ্যাপে দ্রুত
jadx --no-res -d out_java target.apk

# নির্দিষ্ট ক্লাস/প্যাকেজ
jadx -d out_java --single-class com.example.MainActivity target.apk
```

- GUI: `jadx-gui target.apk` → ট্রি-তে ব্রাউজ, `Ctrl+Shift+F` দিয়ে স্ট্রিং সার্চ
  (hardcoded URL/key, API endpoint, error message খুঁজতে সবচেয়ে কাজের)।
- বড় অ্যাপে মেমরি বাড়ান: `jadx-gui -J-Xmx4g target.apk`।
- deobfuscation: mapping.txt থাকলে GUI-তে **File → Deobfuscation mapping** দিয়ে
  ইমপোর্ট করুন, আসল ক্লাস/মেথড নাম ফিরে আসবে (কিছু ক্ষেত্রে)।

## পদ্ধতি ২ — Apktool (Smali + resource + rebuild)

```bash
# decode (smali + res + AndroidManifest.xml readable)
apktool d target.apk -o out_apktool

# resource ছাড়া শুধু smali
apktool d -r target.apk -o out_smali

# modify করার পর rebuild
apktool b out_apktool -o patched.apk
```

আউটপুট কাঠামো:

```
out_apktool/
├── AndroidManifest.xml   # ডিকোড করা, পড়া যায়
├── apktool.yml           # version/doNotCompress metadata (rebuild-এর জন্য জরুরি)
├── res/                  # XML, layout, drawable (values/strings.xml সহ)
├── smali/                # মূল dex → Smali
├── smali_classes2/ ...   # multidex হলে অতিরিক্ত
├── assets/               # raw asset, JS bundle, config
└── lib/                  # .so native library (arm64-v8a, armeabi-v7a, x86_64)
```

rebuild করা APK **সাইন করা বাধ্যতামূলক**, নাহলে ইনস্টল হবে না:

```bash
# debug key দিয়ে sign (apksigner Android SDK build-tools-এ থাকে)
keytool -genkey -v -keystore debug.keystore -alias dbg -keyalg RSA -keysize 2048 -validity 10000
apksigner sign --ks debug.keystore --ks-pass pass:android patched.apk
apksigner verify patched.apk
```

## পদ্ধতি ৩ — dex2jar + JD-GUI (পুরনো কিন্তু সহজ)

```bash
# APK → jar (সব dex একসাথে)
d2j-dex2jar target.apk -o app.jar

# jar থেকে নির্দিষ্ট class বের করা (jar টুল)
jar tf app.jar | findstr "MainActivity"
```

`app.jar` JD-GUI-তে খুললেই Java কোড। JD-GUI কিছু modern bytecode-এ ভাঙে; তখন
JADX-ই ভরসা করুন। dex2jar-এর বদলে `jadx` বা `CFR`/`Procyon`-ও jar ডিকম্পাইল করতে পারে:

```bash
java -jar cfr.jar app.jar --outputdir out_cfr
```

## পদ্ধতি ৪ — অনলাইন: decompiler.com (ইনস্টল ছাড়া, দ্রুত এক নজর)

`https://www.decompiler.com/`-এ JAR/APK/DEX/class আপলোড করলেই ব্রাউজারে Java
সোর্স দেখায় — ছোট ফাইল বা শেয়ার করার জন্য সুবিধাজনক। তবে **ফাইল তৃতীয় পক্ষের
সার্ভারে যায়**, তাই proprietary/secret-containing ফাইল কখনো আপলোড করবেন না।
APK-এর res/manifest/native `.so` এখানে আসে না। বিস্তারিত: `decompiler-com` স্কিল।

## ধাপে ধাপে চেকলিস্ট

1. `file target.apk` / সাইজ দেখুন — সত্যিই ZIP কিনা, split APK কিনা।
2. JADX চালিয়ে দ্রুত একটা overview নিন (manifest, package structure)।
3. `AndroidManifest.xml` পড়ুন → permission, exported activity/service, intent-filter, SDK version।
4. ইন্টারেস্টিং entry point খুঁজুন (launcher activity, Application class, network layer)।
5. পুরো কোড দরকার হলে Apktool দিয়ে Smali বের করুন।
6. hardcoded secret/URL/endpoint: `grep -rIn` বা JADX search।
7. রিসোর্স দরকার হলে `res/values/strings.xml`, `assets/`, `lib/` ঘাঁটুন।
8. patch/rebuild করলে apksigner দিয়ে sign + verify করুন, ডিভাইস/এমুলেটরে টেস্ট করুন।
9. ফলাফল লিখুন: কী পাওয়া গেল, কী obfuscated/প্যাকড থেকে গেল।

## সাধারণ সমস্যা ও সমাধান

| লক্ষণ | কারণ | সমাধান |
|---|---|---|
| JADX-এ শুধু `a.b.c` ক্লাস | ProGuard/R8 obfuscation | mapping.txt ইমপোর্ট; না থাকলে Smali পড়ুন, স্ট্রিং/API দিয়ে অনুমান |
| `smali/`-এ প্রায় কিছু নেই, dex ছোট | প্যাকার/হার্ডেনিং (360, Tencent Legu, Bangcle) | runtime dump (Frida + `frida-dexdump`, অথবা emulator-এ `dexhunter`); unpacking আলাদা জটিল কাজ |
| `apktool d` ব্যর্থ: `brut.androlib.AndrolibException` | টুল পুরনো / framework রিসোর্স মিসিং | latest apktool; `apktool if framework-res.apk` |
| `resources.arsc` ডিকোড হয় না | AAPT2 / সুরক্ষিত arsc | JADX-এর `--no-res` দিয়ে এগোন, বা `apktool --use-aapt2` |
| `AndroidManifest.xml` বাইনারি/অপাঠ্য | dx কর্তৃক compiled XML | JADX বা Apktool দিয়ে ডিকোড করুন, সরাসরি পড়বেন না |
| rebuild করার পর ইনস্টল হয় না | unsigned / signature mismatch | apksigner দিয়ে sign; signature verification বাইপাস লাগলে patcher (উদা. `objection patchapk`) |
| split APK: `base.apk` + `split_config.*` | App Bundle (AAB) আউটপুট | সব split একসাথে ইনস্টল/merge; `apkeditor` বা SAI দিয়ে একত্রে |
| native logic দেখা যায় না | `.so` in `lib/` | Ghidra/IDA দিয়ে `lib*.so` বিশ্লেষণ; JNI method name ম্যাপ করুন |
| decompiled কোড কম্পাইল হয় না | bytecode→source হিউরিস্টিক, generic/সিন্থেটিক | পড়ার জন্য ব্যবহার করুন, সরাসরি rebuild নয় — rebuild Smali দিয়ে |

## Frida দিয়ে packer unpacking (সংক্ষেপে)

হার্ডেন্ড অ্যাপে dex runtime-এ মেমরিতে ডিক্রিপ্ট হয়, ডিস্কে নয়:

```bash
pip install frida frida-tools frida-dexdump
# rooted device/emulator + frida-server চলমান অবস্থায়
frida-dexdump -U -f com.target.app
```

তারপর ডাম্প করা `.dex` ফাইলগুলো JADX-এ আলাদাভাবে খুলুন। এটি root/এমুলেটর-নির্ভর
ও অ্যাপ-নির্দিষ্ট; সব ক্ষেত্রে কাজ করে না।

## যাচাই (Verification)

- `res/values/strings.xml` ও manifest readable কিনা দেখুন — decode সফল হলে হ্যাঁ।
- launcher activity খুঁজে JADX-এ তার `onCreate` খুলে দেখুন কোড অর্থবহ কিনা।
- grep দিয়ে অন্তত একটি পরিচিত স্ট্রিং (app name, package) খুঁজে পাওয়া যায় কিনা।
- rebuild করলে: `apksigner verify` পাস + ডিভাইসে লঞ্চ টেস্ট।

## আইনি ও নৈতিক সীমা

শুধু **নিজের তৈরি অ্যাপ**, **অনুমতিপ্রাপ্ত অ্যাপ**, বা **নিরাপত্তা/ম্যালওয়্যার
বিশ্লেষণ**-এর বৈধ উদ্দেশ্যে ব্যবহার করুন। অনুমতি ছাড়া অন্যের অ্যাপের কোড বের
করা, পুনরুৎপাদন, বা পরিবর্তন করে বিতরণ আইনত দণ্ডনীয় এবং ব্যবহার-শর্ত ভঙ্গ।
লাইসেন্স/ToS ও স্থানীয় আইন মেনে চলুন; সন্দেহ হলে থামুন ও অনুমতি নিন।
