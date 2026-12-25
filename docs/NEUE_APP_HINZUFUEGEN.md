# Neue App auf dem Kern hinzufügen

Zuerst lesen: `docs/ERSTER_TAG.md` und `docs/BAUHANDBUCH.md`. Beide liegen auf dem Zweig `claude/project-thread-cznay1`
(nur lesen: `git show origin/claude/project-thread-cznay1:docs/ERSTER_TAG.md`); bei Widerspruch gilt das Handbuch.

Jede App besteht aus einem **Rezept** (Name, Aussehen, Aufbau, Fragebogen, Bezahlseite, KI-Anleitung) und
**eigenen Ansichten** für Ergebnis, Start, Verlauf und Fortschritt. Alles andere kommt aus dem Kern
`Packages/PhotoCore`. Vorlagen: `Apps/Restlos` (klein), `Apps/GainPlate` (umfangreich),
`Apps/Wiederwert` (Preise, mehrere Fotos, Einstieg direkt mit Foto).

## Für parallele Arbeit (mehrere Apps gleichzeitig)

- **Basis:** Sammelzweig `claude/project-thread-hebc7k` (Stand 4.12.2026, `docs/UEBERGABE.md` Abschnitt 0). Den eigenen
  Arbeitszweig davon starten und vor jedem Bau-Lauf einmischen
  (`git fetch origin claude/project-thread-hebc7k && git merge --no-edit FETCH_HEAD`), nie zurücksetzen. Die Regelwerke
  liegen auf `claude/project-thread-cznay1` und werden nur gelesen, nicht eingemischt.
- **Nur eigene Dateien anlegen**, damit sich die Arbeiten nicht in die Quere kommen:
  `Apps/<Name>/…`, `proxy/src/recipes/<id>.ts`, `docs/<name>/…`. Es muss keine gemeinsame Datei geändert werden:
  CI, Bildschirmfotos, Übersetzungs-Prüfung und Proxy finden neue Apps von selbst.
- **Kern nicht ändern, ohne Ausnahme.** Fehlt etwas im Kern oder ist dort ein Fehler: in der eigenen App lösen und in
  `Apps/<Name>/APP.md` unter "Wünsche an den Kern" notieren. Der Kern-Strang spielt die Wünsche gesammelt ein
  (Handbuch Schritt 5). Neue Bausteine für Apps der Art N meldet der App-Strang vorher beim Kern-Strang an (Schritt 5a).
- **Aufbau-Variante:** die eigene Zeile aus `docs/VARIANTEN.md` nehmen.
- Die CI baut auf App-Zweigen und dem Sammelzweig nur die Apps, deren Ordner sich geändert hat (alle bei
  Änderungen an `Packages/`, `scripts/` oder den Abläufen und auf dem Basis-Zweig), siehe `scripts/changed_apps.sh`.
  Das hält die Mac-Bauserver frei, wenn viele Apps gleichzeitig entstehen.
- Es gibt keinen Mac in der Arbeitsumgebung. Swift wird nur in der CI gebaut: nach jedem Hochladen den
  Lauf "CI" prüfen und Fehler beheben. Der Lauf "Bildschirmfotos" legt Bilder nach `docs/screenshots/`
  (vor jedem Hochladen `git fetch` und `git merge --no-edit` des eigenen Zweigs, weil der Lauf selbst etwas einträgt;
  kein `git pull --rebase`, das hat Konflikte gemacht, `docs/ERFAHRUNG.md` G3).

## Checkliste

1. **Echten eigenen Nutzen festlegen.** Apple lehnt Apps ab, die sich nur in Farbe und Name unterscheiden
   (Regel 4.3). Eigene Zielgruppe, eigene Ergebnis-Ansicht, eigene Funktionen.
2. **KI-Rezept im Proxy:** `proxy/src/recipes/<id>.ts` anlegen (Vorlage `fridge.ts`, mit Preisen `resale.ts`).
   Die Datei exportiert genau `export const recipe: AnalysisRecipe`. Inhalt: `id`, JSON-Schema (streng, alle
   Felder Pflicht), System-Anleitung, Nutzertext aus dem Kontext. Für Preise die Teile aus
   `recipes/shared/price.ts` verwenden. `cd proxy && npm test` muss grün sein (trägt das Rezept automatisch ein).
   Im Kontext kommt `region` (Land, z. B. "DE") automatisch mit.
3. **App-Ordner kopieren:** `cp -R Apps/Restlos Apps/<Name>`, dann:
   - Achtung: Die Vorlage Restlos auf dem Sammelzweig nutzt noch `theme.font(...)` und kein `.premium`. Nach dem
     Kopieren umstellen: `theme.system = .premium` und überall `.textRole(...)` statt `theme.font(...)`
     (Handbuch Schritt 6), sonst fällt die Design-Abnahme durch.
   - `project.yml`: Name, `PRODUCT_BUNDLE_IDENTIFIER` (`com.nielspiter.<name>`), Kamera-Text.
   - `Sources/Recipe.swift`: `appID` (= Proxy-ID), `Theme` mit `LayoutVariants` (Zeile aus `docs/VARIANTEN.md`),
     `AppConfig` (Name, Abo-IDs `<name>.premium.yearly/monthly`, kein Wochenabo (Messlatte Nr. 23), Datenschutz-Links, Mindestalter,
     Gesundheits-Hinweise), Fragebogen, Bezahlseite, Abzeichen, Analyse-Texte, Zusatzfotos.
   - `Sources/Models.swift`: `Codable`-Typ passend zum Proxy-Schema (snake_case über `CodingKeys`), SwiftData-Modelle.
   - `Sources/Views/*`: eigene Ergebnis-Ansicht und Bereiche.
   - `Sources/Views/RootView.swift`: `TabShell` + `ScanFlowView` (siehe unten).
   - `Resources/DemoXYZ.json`: Beispiel-Ergebnis für den Demo-Modus (im App-Init laden).
   - `Resources/<de|en>.lproj/Localizable.strings` und `InfoPlist.strings`: alle Texte (über `T("schlüssel")`).
   - `screenshots.txt`: welche Bildschirmfotos die CI macht (Name + Startargumente).
   - App-Symbol: `icon_motif.py` mit `draw(d, S, W)` anlegen, dann
     `python3 scripts/make_icon.py Apps/<Name>/Resources/Assets.xcassets/AppIcon.appiconset/icon.png <farbe1> <farbe2> Apps/<Name>/icon_motif.py`
     und `AccentColor` anpassen.
   - `Tests/`: mindestens ein Test, dass das Demo-JSON dekodiert, plus Tests für eigene Rechenlogik.
   - `APP.md`: Steckbrief (siehe unten).
