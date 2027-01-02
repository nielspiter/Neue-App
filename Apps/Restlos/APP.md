# Restlos (Arbeitsname)

Kühlschrank fotografieren → drei Rezepte aus dem, was da ist, plus ein Vorrat, der weiß, was zuerst weg muss.

- Zielgruppe: Haushalte, die weniger wegwerfen und weniger einkaufen wollen.
- Bundle-ID `com.nielspiter.restlos`, Proxy-ID `fridge`.
- Abos `restlos.premium.yearly/monthly` (kein Wochenabo), Vorschlag 14,99 € im Jahr / 2,99 € im Monat (so auch die Beispielpreise der Bezahlseite in `Recipe.swift`) (Marktfunde Runde 3: SuperCook gratis, Restegourmet 11,99 € im Jahr), 7 Tage kostenlos testen (Standard aller Apps), 3 Gratis-Fotos. Preise legt der Inhaber in App Store Connect fest.
- Aufbau-Variante: Zeile „Restlos“ in `docs/VARIANTEN.md`.

## Was die App kann
- Foto (bis zu drei: Kühlschrank, freiwillig Gemüsefach und Vorratsschrank) → erkannte Zutaten mit geschätzter Haltbarkeit (was bald weg muss, steht vorn und ist markiert) und drei Rezepte.
  Oben steht das Rezept, das am meisten bald Fälliges verbraucht. Freitext an der Kamera („Noch etwas da, das man nicht
  sieht?“, z. B. „Eier im Schrank“) nutzt die KI als zusätzlich vorhandene Zutaten.
- Rezepte gegen Ernährung oder Allergie werden ausgeblendet (Prüfung auf dem iPhone nach ganzen Wörtern in 8 Sprachen,
  dazu die Liste `animal_products` der KI). Sind alle ausgeblendet, schlägt „Andere Rezepte vorschlagen“ mit demselben
  Foto neue vor; das Foto zählt dann nicht als Gratis-Auswertung.
- **Kühlschrank (Start und Vorrat in einem):** Seit Lauf 20 eine Zeitleiste „Was wann weg muss“: Heute, Morgen, in
  2 Tagen, Später, je Tag eine Karte mit geschätztem Datum, darunter das Rezept, das mindestens zwei Sachen dieses Tages
  verbraucht. Antippen: Tag ändern (Heute/Morgen/In 2 Tagen/Später), verbraucht, bearbeiten, weggeworfen. Von Hand
  ergänzen (Gruppe aus dem Namen, Hähnchen bekommt die Warnung „zu verbrauchen bis“). Beim nächsten Foto bekommt die KI
  die fälligen Sachen als Hinweis.
- **Einkaufsliste (eigener Reiter):** fehlende Zutaten aus Rezepten mit einem Tipp, ohne den Grundvorrat
  („Das habe ich immer da“), eigene Einträge, teilen.
- **Kochmodus:** Schritt für Schritt, Bildschirm bleibt an, Timer aus dem Schritt („8 Minuten“) mit Mitteilung.
  Nach dem Kochen werden passende Vorrats-Dinge als verbraucht gebucht (nur ganze Wörter: „Ei“ trifft nicht „Reis“),
  sichtbar mit Namen und „Rückgängig“.
- **Gerettet:** Zahl der geretteten Lebensmittel im Ring zum Monatsziel, geretteter Wert (Schätzung), Monatskalender
  (je Tag die Zahl des Geretteten), laufende Serie, nächstes Abzeichen und alle Abzeichen, Weggeworfenes.
- Erinnerungen (abschaltbar, fragt nach der Erlaubnis): je Lebensmittel am Vortag und am Tag selbst um 17 Uhr, dazu
  täglich 17:30 die Frage nach dem Abendessen. Wird bei jedem Start neu geplant; ist die Erlaubnis in iOS entzogen,
  geht der Schalter aus.
