import re,sys
import numpy as np
from PIL import Image, ImageFilter, ImageChops
from scipy import ndimage as nd
R='/home/user/wt/zeile/Apps/Zeilenweise/Resources/beispiel-wilhelm.jpg'
src=Image.open(R).convert('RGB'); src.save('img/brief.jpg',quality=92)
A=np.array(src).astype(float); G2=np.stack([np.array(c.filter(ImageFilter.MaxFilter(21)).filter(ImageFilter.GaussianBlur(14))) for c in src.split()],-1).astype(float)*.965
Image.fromarray((A*.36+G2*.64).clip(0,255).astype('uint8')).save('img/brief-ruhig.jpg',quality=92)
im=src.convert('L'); bg=im.filter(ImageFilter.MaxFilter(15)).filter(ImageFilter.GaussianBlur(25))
al=np.clip((np.array(ImageChops.subtract(bg,im)).astype(float)-30)*4.2,0,255)
B1,B2,B8=112,200,730   # Grundlinien
W=dict(lieber=(140,319,55,150,B1),wilhelm=(322,547,45,182,B1),mutter=(588,802,45,135,B1),will=(812,928,40,135,B1),fahren=(945,1127,38,168,B1),
 fuer=(1156,1268,55,117,B1),mich=(60,163,140,245,B2),sag=(165,273,140,262,B2),ich=(280,345,150,250,B2),dir=(392,484,140,218,B2),nur=(503,612,148,218,B2),
 soviel=(653,845,138,240,B2),dass=(856,993,118,262,B2),heister=(160,408,668,790,B8))
P={}
for k,(l,r,t,b,base) in W.items():
    a=al[t:b,l:r].copy(); lab,n=nd.label(a>60,np.ones((3,3)))
    for i,s in enumerate(nd.find_objects(lab),1):
        m=lab[s]==i; y,x=s
        edge=(y.start<=1 and y.stop<b-t-0 and (y.stop+t)<base-28) or (y.stop>=b-t-1 and y.start+t>base+8)
        side=(x.start<=0 or x.stop>=r-l) and m.sum()<120
        if m.sum()<14 or edge or side: a[s][m]=0
    a[nd.binary_dilation(lab>0,iterations=2)==0]=0
    ys,xs=np.where(a>60); x0,x1,y0,y1=xs.min(),xs.max()+1,ys.min(),ys.max()+1
    a=a[y0:y1,x0:x1]; o=np.zeros(a.shape+(4,),'uint8'); o[...,:3]=(27,36,48); o[...,3]=a
    I=Image.fromarray(o); I=I.resize((I.width*2,I.height*2),Image.LANCZOS); I.save(f'img/{k}.png')
    P[k]=(x1-x0,y1-y0,base-(t+y0))  # Breite, Höhe, über Grundlinie
f=open('/tmp/ez/entwuerfe19/Fundwert/a.html').read(); BAT=re.search(r'<svg width=78.*?</svg>',f,re.S).group(0)
CSS='''*{box-sizing:border-box;margin:0;padding:0}html,body{width:100vw;height:100vh;overflow:hidden}body{position:relative;font-family:Inter,sans-serif;-webkit-font-smoothing:antialiased;letter-spacing:-.011em;font-size:17px;line-height:22px;background:#fff;color:#1B2430}
.a{position:absolute}.st{position:absolute;inset:0 0 auto;height:54px}.st b,.stse b{font-weight:600}.st b{position:absolute;left:44px;top:19px}.st i{position:absolute;left:147px;top:13px;width:126px;height:37px;border-radius:19px;background:#000}.st svg{position:absolute;right:28px;top:23px}
.stse{position:absolute;inset:0 0 auto;height:20px;font-size:12px;line-height:20px;text-align:center}.stse span{position:absolute;right:4px;top:4px;transform:scale(.8);transform-origin:right top;line-height:0}
.home{position:absolute;left:50%;margin-left:-70px;width:140px;height:5px;border-radius:3px;bottom:8px;background:#1B2430}
.k{position:absolute;width:44px;height:44px;border-radius:22px;background:#F1F4F7;display:grid;place-items:center}.pill{position:absolute;left:50%;transform:translateX(-50%);height:44px;border-radius:22px;background:#F1F4F7;display:flex;align-items:center;gap:8px;padding:0 18px;font-weight:500;font-size:16px;white-space:nowrap}
.m{color:#5B6673;font-size:15px;line-height:20px}.h{left:20px;right:20px;font-family:"Inter Display",Inter;font-weight:600;letter-spacing:-.022em;text-wrap:balance}
.btn{position:absolute;left:20px;right:20px;height:54px;border-radius:27px;background:#A0219B;color:#fff;font-weight:600;display:flex;align-items:center;justify-content:center;white-space:nowrap}
.u{color:#8F5500;font-weight:600;background:radial-gradient(circle,#B26A00 1.1px,transparent 1.3px) 0 100%/5px 3px repeat-x;padding-bottom:5px}
.t{position:absolute;font-weight:500;white-space:nowrap;letter-spacing:-.02em}'''
def ic(d,s=20,w=1.9,x=''): return f'<svg width={s} height={s} viewBox="0 0 24 24" fill=none stroke=currentColor stroke-width={w} stroke-linecap=round stroke-linejoin=round style="flex:none;{x}">{d}</svg>'
L,Rr='<path d="M15 5l-7 7 7 7"/>','<path d="M9 5l7 7-7 7"/>'
HON='ManuLinea liest, was zu sehen ist. Namen und Daten bitte immer im Original prüfen.'
def page(name,se,body):
    y=24 if se else 58
    top=(f'<div class=stse><b>9:41</b><span>{BAT}</span></div>' if se else f'<div class=st><b>9:41</b><i></i>{BAT}</div><div class=home></div>')
    top+=f'<div class=k style="left:20px;top:{y}px">{ic("<path d=\'M6 6l12 12M18 6L6 18\'/>",20,2.2)}</div><div class=pill style="top:{y}px">Heutiges Deutsch {ic("<path d=\'M8 9.500l4-4 4 4M8 14.500l4 4 4-4\'/>",16,2.2)}</div><div class=k style="right:20px;top:{y}px">{ic("<path d=\'M12 15V4M8 7.500L12 3.500l4 4M7 11H5v9h14v-9h-2\'/>",21)}</div>'
    open(name+('-se' if se else '')+'.html','w').write(f'<!doctype html><html lang=de><meta charset=utf-8><title>ManuLinea Lesung {name}</title><style>{CSS}</style><body>{top}{body}')
