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
   Start und Ziel dürfen 75 m anders liegen: Wer 60 m nach dem Start drückt oder 60 m vor dem Ziel aufhört, zählt auf Rundwegen und hin und zurück meist als ganze Runde und ist rund 18 s zu schnell. Lapio sagt es dann dazu („Laut GPS fehlen rund 60 m an Start und Ziel“, ab 30 m, 26.12.2026). Nachgerechnet mit je 150 Läufen auf vier Formen: Bei 60 m kommt der Satz bei 4 m Streuung in 100 %, bei 8 m in 93 bis 100 % der Fälle; ehrliche Läufe lesen ihn bei 4 m in höchstens 1 %, bei 8 m in 2 bis 6 %. Die Wertung selbst ändert er nicht. Wer woanders auf dem Ring startet und dort aufhört oder auf das erste GPS wartet, liest ihn nicht.
   Ein Referenzpunkt über 30 m statt 40 m fände die zu frühe Wende öfter, warf aber bei 8 m Streuung bis zu 13 % mehr ehrliche Runden hinaus (nachgerechnet, 24.12.2026) und ist deshalb nicht eingebaut.
   Die eigene Angabe „Das war die ganze Runde“ geht der Messung vor, bleibt beim Neumessen und lässt sich zurücknehmen.
4. **Wann entsteht eine neue Runde?** Nur auf Nachfrage: Nach drei gleich anderen Läufen (zwei, solange die Runde erst einmal ganz gelaufen wurde) fragt „Heute“ einmal „Ist das deine neue Runde?“. Ja: eigene Runde mit eigener Bestzeit, die alte bleibt. Nein: Für diese Strecke wird nicht wieder gefragt.
5. **Ältere Daten:** Beim ersten Start wird die längere der ersten beiden Einheiten zur Referenz, jede Einheit wird neu gemessen. Ändert sich die Regel (`HomeRoute.currentRule`), wird wieder gemessen; unveränderte Standardnamen folgen der Länge.
6. **Apple Health:** Pausen eines Trainings werden mitgelesen: Punkte in der Pause fallen weg, die Pausenzeit wird abgezogen, der Weg in der Pause zählt als fehlend. Schreibt eine App nur eine kürzere Dauer, gelten die Zeitlücken der Spur als Pause; gibt es auch die nicht, zählt die Zeit mit. Früher übernommene Läufe werden einmal neu gelesen, solange „Apple Health“ eingeschaltet ist und Health sie noch hat; sonst bleiben sie unverändert.
7. **Derselbe Lauf doppelt aufgenommen (30.12.2026):** Decken sich ein Training aus Apple Health und eine Einheit in Lapio zeitlich mindestens zur Hälfte (gemessen am längeren), wird es nicht übernommen: Die eigene Aufzeichnung bleibt. Eine übernommene Einheit ohne Strecke verdrängt keine mit Strecke. Schon vorhandene Doppelte bleiben, bis man sie löscht.

## Löschen und Rückgängig (30.12.2026)
Einheit löschen und Runde auflösen gehen ohne Nachfrage; danach steht „Rückgängig“ über der Menüleiste, bis man es nutzt, schließt oder den Reiter wechselt. Nachgefragt wird nur, wo es kein Zurück gibt: eine ungespeicherte Einheit verwerfen, alle Einheiten löschen. Nach dem Standort fragt iOS erst beim ersten Start einer Einheit.

## Neue Gestaltung zum Testen (31.12.2026)
`LookVariant.bold`, nur in Entwicklung und TestFlight: Ich, Zeile „Gestaltung zum Testen“ unter „Sprache“ (`-lookVariant bold`), voreingestellt „Bisher“; „Alle Einheiten löschen“ stellt zurück. Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.
- „Heute“: die ganzen Runden als Stapel (`RingStack.swift`, `RouteStack.swift`), unten grün die Bestzeit, schwarz der letzte Lauf, höchstens 7 (Bestzeit, letzter, die neuesten). Höhe nach Sekunden mit Mindestabstand, Ausreißer gekappt. Von den ruhigen Ringen in der Mitte ist nur die vordere Hälfte zu sehen; sie endet, bevor sie einem Nachbarn näher als 4,5 pt kommt.
- Kürzere Läufe und Umwege liegen nicht im Stapel. Gibt es keine zwei ganzen Runden, bleibt die bisherige Zeichnung. Hin und zurück und offene Strecken sind je Lauf eine liegende Linie. Die Form ist dafür gedreht und geglättet, Norden ist nicht oben.
- „Ist das deine neue Runde?“ zur Hauptrunde: Bild mit alter und neuer Strecke, Name und Bestzeit, Ja und Nein als Paar, Start; Rad und Gehen erst unter „Woche“. Gilt die Frage einer anderen Runde, steht sie wie bisher unter dem Start.
- Erster Tag (`ErsterTag.swift`): drei Ringe mit den Nummern der drei Schritte. Ist die erste Strecke aufgezeichnet, hat Schritt 1 einen Haken, und der Start gilt ihrer Sportart.
- Kein oder nur ungenauer Standort: ganze Seite statt Meldung (`LocationPage`), drei Schritte, Knopf zu den Einstellungen; danach startet derselbe Knopf die Einheit.
- Unverändert: sehr große Schrift auf „Heute“, Auswertung nach dem Speichern, „Runden“ und „Verlauf“ (Ringe von innen nach außen, Farben wie im Stapel), Gratis und Plus.

In beiden Gestaltungen (31.12.2026): Unter den Ringen auf „Heute“ steht, was Grün und außen heißen. Solange „Ist das deine neue Runde?“ offen ist, entfallen dort die „Weiteren Runden“.
