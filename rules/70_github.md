---
name: 70_github
scope: project
purpose: Git, Publikationsgrenzen und PDF-Identität
---

## Repository und Veröffentlichung

Vor Initialisierung, Commit, Push, Anlage eines Remotes oder Veröffentlichung im
Sammelordner `ZSF_NEW_REPO_CHECKLIST.md`, `ZSF_PUBLIC_REPO_SYSTEM.md` und
`ZSF_SYSTEM_BETRIEBSDOKUMENTATION.md` vollständig lesen. Aktuelle
Betriebsangaben und die Typst-Vorgaben haben Vorrang vor historischen Beispielen.
Vor Commit und Push im Fach die dortigen Prüfungen einschliesslich der Fachhistorie,
des frischen lokalen Clones und der PDF-Kontrolle ausführen. Lokale Regeln,
Originale und Tests bleiben auch bei privaten Fächern aus der Historie.

Autor und Committer verwenden ausschliesslich die menschliche Git-Identität
des Eigentümers. In Commit-Nachrichten weder `Co-Authored-By` noch Modellnamen,
Tool-Signaturen oder sonstige KI-Attribution verwenden. Push nur bei
ausdrücklichem Auftrag in derselben Nachricht.

## PDF-Identität

Das Fach-Repo heisst `eth-<fach>-zsf-<semester>-hliddal`, die PDF
`<fach>_<semester>_hliddal.pdf`. Semester in der Form `fsYYYY` oder `hsYYYY`,
Release-Tags als `vMAJOR.MINOR.PATCH`.

`PDF_BASENAME` im Makefile steuert den Dateinamen. `zsf(...)` in `main.typ`
setzt Titel, Autor und Kennungen mit den Build-Eingaben. Die Identitätsprüfung
beibehalten. Im Template nutzt sie `tests/identity.sh`, im eigenständigen
Fach die lokale Makefile-Regel.
