# Entscheidungen Instrument lernen

Format (ENTSCHEIDUNGSWEG.md 3): Zeit Wien · Frage · Alternativen (Bilder) · gewählt + Begründung · Annahme ja/nein · umgesetzt in. Neueste oben.
Ausführlich je Bildschirm: Apps/Notenpult/BEGRUENDUNG.md (Zweig claude/instrument-leitbild).

- 2026-12-18 13:30 · **TestFlight hochgeladen** (Lauf 50271923599, Stand ff6fc707) · Feinheiten aus der Blindprüfung (Beispiel-Notenfoto, Titel „Üben“, Hauptknopf Stückliste, „offen“ kräftiger) kommen mit der nächsten Testversion · Annahme nein.
- 2026-12-18 11:02 · **Niels: App-Eintrag angelegt** („NotaVolta: Eigene Noten üben“) → TestFlight sofort gestartet (Lauf 50271923599) · Annahme nein.
- 2026-12-18 10:05 · **TestFlight-Lauf jetzt starten?** · A erst nach dem App-Eintrag (Hürde), B trotzdem jetzt (scheitert sicher beim Hochladen, Bau ist durch die CI schon belegt) · A: apple-setup zeigt „fehlt Notenpult“; ein sicher scheiternder Mac-Lauf kostet nur Mac-Zeit, die andere Apps brauchen · Annahme ja · Hürde in HUERDEN.md + FUER_NIELS_AM_ENDE.md.
- 2026-12-18 09:20 · **Beispielstück: Vorspiel in 41 Tagen** (statt 12) · A 41 Tage, B 12 Tage · A, damit Erstnutzer und Bildschirmfotos den Wochen-Fahrplan sehen; ein Vorspiel 6 Wochen voraus ist der typische Fall (Musikschul-Vorspiel) · Annahme ja · claude/instrument-leitbild (DemoContent.swift).
- 2026-12-18 09:10 · **App-Symbol** · A Kammerton-Fassung (marke/logo-kammerton.svg: Hellgrau, feine Notenlinien, blaue Treppe), B logo-gemeinsam-1 (Schwarz/Zinnober, schwer), C Astra-Logos 1–3 (marke/logo-astra-*.png) · A: gleiches Motiv wie die Einigung, aber nach DESIGN_STANDARD leicht und in der Akzentfarbe des Grundstils · Annahme ja (Motiv war Einigung) · Commit c937ed03.
- 2026-12-18 09:05 · **Profil / Sprache** (Bildschirm 7) · A Einstellungsliste mit Sprach-Blatt (v2 7-4), B gruppierte Einstellungen (7-2), C Instrument und Uhrzeit groß (7-3) · A: Einigung Claude + Astra Runde 2 (vertraute Liste, Sprachen in eigener Schreibweise, „Wie das iPhone · jetzt Deutsch“) · Annahme nein · Commit c937ed03.
- 2026-12-18 09:00 · **Fahrplan bis zum Auftritt** (Bildschirm 6) · A Wochen-Zeitachse mit Ziel-Tempo je Woche und Puffer-Woche (v2 6-3), B Countdown + Tempo-Leisten mit Prognose (6-2), C fünf Tempo-Treppen (6-4), D Tag für Tag (bisherige Fassung, Kern-RoadmapView) · A ab 14 Tagen bis zum Auftritt, darunter D: Einigung Claude + Astra Runde 2; Prognose (B) täuscht Genauigkeit vor; „erledigt“ nur bei Zieltempo (Astra-Auflage) · Annahme teils (Grenze 14 Tage = Claude) · Commit c937ed03, umschaltbar `-plan days`.
- 2026-12-18 08:55 · **Pult** (Bildschirm 1) · A „Heute dran“ + große leichte Tempo-Ziffer + Treppe (v2 1-2), B Tempo-Treppe als Held (1-3), C Abschnitts-Leiter (1-4), D Simply-Piano-Nachzeichnung (1-1) · A: Einigung Runde 1 · Annahme nein · Commit c937ed03.
- 2026-12-18 08:50 · **Abschnitts-Streifen** · A runde Balken mit Legende sauber/wackelig/offen (Kammerton-Entwurf), B Notensystem mit Kästchen gefüllt/schraffiert/leer (Volta, bisher) · A: so im gewählten Entwurf, leichter, Zustand zusätzlich über Legende und Bedienhilfe-Text · Annahme ja (Detail) · Commit c937ed03, B mit `-stil volta`.
- 2026-12-18 08:45 · **Grundstil** · A Kammerton (kühles Hellgrau, weiße Flächen, Blau #2A62EB, Readex Pro), B Volta (Weiß, Tomatenrot, Mona Sans), C Pianissimo (Violett/Rosa), D–F Astra Aqua Clara/Rubin/Nordlicht (Bilder: Apps/Notenpult/entwuerfe/v2/bilder/<Stil>/) · A: Einigung Claude + Astra nach Runde 2 (entwuerfe/abstimmung.md); Blau #2A62EB statt #2E6BFF für 5:1 Kontrast · Annahme nein · Commit c937ed03; B bleibt im Code (`NotenpultStyle.volta`, Startargument `-stil volta`).
- 2026-12-18 08:45 · **Kleine Überschriften** · A normale Schreibweise, B Versalien mit Sperrung (bisher) · A: DESIGN_STANDARD 3 verbietet Versal-Etiketten · Annahme nein · Commit c937ed03.

## Ältere Einträge

- 14.12.2026 19:00 Inhaber: App wird gebaut wie alle anderen (Auftrag „die letzten 23 Apps“).
- 14.12.2026 ~19:30 Annahme (Chat): Branchenführer = Simply Piano (Lern-App mit größter Verbreitung; Ultimate Guitar/GuitarTuna sind Bibliothek bzw. Stimmgerät, als Nebenleitbilder). Quelle: LEITBILD.md.
- 14.12.2026 ~19:30 Annahme (Chat): Eigene Nische (Apple 4.3) = Übe-Begleiter für die eigenen Noten, jedes Instrument: Notenblatt fotografieren → KI erkennt Tonart, Takt, Tempo, schwere Stellen → Übeplan in Abschnitten, Metronom mit Tempo-Leiter, Stimmgerät, Übe-Tagebuch. Keine eigenen Kurse/Liedbibliothek.
- 14.12.2026 ~19:30 Annahme (Chat): Arbeitsname „Notenpult“, Ordner Apps/Notenpult, Zweig claude/instrument-leitbild.
- 14.12.2026 ~19:30 Annahme (Chat): Nur das Notenblatt-Foto verlässt das Handy (Kernfunktion, Datenblatt); Tagebuch, Aufnahmen, Stimmgerät, Metronom auf dem Gerät.
- 14.12.2026 ~19:30 Annahme (Chat): Preis 4,99 €/Monat, 29,99 €/Jahr, 7 Tage Probezeit; frei: 1 Stück + Werkzeuge (Hürde „Preis“ bis vor Veröffentlichung).

- 2026-12-14 ~22:50 Wien · Name **NotaVolta** (statt Arbeitsname Notenpult): Einigung Claude + Astra in Runde 1 (Astra Platz 1; Claude-Favoriten Ripeto/Takto mit Verwechslungsgefahr Repeto/Taktina). Übernommen ohne Rückfrage (SOLL.md 19:40). Markenregister-Prüfung vor Einreichung als Hürde. Logo vorläufig „Wiederholungszeichen + Tempo-Treppe“ (Apps/Notenpult/marke/logo-gemeinsam-1.svg), Astra Runde 2 angefragt.
