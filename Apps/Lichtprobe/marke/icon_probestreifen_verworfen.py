"""App-Symbol (vorläufig, bis Name und Logo mit Astra abgestimmt sind): Probestreifen in fünf Stufen, Cyan-Rahmen um die gewählte Stufe."""
from PIL import Image, ImageDraw

def build(path):
    S = 1024
    img = Image.new("RGB", (S, S), (237, 237, 234))
    d = ImageDraw.Draw(img)
    tones = [(46, 52, 58), (78, 88, 96), (112, 124, 132), (150, 162, 168), (196, 204, 206)]
    x0, w, top, bottom = 132, 152, 212, 812
    for i, t in enumerate(tones):
        d.rectangle((x0 + i * w, top, x0 + (i + 1) * w - 1, bottom), fill=t)
    d.line((x0, 600, x0 + 5 * w, 548), fill=(214, 0, 111), width=22)
    sel = 3
    d.rectangle((x0 + sel * w - 14, top - 14, x0 + (sel + 1) * w + 13, bottom + 14), outline=(0, 137, 184), width=28)
    img.save(path)

if __name__ == "__main__":
    build("Resources/Assets.xcassets/AppIcon.appiconset/icon.png")
