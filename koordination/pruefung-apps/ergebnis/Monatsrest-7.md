# Monatsrest (Quedo) – Ergebnis Runde 7
- Zweig `claude/haushaltsbuch-leitbild`, Programmstand **96dd533951f5b3ba80bb78ea32ad620f032da923** (Start a876f32c6). Fotosatz als eigener Commit darüber (134 Bilder). Kern, `.github` und `scripts` nicht geändert.
- **Drei Läufe:** 51881258465 (Bau und 143 Tests grün, Fotos nach 19 Bildern: ein Simulator-Aufruf hing bis zur Zeitgrenze, darum insgesamt rot). 51911994416 (gleicher Programmstand, grün, 93 Bilder; das kleine iPhone fehlte, weil meine neue Hänger-Sperre im Prüfskript zu kurz war). 51926712271 (**Endstand, grün, 143 Tests, 0 Fehler**, 28 Bilder samt kleinem iPhone). Vorher 135 Tests.

T = Test, F = Foto. Pfade ab `Apps/Monatsrest/Sources/`, V = `Views/`.

| Punkt | Stand | Beleg |
|---|---|---|
| K1 Rest hinter „Mehr“ | umgesetzt | Jede Kategorie mit Topf nennt dort ihren Rest als zweite Zeile (`BudgetStore+Views.swift` `potRest`). Töpfe stehen vor nie benutzten Vorschlägen, bei gleicher Häufigkeit zuerst (`padCategories`). „zu viel …“ auf den Feldern in Rot. T `testPotsAreNeverHiddenWithoutTheirRest`, F probe-42. Die offene Liste selbst ist auf keinem Foto |
| K2 doppelt buchen | umgesetzt | Sperre als erste Zeile in `save`. T `testTwoTapsAtOnceBookOnlyOnce`: echte Seite im Fenster, zwei Aufrufe direkt hintereinander, eine Buchung, eine Meldung |
| Vorher/Nachher beim Tippen | umgesetzt | V`SpendCurve.swift`: blasser Ring auf alter Höhe, Strich, neuer Punkt; die alte Linie nach rechts ist weg. Abstand Mitte zu Mitte 20 pt, bei 50 pt hoher Kurve 18 pt; er wächst mit dem Betrag, alles ausgegeben = genau null. T `testBeforeAndAfterAreAlwaysApart`, `testTypingDrawsOneLineToTheRight`, F 15–18, 20, probe-32, -33, -58, -71, -78 |
| Verborgene Beträge | umgesetzt | Drei Punkte ohne €-Zeichen, auf der Mitte der Ziffern, beide Reihen ab derselben Kante; Zeilenhöhe wie mit Betrag. T `testHiddenAmountKeepsItsPlace`, F 12, 55 (neu) |
| Vergleich am Monatsanfang | umgesetzt | Passt der Betrag nicht zwischen Punkt und Grundlinie, steht er neben oder über dem Punkt. T `testEarlyInTheMonthTheDifferenceStandsAboveThePoint`, `testComparisonLabelNeverTouchesALine` (mehr Fälle, Grundlinie dazu); 60.000 Zufallsfälle nachgerechnet, keine Berührung. F 50, 51, 29, probe-76 |
| Überzogener Topf | umgesetzt | Steht oben, Balken rot von links, so lang wie der Betrag, der zu viel ist, mindestens 24 pt. T `testOverspentPotsComeFirst`, `testOverspentBarIsDrawn`, F 25, probe-05, -18, -34, -44 |
| Größte Schrift, Kontoauszug | umgesetzt | Fest bleibt nur der Knopf, der Hinweis rollt unter den Fragen mit, oben „6 neu, 2 zu prüfen“. Beide Fragen samt Betrag ganz zu sehen. F probe-23 |
| Größte Schrift, Bezahlseite | umgesetzt | Zuerst „Beliebig viele Töpfe“, „150 Bon-Fotos im Monat“, dann beide Preise, erste Abbuchung und Knopf „7 Tage gratis“, alles ohne Rollen. Die Gratis-Grenzen stehen als Satz darunter. F probe-24 |
| Balken mit zwei Bedeutungen | umgesetzt | „Vergleich“: je Kategorie zwei dünne Striche in den Farben der Linien, ohne Vormonat einer. Auf den Bildern ruhig. T `testCategoryRowsDrawBothMonths`, F 29, 30, 50, probe-06, -76 |
| Langer Vertragsname | umgesetzt | Bis drei Zeilen, größte Schrift fünf. F probe-41, probe-45 |
| Letzter Tag beim Tippen | umgesetzt | „Danach übrig“, „heute ist der letzte Tag“, Zeichnung wie Bild 06. T `testLastDaySaysWhatIsLeft`, F 49, probe-79 (neu) |

## Nebenbei
- Auf Foto 19 fehlte in zwei Läufen das Notizfeld; dort war der Simulator sehr langsam. Ursache nicht sicher bestimmt. Die Zeile bleibt jetzt offen, während die Tastatur aufgeht, und es wird nachgefasst; das Prüfskript wartet bei diesem Foto außerdem länger. F 19 stimmt wieder.
- Foto 51 war in Lauf 2 durch den Simulator gestört (schwarze Streifen) und ist neu gemacht.

## Bewusst anders oder weggelassen
- Die Höhe des Sprungs beim Tippen ist kein genauer Maßstab mehr (Vorschlag Prüfer 1). Der alte Test auf wahren Maßstab ist durch Tests auf Mindestabstand, Reihenfolge und Nullpunkt ersetzt. Ebenso folgen Balken des überzogenen Topfs und die Zeile am letzten Tag dem neuen Aussehen; „Heute 23,40 € weniger“ entfällt dort.
- Nur von einem Prüfer genannt, nicht gebaut: Restlinie oder Perle in den Töpfen (neues Zeichen), Tausenderpunkt beim Tippen, Punkte vor „Demnächst“, Verweis auf Beratung, „Demnächst“ neben „Rückgängig“, Töpfe auf der normalen Bezahlseite.
- Bild 02: Die Schreibmarke des iPhones steht weiter dicht an der Null; das ist das Eingabefeld von iOS.

## Nicht geprüft
Echtes iPhone, Bewegung beim Tippen, „Mehr“ von Hand geöffnet, zwei echte Finger, VoiceOver, Umschalten der verborgenen Beträge von Hand, Kauf. Größte Schrift nur auf dem großen iPhone und auf Deutsch. Neue Texte in 8 Sprachen ohne Muttersprachler. Alle 134 Bilder angesehen; 106 davon stammen aus den Läufen 1 und 2, danach änderten sich nur Notizzeile und zwei Abstände bei größter Schrift.
