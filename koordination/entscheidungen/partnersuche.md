# Entscheidungen Partnersuche (App „Verabredet“)


## Entscheidungsweg ab 17.12.2026 (neueste oben; Format koordination/ENTSCHEIDUNGSWEG.md Nr. 3)
- 2026-12-18 09:25 Wien · TestFlight gescheitert am fehlenden App-Eintrag (Lauf 50253320146, „Error Downloading App Information“) · App-ID per „Apple einrichten“ angelegt (Lauf 50256088252) · Frage `partnersuche-appstore-eintrag` mit Klick-Anleitung an Niels (nur sein Konto kann das) · Hürde in HUERDEN.md · Arbeit läuft weiter.
- 2026-12-18 09:30 Wien · Bundle-ID für App Store Connect · A `com.nielspiter.verabredet` behalten · B auf `com.nielspiter.planduo` umstellen · **gewählt A**: für Nutzer unsichtbar, Name kann sich nach der Markenprüfung noch ändern (Ersatz Randevo), ein Wechsel nach dem App-Eintrag wäre teuer · Annahme ja · umgesetzt: unverändert (project.yml).
- 2026-12-18 09:20 Wien · Bildschirm 3 Meine Pläne · A 3A „Antwortblatt“ (Karten untereinander, `Apps/Verabredet/entwuerfe/v2/astra/screens/astra-3A.png`) · B 3B „Einzelauswahl“ (`astra-3B.png`) · **gewählt B** (Claude blind 21:20; Astra-Runde 2 entfällt, Astra-Ausfall 17.12.) + Hinweis „die anderen bekommen eine freundliche Absage“, „Mehr“ = Sätze/Melden, „Meine Bewerbungen“ mit Status · Annahme ja · Zweig `claude/partnersuche-leitbild`, Commit „Plan+Bewerben 1B, Vorschlagen 2B, Meine Pläne 3B“.
- 2026-12-18 09:20 Wien · Bildschirm 2 Vorschlagen · A 2A „Lückensatz“ Schritt für Schritt (`astra-2A.png`) · B 2B „Satzwerkstatt“ eine Seite, vorausgewählt (`astra-2B.png`) · C bisherige 4-Schritt-Fassung (Commit 4589033e) · **gewählt B** (Claude blind 23:20; im besten Fall ein Tipp; Zeiten zeitlich sortiert) · Annahme ja · gleicher Commit.
- 2026-12-18 09:20 Wien · Bildschirm 1 Plan + Bewerben · A 1A „Der Termin“ große Uhrzeit + große Restzahl (`astra-1A.png`, Astras Wahl) · B 1B „Die Einladung“ Plan-Titel in getönter Fläche (`astra-1B.png`) · **gewählt B** (Claude blind 23:20; große Restzahl wirkt wie Druck) · Annahme ja · gleicher Commit.
- 2026-12-18 09:05 Wien · TestFlight · ungefragt hochladen (ENTSCHEIDUNGSWEG Nr. 4) · Lauf 50253320146 gestartet; scheitert er am fehlenden App-Eintrag bei Apple, steht das in HUERDEN.md und FUER_NIELS_AM_ENDE.md.

| Datum | Wer | Entscheidung | Art |
| --- | --- | --- | --- |
| 2026-12-14 19:00 | Inhaber | App wird gebaut wie alle anderen; Daten verlassen das Handy, weil Kernfunktion (Profile, Pläne, Nachrichten), immer im Datenblatt | Inhaber |
| 2026-12-14 19:15 | Inhaber | Hürden merken, nie deswegen anhalten; nur Einreichen bei Apple wartet | Inhaber |
| 2026-12-14 19:30 | Chat | Leitbild Tinder (US-Führer laut Rangliste), Abgleich Hinge | Annahme |
| 2026-12-14 19:30 | Chat | A1: Arbeitsname „Verabredet“; vor Einreichen Namens-/Markenprüfung | Annahme |
| 2026-12-14 19:30 | Chat | A2: Nische „erst der Plan, dann die Person“ (Treffen-Vorschläge statt Wischen, Wochen-Kontingent, Chat nur mit Termin, Echtheits-Prüfung per Foto-KI) als eigener Nutzen gegen Apple 4.3(b) | Annahme |
| 2026-12-14 19:30 | Chat | A3: Bis der Server steht, Beispiel-Dienst auf dem Gerät, damit alle Abläufe in TestFlight testbar sind | Annahme |
| 2026-12-14 19:30 | Chat | A4: Preis gratis 1 Plan + 2 Bewerbungen/Woche; Plus 9,99 €/Monat, 59,99 €/Jahr; kein Wochenabo, kein Boost | Annahme |
| 2026-12-14 19:30 | Chat | A5: Nur ab 18, Stadtteil statt genauer Standort | Annahme |
| 2026-12-14 23:55 | Claude + Astra | Name **PlanDuo** (Runde 1 gemeinsamer Platz 1, Runde 2 von Astra bestätigt; Ersatz Randevo). Vor Veröffentlichung Markenprüfung + Verständnistest (Hürde) | Abstimmung |
| 2026-12-14 23:55 | Claude + Astra | Symbol **P-Monogramm mit zwei Punkten** (B, 45 Punkte vor Astras „Gegenüber“ 44), mit Astras Verbesserungen | Abstimmung |
| 2026-12-14 23:10 | Inhaber-Regel 22:55/23:00 | Grundstil „Programmheft“ abgelöst; vorläufig „Minze“ (Claude-Platz 1 v2), Astra-Abstimmung läuft | Annahme |
| 2026-12-15 02:00 | Claude (blind) + Astra | Grundstil **E „Doppelpunkt“** (Astra-Entwurf; 23 + 23 Punkte), ersetzt „Minze“ | Abstimmung |