4. **Datenschutzseiten:** `docs/<name>/privacy.html` und `support.html` (Vorlage kopieren).
5. **Prüfen:** `python3 scripts/check_strings.py` und `cd proxy && npm run typecheck && npm test`.
   Hochladen: Die CI baut und testet jede App unter `Apps/` automatisch. Vorher die Fallen bei Mac-Läufen beachten
   (`docs/ERSTER_TAG.md` Nr. 7, Handbuch Schritt 5): Bild-Auswahl nach Bild-Namen (`[fotos:6-,9-]`), nie von Hand
   bauen, kein Push während eines Baus, Text-Stände mit `[skip ci]`, nichts unter `scripts/` ändern.
6. **Niels' Teil** steht in `docs/EINRICHTUNG.md` (für jede App gleich: App-ID, App in App Store Connect,
   zwei Abos: Jahr und Monat, kein Wochenabo). Die konkreten Namen und Kennungen der App stehen in ihrer `APP.md`.
7. **TestFlight:** Workflow „TestFlight“ mit dem Ordnernamen starten. Das macht der Strang von selbst, höchstens
   einmal am Tag je App (Inhaber, 2.12.2026). Einreichen bei Apple nur mit dem Ja des Inhabers (Handbuch Schritt 11).

## Bausteine des Kerns

| Wofür | Baustein |
|---|---|
| Einstieg | `CoreRoot(questions:finishTitle:onAnswers:plan:main:)`, `CoreServices` |
| Menü | `TabShell`, `ShellTab` |
| Foto + Auswertung | `ScanFlowView`, `ScanFlowConfig` (Tipps, Schritte, `extraShots`, `context`), `ScanResult` |
| Karten und Zahlen | `Card`, `.cardSurface()`, `StatTile`, `ProgressRing`, `ScoreGauge`, `CountUp`, `KeyValueRow`, `SectionHeader` |
| Kleinteile | `Chip`, `FlowLayout`, `InfoPill`, `DemoPill`, `EmptyStateView`, `ConfettiView`, `ShareImage` |
| Fahrplan | `RoadmapView`, `RoadmapStep` |
| Preise | `PriceEstimate`, `PriceStrategy`, `MarketQuote`, `Marketplaces`, `Money`, `PriceHero`, `PriceRangeBar`, `PriceStrategyPicker`, `MarketComparison` |
| Motivation | `BadgeStore`, `BadgeGrid`, `.badgeCelebration`, `Streaks`, `Reminders`, `core.notePositiveMoment()` |
| Schutz | `AgeGate` (über `minimumAge`), `HelpResourcesView`, `MedicalDisclaimer` |
| Profil | `CoreSettingsView` |
| Aussehen | `Theme`, `LayoutVariants`, `.screenBackground()`, `.buttonStyle(.primary / .secondary)` |

### Muster für `RootView`

```swift
TabShell(tabs: [...], selection: $tab, scanLabel: T("scan.title"), onScan: { showScan = true })
    .fullScreenCover(isPresented: $showScan) {
        ScanFlowView<MeinErgebnis, MeineErgebnisAnsicht>(
            config: AppRecipe.scanConfig(...),
            countsAsScan: { $0.istBrauchbar },   // unbrauchbare Fotos kosten keine Gratis-Analyse
            onClose: { showScan = false }
        ) { scan in
            MeineErgebnisAnsicht(image: scan.image, ergebnis: scan.output, isDemo: scan.isDemo,
                                 onDone: scan.close, onRetake: scan.retake)
        }
    }
    .reviewPrompt(core: core, isBusy: showScan)
    // Pflicht: öffnet die Kamera direkt nach dem Einstieg (.straightToScan) und für Bildschirmfotos.
    .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
        guard wants else { return }
        core.wantsImmediateScan = false
        showScan = true
    }
```

### Startargumente für Bildschirmfotos (`screenshots.txt`)

`-shotStage 0|1|2` (Fragebogen, Plan, Hauptbereich) · `-shotQuestion N` (N-te Frage) · `-showPaywall YES` ·
`-shotScan YES` (zeigt das Demo-Ergebnis) · eigene der App, üblich: `-seedDemo YES` (Beispieldaten),
`-startTab <id>`.

## Steckbrief `Apps/<Name>/APP.md`

Kurz und für Niels verständlich: Name und Zweck in einem Satz, Zielgruppe, Bundle-ID, Proxy-ID, die zwei
Abo-Kennungen mit Preisvorschlag und Gratis-Test, gewählte Aufbau-Variante, Besonderheiten (Alter,
Hinweise), offene Punkte, "Wünsche an den Kern".

