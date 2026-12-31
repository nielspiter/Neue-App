from PIL import Image,ImageFilter,ImageChops,ImageDraw
import numpy as np, re
im=Image.open('bild/dish-chicken-avocado.jpg').convert('RGB');a=np.asarray(im).astype(float)
sat=a.max(2)-a.min(2); m=Image.fromarray(((sat>42)|(a.max(2)<120)).astype('uint8')*255)
for f in (ImageFilter.MedianFilter(5),ImageFilter.MaxFilter(9),ImageFilter.MinFilter(9)): m=m.filter(f)
c=Image.new('L',(900,900),0);ImageDraw.Draw(c).ellipse((24,24,876,876),fill=255)
m=ImageChops.multiply(m,c).filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(1.6))
P=Image.open('bild/plate-empty.jpg').convert('RGB')
for n,s in (('wenig',.52),('normal',.70),('gross',.87)):
    k=int(900*s);o=(900-k)//2;mm=m.resize((k,k),3);f=im.resize((k,k),3);q=P.copy()
    sh=Image.new('L',(900,900),0);sh.paste(mm,(o+3,o+9));sh=sh.filter(ImageFilter.GaussianBlur(9)).point(lambda v:int(v*.32))
    q.paste((40,46,66),(0,0),sh);q.paste(f,(o,o),mm);q.save(f'bild/portion-{n}.jpg',quality=93)
