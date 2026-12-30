<p align="center"><img src="Resources/Mascot/mascot-full.png" alt="Gembil, a hamster with chubby cheeks" width="150"></p>

# Gembil

Tidy up and customize your menu bar on macOS 27, without giving any permission.

- **Compact:** only the icons you choose stay visible. Click Gembil to see the rest.
- **Modes:** several sets of icons, each with its own keyboard shortcut.
- **Separators:** a line, dot, space or label between icons.
- **Color:** one color or a gradient behind the menu bar.
- **Open at login.**
- **Updates** download by themselves and install when you click.

The mascot is a hamster that keeps your icons in its cheeks: full cheeks when the menu bar is compact, an open mouth while hidden icons are showing, and asleep when everything is visible. *Gembil* is Indonesian for chubby-cheeked.

Needs macOS 27 on a Mac with Apple silicon.

## Install

1. [Download Gembil.dmg](https://github.com/firmnardians/gembil/releases/latest/download/Gembil.dmg).
2. Open it and drag Gembil to **Applications**. From any other folder, macOS hides Gembil's own icon.
3. Open Gembil from Applications.

### Open it the first time

Apple only checks apps from paid developer accounts, and Gembil does not have one yet. macOS therefore blocks it once:

1. Open Gembil once, then close the warning. Do not choose **Move to Trash**.
2. Open **System Settings → Privacy & Security** and scroll down to the message about Gembil.
3. Click **Open Anyway** and confirm.

Updates that Gembil installs do not need this. Download Gembil only from this page. To check your download, compare the result of this command with `Gembil.dmg.sha256` in the [release](https://github.com/firmnardians/gembil/releases/latest):

```bash
shasum -a 256 ~/Downloads/Gembil.dmg
```

### Remove

Turn off **Open at login** in the settings, quit Gembil and move it to the Trash. All icons come back as soon as Gembil stops.

## Limits

- Hiding icons uses an internal macOS API (`Sources/MenuBarPrivate`), so a macOS update can stop it. The macOS 27.4 beta is reported to block it. If macOS refuses, all icons stay visible and the other features keep working.
- Apps outside `/Applications` are always hidden while the menu bar is compact.
- Because of that internal API, Gembil cannot be in the App Store.

## Build from source

You only need the Command Line Tools, not Xcode.

| Command | What it does |
|---|---|
| `swift test` | Runs the tests |
| `SNAPSHOT_DIR=/tmp/gembil swift test` | Also saves a picture of each page (the folder must exist) |
| `scripts/build-app.sh` | Builds `build/Gembil.app` |
| `scripts/package.sh` | Builds `build/Gembil.dmg` |
| `design/export.sh` | Redraws the icon and mascot from `design/mascot.py` |

Copy the app to `/Applications` to use it. [CONTRIBUTING.md](CONTRIBUTING.md) explains how to release.

## Privacy and license

Gembil collects no data. It only connects to GitHub, for updates. See [PRIVACY.md](PRIVACY.md).

The code is under the [PolyForm Noncommercial License 1.0.0](LICENSE): free to use and change for noncommercial purposes. How to call the internal API was learned from [Hidden Bar](https://github.com/consolelabs/hidden) (MIT).
