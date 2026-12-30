# Soll-Konzept: Kartenwert

## Spitzenplan (30.12.2026)

**Hauptsache:** Eine Karte fotografieren und wissen, welche Ausgabe es ist, was sie laut belegter Quelle kostet und wo sie in der Sammlung steckt.

| Seite | Zweck | Hauptaktion | Wohin danach |
| --- | --- | --- | --- |
| Start | was die Sammlung wert ist, eigene Stücke nach Betrag | Foto (Mitte der Leiste) | ein Vorschlag: bestätigen, Preis nachtragen, schützen oder auffrischen |
| Ergebnis | Ausgabe, Preis mit Quelle, Zustand; alles noch änderbar | In die Sammlung | Tasche im Ordner, nächste Karte |
| Ausgabe klären | eine Frage nach einem sichtbaren Merkmal | Diese Ausgabe nehmen | Ergebnis mit Preis |
| Karte | alles zu einem Stück | Karte verkaufen, bei Auffälligkeit zuerst prüfen | Nahansicht, Inserat |
| Sammlung | Ordnerseiten mit Lücken, Liste, Münzen | Karte öffnen | Karte |
| Wert | Summe und Veränderung | Karte öffnen | Kaufpreise, Verkaufsliste, Abzeichen |
| Profil | Abo, Kosten, Daten | keine | Unterseiten |

**Signaturmoment:** Die Karte dreht sich um und fällt danach in ihre Tasche im Ordner, zwischen die eigenen Nachbarn und Lücken.
✓ Geschärft: zusammen unter einer Sekunde (vorher über zwei), spürbar genau beim Ankommen; die Knöpfe gehen sofort. Mit „Bewegung reduzieren“ steht sie gleich da.

**Verstöße und Abhilfe**
- ✓ Angaben geändert, während die erste Preisabfrage lief: Die Seite blieb bei „noch nicht abgerufen“. Jetzt fragt sie gleich mit den neuen Angaben.
- ✓ Abgelegte Karte geändert, während das Ergebnis noch wartete: Der Preis der alten Ausgabe konnte an der Karte landen. Jetzt nicht mehr.
- ✓ Entfernen fragte nach und war endgültig. Jetzt ohne Frage, zehn Sekunden „Rückgängig“ (mit VoiceOver bis zum Schließen), samt Fotos und Preisen.
- ✓ Angaben, Münzpreis und Randmaß gingen beim Schließen still verloren. Jetzt fragt „Änderungen verwerfen?“, Wischen schließt nicht.
- ✓ Ein unlesbarer Betrag verschwand still. Jetzt bleibt er stehen, darunter steht, was zu tun ist.
- ✓ Ohne Verbindung gab es keinen Weg auf der Seite. Jetzt „Nochmal versuchen“ direkt beim Grund.
- ✓ „Keine Verbindung“ und „Datei nicht erstellt“ in der Sammlung verschwanden nach drei Sekunden. Jetzt bleiben sie bis zum Schließen.
- Bewusst gelassen: Ein ungespeichertes Ergebnis und „Alle Daten löschen“ fragen weiter nach, denn das ist endgültig.

**Mögliche Probleme**
| Was | Vorbeugung | Wie prüfen |
| --- | --- | --- |
| Falsche Ausgabe, falscher Preis | Preis nur bei genauer Übereinstimmung, sonst Frage oder „Preis unbekannt“ | verdeckte Fotos echter Karten, noch nicht gemessen |
| Preis-Datenbank fällt aus | eigener Preis, Weg zu verkauften Karten, nochmal versuchen | Flugmodus während der Abfrage |
| KI fällt aus | Fehler des Kerns, Foto bleibt; „Preis ohne Foto nachsehen“ geht weiter | Flugmodus beim Auswerten |
| Daten weg | nur auf dem iPhone; Tabelle als Sicherung der Angaben | Entfernen und Rückgängig, App neu starten |
| Neues Feld fehlt bei Rückgängig | `init(copying:)` und Test `testRemovedCardComesBackComplete` | Test |
| Apple-Prüfung | keine Marken in Bildern, Preise gratis zugänglich, Abo mit Tag und Betrag | STORE.md vor dem Einreichen lesen |
| Recht | Nutzung der Preisdaten, Markennamen | siehe unten |

**Am Gerät prüfen:** Gefühl beim Einordnen; Leiste „Rückgängig“ auf dem SE, in größter Schrift und nach dem Entfernen aus dem Blatt „ohne Preis“;
„Änderungen verwerfen?“ beim Wischen; sehr schnelles Tippen auf „In die Sammlung“.

**Nur Niels:** Erlaubnis für die Preisdaten von TCGdex und YGOPRODeck, Spielnamen im Text, Marke „Valtago“, Preise des Abos, Testfotos echter Karten.

> **Stand 24.12.2026 (gilt vor allem Älteren in dieser Datei):** Die Punkte mit „Spanne“, „KI-Schätzung“ und „Kleinkram“ sind überholt.
> Preise gibt es nur noch als Marktpreis mit Quelle, Datum und Link oder als eigene Eingabe mit Datum, sonst „Preis unbekannt“.
> KI-Spannen, Urteil-Stempel, Neubewertung nach Korrektur und Zustands-Faktoren sind entfernt. Verbindlich sind `APP.md` (Preisregel,
> Abstand zu Wiederwert, Fundwert, Habgut, Datenblatt) und `STORE.md`.

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: 57 von 100 (A 21,9 + B 12,5 + Soll 22,5) · Runde 1 (vorläufig, laut Code): 81 von 100

## Geprüft (unabhängige Gegenprüfung)

Prüfer: Strang „Apps unabhängig gegenprüfen“ · 2026-11-28 · **Fassung 3.0** · Code-Stand: Sammelzweig `8e23c72` (App-Code `777d501`, 19:39 UTC) · 9 Bildschirmfotos, 8 davon neuer als der Code (20:09 UTC)

Erste Prüfung nach Fassung 3.0 (Kurzprüfung nach 2.0 am Stand `fcac965`: 49,7; wegen der neuen Fassung nicht direkt vergleichbar). „Erfüllt“ nur mit Foto oder Test; nur Code zählt als „teilweise“. A17 höchstens „teilweise“, bis das Datenblatt am gebauten Stand geprüft ist. Die Status-Tabelle weiter unten ist veraltet (nennt noch das Wochen-Abo) und wurde nicht als Beleg verwendet.

**Geprüfte Punktzahl (F3.0): 65,8 von 100** (Selbstbewertung des Strangs: ca. 81, zählt nicht) · Teil A 28,6 (30 von 42) · Teil B 12,5 (5 von 8) · Eigenes Soll 24,7 (21 von 34)

