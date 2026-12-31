import re,os
from PIL import Image
import numpy as np
D='/tmp/ez/entwuerfe21/Entdeckerfuchs/'
# Statusleisten: Weiss entfernen; helle Fassung fuer das Foto
for n in('air','se'):
    a=np.asarray(Image.open(D+f'bild/sb-{n}.png').convert('RGB')).astype(float)
    sat=a.max(2)-a.min(2); al=255-a.min(2)
    al=np.where(al<4,0,al)
    f=al[...,None]/255; col=np.where(f>0,(a-255*(1-f))/np.maximum(f,.01),0).clip(0,255)
    o=np.dstack([col,al]).astype('uint8'); Image.fromarray(o).save(D+f'bild/dunkel-{n}.png')
    w=o.copy(); m=sat<40
    if n=='air': m[:, 255:492]=False
    w[m,:3]=255; Image.fromarray(w).save(D+f'bild/hell-{n}.png')
S=open('/home/user/wt/fuchs/Apps/Entdeckerfuchs/Sources/FoxArt.swift').read()
T=dict(orange='EE6A2C',shade='C94A16',cream='FFF4E4',creamShade='EBD5BF',ink='1B1F3B',earInside='2A2438',paw='1B1F3B',pawFar='33375A',toe='4A4F73',shine='7A80A3',white='fff',tongue='E8836F',scarf='2F5DA8',scarfShade='21437E')
def art(n):
    b=re.search(r'static let '+n+r': \[Part\] = \[(.*?)\n    \]',S,re.S).group(1)
    return ''.join(f'<path d="{p}" fill="#{T[t]}"'+(f' opacity="{o}"' if o else '')+'/>' for p,t,o in re.findall(r'Part\("([^"]+)", \.(\w+)(?:, opacity: ([\d.]+))?\)',b))
def head(x,y,s,t,look=(0,0)):
    return f'<g transform="translate({x} {y}) rotate({t}) scale({s}) translate(-100 -85)"><g transform="rotate(-3 140 70)">{art("farEar")}</g><g transform="rotate(4 60 70)">{art("nearEar")}</g>{art("face")}{art("nose")}<g transform="translate({look[0]*2} {look[1]*1.5})">{art("amazedEyes")}</g>{art("amazedLook")}</g>'
def sniff(x,y,w): return f'<svg class="p" style="left:{x}px;top:{y}px;overflow:visible" width="{w}" height="{w*226/330}" viewBox="0 0 330 226">{art("sniff")}{head(264,104,.62,8,(1,-.4))}</svg>'
def back(x,y,w): return f'<svg class="p" style="left:{x}px;top:{y}px;overflow:visible" width="{w}" height="{w*226/250}" viewBox="0 0 250 226">{art("back")}<g transform="rotate(7 100 110)">{art("backHead")}</g></svg>'
def hill(W,H,y,rise=26):
    g=''
    for x0 in(6,26,W-44,W-20):
        t=x0/W; yy=y-2*rise*2*t*(1-t)
        for i,(dx,h) in enumerate([(0,13),(4,18),(8,11)]): g+=f'<path d="M{x0+dx} {yy+3}L{x0+dx+(i-1)*4} {yy-h}L{x0+dx+4} {yy+3}z" fill="{"#3C9449" if i%2 else "#4FAE5B"}"/>'
    return f'<svg class="p" style="left:0;top:0" width="{W}" height="{H}"><path d="M0 {y}Q{W/2} {y-2*rise} {W} {y}V{H}H0z" fill="#C9E6FF"/>{g}<path d="M-5 {y}Q{W/2} {y-2*rise} {W+5} {y}" fill="none" stroke="#4FAE5B" stroke-width="7"/></svg>'
adult='<svg class="ad" viewBox="0 0 40 44" fill="#C23F0B"><circle cx="14" cy="5" r="5"/><path d="M8 13q6-4 12 0l6 9-3 2.400-4-5v8l3 15h-5l-3-13-4 13H5l4-15v-8l-3 6-3-2z"/><circle cx="31" cy="21" r="4"/><path d="M27 27q4-2 8 0l3 7-2.500 1.500-1.500-3v4l1.500 6H32l-1-5-1 5h-4l2-7v-5l-3-3z"/></svg>'
spk='<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><path d="M4 9.500v5h3.500L12 18.500v-13L7.500 9.500zM15.500 9.200a4 4 0 0 1 0 5.600M18.300 6.500a8 8 0 0 1 0 11"/></svg>'
X='<svg class="x" viewBox="0 0 44 44"><circle cx="22" cy="22" r="22" fill="#D7EAFF"/><path d="M15.500 15.500l13 13m0-13l-13 13" stroke="#1B1F3B" stroke-width="2.800" stroke-linecap="round"/></svg>'
CSS='''*{box-sizing:border-box;margin:0;padding:0}@font-face{font-family:Nu;src:url(bild/nunito-latin-wght-normal.woff2);font-weight:200 1000}
body{position:relative;width:%(W)spx;height:%(H)spx;overflow:hidden;background:#EDF6FF;color:#1B1F3B;font-family:Nu}
.p{position:absolute;display:block}.x{position:absolute;width:44px;height:44px;right:%(m)spx}
h1{font-weight:900;letter-spacing:-.02em;line-height:1;white-space:nowrap}.q{color:#4A506A;font-weight:700;font-size:16px;line-height:20px}
.ad{flex:none;width:40px;height:44px}.s{display:flex;align-items:center;gap:14px;font-weight:800;font-size:%(sf)spx;line-height:1.25}
.t{font-weight:600;font-size:%(tf)spx;line-height:1.32}.r{display:flex;gap:10px}.c{height:46px;border-radius:23px;padding:0 17px;display:flex;align-items:center;gap:8px;font-weight:800;font-size:16px;white-space:nowrap}
.v{background:#D7EAFF}.w{border:1.500px solid #6B7188;background:#fff}.e{background:#fff}.k{font-weight:700;font-size:14px;line-height:18px;color:#4A506A;text-align:center}
.b{height:%(bh)spx;border-radius:32px;background:#C23F0B;color:#fff;display:flex;align-items:center;justify-content:center;font-weight:800;font-size:20px}'''
def page(name,W,H,body,**k):
    d=dict(W=W,H=H,m=20,sf=18,tf=18,bh=62);d.update(k)
    open(D+name+'.html','w').write(f'<!doctype html><html lang="de"><meta charset="utf-8"><title>Entdeckerfuchs {name}</title><style>{CSS%d}</style><body>{body}')
