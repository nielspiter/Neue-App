# GainPlate gegen die Messlatte: achte vorläufige Bewertung (9.12., nach GP-0258 bis GP-0268)

Unabhängige Durchsicht, nur gelesen. Kein Gerät, kein Mac, kein Foto angesehen, kein KI-Lauf. **Zwischenstand.**

- **Maßstab:** `docs/MESSLATTE.md` auf `cznay1` (`2af6d2ad`), Fassung 3.2 mit Nr. 33, 38a und Freigaberegel Nr. 11.
  Soll: `Apps/GainPlate/SOLL.md` (Masterplan Nr. 1, P1–P11, V1–V3, X1–X8). Zählweise wie 1400/1530/1945.
- **Code-Stand:** `claude/project-thread-rszyxa` bei `4c15a8a3` (GP-0268, 9.12. 05:34 +0100). Letzter Code mit
  Wirkung: `82ae104c` (GP-0266, 05:15). `4c15a8a3` ändert in `Sources` nur einen Kommentar (`Z2MiddleCamera.swift:7-8`).
- **Neu seit 19:45 (`937401ba`):** GP-0250 bis GP-0256 (`91f21336` … `5725ecac`, Texte, Datenblatt, Doku), GP-0258
  (`179b819c`), Kern PR 525 (`d9cf6294`), GP-0261 (`f2076163`), Kern PR 529 (`1bc68d83`), GP-0265 (`df8b48b4`),
  Kern PR 533 (`fddbc686`), GP-0266a (`84a72d1c`), GP-0263 (`de1ffa65`), GP-0266 (`82ae104c`), GP-0267 (`56eade16`),
  GP-0268 (`4c15a8a3`). Alle mit `[skip ci]`.
- **CI:** Kein Lauf auf `4c15a8a3` selbst. Nachweis-Lauf **48227123467** (CI, success, Zweig
  `claude/gp-0267-tipps-drei-lauf`, Kopf `f5c03673`): „App bauen (GainPlate)“ grün, mit UI-Tests im Schema. Unterschied zu
  `4c15a8a3` in `Sources/Tests/project.yml`: nur Kommentare und das Herausnehmen von `GainPlateUITests` aus dem Haupt-Schema
  (`git diff f5c03673 4c15a8a3`). „Kern-Tests“ in diesem Lauf: übersprungen.
  Kern-Tests zu PR 529/533 liefen grün nur auf Lauf-Zweigen (48195085328 `…-qa-ausloeser-lauf`, 48204376386
  `…-qualitaet-vo-lauf`); beide Zweige haben in `CaptureView.swift`/`ScanFlow.swift` einen anderen Stand als rszyxa.
  Am PR-Kopf von 529 und 533 war „Kern-Tests“ übersprungen, bei 525 grün. **Der zusammengeführte Kern-Stand ist ohne
  Kern-Tests-Lauf.**
- **Belegfotos:** Bei der Durchsicht galt Lauf 48198611497 (Stand `c7e04cf3`, 107 Fotos). **Nachtrag Konto 1 (9.12. 05:45):**
  Inzwischen liegt Lauf 48229555787 am Stand `4c15a8a3` vor, abgelegt mit `0d01ea2d`, 110 Fotos inkl.
  `privat-gp0266-heute-karte-s2-hell/-dunkel/-xxl`, Namen im Protokoll geprüft (LIESMICH-PR 550). Die Fotos sind damit neuer
  als der Code (Bedingung 2), aber weiter ungesehen (Bedingung 1). Die Punkte ändert das nicht.

## 0. Zählen die Fotos?

| Bedingung | Stand | Beleg |
|---|---|---|
| 1. Gesehen | nein | `LIESMICH.md:11` „Foto vorhanden, Inhalt ungeprüft“ |
| 2. Neuer als der letzte App-Code | **nein**. Fotos am Stand `c7e04cf3`; danach App-Code GP-0263 (`Booking.swift`), GP-0266 (Karte auf „Heute“, sichtbare Änderung in Stufe 2) und Kern 529/533 | `git log c7e04cf3..4c15a8a3 -- Apps/GainPlate/Sources Packages` |
| 3. Ablage | Bilder in `qa/privat/`, LIESMICH unter `docs/qualitaet/GainPlate/` | wie bisher |

