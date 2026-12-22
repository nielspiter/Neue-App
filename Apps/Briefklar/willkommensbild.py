"""Erzeugt Resources/welcome-letter.jpg aus dem erfundenen Beispielbrief: Ausschnitt, markierter Fristsatz, Abriss-Kante, Linie.
Aufruf: python3 willkommensbild.py"""
from PIL import Image, ImageDraw, ImageChops

src = Image.open("Resources/demo-scan.jpg").convert("RGB")
mark = Image.new("RGB", src.size, (255, 255, 255))
d = ImageDraw.Draw(mark)
Y = (0xFF, 0xE5, 0x8A)
# „Die Abschlusszahlung ist innerhalb eines Monats / nach Bekanntgabe dieses Bescheids zu entrichten.“
d.polygon([(266, 862), (884, 874), (883, 908), (265, 896)], fill=Y)
d.polygon([(120, 899), (770, 911), (769, 945), (119, 933)], fill=Y)
img = ImageChops.multiply(src, mark)
d = ImageDraw.Draw(img)
bottom = 1050
d.line([(121, 899), (121, bottom)], fill=(17, 20, 24), width=4)
img = img.crop((72, 540, 1002, bottom))
img = img.resize((1116, 612), Image.LANCZOS)
img.save("Resources/welcome-letter.jpg", quality=88)
