#!/usr/bin/env python3
"""Astras Entwürfe (bericht.md, Lauf frage-design-paket-entwurf-1) in einzelne HTML-Dateien mit Astras Grundstil „Zweischlag“ legen."""
import re, os
H = os.path.dirname(os.path.abspath(__file__))
t = open(f"{H}/bericht.md", encoding="utf-8").read()
vars_ = dict(re.findall(r"^\s*(--[a-z0-9-]+):\s*([^;]+);", t.split("## 2.")[0], re.M))
root = ";".join(f"{k}:{v}" for k, v in vars_.items()).replace('"', "'")
fonts = '<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@600;700&family=IBM+Plex+Sans:wght@400;500;600;700&display=swap">'
os.makedirs(f"{H}/screens", exist_ok=True)
for m in re.finditer(r"^### (\d-[ab]) ([^:\n]+):[^\n]*\n(.*?)```html\n(.*?)```", t, re.M | re.S):
    sid, name, _, html = m.groups()
    open(f"{H}/screens/{sid}.html", "w", encoding="utf-8").write(
        f'<!doctype html><html><head><meta charset="utf-8">{fonts}<style>*{{box-sizing:border-box;margin:0;padding:0}}body{{margin:0}}</style></head>'
        f'<body><div style="{root}">{html}</div></body></html>')
    print(sid, name)
