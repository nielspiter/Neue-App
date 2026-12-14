import os
OUT="/home/user/Neue-App/Apps/BibelGlaube/entwuerfe/quellen/b"
def ic(d,s=24,sw=1.7,extra=""):
    return f'<svg width="{s}" height="{s}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true" {extra}>{d}</svg>'
P={
'sun':'<circle cx="12" cy="12" r="4"/><path d="M12 3v2M12 19v2M3 12h2M19 12h2M5.6 5.6L7 7M17 17l1.4 1.4M5.6 18.4L7 17M17 7l1.4-1.4"/>',
'book':'<path d="M4 5.5C6.5 4.5 9.5 4.5 12 6c2.5-1.5 5.5-1.5 8-.5V19c-2.5-1-5.5-1-8 .5-2.5-1.5-5.5-1.5-8-.5z"/><path d="M12 6v13.5"/>',
'plan':'<rect x="4" y="5" width="16" height="15" rx="3"/><path d="M4 10h16M8 3v4M16 3v4M9 15l2 2 4-4"/>',
'comp':'<circle cx="12" cy="12" r="9"/><path d="M15.5 8.5l-2 5-5 2 2-5z"/>',
'me':'<circle cx="12" cy="8" r="4"/><path d="M4.5 20c.8-4 3.8-6 7.5-6s6.7 2 7.5 6"/>',
'back':'<path d="M15 5l-7 7 7 7"/>','chev':'<path d="M9 5l7 7-7 7"/>','down':'<path d="M6 9l6 6 6-6"/>',
'search':'<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4.5 4.5"/>',
'note':'<path d="M5 4h14v11l-5 5H5z"/><path d="M14 20v-5h5M8.5 9h7M8.5 12.5h4"/>',
'mark':'<path d="M7 4h10v17l-5-4-5 4z"/>',
'copy':'<rect x="8" y="8" width="12" height="12" rx="2.5"/><path d="M16 8V6a2 2 0 0 0-2-2H6a2 2 0 0 0-2 2v8a2 2 0 0 0 2 2h2"/>',
'share':'<path d="M12 15V4M8 8l4-4 4 4M5 12v7h14v-7"/>',
'flame':'<path d="M12 3c1 4 5 6 5 11a5 5 0 0 1-10 0c0-2 1-3 2-4 0 2 1 3 2 3 0-3-1-6 1-10z"/>',
'check':'<path d="M5 12.5l4.5 4.5L19 7"/>','bell':'<path d="M6 17V11a6 6 0 0 1 12 0v6l1.5 2h-15zM10 21h4"/>',
'moon':'<path d="M20 14.5A8 8 0 0 1 9.5 4 8 8 0 1 0 20 14.5z"/>','type':'<path d="M4 19L9 6l5 13M5.8 15h6.4M15 19l3-8 3 8M16 17h4"/>',
'globe':'<circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c3 3 3 15 0 18M12 3c-3 3-3 15 0 18"/>',
'pray':'<path d="M12 21c-4-3-7-6-7-10a4 4 0 0 1 7-2.5A4 4 0 0 1 19 11c0 4-3 7-7 10z"/>',
'hl':'<path d="M4 20h6M14 4l6 6-9 9-6 1 1-6z"/>','doc':'<path d="M6 3h9l4 4v14H6z"/><path d="M14 3v5h5"/>','lock':'<rect x="5" y="11" width="14" height="9" rx="2.5"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>',
'card':'<rect x="3" y="6" width="18" height="12" rx="3"/><path d="M3 10h18"/>','aa':'<path d="M4 19L9 6l5 13M5.8 15h6.4"/>',
}
def I(n,s=24,sw=1.7): return ic(P[n],s,sw)

BASE="""*{box-sizing:border-box}html,body{margin:0;padding:0}body{background:#888}
.screen{width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--ui);-webkit-font-smoothing:antialiased}
.sb{height:47px;display:flex;align-items:flex-end;justify-content:space-between;padding:0 28px 6px;font:600 16px var(--ui)}
.sb .r{display:flex;gap:6px;align-items:center}
.abs{position:absolute}.row{display:flex;align-items:center}.grow{flex:1}
.ico{display:inline-flex;flex:none}
.tabbar .t{display:flex;flex-direction:column;align-items:center;justify-content:center;gap:3px;font:600 12px var(--ui)}
.tabbar{position:absolute;display:flex}
.tabbar .t{flex:1}
.bar{height:var(--barh);background:var(--track);border-radius:99px;overflow:hidden}.bar i{display:block;height:100%;background:var(--accent);border-radius:99px}
.btn{display:flex;align-items:center;justify-content:center;gap:8px;height:48px;font:700 17px var(--ui);color:var(--onaccent);background:var(--accent)}
.hl1{background:var(--h1)!important}.hl2{background:var(--h2)!important}.hl3{background:var(--h3)!important}.hl4{background:var(--h4)!important}.hl5{background:var(--h5)!important}
.dots{display:flex;gap:8px}.dot{width:34px;height:34px;border-radius:50%;display:flex;align-items:center;justify-content:center;font:600 13px var(--ui)}
p{margin:0}h1,h2,h3{margin:0;font-weight:inherit}
"""
HL=":root{--h1:#F5E27B;--h2:#BFE5C4;--h3:#BBD9F2;--h4:#F4CBDC;--h5:#D6CAF0}"

