#import "@local/zsf:0.1.0": *
#import "tools.typ": nr, muster, zweck, sprung

#front("Lesehilfe", short: "Kat", anchor: <kat:start>)

#tabular(
  title: [Was möchtest du zeigen?],
  cols: (1.5, 1, 0.45), colsep: "tight",
  [Ziel], [Auswahl], [ID],
  [Begriff erklären], [`panel`], sprung("C-01"),
  [Nebenpunkt anfügen], [`quiet`], sprung("C-03"),
  [Kurze Falle markieren], [`danger`], sprung("F-04"),
  [Eine Falle erklären], [`warn`], sprung("C-05"),
  [Formel hervorheben], [`formula`], sprung("C-06"),
  [Notiz neben Formel], [`formula-line`], sprung("G-10"),
  [Terme verfolgen], [`markA`–`markG`], sprung("G-05"),
  [Schritte nummerieren], [`facts` mit `+`], sprung("C-10"),
  [Rechenweg zeigen], [`steps`], sprung("C-08"),
  [Fälle vergleichen], [`tabular`], sprung("E-01"),
  [Text und Tabelle], [`tablebox`], sprung("E-10"),
  [Zwei Blöcke vergleichen], [`split`], sprung("C-12"),
  [In einer Box gliedern], [`sep`], sprung("C-13"),
  [Ein Bild erklären], [`fig-side`], sprung("G-02"),
  [Code zeigen], [`code`], sprung("C-09"),
  [Zum Verfahren springen], [`xref`], sprung("F-07"),
  [Suchwort ergänzen], [`idx`], sprung("F-11"),
)
#zweck[Die farbigen IDs springen zum Beispiel. Auf Papier zeigt die Farbe das Zielkapitel.]

#panel[#nr("A-00") · Aufbau eines Eintrags][#muster]
#zweck[#nr("A-01") · Im Titel stehen ID und Name. Die Zeile darunter erklärt, wann der Baustein hilft.]

#tabular(
  title: [#nr("A-02") · Nach Baustein suchen], cols: (0.4, 0.55, 2.3),
  [ID], [Kap.], [Inhalt],
  [B], sec-ref(<kat:struktur>), [Gliederung und Umbruch],
  [C], sec-ref(<kat:boxen>), [Boxen und Kombinationen],
  [D], sec-ref(<kat:regler>), [Farbe, Abstände und Schrift],
  [E], sec-ref(<kat:tabellen>), [Tabellen und Zellverbünde],
  [F], sec-ref(<kat:marker>), [Markierungen und Verweise],
  [G], sec-ref(<kat:formeln>), [Bilder und Formeln],
  [H], sec-ref(<kat:inventar>), [Namen, Module, Vorbelegungen],
)

#panel(weight: "quiet")[#nr("A-03") · Alle öffentlichen Namen][
  Im Inventar #xref(<kat:namen>) führt die ID zum Beispiel. Dokumentweite Einstellungen findest du unter #xref(<kat:schrauben>).
]

#panel(weight: "quiet", tone: "neutral")[#nr("A-04") · Vergleich und Prüfung][
  Benenne Varianten über die ID. Für die Prüfung mit `make coverage` zählen die Beispiele in `showcase/` und `template/`.
]
