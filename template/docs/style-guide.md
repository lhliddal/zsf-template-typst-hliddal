# Hliddal-Stilmittel

Wähle die einfachste Darstellung, die einen Zusammenhang verständlich macht
oder den nächsten Arbeitsschritt erleichtert. Bei einer bereits klaren Aussage
genügt oft ein Satz. Die Auswahl hängt vom Fach und der gewählten
Dokumentsprache ab.

## Übersicht

| Stilmittel | Zweck und Einsatz | Typst |
|---|---|---|
| Terme über Umformungen farbig verfolgen | Dieselbe Farbe verbindet denselben Term zwischen Ausgangsform und Ergebnis; hilfreich bei mehreren Strängen. Keine Farbe zur blossen Betonung. | `markA`, `markB`, `markD` für die Stränge; `markC` für Ziel/Endform |
| Grössenfarben | Eine wiederkehrende Grösse behält ihre Farbe im ganzen Dokument. Einmal global vergeben, nicht pro Formel neu. | `quantities` in `zsf(...)`, danach `quantity` |
| Geschweifte Klammern mit Beschriftung | Einen zusammenhängenden Formelteil direkt benennen: Bedeutung, Ausgangsform, faktorisierte Form oder entfallender Term. Unter- oder Oberklammer nach Lesbarkeit wählen. | `underbrace`, `overbrace` |
| Kernaussage hervorheben | Die entscheidende Aussage einer Box schnell wiederfinden; sparsam einsetzen. | `hl` |
| Schlüsselformel | Die Grundformel des Kapitels und die Formeln, in die man einsetzt, beim Blättern sofort finden. Höchstens eine Stelle pro Abschnitt; die ganze Box nur, wenn ihr ganzer Inhalt zählt. | `target[$ … $]`, ganze Box `tone: "key"` |
| Fachbegriffe und Beschriftungen | Fachbegriff als Suchanker; neutrale Rollen wie Eingabe/Ausgabe ohne Registereintrag. | `kw`, `lbl`; `kw(index: false)` ohne Index |
| Warnung | Eine kurze Bedingung/Falle im Satz markieren; eine längere Erklärung als eigenen Warnblock setzen. | `danger`, `warn` |
| Folgerung | Den Übergang zum Ergebnis sichtbar machen. | `concl` |
| Herleitung und Fallunterscheidung | Bedingung, Zwischenschritt und Ziel als zusammenhängenden Arbeitsweg zeigen. | `steps`, `given`, `step`, `target`, `case` |
| Formel-Anmerkung | Kurz erklären, wann eine Formel gilt oder was ein Term bedeutet. | `note`, `formula-line` |
| Benannter Blockwechsel | Verwandte Formeln/Fälle in einer Box trennen, bei Bedarf mit einer Zwischenbeschriftung. | `sep`, `sep(label: […])` |
| Aussage mit Skizze / Vergleich | Bild und Erklärung oder zwei zusammengehörende Blöcke nebeneinander stellen. | `fig-side`, `split` |
| Vergleichstabelle / Verfahren | Parallele Fälle als Tabelle, eine stabile Schrittfolge als nummerierte Liste zeigen. | `tabular`, `facts` mit `+`-Liste |
| Verweis | Zu einem bereits erklärten Verfahren führen, statt es erneut auszuschreiben. | `xref`, `sec-ref` |

## Suchen und weiterrechnen

Der bevorzugte Pfeilverweis `xref` (F-07) führt in der Farbe des Zielkapitels
zur verlinkten Stelle. Die Abschnittsnummer bleibt auch auf Papier nutzbar.
`sec-ref` (F-08) eignet sich für knappe lokale Übersichten. Wenn ein Schritt
eine Tabelle oder Formel voraussetzt, den Sprung dort anbieten. Wo zwei
ähnliche Fälle leicht verwechselt werden, den anderen Fall knapp abgrenzen
und direkt dorthin verlinken. Die Entscheidung für den aktuellen Fall und
die nötige Einsetzformel bleiben sichtbar.

Bei einem Register den direkten Weg zur verwendbaren Stelle wählen.
`idx` setzt eine eigene Fundstelle für einen Suchbegriff, `idx-see` führt
ein Synonym zum selben Ziel. Für die Unterscheidung mehrerer Lösungswege
helfen kurze parallele Angaben zu Voraussetzung und erstem Schritt.

## Grafiken lesen

Jede Linie und Farbe braucht eine erkennbare Bedeutung. Grössen direkt
beschriften oder eine nahe Legende setzen. In verwandten Bildern dieselbe
Zuordnung beibehalten und Linienarten unterscheiden. Beschriftungen dürfen
sich nicht überdecken. Die entscheidende Aussage gehört als gut lesbarer Text
zum Bild. Für die Bildunterschrift genügt dann eine knappe Zuordnung.

## Klammern: der Name steht am Teil

```typ
#formula[Zwei Formen desselben Terms][
  $ underbrace(x^2 + 2x + 1, "Ausgangsform")
    = overbrace((x + 1)^2, "faktorisiert") $
]
```

Die Klammer beansprucht ihren Platz selbst. Eine Beschriftung direkt am Term erspart das Suchen nach der gemeinten Stelle. Klammern beziehen sich jeweils auf den zusammenhängenden Ausdruck.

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