# ---------------- B1: Papier & Tinte ----------------
CSS1=HL+"""
:root{--bg:#F6F1E6;--card:#FFFCF5;--ink:#1D2A27;--muted:#59645F;--line:#D9D1BD;--accent:#1D5A4A;--onaccent:#FFFDF6;--gold:#8A5E10;--track:#E3DCC8;--barh:6px;--ui:'Source Sans 3',system-ui,sans-serif;--serif:'Newsreader',Georgia,serif}
.screen{font-size:17px}
.serif{font-family:var(--serif)}
.eyebrow{font:700 12.5px var(--ui);letter-spacing:.14em;text-transform:uppercase;color:var(--gold)}
.title{font:500 34px/1.1 var(--serif);letter-spacing:-.01em}
.muted{color:var(--muted)}
.rule{height:1px;background:var(--line)}
.orn{display:flex;align-items:center;gap:10px;color:var(--gold);justify-content:center}.orn:before,.orn:after{content:"";height:1px;background:var(--line);flex:1}
.btn{border-radius:6px}
.tabbar{left:0;right:0;bottom:0;height:84px;background:var(--bg);border-top:1px solid var(--line);padding:6px 6px 22px}
.tabbar .t{color:var(--muted);position:relative}
.tabbar .t.on{color:var(--accent)}.tabbar .t.on:before{content:"";position:absolute;top:-7px;left:22%;right:22%;height:3px;background:var(--accent)}
.card{background:var(--card);border:1px solid var(--line);border-radius:8px}
.chip{display:inline-flex;align-items:center;height:30px;padding:0 12px;border:1px solid var(--line);border-radius:4px;font:600 14px var(--ui);color:var(--ink)}
.li{display:flex;align-items:center;gap:14px;min-height:52px;border-bottom:1px solid var(--line)}
.li .k{font:700 12px var(--ui);letter-spacing:.1em;text-transform:uppercase;color:var(--muted)}
.dot{border:1.5px solid var(--line);color:var(--muted)}.dot.on{background:var(--accent);border-color:var(--accent);color:var(--onaccent)}
.sec{font:700 13px var(--ui);letter-spacing:.14em;text-transform:uppercase;color:var(--gold)}
.vnum{font:700 12.5px var(--ui);color:var(--gold);vertical-align:super;margin-right:3px}
"""
# ---------------- B2: Nordlicht ----------------
CSS2=HL+"""
:root{--bg:#ECF0F8;--card:#FFFFFF;--ink:#141B34;--muted:#545C78;--line:#DCE2F0;--accent:#2B3A8F;--onaccent:#FFFFFF;--teal:#0B7A83;--track:#D9DFF0;--barh:10px;--ui:'Plus Jakarta Sans',system-ui,sans-serif;--serif:'Plus Jakarta Sans',system-ui,sans-serif}
.screen{font-size:17px}
.eyebrow{font:700 13px var(--ui);color:var(--teal)}
.title{font:800 32px/1.1 var(--ui);letter-spacing:-.025em}
.muted{color:var(--muted)}
.btn{border-radius:16px}
.tabbar{left:14px;right:14px;bottom:22px;height:66px;background:#fff;border-radius:33px;box-shadow:0 8px 28px rgba(30,40,100,.16);padding:6px;gap:2px}
.tabbar .t{color:var(--muted);border-radius:27px;font-size:12px}
.tabbar .t.on{color:var(--accent);background:#E4E8FA}
.card{background:var(--card);border-radius:24px;box-shadow:0 2px 10px rgba(30,40,100,.07)}
.chip{display:inline-flex;align-items:center;height:30px;padding:0 13px;border-radius:99px;background:#E4E8FA;font:700 13.5px var(--ui);color:var(--accent)}
.dot{background:#E4E8FA;color:var(--muted)}.dot.on{background:var(--teal);color:#fff}
.sec{font:800 20px var(--ui);letter-spacing:-.01em}
.vnum{font:800 12.5px var(--ui);color:var(--teal);vertical-align:super;margin-right:4px}
.li{display:flex;align-items:center;gap:14px;min-height:54px}
"""
FONTS={
 '1':"https://fonts.googleapis.com/css2?family=Newsreader:ital,opsz,wght@0,6..72,400;0,6..72,500;0,6..72,600;1,6..72,400&family=Source+Sans+3:wght@400;600;700&display=swap",
 '2':"https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap"}

def sb(color=""):
    return f'<div class="sb"><span>9:41</span><span class="r"><svg width="18" height="12" viewBox="0 0 18 12" fill="currentColor"><rect x="0" y="8" width="3" height="4" rx="1"/><rect x="5" y="5" width="3" height="7" rx="1"/><rect x="10" y="2.5" width="3" height="9.5" rx="1"/><rect x="15" y="0" width="3" height="12" rx="1"/></svg><svg width="27" height="13" viewBox="0 0 27 13" fill="none"><rect x=".5" y=".5" width="22" height="12" rx="3.5" stroke="currentColor" opacity=".5"/><rect x="2" y="2" width="17" height="9" rx="2" fill="currentColor"/><rect x="24" y="4.5" width="2" height="4" rx="1" fill="currentColor" opacity=".5"/></svg></span></div>'

