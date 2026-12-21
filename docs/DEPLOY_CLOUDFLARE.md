# Deploy to Cloudflare Workers

The web output (`UniversalDev-Web.zip`) can be served by a Cloudflare Worker
on the free plan. Native artifacts are unaffected - the Worker only hosts the
web build; it does not replace native output.

## What is set up

```
worker/
  src/index.js      Worker: ASSETS binding + SPA fallback + security headers
  wrangler.jsonc    name universal-dev, assets ../dist/web, compatibility date
  package.json      wrangler dev / deploy / dry-run
```

## One-time setup

```powershell
cd worker
npm install

npx wrangler login          # opens the browser once
```

Or use an API token (CI):

1. Cloudflare dashboard -> My Profile -> API Tokens -> Create Token
   (template: "Edit Cloudflare Workers").
2. Store `CLOUDFLARE_API_TOKEN` and `CLOUDFLARE_ACCOUNT_ID` as repository
   secrets (Settings -> Secrets and variables -> Actions).

## Build and deploy

```powershell
# 1. build the web app (native + web, not web-only)
$env:Path = "C:\Users\User\flutter\bin;" + $env:Path
cd samples\flutter-starter
flutter build web --release

# 2. stage it where wrangler expects it
cd ..\..
Remove-Item dist\web -Recurse -Force -ErrorAction SilentlyContinue
Copy-Item samples\flutter-starter\build\web dist\web -Recurse

# 3. deploy
cd worker
npx wrangler deploy
```

The Worker URL is printed, e.g. `https://universal-dev.<account>.workers.dev`.

## Local preview

```powershell
cd worker
npx wrangler dev
```

## CI

`release.yml` has an optional `deploy-cloudflare` job: it runs on tags and
manual dispatch, and only deploys when both secrets exist (otherwise it prints
a skip message). It downloads the `web` artifact, stages `dist/web`, and runs
`wrangler deploy`.

## Free-plan notes (honest)

- Cloudflare Workers free plan: 100,000 requests/day, 10 ms CPU per request
  (static asset serving is cheap; the Worker only adds headers and fallback).
- Static assets served through the ASSETS binding do not count against Worker
  CPU in the same way as script execution.
- Custom domain: dashboard -> Workers -> universal-dev -> Settings -> Domains.
- `wrangler` itself requires a recent Node.js; the sandbox/CI provisions it.

## What is NOT supported

The C/C++ WASM core can run inside a Worker in principle, but the `window/`
layer needs browser APIs. Building a Worker-compatible WASM entry
(`SPRT_ENABLE_WINDOW=OFF` + a worker entrypoint) is not implemented yet - the
Worker currently serves the Flutter web build only.
