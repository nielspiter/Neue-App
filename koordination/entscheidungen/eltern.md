# Entscheidungen Getrennte Eltern (App „Pendelplan“, Projekt-id eltern)

## Entscheidungsweg ab 18.12.2026 (Format ENTSCHEIDUNGSWEG.md: Datum · Frage · Alternativen · gewählt + Begründung · Annahme · umgesetzt in)
Neueste oben.

- 2026-12-18 18:20 Wien · **Fehler im Foto-Lauf: Ausgaben-Bildschirm leer; Kalender zu schwer** · A Knopfreihe fest statt ViewThatFits im unteren Rand + Kalender mit Tönungen / B nur melden · **A**, Fotos bestätigen beides, Testversion 266 nachgeschoben · Commit 2e50dc8d

- 2026-12-18 15:20 Wien · **TestFlight** · ungefragt hochgeladen (ENTSCHEIDUNGSWEG Nr. 4) · Testversion 262, Lauf 50308580220 · Vorstellung: `Apps/Pendelplan/VORSTELLUNG.md`
- 2026-12-18 12:20 Wien · **Übersetzungen gegenlesen ohne freie Modelle (gesperrt)?** · A warten / B Claude-Unteragent als Zweitprüfer · **B** – 37 echte Fehler behoben (FR einheitlich „tu“, Fachbegriffe IT/NL/PL); Muttersprachler-Prüfung vor Einreichung empfohlen · Annahme ja

Vollständige Begründung je Bildschirm: `Apps/Pendelplan/BEGRUENDUNG.md` (Zweig claude/eltern-leitbild).

