# MEISTER Tintono, Fassung „neun“
Leitidee: eine Sonne auf einem Horizont in der ganzen App. Daten: `daten.md`, Quelle `arbeit/daten.js`; Seiten `arbeit/seiten.js`; bauen `arbeit/los.sh`, messen `arbeit/mess.js`. Umbau im Code: `BAUPLAN.md`. Bilder zeigen Inter statt SF Pro.

## Ein Satz je Seite
| Bild | Satz |
|---|---|
| 01 | Weckt Sie leise und wird langsam lauter. |
| 02 | Noch nicht gestellt: Wecker stellen. |
| 03 | Zeit wählen, stellen, fertig. |
| 04, 14 dunkel | Er ist gestellt. „Gute Nacht“ erst beim Hinlegen. |
| 05 | Die Nacht läuft. |
| 06 | Der Ton wächst, stehen Sie auf. |
| 07 | Wie war die Nacht? |
| 08 | Jede Nacht als Linie vom Bett bis zur Sonne. |
| 09, 11 | Vor Mitternacht im Bett: morgens ging es besser. |
| 10 | Plus zeigt, welche Abende Ihnen guttun. |
| 12 | Ihr Schlafplan und alle Einstellungen. |
| 13 | Wann er klingelt und wann nicht. |
| 15 | „Gute Nacht“ vergessen: die App fragt nach. |
| 16, 17 | 02 in größter Schrift, oben und gerollt. |

## Entscheidungen dieser Runde
- **Zwei Zustände statt Uhrzeitregel.** Vorschlag war, den Knopf vor 20 oder 21 Uhr anders zu nennen. Eine Uhrzeitregel sieht man nicht und sie versagt bei Schichtarbeit. Jetzt immer gleich: erst „Wecker stellen“, dann wird dieselbe Sonne zu „Gute Nacht“. Preis: abends ein Tipp mehr, wenn man erst im Bett stellt. Dafür nie eine falsche Bettzeit und nie ein stiller Wecker.
- **„Nur Zeit speichern“ ist gelöscht.** Stellen ist jetzt harmlos und auf 04 mit einem Tipp rücknehmbar.
- **„Gute Nacht“ steht nicht klein auf 02** (ein Prüfer wollte es über „Wecker stellen“): Es wäre wieder die Vermischung.
- **Schlummern bis 7:04 bleibt**, mit „4 Minuten nach Ihrer Weckzeit“. Höchstens bis 7:00 hieße um 6:58 nur zwei Minuten Ruhe. Der Ersatzwecker steht auf 05 und 13, im Halbschlaf hilft er niemandem.
- **Sonne sinkt erst bei „Gute Nacht“**, nicht mehr beim Stellen. So zeigt auch das Bild den Unterschied.
- **Höhen der Sonne gespreizt**, in der ganzen App gleich: 0,14 / 0,30 / 0,54 / 0,78 / 1. Auf 11 liegen zwischen zwei Noten ab Mäßig rund 10 Punkt.
- **11: Legende gezeichnet statt Satz.** Kein Antippen der Sonnen: Die Nacht öffnet man im Tagebuch.
- **09: der Satz „Je höher die Sonne …“ entfällt**, unter jeder Sonne steht das Wort.
- **12 Ich:** Schlafplan groß als Zeichnung; „Schlafbedarf“ ist keine eigene Zeile mehr, er steht auf der Linie und öffnet sich über „Ins Bett“. Der Protokoll-Ausschnitt entfällt, er wiederholte das Tagebuch.
- **Größte Schrift:** aller Text der Seite 53 statt 43 bis 48. Die angeschnittene Zeile „Weckzeit“ zeigt, dass es weitergeht.
- Nicht geändert: Reihen zu sieben auf 11 (kleinere Sonnen wären unlesbar); Monate an der ersten Sonne und am Wechsel nehmen den Eindruck von Wochen.

## Zeichen und Farben
- Orange nur für Sonne, Ringe und den Haken „gestellt“. Hauptknöpfe Tinte, nachts hell. Graue Uhrzeit = nicht gestellt, volle Farbe = gestellt. Punkt = ins Bett.
- Ringe = der Ton klingt. Höhe der Sonne = Note. Auf 02, 04 und 14 ist die Sonne der Knopf und trägt eine Handlung, sonst ein Notenwort.
- Sonne: oben FFB234, 55 % F59E1B, unten EC860C; nachts oben FFC04F, untergegangen FFC766.
- Hell: Grund FFFFFF, Fläche F3F5F8, Linie E6E8EC, Tinte 191C23, Nebentext 5F6672, graue Uhrzeit 6E7785. Dunkel: 0B0B0F, 1D1E25, 303139, F3F4F6, A2A9B4. Nacht (05, 06): 000000, Fläche 1A1B21, Horizont 666668.

## Messung
`mess.js`: kein Text unter 4,5:1, keine Überlappung, kein Abschneiden, Tippflächen mindestens 44. Zwei erklärte Meldungen: der leere Raum links in der großen Uhrzeit (Ziffern stehen auf 20) und die „26“ auf 08 (weiß auf schwarzer Pille, das Werkzeug sieht die Pille nicht).

## Offen
- Am Gerät prüfen: ob der Wecker einen langen Abend mit Videos, Anrufen und Spielen übersteht (BAUPLAN, Punkt 1, Risiko).
- Nicht neu gezeichnet: Nachtansicht nach 20 Sekunden, Weckton, Abend notieren, Unterseiten von Ich, leeres Tagebuch.

## Nachtrag: drei Ursachen (geht Älterem vor)
- 04, 05, 14: Haken „Wecker gestellt“, darunter gleich groß „Lassen Sie Tintono offen. Sperren ist in Ordnung.“ Gestellt steht die Sonne nur noch zu 0,55 über dem Horizont (nicht gestellt 0,88).
- 11: jeder Tag in Kalenderfolge, zehn je Reihe, auch ohne Eintrag. Punkt unter dem Datum = nach Mitternacht im Bett. Gezeichnete Legende entfällt, der Satz „Je höher die Sonne …“ ist zurück (auch 09).
- 10: zwei Preise in einer Leiste statt Auswahlliste, Sonnen 82, Nutzen „etwa für die Arztpraxis“ zurück.
- 18 neu: Schlafbedarf als Nachtlinie mit Sonne, Leiste 7, 7½, 8, 9+.

## Nachtrag 2: dritte Runde (geht allem davor vor)
- 04, 05, 10, 11 zurück auf den Stand e1b4f0d1: Sonne bleibt beim Stellen stehen, Tarife als Liste, 30 Tage nach vor und nach Mitternacht mit gezeichneter Legende. Hinweis: ein Satz, 18 halbfett, unter „Wecker gestellt“.
- 02, 04: Tonringe um die Sonne (Radius 112), grau = nicht gestellt, Bernstein = gestellt, je vier Minuten Anstieg einer. Nebenwege als Wort mit Pfeil statt Pillen.
- 02b: „Es klingelt nur, solange Tintono offen ist.“ statt „Keine Sicherung“. 12: Protokoll mit seinen 14 Nächten als Sonnen. 10b, 19: größte Schrift mit Hauptknopf im ersten Bild.

## Nachtrag 3: Weg zur 9
- 11: je Gruppe eine große Durchschnittssonne; Legende und kleine Sonnen entfallen. Mittlere Nacht als Linie statt drei Zeilen. 12, 13: Ton als fünf steigende Sonnen. 14: volle Sonnenfarbe. 10b, 20, 21: Hauptknopf fest unten. 19: Leiste schneidet keine Zeile.
