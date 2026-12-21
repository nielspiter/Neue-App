#!/usr/bin/env python3
"""Schreibt Resources/<sprache>.lproj/Localizable.strings und InfoPlist.strings aus texte_a/b/c/d/e.py.
Aufruf: python3 Apps/Heimtunnel/texte/gen_strings.py"""
import importlib.util
import pathlib
import sys

HIER = pathlib.Path(__file__).resolve().parent
RES = HIER.parent / "Resources"
SPRACHEN = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

texte = {}
for teil in ("texte_a", "texte_b", "texte_c", "texte_d", "texte_e", "texte_f", "texte_g", "texte_h"):
    if not (HIER / f"{teil}.py").exists():
        continue
    spec = importlib.util.spec_from_file_location(teil, HIER / f"{teil}.py")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    for k, v in mod.T.items():
        if k in texte:
            sys.exit(f"doppelt: {k}")
        if len(v) != len(SPRACHEN):
            sys.exit(f"{k}: {len(v)} statt {len(SPRACHEN)} Sprachen")
        texte[k] = v

def esc(s):
    return s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")

# Begründung für die Kamera (nur QR-Code der FRITZ!Box für WireGuard, Bild bleibt auf dem iPhone).
KAMERA = [
    "Homevia liest mit der Kamera nur den WireGuard-QR-Code deines Routers. Das Bild bleibt auf diesem iPhone.",
    "Homevia uses the camera only to read your router’s WireGuard QR code. The image stays on this iPhone.",
    "Homevia utilise l’appareil photo uniquement pour lire le code QR WireGuard de ton routeur. L’image reste sur cet iPhone.",
    "Homevia usa la cámara solo para leer el código QR de WireGuard de tu router. La imagen se queda en este iPhone.",
    "Homevia usa la fotocamera solo per leggere il codice QR WireGuard del tuo router. L’immagine resta su questo iPhone.",
    "O Homevia usa a câmara apenas para ler o código QR do WireGuard do teu router. A imagem fica neste iPhone.",
    "Homevia gebruikt de camera alleen om de WireGuard-QR-code van je router te lezen. Het beeld blijft op deze iPhone.",
    "Homevia używa aparatu tylko do odczytania kodu QR WireGuard z routera. Obraz zostaje na tym iPhonie.",
]

for i, lang in enumerate(SPRACHEN):
    ordner = RES / f"{lang}.lproj"
    ordner.mkdir(parents=True, exist_ok=True)
    zeilen = [f"/* Homevia (Heimtunnel) – {lang}. Erzeugt von texte/gen_strings.py, nicht von Hand ändern. */"]
    for k in sorted(texte):
        zeilen.append(f'"{k}" = "{esc(texte[k][i])}";')
    (ordner / "Localizable.strings").write_text("\n".join(zeilen) + "\n", encoding="utf-8")
    kamera = esc(KAMERA[i])
    (ordner / "InfoPlist.strings").write_text('"CFBundleDisplayName" = "Homevia";\n'
                                              f'"NSCameraUsageDescription" = "{kamera}";\n', encoding="utf-8")
print(f"{len(texte)} Schlüssel in {len(SPRACHEN)} Sprachen geschrieben")
