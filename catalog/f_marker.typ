#import "@local/zsf:0.1.0": *
#import "tools.typ": nr, zweck, eintrag, sprung

#newcol()
= Marker und Verweise <kat:marker>

#eintrag("F-01", "kw")[
  Mustertext mit einem #kw[Fachbegriff] zum Formvergleich.
]
#zweck[Fachbegriff hervorheben und ins Register aufnehmen.]

#eintrag("F-02", "kw(index: false)", namen: ())[
  Mustertext mit einem #kw(index: false)[Fachbegriff] zum Formvergleich.
]
#zweck[Begriff erneut hervorheben, wenn das Register schon zur richtigen Stelle führt.]

#eintrag("F-03", "lbl")[
  Mustertext mit einer #lbl[Beschriftung] zum Formvergleich.
]
#zweck[Eine Rolle wie «Eingabe» ohne Registereintrag beschriften.]

#eintrag("F-04", "danger")[
  Mustertext mit #danger[Achtung] zum Formvergleich.
]
#zweck[Kurze Falle im Satz. Eine längere Erklärung hat Platz in #sprung("C-05").]

#eintrag("F-05", "concl")[
  #concl[Mustertext zum Formvergleich.]
]
#zweck[Eine Folgerung einleiten.]

#eintrag("F-06", "hl")[
  Mustertext mit #hl[der einen Aussage] zum Formvergleich.
]
#zweck[Die entscheidende Aussage einer Box hervorheben.]

#eintrag("F-07", "xref")[
  Mustertext mit einem Verweis #xref(<kat:boxen>) zum Formvergleich.
]
#zweck[Der Pfeil bleibt bei der Nummer. Die Farbe gehört zum Zielkapitel.]

#eintrag("F-08", "sec-ref")[
  Mustertext mit der Zielnummer #sec-ref(<kat:boxen>) zum Formvergleich.
]
#zweck[Kompakte Nummer für lokale Übersichten.]

#eintrag("F-09", "script-ref")[
  Mustertext mit einem Skriptverweis #script-ref(42) zum Formvergleich.
]
#zweck[Die Seite im Vorlesungsskript nennen.]

#eintrag("F-10", "diagram-label")[
  Mustertext mit #diagram-label[Achsenbeschriftung] zum Formvergleich.
]
#zweck[Beschriftung auf die Zeichnung abstimmen.]

#eintrag("F-11", "idx · idx-see", namen: ("idx", "idx-see"))[
  Mustertext mit zwei unsichtbaren Registereinträgen.
  #idx("Katalogeintrag")
  #idx-see("Kat", "Katalogeintrag")
]
#zweck[`idx` erfasst ein Suchwort. `idx-see` verbindet einen zweiten Namen mit derselben Fundstelle. Beide Sprünge stehen im Register #sprung("H-06").]

#panel(tone: "neutral", weight: "quiet")[#nr("F-12") · Kontrast][
  #kw(index: false)[Fachbegriff] und #xref(<kat:boxen>) bleiben lesbar.
]
#zweck[Auf einem farbigen Titel übernehmen Markierungen dessen Schriftfarbe.]

#eintrag("F-13", "target")[
  Mustertext zum Formvergleich.
  #target[$ y = m x + q $]
]
#zweck[Zentrale Formel: Grundformel oder Zeile zum Einsetzen. Das Feld umschliesst eine abgesetzte Formel; im Fliesstext wirkt die Marke nur im Leuchtstift-Modus.]

#eintrag("F-14", "cue")[
  Mustertext mit #cue[einem Merkmal] zum Formvergleich.
]
#zweck[Erkennungsmerkmal in Plot oder Formel. Farbe nur im Leuchtstift-Modus.]
