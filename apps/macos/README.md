# Zeph for macOS

The terminal app: Swift, AppKit and libghostty. Start with the [specs](specs/README.md);
agents follow [CLAUDE.md](CLAUDE.md).

Run every command from this folder:

```bash
xcodebuild -downloadComponent MetalToolchain   # once
mise install
bun scripts/build-libghostty.ts                # clones and builds Ghostty v1.4.0 (a few minutes)
bun scripts/bundle.ts --open                   # builds build/Terminal.app and opens it
swift test                                     # logic tests
```

| Folder | Holds |
| --- | --- |
| `Sources/Terminal/` | the app, one folder per feature in `features/` |
| `Tests/` | logic tests |
| `Resources/` | shell integration scripts, update public key |
| `scripts/` | Bun/TypeScript tooling: build libghostty, bundle, release |
| `specs/` | the specs, the source of truth |
| `Vendor/ghostty/` | pinned libghostty build output (built, not committed) |
