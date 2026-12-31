import os
D=os.path.dirname(os.path.abspath(__file__));I,M='#191C23','#5F6672'
CH='<svg width=9 height=15 viewBox="0 0 9 15" fill=none stroke="#5F6672" stroke-width=2 stroke-linecap=round stroke-linejoin=round><path d="M1.500 1.500l6 6-6 6"/></svg>'
LIFT={5:1.12,4:.55,3:.1,2:-.3,1:-.62}
def page(W,H,few):
    se=H<700;top=26 if se else 63
    hor,R=(330,88) if se else (442,122)
    f=lambda v:v
    ph=max(hor*1.07*1536/968,W*1.5);pw=ph/1.5;px=(W-pw)/2;py=hor-ph*968/1536;fade=hor+(58 if se else 92)
    bg=f'{px:.1f}px {py:.1f}px/{pw:.1f}px {ph:.1f}px no-repeat'
    cy=hor-LIFT[4]*R
    days=[('Di',22,4),('Mi',23,4),('Do',24,3),('Fr',25,2),('Sa',26,5),('So',27,2),('Mo',28,4)]
    sw=(W-40)/7;r=17 if se else 19;box=2.35*r
    cells=''
    for n,d,v in days:
        if few and d<27:v=0
        on=d==28
        sun=(f'<div class=a style="left:50%;margin-left:-{r}px;bottom:{(LIFT[v]-1)*r:.1f}px;width:{2*r}px;height:{2*r}px;border-radius:50%;background:linear-gradient(#FFB234,#EC860C)"></div>' if v else f'<div class=a style="left:50%;margin-left:-{r-3}px;bottom:7px;width:{2*r-6}px;height:{2*r-6}px;border-radius:50%;border:1.6px dashed #8A93A0"></div>')
        cells+=f'<div style="width:{sw:.2f}px;text-align:center"><div style="position:relative;height:{box:.0f}px;overflow:hidden;border-bottom:2px solid {I}">{sun}</div><div style="margin:8px auto 0;width:{58 if 0 else 46}px;height:42px;border-radius:14px;padding-top:3px;{"background:"+I+";color:#fff" if on else ""}"><div style="font-size:13px;line-height:17px;{"" if on else "color:"+M}">{n}</div><div style="font-size:16px;line-height:19px;font-weight:{600 if on else 500}">{d}</div></div></div>'
    y=fade+(4 if se else 14)
    rh=44 if se else 52
    note='' if not few else f'<div style="font-size:15px;line-height:21px;color:{M};margin-top:12px">Je höher die Sonne, desto besser der Morgen.<br>Vergleich Ihrer Abende frühestens in 2 Nächten. Teil von Tintono Plus.</div>'
    row=lambda t,v,b:f'<div style="display:flex;align-items:center;height:{rh}px;{"border-top:1px solid #E6E8EC" if b else ""}"><span>{t}</span><span style="margin-left:auto;color:{M};margin-right:10px">{v}</span>{CH}</div>'
    rows=row('Alle Nächte',2 if few else 37,1)+row('Nacht nachtragen','',1)
    if se:rows=f'<div style="display:flex;justify-content:space-between;height:44px;align-items:center"><span style="display:flex;gap:8px;align-items:center">Alle Nächte {CH}</span><span style="display:flex;gap:8px;align-items:center">Nachtragen {CH}</span></div>'
    tb=60 if se else 86
    tabs=''.join(f'<div style="flex:1;text-align:center;{"font-weight:600" if t=="Tagebuch" else "color:"+M}"><span style="display:inline-block;padding-bottom:5px;{"background:linear-gradient("+I+","+I+") bottom/26px 2.5px no-repeat" if t=="Tagebuch" else ""}">{t}</span></div>' for t in['Nacht','Tagebuch','Verlauf','Ich'])
    return f'''<!doctype html><html lang=de><meta charset=utf-8><style>*{{box-sizing:border-box;margin:0;padding:0}}html,body{{width:{W}px;height:{H}px;overflow:hidden}}
body{{position:relative;background:#fff;color:{I};font:17px/23px Inter,sans-serif;letter-spacing:-.011em;font-feature-settings:"tnum";-webkit-font-smoothing:antialiased}}.a{{position:absolute}}</style><body>
<div class=a style="left:0;top:0;width:{W}px;height:{fade}px;-webkit-mask-image:linear-gradient(#000 {hor+(12 if se else 26)}px,transparent)">
<div class=a style="inset:0;background:url(bild/morgen.webp) {bg}"></div>
<div class=a style="left:{W/2-2.5*R}px;top:{cy-2.5*R:.1f}px;width:{5*R}px;height:{5*R}px;background:radial-gradient(closest-side,rgba(255,176,60,.42) 36%,rgba(255,176,60,.16) 58%,rgba(255,176,60,0))"></div>
<div class=a style="left:{W/2-R}px;top:{cy-R:.1f}px;width:{2*R}px;height:{2*R}px;border-radius:50%;background:linear-gradient(#FFCF6E,#FDB437 38%,#F08E12 82%)"></div>
<div class=a style="inset:0;background:url(bild/vorn.webp) {bg}"></div></div>
<div class=a style="left:0;right:0;top:{cy-R*.24-(22 if se else 28):.0f}px;text-align:center;font:600 {34 if se else 46}px/{44 if se else 56}px 'Inter Display',Inter;letter-spacing:-.025em">Gut</div>
<img class=a src=leiste-{"se" if se else "air"}.png style="left:0;top:0;width:{W}px;mix-blend-mode:multiply">
<div class=a style="left:20px;top:{top+10}px;font-size:{18 if se else 20}px;line-height:26px;font-weight:600;letter-spacing:-.02em">Montag, 28. Dezember</div>
<div class=a style="right:20px;top:{top}px;height:44px;border-radius:22px;background:#fff;padding:0 18px;line-height:44px;font-weight:600;font-size:16px">Ändern</div>
<div class=a style="left:18px;top:{top+(40 if se else 50)}px;font:300 {54 if se else 76}px/{60 if se else 84}px 'Inter Display',Inter;letter-spacing:-.045em;white-space:nowrap">7 h 49</div>
<div class=a style="left:20px;top:{top+(101 if se else 138)}px;font-size:{16 if se else 17}px;white-space:nowrap">23:12 bis 7:01 im Bett, Sport am Abend</div>
<div class=a style="left:20px;right:20px;top:{y}px"><div style="display:flex">{cells}</div>{note}<div style="margin-top:{8 if se else 10 if few else 14}px">{rows}</div></div>
<div class=a style="left:0;right:0;bottom:0;height:{tb}px;padding:{16 if se else 14}px 8px 0;display:flex;background:#fff;border-top:1px solid #E6E8EC;font-size:16px">{tabs}</div>
{'' if se else '<div class=a style="bottom:8px;left:50%;width:140px;height:5px;margin-left:-70px;border-radius:3px;background:#000"></div>'}</body></html>'''
for f,a in {'a':(420,912,0),'a-se':(375,667,0),'a-wenig':(420,912,1)}.items():open(f'{D}/{f}.html','w').write(page(*a))
