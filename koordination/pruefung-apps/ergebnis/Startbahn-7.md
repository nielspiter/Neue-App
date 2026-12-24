# Startbahn (Avinota): Ergebnis Runde 7

- Zweig `claude/flugtracker-leitbild` · Code-Stand `3a36a665e3d3cb8ef66cb968ce20d1287b943b4e`, danach nur Fotos: `c0f2442334bc63a72852f25cde88092141525d23`
- Bau und Tests: Lauf 51496270622, grün, 72 Tests, 0 Fehler, Prüfstand `3a5e639dd` (gleicher App-Ordner und `Packages`; anders nur `scripts/aktive_apps.txt` und die Mac-Sorte in zwei Abläufen).
- Fotos: Lauf 51496771670, derselbe Prüfstand, voller Satz mit 41 Bildern, alle angesehen, kein „leeres Bildschirmfoto“ im Protokoll. Liegt unter `docs/screenshots/Startbahn-*.jpg` auf dem App-Zweig, die 13 alten Bilder sind entfernt.
- Davor: Lauf 51475463685 rot (Tippfehler in einem neuen Test), Lauf 51487015938 grün (72 Tests), Fotos 51475730909 (daran Mängel gefunden, siehe unten).

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| O5 Geld-Satz ohne Verordnung | umgesetzt | Eine Regel `Eu261.delayRule`; Satz, Bahn und VoiceOver-Text lesen nur sie (`Flight.delayOnRunway`). Außerhalb: „Die EU-Verordnung gilt für diesen Flug nicht.“, keine Bahn. Unwetter: eigener Satz, keine Bahn. `testMoneyIsOnlyPromisedWhereTheRegulationApplies` (JFK–LAX 20 und 240 min, VIE–FRA 240 min Unwetter); Foto 4d | Unwetter-Fall auf keinem Foto |
| O6 ohne Ankunft „kein Anspruch“ | umgesetzt | Neues Urteil `needsArrival`: „Wann kamen Sie an?“, Knopf „Ankunft eintragen“ öffnet das Blatt bei der Ankunft; `testMissingArrivalIsAskedFor`; Foto 4e | – |
| O7 Neuer Abflug | umgesetzt | Erstes Feld im Blatt „Ändern“; geplante Zeiten bleiben, erwartete Ankunft rückt mit; zählt auf dem Start, in Erinnerungen, Rechten, Logbuch und Umstieg. Solange die Ankunft nur geschätzt ist, steht „Ankunft eintragen“ statt des Schreibens. `testNewDepartureCountsEverywhere`; Fotos 2d, 2-verspaetet | Losfahren und Boarding rücken nicht von selbst mit, der Text sagt das |
| O8 Begründung der Hälfte | umgesetzt | „halbiert von 600 € (unter 4 Stunden)“; `testHalfAmountNamesItsReason` | auf keinem Foto |
| O9 Frist | umgesetzt | „je nach Land auch deutlich kürzer“, keine Zahl für andere Länder; Jahr am Abflugort; `testDeadlineYearIsTheOneAtTheDepartureAirport` | Fristen je Land rechtlich ungeprüft, in `SOLL.md` als offen |
| O10 Reform der Verordnung | vermerkt | `SOLL.md`, Nachtrag 24.12., als offen und ungeprüft; App unverändert | vor 23.10.2027 prüfen |
| O11 Texte außerhalb | umgesetzt | `STORE.md` in 8 Sprachen: Test nur beim Jahresabo, keine „Bordkarte“ auf dem Start; `docs/avinota/support.html`, `privacy.html` ohne „Suche“ | Webseiten: Kontaktangaben fehlen weiter (Inhaber). Übersetzungen nicht von Muttersprachlern gelesen |
| D1 große Startbahn | umgesetzt | `RunwayLook.wide`: zwei Randlinien über die volle Breite, gestrichelte Mitte, 5 grüne Streifen, Flugzeug 40 pt, 64 pt hoch (klein: 48 pt, Flugzeug 32 pt), keine Füllfläche. Regel `TravelDay.onRunway`: ab 3 h vor dem ersten Schritt bis zum Abheben. „Bewegung reduzieren“: gleich das Endbild. `testWideRunwayStartsThreeHoursBeforeTheFirstStep`, `testWideRunwayKeepsStopsAndThresholdFree`; Fotos 3-stunden, 45-, 30-minuten, 10-fluege-dunkel, 12-fluege-klein | Farben sind die vorhandenen der App, sie weichen um wenige Stufen von den genannten Werten ab |
| D2 Schwelle abgeschnitten | umgesetzt | Fotos 1, 11-pl-begruessung, 12-begruessung-klein, 9-begruessung | – |
| D3 in der Luft | umgesetzt | Kürzel mit Zeiten an der Strecke, eine Zeile „OS 111 · 1 h 25 min“ und „Sitz 14A“, Umstieg an beiden Enden beschriftet; `testRouteEndsCarryTheirLocalTimes`; Foto 2-in-der-luft | – |
| D4 Grund oben | umgesetzt | „Ankunft 12 min später · unter 3 h“ als erste Zeile, grauer Satz weg; `testReasonForNoClaimComesFirst`; Foto 4c | – |
| D5 Beschriftung | umgesetzt | Mindestens 12 pt, sonst rückt die linke nach links; „Departs“; `testCaptionsKeepTheirDistance`; Fotos en, fr, pl, klein | es, it, pt, nl nur gerechnet |
| D6 größte Schrift im Flug | umgesetzt | Je eine Zeile für VIE, FRA, Gate, Sitz, Terminal, alles ohne Rollen; keine getrennte Einheit; Foto 9-detail | Teilen steht als letzte Zeile, dafür muss man rollen |

Beim Fotovergleich zusätzlich behoben: angeschnittene Striche der Mittellinie; Felder im Blatt „Ändern“ ohne Bezeichnung („14A“, „3“); „+1 h 00 min“ heißt jetzt „geplant 06:50“; „12 min“ stand nicht bündig; auf Polnisch „7 / dni“ getrennt; Foto 3c zeigte das Blatt nicht.

## Tests
61 → 72, neu 11. Gegen Runde 4 (`fd18ea4a6`, 48 Namen) fehlt kein Name mehr: `testRunwayProgress` gibt es wieder, für die neue Bahn geschrieben. `testUnknownArrivalIsNotCalledOnTime` prüft dieselben Werte an der neuen Regel statt an `RightsView.isDelay`, das es nicht mehr gibt.

## Nicht geprüft
Echtes iPhone, Bordkarte scannen, Kauf, Mitteilungen, VoiceOver gehört, Übergang vom Strich zur Bahn und Abheben als Bewegung (nur Endbilder), Blatt „Ändern“ bei größter Schrift. Kern-Tests liefen hier nicht („skipped“), der Kern ist unverändert. Läufe auf `macos-26-intel`.
