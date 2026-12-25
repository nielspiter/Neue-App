import numpy as np
from PIL import Image,ImageDraw,ImageFilter
rs=np.random.RandomState(5)
def noise(w,h,s):
    a=rs.rand(int(h/s)+3,int(w/s)+3).astype('f4');return np.asarray(Image.fromarray((a*255).astype('u1')).resize((w,h),3)).astype('f4')/255-.5
S=4
card=Image.open('hi1.png').convert('RGB');W,H=card.size
# Kleine helle Stelle an der Ecke unten links: Papierfasern entlang der Rundung (Radius 47)
wear=Image.new('L',(W,H),0);d=ImageDraw.Draw(wear);cx,cy,R=47*S,H-47*S,47*S
for i in range(300):
    t=rs.normal(0,.19);a=np.pi*.75+np.clip(t,-.36,.36);q=abs(rs.normal(0,2.6))*S*(1-abs(t)*1.6)
    x,y=cx+np.cos(a)*(R-q),cy+np.sin(a)*(R-q);r=rs.uniform(1.2,4.2);d.ellipse((x-r*1.4,y-r,x+r*1.4,y+r),fill=int(rs.uniform(190,255)))
wear=wear.filter(ImageFilter.GaussianBlur(1.6));card.paste(Image.new('RGB',(W,H),(226,221,214)),(0,0),wear)
card.resize((945,1320),3).save('sample-1.png')
mask=Image.new('L',(W,H),0);ImageDraw.Draw(mask).rounded_rectangle((0,0,W-1,H-1),47*S,fill=255)
def table(w,h,k):
    # dunkle Schreibtischunterlage, feines Korn
    g=np.full((h,w),50.,'f4')+noise(w,h,3*k)*9+noise(w,h,9*k)*7+noise(w,h,1)*7+noise(w,h,240*k)*8
    return np.stack([g*.97,g,g*1.05],-1)
def scene(w,h,M,k,light):
    """M: Karte -> Bild (affin), k: Bildpunkte je Karteneinheit"""
    inv=np.linalg.inv(np.vstack([M,[0,0,1]]))[:2]
    def put(im,dx=0,dy=0):
        T=np.array([[1,0,-dx],[0,1,-dy],[0,0,1.]]);A=(np.vstack([inv,[0,0,1]])@T)[:2]
        A=A*S;return im.transform((w*2,h*2),Image.AFFINE,tuple((A@np.array([[.5,0,0],[0,.5,0],[0,0,1.]])).ravel()),Image.BICUBIC).resize((w,h),Image.LANCZOS)
    bg=table(w,h,k)
    m=put(mask);far=np.asarray(put(mask,7*k,10*k).filter(ImageFilter.GaussianBlur(9*k))).astype('f4')/255;near=np.asarray(put(mask,1.5*k,2.5*k).filter(ImageFilter.GaussianBlur(1.8*k))).astype('f4')/255
    bg=bg*(1-.42*far[...,None])*(1-.5*near[...,None])
    c=np.asarray(put(card)).astype('f4')*.93+5
    a=np.asarray(m).astype('f4')/255
    # Kartendicke: schmale Lichtkante oben links
    e=np.clip(a-np.asarray(put(mask,1.1*k,1.1*k)).astype('f4')/255,0,1)[...,None];c=c+e*26
    out=bg*(1-a[...,None])+c*a[...,None]
    y,x=np.mgrid[0:h,0:w];L=1+light*(.55-(x/w*.55+y/h*.6));out=out*L[...,None]+noise(w,h,1)[...,None]*5
    return Image.fromarray(np.clip(out,0,255).astype('u1'))
def corner(i,w,h):
    k=w/275.6;ox=-37.8 if i%2==0 else 945+37.8-275.6;oy=-52.8 if i<2 else 1320+52.8-234.2
    # leichte Drehung wie von Hand hingelegt
    M=np.array([[k,0,-ox*k],[0,k,-oy*k]]);im=scene(w,h,M,k,.10);return im.filter(ImageFilter.GaussianBlur(.6))
for i in range(4): corner(i,*((1059,900) if i==2 else (741,630))).save(f'corner-{i}.jpg',quality=92)
an=np.radians(3.2);k=640/945;c,s=np.cos(an)*k,np.sin(an)*k
M=np.array([[c,-s,541-(c*472.5-s*660)],[s,c,712-(s*472.5+c*660)]])
scene(1080,1440,M,k,.32).filter(ImageFilter.GaussianBlur(.5)).save('demo-scan.jpg',quality=91)
for n in range(1,10): (Image.open(f'sample-{n}.png').convert('RGB')).resize((945,1320),3).save(f'sample-{n}.jpg',quality=88)
Image.open('sample-back.png').convert('RGB').resize((945,1320),3).save('sample-back.jpg',quality=88)
# Nachbildung von CornerPick
def look(p,i):
    im=Image.open(p).convert('L');w,h=im.size;ww,hh=w*.3,h*.3;x=0 if i%2==0 else w-ww;y=0 if i<2 else h-hh
    for f in (Image.BOX,Image.BILINEAR,Image.NEAREST):
        a=np.asarray(im.crop((int(x),int(y),int(x+ww),int(y+hh))).resize((24,24),f)).astype(float);v=np.sort(a.ravel());m=v[288];ct=v[570]-m
        yy,xx=np.nonzero(a>=m+ct*.6);print(i,f,round(ct,1),((x+(xx.mean()+.5)/24*ww)/w,(y+(yy.mean()+.5)/24*hh)/h))
for i in range(4): look(f'corner-{i}.jpg',i)
S2=Image.new('RGB',(1500,900),'white')
for i in range(4): S2.paste(Image.open(f'corner-{i}.jpg').resize((370,315)),((i%2)*380,(i//2)*325))
S2.paste(Image.open('demo-scan.jpg').resize((620,827)),(800,10));S2.save('sheet2.png')
