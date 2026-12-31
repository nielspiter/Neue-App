import math
from PIL import Image
from shapely.geometry import Polygon, LineString, Point
P='/tmp/bl/b/Hausrunde/'
A=Image.open(P+'air/Hausrunde-4-heute.jpg').convert('RGB');S=Image.open(P+'se/Hausrunde-4-heute.jpg').convert('RGB')
A.resize((840,1824),Image.LANCZOS).save('heute.png')
A.crop((0,0,748,108)).save('bild/sb-air.png');A.crop((0,1472,748,1624)).save('bild/tab-air.png')
S.crop((0,0,913,50)).save('bild/sb-se.png');S.crop((0,1486,913,1624)).save('bild/tab-se.png')
for box,n in (((162,1036,236,1092),'rad'),((582,1036,624,1092),'gehen')):
    c=S.crop(box).convert('L');al=c.point(lambda v:max(0,min(255,int((228-v)*255/205))));i=Image.new('RGBA',c.size,(17,19,24,255));i.putalpha(al);i.save('bild/%s.png'%n)
t=Image.open('bild/tab-se.png')
from PIL import ImageDraw
dr=ImageDraw.Draw(t);dr.rectangle((0,0,t.width,11),fill=(255,255,255));dr.line((0,2,t.width,2),fill=(218,221,225));dr.rounded_rectangle((97,2,161,9),3,fill=(17,19,24))
t.save('bild/tab-se.png')
# --- Beispieldaten wie Demo.swift
def loop(m,w,seed):
    n=max(60,int(m/10));r=lambda a:1+w*math.sin(3*a+seed)*.5+w*.3*math.cos(5*a+seed)
    raw=[(r(a)*math.cos(a),r(a)*math.sin(a)*.7) for a in (k/n*2*math.pi for k in range(n+1))]
    per=sum(math.dist(raw[k],raw[k-1]) for k in range(1,n+1));s=m/per
    return [(x*s,y*s,280+18*math.sin(k/n*2*math.pi+seed)+6*math.sin(4*k/n*2*math.pi)) for k,(x,y) in enumerate(raw)]
def timed(sh,pace,pk=[]):
    t=d=0;o=[(0,0)]
    for i in range(1,len(sh)):
        l=math.dist(sh[i][:2],sh[i-1][:2]);km=int(d/1000);own=pk[km] if km<len(pk) else 1
        d+=l;t+=l/1000*pace*(1+.03*math.sin(i/37))*own+max(0,sh[i][2]-sh[i-1][2])*1.5;o.append((d,t))
    return o
lake=loop(7400,.22,1);PK=[1.02,.97,.99,1,1.04,1.07,.98,1]
last=timed(lake,312,PK);best=timed(lake,310.3)
runs=[timed(lake,p)[-1][1] for p in (310.3,318,321,324,327)]
f=lambda t:'%d:%02d'%divmod(round(t),60)
B=best[-1][1];L=last[-1][1]
at=next(d for d,t in last if t>=B);miss=last[-1][0]-at
print(f(B),f(L),round(L)-round(B),'fehlen m',miss,[f(t) for t in runs],[round(t-B) for t in runs])
base=[(x,-y) for x,y,_ in lake]
def fit(w,h,m):
    xs=[p[0] for p in base];ys=[p[1] for p in base]
    s=min((w-2*m)/(max(xs)-min(xs)),(h-2*m)/(max(ys)-min(ys)))
    return [(w/2+(x-(max(xs)+min(xs))/2)*s,h/2+(y-(max(ys)+min(ys))/2)*s) for x,y in base]
def path(pts,close=False): return 'M'+'L'.join('%.1f %.1f'%p for p in pts)+('Z' if close else '')
def ring(pts,off):
    g=Polygon(pts).buffer(off+45,quad_segs=64).buffer(-45,quad_segs=64);e=g.exterior;N=360
    c=[(q.x,q.y) for q in (e.interpolate(k/N,normalized=True) for k in range(N))]
    for _ in range(6): c=[((c[k-1][0]+2*c[k][0]+c[(k+1)%N][0])/4,(c[k-1][1]+2*c[k][1]+c[(k+1)%N][1])/4) for k in range(N)]
    return c+[c[0]]
