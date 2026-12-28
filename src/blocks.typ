// =============================================================
// blocks.typ — die Box und ihre Vorbelegungen
// =============================================================
//
// Es gibt EINE Box (`panel`). Alles andere hier sind Vorbelegungen davon:
// ein Name, der eine Absicht benennt, und sonst nichts.
//
// Die Reihenfolge der Regler ist bedeutungslos, weil es benannte Argumente
// sind — sie stehen fest, bevor der Rumpf läuft. Der Vorgänger brauchte dafür
// verzögerte Auflösung, einen Vor-Lauf und einen 1064-zeiligen Verifier.

#import "config.typ": conf
#import "knobs.typ": pick, reject-unknown
#import "palette.typ": tone-of, neutral-tone, warn-tone, key-tone, highlighter-tone, highlighter-warn, highlighter-hub, highlighter-example, highlighter-key, highlighter-ink, marker-box
#import "structure.typ": chapter-tone, active-tone, tone-stack, full-edges, title-box-above

#let _align = align // vor der Verschattung durch den Parameter sichern

// ── Ton auflösen ─────────────────────────────────────────────
// `auto` = der Kapitelton. Ein eigener Ton ist eine Farbe, keine Deklaration:
// `tone: rgb("#8C6239")` genügt und bringt die ganze Rollenfamilie mit.
#let resolve-tone(tone) = {
  // Im Leuchtstift-Modus hat ein Ton nur EINE Farbe, und sie liegt hinter dem
  // Titel. Kapitel- und neutraler Ton lassen den Titel ohne Farbe.
  // "hub" und "example" sind Rollen: ausserhalb dieses Modus sehen sie aus wie
  // jede andere Box des Kapitels.
  let hl = conf().highlighter
  let marked(color) = highlighter-tone(color, mark: color)
  if tone == auto { chapter-tone() } else if tone == "neutral" {
    if hl { highlighter-tone(white) } else { neutral-tone }
  } else if tone == "warn" {
    if hl { marked(highlighter-warn) } else { warn-tone }
  } else if tone == "key" {
    // Im Leuchtstift-Modus trägt der Farbstrich um die Box die Bedeutung (`_box`).
    if hl { chapter-tone() } else { key-tone }
  } else if tone == "hub" {
    if hl { marked(highlighter-hub) } else { chapter-tone() }
  } else if tone == "example" {
    if hl { marked(highlighter-example) } else { chapter-tone() }
  } else if type(tone) == color { if hl { marked(tone) } else { tone-of(tone) } } else {
    panic(
      "tone: erwartet auto, \"neutral\", \"warn\", \"key\", \"hub\", \"example\" oder eine Farbe — nicht "
        + repr(tone),
    )
  }
}

// Ein bis zwei positionale Argumente: (Rumpf) oder (Titel, Rumpf).
#let _title-body(args) = {
  let p = args.pos()
  if p.len() == 1 { (none, p.first()) } else if p.len() == 2 { (p.first(), p.last()) } else {
    panic("Baustein erwartet [Rumpf] oder [Titel][Rumpf] — erhalten: " + str(p.len()) + " Argumente")
  }
}

// Der Rumpf braucht einen Argument-Sink für Titel und Inhalt — und ein Sink
// schluckt auch jeden falsch geschriebenen Regler. Ohne diese Prüfung wäre
// `panel(weigth: "quiet")` wirkungslos und ohne Meldung, also genau der
// stille Fehler, gegen den das ganze System gebaut ist.
#let _knobs = (
  "tone",
  "weight",
  "pad",
  "frame",
  "surface",
  "align",
  "font",
  "tag",
  "breakable",
)

// Jeder Regler ist eine Tabelle: Nachschlagen IST die Prüfung. Als if-Kette
// fiel ein falscher WERT hinten heraus und bekam die Vorbelegung — `pad:
// "tigt"` polsterte normal, `weight: "quite"` liess die Kopfzeile ersatzlos
// verschwinden. Beides ohne Meldung.
#let _padding(c, pad) = pick("pad", pad, (
  "normal": (c.pad.x, c.pad.y),
  "tight": (c.pad.x-tight, c.pad.y-tight),
  "bar": (c.pad.bar-gap, c.pad.y),
  "none": (0pt, 0pt),
))

