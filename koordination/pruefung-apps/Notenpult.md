# Notenpult (NotaVolta) · claude/instrument-leitbild · 7f6faf4a
**Urteil:** Die App hört beim Üben NICHT mit; sie verspricht es auch nicht. Metronom, Stimmgerät, Tempo-Treppe und Aufnahme sind echt, aber beim Üben geht das Display aus.

**Hört sie mit?** Das Mikrofon wird nur an zwei Stellen benutzt: Stimmgerät (Tuner.swift:190-230, Tonhöhe je Einzelton) und Aufnahme als Datei (Recorder.swift:84). „Sauber/Nochmal“ tippt der Mensch (PracticeView.swift:189-206, 263). Keine Erkennung von Tönen, Takt oder Fehlern, die Aufnahme wird nicht ausgewertet. SOLL §1 schließt Spielerkennung bewusst aus, BEGRUENDUNG:47 sagt es offen. Vorstellung und Texte sagen „nach jedem Durchgang ehrlich ‚sauber‘ oder ‚nochmal‘“, aber nicht ausdrücklich, dass nicht mitgehört wird.

| Funktion | Soll-Quelle | Stufe | Beleg |
|---|---|---|---|
| Mithören / Bewerten beim Spielen | Marktführer (SOLL: bewusst nicht) | fehlt | s. o. |
| Noten-Foto, Abschnitte, schwere Stellen | SOLL 1.1 | halb | Weg vollständig (RootView ScanFlowView, proxy sheetmusic.ts); KI derzeit „pausiert“ (FUER_NIELS_AM_ENDE, OpenAI-Guthaben); Güte nie gemessen |
| Abschnitte auf eigenem Foto | VORSTELLUNG | halb | Lage nur von der KI geschätzt, vom Nutzer nicht verschiebbar |
| Tempo-Treppe +4/−4 | SOLL 1.2 | geht | TempoLadder.swift, Tests |
| Metronom, Tap-Tempo | SOLL 1.2 | halb | Klang echt (Metronome.swift:124); kein `isIdleTimerDisabled`, kein Hintergrund-Ton, keine Behandlung von Anrufen |
| Stimmgerät mit Kammerton | SOLL 1.2 | geht (Gerät ungeprüft) | Tuner.swift, Fehlerfälle denied/unavailable vorhanden, Tests mit Sinuston |
| Aufnahme und Abspielen | SOLL 1.3 | halb | geht, aber „Fertig“/Schließen während der Aufnahme verwirft sie: PracticeView.swift:285-287 → Recorder.swift:79-82 ignoriert das Ergebnis, Datei bleibt verwaist |
| Aufnahmen vergleichen (Plus) | SOLL 4 | halb | nur Liste älterer Aufnahmen, kein Vergleich nebeneinander: PracticeView.swift:370 |
| Tagebuch, Serie, Lehrer-Notiz | SOLL 1.3 | geht | DiaryView.swift, PieceStore.swift:137 |
| Fahrplan bis Auftritt (Plus) | SOLL 1.4 | geht | TempoLadder.swift PracticePlan/WeekPlan, Tests |
| Tägliche Erinnerung | Profil | halb | ProfileScreen.swift:104 ignoriert Ablehnung, Schalter bleibt an |
| Stück ohne Foto anlegen, Abschnitte ändern | Alltag | fehlt | kein Weg außer Foto; Korrektur nur über neue KI-Auswertung (SheetResultView.swift:114-121) |
| Ganzes Notenblatt beim Üben ansehen | Alltag | fehlt | `photo(of:)` nur für den Ausschnitt genutzt (PracticeView.swift:250) |
| MIDI, Watch, iCloud | SOLL 8 (später) | nicht gezählt | – |

Zählung: geht 4 · halb 6 · Schein 0 · fehlt 3
Tests: 47, Rechen-/Speichertests, gute Wirkung (Treppe, Plan, Tonhöhe). Nicht geprüft: Aufnahme, Metronom-Lauf, Berechtigungen, echte Noten.

## Aufgaben
- **Notenpult-P1** Display bleibt beim Üben nicht an; nach Sperre verstummt das Metronom. `UIApplication.shared.isIdleTimerDisabled` in PracticeView und bei laufendem Metronom setzen und zurücknehmen. Abnahme: 3 Minuten ohne Berührung, Bild bleibt an, Klick läuft. Inhaber: nein
- **Notenpult-P2** Laufende Aufnahme beim Schließen/„Fertig“ sichern statt verwerfen (`close`, `stopAll`). Abnahme: Test, dass nach „Fertig“ während der Aufnahme ein Take im Speicher steht. Inhaber: nein
- **Notenpult-P3** Stück ohne Foto anlegen und Abschnitte (Takte, Starttempo) ändern/teilen, ohne KI. Neuer Editor in PiecesView, `Piece.autoSections` ist da. Abnahme: im Flugmodus Stück mit 32 Takten anlegen und üben. Inhaber: nein
- **Notenpult-P4** Erkennungsprobe mit 10 echten Notenblättern (Taktzahl, Tonart, Lage). Abnahme: Trefferquote in SOLL. Inhaber: ja (OpenAI-Guthaben)
- **Notenpult-P5** Mithören als kleine, ehrliche Stufe prüfen: nur einstimmige Instrumente, Einsatz-Genauigkeit gegen das Metronom aus der Aufnahme („zu früh/zu spät“), auf dem Gerät. Abnahme: Test mit erzeugtem Klick-Signal ±30 ms. Inhaber: ja (Umfang)
- **Notenpult-P6** Auf „Üben“ und im Store klar sagen: „Du entscheidest, ob es sauber war; die App hört nicht mit.“ Abnahme: Text in 8 Sprachen. Inhaber: nein
- **Notenpult-P7** Audio-Unterbrechung (Anruf) behandeln, verweigerte Mitteilung im Schalter zeigen. Abnahme: nach Anruf zeigt der Knopf den wahren Zustand. Inhaber: nein
