import math
from PIL import ImageFont
exec(open('/tmp/ez/entwuerfe16/Wegbuch/gen.py').read().split("css=")[0])
def ms(t,s,b):return ImageFont.truetype(D+'a/SofiaSans-%s.ttf'%('SemiBold' if b else 'Regular'),100).getlength(t)*s/100
def inter(a,b):return a[0]<b[2] and b[0]<a[2] and a[1]<b[3] and b[1]<a[3]
def foot(p,b):
    if b[1]<=p[1]<=b[3]:return (b[0] if p[0]<b[0] else b[2],min(max(p[1],b[1]+12),b[3]-12))
    return (min(max(p[0],b[0]+14),b[2]-14),b[3] if b[3]<p[1] else b[1])
def crosses(a,b,bx):
    n=max(8,math.ceil(math.dist(a,b)/3))
    return any(inter(q,(a[0]+(b[0]-a[0])*i/n-2,a[1]+(b[1]-a[1])*i/n-2,a[0]+(b[0]-a[0])*i/n+2,a[1]+(b[1]-a[1])*i/n+2)) for i in range(n+1) for q in bx)
def meet(a,b,c,d):
    s=lambda p,q,r:(q[0]-p[0])*(r[1]-p[1])-(q[1]-p[1])*(r[0]-p[0])
    return s(a,b,c)*s(a,b,d)<0 and s(c,d,a)*s(c,d,b)<0
def run(w,h,weights,label,st,en):
    r=R(w,h);L=r.len
    def car(d):
        x,y=r.pt(d);x-=r.car/2;y-=r.car/2+7;return x+.07*r.car,y+.29*r.car,x+.94*r.car,y+.75*r.car
    d=L
    while not(car(d)[0]>=6 and car(d)[1]>=2):d-=4
    stop=d;free=L-stop+r.car*.08
    W=list(weights);bf=sum(W[:-1]);sh=free/L;W[-1]=max(W[-1],bf*sh/(1-sh))
    t=sum(W);a=0;rg=[]
    for v in W:rg.append((a,a+v/t*L));a=rg[-1][1]
    at=min(rg[-1][0]+r.car*.08,stop);cb=car(at)
    lo,hi=rg[-2];p1,p2=r.pt(lo),r.pt(hi)
    near=lambda x,y,rng=None:min(((math.hypot(px-x,py-y),wy) for (px,py),wy in zip(r.L,r.way)))
    # Text
    txt=None
    pin=lambda p:(p[0]-8,p[1]-8,p[0]+8,p[1]+8)
    for s in range(34,11,-1):
        tw=ms(label,s,False);th=s*.74
        for k in range(40):
            m=(lo+hi)/2+(k+1)//2*8*(1 if k%2 else -1)
            if m-tw/2<lo+5 or m+tw/2>hi-5:continue
            x,y=r.pt(m);an=r.ang(m)
            c=[(x+u*math.cos(an)-v*math.sin(an),y+u*math.sin(an)+v*math.cos(an)) for v in(-th/2,th/2) for u in(-tw/2,0,tw/2)]
            if all(12<=q[0]<=w-12 and near(q[0],q[1]/.64)[0]<=r.half-9 for q in c):
                b=(min(q[0] for q in c),min(q[1] for q in c),max(q[0] for q in c),max(q[1] for q in c))
                if not any(inter(b,q) for q in(pin(p1),pin(p2),cb)):txt=(s,b);break
        if txt:break
    hidden=cb[0]-7<=p2[0]<=cb[2]+7 and cb[1]-7<=p2[1]<=cb[3]+7
    P=r.half+4
    onroad=lambda x,y:any(math.hypot(px-x,py+l/.64-y/.64)<P for px,py in r.L for l in(0,5,10))
    def sign(n,sd,p,tall,lean,avoid,posts):
        sw,sh=((max(ms(n,16,True),ms(sd,14,False))+22,44) if tall else (ms(n,14,True)+6+ms(sd,14,False)+18,28));air=6 if tall else 1;best=None;nr=1e9
        for dy in range(-150,121,6):
            for dx in range(-210,211,10):
                f=math.hypot(dx-lean,dy)
                if f>=nr:continue
                b=(p[0]+dx-sw/2,p[1]+dy-sh/2,p[0]+dx+sw/2,p[1]+dy+sh/2)
                if b[0]<14 or b[1]<2 or b[2]>w-14 or b[3]>h-2:continue
                ft=foot(p,b)
                if math.dist(p,ft)>110:continue
                wd=(b[0]-air,b[1]-air,b[2]+air,b[3]+air)
                if any(inter(q,wd) for q in avoid) or crosses(p,ft,avoid):continue
                if any(crosses(q[0],q[1],[(b[0]-3,b[1]-3,b[2]+3,b[3]+3)]) or meet(p,ft,q[0],q[1]) for q in posts):continue
                xs=[b[0]+i*4 for i in range(int(sw/4)+1)]+[b[2]];ys=[b[1]+i*4 for i in range(int(sh/4)+1)]+[b[3]]
                if any(onroad(x,y) for x in xs for y in ys):continue
                nr=f;best=(p,ft,b)
        return best
    bl=[cb]+([txt[1]] if txt else [])
    if not hidden:
        for A,B,le in((1,1,0),(1,0,0),(1,0,-50),(0,1,0),(0,0,0),(0,0,-50)):
            res=[]
            for o in((0,1),(1,0)):
                av=list(bl);po=[];ok=[]
                for i in o:
                    q=(p1,p2)[i];s=sign(*((st,en)[i]),q,(A,B)[i],le if i==0 else 0,av+[pin((p1,p2)[1-i])],po)
                    if not s:break
                    po.append(s);av.append(s[2]);ok.append(s)
                if len(ok)==2:res.append(ok)
            if res:return txt,'zwei',A,B,[[round(v) for v in s[2]] for s in res[0]]
    for tall in(1,0):
        s=sign(st[0],st[1]+' bis '+en[1],p1,tall,0,bl+([] if hidden else [pin(p2)]),[])
        if s:return txt,'eins' ,tall,[round(v) for v in s[2]],'hidden' if hidden else ''
    return txt,'KEIN'
if __name__=='__main__':
    for s in((420,320),(402,302),(375,214)):
        print(s,run(*s,[18,20 if 0 else 13,62,17],'7 km ?',('Büro','84.333'),('Stadtwerke','84.340')))
        print(s,run(*s,[13+5,13,13,49,17],'7 km ?',('Büro','84.333'),('Stadtwerke','84.340')))
