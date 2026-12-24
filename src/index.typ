// =============================================================
// index.typ — Stichwortverzeichnis
// =============================================================
//
// Ziel: in wenigen Sekunden von einem Wort, das einem in der Prüfung einfällt,
// an die Stelle, wo das Nutzbare steht. Deshalb zeigt ein Eintrag auf die
// ABSCHNITTSNUMMER in der Farbe des Zielkapitels — die Seitenzahl allein sagt
// nicht, wohin man auf der Seite schauen muss.
//
// Kein Fremdpaket und kein externer Indexer: Der Eintrag ist ein Metadatum,
// das Register eine Abfrage darüber. Umlaute sortieren nach DIN 5007-1.

#import "config.typ": conf
#import "structure.typ": ref-target
#import "palette.typ": marker-line

#let _mark = <zsf-index-entry>

// ── Sortierschlüssel ─────────────────────────────────────────
// DIN 5007-1: ä wie a, ö wie o, ü wie u, ß wie ss. Zeichen ausserhalb von
// Buchstaben und Ziffern fallen weg, damit »C¹-Funktion« bei C einsortiert.
//
// Ein Begriff, der NUR aus solchen Zeichen besteht — »Ω«, »∇«, »∂« —, behielte
// dabei einen leeren Schlüssel und fiel vorher stillschweigend aus dem
// Register. Ausgerechnet Einheiten und Symbole nennt `30_struktur` als den
// grössten Hebel des Registers. Sie bekommen deshalb ihren Schlüssel aus dem
// Begriff selbst, mit führendem Leerzeichen: Es sortiert vor jedem Buchstaben
// und ist zugleich das Kennzeichen, an dem das Register sie zur Gruppe
// »Symbole« zusammenfasst.
#let symbol-prefix = " "

#let sort-key(s) = {
  let out = lower(s)
  for (from, to) in (("ä", "a"), ("ö", "o"), ("ü", "u"), ("ß", "ss"), ("é", "e"), ("è", "e"), ("à", "a")) {
    out = out.replace(from, to)
  }
  let plain = out.replace(regex("[^a-z0-9 ]"), "")
  if plain.trim() == "" { symbol-prefix + out } else { plain }
}

// Ein leerer Begriff kann nichts adressieren und wäre im Register unsichtbar —
// derselbe stille Fehlschlag wie oben, nur eine Stufe früher.
#let _check-term(term) = {
  if type(term) != str or term.trim() == "" {
    panic("Registereintrag ohne Begriff: " + repr(term))
  }
}

/// Unsichtbarer Registereintrag.
/// - `sort`: abweichender Sortierschlüssel (flektierte Form auf das Lemma bringen)
/// - `main`: Hauptstelle des Begriffs. Hat ein Begriff mehrere Fundstellen,
///   trägt nur die Hauptstelle im Register Seitenzahl und Kapitelfarbe; die
///   übrigen stehen als blosse Abschnittsnummer dahinter. Pro Begriff höchstens
///   eine Hauptstelle (Hub, Rezept oder die Stelle, an der man damit rechnet).
#let idx(term, sort: none, main: false) = {
  _check-term(term)
  if type(main) != bool { panic("idx: »main« erwartet bool — nicht " + repr(main)) }
  [#metadata((
      term: term,
      key: sort-key(if sort == none { term } else { sort }),
      see: none,
      main: main,
    ))#_mark]
}

/// Verweis-Eintrag: »Synonym, siehe Ziel«. Am kanonischen Ort des Ziels setzen.
#let idx-see(term, target, sort: none) = {
  _check-term(term)
  _check-term(target)
  [#metadata((
      term: term,
      key: sort-key(if sort == none { term } else { sort }),
      see: target,
      main: false,
    ))#_mark]
}

// ── Das Register ─────────────────────────────────────────────
// Der Locator ist derselbe, den `xref` benutzt — Abschnittsnummer, oder das
// Kurzlabel eines Front-Kapitels. Er steht in `structure.typ`, damit Register
// und Verweis nicht auseinanderlaufen können.
#let _locator(loc, main: true) = {
  let d = ref-target(loc)
  let c = conf()
  if c.highlighter {
    // Leuchtstift-Modus: Nur die Hauptstelle trägt die Farbe ihres Kapitels,
    // als Linie unter der Nummer. Nebenstellen bleiben schwarz.
    if main { marker-line(d.accent, c.tip, d.body) } else { d.body }
  } else if main {
    text(fill: d.accent, weight: c.strong-weight, d.body)
  } else {
    text(fill: c.ink-faint, d.body)
  }
}

