# Bildnachweise Leichtraum

Die vier Beispielbilder sind mit KI erzeugt (OpenAI), Dezember 2026. Es sind keine Fotos echter Wohnungen und kein echter Vorher-Nachher-Erfolg:
ohne Personen, Marken oder lesbare Unterlagen. Lizenzpflichtige Bilder sind nicht enthalten.

| Datei | Was es zeigt | Quelle, Lizenz |
|---|---|---|
| `Resources/demo-scan.jpg` | volle Zimmerecke (Einstieg, Beispiel-Ergebnis); Stuhlbezug, Helligkeit und Farbton an das Nachher-Bild angeglichen (`tools/angleichen.py`) | Beispielbild, mit KI erzeugt (OpenAI), Dezember 2026 |
| `Resources/demo-ecke-nachher.jpg` | dieselbe Ecke, aufgeräumt; Hemd und Pullover gefaltet auf dem Stuhl; Helligkeit und Farbton angeglichen | Beispielbild, mit KI erzeugt (OpenAI), Dezember 2026 |
| `Resources/demo-schublade-vorher.jpg` | volle Küchenschublade (Bezahlseite, erster Start) | Beispielbild, mit KI erzeugt (OpenAI), Dezember 2026 |
| `Resources/demo-schublade-nachher.jpg` | dieselbe Schublade, aufgeräumt (Bezahlseite) | Beispielbild, mit KI erzeugt (OpenAI), Dezember 2026 |
| `Resources/ding-*.png` (11) | Dinge aus den beiden Vorher-Bildern, freigestellt, Kanten geglättet, bei den zwei Pullovern weich; der helle Strickpullover in der Belichtung angehoben; Schraubenzieher nachgezogen (`tools/freisteller.py`) | Ausschnitte der Beispielbilder oben, mit KI erzeugt (OpenAI), Dezember 2026 |
| `Resources/zone-stuhl.png` | der volle Stuhl aus `demo-scan.jpg`, freigestellt (Seite „Heute“, neue Gestaltung, nur in den Beispieldaten) | Ausschnitt des Beispielbilds oben, mit KI erzeugt (OpenAI), Dezember 2026 |
| `Resources/Assets.xcassets/AppIcon` | drei Streifen auf Gelb | selbst gezeichnet (`icon_motif.py`) |

Beispielbilder tragen in der App das Wort „Beispiel“. Die Lage der Zonen und Dinge darauf steht in `Resources/DemoPlan.json`,
`DemoDrawer.json` und den englischen Fassungen (`-en`), in Prozent des Fotos.
