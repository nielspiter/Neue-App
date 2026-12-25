# Grünteller (Arbeitsname, Ordner `Gruenteller`)

**Zweck:** Teller fotografieren und sehen, ob die sechs Nährstoffe stimmen, auf die man bei veganer Ernährung achten
muss: Protein, Eisen, Calcium, Jod, Vitamin B12 und Omega-3. Schätzung, keine Diagnose.

**Zielgruppe:** Menschen ab 16, die vegan leben oder gerade umsteigen (Deutschland, Österreich, Schweiz zuerst).

| Was | Wert |
|---|---|
| Anzeigename | Grünteller |
| Bundle-ID | `com.nielspiter.gruenteller` |
| Proxy-ID | `vegan` (`proxy/src/recipes/vegan.ts`) |
| Abos | `gruenteller.premium.yearly` (Vorschlag 29,99 €, 7 Tage gratis), `gruenteller.premium.monthly` (5,99 €); kein Wochenabo (Messlatte A4) |
| Gratis | 3 Teller-Fotos; Wochen-Ampel, Einkaufsliste, Ergänzungen, Erinnerungen und Verlauf immer frei |
| Aufbau (Zeile „Grünteller“ in `docs/VARIANTEN.md`, Welle 2) | Menü mit großem Mittelknopf, Fragebogen in Abschnitten, Zeilen, mittig, Fragen → Ziele → App (Bezahlseite erst nach den 3 Gratis-Fotos, Messlatte A1), Bezahlseite als Vergleichstabelle, Analyse als Liste zum Abhaken, Kamerarahmen mit Ecken, Fahrplan als nummerierte Karten, erhabene Karten, abgerundete Knöpfe mit Verlauf, schlichter Hintergrund, runde Schrift fett |
| Farben | Waldgrün `#3B8F5A`, Kurkuma-Gelb `#E0A526`; je Nährstoff eine eigene Farbe |
| Datenschutz | `docs/gruenteller/privacy.html`, `docs/gruenteller/support.html` |

## Eigener Nutzen (anders als GainPlate und Restlos)
- **Wochen-Ampel** für B12, Eisen, Protein, Omega-3, Jod und Calcium: Schnitt der erfassten Tage der Woche,
  Stufen „gut erfasst“ ab 90 %, „etwas erfasst“ ab 60 %, sonst „wenig erfasst“ (nie „Mangel“). Ein einzelner Tag zählt höchstens mit 150 %, damit ein Ausreißer keine Lücke verdeckt.
  Tippen auf ein Licht erklärt den Nährstoff und zeigt gute vegane Quellen.
- **Ergänzungen abhaken** (B12, Jod-Tablette, Algenöl). B12 wahlweise als Tages- oder Wochen-Dosis.
- **Ergebnis als Nährstoff-Blüte:** sechs Blätter um das Foto, jedes so lang wie der Anteil am Tagesziel. Dazu
  „Stark bei …“, „Kaum dabei …“, **Vegan-Check** (z. B. Honig, Käse), Tipp zur Aufnahme (Vitamin C und Eisen).
- **Tausch-Ideen aus dem Foto** (die KI bevorzugt die Lücken der Woche), mit einem Tipp auf die Einkaufsliste.
- **Einkaufsliste der Lücken:** Vorschläge aus einer festen, geprüften Liste je Nährstoff, eigene Einträge, teilen
  per Teilen-Menü. Erinnerung am Abend vor dem Einkaufstag.
- **Verlauf:** grüne Lichter je Woche (4 Wochen), Fahrplan bis zur „grünen Woche“ inklusive Blutwerte-Check
  beim Arzt, Abzeichen.

## Besonderheiten
- Mindestalter 16, Essstörungs-Hilfe und Gesundheitshinweis aktiv. Kalorien werden nur klein angezeigt, es gibt kein
  Kalorienziel.
