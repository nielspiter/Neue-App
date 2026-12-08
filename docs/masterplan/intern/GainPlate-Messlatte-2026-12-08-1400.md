# GainPlate gegen die Messlatte: vierte vorläufige Bewertung (8.12., 14:00, nach dem zweiten Belegfoto-Lauf)

- **Maßstab:** `docs/MESSLATTE.md` Fassung 3.2 auf `cznay1` (Datei unverändert seit `28be1a90`, 6.12.; mit 38a: eine Zahl
  mit „ca.“, keine Spanne).
- **Produktgrundlage:** GainPlate-Masterplan Nr. 1 (E1 bis E17, offene Fragen F1 bis F14). Zurückgehalten und **nicht**
  gewertet: PR 438 Nutri-Score (E10), PR 365 Gesundheitswert aus (F1), PR 392 „Meist zwischen“ aus (F4), PR 390 Testzeit
  7 Tage (E5), PR 403 Preise (F9).
- **Code-Stand beim Lesen (13:55 UTC):** `claude/project-thread-rszyxa` bei `1d1b6513`; **letzter App-Code `91ba0298`**
  (GP-0222). Wichtig, abweichend vom Auftrag: GP-0220, GP-0221 und GP-0222 sind **inzwischen eingemischt** (PR 456
  13:54:04, PR 457 13:54:09, PR 458 13:54:37 UTC, laut `gh api …/pulls/<n>`: `merged=true`; Commits `b8a0f789`,
  `f6474973`, `91ba0298`). PR 459 (LIESMICH) ist ebenfalls eingemischt (`1d1b6513`, 13:55:24).
  Für die Punktzahl ändert das nichts (keiner der drei berührt einen bewerteten Punkt, siehe Abschnitt 1), für das
  **Alter der Fotos** schon (Abschnitt 0).
- **CI:** grün für `6345e656` (GP-0219, Lauf 48061929442) und `04594940` (GP-0218, 48059504045). Für `b8a0f789`
  abgebrochen (48075206494), für `f6474973` „wartet“ (48075221168), für `91ba0298` „läuft“ (48075304076). Der letzte
  App-Stand ist also **noch nicht grün belegt**.
- **Neu seit 09:20 (Stand damals `90699fce`):** GP-0203 (Bremse Einstieg, `Sources/Z2StartUsers.swift`), GP-0205 bis
  GP-0210, GP-0212 bis GP-0219, GP-0073 (Bildpaare), dazu GP-0220 bis GP-0222 (s. o.).
- **Belegfotos:** Fotolauf 48063147429, Versuch 2, Erfolg, am Stand `6345e656` (`gh run view`: `headSha 6345e656`,
  `attempt 2`, fertig 13:53:27). Abgelegt mit `f279db47` (13:53:17): `qa/privat/GainPlate-auswahl-1.enc`
  wuchs von 9 279 676 auf 45 963 495 Byte. Laut `docs/qualitaet/GainPlate/LIESMICH.md:10` 89 Fotos (Anzahl hier nicht
  nachprüfbar, Datei verschlüsselt). Inhalt **ungeprüft** (`LIESMICH.md:11`).
- **Art der Prüfung:** nur gelesen, kein Gerät, kein KI-Lauf, kein Foto angesehen.

Pfade sind relativ zu `Apps/GainPlate/`; `de.strings` = `Resources/de.lproj/Localizable.strings`;
`shots` = `screenshots.txt`.

## 0. Zählen die neuen Fotos? Entscheidung nach dem Wortlaut

Maßgeblich bleiben `MESSLATTE.md:36-38` (Beleg *Foto* = „auf Bildschirmfoto oder im Rundgang **gesehen**“; „erfüllt“
nur aus Code zählt als „teilweise“, sobald ein Foto möglich wäre), `MESSLATTE.md:536-537` („Ohne diese Fotos gilt ein
Punkt höchstens als ‚teilweise‘. Die Fotos müssen **neuer sein als der letzte Code-Stand der App** und liegen **unter
`docs/qualitaet/<App>/`**.“) und `MESSLATTE.md:258` (Nr. 21: nur „in diesem Stand geprüft“ schließt einen Befund).

Die drei Bedingungen von 09:20, neu geprüft:

