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


# Preiswacht (LimitBell): Funktionsprüfung Runde 7
24.12. · `e31f8c60b` gegen `4d6c57e6a` · Pfade ab `Apps/Preiswacht/`, V = `Sources/Views/`. Nur Quelltext, Tests, Protokoll und Fotos gelesen, nichts bedient.

**Urteil: NICHT BESTANDEN, wegen eines mittleren Punkts (O10): Die Zustimmung zum Foto sagt, der KI-Dienst speichere es nicht. Das stimmt so nicht.** Reine Textänderung. O5 und O7 bis O9 sind behoben, O6 ist bis auf O10 und O11 erledigt.

## Alte Punkte
| ID | Stand | Beleg |
|---|---|---|
| O5 Euro-Betrag neben CHF | behoben | `Sources/Models.swift:136`, V`WatchDetailView.swift:668`; Test mit 120 und leer |
| O6 Angaben zum Foto | teilweise | Sprache, Land, Kennung stehen jetzt in Zustimmung, Datenblatt, „Ich“, `STORE.md` und Webseite, passend zu Kern `AnalysisClient.swift:136-141`. Offen: O10, O11 |
| O7 Eingabefeld fehlt | behoben | V`AddWatchView.swift:277`, das Feld ist immer da; Foto 3d |
| O8 Frist auf Reisen | behoben | `Models.swift:272-282`; Kauftag, Frist, Resttage, Alarm, Mitteilung und Erstattungstext lesen alle diese Regel. Sommerzeit unkritisch, gerechnet wird mit 12 Uhr. Kauf nachts um 1 und 23 Uhr richtig. Alte Käufe öffnen sich und rechnen wie bisher |
| O9 Rückgängig nach Änderung | behoben | `Models.swift:258`; greift auch, wenn die Prüfung im Hintergrund dazwischenkommt |

## Mittel
- **O10 (alt, in dieser Runde neu geschrieben) „Der KI-Dienst speichert das Foto nicht.“** So steht es im Datenblatt (`sheet.out.1`); in der Zustimmung, der man vor dem ersten Foto zustimmt, heißt es „Das Foto wird dort nicht gespeichert“ (`consent.short.body`), ebenso in `STORE.md:17` und in der englischen Kurzfassung der Webseite („not stored“), alles in 8 Sprachen. Die eigene Datenschutzseite sagt das Gegenteil: „Der KI-Dienst kann Anfragen kurz zur Missbrauchsabwehr vorhalten“ (`docs/preiswacht/privacy.html:9`). `store: false` im Vermittler (`proxy/src/providers/openai.ts:61`) schaltet nur das dauerhafte Ablegen ab. Jeder, der ein Foto auslesen lässt, stimmt also auf einer falschen Angabe zu. · **Lösung:** in allen 8 Sprachen und an allen vier Stellen: „Wir speichern das Foto nicht. Der KI-Dienst nutzt es nur zum Auslesen und kann es kurz zur Missbrauchsabwehr vorhalten.“ Danach nach „nicht gespeichert / not stored“ suchen, damit keine Stelle bleibt.

## Klein
| ID | Befund und Beleg | Lösung |
|---|---|---|
| O11, alt | **`PrivacyInfo.xcprivacy` unvollständig.** Es fehlen (1) die Kennung: dauerhaft, geht mit jedem Foto an den Vermittler; vorsichtige Einordnung `NSPrivacyCollectedDataTypeDeviceID`, Zweck App-Funktion, nicht verknüpft, kein Tracking; (2) der Grund für Datei-Zeitstempel (Kern `ResultCache.swift:62`). Punkt 2 kann Apple beim Hochladen bemängeln | Beide Einträge ergänzen (`NSPrivacyAccessedAPICategoryFileTimestamp`, `C617.1`), Kennung auch in App Store Connect angeben |
| O12, alt | **„Alle Daten löschen“ löscht nicht alles, was es verspricht** („Alle Daten und Einstellungen dieser App“). Im Schlüsselbund bleiben die Kennung `device-id` und der Zähler der Gratis-Fotos `free-scans-used` (Kern `Keychain.swift:45`, `Purchases.swift:223`), dazu `preis.background`, `core.positiveMoments`, `core.reviewAskedVersion`. Die Webseite nennt die Kennung nur beim Löschen der App, den Zähler nie | Satz ergänzen: „Eine zufällige Kennung und die Zahl der Gratis-Fotos bleiben gespeichert.“ Auch auf der Webseite unter „Löschen“ |
| O13, alt | **Zweiter Link im selben Formular mischt zwei Produkte.** Holt man nach Link A noch Link B, kommt der Preis von B, Name, Laden und Versand bleiben von A (V`AddWatchView.swift:409,412,443`). Ist B nicht lesbar, bleibt sogar der Preis von A stehen und wird als Preis der Seite B gesichert (`:428,454`). Die Felder sind sichtbar | Vor dem Abruf einer anderen Adresse alles leeren, was die vorige Seite gefüllt hat und der Nutzer nicht geändert hat |
| O14, alt | **Preise mit drei Nachkommastellen werden tausendmal zu groß:** „0,587“ wird 587, „1,799“ wird 1.799 (`PriceFetcher.swift:297,301`). Bei Warenpreisen selten, etwa bei Kraftstoff | Mit führender Null immer Nachkommastellen; sonst das Dezimalzeichen der Region entscheiden lassen, wenn genau drei Ziffern folgen |
| O15, neu | **„Öffnen“ auf der Tastatur tut bei ungültigem Link nichts** (V`AddWatchView.swift:295,404`), der Knopf daneben erklärt es | In `onSubmit` dieselbe Prüfung mit `noLink()`, nicht während `working` |

## Einzeln nachgeprüft, ohne Befund
- **Einfügen-Knopf:** Vor dem Antippen fragt die App nur, *ob* etwas kopiert ist (`hasURLs`, `hasStrings`), gelesen wird nur über den Knopf von iOS. Text ohne Link: Hinweis und Sprung ins Feld. Bild: Der Knopf erklärt, was zu tun ist. Rückkehr aus dem Shop: wird neu nachgesehen. Satz mit Link darin geht.
- **Preisfelder hin und zurück:** nachgerechnet von 0,05 bis 1.234.567 mit Komma und Punkt, also für alle 8 Sprachen, de_CH, de_AT und fr_CH. „1 234,50“, „1'234.50“ und „1.234,50“ bleiben 1.234,50. Die Fehler der Schwester-Apps gibt es beim Ändern nicht, weil das Feld immer zwei Stellen und keinen Tausenderpunkt zeigt (Ausnahme beim Tippen: O14).
- **Bewegung:** je Treffer einmal, gemerkt über Neustarts; die Begrüßung einmal. „Bewegung reduzieren“ zeigt gleich das Ende, das iPhone tippt einmal.
- **Währungen:** Knopf „Zu …“ nennt genau den Shop, den er öffnet, nur in der Währung der Wache.
- **„Gekauft“:** Name, Resttage, Betrag, Bild, Knopf früh und spät gleich; nach der Frist verschwinden Betrag und Tage. Nichts verloren gegangen.
- 210 Texte in 8 Sprachen, Platzhalter gleich. Tippflächen ab 44 pt. Kleines iPhone und größte Schrift auf den Fotos ganz lesbar.
- **Bezahlseite:** Preis, Test nur beim Jahr, erste Abbuchung, Erinnerung und Kündigung ehrlich. `STORE.md` verspricht außer O10 nichts, was fehlt.

## Tests und Lauf
Lauf 51499244039 selbst gelesen: grün im ersten Anlauf, 82 Tests, 0 Fehler. App-Ordner und `Packages` von `01f636df2` und `e31f8c60b` haben dieselbe Git-Kennung. 74 → 82, neun neu, einer ersetzt: `testPurchaseIsUrgentInTheLastFourDays` durch `testRemainingDaysStandOnEveryPurchase`; berechtigt, weil die Tage nun immer dastehen, und genauer. Abgeschwächt: `testClaimAmountStaysInThePicture` prüft die Lage des Betrags nicht mehr, der steht jetzt als Text darüber; vertretbar. Echte Regeln, auch ein alter Speicher wird wirklich geöffnet. O13 bis O15 prüft keiner. Kern-Tests „skipped“, Kern unverändert.

**Nur am iPhone:** Einfügen-Knopf (Aussehen, VoiceOver, größte Schrift), Bewegung und Tastimpuls, Wischen, echte Shops, Mitteilungen, Kauf. Das einmal weiße Foto beim ersten Start hat der Erbauer nicht geklärt: erster Start mehrmals prüfen.
**Braucht den Inhaber:** Name, Anschrift, E-Mail auf den Webseiten; Datenschutztext und Einordnung der Kennung rechtlich prüfen lassen; Test nur beim Jahresabo einrichten; Ja zum Einreichen.

## Design Runde 7
Noten: leicht/modern 9 · menschlich statt KI 9 · eigenständig 9 · Klarheit 9 · Handwerk 8

Gesamteindruck: Preistreppe und goldene Wunschlinie erklären die App ohne Worte. Hauptbildschirme sind auf Spitzenniveau; Schwächen liegen am Rand: Link-Reiter und größte Schrift.

## Muss bleiben
- Türkise Preistreppe über goldener Linie, die beim Treffer unter dem Punkt nachgibt (2d-wache-treffer, 1-willkommen). Das ist das Markenzeichen: außergewöhnlich, nicht ergänzen oder verzieren.
- Der goldene Griff mit Preis zum Ziehen (4-detail, 4b-ziehen, 3b-von-hand).
- „30 € zurückholen“ mit Klammer und Fristleiste (5-gekauft, 5b-gekauft-spaet), Preisschild in 3-hinzufuegen, gepunktete Treppe in 2c-leer.
- Dunkelfassung, kleines Gerät, Französisch und Polnisch: sauber, nichts abgeschnitten.

## Aufgaben nach Wirkung
**Preiswacht-D1 (Markenzeichen auch hier)** · 3c-link, 3d-link-kopiert
- Stört: einziger Reiter ohne eigenes Bild. Leeres Feld, Knopf und Hinweis kleben oben, fast die halbe Seite darunter ist tot. Beim Wechsel der Reiter springt der Hauptknopf von unten (3-hinzufuegen, 3b-von-hand) nach oben.
- Lösung: Das Preisschild aus dem Foto-Reiter an derselben Stelle und in derselben Größe zeigen, statt Preis die Adresszeile „shop.de/…“ in 24 pt, #14213A, mit derselben goldenen Linie 3 pt #EFBE00 darunter; Schnur und „Beispiel“ wie dort. Das Feld (56 pt) unter das Schild, der Knopf „Link einfügen“ bzw. „Einsetzen“ an die Höhe des Knopfs „Kamera“, darunter „Von Hand eintragen“ als Textknopf 17 pt #007C83 anstelle des zweizeiligen Hinweises. Bei offener Tastatur Schild ausblenden, Knopf über die Tastatur.
- Abnahme: 3-hinzufuegen und 3c-link übereinandergelegt: Schild und Hauptknopf sitzen an derselben Stelle; kein leeres unteres Drittel.

**Preiswacht-D2** · 10-gekauft-groesste-schrift
- Stört: Die Fristleiste steht ohne jede Beschriftung da, Kaufdatum und Fristende fehlen. Grau und Gold sind so nicht zu deuten. Der Erklärtext darunter kostet dafür drei Zeilen.
- Lösung: direkt unter der Leiste eine Zeile „Rückgabe bis Fr. 1. Jan.“ in der Größe von „369 € heute“, #14213A; 12 pt Abstand; danach erst der Erklärtext. Das Kaufdatum darf bei dieser Schrift entfallen.
- Abnahme: Unter der Leiste ist das Fristende ohne Scrollen lesbar.

**Preiswacht-D3** · 10-ich-groesste-schrift, 10-treffer-groesste-schrift
- Stört: In Ich rutschen Haken und Schalter allein in eine eigene Zeile nach links, obwohl rechts Platz ist; der kleine Haken wirkt verloren. Im Treffer endet „bei shop-c.example ·“ mit losem Punkt und wiederholt den Knopf direkt darüber.
- Lösung: Haken und Schalter immer rechts, mittig zur Textzeile; der Text darf links umbrechen (nur Auswahlwerte wie „Wie das iPhone“ bleiben darunter). Im Treffer bei größter Schrift nur „mit 4,90 € Versand“ zeigen.
- Abnahme: „Plus ist aktiv“ und „Preis-Mitteilungen“ je mit Zeichen rechts in derselben Zeile; keine Zeile endet mit „·“.

Sonst nichts Nötiges: Wache, Treffer, Detail, Gekauft und Bezahlseite so lassen.


# Preiswacht (LimitBell): Funktionsprüfung Runde 8
24.12. · `41c69b411` gegen `e31f8c60b` · Pfade ab `Apps/Preiswacht/`, V = `Sources/Views/`. Nur Quelltext, Tests, Protokolle, Fotos gelesen und Preise nachgerechnet; nichts bedient.

**Urteil: BESTANDEN. Nichts Schweres, nichts Mittleres offen.** O10 bis O15 sind behoben. Neu oder übrig sind sechs kleine Punkte.

## Alte Punkte
| ID | Stand | Beleg |
|---|---|---|
| O10 Satz zum Foto | behoben | In allen 8 Sprachen gelesen: `consent.short.body`, `sheet.out.1`, `STORE.md`, `docs/preiswacht/privacy.html:9,21`; überall „Wir speichern … nicht. Der KI-Dienst … kann es kurz … vorhalten“. Suche nach den alten Sätzen: kein Treffer in App-Texten. Fotos 3f, 10-, 11-zustimmung |
| O11 PrivacyInfo | behoben für die App | `Resources/PrivacyInfo.xcprivacy:23-34,47-54`; die Teilen-Erweiterung hat keine (O19) |
| O12 Alles löschen | behoben | `Sources/PreiswachtApp.swift:78`, V`ProfileView.swift:101-120`, Ergebnis-Speicher über Kern `CoreServices.swift:202`. Kennung und Zähler bleiben, Rückfrage und Webseite sagen es. Schlüssel von App und Kern selbst verglichen: keiner fehlt |
| O13 Zweiter Link | behoben | V`AddWatchView.swift:501,535,575`: Name, Laden, Preis, Versand, Währung, Ausführung und Lieferbarkeit der ersten Seite gehen; ist die zweite unlesbar, bleibt nichts von der ersten. Rest: O18 |
| O14 Drei Nachkommastellen | behoben | `Sources/PriceFetcher.swift:287-313`, siehe Rechnung |
| O15 „Öffnen“ | behoben | V`AddWatchView.swift:265,385`: Taste und Knopf rufen dasselbe auf |

**Nachgerechnet** (Region mit Komma / mit Punkt / Shop-Daten): 1.299 → 1299 / 1,299 / 1,299 · 1,299 → 1,299 / 1299 / 1299 · 1 234,50 → immer 1234,50 · 0.587 und 0,587 → immer 0,587 · 12,9 → immer 12,9. Rund 57.000 Beträge mit zwei Stellen, Sprache und Region gemischt: kein Fehler. Die App schreibt Felder immer mit zwei Stellen, darum schadet eine andere App-Sprache nicht. Shop-Angabe „1.299“ bleibt absichtlich 1,30 (Regel für Shop-Daten, unverändert).

## Klein
| ID | Befund und Beleg | Lösung |
|---|---|---|
| O16, alt | **Link ohne „https://“ geht nicht.** „shop.de/p/1“ wird nach meiner Kenntnis von iOS zu `http://…` ergänzt (`Models.swift:463-470`); unverschlüsselte Abrufe sperrt iOS, eine Ausnahme fehlt in `project.yml`. Der Nutzer liest „Keine Verbindung“, auch bei jeder späteren Prüfung. Trifft nur Getipptes oder Links ohne Anfang, aus dem Browser kopierte nicht. Aus Quelltext und iOS-Regel geschlossen, nicht ausgeführt | In `normalizedURL` aus `http` immer `https` machen, dazu Test mit „shop.de/p/1“ |
| O17, neu | **„Wache anlegen“ reagiert kurz nicht.** Während eine Seite neu geladen wird (bis 8 s), sieht der Knopf aktiv aus und tut nichts (V`AddWatchView.swift:186,572`). Steht ein anderer Link im Feld, holt der erste Tipp nur den Preis, ohne zu sagen, dass noch nicht gesichert ist (`:575`); auch VoiceOver erfährt es nicht | `.disabled(!canSave \|\| working)`; danach Hinweis „Preis der neuen Seite geholt. Bitte prüfen und anlegen.“, auch als Ansage |
| O18, Rest O13 | **Von Hand Getipptes geht in zwei Fällen verloren:** ein eigener Preis wird durch den der neuen Seite ersetzt (`:561`), ein eigener Name durch den der gewählten Ausführung (`:142-145`). Beides ist sichtbar, bevor gesichert wird | Name nur ersetzen, wenn leer oder gleich `filled.title`. Preis: so lassen und im Hinweis aus O17 nennen |
| O19, alt | **Teilen-Erweiterung ohne eigene Datenschutz-Datei.** Sie nutzt `UserDefaults` (`Shared/ShareInbox.swift:7`), `project.yml:61-66` nimmt keine mit. Apple kann das beim Hochladen bemängeln | `Share/PrivacyInfo.xcprivacy` mit `UserDefaults`, Grund `1C8F.1`, ohne Datenarten |
| O20 | **Texte:** Französische Beschreibung hat „abus . Nous“ (`STORE.md:32`, neu). Niederländisch „Retour tot“ lässt offen, ob der letzte Tag zählt (neu). Spanisch und Italienisch mischen Du und Sie, etwa `pay.notification` gegen `add.link.missing` (alt) | Leerzeichen weg; „Retour t/m %@“; eine Anrede je Sprache |
| O21, alt | **Leere Zwischenseite beim ersten Start:** siehe nächster Abschnitt | In V`Einstieg.swift:165` gleich `stufe = 2` statt 1 |

## Leere Seite beim ersten Start
- **Im normalen Betrieb:** Nach „Los geht’s“ kommt für einen Augenblick eine leere Fläche, die sich beim Erscheinen selbst weiterschaltet (`PreiswachtApp.swift:29`). Einen Weg, auf dem sie stehen bleibt, finde ich nicht; auch nach Abbruch genau dort schaltet der nächste Start weiter. Der Hauptbereich zeigt immer Leiste und Liste oder „Was soll billiger werden?“, auch ohne Daten.
- **Foto „2-wache“** startet gleich im Hauptbereich, geht also nicht über diese Fläche. Protokoll (Auftrag 159469538934): kein Absturz, App im Leerlauf, 14:36 leer, nach Neustart gefüllt. Der Mac war sehr langsam, es war das erste Foto. Wahrscheinlich ein Aussetzer des Simulators, zu etwa 90 % sicher; bewiesen ist es nicht.
- **Vom Erbauer nicht genannt:** Im letzten Fotolauf 51610619053 war auch „3b-von-hand“ zuerst leer (Auftrag 159576150319, 17:08). Dort versteckt die App die Seite absichtlich, bis das Blatt offen ist, nur bei Fotos (V`RootView.swift:33,47`). Der Versuch schließt das Blatt nach 1,2 s wieder, das ist auf langsamen Macs vermutlich zu kurz. Nutzer trifft das nicht. Lösung: 4 s warten.

