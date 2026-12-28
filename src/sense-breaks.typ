// =============================================================
// sense-breaks.typ — Umbrüche an Sinngrenzen, ohne zusätzliche Zeile
// =============================================================
//
// Beginnt ein Satz (oder ein Wert nach Doppelpunkt) mitten in der Zeile,
// wird davor umgebrochen, sofern der Text dadurch nicht höher wird.
// Ein Verweispfeil bleibt beim Wort davor. Wörter werden nur getrennt, wenn
// das eine Zeile spart. Von Hand gesetzte Umbrüche bleiben.
//
// Gemessen wird immer IM Stil des Textes: Der Zeilenabstand hängt an der
// Schriftgrösse. Mit dem Abstand der Umgebung gerechnet, wirkte eine kleinere
// Notiz höher als sie ist, und jeder Umbruch wurde verworfen.

#import "config.typ": conf

#let _sequence = ([a] + [ ] + [b]).func()
#let _space = [ ].func()
#let _context = (context none).func()
#let _layout = layout(_ => none).func()

// Gewicht einer Grenze und Abzug für eine sehr kurze Einzelzeile.
#let _weight = (sentence: 10, colon: 6, comma: 3)
#let _short-line = (share: 0.3, penalty: 8)
// Ein Punkt beendet hier keinen Satz: »z.B.«, »S.«, »2. Ordnung«, »bzw.«.
#let _abbreviation = regex(
  "(^|[^\p{L}])((\p{L}\.)+|\d+\.|(bzw|vgl|ca|etc|usw|ggf|evtl|inkl|exkl|bzgl|sog|insb|allg|max|min|Nr|Abb|Tab|Gl|Kap|Def|Bsp|Aufg|Prof|Dr|vs|approx|Fig|Eq|No|cf|resp)\.)[)»”\"]?$",
)

/// Art der Sinngrenze nach einem Wort: `"sentence"`, `"colon"`, `"comma"` oder `none`.
#let boundary(word) = {
  if word.contains(_abbreviation) { none }
  else if word.contains(regex("[.?!][)»”\"]?$")) { "sentence" }
  else if word.contains(regex("[:;]$")) { "colon" }
  else if word.ends-with(",") { "comma" }
}

#let _flat(body) = if body.func() == _sequence { body.children.map(_flat).flatten() } else { (body,) }

// Nur reiner Zeileninhalt wird angefasst; von Hand gesetzte Umbrüche bleiben.
#let _block-level = (
  parbreak, block, grid, table, list, enum, terms,
  list.item, enum.item, terms.item, image, figure, align, v, place, colbreak, _layout,
)
#let _inline(kids) = kids.all(k => {
  k.func() not in _block-level and not (k.func() == math.equation and k.block)
})

// In einem Absatz ist der Inhalt bereits umgesetzt: Dazwischen stehen
// unsichtbare Marken, und ein Verweis ist eine gestylte Box um `context`.
#let _is-tag(c) = repr(c.func()) == "tag"
#let _is-ref(c) = {
  // Eine Marke (hl, target, danger, cue) ist Text, kein Verweis.
  if c.at("label", default: none) == <zsf-mark> { return false }
  if c.func() == _context { return true }
  let inner = if c.has("child") { c.child } else { c }
  let core = _flat(inner).filter(k => not _is-tag(k))
  core.len() == 1 and core.first().func() == box and core.first().has("body") and {
    let body = core.first().body
    type(body) == content and body.func() == _context
  }
}

#let _last-word(c) = {
  if c.func() == text { c.text.split(" ").last() }
  else if c.func() == math.equation { "x" }
  else if c.func() == _sequence { if c.children.len() > 0 { _last-word(c.children.last()) } else { "x" } }
  else if c.has("child") { _last-word(c.child) }
  else if c.has("body") and type(c.body) == content { _last-word(c.body) }
  else { "x" }
}

