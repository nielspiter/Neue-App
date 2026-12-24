# Medizin-Wissen (Arbeitsname „Lernvisite“)

Foto rein: eigenes Lernmaterial (Skript, Folie, Lehrbuchseite). KI-Auswertung raus: Karteikarten und Prüfungsfragen mit Erklärung und Quelle.
Lernen mit Wiederholung im Abstand und Prüfungs-Fahrplan. Keine Diagnose. Zielgruppe: Medizin- und Pflege-Studierende, Azubis in Gesundheitsberufen.
Leitbild AMBOSS (LEITBILD.md), Soll SOLL.md. Zweig claude/medizinwissen-leitbild. Projekt-id medizinwissen.

## Aufbau (Bau-Fassung 1, 14.12.2026)
Name in der App „TintaTempo“ (Abstimmung Claude + Astra Runde 1, marke/ABSTIMMUNG.md). Grundstil „Leicht · Klee“ (Palette.swift).
Menü: Lernen · Üben · Foto · Skripte · Ich (Leiste `.dock`, Foto-Knopf in der Mitte). Einstieg `.planThenMain` (Fragebogen: Fach, Prüfung, Minuten → PlanView).
Start: große Zahl fälliger Karten + Minuten-Plan, Stapel-Kante, Prüfungs-Lineal. Lernen: Karte mit Quellen-Kante (Foto antippbar), Fallfrage mit 5 Kästchen ohne Kastenrahmen,
Knöpfe Nochmal/Unsicher/Sicher (Repetition.swift, Kästchen 0/1/3/7/14/30/60 Tage, vor der Prüfung verkürzt). Skripte: Fächer-Regal (Buchrücken, Anteil sicher gewusst).
Ergebnis: „Vom Foto zum Stapel“ mit Zählern, Vorschau, rot markierte Karten zum Prüfen. Ich: Prüfungstermin, Tagesziel, Sprache (Wie das iPhone + 8), Kern-Einstellungen.
Daten: Foto geht zur Auswertung an den Proxy (Rezept medizinwissen.ts, Patientenfelder werden vorher geschwärzt); Stapel, Fotos und Lernstand nur auf dem Gerät (SwiftData).
App-Symbol: Astra B (Aufnahme-Ecken + angekreuzte Antwort), Abstimmung Runde 1.

## Stand 24.12.2026
- Üben (Practice.swift, PracticeView, ExamView): Prüfung auf Zeit (90 s je Fallfrage, ab 5 Fragen), eigene Runden nach Fach, Stapel, Lernstand, Art.
- Skripte: Suche, Stapel ohne Foto, eigene Karten, Karten nachträglich ändern oder löschen, Anhängen an einen Stapel.
- Fundstelle: SourceFinder sucht das Zitat auf dem iPhone im Foto und markiert es. Protokoll `Review` trägt Lernpuls und Fehlerspur.
- Gratis: 3 Auswertungen insgesamt (nicht je Monat) und 1 Prüfung auf Zeit; Lernen, Üben und Lernplan sind immer gratis. Premium: beliebig viele Auswertungen und Prüfungen.
- Hauptknöpfe in Tinte, Grün nur für richtig und Fortschritt. Beispielstapel in DE und EN, Fachangaben geprüft (Quellen in SampleDeck.swift).
