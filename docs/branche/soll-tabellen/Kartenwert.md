# Soll-Tabelle: Kartenwert

Stand 2026-11-30 · erzeugt aus `daten/Kartenwert.txt` mit `qa/soll_tabellen.py` (nicht von Hand ändern).

**Nische:** Sammelkarten fotografieren (gefunden, geerbt, altes Album): Was ist es wert in Euro, und was tue ich damit?

Die vollste und härteste unserer Nischen: über 45 Karten-Scanner, zehn mit mehr als 10.000 Bewertungen; Erkennen, Marktpreis und Sammlung mit Wertkurve sind dort Standard und oft gratis. Alle bauen für Sammler, niemand für Laien mit einem alten Album. Die häufigste deutsche Klage bei fast allen Großen: deutsche Karten werden nicht erkannt oder mit dem englischen Preis bewertet. Verglichen wird mit dem Marktführer (Collectr, Hauptvorlage), der App mit der besten Erkennung und eBay-Belegen (Ludex), der App mit europäischen Preisen gratis (Dragon Shield), der bestbewerteten App im deutschen Store (PokéCardex) und der neuen deutschen App mit Beleg-Link (SCNDX).

**Unser Preis:** Monat 5,99 €, Jahr 53,99 €, 7 Tage kostenlos, dazu 5 Gratis-Auswertungen · **Geprüfte Punktzahl:** 81,5 von 100 (unabhängiger Prüfer, Nachtrag 30.11.), Genauigkeit 3 von 8; nicht zum Einreichen freigegeben

Zeichen: ●●● vorbildlich · ●● vorhanden · ● schwach oder beklagt · – fehlt · k. A. nicht belegt.

## Vergleichs-Apps

| App | Markt | Bewertung | Preise | Warum |
|---|---|---|---|---|
| Collectr | USA / international | 4,9 Sterne (71.133 USA), DE 4,7 (1.497), geschrieben DE 3,2 | Monat 7,99 €, Jahr 59,99 €; Grundfunktionen gratis | Marktführer, Sammlung als Depot mit Wertkurve |
| Ludex | USA | 4,7 Sterne (28.416 USA), DE 4,3 (63) | Monat 3,99–29,99 €, Jahr 44,99–249,99 € | Beste Erkennung, Links zu echten eBay-Verkäufen |
| Dragon Shield | international | 4,6 Sterne (13.831 USA), DE 4,5 (360) | Monat 1,99–3,99 €, Jahr 29,99–39,99 €; gratis nutzbar | Europäische Preise gratis, Export, Tausch |
| PokéCardex | Deutschland / Europa | 4,8 Sterne (718 DE), geschrieben 4,2 | Woche 2,49 €, Monat 4,99 €, Jahr 49,99 €; 30 Scans gratis | Beste geschriebene Noten im deutschen Store |
| SCNDX | Deutschland | 4,2 Sterne (21 DE) | Monat 5,49 oder 10,99 €, Jahr 44,99–99,99 €, dazu Pakete | Deutsche Karten, Preis nur mit Beleg-Link |

## Design und Optik

| Unterkategorie | Merkmal | Collectr | Ludex | Dragon Shield | PokéCardex | SCNDX | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Erscheinungsbild | Gesamtwert groß auf dem Start | ●●● große Zahl mit Kurve | k. A. | ●● | k. A. | ●● | Gesamtwert groß, belegt und geschätzt getrennt, offene Karten daneben gezählt | **Umgesetzt** |  |
| Erscheinungsbild | Kartenbild überall sichtbar | ●●● Kacheln mit Bild | k. A. | k. A. | k. A. | ●●● Ordner mit Preis je Karte | Eigenes Foto auf Ordnerseiten zu je neun, im Fach und im Inserat | **Umgesetzt** |  |
| Erscheinungsbild | Laien-Sprache statt Sammler-Kürzel | ● „Portfolio“-Sprache | k. A. | ● für Spieler | k. A. | k. A. | Einfache Worte statt NM und EX, mit Bildhilfe je Merkmal | **Teilweise** | Worte vorhanden, Bildhilfe (Ecke, Kratzer, Zentrierung) fehlt |