#let _quiet(weight) = pick("weight", weight, ("loud": false, "quiet": true, "caption": false))
#let _check-align(value) = {
  if value not in (left, center, right) {
    panic("Regler »align«: erwartet left, center oder right — nicht " + repr(value))
  }
}

// Auch in Dokumenten ohne Formeln werden Tippfehler am Dokumentanfang sichtbar.
#let formula-style(c, defaults) = {
  if type(c.formula-style) != dictionary {
    panic("formula-style erwartet ein Wörterbuch aus weight, align und pad.")
  }
  reject-unknown("formula-style", c.formula-style, defaults.keys())
  let style = defaults + c.formula-style
  let _ = _padding(c, style.pad)
  let _ = _quiet(style.weight)
  _check-align(style.align)
  style
}

#let _frame(t, c, frame) = pick("frame", frame, (
  "soft": c.rule + t.frame-soft,
  "strong": c.rule + t.frame-strong,
  "hard": c.rule + t.frame-hard,
  "none": none,
))

#let _render(
  c, title, body,
  tone: auto,
  weight: "loud",
  pad: "normal",
  frame: "soft",
  surface: auto,
  align: left,
  font: "normal",
  tag: none,
  breakable: auto,
  // Schlüsselformel: im Leuchtstift-Modus mit einem Farbstrich umrandet.
  // Kein öffentlicher Regler; gesetzt wird das in `_box`.
  key: false,
) = {
  let is-breakable = if breakable == auto { c.at("breakable", default: false) } else if type(breakable) == bool { breakable } else {
    panic("Regler »breakable«: erwartet true, false oder auto — nicht " + repr(breakable))
  }
  let t = resolve-tone(tone)

  let (px, py) = _padding(c, pad)
  // Der Farbstrich einer Schlüsselformel liegt beidseits der schwarzen Linie.
  // Weisse Flächen im Innern würden seine innere Hälfte zudecken.
  let ringed = key and c.highlighter
  // Prüft den Wert und liefert ihn zugleich aus.
  let quiet = _quiet(weight)
  // Eine Schlüsselbox sieht in jedem Baustein gleich aus: Fläche und Rahmen
  // folgen dem Ton, nicht der Vorbelegung von `steps` oder `formula`.
  let golden = tone == "key" and not c.highlighter
  let body-size = pick("font", font, ("normal": c.font-size.body, "dense": c.font-size.dense))
  _check-align(align)

  // Fläche: der Baustein wählt die Rolle, der Ton die Farbe.
  // `auto` heisst: eine Box mit Titel trägt die (sehr blasse) laute Fläche,
  // eine ohne Titel bleibt weiss. Kräftig ist am Ende nur die Titelzeile.
  let back = if golden { t.emphasis } else if surface == auto {
    if quiet or title == none { t.quiet } else { t.loud }
  } else {
    pick("surface", surface, ("plain": white, "quiet": t.quiet, "emphasis": t.emphasis))
  }

  let titled = title != none
  let head = if titled {
    let label = {
      set text(size: c.font-size.title, weight: c.strong-weight)
      // Leuchtstift-Modus: ein Wortstrich hinter dem Titel statt einer Fläche.
      if c.highlighter and t.mark != none { marker-box(t.mark, title) } else { title }
      if tag != none {
        h(1fr)
        text(size: c.font-size.tag, weight: "regular", style: "italic", tag)
      }
    }
    if weight == "loud" {
      // Die Titelfläche setzt eine eigene Textfarbe und besitzt damit die Tinte.
      // Auch wenn der Rumpf randlos ist (pad: "none", z. B. bei Tabellen),
      // behält die Kopfzeile ihren waagrechten Innenabstand.
      let title-px = if pad == "none" { c.pad.x } else { px }
      block(
        sticky: true,
        width: 100%,
        above: 0pt,
        below: 0pt,
        fill: if ringed { none } else { t.title-back },
        inset: (x: title-px, y: c.pad.y-tight),
        full-edges(text(fill: t.title-text, label)),
      )
    } else if quiet {
      // Leise Fassung: der Titel ist die erste Inhaltszeile, in der Tonfarbe.
      block(
        sticky: true,
        width: 100%,
        above: 0pt,
        below: c.space.s,
        // Der Titel hält die Akzentkante auch bei randlosen Tabellen frei.
        // Der Tabellenrumpf bleibt bündig; nur fehlenden Titelabstand ergänzen.
        inset: (left: calc.max(0pt, c.pad.bar-gap - px)),
        full-edges(text(fill: if c.highlighter { black } else if golden { t.title-text } else { t.accent }, label)),
      )
    }
  }

  let inner = block(
    width: 100%,
    above: 0pt,
    below: 0pt,
    fill: if ringed { none } else { back },
    inset: (x: px, y: py),
    {
      // Der Bausteininhalt steht auf `body`, nicht auf der Dokumentgrösse.
      // Sonst zöge `prose-scale` den Boxinhalt mit — der Regler heisst aber
      // »nur der verbindende Fliesstext«, und die Tabelle tat es schon richtig.
      set text(size: body-size)
      // Die unterste Zeile muss mit Nennern und Indizes in den Rahmen passen.
      show math.equation.where(block: false): set text(bottom-edge: "bounds")
      set par(justify: false) if align == center
      // Klammer um den Inhalt: Was in dieser Box steht, kennt ihren Ton.
      tone-stack.update(s => s + (t,))
      if quiet { head }
      _align(align, body)
      tone-stack.update(s => s.slice(0, -1))
    },
  )

  let above = title-box-above(c.space.s)
  let shell = block(
    breakable: is-breakable,
    width: 100%,
    above: if ringed { 0pt } else { above },
    below: if ringed { 0pt } else { c.space.s },
    clip: true,
    radius: if quiet { 0pt } else { c.radius },
    // Leise Fassung: keine Umrandung, nur die Akzentkante links.
    stroke: if quiet { (left: c.pad.bar + if c.highlighter { black } else { t.accent }) } else if golden { c.key-rule.box + t.accent } else { _frame(t, c, frame) },
    fill: if quiet { back } else { none },
    {
      if not quiet { head }
      inner
    },
  )
  if ringed {
    shell = block(
      breakable: is-breakable,
      width: 100%,
      // Die äussere Hälfte des Strichs darf die Linie eines Titels darüber
      // nicht berühren.
      above: above + c.tip / 2,
      below: c.space.s,
      radius: c.radius,
      stroke: c.tip + highlighter-ink(highlighter-key),
      shell,
    )
  }

  // Dritte Fassung: der Titel als leichte Zeile ÜBER der Box.
  if weight == "caption" and titled {
    show math.equation.where(block: false): set text(top-edge: "bounds", bottom-edge: "bounds")
    block(breakable: is-breakable, width: 100%, above: c.space.s, below: c.space.s, {
      block(sticky: true, above: 0pt, below: 0pt, {
        set text(size: c.font-size.body)
        title
        if tag != none {
          h(1fr)
          text(size: c.font-size.tag, style: "italic", tag)
        }
      })
      block(above: c.space.xs, shell)
    })
  } else {
    shell
  }
}

