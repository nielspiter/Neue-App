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
| Gratis | 5 Prüfungen |
| Aufbau | Menü schwebend, Fragebogen mit Balken, Zeilen, mittig, direkt zur Kamera, Bezahlseite „Spotlight“, Analyse mit Ringen, Eck-Rahmen, Fahrplan als Karten, Karten umrandet, Knöpfe abgerundet einfarbig, Hintergrund getönt, Schrift rund/fett |
| Farben | Olivgrün `#4F7F0A`, Gold `#E3A008` |

## Eigener Nutzen
- Bis zu drei Fotos: Gegenstand, Preisschild bzw. Bildschirmfoto der Anzeige, Typenschild oder Mängel.
- Der verlangte Preis wird vom Preisschild oder aus der Anzeige gelesen und lässt sich jederzeit ändern;
  das Urteil (guter Preis, fair, zu teuer; bei unsicherer Erkennung „unsicher“) rechnet die App sofort neu auf dem iPhone. Der Zustand lässt sich umstellen, die Spanne rechnet sich mit.
- Eigene Preis-Skala mit drei farbigen Zonen und Markierung für den verlangten Preis, ein großer Hauptschritt
  („Biete 100 €“), Abstand zum üblichen Gebrauchtpreis, Neupreis zum Vergleich.
- Verhandeln: eigenes Angebot (etwa 15 % unter Preis, nie über Marktwert), Obergrenze „höchstens zahlen“
  passend zum Zweck (für mich / zum Weiterverkaufen), fertiger Satz in drei Tönen zum Kopieren, Teilen oder
  Sagen, mit echten Argumenten aus dem Foto.
- Selbst nachsehen bei Kleinanzeigen, eBay (verkaufte Artikel) und Vinted; kleine Zeile „Falls du es später wieder
  verkaufst“ (bewusst kein Wiederverkaufs-Spielraum, laut Bauvorgabe).
- Prüfliste vor dem Bezahlen zum Abhaken; feste Betrugs-Warnzeichen aus dem gelesenen Anzeigentext (Vorkasse,
  Freunde und Familie, Ausland, außerhalb der Plattform, zu billig); Echtheits-Hinweis bei Markenware.
- „Später entscheiden“: einmalige Erinnerung am nächsten Tag.
- Merkliste mit Fahrplan je Fund: verhandeln, kaufen, behalten oder weiterverkaufen.
- Radar-Start: jeder offene Fund als Punkt, je besser der Preis, desto näher an der Mitte; Ersparnis-Bilanz,
  beste Käufe, Abzeichen, täglicher Spar-Tipp. Zweiter Eingang auf dem Start: Bildschirmfoto einer Anzeige.

## Datenblatt (Fassung 3.0)

Gespeichert wird nur auf dem iPhone (Merkliste, Fotos, Preise, Antworten im Fragebogen). Zur Auswertung werden Foto und die hier genannten Angaben übertragen.

| Feld | Wann | An wen | Warum |
| --- | --- | --- | --- |
| 1 bis 3 Fotos (Gegenstand, Preisschild/Anzeige, Detail), als JPEG (ohne Ortsangaben, am gebauten Stand zu prüfen) | Beim Tippen auf „Prüfen“, erst nach der Zustimmung zur KI-Auswertung | Eigener Vermittler (Cloudflare), weiter an den KI-Dienst (OpenAI) | Gegenstand, Zustand und gezeigten Preis erkennen |
| Freitext „Was weißt du dazu?“ (nur wenn ausgefüllt) | wie oben | wie oben | Modell, Mängel, Preis aus der Anzeige |
| Korrektur von Marke/Modell (nur wenn genutzt) | Beim erneuten Auswerten | wie oben | Ergebnis mit richtigem Modell |
| Land (Region-Kürzel) und Sprache des iPhones | wie oben | wie oben | Währung und Sprache der Antwort |
| Kennung des Rezepts („bargain“) | wie oben | Vermittler | richtige Anweisung wählen |

**Nicht übertragen:** Zweck (selbst nutzen / weiterverkaufen) und bevorzugte Fundorte aus dem Fragebogen, der eingegebene Angebotspreis, die Merkliste, gezahlte Preise. Zweck und Fundorte würden die Preisschätzung färben; sie wirken nur auf dem iPhone (Schmerzgrenze, Tipps). Vermittler und App speichern nichts; der KI-Dienst kann Anfragen kurz vorhalten und nutzt sie nicht zum Training.
Am gebauten Stand noch zu prüfen: kein Aufruf vor der Zustimmung, keiner nach Ablehnung, keine Fotos in Fehlerprotokollen. Bis dahin A17 höchstens „teilweise“.

## Bedarfsblatt (Fassung 3.0)

| Frage | Antwort (Annahmen, keine fremden Kaufquoten als Beleg) |
| --- | --- |
| Wer zahlt? | Privatleute, die oft gebraucht kaufen: Technik, Fahrräder, Möbel, Kinder- und Sportsachen auf Kleinanzeigen, Vinted, Flohmarkt. |
| Wofür? | Schnelles „Verhandeln oder nicht?“, Gegenvorschlag, Prüfliste, Warnzeichen bei Anzeigen. |
| Wie oft? | Gelegenheits-Käufer 1 bis 3 Mal im Jahr (reicht die Gratis-Prüfungen), Viel-Käufer 2 bis 8 Mal im Monat. Nur die zweite Gruppe zahlt. |
| Heutige Alternative | Eigene Suche auf Kleinanzeigen/eBay plus Google Lens oder ChatGPT, kostenlos, 5 bis 15 Minuten je Angebot. |
| Preisform | 5 Prüfungen gratis, danach Monats-Abo 4,99 € oder Jahres-Abo 24,99 €; kein Wochen-Abo. Zu prüfen: Paket „20 Prüfungen“ als Einmalkauf für Gelegenheits-Käufer (Kern-Wunsch Einmalkauf). |
| Zurückstellen, wenn | im Freigabetest der Zielwert für den typischen Preis verfehlt wird (dann kleineres Versprechen ohne Preisurteil) oder weniger als 1 von 20 Testpersonen nach den Gratis-Prüfungen zahlen würde. Zusammenlegen mit Verkaufsklar/Wiederwert ist eine erlaubte Entscheidung des Inhabers. |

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
- Für die Feinschliff-Runde (siehe `SOLL.md`), Zustimmung vor dem ersten Foto ist seit Kern-Runde 1 erledigt:
  Abbuchungstag auf der Bezahlseite (A3), Mindestwartezeit im Analyse-Ablauf abschaltbar (A5).
