# Verabredet (sichtbarer Name PlanDuo, Projekt-id: partnersuche)

Partnersuche „erst der Plan, dann die Person“: Treffen vorschlagen, mit einem Satz anfragen, Gespräch nur mit Treffen, Echtheits-Prüfung per Foto-KI.
Zweig: `claude/partnersuche-leitbild` (von `claude/project-thread-hebc7k`). Leitbild Tinder. Soll: `SOLL.md`. Stand: `UEBERGABE.md`.

## Was ist echt, was ist Beispiel? (Stand 27.12.2026)

| Teil | Stand |
|---|---|
| Andere Personen, ihre Pläne | erfunden (`SampleContent`), überall mit „Beispiel“ gekennzeichnet, nie „echt geprüft“ |
| Anfragen an Sie, Zusagen, Antworten | entstehen nur auf ausdrücklichen Tipp „Beispiel … ansehen“ |
| Eigener Steckbrief, Pläne, Anfragen, Nachrichten, Meldungen | echt gespeichert, aber nur auf dem iPhone; erreichen niemanden |
| Echtheits-Prüfung, Foto-Rat | echte Foto-KI nur mit eingerichtetem Vermittlungs-Dienst; sonst gekennzeichnetes Beispiel, das nichts vergibt, verbraucht oder speichert und nur neben gezeichneten Musterfotos steht (`SampleContent.checkJob`) |
| Konto, Server, Moderation, Mitteilung bei Zusage | fehlt (braucht das Ja des Inhabers). Vorher nicht einreichen |
| Plus kaufen | gesperrt, solange es keine echten Mitglieder gibt: Schalter `AppRecipe.plusIsForSale` (Vorgabe `false`). Bis dahin ist die Seite eine ehrliche Ankündigung ohne Kaufknopf und ohne „Käufe wiederherstellen“; beides erscheint erst mit dem Verkauf. Auf dem iPhone SE steht der Kasten mit den geplanten Preisen ganz über dem Knopf, in größter Schrift stehen „Noch nicht zu kaufen“ und die Preise einmal und fest beim Knopf |
| Porträts und Ortsbilder | Zeichnungen (`Assets.xcassets/Menschen`, `Orte`: zehn Orte in drei Lichtern, je leer und mit besetzten Plätzen `-voll`, erzeugt aus `entwuerfe/orte`: `szenen.py`, `render.js`, `ablegen.py`); Porträts nur für erfundene Personen |

