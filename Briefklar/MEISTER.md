# Briefklar, Meisterentwurf (25.12.2026)

**Das kann nur Briefklar:** Es nimmt den einen Satz im Amtsbrief, auf den es ankommt, und macht daraus eine Ansage mit Datum.
**Gegenstand:** der Strich eines Textmarkers. Er beginnt auf dem Satz im Brief, läuft in einem Zug um die Kurve und kommt breit als „Bis 24. Dezember“ wieder an.
**Eine Bedeutung:** Gelb heißt „bis wann“, sonst nichts. Kein Gelb für den offenen Reiter, Abzeichen, Knöpfe.
**Abgrenzung zu Folenda:** Folenda zeigt Papiere (Blatt, Mappen, violette Klammern, dünne Ziffern). Briefklar zeigt Sätze: kein Blatt, keine Vorschaubilder, keine Mappen. Die Post steht als Klartext da.

## Skizzen und Wahl (skizzen/skizze.png)
Start A (amtlicher Satz mit Kehre) gegen Start B (Post als Sätze): B. Täglich zählt die Ansage, nicht das Zitat, und die Kehre bleibt dem Ergebnis vorbehalten.
Ergebnis A (Strich vom Brief zum Datum) gegen B (Zeile für Zeile übersetzt): A. B liest sich doppelt, hat keinen großen Moment und braucht eine zeilengenaue Übersetzung, die die Auswertung heute nicht liefert.

## Ein Satz je Seite
01 Einstieg: Aus Amtsdeutsch wird „bis wann“. · 02 Start: Am Freitag um 10:30 Uhr zum Termin gehen. · 03 Ankunftstag: Vom Tag der Ankunft an läuft die Frist, genau diese Tage. · 04 Ergebnis: Dieser Satz heißt: bis 24. Dezember 412 € zahlen. · 05 Briefe: Alle Briefe, der nächste zuerst. · 06 Bezahlseite: Das bekommst du bei jedem weiteren Brief. · 07 Start in größter Schrift, 08 dunkel. · Zusatz 09 Profil: So klingt die Erklärung in deiner Sprache. · 10 In einfachen Worten: Was drinsteht, was sonst passiert, was zu tun ist.

## Maße
Rand 20. Schrift Overpass Regular und Bold (liegt in der App). Amtlicher Wortlaut immer in einer anderen Schrift (Liberation Sans, in der App Helvetica), damit man sieht, wer spricht.
Ansage Start 40/56, Ergebnis 40, Titel 32/40, Zeilen 24/36, Text 17/24, klein 14–15. Unter 14 nichts (nur Leiste 12).
Strich: Schrift × 1,35 hoch, Ende um 9 % der Höhe schräg, Kante höchstens 0,85 pt unruhig (feste Sinusfolge, kein Zufall). Freie Striche beginnen links außerhalb des Bildes und enden 12 bis 30 pt hinter dem Wort.
Kehre Ergebnis: Breite 12 → 68 pt, Radius halber Abstand der Zeilen, rechts 13 pt Rand. Folgt zuerst der Neigung der letzten Zeile im Foto, erst danach waagerecht.
Knopf 56 hoch, Pille. Runder Kopfknopf 44. „Foto“ in der Leiste 104 × 48.

