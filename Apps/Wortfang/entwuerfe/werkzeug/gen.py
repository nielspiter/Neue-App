"""Erzeugt quellen/*.html (je Variante, mit Empfehlungs-Stil), stile.json und daten.json.
Aufruf: python3 gen.py   (aus diesem Ordner)"""
import json, os, sys
sys.path.insert(0, os.path.dirname(__file__))
from stile import STILE
from bildschirme_a import S as SA
try:
    from bildschirme_b import S as SB_
except ImportError:
    SB_ = {}

HIER = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.dirname(HIER)
ORDER = ["heute", "runde", "fangen", "szenen", "woerter", "ich", "bezahl"]
S = {**SA, **SB_}

def varblock(st, sel=":root"):
    return sel + "{" + ";".join(f"{k}:{v}" for k, v in st["vars"].items()) + "}"

def fragment(key, i, v):
    p = f"w{ORDER.index(key) + 1}{i + 1}"
    css = v["css"].replace("@@", p)
    body = v["body"].replace("@@", p)
    return f'<div class="{p}r"><style>{css}</style>{body}</div>'

def page(st, frag, title):
    return (f'<!doctype html><html lang="de"><head><meta charset="utf-8"><title>{title}</title>{st["fonts"]}'
            f'<style>{varblock(st)}html,body{{margin:0;background:#888}}</style></head><body>{frag}</body></html>')

def main():
    rec = next(s for s in STILE if s["marke"] == "empfehlung")
    os.makedirs(f"{OUT}/quellen", exist_ok=True)
    daten = []
    for key in ORDER:
        if key not in S:
            continue
        scr = S[key]
        vs = []
        for i, v in enumerate(scr["varianten"]):
            fr = fragment(key, i, v)
            name = f"{key}-{i + 1}"
            with open(f"{OUT}/quellen/{name}.html", "w") as f:
                f.write(page(rec, fr, f"Wortfang · {scr['titel']} · {v['name']}"))
            vs.append({"datei": name, "name": v["name"], "text": v["text"], "marke": v["marke"], "html": fr, "bytes": len(fr.encode())})
        daten.append({"key": key, "titel": scr["titel"], "varianten": vs})
    # Stil-Vorschau: Startbildschirm-Empfehlung in jedem Stil
    heute = S["heute"]["varianten"]
    ei = next(i for i, v in enumerate(heute) if v["marke"] == "empfehlung")
    for n, st in enumerate(STILE, 1):
        with open(f"{OUT}/quellen/stil-{n}.html", "w") as f:
            f.write(page(st, fragment("heute", ei, heute[ei]), f"Wortfang · Stil {st['name']}"))
    with open(f"{OUT}/stile.json", "w") as f:
        json.dump(STILE, f, ensure_ascii=False, indent=1)
    with open(f"{HIER}/daten.json", "w") as f:
        json.dump(daten, f, ensure_ascii=False, indent=1)
    for d in daten:
        print(d["key"], [v["bytes"] for v in d["varianten"]])

main()
