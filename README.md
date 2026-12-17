<p align="center"><img src="docs/banner.svg" alt="QuickVocab: point at anything to learn what it is called" width="100%"></p>

<p align="center">
  <a href="https://github.com/IdoCohen560/quickvocab/releases/latest"><img src="https://img.shields.io/github/v/release/IdoCohen560/quickvocab?color=ff9429" alt="Latest release"></a>
  <a href="https://github.com/IdoCohen560/quickvocab/actions/workflows/check.yml"><img src="https://github.com/IdoCohen560/quickvocab/actions/workflows/check.yml/badge.svg" alt="Checks"></a>
  <img src="https://img.shields.io/badge/macOS-14%2B-black" alt="macOS 14+">
  <img src="https://img.shields.io/badge/Windows-untested-lightgrey" alt="Windows: untested on real hardware">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue" alt="MIT"></a>
</p>

You can see the thing you want to change, but not name it. Point at it, and QuickVocab tells you what it is called and gives
you a sentence you could say to an agent about it.

*The banner is an illustration.*

## Get it

**Mac (macOS 14 or newer, Apple Silicon or Intel)**

1. Download `QuickVocab-…-mac.zip` from the [latest release](https://github.com/IdoCohen560/quickvocab/releases/latest), unzip it and move the app to Applications.
2. Open it. The app is not notarized by Apple, so the first time macOS blocks it: go to **System Settings → Privacy & Security** and choose **Open Anyway**.
3. Allow **Accessibility** when asked. That is how it reads what is under your pointer.

**Windows** *(has not been run on a real Windows screen yet; [reports welcome](https://github.com/IdoCohen560/quickvocab/issues))*

Download `QuickVocab-…-windows.zip`, unzip it and double-click `windows\QuickVocab.cmd`. Nothing to install.

**From source (Mac):** `git clone https://github.com/IdoCohen560/quickvocab && cd quickvocab && ./build.sh`

## Use it

| You want to | Do this | Mac | Windows |
|---|---|---|---|
| Name something | Point at it | | |
| Ask | Type a word (*middleware*) or describe it (*enemy wants to attack me*) | ⌃⌥L | Ctrl+Alt+L |
| Keep a name on screen | **Pin on click**: your click names the thing instead of pressing it, and copies the request | ⌃⌥I, Esc to stop | Ctrl+Alt+I, Esc |
| Pause or resume | **Live view** switch | ⌃⌥V | Ctrl+Alt+V |
| Quit | | ⌃⌥Q | Ctrl+Alt+Q |

Closing the window keeps QuickVocab running. Bring it back from the Dock or the **Aa** menu (tray icon on Windows).

## What it knows

- **Interface parts:** buttons, toggles, sheets, breadcrumbs, toasts and more, in [`glossary/terms.json`](glossary/terms.json).
- **99 backend and gaming words:** rate limiting, idempotent, hitbox, aggro and more, in [`glossary/concepts.json`](glossary/concepts.json).

Something missing? Add a line to either file and rebuild.

## Privacy

- No network calls, and nothing is saved.
- Naming interface parts uses the operating system's accessibility tree, not pictures of your screen.
- **Optional, Mac only:** games, terminals and canvas drawings have no accessibility tree. If you choose **Read words in games and terminals** from the menu and allow Screen Recording, it captures a small area around your pointer, reads the words on your Mac with Apple's Vision, and discards it.

## Limits

- It names what apps expose. Web terms such as *toast* or *card* depend on the page's class names.
- Word reading reads words, not pictures: a health bar with no text is not recognised.
- Word reading and the recognition test are Mac only.

## Develop

| | |
|---|---|
| Build, self-test and install | `./build.sh` |
| Word recognition test (every concept drawn as text and read back) | `build/QuickVocab.app/Contents/MacOS/QuickVocab --ocr-test` |
| Windows self-test | `powershell -File windows\quickvocab.ps1 -SelfTest` |
| Release zips | `./package.sh 1.0.0` |
| Agent skill | `npx skills add IdoCohen560/quickvocab --skill quickvocab` |

Layout: [`AGENTS.md`](AGENTS.md) routes to each part. Changes: [`CHANGELOG.md`](CHANGELOG.md).

Started from the idea in [olafBobryk's vocabulary-board skill](https://github.com/olafBobryk/skills).
