// =============================================================
// structure.typ — Gliederung: Balken, Kapitelfarbe, Spaltenumbruch
// =============================================================
//
// Kapitel und Abschnitte sind normale Typst-Überschriften (`=`, `==`, `===`).
// Es gibt kein Strukturmakro mehr: Die Balken entstehen über Show-Regeln, und
// dadurch bringen Kapitel Gliederung, PDF-Lesezeichen und die Nummern für das
// Register von selbst mit.
//
// Die Kapitelfarbe ist kein Zustand, sondern eine Ableitung aus dem
// Überschriften-Zähler. Damit kann sie an keiner Stelle veralten.
//
// Die drei Ebenen sind bewusst verschieden LAUT: Kapitel gesättigt, Abschnitt
// aufgehellt, Unterabschnitt nur getönt. Drei gleich kräftige Flächen machen
// die Gliederung flacher, nicht tiefer.

#import "config.typ": conf
#import "palette.typ": tone-of, highlighter-tone, highlighter-ink, ink-on-accent-soft, body-fill

// ── Kapitelfarbe ─────────────────────────────────────────────
// Slot 0 gehört dem Front-Matter; nummerierte Kapitel rotieren über den Rest.
#let accent-for(n, palette) = {
  if n <= 0 { palette.first() } else {
    palette.at(calc.rem(n - 1, palette.len() - 1) + 1)
  }
}

/// Die Akzentfarbe des laufenden Kapitels. Nur innerhalb von `context`.
///
/// Ein unnummeriertes Kapitel (Front-Matter) trägt Slot 0. Erkannt wird das
/// am nächstvorhergehenden Kapitel, nicht an einem Zustand: Ein Zustand
/// müsste von jedem Kapitel gepflegt werden und wäre irgendwann veraltet.
#let current-accent() = {
  let c = conf()
  let previous = query(selector(heading.where(level: 1)).before(here()))
  if previous.len() > 0 and previous.last().numbering == none {
    c.palette.first()
  } else {
    accent-for(counter(heading).get().first(), c.palette)
  }
}

/// Der Ton des laufenden Kapitels. Nur innerhalb von `context`.
#let chapter-tone() = {
  let accent = current-accent()
  if conf().highlighter { highlighter-tone(accent) } else { tone-of(accent) }
}

// ── Der aktive Ton ───────────────────────────────────────────
// Ein Baustein, der in einer Box steht, muss deren Ton kennen: Der Trenner in
// einer Warn-Box gehört in Warn-Rot, nicht in die Kapitelfarbe. Vorher las
// jeder verschachtelte Baustein direkt `chapter-tone()` — und `steps(tone:
// "warn")` behielt kapitelfarbene Glieder, obwohl die Box rot war.
//
// Ein Stapel statt eines einzelnen Werts, weil Boxen ineinander stehen. Die
// Klammer setzt `panel`; alles dazwischen liest nur.
#let tone-stack = state("zsf-tone", ())

/// Der Ton, in dem gerade gesetzt wird — die umgebende Box oder das Kapitel.
///
/// Öffentlich als `tone()`: Eine selbst gezeichnete Skizze braucht Farbe und
/// hat sonst nur den direkten Griff (`rgb("#…")`), den `02_mandat` verbietet.
/// `tone().accent` und `tone().frame-hard` geben ihr dieselbe Farbwelt wie
/// jedem anderen Baustein — in einer Warn-Box also automatisch Rot.
/// Nur innerhalb von `context`.
#let active-tone() = {
  let s = tone-stack.get()
  if s.len() > 0 { s.last() } else { chapter-tone() }
}

// ── Balken ───────────────────────────────────────────────────
#let _flow-items(body) = if type(body) != content {
  ()
} else if body.func() == [].func() {
  body.children.map(_flow-items).flatten()
} else if body.has("child") and body.has("styles") {
  _flow-items(body.child)
} else { (body,) }

#let _reconstruct-flow(body, runs, counter) = {
  if type(body) != content { return (body, counter) }
  if body.func() == [].func() {
    let new-children = ()
    let c = counter
    for child in body.children {
      let (res, next-c) = _reconstruct-flow(child, runs, c)
      new-children.push(res)
      c = next-c
    }
    (new-children.join(), c)
  } else if body.has("child") and body.has("styles") {
    let (res, next-c) = _reconstruct-flow(body.child, runs, counter)
    (body.func()(res, body.styles), next-c)
  } else {
    let c = counter
    let key = str(c)
    let res = if key in runs {
      [#metadata(runs.at(key))<zsf-heading-run>#body]
    } else {
      body
    }
    (res, c + 1)
  }
}

