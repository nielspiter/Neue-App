# GainPlate – TestFlight für Block 2 (19.–23.12.2026)

> Hinweis 30.12.2026: Die Probezeit ist inzwischen 7 Tage (App und Texte). Wo unten 14 Tage steht, ist der damalige Stand gemeint.

Grundlage: GainPlate · Masterplan Nr. 1 (8.12.2026), Abschnitt 4 „Test-Fassung auf deinem iPhone 19.–23.12.“, Block 2
und Vorschlag F12 („nur ansehen, ohne Prüfauftrag“). Stand des Codes: Zweig `claude/project-thread-rszyxa`, Commit
`3258b81f` (8.12.2026). Zeilenangaben beziehen sich auf diesen Stand. Diese Seite ändert nichts am Code und löst nichts aus.

---

## 1 Testhinweis für TestFlight („Was soll getestet werden?“)

Zum Einfügen in App Store Connect → TestFlight → Build → „Was soll getestet werden?“. Jede Sprache bleibt deutlich unter
4000 Zeichen. Kein Prüfauftrag, keine Liste zum Abhaken (F12).

### Deutsch

```
Danke, dass du reinschaust! Du musst nichts prüfen und nichts abhaken. Schau dir einfach in Ruhe an, was neu ist.

Was neu ist:

1. Foto in 3 Tippern: Unten in der Mitte tippen, auslösen, auf „Heute“ auf der Karte mit den Werten „Ins Tagebuch eintragen“ tippen. Zum Ändern gibt es „Ansehen und eintragen“.
   Die Kamera geht direkt auf, sobald deine Testzeit läuft. Die Testzeit startest du auf der Bezahlseite.
   In dieser Test-Fassung kostet das nichts, Apple bucht nichts ab.

2. Reihe in der Kamera: Unter dem Auslöser stehen Strichcode, Suchen und Gemerkte.
   So kommst du auch ohne Foto schnell zu deiner Mahlzeit.

3. Heute: Die Startseite mit deinen Werten für den Tag.

4. Fortschritt: Eine Linie zeigt deinen Plan, eine zweite deinen echten Verlauf.
   Der Abstand dazwischen ist schraffiert, der Weg bis zum Ziel ist schon zu sehen.
   Die zweite Linie erscheint, sobald du ein- bis zweimal dein Gewicht eingetragen hast.

5. Das Plus-Blatt ist jetzt nur für Mahlzeiten: Foto, Strichcode, Suchen, Gemerkte.
   Training und Gewicht trägst du jetzt auf „Fortschritt“ ein.

Wenn dir etwas auffällt:
Sag es mir einfach, so wie es dir einfällt. Ein Satz reicht, zum Beispiel „Das hier verstehe ich nicht“
oder „Das sieht komisch aus“. Ein Bildschirmfoto hilft, ist aber kein Muss.
Ganz unten im Profil steht klein die Nummer dieser Fassung. Die kannst du dazu nennen, musst du aber nicht.
```

### English

```
Thanks for taking a look! There is nothing to check and nothing to tick off. Just look around and see what is new.

What is new:

1. Photo in 3 taps: tap the middle button at the bottom, take the photo, then tap "Add to diary" on the card in Today that shows the values. To change something, use "Review and log".
   The camera opens right away once your free trial is running. You start the trial on the subscription screen.
   In this test version it costs nothing, Apple does not charge you.

2. Row in the camera: below the shutter you find Barcode, Search and Saved.
   So you can quickly add a meal without a photo, too.

3. Today: the start screen with your numbers for the day.

4. Progress: one line shows your plan, a second line shows how it is really going.
   The gap between them is shaded, and the way to your goal is already visible.
   The second line appears once you have entered your weight once or twice.

5. The plus sheet is now for meals only: Photo, Barcode, Search, Saved.
   Training and weight now go on "Progress".

If something catches your eye:
Just tell me, in your own words. One sentence is enough, for example "I don't get this"
or "this looks odd". A screenshot helps but is not needed.
At the very bottom of Profile you see the number of this version. You can mention it, but you don't have to.
```