- 2026-12-18 09:40 Wien · **Schulferien ohne KMK-Zugang?** · A nur Hinweis + eigene Eingabe (bisher) / B Sommerferien 2027 aus übereinstimmenden Ferienportalen / C alle Ferien aus Portalen ungeprüft · **B** – Sommer ist für die Betreuungsteilung am wichtigsten und in 3 Quellen gleich; übrige Ferien selbst eintragen, Prüfung gegen KMK in FUER_NIELS · Annahme ja · `Resources/Schulferien.json`, Commit eaf20b1d
- 2026-12-18 09:30 Wien · **App-Symbol im neuen Stil?** · A „Pendel“ (Pille Aprikose/Iris mit Übergabe-Strich) / B „Wochen“ (7 Kapseln 3+4) / C „Zwei Kreise“ / D alt „Lochrand“ (Fahrkarte) · **A** – gleiches Bild wie die Leiste auf „Heute“, weiß und leicht, bei 60 px klar; D verstößt gegen den Standard (schwer, Fahrkarte) · Annahme ja · Bilder `Apps/Pendelplan/marke/symbole-v2/uebersicht.png`, Commit eaf20b1d
- 2026-12-18 09:20 Wien · **Grundstil nach DESIGN_STANDARD (Zeitkarte hatte Stempel, Lochung, 3-px-Ecken, Versalien, Zusatzschriften)?** · L1 „Leicht Duo“ (Aprikose #F47B3B + Iris #4F6BED nur für die zwei Zuhause, Bedienung schwarz) / L2 „Ton-in-Ton“ (nur Iris + Tönung, Schraffur für B) / L3 „Zeitkarte-Farben leicht“ (Koralle + Kobalt) · **L1** – Blindprüfung (Claude-Unteragent, Cal-AI-Maßstab) 82 vs. 66 vs. 58: „leicht, wie ein Design-Studio“; L2 wirkt, als sei das andere Zuhause zweitrangig; L3: Rot wirkt wie Vorwurf, Knopf = Farbe des anderen Elternteils. Übernommen: Schraffur für B, neutrale graue Schildchen, beide Anteile gleich gewichtet. Koralle (Calendula) und Kobalt (Kilovia) waren zudem vergeben · Annahme ja (Astra ohne Guthaben) · Bilder `Apps/Pendelplan/entwuerfe/v2/bilder/*-L1|L2|L3.png`, Code `Sources/Style.swift`, Commit eaf20b1d
- 2026-12-18 09:20 Wien · **Heute: Variante A (Satz + 14-Tage-Leiste) oder B (Wochenkacheln + Statuskarte)?** · **A** – beantwortet „Wo sind die Kinder?“ sofort; B als Alternative vorbereitet (`entwuerfe/v2/bilder/heute-b-L1.png`) · Annahme ja
- 2026-12-18 09:20 Wien · **Ausgaben: A (Ausgleich groß + Belege) oder B (zwei Kacheln + Kategorien)?** · **A** – Ausgleich steht im Mittelpunkt, Belege nachvollziehbar; B zeigt den Betrag doppelt · Annahme ja · `entwuerfe/v2/bilder/ausgaben-b-L1.png`
- 2026-12-18 09:10 Wien · **Zusatzschriften Alata/Mukta/Anonymous Pro behalten?** · A behalten / B SF Pro + SF Pro Rounded (Zahlen) · **B** – Standard verlangt Systemschrift/moderne Grotesk; kleinere App, Dynamic Type sauber · Annahme ja · Commit eaf20b1d

| Datum | Art | Entscheidung | Begründung |
|---|---|---|---|
| 2026-12-14 19:00 | Inhaber | App wird gebaut wie alle anderen (Auftrag „die letzten 23 Apps“) | Auftrag |
| 2026-12-13 | Inhaber (über Steuerung) | Kein Teilen über iCloud/Server; alle Daten nur auf dem Gerät; Austausch nur per selbst ausgelöstem Export (PDF/Nachricht) | Inhaber |
| 2026-12-14 17:45 | Annahme A1 | Leitbild OurFamilyWizard; deutsche Feinheiten (Wechselmodell, Ferien, Kindergeld) aus Elterntakt/Coping | US-Marktführer (4,5★/30.200), in DE kein Führer |
| 2026-12-14 17:45 | Annahme A2 | Arbeitsname „Pendelplan“, Ordner Apps/Pendelplan | im Repo frei, beschreibt das Pendeln der Kinder |
| 2026-12-14 17:45 | Annahme A3 | Kein Chat/keine Nachrichten zwischen Eltern; jeder führt sein eigenes Buch; Export PDF mit Prüfsumme/.ics/Text | ohne Server keine Zustellung; Inhaber 13.12. |
| 2026-12-14 17:45 | Annahme A4 | Gratis: Plan, Heute, Kinder-Infos; Plus 3,99 €/Monat, 29,99 €/Jahr, 7 Tage gratis | OFW 150–300 $/Jahr, Elterntakt 6,99 €/Monat; nur ein Elternteil zahlt |
| 2026-12-14 17:45 | Annahme A5 | Nie „gerichtsfest“ werben; „geordnet und nachvollziehbar“, Hinweis „keine Rechtsberatung“ | DE-Recht, Hürde H1 |
| 2026-12-14 17:45 | Annahme A6 | KI nur für Dokumentfotos (Elternbrief → Termine, Beleg → Ausgabe), keine Kinderfotos | Datensparsamkeit, Kern „Foto rein, KI raus“ |
| 2026-12-14 21:00 | Annahme A5 | Name „Pendelplan“ fällt nach SOLL 19:50 durch (deutsch); Claude-Platz 1 „Tando“ (vorläufig, bis Astra-Abstimmung), Ordner bleibt Apps/Pendelplan | international, 8 Sprachen gleich; Marken in fremden Klassen (Apps/Pendelplan/marke/NAMENSPRUEFUNG.md) |
| 2026-12-14 21:00 | Annahme A6 | Empfohlener Grundstil „Zeitkarte“ (Koralle/Kobalt, Alata/Mukta/Anonymous Pro), bis Abstimmung mit Astra | Fahrplan-/Pendler-Bild passt zur Markenidee, zwei gleichwertige Farben = keine Partei |
| 2026-12-14 21:30 | Annahme A7 | Datenschutz-Satz „Plan, Ausgaben und Kinder-Infos bleiben auf diesem iPhone. Nur Fotos von Briefen und Belegen gehen kurz zur Auswertung.“ statt „Alles bleibt …“ | ehrlich (Fotos gehen zur KI), check_strings A17 |
| 2026-12-14 21:30 | Annahme A8 | Testwoche mit lokaler Erinnerung am 5. Tag (Bezahlseite zeigt das) | ehrliche Bezahlseite |
| 2026-12-15 03:00 | Abstimmung Claude + Astra (vorab freigegeben) | Name **Alternio** (ersetzt Arbeitsnamen Pendelplan/Tando; Ordner bleibt Apps/Pendelplan); Untertitel DE „Mein Betreuungsplan“, EN „My Parenting Time Planner“ | 3 Runden; Kalenduo wegen Einwand „hoch“ (klingt nach geteiltem Kalender) raus; Apps/Pendelplan/marke/NAME.md |
| 2026-12-15 03:00 | Abstimmung Claude + Astra (vorab freigegeben) | Grundstil Zeitkarte (mit Kontrast-Korrekturen); Platz 1: heute/assistent/kinder/bericht/ich = Claude v2, ausgaben/bezahl = Astra X, foto = Astra-Hybrid | 2 Runden; entwuerfe/abstimmung-ergebnis.md |
