// Render branding/universal-dev.svg into every platform icon, adaptive icon,
// ad-banner size and store/social banner.
//
//   cd tool/svg-icons && npm install && node render.mjs
//
// SVG-first: one structured, editable vector is the master; every raster is
// rendered from it at the exact target size (no upscaling).
//
// The mark used inside banners is extracted from the master between
// <!-- mark:start --> and <!-- mark:end -->, so there is a single source.

import fs from 'node:fs';
import path from 'node:path';
import sharp from 'sharp';

const ROOT = path.resolve(import.meta.dirname, '../..');
const SVG_PATH = path.join(ROOT, 'branding/universal-dev.svg');
const svgSource = fs.readFileSync(SVG_PATH, 'utf8');

const MARK = (svgSource.match(/<!-- mark:start -->([\s\S]*?)<!-- mark:end -->/) || [])[1];
if (!MARK) throw new Error('mark not found in branding/universal-dev.svg');

// Visual bounding box of the mark inside the 1024 viewBox (from the paths).
const MARK_BOX = { x: 192, y: 296, w: 640, h: 392 };

const BRAND = {
  from: '#4F46E5',
  to: '#7C3AED',
  accent: '#34D399',
};

const FONT = "Segoe UI, SF Pro Display, Roboto, Helvetica, Arial, sans-serif";

const written = [];
const track = (p) => written.push(path.relative(ROOT, p));

function svgAt(size) {
  return svgSource
    .replace(/width="\d+"/, `width="${size}"`)
    .replace(/height="\d+"/, `height="${size}"`);
}

async function render(svg, w, h, outPath) {
  fs.mkdirSync(path.dirname(outPath), { recursive: true });
  await sharp(Buffer.from(svg))
    .resize(w, h, { fit: 'contain', background: { r: 0, g: 0, b: 0, alpha: 0 } })
    .png({ compressionLevel: 9 })
    .toFile(outPath);
  track(outPath);
}

async function buf(svg, w, h) {
  return sharp(Buffer.from(svg))
    .resize(w, h, { fit: 'contain' })
    .png({ compressionLevel: 9 })
    .toBuffer();
}

const png = (size, out) => render(svgAt(size), size, size, out);

// ── containers ───────────────────────────────────────────────────────────────
function ico(entries) {
  const header = Buffer.alloc(6);
  header.writeUInt16LE(0, 0);
  header.writeUInt16LE(1, 2);
  header.writeUInt16LE(entries.length, 4);

  const dir = Buffer.alloc(16 * entries.length);
  let offset = 6 + dir.length;
  entries.forEach((e, i) => {
    const b = i * 16;
    const dim = e.size >= 256 ? 0 : e.size;
    dir.writeUInt8(dim, b);
    dir.writeUInt8(dim, b + 1);
    dir.writeUInt8(0, b + 2);
    dir.writeUInt8(0, b + 3);
    dir.writeUInt16LE(1, b + 4);
    dir.writeUInt16LE(32, b + 6);
    dir.writeUInt32LE(e.png.length, b + 8);
    dir.writeUInt32LE(offset, b + 12);
    offset += e.png.length;
  });

  return Buffer.concat([header, dir, ...entries.map((e) => e.png)]);
}

function icns(entries) {
  const chunks = entries.map((e) => {
    const head = Buffer.alloc(8);
    head.write(e.type, 0, 4, 'ascii');
    head.writeUInt32BE(e.png.length + 8, 4);
    return Buffer.concat([head, e.png]);
  });
  const body = Buffer.concat(chunks);
  const head = Buffer.alloc(8);
  head.write('icns', 0, 4, 'ascii');
  head.writeUInt32BE(body.length + 8, 4);
  return Buffer.concat([head, body]);
}

// ── helpers ──────────────────────────────────────────────────────────────────
function markGroup(cx, cy, targetH) {
  const s = targetH / MARK_BOX.h;
  const tx = cx - (MARK_BOX.x + MARK_BOX.w / 2) * s;
  const ty = cy - (MARK_BOX.y + MARK_BOX.h / 2) * s;
  return `<g transform="translate(${tx.toFixed(2)} ${ty.toFixed(2)}) scale(${s.toFixed(4)})">${MARK}</g>`;
}