Ergebnis: kein Punkt aus Fotos. Die neuen Fotozeilen der Karte (`screenshots.txt` `privat-gp0266-heute-karte-s2-*`) sind
noch in keinem Lauf.

## 1. Prüfung GP-0266 (Karte trägt direkt ein)

Weg im Code: Karte zeigt bei `.done` und `isFood` eine Zeile mit Name, „ca.“-kcal, „ca.“-Eiweiß
(`NewTodayView.swift:422-424`, `Z2CardBook.swift:17-22`) und „Ins Tagebuch eintragen“ (`NewTodayView.swift:485-491`).
Der Tipp setzt einen Einmal-Auftrag und öffnet die Ergebnis-Seite (`RootView.swift:80-84`). Die Seite liest den Auftrag
in `onAppear` und ruft nach 0,3 s dieselbe `save()` wie der Knopf (`MealResultView.swift:153-159`).

### Geprüft und in Ordnung

| Frage | Ergebnis | Beleg |
|---|---|---|
| Doppelt gebucht? | Nein. `save()` prüft `!saved` (`MealResultView.swift:1213`), `book()` dazu `BookingGuard.claimDraft` (`:1224`); die Karte öffnet nur, wenn nicht schon gebucht (`RootView.swift:81`); nach dem Buchen nimmt `finishResume` die Karte weg (`RootView.swift:176-180`, `PendingMeals.swift:85-89`). | Code |
| Bleibt der Auftrag hängen? | Im Normalfall nein. Er wird nur direkt vor `resumeScan = pending` gesetzt (`RootView.swift:81-83`). Eine `.done`-Karte startet die Seite immer in `.result` (`ScanFlow.swift:340-345`); dort gibt es keine Bezahlseite und keine Zustimmung (`ScanFlow.swift:351-367`). Abgelehnt/kein Essen: keine Eintragen-Taste (Karte `.rejected`, Kern gibt bei `rejection` `.rejected` zurück, `RootView.swift:141`, `ScanFlow.swift:670`). | Code |
| `ScreenshotSupport.booksResult` | Dann wird der Auftrag nie gelesen (`else if`, `MealResultView.swift:153-156`). Folgenlos: `booksResult` gilt für den ganzen Fotolauf, der Auftrag liegt nur im Arbeitsspeicher (`Z2CardBook.swift:25`). | Code |
| Schutzfall / zahlenarm | Karte zeigt nur den Namen. `todayDayCard` und `photoResult` werden in `ProtectionGate.display` gleich behandelt (keine der beiden in `hiddenInProtection` oder `numberNeutral`, `ProtectionGate.swift:120-151`); `summary(showsNumbers: false)` gibt nur den Namen (`Z2CardBook.swift:19`). | Code, Test `Z2Gp0266CardBookTests:16-18` |
| Tagesgrenze / Quote | Unverändert richtig. Gezählt wird bei der Auswertung (`RootView.swift:135-140`, `ScanFlow.swift:672-675`), nicht beim Buchen; der Wiedereinstieg startet in `.result` ohne neue Auswertung. | Code |
| Stimmt die Zahl auf der Karte mit dem Gebuchten? | Ja, solange nichts geändert wird. Karte: `output.total`. Gebucht: Summe der Posten × Portion 1 + Fett `nil` (`MealResultView.swift:108-124`, `:1178-1197`). Der Vermittler setzt `total` = Summe der Posten (`proxy/src/recipes/gainplate.ts:287-290`); `DemoMeal.json` ebenso (750/72/12/46, nachgerechnet). Öl steckt bei normalen Tellern als eigener Posten in den Posten (`gainplate.ts:118`). Beide Anzeigen runden mit `ApproxDisplay.kcalText` (`Z2CardBook.swift:20`, `MealResultView.swift:569`). | Code |
| Fett-Frage übersprungen: ändert das die Werte? | Nein. Die Ergebnis-Seite bucht ohne Antwort genauso (`save()` ohne Sperre, `MealResultView.swift:995-1000`); Fett bleibt `nil`, Spanne und Stufe wie „Frage offen“. Die Karte bucht also genau das, was ein sofortiger Tipp auf der Seite gebucht hätte. | Code |
| Neue Texte DE/EN | Keine neuen Schlüssel; `book4.log`, `ns.pending.open` vorhanden. `python3 -I scripts/check_strings.py`: „Übersetzungen OK“, keine GainPlate-Warnung. | Lauf hier |
| D237 | `Z2CardBook.isOn` über `SurfaceStyle.isStage2(defaults:)` (`Z2CardBook.swift:12-14`). `git grep surfaceStage2\|stage2DefaultsKey -- Sources`: nur `SurfaceStyle.swift`, Kommentarzeilen und die zwei erlaubten `@AppStorage(... ) = SurfaceStyle.stage2Default` (`NewProfileView.swift:195`, `TestSurfaceSwitch.swift:8`), unverändert seit 19:45. | Code, `Z2Gp0067RawKeyGuardTests` |

