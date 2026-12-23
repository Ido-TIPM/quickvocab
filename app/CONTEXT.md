# app: the menu bar overlay

- Inputs: `app/Core.swift` (matching, no UI), `app/main.swift` (reading, UI, self-test), `glossary/terms.json` (UI roles), `glossary/concepts.json` (shared technical vocabulary)
- Output: `build/QuickVocab.app`, installed to `~/Applications`
- Check: `./build.sh` passes its self-test; then hover a button, a menu item and a web page by hand
- Rules: no screenshots, no network, never read `AXValue` (typed text, passwords)