function background(w, h, rx = 0) {
  const m = Math.max(w, h);
  return `
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="#6366F1"/>
      <stop offset="0.45" stop-color="#7C3AED"/>
      <stop offset="1" stop-color="#C026D3"/>
    </linearGradient>
    <linearGradient id="txt" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#FFFFFF"/>
      <stop offset="1" stop-color="#DBEAFE"/>
    </linearGradient>
    <radialGradient id="orbA">
      <stop offset="0" stop-color="#22D3EE" stop-opacity="0.50"/>
      <stop offset="1" stop-color="#22D3EE" stop-opacity="0"/>
    </radialGradient>
    <radialGradient id="orbB">
      <stop offset="0" stop-color="#F59E0B" stop-opacity="0.40"/>
      <stop offset="1" stop-color="#F59E0B" stop-opacity="0"/>
    </radialGradient>
    <radialGradient id="orbC">
      <stop offset="0" stop-color="#EC4899" stop-opacity="0.38"/>
      <stop offset="1" stop-color="#EC4899" stop-opacity="0"/>
    </radialGradient>
    <pattern id="dots" width="26" height="26" patternUnits="userSpaceOnUse">
      <circle cx="2" cy="2" r="1.4" fill="#FFFFFF" opacity="0.16"/>
    </pattern>
  </defs>
  <rect x="0" y="0" width="${w}" height="${h}" rx="${rx}" fill="url(#bg)"/>
  <circle cx="${(w * 0.88).toFixed(1)}" cy="${(h * 0.05).toFixed(1)}" r="${(m * 0.38).toFixed(1)}" fill="url(#orbA)"/>
  <circle cx="${(w * 0.08).toFixed(1)}" cy="${(h * 0.95).toFixed(1)}" r="${(m * 0.42).toFixed(1)}" fill="url(#orbB)"/>
  <circle cx="${(w * 0.55).toFixed(1)}" cy="${(h * 1.05).toFixed(1)}" r="${(m * 0.30).toFixed(1)}" fill="url(#orbC)"/>
  <rect x="0" y="0" width="${w}" height="${h}" fill="url(#dots)"/>`;
}

/** Glassmorphism panel inset inside the banner. */
function glassPanel(w, h) {
  const inset = Math.max(5, Math.round(Math.min(w, h) * 0.07));
  const rx = Math.max(6, Math.round(Math.min(w, h) * 0.14));
  const x2 = w - inset;
  return `
  <rect x="${inset}" y="${inset}" width="${w - inset * 2}" height="${h - inset * 2}" rx="${rx}"
        fill="#FFFFFF" fill-opacity="0.10" stroke="#FFFFFF" stroke-opacity="0.30" stroke-width="1.5"/>
  <rect x="${inset + 2}" y="${inset + 2}" width="${w - inset * 2 - 4}" height="${h - inset * 2 - 4}" rx="${Math.max(4, rx - 2)}"
        fill="none" stroke="#FFFFFF" stroke-opacity="0.12" stroke-width="1"/>
  <path d="M ${inset + rx} ${inset + 1.5} H ${x2 - rx}" stroke="#FFFFFF" stroke-opacity="0.5" stroke-width="1.5" fill="none"/>`;
}

/** Mark with a fake-3D extrusion: two offset shadow layers under the flat mark. */
function markGroup3d(cx, cy, targetH) {
  const s = targetH / MARK_BOX.h;
  const baseX = cx - (MARK_BOX.x + MARK_BOX.w / 2) * s;
  const baseY = cy - (MARK_BOX.y + MARK_BOX.h / 2) * s;
  const layers = [
    { dx: targetH * 0.045, dy: targetH * 0.055, color: '#1E1B4B', opacity: 0.38 },
    { dx: targetH * 0.022, dy: targetH * 0.028, color: '#818CF8', opacity: 0.55 },
  ];
  const shadows = layers.map((l) =>
    `<g transform="translate(${(baseX + l.dx).toFixed(2)} ${(baseY + l.dy).toFixed(2)}) scale(${s.toFixed(4)})" opacity="${l.opacity}">${MARK.replaceAll('#FFFFFF', l.color).replaceAll('#34D399', l.color)}</g>`
  );
  return shadows.join('\n') + '\n' + markGroup(cx, cy, targetH);
}

function escapeXml(s) {
  return s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
}

/** Greedy word wrap using an average glyph width estimate. */
function wrap(text, fontSize, maxWidth) {
  const perChar = fontSize * 0.55;
  const maxChars = Math.max(4, Math.floor(maxWidth / perChar));
  const words = text.split(/\s+/);
  const lines = [];
  let line = '';
  for (const word of words) {
    const next = line ? line + ' ' + word : word;
    if (next.length > maxChars && line) {
      lines.push(line);
      line = word;
    } else {
      line = next;
    }
  }
  if (line) lines.push(line);
  return lines;
}