/// Setzt das Register unter dem gewählten `front`-Kapitel.
#let make-index() = context {
  let c = conf()
  // Der Sortierschlüssel bestimmt nur die Reihenfolge. Auch ein anders
  // einsortiertes Symbol bleibt über seinen gedruckten Namen erreichbar.
  let grouped = (:)
  for e in query(_mark) {
    let v = e.value
    let name = lower(v.term)
    let entry = grouped.at(name, default: v + (locs: (:)))
    if v.see != none {
      entry.see = v.see
    } else {
      let loc = e.location()
      let section = repr(ref-target(loc).body)
      // Pro gedruckter Abschnittsnummer zählt die erste markierte Stelle —
      // ausser die Hauptstelle liegt im selben Abschnitt.
      if v.at("main", default: false) {
        let prev = entry.at("main-section", default: none)
        if prev != none and prev != section {
          panic("Register: »" + v.term + "« hat zwei Hauptstellen (" + prev + " und " + section + ")")
        }
        entry.main-section = section
        entry.locs.insert(section, loc)
      } else if section not in entry.locs { entry.locs.insert(section, loc) }
    }
    grouped.insert(name, entry)
  }

  let current-letter = ""
  // Ein Registereintrag ist eine Zeile, die gegen die nächste stösst. Volle
  // Textkanten sind deshalb Pflicht: Typsts Vorbelegung endet auf der
  // Grundlinie, und die Unterlängen ragten in die Folgezeile.
  set par(justify: false, leading: 0.5em, spacing: c.space.xs)
  set text(size: c.font-size.prose, top-edge: "ascender", bottom-edge: "descender")

  for entry in grouped.values().sorted(key: e => e.key) {
    let k = entry.key
    // Symbole tragen keinen Buchstaben, an dem man sie sucht — sie stehen
    // gemeinsam vor dem Alphabet (siehe `sort-key`).
    let letter = if k.starts-with(symbol-prefix) { "Symbole" } else { upper(k.first()) }
    if letter != current-letter {
      current-letter = letter
      // Leuchtstift-Modus: Ohne Fett trägt eine Linie über dem Buchstaben die
      // Gliederung des Registers.
      block(
        above: c.space.m,
        below: c.space.xs,
        sticky: true,
        width: 100%,
        stroke: if c.highlighter { (top: c.rule + black) } else { none },
        inset: if c.highlighter { (top: c.space.xs) } else { 0pt },
        text(weight: c.strong-weight, fill: c.ink-faint, size: c.font-size.body, letter),
      )
    }

    // Auch Synonyme führen direkt zur Fachstelle, nie zur unsichtbaren
    // Position des «siehe»-Eintrags. Bei mehreren Treffern wählt die Nummer.
    let dest = if entry.see == none { entry } else { grouped.at(lower(entry.see), default: none) }
    let locs = if dest == none { () } else { dest.locs.values() }
    // Hauptstelle zuerst. Ohne markierte Hauptstelle gilt die erste Fundstelle.
    let main-section = if dest == none { none } else { dest.at("main-section", default: none) }
    if main-section != none and locs.len() > 1 {
      let main-loc = dest.locs.at(main-section)
      locs = (main-loc,) + locs.filter(l => l != main-loc)
    }
    let row = block(breakable: false, above: c.space.xs, below: c.space.xs, {
      entry.term
      h(0.35em)
      box(width: 1fr, repeat(gap: 0.22em, text(fill: c.ink-ghost)[.]))
      h(0.35em)
      if entry.see != none {
        text(style: "italic", fill: c.ink-faint)[siehe ]
        entry.see
        if locs.len() > 0 { h(0.35em) }
      }
      // Seitenzahl nur bei der Hauptstelle: Die Nebenstellen findet man über
      // die Abschnittsbalken, ihre Seiten würden das Register nur verlängern.
      let page(loc) = if c.index-pages {
        text(fill: c.ink-faint, size: c.quiet-scale * 1em)[ · S.#loc.page()]
      }
      if locs.len() == 1 {
        // Eine einzige Fundstelle ist nichts, zwischen dem man wählen müsste:
        // Im Leuchtstift-Modus bleibt sie schwarz, die Farbe zeigt nur die Wahl.
        _locator(locs.first(), main: not c.highlighter)
        if entry.see == none { page(locs.first()) }
      } else if locs.len() > 1 {
        link(locs.first(), box[#_locator(locs.first())#page(locs.first())])
        text(fill: c.ink-faint)[ · ]
        locs.slice(1).map(loc => link(loc, box(_locator(loc, main: false)))).join([, ])
      }
    })
    // Der Link umfasst die ganze Zeile. Einzelne Textlinks würden im
    // dichten Register in die Klickfläche der nächsten Zeile hineinragen.
    if locs.len() == 1 { link(locs.first(), row) } else { row }
  }
}