## Ohne Befund
- **Unterschied:** Rückgabe-Datum über Mitternacht, Jahreswechsel und Reisen richtig, nach der Frist weg. Rückgängig unverändert. Speicherformat unverändert, alter Speicher öffnet sich. Gratisgrenze unverändert. Umleitung: Es bleibt die eingegebene Adresse; Seite ohne Preis gibt einen Hinweis. Weggefallen ist nur ein Hilfssatz, dafür gibt es „Von Hand eintragen“.
- **Bezahlseite:** 12,99 € im Jahr, 1,99 € im Monat (Beispielpreise), Test nur beim Jahr, erste Abbuchung, Erinnerung an Tag 5 und Kündigung ehrlich. `STORE.md` verspricht nichts, was fehlt.
- **Datenschutz:** Der Kern sendet Foto, Sprache, Land, Kennung, App- und Dienstnamen (`AnalysisClient.swift:131-142`), erst nach Zustimmung; die Angaben passen dazu. **Bedienung:** Texte in 8 Sprachen vollständig, neue Tippflächen ab 44 pt, kleines iPhone und größte Schrift auf den Fotos lesbar, „Bewegung reduzieren“ wird beachtet.

## Tests und Lauf
Lauf 51610414843 selbst gelesen: grün im ersten Anlauf, 89 Tests, 0 Fehler. App-Ordner und `Packages` von `8911839a6` und `41c69b411` haben dieselbe Git-Kennung. Namen verglichen: 82 → 89, sieben neu, keiner weg. Die zwei geänderten Erwartungen `number("1.299", decimal: ",")` sind berechtigt; der Punkt-Fall ist neu mitgeprüft. Echte Regeln, mit Lücken: Beim zweiten Link prüft der Test nur das Leeren, nicht Abruf und Sichern; das Löschen der Cookies prüft er, ohne vorher eines anzulegen; für „Öffnen“ gibt es keinen. Kern-Tests übersprungen, Kern unverändert.

**Nur am iPhone:** erster Start mehrmals; Link-Reiter mit Hinweis und Tastatur bei größter Schrift auf dem kleinen iPhone (kein Foto, könnte eng werden); Einfügen, „Öffnen“, Wischen, VoiceOver, echte Shops, Mitteilungen, Kauf.
**Braucht den Inhaber:** Name, Anschrift, E-Mail auf den Webseiten; Rechtsprüfung; Abo mit Test nur beim Jahr und „Geräte-ID“ in App Store Connect; Ja zum Einreichen.

## Design Runde 8
| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

**Begründung unter 9**
- Klarheit 8: `5-gekauft`, `5b`, `8-gekauft-spaet-dunkel`, `11-gekauft-klein` sagen „Noch 8 Tage“, ohne zu sagen, wofür (nur in `10-gekauft-groesste-schrift` steht „Rückgabe“). `1-willkommen` zeigt eine Linie ohne Zahl oder Wort. In `4-detail` ist „Gekauft“ zugleich Knopf und Reitername.
- Handwerk 8: `4c`/`4d`: gescrollte Zeilen stehen lesbar hinter Uhrzeit und Zurück-Knopf. `10-zustimmung`: Hauptknopf vom Bildrand angeschnitten, „Abbrechen“ unsichtbar.

**Muss unbedingt bleiben**
- Markenzeichen: grüne Preistreppe, gelbe Wunschpreis-Linie, die beim Treffer unter dem Punkt nachgibt (`2d`, `8-treffer-dunkel`), Treppe auch als Reitersymbol.
- Eine große dünne Zahl je Bildschirm, Listen ohne Karten, reines Weiß, Gelb nur für den Wunschpreis und die Frist.
- Ziehbarer gelber Preisgriff (`4b`, `3b`), Preisschild mit Faden (`3`, `3c`), Leerzustand mit gepunkteter Treppe (`2c`), klare Bezahlseite (`7`), eigenständiger Dunkelmodus.
- Umordnung bei größter Schrift: Hauptknopf rückt nach oben (`10-detail`, `10-treffer`, `10-gekauft`).

**Aufgaben nach Wirkung**

**Preiswacht-D1 · Markenzeichen beim ersten Blick erklären** (`1-willkommen`, `10-willkommen`, `11-willkommen`)
Stört: Treppe und Linie sind schön, aber ohne Beschriftung abstrakt; Neulinge erkennen keinen Preisverlauf.
Lösung: zwei Beschriftungen direkt an der Zeichnung, keine Kästen. Links über der ersten Stufe „93,90 €“, 15 pt, #5B6B82, x = 20 pt, 8 pt über der Linie. Links auf der gelben Linie „Ihr Preis 75 €“, 15 pt halbfett, #7A5200 (dunkel #F0BE00), x = 20 pt, 8 pt darüber. Bei größter Schrift maximal 22 pt. Einmaliger Ablauf: Treppe läuft in 1,2 s abwärts, die gelbe Linie gibt beim Aufkommen nach; bei „Bewegung reduzieren“ sofort Endbild. Rest unverändert.
Abnahme: Beide Beträge ohne Berührung mit Linien lesbar, auf kleinem Gerät und bei größter Schrift.

**Preiswacht-D2 · Obere Kante beim Scrollen** (`4c-detail-unten`, `4d-rueckgaengig`)
Stört: „Shops“, „1 M“ und „Alles“ scheinen hinter 9:41 durch, der Zurück-Knopf verdeckt „shop-c.example“.
Lösung: Sobald gescrollt wird, deckende Kopfleiste von oben bis 8 pt unter den Zurück-Knopf, #FFFFFF (dunkel wie Seitengrund), darin mittig „Stehleuchte · 76,90 €“, 17 pt halbfett, eine Zeile; unten 0,5-pt-Linie #E3E8EF. In Ruhelage (`4-detail`) keine Leiste.
Abnahme: Hinter Uhrzeit und Zurück-Knopf ist kein Listentext mehr zu sehen.

**Preiswacht-D3 · Frist benennen** (`5-gekauft`, `5b`, `8-gekauft-spaet-dunkel`, `11-gekauft-klein`, `9-gekauft-fr`, `9-gekauft-pl`)
Stört: „Noch 8 Tage“ und „bis Fr. 1. Jan.“ nennen die Rückgabe nicht.
Lösung: Zeile unter dem Produktnamen: „Noch 8 Tage Rückgabe“, gleiche Größe und Farbe, einzeilig. Rechts unter dem Zeitstrahl zweizeilig wie links: „Rückgabe bis“ / „Fr. 1. Jan.“, rechtsbündig. Nichts Neues sonst.
Abnahme: Das Wort Rückgabe steht in jeder Sprache an Frist und Strahlende, nichts bricht um.

**Preiswacht-D4 · Zustimmung bei größter Schrift** (`10-zustimmung-groesste-schrift`)
Stört: „Einverstanden“ ist angeschnitten, „Abbrechen“ fehlt im Bild, davor 16 graue Zeilen.
Lösung: Nur der Text scrollt. Unten fest: „Einverstanden“ (mindestens 56 pt hoch) und „Abbrechen“ (44 pt) über der Sicherheitszone, deckender Grund, 0,5-pt-Linie #E3E8EF darüber. Text in drei Absätze teilen (Was geht raus / Was wird gespeichert / Was bleibt hier), 12 pt Abstand, Wortlaut unverändert; gilt auch für `3f`.
Abnahme: Beide Knöpfe ganz sichtbar, ohne zu scrollen.

**Preiswacht-D5 · „Gekauft“ als Handlung** (`4-detail`, `4b`, `4c`, `8-detail-dunkel`, `9-detail-pl`)
Stört: Der Textknopf heißt genau wie der Reiter und liest sich als Zustand.
Lösung: „Ich habe es gekauft“ (EN „I bought it“, FR „Je l’ai acheté“, PL „Mam to już“), 17 pt, #007C82 wie bisher, gleiche Stelle, Tippfläche 44 pt.
Abnahme: Knopf und Reiter tragen verschiedene Wörter.


# Preiswacht (LimitBell) – Funktionsprüfung Runde 9, 26.12.
`998ddd0e8` gegen `41c69b411` · Pfade ab `Apps/Preiswacht/`, V = `Sources/Views/`. Quelltext, Tests, Protokolle und Fotos gelesen, Maßstab nachgerechnet; nichts am Gerät bedient.

**Urteil: NICHT BESTANDEN. Ein mittlerer Punkt (S1), nichts Schweres, sechs kleine.** O16 bis O21 sind behoben.

## Neue Punkte
| ID | Schwere | Befund, Beleg, Ablauf | Lösung |
|---|---|---|---|
| S1 | **mittel** | **Nach einem geholten Link gibt es im Reiter „Foto“ keine Kamera mehr.** V`AddWatchView.swift:102,212,319`: Sobald das Formular steht, verschwinden „Foto aufnehmen“ und „Foto auswählen“; „Neues Foto“ kommt nur, wenn vorher schon fotografiert wurde (`hadPhoto`). Ablauf: Link holen, „Auf dieser Seite steht kein lesbarer Preis“ (Foto 28), auf „Foto“ tippen, um das Preisschild oder ein Bildschirmfoto zu nehmen: Der Reiter wechselt, sonst passiert nichts. Vorher stand dort ein Kamera-Knopf (alt `:309`). Heute hilft nur „Abbrechen“ und neu anfangen, dabei ist alles Eingetragene weg. Der Baubericht nennt die Funktion „da“, der Entwurf verlangt „nichts fällt weg“ | In `:319` `if hadPhoto \|\| way == .photo`. Beschriftung ohne früheres Foto „Foto aufnehmen“ (`add.camera`). Der Link bleibt beim Lesen schon erhalten |
| S2 | klein | **„Bitte wählen“ ohne Auswahl.** Schließt man das Blatt „Welche Ausführung?“ ohne Wahl, bleibt die Meldung stehen, aber nichts öffnet das Blatt wieder (V`AddWatchView.swift:183,371,456`). Früher ging es über „Preis von der Seite holen“. Umweg: ohne Preis anlegen, dann bietet die Wache „Ausführung wählen“ an | Ausführungen merken und unter der Meldung „Ausführung wählen“ zeigen |
| S3 | klein | **„Noch nicht billiger.“ auch bei Käufen, die nie geprüft wurden** (V`BoughtView.swift:129-131`), etwa ohne Link oder vor der ersten Prüfung. Das weiß die App nicht. Bei einem Kauf ohne Link steht direkt darunter „Ohne Link nicht geprüft“ | Wenn `!kenntHeute(w)`: eigener Titel, z. B. „Kauf eingetragen.“, in 8 Sprachen |
| S4 | klein | **Dieselbe Messung mit zwei Beträgen.** „Gekauft“ zeigt den Verlauf ohne Versand (V`BoughtView.swift:317`), die Seite des Kaufs mit (V`WatchDetailView.swift:320`). Beispiel mit 4,90 € Versand: 70,10 € in der Liste, 75 € auf der Seite, dort ohne Erklärung. Die Erstattung rechnet überall gleich und richtig ohne Versand | Nach dem Kauf überall ohne Versand, auch „Tiefster Preis“ (`:315`) und Kopfleiste (`:71`) |
| S5 | klein | **Gratis kein Hinweis mehr, dass Mitteilungen aus sind** (V`WatchListView.swift:67`). So war es vorgegeben. Die Erinnerung zwei Tage vor Ende der Rückgabe kommt aber auch gratis (`WatchService.swift:257`) und fällt nun still aus; `STORE.md:16` verspricht sie ohne Bedingung | Hinweis unter „Gekauft“, wenn Mitteilungen aus sind und eine Frist läuft; in `STORE.md` „wenn Mitteilungen erlaubt sind“ |
| S6, alt | klein | **`STORE.md` verspricht: „Ladenpreise aktualisieren Sie mit einem neuen Foto“** (`:11,18` und Übersetzungen). Ein Foto legt immer eine neue Wache an (einzige Stelle: V`AddWatchView.swift:404`) und kann dafür den Gratis-Platz kosten. In einer Wache geht nur „Preis eintragen“. Das Beispielfoto 10 zeigt zwei Foto-Messungen in einer Wache, die so nicht entstehen. In Runde 8 übersehen | Text: „halten Sie von Hand aktuell“; im Beispiel die zweite Messung als „von Hand“ (`ShotDemo.swift`, Laufschuhe) |
| S7 | klein | **Langer Name nirgends ganz zu lesen.** Auch die Wache kürzt jetzt auf zwei Zeilen (V`Stil.swift:249`), vorher stand er dort ganz. Shop-Namen unterscheiden sich oft erst am Ende („… 128 GB“, „… 256 GB“). So vorgegeben; VoiceOver liest ihn ganz | Auf der Wache Titel ohne Zeilengrenze oder langes Drücken zeigt den vollen Namen |

## Fotos 15 und 21: nur Foto-Eigenheit, kein Fehler der App
- **15:** Zwischen Lauf 3 (Fenster da, Seite leer) und Lauf 4 (Seite da, Fenster fehlt) ist im Quelltext der App nur eine Zeile anders: eine Wartezeit, die es nur für Fotos gibt (V`WatchDetailView.swift:431-436`). Im normalen Gebrauch ist die Seite nie versteckt (`:22`), und Griff und Foto rufen dieselbe Funktion auf. Die kommt in Lauf 3 sichtbar zum Ziel: „Wunschpreis“, 75, Abbrechen, Sichern.
- **21:** Text und Knopf stehen gegenüber Lauf 3 rund 100 Punkte tiefer und laufen unten aus dem Bild: Das Blatt fährt noch hoch. Lauf 3 und Foto 44 (kleines iPhone) zeigen es fertig mit beiden Knöpfen. Der Text rollt, die Knöpfe sind fest; sie können im fertigen Blatt nicht hinausrutschen.
- Für einen vollständigen Satz bei beiden Fotos fest 2 bis 3 s warten. Für die Freigabe der Funktion nicht nötig.

## Alte Punkte
O16 `Models.swift:467-485`, auch gespeicherte http-Adressen laden jetzt verschlüsselt · O17 V`AddWatchView.swift:371-374`, gesperrt, beschriftet, Ansage · O18 `:17,437,530`, eigener Name bleibt, ersetzter Preis wird genannt · O19 Datei liegt in der gebauten Erweiterung, Test liest sie dort · O20 Leerzeichen, „Retour t/m“, Anrede in ES und IT einheitlich · O21 V`Einstieg.swift:71`.

## Funktionen, eigene Liste gegen den neuen Quelltext
- **Vorhanden und verdrahtet:** Einstieg; Wache mit Treffer, Shop-Knopf, Aktualisieren, Löschen, leerem Anfang, Zähler und Gratis-Grenze; Teilen aus Safari; Wunschpreis ziehen, tippen, VoiceOver; Zeitraum; Shops öffnen, entfernen, hinzufügen, aufklappen; Ausführung, „ab“-Preis, Währungsfrage und Neubeginn; Prüfen; Preis eintragen, löschen, Rückgängig 5 und 20 s; Versand; Kauf aus Wache und neu, Shopwahl, Frist; Erstattung kopieren und teilen; erledigt, löschen; Bezahlseite mit Kauf, Wiederherstellen, Fehler, Testzugang; „Ich“ mit allen Zeilen, Sprachen, Alles löschen.
- **Verloren oder schlechter:** nur S1, S2, S5, S7. Kleine Umwege: Weitere Käufe haben „Erstattung anfragen“ erst auf ihrer Seite; nach einem Foto wird ein eingefügter Link erst beim Anlegen geprüft statt vorher.
- **Alte Daten:** Speicherfelder unverändert, alte Käufe und Links lesbar. Alte Wachen ohne neue Lesezeit zeigen die frühere Prüfzeit.
- **Bewegung:** Treppe, Saite und Klammer landen auch bei Abbruch, Seitenwechsel und „Bewegung reduzieren“ im Endbild (V`Treppen.swift`, `play`; V`BoughtStairs.swift`, `onAppear`). Keine Anzeige bleibt nach dem Quelltext leer.
- **Nachgerechnet:** neuer Maßstab und Ziehen mit 200.000 Zufallsfällen in sieben Bildgrößen: keine Stufe außerhalb des Bilds, Reihenfolge stimmt, Abstand 11 eingehalten, gezogener Preis stimmt auf den Schritt.
- **Ehrlichkeit sonst:** Prüfzeit nennt nur gelesene Preise, Gescheitertes heißt so, im Hintergrund nur mit Plus und wenn iOS es erlaubt. Zustimmung, Datenblatt, Bezahlseite stimmen mit dem Quelltext.

## Tests und Lauf
CI 51766146522 selbst gelesen: grün im ersten Anlauf, **103 Tests, 0 Fehler**. App-Ordner und `Packages` von `d83ec4b72`, `998ddd0e8` und `2d787459e` haben dieselbe Git-Kennung. Fotolauf 51766271865 grün. Namen 89 → 103: 14 neu, keiner weg. Geänderte Erwartungen folgen der neuen Vorgabe. Lockerer ist nur die gemeinsame Prüfzeit (bis 2 Minuten statt gleicher Text), sachlich richtig. `check_strings.py`: OK, die Hinweise „unbenutzt“ zu dieser App sind Fehlalarme. Kein Test deckt den Wechsel der Reiter nach einem Link ab, darum blieb S1 unbemerkt. Kern-Tests übersprungen, Kern unverändert.

**Nur am iPhone:** Wischen, Ziehen, Zurückwischen, Zeitraum-Menü, VoiceOver, echte Shops, Mitteilungen, Kauf.

## Design Runde 9 (Mittel 9/9/9/8/9)

### Prüfer 1
| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 9 |

Geprüft: Blatt + 21 Einzelbilder (hell, dunkel, klein, größte Schrift).
Eindruck: Preistreppe, die auf ein gelbes Seil fällt; bei Erreichen gibt das Seil nach. Das ist ein echtes, sofort verständliches Markenzeichen.
Klarheit 8, weil: 07-wache-mit-problemen meldet groß „2 Preise bewacht.“, obwohl einer blockiert ist, einer keinen Link hat und Mitteilungen aus sind. Die roten Hinweise sagen nicht, was zu tun ist.

#### Aufgaben nach Wirkung
**Preiswacht-D1 – Ehrlicher Titel und Ausweg bei Störung** (07-wache-mit-problemen)
- Stört: Titel und rote Zeilen widersprechen sich; kein Schritt zur Lösung.
- Lösung: Titel zählt nur wirklich geprüfte Wachen, z. B. „1 von 3 geprüft.“ 30 pt. In der Zeile statt rotem Satz die Handlung in Grün #007C82, 17 pt: „Link einfügen“ bzw. „Preis eintragen“; Grund davor in 15 pt #5A6478 („Shop blockiert“, „Ohne Link“). Nicht geprüfte Wachen: Treppe gepunktet #9AA3B5 wie im leeren Zustand 02.
- Abnahme: In 07 trägt jede gestörte Zeile genau eine grüne Handlung und eine gepunktete Treppe; Titel nennt keine ungeprüfte Wache als bewacht.

**Preiswacht-D2 – Abstand zum Seil im richtigen Verhältnis** (probe-19-langer-name-wache, 03-wache)
- Stört: 1.184,50 € Abstand sieht in der kleinen Grafik kaum weiter aus als 5 € bei den Kopfhörern; das Bild sagt nicht, was nah ist.
- Lösung: Seil in allen Zeilen auf gleicher Höhe (28 pt unter dem Startpunkt). Punkt-Höhe über dem Seil = verbleibender Abstand geteilt durch heutigen Preis, 0 % = auf dem Seil, ab 30 % = ganz oben (Mindestabstand 3 pt). Zeilen nach diesem Anteil sortieren.
- Abnahme: In 03 liegt der Punkt bei Kopfhörern (2 %) fast am Seil, bei Laufschuhen (17 %) deutlich höher.