## Usability

| Unterkategorie | Merkmal | Collectr | Ludex | Dragon Shield | PokéCardex | SCNDX | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Einstieg | Preise ohne Bezahlung sehen | ●● | k. A. | ●●● gratis nutzbar | ●● „einzige ohne Abo“ | ● Live-Preise kosten extra | Marktpreise und „Preis nachsehen“ bleiben gratis | **Umgesetzt** |  |
| Einstieg | Tägliche Gratis-Auswertungen | k. A. | ● Grenze 60 Karten | k. A. | ● 30 Scans | k. A. | Jeden Tag einige Auswertungen gratis statt nur fünf einmalig | **Geplant** | Wunsch an den Kern gemeldet, nicht gebaut |
| Einstieg | Ohne Konto, alles auf dem iPhone | k. A. | ● Konto nötig | k. A. | ● Anmeldung, kein Offline | k. A. | Kein Konto, Sammlung nur lokal | **Umgesetzt** |  |
| Einstieg | Deutsch | – | – | – | ●● | ●●● | Deutsch und Englisch | **Umgesetzt** |  |
| Ablauf | Wenige Tipper je Karte | ●●● etwa 2–3 | k. A. | k. A. | k. A. | k. A. | Ein Aufnahme-Knopf, danach „Nächste Karte“ | **Teilweise** | Tipper nicht gemessen |
| Ablauf | Karte berichtigen, Wert rechnet neu | ●● | ● fehlende Karte nicht anlegbar | k. A. | k. A. | k. A. | Name, Set, Nummer, Variante, Sprache, Zustand ändern | **Umgesetzt** |  |

## Technik, Tempo, Verlässlichkeit

| Unterkategorie | Merkmal | Collectr | Ludex | Dragon Shield | PokéCardex | SCNDX | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Auswertung | Erkennt die richtige Karte | ●● teils falsche Karte | ●●● „98 % beim ersten Scan“ | ● „70 % nicht erkannt“ | k. A. | k. A. | 8 von 10 richtig, sonst Auswahl oder „nicht sicher“ | **Teilweise** | Kein Lauf mit echten Karten; Modellwahl vor dem Einreichen |
| Auswertung | Deutsche Karten erkennen | ● als englisch einsortiert | k. A. | ● | ●● Sprache je Karte | ●●● sechs Sprachen | Sprache erkannt, sichtbar und korrigierbar | **Teilweise** | Gebaut; Trefferquote bei deutschen Karten nie gemessen |
| Auswertung | Ehrlich, wenn der Preis von der englischen Ausgabe stammt | ● englischer Preis | k. A. | ● | k. A. | k. A. | Hinweis „Preis der englischen Ausgabe“ am Marktpreis | **Umgesetzt** |  |
| Auswertung | Auflage und Variante (Holo, Reverse, 1. Edition) | k. A. | ●● teils falsche Varianten | k. A. | k. A. | k. A. | Bei Unsicherheit bis drei Ausgaben zum Antippen, unsichere Karte bleibt ohne Preis | **Umgesetzt** |  |
| Auswertung | Karte in Hülle oder Toploader | k. A. | k. A. | k. A. | k. A. | k. A. | Spiegelnde Hülle erkennen, Tipp geben | **Teilweise** | Tipp „Ohne Hülle fotografieren“ steht vor jeder Aufnahme; eine Hülle wird nicht erkannt, Testfall fehlt |
| Daten | Nur Nötiges verlässt das iPhone | k. A. | k. A. | k. A. | k. A. | k. A. | Foto an die KI; an Karten-Datenbanken nur Name, Set, Nummer | **Umgesetzt** |  |

## Funktionsumfang