Hinweise zu den Aussagen im Text (für Claude, nicht zum Einfügen):

- „3 Tipper“ (UI-Test, Grenze 3, Lauf 48227123467; vor GP-0266 gemessen 4), Karte mit Werten und Eintragen: `Sources/Z2CardBook.swift`; Kamera direkt: `Sources/Z2MiddleCamera.swift:18-20` (Kamera nur in Stufe 2 und nur, wenn eine Schätzung
  starten darf), Aufruf `Sources/Views/RootView.swift:445`. Ohne Testzeit oder Abo öffnet die Mitte das Plus-Blatt
  (`PremiumRules.swift:121-124`, `freeEstimates = 0` in `PremiumRules.swift:115`). Darum steht im Text, wie die Testzeit startet.
- Reihe in der Kamera: `Z2MiddleCamera.rowChoices`/`entries`, eingehängt in `RootView.rescuingConfig`. Seit GP-0258 nicht
  bei den Bedienungshilfen-Schriftgrößen (`Z2MiddleCamera.showsRow`); dort bleiben die Wege im Plus-Blatt.
- Fortschritt Soll/Ist: `Sources/Z2PlanCourse.swift:53-55`, Karte `Sources/Views/NewProgressView.swift:66-70`; solange
  Wiegungen fehlen, zeigt `Z2PlanCourseWaiting` eine Zeile („1 oder 2“ fehlende Wiegungen, Kopfkommentar der Datei).
  Braucht einen Plan mit Start- und Zielgewicht; im Schutzfall und in der zahlenarmen Ansicht keine Karte.
- Plus-Blatt nur Mahlzeiten: `Sources/Z2PlusSheet.swift:26` (`[.photo, .barcode, .search, .saved]`), `:29` (Training und
  Gewicht ausgelagert), Einschalten `Sources/Views/NewEntrySheet.swift:29`.
- Kostenloser Kauf in der Test-Fassung: `docs/EINRICHTUNG.md` Schritt 4 (Zweig `cznay1`): „Im TestFlight-Build kannst du
  Käufe kostenlos testen (Apple-Testumgebung).“
- Fassungsnummer unten im Profil: `Sources/Views/NewProfileView.swift:229-231` (D99).
- „Heute“ ist bewusst allgemein gehalten: Ob Kalender (E11) und Kachel-Varianten (E12) bis zum Bau fertig sind, steht
  nicht fest (siehe Abschnitt 4). Vor dem Einfügen an den tatsächlichen Stand anpassen.

---

## 2 Stand der Schalter in einer TestFlight-Fassung (nach Code)

Wie die App „TestFlight“ erkennt: Die TestFlight-Fassung wird in der Release-Konfiguration gebaut (`#if DEBUG` ist also
aus) und hat einen Sandbox-Beleg. `NewSurface.testDefault` ist dann `true`
(`Sources/NewSurface.swift:18-23`: `receipt?.lastPathComponent == "sandboxReceipt"`). Davon hängen die meisten Schalter ab.
App-Store-Fassung: `false`. Entwicklungs-Läufe, Tests und automatische Bildschirmfotos (Debug): `false`
(`NewSurface.swift:19-20`), deshalb zeigen Bildschirmfotos ohne Startargument nicht denselben Ab-Werk-Stand wie TestFlight.

Wichtig: Alle Ab-Werk-Werte gelten nur, solange auf dem iPhone nichts gespeichert ist (`NewSurface.swift:30`,
`Sources/Design/SurfaceStyle.swift:205-206`). Hat der Inhaber in einer früheren TestFlight-Fassung den Test-Schalter im
Profil umgelegt (`Sources/Views/TestSurfaceSwitch.swift:7-8`), bleibt diese Wahl nach dem Update erhalten.

### In TestFlight AN

