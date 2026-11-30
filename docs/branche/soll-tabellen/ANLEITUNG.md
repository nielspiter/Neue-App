# Anleitung: Soll-Tabelle einer App ausfüllen

Ziel (Auftrag des Inhabers Niels, 30.11.2026): je App eine Tabelle. Zeilen = Merkmale, geordnet nach Kategorie und
Unterkategorie. Spalten = die 3 bis 5 besten Apps der Nische (Deutschland, Europa, international; nur Top-Apps), dann
„Soll unsere App“ (Summe aller Stärken; bei Widerspruch begründete Auswahl), dann der Stand bei uns.

## Quellen (in dieser Reihenfolge, nichts neu im Netz suchen)

1. `docs/branche/funktionen/<App>.md`: Konkurrenten mit Sternen und Preisen, Funktionen mit Noten und Belegen, Design,
   Ärger-Liste, Zusatznutzen, Vorlagen-Blatt. Das ist die Hauptquelle für die Konkurrenz-Spalten.
2. `Apps/<App>/SOLL.md` (oder `docs/soll/<App>.md`): Soll, Vorlagen-Abdeckung, letzte Prüfer-Punktzahl und Befunde.
3. `docs/PREISE.md` für unseren Preis (fehlt die App dort: etwa 10 % unter dem nächsten Konkurrenten, als Vorschlag kennzeichnen).
4. Der Code: `Apps/<App>/Sources/`, `Apps/<App>/Tests/`, `Apps/<App>/APP.md`, `proxy/src/recipes/`. Der Stand jeder
   Zeile wird am Code geprüft (grep nach der Funktion), nicht aus dem Soll abgeschrieben.

## Regeln

- Datei: `docs/branche/soll-tabellen/daten/<App>.txt`, Format exakt wie `daten/GainPlate.txt`, `Wiederwert.txt`,
  `Rotstift.txt` (zuerst lesen). Beschreibung des Formats oben in `qa/soll_tabellen.py`.
- Genau 5 Konkurrenz-Spalten, wenn es fünf gute gibt, sonst 3 oder 4. Nur starke Apps. Mischung aus deutsch und international.
- Gibt es keinen direkten Konkurrenten: `@lage analog`, die nächstähnlichen Top-Apps nehmen (z. B. allgemeine App
  derselben Art) und im `@text` sagen, warum. Dann ist die Kategorie „Nischen-Zusatznutzen“ besonders wichtig.
- Kategorien in dieser Reihenfolge: Design und Optik · Usability · Technik, Tempo, Verlässlichkeit · Funktionsumfang
  (der Kern, am ausführlichsten, mit mehreren Unterkategorien) · Drumherum (Verlauf, Verwalten, Ziele, Erinnern, Teilen,
  Export) · Preis und Bezahlmodell (Unterkategorie „Preis“ mit den Zeilen „Preis im Monat“, „Preis im Jahr“ als freier
  Text; Unterkategorie „Fairness“) · gegebenenfalls Schutz · Nischen-Zusatznutzen (das rechtfertigt die Spezialisierung).
- 40 bis 60 Zeilen je App. Jede Funktion, die irgendein Konkurrent der Tabelle hat, bekommt eine Zeile, auch wenn wir
  sie nicht haben und nie geplant haben.
- Zelle je Konkurrent: `3` vorbildlich, `2` vorhanden, `1` schwach oder von Nutzern beklagt, `0` fehlt nachweislich,
  `?` kein Beleg. Dahinter höchstens sechs Wörter Notiz. Nichts erfinden: ohne Beleg in den Quellen steht `?`.
  Allgemein bekannte Tatsachen über sehr große Apps sind erlaubt, wenn du dir sicher bist.
- Soll-Spalte: kurz, konkret, in Niels' Sprache (einfaches Deutsch, keine Fachwörter, keine englischen Begriffe).
- Status: `u` umgesetzt (im Code vorhanden und laut Prüfer oder Test belegt) · `g` gebaut, aber nur am echten iPhone
  prüfbar und dort ungeprüft (Widget, Health, Übergabe an andere Apps, Schwärzen, Preise bei Apple) · `y` teilweise oder
  in Arbeit · `o` im Soll geplant, nicht gebaut · `r` nirgends geplant (weder in SOLL.md noch in funktionen/<App>.md als
  „übernehmen“ oder „später“) · `x` bewusst weggelassen, mit Grund in der Soll-Spalte („Bewusst nicht: …“).
  Im Zweifel die schlechtere Stufe. Genauigkeit der KI ist bis zur Modellwahl höchstens `y`.
- Bemerkung (letztes Feld): bei g, y, o, r ein kurzer Satz, was fehlt.
- Kein senkrechter Strich `|` innerhalb eines Feldes. Anführungszeichen deutsch („…“).
- `@widerspruch`: 2 bis 4 Zeilen, wo sich Stärken der Konkurrenten ausschließen und wie gewählt wurde.
- `@punkte`: letzte geprüfte Punktzahl aus SOLL.md mit Datum, sonst „noch keine“.
- Zusammengelegte Apps: Verkaufsklar und Kaufradar stecken in Wiederwert, Möbelwert in Fundwert.

## Prüfen

`python3 -c "import sys; sys.path.insert(0,'qa'); import soll_tabellen as s; a=s.parse(s.DATA/'<App>.txt'); print(s.counts(a))"`
muss ohne Fehler laufen. Kein git, keine anderen Dateien ändern, `qa/soll_tabellen.py` nicht als Ganzes starten.
