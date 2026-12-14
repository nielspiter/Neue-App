# Prüfung der Grundstile (automatisch, stile.py)

Regeln: kein `--bg`/`--card` im Beige-Bereich (HSL Farbton 20–60°, Sättigung 5–35 %, Helligkeit > 85 %); `--fg` auf `--bg` ≥ 7:1.
Zusätzlich gemessen: `--fg` auf `--card`, `--mute` auf `--bg`/`--card`, `--ac` auf `--bg`, `--onac` auf `--ac`.

| Stil | --bg (HSL) | --card (HSL) | Beige? | fg/bg | fg/card | mute/bg | mute/card | ac/bg | onac/ac | Ergebnis |
|---|---|---|---|---|---|---|---|---|---|---|
| Weißraum | #FFFFFF (0°/0%/100%) | #F5F6F8 (220°/18%/97%) | nein | 18,8 | 17,4 | 7,9 | 7,3 | 7,0 | 7,0 | bestanden |
| Gletscher | #F1F4F7 (210°/27%/96%) | #FFFFFF (0°/0%/100%) | nein | 16,7 | 18,5 | 7,2 | 7,9 | 7,6 | 8,4 | bestanden |
| Lagune | #FFFFFF (0°/0%/100%) | #F1F7F8 (189°/33%/96%) | nein | 17,8 | 16,4 | 7,8 | 7,2 | 7,6 | 7,6 | bestanden |
| Grafit | #F5F6F7 (210°/11%/96%) | #FFFFFF (0°/0%/100%) | nein | 17,2 | 18,6 | 7,6 | 8,2 | 16,3 | 17,6 | bestanden |

Gesamt: alle 4 Grundstile bestanden.
Hinweis: Der Akzent wird als Text nur für Hervorhebungen genutzt; tragende Lesetexte stehen in --fg oder --mute (≥ 7:1).