def tabbar(active,t):
    items=[('Heute','sun'),('Bibel','book'),('Pläne','plan'),('Entdecken','comp'),('Ich','me')]
    s='<nav class="tabbar" aria-label="Menü">'
    for n,i in items:
        s+=f'<div class="t{" on" if n==active else ""}">{I(i,24,1.8 if n==active else 1.6)}<span>{n}</span></div>'
    return s+'</nav>'

def page(name,t,body,w=390,h=844,extra_css=""):
    css=BASE+(CSS1 if t=='1' else CSS2)+extra_css
    html=f'<!doctype html>\n<html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>{name}</title>\n<link rel="stylesheet" href="{FONTS[t]}">\n<style>{css}</style></head>\n<body>{body}</body></html>\n'
    open(os.path.join(OUT,f"{name}-B{t}.html"),"w",encoding="utf-8").write(html)

JES="fürchte dich nicht, ich bin mit dir; weiche nicht, denn ich bin dein Gott; ich stärke dich, ich helfe dir auch, ich erhalte dich durch die rechte Hand meiner Gerechtigkeit."
V={14:"Und wie Mose in der Wüste eine Schlange erhöht hat, also muß des Menschen Sohn erhöht werden,",
15:"auf das alle, die an ihn glauben, nicht verloren werden, sondern das ewige Leben haben.",
16:"Also hat Gott die Welt geliebt, daß er seinen eingeborenen Sohn gab, auf daß alle, die an ihn glauben, nicht verloren werden, sondern das ewige Leben haben.",
17:"Denn Gott hat seinen Sohn nicht gesandt in die Welt, daß er die Welt richte, sondern daß die Welt durch ihn selig werde.",
18:"Wer an ihn glaubt, der wird nicht gerichtet; wer aber nicht glaubt, der ist schon gerichtet, denn er glaubt nicht an den Namen des eingeborenen Sohnes Gottes.",
19:"Das ist aber das Gericht, daß das Licht in die Welt gekommen ist, und die Menschen liebten die Finsternis mehr als das Licht; denn ihre Werke waren böse.",
20:"Wer arges tut, der haßt das Licht und kommt nicht an das Licht, auf daß seine Werke nicht gestraft werden.",
21:"Wer aber die Wahrheit tut, der kommt an das Licht, daß seine Werke offenbar werden; denn sie sind in Gott getan."}

# ---------- Start ----------
def start(t):
    if t=='1':
        return f'''<div class="screen">{sb()}
<div class="abs" style="top:58px;left:24px;right:24px">
<div class="eyebrow">Montag, 14. Dezember</div><h1 class="title" style="margin-top:4px">Heute</h1></div>
<div class="abs" style="top:126px;left:24px;right:24px;text-align:center">
<div class="orn"><span class="eyebrow">Tagesvers</span></div>
<p class="serif" style="font:italic 400 21px/1.38 var(--serif);margin:12px 0 8px">„{JES}“</p>
<p class="muted" style="font:600 15px var(--ui)">Jesaja 41,10 · Luther 1912</p></div>
<div class="abs card" style="top:362px;left:24px;right:24px;padding:16px 18px 18px;border-left:4px solid var(--accent)">
<div class="row"><span class="sec">Heutiger Plan</span><span class="grow"></span><span class="muted" style="font:600 14px var(--ui)">Tag 5 von 30</span></div>
<div style="font:500 24px/1.2 var(--serif);margin:6px 0 2px">Psalmen in 30 Tagen</div>
<div class="muted" style="font-size:16px;margin-bottom:12px">Psalm 23–25</div>
<div class="row" style="gap:14px"><div class="bar grow"><i style="width:17%"></i></div><div class="btn" style="width:116px">Lesen</div></div></div>
<div class="abs" style="top:550px;left:24px;right:24px">
<div class="li" style="border-top:1px solid var(--line)"><span class="ico" style="color:var(--accent)">{I('book',24)}</span><div class="grow"><div class="k">Weiterlesen</div><div style="font:500 20px var(--serif)">Johannes 3</div></div><span class="muted ico">{I('chev',20)}</span></div>
<div class="li"><span class="ico" style="color:var(--gold)">{I('flame',24)}</span><div class="grow"><div class="k">Serie</div><div style="font:500 20px var(--serif)">6 Tage in Folge</div></div></div>
<div class="li" style="min-height:62px"><span class="ico" style="color:var(--accent)">{I('pray',24)}</span><div class="grow"><div class="k">Gebetsanliegen</div><div style="font:500 20px var(--serif)">Für Mama: Genesung</div></div><span class="muted ico">{I('chev',20)}</span></div></div>
{tabbar('Heute','1')}</div>'''
    return f'''<div class="screen">{sb()}
<div class="abs row" style="top:58px;left:20px;right:20px"><h1 class="title">Heute</h1><span class="grow"></span><span class="chip">Mo, 14. Dez.</span></div>
<div class="abs" style="top:104px;left:16px;right:16px;border-radius:28px;padding:22px 22px 20px;color:#fff;background:linear-gradient(145deg,#2B3A8F 0%,#4636A0 100%)">
<div class="row" style="gap:8px;font:700 13px var(--ui);opacity:.85">{I('sun',18)}<span>TAGESVERS</span></div>
<p style="font:600 19px/1.42 var(--ui);margin:10px 0 12px">„{JES}“</p>
<p style="font:600 14.5px var(--ui);opacity:.85">Jesaja 41,10 · Luther 1912</p></div>
<div class="abs card" style="top:384px;left:16px;right:16px;padding:16px 18px">
<div class="row"><span class="eyebrow">Heutiger Plan</span><span class="grow"></span><span class="chip" style="height:26px">Tag 5 von 30</span></div>
<div style="font:800 21px var(--ui);margin:6px 0 1px">Psalmen in 30 Tagen</div>
<div class="muted" style="font-size:16px;margin-bottom:12px">Psalm 23–25</div>
<div class="row" style="gap:14px"><div class="bar grow"><i style="width:17%"></i></div><div class="btn" style="width:112px;height:46px;border-radius:23px">Lesen</div></div></div>
<div class="abs row" style="top:564px;left:16px;right:16px;gap:12px">
<div class="card grow" style="padding:14px 16px;height:96px"><div class="row" style="gap:6px;color:var(--teal);font:700 13px var(--ui)">{I('book',18)}Weiterlesen</div><div style="font:800 20px var(--ui);margin-top:8px">Johannes 3</div></div>
<div class="card grow" style="padding:14px 16px;height:96px"><div class="row" style="gap:6px;color:var(--teal);font:700 13px var(--ui)">{I('flame',18)}Serie</div><div style="font:800 19px/1.2 var(--ui);margin-top:8px">6 Tage in Folge</div></div></div>
<div class="abs card row" style="top:674px;left:16px;right:16px;padding:0 18px;height:66px;gap:14px"><span class="ico" style="color:var(--teal)">{I('pray',24)}</span><div class="grow"><div class="muted" style="font:700 12.5px var(--ui)">Gebetsanliegen</div><div style="font:700 18px var(--ui)">Für Mama: Genesung</div></div><span class="muted ico">{I('chev',20)}</span></div>
{tabbar('Heute','2')}</div>'''

