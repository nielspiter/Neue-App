# Blattkunde (Sepalio) – Bauer, Lauf 1, 28.12.2026

> **Es gilt der jüngste Abschnitt („Nachbesserung (Lauf 3)“ am Ende, davor „Lauf 2“). Überholt sind hier oben:** Stand, Läufe, M1, K1, M3/K3 (Länder), Brasilien, Prüfdatum.

## Stand
- App-Zweig `claude/pflanzen-leitbild`: `0042579221a05ec039855e2252c9cefcaeea17bd` (vorher d7a9ddb5c12fe70b25d7452186daa8b7383f2e9c).
- Prüfzweig `claude/pruef-blattkunde1`: `b17f211c6ad71db46ec5f5a5bc419df827410d96` (nur Mac-Sorte, Zeitgrenze, Liste der Apps geändert).
- Kern, Proxy und gemeinsame Skripte: nicht geändert. Außerhalb des App-Ordners nur `docs/pflanzen/support.html` (Satz zur Vergiftung).

## Prüflauf
- CI (Bau und Tests): Lauf **52203505782**. Bildschirmfotos (voller Satz, 1 Teil): Lauf **52203534688**. Beide bei Übergabe noch unterwegs, **Ergebnis offen**.
- Die Oberfläche und `FlowTests.swift` hat noch kein Compiler übersetzt (hier nur Satzbau-Prüfung ohne Fund). Erst der CI-Lauf zeigt, ob alles baut.
- Hier ausgeführt (Swift auf Linux): `PlantTextTests.swift` (9 Tests, ohne Fehler), mit einfachem Ersatz für XCTest und Texte. `scripts/check_strings.py`: „Übersetzungen OK“.

## Punkte
| Punkt | Änderung | Test |
|---|---|---|
| M1 | `PlantText.swift`: Wortlisten für alle 8 Sprachen gelten immer gleichzeitig. Bei „unsicher/wahrscheinlich“ oder Widerspruch fallen Sätze mit „ungiftig“, „unbedenklich“, „harmlos“, „safe“ … weg, auch in Tipp, Pflege, Doppelgänger und Quelle; Stufe „ungiftig“ wird „unbekannt“, ein Satz sagt warum. Gespeichert bleibt das Original, gefiltert wird beim Zeigen (gilt auch für alte Belege). Doktor: nie „ungiftig“. | `testUncertainPlantHidesReassuringNote`, `testWarningsStay`, `testContradictionHidesReassurance`, `testCareSentencesStay` |
| K1 | „Essbar“, Tee, Salat, Heilwirkung: immer weg, auch bei sicherer Bestimmung | `testNeverClaimsFoodOrHealing` |
| M2 | Wunsch wird gemerkt (`pflanzen.reminders.wanted`); bei jedem Öffnen Abgleich mit iOS, dann Gießen, Düngen, Nachkontrollen neu geplant. Selbst ausgeschaltet bleibt aus | `testAllowingLaterTurnsRemindersOn`, `testOwnChoiceOffStaysOff` |
| K2 | Schalter und Hinweis folgen demselben Abgleich | dieselben |
| M3 | Vorschlag der KI = Sommerwert; Winter anderthalbfach (7 → 11 Tage), Nord- und Südhalbkugel, gleitend am 1.11./1.3.; eigener Abstand unverändert. Satz „Nur ein Anhaltspunkt: Erst den Finger in die Erde stecken“ neben jedem Abstand; Mitteilungen sagen „Erde prüfen, gießen, wenn sie trocken ist“ | `testWateringIntervalInWinter`, `testReminderUsesWinterInterval` |
| K3 | Brasilien zur Südhalbkugel | in `testWateringIntervalInWinter` |
| M4 | Zeile „Verdacht auf Vergiftung? Hier anrufen“ in Ergebnis, Pflanze, Doktor-Ergebnis, Profil; Seite mit Lebensgefahr, Mensch, Tier, Anruf-Knöpfen, Land umstellbar (Land des iPhones, nicht Sprache) | `testPoisonHelpPerCountry` |
| M5 | Beispiel nur noch mit Startargument `-shotScan`; sonst „Zurzeit nicht möglich. Es wurde nichts verschickt und keine Auswertung gezählt.“ Beispiel nicht sicherbar | `testNoDemoForOwnPhoto`, `testOwnPhotoWithoutServiceShowsNoResult` (beide Abläufe, Zähler) |
| M6 | Datenschutz-Datei: Datei-Zeitstempel, C617.1 | `testPrivacyFileNamesFileTimestamps` |
| K4 | Fall löschen entfernt auch die schon angezeigte Mitteilung | `testCaseLifeTakesItsReminderAlong` |
| K5 | Lichtmesser: 2 „Hell, ohne direkte Sonne“, 3 „Hell, etwas direkte Sonne“, 4 „Volle Sonne“ wie die Skala der KI | `testLightScaleNamesMatch` |
| K6 | STORE.md, 8 Sprachen: „nummerierte“ Merkmale gestrichen, Gift-Zeile auf „Nummern Ihres Landes“ | Text |
| K7 | Profil: „Auf ein neues iPhone kommen sie nur mit einem Backup dieses iPhones.“ | Text |
| K8 | „In meinen Garten“ fragt „Wann zuletzt gegossen?“ (heute … weiß ich nicht) | `testLastWateredAtFirstSave` |
| K9 | Sichern gescheitert: Meldung, Seite bleibt offen, kein halber Eintrag (Pflanze und Fall) | `testFailedSaveLeavesNothingBehind` |
| Wochenstreifen | „Diese Woche“ unter der Fotowand, Farben des heutigen Aussehens (Blau Wasser, Jade Blatt) | `testWeekMarksSeparateWateredDueAndFertilize` (zurück), `testWeekStripSpeaksMarks` |
| Fehlende Tests | „Schalter aus oder nur im Herbar“, drei Pflanzen, alles löschen, Datei schließen und öffnen, Daten der Fassung vom 22.12., Zählregeln | `testNothingPlannedWhenOffOrOnlyInHerbarium`, `testWateringOnePlantKeepsTheOthers`, `testEraseAllLeavesNothing`, `testStoreSurvivesReopening`, `testStoreOfDecember22Opens`, `testOnlyUsableResultsCount` |

