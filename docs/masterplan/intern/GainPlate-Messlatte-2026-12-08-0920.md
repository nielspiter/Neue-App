# GainPlate gegen die Messlatte: dritte vorläufige Bewertung (8.12., nach dem ersten Belegfoto-Lauf)

- **Maßstab:** `docs/MESSLATTE.md` Fassung 3.2 auf `cznay1` (mit 38a: eine Zahl mit „ca.“, keine Spanne).
- **Produktgrundlage:** GainPlate-Masterplan Nr. 1 (E1 bis E17, offene Fragen F1 bis F14). Zurückgehaltene Zweige
  (F1, F4, F7, F9, E5, F11, F13) zählen **nicht** als eingemischt.
- **Code-Stand:** `claude/project-thread-rszyxa` bei `90699fce` (GP-0202, eingemischt 8.12. 09:09 UTC).
  CI grün bis `d2d517e6` (Lauf 48023306156); der CI-Lauf für `90699fce` (48026584746) stand beim Lesen (09:13 UTC)
  noch auf „wartet“. Die Läufe für `b8164287`, `366127fa`, `71231722` wurden abgebrochen (überholt), nicht rot.
- **Neu seit der letzten Bewertung (46,9, Stand `2785b856`):** GP-0199 (`Sources/Z2BelegShots.swift`, Belegfoto-Zeilen
  in `screenshots.txt:760-767`), GP-0200 (`APP.md:79`, `s2.help3.subscription.body` `de.strings:2267`), GP-0201
  (`Sources/Z2CapturePrivacy.swift`, `de.strings:5344-5345`), GP-0202 (`Sources/Z2StartTrim.swift:19-20`,
  `Sources/NewQuestionnaire.swift:68-81`). Dazu der Kern-Stand `366127fa` (Kamera-Satz je App, `-shotCameraPreview`,
  `-shotCorrect`), den GainPlate nur nutzt.
- **Belegfotos:** Fotolauf 48023305149 („Bildschirmfotos“, Erfolg) am Stand `d2d517e6`, 18 Fotos verschlüsselt in
  `qa/privat/GainPlate-auswahl-1.enc` (eingelegt mit `303f4ca7`). Beschreibung in PR 416
  (`docs/qualitaet/GainPlate/LIESMICH.md` auf `claude/gp-0204-belegfotos-liesmich`, **offen, nicht eingemischt**).
  Inhalt **ungeprüft** (kein Leseschlüssel, `LIESMICH.md:11`).
- **Art der Prüfung:** nur gelesen, kein Gerät, kein KI-Lauf, kein Foto angesehen.

Pfade sind relativ zu `Apps/GainPlate/`; `de.strings` = `Resources/de.lproj/Localizable.strings`.

## 0. Zählen die neuen Fotos? Entscheidung nach dem Wortlaut

Die Messlatte sagt:
- `MESSLATTE.md:36-38`: Belegstufe *Foto* heißt „auf Bildschirmfoto oder im Rundgang **gesehen**“. „Erfüllt“ nur aus
  *Code* zählt als „teilweise“, sobald ein Foto möglich wäre.
- `MESSLATTE.md:536-537`: „Ohne diese Fotos gilt ein Punkt höchstens als ‚teilweise‘. Die Fotos müssen **neuer sein als
  der letzte Code-Stand der App** und liegen **unter `docs/qualitaet/<App>/`**.“
- `MESSLATTE.md:258` (Nr. 21): Nur die Stufe „in diesem Stand geprüft“ schließt einen Befund.

Ergebnis: **„Foto vorhanden, Inhalt ungeprüft“ reicht für keinen Punkt.** Es fehlen drei Dinge, jedes allein genügt:

1. **Gesehen.** Ein Bild, das niemand angesehen hat, ist kein Beleg „Foto“, sondern nur ein Beleg, dass der Lauf
   Dateien erzeugt hat. Ob z. B. Foto 6 einen Preis oder Foto 2 den Satz zeigt, ist offen (`LIESMICH.md:32-34` sagt
   das selbst).