// Zerlegt an möglichen Grenzen: Stücke, Art jeder Grenze, Pfeil angeklebt?
#let _split(body) = {
  let kids = _flat(body)
  if not _inline(kids) { return none }
  let (pieces, kinds, current, last, glued) = ((), (), (), "", false)
  for (n, kid) in kids.enumerate() {
    if _is-tag(kid) {
      current.push(kid)
      continue
    }
    let next = kids.slice(n + 1).find(k => not _is-tag(k))
    let before-ref = next != none and _is-ref(next)
    let words = if kid.func() == text { kid.text.split(" ") } else if kid.func() == _space { ("", "") } else { none }
    if words == none {
      current.push(kid)
      last = _last-word(kid)
      continue
    }
    for (i, word) in words.enumerate() {
      if i > 0 {
        let kind = boundary(last)
        if before-ref and i == words.len() - 1 and word == "" and current.len() > 0 {
          // Das Wort vor dem Pfeil nicht trennen, auch wenn es aus mehreren
          // Stücken besteht: In »*Ziel*:« gehört der Doppelpunkt zum Wort.
          if current.last().func() == text {
            let word-parts = ()
            while current.len() > 0 and current.last().func() != _space { word-parts.push(current.pop()) }
            current.push(box(word-parts.rev().join()))
          }
          current.push([~])
          glued = true
        } else if kind != none and current.len() > 0 {
          pieces.push(current.join())
          kinds.push(kind)
          current = ()
        } else { current.push([ ]) }
      }
      if word != "" {
        current.push(text(word))
        last = word
      }
    }
  }
  if current.len() > 0 { pieces.push(current.join()) }
  // Leerraum am Ende hinterlässt eine Grenze ohne Folgestück.
  (pieces: pieces, kinds: kinds.slice(0, calc.max(0, pieces.len() - 1)), glued: glued)
}

// Beste Aufteilung bei unveränderter Höhe. `wrap` setzt den Inhalt so, wie er
// am Ende steht (als Absatz oder roh in Zelle und Listenpunkt).
// Ergibt `none`, wenn nicht einmal der unveränderte Inhalt in `limit` passt.
#let _fit(body, parts, width, wrap, limit) = {
  let (pieces, kinds, glued) = parts
  let height(c) = measure(block(width: width, wrap(c))).height
  let join(i, j) = pieces.slice(i, j).join([ ])
  let n = pieces.len()
  let plain = if glued and height(join(0, n)) <= limit { join(0, n) } else if height(body) <= limit { body }
  if n < 2 { return plain }

  let gap = par.leading.to-absolute()
  // routes.at(j): nicht dominierte (Höhe, Punkte, Schnitte) für die ersten j Stücke
  let routes = (((0pt, 0, ()),),)
  for j in range(1, n + 1) {
    let found = ()
    for i in range(j) {
      let line = join(i, j)
      let h = height(line)
      if h > limit { continue }
      let short = j < n and measure(line, width: width).width < _short-line.share * width
      let score = (if i > 0 { _weight.at(kinds.at(i - 1)) } else { 0 }) - (if short { _short-line.penalty } else { 0 })
      for (used, points, cuts) in routes.at(i) {
        let total = used + h + if i > 0 { gap } else { 0pt }
        if total <= limit { found.push((total, points + score, if i > 0 { cuts + (i,) } else { cuts })) }
      }
    }
    let kept = ()
    for route in found.sorted(key: r => (r.at(0).pt(), -r.at(1))) {
      if kept.len() == 0 or route.at(1) > kept.last().at(1) { kept.push(route) }
    }
    if kept.len() == 0 { return plain }
    routes.push(kept)
  }
  // Formeln können Zeilen unterschiedlich hoch machen: am Ganzen nachmessen.
  for (_, points, cuts) in routes.at(n).rev() {
    if cuts.len() == 0 or points <= 0 { continue }
    let result = ((0,) + cuts + (n,)).windows(2).map(((a, b)) => join(a, b)).join(linebreak())
    if height(result) <= limit { return result }
  }
  plain
}

