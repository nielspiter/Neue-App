# Restlos (Arbeitsname)

Kühlschrank fotografieren, prüfen, was erkannt wurde, das Fälligste zuerst verkochen. Leitidee und Verbote: `LEITBILD.md`.

- Zielgruppe: Haushalte, die weniger wegwerfen und weniger einkaufen wollen.
- Bundle-ID `com.nielspiter.restlos`, Proxy-ID `fridge`.
- Abos `restlos.premium.yearly/monthly` (kein Wochenabo): 26,99 € im Jahr, 5,99 € im Monat (`scripts/asc_preise.json`), Jahresabo mit
  7 Gratis-Tagen, 3 Gratis-Fotos. Die App zeigt immer die Preise von Apple; die Beispielpreise im Code dienen nur Bildschirmfotos.
- Sprachen: Deutsch und Englisch.

## Was die App kann
- **Kühlschrank** (Startseite): eine Liste, das Fälligste oben. Heute Fälliges kippt über die Kante ins Rot. Antippen: 2 Tage länger,
  Datum, Menge, Name, gegessen, weggeworfen (auch durch langes Drücken und als VoiceOver-Aktion). Von Hand ergänzen. Ein selbst gesetztes
  Datum überschreibt kein späteres Foto. Unten das Rezept, das das Fälligste rettet.
- **Foto:** erst „Stimmt das?“ (nur Vermutetes ist nicht angehakt), dann drei Rezepte. Nach einer Änderung kommen neue Rezepte aus demselben
  Foto, ohne eine Gratis-Auswertung zu kosten.
- **Kochen:** ein Schritt je Seite, Bildschirm bleibt an, Timer aus dem Schritt mit Mitteilung. Danach gilt nur das als gegessen, was laut
  Menge leer ist; jede Zutat lässt sich richtigstellen.
- **Einkauf:** Fehlendes aus Rezepten, eigene Einträge, teilen.
- **Bilanz:** gegessen gegen weggeworfen für die laufende Woche, Wochenziel, Abzeichen, dazu alles seit dem ersten Tag. Einträge
  löschen durch langes Drücken und als VoiceOver-Aktion.
- **Ich:** was immer da ist, alle Küchenangaben, Erinnerung (am Vortag um 17 Uhr, täglich 17:30 Uhr), Export, Abo, Datenschutz.
- **Schutz:** Rezepte gegen Allergie oder Ernährung werden ausgeblendet und gezählt; gespeicherte tragen eine Warnung, wenn sich die Angaben
  ändern. Fleisch und Fisch mit „zu verbrauchen bis“, auch bei Handeintrag. Nach diesem Tag gehen sie nicht mehr als „zuerst
  verwenden“ an die KI und werden nicht als nächstes Rezept vorgeschlagen.

## Fotos vor dem Store
Sieben echte Gerichtefotos sind eingebaut (`Resources/Fotos`, Urheber in `BILDNACHWEISE.md`). Sie erscheinen auf Vorschlag, Rezept und Verlauf nur,
wenn sie zur Gerichtsart passen, und immer mit dem Schild „Beispielbild“, auf kleinen Fotos „Beispiel“ (`Beispielbild` in `Sources/Models.swift`). Für den Store fehlen echte eigene Aufnahmen:
1. Offener, normal gefüllter Kühlschrank von vorn, hochkant, gutes Licht, Marken nicht lesbar (Kamera- und Auswertungsseite).
2. Derselbe Kühlschrank fast leer.
3. Ein fertig gekochtes Reste-Gericht in der Pfanne (freiwillig).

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
| Grundvorrat „Immer da“ (selbst eingetragen) | damit er nicht auf die Einkaufsliste kommt | wenn eingetragen | wie oben |
| Namen bald fälliger Sachen (höchstens 6) | „zuerst aufbrauchen“ | wenn welche fällig sind | wie oben |
| Abgewählte und ergänzte Zutaten | für neue Rezepte nach „Stimmt das?“ | nur wenn etwas geändert wurde | wie oben |

Nicht gesendet: Mengen und Daten des Vorrats, Einkaufsliste, Kochverlauf.

Wann: nur nach der Zustimmungs-Seite (Kern-Runde 1) und nur beim Tippen auf Auslösen oder „neu auswerten“. Kein Aufruf
nach Ablehnung, kein Konto, keine Werbe- oder Analyse-Dienste. Alles andere (Verlauf, Fragebogen-Antworten außer den
genannten, Export) bleibt auf dem iPhone. Prüfung am gebauten Stand (Netzwerk mitschneiden) steht aus, bis dahin gilt
A17 höchstens als „teilweise“.
