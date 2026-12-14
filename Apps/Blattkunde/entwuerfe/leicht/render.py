#!/usr/bin/env python3
"""Rendert alle Entwürfe als PNG (bilder/<stil>/<bildschirm>.png) und je Stil eine Tafel (tafeln/<stil>.png).

Aufruf: python3 gen.py && python3 render.py [stil ...]
Nutzt Playwright aus Python; fehlt es dort, wird Playwright aus Node verwendet.
"""
import json
import os
import shutil
import subprocess
import sys
import tempfile

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)
sys.dont_write_bytecode = True
from gen import SCREENS  # noqa: E402

STILE = json.load(open(os.path.join(HIER, "stile.json"), encoding="utf-8"))["stile"]
SKALA = 0.6


def tafel_html(sid):
    st = STILE[sid]
    w, h = int(390 * SKALA), int(844 * SKALA)
    figs = "".join(f'<figure><img src="../bilder/{sid}/{k}.png" width="{w}" height="{h}"><figcaption>{t}</figcaption></figure>'
                   for k, t, _, _ in SCREENS)
    return ('<!doctype html><html><head><meta charset="utf-8"><style>'
            'body{margin:0;padding:40px 48px 48px;background:#EEF0F3;font-family:-apple-system,"SF Pro Text",Inter,sans-serif;width:max-content}'
            'h1{font-weight:600;font-size:24px;margin:0 0 4px;color:#111}p{color:#6B7280;margin:0 0 24px;font-size:14px}'
            '.r{display:flex;gap:24px}figure{margin:0}img{display:block;border-radius:22px;box-shadow:0 4px 16px rgba(0,0,0,.06)}'
            'figcaption{font-size:13px;color:#6B7280;margin-top:10px}</style></head><body>'
            f'<h1>Sepalio · {st["name"]}</h1><p>{st["idee"]}</p><div class="r">{figs}</div></body></html>')


def auftraege(stile):
    jobs = []
    os.makedirs(os.path.join(HIER, "tafeln"), exist_ok=True)
    for sid in stile:
        os.makedirs(os.path.join(HIER, "bilder", sid), exist_ok=True)
        for k, _, _, _ in SCREENS:
            jobs.append({"src": os.path.join(HIER, sid, f"{k}.html"),
                         "out": os.path.join(HIER, "bilder", sid, f"{k}.png"), "w": 390, "h": 844, "full": False})
    tafeln = []
    for sid in stile:
        p = os.path.join(HIER, "tafeln", f"_{sid}.html")
        with open(p, "w", encoding="utf-8") as f:
            f.write(tafel_html(sid))
        tafeln.append({"src": p, "out": os.path.join(HIER, "tafeln", f"{sid}.png"), "w": 800, "h": 600, "full": True})
    return jobs, tafeln


def mit_python(jobs):
    from playwright.sync_api import sync_playwright
    with sync_playwright() as pw:
        b = pw.chromium.launch()
        for j in jobs:
            pg = b.new_page(viewport={"width": j["w"], "height": j["h"]}, device_scale_factor=1)
            pg.goto("file://" + j["src"])
            pg.wait_for_timeout(150)
            pg.screenshot(path=j["out"], full_page=j["full"])
            pg.close()
        b.close()


NODE = """
const {chromium}=require('playwright');const jobs=JSON.parse(process.argv[2]);
(async()=>{const b=await chromium.launch();for(const j of jobs){const p=await b.newPage({viewport:{width:j.w,height:j.h},deviceScaleFactor:1});
await p.goto('file://'+j.src);await p.waitForTimeout(150);await p.screenshot({path:j.out,fullPage:j.full});await p.close();}
await b.close();})();
"""


def mit_node(jobs):
    root = subprocess.run(["npm", "root", "-g"], capture_output=True, text=True).stdout.strip()
    env = dict(os.environ, NODE_PATH=root)
    with tempfile.TemporaryDirectory() as t:
        js = os.path.join(t, "r.js")
        open(js, "w").write(NODE)
        subprocess.run(["node", js, json.dumps(jobs)], check=True, env=env)


def main():
    stile = sys.argv[1:] or list(STILE)
    jobs, tafeln = auftraege(stile)
    try:
        import playwright  # noqa: F401
        lauf = mit_python
    except ImportError:
        if not shutil.which("node"):
            sys.exit("Playwright fehlt (weder Python noch Node).")
        lauf = mit_node
    lauf(jobs)
    lauf(tafeln)
    for t in tafeln:
        os.remove(t["src"])
    print("Fertig:", ", ".join(os.path.relpath(t["out"], HIER) for t in tafeln))


if __name__ == "__main__":
    main()
