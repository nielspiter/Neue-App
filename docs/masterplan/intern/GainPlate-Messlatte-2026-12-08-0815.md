# GainPlate gegen die Messlatte: zweite vorläufige Bewertung (unabhängig nachgeprüft)

- **Maßstab:** `docs/MESSLATTE.md` Fassung 3.2 auf `cznay1` (mit 38a: eine Zahl mit „ca.“, keine Spanne).
- **Produktgrundlage:** GainPlate-Masterplan Nr. 1 (E1 bis E17, offene Fragen F1 bis F14). Zurückgehaltene Zweige
  (F1 Gesundheitswert, F4 ohne Spanne, F7 A/B/C, F9 Preis, E5 7 Tage, F11, F13) zählen **nicht** als eingemischt.
- **Code-Stand:** `claude/project-thread-rszyxa` bei `2785b856` (GP-0198). CI grün bis `284e3eb1`; der Lauf für
  `2785b856` (nur ein Text) lief beim Lesen noch.
- **Bewertete Oberfläche:** neue Oberfläche mit Stufe 2 (`NewSurface.isOn` und `SurfaceStyle.isStage2`).
- **Art der Prüfung:** nur gelesen, kein Gerät, kein KI-Lauf. Jeder Punkt wurde im heutigen Code neu nachgesehen;
  die erste Bewertung (`GainPlate-Messlatte-2026-12-08.md`, 46,9) diente nur für Form und Rechenweg.
- **Belegfotos:** In `docs/qualitaet/GainPlate/` hat sich seit 6.12. nichts geändert. Die Bildschirmfotos in
  `docs/screenshots/` sind vom 8.12. 05:41 UTC, also **älter** als GP-0194 bis GP-0198, und liegen nicht am
  vorgeschriebenen Ort. Darum gilt weiter: ohne Fotos neuer als der Code höchstens „teilweise“ (Abschnitt „Belegfotos“).

Pfade sind relativ zu `Apps/GainPlate/`; `de.strings` = `Resources/de.lproj/Localizable.strings`.

## 1. Tabelle je Punkt

Zeichen: ⛔ = Sperrpunkt. Belegstufe: Code / Foto / gemessen / Menschen. „Code allein“ = wäre erfüllt, wenn ein
Foto zeigt, was im Code steht. „Δ“ = Änderung gegenüber der ersten Bewertung.

### Teil A

