---
name: decompiler-com
description: Decompile a JAR, APK, AAR, DEX, class or ZIP online with https://www.decompiler.com/ when you cannot or do not want to install JADX/Apktool/dex2jar locally — upload, browse the package tree, search and download the recovered Java source, plus the hard privacy, size and legal limits of a third-party upload. Use when asked to decompile something quickly in the browser, to share a decompiled view with someone else, or to check whether an online decompiler is safe/adequate for a given file.
metadata:
  origin: user
---

# decompiler.com — অনলাইন ডিকম্পাইলার

`https://www.decompiler.com/` একটি ব্রাউজার-ভিত্তিক (সার্ভার-সাইড) ডিকম্পাইলার।
কিছু ইনস্টল করতে হয় না: ফাইল আপলোড করুন → সার্ভার Java সোর্স বানায় → ট্রি-তে
ব্রাউজ/সার্চ করুন → ডিকম্পাইল করা সোর্স ডাউনলোড করুন।

এটি **স্থানীয় JADX/Apktool-এর বিকল্প নয়**, বরং দ্রুত এক নজরের বা শেয়ার করার
সুবিধাজনক পথ। সংবেদনশীল ফাইলে **কখনোই** ব্যবহার করবেন না (নিচে দেখুন)।

## কখন ব্যবহার করবে

- মেশিনে JDK/JADX নেই, শুধু "ভেতরে কী আছে" দেখতে হবে
- কাউকে (সহকর্মী/রিভিউয়ার) ডিকম্পাইল করা কোডের লিংক/ভিউ শেয়ার করা
- ছোট লাইব্রেরি JAR বা একটি `.class` দ্রুত দেখা
- ফলাফল ZIP আকারে নামিয়ে পরে লোকালি পড়া

**এড়িয়ে চলুন** যখন: APK বড় (>~৫০–১০০ MB), proprietary/ক্লায়েন্ট কোড,
API key/secret থাকতে পারে, অথবা offline/air-gapped নিয়ম আছে — তখন JADX locally।
আকার/সীমা সাইট সময়ে সময়ে বদলায়; আপলোডের আগে সাইটের নিজের limit দেখে নিন।

## ধাপে ধাপে

1. `https://www.decompiler.com/` খুলুন।
2. **Choose file / Upload** → ফাইল দিন (`.jar`, `.apk`, `.aar`, `.dex`, `.class`, `.zip`)।
3. **Decompile** চাপুন, প্রসেসিং শেষ হওয়া পর্যন্ত অপেক্ষা করুন (বড় ফাইলে কয়েক মিনিট)।
4. বাম দিকের প্যাকেজ ট্রি থেকে ক্লাস খুলুন; কোড প্যানে Java সোর্স দেখুন।
5. **Search** দিয়ে স্ট্রিং/মেথড/URL খুঁজুন (hardcoded endpoint, error message)।
6. দরকার হলে সম্পূর্ণ সোর্স **Download (ZIP)** করুন, তারপর লোকালি grep/IDE-তে খুলুন।

টিপস:

- APK দিলে ভেতরের `classes*.dex` → Java দেখায়; `res/`, `AndroidManifest.xml`,
  `lib/*.so` (native) কিন্তু **আসবে না** — ওগুলোর জন্য Apktool/JADX লাগবে।
- একাধিক JAR একসাথে দরকার হলে এক ZIP-এ প্যাক করে আপলোড করুন।
- আউটপুট ZIP নামিয়ে নিলে সার্ভারে আপনার ফাইল কতক্ষণ থাকে তা নিয়ে চিন্তা কমে —
  তবু আপলোডের ঘটনা থেকেই যায়।
- obfuscated কোড (`a.b.c`) এখানেও obfuscated থাকবে; mapping.txt ইমপোর্টের সুবিধা
  সাধারণত নেই — সেই কাজে JADX GUI ভালো।

## সীমাবদ্ধতা (গুরুত্বপূর্ণ)

| বিষয় | বাস্তবতা |
|---|---|
| গোপনীয়তা | ফাইল **তৃতীয় পক্ষের সার্ভারে** যায় — NDAs/ক্লায়েন্ট কোড/`.env`-জাতীয় secret থাকলে নিষিদ্ধ |
| সাইজ | বড় APK/JAR আপলোড বা টাইমআউট হতে পারে; ভাগ করে বা লোকাল টুল ব্যবহার করুন |
| native `.so` | ডিকম্পাইল হয় না — Ghidra/IDA লাগবে |
| resource/manifest | APK-এর ডিকোড করা XML/res সাধারণত পাওয়া যায় না — Apktool লাগবে |
| obfuscation/packer | লোকাল টুলের মতোই অক্ষম; প্যাকড অ্যাপে প্রায় খালি আউটপুট |
| পুনরুৎপাদন | ডাউনলোড করা কোড কম্পাইল হয় না (bytecode→source হিউরিস্টিক) |
| নির্ভরযোগ্যতা | ফ্রি সার্ভিস — queue/ডাউনটাইম হলে লোকাল JADX-ই ভরসা |

## নিরাপত্তা ও আইন

- শুধু **নিজের, অনুমতিপ্রাপ্ত, বা ম্যালওয়্যার-বিশ্লেষণ** ফাইল আপলোড করুন।
- আপলোডের আগে ভাবুন: ফাইলটিতে কি API key, signing key, গ্রাহকের ডেটা, বা
  অপ্রকাশিত সোর্স আছে? থাকলে **আপলোড করবেন না** — লোকাল JADX চালান।
- কোম্পানি/ক্লায়েন্টের NDA থাকলে আগে অনুমতি নিন।
- ডিকম্পাইল করা অন্যের কোড পুনরায় ব্যবহার/বিতরণ করা লাইসেন্স ও কপিরাইট ভঙ্গ।

## লোকাল বিকল্প (একই কাজ, ফাইল বাইরে যায় না)

```bash
jadx -d out target.apk            # সবচেয়ে ভালো, offline
java -jar cfr.jar app.jar out/    # jar/class
java -jar procyon.jar -o out app.jar
```

পূর্ণ workflow, packer unpacking ও troubleshooting: `apk-decompilation` স্কিল দেখুন।

## যাচাই (কাজ হয়েছে কিনা)

- ট্রি-তে প্যাকেজ/ক্লাস দেখাচ্ছে এবং একটি ক্লাস খুললে অর্থবহ Java কোড আসছে
- সার্চে অন্তত একটি পরিচিত স্ট্রিং (package name, app name) পাওয়া যাচ্ছে
- ডাউনলোড করা ZIP-এ `.java` ফাইল আছে (০ বাইট নয়)

## ট্রাবলশুটিং

| সমস্যা | সমাধান |
|---|---|
| আপলোড বাতিল/ফেল | ফাইল সাইজ limit ছাড়িয়েছে → ভাগ করুন বা JADX |
| চিরকাল "processing" | সার্ভার queue; রিফ্রেশ করে আবার চেষ্টা, নাহলে লোকাল টুল |
| ট্রি খালি / শুধু `META-INF` | প্যাকড/এনক্রিপ্টেড dex → unpacking দরকার (Frida/dexdump) |
| "unsupported file" | এক্সটেনশন ঠিক করুন; JAR না হলে ZIP-এ মুড়ে দিন |
| আউটপুটে কম্পাইল এরর | স্বাভাবিক — এটা পড়ার জন্য, rebuild-এর জন্য নয় (Smali/Apktool) |
