from PIL import Image, ImageDraw
import sys
def icon(bg, ink, acc, name, S=1024):
    im=Image.new('RGB',(S,S),bg); d=ImageDraw.Draw(im)
    w=60; L=170; m=170
    for (x,y,dx,dy) in [(m,m,1,1),(S-m,m,-1,1),(m,S-m,1,-1),(S-m,S-m,-1,-1)]:
        d.line([(x,y+dy*L),(x,y)],fill=ink,width=w); d.line([(x,y),(x+dx*L,y)],fill=ink,width=w)
        r=w//2
        for px,py in [(x,y+dy*L),(x+dx*L,y),(x,y)]:
            d.ellipse((px-r,py-r,px+r,py+r),fill=ink)
    # Wort-Marke: Kapsel mit Spitze nach unten auf einen Punkt
    cx=S//2; top=360; h=250; wd=640
    d.rounded_rectangle((cx-wd//2,top,cx+wd//2,top+h),radius=h//2,fill=acc)
    d.polygon([(cx-60,top+h-4),(cx+60,top+h-4),(cx,top+h+80)],fill=acc)
    # zwei "Textzeilen" weiß
    d.rounded_rectangle((cx-200,top+70,cx+200,top+116),radius=23,fill=(255,255,255))
    d.rounded_rectangle((cx-200,top+144,cx+80,top+182),radius=19,fill=(255,255,255,))
    # Punkt (das Ding im Foto)
    im.save(name)
icon((255,255,255),(17,19,24),(213,43,35),'icon.png')
icon((246,247,249),(17,19,24),(17,19,24),'icon-tinte.png')
icon((255,255,255),(17,19,24),(35,70,200),'icon-blau.png')
