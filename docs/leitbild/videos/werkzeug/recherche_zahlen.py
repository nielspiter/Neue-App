#!/usr/bin/env python3
"""Trägt die Zahl der ausgewerteten Videos je Ordner in koordination/projektseite/recherche.json ein. Aufruf: recherche_zahlen.py <repo-wurzel>"""
import json, os, sys, glob
R = sys.argv[1]; p = os.path.join(R, "koordination/projektseite/recherche.json")
j = json.load(open(p))
for k, v in j.items():
    o = v.get("ordner")
    if o:
        v["videos"] = len(glob.glob(os.path.join(R, "docs/leitbild/videos", o, "video-*.md")))
json.dump(j, open(p, "w"), ensure_ascii=False, indent=1)
print(sum(v.get("videos", 0) for v in j.values()), "Videos in recherche.json")
