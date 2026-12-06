# DA-0027 GainPlate: Bedienungshilfen der Stufe-2-Bildschirme prüfen

| Feld | Inhalt |
| --- | --- |
| Ziel | Alle in Stufe 2 neuen oder geänderten Elemente (GP-0020 bis GP-0041) haben Vorlesetexte, wachsen mit großer Schrift und haben Tippflächen ≥ 44 pt. |
| Abnahmekriterien | Liste je Element mit Befund in `Apps/GainPlate/docs/stufe2-bedienungshilfen.md`; eindeutige Lücken (fehlendes accessibilityLabel, feste Höhe) direkt beheben, nur hinter Stufe 2; Test für mindestens die Vorlesetexte der neuen Karten. Kern, Bezahlseite, `Estimate.swift` nicht ändern; CI grün. |
| Eingaben | rszyxa nach Übernahme der Stufe-2-PRs. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | geliefert (Helfer Sonnet), Umfang von Zugang 2 geprüft (nur Apps/GainPlate); wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 09:30 UTC |
| Ergebnis | PR 126 (Basis rszyxa, 40ce074e, CI grün, 1367 Tests, 0 Fehler). Befund-Tabelle `Apps/GainPlate/docs/stufe2-bedienungshilfen.md` (je Element Datei:Zeile, Vorlesetext, große Schrift, Tippfläche) für GP-0020 bis GP-0050. 8 Behebungen, nur Stufe 2: doppelte Ansage „Mehr Nährwerte“ (Z2TodayOneCard), Trainingsknöpfe mit Namen und „ausgewählt“ (NewQuickSheets), Mengen-Knöpfe 44×44 und Chips „ausgewählt“ (NewBarcodeFlowView), „Ringe erklärt“ 44 pt (NewDaySheet), Wochenrückblick-Titel als Überschrift (WeekReview), Rückgängig-Zweitknopf 44 pt (UndoBarView); Test `Z2Da0027A11yTests` DE+EN. Ohne Änderung gemeldet: (1) 6 Stellen lesen `stage2DefaultsKey` roh (NewProgressView:65, UndoBar:56, Z2SearchOrigin:38, Z2PhotoRange:9, Stage2Wording:20, NewProfileView:186), greifen ab Werk nicht – deckt sich mit der Meldung an Zugang 1 (Stufe-2-Schalter-Paket, wartet auf Ja); (2) große kcal-Zahl (44 pt) und Training-Minuten (40 pt) wachsen nicht mit der Schrift (auch Stufe 1); (3) eng bei größter Schrift: Rückgängig-Leiste, Foto-Chips, Grammfeld 64 pt. Gerät-Probe mit VoiceOver steht aus (kein Mac). |

Angelegt von Zugang 1 am 6.12.2026 08:16 UTC (Vorrat). Eigener Zweig `claude/zugang2-da-0027`, PR nach `claude/project-thread-rszyxa`; Übernahme durch den GainPlate-Strang.