## Regeln

- Nutzerdaten nur auf dem Gerät (SwiftData/UserDefaults). Kein Konto, kein Server-Speicher.
- Der Nutzer weiß immer, was als Nächstes kommt: jede Ansicht hat einen klaren nächsten Schritt.
- Bezahlseite ehrlich: Preis, Laufzeit, Schließen-Knopf sichtbar. Keine erfundenen Bewertungen oder Zahlen.
  Der Gratis-Test wird automatisch so angezeigt, wie er bei Apple eingestellt ist.
- Schätzungen als Schätzungen kennzeichnen (Preise, Kalorien, Kosten, Gesundheit). Nie etwas garantieren.
- Gesundheit: Mindestalter, „keine medizinische Beratung“, Hilfe-Adressen (`showsEatingDisorderHelp`).
- Texte immer in Deutsch und Englisch. Ganze Sätze, einfache Wörter.
- Bedienhilfen: Beschriftungen für Symbole-Knöpfe, Schriftgrößen des Systems über `.textRole(...)` mit `theme.system = .premium` (nicht `theme.font(...)`, Handbuch Schritt 6), heller und dunkler Modus.

## Kern-Runde 1 zur Messlatte (28.11.2026): was der Kern jetzt selbst macht

Diese Punkte gelten ohne Änderung an der App für alle Apps:

- **Zustimmung (A21):** Vor der ersten Auswertung zeigt `ScanFlowView` einen Zustimmungs-Bildschirm, der den KI-Dienst
  beim Namen nennt (`AppConfig.aiService`, Standard OpenAI; muss zu `PROVIDER` im Proxy passen). Zurücknehmen im Profil.
  Extra-Satz für heikle Fotos: `ScanFlowConfig(consentNote:)`. Bildschirmfoto: `-shotScan YES -shotConsent YES`.
  Fehlerseite fotografieren: `-shotScan YES -shotError YES` (Dienst-Fehler) oder `-shotScan YES -shotOffline YES` (ohne Netz).
  Auswertung im Hintergrund (wie Cal AI): `ScanFlowView(…, handOff: { pending in … })` schließt den Ablauf nach dem
  Foto; die App zeigt `PendingScan.state` (running, done, rejected, failed mit `retry()`) z. B. als Karte auf „Heute“.
  Tippt der Nutzer auf das fertige Ergebnis: `ScanFlowView(config:, resuming: pending, onClose:) { result in … }` zeigt die
  Ergebnis-Seite der App mit vollem `ScanResult`, ohne zweite Auswertung.
  Kamera verweigert fotografieren: `-shotCamera denied` (ohne `-shotScan`; braucht Zugang zur Kamera wie die übrigen Kamera-Fotos der App, sonst erscheint die Bezahlseite).
- **Bezahlen (A1 bis A4, A6):** in der Regel mindestens eine Gratis-Auswertung (`freeScans: 0` nur nach Entscheidung des Inhabers je App, z. B. GainPlate: Auswertungen nur im Gratis-Test oder mit Premium; Fragebogen, Kamera und Einstellungen zeigen dann keinen Gratis-Zähler, der Foto-Knopf führt zur Bezahlseite); bei `.planThenPaywall` kommt die Bezahlseite
  einmal nach dem ersten Ergebnis, kein zweites Angebot. Preis auf dem Kauf-Knopf, Abbuchungstag als Datum,
  Jahresabo vorausgewählt. Preis-Hinweis schon auf der letzten Fragebogen-Seite. Kündigen im Profil erklärt.
- **Datenschutz-Satz (A17):** steht an der Kamera und im Zustimmungs-Bildschirm. Apps schreiben nicht mehr pauschal
  „deine Daten bleiben auf dem iPhone“, sondern: Foto wird nur zur Auswertung übertragen und nicht gespeichert,
  alles andere bleibt lokal.
- **Schlechte Fotos (A10):** zu dunkle oder unscharfe Fotos fängt der Kern vor dem Verschicken ab (mit Tipp und
  „Trotzdem auswerten“). Abschalten: `ScanFlowConfig(checksPhotoQuality: false)`.
- **Gleiche Fotos, gleiches Ergebnis (A9):** Ergebnisse werden je Foto 14 Tage auf dem iPhone gespeichert; ein
  gespeichertes Ergebnis kostet keine Gratis-Auswertung. Der Proxy verlangt von jedem Rezept gleichbleibende Antworten.
- Kontrollfotos und andere Abläufe, die nie etwas kosten sollen: `ScanFlowConfig(isFreeOfCharge: true)` (startet auch
  ohne Abo und nach verbrauchten Gratis-Auswertungen, zählt nicht mit).
- Vorhandene Bilder statt Kamera: `ScanFlowView(config:, presetImages: [bild], …)` (Standbild aus Video, altes Foto).
- Kein künstliches Warten mehr bei der Auswertung; der Fragebogen speichert nach jeder Frage.

Diese Bausteine muss jede App selbst einbauen (in ihrer Ergebnis-Ansicht, in eigener Anordnung):

