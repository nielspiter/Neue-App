# -*- coding: utf-8 -*-
"""Hintergrund-Prüfung der Grundstile (Auftrag Inhaber 14.12.2026: kein Beige/Creme/Sand/Elfenbein/warmes Off-White).

Regel (Sperre): Helligkeit (HSV-Wert) ≥ 85 % UND warmer Farbton (15°–75°) UND HSV-Sättigung 3–35 % → GESPERRT
(z. B. #F4F0E6 = 6 %, #FAF7F0 = 4 %). Die Untergrenze liegt bewusst unter den 5 % des Auftrags, damit auch fast weiße Creme-Töne fallen.
Zusätzlich: warmer Farbton mit HSV-Sättigung 1–3 % → Warnung. Geprüft werden Hintergrund (--bg) und Fläche (--surf),
hell und dunkel. Außerdem Akzent: Petrol/Türkis (Farbton 165°–200°, Sättigung > 25 %) → GESPERRT (Marktführer-Farbe).
Aufruf: python3 pruefe_hintergrund.py  → schreibt hintergrund-pruefung.md und gibt Exit-Code 1 bei einer Sperre.
"""
import colorsys, json, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))

def hsl(hexs):
    h = hexs.lstrip("#")
    r, g, b = (int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))
    hh, ss, vv = colorsys.rgb_to_hsv(r, g, b)
    return hh * 360, ss * 100, vv * 100

def urteil_grund(hexs):
    h, s, l = hsl(hexs)
    warm = 15 <= h <= 75
    if l >= 85 and warm and 3 <= s <= 35:
        return "GESPERRT (Beige/Creme)"
    if l >= 85 and warm and s >= 1:
        return "Warnung (leicht warm)"
    return "ok"

def urteil_akzent(hexs):
    h, s, l = hsl(hexs)
    return "GESPERRT (Petrol/Türkis)" if 165 <= h <= 200 and s > 25 else "ok"

def main():
    d = json.load(open(os.path.join(HERE, "entwuerfe.json"), encoding="utf-8"))
    rows, bad = [], False
    for st in d["stile"]:
        for modus, v in (("hell", st["vars"]), ("dunkel", st["dark"])):
            for k in ("--bg", "--surf"):
                h, s, l = hsl(v[k])
                u = urteil_grund(v[k])
                bad |= u.startswith("GESPERRT")
                rows.append(f"| {st['name']} | {modus} | {k} | `{v[k]}` | {h:.0f}° | {s:.0f} % | {l:.0f} % | {u} |")
            h, s, l = hsl(v["--ac"])
            u = urteil_akzent(v["--ac"])
            bad |= u.startswith("GESPERRT")
            rows.append(f"| {st['name']} | {modus} | --ac | `{v['--ac']}` | {h:.0f}° | {s:.0f} % | {l:.0f} % | {u} |")
    # Gegenprobe: die Regel muss bekannte Beigetöne sperren
    probe = [(x, urteil_grund(x)) for x in ("#F4F0E6", "#FAF7F0", "#F5F1E8", "#FFFDF8", "#FFFFFF", "#F2F4F6")]
    L = ["# Hintergrund-Prüfung der Grundstile", "", "Erzeugt von `pruefe_hintergrund.py` (Regel im Kopf des Skripts).", "",
         "| Stil | Modus | Wert | Hex | Farbton | Sättigung (HSV) | Helligkeit (HSV) | Urteil |", "|---|---|---|---|---|---|---|---|"] + rows + [
         "", "Gegenprobe der Regel: " + " · ".join(f"`{x}` → {u}" for x, u in probe), "",
         f"**Ergebnis:** {'mindestens eine Sperre' if bad else 'alle Hintergründe neutral/kühl, kein Beige, kein Petrol-Akzent'}.", ""]
    open(os.path.join(HERE, "hintergrund-pruefung.md"), "w", encoding="utf-8").write("\n".join(L))
    print("\n".join(L))
    sys.exit(1 if bad else 0)

if __name__ == "__main__":
    main()
