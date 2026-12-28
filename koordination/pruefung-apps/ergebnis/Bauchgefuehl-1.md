# Bauchgefuehl (Trinota), Bau 1, 28.12.2026

Auftrag: T1 bis T4 und K1 bis K9 aus `nachpruefung/Bauchgefuehl.md`, Abschnitt „28.12., Funktion nach Umbau“.

## Stand und Prüflauf

- App-Zweig `claude/schwangerschaft-leitbild`: `6edfd2e13418bc38f19b49e4c9487586e384389c` (vorher `485d23d0a`).
- Prüfzweig `claude/pruef-bauchgefuehl1`: `58c3eb61756f6a0528d5215378d35d5d95645a69` (nur Ablauf-Dateien und App-Liste anders).
- Tests: Lauf **52207372805**. Voller Fotosatz: Lauf **52207372246**. Beide gestartet, **kein Ergebnis abgewartet**, kein Foto angesehen.
- Unter Linux übersetzt und gerechnet: 90 Tests (alte und neue, ohne die mit Oberfläche oder Datenbank), 0 Fehler. **Die geänderten Ansichten hat noch kein Übersetzer gesehen**, das zeigt erst der Prüflauf.
- `check_strings.py` in Ordnung, Proxy: Typprüfung und 96 Tests ohne Fehler.
- Neue Tests: `Tests/NachpruefungTests.swift`. „Gegenprobe“: Änderung im Quelltext zurückgenommen, der Test scheiterte.

## Punkte

| Punkt | Änderung | Test | Gegenprobe |
|---|---|---|---|
| T1/K2 | „Passt“ nur, wenn jedes Wort des Namens in der Tabelle oder ihrem Wortschatz steht (`KnownFoods.swift`, 8 Sprachen) und keine Regel dagegen spricht. Sonst „Nicht sicher, frag nach“, auch nach jeder Antwort. Käse mit klebriger Rinde und Sauermilchkäse Rot. Neu mit eigener Frage: Fisch, Fleisch, Ei, Sushi. „Roh“ in 8 Sprachen macht Fleisch, Fisch, Ei und Milch Rot. Stichwörter für Leber, Rohwurst, rohen Schinken, Rohmilch, Sprossen, Alkohol-Pralinen ergänzt | `testStickyRind…`, `testRiskyFood…`, `testUnknownFood…`, `testUnknownWordInTheDishName…`, `testEverydayFoodStillFits`, `testEveryWordBelongs…` | scheitert (Liste, Käse); „roh“: scheitert |
| T2 | Beispiel nur noch bei Bildschirmfotos. Ohne Adresse: „Zurzeit nicht möglich, es wurde nichts verschickt.“ | `testNoExampleAsOwnResultWithoutAService` | nicht gerechnet, läuft erst im Prüflauf. Dass der Kern dann nichts zählt, ist gelesen, nicht getestet |
| T3 | Ab Werk „Erinnerung“ und „Erinnerung für heute“, bei Terminen „Morgen um 09:30“. Schalter „Mitteilungen mit genauem Text“ unter Ich, Einstellungen, ab Werk aus. Schon geplante Mitteilungen werden beim Start umgeschrieben | `testLockScreenIsNeutralByDefault` | scheitert |
| T4 | Feste Prüfung in Suche und Foto (`Remedies.swift`): kein Urteil, keine verbrauchte Gratis-Prüfung, Verweis auf Arztpraxis und Apotheke, in DE, GB, NL, FR, US dazu eine Beratungsstelle | `testRemediesAreNeverRated`, `testFoodIsNotMistaken…`, `testSearchNeverSuggests…` | scheitert |
| K1 | C617.1 eingetragen | `testPrivacyManifest…` | nicht gerechnet |
| K3 | Packung oder Etikett ohne ganz gelesene Liste nie „Passt“; auch der Text des Etiketts wird geprüft | `testPackageWithout…`, `testTheLabelItself…` | scheitert |
| K4 | Tage von Mittag zu Mittag gezählt | `testDaysAreRight…` | scheitert |
| K5 | Sätze zu Termin und Bauchfotos nennen die iPhone-Sicherung | `testStorageTexts…` | nicht gerechnet |
| K6 | „zuletzt benutzte Werkzeuge“ von der Datenschutzseite gestrichen, Stand 28.12. | keiner, nur Text | – |
| K7 | Bei laufendem Abo ein ruhiger Satz mit „Kündigen“ auf der ersten Seite nach dem Ende | nur die Bedingung, nicht die Ansicht | nicht gerechnet |
| K8 | Notruf: Türkei 112, Serbien und Nordmazedonien 194, Bosnien 124, Japan 119 | `testMoreEmergencyNumbers` | scheitert (Japan) |
| K9 | **Nicht eingebunden.** Der Kauf-Test ist bei Wortlaut noch nicht geklärt (Lauf 52192700879 wartet) | – | – |
| Zufall | 4.000 Fälle: nie „Passt“ bei unbekannt, unsicher, Medikament oder ohne gelesene Zutaten | `testRandomNeverGreen…` | scheitert ohne Listen-Prüfung und ohne K3 |

