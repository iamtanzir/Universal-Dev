// Checks for the SVG branding pipeline output.
//
//   cd tool/svg-icons && npm install && npm test
//
// Fails (exit 1) when an expected asset is missing or has the wrong size.
import fs from 'node:fs';
import path from 'node:path';
import sharp from 'sharp';

const ROOT = path.resolve(import.meta.dirname, '../..');
let failures = 0;

function check(cond, msg) {
  if (!cond) {
    console.error('FAIL: ' + msg);
    failures++;
  }
}

async function dims(rel) {
  const p = path.join(ROOT, rel);
  if (!fs.existsSync(p)) {
    check(false, 'missing ' + rel);
    return null;
  }
  const m = await sharp(p).metadata();
  return { w: m.width, h: m.height };
}

// Ad-network / IAB sizes.
for (const [w, h] of [
  [320, 50], [320, 100], [300, 250], [336, 280], [468, 60], [728, 90],
  [970, 90], [970, 250], [120, 600], [160, 600], [300, 600], [250, 250], [200, 200],
]) {
  const d = await dims(`branding/exports/ads/${w}x${h}.png`);
  if (d) check(d.w === w && d.h === h, `ads ${w}x${h} is ${d.w}x${d.h}`);
}

// Social sizes.
for (const [w, h] of [
  [1200, 628], [1080, 1080], [1080, 1920], [1500, 500], [1280, 720], [2560, 1440],
]) {
  const d = await dims(`branding/exports/social/${w}x${h}.png`);
  if (d) check(d.w === w && d.h === h, `social ${w}x${h} is ${d.w}x${d.h}`);
}

// Store / repo banners.
for (const [name, w, h] of [
  ['play-feature-graphic', 1024, 500],
  ['open-graph', 1200, 630],
  ['github-social', 1280, 640],
  ['readme-hero', 1600, 900],
]) {
  const d = await dims(`branding/exports/store/${name}-${w}x${h}.png`);
  if (d) check(d.w === w && d.h === h, `store ${name} is ${d.w}x${d.h}`);
}

// Platform icons.
for (const [rel, size] of Object.entries({
  'samples/flutter-starter/assets/icon/app_icon.png': 1024,
  'extension/icons/icon-16.png': 16,
  'extension/icons/icon-32.png': 32,
  'extension/icons/icon-48.png': 48,
  'extension/icons/icon-128.png': 128,
})) {
  const d = await dims(rel);
  if (d) check(d.w === size && d.h === size, `${rel} is ${d.w}x${d.h}`);
}

// Android mipmaps.
for (const [k, size] of Object.entries({ mdpi: 48, hdpi: 72, xhdpi: 96, xxhdpi: 144, xxxhdpi: 192 })) {
  const d = await dims(`samples/flutter-starter/android/app/src/main/res/mipmap-${k}/ic_launcher.png`);
  if (d) check(d.w === size && d.h === size, `android ${k} is ${d.w}x${d.h}`);
}

// iOS icon set completeness.
const iosDir = path.join(ROOT, 'samples/flutter-starter/ios/Runner/Assets.xcassets/AppIcon.appiconset');
const iosPngs = fs.readdirSync(iosDir).filter((f) => f.endsWith('.png'));
check(iosPngs.length === 15, `iOS icon count is ${iosPngs.length}, expected 15`);

// Container headers.
const ico = fs.readFileSync(path.join(ROOT, 'samples/flutter-starter/windows/runner/resources/app_icon.ico'));
check(ico[0] === 0 && ico[1] === 0 && ico[2] === 1 && ico[3] === 0, 'ICO header is invalid');

const icns = fs.readFileSync(
  path.join(ROOT, 'samples/flutter-starter/macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon.icns'),
);
check(icns.toString('ascii', 0, 4) === 'icns', 'ICNS magic is invalid');

// Master SVG must stay the single source.
check(fs.existsSync(path.join(ROOT, 'branding/universal-dev.svg')), 'master SVG missing');

if (failures) {
  console.error(`${failures} SVG pipeline check(s) failed`);
  process.exit(1);
}
console.log('SVG pipeline checks passed');