| Was | Beleg | Bemerkung |
| --- | --- | --- |
| Neue Oberfläche (Heute, Fortschritt, Profil) | `NewSurface.swift:10` (`released = false`), `:16-23`, `:30` | an über `testDefault`, nicht über `released` |
| Stufe 2 „eigenes Aussehen“ | `Design/SurfaceStyle.swift:194` (`stage2Default = NewSurface.testDefault`) | Voraussetzung für alle Z2-/GP-Bausteine unten |
| Mitte öffnet Kamera (Foto = 3 Tipper gemessen nach GP-0266) | `Z2MiddleCamera.swift:13-20`, `RootView.swift:445` | nur mit Zugang (Testzeit/Abo) und unter der Tagesgrenze |
| Kamera-Reihe Strichcode/Suchen/Gemerkte | `Z2MiddleCamera.swift:23-25`, `RootView.swift:350-351` | |
| Plus-Blatt nur Mahlzeiten | `Z2PlusSheet.swift:18-19`, `:26`, `:29` | |
| Fortschritt Soll/Ist | `Z2PlanCourse.swift:53-55`, `Views/NewProgressView.swift:66-70` | |
| USDA-Grundlebensmittel in der Suche | `P2BasicFoods.swift:85` (`sourceVerified = false`), `:86-92` (`sourceVerified \|\| NewSurface.testDefault`) | App Store: aus, bis der USDA-Lauf mit Abgleich grün ist |
| Test-Schalter „alte/neue Fassung, Stufe 2“ im Profil und auf der Plan-Seite | `DepthTestLog.swift:44-50`, `Views/NewProfileView.swift:226`, `Views/PlanScreen.swift:49` | nur Test-Fassung, nie App Store |
| Testmodus Tiefensensor (wählbar, ab Werk aus) | `DepthTestLog.swift:44-57` | kostet vier KI-Aufrufe je Foto, wenn eingeschaltet |
| Knopf „Testzugang freischalten (nur TestFlight)“ | Kern `Packages/PhotoCore/Sources/PhotoCore/Access/Purchases.swift:185-193`, `Paywall/PaywallView.swift:505-508` | erscheint nur, wenn Apple keine Abos liefert (Fehlerzweig mit „Erneut versuchen“) |

### In TestFlight AUS

| Was | Beleg | Bemerkung |
| --- | --- | --- |
| Neue Oberfläche für alle (Freigabe P16) | `NewSurface.swift:10` (`released = false`) | betrifft nur App Store; TestFlight siehe oben |
| Abnehmen / Definieren im Fragebogen (F10) | `GoalModes.swift:111` (`LoseRules.released = false`), `:101-107` | `-shotLoseOffer` wirkt nur in Debug (`:102-105`) |
| Phasenfolge mit Definieren | `GoalModes.swift:60-61` (`allowsDefinePhase` hängt an `LoseRules.offered`) | folgt F10 |
| Tageswertung 1 bis 10 (E10) | `NewDayScore.swift:83` (`enabled = false`), Abfrage `:85-88` | Rückbau erledigt |
| Natrium auf den Kacheln (E12) | `Z2TileVariant.swift:38` (Ballaststoffe und Zucker, ohne Natrium) | |
| Gratis-Schätzungen ohne Testzeit/Abo | `Recipe.swift:37` (`freeScans: 0`), `PremiumRules.swift:115` (`freeEstimates = 0`) | ohne Zugang keine Foto-/Text-Schätzung |
| Beispielpreise 30,99 €/5,99 € | `Recipe.swift:44-45`; benutzt nur in Debug mit `shotStage` (Kern `Onboarding/OnboardingFlow.swift:189-198`) | in TestFlight kommen Preise und Testzeit von Apple (Sandbox), siehe unten |
| Bildschirmfoto-Schalter `shot*` | z. B. `PremiumRules.swift:160-171` (`shotStage`, `shotFree`, `shotDailyCap`, `shotPremiumInfo`) | nicht per `#if DEBUG` abgetrennt, wirken aber nur mit Startargument; TestFlight startet ohne Startargumente, also aus |

### Hängt vom Inhaber ab (Block 1, 9.–13.12.)