Bestehende Tests: einer angepasst (`testEverythingStoredIsErased` kennt den neuen Schalter, der mitgelöscht wird). Keiner entfernt oder gelockert.

## Entscheidungen

- **Wehen-Balken und „zuletzt benutzte Werkzeuge“ kommen nicht zurück.** Der Wehen-Timer steht ab Woche 36 schon an erster Stelle, „Heute“ hat für weitere Zeilen keinen Platz. Darum K6 gestrichen statt wieder eingebaut.
- **KI-Anleitung dieser App geändert** (`proxy/src/recipes/pregnancy.ts`, zwei Regeln zu T1 und T4, zwei Tests), weil die Nachprüfung es so vorschlägt. Sonst nichts am Proxy, nichts am Kern. Die Prüfung auf dem Gerät hängt nicht davon ab. **Der Proxy ist nicht veröffentlicht.**
- Tilsiter ist Rot, weil das BfR ihn nennt. Allgemeine Wörter wie „Käse“, „Dressing“ oder „grüner Salat“ sind „Nicht sicher“.
- Beratungsstellen nur mit Internetadresse, ohne Telefonnummer.

## Quellen: keine Seite selbst gelesen

BZfE, BfR, NHS, ACOG, Embryotox und gesund.bund.de sind von hier gesperrt, die übrigen neuen Quellen kenne ich nur aus Auszügen der Suche. Alle neuen Aussagen beruhen **nur auf Auszügen** (28.12.2026); Adressen in `QUELLEN.md`. Vor dem Einreichen am echten Rechner öffnen.

## Von einer Fachperson zu bestätigen

1. Der ganze Wortschatz „passt“ in `KnownFoods.swift` (8 Sprachen, auch Zusatzstoffe und Gewürze): von mir zugeordnet, nicht einzeln belegt.
2. Brie und Camembert: Quellen widersprechen sich (NHS nur heiß, BfR-Kommission pasteurisiert möglich, DGE 2013 meiden). Die App behält ihre bisherige Frage.
3. Käse, die ich nach der Rinde zugeordnet habe (Taleggio, Époisses, Reblochon, Maroilles und weitere), und Tilsiter.
4. „Passt“ nach der Antwort „ganz durchgegart“ bei Fisch, Fleisch, Ei, Rohwurst und Sprossen.
5. „Sauce tartare“ und „Veganer Camembert“ gelten wegen eines alten Tests weiter als „Passt“; ich halte beides für nicht belegt.
6. Liste der Medikamente, Kräuter und Kosmetik auf Lücken. Was fehlt, wird „Nicht sicher“, nicht „Passt“.
7. Übersetzungen der neuen Texte, vor allem Medikamente und Käse.

## Offen

- Ergebnis beider Läufe, danach Fotos ansehen (Liste, Ergebnis, Einstellungen, Ende nach Verlust).
- **Mehr Gelb als vorher:** Seltene Zutaten oder Marken im Gerichtsnamen werden „Nicht sicher“. Wie oft das bei echten Fotos vorkommt, ist nicht gemessen.
- Die KI kürzt den Etikett-Text auf 400 Zeichen mit „…“. Lange Zutatenlisten sind damit nie „Passt“. Vorschlag: Grenze anheben; nicht geändert, weil es Kosten berührt.
- Keine echte KI-Antwort zu Medikament, Kosmetik oder Harzer geprüft.
- K9. Name, Anschrift und E-Mail auf Datenschutz- und Hilfeseite (Inhaber).
