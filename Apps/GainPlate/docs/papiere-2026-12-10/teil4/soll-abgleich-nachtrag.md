# Soll-Abgleich Video 7: Nachtrag nach Bündel 8 bis 11 (10.12.2026, Nachmittag)

Ergänzt `../soll-abgleich-video7.md`. Alles nur mit `[skip ci]` hochgeladen, **nichts auf einem Mac übersetzt oder getestet**.
Jedes Bündel ist unabhängig geprüft (0 Brecher), Texte DE+EN geprüft, `kernimport.py`: auffällig 0.

Zweige in Lauf-Reihenfolge (jeder enthält den vorigen):
gp-0349-zaehlung (Bündel 8) → gp-0350-verlauf 801f55877 (Bündel 9 + Nachtrag) → gp-0351-soll7 f03d739b9 (Bündel 10)
→ gp-0352-buendel11 f2ec0aa64 (Bündel 11).

## Geänderte Punkte

| Nr | Soll-Punkt | Stand jetzt | Zweig |
|---|---|---|---|
| 1 | Zeichen rechts oben | gebaut: eine Kopfzeile, „Heute“ links, Kalender und Zeichen rechts (GP-0346) | gp-0346-kopf |
| 3g | Nährwerte als eigenes Feld, nur Orientierung | Hinweis „Nur zur Orientierung“ war schon da; jetzt auch ohne Sollbereich als Vorschau `gp.preview.macroField` (GP-0351) | gp-0351-soll7 |
| 4b | Mahlzeiten im Verbund | „Zuletzt gegessen“ fehlte (im ersten Abgleich als erfüllt gemeldet, das war falsch); jetzt Vorschau `gp.preview.mealsRecent`, ohne doppelte Gerichte (GP-0351, GP-0352) | gp-0352-buendel11 |
| 5c | Ziel im Fortschritt sichtbar | mit Sollbereich wie bisher; ohne Sollbereich neue Ziel-Karte, Vorschau `gp.preview.progressGoal` (GP-0351); Wochenschnitt am Ziel der gezählten Tage, „näher als letzte Woche“ an der gewählten Woche (GP-0352) | gp-0352-buendel11 |
| 5e | Zahlen-Dashboard „Alle Zahlen“ | jetzt auch ohne Sollbereich (gleiche Vorschau `gp.preview.progressGoal`) | gp-0351-soll7 |
| 5f | Eine Zählung überall | Wochenbericht, Wochenrückblick und Fortschritt zählen dieselben Tage, runden gleich und nennen dieselbe Zahl gezählter Tage; vergangene Tage behalten ihr Tagesziel und ihre Nährwerte (GP-0349 bis GP-0352) | gp-0352-buendel11 |
| 6c | Profil-Reihenfolgen | eine Wahl mit lesbaren Namen: Bisher, Plan zuerst, Ich zuerst, Alltag zuerst, Hilfe zuerst (`gp.preview.profileVariant`, GP-0352); Erklärung `profil-reihenfolgen.md` | gp-0352-buendel11 |

## Noch offen (nicht gebaut)

- **Wochenleiste ganz oben, über der Kopfzeile:** die Woche steht weiter direkt unter der Kopfzeile.
- **Gewichtskurve in eigener Form ab Werk:** es gibt Strecke und Messstreifen nur als Vorschau. Das Bauen ist fertig, es fehlt die Wahl.
- **Menüleiste Platz 2 bis 4:** die Leiste kommt aus dem Kern, das geht nur mit einer Kernänderung (nicht unser Strang).
- **„Erkennt man Cal AI?“ für jeden Bildschirm:** Prüfliste in `teil2/cal-ai-pruefung.md`. Die vorbereiteten Punkte (Appetit-Frage, Gesundheitswert, Energiedichte, „Mehr Nährwerte“) warten auf das Go des Koordinators.
- **Uhr, Widget, Siri, Live-Aktivität:** folgen der neuen Zählung erst nach Änderungen an diesen Teilen (offene Liste).
- **„Alles löschen“ in der heutigen Werks-Reihenfolge:** steht in der Gruppe „Daten“, nicht ganz am Ende. In allen wählbaren Reihenfolgen steht es am Ende.

## Hängt nur noch am Inhaber

1. **Mac-Lauf:** Erlaubnis für den ersten Lauf (Schutz-Bündel gp-0342-schutz), danach der Reihe nach.
2. **Punkt A:** Zunehmen = Bedarf + 10 %. Davon hängt ab, ob der Sollbereich ab Werk an sein darf (`gp.targetRangeOn`).
3. **Ein einziges „Zunehmen“** (`gp.preview.singleGain`). Vorher klären: Die Tempo-Seite erscheint trotzdem, und der Fußtext passt dann nicht.
4. **Abnehmen freischalten** (`LoseRules.released`).
5. **Aktivitätsfaktoren:** bisher 1,35/1,5/1,7/1,85 oder DGE 1,4/1,6/1,8. Die Quellen konnten hier nicht geöffnet werden (Netz gesperrt).
6. **Farbstufen:** die Grenzen (`levelSteps`) und rot oder grau für „über“. Rot gilt laut Entscheidung vom 9.12., grau ist nur ein Vorschlag.
7. **Laufender Tag neutral** (`gp.rangeNeutralToday`) und **Erinnerung „neu berechnen“** (`gp.recalcReminder`).
8. **Wahl je Bildschirm in der Vorschau:**
   - Aussehen `gp.look`, Bilanz-Form `gp.balanceVariant`
   - Startseite `gp.preview.home`, Wochenleiste `gp.preview.weekStyle`, Jahresansicht `gp.calendarYear`
   - Mahlzeiten `gp.preview.mealsVariant` und `gp.preview.mealsRecent`
   - Profil `gp.preview.profileVariant`, `gp.profileFlat`, `gp.profilePlanCard`
   - Fortschritt `gp.preview.weightStrip`, `gp.preview.measureStrips`, `gp.preview.progressGoal`
   - Nährwert-Feld `gp.preview.macroField`, weniger Ringe `gp.preview.fewerRings`
   - Ergebnis-Kopf `gp.preview.resultHead`, Eintragen-Blatt `gp.preview.entrySheet`
9. **Endgültiges Logo und App-Name.**
10. **Frage zur Stufe 1:** soll die alte Oberfläche an die neue Zählung angeglichen werden?
11. **Vor dem Einreichen:** die gewählten Punkte als Werkswerte festlegen und `TestFeatures.inThisBuild` ausschalten. Danach Freigabe nach der Messlatte.
