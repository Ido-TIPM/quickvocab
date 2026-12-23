---
name: quickvocab
description: Learn the words for what is on screen. Use when someone asks what a UI element is called, wants the QuickVocab hover app built or started, wants words added to its glossary, needs plain-language feedback mapped to technical terms, or wants a vocabulary board for a task.
---

# quickvocab

## Translate feedback into a testable change

1. Keep the user's original behavior, numbers and constraints. Search one symptom or action at a time. Split a request about animation delay and a missing reward into two lookups.
2. Run a local lookup with the installed app or a source checkout. The command prints a JSON array of up to three suggestions and exits without starting the overlay.

   Windows, from the repository root

   ```powershell
   powershell -NoProfile -File windows\quickvocab.ps1 -Lookup "time to pick up drops"
   ```

   macOS, after building or installing

   ```sh
   ~/Applications/QuickVocab.app/Contents/MacOS/QuickVocab --lookup "time to pick up drops"
   ```

3. Compare suggested meanings with the code or interface. “My attack feels slow” could mean input latency, startup or recovery. Measure each relevant interval before choosing a fix.
4. Write the change as trigger, behavior and verification. For “give me 90 seconds after a wave to grab stuff,” start the loot window when the last enemy dies, check movement and pickups, then check the specified behavior at 90 seconds. Use only requirements the user supplied.
5. For a missing concept, check existing aliases and definitions before adding one to `glossary/concepts.json`. Give it a standard name, aliases, area, definition and realistic example. Add a plain question and its expected term to the appropriate `tests/*-queries.json` file, then run both platforms' self-tests where available. A passing question must return its term within the top three. Keep private names and contact details out of shared examples.

## Hover and boards

- **Live lookup:** `open ~/Applications/QuickVocab.app` (build first with `./build.sh` in the quickvocab repo). ⌃⌥V turns it off/on, ⌃⌥L looks up a term, ⌃⌥I pin on click, ⌃⌥Q quits.
  On Windows, run `windows\QuickVocab.cmd` (same keys with Ctrl+Alt).
- **New hover mappings:** add to `glossary/terms.json` as `"class:x": ["Term", "A request using the term."]`, then `./build.sh`.
- **Board:** for a static, shareable glossary of one task, use the `vocabulary-board` skill (`npx skills add olafBobryk/skills --skill vocabulary-board`). Take terms from `glossary/terms.json` where they apply.
