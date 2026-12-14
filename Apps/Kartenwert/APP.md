# Kartenwert

**Zweck:** Sammelkarte fotografieren und sofort sehen, welche Karte es ist, in welchem Zustand sie ist, was sie
heute in Europa wert ist und ob sich eine professionelle Bewertung (Grading) lohnt. Alle Karten landen in einem
Sammelordner mit Gesamtwert.

**Zielgruppe:** Sammler in Deutschland und Österreich (Spielkarten, Sportkarten, alte Karten), Eltern, die den
Wert der Sammlung ihrer Kinder wissen wollen, und Leute, die Karten tauschen oder verkaufen. Später USA und Japan.

| Was | Wert |
|---|---|
| Name | Kartenwert (Arbeitsname, frei von Marken) |
| Bundle-ID | `com.nielspiter.kartenwert` |
| Proxy-ID | `cards` (`proxy/src/recipes/cards.ts`) |
| Abos | `kartenwert.premium.yearly` (Vorschlag 29,99 €, 7 Tage gratis), `kartenwert.premium.monthly` (5,99 €) (kein Wochenabo) |
| Gratis | 5 Karten-Scans (Sammler wollen mehrere Karten ausprobieren) |
| Aufbau | Menü als schwebende Pille, Fragebogen mit Zähler, Kacheln, mittig, direkt zur Kamera, Bezahlseite „Spotlight“, Analyse mit Scan-Strahl, Hochformat-Rahmen, Fahrplan als Karten |
| Aussehen | Petrol `#0E8A7D` → Blau `#2D6BE0`, Gold `#E3A82B` für Top-Karten; runde, kräftige Schrift; schwebende Karten; zart getönter Hintergrund |

## Eigener Nutzen (was keine andere App der Familie hat)
- **Karte erkennen:** Name, Set, Nummer, Seltenheit, Ausführung (Holo, 1. Edition …), Sprache.
- **Zustand wie beim Händler:** europäische Stufen (MT, NM, EX, GD, LP, PL, PO) und vier Teilnoten
  (Zentrierung, Ecken, Kanten, Oberfläche), dazu sichtbare Mängel. Bis zu drei Fotos: Vorderseite, Rückseite, Nahaufnahme.
- **Echte Marktpreise aus Europa:** Für Magic, Pokémon und Yu-Gi-Oh! holt die App den aktuellen Cardmarket-Trendpreis
  aus freien Karten-Datenbanken (Scryfall, TCGdex, YGOPRODeck, ohne Schlüssel, kostenlos) und passt ihn an den Zustand an.
  Gesendet werden nur Name, Set und Nummer. Für alle anderen Karten gibt es die KI-Schätzung.
- **Grading-Rechner:** erwartete Note, Wert mit Note, minus Wert ohne Note, minus Kosten (im Profil einstellbar) = Mehrwert.
- **Sammelordner:** Karten als Ordnerseiten zu je neun, Suche, Filter, Sortierung, Anzahl, Kaufpreis, Aufbewahrung,
  Lieblingskarten, Tauschliste. Ziehen zum Aktualisieren holt neue Preise.
- **Wert-Bereich:** Gesamtwert, Gewinn seit Kauf, Wert je Art, Top 5, Tauschliste, Sammler-Weg (Fahrplan), Abzeichen.
- **Nächster Schritt** auf der Startseite: wertvolle Karte schützen, veraltete Preise aktualisieren oder nächste Karte scannen.
- **Scan-Serie:** Nach dem Ablegen ist der Hauptknopf „Nächste Karte“, damit man viele Karten am Stück erfasst.

## Besonderheiten
- Keine Marken im App-Namen, Symbol und Store-Material. Spielnamen erscheinen nur als Sachangabe im Ergebnis.
  Bildschirmfotos verwenden erfundene Beispielkarten.
- Hinweis im Profil: unabhängig, nicht mit Kartenherstellern, Cardmarket, eBay oder Kleinanzeigen verbunden.
- Alle Werte sind Schätzungen „ohne Gewähr“; Zustand nach Foto.
- Kein Mindestalter. Viele Sammler sind Kinder: Altersfreigabe in App Store Connect ehrlich ausfüllen (4+ möglich,
  da keine Inhalte von Nutzern und keine Käufe außer dem Abo).

## Offene Punkte für Niels
- **Nichts beantragen nötig für den Start.** Die drei Preis-Datenbanken sind frei und ohne Konto nutzbar.
- **Später, für noch bessere Preise (nur mit Antrag):**
  - Cardmarket-Schnittstelle (offizielle Preise für alle Spiele, auch Sport- und Nischenkarten): Zugang gibt es nur auf Antrag bei Cardmarket
    (help.cardmarket.com, „Cardmarket API“). Für Apps wird meist ein gewerbliches Konto verlangt.
  - eBay-Schnittstelle für verkaufte Angebote („Marketplace Insights“): nur auf Antrag über das eBay-Entwicklerprogramm.
  - USA: TCGplayer nimmt keine neuen Entwickler mehr an; Alternative wäre ein bezahlter Dienst (z. B. Scrydex). Erst prüfen, wenn die USA dran sind.
