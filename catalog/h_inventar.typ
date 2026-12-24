#import "@local/zsf:0.1.0": *
#import "@local/zsf:0.1.0" as api
#import "/src/config.typ": defaults
#import "tools.typ": nr, zweck, sprung

#newcol()
= Inventar <kat:inventar>

== Drei Arten von Eingriff <kat:arten>

#facts[#nr("H-00") · Was ändert sich?][
  - #item[Baustein][Wenn ein Baustein entfällt, brauchen ganze Blöcke einen passenden Ersatz.]
  - #item[Marker][Bei einer Änderung bleibt der Text erhalten. Prüfe auch Verweise und Registereinträge.]
  - #item[Regler][Neue Vorbelegungen wirken auf alle Aufrufe ohne eigene Angabe.]
]
#zweck[Suche den Namen im Modul. Die farbige ID führt zum Beispiel.]

// Typst liefert die öffentlichen Namen einschliesslich zsf und Sternimporten.
// Nur die Zuordnung zu den Quelldateien kommt aus den Importzeilen.
#let namen = dictionary(api).keys().filter(n => not n.starts-with("_")).sorted(key: lower)
#let importe = read("/lib.typ").matches(regex(`(?m)^#import "(src/[a-z-]+\.typ)"(?:: (.+))?`.text))
// Auch indirekt genutzte Module zählen, selbst wenn sie keine Namen exportieren.
#let dateien = {
  let pfade = ("lib.typ", ..importe.map(m => m.captures.first()).dedup())
  let i = 1
  while i < pfade.len() {
    for m in read("/" + pfade.at(i)).matches(regex(`(?m)^#import "([a-z-]+\.typ)"`.text)) {
      let p = "src/" + m.captures.first()
      if p not in pfade { pfade.push(p) }
    }
    i += 1
  }
  pfade
}
#let module = {
  let quelle = (:)
  for m in importe {
    let (pfad, liste) = m.captures
    if liste == none { continue }
    let exporte = if liste.trim() == "*" {
      import ("/" + pfad) as teil
      dictionary(teil).keys()
    } else {
      liste.split(",").map(n => n.split(" as ").last().trim())
    }
    for n in exporte { quelle.insert(n, pfad) }
  }
  let gruppen = (:)
  for n in namen {
    let pfad = quelle.at(n, default: "lib.typ")
    gruppen.insert(pfad, gruppen.at(pfad, default: ()) + (n,))
  }
  gruppen.pairs().sorted(key: p => -p.last().len())
}

== Namen und ihre Einträge <kat:namen>

#panel(weight: "quiet")[#nr("H-01") · Module][
  #raw(module.first().first()) liefert #module.first().last().len() der #namen.len() öffentlichen Namen. Das Inventar liest die Namen beim Bauen aus der Bibliothek.
]

#context {
  let eintraege = query(metadata).map(e => e.value).filter(v => type(v) == dictionary and "beispiel" in v)
  let beispiele = (:)
  for e in eintraege {
    for n in e.namen { beispiele.insert(n, e.beispiel) }
  }
  for (pfad, liste) in module {
    tabular(
      title: [#raw(pfad) · #liste.len()],
      cols: (1.5, 0.55),
      font: "dense", rows: "tight", colsep: "tight",
      [Name], [ID],
      ..liste.map(n => (raw(n), if n in beispiele { sprung(beispiele.at(n)) } else { [–] })).flatten(),
    )
  }
  zweck[#nr("H-02") · Ein Strich bezeichnet einen Namen ohne Beispiel.]

  let ohne = namen.filter(n => n not in beispiele)
  panel(tone: "neutral")[#nr("H-03") · Abdeckung][
    #eintraege.len() Einträge in A–H. Von #namen.len() öffentlichen Namen führen
    #(namen.len() - ohne.len()) zu einem Beispiel.
    #if ohne.len() > 0 [Ohne Beispiel bleiben #ohne.map(n => raw(n)).join(", ").]
  ]
}

== Stellschrauben <kat:schrauben>

#let wert(name, v) = {
  if type(v) == length and name != "size" {
    raw(str(calc.round(v.mm(), digits: 2)) + "mm")
  } else if type(v) == array {
    [#v.len() Farben]
  } else if type(v) == str {
    if v == "" { [leer] } else { v }
  } else {
    raw(repr(v))
  }
}

#tabular(
  title: [#nr("H-04") · #defaults.len() Argumente von `zsf(...)`],
  cols: (1.05, 1.45), font: "dense", rows: "tight", colsep: "tight",
  [Name], [Vorbelegung],
  ..defaults.pairs().map(((n, v)) => (raw(n), wert(n, v))).flatten(),
)
#zweck[Die Werte stammen aus `src/config.typ`. Pro Fach überschreibt `main.typ` nur die benötigten Einstellungen.]

== Bilanz <kat:bilanz>

#panel[#nr("H-05") · Umfang der Bibliothek][
  #let zeilen = dateien.map(p => read("/" + p).matches(regex("\n")).len()).sum()
  #namen.len() öffentliche Namen, #defaults.len() Stellschrauben und
  #zeilen Zeilen in `lib.typ` und den #(dateien.len() - 1) Modulen.
]
#zweck[Der LaTeX-Vorgänger umfasste 104 Namen und 5560 Zeilen.]

#front("Register", short: "Reg")
#zweck[#nr("H-06", "make-index") · Ein Ziel? Klicke auf die Zeile. Mehrere Ziele? Wähle die Nummer.]
#make-index()
