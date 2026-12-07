# willhaben (Österreich) für Wiederwert: Konzeptnotiz (WW-0067)

Stand: 07.12.2026 (Abrufdatum aller Quellen). Nur Konzept, kein Code. Zugang 2.

## Ehrlicher Vorbehalt

willhaben.at war aus der Arbeitsumgebung nicht lesbar (WebFetch: "unable to fetch from www.willhaben.at"). Die Hosts trendingtopics.eu und leadersnet.at waren ebenfalls gesperrt (Host nicht auflösbar). Es liegt daher **keine Primärquelle von willhaben** vor. Alles unten stammt aus einer einzelnen Websuche (Zusammenfassung von Treffern, 07.12.2026) und gilt als **nicht belegt**, bis es auf den echten Seiten geprüft ist.

## Was die Websuche ergab (Sekundärquellen, ungeprüft)

| Thema | Aussage | Quelle (Abruf 07.12.2026) | Status |
| --- | --- | --- | --- |
| PayLivery (Bezahlen und Versand) | Für Verkäufer kostenlos; Kosten für den Service trägt der Käufer, werden ihm beim Bestellen angezeigt. Ausnahme: Zusteller kann Aufpreis verlangen, wenn die Paketgröße zu klein gewählt wurde. | https://www.trendingtopics.eu/paylivery-willhaben-startet-payment-und-versand-optionen/ (nur als Suchtreffer gesehen, Seite selbst nicht abrufbar; Alter des Artikels unbekannt) | unbelegt, veraltet möglich |
| PayLivery, Reichweite | Nur innerhalb Österreichs. | https://www.eurosender.com/de/verkaufsleitfaden/willhaben (Drittanbieter, nur Suchtreffer) | unbelegt |
| Aktion 2026 | Meldung vom 18.05.2026: willhaben übernimmt "in den kommenden Wochen" die Versandkosten für Fashion und Baby/Kind in Paketgröße XS und S bei PayLivery. Ob sie noch läuft: unbekannt. | https://www.leadersnet.at/news/100169,willhaben-und-post-bauen-ihre-paylivery-zusammenarbeit-weiter.html (nur Suchtreffer; Zuordnung der Meldung zu dieser URL nicht sicher) | unbelegt, vermutlich befristet |

## Nicht belegbar (muss an echten Seiten geprüft werden)

1. **Gebühren für private Inserate**: ob und wann ein Standard-Inserat privat gratis ist, Grenzen je Kategorie, Kosten für Zusatzoptionen (Hervorheben, Top-Anzeige). Keine Quelle gefunden. Prüfen: willhaben Hilfe / "Preise" für Privatpersonen.
2. **Verkäufergebühr bei Bezahlen und Versand**: ob für Verkäufer wirklich 0 Prozent. Prüfen in der Hilfe zu "Bezahlen & Versand" und beim Testinserat.
3. **Kategorien Mode**: genaue Baumpfade (Bekleidung, Damen/Herren/Kinder, Schuhe, Accessoires). Keine Quelle. Prüfen im Inseratsformular (Kategorie-Auswahl) und an echten Anzeigen-URLs. Nicht aus den Kleinanzeigen- oder Vinted-Pfaden ableiten.
4. **Pflichtfelder beim Inserat**: keine Quelle. Erwartet, aber ungeprüft: Titel, Beschreibung, Kategorie, Preis/Preisart, Standort, Fotos je Limit. Ob Zustand, Größe, Marke Pflicht sind, ist offen. Prüfen im Formular, jeweils mit und ohne Konto.
5. **Übergabe-Weg**: ob es eine App mit universellem Link (wie bei `sellURL`) gibt, welche URL "Inserat aufgeben" ist, und ob sich Felder per URL-Parameter vorbefüllen lassen. Keine Quelle. Prüfen: URL im Browser, Verhalten mit installierter App auf einem Gerät, Verhalten ohne Anmeldung. Bis dahin Annahme wie bei den anderen Plattformen: nur die feste Adresse öffnen, Text per Zwischenablage; keine Daten in der URL.
6. **Titel- und Beschreibungslängen, Hashtag-Brauch**: unbekannt.

## Wo willhaben im Code einzufügen wäre (Basis e4wcma @ 6ea55883, Apps/Wiederwert/Sources)

- `Selling.swift`, `enum ListingPlatform` (Zeile ~177): neuer `case willhaben`; in `sellURL`, `marketplace`, `name`, `titleLimit`, `usesHashtags` je einen Zweig. Die Schalter sind erschöpfend, der Compiler zeigt jede Stelle. Zusätzlich die Zeichenkette "ebay" in Zeile ~76 (Empfehlung der Auswertung zu URL) prüfen.
- Gebühren und Währung: `Marketplaces` liegt im Kern (`Packages/PhotoCore/Pricing`), den die Aufgabe nicht ändern darf. Entweder Kern-Paket separat beauftragen (`Marketplaces.willhaben` plus `feesAsOf` aktualisieren) oder in der App eine eigene Gebührenhülle bauen. Erst nach belegten Zahlen (Punkt 1 und 2). Kein Eintrag mit geschätzten Werten.
- `PlatformCategory.swift`: `supports(_:)` bleibt zunächst `false` für willhaben (wie eBay); eigener Zweig in `path(kind:audience:platform:)` erst nach Punkt 3.
- `PlatformOpening.swift`: nutzt nur `sellURL`; ändert sich nicht, wenn Punkt 5 bestätigt ist.
- `SoldElsewhere.swift`: nutzt `ListingPlatform.allCases` für Reihenfolge, Speicherung (`raw`) und Auswahl; ein neuer Fall wandert automatisch in "Verkauf woanders". Der neue Fall muss **hinten** stehen, damit gespeicherte Texte gleich bleiben; `SoldElsewhereTests` ergänzen.
- Auswahl-Listen (`Views/SellPlanView.swift` ~497/519/526, `Views/ListingCheckCard.swift` ~157) und `PriceChoice.swift` ~97 laufen über `allCases`; Layout mit vier Plattformen (Dynamic Type, `StackView`) prüfen.
- Texte: neue Schlüssel in DE und EN, danach `python3 scripts/check_strings.py`.
- Tests: `PlatformCategoryTests`, `ShippingTests`, `SoldElsewhereTests` um den neuen Fall erweitern.
- Versand: `Shipping.swift` hat eine eigene Stand-Angabe (`asOf`); PayLivery (nur AT, Paketgrößen) dort erst nach belegten Zahlen.

## Reihenfolge-Vorschlag

1. Echte Seiten prüfen (mit freigegebenem Zugriff auf willhaben.at oder von Hand durch den Inhaber): Punkte 1 bis 5.
2. Danach Code-Paket: Fall, URL, Gebühren (Kern-Frage klären), Texte, Tests.
3. Kategorien erst als eigenes Folgepaket.