// Die Abstandsberechnung liest die Titelmarke vor dem Satz. Bei Formeln
// entscheidet ohne lokale Angabe die einmalige Vorbelegung aus zsf(...).
#let _box(args, is-formula: false) = {
  let (title, body) = _title-body(args)
  let opts = args.named()
  reject-unknown("dieser Box", opts, _knobs)
  let weight = opts.at("weight", default: if is-formula { auto } else { "loud" })
  let bar = if title == none { false } else if weight == auto { auto } else { weight == "loud" }
  [#metadata(bar)<zsf-box-title>]
  context {
    let c = conf()
    let defaults = if is-formula { (surface: "emphasis", frame: "hard") + c.formula-style } else { (:) }
    // Lokal laut gesetzt heisst: Diese Formel ist die Schlüsselformel. Steht
    // laut schon in der fachweiten Vorbelegung, hebt es keine einzelne hervor.
    let key = opts.at("tone", default: auto) == "key" or (
      is-formula and opts.at("weight", default: none) == "loud" and c.formula-style.weight != "loud"
    )
    _render(c, title, body, key: key, ..(defaults + opts))
  }
}

// ── Die Box ──────────────────────────────────────────────────
/// Der allgemeine Inhaltsbaustein.
///
/// - Aufruf: `#panel[Rumpf]` oder `#panel[Titel][Rumpf]`
/// - `tone`: `auto` (Kapitel) · `"neutral"` · `"warn"` · `"key"` (Schlüsselbox) · `"hub"` (Wegweiser) · `"example"` · eine Farbe
/// - `weight`: `"loud"` (Titelbalken) · `"quiet"` (Akzentkante) · `"caption"` (Titel über der Box)
/// - `pad`: `"normal"` · `"tight"` · `"none"` · `"bar"` (hält die Akzentkante frei)
/// - `frame`: `"soft"` · `"strong"` · `"hard"` · `"none"`
/// - `surface`: `auto` (folgt dem Gewicht) · `"plain"` · `"quiet"` · `"emphasis"`
#let panel(..args) = _box(args)