/** Shrink font until the wrapped text fits the available width and line budget. */
function fitText(text, avail, maxSize, maxLines) {
  let size = Math.max(9, Math.round(maxSize));
  let lines = wrap(text, size, avail);
  while (size > 9) {
    const longest = lines.reduce((m, l) => Math.max(m, l.length), 0);
    if (lines.length <= maxLines && longest * size * 0.62 <= avail) break;
    size = Math.max(9, Math.floor(size * 0.88));
    lines = wrap(text, size, avail);
  }
  return { size, lines };
}

/** Banner: full-bleed gradient, mark, wrapped title, optional tagline. */
function bannerSvg(w, h, { title = 'Universal Dev', tagline = 'Free - Every platform', withText = true } = {}) {
  const parts = [background(w, h, 0), glassPanel(w, h)];
  const pad = Math.max(8, Math.round(Math.min(w, h) * 0.10));
  const wide = w >= h * 1.6;

  if (wide) {
    const markAspect = MARK_BOX.w / MARK_BOX.h;
    const markH = Math.max(16, Math.min(Math.round(h * 0.64), Math.floor((w * 0.38) / markAspect)));
    const markW = Math.round((markH * MARK_BOX.w) / MARK_BOX.h);
    const markCx = pad + Math.round(markW / 2);
    parts.push(markGroup3d(markCx, h / 2, markH));

    if (withText) {
      const textLeft = markCx + Math.round(markW / 2) + Math.round(h * 0.10);
      const avail = Math.max(40, w - textLeft - pad);

      const fit = fitText(title, avail, Math.round(h * 0.27), 2);
      const size = fit.size;
      const lines = fit.lines;

      let tagSize = Math.max(8, Math.round(size * 0.52));
      let tagLines = tagline && h >= 80 ? wrap(tagline, tagSize, avail) : [];
      while (tagLines.length && tagSize > 8) {
        const longest = tagLines.reduce((m, l) => Math.max(m, l.length), 0);
        if (longest * tagSize * 0.58 <= avail) break;
        tagSize = Math.max(8, Math.floor(tagSize * 0.88));
        tagLines = wrap(tagline, tagSize, avail);
      }
      const lineH = size * 1.18;
      const tagLineH = tagSize * 1.35;
      const blockH = lines.length * lineH + (tagLines.length ? size * 0.45 + tagLines.length * tagLineH : 0);

      let y = h / 2 - blockH / 2 + size * 0.85;
      parts.push('<g text-anchor="start">');
      lines.forEach((line, i) => {
        parts.push(`<text x="${textLeft}" y="${Math.round(y + i * lineH)}" font-family="${FONT}" font-size="${size}" font-weight="700" letter-spacing="-0.5" fill="url(#txt)">${escapeXml(line)}</text>`);
      });
      let ty = y + Math.max(0, lines.length - 1) * lineH + size * 0.6 + tagSize;
      tagLines.forEach((line, i) => {
        parts.push(`<text x="${textLeft}" y="${Math.round(ty + i * tagLineH)}" font-family="${FONT}" font-size="${tagSize}" font-weight="500" fill="#E9E6FF">${escapeXml(line)}</text>`);
      });
      parts.push('</g>');
    }
  } else {
    const availW = Math.max(24, w - pad * 2);
    const markAspect = MARK_BOX.w / MARK_BOX.h;

    let markH = Math.round(h * 0.28);
    markH = Math.min(markH, Math.floor(availW / markAspect));
    markH = Math.max(markH, 20);

    const fit = fitText(title, availW, Math.round(Math.min(h * 0.055, w * 0.13)), 3);
    const size = fit.size;
    const lines = withText ? fit.lines : [];

    let tagSize = Math.max(8, Math.round(size * 0.6));
    let tagLines = withText && tagline && h >= 380 ? wrap(tagline, tagSize, availW) : [];
    while (tagLines.length && tagSize > 8) {
      const longest = tagLines.reduce((m, l) => Math.max(m, l.length), 0);
      if (longest * tagSize * 0.58 <= availW) break;
      tagSize = Math.max(8, Math.floor(tagSize * 0.88));
      tagLines = wrap(tagline, tagSize, availW);
    }
    const lineH = size * 1.22;
    const tagLineH = tagSize * 1.3;
    const textGap = Math.round(size * 0.9);

    const blockH =
      markH +
      (withText ? textGap + lines.length * lineH + (tagLines.length ? size * 0.6 + tagLines.length * tagLineH : 0) : 0);
    const startY = Math.round((h - blockH) / 2);
    const markCy = startY + markH / 2;

    parts.push(markGroup3d(w / 2, markCy, markH));

    if (withText) {
      let y = startY + markH + textGap + size * 0.85;
      lines.forEach((line, i) => {
        parts.push(`<text x="${w / 2}" y="${Math.round(y + i * lineH)}" text-anchor="middle" font-family="${FONT}" font-size="${size}" font-weight="700" letter-spacing="-0.5" fill="url(#txt)">${escapeXml(line)}</text>`);
      });
      let ty = y + Math.max(0, lines.length - 1) * lineH + size * 0.7 + tagSize;
      tagLines.forEach((line, i) => {
        parts.push(`<text x="${w / 2}" y="${Math.round(ty + i * tagLineH)}" text-anchor="middle" font-family="${FONT}" font-size="${tagSize}" font-weight="500" fill="#E9E6FF">${escapeXml(line)}</text>`);
      });
    }
  }

  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${w} ${h}" width="${w}" height="${h}">${parts.join('\n')}</svg>`;
}

