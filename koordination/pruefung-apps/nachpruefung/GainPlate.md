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
