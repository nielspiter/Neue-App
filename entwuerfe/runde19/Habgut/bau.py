import re,pathlib
from PIL import Image
D=pathlib.Path(__file__).parent
S='/home/user/wt/habgut/Apps/Habgut/Resources/DemoPhotos/demo-scan.jpg'
im=Image.open(S); im.save(D/'q/raum.jpg',quality=92)
Image.open('/home/user/wt/muster/Habgut/bilder/03-foto-pruefen.png').convert('RGB').resize((840,1824),Image.LANCZOS).save(D/'heute.png')
src=open('/tmp/ez/_hb18.py').read(); STAT=re.search(r"STAT='''(.*?)'''",src,re.S)[1]
CSS='''*{box-sizing:border-box;margin:0}body{width:%dpx;height:%dpx;position:relative;overflow:hidden;background:#fff;color:#0F1E2E;font:400 17px/22px Inter;letter-spacing:-.2px;-webkit-font-smoothing:antialiased}
.st{height:54px;position:relative}.st b{position:absolute;left:48px;top:17px;font:600 17px/22px Inter}.st i{position:absolute;left:147px;top:12px;width:126px;height:37px;border-radius:19px;background:#000}.st svg{position:absolute;right:30px;top:22px}
.home{position:absolute;bottom:8px;left:50%%;margin-left:-70px;width:140px;height:5px;border-radius:3px;background:#0F1E2E}
.p{padding:0 20px}.m{color:#56657A}.s{font-size:15px;line-height:20px}.f{font-size:14px;line-height:19px}.bl{color:#1F4E8C;font-weight:600}
.top{display:flex;align-items:center;justify-content:space-between;height:48px;padding:0 20px}.x{width:44px;height:44px;border-radius:50%%;background:#F2F5F9;display:grid;place-items:center}
svg{fill:none;stroke-linecap:round;stroke-linejoin:round}.st svg{fill:currentColor}
.num{font:350 %dpx/1.12 "Inter Display",Inter;letter-spacing:-.04em;white-space:nowrap;margin-left:-2px}
.btn{height:54px;border-radius:27px;background:#1F4E8C;color:#fff;font-weight:600;display:grid;place-items:center}
.bot{position:absolute;left:20px;right:20px}
.tag{position:absolute;transform:translate(-50%%,-50%%);border-radius:12px;padding:5px 9px 5px 7px;font-size:13px;line-height:16px;white-space:nowrap;background:#fff;display:flex;gap:7px;align-items:center;box-shadow:0 1px 5px rgba(15,30,46,.22)}.tag b{font-weight:600;display:block}
.tag.on{background:#1F4E8C;color:#fff}.c{width:18px;height:18px;border-radius:50%%;border:1.6px solid #8494A9;flex:none}.on .c{background:#fff;border:0;display:grid;place-items:center}
.row{display:flex;align-items:center;justify-content:space-between}
@media(max-height:700px){.st{height:20px}.st b{left:0;width:100%%;text-align:center;font-size:12px;line-height:20px;top:0}.st i,.st svg,.home{display:none}.top{height:44px}.tag{padding:4px 7px 4px 5px;gap:5px;letter-spacing:-.35px}.c{width:16px;height:16px}}'''
X='<div class=x><svg width=16 height=16 viewBox="0 0 16 16" stroke="#0F1E2E" stroke-width=2.2><path d="M2 2l12 12M14 2L2 14"/></svg></div>'
UD='<svg width=12 height=18 viewBox="0 0 12 18" stroke="#1F4E8C" stroke-width=2 style="margin-left:7px;vertical-align:-3px"><path d="M2 6l4-4 4 4M2 12l4 4 4-4"/></svg>'
CK=lambda c,s=12:f'<svg width={s} height={s} viewBox="0 0 12 12" stroke="{c}" stroke-width=2.2><path d="M2 6.3l2.8 2.8L10 3.4"/></svg>'
CH='<svg width=14 height=14 viewBox="0 0 24 24" stroke="#8494A9" stroke-width=2.6><path d="M9 5l7 7-7 7"/></svg>'
def a(se,w):
    # Bildausschnitt: Massstab, Versatz
    H=316 if se else 412; k=(.268 if se else .322); ox=(1600*k-w)/2+(1 if se else 0); oy=(1280*k-H)*.75
    T=[('2 × Bücherregal','160–280 €',375,415,1),('etwa 60 × Bücher','600–1.080 €',375,600,0),('Fernseher','550–900 €',1275,476,0),('Sofa','900–1.400 €',(845 if se else 835),(728 if se else 690),1),('Stehlampe','60–120 €',(1262 if se else 1240),(690 if se else 700),0),('Couchtisch','150–300 €',(885 if se else 845),(950 if se else 930),0),('Teppich','120–260 €',(520 if se else 560),1080,0)]
    tags=''.join(f'<div class="tag{" on" if on else ""}" style="left:{x*k-ox+((8 if se else 5) if x==375 else 0)-(12 if n=='Fernseher' and not se else 0):.0f}px;top:{y*k-oy:.0f}px"><div class=c>{CK("#1F4E8C") if on else ""}</div><div><b>{n}</b>{p}</div></div>' for n,p,x,y,on in T)
    return f'''<div class=top><div class=bl>Wohnzimmer{UD}</div>{X}</div>
<div class=p><div class="m s">7 Sachen gefunden, neu etwa</div><div class=num>2.500 bis 4.300 €</div></div>
<div style="position:relative;height:{H}px;margin-top:{8 if se else 16}px;overflow:hidden"><img src=q/raum.jpg style="position:absolute;width:{1600*k:.1f}px;left:{-ox:.1f}px;top:{-oy:.1f}px">{tags}</div>
<div class="p row" style="height:{42 if se else 52}px;margin-top:{0 if se else 8}px"><span>Tippe an, was stimmt</span><span class=bl>Alle 7</span></div>
<div class="p row" style="height:{36 if se else 44}px"><span>Anzahl und Einzelheiten</span>{CH}</div>
<div class="p f m" style="position:absolute;left:0;right:0;bottom:{72 if se else 104}px">Aus dem Foto geschätzt, kein Nachweis. Was in Schränken liegt, trägst du von Hand nach.</div>
<div class=bot style="bottom:{10 if se else 34}px"><div class=btn>2 von 7 übernehmen</div></div>'''
def b(se,w):
    H=292 if se else 440; W0=690 if se else 590; h0=W0*H/w; x0=60 if se else 92;y0=(312 if se else 270)
    k=w/W0
    P=[('sofa',820,700,560,1),('regal',375,560,470,1),('buecher',247,565,120,2),('tv',1272,476,310,0),('tisch',840,900,440,0),('teppich',480,1010,300,0),('lampe',1130,560,340,0)]
    z=44 if se else 48; th=''
    for n,x,y,s,st in P:
        q=z/s
        deco='outline:2.5px solid #1F4E8C;outline-offset:2px;' if st==2 else ''
        mark=f'<div style="position:absolute;right:-4px;bottom:-4px;width:20px;height:20px;border-radius:50%;background:#1F4E8C;border:2px solid #fff;display:grid;place-items:center">{CK("#fff",11)}</div>' if st==1 else ''
        th+=f'<div style="position:relative;width:{z}px;height:{z}px;border-radius:10px;{deco}"><div style="width:100%;height:100%;border-radius:10px;background:url(q/raum.jpg) {-(x-s/2)*q:.1f}px {-(y-s/2)*q:.1f}px/{1600*q:.1f}px"></div>{mark}</div>'
    pm=lambda t:f'<div class=x style="font-size:24px;color:#1F4E8C">{t}</div>'
    return f'''<div class=top><div class=bl>Wohnzimmer{UD}</div>{X}</div>
<div class=row style="padding:{4 if se else 8}px {16 if se else 20}px {12 if se else 16}px">{th}</div>
<div style="height:{H}px;background:url(q/raum.jpg) {-x0*k:.1f}px {-y0*k:.1f}px/{1600*k:.1f}px"></div>
<div class=p style="padding-top:{12 if se else 18}px"><div class=row><div><div style="font-size:{24 if se else 28}px;line-height:1.2;font-weight:600;letter-spacing:-.6px">Etwa 60 × Bücher?</div><div class=m style="margin-top:2px">neu etwa 600 bis 1.080 €</div></div><div style="display:flex;gap:{6 if se else 8}px">{pm("−")}{pm("+")}</div></div>
<div class="m f" style="margin-top:{6 if se else 14}px">Aus dem Foto geschätzt, kein Nachweis. Was in Schränken liegt, trägst du von Hand nach.</div></div>
<div class=bot style="bottom:{4 if se else 30}px"><div class=btn>Stimmt, in die Liste</div><div class=row style="height:46px;padding:0 8px"><span class=bl>Weglassen</span><span class=bl>Alle 7 übernehmen</span></div></div>'''
for n,f in(('a',a),('b',b)):
    for se in(0,1):
        w,h=(375,667) if se else(420,912)
        (D/f'{n}{"-se" if se else ""}.html').write_text(f'<!doctype html><html lang=de><meta charset=utf-8><title>Habgut {n}</title><style>{CSS%(w,h,42 if se else 47)}</style><body>{STAT}{f(se,w)}<div class=home></div></body></html>')