| Bedingung | 09:20 | jetzt | Beleg |
|---|---|---|---|
| 1. Gesehen | nein | **nein** | `LIESMICH.md:11` „Foto vorhanden, Inhalt ungeprüft“; kein Leseschlüssel. |
| 2. Neuer als der letzte App-Code | nein (Fotos `d2d517e6`, Code `90699fce`) | **nein, knapp.** Am Lauf-Stand `6345e656` war es erfüllt; 47 Sekunden nach dem Ablegen (`f279db47`, 13:53:17) kam neuer App-Code (`b8a0f789` 13:54:03, `f6474973` 13:54:09, `91ba0298` 13:54:36, alle unter `Apps/GainPlate/Sources`). | `git log origin/claude/project-thread-rszyxa` |
| 3. Ablage unter `docs/qualitaet/GainPlate/` | nein | **nein für die Fotos, ja für die Beschreibung.** Die Bilder liegen weiter in `qa/privat/`; unter `docs/qualitaet/GainPlate/` liegt jetzt das LIESMICH (eingemischt mit `1d1b6513`). | `git ls-tree … docs/qualitaet/GainPlate/` |

Zu Bedingung 2: Das LIESMICH sagt, GP-0220 bis GP-0222 ändern „keinen dieser Belegbildschirme“ (`LIESMICH.md:50-52`).
Für GP-0220 (`Sources/FoodDatabase.swift`, Suche/Strichcode) und GP-0221 (`Sources/Units.swift`, Schweizer Trenner)
ist das plausibel. Für GP-0222 **nicht sicher**: `WeeklyCheckSettings.isDue` (`Sources/WeeklyCheckSettings.swift:74`)
steuert den Abgleich-Vorschlag auf „Fortschritt“ (`Sources/NewProgressSummary.swift:242`), und
`privat-s2-xxl-fortschritt` (`shots:660`) gehört zu Belegfoto 8. Ob sich das Bild bei den Beispieldaten ändert, ist ohne
neuen Lauf offen. Der Wortlaut kennt ohnehin keine Ausnahme für „nicht berührte“ Bildschirme.

Ergebnis: **Wie um 09:20 reicht der Satz für keinen Punkt.** Bedingung 1 allein genügt dafür. Würde man (wie im Auftrag
angenommen) GP-0220 bis GP-0222 nicht mitzählen, wäre Bedingung 2 erfüllt; an der Zählung ändert das nichts.

Was sich gegenüber 09:20 tatsächlich verbessert hat (Vorbereitung, kein Punkt):
- **Foto 3** jetzt in drei Abschnitten: `shots:358-360` (`-shotScrollTo items|end`, `Sources/Z2ResultScrollShot.swift`,
  Anker in `Views/MealResultView.swift` an Posten und Hinweis).
- **Foto 4** zeigt jetzt das Korrektur-Blatt „Mahlzeit ergänzen“ (`shots:774`, `-shotCorrect YES`;
  `MealResultView.swift:34-36` über `Z2BelegShots.opensCorrection`, nur mit `-shotStage`).
- **Foto 7/8** für Zustimmung, Kamera, Ergebnis, Korrigieren, Abo, Bezahlseite (`shots:779-784`, `786-791`; Test
  `Tests/Z2Gp0207BelegDarkXXLTests.swift`).
- **Prüfliste** `Sources/Z2BelegChecklist.swift:8-19` für Nr. 1, 2, 4, 5, 6; Nr. 3, 7, 8 ohne Liste (`:22`).
- **Teil B** zugeordnet (`Sources/Z2BelegShotsTeilB.swift`, Fotos im Lauf laut `LIESMICH.md:33-37`).

Was die Fotos auch nach dem Ansehen **nicht** belegen könnten:
- **Foto 6 zeigt Beispielpreise, keinen echten Betrag.** Der Fotolauf baut `Debug` ohne StoreKit-Testdatei
  (`.github/workflows/screenshots.yml:116-119`; `Config/Store.storekit` hängt nur am Test-Ziel, `project.yml:204`).
  Ohne Produkte zeigt der Kern im Debug-Bau Beispielpreise mit Vermerk (`PaywallView.swift:90-99`, `:592`), das sind
  30,99 €/Jahr und 5,99 €/Monat aus `Sources/Recipe.swift:43-45`. Der Inhaber hat am 6.12. 29,99 €/8,99 € entschieden
  (`5a70b8a6`; `APP.md:19`), umgesetzt erst mit PR 403 (F9). A3/A4 „echter Betrag“ ist damit auf Foto 6 nicht prüfbar.
- **Foto 3/7/8:** Dunkel und größte Schrift gibt es nur für den oberen Teil des Ergebnisses (`shots:781`, `:788`, ohne
  `-shotScrollTo`). Gerade unten (Quelle, Hinweis) wird bei größter Schrift am ehesten abgeschnitten.