src=open('/tmp/ez/entwuerfe7/Menuewahl/start.html').read()
tab=re.search(r'<div class=tab>.*?</svg><span>Ich</span></div></div>',src,re.S).group(0)
cam='<svg width=24 height=24 viewBox="0 0 24 24" fill=none stroke=currentColor stroke-width=1.9 stroke-linejoin=round><path d="M5 7h2.6l1.5-2.6h5.8L16.400 7H19a2.500 2.500 0 0 1 2.500 2.500v7.500A2.500 2.500 0 0 1 19 19.500H5A2.500 2.500 0 0 1 2.500 17V9.500A2.500 2.500 0 0 1 5 7z"/><circle cx=12 cy=13 r=3.700 /></svg>'
warn='<svg width=22 height=20 viewBox="0 0 24 22" fill=none stroke=currentColor stroke-width=2 stroke-linecap=round stroke-linejoin=round><path d="M10.300 2.500a2 2 0 0 1 3.400 0l8 14a2 2 0 0 1-1.700 3H4a2 2 0 0 1-1.700-3zM12 8v5M12 16v.1"/></svg>'
chev='<svg width=9 height=15 viewBox="0 0 9 15" fill=none stroke=#626875 stroke-width=2 stroke-linecap=round stroke-linejoin=round><path d="M1.500 1.500l6 6-6 6"/></svg>'
hak='<svg class=hak viewBox="0 0 26 26"><circle cx=13 cy=13 r=12 fill=#14151A stroke=#fff stroke-width=2 /><path d="M8 13.500l3.500 3.500L18 9.500" fill=none stroke=#fff stroke-width=2.300 stroke-linecap=round stroke-linejoin=round /></svg>'
css='''*{box-sizing:border-box;margin:0}body{font:17px/22px Inter;letter-spacing:-.012em;color:#14151A;background:#fff;width:100vw;height:100vh;overflow:hidden;position:relative}
.sb{position:absolute;top:0;right:0;width:368px;z-index:9;mix-blend-mode:multiply}.k{padding:66px 24px 0}h1{font:600 34px/39px "Inter Display";letter-spacing:-.018em}
.v{display:flex;gap:12px;align-items:center;justify-content:space-between;font-weight:600;min-height:44px;margin-top:4px}.w{display:flex;gap:9px;align-items:center;font-weight:600;letter-spacing:-.018em}.w svg{flex:none}
.t{position:absolute;left:0;right:0;top:var(--o);height:var(--h);overflow:hidden;background:linear-gradient(135deg,#0000,#0000000d),url(bild/cloth-light.png) 66px 0/144px #F4F5F8}
.p{position:absolute;border-radius:50%;transform:translate(-50%,-50%);background-size:cover;box-shadow:0 2px 4px #282e6640,0 8px 20px #282e4638}.g{position:absolute;transform:translate(-50%,-50%);filter:drop-shadow(0 4px 5px #282e4640)}
.r{position:absolute;border-radius:50%;border:3px solid #14151A;transform:translate(-50%,-50%)}.hak{position:absolute;width:28px;transform:translate(-50%,-50%)}.l{position:absolute;transform:translate(-50%,-50%);white-space:nowrap;font-weight:600}
.u{position:absolute;left:24px;right:24px;top:calc(var(--o) + var(--h) + var(--l))}.b{height:56px;border-radius:28px;background:#14151A;color:#fff;font-weight:600;display:flex;gap:11px;align-items:center;justify-content:center}
.z{height:49px;display:flex;align-items:center;justify-content:space-between}.air+.air{border-top:1px solid #E6E8EC}.se{display:none}
.tab{position:absolute;left:0;right:0;bottom:0;height:86px;display:flex;padding:8px 4px 0;font-size:13px;line-height:16px;font-weight:500;color:#5F636E;border-top:1px solid #E6E8EC;background:#fff}.tab>div{flex:1;display:flex;flex-direction:column;align-items:center;gap:3px}.tab .on{color:#14151A;font-weight:600}
.home{position:absolute;bottom:8px;left:50%;width:140px;height:5px;margin-left:-70px;border-radius:3px;background:#14151A}
.sch{position:absolute;font-size:13px;line-height:16px;color:#4A4F5B;background:#F8F9FB;border-radius:6px;padding:2px 7px}
@media(max-height:700px){.sb{width:375px}.k{padding:25px 24px 0}h1{font-size:28px;line-height:32px}.v{margin-top:0;font-size:16px;line-height:20px}.w{font-size:15px;line-height:20px}.b{height:50px}.z{height:46px}.air,.home{display:none}.se{display:flex}.tab{height:58px;padding-top:6px}}'''
def seite(name,h1,v,szene,extra):
    open(name+'.html','w').write(f'''<!doctype html><html lang=de><meta charset=utf-8><title>Menüwahl, Am Tisch {name}</title><style>{css}{extra}</style><body><img class=sb id=sb>
<div class=k><h1>{h1}</h1><div class=v><span>{v}</span><span>Ändern</span></div><div class=w>{warn}Bei Allergien immer das Personal fragen.</div></div>
<div class=t id=t></div><div class=u><div class=b>{cam}Speisekarte fotografieren</div><div class="z air"><span>Karte als PDF öffnen</span>{chev}</div><div class="z air"><span>Noch 2 Speisekarten gratis</span>{chev}</div><div class="z se"><span>Karte als PDF</span><span>Noch 2 gratis</span></div></div>{tab}<div class=home></div>
<script>const se=innerHeight<700,W=innerWidth,H=document.getElementById('t').offsetHeight;sb.src=se?'sb-se.png':'sb-air.png';const hak=`{hak}`;
const p=(x,y,d,b)=>`<div class=p style="left:${{x}}px;top:${{y}}px;width:${{d}}px;height:${{d}}px;background-image:url(bild/${{b}}.jpg)"></div>`,
r=(x,y,d)=>`<div class=r style="left:${{x}}px;top:${{y}}px;width:${{d}}px;height:${{d}}px"></div>`+hak.replace('class=hak',`class=hak style="left:${{x+d*.354}}px;top:${{y-d*.354}}px"`),
g=(x,y,h,b)=>`<img class=g src=bild/cutlery-${{b}}.png style="left:${{x}}px;top:${{y}}px;height:${{h}}px">`,l=(x,y,s,c='')=>`<div class=l style="left:${{x}}px;top:${{y}}px;${{c}}">${{s}}</div>`;
{szene}</script></body></html>''')
seite('a','Normaler Hunger,<br>leichter essen','Ohne Nüsse, lieber ohne Pilze','''const x=W/2,y=H/2,[A,B,C]=se?[290,202,114]:[320,228,136];
t.innerHTML=g(x-A/2-(se?22:25),y,A*.7,'fork')+g(x+A/2+(se?22:25),y,A*.7,'knife')+p(x,y,A,'plate-empty')+p(x,y,B,'plate-empty')+p(x,y,C,'plate-empty')+r(x,y,B+3)+l(x,y,'Wenig')+l(x,y+(B+C)/4,'Normal')+l(x,y+(A+B)/4-2,'Großer Hunger',se?'font-size:16px':'')''',':root{--o:242px;--h:372px;--l:18px}@media(max-height:700px){:root{--o:164px;--h:316px;--l:12px}}')
seite('b','Eine normale<br>Portion, bitte','Leichter essen, ohne Nüsse,<br>lieber ohne Pilze','''const x=W/2,D=se?176:230,d=se?58:74,y=D/2+(se?8:14),y2=H-(se?58:69);
t.innerHTML=g(x-D/2-(se?28:34),y,D*.86,'fork')+g(x+D/2+(se?26:32),y,D*.86,'knife')+p(x,y,D,'portion-normal')+l(x,D+(se?24:34),'Beispielbild','font:500 13px Inter;color:#4A4F5B;background:#F8F9FB;border-radius:6px;padding:2px 7px')+['wenig','normal','gross'].map((n,i)=>{const X=x+(i-1)*(se?112:126);return p(X,y2,d,'portion-'+n)+(i==1?r(X,y2,d+9):'')+l(X,H-(se?13:15),['Wenig','Normal','Großer Hunger'][i],'font-size:'+(se?15:16)+'px;background:#F8F9FB;border-radius:6px;padding:0 5px')}).join('')''','.v{min-height:48px}.w{margin-top:5px}:root{--o:250px;--h:390px;--l:14px}@media(max-height:700px){.v{min-height:42px}.w{margin-top:3px}:root{--o:168px;--h:322px;--l:10px}}')
