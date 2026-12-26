"""Macht aus den erzeugten Fotos (Zweig claude/freie-fotos, Ordner erzeugt/) die Vorlagen in Resources/Beispiele.
Fehler nur dort, wo die App sie vorher nicht selbst rechnet: Strand 2 Blenden dunkler und schief, Porträt im Gegenlicht."""
import sys,os
import numpy as np
from PIL import Image
sys.path.insert(0,os.environ.get('WERKZEUG','/tmp/entwurf/Lichtprobe/arbeit'))
from bilder import lin,gam,roh,dreh
Q=sys.argv[1]; hier=os.path.dirname(os.path.abspath(__file__)); Z=os.path.join(hier,'../Resources/Beispiele/')
lade=lambda n:Image.open(f'{Q}/lichtprobe-{n}.png').convert('RGB')
def sichern(im,n,g,q=88): im.resize(g,Image.LANCZOS).save(Z+f'beispiel-{n}.jpg',quality=q,optimize=True,progressive=True)
# Strand: Horizont im Original fast gerade (0,2 Grad), hier 2,4 Grad schief und 2 Blenden zu dunkel.
s=dreh(lade('strand'),2.6).crop((0,70,1024,1435)); sichern(roh(s,-2),'strand',(1020,1360),92)
# Porträt: Die Kamera hat auf das Fenster belichtet. Maske = alles außer dem Fenster.
p=lade('portraet').crop((0,40,1024,1405)); M=np.asarray(Image.open(hier+'/portraet-maske.png').convert('L').resize(p.size,Image.BICUBIC),float)/255
L=lin(np.asarray(p,float)/255)*(2**(-1.7*M+.8*(1-M)))[...,None]
p=Image.fromarray((np.clip(gam(np.clip(L,0,1)),0,1)*255).round().astype('uint8')).crop((204,0,1024,1093)); sichern(p,'portraet',(1020,1360),90)
for n,k in [('wanderung',(0,171,1024,1536)),('kueche',(0,171,1024,1536)),('hund',(0,60,1024,1425))]: sichern(lade(n).crop(k),n,(900,1200))
for n in ('strasse','see','markt'): sichern(lade(n),n,(1200,800))
# Brandung im Hochformat: Ausschnitt aus dem gemeinfreien Foto, sonst unverändert (die Schieflage ist echt).
sichern(Image.open(Z+'beispiel-brandung.jpg').convert('RGB').crop((120,0,795,900)),'brandung-hoch',(900,1200),88)
