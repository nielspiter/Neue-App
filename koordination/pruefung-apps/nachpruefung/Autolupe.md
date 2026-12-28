# Autolupe (Rondaro): Vorprüfung Teil B (Funktion), 22.12.2026
Geprüft: `claude/fahrzeugcheck-leitbild` bd54d04a2, nur gelesen. Kein Design, keine neuen Bilder. Pfade ohne Angabe: `Apps/Autolupe/`.
**Beleg Simulator:** Lauf 51003323571 auf 7127cdaf2: „App bauen“ grün, 46 Tests, 0 Fehler (Protokoll gelesen). Der Lauf als Ganzes ist „abgebrochen“, „Übersetzungen prüfen“ war dort rot; auf db616f81d ist dieser Teil grün. Lauf 51055635066 auf db616f81d war bei der Prüfung noch in der Warteschlange.
**Seit 7127cdaf2 im Programm geändert:** nur `Recipe.swift:68-71` und `GarageView.swift:186`; beim Lesen kein Übersetzungsfehler gefunden. Testdatei identisch, keine Tests abgeschaltet.
**Selbst ausgeführt:** 9 von 9 Vermittler-Tests zu autolupe grün; `check_strings.py` „Übersetzungen OK“; 8 Sprachen mit gleichen Schlüsseln. Datums-, Abgleich- und Punkteregel (N1, N2, N5) in Python nachgerechnet, nicht im Simulator.

## Aufgaben P1–P8
| ID | Stand | Beleg und Lücke |
| --- | --- | --- |
| P1 | teilweise | `testWalkContinuesUntilAllStationsAreDone` grün. Stationswahl bricht bei fertigen Rundgängen und alten Daten (N3) |
| P2 | teilweise | 5 Urteils-Tests grün. Vergleich, Warnleuchten und Laufleistung noch falsch (N4, N5, N6). „Kaufbar“ prüft der Test nur auf Deutsch |
| P3 | teilweise | `testSampleNeverCountsAndIsMarked` grün, PDF beschriftet. Garage, Rundgang und Vergleich ohne „Beispiel“ (N8) |
| P4 | teilweise | `testUnclearPhotoLeavesStationOpen` grün, aber nur unklar → gut. Umgekehrt gehen Befunde verloren (N7) |
| P5 | teilweise | Jahr bei BMW/Mercedes und 1996/2026 (mit Erstzulassung) grün. Falscher Verdacht bei Marke, Modell und Datum bleibt (N1, N2). Renault, laut Abnahme gefordert, ist nicht getestet |
| P6 | teilweise | `testNoFixedPricesOrBuyAdviceInTexts` grün. Beispielpreise nur in Debug (`PaywallView.swift:90`, `OnboardingFlow.swift:191`). Anzeige ohne Apple-Antwort nicht im Bild belegt |
| P7 | teilweise | Lösch-Tests grün. Einzelnes verworfenes Auto unerreichbar (N8), Gerätekennung bleibt (unten). Verantwortlicher fehlt: Inhaber |
| P8 | teilweise | `testCoreTextsFollowTheChosenLanguage`, `testBestNeedsTwoFairReports` grün. Oberfläche in anderer Sprache nicht im Bild belegt |

## Neue Aufgaben (alle: Inhaber nein)
**N1 Volles Datum wird falsches Jahr · hoch** · `Sources/Model/Garage.swift:41-43`
Ablauf: Erstzulassung wie im Fahrzeugschein eintippen, „05.03.2016“ → gelesen als Mai **2003**; „01.12.2019“ → 2012. Folge: Golf VII mit Modelljahr 2016 „passt nicht“, Laufleistung falsch, das falsche Jahr geht an die KI. „15.03.2016“ und „2016-03“ ergeben still gar nichts.
Abnahme: Test mit TT.MM.JJJJ, JJJJ-MM, MM/JJ, MM/JJJJ.

**N2 Fahrgestellnummer: falscher Verdacht bei echten Autos · hoch** · `Sources/Model/Vin.swift:218-237`, `:146`, `:186`
Rot „passt nicht“ bei Modellfeld „Golf7“, „e-Golf“, „VW Golf“, „Audi A3“; bei Jetta V (1K), Passat CC (3C), S3 (8V), Ateca (5F); bei Marke Cupra (VSS), DS (VF7), Abarth (ZFA), Vauxhall (W0L). Außerdem fehlt **WVG** (Tiguan, Touran, Touareg) in der Tabelle: Ergebnis „Ein Auto.“, obwohl 5N, AD und 1T als Modelle hinterlegt sind. Ohne Erstzulassung wird ein Golf III von 1995 (S) als Modelljahr 2025 genannt. Zuordnung der Codes zu Modellen aus Fachwissen, vor dem Bau gegenprüfen.
Abnahme: Modell-Abweichung nur bei eindeutigem Widerspruch, sonst keine Aussage; Test je Beispiel; bei zwei möglichen Jahren beide nennen.

**N3 Falscher Rundgang öffnet sich · hoch** · `Sources/Views/GarageView.swift:134`, `Sources/Views/ReportView.swift:136`, `Sources/Views/RootView.swift:115`, `Sources/Model/Garage.swift:196`
a) Alle 12 fertig → in der Garage einen Punkt ohne Befund antippen → Zeile antippen: `startInspection` legt still einen **neuen** Rundgang an (ohne Abo Bezahlseite). Nach dem ersten Foto zeigt die Garage „1/12“, der fertige Bericht steht nur noch unter Berichte.
b) Alte Daten mit zwei Rundgängen je Auto (A 5/12, B 2/12): Bericht A → „Rundgang fortsetzen“ öffnet **B**, weil nur das Auto übergeben wird, nicht der Bericht. Ein Foto dort ersetzt Befunde in B.
Abnahme: Besichtigungs-ID übergeben; Test für a und b.

**N4 Warnleuchten: Fehlalarm und Widerspruch · hoch (KI ungeprüft)** · `Sources/Model/Inspection.swift:342`, `:224`, `Sources/Views/WalkView.swift:120`, `proxy/src/recipes/autolupe.ts:91`
Der Tipp verlangt „Zündung an“. Dann leuchten bei jedem gesunden Auto Airbag, ABS und Motor → Urteil „Erst klären, dann entscheiden“, ohne Möglichkeit, es abzuwählen. Zugleich sagt der Rundgang zur selben Station „Hier fällt nichts auf“ und die Karte „ohne Befund“.
Ebenso `StationResultView.swift:93-100`: Profil 1,2 mm ohne KI-Befund → „Hier fällt nichts auf“ über roter Skala.
Abnahme: Foto bei laufendem Motor verlangen oder nachfragen, „ist ausgegangen“ antippbar; Station, Karte und Bericht sagen dasselbe.

**N5 Vergleich hebt das gefährlichere Auto hervor · hoch** · `Sources/Model/Inspection.swift:362-372`
Auto A: 1 ernster Mangel (Urteil „Erst in die Werkstatt“) = 3 Punkte. Auto B: 4 Kratzer = 4 Punkte. **A wird hervorgehoben.** Warnleuchten, Tacho-Widerspruch und Profil unter 1,6 mm zählen gar nicht. Der Hinweis „keine Kaufempfehlung“ heilt das nicht.
Abnahme: Autos mit „Werkstatt“ oder „Erst klären“ gewinnen nie; Test.

**N6 Laufleistung und Tacho: Alltag gilt als verdächtig · mittel** · `Sources/Model/Inspection.swift:281`, `:387`, `proxy/src/recipes/autolupe.ts:107`
Unter 9.000 km im Jahr steht „auffällig wenig – Belege prüfen“. Laut eigener Quelle (`ZAHLEN.md:10`) fahren Benziner im Mittel nur etwa 9.555 km; ein 10 Jahre altes Auto mit 85.000 km ist normal. Zusätzlich soll die KI **jede** Abweichung vom Inserat als Befund melden, während die App bis 2.000 km oder 3 % duldet.
Abnahme: deutlich tiefere Grenze oder neutrale Worte; Toleranz auch in der KI-Anweisung.