| Nr. | Kurzname | Stand | Beleg | Code allein | Fundstelle | Grund in einem Satz | Δ |
|---|---|---|---|---|---|---|---|
| A1 ⛔ | Gratis-Ergebnis vor Bezahlseite | **offen** | Code | nein | `Sources/Recipe.swift:37` `freeScans: 0`; `Sources/PremiumRules.swift:121-123` ohne Zugang `.premiumNeeded` | Ein Foto-Ergebnis gibt es nur im Apple-Test oder mit Abo; ob der Test als Gratis-Auswertung zählt, ist F14 (offen). | = |
| A2 | Preis früh genannt | **offen** | Code | nein | `Sources/NewQuestionnaire.swift:178-295`, `Sources/Z2StartFlow.swift` (Name, Tempo, Erinnerungen): kein Preis | Der Preis erscheint erst auf der Bezahlseite; hängt an F9. | = |
| A3 ⛔ | Bezahlseite vollständig | teilweise | Code | ja | `Recipe.swift:23` `paywall: .calm` (Kern), `Recipe.swift:42` `trialDays: 14` | Preis, Abbuchungstag, Schließen, Wiederherstellen kommen aus dem Kern; 7 Tage (E5) liegen zurückgehalten in PR 390; Foto fehlt. | = |
| A4 ⛔ | Echter Betrag, kein Wochenabo | teilweise | Code | ja | `Recipe.swift:38-45` nur Jahr und Monat | Im Code erfüllt; Foto und Rundgang nach dem Schließen fehlen. | = |
| A5 | Keine Zusatzkäufe, kein Warten | teilweise | Code | ja | `PremiumRules.swift:121-124` (nur Abo, Tagesgrenze ohne Wartezeit) | Im Code erfüllt; Durchsicht am Gerät fehlt. | = |
| A6 | Kündigen im Profil | teilweise | Code | ja | `Sources/Views/NewProfileView.swift:607` `manageSubscriptionsSheet`; `de.strings` `np13.row.subscription.d` | Vorhanden; Belegfoto 5 fehlt. | = |
| A7 | Spanne/Stufe (für GainPlate: 38a, eine „ca.“-Zahl) | teilweise | Code | **nein** | `Sources/Views/MealResultView.swift:589` zeigt `Z2PhotoRange.line` (`Sources/Z2PhotoRange.swift:21-25`, `de.strings:5309` „Meist zwischen %1$@ und %2$@ kcal“) | Stufe 2 zeigt unter der „ca.“-Zahl weiter eine Spanne mit ungerundeten Grenzen, gegen 38a; der Rückbau liegt zurückgehalten (F4, PR 392). | = |
| A8 | Begründung je Aussage | teilweise | Code | ja | `MealResultView.swift:238-244`, `:321-339` (Grund, gemischt, Größenbezug, übersprungene Frage) | Im Code erfüllt; Ergebnis-Foto fehlt. | = |
| A9 | Gleiches Foto, gleiches Ergebnis | teilweise | gemessen (alt) | – | `SOLL.md` Abschnitte G-15 und verdeckter Lauf 30.11. | Messung nur an älterem Rezept; nach Nr. 35 d nicht für diesen Stand. | = |
| A10 | Schlechte Fotos abgelehnt | teilweise | gemessen (alt) | ja (Vermittler) | `docs/qualitaet/GainPlate/kennzahlen.md` (4 von 4, 30.11.) | Messung älter als das Rezept. | = |
| A11 | Ergänzen, korrigieren | teilweise | Code | ja | `MealResultView.swift:234-247` (Menge, Frage, Portion) | Im Code erfüllt; Belegfoto 4 fehlt. | = |
| A12 ⛔ | Nie mehr behaupten als das Foto hergibt | teilweise | gemessen und Code | nein | G-15 nicht bestanden (`SOLL.md` Abschnitt „G-15 mit Terra“); „Meist zwischen …“ (`Z2PhotoRange.swift:21`) | Genauigkeit nicht belegt, und „Meist“ behauptet eine nicht gemessene Trefferquote. | = |
| A13 | Quelle, Stand, „geschätzt“ getrennt | teilweise | Code | ja | `MealResultView.swift:248` `SourceNote(.estimated)` | Im Code erfüllt; Foto fehlt. | = |
| A14 | Konkreter nächster Schritt | teilweise | Code | ja | `Sources/Views/NewTodayView.swift:172` `NewTodayIdeasCard` | Im Code erfüllt; Foto fehlt. | = |
| A15 | Verlauf, Vergleich, Erinnerung | teilweise | Code | ja | `Sources/Views/NewProgressView.swift:64-67` Soll und Ist mit leerem Zustand (GP-0188, `Sources/Z2PlanCourseWaiting.swift`), Kalender GP-0181, Erinnerungen (Profil) | Im Code erfüllt und mit GP-0188 runder; Fotos fehlen. | = (Code besser) |
| A16 | Mehr als ChatGPT | teilweise | Code, gemessen nur App-Seite | – | Export, Arztbericht, Tabellen; `docs/qualitaet/GainPlate/hauptablauf.md` (29.11.) | Direktvergleich mit einem KI-Chat fehlt. | = |
| A17 | Datenschutz-Satz vor dem ersten Foto, Export frei | teilweise | Code und Test | **ja** (vorher teils) | `de.strings:286` nennt jetzt beide Wege („Plan › App und Daten oder Profil › Daten › Export und Sicherung“), der Weg Profil › Daten (`NewProfileView.swift:63`, `:522-523`) existiert; Export frei | Der Widerspruch „Rücknahme unter einem Weg, den es nicht gibt“ ist behoben; Foto 2 fehlt. | Code: teils → ja |
| A21 ⛔ | Zustimmung vor dem ersten Foto, mit Dienstname | teilweise | Code und Test | **ja** (vorher teils) | Zustimmung `Recipe.swift:56-70`, Dienst `Sources/DataStatements.swift:28`; Rücknahme GP-0190: `Sources/Z2ConsentLink.swift`, `Sources/Views/Z2ConsentSection.swift:28` ruft `core.withdrawAIConsent()`; `Tests/Z2Gp0190ConsentLinkTests.swift` | Zustimmen und Zurücknehmen gehen jetzt auch in Stufe 2; Belegfoto 1 fehlt. | Code: teils → ja |
| A18 | Fragebogen kurz, jede Frage nützt | teilweise | Code | **teils** (vorher nein) | GP-0196 `Sources/Z2StartTrim.swift` blendet Herkunft, andere Apps, Hürden aus; GP-0191 `Sources/Z2Activity.swift:54-56` und `:66` blendet „Verbrannte Kalorien zum Tagesziel?“ aus | Seiten ohne Wirkung sind fast alle weg; „Wünsche“ (`NewQuestionnaire.swift:263`) wird nur gespeichert und unter „Meine Angaben“ zurückgezeigt; „kürzer als Cal AI“ (E4) ist ohne belegte Vergleichszahl nicht prüfbar. | Code: nein → teils |
| A19 ⛔ | Technik sauber | teilweise | Code und Tests | – | CI grün bis `284e3eb1`; neu `Tests/Z2Gp0192AccessibilityGuardTests.swift`, `Z2Gp0187LongHistoryPerformanceTests.swift`; DE und EN je 5086 Schlüssel; Tippfehler GP-0198 behoben | Stufe-1-Rundgang am Stand fehlt; ein Stufe-2-Text nennt noch einen alten Weg (siehe Lücke L2). | = (Code besser) |
| A20 ⛔ | Eigenständig, Alter, Schutz | teilweise | Code | teils | 18+ `Recipe.swift:52`; `docs/VARIANTEN.md:48,57` (cznay1) **am 8.12. nachgeführt** auf `quiet`/`calm` | Die veraltete Varianten-Zeile ist behoben; Fotovergleich mit Schwester-Apps und Rechtsfrage 18+ fehlen. | = (Regelwerk besser) |