| Messlatte | Baustein | Kurz |
| --- | --- | --- |
| A7 | `EstimateRange(low:high:typical:caption:style:format:)`, `ConfidenceBadge(_:reason:style:)`, `Confidence` | Spanne statt einer Zahl; Stufe „recht sicher / mittel sicher / unsicher“. `Confidence` liest "high/medium/low" direkt aus dem Rezept. |
| A8 | `ReasonRow(_:because:systemImage:confidence:)` | Aussage mit „Weil: …“ |
| A13 | `SourceNote(.estimated / .verified / .calculated, source:asOf:)` | trennt KI-Schätzung, belegten Wert und Rechnung auf dem Gerät; mit Quelle und Stand |
| A14 | `NextStepCard(title:detail:actionTitle:action:)` | der eine nächste Schritt |
| A10 | `ScanFlowView(..., rejection: { output in ... })` | `ScanRejection(tip:)` zurückgeben, wenn das Motiv nicht passt; der Kern zeigt Tipp und „Neues Foto“ |
| A11 | `CorrectionSheet(fields:onSubmit:)` + `scan.reanalyze(_:)` | Nutzer ergänzt Marke, Menge usw.; dasselbe Foto wird neu ausgewertet (höchstens dreimal, kostet nichts). Der Proxy reicht die Angaben an jedes Rezept weiter, am Rezept ist nichts zu ändern. |

Beispiel für A11 in der Ergebnis-Ansicht:

```swift
.sheet(isPresented: $showCorrection) {
    CorrectionSheet(fields: [CorrectionField(label: T("result.brand"), value: scan.output.item.brand)]) { changes in
        scan.reanalyze(changes)
    }
}
```

Damit sich die Apps unterscheiden: `style` je Baustein bewusst wählen (`ConfidenceBadge`: `.pill`, `.dots`, `.meter`;
`EstimateRange`: `.text`, `.bar`) und die Bausteine unterschiedlich anordnen.

### Gleich ehrlich, aber nicht gleich aussehend (Apple 4.3)

Die Aussage ist in jeder App dieselbe, Form und Wortlaut nicht. Jede App wählt deshalb:

- Aufbau der Zustimmungs-Seite: `LayoutVariants(consent: .rows / .cards / .panel)` (ohne Angabe passend zur Bezahlseite).
- Platz des Datenschutz-Satzes an der Kamera: `LayoutVariants(privacyLine: .belowShutter / .belowTitle)`.
- Eigene Wortlaute für Kern-Texte über `AppConfig(texts: ["consent.title": T("…"), …])`. Wichtige Schlüssel:
  `consent.title`, `consent.send.title` (%@ = Name des KI-Dienstes, muss bleiben), `consent.send.detail`,
  `consent.local.title`, `consent.local.detail`, `consent.control.title`, `consent.control.detail`, `consent.agree`,
  `capture.private`, `onboarding.price` (%1$d, %2$@, %3$@), `onboarding.price.free` (%d), `settings.cancel.help`,
  `settings.cancel.helpFree`, `quality.dark.tip`, `quality.blurry.tip`, `rejection.title`, `trust.confidence.high/medium/low`.
  Inhaltlich darf nichts wegfallen: Name des Dienstes, „nur zur Auswertung“, „wir speichern das Foto nicht“,
  „alles andere bleibt auf dem iPhone“, Widerruf im Profil.
- Ausführung und Anordnung der Ergebnis-Bausteine (`style`, Reihenfolge, eigene Überschriften).

## Stand der Wünsche an den Kern (28.11.2026)

Erledigt: einmalige Erinnerungen (`Reminders.scheduleOnce(id:at:…)` und `…afterDays:hour:…`), zweiter Knopf beim
aktuellen Fahrplan-Schritt (`RoadmapStep(secondaryTitle:secondaryAction:)`), eigener Hinweistext
(`MedicalDisclaimer(text:)`), Adresse „Inserat aufgeben“ je Marktplatz (`Marketplace.sellURL`),
Preise mit Nachkommastellen (`PriceHero(estimate:caption:cents: true)`), eigenes Symbol je Fahrplan-Schritt
(`RoadmapStep(systemImage:)`), Schließen-Knopf (`HelpResourcesView(onClose:)`), Einwilligung vor dem ersten Foto
(Zustimmungs-Bildschirm, siehe oben), Frontkamera (`ScanFlowConfig(startsWithFrontCamera: true)`; ein Knopf zum
Wechseln der Kamera ist jetzt in jeder App da).

Noch offen (Kern-Runde 2): Live-Preis in `MarketComparison`, Schritt vor der Kamera, Text-Modus ohne Foto,
Fotos nachträglich umsortieren oder ergänzen, Vorher-Foto als Überlagerung in der Kamera, Nachschritt für Rezepte im Proxy.

## Kern-Runde 2, Teil 1: Hilfen für Tests und Bildschirmfotos

