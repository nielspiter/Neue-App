# JagdKarte (VentoMap) · claude/jagdkarte-leitbild · 4fc726825
**Urteil:** Karte, Strecke, Sonne/Mond und Sitz-Bewertung sind echt; Jagdzeiten gibt es gar nicht (ehrlich nicht beworben), aber „Wind jetzt“ kann von gestern sein und Einträge können am erfundenen Beispiel-Ort landen.
Nur Quelltext gelesen. Pfade relativ zu Apps/JagdKarte/.

**Datenherkunft:** Kartenbild = Apple MapKit (Sources/Views/MapScreen.swift:65). Reviere/Sitze/Strecke = nur Nutzereingaben. Wind = Hand oder Apple WeatherKit (WindStore.swift:44). Sonne = Formel auf dem Gerät, im Test gegen Frankfurt/München mit 4–5 Min. Toleranz geprüft; Mond = Mittelwert-Formel. Rechtsangaben: nur Jagdjahr (§ 11 Abs. 4 BJagdG) und Nachtzeit (§ 19), keine Fundstelle mit Prüfdatum. **Keine Jagdzeit-Tabelle im Code, also auch keine unbelegte.**

| Funktion | Soll-Quelle | Stufe | Beleg |
|---|---|---|---|
| Revier zeichnen, Fläche, mehrere (Abo) | Soll 5 | geht | MapScreen.swift:377-445; Game.swift:34 (getestet) |
| 13 Einrichtungen, verschieben, Ringe | Soll 5 | geht | Game.swift:166; MapScreen.swift:87, 422 |
| „Welcher Sitz passt heute?“ | Vorsprung 1 | halb | Game.swift:230 echt; Wind veraltet, siehe P1 |
| Wind aus Apple Wetter | Vorsprung 1 („Vorhersage“) | halb | WindStore.swift:39-53: nur aktueller Wert, Fehler verschluckt |
| Anderer Tag im Ansitz | SOLL 5 | halb | SitView.swift:20-24: Licht/Mond wechseln, Wind bleibt „jetzt“ |
| Büchsenlicht, Nachtzeit, Mondphase | Vorsprung 2 | geht (Richtwert) | Astro.swift; Tests |
| Mondaufgang | Soll 5 | fehlt | Astro.Moon kennt nur Phase |
| Jagdzeiten „heute offen“ je Land | Soll 5 | fehlt | nur HuntingRegion-Namen, Game.swift:271; UEBERGABE Nr. 31 blockiert |
| Bundesland-Auswahl | Fragebogen „Für Altersklassen“ | Schein | regionRaw nur im Picker, ProfileScreen.swift:17,66; AgeClass.title nutzt es nicht |
| Abschuss + Sichtung | Soll 5 | halb | Forms.swift; Ort siehe P2; Sichtung nicht änderbar (LogView.swift:180) |
| Strecke nach Jagdjahr, Text/CSV | Soll 5 | geht | LogView.swift:229-241; Models.swift Tally.csv; Filter nach Revier fehlt |
| Strecke je Sitz (Abo) | Vorsprung 3 | geht | SitView.swift:222 |
| Sichtungen je Tageszeit | Vorsprung 3 | fehlt | kein Code, STORE.md sagt es ehrlich |
| Sicherung + Einlesen | VORSTELLUNG | halb | ProfileScreen.swift:160-171: ohne Fotos (gesagt), aber auch ohne Wind, letzte Kontrolle, Revier-Zuordnung (nicht gesagt) |

**Zählung:** geht 5 · halb 5 · Schein 1 · fehlt 3

**Tests:** prüfen Wirkung bei Sonne, Fläche, Wind-Bewertung, Jagdjahr, Sicherung (Anzahl). Nicht: Wind über Mitternacht, Ort neuer Einträge, Wetter-Fehler.