### Bestätigte Befunde (Code)

**B-1 (mittel) Ziel der Buchung auf der Karte unsichtbar und nicht an die Karte gebunden.**
Die Ergebnis-Seite nimmt Tag und Platz aus dem globalen `PhotoTarget` oder sonst „heute, Platz nach Uhrzeit“
(`MealResultView.swift:31`, `Booking.swift:175-178`, `Booking.swift:996-1011`). Auf der Seite steht das Ziel im Kopf
(`BookingHeader()`, `MealResultView.swift:231`), über die Karte wird nach 0,3 s gebucht, ohne dass man es sieht.
Fehlerbilder, alle im Code nachvollzogen:
- Karten bleiben bis 7 Tage (`PendingStore.swift:21`) und kommen nach einem Neustart zurück (`PendingMeals.swift:55-66`).
  Ein Teller von gestern Abend landet mit einem Tipp in „Heute“ zum aktuellen Platz. `pending.started` gibt es, wird
  beim Buchen nicht benutzt.
- Karten stehen auf jedem gewählten Tag der Seite „Heute“ (`NewTodayView.swift:128-131`, nicht nach `day` gefiltert).
  Wer auf gestern blättert und dort „Ins Tagebuch eintragen“ tippt, bucht auf heute.
- `PhotoTarget` wird nur in `QuickAddView.swift:399` gesetzt und erst von der nächsten Ergebnis-Seite gelesen
  (`MealResultView.swift:149`). Bei zwei Karten kann die erste das Ziel der zweiten bekommen. Die Kopplung gab es schon
  mit P4; neu ist, dass man es nicht mehr sieht.

**B-2 (mittel, Regel 38a) Karte zeigt die Schätzung ohne den Circa-Hinweis und ohne den Hinweis auf die offene Frage.**
Die Ergebnis-Seite zeigt unter der „ca.“-Zahl den Hinweis `ApproxDisplay.photoHint` (`MealResultView.swift:580`, `:635-639`),
bei offener Frage die Zahl blasser und „q.open.hint“ (`:239-246`), bei sehr grober Schätzung „one.rough“ (`:630-634`). Die
Karte zeigt nur „Name · ca. … kcal · ca. … g Eiweiß“ (`Z2CardBook.swift:17-22`, `NewTodayView.swift:486-490`). Nr. 38a
verlangt den Hinweis „am Ergebnis selbst“. Die gebuchten Werte stimmen (siehe oben); es fehlt die Einordnung vor dem
Speichern. Die Fett-/Portionsfrage (B1.1) wird auf diesem Weg nie gezeigt; ob das gewollt ist, hängt an E7/F5.

