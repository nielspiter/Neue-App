# Funktionsvergleich: Kartenwert (Sammelkarte fotografieren, Wert in Euro)

Stand 2026-11-28 · Methode, Kürzel und Noten: `README.md` in diesem Ordner · Keine fremde App wurde installiert.

## Das Wichtigste

1. **Das ist die vollste und härteste unserer Nischen.** Die Suche im deutschen und im US-Store ergab über 45
   Karten-Scanner, zehn davon mit mehr als 10.000 Bewertungen. Erkennen, Marktpreis, Sammlung mit Gesamtwert und
   Wertkurve sind dort Standard und oft kostenlos.
2. **Die mit Abstand häufigste Klage im deutschen Store, bei fast jeder großen App: deutsche Karten.** Sie werden
   nicht erkannt, als englisch einsortiert oder mit dem englischen Preis bewertet (Collectr, PriceCharting, FoilSnap,
   HoloDex, Dragon Shield, MonPrice, Card Value Scanner). Das ist die eine echte Lücke.
3. **Europäische Preise gibt es schon:** Dragon Shield und PokéCardex zeigen Cardmarket-Preise, PokeValue und die
   neue deutsche App SCNDX werben mit europäischen Preisen und Beleg-Link. „Euro“ allein ist kein Vorsprung.
4. **Für Laien baut niemand.** Alle Apps sprechen Sammler an (Portfolio, Grading, Decks, Tausch). Die Person, die ein
   altes Album findet und nur wissen will „ist da etwas Wertvolles dabei und was mache ich damit“, wird nirgends
   abgeholt. Das ist laut `SOLL.md` unsere Zielperson, die App ist aber noch wie für Sammler gebaut.
5. **Ärger:** Wochenabos (bis 8,99 € pro Woche), Scan-Grenzen, Grading hinter der Bezahlschranke, Bewertungs-Bitten,
   falsche Auflage und damit falscher Preis.

## Die Apps

| Kürzel | App | US-Store | DE-Store | Geschrieben (US / DE) | Deutsch | Preise (Käufe in der App) | Letzte Fassung |
| --- | --- | --- | --- | --- | --- | --- | --- |
| CO | Collectr | 4,9 / 71.133 | 4,7 / 1.497 | 4,1 / 3,2 | nein | Monat 7,99 €, Jahr 59,99 €; Grundfunktionen gratis | 19.11.2026 |
| PSA | PSA: Card Tracking & Grading | 4,8 / 66.009 | 4,8 / 432 | 3,5 / 3,5 | nein | keine Käufe; Grading-Dienst kostet extra | 21.11.2026 |
| PC | PriceCharting | 4,8 / 28.178 | 4,6 / 521 | 4,3 / 3,7 | ja | Monat 6,99 €, Jahr 69,99 €; Preise gratis | 12.11.2026 |
| LU | Ludex | 4,7 / 28.416 | 4,3 / 63 | 3,7 / 2,3 | nein | 3,99 bis 29,99 € im Monat, 44,99 bis 249,99 € im Jahr | 26.10.2026 |
| HD | HoloDex | 4,8 / 26.010 | 4,7 / 994 | 3,1 / 2,4 | nein | Monat 7,99 bis 12,99 €, Jahr 24,99 bis 49,99 € | 11.11.2026 |
| CV | Card Value Scanner for Pokemon | 4,7 / 21.886 | 4,6 / 587 | 4,3 / 1,4 | nein | **Woche 8,99 €**, Jahr 29,99 € | 26.06.2024 |
| TP | TCGplayer | 4,3 / 19.890 | 3,5 / 60 | 2,3 / 2,0 | nein | keine Käufe, gratis | 17.11.2026 |
| FS | FoilSnap | 4,7 / 15.971 | 4,6 / 1.215 | 3,7 / 3,7 | ja | 3,99 bis 44,99 € | 26.11.2026 |
| DS | Dragon Shield (Pokémon; eigene Apps für Magic, Yu-Gi-Oh!) | 4,6 / 13.831 | 4,5 / 360 | 4,4 / 2,9 | nein | Monat 1,99 bis 3,99 €, Jahr 29,99 bis 39,99 €; gratis nutzbar | 05.11.2026 |
| PX | PokéCardex | 4,8 / 232 | 4,8 / 718 | 3,3 / 4,2 | ja | Woche 2,49 €, Monat 4,99 €, Jahr 49,99 €; gratis bis 30 Scans | 20.11.2026 |
| PF | Pokiframe | 4,9 / 347 | 4,6 / 292 | 4,3 / 3,4 | ja | Jahr 29,99 bis 39,99 €, einmalig 99,99 €; 20 Scans am Tag gratis | 09.11.2026 |
| MP | MonPrice | 4,8 / 821 | 4,5 / 238 | 4,0 / 3,0 | nur Store-Text | **Woche 6,99 €**, Jahr 29,99 bis 39,99 €, einmalig 79,99 € | 23.11.2026 |
| SC | SCNDX (deutsch, seit 10/2026) | nicht im US-Store | 4,2 / 21 | – / 4,2 | ja | Monat 5,49 oder 10,99 €, Jahr 44,99 bis 99,99 €, dazu Pakete für Scans, Live-Preise, KI-Prüfungen | 14.11.2026 |
| PV | PokeValue (Europa) | 5,0 / 2 | 4,8 / 16 | – / 4,5 (nur 2) | nur Store-Text | 6,99 € bis 279 € im Jahr | 21.10.2026 |