## 1. Tabelle je Punkt

Zeichen: ⛔ = Sperrpunkt. „Code allein“ = wäre erfüllt, wenn ein angesehenes Foto am Stand zeigt, was im Code steht.
„Foto im Lauf“ = laut `LIESMICH.md` erzeugt (ungeprüft). „Δ“ = Änderung gegenüber 09:20.

### Teil A

| Nr. | Kurzname | Stand | Beleg | Code allein | Foto im Lauf | Fundstelle | Lücke in einem Satz | Δ |
|---|---|---|---|---|---|---|---|---|
| A1 ⛔ | Gratis-Ergebnis vor Bezahlseite | **offen** | Code | nein | – | `Sources/Recipe.swift:37` `freeScans: 0` | Foto-Ergebnis nur im Test oder mit Abo; hängt an F14. | = |
| A2 | Preis früh genannt | **offen** | Code | nein | – | Fragebogen ohne Preis | Preis erst auf der Bezahlseite; hängt an F9. | = |
| A3 ⛔ | Bezahlseite vollständig | teilweise | Code, Foto ungeprüft | ja | Foto 6 hell/dunkel/XXL (`shots:776, 784, 791`) | `Recipe.swift:22` `paywall: .calm`, `:42` `trialDays: 14` | 7 Tage (E5, PR 390) zurückgehalten; Foto 6 zeigt Beispielpreise (Abschnitt 0). | = |
| A4 ⛔ | Echter Betrag, kein Wochenabo | teilweise | Code, Foto ungeprüft | ja | Foto 6 | `Recipe.swift:38-45` nur Jahr und Monat | Foto zeigt Beispielpreis 30,99/5,99 statt Entscheidung 29,99/8,99 (F9, PR 403); `APP.md:19-20` widerspricht sich (Monat 8,99 und 5,99). | = (neuer Befund) |
| A5 | Keine Zusatzkäufe, kein Warten | teilweise | Code | ja | – | `PremiumRules.swift` | Durchsicht am Gerät fehlt. | = |
| A6 | Kündigen im Profil | teilweise | Code, Foto ungeprüft | ja | Foto 5 (`shots:775, 783, 790`) | `de.strings:4557` „Abo verwalten oder kündigen“; Prüfliste `Z2BelegChecklist.swift:16` | Ungesehen. | = |
| A7 | eine „ca.“-Zahl (38a) | teilweise | Code | **nein** | Foto 3 | `MealResultView.swift:597` `Z2PhotoRange.line`, `de.strings:5310` „Meist zwischen …“ | Spanne unter der „ca.“-Zahl gegen 38a; Rückbau zurückgehalten (F4, PR 392). | = |
| A8 | Begründung je Aussage | teilweise | Code, Foto ungeprüft | ja | Foto 3 in drei Abschnitten (`shots:358-360`) | `MealResultView.swift:246-252` Grund der Unsicherheit | Ungesehen; Nr. 3 hat keine Prüfliste (`Z2BelegChecklist.swift:22`). | = (Beleg vorbereitet) |
| A9 | Gleiches Foto, gleiches Ergebnis | teilweise | gemessen (alt) | – | – | `SOLL.md` G-15, verdeckter Lauf 30.11. | Messung am älteren Rezept. | = |
| A10 | Schlechte Fotos abgelehnt | teilweise | gemessen (alt) | ja (Vermittler) | – | `docs/qualitaet/GainPlate/kennzahlen.md` | Messung älter als das Rezept. | = |
| A11 | Ergänzen und neu auswerten | teilweise | Code, Foto ungeprüft | ja | Foto 4 jetzt Korrektur-Blatt (`shots:774, 782, 789`) | `MealResultView.swift:169-177` `CorrectionSheet` → `scan.reanalyze` | Ungesehen; Neu-Auswerten mit echter KI nicht belegt. | = (09:20-Lücke im Code behoben, GP-0206) |
| A12 ⛔ | Nie mehr behaupten als das Foto hergibt | teilweise | gemessen und Code | nein | – | G-15 nicht bestanden (`SOLL.md`); „Meist zwischen …“ (`de.strings:5310`) | Genauigkeit nicht belegt; „Meist“ behauptet eine nicht gemessene Trefferquote (F4). GP-0218 entfernt eine unbelegte Aussage (`de.strings` `gp116.q.yes.sub`). | = |
| A13 | Quelle, Stand, „geschätzt“ getrennt | teilweise | Code | **teils** (vorher ja) | Foto 3 Abschnitt 1 | `MealResultView.swift:256` `SourceNote(.estimated)` **ohne** `source:` und `asOf:` | A13 verlangt „Quelle, Datum, Kennzeichnung ‚geschätzt‘“ (`MESSLATTE.md:66`); das Ergebnis zeigt nur „geschätzt“, weder Dienst noch Zeitpunkt, obwohl der Kern beides anbietet (`PhotoCore/Components/Trust.swift:293-302`). | Code: ja → teils |
| A14 | Konkreter nächster Schritt | teilweise | Code | ja | nicht als Beleg zugeordnet | `Views/NewTodayView.swift` | Kein Belegfoto für A14 bestimmt. | = |
| A15 | Verlauf, Vergleich, Erinnerung | teilweise | Code | ja | nur XXL-Fortschritt (`shots:660`) | `Views/NewProgressView.swift`; GP-0210 Soll-Kurve nach Phase, GP-0215 kJ, GP-0216 VoiceOver | Erinnerung in Stufe 2 ohne Foto-Zeile (nur alte Oberfläche `shots:331`, `privat-n22-erinnerungen` ohne `-surfaceStage2`). | = (Code besser) |
| A16 | Mehr als ChatGPT | teilweise | Code, App-Seite gemessen | – | – | Export, Arztbericht; `hauptablauf.md` (29.11.) | Direktvergleich fehlt. | = |
| A17 | Datenschutz-Satz vor dem ersten Foto, überall gleich; Export frei | teilweise | Code und Test, Foto ungeprüft | **ja** (vorher teils) | Foto 2 hell/dunkel/XXL (`shots:773, 780, 787`) | `Sources/Z2CapturePrivacy.swift:24-27`: einheitlicher Satz + Datenblatt-Fakten + Zusatz `kern.consent.who.detail` (`de.strings:697`); Test `Tests/Z2Gp0205CaptureLineAddendumTests.swift` | 09:20-Befund behoben (GP-0205). Neu: Der Satz ist jetzt rund 480 Zeichen (DE: 199 + 122 + 163, `de.strings:2223, 5344, 697`) in kleiner Schrift über dem Sucher ohne Begrenzung (`PhotoCore/Capture/CaptureView.swift:266-273`); ob er bei größter Schrift den Sucher verdeckt, zeigt erst Foto 2 XXL. Export ohne Abo hat kein Belegfoto der neuen Oberfläche. | Code: teils → ja |
| A21 ⛔ | Zustimmung vor dem ersten Foto, mit Dienstname | teilweise | Code und Test, Foto ungeprüft | ja | Foto 1 hell/dunkel/XXL (`shots:772, 779, 786`) | `Recipe.swift:56-70`, `de.strings:696-697`; Rücknahme `Views/Z2ConsentSection.swift` | Ungesehen; Fotos älter als `91ba0298`. | = |
| A18 | Fragebogen kurz, jede Frage nützt | teilweise | Code und Test | teils | – | GP-0202, Bremse GP-0203 (`Sources/Z2StartUsers.swift`, `Tests/Z2Gp0203StartUsersTests.swift`) | „Kürzer als Cal AI“ (E4) ohne belegte Vergleichszahl. | = (Code besser) |
| A19 ⛔ | Technik sauber | teilweise | Code und Tests | – | XXL/dunkel für Fotos 1–6 | GP-0213 (44 pt, „heute“ gesprochen), GP-0214 (große Zahlen mit Dynamic Type), GP-0219 (Prüfregel 44 pt); CI grün bis `6345e656` | Stufe-1-Rundgang fehlt; CI für `91ba0298` offen; Ergebnis unten nicht dunkel/XXL fotografiert; Fotos ungesehen. | = (Code besser) |
| A20 ⛔ | Eigenständig, Alter, Schutz | teilweise | Code | teils | Bildpaare Stufe 1/2 (GP-0073) | 18+ `Recipe.swift:52`; `docs/VARIANTEN.md` (cznay1) | Fotovergleich mit Schwester-Apps und Rechtsfrage 18+ fehlen; GP-0073 vergleicht nur Stufe 1 mit Stufe 2 derselben App. | = |

