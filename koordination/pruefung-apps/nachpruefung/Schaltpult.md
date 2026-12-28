# Schaltpult (Zapuno) – Nachprüfung
Lauf 2, 23.12.

**Stand:** `claude/fernbedienung-leitbild` 2ff73e9d1. Mac-Lauf 51041286585 grün (49 Tests, 0 Fehler), Prüf-Commit e269faa74; App-Quelltext gleich dem Zweig. Texte in allen 8 Sprachen gleich vollständig. Pfade ab `Apps/Schaltpult/`. Kein Fernseher.

| ID | Ergebnis | Beleg |
|---|---|---|
| P7 / N3 „Gesendet“ bei Google TV | bestanden | `ATVState.openField`, sonst `.noField`; Tests mit und ohne Feld prüfen auch die gesendeten Daten. Rest nach geschlossenem Feld: M3 |
| N1 stumme Tasten | bestanden (Gerät offen) | Verbindung höchstens 2,5 s, Anklopfen 1,5 s, also bis 4 s; im Mac-Lauf fünf Tasten zusammen unter 3 s; wartende Tasten verworfen. Nebenwirkung: M1 |
| N2 neue Adresse | bestanden (Gerät offen) | gleiche Kennung → übernommen, unklar → Rückfrage, alter antwortet → zweiter; Kopplung hängt an der Geräte-Kennung und bleibt. Rest: M2 |
| P8 echte Geräte | offen (Inhaber) | – |

**Zählung:** durchgefallene ID P7 jetzt bestanden · N1–N3: 3 bestanden · durchgefallen 0 · offen 1

## Neue Aufgaben
**Schaltpult-M1 Neu koppeln geht nicht mehr (neu durch den Umbau, schwerster Befund)** · Hat der Fernseher die Kopplung vergessen (zurückgesetzt, Gerät dort gelöscht, bei Sony neuer Schlüssel), führt kein Weg zurück: (1) Samsung und LG zeigen „Zulassen“, die App wartet mit altem Schlüssel aber nur 6 s statt 45 s (Clients.swift, `known == nil ? 45 : 6`) und sagt „Keine Antwort in der Zeit“, ohne auf den Fernseher zu verweisen. (2) Google TV sagt „Bitte den Fernseher zuerst verbinden“; die Suche blendet bekannte Geräte aber aus (`scan`, DevicesView.swift) und meldet „Nichts gefunden“. (3) Über die Adresse von Hand springt `adopt` nur zurück aufs Pult, weil noch ein alter Schlüssel da ist. Vorher koppelte Antippen neu. Einziger Ausweg: Fernseher entfernen und neu anlegen. · Änderung: im Menü des Geräts und an der Fehlermeldung „Neu koppeln“ (alten Schlüssel löschen, `start`); bei LG-„PROMPT“ und Samsung-Wartezeit Hinweis „Bitte am Fernseher Zulassen wählen“ und 45 s. · Abnahme: Test mit Nachbau, der den alten Schlüssel ablehnt und nach 10 s zulässt → gekoppelt, ein Eintrag, gleicher Name.

**Schaltpult-M2 Neue Adresse, während die App offen war** · Nachgesehen wird nur, wenn das Pult neu erscheint oder der Fernseher gewechselt wird (`probe`, PultView.swift). Kommt der Nutzer in die im Hintergrund offene App zurück, meldet jede Taste nur „Der Fernseher antwortet nicht“. · Änderung: `probe` auch bei Rückkehr in die App und nach dem ersten `.notReachable`, höchstens einmal je Minute. · Abnahme: Test: Taste scheitert → `findAgain` läuft einmal, danach neue Adresse.

**Schaltpult-M3 „Gesendet“ nach geschlossenem Suchfeld (Google TV, am Gerät bestätigen)** · `seen` bleibt für die ganze Verbindung an, auch wenn der Fernseher danach Feldzähler 0 meldet. Dann gilt Text wieder als gesendet und wird im Eingabefeld gelöscht. · Änderung: Meldung mit Feldzähler 0 ohne Eingabe-Zähler setzt `seen` zurück. · Abnahme: Test: Feld 3/5, dann „kein Feld“ → `.noField`.

**Urteil:** Alle Aufgaben aus Lauf 1 erledigt. Funktion wegen M1 noch **nicht bestanden**.


---
# Design neu benotet (blind), Lauf 2

# Schaltpult (Zapuno) – Design-Blindprüfung
| Kriterium | Note | Beleg im Bild |
|---|---|---|
| leicht/modern | 8 | 4-pult: großer weißer Ring, klare Tasten; der grauviolette Grund auf jeder Seite macht es matter als Weiß |
| menschlich statt KI | 8 | Fernseher-Umriss mit Füßchen zeigt „Lautstärke 18“; 1-begruessung mit Häkchenliste ist dagegen Standard |
| eigenständig | 8 | Hoher Lautstärke-Schieber mit Zahl am Daumen ist eigen; Steuerkreuz mit grünem OK kennt man |
| Klarheit | 9 | 5-tafel: „Ein / Aus“, „Leiser“, „Lauter“ versteht jeder sofort |
| Handwerk | 7 | 26-tafel-groesste-schrift: Hinweis „Gesperrt …“ füllt vier Riesenzeilen, die Tasten darunter wachsen nicht mit |

Dunkel, Englisch sauber. Polnisch: „Poprzedni kanał“ bricht um, der Pfeil sitzt höher als bei „Następny kanał“ (31).

## Aufgaben nach Wirkung
**Schaltpult-D1 (Markenzeichen) – 4-pult, 5-tafel, 6-apps, 14, 29, 30.** Der Fernseher-Umriss ist die beste Idee, zeigt aber nur eine Textzeile und fehlt auf Tafel und Apps.
Lösung: Umriss 96 pt hoch auf Pult, Tafel und Apps an derselben Stelle; er spiegelt jede Taste: Lautstärke als Balken, Pfeil wandert in Druckrichtung, Sendername „ARD“ 28 pt, App-Name beim Öffnen, nach 2 s Ruhe zurück zum Gerätenamen. Ausschalten: Bild zieht sich zu einem Strich zusammen.
Abnahme: gleicher Umriss auf drei Seiten; nach Tipp auf ARD steht „ARD“ darin.

**Schaltpult-D2 – 26-tafel-groesste-schrift, 25-pult.** Gerade die Seite für Großeltern wächst nicht mit.
Lösung: Hinweis auf „Gesperrt“ mit Schloss kürzen (eine Zeile, höchstens 28 pt); Tasten 120 pt hoch, Schrift 30 pt; Sender zweispaltig. Auf 25 „Zurück“ und „Home“ nur als Symbol 28 pt.
Abnahme: Tastenschrift größer als der Hinweis; „Zurück“ nicht mehr kleiner als „Quelle“.

**Schaltpult-D3 – 18-pult-aus.** Fernseher antwortet nicht, aber alle Tasten sehen voll bedienbar aus; der Hinweis ist grau und 15 pt klein.
Lösung: Ring, Tasten und Schieber auf 35 % Deckkraft, OK grau #C9CED1; im Umriss „Keine Verbindung“ 20 pt schwarz, darunter grüner Knopf „Prüfen“ 44 pt.
Abnahme: genau ein farbiger Knopf auf der Seite (außer Ein/Aus).

**Schaltpult-D4 – 13-bezahlseite und 23-bezahlseite-kern.** Zwei verschiedene Bezahlseiten: „Einmal kaufen/Jahresabo“ gegen „Für immer/Jährlich“; 23 hat drei lose Verweiszeilen und eine Karte, die am Rand abgeschnitten ist.
Lösung: überall Fassung 13; in die leere Mitte den Umriss mit drei kleinen Fernsehern („Wohnzimmer, Küche, Oma“).
Abnahme: jeder Weg zur Bezahlseite zeigt dasselbe Bild.

**Schaltpult-D5 – alle hellen Seiten.** Grund #F2F2F7 wirkt wie iOS-Einstellungen, die weiße Menüleiste schneidet hart ab.
Lösung: Grund #FFFFFF, Tasten #F3F5F6 mit Haarlinie #E3E7E9, Schatten weg; Leiste gleicher Grund mit Haarlinie.
Abnahme: kein Farbsprung zwischen Inhalt und Menüleiste.

**Schaltpult-D6 – 6-apps, 20-zulassen.** YouTube als 120-pt-Kasten mit nur einem Wort, der Rest nackte Liste; beim Zulassen verblasst die Seite zu Nebel mit kleinem Kästchen.
Lösung: Apps als zweispaltige Kacheln 80 pt, Name 20 pt, zuletzt benutzte zuerst. 20: Umriss 200 pt mit nachgezeichnetem Knopf „Zulassen“, darunter Satz 22 pt und „Abbrechen“.
Abnahme: alle Apps gleich groß; auf 20 ist zu sehen, wie es am Fernseher aussieht, und es gibt einen Ausweg.


---

# Lauf 3, nachgeprüft 23.12.2026: Funktion BESTANDEN (echte Fernseher offen), Noten 7/7/7/8/6, noch nicht fertig

## Funktion
# Schaltpult (Zapuno) – Funktionsprüfung Runde 3, 23.12.
**Urteil: bestanden** (Quelltext, Tests mit nachgebautem Fernseher, Fotos). „Neu koppeln“ geht wieder. Echte Fernseher stehen aus; vor dem Hochladen einmal bauen.

**Stand:** e8a805760. Mac-Lauf 51237342667 selbst nachgesehen: grün, 60 Tests, 0 Fehler, App-Quelltext wie a3c168004. Der letzte Commit ist nicht gebaut. Pfade ab `Apps/Schaltpult/Sources/`.

| Punkt aus Runde 2 | Ergebnis | Beleg |
|---|---|---|
| M1 Neu koppeln | behoben (Gerät offen) | Unten |
| M2 Neue Adresse bei offener App | behoben (Gerät offen) | `RootView.swift:36` (Rückkehr), `Store.swift` `press` → `lookAgain`, höchstens einmal je Minute; Tests zählen die Suchen |
| M3 „Gesendet“ nach geschlossenem Feld | behoben (Gerät offen) | `AndroidTV.swift:376-382`; `testGeschlossenesFeldNimmtKeinenTextMehr` |
| P8 echte Geräte | offen | Inhaber |

**M1, versucht zu widerlegen**
- Drei Wege: Menü am Gerät, Fehlerzeile auf Pult/Tafel/Apps, Fehlerzeile in „Geräte“. Bei Samsung und LG entfernt `pair` den alten Schlüssel zuerst, wartet 45 s und stellt ihn bei Misserfolg wieder her.
- LG fragt trotz Schlüssel, Samsung schweigt 6 s, Google TV lehnt das Zertifikat ab: jedes Mal „nicht mehr gekoppelt“ mit „Neu koppeln“.
- Name, Platz und Eintrag bleiben (`Store.add`, `DevicesView.connect`).
- „Abbrechen“ beendet das Warten wirklich; bis die Leitung zu ist, bleibt die Seite höchstens etwa 5 s gesperrt.
- Eine Bezahlseite: Auch die Wege aus dem Kern öffnen `FullView`; Fragebogen und Zurücksetzen gehen weiter über den Kern.

## Offene Punkte
**S1 Niedrig: falscher Satz ohne Fernseher (neu)** · Ohne gespeicherten Fernseher eine Taste auf der Tafel tippen: „Zapuno ist mit diesem Fernseher nicht mehr gekoppelt.“ Es gibt keinen. Früher stand dort richtig „Bitte den Fernseher zuerst verbinden“. `Store.swift:174`, `TafelView` (`PageError()` auch ohne Gerät), Text `err.pair`. · Lösung: ohne Gerät eigener Fehler mit dem alten Satz in 8 Sprachen und Knopf zu „Geräte“. · Abnahme: Test `press` ohne Gerät → nicht `.needsPairing`.

**S2 Niedrig, am Gerät klären: langsamer Samsung gilt als „nicht mehr gekoppelt“** · `Clients.swift:240-248`: Jedes Schweigen von 6 s wird so gedeutet, auch wenn das Gerät nur aufwacht. Der Schlüssel bleibt erhalten, der Nutzer koppelt aber vielleicht unnötig neu. · Lösung, falls es am Gerät vorkommt: beim ersten Mal „Keine Antwort in der Zeit“ zeigen, erst beim zweiten Schweigen „Neu koppeln“.

**S3 Niedrig: Abbruch der App während der 45 s** · `Store.swift`, `pair`: Der alte Schlüssel ist in dieser Zeit gelöscht. Beendet iOS die App, muss neu gekoppelt werden, auch wenn der alte noch gegolten hätte. · Lösung: Schlüssel liegen lassen und dem Verbinden sagen, dass es ihn übergehen soll; erst bei Erfolg ersetzen.

## Tests
Kopplung, Ablehnung, Abbrechen und neue Adresse laufen durch die echten Klassen `TVStore` und `SamsungClient` gegen einen nachgebauten Fernseher mit echter Leitung; die Zusage kommt wirklich erst nach 10 s. Lücken: LG nur an der Erkennung der Frage, Google TV nur am Zustand geprüft; der Weg Fehlerzeile → „Geräte“ → Koppeln hat keinen Test.

## Nie übersetzter Commit e8a805760 (2 Zeilen)
Kein Fehler gefunden: `.center` passt zu `HStackLayout`, `size` ist in `PultView` vorhanden. Foto 35 zeigt noch die alte, nach unten versetzte Fehlerzeile, Foto 25 das kleinere Stumm-Symbol.

**Texte:** 245 Schlüssel, in 8 Sprachen gleich vollständig, Platzhalter gleich, keiner fehlt.
**Nur am Gerät:** Wortlaut „Zulassen/Akzeptieren“, Kopplung vergessen an Samsung, LG, Sony und Google TV, neue Adresse, Suchfeld am Google TV, VoiceOver am Schloss, Bewegung im Umriss.
**Inhaber:** P8, je Marke ein echter Fernseher; Ja zum Einreichen.

## Design (blind)
# Schaltpult (Zapuno): Design-Blindprüfung
Maße in pt bei 402 pt Bildschirmbreite, aus den Bildern abgelesen; Farben „ist“ sind geschätzt.

| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 7 | 7 | 7 | 8 | 6 |

**Eindruck:** Sofort als Fernbedienung verständlich, große Tasten, gute Sprache. Der gezeichnete Fernseher ist die beste Idee, bleibt aber meist ein leerer Kasten mit doppeltem Namen. Drumherum viele gleiche graue Kacheln.
**Muss bleiben:** gezeichneter Fernseher mit Beinen, besonders mit Lautstärke (4) und „Akzeptieren“ (20) · großer Lautstärke-Schieber am Daumen (4) · klares Steuerkreuz mit grünem OK · Tafel mit Sperre für Ältere (5) · markierte Modellnummer im Foto und das Wort „Geht“ (11) · nummerierte Prüfung (8) · Farbtasten (17) · abgeblendetes Pult ohne Verbindung (18).
## Aufgaben nach Wirkung
**Schaltpult-D1: Markenzeichen „Der kleine Fernseher antwortet“** (Schaltpult-4, 5, 6, 17, 29, 34) Stört: 17 und 29 zeigen „Beispiel“ doppelt direkt übereinander; auf 5 und 6 ist der Fernseher tote Fläche. Nur 4 (Lautstärke) und 34 („ARD“) zeigen, was er kann.
- Lösung: Fernseher überall gleich, 200 × 112 pt, mittig, 2 pt #14171A, Beine 10 pt. Er zeigt 1,5 s lang jede Eingabe: Pfeil 40 pt in Drückrichtung, „OK“, Ziffer 56 pt, „Netflix“, Ton-aus-Zeichen, Lautstärkebalken. Danach zuletzt gesendeter Sender oder App in #5B636E, sonst leer mit kleinem grünem Betriebslicht unten rechts. Nur „gesendet“, nie „läuft gerade“ behaupten. Ausschalten: Bild zieht sich in 0,3 s zu einer Linie zusammen; bei „Bewegung reduzieren“ einfacher Wechsel. Gerätename steht nur oben links.
- Abnahme: Neue Bilder mit Pfeil, Ziffer und „Netflix“ im Fernseher; der Gerätename kommt je Bildschirm nur einmal vor.
**Schaltpult-D2: Preis ehrlich in jeder Größe** (Schaltpult-27, bezahlseite-groesste-schrift, 13, 2) Stört: Bei größter Schrift fehlen „Kein Abo“ und „Jederzeit kündbar“; „4,99 €“ steht ohne „pro Jahr“. 2 nennt nur 4,99 € im Jahr, 13 wählt aber 19,99 € vor. Die drei Fernseher auf 13 sind leer.
- Lösung: Preiszeilen immer „19,99 € einmalig“ und „4,99 € pro Jahr“, Zusatz bleibt auch groß sichtbar (mindestens 20 pt). Text auf 2: „Zapuno Voll: 19,99 € einmalig oder 4,99 € pro Jahr.“ In den Fernsehern stehen die Raumnamen, die Zeile darunter entfällt.
- Abnahme: Auf 13, 27 und 32 steht der Zeitraum neben jedem Preis; 2 und 13 nennen dieselben Preise.
**Schaltpult-D3: Pult entlasten** (Schaltpult-4, 14, 17, 25, 30) Stört: 8 graue Kacheln mit Rahmen plus Kreuz plus Block; der Schieber (rund 72 × 510 pt, unten satt grün) ist die schwerste Fläche und zieht vom OK weg. „Prog“ ist ein Kürzel.
- Lösung: Schieber 56 pt breit, Spur #EEF1F4, Füllung hell #CFE8DC, Griff weiß mit Zahl 22 pt und 2-pt-Rand #0E8052. Kacheln ohne Rahmen, Fläche #F3F5F8. Erste Reihe Zurück, Start, Stumm; darunter „Sender“ als eine Wippe mit ⌄ und ⌃; Quelle, 123 und Tastatur als reine Symbole 44 pt mit Text 12 pt, ohne Fläche. Dunkel: Füllung #1E4D3A.
- Abnahme: Einzige sattgrüne Fläche im Inhalt ist OK; höchstens 5 Kacheln sichtbar; „Prog“ kommt nicht mehr vor.
**Schaltpult-D4: Fehler eindeutig zeigen** (Schaltpult-35, 18) Stört: 35 meldet „nicht mehr gekoppelt“, zeigt aber grünen Punkt und volle Tasten; der Kasten schiebt Quelle, 123 und Tastatur unter die Menüleiste.
- Lösung: Meldung in den Fernseher wie bei 18: „Bitte neu koppeln“ (20 pt) und Knopf 44 pt; Punkt orange #D97706, Tasten abgeblendet, roter Kasten entfällt.
- Abnahme: Auf 35 stehen alle Tasten an derselben Stelle wie auf 4, nichts ist angeschnitten.
**Schaltpult-D5: Erster Kontakt** (Schaltpult-3, 28, 1) Stört: „Fernseher einschalten“ liest sich wie ein Knopf, ist aber eine Bitte; kein Hauptknopf, drei gleich starke Wege. 1 ist Baukasten: Symbol, drei Haken, blasser Untertext. Auf 28 stößt der Knopftext an die Kante, der letzte Verweis ist angeschnitten.
- Lösung: 3: Titel „Ist Ihr Fernseher an?“, darunter „Wir suchen ihn gerade im WLAN …“; „Typenschild fotografieren“ als einziger grüner Knopf #0E8052, 56 pt, unten; Adresse und Ausprobieren in einer Zeile „Andere Wege“. 1: Symbol und Haken weg, dafür Fernseher aus D1 mit 260 pt Breite, der auf ein Steuerkreuz darunter reagiert, plus ein Satz 17 pt #4B5260. Knopfhöhe wächst mit, 14 pt Innenabstand.
- Abnahme: Genau ein grüner Knopf auf 3; kein Haken-Trio auf 1; 28 ohne gequetschten Text.
**Schaltpult-D6: Tafel wirklich für Oma** (Schaltpult-5, 24, 26, 31, 6) Stört: „Sender wählen“ (rund 15 pt) ist eine Einrichtungsaufgabe mitten zwischen Alltagstasten, auch bei „Gesperrt“; bei größter Schrift verdrängt sie Sender vor/zurück aus dem Bild (26). „Ein/Aus“ ist die größte Taste, obwohl Lautstärke und Sender häufiger sind.
- Lösung: Im gesperrten Zustand „Sender wählen“ ausblenden, ARD und ZDF je halbe Breite, 28 pt. Reihenfolge: Lautstärke, Sender vor/zurück, ARD/ZDF, zuletzt Ein/Aus. Tasten 104 pt hoch bis zur Menüleiste, Text 24 pt. Bei größter Schrift Fernseher auf 72 pt Höhe. Apps (6) als Zeilen 64 pt mit Trennlinie statt sechs weiterer Kacheln.
- Abnahme: 26 zeigt Lautstärke und Sender vor/zurück ohne Rollen; auf 5 steht kein Text unter 20 pt in den Tasten.

# Lauf 4 (neue Oberfläche), nachgeprüft 23.12.2026: Funktion nicht bestanden, Noten 9/9/9/8/8

# Schaltpult (Zapuno) – Funktionsprüfung Runde 4, neue Oberfläche, 23.12.
**Urteil: nicht bestanden.** Fast alles ist da und reicht bis zum gesendeten Befehl. Vier mittlere Punkte (M1–M4) vor dem Einreichen beheben; M1 und M2 sind durch den Neubau entstanden. S1 und S3 behoben, S2 nur auf dem Pult.

**Stand:** 9252449da; Mac-Lauf 51310373989 selbst nachgesehen: grün, App-Ordner gleich wie im Prüfstand e453955ba. Geprüft an Quelltext, Tests und einer Auswahl der Fotos. Pfade ab `Apps/Schaltpult/Sources/`.

## Mittel
- **M1 „Aus“ bleibt bei LG und Philips gesperrt (neu).** `TV/Store.swift:213-216`: Nach einem „Aus“ sendet die Taste nichts mehr und zeigt nur „Einschalten geht nur am Fernseher“, auch beim 2., 3., 10. Druck. Aufgehoben wird das nur durch eine andere Taste, App-Start, Gerätewechsel oder Koppeln. Alltag: abends aus, morgens mit der Original-Fernbedienung ein, App noch offen: „Aus“ ist tot. Ebenso, wenn LG auf „Aus“ gar nicht antwortete (`Clients.swift:475` wertet das als Erfolg). Alte Fassung sendete immer; steht so in B3 Abschnitt 7. · Lösung: Sperre nur 10 s gelten lassen und beim Zeigen des Blatts sofort aufheben (`sentOff = false`), der nächste Druck sendet; bei Rückkehr in die App (`probe`) ebenfalls aufheben. Test: Aus, Blatt, Aus → zweimal gesendet.
- **M2 Wege bei der Suche verloren (neu).** Ohne gespeicherten Fernseher fehlen Typenschild, Adresse und Beispiel (a) während der Suche und (b) bei „Gefunden“ (`Views/SearchView.swift:66-77`, Foto 25); vorher standen sie immer da. (b) Wird nur der falsche Fernseher gefunden (Nachbarraum, nicht koppelbar), bleibt allein „Nochmal suchen“. (a) Gerechnet rund 29 s: 8 Pakete × 6 Marken × 0,6 s (`Discovery.swift:90,111,128`), ohne Fortschritt; auch ein Treffer erscheint erst am Ende. „Jetzt ist er an“ beginnt von vorn. · Lösung: `OtherWays()` auch bei `.found` und spätestens nach 8 s während der Suche; die sechs Anschlüsse je Adresse gleichzeitig prüfen; Treffer sofort zeigen.
- **M3 Pult bei 320 pt Breite.** Betrifft iPhone SE/mini und einige weitere mit „Anzeigezoom: Größerer Text“, also gerade Ältere. `PultLayout.swift:78-87`: Zwischen den Säulen bleiben 72 pt; „Stumm“ (108) liegt je 18 pt unter Sender und Ton, der Fernseher ist 52 pt breit, „Keine Verbindung“ kaum lesbar, Ecktasten liegen auf dem Ring. Vom Erbauer nur als „eng“ gemeldet, `MasseTests` prüft erst ab 375. · Lösung: Säulenbreite = min(108, 0,27 × Breite), Stumm = min(108, Lücke − 8), Ring kleiner; 320×568 und 320×693 in `MasseTests` aufnehmen.
- **M4 Roku: Ziffern und Lieblingssender wohl ohne Wirkung (alt).** `Keymaps.swift:57` sendet `Lit_1` usw.; das sind Buchstaben für Textfelder, kein belegter Senderwechsel. Zapuno zeigt trotzdem „ARD“ und sagt „gesendet“. · Lösung: Lieblingssender über `launch/tvinput.dtv?ch=<Nummer>` (am Gerät prüfen, Schreibweise je nach Gerät verschieden); bis dahin bei Roku „Ziffern“ und Lieblingssender ausblenden oder als „nur für Texteingabe“ kennzeichnen.

## Niedrig
- **N1 S2 in „Verbindung prüfen“ offen.** `Store.swift:457-460` + `Discovery.swift:228`: Jede unklare Antwort (Samsung wacht auf, Zeitablauf) heißt „Bitte neu koppeln“ mit Knopf „Neu koppeln“; vorher nur Hinweis. Bei Roku und Philips ist der Satz falsch, die koppeln nicht. · Lösung: nur `needsPairing` oder fehlender Schlüssel → Koppeln; sonst „Keine Antwort in der Zeit“ und „Nochmal prüfen“.
- **N2 Einstell-Schritte in der Prüfung weg.** Samsung, Roku und Sony lesen sie nur noch nach einem Typenschild-Foto (Zustimmung zum KI-Dienst, 3 gratis); Sony hat wenigstens den Weg beim Schlüssel. „Dort die Steuerung per App erlauben“ sagt nicht, wo. · Lösung: in `CheckView` bei „Zugriff erlaubt“ = Fehler die Zeile „Am Fernseher einstellen“ (`Guide.steps`) aufklappbar.
- **N3 Google TV verschwindet mitten im Gebrauch.** `AndroidTV.swift:445-447` meldet Zeitablauf statt „nicht erreichbar“: Pult bleibt farbig, Mitte bleibt „OK“, „Prüfen“ fehlt (vorher in der Fehlerzeile). · Lösung: Zeitablauf beim Verbindungsaufbau als `.notReachable` werfen.
- **N4 Alte Taste nach Rückkehr möglich.** Wartende Tasten (höchstens drei) und die Wiederholung in `write`/`deliver` werden beim Wechsel in den Hintergrund nicht verworfen und könnten beim Zurückkommen noch ankommen; `RepeatArea` (`Keys.swift:12-24`) verlässt sich allein auf das Loslass-Signal von iOS. · Lösung: in `RootView` bei `phase != .active` `round += 1` und Wiederholungen stoppen.
- **N5 Datenschutz-Sätze widersprechen sich (alt).** „danach nicht gespeichert“ (`ds.sent.1`, `label.privacy`, Kamera-Abfrage) gegen `ai.2` „der Dienst kann es kurz vorhalten“. · Lösung: in allen „Wir speichern es nicht; der KI-Dienst kann es kurz vorhalten“, 8 Sprachen. Dazu `ai.3`: „im Profil“ → „unter Ich“ (de, en).
- **N6 Schnelles Schieben am Ton verschluckt Schritte.** `Pillars.swift:96` + `Store.swift:211`: Ab drei offenen Befehlen fallen weitere weg, „16 pt = ein Schritt“ gilt dann nicht. · Lösung: beim Schieben fehlende Schritte merken und nachsenden, beim Loslassen verwerfen.
- **N7 VoiceOver beim Öffnen einer Seite.** Seiten liegen nur übereinander, die Ansage „Bildschirm gewechselt“ fehlt (`RootView.swift:14-24`); der Fokus kann hängen bleiben. Gescheiterter Text wird nicht angesagt (`KeyboardView.swift:86`). · Lösung: `AccessibilityNotification.ScreenChanged().post()` bei Wechsel von `nav.path`/`step`; Fehler ansagen.
- **N8 Prüfen ohne Fernseher** (Ich → Verbindung prüfen) sagt „ins selbe WLAN wie der Fernseher wechseln“ (`Store.swift:435-437`). · Lösung: Satz `err.none`.

## Funktionen alt → neu
- **Da, bis zum Befehl verfolgt:** Ein/Aus (Einschränkung M1), Pfeile, OK, Zurück, Start, Quelle, Ton, Stumm, Sender, Ziffern, Info, Menü, Farbtasten, Text, Wischfläche, Abspielen/Pause, Tafel, Lieblingssender, Apps und Reihenfolge, Suche, Adresse, Koppeln, Umbenennen, Entfernen, neue Adresse, Typenschild, Bezahlseite, Ich, Löschen. **Halb:** Prüfen (N1, N2), Suche (M2), Roku-Ziffern (M4). **Weg:** Fortschritt der Suche, Einstell-Schritte in der Prüfung.
- Leeres Lieblingsfeld nur entsperrt: vertretbar, der Hinweis „2 s halten, dann Sender wählen“ steht da, solange alle leer sind.
- **Befehle:** Samsung, Sony, Philips, Google TV, Roku-Grundtasten und LG-Zeigertasten passen zu bekannten Listen; Abspielen/Pause jetzt richtig (Umschalten bei Roku, Philips, Google TV; sonst zwei Tasten). „Aus“, „HDMI 1“, „Ton an“ ehrlich beschriftet. LG „Quelle“ (`launchInputPicker`) fand ich öffentlich nicht belegt.
- **Koppeln:** S1 (`Store.swift:209`) und S3 (`:417-428`) behoben. Abbruch, Zeitablauf (45 s), falscher Code, Abbruch der App, neue Adresse, zwei gleiche Marken: im Quelltext schlüssig.
- **Festhalten:** Loslassen und Seitenwechsel stoppen; danach kommen höchstens zwei wartende Schritte. Hintergrund siehe N4. Reihenfolge bleibt, Echo 2 s, alte Daten und Kauf-Kennungen bleiben.
- **Bezahlseite:** vollständig (Betrag, Zeitraum, Verlängerung, Kündigen, Wiederherstellen, Links); keinen Gratis-Test. Kündigen auch neben dem Einmalkauf. 8 Sprachen vollständig (Prüfskript ohne Fehler).
- **„Bewegung reduzieren“, Unterscheiden ohne Farbe, Tippflächen ab 375 pt:** im Quelltext in Ordnung.

## Tests
Echte Regeln, auch gegen nachgebauten Fernseher. Umgedreht: „zuletzt geöffnete zuerst“ (neue Vorgabe, berechtigt); entfernt: `answers` (Merkmal gelöscht, berechtigt). `testNachAusWirdNichtNochmalGesendet` schreibt den Fehler M1 fest und muss mit geändert werden. Lücken: 320 pt, Suchzustände der Seite, Hintergrund, Roku-Sender, Zeitablauf Google TV.

**Nur am Gerät:** alle Marken koppeln und steuern, LG „Quelle“, Roku-Sender, Samsung beim Aufwachen, Festhalten beim Wechsel in den Hintergrund, VoiceOver, Tastgefühl, echter Kauf.
**Inhaber:** je Marke ein echter Fernseher (mindestens Samsung, LG, Google TV; Roku wegen M4); Ja zum Abweichen von B3 bei M1 und M2; Ja zum Einreichen.

# Schaltpult (Zapuno) – Design-Blindprüfung, 80 Bilder
| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

**Urteil:** Sehr starke, eigene App: drei Tastenfarben, ein kleiner Fernseher, kein Standard-Baukasten. Zur glatten 9 fehlen der Ausschalter, die Tafel (gerade für Ältere) und die Dunkelansicht.

**Muss bleiben:** Aufteilung Sender links / Ton rechts / Steuerkreuz unten (01) · der Strich-Fernseher als Antwortfeld in allen Zuständen (01, 05, 09, 10, 12) · grau, wenn nichts geht, und genau ein blauer Knopf „Prüfen“/„Koppeln“ im Kreuz (06, 23) · Ziffernblock an derselben Stelle (33) · ruhige, ehrliche Bezahlseite (07) · Beschriftung an fast jeder Taste.

## Aufgaben nach Wirkung
### Schaltpult-D1 – Tafel auf kleinem iPhone mit großer Schrift (69b)
- Stört: Sendertasten hart abgeschnitten, „Aus“ gar nicht zu sehen, kein Hinweis auf mehr. Trifft genau die Älteren, für die die Tafel da ist.
- Lösung: Bei Höhe ≤ 667 pt den Kopf aus 65 auch bei großer Schrift nehmen (Titel, Fernseher 88×56 pt, Schloss in einer Zeile; „Wohnzimmer“ entfällt; passt es nicht, vom Schloss nur das Symbol). Ton- und Senderblock je 118 pt, Kreise 96 pt, „Aus“ 64 pt, „Zum Pult“ 48 pt; Abstände 8–16 pt. Nichts rollt.
- Abnahme: 69b zeigt drei ganze Kreise, darunter „Aus“ vollständig und „Zum Pult“.
### Schaltpult-D2 – Ausschalter liest sich wie ein Zustand (01, 06, 22, 23, 24, 62, 80)
- Stört: „Wohnzimmer … Aus“ ohne Tastenform wirkt wie „Fernseher ist aus“. Auf der Tafel ist dieselbe Taste umrandet mit rotem Zeichen (02). In 22 ist der Fernseher aus, das Pult dahinter aber bunt, mit Ton 18 und „Aus“. In 06, 23 und 24 bleibt „Aus“ kräftig, obwohl nichts erreichbar ist. 62 und 80 brechen klein in zwei Zeilen um.
- Lösung: Kapsel wie „Stumm“: Höhe 44 pt, Rand 1 pt #8A8FA8, Zeichen 20 pt #C0321F (dunkel #FF8F7A), Text 17 pt. Immer ein kurzes Wort: FR „Arrêt“ (wie 74), ES „Apagar“. Ohne Verbindung Zeichen und Text #5F6580. Nach dem Ausschalten: Tasten grau wie 06, Zahl 18 weg, Fernseher grau umrandet mit „Aus“, Kapsel heißt „Ein“.
- Abnahme: 01 zeigt oben rechts eine erkennbare Taste mit rotem Zeichen; 22 zeigt hinter dem Blatt ein graues Pult; 62 und 80 einzeilig.
### Schaltpult-D3 – Dunkelansicht: schlammige Flächen, daraus das Leuchtpult machen (90, 91, 92)
- Stört: Braunrot #5A251F und Oliv #4B3C05 sind schwere Erdtöne, die Hauptansicht im dunklen Zimmer verliert die Frische von 01.
- Lösung: Wie nachleuchtende Tasten: Senderflächen, Tonflächen, Kreuz und Ziffernblock alle #181B28; Farbe nur als 2-pt-Kontur und Zeichen: Sender #FFA08C, Ton #FFD43B, Kreuz/Ziffern #7F9BFF. OK bleibt voll #7F9BFF. Kein Schein, kein Verlauf. Ohne Verbindung (93) entfallen die farbigen Konturen.
- Abnahme: 90–92 ohne Braun oder Oliv; Sender und Ton sind an leuchtender Kontur sofort zu unterscheiden.
### Schaltpult-D4 – Markenzeichen: Der Fernseher antwortet in der Farbe der Taste (01, 35, 02)
- Stört: Der Fernseher ist die beste Idee der App, zeigt aber jede Antwort gleich: dunkle Schrift, dünner blauer Rand (01, 35). Aus dem Augenwinkel sieht man nicht, was ankam.
- Lösung: Nach bestätigtem Druck füllt sich der Bildschirm 1,2 s flächig: Sender #FFB3A6 mit „ARD“, Ton #FFD95A von unten bis zur Lautstärke (18 = 18 %) mit „18“, Kreuz #2B55EE mit weißem Pfeil. Dann 0,3 s zurück zur Ruhe (20). Ohne Antwort keine Farbe. Auf Pult und Tafel gleich; bei „Bewegung reduzieren“ harter Wechsel. Text hell #0F1430, dunkel dieselben Füllungen.
- Abnahme: 01 mit lachsfarbenem Bildschirm, 35 mit blauem; neues Bild „lauter“ mit gelbem Pegel.
### Schaltpult-D5 – Tafel: Abstand, Leerstelle, Name (02, 24, 36, 66, 75)
- Stört: „Aus“ klebt etwa 12 pt unter den Sendern (02), im Dunkeln leicht verdrückt, darunter ist Platz frei. 36 hat ein Loch, und „2 s halten“ sagt nicht, was. In 66 stößt „Prüfen“ fast an die Tasten. „Grand“ (75) ist als Titel unverständlich.
- Lösung: 28 pt zwischen Kreisen und „Aus“ (kleines iPhone 16). In 36 drei Kreise wie in 37, Rand gestrichelt #8A8FA8, „+“ grau; Hinweis „Schloss oben 2 s halten, dann Sender wählen“. In 66 je 10 pt über und unter „Prüfen“. Titel „Große Tasten“ / „Grandes touches“ / „Duże klawisze“; unten im Pult „Groß“ / „Grand“ / „Duże“.
- Abnahme: 02 mit deutlicher Lücke über „Aus“, 36 ohne Loch, 75 mit Titel „Grandes touches“.
### Schaltpult-D6 – Feinschliff Kanten und Lesbarkeit (07, 13, 14, 28, 57, 69, 77)
- Stört: Flächen und Hauptknopf haben zwei Breiten (07, 14: Rand 16 gegen 24 pt). Vorgabetext nur rund 2:1 Kontrast (13, 28). „Wischen / Tippen ist OK“ bleibt bei großer Schrift klein (57). 69 schneidet den Gratis-Satz ab. 77 hat zwischen den Preisen eine etwa dreimal so große Lücke wie 07.
- Lösung: Hauptknopf auf 16 pt Rand, wo eine Fläche darüber steht. Vorgabetext #686E88. In 57 „Wischen“ 26 pt, „Tippen = OK“ 20 pt. In 69 den Gratis-Satz ganz über die Preise setzen. Preisabstand überall 14 pt.
- Abnahme: 07 und 14 mit einer Kante; „Suchwort“ klar lesbar; 69 ohne halben Satz; 77 wie 07.