### Teil B1 (Essen und Ziele)

| Nr. | Kurzname | Stand | Beleg | Code allein | Fundstelle | Grund | Δ |
|---|---|---|---|---|---|---|---|
| B1.1 | Nach Fett fragen, Portion anpassbar | teilweise | Code | teils | `MealResultView.swift:234` Menge, `:237` `questionCard`, `de.strings:1214` | Gebaut, aber E7 („keine Rückfragen“) und F5 (freiwilliger Knopf) ändern die Richtung; Foto fehlt. | = |
| B1.2 | Gemischte Gerichte unsicherer | teilweise | Code und gemessen (alt) | ja | `MealResultView.swift:324` (`result.mixed`) | Hinweis da; gröbere Schätzung nicht gemessen. | = |
| B1.3 | Schnell nachtragen ohne Foto | teilweise | Code | ja | `Sources/Z2PlusSheet.swift` (Foto, Strichcode, Suchen, Gemerkte), `Sources/Z2EntryCopy.swift` | Im Code erfüllt; Foto fehlt. | = |
| B1.4 | Essstörungs-Hilfe, kein Abnehm-Versprechen, Ziel klar | teilweise | Code und Tests | ja | `Sources/Protection.swift`, `Tests/Z2Gp0090ProtectionAllPagesTests.swift`; Ziel direkt nach Willkommen (`NewQuestionnaire.swift:185`) | Im Code erfüllt; Schutzfall-Fotos Stufe 2 fehlen. | = |

## 2. Vorläufige Punktzahl (Fassung 3.2, Stand `2785b856`)

Rechenweg: erfüllt 2, teilweise 1, offen oder nicht geprüft 0.

- **Teil A:** A1, A2 offen (0). Die übrigen 19 teilweise (je 1). 19 von 42. 19 ÷ 42 × 40 = **18,1**.
- **Teil B (B1):** 4 × teilweise = 4 von 8. 4 ÷ 8 × 20 = **10,0**.
- **Eigenes Soll (grob):** `SOLL.md` ist seit 6.12. unverändert (nur Preiszeile). 16 Punkte (P1–P7, V1–V4, F1–F5):
  P6 offen (`freeScans: 0`), 15 teilweise (keine Fotos am Stand) = 15 von 32. 15 ÷ 32 × 40 = **18,8**.
  Weiter **nicht belastbar**: Das Soll nennt noch „nur zunehmen“, V2 die Spanne, P3 den Überschuss (vom Masterplan
  E3 und von 38a überholt).
