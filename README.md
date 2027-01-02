<p align="center">
  <img src="Resources/Mascot/mascot-full.png" alt="Gembil, a hamster with full cheeks" width="150">
</p>

<h1 align="center">Gembil</h1>

<p align="center">
  <strong>A chubby-cheeked hamster that tidies your Mac menu bar.</strong><br>
  Hide the icons you rarely need, group the rest, and put a little movie behind them. No permissions needed.
</p>

<p align="center">
  <strong>English</strong>
  &nbsp;·&nbsp;
  <a href="README.id.md">Bahasa Indonesia</a>
  &nbsp;·&nbsp;
  <a href="README.ja.md">日本語</a>
  &nbsp;·&nbsp;
  <a href="README.ko.md">한국어</a>
  &nbsp;·&nbsp;
  <a href="README.zh-CN.md">简体中文</a>
</p>

<p align="center">
  <a href="https://github.com/molabi-lab/gembil/releases/latest/download/Gembil.dmg"><img src="docs/images/download.png" alt="Download for Mac" width="260"></a>
  <br><a href="https://molabi-lab.pages.dev/apps/gembil/"><strong>Visit the Gembil website</strong></a>
</p>

<p align="center">
  Free, with public source code &nbsp;·&nbsp; macOS 27 &nbsp;·&nbsp; Apple silicon
</p>

<p align="center">
  <a href="#install">Install</a>
  &nbsp;·&nbsp;
  <a href="https://github.com/molabi-lab/gembil/releases">All releases</a>
  &nbsp;·&nbsp;
  <a href="CHANGELOG.md">Changelog</a>
  &nbsp;·&nbsp;
  <a href="https://github.com/molabi-lab/gembil/issues">Report a bug</a>
</p>

![A tidy menu bar with a snowy village behind it, above two Gembil settings windows](docs/images/hero.png)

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

1. Open Gembil. A short welcome lets you choose the apps that should always stay visible.
2. Click **Hide the Others**. You can change your choice later in **Settings → Modes**.
3. Click the hamster whenever you need the rest. The hidden icons take the place of the visible ones, so they fit even next to a notch, and hide again after a few seconds.

Right-click the hamster to switch modes, open the settings or quit.

## Themes that tell a story

<p align="center">
  <picture>
    <source media="(prefers-reduced-motion: reduce)" srcset="docs/images/story.png">
    <img src="docs/images/story.webp" alt="Six moving menu bars: a snowy village, a reef, a forest, a street with lanterns, space, and a city inside a computer" width="830">
  </picture>
</p>

Every theme is a chapter of one film. Choose a single chapter, or turn on **Play as a movie** to see them one after another in about four minutes.

| Theme | What happens |
| --- | --- |
| **Winter** | Santa flies too low, and the golden star falls off the Christmas tree. Gembil runs after it. |
| **Ocean** | An octopus finds the star first. A submarine and a hungry whale get involved. |
| **Forest** | A fox runs off with the star, three birds take it from the fox, and Gembil borrows a deer. |
| **Fight Night** | A ninja steals the star, and a chase over the roofs ends with fireworks. |
| **Space** | A flying saucer collects the star, and a cow. |
| **Night Shift** | The star powers a city inside a computer, until a bug bites it. To be continued… |

- **Your text stays readable.** Themes have a dark version for white menu bar text and a light one for black text.
- **They know about the notch.** Nothing important stands still behind the camera of a MacBook.
- **They rest when your Mac needs it.** Themes stand still in Low Power Mode and with Reduce Motion, or whenever you turn off **Move**.

## Features

- **Compact.** Only the icons you choose stay visible. The others are one click away.
- **No permissions.** Gembil never asks for Accessibility or Screen Recording. macOS does the hiding.
- **Modes.** Keep different sets of icons, for example for work and for presenting, and switch between them.
- **Keyboard shortcuts.** One to show hidden icons and one for each mode. They work in every app.
- **Hides again by itself.** After 5, 8, 15 or 30 seconds, or only when you click. It waits while you use a menu.
- **Notices new apps.** A blue dot on the hamster means that a newly installed app may have a hidden icon. Click the hamster to keep it visible or hidden.
- **Separators.** Group icons with a line, a dot, a space or your own label.
- **Background.** Put a moving theme, one color or a gradient behind the menu bar, as strong as you like. With more than one display, choose which ones show it.
- **Open at login.** Your menu bar is tidy as soon as you start your Mac.
- **Updates itself.** A red dot on the hamster means that a new version is ready. It installs only when you click.

## Screenshots

| Modes with their own icons and shortcut | Separators to group icons |
| :---: | :---: |
| ![The Modes page with three modes and the apps that stay visible](docs/images/modes.png) | ![The Separators page with a label, a line, a space and a dot](docs/images/separators.png) |

<p align="center">
  <img src="docs/images/background.png" alt="The Background page with six themes to choose from" width="560"><br>
  Six themes, a color or a gradient behind the menu bar, here in dark mode