def fromstart(r,p0):
    r=r[:-1];i=min(range(len(r)),key=lambda k:math.dist(r[k],p0));r=r[i:]+r[:i]+[r[i]]
    # Laufrichtung der Runde: vom Start aus nach oben (y kleiner)
    if r[6][1]>r[0][1]: r=r[::-1]
    return r
def svgA(w,h,big):
    R=76 if big else 68;W=w-R+4
    p=[(x,y) for x,y in fit(W,h,12)]
    g=ring(p,0);o=ring(p,9);f=max(o,key=lambda q:0-math.dist(q,p[0]));f=((f[0]+p[0][0])/2,(f[1]+p[0][1])/2)
    cx,cy=w-R-3,f[1]
    ls=LineString(p);pm=ls.length/7400;k=(52 if big else 44)/(miss*pm)
    fx,fy=cx-(6 if big else 3),cy-(20 if big else 17)
    T=lambda q:(fx+(q[0]-p[0][0])*k,fy+(q[1]-p[0][1])*k)
    n=len(p);seg=lambda a,b,off:shift([T(ls.interpolate((d*pm)%ls.length).coords[0]) for d in range(a,b+1,6)],off)
    def shift(c,off):
        r=[]
        for i,q in enumerate(c):
            a,b=c[max(0,i-1)],c[min(len(c)-1,i+1)];dx,dy=b[0]-a[0],b[1]-a[1];l=math.hypot(dx,dy) or 1
            r.append((q[0]-dy/l*off,q[1]+dx/l*off))
        return r
    e=int(7400-miss);L1=-11;L2=11
    pre=7400-420
    grn=seg(pre,7398,L1);blk=seg(pre,e,L2);gap=seg(e,7398,L2);ng=seg(2,420,L1);nb=seg(2,420,L2)
    d=blk[-1]
    li=''.join(f'<path d="{path(x)}" fill=none stroke="{c}" stroke-width={t} {e2} />' for x,c,t,e2 in ((ng,'#D9DFE4',11,''),(nb,'#D9DFE4',11,''),(grn,'#5E7300',12,''),(grn,'#B8E600',11,''),(gap,'#C9372F',4,'stroke-dasharray="1 7.5" stroke-linecap=round'),(blk,'#111318',11,'')))
    fs=17 if big else 16
    return f'''<svg width={w} height={h} viewBox="0 0 {w} {h}"><defs><clipPath id=l{h}><circle cx={cx} cy={cy:.1f} r={R} /></clipPath></defs>
<path d="{path(o,1)}" fill=none stroke="#111318" stroke-width=5 /><path d="{path(g,1)}" fill=none stroke="#5E7300" stroke-width=8 /><path d="{path(g,1)}" fill=none stroke="#B8E600" stroke-width=7 />
<circle cx={cx} cy={cy:.1f} r={R+2} fill="#fff" /><g clip-path="url(#l{h})">{li}
<path d="M{fx-27:.1f} {fy:.1f}H{fx+27:.1f}" stroke="#fff" stroke-width=9 /><path d="M{fx-27:.1f} {fy:.1f}H{fx+27:.1f}" stroke="#111318" stroke-width=3.5 stroke-linecap=round />
<circle cx={d[0]:.1f} cy={d[1]:.1f} r=10 fill="#111318" stroke="#fff" stroke-width=2.5 />
<text x={fx-33:.1f} y={fy+5:.1f} text-anchor=end font-size=15 fill="#111318">Ziel</text>
<text x={(d[0]+11):.1f} y={(d[1]+fy)/2+4:.1f} font-size={fs} font-weight=600 fill="#C9372F">{round(miss/10)*10} m</text></g>
<circle cx={cx} cy={cy:.1f} r={R} fill=none stroke="#111318" stroke-width=2 /></svg>'''
def svgB(w,h,big):
    per=.46 if big else .30
    secs=sorted([0,round(L)-round(B)]+[round(t)-round(B) for t in runs[1:]])
    mx=secs[-1]*per;m=mx+4;p=fit(w,h,m);out=''
    def lab(r,q,txt,fs,col,wt,pad):
        ls=LineString(r+[r[0]]);x,y=min(((x,y) for x,y in r if (y>h/2)==(q[1]>.5)),key=lambda c:abs(c[0]-w*q[0]));
        ww=len(txt)*fs*.5+pad
        return f'<rect x={x-ww/2:.1f} y={y-fs*.62:.1f} width={ww:.1f} height={fs*1.24:.1f} rx=4 fill="#fff"/><text x={x:.1f} y={y+fs*.35:.1f} text-anchor=middle font-size={fs} font-weight={wt} fill="{col}">{txt}</text>'
    labs=''
    for s in secs[::-1]:
        r=ring(p,s*per)
        if s==0: out+=f'<path d="{path(r,1)}" fill=none stroke="#5E7300" stroke-width=9 /><path d="{path(r,1)}" fill=none stroke="#B8E600" stroke-width=8 />'
        elif s==round(L)-round(B): out+=f'<path d="{path(r,1)}" fill=none stroke="#111318" stroke-width=5 stroke-linejoin=round />'
        else: out+=f'<path d="{path(r,1)}" fill=none stroke="#AEB7C1" stroke-width=2 />'
    return f'<svg width={w} height={h} viewBox="0 0 {w} {h}">{out}{labs}</svg>'