#let _flow-space(it) = repr(it.func()) in ("space", "parbreak", "metadata")
  or (it.func() == text and it.text.trim() == "")

// Nur echte Nachbarn im Inhaltsfluss bilden eine Titelfolge. Kapitel aus
// `include` liegen in verschachtelten Sequenzen; deren Reihenfolge bleibt
// erhalten. Eine Box mit Titelbalken kann eine Folge abschliessen;
// ihr Rumpf, anderer Inhalt und explizite Umbrüche beenden die Folge.
#let prepare-headings(body, formula-weight) = {
  let items = _flow-items(body)
  let visible = ()
  let box-title = false
  for (i, it) in items.enumerate() {
    if it.func() == metadata and it.has("label") and it.label == <zsf-box-title> {
      box-title = if it.value == auto { formula-weight == "loud" } else { it.value }
    } else if not _flow-space(it) {
      visible.push((index: i, heading: it.func() == heading, box: box-title))
      box-title = false
    }
  }
  let runs = (:)
  for (n, pair) in visible.enumerate() {
    if pair.heading or pair.box {
      runs.insert(str(pair.index), (
        box: pair.box,
        before: (n == 0 and pair.heading) or (n > 0 and visible.at(n - 1).heading),
        after: pair.heading and n + 1 < visible.len()
          and (visible.at(n + 1).heading or visible.at(n + 1).box),
      ))
    }
  }
  let (prepared, _) = _reconstruct-flow(body, runs, 0)
  (
    body: prepared,
    starts-with-heading: visible.len() > 0 and visible.first().heading,
  )
}

// Nur die oberste, direkt auf einen Titel folgende Box erhält den Abstand.
// Verschachtelte Boxen haben ihre eigene Boxmarke, aber keine Flussmarke.
#let title-box-above(normal) = {
  let boxes = query(selector(<zsf-box-title>).before(here()))
  if boxes.len() > 0 {
    let runs = query(selector(<zsf-heading-run>).after(boxes.last().location()).before(here()))
    if runs.len() > 0 and runs.last().value.box and runs.last().value.before {
      return conf().bar.consecutive
    }
  }
  normal
}

#let _bar-spacing(it, above, below) = {
  let c = conf()
  let markers = query(selector(<zsf-heading-run>).before(it.location()))
  if markers.len() > 0 {
    let marker = markers.last()
    let following = query(selector(heading).after(marker.location()))
    // Dynamisch erzeugte Überschriften dürfen keine fremde Marke erben.
    if not marker.value.box and following.len() > 0 and following.first().location() == it.location() {
      let run = marker.value
      return (
        above: if run.before { c.bar.consecutive } else { above },
        below: if run.after { c.bar.consecutive } else { below },
      )
    }
  }
  (above: above, below: below)
}

// Ein Balken klebt an seinem Inhalt (`sticky`). Damit entfällt die gesamte
// Reserve- und Penalty-Mechanik des Vorgängers: Es gibt keinen Zustand
// "Balken wartet auf den ersten Block" und keinen Schwellwert, ab dem eine
// Spalte vorzeitig umbricht.
// Volle Textkanten: Typsts Vorbelegung begrenzt eine Zeile auf Versalhöhe bis
// Grundlinie. Für Fliesstext ist das richtig (enge Zeilen), für eine Fläche
// nicht — Unterlängen ragten sonst in die untere Polsterung, und ein direkt
// folgender Block sässe auf der Grundlinie des vorigen.
#let full-edges(body) = {
  set text(top-edge: "ascender", bottom-edge: "descender")
  body
}

#let _bar(fill: none, size: 1em, color: black, radius: 0pt, pad: 0pt, body) = context block(
  sticky: true,
  width: 100%,
  fill: fill,
  radius: radius,
  inset: pad,
  full-edges(text(size: size, weight: conf().strong-weight, fill: color, body)),
)

