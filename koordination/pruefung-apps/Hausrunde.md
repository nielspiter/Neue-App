# Hausrunde (Lapio) · claude/laufen-leitbild · a6f8d67ec
**Urteil:** Zeichnet bei gesperrtem Handy echt auf und rechnet alles aus echten Punkten; aber die Auto-Pause greift im Stand unzuverlässig, ein App-Abbruch verliert den ganzen Lauf, und Apple Health fehlt sehr wahrscheinlich in der TestFlight-Fassung.
Nur Quelltext gelesen. Pfade relativ zu Apps/Hausrunde/.

| Funktion | Soll-Quelle | Stufe | Beleg |
|---|---|---|---|
| Aufzeichnen bei gesperrtem Handy | SOLL 5 | geht im Code | project.yml UIBackgroundModes [location]; Sources/Track/Recorder.swift:65 (keine System-Pause), :103-107, :171-174 (Freigabe erst nach Start) |
| Auto-Pause | SOLL 5 | halb | Recorder.swift:63 + :218-242 |
| Schutz vor Datenverlust | Erwartung an Tracker | fehlt | Recorder.points nur im Speicher; gespeichert erst mit „Speichern“ (Views/SummaryView.swift saveBlock) |
| Verhalten ohne Standort-Freigabe | – | fehlt | authorization wird in keiner Ansicht gelesen; Uhr läuft, 0 km |
| Hausrunden erkennen (nachher + live) | Vorsprung 1 | geht | RouteBook.swift:28-61; RouteMath.swift:102; getestet |
| Live-Abstand / Bestzeit-Ich (Plus) | Vorsprung 1 | geht | Recorder.swift:79; RecordView.swift hero |
| Sperrbildschirm / Dynamic Island | SOLL 5 | geht im Code | LiveRun.swift; Widget/LapioWidget.swift; Simulator zeigt es nicht |
| Auswertung: Abschnitte, Höhenprofil, Umriss | SOLL 5 | geht | SummaryView.swift; Karte bewusst weggelassen |
| Bestleistungen Lauf/Rad | SOLL 5 | geht | Library.swift:78 |
| Wochenband + Ziel | Vorsprung 2 | geht, außerhalb MEZ falscher Tag | RouteMath.swift:165-169 fest Europe/Berlin |
| Apple Health schreiben/lesen | SOLL 5 | halb | HealthLink.swift echt; Berechtigung siehe P2 |
| GPX/CSV | SOLL 5 | geht | Library.swift:96-132 |
| Teilen-Bild mit 200-m-Schutz | Vorsprung 3 | geht | Views/ShareCard.swift; getestet |
| Monats-/Jahresbilanz (Plus) | SOLL 2 | geht | Views/HistoryView.swift |
| Einfache Trainingspläne (5/10 km) | SOLL 2 | fehlt | kein Code; PlanView ist nur die Einführung |
| Web + iCloud | SOLL 7c „2. Schritt“ | fehlt, bewusst | UEBERGABE Teil 4 |

**Zählung:** geht 10 · halb 2 · Schein 0 · fehlt 4

**Tests:** gute Rechentests für Strecke, Runden, Schutzzone, Health-Umrechnung. **Recorder (Auto-Pause, Sprünge, Pause/Weiter) hat keinen einzigen Test**, obwohl handle([Fix]) dafür geeignet ist.

## Aufgaben
**Hausrunde-P1 Auto-Pause zählt Ampelstopps mit** · Problem: distanceFilter = 3 m (Recorder.swift:63): im Stand liefert iOS keine neuen Punkte, die Pause braucht aber einen langsamen Punkt nach ≥ 6 s (:225). Kommt der nächste erst schnell, löscht :231 slowSince → Wartezeit zählt als Laufzeit und verfälscht Tempo und Bestzeit. · Änderung: distanceFilter = kCLDistanceFilterNone (3-m-Schwelle gibt es schon in :207); im Sekundentakt pausieren, wenn slowSince bzw. letzter Punkt ≥ 6 s alt ist, bis zum Stillstand zurückrechnen. · Abnahme: Test: 60 s Lauf, langsamer Punkt, 60 s nichts, Lauf → moving ohne die 60 s (± 6 s). · nein

**Hausrunde-P2 Apple Health in TestFlight sehr wahrscheinlich tot** · Problem: .github/workflows/testflight.yml:84 archiviert unsigniert, der Zweig hat den Schritt „Berechtigungen ins Archiv eintragen“ nicht (nur vpn-leitbild:88-108; dort scheiterte der Upload genau daran). Ohne Berechtigung wirft die Anfrage, der Schalter springt ohne Erklärung zurück (MeView.swift:127). **Am hochgeladenen Build nicht geprüft.** · Änderung: Schritt übernehmen; Config/archiv_berechtigungen.txt (Widget nur falls nötig, App mit Config/Hausrunde.entitlements); Hinweistext bei Fehlschlag. · Abnahme: Workflow-Log `codesign -d --entitlements` zeigt com.apple.developer.healthkit; Gerät zeigt das Health-Blatt. · Inhaber: nur Gerätetest

**Hausrunde-P3 Lauf weg bei Absturz, leerem Akku oder Beenden durch iOS** · Änderung: in Recorder.handle alle ~10 s bzw. 50 m Zwischenstand als Datei sichern, bei Pause/Ende auch; RootView.prepare bietet „Unterbrochene Einheit speichern/fortsetzen“; erst nach Speichern/Verwerfen löschen. · Abnahme: im Simulator mit GPX-Fahrt aufzeichnen, App beenden, neu öffnen → Einheit wird angeboten. · nein

**Hausrunde-P4 Ohne Standort-Freigabe läuft nur die Uhr** · Problem: abgelehnt oder „Genauer Standort“ aus (Punkte > 40 m verworfen, :201) → 0 km ohne Meldung. · Änderung: RecordView zeigt bei denied/restricted/reducedAccuracy Hinweis + Knopf zu den Einstellungen, start() startet die Uhr dann nicht. · Abnahme: Simulator, Standort „Nie“ → Hinweis statt laufender Uhr. · nein

**Hausrunde-P5 Wochenband nutzt überall Berliner Zeit** · Änderung: WeekBand.isoCalendar mit TimeZone.current (Tests geben eigenen Kalender). · Abnahme: Test mit America/New_York, Lauf 20 Uhr → richtiger Tag. · nein

**Hausrunde-P6 Falscher Datenschutzsatz** · Problem: me.privacy.body „Kartenbilder kommen von Apple Karten“, die App benutzt kein MapKit. · Änderung: Satz in 8 Sprachen streichen. · Abnahme: Textsuche leer. · nein

**Hausrunde-P7 Health-Übernahme kann spät synchronisierte Uhr-Läufe überspringen** · Problem: Suche ab Ende des neuesten übernommenen Trainings (HealthLink.swift:133,146). · Änderung: 7 Tage überlappen, Doppelte verhindert healthID schon. · Abnahme: Test der Startzeit-Berechnung. · nein

**Hausrunde-P8 Feldtest** · 30 Min. gesperrt, mit Ampelstopp, dieselbe Runde zweimal (Freigabetest SOLL 3). · Inhaber: **ja**
