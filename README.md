# Zusammenfassungen mit Typst

Das Hliddal-Template unterstützt Verständnis, Prüfungsvorbereitung und
selbstständiges Anwenden. Wo das Fach es erlaubt, dient die ZSF auch als
Nachschlagewerk in der Prüfung. A4 quer mit vier Spalten ist der Standard.
Schrift, Spalten und Formelstil werden für das Fach in `main.typ` gewählt.

## Einstieg nach Aufgabe

| Ziel | Einstieg |
|---|---|
| Ein aktives Fach im persönlichen Sammelordner beginnen | [Fachgenerator](../README.md#neues-typst-fach) mit eigenständigem Build und fest eingebundener Bibliothek |
| Die Vorlage lokal ausprobieren | `make fork NAME=zsf-beispiel-fs2027` mit dem installierten Package |
| Eine unabhängige Vorlage weitergeben | [Starterpaket](#starterpaket-fürs-zsf-archiv) mit relativen Importen |
| Einen passenden Baustein finden | [Stilhilfe](template/docs/style-guide.md) für die Auswahl und [Katalog](katalog.pdf) mit klickbaren IDs |
| Eine Funktion nachschlagen | [Referenz](template_fs0000_hliddal.pdf) und [Quellen](showcase/main.typ) |
| Einen Zusammenhang überarbeiten | [ZSF-Prinzipien](rules/80_didaktik.md) und die lokalen Fachvorgaben |

## Anfangen

```bash
make install                       # Package unter @local/zsf bereitstellen
make build                         # Referenz  → template_fs0000_hliddal.pdf
make catalog                       # Katalog   → katalog.pdf
make watch                         # live nachbauen
make fork NAME=zsf-beispiel-fs2027
```

Die Referenz zeigt die Bausteine im Satz und dient der Prüfung mit
`make coverage`. Der Katalog stellt Varianten nebeneinander. Sein Inventar
wird aus der Bibliothek abgeleitet.

Die ZSF beginnt immer mit Titel und Autorenzeile. `index-position` in `main.typ`
wählt das optionale Stichwortverzeichnis: `"front"` vorne, `"back"` hinten
(vor dem Schlusswort) oder `"off"` aus. Das Schlusswort steht am Dokumentende. Referenz
und Fork-Vorlage verwenden dafür `template/chapters/99_closing.typ` mit den
Links zur ZSF-Seite und zum Typst-Template.

```bash
cd ../zsf-beispiel-fs2027
make watch                         # schreiben, PDF aktualisiert sich
```

Voraussetzungen: `typst` (0.15+), `make`, `python3`, optional `pdfinfo` für die
Identitätsprüfung.

Die Schriften liegen im Repository und werden dem Compiler vom Makefile
übergeben — deshalb immer über `make`, nicht über `typst` direkt. Wer sie auch
im Editor sehen will (Vorschau in VS Code, tinymist): `make fonts` kopiert sie
einmalig nach `~/Library/Fonts`.

Der lokale Fork enthält `main.typ`, Kapitel, Grafiken, Stilhilfe und Makefile.
Er verwendet `@local/zsf` über einen Symlink auf dieses Repository unter macOS.
Die eigenständigen Fachprojekte enthalten ihre Bibliothek mit Schriften unter
`vendor/` und verwenden den in `.github/zsf-build.json` dokumentierten Stand.

## Ein Kapitel sieht so aus

```typ
#import "@local/zsf:0.1.0": *

= Ableitungen <ch:ableitungen>
== Rechenregeln <sec:regeln>

Fliesstext braucht keinen Baustein. Zentrale #kw(term: "Fachbegriff")[Fachbegriffe]
werden markiert und landen damit automatisch im Register.

#formula(weight: "caption")[Kettenregel][
  $ dif / (dif x) f(g(x)) = f'(g(x)) dot g'(x) $
  #note[Von aussen nach innen ableiten.]
]

#warn[#danger[Nur für differenzierbare $g$.] Sonst greift die Regel nicht.]

#tabular(title: [Übersicht], cols: (1, 1.4),
  [Funktion], [Ableitung],
  [$x^n$], [$n x^(n-1)$],
  [$e^x$], [$e^x$],
)
```

## Was es gibt

**Stellschrauben** — 34 benannte Argumente von `zsf(...)`. Die
[Übersicht](rules/15_stellschrauben.md) beschreibt die Vorbelegungen.
Bei `formula-style: (weight: "quiet",)` erhalten Formeln fachweit eine
Akzentkante. `align` und `pad` lassen sich ebenso vorbelegen. Eine lokale
Angabe wie `formula(weight: "caption")` hat Vorrang. Zu breite abgesetzte
Formeln meldet der Build standardmässig.

Über [Verweise und Register](rules/30_struktur.md) erreicht man in der PDF
die markierte Stelle. Bei einem eindeutigen Ziel ist die ganze Zeile
anklickbar. Bei mehreren Zielen wählt man die passende Abschnittsnummer. Die farbigen Nummern dienen gleichzeitig der Orientierung auf Papier.

## Prüfen

```bash
make check       # alles, in wenigen Sekunden
```

| Stufe | Frage |
|---|---|
| `test` | Stimmen die reinen Funktionen? |
| `errors` | Werden typische Eingabefehler verständlich gemeldet? |
| `lint` | Steht Gestaltung im Kapitel oder ein hartes Mass ausserhalb von `config.typ`? |
| `knobs` | Hat **jede** Stellschraube eine messbare Wirkung? |
| `coverage` | Werden die benannten Exporte vorgeführt und sind die Stellschrauben dokumentiert? |
| `warnings` | Bauen Referenz, Katalog und Fork-Vorlage ohne eine einzige Compiler-Meldung? |
| `identity` | Trägt das PDF Titel, Autor und Kennungen — mit ihren Werten? |
| `fork-check` | `typst init` + `make build`: Funktioniert der Fork-Weg am Tag 1? |

Die automatischen Prüfungen ergänzen die Sichtkontrolle des gesetzten Dokuments.
`make check-rules` prüft den aus `rules/00_codex_entry.md` erzeugten Einstieg.

## Starterpaket fürs ZSF-Archiv

`python3 tools/build_starter.py 1.0.0 /pfad/zur/ausgabe --ref HEAD` baut aus
dem gewählten Git-Stand das Starter-ZIP mit Schriften und Lizenzen sowie
die beiden vorhandenen PDFs (Referenz und Baustein-Katalog). Der Starter
wird nach dem Entpacken in einem frischen Ordner kompiliert und verwendet
die Bibliothek über relative Pfade. Die Version des ZIPs ist unabhängig
vom lokalen `@local/zsf`-Package. Die Lizenztexte liegen in `tools/licenses/`.
Fachgenerator und ZIP verwenden dieselbe Kopierfunktion in `tools/build_starter.py`.

## Aufbau

```
lib.typ        die öffentliche API — das Einzige, was ein Kapitel importiert
src/           das System: config, knobs, palette, readability, sense-breaks, structure,
               blocks, tables, media, markup, maths, index
template/      was ein Fork bekommt
showcase/      die Referenz-Implementierung
catalog/       der Baustein-Katalog
fonts/         Carlito (OFL) und NewCM Sans Math (GUST)
rules/         Einstieg und gezielt geladene Fachregeln
tests/         der Harness
tools/         Starterpaket, Regelabgleich und Vorher/Nachher-Vergleich (compare/)
```

Die [Migrationshilfe](MIGRATION.md) ordnet die früheren LaTeX-Bausteine den Typst-Aufrufen zu.

## Lizenz

MIT für den Code. Schriften unter ihren eigenen Lizenzen: Carlito (SIL OFL 1.1),
New Computer Modern (GUST Font License).