**N7 Unklares Foto löscht Befunde und kostet Gratis-Versuche · hoch** · `Sources/Model/Garage.swift:233-257`
a) Motorraum mit ernstem Mangel → „Neues Foto“ → zu dunkel: alter Befund und alte Fotos weg, das Urteil springt von „Werkstatt“ auf „Noch zu wenig gesehen“. War es die einzige Station, verschwindet der Bericht ganz.
b) Zwei zu dunkle Fotos verbrauchen beide Gratis-Versuche der Station (`:248`, `:143`). Das dritte verlangt ein Abo; bei Motor, Innenraum oder Reifen gibt es dann nie ein Urteil. Versprochen ist „eine vollständige Besichtigung“ gratis.
Abnahme: unklar behält das alte Ergebnis und zählt nicht; Test für gut → unklar und dreimal unklar.

**N8 Sackgassen und fehlende Beispiel-Marke · mittel**
a) Nur ein Auto, „Auto verwerfen“ → Garage leer, Auswahl fehlt (`GarageView.swift:42`, `cars.count > 1`): nicht wiederherstellbar oder löschbar, solange kein zweites Auto angelegt ist.
b) Auto hat eine Nummer mit Tippfehler → in „Fahrgestellnummer prüfen“ berichtigen → speichern legt ein **zweites Auto** ohne Inseratsdaten an (`VinView.swift:262`); auch der Abgleich läuft gegen das Inserat des alten Autos.
c) Im Demo-Modus zeigt die Garage „Delle über dem Radlauf, 200–400 €“ beim eigenen Auto ohne „Beispiel“ (`GarageView.swift:129-150`), ebenso `WalkView.swift:115` („Hier fällt nichts auf“) und die Listen in `ReportsView.swift`.

## Kleinere Funde (niedrig)
- Datenschutz: „Löschen der App entfernt alles“ und die Liste, was nach „Alles löschen“ bleibt, stimmen nicht ganz: Die zufällige Gerätekennung liegt im Schlüsselbund (`Keychain.swift:43`) und wird nirgends gelöscht. Text ergänzen oder Kennung mitlöschen.
- Letzte offene Station „Überspringen“: Der Schirm bleibt stehen, erneutes Tippen tut nichts (`WalkView.swift:179`).
- Die Zeile „Rundgang fortsetzen“ bleibt auch für ein verworfenes Auto stehen (`Garage.swift:122`).

## Geprüft, kein Fund
- Alte Speicherdaten bleiben lesbar: neue Felder sind freiwillig, übrige unverändert (Quelltext; der Test bildet eine alte Datei nur nach).
- Vermittler abwärtsverträglich: Ältere App ignoriert `photo`, `spot_x`, `spot_y`; neue App kommt ohne sie aus. Alte Felder unverändert.
- Datenschutztexte sonst deckungsgleich mit Code: gesendete Angaben, 14 Tage Zwischenspeicher, `store: false` bei OpenAI, keine Protokollierung von Inhalten im Vermittler-Code, FIN/Preis/Ort nicht als eigene Felder gesendet.
- Rückfrage beim Löschen passt bis auf die Gerätekennung. Keine privaten iOS-Felder, keine Erinnerungen der App selbst. Kamera-Text in 8 Sprachen vorhanden (EN gelesen).
- **Am Gerät ungeprüft:** FIN-Scan, Teilen, Kamera-Verweigerung. **KI ungeprüft:** Befunde, Fundstelle, Warnleuchten. **Ohne Bild offen:** kein Netz, dunkel, große Schrift, lange Texte, Bezahlseite.

# 28.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Quelltext gelesen; Summen, Urteile, Datum, Fahrgestellnummer, Löschen, Neustart und PDF-Inhalt mit dem echten App-Code unter Linux nachgerechnet (Oberfläche, Fotos und Kern nur als Ersatz). Kein iPhone, kein Mac.

| Stand | Commit | Beleg |
|---|---|---|
| Letzter grüner Prüflauf bei GitHub | `f4181305464e304f0608038fd3bdd7e51c23d04f` (Lauf-Zweig, 22.12.) | Lauf 51105410477; Kern-Tests dort übersprungen |
| Letzter Stand mit grünen Tests laut Commit-Text | `64ba7ff76` (26.12., 02:56 UTC) | „104 Tests grün“, kein Lauf dazu bei GitHub |
| Heute geprüft | `02ac0cc43aa1185acf848bc95c4f87ac01b6b88f` (26.12., 13:59 UTC) | kein Prüflauf bei GitHub; seitdem 21 Dateien in App und Tests geändert; 107 Tests im Quelltext |

Pfade ohne Ordner liegen unter `Apps/Autolupe/Sources/` (`Model/` oder `Views/`).

**Urteil: noch nicht bestanden.** Kein schwerer Mangel, keine Hauptfunktion verloren, die Rechnungen stimmen. Aber acht mittlere Mängel (R1 bis R8). Die ersten drei betreffen Sicherheitsaussagen.

## 1. Alte Aufgaben N1 bis N8

| ID | Ergebnis | Beleg |
|---|---|---|
| N1 Datum | bestanden | Garage:57-95. 17 Schreibweisen nachgerechnet, auch 31.01., 29.02., „05032016“, „2016-03“; in Los Angeles, Berlin und Auckland gleich. Tests :728, :741 |
| N2 Fahrgestellnummer | bestanden | Vin:145-149, 298-324. 14 Beispiele aus der Aufgabe (Golf7, e-Golf, VW Golf, Audi A3, S3, Jetta, Passat CC, Ateca, Cupra, DS, Abarth, Vauxhall, WVG): kein falscher Verdacht. Golf III ohne Erstzulassung: „1995 oder 2025“. BMW-Inserat zu VW-Nummer: „passt nicht“ |
| N3 falscher Rundgang | bestanden | RootView:124, Garage:258-262. Tests :828, :843 |
| N4 Warnleuchten | **teilweise** | App in Ordnung: „Geht bei laufendem Motor aus“, Station, Karte und Bericht gleich (Test :858); Profil sehr niedrig ist rot. Die neue KI-Anweisung ist aber nicht auf dem Sammelzweig (R8), und „Motor aus“ fehlt im Bericht (R1) |
| N5 Vergleich | bestanden, Lücke R1 | Inspection:457-493. Werkstatt, Warnleuchte und Tacho-Widerspruch gewinnen nie. Tests :493, :517, :930 |
| N6 Laufleistung | bestanden | 5.000 bis 17.000 km im Jahr, Worte neutral; Abweichung vom Inserat in App und Anweisung gleich. Test :947 |
| N7 unklares Foto | bestanden | Garage:312-320, altes Ergebnis bleibt, kein Gratis-Versuch verbraucht. Tests :957, :977 |
| N8 Sackgassen, Beispiel | bestanden | Garage:165 (verworfenes Auto erreichbar), VinView `askOwner` (berichtigen oder neues Auto), StationText:14, 37, 53 (Beispiel überall benannt). Tests :993, :1009, :1025. Zum Beispiel selbst siehe R5 |
| Kleinere Funde | bestanden | Gerätekennung im Löschtext und Datenblatt; letzte Station überspringen führt weiter; verworfenes Auto ohne „fortsetzen“ |

## 2. Funktionen und Schwerpunkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Rundgang, Bericht, Garage, Vergleich, Checklisten, FIN, Profil | da | keine Funktion verloren. Ein „bestes Auto“ gibt es nicht mehr, dafür zwei messbare Hinweise ohne Kaufempfehlung |
| Summen | bestanden | 3.000 Zufallsfälle gegen eigene Rechnung: 0 Abweichungen. Rest K1, Doppelzählung R4 |
| Preise | bestanden | immer Spanne, „von der KI geschätzt“, „Werkstätten in Deutschland“; ohne Betrag keine Zahl |
| Reifen in Zahlen | bestanden | keine Millimeter aus dem Foto (Analysis:152-160, 185-200). 1/32 inch kommt nicht vor |
| km und Meilen | bestanden | 2.000 Werte hin und zurück ohne Abweichung |
| Löschen und Neustart | bestanden | Auto löschen entfernt seinen Bericht, Neustart zeigt denselben Stand, „Alles löschen“ leer |
| PDF | bestanden bis auf R1, R3 | ohne Fotos, offene Stationen genannt, „kein Gutachten“ im Fuß |
| Termine (HU, Reifenwechsel, Inspektion) | entfällt | gibt es nicht und wird nicht versprochen. „Hauptuntersuchung gültig“ ist ein Häkchen ohne Datum |
| Unfallspuren | bestanden | nie „unfallfrei“; „in Ordnung“ nur im Satz „zeigen erst Probefahrt und Werkstatt“ |
| Abgeschaltete Teile, leere Versprechen | keine gefunden | |
| Texte in 8 Sprachen | bestanden | `check_strings.py` „Übersetzungen OK“ |
| Tests der KI-Anweisung | bestanden | 15 von 15 zu autolupe |
| Tests abgeschwächt? | nein | 70 Tests damals, 107 heute; der ersetzte Test zum „besten“ Auto hat zwei Nachfolger. Ein Test überspringt sich, wenn Dateirechte nicht greifen (:1097) |

