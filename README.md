# quickvocab

Hover anything on your Mac or Windows PC and see what it's called, plus a sentence you could say to an agent about it.
It reads the macOS Accessibility tree: no screenshots, no network.

    ./build.sh
    open ~/Applications/QuickVocab.app

Allow it under System Settings → Privacy & Security → Accessibility.
⌃⌥V pause/resume · ⌃⌥C copy the request · "Aa" in the menu bar to quit.

**Inspect mode (⌃⌥I):** the screen stays live, but clicking something names it and pins the card instead of
activating it. ⌘-click or ⌥-click passes through. Esc exits.

## Windows (not yet tested on a Windows machine)

Download the repo and double-click `windows\QuickVocab.cmd`. No install.
Ctrl+Alt+V pause/resume, Ctrl+Alt+C copy, Ctrl+Alt+I inspect mode (Esc exits), tray icon to quit.

Limit: it can only name what apps expose. Canvas drawings, games and the contents of images are invisible to it.

MIT licensed. The skill is in `skills/quickvocab`: `npx skills add IdoCohen560/quickvocab --skill quickvocab`.
