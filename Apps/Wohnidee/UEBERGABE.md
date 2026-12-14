# Übergabe: Wohnidee (Projekt „einrichten“)

Stand 14.12.2026 · Chat „1 App-Programmierung › Einrichten mit KI“ (Konto 1) · Zweig `claude/einrichten-leitbild` (von `claude/project-thread-hebc7k`).

## Wo was liegt
- Leitbild: `Apps/Wohnidee/LEITBILD.md` (Home AI statt AI Decor als Führer, Begründung Abschnitt 1)
- Soll: `Apps/Wohnidee/SOLL.md`, Steckbrief `Apps/Wohnidee/APP.md`, Video-Auftrag `Apps/Wohnidee/VIDEOS_AUFTRAG.md` (auch in `docs/leitbild/videos/auftraege.md` auf cznay1)
- Entscheidungen: `koordination/entscheidungen/einrichten.md` (cznay1); Projektseite: `koordination/projektseite/projekte/einrichten.json` (cznay1)

## Aufgaben (Stand)
| Nr. | Aufgabe | Stand |
|---|---|---|
| 1–4 | Branchenführer, App-Store-Seite, Hilfe, Bewertungen | erledigt 14.12. (nur Suchauszüge, Seiten gesperrt) |
| 5 | 7 Videos an den Video-Chat | erledigt 14.12. |
| 6 | Video-Auswertungen lesen | wartet |
| 7–8 | Funktionsliste, LEITBILD.md | erledigt 14.12. |
| 9–10 | Soll, Aufbau-Variante | erledigt 14.12. |
| 11–13 | Entwurfsseite Platz 1–4 | erledigt 14.12., https://claude.ai/artifact/C21NMDe3RLAZa12C8oCNRa (Quelle `entwuerfe/`) |
| 14 | Wahl des Inhabers | Frage `einrichten-entwurf`; Bau mit Platz 1 |
| 15–20, 22 | Bau Fassung 1: Ordner, Leiste, Start, Kernablauf (Stil+Budget → Kamera → Vorschlag), Räume, Fahrplan, Profil mit Sprachauswahl, 8 Sprachen; Proxy-Rezept `interior` + Tests | erledigt 14.12. (noch nicht kompiliert) |
| 21 | Gegenlesen der Übersetzungen (zweites Modell) | erledigt 14.12. (71 Korrekturen) |
| 13.1 | Marktführer-Marke + Empfehlung (Auftrag 14:40) | erledigt 14.12.; Bau mit Empfehlung |
| 23 | Prüflauf | wartet: CI baut nur Apps aus `scripts/aktive_apps.txt` (Steuerung gefragt) |

## Meilensteine (Schätzung)
Entwurfsseite 15.12. · Bau erster Stand 19.12. · Prüflauf + Testversion 22.12. · Rückmeldung 29.12. · Store-Texte 8 Sprachen 8.1.2027 · Freigabe 13.1. · Einreichen 15.1. · Veröffentlichung ca. 22.1.2027.

## Offen / für den Nachfolger
- Vor dem Prüflauf: Wohnidee in `scripts/aktive_apps.txt` (nur Steuerung), App-Eintrag in App Store Connect, Proxy mit Rezept `interior` veröffentlichen.
- Niederländisch: Store-Texte duzen („je“), App-Texte siezen („u“) – vor der Einreichung angleichen.
- Texte: `qa/strings_gen.py` ist die Quelle aller 8 Sprachen (danach `python3 qa/strings_gen.py`).
- Quelltext-Wächter meldet 2 Treffer, die nur Wandklar-Tests (DataSheetTests) betreffen; Wohnidee hat diese Tests nicht.
- Bild der Umgestaltung (Fassung 2) braucht Bild-Ausgang im Proxy (zentrale Aufgabe) + Ja des Inhabers zu laufenden Kosten (Frage `einrichten-bildki`).
