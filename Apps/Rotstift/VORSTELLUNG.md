# Margino – Vorstellung (Ordner Rotstift, Hausaufgaben-Hilfe)

Stand 18.12.2026 · Testversion auf TestFlight (hochgeladen 18.12., Lauf 50271870311; erscheint dort nach 5–15 Min. Verarbeitung) · Begründung je Bildschirm mit Alternativen: `BEGRUENDUNG.md` ·
Entscheidungsweg: `koordination/entscheidungen/hausaufgaben.md` (Zweig `claude/project-thread-cznay1`).

## Was die App kann
- **Prüfen statt lösen:** Hausaufgabe, Test oder Klassenarbeit fotografieren (bis zu 4 Seiten) – Margino zeigt je Aufgabe richtig, halb richtig oder falsch,
  mit Punkten, der richtigen Lösung und einer Erklärung. Für Eltern, Nachhilfe und Lehrkräfte, nicht zum Abschreiben.
- **Notenvorschlag mit sichtbarem Schlüssel:** Deutschland 1–6 mit Tendenz, Österreich 1–5, Oberstufe 0–15 Punkte; Bestehensgrenze einstellbar.
  Immer mit dem Hinweis: Vorschlag, es gilt die Bewertung der Lehrkraft.
- **Ehrlich bei Unsicherheit:** schlecht lesbare Stellen werden nicht gewertet, bis Sie am Blatt entscheiden; Punkte sind änderbar.
- **Zwei Ansichten:** Umschalter „Eltern / Kind“. Eltern sehen Note, Punkte, Fehlerart und Lösung, das Kind je Fehler eine Denkfrage und einen Tipp, keine Note und keine Lösung.
- **Nachbereitung:** Fehlersammlung, Übungsblatt mit drei ähnlichen Aufgaben, Erinnerung zum Wiederholen nach einer Woche.
- **Mappe und Lernstand:** Arbeiten nach Fach, mehrere Kinder als Tier-Symbole ohne Namen, Fehler-Strichliste („7 von 12 Aufgaben“), Notenverlauf.
- **Korrekturbogen als PDF** (frei, ohne Namen), „Frag nach“ zu einer einzelnen Aufgabe.
- **Datenschutz:** Das iPhone sucht vor dem Senden oben auf dem Blatt nach Name und Klasse und schwärzt sie, Sie prüfen die Vorschau. Das Foto geht zur Auswertung an den KI-Dienst, der Anfragen bis zu 30 Tage aufbewahren kann;
  alles andere bleibt auf dem iPhone. Kein Konto.
- **8 Sprachen** (DE, EN, FR, ES, IT, PT, NL, PL) mit Sprachwahl im Profil.

## Wichtigste Entscheidungen (alle umkehrbar, Alternativen in `BEGRUENDUNG.md`)
| Thema | Entscheidung | Grund in einem Satz |
|---|---|---|
| Vorbild | Gauth nur für den Ablauf (Foto → Ergebnis), eigener Zweck | Gauth löst für Schüler; Eltern wollen kontrollieren – das bietet keine große App |
| Name | Margino | von „Rand“ (Korrekturzeichen am Heftrand), in 8 Sprachen aussprechbar, Claude und Astra einig |
| Aussehen | Graphit + Marker (Weiß, Graphit, Gelb nur unter Fehlern) | Ihr Projektstandard Design vom 14.12.; blind als „wie von einem Studio“ bewertet |
| Ergebnis | Fehler zuerst, Zeichen im Rand, Note nur mit Schlüssel | in einer Minute klar, und nie eine Note ohne Begründung |
| Kinderansicht | Haken bei dem, was schon stimmt, statt Sterne | Sterne wären eine versteckte zweite Note (Astra) |
| Preis | 3 Korrekturen gratis, dann Jahr 29,99 € (7 Tage gratis) oder Monat 5,99 €, kein Wochenabo | ehrlich; die häufigste Klage beim Marktführer ist die Abbuchung in der Probezeit |

## Recherche in Zahlen
15 Videos, 68 Einzelbewertungen (Gauth 40, Photomath 28; `docs/recherche-bewertungen-2026-12-18.md`), Übersetzungen von einem zweiten Modell gegengelesen
(30 Korrekturen, `docs/uebersetzung-pruefung-2026-12-18.md`).

## Was noch bei Ihnen liegt (`koordination/FUER_NIELS_AM_ENDE.md`, Abschnitt hausaufgaben)
App-Eintrag in App Store Connect (falls der Upload ihn vermisst), Abo-Preise, Markenprüfung „Margino“, Rechtsprüfung (Kinderfotos an KI-Dienst),
Name/Anschrift auf der Datenschutzseite, Einreichen bei Apple.
