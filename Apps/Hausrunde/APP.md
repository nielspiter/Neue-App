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
4. **Wann entsteht eine neue Runde?** Nur auf Nachfrage: Nach drei gleich anderen Läufen (zwei, solange die Runde erst einmal ganz gelaufen wurde) fragt „Heute“ einmal „Ist das deine neue Runde?“. Ja: eigene Runde mit eigener Bestzeit, die alte bleibt. Nein: Für diese Strecke wird nicht wieder gefragt.
5. **Ältere Daten:** Beim ersten Start wird die längere der ersten beiden Einheiten zur Referenz, jede Einheit wird neu gemessen.