2. **Neuer als der Code.** Letzter App-Code ist `90699fce` (GP-0202, nach dem Lauf). Der Wortlaut kennt keine
   Ausnahme für Bildschirme, die der neue Code nicht berührt. GP-0202 ändert tatsächlich nur den Fragebogen
   (`git diff 90699fce~1 90699fce`: `NewQuestionnaire.swift`, `Z2StartTrim.swift`, ein Test), also ist der Mangel
   mit einem neuen Lauf derselben Auswahl leicht zu beheben, aber er besteht.
3. **Ablageort.** Die Fotos liegen in `qa/privat/`, nicht unter `docs/qualitaet/GainPlate/`. Dort liegt am Stand nur
   der alte Hauptablauf vom 29.11.; die Beschreibung ist noch nicht eingemischt (PR 416 offen). Für eine nicht
   veröffentlichte Oberfläche ist die verschlüsselte Ablage sinnvoll; die Messlatte sieht das aber nicht vor
   (Regelwerk-Lücke, Klasse (c)).

Zusätzlich, auch nach dem Ansehen, deckt der Satz zwei Pflichtfotos nur zum Teil:
- **Foto 3 „ganzes Ergebnis bis zum Ende“** ist ein einzelnes Bild ohne Rollen (`screenshots.txt:358`,
  `-shotScan YES`, kein Scroll-Schalter). `MealResultView` ist ein langer `ScrollView` (`MealResultView.swift:188-189`);
  Quelle (`:248`) und untere Teile sind auf einem Bild kaum zu sehen.
- **Foto 4 „Ergebnis korrigieren“** zeigt das Eintrags-Detail auf Heute (`screenshots.txt:436`, `-shotNewDetail YES`,
  `Views/NewTodayView.swift:183`), nicht das Blatt „Ergänzen und neu auswerten“ im Ergebnis
  (`MealResultView.swift:165-175`, `scan.reanalyze`). A11 verlangt „ergänzen … **und neu auswerten**“.
- **Foto 7/8** (dunkel, größte Schrift) gibt es nur für Ergebnis, Detail und sechs Hauptseiten
  (`screenshots.txt:378, 462, 650-655`), nicht für Zustimmung, Kamera, Abo und Bezahlseite.

Darum bleibt jeder Punkt, der vorher „teilweise“ war, „teilweise“.

## 1. Tabelle je Punkt

Zeichen: ⛔ = Sperrpunkt. „Code allein“ = wäre erfüllt, wenn ein angesehenes Foto am Stand zeigt, was im Code steht.
„Foto am Stand“ = gibt es ein (ungeprüftes) Bild aus Lauf 48023305149. „Δ“ = Änderung gegenüber 46,9.

### Teil A

