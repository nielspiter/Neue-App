"""Legt die gerenderten Ortsbilder als sparsame PNG in Assets.xcassets/Orte ab."""
import sys, json, pathlib
from PIL import Image
ziel = pathlib.Path(__file__).resolve().parents[2] / "Resources/Assets.xcassets/Orte"
for f in sorted(pathlib.Path(sys.argv[1]).glob("ort-*.png")):
    d = ziel / (f.stem + ".imageset"); d.mkdir(exist_ok=True)
    Image.open(f).convert("RGB").quantize(128, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).save(d / f.name, optimize=True)
    (d / "Contents.json").write_text(json.dumps({"images": [{"filename": f.name, "idiom": "universal"}], "info": {"author": "xcode", "version": 1}}, indent=2))
