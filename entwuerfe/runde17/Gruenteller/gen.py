import math,os
D=os.path.dirname(os.path.abspath(__file__))
def P(r,a): return 200+r*math.cos(math.radians(a)),200+r*math.sin(math.radians(a))
def wedge(c,R,gap=5,r=9,dx=0,dy=0):
    # Feld mit gleich breiter Fuge und runden Ecken
    h=gap/2; t=math.radians(30); out=[]
    def loc(x,y):
        a=math.radians(c); return 200+dx+x*math.cos(a)-y*math.sin(a),200+dy+x*math.sin(a)+y*math.cos(a)
    apex=h/math.sin(t)
    def edge(s,sg): return apex+s*math.cos(t),sg*s*math.sin(t)
    s=0
    while math.hypot(*edge(s,1))<R: s+=.2
    p=lambda q:"%.1f %.1f"%loc(*q)
    ang=math.degrees(math.atan2(edge(s,1)[1],edge(s,1)[0])); k=ang-math.degrees(r/R)
    arc=lambda g:(R*math.cos(math.radians(g)),R*math.sin(math.radians(g)))
    return (f"M{p(edge(5,-1))}L{p(edge(s-r,-1))}Q{p(edge(s,-1))} {p(arc(-k))}A{R} {R} 0 0 1 {p(arc(k))}Q{p(edge(s,1))} {p(edge(s-r,1))}L{p(edge(5,1))}Q{p((apex,0))} {p(edge(5,-1))}Z")
F=[('Protein',-90,'demo-tempeh',2,(15,0,300)),('B12',-30,'b12',2,None),('Jod',30,None,0,None),('Calcium',90,'demo-tofu',1,(118,196,166)),
   ('Omega-3',150,'demo-brei',2,(12,176,214)),('Eisen',210,'demo-linsen',2,(28,28,300))]
def plate(v):
    R=160 if v=='a' else 178
    o=['<svg class=te viewBox="0 0 400 412"><defs><radialGradient id=p cx=.38 cy=.3 r=.85><stop stop-color="#fff"/><stop offset=1 stop-color="#EDEFF3"/></radialGradient>'
       '<filter id=s x="-20%" y="-20%" width="140%" height="150%"><feGaussianBlur stdDeviation=9 /></filter></defs>'
       '<ellipse cx=200 cy=211 rx=188 ry=188 fill="#1C2230" opacity=.17 filter="url(#s)"/><circle cx=200 cy=200 r=199 fill="url(#p)" stroke="#E1E4EA"/>'
       f'<circle cx=200 cy=200 r={R+4} fill="#FBFBFC"/>']
    for i,(n,c,img,l,box) in enumerate(F):
        fill='#C9D0DC' if n=='B12' else '#DDE2EA'
        if v=='b' and n=='Jod': fill='#14161B'
        o.append(f'<path d="{wedge(c,R)}" fill="{fill}"/>')
        if box:
            q=R if l==2 else R*.64
            x,y,s=box
            if v=='b':
                s*=R/160;x=200+(x-200)*R/160;y=200+(y-200)*R/160
            o.append(f'<clipPath id=k{i}><path d="{wedge(c,q)}"/></clipPath><image href="a/{img}.jpg" x={x:.0f} y={y:.0f} width={s:.0f} height={s:.0f} clip-path="url(#k{i})"/>')
        if v=='a':
            t=135 if False else 0
            up=math.sin(math.radians(c))<0
            r=173.5 if up else 186
            a0,a1=(c-32,c+32) if up else (c+32,c-32)
            (x0,y0),(x1,y1)=P(r,a0),P(r,a1)
            o.append(f'<path id=t{i} d="M{x0:.1f} {y0:.1f}A{r} {r} 0 0 {1 if up else 0} {x1:.1f} {y1:.1f}" fill=none />')
            w={0:'noch Platz',1:'etwas',2:'gut'}[l]
            o.append(f'<text class=rim text-anchor=middle><textPath href="#t{i}" startOffset="50%"><tspan class=n>{n}</tspan><tspan dx=5>{w}</tspan></textPath></text>')
    def at(c,f): return P(R*f,c)
    if v=='a':
        x,y=at(-30,.64); o.append(f'<image href="a/zutat-b12.png" x={x-52:.0f} y={y-54:.0f} width=100 height=100 />')
        x,y=at(30,.62); o.append(f'<circle cx={x:.1f} cy={y:.1f} r=27 fill="#14161B"/><path d="M{x-10:.1f} {y:.1f}h20M{x:.1f} {y-10:.1f}v20" stroke="#fff" stroke-width=3 stroke-linecap=round />')
    else:
        x,y=at(-30,.5); o.append(f'<image href="a/zutat-b12.png" x={x-52:.0f} y=106 width=84 height=84 />')
        x,y=at(-30,.78); o.append(f'<text class=in x={x+3:.0f} y={y+12:.0f} text-anchor=middle><tspan class=n>B12</tspan></text><text class=in x={x+3:.0f} y={y+31:.0f} text-anchor=middle>gut</text>')
        x,y=302,255
        o.append(f'<circle cx={x:.0f} cy={y-31:.0f} r=15 fill="#fff"/><path d="M{x-7:.0f} {y-31:.0f}h14M{x:.0f} {y-38:.0f}v14" stroke="#14161B" stroke-width=2.6 stroke-linecap=round />'
          f'<text class="in w big" x={x:.0f} y={y+6:.0f} text-anchor=middle><tspan class=n>Jod</tspan></text><text class="in w" x={x:.0f} y={y+25:.0f} text-anchor=middle>noch Platz</text>')
        x,y=at(90,.8); o.append(f'<text class=in x=200 y={y:.0f} text-anchor=middle><tspan class=n>Calcium</tspan></text><text class=in x=200 y={y+19:.0f} text-anchor=middle>etwas</text>')
    return ''.join(o)+'</svg>'
