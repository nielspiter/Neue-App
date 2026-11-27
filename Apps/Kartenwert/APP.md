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
| Abos | `kartenwert.premium.yearly` (Vorschlag 29,99 €, 3 Tage gratis), `kartenwert.premium.monthly` (5,99 €), `kartenwert.premium.weekly` (2,49 €) |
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
- Vor dem Start prüfen: Nutzungsbedingungen von Scryfall, TCGdex und YGOPRODeck für kommerzielle Apps (bisher frei, mit Bitte um Rücksicht bei der Anzahl der Abfragen).
- Datenschutzseite `docs/kartenwert/privacy.html` und Hilfeseite: Name, Anschrift und E-Mail eintragen.
- Schritte in App Store Connect wie in `docs/EINRICHTUNG.md` (App-ID, App, drei Abos mit den Kennungen oben).

## Wünsche an den Kern
- `PriceHero` mit Nachkommastellen für Kleinbeträge (Karten kosten oft unter 1 €). Gelöst in der App mit eigener Anzeige.
- `MarketComparison`: optionaler Platz für einen „Live-Preis“ je Marktplatz (z. B. Cardmarket-Trend neben der Schätzung).
- `RoadmapStep` mit eigenem Symbol je Schritt (für Sammler-Meilensteine wäre ein Pokal/Schild schöner als die Nummer).
- Proxy: Rezepte könnten nach der KI-Antwort einen Nachschritt haben (z. B. Preis aus einer Datenbank ergänzen), dann müsste die App das nicht selbst tun.