def foot(y,hy): return f'<div class="a m" style="left:20px;right:20px;top:{hy}px;font-size:13px;line-height:17px">{HON}</div><div class=btn style="top:{y}px">In die Mappe</div>'
for se in (0,1):
    w=375 if se else 420
    # a: das ganze Blatt
    c=dict(sub=74,h=94,f=26,lh=31,img=162,row=516,hon=563,b=605) if se else dict(sub=124,h=146,f=33,lh=39,img=250,row=656,hon=744,b=798)
    ih=w*1238/1346
    svg=f'''<svg class=a style="left:0;top:{c['img']}px" width={w} height={ih:.1f} viewBox="0 0 1346 1238"><defs><filter id=s x=-10% y=-30% width=120% height=160%><feGaussianBlur stdDeviation=9 /></filter><mask id=q><rect width=1346 height=1254 fill=#fff /><g fill=#000 filter=url(#s)><path d="M112 38H1136V128L1040 134 985 186H935V136H440V180H372V136H112z"/></g><rect x=150 y=678 width=262 height=84 rx=14 fill=#000 opacity=.75 filter=url(#s) /></mask></defs><image href=img/brief.jpg width=1346 height=1254 /><image href=img/brief-ruhig.jpg width=1346 height=1254 mask=url(#q) /><path d="M168 768H404" stroke=#B26A00 stroke-width=8 stroke-linecap=round stroke-dasharray="0 17"/></svg>'''
    r=f'''<div class=a style="left:20px;right:8px;top:{c['row']}px;height:44px;display:flex;align-items:center;justify-content:space-between;white-space:nowrap"><span class=u>1 Wort prüfen</span><span style="display:flex;align-items:center;font-weight:500"><span style="width:44px;height:44px;display:grid;place-items:center;color:#A9B2BD">{ic(L,20,2.3)}</span>Zeile 1 von 14<span style="width:44px;height:44px;display:grid;place-items:center;color:#A0219B">{ic(Rr,20,2.3)}</span></span></div>'''
    page('a',se,f'''<div class="a m" style="left:20px;top:{c['sub']}px">Fanny an Wilhelm, 1829</div><div class="a h" style="top:{c['h']}px;font-size:{c['f']}px;line-height:{c['lh']}px">Lieber Wilhelm,<br>Mutter will fahren.</div>{svg}{r}'''+foot(c['b'],c['hon']))
    # b: Wort für Wort
    c=dict(sub=136,h=74,f=26,lh=31,y=172,s=.59,st=106,tx=22,gap=.30,row=499,hon=561,b=605,n=3) if se else dict(sub=196,h=114,f=33,lh=39,y=232,s=.665,st=110,tx=23,gap=.42,row=682,hon=747,b=798,n=4)
    out='';s=c['s']
    rows=[[('lieber','Lieber'),('wilhelm','Wilhelm,')],[('mutter','Mutter'),('will','will'),('fahren','fahren.')],[('fuer','Für'),('mich','mich'),('sag','sag'),('ich','ich'),('dir','dir')],[('nur','nur'),('soviel','so viel,'),('dass','dass,')]]
    G=[22,24,24,38]
    for i,row in enumerate(rows[:c['n']]):
        x=20; base=c['y']+i*c['st']+48*s+8
        for k,t in row:
            pw,ph,up=P[k]
            out+=f'<img class=a src=img/{k}.png style="left:{x:.1f}px;top:{base-up*s:.1f}px;width:{pw*s:.1f}px;height:{ph*s:.1f}px"><div class=t style="left:{x:.1f}px;top:{base+46*s:.1f}px;font-size:{c["tx"]}px;line-height:{c["tx"]+6}px">{t}</div>'
            x+=pw*s+G[i]*s
    pw,ph,up=P['heister']; hs=.29
    r=f'''<div class=a style="left:20px;right:20px;top:{c['row']}px;height:52px;border-radius:16px;background:#FBF3E6;display:flex;align-items:center;padding:0 12px 0 14px;gap:12px;white-space:nowrap"><img src=img/heister.png style="width:{pw*hs:.0f}px;height:{ph*hs:.0f}px"><span style="color:#8F5500;font-weight:600">„Heister“ prüfen</span><span style="margin-left:auto;display:flex;align-items:center;gap:4px;color:#8F5500;font-size:15px">Zeile 8 {ic(Rr,16,2.3)}</span></div>'''
    page('b',se,f'''<div class="a h" style="top:{c['h']}px;font-size:{c['f']}px;line-height:{c['lh']}px">13 von 14 Zeilen<br>sicher gelesen</div><div class="a m" style="left:20px;top:{c['sub']}px">Fanny an Wilhelm, 1829</div><div class="a m" style="right:20px;top:{c['sub']}px">Zeile 1 bis 2 von 14</div>{out}{r}'''+foot(c['b'],c['hon']))
