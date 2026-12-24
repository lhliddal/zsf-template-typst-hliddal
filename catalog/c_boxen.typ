#import "@local/zsf:0.1.0": *
#import "tools.typ": anker, nr, muster, kurz, zweck, sprung

= Bausteine <kat:boxen>

== Die Box in drei Gewichten <kat:gewichte>

#panel[#nr("C-01", "panel") · panel][#muster]
#zweck[Definition, Satz oder Aussage mit eigenem Titel.]

#panel[#anker("C-02")#muster]
#zweck[C-02 · `panel` ohne Titel hat eine weisse Fläche.]

#panel(weight: "quiet")[#nr("C-03") · weight: quiet][#muster]
#zweck[Die Akzentkante kennzeichnet einen ergänzenden Gedanken.]

#panel(weight: "caption")[#nr("C-04") · weight: caption][#muster]
#zweck[Eine kurze Beschriftung bleibt am Inhalt, etwa bei Code oder Formeln.]

== Die Vorbelegungen <kat:presets>

#warn[#nr("C-05", "warn") · warn][#muster]
#zweck[Ohne eigenen Titel erscheint «Achtung». Für kurze Warnungen im Satz genügt #sprung("F-04").]

#formula[#nr("C-06", "formula") · formula][$ integral_a^b f'(x) dif x = f(b) - f(a) $]
#zweck[Zentrierte Formel. Erläuterungen ergänzen mit #sprung("C-14") und #sprung("G-10").]

#picture[#nr("C-07", "picture") · picture][
  #image("../showcase/graphics/beispiel.svg", height: 1.1cm)
]
#zweck[In diese Box passt eine selbst gezeichnete Skizze. Für Bilddateien siehe #sprung("G-01").]

#steps[#nr("C-08", "steps", "case") · steps][#case[Bedingung][Ausdruck][Resultat]]
#zweck[`case` verbindet drei Glieder. Die freie Folge zeigt #sprung("G-07").]

#code[#nr("C-09", "code") · code][```python
def f(x):
    return x**2
```]
#zweck[Die Sprache am Codeblock bestimmt die Syntaxfarben.]

#facts[#nr("C-10", "facts", "item") · facts][
  - #item[Marke][Erster Eintrag zum Formvergleich.]
  - Zweiter Eintrag zum Formvergleich.
]
#zweck[`item` hebt die Marke hervor. Mit `+` nummeriert Typst die Schritte.]

#tabular(title: [#nr("C-11", "tabular") · tabular], cols: (1, 1.4),
  [Spalte], [Spalte],
  [Muster], [zum Formvergleich],
)
#zweck[`title` setzt die Tabelle in eine eigene Box. Varianten ab #sprung("E-01").]

== Fügen und Trennen <kat:fuegen>

#panel[#nr("C-12", "split") · split][#split[#kurz][#kurz]]
#zweck[Zwei Blöcke stehen nebeneinander. `ratio` bestimmt den Anteil links.]

#panel[#nr("C-13", "sep") · sep][
  #kurz
  #sep(label: [Fall B])
  #kurz
]
#zweck[`sep()` trennt Teile einer Box. `label` benennt den folgenden Teil.]

#panel[#nr("C-14", "note") · note][
  #kurz
  #note[Für $1/(1+x)$ gilt hier $x > -1$.]
]
#zweck[Anmerkung unter der Formel. Hohe Brüche erhalten automatisch Platz.]

#before[#nr("C-15", "before", "after") · before bindet diesen Satz an die folgende Box.]
#panel[#kurz]
#after[after setzt diesen Satz dicht unter die vorige Box.]
#zweck[Bei `before` ziehen Satz und Box gemeinsam in die nächste Spalte.]