Weitere deutsche Kleinst-Apps aus der Suche, nicht einzeln ausgewertet: Eyevo (163), TCG Kartenscanner & Kartenwert
(133), ScanDex (67), Sparkl.gg (45, kostenlos), SnapCard (39), Hologem (24), meinTCG (21), Pooka (8), TCG Vault (2),
The Card Club (3). Cardmarket selbst hat keine eigene Scanner-App (R1).

## Funktionen

★ = Muss-Funktion. „Wir heute“ nach `Apps/Kartenwert/SOLL.md` (Stand vor der Umsetzungsrunde).

### Erkennen

| Nr. | Funktion | Wer hat sie (Note, Beleg) | Beste Umsetzung | Wir heute | Urteil |
| --- | --- | --- | --- | --- | --- |
| 1 ★ | Karte mit der Kamera erkennen (Spiel, Set, Nummer) | alle (S). LU 3 (B: „7k cards, 98 % on first scan“), CO 2 (B: teils falsche Karte), FS 1 (B: „30 plus attempts“ bei Magic), TP 1 (B DE: „über 50 % der Fälle nicht“), DS 1 (B DE: „70 % nicht erkannt“), PC 1 (B: „only 80 %“, Hülle muss ab) | Ludex | ja, per KI aus einem Foto; Trefferquote nicht gemessen | haben wir; **Zielwert mit Testkarten messen**. Unsere KI liest die Karte statt sie mit Bildern abzugleichen: das kann bei deutschen Karten ein Vorteil sein, ist aber unbelegt |
| 2 ★ | **Deutsche Karten** erkennen und als deutsch bewerten | SC 3 (S: über 100.000 Karten in sechs Sprachen, „du wählst, welche du meinst“), PX 2 (S: Sprache je Karte), HD 2 (B: nur Deutsch und Englisch), CO 1, PC 1, FS 1, MP 1, CV 1, DS 1 (B DE, jeweils mehrfach: deutsche Karten fehlen oder werden englisch bewertet) | SCNDX | teilweise: KI soll die Sprache beachten, der Marktpreis kommt aber aus der englischen Datenbank (Soll P2) | **größte Chance, übernehmen:** Sprache der Karte sichtbar erkennen, wählbar machen, und offen sagen, wenn der Preis von der englischen Fassung stammt |
| 3 ★ | Auflage und Variante (Holo, Reverse, 1. Edition, Promo) | FS 2 (S: Folien-Erkennung; B DE: „erkannte selten die Holofoil“), LU 2 (S; R1: falsche Varianten), MP 1 (B DE: Reverse-Karten fehlen ganz), PF 1 (B DE: falsches Set) | keine überzeugt | teilweise (Soll P1) | **besser machen:** bei mehreren möglichen Auflagen Auswahl mit Bildern statt raten. Falsche Auflage ist die Hauptursache falscher Preise |
| 4 ★ | Berichtigen: Set, Nummer, Variante, Zustand ändern, Wert rechnet neu | CO 2, HD 2 (B: Zustand wählbar), TP 1 (B: Set „one-by-one“ berichtigen), PC 1 (B: „editing is not worth the time“), LU 1 (B: fehlende Karte nicht anlegbar) | keine überzeugt | nein (Soll P6 offen) | **übernehmen**, mit zwei Tipps |
| 5 | Suche nach Name oder Kartennummer ohne Foto | CO 2, PC 2, SC 3 (S: deutsche und englische Namen gemischt), TP 1 (B DE: Suche nach Nummer fehlt) | SCNDX | nein | **übernehmen** (Kern-Wunsch „Text-Modus“) |
| 6 | Mehrere Karten nacheinander als Stapel | SC 2 (nur im Abo), FS 2, DS 2, LU 2 | – | ja („Nächste Karte“, Soll P4) | haben wir |
| 7 | Karte in Hülle oder Binder scannen | MP 1 (B), PC 1 (B) | keine | nicht geprüft | Testfall aufnehmen |

