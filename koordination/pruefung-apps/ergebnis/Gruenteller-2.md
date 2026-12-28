# Grünteller, Lauf 2 (28.12.2026)

**Stand:** `claude/gruenteller-leitbild`, `d31826bc158f7486e11b70f0cbaf1b89267c3f37` (Ausgang `810a826334d369db7a19b20f656f01be89b59463`).

**Prüfläufe:** Zweig `claude/pruef-gruenteller2` (`407f209769092bed799613b58c13d3ed1ae4b410`, Intel-Rechner, nur diese App).
CI 52216671662, voller Fotosatz 52216670541 (101 Fotos). Beide gestartet, nicht abgewartet; „Übersetzungen und Proxy“ ist dort grün.

**Alte Läufe:** Abbruch um 03:14 Uhr UTC verlangt, da warteten beide App-Bauten noch. CI 52214272243 begann den Bau trotzdem (03:19) und läuft
weiter, nicht erneut eingegriffen. Fotolauf 52214288049 wartete noch und ist abgebrochen (erst der erzwungene Abbruch griff).

## Je Punkt

| Nr. | Änderung | Test (scheitert ohne die Änderung) |
| --- | --- | --- |
| N1 | Eine Regel für „unklar“ (`SafetyLimit.isIodineUnclear`) und ein gemeinsamer Tag (`DayCover`: Haken, Jod und Algen der übrigen Mahlzeiten). Danach richten sich Feld, Überschrift, Plus, Satz darunter, Hinweis, gespeicherter Teller, Eintrag ohne Foto, Bezahlseite, Export und Woche. „Unklar“ gewinnt immer gegen den Haken | `testFieldNoteAndWeekNeverContradictEachOther` (6 Nährstoffe, 8 Mengen, eigene Algen, 5 Haken-Fälle, 3 Fälle anderer Mahlzeiten), `testSeaweedAndIodineTabletGiveNoGoodNote` |
| N2 | Zusätze neben Soja-, Hafer- und Mandeldrink werden in acht Sprachen gelesen, auch „angereichert“ und „Vitamin B12“; vier neue Einträge für Hafer und Mandel mit Zusatz. Calcium oder B12 ohne Drink steht unter „Nicht gefunden“ | `testDrinkExtrasAreReadInEveryLanguage` |
| N3 | „grüne Bohnen“ in jeder Beugung, dazu Lücken in EN, ES, IT, PT, NL, PL | `testGreenBeansAreNeverKidneyBeans` |
| N4 | Der Haken speichert, ob er Tages- oder Wochendosis war (`SupplementLog.weekly`) | `testSwitchingTheDoseChangesNothingBackwards`, `testOldTicksAreStampedOnce` |
| N5 | „von dir abgehakt am Sonntag, 22. November, gilt bis …“ statt „1-mal diese Woche“ | `testWeeklyDoseFromLastWeekNamesItsDay` |
| N6 | Läuft die Wochendosis von einem früheren Tag noch, steht „Neu genommen“ darunter und trägt eine neue ein; die alte bleibt. Zurücknehmen geht am selben Tag | `testNextWeeklyDoseIsAddedNotDeleted` |

Über N1 hinaus gefunden und mit derselben Regel behoben: 360 µg Jod im Essen plus Tablette hieß am Teller „gut“, in der Woche „unklar“;
„Platz für Jod“ im Verlauf, obwohl Jod unklar war.

## Übernommen

- `c9bbd5ca49a7079cba3223d93be3e58485fc5a8a` (Niederländisch, Polnisch); die eigene Lösung in `vegan.ts` ist dafür entfernt.
- `41a6a9c07784b4f87d5a54464196a9620f6bf9fe` (Textprüfung überspringt Apps/Restitu).
- `b2a1e7da493301b7054d673380ddd4ca245e895a` (Hilfe-Nummern nach Land, vom Ketoblick-Zweig), genau dieser Commit.

## Hier geprüft

- Unter Linux: 71 Tests der Rechenteile ohne Fehler. Je Mangel die Änderung einmal zurückgenommen: Der Test schlug jedes Mal an.
- Vermittler: 169 Tests und Typprüfung ohne Fehler. Textprüfung endet mit 0. Alle Swift-Dateien ohne Schreibfehler.
- Nicht geprüft: Die Oberfläche und die Tests des Kerns (Hilfe-Nummern) sind hier nicht übersetzbar; das zeigt erst der Mac-Lauf.

## Entscheidungen

- Alte Haken ohne Angabe bekommen beim ersten Start die dann eingestellte Dosis, einmalig. Was früher galt, ist nicht mehr feststellbar.
- „Unklar“ gilt am Teller nur, wo sonst „gut“ stünde oder die Tablette abgehakt ist. Ein Brot am Sushi-Tag heißt weiter „noch Platz“.
- Algen am Montag machen die Woche unklar, den Teller am Mittwoch aber nicht: anderer Tag. Ein Teller vom Mittwoch kann also „gut“ zeigen.
- „Drink mit B12“ ohne Calcium-Angabe zählt wie bisher mit Calcium und B12.
- Mitteilungen: Die Erinnerungen nennen keine Stufe, daran ist nichts geändert; gemeint und geändert ist der Hinweis unter dem Teller.
- „Neu genommen“ erscheint ab dem Tag nach der Einnahme.

## Offen

- Beide Läufe und die Fotos ansehen, vor allem 60, 61, 67, 88, 89, 114, 115 (neu: Algen mit Jod-Tablette, „Neu genommen“ schmal und groß).
- Am Gerät: Übernahme alter Haken beim Update, Tageswechsel, Mitteilungen, echte KI-Antworten.
- Hilfe-Nummern: Quellen laut Kern-Commit nur aus Suchauszügen, vor dem Hochladen nachsehen.
- K10 (Name, Anschrift) beim Inhaber; Nährwerte durch eine Fachperson; Texte durch Muttersprachler.
- Vor dem Hochladen den Vermittler mit Rezept `vegan` und `types.ts` neu veröffentlichen.