// Zuerst ohne Worttrennung; mit Trennung nur, wenn es sonst höher würde.
#let _choose(body, parts, width, wrap) = {
  // Ohne feste Breite (beim Ausmessen) gibt es nichts umzubrechen.
  if width.pt() == float.inf { return wrap(body) }
  let limit = measure(block(width: width, wrap(body))).height + conf().overflow-tolerance
  let whole-words(c) = {
    set text(hyphenate: false)
    wrap(c)
  }
  for set-as in (whole-words, wrap) {
    let result = _fit(body, parts, width, set-as, limit)
    // Ein Wort, das allein zu breit ist, darf nicht über den Rand laufen.
    if result != none and (set-as == wrap or measure(block(width: width, set-as(result))).width <= width + conf().overflow-tolerance) {
      return set-as(result)
    }
  }
  wrap(body)
}

// Lohnt sich bei möglicher Grenze, Verweis oder Text, der getrennt werden könnte.
#let _has-words(c) = {
  if c.func() == text { c.text.contains(regex("\p{L}{4}")) }
  else if c.func() == _sequence { c.children.any(_has-words) }
  else if c.func() == math.equation { false }
  else if c.has("child") { _has-words(c.child) }
  else if c.has("body") and type(c.body) == content { _has-words(c.body) }
  else { false }
}
#let _worth-it(parts) = parts != none and (parts.pieces.len() > 1 or parts.glued or parts.pieces.any(_has-words))

#let _raw(body) = {
  let parts = _split(body)
  if _worth-it(parts) { layout(size => _choose(body, parts, size.width, c => c)) } else { body }
}

/// Wendet die Sinnumbrüche auf Absätze, Notizen, Tabellenzellen und Listen an.
#let sense-breaks(doc) = {
  show par: it => {
    if it.at("label", default: none) == <sense-set> { return it }
    let parts = _split(it.body)
    if not _worth-it(parts) { return it }
    let wrap(c) = [#par(c)<sense-set>]
    layout(size => _choose(it.body, parts, size.width, wrap))
  }
  // Notizen und Sätze um eine Box sind lose Zeilen in einem Block, kein Absatz.
  // Gewählt wird innerhalb von `restyle`, damit die Schriftgrösse stimmt.
  show block: it => {
    if it.at("label", default: none) == <sense-set> or type(it.body) != content { return it }
    let styled = it.body.has("child") and it.body.has("styles")
    let core = if styled { it.body.child } else { it.body }
    let parts = _split(core)
    if parts == none or parts.pieces.len() < 2 { return it }
    let fields = it.fields()
    let _ = fields.remove("body")
    let _ = fields.remove("label", default: none)
    let restyle(c) = if styled { (it.body.func())(c, it.body.styles) } else { c }
    let wrap(c) = [#block(c)<sense-set>]
    block(..fields, restyle(layout(size => _choose(core, parts, size.width, wrap))))
  }
  show table.cell: it => {
    // Ohne aufgelösten Innenabstand setzt Typst die Zelle selbst.
    if it.inset == auto or not _worth-it(_split(it.body)) { return it }
    let inset = if type(it.inset) == dictionary { it.inset } else { (rest: it.inset) }
    let cell = pad(..inset, _raw(it.body))
    if it.align == auto { cell } else { align(it.align, cell) }
  }
  show enum: it => {
    let bodies = it.children.map(c => _raw(c.body))
    if bodies == it.children.map(c => c.body) or it.children.any(c => c.body.func() == _layout) { return it }
    let fields = it.fields()
    let _ = fields.remove("children")
    let _ = fields.remove("label", default: none)
    enum(..fields, ..it.children.zip(bodies).map(((c, b)) => {
      let number = c.at("number", default: auto)
      if number == auto { enum.item(b) } else { enum.item(number, b) }
    }))
  }
  show list: it => {
    let bodies = it.children.map(c => _raw(c.body))
    if bodies == it.children.map(c => c.body) or it.children.any(c => c.body.func() == _layout) { return it }
    let fields = it.fields()
    let _ = fields.remove("children")
    let _ = fields.remove("label", default: none)
    list(..fields, ..bodies.map(list.item))
  }
  doc
}
