---
name: 30_struktur
scope: chapters
purpose: Überschriften, Marker, Verweise, Farbe, Register
---

## Gliederung sind normale Überschriften

Fachkapitel mit einem kurzen, einfachen Zweckeinstieg eröffnen: Worum geht
es und wozu wird es verwendet? Wenige passende Sätze genügen; keine
historische Einleitung oder wiederholte Inhaltsliste.

Direkt aufeinanderfolgende Titelbalken haben 1 pt Abstand, unabhängig von
Grundschrift und Dichte. Leerraum und unsichtbare Metadaten unterbrechen die
Titelfolge nicht; auch der Dokumentkopf gehört dazu, wenn ein Titel folgt.
Eine direkt folgende Inhaltsbox mit Titelbalken erhält ebenfalls 1 pt Abstand.
Fliesstext, Boxen ohne Titelbalken und explizite Umbrüche unterbrechen die Folge;
hier gelten die normalen Strukturabstände. Die Erkennung
liegt zentral im Package; keine lokalen Abstandskorrekturen in Kapiteln.

**Dokumentanfang — business-fact:** Jede ZSF beginnt mit dem Dokumenttitel und der Autorenzeile. Das Stichwortverzeichnis ist optional und abschaltbar; seine Position vorne oder hinten wird pro ZSF nach Wunsch gewählt.
Zwischen Dokumenttitel samt Autorenzeile
und dem ersten Kapiteltitel steht in keiner Fach-ZSF eine zusätzliche Status-,
Hinweis- oder Untertitelzeile wie „Arbeitsfassung“. Arbeitsstände gehören in
die externe Arbeitsdokumentation.

Eine sinnvolle gemeinsame Übersicht oder allgemeine Grundlage vor den
Fachkapiteln gehört in **Kapitel 0**, wenn sie keinem Fachkapitel zugehört
und vorne gebraucht wird. Bei einem vorne gewählten Index ist die Reihenfolge
Titel/Autor → Index → Kapitel 0 → Kapitel 1; vor dem Index steht keine
zusätzliche Übersicht. Kapitel 0 ist kein Pflichtkapitel und ersetzt keine
ausdrücklich anders gewählte Indexposition.

```typ
= Kapitel <ch:name>          // Balken in der Kapitelfarbe, auto-nummeriert
== Abschnitt <sec:name>      // getönter Balken
=== Unterabschnitt           // Akzentkante, nur bei echter fachlicher Tiefe
#front("Zeichen & Einheiten", short: "Z&E")   // unnummeriert, Slot 0
#newcol()                    // bewusster Spaltenumbruch, vor die Überschrift
```

Kapitel bringen dadurch Gliederung, PDF-Lesezeichen und die Registernummern
von selbst mit.

**Zahl und Einheit binden von selbst.** `10 m/s`, `95 %`, `20 °C` bleiben in
einer Zeile, ohne dass im Kapitel etwas steht (`bind-units`). Gebunden wird
nur ein Kürzel aus höchstens drei Buchstaben — `3 Fälle` bricht weiterhin
normal, sonst entstünden in einer 50 mm schmalen Spalte überlange Zeilen.

Das Template verwendet `par(linebreaks: "optimized")` auch im Flattersatz:
Typst plant die Zeilen eines Absatzes gemeinsam. Deutsche Silbentrennung,
nativer Schutz gegen einzelne Absatzzeilen am Spaltenwechsel und der
Formelschutz bleiben aktiv. Keine pauschal erzwungenen Umbrüche oder
zusätzlichen Wortbindungs-Regeln; kurze Sinn-Einheiten bei Bedarf mit `~` binden.

Für den Rest ist der Umbruch **native Typst-Syntax**, kein Makro:
`Donau\-dampf\-schiff` gibt eine Trennstelle vor, `#sym.zws` erlaubt eine,
`~` bindet von Hand. Sparsam — häufen sie sich, ist der Text zu lang für die
Spalte.

