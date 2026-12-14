#!/usr/bin/env python3
"""Drei eigene App-Symbole (Claude) für die Namensrunde, SVG 1024. Render: node ../entwuerfe/alt/v1/render.js"""
import json, os
H = os.path.dirname(os.path.abspath(__file__))
S = {
 # 1 Beleg-Etikett: Herbarbogen-Ecke mit Klebestreifen über einem Blattstiel, Etikett-Rechteck unten rechts
 "beleg": '<rect width="1024" height="1024" fill="#E9ECEA"/><path d="M300 860V420" stroke="#16191B" stroke-width="34" stroke-linecap="round"/>'
          '<path d="M300 430C170 380 140 220 230 150c60 120 120 160 70 280zM300 430c130-50 160-210 70-280-60 120-120 160-70 280z" fill="none" stroke="#16191B" stroke-width="30" stroke-linejoin="round"/>'
          '<rect x="210" y="600" width="190" height="56" fill="#C99A2E" opacity=".8" transform="rotate(-10 305 628)"/>'
          '<rect x="520" y="640" width="380" height="250" fill="#F7F8F6" stroke="#16191B" stroke-width="16"/><rect x="560" y="690" width="120" height="30" fill="#5B37C8"/><rect x="560" y="750" width="290" height="22" fill="#16191B"/><rect x="560" y="800" width="200" height="22" fill="#596066"/>',
 # 2 Lupe über Blattadern: Blatt im Lupenkreis, Griff als Stiel (Bestimmen = genau hinsehen)
 "lupe": '<rect width="1024" height="1024" fill="#5B37C8"/><circle cx="450" cy="430" r="260" fill="#E9ECEA"/><circle cx="450" cy="430" r="260" fill="none" stroke="#16191B" stroke-width="40"/>'
         '<path d="M640 620L860 840" stroke="#16191B" stroke-width="90" stroke-linecap="square"/>'
         '<path d="M450 610V260M450 330l-90-60M450 400l-120-70M450 470l-110-50M450 330l90-60M450 400l120-70M450 470l110-50" stroke="#16191B" stroke-width="22" stroke-linecap="round"/>',
 # 3 Merkmal-Pfeil: großes Blatt-Umriss, ein Pfeil mit Ziffer 1 zeigt auf den Rand (erkannt an …)
 "merkmal": '<rect width="1024" height="1024" fill="#16191B"/><path d="M380 880V700M380 700C180 640 140 380 300 200c140 40 260 220 80 500zM380 700c180-40 300-260 220-460" fill="none" stroke="#E9ECEA" stroke-width="34" stroke-linejoin="round"/>'
            '<path d="M640 300H860" stroke="#C99A2E" stroke-width="26"/><path d="M640 300l-120 60" stroke="#C99A2E" stroke-width="26"/><circle cx="860" cy="300" r="70" fill="#C99A2E"/><text x="860" y="330" font-size="90" font-family="monospace" font-weight="700" text-anchor="middle" fill="#16191B">1</text>',
}
jobs = []
os.makedirs(f"{H}/_tmp", exist_ok=True)
for k, v in S.items():
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">{v}</svg>'
    open(f"{H}/symbol-claude-{k}.svg", "w").write(svg)
    html = (f'<html><body style="margin:0;background:#888;display:flex;gap:30px;align-items:center;padding:20px">'
            f'<div style="width:300px;height:300px;border-radius:66px;overflow:hidden">{svg}</div>'
            f'<div style="width:60px;height:60px;border-radius:13px;overflow:hidden">{svg}</div></body></html>')
    f = f"{H}/_tmp/{k}.html"; open(f, "w").write(html); jobs.append([f, f"{H}/symbol-claude-{k}.png"])
json.dump(jobs, open(f"{H}/_tmp/jobs.json", "w"))
os.system(f"node {H}/../entwuerfe/alt/v1/render.js {H}/_tmp/jobs.json")
