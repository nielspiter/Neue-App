#!/usr/bin/env python3
"""Schreibt je Stil und Variante eine HTML-Datei nach _tmp/ und ruft render.js (Playwright/Node) für die PNGs.
Ausgabe: bilder/<stil>/<bildschirm>-<n>.png, grau/<bildschirm>-<marke>.png (Graustufen-Gegenprobe)."""
import json, os, sys, subprocess
H = os.path.dirname(os.path.abspath(__file__))
stile = {s["id"]: s for s in json.load(open(f"{H}/stile.json"))}
bs = json.load(open(f"{H}/bildschirme.json"))
want = sys.argv[1:] or list(stile)
def doc(stil, html, grau=False):
    v = ";".join(f"{k}:{x}" for k, x in stil["vars"].items())
    g = "filter:grayscale(1);" if grau else ""
    return (f'<!doctype html><html><head><meta charset="utf-8"><link rel="stylesheet" href="{stil["fonts"]}">'
            f'<style>:root{{{v}}}body{{margin:0;{g}}}</style></head><body>{html}</body></html>')
jobs = []
os.makedirs(f"{H}/_tmp", exist_ok=True)
for sid in want:
    os.makedirs(f"{H}/bilder/{sid}", exist_ok=True)
    for s in bs:
        for i, v in enumerate(s["varianten"]):
            f = f"{H}/_tmp/{sid}-{s['id']}-{i}.html"; open(f, "w").write(doc(stile[sid], v["html"]))
            jobs.append([f, f"{H}/bilder/{sid}/{s['id']}-{i}.png"])
os.makedirs(f"{H}/grau", exist_ok=True)
for s in bs:
    for v in s["varianten"]:
        if v["marke"]:
            f = f"{H}/_tmp/grau-{s['id']}-{v['marke']}.html"; open(f, "w").write(doc(stile["inventar"], v["html"], True))
            jobs.append([f, f"{H}/grau/{s['id']}-{v['marke']}.png"])
json.dump(jobs, open(f"{H}/_tmp/jobs.json", "w"))
subprocess.run(["node", f"{H}/render.js", f"{H}/_tmp/jobs.json"], check=True)
