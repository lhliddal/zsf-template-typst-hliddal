#!/usr/bin/env python3
"""Nummeriertes Vorher/Nachher-PDF aus zwei gesetzten Fassungen bauen.

    python3 tools/compare/compare.py /pfad/zum/fach/build/compare-thema/pairs.toml

Aufbau von pairs.toml: siehe example.toml. Braucht typst und pdftotext.
Die Ausgabe liegt neben pairs.toml (Vorgabe: vorher-nachher.pdf).
"""
from difflib import SequenceMatcher
from html import unescape
from pathlib import Path
import json
import re
import subprocess
import sys
import tempfile
import tomllib

HERE = Path(__file__).resolve().parent
MM = 72 / 25.4


def squash(text):
    return re.sub(r"\s+", "", text)


def read_pdf(path):
    """Je Seite: Masse und Textzeilen (x, oben, unten, Text)."""
    if not path.is_file():
        sys.exit(f"{path} fehlt")
    html = subprocess.run(["pdftotext", "-bbox-layout", path, "-"],
                          capture_output=True, text=True, check=True).stdout
    pages = []
    for body in html.split("<page ")[1:]:
        width, height = map(float, re.match(r'width="([\d.]+)" height="([\d.]+)"', body).groups())
        lines = [(float(x), float(y), float(Y), unescape("".join(re.findall(r">([^<]*)</word>", words))))
                 for x, y, Y, words in re.findall(
                     r'<line xMin="([\d.-]+)" yMin="([\d.-]+)" xMax="[\d.-]+" yMax="([\d.-]+)">(.*?)</line>', body, re.S)]
        pages.append((width, height, lines))
    return pages


def rows(lines):
    """Nebeneinanderstehende Textstücke zu Zeilen zusammenfassen."""
    out = []
    for x, y, Y, text in sorted(lines, key=lambda l: (l[1] + l[2]) / 2):
        mid = (y + Y) / 2
        if out and mid - out[-1]["mid"] < 4:
            row = out[-1]
            row["parts"].append((x, text))
            row["y"], row["Y"] = min(row["y"], y), max(row["Y"], Y)
        else:
            out.append({"mid": mid, "y": y, "Y": Y, "parts": [(x, text)]})
    for row in out:
        row["text"] = "".join(squash(t) for _, t in sorted(row["parts"]))
    return out


def cut(pages, spec, layout, where):
    page, column = spec["page"], spec["column"]
    if not 1 <= page <= len(pages):
        sys.exit(f"{where}: Seite {page} gibt es nicht")
    width, height, lines = pages[page - 1]
    n, margin, gutter = layout["columns"], layout["margin"] * MM, layout["gutter"] * MM
    if not 1 <= column <= n:
        sys.exit(f"{where}: Spalte {column} gibt es nicht")
    size = (width - 2 * margin - (n - 1) * gutter) / n
    left = margin + (column - 1) * (size + gutter)
    found = rows([l for l in lines if left - 3 <= l[0] < left + size])

    def find(key, start):
        for i in range(start, len(found)):
            if squash(spec[key]) in found[i]["text"]:
                return i
        near = "\n  ".join(r["text"][:70] for r in found[:60])
        sys.exit(f"{where}: »{spec[key]}« ({key}) nicht gefunden. Zeilen dieser Spalte:\n  {near}")

    first = find("from", 0)
    last = find("to", first) if "to" in spec else len(found) - 1
    above, below = spec.get("pad", (4.5, 5))
    top = max(0, found[first]["y"] - above)
    return {"page": page, "column": column, "x": left - 3, "y": top, "w": size + 6,
            "h": min(height, found[last]["Y"] + below) - top, "pw": width, "ph": height,
            "rows": found[first:last + 1]}


def mark(before, after):
    """Geänderte Zeilen beider Seiten als Balken eintragen."""
    a = [(p, r) for p in before for r in p["rows"]]
    b = [(p, r) for p in after for r in p["rows"]]
    for part in before + after:
        part["bars"] = []
    if a and b:
        for op, i, I, j, J in SequenceMatcher(None, [r["text"] for _, r in a], [r["text"] for _, r in b],
                                              autojunk=False).get_opcodes():
            if op == "equal":
                continue
            for part, row in a[i:I] + b[j:J]:
                y, Y = row["y"] - part["y"], row["Y"] - part["y"]
                if part["bars"] and y - part["bars"][-1][1] < 6:
                    part["bars"][-1][1] = max(Y, part["bars"][-1][1])
                else:
                    part["bars"].append([y, Y])
    for part in before + after:
        del part["rows"]


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    source = Path(sys.argv[1]).resolve()
    conf = tomllib.loads(source.read_text(encoding="utf-8"))
    layout = {"columns": 4, "margin": 4, "gutter": 3.5} | conf.get("layout", {})
    files = {side: (source.parent / conf[side]).resolve() for side in ("before", "after")}
    pdf = {side: read_pdf(path) for side, path in files.items()}
    pairs = []
    for number, pair in enumerate(conf["pair"], 1):
        for key in ("title", "situation", "improvement", "comment"):
            if not pair.get(key, "").strip():
                sys.exit(f"Nr. {number}: »{key}« fehlt")
        sides = {side: [cut(pdf[side], spec, layout, f"Nr. {number}, {side}") for spec in pair.get(side, [])]
                 for side in files}
        if not any(sides.values()):
            sys.exit(f"Nr. {number}: kein Ausschnitt angegeben")
        mark(sides["before"], sides["after"])
        pairs.append({k: pair.get(k, "") for k in ("title", "tag", "situation", "improvement", "comment")} | sides)
    output = source.parent / conf.get("output", "vorher-nachher.pdf")
    if output in files.values():
        sys.exit("output darf keine der beiden Fassungen überschreiben")
    with tempfile.TemporaryDirectory() as tmp:
        data = Path(tmp).resolve() / "data.json"
        data.write_text(json.dumps({"files": {k: str(v) for k, v in files.items()}, "pairs": pairs}), encoding="utf-8")
        run = subprocess.run(["typst", "compile", "--root", "/", "--ignore-system-fonts",
                              "--font-path", HERE.parents[1] / "fonts", "--input", f"data={data}",
                              HERE / "compare.typ", output])
    if run.returncode:
        sys.exit(run.returncode)
    print(f"{output}: {len(pairs)} Bildpaare")


if __name__ == "__main__":
    main()
