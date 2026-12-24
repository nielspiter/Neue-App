# Preiswacht (LimitBell): Nachprüfung
**Lauf 3, 23.12.** · Zweig `claude/preisalarme-leitbild` @ ad45b706d · Pfade ab `Apps/Preiswacht/`. Nur Quelltext, Läufe und Fotos gelesen und nachgerechnet, nichts auf einem iPhone gesehen.

Mac-Lauf 51181127809: grün, 50 Tests, 0 Fehler, Commit 41a81bf37 (Prüf-Zweig). Unterschied zum Endstand nur `scripts/aktive_apps.txt`. Fotos vom Endstand gibt es inzwischen (Lauf 51218851370); der Bauer-Bericht ist hier veraltet.

Ergebnis: 4 bestanden, 0 durchgefallen; P2 und P3 offen (Inhaber). **Funktion: BESTANDEN.**

| ID | Ergebnis | Beleg |
|---|---|---|
| P2, P3 | offen (Inhaber) | unverändert |
| N3 / M1 Währungen | bestanden | Regeln in Python nachgebaut: EUR, CHF, GBP, PLN, USD als eigene Währung × dieselben fünf und „ohne Angabe“ als Shop-Währung, je Kauf und Wache: 60 von 60 Fälle melden genau einmal, bei abweichender Währung nach Bestätigung der Rückfrage. Weg: `Views/BoughtView.swift` `save` → `Watch.purchase` → `WatchService.apply`/`note`; Rückfrage `WatchDetailView.swift` `currencyQuestion` → `setCurrency`. Die Tests mit 399/349 PLN und „ab“-Preis wären beim alten Stand rot. Lücke beim Shopwechsel siehe O1 |
| M2 Liste bei „ab“-Preis | bestanden | `Sources/Models.swift` `PriceRules.status`: Hinweis nur ohne eigenen Preis; Test 120/100 → 20 € |
| M3 Einstellungen löschen | bestanden | `ProfileView.erase` → `Prefs.reset`; Test prüft Wachen und vier Schlüssel |

## Neue Aufgaben
- **Preiswacht-O1** (mittel) Nach einem Shopwechsel in eine andere Währung meldet die Wache nie mehr. Ablauf: Euro-Wache mit Preis vom Shop, Schweizer Shop dazu, Euro-Shop entfernen. `canChangeCurrency` bleibt falsch, weil ein alter Shop-Preis in der Treppe steht und der neue Shop eine Währung nennt; damit keine Rückfrage und keine Auswahl. Nur in den Einzelheiten steht „andere Währung, nicht verglichen“, die Liste zeigt weiter „noch X €“. Änderung: Zählt kein verbliebener Shop mehr zur Währung der Wache, umstellen erlauben und anbieten, dabei alte Messpunkte nicht umdeuten, sondern neu beginnen und den Wunschpreis neu eintragen lassen. Abnahme: Test mit genau diesem Ablauf → Rückfrage, danach eine Mitteilung.
- **Preiswacht-O2** (klein) Größte Schrift mit erreichtem Ziel: Das Zähler-Abzeichen verdeckt Symbol und Wort „Wache“ in der Leiste, die Zahl ist nicht zu lesen (Foto `Preiswacht-10-treffer-groesste-schrift.jpg`; `Views/RootView.swift:88`, Schrift wächst mit). War schon vorher im Code. Änderung: feste Schriftgröße. Abnahme: dasselbe Foto mit lesbarer 1.


---

# Design neu benotet (blind), Lauf 3

# Preiswacht (LimitBell): Design-Blindprüfung
| Kriterium | Note | Beleg im Bild |
|---|---|---|
| leicht/modern | 8 | `2-wache`: weißer Grund, 76,90 € in dünner Schrift, keine einzige Karte. Abzug: Cremefläche #FFF3D1 in `4-detail`, dunkel ein brauner Block #3C2E11. |
| menschlich statt KI | 9 | `2c-leer`: gepunktete Treppe bis zur gelben Linie und „Was soll billiger werden?“, kein Symbol im Kreis, kein Standardbild. |
| eigenständig | 9 | Preistreppe und gelbe Ziellinie tragen Start, Liste, Detail, Leerzustand und Bezahlseite. Keine der Vergleichs-Apps hat das. |
| Klarheit | 8 | `2d-wache-treffer`: „75,00 € erreicht“ und „Zum Shop“ sofort klar. In `2-wache` fehlt der Wunschpreis: „noch 1,90 €“ wohin? |
| Handwerk | 7 | `10-treffer-groesste-schrift`: Zähler als hohe Kapsel über Symbol und Wort „Wache“. `4b-ziehen`: „Geprüft in 0 Sek.“. `3b`: Hauptknopf unten angeschnitten. |

