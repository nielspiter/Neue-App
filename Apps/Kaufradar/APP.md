# Kaufradar

**Zweck:** Ein Angebot auf dem Flohmarkt, im Second-Hand-Laden oder in einer Kleinanzeige fotografieren und sofort
sehen, ob der Preis gut ist, was man bieten kann und ob sich Weiterverkaufen lohnt.

**Zielgruppe:** Schnäppchen-Jäger in Deutschland: Flohmarkt- und Kleinanzeigen-Käufer, Second-Hand-Fans und
Menschen, die günstig kaufen und mit Gewinn weiterverkaufen.

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/Kaufradar` / „Kaufradar“ |
| Bundle-ID | `com.nielspiter.kaufradar` |
| Proxy-ID | `bargain` (`proxy/src/recipes/bargain.ts`) |
| Abos | `kaufradar.premium.yearly` (Vorschlag 24,99 €, 3 Tage gratis), `kaufradar.premium.monthly` (4,99 €); bewusst kein Wochenabo |
| Gratis | 3 Prüfungen |
| Aufbau | Menü schwebend, Fragebogen mit Balken, Zeilen, mittig, direkt zur Kamera, Bezahlseite „Spotlight“, Analyse mit Ringen, Eck-Rahmen, Fahrplan als Karten, Karten umrandet, Knöpfe abgerundet einfarbig, Hintergrund getönt, Schrift rund/fett |
| Farben | Olivgrün `#4F7F0A`, Gold `#E3A008` |

## Eigener Nutzen
- Bis zu drei Fotos: Gegenstand, Preisschild bzw. Bildschirmfoto der Anzeige, Typenschild oder Mängel.
- Der verlangte Preis wird vom Preisschild oder aus der Anzeige gelesen und lässt sich jederzeit ändern;
  das Urteil (Schnäppchen, guter Preis, okay und handeln, zu teuer) rechnet die App sofort neu auf dem iPhone.
- Eigene Preis-Skala mit vier farbigen Zonen und Markierung für den verlangten Preis, Preis-Punkte 0 bis 100,
  Abstand zum üblichen Gebrauchtpreis, Neupreis zum Vergleich.
- Verhandeln: eigenes Angebot (etwa 15 % unter Preis, nie über Marktwert), Obergrenze „höchstens zahlen“
  passend zum Zweck (für mich / zum Weiterverkaufen), fertiger Satz in drei Tönen zum Kopieren, Teilen oder
  Sagen, mit echten Argumenten aus dem Foto.
- Wiederverkaufs-Spielraum: Erlös nach Gebühren und Gewinn je Marktplatz (Kleinanzeigen, eBay, Vinted) mit Link
  zum Nachprüfen, höchster Einkaufspreis für Gewinn.
- Prüfliste vor dem Bezahlen zum Abhaken, Warnzeichen für Fälschung oder Betrug.
- Merkliste mit Fahrplan je Fund: verhandeln, kaufen, behalten oder weiterverkaufen.
- Radar-Start: jeder offene Fund als Punkt, je besser der Preis, desto näher an der Mitte; Ersparnis-Bilanz,
  beste Käufe, Gewinn aus Weiterverkäufen, Abzeichen, täglicher Spar-Tipp.

## Besonderheiten
- Hinweis in der App: unabhängig, nicht mit Kleinanzeigen, eBay oder Vinted verbunden. Alle Preise Schätzungen.
- Gebühren der Marktplätze kommen aus dem Kern (`Marketplaces`, Stand 11/2026) und müssen vor dem Start geprüft werden.
- Kein Mindestalter über die App-Store-Einstufung hinaus.
- Abgrenzung: Wiederwert und Verkaufsklar helfen beim Verkaufen eigener Sachen, Kaufradar beim Kaufen.

## Offene Punkte
- Name im App Store und Marke prüfen (Niels).
- Name und Anschrift in `docs/kaufradar/privacy.html` und Support-Adresse in `support.html` eintragen (Niels).
- Preise beruhen auf dem Wissen der KI, nicht auf Live-Daten der Marktplätze.

## Wünsche an den Kern
- Eigene Lösung: Angebote werden nach unten gerundet, `Deal.roundDown`, damit ein Vorschlag nie über dem
  Marktwert liegt; `Money.roundedToFriendly` rundet kaufmännisch.
- Für die Feinschliff-Runde (siehe `SOLL.md`): Zustimmungs-Bildschirm vor dem ersten Foto (Messlatte A21),
  Abbuchungstag auf der Bezahlseite (A3), Mindestwartezeit im Analyse-Ablauf abschaltbar (A5).
