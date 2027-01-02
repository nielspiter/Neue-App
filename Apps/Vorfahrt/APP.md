# Vorfahrt (Anzeigename „Etavo“) · Führerschein-Theorie

Projekt-id `fuehrerschein` · Zweig `claude/fuehrerschein-leitbild` · Konto 2.
Theorie lernen für Klasse B in Deutschland: Tagesetappe, Lernkasten, Übungsprüfung nach FeV Anlage 7 (Ersterwerb 30 Fragen/10 Punkte,
Erweiterung 20 Fragen/6 Punkte, zweimal 5 Punkte = nicht bestanden), belegter Lernstand (gesehene Fragen, Themen, Fehler) und erst ab der Hälfte der Fragen (höchstens 127) „Prüfungsreife (Schätzung)“ mit Vorbehalt, Schild-Kamera,
Übersicht der 58 wichtigsten Schilder. Datenblatt: `SOLL.md` Abschnitt 11.

## Wo steht was
- Fragen: `tools/fragen.py` (266 selbst geschriebene Fragen, DE + EN, `SCENES` = gezeichnete Kreuzungen). Kein amtlicher Katalog (Lizenz offen).
- Nachlesen: `tools/themen.py` (je Thema eine Seite, jeder Punkt mit Fundstelle, DE + EN).
- Schilder-Übersicht: `tools/schilder.py`, gezeichnet in `Sources/Views/SignView.swift`. Texte: `tools/texte.py` (8 Sprachen).
- `kern.*`-Texte ersetzen Texte des Kerns (Einmalkauf statt Abo, Anrede „Sie“) und bringen den Kern in die gewählte App-Sprache (`KernTexts`).
- Regeln, Reife, Plan: `Sources/Logic/Exam.swift`; laufende Prüfung: `ExamDraft.swift`; Lernstand und Gratis-Grenze: `Store.swift`.
- Markenzeichen: die Etappe als Straße (`Sources/Views/RoadView.swift`): eine Markierung = eine Frage, das gelbe Auto steht hinter der letzten
  Antwort. Fünf Straßen im Wechsel (`RoadForm`), `FinishStraight` = Zielgerade nach der Etappe, `PaywallRoad` = Bezahlseite. Schachbrett heißt Ziel.
  Übungsprüfungen (`ExamLanes.swift`): Ziellinie = erlaubte Fehlerpunkte, weniger Punkte = weiter vorn, bestanden liegt dahinter, höchstens 14,7 pt je Punkt
  (`LaneScale`); zwei falsche 5-Punkte-Fragen halten immer davor. Autos und Asphalt sind eigene, gerechnete Bilder. Tage: `DayGrid.swift`.
- Kauf: Einmalkauf, läuft im Code nie ab. Darum sagt die Bezahlseite „dauerhaft“, kein Ende beim Bestehen.
- Kreuzungen mit Reihenfolge: `JunctionView.swift`. Auflösung in der Übung (`QuestionBody.solved`): Frage, Urteil, dann die Reihenfolge; Nummer und Name am Auto,
  Zustände überall gleich (`AnswerBox`): in der Auflösung (`SolvedRow`) sind „Richtig gewählt“ (grün, Haken), „Übersehen“ (gelbbraun, Ausrufezeichen) und „Falsch gewählt“ (rot, Kreuz) getönte Blöcke mit Zeichen und Wort; nicht gewählte falsche Antworten bleiben ruhige Zeilen. Begründung bei Falschem und Übersehenem immer offen, sonst auf Tipp (Pfeil), ist alles richtig, steht die erste offen;
  das Urteil ist ein graues Band unter der Frage und enthält ohne Bild gleich den ersten Satz der Erklärung (`QuestionBody.tip`), darunter folgen die Antworten und „Thema nachlesen“;
  je Auto ein kurzer Satz, wenn die richtigen Antworten die Autos nennen (`JunctionView.reasons`, heute p35), sonst die Antworten. Unter einem Bild die ganze Zeile „Regel dazu“ (`RuleRow`);
  aufgeklappt folgt „Thema nachlesen“. Ist sie noch unter dem Rand, steht am Fuß „Regel dazu“ mit Pfeil (`RuleSight`). Im Kopf steht „8 von 15“, darunter die Straße über die ganze Breite (`RoadStrip`: gelber Streifen = beantwortet, Auto, ein weißer Strich je offener Frage). Schrift: Nata Sans.
- App-Texte nur in `tools/texte.py` ändern, dann das Skript laufen lassen (nie die `.strings` von Hand).

## Fachlicher Stand (geprüft 25.12.2026)
- Der Stand der Sammlung steht in der App unter „Themen“ (`questions.stand`): nach jeder fachlichen Durchsicht der Fragen anpassen.
- Übungsprüfungen ziehen jede Frage eines Teils gleich oft (`ExamRules.draw`, Test `testExamDrawsEveryQuestionEquallyOften`).
- FeV Anlage 7 (gesetze-im-internet.de/fev_2010/anlage_7.html): Ersterwerb 30 Fragen/10 Punkte, Erweiterung 20/6; zwei falsche 5-Punkte-Fragen = nicht
  bestanden, auch bei genau 10 Punkten (Test `testTwoFivesFailWithTenPoints`). Eine Prüfungszeit steht dort nicht: 45 Minuten heißen in der App „Übungszeit“.
- **Frist 1. Juli 2027:** Reform (BR-Drs. 365/26) mit 30 Fragen und höchstens 3 Fehlern. Bei Verkündung `ExamRules`, `exam.fiveRule`, `exam.stand`,
  `exam.fiveNote` und die Ziellinie anpassen. Liegt der Termin danach, steht der Hinweis offen auf „Prüfung“ (`ExamRules.mayChange`).
- § 19 Abs. 1 StVO: Kraftfahrzeuge nicht überholen ab Zeichen 151/156 bis über den Bahnübergang (Frage g06).

## Kern-Wünsche (nicht hier gebaut)
1. Bezahlseite `.calm`: Beispielpreis des Einmalkaufs ist fest 19,99 € (nur Testbau); die App soll ihn angeben können (hier 9,99 €).
2. Kern-Texte und KI-Antwortsprache sollen einer in der App gewählten Sprache folgen (hier über `config.texts` und `answer_language` gelöst);
   `languageName` im Proxy kennt Niederländisch und Polnisch nicht.
3. `CoreSettingsView`: Zeile „Abo kündigen“ ausblenden, wenn die App nur einen Einmalkauf hat (hier eigene Ich-Seite).