/** Android adaptive foreground: transparent 108dp canvas, mark inside the 72dp safe zone. */
function adaptiveForegroundSvg(size, color = '#FFFFFF') {
  const safe = size * (72 / 108) * 0.92;
  const markH = safe * 0.55;
  const mark = markGroup(size / 2, size / 2, markH)
    .replace(/stroke="#FFFFFF"/g, `stroke="${color}"`)
    .replace(/fill="#34D399"/g, `fill="${color}"`);
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${size} ${size}" width="${size}" height="${size}">${mark}</svg>`;
}

/** Round launcher icon: circular gradient with the mark. */
function roundSvg(size) {
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${size} ${size}" width="${size}" height="${size}">
  <defs><linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
    <stop offset="0" stop-color="${BRAND.from}"/><stop offset="1" stop-color="${BRAND.to}"/>
  </linearGradient></defs>
  <circle cx="${size / 2}" cy="${size / 2}" r="${size / 2}" fill="url(#bg)"/>
  ${markGroup(size / 2, size / 2, size * 0.30)}</svg>`;
}

// ── 1. platform icons ────────────────────────────────────────────────────────
const app = path.join(ROOT, 'samples/flutter-starter');
const androidRes = path.join(app, 'android/app/src/main/res');
const iosSet = path.join(app, 'ios/Runner/Assets.xcassets/AppIcon.appiconset');
const macSet = path.join(app, 'macos/Runner/Assets.xcassets/AppIcon.appiconset');
const web = path.join(app, 'web');

await png(1024, path.join(app, 'assets/icon/app_icon.png'));

const DENSITIES = { mdpi: 48, hdpi: 72, xhdpi: 96, xxhdpi: 144, xxxhdpi: 192 };
for (const [d, size] of Object.entries(DENSITIES)) {
  await png(size, path.join(androidRes, `mipmap-${d}/ic_launcher.png`));
  await render(roundSvg(size), size, size, path.join(androidRes, `mipmap-${d}/ic_launcher_round.png`));
  // adaptive foreground: 108dp canvas
  const fg = Math.round(size * (108 / 48));
  await render(adaptiveForegroundSvg(fg), fg, fg, path.join(androidRes, `mipmap-${d}/ic_launcher_foreground.png`));
  await render(adaptiveForegroundSvg(fg, '#FFFFFF'), fg, fg, path.join(androidRes, `mipmap-${d}/ic_launcher_monochrome.png`));
}

const iosSizes = {
  'Icon-App-20x20@1x.png': 20, 'Icon-App-20x20@2x.png': 40, 'Icon-App-20x20@3x.png': 60,
  'Icon-App-29x29@1x.png': 29, 'Icon-App-29x29@2x.png': 58, 'Icon-App-29x29@3x.png': 87,
  'Icon-App-40x40@1x.png': 40, 'Icon-App-40x40@2x.png': 80, 'Icon-App-40x40@3x.png': 120,
  'Icon-App-60x60@2x.png': 120, 'Icon-App-60x60@3x.png': 180,
  'Icon-App-76x76@1x.png': 76, 'Icon-App-76x76@2x.png': 152,
  'Icon-App-83.5x83.5@2x.png': 167, 'Icon-App-1024x1024@1x.png': 1024,
};
for (const [name, size] of Object.entries(iosSizes)) {
  await png(size, path.join(iosSet, name));
}

for (const size of [16, 32, 64, 128, 256, 512, 1024]) {
  await png(size, path.join(macSet, `app_icon_${size}.png`));
}

for (const [rel, size] of Object.entries({
  'favicon.png': 64,
  'icons/Icon-192.png': 192,
  'icons/Icon-512.png': 512,
  'icons/Icon-maskable-192.png': 192,
  'icons/Icon-maskable-512.png': 512,
})) {
  await png(size, path.join(web, rel));
}

{
  const entries = [];
  for (const size of [16, 24, 32, 48, 64, 128, 256]) entries.push({ size, png: await buf(svgAt(size), size, size) });
  const p = path.join(app, 'windows/runner/resources/app_icon.ico');
  fs.writeFileSync(p, ico(entries));
  track(p);
}

{
  const map = [
    ['icp4', 16], ['icp5', 32], ['ic07', 128], ['ic08', 256], ['ic09', 512],
    ['ic10', 1024], ['ic11', 64], ['ic12', 64], ['ic13', 512], ['ic14', 512],
  ];
  const entries = [];
  for (const [type, size] of map) entries.push({ type, png: await buf(svgAt(size), size, size) });
  const p = path.join(macSet, 'app_icon.icns');
  fs.writeFileSync(p, icns(entries));
  track(p);
}

// Browser-extension icons (Chrome, Edge, Brave, Opera, Vivaldi, Firefox).
for (const size of [16, 32, 48, 128]) {
  await png(size, path.join(ROOT, 'extension/icons', `icon-${size}.png`));
}

// ── 2. adaptive-icon XML + manifest color ────────────────────────────────────
{
  const anydpi = path.join(androidRes, 'mipmap-anydpi-v26');
  fs.mkdirSync(anydpi, { recursive: true });

  const adaptive = `<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome"/>
</adaptive-icon>
`;
  for (const name of ['ic_launcher.xml', 'ic_launcher_round.xml']) {
    const p = path.join(anydpi, name);
    fs.writeFileSync(p, adaptive);
    track(p);
  }

  const values = path.join(androidRes, 'values');
  fs.mkdirSync(values, { recursive: true });
  const colorXml = `<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">${BRAND.from}</color>
</resources>
`;
  const p = path.join(values, 'ic_launcher_background.xml');
  fs.writeFileSync(p, colorXml);
  track(p);
}

// ── 3. ad-banner sizes (all standard IAB / ad-network sizes) ────────────────
const AD_SIZES = [
  [320, 50], [320, 100], [300, 250], [336, 280], [468, 60], [728, 90],
  [970, 90], [970, 250], [120, 600], [160, 600], [300, 600], [250, 250],
  [200, 200],
];

// ── 4. social / network creative sizes ───────────────────────────────────────
const SOCIAL_SIZES = [
  [1200, 628],   // link ad / Open Graph
  [1080, 1080],  // square post
  [1080, 1920],  // story
  [1500, 500],   // X / Twitter header
  [1280, 720],   // YouTube thumbnail
  [2560, 1440],  // YouTube channel art
];

// ── 5. store / repo banners ──────────────────────────────────────────────────
const STORE_SIZES = [
  [1024, 500, 'play-feature-graphic'],
  [1200, 630, 'open-graph'],
  [1280, 640, 'github-social'],
  [1600, 900, 'readme-hero'],
];

// Detect once whether SVG text actually rasterizes in this environment.
async function textRenders() {
  const a = await buf(bannerSvg(728, 90, { withText: true }), 728, 90);
  const b = await buf(bannerSvg(728, 90, { withText: false }), 728, 90);
  return !a.equals(b);
}

const TEXT_OK = await textRenders();
if (!TEXT_OK) {
  console.warn('WARNING: SVG text did not rasterize here; banners are rendered without text.');
}

for (const [w, h] of AD_SIZES) {
  await render(bannerSvg(w, h, { withText: TEXT_OK }), w, h,
    path.join(ROOT, 'branding/exports/ads', `${w}x${h}.png`));
}
for (const [w, h] of SOCIAL_SIZES) {
  await render(bannerSvg(w, h, { withText: TEXT_OK }), w, h,
    path.join(ROOT, 'branding/exports/social', `${w}x${h}.png`));
}
for (const [w, h, name] of STORE_SIZES) {
  await render(bannerSvg(w, h, { withText: TEXT_OK }), w, h,
    path.join(ROOT, 'branding/exports/store', `${name}-${w}x${h}.png`));
}

console.log(`Rendered ${written.length} assets from branding/universal-dev.svg:`);
for (const w of written) console.log('  ' + w);