### Teil B1 (Essen und Ziele)

| Nr. | Kurzname | Stand | Beleg | Code allein | Fundstelle | Lücke | Δ |
|---|---|---|---|---|---|---|---|
| B1.1 | Nach Fett fragen, Portion anpassbar | teilweise | Code, Foto ungeprüft | teils | `MealResultView.swift:243-245`; Zuordnung `Z2BelegShotsTeilB.swift` (Ergebnis + Foto 4) | E7/F5 ändern die Richtung; ungesehen. | = (Beleg vorbereitet) |
| B1.2 | Gemischte Gerichte unsicherer | teilweise | Code, gemessen (alt) | ja | `MealResultView.swift:246-252` | Gröbere Schätzung nicht gemessen; nicht in `Z2BelegShotsTeilB`. | = |
| B1.3 | Schnell nachtragen ohne Foto | teilweise | Code, Foto ungeprüft | ja | `Sources/Z2PlusSheet.swift`; `shots:356` | Ungesehen. | = (Beleg vorbereitet) |
| B1.4 | Essstörungs-Hilfe, Ziel klar | teilweise | Code und Tests, Foto ungeprüft | ja | `Sources/Protection.swift`; Fotos `shots:524, 526, 528` | Ungesehen; keine Prüfliste für Teil B. | = (Beleg vorbereitet) |

