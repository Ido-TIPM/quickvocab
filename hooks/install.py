#!/usr/bin/env python3
"""Connect recall.py to the AI tools on this computer. Run it again after moving this folder.

  install.py                     every supported tool that is set up here
  install.py --notes FOLDER      also search a folder of .md notes (repeatable)
  install.py --remove            disconnect; keeps ~/.quickvocab
"""
import argparse
import json
import shutil
import sys
from pathlib import Path

from recall import CONFIG, HERE, MEMORY

SCRIPT = (HERE / "recall.py").as_posix()


def quoted(path):  # unquoted when possible: PowerShell reads a leading quoted path as text, not a command
    return f'"{path}"' if " " in path else path


def ours(entry):
    return "hooks/recall.py" in json.dumps(entry)


def connect(tool, path, remove):
    data = json.loads(path.read_text(encoding="utf-8-sig")) if path.exists() else {}
    before = json.dumps(data)
    command = f"{quoted(Path(sys.executable).as_posix())} {quoted(SCRIPT)} hook"
    if not remove and "recall.py hook" in json.dumps({k: v for k, v in data.items() if k != "quickvocab"}).replace("hooks/recall.py", ""):
        print(f"{tool}: skipped, another recall.py hook is already connected in {path}")
        return
    if tool == "antigravity":
        data.pop("quickvocab", None)
        if not remove:
            data["quickvocab"] = {"PreInvocation": [{"type": "command", "command": command + " antigravity", "timeout": 10}]}
    else:
        event = "beforeSubmitPrompt" if tool == "cursor" else "UserPromptSubmit"
        old = data.get("hooks", {}).get(event, [])
        entries = [e for e in old if not ours(e)]
        if not remove:
            entries.append({"command": command + " cursor", "timeout": 10} if tool == "cursor"
                           else {"hooks": [{"type": "command", "command": command, "timeout": 10}]})
            if tool == "cursor":
                data.setdefault("version", 1)
        if entries:
            data.setdefault("hooks", {})[event] = entries
        elif old:
            del data["hooks"][event]
    if json.dumps(data) != before:
        if path.exists():
            shutil.copy2(path, path.with_name(path.name + ".quickvocab-backup"))
        path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"{tool}: {'disconnected' if remove else 'connected'} ({path})")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--notes", action="append", default=[], metavar="FOLDER")
    ap.add_argument("--remove", action="store_true")
    args = ap.parse_args()
    if args.notes:
        cfg = json.loads(CONFIG.read_text(encoding="utf-8-sig")) if CONFIG.exists() else {}
        for folder in args.notes:
            p = Path(folder).expanduser().resolve()
            if not p.is_dir():
                sys.exit(f"Not a folder: {p}")
            if str(p) not in cfg.setdefault("notes", []):
                cfg["notes"].append(str(p))
        CONFIG.parent.mkdir(parents=True, exist_ok=True)
        CONFIG.write_text(json.dumps(cfg, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    home, found = Path.home(), False
    for tool, path in {"claude": MEMORY.parent / "settings.json", "codex": home / ".codex/hooks.json",
                       "cursor": home / ".cursor/hooks.json", "antigravity": home / ".gemini/config/hooks.json"}.items():
        if path.parent.is_dir():  # the tool is set up here
            found = True
            try:
                connect(tool, path, args.remove)
            except ValueError as e:  # never overwrite a settings file we cannot read
                print(f"{tool}: skipped, {path} is not valid JSON ({e})")
    if not found:
        sys.exit("No supported tool found. Start Claude Code, Codex, Cursor or Antigravity once, then run this again.")
    if not args.remove:
        print("Restart open sessions. Codex may ask you to approve the hook with /hooks.")


if __name__ == "__main__":
    main()
