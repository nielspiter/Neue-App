# Pulsbuch · Design-Abstimmung Claude ⇄ Astra (SOLL.md Nachtrag 17:45 / 18:15)

Grundlage: Entwurfssatz C (`entwuerfe/c/`, Erzeuger `gen_c.py`, Bewertung `bewertung.md`).

## Runde 1 (blind) · 14.12.2026
- Claude + blinder zweiter Bewerter (Claude-Unter-Agent): Platz 1 je Bildschirm = Start „Protokollblatt mit heutiger Zeile“,
  Eintragen „Drei Felder, springt selbst weiter“, Menüleiste „Breiter Knopf über drei Reitern“, Verlauf „Protokoll mit Spalten
  Morgen und Abend“, Bericht „Vorschau des Arztblatts“ (knapp vor „Spannen-Diagramm“, 3,95 zu 3,90), Ich „Karteikarte oben“.
  Grundstil-Empfehlung: „Quecksilbersäule“ (Pflaume #5B2A6E + Honig #F2A93B, Sofia Sans Extra Condensed / Schibsted Grotesk / Azeret Mono).
- Astra: Auftrag `docs/qualitaet/gegenlesen/eingabe/design-pulsbuch-auftrag.md` + 16 Bilder (cznay1), Zeile
  `frage-design-pulsbuch-1` in `anfrage.txt`, Lauf eingereiht 14.12. ~15:25 UTC. In den Astra-Bildern ist die Empfehlung nicht
  markiert; Variantennummer = 1 Marktführer, 2–5 = Reihenfolge in `gen_c.py`. Ergebnis: `docs/qualitaet/gegenlesen/frage-design-pulsbuch-1.md`.
- **Astra Runde 1** (15:57 UTC, 0,58 $, `docs/qualitaet/gegenlesen/frage-design-pulsbuch-1.md`): Aufbau 2–2–4–2–2–2 nach
  Astra-Nummern = Start **Säule**, Eintragen Zahlenfelder (einig), Menüleiste 3 Bereiche + Hauptaktion (einig), Verlauf
  Morgen/Abend-Protokoll (einig), Bericht **Spannen-Diagramm**, Ich Messvorgaben (einig). Grundstil **Praxisblatt** mit Ziffern aus
  Stil 1. KI-Blindfrage: „Agentur“ (Sperrregel 4 bestanden). Berechtigte Fehlerfunde: Mittel 128/82 statt 129/82, 14.12.2026 ist
  Montag, gemeinsames Zielband 85–135 irreführend, Marktführer-Nachzeichnung versehentlich in unseren Farben.
- Mittel aller Bewerter Start: Säule 4,20 = Protokoll 4,20 (Gleichstand) → Astras Wahl übernommen (Markenzeichen Säule);
  Bericht: Spannen übernommen (Abstand 0,05 im Claude-Mittel, Astra 3,75 zu 3,15). Grundstil Praxisblatt übernommen.

## Runde 2 (Erwiderung) · 14.12.2026 ~16:55 UTC
- Verbesserte Platz-1-Fassung: `gen_c2.py` → `c2/entwuerfe.json`, Bilder `c2/praxis` (Empfehlung), `c2/saeule`, Astra-Blätter
  `c2/astra`. Stellungnahme im Auftrag `docs/qualitaet/gegenlesen/eingabe/design-pulsbuch-auftrag-2.md` (cznay1), Zeile
  `frage-design-pulsbuch-2`. Ergebnis: `docs/qualitaet/gegenlesen/frage-design-pulsbuch-2.md`.
