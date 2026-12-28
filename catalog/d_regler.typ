#import "@local/zsf:0.1.0": *
#import "tools.typ": nr, kurz, zweck, sprung

#newcol()
= Regler <kat:regler>

== tone <kat:tone>

#panel[#nr("D-01") · tone: auto][#kurz]
#zweck[Die Box übernimmt die Kapitelfarbe.]

#panel(tone: "neutral")[#nr("D-02") · tone: neutral][#kurz]
#zweck[Für Hinweise, die über das Kapitel hinaus gelten.]

#panel(tone: "warn")[#nr("D-03") · tone: warn][#kurz]
#zweck[Die Warnfarbe steht auch anderen Bausteinen zur Verfügung.]

#panel(tone: palette.at(14))[#nr("D-04") · tone: \<Farbe\>][#kurz]
#zweck[Aus einer Akzentfarbe entstehen alle Farbabstufungen.]

#panel(tone: "key")[#nr("D-24") · tone: key][#kurz]
#zweck[Schlüsselbox: Der ganze Inhalt zählt. Gold ist in jedem Kapitel gleich. Für eine einzelne Formel siehe #sprung("F-13").]

== surface, frame <kat:flaechen>

#panel(surface: "plain")[#nr("D-05") · surface: plain][#kurz]
#zweck[Weisser Grund für Abbildungen und Tabellen.]

#panel(surface: "quiet")[#nr("D-06") · surface: quiet][#kurz]
#zweck[Dezenter Hintergrund bei beliebigem Titelgewicht.]

#panel(surface: "emphasis")[#nr("D-07") · surface: emphasis][#kurz]
#zweck[Betonter Hintergrund wie bei Formeln.]

#panel(frame: "soft")[#nr("D-08") · frame: soft][#kurz]
#zweck[Die leichte Kontur ist die Vorbelegung.]

#panel(frame: "strong")[#nr("D-09") · frame: strong][#kurz]
#zweck[Eine deutlichere Kontur fasst eine Herleitung zusammen.]

#panel(frame: "hard")[#nr("D-10") · frame: hard][#kurz]
#zweck[Die harte Kante schliesst ein Tabellengitter ab.]

#panel(frame: "none")[#nr("D-11") · frame: none][#kurz]
#zweck[Ohne Umrandung.]

#newcol()
== Innenabstand <kat:pad>

#panel(pad: "normal")[#nr("D-12") · pad: normal][#kurz]
#zweck[Üblicher Innenabstand bei Text.]

#panel(pad: "tight")[#nr("D-13") · pad: tight][#kurz]
#zweck[Engerer Innenabstand auf allen Seiten.]

#panel(pad: "bar")[#nr("D-14") · pad: bar][#kurz]
#zweck[Seitlicher Abstand für die Akzentkante.]

#panel(pad: "none", frame: "hard")[#nr("D-15") · pad: none][
  #tabular(cols: (1, 1), [Grösse], [Einheit], [Kraft], [N])
]
#zweck[Randbündige Tabelle. Für Text in der Box siehe #sprung("E-10").]

== align, font, tag, breakable <kat:rest>

#panel(align: center)[#nr("D-16") · align: center][#kurz]
#zweck[Zentrierter Inhalt.]

#panel(align: right)[#nr("D-20") · align: right][#kurz]
#zweck[Rechtsbündiger Inhalt. Spalten lassen sich einzeln ausrichten #sprung("E-11").]

#panel(font: "dense")[#nr("D-17") · font: dense][#kurz]
#zweck[Eine Stufe kleiner für knappe Tabelleneinträge.]

#panel(tag: [Meta])[#nr("D-18") · tag][#kurz]
#zweck[Kurze Zusatzangabe rechts im Titel.]

#panel(breakable: true)[#nr("D-19") · breakable: true][#kurz]
#zweck[Eine lange Box darf über die Spaltengrenze fliessen.]

== Abstände und Dichte <kat:gap>

#panel[#nr("D-21", "gap") · vor dem Abstand][#kurz]
#gap("section")
#panel[`gap("section")`][#kurz]
#zweck[Themenwechsel zwischen Blöcken. Innerhalb der Box genügt #sprung("C-13").]

#density-scope(0.85, breakable: true)[
  #panel[#nr("D-22", "density-scope") · density-scope(0.85)][#kurz]
  #panel[Zweiter Block im selben Bereich][#kurz]
]
#zweck[Abstände eines ganzen Bereichs skalieren. Für einen langen Anhang lässt `breakable: true` die Boxen durchlaufen.]

#panel(weight: "quiet")[#nr("D-23") · formula-style][
  `formula-style: (weight: "quiet",)` in `zsf(...)` gibt `formula` dezente Titel. Auch `align` und `pad` sind wählbar.
]
#zweck[Einzelne Aufrufe haben Vorrang. Vorbelegungen #sprung("H-04").]