Dunkel (außer der braunen Fläche), Englisch und Polnisch sitzen; größte Schrift ist gut geordnet, außer dem Zähler.
## Aufgaben nach Wirkung
### Preiswacht-D1 · Markenzeichen „ehrliche Treppe“ · `2-wache`, `8-wache-dunkel`, `9-wache-en`
- Stört: Die kleinen Treppen lügen im Vergleich. Bei „noch 5,00 €“, „noch 20,95 €“ und „noch 40,00 €“ ist der Abstand zur gelben Linie fast gleich. Die Linie trägt keinen Preis.
- Lösung: gleicher Maßstab in allen Zeilen: Abstand Punkt zu Linie = Restbetrag geteilt durch Wunschpreis, 0 % = 0 pt, 25 % und mehr = 28 pt; Höhe 32 pt, Breite 120 pt. Rechts an der großen Ziellinie der Wunschpreis „75,00 €“ 13 pt halbfett #7A5600 (dunkel #EFBD08); darunter „noch 1,90 € bis 75,00 €“. Beim Treffer fällt die Treppe einmal auf die Linie (0,4 s, ein Haptik-Tick), die Linie wird 4 pt stark.
- Abnahme: Laufschuhe (noch 21 %) hängen deutlich höher über der Linie als Kopfhörer (noch 2 %); Wunschpreis steht an der großen Linie.
### Preiswacht-D2 · `10-treffer-groesste-schrift`
- Stört: Der Zähler wächst zu einer rund 54 pt hohen Kapsel, verdeckt Turm und „Wache“, die Ziffer ist unlesbar.
- Lösung: Zähler fest 16 × 16 pt, Ziffer 11 pt fest, Mitte an der oberen rechten Ecke des Symbols; Schriftvergrößerung hier ausschalten. Die Zahl weiter vorlesen lassen.
- Abnahme: bei größter Schrift runder Zähler mit lesbarer „1“, Turm und „Wache“ vollständig frei.
### Preiswacht-D3 · `4-detail`, `4b-ziehen`, `8-detail-dunkel`, `9-detail-pl`, `3b-von-hand`
- Stört: Cremefläche unter der Kurve (verboten), dunkel ein brauner Klotz; in `3b` nur ein leeres gelbes Rechteck. Das nimmt der feinen Linie die Leichtigkeit.
- Lösung: Füllung ganz weg. Nur der offene Rest zwischen heutigem Punkt und Ziellinie bekommt eine senkrechte gestrichelte Linie, 1,5 pt #EFBD08, daneben „1,90 €“ 13 pt halbfett. Treppe 2,5 pt #007A80. In `3b` das Diagramm 90 statt 130 pt hoch.
- Abnahme: keine beige oder braune Fläche mehr, die Lücke ist beschriftet.
### Preiswacht-D4 · `3b-von-hand`
- Stört: „Wache anlegen“ ist am unteren Rand angeschnitten; „Link zur Produktseite“ hat kein erkennbares Feld.
- Lösung: Knopf fest unten, 54 pt hoch, 16 pt über dem sicheren Rand, weißer Grund mit Trennlinie #E5E9EE; Formular rollt darunter. Platzhalter „https://…“ 17 pt #6B7A90 im Linkfeld, Fernglas-Symbol im Knopf weg.
- Abnahme: Knopf mit allen vier Ecken sichtbar, Linkfeld mit Platzhalter.
### Preiswacht-D5 · `4-detail`, `4b-ziehen`, `9-detail-pl`
- Stört: „Geprüft vor 1 Sek.“, „Geprüft in 0 Sek.“, „Sprawdzono za 0 sek.“ (heißt „in 0 Sekunden“, also Zukunft) wirkt fehlerhaft; darunter Zeile „Versand“ halb abgeschnitten.
- Lösung: unter 60 Sekunden immer „Gerade geprüft“ / „Checked just now“ / „Sprawdzono przed chwilą“, danach Minuten, nie Zukunft. „Tiefster Preis bisher“ entfällt, solange er dem heutigen Preis gleicht; das schafft 36 pt für die Versandzeile.
- Abnahme: keine Sekundenangabe in allen Sprachen, Versandzeile ganz sichtbar.
### Preiswacht-D6 · `5-gekauft`, `9-gekauft-pl`
- Stört: Der Gewinn von 30 € ist nur ein leerer Sturz der Linie, die Frist „Noch 8 Tage“ steht klein und verloren; untere 170 pt leer.
- Lösung: Klammer zwischen 399 und 369 € rechts an der Stufe, 2 pt #EFBD08, mit „30 €“ 17 pt halbfett. Frist als Strecke auf der Zeitachse: gelber Punkt = Kauf, Ende beschriftet „noch 8 Tage“ 15 pt #7A5600. Diagramm 200 statt 150 pt hoch.
- Abnahme: „30 €“ steht an der Stufe, das Fristende ist auf der Achse zu sehen.


