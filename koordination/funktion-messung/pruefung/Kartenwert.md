# Kartenwert – Gegenprüfung (88a37d349 → 2e6fa3c50)
**Bestanden für FM2 bis FM4; FM1 ist nicht gebaut** · schwer 0 / mittel 0 / klein 1
Geprüft nur am Quelltext (auch die Tests nur gelesen); nichts übersetzt oder ausgeführt. „Nicht bestanden“ = mindestens ein schwerer oder mittlerer Mangel.

- FM1 (Karten nach dem ersten Foto auswerten): **offen**, in UEBERGABE.md so genannt. Die Begründung stimmt: Die Kartenkamera zeigt vor dem ersten Foto weder „Weitere Fotos“ noch das Textfeld (Packages/PhotoCore/.../CaptureView.swift:345-384); Rückseite und Ecken wären sonst nicht mehr erreichbar. Braucht eine Kern-Änderung.
- FM2 (gefundene Karte in die Sammlung): bestanden. Preis, Quelle und Datum kommen mit; der Zustand bleibt „nicht angegeben“ und erscheint weder im Inserat noch im Export als erfundener Wert.
- FM3 (Pokémon-Name in der App-Sprache): bestanden. Mehrere Treffer stehen zur Auswahl, Auffrischen fragt wieder im richtigen Verzeichnis, zur Datenbank gehen nur Name und Sprache.
- FM4 (ohne Fragen zur Kamera): bestanden. Der Preis steht auf der Begrüßung, nicht gegebene Antworten gehen nicht mit, wer mitten in den Fragen war, macht dort weiter.
- Tests: nichts abgeschwächt; neue Tests prüfen gespeicherte Karte, Preis, Auswahl und gesendete Felder (Antworten der Datenbank sind nachgestellt).

## Klein
1. **Sackgasse bei vielen Treffern.** Die Höchstzahl 8 wird vor dem Vergleich mit der gedruckten Set-Größe geprüft (LivePrices.swift:443, Vergleich erst :452). Ablauf: häufiger Name mit vollständiger Nummer wie „25/102“, die Nummer 25 gibt es unter dem Namen in mehr als 8 Sets → „Gib die Nummer so ein, wie sie auf der Karte steht, zum Beispiel 4/102“, obwohl genau das geschehen ist. Kein Weg zur Karte (vorher gab es hier auch keinen Preis, aber keine irreführende Aufforderung).
