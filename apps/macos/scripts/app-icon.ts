// Rebuilds Resources/AppIcon.icns from Resources/AppIcon.svg.
//
//   bun scripts/app-icon.ts
//
// Run it after changing the SVG and commit both files: bundle.ts only copies
// the .icns, so building the app needs neither Chrome nor this script.
// Needs Google Chrome (to render the SVG: its masks and gradients are beyond
// sips and ImageMagick's own renderer), sips and iconutil (both ship with macOS).

import { $ } from "bun";
import { existsSync } from "node:fs";
import { mkdtemp, mkdir, rm } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { pathToFileURL } from "node:url";

const CHROME = process.env.CHROME ?? "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome";
// Every size iconutil expects in an .iconset, with its @2x variant.
const SIZES = [16, 32, 128, 256, 512];

const root = join(import.meta.dir, "..");
const svg = join(root, "Resources", "AppIcon.svg");
const icns = join(root, "Resources", "AppIcon.icns");

if (!existsSync(CHROME)) {
  console.error(`Chrome not found at ${CHROME}. Install it or set CHROME to its binary.`);
  process.exit(1);
}

const work = await mkdtemp(join(tmpdir(), "zeph-icon-"));
try {
  const master = join(work, "icon_1024.png");
  await $`${CHROME} --headless --disable-gpu --hide-scrollbars --force-device-scale-factor=1 --default-background-color=00000000 --window-size=1024,1024 --screenshot=${master} ${pathToFileURL(svg).href}`.quiet();

  const iconset = join(work, "AppIcon.iconset");
  await mkdir(iconset);
  for (const size of SIZES) {
    await $`sips -z ${size} ${size} ${master} --out ${join(iconset, `icon_${size}x${size}.png`)}`.quiet();
    await $`sips -z ${size * 2} ${size * 2} ${master} --out ${join(iconset, `icon_${size}x${size}@2x.png`)}`.quiet();
  }
  await $`iconutil --convert icns --output ${icns} ${iconset}`;
  console.log(`Done: ${icns}`);
} finally {
  await rm(work, { recursive: true, force: true });
}
