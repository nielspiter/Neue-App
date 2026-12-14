#!/usr/bin/env python3
"""Zieht Astras HTML-Entwürfe (frage-prio-design-vpn-entwurf-2) aus der Markdown-Antwort und baut je Entwurf
eine HTML-Datei in Astras Stil „Luftlinie“ und eine im eingebauten Grundstil „Stillgrau“.
Aufruf: python3 rendern.py <astra.md>   → astra/html/*.html, danach node render_astra.js"""
import re, sys, pathlib
HERE = pathlib.Path(__file__).parent
md = pathlib.Path(sys.argv[1]).read_text()
STILE = {
 'luftlinie': (":root{--bg:#FFFFFF;--fg:#19272E;--mute:#586972;--ac:#00736D;--ac2:#149E95;--warn:#B53B53;--on-ac:#FFFFFF;--card:#F3F7F8;"
               "--line:#DCE6E9;--hair:1px;--radius:16px;--stroke:1.5px;--font:'DM Sans',sans-serif;--font-head:'Manrope',sans-serif;--font-mono:ui-monospace,monospace}",
               "https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Manrope:wght@400;500;600;700&display=swap"),
 'stillgrau': (":root{--bg:#FFFFFF;--fg:#17181B;--mute:#6B7280;--ac:#17181B;--ac2:#A6D93A;--warn:#B3261E;--on-ac:#FFFFFF;--card:#F6F7F9;"
               "--line:#ECEDF0;--hair:1px;--radius:20px;--stroke:1.5px;--font:-apple-system,'Inter',system-ui,sans-serif;--font-head:-apple-system,'Inter',system-ui,sans-serif;--font-mono:'Azeret Mono',ui-monospace,monospace}",
               "https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&family=Azeret+Mono:wght@400&display=swap"),
}
teile = re.findall(r"^### (\d-[ab]) ([^\n]*)\n+```html\n(.*?)```", md, re.S | re.M)
out = HERE / 'html'; out.mkdir(exist_ok=True)
for k, titel, html in teile:
    for name, (css, font) in STILE.items():
        (out / f"{k}-{name}.html").write_text(
            f"<!doctype html><html lang=de><head><meta charset=utf-8><link rel=stylesheet href='{font}'>"
            f"<style>{css}body{{margin:0;background:#fff}}</style></head><body>{html}</body></html>")
print(len(teile), 'Entwürfe')
