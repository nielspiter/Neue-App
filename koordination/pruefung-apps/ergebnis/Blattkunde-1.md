# Blattkunde (Sepalio) – Bauer, Lauf 1, 28.12.2026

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

## Nummern (alle nachgeschlagen am 28.12.2026)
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
| BR | keine (Abdeckung der Zentren unklar) | 192 | gov.br/saude (SAMU 192, nennt Vergiftung ausdrücklich) |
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
