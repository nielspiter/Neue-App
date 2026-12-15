#!/usr/bin/env python3
"""Pulsbuch · Satz C, Fassung 3: Projektstandard Design 23:25 (koordination/DESIGN_STANDARD.md) über den mit Astra abgestimmten
Aufbau aus gen_c2.py (Heute mit Messsäule, Eintragen, Verlauf, Bericht mit Spannen, Ich). Drei Akzent-Kandidaten auf
weiß/kühl-hellgrauem Grund, SF Pro, Karten Radius 20 mit feiner Linie, Pillen-Knöpfe. Ausgabe c3/entwuerfe.json."""
import json, pathlib, copy
import gen_c2 as C2

HIER = pathlib.Path(__file__).parent / "c3"
HIER.mkdir(exist_ok=True)
SF = "-apple-system, 'SF Pro Text', 'Helvetica Neue', Arial, sans-serif"
SFR = "ui-rounded, 'SF Pro Rounded', -apple-system, 'Helvetica Neue', Arial, sans-serif"

def stil(id, name, ac, tint, marke, inspiration, text, onac="#FFFFFF", btn=None):
    return {"id": id, "name": name, "marke": marke, "inspiration": inspiration, "text": text, "fonts": "",
            "vars": {"--bg": "#F6F7F9", "--fg": "#111827", "--mute": "#6B7280", "--ac": ac, "--ac2": btn or ac,
                     "--onac": onac, "--onac2": "#FFFFFF", "--card": "#FFFFFF", "--line": "#ECEDF0", "--soft": tint,
                     "--radius": "20px", "--bw": "1px", "--font": SF, "--font-head": SF, "--font-num": SFR,
                     "--font-btn": SF, "--tt": "none", "--hw": "600",
                     "--tick": "repeating-linear-gradient(0deg,#C9CDD4 0 1px,transparent 1px 8px)"}}

STILE = [
    stil("himbeere", "Himbeere", "#C2255C", "#FCE8EF", "empfehlung", "Himbeer-Sorbet und die rote Druckmanschette, aufgehellt",
         "Eine warme Beerenfarbe als einziger Akzent: Säule, aktiver Reiter, Hauptknopf. Freundlich und herzbezogen, aber kein Alarmrot; Werte selbst bleiben schwarz. Akzentfamilie Himbeere ist im Stilregister frei."),
    stil("nacht", "Nachtblau-Monochrom", "#111827", "#EEF0F3", "", "Schwarz-weiße Messgeräte-Anzeige",
         "Schwarz als Akzent, Hauptknopf schwarz, Säule grafit. Sehr ruhig und edel, aber Familie Schwarz/Monochrom ist schon mehrfach vergeben (Homevia, Margino, Etavo)."),
    stil("gelb", "Sonnengelb sparsam", "#111827", "#FFF6D6", "", "Gelber Marker im Blutdruckpass",
         "Schwarzer Hauptknopf, Gelb (#F5B700) nur als Fläche der Säule und Markierung. Frisch, aber Gelb trägt bei 50+ wenig Kontrast als Linie.",
         btn="#111827"),
]
STILE[2]["vars"]["--ac"] = "#B88600"

if __name__ == "__main__":
    d = json.loads((pathlib.Path(__file__).parent / "c2/entwuerfe.json").read_text())
    for b in d["bildschirme"]:
        for v in b["varianten"]:
            if v["marke"] != "marktfuehrer":
                # Pillen-Knöpfe und weiche Karten statt eckiger Etiketten (nur Darstellung, Aufbau bleibt)
                v["html"] = (v["html"].replace("border-radius:var(--radius);padding:17px 0", "border-radius:999px;padding:17px 0")
                             .replace("2px solid var(--line)", "1px solid var(--line)")
                             .replace("border-top:2px solid var(--line)", "border-top:1px solid var(--line)"))
                # „Einstellungen“ oben rechts (Astra Runde 2, Änderung 2), außer auf Eintragen (eigenes Blatt)
                if "Abbrechen" not in v["html"]:
                    v["html"] = v["html"].replace("&#9646;</span></div>", "&#9646;</span></div><div style=\"text-align:right;padding:2px 22px 0;font:600 17px var(--font);color:var(--ac)\">Einstellungen</div>", 1)
                v["text"] += " Fassung 3: Projektstandard Design 23:25."
    (HIER / "entwuerfe.json").write_text(json.dumps({"stile": STILE, "bildschirme": d["bildschirme"]}, ensure_ascii=False, indent=1))
    print("ok")