| Freigabe nach 3.0 | Stand |
| --- | --- |
| Freigabetest (verdeckte Fotos, Sperrfehler) | **nicht geprüft** (nicht „durchgefallen“): es gab noch keinen Lauf |
| Sperrfehler und Zielwert im Soll festgelegt | vorhanden |
| Anspruch formuliert | vorhanden |
| Datenblatt in `APP.md` | vorhanden, am gebauten Stand noch nicht geprüft |
| Nicht voll erfüllte Sperrpunkte | A4, A12, A19, A20 |

**Belegt und gut:** Zustimmung mit Namen des KI-Dienstes, „ca. 225 €, geschätzt 190–268 €“ statt einer Einzelzahl, „Recht sicher“ mit „Erkennung der Karte“, sichtbarer Weg „Falsche Karte oder falscher Zustand? Korrigieren“, 5 Gratis-Auswertungen gezählt, Kündigen im Profil, kein Wochen-Abo mehr, Datenblatt nennt auch die Abfragen bei den Karten-Datenbanken, dunkle Ansicht lesbar.

**Die drei wichtigsten Mängel**
1. Der Freigabe-Lauf fehlt, und das Ergebnis im Foto ist eine erfundene Beispielkarte. Ob die App echte Karten, Ausgabe und Sprache richtig erkennt und nie eine teure Karte als Kleinkram einstuft, ist nie gemessen (A12, P1, P2, P7, F2 teilweise). Für Platz 1 der Einreich-Reihenfolge ist das der entscheidende Schritt.
2. Nutzungsrecht der Preisquellen ungeklärt: `APP.md` sagt selbst „vor dem Start prüfen“ für Scryfall, TCGdex und YGOPRODeck. Die Bezahlseite führt „Marktpreise aus Karten-Datenbanken“ als Vorteil auf; manche freien Datenbanken verbieten, ihre Daten hinter einer Bezahlung anzubieten. Das muss vor dem Einreichen gelesen und im Soll mit Stand und Ablaufdatum eingetragen werden (3.0, Punkt 7). Dazu die Markennamen Pokémon, Magic, Yu-Gi-Oh! im Text: Rechtsfrage für den Inhaber.
3. Anzeige: Die schwebende Leiste verdeckt im Profil den Abschnitt „Herkunft der Preise“ fast ganz, im Reiter „Wert“ die Liste; „Gesamtwert (gesc…“ ist abgeschnitten (A19 teilweise). Die Überschrift der Bezahlseite „Jede Karte, jeder Wert“ verspricht mehr, als die App kann (Marktpreise nur für drei Spiele). Begrüßung sagt „sieh sofort, was sie bringt“; Bezahlfoto „3 Tage“ ist ein Kern-Fehler und nicht gezählt.

### Zweite Prüfung (2026-11-30, Sammelzweig `3aa46a06`, Fassung 3.2 mit Nr. 36 bis 38)

Anlass: Urteil 1 (`docs/qualitaet/gegenlesen/app-kartenwert-1.md`, „Claude statt Astra“), Punkte 1 bis 9. Lauf 713 grün, 23 Tests, 10 Bilder. Nur aus Code, Tests und Bildern, kein KI-Lauf.

**Geprüfte Punktzahl (F3.2): 76,1 von 100** (vorher 65,8 nach 3.0) · Teil A 30,5 (32 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 30,6 (26 von 34). Getrennt: Produkt 29 von 34, Genauigkeit 3 von 8. Diese Zahl gilt. Nicht einreichbar.

**Behoben und belegt**
- Herkunft je Preis: Der Ordner trennt „193 € aus Marktpreisen und eigenen Angaben“, „geschätzt“ und „2 Karten ohne Preis, nicht mitgerechnet“ (Bild `3-ordner`, Test `testPriceOriginStaysSeparateEverywhere`).
- „Kein belegter Preis“ bei wertvollen Karten, mit dem Weg zu verkauften Artikeln, nicht in der Summe (Bild `4-ergebnis`).
- Unsichere Erkennung bleibt offen: „Offene Karten: 1, bestätige die Karte, dann bekommt sie einen Wert“ (Nr. 37, Test `testChoosingAnotherPrintDropsOldEstimate`).
- Wertverlauf nur aus Marktpreisen gleicher Quelle, mit dem Satz, dass neue Karten die Summe erhöhen, ohne dass etwas teurer wurde (Bild `5-wert`, Test `testValueHistoryNeedsTwoMonthsOfSameSource`).
- Eigene Beispielbilder statt echter Karten. Bezahlseite ehrlich: „Ordner, Marktpreise und Preis nachsehen bleiben gratis“, 7 Tage, Preis, Abbuchungstag; bei größter Schrift ist der Kaufknopf zu sehen. Das passt auch zur Auflage von Scryfall (keine Bezahlschranke vor den Daten).

**Mängel**
1. Genauigkeit: weiter kein Lauf. Ob echte Karten, Ausgabe und Sprache erkannt werden und nie eine teure Karte als Kleinkram gilt, ist nicht gemessen. A10 und A16 offen, A9 und A12 teilweise.
2. Nr. 38, zwei Stellen: Unter „Kein belegter Preis“ steht die Kachel „Wertvoll, einzeln verkaufen“ wie eine Tatsache, obwohl es nur die Vermutung der KI ist („Vermutlich wertvoll“ wäre richtig). Und „etwa 1,02–1,43 € geschätzt“ ist eine Schätzung auf den Cent, das wirkt genauer, als es ist („etwa 1 €“ genügt). Im selben Kasten nennt der Text trotz „kein Preis“ die Spanne „grob etwa 78–110 €“; die Breite ist eine Annahme, nicht gemessen.
3. A17 nur teilweise: Es gibt keinen Abfang-Test (`Tests/DataSheetTests.swift`), der jede Anfrage Feld für Feld mit dem Datenblatt vergleicht, auch nicht für die Abfragen bei den drei Karten-Datenbanken.
4. Der Satz in der Begrüßung nennt nur das Foto an den KI-Dienst. Dass Kartenname, Set und Nummer an Karten-Datenbanken gehen, steht dort nicht.
5. Anzeige: Die Leiste hat Zeichen ohne Wörter und liegt im Profil über „Herkunft der Preise“. Die Begrüßung verspricht noch „sieh sofort, was sie bringt“.
6. Einzel-Inserat und Sammel-Inserat: nur durch Tests belegt, kein Bild.

**Für den Inhaber, gesammelt:** Markennamen (Pokémon, Magic, Yu-Gi-Oh!) im Text, Nutzungsrecht der Preisdaten bei TCGdex und YGOPRODeck (kein ausdrückliches Recht), Verkleinern auf ein Kartenspiel zum Start.

**Nachtrag 30.11.2026 (Sammelzweig `c5f78eee`, nur Code, Tests und Bilder): 79,1**

Teil A 34 von 42, Teil B 6 von 8, eigenes Soll 27 von 34. Getrennt: Produkt 31 von 34, Genauigkeit 3 von 8.

- „Vermutlich wertvoll“ statt „Wertvoll“ (Bild `4-ergebnis`).
- **A17 erfüllt:** `Tests/DataSheetTests.swift` mit sechs Tests, auch für die Abfragen bei den drei Karten-Datenbanken (Magic: Name, Set, Nummer; Pokémon und Yu-Gi-Oh!: nur der Name; sonst keine Abfrage). Vorbehalt ohne Abzug: Mitschnitt am echten iPhone vor dem Einreichen.
- Die Begrüßung nennt jetzt die Abfrage bei den Karten-Datenbanken („nie dein Foto“).
- Die Leiste hat Wörter und verdeckt im Profil nichts mehr.

**Offen**
1. Genauigkeit: kein Lauf.
2. Im Ordnerkopf steht noch „etwa 1,00 € geschätzt“ (Korrektur laut Strang unterwegs). Im Ergebnis bleibt die Spanne „grob etwa 78–110 €“ eine Annahme.
3. Einzel-Inserat und Sammel-Inserat: weiter kein Bild.
4. Begrüßung verspricht noch „sieh sofort, was sie bringt“, obwohl es bei wertvollen Karten bewusst keinen Preis gibt.
5. Für den Inhaber wie bisher: Markennamen, Nutzungsrecht der Preisdaten, Verkleinern auf ein Spiel.

**Nachtrag 30.11.2026 (Sammelzweig `7d32cfd2`, nur Code, Tests und Bilder): 80,3**

Teil A 34 von 42, Teil B 6 von 8, eigenes Soll 28 von 34. Getrennt: Produkt 31 von 34, Genauigkeit 3 von 8.

- Einzel-Inserat und Paket-Inserat sind jetzt im Bild belegt: Plattform-Wahl, Text mit „nach Foto eingeschätzt“, „Den Preis legst du fest“, Paket ohne Preis mit eigenen Fotos.
- Ordnerkopf: „etwa 1 € geschätzt“, ohne Cent. Die Begrüßung verspricht nur noch einen Preis mit Herkunft.

**Neuer Mangel (Nr. 37):** Die Beispielkarte „Funkendrache“ hat im Ergebnis „Kein belegter Preis“ (nur grob 78 bis 110 €), im Einzel-Inserat steht für dieselbe Karte „96 €, Vorschlag aus dem Marktpreis (Beispiel-Datenbank)“ und im Text „Preis: 96 €“. Entweder gibt es einen Marktpreis oder nicht. So wie die Bilder sind, wird aus einer Karte ohne Beleg im Inserat ein Preis mit Quelle. Bitte prüfen, ob das nur an den Beispieldaten liegt, und einen Test ergänzen: Ohne belegten Preis schlägt das Inserat keinen Preis vor.

Offen sonst wie bisher: kein Lauf, Spanne im Ergebnis ist eine Annahme, Rechtsfragen beim Inhaber.

**Nachtrag 30.11.2026 (Sammelzweig `fa081489`, nur Code, Tests und Bilder): 81,5**

Teil A 34 von 42, Teil B 6 von 8, eigenes Soll 29 von 34. Getrennt: Produkt 31 von 34, Genauigkeit 3 von 8.

Der Widerspruch bei „Funkendrache“ ist behoben: Das Inserat zeigt „95 €, Vorschlag aus deiner eigenen Angabe“. Der Test `testListingSuggestsNoPriceWithoutProof` sichert ab, dass es ohne Beleg keinen Vorschlag und kein „€“ im Text gibt, dass eine Schätzung kein Beleg ist und dass eine offene Karte keinen Vorschlag bekommt.

Offen bleibt, was Guthaben, Gerät oder den Inhaber braucht: Lauf zur Erkennung, iPhone-Test, Markennamen, Nutzungsrecht der Preisdaten, Verkleinern auf ein Spiel. Nicht einreichbar. Weitere kleine Runden bringen bis dahin kaum Punkte.

## Funktionsvergleich (Stand 2026-11-28)

Tabelle von vierzehn Konkurrenz-Apps mit jeder Funktion, Note und Urteil: `docs/branche/funktionen/Kartenwert.md`.
Kennzahl N5 heute: 3 von 12 Muss-Funktionen ganz erfüllt. Punktzahlen unten sind dadurch nicht geändert.

- **Neu aus dem Vergleich:** über 45 Karten-Scanner im Store; Marktpreis, Sammlung und Wertkurve sind Standard und
  oft gratis. Cardmarket-Preise zeigen Dragon Shield, PokéCardex, PokeValue; SCNDX (deutsch, seit 10/2026) zeigt
  Preise mit Beleg-Link. Häufigste deutsche Klage bei fast allen Großen: deutsche Karten werden nicht erkannt oder
  mit dem englischen Preis bewertet.
- **Richtungsfrage:** Als Sammlungs-Verwaltung nicht zu gewinnen. Frei ist „altes Album, was ist es wert, was tun?“
  für Laien auf Deutsch. Sammler-Sprache zurücknehmen, Laien-Antworten nach vorn.
- **Übernehmen (Muss):** Laien-Urteil in einem Satz; Album-Ergebnis mit „einzeln / als Paket / behalten“ und Summe;
  Sprache der Karte erkennen und wählbar machen; Auflage per Bild-Auswahl klären; alles berichtigen können;
  Beleg-Link an jedem Marktpreis; tägliche Gratis-Scans.
- **Übernehmen (Kür):** Schäden am eigenen Foto zeigen, einfache Worte statt NM und EX; „Lohnt sich das Bewerten?“
  in Euro; Suche ohne Foto; Liste als Datei; wertvollste zuerst; Einmal-Paket statt Abo prüfen.
- **Weglassen:** Decks und Regeln, Freunde und Feed, Marktplatz, Preisalarm, Set-Fortschritt, Konto und Cloud,
  Wochenabo, Scan-Pakete, Bewertungs-Bitten vor dem Nutzen, „wie ein Händler“.

## 0. Fassung 3.0: Anspruch, Freigabetest, Bedarf

**Anspruch (eng und prüfbar):** Laien mit einem alten Kartenstapel erfahren je Karte in unter 30 Sekunden, ob sie wertvoll, ein paar Euro oder Kleinkram ist, mit Spanne und ehrlichem Hinweis, wenn der Preis nur für die englische Ausgabe gilt. Stärkste Alternative: kostenlose Scanner (z. B. Dragon Shield, Collectr) oder Suche auf Cardmarket.

**Freigabetest** (vor dem Einreichen auf verdeckten Fotos des Test-Strangs):
- *Erkennbar:* Name, Set-Symbol, Nummer und Sprache bei scharfem Foto; grobe Mängel (Knicke, weiße Kanten, Kratzer). Nicht erkennbar: kleine Oberflächenkratzer, Fälschungen sicher, exakte Grading-Note, Unterschiede zwischen sehr ähnlichen Ausgaben ohne lesbare Nummer.
- *Schluss:* Karte und Ausgabe mit Sicherheitsstufe, Zustandsstufe mit Erklärung, Wertspanne, Laien-Urteil, ob Grading sich rechnerisch lohnen könnte. Nie: „echt“, eine sichere Grading-Note, Preis einer anderen Ausgabe als Wert ohne Hinweis.
- *Sperrfehler:* Wertvolle Karte als Kleinkram einstufen (Nutzer verschenkt Geld); Kleinkram als wertvoll einstufen bei unsicherer Erkennung ohne Hinweis; Preis der englischen Ausgabe für eine deutsche Karte ohne Hinweis.
- *Zielwert:* Richtige Karte und Ausgabe in 8 von 10 Fällen, sonst Auswahl oder „nicht sicher“; Laien-Urteil in 9 von 10 richtig; kein einziger Fall „Kleinkram“ bei einer Karte über 20 €. „Nicht beurteilbar“ (unscharf, Hülle spiegelt) ist richtig.

**Bedarfsblatt (Annahmen, Entscheidung beim Inhaber):** Wer: Eltern und Erben mit alten Sammlungen (einmaliger Anlass, viele Karten), aktive Sammler (laufend). Wie oft: Laien einmal mit 50 bis 500 Karten, Sammler wöchentlich. Heutige Alternative: kostenlose Scanner mit Cardmarket-Preisen, Cardmarket-Suche. Bezahlmodell: für Laien ein Einmalkauf oder Monatsabo für den Anlass; Sammler eher Jahresabo; tägliche Gratis-Scans wegen kostenloser Konkurrenz nötig (Kern-Wunsch). Zurückstellen, wenn der Freigabetest unter 7 von 10 richtigen Karten liegt.

**Datenblatt:** in `APP.md`. **Tabellen:** Gebühren der Marktplätze im Kern (`Marketplaces.feesAsOf`, Stand 11/2026, vor dem Einreichen prüfen); Zustands-Faktoren und Grading-Kosten in `Valuation.swift` (Richtwerte, Stand 11/2026, Ablauf 05/2027).

Alle Punktzahlen in dieser Datei sind **nicht nach Fassung 3.0 bewertet** und geben nichts frei.

## 1. Für wen und wofür (ein Satz)

Für Laien und Eltern in Deutschland und Österreich, die Sammelkarten gefunden oder geerbt haben und auf Deutsch wissen
wollen: Was sind sie in Euro wert, und lohnt sich der Verkauf?

Hinweis: Die App ist heute eher für Sammler gebaut (Grading-Rechner, Kürzel wie NM und EX). Der Bericht sieht die
Lücke bei Laien, weil die Marktführer beim Sammlung-Verwalten nicht zu schlagen sind.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Collectr (4,9 Sterne, 71.000 Bewertungen, US) | Marktführer; Grundfunktionen und Preise gratis, keine Werbung, Sammlungswert | Preise vor allem aus den USA; fremdsprachige Karten und Sondereditionen fehlen teils; Scans ohne Abo begrenzt, Export nur mit Abo |
| Dragon Shield und Dex (vorläufig: nur aus einer Vergleichsseite eines Konkurrenten, Store-Seiten nicht geöffnet) | Cardmarket-Preise in Euro, Karten in jeder Sprache; Dex zeigt Preise gratis | Dragon Shield eher für Spieler; Dex nur Pokémon |
| Ludex (4,7 Sterne, 28.000 Bewertungen, US) | Preise aus abgeschlossenen eBay-Verkäufen mit Links zum Nachprüfen, schneller Scan | Teuer; Abo-Ärger (Testphase vergessen, ganzes Jahr abgebucht); falsche Varianten; Preise bewerteter Karten verfälschen den Wert |

Warnung aus dem Bericht: Collectr gibt Preise weitgehend gratis her. Eine harte Schranke vor dem Kartenwert kommt hier besonders schlecht an.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Set, Nummer und Variante (Holo, Reverse Holo, 1. Edition) genau erkennen; bei Unsicherheit nachfragen statt raten | Testkarten mit bekannter Antwort; bei unsicherer Erkennung erscheint eine Auswahl | teilweise. Wird erkannt und gezeigt (`Kartenwert-4-ergebnis.jpg`); bei Unsicherheit nur ein Hinweis (`result.unsure`), keine Nachfrage. Trefferquote nicht gemessen |
| P2 | Sprache der Karte geht in den Preis ein | Deutsche und englische Fassung derselben Karte: Unterschied erklärt | teilweise. Die KI soll es beachten (`proxy/src/recipes/cards.ts`). Der Marktpreis wird aber immer aus der englischen Datenbank geholt, ohne Sprache (`LivePrices.swift`) |
| P3 | Wert in Euro als Spanne, abhängig vom Zustand | Ergebnis-Foto: Spanne; Wert sinkt mit schlechterem Zustand | erfüllt (`Kartenwert-4-ergebnis.jpg`: „Spanne: 78–110 €“; `Valuation.swift`) |
| P4 | Mehrere Karten zügig nacheinander, Liste mit Gesamtwert | Nach dem Ablegen heißt der Hauptknopf „Nächste Karte“; Ordner zeigt Gesamtwert | erfüllt (`CardResultView.swift`, `Kartenwert-3-ordner.jpg`) |
| P5 | Mehrere kostenlose Scans vor der Bezahlseite | Rundgang: fünf Karten ohne Kauf | erfüllt (5 gratis, `Recipe.swift`) |
| P6 | Nutzer kann Zustand, Set, Nummer und Variante korrigieren; der Wert rechnet neu | Rundgang: Zustand von NM auf „bespielt“ stellen, Wert sinkt | offen. Änderbar sind nur Anzahl, Kaufpreis, Aufbewahrung (`CardDetailView.swift`) |
| P7 | Foto mit mehreren Karten oder Ordnerseite wird nicht abgelehnt: die deutlichste Karte wird bewertet, mit Hinweis „eine Karte pro Foto“ | Testfoto mit 3 Karten: Ergebnis für eine Karte und Tipp in der Notiz | teilweise. Regel in `cards.ts` ergänzt (Befund Test-Strang, `docs/qualitaet/ki-auswertung.md`); neuer Testlauf steht aus |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Klare Antwort für Laien: wertvoll, mittel oder Kleinkram, in einem Satz | Ergebnis-Foto zeigt eines der drei Urteile ganz oben | offen |
| V2 | Zustand in einfachen Worten mit Bildhilfe (Ecken, Kratzer, Zentrierung) statt Fachbegriffen | Ergebnis ohne Kürzel verständlich; Beispielbild je Merkmal | teilweise. Deutsche Erklärung in Klammern und vier Teilnoten vorhanden; keine Bildhilfe, im Ordner nur Kürzel (NM, EX) |
| V3 | Verkaufsempfehlung: einzeln auf Cardmarket oder eBay, oder als Sammlung auf Kleinanzeigen | Ergebnis und Wert-Bereich sagen „einzeln“ oder „als Paket“ | teilweise. Marktvergleich mit Empfehlung je Karte vorhanden; kein Urteil „als Sammlung verkaufen“ |
| V4 | Echter Cardmarket-Trendpreis mit Quelle und Abrufzeit neben der KI-Schätzung | Ergebnis: „Marktpreis (Trend) … · Quelle · Zeit“ oder „Der Wert beruht auf der Schätzung“ | teilweise. Vorhanden für Magic, Pokémon, Yu-Gi-Oh! (`LivePrices.swift`, `CardParts.swift`); andere Karten nur Schätzung; Nutzungsbedingungen der drei Datenbanken laut `APP.md` noch zu prüfen; nicht mit echten Karten getestet |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Dollar-Preise oder umgerechnete US-Preise als „Wert“ | Nur Euro; Marktpreis nur bei Euro-Quelle | erfüllt (vermieden; `LivePrices.isSupported`) |
| F2 | Preis einer bewerteten Karte oder einer anderen Auflage als Wert der eigenen Karte | Testkarte mit mehreren Auflagen: Preis passt zur fotografierten | teilweise. KI soll unbewertete Einzelkarte schätzen; Pokémon nur bei eindeutiger Nummer. Yu-Gi-Oh! wird aber nur nach Name gesucht, ohne Set und Seltenheit (`LivePrices.yugioh`) |
| F3 | Eine einzige genaue Zahl, die Sicherheit vortäuscht | Ergebnis zeigt Spanne | erfüllt (Spanne unter der großen Zahl) |
| F4 | Behaupten, Preise kämen von Cardmarket, ohne echte Anbindung | Jede Preis-Aussage nennt die wahre Quelle; Werbetexte versprechen nicht mehr | teilweise. Quelle ehrlich benannt („Cardmarket · Scryfall“ usw., Profil „Herkunft der Preise“). Begrüßung und Bezahlseite versprechen aber allgemein „Europäische Marktpreise“ und „Aktuelle Marktpreise“, obwohl das nur für drei Spiele gilt |
| F5 | Wochenabo und Abo-Fallen | Bezahlseite zeigt nur Monat und Jahr | erfüllt (28.11.): Wochenabo gestrichen, 7 Tage gratis, dann Monats- oder Jahresabo |
| F6 | Zu gute Zustandsnote aus dem Foto versprechen | Kein Text behauptet Händler-Genauigkeit | teilweise. Hinweis „Nach Foto beurteilt“ vorhanden; die Begrüßung sagt aber „Schätzt den Zustand wie ein Händler“ (`Kartenwert-1-begruessung.jpg`) |

## 6. Punktzahl

Rechenweg: Teil A 21 Punkte, erfüllt 2, teilweise 1, offen 0, umgerechnet auf 40. Teil B 4 Punkte zu je 5. Eigenes Soll 16 Punkte zu je 2,5.

### Teil A

| Punkt | Stand | Beleg |
| --- | --- | --- |
| A1 ⛔ | erfüllt | Einstieg direkt zur Kamera, 5 gratis (`Recipe.swift`, Kern `ScanFlow.swift`) |
| A2 | offen | Begrüßung nennt keinen Preis (`Kartenwert-1-begruessung.jpg`) |
| A3 ⛔ | teilweise | Schließen und Wiederherstellen sichtbar (`Kartenwert-7-bezahlseite.jpg`). Preis, Zeitraum, Testphase laut Code im Kleingedruckten; Abbuchungstag als Datum fehlt. Auf dem Foto keine Abos geladen |
| A4 ⛔ | teilweise | Laut Code echter Preis, Jahresabo vorausgewählt, kein zweites Angebot (Kern `PaywallView.swift`). Am Foto nicht belegt |
| A5 | teilweise | Keine Zusatzkäufe; Mindestwartezeit 2,4 s je Scan im Kern, das stört gerade beim Scannen vieler Karten |
| A6 | teilweise | Profil zeigt „Wiederherstellen“; „Abo verwalten“ nur für zahlende Nutzer, keine Erklärung zum Kündigen (`Kartenwert-6-profil.jpg`) |
| A7 | teilweise | Spanne ja; Sicherheitsstufe nur als Hinweis bei schlechter Erkennung |
| A8 | teilweise | Vier Teilnoten, Mängel, Grund beim Grading, Hinweis zur Zustands-Anpassung; kein durchgehendes „weil“ |
| A9 | teilweise | Karten werden gespeichert; Stabilität nicht gemessen |
| A10 | teilweise | „Keine Sammelkarte erkannt“ zählt nicht; unscharfe Fotos nicht eigens abgelehnt, nicht getestet |
| A11 | offen | Erkennung und Zustand lassen sich nicht korrigieren |
| A12 ⛔ | teilweise | „Schätzungen ohne Gewähr“, Echtheit wird nie zugesichert. Aber „wie ein Händler“, „Europäische Marktpreise“ für alle Karten und der Text „Vergleiche Marktpreise …“ während die KI rechnet. Keine Testkarten mit Fallen |
| A13 | erfüllt | Marktpreis mit Quelle und Abrufzeit, sonst „Der Wert beruht auf der Schätzung“ (`CardParts.swift`); Profil „Herkunft der Preise“ (`Kartenwert-6-profil.jpg`) |
| A14 | erfüllt | „Als Nächstes: … schützen“ (`Kartenwert-3-ordner.jpg`) |
| A15 | teilweise | Ordner und Preis-Aktualisierung ja; kein Wertverlauf über Zeit, keine Erinnerung |
| A16 | erfüllt | Grading-Rechner und Zustands-Anpassung rechnet das Gerät, Marktpreis aus Datenbank (`Valuation.swift`) |
| A17 | offen | Kein Datenschutz-Satz in der Begrüßung; kein Export der Sammlung |
| A21 ⛔ | erfüllt im Code (Kern-Runde 1, 28.11.) | Zustimmungs-Bildschirm vor dem ersten Foto aus dem Kern, Bildschirmfoto „zustimmung“ in docs/screenshots; Freigabe-Lauf steht aus |
| A18 | erfüllt | 3 Seiten; Antworten gehen an die KI |
| A19 ⛔ | teilweise | Kein Bericht der Stufe 1. Die schwebende Menüleiste liegt über Inhalt (`Kartenwert-3-ordner.jpg`, `-5-wert.jpg`, `-6-profil.jpg`); große Schrift nicht geprüft |
| A20 ⛔ | erfüllt | Eigener Nutzen, keine Marken im Namen, keine Note für Menschen (`APP.md`). Altersfreigabe muss in App Store Connect noch ehrlich eingetragen werden |

Summe Teil A: 23 von 42 Rohpunkten = **21,9 von 40**.

### Teil B (Gruppe B4)

| Punkt | Stand | Beleg |
| --- | --- | --- |
| B4.1 Euro und deutsche Plattformen zuerst | erfüllt | Cardmarket, eBay, Kleinanzeigen in Euro (`cards.ts`) |
| B4.2 Erzielte Preise von Angebotspreisen trennen, nichts „echt“ nennen | erfüllt | Marktpreis und KI-Schätzung getrennt und benannt (`CardParts.swift`); siehe aber F4 zu den Werbetexten |
| B4.3 Inseratstext sachlich, mit abgefragtem Zustand und Mängeln | offen | Die App schreibt keinen Inseratstext. Falls die Messlatte den Punkt für Kartenwert streicht, steigt Teil B |
| B4.4 Kartenpreise nicht hinter harter Schranke | teilweise | 5 Scans gratis, gespeicherte Karten und Preis-Aktualisierung bleiben frei; danach ist jeder neue Kartenwert gesperrt, während Collectr Preise gratis zeigt |

Summe Teil B: **12,5 von 20**.

### Eigenes Soll

5 erfüllt (P3, P4, P5, F1, F3), 8 teilweise (P1, P2, V2, V3, V4, F2, F4, F6), 3 offen (P6, V1, F5): **22,5 von 40**.

### Ergebnis

- Allgemeine Messlatte (Teil A, 40 Punkte): 21,9
- Nische (Teil B, 20 Punkte): 12,5
- Eigenes Soll (Abschnitte 3 bis 5, 40 Punkte): 22,5
- **Summe: 57 von 100** (Grundniveau 70 nicht erreicht)
- Offene Sperrpunkte (Stand 28.11. spät: A21 im Code erfüllt): A3, A4, A12, A19 (teilweise)
- Offene Pflichtpunkte: P6 (offen), P1, P2 (teilweise)

## 7. Nächste Runde: die 5 wirksamsten Änderungen

In der App:
1. Karte korrigierbar machen: Zustand, Set, Nummer, Variante und Sprache ändern, Wert rechnet neu; bei unsicherer Erkennung eine Auswahl anbieten (P1, P6, A11, A7).
2. Laien-Urteil ganz oben („wertvoll / mittel / Kleinkram“) mit Verkaufs-Tipp „einzeln oder als Sammlung“; Zustand mit Bildhilfe statt Kürzeln (V1, V2, V3).
3. Marktpreis genauer: Yu-Gi-Oh! mit Set und Seltenheit suchen, Sprache der Karte beim Marktpreis beachten oder ehrlich sagen „Preis der englischen Fassung“. Testreihe mit echten Karten bekannter Preise (P2, F2, V4, A9, A10).
4. Ehrliche Werbetexte: „wie ein Händler“ und pauschale „Marktpreise“ entschärfen, Datenschutz-Satz in die Begrüßung, Wochenabo streichen, Export der Sammlung als Liste ohne Abo (A12, A17, F4, F5, F6).

Wunsch an den Kern:
5. Zustimmungs-Bildschirm vor dem ersten Foto (A21); Abbuchungstag als Datum auf der Bezahlseite (A3); „Abo verwalten und kündigen“ für alle im Profil (A6); Preis-Hinweis am Ende der Begrüßung (A2); großzügigere Gratis-Regel als Wahl im Kern, zum Beispiel einige Scans pro Tag statt einmalig fünf (B4.4); Mindestwartezeit abschaltbar für Serien-Scans (A5); schwebende Menüleiste darf keinen Inhalt verdecken (A19). Dazu die Wünsche aus `APP.md`.

## Vorlagen-Blatt (Messlatte 3.2 Nr. 34, Stand 2026-11-28 spät)

Grundlage: `docs/branche/funktionen/Kartenwert.md` (Store-Daten 28.11.2026). Keine 1:1-Kopie, keine fremden Texte, Bilder oder Namen.

**Vorlagen:** Collectr (Sammlung mit großer Zahl und Verlauf), SCNDX (deutsche Karten, Beleg-Link, „ohne belegten Preis zeigen wir keinen“, fair tauschen), Dragon Shield (Preise gratis, Liste als Datei).

| Nr. | Übernommen aus der Vorlage | Stand |
| --- | --- | --- |
| 1 | Karte erkennen (Spiel, Set, Nummer) | gebaut; Trefferquote noch nicht gemessen |
| 2 | Deutsche Karten, Sprache wählbar | teilweise (Sprache korrigierbar, Hinweis „Preis der englischen Ausgabe“) |
| 3 | Variante (Holo, Reverse, 1. Edition) | gebaut, auch über Alternativen zum Antippen |
| 4 | Berichtigen, Wert rechnet neu | gebaut |
| 5 | Suche ohne Foto | gebaut als „Preis nachsehen“ (gratis, nur Datenbank) |
| 6 | Stapel nacheinander | gebaut |
| 8, 9 | Marktpreis in Euro mit Quelle, Datum, Link | gebaut für Magic, Pokémon, Yu-Gi-Oh! (Nutzungsrecht siehe 7c) |
| 10, 12 | Preis je Zustand, bewertete Karten getrennt | gebaut |
| 14, 15 | Zustand aus dem Foto, „lohnt sich das Einschicken?“ in Geld | gebaut |
| 16 | Sammlung mit Gesamtwert | gebaut (als Schätzwert mit Spanne) |
| 17 | Wertvollste zuerst | gebaut (Standard-Sortierung jetzt nach Wert) |
| 18 | Liste als Datei, gratis | gebaut |
| 22 | Tausch-Rechner | fehlt |
| 26, 27 | Laien-Urteil; einzeln, Paket oder behalten | gebaut, auch für ganze Album-Seiten mit Summe |
| 28 | Inseratstext für Karte oder Paket | teilweise (Paket-Inserat aus dem Kleinkram gebaut; Einzelkarte fehlt) |
| 29 | Preise ohne Bezahlung sehen | gebaut (Marktpreise und „Preis nachsehen“ gratis) |

**Weggelassene Nachteile:** Kasse vor dem ersten Ergebnis, Wochenabo, Konto-Pflicht, Feed und Marktplatz, Cardmarket als genannte Quelle ohne Zugang.

**Eigenes obendrauf:** Laien-Urteil in einem Satz, Album-Seite mit „einzeln / Paket / behalten“, Grading-Rechner in Euro, ohne Anmeldung.

**Nächste Lücken in dieser Reihenfolge:** 28 Einzel-Inserat, 2 deutsche Preise ehrlich trennen, 22 Tausch-Rechner, Trefferquote mit Testkarten messen.

## 7a. Stand nach Runde 1 (2026-11-28, vorläufige Selbstbewertung)

Unabhängig geprüft (Messlatte 2.0, Sammelzweig vor Runde 1): 49,7. Selbstbewertung nach Runde 1 laut Code und Tests: **etwa 81**. Sie zählt erst, wenn der Prüf-Strang sie mit neuen Bildschirmfotos bestätigt.

Umgesetzt:
- Karte korrigieren: Name, Set, Nummer, Variante, Sprache, Zustand; neu auswerten (Kern `CorrectionSheet` + `reanalyze`) – P6, A11
- Bei unsicherer Erkennung bis zu 3 andere Ausgaben zum Antippen (neues Feld `alternatives` in `cards.ts`) – P1
- Laien-Urteil „Wertvoll / Ein paar Euro / Kleinkram“ mit Verkaufs-Tipp einzeln oder als Sammlung (`Valuation.tier`) – V1, V3
- Zustand mit Leiste „neu … stark bespielt“ und Satz in einfachen Worten je Stufe – V2 teilweise (noch kein Beispielbild)
- Ehrlicher Hinweis am Marktpreis: englische Ausgabe, bei Yu-Gi-Oh! Durchschnitt aller Ausgaben (`Valuation.liveCaveat`) – P2, F2 teilweise
- Erkennungs-Sicherheit als Punkte (`ConfidenceBadge`, Stil Punkte), Quelle belegt/geschätzt (`SourceNote`) – A7, A13
- „wie ein Händler“ und „Vergleiche Marktpreise“ ersetzt, Vorteil „Cardmarket-Preise (Pokémon, Magic, Yu-Gi-Oh!)“, Sammlungswert „geschätzt“ – F4, F6, A12
- Sammlung als Liste teilen (Tabelle) ohne Abo – A17
- Fotos mit mehreren Karten: die deutlichste Karte wird bewertet, mit Tipp (Befund Test-Strang) – P7 teilweise
- Wochenabo gestrichen – F5
- Runde 2 (Vorrang Platz 1): Album-Seite: weitere Karten auf dem Foto mit „einzeln / Paket / behalten“ und Summe der ganzen Seite (neues Feld `other_cards` in `cards.ts`) – P7
- Runde 2: Beleg je Marktpreis: Link „Preis bei Scryfall / TCGdex / YGOPRODeck nachsehen“, wird mit der Karte gespeichert – A13, F2

Noch offen (nächste Runde):
- A3, A4: Bezahlseite mit geladenen Abos fotografieren
- A19: Menüleiste verdeckt Inhalt (Kern-Runde 2)
- B4.4: Gratis-Regel „einige Scans pro Tag“ (Kern-Runde 2)
- V4, F2: Testreihe mit echten Karten bekannter Preise (Datenbanken aus der Arbeitsumgebung gesperrt, also über den Test-Strang)
- Yu-Gi-Oh!: Preis je Ausgabe braucht eine Euro-Quelle je Set

## 7c. Nutzungsrecht der Preis-Datenbanken (geprüft 2026-11-28, Stand der Seiten an diesem Tag, gültig bis zur nächsten Änderung der Seiten, spätestens neu prüfen vor dem Einreichen)

Gelesen: scryfall.com/docs/api, ygoprodeck.com/api-guide, tcgdex.dev/markets-prices, tcgdex.dev/faq. Eigene Lesart, keine Rechtsberatung.

| Quelle | Bezahlte App erlaubt? | Pflichten | Folge für Kartenwert |
| --- | --- | --- | --- |
| Scryfall (Magic) | **Nur ohne Bezahlschranke vor den Daten.** Wörtlich: „You may not 'paywall' access to Scryfall data“, keine Zahlung oder kein Abo „in exchange for access“; Nutzer müssen die Kartendaten ohne Konto oder mit Gratis-Konto sehen können; die App muss eigenen Mehrwert bieten, kein reines Weiterreichen. | 50–100 ms Abstand zwischen Abfragen, Preise mindestens 24 Stunden zwischenspeichern (ändern sich nur täglich); Name Scryfall nicht so nutzen, als sei man empfohlen; Kartenbilder nicht beschneiden oder verändern. | Marktpreis-Abfrage ist heute für alle frei (Bezahlseite: „✓“ auch ohne Abo), aber eine neue Karte kommt nur über einen Scan in die App, und Scans sind nach der Probe bezahlt. **Offen, Freigabe nötig:** entweder (a) Magic-Karte gratis von Hand nach Name/Set/Nummer nachsehen (ohne KI, ohne Abo) oder (b) Scryfall-Preise weglassen und für Magic nur die Schätzung zeigen. Entschieden vom Prüf-Strang am 28.11.: (a), an Niels als Info mit Einspruchsmöglichkeit. Gebaut: „Preis nachsehen“ im Ordner, gratis, ohne Scan, ohne KI. |
| YGOPRODeck (Yu-Gi-Oh!) | Kein Verbot für bezahlte Apps, aber auch kein ausdrückliches Recht. „Completely free to use“. | Höchstens 20 Abfragen pro Sekunde (sonst 1 Stunde gesperrt); Daten lokal speichern, Abfragen sparsam; Bilder nicht direkt verlinken. Preis ist „the lowest price found across multiple versions“ (Hinweis-Text am 28.11. auf „niedrigster Preis über alle Ausgaben“ geändert). | Nutzbar. |
| TCGdex (Pokémon) | Kein Verbot, kein ausdrückliches Recht; Datenbank „open source“, Lizenz nicht auf den gelesenen Seiten genannt; ob sie die Preisdaten (von Cardmarket/TCGplayer) abdeckt, steht nirgends. | Keine festen Grenzen, „be considerate“, lokal zwischenspeichern. Preise bei gleichnamigen Karten verschiedener Seltenheit „with some caution“. | Nutzbar mit Vorsicht; Repo github.com/tcgdex/cards-database steht unter MIT-Lizenz (erlaubt auch Verkauf); die README bindet die Datenbank an MIT, Preise werden dort nicht erwähnt, also gilt die Lizenz nicht nachweislich für Preise (geprüft 28.11.). |

## 7d. Umgesetzt nach Gutachten „Kartenwert 1“ (Claude statt Astra, 2026-11-30)

Grundlage: `docs/qualitaet/gegenlesen/app-kartenwert-1.md`. Keine Selbstbewertung; die Punktzahl vergibt der Prüfer.

1. **Herkunft je Preis** (`Valuation.PriceBasis`): Marktpreis (Quelle, Stand, Beleg-Link), eigene Angabe (Datum), Schätzung nur als
   Spanne mit „etwa“, „kein belegter Preis“, „offen“. Gleiche Regel in Ergebnis, Ordner-Fach, Ordnerseite, Wert-Reiter, Grading-Rechnung,
   Album-Seite, Tabelle (Spalten Wert von/bis, Herkunft, Quelle, Stand, Beleg) und Inserat. Summe = belegte Preise + Spanne der Schätzungen;
   Karten ohne Preis werden daneben gezählt, nicht hineingerechnet. Fester Prüffall: `testPriceOriginStaysSeparateEverywhere`.
2. **Ohne Beleg kein Preis** ab 20 € geschätzt: „Kein belegter Preis“, grobe Orientierung der KI in Worten mit „etwa“, Knopf „Verkaufte
   Artikel ansehen“ (eBay, abgeschlossene Verkäufe), eigener Preis eintragbar. Grading rechnet erst mit belegtem Preis.
3. **Ergebnis**: Foto klein neben Name und Set, darunter sofort Preis mit Herkunft und Laien-Urteil; „Erkennung der Karte“ steht beim
   Namen, nicht beim Preis. Beispielkarte ohne „Demo:“.
4. **Kartenbild überall**: eigenes Foto in Fach, Listen, Inserat; Beispiel-Ordner mit selbst erstellten, erfundenen Kartenbildern
   (`Resources/DemoPhotos`, Herkunft in `LIZENZEN.md`, selbst gezeichnet, Quelle `entwuerfe/karten`).
6. **Unsichere Erkennung bleibt offen**: kein Preis, „Ja, es ist …“ oder Alternative antippen (neu auswerten bzw. im Ordner Angaben
   übernehmen, alte Schätzung verworfen); offene Karten nicht in Summe, Verlauf, Bestenliste; „Als Nächstes“ zeigt sie zuerst.
7. **Wertverlauf** je Monat aus gespeicherten Marktpreisen derselben Quelle; Diagramm erst ab zwei Monaten; „Gleiche Karten: +x € seit …“.
8. **Einzel-Inserat**: Plattform wählen, Text aus bestätigten Angaben, Preis nur als Vorschlag aus belegtem Preis, Foto und Text teilen,
   Plattform öffnen (Text kopiert).
9. **Ein Aufnahme-Knopf** (unten); oben nur Teilen und Suche; „Preis ohne Foto nachsehen“ unter den Ordnerseiten. Begrüßung als Beispiel
   mit Kartenfoto, ohne Silbentrennung. „seit Kauf“ und Gewinn immer mit „etwa“.

Nachgezogen nach Prüfung 76,1 (Fassung 3.2): Einstufung ohne Beleg als „Vermutlich …“, geschätzte Summen auf ganze Euro,
Abfang-Test `Tests/DataSheetTests.swift` (Vermittler und drei Karten-Datenbanken), Begrüßung nennt die Datenbank-Abfrage,
Leiste mit Wörtern, Sammel-Inserat mit eigenen Kartenfotos.

Offen für den Inhaber (nicht von der App-Arbeit entschieden): Verkleinern auf ein Kartenspiel zum Start (Gutachten Nr. 5) und Nutzungsrecht
der Preisquellen (Abschnitt 7c, Gutachten Nr. 10).

## 8. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| 0 (erste Messung) | 2026-11-28 | 57 | Ausgangswert, noch nichts geändert |
| 1 | 2026-11-28 | ca. 81 (vorläufig) | siehe Abschnitt 7a |

## Neue Marktfunde (Runde 3, 2026-11-28 abends)

Quelle: Nachrecherche in `docs/branche/` (dort mit Belegstufe). Bitte in Pflicht, Vorsprung und Vermeiden einarbeiten.

- Dragon Shield (4,6 Sterne, 14.000 Bewertungen) zeigt Cardmarket-Preise. Cardmarket vergibt keine neuen Daten-Zugänge.
- Cardmarket nirgends als Quelle nennen, nur „KI-Schätzung“ mit Spanne.
- Fotos mit mehreren Karten dürfen nicht abgelehnt werden (Befund des Test-Strangs).

## 9. Aussehen: eigenständig und kein KI-Look (SOLL.md Nachträge 14.12.2026 16:30–18:15, Pflicht)

- **Eigener Grundstil:** eigene Farbwelt, eigenes Schriftpaar (nicht Systemschrift/Inter), eigene Formensprache aus dem Sammler-Umfeld;
  keine Kombination aus Farbfamilie + Hauptschrift, die eine andere App im Stilregister (`koordination/STILREGISTER.md`) hat.
  Stil-Werte nur zentral (`Sources/Recipe.swift` `theme` und eine eigene Stil-Datei), damit der Inhaber später jeden anderen Entwurf wählen kann.
- **Mindestabstand zum Marktführer (CoinSnap, Collectr):** Platz 1 je Bildschirm in ≥ 4 von 6 sichtbaren Punkten anders (Farbe, Schrift, Formen,
  Symbole, Startanordnung, Wortwahl) und in ≥ 3 von 6 Aufbau-Punkten (Hauptelement, Anordnung, Diagrammart, Hauptknöpfe, Gruppierung,
  Bildschirm-Aufteilung); Gegenprobe in Graustufen „klar andere App“. Mindestens 2 eigene Markenzeichen auf dem Startbildschirm.
- **Kein KI-Look:** höchstens eines der verbotenen Standardmuster (gleich runde Karten mit weichem Schatten, 2×2-Kachelraster, Symbol im farbigen Kreis
  vor jeder Zeile, „Guten Morgen“-Kopf, Fortschrittsring als Hauptelement, Verläufe/Glas, Emoji, Funkel-/KI-Symbole, nur Systemschrift, überall
  Titel + grauer Untertitel, gleiche Abstände überall, zentrierte Leer-Zustände, Creme mit Grün/Rost, jede Seite nach derselben Schablone).
  Pflicht: bewusste Ungleichheit im Raster, mind. 3 Schriftstufen, eigene Symbole, eigene Wert-Darstellung (keine Standard-Ringe/-Balken),
  echte Beispielinhalte, Tonfall der Sammler, Details mit Absicht (Etikett, Kante, Prägung), Bewegung nur mit Bedeutung.
- **Prüfung:** feste Bewertung A–F (A25 B20 C15 D10 E20 F10), Claude-Unter-Agent ohne Vorwissen und Astra blind; „Agentur statt KI-Standard“
  und „keiner anderen App ähnlich“ müssen beide bestehen. Ergebnis in `entwuerfe/bewertung.md` und `entwuerfe/abstimmung.md`;
  das Ergebnis der Abstimmung gilt als vom Inhaber freigegeben (Vorab-Zusage 18:15), alle anderen Entwürfe bleiben erhalten.

## 10. Marke und Gestaltung (SOLL.md Nachträge 14.12.2026 19:40/19:50, Pflicht)
1. Internationaler Name: ein Name für alle Länder, nicht deutsch, kein Wortspiel nur einer Sprache, leicht in DE EN FR ES IT PT NL PL, Marke EU/USA frei,
   App-Store-Name weltweit frei; Untertitel je Sprache übersetzt. „Kartenwert“ fällt durch (deutsch) → neuer Name im Team Claude + Astra
   (`marke/claude-vorschlaege.md`, Astra `frage-name-kartenwert-1`), bis 3 Runden, Ergebnis ohne Rückfrage übernehmen. Vorläufig Platz 1 Claude: **Rarivo**.
2. Mehrsprachig von Anfang an: 8 Sprachen, Sprachumschalter im Profil (erledigt), Store-Texte und Bildschirmfotos je Sprache.
3. Reihenfolge: Name → Markenidee in einem Satz → Logo/App-Symbol → Grundstile aus derselben Markenidee → Bildschirm-Varianten. Der gebaute Grundstil
   „Grading-Etikett“ wird gegen Name und Markenidee geprüft (Zusatzkriterium „passt zu Name und Markenidee“ in E); Abläufe bleiben.
4. Ergebnis und alle verworfenen Vorschläge in `marke/`; Marken-/Namensrisiko als Hürde in `koordination/HUERDEN.md` (Arbeit läuft weiter).
