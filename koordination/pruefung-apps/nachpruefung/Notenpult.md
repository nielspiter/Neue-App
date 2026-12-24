# Notenpult (NotaVolta): unabhängige Funktionsprüfung
24.12. · `1508376ce` gegen `7f6faf4a` · Pfade ab `Apps/Notenpult/`, V = `Sources/Views/`. Quelltext, Tests, Protokoll und Fotos gelesen, nichts bedient.

**Urteil: NICHT BESTANDEN. Nichts Schweres, 3 mittlere Punkte.** Alle Aufgaben des Umbaus sind erledigt; offen sind ein neuer Mikrofon-Fehler, ein falscher Datenschutz-Satz und die Taktarten mit Achteln.

## Mittel
- **N1 Das Stimmgerät hört im Hintergrund weiter (neu).** Seit `UIBackgroundModes: audio` (`project.yml:43`) darf die App im Hintergrund weiterlaufen. Das Stimmgerät endet aber nur, wenn man die Seite wechselt (V`ToolsView.swift:147`); auf „App nach hinten“ reagiert nichts (`Sources/Tuner.swift` hat nur Anruf-Behandlung). Wer nach dem Stimmen zum Startbildschirm geht oder sperrt, behält ein offenes Mikrofon mit orangem Punkt und Akkuverbrauch. Aus Quelltext und iOS-Regeln abgeleitet, am iPhone bestätigen. `APPREVIEW.md:37-38` sagt Apple zudem, nur das Metronom nutze den Hintergrund; auch Aufnahmen laufen weiter. · **Lösung:** bei `didEnterBackgroundNotification` `tuner.stop()`; beim Zurückkommen startet es schon (`:149`). Test mit dieser Mitteilung. `APPREVIEW.md` um die laufende Aufnahme ergänzen.
- **N2 Kamera sagt: „Nur die Fotos der Noten gehen zur Auswertung an den KI-Dienst, der sie nicht speichert“ (`scan.privacy`, 8 Sprachen, alt).** Beides stimmt nicht: Mit gehen Instrument, Niveau, der eingetippte Satz (`Sources/Recipe.swift:93,107-115`), Sprache, Land und eine dauerhafte zufällige Kennung (Kern `AnalysisClient.swift:136-141`). Die Zustimmung davor sagt, der Dienst könne Anfragen kurz vorhalten. Ähnlich `profile.privacy` („gehen nur Notenfotos … mit Instrument und Niveau“) und `STORE.md:41,78,115,152,189,226,263,300` („nur“, „gespeichert wird dort nichts“). · **Lösung:** „Zur Auswertung gehen die Notenfotos an den KI-Dienst, dazu deine Angaben, Sprache, Land und eine zufällige Kennung. Wir speichern sie nicht; der Dienst kann sie kurz vorhalten.“ in App und Store; `docs/notenpult/privacy.html`: Land ergänzen, englisch auch die Kennung.
- **N3 In 6/8, 9/8, 12/8 und 3/8 passt das Zieltempo nicht zum Klick (alt).** Klicks je Takt = obere Zahl (`Sources/Models.swift:388-394`), Abstand immer 60/Tempo (`Sources/Metronome.swift:18`). Steht auf dem Blatt punktierte Viertel = 60, übernimmt die Auswertung 60 (`proxy/src/recipes/sheetmusic.ts:61`, ohne Notenwert), und die App klickt sechsmal je Takt mit 60: ein Drittel des Tempos. „Sauber im Zieltempo“ ist dann falsch. Von Hand hilft nur Umrechnen, und bei 240 ist Schluss (punktierte Viertel = 80). · **Lösung:** Notenwert des Tempos speichern (Rezept: `tempo_unit`; im Editor „Klick auf: Achtel / punktierte Viertel“) und danach Klicks je Takt bestimmen (6/8 → 2). Test: 6/8 mit punktierter Viertel 60 → zwei Klicks je 1,0 s.

