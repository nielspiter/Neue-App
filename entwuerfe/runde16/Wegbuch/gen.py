import math,os
D='/tmp/ez/entwuerfe16/Wegbuch/'
T=[(-70,392),(40,372),(150,366),(262,362),(338,330),(362,268),(322,212),(236,186),(150,166),(62,128),(-24,92),(-100,66)]
class R:
    def __init__(s,w,h):
        s.w,s.h=w,h;W=w/402;H=h/270;s.half=32*min(W,1)*(.9 if h<230 else 1);s.car=116*W
        p=[(x*W,y*H) for x,y in T];L=[]
        c=lambda a,b,c,d,t:.5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3)
        for i in range(len(p)-1):
            q=[p[max(i-1,0)],p[i],p[i+1],p[min(i+2,len(p)-1)]]
            for k in range(16):L.append(tuple(c(*[z[j] for z in q],k/16) for j in(0,1)))
        L.append(p[-1]);s.L=L;s.way=[0]
        for i in range(1,len(L)):s.way.append(s.way[-1]+math.dist(L[i-1],L[i]))
        s.len=s.way[-1]
    def g(s,d):
        i=max(next((k for k,v in enumerate(s.way) if v>=d),len(s.way)-1),1);a,b=s.L[i-1],s.L[i]
        t=min(max((d-s.way[i-1])/max(s.way[i]-s.way[i-1],.001),0),1)
        return a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t,b[0]-a[0],b[1]-a[1]
    def pt(s,d):x,y,_,_=s.g(d);return x,y*.64
    def ang(s,d):
        _,_,x,y=s.g(d);a=math.atan2(y*.64,x)
        return a-math.pi if a>math.pi/2 else a+math.pi if a<-math.pi/2 else a
    def out(s,a,b,h,dn=0):
        l,r=[],[]
        for d in [a]+[v for v in s.way if a<v<b]+[b]:
            x,y,dx,dy=s.g(d);n=max(math.hypot(dx,dy),.001);nx,ny=-dy/n*h,dx/n*h
            l.append((x+nx,(y+ny)*.64+dn));r.append((x-nx,(y-ny)*.64+dn))
        return ' '.join(f'{x:.1f},{y:.1f}' for x,y in l+r[::-1])
