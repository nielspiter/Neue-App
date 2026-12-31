import re,pathlib
D=pathlib.Path(__file__).parent
STAT=re.search(r"STAT='''(.*?)'''",open('/tmp/ez/_hb18.py').read(),re.S)[1]
CSS='''*{box-sizing:border-box;margin:0}body{width:%dpx;height:%dpx;position:relative;overflow:hidden;background:#fff;color:#111216;font:400 17px/22px Inter;letter-spacing:-.2px;-webkit-font-smoothing:antialiased}
.st{height:54px;position:relative;z-index:3}.st b{position:absolute;left:48px;top:17px;font:600 17px/22px Inter}.st i{position:absolute;left:147px;top:12px;width:126px;height:37px;border-radius:19px;background:#000}.st svg{position:absolute;right:30px;top:22px;fill:currentColor;stroke:none}
.a{position:absolute}.m{color:#5F6673}.s{font-size:15px;line-height:20px}.b{font-weight:600}.n{white-space:nowrap}.o{color:#A3168F;font-weight:500}
.h{font:600 32px/38px "Inter Display";letter-spacing:-.6px}.z{font:300 48px/52px "Inter Display";letter-spacing:-1.5px}
.rd{width:46px;height:46px;border-radius:23px;background:#F3F4F6;display:grid;place-items:center}.w{background:#fff}
.btn{height:56px;border-radius:28px;background:#111216;color:#fff;font-weight:600;display:flex;gap:10px;align-items:center;justify-content:center;white-space:nowrap}
.f{display:flex;align-items:center}.j{justify-content:space-between}svg{fill:none;stroke:currentColor;stroke-linecap:round;stroke-linejoin:round;flex:none}
img{display:block;object-fit:contain}.c{filter:drop-shadow(0 8px 10px rgba(17,18,22,.13))}
.chip{height:48px;border-radius:24px;background:#F3F4F6;display:grid;place-items:center;font-weight:600;flex:1}
.l{border-top:1px solid #E3E5EA}
@media(max-height:700px){.st{height:20px}.st b{left:0;width:100%%;text-align:center;font-size:12px;line-height:20px;top:0}.st i,.st svg{display:none}.h{font-size:28px;line-height:32px}.z{font-size:42px;line-height:44px}.btn{height:52px}.rd{width:44px;height:44px}}'''
I=lambda p,s=22,w=1.9:f'<svg width={s} height={s} viewBox="0 0 24 24" stroke-width={w}>{p}</svg>'
CAM=lambda s=23:I('<path d="M4 7.5h3.2L9 5h6l1.800 2.500H20a1.500 1.500 0 0 1 1.500 1.500v9A1.500 1.500 0 0 1 20 19.500H4A1.500 1.500 0 0 1 2.500 18V9A1.500 1.500 0 0 1 4 7.500z"/><circle cx=12 cy=13 r=3.600 />',s)
SU=I('<circle cx=10.5 cy=10.5 r=6.5 /><path d="M15.5 15.5L21 21"/>',21); PER=I('<circle cx=12 cy=8 r=3.800 /><path d="M5 20c0-4 3-6 7-6s7 2 7 6"/>',22)
DOT='<svg width=22 height=22 viewBox="0 0 24 24" style="fill:currentColor;stroke:none"><circle cx=5.5 cy=12 r=1.900 /><circle cx=12 cy=12 r=1.900 /><circle cx=18.500 cy=12 r=1.900 /></svg>'
X=I('<path d="M6 6l12 12M18 6L6 18"/>',21,2.2); CH=I('<path d="M9 5l7 7-7 7"/>',15,2.4)
rd=lambda i,c='':f'<div class="rd {c}">{i}</div>'
im=lambda n,h,st='':f'<img class=c src="bild/frei-{n}.png" style="height:{h}px;{st}">'
box=lambda x,y,w,c,k='':f'<div class="a {k}" style="left:{x}px;top:{y}px;width:{w}px">{c}</div>'
def suche(w,h,se):
    y=h-(66 if se else 92); return box(20,y,w-40,f'<div class=f style="gap:12px"><div class="f m" style="flex:1;height:54px;border-radius:27px;background:#F3F4F6;padding:0 18px;gap:10px">{SU}Teil suchen</div><div class=rd style="width:58px;height:58px;border-radius:29px;background:#B5179F;color:#fff">{CAM(26)}</div></div>')
def stapel_a(se,w,h):
    y=24 if se else 60; H=256 if se else 350
    o=box(20,y,w-40,f'<div class="f j"><div class="m s">4 Teile, 115 €<br>3 gratis übrig</div><div class=f style="gap:10px">{rd(DOT)}{rd(PER)}</div></div>')
    y+=50 if se else 62
    o+=box(20,y,w-40,f'<div class=h>Größe fehlt noch</div><div style="margin-top:2px">Aran-Pullover, 30 €</div>')
    y+=62 if se else 74
    o+=box(20,y,w-40,im('pullover',H,'margin:0 auto'))
    y+=H+(10 if se else 20)
    o+=box(20,y,w-40,'<div class=btn>Größe ergänzen</div>')
    y+=62 if se else 78
    r=''.join(f'<div style="flex:1;text-align:center">{im(n,70 if se else 100,"margin:0 auto 6px")}<div class="s b n">{t}, {p} €</div><div class="s m n">{st}</div></div>' for n,t,p,st in(('hemd','Hemd',18,'Begonnen'),('kleid','Kleid',35,'Online'),('jeans','Jeans',32,'Begonnen')))
    return o+box(20,y,w-40,f'<div class=f style="gap:8px">{r}</div>')+suche(w,h,se)