### Preis

| Nr. | Funktion | Wer hat sie (Note, Beleg) | Beste Umsetzung | Wir heute | Urteil |
| --- | --- | --- | --- | --- | --- |
| 8 ★ | Echter Marktpreis in Euro vom europäischen Markt | DS 3 (S: tägliche Preise von TCGplayer und Cardmarket; B DE: „gratis nutzbar“), PX 3 (S: Cardmarket und TCGplayer; B DE: gelobt), PV 3 (B DE: „weil mit Cardmarket-Preisen gearbeitet wird“), SC 2 (S: Euro vom europäischen Markt; B: Live-Preise kosten extra), CO 1 und PC 1 (B DE: US-Preise, „viel zu hoch“) | Dragon Shield, PokéCardex | teilweise: Trendpreis über freie Datenbanken für Pokémon, Magic, Yu-Gi-Oh! (Soll V4); sonst KI-Schätzung | haben wir im Ansatz; Abdeckung und Sprache nachziehen. Für alles ohne Datenquelle klar „Schätzung“ |
| 9 ★ | Preis mit Beleg: Quelle, Datum, Link zum Angebot | SC 3 (S, F: „Echter Preis. Mit Beleglink“; „gibt es keinen belegten Preis, zeigen wir keinen“), LU 3 (R1: Links zu abgeschlossenen eBay-Verkäufen), PC 2 (S: frühere Verkäufe) | SCNDX | teilweise (Quelle und Abrufzeit, Soll V4) | **übernehmen:** Link „bei Cardmarket ansehen“ an jeder Karte; ohne Quelle keine Zahl, die wie ein Marktpreis aussieht |
| 10 ★ | Preis je Zustand | PC 3 (S: alle Zustände), PV 3 (S: NM, EX, LP), HD 2 | PriceCharting | ja, Spanne nach Zustand (Soll P3) | haben wir |
| 11 | Preisverlauf einer Karte | DS 2 (S: 30 Tage), PX 2, CO 3 (F: Kurve je Karte) | Collectr | nein | später; für Laien kein Muss |
| 12 | Preis für bewertete Karten (PSA 9, PSA 10) getrennt | PSA 3, CO 2, MP 1 (B: fehlt) | PSA | getrennt gehalten (Soll F2) | haben wir; Laien-Satz: „In einer Schutzhülle mit Note wäre sie etwa … wert“ |
| 13 | Preisalarm, Wunschliste mit Schnäppchen-Meldung | PV 3 (S: beobachtet Cardmarket, Tradera, eBay), PC 2, MP 2 | PokeValue | nein | weglassen: Sammler-Funktion, braucht Server |

### Zustand und Grading

