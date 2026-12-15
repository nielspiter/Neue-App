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
- **Astra Runde 2** (21:38 UTC, `frage-design-pulsbuch-2.md`): einig bei Heute (Messsäule), Eintragen, Verlauf, Bericht
  (Spannen + PDF-Vorschau), Ich, Grundstil **Praxisblatt** (endgültig, Astra zieht „Quecksilbersäule farblich SmartBP“ zurück).
  Graustufen: 5 × „klar andere App“. Einziger Streitpunkt: Menüleiste mit 4 Wortreitern verfehlt die Aufbau-Sperrregel (2/6) →
  Astras Lösung übernommen: unten **Heute · Verlauf · Bericht**, „Einstellungen“ oben rechts (4/6).
- Die 6 Schlussänderungen Astras sind umgesetzt (14.12. ~23:55 Wien, CI 49411139945): (1) mmHg bei Oben/Unten, Puls „/min“;
  (2) Menüleiste wie oben; (3) Verlauf: jede Einzelmessung antippbar (›), Stichworte/Notiz sichtbar, Mehrfachmessungen alle
  gelistet; (4) Bericht: zwei getrennt beschriftete Ziellinien („Ihr Ziel oberer/unterer Wert“), Legende Morgens/Abends;
  (5) Durchschnitt je Tageszeit mit Anzahl; 30/90 Tage gleiche Spannen-Darstellung mit schmaleren Balken; (6) Ich: „Von Ihnen
  selbst eingetragen.“ Astra: „Nach den sechs genannten Änderungen würde ich die Design-Abstimmung abschließen.“
  → **Abstimmung abgeschlossen, Platz 1 gilt als vorab freigegeben (SOLL 18:15 A).** Keine Runde 3 (Kosten gespart).

## Runde 3 · Projektstandard Design (Inhaber 14.12. 23:25, Vorrang vor Praxisblatt) · 15.12. ~02:45 Wien
- Praxisblatt verstößt gegen den Standard (Schreibmaschinen-Titel = Serifen, dicke Rahmen, Etiketten) → neu `gen_c3.py` → `c3/`:
  gleicher abgestimmter Aufbau, 3 Akzent-Kandidaten auf #F6F7F9, weiße Karten r20, SF Pro / SF Pro Rounded, Pillen-Knöpfe:
  A Himbeere #C2255C (Familie frei), B Monochrom Schwarz (Familie mehrfach vergeben), C Schwarz + Gelb sparsam.
- Blinder Claude-Prüfer: Rang B > A > C; alle drei „KI-Standard“ (Pillen über volle Breite, Chip-Reihe, Titel + graue Unterzeile,
  „ZULETZT“ in Großbuchstaben, viele „·“); A: Rot wirkt bei Blutdruck wie Alarm; C: Gold-Kontrast zu schwach. Graustufen 5 × „klar
  andere App“. Er möchte „Ich“ wieder als 4. Reiter (widerspricht Astra Runde 2 → Astra-Lösung bleibt, Sperrregel 2).
- Vorläufig gebaut (CI 49440493822): Grund/Karten/Schrift nach Standard, Hauptknopf **schwarz**, Himbeere nur sparsam (Säule,
  aktiver Reiter, Auswahl), Nebenschrift dunkler #4B5563. Astra Runde 3: `frage-design-pulsbuch-3` (eingereicht 01:40 UTC).
- Offen nach Astra: endgültiger Akzent, Großbuchstaben-Zeilen und „·“-Trenner reduzieren, Bericht-Legende kürzen,
  Mindestschrift 15 pt überall prüfen.
- **Astra Runde 3** (01:45 UTC, `frage-design-pulsbuch-3.md`): Platz 1 **A Himbeere** („Ja, einig“), keine weitere Stilrunde.
  Verbindlich: Himbeere = Bedienung/Auswahl (Knöpfe, aktive Filter, Reiter-Strich, Schalter, Links), **Messdaten neutral**
  (Säule, Balken, Eingabefokus dunkelgrau #374151). Graustufen 5 × „klar andere App“. Hinweis: mehrere Punkte aus Runde 2 fehlten
  nur in den Entwurfsbildern (App hatte sie schon: Einheiten, Anzahl, Pfeile) – Bilder künftig aus der App erzeugen.
- Umgesetzt (CI 49448521244): Farbregel; Ziel als eigene Zeile „Ihr eingetragenes Ziel: unter 135/85 mmHg“; Skala 15 pt, Achse
  14 pt, Ziel-Beschriftungen 15 pt, Nebengrau #4B5563; Abstand vor dem PDF-Knopf; Einstellungen als eigene Seite mit Titel
  „Einstellungen“ und „Fertig“. **Abstimmung zum Projektstandard abgeschlossen.** Blinder Claude-Prüfer bevorzugte B (Monochrom);
  Astra-Wahl A gilt (Familie frei, Alarm-Anmutung durch neutrale Messdaten behoben).
