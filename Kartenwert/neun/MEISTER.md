# Valtago (Kartenwert): Entwurf „Bis 9“, Runde 3 (25.12.2026): „muss“-Punkte beider Prüfer behoben, danach nicht neu benotet
Bauen `bau.sh` (Daten `daten.js`, siehe `daten.md`; Seiten `seiten.js`; Stil `stil.css`; Karten `karten.js`; Motive `szenen/neu.py`, `szenen/pharos.py`; Eckfoto `szenen/ecke.py`), Messen `node pruef.js`. Maße in pt, 393 × 852. Leitidee unverändert: Bildfläche = Betrag, blaue Rückseite = noch nicht bestimmt. Runde 1 liegt in `arbeit/runde1/`.
| Bild | Satz | Groß |
|---|---|---|
| 01 Einstieg | Im Karton liegen Karten und Münzen, fotografier sie. | Foto |
| 02, 09, 10 Start | Deine Sammlung ist 229 € wert, am meisten der Leuchtturm. | Stücke in Wertgröße |
| 03 Kamera | Karte in den Rahmen, auslösen. | Karte im Rahmen |
| 04 Ergebnis | Das ist Vulcanus, 58 € für gut erhaltene Karten. | Karte und Betrag auf einer Achse |
| 05 Lupe | Fast neu, nur hier ist eine kleine helle Stelle. | Foto mit Kreis |
| 06 Sammlung | Auf dieser Seite fehlen fünf Karten. | Ordnerseite |
| 07 Wert | Deine Karten sind seit Juli 17 € mehr wert. | +17 € und Linie |
| 08 Bezahlseite | Fünf sind bestimmt, mit Premium folgt der ganze Karton. | Fächer |

Farbe: Blau #4F5BFF nur für Gemessenes (Lage des Marktpreises, Verlauf) und Rückseiten. Auswahl schwarz. Der Kreis auf dem Foto ist weiß.

## Selbst entschieden
- 04: Prüfer 2 schlug „Marktpreis für fast neu“ vor. Das gibt die Quelle nicht her: Laut App gilt der Marktpreis für gut erhaltene Karten, der Zustand ist nicht eingerechnet. Beides steht jetzt genau so da; Der Zustand ändert den Preis also nicht; die Zeile führt zur Nahansicht, dort lässt er sich ändern.
- 04: „Platz 2 nach Wert“ rückt unter „Mehr“. Es beantwortet keine Kernfrage und machte die Seite voll.
- 05: Prüfer 1 ließ die Wahl zwischen härterem Text und kleinerem Schaden. Gewählt: kleinerer Schaden, sonst passte „fast neu“ nicht zum Bild. Kein Preis auf dieser Seite, weil der Zustand ihn nicht verändert.
- 02, 09: Mehrfache sind ein Stapel. Kleinstes Bild 44 statt der verlangten 60: Sonst wäre eine Karte für 1 € größer als die Münze für 6 €.
- 05: Der Stern wandert ins Menü, nur so sitzt der Titel mittig.
- 07: Die Rechnung 165 + 64 = 229 war zu schwer zu lesen. Jetzt: „für 6 von 8 Stück“ und eine Zeile „64 € noch ohne Verlauf“ mit Bildern.
- 06: Karten 98 statt der gewünschten 107 bis 109 breit. So passen drei Reihen und die Seitenleiste ohne Rollen und mit Luft um den Streifen.
- 08: „Zuletzt aufgedeckt“ entfällt, der Fächer zeigt das Stück schon. „Auswertungen“ statt „Fotos“, weil eine Auswertung mehrere Fotos haben kann.
- Motive: Pharos Ignis ist neu gerendert (Nacht, Lichtstrahl, keine Sonne). Die Sonnenscheibe hat jetzt nur noch Vulcanus. Kein flach gezeichnetes Motiv dazwischen: das Set Solara soll ein Set bleiben.
- 10: gezeichnet mit der größten Stufe (Fließtext 53, 15er Texte 49, 13er 44). Die große Zahl wächst nur um 27 %.
- Messung: keine Rand-, Kontrast- oder Tippflächenbefunde. „läuft über“ in 02 und 09 ist das Mengenschild, das 7 über die Ecke ragt (gewollt); die Überlappungen in 10 sind nur Zeilenkästen, am Bild angesehen berührt sich nichts.

## Ursachenrunde (25.12.2026, geht allem oben vor)
- 07: 229 € groß, darunter „+17 € seit Juli, für 6 von 8 Stück“, die Linie ohne Beträge, darunter „Im Preis gestiegen“ mit den drei Karten (+10, +4, +3). Die Zeile „64 € noch ohne Verlauf“ entfällt.
- Motive: drei Serien. Solara (3D-Landschaft), Silva (Figur, heller Rahmen, Name oben), Liga (Sport, randlos, Name hochkant). Quelle `serien/serien.js`. Lepus Magus ersetzt Lacus Stella, N° 9 Rookie ersetzt Ventus Viridis, gleiche Beträge.
- 04: Spanne neben dem Preis, „Ändern“ als Taste, „Platz 2 nach Wert“ wieder auf der Seite. Der Text beim Zustand führt zur Lupe.
- 11 (neu): Kartenseite, Karte 214 breit, Noten in einem Satz, Randmaße nur in der Nahansicht.
- 01: früherer Text. 02: „Je größer das Bild, desto mehr wert.“ Helle Ecke auch im Kartenbild (`serien/ecke_auf_karte.py`).
- 06: Nur auf diesem Bild liegen zwei Solara-Karten mehr (Crystallum, Mons Albus), sonst wäre die Seite fast leer.

## Dritte Runde (25.12.2026, geht allem oben vor)
- Karten: alle gezeichnet. Serien Solara (Vulcanus 110, Pharos Ignis 112, Lepus Magus 114) und Liga. Quelle `serien3/serien.js`, Fotos `serien3/fotos.py`. Crystallum und Mons Albus entfallen: jede Seite zeigt dieselben 8 Stück, 229 €.
- 04: eine Preiszeile, Zustand als eine Zeile mit einem Ziel, „Ändern“ nur noch über den Stift. 11: Noten als Reihe, „Ändern“ ohne Pfeil daneben.
- 07: Karten in Wertgröße, blauer Rand = seit Juli dazugekommen (flächengenau), Linie klein. 08: „Deck den Rest auf“, Zeile zu Vulcanus, Preise ohne Kästen. 12: Bezahlseite in größter Schrift.
