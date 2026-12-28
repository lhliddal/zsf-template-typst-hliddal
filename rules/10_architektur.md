---
name: 10_architektur
scope: project
purpose: Verzeichnisse, Package/Fork-Trennung, wo was hingehört
---

## Aufbau des Typst-Package

| Verzeichnis | Rolle |
|---|---|
| `lib.typ`, `src/` | das System — die einzige Stelle mit Gestaltung |
| `template/` | was ein Fach-Fork bekommt (`typst init` kopiert nur das) |
| `showcase/` | technische Referenz im Fluss einer ZSF |
| `catalog/` | dieselben Bausteine nebeneinander, mit ID und Mustertext |
| `fonts/` | Carlito und NewCM Sans Math, mitgeliefert |
| `tests/`, `rules/` | Harness und Regelwerk |

`showcase/` ist die technische Referenz für `make coverage`. Der Katalog
vergleicht Varianten mit einheitlichem Mustertext und festen IDs. Sein
Inventar liest die öffentlichen Namen aus dem geladenen Paket und ordnet sie anhand der Importe ihren Modulen zu. `make check` prüft auch den
warnungsfreien Katalog-Build.

`make fork` erzeugt eine lokale Schreibvorlage aus `template/` mit `main.typ`,
Kapiteln, Grafiken, Stilhilfe und Makefile. Ein eigenständiges Fach im
Sammelordner verwendet einen fest eingebundenen Bibliotheksstand samt
Schriften. Dort die Bibliothek als Ganzes übernehmen. Fachinhalt und
globale Konfiguration bleiben im Fach, Bibliotheksarbeit erfolgt im Template.

## Die Module in `src/`

| Datei | Inhalt |
|---|---|
| `config.typ` | die Stellschrauben, ihre Vorbelegungen und **alle** abgeleiteten Masse |
| `palette.typ` | die 18 Kapitel-Slots, Ton-Ableitung, Kontrast, gedämpfte Tinte |
| `knobs.typ` | Reglerwerte nachschlagen, unbekannte Regler abweisen |
| `readability.typ` | Umbruchschutz für Zahlen und Einheiten |
| `sense-breaks.typ` | Umbrüche an Satzgrenzen ohne zusätzliche Zeile |
| `structure.typ` | Balken, Kapitelfarbe, `front`, `newcol`, Kopf und Fuss |
| `blocks.typ` | die Box und ihre Vorbelegungen, Trenner, Listen, Ketten |
| `tables.typ` | `tabular` |
| `media.typ` | `fig`, `fig-side`, `caption`, das Bild-Höhenbudget |
| `markup.typ` | Inline-Marker, Verweise, Formel-Marker, Grössenfarben |
| `maths.typ` | die Operatoren, die Typst nicht mitbringt |
| `index.typ` | Einträge, Sortierung und verlinkte Ausgabe des Registers |

## Änderungen an `src/`

- Gestaltungsmasse in `config.typ` aus den Stellschrauben ableiten. Relative
  Masse (`em`, `%`, `fr`) skalieren mit. Für eine Änderung wie den Eckenradius
  aller Boxen muss eine Rechenstelle genügen.
- Farbrollen in `palette.typ` mit `tone-of(accent)` ableiten. Neue gefärbte
  Flächen legen die Schriftfarbe fest, damit Marker den Kontrast übernehmen.
- Reglerwerte in einer Tabelle nachschlagen. `pick(name, wert, tabelle)`
  prüft und liefert den Wert im selben Schritt.
