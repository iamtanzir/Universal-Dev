// Render branding/universal-dev.svg into every platform icon.
//
//   cd tool/svg-icons && npm install && node render.mjs
//
// SVG-first (learned from SVG-anything generation): one structured, editable
// vector is the master; every raster is derived from it at the exact target
// size, so there is no upscaling blur and no per-platform redraw.

import fs from 'node:fs';
import path from 'node:path';
import sharp from 'sharp';

const ROOT = path.resolve(import.meta.dirname, '../..');
const SVG_PATH = path.join(ROOT, 'branding/universal-dev.svg');
const svgSource = fs.readFileSync(SVG_PATH, 'utf8');

/** Render the master SVG at an exact pixel size (viewBox keeps it crisp). */
function svgAt(size) {
  return svgSource
    .replace(/width="\d+"/, `width="${size}"`)
    .replace(/height="\d+"/, `height="${size}"`);
}

async function png(size, outPath) {
  fs.mkdirSync(path.dirname(outPath), { recursive: true });
  await sharp(Buffer.from(svgAt(size)), { density: 72 })
    .resize(size, size, { fit: 'contain', background: { r: 0, g: 0, b: 0, alpha: 0 } })
    .png({ compressionLevel: 9 })
    .toFile(outPath);
}

async function pngBuffer(size) {
  return sharp(Buffer.from(svgAt(size)))
    .resize(size, size, { fit: 'contain' })
    .png({ compressionLevel: 9 })
    .toBuffer();
}

/** ICO container with PNG-compressed entries (Windows Vista+). */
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

/** ICNS container with PNG entries (macOS 10.7+). */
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

const app = path.join(ROOT, 'templates/starter');
const androidRes = path.join(app, 'android/app/src/main/res');
const iosSet = path.join(app, 'ios/Runner/Assets.xcassets/AppIcon.appiconset');
const macSet = path.join(app, 'macos/Runner/Assets.xcassets/AppIcon.appiconset');
const web = path.join(app, 'web');

const written = [];
const track = (p) => written.push(path.relative(ROOT, p));

// 1. Master PNG used by the Flutter app and the Tauri icon generator.
await png(1024, path.join(app, 'assets/icon/app_icon.png'));
track(path.join(app, 'assets/icon/app_icon.png'));

// 2. Android mipmaps.
for (const [d, size] of Object.entries({ mdpi: 48, hdpi: 72, xhdpi: 96, xxhdpi: 144, xxxhdpi: 192 })) {
  const p = path.join(androidRes, `mipmap-${d}/ic_launcher.png`);
  await png(size, p);
  track(p);
}

// 3. iOS AppIcon set.
const iosSizes = {
  'Icon-App-20x20@1x.png': 20, 'Icon-App-20x20@2x.png': 40, 'Icon-App-20x20@3x.png': 60,
  'Icon-App-29x29@1x.png': 29, 'Icon-App-29x29@2x.png': 58, 'Icon-App-29x29@3x.png': 87,
  'Icon-App-40x40@1x.png': 40, 'Icon-App-40x40@2x.png': 80, 'Icon-App-40x40@3x.png': 120,
  'Icon-App-60x60@2x.png': 120, 'Icon-App-60x60@3x.png': 180,
  'Icon-App-76x76@1x.png': 76, 'Icon-App-76x76@2x.png': 152,
  'Icon-App-83.5x83.5@2x.png': 167, 'Icon-App-1024x1024@1x.png': 1024,
};
for (const [name, size] of Object.entries(iosSizes)) {
  const p = path.join(iosSet, name);
  await png(size, p);
  track(p);
}

// 4. macOS AppIcon set.
for (const size of [16, 32, 64, 128, 256, 512, 1024]) {
  const p = path.join(macSet, `app_icon_${size}.png`);
  await png(size, p);
  track(p);
}

// 5. Web icons.
for (const [rel, size] of Object.entries({
  'favicon.png': 64,
  'icons/Icon-192.png': 192,
  'icons/Icon-512.png': 512,
  'icons/Icon-maskable-192.png': 192,
  'icons/Icon-maskable-512.png': 512,
})) {
  const p = path.join(web, rel);
  await png(size, p);
  track(p);
}

// 6. Windows .ico.
{
  const sizes = [16, 24, 32, 48, 64, 128, 256];
  const entries = [];
  for (const size of sizes) entries.push({ size, png: await pngBuffer(size) });
  const p = path.join(app, 'windows/runner/resources/app_icon.ico');
  fs.writeFileSync(p, ico(entries));
  track(p);
}

// 7. macOS .icns (Tauri CLI also regenerates its own copy).
{
  const entries = [];
  const map = [
    ['icp4', 16], ['icp5', 32], ['ic07', 128], ['ic08', 256], ['ic09', 512],
    ['ic10', 1024], ['ic11', 64], ['ic12', 64], ['ic13', 512], ['ic14', 512],
  ];
  for (const [type, size] of map) entries.push({ type, png: await pngBuffer(size) });
  const p = path.join(macSet, 'app_icon.icns');
  fs.writeFileSync(p, icns(entries));
  track(p);
}

console.log(`Rendered ${written.length} icons from branding/universal-dev.svg:`);
for (const w of written) console.log('  ' + w);
