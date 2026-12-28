// =============================================================
// markup.typ — Inline-Marker und Verweise
// =============================================================
//
// Inline-Betonung trägt keine Farbe: Ein eingefärbtes Wort stört den Absatz
// und sagt nichts, was die Seite nicht ohnehin zeigt. Farbe ist für drei
// andere Dinge reserviert — Kapitel-Identität auf Flächen, den Wegweiser zum
// Ziel eines Verweises, und die Zuordnung in Formeln.
//
// Alles Farbtragende geht durch `ink` und verliert die Farbe automatisch,
// sobald es auf einer Fläche steht, die ihre eigene Textfarbe setzt.

#import "config.typ": conf
#import "palette.typ": ink, danger-color, key-tone, math-marks, quantity-colors, tone-of, highlighter-marks, highlighter-core, highlighter-target, highlighter-warn, highlighter-cue, highlighter-ink, marker-box, marker-text, marker-line
#import "structure.typ": accent-for, ref-target
#import "index.typ": idx

// Der Registereintrag braucht den Begriff als Text; Auszeichnung bleibt im
// Satz, nicht im Register. Gelesen wird der ganze Baum, nicht nur die oberste
// Ebene: `kw[Satz von *Taylor*]` ist keine Textzelle, sondern eine Sequenz aus
// Text, Leerraum und `strong` — die frühere Fassung fand dort nichts und liess
// den Eintrag ersatzlos weg. Ohne Meldung, in genau dem Baustein, an dem das
// Register hängt.
#let _space = [ ].func()
#let _wrappers = (strong, emph, underline, overline, super, sub, highlight, link)

#let _plain(c) = {
  if type(c) == str { return c }
  if type(c) != content { return none }
  let f = c.func()
  if f == text { return c.text }
  if f in (_space, linebreak) { return " " }
  if c.has("children") {
    let parts = c.children.map(_plain)
    // Ein einziges unlesbares Kind macht die ganze Lesung falsch: Aus
    // `kw[$C^1$-Funktion]` würde sonst der Eintrag »-Funktion«, und ein
    // falscher Eintrag ist schlechter als eine Fehlermeldung.
    if parts.any(p => p == none) { return none }
    return parts.join("")
  }
  if f in _wrappers and c.has("body") { return _plain(c.body) }
  none
}

/// Fachbegriff — der primäre Scan-Anker. Landet automatisch im Register.
///
/// - `index: false` für den Begriff, der nicht ins Register soll
/// - `term`: die Registerform, wenn der Satz sie nicht hergibt
///   (`kw(term: "C¹-Funktion")[$C^1$-Funktion]`)
/// - `sort`: abweichender Sortierschlüssel
#let kw(body, index: true, term: none, sort: none, main: false) = {
  if index {
    let plain = if term != none { term } else { _plain(body) }
    if plain == none {
      panic(
        "kw: dieser Begriff lässt sich nicht als Text für das Register lesen "
          + "(Formel, Bild oder Ähnliches im Begriff). Registerform angeben — "
          + "kw(term: \"…\")[…] — oder mit kw(index: false)[…] darauf verzichten.",
      )
    }
    idx(plain, sort: sort, main: main)
  }
  strong(body)
}

// Ein Verweis trägt die Farbe seines Zielkapitels: als Schriftfarbe, im
// Leuchtstift-Modus als Linie darunter, wie das Kapitel selbst.
#let _place-ink(color, body) = context {
  let c = conf()
  if c.highlighter { marker-line(color, c.tip, body) } else { ink(color, body) }
}

/// Neutrale Beschriftung ohne Fachbegriff-Semantik. Kein Registereintrag.
#let lbl(body) = strong(body)

// Vier Marken fürs Lösen: `hl` Satz, `target` Zielformel, `danger` Falle, `cue`
// Merkmal. Im Leuchtstift-Modus liegt nur Farbe dahinter, der Satz bleibt gleich.
// Alle vier nehmen Text, eine ganze Formel oder im Mathe-Modus einen Term. Die
// Marke <zsf-mark> unterscheidet sie von einem Verweis.
#let _solve(color, plain, body) = [#context {
    if conf().highlighter { marker-text(highlighter-ink(color), body) } else { plain(body) }
  }<zsf-mark>]

/// Stolperfalle, direkt an der Stelle, an der der Fehler passiert.
#let danger(body) = _solve(highlighter-warn, body => marker-text(
  tone-of(danger-color).emphasis,
  text(fill: danger-color, weight: "bold", body),
), body)

// Enthält `body` eine abgesetzte Formel?
#let _has-display(body) = {
  if body.func() == math.equation { body.block }
  else if body.has("children") and type(body.children) == array { body.children.any(_has-display) }
  else { false }
}

// Goldenes Feld, nur so breit wie die Formel. Füllt sie die Spalte, gibt der
// seitliche Innenabstand nach, bevor die Formel als überbreit gilt. Die Abstände
// sitzen aussen, weil `layout` die des inneren Blocks verschluckt; oben mehr, weil
// dort ab der Grundlinie gezählt wird und Unterlängen hineinragen.
#let _key-field(body) = context {
  let c = conf()
  block(width: 100%, above: c.space.m, below: c.space.s, layout(size => {
    let w = measure(body).width
    let pad-x = calc.max(0pt, calc.min((size.width - w) / 2, c.key-pad.x))
    align(center, block(
      width: calc.min(size.width, w + 2 * pad-x),
      inset: (x: pad-x, y: c.key-pad.y),
      radius: c.radius,
      fill: key-tone.emphasis,
      stroke: c.key-rule.field + key-tone.accent,
      body,
    ))
  }))
}

