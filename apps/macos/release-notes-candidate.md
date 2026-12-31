**Release candidate** of Zeph, the terminal for macOS, built from commit {commit} to try a change before it is released. For everyday use, take the [latest release](https://github.com/interaction-dynamics/terminal/releases/latest).

## Install

1. Download **Zeph-{version}.zip**, unzip it and move **Zeph.app** to Applications. It replaces the Zeph you have and keeps your settings and history.
2. The app is ad-hoc signed but **not notarized**, so on first launch macOS says it could not verify Zeph is free of malware. Either:
   - Click **Done**, open **System Settings › Privacy & Security**, scroll down and click **Open Anyway** next to Zeph, then confirm; or
   - Run `xattr -dr com.apple.quarantine /Applications/Zeph.app` in a terminal.

The app never offers a release candidate as an update. Once you run this one, it offers the next release newer than {version} as usual; to go back sooner, install the latest release again.
Apple silicon, macOS 14 or later.

SHA-256: `{sha256}`
