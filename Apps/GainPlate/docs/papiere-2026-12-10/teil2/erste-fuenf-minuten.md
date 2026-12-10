# GainPlate – „Erste fünf Minuten“ (Stand `origin/claude/gp-0343-buendel2`, 7031664dd)

Schalter: neue Oberfläche + Stufe 2 (wie TestFlight), Sollbereich an (`gp.targetRangeOn`), Vorschau Heute/Profil/Mahlzeiten Platz 1,
Aussehen „Hafer und Tanne“. Weg: neuer Nutzer, Ziel „Aufbauen“, kein Schutzfall, iPhone mit Apple Health, kürzeste Antworten.
Alle Pfade unter `Apps/GainPlate/Sources/`, Kern unter `Packages/PhotoCore/Sources/PhotoCore/`.
**GP-0340 (Eintragen-Blatt mit Foto-Hauptknopf) ist NICHT auf diesem Zweig** (nur `gp-0334-vorschau`, `gp-0341-zunehmen`, Commits 43a0671fd/1ff89712c).
Es würde nur den Weg ohne Test betreffen (Mitte → Plus-Blatt, `RootView.swift:460-465`); hier nicht gezählt.

Tipp-Regel des Kerns: Auswahl-Seiten springen nach 1 Tipp weiter (`Onboarding/OnboardingFlow.swift:128,275`), Zahl/Jahr/Info-Seiten brauchen „Weiter“ (1 Tipp, Vorgabe angenommen).

## Ablauf