/// Zentrale Formel: Grundformel oder Zeile zum Einsetzen. Streng auswählen. Eine abgesetzte
/// Formel bekommt ein goldenes Feld; mehrere in einem Aufruf teilen es sich. Im
/// Fliesstext wirkt die Marke nur im Leuchtstift-Modus.
#let target(body) = _solve(highlighter-target, body => if _has-display(body) { _key-field(body) } else { body }, body)

/// Erkennungsmerkmal in Plot oder Formel. Höchstens eine Marke pro Tabelle.
/// Ausserhalb des Leuchtstift-Modus ohne Wirkung.
#let cue(body) = _solve(highlighter-cue, body => body, body)

/// Leitet eine Folgerung ein.
#let concl(body) = [#sym.arrow.double.r #body]

/// Die prüfungskritischste Aussage einer Box. Sparsam — sonst flacht das Signal ab.
#let hl(body) = _solve(highlighter-core, body => underline(offset: 0.15em, stroke: 0.06em, strong(body)), body)

/// Beschriftung innerhalb einer Zeichnung — die kalibrierte Grösse, damit im
/// Kapitel kein lokales `#text(size: …)` entsteht. Für eine ganze cetz-Zeichnung
/// einmal als deren `font`-Option setzen.
#let diagram-label(body) = context text(size: conf().font-size.label, body)

// ── Verweise ─────────────────────────────────────────────────
// Ein Verweis ins Leere ist ein Fehler, kein rotes Fragezeichen im PDF —
// im Vorgänger brauchte es dafür einen eigenen Verifier.
#let _target(label-name) = {
  let hits = query(label-name)
  if hits.len() == 0 {
    panic("Verweisziel " + repr(label-name) + " gibt es nicht.")
  }
  // Ein Ziel im Front-Matter hat keine Nummer; `ref-target` liefert dann
  // dessen Kurzlabel. Beide Verweisformen teilen sich das mit dem Register —
  // getrennt gepflegt kannte nur das Register den Fall, und `xref` nannte
  // still die Nummer des vorhergehenden Kapitels.
  ref-target(hits.first().location())
}

/// Querverweis »(→ 6.6)« in der Farbe des Zielkapitels.
#let xref(target) = context {
  let d = _target(target)
  link(target, box(_place-ink(d.accent, [(#sym.arrow.r #d.body)])))
}

/// Kompakte, klickbare Zielnummer ohne Pfeil — für lokale Inhaltsübersichten.
///
/// Kebab-Schreibweise wie `script-ref`: Typst empfiehlt sie für mehrteilige
/// Namen, und eine API, in der die eine Verweisform getrennt und die andere
/// zusammengeschrieben wird, muss man sich merken statt sie zu erraten.
/// `xref` bleibt als feststehender Begriff einteilig.
#let sec-ref(target) = context {
  let d = _target(target)
  link(target, _place-ink(d.accent, d.body))
}

/// Verweis auf die Skript-Seite.
#let script-ref(page) = context text(
  size: conf().font-size.note,
  fill: conf().ink-faint,
)[(S.#page)]

// ── Formel-Marker ────────────────────────────────────────────
// Positional innerhalb EINER Herleitung. Nur einsetzen, wenn die farbliche
// Verbindung fachlich eindeutig stimmt — nicht zur Dekoration.
//
// Namen in Grossbuchstaben statt `mark-a`, weil im Mathe-Modus ein Bindestrich
// ein Minuszeichen ist: `$mark-a(x)$` läse sich als `mark - a(x)`.
//
// Im Leuchtstift-Modus liegt die Farbe hinter dem Term. Der Term wird dafür
// als eigene Inline-Formel gesetzt, damit Abstände und Schrift der Formel
// erhalten bleiben. Sie steht im Textstil: Ein Bruch oder eine Summe mit
// Grenzen braucht `display(…)`, ein Term im Exponenten `script(…)`.
#let _mark(key, body) = context {
  if conf().highlighter { marker-box(highlighter-marks.at(key), $#body$) } else { ink(math-marks.at(key), body) }
}
#let markA(body) = _mark("a", body) // Quelle / gegeben / erster Strang
#let markB(body) = _mark("b", body) // Gegenstück / abgeleitet / zweiter Strang
#let markC(body) = _mark("c", body) // Ziel / Endform / Resultat
#let markD(body) = _mark("d", body) // dritter paralleler Strang (sparsam)
#let markE(body) = _mark("e", body) // weitere Stränge, nur bei Bedarf
#let markF(body) = _mark("f", body)
#let markG(body) = _mark("g", body)

/// Grössenfarbe: eine Farbe gehört im ganzen Dokument EINER Grösse.
/// Vergabe in `zsf(quantities: ("Kraft": 0, "Moment": 4))`.
#let quantity(name, body) = context {
  let c = conf()
  if name not in c.quantities {
    panic(
      "Unbekannte Grösse »" + name + "«. Vergeben in zsf(quantities: …): "
        + c.quantities.keys().join(", "),
    )
  }
  // `quantity-colors: false` nimmt für den S/W-Druck die Farbe zurück, ohne
  // die Vergabe anzutasten — der Satz bleibt sonst Zeichen für Zeichen gleich.
  if not c.quantity-colors { return body }
  // Im Leuchtstift-Modus gibt es für Grössen keine eigene Farbe: Die dunklen
  // Grössenfarben liessen sich nicht als Leuchtstift nachmalen.
  if c.highlighter { return body }
  // Kein `calc.rem` mehr: Es liess einen Slot ausserhalb der Liste lautlos auf
  // einen fremden rutschen. Bereich und Eindeutigkeit prüft `zsf()` einmal am
  // Dokumentkopf, wo die Vergabe steht.
  ink(quantity-colors.at(c.quantities.at(name)), body)
}
