#!/usr/bin/env python3
"""Prüft die tatsächlichen Balkenkanten im gerenderten SVG."""
from pathlib import Path
import os
import re
import subprocess
import tempfile
import xml.etree.ElementTree as ET

root = Path(__file__).resolve().parents[1]
body = """
= Kapitel <chapter>
== Abschnitt <section>
=== Unterabschnitt
Text zwischen den Titeln.
== Nach Text
#panel[Inhaltsbox][Inhalt]
== Nach Box
"""

def bars(path, box_heads=False):
    result = []
    def walk(element, y=0):
        transform = re.fullmatch(r"translate\(([-\d.]+) ([-\d.]+)\)", element.get("transform", ""))
        if transform:
            y += float(transform[2])
        shape = element.get("d", "")
        if shape.startswith("M 0 0m 0 "):
            radius = float(re.search(r"m 0 ([\d.]+)", shape)[1])
            height = float(re.search(r"v ([\d.]+)", shape)[1]) + 2 * radius
            result.append((y, height))
        elif box_heads and element.get("fill", "").startswith("oklch(88.5%") and shape.startswith("M 0 0v "):
            height = float(re.search(r"v ([\d.]+)", shape)[1])
            result.append((y, height))
        for child in element:
            walk(child, y)
    walk(ET.parse(path).getroot())
    return result

with tempfile.TemporaryDirectory(prefix="zsf-heading-spacing-") as directory:
    for size, density, front, show_rule in [(8, 1, False, False), (8.5, 1, False, False), (9.5, 0.7, False, False), (8.5, 1, True, False), (8.5, 1, True, True)]:
        source = Path(directory) / "probe.typ"
        output = source.with_suffix(".svg")
        source.write_text(
            '#import "@local/zsf:0.1.0": *\n'
            f'#show: zsf.with(title: "Probe", author: "Autor", size: {size}pt, density: {density})\n'
            + ("#show math.equation.where(block: false): box\n" if show_rule else "")
            + (body.replace('= Kapitel <chapter>', '#front("Stichwortverzeichnis")') if front else body),
            encoding="utf-8")
        subprocess.run(["typst", "compile", str(source), str(output)], check=True,
                       env={**os.environ, "TYPST_FONT_PATHS": str(root / "fonts")})
        rendered = bars(output)
        assert len(rendered) == 6, rendered
        # Dokumentkopf; Kapitel; Abschnitt; Unterabschnitt; nach Text; nach Box.
        for previous, following in zip(rendered[:3], rendered[1:4]):
            gap = following[0] - previous[0] - previous[1]
            assert abs(gap - 1) < 1e-6, (size, density, gap)
        assert rendered[4][0] - sum(rendered[3]) > 1
        assert rendered[5][0] - sum(rendered[4]) > 1
        source.write_text(
            '#import "@local/zsf:0.1.0": *\n'
            f'#show: zsf.with(title: "Probe", author: "Autor", size: {size}pt, density: {density})\n'
            '= Kapitel\n== Panel\n#idx("Eintrag")\n'
            '#panel[Material und Vorzeichen][Text #panel[Innere Box][Inhalt]]\n'
            '== Formel\n#idx("Formel")\n#idx-see("Alias", "Formel")\n'
            '#formula[Polarform][$x=1$]\n'
            '== Tabelle\n#tabular(title: [Tabelle], cols: (1,), [Kopf], [Zelle])\n'
            '== Fakten\n#facts[Fakten][- Eintrag]\n', encoding="utf-8")
        subprocess.run(["typst", "compile", str(source), str(output)], check=True,
                       env={**os.environ, "TYPST_FONT_PATHS": str(root / "fonts")})
        rendered = bars(output, box_heads=True)
        assert len(rendered) == 11, rendered
        for previous, following in [(rendered[2], rendered[3]), (rendered[5], rendered[6]),
                                    (rendered[7], rendered[8]), (rendered[9], rendered[10])]:
            gap = following[0] - sum(previous)
            assert abs(gap - 1) < 1e-6, (size, density, "Titelbox", gap)
        assert rendered[4][0] - sum(rendered[3]) > 1, "Innere Box erbt äusseren Titelabstand"
print("heading-spacing: 1 pt für Dokumentkopf, Überschriften und folgende Titelboxen; Inhalt unterbricht die Folge")
