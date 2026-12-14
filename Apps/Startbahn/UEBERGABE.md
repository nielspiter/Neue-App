# Übergabe Flug-Tracker (Arbeitsname „Startbahn“) · Stand 14.12.2026 (Abend, Konto 2)

Startauftrag `koordination/start/flugtracker.md` (cznay1). Projekt-id `flugtracker`, Projektseite …PY2xeB2Wor974HWYvf41ii#p-flugtracker.
Zweig `claude/flugtracker-leitbild` (von `claude/project-thread-hebc7k`), Commits `[skip ci]`. Entscheidungen: `koordination/entscheidungen/flugtracker.md`.
Wecker „Wecker › Flug-Tracker (stündlich)“ legt die Steuerung an – keinen eigenen anlegen.

## Stand
- Leitbild **Flighty** (`LEITBILD.md`, Suchauszüge 14.12.). Soll (`SOLL.md`) mit eigenem Nutzen **Fluggastrechte-Prüfer EU 261**, Logbuch, Umsteige-Zeitstreifen; „Kein KI-Look“.
- Entwürfe Runde 1 (`entwuerfe/`, 5 Grundstile, 6 Bildschirme × 4); Platz 1 = Variante A je Bildschirm im Stil **Bordkarte** (`bewertung.md`).
- Blindprüfung durch Unter-Agent: Ergebnis in `entwuerfe/abstimmung.md`. Astra: Zeile `frage-design-flugtracker-1` in `docs/qualitaet/gegenlesen/anfrage.txt` (cznay1).

## Stand 14.12.2026 17:55 Wien (Ende Teil 1)
- Astra-Zeile `frage-design-flugtracker-1` steht in `anfrage.txt`; ein Gegenlesen-Lauf (49339915189) war um 16:50 UTC in der Schlange → Ergebnis
  `docs/qualitaet/gegenlesen/frage-design-flugtracker-1.md` abholen, nie parallel einen Lauf starten (auftraege.md 20:20).
- Projektseite, Fragen `flugtracker-entwuerfe` (erledigt) und `flugtracker-flugdaten` (offen), Hürden, Stilregister, Video-Auftrag: alles auf cznay1.
- Nachfolger-Chat: „1 App-Programmierung › Flug-Tracker (Teil 2)“, Wecker auf ihn umgestellt.

## Nächste Schritte (in dieser Reihenfolge)
1. Astra-Ergebnis lesen (`docs/qualitaet/gegenlesen/frage-design-flugtracker-1.md`), Runde 2 falls nötig, `abstimmung.md`.
2. App-Gerüst bauen wie `Apps/Paketlotse` (Zweig claude/paket-leitbild): project.yml, Recipe, L10n mit Sprachauswahl (8 Sprachen),
   Models (Flight, Airport-Tabelle mit Koordinaten), `FlightDataSource` (Protokoll; `SampleFlightSource` Beispieldaten), `Eu261.swift` (Rechner + Tests),
   Bildschirme Start/Hinzufügen/Detail/Rechte/Logbuch/Ich, Schriften Hepta Slab + Geist (OFL), Tests.
3. Entwurfs-Frage `fragen/flugtracker-entwuerfe.json` (vorab freigegeben, Status „erledigt“ nach Abstimmung).
4. Video-Auftrag (docs/leitbild/videos/auftraege.md), Store-Texte 8 Sprachen, Prüflauf, TestFlight.

## Meilensteine (Schätzung)
| Meilenstein | Datum |
|---|---|
| Leitbild + Soll | 14.12.2026 ✓ |
| Entwürfe + Abstimmung | 15.12.2026 |
| App-Gerüst mit Beispieldaten + EU-261-Rechner | 17.12.2026 |
| Testversion (TestFlight) | 21.12.2026 |
| Flugdaten-Schnittstelle (nach Ja zu Kosten) | 08.01.2027 |
| Einreichung App Store (nach Ja des Inhabers) | 20.01.2027 |
