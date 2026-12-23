# Changelog

## Unreleased

- Expanded the offline glossary to 2,598 terms across 23 areas, with 8,616 aliases. Added guides for combat, audio, shop controls, design, frontend and backend development, AI and machine learning, and other everyday requests.
- Improved exact-name, phrase and plain-language matching on Windows and macOS. Added 2,479 example questions with expected results.
- Added an optional prompt hook for Claude Code, Codex, Cursor and Antigravity: plain-language prompts are rewritten with the right terms, and local notes are searched with a trace of every lookup.
- Added local JSON lookup for scripts and agents. The lookup command exits before launching the overlay.
- Improved recognition of longer technical names under the pointer on Mac.

## 1.0.1

Windows, run on a real Windows 11 PC for the first time:

- `windows\Install.cmd` adds Desktop and Start menu shortcuts.
- The window, switches, ask box, card and menu now match the Mac.
- Classic buttons and fields are named instead of showing as "Container".
- Closing the window no longer makes it impossible to reopen; starting the app again brings it back.

## 1.0.0

First release.

- Hover anything to see its name and an example request (macOS Accessibility, Windows UI Automation).
- Window with Live view, Pin on click and an ask box that takes words or plain-language questions.
- 99 backend and gaming words.
- Mac: optional on-device word reading for games, terminals and canvas drawings.
- Windows: not yet run on a real Windows screen; only its self-test runs in CI.
