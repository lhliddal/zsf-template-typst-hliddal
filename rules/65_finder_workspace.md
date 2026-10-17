---
name: 65_finder_workspace
scope: project
purpose: Lokale Finder-Arbeitsansicht
---

## Finder-Arbeitsansicht

Der Sammelordner `LatexZSFSem2` blendet Systemebene, Harness, Build-Artefakte,
und Archive im macOS Finder bewusst aus. Template-Arbeitsordner bleiben sichtbar.
Das ist nur eine lokale
Darstellungsschicht: versteckte Regeln und Adapter bleiben funktional und
verbindlich. Dateien nie verschieben, umbenennen oder löschen, nur um die
Finder-Ansicht zu verändern. Nach strukturellen Änderungen
`node ../.workspace/finder-visibility.mjs hide` und danach
`node ../.workspace/finder-visibility.mjs check` ausführen.
