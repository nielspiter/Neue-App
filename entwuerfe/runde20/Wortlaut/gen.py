import re,os
D=os.path.dirname(os.path.abspath(__file__))
S=open('/home/user/wt/ton/Apps/Wortlaut/Resources/de.lproj/Localizable.strings').read()
L=[x.split('#') for x in re.search(r'"demo.1.lines" = "(.*?)";',S).group(1).split('|')]
T=[0,15,21,34,45,57,67,89,96,118,126,143,152,176,184,205,214,232,246,262,271,298,306,330,338,359,366,392,401,424,434,466,476,504]
V,I,M,G='#8C1C9A','#111827','#5B6270','#E6E7EB'
ck=lambda s:'%02d:%02d'%divmod(s,60)
def ic(p,s=22,w=1.9):return f'<svg width={s} height={s} viewBox="0 0 24 24" fill=none stroke=currentColor stroke-width={w} stroke-linecap=round stroke-linejoin=round>{p}</svg>'
BACK=ic('<path d="M15 5l-7 7 7 7"/>',24,2.2);SHARE=ic('<path d="M12 15V3M8 7l4-4 4 4M7 10H5v11h14V10h-2"/>',24);MORE=ic('<circle cx=4 cy=12 r=1/><circle cx=12 cy=12 r=1/><circle cx=20 cy=12 r=1/>',22,2.4)
FLAG=ic('<path d="M6 21V4h13l-4 5 4 5H6"/>',25);C='<path d="M12 4a8.5 8.5 0 1 1-8 5.7M12 4L9 1.2M12 4L9 6.8"/>'
def skip(f):return f'<div class=s><span style="display:flex{";transform:scaleX(-1)" if f else ""}">{ic(C,31,1.7)}</span><i>15</i></div>'
N=20
def pieces():
    f=T[-1]/N;cr={};c=[]
    for k in range(N):
        t={}
        for i,l in enumerate(L):
            o=min(T[i+1],(k+1)*f)-max(T[i],k*f)
            if o>0:t[l[0]]=t.get(l[0],0)+o
        for a,b in t.items():cr[a]=cr.get(a,0)+b
        w=max(t,key=lambda a:cr[a]);cr[w]-=sum(t.values());c.append(w)
    return c