**Preiswacht-D3 – Hauptknopf erst laut, wenn der Preis da ist** (08-detail-oben, probe-36-klein-detail, probe-11)
- Stört: Der volle Knopf „Zu shop-c.example“ drängt zum Kauf, obwohl die App gerade zum Warten rät.
- Lösung: Vor Erreichen als Umrissknopf: Fläche weiß, Rand 1,5 pt und Text #007C82, Höhe 52 pt. Gefüllt nur im Zustand 16-detail-treffer. „Ich habe es gekauft“ bleibt.
- Abnahme: Auf 08 ist nur das gelbe Preisfeld farbig gefüllt (neben dem Plus unten).

**Preiswacht-D4 – Der Treffer als großer Moment** (04-wache-treffer)
- Stört: Außer der Delle im Seil sieht der wichtigste Bildschirm fast aus wie jeder Tag; die Ersparnis fehlt.
- Lösung: Unter „75 €“ halbfett 20 pt „18,90 € weniger als am 18. Nov.“; Seil 6 pt statt 4 pt, Delle 40 pt tief, Punkt 20 pt. Beim Öffnen fällt der Punkt einmal ins Seil und federt (0,6 s, bei „Bewegung reduzieren“ still). Übrige Liste 24 pt tiefer.
- Abnahme: Ersparnis steht im Bild, Delle ist doppelt so tief wie heute.

**Preiswacht-D5 – Foto-Bildschirm füllen** (17-anlegen-foto)
- Stört: Das Preisschild schwebt klein in viel Leere, der Zweck steht erst ganz unten.
- Lösung: Schild auf 320 pt Breite, „Preisschild oder Bildschirmfoto“ 20 pt halbfett direkt unter die Reiter; „Beispiel“ bleibt unter dem Schild.
- Abnahme: Abstand Reiter–Text 24 pt, Schild füllt die Breite bis auf die Ränder.

### Prüfer 2
Noten: leicht/modern 9 · menschlich 9 · eigenständig 9 · Klarheit 9 · Handwerk 8

Begründung
- Leicht, menschlich, eigenständig: Die Preistreppe, die auf der gelben Wunschlinie landet und sie eindrückt (01-willkommen, 04-wache-treffer), ist ein echtes Markenzeichen und erklärt die App ohne Worte.
- Klarheit: „noch 1,90 € bis 75 €“ ist in zwei Sekunden verstanden, auch dunkel und klein.
- Handwerk 8: In probe-11-groesste-schrift-detail klebt „Shops“ direkt unter „Seit 18. Nov.“, ohne erkennbaren Abschnitt. In 39-gekauft-leer schwebt eine unbeschriftete Zeichnung in viel Leere.

Aufgaben nach Wirkung
**Preiswacht-D1** · probe-11-groesste-schrift-detail
- Stört: Zeitraum-Auswahl und Überschrift „Shops“ sitzen ohne Abstand aufeinander und wirken wie eine Zeile zu viel.
- Lösung: 32 pt Abstand über „Shops“ (in allen Schriftgrößen mindestens 28 pt), 6 pt zwischen „Shops“ und „Prüft auch im Hintergrund“.
- Abnahme: Zwischen „Seit 18. Nov.“ und „Shops“ passt sichtbar eine leere Zeile.

**Preiswacht-D2** · 39-gekauft-leer
- Stört: Punktlinie und gelbe Klammer haben keine Beschriftung; ein neuer Nutzer weiß nicht, was sie zeigen.
- Lösung: Am gelben Punkt „Bezahlt“, am grauen Punkt „Heute“, an der Klammer „Das holen Sie zurück“ (15 pt, #14213A, links der Klammer, zweizeilig). Zeichnung 60 pt nach oben rücken.
- Abnahme: Alle drei Wörter stehen lesbar an der Zeichnung, der Abstand zum Text darüber ist höchstens 70 pt.

**Preiswacht-D3** · 04-wache-treffer, probe-02-dunkel-treffer (Markenzeichen)
- Stört: Der große Moment unterscheidet sich kaum vom Alltag; die Delle ist klein, und der erreichte Wunschpreis wird nicht genannt.
- Lösung: Delle doppelt so tief (28 statt etwa 14 pt), Punkt 16 pt, Zeichenfläche 40 pt höher. Unter der Zahl fett „Ihr Wunschpreis 75 € ist erreicht“ (17 pt, Betrag #7A5200, dunkel #F0BE00). Einmal beim Öffnen: Die Linie federt mit einem Haptik-Tipp nach.
- Abnahme: Die Delle ist auf einem daumennagelgroßen Bild noch erkennbar, der Satz steht unter 75 €.

**Preiswacht-D4** · 17-anlegen-foto, 22-anlegen-link
- Stört: Das Preisschild schwebt zwischen zwei leeren Flächen, die Anweisung steht weit weg darunter.
- Lösung: Schild auf 290 pt Breite vergrößern und 40 pt höher setzen; „Preisschild oder Bildschirmfoto“ bzw. „Link der Produktseite“ mit 20 pt Abstand direkt unter das Schild, 17 pt halbfett. „Beispiel“ rückt klein in die Ecke des Schilds.
- Abnahme: Schild und Anweisung wirken als eine Gruppe, darüber bleiben höchstens 90 pt leer.

**Preiswacht-D5** · 44-ich-mit-ersparnis
- Stört: Der Schalter ragt rechts etwa 2 pt über die Trennlinien und alle anderen Werte hinaus.
- Lösung: Schalter an der rechten Kante der Linien ausrichten (21 pt Seitenrand).
- Abnahme: Schalter, Haken und Pfeile enden auf derselben Senkrechten.

### Prüfer 3
| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 9 |

Gesehen: Blatt und 32 Einzelbilder (hell, dunkel, klein, größte Schrift, Französisch, langer Name).
Stark: Die Preistreppe fällt auf die gelbe Wunschlinie, die beim Treffer nachgibt. Die Linie ist zugleich der Regler. Das versteht man ohne Text.
Klarheit 8 wegen 17-anlegen-foto und 19-anlegen-foto-gelesen: Der Foto-Weg endet in „Wache anlegen“, obwohl ohne Link nichts bewacht wird. Das steht nur als kleine Zeile zwischen den Angaben.

#### Aufgaben nach Wirkung
**Preiswacht-D1 · 19-anlegen-foto-gelesen, 29-anlegen-von-hand**
- Stört: Ein Nutzer drückt „Wache anlegen“ und glaubt, der Preis werde geprüft.
- Lösung: Solange der Link fehlt, heißt der gefüllte Knopf „Link einfügen und bewachen“ (#007C83). Darunter Textknopf „Nur merken, ohne Prüfung“. Die Zeile „Ohne Link wird nicht geprüft.“ entfällt.
- Abnahme: Ohne Link steht das Wort „bewachen“ nur an dem Knopf, der den Link holt.

**Preiswacht-D2 · 17-anlegen-foto**
- Stört: „Foto“ steht als erster Reiter vor „Link“, obwohl nur der Link prüft; der leere Startbildschirm (02) stellt es richtig herum dar.
- Lösung: Reihenfolge Link, Foto, Von Hand; „Link“ ist beim Öffnen gewählt. Unter dem Foto-Schild: „Liest Name und Preis. Für die Prüfung brauchen Sie danach den Link.“, 15 pt, #526079, ersetzt „Preisschild oder Bildschirmfoto“.
- Abnahme: „Link“ ist links und aktiv; auf dem Foto-Reiter steht der Hinweis vor der Aufnahme.

**Preiswacht-D3 · 42-bezahlseite, probe-45-klein-bezahlseite, probe-18-groesste-schrift-bezahlseite**
- Stört: Unter dem Knopf steht nur die erste Abbuchung. Verlängerung und Kündigung sind auf keinem dieser Bilder zu sehen.
- Lösung: Unter dem Knopf zweite Zeile „Verlängert sich jährlich. Kündbar bis 24 Stunden vor Ablauf.“, 13 pt, #526079. Beim Monatsabo „monatlich“.
- Abnahme: Beide Zeilen stehen auch auf dem kleinen iPhone unter dem Knopf.

**Preiswacht-D4 · 07-wache-mit-problemen**
- Stört: „Ohne Link nicht geprüft“ und „Der Shop lässt die Prüfung gerade nicht zu.“ sind nur roter Text; kein Weg zur Lösung.
- Lösung: Bei Laufschuhe statt des roten Satzes „Link einfügen“ in #007C83 (15 pt halbfett, Trefferfläche 44 pt). Bei Kopfhörer „Zuletzt geprüft 20. Dez.“ in #526079. Rot bleibt nur für die ausgeschalteten Mitteilungen.
- Abnahme: Höchstens ein roter Hinweis auf dem Bild; die Zeile ohne Link bietet den Link an.

**Preiswacht-D5 · 16-detail-treffer (Markenzeichen durchziehen)**
- Stört: Auf der Startseite (04) gibt die gelbe Linie unter dem Punkt nach, in den Einzelheiten bleibt sie gerade. Der schönste Moment fehlt dort.
- Lösung: Dieselbe Mulde wie in 04 (Tiefe 14 pt, Breite 60 pt) unter dem Punkt, der Regler „75 €“ rechts bleibt auf Linienhöhe. Beim Öffnen fällt der Punkt einmal hinein (0,5 s, leichter Impuls, bei „Bewegung reduzieren“ sofort).
- Abnahme: Auf dem neuen Bild liegt der Punkt in der Mulde der gelben Linie.


# Preiswacht (LimitBell) – Funktionsprüfung Runde 10, 26.12. (zweite)
`38715eb00` gegen `998ddd0e8` · Pfade ab `Apps/Preiswacht/`, V = `Sources/Views/`. Quelltext, Tests, Protokoll und sechs Fotos gelesen, Zählung nachgebaut (`arbeit/Preiswacht/zaehlung.py`); nichts am Gerät bedient.

**Urteil: NICHT BESTANDEN. Ein mittlerer Punkt (T1), nichts Schweres, zwei kleine.** S1 bis S7 sind behoben.

## Neue Punkte
| ID | Schwere | Befund, Beleg, Ablauf | Lösung |
|---|---|---|---|
| T1 | **mittel** | **Der Titel zählt Preise als bewacht, die die App nicht prüfen kann.** `stoerung` (`Sources/Pruefstand.swift:59-71`) liest nur `lastError`, und das stimmt in drei Fällen nicht. **a) „ab“-Preis beim Anlegen:** Link holen, „Die Seite nennt nur einen ‚ab‘-Preis“, Preis eintragen, „Nur merken, ohne Prüfung“ antippen. V`AddWatchView.swift:641-651` schreibt „from“ nur an den Shop, nicht in `lastError`, und setzt `lastCheck`; darum folgt auch keine sofortige Prüfung (`:661`). Die Liste sagt gleich danach „1 Preis bewacht.“ und „zuletzt 9:41“, durchgezogene Treppe, kein Ausweg. Das hält bis zum nächsten Öffnen nach mindestens einer Stunde (oder Herunterziehen). **b) Einmal ohne Netz geöffnet:** `Sources/WatchService.swift:144,170` überschreibt „gesperrt“, „kein Preis“, „ab“ und „Ausführungen“ mit „network“. Bei zwei gesperrten von drei Preisen wird aus „1 von 3“ dann „3 Preise bewacht.“, die Zeile mit dem Ausweg verschwindet; in der Zeile steht nur „Keine Verbindung beim letzten Prüfen.“ Korrigiert erst bei der nächsten Prüfung mit Netz. **c) Zwei Shops, der lesbare wird entfernt** (V`WatchDetailView.swift:215-219`): übrig ist nur der gesperrte, gezählt wird weiter. Der eigene Test hält b) sogar als richtig fest (`Tests/WirkungTests.swift`, `testOnlyCheckedPricesCountAsWatched`, „Ohne Netz …“) | Störung aus den Shops ableiten statt aus `lastError`: `nil`, sobald ein Shop keinen Störungsgrund hat, sonst dessen Grund. Bei „network“ einen bekannten Grund (blocked, noPrice, from, variants) am Shop stehen lassen. In `save()` bei „ab“ zusätzlich `w.lastError = "from"`. Tests für a, b, c; der Test zu b muss „gesperrt“ behalten, solange die Seite nicht wieder gelesen wurde |
| T2 | klein | **Gewählte Ausführung geht verloren, wenn der Preis danach geändert wird.** V`AddWatchView.swift:641-644` speichert `variantKey` nur, wenn der Preis unverändert von der Seite kommt. Ablauf: Link holen, „256 GB“ wählen, dann Foto aufnehmen oder Preis korrigieren, „Wache anlegen“: Die Prüfung direkt danach endet bei „Mehrere Ausführungen“, die Wache zählt nicht, und man muss noch einmal wählen. Die Lücke ist alt, durch das neue Foto-Menü (S1) aber leichter zu erreichen. Die Liste zeigt „Ausführung wählen“ | `if samePage, !w.links.isEmpty { w.links[0].variantKey = variantKey }` unabhängig von `fromPage` |
| T3 | klein | **„Kein Link gefunden.“ bleibt rot stehen, obwohl inzwischen ein Link da ist.** Nach einem Foto Unsinn in die Linkzeile tippen, „Link einfügen und bewachen“, dann richtig eintippen: V`AddWatchView.swift:147` leert die Meldung nur ohne Entwurf. Der Knopf sagt schon „Wache anlegen“. Mit dem Einfügen-Knopf passiert es nicht (`:460`) | Diese Meldung bei jeder Änderung des Links leeren |

## Zählung im Titel gegen die wirkliche Prüfung
| Zustand | Ergebnis |
|---|---|
| Ohne Link | richtig: nicht gezählt, „Sie prüfen selbst · Link einfügen“, nie abgerufen (`WatchService.swift:78`) |
| Shop sperrt, kein Preis, „ab“, Ausführungen | nach einer Prüfung mit Netz richtig; sonst falsch, siehe T1 |
| Prüfung ohne Netz gescheitert, vorher lesbar | wird gezählt und wieder versucht, Hinweis steht da: vertretbar |
| Zwei Shops, einer lesbar | gezählt, richtig. Einer gesperrt, einer ohne Netz: Ergebnis hängt von der Reihenfolge der Antworten ab (mit T1 erledigt) |
| Fremde Währung | nicht gezählt, Frage in der Wache, richtig |
| Mitteilungen aus (iPhone oder Schalter in der App) | die App prüft weiter, die Zahl stimmt. Mit Plus Hinweis bei iPhone-Sperre; ohne Plus unter „Gekauft“, wenn eine Erinnerung ausfiele |
| Hintergrund verboten oder ohne Plus | Zahl bleibt, die Zeile sagt „Prüft beim Öffnen“, richtig. Eine eigene Pause je Wache gibt es nicht |

## Link, Foto, „Nur merken“; Nachtragen aus der Liste
- Link dann Foto: Link bleibt, Foto ersetzt Name, Shop und Preis; scheitert das Lesen, steht alles wieder da. Foto dann Link: Knopf wird „Wache anlegen“, geprüft wird beim Anlegen. Link gelöscht: wieder „Link einfügen und bewachen“. Andere Adresse: erst holen. Doppeltipp auf Anlegen: Das Blatt schließt, bestehendes Verhalten.
- Link aus der Liste: gültig wird gesichert und gleich geprüft, ungültig kommt eine Meldung, nichts geht verloren. Preis aus der Liste: neue Messung „von Hand“, bei gesperrtem Shop erscheint wieder der Abstand, der Ausweg bleibt. Ausführung: führt auf die Seite der Wache.

## Letzte Prüfung
S1 V`AddWatchView.swift:53,357,370`, Foto 50 · S2 `:95,212,618`, Foto 51 · S3 V`BoughtView.swift:136-140` · S4 `Models.swift:98`, Verlauf, Tiefstpreis, Kopfleiste, Shopzeile · S5 V`BoughtView.swift:41`, `WatchService.swift:257`, Foto 53 · S6 `STORE.md` in acht Sprachen, Beispiel „von Hand“ · S7 V`Unterseite.swift:22`, Name ohne Zeilengrenze.

## Funktionen, alte Daten, Bewegung
- Eigene Liste der Knöpfe des alten Stands: alle wieder verdrahtet. Geändert, nicht verloren: Ein kopierter Link wählt nicht mehr den Reiter, weil „Link“ immer vorn steht. Neu im Formular: Bild aus der Mediathek auch nach dem ersten Foto.
- Speicherfelder unverändert, alte Wachen und Käufe lesbar. Keine Anzeige hängt neu an einer Bewegung; das Ausblenden beim Anlegen gilt nur für Bildschirmfotos (V`AddWatchView.swift:122`).

## Tests und Lauf
CI 51871859683 selbst gelesen: grün im ersten Anlauf, **113 Tests, 0 Fehler**. App-Ordner (`50c15bb5a`) und `Packages` (`c7631cc2e`) sind in `6b3a09c40`, `38715eb00` und `92ee54267` gleich, Kern unverändert seit `998ddd0e8`. Fotoläufe 51872113436 und 51892772423 grün. Namen 103 → 113, keiner weg; geänderte Erwartungen folgen der neuen Vorgabe, nichts abgeschwächt. `check_strings.py`: Übersetzungen OK. Kern-Tests übersprungen. Kein Test geht durch das Sichern im Formular, darum blieben T1a und T2 unbemerkt.

**Nur am iPhone:** Menü und Kamera nach einem Link, Fenster aus der Liste, VoiceOver, echte Shops, Mitteilungen, Kauf.

## Design Runde 10 (Mittel 9/9/9/9/8)

### Prüfer 1
| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

- Leicht 9: weiß, eine große Zahl, eine Linie, ein Hauptknopf; keine Kartenstapel.
- Menschlich 9: kurze Sätze als Titel („Ihr Preis ist da.“), die Preistreppe ist Inhalt statt Schmuck.
- Eigenständig 9: Treppe plus gelbe Linie, die unter dem Punkt nachgibt, hat keine andere App des Hauses.
- Klarheit 8: Im Detail sieht der Treffer fast aus wie „noch nicht da“ (16-detail-treffer). Bei einer Seite ohne Preis widersprechen sich Hinweis und Knopf (28-anlegen-seite-ohne-preis).
- Handwerk 8: Bei größter Schrift fehlt auf der Bezahlseite der Satz zur Verlängerung (probe-18). Kleine Linien zeigen weit entfernte Ziele als nah (probe-19). Große leere Flächen im Anlegen (22, 17).

Geprüft: Blatt und 37 Einzelbilder, darunter dunkel, kleines iPhone und größte Schrift. Dunkel und klein ohne nennenswerten Mangel.

