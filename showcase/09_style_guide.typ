#import "@local/zsf:0.1.0": *

= Hliddal-Stilmittel <ch:stilmittel>

Die vollständige Auswahlhilfe steht in `docs/style-guide.md` jeder Fach-Vorlage.
Hier die typische Verbindung von Zuordnung, Benennung und Hervorhebung.

== Formelteile benennen

#formula[Der Name steht am Teil][
  $ underbrace(x^2 + 2x + 1, "Ausgangsform")
    = overbrace((x + 1)^2, "faktorisiert") $
  #note[Die Klammer zeigt direkt auf den gemeinten Formelteil.]
]

== Terme über Umformungen verfolgen

#formula[Wohin wandert welcher Koeffizient?][
  $ markA(a) x^2 + markB(b) x + markD(c) = 0 $
  #sep()
  $ markC(x_(1,2)) = frac(-markB(b) plus.minus
    sqrt(markB(b)^2 - 4 markA(a) markD(c)), 2 markA(a)) $
  #note[Die Farbe verbindet jede gegebene Grösse mit ihren Fundstellen im Ergebnis.]
]

== Zusammenspiel

#formula[Produktregel][
  $ underbrace(markA(u) dot markB(v), "Produkt")' $
  #sep()
  $ = markC(markA(u)' dot markB(v))
      + markC(markA(u) dot markB(v)') $
  #hl[Farbe trägt die Zuordnung, die Klammer den Namen.]
]

#facts[Weitere Stilmittel][
  - #item[Grössenfarben][`quantity` behält die Identität quer durch die ZSF.]
  - #item[Warnung][`danger` für eine kurze Falle, `warn` für deren Erklärung.]
  - #item[Arbeitsweg][`steps` und `case` verbinden Bedingung, Schritt und Ziel.]
  - #item[Scan-Anker][`kw`, `lbl`, `hl` und `concl` unterscheiden Begriff, Rolle, Kernaussage und Folgerung.]
  - #item[Vergleich][`tabular`, `split` und `fig-side` stellen Zusammengehöriges nebeneinander.]
]

#warn[Mit Zweck auswählen][
  Farbe nur bei eindeutiger Zuordnung. Hervorhebung sparsam.
  Stilmittel nach ihrem Nutzen einsetzen, ohne zusätzlichen Fachinhalt zu erfinden.
]
