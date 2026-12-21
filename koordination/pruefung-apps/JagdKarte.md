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