---

# Lauf 4, nachgeprüft 23.12.2026: Funktion bestanden, Noten 9/9/9/8/8, noch nicht fertig

## Funktion
# Preiswacht (LimitBell): Nachprüfung
**Lauf 4, 23.12.** · Zweig `claude/preisalarme-leitbild` @ 6e0d331f7 · Pfade ab `Apps/Preiswacht/`. Nur Quelltext, Läufe und Fotos gelesen und nachgerechnet, nichts auf einem iPhone gesehen.

**Funktion: BESTANDEN**, mit einem mittleren Anzeigefehler (O3). Mac-Lauf 51237607933 (zweiter Anlauf): grün, 56 Tests, 0 Fehler. Unterschied zum Endstand nur `scripts/aktive_apps.txt`.

| ID | Ergebnis | Beleg |
|---|---|---|
| O1 Shopwechsel in andere Währung | behoben | `Sources/Models.swift` `shopsLeftCurrency`, `restart`, `suggestedCurrency`; Rückfrage in `Views/WatchDetailView.swift` `currencyQuestion`; alte Preise werden nicht umgedeutet. Liste zeigt die Währungsfrage statt „noch X €“. Auch der Weg über „Preis von Hand“ beginnt neu |
| O2 Zähler-Abzeichen | behoben | feste Schrift 11 pt, Fläche 16 pt, ab 10 „9+“ (`Views/RootView.swift:89`), VoiceOver liest die Zahl |
| P2, P3 | offen (Inhaber) | unverändert |

**Texte:** 210 in 8 Sprachen, Platzhalter stimmen.
**Tests:** O1 läuft im Test durch den echten Seitenleser, die echte Prüfung und die Mitteilungsregel; die Shop-Seiten selbst sind nachgebaut, keine echten Shops. Die Tests zu „Gekauft“ prüfen nur Zeitanteil und Preisfolge, nicht wo der Betrag im Bild steht. Darum blieb O3 unbemerkt.

## Neue Aufgaben
- **Preiswacht-O3** (mittel, neu) Unter „Gekauft“ rutscht der Betrag, den man zurückholen kann, links aus dem Bild. Fällt der Preis früh und ist die Frist fast um, rechnet `Views/GoldLine.swift:373` die Lage von der letzten Stufe nach links. Nachgerechnet bei 353 pt Breite und 14 Tagen Frist, heute Tag 10: Preis an Tag 1 gefallen → rechte Kante des Betrags bei 21 pt, an Tag 2 bei 45 pt (der Betrag braucht rund 60 pt). War der bekannte Preis schon beim Kauf niedriger, liegt er bei −3 pt, also ganz außerhalb. Oben steht der Betrag weiter richtig („30,00 € zurückholen“), das Bild ist aber falsch. Das Foto 5-gekauft zeigt nur den Fall mit Platz. Lösung: Ist rechts von heute kein Platz und `lastStep < 128`, den Betrag **rechts** neben die Stufe setzen: linksbündig ab `lastStep + 10`, gleiche Höhe wie jetzt. Abnahme: Lage als eigene Rechnung herausziehen; Test für Tag 0 bis 13 des Preisfalls und heute bis Tag 14, der Betrag liegt immer ganz zwischen 0 und der Breite; ein Foto mit Preisfall an Tag 1, heute Tag 10.
- **Preiswacht-O4** (klein, neu) Beim Eintragen als „Gekauft“ wird der vorgeschlagene Preis überschrieben. `Views/WatchDetailView.swift:477` reagiert schon auf das erste Setzen des Shops beim Öffnen: Statt des zuletzt von Hand eingetragenen Preises steht dann der ältere Shop-Preis da. Wer erst den Preis tippt und danach den Shop wählt, verliert die Eingabe. Hat der neue Shop keinen gelesenen Preis, bleibt die alte Zahl stehen und bekommt nur die neue Währung. Lösung: nur bei einem Wechsel durch den Nutzer und nur, solange der Preis nicht selbst getippt wurde; ohne Shop-Preis in anderer Währung das Feld leeren. Abnahme: Test für die drei Fälle.

## Nur am iPhone prüfbar
- Echte Shop-Seiten in zwei Währungen, Rückfrage und danach eine Mitteilung im Hintergrund (die Rückfrage ist auf keinem Foto).
- Goldlinie im neuen Formular ziehen, während die Tastatur offen ist; Bedienung mit VoiceOver.

## Design (blind)
# Preiswacht (LimitBell) – Design-Blindprüfung
Noten: leicht/modern 9 · menschlich 9 · eigenständig 9 · Klarheit 8 · Handwerk 8

