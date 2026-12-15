# Blindtest Design §4 – Rezepte-App, Entwurf v3 (Claude-Unter-Agent, ohne Vorwissen)

Gelesen: nur `design-rezepte-4-auftrag.md`, `DESIGN_STANDARD.md` und die 8 Bilder in `astra/v3/*.jpg`.
Nicht geöffnet: `aehnlichkeit-schluessel.json` und alle übrigen Dateien. Maßstab: Cal AI (leicht, modern, hochwertig).

## Aufgabe 1 – Die drei Pflichtfragen

| Frage | Urteil | Begründung |
|---|---|---|
| (a) Leicht, modern, hochwertig wie eine aktuelle Spitzen-App? | **ja** | Kühler hellgrauer Grund, weiße Karten mit feinem Radius und ohne harte Schatten, Grotesk-Schrift, große dünne Zahlen (35 Min, 14 offen, 42 Rezepte, „3 von 5“) wie bei Cal AI, ein schwarzer Pillen-Hauptknopf je Bildschirm, Orange nur sparsam. Keine verbotenen Merkmale (kein Beige, keine Serifen, keine Kapitälchen-Etiketten, keine dicken Rahmen). |
| (b) Menschliches Studio oder KI-Standard? | **menschlich (knapp)** | Eigene Gedanken, die eine KI-Vorlage nicht liefert: Menge zuerst als große, leichte Zahl in Zutaten und Einkauf; Herkunfts-Chip „aus 2 Rezepten“ zum Aufklappen; echte Rückfrage beim Import („Wie groß ist die Dose?“ mit 400 g / 800 g); „Noch 3 von 5 Importen … zählt nur, wenn das Einlesen klappt“; Kochmodus mit „Stand wird gemerkt“ und Menge nur für diesen Schritt. Abzüge Richtung KI: (1) Start ist ein typischer Karten-Stapel (Kalender, Heute, Einkauf, Zuletzt), (2) die unscharfen Farbflecken statt Fotos wirken wie Platzhalter, (3) die orange Kante links an der Rückfrage-Karte (Bild 3) ist ein bekanntes KI-Muster. Ohne Behebung kippt (b) bei strengen Prüfern. |
| (c) Zu ähnlich zu einer anderen App auf `tafel-aehnlichkeit.jpg`? | **nein** | Die Rezepte-App ist Y. X (Violett, Aufnahme-Kachel, Zeitleiste mit farbigen Balken) und Z (Rost-Orange, großer Vollflächen-Knopf, Produktfoto, Klammer-Preis) unterscheiden sich in Aufbau, Hauptknopf und Zeichen klar. Einziger Berührungspunkt: Y-Orange und Z-Rostorange liegen im Farbkreis nah beieinander (siehe Aufgabe 3). |

**Ergebnis: (a) ja · (b) menschlich (knapp) · (c) nein → besteht**, mit den drei Pflicht-Verbesserungen unten.

## Aufgabe 2 – Bewertung je Bildschirm

Die Bedeutung der Buchstaben A–F war in den erlaubten Unterlagen nicht festgelegt. Verwendet nach DESIGN_STANDARD:
A Leichtigkeit/Weißraum (25) · B modern und hochwertig (20) · C Eigenständigkeit/Markenzeichen (15) · D Einhaltung der Regeln §1–§3 (10) · E Klarheit, Hierarchie, Nutzen (20) · F Stimmigkeit mit den anderen Bildschirmen (10).

