# Wandklar

**Zweck:** Fleck an Wand, Decke, Fenster oder Fuge fotografieren und sofort wissen: Schimmel, Feuchte oder
Bauschaden? Wie dringend, wie groß, warum, und was jetzt hilft. Danach begleitet die App die Stelle über Wochen,
bis sie weg ist.

**Zielgruppe:** Mieter und Eigentümer in Deutschland, Österreich und der Schweiz, die einen Fleck entdeckt haben
und nicht wissen, ob sie lüften, putzen, den Vermieter informieren oder eine Fachfirma holen sollen.

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.wandklar` |
| Proxy-ID | `mold` (`proxy/src/recipes/mold.ts`) |
| Abos | `wandklar.premium.yearly` (Vorschlag 29,99 €, 7 Tage gratis), `wandklar.premium.monthly` (5,99 €) (kein Wochenabo, Messlatte A4) |
| Gratis | 3 Befunde; Nachkontrollen gespeicherter Stellen sind frei (`Recipe.scanConfig`, `isFreeOfCharge`); alles andere ohne Abo |
| Aufbau | Leiste mit Mittelknopf, Fragebogen mit Balken, Zeilen, linksbündig, drei Seiten → sofort erstes Foto, Bezahlseite „Vergleich“, Analyse mit Scan-Strahl, ohne Kamerarahmen, Fahrplan als Zeitleiste, Karten mit Schatten, kantige einfarbige Knöpfe, reiner Hintergrund, Serifenschrift sehr fett (Zeile „Wandklar“ in `docs/VARIANTEN.md`) |
| Farben | Grunddesign „Klarblau“ (seit 14.12.2026, Empfehlung `entwuerfe/auswahl.html`): Blau `#1F5FAE`, Hellblau `#0B7FA0`, serifenlose kräftige Schrift |
| Bereiche | Prüfen · Verlauf · (Kamera) · Lüften · Profil |
| Sprachen | DE, EN, FR, ES, IT, PT, NL, PL mit Auswahl im Profil |

## Eigener Nutzen
- **Befund im Gutachten-Stil:** Art (Schimmel, Feuchtefleck, Kondenswasser, Salzausblühung, Wasserschaden, Riss ...),
  Dringlichkeit in drei Stufen, geschätzte Fläche mit Alltagsvergleich und Leiste bis zur 0,5-m²-Grenze,
  wahrscheinliche Ursachen in Prozent, was heute zu tun ist, Gesundheitshinweis.
- **Ursachen-Check:** neun Ja/Nein-Fragen (Außenwand, beschlagene Fenster, Wäsche, Möbel, nach Regen, Bad darüber,
  Sockel mit Salzrand, Neubau/neue Fenster, auch im Sommer). Die Antworten verschieben die Einschätzung aus dem Foto
  auf dem Gerät; dazu passender Rat je Ursache.
- **Fotoverlauf je Stelle:** jede Stelle (Raum + eigene Bezeichnung) sammelt ihre Fotos. Bei der Nachkontrolle
  vergleicht die App vorher/jetzt, zeigt „wächst / unverändert / wird kleiner“ (erst ab 20 % Unterschied) und
  eine Kurve der Fläche. Erinnerung zur Nachkontrolle.
- **Lüftungsplan mit Erinnerungen:** wie oft und wie lange stoßlüften, je nach Personen, Wäsche in der Wohnung und
  Jahreszeit; Termine zum Abhaken, Serie.
- **Wohnklima:** Hygrometer-Werte eintragen; Bewertung, Taupunkt und geschätzte Feuchte an einer kalten Ecke
  (ab 80 % Schimmelgefahr), Verlauf mit Wohlfühlbereich 40–60 %.
- **Mängelanzeige an den Vermieter:** fertiger Text mit Ort, Beschreibung, erstem Datum, Anzahl Fotos, Entwicklung
  und Frist (7/14/21 Tage) zum Anpassen und Teilen; letztes Foto teilen; „als gemeldet“ markieren.
- **Fahrplan je Stelle:** Foto → Ursache prüfen → Lüftungsplan → entfernen *oder* Fachleute → Vermieter (nur Mieter)
  → Nachkontrolle → abschließen.

**Abgrenzung zu Handfest:** keine Reparaturkosten, keine Angebote. Wandklar geht um Wohnklima, Ursache und den
Verlauf einer Stelle über die Zeit.

## Sicherheit (in der App selbst geprüft und getestet)
- Anleitung zum Selbst-Entfernen nur bei wahrscheinlichem Schimmel unter 0,5 m², nur oberflächlich, ohne empfindliche
  Personen im Haushalt (Kinder, Asthma/Allergie, Schwangerschaft, schwaches Immunsystem) und ohne Hinweis auf Leck
  oder aufsteigende Feuchte (Schimmelleitfaden des Umweltbundesamts). Sonst „Fachleute nötig“, auch wenn die KI
  etwas anderes meint.
