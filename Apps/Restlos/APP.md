# Restlos (Arbeitsname)

Kühlschrank fotografieren → drei Rezepte aus dem, was da ist, plus ein Vorrat, der weiß, was zuerst weg muss.

- Zielgruppe: Haushalte, die weniger wegwerfen und weniger einkaufen wollen.
- Bundle-ID `com.nielspiter.restlos`, Proxy-ID `fridge`.
- Abos `restlos.premium.yearly/monthly` (kein Wochenabo), Vorschlag 14,99 € im Jahr / 2,99 € im Monat (Marktfunde Runde 3: SuperCook gratis, Restegourmet 11,99 € im Jahr), 7 Tage kostenlos testen (Standard aller Apps), 3 Gratis-Fotos. Preise legt der Inhaber in App Store Connect fest.
- Aufbau-Variante: Zeile „Restlos“ in `docs/VARIANTEN.md`.

## Was die App kann
- Foto → erkannte Zutaten mit geschätzter Haltbarkeit (was bald weg muss, steht vorn und ist markiert) und drei Rezepte.
  Rezepte, die bald Fälliges retten, sind gekennzeichnet.
- **Vorrat:** Zutaten mit einem Tipp übernehmen, sortiert nach „heute“, „1 bis 2 Tage“, „hält noch“.
  Wischen: verbraucht, weggeworfen, 2 Tage länger. Von Hand ergänzen. Beim nächsten Foto bekommt die KI die
  fälligen Sachen als Hinweis, damit sie zuerst verwendet werden.
- **Einkaufsliste:** fehlende Zutaten aus Rezepten mit einem Tipp, eigene Einträge, teilen.
- **Kochmodus:** Schritt für Schritt, Bildschirm bleibt an, Timer aus dem Schritt („8 Minuten“) mit Mitteilung.
  Nach dem Kochen werden passende Vorrats-Dinge als verbraucht markiert.
- **Bilanz:** verbraucht gegen weggeworfen, Rettungsquote, geretteter Wert (Schätzung), Wochenziel, Serie, Abzeichen.
- Erinnerungen (abschaltbar): vor dem Abendessen und am Vortag, bevor etwas fällig wird.

## Hinweise
- Haltbarkeit und Wert sind KI-Schätzungen aus dem Foto und so beschriftet.
- Alle Daten nur auf dem iPhone.

## Wünsche an den Kern
- Optionaler Text-Modus für `ScanFlowView` (Rezept nur aus dem Vorrat, ohne neues Foto).

## Datenblatt (Messlatte 3.0): was das iPhone verlässt

Stand 2026-11-28.

| Feld | Warum | Wann | An wen |
| --- | --- | --- | --- |
| Foto (1 bis 1) | als JPEG neu gerechnet, höchstens 1280 Pixel, ohne Ort und Kameradaten (`ImagePrep.swift` im Kern) | bei jeder Auswertung | Vermittler (Cloudflare Worker, speichert nichts) → KI-Dienst (OpenAI) |
| App-Kennung, Sprache, Region (z. B. „de“, „DE“) | für Sprache und Währung der Antwort | bei jeder Auswertung | wie oben |
| Geräte-Kennung (X-Device-Id) | zufällige Kennung aus dem Schlüsselbund ohne Personenbezug, nur für die Begrenzung auf 30 Anfragen pro Minute; der Vermittler speichert und protokolliert sie nicht, Cloudflare hält nur etwa eine Minute einen Zähler | bei jeder Auswertung | nur Vermittler |
| Ernährungsweise, Allergien | damit kein Rezept dagegen verstößt | bei jeder Auswertung | wie oben |
| Personen, Kochzeit, Können | für passende Rezepte | bei jeder Auswertung | wie oben |
| Grundvorrat „Das habe ich immer da“ (selbst eingetragen) | damit er nicht auf die Einkaufsliste kommt | wenn eingetragen | wie oben |
| Namen bald ablaufender Vorräte | „zuerst aufbrauchen“ | wenn welche fällig sind | wie oben |
| Abgewählte und ergänzte Zutaten | für „Neue Rezepte“ nach dem Abhaken | nur auf Tippen | wie oben |

Nicht gesendet: Mengen und Daten des Vorrats, Einkaufsliste, Kochverlauf.

Wann: nur nach der Zustimmungs-Seite (Kern-Runde 1) und nur beim Tippen auf Auslösen oder „neu auswerten“. Kein Aufruf
nach Ablehnung, kein Konto, keine Werbe- oder Analyse-Dienste. Alles andere (Verlauf, Fragebogen-Antworten außer den
genannten, Export) bleibt auf dem iPhone. Prüfung am gebauten Stand (Netzwerk mitschneiden) steht aus, bis dahin gilt
A17 höchstens als „teilweise“.