// ── Vorbelegungen ────────────────────────────────────────────
// Jede ist eine Zeile. Ein Name kommt nur dazu, wenn er eine eigene Absicht
// trägt UND eine Vorbelegung mitbringt, die man sonst komponieren müsste.

// Eine Vorbelegung ist eine Zeile: Standardwerte, die der Aufrufer überschreibt.
// (Typst lässt nur EINEN Argument-Sink zu, deshalb wird er hier aufgeteilt.)
#let _preset(fn, args, defaults) = fn(..args.pos(), ..(defaults + args.named()))

/// Stolperfalle. Titel ist mit »Achtung« vorbelegt.
#let warn(..args) = {
  let p = args.pos()
  let a = if p.len() == 1 { ([Achtung], p.first()) } else { p }
  panel(..a, ..((tone: "warn") + args.named()))
}

/// Formel(n), betont geflächt, zentriert.
#let formula(..args) = _box(args, is-formula: true)

/// Abbildung: der Container für selbstgezeichnete Diagramme.
#let picture(..args) = _preset(panel, args, (surface: "plain", align: center))

/// Code-Schnipsel. Die Sprache steht am Codeblock selbst, die Syntaxfärbung
/// bringt Typst mit — es gibt hier weder einen `lang`-Regler noch ein
/// Opt-in-Modul:
///
///   #code[```python
///   def f(x): return x
///   ```]
#let code(..args) = _preset(panel, args, (surface: "plain", pad: "tight"))

/// Container für Tabellen und gemischte Inhalte (Zebra läuft bis an den Rand).
#let tablebox(..args) = _preset(panel, args, (pad: "none", frame: "hard"))

// ── Trenner und Anmerkungen ──────────────────────────────────
/// Trennt zwei Blöcke INNERHALB einer Box, wahlweise mit Beschriftung.
#let sep(label: none) = context {
  let c = conf()
  // Der Ton der Box, in der dieser Trenner steht — nicht der des Kapitels.
  let t = active-tone()
  block(sticky: true, above: c.space.s, below: c.space.s, width: 100%, {
    if label == none {
      line(length: 100%, stroke: c.rule + t.rule)
    } else {
      grid(
        columns: (auto, 1fr),
        gutter: c.pad.x-tight,
        align: horizon,
        text(size: c.font-size.note, weight: c.strong-weight, fill: t.bar-light-text, label),
        line(length: 100%, stroke: c.rule + t.rule),
      )
    }
  })
}

/// Rückt einen Text- oder Inhaltsblock innerhalb einer randlosen Box (z. B. tablebox)
/// auf den normalen horizontalen Innenabstand ein.
#let inset(body) = context {
  let c = conf()
  block(width: 100%, inset: (x: c.pad.x, y: c.pad.y-tight), body)
}