| Nr. | Kurzname | Stand | Beleg | Code allein | Foto am Stand | Fundstelle | Lücke in einem Satz | Δ |
|---|---|---|---|---|---|---|---|---|
| A1 ⛔ | Gratis-Ergebnis vor Bezahlseite | **offen** | Code | nein | – | `Sources/Recipe.swift:37` `freeScans: 0` | Foto-Ergebnis nur im Apple-Test oder mit Abo; ob der Test zählt, ist F14. | = |
| A2 | Preis früh genannt | **offen** | Code | nein | – | Fragebogen `NewQuestionnaire.swift:196-302` ohne Preis | Preis erst auf der Bezahlseite; hängt an F9. | = |
| A3 ⛔ | Bezahlseite vollständig | teilweise | Code, Foto ungeprüft | ja | Foto 6 (`screenshots.txt:767`) | `Recipe.swift:22` `paywall: .calm`, `Recipe.swift:42` `trialDays: 14` | 7 Tage (E5) zurückgehalten (PR 390); Foto nicht angesehen, älter als `90699fce`. | = |
| A4 ⛔ | Echter Betrag, kein Wochenabo | teilweise | Code, Foto ungeprüft | ja | Foto 6 | `Recipe.swift:38-45` nur Jahr und Monat | Rundgang nach dem Schließen fehlt; Foto ungesehen. | = |
| A5 | Keine Zusatzkäufe, kein Warten | teilweise | Code | ja | – | `PremiumRules.swift:121-124` | Durchsicht am Gerät fehlt. | = |
| A6 | Kündigen im Profil | teilweise | Code, Foto ungeprüft | ja | Foto 5 (`screenshots.txt:766`, `-npRow subscription`, `Z2BelegShots.swift:10-14`) | `NewProfileView.swift:607`; `de.strings:4557` „Abo verwalten oder kündigen“ | Foto jetzt vorgesehen und erzeugt, aber ungesehen und älter als der Code. | = (Beleg vorbereitet) |
| A7 | eine „ca.“-Zahl (38a) | teilweise | Code | **nein** | Foto 3 | `MealResultView.swift:589` zeigt `Z2PhotoRange.line`, `de.strings:5310` „Meist zwischen …“ | Spanne unter der „ca.“-Zahl gegen 38a; Rückbau zurückgehalten (F4, PR 392). | = |
| A8 | Begründung je Aussage | teilweise | Code | ja | Foto 3 (ein Bild, kein Ende) | `MealResultView.swift:238-244`, `:321-339` | Foto 3 zeigt nicht das ganze Ergebnis (siehe Abschnitt 0). | = |
| A9 | Gleiches Foto, gleiches Ergebnis | teilweise | gemessen (alt) | – | – | `SOLL.md` G-15, verdeckter Lauf 30.11. | Messung am älteren Rezept. | = |
| A10 | Schlechte Fotos abgelehnt | teilweise | gemessen (alt) | ja (Vermittler) | – | `docs/qualitaet/GainPlate/kennzahlen.md` (4 von 4, 30.11.) | Messung älter als das Rezept. | = |
| A11 | Ergänzen, korrigieren | teilweise | Code | ja | Foto 4 zeigt das falsche Blatt | `MealResultView.swift:165-175` `CorrectionSheet` → `scan.reanalyze` | Belegfoto 4 zeigt das Eintrags-Detail, nicht „ergänzen und neu auswerten“. | = |
| A12 ⛔ | Nie mehr behaupten als das Foto hergibt | teilweise | gemessen und Code | nein | – | G-15 nicht bestanden (`SOLL.md`); „Meist zwischen …“ (`de.strings:5310`) | Genauigkeit nicht belegt; „Meist“ behauptet eine nicht gemessene Trefferquote. | = |
| A13 | Quelle, „geschätzt“ getrennt | teilweise | Code | ja | Foto 3 (Quelle evtl. unter dem Bildrand) | `MealResultView.swift:248` `SourceNote(.estimated)` | Ungesehen; ob `SourceNote` auf Foto 3 sichtbar ist, ist offen. | = |
| A14 | Konkreter nächster Schritt | teilweise | Code | ja | – | `Views/NewTodayView.swift:172` | Foto fehlt. | = |
| A15 | Verlauf, Vergleich, Erinnerung | teilweise | Code | ja | XXL-Fortschritt (`screenshots.txt:653`) | `Views/NewProgressView.swift:64-67` | Ungesehen. | = |
| A16 | Mehr als ChatGPT | teilweise | Code, App-Seite gemessen | – | – | Export, Arztbericht; `hauptablauf.md` (29.11.) | Direktvergleich fehlt. | = |
| A17 | Datenschutz-Satz vor dem ersten Foto, überall gleich; Export frei | teilweise | Code, Foto ungeprüft | **teils** (vorher ja) | Foto 2 (`screenshots.txt:765`, `-shotCameraPreview`) | Neuer Kamera-Satz `de.strings:5344-5345` über `Z2CapturePrivacy.swift:18-20`, gesetzt in `Recipe.swift:118`, `PhotoModes.swift:62`, `P2OwnFoodPhoto.swift:29` | GP-0201 macht den Satz genauer (Pixel, ohne Ort), aber: (1) „Der Vermittler speichert nichts“ steht ohne den Zusatz zum KI-Dienst („nicht zum Training, kann kurz vorhalten“), den A17 (`MESSLATTE.md:75`) verlangt und den die Zustimmung schon sagt (`de.strings:697`); der Test verbietet das Wort „training“ sogar (`Tests/Z2Gp0201CapturePrivacyTests.swift:55`); (2) „überall gleich“: die Kamera zeigt nicht mehr den Einheitssatz `priv9.sentence` (`de.strings:2223`); `GainPrivacy.keysWithSentence` prüft weiter `kern.capture.private` (`Sources/DataStatements.swift:15`), das an keiner GainPlate-Kamera mehr erscheint. | Code: ja → teils |
| A21 ⛔ | Zustimmung vor dem ersten Foto, mit Dienstname | teilweise | Code und Test, Foto ungeprüft | ja | Foto 1 (`screenshots.txt:764`) | `Recipe.swift:56-70`, `de.strings:696-697`; Rücknahme `Views/Z2ConsentSection.swift:28` | Foto erzeugt, aber ungesehen und älter als der Code. | = (Beleg vorbereitet) |
| A18 | Fragebogen kurz, jede Frage nützt | teilweise | Code und Test | teils | – | GP-0202: `Z2StartTrim.swift:19-20` nimmt `wishesID` auf, `NewQuestionnaire.swift:79`; Test `Tests/Z2Gp0202WishesTrimTests.swift` (Plan gleich mit und ohne Antwort) | Letzte Seite ohne Wirkung in Stufe 2 ist weg; „kürzer als Cal AI“ (E4) bleibt ohne belegte Vergleichszahl; Bremse GP-0203 in Arbeit. | = (Code besser) |
| A19 ⛔ | Technik sauber | teilweise | Code und Tests | – | XXL nur sechs Seiten | CI grün bis `d2d517e6` (48023306156), `90699fce` wartet (48026584746); neue Tests GP-0199 bis GP-0202 | Stufe-1-Rundgang fehlt; Dunkel und größte Schrift für Zustimmung, Kamera, Abo, Bezahlseite nicht im Fotosatz. Alter Weg im Abo-Artikel behoben (GP-0200). | = (Code besser) |
| A20 ⛔ | Eigenständig, Alter, Schutz | teilweise | Code | teils | – | 18+ `Recipe.swift:52`; `docs/VARIANTEN.md:48,57` (cznay1) | Fotovergleich mit Schwester-Apps und Rechtsfrage 18+ fehlen. | = |