---
# Runde 5 (23.12.)

# Schaltpult (Zapuno) – Funktionsprüfung Runde 5, 23.12.
**Urteil: nicht bestanden.** M2, M3, M4 und N1, N3–N8 sind behoben. M1 und N2 nur teilweise. Vier mittlere Punkte (P1–P4) vor dem Einreichen beheben, alle klein.

**Stand:** 7ba0fea4c. Lauf 51324408946 selbst nachgesehen: grün, 102 Tests, 0 Fehler. Prüfstand ea9b77326 unterscheidet sich nur in `scripts/aktive_apps.txt`, der App-Ordner ist gleich. Geprüft an Quelltext, Tests, Protokoll und einer Auswahl der Fotos. Pfade ab `Apps/Schaltpult/Sources/`.

## Mittel
- **P1 LG: „Aus“ kann den Fernseher wieder einschalten (Rest von M1).** Nach dem Blatt oder nach 10 s sendet „Aus“ wieder `system/turnOff` (`TV/Store.swift:272-273`, `Clients.swift:485`), ohne zu fragen, ob er noch an ist. LG-Geräte mit „Quick Start+“ bleiben im WLAN erreichbar und können davon angehen: Die Home-Assistant-Bibliothek aiowebostv sperrt `power_off` deshalb, solange er aus ist. Das Pult wird nach 10 s außerdem wieder farbig, sobald nur der Anschluss offen ist (`Store.swift:185-189,474`). · Lösung: bei LG vor `turnOff` und in `probe` den Zustand abfragen (`ssap://com.webos.service.tvpower/power/getPowerState`). Bei „Active Standby“, „Suspend“, „Power Off“ nichts senden, Pult grau lassen, Blatt zeigen; ohne Antwort senden wie bisher. Test mit nachgebautem LG: Zustand „Active Standby“ → kein zweites `turnOff`. Philips „Standby“ am Gerät prüfen.
- **P2 Umschaltende Marken: Die 3 Sekunden zählen ab dem Druck, nicht ab dem Senden (Rest von M1).** `Store.swift:266-269`. Baut Zapuno die Leitung erst neu auf (Samsung bis rund 10 s, `TVSocket.swift:47,81`, `Clients.swift:254`), wird ein zweiter Druck nach 3 s angenommen; beide gehen direkt nacheinander hinaus: aus und wieder an. Der gesperrte Druck bleibt zudem ganz stumm (kein Tastgefühl, kein Wort). · Lösung: solange ein Ein/Aus wartet oder läuft, kein zweites annehmen; `powerAt` erst nach dem Senden setzen; gesperrten Druck mit leichtem Tastgefühl und „Ein / Aus“ im Fernseher beantworten. Test: `bremse` 4 s, Druck bei 0 und 3,5 s → einmal gesendet.
- **P3 Fernseher hinzufügen: Ein Treffer schließt das Typenschild-Foto (neu).** Beim Hinzufügen liegt das Foto über der Suche. Kommt jetzt ein Treffer, ruft `Views/SearchView.swift:38` `nav.close(.search)`, und das schließt auch alles darüber (`AppNav.swift:39-41`): Die Kamera verschwindet mitten im Foto. Entstanden, weil die Wege nun schon während der Suche dastehen. · Lösung: nur schließen, wenn `nav.path.last == .search`; sonst nur `.search` aus dem Stapel nehmen (`path.removeAll { $0 == .search }`). Test: Weg [Geräte, Suche, Typenschild], Treffer → Typenschild bleibt.
- **P4 Roku: „Alles in Ordnung“, obwohl er Tasten ablehnt (Rest von N2).** `RokuClient.connect` wertet die Antwort nicht aus (`Clients.swift:133-136`). Die Prüfung meldet „Zugriff erlaubt“, während jede Taste „hat abgelehnt“ (403) bringt; „Am Fernseher einstellen“ erscheint dann nie (`CheckView.swift:16-18`), Foto 44 zeigt einen gestellten Zustand. Laut Roku-Unterlagen (ab OS 14.1) muss „Steuerung durch mobile Apps“ auf „Aktiviert“ stehen, `guide.roku.2` sagt „Standard“. · Lösung: Status prüfen (401/403 → `.denied`); nach einer 403 auf eine Taste das merken und in der Prüfung als „abgelehnt“ zeigen; Satz in 8 Sprachen auf „Aktiviert“ ändern, am Gerät bestätigen.

## Niedrig
- **P5 LG, Philips: verworfenes „Aus“ (Rest von M1).** Scheitert die Taste davor, wird „Aus“ still verworfen (`Store.swift:285`), `sentOff` bleibt aber stehen und keine andere Taste hebt es auf (`:304` prüft nur `isOff`). Der nächste Druck zeigt nur „Einschalten geht nur am Fernseher“, erst der übernächste sendet. Bei den anderen Marken bleibt `powerAt` ebenso stehen (3 s). · Lösung: beim Verwerfen `if turnsOff { wake() }; if key == .power { powerAt = nil }`.
- **P6 LG, Philips: Doppeltipp.** Kommt der zweite Druck, bevor das erste „Aus“ bestätigt ist, heißt die Taste nach dem Blatt „Ein“ (`isOff`), sendet aber „Aus“ (`sentOff` ist schon gelöscht). · Lösung: `if turnsOff && (sentOff || isOff)`.
- **P7 320×568, Ziffern:** Felder rechnerisch 43 statt 44 pt hoch (`PultLayout.swift:56`: 178 pt, vier Reihen, drei Linien); der Test misst nur den Block. · Lösung: Höhe 182, `colorsY` 4 tiefer (normale Schrift: Reihe prüfen), Feldhöhe in `MasseTests`.
- **P8 Weitersuchen unter „Geräte“ unsichtbar:** Nach dem ersten Treffer läuft die Suche dort ohne Hinweis weiter (`DevicesView.swift:98-110`). · Lösung: `devices.on.sub` zeigen, solange `isSearching`.
- **P9 `STORE.md:43,96,279` (und Übersetzungen)** werben noch mit dem „Lautstärke-Rad“, das es nicht mehr gibt. · Lösung: „hohe Ton-Säule“.

## Punkte aus Runde 4
- **M1 teilweise:** Dauer-Sperre weg, Rückkehr in die App und Blatt heben auf (`Store.swift:172-191,365-373`); Rest P1, P2, P5, P6. Nach Abriss beim Senden keine Wiederholung bei Samsung und Google TV (`Clients.swift:311`, `AndroidTV.swift:622`): richtig.
- **M2 behoben:** Wege von Anfang an und bei „Gefunden“ (`SearchView.swift:66-81`), Treffer sofort, keine doppelten (`Connector.swift:78`), Abbruch sauber (`Discovery.swift:138`). Gerechnet rund 7 s. Neu dabei: P3.
- **M3 behoben:** Maße für 320×568 und 320×693, Wörter in 8 Sprachen im Test; Fotos 81, 81a, 82a, 83a, 84, 89 ohne Überlappung (Rest P7).
- **M4 behoben:** keine Ziffern, keine Lieblingssender, dafür „Info“; 404 gilt als Fehler (`Keymaps.swift:57`, `Clients.swift:166`). Alte Lieblingssender bleiben gespeichert und lesbar, bei Roku nur ausgeblendet; nichts Totes auf dem Pult.
- **N1, N3, N4, N5, N6, N7, N8 behoben** (`Discovery.swift:224-274`, `AndroidTV.swift:447,573`, `Store.swift:359-373`, `Clients.swift:683`, `Store.swift:342-356`, `RootView.swift:33-48`). N7 nur am Quelltext. **N2 teilweise** (P4).

## Neu durchgesehen, ohne Befund
Reihenfolge und Verfall der Tasten (10 s, auch beim zweiten Versuch), Texteingabe, Echo (Ziffern 2 s, sonst 1,2 s), Gratisgrenze, Kauf und Bezahlseite, „Bewegung reduzieren“, Sprachen (Prüfskript ohne Fehler).

## Tests
90 → 102: 14 neue, 2 verschwunden. `testNachAusWirdNichtNochmalGesendet` → `testAusWirktImmerWieder` (berechtigt, muss für P1 um den LG-Zustand ergänzt werden). `testWoEinschaltenGehtWirdImmerGesendet` → `testUmschaltendeMarke…` (berechtigt, prüft aber nur schnelle Fernseher, siehe P2). `Lit_3` umgedreht (berechtigt). Leicht gelockert: Kopfrand 24 → 16 pt, Schloss mit 44 statt 110 pt geprüft; unbedenklich. `testTafel` strenger. Die Regeln sind echt, auch gegen nachgebaute Fernseher.

**Nur am Gerät:** LG/Philips nach „Aus“, Roku 403, Suche mit bis zu 144 Verbindungen zugleich, Hintergrund, VoiceOver, Tastgefühl, echter Kauf.
**Inhaber:** je ein echter LG, Samsung, Roku und Google TV; Datenschutz- und Hilfeseite: Die App verlinkt `…/schaltpult/privacy.html` und `support.html` (`Recipe.swift:49-51`), im Repo fand ich dafür keine Datei, die Adresse war von hier nicht erreichbar. Vor dem Einreichen müssen beide da sein und zu den neuen Sätzen passen. Danach sein Ja zum Einreichen.


# Schaltpult – Design-Blindprüfung (nur nach Bildern; Maße in Bildpunkten, Bildbreite 414 ≈ pt)

| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

**Begründung.** Leicht: weißer Grund, drei Farben mit fester Bedeutung, keine Karten. Menschlich: der gezeichnete Fernseher, der antwortet, ist eine echte Idee. Eigenständig: keine andere App auf start-1/2 sieht so aus. Klarheit: der Stumm-Zustand ist nicht ablesbar (21, 74). Handwerk: Textschnitt (56), Punkt fehlt auf der Tastatur (28), Wörter an der Kante (61).

**Muss bleiben:** Aufbau von 01 (Sender links, Ton rechts, Kreuz in Daumennähe) · Fernseher als Antwortfläche (01, 35, 35a) · Rosa = Sender, Gelb = Ton, Blau = Steuern · getrennter Zustand mit genau einer blauen Taste (06, 24) · beschriftete Tasten · Gesperrt/Offen (36, 37) · ehrliche Bezahlseite (07) · Mitwachsen bei großer Schrift (50, 52, 53, 69a).

## Aufgaben nach Wirkung
**Schaltpult-D1 – Stumm am Fernseher zeigen** (21-pult-stumm, 74-pult-fr)
Stört: Bei Stumm zeigt der Fernseher nur das Logo. Einziger Hinweis sind die fehlende 18 und die Taste „Ton an“, die sich auch als „der Ton ist an“ lesen lässt; „Activer“ sagt nicht, was.
Lösung: Solange stumm ist, steht im Fernseher dauerhaft der durchgestrichene Lautsprecher, 40 pt, #12152E, auf Fläche #FFDB5E (dunkel siehe D2); andere Rückmeldungen überdecken ihn kurz, dann kehrt er zurück. Taste bleibt gelb, Text „Ton einschalten“ / „Remettre le son“, zweizeilig 15 pt ohne Symbol. In der gelben Säule bleibt die letzte Zahl in #5B5F80 durchgestrichen stehen, falls bekannt. **Abnahme:** Auf 21 und 74 erkennt man „stumm“ am Fernseher, ohne die Taste zu lesen.

**Schaltpult-D2 – Dunkel wirklich ruhig** (90-dunkel-pult, 91, 92-dunkel-tafel)
Stört: 2-pt-Leuchtränder um fast jede Taste wirken wie Neonschild und schwerer als die randlosen hellen Flächen; der volle rosa Fernseher ist im dunklen Zimmer die hellste große Fläche.
Lösung: Ränder an Säulen, Kreuz, Ziffernblock und Sendertasten weg, dafür matte Flächen: Sender #3A2529, Ton #383119, Steuern #1E2850. Zeichen behalten ihre hellen Farben. Fernseher: Rand weiß 2 pt, Fläche #3A2529, „ARD“ in #FFB3A7; bei Ton #383119 mit Gelb. OK bleibt die einzige kräftige Fläche. **Abnahme:** 90–92 zeigen dieselben randlosen Formen wie 01, 33, 02; hellste große Fläche ist nur OK. Im getrennten Zustand (93) bleiben die Flächen grau.

**Schaltpult-D3 – Markenzeichen: das Bild geht aus wie bei der Röhre** (01, 06, 22-blatt-einschalten)
Stört: Der Fernseher antwortet auf jede Taste, doch beim stärksten Moment, dem Ausschalten, steht nur „Aus“ im Rahmen.
Lösung: Nach bestätigtem Aus zieht sich das Bild in 0,18 s zu einer waagerechten Linie (3 pt, #2F55F0) zusammen, in 0,14 s zu einem 8-pt-Punkt; der Punkt bleibt 0,4 s, dann „Aus“. Zugleich verlieren die Tasten in 0,3 s ihre Farbe; ein weicher Tastimpuls. Beim Einschalten rückwärts. Bei „Bewegung reduzieren“ nur 0,2 s Überblenden. Nirgends sonst einsetzen. **Abnahme:** Drei Standbilder (Linie, Punkt, „Aus“) auf Pult und Großen Tasten; bei fehlender Verbindung läuft es nicht.

**Schaltpult-D4 – Punkt für die Adresse** (28-adresse)
Stört: Die Vorgabe zeigt „192.168.178.40“, die Tastatur bietet nur ein Komma. Ältere kommen hier nicht weiter; ob das Komma umgewandelt wird, ist nicht zu sehen.
Lösung: Komma beim Tippen sofort als Punkt einsetzen und unter dem Feld ergänzen: „Komma wird zum Punkt.“ (15 pt, #5B5F80). Leeres Feld: Beispiel als „z. B. 192.168.178.40“, damit es nicht wie eine Eingabe wirkt. **Abnahme:** Neues Bild mit getippter Adresse voller Punkte, „Prüfen“ blau.

**Schaltpult-D5 – Große Schrift und lange Wörter sauber** (56-gross-suche, 61-gross-pult-pl)
Stört: „Adresse eingeben“ wird direkt über dem Knopf mitten durch die Buchstaben geschnitten, ohne Trennung (53 löst das mit Linie). „Głośność“ und „Czerwony“ haben nur rund 5 pt bis zum Tastenrand.
Lösung: 56: Fernseher bei großer Schrift auf 130 × 80 pt, Knopfbereich weiß mit 1-pt-Linie #E3E5EE und 12 pt Luft darüber wie auf 53. 61: seitlich mindestens 10 pt frei, Schrift nur dort bis 85 % verkleinern. **Abnahme:** 56 zeigt „Adresse eingeben“ vollständig; auf 61 berührt kein Wort optisch den Rand.

**Schaltpult-D6 – Apps in Daumennähe** (03-apps)
Stört: Sechs Tasten kleben oben unter dem Fernseher, die untere Bildhälfte ist leer; einhändig ist das der weiteste Weg.
Lösung: Titel und Fernseher bleiben oben; Raster nach unten setzen, letzte Reihe 24 pt über „Reihenfolge ändern“, dieses 24 pt über dem unteren sicheren Rand. Tasten 80 statt 66 pt hoch, Namen 20 pt, Abstand 12 pt; ab neun Apps normal rollen. **Abnahme:** Alle sechs Tasten liegen in der unteren Bildhälfte (y über 450 von 900), der Freiraum zwischen Fernseher und Raster.


# Schaltpult (Zapuno) – Funktionsprüfung Runde 6, 23.12.
**Urteil: nicht bestanden, wegen eines einzigen mittleren Punkts: ein Satz in der Zustimmung stimmt nicht (Q1, reine Textänderung).** P1–P9 sind behoben. An der Steuerung selbst ist nichts Mittleres oder Schweres offen.

**Stand:** a564af131; danach nur Fotos (App, Kern und Proxy ohne Unterschied). Lauf 51346359229 selbst nachgesehen: grün, 123 Tests, 0 Fehler. Prüfstand c1c8d1891 unterscheidet sich nur in `scripts/aktive_apps.txt`. Geprüft an Quelltext, Tests, Protokoll und einer Auswahl der Fotos. Pfade ab `Apps/Schaltpult/Sources/`.

## Mittel
- **Q1 Die Zustimmung vor dem Foto sagt „Gesendet wird nur das Foto … ohne Standort“ (`ai.1`, Foto 30), die Kamera „Nur dieses Foto wird übertragen“ (`label.privacy`).** Mitgeschickt werden auch Sprache, Land (Region) und eine dauerhafte zufällige Kennung (`Packages/PhotoCore/…/AI/AnalysisClient.swift:136-141`). „Was Zapuno speichert“ und die Datenschutzseite sagen es richtig, die App widerspricht sich also. Der Fehler ist älter als diese Runde; der Erbauer nannte nur den Kamera-Satz. Mittel, weil jeder, der ein Typenschild fotografiert, auf dieser Grundlage zustimmt. Technisch entsteht kein Schaden. · Lösung, 8 Sprachen: `ai.1` = „Gesendet werden das Foto vom Schild, dazu Sprache, Land und eine zufällige Kennung gegen Missbrauch. Verschlüsselt und ohne genauen Standort.“ `label.privacy` = „Übertragen wird das Foto, dazu Sprache, Land und eine zufällige Kennung. Wir speichern es nicht; …“ (Satzende unverändert, daran hängt der Test). `STORE.md:114` und die übrigen Sprachen ebenso. Test: keiner der beiden Sätze enthält „nur“ bzw. „only“.

## Niedrig
- **Q2 VoiceOver sagt „Ein / Aus gesendet“, obwohl nichts gesendet wurde.** Beim gesperrten Druck in den 3 s nach dem Umschalten ist `saying` leer (`TV/Store.swift:299`), dann gilt der Satz „… gesendet“ (`:241`). Sehende sehen dasselbe Bild wie nach dem Senden. · Lösung: in beiden Fällen einen eigenen Satz übergeben, z. B. „Einen Moment“.
- **Q3 Roku, Sony: Bricht die Leitung ab, nachdem „Ein / Aus“ hinausging, gilt es als „nicht gesendet“** (`Store.swift:328`, `Clients.swift:118`); die 3-Sekunden-Sperre entfällt. Vorher kommt der Satz „antwortet nicht“, ein weiterer Druck ist also bewusst. · Lösung: bei Umschaltern `.notReachable` nach dem Senden als `.unclear` werten.
- **Q4 Tabelle ungenau:** „Mit der Original-Fernbedienung eingeschaltet: alle 10 s die Frage“ gilt nur, solange der Fernseher im WLAN bleibt. Ist er ganz weg, endet die Abfrage nach der ersten vergeblichen (`:207`, `:532-535`). Das Pult zeigt „Keine Verbindung“, bis man drückt oder zurückkehrt. Keine tote Taste. · Lösung: Tabelle berichtigen oder bei „Keine Verbindung“ nach „Aus“ im selben Takt weiterfragen.
- **Q5 Philips lehnt die Testtaste ab (401/403):** Der Satz dazu erscheint, danach steht wieder „Noch nicht geprüft“, weil nur `.denied` gemerkt wird (`:330`, `Clients.swift:658`). · Lösung: `.unsupportedModel` merken und in der Prüfung als „nicht unterstützt“ zeigen.
- **Q6 „Was Zapuno speichert“ und Datenschutzseite sind unvollständig.** Es fehlen: gelesene Typenschild-Ergebnisse (`ResultCache.swift`, 14 Tage gültig), Zähler der Gratis-Prüfungen, in der App auch Baujahr, Gerätekennung und die zufällige Kennung. „Alle Daten löschen“ lässt Sprache, zufällige Kennung und den Google-TV-Ausweis im Schlüsselbund stehen (`MeView.swift:175-183`); die Kennung bleibt auch nach Löschen der App (`Keychain.swift:4`). · Lösung: beides nennen, Sprache und Ausweis mitlöschen.
- **Q7 Fotos 44 und 85:** Text direkt über dem Knopf angeschnitten (vom Erbauer genannt). Er rollt. · Lösung: Linie wie auf Foto 56, in `CheckView.swift:47` und `SearchView.swift:33` (dort heute nur bei großer Schrift).

## Punkte aus Runde 5
- **P1 behoben** (`Store.swift:323`, `Clients.swift:465-480,675-683`): fragt vor jedem „Aus“; meldet er „aus“, geht nichts hinaus. Ohne Auskunft sendet Zapuno wie bisher, das Restrisiko bleibt dort.
- **P2 behoben** (`PowerSwitch.swift:62-89`; Test mit 4 s Bremse). **P5, P6 behoben** (`Store.swift:315-318`, `PowerSwitch.swift:64-65`).
- **P3 behoben** (`AppNav.swift:44`, `SearchView.swift:42`). Der Test prüft nur den Seitenstapel; die Kamera behält am Quelltext ihren Platz.
- **P4 behoben** (`Clients.swift:139,171`, `Store.swift:657-660`, `CheckView.swift:16,75`; Fotos 44, 44a). **P7 behoben** (`PultLayout.swift:56`, Feld 44 pt, Foto 82a).
- **P8 behoben** (`DevicesView.swift:108`). **P9 behoben** in `STORE.md`; das „Rad“ steht nur noch in internen Papieren.

## Ein/Aus: selbst durchgespielt, sonst ohne Befund
- **Fernseher gewechselt mitten im Senden:** Der Zustand hängt am jeweiligen Gerät. Das „Aus“ geht an den alten, seine Abfrage endet; bei der Rückkehr wird neu gefragt. Zwei Fernseher beeinflussen sich nicht, nur die Warteschlange ist gemeinsam.
- **Späte Antwort:** Eine Auskunft von vor dem letzten Wechsel zählt nicht (`PowerSwitch.swift:94`). **Keine Antwort:** nach 1,5 s weiter, die Taste bleibt nutzbar.
- **Abfrage neben anderen Tasten:** läuft in derselben Reihe, eine Taste wartet höchstens kurz. **Hintergrund:** Die Abfrage endet und beginnt nach der Rückkehr neu. Akku unkritisch: nur bei LG und Philips, nur solange „Aus“ gilt und die App vorn ist.

## Neu durchgesehen, ohne Befund
- **LG-Recht `READ_POWER_STATE`:** Neu koppeln ist nicht erzwungen, der alte Schlüssel wird weiter benutzt. Lehnt er die Frage ab, sendet Zapuno wie bisher; fragt er neu, erscheint „Koppeln“ (`Clients.swift:411,466-470`). Ablehnung mit 401 ist nicht getestet, nur 404.
- Stumm-Zustand, Ausschalt-Bild (nächste Taste bricht es ab), Komma-Satz, „Bewegung reduzieren“, alte Daten (Speicherformat unverändert), Gratisgrenze, Kauf, 320 pt. Sprachen: Prüfskript ohne Fehler. `support.html` passt zum Code.

## Tests
102 → 123: 21 neue, kein Name verschwunden. Geändert: „Sender“/„Ton“ dürfen bei größter Schrift stärker schrumpfen (0,8 → 0,5), dafür doppelt so viel Rand; „Ton einschalten“ zweizeilig statt einzeilig; Kapsel „On / Off“ statt „Apagar“; Ziffernfeld strenger. Alles berechtigt. Die Regeln sind echt, auch gegen nachgebaute Fernseher. Es fehlen: Gerätewechsel beim Senden, Q2, LG mit 401.

**Nur am Gerät:** LG nach „Aus“ (Auskunft, alte Kopplung, hält die 10-s-Abfrage ihn wach?), Philips-Antwortformat, Roku 403, Menünamen, VoiceOver, Tastgefühl, Bewegung, echter Kauf.
**Inhaber:** je ein echter LG, Samsung, Roku, Google TV. Name, Anschrift und E-Mail für beide Netzseiten; sie sind noch nicht veröffentlicht, die App verlinkt sie aber. In der Datenschutzerklärung fehlen Rechtsgrundlage, Speicherdauer und Übermittlung in die USA: rechtlich prüfen lassen. Danach sein Ja zum Einreichen.

## Design Runde 6
Noten: leicht/modern **9** · menschlich statt KI **9** · eigenständig **9** · Klarheit **8** · Handwerk **8**

Gesamteindruck: Das Pult (01, 20, 90) ist in 2 Sekunden verstanden und sieht keiner anderen App des Hauses ähnlich. Klarheit verliert im ausgeschalteten Zustand und bei der Markenwahl, Handwerk bei harten Schnittkanten über dem Hauptknopf und leeren Flächen auf Nebenseiten.

**Muss bleiben:** kleiner Fernseher als Anzeige (ARD 01, stumm 21, Füllstand 35a, Pfeil 35, Linie/Punkt 22a/22b) · feste Farbrollen Rosa = Sender, Gelb = Ton, Blau = Steuern · einseitig gerundete Wippen · OK wird zu „Prüfen“ (06) · dunkle Fassung mit farbiger Schrift auf dunklen Tasten (90–92) · Große Tasten mit Sperre (02) · Ziffernfeld (33) · Pult auf 320 pt (81, 82a, 89) · ehrliche Preiskarten (07).

**D1 – Ausgeschaltet: der einzig sinnvolle Knopf sieht gesperrt aus (22c, 22f, 93a, 22)**
Stört: „Ein“ ist genauso grau wie alle toten Tasten; auf 22 folgt danach nur „Das geht nur am Fernseher selbst“. Der Knopf verspricht etwas, das er nicht hält.
Lösung: a) Fernseher lässt sich wecken: Mittelkreis (111 pt) wie auf 06 gefüllt #2F55F0, dunkel #7C9BFF, Text „Ein“ statt OK, Knopf oben rechts entfällt solange; auf 22f die große Taste unten ebenso blau gefüllt, Schrift weiß (dunkel #0A0C16). b) Nicht weckbar: kein „Ein“, Kreis und Taste unten entfallen als Knopf (Fläche bleibt grau und leer); unter dem kleinen Fernseher, in der Großansicht rechts neben ihm, 16 pt: „Am Fernseher einschalten“. Blatt 22 entfällt.
Abnahme: 22c/22f/93a zeigen entweder genau eine blaue Taste „Ein“ oder gar keine; Bild 22 gibt es nicht mehr.

**D2 – Markenzeichen: Der kleine Fernseher wird auf „Apps“ zur Bühne (03, 95)**
Stört: rund 290 pt leer zwischen Kopf und Tasten, der Fernseher klebt links klein daneben. Ausgerechnet hier, wo man etwas auf den Fernseher schickt, tut das Markenzeichen nichts.
Lösung: Fernseher mittig in die freie Fläche, 224 × 138 pt plus Füße (Größe wie 05), Linie 3 pt; „Wohnzimmer“ 17 pt mittig 12 pt darunter. Beim Antippen gleitet der App-Name in 0,35 s aus der Taste in den Bildschirm; dieser füllt sich #2F55F0, Schrift weiß 28 pt fett (wie 34). In Ruhe steht das Zeichen aus Rosa/Blau/Gelb darin. „Bewegung reduzieren“: nur Überblenden. Tasten bleiben unten beim Daumen. Bei großer Schrift (54) kleine Fassung behalten.
Abnahme: 03/95 ohne Leerfläche über 80 pt; neues Bild „Netflix angetippt“ zeigt blauen Bildschirm mit „Netflix“.

**D3 – Inhalt wird hart am Hauptknopf abgeschnitten (85, 44, 56, 85a)**
Stört: Auf 85 ragt nur die Oberkante von „Ohne Fernseher…“ über den Knopf, auf 44 ist die Anleitung mitten in der Zeile gekappt. Wirkt kaputt; Ältere ahnen nicht, dass man schieben kann.
Lösung: Such-Seite unter 700 pt Höhe: Fernseher 112 × 70 pt statt 170 × 104, Titel 26 pt, Zeilen 48 pt, damit alle drei passen. Auf 44 bei offener Anleitung Fernseher ausblenden (gewinnt rund 170 pt). Überall, wo trotzdem geschoben wird: 32 pt weiche Ausblendung in Grundfarbe über dem Knopf (kein harter Schnitt, keine Linie) und die nächste Zeile mindestens halb sichtbar.
Abnahme: 85 zeigt alle drei Zeilen ganz; auf 44, 56, 85a keine hart durchgeschnittenen Buchstaben.

**D4 – Tastatur-Seite endet zu früh (13, 93b, 57)**
Stört: 150 pt leer unter der Tastenreihe, genau in der Daumenzone; die Reihe schwebt mitten im Bild.
Lösung: Tastenreihe auf die Höhe der unteren Leiste des Pults (Mitte bei rund 843 pt wie auf 01), Wischfläche und Ton-Wippe entsprechend rund 120 pt länger; Zeichen 26 pt, Beschriftung 16 pt. Bei offener Tastatur bisherige Kürzung behalten.
Abnahme: Reihe auf 13 liegt auf derselben Höhe wie „Apps/Groß/Tastatur“ auf 01.

**D5 – Markenwahl lässt Google TV weg (29)**
Stört: Seite 1 (08) verspricht „Google TV“, die Liste auf Seite 2 kennt es nicht; wer z. B. TCL hat, landet bei „Weiß ich nicht“.
Lösung: sechste Zeile „Google TV“, darunter 15 pt #5C6080 „z. B. TCL, Hisense, Xiaomi“ (nur wirklich unterstützte Marken); Zeilen 60 pt statt 66 pt. Abnahme: 29 zeigt alle sechs Namen aus 08, Preiszeile bleibt ohne Schieben sichtbar.

**D6 – Umbrüche bei großer Schrift (55, 58)**
Stört: „LG ·“ und „· 2023“ mit Trennpunkt am Zeilenrand; „Zapuno / Voll ansehen“ reißt den Namen auseinander.
Lösung: ab der ersten Bedienungshilfe-Größe Marke, Modell und Jahr je eigene Zeile ohne Punkt; „Zapuno Voll“ mit festem Leerzeichen. Abnahme: 55 ohne Punkt am Zeilenrand; 58 bricht nach „Voll“.


# Schaltpult (Zapuno) – Funktionsprüfung Runde 7, 24.12.
**Urteil: bestanden. Nichts Mittleres oder Schwereres offen.** Q1–Q7 sind behoben. Neu: 8 niedrige Punkte; R1 und R2 müssen vor dem Einreichen weg.

**Stand:** 3091107f7; danach in App, Kern, Proxy und Netzseiten kein Unterschied. Lauf 51457986318 selbst nachgesehen: grün, 134 Tests, 0 Fehler. Prüfstand a08088416: App-Ordner, Kern und Proxy gleich 3091107f7; anders nur `ci.yml`, `screenshots.yml`, `aktive_apps.txt`. Geprüft an Quelltext, Tests, Protokoll und 14 Fotos. Pfade ab `Apps/Schaltpult/Sources/`.

## Q1–Q7
- **Q1 behoben:** `ai.1`, `label.privacy`, Kamera-Abfrage und `ds.sent.1` nennen in 8 Sprachen Foto, Sprache, Land und Kennung; `STORE.md` ebenso, Netzseite in de/en. Alle sagen, dass der KI-Dienst das Foto kurz vorhalten kann. Fotos 30, 30a.
- **Q2 behoben** (`TV/Store.swift:308-312`: „Einen Moment“). **Q3 behoben** (`TV/Clients.swift:119-122,325,333`, `AndroidTV.swift:639,648`, `Store.swift:344`), Rest siehe R3.
- **Q4 behoben** (`Store.swift:173-174,205,215`). **Q5 behoben** (`Store.swift:701,707`, `CheckView.swift:16`). **Q7 behoben** (Fotos 44, 85).
- **Q6 behoben** (`MeView.swift:177-206`, `AndroidTV.swift:304`, `ds.device.1-5`), kleiner Rest siehe R4 und R5.

## Offen, alles niedrig
- **R1 Ladentext: Der Untertitel sagt „ohne Abo“, es gibt aber ein Jahresabo** (`STORE.md:30`, ebenso FR, ES, IT, PT, NL, PL in `:80-85`; Englisch stimmt: „no weekly fee“). Älter als diese Runde, noch nicht veröffentlicht. · Lösung: „Ehrlich, ohne Wochenabo“ in allen sieben Sprachen, höchstens 30 Zeichen.
- **R2 Apples Datenschutz-Datei nennt keine gesammelten Daten** (`Resources/PrivacyInfo.xcprivacy:9-10` ist leer), obwohl Foto und Kennung hinausgehen und der KI-Dienst das Foto vorhalten kann. · Lösung: Foto und Geräte-Kennung eintragen (Zweck App-Funktion, kein Tracking), im App Store dieselben Angaben machen.
- **R3 Roku, Sony: Doppelsenden bei Abriss ist nicht ausgeschlossen.** Zapuno wiederholt „Ein / Aus“ nicht. Ob iOS die Anfrage selbst wiederholt, ist offen: `testAbrissNachDemSenden` verlangt nur „mindestens eine“ Power-Taste, nicht genau eine. · Lösung: im Test genau 1 fordern; schlägt er fehl, für diese Taste eine frische Verbindung nehmen.
- **R4 Nach „Alle Daten löschen“ bleibt eine alte Trefferliste stehen.** Steht die Suche auf „Gefunden“ oder „Nichts gefunden“ und man löscht über „Ich“, zeigt die Suche nach der Begrüßung den alten Stand und sucht nicht von selbst (`MeView.swift:177-186`, `SearchView.swift:47`). „Nochmal suchen“ hilft. · Lösung: in `deleteAll()` `connector.cancel()` und `connector.stopSearch()` aufrufen.
- **R5 Löschen ist nicht ganz vollständig.** Kopplungs-Schlüssel aus einer früheren Installation bleiben im Schlüsselbund, weil nur die der heutigen Liste gelöscht werden (`Clients.swift:86`, `MeView.swift:178`). Auch interne Zähler des Kerns bleiben (gelungene Fotos, Bewertungsfrage; `CoreServices.swift:55,106`). · Lösung: in `LocalData.erase` alle Einträge des Dienstes `schaltpult.pairing` und die Schlüssel `core.positiveMoments`, `core.reviewAskedVersion`, `core.firstOfferShown` löschen.
- **R6 LG, Philips: neue Adresse nach „Aus“.** Die 10-s-Frage sucht nicht unter neuer Adresse (`Store.swift:216`), „Prüfen“ auch nicht (`:670`). Dann bleibt „Keine Verbindung“, bis man eine Taste drückt oder in die App zurückkehrt; beides sucht. Keine tote Taste. · Lösung: in `check()` bei „nicht erreichbar“ einmal `lookAgain(d)` aufrufen und neu prüfen.
- **R7 Tastatur-Seite bei ausgeschaltetem LG:** Flächen grau, aber kein Satz dazu (`KeyboardView.swift:73-78`). Nimmt der LG im Bereitschafts-WLAN den Text an, steht dort „Gesendet“ (`Store.swift:471`). · Lösung: bei `store.needsTurnOn` „Am Fernseher einschalten“ zeigen und nach dem Senden wie bei Apps nachfragen.
- **R8 Sprachwechsel:** Elf Sätze des Kerns (Kamera-Hinweise, zwei Fehler) bleiben bis zum Neustart in der alten Sprache, auch nach dem Löschen (`Recipe.swift:36,53`, `SchaltpultApp.swift:41`; am Quelltext). Älter als diese Runde. · Lösung: `config` als berechneten Wert, beim Wechsel `CoreServices` neu anlegen.

## Ein/Aus: Tabelle Zeile für Zeile gegen den Code
- **LG, Philips:** Alle 11 Zeilen stimmen. Vor jedem „Aus“ wird gefragt, ein zweites „Aus“ geht nie hinaus. Zurück kommt das Pult durch Auskunft, durch fehlende Auskunft (spätestens nach 10 s und der Antwortzeit), durch jede andere Taste, durch einen Fehler oder die Rückkehr. Das gilt auch nach WLAN-Ausfall; Ausnahme neue Adresse: R6.
- **Samsung, Sony, Roku, Google TV:** stimmt. „Nie eine Verbindung“ gilt nicht bei Zeitablauf: Dann sind es 3 s Pause (vom Erbauer genannt). **Beispiel:** stimmt.
- **Restrisiko, vom Erbauer genannt:** Gibt er keine Auskunft und ist aus, wird das Pult wieder farbig; ein Druck auf „Aus“ könnte ihn dann einschalten.
- **Hintergrund:** Die Abfrage endet (`Store.swift:215`) und beginnt nach der Rückkehr neu.

## Durchgesehen, ohne Befund
- **App-Start:** Der Name steht erst nach Annahme da, sonst der Fehlersatz; sagt der Fernseher „aus“, kein Name. **Google TV** in der Markenwahl, Tastatur beim Daumen, Adresse (Komma, falsche Zahlen, Einfügen).
- **Löschen:** Google TV koppelt danach neu, der Ausweis entsteht neu. Die Gratis-Zahl steht ehrlich in Rückfrage, „Was Zapuno speichert“ und Netzseite.
- **Bezahlseite:** Es gibt keinen Gratis-Test und keiner wird behauptet. Preis mit Zeitraum, automatische Verlängerung und Kündigung stehen da. **Gratisgrenze:** 1 Fernseher, 3 Schilder.
- Ansagen, Tippflächen ab 44 pt, „Bewegung reduzieren“, größte Schrift und 320 pt: am Quelltext und auf den Fotos in Ordnung. 288 Texte in jeder der 8 Sprachen, Prüfskript ohne Fehler.

## Tests
123 → 134: 11 neue, kein Name verschwunden. Wegen des entfallenen Blatts umgeschrieben: `testAusWirktImmerWieder`, `testDruck`, `testDoppeltipp`, `testGemeldetesAusBleibtBisErWiederAnIst`, `testKeinZweitesAusInBereitschaft`. Sie prüfen weiter, dass kein zweites „Aus“ hinausgeht: berechtigt. Strenger oder erweitert: `testLangsameLeitungSendetNurEinmal`, `testBeispielGehtAusUndAn`, `testZeilenImFernseher`, `testAlleSaetzeSindDa`. `testUmschaltendeMarkeGehtNichtVersehentlichWiederAn` wartet jetzt auf die Anzeige: berechtigt, weil vorher „Einen Moment“ steht. Schwach: R3; `testAllesLoeschen` überspringt ohne Schlüsselbund still die Hauptsache.

**Nur am Gerät:** LG nach „Aus“ (Auskunft, hält die Frage ihn wach?), Philips-Antwort, Löschen im Schlüsselbund mit neuer Google-TV-Kopplung, Abriss beim Roku, VoiceOver, Tastgefühl, Gleiten des Namens, echter Kauf.
**Inhaber:** je ein echter LG, Samsung, Roku, Google TV; Name, Anschrift und E-Mail für beide Netzseiten. Rechtlich prüfen lassen: Rechtsgrundlage, Speicherdauer, Übermittlung in die USA. Danach sein Ja zum Einreichen.

## Design Runde 7
Geprüft: Übersicht aller 129 Bilder, 74 davon einzeln in voller Größe (hell, dunkel, klein, 320 pt, größte Schrift, PL/FR). Maße in pt, vom Bild abgelesen.

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

**Begründung**
- Leicht 9: weißer Grund, drei Farben mit fester Bedeutung, keine Kartenstapel (01, 13, 33). Abzug: dunkel wirken Rosa und Gelb wie Braun und Oliv (90, 92, 93b).
- Menschlich 9: der gezeichnete Fernseher antwortet auf jeden Druck (01, 21, 34, 35a). Schwächer ist die Bezahlseite, die zu jeder App gehören könnte (07).
- Eigenständig 9: mit keiner anderen App des Hauses zu verwechseln; Form und Farbe sind das Zeichen.
- Klarheit 9: Pult und Große Tasten in 2 Sekunden verstanden. Unklar nur der leere Balken bei „Aus“ (22f).
- Handwerk 8: leere Tastenfläche (22f, 82c), verdeckte Zeile bei der Marke (68b, 60a), gestapelte Schilder in der Kamera (30a), doppelte Angabe „LG webOS · LG“ (39).

**Muss bleiben:** Dreiklang Rosa/Blau/Gelb mit geraden Innenkanten (01); Fernseher als Antwortfläche samt Stumm, Lautstand und Ausgeh-Linie (21, 35a, 22a); „Prüfen“ an der Stelle von OK (06); graues Pult ohne Verbindung; Ziffernblock im selben Umriss (33); Beschriftung unter jedem Zeichen; Pult mit größter Schrift auf 320 pt (81a, 82a); ruhige Prüfliste (12, 32); „Akzeptieren“ im Fernseher (09).

## Aufgaben nach Wirkung
### Schaltpult-D1 – Leerer Balken bei ausgeschaltetem Fernseher (22f, 22d, 22e, 50b, 82c; Pult 22c, 50a, 82b, 93a)
Stört: Unten steht ein 381 × 94 großer grauer Balken ohne Inhalt, wie ein Ladefehler. Der wichtige Satz steht klein oben. Im Pult fehlt OK, der Kreis hat ein Loch. Lösung: Balken bleibt gleich groß, ohne Füllung, Rand 1 pt #C9CCDD, nicht tippbar; darin mittig „Am Fernseher einschalten“, 20 pt halbfett, #14172E (dunkel #F2F3FA), höchstens 2 Zeilen. Oben neben dem Fernseher steht wieder „Wohnzimmer“; auf 320 pt entfällt die Zeile unter dem Kopf. Im Pult bleibt der OK-Kreis in voller Größe stehen: #DFE2EE mit „OK“ in #5B6080 (dunkel #2A2D45 / #A5A8CC), nicht tippbar.
Abnahme: Auf 22f und 82c keine Fläche ohne Inhalt, der Satz genau einmal im Bild; auf 22c ist OK grau sichtbar.
### Schaltpult-D2 – Dunkel: Braun und Oliv statt Rosa und Gelb (90, 90a, 91, 92, 93b)
Stört: Die Flächen lesen sich als Erdtöne, die Frische der hellen Fassung ist weg. Lösung: Senderfläche #4A2233, Tonfläche #3D3500; Schrift und Zeichen darauf #FFB3A8 und #FFDC4A. Blau #1F2A52 und Grund bleiben. Fernseher bei „ARD“: Fläche voll #FF9F93, Schrift #14172E, damit er als einziger leuchtet; bei Stumm entsprechend #FFD43B.
Abnahme: Auf 90 ist links klar Beere, rechts klar Gelb zu sehen, der Fernseher ist die hellste Farbfläche nach OK. Kontrast aller Beschriftungen mindestens 4,5 : 1.
### Schaltpult-D3 – Markenzeichen in die Geräteliste: jeder Fernseher ist ein Fernseher (04, 27, 27a, 55, 96)
Stört: Ausgerechnet dort, wo es um Fernseher geht, fehlt der gezeichnete Fernseher; übrig ist eine gewöhnliche Liste mit Haken. Lösung: Links in jeder Zeile der Fernseher, 64 × 48, Strich 2 pt, Füße wie im Pult. Gewählt: Inhalt live wie im Pult („ARD“, „Aus“, Stumm). Nicht gewählt: Umriss #5B6080 mit grauem Dreiklang, keine behauptete Verbindung. Text beginnt 16 pt daneben; „…“ und hellblaue Fläche bleiben. Haken 16 pt rechts vor „…“. Beim Wechsel wandert die hellblaue Fläche in 0,25 s zur neuen Zeile, deren Fernseher wird farbig (bei „Bewegung reduzieren“ ohne Fahrt). „Fernseher hinzufügen“: gleicher Umriss gestrichelt mit blauem Plus. Größte Schrift: Fernseher über dem Text.
Abnahme: Auf 04 zwei Fernseher, genau einer farbig, darunter der gestrichelte; kein Text abgeschnitten auf 55.
### Schaltpult-D4 – Bezahlseite ohne eigenes Gesicht (07, 69, 73, 77, 97)
Stört: Nur Text und zwei Kapseln; die beiden Nutzenzeilen stehen lose untereinander, der Hauptnutzen „mehrere Fernseher“ wird nicht gezeigt. Lösung: Zwischen Schließen und Titel drei Fernseher in einer Reihe, linksbündig bei 25 pt, je 72 × 54, Abstand 12, Schirme voll Rosa #FFB3A8, Blau #2F55F0, Gelb #FFDC64, ohne Text. Vor beide Nutzenzeilen ein blauer Haken 16 pt, Textabstand 12, Zeilenabstand 12. Preise, Hinweise und Knopf bleiben unverändert. Bei größter Schrift und auf 320 pt entfällt die Reihe.
Abnahme: Auf 07 erkennt man ohne Lesen „mehrere Fernseher“; beide Preise und der Knopf ohne Scrollen sichtbar, auch auf 69.
### Schaltpult-D5 – „Weiß ich nicht“ verschwindet (68b, 60a; 29)
Stört: Der Rettungsweg ist auf dem kleinen Gerät halb ausgeblendet, bei größter Schrift ganz weg, weil der Preishinweis fest unten steht (dort vier Zeilen). Auf 29 klebt zudem der Zusatz bei „Google TV“ an der Trennlinie. Lösung: Preishinweis ans Ende der scrollenden Liste, 24 pt unter der letzten Zeile, nicht mehr fest. Auf kleinen Geräten Zeilenhöhe 54 statt 62. Bei größter Schrift „Weiß ich nicht“ als erste Zeile. „Google TV“: 10 pt Luft oben und unten.
Abnahme: Auf 68b ist „Typenschild fotografieren“ voll lesbar; auf 60a ist „Weiß ich nicht“ ohne Scrollen zu sehen.
### Schaltpult-D6 – Kamera: vier Schilder, aber kein Ziel (30a)
Stört: Drei schwarze Schilder übereinander und eins unten decken das Bild zu; nirgends sieht man, wie das Typenschild liegen soll. Lösung: Oben nur Schließen und „Noch 3 gratis“. Titelschild entfällt. In der Mitte ein Rahmen in Fernseher-Form (342 × 210, Ecken 32, Strich 3 pt Weiß, zwei Füße), außen 35 % Schwarz. Darunter ein Schild: „Typenschild in den Rahmen, leicht schräg halten“, 15 pt. Datenschutzhinweis unten bleibt.
Abnahme: Auf 30a genau ein Anleitungsschild, der Rahmen ist als Fernseher erkennbar und das Schild darin vollständig frei.


# Schaltpult (Zapuno) – Funktionsprüfung Runde 8, 24.12.
**Urteil: bestanden. Nichts Mittleres oder Schwereres offen.** R1–R5, R7, R8 sind behoben, R6 im Kern behoben mit zwei kleinen Resten. Neu: 5 niedrige Punkte; S1 sollte vor dem Einreichen weg.

**Stand:** Programmstand c0056d0a5; der Kopf 99fd0f200 ändert nur Bilder. Lauf 51614537582 selbst nachgesehen: dritter Anlauf grün, 145 Tests, 0 Fehler, 1 übersprungen. Prüfstand 5d5ff2567: App-Ordner, Kern und Proxy gleich c0056d0a5; anders nur `ci.yml`, `screenshots.yml`, `aktive_apps.txt`. Geprüft an Quelltext, Tests, Protokoll und 35 Fotos. Pfade ab `Apps/Schaltpult/Sources/`.

## R1–R8
- **R1 behoben:** `STORE.md:30`, `:80-85`; alle sieben Untertitel ohne „ohne Abo“, höchstens 30 Zeichen (nachgezählt).
- **R2 behoben:** `Resources/PrivacyInfo.xcprivacy:9-35` nennt Foto und Geräte-Kennung, kein Tracking. Deckt sich mit Code, Proxy (`X-Device-Id` nur für die Begrenzung) und Netzseite. Sprache und Land fehlen dort mit Begründung (`STORE.md`, Abschnitt App-Datenschutz): vertretbar, rechtlich bestätigen lassen.
- **R3 behoben:** `testAbrissNachDemSenden` und `testEinAusGehtGenauEinmalHinaus` verlangen genau 1, für Roku und Sony, auch über eine offene Leitung.
- **R4 behoben:** `Views/MeView.swift:211-219` beendet Suche, Kopplung und Rückfrage; danach sucht die App neu.
- **R5 behoben, am Quelltext:** `TV/Clients.swift:92-94` löscht alle Einträge des Dienstes, `MeView.swift:194` die drei Zähler. Den Schlüsselbund hat noch kein Lauf geprüft (Test übersprungen).
- **R6 behoben mit Rest:** `TV/Store.swift:674-680`. „Prüfen“ findet die neue Adresse. Reste: S2, S3.
- **R7 behoben:** `Store.swift:471-481`, `Views/KeyboardView.swift:75`, Foto 13a. Der Text bleibt stehen.
- **R8 behoben:** `Recipe.swift:37,59,67`, `SchaltpultApp.swift:40-54`. Die neuen Dienste kennen Kauf und Gratis-Zahl, bevor sie übernehmen. In der laufenden App ist der Wechsel nicht getestet.

## Offen, alles niedrig
- **S1 Nirgends steht mehr, wo das Typenschild ist.** Mit den drei Tipps entfielen „hinten am Fernseher“ und „Die alte Fernbedienung geht auch“ (`Recipe.swift:98`; in den Texten kommt „hinten“ nicht mehr vor). Es trifft gerade, wer „Weiß ich nicht“ wählt oder den Fernseher an der Wand hat. Die Funktion selbst ist da: Der Proxy liest auch die Fernbedienung (`proxy/src/recipes/schaltpult.ts:4,14`). · Lösung: ein Satz in 8 Sprachen: „Das Schild ist hinten am Fernseher. Kommen Sie nicht dran, fotografieren Sie die alte Fernbedienung.“ Dauerhaft unter dem Kameratitel (`tips` mit genau einem Eintrag). Nur auf der Zustimmungsseite reicht nicht, sie kommt einmal.
- **S2 „Prüfen“ fragt nicht, ob der Fernseher an ist (LG, Philips).** `check()` ruft nie `askPower` auf (`Store.swift:685-689`). a) Neue Adresse und in Bereitschaft: `move` vergisst „aus“ (`:36`), das Pult wird farbig, und niemand fragt nach, bis man „Aus“ drückt oder in die App zurückkehrt. Neu durch R6. b) Bekannt aus: Die Prüfung sagt „Alles in Ordnung – das Pult ist bereit“, dahinter ist es grau. Älter als diese Runde. Kein doppeltes „Aus“, weil davor gefragt wird. · Lösung: in `check()` bei `answer == .ok` `await askPower(d)`; ist er aus, statt „Alles in Ordnung“ den Satz „Am Fernseher einschalten“ zeigen.
- **S3 „Prüfen“ sucht oft gerade nicht.** Die Grenze von einer Suche je Minute gilt auch hier (`Store.swift:592`) und wird schon beim Öffnen der App verbraucht, auch ganz ohne WLAN (`:593`; `Discovery.swift:140` sucht dann nichts). Wer das WLAN einschaltet und gleich noch einmal prüft, liest bis zu 60 s „Er antwortet nicht“, obwohl nur die Adresse neu ist. · Lösung: ohne WLAN-Adresse `searchedAt` nicht setzen; beim Druck auf „Prüfen“ immer suchen, wenn keine Suche läuft.
- **S4 Ladentexte wechseln die Anrede:** Italienisch „sul tuo iPhone“ neben „che vuole“, Niederländisch „uw tv“ im Werbetext, „je iPhone“ in der Beschreibung (`STORE.md`). Älter als diese Runde. · Lösung: überall die Höflichkeitsform, wie in der App.
- **S5 `testAbrissNachDemSenden` meldet einen Hänger viermal:** Nach der ersten abgelaufenen Zeit läuft er weiter. · Lösung: `continueAfterFailure = false`, damit nur die Ursache dasteht.

