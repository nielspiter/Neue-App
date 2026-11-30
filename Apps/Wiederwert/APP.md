# Wiederwert

**Zweck:** Teil fotografieren (Schwerpunkt Kleidung, Schuhe, Taschen; auch andere gebrauchte Gegenstände, Umfang in SOLL.md) und daraus ein geprüftes Inserat machen: nur belegte Angaben, eine grobe Preis-Orientierung, der direkte Weg zu echten verkauften Artikeln, eigener Preis, Übergabe an Vinted, Kleinanzeigen oder eBay, dazu Stapel, Fahrplan und Einnahmen.

**Zielgruppe:** Menschen in Deutschland, die Kleidung, Schuhe und Accessoires privat verkaufen (Vinted,
Kleinanzeigen, eBay).

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.wiederwert` |
| Proxy-ID | `resale` (`proxy/src/recipes/resale.ts`) |
| Abos | `wiederwert.premium.yearly` (30,99 €, 7 Tage gratis), `wiederwert.premium.monthly` (4,99 €); so in App Store Connect angelegt (Stand 30.11.2026) |
| Gratis | 3 erfasste Teile |
| Aufbau | Menü klassisch, Fragebogen mit Zähler und mittig, direkt zur Kamera, Bezahlseite „Spotlight“, Analyse mit Ringen, Hochformat-Rahmen, Fahrplan als Stufen |
| Farben | Violett `#5B3DF5`, Pink `#E0457B` |

## Eigener Nutzen
- Bis zu drei Fotos: Teil, Etikett, Mängel.
- Marke, Zustand und eine grobe Preis-Orientierung (ehrlich gekennzeichnet: im Test lag nur jedes zweite bis zehnte Teil in der Spanne).
- Hauptknopf „Verkaufte Artikel ansehen“: eBay-Suche nach verkauften Artikeln, gefüllt nur mit belegten Angaben. Danach eigener Preis (eintippen, „Orientierung nehmen“ oder „Wie letzter Verkauf“).
- Geprüftes Inserat: nur belegte Angaben, abhaken, kopieren oder mit einem Knopf an die Plattform übergeben; „Dir bleiben“ nach Gebühren.
- Versandkosten nach Paketgröße: Die App schlägt aus der Art des Teils eine Größe vor, der Verkäufer wählt. Auf Vinted zahlt der Käufer (Erlös unverändert, die Größe steht im Inserat); bei Kleinanzeigen und eBay zahlt der Käufer das Porto zusätzlich oder, bei „Versand inklusive“, geht es vom Erlös ab. Die Rechnung nennt Paket, Quelle und Stand.
- Stapel für mehrere Teile nacheinander, Angebotsprüfung mit eigenem Vergleichspreis.
- Verkaufs-Fahrplan je Teil wie eine Paketverfolgung: Preis festlegen, einstellen, verkaufen, verschicken.
- Einnahmen-Übersicht mit Sparziel; eigene Verkäufe („geschätzt → erzielt“) werden zum eigenen Richtwert.

## Besonderheiten
- Hinweis in der App: unabhängig, nicht mit Vinted, Kleinanzeigen oder eBay verbunden. Preise sind grobe Orientierung, keine Vorhersage.
- Gebühren der Marktplätze stehen im Kern (`Marketplaces`, Stand 11/2026) und müssen vor dem Start geprüft werden.
- Kein Mindestalter über die App-Store-Einstufung hinaus.

## Porto-Tabelle (Stand 11/2026, vor dem Start prüfen)

Hinterlegt in `Sources/Shipping.swift` (`Postage`). Privatkunden, online frankiert, Versand innerhalb Deutschlands. Nachgeschlagen am 30.11.2026. In der App steht neben jedem Porto „Quelle: dhl.de, Stand 11/2026“.

