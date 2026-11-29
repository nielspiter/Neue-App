# Bewertung Modellvergleich Rotstift und Wiederwert (28.11.2026)

Lauf: 26 Fälle × 5 Varianten = 130 Auswertungen, 2,57 € (Grenze 3 €). Das Urteil hat der Test-Strang von Hand gefällt. Rotstift
wurde gegen die festgelegten Fehler der künstlichen Seiten geprüft, Wiederwert gegen das Foto. Belege je Fall:
[direktvergleich/Wiederwert](../direktvergleich/Wiederwert/README.md),
[direktvergleich/Rotstift](../direktvergleich/Rotstift/README.md).

## Ergebnis

| Variante | Wiederwert (11): richtig / teilweise / falsch | Cent je Auswertung | Rotstift (15): richtig / teilweise / falsch | Cent je Auswertung |
| --- | --- | --- | --- | --- |
| A heute: gpt-5.4-mini, auto, 1280 px | 5 / 3 / 3 | 0,36 | 12 / 1 / 2 | 0,41 |
| B nur schärfer: mini, high, 2048 px | 5 / 3 / 3 | 0,39 | 12 / 2 / 1 | 0,52 |
| C gpt-6.1-terra, high, 2048 px | 8 / 2 / 1 | 0,58 | 12 / 3 / 0 | 0,81 |
| D gpt-6.2-astra, high, 2048 px | 9 / 1 / 1 | 4,60 | 14 / 1 / 0 | 6,51 |
| E astra ohne Rezept (Laienfrage) | 11 / 0 / 0 | 2,70 | 14 / 1 / 0 | 2,58 |

## Woran liegt die Schwäche?

1. **Hauptsächlich am Modell.** Das heutige mini-Modell erfindet bei Wiederwert Echtleder, übersieht sichtbare Abnutzung und
   macht aus einem Ausschnitt ein Shirt. Bei Rotstift liest es längere Handschrift „glatt“: Es schreibt die Fehler des Kindes
   schon richtig ab und übersieht sie deshalb (Aufsatz, kleine Schrift). Mit gpt-6.1-terra verschwinden fast alle diese
   Fehler, bei rund 1,6- bis 2-fachen Kosten (0,6 bis 0,8 Cent je Auswertung).
2. **Nicht an der Bildschärfe.** Bei gleichem Modell bringen high und 2048 px fast nichts (A gegen B). Sie kosten wenig mehr.
   Zusammen mit einem stärkeren Modell bleiben sie sinnvoll, weil kleine Schrift sonst unlesbar ist.
3. **Am Rezept liegt zweierlei.**
   - Wiederwert: Die Regel „nie eine Luxusmarke aus dem Stil raten“ greift zu hart. Terra und Astra lassen die Marke einer
     Hermès Kelly leer, obwohl der Staubbeutel mit dem H-Logo im Bild liegt, und schätzen 15 bis 80 €. Richtig wäre: Marke
     nennen, wenn ein Logo, eine Prägung oder ein Staubbeutel sie zeigt, und zugleich auf die Echtheitsprüfung hinweisen.
     Ein hängendes Preisschild („neu mit Etikett“) erkennt keine Variante.
   - Rotstift: Bei Texten packt das Rezept den ganzen Text in eine einzige „Aufgabe“ und gibt keine Liste der einzelnen Fehler
     aus. Die allgemeine KI zeigt dagegen den berichtigten Text mit fett markierten Stellen und erklärt jeden Fehler kurz. Das
     wirkt viel stärker, auch wenn beide dieselben Fehler finden. Das ist vermutlich der Kern dessen, was der Inhaber am iPhone
     gesehen hat.
4. **Die allgemeine KI ohne Rezept** liefert bei beiden Apps die nützlichsten Antworten: vorsichtige, ehrliche Hinweise,
   Prüfschritte und einen fertigen Anzeigentext. Sie hat aber keine feste Form, die die App anzeigen, speichern und prüfen kann.
   Bei fehlerfreien Texten schlägt sie Stiländerungen vor.

## Grenzen dieses Laufs

- Die Rotstift-Seiten sind künstlich: eine saubere Handschrift-Schrift und gerade Zeilen. Echte Fotos (Bleistift, Licht,
  Durchstreichungen) sind schwerer. Rechnen, Vokabeln und Sachfragen lösten hier alle Varianten richtig.
- Wiederwert hatte 11 Fälle mit Fotos aus dem Entwicklungssatz. Wiederholt wurde nichts, die Streuung je Fall ist also nicht
  gemessen.

## Empfehlung (Entscheidung des Inhabers, weil sie Geld kostet)

- **gpt-6.1-terra mit high und 2048 px** für Wiederwert und Rotstift. Die Kosten steigen von etwa 0,4 auf 0,6 bis 0,8 Cent je
  Auswertung, also rund 2 € mehr je 1.000 Auswertungen. Astra bringt nur wenig mehr und kostet etwa das Zehnfache.
- Rezepte nachschärfen, bevor ein teureres Modell bezahlt wird:
  - Rotstift: je Fehler eine Zeile (Stelle, richtig, kurze Erklärung) und den berichtigten Text mit markierten Stellen.
  - Wiederwert: eine sichtbare Markenprüfung (Logo, Staubbeutel, Etikett) und „neu mit Etikett“ bei hängendem Preisschild.
- Danach diesen Vergleich nur mit A, C und dem neuen Rezept auf C wiederholen (etwa 0,50 €).
