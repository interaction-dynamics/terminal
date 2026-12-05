Zeph, the terminal for macOS, built from `master`.

## Install

1. Download **Zeph-{version}.zip**, unzip it and move **Zeph.app** to Applications.
2. The app is ad-hoc signed but **not notarized**, so on first launch macOS says it could not verify Zeph is free of malware. Either:
   - Click **Done**, open **System Settings › Privacy & Security**, scroll down and click **Open Anyway** next to Zeph, then confirm; or
   - Run `xattr -dr com.apple.quarantine /Applications/Zeph.app` in a terminal.

   Right-click → **Open** no longer skips this check on macOS 15 and later.

Already installed? The app checks for updates every day; choose **Check for Updates…** in the app menu to install this version now.
Apple silicon, macOS 14 or later.

SHA-256: `{sha256}`