def page(W,H,at,play):
    se=H<700;w=W-40;top=22 if se else 63;pos=T[at]+(4 if play else 0);x=pos/T[-1]
    bar=''
    for k,who in enumerate(pieces()):
        c=I if who=='Ich' else V
        bar+=f'<rect x={k*w/N} width={w/N+.3} height=8 fill="{c}" opacity=.28 />'
    bar+=''.join(f'<rect x={k*w/N} width={w/N+.3} height=8 fill="{I if who=="Ich" else V}"/>' for k,who in enumerate(pieces())).join([f'<g clip-path="url(#p)">','</g>'])
    kx=x*(w-16)
    rows=''
    for i in range(at,33):
        me=L[i][0]=='Ich';t=f'<time>{"<b>⚑</b><br>" if i in(10,26) else ""}{ck(T[i])}</time>';b=f'<p>{L[i][1]}</p>'
        rows+=f'<div class="r {"me" if me else ""} {"now" if i==at else ""}">{t+b if me else b+t}</div>'
    word='' if se else ('Pause' if play else 'Abspielen')
    sym='<svg width=17 height=19 viewBox="0 0 17 19" fill=currentColor>'+('<path d="M2 1h4v17H2zM11 1h4v17h-4z"/>' if play else '<path d="M1 1l15 8.5L1 18z"/>')+'</svg>'
    return f'''<!doctype html><html lang=de><meta charset=utf-8><style>*{{box-sizing:border-box;margin:0;padding:0}}html,body{{width:{W}px;height:{H}px;overflow:hidden}}
body{{position:relative;background:#FAFAFB;color:{I};font:17px/23px Inter,sans-serif;letter-spacing:-.011em;font-feature-settings:"tnum"}}
.a{{position:absolute}}.k{{position:absolute;width:44px;height:44px;border-radius:22px;background:#fff;box-shadow:0 1px 6px rgba(17,24,39,.10);display:flex;align-items:center;justify-content:center}}
.leg{{display:flex;justify-content:space-between;font-size:15px;line-height:20px;font-weight:600}}.leg span{{display:flex;align-items:center;gap:7px}}.leg i{{width:14px;height:9px;border-radius:4px}}
.tab{{display:flex;gap:22px;font-size:16px;line-height:22px;font-weight:600;color:{M}}}.tab b{{font-weight:600;padding-bottom:7px;white-space:nowrap}}.tab .on{{color:{I};box-shadow:0 2px 0 {I}}}
.r{{display:flex;align-items:flex-end;gap:8px;margin-top:8px}}.r p{{background:#F6E3F8;border-radius:18px;padding:10px 14px 11px;position:relative;overflow:hidden}}.r time{{font-size:13px;line-height:16px;color:{M};margin-bottom:12px;flex:none}}
.me{{justify-content:flex-end}}.me p{{background:#E3E6EC}}.now p{{font-size:20px;line-height:27px;font-weight:500;padding-left:18px}}.now p:before{{content:"";position:absolute;left:0;top:0;bottom:0;width:5px;background:{V}}}.now.me p{{padding:10px 18px 11px 14px}}.now.me p:before{{left:auto;right:0;background:{I}}}.now time{{color:{I}}}
.s{{width:48px;height:56px;display:flex;align-items:center;justify-content:center;position:relative}}.s i{{position:absolute;font:700 10px/16px Inter;top:21px}}
.btn{{flex:1;height:56px;border-radius:28px;background:{I};color:#fff;font-weight:600;display:flex;align-items:center;justify-content:center;gap:9px}}</style><body>
<img class=a src=leiste-{"se" if se else "air"}.png style="left:0;top:0;width:{W}px;mix-blend-mode:multiply">
<div class=k style="left:16px;top:{top}px">{BACK}</div><div class=k style="right:68px;top:{top}px">{SHARE}</div><div class=k style="right:16px;top:{top}px">{MORE}</div>
<div class=a style="left:68px;right:120px;top:{top+1}px"><div style="font-weight:600;line-height:22px;white-space:nowrap">Arzttermin Dr. Brandt</div><div style="font-size:14px;line-height:18px;color:{M}">Heute, 8:10, 8 Min.</div></div>
<div class="a tab" style="left:20px;top:{top+(56 if se else 64)}px"><b class=on>Abschrift</b><b>Markiert 2</b><b>Zusammenfassung</b></div>
<div class="a leg" style="left:20px;right:20px;top:{top+(96 if se else 106)}px"><span><i style="background:{V}"></i>Dr. Brandt</span><span>Ich<i style="background:{I}"></i></span></div>
<div class=a style="left:20px;right:20px;top:{top+(116 if se else 128)}px">{rows}</div>
<div class=a id=pl style="left:0;right:0;bottom:0;height:{122 if se else 150}px;background:#FAFAFB;padding:10px 20px">
<svg width={w} height=16 style="display:block"><clipPath id=c><rect width={w} height=8 rx=4 /></clipPath><clipPath id=p><rect width={kx+8} height=8 /></clipPath><g transform="translate(0 4)" clip-path="url(#c)">{bar}</g><circle cx={kx+8} cy=8 r=8 fill="{I}" stroke="#FAFAFB" stroke-width=2 /></svg>
<div style="display:flex;justify-content:space-between;font-size:13px;line-height:18px;margin-top:2px"><b style="font-weight:600">{ck(pos)}</b><span style="color:{M}">08:24</span></div>
<div style="display:flex;align-items:center;gap:8px;margin-top:4px"><div class=s style="font-weight:600;justify-content:flex-start">1×</div>{skip(0)}<div class=btn>{sym}{word}</div>{skip(1)}<div class=s style="justify-content:flex-end">{FLAG}</div></div></div>
<script>const lim=document.getElementById('pl').getBoundingClientRect().top;for(const r of document.querySelectorAll('.r'))if(r.getBoundingClientRect().bottom>lim)r.style.visibility='hidden'</script></body></html>'''
for f,a in {'a':(420,912,0,0),'a-se':(375,667,0,0),'b':(420,912,16,1),'b-se':(375,667,15,1)}.items():open(f'{D}/{f}.html','w').write(page(*a))
