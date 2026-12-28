// =============================================================
// palette.typ — Farbe: Kapitel-Slots, Ton-Ableitung, Ink-Vertrag
// =============================================================
//
// Ein Ton ist EINE Akzentfarbe. Alle Rollen werden daraus abgeleitet.
//
// Die Ableitung ist nicht erfunden, sondern die Regel HINTER der kuratierten
// Palette des Vorgängers: Dessen 18 handgewählte Aufhellungen liegen alle bei
// L ≈ 88.5 % und tragen ein Fünftel der Buntheit ihres Akzents (gemessen über
// alle Slots, Streuung L 86–90, C-Faktor 0.16–0.29). Alles Weitere sind
// Mischungen daraus, wortgleich zu den `!`-Anteilen des Vorgängers.
//
// Wichtig für das Satzbild: Der Titelbalken einer Box ist HELL mit dunkler
// Schrift, nicht gesättigt mit weisser. Gesättigt sind nur Kapitel- und
// Abschnittsbalken, die Tabellenkopfzeile und der Warn-Ton.

// ── Die 18 Kapitel-Slots ─────────────────────────────────────
// Kuratiert für Unterscheidbarkeit bei Abstand 1 UND 2; alle dunkel genug,
// dass weisse Schrift darauf trägt und die Farbe als Verweis auf Weiss lesbar
// bleibt. Slot 0 gehört dem Front-Matter (ETH-Blau).
#let seeds = (
  rgb("#215CAF"), // 0  ETH Blue      — reserviert für Front-Matter
  rgb("#6E3B6E"), // 1  ETH Purple
  rgb("#5A7F2B"), // 2  ETH Green
  rgb("#8C6239"), // 3  ETH Bronze
  rgb("#007894"), // 4  ETH Petrol
  rgb("#B7352D"), // 5  ETH Red
  rgb("#23523B"), // 6  Dark Spruce
  rgb("#8F2459"), // 7  Raspberry
  rgb("#17205E"), // 8  Midnight Blue
  rgb("#2D8659"), // 9  Emerald
  rgb("#523523"), // 10 Walnut
  rgb("#8F2481"), // 11 Orchid
  rgb("#1D581D"), // 12 Deep Green
  rgb("#5E1720"), // 13 Oxblood
  rgb("#4C248F"), // 14 Violet
  rgb("#233552"), // 15 Slate Navy
  rgb("#207E73"), // 16 Sea Teal
  rgb("#58581D"), // 17 Olive Brown
)

// ── Semantische Farben ───────────────────────────────────────
#let body-fill = black // die Grundfarbe des Satzes — Anker des Ink-Vertrags
#let title-ink = rgb("#0A0A1E") // Schrift auf einer hellen Titelfläche
#let link-color = rgb("#215CAF")
#let danger-color = rgb("#CC0000") // ETH-Rot
#let key-color = rgb("#D99A00") // Gold: Schlüsselbox und Zielformel, in jedem Kapitel gleich

// Gedämpfte Tinte — DREI Stufen, benannt nach ihrer Rolle. Vorher waren es
// sieben Grauwerte, über fünf Dateien verstreut und alle direkt hingeschrieben:
// 30, 35, 40, 45, 50, 55, 60 %. Der Unterschied zwischen 40 und 45 % ist keine
// Bedeutung, sondern nur ein anderer Grauton — und solange jede Fundstelle
// ihren eigenen mitbrachte, konnte niemand sie gemeinsam heller stellen.
#let ink-muted = luma(35%) // Anmerkung, Bildunterschrift, Zwischenschritt
#let ink-faint = luma(52%) // Seitenmöbel, Register-Locator, Skript-Verweis
#let ink-ghost = luma(75%) // Punktführung im Register — sichtbar, nie gelesen
#let ink-pen = black // Leuchtstift-Modus: Der Fineliner kennt kein Grau
#let ink-on-accent-soft = white.darken(12%) // zweite Zeile auf gefärbter Fläche

// ── Ton-Ableitung ────────────────────────────────────────────
// Die Aufhellung: gleiche Helligkeit für jeden Akzent, damit Slot 8 (sehr
// dunkles Blau) und Slot 3 (helle Bronze) gleich hell getönte Flächen
// ergeben. Ein `lighten()` auf den Akzent täte das nicht.
#let shade(accent, lightness, chroma-factor) = {
  let c = oklch(accent).components()
  oklch(lightness * 1%, c.at(1) * chroma-factor, c.at(2))
}

// Die Aufhellung eines Akzents — die Titelfläche einer Box.
#let light-of(accent) = shade(accent, 88.5, 0.20)