## Klein
- **K1** Neues Stück ohne Foto: Das Starttempo wird nur beim Anlegen und bei neuer Taktzahl berechnet. Zieltempo auf 160 gestellt, bleibt der Start bei 58 statt 96 (V`PieceEditor.swift:81,107-117`). Lösung: bei neuem Stück Start mitziehen.
- **K2** Stimmgerät beim Üben fehlt; früher war es dort ein Tipp, jetzt muss man „Fertig“ drücken. Steht nicht in der Tabelle des Erbauers. Lösung: Zeile „Stimmgerät“ unter den Aufklappern.
- **K3** Laufende Aufnahme zeigt keine Zeit mehr (`recordingStarted` wird nirgends gelesen). Lösung: Sekunden neben dem Stopp-Knopf.
- **K4** Mikrofon abgelehnt: Der Hinweis steht unterhalb des sichtbaren Bereichs (V`PracticeView.swift:208`; auf dem kleinen iPhone sieht der Tipp aus wie wirkungslos). Lösung: in der Zeile über „Nochmal/Sauber“ zeigen.
- **K5** Hinzugefügte Notenseiten lassen sich nicht löschen oder tauschen; nach vier ist Schluss (V`SheetViews.swift:176`).
- **K6** Band zum Wechseln des Abschnitts ist beim Üben etwa 26 pt hoch statt 44 (V`LadderStaff.swift:144,178`).
- **K7** Uhr am Pult: Endet das Metronom im Hintergrund durch einen Anruf, zählt sie weiter bis zur Rückkehr (V`PracticeView.swift:63-66`). Lösung: beim Verstummen im Hintergrund anhalten.
- **K8** Abschnitt verbinden verwirft einen gerade geänderten Namen (V`PieceEditor.swift:202`; Teilen sichert ihn).
- **K9** `STORE.md`: „du kannst alles korrigieren“ gilt nicht für Tonart und Tempo-Wort; „Monat oder Jahr, 7 Tage testen“, vorgesehen nur fürs Jahr. Hilfe-Seite nennt „Angaben korrigieren“, das gibt es nicht mehr.

## Aufgaben
- **P1 behoben:** `Metronome.swift:39-49,172,192`; Üben V`PracticeView.swift:243,304`. Nebenwirkung N1. · **P2 behoben:** `Recorder.swift:97-113,142`; auch Anruf und Fehlgriff unter 1 s. · **P3 behoben:** V`PieceEditor.swift`, `Models.swift:321-371`; Teilen, Verbinden und Verschieben ohne Lücke nachgerechnet, letzter Takt bleibt.
- **P6 behoben:** `practice.honest` in 8 Sprachen, Foto 5. · **P7 behoben:** `Metronome.swift:134-137`, `PracticeReminder.swift:24-31`.
- **P4 offen** (Guthaben) und **P5 offen** (Mithören, Entscheidung des Inhabers): zählen nicht.

## Nachgerechnet, ohne Befund
- **Leiter:** plus 4 bis zum Ziel, Ziel immer letzte Stufe, zweimal „nochmal“ minus 4, nie unter Start; Tempo von Hand verschiebt den Start richtig.
- **Metronom:** ganzer Takt als Schleife, Abstand auf eine Abtastung genau; größter Fehler 0,005 % bei 240, also keine hörbare Drift. Schlag-Anzeige folgt der Uhr. Betonung auf 1, in 2/4, 3/4, 4/4, 5/4, 2/2 richtig.
- **Stimmgerät:** Cent, Kammerton 430 bis 450, H/B je Sprache, 30 bis 2.000 Hz; höhere Töne (Piccolo) nicht. Nach Anruf hört es von selbst weiter.
- Tagebuch, Serie, Mitternacht, Zeitzone des Auftritts, alte und beschädigte Dateien, Gratisgrenze (Bezahlseite vor der Eingabe), „Bewegung reduzieren“, 8 Sprachen vollständig.
- **Bezahlseite:** Preis, Test nur bei Anspruch, Erinnerung Tag 5 nur wenn erlaubt, Kündigung ehrlich.