# ---------- Lesen ----------
def verses(t):
    out=""
    for n in range(14,22):
        txt=V[n]; cls=""; post=""
        if n==14: txt=f'<span class="hl1" style="{"padding:1px 2px" if t=="1" else "border-radius:6px;padding:1px 3px"}">{txt}</span>'
        if n==16: cls="sel"
        if n==17: post=f' <span class="ico" style="vertical-align:-3px;color:var(--accent)">{I("note",18,1.9)}</span>'
        out+=f'<span class="v {cls}"><span class="vnum">{n}</span>{txt}{post}</span> '
    return out
def lesen(t):
    if t=='1':
        css=""
        body=f'''<div class="screen">{sb()}
<div class="abs row" style="top:47px;left:0;right:0;height:46px;padding:0 12px;border-bottom:1px solid var(--line)"><span class="ico" style="width:44px;color:var(--accent)">{I('back')}</span><div class="grow" style="text-align:center"><span style="font:500 20px var(--serif)">Johannes 3</span> <span class="muted" style="font:600 14px var(--ui)">· Luther 1912</span></div><span class="ico" style="width:44px;justify-content:center;color:var(--accent)">{I('aa',24)}</span></div>
<div class="abs" style="top:100px;left:18px;right:18px;font:400 17px/1.37 var(--serif);color:var(--ink);text-wrap:pretty">{verses('1')}</div>
<div class="abs" style="left:0;right:0;bottom:0;height:138px;background:var(--card);border-top:1px solid var(--line);padding:8px 18px 0">
<div class="row" style="justify-content:space-between;margin-bottom:0"><span class="sec">Vers 16</span><div class="dots" style="gap:12px"><span class="dot hl1" style="width:44px;height:44px;border:2px solid var(--ink)"></span><span class="dot hl2" style="width:44px;height:44px"></span><span class="dot hl3" style="width:44px;height:44px"></span><span class="dot hl4" style="width:44px;height:44px"></span><span class="dot hl5" style="width:44px;height:44px"></span></div></div>
<div class="row" style="justify-content:space-between;margin-top:4px">{''.join(f'<div style="display:flex;flex-direction:column;align-items:center;gap:2px;width:78px;color:var(--accent);font:600 13.5px var(--ui)">{I(i,26)}<span>{n}</span></div>' for n,i in [('Notiz','note'),('Lesezeichen','mark'),('Kopieren','copy'),('Teilen','share')])}</div></div></div>'''
        return body,".v.sel{background:#DCE9E1;border-bottom:2px solid var(--accent);padding:1px 2px}.vnum{margin-left:2px}.v{display:inline}.sb{color:var(--ink)}"
    body=f'''<div class="screen">{sb()}
<div class="abs row" style="top:47px;left:12px;right:12px;height:48px"><span class="ico" style="width:44px;height:44px;border-radius:22px;background:#fff;align-items:center;justify-content:center;color:var(--accent)">{I('back',22)}</span><div class="grow" style="text-align:center;font:800 18px var(--ui)">Johannes 3 <span class="muted" style="font:600 13px var(--ui)">Luther 1912</span></div><span class="ico" style="width:44px;height:44px;border-radius:22px;background:#fff;align-items:center;justify-content:center;color:var(--accent)">{I('aa',22)}</span></div>
<div class="abs" style="top:100px;left:16px;right:16px;font:500 17px/1.36 var(--ui);color:var(--ink)">{verses('2')}</div>
<div class="abs" style="left:10px;right:10px;bottom:8px;height:128px;background:#fff;border-radius:28px;box-shadow:0 -4px 30px rgba(30,40,100,.18);padding:10px 14px 0">
<div class="row" style="justify-content:space-between"><div class="dots" style="gap:12px;width:100%;justify-content:space-between"><span class="dot hl1" style="width:44px;height:44px;box-shadow:0 0 0 3px #fff,0 0 0 5px var(--accent)"></span><span class="dot hl2" style="width:44px;height:44px"></span><span class="dot hl3" style="width:44px;height:44px"></span><span class="dot hl4" style="width:44px;height:44px"></span><span class="dot hl5" style="width:44px;height:44px"></span></div></div>
<div class="row" style="justify-content:space-between;margin-top:6px;gap:8px">{''.join(f'<div style="flex:1;height:52px;border-radius:16px;background:#EEF1FB;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:3px;color:var(--accent);font:700 12px var(--ui)">{I(i,24)}<span>{n}</span></div>' for n,i in [('Notiz','note'),('Lesezeichen','mark'),('Kopieren','copy'),('Teilen','share')])}</div></div></div>'''
    return body,".v.sel{background:#C9D3F5;border-radius:6px;padding:2px 3px}.v{display:inline}"