### Teil B1 (Essen und Ziele)

| Nr. | Kurzname | Stand | Beleg | Code allein | Fundstelle | Lücke | Δ |
|---|---|---|---|---|---|---|---|
| B1.1 | Nach Fett fragen, Portion anpassbar | teilweise | Code | teils | `MealResultView.swift:234`, `:237`, `de.strings:1214` | E7/F5 ändern die Richtung; Korrektur-Blatt nicht im Fotosatz. | = |
| B1.2 | Gemischte Gerichte unsicherer | teilweise | Code, gemessen (alt) | ja | `MealResultView.swift:324` | Gröbere Schätzung nicht gemessen. | = |
| B1.3 | Schnell nachtragen ohne Foto | teilweise | Code | ja | `Sources/Z2PlusSheet.swift`; XXL „Eintragen“ `screenshots.txt:652` | Ungesehen. | = |
| B1.4 | Essstörungs-Hilfe, Ziel klar | teilweise | Code und Tests | ja | `Sources/Protection.swift`, `Tests/Z2Gp0090ProtectionAllPagesTests.swift` | Schutzfall-Fotos Stufe 2 nicht im Belegsatz. | = |

## 2. Vorläufige Punktzahl (Fassung 3.2, Stand `90699fce`)

Rechenweg: erfüllt 2, teilweise 1, offen oder nicht geprüft 0.