| # | Bildschirm | Tipps (min.) | Gefragt / gezeigt | Datei:Zeile |
|---|---|---|---|---|
| 1 | Willkommen (`S-START`) | 1 „Neu starten“ | Zweck, Vorführung (D234), Datenschutz-Satz, Datenblatt, Sicherung einlesen | `Views/FirstStartViews.swift:26-29, 59-71, 86` |
| 2 | Vorname | 1 „Überspringen“ | „Wie dürfen wir dich nennen?“ (Tastatur geht auf) | `Views/FirstStartViews.swift:31-35`, `Views/Z2StartViews.swift:10-79` |
| 3 | Fragebogen: Begrüßung (Showcase) | 1 Weiter | **zweites Willkommen**: Beispiel-Foto + Zahl, Fußzeile Datenschutz/„kein Konto“ | `Recipe.swift:168-177`, `NewQuestionnaire.swift:196` |
| 4 | Sprache | 1 | „Sprache der App“ (nur Hinweis + Einstellungen) | `Z2StartExtras.swift:39-50` |
| 5 | Ziel | 1 | Aufbauen / Halten / Körperumbau | `NewQuestionnaire.swift:200` |
| 6 | Mut-Seite | 1 Weiter | Info ohne Antwort | `NewQuestionnaire.swift:59-66, 203` |
| 7 | Geschlecht | 1 | | `:204-211` |
| 8 | Geburtsjahr (**Altersgrenze 18**) | 1 Weiter | Rad steht schon auf „vor 25 Jahren“ → passt ohne Drehen | `:212`; Kern `OnboardingFlow.swift:208-211, 319, 329`; `Recipe.swift:52` |
| 9 | Größe | 1 Weiter | | `:213-218` |
| 10 | Gewicht | 1 Weiter | | `:219-224` |
| 11 | Zielgewicht | 1 Weiter | nur Aufbauen | `:225-231` |
| 12 | Alltag | 1 | | `:232-240` |
| 13 | Training | 1 | | `:241-249` |
| – | Tempo (3 Stufen) | – | in Stufe 2 aus (ersetzt durch #18) | `:251-260`, `Z2StartFlow.swift:67` |
| – | Herkunft, Andere Apps, Hindernisse, Wünsche | – | in Stufe 2 aus | `Z2StartTrim.swift:13-20` |
| 14 | Ernährungsform | 1 | | `NewQuestionnaire.swift:269-277` |
| 15 | **Essstörungs-Frage** | 1 | | `:288-295` |
| 16 | Apple Health | 1 „Später“ | (bei „Verbinden“: später zweite Seite + Apple-Dialog, s. unten) | `:112-122, 298` |
| – | Verbrannte Kalorien | – | aus (`addsToGoal = false`) | `Z2Activity.swift:54-69, 96-111` |
| 17 | Grundlagen (5 Wischseiten) | 1 „Überspringen“ | Energie, Eiweiß, Trend, Schätzung, Ziel | `Views/BasicsLessonsView.swift:12-47, 125-127`; `BasicsLessons.swift:22-33, 55-58` |
| 18 | Tempo-Schieber | 1 Weiter | **Tempo** (im Sollbereich), „Ziel erreicht etwa am …“, kcal | `Views/Z2StartViews.swift:87-111, 116-200`; `Z2StartFlow.swift:72-117` |
| 19 | Erinnerungen | 1 „Später“ | Beispiel-Mitteilung | `Views/Z2StartViews.swift:103-106, 248-296`; `Z2StartFlow.swift:131-138` |
| 20 | „Dein Plan wird erstellt …“ → „Dein Plan ist fertig“ | 1 „Los geht's“ | 2,4 s Ladering, dann Ziele (antippbar zum Ändern), Mikros, Fakten, Kurve; Haptik „Erfolg“ | `Views/PlanRevealView.swift:42-48, 104, 128-178, 263` |
| 21 | **Sofort** Blatt „Foto-Schätzung · Premium“ über Heute | 1 „Premium ansehen“ | Beispiel, „14 Tage gratis“, Von Hand/Strichcode/Suche | `GainPlateApp.swift:39-41` → `Views/RootView.swift:204-207, 476-479, 290-292`; `Views/PremiumViews.swift:73-116` |
| 22 | Bezahlseite (ruhig) + Apple-Kaufblatt | 2 (Test starten, Apple bestätigen) | Preis, Abbuchungstag, Kündigen | `Views/PremiumViews.swift:136-139`; Kern `Paywall/PaywallView.swift:568-596, 653-666` |
| 23 | Bezahlseite schließt sich selbst – **Premium-Blatt bleibt offen** (zeigt weiter „Premium ansehen“) | 1 „Schließen“ | keine Bestätigung „Test läuft“ | Kern `PaywallView.swift:206-207`; `Views/PremiumViews.swift:59, 83-101` (Hinweise hängen nur am Schutz, nicht am Zugang) |
| 24 | **Erstes „Heute“** (leer) | 0 | Kopf, Wochenleiste, Datumszeile; Karte „**Neu:** dein Sollbereich … jetzt“ (+„Verstanden“); evtl. „Tagesziel angepasst“; Sollbereich-Karte mit Kapsel „Noch x“ + „Sollbereich ändern“ (Platz 1); Nährwert-Karte; Knopf „Mahlzeit eintragen“; Überschrift; leere Karte mit **zweitem** Knopf „Mahlzeit eintragen“; Ideen | `Views/NewTodayView.swift:82-91, 102, 104-117, 133-139, 199-204, 224, 282-310, 316-324`; Texte `gp309.intro.*`, `gp343.sync.*` |
| 25 | Mitte (Kamera-Knopf) | 1 | jetzt mit Test → Kamera-Weg | `Views/RootView.swift:114, 460-465`; `Z2MiddleCamera.swift:19-21` |
| 26 | Foto-Kurzanleitung (3 Seiten, kein Überspringen) | 3 | Ganzer Teller, Licht, Werte anpassen | `Views/RootView.swift:488, 271-280`; `Views/NewPhotoIntroView.swift:15-17, 51-57`; `NewSurface.swift:67-69` |
| 27 | **KI-Zustimmung** (Kern) | 1 „Zustimmen“ | was gesendet wird, an wen, was bleibt | Kern `Capture/ScanFlow.swift:364-385`; `Safety/AIConsent.swift:176` |
| 28 | iOS: Kamera-Erlaubnis | 1 | | (System) |
| 29 | Kamera | 1 Auslöser | Tipp „Größenbezug“, Datenschutz-Zeile, Reihe Strichcode/Suchen/Gemerkte | Kern `ScanFlow.swift:391-411`, `CaptureView.swift:52, 571`; `Recipe.swift:103-119`; `Views/RootView.swift:367-372` |
| 30 | zurück auf Heute, Karte „wird ausgewertet“ → fertig mit Werten | 1 „Ins Tagebuch eintragen“ | Name · ca. kcal · ca. Eiweiß | `Views/RootView.swift:155-159`; Kern `ScanFlow.swift:609-610`; `Views/NewTodayView.swift:664-677, 732-745`; `Z2CardBook.swift` |
| 31 | Ergebnis-Seite öffnet, bucht selbst, Beleg „Eingetragen in …“ ~1,4 s, schließt selbst | 0 | Konfetti **nur** wenn Tagesziel erreicht | `Views/RootView.swift:84-88, 180-194`; `Views/MealResultView.swift:158-160, 1237-1284` |
| 32 | Heute mit erster Mahlzeit | 0 | Leiste „Eingetragen · Rückgängig“; Abzeichen „Erstes Foto“ | `Views/RootView.swift:116, 202`; `Achievements.swift:22`; Kern `Gamification/Gamification.swift:65-71, 114-145` |

## Summen (kürzester Weg)

| Abschnitt | Bildschirme | Tipps | Fragen (mit Antwort) |
|---|---|---|---|
| Start bis Plan (#1-20) | 21 (davon 14 Fragebogen) | 20 | 15 (Name, Sprache, Ziel, Geschlecht, Jahr, Größe, Gewicht, Zielgewicht, Alltag, Training, Ernährung, Essstörung, Health, Tempo, Erinnerungen) |
| Test starten (#21-23) | 3 (+ Apple-Blatt) | 4 | 1 (Test) |
| Erstes Foto bis gebucht (#24-32) | 8 (Anleitung als 1) | 8 | 2 (Zustimmung, Kamera-Erlaubnis) |
| **Gesamt** | **≈ 32** | **32** | **18** |

Ohne Test bleibt der Weg an #21 stehen (Foto nur mit Test/Premium: `PremiumRules.swift:114-124`, `Recipe.swift:35-37`).
Zeit: 2,4 s Plan-Laden + Auswertung; reines Tippen ≈ 2-3 Minuten.

## Mehr als nötig
- **Zwei Willkommens-Seiten** (#1 und #3), beide mit Beispiel und Datenschutz-Satz (`FirstStartViews.swift:67-71` und `Recipe.swift:171-176`).
- **Sprache** (#4): ändert nichts in der App, öffnet nur die iPhone-Einstellungen; gleiche Zeile gibt es im Profil (`Z2LanguageRow`).
- **Mut-Seite** (#6) und **Grundlagen** (#17): Info ohne Antwort.
- **Foto-Kurzanleitung** 3 Pflichtseiten (#26) direkt vor Zustimmung und Kamera (die selbst schon einen Tipp zeigt, `Recipe.swift:106`).
- **Premium-Blatt nach Teststart** (#23): bleibt offen, 2 tote Tipps (Schließen, Mitte) bis zur Kamera.
- **Heute leer**: zwei gleiche Knöpfe „Mahlzeit eintragen“ (`NewTodayView.swift:133-139` und `:202-203`) plus Mitte.

## Doppelt gefragt / doppelt gezeigt
- **Gewicht/Ziel/Tempo**: Gewicht + Zielgewicht (#10/11), Tempo als Schieber (#18), Zielwerte nochmals antippbar auf dem Plan (#20, `Z2PlanEdit`, `PlanRevealView.swift:128-134`), danach kann „Heute“ das Tagesziel samt Tempo **sofort selbst wieder verschieben** (`NewTodayView.swift:316-324`, `Z2TargetRange.swift:465-467`, Karte „Tagesziel an deinen Sollbereich angepasst“). Der Plan zeigt eine Zahl, „Heute“ einen Bereich mit „**Neu:** … jetzt“ – für Neue falsch, kostet 1 „Verstanden“.
- **Apple Health**: Seite im Fragebogen (#16); bei „Verbinden“ folgt nach den Grundlagen die zweite Health-Seite mit gleichem Titel „Apple Health verbinden?“ + Apple-Dialog + „Weiter“ (`BasicsLessonsView.swift:35-39, 176-242`).
- **Zustimmung**: nur einmal gefragt (#27) – gut. Datenschutz aber 5-mal erklärt (#1, #3, #2 Fußzeile, #27, Kamera-Zeile). Kommentar `NewQuestionnaire.swift:8` behauptet noch „Zustimmung vor dem Plan“ – veraltet.
- **Erinnerungen**: nur einmal (gleicher Schlüssel `gain.reminders.asked`, `Z2StartFlow.swift:133`, `MealResultView.swift:76, 1274`), aber vor jedem Nutzen statt nach der ersten Mahlzeit.
- **Willkommen/Beispiel**: zweimal (s. oben).

## Fehlendes „Geschafft“
- **Nach dem Plan**: Titel „Dein Plan ist fertig“ + Haptik ist da (`PlanRevealView.swift:48, 104`). Aber „Los geht's“ landet nicht auf einem ruhigen „Heute“, sondern sofort im Premium-Blatt (#21) – der erste Blick auf „Heute“ ist verdeckt.
- **Nach Teststart**: keine Bestätigung („Test läuft bis …“); Bezahlseite verschwindet still, Premium-Blatt zeigt weiter „Premium ansehen“.
- **Nach der ersten gebuchten Mahlzeit**: nur Beleg ~1,4 s, Seite schließt selbst (`MealResultView.swift:1281-1284`); Konfetti nur bei erreichtem Tagesziel (`:1268-1271`); Abzeichen „Erstes Foto“ erscheint auf `RootView` **unter** der Vollbild-Ergebnisseite und verschwindet nach 3,5 s (`Gamification.swift:142-144`) – meist nur halb sichtbar. Kein Satz „Erste Mahlzeit drin – so geht es weiter“.

## Wirksamste Kürzungen (vorbereitet, nur App-Code, Kern unverändert)
Schutz unberührt: Altersgrenze (#8), Essstörungs-Frage (#15) und KI-Zustimmung (#27) bleiben genau so.

**K1 – Nach Teststart direkt zur Kamera** (−2 Tipps, −2 Bildschirme, + „Geschafft“)
- `Views/RootView.swift:290-292`: `.sheet(item: $premiumInfo, onDismiss: …)` – im `onDismiss` `openScan()` aufrufen, wenn inzwischen `PremiumGate.hasAccess(core)` und das Blatt für `.photoEstimate` offen war.
- `Views/RootView.swift` (bei den `onChange`, ~Z. 204): `.onChange(of: core.purchases.hasAccess) { _, has in if has, premiumInfo == .photoEstimate { premiumInfo = nil } }` → Blatt zu, Kamera auf.
- Optional: in `PremiumExplainView` (`Views/PremiumViews.swift:83-101`) mit Zugang statt „Premium ansehen“ eine Zeile „Test läuft – los geht's“ (neuer Text DE+EN).
- Wirkung: #23 und #25 fallen weg (32 → 30 Tipps). Kein Kaufhinweis mehr als vorher, Schutzfall unverändert (Blatt dort ohne Kaufhinweis).

**K2 – Foto-Kurzanleitung in Stufe 2 weglassen** (−3 Tipps, −1 Bildschirm mit 3 Seiten)
- `NewSurface.swift:67-69`: `needsPhotoIntro` gibt in Stufe 2 `false` (z. B. `newSurface && !Z2MiddleCamera.isOn(defaults:) && !defaults.bool(forKey: photoIntroKey)`).
- Die Tipps stehen schon in der Kamera (`Recipe.swift:106`) und auf der Begrüßung; die Kurzanleitung bleibt über die Hilfe erreichbar.
- Wirkung: #26 fällt weg (→ 27 Tipps). Zustimmung (#27) kommt weiter vor dem ersten Senden.

**K3 – Doppeltes Willkommen und Sprache in Stufe 2 ausblenden** (−2 Tipps, −2 Bildschirme; mit Mut-Seite −3/−3)
- `NewQuestionnaire.swift:196`: `Recipe.questions[0]` in Stufe 2 mit `isVisible: { _ in !Z2Start.isOn() }` übernehmen (S-START #1 hat schon Vorführung + Datenschutz-Satz).
- `Z2StartExtras.swift:48`: Sprache in Stufe 2 aus (Zeile im Profil bleibt, D269), z. B. über `Z2StartTrim.pageIDs` (`Z2StartTrim.swift:19-20`) um `languageID` ergänzen.
- Optional `motivationID` ebenso (Info ohne Antwort).
- Tests anpassen: `Z2Gp0203StartUsersTests` (Liste `Z2StartUsers.swift:25-49`, Obergrenze bleibt), GP-0120/GP-0114-Tests, die die Seiten in Stufe 2 erwarten. Preis-Hinweis auf der letzten Seite (Kern) bleibt.
- Wirkung: → 25 (bzw. 24) Tipps.

**Ergebnis K1-K3: 32 → 24-25 Tipps, ≈ 32 → 25 Bildschirme, Schutz unverändert.**

Kleinere Nachzügler (je ≤ 1 Tipp): Karte „Neu: dein Sollbereich“ für Neue gleich als gesehen markieren (`NewTodayView.swift:285-287`, Merker `gp.rangeIntroSeen` beim Plan in Stufe 2 setzen); zweiten Knopf „Mahlzeit eintragen“ im leeren Zustand weglassen, wenn `Z2Balance.isOn()` (`NewTodayView.swift:202-203`); Erinnerungs-Seite aus dem Einstieg nehmen und die vorhandene Frage nach der ersten Mahlzeit nutzen (`Z2StartFlow.swift:135-137` → `false` in Stufe 2; dann gibt es nach dem ersten Eintrag einen echten Moment, `MealResultView.swift:1274-1276`); Abzeichen-Banner erst nach dem Schließen der Ergebnisseite zeigen.

Hinweis Schutz (nicht kürzen, nur bemerkt): Das Geburtsjahr-Rad steht vorab auf 25 Jahre, „Weiter“ passiert die Altersgrenze ohne Eingabe (Kern `OnboardingFlow.swift:319, 329`). Änderung wäre Kern-Sache.
