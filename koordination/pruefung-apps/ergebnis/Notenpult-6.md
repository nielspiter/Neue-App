# Notenpult (NotaVolta) – Ergebnis Runde 6
Zweig `claude/instrument-leitbild`, Programmstand **b66f1ce714e8397acda90879584ee9ec286fe528** (Start 6036622c6), Fotosatz als eigener Commit darüber. Kern und `scripts/` nicht geändert.
**Läufe (3):** 1) CI 51921479242 rot (2 von 172 Tests: ein Fehlalarm der neuen Wiederholungs-Erkennung, eine falsche Annahme im neuen Test). 2) CI 51950331863 grün, 172 Tests, 0 Fehler; Fotos 51950866578. 3) Nur Foto p39 nachgeholt, gleicher Stand (51982155962). „Kern-Tests“ übersprungen (Kern unverändert).
**AUFLAGE:** Der Proxy muss vor oder mit der App veröffentlicht sein (neues Feld `bar_flow`, Rezept Version 3, Proxy-Tests grün, **nicht veröffentlicht**). Ohne das Feld läuft bei echten Stücken nichts mit, nur beim Beispiel. Alte App-Stände lesen das Feld nicht.

| Punkt | Stand | Beleg |
|---|---|---|
| M1 selbst blättern | umgesetzt | Tipp und Wisch gelten immer, hochkant und quer, danach bis „Stopp“ von Hand (25f). Rechenteil getestet, die Geste selbst nicht |
| M1 nur sicher mitlaufen | umgesetzt | `SheetStaves.barsToFollow`: nur wenn die KI das Stück ausdrücklich als durchgehend liest, alles gut lesbar war, die Taktzahl stimmt und kein Wiederholungszeichen gefunden ist. Sonst und bei alten Stücken: „1/2 · Du blätterst mit einem Tipp“ (17b, 27b) |
| M1 Tests | umgesetzt | Wiederholung am Zeilenende, mitten, am Anfang, Klavier, Schatten; Auftakt mitgezählt und nicht; altes Stück. Zusätzlich unter Linux: 134 Blätter mit Zeichen alle erkannt, 88 ohne Zeichen kein Fehlalarm (gezeichnet bzw. Beispielfoto) |
| M2 Takt immer ganz | umgesetzt | `NotePages`; Test über 408 Aufteilungen, 1 bis 200 Takte, 1 bis 3 Systeme, 5 Größen, mit Vorzähler (Linux: 2400). Passt ein Takt sonst nicht, werden die Noten kleiner |
| K1, K2, K3 | umgesetzt | je ein Test in `MitlaufenTests.swift`; p23c zeigt „0:14“, über 12 Seiten steht „Seite 3 von 40“ |
| Nach dem Spielen | umgesetzt | Frage, zwei Antworten, „Ohne Urteil weiter“ (18, 28, p22b, p40). Läuft noch eine Aufnahme, steht dort stattdessen ihr Ende-Knopf (18b) |
| Taktmarke quer | umgesetzt | 27, 25d, p05, p39, p37c; Test: berührt keine Note |
| Instrumentenwahl | umgesetzt | mit Haken steht „Weiter“ (02, p20, p32) |
| Schattenkeile | umgesetzt | 31c, p03b; Test: nicht mehr Grau als ohne Schatten |
| Nicht erkannte Noten | umgesetzt | ganzes Originalfoto, rollt ab dem Abschnitt, vergrößerbar, Satz und „Takte markieren“ (31d, 31e, 31f, p22c, p36b) |
| Taktzahl, Abstände | umgesetzt | 12 pt Rand, 16 pt über den Knöpfen (15, 22, 31, p35) |
| Fotolauf 09, 12–14, p27, p44 | umgesetzt | alle zeigen die gewünschte Seite, 162 von 162 Bildern |

**Ursache Fotolauf:** 12, 13, 14, p27, p44: Das Blatt wurde für Fotos auf dem Weg der Anzeige gerechnet, das Bild fror im Übergang ein. 09: Das Vollbild ging nicht auf, vermutlich weil es zu früh kam; jetzt wird nachgesehen und neu geöffnet. Beides hängt an Startargumenten, echte Nutzer rechnen im Hintergrund.
**Nebenbei gefunden und behoben:** Eine leere Notenfläche beim Durchspielen (25f, Lauf 1); Tempo ändern bei offener Frage hätte das falsche Tempo ins Urteil geschrieben.

**Bitte prüfen, bewusst so entschieden**
- Bestehender Test gelockert: Auf dem schmalen iPhone (375) gilt mindestens 8,6 statt 9 pt Linienabstand, sonst passen Randabstand und zwei Takte je Reihe nicht zusammen (Prüfer 2 erlaubt bis 5 % kleiner).
- Volta, D. C., mitgezählten Auftakt und Taktwechsel erkennt nur die KI, nicht die App. Getestet ist, dass die App ihrer Angabe folgt, nicht, ob die KI richtig liest.
- Wechselt man die Taktart von Hand, läuft das Stück nicht mehr mit.
- Prüf-Fassung (Debug) rechnet jetzt mit Optimierung (`project.yml`), damit Fotos und Tests zügig laufen.
- Fotos 31d/31e nutzen ein neues Beispiel (schief, aber scharf) statt des absichtlich verwackelten.

**Offen**
- p39 kam in Lauf 2 hochkant (Drehung auf langsamem Mac verschluckt, dann einzeln nachgeholt); kann im nächsten Lauf wieder passieren.
- 22b: Die Note streift im Sprung weiter die Tempozahl. Kleines iPhone vor dem Spielen: 3 von 4 Reihen (p35).
- Wer von Hand blättert und dann dreht, beginnt in der anderen Lage wieder vorn.
- Weggelassen (je ein Prüfer): Treppe in größter Schrift und im Fahrplan; neues Markenzeichen laut Auftrag nicht gebaut.

**Nicht geprüft:** echtes iPhone, Ton und Gleichlauf, Wisch- und Tippgesten, echte Notenfotos mit Wiederholungen, die neue KI-Angabe an echten Blättern, VoiceOver, Muttersprachler (sechs neue oder geänderte Texte).