/// Dezente Anmerkung unter einer Formel oder einem Baustein.
/// - Einzelblock `#note[...]`: normaler Fliesstext.
/// - Mehrere Blöcke `#note[A][B][...]`: atomare Einheiten (`box`), die auf derselben
///   Zeile fliessen, solange Platz ist, und als Ganzes umbrechen, wenn der Platz ausgeht.
/// - Hohe oder tiefe Inline-Formeln erhalten Platz. Mit `math-bounds: false` abschaltbar.
#let note(..args, math-bounds: true) = context {
  let c = conf()
  let bodies = args.pos()
  let content = if bodies.len() > 1 {
    // Ein Teil, der selbst breiter als die Spalte ist, darf intern umbrechen.
    layout(size => bodies.map(b => if measure(b).width <= size.width { box(b) } else { b }).join(" "))
  } else if bodies.len() == 1 {
    bodies.at(0)
  } else {
    none
  }
  show math.equation.where(block: false): set text(top-edge: "bounds", bottom-edge: "bounds") if math-bounds
  // Innerhalb einer Box hält bereits die Polsterung Abstand zum Rand.
  let below = if tone-stack.get().len() > 0 { c.space.xs } else { c.space.s }
  block(above: c.space.s, below: below, text(size: c.font-size.note, fill: c.ink-muted, content))
}

/// Zentrierte Formel mit rechtsbündiger Notiz und dynamischer Kollisionsvermeidung:
/// 1. Symmetrisch zentriert, wenn die Notiz auf beiden Seiten Platz hätte.
/// 2. Einzeilig mit leichter Verschiebung, wenn die Summe der Breiten passt.
/// 3. Zweizeilig (Formel zentriert, Notiz rechts darunter), wenn der Platz nicht reicht.
#let formula-line(math-body, note-body) = layout(size => context {
  let c = conf()
  let is-eq = type(math-body) == content and math-body.func() == math.equation
  let m = if is-eq { math.equation(block: true, math-body.body) } else { math.equation(block: true, math-body) }
  let n = text(size: c.font-size.note, fill: c.ink-muted, note-body)

  let w-math = measure(m).width
  let w-note = measure(n).width
  let gap = c.pad.x-tight
  let avail = size.width

  if c.check-overflow and w-math > avail + c.overflow-tolerance {
    panic(
      "formula-line: Formel ragt über die Spaltenbreite hinaus ("
        + repr(w-math) + " > " + repr(avail)
        + "). Bitte mit \\ umbrechen oder als mehrzeiligen Block setzen:\n"
        + repr(m.body),
    )
  }

  let content = if w-math + gap + w-note <= avail {
    if (w-note * 2 + w-math + gap * 2) <= avail {
      grid(
        columns: (w-note, 1fr, w-note),
        align: (left + horizon, center + horizon, right + horizon),
        [], m, n,
      )
    } else {
      grid(
        columns: (1fr, auto),
        column-gutter: gap,
        align: (left + horizon, right + horizon),
        m, n,
      )
    }
  } else {
    block(width: 100%, [
      #_align(center, m)
      #v(c.space.xs)
      #_align(right, n)
    ])
  }
  block(width: 100%, content)
})

/// Satz, der an die FOLGENDE Box gehört.
#let before(body) = context block(sticky: true, above: conf().space.s, below: conf().space.xs, body)

/// Satz, der an die VORHERGEHENDE Box gehört.
#let after(body) = context block(above: conf().space.xs, below: conf().space.s, body)

/// Semantischer vertikaler Abstand zwischen Blöcken im Kapitel.
///
/// Kollabiert dank `weak: true` sauber mit den umgebenden Kastenabständen.
///
/// - `step`: `"xs"` · `"s"` · `"m"` (Vorbelegung) · `"l"` · `"section"` (Thementrenner)
#let gap(..args) = context {
  let named = args.named()
  reject-unknown("dieses Abstands", named, ("step",))
  let pos = args.pos()
  if pos.len() + named.len() > 1 { panic("gap erwartet höchstens eine Abstandsstufe.") }
  let step = if pos.len() > 0 { pos.first() } else { named.at("step", default: "m") }
  let c = conf()
  let d = pick("gap", step, (
    "xs": c.space.xs,
    "s": c.space.s,
    "m": c.space.m,
    "l": c.space.l,
    "section": c.space.l,
  ))
  v(d, weak: true)
}