## 3. Neue Mängel

### R1, mittel: „Auf den Fotos nichts aufgefallen“, obwohl Warnleuchten oder Profil nie zu sehen waren
- **Häufigkeit:** oft. Viele fotografieren den Tacho bei ausgeschaltetem Motor oder die Reifen von der Seite.
- **Ablauf A:** Innenraum bei ausgeschaltetem Motor. Die Station sagt richtig „nachsehen“ mit Tipp. Das Urteil im Bericht und die Überschrift im PDF heißen trotzdem „Auf den Fotos nichts aufgefallen“, der Tipp fehlt in beiden. Im Vergleich bekommt dieses Auto „Leichteste Funde“ vor einem voll geprüften Auto mit einem Kratzer (nachgerechnet).
- **Ablauf B:** Reifenfoto zeigt nur die Felge, die Antwort nennt kein Profil. Station: „Hier fällt nichts auf.“, 12 Stellen ohne Fund, Urteil wie oben. Dass das Profil fehlt, steht im Bericht nirgends.
- **Ursache:** `Rules.verdict` (Inspection:430-438) und `eligible` (:457-465) kennen `retakeTip` nicht; bei Reifen wird der Tipp verworfen (Garage:333); `state` (:271-277) prüft nicht, ob ein Profil erkannt wurde.
- **Lösung:** Innenraum mit offenem Tipp und Reifen ohne erkanntes Profil gelten als „nachsehen“ und nicht als gesehen: Urteil „Noch zu wenig gesehen“, im Bericht und PDF ein Satz „Warnleuchten bei laufendem Motor nicht gesehen“ oder „Reifenprofil nicht zu erkennen“, kein Hinweis im Vergleich.
- **Test:** voller Rundgang mit Tipp im Innenraum und einer ohne Profil: nie `.unremarkable`, nie hervorgehoben, Satz im PDF. `testInteriorPhotoWithEngineOffIsNotAllClear` prüft heute nur die Station.

### R2, mittel: Rote Warnleuchte und kritische Bremse ohne „nicht fahren“
- **Häufigkeit:** selten bis gelegentlich, dann gefährlich: Die Probefahrt kommt nach dem Rundgang.
- **Ablauf:** Öldruck- und Bremsleuchte brennen bei laufendem Motor. Es steht da: „Erst klären, dann entscheiden“ und „Bleibt sie an, erst die Ursache klären“ (`result.warnings.hint`). Nichts sagt „Motor aus, nicht fahren“. Dasselbe bei „Bremsscheibe bis zur Grenze abgenutzt“: Urteil „Erst in die Werkstatt“, während die Checkliste „Kräftig bremsen“ empfiehlt. Gelbe und rote Leuchten sind gleich. Ein Tipp auf „Geht aus“ räumt zudem alle Leuchten zusammen weg (WarningLights, StationResultView:312-341).
- **Lösung:** Die Auswertung nennt je Leuchte die Farbe. Bei Rot sowie bei Öldruck, Bremse, Kühlmittel: „Rote Leuchte: Motor abstellen, nicht fahren“ an Station, Bericht und PDF. Bei kritischem Fund an Bremse oder Reifen: „Keine Probefahrt, bevor das geprüft ist“. Ist die Farbe unbekannt, beides erklären. „Geht aus“ je Leuchte.
- **Test:** Leuchte rot, Leuchte gelb, Farbe fehlt, Bremse kritisch; Satz in Station und PDF in 8 Sprachen.

