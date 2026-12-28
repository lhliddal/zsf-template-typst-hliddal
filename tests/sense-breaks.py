"""Sätze beginnen auf einer neuen Zeile, aber nie auf Kosten der Höhe."""
import os
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PAIR = "Weitere Produkte und Potenzen #xref(<a>). Fertige Integrale für Polynome #xref(<a>)."
PLACES = {
    "note": f"#note[{PAIR}]",
    "note in formula": f"#formula[T][$ x $ #note[{PAIR}]]",
    "before": f"#before[{PAIR}]",
    "paragraph": f"{PAIR}\n\nEnde",
    "cell": f"#tabular(cols: (1,), [Kopf], [{PAIR}])",
    "list": f"- {PAIR}\n- Zwei",
}


def lines(body, knob="true"):
    src = (
        '#import "/lib.typ": *\n'
        f"#show: zsf.with(columns: 4, sense-breaks: {knob})\n= K <a>\n{body}\n"
    )
    with tempfile.TemporaryDirectory(dir=ROOT / "tests") as tmp:
        typ, pdf = Path(tmp, "t.typ"), Path(tmp, "t.pdf")
        typ.write_text(src)
        env = {**os.environ, "TYPST_FONT_PATHS": str(ROOT / "fonts")}
        subprocess.run(["typst", "compile", "--root", str(ROOT), typ, pdf], check=True, env=env)
        out = subprocess.run(["pdftotext", "-layout", pdf, "-"], check=True, capture_output=True, text=True)
    return [line.strip(" •-–") for line in out.stdout.splitlines() if line.strip()]


for name, body in PLACES.items():
    on, off = lines(body), lines(body, "false")
    assert any(l.startswith("Fertige") for l in on), f"{name}: Satz beginnt nicht auf neuer Zeile: {on}"
    assert not any(l.startswith("Fertige") for l in off), f"{name}: Probe bricht schon von selbst um"
    assert len(on) == len(off), f"{name}: zusätzliche Zeile"

lines("#table(columns: 1, inset: 4pt, [Eins ist ein Satz. Zwei auch, und er ist deutlich länger.])")

glued = lines("Der Verweis springt mit Pfeil und trägt die Farbe des *Zielkapitels*: #xref(<a>) und weiter.\n\nEnde")
assert not any(l.startswith(":") for l in glued), f"Doppelpunkt allein am Zeilenanfang: {glued}"

short = lines("#note[Kurz. Knapp.]")
assert any("Kurz. Knapp." in l for l in short), f"einzeilige Notiz wurde umgebrochen: {short}"
print("sense-breaks: ok")
