---
name: 15_stellschrauben
scope: project
purpose: Was pro ZSF einmalig entschieden wird
---

Die globalen Einstellungen für den Satz stehen in `zsf(...)` in `main.typ`.
Die Indexposition folgt separat der [Dokumentgliederung](30_struktur.md).

```typ
#show: zsf.with(
  title: "Analysis II FS2026",
  author: "Loris Hliddal",
  size: 7pt,
  density: 0.85,
)
```

## Identität

| Name | Vorbelegung | Wirkung |
|---|---|---|
| `title` | `"Zusammenfassung"` | Dokumentkopf und PDF-Titel |
| `author` | `""` | Zeile unter dem Titel im Dokumentkopf, und PDF-Autor |
| `subject` | `""` | nur PDF-Keywords — auf der Seite unsichtbar |
| `release`, `build` | aus `sys.inputs` | Kennungen aus dem Makefile |

## Grösse und Dichte

| Name | Vorbelegung | Wirkung |
|---|---|---|
| `size` | `8pt` | Grundgrösse für Text, Formeln und Balken |
| `content-scale` | `1.0` | Grössenfaktor für den Bausteininhalt |
| `prose-scale` | `1.0` | Grössenfaktor für den Fliesstext |
| `leading` | `1.0` | Zeilenhöhe |
| `density` | `1.0` | vertikale Abstände |
| `density-blocks` | `1.0` | nur die Abstände der Bausteine |
| `density-text` | `1.0` | nur der Absatzabstand im Fliesstext |
| `density-tables` | `1.0` | nur Zell- und Zeilenabstand |
| `density-structure` | `1.0` | nur Balkenpolsterung und der Abstand zu ihrem Inhalt |

`content-scale` wirkt auch auf Formeln und Tabellenzellen. `prose-scale`
betrifft den verbindenden Fliesstext. Die Titelbalken folgen `size`.

Bei einer beauftragten Verdichtung zuerst Stoff und Doppelungen im erlaubten
Umfang beurteilen. Bewusste Schrift- und Spaltenentscheidungen erhalten.
`density` skaliert vertikale Abstände. Die Bereichsfaktoren multiplizieren
damit die jeweiligen Grundabstände. Für ein einzelnes Kapitel oder einen
Anhang gibt es `density-scope(0.85)[…]`. Bei `breakable: true` dürfen die
umschlossenen Boxen umbrechen, sofern sie lokal nichts anderes festlegen.
Für einzelne Boxen dienen die [Regler](20_bausteine.md).

Bei autorisierter Satzanpassung nach der Ursache zuerst `density`, dann
`size` und zuletzt `leading` anpassen. Danach auf kollidierende Formelzeilen
prüfen. Das [Seitenbudget](00_meta.md) bleibt vom Auftrag abhängig.

## Seite und Schrift

| Name | Vorbelegung | Wirkung |
|---|---|---|
| `columns` | `4` | Spaltenzahl |
| `margin` | `4mm` | Rand des Satzspiegels, unten mindestens 4,6 mm für die Fusszeile |
| `gutter` | `3.5mm` | Steg zwischen den Spalten |
| `font` | `"Carlito"` | Dokumentschrift |
| `math-font` | NewCM Sans Math | Formelschrift |
| `mono-font` | DejaVu Sans Mono | Code |
| `lang`, `region` | `"de"`, `"CH"` | Silbentrennung und Sprachregeln |
| `justify` | `false` | Blocksatz statt Flattersatz |
| `bind-units` | `true` | hält Zahl und Einheit in einer Zeile (`10 m/s`) |
| `sense-breaks` | `true` | beginnt Sätze und Werte auf einer neuen Zeile, wenn der Text dadurch nicht höher wird |
| `check-overflow` | `true` | prüft abgesetzte Formeln und `formula-line` auf Überbreite |

## Farbe und Bausteine

| Name | Vorbelegung | Wirkung |
|---|---|---|
| `palette` | 18 Slots | die Kapitelfarben (`30_struktur`) |
| `quantities` | `(:)` | Grössenfarben des Fachs (`50_formeln`) |
| `quantity-colors` | `true` | `false` nimmt sie für den S/W-Druck zurück, ohne die Vergabe anzutasten |
| `highlighter` | `false` | `true` setzt die ZSF für Plotter und Leuchtstift: alles Schwarze in einer Strichbreite (kein Fett, keine grösseren Titel, kein Grau), Farbe hinter der Schrift für Bedeutung (Kernaussage, Zielformel, Falle, Erkennungsmerkmal, Wegweiser, Beispiel, Formelstränge), Farbe als Linie für den Ort (Kapitel, Abschnitt, Verweisziel). Boxtitel bleiben sonst ohne Farbe; eine lokal laut gesetzte Formel bekommt einen farbigen Rahmen. Die Palette enthält dann Stiftfarben, die in `palette.typ` nicht schon eine Bedeutung haben. |
| `formula-style` | `(weight: "loud", align: center, pad: "tight")` | Vorbelegung für `formula` |
| `index-pages` | `true` | Druckseite bei einer eindeutigen direkten Fundstelle |
| `image-height` | `1.1cm` | Bildhöhe in einer Tabellenzeile |
| `figure-height` | `2.6cm` | Bildhöhe als eigener Block |

Bei `formula-style` genügen die gewünschten Felder, etwa
`formula-style: (weight: "quiet",)`. Argumente am einzelnen `formula` haben Vorrang.

Bildhöhen bleiben beim Verdichten gleich. Eine explizite Höhe in
`image(…, height: …)` hat Vorrang.