- Nutzungsbedingungen von Scryfall, TCGdex und YGOPRODeck am 28.11. geprüft, Ergebnis in SOLL.md 7c (Scryfall: keine Bezahlschranke vor den Daten, deshalb „Preis nachsehen“ gratis).
- Datenschutzseite `docs/kartenwert/privacy.html` und Hilfeseite: Name, Anschrift und E-Mail eintragen.
- Schritte in App Store Connect wie in `docs/EINRICHTUNG.md` (App-ID, App, drei Abos mit den Kennungen oben).

## Wünsche an den Kern
- `PriceHero` mit Nachkommastellen für Kleinbeträge (Karten kosten oft unter 1 €). Gelöst in der App mit eigener Anzeige.
- `MarketComparison`: optionaler Platz für einen „Live-Preis“ je Marktplatz (z. B. Cardmarket-Trend neben der Schätzung).
- `RoadmapStep` mit eigenem Symbol je Schritt (für Sammler-Meilensteine wäre ein Pokal/Schild schöner als die Nummer).
- Proxy: Rezepte könnten nach der KI-Antwort einen Nachschritt haben (z. B. Preis aus einer Datenbank ergänzen), dann müsste die App das nicht selbst tun.

## Datenblatt (Messlatte 3.0, Punkt 4)

Gespeichert wird nur auf dem iPhone. Zur Auswertung werden Foto und die folgenden Angaben übertragen. Stand: 2026-11-28, Code-Stand Zweig `claude/project-thread-e4wcma`. Am gebauten Stand geprüft (2026-11-30, CI-Lauf 46375143678, Commit 06948faa): `Tests/DataSheetTests.swift` fängt die Anfrage an den Vermittler und die Abfragen bei Scryfall, TCGdex und YGOPRODeck ab und vergleicht sie Feld für Feld mit dieser Tabelle (6 von 6 grün). Nicht abgedeckt: Aufruf vor der Zustimmung und nach Ablehnung (prüft der Kern).

| Angabe | Wann | An wen | Wofür |
| --- | --- | --- | --- |
| Fotos (1 bis 4, als JPEG neu gespeichert, ohne Ortsangaben) | bei „Auswerten“, erst nach der Zustimmung | Vermittler (Cloudflare Worker, speichert nichts) → KI-Dienst (OpenAI) | Auswertung |
| Münzen (Stand 14.12.2026, Bau nach Platz 1): dieselben Angaben wie oben (Fotos Vorder-/Rückseite, Sprache/Land, optionaler Text, Korrekturen, Ziel `goal`), nur mit App-Kennung `coins` (eigenes Rezept `proxy/src/recipes/coins.ts`) | bei „Auswerten“ im Bereich Münze | Vermittler → KI-Dienst | Auswertung der Münze. Keine neuen Felder; geprüft in `Tests/LeitbildTests.swift` (noch nicht am gebauten Stand) |
| Sprache und Land des iPhones (z. B. „de“, „DE“) | mit jeder Auswertung | Vermittler → KI-Dienst | Sprache der Antwort, Währung und Marktplätze |
| Optionaler Text des Nutzers zum Foto | nur wenn eingetippt | Vermittler → KI-Dienst | Auswertung |
| Korrekturen des Nutzers (`user_correction`) | nur bei „neu bewerten“ | Vermittler → KI-Dienst | neue Auswertung derselben Fotos |
| Gesammelte Spiele und Ziel aus dem Fragebogen (`collects`, `goal`) | mit jeder Auswertung | Vermittler → KI-Dienst | Erkennung erleichtern. Färbt Zustand und Wert nicht |
| Kartenname (englisch), Set-Kürzel, Sammlernummer | nach dem Ergebnis (nur bei Pokémon, Magic, Yu-Gi-Oh! und Euro) oder bei „Preis nachsehen“ (von Hand eingetippt, gratis) | Scryfall, TCGdex oder YGOPRODeck (freie Karten-Datenbanken), direkt vom iPhone, nie mit Foto | Marktpreis abrufen |
| Gemeinsamer App-Schlüssel, App-Kennung und eine zufällige Gerätekennung (`X-Device-Id`, Kern `DeviceID`) | mit jeder Auswertung | Vermittler | Zugang, Wahl des Rezepts, Missbrauchsgrenze. Laut Kern-Strang: zufällig, ohne Personenbezug, vom Vermittler nicht gespeichert; nur Schlüssel der Cloudflare-Begrenzung (Zähler ca. 1 Minute) |

Nicht übertragen: Name, Konto, gespeicherte Teile/Inserate/Karten, Verkaufspreise, Kaufpreise, Standort.

