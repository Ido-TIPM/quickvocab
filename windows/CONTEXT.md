# windows: the same overlay on UI Automation

- Inputs: `windows/quickvocab.ps1`, `windows/ConceptSearch.cs`, both JSON files under `glossary/`
- Output: none; `QuickVocab.cmd` runs the script with the built-in Windows PowerShell
- Check: `powershell -File windows\quickvocab.ps1 -SelfTest`, then hover by hand
- Rules: ASCII source, no screenshots, no network, never read values. Mac leads; port behavior from `app/`
