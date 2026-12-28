# Nachprüfung GainPlate (Kalorama) · Zweig claude/gp-0356-auswahl

## Lauf 1 · 22.12.2026 · Code 4de7fadf9 · CI 51085922813 grün (2761 Tests) · Fotos 51139710346
**Ergebnis: nicht bestanden → Lauf 2.** Zwei frische Prüfer (Funktion, Design blind). Vergleichsbilder von Cal AI lagen nicht vor (App Store von hier gesperrt).

| Note | vor dem Umbau | Lauf 1 |
|---|---|---|
| leicht/modern | 5 | 7,5 |
| menschlich statt KI | 5 | 6,5 |
| eigenständig | 4 | 6,5 |
| Klarheit | 6 | 7 |
| Handwerk | 5 | 6 |

# GainPlate (Kalorama): Nachprüfung Funktion, Lauf 1

Stand: Zweig `claude/gp-0356-auswahl`, App-Code `4de7fadf9`, CI-Lauf 51085922813, Job 157743574275.
Pfade ohne Zusatz: `Apps/GainPlate/…` in diesem Stand. Bilder: `/tmp/claude-0/s/392493304642/scratchpad/np/GainPlate-1/GainPlate-kalorama-NN-….jpg`.

**Was die Belege tragen**
- Testprotokoll: 2761 Tests, 1 übersprungen, 0 Fehler, „TEST SUCCEEDED“, richtiger Stand ausgecheckt. Das Protokoll zeigt nur die letzten 120 Zeilen; die Tests aus `Tests/Z2Gp0370KaloramaTests.swift` stehen dort **nicht namentlich**. Dass sie liefen, schließe ich aus der grünen Gesamtzahl. Welcher Test übersprungen wurde, ist nicht sichtbar.
- Alle 21 Bilder stammen aus dem Entwicklungs-Bau mit Startvorgaben. Die Fassung für TestFlight/App Store wurde nie gestartet.
- Alle Bilder sind deutsch.
- `scripts/check_strings.py`: „Übersetzungen OK“. Alle 22 neuen `gp370.*`-Texte in 8 Sprachen gelesen: vorhanden, sinngemäß richtig.

## Tabelle

| ID | Urteil | Beleg |
|---|---|---|
| P1 | teilweise | Regel getestet: `testDeliveredAppIgnoresStoredOldChoices` (gespeichertes „aus“ gilt nicht). Bezahlseite im Bild 12 Kobalt, Fragebogen nur im Quelltext (`Sources/Recipe.swift`, `accentHex`). Rest: `Resources/Assets.xcassets/AccentColor.colorset/Contents.json` ist noch das alte Orange und in `project.yml` als App-Farbe gesetzt; Rückfragen des iPhones können sie zeigen (aus dem Quelltext geschlossen, kein Bild). → P13, P19 |
| P2 | teilweise | `testBasicFoodsAreOnAndNamedInAReadableLanguage` prüft nur Schalter und Sprachwahl, keine Suche mit Treffer; kein Bild. USDA-Lauf nicht nachgesehen. |
| P3 | bestanden | `testPlannedMealBecomesAnEntryAndStaysAfterRestart` (planen, bestätigen, neu laden), Bild 02. Doppelt und Zukunft sind in `DiaryPlanning.confirm` gesperrt, gebucht wird am Plantag. Karte „Planen“ ohne Bild; „Gegessen“ hat kein „Rückgängig“, „Entfällt“ schon. |
| P4 | bestanden | Bild 08 („Weitere Auswertungen“), `testWeeklyCheckLineNeverInventsADate`. Zielseiten dahinter ohne Bild. |
| P5 | bestanden | Bilder 01, 15; `testPlateNeverOverflowsAndShowsTheRange` |
| P6 | bestanden | `testNoWatchPromiseWithoutTheWatchApp` |
| P7 | bestanden | `testNoComingSoonSentences` |
| P8 | teilweise | Bild 04 zeigt „Weitere Wege“. `testMoreWaysOpenThePhotoAndTextTab` prüft nur den Startreiter; Speisekarte, Packung und Text nach dem Tippen nicht belegt. |
| P9 | teilweise, am Gerät ungeprüft | `testWidgetSpeaksEveryLanguageAndIsCobalt`; kein Widget-Bild |
| P10 | teilweise | `testReminderHintOnlyWhenIOSBlocksThem` prüft nur die Regel; Einbau `Sources/Views/AppDataScreen.swift:368`, kein Bild des gesperrten Falls. |
| P11 | offen | Braucht den Inhaber (Abnehmen, Uhr-App, Preis). Im Code: 30,99 € im Jahr, 5,99 € im Monat, 14 Tage Test. |
| D1/D2 | bestanden | Bilder 01, 14, 15; `testPlateSegmentsAddUpToTheShownSum`, `testTappingAPieceFindsItsMeal`. Wortlaut knapp über dem Ziel → P18 |
| D3 | bestanden, KI ungeprüft | Bilder 05, 17 |
| D4 | bestanden | Bilder 04, 16; `testOftenNowPrefersWhatIsUsualAtThisTime`. Die Bilder zeigen „Zuletzt“, nicht „Oft um diese Zeit“. |
| D5 | teilweise | Bild 08: „Tage im Sollbereich (Woche) 0 von 5“ steht noch da. → P18 |
| D6 | bestanden | Bilder 10, 19 |

## Schwerpunkte

- **Orange:** in keinem Bild; Reste nur wie bei P1, dazu `.orange` als Warntext (`Sources/Views/MealGoalsView.swift:98/100`, `NewNutritionGoalsSection.swift:131`).
- **Tagesziel:** Demo stimmt (Bedarf 2.610, Bereich 2.740–3.000, 2.840 − 1.600 = 1.240). Beim Halten und Zunehmen fehlt die Untergrenze. → P16
- **Teller:** ohne Ziel zwei Zahlen statt Teller; über dem Ziel läuft er nicht über (Test); viele Mahlzeiten: höchstens 4 Bilder, kleine Stücke ohne Bild. Kein Bild über dem Ziel oder mit vielen Mahlzeiten.
- **Geplantes:** kein doppelter Eintrag, kein falscher Tag gefunden. Falscher Tag droht beim normalen Eintragen. → P12
- **Bezahlseite:** die Tagesmenge ist für die Testzeit falsch (→ P14). Übrige Punkte haben im Code einen Weg; „Rezept per Foto“ nicht einzeln verfolgt.
- **Suche/Strichcode:** gehen an Open Food Facts (Suchbegriff oder Code, Land, Sprache, App-Kennung, IP-Adresse). Die Seite nennt alles außer der Sprache. → P15
- **Essstörungs-Schutz:** Heute, Geplant und Einträge ohne Zahlen (Bild 13). „Oft um diese Zeit“ und Widget nur im Quelltext belegt.
- **Wahl des Inhabers vom 13.12.:** eingehalten (Bilder 01–09). Offen: Kalender klappt nur zum Monat auf, die Jahresansicht ist ab Werk aus (`Sources/Z2CalendarZoom.swift`, `yearOn`); im Profil steht unter „Oft gebraucht“ zusätzlich „Ziel und aktuelles Gewicht“.
- **Nicht geprüft:** Foto-KI, Kamera, Mitteilungen und Widget am Gerät, Bilder in anderen Sprachen, Leeren des Zwischenspeichers beim Löschen.

## Neue Aufgaben

IDs schließen an P11 an; der Design-Bericht wurde nicht gelesen, Nummern können sich überschneiden.

| ID | Problem | Genaue Änderung | Abnahme | Inhaber? |
|---|---|---|---|---|
| P12 | Eintrag am falschen Tag: Ist auf Heute „gestern“ gewählt, geben „Mahlzeit eintragen“ und der Knopf im leeren Zustand den Tag nicht weiter. „Oft/Zuletzt“ bucht ohne Rückfrage auf jetzt, die Suche nimmt heute. Nur das kleine Plus je Mahlzeit nimmt den Tag mit. | `Sources/Views/NewTodayView.swift:191–192, 263`: gewählten Tag an `onAdd` geben; über `RootView.swift:83, 244` an `NewEntrySheet` (`logAgain`, Z. 105), `NewSearchSheet` (alle `BookingDraft().date`), Strichcode, Foto und Text reichen. Im Blatt den Tag nennen, wenn er nicht heute ist. | Test je Weg: gestern gewählt → Eintrag gestern, heute unverändert; Bild | nein |
| P13 | Alte App-Farbe Orange bleibt hinterlegt | `Resources/Assets.xcassets/AccentColor.colorset/Contents.json`: hell 2447D6, dunkel 8AA2FF | Test liest die Farbdatei; Bild der Rückfrage „Alle Daten löschen“ | nein |
| P14 | Bezahlseite nennt „etwa 8 am Tag“ neben „14 Tage kostenlos testen“; im Test gelten 5 (`Sources/PremiumRules.swift:101–108`) | `Sources/Recipe.swift:98` und `pay5.b.estimates` in 8 Sprachen: „im Test bis 5, mit Abo bis etwa 8 am Tag“, beide Zahlen aus `PremiumGate` | Test: beide Zahlen in allen Sprachen; Bild | nein |
| P15 | Datenschutzseite unvollständig: Sprache bei der Suche; Mikrofon/Spracherkennung; Rezept-Link sowie Speisekarten-, Packungs- und Rezeptfotos an die KI; freiwillige Größenangabe des Tiefensensors; Widget-Ablage auch mit Wochenwerten, letzter Mahlzeit und Gläsern. Name und Anschrift sind Platzhalter. | `docs/gainplate/privacy.html`, deutscher und englischer Teil, neuer Stand | Abgleich jeder gesendeten Angabe mit dem Text; kein Platzhalter | **ja** (nur Name, Anschrift, E-Mail) |
| P16 | Untergrenze gilt nur bei „Abnehmen“ (`Sources/Plan.swift:204–207`). Nachgerechnet, 2.464 Fälle mit BMI 19–25: 105 beim Halten und 26 beim Zunehmen liegen unter der eigenen Untergrenze oder außerhalb des Sollbereichs. Beispiel: Mann, 150 cm, 70 Jahre, 43 kg: Ziel 1.380, Bereich ab 1.500. | Untergrenze in `GainPlan.make` und beim späteren Nachrücken (`synced`) für alle Ziele anwenden, gleiche Regel wie der Sollbereich | Rastertest: Ziel nie unter der Untergrenze und immer im Sollbereich | nein |
| P17 | Erinnerungen: Erklärsatz unten angeschnitten (Bild 11, Unterlänge von „pausierbar“); Hinweis bei gesperrten Mitteilungen nie abgebildet | Fußzeile in `Sources/Z2ReminderCards.swift:51–53` mit voller Höhe und Abstand; Startvorgabe für den gesperrten Fall | Bilder normal, große Schrift, gesperrt | nein |
| P18 | Entmutigende Zahlen: Der Teller sagt „kcal über dem Tagesziel“ ab 1 kcal darüber, obwohl der Tag noch im grünen Bereich liegt (Ziel 2.840, Bereich bis 3.000). „Alle Zahlen“ zeigt „0 von 5“. | `Sources/Z2Intake.swift:51`: bis zum Bereichsende „im Sollbereich“ (8 Sprachen). Zeile „Tage im Sollbereich“ in `Sources/Views/NewProgressView.swift` bei 0 ausblenden. | Test mit 2.841, 3.000 und 3.001 kcal; Bild ohne „0 von“ | nein |
| P19 | `Sources/TestFeatures.swift:8`: `inThisBuild = true`; Testmodus und „Archiv/Vorschau“ wären bei Apples Prüfung sichtbar. Auslieferungsfassung ungesehen. | Vor der Einreichung `false`, Einreichung sonst automatisch sperren; Bilder aus dem Auslieferungs-Bau: Fragebogen, leerer Zustand, Teller über dem Ziel, „Oft um diese Zeit“, Suche, Widget | Sperre schlägt bei `true` an; Bilder liegen vor, kein Orange | nein |

