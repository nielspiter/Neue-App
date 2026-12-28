# Laechelcheck: nicht bestanden (0 schwer / 1 mittel / 3 klein)
Unterschied d6fccaf13 → d52f1c23a.
- FM1 erfüllt: Zahnarzt-Frage raus, Angebot auf „Heute“ nach dem ersten Foto, alte Termine bleiben.
- FM2 teilweise: Aufnahmedatum aus der Mediathek wird gelesen und gespeichert, aber nicht auf jedem Weg.

## Mängel
1. **mittel**: Ohne Kamera gilt jedes Mediathekfoto als heutiges.
   Beleg: `Packages/PhotoCore/Sources/PhotoCore/Capture/CaptureView.swift:72,153-154` zeigt bei verweigerter oder fehlender Kamera die Kern-Seite statt der eigenen; das Datum liest nur `Apps/Laechelcheck/Sources/Views/CapturePage.swift:34`.
   Ablauf: Kameraerlaubnis ablehnen → Mediathek → Foto von 2024 wählen → Ergebnis zeigt „Heute“, wird unter heute gesichert und verfälscht Verlauf und Kurve. Gerade hier ist die Mediathek der einzige Weg.
2. **klein**: Alte Daten ohne Jahr. `Sources/Views/ShadeResultView.swift:47` (`Day.short`): Ein Foto vom 14. März 2024 steht als „14. März“ da und sieht wie dieses Jahr aus. Nur die Zeile nach dem Sichern nennt das Jahr.
3. **klein**: Foto ohne Aufnahmedatum (WhatsApp, Bildschirmfoto): wird als „Heute“ gesichert, ohne Hinweis, dass das Datum fehlt.
4. **klein**: Geburtsjahr-Seite ist ohne gewähltes Jahr die letzte sichtbare: Knopf „Plan ansehen“, Preis und „3 von 3“ springen nach Wahl eines Erwachsenen-Jahres auf „Weiter“ und „3 von 4“.

Nur am Quelltext geprüft: Swift wurde nicht übersetzt, Tests und App liefen nicht.


## Nachkontrolle der Korrektur (2b8776b26): bestanden (0 schwer / 0 mittel / 0 klein)
- Mittel 1 behoben: Ohne Kamera-Erlaubnis ist der Aufnahmetag „unbekannt“, die App fragt danach (`Sources/Views/PhotoDayPage.swift`) und sichert erst mit einer Antwort. Der Tag eines früheren Fotos bleibt nicht hängen: Er wird bei jedem Start der Aufnahme und auf der eigenen Kamera-Seite zurückgesetzt, und das Ergebnis hat keinen Weg „Neues Foto“ daran vorbei.
- Klein 2 behoben: Tage aus früheren Jahren nennen das Jahr. Klein 3 behoben: Fotos ohne Datum lösen dieselbe Frage aus. Klein 4 behoben: Die Zahl der Fragen springt für Erwachsene nicht mehr.
- Tests prüfen die Wirkung, Texte in 8 Sprachen richtig. Nur am Quelltext geprüft, nichts übersetzt oder ausgeführt.
