# Setzt die gebrauchten Karten und die Muenze (Ausgabe von gebraucht.py, dort starten) auf die Tischfotos: Einstieg, Kamera, vier Ecken. Nachbildung von CornerPick am Ende.
import numpy as np, sys
from PIL import Image,ImageDraw,ImageFilter
ALT,ZIEL=sys.argv[1:3]
rs=np.random.RandomState(5); S=3
def noise(w,h,s):
    a=rs.rand(int(h/s)+3,int(w/s)+3).astype('f4');return np.asarray(Image.fromarray((a*255).astype('u1')).resize((w,h),3)).astype('f4')/255-.5
def hoch(n): return Image.open(f'hi-{n}.png').convert('RGB')
def maske(im):
    m=Image.new('L',im.size,0);ImageDraw.Draw(m).rounded_rectangle((0,0,im.width-1,im.height-1),47*im.width/945,fill=255);return m
def koeff(ziel,quelle):
    A=[];b=[]
    for (x,y),(u,v) in zip(ziel,quelle): A+=[[x,y,1,0,0,0,-u*x,-u*y],[0,0,0,x,y,1,-v*x,-v*y]];b+=[u,v]
    return tuple(np.linalg.solve(np.array(A,float),np.array(b,float)))
def legen(bg,card,q,licht,wear=None,schatten=True,k=1.):
    """q: vier Ecken im Bild (OL, OR, UR, UL); k: Bildpunkte je Karteneinheit"""
    h,w=bg.shape[:2];W,H=card.size;c=koeff([(x*2,y*2) for x,y in q],[(0,0),(W,0),(W,H),(0,H)])
    f=lambda im,dx=0,dy=0:np.asarray(im.transform((w*2,h*2),Image.PERSPECTIVE,koeff([((x+dx)*2,(y+dy)*2) for x,y in q],[(0,0),(W,0),(W,H),(0,H)]),Image.BICUBIC).resize((w,h),Image.LANCZOS))
    m=maske(card);a=f(m).astype('f4')/255
    if schatten:
        for dx,dy,r,s in((7,10,9,.42),(1.5,2.5,1.8,.5)):
            z=np.asarray(Image.fromarray(f(m,dx*k,dy*k)).filter(ImageFilter.GaussianBlur(r*k))).astype('f4')/255;bg=bg*(1-s*z[...,None])
    ci=f(card).astype('f4')*.94+5
    if wear is not None: g=f(wear).astype('f4')[...,None]/255;ci=ci*(1-g)+np.array([226,223,220])*g
    e=np.clip(a-f(m,1.1*k,1.1*k).astype('f4')/255,0,1)[...,None];ci=ci+e*30
    y,x=np.mgrid[0:h,0:w];L=1+licht*(.55-(x/w*.55+y/h*.6))
    ci=ci*L[...,None]+noise(w,h,1)[...,None]*5
    return bg*(1-a[...,None])+ci*a[...,None]
def tisch(w,h,k,licht):
    g=np.full((h,w),58.,'f4')+noise(w,h,3*k)*9+noise(w,h,9*k)*7+noise(w,h,1)*7+noise(w,h,240*k)*8;y,x=np.mgrid[0:h,0:w]
    return np.stack([g*.97,g,g*1.05],-1)*(1+licht*(.55-(x/w*.55+y/h*.6)))[...,None]