# Kalorama (GainPlate) · Design-Blindprüfung np 1 · 22.12.2026
Grundlage: 21 Bilder einzeln geöffnet (414×900), Details vergrößert und Kontraste dort gemessen (JPEG, daher Näherung). Kurznamen = `GainPlate-kalorama-<Nr>-….jpg`.
**Einschränkung:** Es lagen keine Bilder von Cal AI vor. Der Vergleich beruht nur auf allgemeinem Wissen über die App, nicht auf konkreten Bildschirmen. Der Abstand zur Note 9 ist daher eine Einschätzung.

## Noten
| Merkmal | Note | Begründung am Bild |
|---|---|---|
| Leicht/modern | **7,5** | 01 und 05 sind ruhig: kühles Grau, eine große leichte Zahl, ein Blau. 07 kippt: vier knallrote/orange Kacheln, dicke Balken, grüne Kästchen. 09 und 11 sind textlastig. |
| Menschlich statt KI | **6,5** | Echte Fotos in 05 und klare Sprache wirken menschlich. Dagegen: Funkel-Sterne als Kopfbild der Bezahlseite (12) und neben jeder kcal-Zahl (02), Standard-Symbole statt Essen (10), gleichförmige Kasten-Listen (06, 08, 09, 20). |
| Eigenständig | **6,5** | Der Mahlzeiten-Ring mit Tellerfotos (01) ist eine echte eigene Idee, lebt aber nur auf „Heute“; die Fotos darin sind ca. 26 pt groß und kaum erkennbar. Ohne Namen wären 04, 06, 09, 20 und 21 austauschbar. |
| Klarheit | **7** | 04 und 05 sind in 2 Sekunden klar. 01: die Zahl sofort, der Ring nicht (dunkles/helles Blau, grüner Bogen, drei Bedeutungen). 07: rot heißt hier „zu wenig gegessen“, muss man nachlesen. 01 hat zwei Wege zum Eintragen (Zeile und Kamera). |
| Handwerk | **6** | 07/18: der 1. Dezember fehlt im Monatsbild (Kalender 03 zeigt ihn). 11: Unterlänge des „p“ in „pausierbar“ abgeschnitten. 10/19: „Nüs-sen“ getrennt. 05/12: Text halb unter der Fußleiste. Kleine graue Texte in 10 nur ca. 3,3:1. |

**Schnitt 6,7. Schlimmster Punkt: 07-fortschritt** – der unruhigste Bildschirm, mit fehlendem Tag und Alarmrot in einer App, die beim Zunehmen helfen soll.
Gut, bitte behalten: große Zahl mit Spanne (05), Eintragen-Blatt (04), sauberer Dunkelmodus (15–19, 21), Ansicht ohne Zahlen (13), große Schrift ohne Überlappung (14).

## Aufgaben (nach Wirkung)
**GainPlate-D7 · 07-fortschritt, 18-fortschritt-dunkel · Monatsbild beruhigen und reparieren**
Stört: 1. Dezember fehlt; Rot/Orange wirkt wie Tadel; Farbskala mit acht Stufen braucht eine lange Erklärung; der Balken darüber sagt dasselbe noch einmal.
Lösung: Tag 1 anzeigen, Wochentage Mo–So (12 pt) darüber. Je Tag ein Kreis 34 pt wie in der Wochenleiste von 01: Bogen 3 pt #2449D6 = Anteil am Soll, im Sollbereich voll gefüllt, ohne Eintrag nur Linie #DADDEE. Rot, Orange, Skala und Farberklärung fallen weg. Im Balkenbild Soll als ein durchgehendes senkrechtes Band (#1F7A3D, 12 % Deckung) statt sieben Kästchen; Striche hinter den Zahlen weg.
Abnahme: 1–22 lückenlos, Di 1.12. in Spalte 2; kein Rot/Orange auf der Seite; höchstens eine Zeile Legende.