#### Aufgaben nach Wirkung
- **Preiswacht-D1 – Markenzeichen: nachgebende Linie überall beim Treffer** (Preiswacht-16-detail-treffer.jpg). Stört: Start und Willkommen feiern den Treffer mit der gelben Mulde, im Detail liegt der Punkt nur flach auf der Linie. Der wichtigste Moment verpufft nach dem Antippen.
  - Lösung: Dieselbe Mulde wie in 04-wache-treffer: Linie 3 pt #F0BE00, Mulde etwa 90 pt breit und 28 pt tief, Punkt 16 pt #007C83 darin. Diagramm dafür 40 pt höher. Das Schild „75 €“ sitzt rechts auf der geraden Linie, mindestens 12 pt neben der Mulde; dafür rückt der Punkt nach links. Beim ersten Öffnen fällt der Punkt einmal in 0,5 s, die Linie federt nach, dazu ein leichter Vibrationsstoß. Bei „Bewegung reduzieren“ sofort der Endzustand.
  - Abnahme: Auf 16 ist die Mulde deutlich sichtbar, Schild und Mulde berühren sich nicht; 08-detail-oben bleibt mit gerader Linie.
- **Preiswacht-D2 – Treffer im Detail: Kaufknopf nach oben** (Preiswacht-16-detail-treffer.jpg). Stört: Bei erreichtem Preis steht „Zu shop-c.example“ erst unter Diagramm und Shopliste, auf dem Start direkt unter der Linie.
  - Lösung: Nur im Trefferfall Reihenfolge Preis, Diagramm, Knopf (58 pt hoch), „Ich habe es gekauft“, dann „Shops“. Abstand Diagramm–Knopf 20 pt, „Ich habe es gekauft“–Shops 28 pt. Der untere Knopf entfällt.
  - Abnahme: Auf 16 steht der Knopf oberhalb der Überschrift „Shops“ und kommt nur einmal vor.
- **Preiswacht-D3 – Bezahlseite bei größter Schrift vollständig** (Preiswacht-probe-18-groesste-schrift-bezahlseite.jpg). Stört: Unter dem Knopf endet der Text bei „12,99 € pro Jahr“. „Verlängert sich automatisch bis zur Kündigung.“ (in 42 vorhanden) ist nicht zu sehen.
  - Lösung: Der Satz steht immer im festen Fuß. Platz dafür: Knopftext bei Bedienungshilfe-Größen „Gratis testen“ (einzeilig), Fußtext auf höchstens 20 pt begrenzen, Zeilen frei umbrechen, nie kürzen.
  - Abnahme: Auf probe-18 sind Abbuchungstag, Preis und Verlängerung ohne Rollen lesbar, Knopf einzeilig.
- **Preiswacht-D4 – Seite ohne Preis: ein klarer Weg** (Preiswacht-28-anlegen-seite-ohne-preis.jpg). Stört: Drei rote Zeilen wirken wie ein Fehler des Nutzers, „Wunschpreis 0“ wie eine Vorgabe, und „Nur merken, ohne Prüfung“ wirkt antippbar, obwohl noch kein Preis da ist.
  - Lösung: Hinweis in #14213D, 16 pt, höchstens zwei Zeilen: „Hier steht kein lesbarer Preis. Bitte eintragen.“ Knopf „Preis merken“, bis zur Eingabe ausgegraut (Fläche #E6EAF0, Text #55627A). Darunter 14 pt #55627A: „Dieser Shop wird nicht automatisch geprüft.“ „Wunschpreis“ erst nach der Preiseingabe zeigen, dann als gelbe Linie mit Schild wie in 26.
  - Abnahme: Auf 28 kein roter Text, keine „0“ beim Wunschpreis, Knopf sichtbar inaktiv.
- **Preiswacht-D5 – Kleine Linien ehrlich im Maßstab** (Preiswacht-probe-19-langer-name-wache.jpg, Preiswacht-03-wache.jpg). Stört: 1.284,50 € mit Ziel 100 € sieht fast so nah aus wie 119,95 € mit Ziel 99 €. Die Zeichnung widerspricht dem Text daneben.
  - Lösung: Kleine Linie 126 × 36 pt. Abstand Punkt–Ziellinie nach dem Restweg in Prozent des heutigen Preises: 0 % = 3 pt, ab 30 % = 28 pt, dazwischen gleichmäßig; die Treppe nutzt die Resthöhe. Ab 30 % die Ziellinie gestrichelt (2 pt Strich, 3 pt Lücke) als Zeichen für „weit weg“.
  - Abnahme: Auf probe-19 liegt die Ziellinie der Kopfhörer gestrichelt ganz unten, auf 03 die der Kopfhörer (noch 5 €) knapp unter dem Punkt.
- **Preiswacht-D6 – Anlegen: leere Fläche schließen** (Preiswacht-22-anlegen-link.jpg, Preiswacht-17-anlegen-foto.jpg). Stört: Das Preisschild schwebt mit rund 110 pt Leere darüber und 190 pt darunter; die Seite wirkt halb fertig.
  - Lösung: Schild auf 330 × 210 pt vergrößern, Schnur bis an die Reiterlinie führen, damit es dort hängt; Oberkante 90 pt unter den Reitern. Titel 20 pt und Unterzeile 16 pt, 28 pt unter dem Schild. Auf dem kleinen iPhone Schild 270 × 170 pt, Oberkante 56 pt.
  - Abnahme: Auf 22 und 17 berührt die Schnur die Reiterlinie, zwischen Unterzeile und Knopf bleiben höchstens 200 pt, das Schild füllt die Breite.

### Prüfer 2
Gesehen: Blatt, Vergleichsblätter start-1/start-2 und 55 Einzelbilder (klein, dunkel, größte Schrift, lange Namen, FR, PL).

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 9 |

- Leicht 9: weißer Grund, eine große Zahl, feine Linien, fast keine Kästen. Dunkel gleichwertig.
- Menschlich 9: kurze, eigene Sätze („Ihr Preis ist da.“), keine Symbolkreise, keine Kartenstapel.
- Eigenständig 9: Preistreppe und gelbe Wunschlinie, die beim Treffer nachgibt, hat keine andere App des Hauses. Keine 10, weil das Zeichen im Detail beim Treffer fehlt (16-detail-treffer).
- Klarheit 9: Zahl, Abstand, Hauptknopf in 2 Sekunden erfasst. Keine 10 wegen 28-anlegen-seite-ohne-preis.
- Handwerk 9: nichts überlappt, nichts Wichtiges abgeschnitten, auch klein und in größter Schrift. Keine 10 wegen der Kleinigkeiten in D3 bis D5.

Kein Mangel drückt eine Note unter 9. Die Aufgaben sind Feinschliff auf dem Weg zur 10.

#### Aufgaben nach Wirkung

**Preiswacht-D1 · 16-detail-treffer (Markenzeichen)**
Stört: Auf der Startseite gibt die gelbe Linie unter dem Punkt nach, im Detail bleibt sie beim selben Treffer gerade. Der schönste Moment fehlt dort.
Lösung: Beim Treffer dieselbe Mulde wie in 04-wache-treffer: Tiefe 16 pt, Breite etwa 90 pt, Mitte unter dem Punkt, Linie #EFBF04, Punkt 12 pt in #007C83. Die Mulde endet mindestens 8 pt vor dem gelben Griff; dafür den Punkt beim Treffer etwa 35 pt weiter links enden lassen. „Seit 18. Nov.“ rückt 16 pt tiefer.
Abnahme: Der Punkt liegt in der Mulde, der Griff „75 €“ sitzt auf der geraden Linie, nichts berührt sich, auch klein und in größter Schrift.

**Preiswacht-D2 · 28-anlegen-seite-ohne-preis**
Stört: Preis steht auf 0, trotzdem ist der Hauptknopf voll gefärbt. Unklar, ob man jetzt schon tippen darf. Drei rote Zeilen wirken wie ein eigener Fehler.
Lösung: Text kürzen auf „Kein Preis lesbar. Bitte eintragen, der Link bleibt gespeichert.“, 15 pt in #4F5D73 statt Rot. Knopf bis zur Eingabe von Preis und Wunschpreis blass: Fläche #E4EAF3, Schrift #4F5D73. Danach #007C83 mit weißer Schrift.
Abnahme: Bei Preis 0 ist der Knopf blass, der Hinweis höchstens zwei Zeilen und nicht rot, das Preisfeld ist der auffälligste Punkt.

**Preiswacht-D3 · 12-detail-gerollt, probe-60-groesste-schrift-detail-gerollt**
Stört: Nach der letzten Zeile im Preisverlauf stehen zwei Trennlinien mit leerem Streifen dazwischen; sieht aus wie eine fehlende Zeile.
Lösung: Untere Linie nach „18. Nov.“ entfernen, 28 pt Abstand, dann nur die Linie über „Versand“.
Abnahme: Zwischen „93,90 €“ und „Versand“ ist genau eine Linie zu sehen.

**Preiswacht-D4 · probe-10-groesste-schrift-treffer**
Stört: „inkl. 4,90 € Versand“ steht unter dem Knopf, getrennt vom Preis, zu dem es gehört.
Lösung: Reihenfolge Preis, Versandzeile, Ersparnis, Knopf, Treppe. Abstand Versandzeile zu Preis 4 pt; Treppe notfalls 30 pt niedriger.
Abnahme: Versandzeile direkt unter „75 €“, Knopf weiterhin ganz ohne Rollen sichtbar.

**Preiswacht-D5 · probe-14- und probe-59-groesste-schrift (Gekauft, Einzelheiten)**
Stört: „30 € zurückholen“ wird in größter Schrift fett und klein und gleicht der Überschrift; die leichte große Zahl geht verloren.
Lösung: Auf zwei Zeilen teilen: „30 €“ leicht in der Größe von „76,90 €“ (probe-08), darunter „zurückholen“ halbfett 28 pt, beide #12213A. Ebenso „129 € heute“ in probe-58.
Abnahme: Der Betrag ist das größte Element der Seite, der Knopf „Erstattung anfragen“ bleibt ohne Rollen sichtbar.

### Prüfer 3
Gesehen: 29 Einzelbilder hell, 3 dunkel, 5 klein, 7 größte Schrift, 2 mit langem Namen/Französisch (zusammen 46), danach das Blatt und beide Vergleichsblätter.

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

- **Leicht/modern 9:** weißer Grund, eine große Zahl, eine Linie, ein Hauptknopf. Keine Kartenstapel.
- **Menschlich 9:** Preistreppe, gelbe Wunschlinie und Preisschild sind aus dem Thema gedacht.
- **Eigenständig 9:** Treppe, die die gelbe Linie eindrückt, hat keine andere App des Hauses. Sie trägt Einstieg, Liste, Treffer und Menüsymbol.
- **Klarheit 9:** Preis, Abstand zum Wunschpreis und nächster Schritt sind sofort lesbar.
- **Handwerk 8:** Der Treffer verliert auf der Einzelseite sein Zeichen: In `04-wache-treffer` gibt die Linie nach, in `16-detail-treffer` bleibt sie flach und sieht fast aus wie `08-detail-oben`. Dazu Lücken bei größter Schrift (D2, D3).

#### Aufgaben nach Wirkung
**Preiswacht-D1 (Markenzeichen) – `16-detail-treffer`**
Stört: Der wichtigste Moment der App ist nach dem Antippen verschwunden.
Lösung: Dieselbe Mulde wie in `04`: Linie #EFBF00, 4 pt, Tiefe 36 pt, Breite rund 130 pt, Mitte unter dem Preispunkt. Punkt 16 pt, #007C83, liegt in der Mulde. Damit sie vor dem Griff „75 €“ endet, Punkt bei Treffer auf etwa 55 % der Breite setzen; der Griff bleibt auf Linienhöhe. „Seit 18. Nov.“ 12 pt unter den tiefsten Punkt. Beim Öffnen gibt die Linie einmal in 0,5 s nach, bei „Bewegung reduzieren“ steht sie sofort.
Abnahme: `16` zeigt die Mulde, `08` die gerade Linie; Griff und Datum berühren sie nicht.

**Preiswacht-D2 – `probe-18-groesste-schrift-bezahlseite`**
Stört: Unter dem Knopf fehlt „Verlängert sich automatisch bis zur Kündigung.“, das in `42` dort steht.
Lösung: Satz auch bei größter Schrift fest unter dem Knopf zeigen. Platz schaffen: Knopftext „7 Tage gratis“ einzeilig, Fußtext auf höchstens 17 pt begrenzen, untere Leerfläche auf 12 pt über dem sicheren Rand kürzen.
Abnahme: Datum, Betrag und Verlängerung sind ohne Rollen vollständig lesbar.

**Preiswacht-D3 – `probe-10-groesste-schrift-treffer`**
Stört: „inkl. 4,90 € Versand“ steht unter dem Knopf, getrennt vom Preis, und wirkt wie eine Knopf-Erklärung. In `probe-11` steht es richtig.
Lösung: Reihenfolge Preis, Ersparnis, Versand, 16 pt Abstand, Knopf, Verlauf.
Abnahme: Versand steht direkt unter der Ersparnis und über dem Knopf.

**Preiswacht-D4 – `28-anlegen-seite-ohne-preis`**
Stört: Drei rote Zeilen begrüßen den Nutzer wie ein Fehler von ihm; darunter wartet ein nacktes Feld „0“.
Lösung: Eine Zeile in #14213D, 17 pt halbfett: „Preis bitte selbst eintragen.“ Darunter 15 pt, #51607A: „Die Seite zeigt keinen lesbaren Preis. Der Link bleibt gespeichert.“ Kein Rot.
Abnahme: Kein roter Text mehr, erste Zeile sagt, was zu tun ist.

**Preiswacht-D5 – `12-detail-gerollt`**
Stört: Unter der letzten Preiszeile stehen zwei Trennlinien im Abstand von rund 26 pt, dazwischen eine leere Zeile.
Lösung: Linie nach dem letzten Preis entfernen, 28 pt Abstand, dann eine Linie über „Versand“.
Abnahme: Zwischen „93,90 €“ und „Versand“ steht genau eine Linie; gleich in `10-detail-ohne-link`.


# Preiswacht (LimitBell) – Funktionsprüfung Runde 11, 26.12. (dritte)
`c404dcb18` (Fotos `e3eb92253`) gegen `38715eb00` · Pfade ab `Apps/Preiswacht/`, V = `Sources/Views/`. Quelltext, Tests, Protokoll und sechs Fotos gelesen, Prüfstand, Alarm und Kaufknopf nachgebaut (`arbeit/Preiswacht/nachbau.py`); nichts am Gerät bedient.

**Urteil: BESTANDEN. Nichts Schweres, nichts Mittleres, drei kleine Punkte. Alle drei gab es schon im vorigen Stand, diese Runde hat nichts verschlechtert.** T1, T2 und T3 sind behoben.

## Offene Punkte
| ID | Schwere | Befund, Beleg, Ablauf | Lösung |
|---|---|---|---|
| U1 | klein | **Der Kaufknopf kann zu einem anderen Shop führen als zu dem, dessen Preis groß dasteht.** `settle` nimmt nur Shop-Preise der letzten drei Tage (`Sources/WatchService.swift:215-217`), `bestLink` hinter dem Knopf kennt diese Grenze nicht (`Sources/Models.swift:253-262`). Ablauf: Shop A 70 €, Shop B 74 €, Ziel 75 €; A sperrt danach die Prüfung. Ab dem vierten Tag zeigt die App 74 € (von B) und „Ihr Preis ist da“, der Knopf heißt aber „Zu A“, und A steht mit alten 70 € fett oben. Im Nachbau an Tag 4 und 10 bestätigt. Beim Shop steht der Hinweis „lässt die Prüfung nicht zu“, auf dem Start nichts | `bestLink` und die Reihenfolge der Shops dieselbe Drei-Tage-Grenze geben, am besten eine gemeinsame Regel mit `settle` |
| U2 | klein | **Die Zahl am Reiter „Wache“ zählt anders als Titel und Zeile.** V`RootView.swift:17-19` prüft nur den Abstand, Titel und Seite fragen `status(w) == .reached`. Ist der Shop zum Wunschpreis ausverkauft, steht „1“ am Reiter, die Wache sagt „nicht lieferbar“, und eine Meldung kam zu Recht nicht. Gleiche Ursache: Diese Wache kann ganz oben stehen (`Models.swift:487-491`); der Titel liest nur die oberste (V`WatchListView.swift:59`), ein echter Treffer darunter fehlt dann im Titel und hat keinen großen Kaufknopf. Seine Zeile sagt es weiterhin | Am Reiter `status($0) == .reached` zählen; in `closestFirst` echte Treffer vor nicht lieferbare Wachen stellen |
| U3 | klein | **Ein Rest-Vorschlag bleibt als Wunschpreis stehen, wenn der Preis Ziffer für Ziffer gelöscht wird.** `Sources/Eingabe.swift:85-89` tut bei leerem Preis nichts. Ablauf: Link geholt, 284 €, Preis mit der Löschtaste leeren: Der letzte Vorschlag galt „2“, in der Zeile Wunschpreis steht jetzt 1,80 statt „Freiwillig“. „Wache anlegen“ geht, der Shop liefert wieder 284 €, das Ziel bleibt 1,80 €, eine Meldung käme nie. Sichtbar ist es im Formular und in der Wache | Ohne Preis und ohne eigene Eingabe `target` und `autoTarget` leeren, dazu ein Test |

## Letzte Prüfung
- **T1 behoben, a, b und c.** `Watch.befund` (`Models.swift:217-221`) wird aus allen Shops abgeleitet. a) Das Formular sichert den Grund am Shop (`Eingabe.swift:211`). b) Ohne Netz bleibt ein bekannter Grund stehen (`Models.swift:47-49`), und es wird beim nächsten Öffnen gleich wieder versucht. c) Folgt aus der Ableitung.
- **T2 behoben** (`Eingabe.swift:210`): Die Ausführung bleibt auch bei eigenem Preis oder Foto, an einer anderen Adresse gilt sie nicht. **T3 behoben** (`Eingabe.swift:26-31`).

## Sagt noch eine Stelle etwas anderes?
- Titel, Zeile, Einzelseite und VoiceOver lesen dieselbe Ableitung; `lastError` wird nirgends mehr geschrieben. Zum Prüfstand kein Widerspruch gefunden, beim Treffer weicht nur die Zahl am Reiter ab (U2). Ein Widget hat die App nicht. Öffnen, Herunterziehen, Hintergrund und Teilen gehen durch dieselbe Prüfung.
- Nachbau, 1 bis 3 Shops, sieben Zustände, jede Reihenfolge: 2.163 Abläufe, 0 Abweichungen. Nie ein Alarm bei einer Wache, die als ungeprüft gilt, nie ein lesbarer Shop unter dem Ziel ohne Alarm.
- **Alte Daten:** Speicherfelder unverändert. Mit Shop-Liste gilt der Grund am Shop, auch wo die alte Fassung ihn verdeckt hatte; ohne Shop-Liste gilt der alte Grund weiter und wandert beim Übernehmen mit; ohne Link zählt er nicht.
- **Fremde Währungen: kein stiller Alarmverlust.** Shops mit fremder Währung lösten schon vorher nie einen Alarm aus (`sameCurrency` in `settle`, unverändert). Neu ist nur die ehrliche Anzeige: nicht mehr „bewacht“, Grund und „Preis eintragen“ stehen dabei. Neben einem lesbaren Shop der eigenen Währung läuft der Alarm wie bisher.