# ---------- Leiste ----------
def leiste(t):
    chips=''.join(f'<div style="height:52px;display:flex;align-items:center;justify-content:center;{ ("background:var(--accent);color:var(--onaccent);" if n==3 else "")}border-radius:{"6px" if t=="1" else "16px"};{"" if t=="2" or n==3 else "border:1px solid var(--line);"}{"" if t=="1" or n==3 else "background:#EEF1FB;"}font:{"500 20px var(--serif)" if t=="1" else "700 18px var(--ui)"}">{n}</div>' for n in range(1,22))
    if t=='1':
        return f'''<div class="screen">{sb()}
<div class="abs row" style="top:47px;left:0;right:0;height:56px;padding:0 14px;gap:6px;border-bottom:1px solid var(--line)"><div class="row" style="height:44px;padding:0 12px;border:1px solid var(--accent);border-radius:6px;gap:6px;font:500 20px var(--serif);color:var(--accent)">Johannes 3 {I('down',18,2)}</div><div class="row" style="height:44px;padding:0 8px;font:700 14px var(--ui);color:var(--muted)">LUT1912</div><span class="grow"></span><span class="ico" style="width:44px;height:44px;align-items:center;justify-content:center;color:var(--accent)">{I('aa',24)}</span><span class="ico" style="width:44px;height:44px;align-items:center;justify-content:center;color:var(--accent)">{I('search',24)}</span></div>
<div class="abs muted" style="top:116px;left:24px;right:24px;font:400 18px/1.5 var(--serif);opacity:.55;height:48px;overflow:hidden">Es war aber ein Mensch unter den Pharisäern, mit Namen Nikodemus, ein Oberster unter den Juden.</div>
<div class="abs" style="top:176px;left:0;right:0;bottom:84px;background:var(--card);border-top:1px solid var(--line);box-shadow:0 -10px 24px rgba(30,42,39,.08);padding:16px 24px 0">
<div class="row" style="border:1px solid var(--line);border-radius:6px;height:44px"><div class="grow" style="text-align:center;height:100%;line-height:42px;font:600 15px var(--ui);color:var(--muted)">Altes Testament</div><div class="grow" style="text-align:center;height:100%;line-height:42px;background:var(--accent);color:var(--onaccent);font:700 15px var(--ui);border-radius:5px">Neues Testament</div></div>
<div class="row" style="margin-top:12px;height:52px;border-bottom:1px solid var(--line);gap:10px"><span class="grow" style="font:500 24px var(--serif)">Johannes</span><span class="muted" style="font:600 14px var(--ui)">21 Kapitel</span><span class="ico" style="color:var(--accent)">{I('down',20,2)}</span></div>
<div class="sec" style="margin:14px 0 10px">Kapitel</div>
<div style="display:grid;grid-template-columns:repeat(6,1fr);gap:8px">{chips}</div><div class="sec" style="margin:18px 0 8px">Zuletzt gelesen</div><div class="row" style="gap:8px"><span class="chip">Psalm 23</span><span class="chip">Jesaja 41</span><span class="chip">Johannes 3</span></div></div>
{tabbar('Bibel','1')}</div>'''
    return f'''<div class="screen">{sb()}
<div class="abs row" style="top:47px;left:14px;right:14px;height:56px;gap:6px"><div class="row" style="height:46px;padding:0 16px;background:var(--accent);color:#fff;border-radius:23px;gap:6px;font:800 17px var(--ui)">Johannes 3 {I('down',18,2.2)}</div><div class="chip" style="height:46px;padding:0 14px;background:#fff;color:var(--ink)">LUT1912</div><span class="grow"></span><span class="ico" style="width:46px;height:46px;border-radius:23px;background:#fff;align-items:center;justify-content:center;color:var(--accent)">{I('aa',22)}</span><span class="ico" style="width:46px;height:46px;border-radius:23px;background:#fff;align-items:center;justify-content:center;color:var(--accent)">{I('search',22)}</span></div>
<div class="abs muted" style="top:118px;left:22px;right:22px;font:500 17.5px/1.5 var(--ui);opacity:.5;height:48px;overflow:hidden">Es war aber ein Mensch unter den Pharisäern, mit Namen Nikodemus, ein Oberster unter den Juden.</div>
<div class="abs" style="top:174px;left:0;right:0;bottom:0;background:#fff;border-radius:32px 32px 0 0;box-shadow:0 -8px 30px rgba(30,40,100,.16);padding:10px 18px 0">
<div style="width:40px;height:5px;border-radius:3px;background:var(--track);margin:0 auto 14px"></div>
<div class="row" style="background:var(--bg);border-radius:16px;height:46px;padding:4px"><div class="grow" style="text-align:center;font:700 14.5px var(--ui);color:var(--muted)">Altes Testament</div><div class="grow" style="text-align:center;height:100%;display:flex;align-items:center;justify-content:center;background:#fff;border-radius:12px;box-shadow:0 1px 6px rgba(30,40,100,.15);font:800 14.5px var(--ui);color:var(--accent)">Neues Testament</div></div>
<div class="row card" style="margin-top:14px;height:60px;padding:0 18px;background:#EEF1FB;box-shadow:none;border-radius:18px"><span class="grow" style="font:800 20px var(--ui)">Johannes</span><span class="muted" style="font:600 14px var(--ui);margin-right:8px">21 Kapitel</span><span class="ico" style="color:var(--accent)">{I('down',20,2.2)}</span></div>
<div class="sec" style="margin:16px 0 10px;font-size:17px">Kapitel</div>
<div style="display:grid;grid-template-columns:repeat(6,1fr);gap:8px">{chips}</div><div class="sec" style="margin:16px 0 8px;font-size:17px">Zuletzt gelesen</div><div class="row" style="gap:8px"><span class="chip">Psalm 23</span><span class="chip">Jesaja 41</span><span class="chip">Johannes 3</span></div></div>
{tabbar('Bibel','2')}</div>'''