- Allergien zur Wahl: Gluten, Laktose, Nüsse, Eier, Fisch und Meeresfrüchte; dazu Erdnüsse, Soja, Sesam, Krebstiere,
  Weichtiere, Sellerie, Senf (diese sieben prüft nur die App mit Suchwörtern und sagt das beim Ergebnis; im KI-Auftrag
  `allergens` fehlen sie noch). Ein Foto wird sofort ausgewertet. Das Reste-Ziel pro Woche steht im Profil (Vorgabe 3).
- Sicherung als Datei (Vorrat, Rezepte mit Fotos, Einkaufsliste) im Profil speichern und wieder einlesen, ohne Anmeldung.
- Export als CSV (Vorrat, Rezepte, Einkaufsliste), immer frei. Sprachen: de, en, fr, es, it, pt, nl, pl.

## Lauf 20: Richtung Zeitleiste
Blind gewählte Richtung E „Zeitleiste“: kühles Grau-Blau (dunkel Nachtblau), gerundete Titel statt Serifen. Start =
Zeitleiste „Was wann weg muss“ mit Kamera oben rechts; Ergebnis nach dem Foto sortiert die Funde auf dieselbe Zeitleiste
(„In den Vorrat übernehmen“ in fester Leiste); Rezept mit Zutaten-Kacheln und Minuten-Leiste; Gerettet mit Ring und
Monatskalender. Tag ändern per Tippen-Menü statt Ziehen, Rezept nur am Tag, von dem es zwei Sachen verbraucht, eigenes
Zeichen „gerettet“ (Blatt im Kreislauf). Einzelheiten: `UEBERGABE.md`, Abschnitt „Lauf 20“.

## Neue Gestaltung zum Testen
„Start“ gibt es zusätzlich als Seite, auf der jede Sache, die als Nächstes weg muss, eine Kachel mit Foto, Name, Menge und Tag hat, zwei nebeneinander (`BoldFridge.swift`):
die Überschrift sagt es als Satz („Reis und Spinat müssen heute weg“), alles Spätere steht kleiner auf ein oder zwei Böden (feine Linie; was nicht passt, steht als „+10 weitere“ auf dem letzten Platz der Reihe), darunter klein und ruhig, immer ganz sichtbar, jeder Satz auf seiner Zeile,
„Tage geschätzt, das Datum auf der Packung gilt.“ und der Allergie-Hinweis, und ein Knopf mit dem passenden Rezept (ohne Rezept: Foto). Ist heute nichts fällig, rückt der nächste Tag auf.
Abgelaufenes geht vor: ein Block über der Überschrift mit Bild, Name, „abgelaufen“ und dem vollständigen Warnsatz; es kommt nie in das vorgeschlagene Rezept. Menge, genaue Tage und „Ganze Liste“ stehen
im Menü jeder Sache, oben stehen „Hinzufügen“ (Foto oder von Hand) und das Profil. Die Fotos sind `photo_<Name>` im Ordner `Food` (KI-erzeugt, freigestellt); fehlt eines, steht dort die Zeichnung. 26 weitere Fotos nur für diese Gestaltung (`FoodExtra.swift`: Pilze, Gurke, Hackfleisch, Saft …) haben eigene Wörter je Sprache; im Zweifel steht die Kiste der Gruppe da, nie ein falsches Bild. Hält alles noch, stehen die nächsten bis zu vier Sachen auf Kacheln. Steht sonst nichts auf der Seite, füllen sie die Fläche: eine groß, zwei untereinander über die ganze Breite (`BoldFridgeMath.fillPicture`); die Kacheln teilen sich die Höhe bis zum Hinweis. In den Bedienungshilfen-Schriftgrößen folgt unter Überschrift, Rat und Knopf die
bisherige Zeitleiste. Umschalten: Profil, letzter eigener Abschnitt, nur in Testversionen
(`LookVariant.swift`, voreingestellt „Bisher“). Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.
Ebenfalls nur in der neuen Gestaltung (`BoldStates.swift`): Passt kein Rezept zum Profil, stehen Grund, Vorrat und „Andere Rezepte vorschlagen“ im ersten Bild; „Gerettet“ ohne Gerettetes zeigt das Dringendste mit „Schon gegessen“.