GP-0220 (Nährwerte aus Open Food Facts auf 0–100 g, `FoodDatabase.swift`), GP-0221 (Schweizer Trenner, `Units.swift`)
und GP-0222 (Abgleich fällig, `WeeklyCheckSettings.swift`) sind echte Fehlerbehebungen, ändern aber keinen Stand
(keiner war Grund für „teilweise“).

## 2. Vorläufige Punktzahl (Fassung 3.2, Stand `91ba0298`)

Rechenweg: erfüllt 2, teilweise 1, offen oder nicht geprüft 0.

- **Teil A:** A1, A2 offen (0); 19 teilweise (je 1) = 19 von 42. 19 ÷ 42 × 40 = 18,10 → **18,1**.
- **Teil B (B1):** 4 × teilweise = 4 von 8. 4 ÷ 8 × 20 = **10,0**.
- **Eigenes Soll:** `SOLL.md` unverändert seit 09:20 (`git diff --stat 90699fce origin/claude/project-thread-rszyxa --
  Apps/GainPlate/SOLL.md` leer). 15 von 32. 15 ÷ 32 × 40 = 18,75 → **18,8**. Weiter nicht belastbar (Soll nennt Spanne
  und alte Preise, `SOLL.md:723-724` 5,99/30,99 gegen `SOLL.md:856` 29,99/8,99).
- **Summe vorläufig: 18,1 + 10,0 + 18,8 = 46,9.** Unterschied zu 46,9: **±0** in jedem Teil.

Warum keine Bewegung:
- Der zweite Lauf schließt alle vier Foto-Lücken von 09:20 (Foto 3, 4, 7/8, Prüfliste) **im Code**, aber kein Foto ist
  angesehen, und seit 13:54 ist der App-Code wieder neuer als die Fotos (Abschnitt 0).
- Neue Code-Arbeiten (GP-0203, 0205, 0210, 0213 bis 0222) betreffen Punkte, die schon „teilweise“ waren und für
  „erfüllt“ Foto, Messung oder Vergleich brauchen.
- Sperrpunkte nicht voll erfüllt: A1 (offen), A3, A4, A12, A19, A20, A21 (teilweise). **Nicht einreichbar.**

**Einordnung „Code allein“ (keine neue Zahl):** A17 steigt auf „ja“, A13 fällt auf „teils“. Bleibt bei 11 Teil-A-Punkten
auf „ja“ (A3, A4, A5, A6, A8, A10, A11, A14, A15, A17, A21). Bestätigt ein angesehener Fotosatz am Stand das, wären es
Teil A 11 × 2 + 8 × 1 = 30 von 42 = **28,6** und Teil B 7 von 8 = **17,5**; mit dem unveränderten Soll 28,6 + 17,5 +
18,8 = **64,9** (Rechenbeispiel, keine Bewertung). Für A3/A4 setzt das zusätzlich echte Preise auf Foto 6 voraus.

## 3. Lückenliste

Klassen: **(a)** nur App-Code, ohne Inhaber · **(b)** Entscheidung des Inhabers · **(c)** Kern, Bezahlseite,
Vermittler, CI oder Regelwerk · **(d)** Fotos, Messungen, Menschen.

