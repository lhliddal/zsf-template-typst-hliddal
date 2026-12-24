---
name: 40_tabellen
scope: chapters
purpose: Spalten, Zeilen, Tabellenrahmen und gemischte Inhalte
---

## Aufbau

Eine Tabelle braucht genau einen zugehörigen Titel. Das kann ihr eigener
Titel in `tabular` oder der Titel der umgebenden Box sein. Spaltenköpfe
allein ordnen die Tabelle nicht inhaltlich ein.

```typ
#tabular(
  title: [Vergleich], cols: (0.8, 1.4, 1),
  [Fall], [Bedingung], [Wert],
  [A], [$x > 0$], [$+1$],
)
```

`cols` enthält relative Gewichte oder feste Längen. Die ersten Zellen bilden
die Kopfzeile. Bei `table.cell(colspan: 3, align: center)[…]` zählt die
überspannte Breite. Bei `rowspan` oder expliziter Platzierung die Zuordnung
der Zellen selbst prüfen. Ein Bild in einer Zelle übernimmt `image-height`.

## Regler

| Regler | Werte, Standard zuerst | Wirkung |
|---|---|---|
| `header` | `true`, `false` | farbige Kopfzeile |
| `zebra` | `true`, `false` | abwechselnde Zeilenfarbe |
| `grid` | `"both"`, `"horizontal"`, `"none"` | innere Linien |
| `rows` | `"normal"`, `"roomy"`, `"tight"` | vertikaler Zellabstand |
| `colsep` | `"normal"`, `"tight"` | horizontaler Zellabstand |
| `font` | `"normal"`, `"dense"` | Schriftgrösse |
| `align` | `left`, `center`, `right` | gemeinsam oder je Spalte, etwa `(left, right)` |
| `tone` | `auto` | Farbwelt nach den [Boxreglern](20_bausteine.md) |
| `breakable` | `auto`, `false`, `true` | Umbruch über Spalten |

Mit eigenem Titel gelten zusätzlich `frame` und `weight` für die Box.
`breakable: auto` folgt dort dem Bereich, standardmässig bleibt die Box
zusammen. Ohne eigenen Titel darf die Tabelle fliessen. Mit `breakable: false`
bleibt auch eine solche Tabelle zusammen.

Brüche, Wurzeln und Indizes zählen zur automatischen Zeilenhöhe. Mit
`rows: "normal"` beginnen. `"roomy"` gibt vertikal mehr Platz, `colsep: "tight"`
schafft Raum bei knapper Breite. Bei `rows: "tight"` zählt auch die sichtbare
Unterkante von Text und Inline-Code.

## Gemischte Inhalte und Linien

Für Tabellen mit Text oder Formeln in derselben Box `tablebox` verwenden.
Nur Text und Formeln in `inset` setzen. Das Tabellenraster reicht bis an den
direkten Boxrand. Bei einer Tabelle mit eigenem Titel begrenzt die Box die
Tabelle. Ohne eigenen Titel setzt `tabular` selbst obere und untere
Abschlusslinien. Keine manuellen `table.hline` für diese Begrenzung ergänzen.
