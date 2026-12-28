#!/usr/bin/env python3
"""Schreibt das Betrugs-Netz aus netz/regeln.py an seine zwei Orte: Sources/ScamRules.swift und den markierten Teil von
proxy/src/recipes/askhelper.ts. Mit --pruefen wird nur verglichen (Fehler, wenn etwas veraltet ist).
Aufruf aus dem Repo-Ordner: python3 Apps/Nachgefragt/netz/erzeugen.py"""
import json
import pathlib
import re
import sys

HERE = pathlib.Path(__file__).resolve().parent
APP = HERE.parent
REPO = APP.parent.parent
sys.path.insert(0, str(HERE))
sys.dont_write_bytecode = True
import regeln as R  # noqa: E402

UMLAUTS = {"ä": "ae?", "ö": "oe?", "ü": "ue?", "ß": "ss"}


def expand(pattern):
    for _ in range(4):
        pattern = re.sub(r"\{([A-Z]+)\}", lambda m: R.B[m.group(1)], pattern)
    pattern = re.sub(r"~(\d+)", r".{0,\1}", pattern)
    return "".join(UMLAUTS.get(c, c) for c in pattern)


def rules():
    signals = {}
    for name, spec in R.SIGNALS.items():
        signals[name] = {
            "sentence": spec["scope"] == "sentence",
            "any": [expand(p) for p in spec["any"]],
            "unless": [expand(p) for p in spec.get("unless", [])],
        }
    data = {
        "official": R.OFFICIAL, "signals": signals, "caution": R.CAUTION, "unclear": R.UNCLEAR, "reasons": R.REASONS,
        "assure": [expand(p) for p in R.ASSURE], "assureUnless": [expand(p) for p in R.ASSURE_UNLESS],
        "assureAlways": [expand(p) for p in R.ASSURE_ALWAYS], "repeats": [expand(p) for p in R.REPEATS],
        "repeatsUnless": [expand(p) for p in R.REPEATS_UNLESS],
    }
    names = set(signals) | {"link", "url"}
    for combo in R.CAUTION + R.UNCLEAR:
        assert set(combo) <= names, combo
    for spec in signals.values():
        for pattern in spec["any"] + spec["unless"]:
            assert pattern.isascii() or set(c for c in pattern if not c.isascii()) <= set("€£"), pattern[:80]
            re.compile(pattern)
    return json.dumps(data, ensure_ascii=False)


def swift(text):
    assert '"###' not in text
    return (
        "// Erzeugt von netz/erzeugen.py aus netz/regeln.py. Nicht von Hand ändern.\n\n"
        "/// Regeln des festen Betrugs-Netzes als JSON; dieselben stehen im Rezept `askhelper` des Vermittlungs-Dienstes.\n"
        "enum ScamRules {\n    static let json = ###\"" + text + "\"###\n}\n"
    )


def typescript(text, old):
    start, end = "// <netz>\n", "// </netz>\n"
    head, rest = old.split(start)
    _, tail = rest.split(end)
    return head + start + "// Erzeugt von Apps/Nachgefragt/netz/erzeugen.py aus regeln.py. Nicht von Hand ändern.\nconst NET: Net = JSON.parse(" + json.dumps(text, ensure_ascii=False) + ");\n" + end + tail


if __name__ == "__main__":
    text = rules()
    recipe = REPO / "proxy/src/recipes/askhelper.ts"
    targets = {APP / "Sources/ScamRules.swift": swift(text), recipe: typescript(text, recipe.read_text(encoding="utf-8"))}
    stale = []
    for path, content in targets.items():
        if not path.exists() or path.read_text(encoding="utf-8") != content:
            stale.append(path.name)
            if "--pruefen" not in sys.argv:
                path.write_text(content, encoding="utf-8")
    if "--pruefen" in sys.argv and stale:
        sys.exit("Veraltet, bitte netz/erzeugen.py ausführen: " + ", ".join(stale))
    print(f"Betrugs-Netz: {len(R.SIGNALS)} Merkmale, {len(text)} Zeichen, " + ("aktuell" if not stale else "neu geschrieben: " + ", ".join(stale)))
