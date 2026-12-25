# Stilfaden

**Zweck:** Outfit fotografieren und eine ehrliche Bewertung der Kleidung bekommen. Daraus wächst ein digitaler
Kleiderschrank, und jeden Morgen schlägt die App drei Kombinationen aus dem vor, was man schon besitzt.

**Zielgruppe:** Menschen, die morgens schneller entscheiden, mehr aus ihrem Schrank tragen und weniger
Fehlkäufe machen wollen.

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.stilfaden` |
| Proxy-ID | `outfit` (`proxy/src/recipes/outfit.ts`) |
| Abos | `stilfaden.premium.yearly` (Vorschlag 29,99 €, 7 Tage gratis), `stilfaden.premium.monthly` (5,99 €); kein Wochenabo |
| Gratis | 3 Checks (Outfit oder Einzelteil) |
| Aufbau | Leiste mit großem Mittelknopf, Fragebogen mit Abschnitten und mittig, Zeilen-Antworten, Fragen → Plan → App (Bezahlseite erst nach den Gratis-Checks, Messlatte A1), Bezahlseite „Spotlight“, Analyse mit Ringen, Kamera ohne Rahmen, Fahrplan als Karten, Karten mit Schatten, Knöpfe als Kapsel einfarbig, getönter Hintergrund, Serifenschrift halbfett |
| Farben | Pflaume `#712D61`, Safran `#D99A2B` |
| Bildsprache | Nähte (gestrichelte Linien), Stoff-Farbtupfer, Bewertung als Faden mit Knoten |

## Eigener Nutzen
- **Outfit-Rückmeldung (ohne Note):** drei „Fäden“ Farben, Stimmigkeit, Anlass mit je einer Stufe (sehr stimmig /
  passt / ausbaufähig) und einem „weil …“. Was schon passt, kleine
  Tausch-Vorschläge („statt Sneaker → Braune Loafer“), Pflege-Tipp. Zusatzfoto für die Schuhe.
- **Kleiderschrank aus Fotos:** erkannte Teile (Kategorie, Farbe, Material, wie schick, wie warm, Anlässe) wandern mit
  einem Tipp in den Schrank. Einzelteile lassen sich auch allein fotografieren (Zusatzfoto: Etikett).
- **Kombis aus vorhandenen Teilen:** Die KI bekommt die Liste der eigenen Teile und kombiniert nur damit.
  Zusätzlich rechnet die App selbst (ohne Internet) jeden Morgen drei Vorschläge aus.
- **„Heute anziehen“ nach Anlass:** Anlass (Alltag, Arbeit, Verabredung, Sport, Feier, Draußen) und Wetter (kalt,
  mild, warm) wählen. Der Planer achtet auf Farb-Harmonie, wie schick, Wärme, nicht zweimal hintereinander dasselbe,
  und weckt bevorzugt „Schläfer“ (90 Tage nicht getragen). Fehlt etwas, steht es als Lücke da, nie als Kauftipp. „Trage ich heute“ zählt die Teile mit.
- **Kosten pro Tragen:** Kaufpreis eintragen, die App rechnet Kosten pro Tragen, das 30-mal-Ziel und „noch N-mal
  tragen bis höchstens 2 € pro Tragen“. Bilanz mit Schrankwert, Anteil genutzter Teile, Schläfern und Lieblingen.
- Jedes erkannte Teil mit Sicherheitsstufe; schon bekannte Teile erkennt die KI wieder und zählt sie nur als getragen.
- Erkannte Teile im Ergebnis korrigieren (Name, Art, Farbe, Material, „nicht im Bild“) und dasselbe Foto neu auswerten lassen; zählt nicht als neuer Check (höchstens 2-mal je Foto).
- Teile ohne Foto eintragen (kostet keinen Check), Doppelte zusammenlegen.
- Sicherung als Datei und Einlesen auf einem neuen iPhone (frei).
- Schrank jederzeit als Tabelle teilen (frei, auch ohne Abo).
- Fahrplan (erster Look, Schrank füllen, erste Kombi, Preise, Schläfer wecken, 7 Tage Serie), acht Abzeichen,
  Morgen-Erinnerung um 7:15.

## Besonderheiten
- **Nur Kleidung, nie der Körper:** Die KI-Anleitung verbietet jede Aussage über Körper, Gewicht, Figur, Gesicht oder
  Aussehen. Hinweis darauf im Plan und unter jedem Ergebnis. Daher kein Mindestalter nötig.
- Abgrenzung zu Wiederwert: Stilfaden hilft beim **Behalten und Tragen**, nicht beim Verkaufen. Keine Preise,
  keine Marktplätze, keine Inseratstexte.
- Keine Kaufempfehlungen für Marken oder Läden.
- Alles bleibt auf dem iPhone (Schrank, Looks, Fotos, Preise).

## Offene Punkte
- Name „Stilfaden“ auf Marken und App-Store-Verfügbarkeit prüfen (Niels).
- Name und Anschrift in `docs/stilfaden/privacy.html` und Support-Adresse in `support.html` eintragen (Niels).
- Das Beispiel-Ergebnis (Demo-Modus) ist auf Deutsch.
- Beispiel-Schrank für Bildschirmfotos: vier Teile mit freien Fotos (CC0, ohne Gesicht und Marke) in `Resources/Demo/`, zugeschnitten; Herkunft in `qa/beispielfotos/Stilfaden/LIZENZEN.md`.
- Später möglich: Wetter automatisch über WeatherKit, Teile aus einem Outfit-Foto einzeln ausschneiden.

