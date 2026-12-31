base='''<!doctype html><meta charset=utf-8><style>*{box-sizing:border-box;margin:0}body{font:17px/22px Inter;letter-spacing:-.2px;color:#14181F;background:#fff}section{display:none;position:relative;height:100vh;overflow:hidden}section:target{display:block}
.st{height:54px;padding:18px 34px 0;font-weight:600;display:flex;justify-content:space-between}h1{font:600 30px/36px "Inter Display";letter-spacing:-.6px}.m{color:#5B6673}.s{font-size:15px;line-height:20px}.t{font-size:13px;line-height:18px}.p{padding:0 20px}
.k{height:54px;border-radius:27px;background:#1466B8;color:#fff;display:flex;align-items:center;justify-content:center;gap:9px;font-weight:600}.k.z{background:#F5F7FA;color:#14181F}
.x{width:44px;height:44px;border-radius:22px;background:#F5F7FA;display:flex;align-items:center;justify-content:center}.bar{position:absolute;bottom:0;left:0;right:0;background:#fff;padding:12px 20px 34px;display:grid;gap:12px}
.b{position:absolute;left:0;right:0;bottom:0}.n{width:26px;height:26px;border-radius:13px;background:#14181F;color:#fff;font:600 13px/26px Inter;text-align:center;flex:none}.r{display:flex;gap:12px;padding:12px 0;border-bottom:1px solid #ECEDF0;align-items:flex-start}
.d{border:1.5px dashed #7A8594;border-radius:50%%;display:flex;align-items:center;justify-content:center;flex-direction:column;color:#1466B8}
@media(max-height:700px){.st{height:20px;padding:0 8px;font-size:12px}.bar{padding-bottom:8px;gap:8px}.g{display:none}}</style>'''
def ic(d,s=20,w=2,c='currentColor'):return f'<svg width={s} height={s} viewBox="0 0 24 24" fill=none stroke="{c}" stroke-width={w} stroke-linecap=round stroke-linejoin=round style="flex:none">{d}</svg>'
cam='<path d="M3 8h4l2-3h6l2 3h4v11H3z"/><circle cx=12 cy=13 r=3.6 />';x='<path d="M6 6l12 12M18 6L6 18"/>';dots='<circle cx=5 cy=12 r=1 /><circle cx=12 cy=12 r=1 /><circle cx=19 cy=12 r=1 />';per='<circle cx=12 cy=8 r=3.6 /><path d="M5 20c0-8 14-8 14 0"/>';dn='<path d="M6 9l6 6 6-6"/>'
cnt=[0]
def brett(t=30,k=11):
 cnt[0]+=1;n=cnt[0]
 return f'<svg class=b width=100% height={t+k+8} viewBox="0 0 380 {t+k+8}" preserveAspectRatio=none><defs><linearGradient id=o{n} x1=0 y1=0 x2=0 y2=1><stop stop-color="#E6EAF0"/><stop offset=1 stop-color="#F3F5F8"/></linearGradient><linearGradient id=v{n} x1=0 y1=0 x2=0 y2=1><stop stop-color="#DEE3EA"/><stop offset=1 stop-color="#C6CDD7"/></linearGradient></defs><path d="M{t*.42} 0H{380-t*.42}L380 {t}H0z" fill="url(#o{n})"/><rect y={t} width=380 height={k} fill="url(#v{n})"/></svg>'
st='<div class=st><span>9:41</span><span>●●●</span></div>'
z1=f'''<section id=z1>{st}<div class=p style="display:flex;justify-content:space-between;padding-top:3px"><div class=x>{ic(x)}</div><div class=x>{ic(dots,22,2.6)}</div></div>
<div class=p style="padding-top:8px"><h1>Die Marke fehlt noch</h1><p class=m style="margin-top:4px">Am Foto lässt sich nicht sicher sagen, was das ist. Deshalb gibt es noch keinen Preis.</p>
<div id=buehne style="position:relative">{brett()}<img src=a/frei-vase.png id=v style="position:absolute;left:12%;bottom:24px"><div class=d id=l style="position:absolute;right:7%;bottom:32px">{ic(cam,30,1.7)}<div class=n style="position:absolute;left:4%;top:4%">2</div></div><div class=n style="position:absolute;left:4%;bottom:52px">1</div></div>
<div style="margin-top:10px"><div class=r><div class=n>1</div><div><b style="font-weight:600">Das ganze Stück, noch einmal</b></div></div><div class=r><div class=n>2</div><div><b style="font-weight:600">Marke fotografieren</b><div class="m s">Unterseite des Fußes</div></div></div>
<p class="m t" style="padding-top:10px">Beide Fotos zusammen zählen als neue Einschätzung.</p></div>
</div><div class=bar><div class=k>{ic(cam)}Beides fotografieren</div><div class="k z">In die Sammlung</div></div></section>'''
def platz(l):return f'<div style="flex:1;position:relative;height:var(--ph)">{brett(22,8)}<div class=d style="position:absolute;left:50%;margin-left:calc(var(--pd)/-2);bottom:20px;width:var(--pd);height:var(--pd)">{ic(per,30,1.7)}</div></div>'
z2=f'''<section id=z2>{st}<div class=p style="display:flex;align-items:center;padding-top:3px;font-weight:600"><div class=x>{ic(x)}</div><div style="flex:1;text-align:center;padding-right:44px">Nachlass aufteilen</div></div>
<div class=p style="padding-top:12px"><h1>Wer bekommt was?</h1><p class=m style="margin-top:4px">6 Stücke sind noch offen. Die Namen bleiben auf deinem iPhone.</p>
<div id=b2 style="position:relative">{brett(24,9)}<div style="position:absolute;left:24px;right:24px;bottom:20px;display:flex;justify-content:space-around;align-items:flex-end"><img src=a/frei-vase.png class=i1><img src=a/frei-krug.png class=i2><img src=a/frei-auto.png class=i3></div></div>
<div style="display:flex;gap:20px;margin-top:var(--pg)"><div style="flex:1">{platz(1)}<div style="text-align:center;color:#1466B8;font-weight:600;font-size:15px;line-height:28px">Name eintragen</div></div><div style="flex:1">{platz(2)}<div style="text-align:center;color:#1466B8;font-weight:600;font-size:15px;line-height:28px">Name eintragen</div></div></div>
<div style="margin-top:6px"><div class=r><div class=n>1</div>Eintragen, wer erbt</div><div class=r><div class=n>2</div>Wünsche je Stück anhaken</div><div class=r><div class=n>3</div>Vorschlag und Ausgleich ansehen</div></div>
<p class="m t" style="padding-top:12px">Gerechnet mit der Mitte der Schätzung oder deinem eigenen Wert. Das hilft beim Reden, ist aber keine Rechts- oder Steuerberatung. Bei wertvollen Stücken vorher ein Gutachten holen.</p></div>
<div class=bar><div class=k>Person hinzufügen</div></div></section>'''
css='''<style>#buehne{height:360px}#v{height:310px}#l{width:140px;height:140px}#b2{height:206px}.i1{height:176px}.i2{height:128px}.i3{height:80px}:root{--ph:116px;--pd:88px;--pg:10px}
@media(max-height:700px){#buehne{height:178px}#v{height:140px}#l{width:88px;height:88px}#b2{height:92px}.i1{height:72px}.i2{height:54px}.i3{height:36px}:root{--ph:58px;--pd:46px;--pg:2px}#z2 .r{padding:7px 0}}</style>'''
open('index.html','w').write(base.replace('%%','%')+css+z1+z2)
