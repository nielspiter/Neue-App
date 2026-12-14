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

## Bewerter 3: Astra (gpt-6.3-astra), Runde 1 blind

Beantragt 14.12.2026 als `frage-design-kartenwert-1a/1b/1c` in `docs/qualitaet/gegenlesen/anfrage.txt` (cznay1), Auftrag
`docs/qualitaet/gegenlesen/eingabe/design-kartenwert-auftrag.md`, 35 Bilder (eigene Varianten A–D alphabetisch, ohne Hinweis auf unsere Wahl;
Marktführer als M). Ergebnis: `docs/qualitaet/gegenlesen/frage-design-kartenwert-1a.md` usw. – **ausstehend**. Geschätzte Kosten 0,5–1 $.
Bei Abweichung: Runde 2 mit Stellungnahme (höchstens 3 Runden), danach gilt die höhere Durchschnitts-Summe (Vorab-Zusage 18:15).

Bis dahin wird mit Platz 1 (oben) gebaut.