## Hinweise
- Haltbarkeit und Wert sind KI-Schätzungen aus dem Foto und so beschriftet.
- Vorrat, Rezepte, Einkaufsliste und Einstellungen nur auf dem iPhone (mit iCloud-Sicherung auch dort). Zur Auswertung
  geht nur, was im Datenblatt steht. Der Zähler der Gratis-Fotos liegt im Schlüsselbund und bleibt nach dem Löschen.

## Wünsche an den Kern
- Optionaler Text-Modus für `ScanFlowView` (Rezept nur aus dem Vorrat, ohne neues Foto).

## Datenblatt (Messlatte 3.0): was das iPhone verlässt

Stand 2026-12-29 (Prüfrunde Lauf 1: Freitext ergänzt. Lauf 16, F10: im Code geprüft, `Recipe.swift` `context` und
`FridgeResultView.refreshChanges`; die Zustimmung `kern.consent.send.detail` nennt jetzt auch Personen, Kochzeit, Können
sowie abgewählte, ergänzte und beanstandete Zutaten, in 8 Sprachen).

| Feld | Warum | Wann | An wen |
| --- | --- | --- | --- |
| Foto (1 bis 3: Kühlschrank, freiwillig Gemüsefach und Vorratsschrank) | als JPEG neu gerechnet, höchstens 1280 Pixel, ohne Ort und Kameradaten (`ImagePrep.swift` im Kern) | bei jeder Auswertung | Vermittler (Cloudflare Worker, speichert nichts) → KI-Dienst (OpenAI) |
| App-Kennung, Sprache, Region (z. B. „de“, „DE“) | für Sprache und Währung der Antwort | bei jeder Auswertung | wie oben |
| Geräte-Kennung (X-Device-Id) | zufällige Kennung aus dem Schlüsselbund ohne Personenbezug, nur für die Begrenzung auf 30 Anfragen pro Minute; der Vermittler speichert und protokolliert sie nicht, Cloudflare hält nur etwa eine Minute einen Zähler | bei jeder Auswertung | nur Vermittler |
| Ernährungsweise, Allergien | damit kein Rezept dagegen verstößt | bei jeder Auswertung | wie oben |
| Personen, Kochzeit, Können | für passende Rezepte | bei jeder Auswertung, sofern im Fragebogen beantwortet | wie oben |
| Grundvorrat „Das habe ich immer da“ (selbst eingetragen, höchstens 250 Zeichen) | damit er nicht auf die Einkaufsliste kommt | wenn eingetragen | wie oben |
| Namen bald ablaufender Vorräte | „zuerst aufbrauchen“ | wenn welche fällig sind | wie oben |
| Abgewählte und ergänzte Zutaten | für „Neue Rezepte“ nach dem Abhaken | nur auf Tippen | wie oben |
| Freitext „Noch etwas da, das man nicht sieht?“ (optional, selbst geschrieben) | damit Rezepte auch Dinge nutzen, die nicht im Foto sind | nur wenn ausgefüllt | wie oben |
| Ernährung, Allergien und die beanstandeten Zutaten | für „Andere Rezepte vorschlagen“, wenn alle Rezepte ausgeblendet waren | nur auf Tippen | wie oben |

Nicht gesendet: Mengen und Daten des Vorrats, Einkaufsliste, Kochverlauf.

Wann: nur nach der Zustimmungs-Seite (Kern-Runde 1) und nur beim Tippen auf Auslösen oder „neu auswerten“. Kein Aufruf
nach Ablehnung, kein Konto, keine Werbe- oder Analyse-Dienste. Alles andere (Verlauf, Fragebogen-Antworten außer den
genannten, Export) bleibt auf dem iPhone. Prüfung am gebauten Stand (Netzwerk mitschneiden) steht aus, bis dahin gilt
A17 höchstens als „teilweise“.