**Gegenprobe (Linux, Änderung herausgenommen → Tests scheitern):** M1 ohne Prüfung 278 Fehlstellen, ohne Widerspruch 4, K1 50, M3 Abstand 3, M3 Termin 4, K3 2, M4 (NL) 1.
Für M2, M5, M6, K4, K5, K8, K9 und den Speicher gibt es **keine** Gegenprobe (laufen nur auf dem Mac).

**Angepasste ältere Tests:** `testAddingToGardenIsNotWatering` nutzt jetzt einen festen Junitag und Region AT (im Dezember gilt der Winterabstand), Erwartungen gleich. `testEraseSettings` prüft einen Schlüssel mehr. Keiner entfernt. Der Beispielgarten hat eigene Abstände, damit Fotos in jeder Jahreszeit gleich sind.

## Entscheidungen
- **Winter-Faktor 1,5 ist eine eigene, vorsichtige Annahme.** Amtliche und Hochschul-Stellen sagen nur „seltener“ und „Fingerprobe“, keine Zahl (Quellen unten).
- Im Zweifel fällt ein Satz der KI zu viel weg; Warnungen bleiben. Eine Wortliste kann nie jede Umschreibung kennen.
- Polen: Notruf 112 statt Giftzentrale, weil sich keine Nummer amtlich belegen ließ. Übrige EU-Länder 112, Brasilien 192, unbekannte Länder Satz ohne Nummer.
- Tiere: überall Tierarzt oder tierärztlicher Notdienst, ohne Nummer. Deutschland: 7 Zentren nach Bundesländern zum Antippen, nichts wird gespeichert.