Stark: Preis-Treppe über gelber Ziellinie ist sofort verstanden und zieht sich durch alle Seiten; der gelbe Griff in 4-detail und die 30-€-Klammer in 5-gekauft sind hervorragend.
Schwach: Der wichtigste Augenblick, der Treffer, ist der leiseste. Hinzufügen fällt auf Standard zurück.

**Preiswacht-D1 – Markenzeichen: die Linie schlägt an** (2d-wache-treffer)
Stört: Der Treffer unterscheidet sich vom Alltag nur durch eine etwas dickere gelbe Linie und einen dünnen Satz.
Lösung: Die gelbe Linie ist eine Glockensaite. Beim Treffer läuft sie randlos von Bildkante zu Bildkante, 5 pt, #F0C000, und biegt sich unter dem Punkt 14 pt nach unten (weiche Kurve, 90 pt breit). Punkt 14 pt, #007D84, sitzt in der Mulde. Beim Öffnen schwingt sie einmal 0,6 s aus, mit kurzem Tippen des iPhones; danach bleibt die Mulde. Text in zwei Stufen: „75,00 €“ 56 pt dünn, darunter „Ihr Preis ist da.“ 22 pt halbfett. Kein Konfetti, keine gelbe Fläche.
Abnahme: Mulde im Standbild klar sichtbar, Linie berührt beide Bildränder, Preis so groß wie auf 2-wache.

**Preiswacht-D2 – Hinzufügen ohne Attrappe** (3-hinzufuegen)
Stört: Großes blassblaues Feld mit Standard-Rahmenzeichen, das wie ein Kamerabild aussieht und leer ist; darunter nochmals Kamera, dann „Bilder“. „Vorschau: Es wird ein Beispiel-Ergebnis gezeigt.“ ist ein Entwicklersatz.
Lösung: Feld durch ein gezeichnetes Preisschild ersetzen: weiß, 1 pt #D5DCE4, Ecke 14 pt, 240×150 pt, Loch oben links, darin „84,90 €“ 44 pt dünn und die gelbe Linie 3 pt darunter. Darunter Satz 17 pt „Preisschild oder Bildschirmfoto“. „Kamera“ als Hauptknopf, „Aus Fotos“ als Textknopf. Vorschau-Satz entfernen.
Abnahme: kein blaues Feld, kein Rahmenzeichen, kein Vorschau-Satz.

**Preiswacht-D3 – Leere Wache: Treppe muss ankommen** (2c-leer, 9-leer-pl)
Stört: Die gepunktete Treppe endet rund 90 pt über der gelben Linie im Nichts, 60 % der Seite sind blass und wirken unfertig.
Lösung: Treppe auf 260 pt Höhe kürzen, 2 pt, #9AA8B8, letzte Stufe trifft die Linie; dort Punkt 10 pt #007D84. Links auf erster Stufe „heute“, am Punkt „Ihr Preis“, beide 13 pt #55617A. Frage „Was soll billiger werden?“ 28 pt direkt 28 pt unter der Linie.
Abnahme: Treppe berührt Gelb; beide Wörter sind lesbar.

**Preiswacht-D4 – Zeilen ruhiger, Abstand zum Ziel zuerst** (2-wache)
Stört: Jede Zeile trägt Shop, Name, Treppe, Preis und Rest; Preis und „noch …“ sind fast gleich gewichtet, die gelben Linien haben keinen Wert. Vierte Zeile vom Menü abgeschnitten.
Lösung: Shop-Zeile weg (steht im Detail). Links Name 17 pt halbfett, darunter Treppe 120×24 pt; rechts „noch 5,00 €“ 17 pt halbfett #14213D, darunter „284,00 €“ 14 pt #55617A. Zeilenhöhe 84 pt.
Abnahme: drei Zeilen vollständig sichtbar, je Zeile zwei Textzeilen.

**Preiswacht-D5 – Detail: Zeitwahl und Shops entschlacken** (4-detail, 4b-ziehen)
Stört: Zeitwahl mit Trennlinie steht unter dem Satz zum Wunschpreis statt am Diagramm; „76,90 €“ dreimal; „Gerade geprüft“ unter jedem Shop.
Lösung: Reihenfolge Diagramm, Zeitwahl (40 pt hoch, ohne graue Linie), dann „noch 1,90 €“ 20 pt. Achsenwert 76,90 € entfernen. „Gerade geprüft“ einmal neben „Shops“. Günstigster Shop halbfett, zweiter normal.
Abnahme: 76,90 € nur im Titel und beim Shop; „Gerade geprüft“ einmal.

**Preiswacht-D6 – Bezahlseite: Nutzen sichtbar** (7-bezahlseite)
Stört: Die stärkste Leistung „Prüfung im Hintergrund“ ist vom Knopfbereich halbiert, „Günstiger pro Monat“ ohne Zahl.
Lösung: Tabellenreihenfolge: Prüfung im Hintergrund zuerst; Untertitel einzeilig „Wir prüfen, auch wenn die App zu ist.“; „1,08 € im Monat“ statt „Günstiger“. Sicherer Abstand 16 pt über dem Knopf.
Abnahme: die Zeile steht vollständig, keine halbe Schrift am Rand.