// Leuchtstift-Modus: Der Balken ist keine Fläche, sondern eine Farblinie über
// die ganze Spaltenbreite. Sie liegt hinter der Schrift, färbt das untere Drittel
// der Buchstaben mit und läuft von dort nach unten. `strokes` zählt
// Stiftstriche: Ein Abschnitt hat zwei; ein Kapitel und der Dokumentkopf haben
// drei und bekommen dafür unten zusätzlichen Raum. `cover` zieht die Farbe
// stattdessen über die ganze Schrift; Lage und Höhe des Titels bleiben gleich.
#let _line-bar(color, strokes: 2, cover: false, size: 1em, pad: (x: 0pt, y: 0pt), body) = context {
  let c = conf()
  let label = text.with(size: size, weight: c.strong-weight, fill: black)
  let depth = measure(label(top-edge: "baseline", bottom-edge: "descender")[H]).height
  let rise = measure(label(top-edge: "cap-height", bottom-edge: "baseline")[H]).height / 3
  let below = if cover { 0.6 * c.tip } else { strokes * c.tip - rise }
  let above = if cover { 3 * rise + 0.4 * c.tip } else { rise }
  block(
    sticky: true,
    width: 100%,
    inset: (x: pad.x, top: pad.y, bottom: pad.y + (strokes - 2) * c.tip),
    {
      place(bottom + left, dx: -pad.x, dy: below - depth, rect(
        width: 100% + 2 * pad.x,
        height: above + below,
        fill: highlighter-ink(color),
      ))
      full-edges(label(body))
    },
  )
}

// Leuchtstift-Modus: Ohne Fett und ohne grössere Schrift trägt beim Kapitel und
// beim Dokumentkopf die gesperrte Versalschrift den Rang.
#let _caps(c, body) = if c.highlighter { text(tracking: 0.14em, upper(body)) } else { body }

// Die Nummer trägt einen Punkt und etwas Luft: »1.« und »1.1.«, nicht »1«.
#let _num(it) = if it.numbering != none {
  counter(heading).display(it.numbering) + h(0.5em)
}

#let chapter-bar(it, cover: false) = context {
  let c = conf()
  let accent = if it.numbering == none { c.palette.first() } else { current-accent() }
  let label = _caps(c)[#_num(it)#it.body]
  let look = (size: c.font-size.chapter, pad: (x: c.bar.pad-x, y: c.bar.pad-y))
  block(
    .._bar-spacing(it, c.bar.above-chapter, c.bar.below),
    if c.highlighter { _line-bar(accent, strokes: 3, cover: cover, ..look, label) } else {
      // Die Fläche setzt eine eigene Textfarbe und besitzt damit die Tinte
      // (siehe palette.typ → Ink-Vertrag). Ein Verweis im Titel bleibt lesbar.
      _bar(fill: accent, color: white, radius: c.radius, ..look, label)
    },
  )
}

#let section-bar(it) = context {
  let c = conf()
  let t = chapter-tone()
  let label = [#_num(it)#it.body]
  let look = (size: c.font-size.section, pad: (x: c.bar.pad-x, y: c.bar.pad-y))
  block(
    .._bar-spacing(it, c.bar.above-section, c.bar.below),
    if c.highlighter { _line-bar(t.bar, ..look, label) } else {
      _bar(fill: t.bar, color: t.bar-text, radius: c.radius, ..look, label)
    },
  )
}