def stapel_b(se,w,h):
    y=24 if se else 60; H=184 if se else 246
    o=box(20,y,w-40,f'<div class="f j" style="align-items:flex-start"><div><div class=z>115 €</div><div class=m>noch nicht verkauft</div></div><div style="text-align:right"><div class=f style="gap:10px;justify-content:flex-end">{rd(DOT)}{rd(PER)}</div><div class="s m" style="margin-top:6px">3 gratis übrig</div></div></div>')
    y+=74 if se else 96
    cw=(w-40-16)/2
    T=[('pullover','Aran-Pullover',30,'<span class=o>Größe fehlt noch</span>'),('kleid','Gelbes Kleid',35,'Online, Vinted'),('hemd','Blaues Hemd',18,'Begonnen'),('jeans','Jeans',32,'Begonnen, Vinted')]
    for i,(n,t,p,s) in enumerate(T):
        o+=box(20+(i%2)*(cw+16),y+(i//2)*(H+(58 if se else 72)),cw,im(n,H,f'margin:0 auto;max-width:{cw}px')+f'<div class="f j b n" style="margin-top:{6 if se else 10}px;font-size:16px"><span>{t}</span><span>{p} €</span></div><div class="s m n">{s}</div>')
    return o+box(20,h-(62 if se else 92),w-40,f'<div class=f style="gap:12px"><div class=rd style="width:56px;height:56px;border-radius:28px">{SU}</div><div class=btn style="flex:1">{CAM()}Fotografieren</div></div>')
def zeile(l,r,se,first=0):
    return f'<div class="f j {"" if first else "l"}" style="min-height:{46 if se else 60}px;gap:12px"><div class=s style="flex:1">{l}</div><div class="f n s" style="gap:5px">{r}{CH}</div></div>'
def inserat_a(se,w,h):
    H=256 if se else 366; y=24 if se else 60
    o=box(20,y,w-40,f'<div class="f j">{rd(X)}{rd(DOT)}</div>')+box(20,y+(2 if se else 14),w-40,im('pullover',H,'margin:0 auto'))
    y+=H+(12 if se else 32)
    o+=box(20,y,w-40,'<div class=h>Welche Größe?</div><div class="s m" style="margin-top:2px">Vinted fragt danach. Ohne Größe<br>ergänzt du sie dort selbst.</div>')
    y+=84 if se else 92
    o+=box(20,y,w-40,'<div class=f style="gap:7px">'+''.join(f'<div class=chip>{x}</div>' for x in('XS','S','M','L','XL','XXL'))+'</div>')
    y+=56 if se else 68
    o+=box(20,y,w-40,zeile('<span class=b style="font-size:17px">30 €</span> <span class=m>Vorschlag</span>','<span class=m>22 bis 40 €</span>',se,1)+zeile('<span class=b>Lindholm Strick, sehr gut</span><br>Leichte Knötchen an den Ärmeln','<span class=o>Prüfen</span>',se)+zeile('<span class=b>Titel und Beschreibung</span>','<span class=m>Ansehen</span>',se))
    return o+box(20,h-(62 if se else 92),w-40,'<div class=btn>Angaben bestätigen und teilen</div>')
def inserat_b(se,w,h):
    H=300 if se else 400; y0=20 if se else 54
    o=box(12,y0+4,w-24,f'<div style="height:{H}px;border-radius:28px;background:url(bild/demo-photo.jpg) center {8 if se else 22}%/cover"></div>')
    o+=box(24,y0+16,w-48,f'<div class="f j">{rd(X,"w")}{rd(DOT,"w")}</div>')
    o+=f'<div class=a style="right:12px;top:{y0+4+H-(72 if se else 84)}px;height:{74 if se else 86}px;background:#fff;border-radius:26px 0 0 0;padding:{12 if se else 14}px 8px 0 20px"><div style="font:300 {36 if se else 44}px/{36 if se else 44}px Inter Display;letter-spacing:-1px">30 €</div><div class="s m n">geschätzt 22 bis 40 €</div></div>'
    y=y0+H+(14 if se else 20)
    o+=box(20,y,w-40,'<div class=h style="font-size:%dpx;line-height:%dpx">Aran-Pullover Zopfmuster grün</div>'%((23,28) if se else (25,31))+('' if se else '<div style="margin-top:6px" class=m>Gepflegt, keine Löcher oder Flecken, nur leichte Knötchen an den Ärmeln.</div>'))
    y+=36 if se else 100
    z=lambda a,b,c,f=0:f'<div class="f {"" if f else "l"}" style="min-height:{54 if se else 60}px;gap:12px"><div class="s m" style="width:72px">{a}</div><div class=s style="flex:1;color:#111216">{b}</div><div class="s o f n" style="gap:5px">{c}{CH}</div></div>'
    o+=box(20,y,w-40,z('Größe','<b class=o style="font-weight:600">fehlt noch</b><br>Vinted fragt danach','Wählen',1)+z('Zustand','<span class=b>Sehr gut</span>, leichte Knötchen an den Ärmeln' if se else '<span class=b>Sehr gut</span>','Prüfen')+z('Marke','<span class=b>Lindholm Strick</span><br>laut Etikett im Nacken' ,'Prüfen')+z('Börse','<span class=b>Vinted</span>','Ändern'))
    return o+box(20,h-(62 if se else 92),w-40,'<div class=btn>Angaben bestätigen und teilen</div>')
for n in('stapel_a','stapel_b','inserat_a','inserat_b'):
    for se in(0,1):
        w,h=(375,667) if se else(420,912)
        (D/f'{n.replace("_","-")}{"-se" if se else ""}.html').write_text(f'<!doctype html><html lang=de><meta charset=utf-8><title>Etikami {n}</title><style>{CSS%(w,h)}</style><body>{STAT}{globals()[n](se,w,h)}</body></html>')
