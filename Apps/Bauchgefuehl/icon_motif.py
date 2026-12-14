"""App-Symbol-Motiv für Mamora (Arbeitsordner Bauchgefuehl): Stempel-Oval in Stempelrot mit „M“ in Tinte-Blau.
Das fertige Symbol liegt als Resources/Assets.xcassets/AppIcon.appiconset/icon.png vor (aus marke/logo-1-stempel.svg mit der Schrift Epilogue).
Diese Datei zeichnet nur eine Näherung ohne eigene Schrift, falls scripts/make_icon.py neu erzeugt."""


def draw(d, S, W):
    d.rectangle((0, 0, 1024, 1024), fill=(241, 244, 246, 255))
    d.ellipse((182, 122, 842, 902), outline=(217, 83, 58, 255), width=44)
    d.ellipse((242, 182, 782, 842), outline=(217, 83, 58, 255), width=12)
    ink = (23, 50, 79, 255)
    d.polygon([(330, 690), (330, 340), (420, 340), (512, 520), (604, 340), (694, 340), (694, 690), (610, 690), (610, 500), (540, 640), (484, 640), (414, 500), (414, 690)], fill=ink)
