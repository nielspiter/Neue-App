# Leitstand: eine Seite für alle Projekte, gleich in beiden Zugängen

**Wunsch des Inhabers (28.12.2026):** ein Leitstand über alles, was beide Zugänge steuern, in beiden sichtbar und gleich aufgebaut. Er zeigt zu jedem Softwareprojekt das aktuelle Aussehen und wird regelmäßig von selbst erneuert.

## Wo er liegt
Claude-Seiten sind privat und nur im eigenen Konto zu öffnen. Deshalb hat jeder Zugang seine eigene Seite, beide aus **diesen** Dateien. Links stehen in `../UEBERGABE_ZUGAENGE.md`, Abschnitt „Leitstand“.

## Dateien
- `vorlage.html` – die Seite (Texte, Zeitplan, Aussehen). Änderungen nur hier, nie nur in der fertigen Seite.
- `daten.json` – Stand je App: `st` (fertig, pruef, rot, wartet, aktiv), `lage` Kurzsatz, `er` erreicht, `fo` Funktion offen, `de` Design, `note`+`na` Noten und Herkunft (b = drei blinde Prüfer, e = einer, v = vor dem Umbau), `te` Tests, `ph` Fotos, `zt` geschätzt fertig, `w` fünf Schritte (Funktion, Tests, Fotos, Design, Testversion).
- `vorteile.json` – Schwächen der Marktführer, Platz 2 und 3, eigene Vorteile, Weggelassenes je App; Quelle für `../design-elemente/VORTEILE.md`. Beide baut `../werkzeuge/wettbewerb/bau.py`. Ist ein Vorteil gebaut und geprüft: `stand` auf „vorhanden“ setzen.
- `ansichten.json` – Titelbild je App (macht `bilder.py`).
- `bilder.py` – holt den neuesten Fotosatz je App und baut die Seite.
- `weitere.json` – die übrigen Softwareprojekte. **Nicht hier ablegen** (Repo ist öffentlich): Inhalt steht in Drive „Zentrale/05 Weitere Softwareprojekte“, Format `[{"name":"…","stand":"…","bilder":"Link oder leer"}]`.

## Reihenfolge (Wunsch des Inhabers, 28.12.2026)
Kacheln, Bilder und Liste stehen vom besten zum schwächsten Design. Die Seite sortiert selbst nach `note`: Durchschnitt der fünf Noten, dann schwächste Einzelnote, dann Name; ohne Note zuletzt. Darum bei jeder neuen Zeile „Design blind, Mitte“ in ABLAUF.md sofort `note` und `na` nachziehen. Nicht nach Nummer umsortieren.

## Erneuern (täglich, und nach jeder größeren Design-Änderung)
1. `git fetch origin '+refs/heads/claude/*:refs/remotes/origin/claude/*'`, diesen Zweig auschecken.
2. Seit dem letzten Commit in diesem Ordner geänderte Zeilen in `../pruefung-apps/ABLAUF.md` lesen und **nur diese Apps** in `daten.json` nachziehen. In `vorlage.html` Stand-Zeile, Überschrift, Zeitplan und Zahlen anpassen. Nur Belegtes; Schätzungen als Schätzung. Sie-Form, einfach, keine Fachwörter.
3. `weitere.json` aus der neuesten Drive-Datei „05 Weitere Softwareprojekte“ in den Zielordner legen.
4. `python3 koordination/leitstand/bilder.py <Zielordner>` (erstes Mal in einem Zugang: `--alles`).
5. Kurz im Browser prüfen (390 und 1200 Punkte breit, keine Fehler).
6. Mit `publish_files` hochladen: beim ersten Mal ohne `slug` (neue private Seite), danach mit `declare_capabilities` einmalig `{"db":{"rules":[{"path":"antworten","read":"owner","write":"owner"}]}}` setzen und den Link in `../UEBERGABE_ZUGAENGE.md` eintragen, sonst mit `slug` und der aktuellen `base_version` und nur den ausgegebenen Dateien. Die Sammlung `antworten` nie löschen.
7. **Meinungen zu den Vorschlägen (Inhaber, 28.12.):** Dokumente `vs-<app>-<Zeile>` und `vs-<app>-app` in `antworten` mit `urteil` (passt, anders, nicht), `text`, `vorschlag`. Zu Beginn jeder Runde lesen; Zeilen in `soll` nie umsortieren, nur anhängen. „anders“: Vorschlag ändern, seinen Wortlaut als `inhaber` {datum, zu, text} in die Zeile; ein geänderter Text fragt von selbst neu. „nicht“: nicht bauen, nach `weglassen`. Ohne Antwort weiterarbeiten wie bisher, aber eine Ablehnung geht immer vor. Gilt nur für die genannte App.
7. Antworten des Inhabers aus `antworten` in `../WUENSCHE_INHABER.md` übertragen (Privates nach Drive).
8. Diesen Ordner mit `[skip ci]` hochladen. Neues Aussehen einer App immer als Fotos nach `docs/screenshots/<Ordner>-…` auf ihrem Zweig, dann erscheint es von selbst.

Gibt es nichts Neues: nichts hochladen, still beenden.
Sicht nach außen: Die Seite nie öffentlich teilen.

`vergleich.json`: Tabelle „Unsere Apps gegen die Konkurrenz“ (Abschnitt `#vergleich`, Wunsch des Inhabers: muss im Leitstand bleiben). Je App Noten wir/Marktführer nach elf Kriterien (`K`, `n`), gezählte Funktionen (`m`), Lücken, Plan. Die Einzelheiten beim Antippen (Stand, Vor- und Nachteile der Top 3, Soll-Zeilen) kommen aus `vorteile.json` (`stand`, `kern`, `m_plus`, `schwaechen`, `p2`, `p3`, `soll`, `lernen`, `offen`). Nach jeder neuen Bewertung mit `design-elemente/SOLL_IST.md` gleichziehen.