**B-3 (niedrig, vorbestehend, durch GP-0266 häufiger) „Stand“ der Schätzung ist der Zeitpunkt des Öffnens.**
`analyzedAt = Date()` beim Anlegen der Seite (`MealResultView.swift:72`), angezeigt als `asOf` (`:262`). Bei Karten
öffnet die Seite später als die Auswertung, bis zu 7 Tage.

**Unsicher (nicht bestätigt):**
- U-1: Wird die Seite in den 0,3 s vor `save()` geschlossen, läuft der verzögerte Aufruf trotzdem
  (`MealResultView.swift:157`). Ob SwiftUI dann noch bucht, ist ohne Gerät nicht klar. Die Seite erscheint als
  Vollbild mit Animation; ein Mensch schließt sie kaum in 0,3 s.
- U-2: Kann `fullScreenCover(item:)` nicht zeigen (gleichzeitige Präsentation), bliebe der Auftrag gesetzt und die nächste
  „Ansehen und eintragen“ würde sofort buchen. Im Code kein Weg dahin gefunden.
- U-3: Mehrere Karten haben je einen Knopf „Ins Tagebuch eintragen“ ohne Bezug im Vorlesetext (`NewTodayView.swift:489`);
  ob VoiceOver die Zeile davor mitliest, nur am Gerät prüfbar.

**Test-Grenzen:** `testViewsAreWired` prüft Quelltext auf feste Zeichenfolgen samt Einrückung
(`Z2Gp0266CardBookTests.swift:37`). Der Tipp-Test (`UITests/FotoBisEintragUITests.swift`) läuft nur im eigenen Schema,
nicht in der normalen CI (`FotoBisEintragUITests.swift:8`, `project.yml` seit `4c15a8a3`); er schützt die 3 also nicht
gegen Rückfall. Er zählt die einmalige Zustimmung nicht mit (`:16-19`, „zweites und jedes weitere Mal“ nach Nr. 33).

## 2. Kurzprüfung der übrigen Änderungen

| Änderung | Befund | Beleg |
|---|---|---|
| GP-0258 Kamera ohne Wege-Reihe ab Bedienungshilfen-Größen | In Ordnung. Leere Reihe nur bei `isAccessibilitySize`; Wege bleiben über das Plus-Blatt. Kein neuer Text. | `Z2MiddleCamera.swift:32-44`, `Z2XxlLayout.swift:13`, `RootView.swift:357-363`, Test `Z2Gp0258XxlCameraRowTests` |
| Kern PR 525 Datenschutz-Satz XXL | Höchstens 96 pt, scrollbar, Satz ungekürzt. Ob 96 pt bei XXXL gut lesbar ist: nur am Foto. | `CaptureView.swift:270-310` |
| GP-0261 Store-Schalter | In Ordnung; ohne Argument wie vorher (`.month`). Nicht `#if DEBUG`, wie alle `-shot…`-Schalter der App (`ScreenshotSupport.swift:9`); kein QA-Schalter im engeren Sinn. | `Z2StoreShots.swift`, `Z2CalendarSheet.swift:17-23`, `NewTodayView.swift:295-301`, `NewProgressView.swift:85, 117-119` |
| GP-0263 `CameraGate` mit `-qaShutter` | In `#if DEBUG`, mit Wächter-Test. | `Booking.swift:915-919`, `Z2Gp0263QaCameraTests.swift:6-13` |
| Kern PR 529 `QA.simulatedShutter` | In `#if DEBUG`; Release immer `false`. | `QA.swift:47-53`, `Camera.swift` (+11 Zeilen) |
| Kern PR 533 VoiceOver Qualitätsseite | Ansage nur mit VoiceOver, sichtbare Texte. Neuer Rückruf `onPhotoIssue`, von GainPlate nicht benutzt (`git grep onPhotoIssue -- Apps/GainPlate`: leer). | `ScanFlow.swift:76-78, 548, 811-831` |
| GP-0265 Store-Test | Bis fünfmal nachladen; schlägt weiter fehl, wenn das Produkt fehlt. Liegt in `qa/StoreTests`, nicht in `Apps/GainPlate`. | `qa/StoreTests/StoreFlowTests.swift:59-66` |
| GP-0250 Texte/Datenblatt | Ehrlichere Speicher-Sätze (DE/EN gleich), Speichern mit Rückrollen bei Fehler, `FileTimestamp` im Manifest. | `Localizable.strings` (`q.ed.sub`, `np11.source.corrected`, `nq41.wish.sub`), `Z2EntryCopy.swift:45-46`, `Z2EntrySave.swift:36-48`, `PrivacyInfo.xcprivacy` |
| Store-Text „drei Tipper“ | Belegt nur im Simulator und nur in Stufe 2; Stufe 2 ist in der App-Store-Fassung aus. Die Datei vermerkt das selbst (Zeile 221 „NO+S2“). Vor Verwendung am Gerät nachzählen. | `Apps/GainPlate/docs/store-texte-masterplan-1.md:91, 221, 296` |