| Unterkategorie | Merkmal | Collectr | Ludex | Dragon Shield | PokéCardex | SCNDX | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Erkennen | Foto genügt, Rückseite und Ecke freiwillig | ●● | ●● | ●● | ●● | ●● | Ein Foto genügt, Rückseite und Nahaufnahme verbessern den Zustand | **Umgesetzt** |  |
| Erkennen | Viele Karten nacheinander | k. A. | ●● | ●● | k. A. | ●● nur im Abo | Stapel ohne Aufpreis | **Umgesetzt** |  |
| Erkennen | Ganze Album-Seite in einem Foto | k. A. | k. A. | k. A. | k. A. | k. A. | Album-Seite fotografieren: Summe und drei Stapel | **Umgesetzt** |  |
| Erkennen | Suche ohne Foto | ●● | k. A. | k. A. | k. A. | ●●● | Name, Set, Nummer eintippen, gratis, ohne KI | **Teilweise** | Gebaut, aber nur mit englischem Kartennamen |
| Erkennen | Suche mit deutschem Kartennamen | k. A. | k. A. | k. A. | k. A. | ●●● deutsch und englisch gemischt | Deutschen Namen eintippen, App findet die Karte | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen |
| Erkennen | Fremdsprachige Karte übersetzen | k. A. | k. A. | ●● jede Sprache, übersetzt | k. A. | k. A. | Bei japanischer oder anderer fremder Karte den Kartentext auf Deutsch zeigen | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen; heute nur die Sprache als Angabe |
| Preis | Marktpreis in Euro vom europäischen Markt | 1 US-Preise „viel zu hoch“ | ? | 3 Cardmarket täglich | 3 Cardmarket | 2 Euro, Live-Preis extra | Euro-Marktpreis für Magic, Pokémon, Yu-Gi-Oh!; sonst nur Spanne | **Teilweise** | Nur drei Spiele; Nutzungsrecht der Preisdaten beim Inhaber offen |
| Preis | Preis mit Beleg: Quelle, Stand, Link | ? | 3 Links zu eBay-Verkäufen | ? | ? | 3 Beleg-Link | Quelle, Stand und Link an jedem Marktpreis | **Umgesetzt** |  |
| Preis | Ohne Beleg kein Preis | ? | ? | ? | ? | 3 „zeigen wir keinen“ | Ab 20 € ohne Beleg: kein Preis, Knopf „Verkaufte Artikel ansehen“ | **Umgesetzt** |  |
| Preis | Preis je Zustand | ? | ? | ? | ? | ? | Wert sinkt sichtbar mit schlechterem Zustand | **Umgesetzt** |  |
| Preis | Bewertete Karten getrennt | 2 | ? | ? | ? | ? | Wert mit Note nur in der Rechnung „Lohnt das Einschicken?“, nie als Kartenwert | **Umgesetzt** |  |
| Preis | Preisverlauf einer einzelnen Karte | 3 Kurve je Karte | ? | 2 30 Tage | 2 | ? | Kurve je Karte aus gespeicherten Marktpreisen | **Teilweise** | Preise je Karte werden schon Monat für Monat gespeichert, aber nicht als Kurve gezeigt |
| Preis | Preis-Alarm, Wunschliste mit Schnäppchen | 2 Zielpreis | ? | ? | ? | ? | Bewusst nicht: Sammler-Funktion, braucht Server | **Bewusst nicht** |  |
| Zustand und Grading | Zustand aus dem Foto mit Teilnoten | k. A. | k. A. | k. A. | k. A. | k. A. | Vier Teilnoten, Satz in einfachen Worten, „nach Foto beurteilt“ | **Umgesetzt** |  |
| Zustand und Grading | Schäden am eigenen Foto markiert | k. A. | k. A. | k. A. | k. A. | k. A. | Ecke, Kratzer, Zentrierung im Foto zeigen | **Geplant** | Im Vergleich als „besser machen“ geplant; Vorbild Pokiframe |
| Zustand und Grading | „Lohnt sich das Einschicken?“ in Euro | k. A. | k. A. | k. A. | k. A. | k. A. | Kosten, erwartete Note, Mehrwert; erst mit belegtem Preis | **Umgesetzt** |  |
| Verkaufen | Laien-Urteil in einem Satz | – | – | – | – | – | „Vermutlich wertvoll“, „Ein paar Euro“, „Kleinkram“ ganz oben | **Umgesetzt** |  |
| Verkaufen | Einzeln, als Paket oder behalten | k. A. | ●● | k. A. | k. A. | k. A. | Rat je Karte und je Album-Seite mit Summe | **Umgesetzt** |  |
| Verkaufen | Inserat für eine Karte | k. A. | ●● | k. A. | k. A. | k. A. | Plattform wählen, Text aus bestätigten Angaben, Preis nur mit Beleg | **Umgesetzt** |  |
| Verkaufen | Paket-Inserat für Kleinkram | k. A. | k. A. | k. A. | k. A. | k. A. | Paket-Text mit eigenen Fotos, ohne Preis | **Umgesetzt** |  |
| Verkaufen | Direkt aus der App einstellen | k. A. | ●● | k. A. | k. A. | k. A. | Karte bei eBay direkt einstellen | **Neu aufgenommen** | Bisher nicht geplant; heute Text kopieren und Plattform öffnen |
| Verkaufen | Fälschung: Prüfliste statt Urteil | k. A. | k. A. | k. A. | k. A. | k. A. | Prüfliste (Rückseite, Schriftbild, Lichttest), nie „echt“ | **Teilweise** | Nur ein Hinweis „Echtheit prüfen“, die Prüfliste fehlt |

