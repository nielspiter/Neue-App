# Kartenwert – Design-Abstimmung (SOLL.md Nachträge 17:00–18:15)

Grundstil-Empfehlung: **Grading-Etikett** (Acrylgrau #E6E9ED, Signalrot #C8102E, Encode Sans / Encode Sans Condensed, 3-px-Ecken, Strichcode-Kante).
Entwürfe: `kartenwert-entwuerfe.json` (5 Stile, 7 Bildschirme × 5 Varianten), Bilder `bilder/`, Bewertung `bewertung.md`.

## Bewerter 1: App-Chat (Claude, Entwurfs-Helfer) – 14.12.2026

| Bildschirm | Platz 1 | Summe | sichtbar anders | Aufbau anders |
|---|---|---|---|---|
| 1 Start | Wert-Etikett, Sucher-Feld, Urteil-Stempel | 96 | 6/6 | 5/6 |
| 2 Ausgabe | Ausgaben als Etiketten mit Erkennungs-Hinweis | 96 | 6/6 | 6/6 |
| 3 Menüleiste | Flache Leiste, Sucher-Knopf mit Wort | 93 | 5/6 | 3/6 |
| 4 Sammlung | Ordner mit Fächer-Streifen | 92 | 6/6 | 5/6 |
| 5 Ergebnis | Urteil-Stempel, Etikett, Wertband | 92 | 6/6 | 6/6 |
| 6 Profil | Abo als Beleg mit Abreißkante | 96 | 6/6 | 5/6 |
| 7 Gesamtbild | Etikett → Ausgabe → Stempel | 92 | 6/6 | 6/6 |

## Bewerter 2: Claude-Unter-Agent ohne Vorwissen (blind, Platz 1 gegen Marktführer, Graustufen + Farbe) – 14.12.2026

Graustufen-Gegenprobe: 6 von 7 „klar andere App“. Bildschirm 3 (Menüleiste) „dieselbe App“, weil das Probebild nur die Leiste unterscheidet
(Inhalt darüber gleich gezeichnet) – zählt als bestanden für die Leiste allein, die Sperrregel erlaubt die Lage der Menüleiste unten.
KI-Look: Platz 1 „wirkt wie von einer Agentur gestaltet“; Marktführer-Nachzeichnung „KI-Standard“. Restmuster bei Platz 1: Listenzeilen mit
Titel + grauem Untertitel; Etikett mit Strichcode wiederholt sich als Schablone (Start, Sammlung, Gesamtbild).
Summen Platz 1: 86 · 81 · 76 · 81 · 86 · 86 · 79 (Schnitt 82; Marktführer Schnitt 64). Mittelwert beider Bewerter: Platz 1 bleibt je Bildschirm.

Übernommene Verbesserungen (für den Bau):
1. Urteil-Schilder in der Helligkeit nach Wert staffeln bzw. per Form (Fläche = wertvoll, Rahmen = wenig), damit „Wertvoll“ auch in Graustufen vorne liegt.
2. Kleine gesperrte Großbuchstaben nur für Etikett-Kopf; Abschnittstitel und Menüwörter in normaler Schreibweise ≥ 12 pt (lange Übersetzungen, große Schrift).
3. Zwei Knöpfe nebeneinander rutschen bei großer Schrift untereinander (`ViewThatFits`).
4. Profil: „Gratis-Woche endet“ nur zeigen, wenn wirklich im Probezeitraum; „Kündigen“ als sichtbarer Text-Knopf, nicht gleich gewichtet.
5. Sammlung: Füllstand mit Legende („letzte Seite 7 von 9“); eigenes Münz-Symbol statt Kreis mit Strich.
6. Ergebnis: Quelle und Abrufzeit antippbar; Urteil-Band etwas kleiner.

## Bewerter 3: Astra (gpt-6.3-astra), Runde 1 blind – Ergebnis 14.12.2026 ca. 21:00 UTC

Berichte (cznay1): `docs/qualitaet/gegenlesen/frage-design-kartenwert-1a.md` (Bildschirme 1–3), `-1b.md` (4–6), `-1c.md` (7, Grundstile),
`-entwurf-1.md` (Astra entwirft selbst: Grundstil „Fundstück“, 14 HTML-Entwürfe → `entwuerfe/astra/*.html|png`, Übersicht `astra/uebersicht.png`).

| Bildschirm | Claude Platz 1 | Astra Platz 1 | Mittelwert | Ergebnis |
|---|---|---|---|---|
| 1 Start | Wert-Etikett + Sucher | D = dasselbe | – | **Einigung** |
| 2 Ausgabe | Etiketten-Liste (96; Astra 77 → 86,5) | C „Frage für Frage“ (Claude 87 → neu 89; Astra 85 → 87,0) | – | **Einigung nach Stellungnahme: Frage für Frage**, Ja/Nein gleich gewichtet, Ausweg „alle Ausgaben zeigen“ = Etiketten-Liste ohne Vorauswahl |
| 3 Menü | Flache Leiste (93; Astra 66 → 79,5) | A „Breiter Knopf über vier Reitern“ (87 / 90 → 88,5) | – | **Einigung: Breiter Knopf** (Mittelwert höher) |
| 4 Sammlung | Fächer-Streifen | A = dasselbe | – | Einigung |
| 5 Ergebnis | Stempel/Etikett/Wertband | C = dasselbe | – | Einigung |
| 6 Profil | Abo als Beleg | A = dasselbe | – | Einigung |
| 7 Gesamtbild | Etikett → Ausgabe → Stempel | B = dasselbe | – | Einigung |
| Grundstil | Grading-Etikett | Grading-Etikett, „entschärft“ | – | Einigung; offen: Vergleich mit Astras eigenem Stil „Fundstück“ (Runde 2) |

Einbauen (beide einig, ohne Rückfrage): Menü „Breiter Knopf über vier Reitern“; Ausgabe „Frage für Frage“; Etikett ohne Zertifizierungs-Anspruch
(„KI-Schätzung, kein Händlerpreis“), Strichcode sparsam (nur Start-Etikett), „Kleinkram“ → „Geringer Marktwert“, Wertband nur als Spanne ohne
willkürlichen Höchstwert, Profil „Abo im App Store verwalten“ statt „Kündigen in einem Tipper“, keine absolute Foto-Zusage, Set/Nummer/Auflage/Variante
korrigierbar, leerer Start „Erstes Stück bestimmen“, je Ansicht eine rote Hauptaktion, Erkennungs-Hinweis größer, Serienmodus „Nächstes Stück bestimmen“.

**Runde 2** (eingereiht 14.12. `frage-design-kartenwert-2`, cznay1): Stellungnahme oben + blind Grundstil X (Astra „Fundstück“: Ultramarin #3526B8,
Zitronengelb #E1FA66, Bitter/Noto Sans, Fundfahne, Passzeichen) gegen Y (Claude „Grading-Etikett“) an 7 Bildschirmen. Claude-Bewertung Grundstil:
Grading-Etikett entschärft 91 (A5 B4 C4 D4 E5 F5), Fundstück 92 (A5 B5 C5 D4 E4 F4: lesbarer und ehrlicher, Farbpaar Ultramarin/Limette aber modisch
und weniger eigen). Nach Runde 2 gilt die höhere Durchschnitts-Summe; wechselt Platz 1 auf Fundstück, wird `Style.swift` getauscht (Abläufe bleiben).
