# Übergabe KI-Chat / Nachgefragt (Konto 2)

Zweig: `claude/kichat-leitbild` (von hebc7k). Regeln: koordination/start/kichat.md, auftraege.md, SOLL.md Nachträge 14.12.

## Stand 14.12.2026 ~21:30 Wien
Erledigt: Leitbild, Soll, Proxy-Rezept askhelper (+5 Tests), Entwürfe v1 (5 Stile, je Bildschirm 5 Varianten, Platz 1 überall V2 „Rätselheft“,
zwei Bewerter einig, Gegenproben bestanden: entwuerfe/v1/bewertung.md), App-Gerüst (Sources, 8 Sprachen, 19 Tests, check_strings grün), erster Prüflauf angestoßen.
Offen: (1) CI-Ergebnis prüfen und Fehler beheben; (2) Astra-Runde (anfrage.txt Zeile frage-design-nachgefragt-entwurf-1) + Abstimmung bis 3 Runden;
(3) Platz-1-Aussehen (Rätselheft: Inclusive Sans/Arvo, #1F44D6/#FFD23F, 0 px Ecken, 3-px-Linien) in Sources/Style.swift und Views übertragen;
(4) Kern-Wünsche in APP.md (Tages-Gratiszähler, öffentliche Zustimmungs-Seite, Menü mit Wörtern bei großer Schrift); (5) TestFlight.
Hinweis: scripts/aktive_apps.txt enthält Nachgefragt (angehängt, andere Einträge bleiben, damit beim Einmischen nichts abgeschaltet wird).

## Nachtrag 14.12.2026 ~19:00 Wien
Prüflauf 49335268189 grün (Gerüst). Rätselheft-Aussehen eingebaut (44a38ce6: Style.swift, Parts.swift, eigene Schriften Inclusive Sans + Arvo, Polnisch-Titel in Systemschrift,
Menü „Fragen · Prüfen · Meine Zettel“). Zweiter Prüflauf mit diesem Commit. Vorläufiger Name „Klarilo“ (marke/), Umbenennung erst nach Astra.
Astra-Zeilen in anfrage.txt: frage-design-nachgefragt-entwurf-1, frage-marke-nachgefragt-1 (warten in der Schlange).

## Meilensteine (Schätzung)
| Meilenstein | Datum |
|---|---|
| Leitbild + Soll | 14.12.2026 (erledigt) |
| Entwürfe + Abstimmung Claude/Astra | 16.12.2026 |
| Erste Testversion (TestFlight) | 21.12.2026 |
| 8 Sprachen + Store-Texte | 23.12.2026 |
| Hürden erledigt, Einreichen (nach Ja des Inhabers) | 10.01.2027 |
| Veröffentlichung im App Store (Endziel) | 20.01.2027 |
