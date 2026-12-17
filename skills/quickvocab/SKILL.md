---
name: quickvocab
description: Learn the words for what is on screen. Use when someone asks what a UI element is called, wants the QuickVocab hover app built or started, wants words added to its glossary, or wants a vocabulary board for a task.
---

# quickvocab

- **Live lookup:** `open ~/Applications/QuickVocab.app` (build first with `./build.sh` in the quickvocab repo). ⌃⌥V turns it off/on, ⌃⌥L looks up a term, ⌃⌥I click-to-name, ⌃⌥Q quits.
  On Windows, run `windows\QuickVocab.cmd` (same keys with Ctrl+Alt).
- **New words:** add to `glossary/terms.json` as `"class:x": ["Term", "A request using the term."]`, then `./build.sh`.
- **Board:** for a static, shareable glossary of one task, use the `vocabulary-board` skill (`npx skills add olafBobryk/skills --skill vocabulary-board`). Take terms from `glossary/terms.json` where they apply.
