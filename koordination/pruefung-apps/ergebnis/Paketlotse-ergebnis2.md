# Paketlotse (Pakuno): Ergebnis Lauf 2

- Zweig: `claude/paket-leitbild`
- Commit: `05d5e719f0b394a6fd798ea0c3c4d86c6d71e7cb`
- Prüflauf (Bauen und Tests): 51035366135, grün
- Fotolauf: 51035517995 wartet seit 10:35 Uhr UTC auf einen Mac, vom letzten Stand gibt es noch KEINE Fotos. Vorhanden: 50979232554 (alle, erster Stand) und 51000298134 (11 Fotos, vorletzter Stand), Fotos auf Zweig `claude/pruef-paketlotse` unter `docs/screenshots/Paketlotse-*.jpg`

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| P3 | offen | Muster und Tests vorhanden, kein echtes Etikett | Inhaber: je ein echtes Etikett Hermes, Amazon, GLS |
| P4 | offen | siehe N4 | – |
| P5 | offen | kein Netzaufruf; die App kündigt ihn nicht mehr an | Inhaber: Vertrag mit einem Datendienst |
| N1 | umgesetzt | Nummern mit Leerzeichen werden ganz erkannt, Datum davor stört nicht, sonst bleibt der ganze Text stehen; Test `testSpacedNumbersAreFoundWhole` | – |
| N2 | umgesetzt | heute „In Zustellung“ steht unter „Heute“; Test `testOutForDeliveryTodayBeatsOldDate` (ersetzt den falschen Test) | – |
| N3 | umgesetzt | Ausweichzeiten bei kurzer Frist, sonst Hinweis; Test `testShortDeadlineStillGetsReminder` | – |
| N4 | offen | aus dieser Umgebung sind die Seiten der Paketdienste gesperrt. Schon da: die Nummer liegt beim Öffnen in der Zwischenablage | die 12 Adressen am iPhone öffnen |
| N5 | umgesetzt | Textfeld mit eigener Umrechnung; Test `testAmountInput` | – |
| N6 | umgesetzt | `STORE.md` heißt überall Pakuno, Ankündigung in der App entfernt, Zusagen-Tabelle | – |
| D1 | umgesetzt | `Views/PickupSlip.swift`: Schein mit 72-pt-Code, Lochkante, Abriss, heller Bildschirm; Fotos 3, 1 | Abriss und Helligkeit nur am iPhone sichtbar; Strichcode bewusst weggelassen |
| D2 | umgesetzt | Wochenstreifen mit Würfeln, Tipp springt zur Zeile; Foto 2 | – |
| D3 | umgesetzt | Sätze mit Einzahl und Mehrzahl; Tests `testHeadlineSentences`, `testPlaceIsNamedOnce` | „Heute kommt: Laufschuhe“ statt „Laufschuhe kommen heute“, weil die App nicht weiß, ob ein Name Mehrzahl ist |
| D4 | umgesetzt | Fotos 5, 5b, 5c | – |
| D5 | umgesetzt | Foto 4; Test `testReturnRowNamesOneStep` | – |
| D6 | umgesetzt | Foto 7 | Käufe nur im echten App Store prüfbar |

Zusätzlich: eigene Seite „Ich“ ohne den falschen Hinweis auf eine Foto-Auswertung durch KI.

**Offener Punkt, vor der Freigabe prüfen:** Im Fotolauf 51000298134 blieben 2 Fotos weiß (5b, 5d), eines (2-sendungen) zeigte nur den Startübergang. Im Lauf davor trat das nicht auf. Vermutete Ursache ist das Leeren der Daten beim Start, das nur für die Fotos eingebaut war; bewiesen ist das nicht. Es ist entfernt, und „Alle Daten löschen“ löscht jetzt einzeln (Test `testDeleteAllLeavesNothing`). Ob die weißen Bilder weg sind, zeigt erst Lauf 51035517995, dort besonders 2, 5b, 5d und das neue Foto 6b-alles-geloescht. Bricht er mit „not acquired“ ab: `gh run rerun 51035517995 --failed`.

Belego, Startbahn und LimitBell löschen „alle Daten“ noch auf die alte Weise (`context.delete(model:)`). Dort wurde kein Fehler gesehen; falls sich die Vermutung bestätigt, dort ebenso ändern.