| Nr. | Lücke | Klasse | Was zu tun ist |
|---|---|---|---|
| A1 ⛔ | Kein Gratis-Ergebnis ohne Test | **(b) F14** | Antwort abwarten; danach `PremiumGate` und Bezahlablauf (c). |
| A2 | Preis erst auf der Bezahlseite | **(b) F9**, dann (a) | Nach F9: Zeile mit `Product.displayPrice`, nie fest eingetippt. |
| A3 ⛔ | 14 statt 7 Tage | **(b) E5** (PR 390), (c) App Store Connect | `s2.help3.subscription.body` (`de.strings:2267`) mitziehen. |
| A3/A4 ⛔ | Foto 6 zeigt Beispielpreise 30,99/5,99 (`Recipe.swift:43-45`), Entscheidung 29,99/8,99; `APP.md:19-20` und `SOLL.md:723-724` widersprechen sich | **(b) F9** (PR 403), Fotolauf ohne StoreKit-Datei **(c)** | Mit PR 403 Beispielpreise, `Store.storekit`, `APP.md`, `SOLL.md` gleichziehen; Foto 6 danach neu. |
| F-1 (alle Foto-Punkte) | 89 Fotos ungesehen | **(d)** | Zugang mit Leseschlüssel hakt `Z2BelegChecklist.mussZeigen` je Foto ab. |
| F-2 (alle Foto-Punkte) | Fotos (`6345e656`) älter als App-Code `91ba0298` | **(c)** Fotolauf, **(d)** | Gleiche Auswahl (`LIESMICH.md:9`) nach grüner CI für `91ba0298` neu laufen lassen. |
| F-3 (alle Foto-Punkte) | Bilder in `qa/privat/`, nur LIESMICH unter `docs/qualitaet/GainPlate/` | **(c)** Regelwerk | Ablageregel für private Belegfotos im Messlatten-Strang klären (`LIESMICH.md:48-49`). |
| A13 | Ergebnis nennt weder Quelle noch Stand | **(a)** | Top 1. |
| A19, Foto 3/7/8 | Ergebnis-Abschnitte 2 und 3 nicht dunkel und nicht in größter Schrift | **(a)** Fotoliste, **(d)** Lauf | Top 2. |
| A14, A15, A17 (Export), A21 (Rücknahme) | Kein Belegfoto der neuen Oberfläche zugeordnet | **(a)** | Top 3. |
| Foto 3, 7, 8, Teil B | Keine Prüfliste (`Z2BelegChecklist.swift:22`) | **(a)** | Top 4. |
| A17/A19 | Kamera-Satz rund 480 Zeichen ohne Höhengrenze | **(a)** Messung/Kürzung; Anzeige im Kern **(c)** | Top 5. |
| A17 (Datenblatt) | Aussage „nicht zum Training, kurz vorgehalten“ ohne Quelle im Datenblatt | **(c)** Recht, **(d)** Quelle | Nur soweit belegt (Nr. 17). |
| A7, A12 ⛔ | „Meist zwischen …“ in Stufe 2 | **(b) F4** (PR 392 fertig) | Genauigkeit (G-15) **(d)**, Modell **(b) F3**. |
| Texte gegen das Soll | Texte nennen für Foto-Schätzungen noch eine „Spanne“: `p8.help.eatingOut.body` („bleibt bewusst eine Spanne mit ‚ca.‘“, `de.strings:4323`), `result.wide` (`:415`), `detail.amount.footer` (`:1488`, `Views/CorrectionViews.swift:163`), `g26.amount.d` (`:2169`, `CorrectionViews.swift:117`) | **(b) F4** | Gegen 38a, aber passend zum heutigen „Meist zwischen“; mit PR 392 zusammen umstellen. Sichtbarkeit in Stufe 2 hier nicht geprüft. `SOLL.md` selbst nennt noch Spanne, darum kein Befund „hoch“ gegen das *eigene* Soll. |
| A9, A10 | Messung am alten Stand | **(d)** | Kleiner Satz nach Rezeptänderung. |
| A16 | Direktvergleich fehlt | **(d)** | Tipper und Zeit gegen einen KI-Chat. |
| A18 | „kürzer als Cal AI“ nicht prüfbar | **(d)** | Keine Zahl für Cal AI erfinden. |
| A20 ⛔ | Fotovergleich Schwester-Apps, Rechtsfrage 18+ | **(d)**, **(b)** | – |
| B1.2 | Gröbere Schätzung nicht gemessen | **(d)** | Im Prüflauf getrennt ausweisen. |
| Soll | `SOLL.md` veraltet (Spanne, Preise) | **(c)**, teils (b) | Nach Masterplan Nr. 1 neu fassen, dann neu zählen. |

Erledigt seit 09:20 (im Code, Foto ungesehen): Kamera-Satz mit Zusatz und Einheitssatz (GP-0205), Foto 4 Korrektur-Blatt
(GP-0206), dunkel/XXL für Fotos 1–6 (GP-0207), Prüfliste (GP-0208), Foto 3 in drei Abschnitten (GP-0209), Teil-B-Zuordnung
(GP-0212), Hilfe-Text ohne Spanne/„Unsicher“ (GP-0217, `help3.question.body`), unbelegte Aussage zu Uhren (GP-0218).