## Drumherum

| Unterkategorie | Merkmal | Collectr | Ludex | Dragon Shield | PokéCardex | SCNDX | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Sammlung | Ordner mit Gesamtwert | ●●● | k. A. | ●● | k. A. | ●● | Sammelordner mit Summe, Filter nach Spiel, Suche | **Umgesetzt** |  |
| Sammlung | Mehrere eigene Ordner | ●● mehrere Sammlungen | k. A. | ●● eigene Ordner | k. A. | k. A. | Eigener Ordner „Album vom Dachboden“ | **Geplant** | In der Übernahme-Liste, nicht gebaut |
| Sammlung | Wertvollste zuerst | k. A. | k. A. | ●● | k. A. | k. A. | Standard-Sortierung nach Wert | **Umgesetzt** |  |
| Sammlung | Wertverlauf der Sammlung | ●●● Kurve, Zeiträume | k. A. | ●● | k. A. | k. A. | Verlauf je Monat aus Marktpreisen gleicher Quelle | **Umgesetzt** |  |
| Sammlung | „Was hat sich bewegt“, Gewinner und Verlierer | ●●● „Top Gainers“ | k. A. | ●● | k. A. | k. A. | Größte Bewegungen der eigenen Karten | **Teilweise** | Nur „Gleiche Karten: + … € seit …“, keine Liste |
| Sammlung | Wochen-Meldung zur Wertänderung | ●● | k. A. | ●● | k. A. | k. A. | Mitteilung „Dein Ordner ist … gestiegen“ | **Geplant** | In der Übernahme-Liste, nicht gebaut |
| Sammlung | Kaufpreis und Gewinn je Karte | ●● | k. A. | k. A. | k. A. | ●● | Kaufpreis eintragen, „seit Kauf etwa …“ | **Umgesetzt** |  |
| Sammlung | Versiegelte Ware (Booster, Displays) | ●● | k. A. | k. A. | ●● | ●● | Versiegelte Packungen erfassen | **Geplant** | Nur als „später“ notiert |
| Sammlung | Set-Fortschritt, Merkliste | ●● Merkliste | k. A. | ●● | ●●● gelobt | k. A. | Bewusst nicht: Sammler-Funktion, Zielperson will verstehen oder verkaufen | **Bewusst nicht** |  |
| Sammlung | Tausch-Rechner | ●● | k. A. | ●● | k. A. | ●●● „Fair tauschen“ | Zwei Stapel vergleichen: wer liegt vorn | **Geplant** | Im Soll als nächste Lücke; Liste „zum Tauschen“ gibt es schon |
| Sammlung | Decks, Regeln, Freunde, Marktplatz | ●● Feed, Auktionen | k. A. | ●●● Decks, Regeln | k. A. | k. A. | Bewusst nicht: für Spieler, lenkt Laien ab | **Bewusst nicht** |  |
| Weitergeben | Liste als Datei, gratis | ● nur im Abo | k. A. | ●●● Tabelle, gratis | k. A. | k. A. | Tabelle mit Wert, Herkunft, Quelle, Stand, Beleg | **Umgesetzt** |  |

