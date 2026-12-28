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


# Notenpult (NotaVolta): unabhängige Funktionsprüfung 10
24.12. · Programmstand `90fb02731` (danach nur Fotos) gegen `1508376ce` · Pfade ab `Apps/Notenpult/`, V = `Sources/Views/`. Quelltext, Tests, Protokoll und Fotos gelesen, Blatterkennung in Python nachgebaut; nichts bedient.

**Urteil: BESTANDEN. Nichts Schweres, nichts Mittleres offen, 8 kleine Punkte.** Auflagen: K1 vor dem Hochladen zu Apple; der Proxy muss vor oder mit der App veröffentlicht sein, sonst klickt ein fotografiertes 6/8-Stück weiter sechsmal je Takt, bis man „Klick auf“ von Hand ändert.

## Klein
- **K1** `Resources/PrivacyInfo.xcprivacy` nennt nur UserDefaults (CA92.1). Der Kern liest Datei-Zeitstempel (`Packages/PhotoCore/…/AI/ResultCache.swift:40-41,62-65`): `NSPrivacyAccessedAPICategoryFileTimestamp` mit Grund `C617.1` ergänzen.
- **K2 Das Original des Fotos bleibt nicht.** Gespeichert wird nur das gerichtete Blatt (V`SheetResultView.swift:189`, `Sources/PagePhotos.swift:37`), ohne Weg zurück. Normal fehlen 0,7 % je Seite, also nur Rand. Nachgebaut: Ein gerader, tiefer Schatten auf den rechten 8 bis 10 % gilt als Tisch und wird abgeschnitten, das kann Noten am Zeilenende kosten; leichter oder breiterer Schatten lässt das Foto unberührt. Selten, aber still, und erneutes Hinzufügen schneidet wieder. Lösung: Original mitspeichern und „Original zeigen“ anbieten; oder nicht schneiden, wenn im wegfallenden Streifen Papier mit Druck liegt.
- **K3** „Alle Daten löschen“ sagt, die Einstellungen würden gelöscht, die gewählte Sprache bleibt aber (V`ProfileScreen.swift:245-246`, `AppSprache.key` fehlt). Auch die Kennung im Schlüsselbund und die geplante Test-Erinnerung (`core.trial`, V`Bezahlseite.swift:255`) bleiben; `delete.message` nennt beides nicht. Lösung: Sprache mit zurücksetzen (`AppSprache.applyToSystem("")`), Satz ergänzen.
- **K4** „Nochmal/Sauber“ erscheinen erst nach „Start“ des Metronoms (V`PracticeView.swift:267-276`). Wer ohne Klick übt oder nur aufnimmt, muss es einmal starten und wieder anhalten; früher ging das Urteil sofort. Lösung: nach einer Aufnahme auch zeigen, dazu „Ohne Metronom“ als Textknopf.
- **K5** „Klick auf“ ändert nur den Notenwert, nicht die Zahl (V`PieceEditor.swift:83`): punktierte Viertel 60 → Achtel 60 ist ein Drittel des Tempos. Dieselbe Taktart bei einem alten 6/8-Stück noch einmal zu wählen stellt still auf punktierte Viertel um (`Models.swift:248-251`), dreimal so schnell. Lösung: Zahl umrechnen (60 → 180, Grenzen 30 bis 240) oder darunter sagen; gleiche Taktart ohne Wirkung.
- **K6** Seite entfernen: „Das Foto wird von diesem iPhone gelöscht“ stimmt nicht für Bilder aus der Mediathek, dort bleiben sie. Lösung: „Die Seite wird aus NotaVolta gelöscht.“
- **K7** Beim Hinzufügen rechnet das Geraderichten auf dem Hauptfaden (`PagePhotos.swift:33-37`); bei mehreren großen Fotos kann die Anzeige kurz stehen. Lösung: wie im Ergebnis in den Hintergrund.
- **K8** „Seite entfernen“ und Tauschen sind auf keinem Foto bestätigt (5c fehlt). Größte Schrift: Der Satz der Begrüßung liegt halb unter dem Knopf (rollbar). In `privacy.html` fehlt vor „dazu die Sprache“ ein Komma.

## Offene Punkte aus Prüfung 9
- **N1 behoben:** Mikrofon aus bei „App nach hinten“ (`Tuner.swift:161-166`), kein Neustart dort, auch nicht nach Anruf oder später Erlaubnis (`:220`); zurück hört die offene Seite wieder (V`ToolsView.swift:220`). Metronom und bewusste Aufnahme laufen weiter; die Aufnahme zeigt Punkt und Zeit im Kopf (V`PracticeView.swift:131-141`). `APPREVIEW.md` stimmt.
- **N2 behoben:** Kamera, Profil, `STORE.md`, Webseite nennen Angaben, Sprache, Land, Kennung und kurzes Vorhalten. · **N3 behoben in der App** (`Models.swift:234-251,445-504`), für Fotos erst mit dem neuen Proxy.
- **K1 behoben** (`:296-303`) · **K2 behoben** (Stimmgabel oben) · **K3 behoben** · **K4 behoben** (V`PracticeView.swift:266`) · **K5 behoben im Quelltext**, Klammern und Dateien wandern mit, Test dazu, Foto fehlt · **K6 behoben** (Menü, 44 pt) · **K7 behoben** (`PracticeClock.swift:22-25`) · **K8 behoben** (V`PieceEditor.swift:216-221`) · **K9 behoben**.

## Nachgerechnet, ohne Befund
- **Klicks je Takt:** 6/8 = 2 (Achtel 6), 9/8 = 3, 12/8 = 4, 2/2 = 2 (Viertel 4), 3/8 = 3 oder 1, 5/8 = 5 (nur Achtel), 4/4 = 4, 5/4 = 5, 7/8 = 7. Passt die Note nicht in den Takt, wird sie nicht angeboten.
- **Alte Stücke:** Feld fehlt → gleiche Klicks wie bisher, alte Fotonamen bleiben gültig, neue überschreiben nichts.
- **Proxy:** alte App übergeht `tempo_unit`, alle bisherigen Felder und Typen bleiben; neue App mit altem Proxy fällt auf das frühere Verhalten zurück. 96 Proxy-Tests nicht selbst gestartet.
- **Klammern:** Umrechnung hin und zurück stimmt; heller Tisch, zu schief oder Blatt am Bildrand → Foto bleibt. Ausgewertet wird immer das ungerichtete Foto.
- **`RootView.prepare`:** Die 1,2 s laufen nur mit Startargument `shotOpen` (V`RootView.swift:196-198`); die App schreibt diesen Schlüssel nie. Trifft keine Nutzer.
- 8 Sprachen: Schlüssel und Platzhalter gleich. Bewegung reduzieren, Tippflächen, kleines iPhone ohne Befund.
- **Bezahlseite:** Preis und erste Abbuchung am Knopf, Test nur bei Anspruch, Erinnerung Tag 5 von 7, Kündigung ehrlich. „Ohne Abo übst du 1 eigenes Stück“ passt zu Bezahlseite und `STORE.md`.

## Tests und Lauf
87 → 108, keiner verschwunden, von den alten keiner geändert. `testEdgesMoveIntoTheWhiteSpace` ist neu in dieser Runde, die angepasste Erwartung (knapp an die Noten, ohne sie zu berühren) prüft weiter die Regel. Schwach: Der Mikrofon-Test benutzt die Beispiel-Anzeige, nicht das echte Mikrofon. Lauf 51569902063 selbst gelesen: grün, 108 Tests, 0 Fehler; App-Ordner `ea1d03fdd` und Kern `844cfbdbd` gleich dem Stand. Kern-Tests übersprungen; mit genau diesem Kern liefen sie in Lauf 51381189771 im Schritt „App bauen (Paketlotse)“: 106 Tests, 0 Fehler (der eigene Schritt „Kern-Tests“ war auch dort übersprungen).

**Nur am iPhone:** oranger Punkt weg nach dem Verlassen, Ton bei Sperre, Anruf, Aufnahme, echte Notenfotos, Kauf, VoiceOver. **Inhaber:** Ja zum Proxy, Guthaben für echte Noten, Mithören, Preise, Test nur fürs Jahresabo, Kontaktangaben.

## Design Runde 2
Noten: leicht/modern 9 · menschlich statt KI 9 · eigenständig 9 · Klarheit 8 · Handwerk 8

**Muss bleiben:** Tempotreppe mit der blauen Note (1-begruessung, 3-pult, 10-bezahlseite); Klammern links an den echten Noten (4-ergebnis, 7b-stueck); ein Blau auf Weiß; „Nochmal/Sauber“ als eigenes Urteil (5e); Fahrplan als schlichte Tabelle (7c); ehrliche Bezahlseite.
**Kein Handlungsbedarf:** Begrüßung, Einrichten, Stücke, Tagebuch, Fahrplan, Ändern, Bezahlseite. 5c fehlt und ist nicht gewertet.

## Aufgaben nach Wirkung
**Notenpult-D1 · Markenzeichen: Die Note springt im Takt** (6-metronom, 40-dunkel-metronom, 50-klein-metronom; ebenso 5-ueben)
- Stört: Das Metronom ist Zahl, vier graue Punkte, Regler: austauschbar. Die eigene Figur der App fehlt genau dort, wo Rhythmus sichtbar sein müsste. Die Punkte (etwa 12 pt, blassgrau) sind vom Instrument aus nicht zu sehen, unten bleibt leere Fläche.
- Lösung: Punkte ersetzen durch so viele Stufen wie Schläge pro Takt: Striche 44 × 4 pt, Abstand 12 pt, jede 6 pt höher, #D3DAE5 (dunkel #3A4352), erste Stufe #1E293B (dunkel #F2F5FA). Die blaue Note (#2563EB, dunkel #7AA2FF, 56 pt hoch) steht auf Schlag 1 und springt bei jedem Schlag im Ton eine Stufe weiter, danach zurück. Mehr als 6 Schläge: Striche schmaler, eine Reihe. „Bewegung reduzieren“: Note wechselt ohne Sprung. In 5-ueben ersetzt eine 28 pt hohe Fassung nur die vier Punkte; die Tempotreppe bleibt, ihre Note ruht.
- Abnahme: 6-metronom zeigt vier Stufen mit Note; ein Bild bei laufendem Schlag 3 zeigt sie auf der dritten; keine grauen Punkte mehr.

