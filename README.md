# quickvocab

Hover anything on your Mac or Windows PC and see what it's called, plus a sentence you could say to an agent about it.
It reads the macOS Accessibility tree: no screenshots, no network.

    ./build.sh
    open ~/Applications/QuickVocab.app

Allow it under System Settings → Privacy & Security → Accessibility. Builds are signed with your Apple Development identity if you have one, so the permission survives rebuilds; with no identity (ad-hoc) you must re-grant it after every build.
⌃⌥V off/on · ⌃⌥Q quit · ⌃⌥C copy the request · "Aa" in the menu bar to quit.

**Look up a term (⌃⌥L):** type a word or what it does ("rate limit", "keeping a copy", "hitbox"). Backend and gaming
words live in `glossary/concepts.json`; add your own there.

**Word under the pointer (⌃⌥W):** for things apps don't expose (games, terminals, canvas), QuickVocab reads the few words
around the pointer on this Mac with Apple's Vision and looks them up. Needs Screen Recording; nothing is saved or sent.
It names words, not pictures: a health bar with no text is not recognised.

Test it: `build/QuickVocab.app/Contents/MacOS/QuickVocab --ocr-test` draws every concept as on-screen text, reads it back
with Vision and checks the lookup (197 of 198 pass). `./build.sh` also checks that plain-words questions find the right term.

**Inspect mode (⌃⌥I):** the screen stays live, but clicking something names it and pins the card instead of
activating it. ⌘-click or ⌥-click passes through. Esc exits.

## Windows (not yet tested on a Windows machine)

Download the repo and double-click `windows\QuickVocab.cmd`. No install.
Ctrl+Alt+V pause/resume, Ctrl+Alt+C copy, Ctrl+Alt+I inspect mode (Esc exits), tray icon to quit.

Limit: it can only name what apps expose. Canvas drawings, games and the contents of images are invisible to it.

MIT licensed. The skill is in `skills/quickvocab`: `npx skills add IdoCohen560/quickvocab --skill quickvocab`.
