# Monatsrest (Quedo) – Ergebnis Runde 6
- Zweig `claude/haushaltsbuch-leitbild`, Programmstand **6372c9cc134b59802eb3c3c15578d2ef61d858de** (Start f1d4daca8). Fotosatz als eigener Commit a876f32c6a6627c6f1be9f44de93e669084d1014 (132 Bilder). Kern, `.github` und `scripts` nicht geändert.
- **Zwei Läufe:** 51858046023 (Prüfstand 1af25cd9d): Bau grün, 134 von 135 Tests, voller Fotosatz. Rot war nur der neue Test zu N2, weil sein Beispiel falsch gewählt war (Einnahme erst am letzten Tag, dann steht „bleibt übrig“ gar nicht da). 51873314439 (d922c44c3 = Endstand): grün, 135 Tests, 0 Fehler, 22 Bilder neu. Vorher 129 Tests.

T = Test, F = Foto. Pfade ab `Apps/Monatsrest/Sources/`.

| Punkt | Stand | Beleg |
|---|---|---|
| N1 geänderter Vertrag | umgesetzt | `StatementImport.swift`, `fits`: abgehakt gilt nur der gebuchte Betrag. 64 abgehakt, Vertrag 72,10, Bank 72,10: Frage, nach „Ja“ Rest 1.927,90, „Rückgängig“ stellt alles her. T `testChangedContractAsksWhenTheBookingDiffers` |
| N2 zwei Texte an der Nulllinie | umgesetzt | „0,00 €“ entfällt, wenn die Klammer da ist. T `testRecoveredLastDayHasOneTextAtTheZeroLine`, F 53 (neu) |
| N3 Notiz-Tastatur | umgesetzt | Wartezeit vor dem Öffnen, einmal nachfassen, Tipp in die ganze Zeile hilft auch. T `testNoteOpensItsKeyboard` (echtes Fenster, Tastatur kommt und bleibt), F 19 in beiden Läufen richtig |
| Tippen: klarer Abschluss | umgesetzt | Zeile „Antippen bucht 23,40 €“; mit Betrag werden die Felder violett; ein Tipp speichert sofort, das Feld zeigt 0,35 s einen Haken und „23,40 € gebucht“, dann schließt die Seite. F 16, 54 (neu), probe-03, probe-33 |
| Tippen: Felder abgeschnitten | umgesetzt | Zwei Reihen, sechs Felder ganz sichtbar, das letzte ist „Mehr“ mit allen übrigen. Kurve dafür 112 statt 172 hoch. T `testEveryCategoryHasAPlaceOnThePad`, `testCategoryNamesFitTheirTiles` |
| Bedeutung an der großen Zahl | umgesetzt | Steht jetzt überall direkt über der Zahl: Monat, Tippen, Töpfe („Übrig von 730,00 €“), Vergleich („Ausgegeben, ohne Fixkosten“), Fix („Diesen Monat“), Bon („Summe“). F 25, 29, 31 |
| Töpfe: eine Zahl, eine Bedeutung | umgesetzt | Rechts immer Wort und Zahl: „noch 176,25 €“ oder „zu viel 29,00 €“, Ausgegebenes klein darunter; auch auf den Feldern beim Tippen. Überzogener Balken leer mit rotem Strich. T `testOverspentPotShowsHowFarOver`, `testOverspentBarIsDrawn`, F 25, probe-44 |
| Vergleich: Linie passt zur Zahl | umgesetzt | Beide Linien steigen von null, die höhere ist der teurere Monat; „87,35 € mehr“ groß in Violett; „Nach Kategorie, ausgegeben“ über den Balken. T `testComparisonLinesMatchTheSentence`, F 29, 30, 50, 51, probe-19, probe-76 |
| Kommende Tage antippbar (Prüfer 2 und 3) | umgesetzt | Offener Punkt nennt Tag und geplanten Rest; Tage mit Abbuchung sind gefüllt und nennen sie. T `testFingerPicksTheDaysToCome`, F 52 (neu), 04 |
| „Beispielpreise“ neben dem Titel | umgesetzt | Steht nur auf Bildschirmfotos und jetzt ganz unten; im App Store gab es das Wort nie. F 43 |
| Größte Schrift | umgesetzt | Tippen: Ziffern 34, „Danach pro Tag“ mit Betrag in einer Zeile, vier Felder ohne Rollen; „31.“ am Monatsende; mehr Abstand in Buchungen, Bon, Bezahlseite. F probe-14 bis probe-25, probe-73, probe-74 |

## Bewusst anders oder weggelassen
- Kein Pluszeichen in den Feldern (nur Prüfer 3): in drei Spalten kein Platz, Farbe und Zeile sagen es.
- Vergleich: Die Legende und der Betrag am Abstand bleiben (Prüfer 1 wollte beides anders): Am Monatsanfang, am Monatsende und bei „25. Nov. – 24. Dez.“ passen Namen nicht an die Linien. Groß bleibt das Ausgegebene, der Unterschied steht darunter wie „pro Tag“ auf „Monat“.
- Roter Balken von rechts entfernt: Prüfer 3 nennt ihn als Grund für die 8, Prüfer 1 wollte ihn behalten, Prüfer 2 sagt nichts dazu.
- Nur von einem Prüfer genannt, nicht gebaut: Perlen statt Kurve beim Tippen, größere Perlen, Datumsspalte in Buchungen, anderer Satz im Minus, neue Vorteilszeilen der Bezahlseite.
- Kleines iPhone: Die Kurve beim Tippen ist nur noch rund 50 hoch. Ein kleines Minus steht dort ohne „0,00 €“, die Zeile darunter nennt den Betrag (probe-78).
- Beim Tippen in größter Schrift steht „8 Tage je … weniger“ nicht mehr da, VoiceOver liest es weiter.
- Italienisch heißt „Spesa alimentare“ jetzt „Alimentari“, damit es ins Feld passt. Die Kategorie selbst ist unverändert, alte Daten bleiben lesbar.
- Geänderte alte Erwartungen, alle wegen der neuen Darstellung: Überzug des Topfs (Balken leer, Satz „… ausgegeben“) und Zeichnung des Vergleichs gespiegelt. Ein Test umbenannt und neu gefasst, keiner entfallen.

## Nicht geprüft
Echtes iPhone, VoiceOver beim Benutzen, Bewegung (Haken, Schließen), Antippen von „Mehr“ von Hand, Kauf, echte Bankdateien. Der Tipp auf ein Feld samt Haken ist nur als Foto des Zustands belegt, nicht als bedienter Ablauf. Übersetzungen ohne Muttersprachler; Breiten in 8 Sprachen bei 327 gerechnet, Fotos nur DE, FR, PL. Bei 320 nur die Feldbreite. Alle Fotos angesehen; 110 Bilder stammen aus Lauf 1, danach änderten sich nur die Seiten der 22 neu gemachten.
