"""Erzeugt die Logo-Entwürfe (SVG, 1024×1024, hell + dunkel) für Apps/BibelGlaube/marke/.
Farben nach koordination/DESIGN_STANDARD.md: Indigo #2D3A9E, Gold #E2A23B (sparsam), dunkel #0B0B0F / #8E9BFF."""
import os

OUT = os.path.join(os.path.dirname(__file__), "..", "marke")
INDIGO, GOLD, WHITE = "#2D3A9E", "#E2A23B", "#FFFFFF"
DARK_BG, DARK_INK = "#111218", "#8E9BFF"


def svg(body, bg):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" width="1024" height="1024">'
            f'<rect width="1024" height="1024" fill="{bg}"/>{body}</svg>\n')


# A „Weglicht“: ein Weg, der sich nach oben verjüngt und in einem Lichtpunkt endet (Ps 119,105)
def weglicht(ink, gold):
    road = ('M 150 1024 C 250 850, 700 820, 560 640 C 530 600, 512 580, 500 566 '
            'C 540 576, 600 600, 650 640 C 840 800, 600 900, 880 1024 Z')
    return (f'<path d="{road}" fill="{ink}"/>'
            f'<circle cx="512" cy="400" r="96" fill="{gold}"/>')


# B „Buchweg“: aufgeschlagenes Buch, dessen Mittelfalz als Weg zum Licht weiterläuft
def buchweg(ink, gold, bg):
    left = 'M 200 400 C 300 360, 430 370, 504 430 L 504 730 C 430 678, 300 668, 200 702 Z'
    right = 'M 824 400 C 724 360, 594 370, 520 430 L 520 730 C 594 678, 724 668, 824 702 Z'
    return (f'<path d="{left}" fill="{ink}"/><path d="{right}" fill="{ink}"/>'
            f'<path d="M 560 490 L 630 470 L 630 880 L 595 845 L 560 880 Z" fill="{gold}"/>')


# C „Lampe“: schlichte Öllampe mit Flamme (Dein Wort ist meines Fußes Leuchte)
def lampe(ink, gold, bg):
    body = ('M 230 720 C 230 590, 370 550, 500 550 C 610 550, 690 586, 740 630 '
            'L 812 612 C 846 604, 864 634, 840 656 L 760 720 Z')
    flame = 'M 806 560 C 736 500, 744 380, 826 286 C 842 380, 904 424, 888 494 C 876 548, 840 584, 806 560 Z'
    return (f'<g transform="translate(512 512) scale(1.04) translate(-524 -559)">'
            f'<circle cx="236" cy="650" r="62" fill="none" stroke="{ink}" stroke-width="40"/>'
            f'<path d="{body}" fill="{ink}"/>'
            f'<rect x="380" y="700" width="260" height="80" rx="20" fill="{ink}"/>'
            f'<path d="{flame}" fill="{gold}" transform="translate(6,52)"/></g>')


# D „L-Weg“: Monogramm L, dessen Fuß als Weg ausläuft, Lichtpunkt am Anfang
def lweg(ink, gold, bg):
    shape = ('M 330 330 L 450 330 L 450 640 C 450 700, 480 720, 540 720 L 760 720 '
             'C 790 720, 800 740, 800 770 L 800 840 L 520 840 C 400 840, 330 790, 330 670 Z')
    return (f'<path d="{shape}" fill="{ink}"/>'
            f'<path d="M 660 520 C 596 470, 604 370, 676 290 C 690 370, 744 404, 730 466 C 720 510, 690 540, 660 520 Z" fill="{gold}"/>')


def main():
    os.makedirs(OUT, exist_ok=True)
    designs = {
        "a-weglicht": lambda ink, g, bg: weglicht(ink, g),
        "b-buchweg": buchweg,
        "c-lampe": lampe,
        "d-lweg": lweg,
    }
    designs["gewaehlt-lucevia"] = lampe  # Wahl nach Blindprüfung (README.md)
    for name, fn in designs.items():
        with open(os.path.join(OUT, f"logo-{name}-hell.svg"), "w") as f:
            f.write(svg(fn(WHITE, GOLD, INDIGO), INDIGO))
        with open(os.path.join(OUT, f"logo-{name}-dunkel.svg"), "w") as f:
            f.write(svg(fn(DARK_INK, GOLD, DARK_BG), DARK_BG))


if __name__ == "__main__":
    main()
