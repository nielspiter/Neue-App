# Startbahn (Avinota) · claude/flugtracker-leitbild · 13ff6bf55
**Urteil:** Rechte-Rechner, Logbuch und Umstieg rechnen echt, aber es gibt keine Flugdaten: jede Flugnummer liefert einen erfundenen Flug, Erinnerungen kommen ab Werk nie.
Datenquelle: nur `SampleFlightSource`; im ganzen Quelltext kein Netzaufruf, kein Schlüssel. Echte Daten brauchen Vertrag/Schlüssel. Pfade ab `Apps/Startbahn/`.

| Funktion | Soll-Quelle | Stufe | Beleg |
|---|---|---|---|
| Flug suchen (Nummer + Tag) | SOLL P2 | Schein | FlightData.swift:55-73: 8 feste Strecken, sonst aus der Nummer erwürfelt; AddFlightView.swift:24 |
| Live-Status, Gate, Verspätung | SOLL P3, LEITBILD 4 | Schein | FlightData.swift:85-86 feste Gates; `apply()` läuft nur beim Anlegen (:96), nie ein zweiter Abruf |
| Zubringer-Flugzeug | SOLL P3 | Schein | nur Beispielwerte RootView.swift:112-114; sonst „Noch nicht bekannt“ |
| Mitteilung bei Änderung / Live-Aktivität | LEITBILD 4 (SOLL 9 „Live-Stand“) | fehlt | kein ActivityKit, kein Push, kein Hintergrundmodus in project.yml |
| Erinnerung 24 h / 3 h (Plus) | SOLL P4 | halb | Planer ok (StartbahnApp.swift:76), Erlaubnis wird nur beim Aus- und Einschalten des Schalters erfragt (ProfileView.swift:43); Schalter steht ab Werk auf „an“ → ohne Erlaubnis Abbruch :62 |
| Von Hand eintragen | SOLL P2 | halb | nur 61 Flughäfen wählbar (Airports.swift, AddFlightView.swift:298); Abflug in iPhone-Zeitzone |
| Bordkarte scannen, eine Strecke | SOLL V4 | halb | liest echt; Treffer in Beispieldaten übernimmt erfundene Zeiten (AddFlightView.swift:183-190), sonst Handmaske mit 9:00 Uhr |
| Bordkarte mit 2+ Strecken | SOLL V4 | halb | nach der ersten Handmaske `break` (:198): übrige Strecken gehen verloren |
| Rechte-Rechner EU 261 | SOLL V1 | geht | Eu261.swift:105-167, Tests prüfen Beträge/Ausnahmen; unbekannte Airline zählt still als Nicht-EU (:96) |
| Schreiben kopieren, gefordert markieren | SOLL V1 | geht | RightsView.swift:155-164 |
| Offener Betrag „Jetzt fordern“ | SOLL V1, Freigabetest | halb | Beispielflüge zählen in die Summe, Liste ohne „Beispiel“ (RightsView.swift:17-38, 67-88) |
| Umsteige-Zeitstreifen | SOLL V2 | geht | FlightData.swift:146; nur nächste zwei Flüge |
| Logbuch-Zahlen | SOLL P5 | halb | rechnet richtig, zählt aber Beispielflüge mit, ohne Kennzeichen (FlightData.swift:165-178, LogbookView.swift:14) |
| CSV-Export (Plus) | SOLL P5 | geht | LogbookView.swift:131; enthält ebenfalls Beispielflüge |
| 3 kommende Flüge gratis | SOLL 9 | halb | 3 kommende Beispielflüge werden automatisch angelegt (RootView.swift:78,112-115) und zählen mit (AddFlightView.swift:219): der erste eigene Flug führt sofort zur Bezahlseite |
| Alles löschen | Datenblatt | geht | ProfileView.swift:76 |

Tests: 60 grün laut Papier; Rechner und BCBP echt geprüft. Suche-Test prüft nur, dass das Erfundene stabil ist. Nicht geprüft: Erlaubnis, Gratis-Grenze mit Beispielen, Mehrstrecken-Übernahme.

## Aufgaben
- **Startbahn-P1** Beispielflüge blockieren den ersten eigenen Flug und verfälschen Rechte/Logbuch. Änderung: in RootView.swift nicht automatisch säen (nur auf Knopf „Beispiel ansehen“ und bei `-seedDemo`); `isSample` in `Plan.canAdd`-Zählung (AddFlightView.swift:219), `RightsView.candidates`, `LogbookStats.make`, CSV und `ReminderPlanner.plans` ausschließen; „Beispiele entfernen“ anbieten. Abnahme: Neuinstallation ohne Abo → 3 eigene Flüge speicherbar, Bezahlseite erst beim 4.; Rechte 0 €, Logbuch 0 km. Inhaber: nein
- **Startbahn-P2** Erfundene Flüge zu echten Nummern. Änderung: `SampleFlightSource.search` ohne `invented`; ohne echte Quelle Suche ausblenden und direkt „Von Hand“; Scan nie mit Beispieldaten abgleichen (`take`). Abnahme: „AB1234“ und LH400-Bordkarte öffnen vorbelegte Handmaske, keine erfundene Zeit. Inhaber: nein
- **Startbahn-P3** Echte Flugdaten. Änderung: Quelle neben `SampleFlightSource`, Schlüssel nur im Proxy, erneuter Abruf beim Öffnen und im Hintergrund mit `apply()`; Fehler/leer/ohne Netz als Text (heute `try?` → „nichts gefunden“). Abnahme: 3 echte Flüge gegen Flughafenseite, Flugmodus zeigt Netzfehler. Inhaber: **ja** (Anbieter, Kosten)
- **Startbahn-P4** Erinnerungen kommen nie. Änderung: nach erstem eigenen Flug mit Plus `Reminders.requestPermission()`, danach `refresh`; bei Ablehnung Hinweis + Einstellungen. Abnahme: Test Neuinstallation → Dialog, danach 2 geplante Mitteilungen. Inhaber: nein
- **Startbahn-P5** Mehrstrecken-Bordkarte: `take()` soll Strecken als Warteschlange nacheinander zeigen. Abnahme: Testkarte VIE-FRA-JFK ergibt 2 Flüge. Inhaber: nein
- **Startbahn-P6** Flughafen-/Airline-Tabelle erweitern (61/30 heute), unbekannte Airline: Verdikt „Sitz der Airline?“ statt „kein Anspruch“. Abnahme: Test mit Flug außerhalb EU → EU und unbekanntem Kürzel. Inhaber: nein
- **Startbahn-P7** Verspätungs-Mitteilung bei geschlossener App: Server prüft und schickt Push, erst nach P3. Abnahme: Teständerung erreicht gesperrtes iPhone. Inhaber: **ja** (laufende Kosten)