## Aufgaben
**JagdKarte-P1 „Wind jetzt“ kann alt sein** · Problem: Tageswechsel wird nur beim App-Start geprüft (WindStore.swift:68); bleibt die App im Speicher, gilt der Wind von gestern als „heute“. Apple-Wind wird nur beim Erscheinen der Karte geholt (MapScreen.swift:163), kein Neuladen bei Rückkehr, keine Uhrzeit. Kernversprechen und Sitzwahl hängen daran. · Änderung: Zeitstempel speichern; bei scenePhase .active Handwert nach Mitternacht löschen, Apple-Wert > 30 Min. neu holen; „Stand 16:40“ zeigen; älter als 3 h → „unbekannt“. · Abnahme: Test mit eingespeistem Datum (gestern → direction nil); Karte zeigt Uhrzeit. · nein

**JagdKarte-P2 Einträge am erfundenen Ort** · Problem: ohne Standort und ohne Revier speichert startCoord Abschuss/Sichtung/Einrichtung bei DemoData.center 50.5050/9.2400 (Forms.swift:9; Support.swift:20); Büchsenlicht rechnet still für denselben Ort (SitView.swift:19, MapScreen.swift:241). Mit Standort landet ein Abschuss, den man zu Hause ohne Sitz einträgt, zu Hause; im Formular nicht änderbar. · Änderung: startCoord gibt optional zurück; [+] nutzt sonst die Kartenmitte (SOLL 5); ohne Ort „Ort auf der Karte wählen“ Pflicht; Ort-Zeile im Formular öffnet Kartenwahl; Licht ohne Ort = Hinweis. · Abnahme: Simulator, Standort „Nie“, kein Revier, + Abschuss → Ortswahl statt 50.5050/9.2400. · nein

**JagdKarte-P3 Apple Wetter: stiller Fehlschlag und vermutlich fehlende Berechtigung** · Problem: catch ohne Meldung (WindStore.swift:50); Schalter bleibt an, nichts passiert. testflight.yml:84 archiviert unsigniert ohne Schritt „Berechtigungen ins Archiv eintragen“ (nur vpn-leitbild) → com.apple.developer.weatherkit fehlt sehr wahrscheinlich im Build. **Noch kein TestFlight-Build, daher unbelegt.** · Änderung: Fehlertext im WindPicker; Schritt + Config/archiv_berechtigungen.txt übernehmen. · Abnahme: Flugmodus → Satz „Apple Wetter nicht erreichbar“; Workflow-Log zeigt die Berechtigung. · nein

**JagdKarte-P4 Anderer Tag mit heutigem Wind** · Änderung: für Tage bis +9 WeatherKit-Stundenwerte um das Lichtende nehmen; sonst bei date ≠ heute Sitz-Bewertung ausblenden mit „Wind für diesen Tag unbekannt“. · Abnahme: morgen wählen → keine grüne Bewertung aus heutigem Handwert. · nein

**JagdKarte-P5 Jagdzeiten fehlen** · Problem: Pflicht im Soll und Kaufgrund des Vorbilds. · Änderung: Tabelle je Land mit Gesetz, Fassung, Link, Prüfdatum; ungeprüfte Länder „nicht geprüft“; erst danach anzeigen. · Abnahme: Stichprobe 3 Länder × 5 Wildarten gegen Verordnungstext; jede Zeile trägt Quelle + Datum. · Inhaber: **ja** (Netzfreigabe Gesetzestexte, UEBERGABE)

**JagdKarte-P6 Bundesland-Frage ohne Wirkung** · Änderung: bis P5 Frage und Zeile entfernen oder q.region.sub auf „für spätere Jagdzeiten“ kürzen; AT/CH: Nachtzeit- und Jagdjahr-Satz als deutsches Recht kennzeichnen (dortige Jagdjahre nicht geprüft, unsicher). · Abnahme: kein Text verspricht Altersklassen je Land. · nein

**JagdKarte-P7 Sicherung unvollständig** · Änderung: F.lastCheck, H.windRaw, H/S.revierID ergänzen (optional, version 2); restore setzen. · Abnahme: testBackupRoundTrip vergleicht alle Felder, alte Datei lädt weiter. · nein