## Preis und Bezahlmodell

| Unterkategorie | Merkmal | Collectr | Ludex | Dragon Shield | PokéCardex | SCNDX | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Preis | Preis im Monat | 7,99 € | 3,99–29,99 € | 1,99–3,99 € | 4,99 € (Woche 2,49 €) | 5,49 oder 10,99 € | 5,99 € | **Gebaut, Test offen** | Im Code hinterlegt; Preise bei Apple noch nachsehen |
| Preis | Preis im Jahr | 59,99 € | 44,99–249,99 € | 29,99–39,99 € | 49,99 € | 44,99–99,99 € | 53,99 € | **Gebaut, Test offen** | Im Code hinterlegt; Preise bei Apple noch nachsehen |
| Fairness | Kostenlos testen | ●● Grundfunktionen gratis | ● Jahr nach Testphase abgebucht | ●●● | ●● 30 Scans | k. A. | 5 Gratis-Auswertungen, 7 Tage kostenlos, Abbuchungstag sichtbar | **Umgesetzt** |  |
| Fairness | Ein klarer Preis, kein Wochenabo | ●● | ● viele Stufen | ●● | ● Wochenabo | ● „11 € und nicht unbegrenzt“ | Monat und Jahr, keine Pakete | **Umgesetzt** |  |
| Fairness | Einmal-Paket „Album durchsehen“ | k. A. | k. A. | k. A. | k. A. | ●● Scan-Pakete | Einmalkauf für den einen Anlass | **Geplant** | Zum Prüfen notiert, nicht gebaut |

## Nischen-Zusatznutzen (das rechtfertigt die Spezialisierung)

| Unterkategorie | Merkmal | Collectr | Ludex | Dragon Shield | PokéCardex | SCNDX | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Für Laien mit einem alten Album | Album-Durchsicht mit drei Stapeln | – | – | – | – | – | „3 Karten einzeln, der Rest als Paket“ mit Summe | **Umgesetzt** |  |
| Für Laien mit einem alten Album | Wertvolle Karte schützen | k. A. | k. A. | k. A. | k. A. | k. A. | Hinweis „Noch ohne Schutz“: Hülle und feste Schutzhülle als nächster Schritt | **Umgesetzt** |  |
| Für Laien mit einem alten Album | Geld-Antworten statt Zahlen | – | – | – | – | – | Lohnt Bewerten, lohnt Einzelverkauf, wo verkaufen | **Umgesetzt** |  |
| Für Laien mit einem alten Album | Ehrlich bei unsicherer Erkennung | k. A. | k. A. | k. A. | k. A. | ●● | Offene Karte ohne Preis, nicht in Summe und Verlauf | **Umgesetzt** |  |

## Widersprüche und Auswahl

- Große Zahl mit Kurve (Collectr) gegen „ohne Beleg kein Preis“ (SCNDX): Wir zeigen die Summe nur aus belegten Preisen und Spannen, offene Karten daneben gezählt; die Kurve nur aus Marktpreisen gleicher Quelle.
- Sammler-Umfang (Set-Fortschritt, Decks, Preis-Alarm, Feed bei Collectr, Dragon Shield, PokéCardex) gegen Laien-Klarheit: Als Sammlungs-Verwaltung sind wir nicht zu gewinnen; wir stellen Laien-Antworten nach vorn und lassen Sammler-Funktionen weg.
- Cardmarket-Preise (Dragon Shield, PokéCardex) gegen Rechtslage: Cardmarket vergibt keine neuen Daten-Zugänge. Wir nutzen freie Datenbanken für drei Spiele, nennen die echte Quelle und zeigen sonst nur eine Spanne.
- Tausch-Rechner (SCNDX, Dragon Shield): die Übernahme-Liste sagt weglassen, das Soll führt ihn als nächste Lücke. Gewählt: als geplant führen, weil Eltern und Kinder beim Tauschen einen echten Nutzen haben.