- **Teil A:** A1, A2 offen (0); 19 teilweise (je 1) = 19 von 42. 19 ÷ 42 × 40 = 18,10 → **18,1**.
- **Teil B (B1):** 4 × teilweise = 4 von 8. 4 ÷ 8 × 20 = **10,0**.
- **Eigenes Soll:** `SOLL.md` unverändert seit der letzten Bewertung (nicht im Diff `2785b856..90699fce`). P6 offen,
  15 teilweise = 15 von 32. 15 ÷ 32 × 40 = 18,75 → **18,8**. Weiter nicht belastbar (Soll nennt noch Spanne und
  Überschuss, vom Masterplan und 38a überholt).
- **Summe vorläufig: 18,1 + 10,0 + 18,8 = 46,9.** Unterschied zu 46,9: **±0** in jedem Teil.

Warum keine Bewegung:
- Der Fotolauf ist ein echter Fortschritt (erstmals alle acht Pflichtfotos der Stufe 2 erzeugt), hebt aber nach dem
  Wortlaut keinen Punkt: ungesehen, älter als `90699fce`, nicht unter `docs/qualitaet/GainPlate/` (Abschnitt 0).
- GP-0200 (Datenblatt, Abo-Weg) und GP-0202 (Wünsche) schließen Code-Lücken (L2, L3, A18), aber die Punkte waren schon
  „teilweise“ und brauchen für „erfüllt“ Foto oder Vergleichszahl.
- GP-0201 bringt einen neuen Befund bei A17 (Zusatz zum KI-Dienst fehlt, Satz nicht mehr „überall gleich“). Der Stand
  bleibt „teilweise“, „Code allein“ sinkt von ja auf teils.
- Sperrpunkte nicht voll erfüllt: A1 (offen), A3, A4, A12, A19, A20, A21 (teilweise). **Nicht einreichbar.**

**Einordnung „Code allein“ (keine neue Zahl):** 11 Teil-A-Punkte auf „ja“ (A3, A4, A5, A6, A8, A10, A11, A13, A14,
A15, A21; A17 fällt heraus). Bestätigt ein angesehener Fotosatz am Stand das, wären es Teil A 11 × 2 + 8 × 1 = 30 von
42 = **28,6** (vorher 29,5) und Teil B 7 von 8 = **17,5**. Mit dem unveränderten Soll ergäbe das 28,6 + 17,5 + 18,8 =
64,9 (Rechenbeispiel, keine Bewertung). Der größte Hebel bleibt: Fotos **ansehen** und am letzten Stand neu erzeugen.

## 3. Lückenliste

Klassen: **(a)** nur App-Code, ohne Inhaber · **(b)** Entscheidung des Inhabers · **(c)** Kern, Bezahlseite,
Vermittler, CI oder Regelwerk · **(d)** Fotos, Messungen, Menschen.