## Formular alt gegen neu
- Holen, andere Adresse, noch einmal versuchen, Ausführung wählen oder Blatt wegwischen, Foto davor und danach, Foto misslungen, von Hand, Einfügen, Reiterwechsel, Preis, Währung, Versand und Wunschpreis Zeile für Zeile verglichen: gleiches Ergebnis bis auf die gewollten Änderungen. Bei Seiten ohne lesbaren Preis ist der Knopf bis zur Preiseingabe gesperrt; früher entstand dort eine Wache ohne Preis.
- Abbrechen verwirft alles wie bisher. Nach dem Sichern schließt das Blatt wie bisher; ein Doppeltipp ist nur gelesen, nicht am Gerät versucht. Bestehende Wachen werden auf ihrer eigenen Seite bearbeitet, nicht hier; dort unverändert.
- **„Freiwillig“ ohne Eingabe:** Mit Preis wird der an der Linie gezeigte Vorschlag gesichert (10 % unter Preis plus Versand). Ohne Preis wird nichts gesichert, und mit dem ersten gelesenen Preis setzt die App denselben Vorschlag (`WatchService.swift:230`). Ausnahme: U3.

## Treffer
- Genau am Ziel mit Versand (70,10 + 4,90 = 75): Treffer und eine Meldung. Ein Cent darüber: kein Treffer, die Mulde ist weg, der Knopf rückt nach unten. Wieder genau 75: neue Meldung. Ausverkauft oder gekauft: keine Mulde.
- Kaufknopf auf der Einzelseite genau einmal, Griff auf der geraden Linie (Fotos 16, probe-62, probe-63). Das Bild hängt an keiner Bewegung.

## Funktionen, Tests, Lauf
- Eigene Liste der Knöpfe des alten Stands: alle wieder verdrahtet, keiner fehlt.
- CI 51953956693 selbst gelesen: grün im ersten Anlauf, **128 Tests, 0 Fehler**. Der Lauf steht auf `adab148ca`; App-Ordner (`4ece243cb`) und `Packages` (`c7631cc2e`) sind dort, in `c404dcb18` und in `e3eb92253` gleich, abweichend nur CI-Dateien und Skripte. Kern unverändert. Fotolauf 51954109503 grün.
- Testnamen 113 → 128, keiner weg, nichts abgeschwächt; der falsche Netz-Test verlangt jetzt „gesperrt“. `check_strings.py`: Übersetzungen OK. Kern-Tests übersprungen.

**Nur am iPhone:** Ziehen über die Trefferschwelle, Doppeltipp, VoiceOver gehört, echte Shops, Mitteilungen, Hintergrund, Kauf.

## Design Runde 11 (Mittel 9/9/9/8/8)

### Prüfer 1
Grundlage: Blatt, Vergleichsblätter und 43 Einzelbilder (hell, dunkel, kleines iPhone, größte Schrift, langer Name).

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 9 |

- leicht/modern 9: weißer Grund, eine große Zahl, eine Linie, ein Hauptknopf; Listen nur mit Haarlinien.
- menschlich 9: Treppe und Preisschild sind aus dem Thema gezeichnet, keine Karten- oder Symbolkästchen-Reihen.
- eigenständig 9: Die gelbe Linie, die unter dem Preis nachgibt (01, 04, 16), hat keine andere App des Hauses.
- Klarheit 8: In 28 und 51 wurde der Link gelesen, der einzige große Knopf heißt aber "Nur merken, ohne Prüfung" und ist gesperrt. In 51 ist der nötige Schritt "Ausführung wählen" nur eine kleine Textzeile, in 28 steht das Wichtigste (Wunschpreis) als "Freiwillig" unten.
- Handwerk 9: In den gesichteten Bildern überlappt nichts; dunkel, klein und größte Schrift sind sauber gelöst. Rest ist Feinschliff.
**Preiswacht-D1 · 51-anlegen-ausfuehrung-offen** – Der nächste Schritt ist versteckt, der gesperrte Knopf nennt das Falsche.
Lösung: Solange keine Ausführung gewählt ist, Hauptknopf unten "Ausführung wählen", voll #007C84, Schrift weiß, Höhe wie bisher. Darunter Textknopf "Preis selbst eintragen". Kleine Textzeile "Ausführung wählen" und die große graue 0 samt EUR entfallen; Hinweis kürzen auf "Mehrere Ausführungen gefunden." (17 pt, #14213D).
Abnahme: Genau ein farbiger Knopf, er heißt "Ausführung wählen"; keine graue 0, kein "Nur merken" sichtbar.
**Preiswacht-D2 · 28-anlegen-seite-ohne-preis** – Link ist da, Knopf sagt trotzdem "ohne Prüfung"; ohne Eingabe wirkt der Weg zu Ende.
Lösung: Titelzeile "Preis nicht lesbar. Was kostet es heute?" (17 pt halbfett) direkt über dem Eingabefeld, Etikett "Preis heute" entfällt. "Wunschpreis" als erste Zeile unter dem Preis, Platzhalter "Ab wann melden?" statt "Freiwillig". Knopf "Preis eintragen": gesperrt #E4EBF4 mit Schrift #4A5872, nach Eingabe #007C84 mit weißer Schrift. Darunter 13 pt #4A5872, was danach mit dem Link geschieht (nur zusagen, was die App wirklich tut).
Abnahme: "Nur merken, ohne Prüfung" kommt bei vorhandenem Link nicht mehr vor; Wunschpreis steht direkt unter dem Preis.

**Preiswacht-D3 · 44-ich-mit-ersparnis (Markenzeichen)** – Die schönste Idee der App, die nachgebende Linie, fehlt dort, wo der Erfolg steht; die Seite wirkt wie gewöhnliche Einstellungen.
Lösung: Unter "18,90 €" ein 96 pt hohes Band ohne Rahmen über die volle Breite: gelbe Linie #EFBF04, 3 pt, von Rand zu Rand. Jeder Kauf ist eine Mulde mit Punkt #007C84 (12 pt), Tiefe nach Ersparnis (12–48 pt), höchstens die letzten 5 Käufe. Unter der jüngsten Mulde "Stehleuchte −18,90 €", 13 pt, #14213D. Tippen auf einen Punkt öffnet den Kauf. Erklärsatz auf eine Zeile kürzen: "Erster Preis minus Kaufpreis". Ohne Kauf gerade Linie. Größte Schrift: Band 64 pt, Beschriftung darunter.
Abnahme: Auf "Ich" ist ohne Rollen eine gelbe Linie mit mindestens einer Mulde samt Punkt und Beschriftung zu sehen; Ersparnis-Text einzeilig.

**Preiswacht-D4 · 03-wache, 05-wache-erster-preis-gratis** – Die große Treppe hat keinerlei Beschriftung; Startpreis und Zeitraum sieht man erst auf der Einzelseite.
Lösung: Über dem Anfang der Treppe "93,90 € · 18. Nov.", 13 pt, #4A5872, linksbündig bei 20 pt, 6 pt Abstand zur Linie. Direkt über der gelben Linie links "Ihr Preis", 13 pt, #7A5600. Keine Achsen, kein Raster. "inkl. 4,90 € Versand" bleibt.
Abnahme: Startpreis mit Datum und "Ihr Preis" stehen am Bild, ohne die Treppe zu berühren, auch auf dem kleinen iPhone.

**Preiswacht-D5 · 08-detail-oben, probe-20-langer-name-detail** – Vor dem Ziel ruft der volle Knopf zum Kauf, obwohl die App zum Warten da ist; er sieht aus wie beim Treffer (16).
Lösung: Vor dem Ziel "Zu shop-c.example" als Umrissknopf: Grund weiß, Rand 1,5 pt #007C84, Schrift #007C84, 52 pt hoch. Gefüllt nur beim Treffer. Dunkel: Rand und Schrift #3CC8D8. Reihenfolge und übrige Texte bleiben.
Abnahme: 08 zeigt Umriss, 16 zeigt voll gefüllt; die gelbe Marke ist in 08 die stärkste Fläche des Inhalts.

