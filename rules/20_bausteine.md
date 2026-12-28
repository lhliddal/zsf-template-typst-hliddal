---
name: 20_bausteine
scope: chapters
purpose: Aufrufe und Regler für Boxen, Abbildungen, Listen und Code
---

## Boxen

Die [Stilhilfe](../template/docs/style-guide.md) unterstützt die Auswahl.
Für normalen Fliesstext genügt ein Absatz. Boxen folgen dem Muster
`#panel[Rumpf]` oder `#panel(weight: "quiet")[Titel][Rumpf]`.
Die benannten Argumente lassen sich in beliebiger Reihenfolge kombinieren.

| Baustein | Vorbelegung gegenüber `panel` |
|---|---|
| `panel[Titel][…]` | Allgemeine Inhaltsbox |
| `warn[…]` | Warnton und Standardtitel «Achtung» |
| `formula[Name][…]` oder `formula[…]` | `surface: "emphasis"` und `frame: "hard"`. Titelstil, Ausrichtung und Innenabstand aus [formula-style](15_stellschrauben.md) |
| `picture[Titel][…]` | Zentrierte Zeichnung auf weisser Fläche |
| `steps[Titel][…]` | Zentrierte Herleitung auf Weiss mit knappem Innenabstand und deutlichem Rahmen |
| `code[Titel][…]` | Weisse Fläche mit knappem Innenabstand |
| `tablebox[Titel][…]` | `pad: "none"` und `frame: "hard"` für bündige [Tabellen](40_tabellen.md) |

| Regler | Werte, Standard für `panel` zuerst | Wirkung |
|---|---|---|
| `tone` | `auto`, `"neutral"`, `"warn"`, `"key"`, `"hub"`, `"example"`, eine Farbe | Farbwelt der ganzen Box; `"key"` ist die goldene Schlüsselbox ([Auswahl](30_struktur.md#schlüsselformeln)); `"hub"` (Wegweiser) und `"example"` färben nur im Leuchtstift-Modus den Titel |
| `weight` | `"loud"`, `"quiet"`, `"caption"` | Titelbalken, Akzentkante oder Titel über der Box |
| `pad` | `"normal"`, `"tight"`, `"none"`, `"bar"` | Innenabstand |
| `frame` | `"soft"`, `"strong"`, `"hard"`, `"none"` | Rahmenstärke |
| `surface` | `auto`, `"plain"`, `"quiet"`, `"emphasis"` | Hintergrund |
| `align` | `left`, `center`, `right` | Ausrichtung des Inhalts |
| `font` | `"normal"`, `"dense"` | Schriftgrösse des Inhalts |
| `tag` | `none` oder Inhalt | Zusatz rechts im Titel |
| `breakable` | `auto`, `false`, `true` | Spaltenumbruch innerhalb der Box |

Lokale Argumente haben Vorrang. `tone` gilt auch für Trenner und
Zwischenschritte. `"neutral"` eignet sich für Konventionen und Legenden.
`weight: "quiet"` ersetzt den umlaufenden Rahmen durch eine Akzentkante
und hält den Titel auch ohne Innenabstand davon frei.
`breakable: auto` übernimmt die Bereichsvorgabe. Standardmässig bleibt die
Box zusammen, einschliesslich der Beschriftung mit `weight: "caption"`.
Bei bewusst umbrechbaren Boxen bleibt die Beschriftung am Anfang des Inhalts.

## Inhalt und Abstände

- `sep()` trennt zusammengehörige Blöcke in einer Box. `sep(label: [Fall B])`
  benennt den folgenden Block. `inset[…]` gibt Text in randlosen Boxen Innenabstand.
- `note[…]` setzt eine kurze Anmerkung. Hohe Brüche und tiefe Indizes erhalten
  standardmässig Platz. `note[A][B]` hält Teile nach
  Möglichkeit einzeln zusammen. Überbreite Teile dürfen auf mehrere Zeilen
  fliessen.
- `formula-line($…$, […])` platziert die Notiz rechts neben der Formel,
  bei Platzmangel darunter.
- `before[…]` bindet den Text an den folgenden Block. `after[…]` setzt
  den Text mit kleinem Abstand unter den vorigen.
- `gap()` setzt einen vertikalen Abstand zwischen Blöcken. Verfügbare
  Stufen sind `"xs"`, `"s"`, `"m"` (Standard), `"l"` und `"section"`
  für einen Themenwechsel. Der Abstand fällt mit benachbarten Rändern zusammen.
- `split(links, rechts, ratio: 0.4)` setzt zwei Teile nebeneinander.
  `ratio` bestimmt den linken Anteil, standardmässig die Hälfte.
- `facts[Titel][- …]` und `facts[Titel][+ …]` nutzen die native Aufzählung
  bzw. Nummerierung. `item[Marke][Text]` setzt einen vorhandenen Eintragskopf.
  Keine Marke allein aus formalen Gründen erfinden.
- In `steps` einen einzeiligen Fall mit `case[Bedingung][Ausdruck][Resultat]`
  zeigen, längere Ketten mit `given`, `step` und `target` zusammensetzen.
- Bei `code` die Sprache am nativen Codeblock angeben. Zeilen so kurz
  halten, dass die Einrückung beim Umbruch in der Spalte erhalten bleibt.

## Bilder und Diagramme

- Den Pfad am Bild im Kapitel angeben, etwa `fig(image("../graphics/x.svg"), cap: [Aufbau])`.
  `fig` kann auch mehrere Bilder in einer Reihe aufnehmen. Innerhalb einer Box
  entfallen bei `fig` standardmässig der zweite Rahmen und der Innenabstand.
  `fig-side(image("../graphics/x.svg"))[…]` setzt das Bild neben Text.
  `caption[…]` ergänzt eine eigene Zeichnung in `picture`.
- Die Bildhöhe folgt dem Container. `height` nur bei begründeter Abweichung
  setzen. Für Plots Vektorgrafiken verwenden.
- Im Rahmen bereits genehmigter Pakete eignen sich `@preview/cetz` und
  `@preview/cetz-plot` für Funktionsverläufe und Geometrie, `@preview/fletcher`
  für Flussbilder und Kreisprozesse. Exakte Kennfelder von Simulationen oder
  Stoffdaten mit einem reproduzierbaren Skript als SVG in `graphics/` ablegen.
- In Zeichnungen `diagram-label[…]` für Beschriftungen nutzen und die
  Farbwelt über `tone()` in `context` beziehen, etwa `tone().accent`,
  `tone().rule` oder `tone().frame-hard`. Die Zuordnung von Farben,
  Linien und Erklärungen beschreibt die [Stilhilfe](../template/docs/style-guide.md).
