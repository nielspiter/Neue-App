# Erzeugt Resources/demo-scan.jpg: erfundener Beispielbrief (keine echte Behörde) für Bildschirmfotos und Schwärzen-Test.
# Aufruf: python3 beispielbrief.py Resources/demo-scan.jpg
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import sys
W,H=1240,1754
paper=Image.new("RGB",(W,H),(252,251,247))
d=ImageDraw.Draw(paper)
F="/usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf"
FB="/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf"
f=lambda s,b=False: ImageFont.truetype(FB if b else F,s)
y=90
d.text((90,y),"Finanzamt Musterstadt",font=f(44,True),fill=(25,25,30)); y+=58
d.text((90,y),"Steuerstraße 1 · 12345 Musterstadt",font=f(26),fill=(80,80,85)); y+=110
for line in ["Frau","Erika Beispiel","Lindenweg 7","12345 Musterstadt"]:
    d.text((90,y),line,font=f(30),fill=(30,30,30)); y+=40
d.text((760,300),"Steuernummer 214/5032/1187",font=f(26),fill=(30,30,30))
# Kein Datum im Bild: Das Briefdatum im Beispiel wandert mit (immer eine Woche alt).
y+=30
d.text((90,y),"Geburtsdatum: 14.03.1985",font=f(28),fill=(30,30,30)); y+=80
d.text((90,y),"Bescheid für 2025 über Einkommensteuer",font=f(38,True),fill=(20,20,25)); y+=80
rows=[("Festgesetzte Einkommensteuer","3.865,00 €"),("Bereits gezahlt","3.453,00 €"),("Abschlusszahlung","412,00 €")]
for a,b in rows:
    d.text((90,y),a,font=f(30,a=="Abschlusszahlung"),fill=(30,30,30)); d.text((1034,y),b,font=f(30,a=="Abschlusszahlung"),fill=(30,30,30),anchor="ra"); y+=46
y+=40
def para(text,size=28,bold=False,width=60):
    global y
    import textwrap
    for line in textwrap.wrap(text,width):
        d.text((90,y),line,font=f(size,bold),fill=(30,30,30)); y+=size+12
    y+=18
para("Bei der Entfernungspauschale wurden 180 Arbeitstage anerkannt. Die Abschlusszahlung ist innerhalb eines Monats nach Bekanntgabe dieses Bescheids zu entrichten.")
para("Bankverbindung: Bundesbank, IBAN DE46 3705 0198 0000 1234 56, Verwendungszweck: 214/5032/1187 ESt 2025")
para("Rechtsbehelfsbelehrung",30,True)
para("Dieser Bescheid kann mit dem Einspruch angefochten werden. Der Einspruch ist innerhalb eines Monats nach Bekanntgabe dieses Bescheids beim oben genannten Finanzamt schriftlich oder elektronisch einzulegen.")
d.text((90,H-120),"Beispielbrief für Briefklar · erfunden, keine echte Behörde",font=f(22),fill=(150,150,150))
# Foto-Anmutung: leicht gedreht auf grauem Tisch, weiche Schatten
bg=Image.new("RGB",(1320,1840),(198,196,190))
shadow=Image.new("RGBA",(W,H),(0,0,0,90))
rot=paper.rotate(-1.2,expand=True,fillcolor=(198,196,190),resample=Image.BICUBIC)
bg.paste(rot,((1320-rot.width)//2,(1840-rot.height)//2))
bg=bg.filter(ImageFilter.GaussianBlur(0.6))
bg.save(sys.argv[1],quality=82)
