# Monatsrest (Quedo) – Ergebnis Runde 8
- Zweig `claude/haushaltsbuch-leitbild`, Programmstand **34578b8ec30bc1110a295c615cdc2830b705c3b5** (Start 96dd53395). Darüber Fotosatz 947b53980 (136 Bilder). Kern, `.github`, `scripts` auf dem App-Zweig nicht geändert.
- **Zwei Läufe:** 51934457539: App gebaut, alle 136 Fotos, aber rot, weil zwei meiner neuen Tests sich nicht übersetzen ließen (kein Test lief). 51955916852: **grün, 147 Tests, 0 Fehler** (vorher 143), ohne Fotos. Zwischen beiden änderte sich nur die Testdatei, die Fotos zeigen also den Endstand.

T = Test, F = Foto. Pfade ab `Apps/Monatsrest/Sources/`, V = `Views/`.

| Punkt | Stand | Beleg |
|---|---|---|
| 1 Zeichnung beim Tippen | umgesetzt | V`SpendCurve.swift`: Fall = Betrag durch Rest, mindestens 8 pt. Alter Punkt blass (9 pt), neuer davor (10 statt 14 pt), dicht beieinander durch einen hellen Rand getrennt; weiter nur eine Linie nach rechts. Kleines iPhone: Kurve 14 pt höher, 51 statt 37 pt nutzbar. Gerechnet: 23,40 € und 60 € fallen um 8 pt (9 % groß, 16 % klein), 240 € um 27 % (25 und 14 pt). T `testFallMatchesTheAmount` (2.000 Beträge je Fall, vier Höhen), `testTypingDrawsOneLineToTheRight`, F 16, 17, probe-33, probe-80 (neu) |
| 2 Überzogener Topf | umgesetzt | V`PotsView.swift` `PotBar`: ganze Breite = ausgegeben, grau bis zur Grenze, 2 pt Lücke, rechts rot, beide Teile mindestens 8 pt. Texte und VoiceOver unverändert. T `testOverspentBarIsDrawn` (1 Cent, 29 von 60 = 48 %, dreifach, 60,75 von 20, 900 von 1, ohne Topfbetrag), F 25, probe-05, -18, -34, -44 |
| 3 Knapper Topf | umgesetzt | Wort und Balken bernstein: hell 5,1 zu 1, dunkel 9,6 zu 1 gegen den Seitengrund. T `testTightPotHasItsOwnColour`, F 26, probe-81 (neu) |
| 4 Kategorie warnt vor dem Buchen | umgesetzt, hinter „Mehr“ ohne Rot | „63,75 € zu viel“ in Rot, bei schon überzogenem Topf die Summe; Größe und Antippen unverändert. Ein Tag aus dem Vormonat löst keine Warnung aus. T `testTileWarnsBeforeThePotIsOverspent`, `testTooMuchFitsTheTile` (8 Sprachen, bis 999.999,99 €), F 17, 18, probe-03, -33, -42, -80. Siehe „Offen“ |
| 5 Letzter Tag im Minus | umgesetzt | V`RampView.swift`: Punkt am rechten Rand wie in 06 und 53. T `testLastDayLandsWithABracket`, F 48 |
| 6 „Beispielpreise“ | umgesetzt | Zeile und Text entfernt. Die Beispielpreise selbst gibt es nur im Prüfbau mit Foto-Schalter (`showsSamples`); in der ausgelieferten App liefert die Stelle immer „nein“, dort stehen nur Preise von Apple. F 43, 44, probe-11 |
| 6 Fixkosten leer | umgesetzt | Kein großer Knopf mehr, letzte Zeile „Eigene Fixkosten“ mit Plus. F 34 |

## Bewusst so
- Linker Teil des überzogenen Balkens grau (vorhandene Farbe): Die drei Prüfer nannten drei verschiedene Farben; Violett hieße „noch da“.
- Auf „Töpfe“ bleibt „zu viel 29,00 €“, nur auf den Feldern steht „29,00 € zu viel“, wie im Auftrag.
- Kleines Minus beim Tippen behält seinen alten Mindestabstand zur Nulllinie. Auf dem kleinen iPhone passt dort jetzt auch „0,00 €“ hin (F probe-78).
- Test auf Mindestabstand von 14 auf 8 pt gesenkt, Folge von Punkt 1; dafür prüft jetzt ein Test das wahre Verhältnis.
- Weggelassen: Tausenderpunkt (im Einkommensfeld setzt iOS die Schreibmarke, nur auf einer der beiden Seiten wäre uneinheitlich), Buchung auf der Monatslinie, Haken mit neuem Rest.

## Offen
- „Mehr“ ist eine iPhone-Liste: Die zweite Zeile sagt „… zu viel“, iOS zeigt sie dort voraussichtlich grau statt rot. Rot ginge nur mit einer eigenen Liste.
- Größte Schrift: Die Felder zeigen dort wie bisher keine zweite Zeile, also auch keine Warnung; hinter „Mehr“ steht sie.
- Rote kleine Schrift auf den hellvioletten Feldern: 4,45 zu 1, knapp unter 4,5. Die Farbe war schon vorher so, ist jetzt aber öfter zu sehen.

## Nicht geprüft
Echtes iPhone, Bewegung beim Tippen, „Mehr“ geöffnet, VoiceOver, Kauf. Fixkosten leer nur groß und auf Deutsch, die Warnung auf den Feldern nur auf Deutsch fotografiert (andere Sprachen nur berechnet). Neue Texte ohne Muttersprachler. Alle 136 Bilder angesehen: 41 geänderte groß, die 95 übrigen (Datei für Datei gleich wie in Runde 7) auf Übersichtsbögen.
