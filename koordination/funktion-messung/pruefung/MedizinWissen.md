# MedizinWissen – Gegenprüfung (4c94e5c37 → 991655999)

**Bestanden** · schwer 0 / mittel 0 / klein 2

Geprüft nur am Quelltext (auch die Tests nur gelesen); nichts übersetzt oder ausgeführt. „Nicht bestanden“ = mindestens ein schwerer oder mittlerer Mangel.

- FM1 (PDF aus „Dateien“): bestanden, zwei kleine Mängel. Bis zu 4 Seiten, Umwandlung auf dem iPhone; Zustimmung, Schwärz-Vorschau, Auswertung und Gratis-Zähler laufen im selben Ablauf wie beim Foto. Kaputte und gesperrte Dateien werden gemeldet, nie still eine Seite weggelassen. Tests prüfen 20 Seiten, Lesbarkeit, Belegstelle und Schwärzung wirklich. Texte (8 Sprachen) und Datenschutz stimmen.

Mängel
- klein: „Abbrechen“ während des Umwandelns bricht nicht ab. Die Taste bleibt bedienbar (`Sources/Views/PdfPagesView.swift:56`), die Aufgabe läuft weiter und ruft danach `onDone` (`:76`); `pdfImages` ist dann gesetzt, das Blatt aber schon zu. Beim nächsten Tipp auf den Foto-Knopf öffnet sich statt der Kamera die Schwärz-Vorschau mit den abgebrochenen Seiten (`RootView.swift:70-91`). Verschickt wird nichts ohne „Weiter“; kurzes Zeitfenster.
- klein: „Neu aufnehmen“ nach einem PDF öffnet die Kamera, aber mit den Einstellungen für PDF (`RootView.swift:87`, `Recipe.swift:119`): Die Prüfung auf Unschärfe und Dunkelheit fehlt für diese Kamerafotos, bis der Ablauf geschlossen wird.