| Was | Wie |
| --- | --- |
| Bezahlseite mit Preis im Foto | Geschieht von selbst: Bei `-showPaywall YES` zeigt die Seite Beispielpreise (29,99 € Jahr mit der Testlänge aus `trialDays` des Rezepts, Standard 7 Tage, und 4,99 € Monat, falls angelegt; eigene geplante Preise mit `SubscriptionConfig(…, sampleYearlyPrice: 19.99, sampleMonthlyPrice: 2.99)`), wenn Apple im Simulator keine Abos liefert. Darunter steht „Beispielpreise“. Kaufen geht damit nicht. |
| Foto statt Kamera im Simulator | Startargument `-qaPhoto <Name>`: Bild aus der App (Bilder-Katalog oder Dateiname) oder vollständiger Dateipfad; mehrere mit Komma. Zustimmung und Foto-Prüfung laufen wie echt. Nur in Debug-Builds. |
| Echtes Foto im Ergebnis-Bildschirmfoto | Ein freies Foto mit dem Namen `demo-scan` (jpg, png oder Bilder-Katalog) in die Resources der App legen, z. B. `Resources/DemoPhotos/demo-scan.jpg`. `-shotScan YES` wertet dann dieses Foto aus statt der Farbfläche. `-qaPhoto` hat Vorrang. Nur in Debug-Builds. |
| „Heute“ verschieben | Startargument `-qaDateOffset <Tage>`. Wirkt überall, wo die App `CoreClock.now` statt `Date()` benutzt (Serien und Abzeichen des Kerns tun das schon). Apps stellen ihre eigenen Stellen selbst um. Nur in Debug-Builds. |
| Datenschutz-Sätze | `scripts/check_strings.py` warnt bei Sätzen wie „Alles bleibt auf deinem iPhone“. Richtig ist: „Ergebnisse und Verlauf bleiben auf deinem iPhone“, das Foto geht zur Auswertung an den KI-Dienst. |
| Datenweg (Messlatte 3.0) | Ohne Zustimmung verschickt `core.analysis` nichts, egal von wo die App auswertet (Fehler `consentMissing`). Kern-Tests belegen: kein Aufruf vor Zustimmung und nach Widerruf, keine Ortsangaben im Foto; Proxy-Test belegt: nichts im Protokoll, auch nicht im Fehlerfall. |
| Not-Schalter | Im Proxy `DISABLED_APPS = "kennung1,kennung2"` (oder `*`) in `proxy/wrangler.toml`: Die App zeigt „Die Auswertung macht gerade eine kurze Pause“, es geht kein Foto an den KI-Dienst, der Versuch zählt nicht. |
| Herkunft je Ergebnis | Der Proxy liefert `meta` (Dienst, Modell, Rezept-Fassung) mit; es liegt mit dem Ergebnis im Speicher des Kerns auf dem Gerät. Rezepte können `version: "2"` angeben. |
| Kauf ohne Abo (vorerst in keiner App einschalten) | Entscheidung des Inhabers vom 28.11.: Standard für alle Apps bleibt 7 Tage kostenlos testen, danach Abo, kein Wochenabo. Der Baustein ist nur vorbereitet und ohne Angabe abgeschaltet. `SubscriptionConfig(yearlyID: ..., oneTime: OneTimeOffers(passID:, passDays:, packID:, packScans:, lifetimeID:))` oder ganz ohne Abo `SubscriptionConfig(oneTime: ...)`. Zugang auf Zeit (Apple: Abo ohne automatische Verlängerung), Paket mit Auswertungen (verbrauchbar, gilt auf diesem iPhone), Einmalkauf für immer (nicht verbrauchbar). Die Bezahlseite beschriftet sie mit „einmalig, kein Abo“ und stellt sie vor die Abos (`listedFirst`). Die Produkte müssen in App Store Connect mit denselben Kennungen angelegt sein. |
| Mehrere Rezepte in einer App | `ScanFlowConfig(recipeID: "listing")` bzw. `core.analysis.analyze(..., recipeID:)`: Der Vermittler nutzt dann dieses Rezept, der Ergebnis-Speicher trennt nach Rezept. Jede App darf jedes Rezept aufrufen. |
| Modell je Rezept | Im Rezept `model: "strong"` (nutzt `OPENAI_MODEL_STRONG`, solange das leer ist weiter das Standard-Modell) oder gezielt je Rezept per Einstellung `MODELS = '{"correction":"..."}'` in `proxy/wrangler.toml`. Standard bleibt das günstige Modell; ein stärkeres Modell ist eine Geldentscheidung des Inhabers. Die Antwort nennt das benutzte Modell (`meta.model`). |
| Kleine Schrift lesen | App: `ScanFlowConfig(sendsFineDetail: true)` lädt 2048 statt 1280 Pixel hoch. Rezept: `detail: "high"` lässt das Modell genauer hinsehen (etwas teurer je Auswertung). Für Briefe, Schularbeiten, Zutatenlisten, Etiketten. |
| Eigener Hauptbildschirm und Ablauf | Der Kern erzwingt weder `TabShell` noch `ScanFlowView`: `CoreRoot(main:)` nimmt jede Ansicht, und eine App kann `core.analysis.analyze` in einem eigenen Ablauf aufrufen (Beispiel Entdeckerfuchs). Pflicht bleiben nur Zustimmung (`core.hasAIConsent`/`giveAIConsent`), Zugang (`core.gate`) und die Bezahlseite des Kerns. |
| Text statt Foto | `core.analysis.analyze(Typ.self, text: "...", context:, recipeID:)`. Das Rezept muss `allowsTextOnly: true` setzen; der Text steht im Rezept unter `context.description`. Für Eintragen per Text (GainPlate), Küchenhelfer (Restlos), Fragen ohne Foto. |
| Rückfrage zum Ergebnis ohne Foto | `core.analysis.followUp(Typ.self, question: "Ist das auch für Kinder geeignet?", previousResult: "Produkt: …; Urteil: …; Gründe: …", context:, recipeID:)`. Schickt nur die Frage und eine kurze Zusammenfassung des letzten Ergebnisses (höchstens 2.000 Zeichen), kein Foto. Das Rezept braucht `allowsTextOnly: true` und im Schema ein Textfeld `answer`. Am besten ein eigenes kleines Rezept `<app>-frage`. Ins Datenblatt der App schreiben, dass Frage und Zusammenfassung übertragen werden. |
| Offen bleibt offen (Messlatte Nr. 37) | `ResultState` (`.open`, `.confirmed`, `.unclear`) einmal am Eintrag speichern, Startwert `ResultState.afterAnalysis(confidence)`. Jede Ansicht liest ihn von dort: Zeichen `ResultStateBadge(state)`, Zählung `ResultTally(states).text` („5 Einträge, 3 bestätigt, 2 noch offen"), Zusatz hinter Summen `ResultTally(states).sumNote`. In feste Summen, Statistik und Ziele nur Einträge mit `state.countsAsCertain`, oder die Summe trägt den Zusatz. |
| Familie Verkaufen (aus Wiederwert) | `Pricing/SaleFlow.swift`, nur Modell und Logik, kein Aussehen. Das eigene Modell der App erfüllt `SellableItem` (Stufe `SaleStep`, Preis, `AskingPriceOrigin`, Daten). Dann gibt es: Stapel `SaleStack.groups(items)` mit `SaleStackStatus` (Angaben prüfen, Inserat fertig, Online, Verkauft), Ladenhüter `SaleStack.staleSuggestion(…)`, Preis-Texte `SalePrice.text` / `sumText` („ca.“, solange nicht bestätigt), Plattform `SalePlatform` (Titellänge, Hashtags, Seite „Artikel einstellen“, Gebühren über `marketplace`, `preselected(lastUsed:recommended:)`), Angaben `ListingFact` und `ListingRules.isBacked` (nur Belegtes ins Inserat), `shorten`, `hashtags`, `applying(edits)`, Rückblick `SalesReview.week` / `monthly` / `csv`. Zum Übergeben `HandoverBar`, zum Nachrechnen `Marketplace.proceeds`. Wichtig für alle neuen Kern-Typen: Namen wählen, die es in keiner App gibt, sonst werden die Tests dieser App mehrdeutig. |
| Werte für ein Widget teilen | Modul `PhotoCoreShared` (in `project.yml` zusätzlich `- package: PhotoCore` mit `product: PhotoCoreShared`, bei App und Widget). `SharedSnapshot(appGroup: "group.com.nielspiter.<app>")`: Die App schreibt (`update { $0.set(420.0, for: "kcalLeft") }`, zeichnet das Widget neu), das Widget liest (`double("kcalLeft")`, `isFromToday()`; bei alten Werten „App öffnen" zeigen). Braucht die Fähigkeit „App Groups" bei App und Widget. Noch offen: Das Hochladen zu TestFlight signiert bisher ohne eigene Berechtigungen; vor der ersten App mit Widget muss das mit dem Apple-Einrichtungs-Strang erprobt werden. |
| Gewicht aus Apple Health lesen | Modul `PhotoCoreHealth` (`product: PhotoCoreHealth`), nur in Apps einbinden, die es nutzen. `await HealthReader.latestBodyMass()` gibt Kilogramm und Datum oder `nil`; liest nur, schreibt nie. Braucht die Fähigkeit „HealthKit", den Text `NSHealthShareUsageDescription` und einen Eintrag im Datenblatt. Gleicher offener Punkt bei der Signierung wie beim Widget. |
| Wasserwaage in der Kamera (gleicher Winkel bei jedem Foto) | `ScanFlowConfig(showsLevel: true)`. Eine Linie zeigt die Neigung und wird grün, wenn das iPhone gerade ist; flach gehalten (Oberkopf, Teller) erscheint ein Ring. Passt zu `referenceImages` (durchscheinendes Vorher-Foto). Braucht keine Erlaubnis und keinen Eintrag im Datenblatt, der Lagesensor wird nur auf dem Gerät gelesen. Im Simulator unsichtbar; für das Belegfoto `-shotLevel YES`. |
| Schwebende Menüleiste mit Wort unter jedem Zeichen | `TabShell(..., labelsAllTabs: true)`. Nur für die Ausführung `.floating`: jedes Zeichen bekommt ein kurzes Wort darunter, der aktive Reiter bleibt farbig hinterlegt. Titel kurz halten (ein Wort). |
| Kauf-Prüfung im simulierten App Store (Preise, Gratis-Tage, Kaufen, Wiederherstellen, Ablauf) | Gemeinsamer Test `qa/StoreTests/StoreFlowTests.swift`. Einbinden: `python3 scripts/qa_storekit.py Apps/<Name> Apps/<Name>/Config/Store.storekit` ausführen und die Datei einchecken; im Test-Ziel der `project.yml` unter `sources` die Zeilen `- path: ../../qa/StoreTests` und `- path: Config/Store.storekit` mit `buildPhase: resources` ergänzen (Vorlage: `Apps/GainPlate/project.yml`). Läuft dann bei jedem Bau der App mit. Die Datei ist nur für Tests; echte Preise stehen in App Store Connect. Nach einer Änderung von Produkt-Kennungen oder Gratis-Tagen neu erzeugen. |
| Rettungsweg: Foto behalten, wenn die Auswertung scheitert | `ScanFlowView(config:, onFailure: { failure in … }, fallback: ScanFallback(title: "Von Hand abschließen") { failure in … }, onClose:)`. `onFailure` kommt bei jedem gescheiterten Versuch (kein Netz, Zeitüberschreitung, Dienst pausiert) und bei jedem abgelehnten Foto, mit `failure.images`, `failure.reason` und `failure.userDescription`. `failure.captureID` bleibt bei „Noch einmal versuchen“ gleich: Entwurf unter dieser Kennung speichern, dann entsteht kein Doppeleintrag. Klappt ein neuer Versuch, trägt `ScanResult.captureID` dieselbe Kennung: Entwurf durch das Ergebnis ersetzen. `fallback` zeigt einen zusätzlichen Knopf auf dem Fehler-Bildschirm; die App schließt den Ablauf danach selbst. Ein gescheiterter Versuch verbraucht keine Gratis-Auswertung. Ohne diese Angaben verhält sich der Ablauf wie bisher. |
| Anderer Weg ohne Foto auf dem Kamera-Bildschirm („Anders eintragen“) | `ScanFlowConfig(…, alternateEntry: AlternateEntry(title: "Anders eintragen") { … })`. Zeigt eine sichtbare Zeile unter dem Auslöser und eine Taste, wenn die Kamera verweigert oder nicht vorhanden ist. Im Rückruf schließt die App den Ablauf selbst und öffnet ihr eigenes Blatt. |
| Entfernung zum Motiv mitmessen (LiDAR hinten, TrueDepth vorn), z. B. für die Portionsgröße | `ScanFlowConfig(…, measuresDepth: true, depthContext: { reading in … })`. Die Messung (`DepthReading`: `centerDistance`, `sceneSize`, `isReliable`, `coverage`) bleibt auf dem iPhone; übertragen wird nur, was `depthContext` zurückgibt (im Datenblatt der App nennen). Auch in `ScanResult.depth`. Ohne Sensor, im Simulator und bei Fotos aus der Mediathek gibt es keine Messung: Die App muss ohne sie genauso funktionieren. Nur am echten iPhone prüfbar. |
| iPad (App mit `TARGETED_DEVICE_FAMILY` "1,2") | Der Kern hält Fragebogen, Bezahlseite und die ruhige Menüleiste (`.quiet`) in einer lesbaren Spalte in der Mitte (`ReadableLayout.column` 700 pt, Leiste 560 pt); eigene Seiten der App nutzen `.readableWidth()`. Die Kamera dreht Vorschau und Foto auf dem iPad mit dem Gerät. Offen: Die anderen Menüleisten (`.dock`, `.floating`, `.classic`) und die Wasserwaage sind nicht fürs iPad angepasst; auf einem echten iPad prüfen, auch ob ab iPadOS 18 oben keine zweite System-Leiste erscheint. |
| Strenge Gestaltung „Anmutung eines Marktführers“ (docs/design/PREMIUM_LEITFADEN.md) | `Theme.premium(accent: …)` statt `Theme(…)`: eine Akzentfarbe ohne Verlauf, Systemschrift, Karten Radius 16 ohne Schatten, Haupttaste Radius 12 und mindestens 50 hoch (`.buttonStyle(.primary)`), zweite Taste neutral (`.secondary`), ruhige Menüleiste (`shell: .quiet`), ruhiger Analyse-Moment und ruhige Bezahlseite. Bausteine in `Design/Premium.swift`: Maße `PremiumMetrics` (16 außen, 8 eng, 12 Zeile, 24 Abschnitt), Textrollen `.textRole(.title / .figure / .body / .bodyStrong / .note)`, Zahl mit Einheit `FigureText("2.450", unit: "kcal")`, gruppierte Liste `GroupedSection("Heute") { GroupedRows(eintraege) { GroupedRow(…) } }`, Rand-Zustände `StateNotice(.empty / .loading / .error / .offline, title:…)`, Verlauf `TrendChart(points:, latestText:, caption:, emptyText:)` (Lücken bleiben sichtbar, eine Messung ist ein Punkt), Dauern `Motion`. Kontrast prüfen mit `Theme.contrast(accent, onAccent) >= 4.5`. Apps ohne `Theme.premium` sehen aus wie bisher. |
| Rückfrage zum Ergebnis | In der Ergebnisansicht `scan.ask("Warum ist das falsch?")`; die beantwortete Frage steht danach in `scan.question`. Das Rezept braucht im Schema ein Textfeld `answer` (leer lassen, wenn keine Frage gestellt wurde). Zählt wie Neu-Auswerten (höchstens drei Mal je Foto, kostet keine Gratis-Auswertung). Eine Lösung für alle Apps (Rotstift, Briefklar, Wandklar, Fundwert). |
| Vorlage in der Kamera | `ScanFlowConfig(referenceImages: [letztesFoto])`: Das frühere Foto liegt durchscheinend über dem Kamerabild (eines je Aufnahme), mit Knopf zum Aus- und Einblenden. Für Vorher-Nachher-Apps. |
| Sofort auswerten | `ScanFlowConfig(autoAnalyzeAfterFirstShot: true)`: Nach dem ersten Foto startet die Auswertung ohne zweiten Fingertipp. Gibt es `extraShots`, zeigt die Kamera vor dem Auslösen den Knopf „Weitere Fotos“; wer ihn antippt, nimmt die Zusatzfotos wie gewohnt auf. |
| Schwärzen vor dem Senden | `ScanFlowConfig(redaction: RedactionConfig())`: Nach der Aufnahme kommt eine Vorschau. Zeilen mit „Name“, „Klasse“, „Datum“ im oberen Drittel sind schon überdeckt (Texterkennung auf dem iPhone), der Nutzer zieht weitere Balken mit dem Finger und entfernt Balken durch Antippen. Gesendet und an die Ergebnisansicht gegeben wird nur das geschwärzte Foto. Für Briefe: `RedactionConfig(keywords: RedactionConfig.letterFields, searchedTopShare: 1)`. Die Erkennung ist eine Hilfe, keine Garantie: Im Datenblatt „Namen werden nach Möglichkeit überdeckt, du prüfst die Vorschau“ schreiben, nicht „Namen werden nie gesendet“. Mit `autoAnalyzeAfterFirstShot` verträgt es sich: Die Vorschau kommt trotzdem. |
| Ruhiger Analyse-Moment | `LayoutVariants(discovery: .calm)`: Foto, ein Satz, schmaler Balken. Die Mindestanzeige beträgt für alle Varianten nur noch 0,4 Sekunden (kein künstliches Warten, Messlatte A5). |
| Ruhige Bezahlseite | `LayoutVariants(paywall: .calm)`: kein Farbverlauf, Vorteile als schlichte Liste, darunter gut sichtbar der Tag der ersten Abbuchung, die Erinnerung, was gratis bleibt (`PaywallContent(freeNote:)`, sonst die Zahl der Gratis-Auswertungen) und der Hinweis aufs Kündigen. |
| Übergabe an andere Apps | `HandoverBar(text:images:shareTitle:onShared:)`: Teilen (Fotos und Text, Text liegt dabei schon in der Zwischenablage), „Text kopieren“, „Fotos sichern“. Einzeln: `ShareSheet(items:)`, `Handover.copy(_:)`, `Handover.saveToPhotos(_:)`. „Fotos sichern“ erscheint nur, wenn die App in der `project.yml` `NSPhotoLibraryAddUsageDescription` gesetzt hat. |
| Fotostudio (Motiv freistellen) | `PhotoStudioView(image:) { studiofoto in … }` als Blatt, oder direkt `await PhotoStudio.cutout(foto, backdrop: .white)`. Läuft nur auf dem iPhone (Vision), nichts wird verschickt. Im Simulator kommt `nil` zurück (dort zeigt das Blatt den Hinweis „kein klares Motiv“), also auf einem echten Gerät prüfen. |
| Kamera-Knopf in einem Bereich ausblenden | `TabShell(…, hidesScanButtonOn: ["home"], onScan: …)`: In diesen Bereichen fehlt der schwebende Kamera-Knopf, wenn der Bereich selbst schon groß zur Kamera führt. Für Unterseiten in einem `NavigationStack`: `.hidesShellScanButton()` an der Seite. Wirkt bei `.floating` und `.classic`; der Mittelknopf von `.dock` bleibt. |
| Mittelknopf mit Wort | `TabShell(…, scanTitle: "Erfassen", …)`: Bei der Leiste `.dock` steht das Wort unter dem Mittelknopf. |
| Reihenfolge im Profil | `CoreSettingsView(appSectionFirst: true, onDeleteAllData: …) { … }`: eigene Einstellungen der App vor dem Abo-Block (`false` = danach, weglassen = wie der Aufbau der App). |
| Fragebogen, Mehrfachauswahl | Kästchen mit Häkchen und der Hinweis „Mehrere möglich“ kommen von selbst. `OnboardingOption("nichts", title: …, isExclusive: true)` schließt die anderen Antworten aus (die Kennung `none` tut das immer). `OnboardingQuestion(…, isSkippable: true)` zeigt „Überspringen“ (nie beim Geburtsjahr). |
| Begrüßung mit echtem Beispiel | `OnboardingQuestion(id: "start", title: …, kind: .showcase(imageName: "demo-englisch.jpg", lines: [ShowcaseLine("go → went", detail: "simple past")], footnote: "3 Auswertungen gratis"))`: ein freies Foto aus der App, darunter zwei bis drei Ergebniszeilen, darunter ein kleiner Satz. Ersetzt Symbol und Checkliste auf der ersten Seite. Das Beispiel muss ein echtes Ergebnis der App sein, nichts Geschöntes. |
| Profil, Hilfe | Neuer Abschnitt „Hilfe“ mit Kontakt, Sprache und „Begrüßung neu starten“ (Antworten und Ergebnisse bleiben erhalten). |
| „Dir bleibt“ je Marktplatz | `Marketplaces.vinted.proceeds(price: 30, sellerShipping: nil)` liefert Gebühr, Porto, `net` und `isShippingOpen`; `.text()` ergibt „Dir bleiben 27,50 €“ bzw. „…, Porto noch offen“. Unbekanntes Porto wird nie still als 0 gerechnet, außer der Käufer zahlt es dort üblicherweise. |
| Schild am Jahresabo | „Günstiger pro Monat“ erscheint nur, wenn Jahrespreis geteilt durch zwölf unter dem Monatspreis liegt. „Bester Preis“ gibt es nicht mehr. Bei sehr großer Schrift scrollt der Kaufbereich der Bezahlseite mit. |
| Zustimmung zur KI-Auswertung | Drei gleich große Aussagen (was wird gesendet, an wen, was bleibt auf dem iPhone), Einzelheiten unter „Mehr dazu“. Neue Text-Schlüssel `consent.what.*`, `consent.who.*`, `consent.stays.*`, `consent.details*`; die alten `consent.send/keep/local/control` werden nicht mehr gezeigt. |
| Abzeichen anders zeigen | `BadgeGrid` ist nur eine fertige Ansicht. Eine App kann stattdessen `BadgeStore` (öffentlich: Abzeichen, erreicht ja/nein) in einer eigenen Ansicht darstellen. |

## Regel zum KI-Modell (Entscheidung des Inhabers, 29.11.2026)

Bis zur Veröffentlichung läuft die Foto-Auswertung aller Apps mit dem günstigen heutigen Modell. `OPENAI_MODEL` bleibt,
`OPENAI_MODEL_STRONG` bleibt leer, `MODELS` bleibt leer. Kein Umschalten, auch nicht für eine einzelne App. `model: "strong"`
darf im Rezept stehen bleiben, damit es später ein Handgriff ist; es wirkt nicht, solange kein stärkeres Modell eingetragen ist.
Vor dem Einreichen einer App geht die Modellwahl mit Zahlen (Qualität, Kosten je Auswertung) neu an den Inhaber.

Erwünscht sind Verbesserungen, die nichts kosten: Auswertung ohne Zufall (Standard im Vermittler, `deterministic`),
Nachschritt `finalize` im Rezept und feste Tabellen, aus denen Zahlen (Preisspanne, Kalorien) nach Regel gerechnet werden,
statt sie dem Modell zu überlassen.
