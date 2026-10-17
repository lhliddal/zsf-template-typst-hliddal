// =============================================================
// Living Showcase — jeder Baustein im Fluss einer echten ZSF
// =============================================================
//
// Dieses Dokument ist die Referenz-Implementierung: Was `rules/` behauptet,
// steht hier gesetzt daneben. `make check` baut es und prüft, dass jeder
// öffentliche Name darin vorkommt.
//
// Nicht zu verwechseln mit `catalog/`: Dort stehen dieselben Bausteine mit
// identischem Mustertext nebeneinander, zum Aussortieren. Hier stehen sie im
// Fluss, so wie eine Fach-ZSF sie benutzt.
//
// Ein Fach-Fork enthält es NICHT — `typst init @local/zsf` kopiert nur
// `template/`.

#import "@local/zsf:0.1.0": *

// Stichwortverzeichnis: "front" = vorne, "back" = hinten, "off" = aus.
#let index-position = sys.inputs.at("index-position", default: "front")
#assert(index-position in ("front", "back", "off"), message: "index-position: front, back oder off wählen")

#show: zsf.with(
  title: "ZSF Template",
  author: "Loris Hliddal",
  subject: "Referenz-Implementierung",
  release: sys.inputs.at("release", default: "DEV"),
  build: sys.inputs.at("build", default: ""),
  quantities: ("Kraft": 0, "Weg": 1, "Moment": 4),
)

#if index-position == "front" {
  front("Stichwortverzeichnis", short: "Reg", anchor: <ch:register>)
  make-index()
}

#include "01_bausteine.typ"
#include "02_regler.typ"
#include "03_tabellen.typ"
#include "04_formeln.typ"
#include "05_marker.typ"
#include "06_bilder.typ"
#include "07_stellschrauben.typ"
#include "08_palette.typ"
#include "09_style_guide.typ"

#if index-position == "back" {
  front("Stichwortverzeichnis", short: "Reg", anchor: <ch:register>)
  make-index()
}

#include "../template/chapters/99_closing.typ"
