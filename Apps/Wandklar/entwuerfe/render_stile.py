#!/usr/bin/env python3
"""Bilder der Entwürfe für Prüfer (Claude-Unter-Agent, Astra): stile/bilder/*.png aus stile/frage.json.
  bildschirm-<n>.png : 5 Varianten eines Bildschirms nebeneinander im Grundstil Platz 1
  stile.png          : Start und Befund (Platz 1) in allen 5 Grundstilen
  grau-<n>.png       : Marktführer links, Platz 1 rechts, in Graustufen (Gegenprobe 17:30)
  platz1.png         : alle 7 Platz-1-Bildschirme (für den Vergleich mit anderen Apps, 18:15 B)
Aufruf: python3 Apps/Wandklar/entwuerfe/render_stile.py  (Playwright + Chromium)
"""
import json, pathlib
import subprocess

D = pathlib.Path(__file__).with_name("stile")
F = json.loads((D / "frage.json").read_text())
OUT = D / "bilder"; OUT.mkdir(exist_ok=True)
FONTS = "".join(s["fonts"] for s in F["stile"])

def css(vars_):
    return ":root{" + ";".join(f"{k}:{v}" for k, v in vars_.items()) + "}"

def sheet(cells, vars_, gray=False):
    figs = "".join(f'<figure><div>{h}</div><figcaption>{c}</figcaption></figure>' for c, h in cells)
    return (f'<!doctype html><html><head><meta charset="utf-8">{FONTS}<style>{css(vars_)}body{{margin:0;padding:20px;background:#9a9a9a;'
            f'display:flex;gap:20px;font:600 18px sans-serif;width:max-content{";filter:grayscale(1)" if gray else ""}}}figure{{margin:0}}'
            f'figcaption{{background:#fff;padding:8px;width:390px;box-sizing:border-box}}</style></head><body>{figs}</body></html>')

JOBS = []
def shot(page, html, name):
    h = OUT / (name[:-4] + ".html"); h.write_text(html, encoding="utf-8"); JOBS.append((str(h), str(OUT / name)))

if True:
    page = None
    v0 = F["stile"][0]["vars"]
    for n, bs in enumerate(F["bildschirme"], 1):
        cells = [(f'{i+1}. {v["name"]}' + (" [MARKTFÜHRER]" if v["marke"] == "marktfuehrer" else ""), v["html"]) for i, v in enumerate(bs["varianten"])]
        shot(page, sheet(cells, v0), f"bildschirm-{n}.png")
        mf = next(v for v in bs["varianten"] if v["marke"] == "marktfuehrer")
        e1 = next(v for v in bs["varianten"] if v["marke"] == "empfehlung")
        shot(page, sheet([("A", mf["html"]), ("B", e1["html"])], v0, gray=True), f"grau-{n}.png")
    start = next(v for v in F["bildschirme"][0]["varianten"] if v["marke"] == "empfehlung")["html"]
    bef = next(v for v in F["bildschirme"][4]["varianten"] if v["marke"] == "empfehlung")["html"]
    for i, s in enumerate(F["stile"], 1):
        shot(page, sheet([(f'Stil {i}: {s["name"]} – Start', start), (f'Stil {i}: {s["name"]} – Befund', bef)], s["vars"]), f"stil-{i}.png")
    p1 = [(bs["titel"], next(v for v in bs["varianten"] if v["marke"] == "empfehlung")["html"]) for bs in F["bildschirme"]]
    shot(page, sheet(p1, v0), "platz1.png")
NODE = """const {chromium}=require('playwright');(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:2100,height:960}});
for(const [h,o] of JSON.parse(process.argv[1])){await p.goto('file://'+h,{waitUntil:'networkidle'});await p.waitForTimeout(300);await p.screenshot({path:o,fullPage:true});}
await b.close();})();"""
subprocess.run(["node", "-e", NODE, json.dumps(JOBS)], check=True)
for h, _ in JOBS: pathlib.Path(h).unlink()
print(sorted(x.name for x in OUT.iterdir()))
