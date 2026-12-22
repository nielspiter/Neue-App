#!/usr/bin/env python3
"""Erzeugt Sources/Astro/SeriesData.swift (Planeten: gekürzte VSOP87-Reihen, Mond: verbesserte Brownsche Mondtheorie).

Quelle der gekürzten Reihen: Astronomy Engine (Don Cross, MIT-Lizenz), astronomy.py 2.1.19.
Aufruf: python3 tools/reihen.py <Pfad zu astronomy.py>
"""
import ast, pathlib, re, sys

src = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8")
out = pathlib.Path(__file__).resolve().parent.parent / "Sources/Astro/SeriesData.swift"

block = src[src.index("_vsop: List[_vsop_model_t] = ["):src.index("def _VsopFormula")]
block = block.split("=", 1)[1]
block = re.sub(r"#.*", "", block)
for name in ("_vsop_model_t", "_vsop_formula_t", "_vsop_series_t"):
    block = block.replace(name, "")
models = ast.literal_eval(block.strip())
names = ["mercury", "venus", "earth", "mars", "jupiter", "saturn", "uranus", "neptune"]
assert len(models) == 8

moon_src = src[src.index("def _CalcMoon"):src.index("def GeoMoon")]
sol = [[float(x) for x in m.split(",")] for m in re.findall(r"# AddSol\(([^)]*)\)", moon_src)]
assert len(sol) > 80, len(sol)


def num(x):
    s = f"{x:.11f}".rstrip("0").rstrip(".")
    return s if s not in ("-0", "") else "0"


L = ["// Automatisch erzeugt von tools/reihen.py – nicht von Hand ändern.",
     "// Planeten: VSOP87 (Bretagnon & Francou), gekürzt; Mond: „Improved Lunar Ephemeris“ (Brown), nach Montenbruck & Pfleger.",
     "// Die gekürzten Reihen stammen aus Astronomy Engine, Copyright (c) 2019-2023 Don Cross, MIT-Lizenz (Text: Resources/Lizenzen.txt).",
     "",
     "enum SeriesData {",
     "    /// Je Planet 3 Größen (Länge, Breite, Abstand), je Größe Potenzen der Zeit, je Potenz Dreiergruppen (Weite, Phase, Frequenz).",
     "    static let planets: [String: [[[Double]]]] = [" + ", ".join(f'"{n}": {n}' for n in names) + "]", ""]
count = 0
for n, m in zip(names, models):
    L.append(f"    static let {n}: [[[Double]]] = [")
    for formula in m:
        L.append("        [")
        series_list = formula if isinstance(formula, (list, tuple)) else [formula]
        for series in series_list:
            terms = [t for t in series]
            count += len(terms)
            flat = [num(v) for t in terms for v in t]
            L.append("            [")
            for i in range(0, len(flat), 9):
                L.append("                " + ", ".join(flat[i:i + 9]) + ",")
            L.append("            ],")
        L.append("        ],")
    L.append("    ]")
L.append("")
L.append("    /// Mond: Länge, Breite-Hilfswinkel, Breitenfaktor, Parallaxe (Bogensekunden) und Vielfache von l, l', F, D.")
L.append("    static let moon: [Double] = [")
for t in sol:
    L.append("        " + ", ".join(num(v) for v in t) + ",")
L.append("    ]")
L.append("}")
out.write_text("\n".join(L) + "\n", encoding="utf-8")
print("Planeten-Glieder:", count, "Mond-Glieder:", len(sol))
