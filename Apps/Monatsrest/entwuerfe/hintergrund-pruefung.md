# Hintergrund-Prüfung der Grundstile

Erzeugt von `pruefe_hintergrund.py` (Regel im Kopf des Skripts).

| Stil | Modus | Wert | Hex | Farbton | Sättigung (HSV) | Helligkeit (HSV) | Urteil |
|---|---|---|---|---|---|---|---|
| Frühlicht | hell | --bg | `#FFFFFF` | 0° | 0 % | 100 % | ok |
| Frühlicht | hell | --surf | `#F4F5F7` | 220° | 1 % | 97 % | ok |
| Frühlicht | hell | --ac | `#FF5A3C` | 9° | 76 % | 100 % | ok |
| Frühlicht | dunkel | --bg | `#0E0F12` | 225° | 22 % | 7 % | ok |
| Frühlicht | dunkel | --surf | `#1A1C21` | 223° | 21 % | 13 % | ok |
| Frühlicht | dunkel | --ac | `#FF6E52` | 10° | 68 % | 100 % | ok |
| Glashaus | hell | --bg | `#F2F4F6` | 210° | 2 % | 96 % | ok |
| Glashaus | hell | --surf | `#FFFFFF` | 0° | 0 % | 100 % | ok |
| Glashaus | hell | --ac | `#1E9E52` | 144° | 81 % | 62 % | ok |
| Glashaus | dunkel | --bg | `#0F1211` | 160° | 17 % | 7 % | ok |
| Glashaus | dunkel | --surf | `#1A1F1C` | 144° | 16 % | 12 % | ok |
| Glashaus | dunkel | --ac | `#3CC273` | 145° | 69 % | 76 % | ok |
| Himbeerluft | hell | --bg | `#FFFFFF` | 0° | 0 % | 100 % | ok |
| Himbeerluft | hell | --surf | `#F5F5F8` | 240° | 1 % | 97 % | ok |
| Himbeerluft | hell | --ac | `#E2336B` | 341° | 77 % | 89 % | ok |
| Himbeerluft | dunkel | --bg | `#100F13` | 255° | 21 % | 7 % | ok |
| Himbeerluft | dunkel | --surf | `#1C1B21` | 250° | 18 % | 13 % | ok |
| Himbeerluft | dunkel | --ac | `#FF5C8F` | 341° | 64 % | 100 % | ok |
| Kobaltluft | hell | --bg | `#F7F8FA` | 220° | 1 % | 98 % | ok |
| Kobaltluft | hell | --surf | `#FFFFFF` | 0° | 0 % | 100 % | ok |
| Kobaltluft | hell | --ac | `#2F5BEA` | 226° | 80 % | 92 % | ok |
| Kobaltluft | dunkel | --bg | `#0B0E14` | 220° | 45 % | 8 % | ok |
| Kobaltluft | dunkel | --surf | `#161A22` | 220° | 35 % | 13 % | ok |
| Kobaltluft | dunkel | --ac | `#6E8DFF` | 227° | 57 % | 100 % | ok |

Gegenprobe der Regel: `#F4F0E6` → GESPERRT (Beige/Creme) · `#FAF7F0` → GESPERRT (Beige/Creme) · `#F5F1E8` → GESPERRT (Beige/Creme) · `#FFFDF8` → Warnung (leicht warm) · `#FFFFFF` → ok · `#F2F4F6` → ok

**Ergebnis:** alle Hintergründe neutral/kühl, kein Beige, kein Petrol-Akzent.