## Umsetzung 22.12. (Zugang 2, Jagd-Karte-Chat) · Commit 2f57862a8 · CI 50927045073 grün, 15 Tests (6 neu)
| ID | Stand | Beleg |
|---|---|---|
| P1 Wind alt | umgesetzt | WindStore.swift: Uhrzeit je Wert, Handwert verfällt um Mitternacht, Apple nach 3 h „unbekannt“, Neuabruf nach 30 Min., bei Rückkehr (scenePhase) und alle 10 Min. (JagdKarteApp.swift); Karte zeigt „Stand 16:40“. Tests testHandWindExpiresAtMidnight, testForecastWindExpires |
| P2 erfundener Ort | umgesetzt | Forms.swift startCoord → optional, kein DemoData.center; [+] nimmt Kartenmitte (MapFocus, RootView.swift); Ort-Zeile öffnet Kartenwahl (PlacePicker.swift), ohne Ort Speichern gesperrt; Ansitz ohne Ort zeigt Hinweis statt Licht. Test testNoInventedPlace |
| P3 Apple Wetter | Code umgesetzt, Berechtigung erst am Upload belegbar | Fehlertext/kein-Ort-Text im WindPicker; testflight.yml Schritt „Berechtigungen ins Archiv“ + Config/archiv_berechtigungen.txt |
| P4 anderer Tag | umgesetzt | WindStore.wind(at:) + Apple-Stundenwerte 9 Tage; SitView: anderer Tag ohne Vorhersage = „Wind für diesen Tag unbekannt“, keine Bewertung. Test testWindForOtherDay |
| P5 Jagdzeiten | offen, **braucht Inhaber** (Netzfreigabe Gesetzestexte) | – |
| P6 Bundesland | umgesetzt | q.region.sub „sobald geprüft in der App“; AT/CH: Fußnote „deutsches Bundesjagdgesetz“ im Ansitz |
| P7 Sicherung | umgesetzt | Backup Fassung 2 (lastCheck, wind, revierID); Tests testBackupRoundTrip (alle Felder), testBackupVersion1StillLoads |
| D1 Statusleiste/Logo | umgesetzt (Beige = Ladebild von Apple-Karten, nicht abschaltbar) | eigene Knöpfe 12 pt unter Statusleiste, untere Karten 34 pt höher |
| D2 Geruchsfahne | umgesetzt | ScentFlag (Game.swift), 40°-Keil 450 m, 3 Stufen 28/17/8 %, Farben #1F6B4A/#C98200/#C62828, Haken/Welle/Kreuz am Namen. Test testScentFlag |
| D3 Zeichenhaufen | umgesetzt | Sitz-Punkt 32 pt, Grenze durchgehend 2,5 pt #14181A, Abschüsse/Sichtungen nur mit Ebene oder nah, Namen 13 pt mit weißem Rand |
| D4 Sitzkarte | umgesetzt, Abweichung | Hauptknopf heißt „Abschuss hier“ (echte Wirkung) statt „Hier ansitzen“ (hätte keine Wirkung = Schein); Rest unter „…“ |
| D5 Ansitz | umgesetzt | Kompass 220 pt mit Büchsenlicht-Bogen 6 pt #FFC400; Fotos rechnen mit 9:41 (ScreenshotSupport.now) |
| D6 Eintrag | umgesetzt | Auswahl Tinte/weiß mit Rand #D5DADD; Geschlecht/Alter erst nach Wildart; Strecke ohne Balken, Zahl 28 pt |
Kern 22.12. (8 Sprachen, Sofort-Erinnerungen) übernommen (Commit d68965cd5, nur Packages/). Nachprüfung: folgt nach Bildschirmfotos.

