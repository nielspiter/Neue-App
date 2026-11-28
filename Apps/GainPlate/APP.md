# GainPlate

Steckbrief: Ziel, Zielgruppe, Varianten und Stand stehen in `SOLL.md` und `docs/VARIANTEN.md`.

## Datenblatt (Messlatte 3.0): was das iPhone verlässt

Stand 2026-11-28.

| Feld | Warum | Wann | An wen |
| --- | --- | --- | --- |
| Foto (1 bis 1) | als JPEG neu gerechnet, höchstens 1280 Pixel, ohne Ort und Kameradaten (`ImagePrep.swift` im Kern) | bei jeder Auswertung | Vermittler (Cloudflare Worker, speichert nichts) → KI-Dienst (OpenAI) |
| App-Kennung, Sprache, Region (z. B. „de“, „DE“) | für Sprache und Währung der Antwort | bei jeder Auswertung | wie oben |
| Geräte-Kennung (X-Device-Id) | zufällige Kennung aus dem Schlüsselbund ohne Personenbezug, nur für die Begrenzung auf 30 Anfragen pro Minute; der Vermittler speichert und protokolliert sie nicht, Cloudflare hält nur etwa eine Minute einen Zähler | bei jeder Auswertung | nur Vermittler |
| Ergänzung des Nutzers (Freitext aus „Stimmt was nicht?“) | damit die KI korrigiert | nur wenn der Nutzer etwas einträgt | wie oben |
| Heute noch offene kcal und Eiweiß (gerundet) | nur für den Tipp, nicht für die Schätzung | bei jeder Auswertung | wie oben |

Nicht gesendet: Gewicht, Größe, Alter, Ziel, Tagebuch. Bewusst: die offenen kcal färben die Schätzung nicht, sie stehen nur im Tipp-Teil der Anweisung.

Wann: nur nach der Zustimmungs-Seite (Kern-Runde 1) und nur beim Tippen auf Auslösen oder „neu auswerten“. Kein Aufruf
nach Ablehnung, kein Konto, keine Werbe- oder Analyse-Dienste. Alles andere (Verlauf, Fragebogen-Antworten außer den
genannten, Export) bleibt auf dem iPhone. Prüfung am gebauten Stand (Netzwerk mitschneiden) steht aus, bis dahin gilt
A17 höchstens als „teilweise“.
