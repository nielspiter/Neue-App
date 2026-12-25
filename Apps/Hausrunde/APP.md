# Lapio (Ordner Hausrunde) – Steckbrief

- Projekt-id: laufen · Zweig: claude/laufen-leitbild · Leitbild: Strava
- Nutzen: privates Lauf-/Rad-Tagebuch, Hausrunden automatisch erkannt, Vergleich nur mit sich selbst, kein Konto.
- Menüleiste: Heute · Runden · [Start] · Verlauf · Ich
- Aufbau-Variante (Vorschlag für docs/VARIANTEN.md): dock | counter | rows | links | straightToScan (= direkt Aufzeichnen) | timeline | beam | none | stepper | outlined | block, solid | grouped | default, heavy
- Datenblatt: nichts verlässt das Handy („Keine Daten erfasst“). Keine Kartenkacheln (eigener Streckenumriss). Apple Health später. Standort nur während der Aufzeichnung.
- Preis (Annahme): Kern gratis; Plus 3,99 €/Monat, 24,99 €/Jahr, 7 Tage gratis.
- Kern-Abweichung: braucht GPS-Aufzeichnung statt Kamera-Analyse; wird in der App gebaut (kein Kern-Umbau), Kern nur für Bezahlseite, Profil, Sprache, Menüleiste.

## Regel der Hausrunde (23.12.2026)
Quelle im Code: `Sources/Track/RouteFit.swift`, Falltabelle als Test: `Tests/RundenRegelTests.swift` (Läufe gehen dort durch den echten Speicherweg).
1. **Was ist die Runde?** Eine feste Referenzstrecke (Linie und Länge). Sie entsteht aus zwei passenden Einheiten; die längere ist die Referenz. Sie ändert sich nie von selbst.
2. **Wann gehört ein Lauf dazu?** Start und Ziel höchstens 150 m daneben, Länge höchstens 10 % anders, je 90 % der Wege übereinander. Auch andersherum.
3. **Wann ist er vergleichbar?** Wenn er an der ganzen Referenz vorbeikommt und nirgends abweicht (kein Stück ab 75 m, das mehr als 40 m daneben liegt; Start und Ziel liegen zueinander wie bei der Referenz). Dann darf das GPS die Länge um 6 bis 7 % anders messen. Sonst heißt er „kürzer“, „mit Umweg“ oder „andere Strecke“ und ist nie Bestzeit, egal wie oft.
   Fehlt etwas vom Weg, gilt es strenger (24.12.2026): in Pausen ohne Aufzeichnung weitergegangen (einmal rund 30 m, oder über alle Pausen zusammen rund 35 m und 5 m je Pause; gemessen in Laufrichtung, damit sich GPS-Sprünge im Stehen aufheben), oder mehr als 2 % kürzer und an einer Stelle der Referenz über 40 m vorbei: „kürzer“. Führt die Runde mehrmals am Start vorbei (Laufbahn), zählt auch, wie oft.
   Nachgerechnet mit je 300 erfundenen Läufen auf neun Streckenformen: Ehrliche Runden bleiben bei 4 m GPS-Streuung zu 100 % ganz, bei 8 m ohne Pause zu mindestens 99 %, mit drei bis acht Pausen im Stehen zu 91 bis 99 % (25.12.2026, je 100 Läufe auf vier Formen). Grenzen: Wer hin und zurück 40 m vor der Wende umdreht, zählt bei 4 m Streuung auf 3 km in 56 %, auf 5 km in 87 % der Fälle trotzdem als ganze Runde und ist rund 24 s zu schnell (berichtigt 25.12.2026). Lapio sagt es dann neben der Zeit („Laut GPS rund 40 m vor der Wende umgedreht“, ab 20 m; ohne diesen Satz bleiben höchstens 1 %). Ebenso steht dabei, wenn aus Pausen ein kleines Stück fehlt. Bei sehr schlechtem GPS (12 m) fällt ein größerer Teil ehrlicher Runden heraus (je nach Form 3 bis 45 %).
   Ein Referenzpunkt über 30 m statt 40 m fände die zu frühe Wende öfter, warf aber bei 8 m Streuung bis zu 13 % mehr ehrliche Runden hinaus (nachgerechnet, 24.12.2026) und ist deshalb nicht eingebaut.
   Die eigene Angabe „Das war die ganze Runde“ geht der Messung vor, bleibt beim Neumessen und lässt sich zurücknehmen.
4. **Wann entsteht eine neue Runde?** Nur auf Nachfrage: Nach drei gleich anderen Läufen (zwei, solange die Runde erst einmal ganz gelaufen wurde) fragt „Heute“ einmal „Ist das deine neue Runde?“. Ja: eigene Runde mit eigener Bestzeit, die alte bleibt. Nein: Für diese Strecke wird nicht wieder gefragt.
5. **Ältere Daten:** Beim ersten Start wird die längere der ersten beiden Einheiten zur Referenz, jede Einheit wird neu gemessen. Ändert sich die Regel (`HomeRoute.currentRule`), wird wieder gemessen; unveränderte Standardnamen folgen der Länge.
6. **Apple Health:** Pausen eines Trainings werden mitgelesen: Punkte in der Pause fallen weg, die Pausenzeit wird abgezogen, der Weg in der Pause zählt als fehlend. Schreibt eine App nur eine kürzere Dauer, gelten die Zeitlücken der Spur als Pause; gibt es auch die nicht, zählt die Zeit mit. Früher übernommene Läufe werden einmal neu gelesen, solange „Apple Health“ eingeschaltet ist und Health sie noch hat; sonst bleiben sie unverändert.
