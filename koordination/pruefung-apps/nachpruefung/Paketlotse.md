# Paketlotse (Pakuno): Nachprüfung
**Lauf 3, 23.12.** · Zweig `claude/paket-leitbild` @ 0e7c1ffd0 · Pfade ab `Apps/Paketlotse/`. Nur Quelltext, Läufe und Fotos gelesen und nachgerechnet, nichts auf einem iPhone gesehen.

Mac-Lauf 51154192547: grün im dritten Anlauf, 29 Tests, 0 Fehler, Commit 439ef09f6 (Prüf-Zweig). Unterschied zum Endstand nur `scripts/aktive_apps.txt`. Der Satz „nie übersetzt, nie getestet“ im Bauer-Bericht gilt nicht mehr. Fotos vom Endstand: Lauf 51220736091, 27 Bilder.

Ergebnis: 4 bestanden, 0 durchgefallen, 2 offen (Gerät); P3 und P5 offen (Inhaber). **Funktion: BESTANDEN**, außer den am iPhone zu öffnenden Webadressen.

| ID | Ergebnis | Beleg |
|---|---|---|
| P3, P5 | offen (Inhaber) | unverändert |
| P4, N4 Webadressen | offen (Gerät) | 12 Adressen weiter ungeprüft |
| N1 / M1 Erkennung | bestanden | `Sources/Carriers.swift` in Python nachgebaut: 20.000 erzeugte Adress- und Etikettenzeilen (DE, AT, CH, NL, PL; auch groß geschrieben, mit Stiege, Telefon, Kundennummer) → 0 von selbst übernommen. 30 Nummernarten zu je 400: alle außer InPost werden einzeln und in einem Satz richtig herausgelesen, zusammengeschriebene Kürzel auch in Vierergruppen. InPost (24 Ziffern) wird nicht erkannt, der Dienst steht auch nicht in der Auswahl; Poczta Polska mit 20 Ziffern und Österreich mit 16 Ziffern werden erkannt, aber dem falschen Dienst vorgeschlagen. Das war schon vorher so und wird nie still übernommen |
| M2 Neuer Termin | bestanden | `Sources/Models.swift` `Ledger.group`; Test mit heute, morgen, gestern, wäre beim alten Stand rot. Verwandter neuer Fehler siehe O1 |
| M3 Weiße Seiten | bestanden | Fotos 2, 5b, 5d und 6b vom Endstand angesehen: alle mit Inhalt, keins der 27 Bilder ist leer |
| M4 Einstellungen löschen | bestanden | `ProfileView.deleteAll` → `Ledger.resetSettings`; Test prüft alle Schlüssel |

## Neue Aufgaben
- **Paketlotse-O1** (mittel, neu durch den Umbau) „In Zustellung“ lässt sich am nächsten Tag nicht erneut eintragen. Kam das Paket gestern nicht und ist heute wieder im Wagen, tippt der Nutzer denselben Stand an und es passiert nichts: `Views/ShipmentDetailView.swift` `statusChoice` bricht bei gleichem Stand ab. Das Paket bleibt unter „Überfällig“. Vorher schrieb die Knopfreihe jeden Tipp neu mit heutigem Datum. Ausweg nur über „Erwarteten Tag eintragen“. Änderung: bei „In Zustellung“ von einem früheren Tag eine sichtbare Taste „Heute wieder in Zustellung“ (die Auswahlliste meldet einen gleichen Wert nicht). Abnahme: Test: Eintrag gestern, Taste heute → Gruppe „heute“ und zweiter Eintrag im Verlauf.


---

# Paketlotse (Pakuno): Nachprüfung
**Lauf 2, 22.12.** · Zweig `claude/paket-leitbild` @ 05d5e719f · Pfade ab `Apps/Paketlotse/`. Nur Quelltext gelesen und nachgerechnet, nichts auf einem iPhone gesehen.

Mac-Lauf 51035366135: grün, 25 Tests, 0 Fehler, Commit 4145ed140 (Prüf-Zweig). Unterschied zum Endstand nur `scripts/aktive_apps.txt`. Fotolauf 51035517995 vom Endstand wartet noch; die weißen Seiten aus dem Fotolauf davor sind damit **nicht** als behoben belegt.

Ergebnis: 4 bestanden, 1 durchgefallen, 2 offen (Gerät); P3 und P5 bleiben offen (Inhaber). **Funktion: NICHT BESTANDEN** (N1/M1).

| ID | Ergebnis | Beleg |
|---|---|---|
| P3, P5 | offen (Inhaber) | unverändert |
| P4 Webadressen | offen (Gerät) | alle 12 Adressen unverändert und ungeprüft (`Sources/Carriers.swift:29-64`); Tests prüfen nur, dass die Nummer in der Adresse steht |
| N1 Nummern mit Leerzeichen | **durchgefallen** | Die drei Abnahme-Texte stimmen (in Python nachgebaut). Dieselbe Änderung macht aber aus Adressen „sichere“ Nummern: „HAUPTSTRASSE 3 STIEGE 2 TOP 14“ → `3STIEGE2TOP14`, eindeutig PostNL; „3 STUTTGART WEST“ → `3STUTTGARTWEST`. Der Scanner übernimmt sichere Nummern ohne Tippen und schließt (`Views/AddShipmentView.swift` `didAdd` → `autoPick`). Vorher kam hier nichts. Einzelheiten M1 |
| N2 In Zustellung | bestanden | `Sources/Models.swift` `group`: heute eingetragen → heute, gestern → überfällig; Test prüft beides. Sonderfall siehe M2 |
| N3 kurze Frist | bestanden | `Sources/PaketlotseApp.swift` `pickupDate`/`returnDate`; Frist morgen, jetzt 15 Uhr → genau ein Termin; geht nichts mehr, steht es im Formular. Test mit fester Uhrzeit |
| N4 Adressen prüfen | offen (Gerät) | nicht gemacht, Seiten von hier gesperrt; der Hinweis, dass die Nummer in der Zwischenablage liegt, steht unter dem Knopf (`detail.open.footer`) |
| N5 Betrag | bestanden | Textfeld, gelesen beim Speichern (`Views/ReturnsView.swift` `save`), damit gilt jeder getippte Stand. Test prüft nur die Umrechnung, der verlangte Oberflächentest fehlt |
| N6 Texte | bestanden | `STORE.md` nennt „Paketlotse“ nur noch als Ordnernamen; `sheet.out.2` mit der Ankündigung ist weg |

## Neue Aufgaben
- **Paketlotse-M1** (zu N1, schwer) Scanner erfindet Sendungen aus dem Adressfeld. Das neue Muster für PostNL lässt „3 S…“ mit Leerzeichen und ganz ohne weitere Ziffern zu (`Carriers.swift` `spaced`, `detect`). Großgeschriebene Adressen mit Hausnummer 3 vor Stiege, Stuttgart, Salzburg reichen. Außerdem geht „Sendungsnummer 0123 4567 8901 23“ ohne Doppelpunkt weiterhin nicht: Das Wort klebt an der Nummer. Änderung: Dienst-Kürzel (3S, 1Z, JJD, JVGL) nur zusammengeschrieben zulassen, bei 3S mindestens 9 Ziffern danach; Wörter ohne Ziffer vom Zahlenblock trennen. Abnahme: Test: beide Adresszeilen → `autoPick` leer; „Sendungsnummer 0123 4567 8901 23“ → `01234567890123`; die drei alten Texte bleiben richtig.
- **Paketlotse-M2** Neuer Termin wird ignoriert. War das Paket gestern „In Zustellung“ und der Nutzer trägt danach „erwartet morgen“ ein, steht es trotzdem unter „Überfällig“ und fehlt im Wochenstreifen: `group` gibt bei älterem Eintrag immer `.overdue` zurück, ohne den Termin anzusehen. Vorher zählte der Termin. Änderung: Termin heute oder später geht vor. Abnahme: Test: „In Zustellung“ gestern + Termin heute → heute; + Termin morgen → unterwegs.
- **Paketlotse-M3** Weiße Seiten klären. Im Fotolauf 51000298134 blieben zwei Seiten weiß (5b, 5d); Ursache nur vermutet. Änderung: Fotolauf vom Endstand abwarten, bei Wiederholung Ursache suchen. Abnahme: Fotos 2, 5b, 5d und 6b vom Endstand zeigen Inhalt.
- **Paketlotse-M4** „Alle Daten löschen“ verspricht auch „Einstellungen“; Sprache, Aussehen und Erinnerungs-Schalter bleiben (`Views/ProfileView.swift` `deleteAll`). Änderung und Abnahme wie Startbahn-M3.


---

# Lauf 4, nachgeprüft 23.12.2026: Funktion bestanden, Noten 8/7/7/8/7, noch nicht fertig

## Funktion
# Paketlotse (Pakuno): Nachprüfung
**Lauf 4, 23.12.** · Zweig `claude/paket-leitbild` @ 0e262e026 · Pfade ab `Apps/Paketlotse/`. Nur Quelltext, Läufe und Fotos gelesen, nichts auf einem iPhone gesehen.

**Funktion: BESTANDEN**, außer den am iPhone zu öffnenden Webadressen. Mac-Lauf 51238187909: grün, 34 Tests, 0 Fehler. Unterschied zum Endstand nur `scripts/aktive_apps.txt`.

| ID | Ergebnis | Beleg |
|---|---|---|
| O1 „Heute wieder in Zustellung“ | behoben | `Sources/Models.swift:132` `canRepeatDelivery`; Taste in `Views/ShipmentDetailView.swift:86` und im Menü der Liste (`ShipmentsView.swift`). Schreibt einen zweiten Eintrag, danach Gruppe „heute“; heute schon eingetragen → keine Taste |
| P4, N4 Webadressen | offen (Gerät) | 12 Adressen weiter ungeprüft |
| P3, P5 | offen (Inhaber) | unverändert |

**Umbau gelesen:** Detail und Retoure sind neu gebaut. Alle früheren Felder und Knöpfe sind noch da (Code, Ort, Adresse, Frist, Stand, Dienst, Notiz, Löschen; Retoure mit Frist, abgeschickt, Nummer, Erstattung). Die Löcher stimmen mit „Noch 6 Tage“ überein. 234 Texte in 8 Sprachen, Platzhalter stimmen.
**Tests:** O1 prüft die echte Regel und denselben Eintrag, den die Taste schreibt, mit im Test gebauten Sendungen. Die Taste selbst drückt kein Test, und sie ist auf keinem Foto.

## Neue Aufgaben
- **Paketlotse-O2** (klein, neu) Beim Öffnen der Dienst-Seite ersetzt die App weiter den Inhalt der Zwischenablage (`Views/ShipmentDetailView.swift:116`), sagt es aber nicht mehr. Der alte Hinweis nannte es; der neue lautet nur „Es geht nur die Sendungsnummer an den Dienst“, und bei Paketen zur Abholung (`:69`) fehlt er ganz. Lösung: Hinweis in allen 8 Sprachen ergänzen, etwa „Die Nummer liegt danach in der Zwischenablage“, und auch unter „Bei DPD ansehen“ zeigen. Abnahme: Fotos 2c und 2d.

## Weißes Foto 2-sendungen: keine Ursache gefunden
Belegt:
- Nicht nur die Seite fehlt, sondern **auch die eigene Leiste unten**. Sichtbar ist nur die Statusleiste von iOS. Das Foto ist Byte für Byte gleich mit dem weißen Foto von Boerse.
- Dieselbe Seite mit denselben Beispieldaten, hell und deutsch, erscheint im selben Lauf hinter dem Plus-Blatt richtig (Foto 5d), ebenso englisch, dunkel und in größter Schrift. Eine Endlosschleife, die allein vom Inhalt abhängt, scheidet damit praktisch aus.
- Auf dem Start gibt es kein `ViewThatFits`, keinen Rückweg von gemessener Größe zu gespeichertem Wert und in der App selbst keine blockierende Arbeit (nur der Schlüsselbund-Zugriff des Kerns, siehe `Boerse.md`). `minimumScaleFactor` kommt nur im Abholschein vor (`Views/Brand.swift:133`), in einer senkrechten Anordnung, nicht in den bekannten schuldigen Mustern. Die Lochlinie misst nur und zeichnet, sie ändert keine Größe.

Nur Verdacht: ein Aussetzer beim ersten Bild. Es war das zweite Foto des Laufs, das erste brauchte 30 statt rund 10 Sekunden, der Mac war also langsam. Nächster Schritt: siehe `Boerse.md`.

## Nur am iPhone prüfbar
- 12 Webadressen, Abreißen des Scheins, „Einsetzen“ und „Scannen“ nebeneinander, Start aus dem beendeten Zustand (20-mal, nie weiß).

## Design (blind)
# Paketlotse (Pakuno) – Design-Blindprüfung
Noten: leicht/modern 8 · menschlich 7 · eigenständig 7 · Klarheit 8 · Handwerk 7

Stark: 3-abholen zeigt in einer Sekunde, worum es geht: Code groß, Frist, ein Knopf. 4-retouren ist aufgeräumt.
Schwach: Die Startseite sagt alles doppelt und fast alles fett. Außerhalb des Abholscheins ist es Systemschrift plus Magenta. (Die deutsche helle Startseite fehlt im Bildersatz; beurteilt nach 9-sendungen-en und 8-sendungen-dunkel.)

**Paketlotse-D1 – Startseite: jede Sache einmal** (9-sendungen-en, 8-sendungen-dunkel)
Stört: „Laufschuhe“ in Titel und Zeile, „heute“ in Titel, Wochenleiste, Überschrift und Tageskürzel; Winterjacke in Untertitel und Karte. Vier gleich fette Überschriften, letzte Zeile abgeschnitten.
Lösung: Titel „Heute kommt: Laufschuhe“ 30 pt, darunter „DHL · in Zustellung“ 15 pt #55606E, antippbar. Untertitel zur Abholung und Abschnitt „Heute erwartet“ entfallen. Danach Wochenleiste, dann Abholschein ohne Überschrift, dann „Unterwegs“ 15 pt normal #55606E. Status normal statt fett und nicht magenta. Magenta (#C41E6A) nur für heute, Frist und Hauptknopf.
Abnahme: „Laufschuhe“ und „Winterjacke“ je einmal; zwei Unterwegs-Zeilen vollständig.