C={'bus':('#1F4FD8','#1639A0','#fff'),'com':('#8FAEF6','#5F82D6','#14171F'),'open':('#FFC72C','#D99A00','#14171F'),'ahead':('#E7EAF1','#C9CEDA','#14171F')}
def road(w,h,parts,car_ahead,signs):
    r=R(w,h);tot=sum(p[1] for p in parts);at=0;rg=[]
    for p in parts:rg.append((at,at+p[1]/tot*r.len));at=rg[-1][1]
    o='<svg width="%d" height="%d" style="display:block"><defs><filter id=b><feGaussianBlur stdDeviation=6 /></filter></defs>'%(w,h)
    for p,(a,b) in zip(parts,rg):
        if p[0]:o+=f'<polygon points="{r.out(a+3,b-3,r.half,15)}" fill="#14204A" opacity=".16" filter="url(#b)"/>'
    for p,(a,b) in zip(parts,rg):
        if p[0]:
            for d in range(9,0,-1):o+=f'<polygon points="{r.out(a+2,b-2,r.half,d)}" fill="{C[p[0]][1]}"/>'
    for p,(a,b) in zip(parts,rg):
        if p[0]:
            o+=f'<polygon points="{r.out(a+2,b-2,r.half)}" fill="{C[p[0]][0]}"/><polygon points="{r.out(a+2,b-2,r.half-4)}" fill="none" stroke="#fff" stroke-opacity=".7" stroke-width="1.2"/>'
            if p[2]:
                m=(a+b)/2+p[4];x,y=r.pt(m);o+=f'<text x="{x:.1f}" y="{y:.1f}" transform="rotate({math.degrees(r.ang(m)):.1f} {x:.1f} {y:.1f})" text-anchor="middle" dominant-baseline="central" font-size="{p[3]}" font-weight="{400 if p[3]>20 else 600}" fill="{C[p[0]][2]}">{p[2]}</text>'
    c=rg[-1][0]+r.car*car_ahead;x,y=r.pt(c)
    o+=f'<ellipse cx="{x+2}" cy="{y+3}" rx="{r.car*.28}" ry="{r.car*.1}" transform="rotate(20 {x} {y})" fill="#0B1530" opacity=".3" filter="url(#b)"/><image href="a/strassenauto.png" x="{x-r.car/2}" y="{y-r.car/2-7}" width="{r.car}" height="{r.car}"/>'
    for i,name,stand,dx,dy in signs:
        x,y=r.pt(rg[i][0]);W=max(len(name)*8.4,len(stand)*7.3)+22;H=44 if stand else 28;X,Y=x+dx-W/2,y+dy-H/2
        o+=f'<line x1="{x}" y1="{y}" x2="{min(max(x,X+14),X+W-14)}" y2="{Y+H if Y+H<y else Y}" stroke="#14171F" stroke-width="2"/><circle cx="{x}" cy="{y}" r="5.5" fill="#fff"/><circle cx="{x}" cy="{y}" r="3.5" fill="#14171F"/><rect x="{X}" y="{Y}" width="{W}" height="{H}" rx="11" fill="#fff" style="filter:drop-shadow(0 3px 5px rgba(20,32,74,.18))"/><text x="{X+W/2}" y="{Y+(15 if stand else 14)}" text-anchor="middle" dominant-baseline="central" font-size="{16 if stand else 15}" font-weight="600">{name}</text>'+(f'<text x="{X+W/2}" y="{Y+31}" text-anchor="middle" dominant-baseline="central" font-size="14" fill="#5D6472">{stand}</text>' if stand else '')
    return o+'</svg>'
css='''@font-face{font-family:F;font-weight:400;src:url(a/SofiaSans-Regular.ttf)}@font-face{font-family:F;font-weight:600;src:url(a/SofiaSans-SemiBold.ttf)}@font-face{font-family:F;font-weight:700;src:url(a/SofiaSans-Bold.ttf)}
*{box-sizing:border-box;margin:0;padding:0}body{font:400 18px/23px F;color:#14171F;background:#fff}.s{position:relative;overflow:hidden;background:#fff;display:none}.s:target{display:block}
.p{padding:0 20px}.g{color:#5D6472;font-size:16px;line-height:21px}h1{font:600 34px/40px F;letter-spacing:-.01em}.btn{height:54px;border-radius:27px;background:#1F4FD8;color:#fff;font-weight:700;display:flex;align-items:center;justify-content:center}
.row{display:flex;align-items:center;min-height:50px;border-bottom:1px solid #E6E9EF;gap:12px}.row>span:nth-last-child(2){flex:1}.ch{color:#5D6472;font-size:20px}
.num{width:28px;height:28px;border-radius:14px;background:#EAF0FD;color:#1F4FD8;font-weight:600;font-size:16px;display:flex;align-items:center;justify-content:center;flex:none}
.tab{position:absolute;left:0;right:0;bottom:0;display:flex;background:#fff;border-top:1px solid #E6E9EF;padding-top:8px}.tab div{flex:1;text-align:center;font:600 12px/15px F;color:#5D6472}.tab i{display:block;height:24px;width:24px;margin:0 auto 4px;border:2px solid;border-radius:7px}
.miss{background:#FFC72C;border-radius:12px;padding:2px 9px;font-size:14px;line-height:19px}.st{position:absolute;top:18px;left:40px;font:600 16px Inter}'''
def frame(id,w,h,body):
    se=w<400;return f'<div class=s id={id} style="width:{w}px;height:{h}px"><div class=st>9:41</div><div style="padding-top:{20 if se else 54}px">{body}</div><div class=tab style="height:{52 if se else 84}px">'+''.join(f'<div style="{"color:#14171F" if i==0 else ""}">{"" if False else "<i></i>"}{t}</div>' for i,t in enumerate(['Eingang','Fahrten','Neu','Bericht','Mehr']))+'</div></div>'