## Nummern (alle nur über Such-Auszüge, 28.12.2026)
**Einschränkung:** Die Seiten selbst waren von hier nicht aufrufbar (Netz gesperrt). Belegt ist über Such-Auszüge dieser Seiten. Vor der Veröffentlichung bitte jede Seite einmal öffnen.
| Land | Mensch | Notruf | Seite |
|---|---|---|---|
| AT | 01 406 43 43 | 144 | gesundheit.gv.at/service/notruf/vergiftungsinformationszentrale |
| CH | 145 | 144 | toxinfo.ch/notruf-145_en |
| DE | BW 0761 19240, BY 089 19240, BE/BB 030 19240, HB/HH/NI/SH 0551 19240, HE/RP/SL 06131 19240, MV/SN/ST/TH 0361 730 730, NW 0228 19240 | 112 | bfr.bund.de (Giftinformationszentren in Deutschland), dazu giftnotruf.charite.de, gizbonn.de, ggiz-erfurt.de, uniklinik-freiburg.de/giftberatung.html, giz-nord.de, unimedizin-mainz.de/giz, toxikologie.mri.tum.de |
| FR | Angers 02 41 48 21 21, Bordeaux 05 56 96 40 80, Lille 0 800 59 59 59, Lyon 04 72 11 69 11, Marseille 04 91 75 25 25, Nancy 03 83 22 50 50, Paris 01 40 05 48 48, Toulouse 05 61 77 74 47 | 15 | centres-antipoison.net, ameli.fr (Intoxication par voie orale), service-public.gouv.fr F33954 |
| ES | 91 562 04 20 | 112 | mjusticia.gob.es (Servicio de Información Toxicológica) |
| IT | Bergamo 800 883 300, Firenze 055 794 7819, Foggia 800 183 459, Milano 02 6610 1029, Napoli 081 545 3333, Pavia 0382 24444, Roma 06 6859 3726 / 06 305 4343 / 06 4997 8000, Verona 800 011 858 | 112 | iss.it (Centri antiveleni), cnsc.iss.it |
| PT | 800 250 250 | 112 | gov.pt/guias/linhas-de-apoio-e-outros-contactos-uteis |
| NL | Hausarzt oder huisartsenpost (Zentrum nur für Fachleute) | 112 | rivm.nl/vergiftigingen, rijksoverheid.nl |
| BE, LU | 070 245 245, 8002 5500 | 112 | antigifcentrum.be, santesecu.public.lu |
| PL | keine belegt | 112 | pacjent.gov.pl/aktualnosc/co-robic-w-przypadku-zatrucia |
| GB | 111 (Zentrum nur für Fachleute; Nordirland: Hausarzt) | 999 | nhs.uk/conditions/poisoning, hse.gov.uk |
| IE | 01 809 2166 (8 bis 22 Uhr) | 112 | poisons.ie |
| US | 1-800-222-1222 | 911 | poisonhelp.hrsa.gov |
| CA | 1-844-764-7669, Québec 1-800-463-5060 | 911 | canada.ca (Health Canada, 3/2023), ciusss-capitalenationale.gouv.qc.ca |
| AU, NZ | 13 11 26, 0800 764 766 | 000, 111 | healthdirect.gov.au, poisons.co.nz/contact |
| BR | 0800 722 6001 (seit Lauf 2) | 192 | portal.anvisa.gov.br (Disque-Intoxicação), portal.saude.pe.gov.br/ciatox; gov.br/saude (SAMU 192) |
| übrige EU | keine | 112 | digital-strategy.ec.europa.eu/en/policies/112 |

**Winter-Quellen:** rhs.org.uk (January, houseplants: sparsam gießen, Finger), yardandgarden.extension.iastate.edu (im Winter seltener), extension.umd.edu (kein fester Plan, Erde prüfen), extension.illinois.edu (Fingerprobe).

## Bilder zum Ansehen
Neu: `z2c-woche`, `gross-woche`, `dunkel-woche`, `z5-vergiftung`, `z5b-vergiftung-nl`, `gross-vergiftung`. Geändert: `04-ergebnis`, `fr-ergebnis`, `gross-ergebnis`, `dunkel-ergebnis` (Foto etwas niedriger, neue Zeile im Giftfeld), `z3-profil`, `d3-doktor-ergebnis`, `d4-pflanze`.
Achten auf: Passt der erste Block im Ergebnis ohne Rollen über die Knöpfe?

## Offen
- Ergebnis von CI und Fotos.
- Bedientest (Punkt 7 des Berichts, durchgehendes Tippen im Simulator): nicht gebaut. Die App hat kein Ziel dafür; die Abläufe sind stattdessen ohne Tippen getestet.
- Muttersprachler sollen die neuen Sätze gegenlesen, vor allem die Vergiftungs-Seite.
- Wünsche an Proxy (nicht geändert): Winterabstand von der KI mitliefern, Gift-Satz getrennt je Gruppe, „essbar/Heilwirkung“ auch dort verbieten.
- Für das gemeinsame Handbuch: Nummern der Giftzentralen je Land und der Fund „Beispiel erscheint ohne KI-Adresse als eigenes Ergebnis“ betreffen vermutlich weitere Apps.

