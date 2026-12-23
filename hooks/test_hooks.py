"""Install, prompt, search, trace and remove, in an empty home folder. Run: python hooks/test_hooks.py"""
import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
RULES = "PROMPT UPGRADE"

with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as tmp:
    home = Path(tmp)
    env = {k: v for k, v in os.environ.items() if k not in ("CLAUDE_CONFIG_DIR", "QUICKVOCAB_HOME")}
    env.update(HOME=tmp, USERPROFILE=tmp)

    def run(script, *args, payload=None):
        r = subprocess.run([sys.executable, str(HERE / script), *args], input=json.dumps(payload) if payload else "", env=env,
                           capture_output=True, text=True, encoding="utf-8")
        assert r.returncode == 0, r.stderr
        return r.stdout

    def ask(prompt, tool=(), **extra):
        out = run("recall.py", "hook", *tool, payload={"prompt": prompt, **extra})
        return json.loads(out) if out else None

    def context(prompt, **extra):
        return ask(prompt, **extra)["hookSpecificOutput"]["additionalContext"]

    # Install: keeps other hooks and settings, adds itself once, leaves a broken file alone.
    for d in (".claude/projects/demo/memory", ".codex", ".cursor", ".gemini/config", "my notes"):
        (home / d).mkdir(parents=True)
    settings, other = home / ".claude/settings.json", {"hooks": [{"type": "command", "command": "echo hi"}]}
    settings.write_text(json.dumps({"model": "x", "hooks": {"UserPromptSubmit": [other]}}), encoding="utf-8")
    (home / ".codex/hooks.json").write_text("{broken", encoding="utf-8")
    run("install.py", "--notes", str(home / "my notes"))
    assert "skipped" in run("install.py")
    data = json.loads(settings.read_text(encoding="utf-8"))
    assert data["model"] == "x" and data["hooks"]["UserPromptSubmit"][0] == other and len(data["hooks"]["UserPromptSubmit"]) == 2
    assert (home / ".codex/hooks.json").read_text(encoding="utf-8") == "{broken"
    assert len(json.loads((home / ".cursor/hooks.json").read_text(encoding="utf-8"))["hooks"]["beforeSubmitPrompt"]) == 1

    # The installed command itself runs.
    command = data["hooks"]["UserPromptSubmit"][1]["hooks"][0]["command"]
    r = subprocess.run(command, shell=True, input='{"prompt": "fix it"}', env=env, capture_output=True, text=True, encoding="utf-8")
    assert RULES in r.stdout, r.stderr

    # Words: the right term, no game terms in other prompts, nothing for pasted text or commands.
    assert "CLS" in context("the layout jumps when the page loads")
    assert "(gaming)" not in context("make the page not jump around when it loads")
    assert "(gaming)" in context("in my game, how long do I get to pick up drops")
    assert "VOCABULARY" not in context('<pasted_content id="1">the layout jumps</pasted_content id="1"> why')
    assert ask("/clear") is None
    (home / ".quickvocab/words.json").write_text(json.dumps([{"term": "Goods-in", "aka": ["the dock"], "what": "Where boxes arrive."}]), encoding="utf-8")
    assert "Goods-in" in context("a box is still at the dock") and "Goods-in" not in context("fix the docker file")

    # Notes: found by words and by number, new files are picked up, secrets stay out of the trace.
    (home / ".claude/projects/demo/memory/printer.md").write_text("---\ndescription: Printer jams on thick labels\n---\nUse tray 2.", encoding="utf-8")
    (home / "my notes/Order.md").write_text("# Order\n\nOrder 1234567 was refunded.", encoding="utf-8")
    assert "printer.md" in context("why does the printer keep jamming on labels")
    assert "Order.md" in context("what happened with 1234567")
    assert "No record anywhere of: 7654321" in run("recall.py", "search", "7654321")
    context("my password=hunter2hunter2 does not work on the printer")
    trace = run("recall.py", "trace")
    assert "printer.md" in trace and "CLS" in trace and "hunter2" not in (home / ".quickvocab/trace.jsonl").read_text(encoding="utf-8")

    # Other tools get their own format; Antigravity asks before every model call but is answered once per message.
    assert RULES in ask("fix it", ["cursor"])["additional_context"]
    assert RULES in ask("fix it", ["antigravity"])["injectSteps"][0]["systemMessage"]["systemMessage"]
    assert ask("fix it", ["antigravity"]) is None

    # A broken index or word list still sends the rules.
    (home / ".quickvocab/words.json").write_text("[broken", encoding="utf-8")
    assert "printer.md" in context("why does the printer keep jamming on labels")
    env["QUICKVOCAB_HOME"] = str(home / "bad")
    (home / "bad/recall.db").mkdir(parents=True)
    assert RULES in context("fix it")
    del env["QUICKVOCAB_HOME"]

    # Remove: back to the original hooks.
    run("install.py", "--remove")
    assert json.loads(settings.read_text(encoding="utf-8")) == {"model": "x", "hooks": {"UserPromptSubmit": [other]}}
print("ok")