| Wahl in der App | Paket | Grenzen | Preis | Quelle |
| --- | --- | --- | --- | --- |
| Päckchen S | DHL Päckchen S | bis 2 kg, 35 × 25 × 10 cm, ohne Sendungsverfolgung | 4,19 € (ab 1.1.2027: 4,49 €, in der App nach Datum umgestellt) | dhl.de, Seite „Paket und Päckchen deutschlandweit versenden“; Änderung laut Pressemitteilung DHL Group vom 13.11.2026 |
| Päckchen M | DHL Päckchen M | bis 2 kg, 60 × 30 × 15 cm, ohne Sendungsverfolgung | 5,19 € | dhl.de |
| Paket bis 5 kg | DHL Paket 5 kg | bis 5 kg, 120 × 60 × 60 cm, mit Sendungsverfolgung | 7,69 € | dhl.de |
| (nicht wählbar, nur in der Tabelle) | DHL Paket 2 kg | bis 2 kg, 60 × 30 × 15 cm, mit Sendungsverfolgung | 6,19 € | dhl.de |
| Vergleich zu Päckchen S | Hermes S-Paket, Haustür | längste plus kürzeste Seite bis 50 cm | 5,79 € | onlinemarktplatz.de (Bericht über die Preisliste seit 2.3.2026); nicht auf myhermes.de gegengelesen, bitte prüfen |
| Vergleich zu Päckchen M | Hermes M-Paket, Haustür | längste plus kürzeste Seite bis 80 cm | 6,99 € | wie oben, bitte prüfen |
| Abholung | – | – | kein Porto | – |

Gerechnet wird nur mit den DHL-Werten; Hermes steht als Vergleichszeile darunter. Ohne gewählte Größe rechnet die App mit keinem Porto. Die Paketgröße ist ein Vorschlag nach Art des Teils (Schuhe, Strick, Hosen: Päckchen M; Jacken, Stiefel: Paket; Oberteile, Kleines: Päckchen S) und gilt erst, wenn der Verkäufer sie übernimmt. Gespeichert je Teil (`ClosetItem.parcelSize`, `shippingIncluded`), nur auf dem iPhone.

## Offene Punkte
- Keine Live-Daten der Marktplätze (Entscheidung des Inhabers 29.11.: Orientierung plus Weg zu echten Verkäufen, kein eBay-Datenzugang).
- Store-Text, Store-Bilder, Hinweise für die Apple-Prüfung und die Abo-Prüfliste liegen in `STORE.md` (Entwurf, Stand 30.11.2026).
- Weitere Länder (eigene Marktplätze je Land) folgen über `Marketplaces` im Kern.

## Wünsche an den Kern
- Keine.

## Datenblatt (Messlatte 3.0, Punkt 4)

Gespeichert wird nur auf dem iPhone. Zur Auswertung werden Foto und die folgenden Angaben übertragen. Stand: 2026-11-28, Code-Stand Zweig `claude/project-thread-e4wcma`. Am gebauten Stand geprüft durch den Abfang-Test `Tests/DataSheetTests.swift` (Muster GainPlate): Jede Anfrage wird im Simulator abgefangen und Feld für Feld mit dieser Tabelle verglichen (Teil-Auswertung mit 3 Fotos, Angebot prüfen, Fragebogen-Angaben, Suchbegriff für verkaufte Artikel).

