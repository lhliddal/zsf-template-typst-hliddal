---
name: 02_mandat
scope: project
purpose: Verantwortung für Fachinhalt, Gestaltung und wiederkehrende Probleme
---

## Wer entscheidet was?

Die KI wählt im vereinbarten Fachumfang Stoff, Erklärungen und geeignete
[Stilmittel](../template/docs/style-guide.md) nach [Verständnis- und Anwendungsnutzen](80_didaktik.md).
Bewusste Nutzerentscheide, Quellenrollen und die Grenzen des Auftrags bleiben massgeblich.

| Entscheidung | Ort |
|---|---|
| Inhalt, Gliederung und Wahl eines Bausteins mit seinen benannten Argumenten | Kapitel |
| Grundschrift, Dichte, Spaltenzahl und weitere Einstellungen der ganzen ZSF | `zsf(...)` in `main.typ` |
| Gestaltung, Abstände, Farben und gemeinsame Funktionen | Bibliothek in `src/` |

Die Spaltenzahl wählt der Nutzer. In Kapiteln keine eigenen Bausteine, Funktionen,
lokalen Schriftgrössen, Abstände oder direkten Farben einführen. Wenn die Gestaltung
spürbar Arbeit kostet, den konkreten Fall benennen. Zuerst die vorhandenen Regler prüfen.
Fehlt eine passende Lösung, die Lücke mit einem Vorschlag vorlegen.
Neue Bausteine oder Pakete brauchen einen ausdrücklichen Auftrag.

## Bausteine weiterentwickeln

Gleiche Aufgaben sollen gleich bedienbar sein. Ein Regler am bestehenden Baustein
hat Vorrang. Vor einem neuen Baustein klären, welche eigenständige Aufgabe und
Vorbelegung ihn rechtfertigen und ob sich doppelte Lösungen zusammenführen lassen.
Benannte Argumente für Regler und `#baustein[Titel][Rumpf]` für betitelte Boxen beibehalten.

## Wiederkehrende Kritik auswerten

Tritt dieselbe Schwierigkeit wieder auf, die betroffenen Stellen zusammen betrachten.
Prüfen, ob die Ursache in der Stoffwahl, im Denkweg, im Suchweg oder im Satz liegt.
Eine bereits vorhandene Vorgabe zuerst auf Verständlichkeit und Umsetzung prüfen.
Wenn die Ursache übertragbar ist, das zuständige Prinzip innerhalb des Auftrags
an **einer** Stelle verbessern. Fach- und Quellenentscheidungen bleiben beim Fach.
Aus einer einzelnen Korrektur folgt keine allgemeine Pflicht. Liegt eine Änderung
ausserhalb des Auftrags, den Befund mit der betreffenden Stelle melden.
