#import "@local/zsf:0.1.0": *
#import "tools.typ": eintrag, zweck, sprung

#newcol()
= Struktur <kat:struktur>

== Die Ebenen <kat:ebenen>

=== Dritte Ebene

#eintrag("B-01", [`=` · `==` · `===`], namen: ())[
  Vom Kapitel zum Unterabschnitt wird der Balken stufenweise heller.
]
#zweck[Typst nummeriert die Überschriften und legt PDF-Lesezeichen an.]

#eintrag("B-02", [`front(titel, short:, anchor:)`], namen: ("front",))[
  Die Lesehilfe und das Register sind unnummeriert. `short` gibt ihnen ein Kürzel für Verweise. `anchor` setzt das Ziel direkt an die Überschrift.
]
#zweck[Einleitende Teile und Anhänge erhalten die erste Palettenfarbe.]

#eintrag("B-03", [`newcol()`], namen: ("newcol",))[
  Ein Kapitel bewusst auf einer neuen Spalte beginnen.
]
#zweck[Für einen Themenwechsel in derselben Spalte genügt #sprung("D-21").]

#eintrag("B-04", [Dokumentkopf], namen: ("zsf",))[
  `title` und `author` in `zsf(...)` bilden den Dokumentkopf. Er steht zu Beginn der ersten Spalte #xref(<kat:start>).
]
#zweck[Ein optionales Register steht nach dem Kopf oder vor dem Schlusswort.]