## Der rote Test im zweiten Anlauf
**Kein Hinweis auf einen Fehler im Programm, sehr wahrscheinlich stockte der Mac.** Anlauf 1 ist kein Testfehler („runner lost communication“, Protokoll nicht mehr abrufbar).
- „Genau eine Power-Taste“ (Zeile 1116) und „kein zweiter Druck“ (1121) waren auch im roten Anlauf erfüllt; rot waren nur 1113, 1124, 1131 und als Folge 1134.
- Die App bricht Netzanfragen nach 4 s ab (`Clients.swift:102`). Hier kam 8 s lang nichts, auch nicht von einem geschlossenen Anschluss, der sonst sofort ablehnt.
- Im selben Lauf brauchte `testPfeileStehenGleichHoch`, reine Rechnung ohne Netz, 4,95 s statt 0,014 s; alle Tests 181 s statt 123 s. Spätere Netztests liefen wieder.
- Sende- und Netzcode sind seit 3091107f7 unverändert, im Programm wartet nirgends etwas blockierend. Ganz bewiesen ist es nicht: Das Protokoll zeigt aus der fraglichen Minute nur die Fehlerzeilen.

## Durchgesehen, ohne Befund
- **Zustände:** Liste, Pult und Tafel hängen am selben Stand; der nicht gewählte Fernseher bleibt grau (`Views/ListTV.swift:15-20`; Fotos 04–04d, 96a). OK ist bei „aus“ gesperrt, auf der Tafel steht der Satz statt der Taste (22c, 22f, 50b, 82c, 82g). Keine tote Taste gefunden. **Alte Daten:** Speicherformat unverändert. **Gratisgrenze:** unverändert 1 Fernseher, 3 Schilder; Löschen setzt sie nicht zurück.
- **Bezahlseite:** Einmalkauf „Kein Abo“, Jahresabo „Jederzeit kündbar“; Zeitraum und Verlängerung stehen da, auch auf 320 pt (82f, 82h, 82i). Kein Widerspruch zu `STORE.md`. **Mitteilungen:** Die App nutzt keine.
- **Bedienung:** Tippflächen ab 44 pt (kleinste neue Zeile 46), größte Schrift, 320 pt, dunkel in Ordnung; „Bewegung reduzieren“ überspringt das Wandern der Fläche. 285 Texte je Sprache, Prüfskript „Übersetzungen OK“.
- **Tests:** 134 → 145: 11 neue, kein Name verschwunden; sie prüfen echte Regeln. `testZeichenAufFlaechen`: Änderung berechtigt. Sie folgt der Farbvorgabe, der Kontrast bleibt überall mindestens 4,5 : 1, und „hell“ wird jetzt ausdrücklich verlangt. Lücken: S2, Tausch der Kern-Dienste.

**Nur am Gerät:** Schlüsselbund nach dem Löschen, LG/Philips in Bereitschaft (Text, Prüfen), Abriss beim Roku, VoiceOver, Wandern der Fläche, Sprachwechsel in der laufenden App, echter Kauf, Kamerarahmen.
**Inhaber:** je ein echter LG, Samsung, Roku, Google TV; Name, Anschrift und E-Mail für beide Netzseiten; Datenschutz-Angaben rechtlich prüfen lassen; danach sein Ja zum Einreichen.

## Design Runde 8
Noten: leicht/modern 9 · menschlich 9 · eigenständig 9 · Klarheit 8 · Handwerk 9
(Alle 145 Bilder auf der Übersicht gesehen, rund 80 in voller Größe geöffnet, darunter dunkel, 320 und größte Schrift.)
- Leicht 9: weißer Grund, drei zarte Farben, ein kräftiger Punkt (OK). Keine Karten, keine Verläufe (01, 03, 07).
- Menschlich 9: Der gezeichnete Fernseher trägt jeden Zustand: ARD, stumm, 18, Aus, Code, „Akzeptieren“ (01, 21, 35a, 09, 10).
- Eigenständig 9: Bild und Bedienform kommen in keiner anderen App des Hauses vor.
- Klarheit 8: Das Pult ist sofort verständlich. Gerade die Tafel für Ältere lässt in zwei Lagen im Stich: 22f (Hinweis sieht aus wie eine Taste) und 21a (stumm, ohne Weg zurück).
- Handwerk 9: Größte Schrift, 320 und Dunkel sind sauber umgebaut, keine abgeschnittene Beschriftung (50, 52, 69b, 82a, 84, 90). Auslaufende Zeilen in 53, 56, 58, 87 sind Rollstellen, kein Mangel.

## Aufgaben nach Wirkung
**Schaltpult-D1 · Tafel ausgeschaltet** (22f, auch 22d, 22e, 50b, 70b, 82c, 82g, 93d)
Stört: „Am Fernseher einschalten“ steht im selben Rahmen und am selben Platz wie eben noch die Taste „Aus“. Es ist das dunkelste Wort der Seite, wer es antippt, wartet vergeblich. Auf 22h ist derselbe Platz eine echte Taste („Ein“).
Lösung: Rahmen und Fläche ganz weg, nur Text, mittig in derselben Höhe (nichts springt): „Bitte am Fernseher einschalten“, 20 pt halbfett, #12162E, dunkel #FFFFFF, bei größter Schrift zweizeilig. Nicht antippbar. „Ein“ in 22h bleibt blau gefüllt.
Abnahme: Auf 22f, 50b, 82c und 93d steht der Satz frei auf dem Grund, ohne Linie darum.

**Schaltpult-D2 · Tafel stumm** (21a)
Stört: Nur ein kleines Zeichen im Fernseher zeigt „stumm“. Die Tafel hat keine Stumm-Taste, nichts sagt, wie der Ton zurückkommt. Das Pult löst es mit „Ton einschalten“ (21).
Lösung: Solange stumm ist, ersetzt rechts neben dem Fernseher eine Taste „Ton einschalten“ den Raumnamen. Gleicher Platz und gleiche Größe wie „Prüfen“ in 24 (rund 228 × 58 pt), Fläche #FFD95A, Schrift #12162E 18 pt halbfett, dunkel dieselben Farben. Auf kleinen Geräten in der Zeile von „Prüfen“ (66, 84). Danach steht wieder der Raumname dort. Auch bei Gesperrt nutzbar.
Abnahme: 21a zeigt rechts oben die gelbe Taste mit Text; alle anderen Tasten liegen unverändert wie in 02.

**Schaltpult-D3 · Markenzeichen: Das Zeichen wird zum Pult** (25 nach 20)
Chance, kein Fehler: Lachs, Blau und Gelb im Fernseher sind genau Sender, Steuerkreuz und Ton. Aus den Bildern wird das nirgends ausgesprochen. Falls es den Übergang schon gibt, entfällt die Aufgabe.
Lösung: Nach der ersten gelungenen Verbindung (und am Ende der Begrüßung mit Beispiel) wandert der Fernseher aus der Mitte an seinen Platz im Pult. Die drei Formen treten aus dem Bildschirm und wachsen zu ihren Tasten: Lachs links, Gelb rechts, Blau zum Steuerkreuz. Danach erscheinen die Beschriftungen, im Fernseher steht wieder das kleine Zeichen. 0,7 s, ein leichter Tipp in der Hand am Ende, nur einmal je Fernseher, nie beim normalen Öffnen. Bei „Bewegung reduzieren“ nur überblenden.
Abnahme: Zwei Zwischenbilder (30 % und 70 %): Formen außerhalb des Bildschirms auf dem Weg zu ihren Tasten; das Endbild ist gleich 20.

**Schaltpult-D4 · Geräte, Suche läuft** (27a)
Stört: Direkt unter „Wir suchen im WLAN …“ steht „Nochmal suchen“. Beides zugleich widerspricht sich.
Lösung: Eine einzige Zeile: während der Suche Rädchen und „Wir suchen im WLAN …“, danach an derselben Stelle „Nochmal suchen“ (Zeilenhöhe 58 pt, nichts springt).
Abnahme: 27a zeigt kein „Nochmal suchen“, 27 zeigt kein Rädchen.
Mehr Aufgaben gibt es nicht; der Rest wäre Geschmack.

## Muss unbedingt bleiben
Aufbau des Pults mit Fernseher in der Mitte (01) · feste Farben je Aufgabe, auch dunkel (90) · Ausgehen als Linie, Punkt, „Aus“ (22a–c) · „Prüfen“/„Koppeln“ an der Stelle von OK (06, 23) · große, beschriftete Tasten der Tafel samt Sperre (02) · kleine Fernseher als Geräteliste (04) · ruhige, ehrliche Bezahlseite (07) · eigener Umbau für größte Schrift und 320.


# Schaltpult (Zapuno) – Funktionsprüfung Runde 9, 25.12.
**Urteil: BESTANDEN. Nichts Schweres und nichts Mittleres offen.** S1–S5 sind behoben. Neu: 5 kleine Punkte (T1–T5), keiner hält das Einreichen auf.

**Stand:** Programmstand 36bb7a1e4; der Kopf 1e755d074 ändert nur Bilder. Kern und Proxy sind gegenüber c0056d0a5 unverändert. Geprüft: ganzer Unterschied am Quelltext, Tests, Protokolle, 9 Fotos in voller Größe. Pfade ab `Apps/Schaltpult/Sources/`.
**Lauf 51677275963 selbst gelesen:** grün im ersten Anlauf, 154 Tests, 0 Fehler, 1 übersprungen. Prüfstand a67d5301e: App-Ordner, `Packages` und `proxy` haben dieselben Git-Kennungen wie 36bb7a1e4; anders nur `ci.yml`, `screenshots.yml`, `aktive_apps.txt`, `screenshots.sh`. Kern-Tests liefen nicht mit (Kern unverändert). `check_strings.py`: „Übersetzungen OK“, die Warnungen betreffen andere Apps.

## S1–S5
- **S1 behoben:** `Recipe.swift:97`, ein Satz in 8 Sprachen, dauerhaft in der Kamera (30a–c). Er verdeckt die Modellnummer auch bei 320 pt nicht. Rest: T3.
- **S2 behoben:** `TV/Store.swift:728-732` fragt nach guter Antwort nach dem Einschalten, auch unter neuer Adresse und beim Philips ohne bisher angenommene Taste. „Bereit“ und „aus“ schließen sich aus (`TV/Discovery.swift:307-308`). Rest: T2.
- **S3 behoben:** `Store.swift:616-631`. Ohne WLAN keine Suche und keine verbrauchte Minute; auf Druck immer; eine laufende Suche wird abgewartet, nie doppelt. Die Ein-Minuten-Grenze gilt weiter für die Suche von selbst.
- **S4 behoben:** In `STORE.md` keine Du-Form mehr im Italienischen und Niederländischen (alle Du-Wörter gesucht).
- **S5 behoben:** `brauche` wirft beim ersten Hänger. Der rote Lauf zeigt für diesen Test nur noch eine Zeile mit der Ursache.

## Offen, alles klein
- **T1 „Ton einschalten“ kann bei Samsung, Roku und Google TV falsch sein, und VoiceOver sagt „Stumm, ein“.** Beleg: `Store.swift:369,195`; `Views/PultView.swift:192`. Die App zählt nur eigene Drücke. Ablauf: Fernseher mit der alten Fernbedienung stumm, dann in Zapuno „Stumm“: Der Ton geht an, die Taste sagt „Ton einschalten“, VoiceOver „ein“. Umgekehrt ebenso, wenn jemand den Ton mit der alten Fernbedienung zurückholt: Der nächste Druck schaltet stumm. „Lauter“ oder „Leiser“ setzt die Anzeige zurück, darum klein. LG, Sony und Philips melden es selbst. · Lösung: Wo nichts gemeldet ist, bei `accessibilityValue` nichts sagen und VoiceOver die Taste mit ihrer Aufschrift vorlesen lassen; auf der Tafel dort „Ton ein / aus“ statt „Ton einschalten“.
- **T2 „Bereit“, obwohl die Frage unbeantwortet blieb (LG, Philips).** Beleg: `Store.swift:201-202,731-732`; `TV/Clients.swift:480-484` (nach 1,5 s ohne Antwort: „weiß nicht“). Ablauf: „Aus“ gedrückt, der LG antwortet auf die Nachfrage zu langsam oder kennt sie nicht: „aus“ wird vergessen, die Prüfung sagt „Alles in Ordnung – das Pult ist bereit“, das Pult wird farbig. Kein versehentliches Senden. · Lösung: In `check()` vor der Frage merken, ob er als aus galt. Kommt keine Auskunft, statt „bereit“ sagen: „Die Verbindung steht. Ob er an ist, verrät er nicht.“
- **T3 Die Schriftgrenze trifft auch die Zustimmungsseite.** Beleg: `Views/LabelScanView.swift:35` begrenzt den ganzen Ablauf; die Zustimmung liegt darin (`PhotoCore/Capture/ScanFlow.swift:376`), dazu Auswertung und Fehlerseiten. Wer die größten Schriften braucht, liest gerade den Datenschutz-Text kleiner als bisher. Dort verdeckt nichts ein Schild. Der Bauer nennt die Zustimmung nicht. · Lösung: Grenze erst nach der Zustimmung: `.dynamicTypeSize(...(core.hasAIConsent ? .xxLarge : .accessibility5))`.
- **T4 Ausgeschaltetes Beispiel: Eine Taste bleibt ohne jede Rückmeldung in Worten.** Beleg: `Store.swift:384-387`. Angesagt wird nur bei `needsTurnOn`; das Beispiel ist aber `turnsOn`. VoiceOver schweigt nach dem Druck, vorher kam „… gesendet“. Dazu sagt `Views/CheckView.swift:102` dort „Bitte am Fernseher einschalten“, der Knopf darunter heißt „Einschalten“. · Lösung: Für `turnsOn` „Aus“ ansagen (`key.power`), in der Prüfung beim Beispiel ebenso.
- **T5 Der Schloss-Hinweis verschwindet beim zweiten Antippen zu früh.** Beleg: `Views/TafelView.swift:147-150`. Jeder Tipp startet eine eigene Uhr, die erste löscht den Hinweis. Wer nach 3 s noch einmal tippt, sieht ihn nur 1 s. · Lösung: die laufende Uhr vor dem Neustart abbrechen.

## Neues, durchgesehen ohne weiteren Befund
- **Einschalten je Marke:** Nur LG und Philips bekommen den Satz, das Beispiel „Ein“. Samsung, Sony, Roku und Google TV behalten „Ein / Aus“ und werden nie „aus“ genannt; die Prüfung fragt sie nicht.
- **Stumm und keine Verbindung oder Kopplung:** „Prüfen“ bzw. „Koppeln“ geht vor (`Views/StageSide.swift:19-24`; `offersUnmute` verlangt eine stehende Leitung), auch auf dem kleinen iPhone (`TafelView.swift:129`). Beim Verlassen der App, Wechsel des Fernsehers und „Aus“ endet die Anzeige.
- **Ankunft (`Views/Arrival.swift`):** nur bei neuem Eintrag, Berühren beendet, VoiceOver überspringt, „Bewegung reduzieren“ blendet. Ein App-Wechsel mittendrin bricht nichts ab; die Uhr läuft weiter und endet nach der Rückkehr. Die Tasten bleiben in keinem Weg gesperrt, höchstens rund 1,3 s; die erste Berührung beendet nur und sendet nichts.
- **Leere Kreise ohne Schloss:** Tippen öffnet die Eingabe. Danach bleibt alles offen, mit „Offen“, blauem Rand und Hinweis; beim Verlassen der Tafel wieder gesperrt. Roku ohne Lieblingssender unverändert.
- **Taste am ausgeschalteten LG/Philips:** fragt nach; bleibt er aus, steht kein „ARD“. Meldet er sich, ist das Pult gleich wieder farbig.
- **Suchzeile:** „Nochmal suchen“ kommt nach der Suche immer zurück. **Verlorene Funktion:** keine gefunden. `tafel.firstHint` ist überall sauber entfernt. Das Ergebnis vom Typenschild behält die volle Schrift.

## Tests
- 145 → 154: 9 neue, kein Name verschwunden, keine Erwartung gelockert. Entfernte Zeilen einzeln gelesen: neuer Satz, `warte` → `brauche`, „localhost“ → 127.0.0.1. Die vorgegebene WLAN-Adresse in drei Tests ist nötig und berechtigt.
- **`testAbrissNachDemSenden`: kein Fehler der App gefunden, sehr wahrscheinlich ein stockender Mac; nicht bewiesen.** Im roten Lauf 51651623930 hing der Schritt „nach 3 s geht wieder eine hinaus“. Der Test dauerte 20,6 s; davon erklären feste Pausen und dieser Hänger nur rund 12 s. Also stockten auch die ersten Schritte, die sonst sofort fertig sind. `testPfeileStehenGleichHoch` (reine Rechnung) brauchte 7,4 s, im grünen Lauf 0,57 s.
- Zeitgrenze und Wettlauf im Programm nachgerechnet: Die Sperre von 3 s beginnt vor der Pause des Tests; hinter der ersten Taste wartet nichts (`Store.swift:327-366`). Eine Anfrage lebt 4 s (`Clients.swift:102`): Stockt sie länger, meldet die App „Keine Verbindung“ und sendet absichtlich nicht nach. Das ist richtig, ein zweites „Ein / Aus“ könnte zurückschalten. Der Test wartet dann vergeblich. · Empfehlung: `lastError` und `said` in die Fehlermeldung aufnehmen, dann ist die Ursache beim nächsten Mal belegt. Ein grüner Lauf mit 127.0.0.1 beweist noch nichts.
- Lücken: Ablauf der Ankunft (nur Maße und Auslöser geprüft), T1, T2.

