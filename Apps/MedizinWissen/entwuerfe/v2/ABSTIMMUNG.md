# Abstimmung Design leicht – Claude + Astra (15.12.2026)

Astra-Antwort: entwuerfe/astra-leicht/antwort.md (frage-design-medizinwissen-leicht-1), HTML tintatempo-fundspur.html, Bilder astra-petrol.png, astra-klee.png (umgefärbt).
Astras eigenes Urteil (nicht blind, kannte nur die Beschreibung von Himmelblau): Fundspur (Petrol #006F68) 8,7 > Himmelblau 7,8.

## Runde 1 – blinder Claude-Prüfer (Bilder P = v2.1 Klee, Q = Astra Petrol, R = Astra in Klee)
| Entwurf | a leicht | b menschlich | c Firmen-Ähnlichkeit | d Kernnutzen | Punkte |
|---|---|---|---|---|---|
| **P v2.1 Klee (Claude)** | ja | eher menschlich (Lernpuls, Befund-Chips) | Grün-Familie, aber kein gleicher Ton | stark | **6,5** |
| R Astra in Klee | ja | gemischt (Treppenbalken, getönter Mittelknopf) | wie P | mittel–stark | 6,4 |
| Q Astra Petrol | ja | gemischt | **Konflikt: PlanDuo Jade #007565, Finmetra #0E9AA7** | mittel–stark | 6,2 |

**Ergebnis: Platz 1 = v2.1 „Leicht · Klee“ (bleibt eingebaut)**, Petrol scheidet wegen Farbdoppelung aus.
Übernehmen aus Astra (Runde-2-Bau):
1. Ergebnis: je Karte Skript-Ausschnitt mit Eckmarken + Markierung („Fundklammer“, Foto x · Abschnitt), Aktionen Bearbeiten/Verwerfen/Weiter.
2. Ergebnis: Umschalter „Karten · n / Fallfragen · n“ statt loser Vorschau-Liste.
3. Eine Knopfart (Akzent-Pille) überall; „Gezielt üben“ (Fach mit vielen Fehlern) auf dem Start; Fehlerspur (letzte 6 Antworten je Fach) im Ich-Bereich.
Danach Runde 2: neue Bilder an Astra (Zeile in docs/qualitaet/gegenlesen/anfrage.txt), höchstens 3 Runden.

## Runde-2-Bau (Teil 5, 15.12.2026 ~04:05 Wien)
Eingebaut (Commit 5b3bc7fc, Prüflauf 49451440276): ResultView mit Umschalter „Karten · n / Fallfragen · n“, je Eintrag Fundklammer (Zitat mit Eckmarken
und Markierung, „Aus deinem Foto x · Abschnitt“), Bearbeiten/Verwerfen; Start „Gezielt üben“ (Fach mit den meisten zuletzt falschen Karten, ab 2);
Ich „Fehlerspur“ (letzte 6 Antworten je Fach). Eine Knopfart: Akzent-Pille. HTML-Nachbau v22.html / v22.png (render22.js) = Bilder für Astra-Runde 2
(Zeile frage-design-medizinwissen-leicht-2).