## Steckbrief

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.verabredet` (sichtbarer Name nur in `app.name` + `CFBundleDisplayName`) |
| Proxy-ID | `verabredet` (`proxy/src/recipes/verabredet.ts`: `mode=verify`, `mode=photo_advice`, `answer_language`) |
| Abos | `verabredet.plus.monthly` (9,99 €), `verabredet.plus.yearly` (59,99 €); kein Wochenabo, kein Boost, kein Gratis-Test |
| Gratis | 1 eigener Plan gleichzeitig, 2 Anfragen pro Woche, Foto-Rat 1× im Monat, Echtheits-Prüfung immer |
| Aufbau | quiet · counter · rows · links · planThenMain · calm · checklist · none · stepper · outlined · consent rows · profile list (eigene Menüleiste, eigener Kopf mit runden Knöpfen auf geschobenen Seiten `pushedPage`, eigener Schalter `DuoToggleStyle`, eigene Plus-Seite `PlusView`, eigene Einstellungen `SettingsView`) |
| Stil | „Zwei Kreise“: Weiß und kühles Grau, Jade #007565, dunkel #0E1214/#65DEB2; Inter (OFL); Bilder und Karten Ecken 20; zwei Porträt-Kreise zeigen den Stand eines Plans (genau drei: gestrichelt = frei, zu einem Drittel gefüllt = angefragt, voll und überlappend = zugesagt; einmal erklärt unter `-shotCircles`); vorn steht immer die andere Person; im Dunkeln Nachtfassung der Ortsbilder |
| Seiten | Begrüßung (`WelcomePage`, einmal vor den Fragen) · Woche mit eigenem Plan · Anfragen · [Vorschlagen] · Treffen · Ich; Plan, Gespräch und Einstellungen sind eigene Seiten (Pfade `weekPath`, `meetPath`, `mePath` in `AppNav`). Tag und Uhrzeit stehen im Satz mit der Person (Woche: „Heute 19:30 mit Jonas, 36“, Treffen: „Samstag 11:00 mit Mara“), nie lose neben dem Bild. Am Tag des Treffens „Heute …“ mit Restzeit, und der Block „Fürs erste Treffen …“ mit „Jemandem Bescheid geben“ und Rückfrage steht direkt unter dem Treffen |
| Neue Gestaltung (Test) | Woche: ein Plan als Bühne; am eigenen Foto steht „Sie“. Liste der Woche: unter jedem Tag „2 frei“ (freie Pläne anderer), voller Punkt = zugesagt, Ring = angefragt, kleine Person = eigener Plan; dieselben Zeichen stehen mit Wort in der Zeile (`PlanMark`, `PlanLine`). Je Zeile Zeit, Titel, mit wem; der Satz der Person steht auf der Seite des Plans |
| Alter | 18+ (Kern: Geburtsjahr im Fragebogen; App: reicht das Jahr nicht, vor dem Hauptbereich das genaue Datum, `AgeDoor`; sonst im Steckbrief, Pflicht vor Plan, Anfrage, Zusage, Foto-Prüfung und Foto-Rat) |
| Zeiten | gelten in der Zeitzone der Stadt (`City.zoneID`, `LocalDate`), auch die Rückmelde-Erinnerung (`CheckIn.components`); weicht die Uhr des iPhones ab, steht „Ortszeit in …“ dabei |
| Sicherung | eigene Daten, Fotos und gemerkte Ergebnisse sind von der iCloud-Sicherung ausgenommen (`LocalOnly`); Antworten des Fragebogens und Einstellungen liegen in den Einstellungen des iPhones und können gesichert werden |
| Kern-Texte | `CoreWording`: alle Kern-Texte in der App-Sprache, eigene Fassung mit Vorsatz `core.` in `Localizable.strings` |

## Startargumente für Bildschirmfotos (nur Entwickler-Fassung)
`-seedDemo YES` voller Beispielstand (28.1.2027, 9:41) · `-shotApplied YES` dazu eine eigene offene Anfrage an Sophie · `-shotEmpty YES` alles leer · `-shotNoMatch YES` Filter ohne Treffer · `-shotNoMeeting YES` · `-shotMeetingDay YES` (Tag des Treffens, 9:41) · `-shotFreeSlot YES` · `-shotPhotos YES` zwei gezeichnete Profilfotos ·
`-startTab plans|mine|meetings|me` · `-openPlan free|night|applied` (`applied` nur mit `-shotApplied YES`) · `-shotChat YES` · `-shotAgreed YES` (Moment der Zusage) · `-shotConfirm YES` (mit `-startTab mine`: Rückfrage vor der Zusage) · `-shotStage 0` Begrüßung, mit `-shotQuestion <n>` eine Frage (2 = „Wen“) · `-shotAgeDoor YES` (mit `-shotEmpty YES`: genaues Geburtsdatum) · `-shotCircles YES` · `-shotRules YES` · `-showPropose YES` (mit `-shotSunday YES`) · `-shotFilter YES` ·
`-shotSettings YES` · `-shotEdit YES` · `-shotPreview YES` · `-shotVerifyIntro YES` · `-shotScan YES` (mit `-shotConsent YES` oder `-shotNotConfirmed YES`) · `-shotCancelled YES` (nächstes Treffen abgesagt) · `-lookVariant bold` (neue Gestaltung) · `-shotLater <Stunden>` (dieselbe Woche später: ein anderer Plan ist der nächste) · `-shotNoPlans YES` (niemand sonst hat einen Plan) · `-shotWeekList YES` (neue Woche: Liste aller Pläne) · `-showPaywall YES` (mit `-shotPlusOpen YES`: Seite nach Verkaufsstart) ·
`-shotScroll <Punkte>` · `-shotScrollEnd YES`

## Wünsche an den Kern
- `ScanFlowView` mit fertigen Bildern (`presetImages`): „Abbrechen“ in der Analyse soll die App rufen statt die Kern-Kamera zu öffnen (dort fehlen dann die
  Profilfotos; die App verwirft so ein Ergebnis über `CheckJob.matches` und bietet „Noch einmal prüfen“ an). Die Fehlerseite ersetzt die App selbst (`CheckRun`).
- `Reminders.scheduleOnce` mit Zeitzone (heute plant die App ihre Rückmelde-Erinnerung selbst, `Companion.schedule`).
- Zustimmung schon vor dem Selfie abfragen können (heute erst nach der Aufnahme, vor dem Senden).
- `TabShell` mit frei belegbarem Mittelknopf (heute eigene Leiste in `Views/RootView.swift`).
- `AgeGate` mit genauem Geburtsdatum (heute nur Geburtsjahr).
- Kern-Texte in einer von der App gewählten Sprache ohne Umweg über `AppConfig.texts`.
- Dunkler Grund der Kern-Seiten einstellbar (`Backdrop.plain` ist reines Schwarz, die App nutzt #0E1214).
- Vermittlungs-Dienst: `languageName` in `proxy/src/recipes/types.ts` kennt Niederländisch und Polnisch nicht (Rückfall Englisch); hier im Rezept abgefangen.
