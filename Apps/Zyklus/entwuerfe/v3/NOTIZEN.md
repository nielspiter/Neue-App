# Zyklusbuch – Entwürfe v3 (neuer Design-Standard, 14.12.2026)

Nur Entwürfe. Erzeugen: `python3 bauen.py` (schreibt `stil.json`, `bildschirme.json`), dann `python3 render.py` (Bilder in `bilder/`).
Je Bildschirm „a“ = vereinbarter Aufbau (Empfehlung), „b“ = eigene Alternative. `uebersicht.jpg` zeigt alle fünf „a“.

## Grundstil (`stil.json`)
- Hell: Grund #F6F7F9, Karten #FFFFFF, Radius 20, Schatten 0 4 16 rgba(0,0,0,.05), Linien #ECEDF0.
- Text #111114, Nebentext #6B7280. Akzent nur Koralle #F2655A, Tönung #FDEDEB.
- Dunkel: Grund #0B0B0F, Karten #16171C, feine Kante statt Schatten.
- Schrift: Systemschrift (SF Pro), Zahlen SF Pro Rounded, groß und leicht (48–56 pt, Strich 300). Titel halbfett 32 pt.
- Feine Linien-Symbole (1,6 Strich), ein Hauptknopf je Bildschirm in Pillenform (schwarz; beim Speichern Koralle).

## Markenzeichen
1. **Zyklus-Band**: Periode gefüllt, erwartet schraffiert, fruchtbar als feine Linie, Eisprung als Raute, heute als Strich.
   Gemessen und geschätzt sind auch ohne Farbe an der Form erkennbar. Das Band kommt in Heute, Kalender und Kalender b vor.
2. **Geschriebene Vorausschau**: „Periode voraussichtlich in 4 Tagen“ und „Beginn etwa 18.–20. Dez.“ mit Grundlage.

## Was sich gegenüber v2 geändert hat
- **Heute**: Grund nicht mehr Grau-Papier, sondern Weiß/Hellgrau. Kein Stempel, keine Schmalschrift. Die große „4“ ist leicht
  statt fett. Das Band ist fein und direkt beschriftet. „Seite 24“ und „1 Tipp“ sind weg. Zyklustag steht ausgeschrieben.
- **Eintragen**: Statt Kästchen mit dicken Rahmen gibt es runde Auswahlfelder (44 pt). „keine“/„trocken“ heißt bewusst nein, nichts gewählt heißt nicht erfasst.
  Temperatur und LH-Test stehen in einer eigenen hellen Karte mit Hinweis auf das Ziel. Unten ein schwebender Knopf statt dunklem Balken.
- **Kalender**: Raster und dicke Linien sind weg, ebenso die senkrechten Monats-Reiter. Monatswechsel mit zwei runden Pfeilen.
  Die Bänder laufen durch, dazu eine Legende, die Karte für den gewählten Tag und „Was kommt“ mit Eisprung.
- **Verlauf**: Die Tabelle steht in einer Karte mit feinen Trennlinien, oben „Ø 28 Tage“ groß und leicht mit kleinen Balken.
  Die Beschwerden sind aufklappbar, mit Punkten „4 von 6“. Der Bericht ist eine eigene Zeile.
- **Ich**: Statt Kästen mit dunklem Rahmen gibt es iOS-Gruppen in Karten mit Symbolen. Berechnete Werte sind gekennzeichnet.
  „Alle Daten löschen“ steht getrennt. Der ehrliche Datenschutz-Satz steht unten.
- **Menüleiste**: hell, feine Symbole, „+“ als kleiner schwarzer Kreis (kein dunkler Block).

## Alternativen „b“
Heute: Wochenstreifen und ehrliche Verteilung der Starttage (2×/2×/1×/1× aus 6 Zyklen). Eintragen: Blutung als Tropfen-Stufen und Kacheln.
Kalender: alle Zyklen als Bänder untereinander ab Tag 1. Verlauf: drei Kennzahlen und Zyklen als Balken. Ich: Datenschutz-Karte oben.

## Selbstprüfung (Standard Abschnitt 4)
- Hintergrund: #F6F7F9 (im erlaubten Bereich) und Karten #FFFFFF. Dunkel: #0B0B0F. ✔
- Farben: nur Koralle als Akzent (erlaubte Familie). Kein Beige, Braun, Ocker, Oliv, Weinrot, Terrakotta oder Grün.
  Im HTML stehen keine festen Farben, alle Farben kommen aus Variablen (automatisch geprüft). ✔
- Schrift: keine Serifen. In den Variablen steht nur „sans-serif“ als Ersatzschrift. Keine Großbuchstaben-Etiketten. ✔
- Keine dicken Rahmen, dunklen Bänder, Stempel, Texturen oder Emojis. Kein rosa Kreis wie bei Flo. ✔
- Offen: Blindtest durch Unter-Agent und Astra (Fragen a–c).
