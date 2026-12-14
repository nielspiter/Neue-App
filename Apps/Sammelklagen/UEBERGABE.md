# Übergabe Restitu (früher „Mitklage“; Projekt-id sammelklagen)

Stand 15.12.2026 ca. 00:50 Wien · Konto 2 · Chat „… Sammelklagen (Teil 2)“ → Nachfolger „1 App-Programmierung › Sammelklagen (Teil 3)“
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

## Erledigt in Teil 2
- **Blindtest 1** (`entwuerfe/v2/blindtest-1.md`): Unter-Agent wählt Grundstil 1, Prüfen V4, Akten V3, sonst V2; Frage c **nicht bestanden** (Start ähnelte Zyklus).
- **Runde 2**: Grundstil 5 **„Tinte“** #1D3C8F (Empfehlung, Stilregister-Zeile noch eintragen), Fristen **V5 „Ein Satz“**; Platz 1 jetzt: Fristen V5, Prüfen V4,
  Verfahren V2, Fall V2, Akten V3, Bezahlseite V2, Ich V2 (`bilder/1..7`, `grundstil-5.png`). **Blindtest 2 bestanden** (ja/menschlich/nein, Start 80) –
  Auflagen für den Bau in `entwuerfe/v2/blindtest-2.md` (Pflicht).
- **Bau begonnen** `Apps/Restitu`: `Sources/Rules.swift` (VO 261/2004 inkl. Sturgeon-Halbierung, 2021/782 mit 4-€-Grenze und höherer Gewalt,
  181/2011, Fristen 30/14 Tage, Verjährung 3 J., Provision 30 %), `Tests/RulesTests.swift` (37 Fälle). Noch NICHT kompiliert (kein Mac; CI erst mit project.yml).
- Astra-Auftrag `frage-prio-design-sammelklagen-blind-1` (Runde-1-Bilder, anonym, Schlüssel `blind-schluessel-1.json`) auf cznay1 eingetragen;
  Läufe waren besetzt → Lauf starten, sobald kein „Konzept-Gegenlesen“ läuft (gh api … gegenlesen.yml/dispatches). Antwort: docs/qualitaet/gegenlesen/frage-prio-design-sammelklagen-blind-1.md.
- Offen bei Astra weiterhin: `frage-design-sammelklagen-entwurf-1` (eigene Astra-Entwürfe).

**Nachfolger:** „1 App-Programmierung › Sammelklagen (Teil 3)“ = session_017o49zCYbAnjicvenaYoeyy (gestartet 14.12. 22:29 UTC). Den Wecker umzustellen war
nicht freigegeben (neuer Wecker abgelehnt; der bestehende trig_018V1Zfa6vBo8bzPc73bYahn weckt weiter Teil 2). Bitte an die Steuerung: Wecker auf Teil 3 umstellen.
Bis dahin gilt: Weckt der Wecker Teil 2, macht Teil 2 nur dann weiter, wenn Teil 3 in den letzten 2 Stunden nichts auf den Zweig gepusht hat.

## Nächste Schritte (Teil 3)
1. Astra-Lauf anstoßen/abholen; weicht Astra von Platz 1 ab → Runde 3 (Astra-Entwürfe dazunehmen), sonst Platz 1 bleibt. Stilregister-Zeile „Tinte“ (cznay1).
2. Entwurfs-Frage `koordination/projektseite/fragen/sammelklagen-entwuerfe-v2.json` (Muster boerse-entwuerfe-v2.json; status erledigt, bild_repo auf
   `Apps/Sammelklagen/entwuerfe/v2/bilder/…`, zweig claude/sammelklagen-leitbild).
3. Bau `Apps/Restitu` fertig nach Paketlotse-Muster (Zweig claude/paket-leitbild: L10n.swift mit AppLang, RootView eigene Leiste, Profil-Sprachwahl):
   project.yml (Bundle com.nielspiter.restitu, Abos restitu.plus.yearly 19,99 / monthly 2,99, 7 Tage gratis), Recipe/Palette „Tinte“, Models (SwiftData Akte),
   Verfahren-Katalog `Resources/verfahren.json` (nur Felder mit Quelle; Aktenzeichen erst nach Prüfung des BfJ-Registers – Hürde Katalog-Quelle),
   Anschreiben-Vorlagen, 5 Reiter nach Platz 1 + Auflagen blindtest-2, Texte 8 Sprachen (scripts/check_strings.py), Proxy-Rezept `proxy/src/recipes/restitu.ts`
   (Bordkarte/Ticket lesen: Flugnr., Datum, Von/Nach, Preis), App in die aktive-Apps-Liste; Prüflauf (CI), TestFlight.
4. Videos weiter auf 45/75 (Video-Chat), neue Ergebnisse gegen Entwürfe prüfen.

## Meilensteine (Schätzung)
| Meilenstein | Datum | Schätzung |
| --- | --- | --- |
| Leitbild + Soll + Recherche | 14.12.2026 | nein (erledigt) |
| Design v2 + Blindtest bestanden, Astra-Abstimmung | 16.12.2026 | ja |
| Erste Testversion (TestFlight) | 23.12.2026 | ja |
| Rechtsprüfung (RDG, Haftung, US-Fassung), Markenprüfung Restitu | 15.01.2027 | ja |
| Einreichen bei Apple (nach Hürden und Ja) | 01.02.2027 | ja |
| Veröffentlichung im App Store | 15.02.2027 | ja |
