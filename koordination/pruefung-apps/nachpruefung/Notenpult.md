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
