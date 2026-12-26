# Monatsrest (Quedo) – Ergebnis Runde 10
- Zweig `claude/haushaltsbuch-leitbild`, Programmstand **1e9aac0fde8973395ec8b98a6f6428efcf50d35a** (Start 67a6ee37e). Darüber Fotosatz **75c9d12fd1ac7e681122227f3d00879dd0577148** (144 Bilder, 2 neu). Kern, `.github`, `scripts` auf dem App-Zweig nicht geändert.
- **Ein Mac-Lauf, 51987855829 (Intel-Mac): grün, 168 Tests, 0 Fehler** (vorher 152, 16 neue), Bau, Tests und voller Fotosatz zusammen. Bilder ohne Mac abgelegt: 52013025755. `check_strings.py`: OK.

T = Test, F = Foto. Pfade ab `Apps/Monatsrest/Sources/`, V = `Views/`. Neue Testdatei `Tests/TagUndTippenTests.swift` (10 Tests, ohne Ansicht).

| Punkt | Stand | Beleg |
|---|---|---|
| 1 M1 wahrer Satz je Tag | umgesetzt | `DayStory.swift`. Unter den Zeilen steht, was fest dazugehört: „Fixkosten, schon abgezogen“, „Feste Einnahme, schon eingerechnet“, bei beidem beide Zeilen, auch neben gewöhnlichen Buchungen. T `testEveryKindOfDayHasATrueSentence` (24 Fälle: vergangen, heute, kommend; Sätze in 8 Sprachen vorhanden und verschieden), `testSalaryFromTheStatementIsNamedOnItsDay` (Ablauf aus dem Bericht). F 56, 57, 58 |
| 1 dabei gefunden | umgesetzt | Eine feste Zahlung, die zum Termin eines anderen Monats gehört (Januar-Miete am 21. Dezember), zählt im Dezember nicht. Dort steht jetzt „Feste Zahlung, zählt in einem anderen Monat“ |
| 2 K1 | umgesetzt | „50,00 € ausgegeben, 20,00 € dazugekommen“. T `testSentenceMatchesTheStepOfTheLine`: Der Satz ergibt an jedem Tag die Stufe der Linie. Kein Foto |
| 2 K2 | umgesetzt | V`RampView.swift` `RampDrag`: Die erste Bewegung entscheidet, senkrecht ändert nichts. T `testScrollingOverTheLineLeavesTheDay` |
| 2 Neue Buchung bei gewähltem Tag | umgesetzt | Regel `DayStory.stays`, T `testNewEntryKeepsThePickedDayOnlyIfItIsShownThere`. Dabei behoben: Mit Datum im Vormonat blieb der 1. gewählt, obwohl dort nichts zu sehen war |
| 3 Heute und gewählter Tag | umgesetzt | Heute 11 pt Ring mit grauem „Heute“, gewählter Tag voll. „Heute“ rückt höchstens so weit, dass es unter seinem Ring bleibt. T `testPickedDayAndTodayLookDifferent`, `testTodayIsNamedBesideThePickedDay`. F 11, 52, 56 bis 58, probe-82 bis -84 |
| 4 Tausenderpunkt | umgesetzt für Tippen und Einkommen | `AmountTyping.swift`, V`MRAmountEntry.swift` (UITextField). Gemerkt wird weiter der Betrag ohne Punkte. Sechs Regel-Tests: Eingeben, Löschen in der Mitte, Einfügen, Komma, größter Betrag, gespeicherter Wert, in bis zu 12 Regionen (de, AT, CH, en, fr, pl dabei). T `testIncomeFieldGroupsAndKeepsTheCaret` am echten Textfeld. F 02, probe-27, probe-42 |
| 5 Rest nach dem Buchen | umgesetzt | T `testBookedTileShowsTheNewRest`, `testTooMuchFitsTheTile`. F 54 „✓ noch 152,85 €“, 59 „✓ 63,75 € zu viel“ |
| 6 „bitte prüfen“, „Beispiel“ | umgesetzt | F 36, 37, probe-09, -22, -37, -46 |
| 7 Wortabstand | umgesetzt | Leerzeichen 0,1 em weiter, Zwischentitel ohne enge Laufweite. Seitentitel brauchen dadurch nie eine Zeile mehr. T `testTitlesKeepTheirWordsApart`. F 02, 43, 51 |
| 7 Zu frühe Umbrüche | teilweise | F 34 hat zwei Zeilen statt drei (Satz gekürzt), F 37 läuft voll aus. In F 36 bricht „Bitte vor dem / Buchen prüfen.“ weiter früh um, obwohl kein festes Leerzeichen mehr drin ist; das macht iOS selbst |

## Zum Nachlesen
- **Neues Verhalten:** Mit Topf bleibt die Tippseite nach dem Buchen 0,9 statt 0,35 Sekunden stehen, sonst wäre der neue Rest nicht zu lesen. Ohne Topf unverändert.
- **Schreibweise je Region** wie bei den Beträgen daneben: Auf Polnisch steht „2340“ ohne, „10 340,50“ mit Abstand.
- **Einkommensfeld:** höchstens 9 Stellen und 2 Nachkommastellen; Text, der kein Betrag ist, wird nicht mehr angenommen.
- **Heute und Vorgebuchtes:** Der Punkt „Ende von heute“ nennt weiter nur Fixkosten und feste Einnahme, keine Buchungen.
- **Tests geändert:** In `testDayListAddsUpToTheNamedAmount` prüft statt der entfallenen Hilfsfunktion `hasFixed` jetzt der angezeigte Satz dieselben zwei Tage. Sonst keine Erwartung geändert.

## Bewusst weggelassen
- **Kleine Betragsfelder in Formularen** (Topf, Fixkosten, Buchung ändern, „Dein Monat“) zeigen beim Tippen weiter „2340“; nach dem Tippen steht der Betrag mit Punkt da. Nicht beauftragt und fünf weitere Stellen mit Risiko.
- Bei größter Schrift zeigt das gebuchte Feld nur den Haken, weil dort auch vorher kein Rest steht. „bitte prüfen“ bleibt nach dem Ändern der Kategorie stehen, wie bisher.

## Nicht geprüft
Echtes iPhone, Ziehen und Rollen von Hand, Tippen mit der echten Tastatur (nur über den Test am Feld), Bewegung, VoiceOver, Kauf. Neue Texte ohne Muttersprachler. Alle 109 geänderten und neuen Bilder angesehen (auf Übersichtsbögen); die übrigen 35 sind Datei für Datei gleich geblieben.