| Nr. | Funktion | Wer hat sie (Note, Beleg) | Beste Umsetzung | Wir heute | Urteil |
| --- | --- | --- | --- | --- | --- |
| 14 ★ | Zustand aus dem Foto schätzen, mit Erklärung, was die Note senkt | PF 3 (S: Vorder- und Rückseite, Zentrierung gemessen, Schäden auf dem Foto markiert, läuft auf dem Gerät, 10 gratis), HD 1 (B: „AI grade doesn't match the condition description“; hinter der Bezahlschranke), PSA 1 (B DE: sagt nicht, wo die Karte schlecht abschneidet) | Pokiframe | teilweise: vier Teilnoten und Erklärung, keine Bildhilfe (Soll V2); Begrüßung verspricht „wie ein Händler“ (Soll F6) | **besser machen:** Schäden am eigenen Foto zeigen (Ecke, Kratzer, Zentrierung), einfache Worte statt NM und EX, kein Händler-Versprechen |
| 15 | „Lohnt sich das Einschicken zum Bewerten?“ | PSA 2 (Einschicken aus der App), PF 2 (S: „bevor Sie einschicken“) | keine beantwortet die Frage in Geld | Grading-Rechner vorhanden | **Vorsprung ausbauen:** ein Satz in Euro: „Bewerten kostet etwa 25 €, lohnt erst ab etwa 150 € Kartenwert: bei dieser Karte nein“ |

### Sammlung

| Nr. | Funktion | Wer hat sie (Note, Beleg) | Beste Umsetzung | Wir heute | Urteil |
| --- | --- | --- | --- | --- | --- |
| 16 ★ | Sammlung mit Gesamtwert | alle. CO 3 (F: große Zahl mit Kurve und „Top Gainers“), SC 2 (F), DS 2 | Collectr | ja (Ordner mit Gesamtwert) | haben wir |
| 17 | Ordner, Sortieren nach Wert | DS 2, PSA 2, FS 1 (B: Sortieren nach Wert nicht gefunden), PC 1 (B: Zuordnen nach jedem Scan zäh) | – | Ordner ja | **übernehmen:** „die 10 wertvollsten zuerst“ als Standard |
| 18 | Liste als Datei | DS 3 (S: CSV und Text, gratis), CO 1 (R1: nur im Abo) | Dragon Shield | nein | **übernehmen**, ohne Abo: für Versicherung, Erbe, Verkauf im Paket |
| 19 | Versiegelte Ware (Booster, Displays) | PX 2, SC 2, CO 2 | – | nein | später |
| 20 | Kaufpreis und Gewinn je Karte | SC 2, CO 2 | – | Kaufpreis änderbar | haben wir |
| 21 | Set-Fortschritt („noch 12 fehlen“), Wunschliste | PX 3 (B DE: gelobt), MP 1 (B DE: fehlt), CV 2 | PokéCardex | nein | weglassen: Sammler-Funktion; unsere Zielperson will verkaufen oder verstehen |
| 22 | Tausch-Rechner Wert gegen Wert | SC 3 (F: „Fair tauschen“), DS 2 | SCNDX | nein | später prüfen: für Eltern und Kinder auf dem Schulhof ein echter Nutzen |
| 23 | Deck bauen, Regeln, Übersetzung fremder Karten | DS 3 | Dragon Shield | nein | weglassen (Spieler) |
| 24 | Freunde, Feed, Marktplatz, Live-Auktionen | CO, DS, TP | – | nein | weglassen |
| 25 | Abgleich über Konto und Cloud | HD, TP, PX (B: „Need sign up, no offline“) | – | lokal, ohne Konto | **Vorsprung:** ohne Anmeldung nutzbar |

### Verkaufen (für unsere Zielperson das Entscheidende)

| Nr. | Funktion | Wer hat sie (Note, Beleg) | Beste Umsetzung | Wir heute | Urteil |
| --- | --- | --- | --- | --- | --- |
| 26 ★ | Urteil für Laien in einem Satz: wertvoll, mittel, Kleinkram | niemand | – | nein (Soll V1 offen) | **Vorsprung, zuerst bauen** |
| 27 ★ | Was tun: einzeln verkaufen, als Paket, behalten | LU 2 (S: aus der App einstellen), PSA 2 (eBay, eigener Tresor), PC 2 (S: Lose bilden, PDF-Quittung) | PriceCharting für das Paket | teilweise (Empfehlung je Karte, kein Paket-Urteil, Soll V3) | **besser machen:** Album-Ergebnis „3 Karten einzeln (zusammen etwa 210 €), der Rest als Paket für etwa 15 €“ |
| 28 | Inseratstext für Karte oder Paket | LU 2 | – | Marktvergleich im Kern | **übernehmen, kurz**, mit ehrlicher Zustandsangabe |

### Bezahlen und Einstieg

| Nr. | Funktion | Wer hat sie (Note, Beleg) | Beste Umsetzung | Wir heute | Urteil |
| --- | --- | --- | --- | --- | --- |
| 29 ★ | Preise ohne Bezahlung sehen | TP 3, PSA 3, PC 3 (ganz gratis), DS 3, CO 2, PX 2 (B DE: „die einzige, die man ohne Abo nutzen kann“), PF 2 (20 am Tag), CV 1, MP 1 (B DE: „direkt zur Kasse gebeten“) | TCGplayer, PriceCharting | 5 gratis, dann Schranke | **besser machen:** tägliche Gratis-Scans statt einmaliger (Kern-Wunsch ist gemeldet). In dieser Nische ist Gratis-Preis Standard |
| 30 | Einmalkauf statt Abo | PF (99,99 €), MP (79,99 €) | – | Abo; Wochenabo eingetragen (Soll F5) | prüfen: Einmal-Paket „Album durchsehen“ passt zur Zielperson besser als ein Abo; Wochenabo streichen |

## Design und Bedienung (nur aus den Store-Fotos)

| App | Note | Was gut ist | Was stört |
| --- | --- | --- | --- |
| Collectr | 4,5 | Wie eine Depot-App: eine große Zahl, grüne Kurve, Gewinner der Woche. Sehr aufgeräumt; auch in Bewertungen als „cleanest app design“ gelobt | Für Laien ist „Portfolio“ die falsche Sprache |
| SCNDX | 4 | Preis groß mit Beleg darunter, Binder-Ansicht mit Preis auf jeder Karte, Tausch-Waage | Dunkel-violett und dicht; viele Bezahl-Pakete |

Unser Ergebnis und Ordner (`Kartenwert-4-ergebnis.jpg`, `-3-ordner.jpg`) habe ich für diesen Vergleich nicht neu
bewertet; Blindvergleich gegen Collectr durch den Prüf-Strang (Kennzahl G2).

## Was Nutzer ärgert (Klage-Liste für Kennzahl G4)

| Ärger | Bei wem (Beleg) | Bei uns |
| --- | --- | --- |
| Deutsche Karten fehlen oder bekommen den englischen Preis | CO, PC, FS, HD, DS, MP, CV (B DE) | gleiche Schwäche beim Marktpreis (Soll P2): **wichtigster Punkt** |
| Falsche Karte, falsches Set, falsche Variante | CO, FS, PF, TP, PC (B) | nicht gemessen |
| US-Preise, zu hoch | CO, PC (B DE) | vermieden (nur Euro-Quellen) |
| Wochenabo, Abbuchung trotz Testphase | CV (B: 8 $ jede Woche, 51 $), MP (B DE), LU (B: Jahr abgebucht) | Wochenabo eingetragen: streichen |
| Scan-Grenze, Grading nur gegen Geld | PX (30), LU (60 Karten), HD, PF (B) | 5 gratis: zu knapp für ein Album |
| Ständige Kauf- und Bewertungs-Aufforderung | FS (B DE: „mit der Bewertungsanfrage so dermaßen genervt“), CV | nie vor dem Nutzen fragen |
| Viele Bezahl-Stufen und Pakete | SC (B DE: „11 € im Monat und nicht mal unbegrenzte Scans“), HD, LU | ein klarer Preis |
| Karten verschwinden, Anmeldung nötig, kein Offline | PX, LU, TP (B) | lokal gespeichert |
| KI-Note passt nicht zur eigenen Beschreibung | HD (B) | Teilnoten und Gesamtaussage auf dem Gerät abgleichen |

## Lücken unserer App gegen den Bestand

Muss-Funktionen: 12. Davon haben wir 3 ganz (1, 10, 16), 7 teilweise (2, 3, 8, 9, 14, 27, 29) und 2 nicht
(4, 26). **N5 heute: 3 von 12 ganz erfüllt.** Das ist der schwächste Wert der bisher
verglichenen Apps und passt zur Lage: Die Nische ist stark besetzt.

Reihenfolge nach Wirkung:

1. Laien-Urteil oben im Ergebnis (26) und Album-Ergebnis mit Paket-Empfehlung (27). Das ist unser eigener Platz.
2. Sprache der Karte erkennen, anzeigen, wählbar machen; Preis-Herkunft dazu ehrlich benennen (2, 8).
3. Auflage per Bild-Auswahl klären, alles berichtigen können (3, 4).
4. Beleg-Link an jedem Marktpreis (9).
5. Tägliche Gratis-Scans, Wochenabo streichen, Einmal-Paket prüfen (29, 30).
6. Zustand am eigenen Foto zeigen, in einfachen Worten; „Lohnt sich das Bewerten?“ in Euro (14, 15).
7. Suche ohne Foto (5), Liste als Datei (18), wertvollste zuerst (17).

## Zusatznutzen, den keine der vierzehn Apps zeigt

1. **Album-Durchsicht für Laien:** Seite für Seite fotografieren, am Ende drei Stapel: „einzeln verkaufen“, „als
   Paket“, „behalten oder verschenken“, mit Summe. Alle anderen verlangen Karte für Karte und Sammler-Wissen.
2. **Deutsch ernst genommen:** deutsche Karten, deutsche Namen, einfache Worte statt NM, EX, Reverse Holo, mit Bild.
3. **Geld-Antworten statt Zahlen:** „Lohnt sich Bewerten?“, „Lohnt sich Einzelverkauf?“ (unter etwa 3 € frisst das
   Porto den Erlös), „Wo verkaufen?“.
4. **Schutz vor Fehlkauf und Fälschung als Prüfliste** (Rückseite, Schriftbild, Lichttest), ohne Echtheits-Urteil.
   Eltern fragen das, wenn Kinder auf dem Flohmarkt kaufen.
5. **Ohne Konto, ohne Cloud, ein Preis.**

## Ehrliche Einschätzung

Gegen Collectr, Dragon Shield oder PokéCardex gewinnt Kartenwert als Sammlungs-Verwaltung nicht; die haben Jahre
Vorsprung und geben Preise gratis. Als „Was ist das alte Album wert und was mache ich damit?“ für Laien auf Deutsch
ist der Platz frei. Die App sollte deshalb Sammler-Funktionen (Grading-Kürzel, Portfolio-Sprache) zurücknehmen und
die Laien-Antworten nach vorn stellen. Das ist eine Richtungsfrage für das Soll-Konzept, keine Kleinigkeit.

## Vorlagen-Blatt (Stand 2026-11-28)

Für die Methode „beste Vorlage“ (`docs/MESSLATTE.md`, Nr. 34). **Belegt:** Store-Text (S), Store-Fotos (F),
Versionshinweise (V), Bewertungen (B). **Vermutet:** aus den Fotos geschlossen. Keine App wurde installiert; Tipper
sind Schätzungen.

### Die drei Vorlagen

| Vorlage | Wofür | Warum gerade diese |
| --- | --- | --- |
| **1. Collectr** (US 4,9 / 71.133, DE 4,7 / 1.497) | **Hauptvorlage:** Sammlung als Depot mit Wertkurve | Größte und bestbewertete App des Feldes; setzt den Standard für Sammlung, Gesamtwert, Gewinner und Verlierer, Preis-Alarm |
| **2. Dragon Shield** (US 4,6 / 13.831, geschrieben 4,4) | Europäische Preise, Ordner, Export | Zeigt Cardmarket-Preise, scannt Karten in jeder Sprache und übersetzt, Ordner, Export, Tausch-Rechner |
| **3. PokéCardex** (DE 4,8 / 718, geschrieben 4,2) | Deutsche Nutzer | Beste geschriebene Noten im deutschen Store; Cardmarket-Preise (aus der Tabelle oben, heute nicht erneut abgerufen) |

### Ablauf der Hauptvorlage Collectr: „Karte scannen, zur Sammlung, Wert verfolgen“

| Schritt | Was man sieht | Was man tippt | Beleg |
| --- | --- | --- | --- |
| 1. Suchen oder Scannen | Suchfeld mit **Kamera-Knopf links**, Filter-Knöpfe rechts. Treffer als Kacheln: Kartenbild, Name, Serie, Nummer, Preis, „Qty: 1“ und ein **Plus direkt an der Karte** | Kamera oder Name, Plus (2 bis 3 Tipper) | F |
| 2. Depot | „Showing your value for: Vintage“ (Sammlung wählbar), **Gesamtwert groß**, darunter Veränderung der letzten 30 Tage, grüne Flächen-Kurve, Zeiträume 1 Tag bis Max. Darunter **„Top Gainers“** mit Karte, Preis, Prozent, „View All“ | Zeitraum wählen | F |
| 3. Karte | Großes Kartenbild, Name, Serie, Nummer, Stern zum Merken, Preis mit Veränderung, Kurve mit Zeiträumen, Reiter für unbewertet, bewertet, „Pop“ | – | F |
| 4. Mitteilung | „Your portfolio increased by +7,50 % this week!“ | – | F |

**Tipper je Karte:** 2 bis 3. Geschätzt.

### Drumherum der Vorlagen (das ist Pflicht-Umfang)

| Funktion | Bei wem | Tiefe | Beleg |
| --- | --- | --- | --- |
| **Sammlung mit Gesamtwert und Kurve** | Collectr | mehrere Sammlungen, Zeiträume, Währung wählbar | F, S |
| **Gewinner und Verlierer** | Collectr, Dragon Shield | größte Bewegungen in der eigenen Sammlung | F, S |
| **Preis-Alarm** | Collectr | Zielpreis nach oben oder unten, Mitteilung | V |
| **Wochen-Meldung** | Collectr, Dragon Shield | Mitteilung oder E-Mail mit Wertänderung und Neuzugängen | F, S |
| **Unbewertet, bewertet, versiegelt** | Collectr | Zustand je Stück | S |
| **Merkliste** | Collectr, Dragon Shield | Wunsch- und Tauschliste | F, S |
| **Ordner** | Dragon Shield | eigene Ordner mit Bild, Wert je Ordner über die Zeit | S |
| **Export** | Dragon Shield (frei), Collectr (Kauf) | Tabelle oder Text | S |
| **Zwei Preisquellen** | Dragon Shield | TCGPlayer und Cardmarket, 30-Tage-Verlauf | S |
| **Jede Sprache scannen, übersetzen** | Dragon Shield | Karte in Fremdsprache erkennen | S |
| **Tausch-Rechner** | Dragon Shield, Collectr | wer liegt vorn und um wie viel | S, V |
| **Freunde, Gemeinschaft** | beide | Sammlungen ansehen, Beiträge | S, F |

### Nachteile der Vorlagen, die wir weglassen

- Collectr: deutsche Karten falsch erkannt oder mit englischem Preis (B DE 3,2); Scannen ohne Grenze und Export nur im Abo; Gemeinschaft, Auktionen, Angebote lenken Laien ab.
- Dragon Shield: für Spieler (Decks, Regeln); deutsche geschriebene Bewertungen 2,9.
- Alle: Sprache für Sammler, nichts für Laien.

### Was das für unser Soll heißt (Übernahme-Liste)

1. **Sammlung mit Gesamtwert groß, Kurve und Zeiträumen.**
2. **Plus direkt an der Karte**, Anzahl, Zustand.
3. **„Was hat sich bewegt“** und **Preis-Alarm**, Wochen-Meldung.
4. **Ordner** (bei uns: „Album vom Dachboden“), **Export frei**.
5. **Cardmarket-Preis in Euro mit Quelle und 30-Tage-Verlauf**; Sprache der Karte erkennen.
6. Weglassen: Decks, Gemeinschaft, Auktionen, Tausch-Rechner.
7. Eigenes obendrauf: Laien-Urteil oben („drei Karten lohnen sich, der Rest zusammen etwa 10 €“), Hinweis, was man damit tut.