- Ziele angelehnt an DGE/ÖGE/SGE-Referenzwerte für Erwachsene (Jod 150 µg, B12 4 µg, Calcium 1000 mg, unter 19 Jahren
  1200 mg, Eisen Frauen 15 mg / ab 51 und Männer 11 mg, Omega-3 als ALA 1,1 bis 1,6 g, Protein 0,9 bis 1,2 g je kg).
  Schwangere bekommen einen Hinweis, die Ziele werden nicht verändert.
- KI-Anleitung: keine Medikamente, keine Eisentabletten, keine Algen als Jodquelle (zu viel Jod möglich).

## Offene Punkte (Niels)
- Name prüfen (Markenrecht, App Store). „Grünteller“ ist ein Arbeitsname.
- Datenschutz- und Hilfeseite: Name, Anschrift, E-Mail eintragen (gelb markiert).
- App-ID, App in App Store Connect und die drei Abos anlegen (wie in `docs/EINRICHTUNG.md`).
- Vor dem Start: Schätzungen mit echten Fotos prüfen, ideal ein kurzer Blick einer Ernährungsfachkraft auf
  die Zielwerte (`Sources/Nutrition.swift`) und die Lebensmittel-Liste (Texte `food.*`).

## Datenblatt (was das iPhone verlässt)

Gespeichert wird nur auf dem iPhone. Zur Auswertung gehen erst nach der Zustimmung und nur beim Tippen auf
„Auswerten“ an unseren Vermittler (Cloudflare) und von dort an den KI-Dienst (OpenAI):

| Feld | Inhalt | Wozu |
| --- | --- | --- |
| Foto(s) | bis zu 4 Tellerfotos als JPEG | Auswertung |
| Beschreibung | nur wenn selbst eingetippt (z. B. „mit Hafermilch“) | Auswertung |
| `focus` | Namen der Nährstoffe, die diese Woche schwach erfasst sind | Tausch-Ideen auf die Lücke richten |
| `supplements` | welche Präparate angehakt sind (b12, iodine, algae) | keine Tausch-Ideen für schon gedeckte Nährstoffe |
| App, Sprache, Region | `vegan`, z. B. `de`, `DE` | Antwortsprache |
| Geräte-Kennung | zufällige Kennung ohne Namen (Kern) | Missbrauchsschutz am Vermittler |

Nicht gesendet: Gewicht, Alter, Geschlecht, Schwangerschaft, Verlauf, Einkaufsliste. Urteilsfärbend ist keins der
Felder: `focus` und `supplements` ändern nur die Tausch-Ideen, nicht die geschätzten Nährwerte (steht so in
`proxy/src/recipes/vegan.ts`). Beleg: `Tests/DataSheetTests.swift` fängt jede Anfrage im Simulator ab und vergleicht
sie Feld für Feld mit dieser Liste (Foto, bis 4 Fotos, Beschreibung, Eintragen ohne Foto sendet nichts). Noch zu prüfen am gebauten Stand (Fassung 3.0): kein Aufruf vor der Zustimmung,
keiner nach Ablehnung, keine Ortsangaben im Foto.

## Wünsche an den Kern
- ~~Zustimmung vor dem ersten Foto (A21)~~: erledigt in Kern-Runde 1.
- Bezahlseite: Kopfbild je App (hier ein Teller) statt nur Symbol.
- ~~Teller aus dem Verlauf erneut einfügen~~: in der App gelöst („Schon mal gegessen“ beim Eintragen ohne Foto).
- Ergebnis-Ansicht: „Zutat ergänzen und neu auswerten“ (Messlatte A11, Vorlagen-Blatt): Text der Ergänzung als
  `description` mit demselben Foto erneut schicken; das Ergebnis aus dem Speicher darf dabei nicht greifen.
- Nachfragen zum Ergebnis (Messlatte 3.2 Nr. 32): ein Frage-Feld unter dem Ergebnis, das Foto und bisheriges Ergebnis
  als Zusammenhang mitschickt; Antworten nur in Worten, ohne neue Nährwert-Zahlen.
