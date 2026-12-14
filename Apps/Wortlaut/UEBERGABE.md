# Übergabe Wortlaut (Gesprächs-Mitschrift) · Stand 14.12.2026

Bau-Chat „1 App-Programmierung › Mitschrift (Konto 2)“, übernommen von Konto 1 (Zugang 1) am 14.12.2026 auf Anweisung des
Inhabers (docs/abstimmung/an-zweiten-zugang.md auf cznay1, Nachtrag „Konto 2 übernimmt die Hauptarbeit“).
Zweig `claude/mitschrift-leitbild` (abgezweigt vom Sammelzweig `claude/project-thread-hebc7k`), App-Ordner `Apps/Wortlaut`.
Verfahren: `docs/LEITBILD_VERFAHREN.md` (cznay1). Aufnahme und Abschrift nur auf dem iPhone, nichts verlässt das Gerät.
Commits nur `[skip ci]`; kein Mac-/CI-Lauf ohne Ja des Inhabers (Regel 10.12.); nichts unter `scripts/` ändern; kein Wochenabo.

## Erledigt
- Schritt 1–2 (Konto 1): `LEITBILD.md` – Leitbild **Otter**, Abgleich Whisper Notes und Apple Sprachmemos. 6 Video-Links in
  `docs/leitbild/videos/auftraege.md` (Block 14.12. „Gesprächs-Mitschrift“), Auswertung durch den Video-Chat steht aus.
- Schritt 3 (Konto 1): `SOLL.md` – Menü Gespräche · Ordner · [● Aufnehmen] · Suche · Ich; Abschrift mit Apples Spracherkennung
  auf dem Gerät; Zusammenfassung nur mit Apples Modell auf dem Gerät; kein Proxy-Rezept.
- Schritt 4, Satz A (Konto 1): `entwuerfe/quellen/a/satz-a.html` – 16 Entwürfe (je Bildschirm A1/A2: Start, Aufnahme, Abschrift,
  Leiste, Ordner/Suche, Bezahl, Ich, Gesamt).

## Läuft gerade (Konto 2)
- Satz B (zweites Modell, unabhängig) → `entwuerfe/quellen/b/satz-b.html`.
- Danach: Bilder rendern (`entwuerfe/bilder/`), Rangfolge Platz 1–4 in `entwuerfe/README.md`, Seite `entwuerfe/auswahl.html`
  als privates Artifact veröffentlichen, Link hier und in der Meldung.

## Offen (Reihenfolge)
1. Entwurfsseite fertig + veröffentlicht (s. o.).
2. Bauen mit Platz 1 als vorläufiger Wahl: App-Gerüst nach `docs/NEUE_APP_HINZUFUEGEN.md` (XcodeGen, `Recipe.swift`, `T()`,
   DE+EN), eigene Aufnahme-Ansicht (Kern bleibt unverändert), `SFSpeechRecognizer` mit `requiresOnDeviceRecognition`.
3. Offline prüfen (check_strings, kernimport, Quelltext-Wächter); Prüflauf erst mit Ja des Inhabers.
4. Videos auswerten lassen (Reiter-Namen, Bezahlseite des Leitbilds), Preise nach Handbuch Teil E.
