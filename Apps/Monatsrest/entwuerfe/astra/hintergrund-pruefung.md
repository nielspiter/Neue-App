# Hintergrund-Prüfung: Astras Grundstile (Runde 2)

Mit den Regeln aus `../pruefe_hintergrund.py` (`urteil_grund`, `urteil_akzent`). Astra liefert nur hell (kein Dunkelmodus) und nennt die Fläche `--card` statt `--surf`; geprüft zusätzlich `--tint`.

| Stil | Wert | Hex | Farbton | Sättigung (HSV) | Helligkeit (HSV) | Urteil |
|---|---|---|---|---|---|---|
| Tagspur | --bg | `#FFFFFF` | 0° | 0 % | 100 % | ok |
| Tagspur | --card | `#F6F7FB` | 228° | 2 % | 98 % | ok |
| Tagspur | --tint | `#F2EFFF` | 251° | 6 % | 100 % | ok |
| Tagspur | --ac | `#6542CE` | 255° | 68 % | 81 % | ok |
| Höhenluft | --bg | `#F5F7FA` | 216° | 2 % | 98 % | ok |
| Höhenluft | --card | `#FFFFFF` | 0° | 0 % | 100 % | ok |
| Höhenluft | --tint | `#E7F3EB` | 140° | 5 % | 95 % | ok |
| Höhenluft | --ac | `#287443` | 141° | 66 % | 45 % | ok · Hinweis: Grün (Inhaber-Regel: kein Grün als Grundton) |
| Freizeile | --bg | `#FFFFFF` | 0° | 0 % | 100 % | ok |
| Freizeile | --card | `#F7F8FC` | 228° | 2 % | 99 % | ok |
| Freizeile | --tint | `#FCEEF5` | 330° | 6 % | 99 % | ok |
| Freizeile | --ac | `#BB2864` | 336° | 79 % | 73 % | ok |

**Ergebnis:** keine Beige-/Creme-Sperre, kein Petrol-Akzent.
