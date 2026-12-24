// Bausteine nach Zweck auswählen, Varianten vergleichen und über die ID finden.
// Mit `make catalog` bauen. Die Referenz in showcase/ zeigt den Einsatz im Fluss.

#import "@local/zsf:0.1.0": *

#show: zsf.with(
  title: "Baustein-Katalog",
  author: "Loris Hliddal",
  subject: "Arbeitsinstrument",
  release: sys.inputs.at("release", default: "DEV"),
  build: sys.inputs.at("build", default: ""),
  quantities: ("Kraft": 0, "Weg": 1),
)

#include "a_lesehilfe.typ"
#include "b_struktur.typ"
#include "c_boxen.typ"
#include "d_regler.typ"
#include "e_tabellen.typ"
#include "f_marker.typ"
#include "g_bilder_formeln.typ"
#include "h_inventar.typ"
