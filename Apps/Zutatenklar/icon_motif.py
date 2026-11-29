"""App-Symbol-Motiv für Zutatenklar: Zutatenliste als Zettel, eine Zeile bernsteinfarben markiert, Lupe darüber."""


def draw(d, S, W):
    # Zettel mit Zeilen
    d.rounded_rectangle((230, 180, 720, 840), radius=56, fill=W)
    ink = (36, 59, 90, 255)
    amber = (217, 154, 43, 255)
    for i, y in enumerate((290, 380, 470, 560, 650)):
        width = (380, 300, 340, 260, 320)[i]
        color = amber if i == 2 else (36, 59, 90, 150)
        d.rounded_rectangle((300, y, 300 + width, y + 38), radius=19, fill=color)
    # Lupe
    d.ellipse((520, 470, 820, 770), outline=amber, width=46)
    d.ellipse((566, 516, 774, 724), fill=(255, 255, 255, 120))
    d.line([(780, 735), (880, 840)], fill=amber, width=70)