/// Leitet aus einer Akzentfarbe die vollständige Rollenfamilie ab.
///
/// `emphatic` kehrt die Titelfläche um: gesättigt mit weisser Schrift statt
/// hell mit dunkler. Für den Warn-Ton — eine Stolperfalle soll rufen.
#let tone-of(accent, emphatic: false) = {
  // Jede Fläche ist eine Ziel-Helligkeit plus ein Anteil der Buntheit. Nicht
  // ein Prozentsatz auf den Akzent: Sonst wäre die getönte Fläche eines
  // dunklen Slots sichtbar dunkler als die eines hellen, und dieselbe Box sähe
  // je nach Kapitel unterschiedlich kräftig aus.
  //
  // Die Werte sind an der kuratierten Palette des Vorgängers gemessen; die
  // emphatische Spalte gilt für den Warn-Ton, dessen Flächen kräftiger sein
  // dürfen, weil sein Titel ohnehin ruft.
  //                        L    Buntheit      L (emph)  Buntheit (emph)
  let roles = (
    loud: (98.5, 0.06, 94.0, 0.30), // Fläche einer Box mit Titel
    emphasis: (95.5, 0.12, 91.0, 0.40), // betonte Fläche (Formel)
    zebra: (92.0, 0.17, 89.0, 0.45), // Zebra — die kräftigste Fläche
    frame-soft: (90.0, 0.20, 82.0, 0.55), // Linie, keine Fläche
    rule: (78.0, 0.35, 70.0, 0.60), // Trenner INNERHALB einer Box
    bar-light: (92.0, 0.16, 88.0, 0.40), // Unterabschnittsbalken
    bar: (62.0, 0.75, 55.0, 0.90), // Abschnittsbalken, weisse Schrift
  )
  let pick(role) = {
    let r = roles.at(role)
    if emphatic { shade(accent, r.at(2), r.at(3)) } else { shade(accent, r.at(0), r.at(1)) }
  }

  (
    accent: accent,
    light: light-of(accent),
    // Titelfläche: hell mit dunkler Schrift — gesättigt nur, wenn sie rufen soll.
    title-back: if emphatic { accent } else { light-of(accent) },
    title-text: if emphatic { white } else { title-ink },
    // Flächen, von blass nach kräftig
    quiet: white,
    loud: pick("loud"),
    emphasis: pick("emphasis"),
    zebra: pick("zebra"),
    // Rahmen, von leicht nach hart
    frame-soft: pick("frame-soft"),
    rule: pick("rule"),
    frame-strong: if emphatic { accent } else { light-of(accent) },
    frame-hard: if emphatic { accent } else { black },
    // Balken
    bar: pick("bar"),
    bar-text: white,
    bar-light: pick("bar-light"),
    bar-light-text: shade(accent, 32, 0.55),
    // Tabellenkopf
    head-back: accent,
    head-text: white,
  )
}

// ── Leuchtstift-Modus ────────────────────────────────────────
// Für eine ZSF, die ein Stiftplotter mit EINER Strichbreite schreibt und die
// danach von Hand mit Leuchtstift eingefärbt wird (`zsf(highlighter: true)`).
// Alle Schrift und alle Linien sind schwarz; Farbe gibt es nur als
// Leuchtstiftschicht HINTER der Schrift. Ein Leuchtstift kennt nur einen Ton —
// deshalb hat die Rollenfamilie keine Abstufungen: Der Akzent ist die
// Stiftfarbe, alles andere ist Schwarz oder Weiss.
//
// Zwei Formen, zwei Fragen: Farbe HINTER der Schrift sagt, was etwas ist
// (Kernaussage, Falle, Wegweiser, Beispiel, Formelstrang). Farbe als LINIE
// sagt, wo man ist (Kapitel, Abschnitt, Ziel eines Verweises).
//
// `mark` ist die Farbe hinter dem Boxtitel; ohne sie bleibt der Titel schwarz
// auf weiss. Das Kapitel färbt also keine Boxtitel.
#let highlighter-tone(accent, mark: none) = (
  accent: accent,
  mark: mark,
  light: accent,
  title-back: white,
  title-text: black,
  quiet: white,
  loud: white,
  emphasis: white,
  zebra: white,
  frame-soft: black,
  rule: black,
  frame-strong: black,
  frame-hard: black,
  bar: accent,
  bar-text: black,
  bar-light: white,
  bar-light-text: black,
  head-back: white,
  head-text: black,
)