**Preiswacht-D6 · 22-anlegen-link, 17-anlegen-foto** – Das Schild schwebt, darunter rund 190 pt leer; der Block wirkt nicht zugeordnet.
Lösung: Schild von etwa 280 auf 320 pt Breite vergrößern, Schrift darauf im selben Verhältnis; Schild samt zwei Textzeilen genau mittig zwischen Reiterlinie und Hauptknopf. Faden beginnt an der Reiterlinie unter dem aktiven Reiter, sodass das Schild daran hängt (Linie 2 pt, #98A2B5).
Abnahme: Faden berührt die Reiterlinie; Abstand über und unter dem Block weicht höchstens 16 pt ab; nichts beschnitten auf dem kleinen iPhone.

### Prüfer 2
Gesehen: Blatt, 70 Einzelbilder (hell, dunkel, kleines iPhone, größte Schrift, Französisch, Polnisch), start-1 und start-2.

| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

- **leicht/modern 9:** Weißer Grund, eine große Zahl, eine Treppe, ein Hauptknopf. Dunkel gleichwertig.
- **menschlich 9:** Keine Kartenstapel, keine Symbolkästchen, kurze Titel mit Aussage („Ihr Preis ist da.“).
- **eigenständig 9:** Preistreppe und gelbe Grenze, die beim Treffer nachgibt, hat keine andere App des Hauses. Sie trägt Start, Verlauf und Menüzeichen.
- **Klarheit 8:** Die Hauptwege sind sofort klar. Mängel: Bei mehreren Ausführungen ist der nötige Schritt nur ein kleiner Textlink (51-anlegen-ausfuehrung-offen); ein Kauf ohne Link bietet auf der Seite keinen Weg zum Link (52-gekauft-ohne-link).
- **Handwerk 8:** Klein und in größter Schrift nichts abgeschnitten. Mängel: Schreibmarke läuft in die Beschriftung (31-preis-eintragen, probe-55); beim Lesen des eigenen Fotos steht weiter „Beispiel 84,90 €“ (18-anlegen-foto-wird-gelesen).

#### Aufgaben nach Wirkung

**Preiswacht-D1 · 51-anlegen-ausfuehrung-offen.** Verlangt ist „Bitte wählen“, ins Auge fallen aber die große 0 mit Schreibmarke und der graue Knopf „Nur merken, ohne Prüfung“.
Lösung: Solange nichts gewählt ist, entfallen Preisfeld, Währung, Versand, Wunschpreis und der graue Knopf. Unter dem Satz (17 pt, #14213A) stehen nur Produkt, Shop und Link. Unten fester Hauptknopf „Ausführung wählen“, 56 pt hoch, #007C82, weiße Schrift; darunter Textknopf „Preis selbst eintragen“, 17 pt, #007C82. Dieser blendet das bisherige Formular ein.
Abnahme: genau ein gefüllter Knopf, er heißt „Ausführung wählen“; keine 0 im Bild.

**Preiswacht-D2 · 18-anlegen-foto-wird-gelesen, 25-anlegen-link-wird-geholt (Markenzeichen).** Während das eigene Foto gelesen wird, zeigt das Schild einen fremden Beispielpreis; das wirkt wie ein falsches Ergebnis. Der Wartemoment nutzt die nachgebende Linie nicht.
Lösung: „Beispiel“ und „84,90 €“ entfallen beim Lesen. Im Schild erscheint das eigene Foto, gefüllt beschnitten, Ecken 16 pt, gleiche Neigung; beim Link bleibt der Shopname. Die gelbe Linie (#EFBE00, 3 pt) wird zur Warteanzeige: eine 10 pt tiefe Mulde mit Punkt (#007C82, 10 pt) wandert in 1,2 s von links nach rechts und zurück. Bei „Bewegung reduzieren“ steht die Mulde mittig still. Drehrad im grauen Feld entfällt, der Text bleibt. Ist der Preis da, wird die Linie gerade und der Preis steht darüber.
Abnahme: in Bild 18 eigenes Foto statt „Beispiel 84,90 €“; in 18 und 25 Mulde mit Punkt, kein Drehrad.

**Preiswacht-D3 · 52-gekauft-ohne-link.** „Ohne Link nicht geprüft“ nennt das Problem, die Lösung fehlt; darunter bleibt viel leer.
Lösung: Unter „Rückgabe bis“, mit 24 pt Abstand, Hauptknopf „Shop-Link hinzufügen“, 56 pt hoch, #007C82, volle Breite, wie in 10-detail-ohne-link. Der Preisverlauf mit nur einem Eintrag entfällt, „Kauf hinzufügen“ bleibt Textknopf. Bild auf 90 pt Höhe kürzen.
Abnahme: Knopf „Shop-Link hinzufügen“ ohne Rollen sichtbar, auch auf dem kleinen iPhone.

**Preiswacht-D4 · 31-preis-eintragen, probe-55-groesste-schrift-preis-eintragen.** Die Schreibmarke ist viel höher als die Ziffern, schneidet in „Preis heute“ und klebt an der 2.
Lösung: Marke auf Ziffernhöhe begrenzen (rund 50 pt, 3 pt breit, #007C82), wie im leeren Feld (33-kauf-hinzufuegen). 4 pt Abstand zur letzten Ziffer, mindestens 8 pt zur Beschriftung.
Abnahme: Marke endet oben und unten mit den Ziffern und berührt keinen Buchstaben, auch in größter Schrift.

**Preiswacht-D5 · 28-anlegen-seite-ohne-preis, probe-53.** Oben steht „der Link bleibt gespeichert“, der einzige Knopf ist grau und sagt „Nur merken, ohne Prüfung“. Man weiß nicht, was fehlt.
Lösung: Text „Kein Preis lesbar. Tragen Sie den Preis von heute ein.“ Der Knopf heißt ohne Eingabe „Preis eintragen“ (gefüllt, #007C82) und setzt die Schreibmarke ins Preisfeld. Mit Eingabe heißt er „Preis merken“; darunter 15 pt, #53627A: „Dieser Shop wird nicht automatisch geprüft.“
Abnahme: kein grauer Knopf mehr; der Knopf nennt den nächsten Schritt.

### Prüfer 3
Farbwerte vom Bild geschätzt, vorhandene Farben der App verwenden. Einzeln geöffnet: 67 Bilder (Einstieg, Wache, Anlegen, Detail, Gekauft, Bezahlseite, Ich; dunkel, klein, größte Schrift, französisch, polnisch, langer Name), danach das Blatt und beide Vergleichsblätter.

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

- **Leicht 9:** Weißer Grund, eine große Zahl, eine Linie, ein Hauptknopf. Keine Kartenstapel. Dunkel gleichwertig.
- **Menschlich 9:** Treppe und gelbe Linie tragen die App von `01` bis zur Bezahlseite. Kurze, klare Überschriften, keine Schmuck-Symbole.
- **Eigenständig 9:** Die Delle in der gelben Linie (`04`, `16`) und die Klammer „30 € zurückholen“ (`34`) hat keine andere App auf den Vergleichsblättern.
- **Klarheit 9:** „noch 1,90 € bis 75 €“ versteht man sofort; der nächste Schritt ist auf jedem Hauptbild eindeutig.
- **Handwerk 8:** In `31-preis-eintragen` läuft der Eingabestrich in die Beschriftung „Preis heute“ und klebt an der Ziffer, in `probe-55` (größte Schrift) noch deutlicher. In `41` steht oben „Akku-Staubsauger · 30 €“, das liest sich als Kaufpreis. Größte Schrift, kleines iPhone und lange Namen sind sonst sauber.

#### Aufgaben nach Wirkung

**Preiswacht-D1 · `31-preis-eintragen`, `probe-55` · Eingabestrich stößt an.** Der Strich ist rund 80 pt hoch, ragt in „Preis heute“ und berührt die 2.
Lösung: Strich auf Ziffernhöhe begrenzen (rund 52 pt, bei größter Schrift rund 72 pt), 2 pt breit, #007C80, 4 pt Abstand rechts der letzten Ziffer. Abstand Beschriftung zu Ziffern mindestens 8 pt.
Abnahme: Zwischen Strich, Beschriftung und Ziffer ist auf beiden Bildern überall Weiß zu sehen.

**Preiswacht-D2 · `41-kauf-einzelheiten-gerollt` · Irreführende Kopfzeile.** „Akku-Staubsauger · 30 €“ wirkt wie der Preis des Geräts.
Lösung: „Akku-Staubsauger · 30 € zurück“, 17 pt halbfett, eine Zeile. Wird es zu lang, kürzt nur der Name mit „…“, nie der Betrag.
Abnahme: Neben dem Betrag steht immer „zurück“. Bei `12` (Wache) bleibt der reine Preis.

**Preiswacht-D3 · `18-anlegen-foto-wird-gelesen` · Beispiel statt eigenem Foto.** Während das eigene Preisschild gelesen wird, steht dort weiter „Beispiel 84,90 €“. Man fragt sich, ob das richtige Bild angekommen ist.
Lösung: Das aufgenommene Foto füllt das vorhandene Schild (gleiche Neigung, gleicher Umriss, Ecken 16 pt). „Beispiel“, Beispielpreis und Beispiel-Unterstrich fallen weg. Knopfzeile bleibt.
Abnahme: In `18` ist das eigene Foto im Schild zu sehen, kein „84,90 €“ und kein „Beispiel“.

**Preiswacht-D4 · `18` → `19` · Markenzeichen: aus dem Schild wird die Wache.** Schild und gelbe Linie stehen heute nebeneinander, der Übergang ist verschenkt.
Lösung: Beim Lesen wandert eine gelbe Linie (#EFBF04, 3 pt) einmal je 1,2 s über das Foto. Ist der Preis erkannt, bleibt sie unter ihm stehen, das Schild blendet in 0,25 s aus, und dieselbe Linie gleitet in 0,45 s an die Stelle der Wunschpreis-Linie; erst dann erscheint der Griff „255 €“. Beim Link-Weg (`25` → `26`) ebenso mit dem Unterstrich des Shopnamens. Bei „Bewegung reduzieren“ nur überblenden.
Abnahme: Zwischenbild zeigt genau eine gelbe Linie zwischen Schild und Endlage, nie zwei; Endbild ist gleich `19` bzw. `26`.

**Preiswacht-D5 · `28-anlegen-seite-ohne-preis`, `50` · Grauer Knopf klingt nach Scheitern.** Der Link ist da, trotzdem steht dort nur „Nur merken, ohne Prüfung“, grau und ohne Hinweis, was fehlt.
Lösung: Solange der Preis 0 ist, heißt der graue Knopf „Preis eintragen“ und setzt beim Tippen den Eingabestrich in das Preisfeld. Nach der Eingabe Knopf in #007C80: „Preis merken“; darunter 13 pt #55637A: „Diesen Shop kann LimitBell nicht prüfen.“ Kann der Shop geprüft werden (`50`), heißt er „Wache anlegen“.
Abnahme: Leeres Preisfeld zeigt „Preis eintragen“; mit Preis ist der Knopf grün, der Prüf-Hinweis steht nur bei nicht prüfbarem Shop.

**Preiswacht-D6 · `40-kauf-einzelheiten` · Prüfzeile doppelt.** „Prüft auch im Hintergrund · zuletzt 8:10“ steht unter dem Titel und nochmals unter „Shops“.
Lösung: Die Zeile unter dem Titel entfällt, die Zahl rückt 24 pt nach oben (Aufbau dann wie `08`).
Abnahme: Die Zeile kommt auf `40` genau einmal vor, unter „Shops“.


# Preiswacht (LimitBell) – Funktionsprüfung Runde 12, 27.12.
`d5ca24fd1` (Fotos `aabb71f2c`) gegen `c404dcb18` · Pfade ab `Apps/Preiswacht/`, V = `Sources/Views/`. Quelltext, Tests, Protokoll und zehn Fotos gelesen; Preiseingabe, Formular und Alarm mit dem echten Code unter Linux laufen lassen (`arbeit/Preiswacht/pruefung.swift`). Nichts am Gerät bedient.

**Urteil: BESTANDEN. Nichts Schweres, nichts Mittleres, fünf kleine Punkte.** V1 ist neu, V2 betrifft einen neuen Knopf, V3 bis V5 gab es schon vorher. U1, U2 und U3 sind behoben.

## Offene Punkte
| ID | Schwere | Befund, Beleg, Ablauf | Lösung |
|---|---|---|---|
| V1 | klein, neu | **Eine Wache ohne Produktnamen kann ganz namenlos werden.** Mit Link geht das Sichern jetzt ohne Namen (`Sources/Eingabe.swift:100-103`), der Name ist dann der Shop (V`WatchListView.swift:245`). Ablauf: Von Hand, nur Preis und Link, Shop sperrt die Prüfung, später „Shop entfernen“: Name und Shop sind leer (nachgestellt), in Liste und Kopf steht nichts. Außerdem heißen zwei solche Wachen beim selben gesperrten Shop gleich, und umbenennen kann man nirgends | Beim Sichern den Shopnamen aus dem Link in das leere Feld `shop` schreiben. Dazu auf der Seite der Wache eine Zeile „Produkt“ zum Ändern |
| V2 | klein | **„Shop-Link hinzufügen“ auf der Seite des Kaufs endet stumm, wenn die Eingabe kein Link ist.** Das Fenster geht zu, sonst passiert nichts (V`WatchDetailView.swift:503-507`). Der Knopf steht dort neu (Zeile 313 und 315). In der Liste „Gekauft“ sagt derselbe Knopf richtig „Kein Link gefunden“ (V`Hinweise.swift:47-56`). Bei Wachen ist es seit früher so | Auf der Einzelseite denselben Baustein `Behebung` benutzen |
| V3 | klein, alt | **„Gekauft“ sagt „Prüft beim Öffnen“, obwohl der Shop noch auf die Wahl der Ausführung wartet.** `gescheitert` kennt „mehrere Ausführungen“ und „ab“-Preis nicht (`Sources/Pruefstand.swift:55, 84-88`). Ablauf: Kauf ohne Link, neuer Knopf, Link einer Seite mit mehreren Ausführungen: Der Knopf verschwindet, kein Hinweis folgt. Erst auf der Seite des Kaufs steht „Ausführung wählen“ | Unter der Karte wie auf „Wache“ die Zeile mit Grund und Ausweg zeigen (`StoerungsZeile`) |
| V4 | klein, alt | **Eingefügtes „1.299 €“ wird bei Region Schweiz oder USA zu 1,30, „1,299“ bei Region Deutschland auch** (`Sources/PriceFetcher.swift:292-297`, so gewollt und mit Test belegt). Faktor 1000, aber sofort sichtbar: „noch 0,20 € bis 1,10 €“. Beim Tippen nur, wenn jemand das Dezimalzeichen seiner Region als Tausenderzeichen benutzt | Drei Ziffern nach einem Zeichen immer als Tausender lesen, außer nach führender 0: Shop-Preise haben keine drei Nachkommastellen |
| V5 | klein, alt | **Lässt sich ein Bild aus der Mediathek nicht laden** (etwa nur in iCloud, kein Netz), passiert nichts: `try?` ohne Meldung (V`AddWatchView.swift:105`) | Im Fehlerfall `add.failed` zeigen |

## Letzte Prüfung
- **U1 behoben:** eine Regel `Watch.zaehlt` für Preis, Alarm, Reihenfolge und Knopf (`Sources/Models.swift:121-124, 267-270`). **U2 behoben:** Reiter und Titel fragen beide `status == .reached`, Treffer stehen oben. **U3 behoben:** Ohne Preis kein Vorschlag, auch nach einem neuen Foto.
- Neu im Alarm: Nennt der günstigste Shop nur noch „ab“ oder mehrere Ausführungen, gilt sofort der nächste. Liegt der am Ziel, kommt die Meldung; derselbe Preis meldet nicht zweimal.

## Preisfeld (Anlegen, Preis eintragen, Kauf eintragen)
- 84.630 Schreibweisen mit dem echten Code, je mit Komma- und Punkt-Region: getippt, mit Tausendern, Leerzeichen, Schweizer Apostroph (gerade und rund), „1’299.–“, halb getippt. **Nie Faktor 100 falsch, Faktor 1000 nur bei V4.** Anfangswert und Feld stimmen für 40.000 Beträge überein.
- Größter Betrag 9.999.999,99. „0“ und alles ab 10 Millionen gelten als kein Preis, „Fr. 49.90“ mit Punkt im Kürzel auch (wie bisher); der Knopf bleibt dann bei „Preis eintragen“ oder ist gesperrt. Ist der Shop lesbar, zählt dessen Preis.
- Der Wert liegt im Formular, nicht im Feld: Reiterwechsel, Foto und Neuzeichnen verlieren ihn nicht. Tastatur auf und zu ist nur gelesen. Offen: Verschwindet das Feld bei offener Tastatur (Von Hand → Link), könnte sie beim Zurückwechseln von selbst wieder aufgehen.

## Knopf, Wunschpreis, Währung, Foto, Kauf
- 4.000 zufällige Bedienungen mit je 14 Schritten gegen eigenen Nachbau, 297.634 Einzelprüfungen, **0 Abweichungen**: „Wache anlegen“ steht nur, wo die App danach selbst prüft oder (ohne Netz, noch nicht geholt) es gleich versucht; „Preis merken“ nur mit Preis und mit Begründung; „Preis eintragen“ und „Ausführung wählen“ sind nie gesperrt und haben immer ihr Ziel auf der Seite.
- **Wunschpreis:** Ein eigener bleibt beim Tippen, Löschen, neuen Foto und anderen Link. Leer oder unlesbar gilt der gezeigte Vorschlag, und genau der wird gesichert. Ohne Preis wird keiner gesichert, er kommt mit dem ersten gelesenen Preis.
- **Ohne Namen:** Liste, Kopf, Mitteilung und VoiceOver zeigen den Shop, bis die Seite einen Namen nennt; der Verlauf nennt keinen Namen. Mitteilung: „a.example: Ihr Wunschpreis ist erreicht: 90 € bei a.example.“
- **Fremde Währung:** Die Frage kommt sofort und ist verständlich. Bis zur Antwort gibt es keinen Alarm, die Wache heißt so lange nicht „bewacht“. Nach „Mein Preis ist in CHF“ kommt die Meldung sofort nach (nachgestellt: 95 CHF, Wunsch 100, eine Meldung). Kein Alarm geht verloren.
- **Foto:** Auswahl abgebrochen ändert nichts, bei einem Lesefehler steht das Formular wieder da mit Meldung, ein zweites Foto ersetzt Preis und Vorschlag. Das Bild im Schild hängt an keiner Bewegung und verschwindet auch im Fehlerfall.
- **Kauf ohne Link:** Knopf in Liste und Einzelseite, verschwindet mit dem Link, mit Geld zum Zurückholen (dann kleiner darunter) und nach der Frist. Rückweg über „Abbrechen“ frei. Ausnahme: V2.

## Funktionen, Tests, Lauf
- Eigene Liste der Knöpfe des alten Stands: alle wieder da, keiner fehlt; neu `ownPrice`, `askPrice` und dreimal `addShop` bei Käufen. Speicherfelder unverändert, alte Daten lesbar.
- CI 52001526888 selbst gelesen: grün im ersten Anlauf, **135 Tests, 0 Fehler**. App-Ordner (`13cb25e16`) und `Packages` (`c7631cc2e`) sind dort und in `d5ca24fd1` gleich, der App-Ordner auch in `aabb71f2c`. Fotoläufe 51974088820 und 52001689153 grün.
- Tests 128 → 135, in den Testdateien wurde keine Zeile gelöscht oder geändert, nur ergänzt. `check_strings.py`: Übersetzungen OK. Kern-Tests übersprungen, Kern unverändert.

**Nur am iPhone:** neues Preisfeld mit echter Tastatur, Einfügen und Schreibmarke mitten in der Zahl, Kamera, VoiceOver gehört, echte Shops, Mitteilungen, Kauf.

## Design Runde 12 (Mittel 9/9/9/9/8)

### Prüfer 1
Gesehen: Blatt, zwei Vergleichsblätter, rund 60 Einzelbilder (hell, dunkel, klein, größte Schrift, Französisch, lange Namen).

| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

- **Leicht/modern 9:** weißer Grund, eine große Zahl, eine Linie, ein Hauptknopf. Kaum Kästen, dunkel gleich gut (probe-01).
- **Menschlich 9:** knappe, konkrete Sätze („Ihr Preis ist da.“, „30 € zurückholen“); kein KI-Standard.
- **Eigenständig 9:** Preistreppe und goldene Wunschlinie tragen Start, Einzelansicht, Leerzustand und Bezahlseite. Keine andere App des Hauses sieht so aus.
- **Klarheit 9:** Preis, Abstand zum Ziel und Status sind in zwei Sekunden erfasst.
- **Handwerk 8:** Mangel ist 15-wunschpreis-tippen: Ein graues Systemfenster verdeckt Abstand, Kurve und goldenen Griff, also genau das, was man gerade ändert. Das Gelb scheint fleckig durch, der Stil passt nicht zum eigenen Blatt in 31-preis-eintragen. Kleiner: D2, D4, D5, D6.

#### Aufgaben nach Wirkung

**Preiswacht-D1 – Wunschpreis im eigenen Blatt** (15-wunschpreis-tippen)
Stört: siehe Handwerk. Lösung: Systemfenster entfällt. Blatt von unten wie in 31: Titel „Wunschpreis“ 28 pt links, „Abbrechen“ 17 pt #007A80 rechts, Zahl 56 pt #14213D mit Währung daneben, darunter 17 pt „noch 1,90 € bis 75 €“ (rechnet beim Tippen mit, Zielpreis #7A5600), Knopf „Sichern“ 56 pt hoch in #007A80, 16 pt über der Tastatur.
Abnahme: kein graues Fenster, kein durchscheinendes Gelb; Produktname und heutiger Preis bleiben über dem Blatt lesbar, der neue Abstand steht im Blatt.

**Preiswacht-D2 – Knopf erst aktiv, wenn ein Preis da ist** (28-anlegen-seite-ohne-preis, 54-anlegen-ohne-preis-tippen)
Stört: Bei Preis 0 leuchtet „Preis eintragen“ voll, obwohl es nichts zu sichern gibt; 33-kauf-hinzufuegen macht es richtig. Lösung: bei 0 oder leer Fläche #E4EBF3, Schrift #4A5A73 wie in 33; ab dem ersten gültigen Betrag #007A80 mit weißer Schrift. In 28 bleibt das Tippen auf die große 0 der Weg zur Tastatur.
Abnahme: In 28 und 54 ist der Knopf hellgrau, in 55 petrolfarben.

**Preiswacht-D3 – Markenzeichen: Die Linie läutet** (04-wache-treffer, 16-detail-treffer, 01-willkommen)
Stört: Die Mulde beim Treffer ist die beste Idee der App, wirkt im Standbild aber wie ein Durchhängen; der Name „Bell“ wird nicht sichtbar. Lösung: Die goldene Linie ist eine angeschlagene Saite. Unter der Mulde zwei Nachhall-Linien in gleicher Form, 7 und 14 pt tiefer, je 1,5 pt stark, #EDBD00 mit 45 % und 20 % Deckkraft, nur 60 pt links und rechts vom Punkt, zu den Enden auslaufend. Beim ersten Öffnen nach dem Treffer schwingt die Linie 0,9 s aus (drei Ausschläge 14/7/3 pt) mit einem kurzen Tastgefühl; bei „Bewegung reduzieren“ nur das Standbild. Sonst nirgends verwenden. Knopf bei Bedarf 14 pt tiefer.
Abnahme: In 01, 04 und 16 sind unter dem Punkt zwei schwächer werdende Bögen zu sehen, ohne Berührung mit dem Knopf; in 03 bleibt die Linie gerade.

**Preiswacht-D4 – Titel der Auswahl in eine Zeile** (30-ausfuehrung-waehlen)
Stört: „Welche / Ausführung?“ bricht um, obwohl rechts Platz ist; zweimal „Abbrechen“ übereinander sichtbar. Lösung: Titel „Ausführung wählen“ 24 pt, einzeilig; rechts statt des Wortes ein Schließen-Kreuz 17 pt #14213D mit 44-pt-Tippfläche wie auf der Bezahlseite. Bei größter Schrift darf der Titel umbrechen.
Abnahme: Titel in 30 steht in einer Zeile, im Blatt steht kein zweites „Abbrechen“.

**Preiswacht-D5 – Erster Preis füllt den Bildschirm** (05-wache-erster-preis-gratis)
Stört: Unter dem Hinweis bleiben rund 190 pt leer; der allererste Erfolg wirkt halb fertig. Lösung: Bei nur einer Wache die Kurve um 130 pt höher zeichnen (goldene Linie bei etwa y 680), Hinweis 24 pt darunter in 15 pt #4A5A73. Ab zwei Wachen wie bisher.
Abnahme: In 05 liegen zwischen Hinweis und Menüleiste höchstens 70 pt.

**Preiswacht-D6 – Gerollter Inhalt braucht einen Kopf** (45-ich-gerollt)
Stört: „Ihre Daten“ klebt ohne Trennung direkt unter Uhr und Insel. Lösung: beim Rollen dieselbe Kopfzeile wie in 12-detail-gerollt: „Ich“ 17 pt halbfett mittig, weißer Grund, Trennlinie 1 pt #E4E8EE; dunkel Grund #0B1117.
Abnahme: In 45 steht oben „Ich“ mit Linie, kein Inhalt direkt unter der Insel.

### Prüfer 2
Gesehen: Blatt, beide Vergleichsblätter, 65 Einzelbilder (hell, dunkel, kleines iPhone, größte Schrift, Französisch, Polnisch).

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

- **Leicht/modern 9:** weißer Grund, eine große Zahl, eine Linie, ein Hauptknopf. Dunkel ebenso ruhig (probe-01, probe-02).
- **Menschlich 9:** kaum Karten, keine Symbolkästchen, kurze Sätze. Das Preisschild am Faden (17, 22) wirkt gezeichnet.
- **Eigenständig 9:** Preistreppe und gelbe Linie, die beim Treffer zur Glocke nachgibt (04, 16). Im Haus hat das keine andere App.
- **Klarheit 9:** Preis, Abstand und nächster Schritt sind sofort lesbar, auch auf dem kleinen iPhone (probe-34, probe-35, probe-40).
- **Handwerk 8:** Mangel in 15-wunschpreis-tippen: Das graue Systemfenster liegt über Abstand und Kurve, der gelbe Griff schimmert als Fleck unter „Sichern“ durch. Der Wunschpreis ist die wichtigste Eingabe der App; „Preis eintragen“ (31) ist dagegen sauber gelöst.

#### Aufgaben nach Wirkung

**Preiswacht-D1 · 15-wunschpreis-tippen** – Fremdes graues Fenster verdeckt den Zusammenhang.
Lösung: dasselbe Blatt von unten wie in 31. Titel „Wunschpreis“ 28 pt, rechts „Abbrechen“ #007C80, Zahl in der Größe von 31 mit Währung, darunter „heute 76,90 € · noch 1,90 €“ 15 pt #526077 (rechnet beim Tippen mit), Knopf „Sichern“ 58 pt hoch #007C80. Systemfenster entfällt.
Abnahme: Blatt deckend weiß (dunkel: Blattfarbe wie probe-67), kein gelber Fleck, Preis oben im Hintergrund frei lesbar.

**Preiswacht-D2 (Markenzeichen) · 44-ich-mit-ersparnis** – Die Ersparnis ist der Lohn der App, steht aber nur als Zahl mit Rechenerklärung da.
Lösung: unter „18,90 €“ die gelbe Linie #EDBC00, 4 pt, randlos, 72 pt hoher Bereich. Je Kauf mit Ersparnis eine Glockenmulde (Form aus 04, 20 pt tief) mit Punkt 14 pt #007C80, höchstens die letzten vier. Unter der neuesten Mulde Produkt und Betrag, 13 pt. Erklärsatz auf „Erster Preis minus Kaufpreis“ kürzen.
Abnahme: ein Kauf = eine Mulde; ohne Ersparnis entfällt der Bereich ganz (43 bleibt gleich).

**Preiswacht-D3 · 51-anlegen-ausfuehrung-offen** – „Bitte wählen“, aber nichts zum Wählen; unter drei Zeilen bleibt etwa ein Drittel leer.
Lösung: die Ausführungen aus 30 direkt unter den Satz setzen, Zeilen 55 pt, links Name 17 pt, rechts Preis 17 pt halbfett. Produkt, Shop und Link darunter. Knopf „Ausführung wählen“ entfällt, „Preis selbst eintragen“ bleibt als Textknopf.
Abnahme: alle drei Ausführungen mit Preis ohne weiteren Tipp sichtbar.

**Preiswacht-D4 · probe-52-groesste-schrift-foto-gelesen** – Der Zweitweg „Nur merken, ohne Prüfung“ (19) ist hier im sichtbaren Bereich nicht zu finden.
Lösung: Hauptknopf nur bei größter Schrift auf „Link einfügen“ kürzen (eine Zeile, 60 pt), darunter „Nur merken“ als Textknopf, 44 pt.
Abnahme: beide Wege ohne Rollen sichtbar, Wunschpreis-Griff 255 € weiter ganz im Bild.

**Preiswacht-D5 · probe-65-groesste-schrift-ohne-preis-eingetragen** – Zwei Hinweise schieben den Wunschpreis-Griff unter den Knopf, nur seine Oberkante ist zu sehen.
Lösung: nach Eingabe des Preises den ersten Hinweis („Kein Preis lesbar …“) ausblenden; nur „LimitBell kann diesen Shop derzeit nicht automatisch prüfen.“ bleibt.
Abnahme: Griff „255 €“ vollständig über der Knopfleiste.

### Prüfer 3
Gesehen: rund 70 Einzelbilder in voller Größe (hell, dunkel, kleines iPhone, größte Schrift, lange Namen, Französisch, Polnisch), danach das Blatt und beide Vergleichsblätter.

| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 9 |

- Leicht/modern: weißer Grund, eine große Zahl, eine Linie, ein Hauptknopf je Bildschirm. Keine Kartenstapel, keine Verläufe.
- Menschlich: Titel sagen den Stand („Ihr Preis ist da.“, „1 von 3 Preisen bewacht.“). Preisschild am Faden statt Symbol im Kreis.
- Eigenständig: Preistreppe über gelber Wunschlinie, die beim Treffer nachgibt. Das hat keine andere App des Hauses; es trägt Einstieg, Liste, Einzelheiten, Bezahlseite und Menüsymbol.
- Klarheit: Abstand zum Wunschpreis („noch 1,90 € bis 75 €“) sofort lesbar. Einziger Umweg: 51 (Sonderfall, siehe D1).
- Handwerk: nichts überlappt oder ist falsch umbrochen, auch bei größter Schrift und 13.619,50 €. Dunkel gleichwertig. Freie Fläche in 39 und 52 ist sichtbar, stört aber nicht.

Kein Mangel drückt eine Note unter 9. Für 10 fehlt der letzte Schliff; die Aufgaben sind Feinarbeit, keine Hürde.

#### Aufgaben nach Wirkung
**Preiswacht-D1 · 51-anlegen-ausfuehrung-offen** – „Bitte wählen“, aber die Auswahl fehlt; rund 300 pt leer, ein Tipp mehr als nötig.
Lösung: Ausführungen direkt unter den Satz setzen, Zeilen wie in 30 (52 pt hoch, Name links 17 pt #13213A, Preis rechts 17 pt halbfett, Trennlinie 1 pt). Darunter Produkt, Shop, Link. Knopf „Ausführung wählen“ entfällt, „Preis selbst eintragen“ bleibt als Textknopf unten.
Abnahme: Drei Ausführungen mit Preis stehen ohne weiteres Tippen auf dem Bild, kein gefüllter Knopf.

**Preiswacht-D2 (Markenzeichen) · 04-wache-treffer, 16-detail-treffer, probe-02** – Der Treffer erscheint im Menü nur als übliche Zahl im Kreis, obwohl die App ein eigenes Zeichen dafür hat.
Lösung: Bei Treffer wird die Grundlinie im Menüsymbol „Wache“ gelb (#EFBE00, 2,5 pt) und gibt in der Mitte 4 pt nach, die Treppe endet mit einem Punkt (5 pt, #007C83, dunkel #3EC8DA) in der Mulde. Zahlenkreis entfällt; VoiceOver sagt „Wache, 1 Preis erreicht“. Ohne Treffer bleibt das Symbol wie heute.
Abnahme: In 04 und 16 zeigt das Menü die gelbe Mulde statt der „1“, in 03 die gerade Linie.

**Preiswacht-D3 · 39-gekauft-leer** – Bild endet auf halber Höhe, darunter rund 240 pt leer; der Startbildschirm 02 füllt die Fläche dagegen schön.
Lösung: Zeichnung bis 48 pt über den Knopf strecken (untere Linie bei etwa y 660 statt 461), „Differenz zurückholen“ mittig an der Klammer. Kleine und große Schrift: Höhe passt sich an, mindestens 140 pt.
Abnahme: Abstand zwischen „Heute“ und Knopf höchstens 60 pt.

**Preiswacht-D4 · 14-wunschpreis-ziehen** – Die graue Strichlinie beim Ziehen hat keine Beschriftung; dass sie der alte Wunschpreis ist, muss man raten.
Lösung: links über der Linie „bisher 75 €“, 13 pt, #52617A, 4 pt Abstand; verschwindet mit der Linie beim Loslassen. Liegt sie unter 20 pt neben der gelben Linie, Text auf die freie Seite.
Abnahme: „bisher 75 €“ steht lesbar an der Strichlinie und berührt weder Treppe noch gelbe Linie.

**Preiswacht-D5 · 33-kauf-hinzufuegen** – Die Link-Regel steht zweimal (Zeile „Ohne Link wird nicht geprüft.“ und Absatz darunter), dazu vier graue Zeilen.
Lösung: Zeile bleibt. Absatz unter „Rückgabe bis …“ kürzen auf „Ob Sie Geld zurückbekommen, entscheidet der Händler.“ (15 pt, #52617A).
Abnahme: Unter dem Rückgabedatum höchstens zwei Zeilen, Link nur in einer Zeile erwähnt.

# Lauf 13, 27.12., Funktion
`a6ccc7872` gegen `d5ca24fd1` (Lauf 12) · Pfade ab `Apps/Preiswacht/`, V = `Sources/Views/`. Quelltext, Tests und Protokoll gelesen; Preiseingabe, Formular, Wunschpreis-Blatt und Kaufregeln mit dem echten Code unter Linux laufen lassen. Nichts am Gerät bedient, keine neuen Fotos gesehen.

**Urteil: BESTANDEN. Nichts Schweres, nichts Mittleres, fünf kleine Punkte (W1–W5).** V1 bis V5 sind behoben, der Wunschpreis wird im eigenen Blatt eingetippt. Nur W2 ist in diesem Lauf entstanden.

## Offene Punkte aus Lauf 12
| ID | Ergebnis | Beleg |
|---|---|---|
| V1 Name | bestanden | Beim Sichern steht der Shop aus dem Link im Feld Shop (`Sources/Eingabe.swift:279-281`), beim Entfernen des Links bleibt er (`Sources/Models.swift`, `removeLink`). Zeile „Produkt“ mit Blatt `NameSheet` (V`WatchDetailView.swift:398-405`). Leer sichern geht nur, wenn ein Shopname da ist. Eine Prüfung überschreibt den eigenen Namen nicht (`WatchService.apply` füllt nur leere), die Frist-Erinnerung wird neu geplant. Nachgestellt, auch mit zwei Shops; Test `testWatchAlwaysHasAName` |
| V2 Link | bestanden | Einzelseite benutzt `Behebung`, mit Grund „Kein Link gefunden“ oder neu „Dieser Link steht schon in der Liste“ (V`Hinweise.swift:47-62`, `Models.nimmLink`). Test `testRejectedLinkIsExplained`. Dass das zweite Fenster nach dem ersten wirklich aufgeht: nur am iPhone |
| V3 Prüfgrund bei Käufen | bestanden, Rest W1 und W3 | Grund und Ausweg unter Karte und Zeile (V`BoughtView.swift:68-70, 348-350`), nach der Frist nichts mehr. Wartet jeder Kauf mit Link auf die Ausführung, fehlt „Prüft beim Öffnen“ (Zeile 46). Tests `testPurchaseSaysWhyItIsNotChecked`, `testNoCheckIsPromisedBeforeTheVariantIsChosen` |
| V4 Tausender | bestanden | „1.299“ und „1,299“ sind in jeder Region 1299, „0,587“ bleibt 0,587 (`Sources/PriceFetcher.swift:287-313`). Rechnung unten |
| V5 Bild lädt nicht | bestanden | Meldung statt Stille, das Formular bleibt (V`AddWatchView.swift:106-112`, `Eingabe.bild`). Test `testUnreadablePictureIsReported`; echter iCloud-Fall nur am iPhone |
| Wunschpreis ohne Systemfenster | bestanden | Blatt `WunschSheet` auf der Seite der Wache und beim Anlegen, kein Fenster mehr für den Wunschpreis. Geändert wird erst mit dem Knopf, „Abbrechen“ und Kreuz ändern nichts. Leer heißt der Knopf „Wunschpreis entfernen“ oder „Vorschlag übernehmen“; 0, Komma allein und zu große Beträge sind gesperrt, mit Satz. Nach Währungswechsel öffnet es mit dem neuen Vorschlag |

## Neue Aufgaben
| ID | Schwere | Befund, Beleg, Ablauf | Lösung | Test |
|---|---|---|---|---|
| W1 | klein, alt | **„Prüft beim Öffnen“ steht noch an zwei Stellen, obwohl die Ausführung fehlt.** Kauf oder Wache mit einem Shop, der mehrere Ausführungen nennt: Die Übersicht der Käufe schweigt jetzt, aber die Einzelseite zeigt den Satz direkt über „Ausführung wählen“ (V`WatchDetailView.swift:186`), ebenso „Wache“ (V`WatchListView.swift:75`) | Dieselbe Regel `wartetAufWahl` in `Pruefstand.zeile` selbst auswerten, dann gilt sie überall. Solange geprüft wird, weiter „Wird geprüft …“ | `Pruefstand.zeile([wartende])` ist nie „Prüft beim Öffnen“ |
| W2 | klein, neu | **Ein unverändert gesicherter Vorschlag bleibt beim Wechsel der Ausführung stehen.** Handy 256 GB für 349 €, Vorschlag 314 €. Wunschpreis öffnen, „Sichern“ ohne Änderung, dann Ausführung 128 GB für 289 €: Der Wunschpreis bleibt 314 €, die Wache ist sofort „erreicht“ (nachgestellt). Ursache: V`AddWatchView.swift:354-355` sichert den Vorschlag als eigenen Betrag. Vorher ließ sich die Ausführung nach der Wahl nicht mehr ändern. Der Satz unter dem Preis zeigt es sofort | Entspricht der Betrag dem Vorschlag, `setzeWunsch("")` | Vorschlag sichern, andere Ausführung wählen: Es gilt der neue Vorschlag |
| W3 | klein, alt | **Kauf in fremder Währung: Ab dem zweiten Kauf sagt die Übersicht nichts.** Die Karte oben zeigt „Shop rechnet in CHF“ (V`BoughtView.swift:283`), eine Zeile darunter nicht, weil `Claim.stoerung` dann leer ist (`Sources/Pruefstand.swift:68`). Erst die Einzelseite fragt | In der Zeile denselben Satz `status.currency` zeigen | Jeder Kauf mit `suggestedCurrency` nennt den Grund, als Karte und als Zeile |
| W4 | klein, alt, vor dem Hochladen | **Ohne eingebaute Adresse des Auswertungsdienstes füllt ein eigenes Foto das Formular mit dem Beispiel** und zählt als Gratis-Auslesung (V`AddWatchView.swift:483-486`). Die Meldung sagt es, doch laut Ablauf darf ein Beispiel nie als Ergebnis erscheinen. `testflight.yml` warnt bei fehlender Adresse nur und baut weiter | Bei `isDemo` nichts übernehmen, nicht zählen: „Zurzeit nicht möglich, es wurde nichts verschickt“. Vor dem Hochladen die Adresse prüfen | Eigenes Foto ohne Adresse: Formular leer, Zähler unverändert |
| W5 | klein, alt | **Unlesbarer Versand verschwindet stumm.** Das Fenster „Versand“ schließt bei „abc“ oder „,“ ohne Meldung und ohne Änderung (V`WatchDetailView.swift:491-493`), dasselbe Muster wie V2. Kommt fast nur beim Einfügen vor | Knopf sperren oder den Satz „Dieser Betrag ist nicht lesbar.“ zeigen | Unlesbarer Versand liefert einen Grund |

Kein Mangel, aber gut zu wissen: Wer sich bei V4 vertippt („49,900“), bekommt jetzt in jeder Region 49.900. Das folgt aus der verlangten Regel und steht sofort groß da.

## Zahlen und Sätze
- **Hin und zurück:** 24 Regionen, darunter alle 8 Sprachen, de_AT, de_CH, fr_CH und it_CH, je rund 30.000 Beträge bis 10 Millionen: 738.432 Prüfungen, **0 Abweichungen**.
- **Schreibweisen:** 3.780 Prüfungen mit Punkt, Komma, beiden Schweizer Apostrophen, drei Arten Leerzeichen, Kürzel davor und dahinter, „.–“: 0 Abweichungen. „Fr. 49.90“ mit Punkt im Kürzel bleibt unlesbar (wie bisher), der Knopf ist dann gesperrt.
- **Wunschpreis-Blatt:** alle Tippfolgen bis sechs Zeichen aus 0, 1, 5, 9, Komma und Punkt in vier Lagen gegen eigenen Nachbau: 775.368 Prüfungen, 0 Abweichungen bei Betrag, Sperre, Knopf und Abstand. Die Sätze in allen 8 Sprachen gelesen: richtig.

## Ausführungen und verlorene Funktionen
- Im Reiter Link stehen die Ausführungen direkt auf der Seite, sonst kommen sie als Blatt. „Preis selbst eintragen“ ist weiter da. Nach der Wahl zeigt eine Zeile die Ausführung und lässt sie ändern; Preis, Versand, Name und Schlüssel wechseln mit, Eigenes bleibt (Test `testChosenVariantCanBeChanged`). Bei anderem Link verschwindet die Zeile.
- Kennungen aller Knöpfe alt gegen neu verglichen: Weg ist nur einer von zwei Knöpfen „Ausführung wählen“, ersetzt durch die Liste selbst. Keine Funktion verloren.
- Die neue Sperre `fotoBereit` (Seite unsichtbar, bis das Foto bereit ist) greift nur mit den Schaltern für Bildschirmfotos.
- Speicherfelder unverändert, alte Daten lesbar. 277 Texte in jeder der 8 Sprachen, keiner fehlt, Platzhalter gleich.

## Tests und Lauf
- CI 52100387565 selbst gelesen: grün, Commit `0164bcabc`, **144 Tests, 0 Fehler**. App-Ordner (`e666c1099`) und `Packages` (`c7631cc2e`) sind dort und in `a6ccc7872` gleich. Kern-Tests übersprungen, Kern unverändert.
- 135 → 144: neun neue Tests. **Nichts abgeschwächt:** Der rote Lauf 52015633225 war ein Übersetzungsfehler in den Tests; drei Sammelvergleiche wurden in Einzelvergleiche mit denselben Werten zerlegt. `testThreeDigitsFollowTheRegion` heißt jetzt `testThreeDigitsAreThousands` und erwartet die in V4 verlangte Regel, zwei weitere Tests rufen nur ohne Region auf.

**Wartet auf Fotos (Lauf 52103536795):** Blatt „Wunschpreis“ normal, klein, dunkel, größte Schrift und mit langem Namen (15, 58, 59, probe-70, 71, 74, 75, 78, 79) · Ausführungen auf der Seite, viele, gewählt (60, 61, probe-64, 76, 80) · Kauf wartet auf die Ausführung (62, probe-73) · Produktname (63) · Kopfzeile auf „Ich“ (probe-72, 77) · Trennstrich in „Nutzungsbedingungen“ · keine leeren Seiten.
**Nur am iPhone:** Tastatur und Schreibmarke im neuen Blatt, Blatt über Blatt (auch wenn während des Holens Ausführungen eintreffen und das Wunschpreis-Blatt offen ist), zweites Fenster nach falschem Link, iCloud-Bild, VoiceOver, echte Shops, Mitteilungen, Kauf.

## Lauf 13, 27.12., Design (drei blinde Prüfer, mittlerer Wert)

| | leicht | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|---|
| A | 9 | 9 | 9 | 8 | 8 |
| B | 9 | 8 | 9 | 8 | 8 |
| C | 9 | 9 | 9 | 8 | 8 |
| **Mittel** | **9** | **9** | **9** | **8** | **8** |

Ziel (überall 9) nicht erreicht. Einzelberichte mit Maßen: `ergebnis/Preiswacht-13-design.md`.

**Auftrag Lauf 14: gebaut wird, was mindestens zwei Prüfer unabhängig nennen, dazu W1–W5:**
- E1 (A-D2, B-D1, C-D4): Treppe auf der Startseite beschriften: Startpreis mit Datum am Anfang, „Ihr Preis 75 €“ an der gelben Linie; die Versandzeile entfällt dort und bleibt auf der Einzelseite.
- E2 (A-D4, B-D3, C-D5): Bezahlseite entlasten: drei Haken-Zeilen statt Tabelle, Gratis-Test nur einmal genannt, höchstens drei Kleintext-Stellen, Pflichtangaben bleiben, auf kleinem iPhone ohne Rollen.
- E3 (A-D1, B-D4): Einstieg nennt zuerst den Nutzen (die App meldet sich, wenn der Preis da ist), Bedingungen kurz und nur einmal. Nichts versprechen, was die Gratis-Fassung nicht tut.
- E4 (B-D2, C-D1): Unveränderter Preis nach dem Kauf: leeres Diagramm weglassen, nur Fristbalken.
- E5 (A-D6, B-D5, C-D6): Wunschpreis-Blatt überall gleich, schließt mit „Abbrechen“; „0 = frei“ durch „Freiwillig“ ersetzen; Hinweis nicht hinter der Tastatur (probe-55); Knopf grau, solange kein Preis steht.
- Dazu klein: Zustimmungszeile in „Ich“ mit mehr Abstand (A, C).

**Nicht gebaut:** Produktbilder je Zeile (nur B; Bildrechte und Datenblatt ungeklärt), Rand-Knopf beim ersten Preis (nur C), „+“ im Reiter Gekauft (nur A).

# Lauf 14, 27.12., Funktion
`6a009569a` gegen `a6ccc7872` (Lauf 13) · Pfade ab `Apps/Preiswacht/`, V = `Sources/Views/`. Quelltext, Tests und Protokoll gelesen; die Lage der Beschriftung in einem Nachbau durchgerechnet. Nichts am Gerät bedient, keine neuen Fotos gesehen.

**Urteil: BESTANDEN. Nichts Schweres, nichts Mittleres, drei kleine Punkte (X1–X3).** W1 bis W5 sind behoben, E1 bis E5 wirken und sind ehrlich, soweit ohne Fotos prüfbar.

## Offene Punkte aus Lauf 13
| ID | Ergebnis | Beleg |
|---|---|---|
| W1 Prüfzeile | bestanden | `Pruefstand.zeile` wertet `wartetAufWahl` selbst aus (`Sources/Pruefstand.swift:100`), damit gilt es auf Wache, Einzelseite und Gekauft. Dort steht jetzt „Ohne gewählte Ausführung prüft LimitBell den Preis nicht.“ Während der Prüfung bleibt „Wird geprüft …“, nach der Wahl steht wieder „Prüft beim Öffnen“. Test `testNoCheckLineWithoutAVariant` mit und ohne Plus und Hintergrund |
| W2 Vorschlag | bestanden | `Eingabe.sichereWunsch` (`Sources/Eingabe.swift:141-146`), benutzt vom Blatt und von der Goldlinie (V`AddWatchView.swift:350-357`). Ein eigener Betrag bleibt, auch 1 € daneben. Test `testSavedSuggestionFollowsTheVariant` |
| W3 Währung | bestanden, Rest X2 | Karte und Zeile nehmen denselben Satz `Claim.waehrung` (V`BoughtView.swift`, `KaufBetrag` und `KaufZeile`), auch vorgelesen. Test `testEveryPurchaseNamesTheForeignCurrency` prüft Satz und Vorlesetext; die Zeile selbst ist nur gelesen |
| W4 Foto ohne Dienst | bestanden | Dreifach gesperrt: vor Kamera und Mediathek (V`AddWatchView.swift:249`), beim Lesen noch vor Zähler und Bezahlseite (`:460`), im Aufruf selbst (`Auslesen.lies`, `:693`). Alle vier Wege zu Kamera und Mediathek laufen über `ask`, jedes Bild über `read`; einen anderen Aufruf der Auswertung gibt es in der App nicht. Gezählt wird nur noch an einer Stelle, nach einem lesbaren Preis (`:695`). Das Formular bleibt, wie es war. Meldung in 8 Sprachen: nicht möglich, nichts verschickt. Test `testPhotoWithoutServiceIsNeverAnExample` läuft mit echtem Kern ohne Adresse: Fehler statt Beispiel, Zähler gleich. Die Sperren in der Oberfläche sind gelesen, nicht getestet |
| W5 Versand | bestanden, Rest X3 | `Watch.nimmVersand` (`Sources/Models.swift:262`) nennt den Grund und ändert nichts, Fenster in `VersandFrage` (V`Hinweise.swift`). 0 heißt frei, leer löscht. Test `testUnreadableShippingIsExplained`. Dass das zweite Fenster aufgeht: nur am iPhone |

## Auftrag E1–E5
| ID | Ergebnis | Beleg |
|---|---|---|
| E1 Treppe | bestanden, Rest X1 | Anfang: erster Preis samt Versand mit seinem Tag, Linie: „Ihr Preis 75 €“ (V`WatchListView.swift`, `anfangText`, `zielText`). **Ein Messpunkt:** Preis und Tag stimmen. **Erste Messung gelöscht:** Die nächste rückt nach, weil beides aus `steps.first` kommt; kein eigener Test. **Fremde Währung:** immer Zahl und Kürzel der Wache, nie die des Shops; beginnt sie in neuer Währung neu, fehlt das Bild bis zum ersten Preis. Ohne Wunschpreis fehlt nur dessen Beschriftung. Lage nachgebaut: 400.000 zufällige Verläufe in vier Bildgrößen, **0 Berührungen** mit Stufe, Linie, Rand oder anderer Schrift. Die Versandzeile steht weiter auf der Einzelseite und wird vorgelesen |
| E2 Bezahlseite | bestanden | Alle Pflichtangaben da: Preis und Laufzeit je Abo, im Fuß Tag und Betrag der ersten Abbuchung, „Verlängert sich automatisch. Jederzeit kündbar, spätestens 24 Stunden vor Ablauf.“, Wiederherstellen, Bedingungen, Datenschutz (V`Bezahlseite.swift`, `fuss`). Die drei Verweise stehen jetzt fest im Fuß, auch wenn keine Preise laden; nur bei sehr großer Schrift muss man dafür rollen. Der Gratis-Test steht genau einmal: am Knopf oder, wenn das Monatsabo gewählt ist, am Jahresabo. „3“ und „5“ kommen aus den Regeln selbst. Weg ist der Satz „Prüfung beim Öffnen und werbefrei: immer gratis“, keine Pflichtangabe |
| E3 Einstieg | bestanden | „Bescheid, wenn Ihr Preis da ist.“, direkt darunter „LimitBell prüft beim Öffnen, mit Plus auch im Hintergrund.“ Verspricht der Gratis-Fassung nichts zu viel, in allen 8 Sprachen gelesen. Kosten einmal am Knopf |
| E4 Unveränderter Kauf | bestanden | `Claim.nurFrist` (V`BoughtView.swift`): Ohne Bewegung nur Fristbalken mit Kauftag und Ende. Gab es Bewegung, bleibt die Treppe, auch zurück auf dem alten Preis. Der bezahlte Preis bleibt in jeder Schriftgröße lesbar. Test `testUnchangedPurchaseShowsOnlyTheDeadline` |
| E5 Wunschpreis-Blatt | bestanden, Tastatur wartet auf Fotos | Überall derselbe Kopf mit „Abbrechen“, Name und Preis immer dabei. „Freiwillig“ statt „0 = frei“; 0 gilt weiter als frei. „Preis eintragen“ sieht grau aus, solange kein Preis steht, und führt beim Antippen ins Feld |
| Zustimmungszeile | wartet auf Fotos | Zeilen haben oben und unten 10 pt mehr Rand (V`Stil.swift`, `Zeile`) |

## Neue Aufgaben
| ID | Schwere | Befund, Beleg, Ablauf | Lösung | Test |
|---|---|---|---|---|
| X1 | klein, Ursache alt, als Zahl am Bild neu | **Der Startpreis ändert sich rückwirkend, wenn der Versand wechselt.** `steps` rechnet zu jeder alten Messung den Versand von heute (V`Treppen.swift:264-266`), und eine Prüfung übernimmt den Versand des günstigsten Shops (`Sources/WatchService.swift`, `settle`). Ablauf: Start 89 € + 4,90 €, das Bild nennt „93,90 € · 18. Nov.“. Später ist ein zweiter Shop mit 80 € ohne Versand am günstigsten: Jetzt steht dort „89 € · 18. Nov.“. Umgekehrt erscheint ein Preis, den es nie gab. Dieselben falschen Zahlen stehen im Preisverlauf und in „… weniger als am 18. Nov.“ | Versand je Messung mitspeichern (freiwilliges Feld in `PriceMark`, alte Daten bleiben lesbar) und damit rechnen; fehlt er, der heutige | Shop mit 4,90 € Versand, dann günstigerer ohne: `anfangText` bleibt 93,90 € |
| X2 | klein, neu in der Zeile | **„Shop rechnet in CHF“ bleibt auch nach Ende der Rückgabe rot stehen**, obwohl es dann nichts mehr zu vergleichen gibt. `Claim.waehrung` fragt nicht nach der Frist, `Claim.stoerung` daneben schon. Die Karte tat das vorher auch, die Zeilen erst seit W3 | In `Claim.waehrung` nach der Frist `nil` | Abgelaufener Kauf mit `suggestedCurrency`: kein Satz, weder sichtbar noch vorgelesen |
| X3 | klein, alt | **Beim Anlegen verschwindet unlesbarer Versand weiter stumm.** „abc“ im Feld Versand wird beim Sichern zu „nicht angegeben“ (`Sources/Eingabe.swift:293`), ebenso ein unlesbarer Wunschpreis im Feld ohne Preis. Dasselbe Muster wie W5, fast nur beim Einfügen | Sichern sperren oder „Dieser Betrag ist nicht lesbar.“ zeigen | Formular mit Versand „abc“ nennt einen Grund |

**Vor dem Hochladen, kein App-Fehler:** `testflight.yml` warnt bei fehlender Adresse des Auswertungsdienstes weiter nur. Dann zeigt die App zwar kein Beispiel mehr, verkauft mit Plus aber „Beliebig viele Fotos“, die nicht gehen. Adresse vorher prüfen.
Gut zu wissen: Der Tag am Bild steht ohne Jahr, wie überall in der App. Nach mehr als zwölf Monaten ist er mehrdeutig.

## Verlorene Funktionen, Tests und Lauf
- Alle Kennungen von Knöpfen und Feldern alt gegen neu gleich, keine Funktion verloren. Speicherfelder unverändert. 271 Texte in jeder der 8 Sprachen, keiner fehlt, Platzhalter gleich, keine verwaisten Verweise.
- CI 52120299249 selbst gelesen: grün, Commit `778357953`, **152 Tests, 0 Fehler**. `Apps`, `Packages` und `proxy` sind dort und in `6a009569a` gleich; `Packages` und `proxy` auch gegenüber Lauf 13. Kern-Tests übersprungen, Kern unverändert. Das Protokoll nennt nur einen Teil der Tests mit Namen; dass die neuen dabei waren, folgt aus der Zahl (152 im Quelltext, 152 gelaufen).
- 144 → 152: acht neue Tests, keiner entfernt. **Nach dem roten Lauf 52117557793 nichts abgeschwächt:** Ursache war ein Übersetzungsfehler (`CoreServices` unbekannt), behoben mit einer Zeile `import PhotoCore`, sonst nichts geändert.
- `testPaywallMatchesBehaviour` wurde mit E2 umgeschrieben: Spaltenwerte und Gratis-Satz entfallen mit der Tabelle, dafür prüft er die Zahlen 3 und 5 im Satz und gegen die Regeln. Neu in allen Sprachen geprüft: 24-Stunden-Frist, Betrag und Zeitraum. Keine Abschwächung.

**Wartet auf Fotos (Lauf 52124570013, noch in der Warteschlange):** beschriftete Treppe normal, klein, dunkel, größte Schrift und teurer geworden (66) · Bezahlseite auf dem kleinen iPhone ohne Rollen, Verweise in einer Zeile, größte Schrift · Fristbalken allein · Hinweis über der Tastatur (probe-55) · Wunschpreis-Blatt mit Name und Preis auf dem kleinen iPhone · Abstand der Zustimmungszeile · Kauf wartet auf Ausführung (64), fremde Währung (65) · keine leeren Seiten.
**Nur am iPhone:** zweites Fenster nach unlesbarem Versand, echtes Foto mit und ohne Dienst, Tastatur, VoiceOver, echte Shops, Mitteilungen, Kauf und Wiederherstellen.

## Lauf 14, 27.12., Design (drei blinde Prüfer, mittlerer Wert)

Leicht 9, menschlich 9 (9/9/8), eigenständig 9, **Klarheit 8, Handwerk 8** (je alle drei). Ziel (überall 9) nicht erreicht. Einzelberichte mit Maßen: `ergebnis/Preiswacht-14-design.md`. Bilder 25, 47 und 59 waren zu früh ausgelöst und lagen den Prüfern nicht vor.

**Auftrag Lauf 15: gebaut wird, was mindestens zwei Prüfer unabhängig nennen, dazu X1–X3:**
- E1 (A-D1, B-D1, C-D1), Bilder 62, 64, probe-73: Ohne gewählte Ausführung klar sagen, dass nicht geprüft wird; „Ausführung wählen“ ist der Hauptknopf.
- E2 (A-D5, B-D6, C-D2), Bild 42, probe-06, probe-45: Bezahlseite bekommt die Treppe mit nachgebender gelber Linie (110 pt, kleines iPhone 64 pt). Alle Pflichtangaben bleiben, Leistungen auch in größter Schrift erreichbar.
- E3 (A-D4, C-D4), Bilder 08, 09, 14: Shop-Knopf vor dem Wunschpreis nur Umriss, gefüllt erst beim Treffer.
- E4 (B-D3, C-D3), Bild 27: Nach einem Linkwechsel stehen alter Preis und alter Laden nicht mehr als gültig da.
- E5 (A-D2 und Bauer), Bild 66: Beschriftung des Startpreises steht an der richtigen Stufe, auch bei steigender Linie. Sachlich falsch, deshalb trotz nur eines Prüfers.
- Fotos 25, 47, 59 neu und zum richtigen Zeitpunkt.

**Nicht gebaut (je nur ein Prüfer):** blasser Knopf ohne Preis (A-D3), Fristbalken (A-D6), Zeile zu CHF (B-D2; X2 trotzdem beheben), Fuß der Bezahlseite in größter Schrift (B-D4, nur soweit für E2 nötig), Bildtexte in größter Schrift (B-D5), Treppe bei „Noch nicht billiger“ (C-D5), Datentext auf „Ich“ (C-D6).

# 27.12., Funktion nach Lauf 15
`74dcb3820` gegen `6a009569a` (Lauf 14) · Pfade ab `Apps/Preiswacht/`, V = `Sources/Views/`. Quelltext, Tests und Protokoll gelesen; Lage der Beschriftung und Versand je Messung in einem eigenen Nachbau (Python) durchgerechnet. Einen Bauer-Bericht gibt es nicht. Nichts am Gerät bedient, keine neuen Fotos gesehen.

**Urteil: BESTANDEN. Nichts Schweres, nichts Mittleres, drei kleine Punkte (Y1–Y3).** E1 bis E5 und X1 bis X3 wirken, E1, E5 und X1 mit kleinem Rest. Keine Funktion verloren.

## Auftrag E1–E5
| ID | Ergebnis | Beleg |
|---|---|---|
| E1 Ausführung fehlt | bestanden, Rest Y1 | Warten alle, steht oben „Ohne Ausführung nicht geprüft“ (`Sources/Pruefstand.swift:105`), auf „Wache“, „Gekauft“ und der Einzelseite; während der Prüfung weiter „Wird geprüft …“. „Ausführung wählen“ ist der volle Knopf (V`WatchListView.swift` `ausweg`, V`BoughtView.swift` `KaufKarte`, V`WatchDetailView.swift` `wahlKnopf`) und stellt die Ausführungen auf der nächsten Seite gleich zur Wahl. Gibt es schon Geld zurück, bleibt das der Hauptknopf. Ohne Netz sagt es ein Fenster, der Grund bleibt. In 8 Sprachen gelesen: richtig. Test `testMissingVariantIsTheNextStep` |
| E2 Bezahlseite | bestanden | Alle Pflichtangaben in 8 Sprachen gelesen: Name des Abos, Preis und Laufzeit je Tarif, Tag und Betrag der ersten Abbuchung, automatische Verlängerung, Kündigung bis 24 Stunden vorher, Wiederherstellen, Bedingungen, Datenschutz. Der Fuß ist unverändert und steht fest; nur in sehr großer Schrift stehen die drei Verweise wie bisher im gerollten Teil. Das Bild nimmt nur freien Platz und fehlt unter 40 pt (V`Bezahlseite.swift`, `bildHoehe`), es verdrängt also nichts. Test `testPaywallPictureNeverPushesThePrices` |
| E3 Shop-Knopf | bestanden | Vor dem Wunschpreis nur Umriss, beim Treffer voll (V`WatchDetailView.swift`, `mainAction`); er bleibt bedienbar |
| E4 Linkwechsel | bestanden | Schon beim Tippen eines anderen Links verschwinden Preis, Laden, Name, Versand und Vorschlag der alten Seite (`Sources/Eingabe.swift`, `andereSeite`, `sicht`). Da steht „–“ und „Neuer Link, Preis noch nicht geholt“, der Knopf holt den Preis; anlegen geht vorher nicht. Eigene Eingaben bleiben, mit dem alten Link kommt alles zurück. Beim Holen wird wirklich geleert (`beginne`), auch wenn die neue Seite nicht lädt. Test `testAnotherLinkHidesTheOldPage` |
| E5 Startpreis | bestanden, Rest Y2 | Steigt der Preis, steht die Beschriftung unter der ersten Stufe (V`Treppen.swift`, `unterDerStufe`). Der Fall aus Bild 66 stimmt. Nachgebaut: 400.000 zufällige Verläufe in fünf Bildgrößen, **0 Berührungen** mit Stufe, Linie, Rand oder anderer Schrift. Test `testStartPriceStandsAtTheFirstStep` |

## Offene Punkte aus Lauf 14
| ID | Ergebnis | Beleg |
|---|---|---|
| X1 Versand je Messung | bestanden, Rest Y3 | Bevor ein anderer Versand gilt, bekommt jede frühere Messung den bisherigen fest (`Sources/WatchService.swift`, `settle`). Startpreis, Verlauf, Tiefstpreis und „weniger als am …“ rechnen damit. Ändert sich nur der Versand, entsteht eine Stufe, nach dem Kauf nicht. Eigener Versand gilt weiter für alle Messungen. Nachgebaut: 1,2 Millionen Schritte mit bis zu drei Shops; bei Preis- und Shopwechsel **0 rückwirkende Änderungen**. Alte Daten lesbar (freiwilliges Feld). Tests `testEveryPriceKeepsItsShipping`, `testOldPricesWithoutShippingStayReadable` |
| X2 Währung nach der Frist | bestanden | `Claim.waehrung` ist nach der Frist leer, sichtbar und vorgelesen. Test `testCurrencyIsSilentAfterTheDeadline` |
| X3 Unlesbarer Betrag | bestanden | Versand und Wunschpreis nennen den Grund unter dem Feld, Sichern ist so lange gesperrt. Test `testUnreadableAmountsInTheFormNameAReason` |

## Neue Aufgaben
| ID | Schwere | Befund, Beleg, Ablauf | Lösung | Test |
|---|---|---|---|---|
| Y1 | klein, neu | **Steht die wartende Wache oben und prüft die App andere, fehlt bei ihr der Grund.** Ablauf: Beim Anlegen einen eigenen Preis eintragen, statt eine Ausführung zu wählen; dazu eine zweite Wache, die geprüft wird. Oben steht „Prüft beim Öffnen“, darunter die Wache nur mit „Ausführung wählen“. Vorher stand daneben „Mehrere Ausführungen“ (V`WatchListView.swift`, `ausweg`). Nicht mittel: Der Titel sagt „1 von 2“, beim Anlegen stand der Satz, die Treppe ist gepunktet, vorgelesen wird der Grund. „Gekauft“ löst es schon richtig (`sagtWahl`) | Wie bei „Gekauft“: „Ohne Ausführung nicht geprüft“ über dem Knopf, wenn die Zeile oben anderen gilt | Zwei Wachen, eine wartet: Der Satz steht bei ihr |
| Y2 | klein, Rest von E5 | **Bei manchem Verlauf steht der Startpreis weiter über einer höheren Stufe.** Zwei Fälle: Der Preis steigt und fällt bald unter den Start (80, 84, 79 € in den ersten zwei von acht Wochen), oder unter der ersten Stufe ist kein Platz, weil der Wunschpreis knapp darunter liegt. Nachgerechnet bei steigendem Anfang und vorgeschlagenem Wunschpreis: 5 % der zufälligen Verläufe im hohen Bild, 9 bis 13 % im niedrigen oder in größter Schrift; mit sehr nahem Wunschpreis bis 33 %. Betrag und Tag im Text stimmen immer | In diesen Fällen einen kurzen Strich von der Schrift zur ersten Stufe ziehen oder die Beschriftung weglassen | Verlauf 80, 84, 79 in den ersten zwei Wochen: Abstand zur ersten Stufe oder keine Beschriftung |
| Y3 | klein, Rest von X1 | **Wird der gerade günstigste Shop ohne Versandangabe entfernt, ändert sich seine Messung rückwirkend.** 80 € ohne Versand, dann diesen Shop entfernen, der übrige nimmt 4,90 €: Aus 80 € werden im Verlauf 84,90 €. Ursache: `removeLink` stellt `urlString` schon um (`Sources/Models.swift:297-300`), `settle` erkennt den Shopwechsel nicht mehr. Im Nachbau der einzige Weg zu einer rückwirkenden Änderung | Versand vor dem Entfernen an den Messungen festhalten | Zwei Shops, günstigeren ohne Versand entfernen: 80 € bleibt |

Gut zu wissen: Steht nach dem Tippen etwas im Linkfeld, das gar kein Link ist, zeigt das Formular nach dem Schließen der Tastatur wieder Preis und Laden der alten Seite. Der Hauptknopf verlangt dann einen Link.

## Verlorene Funktionen, Tests und Lauf
- Alle Kennungen von Knöpfen und Feldern sind noch da, eine neu (`newLink`). „Jetzt prüfen“ und die Zeile „Ausführung wählen“ beim Shop fehlen nur, solange der volle Knopf dasselbe für den einzigen Shop tut. 273 Texte in jeder der 8 Sprachen, `check_strings.py` ohne Fehler, C617.1 vorhanden. Nichts Neues verlässt das Gerät.
- **GitHub-Lauf 52166089360 selbst gelesen: grün, Commit `62d355f8c`, 160 Tests, 0 Fehler.** `Apps/Preiswacht`, `Packages` und `proxy` sind dort und in `74dcb3820` gleich. Kern-Tests übersprungen, Kern unverändert. Das Protokoll nennt die neuen Tests nicht einzeln; 160 im Quelltext, 160 gelaufen.
- 152 → 160: acht neue Tests, keiner entfernt. Der rote Lauf 52144039673 war ein Übersetzungsfehler in zwei Testzeilen, danach nur anders geschrieben, gleiche Werte. Zwei alte Tests angepasst (kürzerer Satz, Tag als Angabe), nicht abgeschwächt.
- Nur gelesen, nicht getestet: die Knöpfe selbst, der Sprung von der Liste zur Ausführung, der Umriss beim Shop-Knopf.

**Wartet auf Fotos (Lauf 52179133273, in der Warteschlange):** Bezahlseite mit Bild normal, klein, dunkel, größte Schrift · Kauf und Wache ohne Ausführung (62, 64, probe-73, 84, 85) · teurer geworden (66, probe-86) · anderer Link (27, probe-87) · Umriss-Knopf (08, 09, 14) · 25, 47, 59 zum richtigen Zeitpunkt. Die Bilder auf dem App-Zweig zeigen noch Lauf 14.
**Nur am iPhone:** Update über eine ältere Fassung mit gespeicherten Wachen, Ausführungen direkt nach dem Seitenwechsel, Fenster ohne Netz, Tastatur beim Linkwechsel, VoiceOver, echte Shops, Kauf und Wiederherstellen.