</p>

## Install

1. [Download Gembil.dmg](https://github.com/molabi-lab/gembil/releases/latest/download/Gembil.dmg).
2. Open it and drag Gembil to **Applications**. This matters: from any other folder, macOS hides Gembil's own icon.
3. Open Gembil from Applications.

### Open it the first time

Apple only checks apps from paid developer accounts, and Gembil does not have one yet. macOS therefore says that it cannot verify Gembil. To open it anyway:

1. Open Gembil once, then close the warning. Do not choose **Move to Trash**.
2. Open **System Settings → Privacy & Security** and scroll down to the message about Gembil.
3. Click **Open Anyway** and confirm.

You only need this for a version you download yourself, not for updates that Gembil installs. Download Gembil only from this page. To check your download, compare its SHA-256 with the `Gembil.dmg.sha256` file in the [release](https://github.com/molabi-lab/gembil/releases/latest):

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
- **All icons show during a screen recording or music.** While any icon is hidden, macOS also hides its own recording and music controls. So Gembil shows everything until about 10 seconds after a recording, or 30 seconds after the sound stops. Click the hamster to hide the icons anyway, or turn this off in **Settings → Compact**.
- **macOS hides some of its other icons too,** such as Focus, and the clock may not respond to clicks while the menu bar is compact.
- **Moving themes need some power.** On a MacBook with an M2 chip, macOS used about a tenth of one processor core to draw them. Turn off **Move** to avoid this.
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

Without a permission, Gembil cannot see which apps have an icon, so it lists every running app, and may ask about a new app that has no icon. Choosing an app without an icon does no harm.
</details>

<details>
<summary><strong>I cannot find the hamster</strong></summary>

Open Gembil from **Applications** again. If it is already running, its settings open. If there is no room for its icon, turn on **Compact menu bar** there.
</details>

<details>
<summary><strong>The menu bar text is hard to read</strong></summary>

macOS picks black or white text from your wallpaper. Themes adapt to it, and read best with **Strength** at its highest. A color does not adapt: lower its **Strength** in **Settings → Background**, or choose a color closer to your wallpaper.
</details>

<details>
<summary><strong>Does it work with several accounts on one Mac?</strong></summary>

Yes. Install it once in **Applications**. Every account has its own settings.
</details>

## Build from source

You need macOS 27 and Apple's Command Line Tools with Swift 6 (`xcode-select --install`). Xcode is not required.

```bash
git clone https://github.com/molabi-lab/gembil.git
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
| `./design/story.sh` | Records the themes from the real app |
| `./design/export.sh` | Redraws the mascot and the app icon |

| Folder | Contents |
| --- | --- |
| `Sources/GembilCore` | Settings, modes and which icons stay visible |
| `Sources/MenuBarPrivate` | The call to the internal macOS feature that hides icons |
| `Sources/Gembil` | The app: menu bar, settings, shortcuts and updates |
| `Sources/Gembil/Scenery` | The themes: drawings, characters and their story |
| `Tests/GembilTests` | Logic and interface tests |

## Contributing

Bug reports and ideas are welcome. If icons stop hiding after a macOS update, please [open an issue](https://github.com/molabi-lab/gembil/issues) with your macOS version. Start with [CONTRIBUTING.md](CONTRIBUTING.md). For security problems, follow [SECURITY.md](SECURITY.md).

If Gembil helps you, a star on this repository helps other people find it. You can also buy us a coffee on [Ko-fi](https://ko-fi.com/molabilab) or [Saweria](https://saweria.co/molabilab). From the same maker: [Bonbil](https://github.com/molabi-lab/bonbil), a cute subscription reminder, [Kumit](https://github.com/molabi-lab/kumit), which shows what your AI changed, and [Busil](https://github.com/molabi-lab/busil), a bar of soap that helps you clean a full Mac.

## License

Gembil is made and owned by [Molabi Lab](https://github.com/molabi-lab). The code is available under the [PolyForm Noncommercial License 1.0.0](LICENSE). You may use, change and share it for noncommercial purposes, such as personal use. Selling it or any other commercial use needs permission first: [open an issue](https://github.com/molabi-lab/gembil/issues) to ask.

How to call the internal macOS feature was learned from [Hidden Bar](https://github.com/consolelabs/hidden), and updates are installed by [Sparkle](https://sparkle-project.org). Both have [their own licenses](THIRD-PARTY-LICENSES.txt).

The Gembil name, mascot and app icon are **not** covered by that license. Molabi Lab reserves all rights to them. This includes the images in `Resources/Mascot` and `docs/images`, `Resources/AppIcon.icns`, and the mascot drawings in `design/mascot.py` and `Sources/Gembil/Scenery`.

You may use them unchanged to build and run Gembil or to contribute to this project. If you publish your own version, please give it a different name, mascot and icon.