# Lauf 5, Design blind benotet 23.12.2026: 9/8/9/8/8, noch nicht fertig (Funktion folgt)

# Preiswacht (LimitBell) – Design-Blindprüfung
Noten: leicht/modern 9 · menschlich 8 · eigenständig 9 · Klarheit 8 · Handwerk 8

**Eindruck:** Weiß, eine Zahl, eine Treppe, eine gelbe Linie. Eine Bildidee trägt die ganze App. Es fehlen der große Moment beim Treffer und bessere Ordnung bei größter Schrift.

**Muss bleiben**
- Treppe fällt auf die gelbe Wunschlinie, von 1-willkommen über 2c-leer bis 7-bezahlseite; die Linie gibt beim Treffer nach (2d-wache-treffer).
- Gelber Griff zum Ziehen des Wunschpreises (3b-von-hand, 4b-ziehen), Preisschild am Faden (3-hinzufuegen), gelbe Klammer „30 €“ (5-gekauft).
- Liste ohne Kästen, dünne große Preise, Dunkelfassung (8-wache/-treffer/-detail-dunkel: gleichwertig, guter Kontrast).

**Aufgaben nach Wirkung**
1. **Preiswacht-D1 Markenzeichen: die Linie gibt nach** (2d-wache-treffer, 8-treffer-dunkel)
   - Stört: Der Treffer sieht fast aus wie der Alltag in 2-wache; die Delle ist nur etwa 14 pt tief, „Ihr Preis ist da.“ steht klein unter dem Preis.
   - Lösung: „Ihr Preis ist da.“ als erste Zeile, 28 pt halbfett, #12213A; darunter Preis 64 pt, Produktname 17 pt. „Wache“ als Titel entfällt in diesem Zustand. Delle 28 pt tief und 110 pt breit, Linie 4 pt #EFBF04, Punkt 14 pt #007C80. Beim Öffnen einmal einfedern (0,5 s, ein leichter Tastimpuls; bei „Bewegung reduzieren“ sofort Endbild). Dieselbe Delle in der Listenzeile jedes getroffenen Produkts, sonst nirgends.
   - Abnahme: Auf 25 % verkleinert ist 2d sofort von 2-wache zu unterscheiden.
2. **Preiswacht-D2 Knopf bei größter Schrift** (10-treffer-groesste-schrift, 10-gekauft-groesste-schrift)
   - Stört: „Zum Shop“ wird von der Menüleiste zerschnitten. In „Gekauft“ steht der Produktname erst unter Knopf und fünf Zeilen Hilfetext, man weiß nicht, worum es geht.
   - Lösung: Treffer: Reihenfolge Satz, Preis, Produkt, Knopf, dann Versand und Treppe. Gekauft: „Akku-Staubsauger“ direkt unter den Betrag, Hilfetext unter die Treppe.
   - Abnahme: Beide Knöpfe ganz sichtbar, mindestens 12 pt über der Menüleiste; Produktname steht über dem Knopf.
3. **Preiswacht-D3 „noch“ sagt nicht, bis wohin** (2-wache, 4b-ziehen, 8-detail-dunkel)
   - Stört: „noch 5,00 €“ über „284,00 €“ lässt offen, welche Zahl heute und welche Ziel ist. In 4b steht der Abstand doppelt (7,90 € in der Treppe und „noch 7,90 €“ darunter).
   - Lösung: Listenzeile rechts: heutiger Preis 17 pt halbfett, darunter „noch 5,00 € bis 279 €“ 13 pt, Zielbetrag in #7A5600. Im Detail die Zeile „noch 7,90 €“ streichen, den Abstand an der gestrichelten Linie auf 17 pt halbfett setzen.
   - Abnahme: Jede Zeile nennt heute, Abstand und Ziel; der Abstand kommt im Detail nur einmal vor.
4. **Preiswacht-D4 Gekauft: zwei Bildregeln, ein Betrag doppelt** (5-gekauft, 5b-gekauft-spaet)
   - Stört: In 5b fehlt die gelbe Klammer, „30 €“ steht frei; „369 € heute“ und „Noch 4 Tage“ kleben mit etwa 6 pt aneinander. Betrag erscheint als Titel und in der Treppe.
   - Lösung: Klammer immer, bei wenig Platz links vom Punkt. „Noch 4 Tage“ unter die Fristleiste mittig statt darüber. Titel „30 € zurückholen“ (ohne ,00), Zahl an der Klammer entfällt.
   - Abnahme: 5 und 5b haben dieselben Bauteile, 30 € steht einmal, mindestens 16 pt zwischen Preis und Frist.
