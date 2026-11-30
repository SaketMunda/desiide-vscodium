# Desiide patches

Everything that turns VSCodium into Desiide lives in this folder. VSCodium's `prepare_vscode.sh`
sources `apply.sh` (the only change to VSCodium's own scripts) after its own patches, with the
working directory set to the upstream `vscode/` checkout.

| File | What it does |
|---|---|
| `apply.sh` | Hook body: merges `product.json`, copies `resources/` and `src/`, adds the built-in extensions (`desiide-ai` from its `.vsix`, `desiide-app`), stops the Linux `.deb` from registering Microsoft's apt repo, applies `*.patch` in order |
| `product.json` | Branding overlay merged over VSCodium's product.json: name, `applicationName` `desiide`, data folders `.desiide`/`.desiide-server`, `urlProtocol` `desiide`, bundle IDs, fresh Windows GUIDs, issue/docs links |
| `resources/` | App icons (macOS `.icns`, Linux, server/web). Generated; don't edit by hand |
| `src/` | File overlay on upstream `src/`: the editor watermark (letterpress) SVGs and the workbench product icon (`code-icon.svg`), generated; the Welcome page wordmark (`desiide-wordmark.svg`, from `brand/wordmark-paper.svg`) |
| `icons/desiide-icon.svg` | Icon source: the glossy app icon (`brand/app-icon-glossy.svg`, ADR-016/023). `icons/generate.sh` regenerates `resources/`, the watermark and the desiide-ai activity-bar and extension icons (macOS) |
| `01-default-theme.patch` | Default color theme: Desiide Midnight / Desiide Daylight (ADR-023) |
| `base-version` | The VSCodium release this fork is based on (becomes the app version). Bump it with every upstream sync |
| `02-default-layout.patch` | The built-in `desiide-ai` container opens in the secondary side bar, which is visible by default (empty windows too) |
| `03-welcome-wordmark.patch` | Welcome page: the DESIIDE wordmark (mask over `src/…/welcomeGettingStarted/browser/media/desiide-wordmark.svg`) and the tagline "Vibe code, with receipts." |
| `04-webview-microphone.patch` | Voice (ADR-024, VOX-1): `desiide-ai` webviews may use the microphone (audio only); no other extension's webview gets it |
| `extensions/desiide-app/` | App-only built-in extension: the Cmd/Ctrl+L keybinding. No code |

Branding that VSCodium already parameterizes (`APP_NAME`, `BINARY_NAME`, `ORG_NAME`, ...) is set by
`scripts/build-editor.sh` in the Desiide repo, which is the supported way to build.

## Rules
- AI/Jev features never go here: they belong in the `desiide-ai` extension (ADR-002). Patches are
  limited to branding, gallery, default layout, and bundling.
- One concern per patch, named `NN-short-name.patch`, starting with a header: purpose, why the
  extension API can't do it, upstream files touched. `git apply` ignores the header text.
- Generate patches with `git diff` inside `vscode/`. Never hand-edit the `vscode/` tree and leave it.
- Prefer overlays (`product.json`, `resources/`) over diffs: they survive upstream changes.

## Upstream sync
Merge the new VSCodium tag, re-run `scripts/build-editor.sh --clean`, and regenerate any patch that
no longer applies (`git apply --check` in a fresh `vscode/` tells you quickly).
