# Hliddal-Stilmittel

Die gemeinsamen [ZSF-Prinzipien](../../rules/80_didaktik.md) bestimmen Stoffauswahl,
intuitives Verständnis, konkrete Anwendung und ersetzende Überarbeitungen;
der [Sprachstil](../../rules/00_meta.md) gilt in der gewählten Dokumentsprache.
Diese Übersicht erklärt die vorhandenen Darstellungsmittel. Vor neuen ZSF
und beauftragten Kapitelüberarbeitungen lesen; nach tatsächlichem Nutzen
wählen, ohne jedes Mittel zu erzwingen.

## Übersicht

| Stilmittel | Zweck und Einsatz | Typst |
|---|---|---|
| Terme über Umformungen farbig verfolgen | Dieselbe Farbe verbindet denselben Term zwischen Ausgangsform und Ergebnis; hilfreich bei mehreren Strängen. Keine Farbe zur blossen Betonung. | `markA`, `markB`, `markD` für die Stränge; `markC` für Ziel/Endform |
| Grössenfarben | Eine wiederkehrende Grösse behält ihre Farbe im ganzen Dokument. Einmal global vergeben, nicht pro Formel neu. | `quantities` in `zsf(...)`, danach `quantity` |
| Geschweifte Klammern mit Beschriftung | Einen zusammenhängenden Formelteil direkt benennen: Bedeutung, Ausgangsform, faktorisierte Form oder entfallender Term. Unter- oder Oberklammer nach Lesbarkeit wählen. | `underbrace`, `overbrace` |
| Kernaussage hervorheben | Die entscheidende Aussage einer Box schnell wiederfinden; sparsam einsetzen. | `hl` |
| Fachbegriffe und Beschriftungen | Fachbegriff als Suchanker; neutrale Rollen wie Eingabe/Ausgabe ohne Registereintrag. | `kw`, `lbl`; `kw(index: false)` ohne Index |
| Warnung | Eine kurze Bedingung/Falle im Satz markieren; eine längere Erklärung als eigenen Warnblock setzen. | `danger`, `warn` |
| Folgerung | Den Übergang zum Ergebnis sichtbar machen. | `concl` |
| Herleitung und Fallunterscheidung | Bedingung, Zwischenschritt und Ziel als zusammenhängenden Arbeitsweg zeigen. | `steps`, `given`, `step`, `target`, `case` |
| Formel-Anmerkung | Kurz erklären, wann eine Formel gilt oder was ein Term bedeutet. | `note`, `formula-line` |
| Benannter Blockwechsel | Verwandte Formeln/Fälle in einer Box trennen, bei Bedarf mit einer Zwischenbeschriftung. | `sep`, `sep(label: […])` |
| Aussage mit Skizze / Vergleich | Bild und Erklärung oder zwei zusammengehörende Blöcke nebeneinander stellen. | `fig-side`, `split` |
| Vergleichstabelle / Verfahren | Parallele Fälle als Tabelle, eine stabile Schrittfolge als nummerierte Liste zeigen. | `tabular`, `facts` mit `+`-Liste |
| Verweis | Zu einem bereits erklärten Verfahren führen, statt es erneut auszuschreiben. | `xref`, `sec-ref` |

## Verweise: F-07 als bevorzugte Form

**Persönliche Präferenz — business-fact:** F-07 (`xref`) ist Loris' Favorit und wird voraussichtlich die am häufigsten verwendete Verweisform. Der klickbare Pfeilverweis mit Abschnittsnummer und Farbe des Zielkapitels führt präzise zu anderen Abschnitten oder Unterkapiteln, innerhalb desselben Kapitels oder kapitelübergreifend. Einsetzen, wenn der Sprung Suchzeit spart oder zu einem bereits erklärten Verfahren führt. F-08 (`sec-ref`) bleibt die kompakte Alternative für lokale Übersichten.

## Klammern: der Name steht am Teil

```typ
#formula[Zwei Formen desselben Terms][
  $ underbrace(x^2 + 2x + 1, "Ausgangsform")
    = overbrace((x + 1)^2, "faktorisiert") $
]
```

Die Klammer beansprucht ihren Platz selbst. Eine Beschriftung direkt am Term erspart das Suchen nach der gemeinten Stelle. Die frühere LaTeX-Sonderlösung für Klammern über getrennte Tabellenzellen oder Matrixspalten ist hier nicht enthalten; bei einem solchen Fall zuerst die konkrete Lücke prüfen.

## Farbverfolgung

```typ
#formula[Produktregel][
  $ (markA(u) dot markB(v))'
    = markC(markA(u)' dot markB(v))
      + markC(markA(u) dot markB(v)') $
  #hl[Eine Ableitung wirkt jeweils auf einen Faktor.]
]
```

Positional gilt die Farbe innerhalb dieser Herleitung. Grössenfarben dagegen gelten dokumentweit. Beide Farbsprachen nur zusammen einsetzen, wenn die Zuordnung eindeutig bleibt.

## Zusammenspiel

```typ
#formula[Produkt benennen und verfolgen][
  $ underbrace(markA(u) dot markB(v), "Produkt") $
  #note[Die Farben verbinden die Faktoren mit ihren späteren Fundstellen.]
  #hl[Farbe trägt die Zuordnung, die Klammer den Namen.]
]
```

Bei der Kapitelarbeit prüfen: Welche Umformung braucht Zuordnung? Welcher Formelteil braucht einen Namen? Welche einzelne Aussage soll sofort auffallen? Welche Voraussetzung ist eine echte Falle? Vorhandene Bausteine verwenden und nur dort auszeichnen, wo das Lesen oder Wiederfinden einfacher wird.