**Nur am Gerät:** LG/Philips in Bereitschaft, Stumm bei Samsung/Roku/Google TV, Ankunft mit Berühren und VoiceOver, Kamera, echter Kauf. **Inhaber:** unverändert (echte Fernseher, Anschrift für die Netzseiten, Datenschutz rechtlich, sein Ja zum Einreichen).

## Design Runde 9 (einstimmig 9/9/9/8/8)

### Prüfer 1
Grundlage: Blatt (erste Reihe), 56 Einzelbilder in voller Größe, Vergleich mit start-1/start-2.

| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

- **leicht/modern 9:** weißer Grund, drei klare Farbflächen, ein kräftiger Knopf, keine Karten und Schatten (20, 04, 09).
- **menschlich 9:** gezeichneter Fernseher mit Füßchen zeigt Sender, Ton, Stumm, Aus und Fehler. Kurze, normale Sätze.
- **eigenständig 9:** Koralle/Blau/Gelb und die Halbrund-Formen gibt es in keiner anderen App des Hauses.
- **Klarheit 8:** Pult und Große Tasten versteht man sofort. „Tastatur“ (13, 43, 57) öffnet aber keine Tastatur, sondern vor allem eine Wischfläche.
- **Handwerk 8:** Die Kamera (30a, 30b, 30c) verlangt „in den Rahmen“, zeigt aber keinen Rahmen und verdeckt das Schild. Bei Große Tasten (02) klebt der Fernseher am Titel.