bolt='<path d="M%s 1.8l-4 5.2h3l-1 4.2 4-5.2h-3z" fill="#fff" stroke="#34C759" stroke-width=.8 />'
wifi='<path d="M8.5 12l-2.5-2.6a3.6 3.6 0 0 1 5 0zM4.6 7.900l1.400 1.500a3.700 3.700 0 0 1 5 0l1.400-1.500a5.700 5.700 0 0 0-7.800 0zM1.700 4.900l1.500 1.500a7.600 7.600 0 0 1 10.600 0l1.500-1.500a9.700 9.700 0 0 0-13.600 0z" fill="currentColor"/>'
bat='<rect x=.5 y=.5 width=25 height=12 rx=3.8 fill="none" stroke="currentColor" opacity=.4 /><rect x=2 y=2 width=22 height=9 rx=2.4 fill="#34C759"/><path d="M27 4.500v4c1.300-.5 1.300-3.500 0-4z" fill="currentColor" opacity=.5 />'+bolt%14
sb=f'''<div class="sb air"><b>9:41</b><i></i><span><svg width=23 height=13><g fill="#C4C6CB"><circle cx=2.500 cy=8 r=2 /><circle cx=8.500 cy=8 r=2 /><circle cx=14.500 cy=8 r=2 /><circle cx=20.500 cy=8 r=2 /></g></svg><svg width=17 height=13>{wifi}</svg><svg width=29 height=13>{bat}</svg></span></div>
<div class="sb se"><span>Carrier <svg width=17 height=13>{wifi}</svg></span><b>9:41 AM</b><svg width=29 height=13>{bat}</svg></div>'''
ic={'Woche':'<circle cx=12 cy=12 r=9 /><path d="M12 3v9l6.400 6.400M12 12h9"/>','Verlauf':'<circle cx=7 cy=7 r=3.500 /><circle cx=17 cy=7 r=3.500 /><circle cx=7 cy=17 r=3.500 /><circle cx=17 cy=17 r=3.500 />','Einkauf':'<path d="M4 7.500h16v11a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2zM8.500 7.500V6a3.500 3.500 0 0 1 7 0v1.500"/>','Ich':'<circle cx=12 cy=7.500 r=4 /><path d="M4 20.500c0-4.500 3.500-6 8-6s8 1.500 8 6z"/>'}
svg=lambda s,w=24:f'<svg width={w} height={w} viewBox="0 0 24 24" fill=none stroke=currentColor stroke-width=1.7 stroke-linejoin=round stroke-linecap=round>{s}</svg>'
tab='<div class=tab>'+''.join(f'<div class="{"on" if k=="Woche" else ""}">{svg(p)}{k}</div>' for k,p in ic.items())+'</div>'
cam='<path d="M3 8.500a2 2 0 0 1 2-2h2.500L9 4.500h6l1.500 2H19a2 2 0 0 1 2 2v8.500a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/><circle cx=12 cy=12.500 r=3.600 />'
act=f'<div class=act><div class="btn p">{svg(cam)}Fotografieren</div><div class="btn q">Ohne Foto</div></div>'
ck='<span class=ck><svg width=16 height=16 viewBox="0 0 16 16" fill=none stroke="#14161B" stroke-width=2.300 stroke-linecap=round stroke-linejoin=round><path d="M3.500 8.500l3 3 6-7"/></svg></span>'
css=open(os.path.join(D,'stil.css')).read()
for v in 'ab':
  for wk in (0,1):
    if v=='a':
        b12=(f'<div class=row><img src="a/zutat-b12.png"><div class=tx><b>B12-Wochendosis</b><span>gilt bis Samstag, 16.&nbsp;Januar</span></div><div class=pill>Neu genommen</div></div>' if wk else
             f'<div class=row><img src="a/zutat-b12.png"><div class=tx><b>B12 heute genommen</b></div>{ck}</div>')
        low=f'<div class=note>Schätzung aus 4 Tagen, keine Diagnose.</div><div class=rows><div class=row><img src="a/zutat-jodsalz.png"><div class=tx><b>Jodsalz</b><span>für den leeren Platz, sparsam salzen</span></div><div class=pill>Auf die Liste</div></div>{b12}</div>'
    else:
        b12=(f'<div class=ti><div class=hd><b>B12-Wochendosis</b></div><span>gilt bis Samstag, 16.&nbsp;Januar</span><div class="pill w">Neu genommen</div></div>' if wk else
             f'<div class=ti><div class=hd><b>B12</b></div><span>heute genommen</span><div class=eck>{ck}</div></div>')
        low=f'<div class=sum><b>Gut belegt:</b> Eisen, Protein, Omega-3, B12</div><div class=note>Schätzung aus 4 Tagen, keine Diagnose.</div><div class=tiles><div class=ti><img class=salz src="a/zutat-jodsalz.png"><div class=hd><b>Jodsalz</b></div><span>sparsam<br>salzen</span><div class="pill w">Auf die Liste</div></div>{b12}</div>'
    open(f'{D}/{v}{"-b12" if wk else ""}.html','w').write(f'<!doctype html><html lang=de><meta charset=utf-8><title>Grünteller Woche {v}</title><style>{css}</style><body class={v}>{sb}<div class=pg><div class=range>Deine Woche, 11.–17. Januar</div><h1>Für Jod ist noch Platz.</h1>{plate(v)}{low}</div>{act}{tab}<div class=hi></div></body></html>')
