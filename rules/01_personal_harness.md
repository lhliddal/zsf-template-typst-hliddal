---
name: 01_personal_harness
scope: project
purpose: Persönliche Entscheidungen, Push-Autorisierung, Adaptervertrag und langlebige Regeln
---

# Persönliches KI-Harness

Bei echten Entscheidungen: **Problem**, **Drastik** (1–10), Buchstaben-**Optionen**, **Trade-offs**, **Empfehlung**. `1B` wählt B; `1A/B` kombiniert A und B; `1N` lässt den Punkt weg; `1E(eigene Vorgabe)` ersetzt die Optionen. Nicht für bereits klar beauftragte Arbeit verwenden.

Nie eigenständig `git push` oder `git commit && git push`: nur bei ausdrücklichem Push-Auftrag in derselben Nachricht. `rules/*.md` erzeugt `AGENTS.md` und `CLAUDE.md`; nach Änderungen `make sync-rules` und `make check-rules`. Persönliche Grenzen sind `business-fact`, Ergebnischecks `verifier`, temporäre Modell-Kompensationen brauchen `reviewAfter`.