| Frage | Stand im Code für TestFlight | Was bei welcher Antwort zu ändern wäre |
| --- | --- | --- |
| **F9 Preise / was bleibt gratis** | App zeigt Preise aus App Store Connect (Kern `Access/Purchases.swift:141-153` für die Testzeit, `product.displayPrice` im Fragebogen `OnboardingFlow.swift:175-185`). Hinterlegt zum Anlegen bei Apple: `scripts/asc_preise.json:4` = 5,99 € Monat, 30,99 € Jahr. Masterplan-Vorschlag F9: 29,99 €/Jahr, 8,99 €/Monat. Beispielpreise `Recipe.swift:44-45` (30,99/5,99) wirken in TestFlight nicht. | Bei neuem Preis: `scripts/asc_preise.json` und Lauf „Abos bei Apple anlegen“ (`asc-abos.yml`, ändert App Store Connect, nur nach Ja), dazu `Recipe.swift:44-45`, `Config/Store.storekit:22,53`, `docs/PREISE.md`. Welche Preise derzeit wirklich in App Store Connect stehen, ist aus dem Code nicht zu sehen. |
| **E5 Testzeit (Masterplan: 7 Tage)** | Widersprüchlich: `Recipe.swift:42` `trialDays: 14`; daraus der Satz „%d Tage gratis testen“ (`Views/PremiumViews.swift:61-65`, Text `pay5.trial`) = **14 Tage**; Hilfetext `Resources/de.lproj/Localizable.strings:2266-2267` nennt fest „14 Tage“; `PremiumRules.swift:102` Kommentar „14-Tage-Test“. Das Anlege-Skript setzt bei Apple aber **7 Tage** nur fürs Jahresabo (`scripts/asc_abos.py:186` `ONE_WEEK`, `:223-225`). Die Bezahlseite selbst zeigt, was Apple liefert (`Purchases.swift:141-153`). Lokale Kauf-Testdatei: 2 Wochen für beide Abos (`Config/Store.storekit:28-29,59-60`, nur Tests). | **Vor Block 2 angleichen**, sonst kann die Test-Fassung an zwei Stellen 14 Tage und auf der Bezahlseite 7 Tage zeigen. Bei 7 Tagen: `Recipe.swift:42`, Hilfetexte DE/EN, `Store.storekit`, Kommentar `PremiumRules.swift:102`; die Tagesgrenze im Test (`PremiumRules.swift:103`, 5 je Tag) bleibt davon unberührt. |
| **F10 Abnehmen einschalten** | aus: `GoalModes.swift:111` | Bei „ja“ (nach der Rechtsprüfung) `LoseRules.released = true` (einziger Schalter laut Kommentar `GoalModes.swift:108`). |
| **F1 Gesundheitswert je Mahlzeit** | **an** in TestFlight: `Z2MealScore.swift:115-127` hängt nur an Stufe 2 und Schutz, kein eigener Aus-Schalter. Sichtbar nach dem Foto (`Views/MealResultView.swift:264-268`), im Eintrag (`Views/DiaryView.swift:1021`) und als Hilfe-Artikel (`Z2HelpArticles.swift:11`, `:30`). | Vorschlag F1 „ja, ausbauen“: Bei „ja“ vor dem Bau der Test-Fassung entfernen oder abschalten (drei Stellen plus Hilfe-Artikel), sonst sieht der Inhaber genau das, was er „Blödsinn“ nannte. |
| **F13 Vitamine** | **an** in TestFlight (Stufe 2): aufklappbare Karte „Mikronährstoffe“ nach dem Plan mit Ballaststoffen, Salz, Calcium, Magnesium, Eisen, Vitamin D (`Z2StartFlow.swift:149`, Abfrage `:151-155`, Anzeige `Views/PlanRevealView.swift:176-179`). Masterplan Nr. 1, E10: „keine Vitaminlisten“. | F13 steht nicht in Masterplan Nr. 1 (dort nur F1–F12); die Frage selbst und die Antwort kenne ich nicht aus dem Repo. Je nach Antwort die Karte abschalten oder auf die Werte ohne Vitamine kürzen. |

Sonst wirksame Zahlen in TestFlight (Bezahlmodell, nicht vom Inhaber offen gestellt): faire Grenze 5 Schätzungen am Tag in
der Testzeit, 8 im Abo (`PremiumRules.swift:101-106`); die Testzeit erkennt die App an Apples Einführungsangebot
(`PremiumRules.swift:176-197`).