- Die App setzt die Dringlichkeit nie herunter, nur hinauf (große Fläche, empfindliche Personen, Wasserschaden).
- Keine medizinische Beratung (Hinweis bei jedem Befund und im Profil). Hinweise zum Mietrecht sind allgemein,
  die Mängelanzeige ist ein Muster, keine Rechtsberatung.
- Kein Mindestalter über die App-Store-Einstufung hinaus.

## Offene Punkte (Niels)
- Name „Wandklar“ ist ein Arbeitsname: vor dem Start im App Store prüfen, ob er frei ist.
- Datenschutz- und Hilfeseite: Name, Anschrift und Support-Adresse eintragen (`docs/wandklar/`).
- App-ID, App in App Store Connect und die drei Abos anlegen (wie in `docs/EINRICHTUNG.md`).

## Datenblatt (Messlatte 3.0, Regel 4)

Gespeichert wird nur auf dem iPhone. Zur Auswertung verlässt das Gerät nur, was hier steht. **Wann:** erst nach der
Zustimmung zur KI-Auswertung und nur, wenn der Nutzer „Auswerten“ tippt; bei Ablehnung nichts. **An wen:** unseren
Vermittler (Cloudflare Worker, speichert nichts) und von dort an den KI-Dienst (derzeit OpenAI). Ein gespeichertes
Ergebnis wird auf dem Gerät wiederverwendet, ohne neuen Versand.

| Feld | Inhalt | Warum |
|---|---|---|
| Fotos | bis zu 4, auf dem iPhone verkleinert (längste Seite 1280 px) und neu als JPEG gespeichert, dadurch ohne Ortsangaben | die Auswertung |
| `app`, `locale`, `region` | App-Kennung, Sprache und Land der App | Antwort in der richtigen Sprache und Rechtslage |
| `X-Device-Id` | zufällige Kennung dieser Installation, kein Name | Schutz vor Missbrauch (Anfragen je Gerät begrenzen) |
| `description` | nur, wenn der Nutzer beim Fotografieren selbst etwas eintippt | Hinweis an die KI |
| `user_question` | nur, wenn der Nutzer im Ergebnis „Frag nach“ nutzt (höchstens 280 Zeichen, dieselben Fotos erneut) | Antwort auf die Rückfrage |
| `housing` | Miete, Eigentumswohnung oder Haus aus dem Fragebogen | wer zuständig ist |
| `sensitive` | nur, wenn angegeben: Kleinkinder, Lungenleiden, Schwangerschaft, schwache Abwehr | strengere Empfehlung (nie Entwarnung) |
| `room` | Raum der gespeicherten Stelle (z. B. Bad) | typische Ursachen |
| `previous_area` | nur bei Nachkontrolle: vorher geschätzte Fläche in cm² | Vergleich mit dem letzten Befund |

Belegt am gebauten Stand: `Tests/DataSheetTests.swift` fängt jede Anfrage ab und vergleicht sie Feld für Feld mit dieser Liste.

Nicht gesendet: Name, Adresse, Absender-Angaben für Briefe und PDFs, frühere Ergebnisse, Fotos aus dem Verlauf,
Kaufdaten. Noch offen (gilt bis dahin höchstens als „teilweise“): Prüfung am gebauten Stand, dass vor der Zustimmung
und nach Ablehnung kein Aufruf erfolgt, dass die Fotos keine Ortsangaben tragen und dass der Vermittler keine Fotos
in Fehlerprotokolle schreibt.

## Wünsche an den Kern
- `RoadmapView`: eigenes Symbol je Schritt (hier z. B. Kamera, Wind, Brief).
- Kamera: optional ein halbtransparentes Vorher-Foto als Überlagerung, damit Nachkontrollen aus demselben Blickwinkel
  gelingen (gelöst ist es hier nur über den Hinweis im Titel).
- `ScanFlowConfig`: Kontext auch als Zahl übergeben können (jetzt Text ohne Tausenderpunkt).

## Familien-Baustein (Champion der Familie „Zuhause/Pflege“ mit Handfest, Pfotencheck, Rasenrat, Leichtraum)
Herauslösbar angelegt:
- **Stellen mit Nachkontrolle** (Befund, Verlauf je Stelle, Erinnerung zur Nachkontrolle): später gemeinsamer „Fall-Verlauf“.
- **Selbst nachmessen** (`MeasureSheet`, `setMeasured`): KI-Schätzung durch eigene Messung ersetzen; passt auch für Handfest.
- **Fehlendes Foto gezielt anfordern** (`missing_photo` im Rezept, Karte mit „Nochmal fotografieren“): für alle Apps der Familie.
- `Climate` (Taupunkt, absolute Feuchte, Lüften-Check) bleibt Wandklar-eigen.
