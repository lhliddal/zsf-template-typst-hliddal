---
name: 00_codex_entry
scope: project
purpose: Kompakter Codex-Einstieg und Quellenwege
---

# ZSF – Codex-Einstieg

Persönliche Arbeitsregeln kommen global. Diese lokale Regel ergänzt Fach-/Templategrenzen: Originale und bewusste Entscheidungen erhalten, Ursachen und verwandte Fälle verstehen, unnötige Patchschichten vereinfachen. Keine ungefragte Inhaltskürzung oder neue Bausteine/Pakete. Schweizer Schreibweise; Chat-Mathematik als gerenderte Formelblöcke. ZSF beginnt mit Titel und Autor ohne zusätzliche Statuszeile; Stichwortverzeichnisposition bleibt nutzergewählt.

Echte Entscheidungen mit Problem, Drastik, sinnvollen Optionen (mindestens drei wenn vorhanden), Trade-offs und Empfehlung. `1A/B` kombiniert, `1N` lässt aus, `1E(eigene Vorgabe)` ersetzt. Push nur auf ausdrücklichen Auftrag derselben Nachricht; keine Bildschirmsteuerung ohne Zustimmung. Keine Secrets, persönliche Regeln oder Originalquellen in veröffentlichbare Fachhistorien übernehmen.

## Quellen nach Auftrag

- Vor Inhalts-/Layoutarbeit die Regeln `00_meta.md`, `80_didaktik.md` und vorhandene Mandatsregeln im lokalen `rules/` lesen. `80_didaktik.md` trägt die gemeinsamen ZSF-Prinzipien: bewusste Stoffauswahl (bei zweifelhaftem Nutzen eher weglassen), intuitive Einordnung, konkrete Anwendung und ersetzendes Rework. Stilmittel nach Nutzen wählen. Bewusste fachspezifische Ausnahmen haben Vorrang. Das Fachmaterial und Quellenverzeichnis bestimmen erlaubte Quellen; keine Prüfungsquellen verwenden, wenn lokal ausgeschlossen.
- Fachliche Details und Gestaltungskonventionen liegen in `rules/`; nur die für die Änderung passenden Architektur-, Struktur-, Tabellen-, Formel-, Code- oder Indexregeln lesen. Bestehende Bausteine und Regler verwenden, Layout nicht in Kapitel-Fachinhalt mischen.
- Build/Verifikation/Harness-Pflege: `rules/60_workflow.md`; vor Git/Veröffentlichung `rules/70_github.md` und die Parent-Vorgaben zu bereinigter Fachhistorie beachten. Verbindliche Gates erhalten, keine zusätzliche Prüffamilie für reine Harness-Arbeit.

Alle lokalen Fachregeln bleiben verbindlich; die kompakte Injection ersetzt deren pauschale Volllektüre durch gezielte Quellenwege. Diesen Einstieg in `rules/00_codex_entry.md` pflegen und den vorhandenen Regel-Sync/Driftcheck ausführen.

Template: A4 quer, standardmässig vier Spalten. Gestaltung lebt im Package, Fachinhalt in Kapiteln. Das Template ist Katalog/Referenz; Fach-Forks entwickeln sich eigenständig. `make build` baut, `make sync-rules` und `make check-rules` pflegen diese Injection.
