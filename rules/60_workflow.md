---
name: 60_workflow
scope: project
purpose: Bauen, prüfen, Regeln und lokale Ausgabe pflegen
---

## Bauen und prüfen

Im jeweiligen Projekt nach einer abgeschlossenen Änderung `make build` ausführen.
Im Fach gelten zusätzlich die Prüfungen aus dem lokalen Einstieg. Die Bibliothek
und ihre Schriften kommen aus der dort festgelegten Quelle. Auf eine im System
installierte Schrift darf ein Fach-Build nicht angewiesen sein.

| Befehl im Template | Ergebnis |
|---|---|
| `make build`, `make watch` | Referenz einmalig bzw. laufend setzen |
| `make catalog` | Katalog nach Änderungen an API oder Katalog neu setzen |
| `make check` | Vor Commit die vorhandenen Prüfungen ausführen, Hinweis auf veralteten Katalog beachten |
| `make fork NAME=zsf-fach-fs2026` | Lokale Schreibvorlage mit installiertem Package anlegen |
| `make fmt` | Quellen mit typstyle formatieren, falls installiert |

Die Beschreibung der einzelnen Prüfungen steht in der [README](../README.md#prüfen).
Fachinhalt gehört nach `chapters/`, Bilder nach `graphics/`, Gestaltung nach `src/`,
Vorführungen nach `showcase/`, Tests nach `tests/`. Neue Dateien am passenden Ort
unterbringen und englische ASCII-Namen verwenden.

## Eine aktuelle Ausgabe

Die kanonische PDF aus `make build` ersetzen und verlinken. Die Quellhistorie
liegt in Git. Keine zusätzlichen datierten PDFs, Rework-Fassungen oder parallelen
Quellkopien ablegen. Der stabile Downloadpfad des Release-Systems bleibt erhalten.

Nur bei ausdrücklichem Vergleichsauftrag oder entsprechender Fachvorgabe
temporäre Vergleiche anlegen und danach entfernen. Form und Werkzeug stehen
im nächsten Abschnitt.

## Vorher/Nachher präsentieren

Verlangt der Nutzer Änderungen oder Vorschläge als Vorher/Nachher, ist ein
nummeriertes PDF gemeint. Eine Liste im Chat ersetzt es nicht.

- **Eine Seite pro Nummer.** Das PDF beginnt direkt mit Nr. 1, ohne Titelseite
  und ohne Übersicht. Mit der Nummer gibt der Nutzer Feedback, z. B. «7 weglassen».
  Sie bleibt über alle Fassungen und im Chat dieselbe.
- **Zuerst drei getrennte Texte, direkt darunter das Bildpaar:**
  *a Situation* (wie es ist und was stört), *b Verbesserung und Grund* (was sich
  ändert und warum), *c Kommentar* (ehrliche Einschätzung mit Aufwand, Nachteilen
  und offenen Punkten).
- **Echte Ausschnitte aus dem gesetzten PDF**, links Vorher, rechts Nachher, mit
  Seite und Spalte. Der Wortlaut ist vollständig lesbar und nicht zusammengefasst.
  Orange Balken markieren die geänderten Zeilen.
- **Auch Vorschläge werden gesetzt gezeigt.** Dafür eine Probekopie des Fachs
  ausserhalb des Repos bauen. Das Fach selbst bleibt bis zum Entscheid unverändert.
- Ohne Rangfolge gilt die Dokumentreihenfolge. Bei Vorschlägen dürfen die
  wichtigsten zuerst stehen, mit der Empfehlung als `tag`.

`tools/compare/example.toml` als `build/compare-<thema>/pairs.toml` ins Fach
kopieren, beide PDFs danebenlegen und Texte und Textanker eintragen. Dann im Template
`python3 tools/compare/compare.py <Pfad zu pairs.toml>` ausführen. Vor der Übergabe
jede Seite ansehen: Schnittkanten, Balken und Umbrüche im Nachher-Bild.
Vorher prüfen, dass `build/` im Fach von Git ignoriert wird.

## Regeln und lokale Ablage

Nur `rules/00_codex_entry.md` wird als `AGENTS.md` geladen. Die übrigen Regeln
bleiben verbindlich und werden je nach Aufgabe gelesen. Nach Regeländerungen
`make sync-rules` und `make check-rules` ausführen. Den generierten Einstieg und
seinen Symlink nie direkt bearbeiten.

Persönliche Grenzen sind `business-fact`, Ergebnisprüfungen `verifier`.
Temporäre Modell-Kompensationen brauchen eine Begründung und `reviewAfter`.
Vorhandene Prüfungen erhalten. Bei reiner Pflege der Arbeitsumgebung keine
zusätzlichen Prüffamilien oder fachlichen Änderungen auslösen.

Im Sammelordner gilt `.workspace/OPERATING_RULES.md`. Nach Strukturänderungen
von dort `node .workspace/finder-visibility.mjs hide` und anschliessend
`node .workspace/finder-visibility.mjs check` ausführen. Ausgeblendete Dateien
bleiben verbindlich. Für die Finder-Ansicht keine Dateien verschieben,
umbenennen oder löschen. Speicher nie automatisch bereinigen.