**GainPlate-D8 · 01-heute, 15-heute-dunkel, 05-ergebnis, 10-wochenplan, 12-bezahlseite · Markenzeichen „Tellerring“ durchziehen**
Stört: Die eigene Idee ist zu klein und kommt nur einmal vor; der Ring trägt drei Bedeutungen.
Lösung: Ring = Tellerrand. Je Mahlzeit ein Bogen in einer Farbe (#2449D6), 3 pt Lücke, Tellerfoto 40 pt mit 2 pt weißem Rand; auch Mahlzeiten ohne Foto bekommen einen Platzhalter. Eiweiß-Teilung im Ring entfällt (steht direkt darunter). Sollbereich als 6 pt breite Kerbe am Außenrand statt losem Bogen innen. Dasselbe Zeichen: in 05 legt sich der neue Bogen (ca. 64 pt Ring) neben die Zahl, in 10 als Tagesring über dem Plan, in 12 groß als Kopfbild.
Abnahme: Gerichte im Ring auf dem Bild erkennbar; Ring auf mindestens vier Bildschirmen gleich gezeichnet; Legende hat nur noch „Sollbereich“.

**GainPlate-D9 · 06-mahlzeiten, 10-wochenplan, 20-rezepte, 04-eintragen · Essen zeigen statt Listen**
Stört: Eine Essens-App, deren Mahlzeiten-, Plan- und Rezeptseiten kein einziges Essen zeigen; Sonne/Mond als Ersatz. 06 führt die Haferflocken doppelt; 20 hat zwei Filterreihen und bis zu vier Textzeilen je Rezept.
Lösung: Links Bild 56×56 pt, Radius 14 (eigenes Foto, bei Rezepten ein einheitlich von oben fotografierter Teller; fehlt eins: Teller-Umriss auf #E8EDFB). Rezeptzeile nur Name + „850 kcal · 5 Min.“, Rest auf die Detailseite. Eine Filterreihe + Knopf „Filter“. In 06 jede Mahlzeit einmal je Ansicht.
Abnahme: Auf 04, 06, 10, 20 hat jede Essenszeile ein Bild; keine doppelte Mahlzeit; höchstens zwei Textzeilen unter dem Bildkopf je Rezept.

**GainPlate-D10 · 12-bezahlseite, 02-heute-geplant · KI-Zeichen raus, Bezahlseite straffen**
Stört: Funkel-Sterne sind das typische KI-Zeichen; der Kopf zeigt nichts vom Nutzen; Testbedingungen stehen viermal da; der Gratis-Text ist abgeschnitten; „Günstiger pro Monat“ nennt keine Zahl.
Lösung: Sterne durch Tellerring mit echtem Foto ersetzen (ca. 140 pt). Plakette „2,58 € im Monat“. Drei Zeilen: „Heute: 0 €“, „Tag 13: Erinnerung (wenn erlaubt)“, „5. Januar: 30,99 €“. Gratis-Umfang als ein Satz oben (steht schon da), unten streichen. Rechtstext 12 pt bleibt. In 02 Sterne weg, „ca.“ vor geschätzte Zahlen.
Abnahme: kein Sternsymbol; alles ohne Rollen sichtbar, keine halbe Zeile; Preis je Monat in Zahlen lesbar.

**GainPlate-D11 · 05/17-ergebnis, 10/19-wochenplan, 11-erinnerungen · Schnitt-, Umbruch- und Kontrastfehler**
Lösung: 05/17: Foto von ca. 288 auf 220 pt Höhe, damit Zahl, Spanne und die Rückfrage ganz über dem Knopf stehen. 10: Silbentrennung im Titel aus, Tausch-Symbol ins „…“-Menü, das schafft ca. 40 pt Breite. 11: feste Höhe des Einleitungstexts lösen, Text auf einen Satz (15 pt) kürzen, einzelne Linie zwischen den Karten weg. Graue Kleintexte hell #5B6275 statt ca. #8E8E8E, mindestens 13 pt.
Abnahme: „Nüssen“ ungetrennt; „p“ in 11 vollständig; keine angeschnittene Zeile in 05; Kleintext ≥ 4,5:1.

**GainPlate-D12 · 09-profil, 08-fortschritt-unten, 01-heute · Entrümpeln**
Stört: „Ziel und Sollbereich“ und „Ziel und aktuelles Gewicht“ mit demselben Symbol sind nicht zu unterscheiden; Großbuchstaben-Etikett „OFT GEBRAUCHT“; Einheiten offen ausgeklappt; 08 stapelt acht Zahlen plus vier Unterseiten; Plus-Knöpfe mal schwarz (06), mal blau (04).
Lösung: Ein Punkt „Mein Ziel“ (Wert rechts: „74 kg“), Zeilen 52 pt in einer Karte ohne Untertext, „Einheiten“ als Zeile mit „kg, cm ›“, Überschrift „Oft gebraucht“ 15 pt normal. 08: vier wichtigste Zahlen, Rest hinter „Alle Zahlen“. 01: Zeile „Mahlzeit eintragen“ entfällt, wenn der Kamera-Knopf das Eintragen-Blatt (04) öffnet. Plus-Knöpfe überall #2449D6.
Abnahme: Profil zeigt mindestens sechs Punkte ohne Rollen; nur ein Ziel-Eintrag; „Heute eingetragen“ mit erster Mahlzeit in 01 sichtbar.

# 28.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Quelltext gelesen; Tagebuch, Ziel und Wochenplan mit dem echten Rechen-Code der App unter Linux und eigenen Zufallsfällen nachgerechnet. Kein iPhone, kein Mac.

| Stand | Commit | Beleg |
|---|---|---|
| Letzter Stand mit grünem Prüflauf | `4de7fadf9` (22.12.) | Lauf 51085922813, 2761 Tests |
| Letzter Prüflauf des Zweigs | `62e73c50e` (22.12.) | Lauf 51169839538: Übersetzungen und Vermittler grün, App-Bau abgebrochen |
| Letzter Stand mit grünen Tests laut Commit-Text | `248bd52c7` (26.12.) | „2858 Tests grün“ am Mac, kein Lauf bei GitHub |
| Heute | `24227ff51` (26.12.) | vier Commits später, alle „ungetestet“; 2864 Tests im Quelltext |

Pfade ohne Ordner liegen unter `Apps/GainPlate/Sources/` oder `Sources/Views/`.

**Urteil: noch nicht bestanden.** Kein schwerer Mangel, vier mittlere (N1 bis N4). Tagebuch, Zielrechnung und Schutz sind gut, Abnehmen ist wirklich aus, keine verlorene Funktion gefunden. Der heutige Stand ist ungetestet; ob er sich bauen lässt, ist nicht belegt.

## 1. Mängel

### N1, mittel: Ohne KI-Adresse wird eine Beispiel-Mahlzeit zum eigenen Eintrag
- **Häufigkeit:** jede Schätzung in einem Bau ohne Adresse (`Config/Base.xcconfig:4` ist leer). Mit eingetragener Adresse nie.
- **Ablauf:** Teller fotografieren. Nach 2,6 Sekunden steht auf „Heute“ eine fertige Karte mit der Beispiel-Mahlzeit und „Ins Tagebuch eintragen“, ohne jeden Hinweis. Auf der Ergebnisseite steht „Beispiel-Ergebnis“ erst weit unten (MealResultView:823). Bei der Schätzung aus Text steht gar kein Hinweis. Das Beispiel lässt sich eintragen und zählt als Schätzung (RootView:161-166, TextEntrySection:234-239).
- **Ursache:** Die App gibt das Beispiel immer mit (GainPlateApp:26-31), der Kern liefert es ohne Adresse (AnalysisClient:110-116).
- **Lösung:** Beispiel nur für Bildschirmfotos und Entwicklung mitgeben. Sonst „Auswertung ist nicht eingerichtet“ mit Suche, Strichcode und Eintrag von Hand.
- **Test:** ohne Adresse Foto und Text schätzen: Fehler, nichts gezählt, nichts eintragbar.

### N2, mittel: Später geöffnete Foto-Karte landet am falschen Tag oder bei der falschen Mahlzeit
- **Häufigkeit:** immer, wenn man das Foto macht und erst später einträgt. Dafür ist die Karte da, sie bleibt bis zu 7 Tage.
- **Ablauf, nachgerechnet:** Foto 27.12. 19:30, geöffnet 28.12. 8:00: vorgeschlagen wird „Heute, Frühstück“. Foto 12:30, geöffnet 18:45: vorgeschlagen wird Abendessen. Beide Tagessummen sind dann falsch, wenn man es nicht bemerkt.
- **Ursache:** Für Fotos von heute wird kein Tag gemerkt (RootView:172-174); der Eintrag beginnt mit der Uhrzeit des Öffnens (MealResultView:35). Der gespeicherte Aufnahme-Zeitpunkt wird dafür nicht benutzt (MealResultView:201).
- **Lösung:** Tag, Uhrzeit und Mahlzeit aus dem Aufnahme-Zeitpunkt nehmen; ist es ein früherer Tag, das sichtbar sagen.
- **Test:** beide Abläufe oben, dazu 23:55 / 0:05 Uhr.

### N3, mittel: Der Wochenplan ist bei Zielen unter etwa 2.100 kcal zu groß und sagt das Gegenteil
- **Häufigkeit:** jede Person mit kleinerem Ziel. Beispiel aus der App-Rechnung: Frau, 60 kg, 165 cm, wenig aktiv, Gewicht halten: Ziel 1.740 kcal. Bezahlte Funktion.
- **Nachgerechnet** (1.664 Pläne): Die Tage liegen im Schnitt bei etwa 2.280 kcal.

| Ziel | Plan liegt darüber |
|---|---|
| 1.700 | 34 % (einzelne Tage über 2.500 kcal) |
| 1.800 | 26 % |
| 1.900 | 20 % |
| 2.000 | 14 % |
| 2.200 | 5 % |
| ab 2.400 | passt |

- **Falsche Aussage:** „Die Portionen passen zu deinem Tagesziel“ und „Portionen etwas kleiner, damit der Tag nah an deinem Ziel … liegt“ (WeekPlanView:186-192). Dasselbe bei Rezepten mit „Passt zu mir“: Beim Ziel 1.740 sind 57 von 64 Gerichten mehr als 10 % zu groß, darunter steht „Portion für dein Ziel“.
- **Ursache:** Portionen werden nie kleiner als 0,75, gerundet 0,8 (WeekPlan:314-318, 517). Die leichten Gerichte gibt es nur beim Abnehmen (WeekPlan:242-247).
- **Lösung:** Leichte Gerichte auch bei kleinem Ziel nehmen oder „Zwischendurch“ weglassen. Bleibt mehr als 10 % Abstand, das ehrlich sagen.
- **Test:** Ziele von 1.400 bis 2.400: jeder Tag höchstens 10 % daneben, sonst anderer Text. `GainPlanTests:340` und `:1091` legen heute die falsche Grenze fest.

### N4, mittel: Hilfe bei Essstörungen nennt in vielen Ländern die falsche Nummer (Kern)
- **Häufigkeit:** selten geöffnet, aber dann wichtig.
- **Ablauf:** Österreich und Schweiz bekommen die deutschen Nummern 0221 892031 und 0800 1110111. Frankreich, Italien, Spanien, Niederlande, Polen und Portugal bekommen eine Nummer in den USA und „988“, obwohl die App diese Sprachen anbietet.
- **Ursache:** `Packages/PhotoCore/.../Safety.swift:24-52`. Bekannt als Nr. 14 in ABLAUF.md, dort bisher nur für Österreich und Schweiz.
- **Lösung:** geprüfte Nummer je Land, sonst ein internationales Verzeichnis, nie eine US-Nummer als Ersatz.
- **Test:** je Land der acht Sprachen: keine Nummer eines anderen Landes.

### Kleine Mängel

| Nr. | Ablauf und Ursache | Lösung und Test |
|---|---|---|
| K1 | `PrivacyInfo.xcprivacy` nennt die Geräte-Kennung nicht, sie geht aber mit (AnalysisClient:136). Vor dem Hochladen Pflicht | eintragen; auch im englischen Teil der Datenschutzseite nennen |
| K2 | Datenschutzseite: „Das Löschen der App entfernt sie ebenfalls“ stimmt nicht für Gratis-Zähler und Geräte-Kennung (Schlüsselbund) | einen Satz ergänzen, auch bei „Alles löschen“ |
| K3 | Schwangerschaft, Stillzeit, Diabetes mit Medikamenten werden nur beim Körperumbau gefragt. Bei Aufbauen und Halten steht nur der allgemeine Hinweis | eine Zeile auf der Plan-Seite: vorher ärztlich klären |
| K4 | Strichcode: Fehlen bei Open Food Facts Eiweiß, Kohlenhydrate oder Fett, steht „0 g“ statt „unbekannt“ (FoodDatabase, `macro`) | „keine Angabe“ zeigen. Test: Produkt ohne Eiweiß-Angabe |
| K5 | Ausschlüsse im Plan kennen kein Soja, es gibt aber Gerichte mit Tofu und Sojadrink | „Kein Soja“ ergänzen |
| K6 | Sehr kleine, ältere Personen: Untergrenze 1.500 kcal hebt Aufbauen auf +21 % statt der genannten 5 bis 15 % (Frau, 155 cm, 50 kg, 68 Jahre: Bedarf 1.306, Ziel 1.580) | Zuschlag begrenzen oder den Grund nennen |
| K7 | Eiweiß-Ziel ohne Obergrenze: 142 kg ergibt 257 g am Tag | Obergrenze oder angepasstes Gewicht |
| K8 | Quelle beim Strichcode (`np11.source.package`) nennt Open Food Facts, aber nicht die Lizenz ODbL; an anderen Stellen steht sie | ergänzen, 8 Sprachen |
| K9 | Wochen nach einer Reise: Einträge werden nach der heutigen Zeitzone sortiert. Frühstück am 20.12. in Tokio steht in Berlin am 19.12. | Kalendertag beim Eintragen mitspeichern |
| K10 | STORE.md veraltet: „Abnehmen ist wählbar“, Preise 30,99/5,99 € (App: 29,99/8,99 €), Platzhalter {APPNAME} | angleichen |
| K11 | Fußtext der Pause sagt „sobald du die App öffnest“, sie endet aber von selbst | Text kürzen |

## 2. Schwerpunkte im Einzelnen

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Eintragen, Menge ändern, Löschen, Tagessumme, Spanne, Tageswechsel | bestanden, außer N2 | 4.000 Zufallstagebücher, 26.366 Einträge, 7 Zeitzonen mit Zeitumstellung: 0 Abweichungen |
| Für einen anderen Tag eintragen, wiederholen, Doppeltipp | bestanden (Quelltext) | Z2EntryDay, BookingGuard; `testNoEntryWayIgnoresTheChosenDay` |
| Ziel und Bedarf (Mifflin-St Jeor mal Aktivität) | bestanden, Rest K6, K7 | 100.000 Zufallsfälle; nie unter der Untergrenze, Nährstoffe ergeben die Kalorien |
| Essstörung, Untergewicht, unter 18 | bestanden, außer N4 | Schutz in allen Zufallsfällen aktiv; Alter ab 18, gefragt wird nur das Geburtsjahr |
| Abnehmen aus | bestanden | `LoseRules.released = false` (GoalModes:111); in keinem Zufallsfall aktiv, Hilfe-Artikel dazu ausgeblendet (HelpArticlesP8:24-31) |
| Eingetippter Text erreicht die KI | bestanden | Beschreibung steht im Auftrag des Vermittlers |
| Wochenplan: Ausschlüsse, Einkaufsliste | bestanden, außer N3, K5 | alle 64 Kombinationen: kein ausgeschlossenes Gericht, Liste = Summe |
| Apple Health | bestanden (Quelltext) | nur nach Einschalten; eigene Werte werden nicht zurückgelesen, keine Doppelten |
| Widget, Erinnerungen | bestanden (Quelltext) | neuer Tag beginnt bei 0; Erinnerung an Testende am 12. von 14 Tagen |
| Alle Daten löschen | bestanden (Quelltext) | AppDataScreen:175-205: Einträge, Fotos, Karten, Widget, Mitteilungen; gemerkte KI-Antworten über `resetOnboarding`. Absturz-Korrektur `cf6198ec6` ungetestet |
| Leere Versprechen in App, Bezahlseite, Store-Text | bestanden, außer N3 | kein „bald“; Uhr-App und Abnehmen werden nicht versprochen |
| Sprachen | bestanden | `check_strings.py` in Ordnung, alle acht vorhanden |
| `PrivacyInfo.xcprivacy` | teilweise | C617.1 vorhanden, Geräte-Kennung fehlt (K1) |
| Name | bestanden | überall sichtbar Kalorama; GainPlate nur in Dateiendung und technischer Kennung |
| Tests abgeschwächt? | nein, soweit gelesen | 111 neu, 7 entfernt oder umbenannt wegen neuer Gestaltung. Mit `testGroupHeaderSpokenTexts` fiel die Prüfung weg, dass die vorgelesene Überschrift im Schutzfall keine Kalorien nennt: wieder aufnehmen |

**Was der Nutzer sieht und nicht geht:** Abnehmen (wird ehrlich gesagt); Schätzung ohne KI-Adresse (N1). Abgeschaltet und nicht sichtbar: Uhr-App, Serien, Bewegung aufs Tagesziel, Prozent-Anzeige der Auswertung, Tiefensensor ab Werk.

## 3. Offene Aufgaben P1 bis P19

| Aufgabe | Stand |
|---|---|
| P1 bis P7, P12 bis P14, P16, P18, D5 | erledigt (Quelltext, Tests, eigene Rechnung) |
| P8 „Weitere Wege“, P10 Hinweis bei gesperrten Mitteilungen | im Quelltext da, wartet auf Fotos |
| P9 Widget, P17 | wartet auf Fotos |
| P11 | Inhaber: Abnehmen, Uhr-App, Preis |
| P15 | Inhaber: Name, Anschrift, E-Mail auf der Datenschutzseite; Rest K1, K2 |
| P19 | halb: Testmodus ist noch an (`TestFeatures.inThisBuild`), die Sperre vor dem Einreichen greift |

**Nicht prüfbar:** Bau des heutigen Stands, KI-Antworten, Kamera, Widget, Mitteilungen, Apple Health und Kauf am Gerät. Nur teilweise gelesen: Fortschritt nach dem letzten Commit, Formular für eigene Gerichte, Rezeptseite.

# 28.12., Funktion nach Lauf 3

Geprüft: `890fcb84ab2989e508443d3114a3db315292db3a` gegen `24227ff5141266c2c4cba55d240de62382510f2c`, alle Änderungen gelesen. Wochenplan, Foto-Zeitpunkt und Wochen-Abgleich mit dem echten Rechen-Code unter Linux nachgerechnet. Prüflauf 52216920228: Übersetzungen und Vermittler grün, **App-Bau offen** (wartet in der Schlange). Fotolauf nicht angesehen. Kein iPhone, kein Mac.

**Urteil: nicht bestanden.** Eine Zeile lässt sich nicht übersetzen (B1, schwer), also entsteht keine App. Dazu ein mittlerer Mangel (N5). N1 bis N3 und K1 bis K11 sind im Quelltext gelöst, mit den Resten unten. Keine verlorene Funktion, kein Test abgeschwächt.

## 1. Neue Mängel

### B1, schwer: Der Stand lässt sich nicht bauen
- **Ort:** `Sources/Plan.swift:148`: `guard need > 0, need < lowest, kcalTarget > (need * usual)…`
- **Ursache:** Der Übersetzer liest `need < lowest, kcalTarget > (` als Typ-Klammern. Meldung: „cannot specialize a non-generic definition“. Mit Swift 6.0.3 unter Linux nachgestellt, auch mit dieser Zeile allein. Der Übersetzer des Prüflaufs ist neuer; dort steht das Ergebnis noch aus, ich erwarte denselben Fehler. Die Prüfung des Bauers auf Schreibfehler hat das nicht gezeigt.
- **Lösung:** `(need < lowest)` in Klammern oder zwei getrennte `guard`. Mit der Klammer übersetzt die Datei; so wurde hier weitergerechnet. Dasselbe Muster gibt es sonst nirgends in App, Tests und Kern.
- **Test:** der Bau selbst. Der wartende Prüflauf ist mit diesem Stand voraussichtlich vergeblich.

### N5, mittel: Trotz „trifft zu“ schlägt die App Schwangeren später weniger Essen vor
- **Häufigkeit:** selten, aber mit möglichem Schaden: Ziel Halten, Körperumbau oder Aufbauen, „trifft zu“ angegeben, Gewicht regelmäßig eingetragen.
- **Nachgerechnet:** Frau, 65 kg, 168 cm, nimmt 0,3 kg je Woche zu, wie in einer Schwangerschaft üblich. Halten und Körperumbau: Vorschlag 1.860 → 1.680 kcal. Aufbauen bei 0,5 kg je Woche: 2.050 → 1.890 kcal.
- **Ursache:** Der Wochen-Abgleich fragt die Antwort nicht ab (`WeeklyCheck.swift`, `evaluate`). Der neue Hinweis steht nur einmal auf der Plan-Seite nach dem Fragebogen (PlanRevealView:183).
- **Lösung:** Bei „trifft zu“ nie eine Senkung vorschlagen, wie schon bei Essstörung. Hinweis dauerhaft bei „Ziel“ zeigen.
- **Test:** beide Fälle oben: kein Vorschlag nach unten.

### Kleine Mängel

| Nr. | Ablauf und Ursache | Lösung und Test |
|---|---|---|
| K12 | Tagessumme zählt fehlendes Eiweiß als 0, ohne es zu sagen | siehe K4 unten |
| K13 | Foto aus der Mediathek gilt als „jetzt“ aufgenommen. Ein Bild von gestern steht unter heute, ohne Rückfrage. War schon vorher so; das vorbereitete Angebot `offeredDay` wird nirgends gesetzt | Aufnahmedatum lesen und den Tag anbieten |
| K14 | Kleine Portionen, feste Wassermenge: „700 ml Wasser“ beim Linseneintopf steht auch bei halber Portion da. Betrifft vier Gerichte im Plan (Linseneintopf, Kartoffelsuppe, Linsencurry, Kokos-Milchreis), dazu 10 g Öl in einem fünften | Menge mitrechnen oder „mit Wasser bedecken“ |
| K15 | Der Plan trifft jetzt die Kalorien, liefert bei kleinem Ziel aber wenig Eiweiß: 82 g bei 1.740 kcal, 71 g ohne Fleisch und Fisch. Bei 60 kg sind 1,8 g je kg 108 g | leichte, eiweißreiche Gerichte zulassen oder den Abstand nennen |
| K16 | Gesundheitsangaben in STORE.md falsch, siehe Abschnitt 3 | angleichen |

## 2. Gemeldete Punkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N1 ohne KI-Adresse | bestanden (Quelltext) | Beispiel nur bei Bildschirmfotos (GainPlateApp:27); eine Sperre vor allen Schätzwegen (PremiumRules:168); nichts gezählt, nichts eintragbar |
| N2 Foto-Zeitpunkt | bestanden, Rest K13 | 50.000 Zufallskarten, 7 Zeitzonen, bis 7 Tage alt: 0-mal falscher Tag, falsche Mahlzeit oder Zukunft. 23:55 geöffnet 0:05 bleibt am alten Tag |
| N2 mehrere offene Karten | bestanden (Quelltext) | Zeitpunkt, Zone und Ziel liegen je Karte (PendingMeals); vor jedem Öffnen neu gesetzt, danach gelöscht |
| N3 Wochenplan | bestanden, Reste K14, K15 | 7.168 Zufallstage, 1.300 bis 4.500 kcal, alle 128 Ausschluss-Kombinationen: größte Abweichung 5,9 %, nichts Ausgeschlossenes, kein leerer Platz |
| N3 Abwechslung | bestanden | 28 verschiedene Gerichte je Woche; ohne Fleisch, Fisch, Milch und Ei 22; mit allen sieben Ausschlüssen nur 8 |
| N3 unsinnige Portionen | bestanden | kleinster Faktor 0,4; Eier erscheinen immer als ganze Stück, mindestens eins |
| N3 „Passt zu mir“ | bestanden | nur Beerenquark ab 3.300 kcal verfehlt den Anteil, und das steht da |
| N4 Hilfe-Nummern | passt zur App | alle acht Sprachen vorhanden, Aufruf unverändert; Nummern selbst prüft Ketoblick |
| K1 Geräte-Kennung, K2 Löschen | bestanden | Datei, Seite in Deutsch und Englisch, Rückfrage in acht Sprachen. Die Rückfrage nennt die Kennung nicht, die Seite schon |
| K3 Gesundheitsfrage | teilweise | Frage bei jedem Ziel; Rest N5 |
| K4 fehlender Nährwert | teilweise | Suche, Strichcode, Etikett und Eintrag sagen „keine Angabe“; Rest K12 |
| K5 Soja | bestanden | auch als Filter und Kennzeichen; neues Gericht passt zu den Nährwerten |
| K6 Untergrenze | gelöst, sobald B1 behoben ist | Rechnung und Text richtig |
| K7 Eiweiß, K8 Lizenz, K10 STORE.md, K11 Pause | bestanden | Quelltext und Texte |
| K9 Reise | bestanden für Mahlzeiten | Zone am Eintrag und in der Sicherung; alte Einträge werden nur gestempelt. Wiegungen, Maße, Wasser offen: klein |
| Schutz-Prüfung | bestanden | `testGroupHeaderSpokenTexts` in acht Sprachen und über dieselbe Regel wie die Ansicht; strenger als früher |

**Geänderte Tests:** nicht abgeschwächt. `GainPlanTests` und `RecompGoalTests` folgen der neuen Regel, `Z2ErrorStatesTests` verlangt jetzt einen eigenen Fall statt „noch einmal“, `Z2Gp0355bDishValuesTests` zählt 109 statt 108 Gerichte.

## 3. Einstufungen

- **K4, Tagessumme: klein (K12).** Der Satz „Das zählt nicht mit“ steht beim Produkt und beim Eintrag. In der Tagessumme sieht man nicht, dass etwas fehlt; das Eiweiß wirkt dort zu niedrig. Die Kalorien stimmen. Lösung: ein Satz an der Summe, zum Beispiel „1 Eintrag ohne Eiweiß-Angabe“.
- **K3, Schwangerschaft und Diabetes: Der Hinweis allein reicht nicht (N5, mittel).** Eine Sperre ist nicht nötig, weil Abnehmen aus ist und das Startziel nicht unter dem gerechneten Bedarf liegt. Der spätere Vorschlag, weniger zu essen, muss aber weg. Für Diabetes fehlt ein Satz, dass geschätzte Kohlenhydrate nicht zum Berechnen von Insulin taugen.
- **Gesundheitsangaben: `store-vorbereitung-block-2.md` hat recht, STORE.md nicht.** Bei jeder Teller- und Text-Schätzung gehen die heute noch offenen Kalorien und das offene Eiweiß mit (Recipe:187-191, `proxy/src/recipes/gainplate.ts:142`). STORE.md sagt „nein“ und nennt nur Apple Health; das stimmt nur für Gewicht, Maße und Health-Werte. Auch `PrivacyInfo.xcprivacy` nennt es nicht. Entweder an allen drei Stellen angeben oder die zwei Werte nicht mehr senden; sie dienen nur dem Tipp. Dasselbe gilt für den Suchverlauf: Block 2 will ihn angeben, die Datei nennt ihn nicht. Vor dem Hochladen klären.

**Nicht prüfbar:** Bau und Tests (Lauf offen), Fotos, Kamera, Reise am echten iPhone, Übersetzungen durch Muttersprachler, ob die Hilfe-Nummern stimmen.

# 28.12., Funktion nach Runde 4

Geprüft: `715d252bc1b78edee18fdd39e3e8811f05462bef` gegen `890fcb84ab2989e508443d3114a3db315292db3a`. Alle Änderungen an Quelltext und Tests gelesen, Texte in acht Sprachen angesehen, Rechenteile mit dem echten Code unter Linux übersetzt und nachgerechnet. Prüflauf 52220498061 ist inzwischen fertig: **App gebaut, 2.911 Tests, 4 davon rot** (siehe T1 und T2).

**Urteil: nicht bestanden, aber nah dran.** B1 ist behoben, N5 und K12 bis K16 sind gelöst. Offen sind eine mittlere Lücke (N6) und ein vergessener Test (T1). Beides ist klein in der Arbeit.

## 1. Mängel

### N6, mittel: Wer später schwanger wird oder erkrankt, kann es nirgends angeben
- **Häufigkeit:** selten, aber mit demselben möglichen Schaden wie N5.
- **Ablauf:** Im Fragebogen „Nichts davon“ gewählt, Monate später schwanger. Der Hinweis samt „Angabe ändern“ erscheint nur, solange „trifft zu“ gilt (`HealthNote.swift:13`). Sonst fragt nur die Karte Körperumbau, und nur wenn noch nie geantwortet wurde (`GoalModeViews.swift:258`). Wer sich bei „Angabe ändern“ vertippt, kommt ebenfalls nicht zurück. Dasselbe gilt für ältere Nutzer ohne Antwort.
- **Folge, nachgerechnet:** Halten, 65 kg, +0,5 kg je Woche, „Nichts davon“ oder keine Antwort: Vorschlag 1.830 → 1.660 kcal. Mit „trifft zu“ bleibt es bei 1.830.
- **Lösung:** Auf der Ziel-Seite immer eine Zeile zur Gesundheitsangabe zeigen, mit derselben Frage; der lange Hinweis weiter nur bei „trifft zu“.
- **Test:** Bei keiner Antwort, „Nichts davon“ und „trifft zu“ ist die Frage auf der Ziel-Seite erreichbar.

### Kleine Mängel

| Nr. | Befund | Lösung |
|---|---|---|
| T1 | `Z2CoverageProfileRowsTests.swift:179` ist rot: verlangt in der Datenkarte noch „Tageswerte“ / „day values“. Der App-Text ist richtig, der Test wurde bei K16 vergessen | Test umdrehen: Die Wörter dürfen nicht mehr vorkommen |
| T2 | Drei Zeitmessungen rot (`Z2Gp0071PerformanceTests`: 104, 63 und 294 ms). Sehr wahrscheinlich ein langsamer Rechner: Auch unveränderter Code brauchte das 4- bis 5-Fache des grünen Laufs vom 22.12. (Gewichtskurve 603 → 3.146 ms), alle Tests zusammen 98 → 691 s | Lauf wiederholen, Grenze nicht anheben. Bleibt es dabei rot, die neue Zeile `missingNote` messen |
| K17 | „Zur Schätzung geht **nur** dein Text hinaus“ (`text.footer`, acht Sprachen) stimmt nicht ganz: Sprache, Region und Geräte-Kennung gehen mit, wie Hilfe und Datenschutzseite sagen | „nur“ streichen: „geht dein Text hinaus, kein Foto“ |
| K18 | Die Frage nach der Essenszeit ist in Bedien-Tests aus. Geprüft sind Erkennung und Entwurf, aber kein Tipp durch Frage, Zeitwahl und Eintragen; zwei Tests suchen nur Wörter im Quelltext | Debug-Schalter, der die Frage im Bedien-Test einschaltet; Weg „Andere Zeit“ bis zum Eintrag am Vortag |

## 2. Gemeldete Punkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| B1 Bau | bestanden | `Plan.swift:148-149` unverändert unter Linux übersetzt; App und Tests im Prüflauf gebaut. Das Muster kommt in App, Tests und Kern nicht mehr vor |
| N5 Abgleich senkt nie | bestanden, solange „trifft zu“ gilt | 241.920 eigene Abgleiche: fünf Ziele, sechs Personen, Ziel von Hand höher und tiefer, vier Wochen in Folge, alle Schalter. 0 Senkungen; ohne Angabe 11.108 |
| N5 Angabe spät, zurückgenommen | bestanden | Wirkt sofort in beide Richtungen; der Weg zur späten Angabe fehlt (N6) |
| N5 Sicherung, Neustart | bestanden (Quelltext) | Schlüssel `gain.lose.health` ist dauerhaft gespeichert und in der Sicherung (`BackupSettings.includes`) |
| N5 Zielwechsel, neu berechnen, von Hand | kein Mangel | Das Ziel kann sinken, aber nur, wenn die Person es selbst ändert. Die einmalige Angleichung an den Sollbereich fragt die Angabe nicht ab: 3.510 → 2.810 kcal, nur bei Aufbauen und altem, zu hohem Ziel. Sehr selten |
| K12 Tagessumme | bestanden | Hinweis auf „Heute“, im Tagesstreifen und in der Tagesgruppe, wird auf „Heute“ auch vorgelesen; Einzahl und Mehrzahl in acht Sprachen |
| K13 Mediathek-Foto | bestanden | siehe Abschnitt 3 |
| K14 Wassermengen | bestanden | Kein Schritt eines Plan-Gerichts nennt in acht Sprachen noch g, ml oder l. Vier leichte Gerichte schon, sie werden nie verkleinert |
| K15 Eiweiß | bestanden | 1.740 kcal, Ziel 108 g: 63 bis 96 g je Tag, der Abstand steht an allen sieben Tagen. Die App gleicht ihn nicht aus |
| K16 Datenschutz | bestanden, Rest K17 | PrivacyInfo, STORE.md, Block 2 und Datenschutzseite passen zusammen: Fotos, andere Nutzerinhalte, Suchverlauf, Geräte-ID. C617.1 unverändert |
| K16 Nutzen (ABLAUF Nr. 27) | bestanden, kleiner Verlust | Der Tipp zum Auffüllen kommt weiter, kennt aber den Rest des Tages nicht mehr. Rest und passende Ideen rechnet das iPhone auf „Heute“ |
| Abnehmen aus | bestanden | `LoseRules.released = false` (`GoalModes.swift`), keine Änderung daran; nur ein Debug-Schalter für Bildschirmfotos |
| Kern: Notrufnummer nach Region | passt zur App | gebaut, Texte in acht Sprachen vorhanden; die Nummern selbst wurden hier nicht nachgeprüft |

**Geänderte Tests:** nicht abgeschwächt. Sie verlangen jetzt, dass keine Tageswerte hinausgehen, und sind damit strenger. Alle neuen Tests der Runde sind im Prüflauf grün.

## 3. K13: Wie oft liegt die Bildgröße falsch?

- **Mediathek:** Der Kern verkleinert jedes gewählte Bild auf höchstens 2.048 Pixel, auch Bildschirmfotos. Die Frage kommt also immer, wenn alle Bilder aus der Mediathek sind.
- **Kamera:** Die App nimmt in voller Fotogröße auf und schneidet nichts ab. iPhones mit iOS 17 liefern rund 3.000 (vorne) oder 4.000 Pixel (hinten). Eine falsche Frage ist dort nicht zu erwarten; am Gerät nicht geprüft.
- **Fehlende Frage:** nur bei einem Mediathek-Foto zusammen mit einem frischen Kamerafoto. Selten, kein Schaden.
- **Lästig:** Wer das Foto eben erst mit der Kamera-App gemacht hat, tippt einmal mehr. Vertretbar.
- **Zerbrechlich:** Ändert der Kern die Größe, fällt die Erkennung aus. Ein Test wacht darüber. Besser wäre, der Kern gibt Herkunft und Aufnahmezeit mit.

**Nicht prüfbar:** Bedienung der neuen Frage und Kamera am echten iPhone, Aussehen (wartet auf Fotos, Lauf 52220496639 offen), Übersetzungen durch Muttersprachler.

# 28.12., Funktion nach Runde 5

Geprüft: `246ff658ec916685492eefdf0c5429091b54aeff` gegen `715d252bc1b78edee18fdd39e3e8811f05462bef`. Alle Änderungen an Quelltext, Tests und Texten gelesen; Wochen-Abgleich, „Angaben ändern“ und „Neu berechnen“ mit dem echten Rechen-Code unter Linux nachgerechnet. Prüflauf 52261071285 (Prüfzweig `6d2473b75`) wartet noch auf einen Rechner, Fotolauf 52260941011 ebenso.

**Urteil: am Quelltext nicht bestanden.** N6 ist für den Wochen-Abgleich behoben, K17, K18 und T1 sind gelöst, T2 ist vertretbar. Ein mittlerer Mangel bleibt (N7): Die geänderte Gesundheits-Angabe gilt nicht überall. Dazu gehört auch die Eiweiß-Änderung, die beim Bauer noch läuft.

## 1. Mängel

### N7, mittel: Die neue Angabe wird an einer zweiten Stelle nicht mitgeändert
- **Ursache:** Die Angabe liegt doppelt: unter `gain.lose.health` und in den Fragebogen-Antworten (`loseHealth`). `HealthNote.swift` ändert nur die erste. Rechnungen aus den Antworten nehmen weiter die alte.
- **Fall 1, Eiweiß:** Körperumbau, 65 kg, mit „Nichts davon“ gestartet: 130 g Eiweiß. Später „trifft zu“: Es bleibt bei 130 g. Auch nach „Angaben ändern“ (`PersonalDataUpdate.swift:101`) und „Neu berechnen“ (`Z2Recalculate.swift:113`) sind es wieder 130 g. Richtig wären 117 g, wie bei „trifft zu“ im Fragebogen.
- **Fall 2, Angabe geht verloren:** „Begrüßung noch einmal“ im Profil öffnet den Fragebogen mit den alten Antworten. „Nichts davon“ ist vorgewählt. Wer weitertippt, überschreibt „trifft zu“ (`GainPlateApp.swift:51`). Danach senkt der Abgleich wieder.
- **Fall 3, falscher Satz:** Auf dem Plan steht nach dem Wechsel „Eiweiß bleibt wie beim Halten“, die Zahl darüber ist aber die erhöhte (`PlanRevealView.swift:93`).
- **Häufigkeit:** selten (Körperumbau oder erneute Begrüßung, und Angabe geändert). Bei Nierenerkrankung ist ein Schaden möglich.
- **Stand:** Dass das Eiweiß beim Wechsel sinken soll, ist bekannt und beim Bauer. Ein Commit dazu lag bei Prüfende nicht auf dem App-Zweig, er ist also **ungeprüft und offen**. Die Absenkung allein reicht nicht, weil „Neu berechnen“ sie rückgängig macht.
- **Lösung:** Beim Ändern beide Stellen schreiben, am besten über eine gemeinsame Funktion. Dazu das automatisch erhöhte Eiweiß zurücknehmen, ein selbst gewähltes aber lassen und den Grund nennen.
- **Test:** „Nichts davon“ → „trifft zu“, danach „Angaben ändern“, „Neu berechnen“ und Fragebogen erneut: überall 117 g und „trifft zu“. Den Rückweg ebenso.

### Kleine Mängel

| Nr. | Befund | Lösung |
|---|---|---|
| T3 | Die neue Gegenprobe `testRealSlowdownExceedsTheLimit` wird auf einem schnelleren Rechner grundlos rot. Die Wochenleiste brauchte im schnellsten gemessenen Lauf laut Test 7,6 ms, mal 9 sind 68 ms. Ist ein Mac um gut ein Viertel schneller, liegt sie unter 50 ms. Der Rechnerfaktor geht nie unter 1 | In der Gegenprobe den Faktor auch unter 1 zulassen |
| T4 | Der Übernahme-Test für alte Berichtigungen öffnet den Speicher nur einmal | Nach der Übernahme zweimal neu öffnen: ein Eintrag, gleiche Werte, gleiches Datum |

## 2. Gemeldete Punkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N6 Ort | bestanden | Zeile oder Hinweis auf dem Plan und allen drei Ziel-Seiten, ohne Bedingung (PlanRevealView:184, Z2GoalRangeView:61, GoalViews:122, GoalFineTuneView:230). Die Frage hängt jetzt am festen Rahmen und geht beim Wechsel nicht verloren |
| N6 Wechsel, Abgleich | bestanden | 4.050 eigene Fälle: nie beantwortet, „Nichts davon“, „trifft zu“, je drei Antworten nacheinander, fünf Ziele, fünf Verläufe. Bei „trifft zu“ 0 Senkungen, sonst 1.512 |
| N6 sofort wirksam | bestanden (Quelltext) | Heute, Fortschritt, Abgleich-Karte und Grundlage beobachten die Angabe. Die zwei Schutz-Ansichten ohne Beobachtung heben nur an |
| N6 Eiweiß und Fragebogen | **nicht bestanden** | N7 |
| K17 Text | bestanden | „nur“ ist weg; Sprache, Region und Geräte-Kennung stehen da, acht Sprachen, auch beim Link |
| K18 Bedien-Test | bestanden am Quelltext, Lauf offen | Echter Weg bis zum Eintrag am Vortag, prüft auch, dass Heute gleich bleibt. Schalter nur in Debug. Läuft nur auf dem Prüfzweig |
| T1 Datenkarte | bestanden, strenger | verlangt vier echte Datenflüsse und verbietet „Tageswerte“ |
| T2 Zeitmessung | vertretbar | siehe Abschnitt 3 |
| `changedAt`, alte Daten | bestanden am Quelltext, Lauf offen | `originalName: "updated"` ist der vorgesehene Weg für eine Umbenennung. Die Übernahme geschieht einmal; danach passt der Speicher, weitere Starts ändern nichts. Je Code gibt es nur eine Berichtigung, ein falsches altes Datum hätte also keine Folge |
| `changedAt`, alte Sicherung | bestanden | In der Datei heißt das Feld weiter `updated`, alte und neue Sicherungen sind in beide Richtungen lesbar; fehlt es, gilt jetzt |
| Notruf Norwegen | passt zur App | 113 und 112, Test angepasst; Nummer hier nicht nachgeprüft |
| Übersetzbarkeit | nichts gefunden | Das Muster `a < b, c > (…)` kommt nicht vor, Reihenfolge der neuen Angaben stimmt an allen Aufrufen, geprüfte Rechen-Dateien übersetzen unter Linux. Ansichten nur gelesen |
| Nutzen (Nr. 27) | bestanden | nichts weggefallen, die Angabe ist jetzt für alle erreichbar. Der Hinweis auf fehlende Werte bleibt; nur die Wochenleiste, die ihn nie zeigte, überspringt das Zählen |

**Geänderte Tests:** nicht abgeschwächt. Der alte K3-Test verlangte die Bedingung, die N6 abschafft; die neue Erwartung ist richtig.

## 3. T2: Ist der Test ehrlich strenger?

- **Auf dem üblichen Mac gleich streng:** Die Grenzen bleiben bei 50 und 100 ms. Neu und gut ist die Gegenprobe mit Bremse.
- **Auf langsamen Rechnern lockerer als vorher:** Die Grenze wächst mit. Das ist gewollt, denn sonst misst der Test den Rechner statt der App.
- **Nicht strenger:** Bei der Tagessumme fällt weiter erst das 3- bis 4-Fache auf. Der Bericht sagt das offen.
- **Lücke `Meal.date`:** Würde nur das Lesen des Datums langsamer, wüchse die Grenze mit und der Test bliebe grün. Das ist ein einfaches gespeichertes Feld, also unwahrscheinlich. Klein, kein Mangel. Wer sie schließen will, misst die Vergleichsarbeit an einer Liste reiner Datumswerte.

**Offen:** Eiweiß-Änderung des Bauers, Prüflauf mit Bedien-Test, Übernahme alter Daten auf iOS, Aussehen (wartet auf Fotos).
**Nicht prüfbar:** Bau und Tests auf iOS, Verhalten am echten iPhone, Übersetzungen durch Muttersprachler.

# 28.12., Nachtrag zu Runde 5 (N7, T3, T4, Widget)

Geprüft: `ac7c68f8e9fa4b0b25451eb01df4daafa34b93e0` gegen `246ff658ec916685492eefdf0c5429091b54aeff`. Änderungen an Quelltext und Tests gelesen; Angabe, Eiweiß, „Angaben ändern“ und „Neu berechnen“ mit dem echten Rechen-Code unter Linux nachgerechnet.

**Urteil: am Quelltext nicht bestanden, nur wegen N8.** N7, T3, T4 und der Widget-Fund sind behoben. N8 ist kein Rückschritt, das Verhalten gab es schon vorher; es wurde erst durch die Frage nach dem eigenen Ziel sichtbar.

## 1. Mängel

### N8, mittel: Das eigene Eiweißziel wird ohne Ansage ersetzt
- **Ablauf 1:** Körperumbau, 65 kg, „trifft zu“, eigenes Ziel 60 g (zum Beispiel aus der Arztpraxis). Unter „Angaben“ auf „Speichern“ tippen, ohne etwas zu ändern: 117 g. Bei „Nichts davon“ werden es 130 g. „Neu berechnen“ macht dasselbe (`PersonalDataUpdate.swift:155`, `Z2Recalculate.swift:152`).
- **Weiß der Nutzer das vorher? Nein.** Unter „Neu berechnen“ steht sogar „deine eigenen Einstellungen bleiben“ (`gp302.footer`). Das Ergebnis zeigt nur Kalorien, kein Eiweiß. Unter „Angaben“ steht nur, dass Ziel, Tempo und Zielgewicht bleiben; danach heißt es „neu gerechnet“.
- **Leicht auszulösen:** Der Knopf „Speichern“ steht direkt unter der Ernährungsform. Wer nur diese ändert, tippt ihn wahrscheinlich an (`NewPersonalDataView.swift:51`).
- **Auch betroffen:** „Mein Ziel behalten“ und „Nein, so lassen“ gelten danach nicht mehr.
- **Häufigkeit:** selten (eigenes Ziel und neu gerechnet). Bei Nierenerkrankung ist ein Schaden möglich, weil der Wert still steigt.
- **Lösung:** Ein eigenes Ziel behalten oder vor dem Speichern fragen („Dein Eiweißziel 60 g behalten oder 117 g übernehmen?“). Ohne geänderte Angaben gar nicht neu rechnen. Den Satz in `gp302.footer` in acht Sprachen richtigstellen.
- **Test:** eigenes Ziel 60, 100 und 160 g, beide Angaben, beide Wege: Wert bleibt oder es wird gefragt.

### N9, klein: Alter Plan mit „eher mehr Eiweiß“ wird zu tief gesetzt
- **Ablauf:** Plan aus einer früheren Fassung, Körperumbau, „trifft zu“, „eher mehr“. Beim ersten Start sinkt das Ziel, bei 78 kg von 156 auf 140 g. Die direkte Angabe ergibt 156 g.
- **Ursache:** Der gewünschte Zuschlag ergibt genau den Wert der höheren Stufe (`HealthProtein.swift`, `valueBeforeAutomaticRaise`). Die App hält ihn für ihre eigene Erhöhung. Bei anderen alten Plänen mit Vorliebe kann aus demselben Grund auch das Angebot nach „Nichts davon“ um eine Stufe abweichen.
- **Folge:** einmalig, zur vorsichtigen Seite, mit Meldung. „Neu berechnen“ stellt den Wert richtig.
- **Lösung:** bei Plänen ohne Merker die gespeicherte Vorliebe mitlesen. Test: alter Plan, „trifft zu“, „eher mehr“ bleibt gleich.

## 2. Geprüfte Punkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N7 Angabe bleibt | bestanden | 8.000 zufällige Abläufe, 44.078 Schritte: ändern, Angaben ändern, neu berechnen, Begrüßung, alte und neue Sicherung, Neustart. „Trifft zu“ ging nie verloren, beide Orte immer gleich |
| N7 Eiweiß wie direkte Angabe | bestanden | Pläne dieser Fassung ohne eigenes Ziel: 0 Abweichungen. Alte Pläne: 159 Schritte weichen ab (N9). Nie still höher durch Angabe oder Neustart |
| Zweites Gerät, iCloud | entfällt | Die App hat keinen Abgleich zwischen Geräten. Der Weg geht über die Sicherung |
| Vertippt, Rückweg | bestanden | „Nichts davon“ und Angebot annehmen ergibt den normalen Wert, auch nach einer Sicherung. In 8.000 Abläufen wichen 110 ab: 108 alte Pläne (N9), 2 neue. Diese zwei hatten eine Größe mit Untergewicht; der Schutz bleibt dort wie bisher bestehen |
| Rückweg nach Sicherung | bestanden, mit Hinweis | Eine alte Sicherung mit „Nichts davon“ hebt „trifft zu“ nicht auf. Man muss die Angabe danach selbst ändern; sie steht auf dem Plan und den Ziel-Seiten |
| T3 | bestanden | Der Faktor unter 1 gilt nur in der Gegenprobe, die normalen Grenzen sind unverändert |
| T4 | bestanden am Quelltext | dreimal neu geöffnet, gleicher Eintrag, gleiche Werte, gleiches Datum |
| Widget | bestanden am Quelltext | `DeviceSync` schreibt Tageswerte und die Ziele der nächsten sieben Tage, auch in der neuen Oberfläche; gleiche Rechnung wie die alte Heute-Seite, darum kein Widerspruch. Der Schutz-Merker wird weiter geschrieben |
| Satz auf dem Plan | bestanden | „höhere Stufe“ nur noch, wenn sie gilt (`PlanRevealView.swift:93`) |
| Verlorene Funktionen | keine gefunden | |
| Übersetzbarkeit | nichts gefunden | Muster `a < b, c > (…)` kommt in den Änderungen nicht vor; geprüfte Rechen-Dateien übersetzen unter Linux. Ansichten nur gelesen |
| Tests | nicht abgeschwächt | Der geänderte Runde-5-Test gibt nur den Plan-Speicher mit |
| Texte | bestanden | `check_strings.py`: Übersetzungen OK |

**Prüflauf 52263935546** (Prüfzweig `88f158c83`): Übersetzungen erfolgreich, der App-Bau wartet noch auf einen Rechner. Kein Ergebnis zu den Tests.
**Offen:** Prüflauf, Aussehen der neuen Hinweise (wartet auf Fotos).
**Nicht prüfbar:** Bau und Tests auf iOS, Widget und Uhr am echten Gerät, Übersetzungen durch Muttersprachler.

# 28.12., Nachtrag 2 zu Runde 5 (N8, N9, eigene Ziele)

Geprüft: `e73ead15d200fe10cec4a4f6fec0bc669f902064` gegen `ac7c68f8e9fa4b0b25451eb01df4daafa34b93e0`. Änderungen an Quelltext und Tests gelesen, Rechen-Dateien unter Linux übersetzt und mit eigenen Abläufen nachgerechnet.

**Urteil: am Quelltext nicht bestanden.** N8 und N9 sind im Kern behoben. Die neue Regel schaltet aber einen Schutz ab: Ein zu niedriges eigenes Kalorienziel bleibt im geführten Programm ohne Anhebung und ohne Hinweis stehen (N10).

## 1. Mängel

### N10, schwer: Zu niedriges eigenes Kalorienziel wird nicht mehr angehoben
- **Ursache:** `lifted` und `synced` lassen eigene Kalorien jetzt aus (`Z2TargetRange.swift:480` und `493`). Der Kommentar verweist auf `EffectProtection.handAdjusted`. Diese Regel gilt aber nur im manuellen und kooperativen Programm (`P9Protection.swift`, `setsKcalByHand`: geführt = nein). Die vier Zielkarten gibt es nur im geführten Programm.
- **Fall 1, ohne Schutzfall:** Jemand trägt auf der Ziel-Seite 1500 kcal ein. Vorher hob „Heute“ das Ziel mit Meldung in den Bereich, jetzt passiert nichts:

| Person, Halten | Untergrenze der App | Verbrauch | vorher | jetzt |
|---|---|---|---|---|
| Frau, 65 kg | 1630 | 2040 | 1840 | 1500 |
| Mann, 80 kg | 2100 | 2630 | 2430 | 1500 |
| Mann, 95 kg | 2320 | 2900 | 2700 | 1500 |

- **Fall 2, Schutzfall:** Eigenes Ziel 1500 kcal. Im erneuten Fragebogen gibt die Person eine Essstörung an (65 kg), oder sie hat Untergewicht (48 kg). Gerechnet werden 2040 oder 1780 kcal; vorher galt dieser Wert. Jetzt bleiben 1500. Die Seite sagt nur „Es gibt einen neuen Vorschlag. Möchtest du dein eigenes Ziel behalten?“, nicht dass das Ziel unter dem Bedarf liegt. „Behalten“ schaltet die Frage für diese Rechnung ab.
- **Häufigkeit:** im Alltag gut möglich. Abnehmen ist ausgeschaltet, also liegt es nahe, die Kalorien von Hand zu senken. Auch ein übernommener Wochen-Abgleich zählt als eigenes Ziel und wird nicht mehr nachgezogen.
- **Was noch greift:** Die Bremse nach 14 Tagen, wenn das Gewicht schnell fällt, aber nie im Schutzfall.
- **Lösung:** Eigene Kalorien auch im geführten Programm auf die vorhandene Grenze (`lowestHandKcal`) anheben, im Schutzfall auf den Verbrauch, mit der vorhandenen Meldung. Ein eigenes Ziel über dieser Grenze bleibt. Der Bericht und `APP.md` beschreiben das schon so, der Code tut es nicht.
- **Test:** geführt, 1500 kcal, die drei Personen oben, dazu Untergewicht und Essstörung: angehoben und gemeldet. Eigenes Ziel knapp über der Grenze: unverändert.

### N11, mittel: „Trifft zu“ und zu hohes Eiweiß, ohne dass die App den Grund nennt
- **Fall 1, Fragebogen noch einmal:** Eigenes Ziel 160 g, 65 kg, dann „trifft zu“ im Fragebogen. Es bleiben 160 g, vorher wurden es 117 g. Auf dem Plan steht nur die allgemeine Frage „eigenes Ziel 160 g, Vorschlag 117 g“. Dass es um die Erkrankung geht und wen man fragen soll, fehlt bei der Frage. Auf „Heute“ steht nichts. Über „Angabe ändern“ kommt dagegen die richtige Gesundheitsfrage.
- **Fall 2, alter Plan:** Körperumbau, Startgewicht 65 kg, später mit 75 kg neu gerechnet: 150 g. „Trifft zu“ wurde schon in einer früheren Fassung angegeben. Nach dem Start bleiben 150 g, ohne Frage und ohne Hinweis.
- **Folge der Regel „jede Abweichung ist selbst gesetzt“:** Alte Pläne, die mit einem anderen als dem Startgewicht neu gerechnet wurden, gelten bei Kalorien, Eiweiß und Fett als eigen, obwohl niemand etwas gesetzt hat. „Neu berechnen“ stellt das nicht mehr von selbst richtig. Wer erst jetzt „trifft zu“ angibt, wird immerhin gefragt.
- **Häufigkeit:** selten. Bei Nierenerkrankung ist ein Schaden möglich.
- **Lösung:** Nach Fragebogen, Start mit altem Plan und Sicherung prüfen: „trifft zu“ und Eiweiß über dem vorsichtigen Wert, noch nicht mit „behalten“ beantwortet. Dann die vorhandene Gesundheitsfrage (`gp411.protein.ask`) stellen. Bei alten Plänen das Gewicht der letzten Rechnung beachten oder die höhere Stufe als g je kg erkennen.
- **Test:** beide Fälle; am Ende steht die Gesundheitsfrage.

### Kleine Mängel

| Nr. | Befund | Lösung |
|---|---|---|
| N12 | Wer einen Eiweiß-Vorschlag übernimmt, verschiebt auch selbst gesetzte Kohlenhydrate, ohne Ansage. Beispiel: Eiweiß 60 → 117 g, Kohlenhydrate 237 → 180 g. Bei Diabetes ist das wichtig, und Diabetes gehört zu „trifft zu“ | Satz in der Frage: „Deine Kohlenhydrate ändern sich dabei von 237 auf 180 g.“ |
| N13 | Nach einer offenen Frage und danach „trifft zu“ stehen zwei Fragen zum Eiweiß auf derselben Seite, beide mit 117 g. „Behalten“ in der unteren beantwortet die obere nicht | bei offener Gesundheitsfrage die allgemeine Eiweiß-Frage ausblenden |
| N9, Rest | Alte Pläne, Rückweg auf „Nichts davon“: 136 von 5.103 Fällen bieten eine zu niedrige Stufe an (50 kg, „eher mehr“: 100 statt 110 g). Vorsichtige Seite | bei Gelegenheit |

## 2. Geprüfte Punkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N8, eigene Ziele bleiben | bestanden | 3.000 eigene Zufallsabläufe, 19.692 Schritte mit Kalorien, Eiweiß, Fett und Kohlenhydraten, Angaben ändern, neu berechnen, Fragebogen, Sicherungen, Neustart. Drei Abweichungen, alle in einem Sonderfall: Es wurde genau die schon gerechnete Zahl eingetippt, das ist keine Änderung |
| Summe der Nährwerte | bestanden | geht in allen Schritten auf |
| „Trifft zu“ bleibt | bestanden | 0 Verluste |
| Ohne geänderte Angaben | bestanden | keine neue Rechnung, eigener Satz |
| N9 | bestanden bis auf den Rest oben | 5.103 alte Pläne: 0 fälschlich als eigen erkannt, 0 falsche Werte bei „trifft zu“ (Pläne, die mit dem Startgewicht gerechnet sind) |
| Zwei geänderte alte Tests | berechtigt | `testOlderPlanWithoutMarksIsLoweredToo` geht jetzt den Weg der App und verlangt dieselben Werte. `Z2Gp0345StartTests` sucht nur die neue Zeile, die Reihenfolge wird weiter geprüft |
| Lücke der neuen Tests | | Der Zufallstest nutzt nur eigene Kalorien ab 2400 kcal und prüft keine Schutzregel. Darum fiel N10 nicht auf |
| Verlorene Funktionen | eine | die Anhebung eines zu niedrigen Tagesziels (N10) |
| Übersetzbarkeit | nichts gefunden | Muster `a < b, c > (…)` kommt nicht vor; Rechen-Dateien übersetzen unter Linux. Ansichten nur gelesen |
| Texte | bestanden | `check_strings.py`: Übersetzungen OK |

**Läufe:** 52271892023 (Übersetzungen erfolgreich) und 52271897500 (Fotos) warten beide auf einen Rechner für den App-Bau. Kein Testergebnis.
**Offen:** beide Läufe, Aussehen der neuen Fragen (wartet auf Fotos).
**Nicht prüfbar:** Bau und Tests auf iOS, Ansichten am Gerät, Übersetzungen durch Muttersprachler.

# 28.12., Nachtrag 3 zu Runde 5 (N10 bis N13)

Geprüft: a937ffa0b gegen ac7c68f8e. **Ergebnis: bestanden NEIN.** Kein schwerer Mangel. N10 bis N13 und der N9-Rest sind behoben, aber die Lösung zu N10 bringt einen neuen mittleren Mangel (N14).

## 1. Mängel

| Nr. | Schwere | Befund | Lösung und Test |
|---|---|---|---|
| N14 | mittel, neu | **Der Wochen-Abgleich schlägt ein Ziel vor, das der Schutz sofort wieder anhebt.** Der Abgleich senkt beim Halten bis 200 kcal unter den Bedarf (`Z2TargetRange.lowestWeeklyTarget`). „Übernehmen“ macht den Wert zum eigenen Ziel (`WeeklyCheck.applied`), und eigene Kalorien haben jetzt auch geführt die Grenze 10 % unter dem Bedarf (`P9Protection.swift:230`). Unter 2000 kcal Bedarf sind 200 kcal mehr als 10 %. Beispiel Frau, 50 kg, 160 cm, geführt: 1560 → Vorschlag 1460 übernommen → sofort 1500, in den Folgewochen 1400 → 1500, immer wieder. Die Meldung ist falsch: „Dein selbst gesetztes Tagesziel … Das wäre Abnehmen, und das bietet Kalorama nicht an“, obwohl die App es vorgeschlagen hat. Häufigkeit: Halten, Gewicht steigt, Bedarf unter 2000 kcal. 130 von 130 solchen Fällen (von 1.050 gerechneten; 100 davon Frauen). Auf ac7c68f8e geführt: 0 | Vorschlag des Abgleichs nie unter `EffectProtection.lowestHandKcal` (auf 10 aufgerundet); liegt das Ziel schon dort, „bleibt“ mit dem vorhandenen Satz. Test: Abgleich → übernehmen → `TargetPriority.protected` ist `nil`, für Bedarf 1500 bis 3500 kcal, geführt und kooperativ |
| N15 | klein | Gesundheitsfrage im eigenen Programm nennt „Dein eigenes Eiweißziel“, auch wenn niemand Eiweiß eingetragen hat (29 von 1.283 Fällen mit „trifft zu“, kooperativ oder manuell). Die Tageswerte stammen dann von der App. Die Frage selbst schützt richtig | neutraler Satz „Dein Eiweißziel liegt über …“ |
| N16 | klein | Eigenes Programm: Nach „behalten“ fragt die App erneut, wenn jemand schwerer geworden ist und einen Tag bearbeitet (g je kg gleich, 80 → 81 kg). Keine Schleife | Merker je kg vergleichen |

## 2. Schwerpunkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N10 | behoben | 5 Personen mit 1500 kcal: Frau 65 kg → 1840, Mann 80 kg → 2370, Mann 95 kg → 2610, Untergewicht → 1780, Essstörung → 2040, alle mit Meldung, zweiter Durchgang ändert nichts |
| N11 | behoben | Fragebogen, alter Plan, Sicherung: Frage kommt; nach „behalten“ und drei Neustarts keine neue |
| N12 | behoben | Eiweiß 60 → 117 g zeigt vorher Kohlenhydrate 294 → 237 g |
| N13 | behoben | nach „trifft zu“ nur noch die Gesundheitsfrage |
| N9-Rest | behoben | 5.103 alte Pläne: 0 falsch eigen, 0 falsch bei „trifft zu“, 0 falsch auf dem Rückweg |
| Rangfolge, alt gegen neu | bestanden bis auf N14 | 12.000 eigene Zufallsfälle, 11 Wege. Unter der Grenze: vorher 237, jetzt 1 (1480 statt 1500 kcal, Wert der App, vorher genauso). Eigene Kalorien ohne Meldung geändert: vorher 1.666, jetzt 4 (nur Mindestwert der Eingabe, 1500). Eigenes Eiweiß still geändert: vorher 968, jetzt 0 |
| 3 Fälle mit +100 kcal | geklärt, kein Fehler | Der Fragebogen setzte früher ein manuelles Programm still auf „geführt“; danach rückte „Heute“ den Wert in den Sollbereich. Jetzt bleibt manuell, und dort rückt nichts nach. Beispiel Frau 52 kg: 2100 kcal, geführt → 1980, manuell bleibt 2100 |
| 28 Einzelfehler unter Linux | nur Umgebung | Nachgestellt: 546 Prüfungen, 28 Fehler. Mit den echten Texten statt des Platzhalters `T()` und echten Sprachordnern: 574 Prüfungen, 0 Fehler. Tests mit Mahlzeiten-Ablage laufen dort nicht mit |
| `testOlderPlanKeepsOwnTargets`, 2700 statt 2300 | berechtigt | Bedarf der Testperson nach der Änderung 2610, Grenze 2350; 2300 läge darunter |
| Ersetzter Zufallstest | nicht abgeschwächt | mehr Werte (800 bis 6000 kcal, 20 bis 300 g), prüft jetzt auch den Schutz. Lücke: kein Schritt „Wochen-Abgleich übernehmen“, darum fiel N14 nicht auf |
| Bestandsnutzer | vertretbar | einmal erneut gefragt, danach Ruhe; Text verständlich (siehe N15) |
| Eigenes Eiweiß 20 g | vertretbar | Eingabe beginnt bei 40 g; 20 g nur aus alten Daten. Kein Mangel |
| Texte | bestanden | `check_strings.py`: Übersetzungen OK |

**Offen:** Lauf 52285948792 (App-Bau) wartet auf einen Rechner, kein Testergebnis; wartet auf Fotos.
**Nicht prüfbar:** Bau und Tests auf iOS, Ansichten am Gerät.

# 28.12., Nachtrag 4 zu Runde 5 (N14 bis N16)

Geprüft: b62b402d0 gegen a937ffa0b, nur N14 bis N16 und ihre Folgen. **Ergebnis: bestanden NEIN**, wegen eines Satzes (N17). Die Rechnung stimmt.

## Mängel

| Nr. | Schwere | Befund | Lösung und Test |
|---|---|---|---|
| N17 | mittel (falsche Aussage, kein Schaden durch die Zahl) | **Späteres Anheben um 10 kcal mit falschem Satz.** Wer den Vorschlag des Abgleichs übernimmt und weiter zunimmt, liest danach: „Dein selbst gesetztes Tagesziel … Das wäre Abnehmen … Darum hat Kalorama es einmal auf diese Grenze angehoben.“ Der Wert kam von der App, und es passiert mehrmals. Beispiel Frau 60 kg, wenig aktiv: 1580 übernommen, am 36. Tag 1590, am 83. Tag 1600. Nachgestellt über 16 Wochen, Halten, echter Bedarf 0 bis 400 kcal unter der Formel: 37 von 300 Verläufen, 78 Meldungen, alle zu Werten der App. Bei Bedarf unter 2000 kcal 32 von 70 Verläufen, bis zu 4 Meldungen je Person. Die Häufigkeit hängt an diesen Annahmen | Satz ohne „selbst gesetzt“ und ohne „einmal“, etwa: „Dein Tagesziel lag unter der Grenze von 10 Prozent unter deinem geschätzten Verbrauch. Kalorama hat es auf diese Grenze angehoben.“ Oder merken, dass der Wert von der App kam, und dann still oder neutral anheben. Test: Abgleich übernehmen, 1 kg schwerer, Schutz: Meldung nennt den Wert nicht „selbst gesetzt“ |
| N18 | klein | Wechsel kooperativ → manuell macht ältere Tageswerte gültig. Liegen sie unter der Grenze, hebt der Schutz gleich danach an, denn `TargetPriority.offered` greift nur bei geänderten Tagen. Im Zufallstest 233 von 769 solchen Wechseln (konstruierte Ausgangswerte); im nachgestellten echten Ablauf 60 → 72 kg nicht erreicht | auch bei geändertem Stil prüfen |

## Punkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N14, Vorschlag übernehmen | behoben | 8.000 eigene Zufallsfälle, vom Schutz sofort geändert, vorher → jetzt: Abgleich 138 → 0, Tempo 330 → 0, Halten 927 → 0, Körperumbau 927 → 0, Tage zurücksetzen 592 → 0, offene Kalorien-Frage 1 → 0, Neu-Berechnung 384 → 0. Weiter zunehmen und Ende des Definierens 0. Stil wechseln 1.878 → 573, siehe N18 |
| Alt gegen neu, Abgleich | bestanden | 15.440 Paare mit gleichem Ausgangsziel: 15.332 gleich, 108 höher, 0 niedriger |
| Entscheidung zum Gewicht | vertretbar | Es gilt das neuere Gewicht, nach der nächsten Wiegung wieder die Waage (nachgerechnet 51 → 50 kg). Folge an der BMI-Grenze: Waage 50 kg (BMI 18,4) ergäbe 1790 kcal, neu berechnet mit 51 kg (BMI 18,7) 1620, bis zur nächsten Wiegung. Schutzfall und BMI-Ende hängen weiter am Trend |
| N15 | behoben | neutraler Satz in acht Sprachen, `check_strings.py`: Übersetzungen OK |
| N16 | behoben | im Code geprüft: Vergleich je kg (`TargetPriority.asksHealth`), neue Angabe setzt zurück; Test des Bauers deckt 80 → 81 kg ab |
| Tests | nicht abgeschwächt | Zufallstest um „Abgleich übernehmen“ erweitert |

**Offen:** App-Bau und Ansichten auf iOS, wartet auf Fotos.


---

# 28.12., Nachtrag: Kern-Pakete, WidgetSync, kürzerer Einstieg (FM1)

Stand `19d3ff39d` gegen `ab247667a`. **Am Quelltext bestanden: JA.**

- **Schutz vollständig:** Geburtsjahr mit Altersgrenze 18, Essstörungs-Frage und Gesundheits-Frage stehen weiter bei jedem Ziel im Einstieg. Weg sind nur Sprache, Vorname, Mut-Seite, Grundlagen und Erinnerungen.
- **Tipper bis Plan-Ende: 15** (Ziel 16), am Quelltext gezählt: Start 1, zwölf Fragen, Tempo 1, Plan 1. Mit „Apple Health verbinden“ kommen mindestens zwei dazu, nur auf eigenen Wunsch.
- **Zwei ältere Tests:** nicht abgeschwächt im Kern. Sie prüfen die Regel der Mut-Seite jetzt ungekürzt, wie schon bei „Andere Apps“ und „Hindernisse“; dass sie in Stufe 2 fehlt, prüft `Fm1StartTests`. Seiten-Obergrenze von 17 auf 15 gesenkt.
- `WidgetSync.swift`: `import PhotoCoreShared` ist richtig, das Paket steht in `project.yml`.
- Neue und geänderte Dateien auf Übersetzungsfehler gelesen: nichts gefunden.
- **Kern-Pakete:** vollständig; die Hilfe-Nummern aus Paket 1 waren schon da und sind gleich. Antworten werden nicht wiederverwendet, weil Gesundheits-Hinweise an sind. Texte zu Datenschutz und Zwischenspeicher stimmen mit dem Verhalten überein, `check_strings.py`: Übersetzungen OK, Importe vollständig.

**Klein:** Die Frage nach Erinnerungen kommt nur nach einem Foto als erster Mahlzeit (`MealResultView.swift:1900`). Wer zuerst von Hand oder per Strichcode einträgt, wird nie gefragt; im Profil geht es weiter. Lösung: Frage auch auf „Heute“ nach der ersten Mahlzeit anbieten.

**Nicht geprüft:** Bau mit Xcode, App-Tests, Oberfläche.
