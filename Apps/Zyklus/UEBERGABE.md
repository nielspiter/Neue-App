# Übergabe Zyklusbuch (Chat „1 App-Programmierung › Zyklus & Baby“, Konto 1) · Stand 14.12.2026

Auftrag: `koordination/start/zyklus.md` (cznay1). Projekt-id „zyklus“, Projektseite https://claude.ai/artifact/PY2xeB2Wor974HWYvf41ii#p-zyklus.
Grenze (fest): Gesundheitsdaten nur auf dem iPhone, keine Diagnose, nicht zur Verhütung, kein Schwangerschafts-Modus
(Geschwister-App „Schwangerschaft“). Arbeitszweig `claude/zyklus-leitbild` (von `claude/project-thread-hebc7k`).
Commits nur `[skip ci]`; nichts unter `scripts/` ändern; Kern nicht ändern; Regeln nur lesen (`git show origin/claude/project-thread-cznay1:<Pfad>`).

## Stand
- 14.12.: `LEITBILD.md` (Flo, Abgleich Clue; Funktionsliste F1–F19 mit jetzt/später/nie), `SOLL.md` (Menü Heute · Kalender ·
  [+ Eintragen] · Verlauf · Ich; Variante; Preis 35,99/6,99 vorläufig). Video-Auftrag (10 Links) in `docs/leitbild/videos/auftraege.md`;
  Auswertung landet in `docs/leitbild/videos/Zyklus/`.
- 14.12. (Nachfolge-Chat): Entwürfe fertig: `entwuerfe/` (Satz A `gen_a.py`, Satz B `quellen/b/` von einem zweiten Modell,
  Rangliste `rank.py` → `README.md`, `auswahl.html`). **Entwurfsseite (privates Artifact): https://claude.ai/artifact/M9YGakzTddWWj4ZoempDmc**
  Platz 1: Start-A1, Eintragen-A1, Leiste-A2, Kalender-A1, Verlauf-A1, Profil-B1, Gesamtbild-A1 (Leinen #F7F3EE, Pflaume #2B2233,
  Granat #A33A4A Periode, Salbei #3E8A80 fruchtbar). Leiste-A2 = Kern-`floating` (Pille + Eintragen-Knopf rechts), darum Platz 1.
  Wahl des Inhabers steht aus → bis dahin Platz 1.
- 14.12.: Bau begonnen: `Sources/CycleMath.swift` (Perioden aus Tagen, Zykluslängen ohne Ausreißer, Vorausschau Mittel der letzten
  6 Zyklen, Spanne bei Schwankung > 7 Tage, Eisprung −14, fruchtbar −5…+1, Verspätung, Phasen, Kalender-Projektion),
  `Sources/Models.swift` (SwiftData `DayLog`, `Flow`, 38 Merkmale in 8 Gruppen, `CycleSettings`, Schalter `FertileWindow.enabled`),
  `Tests/ZyklusTests.swift` (13 Fälle). Noch nie übersetzt (kein Mac, kein Swift hier).

## Meilensteine bis zur Veröffentlichung (Schätzungen „ca.“)
| Meilenstein | Datum | Status |
|---|---|---|
| Leitbild + Soll | 14.12.2026 | erledigt |
| Video-Auswertung eingearbeitet | ca. 16.12.2026 | wartet auf Video-Chat |
| Entwurfsseite Platz 1–4 | 14.12.2026 | erledigt |
| Erste Fassung gebaut (Platz 1), offline geprüft | ca. 18.12.2026 | offen |
| Prüflauf GitHub + Testversion TestFlight | ca. 21.12.2026 | offen |
| Rückmeldung des Inhabers eingearbeitet | ca. 8.1.2027 | offen |
| App-Store-Texte, Bilder, Datenschutz | ca. 15.1.2027 | offen |
| Freigabe nach Messlatte + Ja des Inhabers | ca. 22.1.2027 | offen |
| Veröffentlichung im App Store | ca. 31.1.2027 | offen |

## Offene Fragen an den Inhaber (bis zur Antwort gilt die Empfehlung)
- Fruchtbare Tage anzeigen (geschätzt, nicht zur Verhütung)? Empfehlung: ja (Frage `zyklus-fruchtbar` auf der Projektseite).

## Nächster Schritt
Bau mit Platz 1 weiter (Vorlage: Pulsbuch auf `claude/blutdruck-leitbild`, nie übersetzt – Kern-Schnittstellen selbst prüfen):
`project.yml`, `Recipe.swift` (Variante floating · counter · tiles · mittig · planThenMain · calm · calm · none · cards · outlined ·
capsule, solid · tinted · default, semibold), `ZyklusApp.swift`, `L10n.swift` mit Sprachwahl (SOLL Nachtrag 04:40), Ansichten Heute ·
Kalender · Eintragen · Verlauf · Ich, Bericht PDF/CSV (Kern `ReportPDF`), Erinnerungen, Texte in 8 Sprachen, PrivacyInfo, Symbol.
