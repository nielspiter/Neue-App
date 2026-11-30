#!/usr/bin/env python3
"""Künstliche Schulheft-Fotos mit bekannten Fehlern für den Modellvergleich (Messlatte 3.2 Nr. 24/25).

Warum künstlich: Bei echten Fotos aus dem Netz steht nicht fest, welche Fehler darin sind. Hier ist jede Seite mit
ihren Fehlern festgelegt (qa/modellvergleich/faelle.json, Feld "wahrheit"), die richtige Antwort ist also bekannt
(Messlatte 3.1 Nr. 15). Die Seiten sehen aus wie ein Handyfoto: liniertes Papier, Handschrift-Schrift (Google Fonts,
OFL), leicht schief, Schatten, Rauschen. Fest geseedet, also bei jedem Lauf gleich.

Aufruf: qa_synth_schule.py <ausgabeordner>     (lädt die Schriften beim ersten Mal aus github.com/google/fonts)
"""
import random
import sys
import urllib.request
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

FONTS = {
    "caveat": "https://github.com/google/fonts/raw/main/ofl/caveat/Caveat%5Bwght%5D.ttf",
    "indie": "https://github.com/google/fonts/raw/main/ofl/indieflower/IndieFlower-Regular.ttf",
    "reenie": "https://github.com/google/fonts/raw/main/ofl/reeniebeanie/ReenieBeanie.ttf",
    "kalam": "https://github.com/google/fonts/raw/main/ofl/kalam/Kalam-Regular.ttf",
}

# (Schrift, Schriftgröße, Zeilen). Fehler stehen absichtlich so drin, wie ein Kind sie schreibt.
SEITEN = {
    "en-fehlerreich": ("caveat", 78, [
        "English homework  –  My weekend", "",
        "Yesterday I go to the cinema with my freinds.",
        "We was very happy and eated popcorn.",
        "The film were very good but to long.",
        "After the film we walked home together.",
    ]),
    "en-text2": ("indie", 64, [
        "Unit 4  –  My family", "",
        "My sister have two cats.",
        "She dont like dogs because they are to loud.",
        "Last summer we visit our grandma in London",
        "and it was the most best holiday.",
    ]),
    "en-richtig": ("kalam", 62, [
        "English  –  My hobby", "",
        "I play football in a club near my school.",
        "We train twice a week, on Tuesday and Friday.",
        "Last Saturday we won our match three to one.",
        "My coach was very proud of us.",
    ]),
    "en-vokabeln": ("caveat", 76, [
        "Vokabeltest  Unit 3", "",
        "1. der Hund  –  dog",
        "2. die Katze  –  cat",
        "3. das Fenster  –  door",
        "4. schwierig  –  difficult",
        "5. der Schmetterling  –  butterflie",
        "6. die Schule  –  school",
    ]),
    "de-aufsatz": ("indie", 62, [
        "Aufsatz: Mein schönster Ausflug", "",
        "Am Wochenende bin ich mit meiner Famiele",
        "in den Zoo gefahren. Dort haben wir viele",
        "Tiere gesehn. Der Elefant war riesich groß",
        "und hat mit seinem Rüssel Wasser gesprizt.",
        "Danach haben wir ein Eis gegessen.",
        "Das war ein toller Tag.",
    ]),
    "de-dass": ("kalam", 60, [
        "Deutsch  –  Übung das / dass", "",
        "Ich glaube, das es morgen regnet.",
        "Das Auto, dass vor dem Haus steht,",
        "gehört meinem Onkel.",
        "Nach der Schule giengen wir nach hause.",
    ]),
    "de-klein": ("caveat", 44, [
        "Erörterung: Sollen Handys in der Schule erlaubt sein?", "",
        "Viele Schüler finden, dass Handys in der Pause erlaubt sein sollten,",
        "weil man so mit Freunden schreiben kann. Ein Handy ist für viele",
        "ein wichtiger Teil des Alltags und es wiederspiegelt, wie wir heute leben.",
        "Mein Standpunckt ist jedoch, dass Handys im Unterricht stören.",
        "Lehrer beklagen seid Jahren, dass Schüler abgelenkt sind.",
        "Im allgemeinen lernen Kinder besser, wenn sie sich konzentrieren.",
        "Außerdem gibt es in den Pausen oft Streit weil Fotos geteilt werden.",
        "Andererseits kann man mit dem Handy schnell etwas nachschlagen.",
        "Deshalb schlage ich vor, Handys nur für Aufgaben zu erlauben.",
        "So bleiben die Vorteile erhalten und die Nachteile werden kleiner.",
        "Zusammenfassend bin ich für klare Regeln an unserer Schule.",
    ]),
    "de-krakelig": ("reenie", 92, [
        "Mein Haustier", "",
        "Ich habe einen Hunt.",
        "Er heißt Bello und frisst fil.",
        "Wir schpielen jeden Tag im Garten.",
    ]),
    "leer": ("caveat", 78, []),  # leere linierte Seite (Rotstift: keine Aufgabe erkennbar)
    "ma-einmaleins": ("caveat", 84, [
        "Mathe  –  Rechnen", "",
        "a)  7 · 8 = 54",
        "b)  125 + 37 = 162",
        "c)  81 : 9 = 9",
        "d)  300 − 145 = 155",
        "e)  12 · 12 = 124",
        "f)  6 · 9 = 54",
    ]),
    "ma-brueche": ("kalam", 66, [
        "Bruchrechnung  –  Hausaufgabe", "",
        "1)  1/2 + 1/4 = 2/6",
        "2)  3/4 − 1/2 = 1/4",
        "3)  2/3 · 3/5 = 6/15 = 2/5",
        "4)  5/6 : 1/3 = 5/18",
    ]),
    "ma-sachaufgabe": ("indie", 60, [
        "Sachaufgabe", "",
        "Ein Heft kostet 1,20 €. Lisa kauft 4 Hefte.",
        "Wie viel muss sie bezahlen?",
        "Rechnung:  4 · 1,20 € = 4,40 €",
        "Antwort: Lisa muss 4,40 € bezahlen.",
    ]),
    "ma-gleichung": ("caveat", 74, [
        "Gleichungen lösen", "",
        "a)  3x + 5 = 20",
        "     3x = 25",
        "     x = 25/3",
        "b)  2x − 4 = 10",
        "     2x = 14",
        "     x = 7",
    ]),
    "ma-richtig": ("kalam", 70, [
        "Mathe  –  Übung", "",
        "a)  46 + 27 = 73",
        "b)  90 − 38 = 52",
        "c)  6 · 7 = 42",
        "d)  56 : 8 = 7",
        "e)  250 + 250 = 500",
        "f)  9 · 9 = 81",
    ]),
    "sach-erdkunde": ("indie", 58, [
        "Erdkunde  –  Test", "",
        "1. Hauptstadt von Frankreich:  Paris",
        "2. Längster Fluss Deutschlands:  Elbe",
        "3. Wie viele Bundesländer hat Deutschland?  16",
        "4. Hauptstadt von Österreich:  Salzburg",
    ]),
    "sach-bio": ("caveat", 66, [
        "Biologie  –  Was weißt du?", "",
        "Pflanzen brauchen zum Wachsen Licht, Wasser und Kohlendioxid.",
        "Bei der Fotosynthese entsteht Sauerstoff.",
        "Das Herz pumpt das Blut durch die Lunge in den Magen.",
    ]),
}