#let subsection-bar(it) = context {
  let c = conf()
  let t = chapter-tone()
  block(
    .._bar-spacing(it, c.bar.above-subsection, c.bar.below-subsection),
    _bar(
      fill: t.bar-light,
      color: t.bar-light-text,
      radius: c.radius,
      size: c.font-size.subsection,
      pad: (x: c.bar.pad-x, y: c.bar.pad-y * 0.8),
      if c.highlighter {
        underline(stroke: c.rule, offset: 0.18em)[#_num(it)#it.body]
      } else [#_num(it)#it.body],
    ),
  )
}

/// Ein unnummeriertes Kapitel (Front-Matter, Register). Trägt Slot 0.
///
/// Ein Front-Kapitel hat keine Abschnittsnummer, auf die ein Registereintrag
/// zeigen könnte. `short` vergibt den Kurz-Wegweiser, der im Register an ihrer
/// Stelle erscheint — ohne ihn nimmt das Register den vollen Titel.
///
/// `anchor` nimmt das Verweisziel entgegen: `#front("Zeichen", anchor: <ze>)`.
/// Ein Label DANEBEN zu setzen genügt nicht — es hinge an der Marke vor der
/// Überschrift, und `xref` läse dort die Nummer des vorigen Kapitels ab.
/// `cover: true` überstreicht den Titel im Leuchtstift-Modus ganz.
#let front(title, short: auto, anchor: none, cover: false) = {
  // Die Marke steht VOR der Überschrift, damit ein Verweis, der auf die
  // Überschrift selbst zeigt, sie noch findet.
  [#metadata(if short == auto { title } else { short })#label("zsf-front-label")]
  let h = heading(numbering: none, level: 1, title)
  show heading: it => if cover { chapter-bar(it, cover: true) } else { it }
  if anchor == none { h } else { [#h#anchor] }
}

// ── Wohin ein Verweis zeigt ──────────────────────────────────
/// Beschreibt das Ziel an `loc`: Abschnittsnummer und Kapitelfarbe — oder,
/// wenn das Ziel in einem Front-Kapitel liegt, dessen Kurzlabel.
///
/// Die beiden Fälle stehen zusammen, weil sonst nur einer gepflegt wird: Das
/// Register kannte das Front-Kapitel, `xref` nicht. Ein Verweis dorthin nannte
/// still die Nummer des VORHERGEHENDEN Kapitels — falsch, ohne Meldung.
#let ref-target(loc) = {
  let c = conf()
  let heads = query(selector(heading.where(level: 1)).before(loc))
  if heads.len() > 0 and heads.last().numbering == none {
    let labels = query(selector(<zsf-front-label>).before(loc))
    return (
      body: if labels.len() > 0 { labels.last().value } else { heads.last().body },
      accent: c.palette.first(),
    )
  }
  let nums = counter(heading).at(loc)
  (body: nums.map(str).join("."), accent: accent-for(nums.first(), c.palette))
}

/// Bewusster Spaltenumbruch. Der einzige im System.
#let newcol() = colbreak(weak: false)

// ── Dokumentkopf ─────────────────────────────────────────────
// Steht IM Spaltenfluss und ist deshalb eine Spalte breit — nicht über die
// ganze Seite. Er ist der erste Block der ersten Spalte, kein Seitenkopf.
#let doc-header(title, author, followed-by-heading: false) = context {
  let c = conf()
  block(
    above: 0pt,
    below: if followed-by-heading { c.bar.consecutive } else { c.space.m },
    sticky: true,
    width: 100%,
    fill: if c.highlighter { none } else { c.palette.first() },
    radius: c.radius,
    inset: (x: c.bar.pad-x, y: c.pad.y),
    {
      set align(center)
      set par(justify: false)
      // Leuchtstift-Modus: dieselben drei Striche wie beim Kapitel, zuerst
      // gesetzt, damit sie hinter der Schrift liegen.
      if c.highlighter {
        place(bottom + left, dy: c.tip, rect(
          width: 100%,
          height: 3 * c.tip,
          fill: highlighter-ink(c.palette.first()),
        ))
      }
      block(above: 0pt, below: 0pt, full-edges(text(
        size: c.font-size.doc-title,
        weight: c.strong-weight,
        fill: if c.highlighter { black } else { white },
        _caps(c, title),
      )))
      if author != "" {
        block(above: c.space.xs, below: 0pt, text(
          size: c.font-size.header-note,
          style: "italic",
          fill: if c.highlighter { black } else { ink-on-accent-soft },
        )[von #author])
      }
      if c.highlighter { block(above: c.space.xs, below: 0pt, height: 0pt) }
    },
  )
}

// ── Seitenfuss ───────────────────────────────────────────────
// Kennung mittig (dezent gedämpft), Seitenzahl rechts (gross, fett, schwarz
// mit symmetrischem Abstand von 2 mm nach rechts und unten).
#let page-footer(release) = context {
  let c = conf()
  let dx = c.margin - c.footer-inset
  grid(
    columns: (1fr, auto, 1fr),
    align: (bottom + left, bottom + center, bottom + right),
    [],
    text(size: c.font-size.footer, fill: c.ink-faint)[#release],
    move(dx: dx)[#text(size: c.font-size.footer-page, weight: c.strong-weight, fill: body-fill)[#counter(page).display()]],
  )
}
