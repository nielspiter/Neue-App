"""App-Symbol-Motiv für Stilfaden: Kleiderbügel, an dem ein Faden mit Nadel hängt."""
import math


def draw(d, S, W):
    # Haken des Bügels
    d.arc((452, 170, 572, 290), start=180, end=40, fill=W, width=34)
    d.line([(512, 290), (512, 360)], fill=W, width=34)
    # Bügel: Dreieck mit runden Ecken
    d.line([(512, 352), (200, 590)], fill=W, width=46)
    d.line([(512, 352), (824, 590)], fill=W, width=46)
    d.rounded_rectangle((176, 566, 848, 616), radius=25, fill=W)
    # Faden als gestrichelte Welle unter dem Bügel
    points = []
    for i in range(0, 61):
        x = 250 + i * 8.5
        y = 720 + 48 * math.sin(i / 60 * 2 * math.pi)
        points.append((x, y))
    for i in range(0, len(points) - 1, 2):
        d.line([points[i], points[i + 1]], fill=(255, 255, 255, 230), width=16)
    # Nadel am Ende
    d.line([(760, 700), (850, 650)], fill=W, width=18)
    d.ellipse((832, 634, 866, 668), outline=W, width=8)
