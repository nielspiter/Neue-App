# Verlauf: Hilfsmittel „Videos der Marktführer lesen“ (Projekt-id videos)

Zeit · Konto · Anweisung (wörtlich, gekürzt) · Ergebnis. Neueste unten.

- 2026-12-14 ~14:50 Wien · Konto 1 · Start durch „0 Projektsteuerung“: „Aufträge in docs/leitbild/videos/auftraege.md abarbeiten; Gemini-Guthaben verwenden …, bis noch ca. 10 € übrig sind; Ergebnisse in die jeweiligen Projektordner.“ · Regeln gelesen; 15 App-Blöcke mit 100 Videos gefunden, noch keine Auswertung vorhanden.
- 2026-12-14 ~14:55 Wien · Konto 1 · Gemini-Zugang geprüft · Google-Endpunkt (OpenAI-Form) funktioniert über den Proxy; gemini-2.5-flash ist abgeschaltet, gemini-3.5-flash geht. Video wird als YouTube-Link angegeben, Google schaut es selbst an.
- 2026-12-14 ~14:56 Wien · Konto 1 · Probelauf Blutdruck (5 Videos) · gut: 5-Reiter-Menü, Eingabe-Felder, Preise mit Zeitmarken. 171 Tsd. Tokens ein, 15 Tsd. aus (ca. 0,37 $).
- 2026-12-14 ~15:00 Wien · Konto 1 · Hauptlauf aller übrigen Videos (8 gleichzeitig) gestartet.
- 2026-12-14 ~15:15 Wien · Konto 1 · Hauptlauf fertig · 93 weitere Videos ausgewertet; 5 Videos von Google gesperrt („keine Berechtigung“, auch beim zweiten Versuch).
- 2026-12-14 ~15:20 Wien · Konto 1 · Zusammenfassung je App · 15 Dateien ZUSAMMENFASSUNG.md.
- 2026-12-14 ~15:25 Wien · Konto 1 · Lücken pkge und Home AI · Nachsuche, 4 Ersatzvideos in auftraege.md ergänzt, 3 ausgewertet (eins gesperrt); Home AI von HubX jetzt belegt. Gesamt 98 Videos, ca. 7,70 $.
- 2026-12-14 ~15:10 Wien · Konto 1 · Stündlicher Wecker der Steuerung ("Arbeite weiter … send_later verboten") · keine neuen Aufträge; Nachsuche: Invoice Simple iPhone (Handfest 6), Yuka (Zutatenklar 5, 6) ausgewertet, Zusammenfassungen erneuert; pkge-Ersatz (Paketlotse 9) und Zutatenklar 7 gesperrt. Kein eigener Wecker mehr (send_later verboten).
- 2026-12-14 ~15:30 Wien · Konto 1 · Stündlicher Wecker der Steuerung · neuer Auftrag Schlaf-Tagebuch (Sleep Cycle): 6 von 7 Videos ausgewertet (Nr. 7 gesperrt) + Zusammenfassung; Skripte erkennen jetzt auch Kopfzeilen mit Zusatz nach dem Ordnernamen.
- 2026-12-14 ~21:00–23:40 Wien · Konto 1 · Inhaber/SOLL 19:30: ≥ 15 Videos je App für alle 43 Apps · ~500 Links selbst gesucht (5 Helfer), Runde mit Ziel 15 je App: 553 Videos fertig; 54 gesperrt; 81 abgelehnt, weil das Gemini-Guthaben leer ist. Inhaber entschied Variante C (45 + 15 + 15) und Dauerregel (LEITBILD_VERFAHREN.md); 494 weitere Marktführer-Links bereits eingetragen.
- 2026-12-14 ~20:05 Wien · Konto 1 (Teil 3) · Steuerung: „Diagnose Zugang a–d, sonst Frage an Inhaber; Links Nr. 2/3 suchen“ · Alle 4 Wege abgelehnt: Vertex v1 gemini-3.5-flash und gemini-2.5-flash, v1beta1 → 401 „API keys are not supported … CREDENTIALS_MISSING“ (auch mit ?key=, Bearer, Projektpfad, ohne Kopfzeile); generativelanguage → 401 API_KEY_SERVICE_BLOCKED (nicht mehr 402). gcloud ohne Anmeldung. Frage videos-google-zugang.json (prio 1) gestellt.
