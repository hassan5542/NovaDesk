# NovaDesk — rebrand notes

NovaDesk is a fork of **TwinDesk v3.3.3** by Inuka Asith
(https://github.com/InukaAsith/TwinDesk), rebranded by Hassan Razzaq.
Original code © 2026 Inuka Asith, licensed **GPL-3.0** — see LICENSE.
Do not remove the copyright headers or the LICENSE file: GPL-3.0 requires
keeping the copyright notices, the licence text, and (for a modified
version) a note that the work was changed. The short legal note at the end
of LICENSE is that note. This file is the working record of the rebrand.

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
  | Repo | `github.com/hassan5542/NovaDesk` (public, pushed 2026-12-07) |
  | Maintainer | Hassan Razzaq |

## What still says TwinDesk (intentional)

- `CHANGELOG.md` — release history of the original; do not rewrite history.
- `web/shortcuts/*.shortcut` (3 binary files) — old pairing shortcuts; rebuild them.
- Attribution only: the legal note at the end of LICENSE (and this file).
  The fork note was REMOVED from README.md and from the About-page hints
  on 2026-12-07 — the UI now says only "Hassan Razzaq" /
  "Designed and built NovaDesk · github.com/hassan5542/NovaDesk", and
  README says only "Maintained by Hassan Razzaq". No TwinDesk name appears
  in the UI or README any more.

## What still says inukaasith (intentional)

- ~1,600 `Copyright (C) 2026 inukaasith` file headers — GPL attribution, keep.
- `author`/`maintainer` fields in the Windows/Linux installer configs,
  AltStore `developerName`, and the About rows on every platform were
  changed to **Hassan Razzaq** (they identify this fork's publisher); the
  `copyright` strings were left as the original author's.

## What still says macshare (legacy internal codename, not the brand)

`macshare` / `MacShare` remain in ~590 places: helper binary names
(`macshare-winhelper`, `macshare-linuxhelper`), the SMB share name, the
settings folder `%APPDATA%\Roaming\MacShare`, the `macshare://` deep link,
and macOS helper bundle ids (`org.macshare.mac.*`). Renaming those is a
separate, riskier job (helper builds, on-disk settings paths, Apple
provisioning). Not user-visible as a brand.

## Logo and icons (done 2026-12-07)

New logo: blue-cyan gradient squircle, laptop + phone outline, yellow dot
(source `media-generation-novadesk-logo-0-....webp`, 1600×1600). Replaced
**70 files** at their own sizes (script `/tmp/make_novadesk_icons.py`):
`shared/icon/teindesk*.png` (+ `.ico`/`.icns`, Pillow-generated),
`.github/assets/icon.png` (README header), `web/icon.png`,
`web/logo-light.png`, `web/logo-dark.png`, `web/touch-icon.png`,
`linux/windows/assets/icon.png`, `windows/installer/icon.png` +
`icon.ico`, Windows appx logos (incl. Wide 310×150 on a dark tile),
`ios/.../icon-1024.png`, Android `drawable-nodpi/novadesk_logo*.png`,
all Android/TV `mipmap-*/ic_launcher.png`, and all 24
`sidebar-icon[-light]@Nx.png` fallbacks (Mac/Windows/Linux). The Android
adaptive-icon vectors (`ic_launcher_fg/bg/mono.xml`, phone + TV) were
redrawn as the laptop+phone mark on a blue→cyan gradient; XML validated.
Filenames keep the old typo'd `teindesk-*` names on purpose — build code
references them (`mac/main.js` dock icon, installer configs).

NOT replaced (still the old two-windows mark — monochrome by design):
- Menu-bar / tray templates: `shared/icon/trayTemplate*.png`,
  `mac/assets/trayTemplate*.png`, `windows/assets/tray*.png`. These are
  single-colour templates the OS tints; a colour logo would break them.
  They are drawn by code: `shared/icon/make-icon.py`,
  `mac/dev/tray-icon.js`, `windows/scripts/tray-icon.js` — those generators
  still draw the old mark. Do NOT run `make-icon.py`: it would overwrite
  the new logo files with the old mark.
- **Screenshots**: the 25 README photos under `.github/assets/*.jpg`
  (v30-hero-desks, v33-hero, v33-share, v33-mgr, v33-shelf, v30-banner,
  v30-web-iphone, v30-iphone, v30-accent, v25-computers, mac-apps,
  mac-screen-window, v30-features, v22-mesh-desk, v30-airplay,
  v30-android-connected, v30-phone-pages, v25-phone, phone-on-mac,
  v23-remote, second-screen, v30-android, v25-rezume, v25-engine,
  v21-connections) still show the old app UI inside the pictures. They
  were NOT edited or faked — new screenshots can only be taken once the
  NovaDesk build runs and its UI is photographed again. The 7 download
  buttons and the 2 SVGs (`hero.svg`, `how-it-works.svg`) contain no brand
  name and were left alone.

## Test fixes (done 2026-12-07 — first push's Test run failed 4 files)

All four were rebrand side-effects, fixed in this commit, verified locally
(`node shared/test/*.js` passes; the full inputlane test needs loopback
UDP, which this sandbox blocks, so its golden-vector assertion was
verified separately):
- `shared/test/i18n-update-notifications.js` — SyntaxError: the rebrand
  had eaten the escaped slash in the GitHub API regex
  (`hassan5542/NovaDesk` → `hassan5542\/NovaDesk` restored).
- `shared/test/inputlane.js` — golden vectors: the HKDF label changed
  `twindesk-il-v1` → `novadesk-il-v1`, so derived keys changed;
  `shared/test/inputlane-vectors.json` was regenerated with the project's
  own mechanism (deterministic, round-trip verified). Note: this also
  means NovaDesk's input lane no longer talks to TwinDesk peers.
- `shared/test/ios-i18n.js` + `web-i18n.js` — the About row now uses
  `Designed and built NovaDesk · github.com/hassan5542/NovaDesk`, which
  already had translations in all 6 languages; the fork-note key was
  removed from all 12 catalogs. (The unused `Designed and built…` key
  failure was pre-existing rebrand damage, masked in CI by the earlier
  assertion.)

## GitHub Actions (checked 2026-12-07)

Only two workflows run on push to main: **Build iOS** (success, 5m12s)
and **Test** (failed on the 4 files above — now fixed in this commit).
**Build Windows, Build Android, Build Linux, Build Mac, Build AUR are
`workflow_dispatch` only** — that is why no Windows/Android run appeared
after the first push. Trigger them by hand, no code change needed:
`gh workflow run build-windows.yml --repo hassan5542/NovaDesk --ref main`
and `gh workflow run build-android.yml --repo hassan5542/NovaDesk --ref main`
(Windows needs no extra input; Android builds artifacts only unless a
release `tag` is given). Release/signing secrets still missing: SignPath
org id, Store certificate, WINGET_TOKEN, ANDROID_KEYSTORE (see below).

## Still to do (needs Hassan)

- **Screenshots**: retake the 25 README photos from the NovaDesk build
  (see above) — the only place the old name is still visible.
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

## Publish to GitHub

Already published: https://github.com/hassan5542/NovaDesk — first push
2026-12-07, commit `55a0218` ("NovaDesk: fork of TwinDesk v3.3.3,
rebranded (GPL-3.0)"), after `gh auth login` (device flow, workflow
scope). Later pushes: `git push origin main` (gh is logged in as
hassan5542 with the `workflow` scope).
