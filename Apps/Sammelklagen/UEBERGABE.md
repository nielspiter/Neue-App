# Übergabe Restitu (früher „Mitklage“; Projekt-id sammelklagen)

Stand 15.12.2026 ca. 00:50 Wien · Konto 2 · Chat „… Sammelklagen (Teil 2)“ → Nachfolger „1 App-Programmierung › Sammelklagen (Teil 3)“
Zweig `claude/sammelklagen-leitbild` (von hebc7k). Ordner bleibt `Apps/Sammelklagen` (für den Bau: `Apps/Restitu` anlegen).
Wecker „Wecker › Sammelklagen (stündlich)“ neu: trig_018V1Zfa6vBo8bzPc73bYahn → Teil 2 (session_017o49zCK7JmW9FPBbFmLj6a). Der alte Wecker trig_01Dgvnmx5dXmgU1hBegHZKfp weckt noch Teil 1 (Löschen wurde nicht freigegeben); Teil 1 endet dann still. Verboten: send_message, send_later, ArtifactData, Workflow.

## Stand 22.12.2026 ca. 13:00 Wien (Teil 2, Zugang 2 ist Besitzer)
- Auftrag 22.12. „Alle Apps prüfen, verbessern, nachprüfen“ (cznay1 koordination/pruefung-apps/ABLAUF.md, Zeile 16 Restitu „in Arbeit Z2“).
- Ablauf: Bau-Helfer setzt Aufgaben um → frischer Prüfer (Funktion) → frischer Prüfer (Design, Noten ohne Vorwissen, Ziel ≥ 9). Ergebnisse je Lauf in cznay1 koordination/pruefung-apps/nachpruefung/Sammelklagen.md.
- Läufe 1–3 gebaut und grün (bis 6377f32f2, 67 Tests). Läufe 4+5 (b637308e6, 30de7e765) noch nie gebaut (Mac-Läufer knapp; bei „not acquired by Runner“ rerun-failed-jobs). Lauf 6 beauftragt (falscher Text „fällt unter EU-Recht“ bei Flügen außerhalb, Haken nur bei erfüllten Gründen, Mehrzahl IT/ES, Fristband-Vorlesetext, Fristen-Zeile Bahn/Bus).
- Design-Noten: Lauf 1 8/7/6/7/5, Lauf 3 8/7/6/7/6. Kern-Wünsche (Bezahlseite, Einstellungen) an Steuerung gemeldet.
- Klagen-Liste wird nachgeladen von hebc7k Apps/Restitu/Resources/verfahren.json (bei Änderung `updated` erhöhen). BfJ-Register von hier gesperrt → P2 teilweise.
- TestFlight wartet auf App-Eintrag (koordination/APPLE_EINTRAEGE_ANLEITUNG.md Nr. 10). P7 (Rechtsprüfung) braucht Inhaber.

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

## Stand 15.12.2026 ca. 03:30 Wien (Teil 2 per Wecker; Teil 3 stand seit 23:44 wegen Nutzungsgrenze, hat keinen eigenen Wecker)
- Teil 3 hat gebaut: App-Gerüst, 5 Reiter (Tinte), Bordkarte auf dem iPhone, Akten, Anschreiben, Verfahren, Texte in 8 Sprachen.
  Prüflauf ba2b021c: **Bau erfolgreich**, 50/52 Tests grün; 2 Fehler = Zeitzonen-Versatz im Test `testCaseStepsAndDeadlines` → behoben (23bc1f69, Prüflauf wartet auf Mac).
- **Astra Runde 1** (`docs/qualitaet/gegenlesen/frage-prio-design-sammelklagen-blind-1.md`, cznay1): Wahl Fristen V2, Prüfen V4, Verfahren V2, Fall V2,
  **Akten V2 ohne Bogen** (Claude: V3), Bezahlseite V2, Ich V2; Grundstil **D Gelb** (mit Typografie A) statt Schwarz. Pflichtfragen: a **nein** (zu dicht),
  b menschlich, c **ja** (Zyklus) – deckt sich mit Claude Runde 1. Wichtige Einwände (Pflicht für den Bau): kein Zahlungsversprechen im Start-Satz
  (**erledigt**: „… hat noch 4 Tage, um auf Ihre Forderung über 400 € zu antworten.“ in 8 Sprachen), Leerzustand beim Erststart fehlt, „Sicherheit: hoch“ →
  „Diese Voraussetzungen sind erfüllt“, Verspätung nicht als „aus der Bordkarte gelesen“ (stammt aus Eingabe/Flugdaten), IBAN im Brief nicht maskiert
  kopieren bzw. klar sagen, was übergeben wird, Land als eigener Filter, Inkasso-Satz aus Akten streichen, Name „söp“ → vermutlich jetzt
  „Schlichtungsstelle Reise & Verkehr“ (prüfen, dann Text/Link anpassen).
- 04:10 Wien: Prüflauf 23bc1f69 **grün** (Bau + alle Tests). „Gelesen“ → „Ihre Angaben“, „Sicherheit: hoch“ → „Voraussetzungen erfüllt / hängt noch von der Ursache ab / eher unsicher“ (8 Sprachen). Astra-Lauf für Runde 2 gestartet (03:08 UTC).
- **Astra Runde 2** eingereicht: `frage-prio-design-sammelklagen-blind-2` (Start „Ein Satz“ blau vs. gelb, Tinte-Bildschirme, Akten-Wahl). Ein Lauf war gerade aktiv →
  nach dessen Ende Lauf starten (`gh api -X POST repos/nielspiter/neue-app/actions/workflows/gegenlesen.yml/dispatches -f ref=claude/project-thread-cznay1`,
  nur wenn keiner läuft). Antwort entscheidet Blau/Gelb und Akten V2/V3; danach Platz 1 endgültig.
- Astras eigene Entwürfe (`frage-design-sammelklagen-entwurf-1.md`, 73 KB) liegen vor, noch nicht ausgewertet.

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
