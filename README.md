# quickvocab

Hover anything on your Mac or Windows PC and see what it's called, plus a sentence you could say to an agent about it.
It reads the macOS Accessibility tree: no screenshots, no network.

    ./build.sh
    open ~/Applications/QuickVocab.app

Allow it under System Settings → Privacy & Security → Accessibility.
⌃⌥V pause/resume · ⌃⌥C copy the request · "Aa" in the menu bar to quit.

## Windows (not yet tested on a Windows machine)

Download the repo and double-click `windows\QuickVocab.cmd`. No install.
Ctrl+Alt+V pause/resume, Ctrl+Alt+C copy, tray icon to quit.

Limit: it can only name what apps expose. Canvas drawings, games and the contents of images are invisible to it.

The skill is in `skills/quickvocab`: `npx skills add IdoCohen560/quickvocab --skill quickvocab`.
