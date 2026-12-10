# apk-decompilation

An agent **skill** (OpenCode / Claude-style `SKILL.md`) for decompiling Android APKs
into readable Java, Smali and resources — JADX, Apktool, dex2jar + JD-GUI, packer
unpacking (Frida / frida-dexdump), split APKs (AAB), native `.so` libraries, and
troubleshooting failed decompiles.

> একটি APK থেকে হুবহু মূল সোর্স পাওয়া যায় না, কিন্তু bytecode-কে পড়ার উপযোগী
> Java/Smali-এ ফেরানো যায়। এই স্কিলটি সেই পুরো workflow, টুল কমান্ড, সমস্যা-সমাধান
> এবং আইনি সীমা এক জায়গায় রাখে।

## ফাইল

| ফাইল | কাজ |
|---|---|
| `SKILL.md` | স্কিলের মূল নির্দেশনা (frontmatter + workflow + troubleshooting) |

## ইনস্টল

OpenCode:

```powershell
git clone <repo-url> "$env:USERPROFILE\.config\opencode\skills\apk-decompilation"
```

Claude Code-ও `SKILL.md` ফরম্যাট পড়ে, তাই একই ফোল্ডার
`~/.claude/skills/apk-decompilation/`-এ কপি করলেও কাজ করবে। নাম, বর্ণনা ও
ট্রিগার শর্ত `SKILL.md`-এর YAML frontmatter-এ আছে।

## ব্যবহার (উদাহরণ)

এজেন্টকে বলুন:

- "এই APK-টা ডিকম্পাইল করে manifest আর permission দেখাও"
- "jadx আউটপুটে শুধু a/b/c ক্লাস — obfuscated, কী করব?"
- "`base.apk` + `split_config.*` আছে, একসাথে কীভাবে খুলব?"

## দ্রুত কমান্ড

```bash
jadx -d out_java target.apk                 # Java source
apktool d target.apk -o out_apktool         # Smali + resources
apktool b out_apktool -o patched.apk        # rebuild
apksigner sign --ks debug.keystore patched.apk
```

## আইনি সীমা

শুধু নিজের, অনুমতিপ্রাপ্ত, বা নিরাপত্তা/ম্যালওয়্যার-বিশ্লেষণ কাজে ব্যবহার করুন।
অনুমতি ছাড়া অন্যের অ্যাপ ডিকম্পাইল/মডিফাই/বিতরণ আইনত দণ্ডনীয়।

## লাইসেন্স

ব্যক্তিগত ব্যবহারের জন্য (MIT-style)। ডিকম্পাইল করা কোনো অ্যাপের কোড এই
লাইসেন্সের অধীনে আসে না — তার নিজের লাইসেন্স/ToS প্রযোজ্য।