def bar(n,W,tone): return f'<img class="p" src="bild/{tone}-{n}.png" style="left:0;top:0;width:{W}px">'
SAFE='<div>Wir gucken nur, nicht anfassen.<br>Komm, wir fragen<br>einen Erwachsenen!</div>'
FACT='Unter den bunten Deckflügeln liegen dünne Flügel zum Fliegen.'
ROW=f'<div class="r"><div class="c v">{spk}Vorlesen</div><div class="c w">Das stimmt nicht</div></div>'
def foot(W,m,bot,bh): return f'<div class="p" style="left:{m}px;right:{m}px;bottom:{bot}px"><div class="k" style="margin-bottom:9px">Der Fuchs ist eine KI und kann sich irren.</div><div class="b">Ab in den Bau</div></div>'
def room(W,top,h,r=44):
    x=10;w=W-20
    return f'<svg class="p" style="left:{x}px;top:{top}px" width="{w}" height="{h}" viewBox="0 0 {w} {h}" preserveAspectRatio="none"><path d="M{r+8} 8Q{w/2} -7 {w-r-8} 9Q{w-8} 13 {w-4} {r+20}Q{w+2} {h/2} {w-3} {h-r}Q{w-8} {h-1} {w-r-14} {h-1}H{r+10}Q6 {h} 3 {h-r}Q-2 {h/2} 4 {r+16}Q8 12 {r+8} 8z" fill="#fff"/></svg>'
for n,W,H in(('air',420,912),('se',375,667)):
    se=n=='se'; suf='-se' if se else ''; m=20
    # a: Der Name oben, der Fund riesig auf der Wiese, der Fuchs klein daneben
    bw=208 if se else 270; hy=302 if se else 448; bh=bw*510/640
    fw=134 if se else 128
    top=hy-26
    beetle=f'<img class="p" src="bild/cut-ladybird.png" style="left:{W-bw-8}px;top:{top-bh+6}px;width:{bw}px">'
    shadow=f'<div class="p" style="left:{W-bw+20}px;top:{top-10}px;width:{bw-50}px;height:13px;border-radius:50%;background:#1B1F3B38;filter:blur(4px)"></div>'
    ty=32 if se else 72
    b=hill(W,H,hy)+shadow+beetle+sniff(4,top-fw*218/330+5,fw)+bar(n,W,'dunkel')
    b+=X.replace('class="x"',f'class="x" style="top:{ty-4}px"')
    b+=f'<div class="p" style="left:{m}px;top:{ty+(4 if se else 48)}px"><h1 style="font-size:{34 if se else 48}px">Ein Marienkäfer</h1><div class="q" style="margin-top:{4 if se else 8}px">Ziemlich sicher erkannt</div></div>'
    rt=hy+(4 if se else 14); rh=222 if se else 262
    b+=room(W,rt,rh)+f'<div class="p" style="left:32px;right:26px;top:{rt+(20 if se else 28)}px;display:flex;flex-direction:column;gap:{12 if se else 18}px"><div class="s">{adult}{SAFE}</div><div class="t">{FACT}</div>{ROW}</div>'
    b+=foot(W,m,12 if se else 40,0)
    page('a'+suf,W,H,b,sf=16 if se else 18,tf=17 if se else 20,bh=54 if se else 62)
    # b: Das eigene Foto bleibt stehen, der Fuchs sitzt davor, darunter der Name
    hy=296 if se else 420; ph=hy+10
    iw=740 if se else 1050; ih=iw/1.5
    # Kaefermitte im Foto etwa bei 50%/52% -> etwas rechts der Mitte
    b=f'<div class="p" style="left:0;top:0;width:{W}px;height:{ph}px;overflow:hidden"><img src="bild/demo-kaefer.jpg" style="position:absolute;width:{iw}px;left:{W*.635-iw*.476}px;top:{(168 if se else 236)-ih*.55}px"></div>'
    fw=112 if se else 128
    b+=hill(W,H,hy)+back(6,hy-20-fw*220/250+4,fw)+bar(n,W,'hell')
    b+=X.replace('class="x"',f'class="x" style="top:{28 if se else 68}px"')
    y=hy+(2 if se else 14)
    b+=f'<div class="p" style="left:{m}px;right:{m}px;top:{y}px;display:flex;flex-direction:column;gap:{10 if se else 17}px"><div><h1 style="font-size:{38 if se else 48}px">Ein Marienkäfer</h1><div class="q" style="margin-top:{3 if se else 7}px">Ziemlich sicher erkannt</div></div><div class="s" style="background:#fff;border-radius:24px;padding:{9 if se else 14}px 12px">{adult}{SAFE}</div><div class="t">{FACT}</div>{ROW.replace('c v','c v e')}</div>'
    b+=foot(W,m,12 if se else 40,0)
    page('b'+suf,W,H,b,sf=16 if se else 18,tf=16 if se else 19,bh=54 if se else 62)