## 4. Top 5 der Klasse (a), nach Nutzen

Keiner ändert `Packages/PhotoCore`, die Bezahlseite, `Estimate.swift` oder CI, keiner hängt an einer F-Frage, keiner
wiederholt GP-0195 bis GP-0222. Jeder Bau an Ergebnis, Kamera oder Fotoliste braucht danach einen neuen Lauf (ist
wegen `91ba0298` ohnehin fällig).

1. **Quelle und Stand am Foto-Ergebnis zeigen** (A13, Belegfoto 3).
   - *Lücke:* `MealResultView.swift:256` ruft `SourceNote(.estimated)` ohne `source:` und `asOf:`; sichtbar ist nur
     „geschätzt“. A13 (`MESSLATTE.md:66`) verlangt Quelle, Datum und „geschätzt“. Der Kern kann beides
     (`Trust.swift:293-302`), andere GainPlate-Stellen nutzen `source:` schon (`Views/AboutViews.swift:19-35`).
   - *Bau:* `SourceNote(.estimated, source: AIService.fromInfoPlist().name, asOf: <Zeitpunkt der Auswertung>)` im
     Foto-Ergebnis; Zeitpunkt aus dem gespeicherten Eintrag bzw. beim Anzeigen festgehalten, nie „jetzt“ beim Wiederöffnen.
     Gleiches im Eintrags-Detail, wenn dort eine Foto-Schätzung steht.
   - *Test:* Text der Quellzeile enthält in DE und EN den Dienstnamen aus `GainPrivacy.aiServices` und ein Datum;
     `AIRecipientTests` bleibt grün (kein fremder Dienstname); Wiederöffnen eines alten Eintrags zeigt dessen Datum.
     `Z2BelegChecklist` Nr. 3 nennt `trust.kind.estimated` und `trust.source`.
   - *Grenze:* Ob „Stand“ für eine KI-Schätzung so gemeint ist (Zeitpunkt statt Modellfassung), legt der Messlatten-Strang
     fest; die Modellfassung zu nennen hängt an F3 und wird hier nicht gebaut.
2. **Ergebnis-Abschnitte 2 und 3 auch dunkel und in größter Schrift fotografieren** (A19 ⛔, Foto 3/7/8).
   - *Lücke:* `privat-s2-beleg-dunkel-3-ergebnis` (`shots:781`) und `privat-s2-beleg-xxl-3-ergebnis` (`shots:788`) zeigen
     nur den oberen Teil; Posten, Quelle und Hinweis bei größter Schrift sind nie im Bild. `Z2Gp0207BelegDarkXXLTests`
     verlangt je Nummer nur eine Zeile.
   - *Bau:* vier Zeilen `privat-s2-beleg-dunkel-3-ergebnis-2-posten`, `…-3-ende`, `privat-s2-beleg-xxl-3-ergebnis-2-posten`,
     `…-3-ende` mit denselben Schaltern wie `shots:359-360` plus dunkel bzw. `UICTContentSizeCategoryAccessibilityXXXL`.
   - *Test:* Für jede Zeile von Nr. 3 mit `-shotScrollTo` gibt es einen dunklen und einen XXL-Zwilling mit
     `-surfaceStage2 YES`; alle beginnen mit `Z2BelegShots.darkPrefix` bzw. `xxlPrefix` (damit die Auswahl sie mitnimmt).
   - *Grenze:* Ob am Ende wirklich nichts abgeschnitten ist, zeigt erst das angesehene Foto (d).
3. **Teil-A-Zuordnung für Punkte ohne Pflichtfoto** (A14, A15, A17 Export frei, A21 Rücknahme), wie GP-0212 für Teil B.
   - *Lücke:* A14 und A15 haben kein Belegfoto der neuen Oberfläche; die Erinnerungs-Seite gibt es nur alt
     (`shots:331` ohne `-surfaceStage2`); „Export ohne Abo“ (A17) ist in Stufe 2 nicht fotografiert.
   - *Bau:* `Sources/Z2BelegShotsTeilA.swift` (Punkt, Fotos, Pflicht-Argumente) und Zeilen
     `privat-s2-beleg-a14-heute` (wie `shots:354`), `privat-s2-beleg-a15-erinnerung` (`-startTab profile -npRow reminders`),
     `privat-s2-beleg-a17-export-gratis` (`-shotFree YES -startTab profile -adPage export`, Gratis-Schalter
     `PremiumRules.swift:162`, Seitenschalter `Views/NewProfileView.swift:258`), `privat-s2-beleg-a21-daten`
     (`-shotFree YES -startTab profile -npRow data`: Export-Zeile und Rücknahme der Zustimmung, `NewProfileView.swift:65`,
     `:523-526`), alle mit Stufe-2-Schaltern; Namensanfang in die Auswahl.
   - *Test:* jede genannte Zeile existiert, trägt Stufe 2 und ihre Pflicht-Argumente; jede Zeile beginnt mit einem Anfang
     aus `fotoAuswahl`; Export-Zeile trägt `-shotFree YES`.
   - *Grenze:* Nur Zuordnung und Fotos; ob Export ohne Abo am Gerät wirklich geht, ist (d).