def sichern(a,n,q=90): Image.fromarray(np.clip(a,0,255).astype('u1')).filter(ImageFilter.GaussianBlur(.5)).save(f'{ZIEL}/{n}.jpg',quality=q)
V,P=hoch(7),hoch(1)
# Einstieg: genau ueber die bisherige Karte, die Muenze bleibt davor
w0=np.asarray(Image.open(ALT+'/welcome.jpg').convert('RGB')).astype('f4');q=[(205,342),(894,282),(978,1243),(289,1304)]
n=legen(w0,V,q,.42,schatten=False,k=.73);h,w=n.shape[:2];yy,xx=np.mgrid[0:h,0:w];d=np.hypot(xx-954,yy-1379)
sh=np.clip(1-(np.hypot(xx-958,yy-1386)-160)/26,0,1)*.45;a=np.clip(167.5-d,0,1)[...,None];m=(np.abs(n-w0).sum(2)>0)[...,None]
muenze=np.zeros((h,w,4),'f4');mu=Image.open('demo-coin.png').resize((339,339),Image.LANCZOS);muenze[1379-169:1379+170,954-169:954+170]=np.asarray(mu)
n=np.where(m,n*(1-sh[...,None]),n);ma=muenze[...,3:]/255;sichern(n*(1-a)*(1-ma)+w0*a*(1-ma)+muenze[...,:3]*1.04*ma,'welcome')
# Kamera: Bild 393 breit gezeigt; Rahmenmitte liegt 17 ueber der Bildmitte, Karte 330 hoch
w,h=1179,1896;k=990/1320;an=np.radians(1.3);c,s=np.cos(an)*k,np.sin(an)*k;M=lambda x,y:(589.5+c*(x-472.5)-s*(y-660),897+s*(x-472.5)+c*(y-660))
sichern(legen(tisch(w,h,k,.5),V,[M(0,0),M(945,0),M(945,1320),M(0,1320)],.32,k=k),'demo-scan')
# Abgestossene Ecke unten links, nur auf der Nahaufnahme: Am Rand liegt der helle Kartonkern frei, ungleich breit, dahinter einzelne Fasern
W,H=P.size;u=W/945;n0=int(130*u);yy,xx=np.mgrid[0:n0,0:n0].astype('f4');yy+=H-n0
dx,dy=xx-47*u,yy-(H-47*u);tief=(47*u-np.where((dx<0)&(dy>0),np.hypot(dx,dy),np.maximum(-dx,dy)))/u
bogen=np.where((dx<0)&(dy>0),np.arctan2(dy,-dx),np.where(dx>=0,np.pi/2+dx/u/47,dy/u/47))
def reihe(x,s,saat): r=np.random.RandomState(saat);k=r.rand(400);return np.interp(x*47/s+180,np.arange(400),k)
huelle=np.clip(1-((bogen-.80)/.60)**2,0,1)**.8
breit=huelle*(.9+4.4*reihe(bogen,5.5,3)*reihe(bogen,17,8)+1.9*reihe(bogen,1.6,4))
korn=noise(n0,n0,3*u)*1.6+noise(n0,n0,1.2*u)*1.4;kern=np.clip((breit+korn*huelle-tief)/.9,0,1)
faser=np.clip((noise(n0,n0,1.7*u)+.5)-(.80+tief*.022)-(1-huelle)*.5,0,1)*3.2
feld=np.clip(kern*(.80+.20*noise(n0,n0,2.4*u)*2)+np.clip(faser,0,.55),0,.95)
wear=Image.new('L',P.size,0);wear.paste(Image.fromarray((feld*255).astype('u1')),(0,H-n0));wear=wear.filter(ImageFilter.GaussianBlur(1.1))
for i in range(4):
    w,h=(1059,900) if i==2 else (741,630);k=w/275.6;ox=-37.8 if i%2==0 else 945+37.8-275.6;oy=-32.8 if i<2 else 1320+32.8-234.2
    f=lambda x,y:((x-ox)*k,(y-oy)*k);sichern(legen(tisch(w,h,k,.1),P,[f(0,0),f(945,0),f(945,1320),f(0,1320)],.12,wear if i==2 else None,k=k),f'corner-{i}',92)
def look(i):
    im=Image.open(f'{ZIEL}/corner-{i}.jpg').convert('L');w,h=im.size;ww,hh=w*.3,h*.3;x=0 if i%2==0 else w-ww;y=0 if i<2 else h-hh
    for f in (Image.BOX,Image.BILINEAR,Image.NEAREST):
        a=np.asarray(im.crop((int(x),int(y),int(x+ww),int(y+hh))).resize((24,24),f)).astype(float);v=np.sort(a.ravel());m=v[288];ct=v[570]-m
        yy,xx=np.nonzero(a>=m+ct*.6);print(i,round(ct,1),(round((x+(xx.mean()+.5)/24*ww)/w,3),round((y+(yy.mean()+.5)/24*hh)/h,3)))
for i in range(4): look(i)
