# Sepalio – leichte Entwürfe (14.12.2026)

Sieben Bildschirme (Entdecken, Ergebnis, Diagnose, Mein Garten, Pflanzen-Detail, Lichtmesser, Profil) in drei hellen Grundstilen.
Werte je Stil in `stile.json`.

| Stil | Idee |
|---|---|
| **Lichtblatt** | Kühles Hellgrau, weiße Karten mit ganz weichem Schatten, Knopf schwarz. |
| **Haarlinie** (Favorit) | Reines Weiß, keine Karten, Abschnitte nur durch feine Linien. Knopf schwarz, Violett nur für die Markenzeichen. |
| **Kühlbogen** | Weißer Grund, Inhalte auf hellgrauen Flächen ohne Schatten, große Rundung. |

**Favorit: Haarlinie.** Am leichtesten und ruhigsten, wirkt am wenigsten nach Baukasten (keine Kartenstapel).
Das Violett bleibt den drei Markenzeichen vorbehalten (drei Striche für die Sicherheit, nummerierte Punkte auf dem Foto,
Punkte im Gießstreifen) und fällt dadurch auf. Übersicht: `tafeln/haarlinie.png`.

## Selbstprüfung (Favorit)

Alle Bildschirme: weißer Grund, Systemschrift, Zahlen gerundet, feine Liniensymbole, höchstens ein Hauptknopf (schwarz),
kein Verlauf, keine Etiketten, keine Großbuchstaben-Überschriften, keine Begrüßung, keine farbigen Symbol-Kreise.

| Bildschirm | Unterschied zu PictureThis |
|---|---|
| 1 Entdecken | Statt Fotokarten und Werbebannern: ein Bestimmen-Feld mit vier Foto-Plätzen, darunter nur die Aufgaben von heute. |
| 2 Ergebnis | Giftzeile ganz oben vor dem Foto; Sicherheit als drei Striche; Merkmale als Nummern direkt auf dem Foto. |
| 3 Diagnose | Vier Fotos als Reihe, Ursachen als Liste mit Wahrscheinlichkeit in Worten und Strichen, drei Schritte. |
| 4 Mein Garten | Wochenstreifen mit Punkten statt Pflanzenkacheln; Erinnerungen als ruhige Liste. |
| 5 Detail | Pflege als Zweispalten-Liste statt Symbolkacheln; Gießstreifen der Pflanze. |
| 6 Lichtmesser | Große, dünne Zahl und fünf feine Stufen statt Zeigerinstrument. |
| 7 Profil | Haushalt (Kind, Hund, Katze) als Auswahl ganz oben, weil er die Giftwarnungen steuert. |

PictureThis-Abstand erfüllt in Hauptelement, Anordnung, Diagrammart, Knöpfen und Gruppierung.

## Neu erzeugen

```
python3 gen.py      # HTML je Stil und Bildschirm, dazu index.html
python3 render.py   # PNGs nach bilder/<stil>/, Übersicht nach tafeln/<stil>.png
python3 render.py haarlinie   # nur ein Stil
```

`render.py` nutzt Playwright aus Python und weicht sonst auf Playwright in Node aus.
Pflanzenbilder sind gezeichnete Platzhalter, keine echten Fotos.
