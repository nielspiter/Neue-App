# Verabredet (sichtbarer Name PlanDuo, Projekt-id: partnersuche)

Partnersuche „erst der Plan, dann die Person“: Treffen vorschlagen, mit einem Satz bewerben, Gespräch nur mit Treffen, Echtheits-Prüfung per Foto-KI.
Zweig: `claude/partnersuche-leitbild` (von `claude/project-thread-hebc7k`). Leitbild Tinder. Soll: `SOLL.md`. Stand: `UEBERGABE.md`.

## Was ist echt, was ist Beispiel? (Stand 22.12.2026)

| Teil | Stand |
|---|---|
| Andere Personen, ihre Pläne | erfunden (`SampleContent`), überall mit „Beispiel“ gekennzeichnet, nie „echt geprüft“ |
| Bewerbungen an Sie, Zusagen, Antworten | entstehen nur auf ausdrücklichen Tipp „Beispiel … ansehen“ |
| Eigener Steckbrief, Pläne, Bewerbungen, Nachrichten, Meldungen | echt gespeichert, aber nur auf dem iPhone; erreichen niemanden |
| Echtheits-Prüfung, Foto-Rat | echte Foto-KI nur mit eingerichtetem Vermittlungs-Dienst; sonst gekennzeichnetes Beispiel, das nichts vergibt, verbraucht oder speichert |
| Konto, Server, Moderation, Mitteilung bei Zusage | fehlt (braucht das Ja des Inhabers). Vorher nicht einreichen und Plus nicht verkaufen |

## Steckbrief

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.verabredet` (sichtbarer Name nur in `app.name` + `CFBundleDisplayName`) |
| Proxy-ID | `verabredet` (`proxy/src/recipes/verabredet.ts`: `mode=verify`, `mode=photo_advice`, `answer_language`) |
| Abos | `verabredet.plus.monthly` (9,99 €), `verabredet.plus.yearly` (59,99 €); kein Wochenabo, kein Boost, kein Gratis-Test |
| Gratis | 1 eigener Plan gleichzeitig, 2 Bewerbungen pro Woche, Foto-Rat 1× im Monat, Echtheits-Prüfung immer |
| Aufbau | quiet · counter · rows · links · planThenMain · calm · checklist · none · stepper · outlined · consent rows · profile list (eigene Menüleiste, eigene Plus-Seite `PlusView`, eigene Einstellungen `SettingsView`) |
| Stil | „Doppelpunkt“: Weiß, Jade #007A5E, dunkel #0E1412/#3FD0A4; Inter (OFL); Ecken 14; Markenzeichen zwei Kreise = Stand eines Plans |
| Alter | 18+ (Kern: Geburtsjahr im Fragebogen; App: Geburtsdatum im Steckbrief, Pflicht vor Plan und Bewerbung) |
| Kern-Texte | `CoreWording`: alle Kern-Texte in der App-Sprache, eigene Fassung mit Vorsatz `core.` in `Localizable.strings` |

## Startargumente für Bildschirmfotos (nur Entwickler-Fassung)
`-seedDemo YES` voller Beispielstand · `-shotEmpty YES` alles leer · `-shotFreeSlot YES` · `-shotNoMatch YES` · `-startTab plans|mine|meetings|me` ·
`-openPlan free|applied` · `-showPropose YES` · `-shotFilter YES` · `-shotSettings YES` · `-shotScrollEnd YES` · `-shotEdit YES` · `-shotVerifyIntro YES` · `-shotScan YES`

## Wünsche an den Kern
- `ScanFlowView` mit fertigen Bildern (`presetImages`): „Neues Foto“ auf der Fehlerseite und „Abbrechen“ in der Analyse sollen die App rufen statt die
  Kern-Kamera zu öffnen (dort fehlen dann die Profilfotos; die App verwirft so ein Ergebnis heute über `CheckJob.matches`).
- Zustimmung schon vor dem Selfie abfragen können (heute erst nach der Aufnahme, vor dem Senden).
- `TabShell` mit frei belegbarem Mittelknopf (heute eigene Leiste in `Views/RootView.swift`).
- `AgeGate` mit genauem Geburtsdatum (heute nur Geburtsjahr).
- Kern-Texte in einer von der App gewählten Sprache ohne Umweg über `AppConfig.texts`.
- Dunkler Grund der Kern-Seiten einstellbar (`Backdrop.plain` ist reines Schwarz, die App nutzt #0E1412).
- Vermittlungs-Dienst: `languageName` in `proxy/src/recipes/types.ts` kennt Niederländisch und Polnisch nicht (Rückfall Englisch); hier im Rezept abgefangen.