### R3, mittel: „Das Reifenprofil sieht ausreichend aus“ ist eine Entwarnung aus einem Foto
- **Häufigkeit:** bei jedem Auto mit erkanntem Profil ab geschätzt 3,0 mm.
- **Ablauf:** Geschätzt 3,2 mm: Der Bericht sagt „sieht ausreichend aus“ (`tread.fine`, Inspection:344-348), die Station „Hier fällt nichts auf.“. In der App steht darunter, wie man misst; im geteilten PDF fehlt das (ReportView:486). Eine Schätzung aus dem Foto kann leicht einen Millimeter danebenliegen.
- **Winter:** Die App kennt nur 1,6 mm und 3 mm für Sommerreifen. Die eigene Quelle (`ZAHLEN.md`) nennt für Winterreifen 4 mm, die App nicht. In Österreich gilt ein Reifen unter 4 mm bei Winterverhältnissen rechtlich nicht als Winterreifen ([WKO](https://www.wko.at/transport/winterreifen-schneeketten-und-spikes-detailinformationen), [ÖAMTC](https://www.oeamtc.at/thema/reifen/winterreifenpflicht-in-oesterreich-74581857)). Vor dem Bau am Gesetzestext gegenprüfen.
- **Lösung:** kein „ausreichend“: „Kein niedriges Profil zu erkennen. Bitte nachmessen.“, auch im PDF. In `tread.how` ergänzen: „Winterreifen: mindestens 4 mm empfohlen, in Österreich im Winter vorgeschrieben“, Quelle in `ZAHLEN.md`.
- **Test:** kein Text der drei Stufen enthält „ausreichend“ oder „sufficient“; alle verlangen das Messen; PDF ebenso. `testTreadIsOnlyAnImpression` bleibt.

### R4, mittel: Derselbe Schaden an zwei Stationen zählt doppelt
- **Häufigkeit:** oft. Stoßfängerecke, Radlauf und Schweller sind von zwei Stationen aus zu sehen; die KI-Anweisung beschreibt genau diesen Fall („cracked bumper seen from the front right wing“).
- **Ablauf:** Riss im Stoßfänger, 500–900 €, auf den Fotos von Station 1 und 2. Nachgerechnet: Spielraum **1.000–1.800 €**, „2 Funde“, bei 10.000 € Angebot „danach 8.200–9.000 €“ statt 9.100–9.500 €. Der Käufer verhandelt mit einer falschen Zahl, der Vergleich nennt womöglich das falsche Auto am günstigsten.
- **Ursache:** `Rules.negotiation` (Inspection:381-398) addiert alles; `part` und `side` sind da, werden aber nur für die Zeichnung benutzt. Das eigene Beispiel vermeidet die Doppelzählung von Hand (DemoData, „Ihr Betrag steckt dort schon drin“).
- Milderung: „Stimmt nicht“ nimmt einen Fund heraus, das muss man aber merken.
- **Lösung:** Funde mit gleichem Bauteil, gleicher Seite und gleicher Art aus verschiedenen Stationen in der Summe nur einmal, mit dem höheren Betrag, und „auch an Station 2 zu sehen“. Fehlt Bauteil oder Seite, einen Hinweis zeigen statt still zu addieren.
- **Test:** dieser Riss an Station 1 und 2: 500–900 €; Kratzer und Riss an verschiedenen Teilen: weiter die Summe.

### R5, mittel: Ohne Adresse des KI-Dienstes zeigt die App Beispiele zum eigenen Foto
- **Häufigkeit:** nur in einem Bau ohne Adresse, dann bei jedem Foto.
- **Ablauf:** `AutolupeApp.services()` übergibt immer `demoResult` (AutolupeApp:21), also greift `AnalysisClient.isDemo`. Eigenes Foto vom Kotflügel: „Stoßfänger vorn rechts gerissen, 500–900 €“ mit Ring auf dem **eigenen** Bild. Eigenes Foto der Reifen: „Hier fällt nichts auf.“ und „Zu dieser Station gibt es kein Beispiel“. Der Bericht rechnet damit ein Urteil und einen Spielraum (nachgerechnet).
- Gut: Es steht „Beispiel“ dabei, und kein Gratis-Versuch wird verbraucht (Test :429).
- **Lösung:** `demoResult` nur bei Bildschirmfotos (`-shotScan`) übergeben, sonst `nil`; dann „Zurzeit nicht möglich, es wurde nichts verschickt“, die Station bleibt offen (wie Wohnidee).
- **Test:** ohne Adresse und ohne Schalter: Fehler „nicht eingerichtet“, kein Fund, Zähler 0.

### R6, mittel: Datenblatt sagt, Kennzeichen würden nicht übertragen, aber sie sind auf dem Foto
- **Häufigkeit:** bei fast jedem Rundgang (Front und Heck), meist das Kennzeichen eines fremden Halters.
- **Ablauf:** `docs/autolupe/privacy.html`: „Nicht übertragen werden Fahrgestellnummer, Preis, Ort und Kennzeichen-Angaben.“ Die Fotos gehen ungeschwärzt hinaus; `scanConfig` (Recipe) setzt kein Schwärzen. Ist die Nummer unten an der Scheibe lesbar, geht auch sie mit. Die Zustimmung sagt nur „werden nicht ausgewertet“, nicht „werden mitgeschickt“. Auch die englische Fassung nennt es nicht klar.
- **Lösung, mindestens:** Text in Zustimmung und Datenblatt: „Kennzeichen und Personen auf dem Foto werden mitgeschickt. Die KI ist angewiesen, sie nicht auszuwerten. Deck sie ab, wenn du das nicht möchtest.“ Besser: Kennzeichen vor dem Senden auf dem iPhone überdecken (Baustein `Redaction` im Kern, Suche nach Kennzeichen fehlt dort noch).
- **Test:** Text in 8 Sprachen; beim Überdecken ein Testbild mit Kennzeichen.

### R7, mittel: Angabe C617.1 fehlt in `Resources/PrivacyInfo.xcprivacy`
- Nutzer merken nichts, Apple kann das Hochladen ablehnen. Der Kern liest Dateizeiten (`AI/ResultCache.swift:40-41, 62-65`), in der Datei steht nur CA92.1.
- **Lösung:** `NSPrivacyAccessedAPICategoryFileTimestamp` mit C617.1 ergänzen. **Test:** Datei auf beide Gründe prüfen.

### R8, mittel, vor dem Hochladen Pflicht: Neue KI-Anweisung ist nicht auf dem Sammelzweig
- **Ablauf:** Der App-Zweig hat Fassung 5. Auf `claude/project-thread-hebc7k` (870de4ef400432dcd8a17221da86944d56ae6c23), von dort wird veröffentlicht, liegt Fassung 1. Diese meldet „lit“ statt „bei laufendem Motor“ (N4 kehrt zurück: gesunde Autos mit Airbag, ABS, Motor), verlangt Titel wie „only 3 mm“, kennt keine Fundstelle, kein Bauteil, keine Lackfarbe und keine Tacho-Toleranz. Welche Fassung gerade läuft, war nicht abrufbar.
- **Lösung:** Rezept auf den Sammelzweig, veröffentlichen, mit `ki-dienst-pruefen.yml` prüfen. Am besten gleich mit R2 (Farbe der Leuchte).
- **Test:** 15 Tests zu autolupe auch dort grün; Fassung im Dienst gleich der im App-Zweig.

### Klein
- **K1:** Die Hilfe sagt, mehr als 35 % des Angebotspreises nenne die App nie. Nach der Deckelung wird auf 50 € aufgerundet: 6.673 € ergibt 2.350 € statt höchstens 2.335 €. Bei gedeckelten Beträgen abrunden.
- **K2:** Nach „Angabe ergänzen“ werden alle Funde der Station ersetzt (Garage:325); ein „Stimmt nicht“ geht verloren, der Betrag zählt wieder.
- **K3:** Neuwagen: 2 Monate alt mit 3.000 km heißt „viel gefahren, Verschleiß einplanen“. Unter einem Jahr keine Aussage.
- **K4:** Betrag immer in Euro, auch bei britischer oder polnischer Einstellung. Steht im Feld, stört nur dort.
- **K5:** Datenblatt und Hilfe haben noch Platzhalter für Name, Anschrift und E-Mail (Inhaber).

## 4. Nicht prüfbar
- **Wartet auf Fotos:** alle Bildschirme des Standes `02ac0cc43`, dazu dunkel, große Schrift, lange Texte, Bezahlseite, kein Netz.
- **Am Gerät:** Kamera, FIN-Scan, Teilen, Kamera verweigert, gesperrtes iPhone.
- **KI ungeprüft:** ob sie Funde, Fundstelle, Bauteil, Leuchten und Motor aus richtig erkennt und wie oft sie doppelt meldet.
- Kern-Tests liefen im letzten GitHub-Lauf nicht mit.

# 28.12., Funktion nach Lauf 1

Frischer Blick auf den Bau-Lauf 1, nichts gebaut. Geprüft: `46951090470181b5304c7a5cc5f8a5c4c58593d5` gegen `02ac0cc43aa1185acf848bc95c4f87ac01b6b88f`. Der App-Stand im Prüfzweig (`afe50f0ec`) ist derselbe. Rechenteile, Urteile, Speichern und PDF-Inhalt mit dem echten App-Code unter Linux nachgerechnet; Ansichten nur gelesen. Mein Übersetzer hat die Ansichten nicht gesehen.

**Urteil: noch nicht bestanden.** R1 bis R7 sind im Kern behoben, keine Funktion ist verloren, kein schwerer Mangel. Zwei neue mittlere Mängel (L1, L2) entstehen durch die neuen Regeln. R8 bleibt Pflicht vor dem Hochladen.

## 1. Alte Mängel

| Nr. | Ergebnis | Beleg |
|---|---|---|
| R1 nicht geprüft | behoben, Folge L2 | Motor aus, Profil unsichtbar oder nur eine Achse: nie mehr „nichts aufgefallen“, Satz „Nicht geprüft“ im Bericht und PDF. Motor aus gegen Auto mit Kratzer: keines wird hervorgehoben |
| R2 nicht weiterfahren | behoben, Folge L1 | Eigene Liste, siehe unten. Bremse kritisch stoppt auch bei unsicherer KI. „Geht aus“ gilt je Leuchte, auch nach Neustart |
| R3 Profil | behoben | kein „ausreichend“ mehr, alle Sprachen „nur geschätzt, nachmessen“, auch im PDF. Keine Zahl je Land, dafür „hängt von Land und Jahreszeit ab“: richtig, weil die Gesetzestexte nicht gelesen werden konnten |
| R4 doppelt gezählt | behoben | Riss an Station 1 und 2: 500–900 € statt 1.000–1.800 € |
| R5 ohne KI-Adresse | behoben, nur gelesen | AutolupeApp:21, WalkView `open`: Meldung statt Kamera; Beispiel nur mit `-shotScan` |
| R6 Kennzeichen | behoben | siehe Abschnitt 3 |
| R7 C617.1 | behoben | steht in `PrivacyInfo.xcprivacy`, dazu Geräte-ID |
| R8 KI-Anweisung | **offen** | Fassung 5 nur im App-Zweig. Vor dem Hochladen auf den Sammelzweig und veröffentlichen |
| K1 35 % | teilweise | gedeckelte Beträge stimmen; liegt die Summe knapp unter der Grenze, wird weiter darüber gerundet: 6.848 € Angebot, Summe 2.380 €, Grenze 2.396 €, Anzeige 2.400 €. In 4.000 Fällen 6-mal. Klein |
| K2 „Stimmt nicht“ | behoben | bleibt nach „Angabe ergänzen“, auch für den Zwilling von der Nachbarstation |
| K3 Neuwagen | behoben | unter 365 Tagen keine Aussage, ab 366 Tagen Spanne |
| K4, K5 | unverändert | Euro bewusst; Platzhalter füllt der Inhaber |

## 2. „Nicht weiterfahren“: eigene Liste
131 Namen in acht Sprachen, geschrieben, bevor ich die Umsetzung gelesen habe (64 gefährlich, 67 harmlos).
- **Gefährliches ohne Warnung: 0 von 64.** Öldruck, Bremse, Bremsflüssigkeit, Kühlmittel, Überhitzung, Batterie, Lichtmaschine, STOP und „rot“ stoppen immer.
- **Harmloses mit Stopp: 19 von 67.** 9-mal die Handbremse, 4-mal Ölwechsel oder Ölstand, 6 seltene (Außentemperatur, Abgastemperatur, Bremslicht-Birne, „Stop-start system“, „kein roter Alarm“). Siehe L1.
- Funde: „Bremsbeläge fast weg“ mit Stufe „deutlich“ stoppt nicht, das Urteil nennt keine Werkstatt. Die KI-Anweisung stuft Bremsen an der Grenze als „critical“ ein, dann stoppt es. Klein (K6).

## 3. Schwärzen
- **Nur das geschwärzte Bild geht hinaus:** Der Kern gibt die geschwärzten Fotos an `start` weiter (ScanFlow, Schritt `.redact`); Versand, Ergebnis, Speicherung und „Angabe ergänzen“ benutzen dieselben Bilder. Kein zweiter Weg gefunden.
- **Ablauf:** je Foto ein weiterer Tipp, bei vier Fotos also vier. Der Kern sucht vorher in jedem Foto nach Text, obwohl die App keine Suchwörter vorgibt; so lange ist „Weiter“ gesperrt. Dauer am Gerät nicht gemessen. Abschaltbar im Profil. Klein (K7), Lösung im Kern: ohne Suchwörter nicht suchen.
- **Texte:** Datenblatt DE und EN sowie Store-Texte stimmen. Die Zustimmung sagt allgemein „Vor dem Senden kannst du sie schwärzen“. Das gilt nicht bei Motorraum, Innenraum und Reifen und nicht, wenn es im Profil aus ist. Im Motorraum steht oft die Fahrgestellnummer. Klein (K8): „an den Außenstationen“ ergänzen.

## 4. Derselbe Schaden: Summen
- 4.000 Zufallsfälle mit 1 bis 6 echten Schäden, je von 1 bis 3 Stationen gesehen: Summe 0-mal falsch, Reihenfolge ohne Einfluss.
- Links und rechts, Bremse und Reifen am selben Rad, zwei Funde derselben Station: bleiben getrennt.
- Kratzer und Delle an derselben Tür, Seite unbekannt, Bauteil unbekannt an Nachbarstationen: Die App fragt und zählt bis dahin einmal.
- Zwei **echte** Dellen an derselben Tür aus zwei Stationen werden ohne Frage zusammengelegt (150–250 und 200–300 ergibt 200–300 €). Es steht aber im Bericht und PDF „zählen als ein Schaden“, mit „Getrennt zählen“. Vertretbar.
- Nennt die KI beim zweiten Foto ein anderes Bauteil (Kotflügel statt Stoßfänger), zählt derselbe Riss doppelt, ohne Frage. Die Anweisung Fassung 5 verlangt das richtige Bauteil. Klein (K9).

## 5. Neue Mängel

### L1, mittel: Angezogene Handbremse und fälliger Ölwechsel heißen „Nicht fahren, erst in die Werkstatt“
- **Häufigkeit:** oft zu erwarten. Die App verlangt das Tachofoto bei laufendem Motor, also im Stand, meist mit angezogener Handbremse. Dann leuchtet die Bremsleuchte bei jedem gesunden Auto. Die KI-Anweisung schließt sie nicht aus. „Ölwechsel fällig“ steht bei vielen Gebrauchten in der Anzeige.
- **Ablauf:** KI nennt „Handbremse“. Urteil und PDF-Überschrift: „Nicht fahren, erst in die Werkstatt“, dann „Rote Warnleuchte: Handbremse. Sicher anhalten, Motor aus …“. Erst danach die Frage, ob die Handbremse angezogen ist. Der einzige Knopf heißt „Geht bei laufendem Motor aus“; das passt nicht, und danach steht „Ging bei laufendem Motor aus: Handbremse“. Bei „Ölwechsel fällig“ steht „Rote Warnleuchte“ ganz ohne Einschränkung.
- **Schaden:** falsche Aussage über ein gesundes Auto, auch im geteilten PDF. Wer das zweimal sieht, glaubt der echten Warnung nicht mehr.
- **Ursache:** `WarningLamp.brake` und `oil` (Safety.swift) kennen keine Ausnahme.
- **Lösung:** Ausdrücklich Handbremse, Feststellbremse, Parkbremse in acht Sprachen: eigene Stufe „Handbremse lösen. Geht sie nicht aus, nicht fahren.“, Urteil „Erst klären“. Beim bloßen „Bremse“ bleibt der Stopp, dazu ein Knopf „War nur die Handbremse“. Ölwechsel, Ölservice, Vidange, Oil change: gelb. Ölstand: „Motor aus, Öl prüfen“ ist vertretbar. In der KI-Anweisung ergänzen: angezogene Feststellbremse nicht melden.
- **Test:** die 9 Handbremsen- und 3 Ölwechsel-Namen ohne „Nicht fahren“; „Bremse“, „Bremssystem“, „Bremsflüssigkeit“, „Öldruck“ weiter mit.

### L2, mittel: Reifen vorn und hinten nacheinander fotografiert: Das erste Ergebnis geht verloren, auch die Warnung
- **Häufigkeit:** oft. Ein Foto zeigt fast immer nur eine Achse. Die Zusatzfotos heißen „näher ran“, „anderer Winkel“, „Detail“; nirgends steht dort „jetzt hinten“.
- **Ablauf (nachgerechnet):** Vorderreifen, geschätzt 1,2 mm: „sieht sehr niedrig aus: nachmessen. Reifenprofil hinten nicht geprüft.“ Der Nutzer folgt dem Hinweis und fotografiert hinten. Jetzt steht da „Reifenprofil **vorn** nicht geprüft“, die Warnung zu den Vorderreifen ist weg. Im Kreis geht es so weiter.
- **Folge:** Der ganze Bericht bleibt bei „Noch zu wenig gesehen“, auch mit 12 fertigen Stationen und einem Riss für 500–900 €. Selbst messen hilft nicht, denn man kann es nicht eintragen.
- **Ursache:** `apply` (Garage) überschreibt beide Achsen, auch wenn die neue Auswertung nur eine nennt. Das war schon vorher so, aber erst jetzt schickt die App den Nutzer dorthin und macht das Urteil davon abhängig.
- **Lösung:** Nennt die neue Auswertung nur eine Achse, bleiben Wert, Fotos und Funde der anderen Achse stehen. Zusatzfoto bei den Reifen „Jetzt die Hinterreifen“. Knopf „Nachgemessen“ als Abschluss der Lücke.
- **Test:** vorn 1,2 mm, dann nur hinten 6 mm: Warnung vorn bleibt, keine Lücke. Umgekehrt ebenso.

## 6. Tests, Sprachen, Prüflauf
- **Angepasste alte Tests: berechtigt.** Der Muster-Rundgang hat jetzt gelesenen Tacho und gesehenes Profil; ohne sie wäre die alte Erwartung falsch. „Nicht geprüft“ statt „nachsehen“ ist die strengere, richtige Aussage. Kein alter Test entfernt: 107 alte, 24 neue.
- Die neuen Texte habe ich in acht Sprachen gelesen: Sicherheitssätze vollständig, keine Entwarnung. Keine Fachübersetzung.
- **Ansichten gelesen:** keine Typfehler gefunden, `StationState.unchecked` ist in den geänderten Ansichten behandelt.
- **Lauf 52206329610:** beim Abschluss dieser Prüfung noch nicht fertig. „Übersetzungen und Proxy“ grün; „App bauen (Autolupe)“ wartet seit 02:04 UTC auf einen freien Rechner, Kern-Tests übersprungen. **Bau und App-Tests dieses Standes sind also unbelegt** und müssen vor der Freigabe nachgesehen werden.

## 7. Nicht prüfbar
- **Wartet auf Fotos (Lauf 52206346608):** Stopp-Fläche, „Nicht geprüft“, „Derselbe Schaden?“, dunkel, große Schrift, Polnisch. Nicht im Fotosatz: Schwärzen, „Auswertung gerade nicht möglich“.
- **Am Gerät:** Schwärzen mit vier Fotos (Dauer, Genauigkeit mit dem Finger), Kamera, FIN-Scan, Teilen.
- **KI:** wie sie Leuchten wirklich nennt, ob sie die Handbremse meldet, wie oft sie nur eine Achse nennt.

# 28.12., Funktion nach Lauf 2

Kurze Nachprüfung, nichts gebaut. Geprüft: `8d53eef0fd05c60bfce85d1510d5c74ca1ae9381` gegen `46951090470181b5304c7a5cc5f8a5c4c58593d5`; der App-Stand im Prüfzweig (`a8b4a1539`) ist derselbe. Rechenteile, Speichern, Urteile und PDF-Inhalt mit dem echten App-Code unter Linux nachgerechnet, Ansichten nur gelesen.

**Urteil: noch nicht bestanden, knapp.** L1 und L2 sind für ihre Fälle behoben. Ein neuer mittlerer Mangel (M1) aus der Handbremsen-Frage. Dazu zwei kleine Lücken bei echten Warnungen (M2, M3), die in derselben Datei liegen und mitbehoben werden sollten. R8 (KI-Anweisung) bleibt Pflicht vor dem Hochladen.

## 1. Alte Punkte

| Nr. | Ergebnis | Beleg |
|---|---|---|
| L1 Handbremse, Service | behoben, Folge M1 | „Handbremse“: Urteil „Erst klären“, Frage vor dem Urteil. Ölwechsel und Ölstand kein Stopp |
| L2 Reifen nacheinander | behoben | vorn 1,2 mm, dann nur hinten 6 mm: Warnung vorn bleibt, keine Lücke. „Vorn nachgemessen“ schließt sie. Kritische Bremse bleibt nach einem weiteren Foto Stopp |
| K1 35 % | behoben | 0-mal über der Grenze in rund 3.000 Zufallsfällen mit Preis |
| K6 deutlicher Bremsverschleiß | behoben | „Erst in die Werkstatt“ |
| K7 Textsuche vor dem Schwärzen | offen | liegt im Kern, klein |
| K8 Zustimmung | behoben | nennt Motorraum, Innenraum, Reifen und den Schalter im Profil, acht Sprachen |
| K9 zwei Bauteile, ein Riss | behoben | App fragt. 6.000 Zufallsfälle: ohne Frage 0 falsch, nach richtiger Antwort 0 falsch, Reihenfolge ohne Einfluss |

## 2. Echte Bremswarnung
- **„Bremse“ ohne Zusatz, Frage nicht beantwortet:** bleibt Stopp, Urteil und PDF „Nicht fahren, erst in die Werkstatt“, mit Hinweis zur Handbremse. Die Frage ist kein Fenster, sie lässt sich nicht wegwischen.
- **„Handbremse“, nicht beantwortet:** kein Stopp, aber Urteil „Erst klären“, und in Bericht und PDF steht „Handbremse lösen. Geht die Leuchte nicht aus, nicht fahren.“ Richtig so.
- **„Ja, leuchtet weiter“:** Stopp in Bericht und PDF, auch nach einem weiteren Foto ohne die Leuchte. Nennt die KI sie dort anders („Parkbremse“), fragt die App noch einmal. Klein.
- „Bremsflüssigkeit“ und „Öldruck“: Stopp ohne Frage.

## 3. Neue Liste
50 neue Namen in acht Sprachen, geschrieben, bevor ich die Umsetzung gelesen habe (26 gefährlich, 24 harmlos): 47 wie erwartet. Die alte Liste: 131 von 131.
- Gefährlich ohne Stopp: „Nível do óleo dos travões“ (siehe M3) und „Bremse (Handbremse gelöst)“: Hier fragt die App nach der Handbremse, statt zu stoppen. Vertretbar.
- Harmlos mit Stopp: „Entretien huile“. Klein.

## 4. Neue Mängel

### M1, mittel: Verschlissene Bremsbeläge oder eine defekte Bremslicht-Birne werden zur „roten Warnleuchte, nicht weiterfahren“
- **Häufigkeit:** gelegentlich bis oft. Die Belag-Anzeige ist bei Gebrauchten üblich, sie ist meist gelb.
- **Ablauf (nachgerechnet):** KI nennt „Bremsbelagverschleiß“. Die App stuft richtig gelb ein, fragt aber trotzdem: „Leuchtet das auch während der Fahrt oder bei gelöster Handbremse?“ Diese Leuchte brennt immer weiter, die ehrliche Antwort ist „Ja“. Danach steht in Bericht und PDF: „Nicht fahren, erst in die Werkstatt. **Rote Warnleuchte: Bremsbelagverschleiß.** Sicher anhalten, Motor aus …“. In allen acht Sprachen, ebenso bei „Bremslicht defekt“.
- **Schaden:** falsche Aussage, auch im geteilten PDF; die andere Antwort („geht beim Lösen aus“) wäre gelogen und löscht den Hinweis.
- **Ursache:** `WarningLamp.isLitByHandbrake` (Safety.swift) prüft nur, ob „Brems…“ vorkommt, nicht die Stufe.
- **Lösung:** nur fragen, wenn die Stufe `.ask` oder `.stop` ist.
- **Test:** acht Belag-Namen und zwei Birnen-Namen: keine Frage, kein Stopp. „Bremse“, „Bremssystem“, „Handbremse“: Frage.

### Klein, bitte im selben Lauf mitnehmen
- **M2: Rote Warnung wird durch eine harmlose mit ähnlichem Namen ersetzt.** Foto 1 „Öldruck“ (Stopp), Foto 2 nennt nur „Ölwechsel fällig“: Der Stopp ist weg, ohne Antwort des Nutzers. Ebenso „Bremsflüssigkeit“ dann „Bremsbelagverschleiß“ oder „Handbremse“, „Batterie“ dann „Schlüsselbatterie“. Selten, aber gegen die eigene Regel „rote Leuchten bleiben“. Ursache: `isSame` vergleicht nur das Thema. Lösung: Als dieselbe Leuchte gilt nur eine mit mindestens gleicher Stufe. Test: diese vier Paare.
- **M3: „Nível do óleo dos travões“** (portugiesisch für den Stand der Bremsflüssigkeit) gilt als Motorölstand: gelb, „Ölstand messen“. Lösung: Ausnahme für Öl nur, wenn kein Bremswort vorkommt.
- **M4:** Eine einzige fertige Station mit einem deutlichen Fund ergibt jetzt „Erst nachfragen, dann verhandeln“; 11 offene Stationen stehen erst weiter unten. Vorher hieß es „Noch zu wenig gesehen“. Besser: das neue Urteil erst ab 9 fertigen Stationen.
- **M5:** „Bremse (Handbremse oder Bremsflüssigkeit)“ bekommt keine Frage, nur den Knopf „Geht bei laufendem Motor aus“. Der Satz „Geht die Leuchte nicht aus, nicht fahren“ steht aber da.

## 5. Tests, Sprachen, Prüflauf
- **Geänderte Tests: berechtigt.** „Handbremse“ aus der Stopp-Liste genommen (gewollt); der Zufallstest lässt nur Fälle aus, nach denen die App jetzt fragt. Diese Fälle habe ich mit Antwort nachgerechnet: richtig. Ein dritter Test benutzt nur ein echtes Bild statt eines leeren; das fehlt im Bericht des Bauers, ändert aber keine Aussage. 107 alte und 35 aus den Prüfläufen, keiner entfernt.
- Der neue Listentest prüft die Stufe der Leuchten, nicht die Frage danach. Deshalb fiel M1 nicht auf.
- `check_strings.py`: Übersetzungen OK. Neue Texte in acht Sprachen gelesen, Sinn stimmt überein.
- **Ansichten gelesen:** keine Typfehler gefunden.
- **Lauf 52210724002:** beim Abschluss nicht fertig. „Übersetzungen und Proxy“ grün, „App bauen (Autolupe)“ in der Warteschlange. Der Lauf zu Bau 1 (52206329610) wurde abgebrochen. **Die Oberfläche aus Lauf 1 und 2 ist damit noch nirgends übersetzt, die App-Tests sind unbelegt.**

## 6. Nicht prüfbar
Fotos (Lauf 52210722935, nicht angesehen), Schwärzen und Kamera am Gerät, wie die KI Leuchten wirklich nennt.

# 28.12., Funktion nach Lauf 3

Kurze Nachprüfung, nichts gebaut. Geprüft: `84530d2ee7379adb101d4643af079cc43508aebf` gegen `8d53eef0fd05c60bfce85d1510d5c74ca1ae9381`; der App-Stand im Prüfzweig (`b691515ea`) ist derselbe. Mit dem echten App-Code unter Linux nachgerechnet, Ansichten nur gelesen.

**Urteil: noch nicht bestanden, sehr knapp.** M1 bis M5 sind für die gemeldeten Fälle behoben. Ein neuer mittlerer Mangel (F1) kommt aus der neuen Farbe. Er lässt sich mit einer Ergänzung einer Wortliste beheben.

## 1. M1 bis M5

| Nr. | Ergebnis | Beleg |
|---|---|---|
| M1 Belag, Bremslicht | behoben, Rest K10 | keine Frage und kein Stopp bei den gemeldeten Namen |
| M2 Stopp ersetzt | behoben | Öldruck/Ölwechsel, Bremsflüssigkeit/Belag, Bremsflüssigkeit/Handbremse, Batterie/Schlüsselbatterie, Kühlmittel/Außentemperatur: Der Stopp bleibt, auch wenn die zweite Leuchte als geklärt gilt |
| M3 „óleo dos travões“ | behoben | Stopp ohne Frage |
| M4 eine Station | behoben | unter 9 fertigen Stationen wieder „Noch zu wenig gesehen“ |
| M5 zwei Gründe | behoben | Stopp mit passender Frage |

## 2. Farbe der Leuchte (KI-Anweisung Fassung 6)
- **Gelb statt Rot gelesen:** ändert bei keinem der 211 Namen aus meinen drei Listen den Stopp. Eine Lücke bleibt bei Namen, die die App nicht kennt, zum Beispiel „Lenkung“: Ohne Farbe steht dort „Leuchtet sie rot: anhalten, Motor aus“. Liest die KI fälschlich Gelb, entfällt dieser Satz. Klein (K11).
- **Rot hebt Harmloses auf Stopp:** ja, siehe F1. Richtig ausgenommen sind Airbag, Gurt, Tür, Schlüssel, Birne, Service und Handbremse.
- **Alte und neue App:** vertragen sich. Fassung 6 schickt die Namen wie bisher und die Farben als eigene Liste; ältere Apps lesen nur die Namen. Neue App mit älterer Fassung: ohne Farbe, wie bisher. Passt die Zahl der Farben nicht, gilt keine. 17 von 17 Proxy-Tests grün. Kein echter KI-Aufruf.

## 3. Neue Liste
30 neue Namen, geschrieben, bevor ich die Umsetzung gelesen habe (16 gefährlich, 14 harmlos), jeder mit jeder Antwort.
- **Gefährlich: 16 von 16 Stopp.** „Ja, leuchtet weiter“ hält den Stopp, „geht aus“ nimmt ihn weg, „leuchtet doch weiter“ bringt ihn zurück.
- **Harmlos: 5 von 14 mit Stopp** (K10). Die alten Listen: 131 von 131 und 50 von 50.

## 4. Neue Mängel

### F1, mittel: Offene Motorhaube oder Heckklappe heißt „Nicht fahren, erst in die Werkstatt“
- **Häufigkeit:** gelegentlich. Beim Rundgang kommt der Innenraum direkt nach dem Motorraum: Motor an, Haube oft noch offen. Viele Autos zeigen eine offene Haube oder Klappe rot an.
- **Ablauf (nachgerechnet):** KI nennt „Motorhaube offen“, rot. Urteil und PDF: „Nicht fahren, erst in die Werkstatt. Rote Warnleuchte: Motorhaube offen. Sicher anhalten, Motor aus … Erst muss eine Werkstatt oder der Pannendienst nachsehen.“ Einziger Knopf: „Geht bei laufendem Motor aus“. Ebenso Kofferraum, Heckklappe, bonnet, boot, trunk, hood, coffre, capot, maletero, bagagliaio, cofano, mala, kofferbak, maska, bagażnik (16 von 16 geprüften Namen). Vor Lauf 3 stand dort „Erst klären“.
- Dasselbe bei Wegfahrsperre und Abstandswarnung, dort seltener.
- **Ursache:** `harmlessRed` (Safety.swift) kennt Türen, aber keine Haube und keine Klappe.
- **Lösung:** Haube, Klappe, Kofferraum in acht Sprachen wie „Tür“ behandeln, dazu Wegfahrsperre und Abstandswarnung. Hinweis „Schließen und noch einmal nachsehen“. In der KI-Anweisung: offene Türen, Haube und Klappe sowie die angezogene Handbremse nicht als Warnleuchte melden.
- **Test:** die 16 Namen mit Rot: kein Stopp. „Lenkung“, „Öldruck“ mit Rot: weiter Stopp.

### Klein
- **K10:** Seltenere Namen für Belag und Bremslicht sind noch Stopp mit Handbremsen-Frage: „Bremsscheiben und Beläge verschlissen“, „Brake lining worn“, „Garnitures de frein usées“, „Forros de freno gastados“, „Bremsleuchte links ausgefallen“. Vorsichtige Richtung.
- **K11:** Bei unbekannten Namen auch mit Gelb den Satz für beide Farben zeigen.
- **Empfehlung statt weiterer Wortlisten:** Die KI soll je Leuchte zusätzlich eine feste Kennung nennen (Öldruck, Bremse, Handbremse, Belag, Kühlmittel, Batterie, Tür oder Klappe, Service, andere). Der Name dient dann nur der Anzeige, die Wortliste bleibt als Rückfall. Sonst findet jede neue Liste neue Lücken. Kein Muss für diese Freigabe.

## 5. Tests, Sprachen, Prüflauf
- **Geänderter Test: berechtigt.** Der Reifen-Test erwartet mit einer fertigen Station wieder „Noch zu wenig gesehen“ (Folge von M4); die Reifenwarnung wird weiter geprüft. 107 alte und 41 aus den Prüfläufen, keiner entfernt.
- Der Farbtest prüft „Tür offen“ mit Rot, aber keine Haube oder Klappe.
- `check_strings.py`: Übersetzungen OK. Ansichten gelesen: keine Typfehler gefunden.
- **Lauf 52212038424:** beim Abschluss (02:49 UTC) nicht fertig. „Übersetzungen und Proxy“ grün, „App bauen (Autolupe)“ in der Warteschlange. **Die Oberfläche aus Lauf 1 bis 3 ist noch nirgends übersetzt, die App-Tests sind unbelegt.**
- **Vor dem Hochladen Pflicht:** Fassung 6 auf den Sammelzweig bringen und veröffentlichen.

## 6. Nicht prüfbar
Fotos (Lauf 52212037098, nicht angesehen), Gerät, wie zuverlässig die KI Namen und Farbe der Leuchten liest.

---

# 28.12., Funktion nach Lauf 4

Geprüft: Commit `cd7fbf244d70a99a60724c7fcd4d43ff2552c30a` gegen `84530d2ee7379adb101d4643af079cc43508aebf`. Quelltext gelesen, Logik unter Linux übersetzt und durchgerechnet. Oberfläche nur gelesen. Kein echter KI-Aufruf.

**Urteil:** F1, K10 und K11 sind behoben, die Kennung arbeitet wie beschrieben. Kein schwerer Mangel. **Ein mittlerer Mangel (G1, Gurtleuchte)**; er ist älter als Lauf 4 und mir vorher entgangen. Drei kleine.

## 1. Alte Punkte
| Nr. | Ergebnis | Beleg |
|---|---|---|
| F1 | **bestanden** | 17 Namen (16 Hauben- und Klappennamen, „Tür offen“) mal Kennung Tür/sonstige/unklar mal 3 Farben: 153 von 153 ohne Stopp, ohne Frage, ohne Leuchte im Bericht. „Motorhaube offen“ mit Kennung Bremse oder Öldruck: Handbuch-Frage |
| K10 | **bestanden** | Alle fünf Namen ohne Stopp, auch ohne Kennung |
| K11 | **bestanden** | „Lenkung“ mit Gelb oder ohne Farbe: weiter der Satz für beide Farben (Kennung „sonstige“ oder unklar) |
| Alte Listen | **bestanden** | 211 von 211 wie erwartet, ohne Kennung |

## 2. Kennung gegen Name und Farbe
- **Gefährlicher Name:** 106 Namen mal 16 Kennungen mal 3 Farben = 5.088 Fälle. Immer Stopp oder Frage, **0 Lücken**.
- **Harmloser Name, gefährliche Kennung** (Öldruck, Bremse, Kühlmittel, Batterie): 1.560 Fälle, **0 Lücken**.
- **Antworten:** 6.008 Fälle mit Rot und ohne Farbe. „Ja“ oder „Nicht weiterfahren“ führt immer zum Stopp und übersteht ein leeres zweites Foto; „geht aus“ nimmt ihn weg; „leuchtet doch weiter“ bringt Stopp oder Frage zurück. 0 Fehler.
- **Zweites Foto:** 14.208 Paare (8 ernste Leuchten, dann Auswahl an Namen mal alle Kennungen und Farben). Keine Gefahr wurde kleiner.
- **Eine Lücke außerhalb dieser Paare:** gleicher Name zweimal in einer Antwort, siehe G2.
- **19 eigene neue Gefahr-Namen:** 18 ohne Lücke. „Motor zu heiß“ gilt ohne Kennung als gewöhnliche Motorleuchte; mit Kennung Kühlmittel fragt die App, mit Rot stoppt sie.
- **Harmloses:** Airbag, Service, Schlüssel, Wegfahrsperre und Tür bleiben auch rot ruhig. Reifendruck, Tempomat oder Spurassistent fragen nur nach, wenn die KI Rot liest; das ist selten und vertretbar. Ausnahme: Gurt, siehe G1.

## 3. „Lenkung“ in Rot
**Einstufung: Der Satz reicht, kein Sperrgrund.** Urteil „Erst klären, dann entscheiden“, dazu an Station, Garage und im PDF: „Erst klären: Lenkung. Anhalten und die Leuchte im Handbuch nachsehen, bevor du weiterfährst.“ Das ist eine klare Anweisung, nicht weiterzufahren, und sie bleibt bis zur Antwort. „Nicht weiterfahren“ ergibt den vollen Stopp.

Schwächer als vorher ist es trotzdem:
- Auf der Checkliste zur Probefahrt steht dazu nichts (G3).
- Ohne Handbuch im Auto fehlt der Satz, was dann gilt.
- „Weiterfahren erlaubt“ lässt nur eine gewöhnliche Leuchte zurück.

**Empfehlung:** eigene Kennung für die Lenkung, Rot = Stopp, Gelb = klären. Eine rote Lenkungsleuchte ist keine unbekannte Leuchte. Das weicht vom Auftrag „erst klären“ ab und ist deshalb zu entscheiden, kein Mangel des Bauers.

## 4. Mängel

### G1, mittel: Die Gurtleuchte wird als ungeklärte Warnung behandelt (alt, nicht aus Lauf 4)
- **Häufigkeit:** oft. Für das Foto läuft der Motor, der Käufer sitzt meist nicht angeschnallt, die Gurtleuchte ist rot. Die KI-Anweisung nimmt sie nicht aus, und unter den 16 Kennungen fehlt sie.
- **Ablauf (nachgerechnet):** „Gurt“, rot: „Erst klären, dann entscheiden“, „Warnleuchte an: Gurt“, „Bei laufendem Motor muss sie ausgehen. Bleibt sie an, erst die Ursache klären.“ Das ist falsch, sie geht beim Anschnallen aus. Einziger Knopf: „Geht bei laufendem Motor aus“. Die Leuchte steht auch im PDF.
- **Auf Portugiesisch schlimmer:** „Cinto de segurança“ steht nicht in der Wortliste. Rot: „Anhalten und die Leuchte im Handbuch nachsehen“. Ebenso „Fasten belt“ und „Anschnallen“.
- **Lösung:** Kennung `seat_belt` in Anweisung und App, behandelt wie die offene Tür: „Anschnallen, dann geht sie aus. Kein Mangel.“ Zählt nicht im Urteil und nicht im PDF. Wortliste um „cinto“, „fasten belt“, „anschnall“ ergänzen.
- **Test:** Gurtnamen in acht Sprachen, mit und ohne Kennung, rot: kein Stopp, keine Frage, Urteil unverändert, nicht im PDF.

### Klein
- **G2: Zwei Leuchten mit gleichem Namen verlieren ihre Kennung.** „Warnleuchte“ (gelb, Motor) und „Warnleuchte“ (Farbe unklar, Öldruck): kein Stopp, keine Frage, nur der Satz für beide Farben. Mit Rot bleibt die Handbuch-Frage. Selten. Ursache: `lightKinds` in `Analysis.swift` verwirft beide. Lösung: die ernstere Kennung behalten. `testKindsComeFromTheAnswer` schreibt das jetzige Verhalten fest und muss mit geändert werden.
- **G3: Offene Handbuch-Frage fehlt auf der Checkliste zur Probefahrt.** `ChecklistsView.swift` zeigt nur Stopps. Vor Lauf 4 stand dort bei „Lenkung“ in Rot der Stopp. Lösung: offene Fragen dort ebenfalls zeigen, mit „Bis dahin keine Probefahrt. Ohne Handbuch: nicht fahren.“ Test: „Lenkung“ rot, unbeantwortet: Hinweis auf der Liste. Klein, weil rote unbekannte Leuchten selten sind und der Satz an drei anderen Stellen steht; vor dem Einreichen trotzdem mitnehmen.
- **G4: Harmlose Kennung bei unbekanntem Namen in Rot beruhigt ganz.** „Servolenkung: Service nötig“, rot, Kennung Service: „Das erinnert an die Wartung“, Knopf „Ist geklärt“. Braucht eine ungenaue KI-Antwort. Mit eigener Kennung für die Lenkung erledigt.

## 5. Alte und neue Fassungen
- **Neue App, alte Antwort** (nur Namen, oder Namen und Farben): lesbar, Name und Farbe entscheiden. Unbekannte Kennung, falsche Anzahl, leere oder falsche Werte: kein Absturz, Rückfall auf den Namen.
- **Alte App, neue Antwort** (nur gelesen): Namen bleiben eine einfache Liste, die dritte Liste wird nicht beachtet. Dort ist „Lenkung“ in Rot weiter Stopp.
- **Gespeicherte Berichte** ohne die neuen Felder: lesbar.

## 6. Tests, Sprachen, Prüflauf
- 107 alte und 49 aus den Prüfläufen (vorher 41), keiner entfernt. **Geänderte Tests: berechtigt.** „Lenkung“ mit Rot folgt dem Auftrag, „Tür offen“ folgt F1. Gefährliche Namen werden strenger geprüft als vorher.
- Tests für Gurt mit Kennung und für die Checkliste fehlen (G1, G3).
- Proxy-Tests der App: 17 von 17. `check_strings.py`: Übersetzungen OK. Die sieben neuen Texte stehen in allen acht Sprachen.
- Ansichten gelesen: keine Typfehler gefunden. App-Stand im Prüfzweig (`bc078b5f7f078fcac93ad97032d6bd6fd09738e2`) gleich dem geprüften.
- **Offen, 28.12. 03:11 UTC:** Bau und Tests 52214600095 („App bauen“ in der Warteschlange, „Übersetzungen und Proxy“ grün), Fotosatz 52214598162 (Warteschlange). **Die Oberfläche aus Lauf 1 bis 4 ist noch nirgends übersetzt, die App-Tests sind unbelegt.**
- **Vor dem Hochladen Pflicht:** Fassung 6 auf den Sammelzweig bringen und veröffentlichen.

## 7. Nicht prüfbar
Wartet auf Fotos: Handbuch-Frage im Bericht; offene Haube ist laut Bauer nicht im Fotosatz. Dazu Gerät und wie zuverlässig die KI Farbe und Kennung liest, auch ob sie die Gurtleuchte meldet.
