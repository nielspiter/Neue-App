import re
from PIL import Image
src=open('/tmp/ez/entwuerfe5/Wortfang/02-heute.html').read()
tab=re.search(r'<div class=tab>.*?</div>(?=<div class=sb>)',src,re.S).group(0)
Q='/home/user/wt/fangw/Apps/Wortfang/Resources/'
H,G,S='demo-hund.jpg','demo-garten.jpg','start-supermarkt.jpg'
AS={H:716/884,G:1200/1600,S:1365/1024}
# Wort: Foto, Mitte x,y, Ausschnitt-Breite (Anteil), Verschiebung des Ausschnitts
W=[('collare',H,.56,.349,.50,-.02,-.2),('mela',S,.499,.70,.17,0,0),('arancia',G,.435,.69,.26,0,0),('naso',H,.40,.132,.36,.06,.02),
('pane',S,.182,.694,.24,0,-.03),('formaggio',S,.645,.724,.17,0,0),('foglia',G,.68,.73,.26,.02,.015),('erba',H,.17,.86,.30,0,0)]
def crop(w,bw,bh,dot=0,zoom=1):
    n,f,x,y,cw,dx,dy=w; cw*=zoom; a=AS[f]
    iw=bw/cw; ih=iw/a
    l=min(0,max(bw-iw,bw/2-(x+dx)*iw)); t=min(0,max(bh-ih,bh/2-(y+dy)*ih))
    d=f'<b class=dot style="left:{l+x*iw:.1f}px;top:{t+y*ih:.1f}px"></b>' if dot else ''
    return f'<img src=quelle/{f} style="width:{iw:.1f}px;left:{l:.1f}px;top:{t:.1f}px">{d}'
CSS='''@font-face{font-family:I;src:local("Inter")}*{box-sizing:border-box;margin:0;padding:0}
body{font-family:Inter,sans-serif;color:#111318;background:#fff;position:relative;overflow:hidden;letter-spacing:-.011em;-webkit-font-smoothing:antialiased}
body>*{position:absolute}.sb{left:0;top:0}h1{left:20px;font:600 32px/38px "Inter Display",Inter;letter-spacing:-.022em;white-space:nowrap}
.sub{left:20px;font-size:15px;line-height:20px;color:#666D7A}.p{overflow:hidden;background:#E4E7EB}.p img{position:absolute;display:block}
.dot{position:absolute;width:16px;height:16px;border-radius:9px;background:#D52B23;border:2px solid #fff;transform:translate(-50%,-50%)}
.btn{left:20px;right:20px;border-radius:28px;background:#111318;color:#fff;display:flex;align-items:center;justify-content:center;font-weight:600;font-size:17px}
.tab{left:0;right:0;border-top:1px solid #E6E8EC;display:flex;justify-content:space-around;padding:8px 8px 0;background:#fff;color:#666D7A;font-size:13px;line-height:16px}
.tab>div{width:72px;display:flex;flex-direction:column;align-items:center;gap:2px}.tab .on{color:#111318;font-weight:600}
.lab{position:absolute;height:46px;border-radius:12px;background:#D52B23;color:#fff;font-weight:600;font-size:19px;padding:0 16px;display:flex;align-items:center;white-space:nowrap}
.hi{left:50%;margin-left:-70px;bottom:8px;width:140px;height:5px;border-radius:3px;background:#111318}'''
for se in (0,1):
    BW,BH=(375,667) if se else (420,912)
    ty,sy=(26,65) if se else (66,105)
    tabt=608 if se else 826; bh=52 if se else 56; bt=tabt-(12 if se else 18)-bh
    head=f'<img class=sb src=quelle/sb-{"se" if se else "air"}.png width={BW}><h1 style="top:{ty}px">8 Wörter fehlen heute.</h1><div class=sub style="top:{sy}px">etwa 5 Minuten</div>'
    foot=f'<div class=btn style="top:{bt}px;height:{bh}px">Runde starten</div>'+tab.replace('class=tab',f'class=tab style="top:{tabt}px;height:{BH-tabt}px"',1)+('' if se else '<div class=hi></div>')
    top=sy+20+(10 if se else 14)
    # a: ein Foto, eine Frage am Ding, darunter die acht Dinge der Runde
    g=6; s=(BW-40-7*g)/8; rt=bt-(12 if se else 20)-s
    ph=rt-(12 if se else 18)-top; iw=BW; ih=iw/AS[H]; t=min(0,(ph-ih)*0.0)
    if ih<ph: iw=ph*AS[H]; ih=ph
    l=(BW-iw)/2; x,y=l+.56*iw,t+.349*ih; lx=BW-(8 if se else 14)-166; ly=y+(56 if se else 48)
    a=f'<div class=p style="left:0;top:{top}px;width:{BW}px;height:{ph:.1f}px"><img src=quelle/{H} style="width:{iw:.1f}px;left:{l:.1f}px;top:{t}px"><svg style="position:absolute;left:0;top:0" width={BW} height={ph:.0f}><path d="M{x:.0f} {y:.0f}L{lx+70:.0f} {ly+6:.0f}" stroke=#fff stroke-width=6 /><path d="M{x:.0f} {y:.0f}L{lx+70:.0f} {ly+6:.0f}" stroke=#D52B23 stroke-width=3 /></svg><b class=dot style="left:{x:.1f}px;top:{y:.1f}px;width:20px;height:20px;border-radius:10px"></b><div class=lab style="left:{lx:.0f}px;top:{ly:.0f}px">Wie heißt das?</div></div>'
    for i,w in enumerate(W):
        xx=20+i*(s+g)
        if i==0: a+=f'<div style="left:{xx-4:.1f}px;top:{rt-4:.1f}px;width:{s+8:.1f}px;height:{s+8:.1f}px;border:2px solid #111318;border-radius:14px"></div>'
        a+=f'<div class=p style="left:{xx:.1f}px;top:{rt:.1f}px;width:{s:.1f}px;height:{s:.1f}px;border-radius:10px">{crop((w[0],H,.56,.349,.36,-.03,.02) if i==0 else w,s,s)}</div>'
    # b: acht Dinge = acht Wörter
    gap=6; m=0 if False else 20; c=(BW-2*m-2*gap)/3; hh=bt-(14 if se else 22)-top; r=(hh-3*gap)/4
    pos=[(0,0,2,2),(2,0,1,1),(2,1,1,1),(0,2,1,1),(1,2,2,1),(0,3,1,1),(1,3,1,1),(2,3,1,1)]
    order=[0,1,2,3,4,5,6,7]; b=''
    for (cx,cy,sx,sy2),k in zip(pos,order):
        w=W[k]; bw=c*sx+gap*(sx-1); h=r*sy2+gap*(sy2-1)
        z=max(1,(bw/h)*(1.05 if k==4 else 1)) if k!=0 else (1.3 if se else 1.1)
        if k==4: w=(w[0],w[1],w[2],w[3],.57 if se else .44,.105 if se else .045,-.02); z=1
        b+=f'<div class=p style="left:{m+cx*(c+gap):.1f}px;top:{top+cy*(r+gap):.1f}px;width:{bw:.1f}px;height:{h:.1f}px;border-radius:14px">{crop(w,bw,h,1,z)}</div>'
    for n,body in (('a',a),('b',b)):
        open(n+('-se' if se else '')+'.html','w').write(f'<!doctype html><html lang=de><meta charset=utf-8><style>{CSS}body{{width:{BW}px;height:{BH}px}}</style><body>{head}{body}{foot}</body></html>')