# ---------- Pläne ----------
def plaene(t):
    pl=[('Psalmen in 30 Tagen','5 von 30 Tagen',17),('Johannes in 21 Tagen','12 von 21 Tagen',57),('Die Bibel in einem Jahr','40 von 365 Tagen',11)]
    th=[('Trost',7,'pray'),('Hoffnung',14,'sun'),('Gebet',10,'hl'),('Anfang',21,'book'),('Jahresplan',365,'plan')]
    if t=='1':
        cards=''
        for i,(n,s,p) in enumerate(pl):
            extra=f'<div class="row" style="margin-top:6px;gap:8px"><span style="font:700 14px var(--ui);color:var(--gold)">3 Tage im Rückstand</span><span class="grow"></span><span style="font:700 14px var(--ui);color:var(--accent);border-bottom:2px solid var(--accent)">Aufholen</span></div>' if i==2 else ''
            cards+=f'<div class="card" style="padding:12px 16px 12px;margin-bottom:10px"><div class="row"><span class="grow" style="font:500 20px var(--serif);white-space:nowrap">{n}</span><span class="muted" style="font:600 13.5px var(--ui);white-space:nowrap;margin-left:8px">{s}</span></div><div class="bar" style="margin-top:9px"><i style="width:{p}%"></i></div>{extra}</div>'
        rows=''.join(f'<div class="li" style="min-height:48px;border-bottom:1px solid var(--line)"><span class="ico" style="color:var(--accent)">{I(ic_,22)}</span><span class="grow" style="font:500 20px var(--serif)">{n}</span><span class="muted" style="font:600 14px var(--ui)">{d} Tage</span><span class="muted ico">{I("chev",16)}</span></div>' for n,d,ic_ in th)
        return f'''<div class="screen">{sb()}
<div class="abs" style="top:56px;left:24px;right:24px"><h1 class="title">Pläne</h1></div>
<div class="abs" style="top:112px;left:24px;right:24px"><div class="sec" style="margin-bottom:10px">Meine Pläne</div>{cards}
<div class="sec" style="margin:16px 0 4px">Entdecken nach Themen</div><div style="border-top:1px solid var(--line)">{rows}</div></div>
{tabbar('Pläne','1')}</div>'''
    cards=''
    for i,(n,s,p) in enumerate(pl):
        extra=f'<div class="row" style="margin-top:8px"><span class="chip" style="background:#FFF0C9;color:#6B4A00;height:28px">3 Tage im Rückstand</span><span class="grow"></span><span class="chip" style="background:var(--accent);color:#fff;height:32px">Aufholen</span></div>' if i==2 else ''
        cards+=f'<div class="card" style="padding:12px 18px 14px;margin-bottom:10px"><div class="row"><span class="grow" style="font:800 18px var(--ui)">{n}</span></div><div class="muted" style="font:600 13.5px var(--ui);margin:1px 0 8px">{s}</div><div class="bar"><i style="width:{p}%"></i></div>{extra}</div>'
    tiles=''.join(f'<div class="card" style="height:{ "74px" if i<4 else "70px"};padding:12px 16px;{"grid-column:span 2;" if i==4 else ""}display:flex;flex-direction:column;justify-content:center"><div class="row" style="gap:8px;color:var(--teal)">{I(ic_,20)}<span class="muted" style="font:700 13px var(--ui)">{d} Tage</span></div><div style="font:800 18px var(--ui);margin-top:4px">{n}</div></div>' for i,(n,d,ic_) in enumerate(th))
    return f'''<div class="screen">{sb()}
<div class="abs" style="top:56px;left:20px;right:20px"><h1 class="title">Pläne</h1></div>
<div class="abs" style="top:106px;left:16px;right:16px"><div class="sec" style="margin:0 4px 8px;font-size:18px">Meine Pläne</div>{cards}
<div class="sec" style="margin:14px 4px 8px;font-size:18px">Entdecken</div><div style="display:grid;grid-template-columns:1fr 1fr;gap:10px">{tiles}</div></div>
{tabbar('Pläne','2')}</div>'''

