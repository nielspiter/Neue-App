# Habgut, Meisterentwurf „Das Modell deiner Wohnung“
Bilder `bilder/`, Übersicht `tafel.png`, exakte Werte `entwurf.html` (Quelle `quelle/screens.js|lib.js|style.css`), Zahlen `daten.md`, Bau `BAUPLAN.md`.

**Die eine Sache:** Nur Habgut weiß nach einem Schaden noch, was wo stand. **Gegenstand:** der Grundriss, jetzt als Modell schräg von oben mit wiedererkennbaren Möbeln. **Bewegung:** Sachen vom Foto stellen sich in den Raum; im Schadensfall verschwinden sie und lassen ihre rote Form zurück.
Verworfen: Anteilsbalken an der Versicherungssumme, Kartenstapel, Ringe. Verglichen: A ganze Wohnung auf einmal, B ein großer Raum mit kleinen Räumen darunter. Gewählt A für Zuhause (zeigt Lücken sofort), B lebt als „Raum erfasst“ (04) weiter. Beim Ergebnis gewinnt das echte Foto mit Nummern, weil man dort prüfen muss.

| Bild | Satz in drei Sekunden | Laute Stelle |
|---|---|---|
| 01 Einstieg | Weißt du noch, was alles da war? | Lücke „Fernseher“ |
| 02 / 08 Zuhause | Das steht bei mir, so viel kostet es neu, die Küche fehlt. | die Wohnung |
| 03 Foto prüfen | 7 gefunden, 2 sicher, 5 bestätige ich. | das Foto |
| 04 Raum erfasst | Mein Wohnzimmer ist drin. | der Raum |
| 05 Liste | Alle Sachen, nach Räumen. | die Stücke |
| 06 Bezahlseite | So viele Raumfotos, wie ich will. | zwei eingerichtete Räume |
| 07 / 07b Größte Schrift | wie 02, Räume darunter als Text | die Wohnung |
| 09 Schadensakte | Das ist weg. | drei rote Lücken |
| 10 Versicherung | Meine Liste neben meiner Summe. | alles, was da ist |
| 11 Ich | Tür zu: App sperren. | die Tür |

**Zeichen:** Blau = ist in der Liste, und Bedienung. Rot = weg oder beschädigt, sonst nirgends. Leerer Raum mit Plus = noch fotografieren. Volle Nummer = dabei, leere = offen; das Wort steht immer daneben. Fotos nur auf 03 und in Raum/Sache, sonst immer das Modell, nie beides für dieselbe Sache.
**Bewegung:** 03 nach 04: Stücke erscheinen in Listenfolge, je 0,18 s versetzt, 16 pt von oben, 0,32 s. 09: antippen, Stück blendet in 0,25 s zur roten Form. Bei „Bewegung reduzieren“ nur Überblenden.
**note.md:** „7 gefunden“ gegen „2 übernehmen“ ist gelöst: Titel 7, Zeile „2 sind sicher erkannt“, Wort je Zeile, Knopf „2 von 7 übernehmen“. Verdeckter Hauptknopf: im Kern behoben; hier steht jeder Knopf in einem eigenen deckenden Fuß.

**Bildmaterial, ehrlich:** Das Raumfoto ist KEIN echtes Foto, sondern selbst berechnet (`quelle/foto.py`), weil die App nur ein gezeichnetes Zimmer hat. Gebraucht wird ein echtes Querformat-Foto (mindestens 2.400 × 1.920) eines Wohnzimmers von vorn mit genau: grauem Stoffsofa, zwei weißen Regalen mit etwa 60 Büchern, Fernseher an der Wand, Stehlampe, Couchtisch, Teppich; ohne Personen, Briefe, Marken. Danach `spot_x/spot_y` neu setzen. Bis dahin auf Store-Bildern nicht als echtes Foto ausgeben.
Die Möbel sind eigene Modelle (`quelle/moebel.py`), keine fremden Vorlagen.

**Noch schwach:** Jedes Sofa sieht gleich aus, das Modell zeigt die Art, nicht das eigene Stück. 15 Möbelformen gibt es schon; für Sessel, Kleidung, Werkzeug, Spielzeug, Instrument, Sport, Kunst, Bad fehlen noch welche. Kleine Lücken (Goldring, Laptop) sind nur Rechtecke, darum steht der Name darunter. Bild 10 zeigt bei vielen Sachen nur die teuersten 12.