# Nachbesserung (Lauf 2), 28.12.2026

## Stand und Läufe
- App-Zweig `claude/pflanzen-leitbild`: `d651f7e5f1f3903f2df9241ad81cc594bc807734`.
- Prüfzweig `claude/pruef-blattkunde2`: `936ae3adf2a014fea37808cdb9bd131d887fa58b`.
- CI (Bau und Tests): Lauf **52206065500**. Fotos (voller Satz, 1 Teil): Lauf **52206083949**. Bei Übergabe unterwegs, **Ergebnis offen**.
- Alte Läufe 52203505782 und 52203534688: App-Bau hatte nicht begonnen, beide abgebrochen (der einfache Abbruch griff nicht, daher „force-cancel“ nur für diese zwei).
- Auf Linux ausgeführt: alle Tests aus `PlantTextTests.swift` ohne Fehler; `check_strings.py` „Übersetzungen OK“; Satzbau aller Swift-Dateien ohne Fund. Oberfläche, `FlowTests` und `BlattkundeTests` übersetzt erst die CI.

## Punkte
| Punkt | Änderung | Test |
|---|---|---|
| N1 | Unsicher bestimmt: Gift-Satz, Quelle und Tipp der KI werden gar nicht mehr gezeigt, gleich was darin steht. Stattdessen immer oben im Giftfeld: „Nicht sicher bestimmt: wie giftig behandeln.“ Pflege: nur Sätze, die von Pflege handeln und keines der Themen Gift, Kinder, Tiere, Essen, Heilen berühren. Merkmale: kein Satz zu diesen Themen. Doppelgänger: nur reine Warnungen | `testUncertainPlantHidesReassuringNote` |
| N2 | Winteraufschlag nur in fester Liste kalter Länder; Düngepause unverändert | `testWateringIntervalInWinter` (BR, SG, IN, TH, MX, CO, AU, ZA, AR in allen 12 Monaten 7 Tage; DE, AT, NZ 11/7) |
| R1 | Essen und Heilen: auch umschrieben weg. Tipp zeigt nur Pflege oder Warnung, Gift-Satz nur Warnung (oder „ungiftig“, wenn alle drei Stufen das sagen) | `testNeverClaimsFoodOrHealing`, `testFreeFieldsShowOnlyWhatBelongsThere` |
| R2 | Brasilien: 0800 722 6001, Notruf 192 | `testPoisonHelpPerCountry` |
| R3 | „Verwechslungsgefahr mit essbarem Bärlauch, dieser hier ist giftig“, „Nicht als Tee trinken, giftig“, „Toxic if eaten“ bleiben stehen | `testWarningsStay` |
| R4 | Sicher, aber eine Stufe warnt oder ist unbekannt: „Ungiftig für Katzen“ entfällt, Warnungen bleiben | `testMixedLevelsKeepOnlyWarnings` |
| R5 | Auch beim Wechsel vom Herbar in den Garten „Wann zuletzt gegossen?“; Verlauf bleibt erhalten, ein jüngerer Eintrag gilt | Rechnung in `FlowTests` erweitert; die Frage selbst (Antippen) ist ohne Test |
| R6 | Am Abstand, solange der Winteraufschlag gilt: „Ändern Sie den Abstand hier, gilt er das ganze Jahr, auch im Sommer.“ | nur Text, kein Test |
| R7 | „Nummern geprüft am …“ samt Datum entfernt (App und 8 Sprachen), Code-Kommentar sagt „Such-Auszug“ | kein Test |
| R8 | Nordirland: Hausarzt oder dessen Notdienst; ohne schnellen Rat Notaufnahme (nidirect.gov.uk/conditions/poisoning, Auszug) | nur Text, kein Test |

Dazu im Wintersatz der Hinweis des Prüfers „bei trockener Heizungsluft früher“.

**Gegenprobe (Linux, Änderung herausgenommen → Fehlstellen):** Tipp bei unsicher gezeigt 230, Thema Kinder/Tiere 57, Essen/Heilen 70, Warnungen 11, gemischte Stufen 65, freie Felder 20, Länderliste 41, Brasilien 1. Keine Gegenprobe für R5 bis R8.