## Tests und Lauf
47 → 87, keiner verschwunden, alte Datei unverändert; echte Regeln mit Ersatz für Mikrofon und Ton. Die Erinnerung ist nur als Wahrheitstabelle geprüft; N1, N3 und K1 prüft keiner. Lauf 51469984540 selbst gelesen: grün, 87 Tests, 0 Fehler; App-Ordner (`5d6ab291d`) und Kern (`c7631cc2e`) gleich dem Endstand. `testTrialReminderLeavesTimeToCancel` lief hier nicht (Kern „skipped“), aber für genau diesen Kern im Lauf 51381189771: bestanden, 106 Tests. Foto-Lauf 51469982613 wartet noch: „Noch/mal“ und „Saube/r“ bei größter Schrift sind im Quelltext behoben, ohne Bild.
**Nur am iPhone:** N1, Ton bei gesperrtem Bildschirm, Anruf, Aufnahmequalität, Stimmgerät mit echtem Instrument, Kauf, VoiceOver. **Inhaber:** P4, P5, Preise, Kontaktangaben, Test nur fürs Jahresabo.

## Design Runde 1
Noten: leicht/modern 8 · menschlich statt KI 8 · eigenständig 9 · Klarheit 7 · Handwerk 7
Kurz: Die Tempo-Treppe mit der blauen Note ist ein echtes eigenes Zeichen und erklärt die App ohne Worte. Schwächer ist das Herzstück, der Übe-Bildschirm: zu viele Knöpfe, zu kleine Noten. Bei größter Schrift brechen Knöpfe oder liegen verdeckt.

**Muss bleiben:** Treppe mit Note (1, 3-pult, 10); Pult mit einer Zahl und einem Knopf (3-pult); Balkenreihe der Abschnitte; Klammern am Notenfoto (4-ergebnis); Stimmgerät (6b) und Metronom (6) in Normalgröße; Satz „Du entscheidest, ob es sauber war“; Tagebuch (8); Dunkel-Fassung.

