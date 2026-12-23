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
