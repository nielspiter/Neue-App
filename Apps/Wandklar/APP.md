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
| Aufbau | Leiste mit Mittelknopf, ruhige Bezahlseite (`.calm`), Analyse ohne Scan-Strahl (`.calm`), Einstieg mit eingekreistem Beispielfoto (`.showcase`) |
| Farben | Grund `#F4F8FC` / dunkel `#0B0B0F`, weiße Karten, Tinte `#0F1217` für Text und Hauptknöpfe, Himmelblau `#0EA5E9` nur für den Kringel um den Fleck. Kein Grün, kein Verlauf |
| Markenzeichen | Der **Kringel**: Der Nutzer umfährt den Fleck mit dem Finger. Er ist Funktion, nicht Zierde: Er entscheidet den Größenvergleich |
| Anrede | „Sie“ (DE), „vous“ (FR), förmlich (PT); ES, IT, NL, PL wie im Land üblich |
| Bereiche | Prüfen · Verlauf · (Kamera) · Lüften · Profil |
| Sprachen | DE, EN, FR, ES, IT, PT, NL, PL mit Auswahl im Profil |

## Eigener Nutzen
- **Befund im Gutachten-Stil:** Art (Schimmel, Feuchtefleck, Kondenswasser, Salzausblühung, Wasserschaden, Riss ...),
  Dringlichkeit in drei Stufen, geschätzte Fläche mit Alltagsvergleich und Leiste bis zur 0,5-m²-Grenze,
  wahrscheinliche Ursachen in Prozent, was heute zu tun ist, Gesundheitshinweis.
- **Ursachen-Check:** neun Ja/Nein-Fragen (Außenwand, beschlagene Fenster, Wäsche, Möbel, nach Regen, Bad darüber,
  Sockel mit Salzrand, Neubau/neue Fenster, auch im Sommer). Die Antworten verschieben die Einschätzung aus dem Foto
  auf dem Gerät; dazu passender Rat je Ursache.
- **Fotoverlauf je Stelle:** jede Stelle (Raum + eigene Bezeichnung) sammelt ihre Fotos. Der Vergleich sagt immer dazu, worauf er beruht:
  1. **selbst gemessen** (Breite × Höhe, beide Male): Prozent, ab 20 % Unterschied;
  2. **Umrisse**, mit dem Finger auf beiden Fotos gezogen (gleiches Bildformat): ab Faktor 1,5, setzt etwa gleichen Abstand voraus
     (Vorlage über der Kamera), deshalb nur „größer/kleiner“ und nie eine Zahl;
  3. **Schätzung aus dem Foto:** nur ab Faktor 2, sonst „kein klarer Unterschied“.
  Die alte Fläche geht nicht mehr an die KI, damit sie die neue Schätzung nicht beeinflusst.
- **Kontroll-Erinnerung:** am fälligen Tag um 18 Uhr und noch einmal drei Tage später. Als „an“ gezeigt wird sie nur, wenn iOS sie erlaubt;
  sonst steht dort der Weg in die Einstellungen. Antippen öffnet die Stelle.
- **Lüftungsplan mit Erinnerungen:** wie oft und wie lange stoßlüften, je nach Personen, Wäsche in der Wohnung und
  Jahreszeit; Termine zum Abhaken, Serie.
- **Wohnklima:** Hygrometer-Werte eintragen; Bewertung, Taupunkt und geschätzte Feuchte an einer kalten Ecke
  (ab 80 % Schimmelgefahr), Verlauf mit Wohlfühlbereich 40–60 %.
- **Mängelanzeige an den Vermieter:** fertiger Text mit Ort, Beschreibung, erstem Datum, Anzahl Fotos, Entwicklung
  und Frist (7/14/21 Tage) zum Anpassen und Teilen als Text oder PDF; „als gemeldet“ markieren. Wachstum steht nur darin,
  wenn Messungen oder Umrisse es zeigen; über Lüften und Heizen behauptet der Brief nichts.
- **Fahrplan je Stelle:** Foto → Ursache prüfen → Lüftungsplan → entfernen *oder* Fachleute → Vermieter (nur Mieter)
  → Nachkontrolle → abschließen.

**Abgrenzung zu Handfest:** keine Reparaturkosten, keine Angebote. Wandklar geht um Wohnklima, Ursache und den
Verlauf einer Stelle über die Zeit.

## Sicherheit (in der App selbst geprüft und getestet)
- Anleitung zum Selbst-Entfernen nur bei wahrscheinlichem Schimmel unter 0,5 m², nur oberflächlich, ohne empfindliche
  Personen im Haushalt (Kinder, Asthma/Allergie, Schwangerschaft, schwaches Immunsystem) und ohne Hinweis auf Leck
  oder aufsteigende Feuchte (Schimmelleitfaden des Umweltbundesamts). Sonst „Fachleute nötig“, auch wenn die KI
  etwas anderes meint. Ebenso, wenn die Tiefe unklar, das Foto unsicher oder die Frage „Wer wohnt hier?“ unbeantwortet ist.
- Bei jeder Anleitung stehen fest dabei: Brandgefahr bei Alkohol, empfindliche Menschen aus dem Raum, Reiniger nie mischen.
- Kein Rat, den Fleck anzufassen, zu wischen oder zu riechen; keine Entwarnung.
- Die App setzt die Dringlichkeit nie herunter, nur hinauf (große Fläche, empfindliche Personen, Wasserschaden).
- Keine medizinische Beratung (Hinweis bei jedem Befund und im Profil). Hinweise zum Mietrecht sind allgemein,
  die Mängelanzeige ist ein Muster, keine Rechtsberatung.
- Kein Mindestalter über die App-Store-Einstufung hinaus.

## Offene Punkte (Niels)
- Anzeigename Murento: vor dem Start im App Store prüfen, ob er frei ist.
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

Belegt am gebauten Stand: `Tests/DataSheetTests.swift` fängt jede Anfrage ab und vergleicht sie Feld für Feld mit dieser Liste.

Nicht gesendet: Umrisse, frühere Flächen, Name, Adresse, Absender-Angaben für Briefe und PDFs, frühere Ergebnisse, Fotos aus dem Verlauf,
Kaufdaten. Noch offen (gilt bis dahin höchstens als „teilweise“): Prüfung am gebauten Stand, dass vor der Zustimmung
und nach Ablehnung kein Aufruf erfolgt, dass die Fotos keine Ortsangaben tragen und dass der Vermittler keine Fotos
in Fehlerprotokolle schreibt.

## Wünsche an den Kern
- `CoreText.overrides` zur Laufzeit ändern können: Heute stehen die gemeinsamen Seiten nach einem Sprachwechsel erst beim nächsten Start in der
  neuen Sprache (die App sagt das an).
- `proxy/src/recipes/types.ts` `languageName`: Niederländisch und Polnisch fehlen dort (für Murento im eigenen Rezept gelöst).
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
