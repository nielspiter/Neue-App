# Formwerk (Arbeitsname)

**Zweck:** Körper-Check-in per Foto: Körperfett als geschätzte Spanne, Entwicklung der Muskelgruppen,
Vorher-Nachher-Vergleich über einen 12-Wochen-Plan und konkrete Trainings-Schwerpunkte.

**Zielgruppe:** Erwachsene (18+) in Deutschland und Österreich, die Krafttraining machen und sehen wollen, ob es wirkt.

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.formwerk` |
| Proxy-ID | `physique` (`proxy/src/recipes/physique.ts`) |
| Abos | `formwerk.premium.yearly` (Vorschlag 39,99 €, 7 Tage gratis), `formwerk.premium.monthly` (9,99 €), kein Wochenabo |
| Gratis | 2 Check-ins |
| Aufbau | Zeile „Physique“ aus `docs/VARIANTEN.md`: schwebende Menüleiste, Balken, Kacheln, mittig, Plan dann Bezahlseite, Bezahlseite „Spotlight“, Analyse mit Ringen, Hochformat-Rahmen, Fahrplan als Zeitleiste, gefüllte Karten, abgerundete Verlaufs-Knöpfe, schlichter Hintergrund, Schrift normal/extra fett |
| Farben | Petrol `#0FA3A3`, Indigo `#4F5BD5` |

## Eigener Nutzen
- Check-in mit bis zu drei Fotos (vorne, Seite, Rücken).
- Körperfett nur als Spanne (z. B. 16–20 %) auf neutraler Skala, ohne „Ideal“-Zonen; auf Wunsch ganz ausgeblendet
  („Form-Index“ statt Zahl).
- Sieben Muskelgruppen von 1 bis 10, bezogen auf den eigenen Körperbau, mit Veränderung zum letzten Mal.
- Zwei bis drei Trainings-Schwerpunkte mit Übungen; Start-Seite zeigt sie als Wochenfokus, Einheiten abhaken.
- Vorher-Nachher mit Schieberegler oder nebeneinander, frei wählbare Termine, Teilen nur auf Wunsch.
- 12-Wochen-Fahrplan mit Check-in-Terminen (Rhythmus 1, 2 oder 4 Wochen), Countdown bis zum nächsten Check-in.

## Schutz (wichtig bei diesem Thema)
- Ab 18 über das Geburtsjahr; die KI wertet keine Fotos aus, auf denen jemand minderjährig wirken könnte.
- Hinweis „keine medizinische Beratung“, Hilfe-Adressen bei Essstörungen (BIÖG, ANAD, TelefonSeelsorge).
- Frage zum Körperbild im Fragebogen: bei „belastet mich sehr“ keine Körperfett-Zahlen, behutsamer Ton, Hilfe-Karte.
- Kein Abnehm-Rat bei niedrigem BMI (< 18,5) oder sehr niedriger Schätzung (Männer < 10 %, Frauen < 18 %);
  die KI setzt in diesen Fällen ein Warnzeichen, die App zeigt dann Hilfe statt Definitions-Tipps.
- Keine Bewertung von Attraktivität, keine Vergleiche mit anderen, keine Diäten, Präparate oder Mittel.
- Check-in nach weniger als 3 Tagen: freundliche Rückfrage (verhindert tägliches Kontrollieren).
- Fotos werden nur auf dem iPhone gespeichert; zur Auswertung gehen sie über den Vermittler an die KI und werden dort nicht gespeichert.

## Offene Punkte
- Name „Formwerk“ ist ein Arbeitsname (Markenrecherche vor dem Start).
- App-Store-Einstufung 18+ (Fragebogen „Medizinische Informationen“ und Altersfreigabe in App Store Connect).
- Datenschutzseite: Name und Anschrift eintragen (`docs/formwerk/privacy.html`). Körperfotos sind Gesundheitsdaten
  im Sinne der DSGVO (Art. 9): Einwilligungstext vor dem ersten Foto sollte vor dem Start rechtlich geprüft werden.
- OpenAI kann Fotos mit sehr wenig Kleidung ablehnen; die Tipps bitten deshalb um Sportkleidung.

## Wünsche an den Kern
- `HelpResourcesView` mit eigenem Schließen-Knopf, wenn sie als Blatt geöffnet wird (Formwerk ergänzt ihn selbst).
- Optional: Einwilligungs-Seite vor dem ersten Foto als Fragebogen-Art (z. B. `.consent`), für Apps mit Gesundheitsdaten.

## Datenblatt (Messlatte 3.0): was das iPhone verlässt

Stand 2026-11-28.

| Feld | Warum | Wann | An wen |
| --- | --- | --- | --- |
| Foto (1 bis 3) | als JPEG neu gerechnet, höchstens 1280 Pixel, ohne Ort und Kameradaten (`ImagePrep.swift` im Kern) | bei jeder Auswertung | Vermittler (Cloudflare Worker, speichert nichts) → KI-Dienst (OpenAI) |
| App-Kennung, Sprache, Region (z. B. „de“, „DE“) | für Sprache und Währung der Antwort | bei jeder Auswertung | wie oben |
| Geräte-Kennung (X-Device-Id) | zufällige Kennung aus dem Schlüsselbund ohne Personenbezug, nur für die Begrenzung auf 30 Anfragen pro Minute; der Vermittler speichert und protokolliert sie nicht, Cloudflare hält nur etwa eine Minute einen Zähler | bei jeder Auswertung | nur Vermittler |
| Geschlecht, Alter, Größe, Gewicht (selbst angegeben) | für die Körperfett-Spanne | bei jeder Auswertung | wie oben |
| Ziel und Trainingserfahrung | für die Schwerpunkte und Übungen | bei jeder Auswertung | wie oben |
| „Körperfett ausblenden“ ja/nein | damit Texte ohne Körperfett-Bezug kommen | wenn eingestellt | wie oben |
| Ergänzung des Nutzers (Freitext) | damit die KI korrigiert | nur wenn der Nutzer etwas einträgt | wie oben |

Nicht gesendet (seit Messlatte 3.0): der letzte Check-in mit Körperfett und Schwerpunkten, weil er die neue Schätzung färbt und einen Trend vortäuschen kann. Verglichen wird nur auf dem iPhone. Kein Name, keine Gesichtserkennung.

Wann: nur nach der Zustimmungs-Seite (Kern-Runde 1) und nur beim Tippen auf Auslösen oder „neu auswerten“. Kein Aufruf
nach Ablehnung, kein Konto, keine Werbe- oder Analyse-Dienste. Alles andere (Verlauf, Fragebogen-Antworten außer den
genannten, Export) bleibt auf dem iPhone. Prüfung am gebauten Stand (Netzwerk mitschneiden) steht aus, bis dahin gilt
A17 höchstens als „teilweise“.
