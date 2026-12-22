# Vorfahrt (Anzeigename „Etavo“) · Führerschein-Theorie

Projekt-id `fuehrerschein` · Zweig `claude/fuehrerschein-leitbild` · Konto 2.
Theorie lernen für Klasse B in Deutschland: Tagesetappe, Lernkasten, Übungsprüfung nach FeV Anlage 7 (Ersterwerb 30 Fragen/10 Punkte,
Erweiterung 20 Fragen/6 Punkte, zweimal 5 Punkte = nicht bestanden), Prüfungsreife als Spanne aus eigenen Antworten, Schild-Kamera,
Übersicht der 58 wichtigsten Schilder. Datenblatt: `SOLL.md` Abschnitt 11.

## Wo steht was
- Fragen: `tools/fragen.py` (253 selbst geschriebene Fragen, DE + EN, `SCENES` = gezeichnete Kreuzungen). Kein amtlicher Katalog (Lizenz offen).
- Schilder-Übersicht: `tools/schilder.py`, gezeichnet in `Sources/Views/SignView.swift`. Texte: `tools/texte.py` (8 Sprachen).
- `kern.*`-Texte ersetzen Texte des Kerns (Einmalkauf statt Abo, Anrede „Sie“) und bringen den Kern in die gewählte App-Sprache (`KernTexts`).
- Regeln, Reife, Plan: `Sources/Logic/Exam.swift`; laufende Prüfung: `ExamDraft.swift`; Lernstand und Gratis-Grenze: `Store.swift`.
- Markenzeichen: die Straße (`Sources/Views/RoadView.swift`) mit gelbem Punkt und Zielflagge.

## Kern-Wünsche (nicht hier gebaut)
1. Bezahlseite `.calm`: Beispielpreis des Einmalkaufs ist fest 19,99 € (nur Testbau); die App soll ihn angeben können (hier 9,99 €).
2. Kern-Texte und KI-Antwortsprache sollen einer in der App gewählten Sprache folgen (hier über `config.texts` und `answer_language` gelöst);
   `languageName` im Proxy kennt Niederländisch und Polnisch nicht.
3. `CoreSettingsView`: Zeile „Abo kündigen“ ausblenden, wenn die App nur einen Einmalkauf hat (hier eigene Ich-Seite).