## 3. Tabelle je Punkt (Δ gegenüber 19:45)

Zeichen: ⛔ Sperrpunkt. „=“ unverändert. Kein Punkt hat ein angesehenes Foto.

### Teil A

| Nr. | Stand | Δ | Kurzbegründung / neuer Beleg |
|---|---|---|---|
| A1 ⛔ | offen | = | `freeScans: 0` (`Recipe.swift:37`); F14 |
| A2 | offen | = | Preis erst auf der Bezahlseite; F9 |
| A3 ⛔ | teilweise | = | 14 Tage (`Recipe.swift:42`), E5; Foto 6 Beispielpreise |
| A4 ⛔ | teilweise | = | F9 |
| A5 | teilweise | = | nicht am Gerät durchgesehen |
| A6 | teilweise | = | Foto 5 ungesehen |
| A7 | teilweise | = | „Meist zwischen“ (F4); neu: Karte ohne Circa-Hinweis (B-2) |
| A8 | teilweise | = | Foto 3 ungesehen |
| A9 | teilweise | = | Messung alt |
| A10 | teilweise | = | Messung alt; PR 533 nur Ansage |
| A11 | teilweise | = | Ergänzen bleibt über „Ansehen und eintragen“ |
| A12 ⛔ | teilweise | = | G-15 nicht bestanden |
| A13 | teilweise | = | Quelle/Stand am Ergebnis (GP-0225); Stand = Öffnungszeit (B-3) |
| A14 | teilweise | = | ungesehen |
| A15 | teilweise | = | ungesehen |
| A16 | teilweise | = | App-Seite: 3 Tipps im Simulator (48227123467); Chat-Weg nicht gemessen |
| A17 | teilweise | = | Satz XXL begrenzt (PR 525), ehrlichere Speicher-Sätze (GP-0250); Fotos ungesehen |
| A21 ⛔ | teilweise | = | ungesehen |
| A18 | teilweise | = | „kürzer als Cal AI“ ohne Vergleichszahl |
| A19 ⛔ | teilweise | = | XXL-Kamera verbessert (GP-0258, PR 525); kein Rundgang; Kern-Tests am Gesamtstand fehlen |
| A20 ⛔ | teilweise | = | Fotovergleich Schwester-Apps, 18+ |

19 × teilweise, 2 × offen = 19 von 42 → 19 ÷ 42 × 40 = 18,10 → **18,1**.

### Teil B1

| Nr. | Stand | Δ | Kurzbegründung |
|---|---|---|---|
| B1.1 | teilweise | = | Frage auf der Seite vorhanden; Karten-Weg zeigt sie nie (B-2, E7/F5) |
| B1.2 | teilweise | = | gröbere Schätzung nicht gemessen |
| B1.3 | teilweise | = | ungesehen |
| B1.4 | teilweise | = | ungesehen |

