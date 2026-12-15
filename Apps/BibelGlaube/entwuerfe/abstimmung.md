# Design-Abstimmung Bibel & Glaube (SOLL.md 17:00–18:15)

Bilder und Auftrag: `abstimmung/` (blind gemischt, Schlüssel `abstimmung/schluessel.json`). Grundstil in allen Bildern: Laudes – Morgenlicht.

## Runde 1 (14.12.2026)
| Bildschirm | Empfehlung Konto 1 (gebaut) | Claude-Prüfer ohne Vorwissen: Platz 1 (Summe) | Astra |
|---|---|---|---|
| 1 Heute | Kalenderblatt | Tageslauf wie ein Stundenbuch (4,50); Kalenderblatt nicht Platz 1 | siehe unten |
| 2 Lesen | Leiste im Text | Vers-Karte (4,35); Leiste im Text 4,40, aber Aufbau-Abstand nur 2/6 → gesperrt | siehe unten |
| 3 Stelle wählen | Zwei Spalten | Stelle eintippen (4,40); Zwei Spalten 4,30 | siehe unten |
| 4 Menüleiste | Lesebändchen | Drei Plätze mit Lesen-Knopf (4,60); Lesebändchen/Fünf Plätze: Entdecken-Inhalt 1:1 wie YouVersion → gesperrt | siehe unten |
| 5 Pläne | Heute fällig | **Heute fällig** (4,30) – einig | siehe unten |
| 6 Tag geschafft | Abgehaktes Kalenderblatt | Pilgerweg (4,40); Stiller Abschluss 4,35 | siehe unten |
| 7 Ich | Suchen und nach Buch | **Suchen und nach Buch** (4,30) – einig | siehe unten |

Gesamturteil Claude-Prüfer: „Agentur, knapp“ – Einwände: fast jede Seite nach derselben Schablone (Kapitälchen-Etikett, Titel, Liste mit Pfeil);
in Graustufen kaum Markenzeichen; Gold zweimal gegen die Stilregel; vier verschiedene Navigationen unter den Siegern → eine wählen.
Graustufen: Lesen und Entdecken „dieselbe App“, Stelle wählen „Kopie“, Rest „klar andere App“. Volltext: `abstimmung/urteil-claude-1.md`.
Hinweis des Prüfers: M ist in den Bildern im Laudes-Stil gezeichnet; Farbwelt/Schrift wurden als „anders“ gezählt (echtes YouVersion: Schwarz-Weiß, eigene Schrift).

Nächster Schritt: Astra-Urteil `docs/qualitaet/gegenlesen/frage-design-bibel-1.md` (cznay1) eintragen; dann Runde 2 nur für abweichende Bildschirme.

Astra Runde 1 (blind, `abstimmung/urteil-astra-1.md`, 0,69 $): 1 Kalenderblatt (4,30) · 2 Leiste im Text (4,30) · 3 Zwei Spalten (3,95) ·
4 Lesebändchen (4,25) · 5 Heute fällig (4,00) · 6 **Stiller Abschluss** (4,30; Abgehaktes Kalenderblatt in Graustufen „Kopie“ wegen Wochenserie) ·
7 Suchen und nach Buch (4,35). Gesamt: „eher Agentur, aber noch nicht durchgehend“; zu viele Kleininfos, zu viele Navigationskonzepte.

## Runde 2 (Erwiderung Claude-Prüfer auf Astras Argumente, `abstimmung/urteil-claude-2.md`)
Claude-Prüfer übernimmt Astras Wahl auf allen 7 Bildschirmen (bei 2, 3, 4 mit Bedingungen). **Einigung erreicht.**

## Ergebnis (vorab freigegeben, SOLL.md 18:15 A / 18:35 Nr. 4) – Platz 1 je Bildschirm
| Bildschirm | Platz 1 | Bedingungen aus der Abstimmung | Stand App |
|---|---|---|---|
| 1 Heute | Kalenderblatt | nächste Zeile „Psalm 24 lesen →“, Vers mit Ausgabe, Gebete nur als „Gebetsliste · n Anliegen“ | Ausgabe am Vers ✓; Rest offen |
| 2 Lesen | Leiste im Text | Aktionen beschriftet, bei großer Schrift senkrechte Liste (aus „Vers-Karte“), Leseposition stabil | Liste bei sehr großer Schrift ✓ (AnyLayout); Leseposition offen |
| 3 Stelle wählen | Zwei Spalten | + Eingabefeld „Joh 3,16“ (aus „Stelle eintippen“), eine Spalte bei großer Schrift | Eingabefeld + „Zuletzt gelesen“ ✓ (`RefParser`, Test); eine Spalte offen |
| 4 Menüleiste | Lesebändchen (5 Plätze) | Claude-Prüfer hätte 4 Plätze bevorzugt („Entdecken“ in Pläne), akzeptiert 5 mit Vermerk „Abstand im Aufbau knapp“; SOLL Pflicht 1 nennt 5 → bleibt 5 | gebaut |
| 5 Pläne | Heute fällig → „Heute lesen“ | Rückstand-Karte ruhig statt Gold, Längenfilter widerspruchsfrei | Umbenennung ✓, Rückstand ruhig ✓; Längenfilter offen |
| 6 Tag geschafft | **Stiller Abschluss** (neu) | „Fertig“ als Hauptknopf, Notiz freiwillig, Vers in Literata, Serie klein, kein Stempel | ✓ gebaut (`DayDoneView`) |
| 7 Ich | Suchen und nach Buch | Lesezeichen/Gebete als feste Zugänge, Farbpunkte weglassen, Datenschutzsatz „Ohne Konto. Deine Einträge werden lokal gespeichert.“ | Datenschutzsatz ✓; Rest offen |
Grundstil: Laudes – Morgenlicht. Alle anderen Entwürfe bleiben in `frage-entwuerfe.json` erhalten.
Nach SOLL.md 18:35 liefert Astra zusätzlich eigene Entwürfe (Auftrag `frage-design-bibel-entwurf-1`); sobald sie da sind, Runde 3 über ALLE Entwürfe.