5. **Preiswacht-D5 Menüzeichen** (alle Bilder mit Leiste)
   - Stört: Der Wachturm liest sich als Kreuz oder Wegweiser, „Ich“ als Zeitung.
   - Lösung: „Wache“: zweistufige Treppe über einer Linie, 24 pt, Strich 1,75 pt; „Ich“: Kopf mit Schultern im selben Strich. Beschriftung 11 pt.
   - Abnahme: Beide Zeichen sind ohne Beschriftung verständlich.
6. **Preiswacht-D6 Leere und lose Enden** (1-willkommen, 3-hinzufuegen)
   - Stört: 1 hat rund 270 pt leere Mitte, und die Treppe endet vor dem rechten Rand. 3 hängt oben, unten ein Drittel leer; „84,90 €“ wirkt wie ein echter Wert.
   - Lösung: 1: Treppe auf 300 pt Höhe, sie endet mit 12-pt-Punkt auf der Linie, Text 17 pt. 3: „Kamera“ und „Aus Fotos“ 24 pt über den unteren Rand, Schild mittig im Rest und 20 % größer, darunter „Beispiel“ 13 pt.
   - Abnahme: Keine leere Fläche über 160 pt; die Linie hat einen sauberen Endpunkt; Kamera liegt im Daumenbereich.


# Preiswacht (LimitBell): Funktionsprüfung Runde 6
24.12. · `4d6c57e6a` gegen `6e0d331f7` (Runde 5 und 6) · Pfade ab `Apps/Preiswacht/`, V = `Sources/Views/`. Nur Quelltext, Tests, Protokoll und Fotos gelesen, nichts bedient.

**Urteil: BESTANDEN.** Nichts Mittleres oder Schwereres offen. O3 und O4 sind behoben, fünf kleine Punkte (O5 bis O9).

## Alte Punkte
| ID | Stand | Beleg |
|---|---|---|
| O3 Betrag rutscht aus dem Bild | behoben | V`BoughtStairs.swift:32-35`: Der Betrag steht neben der Klammer nur, wenn 125 pt frei sind, sonst über dem Bild (V`BoughtView.swift:160,178`). Nachgerechnet bei 353 pt: daneben bis heute bei 187 pt, also bis Tag 7 von 14. Die Stelle des Preisfalls spielt keine Rolle mehr. Foto 5b stimmt |
| O4 Kaufpreis wird überschrieben | behoben, Rest siehe O5 | V`WatchDetailView.swift:661-696`: Vorschlag schon beim Öffnen gesetzt, danach nur bei Wechsel und nur, wenn nicht getippt; fremde Währung ohne Preis leert das Feld (`Sources/Models.swift:126`) |

## Offene Punkte
| ID | Schwere | Befund und Beleg | Lösung |
|---|---|---|---|
| O5 | klein, neu | **„Gekauft“ kann mit einem Euro-Betrag und „CHF“ daneben öffnen.** Rechnet der einzige oder verbliebene Shop anders als die Wache und ist die Währungsfrage noch offen, füllt V`WatchDetailView.swift:663` trotzdem den alten Preis ein; das Kürzel kommt vom Shop (`:677`). Wer ungelesen sichert, hat 99 € als 99 CHF bezahlt, die Erstattung stimmt dann nicht. In Runde 4 stand dort zufällig der Shop-Preis. Das Feld ist sichtbar und änderbar, darum klein | `let start = watch.currentLink.map(watch.sameCurrency) ?? true ? (watch.current?.editable ?? "") : watch.paidSuggestion(in: watch.currentLink)`. Test: Wache in EUR, einziger Shop CHF mit 120 → „120“, ohne Shop-Preis leer |
| O6 | klein, alt | **Angaben zum Foto unvollständig.** „Nur das Foto“ steht nirgends. Aber „Verlässt das iPhone“ (`me.sheet.out`, `sheet.out.1`), die Zustimmung (`consent.short.body`), `STORE.md:17` und `docs/preiswacht/privacy.html:9` nennen Sprache, Land und die dauerhafte zufällige Kennung nicht (Kern `AnalysisClient.swift:136-141`). Im Datenblatt liest sich die Aufzählung wie vollständig | Vor dem Einreichen in 8 Sprachen: „Foto zum Auslesen, dazu Sprache, Land und eine zufällige Kennung gegen Missbrauch“. Die Kennung auch bei Apples Datenschutz-Angaben prüfen (`Resources/PrivacyInfo.xcprivacy` nennt nur Fotos) |
| O7 | klein, neu | **Reiter „Link“: Liegt irgendein Link in der Zwischenablage, fehlt das Eingabefeld** (V`AddWatchView.swift:275`), „Preis von der Seite holen“ bleibt gesperrt. Einen anderen Link eintippen geht nur über „Von Hand“. In Runde 4 standen Kasten und Feld zusammen. So bestellt (G Abschnitt 7) | Unter dem Kasten Textknopf „Anderen Link eingeben“, der `clipHasURL = false` setzt |
| O8 | klein, neu | **Frist auf sehr weiten Reisen einen Tag zu spät.** Gespeichert wird 12 Uhr am Kaufort (`Models.swift:230`). Kauf in Los Angeles, Blick in Tokio, oder Berlin und Auckland im Winter: Die App zeigt den 1. Januar statt 31. Dezember. Berlin, New York, Tokio stimmen. Der Kauftag im Erstattungstext kann schon bei kurzer Reise um einen Tag springen, wenn nachts gekauft wurde | Zeitzone des Kaufs als neues, freiwilliges Feld merken und Frist und Kauftag darin rechnen; alte Käufe ohne Feld wie bisher |
| O9 | klein, neu | **Rückgängig nach einer anderen Änderung in denselben 5 s.** Wird dazwischen die Währung neu begonnen, kommt ein Euro-Preis in die Franken-Treppe; wird dazwischen geprüft, steht derselbe Preis zweimal da (V`WatchDetailView.swift:363`). Selten | In `change(currency:)`, `checkNow()` und nach „Gekauft“ zuerst `deleted = nil` |