4 von 8 → **10,0**.

### Eigenes Soll (`SOLL.md:119-167`)

| Teil | Zählung | Δ |
|---|---|---|
| Pflicht P1–P11 | P6 offen (F14), 10 teilweise → 10 von 22 | = |
| Vorsprung V1–V3 | 3 teilweise → 3 von 6 | = (V2 neu belastet durch B-2/B-3, bleibt teilweise) |
| Vermeiden X1–X8 | X8 erfüllt (2), X3 und X7 offen (0), X1, X2, X4, X5, X6 teilweise (5) → 7 von 16 | = |

20 von 44 → 20 ÷ 44 × 40 = 18,18 → **18,2**.

## 4. Punktzahl

- Teil A **18,1** · Teil B1 **10,0** · Soll **18,2** · **Summe 46,3** (±0 gegenüber 19:45).
- Warum keine Bewegung: Alle neuen Arbeiten treffen Punkte, die schon „teilweise“ sind und für „erfüllt“ ein angesehenes
  Foto, eine Messung am Gerät oder einen Vergleich brauchen. Die Tipp-Messung (Nr. 33) ist ein Simulator-Beleg der App-Seite;
  Nr. 33 hat keinen eigenen Punkt, A16 braucht den Chat-Vergleich.
- Nicht abgezogen: B-1/B-2 treffen A7, V2, B1.1, die schon „teilweise“ sind; „offen“ wäre nicht belegt.
- Sperrpunkte nicht voll: A1 (offen), A3, A4, A12, A19, A20, A21.
- Nr. 33 Tipper: Simulator 3 (UI-Test, Grenze 3, Lauf 48227123467 grün, Code bis auf Kommentare gleich `4c15a8a3`).
  Am Gerät nicht gezählt. Erste Nutzung +1 (Zustimmung).

## 5. Lücken

### (a) Nur in `Apps/GainPlate`, ohne Inhaber und ohne Gerät

1. **Ziel der Karten-Buchung sichtbar und richtig (B-1).** Dateien: `Sources/Z2CardBook.swift`,
   `Sources/Views/NewTodayView.swift`, `Sources/Views/RootView.swift`, `Tests/Z2Gp0266CardBookTests.swift`.
   Vorschlag: Direkt-Knopf nur, wenn `Calendar.isDateInToday(pending.started)` und der gewählte Tag heute ist; sonst nur
   „Ansehen und eintragen“ (dort steht das Ziel im Kopf). Zusätzlich das Ziel in der Kartenzeile nennen, mit vorhandenen
   Texten (`astra2.res.receipt.target` über `BookingDraft.dayText` und `MealSlots.title`). `PhotoTarget` für den
   Karten-Weg nicht lesen oder an die Karten-Kennung binden. Test: reine Entscheidung `Z2CardBook.offersDirectBooking(started:selectedDay:now:)`.
2. **Circa-Hinweis auf der Karte (B-2, Nr. 38a).** Datei: `NewTodayView.swift` (Zeile unter `summary`), Text vorhanden:
   `ApproxDisplay.photoHint(kcal:)`. Kein neuer Schlüssel nötig. Test: Hinweis erscheint genau dann, wenn Zahlen gezeigt werden.
   Bei sehr grober Schätzung oder offener Rückfrage (`PlateQuestion.pick(for:includingSmallPortions: true) != .none`)
   den Direkt-Knopf weglassen – **das berührt E7/F5 und G-23**, darum als Vorschlag an den Koordinator, nicht still bauen.
3. **Stand = Zeitpunkt der Auswertung (B-3).** `PendingScan.started` oder Fertig-Zeit an die Ergebnis-Seite geben
   (z. B. Einmal-Wert wie `Z2CardBook`, gesetzt in `RootView.swift:80-84` und beim Öffnen über die Karte), in
   `MealResultView.swift:72` übernehmen. Test: alter `started` ergibt altes `asOf`.
