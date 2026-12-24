---
name: 00_codex_entry
scope: project
purpose: Kompakter Codex-Einstieg und Quellenwege
---

# ZSF mit Typst

Der persönliche Codex-Kern und die Vorgaben des Sammelordners gelten. Fachentscheidungen und Quellenverbote haben Vorrang. Originale und bestehende Arbeit erhalten. Kürzungen, neue Bausteine und neue Pakete brauchen einen passenden Auftrag. Auf `main` arbeiten, Push nur auf ausdrücklichen Auftrag derselben Nachricht. Keine Bildschirmsteuerung ohne Zustimmung. Keine Secrets ausgeben. Bei echten Entscheidungen das persönliche Entscheidungsprotokoll anwenden.

Jede ZSF beginnt mit Titel und Autor ohne zusätzliche Statuszeile. Die Position des optionalen Registers bleibt nutzergewählt. Schweizer Rechtschreibung und gerenderte Formelblöcke im Chat.

## Einstieg nach Auftrag

Pfade ab `zsf-template-typst/`. Nur die einschlägigen Regeln und unbekannten oder geänderten Quellen nachladen.

- **Fachinhalt und Layout** — zuerst lokaler Facheinstieg und erlaubte Quellen, dann `rules/00_meta.md` (Ziel und Sprache), `rules/02_mandat.md` (Arbeitsteilung) und `rules/80_didaktik.md` (Stoffauswahl, Verständnis, Anwendung, Suchwege und Überarbeitung). Vor neuen ZSF und beauftragter Kapitelarbeit `template/docs/style-guide.md` lesen und Stilmittel nach Nutzen auswählen.
- **Technische Umsetzung** — unter `rules/` je nach Aufgabe `15_stellschrauben.md` für globale Einstellungen, `20_bausteine.md` für Boxen, Bilder und Code, `30_struktur.md` für Gliederung, Verweise und Register, `40_tabellen.md` oder `50_formeln.md`. Vor Änderungen an der Bibliothek `10_architektur.md` und `02_mandat.md` lesen.
- **Bauen, prüfen, Vorher/Nachher zeigen und Regeln pflegen** — `rules/60_workflow.md` und lokale Fachprüfungen beachten. Vor Initialisierung, Commit, Push oder Veröffentlichung `rules/70_github.md` lesen. Persönliche Regeln, Tests und Originale bleiben ausserhalb der Fachhistorie.

Diesen Einstieg in `rules/00_codex_entry.md` pflegen. `make sync-rules` erzeugt `AGENTS.md`, `make check-rules` prüft den Stand. Den Symlink `CLAUDE.md` erhalten.
