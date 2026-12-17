# quickvocab

Point at anything on your Mac or Windows PC and see what it is called, plus a sentence you could say to an agent about it.
It reads the accessibility tree: no screenshots, no network, nothing saved. MIT licensed.

## Use

| | Mac | Windows |
|---|---|---|
| Start | `./build.sh`, then `open ~/Applications/QuickVocab.app` | double-click `windows\QuickVocab.cmd` |
| Hover | the card follows the pointer | same |
| Off / on | ⌃⌥V | Ctrl+Alt+V |
| Look up a word or a question ("rate limit", "keeping a copy", "hitbox") | ⌃⌥L | Ctrl+Alt+L |
| Pin on click: a click pins the name instead of pressing (and copies the request) | ⌃⌥I, Esc to exit | Ctrl+Alt+I, Esc |
| Quit | ⌃⌥Q | Ctrl+Alt+Q |

Launching opens a window (on Windows also from the tray icon) with the **Live view** switch, **Pin on click**, and an ask box. Closing it with the X keeps QuickVocab running; the Dock icon reopens it. Quit with ⌘Q, ⌃⌥Q or the menu. Everything is also in the **Aa** menu (tray icon on Windows). ⌘/⌥-click (Ctrl-click on Windows) passes through in click mode.

Mac needs Accessibility (System Settings → Privacy & Security). Builds are signed with your Apple Development identity if you
have one, so the permission survives rebuilds; ad-hoc builds must be re-granted every time.

## Words, not just buttons

`glossary/terms.json` names UI parts; `glossary/concepts.json` holds 99 backend and gaming words. Add your own: the card says
"No entry yet" for anything missing.

Games, terminals and canvas drawings expose nothing to accessibility. On Mac, menu → "Read words in games and terminals…" asks
for Screen Recording once; after that QuickVocab reads the few words around the pointer on-device with Vision and looks them up.
It names words, not pictures (a health bar with no text isn't recognised). Not on Windows yet.

## Tests

`./build.sh` self-tests the glossary, matching and plain-words search. `build/QuickVocab.app/Contents/MacOS/QuickVocab --ocr-test`
draws every concept as text and reads it back (197 of 198). On Windows: `powershell -File windows\quickvocab.ps1 -SelfTest`.
GitHub runs all of these on every push. Hovering and clicking themselves are tested by hand.

The skill is in `skills/quickvocab`: `npx skills add IdoCohen560/quickvocab --skill quickvocab`.