| Nr. | Lücke | Klasse | Was zu tun ist |
|---|---|---|---|
| A1 ⛔ | Kein Gratis-Ergebnis ohne Test | **(b) F14** | Antwort abwarten; danach berührt es `PremiumGate` und den Bezahlablauf (c). |
| A2 | Preis erst auf der Bezahlseite | **(b) F9**, dann (a) | Nach F9: Zeile mit `Product.displayPrice`, nie fest eingetippt. |
| A3 ⛔ | 14 statt 7 Tage | **(b) F9/E5**, (c) App Store Connect | PR 390; dabei `s2.help3.subscription.body` (`de.strings:2267`, fest „14 Tage“) mitziehen. |
| F-1 (alle Foto-Punkte) | Fotos ungesehen | **(d)** | Ein Zugang mit Leseschlüssel sieht die 18 Bilder an und trägt je Foto „zeigt / zeigt nicht“ ein. |
| F-2 (alle Foto-Punkte) | Fotos älter als `90699fce` | **(c)** Fotolauf, **(d)** | Gleiche Auswahl am letzten Stand neu laufen lassen, sobald CI grün ist. |
| F-3 (alle Foto-Punkte) | Ablage `qa/privat/` statt `docs/qualitaet/GainPlate/` | **(c)** Regelwerk | Messlatte sagt nicht, wie private Belegfotos abgelegt werden; Klärung im Messlatten-Strang. Bis dahin zählt nur das LIESMICH (PR 416) als Verweis. |
| A17 | Kamera-Satz ohne Zusatz zum KI-Dienst; nicht „überall gleich“; Einheitssatz-Test prüft einen Text, der an der Kamera nicht mehr erscheint | **(a)** | Top 1. |
| A17 (Datenblatt) | `APP.md` nennt für den KI-Dienst keine Aufbewahrung und kein Training, die Zustimmung (`de.strings:697`) sagt es aber | **(c)** Recht/Regelwerk (A17: „Wortlaut ist eine Rechtsfrage“), Quelle **(d)** | Nr. 17 (`MESSLATTE.md`): „nur soweit belegt“. Quelle der Aussage prüfen und im Datenblatt nennen; nichts erfinden. |
| A11, B1.1 | Belegfoto 4 zeigt das Eintrags-Detail, nicht „ergänzen und neu auswerten“ | **(a)** | Top 2. |
| A8, A13, A7 | Belegfoto 3 zeigt nicht das ganze Ergebnis | **(a)** | Top 3. |
| A19 ⛔ | Dunkel und größte Schrift fehlen für Zustimmung, Kamera, Abo, Bezahlseite | **(a)** Fotoliste, **(d)** Lauf | Top 4. Stufe-1-Rundgang weiter (c)/(d). |
| alle Foto-Punkte | Prüfer weiß nicht, was auf jedem Foto zu sehen sein muss | **(a)** | Top 5. |
| A7, A12 ⛔ | „Meist zwischen …“ in Stufe 2 | **(b) F4** (PR 392 fertig) | Genauigkeit (G-15, verdeckter Lauf) **(d)**, Modell **(b) F3**. |
| A9, A10 | Messung am alten Stand | **(d)** | Kleiner Satz nach Rezeptänderung. |
| A16 | Direktvergleich fehlt | **(d)** | Tipper und Zeit gegen einen KI-Chat, dreimal. |
| A18 | „kürzer als Cal AI“ nicht prüfbar | **(d)**; Bremse **GP-0203 in Arbeit** | Keine Zahl für Cal AI erfinden. |
| A20 ⛔ | Fotovergleich Schwester-Apps, Rechtsfrage 18+ | **(d)**, **(b)** | – |
| B1.2 | Gröbere Schätzung nicht gemessen | **(d)** | Im Prüflauf getrennt ausweisen. |
| Soll | `SOLL.md` veraltet | **(c)**, teils (b) | Nach Masterplan Nr. 1 neu fassen, dann neu zählen. |

Erledigt seit 46,9: L2 (Abo-Artikel nannte „Plan › …“; jetzt `s2.help3.subscription.body` mit „Profil › Ich › Abo“,
`HelpCenter.swift:65`, Wo-Zeile `de.strings:5276`), L3 (`APP.md:79` ohne „wächst das Kalorienziel“, Test
`Tests/Z2Gp0200DataSheetAndHelpTests.swift`), Seite „Wünsche“ (GP-0202), Belegfoto-Liste (GP-0199).

## 4. Top 5 der Klasse (a), nach Nutzen

Keiner ändert `Packages/PhotoCore`, die Bezahlseite, `Estimate.swift` oder CI; keiner wiederholt GP-0195 bis GP-0203.
Jeder Bau an Ergebnis, Kamera oder Fotoliste macht einen neuen Fotolauf nötig (ist wegen GP-0202 ohnehin fällig).

