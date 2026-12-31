from PIL import Image
import math
B='/tmp/bl/b/Preiswacht/'
for k,w,h,sb in (('air',420,912,56),('se',375,667,22)):
    i=Image.open(B+k+'/Preiswacht-03-wache.jpg').convert('RGB')
    i=i.resize((w*2,round(i.height*w*2/i.width)),Image.LANCZOS)
    if k=='air': i.resize((840,1824)).save('heute.png')
    i.crop((0,0,w*2,sb*2)).save(f'leiste-{k}.png')
T,I,G,M,GI,H='#007B83','#14243B','#F0BE00','#52647A','#7A5600','#E6ECF3'
def t(x,y,s,txt,w=400,c=I,a='start',ls=0): return f'<text x="{x:.1f}" y="{y:.1f}" font-size="{s}" font-weight="{w}" fill="{c}" text-anchor="{a}" letter-spacing="{ls}">{txt}</text>'
def chev(x,y,c='#6A7888'): return f'<path d="M{x} {y-5}l5 5-5 5" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
def tabs(w,h,se):
    y=h-(66 if se else 90); o=f'<rect x="0" y="{y}" width="{w}" height="{h-y}" fill="#fff"/><rect x="0" y="{y}" width="{w}" height="1" fill="#D9E2EE"/>'
    X=[w*.135,w*.38,w*.62,w*.865]; iy=y+10
    ic=lambda x,p,c:f'<g transform="translate({x-11:.1f} {iy})" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">{p}</g>'
    o+=ic(X[0],'<path d="M1 3h7v7h7v7h6M1 21h20"/>',I)
    o+=ic(X[2],'<path d="M3 1h16v20l-3-2-2.500 2-2.500-2-2.500 2-2.500-2-4 2zM7 7h8M7 12h8"/>',M)
    o+=ic(X[3],'<circle cx="11" cy="6" r="4.500"/><path d="M2 21c0-10 18-10 18 0z"/>',M)
    o+=f'<rect x="{X[1]-24:.1f}" y="{y+8}" width="48" height="48" rx="14" fill="{T}"/><path d="M{X[1]-8:.1f} {y+32}h16M{X[1]:.1f} {y+24}v16" stroke="#fff" stroke-width="2.200" stroke-linecap="round"/>'
    for x,n,c,wt in((X[0],'Wache',I,600),(X[2],'Gekauft',M,400),(X[3],'Ich',M,400)): o+=t(x,y+50,13,n,wt,c,'middle')
    return o+f'<rect x="{X[0]-10:.1f}" y="{y+57}" width="20" height="3" rx="1.500" fill="{T}"/>'
def page(n,w,h,k,body):
    f=''.join(f'@font-face{{font-family:O;src:url(Onest-{x}.ttf);font-weight:{x}}}' for x in(300,400,500,600))
    open(n+'.html','w').write(f'<!doctype html><html lang="de"><meta charset="utf-8"><title>LimitBell {n}</title><style>{f}*{{margin:0}}body{{width:{w}px;height:{h}px;position:relative;overflow:hidden;background:#fff}}img,svg{{position:absolute;left:0;top:0}}img{{width:{w}px}}text{{font-family:O}}</style><img src="leiste-{k}.png" alt=""><svg width="{w}" height="{h}">{body}</svg></html>')
R=[('Kabellose Kopfhörer','5 €','284 €','279 €'),('Laufschuhe','20,95 €','119,95 €','99 €'),('Siebträgermaschine','40 €','489 €','449 €')]
def rows(y,w,rh,se):
    o=''
    for i,(n,g,p,z) in enumerate(R):
        b=y+i*rh
        if i:o+=f'<rect x="20" y="{b}" width="{w-40}" height="1" fill="{H}"/>'
        m=b+rh/2
        o+=t(20,m-4,17,n,600)+t(20,m+17,14 if se else 15,f'heute {p}, Ihr Preis {z}',400,M)
        o+=t(w-38,m+6,17,'noch '+g,600,I,'end')+chev(w-26,m)
    return o
# a: Treppe aus festen Stufen; Höhe = Abstand zum Wunschpreis
S=[('18. Nov.',93.9),('26. Nov.',89.9),('7. Dez.',86.9),('15. Dez.',81.9),('heute',76.9)]
def a(n,w,h,k):
    se=k=='se'; f=32 if not se else 28
    y=100 if not se else 58
    o=t(20,y,f,'Noch 1,90 €',600,ls=-.6)+t(20,y+f*1.2,f,'bis zu Ihrem Preis',600,ls=-.6)
    y+=f*1.2+(36 if not se else 29)
    o+=t(20,y,17,'Stehleuchte',600)+chev(124,y-6)
    boden=548 if not se else 334
    top=y+(24 if not se else 15); sk=(boden-top)/18.9; cw=w/5
    for i,(d,p) in enumerate(S):
        hh=(p-75)*sk;x=i*cw;l=i==4
        o+=f'<rect x="{x:.2f}" y="{boden-hh:.1f}" width="{cw+.4:.2f}" height="{hh:.1f}" fill="{T if l else ["#D3E9EA","#BFDFE1","#A9D4D7","#8FC7CB"][i]}"/>'
        pt=f'{p:.2f}'.replace('.',',')+' €'; m=x+cw/2
        if l: o+=t(m,boden-hh-30,17,pt,600,I,'middle',-.4)+t(m,boden-hh-11,15,d,600,T,'middle')
        else: o+=t(m,boden-hh+24,17 if not se else 16,pt,600,I,'middle',-.4)+t(m,boden-hh+43,14 if not se else 13,d,400,I,'middle')
    bh=52 if not se else 42
    o+=f'<rect x="0" y="{boden}" width="{w}" height="{bh}" fill="{G}"/>'+t(20,boden+bh/2+7,20,'Ihr Preis 75 €',600)
    z=boden+bh+(24 if not se else 19)
    o+=t(20,z,14 if not se else 13,'Mit Versand · prüft auch im Hintergrund, zuletzt 8:10' ,400,M,ls=-.1)
    o+=rows(z+(8 if not se else 6),w,60 if not se else 58,se)
    page(n,w,h,k,o+tabs(w,h,se))
