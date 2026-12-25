"""Erzeugt Sources/HaarfeldPlaces.swift: 68 feste Plätze je Zone, gleichmäßig verteilt und nach Rang sortiert.
Die ersten 12, 24, 42 oder 68 Plätze ergeben die vier Stufen. Aufruf: python3 tools/haarfeld.py"""
import math, os, random

COUNT, TRIES = 68, 60

def places(zone):
    r = random.Random(4100 + zone)
    points = []
    while len(points) < COUNT:
        best, best_distance = None, -1.0
        for _ in range(TRIES):
            x, y = r.random(), r.random()
            if zone == 2 and math.hypot(x - 0.5, (y - 0.47) * 1.7) < 0.17:
                continue  # Mitte des Wirbels bleibt frei
            distance = min((math.hypot(x - a, (y - b) * 1.45) for a, b, _ in points), default=9)
            if distance > best_distance:
                best, best_distance = (x, y), distance
        points.append((*best, r.random()))
    return points

lines = ["// Erzeugt mit tools/haarfeld.py, nicht von Hand ändern.", "",
         "/// Plätze der Striche im Haarfeld: je Strich drei Werte (x, y, Streuung) von 0 bis 255, nach Rang sortiert.",
         "enum HaarfeldPlaces {"]
for index, name in enumerate(["hairline", "top", "crown"]):
    flat = [round(v * 255) for p in places(index) for v in p]
    lines.append(f"    static let {name}: [UInt8] = [")
    for start in range(0, len(flat), 24):
        lines.append("        " + ", ".join(map(str, flat[start:start + 24])) + ",")
    lines.append("    ]")
lines.append("}")
here = os.path.dirname(os.path.abspath(__file__))
open(os.path.join(here, "..", "Sources", "HaarfeldPlaces.swift"), "w").write("\n".join(lines) + "\n")
