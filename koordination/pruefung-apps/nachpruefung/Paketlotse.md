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