// Echte Stifte, Nummer am Rand. Überstrichen wird mit STABILO BOSS, Linien und
// Rahmen zieht STABILO Pen 68. Gleiche Nummer heisst nicht gleiche Farbe. Jeder
// Wert ist die Farbe EINES Strichs auf weissem Papier, gemessen an fotografierten
// Schriftmustern. Die Kapitelfarben kommen aus `palette` und sind Linien.
//
// Verbinden: zusammengehörige Formelteile. Reihenfolge = Vergabe; e bis g nur, wenn
// die ersten nicht reichen. f ähnelt a und g ähnelt b, darum nie als Gegenpaar.
#let highlighter-marks = (
  a: rgb("#9EE0ED"), // BOSS 31 Blau
  b: rgb("#D6FBD0"), // BOSS 33 Grün
  c: rgb("#D1B1F1"), // BOSS 55 Violett
  d: rgb("#FBF688"), // BOSS 144 warmes Gelb
  e: rgb("#F7DCCE"), // BOSS 126 Pfirsich
  f: rgb("#B8EAE4"), // BOSS 51 Türkis
  g: rgb("#E8FCDA"), // BOSS 116 Minzgrün
)
// Lösen: was das Auge beim Lösen sucht.
#let highlighter-core = rgb("#F7FFB6") // BOSS 24 Neongelb: der entscheidende Satz
#let highlighter-target = rgb("#FFDF9C") // BOSS 54 Orange: die Zielformel zum Einsetzen
#let highlighter-warn = rgb("#FAC7C8") // BOSS 40 Rot: Stolperfalle
#let highlighter-cue = rgb("#F9A8E9") // BOSS 58 Pink: Erkennungsmerkmal
// Orientieren: Boxtitel und Rahmen.
#let highlighter-hub = rgb("#F6D3FE") // BOSS 155 Zartlila: Titel eines Wegweisers
#let highlighter-example = rgb("#D4F7F4") // BOSS 113 Zarttürkis: Titel eines Beispiels
#let highlighter-key = rgb("#2C3E69") // Pen 22 Preussischblau: Rahmen einer Schlüsselformel

// Die Tinte ist durchscheinend. `color` ist die Farbe eines Strichs auf weissem
// Papier; daraus folgen Farbstoff und Deckkraft: so durchsichtig wie möglich,
// ohne dass sich der Strich auf Weiss ändert. Ein heller Stift deckt dadurch
// weniger als ein dunkler, und zwei Schichten werden dunkler. Jede Stelle, die im
// Leuchtstift-Modus Farbe aufträgt, geht durch diese Funktion.
//
// Plotterversion: `--input ink=off` lässt jede Farbschicht weg. Es bleibt, was der
// Fineliner schreibt. Umbruch und Lage ändern sich nicht, weil die Tinte nie Platz
// braucht.
#let highlighter-dry = sys.inputs.at("ink", default: "on") == "off"
#let highlighter-ink(color) = {
  if highlighter-dry { return rgb(255, 255, 255, 0) }
  let channels = rgb(color).components(alpha: false)
  let paper = calc.min(..channels) // Anteil des Papiers, der durchscheint
  if paper == 100% { return color }
  rgb(..channels.map(v => (v - paper) / (100% - paper) * 100%)).transparentize(paper)
}

/// Leuchtstift hinter einem Stück Schrift. Die Box ändert die Breite nicht;
/// die Farbe ragt nur über `outset` hinaus.
#let marker-box(color, body) = box(
  fill: highlighter-ink(color),
  outset: (x: 0.08em, y: 0.24em),
  radius: 0.14em,
  body,
)

// Steht `body` im Mathe-Modus (`$danger(x)$`) oder im Text (`#danger[…]`)?
#let _math-elements = (
  "symbol", "attach", "frac", "root", "mat", "vec", "lr", "op", "cases", "mid",
  "accent", "class", "primes", "scripts", "limits", "align-point", "binom",
)
#let _is-math(body) = {
  if body.func() == math.equation { false }
  else if repr(body.func()) in _math-elements { true }
  else if body.has("children") and type(body.children) == array {
    body.children.any(k => type(k) == content and _is-math(k))
  } else { false }
}

