# Lichtprobe (Gradino) – Bau Runde 3, 28.12.
Zweig `claude/fotobearbeitung-leitbild`, Stand `03c58bef97aa728b4f492c966b80b8e112f69ae3`. Kern unverändert, alte Tests unverändert. Neue Tests in `Tests/DesignRundeTests.swift`. **Auf dem Mac noch weder gebaut noch getestet**; das machen die Läufe unten.

## Punkte
| Punkt | Änderung | Im Foto ansehen |
|---|---|---|
| E1 klein, größte Schrift | Foto höchstens 340 hoch, Startsatz und Frage ganz sichtbar | 40, 40b (fr), 40c (pl), 33 |
| E2 Horizont | ganzes Foto dreht mit, dieselbe Winkelskala wie in 05, Nullstrich in der Mitte, „2,5° links“ | 25, 25b, 34b, 35b, 36b, 43 |
| E3 Feinregler | Nullpunkt sichtbar, Füllung ab null, Enden „dunkler/heller“ und „kühler/wärmer“; beim Original heißt der Knopf „Original behalten“ und ist kein Hauptknopf | 26, 24b |
| E4 Prüfen und Sichern | eigenes Foto bzw. Serienraster mit einer Anzeige | 20, 20b, 31, 31b, 34c, 46 |
| E5 Statuszeile | immer weiß, bei hellem Foto dunkler Verlauf (gerechnet mindestens 4,5 : 1) | 23, 05b, 17b |
| E6 Bezahlseite klein, Archiv | Foto 140 hoch, alle drei Preise über dem Knopf; Archiv: Querformat zweimal groß untereinander | 49, 49b (fr), 49c (pl), 28 |
| Gratis-Zahl | Verdacht stimmte: Die Zahl wurde unbeobachtet gelesen. Jetzt beobachten alle Seiten denselben Stand | 22, 22b |
| P1 | „Gesichert“ gilt nur für die Fassung, die wirklich gesichert wurde | – |
| P2 | Hinweise der Serie auch nach einem Abbruch | – |
| P3 | Archivtitel passt zur wirklichen Änderung | 28 |
| P4 | Regler läuft in dieselbe Richtung wie die Streifen | 26 |
| P5 | ungesichertes einzelnes Foto ist nach dem App-Ende wieder offen, zählt nicht erneut | – |
| P6 | Sichern wartet auf „Farbe mitrichten“ | – |
| Abbruch beim Messen | eigener Test `testAbbruchWaehrendDesMessens` | – |

Dazu: Datenschutzseite in 8 Sprachen um die abgelegte Kopie des offenen Fotos ergänzt, Hilfeseite zum Drehen berichtigt.

## Entscheidungen
- Skala ±8° (vorher ±12° von Hand), bei großen Vorschlägen länger. In 05 rastet sie auf die fünf Fassungen.
- Archiv: Hochformat, Quadrat und kleines iPhone behalten den Griff zum Vergleichen; zweimal groß passt dort nicht.
- Kommt ein Foto noch aus iCloud, läuft die Anzeige über einen leeren Platz: iOS gibt vorher kein Bild.
- Serien überstehen das App-Ende nicht; die App müsste dafür alle Originale kopieren. Beim Prüfen und Sichern bittet sie iOS um Restzeit.
- Hinweis zu ganz weißen Stellen in 23 (nur ein Prüfer) nicht gebaut.

## Geprüft (Linux)
Alle Quellen und Tests: Schreibweise ohne Fehler. Regler-, Foto- und Ablage-Rechnung mit nachgebauten Rahmenteilen übersetzt und Werte nachgesehen. Übersetzungsprüfung ohne Fehler. Die Horizont-Erkennung ist nicht angefasst, die 56 Fotos wurden nicht erneut gemessen.

## Läufe
Prüfzweig `claude/pruef-lichtprobe3`, `56ef53b3529aac1b11aa20e5323bfce729b01a32`.
- CI 52261626508: gestartet, Ergebnis offen.
- Fotolauf 52261627119 (voller Satz, 3 Teile, ohne `auswahl`): gestartet, Ergebnis offen.
- Fotolauf 52258152953 (alt): Abbruch zweimal angefordert, stand danach noch auf „queued“.

## Offen
- Ergebnis beider Läufe, danach die Bilder auf den App-Zweig holen. Dort fehlen 19, 22, 22b, 29; 20, 33e, 36, 41 haben neue Namen (`…-prueft`), die alten Bilder sind entfernt.
- Name, Anschrift und E-Mail auf Hilfe- und Datenschutzseite: Sache des Inhabers.
- Nur am echten iPhone zu sehen: App-Ende mit offenem Foto, Restzeit, iCloud-Fotos.