### Nachprüfung Runde 1 (frischer Prüfer, nur Quelltext, 22.12.)
bestanden: P1, P4, P5 (kein Versprechen), P6, P7, D2, D4 (mit Abweichungen) · nur am Gerät: P2, P3 (Berechtigung), D3, D5 · **durchgefallen: D1 (Beige-Ladebild), D6 (Speichern ohne Wildart möglich)**.
Nachgebessert in 7690cdd8f (CI 50931571522 läuft): Bearbeiten behält Ort (P2a); Speichern erst nach Wildart (D6); Hauptknopf an Kirrung/Kamera = Sichtung ohne Sitz (D4);
Ansitz-Uhr läuft mit (P4a/D5); Stundenwind auch bei Handwind (P4b); Fehlertext weg beim Ausschalten (P3a); AT/CH-Hinweis auch an der Strecke (P6);
Sicherung mit Anlagedatum, Test vergleicht Datum/Ort (P7). Offen mit Begründung: D1 Beige = Ladebild von Apple-Karten (in SwiftUI nicht abschaltbar);
D3 „Kollisionen ausblenden“ nur grob (Namen nicht-Sitze erst nah); P1a Stärke-Stepper macht Apple-Wert zum Handwert (gewollt: Hand hat Vorrang).
Als Nächstes: Fotolauf 50927059105 (wartet auf Mac) → Design-Blindprüfung → Nachprüfung Runde 2.

### Nachprüfung Runde 2 (frischer Prüfer, 22.12.) – Bericht: [JagdKarte-nachpruefung2.md](JagdKarte-nachpruefung2.md)
Alle Lücken aus R1 bestanden (D3 nur am Gerät). Neu durchgefallen: stille Bundesland-Vorgabe Hessen (P6-Rückschritt), Rollen-Frage ohne Wirkung, STORE.md versprach AT/CH; D8-Foto (Uhrzeit, Koordinaten).
Nachgebessert in ad5ddbf4b: Hinweis „deutsches Recht, AT/CH eigene Regeln“ immer; Bundesland- und Rollen-Frage entfernt; Ansitz-Uhr nach Mitternacht/Rückkehr; Abschuss-Foto mit 9:41 und Sitz; Plan-Karte dunkel; Ich-Knöpfe Tinte; STORE/BEGRUENDUNG angepasst.
Offen: CI 50941661595 (wartet auf Mac), dann neuer Fotolauf + Design-Blindprüfung R3 + Nachprüfung R3 (letzte erlaubte Runde).

### Nachprüfung Runde 3 (letzte, frischer Prüfer, 22.12.) – Bericht: [JagdKarte-nachpruefung3.md](JagdKarte-nachpruefung3.md)
Alle R2-Befunde geschlossen außer Store-Text „gemacht für DE/AT/CH“ (8 Sprachen) → im selben Zug korrigiert (Rechtsangaben nach deutschem Recht, AT/CH eigene Regeln).
**Endstand:** bestanden P1, P4, P6, P7, D2, D4, D5, D6, D9, D11, D12 · nur am Gerät P2, P3, D3 · braucht Inhaber P5 (Netzfreigabe Gesetzestexte), D1-Beige (Ladebild Apple-Karten) · Kern D7, D10 (gemeldet) · Rest D8: „— kg“ links vom Stepper (bewusst), Grau des gesperrten Knopfs ist Kern.
Offen nur noch: Fotos Lauf 50944932473 (wartet auf Mac) + Design-Blindprüfung R3; TestFlight sobald App-Eintrag.

### Abschluss 22.12. (Stand 63a1a89ce, CI 50958651921 grün, 15 Tests)
Design-Blindprüfung R3 (8/7/8/7/6) → D13–D17 umgesetzt, Fotos neu (Läufe 50972296316, 50976373622) und von Hand kontrolliert.
**Fertig im Sinne von ABLAUF Nr. 7:** alle Aufgaben bestanden oder „braucht Inhaber“ (P5 Jagdzeiten: Netzfreigabe; D1 Ladebild Apple-Karten) bzw. „nur am Gerät“ (P2, P3, D3) bzw. Kern (D7, D10 gemeldet).
TestFlight-Fassung: hochladen, sobald der App-Eintrag „VentoMap“ (com.nielspiter.jagdkarte) besteht (zuletzt geprüft 21.12. 22:28 UTC: fehlt).