| Angabe | Wann | An wen | Wofür |
| --- | --- | --- | --- |
| Fotos (1 bis 4, als JPEG neu gespeichert, ohne Ortsangaben) | bei „Auswerten“, erst nach der Zustimmung | Vermittler (Cloudflare Worker, speichert nichts) → KI-Dienst (OpenAI) | Auswertung |
| Sprache und Land des iPhones (z. B. „de“, „DE“) | mit jeder Auswertung | Vermittler → KI-Dienst | Sprache der Antwort, Währung und Marktplätze |
| Optionaler Text des Nutzers zum Foto | nur wenn eingetippt | Vermittler → KI-Dienst | Auswertung |
| Korrekturen des Nutzers (`user_correction`) | nur bei „neu bewerten“ | Vermittler → KI-Dienst | neue Auswertung derselben Fotos |
| Bevorzugte Marktplätze und Verkaufsziel aus dem Fragebogen (`preferred_markets`, `goal`) | mit jeder Auswertung | Vermittler → KI-Dienst | Empfehlung des Marktplatzes, Preisstrategie. Färbt das Urteil nicht über Echtheit oder Zustand |
| Art der Auswertung (`mode` = `check_offer`) | nur bei „Angebot prüfen“ | Vermittler → KI-Dienst | Auswertung als Kaufangebot statt als eigenes Teil |
| Rückfrage des Nutzers zum Ergebnis (`user_question`, höchstens 280 Zeichen) | nur wenn eingetippt | Vermittler → KI-Dienst | neue Auswertung derselben Fotos |
| Suchbegriff aus belegten Angaben des Teils (Art, Marke und Modell nur mit Beleg), ohne Preise | nur bei Tipp auf „Verkaufte Artikel ansehen“ | eBay, als Webseite im Browser der App | Vergleich mit echten Verkäufen |
| Zeitpunkt „Inserat fertig“ (`listingReadyAt`) | beim ersten Kopieren | niemand, bleibt auf dem iPhone | Messung für den Pilot-Test |
| Gemeinsamer App-Schlüssel, App-Kennung und eine zufällige Gerätekennung (`X-Device-Id`, Kern `DeviceID`) | mit jeder Auswertung | Vermittler | Zugang, Wahl des Rezepts, Missbrauchsgrenze. Laut Kern-Strang: zufällig, ohne Personenbezug, vom Vermittler nicht gespeichert; nur Schlüssel der Cloudflare-Begrenzung (Zähler ca. 1 Minute) |

Nicht übertragen: Name, Konto, gespeicherte Teile/Inserate/Karten, Verkaufspreise, Kaufpreise, Standort.


## Familien-Bausteine (Wiederwert ist Champion der Familie mit Kartenwert, Fundwert, Habgut; Stand 28.11.)

Diese Teile sind so gebaut, dass sie sich später als Baustein in den Kern ziehen lassen (keine Abhängigkeit von Kleidung):

| Baustein | Heute in Wiederwert | Wird im Kern zu |
| --- | --- | --- |
| Sammlung mit Stand | `StackStatus`, `StackGroup`, `Selling.stack`, `StackView` (Suche, Gruppen, Gesamtwert, CSV) | Sammlung mit frei benennbaren Ständen, Suche, Gesamtwert und Export |
| Bestätigen vor Weitergabe | `CheckedFact`, `Selling.factsToConfirm`, `ListingCheckCard` | Liste „Angaben bestätigen“, Knopf erst nach Bestätigung frei |
| Text je Plattform | `ListingPlatform` (Titel-Länge, Hashtags, Seite „einstellen“), `Selling.listing`, `Selling.applying` | Plattform-Profile je Familie (Vinted/Kleinanzeigen/eBay, Cardmarket-frei für Karten) |
| Übergabe | Kern `ShareSheet`, `ListingHandover.items`, Link „… öffnen und Text einfügen“ | Kern `HandoverBar` mit Plattform-Link |
| Ladenhüter und Wochenrückblick | `Selling.staleSuggestion`, `Selling.week` | Erinnerung nach X Tagen, Rückblick-Karte |
| Angebot prüfen | `BargainVerdict`, `Selling.bargainVerdict/counterOffer/resaleMargin`, `BargainView` | Kauf-Prüfung für jede Wert-App (verlangter Preis gegen Schätzung) |
| Ehrliche Sicherheitsstufe | `Selling.confidence` (Spanne, Echtheitszweifel, Beleg vom Etikett) | Regel im Kern-Baustein `ConfidenceBadge` |