def coin(cx,cy,mm,s,z,u,bi=False,flower=False):
    r=mm*s/2
    if flower:
        pts=[]
        for j in range(210):
            an=2*math.pi*j/210; q=(an*7/(2*math.pi))%1; d=min(q,1-q)
            rr=r*(1-.045*max(0,1-(d/.07)**2)); pts.append(f'{cx+rr*math.sin(an):.1f},{cy-rr*math.cos(an):.1f}')
        sh=lambda f,k=1:f'<polygon points="{" ".join(pts)}" fill="{f}"/>'
    else: sh=lambda f:f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="{r:.1f}" fill="{f}"/>'
    o=sh('url(#gd)')+f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="{r*(.86 if flower else .9):.1f}" fill="url(#gi)"/>'
    if bi:o+=f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="{r*.71:.1f}" fill="url(#sd)"/><circle cx="{cx:.1f}" cy="{cy:.1f}" r="{r*.685:.1f}" fill="url(#si)"/>'
    zs=r*(.95 if len(z)==1 else .84)
    if bi: zs*=.88
    cy-=r*.07
    return o+t(cx,cy+zs*.26,round(zs),z,600,I if bi else '#5A3F00','middle',-1)+t(cx,cy+zs*.26+max(16,r*.27),max(13,round(r*.225)),u,600,I if bi else '#5A3F00','middle',.3)
DEF='''<defs><linearGradient id="gd" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#F8DC72"/><stop offset="1" stop-color="#C08F00"/></linearGradient><linearGradient id="gi" x1="1" y1="1" x2="0" y2="0"><stop offset="0" stop-color="#F9DF82"/><stop offset="1" stop-color="#E6B720"/></linearGradient><linearGradient id="sd" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#9AA6B2"/><stop offset="1" stop-color="#F4F7FA"/></linearGradient><linearGradient id="si" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#F3F6F9"/><stop offset="1" stop-color="#C5CED8"/></linearGradient></defs>'''
# b: der fehlende Betrag als Münzen auf der gelben Linie
def b(n,w,h,k):
    se=k=='se'; f=32 if not se else 28; y=100 if not se else 58
    o=DEF+t(20,y,f,'Nur noch 1,90 €',600,ls=-.6)+t(20,y+f*1.2,f,'zu teuer',600,ls=-.6)
    y+=f*1.2+(36 if not se else 29)
    o+=t(20,y,17,'Stehleuchte',600)+chev(124,y-6)+t(w-20,y,17,'heute 76,90 €',600,T,'end')
    boden=476 if not se else 312; s=5.5 if not se else 3.95
    D=[(22.25,'20','CENT',0,1),(24.25,'50','CENT',0,0),(22.25,'20','CENT',0,1)]
    r=[d[0]*s/2 for d in D]; dx1=2*math.sqrt(r[0]*r[1]); dx2=2*math.sqrt(r[1]*r[2])
    x0=w/2-(dx1+dx2)/2; xs=[x0,x0+dx1,x0+dx1+dx2]
    # 1 Euro liegt in der Mulde zwischen Münze 1 und 2
    R1=23.25*s/2; ax,ay=xs[0],boden-r[0]; bx,by=xs[1],boden-r[1]; d=math.hypot(bx-ax,by-ay); p,q=r[0]+R1,r[1]+R1
    m=(p*p-q*q+d*d)/(2*d); hh=math.sqrt(p*p-m*m); ux,uy=(bx-ax)/d,(by-ay)/d
    cx,cy=ax+m*ux+hh*uy,ay+m*uy-hh*ux
    o+=coin(cx,cy,23.25,s,'1','EURO',bi=True)
    for (mm,z,u,bi,fl),x,rr in zip(D,xs,r): o+=coin(x,boden-rr,mm,s,z,u,bi,fl)
    bh=52 if not se else 42
    o+=f'<rect x="0" y="{boden}" width="{w}" height="{bh}" fill="{G}"/>'+t(20,boden+bh/2+7,20,'Ihr Preis 75 €',600)
    z=boden+bh+(28 if not se else 20)
    if se: o+=t(20,z,13,'Mit Versand · prüft auch im Hintergrund, zuletzt 8:10',400,M,ls=-.1); yy=z+8
    else: o+=t(20,z,17,'Schon 17 € billiger als am 18. Nov.',500)+t(20,z+24,14,'Mit Versand · prüft auch im Hintergrund, zuletzt 8:10',400,M,ls=-.1); yy=z+44
    o+=rows(yy,w,68 if not se else 68,se) if not se else rows(yy,w,66,se)
    page(n,w,h,k,o+tabs(w,h,se))
for fn,n in((a,'a'),(b,'b')): fn(n,420,912,'air'); fn(n+'-se',375,667,'se')
