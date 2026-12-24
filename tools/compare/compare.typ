// Aufmachung des Vorher/Nachher-Dokuments. Aufruf nur über compare.py.
#let data = json(sys.inputs.data)
#set document(title: "Vorher und Nachher")
#set text(font: "Carlito", size: 11.5pt, lang: "de", region: "CH")
#show math.equation: set text(font: "New Computer Modern Sans Math")
#set par(leading: 0.58em)
#set page(width: 297mm, height: auto, margin: (x: 12mm, top: 11mm, bottom: 11mm))

#let blue = rgb("#1f4e8c")
#let green = rgb("#0a6259")
#let rust = rgb("#a34a12")
#let slate = rgb("#526077")
#let markup(source) = eval(source, mode: "markup")

#let note(label, title, color, body) = block(width: 100%, inset: (left: 8pt, y: 2pt), stroke: (left: 2.5pt + color))[
  #text(weight: "bold", fill: color)[#label #title]\
  #markup(body)
]

// Ausschnitt als Vektorgrafik; die orangen Balken stehen ausserhalb des Satzes.
#let crop(file, part, width) = {
  let k = width / (part.w * 1pt)
  let bar = 7pt
  block(width: width + bar, height: part.h * k * 1pt, below: 9pt, {
    place(dx: bar, box(width: width, height: 100%, clip: true, place(
      dx: -part.x * k * 1pt, dy: -part.y * k * 1pt,
      image(file, page: part.page, width: part.pw * k * 1pt, height: part.ph * k * 1pt))))
    for (from, to) in part.bars {
      place(dy: from * k * 1pt, rect(width: 2.6pt, height: (to - from) * k * 1pt, fill: rgb("#d9730d")))
    }
  })
}

// Seitenbreite ohne Ränder, abzüglich Rahmen, Steg und Innenabstand der Karten.
#let crop-width = (297mm - 24mm - 3 * 8pt) / 2 - 2 * 9pt - 7pt
#let card(title, color, side, parts, missing) = {
  text(size: 13pt, weight: "bold", fill: color, title)
  if parts.len() == 0 { block(text(fill: slate, missing)) }
  for part in parts {
    block(above: 7pt, below: 6pt, text(size: 10.5pt, fill: slate)[Seite #part.page · Spalte #part.column])
    crop(data.files.at(side), part, crop-width)
  }
}

#for (i, pair) in data.pairs.enumerate() {
  let n = str(i + 1)
  if i > 0 { pagebreak() }
  grid(columns: (auto, 1fr, auto), gutter: 4mm, align: horizon,
    box(fill: blue, radius: 4pt, inset: (x: 10pt, y: 7pt), text(size: 19pt, weight: "bold", fill: white, n)),
    text(size: 17pt, weight: "bold", pair.title),
    text(size: 10.5pt, weight: "bold", fill: green, pair.tag))
  v(3pt)
  grid(columns: (1fr, 1fr, 1fr), gutter: 6mm,
    note(n + "a", "Situation", rust, pair.situation),
    note(n + "b", "Verbesserung und Grund", green, pair.improvement),
    note(n + "c", "Kommentar", blue, pair.comment))
  v(5pt)
  block(width: 100%, fill: rgb("#edf1f6"), inset: 8pt, grid(columns: (1fr, 1fr), gutter: 8pt, inset: 9pt, fill: white,
    card("Vorher", slate, "before", pair.before, [Neu, bisher nicht vorhanden]),
    card("Nachher", green, "after", pair.after, [Entfällt])))
}
