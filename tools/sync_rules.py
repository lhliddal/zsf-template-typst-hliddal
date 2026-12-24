#!/usr/bin/env python3
"""Den kompakten Einstieg erzeugen und die Metadaten der Fachregeln prüfen."""
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
ENTRY = ROOT / "rules/00_codex_entry.md"
OUT = ROOT / "AGENTS.md"
LINK = ROOT / "CLAUDE.md"


def build():
    entry = None
    for path in sorted(ENTRY.parent.glob("*.md")):
        front = re.match(r"\A---\n(.*?)\n---\n", path.read_text(encoding="utf-8"), re.S)
        if not front:
            sys.exit(f"{path.name}: Frontmatter fehlt")
        for field in ("name", "scope", "purpose"):
            if not re.search(rf"^{field}:[ \t]*\S", front[1], re.M):
                sys.exit(f"{path.name}: »{field}« fehlt im Frontmatter")
        if path == ENTRY:
            entry = front.string[front.end():].strip()
    if not entry:
        sys.exit(f"{ENTRY.name} fehlt oder ist leer")
    return f"> ERZEUGT aus rules/{ENTRY.name}; make sync-rules / make check-rules.\n\n{entry}\n"


def main():
    text = build()
    if "--check" in sys.argv:
        if not OUT.is_file() or OUT.read_text(encoding="utf-8") != text:
            sys.exit("AGENTS.md weicht vom Einstieg ab. Bitte make sync-rules ausführen.")
        if not LINK.is_symlink() or LINK.resolve() != OUT:
            sys.exit("CLAUDE.md muss auf AGENTS.md verweisen.")
        print("check-rules: Einstieg und Symlink synchron")
        return

    if LINK.is_symlink() and LINK.resolve() != OUT or LINK.exists() and not LINK.is_symlink():
        sys.exit("CLAUDE.md hat ein anderes Ziel oder ist eine eigene Datei. Sie bleibt erhalten.")
    OUT.write_text(text, encoding="utf-8")
    if not LINK.is_symlink():
        LINK.symlink_to(OUT.name)
    print(f"sync-rules: AGENTS.md ({len(text)} Zeichen)")


if __name__ == "__main__":
    main()