// ── Zwei Blöcke nebeneinander ────────────────────────────────
// Eigener Baustein statt eines Box-Reglers: »zwei Dinge nebeneinander« ist
// eine Layout-Frage und keine Eigenschaft der Box. Dadurch komponiert es in
// jeder Box, statt dass jede Box den Regler mitschleppt.
#let split(left, right, ratio: 0.5, align: top) = context {
  // Ausserhalb von (0, 1) bekommt eine Hälfte eine negative oder gar keine
  // Breite — die Blöcke drucken dann übereinander oder laufen aus der Spalte,
  // beides ohne Meldung.
  if type(ratio) not in (int, float) or ratio <= 0 or ratio >= 1 {
    panic(
      "split: »ratio« ist der Anteil der linken Hälfte und liegt echt zwischen "
        + "0 und 1 — nicht " + repr(ratio),
    )
  }
  let c = conf()
  grid(
    columns: (ratio * 1fr, (1.0 - ratio) * 1fr),
    gutter: c.pad.x,
    align: align,
    left, right,
  )
}

// ── Listen ───────────────────────────────────────────────────
/// Faktenliste oder Verfahren. Die Einträge sind native Listenpunkte
/// (`-` bzw. `+`); `item` setzt nur die Marke davor.
///
///   #facts[Merkpunkte][
///     - #item[Erstens][gilt immer.]
///     - Zweitens, ohne Marke.
///   ]
///
/// Die Marke ist optional: Eine erfundene Marke, nur damit die Form aufgeht,
/// wäre eine Inhaltsänderung.
#let item(..args) = {
  let p = args.pos()
  if p.len() == 2 { strong(p.first()) + h(0.4em) + p.last() } else if p.len() == 1 { p.first() } else {
    panic("item erwartet [Text] oder [Marke][Text]")
  }
}

#let facts(..args) = {
  let named = args.named()
  // Ohne Titel entsteht keine Box — dann gibt es keinen Träger für die
  // Box-Regler, und sie fielen vorher lautlos unter den Tisch. `tone` wirkt
  // trotzdem, weil die Liste ihr Aufzählungszeichen selbst färbt.
  let (title, body) = _title-body(args)
  reject-unknown("dieser Liste", named, if title == none { ("tone",) } else { _knobs })
  let content = context {
    let c = conf()
    let t = resolve-tone(named.at("tone", default: auto))
    set enum(indent: 0pt, body-indent: c.pad.x-tight, spacing: c.space.s)
    set list(
      indent: 0pt,
      body-indent: c.pad.x-tight,
      spacing: c.space.s,
      marker: text(fill: if c.highlighter { black } else { t.accent }, sym.bullet),
    )
    body
  }
  if title == none { content } else { panel(title, content, ..named) }
}

// ── Zielkette ────────────────────────────────────────────────
// Bedingung → Schritt → Ziel. Der Container ist eine Box mit fester
// Vorbelegung; die Glieder sind Pillen, damit die Kette scanbar bleibt.
#let _pill(fill: none, stroke: none, color: black, body) = context {
  let c = conf()
  show math.equation.where(block: false): set text(top-edge: "bounds", bottom-edge: "bounds")
  box(
    fill: fill,
    stroke: stroke,
    radius: c.radius,
    inset: (x: c.pad.x-tight, y: c.pad.y-tight),
    text(fill: color, body),
  )
}

// Auch die Glieder lesen den Ton ihrer Box: In `steps(tone: "warn")` waren
// sie vorher kapitelfarben, obwohl die Box rot war.
#let given(body) = context {
  let t = active-tone()
  _pill(fill: t.quiet, stroke: conf().rule + t.frame-soft, body)
}
#let step(body) = context _pill(color: conf().ink-muted, body)
#let target(body) = context {
  let t = active-tone()
  _pill(fill: t.emphasis, stroke: conf().rule + t.frame-strong, color: t.frame-hard, strong(body))
}

/// Herleitung / Fallunterscheidung.
#let steps(..args) = _preset(panel, args, (align: center, pad: "tight", frame: "strong", surface: "plain"))

/// Ein einzeiliger Fall: Bedingung → Ausdruck → Resultat.
#let case(cond, expr, result) = context {
  let c = conf()
  block(above: c.space.xs, below: c.space.xs, {
    given(cond)
    h(0.4em)
    sym.arrow.r
    h(0.4em)
    step(expr)
    h(0.4em)
    sym.arrow.r
    h(0.4em)
    target(result)
  })
}
