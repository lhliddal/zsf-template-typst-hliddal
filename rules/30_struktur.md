---
name: 30_struktur
scope: chapters
purpose: Gliederung, Marker, Verweise, Farbe und Stichwortverzeichnis
---

## Dokumentanfang und Gliederung

Jede ZSF beginnt mit Titel und Autorenzeile. Arbeitsstände gehören in die
externe Dokumentation. Bis zum ersten Kapitel keine Status-, Hinweis- oder
Untertitelzeile einfügen.

Die Position des optionalen Registers wählt der Nutzer pro ZSF. In `main.typ`
steuert `index-position` die Ausgabe mit `make-index()` unter einem `front`-Titel.
`"front"` setzt es unmittelbar nach Titel und Autor, `"back"` nach den
Fachkapiteln vor dem Schlusswort und `"off"` blendet es aus. Ein optionales
Kapitel 0 für gemeinsame Grundlagen steht vor Kapitel 1 und bei vorderem
Register hinter diesem. Lokale Festlegungen haben Vorrang.

Fachkapitel mit wenigen einfachen Sätzen zu Thema und Zweck eröffnen.
Im Regelfall reichen Kapitel und Abschnitte. Unterabschnitte nur bei
echtem Bedarf. Fachlich bedingte Umbrüche vor die Überschrift setzen.

```typ
= Kapitel <ch:name>
== Abschnitt <sec:name>
=== Unterabschnitt
#front("Zeichen & Einheiten", short: "Z&E", anchor: <ze>)
#newcol()
```

Überschriften liefern PDF-Lesezeichen und Abschnittsnummern. `front` erzeugt
einen unnummerierten Titel. Sein `short` erscheint im Register und bei
Verweisen anstelle einer Nummer. Das Sprungziel direkt mit `anchor` übergeben.
Ein daneben platziertes Label kann noch zum vorigen Kapitel gehören.

Ein vorhandenes Schlusswort steht am Ende. Das Beispiel in
[99_closing.typ](../template/chapters/99_closing.typ) verwendet den ETH-blauen
Balken `#front("Schlusswort")` und `#panel(weight: "quiet")` mit Seitenstrich
auf Weiss. Englischer Titel ist «Closing Remarks».

## Satz und Farben

Direkt aufeinanderfolgende Titelbalken haben 1 pt Abstand. Das gilt auch für
den Dokumentkopf und eine direkt folgende betitelte Inhaltsbox. Leerraum
und unsichtbare Metadaten unterbrechen die Folge nicht. Fliesstext, Boxen
ohne Titelbalken und bewusste Umbrüche führen zu den normalen Abständen.
Das Package übernimmt die Abstände zentral.

`sense-breaks` beginnt einen neuen Satz auf einer neuen Zeile, sofern der Text
dadurch nicht höher wird, schwächer auch nach Doppelpunkt und Komma. Das gilt in
Absätzen, Notizen, Tabellenzellen und Listen. Verweispfeile bleiben beim Wort
davor, Wörter werden nur getrennt, wenn es eine Zeile spart. Umbrüche von Hand
mit `\` bleiben erhalten.

Der Absatzumbruch ist auch bei Flattersatz optimiert. `bind-units` hält
Zahlen und kurze Einheiten zusammen, etwa `10 m/s` und `20 °C`. Für einzelne
Sinn-Einheiten bindet `~`, `\-` erlaubt eine Trennung mit Bindestrich und
`#sym.zws` eine ohne. Bei häufigem Bedarf die Formulierung prüfen.

In der Standardpalette trägt das unnummerierte Vorder- und Schlussmaterial
Slot 0 in ETH-Blau. Kapitel rotieren über die übrigen 17 Farben. Die
Gliederung führt von gesättigten Kapitelbalken über hellere Abschnitte
zu dezent getönten Unterabschnitten. Die Farbe folgt der Kapitelnummer.
In Balken mit eigener Schriftfarbe übernehmen farbige Marker deren Kontrast.
Wenn die Zielfarbe wichtig ist, den Verweis in den Inhalt setzen.

## Marker und Verweise