- **Summe vorläufig: 18,1 + 10,0 + 18,8 = 46,9.**

**Unterschied zur ersten Bewertung (46,9; A 18,1, B 10,0, Soll 18,8): ±0 in jedem Teil.**

Warum keine Bewegung trotz zehn eingemischter Pakete:
- GP-0190 (Zustimmung zurücknehmen) und GP-0195 (Wege in Texten) beheben echte Code-Lücken bei A21 ⛔ und A17.
  Beide waren schon „teilweise“; ohne Foto neuer als der Code dürfen sie nicht auf „erfüllt“ steigen.
- GP-0191 und GP-0196 machen den Fragebogen ehrlicher und kürzer (A18). Ebenfalls schon „teilweise“, und der
  Nachweis „kürzer als Cal AI“ fehlt.
- GP-0192, GP-0187, GP-0198 stärken A19 ⛔ (Tests, Tippfehler). Der Rundgang am Gerät fehlt.
- GP-0194 (Weitere Einstellungen), GP-0188 (leerer Zustand Soll/Ist), GP-0189 (Kachel-Varianten, ab Werk aus):
  besseres Produkt, aber kein Messlatten-Punkt wechselt die Stufe.
- A1 und A2 bleiben offen (Inhaber-Fragen F14 und F9). Das Soll wurde nicht neu gefasst.
- Sperrpunkte nicht voll erfüllt: A1 (offen), A3, A4, A12, A19, A20, A21 (teilweise). **Nicht einreichbar.**

**Einordnung „Code allein“ (keine neue Zahl):** Jetzt stehen 12 Teil-A-Punkte auf „Code allein = ja“
(A3, A4, A5, A6, A8, A10, A11, A13, A14, A15, A17, A21; vorher ohne A17/A21). Bestätigt ein Fotolauf am Stand das,
wären es Teil A 31 von 42 = **29,5** (vorher 28,6) und Teil B 7 von 8 = **17,5**. Der größte Hebel bleibt der
Fotolauf der Stufe 2, nicht neuer Code.

## 3. Lückenliste

Klassen: **(a)** nur App-Code, ohne Inhaber · **(b)** Entscheidung des Inhabers · **(c)** Kern, Bezahlseite,
Vermittler, CI oder Regelwerk · **(d)** Fotos, Messungen, Menschen.

