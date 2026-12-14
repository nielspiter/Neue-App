# Zutatenklar: Übergabe

Stand 14.12.2026 (Nachfolger-Chat) · Konto 1, Chat „1 App-Programmierung › Zutatenklar“ · Zweig `claude/zutatenklar-leitbild` (von `claude/project-thread-hebc7k`,
Arbeit von Konto 2 aus `claude/zugang2-zutatenklar-nah` eingemischt: neue Oberfläche hinter Schalter, Einstellungs-Zeile, 168 Tests).
Projektseite: https://claude.ai/artifact/PY2xeB2Wor974HWYvf41ii#p-zutatenklar · Entscheidungen: `koordination/entscheidungen/zutatenklar.md` (cznay1).

## Wo es steht (14.12.2026, ca. 14:30 Wien)
- Bau Platz 1 im Code (SOLL.md Abschnitt 15): Start mit großer Kamera-Fläche, Leiste Prüfen · Verlauf · [Kamera] · Lexikon · Profil
  (neue Oberfläche ab Werk an), Ergebnis mit großem Urteil und zwei Gruppen, acht Sprachen (DE, EN, FR, ES, IT, PT, NL, PL),
  Sprachauswahl Profil → Sprache (`AppLanguageChoice` in `Sources/L10n.swift`), Test `LanguageChoiceTests`.
- Entwurfsseite Platz 1–4 veröffentlicht: https://claude.ai/artifact/Td6WuSyd21owJrV8UgoKR5 (Quelle `entwuerfe/`, Satz B von einem zweiten Modell).
- Leitbild fertig: `LEITBILD.md` (Yuka für Aufbau und Bedienung, TagHalal nur fachlich für Halal; Funktionsliste F1–F15).
- Videos beauftragt: `docs/leitbild/videos/auftraege.md` (cznay1), Block „Zutatenklar“ (4 Links). Auswertung kommt nach `docs/leitbild/videos/Zutatenklar/`.
- Offene Frage an Niels: `fragen/zutatenklar-leitbild` (Empfehlung gilt bis zur Antwort).

## Nächste Schritte
1. Prüflauf (CI) dieses Stands auswerten, Fehler beheben (Swift nur in der CI).
2. Kamera: Fächer „① Liste ② Rest ③ Siegel“ aus Entwurf B1 (menue) übernehmen, soweit der Kern es ohne Änderung erlaubt.
3. Übersetzungen von einem zweiten Modell gegenlesen lassen; Zutaten-Tabelle (Lexicon.json, 96 Einträge) in FR/ES/IT/PT/NL/PL.
4. Video-Auswertung (docs/leitbild/videos/Zutatenklar/) einarbeiten, sobald da.
5. Testversion zu TestFlight (testflight.yml, App „Zutatenklar“).

## Meilensteine bis zur Veröffentlichung (Schätzungen „ca.“)
| Meilenstein | Datum | Status |
|---|---|---|
| Leitbild mit Funktionsliste | 14.12.2026 | erledigt |
| Video-Auswertung (Video-Chat) | ca. 16.12.2026 | wartet auf Video-Chat |
| Soll-Nachtrag + Entwurfsseite Platz 1–4 | 14.12.2026 | erledigt |
| Bau Platz 1 mit 8 Sprachen und Sprachauswahl bis erste Testversion (TestFlight) | ca. 17.12.2026 | läuft (Code steht, Prüflauf) |
| Rückmeldung Inhaber am iPhone, zweite Runde | ca. 23.12.2026 | offen |
| Fachkundiges Gegenlesen Lexikon halal/koscher | ca. 08.01.2027 | offen (braucht Ja des Inhabers, ggf. Kosten) |
| Einreichung bei Apple (nur mit Ja des Inhabers) | ca. 15.01.2027 | offen |
| Veröffentlichung im App Store | ca. 22.01.2027 | offen |