CSS='''*{box-sizing:border-box;margin:0;padding:0}'''+''.join(f'@font-face{{font-family:J;font-weight:{w};src:url(bild/Jost-{n}.ttf)}}' for w,n in ((300,'Light'),(400,'Regular'),(500,'Medium'),(600,'SemiBold')))+'''
body{font:400 16px/22px J;color:#111318;background:#fff;position:relative;height:100vh;overflow:hidden;font-variant-numeric:tabular-nums}
.sb,.tab{display:block;width:100%}.tab{position:absolute;bottom:0;left:0}main{padding:0 16px}.g{color:#5F6673}
h1{font:600 30px/36px J}.top{display:flex;justify-content:space-between;align-items:baseline;gap:12px;white-space:nowrap}
.pic{position:relative;margin:0 -4px}.pic svg{display:block}
.mid{position:absolute;inset:0;display:flex;flex-direction:column;align-items:center;justify-content:center;text-align:center}
.k{background:#111318;color:#fff;height:56px;border-radius:16px;display:flex;align-items:center;justify-content:center;font:500 17px J}
.r{display:flex;gap:10px;margin-top:10px}.r div{flex:1;height:44px;border-radius:22px;background:#EDF1F4;display:flex;align-items:center;justify-content:center;gap:9px;font:500 16px J}.r img{height:21px;mix-blend-mode:multiply}
.w{display:flex;justify-content:space-between;align-items:baseline;font-weight:500;font-size:17px}.w span:last-child{font-weight:400;font-size:18px}
.ro{display:flex;justify-content:space-between;align-items:center;height:48px;margin-top:14px;border-top:1px solid #E8EBEF;font-weight:500;font-size:17px}.ro .g{font-weight:400}.ro svg{margin-left:10px;vertical-align:-1px}.u{display:flex;justify-content:space-between}.se .ro{margin-top:12px;height:40px}.bar{height:8px;border-radius:4px;background:#D9DFE4;margin-top:6px;overflow:hidden}.bar i{display:block;height:8px;width:52%;border-radius:4px;background:#111318}
.li{display:flex;align-items:center;height:50px;border-top:1px solid #E8EBEF;font-weight:500;font-size:17px}.li img{height:34px;width:46px;object-fit:contain;margin-right:12px}.li b{margin-left:auto;font-weight:500;font-size:18px}
'''
S.crop((60,1440,180,1486)).save('bild/x.png')
A.crop((24,1224,130,1314)).save('bild/arbeitsweg.png');A.crop((24,1336,130,1420)).save('bild/kirchberg.png')
def page(css,air,se):
    return f'''<!doctype html><meta charset=utf-8><style>{CSS}{css}
.se{{display:none}}@media(max-height:700px){{.air{{display:none}}.se{{display:block}}.r{{margin-top:8px}}}}</style><div class=air><img class=sb src=bild/sb-air.png>{air}<img class=tab src=bild/tab-air.png></div><div class=se><img class=sb src=bild/sb-se.png>{se}<img class=tab src=bild/tab-se.png></div>'''
K='<div class=k>Lauf starten</div><div class=r><div><img src=bild/rad.png>Rad</div><div><img src=bild/gehen.png>Gehen</div></div>'
W='<div class=wk><div class=w><span>Woche</span><span>15,6 / 30,0 km</span></div><div class=bar><i></i></div></div>'
O='''<div class=ot><div class=w style="padding-bottom:6px"><span>Weitere Runden</span><span class=g style="font-size:14px">Bestzeit</span></div>
<div class=li><img src=bild/arbeitsweg.png>Arbeitsweg<b>27:24</b></div><div class=li><img src=bild/kirchberg.png>Kirchberg-Schleife<b>29:10</b></div></div>'''
R='<div class=ro><span>Weitere Runden</span><span class=g>2<svg width=9 height=15 viewBox="0 0 9 15"><path d="M1.5 1.5l6 6-6 6" fill=none stroke="#5F6673" stroke-width=2 stroke-linecap=round stroke-linejoin=round /></svg></span></div>'
m=round(miss/10)*10
def a(big):
    w,h=(396,290) if big else (351,256)
    return f'''<main class=A><div class=top><h1>Seerunde</h1><span class=g>7,4 km · 6 Läufe</span></div>
<div class=pic style="{'' if big else 'margin:0'}">{svgA(w,h,big)}<div class="mid ma"><div class=z>+36 s</div><div class=q>zur Bestzeit 39:43</div></div></div>
<p class=cap>Grün: Bestzeit im Ziel. Schwarz: dein letzter Lauf.</p>{K}{W}{O if big else R}</main>'''
def b(big):
    w,h=(396,340) if big else (351,262)
    return f'''<main class=B><div class=top><h1>Platz 2 von 6</h1></div><p class=u>Dein letzter Lauf auf der Seerunde<span class=g>7,4 km</span></p>
<div class=pic style="{'' if big else 'margin:0'}">{svgB(w,h,big)}<div class=mid><div class=le><i style="background:#B8E600;height:8px"></i>Bestzeit<b>39:43</b></div><div class=le><i style="background:#111318;height:5px"></i>zuletzt<b class=re>+36 s</b></div></div></div>
<p class=cap>Jeder Ring ein Lauf. Je weiter außen, desto langsamer.</p>{K}{W}{R}</main>'''
open('a.html','w').write(page('''.top{padding-top:8px}.ma{right:112px;left:12px}.se .ma{right:116px;left:8px}.pic{margin-top:14px}.z{font:600 56px/58px J;color:#C9372F;letter-spacing:-1px}.q{font:400 17px/24px J}.cap{margin:14px 0 16px;font-size:16px}.wk{margin-top:24px}.ot{margin-top:24px}
.se .top{padding-top:4px}.se .z{font-size:44px;line-height:46px}.se .cap{margin:4px 0 10px;font-size:15px;line-height:20px}.se .wk{margin-top:14px}''',a(1),a(0)))
open('b.html','w').write(page('''.top{padding-top:10px}h1{font-size:38px;line-height:44px}.u{font-size:17px}.pic{margin-top:16px}.le{display:grid;grid-template-columns:22px 66px 62px;align-items:center;text-align:left;font-size:16px;line-height:30px}.le i{width:16px;border-radius:4px}.le b{font-weight:600;font-size:20px;text-align:right}.re{color:#C9372F}.cap{margin:16px 0 20px;color:#5F6673}.wk{margin-top:26px}
.se .top{padding-top:4px}.se h1{font-size:30px;line-height:34px}.se .u{font-size:16px;line-height:20px}.se .pic{margin-top:6px}.se .le{line-height:26px;font-size:15px;grid-template-columns:20px 58px 56px}.se .le b{font-size:18px}.se .cap{margin:6px 0 10px;font-size:14px;line-height:18px}.se .wk{margin-top:14px}''',b(1),b(0)))
