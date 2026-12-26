# Monatsrest (Quedo) – Ergebnis Runde 9
- Zweig `claude/haushaltsbuch-leitbild`, Programmstand **cf899d6c202c0b3ba4c86755a79c3088ddbcee80** (Start 947b53980). Darüber Fotosatz **67a6ee37ead73525d7d041e568ed06872c7924c5** (142 Bilder, 6 neu). Kern, `.github`, `scripts` auf dem App-Zweig nicht geändert.
- **Ein Mac-Lauf, 51967691746: grün, 152 Tests, 0 Fehler** (vorher 147, 5 neue), Bau, Tests und voller Fotosatz zusammen. Nur Bilder abgelegt, ohne Mac: 51985796114. `check_strings.py`: OK.

T = Test, F = Foto. Pfade ab `Apps/Monatsrest/Sources/`, V = `Views/`.

| Punkt | Stand | Beleg |
|---|---|---|
| 1 Topf-Balken | umgesetzt | V`PotsView.swift` `PotBar`: links grau = ausgegeben, 2 pt Lücke, rechts der Rest violett, knapp bernstein, überzogen unverändert grau und rot. Nichts ausgegeben ganz violett, aufgebraucht ganz grau, jeder sichtbare Teil mindestens 8 pt (auch 1 Cent). T `testBarShowsSpentOnTheLeftAndTheRestOnTheRight`, `testOverspentBarIsDrawn`, `testTightPotHasItsOwnColour`. F 24 bis 27, probe-05, -18, -34, -35, -44, -52, -65, -74, -81 |
| 1 Beispiel und andere Stellen | umgesetzt | Das Beispiel in 27 zeigt denselben Balken, nicht mehr blass (halbes Grau wäre kaum zu sehen). Begrüßung und Bezahlseite haben keinen solchen Balken, ein Widget gibt es nicht |
| 1 Grau gegen den Seitengrund | umgesetzt | Vorhandenes Grau `C9CDD6` / `4D5365`: 1,59 zu 1 hell, 2,34 zu 1 dunkel (die alte leere Schiene hatte 1,14 und 1,32). T `testGreyAndRedStandOut` |
| 1 VoiceOver | unverändert richtig | Der Text nennt Rest, Topfbetrag, Tagesbetrag und Warnung; der Balken selbst wird nicht vorgelesen |
| 2 „Demnächst“ bleibt stehen | umgesetzt | Umsortieren nach dem Buchen ganz entfernt (V`MonthView.swift`, `RootView.swift`). F 04 und 09: gleiche Höhe, 13 nur Streaming, probe-85 klein. Die Rückgängig-Zeile sitzt wie bisher über der Menüleiste und verkürzt den Rollbereich, darum ist alles erreichbar. Kein eigener Test, nur Fotos |
| 3 K1 Rot | umgesetzt | `BD3C56`, 4,71 zu 1 auf den Feldern. T `testGreyAndRedStandOut` (vier Untergründe, hell und dunkel), F 17, 18, probe-33, -80 |
| 4 Angetippter Tag | umgesetzt | `BudgetStore+Views.swift` `entries(at:of:in:)` ordnet mit derselben Regel zu wie die Linie, darum stimmt die Summe immer. Zeilen antippbar. T `testDayListAddsUpToTheNamedAmount` (jeder Tag, zwei Monatsanfänge, Einnahme, Vorgebuchtes, bezahlte Fixkosten, letzter Tag). F 11: 89,00 + 53,45 = 142,45 €; 52, 56, 57, probe-82, -83, -84 |
| 4 „Zurück zu heute“ | umgesetzt | Rechts, wo sonst „So gerechnet“ steht. T `testWayBackFitsBesideTheDay` (8 Sprachen, kleines iPhone) |
| 5 Punkt vor dem Datum | umgesetzt | Dieselbe Zeichnung wie auf der Linie (V`RampView.swift` `RampRing`), im Minus keiner. T `testComingRowCarriesTheDotOfTheLine`, F 04, 05, 07, 12, probe-62 |
| 6 Schuldnerberatung | **nicht gebaut**, heutiger Satz bleibt | `schuldenberatung.at`, `meine-schulden.de` und `schulden.ch` sind aus dieser Umgebung nicht erreichbar. Eine Suche allein ist keine Prüfung der offiziellen Seite, deshalb kein Link. Nötig: diese drei Adressen in den Netzwerk-Einstellungen freigeben, dann nachholen |

## Randfälle zu Punkt 4
- **Leerer Tag:** „Keine Buchung“, „Nur Fixkosten, schon abgezogen“ (F 56) oder bei kommenden Tagen „Keine offenen Fixkosten“ (F 57). Vier neue Texte in 8 Sprachen, ohne Muttersprachler.
- **Bezahlte Fixkosten** stehen nicht in der Tagesliste: Sie sind vom ersten Tag an abgezogen und gehören nicht zum genannten Betrag.
- **Ausgabe und Einnahme gleich hoch:** Es steht nicht mehr „nichts ausgegeben“ da, sondern 0,00 €.
- **Neue Buchung bei gewähltem Tag:** Gehört sie nicht zu diesem Tag, springt die Seite zurück zu heute. Im Fotobetrieb abgeschaltet, also weder fotografiert noch getestet.
- **Mitternacht:** wie bisher zurück zu heute. **Verborgene Beträge:** die Zeilen nutzen dieselbe Anzeige wie „Zuletzt“, mit gewähltem Tag nicht fotografiert.
- **Kein Springen:** Die Seite wird beim Wechsel des Tages nicht kürzer; dafür ist unter einem kurzen Tag freie Fläche. Größte Schrift: Die Linie rückt beim Antippen weiter etwas, wenn der Satz darüber kürzer ist.

## Nicht geprüft
Echtes iPhone, Antippen und Ziehen von Hand, Bewegung, VoiceOver, Kauf. Alle 55 geänderten und neuen Bilder angesehen; die übrigen 87 sind Datei für Datei gleich wie in Runde 8 und wurden nicht noch einmal geöffnet.