## Farben
Hell: Grund #FFFFFF, Tinte #14171C, Neben #5A616B, Linie #E6E8EC, Fläche #F3F4F6. Dunkel: #0E1013, #F4F5F7, #A6ADB8, #262A31, #1D2026.
Marker #FFE94A in beiden, Schrift darauf immer #14171C.
Postblau und Orange entfallen. Überfällige Fristen: Tinte und Wort „seit 2 Tagen vorbei“, kein Rot.
Offen fürs STILREGISTER: Briefklar hat dort keinen Eintrag. Gelb führt schon VentoMap (#FFC700), Margino hat Marker-Gelb (#FFE45C) unter Fehlern. Vorschlag: „Briefklar, Markergelb #FFE94A, nur Frist, immer als Strich“. Entscheiden, bevor gebaut wird.

## Bewegung
Ergebnis: Der Strich zeichnet sich in 0,9 s vom Satz zum Datum (Fläche entlang der Mittellinie aufdecken), Datum erscheint, wenn er ankommt, leichter Impuls.
Ankunftstag: anderer Tag angetippt, Striche laufen Zeile für Zeile neu, je 0,08 s versetzt.
Erledigt: Strich zieht sich nach links aus dem Bild zurück, die Zeile wandert zu „Erledigt“.
Bewegung reduziert: alles sofort da.

## Änderungen im Code (Apps/Briefklar/Sources)
- `Palette.swift`: Farben oben; `Perforation`, gepunktete Linie und Schreibtisch-Grau raus, dafür 1-pt-Linie nur zwischen Zeilen.
- Neu `Views/Marker.swift`: `MarkerStroke: Shape` aus Mittellinie mit Breite je Punkt. Rechenweg in `quelle/lib.js`: `strich`, `kehre`, `weg`.
- `Views/Paper.swift`, `TornPaper`, `Stub`, `SketchSheet`, `StubPointer`: entfallen, auch in `BadgeSlip`, `EmptyText`, `notRecognised`, Begrüßung.
- `Views/LetterHero.swift`: Foto ohne Blatt. Papier auf Weiß heben (`CIDocumentEnhancer`, vorher `CIPerspectiveCorrection`), Ausschnitt endet nach der letzten Zeile der Fundstelle. Misslingt das oder ist es dunkel: Foto unverändert mit Radius 16. Fundstelle fehlt: kein Strich, nur Wortlaut mit `quote.notFound`.
- `Views/LetterPage.swift`: Ankunftstag, weitere Frist und einfache Worte werden drei Zeilen und führen auf eigene Seiten (03, 10). Betrugswarnung `ScamBlock` bleibt über allem. Beträge und Nummern, schwierige Wörter, Vorlesen, Rückfragen und Beratungsstellen folgen auf Seite 10 unterhalb.
- `Views/HomeView.swift`: Ansage aus Datum + Handlung + Absender. Bis 6 Tage Wochentag (neuer Text `hero.weekday`), sonst Datum. Ohne Handlung `action.*` kleingeschrieben.
- `Views/OtherViews.swift`: Briefe ohne Umschalter, „Erledigt“ darunter. Suche hinter der Lupe. Löschen per Wischen bleibt. Profil bekommt den Beispielsatz, er wechselt mit der Erklärsprache.
- `Views/RootView.swift` (`BarShell`): Symbole und Wort, offener Reiter fett statt gelb, „Foto“ als beschriftete Pille auf jeder Seite.
- Bezahlseite: das Beispiel ist neu, der Kern (`paywall: .calm`) braucht dafür einen Platz für eine eigene Ansicht über den Preisen. Ohne Kern-Änderung nicht baubar.
- Neue Texte in 8 Sprachen nötig: „Deine Post“, „Angekommen am …?“, „Davon hängt die Frist ab.“, „Einspruch auch bis …“, „So erklären wir dir Briefe“, „Was drinsteht und was du tun kannst“, „Foto“, Text des Bezahl-Beispiels.

## Fachlich unverändert
Rechnung, 4-Tage-Regel, Feiertage, „geschätzt“ bis zur Bestätigung, Hinweis mit Stand, keine Rechtsberatung, Wortlaut des Briefs. Der Kalender auf 03 markiert ab dem Tag nach der Ankunft (25.11.) bis zum Fristende. Unbestätigt steht auch auf Start und in der Liste „geschätzt“ beim Absender; die Bilder 02, 05, 07, 08 zeigen den Stand nach „Datum stimmt“. Fällt das Ende auf ein Wochenende, läuft der Strich bis zum verschobenen Tag und der Satz `calc.moved` steht darunter.
Beispiel: heute 30.11.2026, Bescheid vom 20.11., Ankunft 24.11., Ende Do 24.12. (in Deutschland kein Feiertag).

## Fehler aus note.md
- Linie beginnt eine Zeile über der Markierung (`LetterHero.connector`, nimmt `quads.first.topLeft`): Linie entfällt, der Strich setzt an der letzten Zeile an (`quads.max(maxY)`).
- Lochkante überdeckt die letzte Briefzeile (`TornPaper`): entfällt, Ausschnitt endet im Zeilenabstand.
- Graue, formularhafte Hülle: entfällt ganz, eine Form (Strich) und eine Knopfform (Pille).

## Noch schwach, Bauaufträge
- **Foto fehlt:** `demo-scan.jpg` ist am Rechner erzeugt, kein Foto. Gebraucht: der Beispielbrief gedruckt auf 80-g-Papier, zweimal gefaltet, auf hellem Holztisch, Tageslicht von links, iPhone senkrecht darüber, ganze Seite, 3024 × 4032. Danach Aufhellung und Strich daran prüfen, besonders am Falz.
- Kamera-Seite nicht gezeichnet (gehört dem Kern, braucht dieses Foto).
- Briefzeilen im Ergebnis sind klein (etwa 10 pt). Antippen öffnet die Seite groß, der Wortlaut steht auf 10 noch einmal in lesbarer Größe.
- Lange Handlungen aus der Auswertung können auf Start vier Zeilen füllen: höchstens drei, sonst `action.*` nehmen.
- Arabisch und Persisch: Erklärtext von rechts nach links, der Strich bleibt, weil der Brief deutsch ist. Am Gerät prüfen.