---

### Vor Block 2 einheitlich machen – nach der Antwort des Inhabers (Koordinator, 8.12.2026)

Code wird dafür jetzt nicht geändert. Sobald der Inhaber in Block 1 geantwortet hat:

1. **Testzeit (E5):** App nennt 14 Tage (`Sources/Recipe.swift:42`, `Views/PremiumViews.swift:61-65`, Hilfetexte
   `Localizable.strings:2266-2267`), das Einrichtungs-Skript `scripts/asc_abos.py:186` legt bei Apple 7 Tage an, nur fürs
   Jahresabo. App, Hilfetexte und App Store Connect auf denselben Wert bringen.
2. **Preise (F9):** In `asc_preise.json:4` stehen 5,99 €/30,99 €, der Masterplan schlägt 8,99 €/29,99 € vor. Nach der
   Antwort App Store Connect, Store-Texte und Beispielpreise angleichen.
3. **Gesundheitswert (F1):** in TestFlight sichtbar, ohne eigenen Aus-Schalter (`Sources/Z2MealScore.swift:115-127`); bei
   „ausbauen“ vorher PR 365 einmischen.
4. **Vitamin-D-Karte (F13, vorgeschlagen):** im Start sichtbar (`Sources/Z2StartFlow.swift:149`,
   `Views/PlanRevealView.swift:176`); nach der Antwort entfernen oder lassen.

**Bauweg (übernimmt der Koordinator):** rszyxa (und e4wcma) vor Block 2 nach hebc7k einmischen, deutlich vor dem 19.12.,
danach eigene CI auf genau diesem Stand.

## 3 Vor dem Hochladen (Liste für Claude, nicht für den Inhaber)

**Freigabe:** Hochladen nur nach Auftrag des Koordinators; der Masterplan setzt die Test-Fassung auf 19.–23.12.
`docs/UEBERGABE.md` (cznay1) nennt für die Test-Fassung GainPlate den Termin 20.12.

1. **Stand zusammenführen.** GainPlate-Code liegt auf `claude/project-thread-rszyxa`; Zugang 1 führt nach
   `claude/project-thread-hebc7k` zusammen (`docs/UEBERGABE.md` Abschnitt 0, cznay1). Alle bisherigen GainPlate-Läufe von
   „TestFlight“ liefen auf `hebc7k` (zuletzt Lauf-Nr. 131, 8.12.2026 06:38 UTC). Am 8.12. abends fehlen auf `hebc7k`
   68 Commits von `rszyxa` (111 Dateien unter `Apps/GainPlate` und `Packages/PhotoCore` verschieden). Erst einmischen, dann bauen.
   **Stand 8.12.2026 23:34 UTC: erledigt.** PR 517 (rszyxa → hebc7k, mit GP-0258/PR 518) ist eingemischt, hebc7k `b27deabb`.
   Push-Lauf 48187918103 grün: „Übersetzungen und Proxy“, „Kern-Tests“ (lief, nicht übersprungen), „App bauen (GainPlate)“ mit
   Tests. Analyse: `docs/masterplan/intern/GainPlate-uebernahme-rszyxa-hebc7k.md` (cznay1). Alles, was danach auf `rszyxa`
   dazukommt, braucht vor dem Bau eine neue Übernahme.
2. **Schalter aus Abschnitt 2 nach den Antworten aus Block 1 umstellen** (mindestens E5 Testzeit angleichen, F1, F13; F10 nur
   nach Ja und Rechtsprüfung). Jede Umstellung als eigener PR mit grüner CI.
3. **Grüne CI auf genau dem Stand, der gebaut wird.** Die letzten Einmisch-Commits auf `rszyxa` tragen `[skip ci]`; grün
   waren die PR-Läufe (z. B. GP-0245 Lauf 48130575836, GP-0250 Lauf 48146732557). `.github/workflows/ci.yml:17`: „Vor
   TestFlight und Einreichen immer ein Lauf hier (Xcode 26).“ Also CI per „Run workflow“ (`workflow_dispatch`, `ci.yml:8`) auf
   dem Bau-Zweig starten und grün abwarten.
