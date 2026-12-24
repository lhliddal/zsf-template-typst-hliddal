// Nur für den Katalog. Die öffentliche Bibliothek bleibt unabhängig.
#import "@local/zsf:0.1.0": after, panel, palette

#let muster = [Mustertext zum Formvergleich. Die zweite Zeile zeigt, wie der
  Container umbricht und wie eng er seinen Inhalt fasst.]
#let kurz = [Mustertext zum Formvergleich.]

// Die sichtbare ID ist zugleich das PDF-Ziel und die Quelle fürs Inventar.
// Sie sitzt am Beispiel selbst, damit der Sprung auch dessen Anfang zeigt.
#let anker(id, ..namen) = [#metadata((beispiel: id, namen: namen.pos()))#label("kat:" + id)]
#let nr(id, ..namen) = [#anker(id, ..namen)#id]

#let sprung(id) = context {
  let ziel = label("kat:" + id)
  let kapitel = counter(heading).at(ziel).first()
  link(ziel, text(fill: palette.at(kapitel), weight: "bold", id))
}

#let zweck(body) = after(text(size: 0.88em, fill: luma(30%), body))

// Für Beispiele ohne eigenen Titel, etwa Marker im Fliesstext.
#let eintrag(id, name, body, namen: auto) = {
  let api = if namen == auto { (name,) } else { namen }
  panel([#nr(id, ..api) · #name], body, weight: "quiet")
}
