# App-Symbol Belego: weißes „b“ auf Petrol #005C6F, der Bauch ist ein Beleg mit zwei Buchungszeilen. Aufruf: python3 icon_belego.py icon.png
import sys
from PIL import Image, ImageDraw
K=4; S=1024*K
def s(v): return int(v*K)
im=Image.new('RGB',(S,S),(0x00,0x5C,0x6F))
d=ImageDraw.Draw(im)
W=(255,255,255)
P=(0x00,0x5C,0x6F)
# Bauch = Beleg: gefüllt, innen ausgestanzt, links gerade an den Stiel angesetzt
d.rounded_rectangle((s(292),s(404),s(752),s(828)),radius=s(132),fill=W)
d.rectangle((s(292),s(404),s(440),s(828)),fill=W)
d.rounded_rectangle((s(372),s(484),s(672),s(748)),radius=s(52),fill=P)
# Stiel des b (oben rund, unten bündig mit dem Bauch)
d.rounded_rectangle((s(292),s(188),s(372),s(500)),radius=s(40),fill=W)
d.rectangle((s(292),s(240),s(372),s(828)),fill=W)
# zwei Buchungszeilen im Beleg
L=(0x9F,0xDC,0xE6)
d.rounded_rectangle((s(422),s(560),s(622),s(594)),radius=s(17),fill=L)
d.rounded_rectangle((s(422),s(640),s(564),s(674)),radius=s(17),fill=L)
im=im.resize((1024,1024),Image.LANCZOS)
im.save(sys.argv[1])
im.resize((180,180),Image.LANCZOS).save(sys.argv[1].replace('.png','-180.png'))
