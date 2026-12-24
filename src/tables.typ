// =============================================================
// tables.typ — Tabelle als EIN Baustein
// =============================================================
//
// Im Vorgänger waren Tabelle und Tabellenbox zwei Bausteine, die man
// ineinander stecken musste, plus zwei Makros für die Kopfzeile, von denen
// eines allein die Kopfzeile unsichtbar machte (weiss auf weiss, ohne Fehler).
//
// Hier ist es eine Funktion. Die Kopfzeile sind einfach die ersten Zellen;
// dass man sie »halb« setzt, ist strukturell nicht mehr möglich.

#import "config.typ": conf
#import "knobs.typ": pick, reject-unknown
#import "blocks.typ": tablebox, resolve-tone

/// Tabelle, wahlweise als eigener Baustein mit Titel.
///
/// - `cols`: Gewichte der Spalten, `(1, 2.4, 1)` — oder feste Längen
/// - `header`: erste `cols.len()` Zellen sind die Kopfzeile
/// - `zebra`, `grid`: `"both"` · `"horizontal"` · `"none"`
/// - `rows`: `"normal"` · `"roomy"` (mehr Abstand) · `"tight"` (Kurzregister)
/// - `colsep`: `"normal"` · `"tight"` (vielspaltige Register)
/// - `align`: eine Ausrichtung für alle Spalten — oder eine je Spalte,
///   `align: (left, right)` für die Zahlenspalte rechtsbündig
#let tabular(
  ..cells,
  title: none,
  cols: (1,),
  header: true,
  zebra: true,
  grid: "both",
  rows: "normal",
  colsep: "normal",
  font: "normal",
  tone: auto,
  align: left,
  breakable: auto,
) = {
  let opts = cells.named()
  let knobs = ("title", "cols", "header", "zebra", "grid", "rows", "colsep", "font", "tone", "align", "breakable")
  reject-unknown("dieser Tabelle", opts, if title == none { knobs } else { knobs + ("weight", "frame") })
  if breakable not in (auto, false, true) {
    panic("Regler »breakable«: erwartet true, false oder auto — nicht " + repr(breakable))
  }
  let sized = context {
    let c = conf()
    let t = resolve-tone(tone)
    let n = cols.len()

    // Eine Spaltenliste, die nicht aufgeht, zerstört die Tabelle lautlos: Bei
    // `cols: ()` fällt alles in eine Spalte, bei einem Gewicht 0 drucken zwei
    // Zellen übereinander (»Wpfrt«). Beides kompiliert ohne ein Wort.
    if n == 0 {
      panic("Regler »cols«: eine Tabelle braucht mindestens eine Spalte.")
    }
    for w in cols {
      let bad = if type(w) in (int, float) { w <= 0 } else if type(w) == length { w <= 0pt } else { false }
      if bad {
        panic("Regler »cols«: jede Spalte braucht ein Gewicht grösser null — erhalten: " + repr(cols))
      }
    }

    // Eine Ausrichtung für alle Spalten — oder eine je Spalte. Ohne die zweite
    // Form gäbe es für die rechtsbündige Zahlenspalte nur `table.cell(align:)`
    // an JEDER Zelle, und ein `align: (left, right)` scheiterte mit einer rohen
    // Compiler-Meldung (»cannot add array and alignment«) statt mit einer, die
    // den Regler nennt.
    let check-align(a) = {
      if type(a) != alignment {
        panic("Regler »align«: erwartet eine Ausrichtung (left, center, right) — nicht " + repr(a))
      }
      a + horizon
    }
    let cell-align = if type(align) == array {
      if align.len() != cols.len() {
        panic(
          "Regler »align«: " + str(align.len()) + " Ausrichtungen für "
            + str(cols.len()) + " Spalten. Eine je Spalte — oder eine für alle.",
        )
      }
      align.map(check-align)
    } else { check-align(align) }

    let columns = cols.map(w => if type(w) in (int, float) { w * 1fr } else { w })
    let pad-x = pick("colsep", colsep, ("normal": c.cell.x, "tight": c.cell.x-tight))
    let pad-y = pick("rows", rows, (
      "normal": c.cell.y,
      "roomy": c.cell.y-roomy,
      "tight": c.cell.y-tight,
    ))
    // Nur geprüft, gebraucht wird der Wert unten zweimal einzeln.
    let _ = pick("grid", grid, ("both": 0, "horizontal": 1, "none": 2))
    let cell-size = pick("font", font, ("normal": c.font-size.body, "dense": c.font-size.dense))

    // Die Kopfzeile sind die ersten Zellen — gezählt in SPALTEN, nicht in
    // Argumenten: Ein `table.cell(colspan: 2)` in der Kopfzeile ist eine Zelle,
    // aber zwei Spalten. Wer das nicht mitzählt, verschiebt die ganze Tabelle
    // um eine Zelle, und zwar ohne Fehlermeldung.
    let all = cells.pos()
    let field-of(cell, name) = if type(cell) == content and cell.func() == table.cell {
      cell.fields().at(name, default: 1)
    } else { 1 }
    // Linien sind Anweisungen, keine Zellen — sie zählen bei der Aufteilung nicht mit.
    let is-line(cell) = type(cell) == content and cell.func() in (table.hline, table.vline)

    let split-at = 0
    if header {
      let used = 0
      while used < n and split-at < all.len() {
        if not is-line(all.at(split-at)) { used += field-of(all.at(split-at), "colspan") }
        split-at += 1
      }
      // Eine Kopfzeile, die nicht über alle Spalten reicht, ist immer ein
      // Versehen — und eines, das man im Satz nicht sieht: Die Tabelle steht
      // dann einfach mit einer halben Kopfzeile da.
      if used != n {
        panic(
          "Kopfzeile deckt " + str(used) + " von " + str(n) + " Spalten ab. "
            + "Die ersten Zellen SIND die Kopfzeile — eine je Spalte.",
        )
      }
    }

    // Und die Gegenprobe über die ganze Tabelle: Fehlt irgendwo eine Zelle,
    // rutscht ab dort jede Zeile um eins, und zwar ohne ein Wort. In einer ZSF,
    // die in der Prüfung gelesen wird, ist das kein Schönheitsfehler.
    // Bei einem `rowspan` stimmt die einfache Rechnung nicht mehr — dann wird
    // nicht geprüft, statt falsch zu melden.
    let payload = all.filter(c => not is-line(c))
    let placed(c) = type(c) == content and c.func() == table.cell and (
      "x" in c.fields() or "y" in c.fields()
    )
    let unzaehlbar = payload.any(c => field-of(c, "rowspan") > 1 or placed(c))
    if not unzaehlbar {
      let covered = payload.fold(0, (acc, c) => acc + field-of(c, "colspan"))
      if calc.rem(covered, n) != 0 {
        panic(
          "Die Zellen füllen " + str(covered) + " Felder, die Tabelle hat " + str(n)
            + " Spalten — die letzte Zeile bleibt unvollständig und alles ab der "
            + "fehlenden Zelle verrutscht.",
        )
      }
    }
    let head-cells = all.slice(0, split-at)
    let body-cells = all.slice(split-at)

    let open-edges = title == none or opts.at("frame", default: "hard") == "none" or opts.at("weight", default: "loud") == "quiet"
    let table-content = table(
      columns: columns,
      inset: (x: pad-x, y: pad-y),
      align: cell-align,
      // Die Aussenkante zeichnet der Rahmen der Box — eine Tabellenlinie ist
      // gerade und endete an den runden Ecken im Nichts.
      // Das Gitter nutzt dieselbe harte Tinte wie der Boxrahmen (frame-hard),
      // damit anstossende Linien die gleiche Deckkraft haben.
      stroke: (x, y) => (
        left: if x > 0 and grid == "both" { c.rule + t.frame-hard },
        top: if y > 0 and grid != "none" { c.rule + t.frame-hard },
      ),
      fill: (x, y) => {
        let i = y - (if header { 1 } else { 0 })
        // Die Kopfzeile ist gesättigt (`head-back`), nicht die helle Titelfläche
        // der Box — sonst verschmelzen Boxtitel und Kopfzeile zu einem Block.
        if header and y == 0 { t.head-back } else if zebra and calc.odd(i) { t.zebra }
      },
      // Ohne eigenen Titelrahmen ist der Anfang/das Ende sonst nicht sichtbar,
      // wenn vor oder nach der Tabelle noch Text in derselben Box steht.
      ..if open-edges { (table.hline(y: 0, stroke: c.rule + t.frame-hard),) } else { () },
      ..if header and head-cells.len() > 0 { (table.header(..head-cells),) } else { () },
      ..body-cells,
      ..if open-edges { (table.hline(stroke: c.rule + t.frame-hard),) } else { () },
    )

    {
      // Die Kopfschrift kommt aus einer SET-Regel, nicht aus einem `text()` um
      // jede Zelle. Der Grund ist der Zellverbund: Eine Kopfzelle, die für einen
      // `colspan` selbst ein `table.cell` ist, musste beim Umwickeln übersprungen
      // werden (sonst läge sie in einem `text()` und wäre keine Zelle mehr) — und
      // blieb dadurch schwarz auf der gesättigten Kopfzeile. Die Regel trifft
      // beide Fälle und ist dazu kürzer.
      show table.cell.where(y: 0): set text(fill: t.head-text, weight: c.strong-weight) if header
      // Leuchtstift-Modus: Die Kopfzeile ist unterstrichen statt fett — eine
      // Linie in Stiftbreite, wie jede andere Betonung in diesem Modus.
      show table.cell.where(y: 0): it => if header and c.highlighter {
        underline(stroke: c.rule, offset: 0.18em, it)
      } else { it }
      set text(size: cell-size)
      // In engen Zeilen zählen auch Unterlängen von Text und Inline-Code.
      set text(bottom-edge: "bounds") if rows == "tight"
      // Brüche, Wurzeln und Indizes müssen vor der Gitterlinie Platz haben.
      show math.equation.where(block: false): set text(top-edge: "bounds", bottom-edge: "bounds")
      // Ein Bild muss in die Zeile passen; das Budget gehört dem Container.
      set image(height: c.image-height, fit: "contain")
      table-content
    }

  }

  if title != none {
    tablebox(title, sized, tone: tone, breakable: breakable, ..opts)
  } else if breakable == false {
    block(breakable: false, sized)
  } else {
    sized
  }
}