1. **Kamera-Satz um den Zusatz zum KI-Dienst ergänzen und wieder an den Einheitssatz binden** (A17, Belegfoto 2).
   - *Lücke:* `gp201.capture.privacy` und `.fine` (`de.strings:5344-5345`, EN gleich) sagen „Der Vermittler speichert
     nichts“ ohne den Zusatz, den A17 verlangt; die Zustimmung sagt ihn schon (`kern.consent.who.detail`,
     `de.strings:697`). Der Test verbietet „training“ (`Tests/Z2Gp0201CapturePrivacyTests.swift:55`).
     `GainPrivacy.keysWithSentence` (`DataStatements.swift:15`) prüft `kern.capture.private`, das an keiner Kamera mehr
     erscheint.
   - *Bau:* beide `gp201`-Texte (DE + EN) um den Satz aus `kern.consent.who.detail` ab „Nach seinen Bedingungen …“
     ergänzen (wortgleich, kein neuer Anspruch); in `DataStatements.swift` eine Liste `keysWithAIServiceNote` mit
     `kern.consent.who.detail` und beiden `gp201`-Schlüsseln; `kern.capture.private` aus `keysWithSentence` nehmen oder
     als „nur Kern-Ersatz, nicht sichtbar“ kennzeichnen.
   - *Test:* `Z2Gp0201CapturePrivacyTests` umdrehen: Jeder Kamera-Satz enthält in DE und EN denselben Zusatz wie
     `kern.consent.who.detail` (Text nach dem Platzhalter gleich); „nicht gespeichert“ bleibt verboten. Neuer Test:
     Jede `ScanFlowConfig` der App (`Recipe.scanConfig`, `PhotoMode.allCases`, `OwnFoodPhoto`) hat einen
     `capturePrivacyLine`, der den Zusatz enthält.
   - *Grenze:* Ob die Aussage über den Dienst stimmt, prüft das nicht; das ist die vorgemerkte Rechtsfrage und das
     Datenblatt (c)/(d).
2. **Belegfoto 4 auf das echte Korrektur-Blatt umstellen** (A11, B1.1).
   - *Lücke:* Foto 4 ist `privat-gp0152-eintrag-detail-s2-hell` (`Z2BelegShots.swift:21`, `screenshots.txt:436`), also
     das Eintrags-Detail; das Blatt „Ergänzen und neu auswerten“ (`MealResultView.swift:165-175`) ist nie im Bild.
     Der Kern bietet dafür schon `scan.opensCorrectionForShot` (`-shotCorrect YES`, `ScanFlow.swift`), GainPlate nutzt es
     nicht.
   - *Bau:* in `MealResultView.onAppear` (`:142`) `if scan.opensCorrectionForShot { showCorrection = true }`; neue Zeile
     `privat-s2-beleg-4-korrigieren -shotStage 2 -seedDemo YES -newSurface YES -surfaceStage2 YES -shotScan YES -shotCorrect YES`;
     `Z2BelegShots.pflichtfotos` Nr. 4 auf diese Zeile (Eintrags-Detail als zweites Foto behalten).
   - *Test:* `Z2Gp0199BelegShotsTests` erweitern: Nr. 4 enthält eine Zeile mit `-shotScan YES` und `-shotCorrect YES`;
     ohne `shotCorrect` bleibt `showCorrection` beim Öffnen falsch (über eine kleine reine Funktion
     `MealResultView.opensCorrectionOnAppear(scan:)` prüfbar).
   - *Grenze:* Neu auswerten am Gerät mit echter KI bleibt (d).
