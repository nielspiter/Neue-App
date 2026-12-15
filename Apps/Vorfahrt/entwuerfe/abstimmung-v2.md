# Etavo: Abstimmung Entwürfe v2 – unsere V2/V3/V4 gegen Astra a/b (Runde 1)

Stand 15.12.2026. Grundlage: `koordination/DESIGN_STANDARD.md` §4 und Gewichte A–F (A 25, B 20, C 15, D 10, E 20, F 10; Summe = 5A+4B+3C+2D+4E+2F).

## Material

- Astra-Entwurf: `gegenlesen/frage-prio-design-fuehrerschein-entwurf-2.md` (gpt-6.3-astra, 14.12. 22:10). 3 Grundstile, Favorit **A „Spurversatz“**
  (Weiß #FFFFFF, Schrift #202333, Akzent Irisviolett #5945C6, Signalgelb #FFD23F nur als Markierung, Fläche #F3F4FA, Radius 18, DM Sans + Plus Jakarta Sans).
- Gerendert mit Stil A und Google-Schriften, 390×844 @1x: `astra/<screen>-a.jpg`, `astra/<screen>-b.jpg`; Roh-HTML je Block in `astra/html/` (+ `stile-astra.json`).
  `astra/stile.jpg`: Heute 1-a in Astras Stilen A/B/C (A Violett, B Petrol #00756E auf #F7F9FC, C Magenta #A53373).
- Blindtafeln: `abstimmung-v2/<screen>-tafel.jpg` (K1–K5, Zufallsreihenfolge, Seed 20261215), Zuordnung `abstimmung-v2/zuordnung.json`,
  Auftrag für den blinden Unter-Agenten `abstimmung-v2/blind-auftrag.md`.

| Bildschirm | K1 | K2 | K3 | K4 | K5 |
|---|---|---|---|---|---|
| heute | Astra-a | Astra-b | V3 | **V2** | V4 |
| frage | V3 | **V2** | Astra-a | V4 | Astra-b |
| ergebnis | Astra-a | Astra-b | V4 | **V2** | V3 |
| themen | V3 | Astra-a | Astra-b | V4 | **V2** |
| kamera | Astra-a | V3 | V4 | **V2** | Astra-b |
| ich | **V2** | V4 | Astra-b | V3 | Astra-a |

Grenze der Blindheit: Astras Blöcke haben keine Statusleiste, eine Text-Menüleiste und Violett als Knopffarbe; unsere haben Statusleiste, Symbol-Menüleiste und
schwarze Knöpfe. Ein Bewerter kann daher zwei „Familien“ erkennen, aber nicht, welche von wem ist.

## Blindbewertung

**Offen.** In diesem Lauf stand kein Werkzeug zum Starten eines Unter-Agenten zur Verfügung (nur Cloud-Sitzungen ohne Zugriff auf diese Dateien).
Die Tafeln und der fertige Auftrag (`abstimmung-v2/blind-auftrag.md`) liegen bereit; der Hauptstrang startet den frischen Unter-Agenten mit genau diesem Text
(ohne Hinweis auf Herkunft) und trägt hier je Bildschirm ein: Tabelle K1–K5 (A–F, Summe, §4 a/b/c), Platz 1, entschlüsselt über die Tabelle oben.

| Bildschirm | Blind Platz 1 (K) | = Kandidat | Astras eigene Empfehlung | Entscheidung |
|---|---|---|---|---|
| Heute | – | – | 1a Tageskurve (+ ehrlicher Zustand ohne Prognose aus 1b) | V2 = Platz 1 → behalten; sonst Änderung nach Gewinner |
| Frage | – | – | 2a Erst die Frage (+ Erklärung/Weiter aus 2b) | dito |
| Ergebnis | – | – | 3a Fehlerlinie (+ priorisierte Nacharbeit aus 3b) | dito |
| Themen | – | – | 4a Lernstrecke (+ Themensuche aus 4b) | dito |
| Kamera | – | – | 5a Schild verstanden (+ „Nicht verwechseln“ aus 5b) | dito |
| Ich | – | – | 6a Mein Termin (+ ausführlichere lokale Speicherung aus 6b) | dito |

Astras Selbstbewertung (nicht blind): 1a 95, 2a 94, 3a 98, 4a 96, 5a 96, 6a 93; b-Varianten 80–93.

## Gute Ideen von Astra für unsere gebaute V2 (auch wenn V2 bleibt)

1. **Ergebnis – Prüfungsregel richtig und sichtbar:** Bestehenslogik Klasse B: ≤ 10 Fehlerpunkte UND nicht zwei falsche 5-Punkte-Fragen. Den Satz
   „Zwei falsche 5-Punkte-Fragen bedeuten trotzdem: nicht bestanden“ direkt unter die Skala an der Grenze 10; Skala dynamisch über 12 hinaus. Testfälle 8 / 10 / 10 aus 2×5 / 11.
2. **Ergebnis – Fehler nach Thema bündeln mit priorisierter Nacharbeit:** „Zuerst Technik üben – hier lagen 2 deiner 3 Fehler“ mit einem Knopf; Fragen und Fehlerpunkte nie vermischen („3 Fragen“ ≠ „3 Punkte“).
3. **Heute – ehrlicher Leerzustand der Spanne:** solange zu wenig Übungsprüfungen vorliegen, statt „63–78 %“ die Karte „Wie bereit bist du? Für eine verlässliche Spanne fehlen noch Prüfungsergebnisse · Übungsprüfung starten“; dazu Link „Wie entsteht die Spanne?“.
4. **Frage – zwei Modi trennen:** Tagesetappe = „Prüfen“, sofort richtig/falsch + Erklärung inline unter den Antworten, daneben „Frage merken“ und „Weiter“; Übungsprüfung = keine Richtig-Anzeige bis zur Abgabe. Auswahlfarbe ≠ Richtig-Farbe (Grün erst nach dem Prüfen); Kästchen bei langen Texten nicht schrumpfen.
5. **Kamera – drei Erkennungszustände statt Prozentzahl:** hoch („Zeichen 205“), unsicher (2–3 Treffer zur Auswahl „Welches Schild ist es?“), nicht ausreichend („näher herangehen“); immer Link „Falsches Schild erkannt?“; nie „98 % sicher“ aus Rohwerten. Gezeichnete Verkehrssituation zum Schild als spätere Ergänzung.
6. **Themen/Ich – Begriffe und Kaufversprechen:** Lernkasten-Namen einheitlich „Neu · Unsicher · Fast sicher · Sicher“ mit Erklärung beim Antippen; „Alle Themen“ mit Suchfeld; „sicher“ nie als „x % prüfungsbereit“ ausgeben. Beim Kauf „Bis zur Prüfung“ klar sagen: Terminverschiebung oder Nichtbestehen kostet nichts extra, Kauf wiederherstellbar, Lernstand bleibt lokal getrennt vom Kauf.

Nicht übernehmen: Astras Violett als Knopffarbe (unser Grundstil Etappe ist schwarz + Markengelb), die zusammengesetzten Sätze aus 6b (8 Sprachen),
die Text-Menüleiste ohne Symbole.

## Blindbewertung Claude (frischer Unter-Agent, 15.12.2026, urteil-blind.md) – entschlüsselt
| Bildschirm | Blind Platz 1 | = Kandidat | Punkte | unser eingebautes V2 |
|---|---|---|---|---|
| Heute | K5 | **V4** (Claude) | 93 | K4 = V2 (knapp dahinter) |
| Frage | K2 | **V2** (Claude, eingebaut) | 85 | Platz 1 |
| Ergebnis | K4 | **V2** (Claude, eingebaut) | 92 | Platz 1 |
| Themen | K2 | **Astra-a** „Lernstrecke“ | 85 | K5 = V2, 82 (Fehler: Summen 93 statt 96, Reihenfolge) |
| Kamera | K5 | **Astra-b** „Der Unterschied“ | 87 | K4 = V2; Astra-a 86 |
| Ich | K2 | **V4** (Claude) | 87 | K1 = V2, 86 |

Folgerung (Annahme, Abstimmung bis 3 Runden): Frage und Ergebnis bleiben V2. Für Heute, Themen, Kamera, Ich wartet die Entscheidung auf Astras
Blindbewertung derselben Tafeln (frage-design-fuehrerschein-v2-1). Nennen beide denselben Platz 1 → einbauen. Sonst Runde 2.
Sofort umgesetzt werden nur Fehlerkorrekturen/Ideen ohne Streit (Liste oben: Prüfungsregel zwei 5-Punkte-Fehler sichtbar, Themen nach „zuerst üben“).