4. **Tipp-Grenze dauerhaft prüfen.** Eine reine Logik-Prüfung im Haupt-Test-Ziel, die die drei Schritte als Entscheidungen
   abdeckt (Mitte → Kamera bei `.allowed`, Karte `.done`+`isFood`+Stufe 2 → Direkt-Knopf), damit ein Rückfall auf 4 in der
   normalen CI auffällt; der UI-Test bleibt Nachweis.
5. **Doku.** `SOLL.md:3-6` (Kopf: 46,9, Stand `8c468df8`) und `SOLL.md:244-260` (§ 9: 46,9, Soll 18,8/17,3) auf diese Bewertung
   bringen. (LIESMICH: erledigt mit PR 550, Fotos am Stand `4c15a8a3`.)
6. **Fotolauf:** erledigt (48229555787, Ablage `0d01ea2d`). Nach 1–3 braucht es einen neuen Lauf, weil sich die Karte ändert.

Außerhalb der App, ohne Inhaber: ein CI-Lauf mit „Kern-Tests“ auf dem zusammengeführten Kern (`Packages/PhotoCore` an
`4c15a8a3`) und ein CI-Lauf „App bauen (GainPlate)“ direkt am Stand.

### (b) Braucht Fotos ansehen (Leseschlüssel, Zugang 2)

Alle Belegfotos 1–8, Teil B, Schutz, XXL (jetzt Lauf 48229555787 am Stand `4c15a8a3`, Ablage `0d01ea2d`);
dazu Karte GP-0266 hell/dunkel/XXL, Kamera-Satz XXL (PR 525: 96 pt mit Scrollen), Kalender/Körperwerte (GP-0261).

### (c) Braucht ein Gerät

Tipper am iPhone (Nr. 33), Zeit gegen einen neuen KI-Chat (A16, P1), Technik-Rundgang Stufe 1 (A19), Datenblatt-Mitschnitt
(V1, X6), VoiceOver der Karte (U-3), Verhalten beim schnellen Schließen (U-1), Export ohne Abo (A17).

### (d) Braucht den Inhaber oder Geld

F14 (A1/P6), F9 (A2, A3/A4, Store-Preise), E5 (Testzeit), F4 (A7, X1, V2), F1 und E10 (X3), F13 (X7), F10 (P3), F11 (P9),
F5 (P2, B1.1, Fett-Frage auf dem Karten-Weg), F15 (Guthaben KI-Lauf, G-15/Freigabetest), F16 (Datenschutz-Angaben,
Rechtsprüfung), Rechtsfrage 18+ (A20), Modellwahl für den Start, Freigabe von Stufe 2 für den App Store
(`NewSurface.released = false`). F17: im Repo-Stand rszyxa nicht gefunden.

## 6. Freigabe nach Nr. 11

**Nein.** 46,3 < 85; A1/P6 offen, weitere Sperrpunkte nur teilweise; Freigabetest gesperrt (G-15 nicht bestanden);
Fotos ungesehen und älter als der Code; Technik-Rundgang, Datenblatt-Prüfung und Direktvergleich fehlen; kein CI-Lauf am
Stand `4c15a8a3`, Kern-Tests am Gesamtstand fehlen; Stufe 2 im App Store aus; Ja des Inhabers fehlt.

## 7. Nicht geprüft

Keine Fotos angesehen, kein Gerät, kein Simulator, kein Swift kompiliert (nur Code gelesen). Den UI-Test-Lauf nur über
`gh` (Ergebnis „success“), nicht sein Protokoll. Ob die Kern-Lauf-Zweige 48195085328/48204376386 dieselben Kern-Tests wie
rszyxa enthalten, nur in Teilen verglichen. Die Dokumente `docs/testflight-block-2.md`, `docs/gainplate/store-vorbereitung-block-2.md`
nur stichprobenartig gelesen. Rechtsfragen (Datenschutz-Wortlaut, 18+) nicht geprüft.
