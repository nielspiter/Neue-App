from PIL import Image, ImageDraw
import sys
def icon(bg, ink, acc, name, S=1024):
    im=Image.new('RGB',(S,S),bg); d=ImageDraw.Draw(im)
    w=40; L=150; m=200
    for (x,y,dx,dy) in [(m,m,1,1),(S-m,m,-1,1),(m,S-m,1,-1),(S-m,S-m,-1,-1)]:
        d.line([(x,y+dy*L),(x,y)],fill=ink,width=w); d.line([(x,y),(x+dx*L,y)],fill=ink,width=w)
        r=w//2
        for px,py in [(x,y+dy*L),(x+dx*L,y),(x,y)]:
            d.ellipse((px-r,py-r,px+r,py+r),fill=ink)
    # Wort-Marke: Kapsel mit Spitze nach unten auf einen Punkt
    cx=S//2; top=356; h=190; wd=540
    d.rounded_rectangle((cx-wd//2,top,cx+wd//2,top+h),radius=h//2,fill=acc)
    d.polygon([(cx-46,top+h-4),(cx+46,top+h-4),(cx,top+h+62)],fill=acc)
    # zwei "Textzeilen" weiß
    d.rounded_rectangle((cx-150,top+50,cx+150,top+84),radius=17,fill=(255,255,255))
    d.rounded_rectangle((cx-150,top+102,cx+60,top+128),radius=13,fill=(255,255,255,))
    # Punkt (das Ding im Foto)
    r=30; py=top+h+118
    d.ellipse((cx-r,py-r,cx+r,py+r),fill=ink)
    im.save(name)
icon((255,255,255),(17,19,24),(213,43,35),'icon.png')
icon((246,247,249),(17,19,24),(17,19,24),'icon-tinte.png')
icon((255,255,255),(17,19,24),(35,70,200),'icon-blau.png')