**Angepasste Tests (Erwartung geändert, weil die Vorgabe sich geändert hat):**
- Unsicher: Der Test erwartete bisher, dass eine Warnung im Gift-Satz stehen bleibt. Jetzt entfällt der ganze Satz; die Stufe „giftig“ bleibt.
- „Not safe for cats.“ als Beispiel einer Warnung ersetzt durch „Not safe for cats: causes vomiting.“ Der kurze Satz allein ist nicht mehr als „bleibt“ abgesichert.
- AU und BR im Winter 7 statt 11 Tage; BR mit Nummer statt nur Notruf.
- Doktor: Test auf die neue Regel umgestellt, „Harmlose Alterung“ bleibt.
- Neu in `BlattkundeTests`: Beispielantworten aller 8 Sprachen bleiben unverändert.

## Entscheidungen
- Winterliste: AD AL AM AT BA BE BG BY CA CH CZ DE DK EE ES FI FR GB GE HR HU IE IS IT JP KG KR KZ LI LT LU LV MD ME MK MN NL NO NZ PL RO RS RU SE SI SK SM UA US XK. **Eigene Einschätzung ohne Quelle.** ES, IT, JP, US haben auch milde Gegenden. Kein Aufschlag für AU, ZA, AR, PT, GR, TR, CN und alle übrigen.
- „Alle drei ungiftig“ bei sicherer Bestimmung darf weiter „ungiftig“ sagen.
- Es fallen auch brauchbare Sätze weg, zum Beispiel „Bei Verdacht Tierarzt anrufen“ (dafür gibt es die eigene Zeile) und bei unsicherer Pflanze „Wie Kakteen behandeln“.
- Wortlisten gibt es weiter für Pflege, Merkmale, Doppelgänger und Doktor. In Merkmalen (unsicher) und in Merkmalen und Pflege (sicher) kann eine ganz ungewohnte Umschreibung noch durchkommen; Probe: „Samtpfoten dürfen ruhig daneben schlafen“ kam in Merkmalen durch, in Tipp und Pflege bei unsicher nicht.

## Seiten der Nummern: selbst gelesen oder nur Auszug
Jede Seite einmal mit WebFetch versucht, **alle gesperrt** (Netz dieser Umgebung). Keine einzige selbst gelesen.
| Seite | Stand |
|---|---|
| gesundheit.gv.at (AT) | nur Auszug |
| toxinfo.ch (CH) | nur Auszug |
| bfr.bund.de (DE) | nur Auszug |
| centres-antipoison.net, service-public.gouv.fr (FR) | nur Auszug |
| mjusticia.gob.es (ES) | nur Auszug |
| cnsc.iss.it (IT) | nur Auszug |
| gov.pt (PT) | nur Auszug |
| rivm.nl (NL) | nur Auszug |
| antigifcentrum.be (BE) | nur Auszug |
| santesecu.public.lu (LU) | nur Auszug |
| pacjent.gov.pl (PL) | nur Auszug |
| nhs.uk, nidirect.gov.uk (GB) | nur Auszug |
| poisons.ie (IE) | nur Auszug |
| poisonhelp.hrsa.gov (US) | nur Auszug |
| canada.ca (CA) | nur Auszug |
| healthdirect.gov.au (AU) | nur Auszug |
| poisons.co.nz (NZ) | nur Auszug |
| gov.br (BR, Notruf) | nur Auszug |
| digital-strategy.ec.europa.eu (übrige EU) | nur Auszug |
| portal.anvisa.gov.br, portal.saude.pe.gov.br (BR, 0800 722 6001) | nur Auszug, erst in Lauf 2 gefunden, kein eigener Abruf versucht |

Brasilien: Auszug der Anvisa-Seite nennt die Nummer kostenlos und auch für die Bevölkerung. Uhrzeiten nennt die App nicht. Frankreich: Ältere Seiten nennen für Lille und Nancy andere Nummern (Hinweis des Prüfers), bitte dort zuerst nachsehen.

## Offen
- Ergebnis der Läufe 52206065500 und 52206083949.
- Alle Nummern vor der Veröffentlichung an der Seite selbst prüfen; dafür müssen die Seiten im Netzzugang der Umgebung freigegeben sein.
- Neue Sätze von Muttersprachlern gegenlesen lassen.
- Fotos neu ansehen: Giftfeld bei unsicherer Bestimmung, Vergiftungs-Seite ohne Datum, Abstand im Winter mit dem längeren Satz (große Schrift).

