#!/usr/bin/env python3
"""Generate docs/GUIDE.md from launcher/guide.json.

The launcher's playbooks (press H) are the single source of truth; this renders
them as Markdown so they're readable on GitHub. CI checks the committed
docs/GUIDE.md matches this script's output, so edit guide.json, run this, commit.

    python3 scripts/make-guide-md.py
"""
import json
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "launcher", "guide.json")
OUT = os.path.join(ROOT, "docs", "GUIDE.md")

MODE_LABEL = {
    "engage": "ENGAGEMENT (scoped agent)", "free": "AGENT (free AI)", "fast": "QUICK OPS",
    "pro": "OPENAI PRO", "local": "AIR-GAPPED", "big": "AIR-GAPPED+", "ablit": "AIR-GAPPED ✦",
}


def anchor(text):
    """GitHub's heading-anchor algorithm: lowercase, drop punctuation/emoji,
    spaces to hyphens, keep existing hyphens."""
    a = text.lower()
    a = re.sub(r"[^\w\s-]", "", a)   # emoji and punctuation are not \w → removed
    a = re.sub(r"\s+", "-", a.strip())
    return a


def render(guides):
    out = []
    out.append("# 📖 Token Quest: Codex Edition — Playbooks\n")
    out.append("The same step-by-step guides built into the launcher (press **H**). Each one says who "
               "it's for, which mode to use, the steps, example prompts you can paste, and tips.\n")
    out.append("> ⚠️ **Authorized targets only.** The agent checks `SCOPE.md` before any active "
               "action. Test only systems you own or have written permission to test.\n")
    out.append("<!-- Generated from launcher/guide.json by scripts/make-guide-md.py — do not edit by hand. -->\n")
    out.append("## Contents\n")
    for g in guides:
        head = f"{g['icon']} {g['title']}"
        out.append(f"- [{head}](#{anchor(head)}) — {g.get('short', '')}")
    out.append("")
    for g in guides:
        out.append(f"\n---\n\n## {g['icon']} {g['title']}\n")
        meta = []
        if g.get("who"):
            meta.append(f"**Who:** {g['who']}")
        if g.get("mode"):
            meta.append(f"**Mode:** {MODE_LABEL.get(g['mode'], g['mode'])}")
        if meta:
            out.append("  ·  ".join(meta) + "\n")
        if g.get("intro"):
            out.append(g["intro"] + "\n")
        if g.get("steps"):
            out.append("**Steps**\n")
            for i, s in enumerate(g["steps"], 1):
                out.append(f"{i}. {s}")
            out.append("")
        if g.get("prompts"):
            out.append("**Example prompts** (paste into the agent)\n")
            for p in g["prompts"]:
                out.append(f"> {p}")
            out.append("")
        if g.get("tips"):
            out.append("**Tips**\n")
            for t in g["tips"]:
                out.append(f"- {t}")
            out.append("")
    return "\n".join(out).rstrip() + "\n"


def main():
    guides = json.load(open(SRC))
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    open(OUT, "w").write(render(guides))
    print(f"Wrote {OUT} ({len(guides)} playbooks)")


if __name__ == "__main__":
    main()