Ein Front-Kapitel wird über **`anchor`** verweisbar: `#front("Zeichen &
Einheiten", short: "Z&E", anchor: <ze>)`. Ein Label daneben hinge an der Marke
**vor** der Überschrift, und `xref` läse dort die Nummer des vorhergehenden
Kapitels ab — falsch, ohne Meldung. Register und Verweis zeigen das Kurzlabel.

`short:` bei `front` ist der Kurz-Wegweiser, der im Register an der Stelle
einer Abschnittsnummer erscheint — ein Front-Kapitel hat keine.

## Schlusswort

Ein vorhandenes Schlusswort steht am Dokumentende. Es beginnt ohne Nummer mit
dem ETH-blauen Balken und weisser Schrift (`#front("Schlusswort")`, bei
englischen ZSF «Closing Remarks»). Den Text setzt `#panel(weight: "quiet")`
auf Weiss mit einem ETH-blauen Seitenstrich. Das vollständige Beispiel steht in
`template/chapters/99_closing.typ`.

## Kapitelfarbe

18 Slots. Slot 0 gehört dem Front-Matter (ETH-Blau), nummerierte Kapitel
rotieren über die übrigen 17.

Die drei Gliederungsebenen sind verschieden laut: Kapitel gesättigt mit weisser
Schrift, Abschnitt aufgehellt mit weisser Schrift, Unterabschnitt nur getönt mit
dunkler. Jede Stufe hat über alle 18 Slots hinweg dieselbe Helligkeit und damit
denselben Kontrast — im Katalog nachgeschlagen unter »Palette«. Die Farbe wird aus dem Überschriften-Zähler
**abgeleitet** und ist kein Zustand — sie kann an keiner Stelle veralten.
Kapitelfarben nie hart schreiben; die Töne holen sie sich selbst.

## Inline-Marker

| Marker | Wofür |
|---|---|
| `kw[…]` | Fachbegriff, primärer Scan-Anker — **landet automatisch im Register** |
| `lbl[…]` | neutrale Beschriftung ohne Fachbegriff-Semantik, kein Registereintrag |
| `danger[…]` | Inline-Pille für eine kurze Warnung innerhalb einer Box |
| `concl[…]` | leitet eine Folgerung ein (⇒) |
| `hl[…]` | die prüfungskritischste Aussage einer Box, sparsam |

`kw` und `lbl` sehen gleich aus und unterscheiden sich allein in der Bedeutung.
Nach der Bedeutung wählen, nicht nach dem Aussehen. `kw(index: false)[…]` ist
der Fachbegriff, der ausnahmsweise nicht ins Register soll.

Die Registerform liest `kw` aus dem Begriff — auch aus einem ausgezeichneten
(`kw[Satz von *Taylor*]`). Steckt eine Formel darin, ist sie nicht lesbar und
der Build bricht ab: dann `kw(term: "C¹-Funktion")[$C^1$-Funktion]`.

**Inline-Betonung trägt keine Farbe.** Farbe ist für drei Dinge reserviert:
Kapitel-Identität auf Flächen, den Wegweiser zum Ziel eines Verweises, und die
Zuordnung in Formeln.

## Verweise & Doppelkodierung

`xref(<label>)` springt mit Pfeil und in der Farbe des Zielkapitels — einsetzen,
wenn der Sprung in der Prüfung Suchzeit spart. `sec-ref(<label>)` ist die
kompakte Zielnummer für lokale Übersichten. `script-ref(42)` verweist auf die
Skript-Seite. Ein Verweis ins Leere bricht den Build.

**Persönliche Präferenz — business-fact:** Für interne Verweise bevorzugt
Loris F-07 (`xref`). Für einen Sprung zu einer konkreten Formel, Tabelle
oder Grafik innerhalb eines Abschnitts steht ein nativer Anker wie
`#metadata(none) <ref:calculation>` direkt vor dem Baustein.
`xref(<ref:calculation>)` zeigt die Abschnittsnummer und springt zum Anker.