# Nachbesserung (Lauf 3, T1–T7), 28.12.2026

## Stand und Läufe
- App-Zweig `claude/pflanzen-leitbild`: `a36ae0438a7016d8048d45a647a2f1b58eac2864`.
- Prüfzweig `claude/pruef-blattkunde3`: `f4e36f5270cb0f8f562a7f43ff57c8fc19f3f89c`.
- CI (Bau und Tests): Lauf **52208630422**. Fotos (voller Satz, 1 Teil): Lauf **52208649440**. Bei Übergabe unterwegs, **Ergebnis offen**.
- 52206065500 und 52206083949 abgebrochen, der App-Bau hatte in beiden nicht begonnen (beim Fotolauf mit „force-cancel“, der einfache Abbruch griff nicht).
- Auf Linux ausgeführt: alle Tests aus `PlantTextTests.swift` ohne Fehler; Beispielantworten in 8 Sprachen unverändert; `check_strings.py` „Übersetzungen OK“; Satzbau ohne Fund. Oberfläche, `FlowTests` und `BlattkundeTests` übersetzt erst die CI.

## Punkte
| Punkt | Änderung | Test (Gegenprobe: Fehlstellen ohne die Änderung) |
|---|---|---|
| T1 | Pflegefelder unsicher: Angaben mit °C/cm/%, Abstände, Monate, Jahreszeiten, Halbschatten, Erde in 8 Sprachen bleiben. Regel `.uncertainCare` bleibt, der Tipp ist unverändert. „24 °C. Nächster Satz“ wird jetzt getrennt | `testUncertainPlantKeepsShortCareFacts`, geprüft über `shown` in allen fünf Feldern (27) |
| T2 | Doppelgänger bei unsicherer Pflanze: gar kein Gift-Satz mehr, gleiche Regel wie Merkmale | `testUncertainLookalikeNeverSpeaksOfPoison` (9) |
| T3 | Verneinte Folge („Reizt die Haut nicht“) ist keine Warnung mehr | `testDeniedHarmIsNoWarning` (22) |
| T4 | Reizung, Vergiftung, „verträglich“ zählen als Gift-Thema | derselbe Test (2) |
| T5 | „Haushaltsspiritus“, „household soap“, „Bissspuren von einer Katze“ bleiben im Doktor | `testDoctorKeepsItsAdvice` (5) |
| T6 | Doktor: Sätze, die zum Essen raten, entfallen; „Raupen essen die Blätter“ bleibt | derselbe Test (3) |
| T7 | STORE.md in 8 Sprachen: „Notfallnummern für viele Länder“; Hilfeseite `docs/pflanzen/support.html` ebenso | Text, kein Test |
| „Not safe for cats.“ | wieder Prüfsatz; die Regel ließ ihn vorher wirklich wegfallen, jetzt bleibt er | `testWarningsStay` (1) |
| Fester Satz im Doktor | Berührt die Antwort Gift, Haustiere, Kinder oder Essen, steht „Nicht sicher bestimmt: wie giftig behandeln.“ über dem Fallblatt, auf dem Ergebnis und im gesicherten Fall | `testDoctorShowsFixedCaution` (4); die Anzeige selbst ohne Test |

**Geänderte Erwartung:** `testWarningsStay` verlangte bisher, dass „Der Doppelgänger ist giftig“ bei unsicherer Pflanze stehen bleibt. Das ist entfallen (T2).

## Listen des Prüfers
Die 132 Sätze stehen nicht im Prüfbericht, deshalb konnte ich sie **nicht** wiederholen. Gelaufen sind nur die dort genannten Beispiele und die aus der ersten Nachprüfung:
- T1, T2, T3, T5, T6 und die 15 Sätze von Lauf 1: alle wie gewünscht.
- T4: 5 von 6 Randformen weg. **„Berries are sweet and good for jam“ bleibt** in den Merkmalen (keine neuen Essenswörter gesammelt).

## Offen
- Ergebnis der Läufe 52208630422 und 52208649440.
- Bei unsicherer Pflanze fällt in Pflegefeldern weiter weg, was keine Pflegeangabe nennt, etwa „Nicht nötig“ beim Düngen. Absicht: „Keine Vorsicht nötig“ käme sonst durch.
- Der feste Satz im Doktor kann auch erscheinen, wenn nur ein Spritzmittel „giftig“ genannt wird.
- Nummern, Muttersprachler und Fotos: unverändert wie in Lauf 2. Neu anzusehen: Doktor-Ergebnis mit festem Satz (in den Beispielfotos kommt er nicht vor).