4. **Frischer Fotolauf** auf demselben Stand: Workflow „Bildschirmfotos“ (`.github/workflows/screenshots.yml`, Eingaben
   `apps` = GainPlate, `teile` z. B. 2). Bilder vor dem Testhinweis ansehen, vor allem Kamera mit Reihe, Plus-Blatt,
   Fortschritt Soll/Ist, Heute. Achtung: Fotos laufen in Debug, dort ist die neue Oberfläche nur mit Startargument an
   (`NewSurface.swift:6`, `:19-20`).
5. **Bauweg: Workflow „TestFlight“** (`.github/workflows/testflight.yml`), nur `workflow_dispatch`.
   - Eingabe: `app` = `GainPlate` (Standardwert, `testflight.yml:8-12`); Zweig im Feld „Use workflow from“ = der Stand aus Schritt 1.
   - Baut auf `macos-26` (`:17`), Release-Konfiguration (`:80`), unsigniert archiviert und per API-Schlüssel signiert und
     hochgeladen (`:77-112`).
   - **Versionsnummer:** `MARKETING_VERSION: "1.0.0"` aus `Apps/GainPlate/project.yml:18` (nicht im Workflow gesetzt).
   - **Build-Nummer:** `CURRENT_PROJECT_VERSION=${{ github.run_number }}` (`testflight.yml:83`), also die Lauf-Nummer des
     Workflows „TestFlight“; sie zählt über alle Apps (auch Wiederwert-Läufe), steigt also immer. Apple setzt sie nicht selbst
     (`manageAppVersionAndBuildNumber` = false, `:99`). Ein „Re-run“ desselben Laufs behält die Nummer; war der Build schon
     hochgeladen, lehnt Apple dieselbe Nummer ab, dann neuen Lauf starten statt Re-run.
   - Proxy: ohne Proxy-Adresse läuft die App mit Beispiel-Ergebnissen (`testflight.yml:51-53`, Warnung „Keine
     Proxy-Adresse“). Im Lauf-Protokoll prüfen, dass „Proxy:“ mit Adresse erscheint und die Warnung fehlt.
   - Danach 5 bis 15 Minuten Verarbeitung (`:112`). Stand lesend prüfen mit „TestFlight-Stand anzeigen“ (`asc-builds.yml`, nur lesend).
   - Nicht benutzen: `asc-beta-link.yml` (öffentlicher Link, „einreichen“ nur nach Ja des Inhabers) und `asc-abos.yml`
     (ändert Abos/Preise in App Store Connect) ohne ausdrückliches Ja.
6. **Datenblatt-Gerätetest-Punkte** (`Apps/GainPlate/APP.md:119-133`): laut APP.md Teil des Technik-Rundgangs vor der
   Freigabe, ausdrücklich „kein Auftrag an den Inhaber“. Gehören also nicht in den Testhinweis. Mit der Test-Fassung prüfbar
   werden: (1) Netz-Mitschnitt Foto, Text, Suche, Strichcode; (2) kein Aufruf an den Vermittler vor der KI-Zustimmung, auch über
   die Mitte der Menüleiste; (3) Suche erst ab 2 Zeichen nach Tipp-Pause; (4) Diktat auf der Apple Watch; (5) Protokolle im
   Cloudflare-Konto; (6) Geräte-Kennung bleibt nach Neuinstallation gleich. Punkt 4: Die Uhr-App ist derzeit nicht in den
   iPhone-Bau eingebunden (`project.yml`, Kommentar vor `GainPlateWatch`), also mit dieser Fassung nicht prüfbar.