#### Aufgaben nach Wirkung
**Schaltpult-D1 · 30a, 30b, 30c Kamera.** Stört: kein Rahmen trotz Aufforderung; zwei schwarze Textkästen liegen auf dem Schild, unten ein dritter.
Lösung: Rahmen in Fernsehform wie auf 09 (Breite Bildschirm minus 48 pt, Seitenverhältnis 16:10, Ecken 28 pt, Linie 3 pt #FFFFFF, zwei Füßchen), mittig zwischen Hinweis und Auslöser; außerhalb Abdunklung #0A0C14 mit 55 %. Darüber nur „Typenschild in den Rahmen“, 17 pt halbfett weiß, ohne Kasten. „Leicht schräg halten“ entfällt dort. Unter dem Rahmen eine Textzeile „Schild nicht erreichbar?“ (15 pt), Antippen zeigt den Tipp mit der alten Fernbedienung. Der Datenhinweis unten bleibt im Wortlaut, ohne Kasten auf der Abdunklung.
Abnahme: Fernseh-Rahmen sichtbar, im Rahmen liegt kein Text, höchstens eine Hinweiszeile darüber; gilt auch bei 320 pt und großer Schrift.

**Schaltpult-D2 · 13, 43, 57, 86 Tastatur.** Stört: Wer „Tastatur“ antippt, sieht keine Tastatur, sondern ein Wischfeld über zwei Drittel der Höhe.
Lösung: Beim Öffnen Feld sofort aktiv (Rand 2 pt #2F55F0) und iPhone-Tastatur offen. Wischfeld und Ton-Säule füllen nur den Platz zwischen Feld und Tastatur (mindestens 160 pt); wird es enger, entfällt die Ton-Säule. Untere Tastenreihe erst nach Schließen der Tastatur. Pfeile im Wischfeld #14172F statt Blau, wie auf dem Pult.
Abnahme: Das erste Bild nach dem Antippen zeigt Schreibmarke und Tastatur; Pfeile dunkel wie auf 20.

**Schaltpult-D3 · 20, 01, 21, 35a Pult: Markenzeichen „Die Ton-Säule ist der Pegel“.** Stört: Der Fernseher reagiert schön (35a), die gelbe Säule selbst bleibt in Ruhe wie jede andere Taste.
Lösung: Säule #FFEFB3 füllt sich von unten mit #FFDB5E genau bis zur Lautstärke (18 von 100 = 18 % der Höhe), Oberkante gerade, an der Säulenform beschnitten. Plus/Minus, „18“ und „Ton“ bleiben an ihrem Platz. Ziehen auf der Säule ändert den Ton in Einerschritten mit feinem Tick. Stumm: Füllung fällt in 0,25 s auf 0. Kein bekannter Wert: keine Füllung. Dunkel: #3D3300 mit Füllung #665600.
Abnahme: Auf 20 steht unten ein kräftigeres Gelb von 18 % Höhe, auf 21 keines; Zahl und Zeichen sind gleich gut lesbar.

**Schaltpult-D4 · 02, 22f, 24a, 36, 37, 92 Große Tasten.** Stört: Fernseher sitzt rund 10 pt unter dem Titel, darunter bleiben 40 pt leer; der Kopf wirkt gequetscht.
Lösung: Fernseher samt Nebentext 14 pt tiefer setzen: 24 pt Abstand zum Titel, rund 26 pt von den Füßchen zur gelben Taste. Tasten bleiben unverändert.
Abnahme: Luft über und unter dem Fernseher wirkt gleich; das „ß“ und „g“ des Titels berühren optisch nichts.

**Schaltpult-D5 · 22c, 22a Pult ausgeschaltet.** Stört: „Am Fernseher einschalten“ klemmt mit etwa 12 pt zwischen Füßchen und der wirkungslosen Taste „Stumm“; der einzige wichtige Satz geht unter.
Lösung: „Stumm“ in diesem Zustand ausblenden. Der Satz steht an ihrer Stelle: 17 pt halbfett #14172F, zweizeilig, mittig, 24 pt unter den Füßchen.
Abnahme: Zwischen den grauen Säulen stehen nur Fernseher und Satz. 22g mit „Ein“ bleibt, wie es ist.

**Schaltpult-D6 · 05 Suche.** Stört: „Jetzt ist er an“ ist der größte Knopf, während die App schon sucht; unklar, ob man ihn drücken muss.
Lösung: Überschrift während der Suche „Wir suchen Ihren Fernseher“ (28 pt), darunter „Bitte einschalten, falls er aus ist.“ (17 pt #5B5F7F). Knopf entfällt, bis die Suche endet; danach gelten 25 und 26 unverändert.
Abnahme: Auf 05 kein blauer Knopf, die drei Zeilen bleiben erreichbar.

### Prüfer 2
Geprüft: Übersichtsblatt, 47 Einzelbilder in voller Größe, Vergleich mit start-1 und start-2. Maße in pt, etwa am Bild abgelesen.

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |
- Leicht/modern 9: weißer Grund, drei klare Farben, keine Schatten, keine Kartenstapel; auch dunkel stimmig (90).
- Menschlich 9: Der gezeichnete Fernseher zeigt Sender, Ton, Stumm, Aus und Fehler. Das ist eine Idee, kein Baukasten.
- Eigenständig 9: Rosa Senderwippe, blaues Rad, gelbe Tonwippe kehren als Zeichen im Fernseher wieder; im Haus unverwechselbar.
- Klarheit 8: 30a verlangt „in den Rahmen", zeigt aber keinen Rahmen. In 05 läuft die Suche schon, der Hauptknopf „Jetzt ist er an" sagt nicht, was er tut.
- Handwerk 8: In 30a verdecken zwei schwarze Textblöcke das Schild; in 02 klebt der Fernseher am Titel.
#### Aufgaben nach Wirkung
**Schaltpult-D1 · Kamera (30a, 30b, 30c)** Stört: Der angesprochene Rahmen fehlt, Hinweise liegen auf dem Motiv.
Lösung: Rahmen mit 24 Seitenrand, Verhältnis 16:10, Radius 28, Linie 3 #FFFFFF, zwei kurze Fernseherfüße darunter; außerhalb 45 % #0B0D17. Über dem Rahmen nur „Typenschild in den Rahmen, leicht schräg halten" (17 halbfett, weiß, ohne Kasten). Unter dem Rahmen einzeilig „Nicht erreichbar? Alte Fernbedienung geht auch." (15, weiß). Der lange zweite Kasten entfällt; der Datenhinweis bleibt unten.
Abnahme: Rahmen sichtbar, kein Text oder Kasten in seiner Fläche, auch bei 320 Breite und großer Schrift.

**Schaltpult-D2 · Suche (05, 85)** Stört: „Wir suchen im WLAN …" und „Jetzt ist er an" widersprechen sich als Zustand und Handlung.
Lösung: Titel „Fernseher wird gesucht", darunter „Bitte schalten Sie ihn ein." (17, #5A5F80). Während der Suche kein blauer Knopf; die drei Zeilen bleiben. Bleibt die Suche leer, erscheint wie in 26 „Nochmal suchen".
Abnahme: Auf 05 steht eine Aussage, kein Knopf „Jetzt ist er an"; auf 26 genau ein blauer Knopf.

**Schaltpult-D3 · Markenzeichen: Die Tonwippe ist der Pegel (01, 20, 35a, 13, 90)** Stört: Beim Lautstellen steht die 18 zweimal nebeneinander, die große gelbe Fläche selbst zeigt nichts.
Lösung: Wippe #FFEFB0 von unten bis zum Tonwert mit #FFD95A füllen (18 = 18 % der Höhe, gerade Oberkante, in der Wippenform beschnitten). Bei Tastendruck gleitet die Kante in 0,2 s. Im Fernseher statt der zweiten 18 nur die Füllung und das Lautsprecherzeichen (32). Stumm: Füllung weg, Zahl durchgestrichen wie jetzt. Tonwert unbekannt: keine Füllung. Dunkel: Füllung #6B5C00 auf #3D3500.
Abnahme: Auf 01 ist die Wippe unten sichtbar kräftiger gelb; auf 35a steht 18 nur einmal; Plus, Minus und Zahl bleiben gut lesbar.

**Schaltpult-D4 · Große Tasten, Kopf (02, 22f, 36, 37, 52)** Stört: Zwischen Titel und Fernseher nur etwa 14 Luft, darunter etwa 40; der Kopf wirkt zusammengeschoben.
Lösung: Fernseher samt Text daneben um 12 nach unten, Abstand zur gelben Reihe 28. Tasten bleiben an ihrem Platz.
Abnahme: Luft über und unter dem Fernseher unterscheidet sich um höchstens 4.

**Schaltpult-D5 · Tastatur (13, 57, 93b)** Stört: Der Titel verspricht eine Tastatur, zu sehen ist vor allem eine Wischfläche; blaue Pfeile neben sonst dunklen.
Lösung: Titel „Tippen und Wischen", am Pult-Knopf bleibt „Tastatur". Im Feld „Suchwort eintippen" statt „Suchwort", davor das Tastaturzeichen (20, #5A5F80). Pfeile hell #12152E wie auf dem Pult. Platzhalter bei großer Schrift höchstens 28.
Abnahme: Titel nennt beide Funktionen; Pfeile auf 13 und 01 haben dieselbe Farbe; nichts abgeschnitten auf 57.

**Schaltpult-D6 · Ausgeschaltet (22c)** Stört: „Am Fernseher einschalten" sitzt eng (etwa 12) auf „Stumm", und Stumm ist ohne Bild nutzlos.
Lösung: In diesem Zustand „Stumm" ausblenden, den zweizeiligen Hinweis (17 halbfett, #12152E) 20 unter die Fernseherfüße setzen.
Abnahme: Zwischen den Wippen stehen nur Fernseher und Hinweis; Wippen und Rad verschieben sich nicht.

### Prüfer 3
Grundlage: Übersichtsblatt, 58 Einzelbilder in voller Größe, Vergleichsblätter start-1/start-2.

| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |
- **Leicht/modern 9:** weißer Grund, drei helle Farben mit fester Bedeutung (Rosa Sender, Gelb Ton, Blau Steuern).
- **Menschlich 9:** gezeichneter Fernseher statt Symbolkästchen, kurze Sätze.
- **Eigenständig 9:** Der Fernseher zeigt Sender, Lautstärke, Stumm und Aus selbst; im Haus sieht keine App so aus.
- **Klarheit 8:** Das Pult (01) versteht man sofort. Mangel: 30a verlangt „Typenschild in den Rahmen“, es ist kein Rahmen zu sehen. Dazu 28: Punkt nötig, Taste zeigt Komma.
- **Handwerk 8:** Mangel: In 30a/30b/30c liegen Hinweiskästen auf dem Schild, das man treffen soll. Dazu 02: Fernseher klebt unter dem Titel.

#### Aufgaben nach Wirkung (Maße in pt, Bildbreite 414)
**Schaltpult-D1 – Markenzeichen: Der Fernseher ist der Kamerarahmen** (30a, 30b, 30c)
- Stört: Der Text nennt einen Rahmen, den es nicht gibt; man weiß nicht, wie nah man heran soll.
- Lösung: Zapuno-Fernseher als Sucher: 358 × 206, mittig, Oberkante y 300, Ecken 32, Linie 4 #FFFFFF, zwei schräge Beinchen (14 lang). Innen klares Kamerabild, außen #000000 mit 45 %. Beim Auslösen füllt er sich in 0,4 s von unten mit #2F55EE bei 25 % und wandert an die Fotostelle von 11. Bei 320 Breite 280 × 161, mittig zwischen Hinweis und Auslöser. Bei „Bewegung reduzieren“ wechselt nur die Linienfarbe.
- Abnahme: In allen drei Bildern steht ein weißer Fernseher mit Beinchen; innen kein Text, kein Knopf.

**Schaltpult-D2 – Kamera: ein Hinweis statt gestapelter Kästen** (30a, 30b, 30c)
- Stört: Drei schwarze Textkästen plus „Noch 3 gratis“ verdecken das Schild.
- Lösung: Über dem Rahmen nur „Typenschild in den Rahmen“ (20 halbfett, #FFFFFF, ohne Kasten). Unter dem Rahmen Textknopf „Schild nicht erreichbar?“ (16, #FFFFFF, 44 hoch), öffnet den Satz zur Fernbedienung und „leicht schräg halten“. Unten einzeilig „Foto geht an OpenAI · Einzelheiten“ (14, #FFFFFF), antippbar mit dem bisherigen vollen Text (ausführlich schon in 30).
- Abnahme: Höchstens vier kurze Texte, keiner liegt im Rahmen.

**Schaltpult-D3 – Adresse: Punkt statt Komma** (28, 28a)
- Stört: Die Tastatur bietet nur „,“; „Komma wird zum Punkt.“ muss das erklären.
- Lösung: Tastatur mit Ziffern und Punkttaste; Erklärzeile entfällt, die Umwandlung bleibt still erhalten. Hilfetext 12 unter dem Feld.
- Abnahme: Taste „.“ sichtbar, das Wort „Komma“ kommt nicht mehr vor.

**Schaltpult-D4 – Große Tasten: Kopf ordnen** (02, 22f, 36, 36a, 37, 52, 92)
- Stört: Über dem Fernseher rund 14 Luft, darunter rund 42. Lösung: Fernseher samt Text 12 tiefer (Oberkante y 130 statt 118), Tasten bleiben. Abnahme: oben mindestens 24, unter den Beinchen etwa 30.

**Schaltpult-D5 – Suche: Knopf sagt, was passiert** (05)
- Stört: Die Suche läuft schon, der größte Knopf heißt trotzdem „Jetzt ist er an“. Lösung: Knopf „Neu suchen“, #FFFFFF mit Umriss 1,5 und Schrift #2F55EE, Größe und Stelle gleich. Abnahme: Der Knopf benennt eine Handlung.


# Schaltpult (Zapuno) – Funktionsprüfung Runde 10, 26.12.
**Urteil: BESTANDEN. Nichts Schweres und nichts Mittleres offen.** T1–T5 sind behoben. Neu: 2 kleine Punkte (U1, U2), keiner hält das Einreichen auf.

**Stand:** Programmstand 3fa2ac553; der Kopf 0be5a8fd4 ändert nur Bilder. Kern und Proxy unverändert. Geprüft: ganzer Unterschied am Quelltext, Tests, Protokolle beider Anläufe, 24 Fotos. Nichts lief auf einem Gerät. Pfade ab `Apps/Schaltpult/Sources/`.
**Lauf 51800772719 selbst gelesen:** Anlauf 1 rot (168 Tests, 1 Fehler), Anlauf 2 grün (168 Tests, 0 Fehler, 1 übersprungen), beide Prüfstand 5dc991f83. App-Ordner, `Packages` und `proxy` haben dieselben Git-Kennungen wie 3fa2ac553; anders nur `ci.yml`, `screenshots.yml`, `aktive_apps.txt`, `screenshots.sh`. Kern-Tests liefen nicht mit (Kern unverändert). `check_strings.py`: „Übersetzungen OK“.

## T1–T5
- **T1 behoben:** Ohne Meldung steht „Ton ein / aus“ auf Pult und Tafel (`TV/Store.swift:198`, `Views/StageSide.swift:31`); VoiceOver liest dort die Aufschrift, ohne „ein“ oder „aus“ (`Views/PultView.swift`, `MuteKey`).
- **T2 behoben:** Wer als „aus“ galt und nicht antwortet, bekommt „Ob der Fernseher an ist, verrät er nicht.“ (`Store.swift`, `askPower`, `check`; `TV/Discovery.swift:262-275`). „Bereit“, „aus“ und „unklar“ schließen sich aus; ein anderer Fehler geht vor. Erst eine echte Antwort hebt es auf, auch das ist richtig.
- **T3 behoben:** Zustimmung, Warten, Fehler und Ergebnis haben keine Schriftgrenze mehr.
- **T4 behoben:** Das ausgeschaltete Beispiel sagt „Aus“ an, in der Prüfung ebenso.
- **T5 behoben:** `LockHint` bricht die alte Uhr ab (`Views/TafelView.swift`).

## Offen, beides klein
- **U1 Die Suche bittet ums Einschalten, findet einen gerade eingeschalteten Fernseher aber meist nicht.** Beleg: `Views/SearchView.swift:72-73`; `Connector.swift:59-62`; `TV/Discovery.swift:139-151`. Jede Adresse wird genau einmal 0,6 s lang gefragt. Bei leerem WLAN sind das rund 7 s, danach wartet die App bis zur 8. Sekunde nur noch, obwohl „Fernseher wird gesucht“ dasteht. Ablauf: Der Nutzer liest „Bitte schalten Sie ihn ein“, tut es, seine Adresse war schon dran: „Nichts gefunden“. Bisher half „Jetzt ist er an“ sofort; das entfiel auf Bestellung. Klein, weil nach 8 s die richtige Frage („Ist der Fernseher an …?“) und „Nochmal suchen“ dastehen. · Lösung: In `Connector.search()` ohne Treffer von selbst weitersuchen, bis etwa 30 s vergangen sind, erst dann „Nichts gefunden“; das reine Warten entfällt. Ohne WLAN nicht wiederholen.
- **U2 Foto aus der Mediathek: kein Zeichen, dass es lädt, und der Auslöser bleibt frei.** Beleg: `Views/LabelCameraView.swift:248-257` und `:216`; `Views/LabelScanView.swift:79-84`. Ablauf: Das gewählte Bild liegt in iCloud und lädt einige Sekunden, die Kamera sieht unverändert aus. Wer deshalb auslöst, startet eine Auswertung; kommt das Bild danach an, ersetzt es sie. War das erste Ergebnis schon da, verschwindet es, und eine zweite Gratis-Prüfung wird verbraucht. Die Kamera des Kerns zeigte das Laden auch nicht an; jetzt ist es eine eigene Seite und leicht zu lösen. · Lösung: beim Laden `isBusy = true` und ein Ladezeichen im Rahmen; ein spätes Bild verwerfen, wenn die Kamera nicht mehr offen ist (Ladeaufgabe in `onDisappear` abbrechen). In derselben Änderung: Kommt beim Auslösen kein Foto zustande (`:240-245`), blitzt es nur weiß; dort einen Satz zeigen.

## Neues, durchgesehen ohne weiteren Befund
- **Vor dem Senden:** Kamera und Mediathek gibt es erst nach der Zustimmung (`LabelScanView.swift:30`), der Kern prüft sie noch einmal. „Foto geht an OpenAI“ nimmt den Namen aus der Einstellung der App; das Blatt nennt Foto, Sprache, Land und Kennung wie das Datenblatt. Der Hinweis steht auch bei verbotener Kamera.
- **Erlaubnis verweigert oder keine Kamera:** Satz, „Einstellungen öffnen“, Mediathek und Schließen sind da, der Auslöser ist gesperrt.
- **Abbruch und App-Wechsel:** „Abbrechen“ beendet die Auswertung ohne Zählung und führt zur Kamera. Brach die Leitung im Hintergrund ab, wird einmal still wiederholt, mit derselben Regel wie im Kern. Fehler und schwache Fotos zählen nicht. Verbrauchte Gratis-Prüfungen führen vor dem nächsten Foto zur Bezahlseite, das letzte Ergebnis bleibt stehen. Doppeltipp auf den Auslöser: gesperrt.
- **Kamera im Vergleich zum Kern Zeile für Zeile:** Blitz, Zoom, Scharfstellen, Wechsel und Foto gleich. Es fehlen nur Drehung auf dem iPad und Entfernung; beides nutzt Zapuno nicht (nur iPhone, Hochformat).
- **Rahmen nachgerechnet:** 7 Bildschirme × 4 Satzhöhen: nichts überlappt, Rahmen mindestens 80 % der Breite.
- **Suche:** Schließen startet sie nicht versehentlich neu (`begin()` prüft die oberste Seite). Eine stehende Suche gibt es nicht mehr.
- **Fernseher aus:** „Stumm“ weicht dem Satz nur bei LG und Philips, wenn wirklich „aus“ gilt und die Leitung steht. Beim Beispiel und den Umschalt-Marken bleibt die Taste.
- **Lautstärke:** Die Füllung ist genau der gemeldete Anteil, auf 0 bis 1 begrenzt; stumm, aus oder unbekannt: leer.
- **Tastatur und Adresse:** Senden, Wischen, Pfeile und Tasten unverändert verdrahtet. Komma wird Punkt, höchstens 15 Zeichen, Löschen endet beim Loslassen und beim Verschwinden der Seite.
- **Verlorene Funktion:** Alle Aufrufe von Seiten, Fernseher und Suche alt gegen neu gezählt: Es fehlt nur der bestellte Wegfall von „Jetzt ist er an“. Gespeicherte Daten: kein Format geändert. Keine Anzeige hängt an einer laufenden Bewegung.

## Tests
- 154 → 168: 14 neue, kein Name verschwunden, keine Erwartung gelockert. Der Test zum Einschalt-Satz prüft jetzt mehr Bildschirme als vorher.
- **Roter erster Anlauf (`testNeuKoppelnUebergehtDenSchluessel`): kein Fehler der App gefunden, sehr wahrscheinlich ein stockender Mac; nicht bewiesen.** Gescheitert ist Zeile 860, das erste Verbinden. Dort gilt mit altem Schlüssel eine Grenze von 6 s (`TV/Clients.swift`, `LGClient.connect`), der Test dauerte aber 25,2 s. Rund 19 s lassen sich im Programm nicht erklären: Der Aufbau der Leitung wird nach 2,5 s abgebrochen. Eine Antwort, die vor dem Warten eintrifft, geht nicht verloren (`TV/TVSocket.swift`, `backlog`). Auch im grünen Anlauf stockte es: `testPfeileStehenGleichHoch`, eine reine Rechnung, brauchte 10,2 s, `testAdresseMitPunkttaste` 6,9 s.
- **Die Vermutung im Baubericht trifft nicht:** „localhost“ war hier nicht die Ursache. „timeout“ kommt erst, wenn die Leitung schon steht; eine hängende Namensauflösung ergäbe „notReachable“. 127.0.0.1 würde diesen Fehler also nicht verhindern. · Empfehlung: beim Scheitern `tv.received` und die Dauer jedes Schritts in die Meldung schreiben, wie bei `testAbrissNachDemSenden`.
- Lücken: U1, U2; `testGescheitertKostetNichts` prüft nur die Zählung, nicht, dass die Fehlerseite erscheint.

**Nur am Gerät:** Livebild, Auslösen, Blitz, Zoom, Schärfe am echten Schild, iCloud-Foto, Festhalten auf der Adress-Tastatur, VoiceOver, LG/Philips in Bereitschaft, echte Auswertung, echter Kauf. **Inhaber:** unverändert (echte Fernseher, Anschrift für die Netzseiten, Datenschutz rechtlich, sein Ja zum Einreichen).

## Design Runde 10 (Mittel 9/9/9/9/8)

### Prüfer 1
| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

Begründung: Drei Farben, drei Formen, ein gezeichneter Fernseher, der überall mitspielt: sofort wiedererkennbar und ohne Erklärung bedienbar. Kleines iPhone und größte Schrift (63, 81a, 50, 53) sind sauber gelöst.
Handwerk 8: Das Minus der Ton-Säule klebt auf der Kante der Füllung (01-pult-ard, 50-gross-pult, 90-dunkel-pult), und im Dunkeln kippt das Gelb in ein schlammiges Oliv (90-dunkel-pult, 92-dunkel-tafel).

#### Aufgaben nach Wirkung

**Schaltpult-D1 · 90-dunkel-pult, 92-dunkel-tafel: Gelb wird Oliv**
Stört: Die Ton-Fläche wirkt braun-oliv, die Füllung hebt sich kaum ab. Hell ist sie die fröhlichste Farbe der App.
Lösung: Säule und Tasten #262A3A, Füllstand #FFD84D deckend, Zeichen auf der Säule #FFD84D, Zeichen auf der Füllung #10142C. Auf der Tafel Tasten #262A3A mit Zeichen und Wort in #FFD84D. Sender-Fläche unverändert.
Abnahme: Auf keinem dunklen Bild ist ein Olivton zu sehen; der Füllstand leuchtet klar gelb.

**Schaltpult-D2 · 01-pult-ard, 33-pult-ziffern, 50-gross-pult: Minus klebt auf der Füllkante**
Stört: Bei Ton 18 liegt die Kante der gelben Füllung wenige pt unter dem Minus, das liest sich wie ein Fehler.
Lösung: Füllung nicht als Fläche hinter den Tasten, sondern als eigener Pegelstreifen: 10 pt breit, 12 pt vom Außenrand der Säule, 32 pt Abstand oben und unten, Enden rund, Spur #FFE58A, Füllung #F5BE00. Plus, Zahl und Minus bleiben mittig auf ruhigem #FFF0B3. Gilt ebenso für 13-tastatur.
Abnahme: Bei Ton 0, 18, 50 und 100 berührt keine Kante ein Zeichen oder die Zahl.

**Schaltpult-D3 · 01-pult-ard, 02-tafel, 04a-geraete-ard: der Fernseher als Markenzeichen**
Stört nichts, aber das stärkste Element zeigt bisher nur ein Wort. Es soll jede Taste sichtbar beantworten.
Lösung: Der gezeichnete Fernseher spiegelt 0,8 s lang die gedrückte Taste: Lauter füllt den Bildschirm von unten in #FFD84D bis zum neuen Wert mit der Zahl in 34 pt; Senderwechsel schiebt das neue Senderwort in Laufrichtung hinein; Pfeil lässt einen 14-pt-Punkt #2F54EB in die Richtung laufen; OK lässt ihn einmal aufgehen. Danach zurück zum Sendernamen. Keine neuen Elemente, bei „Bewegung reduzieren“ nur Wechsel ohne Lauf.
Abnahme: Je ein Standbild für Lauter, Sender vor, Pfeil rechts und OK zeigt vier klar verschiedene Bildschirme im selben Gehäuse.

**Schaltpult-D4 · 05-suche: untere Hälfte tot, Suche und Auswege gleich laut**
Stört: Drei gleichrangige Zeilen direkt unter dem Titel, darunter rund 270 pt leer; das wichtigste Wort „einschalten“ ist klein und grau.
Lösung: Fernseher von 225 auf 270 pt Breite, „Bitte schalten Sie ihn ein.“ in 20 pt #10142C. Die drei Zeilen an den unteren Rand setzen (letzte Zeile 24 pt über dem sicheren Bereich), im Daumenbereich.
Abnahme: Fernseher und Titel stehen in der oberen Hälfte, die drei Zeilen enden unten, kein leeres Feld unter der letzten Zeile.

**Schaltpult-D5 · 14-ich: Kaufknopf beherrscht die Einstellungen**
Stört: Hellblaue Fläche und voller blauer Knopf darunter erzählen dasselbe und stapeln sich.
Lösung: Eine Fläche #E1E8FF, 88 pt hoch, ganz antippbar: links „Ein Fernseher gratis“ (20 pt halbfett) und „Noch 3 von 3 Schildern gratis“ (15 pt), rechts „Voll ansehen“ in #2F54EB mit Pfeil. Der volle Knopf entfällt.
Abnahme: Kein vollflächiger blauer Knopf auf „Ich“; „Alle Daten löschen“ ist ohne Scrollen ganz lesbar.

### Prüfer 2
Gesehen: Blatt + 20 Einzelbilder (hell, dunkel, klein, 320, größte Schrift).

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

- Handwerk 8: In 01-pult-ard klebt das Minus genau auf der Kante der gelben Füllung und sieht wie ein Anzeigestrich aus; in 90-dunkel-pult und 92-dunkel-tafel wird das Gelb zu schlammigem Oliv.
- Stark: Drei Farben, drei Aufgaben; der kleine Fernseher antwortet auf jede Taste; große Schrift und 320 pt sitzen vorbildlich.

#### Aufgaben nach Wirkung

**Schaltpult-D1 – 90-dunkel-pult, 92-dunkel-tafel, 90b-dunkel-lauter**
Stört: Oliv #3E3500 und Weinrot #4C2333 wirken schmutzig und schwer, die helle Fassung lebt von klaren Farben.
Lösung: Alle Tastenflächen dunkel einheitlich #1B2030. Farbe nur in Zeichen und Füllung: Ton #FFD95A, Sender #FFA195, Kreuz #7F9BFF. Tonfüllung #FFD95A mit 100 % Deckkraft, Zeichen darauf #10142A.
Abnahme: Keine olivfarbene oder weinrote Fläche mehr; die Tonfüllung leuchtet gelb wie im Hellen.

**Schaltpult-D2 – 01-pult-ard, 20-pult-ruhe, 63-klein-pult, 81-320-pult**
Stört: Minus und Füllkante fallen bei Lautstärke 18 zusammen.
Lösung: Plus und Minus als feste Tasten mit 56-pt-Kreis in Weiß, 70 % Deckkraft, 12 pt vom oberen und unteren Rand; die Füllung läuft dahinter durch. Obere Füllkante gerundet, Radius 12 pt.
Abnahme: Das Minus ist bei 18, 20 und 25 vollständig in seinem Kreis lesbar, nie Teil der Kante.

**Schaltpult-D3 (Markenzeichen) – 35a-pult-lauter, 35-pult-pfeil, 03a-apps-geoeffnet**
Stört: Der kleine Fernseher antwortet erst im Nachhinein und nur mit einem Zeichen; das könnte die Seele der App sein.
Lösung: Jeder Tastendruck fliegt sichtbar ins Bild: Aus der gedrückten Taste löst sich ein 14-pt-Punkt in ihrer Farbe und landet in 0,25 s im Fernseher; dieser wippt 3° auf seinen Beinen, erst dann erscheint die Antwort (Sendername, Tonstand als Zahl 34 pt über gelber Füllung, Pfeil). Antwortet der Fernseher nicht, prallt der Punkt ab und fällt nach unten weg. Bei „Bewegung reduzieren“ nur die Antwort.
Abnahme: Ein Zwischenbild zeigt den Punkt auf dem Weg; 35a zeigt „18“ statt des Lautsprechers; ein Bild ohne Verbindung zeigt den Punkt außerhalb des Fernsehers.

**Schaltpult-D4 – 02-tafel, 52-gross-tafel, 92-dunkel-tafel**
Stört: Drei Senderkreise in derselben Farbe wie die Wipptaste; der laufende Sender ist nicht erkennbar. „Gesperrt“ sagt nicht, was gesperrt ist.
Lösung: Laufender Sender kräftig #FFB3A7 mit 2-pt-Rand #10142A, die anderen weiß mit 1-pt-Rand #C9CCDA. Schloss-Text „Ansicht gesperrt“, 15 pt; bei Platznot zweizeilig.
Abnahme: ARD hebt sich deutlich von ZDF und NDR ab und passt zum Bild im Fernseher.

**Schaltpult-D5 – 04-geraete, 05-suche**
Stört: Untere Hälfte leer, bei der Suche bleibt der Nutzer ohne Zeichen, dass noch gesucht wird.
Lösung: Suche: Fernseher 260 pt breit, Balken und Kreis wandern langsam; darunter „Suche im WLAN …“ 15 pt #5C6080, Block senkrecht mittig, die drei Auswege unten 24 pt über dem Rand. Geräte: Zeilen 128 pt hoch, Fernseher 92 pt breit.
Abnahme: Kein leerer Bereich über 200 pt auf 05-suche; die drei Zeilen liegen in Daumennähe.

**Schaltpult-D6 – 07-bezahlseite**
Stört: Drei leere Farbfernseher sagen nichts; dabei ist „mehrere Fernseher“ genau der Kaufgrund.
Lösung: In die Bildschirme „Wohnen“, „Schlafen“, „Küche“ schreiben, 13 pt halbfett; Breite je 104 pt, zusammen volle Textbreite.
Abnahme: Drei beschriftete Fernseher füllen die Zeile von Rand zu Rand, kein Wort abgeschnitten.

### Prüfer 3
Leicht/modern 9 · Menschlich 9 · Eigenständig 9 · Klarheit 9 · Handwerk 8

Gesehen: Blatt plus 18 Einzelbilder (Pult, Ziffern, Tastatur, Suche, Typenschild, Ich, Bezahlseite, dunkel, klein, 320, größte Schrift). Der dünne graue Rahmen auf den "klein"- und "320"-Bildern gilt als Prüfrahmen, nicht als Mangel.

Begründung unter 9
- Handwerk 8: Das Minuszeichen der Lautstärke liegt genau auf der Oberkante der gelben Füllung. Es sieht wie ein Strich an der Kante aus, nicht wie eine Taste (01-pult-ard, 20-pult-ruhe, 63-klein-pult). Im Dunkeln wird Gelb zu schmutzigem Oliv (90-dunkel-pult).

Stark, bitte nicht anfassen: der kleine Fernseher als Anzeige, die drei Farben Sender/Ton/Steuerkreis, das graue Pult bei ausgeschaltetem Gerät.

#### Aufgaben nach Wirkung
**Schaltpult-D1 · 01-pult-ard, 13-tastatur, 63-klein-pult** – Füllstand und Minus stören sich.
Lösung: Die Füllung bekommt einen eigenen Platz: senkrechter Pegel 8 pt breit am rechten Innenrand der gelben Taste, 20 pt Abstand oben und unten, Füllung #FFD84D auf #FFF7CF. Die gelbe Taste selbst bleibt einfarbig #FFEFB0. Plus, 18 und Minus unverändert.
Abnahme: Bei Lautstärke 0, 18 und 100 berührt der Pegel kein Zeichen.

**Schaltpult-D2 · 90-dunkel-pult, 90b-dunkel-lauter** – Tontaste oliv-braun, Sendertaste weinrot; das helle Vorbild ist frisch, das dunkle schwer.
Lösung: Tasten im Dunkeln neutral #1C1F2B, Farbe nur in Zeichen, Beschriftung und Pegel: Sender #FF9E92, Ton #FFD84D, Kreis #7F9BFF.
Abnahme: Keine braune oder olive Fläche mehr; die drei Bereiche bleiben an der Zeichenfarbe erkennbar.

**Schaltpult-D3 · 01-pult-ard, 03a-apps-geoeffnet (Markenzeichen)** – Der kleine Fernseher zeigt den Sender, antwortet aber nicht sichtbar auf die Tasten.
Lösung: Jede Taste spielt 0,6 s auf dem Schirm: Lauter = gelber Balken steigt von unten mit Zahl, Sender = neuer Name rollt von unten ein, Pfeil = Pfeil wandert in Druckrichtung, OK = blauer Punkt pulst. Danach zurück zum Sendernamen. Mit leichtem Tastimpuls; bei "Bewegung reduzieren" nur Wechsel ohne Fahrt.
Abnahme: Bilder direkt nach Druck zeigen vier verschiedene Schirmbilder.

**Schaltpult-D4 · 07-bezahlseite, 97-dunkel-bezahlseite** – Zwei Häkchenzeilen klein, Kleingedrucktes 13 pt grau; der Satz unter dem Knopf bricht mit einem einzelnen Wort um.
Lösung: Vorteile 17 pt Medium. Satz kürzen auf "Einmal 19,99 €, danach nichts mehr." in einer Zeile, 15 pt #5B6080. Fernseher auf 96 pt Breite, sodass die drei die Inhaltsbreite füllen.
Abnahme: Kein Einzelwort in der letzten Zeile; Schirme schließen rechts mit den Preisfeldern ab.

**Schaltpult-D5 · 25-suche-gefunden** – Nach dem Fund stehen noch vier gleich starke Zeilen da; die wichtigste Handlung ist ein kleiner Knopf rechts.
Lösung: Name und Adresse mittig unter "Gefunden", darunter Knopf "Verbinden" in voller Breite, 60 pt hoch, #2F55EF. Die vier Zeilen unter "Anderen Weg wählen" einklappen.
Abnahme: Ein Hauptknopf, höchstens eine Nebenzeile.

**Schaltpult-D6 · 14-ich** – "Alle Daten löschen" steht halb ausgeblendet am unteren Rand und wirkt gesperrt.
Lösung: Blauen Kasten und Knopf zu einer Zeile "Zapuno Voll · ein Fernseher gratis" mit Pfeil (64 pt) zusammenlegen; so rückt die Liste rund 100 pt hoch.
Abnahme: Löschzeile ist ohne Rollen voll lesbar in #C0281C.


# Schaltpult (Zapuno) – Funktionsprüfung Runde 11, 26.12. (zweite)
**Urteil: NICHT BESTANDEN. 1 mittlerer Punkt (V1), 2 kleine (V2, V3), nichts Schweres.** U1 und U2 sind behoben. V1 ist kein Fehler dieser Runde: Er steckt schon länger in der App, und die früheren Prüfberichte nennen ihn nicht. Gefunden wurde er, weil „Erlaubnis fürs lokale Netz fehlt“ diesmal ausdrücklich zu prüfen war.

**Stand:** Programmstand dfc2f4356; der Kopf a02b2dc92 ändert nur Bilder. Kern, Proxy und `project.yml` unverändert gegenüber 3fa2ac553. Geprüft: ganzer Unterschied am Quelltext, Tests, Protokoll, 16 Fotos, kleiner Nachbau. Nichts lief auf einem Gerät. Pfade ab `Apps/Schaltpult/Sources/`.
**Lauf 51865731493 selbst gelesen:** grün im ersten Anlauf, 178 Tests, 0 Fehler, 1 übersprungen (welcher, steht nicht im Protokoll; laut Baubericht `testLoeschenNimmtVerwaisteSchluessel`). Prüfstand 9b2b06214: App-Ordner und `Packages` haben dieselben Git-Kennungen wie dfc2f4356; anders nur `ci.yml`, `screenshots.yml`, `aktive_apps.txt`, `screenshots.sh`. Kern-Tests liefen nicht mit (Kern unverändert). `check_strings.py`: „Übersetzungen OK“.

## Offen
- **V1 (mittel) Ohne die Erlaubnis „Lokales Netzwerk“ ist Zapuno tot und gibt falschen Rat.** Beleg: `TV/Discovery.swift:97-112` (`isOpen` macht aus einer Sperre durch iOS dasselbe wie „antwortet nicht“); `Views/SearchView.swift:90`; Texte `devices.none`, `check.reach.fail`; im ganzen Quelltext und in allen Texten kommt die Erlaubnis nur in der iOS-Frage selbst vor.
  Ablauf: Beim ersten Suchen fragt iOS nach dem lokalen Netzwerk, der Nutzer tippt „Nicht erlauben“. Zapuno sucht jetzt 30 s und meldet „Nichts gefunden. Ist der Fernseher an und im selben WLAN?“. Beides stimmt, trotzdem findet es nie etwas. Auch „Adresse eingeben“ scheitert („antwortet kein bekannter Fernseher“). Wird die Erlaubnis erst später entzogen, sagt „Verbindung prüfen“: „Er antwortet nicht. Bitte schalten Sie den Fernseher ein.“ iOS fragt nicht von selbst noch einmal. Mittel, weil die Hauptfunktion ausfällt und nichts den Weg zurück zeigt; bei der Kamera macht die App es richtig (Satz und „Einstellungen öffnen“).
  Lösung: In `isOpen` bei `.waiting` und beim Ablauf der Zeit `conn.currentPath?.unsatisfiedReason == .localNetworkDenied` merken. Erst am Ende der Suche auswerten, denn solange die iOS-Frage offen ist, sieht es vermutlich genauso aus. Dann statt `devices.none`: „Zapuno darf nicht ins lokale Netzwerk. Bitte in den Einstellungen erlauben.“ mit „Einstellungen öffnen“; derselbe Satz in „Verbindung prüfen“ und bei der Adresse. Nur am Gerät zu prüfen, der Simulator fragt nicht.
- **V2 (klein) Die 30 s laufen weiter, während die App im Hintergrund liegt.** Beleg: `Connector.swift:80-83` und `:42` (Uhrzeit); die Suche kennt keinen App-Wechsel. Ablauf: Die Suche läuft 5 s, der Nutzer wechselt in die iPhone-Einstellungen und verbindet das richtige WLAN, nach 40 s kommt er zurück: sofort „Nichts gefunden“, obwohl im neuen WLAN nie gesucht wurde. Ebenso endet sie gleich, wenn beim Netzwechsel am Ende eines Durchgangs kurz keine WLAN-Adresse da ist (`:75`). Klein, weil „Nochmal suchen“ dasteht. · Lösung: Kommt die App nach vorn und war die Suche beim Verlassen noch am Laufen, `search()` neu starten.
- **V3 (klein) Doppeltipp hebt sich selbst auf.** Beleg: `Views/SearchView.swift:91` und `:159`; Fotos 05 und 26a: „Abbrechen“ und „Nochmal suchen“ liegen beide auf Höhe 521, genau übereinander, und tauschen ohne Übergang. Ablauf: Wer „Nochmal suchen“ zweimal schnell antippt, bricht die neue Suche sofort ab und liest „Suche beendet“; ein Doppeltipp auf „Abbrechen“ startet sie neu. · Lösung: beide Knöpfe nach einem Wechsel etwa 0,6 s lang nichts tun lassen.

## U1 Weitersuchen: behoben
- Ohne Treffer folgt Durchgang auf Durchgang, nach 30 s „Nichts gefunden“. Ein Treffer steht sofort da, der laufende Durchgang endet noch, dann ist Schluss.
- **Abbrechen:** hält sofort an, ein später Treffer der alten Suche erscheint nicht (`take` prüft den Abbruch). **Zweimal gestartet:** `halt()` beendet Suche und Uhr der ersten, es läuft immer nur eine. **Ohne WLAN:** ein Durchgang, dann gleich die Frage nach dem WLAN; vorher wartete die App 8 s.
- **Spät eingeschaltet, nachgerechnet** (11 Pakete zu 0,6 s): bis 23 s immer gefunden, bei 25 s in 8 von 11 Fällen, bei 28 s in 3 von 11. Bremst ein Gerät mit offenem Anschluss jeden Durchgang um 4 s, bei 20 s in 10 von 11. Kein Punkt: Der Balken zeigt das Ende, danach steht „Nochmal suchen“ da.
- Kommt ein Treffer, während das Schild fotografiert oder die Adresse getippt wird, bleibt diese Seite offen.

## U2 Mediathek: behoben
- Beim Laden: Ladezeichen, „Foto wird geladen …“, Auslöser gesperrt, „Abbrechen“; auch wenn die Kamera verboten ist. Fehler: 4 s ein Satz, Auslöser frei, dasselbe Bild erneut wählbar.
- Spätes Bild: nach „Abbrechen“, Schließen oder neuer Auswahl verworfen (`LabelPick`), zusätzlich nimmt `take` nur an, solange die Kamera offen ist. Auslösen und Mediathek fast zugleich: Nur das erste Bild zählt.
- **Gratis-Prüfungen:** Laden, Abbruch, Fehler und verworfene Bilder erreichen den Kern nicht und zählen nicht. Gezählt wird weiter nur dort, mit derselben Regel wie vorher.
- Kein Foto beim Auslösen: jetzt ein Satz statt des weißen Blitzes.

## Lautstärke: ohne Befund
- **Bekannt:** Zahl und Pegel zeigen den gemeldeten Wert, auf 0 bis 1 begrenzt. **0:** „0“, Pegel leer. **100:** passt, Pegel genau voll (Foto 35b). **Stumm:** Zahl durchgestrichen, Pegel leer. **Unbekannt oder aus:** keine Zahl, kein Pegel, Zeichen mittig (Foto 21b); der Fernseher zeigt „Lauter“ statt einer Zahl.
- Nachgerechnet für vier Säulengrößen: mindestens 21 pt Luft zwischen Plus/Minus und Pegel; kleine Werte wirken durch das runde Ende etwas höher (1 von 100: 10 von 207 pt), die Zahl daneben stimmt.

## Verlorene Funktionen, alte Daten, Anzeigen
- Eigener Vergleich alt gegen neu: Alle Knöpfe und Wege sind verdrahtet. „Zapuno Voll ansehen“ auf „Ich“ ist jetzt die ganze Fläche statt eines Knopfs. Weggefallen ist nur das Lautsprecher-Zeichen im Fernseher, dort steht die Zahl.
- Kein Speicherformat geändert, `testAlteGespeicherteListeBleibtLesbar` läuft weiter. Keine neue Anzeige hängt an einer laufenden Bewegung; der Balken rechnet aus der Uhrzeit.
- `LGClient` nutzt in der App dieselbe Leitung wie bisher, mit denselben Grenzen (2,5 s Aufbau, 10 s Ruhe). Der kürzere Satz „Einmalig … Keine weiteren Abbuchungen.“ bleibt richtig.

## Tests
- 168 → 178: 10 neue, kein Name verschwunden. Zwei Erwartungen entfielen zu Recht, weil es die Kante und die Füllung der Säule nicht mehr gibt; `testPegelBeruehrtKeinZeichen` prüft mehr als vorher. `testNeuKoppelnUebergehtDenSchluessel` läuft ohne Netz und prüft zusätzlich den Wert des Schlüssels; der Weg mit Schlüssel über eine echte Leitung bleibt in `LGBereitschaftTests`.
- Lücken: V1, V2, V3; dass `take` ein spätes Bild abweist, ist nur am Quelltext geprüft.

**Nur am Gerät:** Erlaubnis-Frage und Ablehnen, Suche im echten WLAN, Foto aus iCloud, Kamera, VoiceOver, LG/Philips in Bereitschaft, echter Kauf. **Inhaber:** unverändert (echte Fernseher, Anschrift, Datenschutz rechtlich, sein Ja zum Einreichen).

## Design Runde 11 (Mittel 9/9/9/9/8)

### Prüfer 1
Gesehen: Blatt, beide Vergleichsblätter, 40 Einzelbilder (hell, dunkel, klein, 320 breit, größte Schrift). Bewegung nur aus Standbildern beurteilt. Maße an den Bildern geschätzt (414 px Bildbreite).

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

- Leicht 9: weißer Grund, drei Farben mit fester Bedeutung (Rosa = Sender, Gelb = Ton, Blau = Steuern), keine Kartenstapel.
- Menschlich 9: der gezeichnete Fernseher antwortet auf jede Taste (01, 21, 35, 35a) und trägt Suche, Kamera, Code und Geräte.
- Eigenständig 9: im Vergleich mit den anderen Apps sofort wiederzuerkennen; keine teilt Form oder Farbordnung.
- Klarheit 9: Pult ohne Erklärung bedienbar; bei Störung bleibt genau ein blauer Knopf (06 „Prüfen“, 23 „Koppeln“).
- Handwerk 8, Mangel: 87-320-bezahlseite-gross: zweiter Preis mitten in „pro Jahr“ verblasst, kein Vorteil vor „Kaufen“ sichtbar. 86c-320-tastatur-gross: „Abspielen“ kleiner als die vier Nachbarn.

#### Aufgaben nach Wirkung
**Schaltpult-D1 – Bezahlseite bei größter Schrift (87-320-bezahlseite-gross, 53-gross-bezahlseite)**
Stört: Die Preisfelder verbrauchen den Platz; auf 320 ist das Jahresangebot angeschnitten, der Nutzen unsichtbar.
Lösung: Nur bei Bedienungshilfen-Schriftgrößen Preis und Laufzeit in eine Zeile („19,99 € einmalig“), Preis höchstens 28 pt, Laufzeit 20 pt, Feldhöhe 72 pt, Radius 28 pt, Abstand 8 pt. Passt eine Zeile nicht (andere Sprachen), umbrechen statt kürzen. Doppelte Preiszeile über „Kaufen“ auf 17 pt. Vorteile bleiben darunter und rollen.
Abnahme: Auf 87 beide Angebote vollständig lesbar und der Anfang des ersten Vorteils sichtbar; auf 53 beide Vorteile vollständig.

**Schaltpult-D2 – Markenzeichen: Der Senderwechsel läuft durch den Fernseher (01-pult-ard, 02-tafel, 90-dunkel-pult)**
Stört: Nichts ist falsch, aber der Fernseher ist auf 01 ein stehendes Schild. Hier kann die App unverwechselbar werden.
Lösung: Bei Sender vor/zurück schiebt sich der alte Name senkrecht aus dem Bildschirm, der neue folgt in Tastenrichtung (0,28 s, weich auslaufend), dazwischen eine 2 pt starke Linie #14182E, auf die Bildschirmfläche beschnitten. Dazu ein leichter Tastimpuls beim Einrasten. Fläche bleibt #FFB1A5. Nur vom Fernseher gemeldete Sender zeigen; ohne Meldung läuft der Tastenpfeil durch. Bei „Bewegung reduzieren“ nur überblenden.
Abnahme: Neues Halbzeit-Bild zeigt unten „ARD“ und oben „ZDF“ angeschnitten im selben Fernseher, durch die Linie getrennt; nichts ragt über den Rahmen.

**Schaltpult-D3 – Leere Fernseher auf der Bezahlseite (07-bezahlseite, 97-dunkel-bezahlseite)**
Stört: Drei leere Farbflächen erzählen nicht, was man kauft.
Lösung: Raumnamen in die Bildschirme: „Wohnen“, „Schlafen“, „Küche“, 15 pt halbfett, mittig, mindestens 8 pt Seitenrand. Schrift #14182E auf Rosa und Gelb, Weiß auf Blau #2F55EE; dunkel überall #14182E. Größe und Lage der Fernseher bleiben.
Abnahme: Auf 07 und 97 drei verschieden benannte Räume, jeder Name einzeilig und ungekürzt, auch in FR und PL.

**Schaltpult-D4 – Beschriftung „Abspielen“ (86c-320-tastatur-gross)**
Stört: Ein Wort ist kleiner als die Nachbarn und wirkt wie ein Fehler.
Lösung: Alle fünf Beschriftungen in gemeinsamer Größe; die längste bestimmt sie, mindestens 13 pt. Reicht das nicht, Abspielen und Pause zu einer Taste „Play/Pause“ verbinden, sofern der Fernseher das unterstützt.
Abnahme: Auf 86c gleiche Buchstabenhöhe und gemeinsame Grundlinie in der ganzen Reihe.

**Schaltpult-D5 – Lautstärke-Spur (01-pult-ard, 13-tastatur, 21-pult-stumm)**
Stört: Weiße Spur auf hellem Gelb ist kaum zu sehen; der Füllstand wirkt wie ein loser Strich.
Lösung: Spur #E3C765 statt Weiß, Füllung #14182E statt #F5C000, Breite weiter 8 pt. Dunkel unverändert.
Abnahme: Auf 01 Anfang, Ende und Füllstand der Spur auf Armlänge erkennbar; auf 21 leere Spur klar sichtbar.

### Prüfer 2
Gesehen: das Blatt, start-1 und start-2, dazu rund 55 Einzelbilder (320er iPhone, dunkel, größte Schrift, Einrichtung, Kamera, PL/FR). Bewegung nur als Standbild beurteilt.

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

- **Leicht/modern 9:** Weißer Grund, drei Farben mit fester Bedeutung (Rosa Sender, Gelb Ton, Blau Steuern), viel Luft (01-pult-ard).
- **Menschlich 9:** Der gezeichnete Fernseher trägt Suche, Kopplung, Prüfung und Kamera-Rahmen (05, 09, 12, 30a). Kein Baukasten.
- **Eigenständig 9:** Kein anderer Startbildschirm des Hauses auf start-1/start-2 sieht so aus. Der Fernseher zeigt den echten Zustand (ARD, Lautstärke, stumm, aus).
- **Klarheit 9:** Als Fernbedienung sofort erkannt; bei Störung bleibt genau eine blaue Taste: „Prüfen“ (06), „Ein“ (22g).
- **Handwerk 8:** Ausgerechnet unter „Große Tasten“ sind die Wörter klein (02, 92: etwa 20 pt auf 136 pt hohen Tasten). Dazu ein angeschnittener Preis (87) und eine Begrüßung ohne Bild (60).

#### Aufgaben nach Wirkung

**Schaltpult-D1 · 02-tafel, 36, 37, 92-dunkel-tafel · Große Tasten wirklich groß beschriften**
- Stört: Wer diese Ansicht wählt, sieht schlecht. „Leiser“, „Lauter“, „Sender vor“ sind kaum größer als die Schrift auf dem Pult.
- Lösung (Normalschrift, 390 pt breit): Leiser/Lauter/Sender zurück/Sender vor 24 pt halbfett, Zeichen 38 pt, 10 pt Abstand dazwischen. ARD/ZDF/NDR 32 pt, Ziffer darunter 20 pt. „Aus“ 28 pt, Zeichen 36 pt. Flächen, Farben und Tastenhöhen bleiben. Passt „Sender zurück“ nicht (320 pt), zweizeilig wie in 83a statt kleiner.
- Abnahme: Auf 02 und 92 ist jedes Tastenwort deutlich größer als „Wohnzimmer“; nichts abgeschnitten.

**Schaltpult-D2 · 87-320-bezahlseite-gross · Zweiter Preis ganz sichtbar**
- Stört: „pro Jahr“ verblasst mitten im Wort; das Jahresangebot wirkt abgeschnitten.
- Lösung: Nur bei größter Schrift auf 320 pt beide Preiskarten 124 pt hoch (statt rund 155), Innenabstand oben/unten 12 pt, Abstand dazwischen 10 pt, Ecken 40 pt. Der Verlauf am unteren Rand beginnt erst unter der zweiten Karte.
- Abnahme: Beide Karten stehen samt unterer Rundung vollständig über „19,99 € einmalig“.

**Schaltpult-D3 · 60-gross-begruessung · Begrüßung behält ihr Bild**
- Stört: Bei größter Schrift fehlt der Fernseher; übrig bleiben Text und rund 220 pt leere Fläche. Der erste Eindruck verliert alles Eigene.
- Lösung: In die Lücke zwischen „Google TV“ und „Weiter“ den Fernseher mit „Hallo“ setzen: 160 × 112 pt plus Füße, mittig, Linie 3 pt #12162E, links Rosa #FFB3A7 und rechts Gelb #FFDB66 als 28 pt breite Felder. Reicht die Höhe nicht (unter 150 pt frei), entfällt er.
- Abnahme: Auf 60 steht der Fernseher mit „Hallo“ frei zwischen Text und Knopf.

**Schaltpult-D4 · 07-bezahlseite, 97 · Drei leere Fernseher sagen nichts**
- Stört: Die leeren Farbflächen wirken wie Platzhalter, während der erste Vorteil „So viele Fernseher, wie Sie haben“ heißt.
- Lösung: Raumnamen auf die Schirme: „Wohnen“, „Schlafen“, „Küche“, 17 pt halbfett, mittig. Schrift #12162E auf Rosa und Gelb, Weiß auf Blau; dunkel überall #12162E. Größe bleibt, kein weiteres Element. Übersetzungen einzeilig, mindestens 14 pt.
- Abnahme: Auf 07 und 97 versteht man ohne den Text darunter: mehrere Räume, mehrere Fernseher.

**Schaltpult-D5 · 86c-320-tastatur-gross · Untere Reihe gleich groß**
- Stört: „Abspielen“ ist sichtbar kleiner als „Zurück“, „Start“, „Stumm“ und „Pause“ daneben.
- Lösung: Spalten nach Wortbreite statt fünf gleiche Spalten, 8 pt Mindestabstand, alle Wörter 14 pt halbfett auf einer Grundlinie. Tippfläche je Taste mindestens 44 × 44 pt.
- Abnahme: Fünf Wörter in gleicher Höhe und Stärke, keines berührt das nächste.

**Schaltpult-D6 · 01-pult-ard, 90 · Markenzeichen: Der Fernseher schaltet mit**
- Chance, kein Mangel: Der kleine Fernseher zeigt Zustände bereits; beim Umschalten soll man das Zappen auch sehen.
- Lösung: Bei „Sender hoch“ schiebt sich das neue Senderbild von unten in den Schirm, das alte nach oben hinaus; bei „runter“ umgekehrt. 220 ms, weich auslaufend, beide Felder #FFB3A7 mit 2 pt Trennlinie #12162E, Name 38 pt. Erst starten, wenn der Fernseher den neuen Sender meldet; ohne Meldung keine Bewegung und kein erfundener Name. Bei „Bewegung reduzieren“ sofortiger Wechsel.
- Abnahme: Neues Standbild bei 50 % (hell und dunkel): halb „ARD“, halb „ZDF“ im Schirm, sauber am Rahmen beschnitten; Tasten unverändert.

### Prüfer 3
| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

- **Leicht 9:** Weißer Grund, drei Farben mit fester Bedeutung (Koralle Sender, Gelb Ton, Blau Steuern), ein Hauptknopf (01, 20, 05).
- **Menschlich 9:** Der gezeichnete Fernseher zeigt echte Zustände statt Schmuck: ARD, stumm, aus, Akzeptieren, Kamerarahmen (01, 21, 22a, 09, 30a).
- **Eigenständig 9:** Kein anderes Haus-Programm sieht so aus; Säule–Kreis–Säule trägt von der Suche bis zum Pult.
- **Klarheit 8:** „Gesperrt“ steht über Tasten, die funktionieren (02). „Tastatur“ öffnet eine Wischfläche namens „Tippen und Wischen“ (13). „Groß“ sagt nicht, was groß wird (01).
- **Handwerk 8:** Cremefarbener, blendender Fernseher im Dunkeln (90b), zweiter Preis abgeschnitten (87), Begrüßung in größter Schrift ohne Bild und mit toter Fläche (60).

Geprüft: 55 Einzelbilder (hell, dunkel, klein, 320 breit, größte Schrift, Polnisch), das Blatt, beide Hausvergleiche. Bewegung nur an Standbildern beurteilt.

#### Aufgaben nach Wirkung (Maße in pt)
- **Schaltpult-D1 – „Gesperrt“ führt in die Irre** · 02-tafel, 52, 83, 92, 22f. Stört: Man liest „Gesperrt“ und glaubt, die Tasten gingen nicht. Gesperrt ist nur das Ändern der Sender.
  - Lösung: Oben rechts statt Schloss + „Gesperrt“ nur „Sender ändern“, 17 halbfett, #2F55F0 (dunkel #7F9BFF), Tippfläche mindestens 44 hoch; der bisherige Schutz beim Öffnen bleibt. Im offenen Zustand (37) dort „Fertig“, neben dem Fernseher „Sender antippen zum Ändern“. Bei 320 Breite „Ändern“ statt des Schlosses.
  - Abnahme: Auf 02, 52, 83, 92 und 22f kommen weder „Gesperrt“ noch ein Schloss vor; auf 37 steht „Fertig“.
- **Schaltpult-D2 – Tastenname und Ziel passen nicht zusammen** · 01-pult-ard, 20, 13-tastatur, 57, 86c. Stört: Wer „Tastatur“ tippt, sieht vor allem eine riesige Wischfläche. „Groß“ ist ohne Hauptwort rätselhaft.
  - Lösung: Untere Reihe „Apps“, „Große Tasten“, „Tippen“; Symbol 22 über Text 13 halbfett, drei gleich breite Spalten, Höhe 52, #11152E; bei großer Schrift darf der Text zweizeilig werden. Titel der Zielseite „Tippen“ (28, einzeilig). In der blauen Fläche „Wischen“ und „Tippen = OK“ ersetzen durch einen Kreis #2F55F0, Durchmesser 72, „OK“ weiß 20 halbfett; Pfeile und Wischen bleiben.
  - Abnahme: Auf 01 steht „Große Tasten“ vollständig; 13 heißt „Tippen“ und zeigt den OK-Kreis wie das Pult; auf 57 und 86c ist der Titel einzeilig.
- **Schaltpult-D3 – Markenzeichen: Die Taste springt in den Fernseher** · 01, 35, 35a, 02, 90. Stört: Der Fernseher antwortet schon, doch auf den Standbildern wechselt nur sein Inhalt; der Zusammenhang Taste → Fernseher ist noch nicht unverwechselbar.
  - Lösung: Beim Druck löst sich die Form der Taste (Säule #FFB3A7, Säule #FFDB66, Kreis #2F55F0), 28 breit, aus der Tastenmitte, gleitet in 220 ms in den Fernseher und wächst dort zur Füllung; dann erscheint ARD, 18 oder Pfeil. Die Taste gibt auf 96 % nach. Der Befehl geht sofort hinaus, schnelles Drücken überspringt den Flug. Bei „Bewegung reduzieren“ nur Farbwechsel. Kein Leuchten, keine Schatten.
  - Abnahme: Neue Standbilder bei 50 % für Sender, Ton und Pfeil zeigen genau eine Farbform zwischen Taste und Fernseher; bei 100 % entsprechen sie 01, 35a und 35.
- **Schaltpult-D4 – Cremefarbener Fernseher im Dunkeln** · 90b-dunkel-lauter. Stört: Die fast weiße Cremefläche ist der hellste Fleck im dunklen Zimmer, eine verbotene Farbe und fremd neben den dunklen Säulen.
  - Lösung: Leerer Teil des Bildschirms #252A3C, Pegel #FFD83F, Zahl #FFFFFF, weißer Rahmen bleibt. Wo der Pegel hinter der Zahl liegt, ist dieser Teil der Zahl #11152E.
  - Abnahme: Auf 90b gibt es keine Cremefläche; nur der Pegel ist gelb, die Zahl klar lesbar, auch bei halbem Pegel.
- **Schaltpult-D5 – Zweiter Preis abgeschnitten** · 87-320-bezahlseite-gross. Stört: „pro Jahr“ wird vom Fuß halb verdeckt; der Kunde sieht nicht beide Angebote vollständig.
  - Lösung: Nur bei höchstens 600 Höhe und großer Schrift: Titel und Preis höchstens 32, Zeitraum höchstens 22, Innenabstand oben/unten 10, Kartenhöhe 88, Abstand 8, Eckradius 28. Vorteile folgen beim Rollen; Preiszeile und Knopf bleiben fest.
  - Abnahme: Auf 87 sind beide Karten samt unterem Rand sichtbar, mindestens 8 über der Preiszeile, nichts ausgeblendet.
- **Schaltpult-D6 – Begrüßung verliert in größter Schrift ihr Gesicht** · 60-gross-begruessung. Stört: Der erste Eindruck ist nur grauer Text, darunter etwa 200 leere Fläche; der Fernseher fehlt.
  - Lösung: Fernseher „Hallo“ mittig zwischen Markenzeile und Knopf, 168 × 118 plus Füße, Linie 2,5 in #11152E, „Hallo“ 30 halbfett, je mindestens 24 Abstand. Sind unter 170 frei, erst auf 112 × 78 verkleinern, dann weglassen. Fließtext #11152E statt Grau.
  - Abnahme: Auf 60 ist der Fernseher ganz zu sehen, nichts überlappt, keine Leerfläche über 60 zwischen Text und Bild.


# Schaltpult (Zapuno) – Funktionsprüfung Runde 12, 26.12. (dritte)
**Urteil: NICHT BESTANDEN. 1 mittlerer Punkt (W1), 2 kleine (W2, W3), nichts Schweres.** V2 und V3 sind behoben. V1 ist sauber gebaut, fragt aber ausgerechnet das Gerät, das Apple von der Erlaubnis ausnimmt.

**Stand:** Programmstand 99480fd47; bis Kopf 485fc4686 nur Fotos. Kern, Proxy und `project.yml` unverändert gegenüber dfc2f4356. Geprüft: ganzer Unterschied am Quelltext, Apples TN3179 im Wortlaut, Nachbau (`arbeit/Schaltpult/sender.py`), 10 Fotos. Nichts lief auf einem Gerät. Pfade ab `Apps/Schaltpult/Sources/`.
**Lauf 51919869027 selbst gelesen:** grün im ersten Anlauf, 202 Tests, 0 Fehler, 1 übersprungen. Prüfstand 9416997b6: App-Ordner und `Packages` haben dieselben Git-Kennungen wie 99480fd47; anders nur CI-Dateien, `aktive_apps.txt`, `screenshots.sh`. Kern-Tests liefen nicht mit (Kern unverändert). `check_strings.py`: „Übersetzungen OK“.

## Offen
- **W1 (mittel) „Erlaubnis fehlt“ bleibt in vielen Haushalten vermutlich aus; dann ist V1 dort unverändert.** Beleg: `TV/LocalAccess.swift:35` nimmt als Prüfadresse den ersten Nachbarn, also die .1, „meist dem Router“ (`:120`). TN3179, Ausnahmen: „If your device’s DNS server is on a local network, traffic to it doesn’t require local network access.“ Zu Hause ist der Router fast immer auch der DNS-Server.
  Ablauf: Erlaubnis abgelehnt, Router auf .1 (Fritz!Box, Speedport). Die Leitung zu ihm kommt trotzdem durch oder bleibt stumm; beides heißt `open` (`:86`, `:92`; Nachbau: nach 0,1 bzw. 0,8 s). Es folgen 30 s Suche und „Nichts gefunden. Ist der Fernseher an …“, bei „Prüfen“ wieder „Bitte schalten Sie den Fernseher ein“. Kein Test sieht das: Alle setzen eine nachgebaute Leitung ein. Ob iOS die Ausnahme auch für Anschluss 80 gelten lässt, zeigt nur ein Gerät; der Wortlaut sagt ja.
  Lösung: Nicht den Router fragen. (a) Ist ein Fernseher gemeint (Prüfen, Pult, Verbinden, Adresse von Hand), dessen Adresse und Anschluss an `ask` geben. (b) Bei der Suche mehrere Nachbarn zugleich, ohne .1, .254 und den eingetragenen DNS-Server; noch besser die Leitungen der Suche selbst auswerten (`TVFinder.isOpen` sieht `waiting` ohnehin). Gesperrt, sobald eine Leitung 2 s `localNetworkDenied` nennt; „durch“ beim Router zählt nie als Beweis. Test: Router offen, Nachbar gesperrt ergibt `denied`. Danach am Gerät mit gewöhnlichem Router prüfen.
- **W2 (klein) Beim schnellen Zappen kann der falsche Sender dastehen.** Beleg: `TV/Store.swift:455-461`: Der erste Name, der anders ist als der gemerkte, gilt als der neue. Ablauf (nachgerechnet): zweimal „Sender vor“ im Abstand von 0,6 s, der Fernseher nennt den neuen Sender erst nach 0,6 s: Zapuno zeigt „ARD → ZDF“ und sagt „ZDF“ an, es läuft aber 3sat; berichtigt wird das nicht. Ebenso, wenn er länger als etwa 1,8 s braucht (der alte Name bleibt gemerkt, beim nächsten Druck erscheint der Sender davor) oder jemand mit der alten Fernbedienung umgeschaltet hat (ARD gemerkt, RTL läuft: zeigt „ARD → RTL“, richtig wäre SAT.1). Klein, weil es nach 1,8 s verschwindet, nichts verstellt und der Fernseher selbst das Richtige zeigt.
  Lösung: Einen neuen Namen erst zeigen, wenn zwei Antworten hintereinander gleich sind; folgte der Druck weniger als 2,5 s auf den vorigen, nur merken und „Sender vor“ stehen lassen. Kommt in vier Fragen kein anderer Name, `station = nil`. Einen gemerkten Namen nach etwa 30 s verfallen lassen.
- **W3 (klein) Das neue LG-Recht geht auch an schon gekoppelte Geräte.** Beleg: `TV/Clients.swift:390` bittet bei jeder Verbindung um `READ_CURRENT_CHANNEL`, auch mit vorhandenem Schlüssel (`:439`). Lehnt der LG nur die Sender-Frage ab, geht nichts verloren (`try?` in `Store.swift:473` und `:687`). Fragt er dagegen neu „Zulassen?“, wird daraus `needsPairing` (`:445`): Das ganze Pult steht auf „Koppeln“, bis jemand am Fernseher zustimmt, alles nur für eine Anzeige. Wie webOS sich hier verhält, ist nicht belegt. Klein, weil es höchstens Testgeräte trifft, solange die App nicht erschienen ist, und einmal neu koppeln es behebt.
  Lösung: Das Recht nur erbitten, wenn neu gekoppelt wird (`clientKey == nil`), und je Gerät merken, dass es erteilt wurde. Alte Schlüssel melden sich mit der bisherigen Liste an, und ohne Merker entfällt die Sender-Frage.

## Erlaubnis: die übrigen Fälle
- **Fälschlich „Abgelehnt“?** Frage noch offen: nein, die App ist dann nicht vorn, und die Zählung beginnt danach neu; bleibt sie 60 s offen, heißt es nur „vielleicht“. WLAN aus, Flugmodus: keine Leitung, der bisherige Satz. VPN, Fernseher aus: kein `localNetworkDenied`, also nein. Rest: Hängt iOS nach dem Erlauben noch 2 s nach, stünde kurz „Erlaubnis fehlt“ da und die laufende Suche endete; „Nochmal suchen“ hilft. Nur am Gerät zu sehen.
- **Nach dem Erlauben:** Suche, Adresse, Verbinden und „Prüfen“ gehen je einmal weiter. Auch zwei schnelle Rückkehren starten nichts doppelt: Beide bekommen dieselbe Antwort, und die zweite findet den Schritt schon verändert (`Connector.swift:130-135`).
- **„Prüfen“:** ohne Antwort 0,8 bis 0,9 s länger, bei Ablehnung 2 s, höchstens 4 s. Annehmbar.

## V2 und V3: behoben
- **Hintergrund:** Die Suche hält an, sobald die App nicht vorn ist, fragt dort nichts ab und kostet keinen Akku. Jede Rückkehr beginnt mit vollen 30 s, auch nach mehrfachem Hin und Her; es läuft immer nur eine. Schließen oder „Abbrechen“ davor bleibt gültig. Auch die Mitteilungszentrale setzt sie zurück: harmlos. Kurz fehlendes WLAN beendet sie nicht mehr.
- **Sperre 0,6 s:** Sie gilt nur für „Abbrechen“, „Nochmal suchen“ und „Einstellungen öffnen“ auf der Suchseite, nie für Tasten oder Treffer. Verschluckt wird höchstens „Abbrechen“ in den ersten 0,6 s einer Suche. In Ordnung.

## Senderwechsel sonst
- Zwei Fernseher: Der Wechsel vergisst den Namen, späte Antworten des alten werden verworfen. Abbruch mittendrin: keine Bewegung, kein Name. Andere Taste dazwischen: Ihre Antwort bleibt stehen. Fremde Namen: höchstens 20 Zeichen, nur als Text gezeigt. Schweigt der Fernseher, bleibt „Sender vor“; ein stummer LG kann die nächste Taste dabei um bis zu 1 s verzögern.

## Verlorene Funktionen, alte Daten, Anzeigen
- Eigener Vergleich alt gegen neu: alle Knöpfe und Wege verdrahtet. „Gesperrt/Offen“ heißt jetzt „Sender ändern/Fertig“, weiter 2 s halten, VoiceOver schaltet direkt. Kein Speicherformat geändert, `testAlteGespeicherteListeBleibtLesbar` läuft weiter.
- Keine Anzeige hängt an einer laufenden Bewegung: Beim Senderwechsel ist der Ruhezustand der neue Name. Die geteilte Zahl im Dunkeln stimmt (Foto 90d).

## Tests
- 178 → 202: 24 neue, alle in `ErlaubnisTests.swift`; in den vier alten Dateien gleich viele wie vorher (106, 9, 18, 45). Zwei angepasste Erwartungen sind gleich streng. Lücken: W1, W2, W3.

**Nur am Gerät:** Erlaubnis-Frage und Ablehnen (mit Router auf .1), LG alt gekoppelt, Sendernamen echter Fernseher, VoiceOver, echter Kauf. **Inhaber:** unverändert.

## Design Runde 12 (Mittel 9/9/9/9/8)

### Prüfer 1
Geprüft: Blatt plus 42 Einzelbilder (hell, dunkel, kleines iPhone, 320 pt, größte Schrift, PL, FR). Bewegungen sind nur als Standbilder beurteilt.

| Leicht/modern | Menschlich | Eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

- **Leicht/modern 9:** weißer Grund, drei klare Farbflächen, keine Kartenstapel, keine Verläufe.
- **Menschlich 9:** Der gezeichnete Fernseher mit Beinchen antwortet auf jede Taste (01, 34, 35, 35a). Das ist eine echte Idee.
- **Eigenständig 9:** Rosa = Sender, Gelb = Ton, Blau = Steuern zieht sich durch. Im Haus sieht nichts so aus.
- **Klarheit 9:** Pult sofort verständlich; bei „Keine Verbindung“ (06) wird OK zu „Prüfen“, sehr gut.
- **Handwerk 8:** Bei größter Schrift sichtbare Mängel: Geräteliste (55) verrutscht, Tastenreihe (86c) stößt fast aneinander. Dazu ein Entwicklersatz im Ergebnis (11).

#### Aufgaben nach Wirkung

**Schaltpult-D1 · 55-gross-geraete.** Der Fernseher klebt oben am Kartenrand (etwa 8 pt), Haken und „…“ schweben neben der Modellnummer, und Marke, Modell und Jahr füllen drei graue Zeilen.
Lösung: Innenabstand rundum 20 pt. Oberste Zeile: Fernseher links, Haken und „…“ rechts, auf dessen Mitte ausgerichtet. Darunter Name, dann nur „LG · 2023“ in einer Zeile, #5A5F7D. Die Modellnummer entfällt ab der ersten Bedienungshilfen-Schriftgröße und steht im „…“-Menü.
Abnahme: Karte höchstens 190 pt hoch, Haken auf Höhe des Fernsehers, eine graue Zeile je Gerät.

**Schaltpult-D2 · 86c-320-tastatur-gross.** Fünf Beschriftungen stehen mit etwa 6 pt Abstand und lesen sich als ein Satz: „Zurück Start Stumm Abspielen Pause“.
Lösung: Wenn der Abstand unter 12 pt fällt, zwei Reihen: oben Zurück, Start, Stumm; darunter Abspielen, Pause. Jede Taste mindestens 48 pt hoch, Spalten gleich breit. Wischfläche und Ton dafür um etwa 56 pt niedriger; Titel hier nur „Wischen“, einzeilig.
Abnahme: mindestens 12 pt zwischen allen Beschriftungen, nichts abgeschnitten.

**Schaltpult-D3 · 13-tastatur, 57, 86c (Markenzeichen).** Die größte Fläche der App ist leer und erklärt sich mit „Tippen = OK“, das klingt technisch. Hier fehlt die blaue Scheibe, das Herz des Pults.
Lösung: Die Scheibe wird zum Daumen. In Ruhe liegt mittig eine Scheibe von 88 pt, #2F55F0, mit „OK“ in Weiß, 20 pt halbfett. Beim Wischen folgt sie dem Finger bis 48 pt, der Pfeil in dieser Richtung wird #2F55F0, beim Loslassen federt sie in 0,25 s zurück und das iPhone tickt leicht. „Wischen“ und „Tippen = OK“ entfallen; für VoiceOver bleibt der Hinweis. Bei „Bewegung reduzieren“ leuchtet nur der Pfeil. Dunkel: Scheibe #7D9BFF, Schrift #0A0D16.
Abnahme: ein Ruhebild mit Scheibe in der Mitte und ein Bild mit nach rechts versetzter Scheibe und blauem Pfeil, kein Erklärtext.

**Schaltpult-D4 · 11-typenschild-ergebnis.** Über dem guten Ergebnis steht grau „Beispiel-Ergebnis – die Auswertung ist noch nicht eingerichtet.“ Das wirkt unfertig und trennt Foto und Antwort.
Lösung: Der Satz darf im ausgelieferten Zustand nie erscheinen. Im Beispielmodus nur „Beispiel“, 13 pt, #5A5F7D, rechts neben „LG OLED65C36LC · 2023“. „Geht“ rückt auf 24 pt unter das Foto.
Abnahme: direkt unter dem Foto steht „Geht“, kein Satz über die Einrichtung.

**Schaltpult-D5 · 53-gross-bezahlseite, 87-320-bezahlseite-gross.** Der Vorteilstext ist größer als „einmalig“ und läuft mitten in der Zeile in den Verlauf. Bei 320 pt sieht man vom Nutzen nur „So viele Fernseher, wie“.
Lösung: Vorteile auf höchstens 24 pt begrenzen und zwischen Titel und Preise setzen, kurz: „Alle Ihre Fernseher“, „Typenschilder ohne Grenze“. Bei 320 pt darf die zweite Preiskarte unter den Rand rollen, wenn sie mindestens 40 pt hervorschaut. Die Preiszeile über dem Knopf bleibt.
Abnahme: beide Vorteile ohne Rollen ganz lesbar, keine halbe Textzeile über dem Knopf.

### Prüfer 2
Gesehen: Blatt, Vergleichsblätter start-1 und start-2, 54 Einzelbilder (hell, dunkel, kleines iPhone 320, größte Schrift, Kamera, Fehlerzustände).

| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

- **Leicht/modern 9:** weißer Grund, drei klare Farben mit fester Bedeutung (Rosa = Sender, Gelb = Ton, Blau = Steuern), dunkel ebenso ruhig (90, 92).
- **Menschlich 9:** gezeichneter Fernseher mit Beinchen trägt Suche, Code, Kamera und Prüfung; kurze Sätze, keine Karte an Karte.
- **Eigenständig 9:** im Haus unverwechselbar; der Fernseher zeigt Sender, Ton und Pfeil als Antwort (01a, 35, 35a).
- **Klarheit 9:** Tasten sofort verständlich; bei Störung bleibt genau ein blauer Knopf (06, 84).
- **Handwerk 8:** normale Schrift sauber. Bei größter Schrift kippt die Rangfolge (86b, 58), Kaufbedingungen fehlen im sichtbaren Teil (87, 53), die Anleitung ist abgeschnitten (85c). Ein interner Satz steht im Ergebnis (11).

#### Aufgaben nach Wirkung (Maße in pt)
**Schaltpult-D1: Kaufbedingungen bei größter Schrift.** Bild 87-320-bezahlseite-gross, 53-gross-bezahlseite.
Stört: „Kein Abo“ und „Jederzeit kündbar“ fehlen, der erste Vorteil ist auf dem kleinen iPhone mitten im Satz abgeschnitten.
Lösung: Zusatz in die zweite Zeile der Preisfelder: „einmalig, kein Abo“ und „pro Jahr, kündbar“, 17 pt, #14172E. Titel auf 28 pt, Preis auf 26 pt begrenzen, Felder auf 320 je 72 hoch, Abstand 8. Die Zeile „19,99 € einmalig“ über dem Knopf auf 17 pt, Knopf 56 hoch. Vorteile auf 22 pt begrenzen, Haken 20 pt.
Abnahme: Auf 87 stehen beide Zusätze und der ganze erste Vorteil „So viele Fernseher, wie Sie haben“ ohne Ausblendung.

**Schaltpult-D2: Fehlende Erlaubnis, Anleitung sichtbar.** Bild 85c-320-suche-ohne-erlaubnis-gross.
Stört: Der Knopf steht vor der Erklärung, und der Text bricht genau vor dem Namen des Schalters ab.
Lösung: Ab den Bedienungshilfe-Größen Fernseherbild weglassen. Reihenfolge: Titel 28 pt, darunter linksbündig „In den Einstellungen ‚Lokales Netzwerk‘ einschalten.“ (24 pt, #14172E), dann Knopf „Einstellungen öffnen“ (24 pt, #2F55F0). Der Satz „Das iPhone lässt …“ entfällt hier. „Nochmal suchen“ und die anderen Wege folgen darunter.
Abnahme: „Lokales Netzwerk“ und der ganze Knopf sind ohne Schieben lesbar.

**Schaltpult-D3: Rangfolge im Profilfeld.** Bild 86b-320-ich-gross, 58-gross-ich.
Stört: Der Titel „Un téléviseur gratuit“ ist kleiner als die graue Zeile darunter; das Feld füllt auf 320 über die Hälfte des Bildschirms.
Lösung: Titel 26 pt halbfett, graue Zeile 20 pt #5A5F7D, Verweis 22 pt #2F55F0; alle drei wachsen gemeinsam bis zu diesen Obergrenzen. Innenabstand 16, Feld auf 320 höchstens 220 hoch.
Abnahme: Auf 86b ist der Titel sichtbar die größte Zeile, und „Langue“ mit Wert ist ganz zu sehen.

**Schaltpult-D4: Markenzeichen „Der Fernseher schreibt mit“.** Bild 13-tastatur, 57, 86, 86c.
Stört: Ausgerechnet beim Tippen und Wischen fehlt der Fernseher, das Zeichen der App. Stattdessen steht eine große, fast leere blaue Fläche da.
Lösung: Mitten ins Wischfeld den gezeichneten Fernseher setzen, 132 × 100 (auf 320: 88 × 67), Linie 2,5 pt #14172E, weißer Schirm. In Ruhe zeigt er das Zeichen aus Rosa, Blau und Gelb. Beim Tippen erscheint jeder Buchstabe sofort auf dem Schirm (22 pt halbfett, die letzten 8 Zeichen); beim Wischen füllt er sich blau #2F55F0 mit weißem Pfeil wie in Bild 35, beim Antippen mit „OK“. „Wischen“ und „Tippen = OK“ einzeilig als „Wischen, Tippen = OK“ (15 pt) darunter, auf 320 zweizeilig. Pfeile an die vier Ränder, 24 Abstand. Bei „Bewegung reduzieren“ ohne Übergang.
Abnahme: Neue Bilder „Tastatur, Suchwort Krimi“ und „Tastatur, Wisch nach links“ zeigen „Krimi“ bzw. den weißen Pfeil auf dem Fernseher im Feld.

**Schaltpult-D5: Ergebnis vom Typenschild.** Bild 11-typenschild-ergebnis, 31.
Stört: „Die Auswertung ist noch nicht eingerichtet“ ist ein Satz aus der Werkstatt und steht vor der Antwort.
Lösung: Im Beispiel nur „Beispiel“ zeigen, 15 pt #5A5F7D, rechts auf der Zeile von „Geht“. Bei echten Ergebnissen entfällt das Wort. „Geht“ rückt auf 24 unter das Foto.
Abnahme: Direkt unter dem Foto steht der Haken mit „Geht“; das Wort „eingerichtet“ kommt nirgends vor.

**Schaltpult-D6: Untere Tastenreihe auf dem kleinen iPhone.** Bild 86c-320-tastatur-gross, 86-320-tastatur.
Stört: Fünf Wörter stehen fast aneinander, mit ungleichen Abständen; größte Schrift wirkt dort kaum.
Lösung: Bei 320 Breite „Abspielen“ und „Pause“ zu einer Taste „Start/Pause“ nur als Zeichen zusammenlegen (Vorlesetext „Abspielen oder Pause“); wo der Fernseher zwei Befehle braucht, beide Zeichen ohne Wort zeigen. Alle Tasten gleich breit, Zeichen 24, Wörter 13 pt, bei größter Schrift 16 pt, mindestens 10 Abstand, Tippfläche mindestens 48 hoch.
Abnahme: Auf 86c sind die Spalten gleich breit, zwischen zwei Wörtern liegt sichtbar Luft, und die Wörter sind größer als auf 86.

### Prüfer 3
| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

- **Leicht/modern 9:** weißer Grund, drei klare Farbzonen, viel Luft; auch dunkel (90, 92, 97) geschlossen.
- **Menschlich 9:** gezeichneter Fernseher statt Symbolkästchen, kurze Sätze, keine Kartenstapel.
- **Eigenständig 9:** Rosa = Sender, Gelb = Ton, Blau = Steuern; der Fernseher spiegelt jede Taste (01, 35, 35a, 21). Keine andere App des Hauses sieht so aus.
- **Klarheit 8:** 11-typenschild-ergebnis sagt zugleich „Auswertung ist noch nicht eingerichtet“, „Geht“ und „Sicher“. In 01-pult-ard erklärt „Groß“ nicht, was sich öffnet.
- **Handwerk 8:** 55-gross-geraete: Fernsehbild klebt oben am Rand der blauen Karte, Haken und Punkte schweben neben dem Text.

Gesehen: 56 Einzelbilder (Einstieg, Suche, Koppeln, Pult, große Tasten, Apps, Geräte, Kauf, Kamera, Störungen; dunkel, klein, 320, größte Schrift), danach das Blatt. Bewegung nur anhand der Standbilder beurteilt.

#### Aufgaben nach Wirkung
**Schaltpult-D1 · 11-typenschild-ergebnis, 31-typenschild-ergebnis-offen**
Stört: Ein Beispiel wird als sicheres echtes Ergebnis ausgegeben; der Hinweis klingt nach unfertiger App.
Lösung: Im Beispielfall den grauen Satz streichen. Titel „Beispiel“ statt Haken + „Geht“ (gleiche Größe, #12162F), darunter „So sieht ein Ergebnis aus.“ (17 pt). „Sicher“ entfällt, die Zeile „Woran erkannt“ bleibt. Hauptknopf unverändert. Echte Ergebnisse bleiben wie heute.
Abnahme: Auf dem Beispielbild stehen weder „Geht“ noch „Sicher“ noch „nicht eingerichtet“.

**Schaltpult-D2 · 55-gross-geraete**
Stört: Fernsehbild nur etwa 9 pt unter der Kartenkante, in der starken Rundung; Text und Zeichen ohne gemeinsame Linie.
Lösung: Innenabstand der Karte oben und unten 20 pt, links 24 pt. Erste Zeile: Fernsehbild links, Haken und Punkte rechts auf dessen Mitte. Darunter Name, dann „LG · 2023“ in einer Zeile; die Modellnummer entfällt bei den größten Schriften (steht im Punkte-Menü). Zeile „Schlafzimmer“ gleich aufbauen.
Abnahme: Rundum mindestens 20 pt Luft, Haken neben dem Fernsehbild, je Gerät höchstens drei Zeilen.

**Schaltpult-D3 · 01-pult-ard, 20-pult-ruhe, 50-gross-pult, 81-320-pult, 90-dunkel-pult**
Stört: „Groß“ ist ein halber Begriff; wer große Tasten braucht, erkennt den Weg nicht.
Lösung: Beschriftung „Große Tasten“, wie der Titel des Ziels. Die drei Einträge unten überall als Symbol über Text (Symbol 22 pt, Text 15 pt, drei gleich breite Spalten); bei großer Schrift zweizeilig „Große / Tasten“.
Abnahme: Unten steht auf allen Größen „Große Tasten“, nichts gekürzt, alle drei Symbole auf einer Linie.

**Schaltpult-D4 · 14-ich, 58-gross-ich**
Stört: „Noch 3 von 3 Schildern gratis“ versteht niemand, der die Kamera noch nicht benutzt hat.
Lösung: Ersetzen durch „3 Typenschild-Fotos gratis“, nach Verbrauch „Noch 2 Typenschild-Fotos gratis“. Größe und Farbe bleiben.
Abnahme: Das Wort „Typenschild-Fotos“ steht in der blauen Karte, „3 von 3“ ist weg.

**Schaltpult-D5 · Markenzeichen: 03-apps, 03a-apps-geoeffnet, 01-pult-ard**
Stärke ausbauen: Der Fernseher als Spiegel ist das Markenzeichen; beim Öffnen einer App fehlt die sichtbare Verbindung zur Taste.
Lösung: Beim Antippen löst sich der App-Name aus seiner Taste, fliegt in 0,35 s in den Fernseher, dieser füllt sich von unten mit #2F55F0 (dunkel #7F9CFF). Zurück auf dem Pult zeigt der Fernseher den Namen noch 2 s. Bei „Bewegung reduzieren“ nur überblenden.
Abnahme: Halbbild zeigt „Netflix“ zwischen Taste und Fernseher, Fernseher halb blau gefüllt; Pultbild danach zeigt „Netflix“.


# Schaltpult (Zapuno) – Funktionsprüfung Runde 13, 27.12.
**Urteil: BESTANDEN. Kein schwerer, kein mittlerer Punkt offen. 2 kleine (X1, X2).** W1 und W3 sind behoben, W2 bis auf einen Rest bei sehr langsamen Fernsehern (X1).

**Stand:** Programmstand fde0d8a85; bis Kopf 5fa0e713a in Apps, Packages, proxy und scripts nichts geändert. Kern, Proxy, `project.yml`, `Recipe.swift` gleich wie 99480fd47. Geprüft: ganzer Unterschied am Quelltext, TN3179 im Wortlaut, Nachbau des Senderwechsels (`arbeit/Schaltpult/zap.py`), 7 Fotos. Nichts lief auf einem Gerät. Pfade ab `Apps/Schaltpult/Sources/`.
**Lauf 52002856783 selbst gelesen:** grün im ersten Anlauf, 218 Tests, 0 Fehler, 1 übersprungen. Prüfstand 1dca742a5: `Apps/Schaltpult`, `Packages` und `proxy` haben dieselben Git-Kennungen wie fde0d8a85. Kern-Tests liefen nicht mit (Kern unverändert). `check_strings.py`: „Übersetzungen OK“.

## Offen
- **X1 (klein) Rest von W2: Braucht ein Fernseher länger als etwa 2 s, bis er den neuen Sender nennt, steht ab dem nächsten ruhigen Druck wieder der Sender davor da.** Beleg: `TV/Store.swift:480-483`. Ist kein alter Name bekannt (Start nach über 30 s Pause, oder der vorige Druck blieb ohne Ergebnis), wird der zweimal gehörte Name als neuer gemerkt, obwohl es noch der alte sein kann.
  Ablauf (nachgerechnet, 2,2 s Verzögerung, ARD läuft, Name verfallen): Druck 1 merkt „ARD“, es läuft ZDF. Druck 2 nach 7 s zeigt „ARD → ZDF“ und sagt „ZDF“ an, es läuft 3sat. Berichtigt wird das nicht, jeder weitere Druck hängt ebenso nach. Dazu der Fall alte Fernbedienung (ARD gemerkt, RTL läuft) ab etwa 1,8 s: „ARD → RTL“ statt SAT.1. Bis 1,4 s stimmt alles. Klein: nur bei sehr langsamen Geräten, verschwindet nach 1,8 s, verstellt nichts.
  Lösung: Nur merken und zeigen, wenn in derselben Runde beide Namen gehört wurden oder der alte sicher bekannt ist (`guard let from else { named = nil; continue }`). Für den Fall alte Fernbedienung: vor dem Senden einmal fragen, oder bei weniger als zwei verschiedenen gehörten Namen erst nach der vierten Antwort zeigen. Test: Name unbekannt, vier Antworten „ARD“ ergibt `station == nil`.
- **X2 (klein, schon früher so) Nicht lesbares Schild heißt „Wahrscheinlich“ und kostet eine Gratis-Prüfung.** Beleg: `TV/Guide.swift:42` (`confidence < 0.35` oder „kein Fernseher“ ergibt `.unsure`), Wort in `Views/LabelScanView.swift:458`, Zählung `:73` (nur „other“ ist frei).
  Ablauf: Foto eines Schilds, auf dem der Dienst nichts lesen kann (Marke unbekannt, Modell leer, Sicherheit 0,1). Auf der Seite steht groß „Wahrscheinlich“, darunter „nicht lesbar“; eins von drei Gratis-Fotos ist weg. Ein Foto ohne Fernseher bekommt dasselbe Wort, kostet aber nichts. Klein, weil „nicht lesbar“ dabeisteht, der Hauptknopf zum besseren Foto führt und die Schärfeprüfung viele solche Fotos vorher abfängt. Das Wort behauptet trotzdem etwas, das die App nicht weiß.
  Lösung: Ohne Marke und Modell oder bei „other“ ein eigenes Urteil „Nicht erkannt“, und `countsAsScan` nur wahr, wenn `found != "other"` und Marke oder Modell gelesen ist.

## W1: Erlaubnis, gegen TN3179 geprüft
- Wortlaut: Ausgenommen sind DNS-Server und Proxy im eigenen Netz sowie Web-Ansichten. Fehlt die Erlaubnis, geht die Verbindung nach `waiting` und nennt `localNetworkDenied`. Genau das wertet die App aus (`LocalAccess.swift:168`), „abgelehnt“ erst nach 2 s am Stück.
- **Gemeinter Fernseher:** Prüfen, Pult, Verbinden und Adresse fragen seine Adresse und seinen Anschluss (Adresse von Hand: Anschluss 80). **Fernseher auf .1:** dazu sechs Nachbarn; er selbst beweist nichts.
- **Suche:** Ihre eigenen Leitungen schreiben mit; eine gesperrte wiegt mehr als jede offene. **Router oder DNS auf anderer Adresse** (z. B. .2 oder .5): Kommt er zufällig zuerst durch, endet die schnelle Erkennung mit „offen“, aber die nächste gesperrte Leitung nimmt den Beweis zurück, und der Hinweis steht am Ende da. Kein falscher Rat.
- **Wenige Geräte, Gastnetz:** iOS sperrt auch leere Adressen, die Ablehnung wird also erkannt. Ist sie erlaubt und antwortet niemand, steht nur „Vielleicht fehlt auch die Erlaubnis …“ da. In Ordnung.
- **Hinweis immer da?** Bei „Nichts gefunden“ ja, solange nichts bewiesen ist und WLAN besteht; bei selbst abgebrochener Suche nicht (angemessen). „Einstellungen öffnen“ führt zurück in eine neue Suche; Doppeltipp abgefangen. Auf 320 × 568 bei größter Schrift ist der Knopf halb ausgeblendet, der Satz ganz lesbar (85f).

## W2, W3 und Neues
- **Schnelles Zappen:** unter 2,5 s Abstand nie ein Name, nur „Sender vor“; der letzte wird gemerkt. Nachgerechnet mit 0,1 bis 3 s Verzögerung: beim schnellen Zappen selbst kein falscher Name.
- **LG:** Alte Schlüssel melden sich mit der alten Liste an und werden nicht nach dem Sender gefragt; neue behalten das Recht auch nach Neustart. Ein 401 auf die Sender-Frage schaltet nur diese ab, andere Fehler (etwa HDMI-Eingang) nicht. Entfernen löscht den Merker.
- **Typenschild ohne Dienst:** An beiden Wegen behoben (`LabelScanView.swift:55`, dazu fehlendes Beispiel über `notConfigured`): „Zurzeit nicht möglich“, nichts verschickt, nichts gezählt. Das Beispiel kommt nur auf Wunsch, ohne Urteil.
- **Mit Dienst:** Das Beispiel kann nie erscheinen (der Kern nimmt es nur ohne Adresse). Fehler, kein Netz, Zeitüberschreitung (75 s, ohne zweiten Versuch), leere oder kaputte Antwort: Fehlerseite mit „Noch einmal“, kostet nichts. Gezählt wird nach einer vollständigen Antwort; Ausnahme siehe X2.
- **Wischfläche:** Die Scheibe fängt keine Berührung ab, Tippen und Wischen liegen wie bisher einmal auf der ganzen Fläche; kein zweiter Weg zu OK. VoiceOver: ein Element, Doppeltipp ist OK, vier Pfeile als Aktionen, Hinweis erhalten.

## Verlorene Funktionen, alte Daten, Anzeigen
- Eigener Vergleich alt gegen neu: Umbenennen, Neu koppeln, Entfernen, Bezahlseite, untere Reihe, Tastenreihe, Farbtasten, Suche und alle Wege verdrahtet. Weg ist nur das Wort „Wischen“ in der Fläche; der Seitentitel sagt es. Modellnummer bei größter Schrift jetzt im Menü.
- Gespeicherte Geräte unverändert lesbar; neu nur der LG-Merker. Keine neue Anzeige hängt an einer laufenden Bewegung.

## Tests
- 202 → 218: 14 neue in `ErlaubnisTests`, je 1 in `FormUndFarbeTests` und `LoeschenTests`; einer durch einen strengeren ersetzt, keiner abgeschwächt. Die Senderwechsel-Tests schalten die 2,5-s-Regel aus, sie hat einen eigenen Test. Lücken: X1, X2. Welcher Test übersprungen wurde, zeigt das Protokoll nicht; möglich sind nur zwei (Schlüsselbund oder „Foto wird ausgewertet und gezählt“).

**Nur am Gerät:** Erlaubnis ablehnen mit gewöhnlichem Router, Sendernamen und ihre Verzögerung, LG mit altem Schlüssel, Wischen von der Scheibe aus, VoiceOver, echter Kauf. **Inhaber:** unverändert.

## Design Runde 13 (Mittel 9/9/9/9/8)

### Prüfer 1
Gesehen: Blatt und 49 Einzelbilder (hell, dunkel, kleines iPhone, 320 pt, größte Schrift, DE/FR/PL). Bewegung nur als Standbilder beurteilt.

| Note | Wert | Begründung |
|---|---|---|
| leicht/modern | 9 | Weißer Grund, drei klare Farben, ein Hauptknopf je Bild, viel Luft. |
| menschlich statt KI | 9 | Eigene Zeichnung, kurze Sätze, keine Symbolkästchen, keine Kartenstapel. |
| eigenständig | 9 | Der gezeichnete Fernseher antwortet auf Tasten; keine andere App des Hauses sieht so aus. |
| Klarheit | 9 | Bedienung sofort verständlich; auch Aus, Stumm und Keine Verbindung sind eindeutig. |
| Handwerk | 8 | Größte Schrift auf 320 pt: Knopftext mitten durchgeschnitten (85f), „Fernseher hinzufügen“ ohne lesbaren Text (55a), Pult unten gedrängt (81a). |

#### Aufgaben nach Wirkung

**Schaltpult-D1 · 85f-320-suche-nichts-hinweis-gross**
Stört: „Einstellungen öffnen“ verschwindet nach dem ersten Wort in der Ausblendung.
Lösung: Nur bei Bedienungshilfen-Schrift und Breite bis 320 pt: Titel höchstens 30 pt, Knopf und Textlink höchstens 24 pt, Knopfecken 28 pt. „Nochmal suchen“ dadurch einzeilig, 60 pt hoch. Abstände Titel–Text 8, Text–Knopf 16, Knopf–Hinweis 16 pt. Ausblendung unten höchstens 24 pt.
Abnahme: „Einstellungen öffnen“ steht ganz und voll blau #2F55F0 im Bild, der Hauptknopf ist einzeilig.

**Schaltpult-D2 · 55a-320-geraete-gross**
Stört: Vom Hinzufügen sieht man nur einen halben gestrichelten Fernseher; „Ich“ liegt fest darüber.
Lösung: In dieser Größe „Ich“ nicht unten festhalten, sondern als letzte Zeile mitrollen. Gerätezeile: Bild links (56 pt breit), Name und Marke rechts daneben, Marke höchstens 20 pt, Zeile höchstens 112 pt hoch. „Fernseher hinzufügen“ mindestens 64 pt hoch, Text zweizeilig erlaubt.
Abnahme: Zwei Geräte und „Fernseher hinzufügen“ samt Text sind ohne Rollen vollständig sichtbar.

**Schaltpult-D3 · 81a-320-pult-gross (auch 81, 81c)**
Stört: „Zurück“/„Start“ stoßen fast an „Apps“/„Tastatur“; vier Tasten wirken wie ein Block. „Stumm“ hat kaum Abstand zu den Säulen.
Lösung: Bei 320 pt Breite „Große Tasten“ einzeilig als „Groß“ (FR „Grand“), dadurch 16 pt gewonnen; zwischen den Eckbeschriftungen und der unteren Reihe 16 pt frei. Stumm 96 statt 110 pt breit, 52 pt hoch. Vorlesetext bleibt „Große Tasten“.
Abnahme: Untere Reihe einzeilig und als eigene Gruppe erkennbar; links und rechts von Stumm mindestens 10 pt Weiß.

**Schaltpult-D4 · 95a-dunkel-apps-geoeffnet (Markenzeichen)**
Stört: Im Dunkeln leuchtet der Fernseher bei ARD kräftig, bei Netflix bleibt er matt dunkelblau. Gerade nach dem Tippen fehlt die Antwort.
Lösung: Der Fernseher ist immer das hellste Element. App geöffnet: Fläche #7F9BFF, Schrift #0A0D18, Rahmen weiß. Beim Antippen wandert der Name in 0,35 s aus der Taste in den Fernseher, die Fläche füllt sich dabei von unten; bei „Bewegung reduzieren“ nur Farbwechsel. Dieselbe Antwort auf dem Pult und bei den Sendern unter „Große Tasten“.
Abnahme: 95a zeigt einen leuchtend blauen Fernseher mit dunklem „Netflix“; ein Halbzeit-Bild zeigt Namen und Füllung unterwegs.

**Schaltpult-D5 · 11-typenschild-ergebnis**
Stört: „Beispiel“ ist die größte Zeile, das Ergebnis die kleinere; darunter etwa 240 pt leer.
Lösung: „LG OLED65C36LC“ als Titel 32 pt fett, darunter „Baujahr 2023“ 17 pt #5B6080. „Beispiel“ als kleine Marke 13 pt auf #E2E8FF oben links im Foto. „So sieht ein Ergebnis aus.“ entfällt. „Woran erkannt“ beim Beispiel gleich aufgeklappt.
Abnahme: Das Modell ist die größte Schrift; zwischen Inhalt und Knopf bleiben höchstens 140 pt leer.

**Schaltpult-D6 · 10-code**
Stört: Sechs gleiche graue Felder, keines als Start erkennbar.
Lösung: Aktives Feld weiß mit 2 pt Rand #2F55F0 und blauem Strich, die übrigen #EEF1FA. Tastatur öffnet sofort. Jedes Zeichen erscheint gleichzeitig im Fernseher anstelle seines blauen Punkts.
Abnahme: Erstes Feld blau umrandet; ein Bild mit drei Zeichen zeigt dieselben drei im Fernseher.

### Prüfer 2
Gesehen: Blatt, 50 Einzelbilder (hell, dunkel, 320 pt, größte Schrift, DE/FR/PL/PT), zwei Vergleichsblätter.

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

- Leicht 9: weißer Grund, drei zarte Farben mit fester Bedeutung (Lachs = Sender, Gelb = Ton, Blau = Steuern), keine Schatten.
- Menschlich 9: der kleine Fernseher antwortet auf jede Taste (01a, 21, 22a, 35, 90b). Das ist eine Idee, kein Baukasten.
- Eigenständig 9: im Haus unverwechselbar; dieselbe Figur trägt Suche, Code, Kamera, Prüfung, Geräte.
- Klarheit 9: Pult sofort verständlich; „Aus“, „Keine Verbindung“ und „Nichts gefunden“ nennen immer den nächsten Schritt.
- Handwerk 8: Mängel nur bei 320 pt und größter Schrift, dort aber sichtbar: verdrehte Rangfolge in 55a, Text am Bildrand in 81, 81a, 81c, 82j, 86c, 86e, abgeschnittene Bezahlseite in 87.
- Kein Mangel, nur Beobachtung: Dunkel ist durchgehend sauber und gut lesbar.

#### Aufgaben (nach Wirkung)

**Schaltpult-D1 · 55a-320-geraete-gross** – Der Name „Wohnzimmer“ (ca. 25 pt) ist kleiner als die graue Zeile „LG · 2023“ (ca. 30 pt); „Fernseher hinzufügen“ ist bis auf den halben Rahmen verdeckt.
Lösung: Name 26 pt halbfett #14172F, Zusatz höchstens 20 pt #5A5F80. Fernseher-Zeichnung 52 pt breit links neben dem Namen, Haken und „…“ rechts; Zeile höchstens 104 pt hoch. „Ich“ 22 pt.
Abnahme: Name klar größer als Zusatz; beide Geräte und „Fernseher hinzufügen“ samt Text ohne Scrollen sichtbar.

**Schaltpult-D2 · 81, 81a, 81c, 82j (320-pult)** – „Große Tasten“ bricht um und endet etwa 4 pt über dem Bildrand; unten kleben „Zurück/Start“ und „Apps/Tastatur“ fast aneinander.
Lösung: nur bei 568 pt Höhe Sender- und Ton-Säule von 196 auf 180 pt kürzen, alles darunter rückt 16 pt hoch. Davon 8 pt unter die letzte Zeile, 8 pt zwischen die beiden Reihen. Zeilen des Umbruchs behalten.
Abnahme: mindestens 12 pt Luft unter „Tasten“/„touches“; Abstand zwischen den Reihen sichtbar größer als zwischen Symbol und Wort.

**Schaltpult-D3 · 87, 87a (320-bezahlseite-gross), 53** – Preis steht doppelt (Karte und Zeile über dem Knopf), dafür ist der zweite Vorteil im Verlauf abgeschnitten; Wiederherstellen, Bedingungen und Datenschutz sind nicht zu sehen.
Lösung: Zeile über dem Knopf entfällt, Knopf heißt „Für 19,99 € kaufen“ (bei Jahr „Für 4,99 € pro Jahr“), 24 pt, 60 pt hoch. Titel 30 pt. Karten zweizeilig: „19,99 € einmalig“ / „Kein Abo“, 76 pt hoch. Rechtliche Zeilen direkt nach den Vorteilen, vor dem grauen Gratis-Satz.
Abnahme: 87 zeigt beide Vorteile vollständig; der Preis steht im Knopf; „Wiederherstellen“ ist mindestens angeschnitten erkennbar.

**Schaltpult-D4 · 86c, 86e (320-tastatur-gross)** – Zweizeiliger Titel frisst ein Fünftel der Höhe, „Abspielen/Pause“ sitzt 8 pt über dem Rand in einer versetzten zweiten Reihe.
Lösung: Titel bei 320 pt höchstens 28 pt, einzeilig mit „Tastatur“ (gleiches Wort wie die Taste im Pult, in allen Sprachen). Gewonnene 50 pt: 16 pt unter die letzte Reihe, Rest an die Wischfläche.
Abnahme: Titel einzeilig, mindestens 20 pt Luft unter „Pause“.

**Schaltpult-D5 · 11-typenschild-ergebnis** – Größtes Wort ist „Beispiel“, das eigentliche Ergebnis steht erst als dritte Zeile (20 pt); darunter 240 pt leer.
Lösung: „LG OLED65C36LC“ als Titel 30 pt halbfett, darunter 17 pt #5A5F80 „Baujahr 2023 · Beispiel“. Der Satz „So sieht ein Ergebnis aus.“ entfällt.
Abnahme: Modellname ist das Größte auf dem Bild, „Beispiel“ bleibt lesbar.

**Schaltpult-D6 · 35-pult-pfeil, 90c · Markenzeichen** – Beim Pfeil zeigt der kleine Fernseher nur ein starres Zeichen auf blauer Fläche, schwächer als Senderwechsel (01a) und Ausgehen (22a).
Lösung: Der blaue Punkt des Zeichens (#2F55F0, dunkel #7D9BFF) läuft im weißen Bild in Pfeilrichtung bis 10 pt vor den Rand, zieht eine 4 pt dicke Spur und federt in 0,25 s zurück; Säulen in Lachs und Gelb treten auf 25 % zurück. „OK“: Punkt füllt kurz das ganze Bild. Bei „Bewegung reduzieren“ springt er ohne Spur.
Abnahme: Standbild bei halber Bewegung zeigt den Punkt links außerhalb der Mitte mit Spur; Bild bei „OK“ ist ganz blau.

### Prüfer 3
Gesehen: 55 Einzelbilder (Begrüßung, Suche, Kamera, Pult, Große Tasten, Apps, Geräte, Ich, Bezahlseite, Prüfung; dunkel, klein, 320, größte Schrift, PL/PT/FR) und das Blatt. Bewegung ist aus Standbildern nur als Zwischenstand beurteilbar.

| Leicht/modern | Menschlich statt KI | Eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 9 |

**Begründung**
- Leicht 9: weißer Grund, drei zarte Tastenflächen, ein kräftiges Blau. Kein Verlauf, keine Kartenstapel.
- Menschlich 9: der gezeichnete Fernseher erzählt jeden Zustand (01 ARD, 21 stumm, 35a Ton, 22c aus, 10 Code, 30a Kamerarahmen). Eine Idee, durchgehalten.
- Eigenständig 9: Lachs, Blau, Gelb als Sender, Steuerkreuz, Ton; keine andere App des Hauses sieht so aus. Für 10 bleibt die Idee in 03 ungenutzt.
- Klarheit 9: Pult in 2 Sekunden verstanden; bei Störung genau ein blauer Knopf „Prüfen“ (06).
- Handwerk 9: kein Überlappen, auch nicht auf 320 pt mit größter Schrift (81a, 82a, 83a). Dunkel gleichwertig. Rest sind Kleinigkeiten, siehe unten.

Kein Mangel, der eine Note unter 9 trägt. Die Aufgaben sind Feinschliff, keine Sperre.

**Aufgaben nach Wirkung**
1. **Schaltpult-D1 (Markenzeichen), 03-apps / 95-dunkel-apps.** Sechs gleiche Umrisskapseln, man muss jede lesen; der große Fernseher darüber zeigt nur das Zeichen.
   Lösung: Jede App wird ein kleiner Fernseher (Form wie 04-geraete: Umriss 2 pt #11152E, Füße), etwa 176 × 88 pt, zwei je Reihe, Name 19 pt halbfett mittig. Zuletzt geöffnet: Fläche #E1E8FF. Tippen füllt den Schirm blau #2F55F0 mit weißem Namen, danach zeigt der große Fernseher denselben Namen (wie 03a). Keine fremden Logos. Kapseln entfallen; dunkel: Umriss weiß.
   Abnahme: sechs kleine Fernseher mit Füßen, kein Name abgeschnitten, auch bei 320 pt.
2. **Schaltpult-D2, 53-gross-bezahlseite / 87-320-bezahlseite-gross.** Der ehrliche Satz „Gratis bleibt ein Fernseher …“ verschwindet in der Ausblendung, ebenso „(gratis: 3)“ auf 320.
   Lösung: bei großer Schrift Satz kürzen auf „Ein Fernseher bleibt gratis.“ (höchstens 22 pt, #11152E) und direkt unter den Titel setzen, vor die Preise; langer Satz bleibt weiter unten.
   Abnahme: der kurze Satz steht in 53 und 87 vollständig ohne Rollen.
3. **Schaltpult-D3, 85f-320-suche-nichts-hinweis-gross.** „Einstellungen öffnen“ ist mitten im Link abgeschnitten, die drei Auswege darunter sind unsichtbar.
   Lösung: bei großer Schrift Titel höchstens 32 pt, Knopf „Nochmal suchen“ höchstens 24 pt und einzeilig (60 pt hoch), Link höchstens 24 pt.
   Abnahme: Link ganz lesbar, die Zeile „Typenschild fotografieren“ ist mindestens angeschnitten zu sehen.
4. **Schaltpult-D4, 11-typenschild-ergebnis / 31.** „Beispiel“ ist mit rund 34 pt größer als das Ergebnis; das Wichtige steht erst an dritter Stelle.
   Lösung: Modell „LG OLED65C36LC“ als Titel 28 pt halbfett, darunter „2023“ 17 pt #5A5F82; „Beispiel“ als Zeile 15 pt #2F55F0 darüber. „So sieht ein Ergebnis aus.“ entfällt.
   Abnahme: das Modell ist der größte Text unter dem Foto, „Beispiel“ bleibt klar lesbar.
5. **Schaltpult-D5, 22c-pult-ausgeschaltet / 06-pult-aus.** Plus, Minus und „Ton“ stehen hier etwa 8 pt weiter rechts als im Betrieb (20), weil Zahl und Balken wegfallen; die Tasten springen beim Ausschalten.
   Lösung: Platz des Balkens immer freihalten, Tasten bleiben auf derselben Achse.
   Abnahme: 20 und 22c übereinandergelegt, Plus und Minus deckungsgleich.

Mehr Aufgaben sind nicht nötig; am Pult selbst (01, 20) nichts umbauen.


# Schaltpult (Zapuno) – Lauf 14, 27.12., Funktion
**Urteil: BESTANDEN. Kein schwerer, kein mittlerer Punkt offen. 3 kleine (Y1–Y3).** X2 ist behoben, X1 im gemeldeten Ablauf behoben, mit einem seltenen Rest (Y2) und einer Nebenwirkung (Y1).

**Stand:** ca524f3bb (lokal; der App-Zweig auf GitHub stand bei der Prüfung noch davor). Verglichen mit fde0d8a85: Kern, Proxy, `project.yml`, `Recipe.swift` unverändert. Geprüft am Quelltext, dazu ein Nachbau des Senderwechsels in Python (0,1 bis 3 s Verzögerung). Nichts lief auf einem Gerät. Pfade ab `Apps/Schaltpult/`.
**Lauf 52100202373 selbst gelesen:** grün, geprüfter Commit e9f004533, 226 Tests, 0 Fehler, 1 übersprungen. `Apps/Schaltpult` hat dort dieselbe Git-Kennung wie ca524f3bb (783c94afa). Abweichend sind nur vier Dateien für die Abläufe (Mac-Art, Zeitgrenze, App-Liste, Tastatur-Hinweise bei Fotos). Kern-Tests liefen nicht mit (Kern unverändert). `check_strings.py`: „Übersetzungen OK“.

| Punkt | Ergebnis | Beleg |
|---|---|---|
| X1 langsamer Fernseher, alter Sender unbekannt | bestanden | `Sources/TV/Store.swift:486`: ohne bekannten Vorgänger weder gezeigt noch gemerkt. Nachgerechnet mit 2 bis 3 s Verzögerung, Druck alle 5 s: vorher falsche Paare („ARD → ZDF“, es lief 3sat), jetzt keins. Test `testUnbekannterAlterSender` |
| X1 alte Fernbedienung (ARD gemerkt, RTL läuft) | bestanden bis rund 2 s | Ein einzelner Name zählt erst nach der vierten Antwort. Test `testLangsamNachDerAltenFernbedienung`. Darüber: Y2 |
| X2 unlesbares Schild | bestanden | `Sources/TV/Guide.swift:47-54` („Nicht erkannt“), `Sources/Views/LabelScanView.swift:73` (gezählt nur, wenn gelesen), `:418` (Satz „zählt nicht“). Tests `testUrteilNurWennGelesen`, `testUnlesbaresSchildKostetNichts`. Rest am Text: Y3 |
| Größte Schrift auf 320 pt | nur gerechnet, wartet auf Fotos | `Runde14MasseTests` und angepasste Maß-Tests, 8 Sprachen, 8 Bildschirmgrößen |

## Offen
- **Y1 (klein, neu durch die Lösung zu X1) Bei schnellen Fernsehern bleiben die Sendernamen beim gewöhnlichen Zappen aus.** Beleg: `Sources/TV/Store.swift:486` und `:493-495`; gefragt wird sonst nur beim Öffnen und bei der Rückkehr (`probe`).
  Ablauf (nachgerechnet): über 30 s fernsehen, der gemerkte Name ist verfallen. Dann alle 5 s „Sender vor“. Nennt der Fernseher den neuen Namen schon vor der ersten Nachfrage (unter etwa 0,5 s), hört die App in jeder Runde nur einen Namen. Das späte Nachsehen käme nach knapp 8 s, der nächste Druck bricht es ab. Es steht jedes Mal nur „Sender vor“; bis Lauf 13 kamen die Namen ab dem zweiten Druck. Dazu erscheint der Name bei bekanntem Vorgänger nach rund 2 s statt 1 s. Klein, weil nichts Falsches dasteht und das Umschalten geht.
  Lösung: Ist beim Druck kein Name bekannt, den laufenden Sender einmal vor dem Senden fragen (höchstens 0,3 s warten, sonst ohne Namen senden). Alternativ den Namen auffrischen, solange das Pult offen ist, bevor die 30 s um sind.
  Test: Name unbekannt, Fernseher antwortet sofort richtig, drei Drücke im Abstand von 5 s (Zeiten im Test verkürzt, `zapLate` länger als der Abstand): Beim dritten Druck stehen beide Namen da. Heute rot.
- **Y2 (klein, Rest von X1) Über etwa 2 s Verzögerung sind zwei seltene falsche Namen übrig.** Beleg: `Sources/TV/Store.swift:486-487`.
  a) ARD gemerkt, zweimal schnell gedrückt (es läuft 3sat), nach 4 s noch einmal. Bei 2,5 s Verzögerung hört die App in der schnellen Runde nur den Zwischensender und merkt ihn; der nächste Druck zeigt „ZDF → 3sat“, es läuft KiKA. b) ARD gemerkt, alte Fernbedienung auf RTL, Druck: „ARD → RTL“, es läuft SAT.1.
  Lösung: a) beim schnellen Durchschalten nur merken, wenn in dieser Runde zwei verschiedene Namen zu hören waren, sonst dem späten Nachsehen überlassen. b) löst die Frage vor dem Senden aus Y1 mit, wenn sie immer gestellt wird.
  Test: ARD bekannt, zwei schnelle Drücke, vier Antworten „ZDF“ ergibt `station == nil` bis zum späten Nachsehen.
- **Y3 (klein, neu) „Nicht erkannt“ und darunter „Woran erkannt“.** Beleg: `Sources/Views/LabelScanView.swift`, `folds`: Die Zeile hängt nur daran, ob Gründe da sind, und der Dienst soll immer 1 bis 3 liefern (`proxy/src/recipes/schaltpult.ts`, „reasons: 1-3“).
  Ablauf: unscharfes Schild, Sicherheit 0,2, ein Grund. Groß „Nicht erkannt“, darunter die Klappzeile „Woran erkannt“ mit einer Sicherheitsstufe. Auf dem neuen Foto 30n ist das nicht zu sehen, weil das Muster `Guide.LabelResult.blank` keine Gründe hat. Liest der Dienst Marke und Modell unter 0,35, sind sie jetzt nur noch in diesen Gründen zu ahnen.
  Lösung: Bei `.unread` Zeile weglassen, oder ohne Sicherheitsstufe als „Was zu sehen war“. Dem Muster `blank` einen Grund geben, damit Foto und Test den echten Fall zeigen.
  Test: Ergebnis mit Sicherheit 0,2 und einem Grund zeigt kein „Woran erkannt“.

## Wurden Tests abgeschwächt? Nein
- **`testUnlesbaresSchildKostetNichts`:** Rot in Lauf 52029872463 mit „0 is not greater than 0 – wirklich ausgewertet“: Der Dienst wurde nie gefragt. Das passt zur Erklärung des Bauers: Der Kern merkt sich Ergebnisse je Foto 14 Tage (`ResultCache.maxAge`), und ein Test davor nahm dasselbe Bild. ca524f3bb ändert nur diese Testdatei: je Test ein neues Foto. Alle Prüfungen blieben stehen, eine kam dazu (genau eine Anfrage; ein Lesefehler mit zweitem Versuch fiele auf). Zählte die App wieder wie in Lauf 13 (`found != "other"`), würde er rot: Das Muster ist ein „tv_label“, und gezählt wird sofort nach der Antwort.
- **Übrige Tests zum Typenschild:** nehmen auch ein neues Foto, Prüfungen gleich. Weg ist nur der Schlüssel `label.example.sub`, dessen Text es nicht mehr gibt.
- **218 → 226:** 8 neue. Zwei Maß-Tests sind umbenannt und auf den neuen Aufbau umgestellt (Preise, Geräteliste); sie prüfen mehr als vorher. Gelockert ist ein Wert: Preisfeld bei größter Schrift auf kleinem iPhone mindestens 76 statt 84 pt, weit über den nötigen 44.
- `testNichtsErfinden` setzt das späte Nachsehen auf 0,2 s. Das folgt der neuen Regel, verdeckt aber Y1.
- **Lücke im Protokoll:** Welcher Test übersprungen wurde, steht nicht darin (nur die letzten 120 Zeilen). Möglich sind drei: Schlüsselbund oder die beiden Foto-Tests, falls die Gratis-Fotos verbraucht wären. Letzteres ist unwahrscheinlich: frischer Simulator, und im roten Lauf lief `testUnlesbaresSchildKostetNichts` nachweislich. Bitte die übersprungenen Namen künftig ausgeben.

## Verlorene Funktionen
- Bezahlseite bei größter Schrift: Wiederherstellen, Bedingungen, Datenschutz, Preissatz und die Antwort des App Store sind alle noch da, nur umgestellt; der Knopf nennt Preis und beim Jahr den Zeitraum. Geräteliste: Haken, Menü, Hinzufügen, „Ich“ verdrahtet. Suche: beide Wege in die Einstellungen und „Nochmal suchen“ verdrahtet. Beispiel weiter als „Beispiel“ gekennzeichnet, ohne Urteil.
- Plus und Minus: Platz für den Pegel bleibt genau bei den Marken frei, deren Anbindung eine Lautstärke meldet (LG, Sony, Philips, Beispiel).
- Weg ist nur, was in Y1 steht. Gespeicherte Daten: kein neues Feld, nichts geändert.

**Wartet auf Fotos (Lauf 52104230709):** größte Schrift auf 320 pt (Suche samt „Einstellungen öffnen“, Geräte, Tippen und Wischen, Bezahlseite), „Nicht erkannt“ (30n), Beispiel mit Modell als größtem Text (11, 31), Plus und Minus an und aus (20, 22c), Luft unter der unteren Reihe.
**Nur am Gerät:** Verzögerung der Sendernamen, wovon Y1 und Y2 abhängen; Auswertung durch den echten Dienst; sonst unverändert wie Lauf 13.

## Lauf 14, 27.12., Design (drei blinde Prüfer, mittlerer Wert)

Alle drei Prüfer: leicht 9, menschlich 9, eigenständig 9, **Klarheit 8, Handwerk 8**. Ziel (überall 9) nicht erreicht. Einzelberichte mit Maßen: `ergebnis/Schaltpult-14-design.md`. Foto 03 war mitten im Einblenden aufgenommen und lag den Prüfern nicht vor; im nächsten Lauf neu aufnehmen.

**Auftrag Lauf 15: gebaut wird, was mindestens zwei Prüfer unabhängig nennen, dazu Y1–Y3:**
- E1 (A-D1, B-D1): Pause auf dem Pult erreichbar, sobald eine App läuft.
- E2 (A-D2, C-D1): „Stumm“ auch in „Große Tasten“, gleich groß wie „Ton einschalten“; der Raumname weicht.
- E3 (A-D5, B-D3, C-D4): Typenschild-Ergebnis sagt zuerst, ob der Fernseher zu Zapuno passt (nur wenn belegt, sonst „Noch nicht sicher“). „Nicht erkannt“ nennt Grund und nächsten Schritt: „Neues Foto machen“, „Marke selbst wählen“. Zusammen mit Y3 lösen.
- E4 (A-D6, B-D6): Knopf zum Ändern der Sender und Hinweistext nennen denselben Namen, auch beim Halten.
- E5 (A-D6, B-D4, C-D6): 320 pt und größte Schrift: mindestens 8 pt zwischen Tasten, 44-pt-Tippfelder, Luft unter dem Kaufknopf, Hinweis höchstens zwei Zeilen.
- E6 (B-D5, C-D5): Seite und Knopf heißen beide „Tastatur“.
- Dazu klein: „On / Off“ in Französisch und Spanisch übersetzen (B-D6).

**Nicht gebaut (je nur ein Prüfer):** „Aus“ zu „Ausschalten“, kürzere Tonleiste, „Pult“ überall „Fernbedienung“, Fundmoment mit einem Knopf, Wörter statt „i“ und Strichen.

# Schaltpult (Zapuno) – Lauf 15, 27.12., Funktion
**Urteil: NICHT BESTANDEN, ein mittlerer Punkt (Z1: „Passt nicht zu Zapuno“ ohne Beleg). Dazu 7 kleine (Z2–Z8).** Y1, Y2 und Y3 sind in den gemeldeten Abläufen behoben. E1, E2, E4, E5 und E6 wirken; E3 ist nur zur Hälfte erfüllt.

**Stand:** 318be945a, verglichen mit ca524f3bb. Kern, Proxy und `project.yml` unverändert. Geprüft am Quelltext, dazu ein Nachbau des Senderwechsels in Python (alt gegen neu; Fernseher nennt den neuen Sender nach 0,1 bis 4 s, Antwortzeit 0,05 / 0,2 / 0,5 s). Nichts lief auf einem Gerät. Pfade ab `Apps/Schaltpult/`.
**Lauf 52120149211 selbst gelesen:** grün, geprüfter Commit a3d613e43, 233 Tests, 0 Fehler, 1 übersprungen (Name steht wieder nicht im Protokoll). `Apps/Schaltpult` hat dort dieselbe Git-Kennung wie 318be945a (2456bb8e5). Abweichend sind nur vier Dateien für die Abläufe. Kern-Tests liefen nicht mit (Kern unverändert). `check_strings.py`: „Übersetzungen OK“.

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Y1 Namen beim gewöhnlichen Zappen | bestanden | `Sources/TV/Store.swift`, `askLeaving` und `follow`: fragt vor dem Senden. Nachgerechnet, Druck alle 5 s, kein Name gemerkt, Fernseher in 0,1 bis 0,5 s fertig: vorher nie ein Name, jetzt bei jedem Druck nach 1,2 bis 1,6 s. Test `testNamenBeimGewoehnlichenZappen`. Gilt nur, wenn er in 0,3 s antwortet; sonst bleibt es bei „Sender vor“ |
| Y2 a) schnelles Zappen | bestanden | `follow`, `isSure`: im schnellen Durchschalten zählt nur ein gehörter Wechsel. Zwei schnelle Drücke, nach 4 s noch einer: bis 3,5 s Verzögerung nichts Falsches. Test `testSchnellesZappenMerktKeinenZwischensender` |
| Y2 b) alte Fernbedienung | bestanden | Alte Fernbedienung 5 s vorher: bei bis zu 0,2 s Antwortzeit und 4 s Verzögerung kein falsches Paar (vorher ab 2,4 s). Test `testAlteFernbedienungUndSehrLangsam`. Neuer Rest bei sehr langsamen Geräten: Z4 |
| Y3 „Woran erkannt“ | bestanden | `Sources/Views/LabelScanView.swift`, `whyKey` und `folds`: „Was zu sehen war“, keine Sicherheitsstufe. Muster `blank` hat jetzt einen Grund. Test `testNichtErkanntSagtNichtWoran` |
| E1 Pause | bestanden, Rest Z3 | `Store.swift`, `pauseKey`; `Models.swift:62`; `Keymaps.swift`. Befehle: Samsung `KEY_PAUSE`/`KEY_PLAY`, LG `PAUSE`/`PLAY` getrennt; Roku `Play` und Google TV 85 schalten um, dort steht das Doppelzeichen. Test `testPauseSolangeEineAppLaeuft`. Sony und Philips können in Zapuno keine App starten: Pause dort nur auf der Seite „Tastatur“ |
| E1 „Ziffern“, „Info“ | weiter erreichbar | `Sources/Views/KeyboardView.swift`, `moved`: öffnet die Ziffern samt Farbtasten auf dem Pult, bei Roku sendet es „Info“. Kein Test drückt die Taste |
| E2 Stumm | bestanden, Rest Z5 | `Sources/Views/TafelView.swift`, `TafelMute`: gleicher Platz und gleiche Größe wie „Ton einschalten“. Raumname klein darüber, auf dem kleinen iPhone nur noch auf dem Pult. Test `testTonUndHinweiseAufDerTafel` |
| E3 Typenschild | **nicht bestanden** | „Passt“ verlangt System, Steuerung „likely“ und Sicherheit ab 0,6 (`Sources/TV/Guide.swift`, `verdict`). „Passt nicht“ steht auch ohne Beleg da: Z1. Weitere Reste Z2, Z6. „Nicht erkannt“ mit Grund, „Neues Foto“ und „Marke selbst wählen“ ist richtig verdrahtet |
| E4 gleicher Name | bestanden | `TafelEdit.word` liefert Taste und Hinweis; beim Halten bleibt das Wort, eine Linie läuft. Maß-Test in 8 Sprachen |
| E5 Abstände | gerechnet bestanden, wartet auf Fotos | 8 pt, 44-pt-Tippfelder, höchstens zwei Zeilen, 12 pt unter dem Kaufknopf: `testKaufknopfHaeltAbstand`, `testEinschaltSatzPasst`, Maß-Tests |
| E6 „Tastatur“ | bestanden | Seite und Knopf nehmen `key.keyboard` |
| „On / Off“ | bestanden | Französisch, Spanisch, Italienisch, Portugiesisch übersetzt. Neben langen Namen steht dort nur das Ein/Aus-Zeichen, VoiceOver nennt es ganz |

## Offen
- **Z1 (mittel) „Passt nicht zu Zapuno“ für Fernseher, die Zapuno steuert.** Beleg: `Sources/TV/Guide.swift:54` (`foreign` enthält `saphi` und `vidaa`), `proxy/src/recipes/schaltpult.ts` („Philips non-Android = saphi, Hisense = vidaa unless Android/Google is printed“).
  Ablauf Philips: Schild eines Philips ohne Android von etwa 2013. Der Dienst soll dafür „saphi“ melden. Ab 0,6 Sicherheit steht groß „Passt nicht zu Zapuno“, darunter „Diesen Fernseher kann Zapuno nicht über das WLAN steuern“, und es gibt nur „Fertig“ und „Neues Foto“, keine Suche. Genau solche Philips steuert `PhilipsClient` (Anschluss 1925, ohne Kopplung), und die App sagt selbst, erst „andere Philips ab etwa 2016“ gingen nicht (`guide.philips.2`).
  Ablauf Hisense: In den USA laufen A6H und U8H mit Google TV ([Rtings A6H](https://www.rtings.com/tv/reviews/hisense/a6h-a6-a65h), [U8H](https://www.rtings.com/tv/reviews/hisense/u8-u8h)). Steht das nicht auf dem Schild, soll der Dienst „vidaa“ melden: wieder „Passt nicht“.
  Bis Lauf 14 stand dort „Noch nicht“, auch ohne Suche; neu ist die feste Aussage. Mittel, weil sie falsch ist und vom Suchen abhält. Was der Dienst wirklich antwortet, ist ungeprüft.
  Lösung: „saphi“ heißt nur mit Baujahr ab 2016 „Passt nicht“, sonst „Noch nicht sicher“ mit Suche nach Philips. „vidaa“ heißt „Noch nicht sicher“ mit Suche ohne feste Marke. Der Auftrag „nur wenn belegt“ gilt für beide Richtungen.
  Test: Sicherheit 0,9 mit `saphi` und Jahr 2013 oder 0 ergibt `.unsure` und `searchBrand == .philips`; Jahr 2019 ergibt `.no`; `vidaa` ergibt `.unsure`. Heute rot. `LoeschenTests.swift:264` verlangt bisher das Gegenteil und muss mit.
- **Z2 (klein) „Passt zu Zapuno“ auch ohne lesbares Modell.** Beleg: `Guide.swift`, `verdict` prüft `model` nicht; `LoeschenTests` verlangt für „nur Marke“ sogar `.yes`.
  Ablauf: Die App rät, notfalls die alte Fernbedienung zu fotografieren. Darauf steht „LG“, aber kein Modell. Rät der Dienst „webos, likely, 0,8“, steht „Passt“ da, auch bei einem LG ohne Internet.
  Lösung: „Passt“ nur mit Modell vom Schild oder aus dem Menü (`found` nicht `remote`), sonst „Noch nicht sicher“ mit Suche. Test: `model = ""` und `found = "remote"` ergeben je `.unsure` mit `searchBrand == .lg`.
- **Z3 (klein, neu) „Pause“ bleibt, wenn die App verlassen ist, und verschwindet, obwohl sie läuft.** Beleg: `Store.swift`, `settle(after:)`: „Start“ fällt unter `default`, jede Ziffer beendet.
  a) App öffnen, „Start“ drücken, mit dem Ring zum Fernsehbild: „Pause“ liegt bis zu vier Stunden an der Stelle von „Ziffern“. Der Weg über „Tastatur“ bleibt. b) App öffnen, Profil-PIN mit den Ziffern eingeben: „Pause“ ist weg, obwohl der Film gleich läuft.
  Lösung: „Start“ beendet die laufende App. Ziffern beenden sie nur bei einem Lieblingssender (`tune`). Test: nach `launch` ergibt `.home` `pauseKey == nil`; `.digit1` lässt „Pause“ stehen, `tune` nicht.
- **Z4 (klein, neu) Sehr langsamer Fernseher, zügig weitergeschaltet: Name hinkt einen Sender nach.** Beleg: `Store.swift`, `follow`: `lags` erkennt das Nachhinken nur, wenn er noch den Sender vor dem letzten Druck nennt.
  Ablauf (nachgerechnet): 3 s Verzögerung, Druck alle 3 s. Ab dem dritten Druck steht „ZDF → 3sat“ da, es läuft KiKA. Lauf 14 zeigte hier nichts; dort begann der Fehler erst bei rund 4 s. Ebenso bei 2,7 s und Druck alle 2,6 s. Bei bis zu 2,4 s kein Fehler. Dazu: alte Fernbedienung 1 s vor dem Druck und 1,5 bis 3 s Verzögerung zeigt „ARD → RTL“, bei 1,5 s nach einer Sekunde berichtigt.
  Lösung: Wurde der neue Sender in der letzten Runde nicht sicher, gilt die Antwort vor dem Druck nicht als frisch, bis das späte Nachsehen einen Namen hat. Eine Runde mit nur einem Druck und schnellem Fernseher ist davon nicht betroffen, sonst käme Y1 zurück.
  Test: Fernseher, der jeden Wechsel erst nach dem nächsten Druck nennt, vier Drücke im Abstand knapp über `zapRush`: nie ein Paar im Fernseher.
- **Z5 (klein, neu) Kleines iPhone ohne Verbindung: Tipp auf „Ändern“ bleibt ohne Antwort.** Beleg: `TafelView.swift`, `TafelHead`: Bei `link != .ready` steht „Prüfen“ oder „Koppeln“ auf dem einzigen Platz des Hinweises. Bis Lauf 14 stand „2 s halten“ auf der Taste selbst.
  Lösung: Nach dem Antippen den Hinweis 4 s auch dort zeigen. Test: `askedHow` und `link == .silent` auf 320 × 568 ergibt den Hinweis (Auswahl dafür in eine prüfbare Funktion legen).
- **Z6 (klein, neu) „Die Marke ist nicht sicher zu lesen“, obwohl sie darüber steht.** Beleg: `LabelScanView.swift`, `meaning`: hängt nur an `brand == nil`. Ablauf: Panasonic, Sicherheit 0,9, System unbekannt. Groß „Panasonic TX-55…“, darunter dieser Satz; „Marke selbst wählen“ kennt Panasonic nicht.
  Lösung: Ist eine Marke gelesen, „Ob er passt, zeigt die Suche“ und Suche ohne feste Marke. Test: Panasonic ergibt nicht `label.fit.unsure.pick`.
- **Z7 (klein, neu) LG mit geschlossener Leitung: „Sender vor“ braucht länger als die versprochenen 0,3 s.** Beleg: `Sources/TV/TVSocket.swift`, `start(within: 2.5)` lässt sich nicht abbrechen; `withTimeout` wartet auf das Ende der Arbeit. Ablauf: LG mit der alten Fernbedienung ausgeschaltet, dann „Sender vor“: erst 2,5 s für die Frage, dann 2,5 s für die Taste, also rund 5 statt 2,5 s bis „Keine Verbindung“, in der ersten Hälfte ohne Warte-Anzeige.
  Lösung: Vor dem Umschalten nur fragen, wenn die Leitung schon offen ist. Test: LG mit geschlossener Leitung, deren Aufbau 1 s dauert: genau ein Aufbau je Druck.
- **Z8 (klein) `testTasteWartetNichtAufDenNamen` prüft unter 2 s, nicht 0,3 s**, und nur an einem Nachbau, der sich sofort abbrechen lässt. Darum fällt Z7 nicht auf. Lösung: der Test aus Z7.

## Wurden Tests abgeschwächt? Nein
- 226 → 233: 7 neue, keiner entfernt. Die Tests zum Senderwechsel bekamen eine Antwort mehr in die Liste, weil Zapuno jetzt einmal vorher fragt; die Erwartungen blieben gleich.
- Geänderte Werte folgen dem Umbau: Rand neben den Wörtern der Farbtasten 8 statt 10 pt (320 pt: 4 statt 6), dafür 8 statt 4 pt zwischen den Tasten; „Stumm“ 99 statt 107 pt breit. Neu geprüft sind 8 pt Abstand auf Pult und Tafel und der Satz in zwei statt drei Zeilen.
- Zwei Tests schreiben ein falsches Soll fest: `saphi`/`vidaa` immer `.no` (Z1), „nur Marke“ `.yes` (Z2).

## Verlorene Funktionen
- Der Hinweis „Kreis antippen und Sender eintragen“ fehlt auf dem kleinen iPhone. Die leeren Kreise sind weiter Tasten, VoiceOver nennt sie.
- „2 s halten“ auf der Taste: Z5. Sonst nichts gefunden: Ziffern, Farbtasten, Info, Quelle, Fehlertexte, Prüfen, Koppeln, Wiederherstellen und Bedingungen sind verdrahtet. Gespeicherte Daten: kein neues Feld.

**Wartet auf Fotos (Lauf 52125748985):** Pause auf Pult und Tastatur-Seite, auch 320 pt, größte Schrift und dunkel (34a, 34b, 84a, 84b, 13b, 86f, 86g, 92d); Stumm in „Große Tasten“ samt Raumname; die vier Ergebnisse zum Typenschild und die Markenwahl (30n bis 30t); Abstände auf 320 pt; Kaufknopf bei größter Schrift; Linie beim Halten; Foto 03. Hinweis: In `screenshots.txt` gibt es die Nummer 92d zweimal, mit verschiedenen Namen.
**Nur am Gerät:** wie schnell echte Fernseher den Sender nennen (Y1, Z4), ob die Pause in den einzelnen Apps wirkt, die Antworten des echten Dienstes (Z1, Z2).

# Schaltpult (Zapuno) – Lauf 16, 27.12., Funktion
**Urteil: NICHT BESTANDEN, ein mittlerer Punkt (A1: „Passt nicht zu Zapuno“ ohne Beleg, wenn die alte Fernbedienung fotografiert ist). Dazu 2 kleine (A2, A3).** Alle acht Abläufe Z1 bis Z8 sind so behoben, wie sie gemeldet waren. A1 ist kein neuer Fehler aus Lauf 16, sondern der Teil der Regel „nur mit Beleg“, der bei „Passt nicht“ noch fehlt.

**Stand:** 9ec2935df, verglichen mit 318be945a. Kern und Proxy seit ca524f3bb unverändert. Geprüft am Quelltext, dazu zwei eigene Nachbauten in Python: das Urteil zum Typenschild (alle 873.600 Kombinationen der möglichen Antworten, auch leere und unbekannte) und der Senderwechsel nach den Regeln von Lauf 14, 15 und 16. Nichts lief auf einem Gerät. Pfade ab `Apps/Schaltpult/`.
**Lauf 52128942113 selbst gelesen:** grün, geprüfter Commit 95e753e0d, 236 Tests, 0 Fehler, 1 übersprungen (der Name steht wieder nicht im Protokoll, nur dessen Ende ist erhalten). `Apps/Schaltpult` hat dort dieselbe Git-Kennung wie 9ec2935df (44033674b). Abweichend sind vier Dateien für die Abläufe. Kern-Tests liefen nicht mit. `check_strings.py`: „Übersetzungen OK“.

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Z1 Philips, Hisense | gemeldeter Ablauf bestanden, Regel nicht ganz: A1 | `Sources/TV/Guide.swift`, `isNewSaphi`, `guessed`, `verdict`. Philips ohne Android von 2013, ohne Jahr oder mit geratenem Jahr: „Noch nicht sicher“ mit Suche nach Philips. Ab 2016 nur mit Modellcode oder gedrucktem Datum „Passt nicht“. Hisense: „Noch nicht sicher“, Suche nach allem. Test `testUrteilNurWennGelesen` |
| Z2 „Passt“ nur mit Modell | bestanden, Rest A3 | `verdict`, `isKnown`. Im Nachbau kein einziges „Passt“ ohne Modell, von der Fernbedienung, ohne „likely“ oder unter 0,6. Derselbe Test |
| Z3 Pause | bestanden | `Sources/TV/Store.swift`, `settle(after:tuning:)`: „Start“ beendet, einzelne Ziffern nicht, Lieblingssender schon. Test `testPauseSolangeEineAppLaeuft` |
| Z4 Name hinkt nach | gemeldeter Ablauf bestanden, Rest A2 | `Sources/TV/StationTrail.swift`. Zahlen unten. Test `testLangsamerFernseherHinktNieEinenSenderNach` |
| Z5 Hinweis ohne Verbindung | bestanden, Bild wartet | `Sources/Views/TafelView.swift`, `takesPlace` und `hintInstead`: nach dem Antippen 4 s auch statt „Prüfen“ und „Koppeln“. Test `testHinweisAuchOhneVerbindung` prüft die Auswahl, nicht die Ansicht |
| Z6 widersprüchlicher Satz | bestanden | `searchesAll`, `LabelResultView.unsureKey`: Panasonic, TCL, Hisense ab 0,6 bekommen „Ob er passt, zeigt die Suche“ und den Suchknopf ohne feste Marke. Ohne lesbare Marke bleibt „Marke selbst wählen“ |
| Z7 LG mit geschlossener Leitung | bestanden | `askLeaving` fragt nur bei `isReady()`. Ist die Leitung tot, aber noch nicht als zu bemerkt, kostet die Frage höchstens das Anklopfen, das die Taste sonst selbst machte. Test `testFrageBautKeineLeitungAuf` |
| Z8 Test dazu | bestanden | Derselbe Test nimmt eine Leitung, die sich nicht abbrechen lässt, und verlangt genau einen Aufbau |

**Z4 in Zahlen** (je 20.000 Zufallsfolgen mit 8 Tasten, Abstand 0,4 bis 12 s, Verzögerung 0,1 bis 6 s, Antwortzeit 0,03 bis 0,4 s; gezählt sind Folgen mit einem falschen Paar oder falsch gemerkten Sender):

| Ablauf | Lauf 14 | Lauf 15 | Lauf 16 |
|---|---|---|---|
| nur „Sender vor“ | 9.606 | 9.834 | **0** |
| vor und zurück | 8.872 | 8.992 | **0** |
| vor und zurück, erster Sender unbekannt | 8.719 | 8.913 | **0** |
| Verzögerung schwankt um bis zu 1 s | 9.582 | 9.588 | 212 |
| dazwischen Lieblingssender | 7.985 | 8.807 | 3.941 |
| dazwischen eine andere Taste (OK) | 6.738 | 7.077 | 1.402 |
| dazwischen alte Fernbedienung | 8.824 | 7.550 | 3.844 |

Erkauft ist das nicht mit fehlenden Namen: Druck alle 3, 5 oder 10 s, Verzögerung bis 1,5 s, gleich viele richtige Paare wie Lauf 15; ab 2 s höchstens vereinzelt eines weniger.

## Offen
- **A1 (mittel) „Passt nicht zu Zapuno“ nach einem Foto der alten Fernbedienung, ohne Modell oder gegen die eigene Auskunft.** Beleg: `Sources/TV/Guide.swift`, `verdict`: Die Zeilen für `foreign` und `wifi_control == "unlikely"` stehen vor `isKnown`. Darunter sagt der Kommentar selbst, auf der alten Fernbedienung stehe nicht, welcher Fernseher es ist. Das gilt bisher nur für „Passt“.
  Ablauf: Die App rät selbst dazu („kommen Sie nicht dran, fotografieren Sie die alte Fernbedienung“, `label.tip`). Foto einer einfachen LG-Fernbedienung ohne Smart-Taste. Meldet der Dienst `remote`, `lg`, `none` (oder `netcast`, oder „unlikely“) mit 0,8, steht groß „Passt nicht zu Zapuno“, darunter „Diesen Fernseher kann Zapuno nicht über das WLAN steuern“, und es gibt keine Suche. Dieselbe Fernbedienung gibt es aber für verschiedene Reihen: Die [Anleitung eines Nachbaus der AKB75375608](https://manuals.plus/asin/B07T887QL4.pdf) nennt LK- und UK-Geräte.
  Ebenso falsch ohne Beleg: Marke ohne Modell mit `none`; steuerbares System mit „unlikely“ (z. B. `tizen`); `none` mit „likely“. Bei solchen Widersprüchen steht heute immer „Passt nicht“.
  Mittel, weil die Folge dieselbe ist wie bei Z1: eine falsche feste Aussage, die vom Suchen abhält. Anders als bei Z1 schreibt keine Regel des Dienstes diese Antwort vor; wie oft sie kommt, ist ungeprüft.
  Lösung: „Passt nicht“ nur mit Modell vom Schild oder aus dem Menü (`isKnown`) und ohne Widerspruch zwischen System und Steuerung, sonst „Noch nicht sicher“. Dazu `searchBrand` anpassen: Es schließt `netcast`, `fire_tv` und `none` immer aus, dann fehlte die Suche. Im unsicheren Fall nach der gelesenen Marke suchen, sonst nach allem.
  Test: `found = "remote"` mit `none`, `netcast` und „unlikely“ ergibt `.unsure` und eine Suche; ebenso `model = ""` mit `none`, `tizen` mit „unlikely“ und `none` mit „likely“. Schild mit Modell und `netcast` bleibt `.no`. Heute rot. Achtung: `LoeschenTests` verlangt für das Muster `webos` mit „unlikely“ noch `.no`; das ist genau so ein Widerspruch und muss mit.
- **A2 (klein, Rest von Z4, schon in Lauf 14 und 15) Langsamer Fernseher: falscher Name nach Lieblingssender, Ziffern oder OK.** Beleg: `Sources/TV/Store.swift`, `loseStation`: Jede andere Taste setzt `StationTrail()` ganz zurück. Dass eben umgeschaltet wurde und der Fernseher es noch nicht nennt, ist damit vergessen.
  Ablauf (nachgerechnet): ARD läuft, Lieblingssender KiKA, 1 s später „Sender vor“. Ab 1,1 s Verzögerung steht „ARD → KiKA“ da, es läuft schon der nächste. Bis 1,5 s wird es nach einer Sekunde berichtigt, von 1,8 bis 2,5 s bleibt es stehen. Allgemein: falsch, sobald die Verzögerung länger ist als der Abstand. Ebenso „Sender vor“, OK, nach 3 s wieder „Sender vor“, ab 3 s Verzögerung. Zurück und wieder in die App (`pause`) vergisst ebenso.
  Klein, weil nur bei langsamen Geräten und zügigem Weiterschalten, und das Umschalten selbst stimmt.
  Lösung: Andere Tasten nicht vergessen lassen, sondern als offenen Druck in die Regel geben (offenes Fenster verlängern, gemerkten Namen löschen). Nur ein anderer Fernseher setzt ganz zurück. Nachgerechnet: falsche Paare bei Lieblingssendern 4.373 → 0, bei OK 1.225 → 0. Preis: In diesen gemischten Folgen, wo Lieblingssender oder OK dazwischenkommen, erscheinen rund halb so viele richtige Paare; reines Zappen ist nicht betroffen.
  Test: `zappen` in `ErlaubnisTests` um Lieblingssender und OK in den Zufallsfolgen erweitern. Heute rot.
- **A3 (klein) „Passt zu Zapuno“ bei Samsung von vor 2016.** Beleg: `Guide.swift`, `verdict` beachtet das Jahr bei `tizen` nicht; `SamsungClient` spricht nur Anschluss 8002.
  Ablauf: Schild eines Samsung von 2015 (J-Reihe). Meldet der Dienst `tizen`, „likely“, 2015, steht „Passt“ und darunter „Baujahr 2015“. Geräte der Reihen H und J sprechen ein anderes, verschlüsseltes Verfahren ([Zusatz für Home Assistant](https://github.com/sermayoral/ha-samsungtv-encrypted), [samsungctl](https://github.com/Ape/samsungctl/issues/22)). Klein, weil der Dienst `tizen` laut Vorgabe erst ab 2016 nennen soll. Am Gerät ungeprüft.
  Lösung: `tizen` mit bekanntem Jahr vor 2016 heißt „Noch nicht sicher“ mit Suche nach Samsung. Test: Jahr 2015 ergibt `.unsure`, 2016 und 0 ergeben `.yes`.

**Kein Mangel, nur benannt:** Schaltet jemand mit der alten Fernbedienung um und drückt in Zapuno, bevor der Fernseher das nennt (1 s später, Verzögerung 1,1 bis 2,5 s), steht weiter „ARD → RTL“ da. Zapuno kann den fremden Druck nicht wissen. Gegenüber Lauf 14 viel seltener, gegenüber Lauf 15 gleich.

## Wurden Tests abgeschwächt? Nein
- 233 → 236: 3 neue, keiner entfernt.
- **`LoeschenTests.swift` (bisher Zeile 264): zu Recht berichtigt.** `saphi` und `vidaa` stehen nicht mehr in der Liste „immer Passt nicht“, weil der Dienst sie nur aus der Marke schließt. Dafür sind Philips 2013, 2015, ohne Jahr, geraten, 2016 und 2019 sowie Hisense einzeln geprüft: strenger als vorher. Ebenso richtig: „nur Marke“ ist jetzt `.unsure`. Offen bleibt dort nur die Erwartung zu „unlikely“ (A1).
- `testPauseSolangeEineAppLaeuft` prüft mehr (Start, PIN, Lieblingssender). Die Zufallsfolgen im neuen Sendertest haben nur „Sender vor“ und höchstens 5 s Verzögerung; darum fällt A2 nicht auf.

## Verlorene Funktionen
Keine gefunden. „Prüfen“ und „Koppeln“ weichen auf dem kleinen iPhone nur für 4 s nach dem Antippen. Ziffern lassen „Pause“ jetzt stehen, auch wenn jemand die App mit der alten Fernbedienung verlassen hat; „Ziffern“ bleibt über „Tastatur“ erreichbar. Gespeicherte Daten: kein neues Feld. Die doppelte Fotonummer 92d ist behoben (92e).

**Wartet auf Fotos (Lauf 52134543583):** Hinweis auf dem kleinen iPhone ohne Verbindung (84c); Pause dunkel (92e); die vier Ergebnisse zum Typenschild. Für „Noch nicht sicher“ bei sicher gelesener Marke (Panasonic, Hisense) gibt es kein Foto: Das Muster `unsure` hat Sicherheit 0,5 und kein Modell.
**Nur am Gerät:** Verzögerung echter Fernseher (A2), Antworten des echten Dienstes (A1, A3), Zeit bis „Keine Verbindung“ beim LG (Z7).

# Schaltpult (Zapuno) – Lauf 17, 27.12., Funktion
**Urteil: BESTANDEN am Quelltext, unter Vorbehalt eines grünen Prüflaufs.** Kein schwerer oder mittlerer Mangel gefunden. A1 bis A3 sind behoben, wie gemeldet. Neu notiert: 4 kleine Punkte (B1 bis B4). Beide roten Tests sind nach meiner Prüfung Schwächen der Tests; beim Senderwechsel nachgestellt, beim Samsung nur hergeleitet.

**Stand:** ab7f2fd91, verglichen mit 9ec2935df. Kern und Proxy unverändert. Geprüft am Quelltext, dazu eigene Rechnungen mit dem echten Swift-Code aus `Guide.swift` und `StationTrail.swift` (Linux, nur Regeln, keine Oberfläche). Nichts lief auf einem Gerät. Pfade ab `Apps/Schaltpult/`.
**Läufe selbst gelesen:** 52159835765 und 52165327803, beide rot, je 237 Tests, 1 Fehler, 1 übersprungen. Ihr Ordner `Apps/Schaltpult` hat dieselbe Git-Kennung wie 25f694bf9 bzw. 811916604. ab7f2fd91 ändert gegenüber dem zweiten nur `Tests/ErlaubnisTests.swift`, ist aber selbst noch nicht grün belegt. Kern-Tests liefen nicht mit. `check_strings.py`: „Übersetzungen OK“.

## Die zwei roten Tests
- **`testZeigtGemeldeteSender`: Schwäche des Tests, nachgestellt.** Rot war Zeile 531, der zweite Druck. Mit der echten Regel: Ist beim zweiten Druck keine Nachfrage vom ersten mehr unterwegs, kommt „ZDF → ARD“. Verbraucht eine solche Nachfrage „ZDF“ aus der festen Liste, hört Zapuno vor dem Druck schon „ARD“ und zeigt kein Paar. Ein echter Fernseher nennt vor dem Druck immer den laufenden Sender. Der neue Test besteht in beiden Fällen, die Erwartung ist gleich geblieben. Die App schützt den Übergang: Tasten und Fragen laufen in einer Schlange (`Store.swift`, `askStation`), und `follow` bricht die alte Nachfrage ab.
- **`testSamsungSchweigtErstNurLangsam`: sehr wahrscheinlich Schwäche des Tests, nicht nachgestellt.** Gemeldet war `[timeout, notReachable]` statt `[timeout, needsPairing]`, Dauer 16,8 s. Einmal 6 s Schweigen und zwei Aufbauten zu höchstens 2,5 s ergeben höchstens 11 s, zweimal Schweigen höchstens 17 s ohne Stocken. Die Dauer passt also zu einem stockenden Mac, beweist ihn aber nicht. Der Weg in der App ist gegenüber dem grünen Lauf 16 gleich; `SamsungClient` nimmt die Leitung nur von außen an.
  **Echter Fehler mit demselben Bild?** Gesucht: Legt ein Samsung während des Wartens selbst auf, meldet `TVSocket.fail` `notReachable`, und `connect` zählt das nicht als Schweigen. Dann stünde „Keine Verbindung“ statt „Koppeln“. Das war vorher schon so. Ob ein Samsung das ohne vorherige Absage tut, ist unbelegt; nur am Gerät prüfbar, kein Mangel. Ein bloß zu langsamer Aufbau heilt sich: Das nächste Schweigen führt zu „Koppeln“.
  Preis der Änderung: Schweigen über eine echte Leitung ist bei Samsung nicht mehr geprüft. Die Frist beim Aufbau prüft weiter `testOhneHandschlagIstNachVierSekundenSchluss` (`WirkungTests.swift`).

## Offene Punkte aus Lauf 16
| Punkt | Ergebnis | Beleg |
|---|---|---|
| A1 „Passt nicht“ ohne Beleg | bestanden | `Sources/TV/Guide.swift`, `verdict`, `isKnown`, `isAtOdds`, `searchBrand`. 2.419.200 Kombinationen: kein „Passt“ oder „Passt nicht“ ohne Modell, von der Fernbedienung oder unter 0,6; kein „Passt nicht“ bei einem System, das Zapuno steuert, oder bei `none` mit „likely“; bei lesbarer Marke ab 0,6 fehlt die Suche nie. Test `testUrteilNurWennGelesen` |
| A2 falscher Sendername | bestanden, Preis siehe B1 | `Sources/TV/StationTrail.swift`, `disturbed`, `paused`, `opened`. Zahlen unten. Test `testLangsamerFernseherHinktNieEinenSenderNach` |
| A3 Samsung vor 2016 | bestanden | `verdict`: `tizen` mit Jahr 1 bis 2015 ist nie „Passt“, die Suche nach Samsung bleibt. Ohne Jahr weiter „Passt“, wie in Lauf 16 verlangt |
| Datei-Zeitstempel | bestanden | `Resources/PrivacyInfo.xcprivacy`: C617.1, Datei lesbar. Grund zutreffend: `ResultCache.swift` im Kern liest das Dateidatum im eigenen Ordner. Test `testDatenblattNenntDateiZeitstempel` |

**A2 in Zahlen** (je 20.000 Zufallsfolgen, 8 Schritte, Verzögerung 0,1 bis 6 s, eigener Ablauf): richtige Paare / Folgen mit falschem oder falsch gemerktem Namen.

| Ablauf | Lauf 16 | Lauf 17 |
|---|---|---|
| nur „Sender vor“ | 15.445 / 0 | 15.445 / 0 |
| mit Lieblingssendern | 12.458 / 5.619 | 7.087 / **0** |
| mit OK | 12.606 / 1.802 | 7.930 / **0** |
| mit Pause | 12.886 / 11.375 | 12.711 / 2 |
| alles gemischt | 10.530 / 8.423 | 6.496 / 1 |
| alles gemischt, Verzögerung schwankt um bis zu 1 s | 10.372 / 8.660 | 6.473 / 154 |
| dazwischen alte Fernbedienung | 12.305 / 3.715 | 12.305 / 3.715 |
| alles gemischt, flotter Fernseher (bis 1 s) | 42.644 / 970 | 26.607 / **0** |

Die einzelnen Fälle bei Pause liegen am Rand der angenommenen 6 s. „Nie falsch“ gilt also nicht bei schwankender Verzögerung und nicht bei der alten Fernbedienung; beides ist bekannt und nicht schlechter als vorher.

## Offen (alle klein)
- **B1 (klein, neu in Lauf 17) Nach Menütasten fehlen beim Zappen die Sendernamen, solange zügig weitergeschaltet wird.** Der Bauer nennt nur „kurz nach einem Lieblingssender oder OK“; es kann länger dauern.
  Beleg: `StationTrail.disturbed` verlängert das offene Fenster ab der ersten Taste, auch wenn sie Minuten zurückliegt; `hears` verlangt dann ebenso lange denselben Namen.
  Ablauf (mit dem echten Code gerechnet, flotter Fernseher, 0,3 und 1 s): 7 s im Menü mit Pfeilen, 2 s später zehnmal „Sender vor“ alle 4 oder 5 s: kein einziges Namenspaar, in Lauf 16 zehn von zehn. Ebenso OK, eine Minute später noch einmal OK, dann zappen. Nach gut 6 s ohne Taste kommen die Namen wieder; bei 7 s Abstand fehlt nur der erste.
  **Verlorene Funktion?** Teilweise: Das Umschalten geht, „Sender vor“ stimmt, falsch ist nichts. Es fehlt eine Anzeige, die vorher da war, bei gewöhnlicher Bedienung. Wie Y1 klein.
  Lösung: In `disturbed` ein Fenster schließen, dessen letzte Taste mindestens 6 s her ist. Nachgerechnet: hilft im zweiten Ablauf ab dem zweiten Druck, ohne mehr falsche Paare (falsch gemerkte Namen bei schwankender Verzögerung 156 statt 154 Folgen). Für das Menü zusätzlich, ungeprüft: Pfeiltasten nicht mitzählen oder sich merken, wie schnell dieser Fernseher antwortet.
  Test: OK bei 0 s und 58 s, ab 60 s alle 4 s „Sender vor“, Verzug 0,3 s: mindestens 9 Paare. Heute 0. Dazu die Mindestzahl im gemischten Zufallstest (200 bei 3.000 Folgen) deutlich anheben; sie bemerkt so einen Verlust nicht.
- **B2 (klein, schon vorher da) „Passt zu Zapuno“ bei manchen LG von 2014 und 2015.** Beleg: Das Rezept (`proxy/src/recipes/schaltpult.ts`) schreibt „LG 2014+ = webos“ vor, `verdict` prüft das Jahr bei `webos` nicht. Es gab aber auch danach LG mit NetCast: LG führt [NetCast 4.5 für 2014](https://webostv.developer.lge.com/more/netcast/platform-specifications), der [42LF5800 von 2015](https://www.displaydb.com/tv/lg-42lf5800) ist damit gelistet (beides nur im Suchergebnis gelesen, die Seiten waren nicht erreichbar). Solche Geräte steuert Zapuno nicht.
  Ablauf: Schild eines 42LF5800, Antwort `webos`, „likely“, 2015: „Passt“, die Suche findet ihn dann nicht. Klein wie A3.
  Lösung: `webos` mit bekanntem Jahr bis 2015 heißt „Noch nicht sicher“ mit Suche nach LG. Test: 2012, 2014, 2015 ergibt `.unsure`, 2016 und 0 `.yes`.
- **B3 (klein, schon vorher da) Zwei Widersprüche führen noch zu einer festen Aussage.** Beleg: `isAtOdds` vergleicht nur System und Steuerung. LG mit `netcast` und Baujahr 2019 ergibt „Passt nicht“ ohne Suche, Samsung mit `webos` ergibt „Passt“ mit der Überschrift „LG QE55Q80B“ und Suche nach LG. Ebenso `none` mit „maybe“: „Passt nicht“. Klein, weil der Dienst dafür gegen seine eigene Vorgabe antworten müsste; wie oft, ist ungeprüft.
  Lösung: `isAtOdds` ergänzen: `netcast` ab 2016; Marke Samsung, LG, Sony oder Philips mit dem System einer anderen; `none` mit „maybe“. Test: je ein Fall ergibt `.unsure`. Achtung: Der heutige Test verlangt bei `none` mit „maybe“ noch `.no`.
- **B4 (klein, schon vorher da) Unter dem Urteil steht nicht die gelesene Marke, sondern der Name des Steuerwegs.** Beleg: `brandName` nimmt zuerst `tvBrand?.name`. TCL mit Google TV heißt „Google TV / Android TV 55C735“, Philips ebenso, Hisense mit Roku „Roku 55R6“.
  Lösung: die gelesene Marke zeigen, den Steuerweg nur für die Suche nehmen. Test: TCL mit `google_tv` ergibt „TCL“, `searchBrand` bleibt `.androidTV`.

## Neue Fehler und verlorene Funktionen
Außer B1 keine gefunden.
- **Koppeln, Wiederverbinden:** `SamsungClient` nutzt in der App dieselbe Leitung wie bisher (`TVSocket`), nur über das Protokoll `TVLine`; gleiche Fristen, Schlüssel und Wiederholung. Bestanden am Quelltext.
- **WLAN-Wechsel, Erlaubnis für das lokale Netz, Google TV:** `Connector.swift`, `Discovery.swift`, `LocalAccess.swift`, `AndroidTV.swift` unverändert.
- **Tasten ohne Verbindung:** unverändert; eine fehlgeschlagene Taste ändert den gemerkten Sender nicht. Ein anderer Fernseher setzt die Senderregel ganz zurück (`Store.swift`, `forget`).
- **8 Sprachen:** keine Texte geändert. Die Sätze zum Urteil passen auch zu den Fällen, die jetzt „Noch nicht sicher“ heißen.
- **Foto unter der Antwort** auf dem kleinen iPhone mit großer Schrift: Auswahl richtig, Bild wartet.
- **Fotolauf (`scripts/screenshots.sh`):** Am Ende genügen jetzt zwei statt vier gleiche Bilder, um ohne Warnung als ruhig zu gelten. Fotos mitten in einer Bewegung fallen damit seltener auf; beim Ansehen darauf achten.

## Wurden Tests abgeschwächt? Nein, einer prüft enger
- 236 → 237: einer neu, keiner entfernt.
- **`LoeschenTests`, `webos` mit „unlikely“ jetzt `.unsure` statt `.no`: richtig.** Genau das verlangte A1; der Fall ist ein Widerspruch. Dafür prüft der Test jetzt `unknown` mit „unlikely“ als `.no` und viele Fälle mehr.
- **`LoeschenTests`, unsicheres `netcast`, `fire_tv`, `none`: jetzt Suche nach LG statt keiner: richtig.** Bei „Noch nicht sicher“ fehlte sonst der nächste Schritt. Dass beim belegten „Passt nicht“ keine Suche kommt, prüft der Test weiter.
- `testZeigtGemeldeteSender`, `testSchnellesZappen`: Erwartungen gleich, der nachgebaute Fernseher verhält sich echter.
- `testSamsungSchweigtErstNurLangsam`: Erwartung gleich, aber ohne echte Leitung (siehe oben).

**Wartet auf Fotos:** 30s, 30t (Urteil auf kleinem iPhone mit größter Schrift), 30u (Marke gelesen, noch nicht sicher), 84c (Hinweis ohne Verbindung), 92e (Pause dunkel), 30o bis 30q.
**Nur am Gerät:** Verzögerung echter Fernseher, Antworten des echten Dienstes (B2, B3), Samsung mit ungültigem Schlüssel, Koppeln und Erlaubnis-Fenster von iOS.

# Schaltpult (Zapuno) – 28.12., Funktion nach Lauf 18
**Urteil: BESTANDEN am Quelltext, gilt erst mit grünem Prüflauf.** Kein schwerer oder mittlerer Mangel gefunden. B1 bis B4 sind behoben, wie gemeldet. Neu notiert: 5 kleine Punkte (C1 bis C5).

**Stand:** 0409dc0a5537efa234742caa30941dc364199080, verglichen mit 5a82654d4 (nur die Änderungen). Kern und Proxy unverändert. Pfade ab `Apps/Schaltpult/`.
**Belegt durch:** Lesen des Quelltexts; `Guide.swift` und `StationTrail.swift` unter Linux übersetzt und alt gegen neu gerechnet; Platz auf der Tastatur-Seite in Python nachgerechnet (Ersatzschrift, Tastaturhöhen 260 und 336 pt wie im Test des Bauers, nicht gemessen). Nichts lief auf einem Gerät oder im Simulator. `check_strings.py`: „Übersetzungen OK“.
**Prüflauf 52199433305** (Prüfzweig 31da6f53b; weicht vom App-Zweig nur in CI-Dateien und Foto-Skript ab): Übersetzungen und Proxy grün, der App-Bau wartet am 28.12. um 01:38 UTC noch auf einen Mac. **Bau und Tests sind also nicht belegt.**
**Geänderte Ansichten gelesen:** keinen Typ- oder Übersetzungsfehler gefunden. Das ersetzt den Bau nicht.

## Gemeldete Punkte
| Punkt | Ergebnis | Beleg |
|---|---|---|
| B1 Sendernamen nach Menütasten | bestanden, Rest siehe C2 | `StationTrail.swift`, `disturbed`, `moved`. Zweimal OK im Abstand von 58 s, dann zehnmal alle 4 s: 9 Paare statt 0. 7 s Pfeile, dann zehnmal: 10 statt 0. Test `testLangsamerFernseherHinktNieEinenSenderNach` |
| B2 LG bis 2015 | bestanden | `Guide.swift`, `verdict`. 506.880 Kombinationen: `webos` mit Jahr 1 bis 2015 ist nie „Passt“ |
| B3 Widersprüche | bestanden | `isAtOdds`, `isForeignSystem`. In denselben Kombinationen: nie eine feste Aussage bei fremdem System oder NetCast ab 2016. Alle Änderungen gegenüber Lauf 17 gehen von einer festen Aussage zu „Noch nicht sicher“, keine umgekehrt; gesucht wird bei Samsung und LG immer die Marke vom Schild |
| B4 Marke vom Schild | bestanden | `brandName`: Bei Samsung, LG, Sony und Philips steht in keiner Kombination ein anderer Name da. TCL, Hisense durch `testUrteilNurWennGelesen`. Was als Gratis-Prüfung zählt (`isRead`), ist unverändert |
| E1 Schloss und Halten | bestanden, siehe C3 | `TafelView.swift`, `TafelEdit`, `LockHint` |
| E2 Tippfeld beim Öffnen | bestanden, siehe C1, C4 | `KeyboardView.swift`, `KeyboardStage`, `send` |
| E4 Neue Adresse | bestanden | `RootView.swift`, `Dialogs`, `MovePage`: „Ja“ ruft `adopt(alter, gefundener)`, „Nein“ `addNew(gefundener)`, Kreuz und Wegwischen ändern nichts. Dieselben Aufrufe wie vorher; „Nein“ führt wie bisher ohne Voll-Version zur Bezahlseite |
| E5 Preis auf der Begrüßung | bestanden, siehe C5 | `IntroView.swift`, `price`: fest über „Weiter“, außerhalb des rollenden Teils. Beide Preise kommen aus `Offers`, derselben Quelle wie auf der Bezahlseite (`FullView.swift`); eine Abweichung ist nicht möglich |

**E1 im Einzelnen**
- **Ältere Person ohne Hinweiszeile:** Ja, sie findet es heraus. Das Schloss ist immer zu sehen, ein Tipp macht daraus 3 s „Gedrückt halten“ an derselben Stelle, und beim Halten füllt sich die Taste. Die Dauer steht nirgends mehr, die Füllung zeigt sie. Am Menschen nicht erprobt.
- **VoiceOver, Schaltersteuerung, Sprachsteuerung:** Einmal auslösen öffnet und schließt (`accessibilityAction`), ohne Halten. Wie vorher.
- **Gast aus Versehen:** Ein Tipp öffnet nie, es braucht 2 s ohne Verrutschen. Offen öffnet ein Kreis nur das Eingabefenster mit „Abbrechen“. Mit VoiceOver schützt das Schloss nicht, wie vorher.
- „Stumm“ und „Prüfen“ verschwinden nicht mehr.

**E2 im Einzelnen**
- **Ohne Texteingabe** (Sony, Philips), ausgeschaltet oder ohne Verbindung: Die iPhone-Tastatur bleibt zu, Pfeile und Tasten sind da.
- **Pfeile:** liegen über der iPhone-Tastatur; Ausnahmen in C1. Das Zeichen im Feld schließt sie jederzeit.
- **Wechsel mitten im Tippen:** Fällt die Verbindung aus, geht der Fernseher aus oder die App nach hinten, bleibt der Text stehen. Den Fernseher wechseln kann man auf dieser Seite nicht.
- **Scheitert das Senden,** bleibt der Text ebenfalls stehen. Beim Schließen der Seite und bei „Ziffern“ geht er wie bisher verloren.

## Offen (alle klein)
- **C1 (klein, neu) Auf 320 pt breiten iPhones fehlen Pfeile und OK zeitweise, solange die iPhone-Tastatur offen ist.** Nur mit Anzeigezoom „Größerer Text“.
  Beleg: `KeyboardStage.init` setzt die Höhe auf 0, wenn weniger als 140 pt bleiben. Die Zeilen darüber zählt `opensTyping` nur unter 600 pt Höhe mit.
  Ablauf 1, 320 × 568: Suchwort tippen, runder Knopf „Senden“. „Gesendet.“ nimmt 28 pt, es bleiben 122: Pfeile und OK verschwinden, genau wenn man OK braucht. Mit „Senden“ auf der iPhone-Tastatur geht diese zu, dann ist alles da.
  Ablauf 2, 320 × 693: Mit Google TV oder solange eine App läuft, öffnet die Seite nach den Tastaturmaßen des Tests ganz ohne Pfeile. Ob die echte Tastatur dort so hoch ist, ist ungemessen; ab etwa 317 pt Höhe tritt es bei laufender App ein.
  Kein Schaden, ein Tipp auf das Zeichen im Feld hilft. In Lauf 17 behielten die Pfeile mindestens 160 pt.
  Lösung: Reicht der Platz nicht, zuerst „Gesendet.“, den Hinweis und „Ziffern“ weglassen, erst dann die Pfeile; oder nach dem Senden die iPhone-Tastatur schließen.
  Test: `testTippenUndWischenMitLuft` bei offener Tastatur auch mit „Gesendet.“, mit dem Google-TV-Hinweis und mit 54 pt für „Ziffern“ rechnen: Höhe nie 0. Heute rechnet er dort ohne diese Zeilen und ohne große Schrift.
- **C2 (klein, neu, nur am Gerät zu klären) „Ein Pfeil wechselt keinen Sender“ ist angenommen, nicht belegt.** Schaltet ein Fernseher im laufenden Programm mit hoch/runter um, kann danach ein falsches Paar stehen.
  Gerechnet, je 20.000 dichte Folgen aus „Sender vor“ und umschaltenden Pfeilen: flotter Fernseher (bis 1 s) 132 Folgen mit falschem Paar statt 0, langsamer (bis 5,9 s) 3.540 statt 0. Schalten Pfeile nicht um, 0 wie vorher; bei schwankender Verzögerung 4 statt 2 Folgen, bei 3.437 statt 2.419 Paaren.
  Lösung: an LG, Sony und Philips ausprobieren; schaltet einer um, dort hoch/runter wieder wie OK behandeln. Test: dieselbe Folge mit umschaltenden Pfeilen.
- **C3 (klein, neu) Offen sagt nichts mehr, dass man jetzt einen Kreis antippen soll.** Es bleiben „Fertig“ und blaue Ringe; VoiceOver liest die Kreise wie gesperrt („ARD, 1“), obwohl der Doppeltipp jetzt ändert. Früher stand dort „Sender antippen zum Ändern“, auch für VoiceOver lesbar.
  Lösung: den Kreisen offen den VoiceOver-Hinweis „Ändern“ geben (`FavouriteKey`), den Text gibt es schon (`tafel.edit.short`). Test: Wort des Kreises, offen gegen gesperrt.
- **C4 (klein, schon vorher da) Wer während des Sendens weitertippt, verliert das Neue.** Beleg: `send` leert das Feld nach Erfolg ganz, das Feld bleibt dabei offen. Betrifft vor allem Roku, das jeden Buchstaben einzeln schickt.
  Lösung: nur den gesendeten Anfang entfernen. Test: Text während des Sendens verlängern, der Rest bleibt.
- **C5 (klein, neu) Wer „Weiter“ tippt, bevor der App Store geantwortet hat, sieht den Preis im Einstieg nicht mehr.** Dann steht ehrlich „Den Preis … sehen Sie, bevor irgendetwas abgebucht wird“, unter den Marken erscheint er aber nicht mehr nach. Das Laden beginnt erst mit der Begrüßung (`IntroView`, `loadProducts`).
  Lösung: den Satz unter den Marken nur zeigen, wenn er auf der Begrüßung fehlte. Test: Preis kommt erst auf der zweiten Seite an.

Bekannt und vom Bauer selbst genannt: Wer OK im Menü öfter als alle 6 s drückt und danach zügig umschaltet, sieht weiter keine Namen (nachgerechnet, 0 von 10). War vorher ebenso.

## Verlorene Funktionen
Keine Taste und kein Weg. Weggefallen sind Sätze: „Sender antippen zum Ändern“ (C3), „Kreis antippen und Sender eintragen“ (die Kreise sagen „Sender wählen“), „2 Sekunden“ beim Schloss und bei der neuen Adresse „Name und Kopplung bleiben“. Name und Kopplung bleiben weiterhin erhalten, es steht nur nicht mehr da.

## Wurden Tests abgeschwächt? Nein; eine Grenze ist weiter gefasst
- **LG mit Fire TV jetzt „Noch nicht sicher“: berechtigt.** Fire TV gehört nicht zu den LG-Systemen, die Auskunft widerspricht sich also. „Passt nicht“ prüft der Test weiter, mit Panasonic und mit NetCast 2012 und 2013. `none` mit „maybe“: ebenso berechtigt, so in B3 verlangt.
- **24 statt 30 pt Rand: berechtigt.** Gilt nur unter 160 pt Höhe, die es vorher nicht gab. Alle alten Höhen verlangen weiter 30, die neuen (145, 150, 157) prüfen Zahl, Zeichen und Abstand mit.
- **Weiter gefasst:** Bei geschlossener Tastatur verlangt `testTippenUndWischenMitLuft` auf niedrigen iPhones ohne laufende App 160 statt 210 pt für die Wischfläche. Die Aussage „mindestens 160“ kann dort nie scheitern, weil die Rechnung selbst nie weniger liefert; wirksam bleibt „nichts ragt hinaus“. Vorschlag: ohne laufende App wieder 200 verlangen.
- **Gestellte Uhr: strenger als in Lauf 17.** Suche: nach 29,9 s noch da, nach 30 s Schluss, auch nach Neustart. „Sender vor“: verlangt genau 2,8 s. Schnelles Zappen: die echten 6 s der App, genau eine Nachfrage. In der App bleibt es bei der gewöhnlichen Uhr (`Connector.sleep`, `TVStore.fadeSleep`, `zapSleep`).
- **`nurGesendet`** vergleicht wieder streng. Die Mindestzahlen gezeigter Namen sind angehoben.
- **Entfernt:** `testHinweisAuchOhneVerbindung` und die Längen der entfallenen Sätze. Berechtigt, der Hinweis verdrängt nichts mehr.
- **Samsung über echte Leitung:** neuer Test, schließt die in Lauf 17 notierte Lücke. Die 2,5 s beim Aufbau prüft er nicht, das sagt der Bauer selbst.

**Wartet auf Fotos** (Lauf 52199431910): 13, 13c bis 13f, 57a, 68e, 76a, 86, 86h bis 86j (Tastatur-Seite), 36, 36a, 36b, 37, 83c, 83d, 90g (Schloss), 38, 38a, 90f (neue Adresse), 08, 60, 68f, 82k, 82l (Preis auf der Begrüßung), 34b, 34c, 84b („Play“). Für C1 gibt es kein Foto: 320 × 693 und „Gesendet.“ fehlen im Satz.
**Nur am Gerät:** ob die Schreibmarke beim Öffnen wirklich im Feld steht, echte Höhe der iPhone-Tastatur mit Anzeigezoom (C1), Pfeile im laufenden Programm (C2), Halten mit zittriger Hand, VoiceOver.