| Nr. | Lücke | Klasse | Was zu tun ist |
|---|---|---|---|
| A1 ⛔ | Kein Gratis-Ergebnis ohne Test | **(b) F14** | Antwort abwarten. Bei „nein“ fehlt die Anzahl der Gratis-Fotos (keine Zahl erfinden); berührt `PremiumGate` und den Bezahlablauf (c). |
| A2 | Preis erst auf der Bezahlseite | **(b) F9**, dann (a) | Nach F9 (nicht vor 12.12.): Zeile auf der Plan-fertig-Seite mit `Product.displayPrice` aus StoreKit, nie fest eingetippt. |
| A3 ⛔ | 14 statt 7 Tage | **(b) F9/E5**, (c) App Store Connect, (d) Foto | PR 390 liegt bereit; beim Einmischen `help3.subscription.body` mitziehen (siehe L2). |
| A4 ⛔, A5, A6, A8, A11, A13, A14, A15, A17, A21 ⛔, B1.3, B1.4 | nur Code belegt | **(d)**, vorbereitbar mit **(a)** | Fotolauf Stufe 2 (Belegfotos 1–8). Die Fotoliste dafür lässt sich im App-Code vorbereiten (Top 1); Ausführen und Ablegen unter `docs/qualitaet/` ist (c)/(d). |
| A7, A12 ⛔ | Spanne „Meist zwischen …“ in Stufe 2 | **(b) F4**; der Bau ist fertig (PR 392) | Nach Wortlaut von 38a eigentlich schon entschieden („keine Spanne“). Der Koordinator hält es aber bewusst unter F4 zurück; darum hier nicht als (a) gezählt. Empfehlung: F4 im nächsten Block zuerst beantworten lassen. Genauigkeitsbeleg (G-15, verdeckter Lauf) ist (d), Modellwahl (b) F3. |
| A9, A10 | Messung am alten Stand | **(d)** | Kleiner Satz nach Rezeptänderung; vor Einreichung mit dem Veröffentlichungs-Modell. |
| A16 | Direktvergleich fehlt | **(d)** | Tipper und Zeit gegen einen neuen KI-Chat, dreimal mit Stoppuhr. |
| L2 (A19 ⛔, A17) | Hilfe-Artikel „Abo“ nennt in Stufe 2 den alten Weg „Plan › App und Daten › Premium und Gutschein“ und hart „14 Tage“ | **(a)** | Siehe Top 2. Einziger übrig gebliebener „Plan ›“-Text, der in Stufe 2 erscheint und keine `s2.`/`ns.`-Fassung hat (`Sources/HelpCenter.swift:65`, `de.strings:2266`). |
| A18 | Seite „Wünsche“ ohne sichtbaren Nutzen; E4 nicht prüfbar | **(a)**; Vergleichszahl Cal AI **(d)** | Siehe Top 3 und Top 4. |
| L3 (A17, Datenblatt) | `APP.md:79` beschreibt noch „Auf Wunsch … wächst das Kalorienziel … höchstens 500 kcal“ | **(a)** | Siehe Top 5. Datenblatt geprüft ist Teil der Zeile „Einreichbar“. |
| A19 ⛔ | Rundgang am Stand fehlt | **(c)** Rundgang-Roboter, **(d)** | Nach dem Fotolauf. |
| A20 ⛔ | Fotovergleich Schwester-Apps, Rechtsfrage 18+ | **(d)**, **(b)** Rechtsfrage | Varianten-Zeile ist erledigt (cznay1, 8.12.). |
| B1.1 | Fett-Frage gegen E7/F5 | **(b) F5**, dann (c) Vermittler-Rezept | Die Rückfrage kommt aus `proxy/`; vorher nichts ändern. |
| B1.2 | Gröbere Schätzung gemischter Gerichte nicht gemessen | **(d)** | Im Prüflauf getrennt ausweisen. |
| Soll | `SOLL.md` veraltet (Ziel, Spanne, Überschuss) | **(c)** Schleife/Regelwerk, teils (b) | Soll nach Masterplan Nr. 1 neu fassen, dann neu zählen. |

**Weitere Befunde gegen den Masterplan (kein eigener Messlatten-Punkt):** Gesundheitswert je Mahlzeit in Stufe 2 an
(`MealResultView.swift:252-258`, `Z2MealScore.isAvailable`) gegen E10 → **(b) F1**, PR 365 bereit. Vitaminlisten gegen
E10 → **(b) F13**, PR 363/364 bereit. Abnehmen (E3 „wird eingeschaltet“) → **(b) F10**, PR 222.

## 4. Top 5 der Klasse (a), nach Nutzen

1. **Belegfoto-Satz der Stufe 2 in der Fotoliste vorbereiten** (hebt bis zu 12 A- und 3 B-Punkte, sobald gelaufen).
   - *Lücke:* `screenshots.txt` hat Stufe-2-Bilder (z. B. `privat-s2-foto-ergebnis-s2-hell`), aber keinen
     geschlossenen Satz der acht Pflichtfotos der Messlatte mit `-newSurface YES -surfaceStage2 YES`; es gibt
     keinen Startschalter, der direkt Profil › Daten (mit der neuen Zustimmungs-Rücknahme) oder Profil › Abo öffnet.
   - *Bau:* acht Zeilen `beleg-1-zustimmung-s2` bis `beleg-8-groesste-schrift-s2` (Zustimmung, Kamera mit Satz,
     ganzes Ergebnis, Korrigieren, Profil › Abo, Bezahlseite, dunkel, größte Schrift), alle mit Stufe-2-Schaltern;
     dazu in `Sources/ScreenshotSupport.swift` ein Startschalter `-shotProfileRow data|subscription`.
   - *Test:* nach dem Muster `Tests/Z2Gp0072ShotListTests.swift`: Für jede der 8 Belegfoto-Nummern gibt es genau
     einen Eintrag mit `-newSurface YES` und `-surfaceStage2 YES`; Nr. 7 steht im Block `dark`, Nr. 8 trägt
     `UICTContentSizeCategoryAccessibilityXXXL`.
   - *Grenze:* Ausführen des Bildschirmfoto-Laufs und Ablage unter `docs/qualitaet/GainPlate/` sind (c)/(d).
