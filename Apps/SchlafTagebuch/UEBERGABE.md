# Übergabe Schlaf-Tagebuch (Bau-Chat Konto 2) · Stand 14.12.2026

Auftrag: Leitbild-Verfahren (`docs/LEITBILD_VERFAHREN.md` auf `claude/project-thread-cznay1`, Tabelle Nr. 10, Rang 13).
Rahmen: Schlaf-Tagebuch, sanfter Wecker, Verlauf; keine Meditations-Inhalte, keine Diagnose (kein Medizinprodukt),
Daten bleiben auf dem Gerät. Zweig `claude/schlaf-leitbild` (vom Sammelzweig `claude/project-thread-hebc7k`), Commits nur `[skip ci]`.

## Stand (14.12.2026)
- Ruhepause der Steuerung beendet („Weiter“, ca. 00:54 UTC).
- Schritt 1–2: `LEITBILD.md` fertig (Leitbild **Sleep Cycle**; App Store/Hilfeseiten gesperrt → Teile „vermutet“).
- Schritt 3: `SOLL.md` (Arbeitsname **Nachtbuch**; Menü Nacht · Tagebuch · [Gute Nacht] · Verlauf · Ich; keine Messung,
  keine Diagnose, nichts verlässt das iPhone; Vorsprung: Schlafprotokoll als PDF für den Arzttermin; Preis 35,99 €/Jahr, 8,99 €/Monat).
- Schritt 4: Entwurfsseite **https://claude.ai/artifact/LzdMXvfUohh24rmtZTf4QZ** (Quelle `entwuerfe/auswahl.html`, Text `entwuerfe/README.md`;
  Satz A dieser Chat in `quellen/a/` (Generator lag im Scratchpad, Ergebnis-HTML im Repo), Satz B zweites Modell in `quellen/b/`).
  Platz 1: Start-B1, Ablauf-B1, Leiste-A1 (in den Farben von B1), Tagebuch-B1, Verlauf-B1, Profil-B1, Gesamtbild-B1
  (Creme #FBF3E8, Terrakotta #C4552B, Salbei #4F7F68, Nachtkarte #3A2630, Serifen-Überschriften). Wahl des Inhabers steht aus.
- FRAGE Mikrofon-Messung gemeldet (Empfehlung: nein, nur Tagebuch + Wecker) → so wird gebaut.
- Aufbau-Variante (Vorschlag, mind. 8 von 15 anders als jede vergebene Zeile): dock · segments · tiles · mittig · planThenMain ·
  calm · rings · none · stepper · outlined · rounded, solid · grouped · default/serif, heavy. Eintrag in VARIANTEN.md macht Zugang 1.

## Nächster Schritt
1. Bauen mit Platz 1 (Ordner `Apps/SchlafTagebuch`, Anzeigename Nachtbuch, Bundle `com.nielspiter.nachtbuch`): Recipe, Modelle,
   Wecker (Ton sanft ansteigend bei offener App + Mitteilung als Sicherung; AlarmKit ab iOS 26 später), Morgen-Eintrag, Tagebuch,
   Verlauf, Ich mit PDF-Protokoll, Tests, Texte DE/EN, screenshots.txt, Symbol, Datenschutzseiten.
2. Offline prüfen (check_strings), Push mit [skip ci]. Ein Prüflauf erst für die fertige Testversion (Ja der Steuerung).

## Offene Fragen / Gedanken
- Mikrofon-Messung (FRAGE 14.12., Empfehlung nein).
- Menünamen und deutsche Preise von Sleep Cycle am echten iPhone prüfen.
- Sicherungs-Wecker: AlarmKit (iOS 26) wäre zuverlässiger als eine Mitteilung; API-Stand in der CI-Xcode-Fassung erst prüfen.