## Durchgesehen, ohne Befund
- **Rückgängig und App schließen:** Das Löschen ist sofort gespeichert, das Rückgängig lebt nur im Bild. Nach dem Schließen ist die Messung endgültig weg, sonst nichts beschädigt. Das passt zu „5 Sekunden“. Die letzte Messung lässt sich nicht löschen.
- **Wunschpreis ziehen:** Maßstab steht still, 6 € tiefer sind 34,9 pt, nach oben Schluss beim höchsten Preis, unter 20 € in 10-Cent-Schritten, auch mit VoiceOver stellbar.
- **Treffer-Mitteilung:** Regel unverändert (Preis mit Versand, einmal je Treffer, nicht bei „nicht lieferbar“, Wiederholung nach Fehlschlag). Neue Bewegung einmal je Treffer, „Bewegung reduzieren“ zeigt sofort das Ende.
- **Währungen:** Vergleich, „Zum Shop“, Liste und Ersparnis zählen nur in der Währung der Wache.
- **„Heute“:** `Tagesuhr` stellt sich nach Mitternacht, Zeitzonenwechsel, Rückkehr und jede Minute. **Alte Daten:** keine Felder geändert.
- **Funktionen, selbst verglichen:** Alles noch da: prüfen (Kreispfeil), Preis eintragen (Plus), Shop öffnen und entfernen, Versand, Währung. Weg sind nur Shopname oben, Zahl der Messungen, „Preise auf Wache“ (so bestellt).
- **Sprachen:** 210 Texte in 8 Sprachen, Platzhalter gleich. **Größte Schrift:** Knöpfe auf den Fotos ganz sichtbar; Bezahlseite mit halber Zeile über dem Knopf (vom Erbauer genannt), sie rollt.

## Bezahlseite und Ladentext
Ehrlich: Abbuchungsbetrag ist der größte Preis, Test nur, wo Apple ihn anbietet und der Nutzer ihn noch hat, Tag der ersten Abbuchung am Knopf, Erinnerung an Tag 5 nur, wenn Mitteilungen möglich sind, Text nennt 24-Stunden-Grenze und Weg zum Kündigen. „Ohne Limit“ stimmt; der Vermittler bremst nur bei 30 Fotos je Minute. `STORE.md` verspricht nichts, was fehlt.

## Tests und Lauf
- Lauf 51357549103 selbst gelesen (6. Anlauf): grün, 74 Tests, 0 Fehler. App-Ordner und `Packages` von `c24ec36ea` und `4d6c57e6a` haben dieselbe Git-Kennung.
- 56 → 74 Namen, keiner verschwunden, 18 neu seit Runde 4. Geändert: Treppen mit Datum, Bezahlseite mit drei statt fünf Zeilen. Berechtigt, nicht schwächer. Echte Regeln. Es fehlen: „getippter Preis bleibt“ aus O4 (nur der Vorschlag ist getestet), O5, O9.
- Die Kern-Tests liefen hier nicht („skipped“), aber für genau diesen Kern (`c7631cc2e`) im Lauf 51381189771: 106 Tests, 0 Fehler.

**Nur am iPhone:** Wischen gegen Rollen, Fokus auf „Rückgängig“ mit VoiceOver, Ziehen bei offener Tastatur, echte Shops in zwei Währungen, Mitteilung im Hintergrund, Kauf und Test-Erinnerung.
**Braucht den Inhaber:** Name, Anschrift und E-Mail auf Datenschutz- und Hilfeseite; Datenschutztext rechtlich prüfen lassen; Test nur beim Jahresabo in App Store Connect einrichten; sein Ja zum Einreichen.