| Bildschirm | A25 | B20 | C15 | D10 | E20 | F10 | Summe | höchstens 2 Verbesserungen |
|---|---|---|---|---|---|---|---|---|
| 1 Start | 21 | 16 | 10 | 10 | 17 | 9 | **83** | Echte Rezeptfotos statt Farbflecken; Einkauf-Karte in eine Zeile kürzen („14 offen · Liste“), damit es kein Vier-Karten-Stapel ist. |
| 2 Rezept holen | 21 | 16 | 11 | 9 | 17 | 9 | **83** | Karte-in-Blatt entschärfen (Link-Feld ohne eigenen Kasten, nur feine Linie); kleines Vorschaubild des Reels zeigen. |
| 3 Prüfen | 19 | 15 | 13 | 8 | 18 | 8 | **81** | Orange Kante links an der Rückfrage-Karte weg, stattdessen ganze Karte hell orange getönt; Spaltenkopf „Menge Einheit Zutat“ streichen (Ausrichtung reicht). |
| 4 Rezept | 22 | 17 | 11 | 10 | 17 | 9 | **86** | Ein ruhiges Foto oben (klein, abgerundet) – ohne Foto fehlt Appetit; im Portionen-Wähler die Zahl in Akzentfarbe oder Rounded-Ziffer. |
| 5 Kochmodus | 19 | 17 | 14 | 7 | 18 | 8 | **83** | Schwarzen Block unten als abgerundete Pille mit Abstand statt randloser dunkler Fläche (§3 „dunkle Bänder“); Timer-Kachel weiß statt grau umrandet, „Timer starten“ in Akzent. |
| 6 Wochenplan | 21 | 16 | 12 | 10 | 18 | 9 | **86** | Kleine runde Rezeptbilder in den Tageskarten; „Mittag/Abend“ zweier Mahlzeiten (Sa) durch feine Trennlinie klarer machen. |
| 7 Einkauf | 20 | 16 | 13 | 10 | 17 | 9 | **85** | Abhak-Kästchen links und kräftiger (heute zu blass, rechts außen schwer zu treffen); aufgeklappte Herkunft ohne grauen Kasten, nur eingerückt. |
| 8 Kochbücher | 22 | 16 | 10 | 10 | 17 | 9 | **84** | Je Kochbuch ein kleines Titelbild/Fotostapel, sonst wirkt es wie eine Einstellungsliste; Pfeile (Aufklappen) einheitlich mit Bildschirm 1 (dort „>“). |

Durchschnitt: **83,9 / 100**.

### Graustufen (Paar Entwurf / Marktführer)

| Paar | Urteil |
|---|---|
| 1 / 1' Start | klar andere App (Wochen- und Zahlen-Start statt Foto-Raster) |
| 2 / 2' Import | klar andere App (Liste mit Freikontingent statt Symbol-Liste mit Kreisen) |
| 3 / 3' Prüfen | klar andere App (Rückfrage zur Menge, kein Fotokopf) |
| 4 / 4' Rezept | klar andere App (keine Nährwerte, kein Umschalter, Menge rechts) |
| 5 / 5' Kochmodus | klar andere App (große Schrittzahl, Menge je Schritt, Timer) |
| 6 / 6' Wochenplan | dieselbe Grundform (Tagesliste), aber klar andere App |
| 7 / 7' Einkauf | klar andere App (zusammengezählte Mengen statt Einzelposten je Rezept) |
| 8 / 8' Kochbücher | klar andere App (Liste mit Zahlen statt Foto-Kacheln) |

Keine Kopie. Hinweis: Der Marktführer lebt von Fotos; der Entwurf fast ohne Fotos ist eigenständig, darf beim Rezept (4) und Kochbuch (8) aber nicht zu nüchtern werden.

## Aufgabe 3 – Grundstile und Akzentfarbe

Rangfolge:
1. **Stil 1 – Orange mit schwarzem Hauptknopf**: warm, appetitlich, passt zum Kochen; Schwarz trägt die Hochwertigkeit wie bei Cal AI, Orange bleibt Markierung.
2. **Stil 3 – Lila-Pink mit schwarzem Hauptknopf**: modern und eigen, passt aber weniger zu Essen und liegt nah am Violett der App X.
3. **Stil 2 – Kobaltblau als Hauptknopf**: am austauschbarsten („Standard-Blau“), wirkt am ehesten wie eine KI-Vorlage.

Trägt die Akzentfarbe des empfohlenen Stils? **Ja, mit zwei Vorbehalten.** (1) Sie ist sehr sparsam: auf 4 und 8 kaum sichtbar; Fortschritt im Kochmodus, Timer und Portionszahl sollten sie bekommen, damit sie als Markenzeichen erkennbar wird. (2) Das Orange liegt nah am Rost-Orange von App Z; im Stilregister prüfen, ob die Familie „Orange“ schon belegt ist. Falls ja: in Richtung Gelb-Orange/Bernstein schieben oder Koralle wählen.

## Die 3 wichtigsten Verbesserungen
1. Echte, ruhig freigestellte Rezeptfotos statt unscharfer Farbflecken (1, 4, 6, 8) – größter Hebel für „hochwertig“ und gegen den Platzhalter-/KI-Eindruck.
2. KI-Muster entfernen: orange Kante links (3) und randloser schwarzer Block im Kochmodus (5) durch getönte Karte bzw. Pillen-Knopf ersetzen; Start-Kartenstapel kürzen.
3. Akzent gezielt stärker als Markenzeichen einsetzen (Fortschritt, Timer, Portionszahl) und Abstand zum Orange von App Z im Stilregister absichern.