7. **Was der Inhaber dafür eingerichtet haben muss** (nur, was in `docs/EINRICHTUNG.md` auf cznay1 steht):
   - Schritt 1 (Apple): App in App Store Connect, Verträge, Abos `gainplate.premium.yearly`/`.monthly` (1f), API-Schlüssel (1g).
   - Schritt 3: GitHub-Geheimnisse; der Workflow bricht ab, wenn eines der vier Apple-Geheimnisse fehlt (`testflight.yml:31-41`).
   - Schritt 4: TestFlight-App auf dem iPhone; in App Store Connect unter TestFlight → Interne Tests eine Gruppe mit ihm.
   - Alles davon ist laut bisherigen erfolgreichen GainPlate-Läufen (z. B. Lauf-Nr. 131) bereits erledigt; neu einzurichten ist
     nach EINRICHTUNG.md nichts.
8. **Bekannte Risiken**
   - Testzeit 14 gegen 7 Tage (Abschnitt 2, E5): zwei verschiedene Zahlen in derselben Fassung möglich.
   - Gesundheitswert (F1) und Mikronährstoff-Karte mit Vitaminen (F13) sind in TestFlight sichtbar, falls nicht vorher umgestellt.
   - Gespeicherte Test-Schalter aus früheren Fassungen gehen vor dem Ab-Werk-Wert (`NewSurface.swift:30`,
     `SurfaceStyle.swift:205-206`): Sieht der Inhaber die alte Oberfläche, im Profil den Test-Schalter prüfen.
   - Kamera nur mit Testzeit/Abo: ohne gestartete Testzeit öffnet die Mitte das Plus-Blatt, nicht die Kamera
     (`Z2MiddleCamera.swift:18-20`). Steht so im Testhinweis.
   - Liefert Apple die Abos nicht (z. B. Abo noch nicht bereit), erscheint nur der Knopf „Testzugang freischalten (nur TestFlight)“.
   - Ohne Proxy-Adresse nur Beispiel-Ergebnisse (siehe Schritt 5).
   - Wiederholter Lauf mit gleicher Build-Nummer (siehe Schritt 5).

---

## 4 Offen / unsicher (im Code nicht belegt)

- **F13**: Steht nicht in Masterplan Nr. 1 (Fragen F1–F12). Wortlaut, Vorschlag und Antwort sind mir nicht bekannt; ich habe
  nur die Stellen gefunden, an denen Vitamine/Mikronährstoffe sichtbar sind (Abschnitt 2). Weitere Mikronährstoff-Anzeigen
  (z. B. `Z2Cascade.swift:53` „microNutrients“, Nährwert-Details in `Nutrients.swift`) habe ich nicht einzeln auf Vitamine geprüft.
- **Preise und Testzeit in App Store Connect**: Was dort wirklich eingetragen ist (Preis, 7 oder 14 Tage, Monatsabo mit oder
  ohne Testzeit), sieht man nur dort; `asc_abos.py` legt nur fürs Jahresabo 7 Tage an. `docs/EINRICHTUNG.md` 1f nennt
  für Kalorienzähler 14 Tage, Masterplan E5 sagt 7 Tage.
- **„Heute“**: Ob Kalender Woche/Monat/Jahr (E11) und neu geordnete Kacheln (E12, Varianten) bis 17.12. fertig sind, ist
  nicht belegt; der Testhinweis nennt „Heute“ deshalb nur allgemein.
- **CI auf dem Einmisch-Stand**: Für `rszyxa`-Kopf `3258b81f` gibt es keinen eigenen CI-Lauf (alles `[skip ci]`), nur grüne
  PR-Läufe der einzelnen Änderungen.
- **Ob der Proxy bei „TestFlight“ eine Adresse bekommt**, hängt an GitHub-Geheimnissen; ob sie gesetzt sind, habe ich nicht
  geprüft (Geheimnisse wurden bewusst nicht gesucht). Erkennbar erst im Lauf-Protokoll.
- **Ziel-Termin**: Masterplan 19.–23.12., `docs/UEBERGABE.md` (cznay1) nennt 20.12.; beides passt, ein genauer Tag ist offen.
- **Abnehmen (F10)**: Ob die im Masterplan genannte „Rechtsprüfung“ vorliegt, steht nicht im Code.
- Ob am iPhone des Inhabers noch gespeicherte Test-Schalter aus früheren Fassungen liegen, lässt sich nur am Gerät sehen.