2. **Hilfe-Artikel „Abo“ für Stufe 2 berichtigen** (A19 ⛔, A17, ehrliche Texte).
   - *Lücke:* `help3.subscription.body` (`de.strings:2266`, EN gleich) erscheint in beiden Oberflächen
     (`HelpCenter.swift:65`) und nennt „Plan › App und Daten › Premium und Gutschein“ sowie fest „14 Tage“.
   - *Bau:* `s2.help3.subscription.body` (DE + EN) mit „Profil › Ich › Abo“, Testtage als `%d` aus
     `Recipe.config.subscriptions.trialDays` statt fest geschrieben; Schlüssel in `Stage2Wording.switched`,
     `HelpCenter.swift:65` über `Stage2Wording.key`. Mit dem zurückgehaltenen PR 390 abstimmen (gleicher Text).
   - *Test:* `Tests/Z2Gp0195StagePathsTests.swift` erweitern: Alle Artikel-Texte und Wo-Zeilen von
     `HelpCenter` mit Stufe 2 enthalten weder „Plan ›“ noch „Plan >“; kein DE/EN-Wert enthält „14 Tage“/„14 days“
     zusammen mit „Premium“.
3. **Seite „Wünsche“ in Stufe 2 ausblenden** (A18, E4-Richtung).
   - *Lücke:* `NewQuestionnaire.swift:263` fragt Wünsche ab; gelesen wird die Antwort nur in
     `Views/NewPersonalDataView.swift:133,173` (zurückzeigen, nicht nutzen). Ernährungsform bleibt, weil die Suche
     sie nutzt (`NewSearchSheet.swift:78,277,763`).
   - *Bau:* `NewQuestionnaire.wishesID` in `Z2StartTrim.pageIDs` aufnehmen und die Seite mit `isVisible` wie bei
     GP-0196 ausblenden; die Zeile unter „Meine Angaben“ bleibt zum freiwilligen Ausfüllen.
   - *Test:* `Tests/Z2Gp0196StartTrimTests.swift` erweitern: Seite in Stufe 2 unsichtbar, Plan mit und ohne Antwort
     gleich, keine Quelldatei außer Fragebogen und „Meine Angaben“ liest `wishesID`.
4. **Bremse gegen neues Anwachsen des Einstiegs** (A18).
   - *Bau:* reine Testarbeit: Liste „Frage-ID → wer nutzt sie“ (`goal` → Plan, `diet` → Suche, `trainingDays` →
     `Plan.swift:176` usw.) als Konstante neben dem Fragebogen.
   - *Test:* Für Standardantworten (Aufbauen, Health da, kein Schutzfall) zählt ein XCTest die sichtbaren Seiten
     von `NewQuestionnaire.questions` plus Start-Seiten und vergleicht mit dem heutigen Wert als Obergrenze; jede
     sichtbare Frage-ID muss in der Nutzer-Liste stehen. Keine Zahl für Cal AI erfinden; der Vergleich bleibt (d).
5. **Datenblatt `APP.md` an GP-0178/GP-0191 angleichen** (A17, Zeile „Einreichbar“: Datenblatt geprüft).
   - *Lücke:* `APP.md:79` sagt, das Tagesziel wachse „auf Wunsch“ um die aktive Energie; heute gilt
     `Z2Activity.addsToGoal = false` (`Sources/Z2Activity.swift:66`), Frage und Wahl sind ausgeblendet.
   - *Bau:* Satz ersetzen: „Verbrannte Kalorien werden nur angezeigt und nie aufs Tagesziel gerechnet (Masterplan E10).“
   - *Test:* in `Tests/DataSheetTests.swift`: Ist `Z2Activity.addsToGoal` aus, enthält `APP.md` weder
     „wächst das Kalorienziel“ noch „maxBonusKcal“.

Alle fünf ändern weder `Packages/PhotoCore` noch Bezahlseite, `Estimate.swift` oder CI und widersprechen keiner
Masterplan-Entscheidung.

## Was diese Bewertung nicht leistet

Keine Fotos, kein Gerät, kein KI-Lauf, keine Prüfer-Zahl. Freigabe bleibt getrennt (Nr. 11): verdeckter Lauf,
Direktvergleich, Rechtsprüfung und das Ja des Inhabers fehlen.
