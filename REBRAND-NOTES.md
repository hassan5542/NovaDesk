# NovaDesk — rebrand notes

NovaDesk is a fork of **TwinDesk v3.3.3** by Inuka Asith
(https://github.com/InukaAsith/TwinDesk), rebranded by Hassan.
Original code © 2026 Inuka Asith, licensed **GPL-3.0** — see LICENSE.
Do not remove the copyright headers or the LICENSE file: GPL-3.0 requires
keeping the copyright notices, the licence text, and (for a modified
version) a note that the work was changed. This file is that note.

## What was renamed (2026-12-07)

- Text replace `TwinDesk` → `NovaDesk`, `twindesk` → `novadesk`,
  `TWINDESK` → `NOVADESK` in **1,763 files, 14,145 replacements**
  (UI strings in 7 languages, code, docs, workflows, configs).
- **24 paths renamed**: `com/twindesk` → `com/novadesk` (Android),
  `ios/TwinDesk` → `ios/NovaDesk`, `tools/twindesk-mcp` → `tools/novadesk-mcp`,
  `shared/twindesk-notify.js` → `shared/novadesk-notify.js`,
  `relay/twindesk-relay.js` → `relay/novadesk-relay.js`,
  `twindesk-relay.jar` → `novadesk-relay.jar`, logo files, etc.
- New identity:

  | Item | Value |
  |---|---|
  | Display name | NovaDesk |
  | Version (kept) | 3.3.3 |
  | Android package | `com.novadesk.android` |
  | iOS bundle | `com.novadesk.ios` |
  | AltStore source | `com.novadesk.source` |
  | Windows app id | `com.novadesk.windows` |
  | Linux app id | `com.novadesk.linux` |
  | Windows installer | `NovaDesk-Setup-3.3.3.exe` |
  | Android APK | `NovaDesk-3.3.3.apk` / `NovaDesk-3.3.3-full.apk` |
  | mDNS name | `novadesk.local` |
  | Deep link | `novadesk://pair` |
  | Repo (planned) | `github.com/hassan5542/NovaDesk` |

## What still says TwinDesk (intentional)

- `CHANGELOG.md` — release history of the original; do not rewrite history.
- `web/shortcuts/*.shortcut` (3 binary files) — old pairing shortcuts; rebuild them.
- Attribution only: the fork note in README.md and the About-page hints
  ("NovaDesk — a fork of TwinDesk by Inuka Asith").

## What still says inukaasith (intentional)

- ~1,600 `Copyright (C) 2026 inukaasith` file headers — GPL attribution, keep.
- `author`/`maintainer` fields in the Windows/Linux installer configs were
  changed to Hassan (they identify this fork's publisher); the `copyright`
  strings were left as the original author's.

## What still says macshare (legacy internal codename, not the brand)

`macshare` / `MacShare` remain in ~590 places: helper binary names
(`macshare-winhelper`, `macshare-linuxhelper`), the SMB share name, the
settings folder `%APPDATA%\Roaming\MacShare`, the `macshare://` deep link,
and macOS helper bundle ids (`org.macshare.mac.*`). Renaming those is a
separate, riskier job (helper builds, on-disk settings paths, Apple
provisioning). Not user-visible as a brand.

## Still to do (needs Hassan)

- **Logo**: every icon (PNG/ICO/ICNS, incl. the typo'd `teindesk-*.png`
  names in `shared/icon/`) is still the original TwinDesk artwork.
- **Website**: links now point at `github.com/hassan5542/NovaDesk`; no
  website exists yet. `twin-desk.vercel.app` was NOT claimed or copied.
- **Homebrew tap** (`hassan5542/novadesk`) and **APT repo** do not exist yet;
  README's APT block was replaced with a note. The translated first-launch
  texts still mention the planned Homebrew tap.
- **Signing**: Windows workflow defaults to `none` (unsigned). SignPath
  needs NovaDesk's own organisation id (placeholder in
  `.github/workflows/build-windows.yml`). The Store publisher is a
  `CN=TODO-…` placeholder — needs Hassan's own Partner Center account
  and certificate. WinGet id is `Hassan5542.NovaDesk` (needs WINGET_TOKEN).
  Android releases need the `ANDROID_KEYSTORE` secret, otherwise the
  CI build signs with a debug key.
- **Build**: not built in the sandbox (no Java/Gradle here, and Windows/macOS
  builds need their own runners). GitHub Actions is the build route:
  `Build Windows` (windows-2022, Node 20, `npm run dist -- x64 arm64`)
  and `Build Android` (ubuntu-24.04, Java 21, `./gradlew
  assembleStandardRelease assembleFullRelease`).

## Publish to GitHub (run from this folder)

```sh
git init
git add -A
git commit -m "NovaDesk: fork of TwinDesk v3.3.3, rebranded (GPL-3.0)"
gh auth login
gh repo create hassan5542/NovaDesk --public --source=. --push
```
