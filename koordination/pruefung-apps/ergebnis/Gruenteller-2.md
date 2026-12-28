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

## Nachtrag Lauf 3 (28.12.2026)

App-Stand `6043e61d9ecde59a49fb58292f473c25ef609792`, Prüfzweig `claude/pruef-gruenteller3` (`ca01bd433ea6aff4be1f0e840c224eed4bcacdd2`).

**Roter Test in 52216671662:** Die Deckung war richtig: Sonntag bis Samstag, sieben Kalendertage. Falsch war nur der geschriebene Tag, denn gerechnet
wurde in Berliner Zeit, geschrieben in der Zeitzone des Rechners. In der App sind beide gleich, dort trat der Fehler nicht auf. Der Text nimmt jetzt
dieselbe Zeitzone wie die Rechnung. Neuer Test: sechs Zeitzonen, drei Uhrzeiten, genau sieben Tage, Samstag, 28. im Text.

| Punkt | Änderung | Test (scheitert ohne die Änderung) |
|---|---|---|
| P1 | Haken ohne Angabe zählen nur an ihrem Tag, `stampOld` entfällt | `testOldTicksCoverOnlyTheirDay` (ersetzt `testOldTicksAreStampedOnce`, der das Gegenteil verlangte) |
| P1, Nachtragen | Überschrift bei B12: „Wochendosis nachtragen“ oder „Tages-Tablette nachtragen“, 8 Sprachen | `testCatchUpNamesTheDose` (kein Gegenversuch, prüft Schlüssel und Texte, nicht die Ansicht) |
| P2 | Die Zeile eines Tellers kennt die übrigen Mahlzeiten und Haken des Tages | `testPlateRowFollowsTheDay` |
| P3 | Calcium nur als ganzes Wort | `testDrinkExtrasAreReadInEveryLanguage` |
| P4 | Spray, dazu Pulver, Lutschtablette, Ampulle, Spritze gelten als Präparat | derselbe |
| P5 | „mit B12“ rechnet nur B12: drei neue Einträge (Pflanzen-, Hafer-, Mandeldrink mit B12) | derselbe und `testEveryFoodIsFoundByItsOwnWords` |

**Entscheidungen:** Wer in einer alten Fassung wirklich eine Wochendosis hakte, sieht jetzt zu wenig statt zu viel und kann nachtragen.
„Angereichert“ allein heißt weiter mit Calcium; „angereichert mit B12“ zählt nur B12. Zwei bestehende Testerwartungen und die Wortlisten sind für P5
angepasst („soy milk with B12“, Mandelmilch mit B12). Sie verlangten Calcium, das niemand genannt hat.

**Kern:** e8c1ea99c, dann 62617f06e übernommen (b2a1e7da4 war drin). Nicht selbst getestet, die Kern-Tests brauchen den Mac.

**Geprüft:** Linux 74 Tests ohne Fehler in Berlin, UTC, Los Angeles und Tokio; die UTC-Fassung ist der Endstand. Gegenversuche für Zeitzone, Dauer und P1 bis P5
schlugen an. Übersetzungen OK. Die Ansichten sind unter Linux nur auf Schreibfehler geprüft, nicht übersetzt.

**Läufe:** CI 52261157281, Fotosatz 52261158685 (sichtbar geändert: Überschrift beim Nachtragen). 52216670541 läuft weiter, sein App-Bau war fertig;
er zeigt den alten Stand.

**Offen:** Ergebnis beider Läufe; Fotos ansehen, vor allem 60, 61, 67, 88, 89, 114, 115; Gerät; Fachperson; Muttersprachler für die neuen Texte;
Quellen der Hilfe-Nummern; K10; Vermittler neu veröffentlichen.