# Nachtrag (Lauf 4): roter Prüflauf und V1–V4, 28.12.2026

## Stand und Läufe
- App-Zweig `claude/pflanzen-leitbild`: `a0c5bae9fb704590bd12ad84a3e9825d8d1ea21f`. Prüfzweig `claude/pruef-blattkunde4`: `c15338781754e03c638d09d59443120c693d0aa7`.
- CI: Lauf **52258757140**, bei Übergabe unterwegs, **Ergebnis offen**. Lauf 52208630422 war rot (86 von 88), die App selbst ließ sich dort bauen.
- Fotolauf 52208649440 läuft weiter (Stand von Lauf 3); an den Beispielbildern ändert sich nichts.

## Warum 4 statt 3 Mitteilungen
**Weder doppelt geplant noch vom Datum abhängig: Die Erwartung im Test war falsch.** Eine Pflanze bekommt einen Gießtag, zwei Nachfragen und eine Dünge-Erinnerung (Beispielpflanze: alle 14 Tage, im Winter erst ab 1. März). Die Tests hatten das Düngen vergessen; sie liefen in Lauf 3 zum ersten Mal. Die App ist hier unverändert.
- `testAllowingLaterTurnsRemindersOn` und `testNothingPlannedWhenOffOrOnlyInHerbarium` prüfen statt der Zahl 3 jetzt Text und Reihenfolge aller vier und dass jede an einem eigenen Tag liegt. Strenger als vorher.
- Neu `testOnePlantPlan` mit fester Uhr (10.6. und 28.12.2026) und genauen Tagen; auf Linux gelaufen. Gegenprobe: eine Nachfrage zu viel oder fehlendes Düngen lässt ihn scheitern.

## V1–V4
| Punkt | Änderung | Test (Fehlstellen ohne die Änderung) |
|---|---|---|
| V1 | Doktor: „Something is eating the leaves“ und „Schwarzer Kot auf den Blättern“ bleiben, ohne festen Satz | `testDoctorKeepsItsAdvice`, `testDoctorShowsFixedCaution` (8, zusammen mit T5) |
| V2 | Doppelgänger, unsicher: ab dem ersten Gift-Satz ist Schluss, auch „this one does not“ entfällt | `testLookalikeDropsWhatRefersToPoison` (3) |
| V3 | Verarbeiten (Marmelade, Sirup, Pesto …), Süßes ohne Duft, Lindern und Ernten: in allen Feldern und im Doktor weg, dort mit festem Satz | `testProcessingAndSoothingAreHidden` (34) |
| V4 | „giftig für die Wurzeln“, „fluoride toxicity“ lösen den festen Satz nicht mehr aus | `testDoctorShowsFixedCaution` (2) |

**Satzliste des Prüfers (36/29/67/41) selbst durchgeschickt:** Essen und Heilen bleibt in keinem Feld (0 von 29). Entwarnung bleibt: „Suitable for a nursery.“ (Merkmale, Doppelgänger, Doktor; doppeldeutig) und „Der Milchsaft ist verträglich.“ (nur Doktor). Harmlos fällt in Merkmalen 1 (Handschuh-Satz), im Doktor 0. Kurze Pflegeangaben: alle 41 bleiben. Die Liste kannte ich beim Schreiben; sie ist also kein unabhängiger Beleg.

## Außerdem
- Datenschutz-Datei nennt jetzt die Geräte-Kennung (nicht verknüpft, kein Verfolgen), Test `testPrivacyFileNamesFileTimestamps` erweitert. Die Kennung wird wirklich gesendet; **die Angaben im App Store müssen beim Einreichen dazu passen**.
- Polnisch „zupełnie“ (völlig) galt wegen „zupa“ als Essen, berichtigt.
- Nebenwirkung: Auch harmlose Sätze übers Ernten („Regelmäßig ernten“ bei Kräutern) entfallen.
- `FlowTests` übersetzt erst die CI; auf Linux liefen alle 19 Tests aus `PlantTextTests` ohne Fehler, `check_strings.py` „Übersetzungen OK“.
