"""Zwei Lagen (Stueck, Bodenschatten) sauber zusammensetzen, beschneiden, Ursprung (Boden, Mitte) in Metern merken.
python zuschnitt.py <gerechnet> <ziel> <px je Meter> [gerechnet-dunkel]"""
import sys,glob,json,os
import numpy as np
from PIL import Image, ImageFilter
I,O,ppm=sys.argv[1],sys.argv[2],int(sys.argv[3]); DK=sys.argv[4] if len(sys.argv)>4 else None; J={}; K={}
def lade(p): return np.asarray(Image.open(p).convert('RGBA')).astype(float)/255
def schreib(a,p): Image.fromarray((a.clip(0,1)*255).round().astype('uint8')).save(p,optimize=True)
def mass(b): x0,y0,x1,y1=b; return [round(v/ppm,4) for v in (x0-1.55*ppm,y0-2.244*ppm,x1-x0,y1-y0)]
def rahmen(al,t): ys,xs=np.where(al>t); return xs.min(),ys.min(),xs.max()+1,ys.max()+1
def stueck(p):
    a=lade(p); n=os.path.basename(p)[:-4]
    if n=='tv': a[...,:3]*=np.array([.52,.72,1.0])
    else: a[...,:3]*=.945
    return a
for p in sorted(glob.glob(I+'/*.png')):
    n=os.path.basename(p)[:-4]
    if n.endswith('_schatten'): continue
    a=stueck(p); s=lade(p.replace('.png','_schatten.png'))[...,3]
    s=np.asarray(Image.fromarray((s*255).astype('uint8')).filter(ImageFilter.GaussianBlur(2.5))).astype(float)/255
    s=np.clip((s-.07)/.93,0,1)*.42
    if n.startswith('regal'):
        # Neben dem Regal begaenne der Schatten sonst mit einer harten Linie an der Wand: weich einblenden, weich auslaufen.
        y0=2.244*ppm-.16*.743*ppm; ein=np.clip((np.arange(s.shape[0])-y0)/(.24*ppm),0,1); s=s*(ein*ein*(3-2*ein))[:,None]
        s=np.asarray(Image.fromarray((s*255).astype('uint8')).filter(ImageFilter.GaussianBlur(5))).astype(float)/255
        s=np.clip(s-.014,0,1)*1.04
    if n in('tv','tuer'): s=s*0
    al=a[...,3]; ges=al+s*(1-al); f=np.zeros_like(a); navy=np.array((18,44,86))/255
    f[...,:3]=np.where(ges[...,None]>0,(a[...,:3]*al[...,None]+navy*(s*(1-al))[...,None])/np.maximum(ges[...,None],1e-6),0); f[...,3]=ges
    r=rahmen(ges,.012); q=rahmen(al,.02); J[n]=mass(r); K[n]=mass(q)
    schreib(f[r[1]:r[3],r[0]:r[2]],f'{O}/{n}.png'); schreib(a[q[1]:q[3],q[0]:q[2]],f'{O}/{n}-frei.png')
    if DK and os.path.exists(f'{DK}/{n}.png'):
        d=lade(f'{DK}/{n}.png'); schreib(d[r[1]:r[3],r[0]:r[2]],f'{O}/{n}-dunkel.png'); schreib(d[q[1]:q[3],q[0]:q[2]],f'{O}/{n}-frei-dunkel.png')
json.dump(J,open(O+'/masse.json','w')); json.dump(K,open(O+'/objekt.json','w'))
