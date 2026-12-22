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