## Wünsche an den Kern
- Soll-Konzept und Punktzahl: `SOLL.md`.
- `ScanFlowView`: Ergebnis-Ansicht erfährt nicht, mit welchem Modus der Ablauf gestartet wurde; die App merkt sich den
  Modus selbst (`scanMode` in `RootView`).
- `Chip`/`InfoPill` als auswählbare Variante (gewählt/nicht gewählt) für Filter; die App nutzt eigene `TagLabel`.

## Datenblatt (Messlatte 3.0, Stand 2026-11-28, Code-Stand nach A11)
Gespeichert wird nur auf dem iPhone (Schrank, Looks, Fotos, Preise, Trage-Tage). Zur Auswertung verlässt nur das hier
Genannte das Gerät, und erst nach der Zustimmung im Kern (A21), nur beim Tippen auf „Auswerten“ oder „Neu auswerten“.
Empfänger: Vermittler (Cloudflare Worker, speichert nichts) und von dort der KI-Dienst (derzeit OpenAI).

| Feld | Inhalt | Wann | Warum |
| --- | --- | --- | --- |
| images | 1 bis 2 Fotos, verkleinert als JPEG neu erzeugt (keine Orts- und Kameradaten) | jede Auswertung | Kleidung erkennen |
| app, locale, region | „outfit“, Sprache, Ländercode | jede Auswertung | Rezept und Sprache |
| X-Device-Id | zufällige Kennung dieser Installation | jede Auswertung | Missbrauchsschutz im Vermittler |
| mode, occasion, weather | Outfit oder Teil, gewählter Anlass, Wetter-Stufe | jede Auswertung | Rückmeldung zum Anlass |
| style, colors, goal | Antworten aus dem Fragebogen | jede Auswertung | Tipps passend zum Stil |
| wardrobe | Namen der eigenen Teile, höchstens 290 Zeichen, keine Preise, keine Fotos | wenn der Schrank Teile hat | Wiedererkennen und Kombis nur aus Vorhandenem |
| description | freiwilliger eigener Satz | nur wenn eingetragen | Zusatzwissen |
| corrections | Korrekturen an erkannten Teilen | nur bei „Neu auswerten“ | A11 |
| question, previous | eigene Nachfrage (höchstens 280 Zeichen) und Kurzfassung des ersten Ergebnisses | nur bei „Nachfragen“ | Nachfragen zum Ergebnis |
| mode = buy | Kauf-Check statt Outfit-Rückmeldung | nur beim Kauf-Check | Abgleich mit dem Schrank |

Nicht gesendet: Preise, Trage-Zählungen, Verlauf, Fotos aus dem Schrank, eigene Kombis, Wochenplan, Alter, Körperangaben.
„Serie fotografieren“ sendet nichts: Freistellen und Farbe laufen auf dem iPhone. Abfang-Test: `Tests/DataSheetTests.swift`. Urteilsfärbend wäre am
ehesten `goal` („wohler fühlen“, „schicker wirken“); es steuert nur die Tipps, das Rezept bewertet Stufen nach Kleidung,
Anlass und Wetter. Am gebauten Stand noch zu prüfen (Test-Strang): kein Aufruf vor oder nach abgelehnter Zustimmung.

## Familien-Baustein (Stilfaden ist Champion der Familie mit Farbsaison, Stand 2026-11-28)
Was später als gemeinsamer Baustein herausgelöst werden soll (erst nach Wiederwert, Rotstift, GainPlate; Kern-Strang entscheidet):
- **Schrank** (`Garment`, `ClosetView`, `StarterPicker`, `Backup.swift`, `ClosetExport`): Teile mit Kategorie, Farbe,
  Preis, Trage-Zählung; Sicherung als Datei mit Fotos; Tabelle teilen. Für Farbsaison: Teile nach Farbtyp markieren.
- **Verlauf und Kalender** (`WearEvent`, `WearCalendar`, `WearMonthCard`, `PlanStore`): getragene Tage, Monatsansicht,
  für morgen vormerken. Reine Rechnungen ohne SwiftData, getestet.
- **Nachfragen und Korrigieren** (`FollowUpSection`, `CorrectPiecesView`, `Corrections`): Folgefrage und neu auswerten mit
  demselben Foto, ohne Check zu verbrauchen. Braucht im Rezept nur die Felder `question`, `previous`, `corrections`, `answer`.
- Schnittstellen sind schon getrennt: Rechnungen in `Planner.swift`/`Corrections.swift` ohne Ansicht, Ansichten bekommen
  Daten und Rückrufe übergeben.

Offen aus der Wiederwert-Prüfung: Beispiel-Einträge mit echten, selbst erzeugten Fotos statt Farbtupfern (für die
Bildschirmfotos). Der schwebende Kamera-Knopf doppelt den Hauptknopf nicht mehr (Karte „Outfit checken“ auf „Heute“ entfernt).
