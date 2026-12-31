// Builds the app and assembles build/Zeph.app.
//
//   bun scripts/bundle.ts            # release build
//   bun scripts/bundle.ts --debug    # debug build (faster to compile)
//   bun scripts/bundle.ts --open     # build, then launch it
//   bun scripts/bundle.ts --version 0.2.0
//                                    # release build: that version, and the
//                                    # in-app updater on (specs/10-updates.md);
//                                    # 0.2.0-rc.1 for a release candidate
//
// Needs libghostty first: `bun scripts/build-libghostty.ts`.
// The bundle is signed ad hoc, so it runs on this Mac only.

import { $ } from "bun";
import { existsSync } from "node:fs";
import { mkdir, rm, cp, writeFile } from "node:fs/promises";
import { join } from "node:path";

// App identity lives here.
const APP_NAME = "Zeph";
const BUNDLE_ID = "io.interaction-dynamics.zeph";
// major.minor of the releases too: the release workflow adds its run number as the patch
// (.github/workflows/macos-release.yml). Bump it to start a new series.
const DEV_VERSION = "0.1.0";
const MIN_MACOS = "14.0";

const root = join(import.meta.dir, "..");
const debug = process.argv.includes("--debug");
const open = process.argv.includes("--open");
const config = debug ? "debug" : "release";
const versionArg = process.argv.indexOf("--version");
const releaseVersion = versionArg > 0 ? process.argv[versionArg + 1] : undefined;
if (releaseVersion !== undefined && !/^\d+\.\d+\.\d+(-rc\.\d+)?$/.test(releaseVersion)) {
  console.error("--version needs major.minor.patch, e.g. 0.2.0, or 0.2.0-rc.1");
  process.exit(1);
}
const VERSION = releaseVersion ?? DEV_VERSION;
// macOS only takes numbers here; the "-rc.1" shows in the version users see.
const BUILD_VERSION = VERSION.replace(/-rc\.\d+$/, "");

const ghosttyShare = join(root, "Vendor", "ghostty", "share");
if (!existsSync(join(root, "Vendor", "ghostty", "GhosttyKit.xcframework"))) {
  console.error("libghostty is missing. Run: bun scripts/build-libghostty.ts");
  process.exit(1);
}

console.log(`Building (${config})…`);
await $`swift build -c ${config} --product ${APP_NAME}`.cwd(root);
const binDir = (await $`swift build -c ${config} --show-bin-path`.cwd(root).text()).trim();

const app = join(root, "build", `${APP_NAME}.app`);
const contents = join(app, "Contents");
const resources = join(contents, "Resources");
await rm(app, { recursive: true, force: true });
await mkdir(join(contents, "MacOS"), { recursive: true });
await mkdir(resources, { recursive: true });

await cp(join(binDir, APP_NAME), join(contents, "MacOS", APP_NAME));

// Ghostty resources: themes, and terminfo next to them (libghostty looks for
// ../terminfo from its resources dir). Ghostty's own shell integration is left
// out: we ship our own (Resources/shell-integration).
await cp(join(ghosttyShare, "ghostty", "themes"), join(resources, "ghostty", "themes"), { recursive: true });
await cp(join(ghosttyShare, "terminfo"), join(resources, "terminfo"), { recursive: true });
await cp(join(root, "Resources", "shell-integration"), join(resources, "shell-integration"), { recursive: true });
// App icon (Dock, Finder, About window). Rebuilt from AppIcon.svg by scripts/app-icon.ts.
await cp(join(root, "Resources", "AppIcon.icns"), join(resources, "AppIcon.icns"));
// Public key the updater checks release zips against (scripts/release-keys.ts).
const updateKey = join(root, "Resources", "update-public-key.txt");
if (existsSync(updateKey)) await cp(updateKey, join(resources, "update-public-key.txt"));
else if (releaseVersion) throw new Error("Resources/update-public-key.txt is missing: run bun scripts/release-keys.ts");

await writeFile(
  join(contents, "Info.plist"),
  `<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>${APP_NAME}</string>
  <key>CFBundleDisplayName</key><string>${APP_NAME}</string>
  <key>CFBundleExecutable</key><string>${APP_NAME}</string>
  <key>CFBundleIdentifier</key><string>${BUNDLE_ID}</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>${VERSION}</string>
  <key>CFBundleVersion</key><string>${BUILD_VERSION}</string>
  <key>LSMinimumSystemVersion</key><string>${MIN_MACOS}</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>NSPrincipalClass</key><string>NSApplication</string>
  <key>NSSupportsAutomaticGraphicsSwitching</key><true/>
  <key>ZephReleaseBuild</key><${releaseVersion ? "true" : "false"}/>
</dict>
</plist>
`,
);

await $`codesign --force --deep --sign - ${app}`.quiet();
console.log(`Done: ${app}`);

if (open) await $`open ${app}`;