4. **Prüfliste für Nr. 3, 7, 8 und Teil B füllen** (alle Foto-Punkte; macht das Ansehen vollständig abarbeitbar).
   - *Lücke:* `Z2BelegChecklist.ohneListe = [3, 7, 8]` (`Z2BelegChecklist.swift:22`), Teil B ohne Liste. Gerade Foto 3
     (A7, A8, A13) hat feste Teile, die immer sichtbar sein müssen.
   - *Bau:* Nr. 3 je Abschnitt: oben Circa-Hinweis (38a) und `trust.kind.estimated`, Posten-Titel, unten Hinweis „keine
     medizinische Beratung“; Nr. 7/8: „wie Nr. 1–6“ als Verweis auf deren Listen je Foto-Name; Teil B je Punkt die
     Schlüssel von Fett-Frage, Eintragen ohne Foto und Schutz-Ansicht.
   - *Test:* Jeder Schlüssel existiert in DE und EN und kommt in der Quelldatei des Bildschirms vor (Zuordnung im Test
     fest); `ohneListe` ist leer.
   - *Grenze:* Das Ansehen selbst bleibt (d).
5. **Kamera-Satz bei größter Schrift messen und ohne Inhaltsverlust straffen** (A17, A19 ⛔, Foto 2 XXL).
   - *Lücke:* `Z2CapturePrivacy.line` (`Z2CapturePrivacy.swift:24-27`) verbindet drei Sätze, zusammen rund 480 Zeichen
     DE (`de.strings:2223, 5344, 697`); „zur Auswertung“ steht doppelt. Die Kamera zeigt ihn ohne Zeilengrenze über dem
     Sucher (`CaptureView.swift:266-273`).
   - *Bau:* zuerst messen: ein App-Test setzt den Satz in derselben Schriftgröße (`caption2`) bei
     `accessibilityExtraExtraExtraLarge` und 375 − 2 × 28 pt Breite und liest die Höhe aus. Liegt sie über einer
     festgelegten Grenze (z. B. ein Drittel von 667 pt), den Datenblatt-Satz `gp201.capture.privacy(.fine)` (DE + EN)
     so kürzen, dass er die Doppelung „zur Auswertung“ nicht wiederholt; Einheitssatz und Zusatz bleiben wortgleich.
   - *Test:* Höhe unter der Grenze in DE und EN; `Z2Gp0205CaptureLineAddendumTests` und `Z2Gp0201CapturePrivacyTests`
     bleiben grün (Pixelzahl, „ohne Ort“, Dienstname, Zusatz).
   - *Grenze:* Nachbildung, nicht der Kern-Bildschirm selbst; der genaue Wortlaut bleibt eine Rechtsfrage; keine neue
     Aussage, nur weniger Wiederholung.

## Was diese Bewertung nicht leistet

Kein Foto angesehen (kein Leseschlüssel), die Zahl 89 nicht nachgezählt, kein Gerät, kein KI-Lauf, keine Prüfer-Zahl.
CI für den letzten App-Stand `91ba0298` lief beim Lesen noch. Ob GP-0222 ein Belegfoto sichtbar verändert, ist ohne
neuen Lauf offen. Ob der Fotolauf wirklich Beispielpreise zeigt, ist aus Code und Ablauf abgeleitet, nicht am Bild
gesehen. Ob „nach seinen Bedingungen nicht zum Training, kurz vorgehalten“ stimmt, ist nicht geprüft (Rechtsfrage,
Datenblatt). Freigabe bleibt getrennt (Nr. 11): verdeckter Lauf, Direktvergleich, Technik-Rundgang und Datenblatt-Prüfung
am selben Stand, Rechtsprüfung und das Ja des Inhabers fehlen.