## Design Runde 6
Noten: leicht/modern 9 · menschlich 9 · eigenständig 9 · Klarheit 8 · Handwerk 8

**Muss bleiben:** Preistreppe auf gelber Wunschlinie als einzige Bildidee; die Linie, die beim Treffer nachgibt (2d, 8-treffer-dunkel); gelber Griff zum Ziehen mit gestrichelter alter Linie (4b); große dünne Preiszahl; Listen ohne Kästen; Preisschild (3); Dunkelansicht; Bezahlseite (7); Aufbau von „Wache“ (2) samt freiem Raum unten.

**D1 – Der Laden fehlt genau dort, wo man kauft** (2d-wache-treffer, 8-treffer-dunkel, 11-treffer-klein, 4-detail)
- Stört: „Ihr Preis ist da. 75,00 €“, aber nirgends steht, bei wem. Im Detail stehen zwei Läden über einem namenlosen „Zum Shop“.
- Lösung: Knopftext „Zu shop-c.example“ (17 pt, eine Zeile, langer Name mittig gekürzt), immer der günstigste Laden. Beim Treffer zusätzlich zweite Zeile „bei shop-c.example · mit 4,90 € Versand“ (13 pt, vorhandenes Grau) statt nur „mit 4,90 € Versand“. Kein neues Element.
- Abnahme: Auf 2d, 11-treffer-klein und 4-detail ist der Laden ohne Tippen lesbar und stimmt mit der fetten Ladenzeile überein.

**D2 – „Gekauft“ hat zwei Gesichter** (5-gekauft, 9-gekauft-fr/-pl gegen 5b-gekauft-spaet)
- Stört: Bei 8 Tagen schwebt „30 €“ mitten rechts im Bild und die Frist steht klein unten; bei 4 Tagen steht beides oben. Gleiche Aufgabe, anderer Leseweg; die frühe Fassung ist die unklarere.
- Lösung: Immer Aufbau von 5b: Produkt 17 pt fett, „Noch 8 Tage“ 22 pt, „30 € zurückholen“ ca. 40 pt dünn, darunter Verlauf mit Klammer, Fristbalken, Knopf. Zahl neben der Klammer und zweites „Noch 8 Tage“ unten rechts entfallen; dort nur das Datum.
- Abnahme: 5 und 5b sind bis auf Knick, Fristpunkt, Tage und Datum deckungsgleich, auch FR und PL.

**D3 – Link-Seite wirkt unfertig** (3c-link)
- Stört: rund 370 pt Leere zwischen Feld und blassem, kaum lesbarem Knopf ganz unten.
- Lösung: Leeres Feld = nur Feld, darunter voller Knopf „Link einfügen“ (58 pt hoch, #007C83, Schrift weiß), 16 pt Abstand; „Einfügen“ im Feld und Fußknopf entfallen. Nach dem Einfügen wird derselbe Knopf zu „Preis von der Seite holen“. Hilfe auf einen Satz: „Klappt es bei einem Shop nicht, tragen Sie den Preis von Hand ein.“
- Abnahme: Ein kräftiger Knopf direkt unter dem Feld, keine blasse Fläche am unteren Rand.

**D4 – Größte Schrift im Detail zu eng** (10-detail-groesste-schrift)
- Stört: „Shops“ klebt unter „Alles“ (rund 10 pt), das Aktualisieren-Zeichen bleibt winzig (rund 12 pt neben 26-pt-Text), „93,90 €“ wächst kaum mit.
- Lösung: 28 pt Abstand vor „Shops“; Zeichen in Textgröße (mindestens 22 pt); „93,90 €“ so groß wie „17. Nov.“.
- Abnahme: Klarer Abstand zwischen Zeitraum und Shops; Zeichen so hoch wie die Schrift daneben.

**D5 – Markenzeichen: die Linie schlägt an** (1-willkommen, 2d, 8-treffer-dunkel)
- Stört: Die beste Idee der App, die nachgebende Linie, fehlt beim ersten Eindruck: Auf 1 liegt der Punkt auf einer starren Linie.
- Lösung: Auf 1 zeichnet sich die Treppe in 1,2 s, der Punkt fällt, die gelbe Linie gibt 20 pt nach, schwingt zweimal wie eine angeschlagene Saite aus und bleibt in der Mulde stehen; dazu ein leichter Tastimpuls. Exakt dieselbe Bewegung einmalig beim echten Treffer, sonst nirgends. „Bewegung reduzieren“: gleich Endbild.
- Abnahme: Standbild 1 zeigt dieselbe Mulde wie 2d; 2 bleibt gerade, weil der Preis noch nicht erreicht ist.