3. **Belegfoto 3 „bis zum Ende“: Ergebnis in zwei bis drei Abschnitten fotografieren** (A8, A13, A7, B1.2).
   - *Lücke:* ein einziges Bild (`screenshots.txt:358`) vom langen Ergebnis (`MealResultView.swift:188-260`); Quelle
     (`:248`) und Begründungen (`:321-339`) liegen weiter unten.
   - *Bau:* in `MealResultView` den vorhandenen `ScrollViewReader` (`:188`) nutzen: Anker `.id("beleg-mitte")` an der
     Begründung, `.id("beleg-ende")` an `SourceNote`; ein App-Startschalter `-z2ResultScroll mitte|ende` (nur mit
     `-shotStage`, wie `Z2BelegShots.profileRow`) rollt beim Öffnen dorthin (Muster: Wiederwert
     `ItemResultView.swift:299-302`). Zeilen `privat-s2-beleg-3-ergebnis-mitte` und `-ende`; Nr. 3 listet alle drei.
   - *Test:* Schalter wirkt nur mit `shotStage`; jede Zeile von Nr. 3 hat Stufe-2-Schalter; jeder Anker-Name aus
     `Z2BelegShots` kommt in `MealResultView.swift` als `.id(...)` vor.
   - *Grenze:* Ob am Ende wirklich nichts abgeschnitten ist, zeigt erst das angesehene Foto (d).
4. **Dunkel und größte Schrift für alle Pflicht-Bildschirme** (A19 ⛔, Belegfoto 7 und 8).
   - *Lücke:* Dunkel nur Ergebnis und Detail (`screenshots.txt:378, 462`), größte Schrift nur sechs Hauptseiten
     (`:650-655`); Zustimmung, Kamera, Abo, Bezahlseite und Ergebnis fehlen in beiden.
   - *Bau:* je eine Zeile im Block `dark` und je eine mit `UICTContentSizeCategoryAccessibilityXXXL` für Foto 1, 2, 3,
     5, 6 (gleiche Schalter wie die hellen Zeilen); `Z2BelegShots.pflichtfotos` Nr. 7 und 8 listen sie.
   - *Test:* Für jede Nummer 1–6 gibt es in `screenshots.txt` eine Zeile im `dark`-Block und eine mit `...XXXL`,
     beide mit `-newSurface YES -surfaceStage2 YES`.
   - *Grenze:* Bezahlseite selbst kommt aus dem Kern; hier wird nur fotografiert, nichts an ihr geändert.
5. **Prüfliste je Belegfoto im Code** (alle Foto-Punkte; macht „Inhalt ungeprüft“ schnell abarbeitbar).
   - *Lücke:* `Z2BelegShots.pflichtfotos` (`Z2BelegShots.swift:17-26`) nennt nur Fotonamen, nicht, was zu sehen sein muss;
     der Prüfer mit Schlüssel hat keinen festen Maßstab.
   - *Bau:* je Eintrag ein Feld `mussZeigen: [String]` mit Text-Schlüsseln, z. B. 1: `kern.consent.title`,
     `kern.consent.who.title`; 2: `gp201.capture.privacy`; 3: `z2.range.line` bzw. die „ca.“-Zeile und
     `SourceNote`-Text; 4: `correct.title`; 5: `np13.sub.manage`; 6: keine App-Schlüssel (Kern), dafür der Beispielpreis
     aus `Recipe.swift:43-44`. Daraus erzeugt ein Test eine Tabelle, die der Prüfer abhakt.
   - *Test:* Jeder genannte Schlüssel existiert in DE und EN; jeder Schlüssel kommt in der Quelldatei des Bildschirms
     vor (Zuordnung Nummer → Datei im Test fest), damit die Liste nicht veraltet.
   - *Grenze:* Das Ansehen selbst und das Eintragen unter `docs/qualitaet/` bleiben (c)/(d).

## Was diese Bewertung nicht leistet

Kein Foto angesehen (kein Leseschlüssel), kein Gerät, kein KI-Lauf, keine Prüfer-Zahl. CI für `90699fce` lief beim
Lesen noch nicht. Ob die Aussage „nach seinen Bedingungen nicht zum Training, kurz vorgehalten“ stimmt, ist nicht
geprüft (Rechtsfrage, Datenblatt). Freigabe bleibt getrennt (Nr. 11): verdeckter Lauf, Direktvergleich,
Technik-Rundgang und Datenblatt-Prüfung am selben Stand, Rechtsprüfung und das Ja des Inhabers fehlen.
