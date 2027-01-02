"""Macht aus den erzeugten Fotos (Zweig claude/freie-fotos, Ordner erzeugt/) die Vorlagen in Resources/Beispiele.
Fehler nur dort, wo die App sie vorher nicht selbst rechnet: Meer 2 Blenden dunkler und schief, Strand nur schief, Porträt im Gegenlicht,
Fluss überbelichtet, Katze und Frühstück beim Auslösen verwackelt (Bewegung in eine Richtung)."""
import sys,os,math
import numpy as np
from PIL import Image,ImageFilter
sys.path.insert(0,os.environ.get('WERKZEUG','/tmp/entwurf/Lichtprobe/arbeit'))
from bilder import lin,gam,roh,dreh
Q=sys.argv[1]; hier=os.path.dirname(os.path.abspath(__file__)); Z=os.path.join(hier,'../Resources/Beispiele/')
lade=lambda n:Image.open(f'{Q}/lichtprobe-{n}.png').convert('RGB')
def sichern(im,n,g,q=88): im.resize(g,Image.LANCZOS).save(Z+f'beispiel-{n}.jpg',quality=q,optimize=True,progressive=True)
# Meer (Start): das gemeinfreie Brandungsfoto (Horizont dort 4,3 Grad schief), auf 2,5 Grad gedreht, Ausschnitt im Hochformat, 2 Blenden zu dunkel.
m=Image.open(Z+'beispiel-brandung.jpg').convert('RGB').rotate(-1.42,Image.BICUBIC).crop((40,25,680,878)).resize((1020,1360),Image.LANCZOS)
sichern(roh(m.filter(ImageFilter.UnsharpMask(1.6,50,2)),-2),'meer',(1020,1360),92)
# Meer für die neue Gestaltung: dasselbe Foto, aber auf 7 Grad gedreht (2,5 Grad sah man auf dem Start kaum), ebenso dunkel, mit Kontrast (Gamma 1,45)
# und Farbe (1,3) statt gleichmäßig grau. Der Ausschnitt liegt ganz im gedrehten Foto: keine leeren Ecken.
def satt(im,gamma=1.45,hell=.27,farbe=1.3):
    w=np.array([.2126,.7152,.0722]); a=lin(np.asarray(im,float)/255); a=a*(np.maximum(a@w,1e-5)**(gamma-1))[...,None]*hell
    g=(a@w)[...,None]; return Image.fromarray((np.clip(gam(np.clip(g+(a-g)*farbe,0,1)),0,1)*255).round().astype('uint8'))
n=Image.open(Z+'beispiel-brandung.jpg').convert('RGB').rotate(3.12,Image.BICUBIC).crop((50,42,650,842)).resize((1020,1360),Image.LANCZOS)
sichern(satt(n.filter(ImageFilter.UnsharpMask(1.6,50,2))),'meer-satt',(1020,1360),92)
# Strand: Horizont im Original fast gerade (0,2 Grad), hier 4 Grad schief, sonst unverändert.
sichern(dreh(lade('strand'),4.1).crop((0,70,1024,1435)),'strand',(1020,1360),88)
# Porträt: Die Kamera hat auf das Fenster belichtet. Maske = alles außer dem Fenster.
p=lade('portraet').crop((0,40,1024,1405)); M=np.asarray(Image.open(hier+'/portraet-maske.png').convert('L').resize(p.size,Image.BICUBIC),float)/255
L=lin(np.asarray(p,float)/255)*(2**(-.85*M+.65*(1-M)))[...,None]
p=Image.fromarray((np.clip(gam(np.clip(L,0,1)),0,1)*255).round().astype('uint8')).crop((204,0,1024,1093)); sichern(p,'portraet',(1020,1360),90)
for n,k in [('wanderung',(0,171,1024,1536)),('kueche',(0,171,1024,1536)),('hund',(0,60,1024,1425))]: sichern(lade(n).crop(k),n,(900,1200))
for n in ('strasse','see'): sichern(lade(n),n,(1200,800))
sichern(lade('markt').crop((86,0,1451,1024)),'markt',(1200,900))
# Zu hell: Gebirgsfluss 2 Blenden zu lang belichtet, der Himmel ist wirklich ausgefressen, die Schatten bleiben dunkel.
f=lin(np.asarray(Image.open(f'{Q}/finmetra-fluss.png').convert('RGB').crop((200,0,968,1024)),float)/255)
f=np.clip(.18*(f/.18)**1.25*2**1.9,0,1)
Image.fromarray((gam(f)*255).round().astype('uint8')).save(Z+'beispiel-hell.jpg',quality=90,subsampling=0,optimize=True)
# Verwackelt: jeder Punkt zieht eine kurze, leicht gebogene Spur in eine Richtung, gerechnet in linearem Licht.
def verwackelt(im,laenge,grad,bogen=.12):
    import cv2
    a=lin(np.asarray(im,float)/255).astype('f'); n=int(laenge)*2+9; k=np.zeros((n,n),'f'); c=n//2; co,si=math.cos(math.radians(grad)),math.sin(math.radians(grad))
    for t in np.linspace(-.5,.5,400):
        q=bogen*laenge*(t*t-.08); x,y=c+t*laenge*co+q*si,c-t*laenge*si+q*co; i,j=int(x),int(y); u,v=x-i,y-j
        for dx,dy,g in ((0,0,(1-u)*(1-v)),(1,0,u*(1-v)),(0,1,(1-u)*v),(1,1,u*v)): k[j+dy,i+dx]+=g
    a=cv2.filter2D(a,-1,k/k.sum(),borderType=cv2.BORDER_REPLICATE)
    return Image.fromarray((gam(np.clip(a,0,1))*255).round().astype('uint8'))
qa=os.path.join(hier,'../../../qa/beispielfotos/')
for n,p,l,g in (('katze','Pfotencheck/demo-katze.jpg',30,12),('fruehstueck','Bauchgefuehl/demo-fruehstueck.jpg',30,6)):
    i=Image.open(qa+p).convert('RGB'); i.thumbnail((640,640),Image.LANCZOS); sichern(verwackelt(i,l,g),n+'-verwackelt',i.size,90)
