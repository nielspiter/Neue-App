# Wählt je App wenige Fotos: neue Seite, dieselbe Ansicht ohne Umschalter (alt-), dazu die ersten Ansichten mit Beispieldaten.
import sys
app, kurz = sys.argv[1], sys.argv[2] == "kurz"
p = f"Apps/{app}/screenshots.txt"
namen = [n for n in sys.argv[3].split(",") if n] if len(sys.argv) > 3 else []
dark, hell, dunkel, erste, fest, festd = False, [], [], [], [], []
for l in open(p, encoding="utf-8"):
    l = l.strip()
    if not l or l[0] == "#": continue
    if l in ("dark", "light"): dark = l == "dark"; continue
    n, _, a = l.partition(" ")
    if n in namen: (festd if dark else fest).append((n, a))
    if "-lookVariant bold" in a: (dunkel if dark else hell).append((n, a))
    elif not dark and "-seedDemo YES" in a and "-shotStage 2" in a: erste.append((n, a))
out = []
for i, (n, a) in enumerate(hell[:4 if kurz else 9]):
    out.append((n, a))
    if i < 2: out.append(("alt-" + n, a.replace("-lookVariant bold", "").strip()))
out += erste[:2 if kurz else 3]
if namen: out, dunkel = fest, festd
with open(p, "w", encoding="utf-8") as f:
    for n, a in out: f.write(f"{n} {a}\n")
    if not kurz and dunkel:
        f.write("dark\n"); [f.write(f"{n} {a}\n") for n, a in dunkel[:2]]; f.write("light\n")