/// Leuchtstift über einen Satz, eine Zeile oder eine Formel. Anders als
/// `marker-box` bricht er mit dem Text um, und eine abgesetzte Formel wird als
/// Ganzes hinterlegt. Er verschiebt nichts: Umbruch und Lage bleiben gleich.
///
/// Text und Formeln werden getrennt hinterlegt. Ein `highlight` um beides malte
/// aufrechte Schrift in Formeln (arg, log, Textindizes) ein zweites Mal.
#let marker-text(fill, body) = {
  if _is-math(body) {
    return box(fill: fill, outset: (x: 0.08em, y: 0.24em), radius: 0.14em, $#body$)
  }
  let stroke-over(run) = highlight(fill: fill, top-edge: 0.88em, bottom-edge: -0.24em, extent: 0pt, run.join())
  let has-math(it) = {
    if it.func() == math.equation { true }
    else if it.has("children") { it.children.any(has-math) }
    else if it.func() == strong { has-math(it.body) }
    else { false }
  }
  // Die Ausrichtung gilt erst innerhalb der Formel, darum die Show-Regel.
  let paint-block(it) = {
    show math.equation: eq => context {
      let size = measure(eq)
      block(width: 100%, {
        place(align.alignment.x + top, box(..size, fill: fill, outset: 0.24em, radius: 0.14em))
        eq
      })
    }
    it
  }
  let paint(it) = if it.func() == math.equation {
    if it.block { paint-block(it) } else { box(fill: fill, outset: (y: 0.24em), it) }
  } else if it.func() == strong {
    strong(paint(it.body))
  } else if it.has("children") {
    let run = ()
    for child in it.children {
      if has-math(child) {
        if run.len() > 0 { stroke-over(run) }
        run = ()
        paint(child)
      } else { run.push(child) }
    }
    if run.len() > 0 { stroke-over(run) }
  } else { stroke-over((it,)) }
  paint(body)
}

/// Oberkante jeder Farblinie über der Grundlinie: ein Drittel der Versalhöhe. Die Tinte
/// ist durchscheinend, also darf sie das untere Drittel der Buchstaben mitfärben.
/// Braucht einen Kontext.
#let marker-rise() = measure(text(top-edge: "cap-height", bottom-edge: "baseline")[H]).height / 3

/// Farblinie an einem Stück Schrift, zwei Stiftstriche (`tip`) dick, von der
/// Drittelhöhe der Buchstaben abwärts. Sie liegt hinter der Schrift und ändert weder
/// Breite noch Zeilenhöhe.
#let marker-line(color, tip, body) = context underline(
  stroke: (paint: highlighter-ink(color), thickness: 2 * tip, cap: "butt"),
  offset: tip - marker-rise(), // Mitte des Strichs, positiv nach unten
  evade: false,
  background: true,
  body,
)

// ── Die mitgelieferten Töne ──────────────────────────────────
// `chapter` ist kein fester Wert, sondern die Farbe des laufenden Kapitels;
// er wird in `structure.typ` aufgelöst.
#let neutral-tone = tone-of(rgb("#475569")) // Schiefer, für Meta-Hinweise
#let warn-tone = tone-of(danger-color, emphatic: true)

// Schlüsselton: Rahmen in vollem Gold, Titel und Fläche in warmem Sand. Die
// Helligkeiten sind die der Kapiteltöne, nur bunter — sonst verschwände das Feld
// um eine einzelne Formel auf der getönten Fläche ihrer Box. Weisse Schrift trägt
// auf Gold nicht, darum ist der Tabellenkopf hier dunkel beschriftet.
#let key-tone = tone-of(key-color) + (
  title-back: shade(key-color, 88.5, 0.42),
  emphasis: shade(key-color, 95.5, 0.25),
  head-text: title-ink,
)

// Formel-Marker: positional innerhalb EINER Herleitung.
#let math-marks = (
  a: rgb("#00796B"), // Quelle / gegeben / erster Strang
  b: rgb("#C2410C"), // Gegenstück / abgeleitet / zweiter Strang
  c: rgb("#1D4ED8"), // Ziel / Endform / Resultat
  d: rgb("#A50D68"), // dritter paralleler Strang (sparsam)
  e: rgb("#7A5A00"), // weitere Stränge, nur bei Bedarf
  f: rgb("#2F6B2F"),
  g: rgb("#5B3FA0"),
)

// Grössenfarben: Farbe als Identität EINER Grösse über das ganze Dokument.
#let quantity-colors = (
  rgb("#B3261E"), rgb("#1D4ED8"), rgb("#0F766E"), rgb("#B45309"),
  rgb("#6D28D9"), rgb("#15803D"), rgb("#BE185D"), rgb("#334155"),
)

// ── Der Ink-Vertrag ──────────────────────────────────────────
// Frage: Was passiert mit Inline-Farbe, die auf einer bereits gefärbten Fläche
// landet? Antwort: Die Fläche, die eine eigene Textfarbe setzt, besitzt die
// Tinte — der Marker erbt sie und bleibt lesbar.
//
// Das ist hier keine gepflegte Liste von Flächen, sondern eine Ableitung: Steht
// die laufende Textfarbe nicht mehr auf der Grundfarbe, hat jemand die Fläche
// eingefärbt. Wer eine neue gefärbte Fläche baut, muss dafür nichts tun.
#let ink(color, body) = context {
  if text.fill == body-fill { text(fill: color, body) } else { body }
}