def z1(id,w,h):
    se=w<400;rh=190 if se else 296
    st=['Beim Losfahren: „Fahrt starten“','Beim Ankommen: Tacho und Ziel','Danach: 7 Tage Zeit zum Einordnen']
    b=f'<div class="p g" style="height:44px;padding-top:14px;margin-top:4px">Kombi, BI-WB 214</div><div class=p><h1>Bereit für die erste Fahrt</h1></div><div style="position:relative;margin-top:0">'
    b+=road(w,rh,[(None,12,'',0,0),('ahead',17,'',0,0)],1.1,[])
    b+=f'<div class=p style="position:absolute;left:0;bottom:{4 if se else 12}px"><div class=g>Ihr Buch beginnt bei</div><div style="font-size:{34 if se else 52}px;line-height:{40 if se else 58}px">84.118 km</div></div></div>'
    b+='<div class=p style="margin-top:%dpx">'%(4 if se else 12)+f'<div class=btn>Fahrt starten</div><div style="margin-top:{8 if se else 18}px">'
    for i,t in enumerate(st):b+=f'<div style="display:flex;gap:12px;align-items:center;min-height:{34 if se else 42}px"><span class=num>{i+1}</span><span>{t}</span></div>'
    b+='</div><div class=row style="margin-top:8px;border-top:1px solid #E6E9EF"><span>Fahrt von Hand</span><span class=ch>›</span></div><div class=row style="border:0"><span>Fahrten automatisch erkennen</span><span class=g>aus ›</span></div></div>'
    return frame(id,w,h,b)
def z2(id,w,h):
    se=w<400;rh=214 if se else 320
    X,Y=(-98,-40) if se else (-110,-58)
    b=f'<div class="p g" style="height:44px;padding-top:14px;margin-top:4px">Kombi, 84.340 km</div><div class=p><h1>Es fehlt: Reisezweck</h1></div>'
    b+=road(w,rh,[('bus',18,'',18,0),('com',13,'13 km',17,0),('com',13,'13 km',17,0),('open',49,'7 km ?',30 if se else 34,-14),('ahead',28,'',0,0)],.08,[(3,'Büro','84.333 bis 84.340',X,Y)])
    b+='<div class=p style="margin-top:4px"><div style="font:600 25px/30px F">Büro → Stadtwerke</div><div class=g>Heute, 9:05 bis 9:20</div>'
    ck='<svg width=22 height=22 viewBox="0 0 24 24" fill=none stroke=#1F4FD8 stroke-width=2.6 stroke-linecap=round><path d="M5 13l4.5 4.5L19 7"/></svg>'
    row=lambda m,a,v,x='':f'<div class=row style="min-height:46px"><span style="width:22px;display:flex">{m}</span><span style="flex:none">{a}</span><span class=g style="flex:1;text-align:right">{v}</span>{x}</div>'
    b+='<div style="margin-top:8px">'+row('<span style="width:20px;height:20px;border-radius:5px;background:#FFC72C"></span>','<b style="font-weight:600">Reisezweck</b>','<span class=miss style="color:#14171F">fehlt</span>')
    b+=row(ck,'Geschäftspartner','Stadtwerke')
    b+=row(ck,'Tacho','84.333 bis 84.340')
    b+='</div><div class=btn style="margin-top:14px">Angaben ergänzen</div></div>'
    return frame(id,w,h,b)
H='<!doctype html><html lang=de><meta charset=utf-8><style>'+css+'</style><body>'+z1('z1',420,912)+z1('z1-se',375,667)+z2('z2',420,912)+z2('z2-se',375,667)
open(D+'index.html','w').write(H)
