<p align="center">
  <img src="Resources/Mascot/mascot-full.png" alt="Gembil, a hamster with full cheeks" width="150">
</p>

<h1 align="center">Gembil</h1>

<p align="center">
  <strong>A chubby-cheeked hamster that tidies your Mac menu bar.</strong><br>
  Hide the icons you rarely need, group the rest, and add some color. No permissions needed.
</p>

<p align="center">
  <a href="https://github.com/firmnardians/gembil/releases/latest/download/Gembil.dmg"><img src="docs/images/download.png" alt="Download for Mac" width="260"></a>
  <br><a href="https://gembil.vercel.app"><strong>Visit the Gembil website</strong></a>
</p>

<p align="center">
  Free, with public source code &nbsp;·&nbsp; macOS 27 &nbsp;·&nbsp; Apple silicon
</p>

<p align="center">
  <a href="#install">Install</a>
  &nbsp;·&nbsp;
  <a href="https://github.com/firmnardians/gembil/releases">All releases</a>
  &nbsp;·&nbsp;
  <a href="CHANGELOG.md">Changelog</a>
  &nbsp;·&nbsp;
  <a href="https://github.com/firmnardians/gembil/issues">Report a bug</a>
</p>

![A tidy menu bar with a purple to blue gradient, above two Gembil settings windows](docs/images/hero.png)

