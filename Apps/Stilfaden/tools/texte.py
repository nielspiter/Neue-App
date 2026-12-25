#!/usr/bin/env python3
"""Erzeugt aus texte.txt die Resources/<sprache>.lproj/Localizable.strings und InfoPlist.strings (8 Sprachen) und aus
beispiel.json die Beispiel-Auswertungen DemoOutfit-<sprache>.json (Deutsch: DemoOutfit.json, von Hand gepflegt).
Anrede: Deutsch du, Französisch vous, Portugiesisch förmlich, sonst persönlich, jeweils wie die Texte des Kerns."""
import copy, json, pathlib, re

L = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]
HERE = pathlib.Path(__file__).resolve().parent
RES = HERE.parent / "Resources"
CAMERA = ["Damit du dein Outfit oder ein Kleidungsstück fotografieren kannst.",
          "So you can photograph your outfit or a piece of clothing.",
          "Pour photographier votre tenue ou un vêtement.",
          "Para que puedas fotografiar tu look o una prenda.",
          "Per fotografare il tuo outfit o un capo.",
          "Para fotografar o seu look ou uma peça de roupa.",
          "Zodat je je outfit of een kledingstuk kunt fotograferen.",
          "Aby można było sfotografować strój lub ubranie."]

S = {}
for n, line in enumerate((HERE / "texte.txt").read_text(encoding="utf-8").splitlines(), 1):
    if not line.strip() or line.startswith("#"):
        continue
    key, *values = line.split("|")
    assert len(values) == 8 and all(values), f"Zeile {n}: {key} braucht 8 Texte"
    assert key not in S, f"Zeile {n}: {key} doppelt"
    S[key] = values

def marks(text):
    return re.findall(r"%[@d]", text)

for key, values in S.items():
    for lang, text in zip(L, values):
        assert marks(text) == marks(values[0]), f"{key} ({lang}): Platzhalter oder Reihenfolge anders"
        assert "%" not in re.sub(r"%[@d]", "", text), f"{key} ({lang}): loses Prozentzeichen"

def quoted(text):
    return text.replace("\\", "\\\\").replace('"', '\\"')

for i, lang in enumerate(L):
    folder = RES / f"{lang}.lproj"
    folder.mkdir(exist_ok=True)
    lines = [f'"{key}" = "{quoted(S[key][i])}";' for key in sorted(S)]
    (folder / "Localizable.strings").write_text("\n".join(lines) + "\n", encoding="utf-8")
    (folder / "InfoPlist.strings").write_text(f'"NSCameraUsageDescription" = "{quoted(CAMERA[i])}";\n', encoding="utf-8")

german = json.loads((RES / "DemoOutfit.json").read_text(encoding="utf-8"))
words = json.loads((HERE / "beispiel.json").read_text(encoding="utf-8"))
assert german["items"][0]["name"] == S["demo.blouse"][0] and german["items"][1]["name"] == S["demo.lightjeans"][0]
assert german["improvements"][0]["swap_to"] == S["demo.houndstooth"][0] and german["improvements"][1]["swap_to"] == S["demo.scarf"][0]
for i, lang in enumerate(L[1:]):
    demo = lambda key: S["demo." + key][i + 1]
    out = copy.deepcopy(german)
    names = [demo("blouse"), demo("lightjeans"), words["bracelet"][i]]
    colors = [words["white"][i], words["lightblue"][i], words["silver"][i]]
    fabrics = [words["cotton"][i], words["denim"][i], ""]
    for item, name, color, fabric in zip(out["items"], names, colors, fabrics):
        item.update(name=name, color_name=color, material=fabric)
        if item["owned_match"]:
            item["owned_match"] = name
    for field in ["verdict", "colors_why", "coherence_why", "occasion_why", "summary"]:
        out["rating"][field] = words[field][i]
    out["strengths"] = words["strength"][i]
    out["improvements"] = [
        {"tip": words["tip"][i][0], "swap_from": demo("lightjeans"), "swap_to": demo("houndstooth")},
        {"tip": words["tip"][i][1], "swap_from": "", "swap_to": demo("scarf")}]
    out["pairings"] = [{"owned_piece": demo(key), "idea": idea}
                       for key, idea in zip(["houndstooth", "cream", "sneakers"], words["idea"][i])]
    out["care_tip"] = words["care"][i]
    (RES / f"DemoOutfit-{lang}.json").write_text(json.dumps(out, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
print(len(S), "Texte in", len(L), "Sprachen")
