import re,os
D=os.path.dirname(os.path.abspath(__file__))
src=open('/home/user/wt/ton/Apps/Wortlaut/Resources/de.lproj/Localizable.strings').read()
L=[x.split('#') for x in re.search(r'"demo.1.lines" = "(.*?)";',src).group(1).split('|')]
T=[0,15,21,34,45,57,67,89,96,118,126,143,152,176,184,205,214,232,246,262,271,298,306,330,338,359,366,392,401,424,434,466,476,504]
V,I,G,M,Q='#8C1C9A','#111827','#E6E7EB','#5B6270','#6A7280'
ck=lambda s:'%02d:%02d'%divmod(s,60)
def ic(p,s=22,w=1.9,x=''):return f'<svg width={s} height={s} viewBox="0 0 24 24" fill=none stroke=currentColor stroke-width={w} stroke-linecap=round stroke-linejoin=round {x}>{p}</svg>'
BACK=ic('<path d="M15 5l-7 7 7 7"/>',24,2.2);SHARE=ic('<path d="M12 15V3M8 7l4-4 4 4M7 10H5v11h14V10h-2"/>',24);MORE='<svg width=22 height=22 viewBox="0 0 24 24" fill=currentColor><circle cx=4 cy=12 r=2.1 /><circle cx=12 cy=12 r=2.1 /><circle cx=20 cy=12 r=2.1 /></svg>'
FLAG=ic('<path d="M6 21V4h13l-4 5 4 5H6"/>',25);B15=ic('<path d="M12 4a8.500 8.500 0 1 1-8 5.700M12 4L9 1.200M12 4L9 6.800"/>',32,1.7)
CHEV=ic('<path d="M9 5l7 7-7 7"/>',12,2.8)
def page(W,H,few):
    se=H<700; w=W-40; n=6 if few else 33; end=T[n]
    top=22 if se else 63
    lane=9 if few or se else 10; ys=0
    # Streifen
    s='';gap=1.8;use=w-gap*(n-1);x=0;X=[]
    for i in range(n):
        ww=(T[i+1]-T[i])/end*use; me=L[i][0]=='Ich'
        X.append((x,ww)); y=14 if few or not me else 14+lane+3
        c=(Q if i==0 else '#B4B9C3') if few else (I if me else V)
        s+=f'<rect x={x:.1f} y={y} width={ww:.1f} height={lane} rx={min(ww/2,3.5):.1f} fill="{c}"/>'
        if not few and i in(10,26):
            f=x+ww/2; s+=f'<path d="M{f:.1f} 10V-3h9l-2.800 3.500L{f+9:.1f} 4H{f:.1f}" fill={I} stroke={I} stroke-width=1.6 stroke-linejoin=round />'
        x+=ww+gap
    sh=14+lane*(1 if few else 2)+3
    fs=(23,30) if se else (25,32)
    title='Blutwerte, Eisen' if few else 'Arzttermin Dr. Brandt'
    sub='Heute, 8:10, 1 Min.' if few else 'Heute, 8:10, 8 Min.'
    names=('<b style="font-weight:400">Wer spricht?</b><b style="display:flex;align-items:center;gap:5px;text-decoration:none">Namen vergeben '+CHEV+'</b>') if few else f'<span><i style="background:{V}"></i>Dr. Brandt</span><span>Ich<i style="background:{I}"></i></span>'
    big=Q if few else V
    cap='00:00' if few else 'Dr. Brandt, 00:00'
    tx=max(6,X[0][1]/2)
    rows=''
    tip=f'M0 32V12C{tx-4:.1f} 9 {tx-1:.1f} 5 {tx:.1f} 0C{tx+2:.1f} 6 {tx+9:.1f} 10 {tx+18:.1f} 10.500H40V32z' if tx<20 else f'M{tx-14:.1f} 11C{tx-6:.1f} 10 {tx-2:.1f} 6 {tx:.1f} 0C{tx+2:.1f} 6 {tx+6:.1f} 10 {tx+14:.1f} 11z'
    for i in range(1,n):
        me=L[i][0]=='Ich' and not few
        t=f'<time>{ck(T[i])}</time>'
        b=f'<p>{L[i][1]}</p>'
        rows+=f'<div class="r {"me" if me else "gr" if few else ""}">{t+b if me else b+t}</div>'
    return f'''<!doctype html><html lang=de><meta charset=utf-8><style>*{{box-sizing:border-box;margin:0;padding:0}}html,body{{width:{W}px;height:{H}px;overflow:hidden}}
body{{position:relative;background:#FAFAFB;color:{I};font:17px/23px Inter,sans-serif;letter-spacing:-.011em;font-feature-settings:"tnum";-webkit-font-smoothing:antialiased}}
.a{{position:absolute}}.k{{position:absolute;width:44px;height:44px;border-radius:22px;background:#fff;box-shadow:0 1px 6px rgba(17,24,39,.10);display:flex;align-items:center;justify-content:center}}
.leg{{display:flex;justify-content:space-between;align-items:center;font-size:15px;line-height:20px;font-weight:600}}.leg span{{display:flex;align-items:center;gap:7px}}.leg i{{width:14px;height:9px;border-radius:4px}}
.tab{{display:flex;gap:26px;font-size:16px;line-height:22px;font-weight:600;color:{M}}}.tab b{{font-weight:600;padding-bottom:7px}}.tab .on{{color:{I};box-shadow:0 2px 0 {I}}}
.r{{display:flex;align-items:flex-end;gap:8px;margin-top:8px}}.r p{{background:#F6E3F8;border-radius:18px;padding:9px 14px 10px;max-width:{w-49}px}}.r time{{font-size:13px;line-height:16px;color:{M};margin-bottom:11px;flex:none}}
.me{{justify-content:flex-end}}.me p{{background:#E3E6EC}}.gr p{{background:#ECEEF2}}
.btn{{flex:1;height:56px;border-radius:28px;background:{I};color:#fff;font-weight:600;display:flex;align-items:center;justify-content:center;gap:11px}}</style><body>
<img class=a src=leiste-{"se" if se else "air"}.png style="left:0;top:0;width:{W}px;mix-blend-mode:multiply">
<div class=k style="left:16px;top:{top}px">{BACK}</div><div class=k style="right:68px;top:{top}px">{SHARE}</div><div class=k style="right:16px;top:{top}px">{MORE}</div>
<div class=a style="left:68px;right:120px;top:{top+1}px;"><div style="font-weight:600;line-height:22px;white-space:nowrap">{title}</div><div style="font-size:14px;line-height:18px;color:{M}">{sub}</div></div>
<div class="a tab" style="left:20px;top:{top+(56 if se else 64)}px"><b class=on>Abschrift</b><b>Zusammenfassung</b></div>
<div class="a leg" style="left:20px;right:20px;top:{top+(91 if se else 112)}px">{names}</div>
<svg class=a style="left:20px;top:{top+(119 if se else 142)}px;overflow:visible" width={w} height={sh}>{s}</svg>
<div class=a id=chat style="left:20px;right:20px;top:{top+(119 if se else 142)+sh+9}px">
<div id=big style="position:relative;background:{big};color:#fff;border-radius:22px;padding:{'11px 18px 13px' if se else '14px 20px 17px'}">
<svg class=a style="left:0;top:-10px" width=90 height=32 fill={big}><path d="{tip}"/></svg>
<div style="position:relative;font-size:14px;line-height:19px;font-weight:500">{cap}</div><div style="position:relative;font:500 {fs[0]}px/{fs[1]}px 'Inter Display',Inter;letter-spacing:-.015em;margin-top:3px">{L[0][1]}</div></div>{rows}</div>
<div class=a id=pl style="left:0;right:0;bottom:0;height:{88 if se else 114}px;background:#FAFAFB"><div style="position:absolute;left:20px;right:20px;top:{12 if se else 14}px;display:flex;align-items:center;gap:12px">
<div class=k style="position:relative;width:56px;height:56px;border-radius:28px">{B15}<span class=a style="font-size:10.500px;font-weight:700;top:21px;line-height:16px">15</span></div>
<div class=btn><svg width=17 height=19 viewBox="0 0 17 19" fill=currentColor><path d="M1 2.200v14.600a1.500 1.500 0 0 0 2.300 1.200l12-7.300a1.500 1.500 0 0 0 0-2.500L3.300 1A1.500 1.500 0 0 0 1 2.200z"/></svg>Abspielen</div>
<div class=k style="position:relative;width:56px;height:56px;border-radius:28px">{FLAG}</div></div>
{'' if se else f'<div class=a style="bottom:8px;left:50%;width:140px;height:5px;margin-left:-70px;border-radius:3px;background:#000"></div>'}</div>
<script>const lim=document.getElementById('pl').getBoundingClientRect().top;for(const r of document.querySelectorAll('.r'))if(r.getBoundingClientRect().bottom>lim)r.style.visibility='hidden'</script></body></html>'''
for f,a in {'a':(420,912,0),'a-se':(375,667,0),'a-wenig':(420,912,1)}.items():open(f'{D}/{f}.html','w').write(page(*a))