**Notenpult-D2 · Urteil: Folge gehört auf den Knopf** (5e-ueben-urteil, 50-klein-urteil, 30-gross-urteil)
- Stört: Was „Sauber“ bewirkt, steht klein am Seitenende und ist in 5e durchgeschnitten, auf klein und groß gar nicht zu sehen. Die Tempozeile wirkt durch das dritte runde Feld rechts schief.
- Lösung: Beide Knöpfe 60 pt hoch, zweizeilig: „Sauber“ 17 pt, darunter 13 pt „weiter mit 80“; „Nochmal“, darunter „bleibt bei 76“, beim zweiten Mal „zurück auf 72“. Erklärsatz unten in diesem Zustand streichen. Abspielen als Zeile „▶ Noch einmal spielen“ (15 pt, #2563EB, Trefferfläche 44 pt) mittig unter der Tempozeile; − 76 + bleibt mittig wie in 5-ueben. „Du entscheidest, ob es sauber war.“ einzeilig, der Rest entfällt.
- Abnahme: 5e zeigt beide Folgetempi, keinen angeschnittenen Text, 76 genau mittig.

**Notenpult-D3 · Pult: Zahl ohne Einheit, Knopf ohne Ziel** (3-pult, 50-klein-pult, 40-dunkel-pult)
- Stört: „76“ ist das Größte, aber nirgends steht, dass es Schläge pro Minute sind. „Läufe“ heißt der Abschnitt überall sonst, nur hier nicht.
- Lösung: Unter der Zahl zwei Zeilen: „Läufe · Takte 9–15“ (17 pt, #1E293B), „Schläge/Min. · Ziel 120“ (15 pt, #5B6472). Knopf: „Takte 9–15 üben“. Auf dem kleinen iPhone Treppe 20 pt flacher.
- Abnahme: Wer 3-pult zum ersten Mal sieht, liest Abschnitt, Tempo mit Einheit und Ziel, ohne zu raten.

**Notenpult-D4 · Notenblatt als graubeiger Block, nachts grell** (5-ueben, 4-ergebnis, 7b-stueck, 40-dunkel-ueben, 40-dunkel-stueck)
- Stört: Papierton (etwa #F1EDEA) ist hell die einzige schmutzige Fläche; dunkel ist das Blatt eine Lampe neben der Zahl.
- Lösung: Nur in der Anzeige Papier auf Weiß ziehen (Weißpunkt aus dem hellsten Rand, Noten bis #111827). Dunkel umkehren: Grund #0D1117, Noten #E8ECF3. In der Vollansicht bleibt das Originalfoto; gelingt der Weißabgleich nicht, Original zeigen, dunkel auf 85 % Helligkeit.
- Abnahme: 5-ueben ohne sichtbare Blattkante; 40-dunkel-ueben ohne helle Fläche, Notenlinien vollständig.

**Notenpult-D5 · Stimmgerät widerspricht sich** (6b-stimmgeraet)
- Stört: „Stimmt.“, aber der Punkt sitzt sichtbar neben der Linie.
- Lösung: Innerhalb ±5 Cent rastet der Punkt auf der Mitte ein; Linie 4 pt breit, 56 pt hoch, #2563EB; der Rest steht nur in „441,0 Hz“. Außerhalb Punkt #1E293B und Wort „etwas zu hoch“ oder „etwas zu tief“.
- Abnahme: Bei „Stimmt.“ liegen Punkt und Linie genau übereinander.


# Notenpult (NotaVolta): unabhängige Funktionsprüfung 11
24.12. · Programmstand `47afb8b78` gegen `90fb02731` · Pfade ab `Apps/Notenpult/`, V = `Sources/Views/`. Quelltext, Tests, Protokoll und Fotos gelesen, Papierfarbe in Python nachgebaut; nichts bedient, nichts gehört.

**Urteil: BESTANDEN. Nichts Schweres, nichts Mittleres offen, 4 kleine Punkte.** Auflage bleibt: Der Proxy muss vor oder mit der App veröffentlicht sein, sonst klickt ein fotografiertes 6/8-Stück sechsmal je Takt, bis man „Klick auf“ von Hand ändert.

## Klein
- **K1 „Klick auf“ ändert an den Grenzen doch das Tempo, still und nicht umkehrbar.** Gerechnet wird richtig, dann auf 30 bis 240 gekappt (`Sources/Models.swift:258-269`). Beispiele: 6/8 mit punktierter Viertel = 100 → Achtel 240 statt 300, zurück 80 statt 100. 4/4 mit Ziel 72, Start 43 → Halbe 36 und 30 statt 22: Der Start ist dann 1,4-mal so schnell, zurück steht er auf 60. Schließen ohne Sichern verwirft es; die neue Zahl steht sichtbar darunter. · Lösung: nur Notenwerte anbieten, bei denen Ziel und alle Abschnitte in den Grenzen bleiben, oder den Grund nennen.
- **K2 „Alle Daten löschen“ verschweigt den Zähler der Gratis-Auswertung.** `free-scans-used` liegt im Schlüsselbund und bleibt (Kern `Access/Purchases.swift:209,223`; die App hat `freeScans: 1`, `Sources/Recipe.swift:52`). Der Text sagt „Es bleiben: eine zufällige Kennung …“, die Datenschutzseite „nur“. Zurücksetzen wäre falsch, es fehlt nur der Halbsatz. · Lösung: in `delete.message` (8 Sprachen) und `docs/notenpult/privacy.html` ergänzen: „der Stand deiner Gratis-Auswertung“.
- **K3 Papierfarbe: sehr blasse Linien können auf verrauschten, unscharfen Fotos verschwinden.** Die Schutzregel misst nur gegen den dunkelsten Druck, also die Notenköpfe, nicht gegen die Linien (`Sources/SheetPaper.swift:52-56`). Nachgebaut: Linien ab etwa Kontrast 40 von 255 werden gleich stark oder kräftiger, auch mit Rauschen und Unschärfe. Unter etwa 20 werden sie bei starkem Rauschen halb so stark, unter 10 weg; dort sind sie auch auf dem Foto kaum zu sehen. Betroffen wären eher sehr blasse Bleistift-Einträge. Antippen zeigt das unveränderte Foto. · Lösung: die Totzone kleiner halten (höchstens 8) oder die Druckseite verwerfen, wenn die Zahl der hellen Linienpunkte gegenüber dem Foto deutlich sinkt. Der Test `testEveryStaffLineSurvivesEvenInPalePrint` hat Köpfe so blass wie die Linien und sieht den Fall nicht.
- **K4 `APP.md:37` stimmt nicht mehr:** „hört beim Üben nicht mit und sagt das dort auch“. Der Satz auf der Übe-Seite heißt jetzt nur noch „Du entscheidest, ob es sauber war.“ `STORE.md` bleibt richtig. · Lösung: Halbsatz streichen oder den alten Satz zurückholen.

## Offene Punkte aus Prüfung 10
- **K1 behoben** (C617.1) · **K2 behoben** (`Sources/PagePhotos.swift:21-36,86-105`, V`SheetViews.swift:133-137`) · **K3 behoben**, auch Sprache und `AppleLanguages` (`Sources/DataEraser.swift`), Rest siehe K2 oben · **K4 behoben** (V`PracticeView.swift:77,293`) · **K5 behoben** bis auf die Grenzen (K1 oben); gleiche Taktart oder Note ändert nichts · **K6 behoben**, der Text nennt auch das Original · **K7 behoben** (V`SheetViews.swift:248`) · **K8 behoben:** 5c zeigt „Seite entfernen“, Begrüßung bei größter Schrift frei über dem Knopf, Komma steht. Tauschen weiter ohne Foto, im Test belegt.

## Nachgerechnet, ohne Befund
- **Uhr der Note gegen den Ton** (`Sources/Metronome.swift:78-84,139-145,176-180`): Sie fragt die gespielten Abtastwerte der Tonausgabe abzüglich der gemeldeten Verzögerung und rechnet mit der wirklichen Schleifenlänge, also kein Auseinanderlaufen. **Tempo- oder Taktwechsel im Lauf:** Der Klang beginnt neu, die Note auch, auf Schlag 1. **Unterbrechung:** Metronom aus, Note auf Schlag 1, Knopf „Start“. **Hintergrund:** Der Klick läuft weiter, beim Zurückkommen steht die Note beim Ton. **Kopfhörer weg:** Neustart von Ton und Note. **240 Schläge:** Der Sprung dauert höchstens den halben Schlag. **1 bis 16 Schläge** passen in die Breite. „Bewegung reduzieren“: Wechsel ohne Sprung.
- **Original:** nur bei wirklich gerichteten Seiten gespeichert, wandert beim Tauschen mit, geht mit Seite, Stück und „Alle Daten löschen“. Klammern liegen auf dem gerichteten Blatt; beim Markieren schaltet das Original ab. Alte Stücke ohne Original zeigen den Knopf nicht. Fehlt Speicherplatz, bleibt wenigstens die Seite. 0,5 bis 1 MB je Seite ist eine Schätzung des Erbauers.
- **Urteil ohne Metronom:** „Ohne Metronom“ und jede beendete Aufnahme führen zum Urteil; die Zahl auf dem Knopf kommt aus derselben Leiter, die danach gilt. Anderer Abschnitt ohne laufenden Klick beginnt wieder mit „Start“.
- **Sprache nach dem Löschen:** Die App fällt sofort auf die Sprache des iPhones zurück; Kern-Texte folgen wie bisher erst nach einem Neustart.
- Stimmgerät: Wort und Punkt nehmen dieselbe Grenze (5 Cent). Alte Daten: keine neuen Felder. Startargumente der Fotos treffen keinen Nutzer. Verlorene Funktionen: keine.
- 8 Sprachen: je 350 Schlüssel, gleiche Platzhalter. Neue Knöpfe mindestens 44 pt hoch, kleines iPhone und größte Schrift auf den Fotos ohne Überdeckung.
- **Bezahlseite, STORE.md, Datenschutz:** stimmen mit dem Code, das Original steht in der Datenschutzseite; Ausnahme K2.

## Tests und Lauf
108 → 123, keiner verschwunden, keiner geändert (nur Zeilen dazu). Die neuen prüfen echte Regeln: Tonuhr von Hand gestellt, halbe Stunde ohne Versatz, Taktdauer vor und nach „Klick auf“, Dateien nach dem Löschen. Die Kappung bei 240 und 30 schreibt `testOtherUnitKeepsTheSpeed` als gewollt fest (K1). Der Löschtest prüft den Schlüsselbund nicht (K2).
Lauf 51629567617 selbst gelesen: grün, 123 Tests, 0 Fehler; App-Ordner `a56e0a2bd` und Kern `844cfbdbd` gleich dem Stand. „Kern-Tests“ übersprungen; dieser Kern lief laut Prüfung 10 mit 106 Tests grün.

**Nur am iPhone:** Gleichlauf von Note und hörbarem Klick (besonders Bluetooth), Ton bei Sperre, Anruf und Aufnahme, Papierfarbe mit echten Notenfotos, Speicherbedarf bei vier Seiten (Foto plus helle und dunkle Fassung, geschätzt 250 MB), Kauf, VoiceOver.
**Inhaber:** Ja zum Proxy, Guthaben für echte Noten, Preise, Test nur fürs Jahresabo, Kontaktangaben.

## Design Runde 3
| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

- Klarheit 8: `5-ueben` zeigt zwei fast gleiche Notentreppen übereinander, eine für den Schlag, eine für das Tempo. Auf `3-pult` steht unter der großen 76 zuerst „Läufe · Takte 9–15“, erst danach die Einheit.
- Handwerk 8: Noten kleben in `5-ueben` fast am Rand und an der Tempozahl; das Stimmgerät zeigt bei 441,0 Hz und Kammerton 440 genau Mitte (`6b-stimmgeraet`).

**Muss bleiben:** blaue Note auf der Tempotreppe (Einstieg, Pult, Bezahlseite); Notenklammern am Rand mit Taktzahlen (`4-ergebnis`, `7b-stueck`); Abschnittsbalken; „Nochmal, zurück auf 72“ / „Sauber, weiter mit 80“; ein Hauptknopf; echte Noten auch dunkel gut lesbar (`40-dunkel-ueben`); keine Karten.

## Aufgaben nach Wirkung
**Notenpult-D1 (Markenzeichen): Eine Note, eine Aufgabe je Moment.** `5-ueben`, `5e-ueben-urteil`, `5b-aufnahmen`, `50-klein-ueben`, `50-klein-urteil`, `40-dunkel-ueben`
- Stört: Kleine Schlagtreppe und große Tempotreppe stehen 30 pt übereinander, gleiche Form, gleiche blaue Note. Man weiß nicht, welche was zeigt, und der Schlag ist beim Spielen zu klein.
- Lösung: Vor und beim Spielen nur die Schlagnote, so groß wie in `6-metronom` (Striche 44 × 4 pt, Note 58 pt hoch); die Tempotreppe entfällt hier, unter der 76 steht „Schläge/Min. · Ziel 120“ 15 pt #5B6472. Beim Urteil nur die Tempotreppe, volle Breite, 72 pt hoch; die Schlagnote entfällt, „Noch einmal spielen“ bleibt darunter. Tippt man „Sauber“, springt die Note in 0,35 s eine Stufe höher und 76 wird 80; bei „Nochmal“ eine Stufe zurück. Bei „Bewegung reduzieren“ ohne Sprung.
- Abnahme: Auf jedem Übe-Bild ist genau eine blaue Note unter den Noten zu sehen: `5-ueben` mit vier Schlägen, `5e` mit der Treppe von 64 bis 120.

**Notenpult-D2: Die große Zahl erklärt sich.** `3-pult`, `50-klein-pult`, `30-gross-pult`, `40-dunkel-pult`
- Stört: Die 76 ist das Erste, was man sieht, trägt aber keine Einheit; diese folgt erst nach dem Abschnittsnamen.
- Lösung: Reihenfolge: Stück, dann „Läufe · Takte 9–15“ (20 pt, halbfett, #1E293B), dann 76 mit „Schläge/Min.“ 17 pt #5B6472 auf der Grundlinie rechts daneben (Abstand 8 pt), darunter „Ziel 120“. Bei größter Schrift die Einheit unter die Zahl. Rest unverändert.
- Abnahme: „Schläge/Min.“ steht direkt an der 76, der Abschnittsname darüber.
**Notenpult-D3: Luft um die Noten beim Üben.** `5-ueben`, `5e-ueben-urteil`, `50-klein-ueben`, `30-gross-ueben`
- Stört: Notenzeilen beginnen etwa 4 pt vom linken Rand, alles andere bei 24 pt; die 76 sitzt nur etwa 15 pt unter der letzten Notenzeile und liest sich fast als Teil der Noten.
- Lösung: Noten links und rechts gleich mit 12 pt Rand, Abstand zur Tempozahl 28 pt. Den Platz gibt D1 frei.
- Abnahme: Beide Ränder gleich breit, zwischen Noten und 76 sichtbar mehr Luft als heute.
**Notenpult-D4: Stimmgerät zeigt die echte Abweichung.** `6b-stimmgeraet`
- Stört: Bei 441,0 Hz und Kammerton 440 steht die Marke exakt in der Mitte; Musiker sehen den Widerspruch. Die Skala sagt nicht, welche Seite zu tief ist.
- Lösung: Feste Mittellinie 2 × 56 pt #1E293B, beweglicher blauer Punkt 20 pt an der echten Stelle (hier +4 Cent, etwa 14 pt rechts). Unter den Skalenenden „zu tief“ und „zu hoch“ 13 pt #5B6472, in der Mitte „+4 Cent · 441,0 Hz“. „Stimmt.“ gilt weiter bis ±5 Cent, dann werden Punkt und Mittellinie blau.
- Abnahme: Bei 441,0 Hz sitzt der Punkt knapp rechts der Mitte, beide Seiten sind beschriftet.
**Notenpult-D5: Fahrplan sagt, was die Zahlen sind.** `7c-stueck-fahrplan`
- Stört: In der Zeile „24. Dez.“ steht 84, geübt wird aber mit 76 (`7b-stueck`). Ohne Erklärung wirkt das falsch.
- Lösung: Unter die Überschrift „Tempo, das du bis zum Ende der Woche erreichst“ (15 pt, #5B6472). Tabelle sonst unverändert.
- Abnahme: Der Satz steht direkt über der Tabelle, die 84 ist als Wochenziel lesbar.
Weitere Aufgaben habe ich nicht: Metronom, Stücke, Tagebuch, Einstieg, Bezahlseite und Dunkelfassung stören nicht.


# Notenpult – Funktionsprüfung Runde 4, 26.12.
Programmstand `4ec04a281` gegen `47afb8b78` · Pfade ab `Apps/Notenpult/Sources/`, V = `Views/`. Beide Fassungen im Quelltext gelesen, Tests, Laufprotokoll und einige Fotos angesehen, Zeilen-Erkennung in Python nachgebaut; nichts bedient, nichts gehört.

**Urteil: NICHT BESTANDEN. Nichts Schweres, 1 mittlerer Punkt (L1, kleine Änderung), 4 kleine.** Auflage bleibt: Der Proxy muss vor oder mit der App veröffentlicht sein.

## Mittel
- **L1 „Ganz durchspielen“ quer: Bei Schatten auf dem Notenfoto wird das Blatt winzig statt doppelt so groß.** Die Notenzeilen werden im rohen Foto gesucht, mit einer Helligkeitsgrenze für das ganze Bild (`SheetPaper.swift:160`, `SheetStaves.swift:29`). Papier, das irgendwo mehr als etwa 40 von 255 Stufen dunkler ist, gilt dort als Druck; dann verschmelzen die Zeilen zu einer. Eine zu hohe „Zeile“ steht allein und wird auf rund 213 Punkte Höhe verkleinert (`SheetStaves.swift:119-131`, V`SheetViews.swift:58-69`).
  Nachbau mit dem Beispielblatt (Bildschirm 734 breit; auf dem iPhone können die Grenzen leicht anders liegen):

  | Papier hell bis dunkel | Zeilen erkannt (richtig: 8) | größter Block, Anteil der Breite |
  |---|---|---|
  | seitlicher Schatten 230 bis 184 | 8 | 100 % |
  | 230 bis 172 | 7 | 78 % |
  | 230 bis 161 | 1 | 18 % |
  | dunkle Ecke 230 bis 161 / 138 | 6 / 4 | 51 % / 35 % |
  | Beispielfoto, wenn das Richten nicht gelingt (Tisch bleibt im Bild) | 1 | 18 % |

  Ablauf: Noten mit eigenem Schatten oder ein aufgeschlagenes Buch fotografieren, alles sauber spielen, „Ganz durchspielen“, iPhone drehen: Das ganze Blatt steht rund 130 Punkte breit da, ohne Hinweis und ohne Vergrößern. Hochkant und „Blatt“ gehen. Ein Abschnitt mit zwei Zeilen bleibt groß (96 %), mit vier Zeilen nur 47 %. Die Tests kennen nur das gleichmäßig helle Beispielblatt.
  · Lösung: die Zeilen auf der schon berechneten, schattenfreien Druckseite suchen (`page.light`). Im Nachbau sind es dann in den geprüften Schatten-Fällen wieder 8 Zeilen. Zusätzlich: Ist ein Block bei voller Breite höher als der Platz, die Breite füllen und rollen oder in Bildhöhen blättern, statt zu verkleinern. Dazu ein Test mit Schatten und einer mit ungerichtetem Foto.

## Klein
- **L2 Taktlinie hochkant beim Durchspielen: Auf Foto 25b und p06b bleibt die Note auf 1, obwohl Schlag 3 und 2 gestellt sind.** Bestätigt, Ursache nicht bewiesen. Entlastend: Dieselbe Taktlinie steht auf Foto 40 (Metronom) und 25d (quer) richtig, und das Abschalten der Übergänge, seit dem es auftritt, gibt es nur in der Foto-Fassung (V`PracticeView.swift:690-695`). Trotzdem hängt die Anzeige daran, dass die Bild-Uhr läuft (V`BeatLine.swift:94-95`); steht sie, steht auch die Note. · Lösung: am iPhone „Ganz durchspielen“ hochkant starten und hinsehen; im nächsten Lauf ein Foto, bei dem der Klick erst nach dem Aufbau der Seite startet.
- **L3 Große Schrift: Eine Aufnahme lässt sich nicht beenden, solange das Metronom klickt.** Ab der zweiten Stufe über normal verschwinden beim Klicken der Aufnahme-Knopf und jede Anzeige der Aufnahme (V`PracticeView.swift:56, 246-265`). Früher stand das Mikrofon immer oben. Ausweg: erst „Stopp“; „Fertig“ sichert die Aufnahme. · Lösung: Läuft eine Aufnahme, den roten Knopf auch neben der Taktlinie zeigen.
- **L4 „Ganz durchspielen“ erscheint nicht, wenn man den letzten Abschnitt selbst gewählt hat.** Der gewählte Abschnitt bleibt gemerkt (V`PultView.swift:54`). Nach dem Üben steht weiter „Takte … üben“, bis man den Reiter wechselt. Die alte Zeile „Alle Abschnitte sauber“ hatte dieselbe Lücke, jetzt fehlt dadurch ein Knopf. · Lösung: die Wahl vergessen, sobald dieser Abschnitt sauber ist.
- **L5 Zwei Texte stimmen nicht ganz.** `APPREVIEW.md` sagt Apple, nur die Übe-Seite drehe ins Querformat; „Ganzes Notenblatt“ dreht auch (V`SheetViews.swift:155`). Der englische Teil von `docs/notenpult/privacy.html` sagt „Delete all data anytime“, ohne Kennung und Gratis-Zähler zu nennen; der deutsche nennt beide. · Lösung: je einen Halbsatz ergänzen.

## Offene Punkte aus Prüfung 11
- **K1 behoben** (`Models.swift:266-287, 510-558`): gesperrt mit Grund, hin und zurück derselbe Stand, auch bei alten Stücken ohne Notenwert. **K2 behoben** in 8 Sprachen und im deutschen Datenschutz, Rest L5. **K3 behoben** (`SheetPaper.swift:57`, Grenze 8 wie vorgeschlagen). **K4 behoben.**

## Funktionsliste, selbst gezogen
Alt und neu Datei für Datei verglichen: Einstieg, Pult, Neues Stück, Kamera, Ergebnis, Üben, Aufnahmen, Notenblatt, Stücke, Ändern, Fahrplan, Metronom, Stimmgerät, Tagebuch, Bezahlseite, Profil. Alles vorhanden und verdrahtet; einzige Einschränkung ist L3. Weggefallen sind nur Texte (Übe-Regel in Worten, Erklärsatz beim Vorschlag) und das Band im Editor. Alte Daten: kein neues Feld, das alte Beispiel bleibt.

## Nachgerechnet, ohne Befund
- **Note am Schlag:** weiter an der Tonausgabe gemessen, nicht an einem Zeitgeber; Tempo- oder Taktwechsel beginnt Klick und Note auf 1; Sprung höchstens der halbe Schlag. 1 bis 16 Schläge passen; nur auf dem kleinen iPhone ragen 15 und 16 beim Durchspielen 3 bis 8 Punkte in den Rand, ohne etwas zu verdecken.
- **Tempo:** Zahl auf „Sauber“ und „Nochmal“ kommt aus derselben Leiter; Durchspielen hat ein eigenes Tempo und ändert keinen Abschnitt. **Stimmgerät:** Wort und Zielfläche nehmen dieselbe Grenze, der Punkt steht jetzt an der echten Stelle.
- **Foto wird gelesen:** Abbrechen bricht die Auswertung ab und zählt nicht; fehlgeschlagene und abgelehnte Fotos zählen nicht; stille Wiederholung höchstens einmal.
- **Drehen:** Metronom, Aufnahme und Uhr liegen außerhalb der Ansicht; nach „Fertig“ und bei Blättern wieder hochkant.

## Tests und Lauf
123 → 140 Tests. Zwei umbenannt, weil es den Gegenstand nicht mehr gibt (Taktstufen, flache Treppe); keine Regel abgeschwächt, K1 ist jetzt strenger. Lauf 51754401813 selbst gelesen: grün, 140 Tests, 0 Fehler; App-Ordner `ca962dc51` und Packages `c7631cc2e` gleich dem Programmstand. „Kern-Tests“ übersprungen, Kern seit der letzten Prüfung unverändert. `check_strings.py`: „Übersetzungen OK“.

**Nur am iPhone:** L2, Gleichlauf mit Bluetooth, Drehsperre, Drehen bei laufendem Klick, Anruf, echte Notenfotos mit Schatten und aus Büchern, Kauf, VoiceOver.

## Design Runde 4 (Mittel 9/9/9/8/8)

### Prüfer 1
| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

Begründung: Die blaue Note auf der Tempotreppe ist ein echtes Markenzeichen, das Fortschritt und nächsten Schritt zugleich erklärt. Viel Weiß, ein Hauptknopf, keine Kästen. Dunkel und kleines iPhone sind gleichwertig.
Handwerk 8: Beim Üben im Hochformat sind die Noten winzig, die Notenköpfe nur etwa 4 pt hoch (15-ueben-vor-dem-spielen, p35-klein-ueben): vom Notenpult aus nicht spielbar, während die Treppe darunter doppelt so viel Platz bekommt. Bei größter Schrift ist die Frage „War es sauber?“ von ihren Antworten getrennt (p22b-gross-ueben-urteil).

#### Aufgaben nach Wirkung

**Notenpult-D1 · 15-ueben-vor-dem-spielen, 18-ueben-urteil-nach-stopp, p35-klein-ueben: Noten zu klein**
Stört: Vier Takte je Zeile auf 364 pt Breite; das Wichtigste beim Üben ist das Kleinste auf dem Bild.
Lösung: Je Zeile zwei Takte, Notensystem mindestens 30 pt hoch, vier Zeilen übereinander. Höhe kommt aus der Treppe: diese auf 72 pt Höhe kürzen. Tempozahl von rund 64 auf 44 pt, „Schläge/Min.“ daneben statt darunter. Passt es nicht (kleines iPhone), zwei Zeilen zeigen und beim Spielen weiterblättern.
Abnahme: Notenkopf mindestens 7 pt hoch, das Notenbild nimmt mehr Höhe ein als die Treppe.

**Notenpult-D2 · 27-quer-klickt, 17-ueben-klickt-schlag-3: die Note läuft im Blatt mit**
Außergewöhnlich: Das Markenzeichen soll nicht nur unter den Noten zählen, sondern zeigen, wo man ist.
Lösung: Während des Klicks liegt unter dem laufenden Takt ein Strich #2563EB, 4 pt dick, so breit wie der Takt, mit der blauen Note (Kopf 14 pt) darauf; sie hüpft je Schlag ein Viertel weiter. Gespielte Takte behalten einen dunklen Strich #1E293B: so wächst die Treppe Takt für Takt im eigenen Notenblatt. Ohne Notenfoto bleibt die jetzige Anzeige. Nur anzeigen, wenn die Taktgrenzen sicher erkannt sind.
Abnahme: Standbild Schlag 3 in Takt 11 zeigt den Strich unter Takt 11 und dunkle Striche unter 9 und 10.

**Notenpult-D3 · p22b-gross-ueben-urteil: Frage und Antwort getrennt**
Stört: Zwischen „War es sauber?“ und „Sauber/Nochmal“ liegen Aufnehmen, Tipps und Start.
Lösung: Frage in den festen unteren Bereich, 8 pt über „Nochmal“. „Start“ und „Aufnehmen“ wandern nach oben in den scrollenden Teil. Fester Bereich höchstens 230 pt.
Abnahme: Unten stehen direkt untereinander Frage, Nochmal, Sauber und sonst nichts.

**Notenpult-D4 · 50-stueck: Note verdeckt die Klammer**
Stört: Die kleine Note sitzt halb auf der blauen Klammer bei 9–16, wirkt verrutscht.
Lösung: Note frei links der Klammer unter die Taktzahl setzen, Kopf 10 pt, 6 pt Abstand zur Klammer; dieselbe Stelle, an der bei 1–8 der Haken steht.
Abnahme: Haken und Note stehen in einer Flucht, nichts überlappt.

**Notenpult-D5 · 51-stueck-fahrplan: Tabelle statt Weg**
Stört: 15 Zahlen gleicher Größe; man sieht nicht, dass es bergauf geht.
Lösung: Je Woche eine Zeile von 48 pt mit Datum links und drei Stufenstrichen (28 × 4 pt), deren Lage nach rechts mit dem Tempo wächst; Zahl 15 pt darüber. Laufende Woche #2563EB mit Note, kommende #CBD5E1, „Auftritt“ am Ende 20 pt halbfett.
Abnahme: Ohne eine Zahl zu lesen erkennt man den Anstieg bis zum 4. Februar.

### Prüfer 2
Gesehen: Blatt + 20 Einzelbilder (hell, dunkel, quer, kleines iPhone, größte Schrift).

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

- Klarheit 8: 16-ueben-klickt-schlag-1 bietet beim Spielen 13 Tippziele; „War es sauber?“ steht schon beim ersten Schlag da, der blaue Hauptknopf ist nicht Stopp.
- Handwerk 8: Die Notenzeile in 15-ueben-vor-dem-spielen ist nur rund 20 pt hoch, vom Pult aus nicht lesbar, während die Treppe darunter 190 pt bekommt.
- Stark: Viertelnote auf der Tempo-Treppe ist sofort die Marke; Klammern am Notenblatt; Querformat ist hervorragend ruhig.

#### Aufgaben nach Wirkung

**Notenpult-D1 – 16, 17-ueben-klickt, p03-dunkel, p36-klein**
Stört: Beim Spielen zu viele Knöpfe, die Frage kommt zu früh.
Lösung: Solange es klickt, verschwinden „Aufnehmen“, „War es sauber?“, „Nochmal/Sauber“, die Plus-Minus-Knöpfe und die untere Werkzeugleiste. Es bleiben Titel, Noten, Tempo, springende Note und ein blauer Knopf „Stopp“ (#2563EB, 64 pt hoch, volle Breite). Die Frage erscheint nach dem Stopp oder nach einem vollen Durchgang.
Abnahme: Auf Bild 16 gibt es genau einen gefüllten Knopf und höchstens drei Tippziele.

**Notenpult-D2 – 15, 16, 18, p35-klein-ueben**
Stört: Noten zu klein zum Spielen.
Lösung: Im Hochformat zwei Takte je Zeile statt vier, vier Zeilen, Zeilenhöhe der fünf Linien mindestens 30 pt; Treppe auf 90 pt Höhe verkleinern und Tempo samt Plus-Minus in eine Zeile daneben (Zahl 44 pt). Reicht der Platz nicht, zwei Zeilen zeigen und mit dem Takt weiterrücken.
Abnahme: Fünf-Linien-Höhe mindestens 30 pt, die Noten nehmen mehr Höhe ein als die Treppe.

**Notenpult-D3 (Markenzeichen) – 22-ueben-nach-sauber, 04-pult**
Stört: Die Treppe ist stark, gibt aber beim Aufstieg nichts zurück.
Lösung: Bei „Sauber“ hüpft die blaue Note in 0,45 s im Bogen auf die nächste Stufe, der Hals federt 6° nach; die verlassene Stufe wird #1E293B und klingt mit einem eigenen Ton, jede Stufe einen Tonleiterschritt höher. Tempo zählt 76 → 80 mit. Bei „Bewegung reduzieren“ nur Farbwechsel und Ton.
Abnahme: Ein Zwischenbild zeigt die Note in der Luft zwischen zwei Stufen; das Endbild eine Stufe höher mit 80.

**Notenpult-D4 – 04-pult, p01-dunkel-pult, p34-klein-pult**
Stört: Zwei Fortschrittsanzeigen übereinander (Balken 1/9/17/25 und Treppe); unklar, welche was meint.
Lösung: Balken direkt unter den Titel „Etüde in C“, 6 pt hoch, darunter „1 von 4 Abschnitten sauber“ 15 pt statt der Zahlen 1/9/17/25. Dann 28 pt Abstand, danach Abschnitt, 76 und Treppe als eine Einheit.
Abnahme: Zwischen 76 und Treppe liegt kein Balken mehr; der Stücksatz ist ausgeschrieben.

**Notenpult-D5 – 27-quer-klickt**
Stört: Schlag 1 bleibt schwarz, während Schlag 3 blau klickt; sieht aus wie zwei aktive Schläge.
Lösung: Betonter Schlag 1 in Ruhe gleiche Farbe #D3D8E2 wie die anderen, aber 6 pt statt 4 pt dick. Nur der klingende Schlag ist farbig.
Abnahme: Auf Bild 27 ist genau ein Strich farbig, die übrigen drei sind grau.

**Notenpult-D6 – 49-stuecke**
Stört: „noch ohne Noten“ bricht um, darunter fünf leere Linien; ein Mangel ohne Ausweg.
Lösung: Unterzeile „Christian Petzold · 1 von 4 sauber“; auf den leeren Linien mittig „Noten fotografieren“, 15 pt, #2563EB, antippbar.
Abnahme: Einzeilige Unterzeile; die leere Notenzeile trägt den blauen Text.

### Prüfer 3
Leicht/modern 9 · Menschlich 9 · Eigenständig 9 · Klarheit 8 · Handwerk 8

Gesehen: Blatt plus 19 Einzelbilder (Begrüßung, Pult, Ergebnis, Üben, Querformat, Metronom, Stimmgerät, Stücke, Tagebuch, Bezahlseite, dunkel, klein, größte Schrift).

Begründung unter 9
- Klarheit 8: Während das Metronom noch klickt, fragt die App schon "War es sauber?" und hebt "Sauber" blau hervor; "Stopp", die einzige Handlung in diesem Moment, ist grau (17-ueben-klickt-schlag-3, p23-gross-ueben-klickt).
- Handwerk 8: Die Noten zum Üben sind im Hochformat nur rund 20 pt hoch. Vom Notenständer aus sind sie nicht lesbar, obwohl darunter die Treppe rund 170 pt belegt (15-ueben-vor-dem-spielen, p35-klein-ueben).

Stark, bitte nicht anfassen: die Note, die von Stufe zu Stufe steigt und auch den Takt schlägt; die Klammern am Notenblatt; das Querformat (27).

#### Aufgaben nach Wirkung
**Notenpult-D1 · 17-ueben-klickt-schlag-3, p03, p23** – Frage kommt vor dem Ende des Spielens.
Lösung: Solange es klickt: nur "Stopp" als blauer Hauptknopf #2563EB, volle Breite, 60 pt. "War es sauber?", "Nochmal", "Aufnehmen" und die untere Werkzeugleiste ausblenden. Nach Stopp oder letztem Takt erscheinen die zwei Antworten an derselben Stelle.
Abnahme: Bild 17 zeigt genau einen gefüllten Knopf; Bild 18 zeigt genau die zwei Antworten.

**Notenpult-D2 · 15, 16, 17, 18, p35** – Noten zu klein, Treppe zu groß.
Lösung: Im Hochformat zwei Takte je Zeile statt vier, Notenlinien-Höhe 36 pt, Bereich etwa 250 pt hoch. Treppe auf 64 pt Höhe schrumpfen; beim Klicken nur die Schlagnote zeigen. Tempo mit Minus/Plus in eine Zeile, Zahl 40 pt.
Abnahme: Notenköpfe sind mindestens 9 pt breit, alle acht Takte ohne Rollen sichtbar (klein: Rollen erlaubt).

**Notenpult-D3 · 18-ueben-urteil-nach-stopp, 22-ueben-nach-sauber (Markenzeichen)** – Der Aufstieg ist die Idee der App, soll sich also wie einer anfühlen.
Lösung: Bei "Sauber" hüpft die Note in 0,45 s im Bogen auf die nächste Stufe, die alte wird #1F2937, die Zahl zählt 76 → 80, dazu Tastimpuls und ein kurzer Ton, der mit jeder Stufe höher klingt (abschaltbar). "Nochmal": Note federt auf der Stelle. "Bewegung reduzieren": nur Farbwechsel.
Abnahme: Zwischenbild zeigt die Note zwischen zwei Stufen; Zahl und Stufe stimmen danach überein.

**Notenpult-D4 · 04-pult, p01-dunkel-pult** – Zwei Fortschrittsanzeigen untereinander (Balken mit 1, 9, 17, 25 und Treppe) ohne Erklärung; der Balken ist erst nach Nachdenken verständlich.
Lösung: Balken direkt unter den Titel "Etüde in C" setzen, darunter "1 von 4 Abschnitten sauber" 15 pt #4B5563; dann erst "Läufe · Takte 9–16" mit 76 und Treppe. Zahlen 1/9/17/25 entfallen.
Abnahme: Oben steht das ganze Stück, darunter nur der heutige Abschnitt.

**Notenpult-D5 · 61-bezahlseite, p45-klein-bezahlseite** – Titel "NotaVolta Plus" verspricht nichts, darunter fünf Zeilen Kleingedrucktes und rechts oben "Beispielpreise".
Lösung: Titel "Sicher bis zum Auftritt." 30 pt; die Note steht auf der obersten Stufe. Beide grauen Absätze zu "Metronom, Stimmgerät und Tagebuch bleiben gratis." 15 pt kürzen, Erinnerung unter den Knopf. "Beispielpreise" nur in Testfassungen.
Abnahme: Höchstens eine graue Zeile zwischen Preisen und Knopf.

**Notenpult-D6 · 49-stuecke** – Beim Stück ohne Noten stehen leere Notenlinien wie ein Ladefehler, "noch ohne Noten" bricht mit hängendem Punkt um.
Lösung: Leere Linien durch die blaue Textzeile "Noten fotografieren" 17 pt mit Kamerasymbol ersetzen; Unterzeile nur "Christian Petzold · 1 von 4 sauber".
Abnahme: Unterzeile einzeilig, keine leeren Notenlinien.


# Notenpult – Funktionsprüfung Runde 5, 26.12. (zweite)
Programmstand `358fc47c7` gegen `4ec04a281` · Pfade ab `Apps/Notenpult/Sources/`, V = `Views/`. Quelltext, Tests, Lauf- und Fotoprotokoll gelesen, Fotos in Stichproben. Zeilen-Erkennung und Umbruch mit dem echten Quelltext unter Linux auf elf eigenen Notenblättern laufen lassen. Nichts bedient, nichts gehört.

**Urteil: NICHT BESTANDEN. Nichts Schweres, 2 mittlere Punkte (M1, M2), 3 kleine.** Beide betreffen das neue Mitlaufen. Auflage bleibt: Der Proxy muss vor oder mit der App veröffentlicht sein.

## Mittel
- **M1 Wiederholungen: Die Noten laufen weiter, obwohl der Spieler zurückspringt, und lassen sich nicht zurückblättern.** Der Strich zählt die gedruckten Takte stur durch (`NoteRows.swift:164-167`, V`PracticeView.swift:149-157`). Ob mitgelaufen wird, hängt nur an der Taktzahl (`SheetStaves.swift:59-63`); Wiederholungszeichen, Volta und Sprünge („D. C.“) kennt die App nicht, die KI meldet sie nicht (`proxy/src/recipes/sheetmusic.ts:69`).
  Nachbau: 32 Takte mit Wiederholungszeichen am Zeilenende und mitten in der Zeile werden beide Male als 32 sichere Takte gelesen, die Anzeige läuft also mit.
  Ablauf: Stück mit Wiederholung nach Takt 8, „Ganz durchspielen“, „Start“. Der Spieler beginnt wieder bei Takt 1, die App zeigt Takt 9 und blättert weiter. Tipp und Wisch sind beim Mitlaufen gesperrt, hochkant (V`NoteRowsView.swift:72`) und quer (V`PracticeLandscape.swift:90`). Vorher stand hochkant das ganze Blatt da, quer blätterte man selbst.
  Dieselbe Ursache: Ein Auftakt gilt als voller Takt, wenn die KI ihn mitzählt (Nachbau: als Takt erkannt); dann hinkt der Strich bis zum Schluss einen Takt nach. Wechselt die Taktart im Stück, passt er ab dort nicht mehr.
  · Lösung: Tipp und Wisch beim Mitlaufen immer zulassen; danach bis „Stopp“ von Hand. Zusätzlich nur mitlaufen, wenn feststeht, dass es ohne Wiederholung, Sprung, Auftakt und Taktwechsel durchgeht: neues Feld in der Auswertung oder Punkte am Taktstrich erkennen. Fehlt die Angabe (alte Stücke), nicht mitlaufen. Dazu Tests mit Wiederholung und Auftakt.
- **M2 Klavier mit breiten Takten: Beim Spielen ist die erste Hälfte jedes Takts nicht zu sehen.** Ein zu breiter Takt wird auf zwei Reihen geteilt. Für den laufenden Takt nimmt die App die letzte Seite, auf der ein Teil von ihm steht (`NoteRows.swift:151-153`); der Anfang steht dann eine Seite davor.
  Nachbau: Klavier, zwei Takte je Zeile, großes und kleines iPhone: zwei Reihen passen auf den Schirm. Bei 7 von 8 Takten fehlt die Reihe mit dem Taktanfang, schon beim Takt vorweg vor Takt 1. Zurückblättern geht nicht (siehe M1). Quer ist nicht betroffen. Einzeilige Noten und Klavier mit drei oder vier Takten je Zeile waren im Nachbau in Ordnung.
  Der Test `testRowsMoveWithTheBar` prüft nur, ob irgendein Teil des Takts zu sehen ist, und kennt keine geteilten Takte.
  · Lösung: die späteste Seite nehmen, die alle Reihen des Takts zeigt; gibt es keine, die Seite mit dem Anfang und zur Taktmitte weiter. Test: Jede Reihe des laufenden Takts ist zu sehen, mit geteilten Takten und zwei Systemen.

## Klein
- **K1 Ein versehentliches „Start“ löscht die offene Frage.** Nach dem Spielen steht „War es sauber?“, darunter „Start“. Start und gleich wieder „Stopp“ im ersten Takt: Die Frage ist weg, der gespielte Durchgang lässt sich nicht mehr bewerten (V`PracticeView.swift:884`). · Lösung: beim Start merken, ob schon eine Antwort offen war, und dann stehen lassen.
- **K2 Größte Schrift: Aufnahme-Knopf abgeschnitten (Rest von L3).** „Aufnah…“, die Zeit fehlt (p23c). Beenden geht, die Aufnahme bleibt erhalten. · Lösung: bei großer Schrift nur Zeichen und Zeit zeigen oder die Knöpfe untereinander.
- **K3 Langes Stück: Die Punkte für die Seiten ragen über den Rand.** Nachbau 200 Takte: 40 Seiten, Punktreihe rund 510 breit auf 393 (V`NoteRowsView.swift:77-83`). Noten und Knöpfe bleiben richtig. · Lösung: ab etwa 12 Seiten „3 von 40“ schreiben.

## Offene Punkte der letzten Prüfung
- **L1 behoben:** Der Druck wird jetzt an seiner Umgebung gemessen (`PrintMap.swift:25-41`); die Tests mit fünf Schatten, Schräglage und Tisch sind im Lauf grün. Nicht Lesbares steht in voller Breite, rollt und wird benannt (31e). **L2 behoben:** erstes Bild hängt nicht mehr an der laufenden Uhr (V`BeatLine.swift:96-100`), Foto 25b zeigt Schlag 3. **L3 bis auf K2 behoben. L4, L5 behoben.**

## Foto 09: kein Absturz
Das Protokoll (Lauf 51881452205, Teil 3) widerlegt die Meldung „App läuft nicht mehr“: Dieselbe App, gestartet um 06:29:02, wurde um 06:30:13 lebend und im Leerlauf gemessen. Wahrscheinlich ist die Meldung selbst falsch (`scripts/screenshots.sh:126`: `grep -q` bricht mit `pipefail` die Abfrage ab). Leer war der Schirm, weil die App für Fotos eine leere Fläche zeigt, bis die gewünschte Seite offen ist (V`RootView.swift:63, 94, 201-206`). Nutzer kommen dort nie hin, das hängt an Startargumenten. Warum die Seite nicht aufging, steht nicht im Protokoll; die Lese-Seite selbst ist unverändert.

## Besonders geprüft, ohne Befund
- **Abschnitt in Schleife:** vor jedem Durchgang ein Takt vorweg, auch angezeigt; ein einzelner Takt geht. **Tempowechsel:** beim Klicken nicht mehr möglich, davor und danach richtig. **Pause:** gibt es nicht; „Stopp“ und „Start“ beginnen vorn.
- **Drehen beim Spielen:** Metronom, Aufnahme und Stand liegen außerhalb der Ansicht; laufender Takt kommt in beiden Lagen vom Ton.
- **Frage nach dem Spielen:** Aufnahme läuft über „Stopp“ hinaus, ihr Knopf bleibt sichtbar; „Fertig“ und Anruf sichern sie. Fortschritt ändert sich nur durch die Antwort. Ohne Antwort „Fertig“: Zeit im Tagebuch, kein Urteil, wie vorher. Rest: K1.
- **Funktionsliste, selbst gezogen:** alles verdrahtet. Beim Klicken fehlen jetzt Tempo, Aufnahme starten, Urteil, Abschnittswahl, Werkzeuge und „Fertig“; nach „Stopp“ sind sie wieder da (gewollt laut Bauer). Neu: „Foto hinzufügen“ in „Stücke“. Gespeicherte Daten unverändert im Aufbau.

## Tests und Lauf
140 → 157 Tests, alle alten Namen und Erwartungen unverändert, 17 neu in `NotenlesenTests.swift`. Lauf 51881276981 selbst gelesen: grün, 157 Tests, 0 Fehler; App-Ordner `415cfb42c` und Packages `c7631cc2e` gleich dem Programmstand. „Kern-Tests“ übersprungen, Kern unverändert. `check_strings.py`: „Übersetzungen OK“. Fotos 12, 13, 14, p27, p44 sind noch aus Runde 4; p07 zeigt das Ergebnis richtig.

**Nur am iPhone:** Gleichlauf mit Bluetooth, Mitlaufen beim echten Spielen, echte Notenfotos und Bücher, Drehen bei laufendem Klick, Anruf, Kauf, VoiceOver.

## Design Runde 5 (Mittel 9/9/9/8/8)

### Prüfer 1
| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

Grundlage: Blatt plus 40 Einzelbilder (hell, dunkel, klein, größte Schrift, quer, Polnisch).
- **Leicht 9:** weiß, eine Akzentfarbe, Linien statt Karten, eine große Zahl (04, 39, 58).
- **Menschlich 9:** Klammern am echten Notenblatt (12, 50) und knappe Texte; keine Symbolkästchen.
- **Eigenständig 9:** Die Note auf der Tempotreppe trägt Begrüßung, Pult, Metronom, Ladeanzeige und Bezahlseite. Im Haus einmalig.
- **Klarheit 8:** Nach dem Spielen (18, 24, p37) stehen vier Aktionen da. „Nochmal“ und „Start“ wirken beide wie „noch einmal spielen“; „Nochmal“ startet aber nicht, es legt nur das Tempo fest.
- **Handwerk 8:** Schattenreste in den Noten (31c), unscharfer Mini-Ausschnitt mit falschem Text und Leerraum (31d), Beschriftung klebt an den Knöpfen (15, 22, 31), halb verdeckter Knopf (p22b).

#### Aufgaben nach Wirkung

**Notenpult-D1 · 18-ueben-urteil-nach-stopp, 24, 28, p37, p40, p22b (auch dunkel)**
Stört: Urteil und Neustart konkurrieren; bei größter Schrift liegt „Start“ halb unter der Fußleiste.
Lösung: Solange „War es sauber?“ offen ist, nur zwei Knöpfe: links „Noch nicht“ (Fläche #F1F5FB, Unterzeile „bleibt bei Tempo 76“ bzw. „zurück auf Tempo 72“), rechts „Sauber“ (#2563EB, wie bisher). „Aufnehmen“ und „Start“ entfallen hier und kommen nach dem Urteil zurück (wie Bild 22). Frage 20 pt halbfett, 16 pt Abstand zu den Knöpfen. Wer nicht urteilen will: Tippen auf „Fertig“.
Abnahme: Auf allen Urteilsbildern genau zwei Knöpfe, kein „Start“, nichts angeschnitten.

**Notenpult-D2 · 31d-ueben-noten-nicht-erkannt, 31e**
Stört: Winzige, verwaschene Zeilen, darunter rund 230 pt leer. Der Text sagt „ganzes Blatt“, zu sehen sind zwei Zeilen.
Lösung: Originalfoto in voller Auflösung zeigen, 16 pt Seitenrand, Ecken 12 pt, füllt die Höhe zwischen Titel und Tempozeile; auf Takte 9–16 gerollt, mit zwei Fingern vergrößerbar. Darunter eine Zeile, 15 pt #5B6472: „Zeilen nicht sicher erkannt“, rechts Textknopf „Markieren“ #2563EB (öffnet Bild 38).
Abnahme: Notenköpfe scharf, Leerraum unter dem Foto höchstens 32 pt, Text passt zum Bild, „Markieren“ sichtbar.

**Notenpult-D3 · 31c-ueben-foto-mit-schatten**
Stört: Graue, hart abgeschnittene Schattenkeile mitten in zwei Zeilen; wirkt wie ein Darstellungsfehler.
Lösung: Helligkeit örtlich ausgleichen (Papier je Umgebung auf Weiß ziehen, Umgebung etwa zwei Notenlinien-Abstände), dann Papier #FFFFFF, Noten #1E293B. Bleibt danach ein grauer Fleck, für die Zeile das unbearbeitete Foto statt der freigestellten Fassung zeigen.
Abnahme: Beide Zeilen ohne graue Fläche; Köpfe, Hälse und Linien durchgehend lesbar, auch dunkel.

**Notenpult-D4 · 15-ueben-vor-dem-spielen, 22, 31, p02, p35, p60**
Stört: „Start 64 / Ziel 120“ steht nur etwa 3 pt über den Knöpfen, in 31 stößt der Hinweissatz an sie. Die Taktzahl 13 klebt am linken Bildrand.
Lösung: 16 pt Abstand zwischen Beschriftung bzw. Hinweis und Knöpfen; den Platz aus der Lücke zwischen Noten und Tempozeile nehmen, auf kleinem iPhone aus den Zeilenabständen der Noten. Hinweis in 31 auf „Danach sagst du, ob es sauber war.“ kürzen (eine Zeile). Notenblock links und rechts mindestens 12 pt vom Rand, Taktzahlen eingeschlossen.
Abnahme: Sichtbarer Weißraum von 16 pt über den Knöpfen; keine Taktzahl näher als 12 pt am Rand.

**Notenpult-D5 · 16-ueben-klickt-schlag-1, 22b, 27, p03, p23 (Markenzeichen)**
Stört nicht, ist aber die Chance: Die springende Note zählt unten, die Augen des Spielers sind oben in den Noten. Dort zeigt nur ein gleichförmiger Strich den Takt.
Lösung: Die Tempotreppe wandert ins Notenblatt. Der Strich unter dem laufenden Takt teilt sich in so viele Stufen wie Schläge (je 4 pt hoch, 4 pt Lücke, jede 3 pt höher als die vorige); gespielte Schläge #1E293B, aktueller #2563EB, kommende #D5DBE5. Auf der aktuellen Stufe sitzt eine kleine Note (Kopf 10 pt) und hüpft zum nächsten Schlag, am Taktende in den nächsten Takt. Die große Note unten entfällt dafür; dort bleiben Tempozahl und „Stopp“, der Gewinn geht an größere Noten. Ohne erkannte Zeilen bleibt die große Note. Bei reduzierter Bewegung wechselt nur die Farbe.
Abnahme: Auf 16, 27 und p03 genau eine blaue Note, direkt unter dem laufenden Takt, ohne Notenköpfe zu verdecken; Schlag 1 und 3 sind im Standbild unterscheidbar.

### Prüfer 2
Gesehen: Blatt, 45 Einzelbilder (klein, dunkel, größte Schrift, quer, lang, polnisch), Hausvergleich start-1/start-2.

| Leicht/modern | Menschlich | Eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

- **Leicht/modern 9:** weißer Grund, eine Akzentfarbe, ein Hauptknopf, kaum Kästen; dunkel ebenso ruhig (p01, p11).
- **Menschlich 9:** eigene Bildsprache, kurze Sätze, keine Symbolkästchen, keine Verläufe.
- **Eigenständig 9:** Note auf der Tempo-Treppe trägt Begrüßung, Pult, Üben, Metronom und Bezahlseite; im Haus hat das keine andere App.
- **Klarheit 9:** „Takte 9–16 üben“ und „War es sauber?“ mit Folge im Knopf sind sofort verständlich.
- **Handwerk 8:** Schattenkeile im Notenbild (31c), abgeschnittenes „Aufnah…“ (p23c), Taktzahl „13“ am Bildschirmrand (p35, 24), klebende Abstände (p35, 31).

#### Aufgaben nach Wirkung
**Notenpult-D1 · 31c-ueben-foto-mit-schatten**
Stört: Zwei harte graue Schattenkeile liegen auf den Noten, oben und unten gerade abgeschnitten; wirkt wie ein Bildfehler.
Lösung: Helligkeit je Notenzeile örtlich ausgleichen (Untergrund weichzeichnen, Bild dadurch teilen), danach Papier auf #FFFFFF, Noten auf #1E293B. Bleibt ein Rest, Zeilenränder oben und unten 12 pt weich auslaufen lassen.
Abnahme: Auf 31c kein Grau hinter Takt 11 und 15, alle Notenköpfe und Linien vollständig.

**Notenpult-D2 · p23c-gross-ueben-aufnahme-klickt**
Stört: „Aufnah…“ abgeschnitten; man sieht nicht, dass und wie lange aufgenommen wird (normal steht „Aufnahme 0:14“, Bild 30).
Lösung: Bei Bedienungshilfen-Schrift im linken Knopf nur blaues Quadrat 12 pt und „0:14“ in Knopfschrift, Ziffern gleich breit; Vorlesetext „Aufnahme läuft, beenden“.
Abnahme: p23c zeigt Quadrat und „0:14“ ohne Auslassungspunkte; „Stopp“ bleibt unverändert.

**Notenpult-D3 · p35/p37-klein, 24, p04-dunkel, p22-gross**
Stört: Noten laufen fast bis an den Rand, die „13“ berührt links die Bildschirmkante, während alles andere auf 24 pt steht.
Lösung: Notenfläche mit 12 pt Rand links und rechts; Taktzahl innerhalb dieser Fläche, linksbündig mit dem Zeilenanfang, 4 pt über der Zeile. Zeilen um höchstens 5 % verkleinern, nichts beschneiden.
Abnahme: „9“ und „13“ stehen mindestens 12 pt vom Rand, letzter Taktstrich rechts ebenso.

**Notenpult-D4 · p35-klein-ueben, 31-ueben-ohne-notenfoto, 31d**
Stört: „Start 64 / Ziel 120“ und der Hinweis „… sauber war.“ kleben mit etwa 3 pt an den Knöpfen; bei 31 ist darüber viel frei.
Lösung: Fester Abstand 16 pt zwischen Treppen-Beschriftung oder Hinweis und Knopfreihe. Platz auf dem kleinen iPhone: Notenfläche 12 pt niedriger; bei 31 Treppe 16 pt niedriger.
Abnahme: Auf p35, 31 und 31d klar sichtbare Luft (16 pt) über „Aufnehmen“ und „Start“.

**Notenpult-D5 · 31d-ueben-noten-nicht-erkannt**
Stört: Unscharfer, briefmarkengroßer Notenausschnitt, darunter rund 240 pt Leere; Text sagt „das ganze Blatt“, zu sehen sind nur zwei Zeilen, kein Ausweg angeboten.
Lösung: Ganzes Foto in voller Auflösung, Breite 100 % minus 2 × 24 pt, Höhe bis 16 pt über dem Tempo, senkrecht verschiebbar, Start bei Takt 9. Darunter eine Zeile: „Zeilen nicht sicher erkannt.“ (#5B6475) und Textknopf „Takte markieren“ (#2563EB), öffnet Bild 38.
Abnahme: Noten scharf, Fläche gefüllt, „Takte markieren“ sichtbar.

**Notenpult-D6 · Markenzeichen: p21-gross-pult, 51-stueck-fahrplan**
Stört: Die Treppe ist das Außergewöhnliche der App, fehlt aber bei größter Schrift ganz und im Fahrplan steht stattdessen eine reine Zahlentabelle.
Lösung: (a) p21: flache Treppe wie auf der Bezahlseite, 48 pt hoch, volle Breite, unter „Ziel 120“; „Heute geübt“ und „Auftritt“ dürfen unter den Knopf rollen. (b) 51: über der Tabelle eine Treppe, 96 pt hoch, eine Stufe je Woche, erreichte #1E293B, diese Woche #2563EB mit Note, kommende #D5DAE5; letzte Stufe trägt „5. Feb.“ in 13 pt. Tabelle bleibt.
Abnahme: p21 zeigt Note auf Stufe; 51 zeigt über der Tabelle die Wochen-Treppe bis zum Auftritt.

### Prüfer 3
Gesehen: über 60 Einzelbilder (Einstieg bis Bezahlseite, quer, dunkel, kleines iPhone, größte Schrift, lange Namen, Polnisch), dann Blatt, start-1/2. Bewegung und Ton sind auf Bildern nicht prüfbar.

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

- **leicht/modern 9:** weißer Grund, eine Akzentfarbe, ein Hauptknopf, Listen statt Karten.
- **menschlich 9:** echte Noten tragen das Bild, kurze Sätze, kein Symbol-Schmuck.
- **eigenständig 9:** Die Note auf der Tempo-Treppe ist Fortschritt, Metronom und Ladeanzeige zugleich; auf den Vergleichsblättern hat das keine andere App.
- **Klarheit 8:** Quer fehlt beim Spielen die Marke am laufenden Takt (27, 25d, p05, p39, p37c), hochkant ist sie da (17). Instrumentenwahl: Haken gesetzt, aber kein „Weiter“, nur „Überspringen“ (02, p20, p32).
- **Handwerk 8:** Graue Schattenkeile in den Noten (31c), Taktzahl „13“ klebt am Bildrand (15, p35), Texte sitzen direkt auf den Knöpfen (15, 31), unscharfe Noten mit falschem Hinweis (31d, 31e).

#### Aufgaben nach Wirkung
**Notenpult-D1 – Markenzeichen: Taktmarke auch quer** (27, 25d, p05, p39, p37c)
- Stört: Quer ist die Ansicht fürs Notenpult, doch gerade dort sieht man nicht, welcher Takt läuft.
- Lösung: Dieselbe Marke wie hochkant: Linie 4 pt, runde Enden, #2563EB (dunkel #7AA2FF), 6 pt unter der tiefsten Note des laufenden Takts, von Taktstrich zu Taktstrich. Beim Vorzähler #D5DAE3 unter dem ersten Takt. Sie springt auf Schlag 1 weiter. Bei Bedarf Zeilenabstand +8 pt. Nichts Weiteres einfärben. **Abnahme:** Auf allen fünf Bildern liegt genau eine Marke unter genau einem Takt; keine Note berührt sie.
**Notenpult-D2 – Instrumentenwahl ohne Rätsel** (02, p20, p32)
- Stört: „Klavier“ ist angehakt, der einzige sichtbare Weg vorwärts heißt „Überspringen“.
- Lösung: Beim ersten Öffnen kein Haken; Tippen setzt ihn und geht nach 0,25 s weiter. Kommt man mit gesetzter Wahl zurück, steht oben rechts „Weiter“ statt „Überspringen“ (gleiche Stelle, #2563EB). **Abnahme:** Nie Haken und „Überspringen“ auf demselben Bild.
**Notenpult-D3 – Schatten aus dem Notenfoto entfernen** (31c)
- Stört: Zwei graue Keile mit harten Kanten liegen über den Noten und sehen nach Bildfehler aus.
- Lösung: Helligkeit je Notenzeile örtlich ausgleichen (Untergrund in kleinen Feldern schätzen und herausrechnen), Papier auf #FFFFFF, dunkel auf den App-Grund. Bleibt ein Rest über 8 % Grau, die Zeile unbearbeitet als Foto zeigen. **Abnahme:** 31c zeigt gleichmäßig weißes Papier ohne Kante; alle Notenlinien laufen durch.
**Notenpult-D4 – Nicht erkannte Noten ehrlich und brauchbar** (31d, 31e)
- Stört: Der Text sagt „das ganze Blatt“, zu sehen sind zwei verpixelte Zeilen; darunter in 31d viel Leere und kein Ausweg.
- Lösung: Das ganze Originalfoto in voller Auflösung, hochkant in den Raum zwischen Titel und Tempo eingepasst (höchstens 360 pt hoch, Ecken 12 pt), mit zwei Fingern vergrößerbar. Darunter „Zeilen nicht sicher erkannt.“ (15 pt, #5B6472) und Textknopf „Takte markieren“ (#2563EB). Quer: Foto in Breite einpassen und rollen, Hinweis einzeilig. **Abnahme:** 31d zeigt eine vollständige, scharfe Seite, einen Satz, „Takte markieren“ und keine Leerfläche über 80 pt.
**Notenpult-D5 – Luft am Übe-Bildschirm** (15, 22, 31, p35)
- Stört: „13“ beginnt an der Bildkante; „Start 64 / Ziel 120“ und in 31 der Hinweissatz sitzen fast auf den Knöpfen.
- Lösung: Taktzahlen mindestens 12 pt vom Bildrand (Notenbild notfalls etwas kleiner). Zwischen Beschriftung und Knöpfen 12 pt; der Platz kommt aus der Lücke zwischen Noten und Tempo, klein aus 8 pt weniger Zeilenabstand. In 31 kürzen: „Einmal spielen, dann urteilen.“ **Abnahme:** „9“ und „13“ stehen frei; unter „Start 64“ und dem Hinweis sind 12 pt Weiß sichtbar.
**Notenpult-D6 – Urteil ohne zweites Rätsel** (18, 24, 28, p22b, p37, p40, p62)
- Stört: Neben „Nochmal / Sauber“ steht noch „Start“ (hochkant auch „Aufnehmen“); „Start“ und „Nochmal“ klingen nach derselben Handlung.
- Lösung: „Aufnehmen“ und „Start“ in diesem Zustand überall streichen, auch den angeschnittenen „Start“-Knopf in p22b. Dafür ein mittiger Textknopf „Ohne Urteil weiter“ (17 pt, #5B6472), der zum normalen Übe-Bildschirm zurückführt. **Abnahme:** Nach dem Stopp stehen nur die Frage, zwei Antworten und ein grauer Ausweg da.


# Notenpult – Funktionsprüfung Runde 6, 26.12. (dritte)
Programmstand `b66f1ce71` (Fotosatz `0c434d67b`) gegen `358fc47c7` · Pfade ab `Apps/Notenpult/Sources/`, V = `Views/`. Quelltext, Tests, Lauf und Fotos (Stichproben) gelesen. Zeilen-Erkennung, Mitlauf-Regel und Seiten mit dem echten Quelltext unter Linux auf 23 eigenen Blättern laufen lassen. Nichts bedient, nichts gehört.

**Urteil: BESTANDEN. Nichts Schweres, nichts Mittleres offen, 3 kleine Punkte.** M1, M2, K1, K2, K3 der letzten Prüfung sind behoben. Auflage bleibt: Der Proxy muss vor oder mit der App veröffentlicht sein, sonst läuft bei echten Stücken nichts mit (falsch läuft auch dann nichts).

## Klein
- **K1 Nach Änderungen von Hand kann ein Stück falsch mitlaufen.** Die Angabe „geht durch“ nimmt nur eine andere Taktart zurück (`Models.swift:269-275`). Neue Abschnittsgrenzen, eine neue Taktzahl (`:476-495`) und hinzugefügte Seiten (`PagePhotos.swift:47-54`) lassen sie stehen, und beim Abschnitt zählt nur die Anzahl der Takte, nicht welche es sind (`SheetStaves.swift:72-75`).
  Nachgerechnet: Abschnitte 1–7 und 8–15 statt 1–8 und 9–16. Der Ausschnitt zeigt weiter 9–16, das sind auch 8 Takte: Er läuft mit, einen Takt versetzt. Braucht zwei Änderungen; der Ausschnitt selbst stimmt dann sichtbar nicht, ein Tipp beendet das Mitlaufen. Zweiter Weg: Seite 2 mit „D. C.“ nachgetragen und die Taktzahl angepasst.
  · Lösung: Bei neuer Taktzahl oder neuen Seiten `isStraight = nil`; bei verschobenen Grenzen den Abschnitt nicht mitlaufen lassen, bis er neu markiert ist. Test dazu.
- **K2 Drehen beim Spielen beginnt vorn, wenn man selbst blättert.** Hochkant und quer merken sich ihre Stelle getrennt (V`PracticeView.swift:50-51`). Im Alltag leicht: Das iPhone steht beim Spielen meist fest, ein Abschnitt hat wenige Seiten, beim Mitlaufen stimmt die Stelle. Lästig nur beim Durchspielen langer Stücke, dann mehrere Tipps. · Lösung: beim Drehen den ersten sichtbaren Takt mitnehmen.
- **K3 Quer stimmt „Du blätterst mit einem Tipp“ auf der letzten Stelle nicht.** Dort tut der Tipp nichts (V`PracticeLandscape.swift:118-120`), hochkant geht es wieder vorn weiter (V`NoteRowsView.swift:86-89`). Wer einen längeren Abschnitt quer wiederholt, muss zurückwischen. Das war früher schon so, betrifft aber jetzt jedes Stück, das nicht mitläuft. · Lösung: im Abschnitt auch quer nach der letzten Stelle vorn weiter.

## Wann laufen die Noten mit?
Nur wenn alles zugleich gilt: Dienst sagt `straight`, Sicherheit „high“, keine Seite fehlt, alle Zeilen erkannt, gezählte Takte = erwartete Takte, kein Wiederholungszeichen gefunden, nicht selbst geblättert.

| Fall | läuft mit? | Beleg |
|---|---|---|
| Altes Stück, selbst angelegt, Feld fehlt oder „unknown“ | nein | Nachbau, Test |
| Feld sagt „geht durch“, Bild zeigt Wiederholung (Zeilenende, Mitte, Zeilenanfang, Klavier, klein, 1,5° schief, unscharf, blass) | nein, 8 von 8 erkannt | Nachbau |
| Dieselben Blätter ohne Zeichen | ja, kein Fehlalarm | Nachbau |
| Auftakt nicht mitgezählt | nein, ein Takt mehr im Bild | Nachbau (33 statt 32) |
| Auftakt mitgezählt, Volta, D. C., Taktwechsel, Mehrtaktpause | nur vom Dienst erkannt; sagt er „straight“, läuft es falsch | Anweisung nennt alle Fälle |
| Ein Takt; 200 Takte | ja; 50 Seiten, jeder Takt ganz zu sehen, 0,15 ms je Aufbau | Nachbau |

Restrisiko ist also eine falsche Antwort des Dienstes mit voller Sicherheit. Ein Tipp oder Wisch beendet das Mitlaufen bis „Stopp“, das begrenzt den Schaden. An echten Noten mit Volta und D. C. ist das Feld noch nicht erprobt: vor der Einreichung etwa 20 Blätter durchlaufen lassen.

## Besonders geprüft, ohne Befund
- **Üben ohne Mitlaufen:** gut bedienbar. Tipp und Wisch gehen, die nächste Seite beginnt hochkant mit der letzten Reihe der vorigen, darunter steht „1/2 · Du blätterst mit einem Tipp“ (17b, 27b, 25f). Die App sagt ehrlich, wer blättert, nicht warum; falsch ist daran nichts.
- **Alt und neu gemischt:** Alte App liest das neue Feld nicht, alle alten Felder sind gleich. Neue App bekommt vom alten Dienst kein Feld: „unknown“, blättert von Hand. Alte gespeicherte Stücke bleiben lesbar (Feld freiwillig). Alle fünf Proxy-Tests des Rezepts hier grün; acht andere Dateien starten hier nur nicht, weil ein Paket fehlt, im CI-Lauf grün.
- **Laufender Takt ganz sichtbar:** auf keinem der 23 Blätter ein verdeckter Takt, auch Klavier mit geteilten Takten und drei Systemen. Preis: Klavier mit zwei breiten Takten und Trio schrumpfen auf dem kleinen iPhone auf 6,6 bis 7 Punkte Linienabstand.
- **Nach dem Spielen:** Aufnehmen, „Start“, Tempo und Werkzeuge sind weg, bis man antwortet oder „Ohne Urteil weiter“ tippt; dann ist alles wieder da. „Fertig“ und Abschnittswahl bleiben. Läuft eine Aufnahme, steht hochkant erst ihr Ende-Knopf, danach „Ohne Urteil weiter“. Kein Verlust, ein Tipp mehr.
- **Foto-Ursache:** traf echte Nutzer nicht. Beide Wege hängen an Startargumenten (V`PracticeView.swift:917-922`, V`RootView.swift:211-263`); sonst wird im Hintergrund gerechnet und danach angezeigt. Behoben, Foto 12 zeigt das Ergebnis.
- **Gelockerter Test:** 8,6 statt 9 Punkte nur unter 380 Breite, 4 % kleiner, dafür Rand und zwei Takte je Reihe. Vertretbar. Der geänderte `testRowsMoveWithTheBar` prüft dasselbe an der neuen Berechnung, nicht schwächer.
- **Funktionsliste, selbst gezogen:** alles verdrahtet. „Start“ neben der offenen Frage entfiel gewollt. Neu: „Ohne Urteil weiter“, „Takte markieren“, ganzes Foto rollt und lässt sich vergrößern. Kein Inhalt hängt daran, dass eine Bewegung läuft.

## Tests und Lauf
157 → 172 Tests, alle alten Namen da, 15 neu in `MitlaufenTests.swift`. Lauf 51950331863 selbst gelesen: grün, 172 Tests, 0 Fehler; App-Ordner `4b17ac169`, Packages `c7631cc2e` und Proxy `f13e881f5` gleich dem Programmstand. „Kern-Tests“ übersprungen, Kern unverändert. `check_strings.py`: „Übersetzungen OK“.

**Nur am iPhone:** Tipp und Wisch beim Klicken, Gleichlauf mit Bluetooth, echte Notenfotos, neue Angabe an echten Blättern, Drehen, Anruf, VoiceOver.

## Design Runde 6 (Mittel 9/9/9/9/8)

### Prüfer 1
Gesehen: Blatt plus 38 Einzelbilder (hell, dunkel, klein, größte Schrift, quer, Polnisch). Bewegung nur aus Standbildern beurteilt.

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

- Leicht 9: weißer Grund, eine Akzentfarbe, Linien statt Karten, eine große Zahl, ein Hauptknopf (04-pult).
- Menschlich 9: eigene Zeichnung und knappe Sprache, keine Symbolkästchen (01, 18).
- Eigenständig 9: Die Note auf der Tempo-Treppe ist Fortschritt, Metronom und Ladeanzeige zugleich (01, 04, 09, 39). Kein anderes Haus-Blatt hat das.
- Klarheit 9: „Takte 9–16 üben“, „Start“, „War es sauber?“ sind sofort verständlich. Nebensachen siehe D2 und D3.
- Handwerk 8: Auf dem kleinen iPhone sticht der Notenhals in den Titel der Bezahlseite (p45). Beim Hüpfen liegt er auf der Tempozahl (22b).

#### Aufgaben nach Wirkung (Maße in pt)
**Notenpult-D1 – p45-klein-bezahlseite.** Der blaue Notenhals berührt das „V“ von „NotaVolta Plus“, das wirkt wie ein Fehler.
Lösung: Zeichenfläche der Treppe mindestens so hoch wie höchste Notenlage samt Hals und Sprung; 12 Abstand unter der Titelzeile. Bei wenig Höhe Note auf 70 % verkleinern und die drei Vorteilszeilen auf 24 Zeilenhöhe setzen. Note immer auf einer Stufe ruhend, nicht schwebend, abbilden.
Abnahme: p45 zeigt zwischen Titel und Hals mindestens 12 Weiß; beide Preise und der Knopf bleiben ohne Rollen sichtbar.

**Notenpult-D2 – 31d-ueben-noten-nicht-erkannt, 31f (klickt).** Das ganze schiefe Blatt steht klein in einem graubraunen Kasten. Beim Spielen sieht man nicht, wo Takte 9–16 sind; Noten sind vom Pult aus zu klein.
Lösung: Blattkanten erkennen, geraderücken, Tischfläche abschneiden. Gelingt das nicht: Foto randlos auf Weiß #FFFFFF statt im Kasten, mit zwei Fingern vergrößerbar, Ausschnitt bleibt beim Start erhalten. „Takte markieren“ als Knopf, 44 hoch, Fläche #F1F5FB, Schrift #2563EB, direkt unter dem Foto.
Abnahme: 31d und 31f zeigen denselben Ausschnitt, kein graubrauner Rand, Notenzeilen füllen die Breite.

**Notenpult-D3 – 21-ueben-nach-zweitem-nochmal, p40-klein-quer-urteil.** „76 ↺ 76 ↺“ ist ein Rätsel; dazu klein und grau.
Lösung: ausschreiben, nur der letzte Stand: „Zuletzt: 76, zweimal nochmal“ bzw. „Zuletzt: 76 sauber“, 15, #556070, gleiche Zeile wie bisher. Im Querformat ganz weglassen.
Abnahme: kein Pfeilzeichen mehr neben einer Zahl; p40 zeigt neben der Tempozahl nur Frage, zwei Antworten und „Ohne Urteil weiter“.

**Notenpult-D4 – 22b-ueben-note-huepft, 15-ueben-vor-dem-spielen.** Im Sprung verdeckt der Hals die „80“; schon in Ruhe endet er unmittelbar unter der „76“.
Lösung: Zahlenzeile und Treppe um 12 weiter trennen (Platz: Abstand über der Zahlenzeile kürzen). Sprunghöhe höchstens 10, damit der Hals nie in die Zahl reicht.
Abnahme: Auf dem höchsten Sprungbild sind Zahl und Note mindestens 4 getrennt, auch auf dem kleinen iPhone (p35).

**Notenpult-D5 – 31b-ueben-ohne-notenfoto-klickt.** Ohne Foto bleibt der Übe-Bildschirm fast leer: kleine Note in der Mitte, viel tote Fläche.
Lösung: Schlagfläche auf volle Breite (Rand 26), Note 180 hoch, Schlagziffern 22. Tempo „76“ darüber, 88 groß, linksbündig; darunter „Schläge/Min.“ 17. Gruppe mittig zwischen Titel und Stopp.
Abnahme: Die vier Schläge reichen von Rand zu Rand und sind aus 1,5 m lesbar.

**Notenpult-D6 – Markenzeichen: 51-stueck-fahrplan.** Der Weg zum Auftritt ist eine reine Zahlentabelle, die schwächste Stelle für das Alleinstellungsmerkmal der App.
Lösung: Über der Tabelle die Tempo-Treppe als Weg zum Auftritt, 150 hoch, volle Breite: je Woche eine Stufe, die Höhe zeigt das Wochenziel des gewählten Abschnitts. Erreicht #1E293B, diese Woche #2563EB mit Note, kommend #D5DBE5; an der letzten Stufe „5. Feb.“ in 15. Abschnitt per Tipp auf den Spaltenkopf wechseln. Tabelle zeigt zunächst nur diese und die nächste Woche, darunter „Alle Wochen“. Keine weiteren Farben, kein Kasten.
Abnahme: Auf dem Bild erkennt man ohne Lesen der Tabelle, wo man steht und wie viele Stufen bis zum Auftritt fehlen.

### Prüfer 2
Gesehen: Blatt, 56 Einzelbilder (hell, dunkel, klein, größte Schrift, quer, FR, PL), Hausvergleich start-1/start-2.

| Leicht/modern | Menschlich | Eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

- **Leicht 9:** weißer Grund, eine Farbe, eine große Zahl, ein Hauptknopf; Listen mit Linien statt Karten.
- **Menschlich 9:** echte Notenzeilen, Klammern am Notenblatt (12, p11), knappe Sprache. Kein KI-Standard.
- **Eigenständig 9:** Die Note auf der Tempo-Treppe trägt Begrüßung, Pult, Üben, Metronom und Bezahlseite; keine andere App des Hauses sieht so aus.
- **Klarheit 9:** „Takte 9–16 üben“, „Start“, „War es sauber?“ versteht man sofort. Rest: Kürzel „76 ↺“ (D2).
- **Handwerk 8:** Mangel: Auf p45-klein-bezahlseite stößt der Notenhals an den Titel „NotaVolta Plus“. Dazu D3 und D4.

#### Aufgaben nach Wirkung
**Notenpult-D1** · p45-klein-bezahlseite · Der blaue Notenhals berührt den Titel zwischen „a“ und „V“, wirkt wie ein Fehler, und das auf der Kaufseite.
Lösung: zwischen Titel-Unterkante und Hals-Spitze mindestens 12 pt; Hals auf kleinem iPhone 26 statt etwa 37 pt; den Rest durch 4 pt engere Abstände zwischen den drei Vorteilszeilen holen. Sonst nichts ändern.
Abnahme: sichtbarer weißer Streifen zwischen Titel und Note; beide Preise, Links und Knopf weiter ohne Rollen sichtbar.

**Notenpult-D2** · 21-ueben-nach-zweitem-nochmal, 22-ueben-nach-sauber, p40-klein-quer-urteil, p56-franzoesisch-quer-urteil · „76 ↺ 76 ↺“ und „76 ✓“ erklärt sich nicht; das Zeichen liest sich als Knopf „Zurücksetzen“ und steht quer direkt neben der Frage.
Lösung: Kürzel überall entfernen. Der Stand steht schon oben als Satz („Etwas langsamer: weiter mit Tempo 72.“). „Ohne Metronom“ bleibt dann immer mittig wie auf Bild 15. Quer steht über den Knöpfen nur „War es sauber?“, mittig über beiden.
Abnahme: kein „↺“ und keine Zahl mit Haken mehr; „Ohne Metronom“ auf 15, 21 und 22 an derselben Stelle.

**Notenpult-D3** · p21-gross-pult, p22-gross-ueben · Bei größter Schrift fehlt die Treppe ganz; der Fortschritt zum Ziel und das Gesicht der App verschwinden.
Lösung: flache Treppe wie auf p19-gross-begruessung, 56 pt hoch, volle Breite, unter „Ziel 120“ (Pult) und unter „Schläge/Min.“ (Üben); erledigt #1E293B, jetzt #2563EB, offen #D5DAE3. Auf dem Pult dafür „Heute geübt“ und „Auftritt“ unter den festen Knopf rollen lassen.
Abnahme: Note auf Stufe 4 auf beiden Bildern sichtbar, Hauptknopf weiter fest unten, nichts überlappt.

**Notenpult-D4** · p03c-dunkel-noten-nicht-erkannt · Das unbearbeitete Foto leuchtet als große helle Fläche mitten im dunklen Bild; alle anderen Noten sind dunkel umgesetzt (p03).
Lösung: im dunklen Aussehen das Foto entfärben und mit Schwarz #000000, 35 % Deckkraft, überlegen; Noten bleiben lesbar. Beim Antippen in voller Helligkeit zeigen.
Abnahme: Papier auf p03c erscheint mittelgrau, die Zahl 76 ist das Hellste auf dem Bild, Notenköpfe klar erkennbar.

**Notenpult-D5 (Markenzeichen)** · 06-pult-alles-sauber, 24-ueben-urteil-im-ziel · Der schönste Moment, das erreichte Ziel, sieht fast aus wie jeder andere Stand.
Lösung: „Die Treppe wird zur Melodie“: Auf 06 trägt jede der 13 Stufen eine kleine Note (Kopf 9 × 7 pt, Hals 22 pt, #1E293B), nur die oberste ist groß und blau #2563EB wie bisher. Beim ersten Öffnen erscheinen sie von links nach rechts, je 80 ms, bei „Bewegung reduzieren“ sofort. Kein Konfetti, kein neuer Text, keine neue Farbe.
Abnahme: Auf 06 steht eine aufsteigende Tonleiter statt nackter Striche; auf 04 bleiben die Striche unverändert.

### Prüfer 3
Gesehen: 67 Einzelbilder (Einstieg, Foto, Ergebnis, Pult, Üben, quer, Werkzeuge, Stücke, Tagebuch, Bezahlseite, Profil; hell, dunkel, klein, größte Schrift, Französisch, Polnisch), danach das Blatt. Standbilder: Bewegung nur aus Einzelmomenten beurteilt.

| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

- **Leicht/modern 9:** Weißer Grund, eine Zahl, eine Treppe, ein Hauptknopf (04-pult). Dunkel gleich ruhig (p01, p11).
- **Menschlich 9:** Keine Kartenstapel, keine Symbolkästchen, knappe Sprache („War es sauber?“). Echte Noten sind das Bild der App.
- **Eigenständig 9:** Die blaue Note auf der Tempotreppe ist Logo, Fortschritt, Metronom und Lesefortschritt zugleich. Keine andere App des Hauses sieht so aus.
- **Klarheit 8:** 01-begruessung sagt nirgends, dass man Noten fotografiert. In 07-pult-leer heißt der Knopf „Neues Stück“ statt Foto; die Kamera kommt erst nach einer Zwischenwahl (08).
- **Handwerk 8:** Die springende Note läuft durch Text: p45-klein-bezahlseite (Hals im Titel „NotaVolta“), 22b (Note über der „80“). In 31d liegt das Foto schief, mit fremden Takten und ohne Hinweis auf 9–16.

#### Aufgaben nach Wirkung

**Notenpult-D1 · 01-begruessung, p19 (Markenzeichen)** – Die Kernleistung „Foto wird Übeplan“ fehlt; das Bild könnte auch zu einem Metronom gehören.
Lösung: Die Stufen entstehen aus einem echten Notenblatt. Links unten zwei Notenzeilen aus der Etüde (Breite 150 pt, Farbe #1E293B, ohne Rahmen und Schatten); ihre untere Linie geht in die erste Stufe über. Die blaue Note #2563EB steht auf Stufe 4, danach Stufen in #D5DBE5. Titel „Noten fotografieren, Stufe für Stufe üben“ (30 pt, höchstens 2 Zeilen), darunter nur „Für jedes Instrument und für Gesang.“ (17 pt). Bei größter Schrift Notenzeilen weglassen, Titel bleibt.
Abnahme: Im Bild sind Notenzeilen und Treppe eine durchgehende Linie; das Wort „fotografieren“ steht im Titel.

**Notenpult-D2 · 07-pult-leer** – Text fordert zum Fotografieren auf, der Knopf sagt etwas anderes.
Lösung: Hauptknopf „Noten fotografieren“ (58 pt hoch, #2563EB, Kamerasymbol 18 pt links) öffnet direkt die Kamera. Darunter Textknopf „Ohne Foto anlegen“ (17 pt, #2563EB, Tippfläche 44 pt). Unterzeile kürzen auf „Fotografiere die Noten, die du gerade übst.“; Treppe dafür 50 pt niedriger. Note so setzen, dass der Kopf am linken Rand der Knöpfe beginnt (heute ragt er rund 3 pt hinaus). Das Blatt 08 bleibt nur für „Neues Stück“ unter Stücke.
Abnahme: Beide Wege stehen ohne Zwischenblatt auf dem leeren Pult.

**Notenpult-D3 · p45-klein-bezahlseite, 22b-ueben-note-huepft** – Die Note springt in Titel und Tempozahl.
Lösung: Sprunghöhe begrenzen: Halsspitze bleibt immer mindestens 6 pt unter der Unterkante des Textes darüber. Auf niedriger Treppe (Üben, kleine Bezahlseite) springt die Note höchstens 8 pt und wandert dabei seitlich; Halslänge während des Sprungs 24 pt. Reicht der Platz nicht, gleitet sie ohne Sprung.
Abnahme: Neues Bild am höchsten Punkt des Sprungs: zwischen Hals und „NotaVolta Plus“ bzw. „80“ ist weißer Raum sichtbar.

**Notenpult-D4 · 31d, 31e, p03c, p36b (Zeilen nicht erkannt)** – Titel sagt Takte 9–16, das Foto zeigt schräg alles von Zeile 5 bis Schluss; der rettende Schritt ist eine kleine Textzeile.
Lösung: Foto an der Blattkante gerade drehen, Tischfläche abschneiden, auf Blattbreite zoomen. Darunter eine Zeile „Wo sind Takte 9–16?“ (17 pt, #1E293B) mit Knopf „Markieren“ rechts (44 pt hoch, Fläche #EAF1FE, Schrift #2563EB). Dunkel: Foto auf 85 % Helligkeit.
Abnahme: Keine Tischfläche mehr, Notenlinien waagerecht, „Markieren“ als Knopf erkennbar.

**Notenpult-D5 · p35, p62 (kleines iPhone, Üben)** – Von vier Notenzeilen fehlt die letzte; nur zwei kleine Punkte verraten es.
Lösung: Vor dem Start alle vier Zeilen zeigen: Zeilenabstand um rund 12 pt verringern, Notenbreite auf 92 %, „Ohne Metronom“ in die Zeile von „Schläge/Min.“ rechts. Passt es trotzdem nicht, statt Punkten „Zeile 1–3 von 4 ›“ (15 pt, #2563EB).
Abnahme: p35 zeigt Takte 9–16 vollständig oder nennt die fehlende Zeile in Worten.

# Notenpult – Lauf 7, 27.12., Funktion
Programmstand `0b2cc0a80` gegen `b66f1ce71` (Lauf 6) · Pfade ab `Apps/Notenpult/Sources/`, V = `Views/`. Quelltext, Tests, beide Läufe und Fotos gelesen. `Models.swift` und die Ausschnitt-Erkennung (`SheetCut`, `PrintMap`) mit dem echten Quelltext unter Linux laufen lassen (nur die Bildfilter von Apple nachgebaut). Nichts am iPhone bedient, nichts gehört. Ohne Design-Noten.

**Urteil: NICHT BESTANDEN. K1, K2, K3 sind behoben, aber die Lösung zu K1 bringt einen neuen Absturz mit (N1, mittel).** Dazu ein kleiner Punkt (N2). Auflage bleibt: KI-Dienst mit dem Feld `bar_flow` vor oder mit der App veröffentlichen, vorher etwa 20 echte Blätter.

## Neue Mängel
- **N1 (mittel) Absturz beim Verbinden von Abschnitten.** `Models.swift:494-495`: Stoßen zwei Ausschnitte beim Verbinden nicht aneinander, wird `areaBars = []` gespeichert. Beim nächsten Verbinden mit diesem Abschnitt liest `first[1]` (oder `second[0]`) aus der leeren Liste: Die App stürzt ab.
  Ablauf A: Abschnitt 1–8 teilen, für die neue Hälfte 5–8 „Takte markieren“, beide wieder verbinden, danach noch einmal „mit dem nächsten verbinden“.
  Ablauf B: Ende von Abschnitt 1 auf Takt 6 stellen, Abschnitt 2 neu markieren, verbinden, noch einmal verbinden.
  Voraussetzung: Die Ausschnitte liegen auf derselben Seite (bei einem Blatt immer). Beide Abläufe mit dem echten Quelltext nachgestellt: „Index out of range“, auch nach Sichern und Neuladen. Der Stand von Lauf 6 verbindet in Ablauf A ohne Absturz. Verloren gehen die ungesicherten Änderungen im Blatt „Stück ändern“; das gesicherte Stück bleibt, der Absturz kommt aber bei jedem Versuch wieder, bis der Abschnitt neu markiert ist.
  Nebenfolge: Nach Ablauf A zeigt der Ausschnitt wieder genau 1–8, läuft aber nicht mehr mit, weil 1–8 und 5–8 als „nicht aneinander“ gelten.
  · Lösung: nie eine leere Liste lesen. Die gezeigten Takte als eigenen Typ mit „unbekannt“ führen oder vor dem Zugriff auf genau zwei Werte prüfen; unbekannt bleibt unbekannt. Bereits gespeicherte leere Listen müssen lesbar bleiben. Überlappen sich die Bereiche oder stoßen sie aneinander, gilt der kleinste Anfang bis zum größten Ende.
  · Test: A und B wie oben, jeweils mit Sichern und Laden vor dem zweiten Verbinden, dazu die leere Liste im zweiten statt im ersten Abschnitt. Erwartet: kein Absturz; nach dem ersten Verbinden in A läuft 1–8 wieder mit; in B ebenso 1–16, denn 1–8 und 7–16 ergeben zusammen 1–16. Fehlt dazwischen ein Takt, läuft es nicht mit. `testSplitAndMergedSectionsKnowWhatTheyShow` verbindet nur einmal und findet den Fehler nicht.
- **N2 (klein) Leere Notenfläche ohne Hinweis, solange das Blatt gerechnet wird.** Bei nicht erkannten Zeilen zeigt das Hochformat erst dann etwas, wenn alle Blätter fertig sind (V`PracticeView.swift:186`): bis dahin weder Foto noch „Zeilen nicht sicher erkannt“ noch „Takte markieren“. In Lauf 6 stand das Foto sofort da. Dauer am iPhone nicht gemessen. Dauerhaft leer bleibt es bei „Ganz durchspielen“, wenn eine Bilddatei fehlt: `pagePhotos` überspringt sie, `loadSheets` zählt trotzdem ab Seite 0 (V`PracticeView.swift:925`, `PlainSheet.swift:45`). Das ist ein seltener Fall.
  · Lösung: bis zum Ergebnis das Foto mit Satz und Knopf zeigen; fehlende Dateien überspringen. · Test: drei Seiten, Datei der ersten gelöscht: Die zwei übrigen sind zu sehen.

## Punkte aus Lauf 6
| Punkt | Ergebnis | Beleg |
|---|---|---|
| K1 falsches Mitlaufen nach Änderungen | **bestanden** (Folgefehler N1) | Abschnitte 1–7 und 8–15: läuft nicht mit (`Models.swift:280`, `:193-198`); neue Taktzahl und neue Seite nehmen „geht durch“ zurück (`:525`, `PagePhotos.swift:54`). `testMovedSectionDoesNotFollowUntilItIsMarkedAgain`, `testNewBarsAndPagesTakeTheStatementBack` grün. Alte Stücke ohne die Angabe bleiben lesbar. |
| K2 Drehen beginnt vorn | **bestanden** | Der erste sichtbare Takt geht mit (`NoteRows.swift:227-244`, V`PracticeView.swift:109`), auch hin und zurück und bei „Ganz durchspielen“. `testTurningThePhoneKeepsTheBar` grün, Melodie und Klavier, zwei Größen. Echtes Drehen nur am iPhone. |
| K3 quer nach der letzten Stelle | **bestanden** | Es geht vorn weiter (V`PracticeLandscape.swift:118-124`); ein Wisch zurück auf der ersten Stelle bleibt dort. `testLandscapeStartsAgainAfterTheLastLines` prüft nur die Rechnung, die Verdrahtung ist im Quelltext gelesen. |
| Handwerk | **umgesetzt**, ohne Note | Note bleibt unter dem Text (p36d), „Zeile 1–3 von 4“ (p35), Urteil ohne Zeichen (20b), leeres Pult mit Kamera (07). |

## Besonders geprüft
| Bereich | Ergebnis | Beleg |
|---|---|---|
| Schiefes Blatt, Ausschnitt | bestanden | 28 eigene Bilder: 0 bis 14 Grad, heller Tisch, Holz, Trapez, Schatten, Spiegelung, blasse letzte Zeile, Korn. 20-mal gerade geschnitten, Winkel auf 0,1 Grad, nie eine Notenzeile, Überschrift oder Seitenzahl verloren; 8-mal bleibt das ganze Foto. Einzige Lücke: Bleistift ganz am Rand mit nur 15 % Schwärze fällt weg, ab 20 % bleibt er. Das Foto steht weiter unter „Blatt“. |
| Noten nicht erkannt | bestanden, außer N2 | 31d, 31e, 31f, p03c, p22c, p36b (27.12.): gerade, ohne Tisch, beginnt bei Takt 9, Satz und „Takte markieren“ da. Beim Start bleibt derselbe Ausschnitt (`testRollKeepsItsPlaceOnStart`). |
| Selbst blättern | bestanden | p36c, 27b, 25f; ein Tipp auf „Zeile 1–3 von 4“ zeigt den Rest. |
| Metronom | bestanden | Takt und Ton unverändert; in `Metronome.swift` nur eine Zeile für Fotos (Debug). Geändert ist nur die Sprunghöhe der Note. |
| Eigenes Foto zeigt nie ein Beispielergebnis | bestanden | Aufnahme und Auswertung seit Lauf 6 nicht geändert; das vorbereitete Beispiel steht nur im Debug-Teil (V`SheetResultView.swift:70-77`, `:94-106`). |
| Verlorene Funktionen | keine ungewollten | Die Reihe „76 ✓ 80 ↺“ entfiel gewollt; ein zählendes „Nochmal“ steht als Satz da. Das leere Pult führt direkt zu Kamera oder „Ohne Foto anlegen“, dieselben zwei Wege wie vorher, mit derselben Gratis-Grenze (V`RootView.swift:187-193`). |

## Tests und Läufe
CI 52031339412 selbst gelesen: grün, **188 Tests, 0 Fehler** (172 alte Namen alle da, 16 neu in `FeinschliffTests.swift`), Proxy 97 von 97, „Übersetzungen OK“. „Kern-Tests“ übersprungen, Kern unverändert. App-Ordner `922ba4e1f`, Packages `c7631cc2e` und Proxy `f13e881f5` sind auf Prüfstand `6240ad86c` und Zweigkopf `0b2cc0a80` gleich.
Fotolauf 52031338402: grün, 8 Fotos. 31d war beim ersten Versuch leer („App läuft, Ansicht bleibt leer“, Rechenlast 0), nach frischem Start gefüllt; im vorigen Fotolauf traf das p34. Das sieht nach dem Simulator aus, bewiesen ist es nicht.
**Achtung Fotos:** Auf `claude/pruef-notenpult` und am Zweigkopf sind nur diese 8 Fotos neu, 155 stammen noch aus Lauf 6 (Foto 07 zeigt dort noch „Neues Stück“). Der volle Satz zu Lauf 7 (169 Fotos, Programmstand `4fa022f03`, bis auf den Rand des Ausschnitts gleich) liegt nur auf dem überschriebenen Commit `87965d40f`; 07, 20b, 25d, 25e, 25f, 27b, 29, 31c, 38, p21b, p22, p23 und p35 habe ich dort angesehen. Vor der Design-Prüfung diesen Satz übernehmen.

**Nur am iPhone:** echtes Drehen beim Spielen, Rollen und Vergrößern mit den Fingern, Dauer bis zum fertigen Blatt (N2), Ton und Gleichlauf mit Bluetooth, echte Notenfotos, VoiceOver.

# Notenpult – Lauf 8, 27.12., Funktion
Programmstand `01e8b58aa` gegen `0b2cc0a80` (Lauf 7) · Pfade ab `Apps/Notenpult/Sources/`, V = `Views/`. Alle Änderungen, die Tests und das CI-Protokoll gelesen; `Models.swift` mit dem echten Quelltext unter Linux laufen lassen. Nichts am iPhone bedient, nichts gehört. Ohne Design-Noten.

**Urteil: BESTANDEN. N1 und N2 sind behoben, nichts Schweres, nichts Mittleres, 4 kleine Punkte.** Auflage bleibt: KI-Dienst mit dem Feld `bar_flow` vor oder mit der App veröffentlichen, vorher etwa 20 echte Blätter. Die Fotos liefen bei Abschluss noch (siehe unten).

## Punkte aus Lauf 7
| Punkt | Ergebnis | Beleg |
|---|---|---|
| N1 Absturz beim Verbinden | **bestanden** | Die Liste wird nur noch geprüft gelesen (`Models.swift:188-192`), leere und kaputte bleiben „unbekannt“ (`:209-218`). Eigener Dauerversuch: 40.000 Stücke, 1,2 Mio. zufällige Schritte auf den Wegen der App (teilen, verbinden, Ende verschieben, markieren, Markierung weg, Taktzahl ändern, zurück zum vorigen Stand, sichern und laden), erster und letzter Abschnitt bevorzugt: kein Absturz, und nie gilt ein Ausschnitt als passend, der andere Takte zeigt. Gegenprobe: Derselbe Versuch stürzt mit dem Stand von Lauf 7 in `mergeWithNext` ab. |
| N1 Nebenfolge: 1–8 läuft nach dem Verbinden nicht mehr mit | **bestanden** | Überlappende und angrenzende Ausschnitte zählen zusammen (`:213-214`); fehlt ein Takt, läuft nichts mit. `testSplitMarkedAndJoinedTwice`, `testMovedMarkedAndJoinedTwice`, `testMissingBarStaysUnknownAndNeverCrashes` |
| N1 bei laufender Übung | **nicht möglich** | Aus dem Üben führt kein Weg zu „Stück ändern“; verbinden kann man erst nach „Fertig“, und das beendet Klick und Aufnahme (V`PracticeView.swift:1039-1050`). |
| N2 leere Fläche beim Rechnen | **bestanden im Quelltext** | Ein Abschnitt zeigt sofort das Foto mit Satz und „Takte markieren“ (V`PracticeView.swift:188-192`, `:917`), „Ganz durchspielen“ erst ein Ladezeichen, dann das Foto (`:193`, `:928-936`). Geprüft ist die Auswahl (`testRemainingPagesAreShown`), nicht die Ansicht selbst. |
| N2 fehlende Bilddatei | **bestanden** | Die Seitennummer geht überall mit (`PagePhotos.swift:96-98`): Üben, Stück, Liste, Blatt ansehen, tauschen, entfernen, markieren. `testRemainingPagesAreShown`, `testNewPageTakesThePlaceOfTheMissingOne`, `testUnsavedPageTakesItsAreasAlong` |

## Neue Mängel, alle klein
- **K1 Umschließt ein Abschnitt den nächsten, gehen beim Verbinden Takte verloren.** Der neue Schutz (`Models.swift:522`) greift nur beim direkten Aufruf. Die App sichert vorher das Blatt des Abschnitts (V`PieceEditor.swift:248-249`), und das kürzt ihn (`Models.swift:540`). Nachgerechnet: 1–8 und 5–6 ergeben in der App 1–6, im Test 1–8; Takt 7 und 8 gehören danach zu keinem Abschnitt. Schon Umbenennen und „Sichern“ kürzt auf 1–5. War in Lauf 7 genauso; nur möglich, wenn der KI-Dienst solche Abschnitte liefert.
  · Lösung: das Ende nur setzen, wenn der Nutzer es geändert hat; besser schon in `Piece.from` Überschneidungen auflösen. · Test: `testOverlappingSectionsKeepTheirBars` um den Weg der App ergänzen (`setEnd` mit unverändertem Ende, dann `mergeWithNext`); erwartet 1–8.
- **K2 Hat der erste Abschnitt keinen Ausschnitt, geht der des zweiten beim Verbinden verloren** (`Models.swift:210`). Ablauf: 1–8 teilen, 5–8 nicht markieren, mit 9–16 verbinden: 5–16 hat keine Noten mehr, obwohl 9–16 markiert war. Falsch läuft nichts mit. War schon vorher so.
  · Lösung: den vorhandenen Ausschnitt mit seinen Takten übernehmen (`areaBars` = 9–16). · Test: genau dieser Ablauf; Ausschnitt da, `showsItsBars` falsch.
- **K3 „Früher gegen heute“ kann nach dem Verbinden verschiedene Stellen vergleichen.** Aufnahmen wandern jetzt mit (`PieceStore.swift:145-151`), das ist richtig, aber an der Aufnahme steht nicht, welche Takte sie enthält. Der Vergleich nimmt die älteste und die neueste (V`TakesView.swift`, `TakePair`): etwa 1–8 gegen 9–16.
  · Lösung: die Takte an der Aufnahme merken (freiwilliges Feld), in der Zeile nennen und nur gleiche Takte vergleichen. · Test: zwei Abschnitte mit je einer Aufnahme verbinden; kein Vergleich, beide Aufnahmen da.
- **K4 Ein Foto kann liegen bleiben.** Räumt „Seite hinzufügen“ eine Seite mit fehlender Datei weg (`PagePhotos.swift:52-54`), bleibt ihr Foto vor dem Richten (`…-original.jpg`) im Ordner und geht auch beim Löschen des Stücks nicht mit, erst bei „Alle Daten löschen“. Sehr selten.
  · Lösung: dort zusätzlich `removeFiles(name)`. · Test: Datei der ersten Seite löschen, ihr Original stehen lassen, Seite hinzufügen, Stück löschen; der Ordner ist leer.

## Besonders geprüft
| Bereich | Ergebnis | Beleg |
|---|---|---|
| Ändern, während das Blatt gerichtet wird | bestanden | Vorher galt die neue Lage auch nach geänderten Grenzen als passend. Jetzt `takeAreas` (`Models.swift:441-449`): 20.000 zufällige Änderungen vor dem Richten, kein falscher Ausschnitt; `testStraightenedAreasKnowTheirBars`. |
| Wechsel vom Foto zum fertigen Blatt | bestanden | Nur einmal und nur, wenn nicht selbst gerollt oder vergrößert wurde (V`PracticeView.swift:956`); ein späteres Ergebnis nach Abschnittswechsel gilt nicht. Wer gleich „Start“ tippt, sieht den Wechsel beim Spielen. Wer gerollt hat, behält das Foto, bis die Noten neu geladen werden. |
| Aufnahmen beim Verbinden und Kürzen | bestanden, außer K3 | `testTakesFollowTheirBars`; Aufnahmen des ganzen Stücks bleiben getrennt. |
| Alte Daten | bestanden | Kein neues Feld; `[]`, `[3]`, `[9,2]`, `[1,2,3]` bleiben lesbar (`testStoredEmptyListsStayReadable`). |
| Verlorene Funktionen | keine | Alle Änderungen gegen den Stand von Lauf 7 gelesen. Sind alle Bilddateien weg, zeigt das Stück die Abschnittsleiste; „Ganzes Notenblatt“ bleibt in den Angaben. |
| Tests abgeschwächt? | nein | Keine alte Testdatei geändert, alle 188 alten Namen da, 12 neu in `AbschnitteTests.swift`. |

## Tests und Läufe
CI 52113396583 selbst gelesen: grün, **200 Tests, 0 Fehler**, Proxy 97 von 97, „Übersetzungen OK“; „Kern-Tests“ übersprungen, Kern unverändert. Das Protokoll zeigt nur die letzten Tests einzeln, die Summe nennt alle 200. Geprüft wurde `1d1e00386`: App-Ordner `bcda05517` und Packages `c7631cc2e` sind gleich `01e8b58aa`; anders sind nur Bau- und Fotoskripte und die Liste der aktiven Apps.

**Wartet auf Fotos (Lauf 52113560252):** nicht erkannte Noten (31d, 31e, 31f, p03c, p22c, p36b), ganz durchspielen (25 bis 25f, p23b, p06b, p37b, p37c), Stück mit Blatt und Liste.
**Auf keinem Foto zu sehen:** das Foto während des Rechnens und das Ladezeichen (N2). Der Fotolauf rechnet das Blatt vorher fertig (V`PracticeView.swift:922-926`, `:948`).

**Nur am iPhone:** N2 mit echtem schiefem Foto, Dauer bis zum fertigen Blatt, ob der Abschnittswechsel stockt (das gedämpfte Foto wird dort auf dem Weg der Anzeige gerechnet, `PlainSheet.swift:22-27`), Rollen mit den Fingern im Augenblick des Wechsels, Ton, Bluetooth, VoiceOver.

## Lauf 8, 27.12., Design (drei blinde Prüfer, mittlerer Wert)

Leicht 9 (9/8/9), menschlich 9, eigenständig 9, **Klarheit 8, Handwerk 8** (je alle drei). Ziel (überall 9) nicht erreicht. Einzelberichte mit Maßen: `ergebnis/Notenpult-8-design.md`.

**Auftrag Lauf 9: gebaut wird, was mindestens zwei Prüfer unabhängig nennen, dazu K1–K4:**
- E1 (A-D1, B-D1, C-D1), Bild 15: Üben entrümpeln. Zeile „Ohne Metronom“ wird Schalter in der Tempozeile, „Aufnehmen“ runder 56-pt-Knopf, „Start“ breit (A und C), mehr Luft um die Noten. Alle Funktionen bleiben erreichbar.
- E2 (A-D2, B-D2), Bilder 15, 17, 25b: Notenzeilen links bündig bei 16 pt, gleicher Linienabstand, nichts verzerren; kurze Schlusszeilen bleiben kurz.
- E3 (A-D3, B-D4), Bild 50: fester Hauptknopf „Takte 9–16 üben“ unten, „Zum Üben antippen“ entfällt.
- E4 (A-D4, B-D5, C-D3), Bilder p36b, p22c, 31d: nie eine halbe Notenzeile, Hinweis und „Takte markieren“ in einer Reihe, 16 pt Luft bis zum Tempo.
- E5 (A-D5, B-D6, C-D2), Bild 64: deckendes Blatt von unten, kurzer Text, „Alles löschen“ und sichtbares „Abbrechen“. Was bleibt (Abo, Erinnerung, Gratis-Stand, Kennung), muss weiter dastehen.
- E6 (A-D3, B-D6, C-D4), Bild 49: „Noten fotografieren“ innerhalb des Stücks ohne Foto statt lose darunter.
- E7 (A-D6, C-D6), Bild 02: „Weiter“ als großer Knopf unten wie auf 01 und 03.

**Nicht gebaut (je nur ein Prüfer):** Rückmeldung nach dem Urteil unter die Treppe (B-D3), Werkzeugleiste auf drei Punkte kürzen (B-D1), Bezahlseite kürzen (C-D5). Aus den Noten nur ansehen: p21 (Wert zu „Auftritt“ vom Knopf verdeckt), 23b (leere Fläche).

# Notenpult – Lauf 9, 27.12., Funktion
Programmstand `62ba6d1bd` gegen `01e8b58aa` (Lauf 8) · Pfade ab `Apps/Notenpult/Sources/`, V = `Views/`. Alle Änderungen, die Tests und das CI-Protokoll gelesen; `Models.swift`, `NoteRows.swift`, `SheetStaves.swift` und `PrintMap.swift` mit dem echten Quelltext unter Linux laufen lassen. Nichts am iPhone bedient, nichts gehört. Ohne Design-Noten.

**Urteil: NICHT BESTANDEN. K1–K4 sind behoben, aber E2 bringt einen mittleren Fehler (N1: abgerissene Schlüsselspitze ab Takt 100).** Dazu 3 kleine Punkte. Nichts Schweres, keine Funktion verloren. Auflage bleibt: KI-Dienst mit dem Feld `bar_flow` vor oder mit der App veröffentlichen, vorher etwa 20 echte Blätter.

## Punkte aus Lauf 8
| Punkt | Ergebnis | Beleg |
|---|---|---|
| K1 umschließender Abschnitt | **bestanden**, Rest siehe N2 | Das Ende gilt nur, wenn es geändert wurde (`Models.swift:500-505`), „+“ kürzt nicht mehr (V`PieceEditor.swift:226-227`). Eigener Versuch auf dem Weg der App: 30.000 Stücke mit zufälligen Überschneidungen, bis zu je vier Mal umbenennen und verbinden: nie ein Abschnitt durch Umbenennen verändert, nie ein Takt verloren. `testOverlappingSectionsKeepTheirBars` geht jetzt diesen Weg |
| K2 Ausschnitt des zweiten geht verloren | **bestanden** | `Models.swift:210-219`; `testJoiningKeepsTheOnlyArea`, auch nach Sichern und Laden. Falsch läuft nichts mit (Folge: N4) |
| K3 „Früher gegen heute“ | **bestanden** | Takte stehen an der Aufnahme (`Models.swift:747`, `PieceStore.swift:224-236`), verglichen werden nur gleiche (V`TakesView.swift:67-77`), abweichende stehen in der Zeile. Alte Aufnahmen bekommen sie beim Laden. `testOnlyTheSameBarsAreCompared`, `testOlderTakesLearnTheirBars` |
| K4 Foto bleibt liegen | **bestanden** | `PagePhotos.swift:52-60`; gelöscht wird erst, wenn die neue Seite gespeichert ist. `testNothingStaysBehindOfAMissingPage` |

## Neue Mängel
- **N1 (mittel, neu durch E2): Dreistellige Taktzahlen reißen die Spitze des Notenschlüssels ab.** Die Taktzahl wird ausgeschnitten und über den Zeilenanfang gerückt. Reicht sie waagrecht bis über den Schlüssel, zählt dessen Spitze zur Zahl, obwohl Weiß dazwischen liegt: `reach` nimmt die erste und die letzte dunkle Bildzeile und übergeht die Lücke (`PrintMap.swift`, `number`, innere Funktion `reach`). Die Spitze steht dann rund 18 pt weiter rechts über der ersten Note und sieht aus wie ein Akzent (^), der Schlüssel hat keinen Kopf.
  · Ablauf: Stück mit Takt 100 oder höher, Zahl mittig über dem Zeilenanfang wie im Beispielblatt, Abschnitt dort üben. Nachgestellt mit dem Beispielblatt und 101, 105 … statt 5, 9 …: bei Ziffern von rund 1,5 Linienabständen Höhe 6 von 7 Zeilen, etwas größer 7 von 7, kleiner keine. Zweistellige mittige Zahlen sind heil, ebenso Zahlen, die links vor der Zeile enden. Beginnt die Zahl knapp vor der Zeile, reißt es auch bei zweistelligen, aber nur um etwa 2 pt. In Lauf 8 blieb die Zahl, wo sie war.
  · Lösung: in `reach` nur den zusammenhängenden Streifen ab der ersten dunklen Bildzeile nehmen und an der ersten leeren enden. Probe unter Linux: mittige Zahlen reißen dann in keiner Größe mehr. Berühren sich Zahl und Schlüssel (zwei von 54 Mischungen, je eine Zeile), besser nichts verschieben (`nil`).
  · Test: Beispielblatt mit 101, 105 … in zwei Größen zeichnen; `number.bottom` liegt über der Schlüsselspitze, und in der Höhe ist der Kasten nicht mehr als eine Ziffer hoch. Die jetzigen Tests kennen nur ein- und zweistellige Zahlen.
- **N2 (klein, Rest von K1, nicht neu): „−“ am umschließenden Abschnitt springt.** 1–8 und 5–6: ein Tipp auf „−“ macht aus 8 gleich 5 (V`PieceEditor.swift:225-228`), nach „Sichern“ steht 1–5 und 6; Takt 7 und 8 gehören zu keinem Abschnitt. Nur möglich, wenn der KI-Dienst solche Abschnitte liefert.
  · Lösung: Überschneidungen schon in `Piece.from` auflösen. · Test: Auswertung mit 1–8, 5–6, 9–16; danach liegt jeder Takt in genau einem Abschnitt.
- **N3 (klein, neu durch E1): Quer fehlt manchmal der Hinweis „Ohne Metronom“.** Der Schalter steht nur hochkant und bleibt an. Sind die Noten nicht sicher erkannt, steht quer nur dieser Satz (V`PracticeView.swift:518-520`); „Start“ bleibt dann stumm, ohne dass es jemand sagt.
  · Lösung: bei ausgeschaltetem Klick beides zeigen oder den Schalter auch in die Querleiste. · Test: Text der Leiste als reine Funktion; aus + nicht erkannt nennt beides.
- **N4 (klein, Folge von K2): Unvollständige Noten ohne Hinweis.** 5–8 ohne Markierung mit 9–16 verbunden: Unter „Takte 5–16“ stehen nur die Noten von 9–16. Dasselbe gibt es schon länger nach dem Verschieben eines Endes.
  · Lösung: bei `showsItsBars == false` und bekannten Takten „Zu sehen: Takte 9–16“ mit „Takte markieren“. · Test: der Satz erscheint genau dann.

## Änderungen E1–E7
| Punkt | Ergebnis | Beleg |
|---|---|---|
| E1 Üben | bestanden, außer N3 | „Start“ beachtet den Schalter hochkant und quer (V`PracticeView.swift:76`, `:1038`), Stopp, Frage und Vorlesen wie vorher. Aufnahme unabhängig davon. Bei großer Schrift bleibt „Ohne Metronom“ als Knopf (`:568`), beim ganzen Stück gab es ihn schon vorher nicht. Mikrofon-Hinweis samt Weg in die Einstellungen steht jetzt anstelle der Treppe (`:348-350`). Kein eigener Test für den Schalter |
| E2 Notenzeilen | **nicht bestanden** (N1) | Sonst in Ordnung: 80.000 zufällige Aufteilungen bei vier Breiten: linke Kante und Größe immer gleich, nichts über dem Rand, kein Takt fehlt, jeder auf seiner Seite. Strich unter dem Takt rückt mit ein (V`NoteRowsView.swift`, `mark`) |
| E3 Hauptknopf am Stück | bestanden | Gleiche Wahl wie auf dem Pult, bei „alles sauber“ das ganze Stück (V`PiecesView.swift:189-200`); Klammern und Zeilen führen weiter zu jedem Abschnitt |
| E4 nie halbe Zeile | bestanden | Ende in weißer Lücke oder weiches Ausblenden (V`SheetViews.swift`, `end`, `isFading`); `testRollNeverCutsALineInHalf` |
| E5 Löschen | bestanden | Gelöscht wird erst nach „Alles löschen“; Abbrechen und Wegwischen lassen alles stehen (V`ProfileScreen.swift:46-52`). `DataEraser` unverändert, alles Bleibende steht da. Kein Test für das Blatt selbst |
| E6 Foto am Stück | bestanden | V`PiecesView.swift:48-67`; darüber und darunter öffnet ein Tipp das Stück |
| E7 Weiter unten | bestanden | V`Einstieg.swift:59-69`; ohne Wahl „Überspringen“ |

## Schwerpunkte
| Bereich | Ergebnis | Beleg |
|---|---|---|
| Mikrofon, Tonerkennung, Takt, Metronom | unverändert, bestanden | Kein Quelltext geändert; nur der Weg zu „Start“ (E1) |
| Fahrplan und Wochenrechnung | unverändert, bestanden | Kein Quelltext geändert |
| Speichern und Wiederöffnen | bestanden | Einziges neues Feld ist freiwillig (`bars`). 40.000 Stücke mit 1,2 Mio. zufälligen Schritten samt Sichern und Laden: kein Absturz, nie falsche Takte |
| Blatt fotografieren, auswerten, Fehlerfälle | unverändert, bestanden | `NotesScanFlow.swift`, `Packages` und `proxy` sind gleich; Proxy 97 von 97 |
| 8 Sprachen | bestanden | „Übersetzungen OK“ selbst laufen lassen. Alle Sprachen haben dieselben 5 neuen Texte und den gekürzten Löschtext; der entfernte Text wird nirgends mehr gebraucht |
| Tests abgeschwächt? | nein | Alle 200 alten Namen da, 7 neu. Zwei alte Stellen geändert: Rand von 12 auf 16 und Taktzahl statt Überhang, beide so streng wie vorher |

## Tests und Läufe
CI 52135190809 selbst gelesen: grün, **207 Tests, 0 Fehler**, Proxy 97 von 97; „Kern-Tests“ übersprungen, Kern unverändert. Das Protokoll zeigt nur die letzten Tests einzeln, die 7 neuen nicht; die Summe stimmt mit 200 alten und 7 neuen im Quelltext überein. Geprüft wurde `18f6bf437`: App-Ordner `22bd8b002`, Packages `c7631cc2e` und proxy `f13e881f5` sind gleich `62ba6d1bd`; anders sind nur Bau- und Fotoskripte und die Liste der aktiven Apps.

**Wartet auf Fotos (Lauf 52135385724):** Üben mit Schalter an und aus (15, 23c) und auf dem kleinen iPhone, ob „Schläge/Min.“ neben den Schalter passt; Taktzahl über dem Zeilenanfang, auch dunkel (17, 25b, p35); nicht erkannte Noten (31d, p22c, p36b); Stück mit Knopf (50); Liste ohne Foto (49, p48); Löschblatt, auch bei großer Schrift (64); Einrichtung (02, p20, p32); längste Sprachen.
**Auf keinem Foto zu sehen:** N1 (das Beispiel hat 32 Takte), N3, Blätter mit Klammer am Zeilenanfang, Mikrofon-Hinweis anstelle der Treppe.
**Nur am iPhone:** Ton, Mikrofon, Bluetooth, VoiceOver am Schalter, Rollen mit weichem Rand, Wegwischen des Löschblatts.

# Notenpult – 28.12., Funktion nach Lauf 10
Stand `33fefb761e297cea18baf867a5836942498db0ad` gegen `62ba6d1bd` (Lauf 9) · Pfade ab `Apps/Notenpult/Sources/`, V = `Views/`. Alle Änderungen und Tests gelesen; `PrintMap`, `SheetStaves`, `NoteRows` und `Models` mit dem echten Quelltext unter Linux gerechnet, alt und neu nebeneinander. Nichts am iPhone bedient, nichts gehört. Ohne Design-Noten.

**Urteil: BESTANDEN, unter dem Vorbehalt, dass CI 52200245729 grün wird (beim Abschluss noch in der Warteschlange).** N1–N4 sind behoben, durch E1–E6 kein neuer Fehler gefunden, keine Funktion verloren. Zwei kleine Punkte bei Taktzahlen links vor der Zeile, beide älter als Lauf 10. Auflage bleibt: KI-Dienst mit dem Feld `bar_flow` vor oder mit der App veröffentlichen, vorher etwa 20 echte Blätter.

## Punkte aus Lauf 9
| Punkt | Ergebnis | Beleg |
|---|---|---|
| N1 Schlüsselspitze reißt ab | **bestanden** | Beispielblatt mit neuen Zahlen (3 Schriften, 6 Größen, 3 Lagen, 4 Höhen; 6.048 Zeilen): Spitze bei der Zahl vorher 550-mal, jetzt nie. Mittig stehende Zahlen immer ganz. Beispielblatt selbst unverändert. `PrintMap.swift:244-318`, `testLongNumbersLeaveTheClefWhole` |
| N2 verschachtelte Abschnitte | **bestanden** | `Models.swift`, `untangled`: 60.000 ordentliche Listen mit einem eingeschachtelten Abschnitt: keiner bleibt verschachtelt. 60.000 völlig wilde Listen: nie ein Takt verloren, auch nicht durch „−“. Nur bei wilden Listen mit drei und mehr Überschneidungen bleibt in jeder zehnten eine Verschachtelung; ohne Schaden, kein Mangel. `testNestedSectionsAreUntangled` |
| N3 quer beide Hinweise | **bestanden** | V`PracticeLandscape.swift`, `restingText`, benutzt in V`PracticeView.swift:583-588`; `testLandscapeNamesBoth` |
| N4 „Zu sehen: Takte 9–16“ | **bestanden** | `Models.swift:195-198`, hochkant mit „Takte markieren“, quer als Satz; erscheint in 60.000 Stücken genau dann, wenn andere Takte zu sehen sind. `testOtherBarsAreNamed` |

## Strich am Zeilenanfang und der geänderte Test
**Die Teständerung war berechtigt.** Das Programm blieb dabei gleich, alle alten Erwartungen stehen unverändert da, der Fall mit Strich kam mit eigener Erwartung hinzu. Der Befund des Bauers stimmt: Mit Strich bleibt die Zahl stehen, in Lauf 9 genauso wie jetzt.

**Was der Nutzer sieht** (nachgerechnet und als Bild nachgebaut: eine Zeile, zwei Zeilen, zwei mit Klammer; Strich 1 bis 5 Punkte dick, gerade und 0,6° schief):
- Die Taktzahl steht richtig da, wo sie gedruckt ist, oben links vor der Zeile. **Keine falsche Zahl**, außer im Fall K1.
- Alle Reihen rücken gemeinsam um 6 bis 31 pt ein, die Linien stehen untereinander. Größe und Zahl der Reihen blieben in den Proben gleich.
- **Kein falscher Takt beim Üben:** Der Strich zählt nicht als Taktstrich, außer im Fall K2; dort laufen die Noten gar nicht mit.

**Schwere: klein, nur Aussehen.** Kommt im Alltag oft vor (Klavier, Duett, Partitur, handgeschriebene Blätter), bewirkt aber weder Schaden noch eine falsche Aussage. Muss nicht geändert werden.

## Klein, beide nicht neu
- **K1 Große dreistellige Taktzahl ganz links vor der Zeile verliert vorn etwas.** Gesucht wird höchstens drei Linienabstände weit (`PrintMap.swift:231`). Ziffern ab etwa 1,4 Linienabständen Höhe werden angeschnitten; mit Strich am Zeilenanfang kann aus 125 eine 25 werden. Übliche Taktzahlen sind kleiner, und mittige oder über der Zeile stehende sind nicht betroffen, darum trotz der falschen Zahl nur klein. In Lauf 9 genauso (551 zu 553 Fälle in derselben Probe).
  · Lösung: bis fünf Linienabstände suchen; endet der Druck dort nicht, Zahl samt Rand stehen lassen. · Test: 125 ganz links, Höhe 1,5 Linienabstände, mit und ohne Strich; alle Ziffern im Bild.
- **K2 Klaviernoten mit Klammer und Taktzahl genau darüber: Der Anfangsstrich zählt manchmal als Taktstrich.** Klammer und Ziffern zusammen sehen wie Notenlinien aus, der Zeilenanfang rutscht um rund zwei Linienabstände nach links (`PrintMap.swift`, `span`), die Zeile hat dann 5 statt 4 Takte. Nur bei Klammer, Strich und einer Zahl, die ganz links über der Klammer steht: 18 von 24 gezeichneten Blättern; in den 192 anderen nie. Folge: Die Taktzahl passt nicht, also **laufen die Noten nicht mit** (`knowsBars`), der Nutzer blättert selbst; die betroffene Reihe steht etwas versetzt. Falsch markiert wird nichts. In Lauf 9 genauso.
  · Lösung: den Zeilenanfang erst dort setzen, wo die fünf Linien im gefundenen Abstand liegen. · Test: zwei Zeilen mit Klammer, Strich und Zahl links; vier Takte je Zeile, linker Rand am Strich.

## Änderungen E1–E6
| Punkt | Ergebnis | Beleg |
|---|---|---|
| E1 Metronom-Zeichen | bestanden | Nur neu gezeichnet; Schalter, Vorlesen und Leiste wirken wie vorher |
| E2 Spielzeit, Reihen verteilt | bestanden | Zeit steht im Hintergrund still und läuft danach weiter (`PracticeClock.swift`, V`PracticeView.swift:147-163`), endet mit „Stopp“. `testPlayTimeCountsOnlyPlaying`, `testRowsFillTheHeight` |
| E3 Quer neben der Insel | bestanden | Strich unter dem Takt rechnet mit demselben Rand (V`PracticeLandscape.swift`, `mark`). `testNumbersKeepClearOfTheCamera` |
| E4 Große Schrift | bestanden | Treppe entfällt nur im Urteil, das nächste Tempo steht an den Knöpfen |
| E5 Nicht erkannte Zeilen | bestanden | „Mehr Zeilen“ erreicht das Ende ohne Lücke (`testMoreLinesReachTheEnd`). Sichtbar steht nur noch „Spiel bis Takt …“; „Zeilen nicht sicher erkannt“ sagt bei Abschnitten nur noch die Sprachausgabe. So im Design-Bericht A verlangt, kein Mangel |
| E6 Bezahlseite | bestanden | Preis, Zeitraum, erste Abbuchung, Verlängerung und Kündigung unverändert, auch bei großer Schrift. Das eine Gratis-Stück steht jetzt im Satz darunter. Erinnerung nennt den Tag, nicht mehr „zwei Tage vor Ende“ |

Unverändert: Mikrofon, Tonerkennung, Klick, Fahrplan, Speicherformat, Foto und Auswertung, `Packages`, `proxy`. C617.1 vorhanden, „Übersetzungen OK“ selbst laufen lassen.

## Tests und Läufe
Alle 207 alten Testnamen da, 12 neu, keine alte Erwartung abgeschwächt (zwei alte Tests kennen den neuen linken Rand, einer hat zwei Höhen mehr).
CI 52183503028 (`69be233d6`) selbst gelesen: 219 Tests, 1 Fehler. CI 52200245729 (`6d3a17476`): App-Ordner, Packages und proxy sind gleich `33fefb761`; Übersetzungen und Proxy grün, **App-Bau wartet noch auf einen Mac**.

**Wartet auf Fotos (52183665518, noch in der Warteschlange):** Metronom an und aus, Spielzeit, quer neben der Insel, große Schrift, nicht erkannte Zeilen, Bezahlseite. **Auf keinem Foto:** Strich oder Klammer am Zeilenanfang, Zahlen ab 100.
**Nur am iPhone:** Ton, Mikrofon, Bluetooth, VoiceOver, „Mehr Zeilen“ mit dem Finger, echte Klavierblätter.


---

# 28.12., Nachtrag: K1, K2 und Kern-Pakete

Stand `df33a145f` gegen `33fefb761`. **Am Quelltext bestanden: JA.**

- **K1 behoben:** gezeichnete Blätter, dreistellige Zahl ganz links ohne Klammer: vorher 88 von 120 vorn angeschnitten, jetzt 0. Mittig stehende Zahlen unverändert (7 von 240 verlieren vorn etwas, vorher wie nachher).
- **K2 behoben:** 432 Blätter mit Strich, zum Teil mit Klammer: vorher 40 mit falscher Taktzahl, jetzt 0.
- Reihen: 80.000 Zufallsläufe ohne Fehler. Beispielblatt unverändert.
- Gleiche Größe vor und beim Spielen: nur gelesen, kein Mangel.
- **Kern-Pakete:** Weg B vollständig übernommen. Der Satz „bis zu 14 Tage“ ist wahr; Löschen und Zurücknehmen leeren den Speicher. Texte zu Datenschutz und Zwischenspeicher stimmen mit dem Verhalten überein, `check_strings.py`: Übersetzungen OK, Importe vollständig.

**Nicht geprüft:** Dieser Stand mit Kern-Paketen wurde hier nicht mit Xcode gebaut, den Mac-Lauf habe ich nicht angesehen; Oberfläche und Gerät nicht geprüft.
