#!/usr/bin/env python3
"""Bericht zum Hauptablauf: Schritte, Tipper, Sekunden und Bildschirmfotos (verkleinert) nach docs/qualitaet/<App>/hauptablauf/.
Aufruf: qa_hauptablauf_bericht.py <App> <Ausgabeordner des Laufs> <Repo>"""
import json
import sys
from datetime import datetime, timezone
from pathlib import Path

from PIL import Image

app, run, repo = sys.argv[1], Path(sys.argv[2]), Path(sys.argv[3])
dest = repo / "docs/qualitaet" / app / "hauptablauf"
dest.mkdir(parents=True, exist_ok=True)
for old in dest.glob("*.jpg"):
    old.unlink()
steps = json.loads((run / "ablauf.json").read_text()) if (run / "ablauf.json").exists() else []
shots = sorted(run.glob("*.png")) or sorted((run / "attachments").glob("*.png"))
for p in shots:
    im = Image.open(p).convert("RGB")
    im.thumbnail((600, 1300))
    im.save(dest / (p.stem + ".jpg"), "JPEG", quality=80)
(dest / "ablauf.json").write_text(json.dumps(steps, ensure_ascii=False, indent=1), encoding="utf-8")
now = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M UTC")
lines = [f"# Hauptablauf {app} im Simulator (Rohdaten)", "", f"Stand: {now}. Status des Testlaufs: "
         f"{(run / 'status').read_text().strip() if (run / 'status').exists() else '?'}.", "",
         "| Teil | Schritt | Knopf | Sekunden seit erstem Tipper |", "| --- | --- | --- | --- |"]
for s in steps:
    if "knopf" in s:
        lines.append(f"| {s['teil']} | {s['schritt']} | {s['knopf']} | {s['sekunden']:.1f} |")
lines += [""] + [f"- Teil {s['teil']}: {s['ergebnis']}, {s['tipper_im_test']} Tipper im Test, "
                 f"{s['sekunden_bis_uebergabe']:.0f} s" for s in steps if "ergebnis" in s]
lines += ["", "## Bildschirmfotos", ""] + [f"![{p.stem}]({p.stem}.jpg)" for p in shots]
(dest / "README.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
print("\n".join(lines[:40]))
