#import "@local/zsf:0.1.0": *
#import "tools.typ": anker, nr, kurz, zweck, eintrag, sprung

#newcol()
= Bilder und Formeln <kat:formeln>

== Abbildungen <kat:bilder>

#fig([#anker("G-01", "fig", "caption")#image("../showcase/graphics/beispiel.svg")], cap: [G-01 · fig mit Bildunterschrift])
#zweck[`cap` setzt eine kurze Bildunterschrift. In einer Zeichnung übernimmt `caption` diese Aufgabe.]

#fig-side(image("../showcase/graphics/beispiel.svg"))[#nr("G-02", "fig-side") · fig-side \
  #kurz]
#zweck[Das Bild steht links, die Erklärung rechts. `ratio` teilt die Breite auf.]

#tabular(title: [#nr("G-03") · image in der Zelle], cols: (0.7, 1.3),
  [Bauform], [Bezeichnung],
  image("../showcase/graphics/beispiel.svg"), [Mustertext ohne Höhenangabe],
  image("../showcase/graphics/beispiel-b.svg"), [Zweite Zeile, gleich hoch],
)
#zweck[Die Tabelle gibt die Bildhöhe vor.]

#panel[#nr("G-11") · fig in einer Box][
  #fig(image("../showcase/graphics/beispiel.svg"), height: 3em)
  #kurz
]
#zweck[Die umgebende Box liefert Rahmen und Innenabstand.]

== Formelsatz <kat:mathe>

#eintrag("G-04", "Operatoren", namen: (
  "sgn", "rang", "Spur", "Ker", "Bild", "eig", "Adj", "grad", "divg",
  "rot", "diag", "spann", "proj", "Arsinh", "Arcosh", "Artanh", "vc",
))[
  $sgn(x), rang(A), Spur(M), Ker(f), Bild(f), eig(A), Adj(A)$ \
  $grad f, divg vc(F), rot vc(F), diag(a, b), spann(v), proj(u)$ \
  $Arsinh(x), Arcosh(x), Artanh(x), vc(v)$
]
#zweck[Häufige Operatoren aus Analysis und linearer Algebra. `vc` setzt einen Vektor fett.]

#eintrag("G-05", "markA – markG", namen: ("markA", "markB", "markC", "markD", "markE", "markF", "markG"))[
  $ markA(u) dot markB(v) + markD(z) = markC(w) $
  $ markE(a) + markF(b) + markG(c) $
]
#zweck[Innerhalb einer Herleitung verfolgen A, B und D die Terme. C hebt das Ergebnis hervor.]

#eintrag("G-06", "quantity")[
  $ #quantity("Kraft", $F$) = m dot a, quad W = #quantity("Kraft", $F$) dot #quantity("Weg", $s$) $
]
#zweck[Eine Grösse behält ihre Farbe im ganzen Dokument.]

#steps[#nr("G-07", "given", "step", "target") · given · step · target][
  #given[Voraussetzung] #sym.arrow.r #step[Schritt] #sym.arrow.r #target[Ziel]
]
#zweck[Eine freie Folge kann mehrere Schritte enthalten. Für genau drei Glieder genügt `case` #sprung("C-08").]

#formula[#nr("G-10", "formula-line") · formula-line][
  #formula-line($E = m c^2$, [Ruheenergie])
  #sep()
  #formula-line($nabla times bold(E) = - (dif bold(B)) / (dif t)$, [Induktion])
]
#zweck[Die Notiz steht rechts und rückt bei Platzmangel unter die Formel.]

== Farben für Zeichnungen <kat:farben>

#eintrag("G-08", "palette · tone-of", namen: ("palette", "tone-of"))[
  #grid(columns: 6, gutter: 2pt, ..palette.slice(0, 6).map(a => {
    let t = tone-of(a)
    stack(
      block(width: 100%, height: 6pt, fill: t.accent),
      block(width: 100%, height: 5pt, fill: t.bar),
      block(width: 100%, height: 5pt, fill: t.title-back),
      block(width: 100%, height: 5pt, fill: t.zebra),
    )
  }))
]
#zweck[Die ersten sechs Kapitelfarben mit Abschnittsbalken, Boxentitel und Tabellenstreifen.]

#eintrag("G-09", "tone")[
  #context {
    let t = tone()
    grid(columns: 3, gutter: 3pt,
      circle(radius: 7pt, stroke: 1pt + t.accent),
      circle(radius: 7pt, stroke: 1pt + t.frame-hard),
      circle(radius: 7pt, fill: t.zebra, stroke: 1pt + t.frame-soft))
  }
]
#zweck[`tone()` liefert die Farben der umgebenden Box oder des Kapitels. In einer Warnbox färbt sich die Skizze rot.]
