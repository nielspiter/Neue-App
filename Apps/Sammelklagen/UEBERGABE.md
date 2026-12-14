# Übergabe Restitu (früher „Mitklage“; Projekt-id sammelklagen)

Stand 14.12.2026 ca. 23:40 Wien · Konto 2 · Chat „1 App-Programmierung › Sammelklagen“ → Nachfolger „1 App-Programmierung › Sammelklagen (Teil 2)“
Zweig `claude/sammelklagen-leitbild` (von hebc7k). Ordner bleibt `Apps/Sammelklagen` (für den Bau: `Apps/Restitu` anlegen).
Wecker „Wecker › Sammelklagen (stündlich)“ neu: trig_018V1Zfa6vBo8bzPc73bYahn → Teil 2 (session_017o49zCK7JmW9FPBbFmLj6a). Der alte Wecker trig_01Dgvnmx5dXmgU1hBegHZKfp weckt noch Teil 1 (Löschen wurde nicht freigegeben); Teil 1 endet dann still. Verboten: send_message, send_later, ArtifactData, Workflow.

## Erledigt
- Leitbild (Konto 1: Catch/Settlemate, Verbandsklagen DE; Konto 2: Settlemate-Klagen, Flugärger/Flightright) – `LEITBILD.md` §1–7 (inkl. 19 Videos).
- Recherche-Mindestumfang Internet: `RECHERCHE.md` (73 Bewertungen, 61 Quellen, Funktionsliste mit Vergleich). Videos: 19 (docs/leitbild/videos/Mitklage/ auf cznay1).
- Soll `SOLL.md` §1–17: Verbandsklagen + Modul Fahrgastrechte (Flug/Bahn, Berechnung auf dem Gerät), P11–P15 nach Videos, Marke und Gestaltung, Design-Standard.
- Aufbau-Variante in docs/VARIANTEN.md (cznay1).
- Name **Restitu** (Einigung Claude + Astra) – `marke/NAME.md`, Astra-Antwort und -Logos in `marke/astra/`.
- Entwürfe: Runde 1/2 im alten Stil „Eingangsstempel“ (`entwuerfe/`, bleibt erhalten, gilt nicht mehr: DESIGN_STANDARD 23:25);
  **v2 nach Projektstandard** `entwuerfe/v2/` (auswahl-v2.html, bilder/, bewertung.md, Logos): 4 Grundstile – Empfehlung „Rückweg“ Schwarz #15171C
  auf #F6F7F9, SF Pro, Radius 22; Markenzeichen „Fristfaden“ und „Rückhol-Bogen“; Platz 1 = V2 auf allen 7 Bildschirmen (87–94); Logo `v2/logo-restitu.svg`.
  Stilregister-Zeile „Rückweg“ eingetragen (cznay1).

## Offen bei Astra (docs/qualitaet/gegenlesen/anfrage.txt auf cznay1)
- `frage-design-sammelklagen-entwurf-1` (Auftrag auf Standard + Restitu umgestellt) – Antwort erscheint als docs/qualitaet/gegenlesen/frage-design-sammelklagen-entwurf-1.md.

## Nächste Schritte (Teil 2)
1. Blindtest v2 nach DESIGN_STANDARD §4: Claude-Unter-Agent ohne Vorwissen (a leicht/modern wie Cal AI? b menschliches Studio oder KI-Standard? c ähnelt einer anderen App?)
   + Astra (neue Zeile `frage-prio-design-sammelklagen-blind-1` mit den v2-Bildern). Astras eigene Entwürfe dazunehmen, bis 3 Runden, Platz 1 übernehmen.
2. Entwurfs-Frage zum Ansehen: koordination/projektseite/fragen/sammelklagen-entwuerfe-v2.json (vorab freigegeben, status erledigt, Bilder `bild_repo`).
3. Bau `Apps/Restitu` nach Paketlotse-/Restlos-Muster: XcodeGen, Recipe, L10n 8 Sprachen + Sprachumschalter, Regeln VO 261/2004, 2021/782, 181/2011 mit Tests,
   Verfahren-Katalog JSON, Proxy-Rezept `restitu`, App in die aktive-Apps-Liste; Prüflauf, TestFlight.
4. Videos weiter auf 45/75 (Video-Chat), neue Ergebnisse gegen Entwürfe prüfen (SOLL.md 23:40).

## Meilensteine (Schätzung)
| Meilenstein | Datum | Schätzung |
| --- | --- | --- |
| Leitbild + Soll + Recherche | 14.12.2026 | nein (erledigt) |
| Design v2 + Abstimmung mit Astra, Platz 1 | 17.12.2026 | ja |
| Erste Testversion (TestFlight) | 23.12.2026 | ja |
| Rechtsprüfung (RDG, Haftung, US-Fassung), Markenprüfung Restitu | 15.01.2027 | ja |
| Einreichen bei Apple (nach Hürden und Ja) | 01.02.2027 | ja |
| Veröffentlichung im App Store | 15.02.2027 | ja |