# ---------- Geschafft ----------
def geschafft(t):
    days=['Mo','Di','Mi','Do','Fr','Sa','So']
    wk=''.join(f'<div style="text-align:center"><div class="dot{" on" if i>0 else ""}" style="margin:0 auto 6px;width:{ "38px" if t=="1" else "40px"};height:{ "38px" if t=="1" else "40px"}">{I("check",18,2.4) if i>0 else ""}</div><span class="muted" style="font:700 13px var(--ui)">{d}</span></div>' for i,d in enumerate(days))
    if t=='1':
        return f'''<div class="screen">{sb()}
<div class="abs" style="top:56px;left:24px;right:24px;text-align:center"><div class="eyebrow">Psalmen in 30 Tagen</div></div>
<div class="abs" style="top:92px;left:0;right:0;text-align:center"><svg width="190" height="190" viewBox="0 0 190 190" style="display:block;margin:0 auto"><circle cx="95" cy="95" r="82" fill="none" stroke="var(--track)" stroke-width="9"/><circle cx="95" cy="95" r="82" fill="none" stroke="var(--accent)" stroke-width="9" stroke-linecap="round" stroke-dasharray="{515*5/30:.1f} 515" transform="rotate(-90 95 95)"/><text x="95" y="108" text-anchor="middle" font-family="Newsreader,Georgia,serif" font-size="58" fill="#1D2A27">5</text><text x="95" y="134" text-anchor="middle" font-family="Source Sans 3,sans-serif" font-size="16" font-weight="600" fill="#59645F">von 30</text></svg>
<h1 style="font:500 32px/1.15 var(--serif);margin-top:14px">Tag 5 von 30 geschafft</h1><p class="muted" style="margin-top:4px">Psalm 23–25 gelesen</p></div>
<div class="abs card" style="top:396px;left:24px;right:24px;padding:14px 16px"><div class="row" style="gap:10px;margin-bottom:12px"><span style="color:var(--gold)" class="ico">{I('flame',24)}</span><span style="font:500 21px var(--serif)">6 Tage in Folge</span></div><div class="row" style="justify-content:space-between">{wk}</div></div>
<div class="abs" style="top:556px;left:24px;right:24px"><div class="li" style="border-top:1px solid var(--line)"><span class="ico" style="color:var(--accent)">{I('book',22)}</span><div class="grow"><div class="k">Morgen</div><div style="font:500 20px var(--serif)">Psalm 26–28</div></div></div>
<div class="li"><span class="ico" style="color:var(--accent)">{I('bell',22)}</span><div class="grow" style="font:500 20px var(--serif)">Erinnerung</div><span class="muted" style="font:600 16px var(--ui)">täglich 7:00</span></div></div>
<div class="abs" style="left:24px;right:24px;bottom:36px"><div class="btn" style="height:54px">Fertig</div></div></div>'''
    return f'''<div class="screen">{sb()}
<div class="abs" style="top:54px;left:16px;right:16px;height:292px;border-radius:32px;background:linear-gradient(150deg,#2B3A8F,#4636A0);color:#fff;padding:24px 24px 0;text-align:center">
<div style="width:56px;height:56px;border-radius:50%;background:#7FE0D8;color:#0C2E57;margin:0 auto;display:flex;align-items:center;justify-content:center">{I('check',30,2.8)}</div>
<h1 style="font:800 29px/1.15 var(--ui);margin-top:14px;letter-spacing:-.02em">Tag 5 von 30 geschafft</h1><p style="opacity:.85;margin:4px 0 20px;font-weight:500">Psalmen in 30 Tagen · Psalm 23–25</p>
<div style="height:12px;border-radius:6px;background:rgba(255,255,255,.22);overflow:hidden"><i style="display:block;width:17%;height:100%;background:#7FE0D8;border-radius:6px"></i></div><div class="row" style="justify-content:space-between;margin-top:8px;font:700 13.5px var(--ui);opacity:.9"><span>5 Tage</span><span>noch 25</span></div></div>
<div class="abs card" style="top:364px;left:16px;right:16px;padding:16px 18px"><div class="row" style="gap:10px;margin-bottom:12px;color:var(--teal)">{I('flame',24)}<span style="font:800 19px var(--ui);color:var(--ink)">6 Tage in Folge</span></div><div class="row" style="justify-content:space-between">{wk}</div></div>
<div class="abs row" style="top:534px;left:16px;right:16px;gap:10px"><div class="card grow" style="padding:12px 16px;height:80px"><div class="muted" style="font:700 12.5px var(--ui)">Morgen</div><div style="font:800 18px var(--ui);margin-top:4px">Psalm 26–28</div></div><div class="card grow" style="padding:12px 16px;height:80px"><div class="row muted" style="gap:6px;font:700 12.5px var(--ui)">{I('bell',16)}Erinnerung</div><div style="font:800 18px var(--ui);margin-top:4px">täglich 7:00</div></div></div>
<div class="abs" style="left:16px;right:16px;bottom:40px"><div class="btn" style="height:56px;border-radius:28px">Fertig</div></div></div>'''

