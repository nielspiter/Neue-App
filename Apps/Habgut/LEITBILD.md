# Habgut: Leitbild „Das Modell deiner Wohnung“

Stand 25.12.2026. Vorgabe ist der Meisterentwurf; diese Seite hält fest, was beim Weiterbauen gilt.

## Leitidee
Nach einem Schaden weiß nur Habgut noch, was wo stand. Darum ist das Bild der App die eigene Wohnung: ein Modell schräg
von oben, in dem jede erfasste Sache als Möbel steht. Fotografierte Sachen stellen sich in ihren Raum. Sind sie weg,
bleibt ihre rote Form zurück.

- **Zuhause** zeigt die ganze Wohnung, eine Zahl und den ersten Raum, der noch fehlt.
- **Fotos** stehen dort, wo man prüft (Ergebnis, Liste, Sache). Der Grundriss zeigt immer das Modell.
- **Ein Raum allein** (`RoomFrame`): auf der Raumseite eingerichtet und antippbar, auf der Seite einer Sache nur dieses Stück
  kräftig und der Rest blass (hier steht es), in der leeren Liste alles blass (kommt noch).
- **Eine laute Stelle je Seite**, ein Hauptknopf unten, sonst Zeilen mit feinen Linien.
- **Bewegung** nur mit Sinn: Möbel kommen nacheinander in den Raum, betroffene Sachen blenden zur roten Form.

## Farbe
| Farbe | Hell | Dunkel | Bedeutung |
|---|---|---|---|
| Seite | `#FFFFFF` | `#0B0F15` | überall |
| Blau | `#1F4E8C` | `#8FB6EA` | ist in der Liste; alles zum Antippen |
| Rot | `#C22F25` | `#FF9A8F` | weg oder beschädigt, sonst nirgends |
| Wand / Boden | `#DDE6F1` / `#F0F4F9` | `#263649` / `#182230` | nur im Modell |

Schrift: Systemschrift. Werte stehen als `Tone` in `Sources/Plan.swift`.

## Verbote
- Kein Rot für Warnungen, Preise oder Werbung.
- Kein Urteil, ob die Versicherungssumme reicht. Kein „Versicherungswert“, kein „Gutachten“.
- Geschätztes nie als genaue Zahl; Unsicheres nie ungefragt übernehmen.
- Keine Karten, Schatten unter Flächen, Verläufe, Ringe oder Ampeln. Kein schwebender Kamera-Knopf.
- Berechnete Bilder nie als echtes Foto ausgeben; das Beispiel trägt das Wort „Beispiel“.
- Keine fremden Möbelbilder. Neue Formen entstehen mit `tools/bilder` und heißen im Proxy genauso (`SHAPES`).
- Liste, PDF, Schadensakte und Sicherung kommen nie hinter die Bezahlschranke.