**Paketlotse-D2 – Markenzeichen: der Schein wird abgerissen** (3-abholen, 2d-abholung-bearbeiten, 9-sendungen-en)
Stört: Die Punktreihe ist die beste Idee, aber unlesbar: sechs volle, ein leerer Punkt, keine Tage. Man hält sie für einen Fortschritt.
Lösung: Perforation = Tage bis zur Rücksendung. Jeder verstrichene Tag ist ein echtes Loch (weiß, Rand 1 pt #D5DAE0), jeder verbleibende ein Punkt 10 pt #C41E6A; unter erstem und letztem Punkt „heute“ und „Di. 29.“ 13 pt. Am letzten Tag nur noch ein Punkt. „Abgeholt“ reißt den unteren Abschnitt entlang der Punkte ab: er kippt 6° und fällt in 0,4 s weg, mit spürbarem Ruck; der Rest gleitet ins Archiv. Kante danach gezackt.
Abnahme: Tage am Schein ohne Text abzählbar; Bild des abgerissenen Scheins liegt vor.

**Paketlotse-D3 – Abholschein füllen** (3-abholen)
Stört: Über und unter dem Code je rund 100 pt Leere; „1 Sendung wartet auf dich“, Titel und Menüzahl sagen dasselbe.
Lösung: Code auf 76 pt, zwei Gruppen, eine Zeile, notfalls kleiner; Adresse links oben 17 pt mit Karten-Pfeil rechts (44 pt, öffnet Karten), Karte 260 pt hoch. Zeile „1 Sendung wartet“ entfällt.
Abnahme: Code füllt mindestens 85 % der Kartenbreite; „Abgeholt“ rückt in die Bildmitte.

**Paketlotse-D4 – Bearbeiten ohne Dopplung** (2d-abholung-bearbeiten)
Stört: Code, Adresse und Datum stehen im Schein und gleich darunter nochmals als Zeilen; die Einstellungen beginnen erst unter zwei Knöpfen.
Lösung: Werte im Schein direkt antippbar (Stift 15 pt rechts oben). Darunter nur „Bei DPD ansehen“ und Sendungsnummer. Der Hinweis zur DHL-App nur bei DHL und in einer Zeile.
Abnahme: 482 913 und Packstation 127 je einmal; Seite passt ohne Rollen.

**Paketlotse-D5 – Neue Sendung/Retoure: Knopf und Bild** (5-hinzufuegen, 4b-neue-retoure, 5c-nummer-mehrdeutig)
Stört: Graues „Speichern“ auf fast weiß ist kaum zu sehen. 5-hinzufuegen zeigt den englischen Tastatur-Hinweis von Apple samt grauem Kasten und verdeckt die halbe Seite.
Lösung: Gesperrter Knopf #E3E7EC mit Text #55606E, 52 pt hoch. „Scannen“ über das Nummernfeld stellen, darunter „oder Nummer einfügen“. Bild erst nach Schließen des Tastatur-Hinweises aufnehmen.
Abnahme: Knopfrand deutlich erkennbar; kein „Speed up your typing“.

**Paketlotse-D6 – Eine Sprache für Wege** (2c-sendung, 4-retouren)
Stört: Quadrate, Kreise und Punkte meinen je einen Verlauf; die fünf Quadrate und drei Kreise haben keine Beschriftung.
Lösung: Überall Linie 3 pt, Punkt 10 pt; letzter Punkt 14 pt. 2c: nur aktuelle Stufe und „Zugestellt“ 13 pt beschriften. 4: „abgeschickt“ und „Geld da“ unter Mitte und Ende, 13 pt. Quadrate entfallen.
Abnahme: gleiche Form auf beiden Bildern, jeder Weg hat ein benanntes Ziel.

# Lauf 5 (neue Oberfläche), nachgeprüft 23.12.2026: Funktion knapp nicht bestanden, Noten 9/9/9/8/8

# Paketlotse (Pakuno): Funktionsprüfung der neuen Oberfläche
23.12. · `claude/paket-leitbild` @ 6dace0c7f gegen 0e262e026 · Pfade ab `Apps/Paketlotse/`, V = `Sources/Views/`. Nur Quelltext, Tests, Protokoll und Fotos gelesen, nichts bedient.

**Urteil: NICHT BESTANDEN, knapp.** Keine Funktion tot oder verloren, kein schwerer Fehler. Zwei mittlere Punkte (Q1, Q2) sind vor der Freigabe zu beheben.
Lauf 51302295487 im Protokoll nachgesehen: 56 Tests, 0 Fehler; Unterschied zum Endstand in App, Kern, Skripten und Proxy nur `scripts/aktive_apps.txt`.

## Funktionen alt → neu (selbst nachverfolgt, Taste bis Speichern)
- **Da:** Begrüßung, Anlegen (Scan, Einfügen, Tippen, Dienstwahl, Name), Liste, Archiv, alle acht Stände, Herkunft, „Heute wieder in Zustellung“, Ansehen, Nummer kopieren, erwarteter Tag, Verlauf, Dienst, Notiz, Löschen, Wiederherstellen, Abholen samt Angaben und Helligkeit, Retouren mit allen Feldern, Erledigte, Ich, Sprache, Aussehen, fünf Erinnerungsschalter, Abo, Datenblatt, Alles löschen, Bezahlseite.
- **Halb:** Abholen und Retouren nach Mitternacht (Q1). **Tot / ungewollt weg:** nichts gefunden.
- **Gestrichen:** Wochenstreifen und Stationen-Strich ohne Verlust (Tag oder Stand steht als Wort da). Auswahlblatt: kein Weg verloren, von jedem Reiter aus geht beides, für die jeweils andere Art mit einem Reiterwechsel. Summe „noch zurückzuschicken“: Gesamtzahl weg, Beträge je Zeile da. Zahl am Reiter: Auf „Retouren“ sieht man nicht mehr, dass etwas abzuholen ist; der Start zeigt es.

## Offene Punkte
| ID | Schwere | Befund und Beleg | Lösung |
|---|---|---|---|
| Q1 | mittel | **Fristen bleiben nach Mitternacht stehen.** Nur der Start zeichnet beim Zurückkommen neu (V`ShipmentsView.swift:11,27`). `PickupView`, `ReturnsView` und `ShipmentDetailView` hängen nicht daran. Lag die App über Nacht offen auf „Abholen“, fehlt „Heute letzter Tag“, das Band hat einen Tag zu viel, VoiceOver nennt falsche Resttage; bei Retouren fehlt „Frist verpasst“. Das genannte Datum selbst stimmt. War schon vorher so. | In `AppNav` einen Wert `heute` führen, in `RootView` bei `scenePhase == .active` und `UIApplication.significantTimeChangeNotification` neu setzen, in allen vier Seiten lesen und als `now` weitergeben |
| Q2 | mittel | **Test-Erinnerung kommt zu spät.** Die Bezahlseite sagt „kündbar, spätestens 24 Stunden vor Ablauf“ (`pay.fine.trial`). Die Mitteilung kommt aber genau 6 Tage nach dem Kauf, also höchstens 24 Stunden vorher (V`Bezahlseite.swift:344-346`), und nennt keinen Weg zum Kündigen. Der Kern rechnet genauso (`Reminders.swift:94`). | Zwei Tage vorher erinnern: `testTage - 2` in Zeile 118-120 und 344-346, Text „endet in zwei Tagen. Kündigen: Ich, Abo verwalten“ in 8 Sprachen. An den Kern melden, betrifft weitere Apps |
| Q3 | klein | **Rückgängig kann Neueres löschen.** Nach „Ist angekommen“ in derselben Frist (5 s, mit VoiceOver 20 s) einen anderen Stand wählen oder wiederherstellen: Die Zeile bleibt stehen, ein Tipp überschreibt den neuen Eintrag (`Sources/PaketlotseApp.swift:81-91`, V`ShipmentDetailView.swift:136-141`, V`ShipmentsView.swift:352`). | In `setze` (sonst-Zweig), `nochmal` und bei jedem `reopen` vorher `nav.vergessen()` rufen; Test dazu |
| Q4 | klein | **Einmaliges Entfernen der Fristen trifft nicht genau.** (a) Ja, eine echte Frist kann verloren gehen: Wer die vorgeschlagenen 7 Tage geprüft und stehen gelassen hat, verliert Frist und Erinnerung ohne Hinweis (`Sources/Models.swift:196-209`). (b) Im TestFlight-Bau 256 wurde die Frist erst gesetzt, wenn die Zeile sichtbar wurde; mehr als 10 s nach dem Stand bleibt die geratene Frist stehen. | Im Bestand nicht unterscheidbar, kein weiterer Umbau. Im Store war die App nie: Wer den Testbau nutzt, prüft seine Abholfristen einmal von Hand |
| Q5 | klein | „Angaben ändern“ und „Notiz“: Herunterwischen verwirft Getipptes ohne Rückfrage (V`PickupView.swift:45`, V`ShipmentDetailView.swift:41-42`). Früher galt jede Eingabe sofort. | `.interactiveDismissDisabled(geaendert)` in beiden Blättern |
| Q6 | klein | Datenblatt unvollständig: Gespeichert werden auch Abholort und Adresse, Laden und Termine; genannt sind nur Nummern, Namen, Codes, Beträge, Notizen (`sheet.local.1`, ebenso `docs/paketlotse/privacy.html`). | „Abholorte, Läden, Termine“ ergänzen, 8 Sprachen und Webseite |
| Q7 | klein | „Geld erwartet bis“ wird als Mitternacht gespeichert (`Sources/Models.swift:271-273`), alle anderen Tage mittags. Auf Reisen nach Westen rückt der Tag um eins vor, „überfällig“ kommt zu früh. | Ergebnis durch `noon(...)` schicken; Test mit zweiter Zeitzone |
| Q8 | klein | Löschen über langes Drücken und VoiceOver-Aktion ohne Rückfrage und ohne Rückgängig (V`ShipmentsView.swift:284`, V`ReturnsView.swift:60`), war schon so. Es nimmt auch das Rückgängig einer anderen Sendung weg. Retouren lassen sich nur so löschen, im Bearbeiten fehlt der Weg. | Rückfrage wie im Detail; „Löschen“ in `ReturnEditor` |
| Q9 | klein | Nach oben getauschte Abholung bleibt bis zum Beenden der App oben, auch wenn eine andere heute abläuft (V`PickupView.swift:23`). | Beim Tippen auf den Reiter `pickupID = nil` |
| Q10 | klein | VoiceOver: Code im Startkopf und Detail als Zahl statt Ziffer für Ziffer (`CodeText`, V`Bausteine.swift:683`); „Heute: 3 Pakete“ und „Erledigt“ sagen nicht, ob auf oder zu. Bewegung reduzieren: Beim Stand „Unterwegs“ zieht das Band weiter ein, nur schneller (V`ShipmentDetailView.swift:132`). | `accessibilityLabel(T("pickup.code.spoken", …))`, `accessibilityValue` auf/zu, bei `ruhig` ohne Bandbewegung |
| Q11 | klein | Alte Worte: Hilfeseite nennt „Rücksendungen“ statt „Retouren“, beide Webseiten „Paketlotse“ statt Pakuno, `STORE.md:325` „Nummer liegt in der Zwischenablage“ (stimmt nicht mehr). | Texte angleichen |

## In Ordnung
- **Regeln:** Blickfang, Reihenfolge, Jahreswechsel im Archiv, Gratisgrenzen 5 und 2. Rückgängig gilt nach Reiterwechsel weiter. Bei zwei schnellen Abholungen gilt es nur für die letzte, nach Neustart gar nicht; dann hilft das Archiv. Achtung dort: Wiederherstellen setzt „Unterwegs“, ohne Code verschwindet die Sendung aus „Abholen“ (wie vorher).
- **Erinnerungen** planen nach Abholen, Rückgängig, Löschen und Fristwegfall neu (V`RootView.swift:36,46-49`). **Alte Daten:** gespeicherte Felder unverändert.
- **O2 behoben:** Ansehen lässt die Zwischenablage in Ruhe, kopiert wird nur auf Tippen (V`ShipmentDetailView.swift:164-177,204`). Eigener Netzaufruf: keiner.
- **Bezahlseite:** Preis, Zeitraum, Test, erste Abbuchung, Wiederherstellen, Links und Schließen da; Beispielpreise nur im Testbau. Kündigen über „Ich“.
- **Sprachen:** 8 vollständig (`check_strings.py` ohne Fehler). **Tippflächen** 44 und mehr, Ausnahme „Code fehlt“ mit rund 40. **Kleine iPhones:** Bild entfällt unter 700 Höhe, auf keinem Foto belegt.
- **Tests:** prüfen echte Regeln. Entfernt oder ersetzt wurden nur Tests zu Gestrichenem (Kopfsätze, Löcher, Stationsname, zwei Summen): berechtigt, nichts abgeschwächt. Es fehlen Mitternacht, Zeitzone, Q3, Erinnerungen nach Rückgängig; Tasten drückt kein Test.

## Nur am iPhone prüfbar
12 Webadressen der Dienste, Kamera, Einfügen-Knopf, Bandabriss, Zurückwischen, VoiceOver, Helligkeit, echte Mitteilungen, Kauf, iPhone SE, Release-Bau.
## Braucht den Inhaber
Ja zum neuen App-Symbol; Name, Anschrift und E-Mail auf Datenschutz- und Hilfeseite (dort noch Platzhalter); P3 echte Etiketten; P5 automatische Abfrage (Vertrag, Kosten).

# Paketlotse (Pakuno): Design-Blindprüfung, 51 Bilder
Leicht/modern 9 · Menschlich statt KI 9 · Eigenständig 9 · Klarheit 8 · Handwerk 8
**Urteil:** Sehr ruhig, sofort verständlich, klar eigene Welt (blaues Paket, rotes Klebeband, riesiger Code). Zur 9 bei Klarheit und Handwerk fehlen Sonderfälle: falscher oder unsichtbarer Hauptschritt, gekippte Rangfolge bei größter Schrift, ein Klebeband, das am letzten Tag voll aussieht.
**Muss bleiben:** weißer Grund ohne Karten; gezeichnete Pakete in verschiedenen Formen; Code in voller Größe (3-abholen); offener Karton für Retouren (5b); gestricheltes Paket im Leerzustand (2h); reine Wort-Menüleiste mit Plus; ein schwarzer Knopf; Rot nur für Klebeband und Warnungen; dunkle Fassung (12-*).
## Aufgaben nach Wirkung
**Paketlotse-D1 · Markenzeichen: Klebeband wird wirklich kürzer** (3d-abholen-letzter-tag, 3-abholen, 3b, 12-abholen-dunkel)
- Stört: Am letzten Tag ist das Band genauso breit und voll wie bei 7 Tagen (3d gegen 3). Der dringendste Zustand sieht am entspanntesten aus; die abgerissene Kante hat keine Bedeutung.
- Lösung: Ein Tag ist immer gleich breit: 52 pt (bei mehr als 7 Tagen Breite geteilt durch Tage). Band linksbündig, Höhe 20 pt, #FF6B4A wie heute, Risskante links, Rest der Zeile bleibt weiß, keine graue Spur. Tagesnamen bleiben unter ihrem Abschnitt. Beim ersten Öffnen am neuen Tag reißt links ein Abschnitt ab (0,35 s; bei „Bewegung reduzieren“ sofort kurz).
- Abnahme: 3d zeigt nur ein 52 pt kurzes Stück mit „Mi 23“; bei 3 Tagen 156 pt; 3-abholen unverändert.
**Paketlotse-D2 · Fehlender Code: richtiger Hauptknopf** (3c-abholen-ohne-angaben)
- Stört: „Code fehlt“, aber der schwarze Knopf sagt „Abgeholt“. „Frist eintragen“ sieht wie normaler Text aus, der Weg zum Code steckt in „Angaben ändern“.
- Lösung: Hauptknopf „Code eintragen“ (öffnet 3f mit Cursor im Feld Abholcode), darunter „Abgeholt“ als Textknopf 17 pt #10141F. „Angaben ändern“ entfällt hier. „Frist eintragen“ als Zeile mit Pfeil rechts, 44 pt hoch. Fehlt nur die Frist, bleibt „Abgeholt“ Hauptknopf.
- Abnahme: Auf 3c ist „Code eintragen“ der einzige schwarze Knopf, „Frist eintragen“ hat einen Pfeil.
**Paketlotse-D3 · Größte Schrift: Titel wieder am größten** (11-start-lange-namen-groesste-schrift, 11-bezahlseite-groesste-schrift)
- Stört: „Weihnachtsgeschenk für Tante Ingeborg“ schrumpft auf etwa 28 pt, die Zeile „Kinderbett“ darunter hat etwa 50 pt. „Pakuno Plus“ ist kleiner als sein Untertitel. Die Rangfolge steht kopf.
- Lösung: Titel nicht verkleinern, sondern mit Silbentrennung umbrechen (bis 4 Zeilen), mindestens so groß wie die Listenzeilen. „Pakuno Plus“ 44 pt. Auf 11-erkannt-groesste-schrift zusätzlich 16 pt Abstand zwischen „Anderen Dienst wählen“ und der Nummer (jetzt fast 0).
- Abnahme: Auf allen 11-Bildern ist der Titel der größte Text neben dem Code; nichts klebt aneinander.
**Paketlotse-D4 · Start mit Abholung: Code groß zeigen** (2b-start-abholung)
- Stört: Die App verspricht den Code „groß genug zum Vorzeigen“ (1-willkommen). Ist die Abholung das Hauptthema des Starts, steht er nur mit etwa 28 pt da, so klein wie in einer Listenzeile (2-start).
- Lösung: Code in derselben Schrift und Größe wie auf 3-abholen (etwa 72 pt, #10141F), 16 pt unter der Ortszeile, 32 pt bis zur Liste. Tippen öffnet Abholen. Kein Band und kein Knopf dazu; das bleibt auf Abholen.
- Abnahme: Code auf 2b so breit wie auf 3-abholen (etwa zwei Drittel der Breite), alle vier Zeilen und „Zugestellt“ bleiben sichtbar.
**Paketlotse-D5 · Hinzufügen: Auswahl und Knopf erkennbar** (6c-mehrdeutig, 6d-kamera-verweigert)
- Stört: 6c: DPD und Hermes haben Pfeile wie zum Weiterblättern, „Anderer Dienst“ keinen, darunter ein grauer Speichern-Knopf; unklar, ob man wählt oder weitergeht. 6d: „Einstellungen öffnen“ ist der wichtigste Schritt, sieht aber wie Fließtext aus.
- Lösung: 6c: Auswahlkreise links (22 pt, wie auf 7-bezahlseite) bei DPD und Hermes, Pfeile dort weg; „Anderer Dienst“ mit Pfeil rechts. Nach der Wahl wird Speichern schwarz. 6d: „Einstellungen öffnen“ als schwarzer Hauptknopf (volle Breite, Höhe wie überall), 32 pt darunter das Nummernfeld.
- Abnahme: 6c zeigt zwei leere Kreise und genau einen Pfeil; 6d hat genau einen schwarzen Knopf.
**Paketlotse-D6 · Bezahlseite entschlacken** (7-bezahlseite)
- Stört: Der vollste Bildschirm der App: vier Zeilen Tabelle, zwei davon „ja / ja“ ohne Unterschied, dazu drei graue Kleintexte; die Pakete kleben am X.
- Lösung: Zeilen „Alle Erinnerungen“ und „Werbefrei, ohne Konto“ streichen. Ein Satz 15 pt im vorhandenen Textgrau ersetzt sie und „Ohne Plus bleiben …“: „Erinnerungen, werbefrei und ohne Konto: immer gratis.“ Pakete 16 pt tiefer. Preise, Tag-6-Hinweis und Abbuchungsdatum bleiben unverändert. Der Satz „Beispielpreise, nur für Bildschirmfotos“ darf nie in die Kundenfassung.
- Abnahme: Tabelle mit zwei Zeilen, darunter ein Satz, sichtbare Luft bis zum Knopf.
Kein Handlungsbedarf: Kamera, Archiv, Ich, Datenseite, Retouren, Sendung, Übersetzungen (10-*), dunkle Bilder.


---
# Runde 6 (23.12.)

# Paketlotse (Pakuno): Funktionsprüfung Runde 6
23.12. · `claude/paket-leitbild` @ ad16980ed gegen 6dace0c7f · Pfade ab `Apps/Paketlotse/`, V = `Sources/Views/`. Nur Quelltext, Tests, Protokolle und Fotos gelesen, nichts bedient.

**Urteil: BESTANDEN.** Kein schwerer und kein mittlerer Fehler. Q1 bis Q3 und Q5 bis Q11 sind im Quelltext behoben, vier kleine Punkte sind neu oder übrig (R1 bis R4).

## Alte Punkte
| ID | Stand | Beleg |
|---|---|---|
| Q1 | behoben | `AppNav.heute` (`Sources/PaketlotseApp.swift:76-82`) wird beim Zurückkommen, bei der iOS-Meldung zum Tageswechsel und bei neuer Zeitzone gesetzt (V`RootView.swift:96-110`). Start, Abholen, Retouren, Sendung und Archivtitel lesen es; keine Seite rechnet Fristen noch mit eigener Uhrzeit. Zeitumstellung: von Mittag zu Mittag gezählt (`Sources/Models.swift:277`), auch Chile stimmt. Neuseeland: siehe R2 |
| Q2 | behoben | Satz und Mitteilung nehmen denselben Wert (V`Bezahlseite.swift:88-92,131-133,376`): Tag 5 von 7, also 48 Stunden vor dem Ende, 24 Stunden bleiben zum Kündigen. Weg „Ich“, „Abo verwalten oder kündigen“ gibt es wirklich, auch ohne Plus (V`ProfileView.swift:111`). Schreibfehler im Text: R1 |
| Q3 | behoben | Jeder neue Stand, Wiederherstellen und Löschen laufen über `AppNav` (`PaketlotseApp.swift:112-127`); kein anderer Weg schreibt am „Rückgängig“ vorbei. Das einer anderen Sendung bleibt |
| Q4 | vereinbart so | unverändert |
| Q5 | behoben | V`PickupView.swift` und V`ShipmentDetailView.swift`: `interactiveDismissDisabled`, nur wenn etwas geändert ist. Das X verwirft weiter ohne Frage, das ist üblich |
| Q6 | behoben | `sheet.local.1` in 8 Sprachen, `docs/paketlotse/privacy.html` deutsch und englisch |
| Q7 | behoben | `Models.swift:271-273`. Früher gespeicherte Geldtage bleiben auf Mitternacht: nur Testfassung, nur auf Reisen nach Westen, bedeutungslos |
| Q8 | behoben | Rückfrage bei langem Drücken und VoiceOver (V`ShipmentsView.swift`, `SendungsMenue`; V`ReturnsView.swift:35-38`), „Löschen“ in der Retoure mit Rückfrage (V`ReturnsView.swift:167-198`) |
| Q9 | behoben | `PaketlotseApp.swift:85-88`, V`Bausteine.swift` (`Leiste`); auch an einem neuen Tag |
| Q10 | behoben | Code Ziffer für Ziffer, „ausgeklappt/eingeklappt“, kein Bandeinzug bei „Bewegung reduzieren“ (V`ShipmentsView.swift`, `KopfBild`) |
| Q11 | behoben | Hilfe, Datenschutz und `STORE.md:325` angeglichen; Rest in R4 |

## Offene Punkte
| ID | Schwere | Befund und Beleg | Lösung |
|---|---|---|---|
| R1 | klein | **Doppelter Punkt in der Test-Mitteilung.** `shortDay` endet deutsch und französisch in den meisten Monaten auf einen Punkt, danach folgt der Satzpunkt: „endet am Mi. 30. Dez.. Wenn du …“ (V`Bezahlseite.swift:96`, `Sources/L10n.swift:59`, `pay.notification`). Der Test sucht nur, ob das Datum vorkommt | In Zeile 96 `tag(…, .long)` wie auf der Bezahlseite nehmen („30. Dezember 2026“); im Test auf „..“ prüfen |
| R2 | klein | **Berlin eingetragen, in Neuseeland geöffnet:** Von Ende Oktober bis Anfang April ist Berliner Mittag dort 0 Uhr am Folgetag. Frist, Band und Erinnerung liegen dann einen Tag zu spät, also in der ungünstigen Richtung. Betroffen sind nur Uhren mit 13 oder 14 Stunden Vorsprung (Neuseeland, Samoa, Tonga). Gespeichert bleibt der Tag richtig, zu Hause stimmt alles wieder. Wer dort ist, holt in Berlin nichts ab: keine Sperre. Der Kommentar „in jeder Zeitzone derselbe Tag“ (`Models.swift:281`) stimmt nicht, der Test lässt den Fall aus | So lassen, Kommentar berichtigen. Ganz sauber nur mit gespeichertem Kalendertag statt Uhrzeit |
| R3 | klein | **Band ragt kurz über den Rand.** Bleiben am neuen Tag noch 7 bis 13 Tage, rückt das volle Band für den Abriss um ein Feld nach rechts und steht rund 0,75 s bis in den Bildschirmrand (V`Paket.swift`, `BandStueck.path` und `BandTrennung.path`, `versatz: 1` bei `felder == voll`). Danach stimmt es. Auf keinem Foto | In `BandStueck` `x0` und `x1` auf höchstens `r.maxX` begrenzen, Trennstriche jenseits davon weglassen |
| R4 | klein | Ladentext sagt weiter „offene Rücksendungen“ (`STORE.md:56`), App und Hilfe „Retouren“ | Angleichen, vor dem Einreichen |

## Unterschied durchgesehen, in Ordnung
- **„Code eintragen“:** „Abgeholt“ bleibt ohne Code erreichbar, auf Abholen direkt darunter (Bilder 3c, 11-abholen-ohne-code), auf der Sendungsseite ebenso, dazu über langes Drücken. Ort, Adresse und Frist erreicht man weiter: Der Knopf öffnet dasselbe Blatt. Nachbar: „Abgeholt“ bleibt Hauptknopf.
- **Bandlänge:** 1 Tag ein Feld, 3 drei, 7 volle Zeile, 8 bis 14 geteilte Zeile, mehr als 14 oder abgelaufen kein Band. Bilder 3d, 3i, 3j und Quelltext stimmen überein. 7 Tage haben je Tag rund 50 statt 52, sonst passten sie nicht.
- **Silbentrennung:** alle 8 Sprachen; ohne Silbenverzeichnis oder bei Kunstwörtern wird die Schrift kleiner wie früher. Gespeicherter Name und VoiceOver bleiben ohne Trennzeichen. Langer Name bleibt durch Antippen änderbar.
- **Dienstwahl:** Kreis wählen, dann „Speichern“; „Anderer Dienst“ geht weiter. **Alte Daten:** gespeicherte Felder unverändert; neu ist nur ein Merker, wann das Band zu sehen war, „Alles löschen“ entfernt ihn.
- **Kern:** genau der Erinnerungs-Fix samt Text in 8 Sprachen, gleich wie `e5e4f9f78`. Testdauer 3 → Tag 1, 7 → Tag 5, 14 → Tag 12, immer 48 Stunden vorher; Bezahlseite, Zeitleiste und Mitteilung nehmen denselben Wert. Nur bei 2 Tagen Test wären es 24 Stunden.

## Tests
- 56 alte Namen alle noch da, 13 neue, zusammen 69. Verschwunden: keiner. Inhaltlich ersetzt: `testFreeFeaturesAreMarkedFree`, berechtigt (Zeilen gestrichen) und nicht schwächer. `testDeleteAllResetsSettings` erweitert.
- Die neuen prüfen echte Regeln. Schwach: `testLongWordsAreHyphenated` lässt eine Sprache ohne Trennung still durch. Kein Test löst die iOS-Meldung um Mitternacht aus oder drückt Tasten.
- **Lauf 51316722409:** Prüfstand `0ff059a14` unterscheidet sich von ad16980ed nur in `scripts/aktive_apps.txt` (selbst verglichen). Grün laut Aufzeichnung des Erbauers; das Protokoll liegt nicht vor, „69 Tests, 0 Fehler“ und die Zuordnung zum Prüfstand habe ich also nicht selbst gesehen. Belegt ist `0ff059a14` für den Foto-Lauf. Der neue Kern-Test lief laut Erbauer nie: einmal laufen lassen, bevor der Fix in andere Apps geht.

## Nur am iPhone prüfbar
Mitternacht bei offener App, echte Mitteilungen, Kauf, Bandabriss (R3), Zeiger im Codefeld, Wegwischen gesperrt, VoiceOver, „Bewegung reduzieren“, Kamera, Einfügen, Release-Bau. „Abholen“ blieb beim Foto-Lauf laut Erbauer einmal über 20 Sekunden leer: beim ersten Öffnen darauf achten.
## Braucht den Inhaber
Ja zum App-Symbol; Name, Anschrift, E-Mail auf den Webseiten (noch Platzhalter); P3 echte Etiketten; P5 automatische Abfrage.


# Paketlotse (Pakuno) – Design-Blindprüfung

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

**Gesamt:** Sehr ruhig, weiß, ohne Karten, mit einem Hauptknopf je Bild. Gezeichnete Pakete und Klebeband gibt es in keiner anderen App des Hauses. Zur 9 im Handwerk fehlen nur die Punkte unten.

**Muss bleiben:** Riesiger Abholcode (3-abholen). Klebeband als Frist, das kürzer wird (3-abholen, 3i, 3d). Paketformen mit und ohne Klebeband, offener Karton für Retouren, gestrichelter Karton im Leerzustand (2-start, 5-retouren, 2h-leer). Liste ohne Kästen, Rot nur bei Problemen (2d, 2f). Reine Text-Menüleiste mit rundem Plus. Dunkle Fassung (12-*). Große Schrift ohne Zierrat (11-abholen).

## Aufgaben nach Wirkung
**Paketlotse-D1 – Markenzeichen: Der Kopf zeigt die echte Zahl** · 2e-start-drei, 2g-start-heute-offen
- Stört: Über „Heute: 3 Pakete“ steht genau ein Paket, dasselbe wie bei „Heute: Laufschuhe“ (2-start). Das stärkste Bild der App sagt hier das Falsche.
- Lösung: So viele Pakete nebeneinander, wie heute kommen, jedes in der Form seiner Sendung. Linksbündig ab 25 pt, gemeinsame Grundlinie, Abstand 12 pt. 1 Paket wie bisher (Breite 136 pt), 2 Pakete je höchstens 110 pt, 3 Pakete je höchstens 86 pt breit (Reihe wie in 7-bezahlseite). Ab 4: drei Pakete, dahinter „+2“ in 22 pt halbfett, #10151F. Wird eines als angekommen gemeldet, verschwindet es aus der Reihe. Höhe des Kopfes bleibt 97 pt, nichts darunter verschiebt sich.
- Abnahme: 2e und 2g zeigen drei verschiedene Pakete, 2-start eines, ein neues Bild mit fünf zeigt drei und „+2“.
**Paketlotse-D2 – Klebeband nur für Fristen** · 9-ich, 12-ich-dunkel, 13-klein-ich
- Stört: Dasselbe Band heißt bei Abholungen „so viele Tage bleiben“ (voll = gut), hier „alle Plätze belegt“ (voll = Grenze). Das schwächt das Markenzeichen und macht die Einstellungen zum lautesten Bild.
- Lösung: Band entfernen. Zeile „Aktive Sendungen“ links, „5 von 5“ rechts, 17 pt, gleicher Aufbau und gleiche Zeilenhöhe (54 pt) wie „Offene Retouren“, dort „2 von 2“. Darunter ein Satz in 15 pt, #5B6272: „Ein Platz wird frei, sobald eine Sendung zugestellt ist.“ Der Zusatz zu Plus entfällt, „Plus ansehen“ steht direkt darunter.
- Abnahme: Kein Orange auf 9-ich; beide Grenzen stehen als gleich gebaute Zeilen untereinander.
**Paketlotse-D3 – Größte Schrift auf Willkommen und Bezahlseite** · 11-willkommen-groesste-schrift, 11-bezahlseite-groesste-schrift
- Stört: Willkommen endet mitten im Satz („Sendungen gratis,“) direkt über dem Knopf, ohne Hinweis auf mehr Text. Auf der Bezahlseite bleibt der Knopf bei etwa 17 pt, während der Text daneben mehr als doppelt so groß ist.
- Lösung: Bei Bedienungshilfen-Größen auf Willkommen nur „Alle Pakete und Retouren in einer Liste.“ zeigen; der Preishinweis unter dem Knopf wandert ans Ende des rollbaren Textes. Fußbereich mit derselben Trennlinie wie auf der Bezahlseite. Knopftext der Bezahlseite wächst wie bei „Abgeholt“ (11-abholen) mit, höchstens zweizeilig, Zeile darunter mindestens 22 pt.
- Abnahme: Kein Satz endet am Knopf; beide Knöpfe sind so groß beschriftet wie in 11-abholen.
**Paketlotse-D4 – Bezahlseite: jede Angabe einmal** · 7-bezahlseite, 13-klein-bezahlseite
- Stört: Gratiswoche dreimal vor dem Knopf und nochmals darin, Jahrespreis dreimal, Abbuchungstag zweimal. Drei graue Absätze machen die sonst luftige App hier zur Textseite; der letzte stößt an den Fuß.
- Lösung: Abbuchungstag und Preis nur unter dem Knopf (13 pt). Kleingedrucktes kürzen auf „Verlängert sich automatisch. Kündbar bis 24 Stunden vor Ablauf.“ Erinnerungssatz direkt darüber, 13 pt. „Erinnerungen, werbefrei und ohne Konto: immer gratis.“ bleibt unter der Tabelle.
- Abnahme: Datum steht einmal; auf 7-bezahlseite endet der Text mindestens 24 pt über der Trennlinie. Preis und Bedingungen bleiben vollständig lesbar.
**Paketlotse-D5 – Nummer einfügen mit einem Tipp** · 6-kamera, 6d-kamera-verweigert
- Stört: Der Leerzustand verspricht „füge die Nummer aus der Versandmail ein“ (2h-leer), hier steht nur ein blasses Feld „Sendungsnummer“; die untere Bildhälfte ist leer.
- Lösung: Rechts in der Feldzeile die Apple-Einfügetaste „Einfügen“, 44 pt hoch, Text #10151F auf #EEF1F6, Eckenradius 22 pt. Feldzeile 56 pt hoch. Verschwindet, sobald eine Nummer im Feld steht. Sonst nichts ergänzen.
- Abnahme: „Einfügen“ ist auf 6-kamera und 6d ohne Tippen ins Feld sichtbar und stößt nicht an den Platzhalter.
**Paketlotse-D6 – „Nichts abzuholen“ ohne Sackgasse** · 3e-abholen-leer
- Stört: Der Text verlangt, den „Stand“ zu setzen, sagt aber nicht wo. Einziger Leerzustand der drei Bereiche ohne Knopf (2h und 5c haben einen).
- Lösung: Text „Liegt ein Paket bereit? Wähle es aus und trage den Code ein.“ Darunter im Abstand von 28 pt Hauptknopf „Paket auswählen“ (57 pt, #10151F), öffnet die offenen Sendungen und danach „Angaben ändern“. Ohne offene Sendung heißt er „Sendung hinzufügen“.
- Abnahme: 3e zeigt Titel, höchstens zwei Zeilen Text und einen Knopf an derselben Stelle wie 5c.


# Paketlotse (Pakuno): Funktionsprüfung Runde 7
23.12. · `243612e04` gegen `ad16980ed` · Pfade ab `Apps/Paketlotse/`, V = `Sources/Views/`. Nur Quelltext, Tests, Protokoll und Fotos gelesen, nichts bedient.

**Urteil: BESTANDEN.** Nichts Schweres, nichts Mittleres offen. R1 bis R4 behoben, fünf kleine Punkte (S1 bis S5).

## Alte Punkte
| ID | Stand | Beleg |
|---|---|---|
| R1 | behoben | `ganzesDatum` (`Sources/L10n.swift:72`) in V`Bezahlseite.swift:105`; Rücksendefrist mit `fullDay` (`Sources/PaketlotseApp.swift:298`). In den deutschen Texten folgt nur in diesen zwei Mitteilungen ein Satzpunkt auf ein Datum; bei der Abholfrist steht es in Klammern |
| R2 | behoben wie empfohlen | Kommentar `Sources/Models.swift:296-297` stimmt jetzt. Verhalten unverändert (Neuseeland, Samoa, Tonga im Winter ein Tag zu spät), bewusst so |
| R3 | behoben | `min(r.maxX, …)` in `BandStueck`, Striche jenseits des Rands entfallen (V`Paket.swift`); Test mit Zwischenschritten. Bewegung selbst nicht gesehen |
| R4 | behoben | `STORE.md:56,329` „Retouren“ |

## Offene Punkte
| ID | Schwere | Befund und Beleg | Lösung |
|---|---|---|---|
| S1 | klein | **Falsches Paket gewählt lässt sich nicht über den Stand zurücknehmen.** Mit Code gilt eine Sendung immer als Abholung (`Sources/Models.swift:131`: Stand oder Code). Wer danach den Stand auf „Unterwegs“ setzt, sieht sie weiter unter „Abholen“, bis er auch den Code löscht. Alte Regel, durch „Paket auswählen“ leichter zu erreichen; ein „Rückgängig“ gibt es dort nicht | In `setze` (V`ShipmentDetailView.swift`): Wechsel von „Liegt zur Abholung“ auf „Unterwegs“ oder „In Zustellung“ leert Code und Frist. Test dazu. Nicht in `eintragen`, sonst verlöre auch das Wiederherstellen den Code |
| S2 | klein | **„Ich“ nach Ablauf von Plus:** „7 von 5“, darunter „Ein Platz wird frei, sobald eine Sendung zugestellt ist“ (V`ProfileView.swift:58-71`). Dann müssen es drei sein. Der Satz steht außerdem direkt unter den Retouren, für die er nicht gilt. Die Grenze selbst ist richtig: alles bleibt nutzbar, nur Neues ist gesperrt | Satz nur bei höchstens 5 zeigen, sonst „Neue Sendungen gehen wieder, sobald weniger als 5 aktiv sind.“ Den Satz direkt unter die Sendungszeile setzen |
| S3 | klein | **Ladentext und Hilfe versprechen den Test für beide Abos:** „Jahr oder Monat, 7 Tage gratis testen“ (`STORE.md:56,92,126,162,198,234,270,306`, `docs/paketlotse/support.html:12`). Vorgesehen ist er nur fürs Jahr (`APP.md:12`). Die Bezahlseite selbst ist richtig, sie liest das Angebot von Apple | „Jahr (7 Tage gratis testen) oder Monat“ in 8 Sprachen und in der Hilfe, vor dem Einreichen |
| S4 | klein | **Leere Abholseite ohne offene Sendung:** „Wähle es aus …“, der Knopf heißt aber „Sendung hinzufügen“, es gibt nichts zu wählen (V`PickupView.swift:73-74`, Bild 3k) | Eigener Satz: „Liegt ein Paket bereit? Füge es hinzu und trage den Code ein.“ |
| S5 | klein | **Einfügen ohne Nummer:** Steht im kopierten Text keine, landet der ganze Text im Feld, mit Erfolgsgefühl; nach Dienstwahl ließe er sich speichern (`Sources/Carriers.swift:188`, V`AddShipmentView.swift:247-261`). War schon vorher so, das X löscht ihn | Ohne Treffer und länger als 35 Zeichen: Feld leer lassen und sagen „Keine Sendungsnummer gefunden“ |

## Unterschied durchgesehen, in Ordnung
- **Einfügen:** Ohne Antippen fragt die App nur `hasStrings`, liest nie. Neu geprüft beim Zurückkehren und bei Änderung der Zwischenablage (V`AddShipmentView.swift:22,78,79`). Knopf 44 hoch, bei größter Schrift unter dem Feld.
- **Paket wählen:** nur offene, noch nicht abholbereite Sendungen, nichts doppelt, kein Archiviertes. Bis „Speichern“ ändert sich nichts, das X bricht ab. Nachbar braucht keinen Code. Nach Abbruch beim Anlegen bleibt kein Merker hängen.
- **Bilderreihe:** 0 bis 3 gezeichnet, danach „+n“, passt ab 320 Breite. Zahl folgt „angekommen“ und „Rückgängig“. Auf dem SE und bei sehr großer Schrift ohne Bilder, die Zahl steht im Titel.
- **Bezahlseite:** Abbuchungsbetrag ist der größte Preis; Testdauer, erste Abbuchung, Preis, Zeitraum, Verlängerung und Kündigung am Knopf, auch beim Monatsabo; ohne Test „Jetzt starten“ und kein Abbuchungstag. Wiederherstellen, Bedingungen, Datenschutz da. Kein Verstoß gegen Apples Abo-Regeln gefunden.
- **„Nur das Foto“:** Steht nirgends. Pakuno schickt kein Foto: Aus `Apps/Paketlotse/Sources` wird weder `AnalysisClient` noch `ScanFlowView` benutzt, also gehen auch Sprache, Land und Kennung nicht hinaus. „Weder gespeichert noch übertragen“ (`sheet.local.2`, Kamera-Text, `privacy.html:9`) stimmt; auf Antippen geht nur die Nummer an den Dienst.
- **Bedienhilfen und Sprachen:** Kopf als ein Satz vorgelesen, „+2“ verborgen; „Bewegung reduzieren“ in Bilderreihe und Band beachtet; Tippflächen mindestens 44. 240 Texte in allen 8 Sprachen, Platzhalter gleich.

## Tests und Lauf
- 69 alte Namen alle noch da, 11 neue, zusammen 80; keiner verschwunden. `testTrialReminderMatchesTheSentence` erwartet nun das ausgeschriebene Datum: berechtigt, nicht schwächer. Die neuen prüfen echte Regeln, auch Abbruch, Speichern ohne Code und 8 Sprachen. Kein Test tippt durch die Blätter, prüft den Nachbarn im neuen Weg oder „7 von 5“.
- **Lauf 51381189771 selbst gelesen:** grün, Prüfstand `f602c5636`, 80 Tests, 0 Fehler. App-Ordner und `Packages` sind mit `243612e04` identisch (gleiche Git-Kennung `95168f285` und `c7631cc2e`). 37 Testnamen fehlen im gekürzten Protokoll, die Summe 80 passt.
- **`testTrialReminderLeavesTimeToCancel` lief wirklich** und bestand (17:38:46), Kern 106 Tests, 0 Fehler. Der Schritt darf dort rot sein, ohne den Lauf rot zu machen: Beleg ist das Protokoll, nicht das Grün.

## Nur am iPhone prüfbar
Keine iOS-Rückfrage beim Öffnen und Einfügen; Zeiger im Codefeld, auch wenn bei der allerersten Sendung zugleich die Mitteilungs-Frage erscheint; Kauf, Test und Ablauf; Mitteilungen; Bandabriss; VoiceOver; „Número de seguimiento“ neben dem Einfüge-Knopf auf schmalen iPhones mit großer Schrift (könnte abgeschnitten sein, kein Foto).
## Braucht den Inhaber
In App Store Connect 7 Tage Test nur beim Jahresabo (die allgemeine `docs/EINRICHTUNG.md:68` nennt 3 Tage). Wie zuvor: Ja zum App-Symbol, Name und Anschrift auf den Webseiten, P3 echte Etiketten, P5 automatische Abfrage.

## Design Runde 7
| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

**Begründung:** Weißer Grund, keine Karten, ein schwarzer Hauptknopf, gezeichnete Pakete mit Klebeband: sofort erkennbar, kein KI-Standard, keiner anderen App des Hauses ähnlich. Klarheit 8 wegen der Einzelansicht (4b, 4c). Handwerk 8 wegen der Bezahlseite in größter Schrift (11) und der doppelten Pakete (2g).

**Muss bleiben:** Abholcode als größtes Element (3, 2b, 13-klein-abholen) · Klebeband als Fristleiste mit Abrisskante, ein Stück je Tag (3, 3d, 3i, 3j) · Pakete in verschiedenen Formen, offener Karton für Retouren, gestrichelter Umriss für leer (5b, 2h) · Koralle nur am Klebeband und bei knapper Frist, Rot nur bei Problemen (2d) · Menüleiste nur aus Wörtern plus rundem Knopf · Linien statt Karten · ehrliche Bezahlseite (7) · dunkle Fassung (12-start-fuenf, 12-abholen).

## Aufgaben nach Wirkung (Maße in pt)

**Paketlotse-D1 (Markenzeichen): Klebeband ist überall die Abholfrist** (2b-start-abholung, 13-klein-start-abholung, 4b-sendung-abholbereit)
- Stört: Das stärkste eigene Zeichen fehlt genau dort, wo dasselbe Paket mit derselben Frist groß gezeigt wird. In 2b und 4b steht die Frist nur grau in 15 pt.
- Lösung: Dasselbe Bauteil wie in 3-abholen übernehmen (Höhe 20, #FF6B4A, Abrisskante links, volle Breite, Tage darunter). In 2b 16 unter dem Code, danach 32 bis zur Liste; in 4b zwischen Code und „Abgeholt“. Graue Zeile dort auf „Packstation 127“ kürzen, „Abholen bis Dienstag, 29. Dez.“ in 17 halbfett über das Band. Nur beim groß gezeigten Paket, nie in Listenzeilen. In größter Schrift weiterhin nur Text.
- Abnahme: 2b, 4b und 3 zeigen für die Winterjacke dasselbe Band mit 23 bis 29; je Bildschirm höchstens ein Band; auf 13-klein-start-abholung bleiben mindestens zwei Listenzeilen ganz sichtbar.

**Paketlotse-D2: Einzelansicht, ein Schritt statt vier Zeilen** (4b-sendung-abholbereit, 4c-sendung-nochmal)
- Stört: Unter dem Knopf stapeln sich mittig „Bei DHL ansehen“, „An DHL geht nur die Nummer.“ und „Angaben ändern“ bzw. „Ist angekommen“, in wechselndem Grau und Schwarz. In 4c steht „In Zustellung“ direkt über dem Knopf „Heute wieder in Zustellung“: Das liest sich wie doppelt. Der Code in 4b ist mit rund 28 nur halb so groß wie in 3.
- Lösung: Unter dem Hauptknopf höchstens eine zweite Aktion (17, #10151F): 4b keine, 4c „Ist angekommen“. „Bei DHL ansehen“ wird eine Zeile der Liste direkt unter „Nummer“, Pfeil rechts, darunter 13 grau „An DHL geht nur die Nummer.“. „Angaben ändern“ in 4b ins Menü „…“. In 4c Stand-Zeile „In Zustellung seit gestern“. Code in 4b so groß wie in 3. 4-sendung bleibt, wie es ist.
- Abnahme: Zwischen Hauptknopf und nächster Linie steht in 4b nichts, in 4c genau eine Zeile; Code in 4b und 3 gleich breit; 4c nennt „seit gestern“.

**Paketlotse-D3: Bezahlseite in größter Schrift** (11-bezahlseite-groesste-schrift)
- Stört: Der feste Fuß nimmt rund ein Drittel der Höhe ein und schneidet „pro Monat“ beim Monatspreis ab. Die Auswahlkreise schweben neben der dritten bzw. zwischen zwei Zeilen statt neben dem Namen.
- Lösung: Ab den Bedienungshilfen-Größen nur den Knopf fest unten lassen, der Abbuchungstext rückt in den Lauftext direkt unter die beiden Preise. Kreis 24, an der ersten Zeile („Jährlich“, „Monatlich“) ausgerichtet. Preis und Zeitraum in eine Zeile: „9,99 € pro Jahr“, „1,99 € pro Monat“.
- Abnahme: Beide Preise samt Zeitraum ohne Scrollen ganz lesbar, Kreis auf Höhe des Namens, Abbuchungstext vollständig direkt unter den Preisen.

**Paketlotse-D4: Aufgeklappte Pakete nicht doppelt zeichnen** (2g-start-heute-offen)
- Stört: Dieselben drei Pakete stehen groß oben und gleich darunter noch einmal klein; Abholcode und Probleme rutschen nach unten.
- Lösung: Beim Aufklappen gleiten die großen Pakete in ihre Listenzeilen, die große Reihe fällt weg. Titel „Heute: 3 Pakete“ rückt 16 unter das Datum (wie 2c), Pfeil nach oben rechts neben dem Titel (17, #5B6270) zum Zuklappen.
- Abnahme: Jedes Paket ist genau einmal zu sehen, „Bücher für Lena“ steht ganz über der Menüleiste.

**Kleine Beobachtungen ohne Aufgabe:** 5-retouren beginnt mit rund 60 pt Leerraum über dem Betrag, stört aber nicht beim Lesen. 13-klein-start ist blasser als 13-klein-start-fuenf, offenbar mitten in der Einblendung aufgenommen: nur neu fotografieren. Die graue Fläche in 6-kamera ist vermutlich das fehlende Kamerabild des Testgeräts und nicht gewertet.


# Paketlotse (Pakuno): Funktionsprüfung Runde 8
24.12. · `1323db613` gegen `243612e04` · Pfade ab `Apps/Paketlotse/`, V = `Sources/Views/`. Nur Quelltext, Tests, Protokoll und 16 Fotos gelesen, nichts bedient.

**Urteil: BESTANDEN.** Nichts Schweres, nichts Mittleres offen. S2 bis S5 behoben, S1 bis auf einen Randfall. Fünf kleine Punkte (T1 bis T5); **T1 muss vor dem ersten Hochladen erledigt sein.**

## Alte Punkte
| ID | Stand | Beleg |
|---|---|---|
| S1 | im Kern behoben, Randfall offen (T2) | `waehleStand` (`Sources/PaketlotseApp.swift:164-180`) leert Code und Frist, aufgerufen in V`ShipmentDetailView.swift:182`. Rest: aus „Zugestellt“ heraus greift es nicht |
| S2 | behoben | `platzSatz` (`Sources/Models.swift:233`), direkt unter der Sendungszeile (V`ProfileView.swift:62-67`), Bild 9e |
| S3 | behoben | `STORE.md:56,92,126,162,198,234,270,306`, `docs/paketlotse/support.html:12` |
| S4 | behoben | `abholLeer` (`Sources/Models.swift:238`), V`PickupView.swift:69-82` |
| S5 | behoben | `fieldText` (`Sources/Carriers.swift:192`), V`AddShipmentView.swift:260-267`, Bild 6f. Danach liest der Scanner weiter (`:377`) |

## Offene Punkte
| ID | Schwere | Befund und Beleg | Lösung |
|---|---|---|---|
| T1 | klein, aber Pflicht vor dem Hochladen | **`Resources/PrivacyInfo.xcprivacy:11-21` nennt nur die Einstellungen.** Der Kern liest Datei-Zeitstempel (`Packages/PhotoCore/…/AI/ResultCache.swift:40-41,62-65`) und ist in der App enthalten, auch wenn sie ihn nicht nutzt. Apple kann das beim Hochladen bemängeln (ITMS-91053). War schon vorher so, in Runde 7 nicht genannt; kein Nutzer merkt es | `NSPrivacyAccessedAPICategoryFileTimestamp` mit Grund `C617.1` ergänzen, wie `Apps/GainPlate/Resources/PrivacyInfo.xcprivacy:40-43` |
| T2 | klein | **Rest von S1:** Eine zugestellte Sendung mit altem Code auf „Unterwegs“ oder „In Zustellung“ gestellt, erscheint wieder unter „Abholen“. `needsPickup` ist bei Zugestelltem immer falsch (`Models.swift:131`), also bleibt der Code stehen (`PaketlotseApp.swift:166`). Nach „Wiederherstellen“ (`:183`) steht der Stand schon auf „Unterwegs“, ihn noch einmal zu wählen tut nichts (V`ShipmentDetailView.swift:168`). Ausweg: „In Zustellung“ wählen oder Code löschen | In `waehleStand` die Bedingung `s.needsPickup \|\| !s.pickupCode.isEmpty`. „Wiederherstellen“: den letzten Stand vor „Zugestellt“ eintragen statt immer „Unterwegs“. Test mit zugestellter Sendung |
| T3 | klein | **Betrag wird still zu nichts:** „49,95,“ oder „49,,95“ speichert 0 (V`ReturnsView.swift:250`, `Models.swift:256`), das Geld fehlt dann in der Summe. „1,299“ (englische Schreibweise, etwa eingefügt) wird 1,30 (`Models.swift:251-252`). Alt | Lässt sich eine Eingabe nicht lesen: Hinweis unter dem Feld, „Speichern“ gesperrt. Einzelnes Komma mit drei Ziffern dahinter wie beim Punkt als Tausender lesen |
| T4 | klein | **„Alle Daten löschen“** lässt schon zugestellte Mitteilungen mit Paketnamen in der Mitteilungszentrale stehen (`PaketlotseApp.swift:231-234` entfernt nur geplante). Alt | Zusätzlich `removeDeliveredNotifications` für Kennungen mit `paket.` |
| T5 | klein | **„Nur auf diesem iPhone gespeichert“** (`me.datasheet.footer`, `docs/paketlotse/privacy.html:7`, `STORE.md:52`): Mit eingeschalteter iCloud-Sicherung liegen die Daten auch dort; im Code ist nichts davon ausgenommen | Ein Satz auf der Datenschutzseite und unter „Was gespeichert wird“, 8 Sprachen |

## Unterschied durchgesehen, in Ordnung
- **Rückgängig:** Stand, Verlauf, Code und Frist kommen genau zurück. Danach geänderte Namen, Notizen oder Termine bleiben. Ein neuer Eintrag derselben Sendung lässt das Angebot verfallen, das einer anderen bleibt; gelöscht oder „alles gelöscht“: nichts kommt zurück. Mit VoiceOver 20 statt 5 Sekunden.
- **Band und Fristen:** Band bis 14 Felder (heute mitgezählt), sonst nur der Satz; abgelaufen ebenso. Alle drei Stellen rechnen mit demselben „heute“, neu um Mitternacht, beim Zurückkommen und bei neuer Zeitzone. Ausnahme Neuseeland, Samoa, Tonga wie bekannt.
- **„Angaben ändern“:** im Menü „…“ nur bei Abholungen, dazu Tippen auf Code oder Band; ohne Code öffnet es gleich das Codefeld. Auf „Abholen“ steht der Knopf weiter sichtbar.
- **„Heute: n Pakete“:** aufgeklappt jedes Paket genau einmal; bei einem Paket führt der Kopf zur Sendung. Alle Knöpfe haben ein Ziel.
- **Vorher und nachher verglichen:** keine Funktion verloren. „Bei … ansehen“ ist bei Abholung, zweitem Zustelltag und Zugestelltem jetzt eine Zeile. Datenfelder unverändert, alte Daten lesbar. Gratisgrenze 5 und 2 unverändert, Vorhandenes bleibt nutzbar.
- **Datenschutz:** kein Aufruf ins Netz in `Sources`, weder Auswertung noch Gerätekennung des Kerns. Hinaus geht nur die Nummer, auf Tippen, im Browser. „Weder gespeichert noch übertragen“ stimmt für die Kamera. Beim Löschen bleibt nur ein innerer Merker (`paket.deadlinesChecked`) ohne Nutzerdaten; die Erinnerung vor Testende bleibt, wie das Abo auch: richtig.
- **Abo:** „ohne Abo“ steht nirgends im Ladentext, nur „Kein Wochenabo“, das stimmt. Test je Abo aus Apples Angebot (V`Bezahlseite.swift:44,48`), Muster nur beim Jahresabo.
- **Bedienhilfen:** Code Ziffer für Ziffer, Frist und Resttage werden vorgelesen; Tippflächen mindestens 44; „Bewegung reduzieren“ blendet über. 4 neue Texte in allen 8 Sprachen mit gleichen Platzhaltern. Größte Schrift und SE auf den Bildern ohne Abgeschnittenes.

## Tests und Lauf
- Testdatei: 168 Zeilen dazu, **keine gelöscht oder geändert**. Alle 80 alten Namen da, 8 neue, zusammen 88. Sie prüfen echte Regeln (Rückgängig samt Verlauf, echte Gratisgrenze, gemessene Bandhöhe). Nicht geprüft: T2, Auf- und Zuklappen, Tastendrücke.
- **Lauf 51520770028 selbst gelesen:** grün, 88 Tests, 0 Fehler (Auftrag 159224343655), Prüfstand `17729f47d`. App-Ordner `c5d3d992c` und `Packages` `c7631cc2e` sind mit `1323db613` gleich. 42 Testnamen fehlen im gekürzten Protokoll, die Summe passt. Kern-Tests übersprungen (Kern unverändert).

## Nur am iPhone prüfbar
Gleiten und Überblenden, Bandabriss, VoiceOver nach dem Aufklappen, Menü „…“, „Rückgängig“, Kamera, Einfügen ohne Rückfrage, Mitteilungen, Kauf und Ablauf.
## Braucht den Inhaber
In App Store Connect 7 Tage Test nur beim Jahresabo (`docs/EINRICHTUNG.md:68` nennt 3). Wie zuvor: Ja zum App-Symbol, Name, Anschrift und E-Mail auf den Webseiten, P3 echte Etiketten, P5 automatische Abfrage.

## Design Runde 8
Geprüft: Übersicht aller 94 Bilder, rund 60 davon einzeln (hell, dunkel, klein, größte Schrift, FR/ES/PL). Maße in pt, abgelesen am 414 breiten Bild.

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

**Muss bleiben:** Riesiger Abholcode als Hauptfigur (3-abholen, 2b-start-abholung). Rotes Klebeband als Frist, links abgerissen, ein Stück je Tag, wird kürzer (3-abholen → 3i → 3d). Gezeichnete blaue Kartons in verschiedenen Formen; Karton ohne Band = nur hinzugefügt, offener Karton = Retoure (2-start, 5-retouren). Weißer Grund ohne Karten, nur ein schwarzer Knopf, Leiste nur aus Wörtern. Ehrliche Bezahlseite (7-bezahlseite). Dunkel (12-start-abholung-dunkel) und klein (13-klein-start-abholung) sind sauber: nichts ändern.

## Aufgaben nach Wirkung
**Paketlotse-D1 – Markenzeichen auch bei Retouren** (5-retouren, 12-retouren-dunkel, 13-klein-retouren)
Stört: Das Klebeband ist das Beste an der App, fehlt aber bei der zweiten echten Frist. „Zurückschicken bis Do. 31. Dez.“ ist nur eine fette Zeile; wie knapp es ist, sieht man nicht.
Lösung: Nur bei der nächsten noch nicht abgeschickten Retoure 8 pt unter der Fristzeile das vorhandene Band zeigen: ab Textkante (x 99) bis zum rechten Rand (290 breit), 12 hoch, #FF6B4A, links gezackt, 1 pt Fuge je Tag. Gleiche Regel wie bei „Abholen“: ab 7 Tagen volle Breite, darunter 1/7 je Tag. Keine Tageszahlen darunter. Ab 3 Tagen Fristzeile im selben Rot wie auf 3i. Bei größter Schrift weglassen, wie auf „Abholen“. **Abnahme:** Auf 5-retouren hat „Kleid, Größe 38“ genau ein Band, „Stiefel“ (schon abgeschickt) keines; in einem Bild mit 2 Resttagen ist es sichtbar kurz.
**Paketlotse-D2 – Überfälliges Paket braucht einen Knopf** (2d-start-probleme, 11-start-lange-namen-groesste-schrift)
Stört: Die App fordert „Stand prüfen“, aber als graue 16-pt-Zeile hinter „Überfällig“. Das wichtigste Paket des Tages hat keine erkennbare Handlung, darunter bleibt ein Drittel leer.
Lösung: Zeile kürzen auf „DHL · Überfällig“. 20 pt darunter der vorhandene schwarze Knopf (volle Breite, 57 hoch, #10141D, Text weiß 17 halbfett) „Bei DHL ansehen“; er öffnet dieselbe Seite wie in der Sendung. Liste beginnt 28 pt darunter. Nur wenn das Paket oben überfällig ist oder ein Problem hat, sonst kein Knopf auf dem Start. **Abnahme:** 2d zeigt genau einen schwarzen Knopf unter der Überschrift; 2-start, 2e und 2i bleiben ohne.
**Paketlotse-D3 – „Abgeholt / Rückgängig“ sagt nicht, welches Paket** (3d-abholen-letzter-tag)
Stört: Unten steht „Abgeholt“, oben steht „Winterjacke“ weiter mit Code und Knopf „Abgeholt“. Das liest sich, als hätte der Tipp nicht gewirkt oder das falsche Paket getroffen.
Lösung: Links den Namen nennen: „Kaffeebohnen abgeholt“ (17, #10141D, eine Zeile, Name bei Platzmangel mit … kürzen, „abgeholt“ nie). „Rückgängig“ rechts unverändert. **Abnahme:** In der Zeile über der Leiste steht der Name des gerade erledigten Pakets, nicht der des oben gezeigten.
**Paketlotse-D4 – Leere Seiten ohne Karton, Seitenanfang springt** (3e-abholen-leer, 3k, 5c-retouren-leer, 5-retouren)
Stört: „Nichts unterwegs“ (2h-leer) hat den schönen gestrichelten Karton; „Nichts abzuholen“ und „Keine Retoure offen“ sind nur Text und Knopf auf leerem Weiß. Zudem beginnt „Abholen“ bei 78, „Retouren“ erst bei rund 125 mit leerem Streifen darüber.
Lösung: Gleicher Strich wie 2h, 96 hoch, linksbündig, Oberkante 78: bei Abholen hoher Karton mit gestricheltem Etikett, bei Retouren offener Karton. Überschrift 28 pt darunter, Rest unverändert. In 5-retouren den Betrag auf Oberkante 78 hochziehen. **Abnahme:** 2h, 3e und 5c wirken als Dreiergruppe; beim Wechsel Abholen/Retouren beginnt der Inhalt auf derselben Höhe.
**Paketlotse-D5 – Verwaister Pfeil bei größter Schrift** (11-start-heute-offen-groesste-schrift)
Stört: Der Auf-/Zuklapp-Pfeil fällt allein in eine eigene Zeile unter „Heute: 3 Pakete“ und wirkt wie ein Fehler; daneben sind Kopierzeichen und Auswahlpfeile (11-sendung-groesste-schrift) winzig gegen 40-pt-Text.
Lösung: Bei Bedienungshilfen-Größen den Pfeil durch die Textzeile „Einklappen“ / „Alle zeigen“ ersetzen (Nebentext-Größe, #5B6172, mindestens 44 hoch). Kopierzeichen und Auswahlpfeile dort mit der Schrift bis 28 pt mitwachsen lassen. **Abnahme:** Kein Zeichen steht allein in einer Zeile; Kopierzeichen ist mindestens halb so hoch wie die Ziffern daneben.
**Paketlotse-D6 – Zugestelltes Paket nennt den Zustelltag nicht** (4d-sendung-zugestellt, 8-archiv)
Stört: Die Liste zeigt „Mi. 23. Dez.“, die Einzelseite nur „Hinzugefügt So. 20. Dez.“. Gerade das gesuchte Datum fehlt.
Lösung: Über „Hinzugefügt“ eine Zeile „Zugestellt“ mit Tag rechts, gleiche Schrift wie die Nachbarzeile, Tag in #10141D. **Abnahme:** 4d zeigt „Zugestellt · Mi. 23. Dez.“, gleich wie 8-archiv.


# Paketlotse (Pakuno): Funktionsprüfung Runde 10
24.12. · `bdb56d209` gegen `1323db613` · Pfade ab `Apps/Paketlotse/`, V = `Sources/Views/`. Nur Quelltext, Tests, Protokoll und 13 Fotos gelesen, nichts bedient.

**Urteil: BESTANDEN.** Nichts Schweres, nichts Mittleres offen. T1, T4, T5 behoben, T2 und T3 bis auf Randfälle. Fünf kleine Punkte (U1 bis U5), keiner hält das Hochladen auf.

## Alte Punkte
| ID | Stand | Beleg |
|---|---|---|
| T1 | behoben | `Resources/PrivacyInfo.xcprivacy:13-20`, C617.1, dazu CA92.1. Ein Test liest die Datei aus der gebauten App |
| T2 | im Kern behoben, Rest U2 | `waehleStand` (`Sources/PaketlotseApp.swift:178-195`), `wiederherstellen` (`:199-205`): letzter Stand mit seinem alten Tag |
| T3 | im Kern behoben, Rest U1 | `MoneyInput` (`Sources/Models.swift:246-300`), Sperre V`ReturnsView.swift:163`, Hinweis `:226-231`, Bild 5e |
| T4 | behoben | `loescheAlles` (`Sources/PaketlotseApp.swift:281-284`), aufgerufen in V`ProfileView.swift:160` |
| T5 | behoben | `sheet.local.4` in 8 Sprachen, V`ProfileView.swift:127,185`, `privacy.html:7,23`, `STORE.md` in allen 8 Beschreibungen, Bild 9c |

**T3 nachgerechnet** (Regel in Python nachgebaut, nicht die App selbst): 385.425 Beträge von 0,01 bis 999.999 in neun Schreibweisen (Punkt, Komma, Hochkomma, feste und schmale Leerzeichen; mit und ohne €): keiner falsch, keiner gesperrt. 1.299 und 1,299 = 1299 · 1.234,50 = 1234,5 · 0,5 = 0,5 · 1 299,50 und 1’299.50 = 1299,5.

## Offene Punkte
| ID | Schwere | Befund und Beleg | Lösung |
|---|---|---|---|
| U1 | klein | **Vier oder mehr Nachkommastellen werden still angenommen:** „1.29900“ (Komma vergessen) wird 1,30 € statt 1.299,00 (`Models.swift:261-268`). War vorher auch so; der falsche Betrag steht sichtbar in der Liste. „49,950“ wird jetzt 49.950 (Folge der gewollten Tausender-Regel). Umgekehrt gesperrt, mit Hinweis: „49,-“, „1´299“, arabische Ziffern; praktisch nur eingefügt oder mit arabischer Tastatur | In `value`: mehr als zwei Nachkommastellen = nicht lesbar (`bruch.count <= 2`), im Test „0,125“ zu den unlesbaren. „´“ wie „’“ behandeln, „,-“ und „,–“ am Ende weglassen |
| U2 | klein | **Rest von T2:** Zugestelltes mit altem Code auf „Problem“, „Verzögert“ oder „Zustellversuch“ gestellt (abgeholt, aber beschädigt) steht mit altem Code wieder unter „Abholen“; liegt die Frist noch vorn, kommt auch die Erinnerung. `waehleStand` leert nur bei „Unterwegs“ und „In Zustellung“ (`PaketlotseApp.swift:181`), `needsPickup` zählt jeden Code (`Models.swift:131`). Ausweg: Code löschen | War die Sendung nicht mehr offen, Code und Frist bei jedem Stand außer „Liegt zur Abholung“ leeren, umkehrbar wie jetzt. Test dazu |
| U3 | klein | **Hilfeseite passt nicht mehr:** „Unter Retouren auf Plus tippen“ (`docs/paketlotse/support.html:10`), aber bei leerer Liste gibt es dort kein Plus mehr (V`ReturnsView.swift:23`). Der Knopf „Retoure eintragen“ steht groß da. Nebenbei: `STORE.md:324,326` nennt `TimelineRow` und `PickupSlip.swift`, die es nicht mehr gibt | „Unter Retouren auf „Retoure eintragen“ oder das Plus tippen“. Die zwei Verweise berichtigen |
| U4 | klein | **Unlesbarer Betrag mit VoiceOver:** Hinweis erscheint, „Speichern“ wird gesperrt, angesagt wird nichts (V`ReturnsView.swift:226`). Beim Nummernfeld gibt es eine Ansage (V`AddShipmentView.swift:269`). Durch Weiterwischen ist der Hinweis zu finden | Beim Wechsel zu „nicht lesbar“ den Satz ansagen, wie dort |
| U5 | klein | **Portugiesisch gemischt:** neuer Satz „O app não consegue ler…“ (`pt.lproj:271`), sonst teils „A app“, „esta app“, dazu du und Sie nebeneinander (`:55,66,76,93`). Die Mischung ist alt, der Satz neu | Durchgehend „a app“ und eine Anrede; am besten ein Muttersprachler |

## Unterschied durchgesehen, in Ordnung
- **Retouren-Band:** rechnet Mittag zu Mittag mit demselben „heute“ wie alles andere, neu um Mitternacht, beim Zurückkommen und bei neuer Zeitzone. Heute = 1 Feld, ab sechs Resttagen alle sieben. Überfällige und Abgeschickte tragen keins, die nächste laufende übernimmt es. Bilder 5 und 5d stimmen.
- **Knopf bei Problemen:** Titel, Seite und Nummer stammen aus derselben Sendung (`Sources/Anzeige.swift:201-208`); alle zwölf Dienste haben eine Adresse. Der Hinweis „nur die Nummer“ wird VoiceOver mitgegeben. Ob jede Seite antwortet, wurde nicht abgerufen.
- **Wiederherstellen und Rückgängig:** alle sieben offenen Stände, ohne Verlauf „Unterwegs“; „In Zustellung“ von voriger Woche steht unter Überfällig, nicht unter Heute. Neuere Einträge, Löschen und andere Sendungen wie bisher sicher.
- **Ohne Plus bei leerer Liste:** jeder Leerstand hat seinen Knopf mit derselben Gratisprüfung. Grenzen 5 und 2 unverändert.
- **Nachbar ohne Code:** kein „Code fehlt“, kein leerer Knopf; „Angaben ändern“ bleibt auf „Abholen“ und im Menü. „Einklappen“ gehört zur Fläche des Kopfs, VoiceOver liest den Zustand.
- **Verloren gegangen:** nichts Wesentliches. „Code fehlt“ auf „Abholen“ ist nicht mehr antippbar (der Knopf darunter tut es). Mit Kamera ersetzt „Neu scannen“ das Kreuz und leert dabei auch den Namen. Keine toten Knöpfe, Datenfelder unverändert, alte Daten lesbar.
- **Datenschutz:** kein Netzaufruf in `Sources`. „Alle Daten löschen“ erfasst jeden Schlüssel, den die App selbst mit Nutzerdaten schreibt, und beide Arten Mitteilungen; es bleiben nur innere Merker, die Erinnerung ans Testende und das Abo.
- **Laden und Bezahlseite:** Test in allen 8 Sprachen nur beim Jahresabo, Dauer im Betrieb aus Apples Angebot je Abo (V`Bezahlseite.swift:42-49`). Kein Wochenabo, stimmt.
- **Bedienhilfen:** neue Knöpfe 48 hoch, übrige 44 und mehr. 251 Texte je Sprache, keiner fehlt, Platzhalter gleich, keiner ungenutzt. Größte Schrift und iPhone SE: Knöpfe und Namen ganz.

## Tests und Lauf
- 88 alte Namen alle da, 16 neue, zusammen 104. Sie prüfen echte Regeln. `testUndoNeverRemovesNewerEntries`: eine Zeile geändert, **berechtigt**: Sie prüfte nebenbei das alte Ziel „Unterwegs“; der Kern (kein altes „Rückgängig“ überschreibt Neueres) ist unverändert, die neue Erwartung sogar strenger. Nicht geprüft: U1, U2, Tastendrücke; die Mitteilungszentrale ist nachgebaut.
- **Lauf 51591898429 selbst gelesen:** grün, 104 Tests, 0 Fehler (Auftrag 159459713796), Prüfstand `58e6b8c28`. App-Ordner `5c76f24af` und `Packages` `c7631cc2e` gleich `bdb56d209`. 56 Testnamen fehlen im gekürzten Protokoll, die Summe passt. Kern-Tests übersprungen (Kern unverändert).

## Nur am iPhone prüfbar
VoiceOver (auch: wird das Kreuz im Nummernfeld ohne Kamera gefunden, V`AddShipmentView.swift:236`?), „Bewegung reduzieren“, Mitteilungszentrale nach dem Löschen, Einfügen, Kamera, Kauf, Dienst-Seiten im Browser.
## Braucht den Inhaber
In App Store Connect 7 Tage Test nur beim Jahresabo (`docs/EINRICHTUNG.md:68` nennt 3). Name, Anschrift und E-Mail auf den Webseiten. Ja zum App-Symbol, P3 echte Etiketten, P5 automatische Abfrage.

## Design Runde 9
Grundlage: Übersicht aller 108 Bilder, davon 64 einzeln in voller Größe (hell, dunkel, klein, größte Schrift, FR/ES/PL).

| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

**Begründung:** Weißer Grund, keine Karten, ein Hauptknopf, gezeichnete Pakete und das Klebeband als Tageszähler: im Haus verwechselt das niemand. Start und Abholen sind in 2 Sekunden klar (`2-start`, `3-abholen`). Abzüge: Retouren sagen „Zurückschicken“, zeigen aber keine Handlung; Fehler sehen aus wie normaler Text; Sucher zu klein; bei größter Schrift fehlt das Markenzeichen. Im Übrigen nichts überlappend oder falsch umbrochen, Dunkel sauber.
**Muss unbedingt bleiben:** Klebeband mit gezackter Abrisskante, ein Stück je Tag (`3-abholen`, `3i`, `3d`) · Paketzeichnungen, gestrichelt wenn leer, offen bei Retouren (`2h-leer`, `5b`) · Code als größtes Element · Korallrot nur für Band und Frist · reine Text-Menüleiste mit schwarzem Plus · Listen ohne Kästen · ehrliche Bezahlseite (`7-bezahlseite`) · Rückgängig-Zeile (`3d`).

## Aufgaben nach Wirkung
**Paketlotse-D1 (Markenzeichen) – Code so breit wie das Band** · `3-abholen`, `2b-start-abholung`, `4b-sendung-abholbereit`, `1-willkommen`, `12-abholen-dunkel`, `13-klein-abholen`
- Stört: Die App verspricht „groß genug zum Vorzeigen“, der Code endet aber bei 264 von 364 pt Breite. Das Band darunter läuft voll durch, rechts bleibt ein Loch; Code und Band wirken wie zwei Teile statt wie ein Etikett.
- Lösung: Schriftgröße so berechnen, dass der Code die volle Inhaltsbreite füllt (sechs Ziffern bei 364 pt: rund 100 pt), Obergrenze 104 pt, Untergrenze 56 pt, einzeilig, gleiche Schrift, Farbe unverändert (#10151E, dunkel #F4F7FD). Linke und rechte Ziffernkante bündig mit dem Band. Abstand Code zu „Abholen bis“ 16 pt. Längere Codes werden kleiner, kürzere enden an der Obergrenze. Codes in Listen bleiben klein.
- Abnahme: In `3-abholen` enden „3“ und Bandende auf derselben Linie (höchstens 4 pt Abweichung); in `13-klein-abholen` bleibt „Angaben ändern“ ohne Rollen sichtbar.
**Paketlotse-D2 – Retoure mit sichtbarer Handlung** · `5-retouren`, `5d-retouren-zwei-tage`, `12-retouren-dunkel`, `13-klein-retouren`
- Stört: „Zurückschicken bis Sa. 26. Dez.“ steht rot da, doch nichts zeigt, wo man „erledigt“ sagt; auch kein Pfeil verrät, dass die Zeile sich öffnet. Darunter 300–400 pt leer. Abholen löst denselben Fall mit einem Knopf.
- Lösung: Nur bei der Retoure mit der nächsten Frist 14 pt unter dem Band den Knopf „Abgeschickt“, ab Textspalte (x = 99 pt) bis zum rechten Rand, 48 pt hoch, #10151E mit weißer Schrift 17 pt halbfett (dunkel umgekehrt). Weitere Retouren ohne Knopf. Nach dem Tippen dieselbe Rückgängig-Zeile wie in `3d`.
- Abnahme: Auf `5-retouren` genau ein schwarzer Knopf im Inhalt, direkt unter dem Band des Kleids; „Stiefel“ hat keinen.
**Paketlotse-D3 – Sucher groß genug zum Zielen** · `6-kamera`, `12-neue-sendung-dunkel`
- Stört: Der Sucher ist nur 247 pt hoch, unter dem Nummernfeld liegen 330 pt tote Fläche. Die wichtigste Eingabe wirkt wie ein Platzhalter; im Dunkeln ist er ein heller graublauer Block, die lauteste Fläche der App.
- Lösung: Sucher auf 420 pt Höhe (kleines Gerät 280 pt), Radius 20 pt; Hinweis und Nummernfeld rücken darunter. Fläche, solange kein Kamerabild da ist: hell #E8ECF3 mit Zeichen #10151E, dunkel #1B222D mit Zeichen #F4F7FD.
- Abnahme: Sucher nimmt fast die halbe Bildhöhe ein, unter dem Nummernfeld höchstens 160 pt leer, im Dunkelbild keine helle Fläche.

**Paketlotse-D4 – Fehler als Fehler erkennbar** · `5e-betrag-unlesbar`, `6f-keine-nummer-gefunden`
- Stört: Beide Meldungen stehen in normalem Schwarz, 15 pt, wie ein Hinweis; „49,,95“ und die Linie bleiben unverändert, der Knopf ist grau. Man sieht nicht sofort, warum es nicht weitergeht.
- Lösung: Meldung im vorhandenen Problem-Rot #B3261E (dunkel #FF8A7A, wie in `12-start-probleme-dunkel`), 15 pt halbfett, 8 pt unter dem Feld; Linie unter Feld und Meldung 1,5 pt in derselben Farbe. Kein Kasten, kein Symbol. Text kürzen: „Bitte so schreiben: 49,95“.
- Abnahme: Je genau eine rote Meldung samt roter Linie am betroffenen Feld, einzeilig.

**Paketlotse-D5 – Band auch bei größter Schrift** · `11-abholen-groesste-schrift`, `11-sendung-abholbereit-groesste-schrift`
- Stört: Paket und Band fallen beide weg, übrig bleibt reiner Text; dabei sind in `11-abholen` rund 150 pt frei. Gerade wer schlecht sieht, verliert die schnellste Anzeige der Frist.
- Lösung: Band ohne Tagesbeschriftung wieder einsetzen, 24 pt hoch, volle Breite, 12 pt unter „Abholen bis Mi. 30. Dez.“, 20 pt über dem Knopf. Paket darf wegfallen.
- Abnahme: Beide Bilder zeigen sieben Bandstücke zwischen Datum und „Abgeholt“; „Angaben ändern“ bleibt in `11-abholen` über der Menüleiste.

Keine sechste Aufgabe: Archiv, Einstellungen, Bezahlseite, Leerzustände und Übersetzungen (`8`, `9`, `7`, `2h`, `10-…`) stören nicht.


# Paketlotse (Pakuno): Funktionsprüfung nach Lauf 10
25.12. · `a44c48ee7` gegen `bdb56d209` · Pfade ab `Apps/Paketlotse/`, V = `Sources/Views/`. Quelltext, Tests, Protokoll und 25 Fotos gelesen, nichts bedient.

**Urteil: NICHT BESTANDEN, wegen eines mittleren Punkts (V1).** Nichts Schweres. U1 bis U5 sind behoben. Beim Umbau ist für Sehende keine Funktion verloren gegangen, für VoiceOver eine Ansage (V2). V1 ist mit wenigen Zeilen zu beheben.

## Alte Punkte
| ID | Stand | Beleg |
|---|---|---|
| U1 | behoben | `Sources/Models.swift:256-268`. Regel nachgebaut: 1.513.936 Schreibweisen richtiger Beträge, keine falsch, keine gesperrt. „49,-“ = 49, „1´299“ = 1299, „1.29900“ und „0,125“ gesperrt mit Hinweis |
| U2 | behoben | `Sources/PaketlotseApp.swift:214-231`: aus dem Archiv leert jeder Stand außer „Liegt zur Abholung“ Code und Frist, 5 s umkehrbar (VoiceOver 20 s). Eine noch offene Abholung behält bei „Problem“ ihren Code |
| U3 | behoben | `docs/paketlotse/support.html:10`; die toten Verweise in `STORE.md` sind weg |
| U4 | behoben | V`ReturnsView.swift:330`, nicht angehört |
| U5 | behoben | in `pt.lproj` kein „o app“ und kein „tu/teu“ mehr gefunden; kein Muttersprachler |

## Offene Punkte
| ID | Schwere | Befund und Beleg | Lösung |
|---|---|---|---|
| V1 | **mittel** | **Geschätzter Geldtag steht als Tatsache da.** „Ich hab’s abgeschickt“ setzt still heute + 14 Tage (`PaketlotseApp.swift:175-180`). Danach steht „Geld bis Fr. 8. Jan.“, ab dem 15. Tag rot „Geld überfällig seit Fr. 8. Jan.“ und „Frag beim Laden nach.“ (`Sources/Anzeige.swift:539-546`, Foto 22). Dass es eine Schätzung ist, steht nur im Blatt hinter „Ändern“ (V`ReturnsView.swift:348`). Vorher ging jeder durch dieses Blatt, und die Zeile hieß „Geld bis … **erwartet**“. `SOLL.md:22` verlangt das Wort „erwartet“. Das Paket ist oft Tage unterwegs, also ist Rot am 15. Tag häufig falsch | Nach dem Tippen und solange `refundBy` gleich `defaultRefundBy(sentAt)` ist: „Geld erwartet bis etwa 8. Jan.“ mit „Schätzung: 14 Tage“; nach dem Tag nicht rot, sondern „Geld sollte da sein. Schau nach.“ Rot nur bei selbst eingetragenem Tag. 8 Sprachen, Test. Kein neues Datenfeld nötig |
| V2 | klein | **Einzelansicht liest den Abholcode nicht mehr vor.** Der Code ist für VoiceOver versteckt (V`PickupView.swift:40`), die Ansage des Kopfs nennt nur Name, Lage und Ort (V`ShipmentDetailView.swift:72`). Vorher war es ein eigener Knopf mit Code und Frist. Bei „Problem“ mit Code fehlt auch die Frist; ist sie vorbei, steht sie dort für niemanden mehr. Ausweg: „Abholen“ und Start lesen beides | `codeGesprochen` und `fristGesprochen` an die Ansage hängen, dazu „Kopieren“ als Aktion. Bei Problem mit abgelaufener Frist den Satz zeigen |
| V3 | klein | **VoiceOver-Aktion „Kopieren“ leert die Zwischenablage,** wenn kein Code da ist (Code fehlt oder Nachbar): V`PickupView.swift:179` ohne Bedingung | Aktion nur, wenn `codeZumKopieren` nicht leer ist |
| V4 | klein | **Schneller Doppeltipp trifft den nächsten Schritt.** In den Zeilen fehlt eine Sperre (V`ReturnsView.swift:136`, V`PickupView.swift:227`): „Hab’s abgeschickt“ wird an derselben Zeile sofort zu „Geld ist da“. Bleibt die Zeile an ihrem Platz, gilt die Retoure beim zweiten Tippen als erledigt und das Geld fehlt in der Summe. Bei Abholungen rückt die nächste nach. „Rückgängig“ nimmt genau den Irrtum zurück | Zeilenknöpfe nach einem Tippen etwa 0,6 s sperren |
| V5 | klein | **Erwarteter Tag:** statt der Zeile „Erwartet am, Tag eintragen“ nur noch im Menü „…“ oder durch Tippen auf „Unterwegs“, ohne sichtbares Zeichen (V`ShipmentDetailView.swift:83,116`). Ist er gesetzt, steht „Kommt Mi. 30. Dez.“ statt „erwartet“ (`Anzeige.swift:274-276`); der Tag stammt aber vom Nutzer | Pfeil oder „Tag eintragen“ an der Lagezeile, „Erwartet …“ statt „Kommt …“ |
| V6 | klein | **Alt:** Ohne Betrag fragt die Erinnerung „Sind 0,00 € zurück auf deinem Konto?“ (`PaketlotseApp.swift:393`) | ohne Betrag „Ist das Geld für … zurück?“ |

## Funktionsliste nachgeprüft
Eigene Liste aller Knöpfe, Menüs und VoiceOver-Aktionen aus den alten Ansichten gezogen und mit den neuen verglichen. Jede Zeile der Bauer-Liste ist verdrahtet.
- **Start:** Kopf, Code, Problemknopf, „weitere abholen“, Archiv, „Ich“, leere Seite, Plus. Die Pakete von heute stehen jetzt einzeln in der Liste, das Klappen entfällt. „Neu“ ganz unten, keine Sendung fehlt oder steht doppelt.
- **Abholen:** jeder Knopf erledigt genau sein Paket; Auswählen, Anlegen mit Codefrage, Ändern, Helligkeit wie bisher. Sperre beim großen Knopf vorhanden.
- **Sendung:** Name, Stand mit Nachfrage, Dienst, Nummer kopieren, Notiz, Wiederherstellen, Löschen. Ausnahmen: V2, V5.
- **Retouren:** Eintragen, Ändern, Löschen auf beiden Wegen, Erledigte klappen. Reihenfolge oben: laufende Frist, verpasste, überfälliges Geld, ohne Frist, Summe. Die Summe zählt nur Abgeschicktes.
- **Hinzufügen, Ich, Bezahlseite:** alle Wege da, eigene Meldung für Einsetzen und Antippen neu. „Erinnere mich“ aus sperrt die vier Punkte, die Wahl bleibt gemerkt.

## Neues, in Ordnung
- **Rückgängig bei Retouren:** stellt Absendetag, Geldtag und Erledigt genau wieder her; verfällt bei Bearbeiten und Löschen, auch bei „Alle Daten löschen“.
- **Code kopieren:** ohne Lücke und Umbruch, Bindestriche bleiben. **Zweizeilig** nur bei sechs Ziffern und einer Abholung.
- **Mitternacht und Zeitzone:** alle Seiten rechnen mit demselben „heute“. Band: ein Feld je Tag, ab acht Tagen teilen sie die Zeile, über 14 keins.
- **Erinnerungen:** Planung unverändert, wird nach den neuen Knöpfen neu gerechnet (Rücksendefrist weg, Geldtag dazu).
- **Gratis-Grenzen** 5 und 2, unverändert; „Ich“ zeigt auch „11 von 5“ mit passendem Satz. **Mehrzahl** in allen 8 Sprachen geprüft, verständlich.
- **Bezahlseite:** nur der Aufbau geändert. Preis, Zeitraum, erste Abbuchung und Kündigung sichtbar, auf dem kleinen iPhone ganz (Foto 142); bei größter Schrift durch Rollen (149).
- **Alte Daten:** Datenfelder und Einstellungen unverändert, also lesbar.
- **Verlässt das Handy:** kein Netzaufruf in `Sources`; nur die Nummer beim Tippen auf den Dienst, dazu Rechtsseiten und Hilfe. Deckt sich mit dem Datenblatt.
- **Größte Schrift:** Code, Frist und Knöpfe lesbar; auf dem kleinen iPhone ist „Ich hab’s abgeholt“ unten angeschnitten, durch Rollen ganz (150).

## Tests und Lauf
- 104 vorher, 123 jetzt: 4 alte Namen fort, 23 neue. Fort sind `testParcelRowFitsEveryPhone`, `testReturnTapeHasItsOwnRule`, `testReturnTapeIsDrawnByTheSharedPart` und `testOnlyTheNextReturnCarriesTheTape`, weil es Paketreihe und eigenes Retourenband nicht mehr gibt; alle vier haben einen Nachfolger (`testParcelPileFitsItsFrame`, `testSmallTape…`, `testOnlyTheNextReturnLeads`). Der Bauer nennt das nicht.
- Geänderte Erwartungen folgen der Vorgabe (Texte, 8 Tage, knapp ab 2). Keine Rechenregel abgeschwächt, Beträge strenger. Aber: Mit „erwartet“ verschwand auch die Prüfung darauf (V1). Nicht geprüft: V2 bis V6, Tastendrücke.
- **Lauf 51679961108 selbst gelesen:** grün, 123 Tests, 0 Fehler (Auftrag 159753300888), Prüfstand `9701b6344`. App-Ordner `8c4c15315` und `Packages` `c7631cc2e` gleich `a44c48ee7`; `d01fff8ba` ändert nur Fotos. Das Protokoll ist gekürzt, viele Namen fehlen, die Summe steht da. Kern-Tests übersprungen (Kern unverändert).
- `check_strings.py` selbst gestartet: „Übersetzungen OK“; „unbenutzt“-Hinweise sind Fehlalarme (Schlüssel werden zusammengesetzt oder per Bedingung gewählt).

## Nur am iPhone prüfbar / braucht den Inhaber
VoiceOver, „Bewegung reduzieren“, Doppeltipp (V4), Kamera, Einfügen, Kauf. Inhaber wie zuvor: 7 Tage Test nur beim Jahresabo, Name und Anschrift auf den Webseiten, App-Symbol, P3, P5.

## Design Lauf 10 (Mittel 9/9/9/9/9)

### Prüfer 1
Gesehen: Blatt, Gesamtblatt, 40 Einzelbilder in voller Größe (hell, dunkel, kleines Gerät, größte Schrift, Polnisch), Vergleich start-1/start-2.

| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

- **Leicht/modern 9:** Weißer Grund, keine Karten, ein Hauptknopf, eine kräftige Farbe (01, 06, 17).
- **Menschlich 9:** Eigene Paketzeichnungen je Zustand (liegend, offen, gestapelt, gestrichelt), knappe Sprache, kein Baukasten.
- **Eigenständig 9:** Riesiger Abholcode und Paketband als Tagesstreifen; im Haus hat das keine andere der gezeigten Apps.
- **Klarheit 9:** Die Überschrift ist die Antwort („Winterjacke abholen“, „Nichts unterwegs“), Code und Frist sind sofort lesbar.
- **Handwerk 8:** Bei größter Schrift schneidet die Menüleiste den Hauptknopf mitten im Text ab (91, 150). Auf der polnischen Startseite steht die „3“ allein in Zeile zwei (83).
  Die normalen deutschen Hauptbilder sind sauber; der Abzug gilt nur diesen Randfällen.

#### Aufgaben nach Wirkung
**Paketlotse-D1 · 91-abholen-lange-namen-groesste-schrift, 150-klein-abholen-groesste-schrift**
Stört: „Ich hab's abgeholt“ ist halb hinter der Menüleiste verschwunden.
Lösung: Passt der Knopf bei zweizeiligem Code nicht ganz über die Leiste, den Code einzeilig setzen wie in 94 (gleiche Breite, 24 pt Rand). Name höchstens 2 Zeilen, dafür bis 28 pt verkleinern. Reihenfolge bleibt Name, Code, Frist, Band, Knopf.
Abnahme: Auf 91 und 150 ist der ganze Knopf sichtbar, mindestens 12 pt Luft zur Menüleiste; Code ungekürzt.

**Paketlotse-D2 · 83-start-pl**
Stört: „Dziś przesyłki:“ und darunter verloren „3“; wirkt wie ein Umbruchfehler.
Lösung: Umbruch nach dem Doppelpunkt fest setzen: Zeile 1 „Dziś:“, Zeile 2 Zahl plus Wort in richtiger Beugung („3 przesyłki“, „5 przesyłek“), Zahl und Wort mit geschütztem Leerzeichen. Größe und Farbe #10151F-Ton wie bisher. Gleiche Regel in allen Sprachen.
Abnahme: In 83 steht keine Zahl allein; Aufbau wie 03.

**Paketlotse-D3 · 08-abholen-drei, 18-retouren-zwei-abzuschicken (Markenzeichen: Das Band zählt überall)**
Stört: Das Band ist das Erkennungszeichen, fehlt aber bei den weiteren Paketen; auf der Startseite (01) hat die Listenzeile es. Welche Frist drängt, muss man dort aus grauem Text lesen.
Lösung: Unter „bis Fr. 1. Jan.“ und „Zurück bis Mi. 6. Jan.“ das kleine Band aus 01: 8 pt hoch, #FF6B4A, 2 pt Fuge, linkes Ende gerissen, ein Stück je Tag, 11 pt je Stück. Über 10 Tage: Stücke schmaler, Gesamtbreite höchstens 120 pt. Kein Band bei „Geld bis …“, weil der Nutzer dort nichts tun muss. Keine Tageszahlen, kein weiterer Text.
Beim Tippen auf „abgeholt“ reißt das Band einmal nach rechts ab (0,35 s, leichter Tastimpuls; bei „Bewegung reduzieren“ nur ausblenden).
Abnahme: In 08 haben Kaffeebohnen 8 und Tintenpatronen 11 Stücke, das spätere Paket zeigt mehr; in 18 hat die Regenjacke ein Band, die Stiefel keines.

Mehr Aufgaben gibt es bewusst nicht: Übriges wäre Geschmack.

### Prüfer 2
34 Einzelbilder in voller Größe gesehen (hell, dunkel, kleines iPhone, größte Schrift), dazu das Blatt und start-1/start-2.

| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 9 |

- **Leicht/modern 9:** weißer Grund, keine Karten, höchstens ein gefüllter Aktionsknopf je Bild (neben dem Plus) (02, 06, 17).
- **Menschlich 9:** gezeichnete Kartons je Zustand (quer, hoch, offen, gestrichelt leer), Menü nur aus Wörtern, kurze Sätze (05, 12, 17).
- **Eigenständig 9:** bildbreiter Abholcode und Klebeband als Tagesfrist; keine andere App des Hauses sieht so aus (06, 09, 65).
- **Klarheit 9:** Was, bis wann, wo, Code, Knopf stehen in dieser Reihenfolge (06, 15). Fehlender Code führt direkt zum Eintragen (10).
- **Handwerk 9:** Einzüge, dunkle Fassung, kleines iPhone und größte Schrift halten (110, 131, 53). Es bleiben nur Kleinigkeiten.

Nicht 10: Das Klebeband ist eine sehr gute Anzeige, aber noch kein erlebter Moment; der Scanner sieht aus wie überall.

#### Aufgaben (Feinschliff nach Wirkung, keine hält die 9 auf)

**Paketlotse-D1, Markenzeichen „Band abreißen“** (06-abholen-eine, 09-abholen-gerade-abgeholt)
- Stört: Nach „Ich hab's abgeholt“ meldet nur eine Textzeile den Erfolg; der schönste Moment bleibt ungenutzt.
- Lösung: Beim Tippen reißt das Band #FF6B4A von links nach rechts ab (0,45 s, gezackte Kante läuft mit, ein kurzer Tastsinn-Impuls). Dann klebt ein 44 pt langes, um 4 Grad gedrehtes Stück quer über dem geschlossenen Karton oben rechts, 0,6 s lang, danach folgt das nächste Paket. Kein Konfetti, kein neuer Text. Bei „Bewegung reduzieren“ nur der Endzustand.
- Abnahme: Neues Bild „abholen-abgerissen“ zeigt den leeren Bandplatz und das schräge Bandstück auf dem Karton.

**Paketlotse-D2, Scanner im eigenen Stil** (26-neue-sendung-kamera)
- Stört: Vier schwarze Eckwinkel sind der übliche Scanner-Rahmen und der einzige Bildschirm ohne Pakuno-Handschrift.
- Lösung: Eckwinkel weg. Mittig im Kamerabild ein Etikettfeld 300 × 150 pt, Ecken 12 pt, Linie 2 pt weiß. An der Oberkante mittig ein Bandstück 64 × 16 pt in #FF6B4A mit gezackten Enden. Beim Erkennen läuft es in 0,3 s über die ganze Oberkante.
- Abnahme: Keine Eckwinkel mehr; ein Etikettfeld mit orangem Bandstück ist sichtbar.

**Paketlotse-D3, Platzhalter im Codefeld** (71-code-eintragen)
- Stört: „Code fehlt“ steht wie ein Wert im aktiven Feld, die Schreibmarke klebt auf dem letzten Buchstaben.
- Lösung: Platzhalter „z. B. 482 913“ in #6B7280; sobald das Feld aktiv und leer ist, Platzhalter ausblenden, nur die Schreibmarke rechts zeigen.
- Abnahme: Im Bild 71 liegt die Schreibmarke frei, der Text „Code fehlt“ kommt im Formular nicht mehr vor.

**Paketlotse-D4, Rückgängig-Zeile mit langem Namen** (11-abholen-langer-name-rueckgaengig)
- Stört: „Ersatzteil Spülma... abgeholt“ schneidet mitten im Wort ab.
- Lösung: Passt der Name nicht in eine Zeile, nur „Abgeholt“ (17 pt, #10141F) zeigen; „Rückgängig“ bleibt rechts.
- Abnahme: Keine Auslassungspunkte in der Zeile.

### Prüfer 3
Grundlage: Blatt und 50 Einzelbilder in voller Größe. Noten vor den Aufgaben festgelegt.

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 9 |

- Leicht/modern 9: weißer Grund, keine Karten, ein klarer Blickfang je Bildschirm (06, 20).
- Menschlich 9: gezeichnete Kartons mit eigener Form je Lage, knappe Sprache, keine Symbolkästchen.
- Eigenständig 9: riesiger Abholcode und Klebeband als Tagesleiste; keine andere App des Hauses sieht so aus.
- Klarheit 8: Am Liefertag ist der naheliegende Handgriff „angekommen" auf dem Start nicht zu sehen (01) und im Detail nur zweitrangig (13). „Code eintragen" führt auf „Angaben ändern" mit „Code fehlt" im Feld (71).
- Handwerk 9: klein, dunkel, Polnisch und größte Schrift sauber; kein Bruch und keine Überlappung in den geöffneten Bildern.

#### Aufgaben nach Wirkung

**Paketlotse-D1 · 01-start-paket-heute (auch 46, 130)**
Stört: Die Hauptmeldung „Heute: Laufschuhe" hat keine Handlung. Wer das Paket bekommt, muss erraten, dass er den Titel antippen soll.
Lösung: Nur bei genau einem Paket heute unter „DPD" mit 16 pt Abstand rechtsbündig den Knopf „Ist angekommen": Höhe 50 pt, Kapsel, Fläche #10141F, Schrift weiß 17 pt halbfett, wie „Ich hab's abgeholt" in 06. Die Liste beginnt 28 pt darunter. Nach dem Tippen dieselbe Rückgängig-Zeile wie in 09. Bei mehreren Paketen heute (03, 62) bleibt die Liste unverändert.
Abnahme: In 01 genau ein schwarzer Textknopf im Kopf; „Zugestellt (6)" bleibt auch in 130 ohne Rollen sichtbar.

**Paketlotse-D2 · 13-sendung-kommt-heute**
Stört: Der stärkste Knopf führt aus der App hinaus; „Ist angekommen" ist nur Umriss. In 15 steht der Dienst dagegen ruhig als Zeile unten.
Lösung: „Ist angekommen" wird der einzige große Knopf (volle Breite, 58 pt, #10141F, Schrift weiß). „Bei DPD ansehen / An DPD geht nur die Nummer." wandert als Zeile mit Pfeil unter „Nummer", genau wie in 15. Der Umrissknopf und die graue Zeile oben entfallen. Bei Problemen (14) bleibt der Dienst der Hauptknopf.
Abnahme: 13 hat einen Knopf und unten die Dienst-Zeile; 13 und 15 haben denselben Aufbau.

**Paketlotse-D3 · 71-code-eintragen**
Stört: Nach „Code eintragen" (10) erscheint „Angaben ändern"; im Eingabefeld steht „Code fehlt" wie eine Fehlermeldung.
Lösung: Titel „Code eintragen", solange kein Code gespeichert ist. Feld direkt unter dem Titel: 34 pt halbfett, linksbündig, Platzhalter „Abholcode" in #5B6272, darunter Linie 1 pt #10141F. Ort, Adresse und Frist folgen als Zeilen. Beim Ändern (69) bleibt alles wie bisher.
Abnahme: In 71 steht „Code eintragen", „Code fehlt" kommt nicht vor, „Speichern" liegt über der Tastatur.

**Paketlotse-D4 · 09-abholen-gerade-abgeholt (Markenzeichen: das Band reißt)**
Stört: Das Klebeband ist die beste Idee der App, aber der schönste Moment endet in einer schlichten Textzeile.
Lösung: Beim Tippen auf „Ich hab's abgeholt" reißt das Band an der gezackten Kante von links nach rechts ab (0,45 s, ein kurzer Vibrationsstoß). In der Rückgängig-Zeile bleibt links ein Bandrest 28 x 12 pt in #FF6B4A mit Zacken an beiden Enden, danach 10 pt Abstand zum Text. Gleich bei „Ich hab's abgeschickt". Bei „Bewegung reduzieren" nur überblenden. Kein Konfetti, kein Haken.
Abnahme: In 09 liegt der beidseitig gezackte Bandrest links vor „Kaffeebohnen abgeholt"; „Rückgängig" bleibt voll lesbar.


# Paketlotse (Pakuno) – Funktionsprüfung Runde 11, 25.12.
`10acc4890` gegen `a44c48ee7` · Pfade ab `Apps/Paketlotse/Sources/`, V = `Views/`. Quelltext, Tests, Protokoll und 16 Fotos gelesen, nichts bedient.

**Urteil: BESTANDEN.** Kein schwerer und kein mittlerer Punkt offen. V1 bis V6 sind behoben, dazu fünf kleine Punkte (W1 bis W5). Keine bisherige Funktion verloren.

## Alte Punkte
| ID | Stand | Beleg |
|---|---|---|
| V1 | behoben, zwei kleine Reste (W3, W4) | `Anzeige.swift:565-582, 603-606`: „Geld erwartet bis etwa 6. Jan.“, „Schätzung: 14 Tage“; danach schwarz „Geld sollte da sein. Schau nach.“ Rot nur bei eigenem Tag (Fotos 19, 22, 34) |
| V2 | behoben | `Anzeige.swift:291-303`: Code, Ort, Frist in der Ansage; abgelaufene Frist bei „Problem“ als Satz (V`PickupView.swift:45`); „Kopieren“ als Aktion. Nicht angehört |
| V3 | behoben | V`PickupView.swift:277-287`: Aktion nur mit Code; leer, nur Leerzeichen und Nachbar geprüft |
| V4 | behoben für die genannten Knöpfe | `PaketlotseApp.swift:104-114`. Ausnahme W1, Nebenwirkung W5 |
| V5 | behoben | `Anzeige.swift:276-284`: „Erwartet …“ mit Pfeil (Foto 33). Rest W2 |
| V6 | behoben | `PaketlotseApp.swift:408`, alle 8 Sprachen |

**V1 in Randfällen:** Absendetag geändert: Der Geldtag rechnet mit und bleibt Schätzung. Alte Daten ohne Merkmal: Verglichen werden Absendetag und Geldtag, darum richtig erkannt; ohne Geldtag steht „Wartet auf das Geld“. Zeitzone: 20 Stunden Luft, ein eigener Nachbartag (23 bis 25 Stunden) bleibt eigener Tag. Mitteilung: am 15. Tag um 10 Uhr nur als Frage, keine falsche Behauptung. Summe: zählt weiter alles Abgeschickte, unverändert. VoiceOver: Zeile und Kopf nennen die Schätzung mit.

## Offene Punkte (alle klein)
| ID | Befund und Beleg | Lösung |
|---|---|---|
| W1 | **Doppeltipp auf „Heute wieder in Zustellung“ meldet das Paket als angekommen.** Nach dem ersten Tipp steht an derselben Stelle der große Knopf „Ist angekommen“ (V`ShipmentDetailView.swift:153-161`), und `setze` (Zeile 187) hat keine Sperre. Neu in dieser Runde: vorher stand dort der Weg zum Dienst. „Rückgängig“ nimmt es 5 s lang zurück | In den drei Knöpfen vor `setze` `nav.tippFrei()` prüfen; nicht in `setze`, sonst träfe es die Auswahl des Stands |
| W2 | **„Kommt heute“ bei altem Stand.** Gestern „In Zustellung“, erwarteter Tag heute: Es steht „Kommt heute“ ohne Pfeil, daneben „Heute wieder in Zustellung“ (`Anzeige.swift:279`, `Models.swift:357-366`). Heute ist aber nur erwartet. Vorher genauso | Bedingung um `!canRepeatDelivery(now: now)` ergänzen, dann „Erwartet heute“. Test dazu |
| W3 | **Eigener Tag gleich Schätztag.** Trägt der Nutzer selbst genau den 14. Tag ein (etwa laut Laden), heißt er weiter „Schätzung: 14 Tage“ und wird nie rot (`Anzeige.swift:603`). Betrag, Summe und Mitteilung stimmen. Ohne neues Datenfeld nicht zu unterscheiden, so in Runde 10 vorgeschlagen | Hinnehmen, oder optionales Feld „selbst eingetragen“ mit Vorgabe falsch |
| W4 | **Alt: Neuer Absendetag überschreibt einen eigenen Geldtag** (V`ReturnsView.swift:357-361`). Sichtbar zwei Felder darunter, aber ohne Hinweis; seit V1 wird aus dem eigenen Tag dann eine Schätzung | Nur neu rechnen, wenn der bisherige Geldtag selbst die Schätzung war |
| W5 | **Sperre schluckt bei zügigem Abhaken einen gewollten Tipp.** Sie beginnt nach der Bewegung neu: rund 1,05 s nach einem Zeilenknopf, 1,35 s nach dem großen (V`PickupView.swift:215-272`, V`ReturnsView.swift:209-236`). Das nächste Paket reagiert so lange nicht und zeigt es nicht; ein zweiter Tipp hilft | Nach der Bewegung auf etwa 0,35 s kürzen, die Knöpfe währenddessen blass zeigen |

## Neues, geprüft
- **Sperre:** „Rückgängig“, „Ändern“, Tauschen und Reiter sind nie gesperrt. Eine zurückgestellte Uhr sperrt nicht dauerhaft.
- **„Ist angekommen“ im Kopf:** nur bei genau einem Paket heute; bei mehreren stehen alle in der Liste. Danach folgt die nächste Sache, ein zweiter Tipp kann kein weiteres Paket erledigen. „Rückgängig“ stellt Stand und Verlauf genau wieder her.
- **Mitternacht:** Der Kopf rechnet neu; „In Zustellung“ von gestern wird „Überfällig“, der Kopfknopf verschwindet.
- **Einzelansicht „kommt heute“:** Der Weg zum Dienst ist jetzt eine Zeile unten, weiter vorhanden (Foto 13).
- **Kleines Band bis 14 Tage:** ein Feld je Tag, ab 10 Tagen gleich breit mit schmaleren Feldern; darüber und nach Ablauf keins, nie am Geldtag.
- **Band reißt:** Gespeichert wird erst nach 0,45 bis 0,75 s; auch beim Verlassen der Seite läuft es zu Ende.
- **Rückgängig-Zeile:** ganzer Name oder nur „Abgeholt“, VoiceOver hört immer den Namen. Foto 154 ist dreizeilig, nichts abgeschnitten.
- **Code ein- oder zweizeilig:** zwei Zeilen nur, wenn der Knopf darüber passt; beim Kopieren gleich. Knopf auf den Fotos 103 und 150 ganz zu sehen.
- **Polnisch:** 1, 2 bis 4, 5 bis 21, 22 bis 24 und 12 bis 14 richtig gebeugt, null auch. Kein Muttersprachler.
- **Etikett lesen:** 0,3 s später; von Hand Eingetragenes gilt vor dem Gelesenen, ohne Nummer wie bisher ein Hinweis.
- **Behauptungen:** Außer W2 und W3 nichts gefunden, was die App nicht wissen kann. Datenfelder unverändert, alte Daten lesbar.

## Tests und Lauf
- 123 vorher, 133 jetzt: 10 neue, einer umbenannt (`testSmallTapeEndsAfterSevenDays` zu `testSmallTapeCountsEveryDay`), sonst keiner fort.
- Geänderte Erwartungen berechtigt: Band 7 zu 14 Tagen ist Vorgabe, die Grenze wird weiter geprüft (15. Tag: keins). Geldtag: jetzt Schätzung und eigener Tag getrennt, also strenger. Zerlegter Name: Die Teile gibt es nicht mehr, `testUndoNeverCutsAName` prüft mehr. Nicht geprüft: W1, W2, W4 und die echten Tastendrücke.
- **Lauf 51748878400 selbst gelesen:** grün, 133 Tests, 0 Fehler (Auftrag 159977386253), Prüfstand `dd3f009f4`. `Packages` `c7631cc2e` gleich Programmstand. Der App-Ordner ist **nicht** gleich (`314ba2fdd` gegen `978518b8b`): Einziger Unterschied ist die gekürzte Fotoliste `screenshots.txt`; Quelltext, Texte und Tests sind gleich. Kern-Tests übersprungen (Kern unverändert).
- `check_strings.py` selbst gestartet: „Übersetzungen OK“.

**Nur am iPhone prüfbar:** VoiceOver, Bewegungen, Doppeltipp, Kamera, Kauf.

## Design Runde 11 (Mittel 9/9/9/9/8)

### Prüfer 1
Grundlage: Blatt mit 8 Bildschirmen; 01, 06, 07, 30 zusätzlich in voller Größe. Retouren, Hinzufügen, Dunkel und große Schrift sind nicht auf dem Blatt und nicht benotet.

| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

- leicht/modern 9: weißer Grund, keine Karten, ein schwarzer Hauptknopf, viel Luft.
- menschlich 9: gezeichnete Pakete je Lage (lang, hochkant, Stapel, gestrichelt leer), knappe Sprache.
- eigenständig 9: Riesencode und Paketband als Fristleiste hat keine andere App des Hauses.
- Klarheit 9: Überschrift sagt sofort, was heute ist; der Code ist nicht zu übersehen.
- Handwerk 8: Mini-Paketband in 01, 03, 07 ist nur rund 8 pt hoch, ohne Tage, und wirkt wie ein Ladebalken oder Bildfehler. Dazu springt der Hauptknopf: in 01 schmal rechts, in 04 und 05 volle Breite.

#### Aufgaben nach Wirkung

**Paketlotse-D1 · 01-start-paket-heute, 03-start-drei-heute, 07-abholen-zwei**
Stört: Mini-Band mit 7–8 winzigen Stücken; nicht zählbar, ohne Beschriftung, Zacken verpixelt.
Lösung: Mini-Band in Listenzeilen ganz streichen. Fristzeile stattdessen „bis Do. 31. Dez. · noch 6 Tage“, 15 pt, #5B6472; ab 2 Tagen Rest halbfett in #A3261E. Das große Band bleibt nur bei der Hauptabholung.
Abnahme: Kein Band unter 16 pt Höhe mehr im Bild; Resttage stehen als Text in der Zeile.

**Paketlotse-D2 (Markenzeichen) · 02-start-abholung, 06-abholen-eine, 07-abholen-zwei**
Stört nichts, aber das beste Motiv bleibt reine Anzeige: Das Band könnte der Moment sein, an den man sich erinnert.
Lösung: Beim Tippen auf „Ich hab's abgeholt“ reißt das Band (#FF6B4A, 18 pt hoch) von links nach rechts in 0,45 s ab, mit einem kurzen Tippgefühl; danach steht die Paketzeichnung oben rechts mit offenem Deckel, darunter „Abgeholt“ 17 pt halbfett und „Rückgängig“. Jeden Tag fehlt links ein Stück; die gerissene Zackenkante sitzt immer am heutigen Tag. Bei „Bewegung reduzieren“ nur Überblenden.
Abnahme: Bildfolge aus drei Bildern: volles Band, halb abgerissen mit Zackenkante, offenes Paket ohne Band.

**Paketlotse-D3 · 01-start-paket-heute**
Stört: „Ist angekommen“ (190 pt breit) hängt rechts unter der Zeichnung, links daneben ist ein Loch; in 04 und 05 ist derselbe Knopf voll breit.
Lösung: Auf „Sendungen“ den Hauptknopf immer volle Breite (Rand 25 pt), 52 pt hoch, #10141F, 20 pt unter der Unterzeile, 32 pt bis zur Liste.
Abnahme: 01, 04 und 05 übereinandergelegt: linke und rechte Knopfkante deckungsgleich.

**Paketlotse-D4 · 02-start-abholung**
Stört: Der Code steht groß da, aber der Abschluss „abgeholt“ fehlt; dafür muss man erst auf „Abholen“ wechseln.
Lösung: 20 pt unter den Tageszahlen denselben Knopf „Ich hab's abgeholt“ (Maße wie D3) setzen. Die Liste rückt nach unten; „Zugestellt (6)“ darf dabei unter den sichtbaren Rand rutschen.
Abnahme: In 02 genau ein schwarzer Knopf zwischen Band und „Unterwegs“ (neben dem Plus).

**Paketlotse-D5 · 07-abholen-zwei**
Stört: Zwei Wortlaute für dasselbe: „Ich hab's abgeholt“ und „Hab's abgeholt“; der zweite Knopf steht mittig zu vier Zeilen und gehört optisch zu keiner.
Lösung: Zweiter Knopf „Abgeholt“, 44 pt hoch, Umriss 1 pt #10141F, senkrecht mittig zur Codezeile „7 041 556“; über „Kaffeebohnen“ eine Trennlinie 1 pt #E6E9EE mit 24 pt Abstand oben und unten.
Abnahme: Knopfmitte liegt auf der Codezeile; Linie trennt beide Abholungen sichtbar.

### Prüfer 2
Gesehen: das Blatt (8 Bildschirme), dazu groß 01, 02, 04, 07, 09, 30, 65. Dunkel, größte Schrift, kleine Geräte und Retouren nicht geprüft.

| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

- Leicht 9: weißer Grund, keine Kästen, eine Akzentfarbe, viel Luft.
- Menschlich 9: gezeichnete Pakete und das Klebeband kommen aus dem Thema, keine Symbolkreise.
- Eigenständig 9: riesiger Code plus Klebeband mit einem Abschnitt je Tag hat keine andere App des Hauses.
- Klarheit 8: 02-start-abholung zeigt den Code, aber keinen Knopf zum Abhaken; 04-start-problem sagt nur „Problem“, nicht welches.
- Handwerk 8: Hauptknopf wechselt Breite und Platz (01 rechts schmal, 04 volle Breite); Mini-Klebeband in 01, 03, 07 ist zu klein zum Ablesen; zwei Wortlaute für denselben Knopf in 07.

#### Aufgaben nach Wirkung

**Paketlotse-D1 · 02-start-abholung.** Die wichtigste Handlung fehlt, man muss dafür in „Abholen“ wechseln. Lösung: 20 pt unter der Tageszeile Knopf „Ich hab’s abgeholt“, volle Breite (Seitenrand 24 pt), 56 pt hoch, Fläche #10141F, Schrift weiß 17 pt halbfett. Danach 28 pt bis „Unterwegs“; die Liste darf unten weiterscrollen. Abnahme: Code, Frist und genau ein schwarzer Hauptknopf stehen ohne Scrollen zusammen.

**Paketlotse-D2 · 04-start-problem.** „Hermes · Problem“ lässt offen, was los ist und was zu tun ist. Lösung: zweite Zeile nennt den gespeicherten Grund, z. B. „Hermes · Adresse unklar“ oder „DPD · 2 Tage verspätet“, 15 pt, Grund in #B3261E halbfett. Ist kein Grund bekannt: „Bei Hermes nachsehen“ in #B3261E, Tippen öffnet die Sendung. Nichts erfinden. Abnahme: das bloße Wort „Problem“ kommt in der Liste nicht mehr vor.

**Paketlotse-D3 · 01, 02, 03, 06, 07, 09 (Markenzeichen).** Das Klebeband ist das Markenzeichen, erscheint aber überall fertig und still. Lösung: Abhaken heißt Aufreißen. Beim Tippen auf „Ich hab’s abgeholt“ zieht sich das große Band (#FF6B4A, 18 pt hoch) in 0,45 s von links nach rechts ab, die gezackte Kante läuft mit, ein kurzer Vibrationsimpuls am Ende; danach klappt der Deckel der Paketzeichnung oben rechts auf (0,25 s) und der Abschluss-Streifen „… abgeholt / Rückgängig“ erscheint. Bei „Bewegung reduzieren“ nur Überblenden in 0,2 s. Kein Konfetti, kein Ton. Abnahme: Zwischenbild bei halber Zeit zeigt halbes Band mit Zackenkante, Endbild das offene Paket.

**Paketlotse-D4 · 01, 03, 07.** Das Mini-Klebeband (rund 88 × 8 pt) wirkt wie ein Zierstreifen, Tage sind nicht zählbar. Lösung: in Listen weglassen; stattdessen die Frist als eine Zeile 15 pt: „noch 7 Tage, bis Do. 31. Dez.“, „noch 7 Tage“ halbfett #10141F, Rest #5B6472; ab 3 Tagen #B3261E. Großes Band nur beim obersten Paket. Abnahme: je Bildschirm höchstens ein Klebeband, und das mit Tagesbeschriftung.

**Paketlotse-D5 · 01, 06, 07.** Der Hauptknopf springt: mal rechts und schmal, mal volle Breite. Lösung: der Hauptknopf des obersten Pakets immer volle Breite, 56 pt hoch, #10141F. „Ändern“ in 06/07 darunter als Textknopf, mittig, 17 pt, #5B6472, Tippfläche 44 pt. Zweites Paket in 07 behält den Umrissknopf, Wortlaut „Abgeholt“. Abnahme: linke und rechte Knopfkante sind in 01, 04, 05, 06, 07 deckungsgleich.

**Paketlotse-D6 · 01, 02, 03, 04.** Dass man eine Sendung antippen kann, sieht man nicht, nur „Zugestellt“ hat einen Pfeil. Lösung: jede Sendungszeile bekommt rechts denselben Pfeil (13 pt, #8A93A0, 24 pt vom Rand), auf Höhe des Namens; ganze Zeile mindestens 52 pt Tippfläche; keine Linien, keine Karten. Abnahme: alle Pfeile stehen in einer senkrechten Flucht mit dem von „Zugestellt (6)“.

### Prüfer 3
Angesehen: das Blatt, start-1/start-2 und 20 Einzelbilder (01, 08, 09, 13, 14, 15, 18, 22, 26, 27, 30, 31, 45, 53, 60, 65, 66, 111, 131, 139). Die übrigen Einzelbilder sind nicht geprüft. Pixelmaße sind am Bild geschätzt.

| Kriterium | Note | Begründung |
|---|---|---|
| leicht/modern | 9 | Weißer Grund, keine Kästen, ein dunkler Knopf, viel Luft. |
| menschlich statt KI | 9 | Gezeichnete Kartons mit Klebeband, knappe Sprache, kein Baukasten. |
| eigenständig | 9 | Riesiger Code und Klebeband als Frist; so sieht keine andere App des Hauses aus. |
| Klarheit | 9 | Titel, Frist, Code, Knopf: in 2 Sekunden verstanden (06, 02, 04). |
| Handwerk | 8 | Verlauf zeigt an drei Tagen dieselbe Uhrzeit (13, 14, 15); Bezahlseite klein gesetzt bei viel freier Fläche (30). |

#### Aufgaben nach Wirkung

**Paketlotse-D1 · Verlauf glaubwürdig machen** (13-sendung-kommt-heute, 14-sendung-problem-langer-name, 15-sendung-abholbereit)
- Stört: Heute, Gestern und Mi. 23. Dez. tragen alle „02:34“ (in 15 „00:08“, in 14 „00:21“). Das wirkt wie ein Fehler. Ob es nur an den Beispieldaten liegt, ist am Bild nicht zu erkennen.
- Lösung: Uhrzeit nur bei der obersten Zeile zeigen, und nur, wenn der Stand heute eingetragen wurde (15 pt, #5B6170). Ältere Zeilen zeigen nur den Tag. Beispieldaten auf feste, verschiedene Zeiten vor 9:41 setzen, z. B. heute 08:12.
- Abnahme: In 13, 14 und 15 steht höchstens eine Uhrzeit, und sie liegt vor 9:41.

**Paketlotse-D2 · Bezahlseite lesbar setzen** (30-bezahlseite)
- Stört: Hinweise, Links und Abbuchungstext sind rund 13 pt grau, darunter bleiben etwa 130 pt leer. Gerade das Wichtige (Erinnerung, Abbuchung) liest man am schwersten.
- Lösung: Beide Hinweise und der Abbuchungstext 15 pt; „Erste Abbuchung 1.1.2027: 9,99 € pro Jahr.“ in #10141F, halbfett, eigene Zeile; Rest #5B6170. Tabellenzeilen 52 pt hoch. Die drei Links 13 pt, direkt über die Trennlinie des Knopfbereichs.
- Abnahme: Abbuchungsdatum und Preis stehen allein in einer dunklen Zeile unter dem Knopf; Lücke über der Trennlinie höchstens 40 pt; auf 142-klein-bezahlseite ist nichts abgeschnitten.

**Paketlotse-D3 · Überfälliges Geld führt** (22-retouren-geld-ueberfaellig)
- Stört: Zwei gleiche Umriss-Knöpfe „Geld ist da“ untereinander; der überfällige Fall hebt sich nicht ab, „Schau nach.“ steht als loser Satz daneben.
- Lösung: Oben „89,95 € sollten da sein“ (20 pt halbfett, #10141F), darunter „Schuhhaus Bremer · geschätzt nach 14 Tagen“ (16 pt, #5B6170). „Schau nach.“ entfällt. Oberer Knopf gefüllt #10141F mit weißer Schrift, 50 pt hoch; unterer bleibt Umriss.
- Abnahme: Genau ein gefüllter Aktionsknopf im Inhalt; der offene Betrag steht in der Hauptzeile.

**Paketlotse-D4 · Nebeneinträge kürzen** (18-retouren-zwei-abzuschicken, 22)
- Stört: „Stiefel“ hat fünf Textzeilen im Wechsel Schwarz/Grau, das ist die einzige zähe Stelle der App.
- Lösung: Drei Zeilen: Name 17 pt #10141F; „Schuhhaus Bremer · 89,95 €“ 15 pt #5B6170; „Geld bis etwa 4. Jan.“ 15 pt #10141F. „Schätzung: 14 Tage“ nur in der Einzelansicht. Bei langem Shopnamen kürzt der Name, nie der Betrag.
- Abnahme: Jeder Nebeneintrag hat höchstens drei Textzeilen (plus Klebeband); Betrag überall vollständig.

**Paketlotse-D5 · Markenzeichen: Klebeband wird beim Abholen abgerissen** (06-abholen-eine, 09-abholen-gerade-abgeholt)
- Stört: Das Fristband ist das starke eigene Zeichen, endet nach dem Abholen aber nur als kleiner Schnipsel in der Leiste. Der schönste Moment der App bleibt ungenutzt. (Ob es bereits eine Bewegung gibt, zeigen die Bilder nicht.)
- Lösung: Nach „Ich hab’s abgeholt“ reißt das Band (#FF6B4A, 17 pt hoch) in 0,35 s von links nach rechts ab, mit kurzem Tastgefühl; dann klappt der Karton oben rechts auf (offener Karton aus 18). Dieser Zustand steht 1,2 s, danach rückt das nächste Paket nach. „Rückgängig“ ist sofort erreichbar. Bei „Bewegung reduzieren“ nur Bildwechsel. Kein Konfetti, kein Zusatztext.
- Abnahme: Neues Bild „abholen-abgerissen“ zeigt offenen Karton, Bandrest mit gezackter Kante und „Rückgängig“ in der Leiste.

**Paketlotse-D6 · Kleines Fristband lesbar machen** (01-start-paket-heute, 08-abholen-drei)
- Stört: Das Mini-Band ist etwa 9 pt hoch, mit 7 bis 11 winzigen Stücken; Tage zählt daran niemand, es liest sich als Zierstreifen.
- Lösung: 10 pt hoch, jedes Tagesstück 12 pt breit, 2 pt Lücke, höchstens 7 Stücke; bei mehr Tagen endet das Band rechts offen gezackt. Die Datumszeile darüber bleibt.
- Abnahme: In 01 sind 7 Stücke ohne Vergrößern zählbar; in 08 enden beide unteren Bänder rechts gezackt.


# Paketlotse (Pakuno) – Funktionsprüfung Runde 12, 26.12.
`83f82e0a2` gegen `10acc4890` · Pfade ab `Apps/Paketlotse/Sources/`, V = `Views/`. Quelltext, Tests, Protokoll und 39 der 138 Fotos gelesen, eigener Nachbau der Tagesregeln. Nichts bedient.

**Urteil: BESTANDEN.** Kein schwerer und kein mittlerer Punkt offen. W1, W2 und W5 sind behoben, W4 bis auf einen Rest (X2), W3 bleibt wie vorgeschlagen hingenommen. Zwei kleine neue Punkte. Keine bisherige Funktion verloren.

## Alte Punkte
| ID | Stand | Beleg |
|---|---|---|
| W1 | behoben | V`ShipmentDetailView.swift:158, 165, 179`: alle drei Knöpfe über `nav.tippe`; die Auswahl des Stands ist nicht gesperrt. Der Test ruft dieselben Funktionen auf, tippt aber nicht |
| W2 | behoben | `Anzeige.swift:339`: gestern im Wagen, heute erwartet: „Erwartet heute“ mit Pfeil; nach erneutem Eintrag „Kommt heute“ |
| W3 | unverändert | `Models.swift:337`: eigener Tag gleich Schätztag heißt weiter Schätzung. Ohne neues Datenfeld nicht zu trennen, Betrag und Summe stimmen |
| W4 | behoben, kleiner Rest (X2) | V`ReturnsView.swift:357`, `Models.swift:342` |
| W5 | behoben | `PaketlotseApp.swift:104-136`: 0,35 s nach der Bewegung, Knöpfe solange blass. Nebenzeilen haben keine Bewegung mehr, dort 0,6 s ab dem Tipp (vorher rund 1,05 s) |

## Offene Punkte (beide klein)
| ID | Befund und Beleg | Lösung |
|---|---|---|
| X1 | **Liste und Einzelansicht nennen bei „Problem“ zweierlei.** Ablauf: erwarteter Tag 20. Dez., am 24. Dez. „Problem“ eingetragen. Unter „Klären“ steht „Überfällig seit So. 20. Dez.“ (`Anzeige.swift:311`), nach dem Tippen „Problem seit Do. 24. Dez.“ (Zeile 330-333). Ohne überschrittenen Tag steht rot nur „Bei Hermes nachsehen“ (Zeile 312, Fotos 04, 46, 139). In beiden Fällen fehlt der selbst eingetragene Stand in der Liste, nur VoiceOver hört ihn. Beide Angaben sind für sich wahr, nichts ist erfunden | Bei „Problem“ in der Liste denselben Satz wie in der Einzelansicht zeigen: „Problem seit Do. 24. Dez.“ (`lage(now:).text`). Oder die Ansichten angleichen und „nachsehen“ nicht rot, sondern grau setzen |
| X2 | **Rest von W4: Ein eigener Geldtag kann bei zweimaligem Ändern doch verloren gehen.** Nachgerechnet: eigener Tag 10. Jan., Absendetag 20. Dez. zu 27. Dez. (10. Jan. ist jetzt zufällig der 14. Tag), dann zu 24. Dez.: Der Geldtag springt auf 7. Jan. Braucht einen Zufallstreffer; der neue Tag steht im selben Blatt sichtbar darunter | Im Blatt beim Laden und beim Eintragen des Geldtags merken, ob er vom Nutzer stammt (`@State`), statt nach jeder Änderung neu zu vergleichen. Kein neues Datenfeld nötig |

## Besonders geprüft
- **„Ich hab’s abgeholt“ auf dem Start:** gleicher Eintrag wie auf „Abholen“ (`nav.angekommen`), mit „Rückgängig“, das Stand und Verlauf genau wiederherstellt. Fehlt der nötige Code, gibt es den Knopf nicht; beim Nachbarn gibt es ihn. Doppeltipp: doppelt gesperrt, auch beim Wechsel zu „Abholen“ während der Bewegung. Gibt es weitere Abholungen, rückt die nächste mit geschlossenem Karton nach. Abgelaufene Frist: Knopf bleibt. Gespeichert wird nach 0,8 s; die Bewegung läuft beim Verlassen der Seite zu Ende.
- **„Klären“ ohne Erfundenes:** Quellen sind nur der gespeicherte Eintrag, der erwartete Tag und der Stand. Ein künftiger Tag wird nie „überfällig“. Eine eigene Notiz zur Sendung wird nicht als Grund ausgegeben. Einen Grund kann man in der App nicht eintragen, dieser Zweig greift derzeit nie. Fehlende Nummer kommt nicht vor, das Anlegen verlangt sechs Zeichen.
- **Überfälliges Geld:** geschätzt schwarz „89,95 € sollten da sein“ mit „geschätzt nach 14 Tagen“; eigener Tag rot mit „überfällig seit“. Ohne Betrag wird keiner genannt, der Laden wird nicht beschuldigt. In der Zeile steht „(geschätzt)“. Die Währung kommt aus der Retoure, die Summe rechnet unverändert (169,85 € auf Foto 22 und 34 stimmt).
- **„heute/morgen“:** Nachbau um Mitternacht: 25.12. 23:59 „noch 2 Tage“, 26.12. 0:00 „noch bis morgen“, 27.12. 0:00 bis 23:59 „heute letzter Tag“, danach „vorbei“. Alle Zeilen rechnen mit `nav.heute`, das um Mitternacht, beim Zurückkommen und bei neuer Zeitzone neu gesetzt wird. Fristzeile, Kopf, Band und VoiceOver nennen denselben Tag.
- **Schätzung:** 4.380 Fälle in vier Zeitzonen über ein Jahr mit Zeitumstellung: immer erkannt, ein eigener Nachbartag nie verwechselt.

## Übriges
- **Bestand:** 59 benannte Bedienelemente vorher, 60 jetzt: neu `startPickedUp`, keines fort. Entfallen sind nur das kleine Band und die Uhrzeit an älteren Einträgen, beides Vorgabe.
- **Alte Daten:** keine Datenfelder geändert, lesbar. Auch die erste Fassung speicherte zu jedem Absendetag einen Geldtag.
- **Bewegung:** Keine Angabe hängt am Einblenden. Der Karton behält seinen Platz (Fotos 35, 36). „Bewegung reduzieren“: Band bleibt ganz, nur Bildwechsel. Nach „Rückgängig“ in der Einzelansicht ist der Karton wieder zu (Zeile 54).
- **Nebenzeilen:** Text reicht Tipps an die Fläche dahinter weiter, der Knopf liegt darüber. Der Laden wird gekürzt, der Betrag nie (Fotos 86, 132, 137); ein langer Name einer Retoure ist jetzt auf eine Zeile gekürzt und öffnet sich durch Tippen.
- **Bezahlseite:** Preis, Tag der ersten Abbuchung, Verlängerung und Kündigung am Knopf; in größter Schrift darüber (Fotos 30, 89, 101, 142, 149). Wiederherstellen, Bedingungen und Datenschutz sind da, auf dem kleinen iPhone wie bisher durch Rollen.
- **Sprachen:** acht Sprachen vollständig, Mehrzahl in „noch %d Tage“ ab 2 richtig, auch polnisch. Kein Muttersprachler.

## Tests und Lauf
- 133 vorher, 144 jetzt: 13 neue, zwei zum entfallenen kleinen Band fort, zwei umbenannt (`testMainButtonsStayOnOneLine`, `testMoneyLinesFitOneLine`).
- Geänderte Erwartungen folgen der neuen Vorgabe, keine Abschwächung bei Geld oder Frist: geschätztes Geld ohne Vorwurf wird weiter geprüft. Der Kaufhinweis prüft `pay.renews` nur noch als Text, nicht mehr als Teil derselben Zeile; auf den Fotos steht er da. Nicht geprüft: echte Tipps, der neue Startknopf, X1, X2.
- **Lauf 51826830723 selbst gelesen:** grün, 144 Tests, 0 Fehler (Auftrag 160226787066), Prüfstand `802903c53`. App-Ordner `0d31f94bb` und `Packages` `c7631cc2e` **gleich Programmstand**. Kern-Tests nicht gelaufen (Kern unverändert). Fotolauf 51826980102 grün, gleicher Stand.
- `check_strings.py` selbst gestartet: „Übersetzungen OK“.

**Nur am iPhone prüfbar:** VoiceOver, Bewegungen, blasse Knöpfe, Doppeltipp, Kamera, Kauf.

## Design Runde 12 (Mittel 9/9/9/9/9)

### Prüfer 1
| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 9 |

Geprüft: Blatt + 26 Einzelbilder (hell, dunkel, klein, größte Schrift).
Eindruck: Ein Gegenstand, ein Code, ein Knopf. Der bildschirmgroße Abholcode und das Klebeband, das je Tag ein Stück kürzer wird, sind ein echtes Markenzeichen. Kein Mangel, der einen normalen Nutzer stört. Zur 10 fehlt der Feinschliff unten.

#### Aufgaben nach Wirkung
**Paketlotse-D1 – Markenzeichen durchziehen: Band auf der Einzelansicht** (13-sendung-kommt-heute, 112-sendung-dunkel)
- Stört: Der Verlauf ist eine reine Texttabelle, darunter 40 % leere Fläche; das Band fehlt gerade hier.
- Lösung: Unter dem Knopf ein Band wie auf „Abholen“ (Höhe 17 pt, #FF6B4F, Trennfugen 1 pt) mit einem Abschnitt je Station (Hinzugefügt, Unterwegs, In Zustellung, Angekommen). Erreichte Abschnitte gefüllt, offene nur als Umriss 1 pt gestrichelt #5C6F94. Stationsname darunter 13 pt. Die drei Verlaufszeilen (Heute/Gestern/Mi.) bleiben darunter, Zeilenabstand einheitlich 16 pt.
- Abnahme: Auf Bild 13 sind drei Abschnitte orange, der letzte gestrichelt; Stand ohne Lesen erkennbar.

**Paketlotse-D2 – Datum am Band bei größter Schrift** (104-start-abholung-groesste-schrift, 54-retouren-groesste-schrift)
- Stört: Die Tage unter dem Band fallen ganz weg; übrig bleibt ein unerklärter oranger Balken.
- Lösung: Statt aller Tage nur den ersten und letzten Tag links/rechts zeigen (wie in 66-abholen-vierzehn-tage), 22 pt, letzter Tag halbfett.
- Abnahme: Unter dem Band stehen „Fr 25“ und „Do 31“, nichts umbrochen.

**Paketlotse-D3 – Bezahlseite: Kleingedrucktes ordnen** (30-bezahlseite, 142-klein-bezahlseite)
- Stört: Zwei graue Absätze unter der Tabelle, dazu drei graue Zeilen unter dem Knopf; das ist der einzige Bildschirm mit Textblöcken.
- Lösung: „Erinnerungen, werbefrei, ohne Konto“ als dritte Tabellenzeile mit „ja“ | „ja“. Erinnerungssatz auf eine Zeile kürzen: „Erinnerung an Tag 5, wenn Mitteilungen an sind.“ 15 pt, #5A6272. Preisangaben und Abbuchungsdatum unverändert lassen.
- Abnahme: Zwischen Tabelle und Fußzeile höchstens eine graue Textzeile.

**Paketlotse-D4 – Überfälliges Geld erkennbar machen** (22-retouren-geld-ueberfaellig)
- Stört: „89,95 € sollten da sein“ sieht genauso ruhig aus wie jede normale Zeile; der Betrag ist die Hauptsache und nur 22 pt groß.
- Lösung: Betrag allein in 64 pt wie der Abholcode unter den Titel, darunter „sollten seit 4. Jan. da sein“ 17 pt halbfett #B3261E mit dem echten Datum der App. „geschätzt nach 14 Tagen“ bleibt 15 pt grau.
- Abnahme: Der Betrag ist das größte Element des Bildschirms.

**Paketlotse-D5 – Menüzeile bei größter Schrift** (54, 104, 151-klein-start-groesste-schrift)
- Stört: Die Bereichsnamen bleiben klein, während alles andere rund doppelt so groß wird.
- Lösung: Namen bis 21 pt mitwachsen lassen; passt es nicht in die Breite, den Plus-Knopf 12 pt über die Zeile an den rechten Rand setzen.
- Abnahme: Bereichsnamen in 54 mindestens 20 pt, nichts abgeschnitten.

### Prüfer 2
Noten: leicht/modern 9 · menschlich 9 · eigenständig 9 · Klarheit 8 · Handwerk 8

Begründung
- Leicht, menschlich, eigenständig: Der riesige Abholcode, das Klebeband als Tageszähler, das beim Abholen abreißt, und der Karton, der sich öffnet (06, 35, 36), sind Nutzen und Markenzeichen zugleich.
- Klarheit 8: Die kleinen Knöpfe „Abgeholt“, „Abgeschickt“ und „Geld ist da“ lesen sich wie ein Zustand. In 17-retouren-frist-nah steht „Geld ist da“ neben „Geld erwartet bis etwa 4. Jan.“, das widerspricht sich.
- Handwerk 8: Auf der Bezahlseite steht oben „Beispielpreise, nur für Bildschirmfotos.“ (30-bezahlseite, 142-klein). In 131-klein-abholen bleibt unter dem Code fast der halbe Schirm leer, obwohl der Code größer sein könnte.

Aufgaben nach Wirkung
**Paketlotse-D1** · 08-abholen-drei, 17-retouren-frist-nah, 18-retouren-zwei-abzuschicken, 22-retouren-geld-ueberfaellig
- Stört: Knopfbeschriftung klingt wie bereits erledigt.
- Lösung: Statt der Pille links in der Zeile ein leerer Kreis zum Abhaken (28 pt, Rand 1,5 pt #11151F, Tippfläche 48 pt). Rechts daneben klein die Handlung „Abhaken, wenn abgeholt“, „… abgeschickt“ bzw. „… Geld da ist“ (13 pt, #5A6070). Beim Tippen füllt sich der Kreis mit einem Haken.
- Abnahme: In den Listenzeilen gibt es keine umrandete Pille mehr; „Geld ist da“ steht nirgends neben „Geld erwartet“.

**Paketlotse-D2** · 30-bezahlseite, 142-klein-bezahlseite
- Stört: Der Hinweis „Beispielpreise, nur für Bildschirmfotos.“ wirkt wie ein vergessener Testtext.
- Lösung: Zeile in der Fassung für Kunden entfernen und echte Store-Preise anzeigen.
- Abnahme: In der Kopfzeile steht nur das Schließen-Kreuz.

**Paketlotse-D3** · 131-klein-abholen
- Stört: Auf dem kleinen iPhone ist der Code einzeilig und kleiner, darunter liegt eine große leere Fläche.
- Lösung: Bei nur einer Abholung den Code auch hier zweizeilig zu je drei Zeichen setzen, Ziffernhöhe etwa 105 pt, Zeilenabstand 12 pt.
- Abnahme: Der Code füllt die Breite in zwei Zeilen, zwischen „Ändern“ und Menüleiste bleiben höchstens 60 pt.

**Paketlotse-D4** · 06-abholen-eine, 111-abholen-dunkel (Markenzeichen)
- Stört: Am Automaten zählt nur der Code, doch Frist, Knopf und Menü bleiben gleich laut im Bild.
- Lösung: Antippen des Codes öffnet eine Vorzeige-Ansicht: weißer Grund, volle Helligkeit, Code quer über den ganzen Schirm (Ziffernhöhe etwa 200 pt), darunter nur das Klebeband. Ziehen am Band reißt es ab und meldet „Abgeholt“, mit spürbarem Rattern je Tag. Tippen schließt die Ansicht.
- Abnahme: Neues Bild zeigt nur Code und Band, ohne Menü und Knopf.

**Paketlotse-D5** · 53-abholen-groesste-schrift
- Stört: Dem Band fehlen die Tage, und der Ort steht erst angeschnitten unter dem Knopf.
- Lösung: „Packstation 127“ direkt unter „Winterjacke“ (28 pt), Straße darunter weglassen und in „Ändern“ zeigen. Unter dem Band links „heute“, rechts „Do. 31.“ (22 pt). Code dafür 15 % kleiner.
- Abnahme: Ort, Code, Frist und Knopf stehen ohne Rollen vollständig im Bild.

### Prüfer 3
| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 9 |

Gesehen: Blatt und 29 Einzelbilder (hell, dunkel, klein, größte Schrift, lange Namen, langer Code).
Stark: Der Abholcode füllt den Bildschirm. Das Klebeband reißt Tag für Tag ab, der gezeichnete Karton öffnet sich. Das ist ein echtes Markenzeichen aus dem Thema.
Keine Note liegt unter 9. Die folgenden Punkte sind Feinschliff, kein Hindernis.

#### Aufgaben nach Wirkung
**Paketlotse-D1 · 21-retouren-frist-verpasst**
- Stört: Der Text sagt „Frag beim Laden nach“, der Hauptknopf „Ich hab's abgeschickt“. Rat und Knopf passen nicht zusammen.
- Lösung: Satz „Frag beim Laden nach.“ streichen. Gefüllter Knopf (#10141F, vorhandene Höhe) „Text an den Laden kopieren“, darunter der Umrissknopf „Ich hab's abgeschickt“ wie in 10-abholen-code-fehlt.
- Abnahme: Bei verpasster Frist ist der gefüllte Knopf die Nachfrage; „abgeschickt“ hat nur einen Rand.

**Paketlotse-D2 · 01-start-paket-heute, 46-start-lange-liste, 07-abholen-zwei**
- Stört: In der Liste „noch 6 Tage“, auf dem Band sieben Stücke (25. bis 31.). Wer zählt, stutzt.
- Lösung: In Listen nur „bis Do. 31. Dez.“ fett schreiben und die Tageszahl weglassen; ab zwei Tagen Rest „bis morgen“ und „nur noch heute“. Gleiches gilt für „noch 12 Tage“ bei Retouren.
- Abnahme: Keine Zahl auf dem Bild widerspricht der Anzahl der Bandstücke.

**Paketlotse-D3 · 149-klein-bezahlseite-groesste-schrift**
- Stört: „Verlängert sich automatisch.“ endet genau an der Knopfleiste; der Kündigungshinweis ist verdeckt und es sieht fertig aus.
- Lösung: Bei großen Schriftstufen den Untertitel „Für alle, die viel bestellen …“ weglassen. Der Platz geht an „Verlängert sich automatisch. Kündbar bis 24 Stunden vor Ablauf.“.
- Abnahme: Preis, Abbuchungstag und Kündigungssatz sind ohne Rollen über dem Knopf lesbar.

**Paketlotse-D4 · 31-ich**
- Stört: Die Schalter sind mittelblau (#5B80B5), eine Farbe, die sonst kein Bedienelement trägt.
- Lösung: Eingeschaltet #10141F wie die Hauptknöpfe, im Dunkeln #F4F7FC mit dunklem Griff.
- Abnahme: Schalter und Hauptknopf haben dieselbe Farbe.

**Paketlotse-D5 · 01-start-paket-heute (Markenzeichen weiterführen)**
- Lösung: Beim Tippen auf „Ist angekommen“ reißt das Band des Kartons oben rechts ab, der Karton klappt auf wie in 36-abholen-karton-offen; erst danach rückt die nächste Sendung nach (zusammen 0,6 s, bei „Bewegung reduzieren“ sofort). Bisher ist das nur unter „Abholen“ zu sehen.
- Abnahme: Neues Zwischenbild vom Start zeigt den offenen Karton neben „Laufschuhe“.
