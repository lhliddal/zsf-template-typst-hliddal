#import "@local/zsf:0.1.0": *
#import "tools.typ": anker, nr, zweck

#newcol()
= Tabellen <kat:tabellen>

// Nur die Regler wechseln. Derselbe Zellensatz zeigt ihre Wirkung im Vergleich.
#let vergleich(id, name, ..regler) = tabular(
  title: [#nr(id) · #name], cols: (1, 1.2), ..regler,
  ..if regler.named().at("header", default: true) { ([Kopf], [Kopf]) } else { () },
  [Muster], [zum Vergleich],
  [Muster], [zum Vergleich],
)

#vergleich("E-01", "Vorbelegung")
#zweck[Kopfzeile, Wechselstreifen und Gitter in beide Richtungen.]

#vergleich("E-02", "header: false", header: false)
#zweck[Die Daten beginnen in der ersten Zeile.]

#vergleich("E-03", "zebra: false", zebra: false)
#zweck[Einheitlicher Hintergrund für kurze Listen.]

#vergleich("E-04", "grid: horizontal", grid: "horizontal")
#zweck[Nur waagrechte Linien zwischen den Daten.]

#vergleich("E-05", "grid: none", grid: "none")
#zweck[Die wechselnden Flächen trennen die Zeilen.]

#tabular(title: [#nr("E-06") · rows: roomy], cols: (1, 1.2), rows: "roomy",
  [Kopf], [Kopf],
  [Muster], [$(u/v)' = (u'v - u v')/v^2$],
)
#zweck[Zusätzliche Luft um Brüche und Wurzeln.]

#vergleich("E-07", "rows: tight, font: dense", rows: "tight", font: "dense", colsep: "tight")
#zweck[`colsep: "tight"` verringert auch den seitlichen Abstand.]

#tabular(title: [#nr("E-08") · table.cell], cols: (1, 1, 1),
  [Kopf], table.cell(colspan: 2, align: center)[Verbund],
  [Muster], [zum], [Vergleich],
)
#zweck[`colspan: 2` verbindet zwei Zellen.]

#tabular(cols: (1, 1.2), breakable: false,
  [#anker("E-09")Kopf], [Kopf],
  [Muster], [zum Vergleich],
)
#zweck[E-09 · Ohne `title` hält `breakable: false` die Zeilen zusammen.]

#tablebox[#nr("E-10", "tablebox", "inset") · tablebox + inset][
  #inset[Text mit Innenabstand über der Tabelle.]
  #tabular(cols: (1, 1.2),
    [Kopf], [Kopf],
    [Muster], [zum Vergleich],
  )
]
#zweck[`inset` rückt nur den Text ein. Die Tabelle bleibt randbündig.]

#vergleich("E-11", "align: (left, right)", align: (left, right), weight: "caption", frame: "soft")
#zweck[Rechtsbündige Werte. Mit `title` greifen auch `weight` und `frame`.]