# ---------- Profil ----------
def profil(t):
    lists=[('Markierungen',48,'hl'),('Notizen',12,'note'),('Lesezeichen',9,'mark'),('Gebete',4,'pray')]
    sets=[('Übersetzung','Luther 1912','globe'),('Schrift und Größe','Mittel','type'),('Erinnerung','täglich 7:00','bell'),('Nachtmodus','aus','moon')]
    acct=[('Abo verwalten oder kündigen','card'),('Über die Texte (gemeinfrei)','doc')]
    if t=='1':
        def row(n,v,i,last=False): return f'<div class="li" style="min-height:44px"><span class="ico" style="color:var(--accent)">{I(i,22)}</span><span class="grow" style="font:500 19px var(--serif)">{n}</span><span class="muted" style="font:600 15px var(--ui)">{v}</span><span class="muted ico">{I("chev",16)}</span></div>'
        stats=''.join(f'<div style="flex:1;text-align:center"><div style="font:500 32px var(--serif)">{v}</div><div class="muted" style="font:600 13px var(--ui)">{k}</div></div>' for k,v in [('Markierungen',48),('Notizen',12),('Lesezeichen',9)])
        return f'''<div class="screen">{sb()}
<div class="abs" style="top:56px;left:24px;right:24px"><h1 class="title">Ich</h1></div>
<div class="abs row card" style="top:106px;left:24px;right:24px;padding:12px 0;height:76px">{stats}</div>
<div class="abs" style="top:198px;left:24px;right:24px"><div class="sec" style="margin-bottom:0">Meine Sammlung</div>{''.join(row(n,v,i) for n,v,i in lists)}
<div class="sec" style="margin:12px 0 0">Einstellungen</div>{''.join(row(n,v,i) for n,v,i in sets)}
<div class="sec" style="margin:12px 0 0">Abo und Texte</div>{''.join(row(n,'',i) for n,i in acct)}
<div class="row" style="gap:8px;margin-top:10px;color:var(--muted);font:600 14px var(--ui)">{I('lock',16)}Alles bleibt auf diesem iPhone.</div></div>
{tabbar('Ich','2'.replace('2','1'))}</div>'''
    def row(n,v,i): return f'<div class="li" style="min-height:44px"><span class="ico" style="width:32px;height:32px;border-radius:10px;background:#E4E8FA;color:var(--accent);align-items:center;justify-content:center">{I(i,18)}</span><span class="grow" style="font:700 16.5px var(--ui)">{n}</span><span class="muted" style="font:600 14.5px var(--ui)">{v}</span><span class="muted ico">{I("chev",16)}</span></div>'
    def grp(rows): return '<div class="card" style="padding:2px 16px;margin-bottom:10px">'+''.join(rows)+'</div>'
    stats=''.join(f'<div style="flex:1;text-align:center"><div style="font:800 28px var(--ui)">{v}</div><div style="font:600 12.5px var(--ui);opacity:.85">{k}</div></div>' for k,v in [('Markierungen',48),('Notizen',12),('Lesezeichen',9)])
    return f'''<div class="screen">{sb()}
<div class="abs" style="top:54px;left:16px;right:16px;height:112px;border-radius:28px;background:linear-gradient(150deg,#2B3A8F,#4636A0);color:#fff;padding:14px 8px 0"><div style="font:800 24px var(--ui);padding-left:14px;margin-bottom:10px">Ich</div><div class="row">{stats}</div></div>
<div class="abs" style="top:176px;left:16px;right:16px">{grp([row(n,v,i) for n,v,i in lists])}{grp([row(n,v,i) for n,v,i in sets])}{grp([row(n,'',i) for n,i in acct])}
<div class="row" style="gap:8px;justify-content:center;color:var(--muted);font:600 14px var(--ui)">{I('lock',16)}Alles bleibt auf diesem iPhone.</div></div>
{tabbar('Ich','2')}</div>'''

SCREENS=dict(Start=start,Lesen=lesen,Leiste=leiste,Plaene=plaene,Geschafft=geschafft,Profil=profil)
for t in '12':
    for name,f in SCREENS.items():
        r=f(t); extra=""
        if isinstance(r,tuple): r,extra=r
        page(name,t,r,extra_css=extra)
    # Gesamtbild
    parts=[]; ex=""
    for n,lab in [('Start','Heute'),('Lesen','Bibel lesen'),('Plaene','Pläne')]:
        r=SCREENS[n](t)
        if isinstance(r,tuple): r,e=r; ex+=e
        parts.append(f'<div class="col"><div class="shot">{r}</div><div class="lab">{lab}</div></div>')
    bg="#E9E2D0" if t=='1' else "#DDE3F3"
    labf="600 15px 'Source Sans 3',sans-serif" if t=='1' else "700 15px 'Plus Jakarta Sans',sans-serif"
    g=f'''<div class="root"><div class="cols">{''.join(parts)}</div></div>'''
    gcss=f".root{{width:1170px;height:844px;overflow:hidden;position:relative;background:{bg}}}.cols{{display:flex;gap:42px;padding:40px 55px 0}}.col{{width:312px}}.shot{{width:312px;height:675px;overflow:hidden;border-radius:34px;box-shadow:0 14px 40px rgba(20,30,50,.25);position:relative}}.shot .screen{{transform:scale(.8);transform-origin:0 0}}.lab{{text-align:center;margin-top:18px;font:{labf};color:#2a2f40;letter-spacing:.02em}}"
    page("Gesamtbild",t,g,extra_css=ex+gcss)