**Neuro-Didaktische Doppelkodierung (Farbe vor Zahl):** Unter Prüfungsstress
sinkt die sequentielle Lesekapazität. Das periphere Sehen erfasst Farben und
Formen in Millisekunden vor Ziffern:
- **Redundante Wegweiser:** `xref` paart immer die Farbe des Zielkapitels mit der
  Abschnittsnummer. Das Auge erkennt das Themenfeld sofort aus dem Augenwinkel.
- **Grössenfarben (`quantity`):** Eine Fachgrösse behält dokumentweit dieselbe Tinte
  (z. B. Geschwindigkeit immer Türkis). Substitutionsschritte werden sofort scanbar.
- **Lautstärke-Differenzierung:** Kapitel gesättigt, Abschnitte hell, Unterabschnitte
  dezent — hierarchische Orientierung ohne Farb-Wildwuchs im Fliesstext.

## Der Ink-Vertrag

Ein farbtragender Marker auf einer Fläche, die ihre eigene Textfarbe setzt,
erbt deren Kontrastfarbe automatisch und bleibt lesbar. Das ist keine gepflegte
Liste von Flächen, sondern eine Ableitung — wer eine neue gefärbte Fläche baut,
muss dafür nichts tun.

Die eine Folgerung fürs Schreiben: Ein `xref` im Titel eines Balkens ist erlaubt
und lesbar, verliert dort aber seine Wegweiser-Farbe. Wo die Farbe die
eigentliche Information ist, gehört der Verweis in den Boxinhalt.

## Register

Ein Eintrag zeigt auf die **Abschnittsnummer** in der Farbe des Zielkapitels;
bei genau einer Fundstelle zusätzlich auf die Druckseite.

```typ
#kw[Stetigkeit]                         // markiert und indexiert zugleich
#idx("Lemma von Zorn")                  // unsichtbarer Eintrag
#idx-see("EW", "Eigenwert")             // »EW, siehe Eigenwert 5.3«
#idx("Ω", sort: "Omega")                // anders einsortiert, gleich angezeigt
#kw(term: "Zähler")[Zählers]            // anders angezeigt: die Lemmaform
```

Ausgegeben wird das optionale Register mit `make-index()` unter einem `front`-Kapitel.
`index-position` in `main.typ` wählt `"front"` (nach Titel und Autorenzeile),
`"back"` (nach den Fachkapiteln, vor dem Schlusswort) oder `"off"` (aus).

Ein `idx-see` trägt die Nummer seines Ziels mit — der Sprung bleibt einer.
Umlaute brauchen keinen Sortkey: Sortiert wird nach DIN 5007-1 (ä wie a,
ß wie ss). Begriffe ohne Buchstaben (`Ω`, `∇`) stehen als Gruppe **Symbole**
vor dem Alphabet. Zweimal derselbe Abschnitt zählt als eine Fundstelle.

**Was hineingehört:** ein Name, den jemand gezielt ansteuert — eine benannte
Grösse, ein Gesetz, eine Regel, ein Verfahren, ein Objekt. An dem *einen* Ort,
wo es definiert oder anwendbar ist, nicht bei jeder Erwähnung. Massstab ist
Auffindbarkeit unter Zeitdruck, nicht Vollständigkeit.

**Der grösste Hebel** ist das Treffen der Wörter, die jemand tatsächlich sucht:
Abkürzungen (`idx-see("DGL", "Differentialgleichung")`), Eponyme in beide
Richtungen, Einheiten und Symbole auf den Sachbegriff, die Nominalform zu einem
nur adjektivisch erwähnten Konzept, typische »wie mache ich X«-Suchen.

`kw` nur auf **Begriffe** anwenden, nie auf ganze Sätze — sonst landet der Satz
als Registereintrag.