W, H = 2400, 3200


def font(name, size, cache):
    path = cache / f"{name}.ttf"
    if not path.exists():
        req = urllib.request.Request(FONTS[name], headers={"User-Agent": "qa-synth/1.0"})
        with urllib.request.urlopen(req, timeout=60) as r:
            path.write_bytes(r.read())
    return ImageFont.truetype(str(path), size)


def page(key, cache):
    rnd = random.Random(key)
    fname, size, lines = SEITEN[key]
    f = font(fname, size, cache)
    img = Image.new("RGB", (W, H), (247, 246, 240))
    d = ImageDraw.Draw(img)
    gap = int(size * 1.45)
    top = 260
    for y in range(top, H - 120, gap):  # liniertes Papier mit Rand
        d.line([(0, y), (W, y)], fill=(175, 200, 228), width=3)
    d.line([(240, 0), (240, H)], fill=(222, 120, 120), width=4)
    y = top - int(size * 1.05)
    for line in lines:
        x = 290 + rnd.randint(-6, 10)
        ink = (rnd.randint(20, 40), rnd.randint(35, 55), rnd.randint(110, 150))
        for word in line.split(" "):
            if word:
                d.text((x, y + rnd.randint(-4, 4)), word, font=f, fill=ink)
            x += int(d.textlength(word + " ", font=f)) + rnd.randint(-2, 6)
        y += gap
    img = img.rotate(rnd.uniform(-2.2, 2.2), resample=Image.BICUBIC, expand=False, fillcolor=(90, 85, 80))
    # Handyfoto: leichte Perspektive, Schatten von einer Seite, Rauschen, etwas Unschärfe
    dx = rnd.randint(30, 90)
    img = img.transform((W, H), Image.QUAD, (dx, 0, 0, H, W, H, W - dx, 0), resample=Image.BICUBIC)
    shade = Image.linear_gradient("L").resize((W, H)).point(lambda v: 255 - v // 5)
    img = Image.composite(img, Image.new("RGB", (W, H), (120, 115, 105)), shade)
    noise = Image.effect_noise((W, H), 18).convert("RGB")
    img = Image.blend(img, noise, 0.06).filter(ImageFilter.GaussianBlur(0.8))
    return img


def main():
    out = Path(sys.argv[1])
    out.mkdir(parents=True, exist_ok=True)
    cache = Path(sys.argv[2]) if len(sys.argv) > 2 else out / ".schriften"
    cache.mkdir(parents=True, exist_ok=True)
    for key in SEITEN:
        page(key, cache).save(out / f"{key}.jpg", "JPEG", quality=88)
        print(key)


if __name__ == "__main__":
    main()