> [!NOTE]
> Gembil is not notarized by Apple yet, so macOS blocks it the first time you open it.
> [Opening it once](#open-it-the-first-time) takes a few clicks.

## Meet Gembil

Gembil is a hamster that lives in your menu bar and keeps your icons in its cheeks. *Gembil* is Indonesian for chubby-cheeked. One look at its face tells you what your menu bar is doing.

| <img src="Resources/Mascot/mascot-full.png" width="110" alt="Full cheeks"> | <img src="Resources/Mascot/mascot-open.png" width="110" alt="Open mouth"> | <img src="Resources/Mascot/mascot-asleep.png" width="110" alt="Asleep"> |
| :---: | :---: | :---: |
| **Full cheeks** | **Open mouth** | **Asleep** |
| The menu bar is compact | Hidden icons are showing | Every icon is visible |

## How it works

![Three drawn menu bars: every icon before Gembil, only two chosen icons when compact, and the hidden icons after one click](docs/images/before-after.png)

1. Click the hamster to open the settings, and turn on **Compact menu bar**.
2. In **Modes**, choose the apps that should always stay visible.
3. Click the hamster whenever you need the rest. The hidden icons take the place of the visible ones, so they fit even next to a notch, and hide again after a few seconds.

Right-click the hamster to switch modes, open the settings or quit.

## Features

- **Compact.** Only the icons you choose stay visible. The others are one click away.
- **No permissions.** Gembil never asks for Accessibility or Screen Recording. macOS does the hiding.
- **Modes.** Keep different sets of icons, for example for work and for presenting, and switch between them.
- **Keyboard shortcuts.** One to show hidden icons and one for each mode. They work in every app.
- **Hides again by itself.** After 5, 8, 15 or 30 seconds, or only when you click. It waits while you use a menu.
- **Separators.** Group icons with a line, a dot, a space or your own label.
- **Color.** Put one color or a gradient behind the menu bar, as strong as you like.
- **Open at login.** Your menu bar is tidy as soon as you start your Mac.
- **Updates itself.** A red dot on the hamster means that a new version is ready. It installs only when you click.

## Screenshots

| Modes with their own icons and shortcut | Separators to group icons |
| :---: | :---: |
| ![The Modes page with three modes and the apps that stay visible](docs/images/modes.png) | ![The Separators page with a label, a line, a space and a dot](docs/images/separators.png) |

<p align="center">
  <img src="docs/images/color.png" alt="The Color page with a gradient from purple to blue" width="560"><br>
  A color or gradient behind the menu bar, here in dark mode
</p>

## Install

1. [Download Gembil.dmg](https://github.com/firmnardians/gembil/releases/latest/download/Gembil.dmg).
2. Open it and drag Gembil to **Applications**. This matters: from any other folder, macOS hides Gembil's own icon.
3. Open Gembil from Applications.

### Open it the first time

Apple only checks apps from paid developer accounts, and Gembil does not have one yet. macOS therefore says that it cannot verify Gembil. To open it anyway:

1. Open Gembil once, then close the warning. Do not choose **Move to Trash**.
2. Open **System Settings → Privacy & Security** and scroll down to the message about Gembil.
3. Click **Open Anyway** and confirm.

You only need this for a version you download yourself, not for updates that Gembil installs. Download Gembil only from this page. To check your download, compare its SHA-256 with the `Gembil.dmg.sha256` file in the [release](https://github.com/firmnardians/gembil/releases/latest):

```bash
shasum -a 256 ~/Downloads/Gembil.dmg
```

Prefer to build it yourself? See [Build from source](#build-from-source).

### Update or remove

- **Update:** Gembil downloads new versions by itself and asks before it installs them. You can also check in **Settings → About**. Your settings stay.
- **Remove:** turn off **Open at login**, quit Gembil and move it to the Trash. All icons come back as soon as Gembil stops. To delete your settings as well, run `defaults delete app.gembil.mac`.

## Good to know

- **A macOS update can stop the hiding.** Gembil uses an internal macOS feature that Apple does not document. The macOS 27.4 beta is reported to block it. If macOS refuses, all icons stay visible, Gembil tells you, and the other features keep working.
- **Apps outside the Applications folder are always hidden** while the menu bar is compact. macOS decides this.
- **macOS hides some of its own icons too,** such as Focus and Now Playing, and the clock may not respond to clicks while the menu bar is compact.
- **Not in the App Store.** Apps that use internal features are not allowed there.

## Your data

Gembil has no account, no server, no ads and no tracking. The only thing it connects to is GitHub, to look for a new version and download it. You can turn this off in **Settings → About**. Your settings stay on your Mac:

```text
~/Library/Preferences/app.gembil.mac.plist
```

Read more in [PRIVACY.md](PRIVACY.md).

## Common questions

<details>
<summary><strong>I chose an app, but its icon is still hidden</strong></summary>

Check where the app is. macOS only keeps icons of apps in the **Applications** folder. Move the app there and open it again. Some apps also have their own setting that hides their icon.
</details>

<details>
<summary><strong>How do I change the order of the icons?</strong></summary>

Hold <kbd>⌘</kbd> and drag an icon or a Gembil separator to its new place. This is part of macOS, which also remembers the order.
</details>

<details>
<summary><strong>Why does Gembil list apps that have no menu bar icon?</strong></summary>

Without a permission, Gembil cannot see which apps have an icon, so it lists every running app. Choosing an app without an icon does no harm.
</details>

<details>
<summary><strong>I cannot find the hamster</strong></summary>

Open Gembil from **Applications** again. If it is already running, its settings open. If there is no room for its icon, turn on **Compact menu bar** there.
</details>

<details>
<summary><strong>The menu bar text is hard to read with a color</strong></summary>

macOS picks black or white text from your wallpaper, not from the color. Lower the **Strength** in **Settings → Color**, or choose a color closer to your wallpaper.
</details>

<details>
<summary><strong>Does it work with several accounts on one Mac?</strong></summary>

Yes. Install it once in **Applications**. Every account has its own settings.
</details>

## Build from source

You need macOS 27 and Apple's Command Line Tools with Swift 6 (`xcode-select --install`). Xcode is not required.

```bash
git clone https://github.com/firmnardians/gembil.git
cd gembil
./scripts/build-app.sh
cp -R build/Gembil.app /Applications/
open /Applications/Gembil.app
```

| Command | What it does |
| --- | --- |
| `swift test` | Runs the tests |
| `./scripts/build-app.sh` | Builds `build/Gembil.app` |
| `./scripts/package.sh` | Builds `build/Gembil.dmg` |
| `./design/screenshots.sh` | Renders the images in this README from the real app |
| `./design/export.sh` | Redraws the mascot and the app icon |

| Folder | Contents |
| --- | --- |
| `Sources/GembilCore` | Settings, modes and which icons stay visible |
| `Sources/MenuBarPrivate` | The call to the internal macOS feature that hides icons |
| `Sources/Gembil` | The app: menu bar, settings, shortcuts and updates |
| `Tests/GembilTests` | Logic and interface tests |

## Contributing

Bug reports and ideas are welcome. If icons stop hiding after a macOS update, please [open an issue](https://github.com/firmnardians/gembil/issues) with your macOS version. Start with [CONTRIBUTING.md](CONTRIBUTING.md). For security problems, follow [SECURITY.md](SECURITY.md).

If Gembil helps you, a star on this repository helps other people find it. From the same maker: [Bonbil](https://github.com/firmnardians/bonbil), a cute subscription reminder for the menu bar.

## License

The code is available under the [PolyForm Noncommercial License 1.0.0](LICENSE). You may use, change and share it for noncommercial purposes, such as personal use. Selling it or any other commercial use needs permission first: [open an issue](https://github.com/firmnardians/gembil/issues) to ask.

How to call the internal macOS feature was learned from [Hidden Bar](https://github.com/consolelabs/hidden), and updates are installed by [Sparkle](https://sparkle-project.org). Both have [their own licenses](THIRD-PARTY-LICENSES.txt).

The Gembil name, mascot and app icon are **not** covered by that license. All rights to them are reserved. This includes the images in `Resources/Mascot` and `docs/images`, `Resources/AppIcon.icns`, and the mascot drawing in `design/mascot.py`.

You may use them unchanged to build and run Gembil or to contribute to this project. If you publish your own version, please give it a different name, mascot and icon.