| Aufruf | Bedeutung |
|---|---|
| `kw[…]` | Fachbegriff mit automatischem Registereintrag |
| `kw(index: false)[…]` | Fachbegriff ohne zusätzlichen Eintrag |
| `lbl[…]` | Neutrale Beschriftung, etwa «Eingabe» |
| `danger[…]` | Falle, direkt an der Stelle, an der der Fehler passiert |
| `target[$ … $]` | Zentrale Formel ([Auswahl](#schlüsselformeln)), streng ausgewählt; goldenes Feld um abgesetzte Formeln, im Fliesstext nur im Leuchtstift-Modus sichtbar |
| `cue[…]` | Erkennungsmerkmal in Plot oder Formel, höchstens eines pro Tabelle; Farbe nur im Leuchtstift-Modus |
| `concl[…]` | Folgerung mit ⇒ |
| `hl[…]` | Entscheidende Aussage einer Box, sparsam |
| `xref(<label>)` | Bevorzugter interner Verweis F-07, Pfeil und Nummer bleiben in der Farbe des Ziels zusammen |
| `sec-ref(<label>)` | Kompakte klickbare Nummer F-08 für lokale Übersichten |
| `script-ref(42)` | Skriptseite, nur bei fachlich erlaubten Quellenhinweisen |

`hl`, `target`, `danger` und `cue` nehmen einen Satz, eine ganze Formel oder im
Mathe-Modus einen Term. Sie gehören auf Satz, Zeile oder Term, nicht auf den
ganzen Kasten, und verschieben im Leuchtstift-Modus nichts.

## Schlüsselformeln

Gold heisst in jedem Kapitel dasselbe: zentrale Formel. Dazu gehören zwei Arten:

- **Grundformel:** Der Ansatz, die Definition oder die Reihe, worauf das Kapitel
  aufbaut, auch wenn man nichts direkt einsetzt. Sie steht oft gleich am Kapitelanfang.
- **Einsetzformel:** Die Zeile, die viele Aufgaben direkt brauchen.

Zuerst pro Kapitel die Grundformel suchen, dann die Einsetzformeln. Zwei Stufen:

- **Einzelne Formel:** `#target[$ … $]` um die Zeile, die zählt. Zusammengehörige
  Formeln, etwa Reihe und Gewicht, stehen in einem gemeinsamen Aufruf.
- **Ganze Box oder Tabelle:** `tone: "key"`, wenn der ganze Inhalt zählt, etwa Hin-
  und Rücktransformation. Darin kein zusätzliches `target`.

Richtwert: höchstens eine goldene Stelle pro Abschnitt, viele Abschnitte haben keine.
Herleitungen, Beispiele, Sonderfälle und Wiederholungen bleiben ohne Gold.

Ein präzises Ziel für eine Formel, Tabelle oder Grafik kann unmittelbar
vor dem Baustein stehen. `#metadata(none) <ref:calculation>` setzt den Anker.
`#xref(<ref:calculation>)` zeigt die Abschnittsnummer und springt zur Marke.

## Stichwortverzeichnis

Für die [Wahl von Suchbegriffen und Zielen](80_didaktik.md#suchwege-und-anwendung)
den Begriff direkt an der nützlichen Stelle markieren. `kw` liest auch
ausgezeichnete Begriffe wie `kw[Satz von *Taylor*]`. Mit `term` die gesuchte
Wortform oder bei Mathematik die lesbare Textform angeben.

```typ
#kw(term: "Zähler")[Zählers]
#kw(term: "C¹-Funktion")[$C^1$-Funktion]
#idx("Eigenwert", main: true)
#idx-see("EW", "Eigenwert")
#idx("Ω", sort: "Omega")
```

`idx` setzt eine unsichtbare Marke. Gleiche angezeigte Abschnittsnummern
zählen als eine Fundstelle. Die erste Marke des Abschnitts bestimmt den
PDF-Sprung. Bei genau einem Ziel ist die gesamte Registerzeile anklickbar.
Bei mehreren Zielen führt jede Nummer zur zugehörigen Marke.
Bei `idx-see` den gedruckten Namen eines direkt markierten Zielbegriffs
verwenden. Ist dessen Fundstelle eindeutig, führen auch Synonym und Zielbegriff
dorthin. `sort` steuert nur die Reihenfolge im Register.
Braucht eine Situation eine eigene Fundstelle, dort `idx` setzen.
Hat ein Begriff mehrere Fundstellen, markiert `main: true` die beste
(`#idx("Pol", main: true)`, `#kw(main: true)[Pol]`): einen Hub, ein Rezept oder
die Stelle, an der man mit dem Begriff rechnet. Sie steht zuerst, trägt die
Kapitelfarbe und als einzige die Druckseite (`index-pages`); die übrigen folgen
als blosse Abschnittsnummern. Ohne Markierung gilt die erste Fundstelle als
Hauptstelle; zwei Hauptstellen für denselben Begriff brechen den Build ab.
Eine einzige Fundstelle trägt ihre Seite ebenfalls, im Leuchtstift-Modus
aber keine Farbe: Die Farbe zeigt dort nur die Wahl unter mehreren Zielen.

Umlaute werden nach DIN 5007-1 eingeordnet. Reine Symbole ohne eigenen
Sortierschlüssel stehen vor dem Alphabet in der Gruppe «Symbole».
