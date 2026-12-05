# Vercel-এ Web build হোস্ট করা (ফ্রি)

Vercel **Hobby** প্ল্যান ফ্রি এবং open-source প্রজেক্টের জন্য যথেষ্ট।
`vercel.json` আগে থেকেই তৈরি আছে — এটা `dist/UniversalDev-web.zip` unzip করে
static site হিসেবে serve করে।

## একবারের সেটআপ

### ১. CLI ইনস্টল

```powershell
npm i -g vercel
vercel login
```

ব্রাউজার খুলবে → GitHub দিয়ে লগইন করো।

### ২. প্রজেক্ট লিংক

```powershell
cd C:\Users\User\.config\opencode\universal-dev
vercel
```

প্রশ্নগুলোর উত্তর:

| প্রশ্ন | উত্তর |
|---|---|
| Set up and deploy? | `Y` |
| Which scope? | তোমার account (`iamtanzir`) |
| Link to existing project? | `N` |
| Project name? | `universal-dev` |
| In which directory is your code? | `./` |
| Override settings? | `N` (vercel.json নিজেই সব বলে দেয়) |

### ৩. Production deploy

```powershell
vercel --prod
```

এরপর URL পাবে, যেমন: `https://universal-dev.vercel.app`

## প্রতিবার নতুন build দিতে

```powershell
# ১. নতুন web build + zip
$env:Path = "C:\Users\User\flutter\bin;" + $env:Path
powershell -NoProfile -ExecutionPolicy Bypass -File tool\build.ps1 -Target web
powershell -NoProfile -ExecutionPolicy Bypass -File tool\release.ps1 -SkipBuild

# ২. commit
git add dist/UniversalDev-web.zip
git commit -m "web build"
git push

# ৩. deploy
vercel --prod
```

অথবা Vercel ড্যাশবোর্ডে প্রজেক্ট → **Settings → Git → Connect Repository** করলে
প্রতিটা push-এ অটো deploy হবে।

## Chrome AI কাজ করবে?

Chrome Built-in AI (Gemini Nano) শুধু **Chrome 138+**-এ চলে, যেকোনো HTTPS সাইটে —
তাই Vercel-এ deploy করা PWA-তে AI Assistant কাজ করবে (localhost-এও চলে)।

## জানা দরকার

- Vercel-এ ফাইল লিমিট: এক ফাইলে ৪.৫ MB-র বেশি হলে সমস্যা হতে পারে না static deploy-এ (limit অনেক বড়), তবে পুরো site 100 MB-র নিচে রাখো।
- `vercel.json`-এ cache headers সেট করা আছে যাতে নতুন build সাথে সাথে দেখা যায়।
- Private repo হলেও Hobby plan ফ্রি; OSS হলে [vercel.com/oss](https://vercel.com/oss) থেকে sponsorship-ও পাওয়া যায়।

## বিকল্প (Vercel ছাড়া)

Web build যেকোনো static host-এ চলবে:

| হোস্ট | ফ্রি? | নোট |
|---|---|---|
| GitHub Pages | ✅ | `gh-pages` branch-এ `build/web` push করো |
| Cloudflare Pages | ✅ | unlimited bandwidth |
| Netlify | ✅ | drag-and-drop deploy |
| নিজের সার্ভার | — | nginx/Apache-এ ফোল্ডার রাখো |

GitHub Pages-এর জন্য এক লাইন:

```powershell
npx gh-pages -d app/build/web
```