**Notenpult-D1 · Üben: zu viel gleichzeitig, Noten zu klein** (5-ueben, 40-dunkel-ueben, 50-klein-ueben, 20-ueben-fr)
Stört: Sieben runde Knöpfe plus Balken, Zahl, Punkte, Treppe und Hinweistext. Der blaue Hauptknopf ist „Sauber“, obwohl noch gar nicht gespielt wurde; „Start“ ist blass. Das Notenbild, worauf man beim Spielen schaut, ist nur rund 160 pt hoch mit dunklen Tischrändern; auf dem kleinen Gerät ist das zweite System abgeschnitten.
Lösung: Zwei Zustände. Vor dem Start: unten ein blauer Knopf „Start“ (#2563EB, 56 pt, volle Breite), kein „Nochmal/Sauber“. Nach dem ersten Start: unten „Nochmal“ und „Sauber“, „Stopp“ als 48-pt-Kreis neben der Zahl. Notenbild randlos über volle Breite, gerade gerichtet, Tischrand weggeschnitten, 220 pt hoch (kleines Gerät 180 pt), immer ganze Systeme. Zahl 76 auf 56 pt zwischen − und +. Treppe höchstens 72 pt hoch, Zahlen 64/120 bleiben. Mikrofon und Notenblatt als Symbole ohne Kreis (44-pt-Tippfläche) oben neben „Fertig“; Balkenreihe hier weg. Hinweis nur im zweiten Zustand.
Abnahme: 5-ueben zeigt genau einen blauen Knopf „Start“; beide Notensysteme ganz und ohne dunklen Rand, auch klein.

**Notenpult-D2 · Markenzeichen: das eigene Notenblatt als Fortschrittskarte** (7b-stueck, 4-ergebnis, 50-klein-ergebnis)
Stört: Der stärkste Einfall, Klammern am echten Notenblatt, verschwindet nach der Auswertung. Das Stück (7b) ist danach eine Zahlenliste, das Blatt steckt hinter „Seiten: 1“. In 4-ergebnis ist nur eine Klammer ganz zu sehen, die zweite Marke klebt am unteren Bildrand.
Lösung: In 7b oben das gerade gerichtete Blatt über volle Breite (260 pt, seitlich blättern), links je Abschnitt eine 4-pt-Klammer. Sie füllt sich von unten mit dem Tempo: grau #D5DBE6 offen, #1E293B erreicht, der Abschnitt für heute in #2563EB mit der kleinen Note aus der Treppe an der erreichten Höhe; sauber = volle Klammer mit Haken. Tipp auf die Klammer öffnet das Üben. Die Balkenreihe entfällt auf Blatt-Stücken, ohne Foto bleibt sie. Zeile „Ganzes Notenblatt“ entfällt. In 4-ergebnis denselben Baustein mit ganzen Systemen, Marken im linken Rand statt über den Noten.
Abnahme: 7b zeigt das Notenblatt mit unterschiedlich gefüllten Klammern; in 4-ergebnis sind mindestens zwei Klammern ganz sichtbar und keine Marke angeschnitten.

**Notenpult-D3 · Größte Schrift: Hauptknöpfe kaputt oder weg** (30-gross-ueben, 30-gross-metronom, 30-gross-pult)
Stört: „Saube/r“ und „Noch/mal“ brechen im Wort, die Note in der Treppe ist überdeckt, „Start“ in 30-gross-ueben gar nicht zu sehen. Im Metronom liegt „Start“ halb unter der Menüleiste. Auf dem Pult fehlt der Hauptknopf im Bild, der Titel endet bei „Sonatine…“.
Lösung: Bei Bedienungshilfen-Größen: Knöpfe untereinander, je 60 pt, eine Zeile, Schrift höchstens 28 pt. Hauptknopf auf Pult und Metronom fest über der Menüleiste. Zahl höchstens 88 pt, Treppe auf diesen Schirmen weglassen, Umschalter „Metronom/Stimmgerät“ in einer Zeile mit höchstens 22 pt. Titel zweizeilig statt gekürzt, Komponist weg.
Abnahme: Kein Wort getrennt; auf allen drei Bildern der blaue Knopf vollständig sichtbar.

**Notenpult-D4 · Einrichten: der Knopf sieht aus wie die Antwort** (1b-einrichten, 50-klein-einrichten)
Stört: „Wie viel Zeit hast du am Tag?“ steht direkt über „Zum Pult“, die Antworten liegen unsichtbar darunter. Elf ungleich lange Instrument-Knöpfe ergeben einen unruhigen Block.
Lösung: Zwei Schritte. Schritt 1 nur „Was spielst du?“ als schlichte Liste mit Trennlinien (44 pt je Zeile, Haken #2563EB rechts), Tipp führt weiter. Schritt 2 „Wie lange spielst du schon?“ und „Wie viel Zeit hast du am Tag?“, darunter „Zum Pult“.
Abnahme: Zu jeder sichtbaren Frage sind alle Antworten zu sehen; auf dem kleinen Gerät rollt höchstens die Instrumentenliste.

**Notenpult-D5 · Fahrplan ist eine Zahlenwand** (7c-stueck-fahrplan)
Stört: 16 fast gleiche graue Zeilen „Takte 9–15 bis 92“. Man erkennt weder diese Woche noch den Verlauf.
Lösung: Tabelle: Spaltenköpfe 9–15, 16–23, 24–31, 32–38 (13 pt, #5F6B7A), je Woche eine Zeile von 44 pt mit Startdatum links und vier Tempi (17 pt, gleich breite Ziffern). Erreichtes Zieltempo als Haken, laufende Woche in #2563EB. „Durchspielen“ und „Auftritt“ als letzte zwei Zeilen, Stern bleibt.
Abnahme: Der ganze Fahrplan passt auf einen Bildschirm, das Wort „Takte“ steht höchstens einmal.

**Notenpult-D6 · Bezahlseite: Monatspreis und Gratis-Hinweis verdeckt** (50-klein-bezahlseite, 10-bezahlseite, 30-gross-bezahlseite)
Stört: Klein ist der Monatspreis halb vom Fuß verdeckt, groß sieht man keinen Tarif, in 10 ist die Zeile „… bleiben immer gratis“ durchgeschnitten.
Lösung: Treppe auf 72 pt Höhe (klein 48 pt, größte Schrift weg), Abstand zum Titel 16 pt; dritter Vorteil kurz „Aufnahmen vergleichen“; Tarifkarten 60 pt; bei größter Schrift Tarife vor die Vorteile.
Abnahme: Beide Preise auf dem kleinen Gerät ganz sichtbar; in 10 keine angeschnittene Zeile; in 30-gross der Jahrespreis lesbar.
