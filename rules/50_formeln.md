---
name: 50_formeln
scope: chapters
purpose: Mathematischer Satz
---

## Native Typst-Syntax

`RR CC NN ZZ QQ` · `dif x` · `abs(x)` `norm(v)` · `underbrace` `overbrace` ·
`vec` `mat` · `lim_(x->0)` `sum_(k=1)^n` `integral_a^b` · `cases`

## Ergänzt

`sgn` `rang` `Spur` `Ker` `Bild` `eig` `diag` `spann` `proj` `Adj` ·
`grad` `divg` `rot` · `Arsinh` `Arcosh` `Artanh` · `vc(v)` (fetter Vektor).

## Formelblöcke

Für Formelblöcke `formula[…]` und für betitelte Formeln `formula[Name][…]`
verwenden. Die [Fachvorgabe](15_stellschrauben.md) in `formula-style` gilt
für alle Formeln dieses Bausteins. `formula(weight: "caption")[Name][…]`
setzt lokal eine leichte Beschriftung oberhalb der Formel. Mehrere Blöcke
in einer Box trennt `sep()`. Anmerkungen kommen als `note[…]` darunter.

Lange Gleichungen in schmalen Spalten über mehrere Zeilen aufteilen, höchstens
eine Gleichung pro Zeile. Grössere Matrizen untereinander
setzen. `check-overflow` bleibt standardmässig aktiv.

## Inline-Formeln und Sinneinheiten

Inline-Formeln bleiben zusammen. Reicht der Platz selbst auf einer
ganzen Zeile nicht aus, die Formel absetzen und sinnvoll gliedern.
Zusammenhängende Aussagen aus Formel und Bedingung, etwa `$x(t) -> 0$ für $t -> oo$`,
bei Bedarf mit `~` koppeln, sofern sie gemeinsam auf eine Zeile passen.

## Farbe in Formeln

Die [Stilhilfe](../template/docs/style-guide.md) unterscheidet Farbverfolgung
innerhalb einer Herleitung (`markA`, `markB`, `markC`, `markD`, bei Bedarf `markE`, `markF`, `markG`) von dauerhaft
vergebenen Grössenfarben. Für die zweite Variante dokumentweit in `zsf(...)`
`quantities: ("Kraft": 0, "Weg": 1)` setzen, anschliessend im Kapitel
`$#quantity("Kraft", $F$) = m dot a$` verwenden. Die acht Plätze 0–7
jeweils genau einer Grösse zuordnen. Ist die Grössenrolle kontextabhängig,
die Zuordnung lokal über die Herleitung darstellen.
