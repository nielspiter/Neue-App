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
