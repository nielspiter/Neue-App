const se=innerHeight<700,W=innerWidth,H=innerHeight
// Foto ganz und unbeschnitten: Air randlos, SE buendig rechts, damit es unter 667 Punkten gross bleibt
const P=se?{x:75,y:20,w:300,h:400}:{x:0,y:0,w:420,h:560}
const back=`<div class="k ${se?'h':''}" style="left:${se?15:16}px;top:${se?32:70}px"><svg width=12 height=20 viewBox="0 0 12 20"><path d="M10 2L2 10l8 8"/></svg></div>`
const bar=se?`<img class=sb src=sb-se.png style="width:375px">`:`<svg class=sb width=420 height=62 viewBox="0 0 420 62" fill="#fff"><rect x=147.500 y=20 width=125 height=37 rx=18.500 fill="#000"/><text x=59 y=45 font-family=Inter font-weight=600 font-size=17.500>9:41</text><g opacity=.5><circle cx=300 cy=43 r=2 /><circle cx=306 cy=43 r=2 /><circle cx=312 cy=43 r=2 /><circle cx=318 cy=43 r=2 /></g><g fill=none stroke="#fff" stroke-width=2.800><path d="M328.500 36.500a12.500 12.500 0 0 1 17 0M331.800 40.300a7.600 7.600 0 0 1 10.400 0"/></g><path d="M337 45.500l-2.800-2.700a4 4 0 0 1 5.600 0z"/><rect x=355 y=32 width=26 height=13 rx=4 fill="#34C759" stroke="#ffffff88"/><path d="M382.500 36.500v4a2 2 0 0 0 0-4"/><path d="M369.500 33l-5 6.300h3.500l-1 4.700 5-6.300h-3.500z"/></svg>`
const home=se?'':'<div class=hi></div>'
const rnd=se?'border-radius:0 0 0 20px;':''
const foto=(inn)=>`<div class=p style="left:${P.x}px;top:${P.y}px;width:${P.w}px;height:${P.h}px;${rnd}">${inn}${se?'':'<div class=uv></div>'}</div>`
const Y=f=>f*P.h, L=.2935,R=.2625,G=.2655 // Horizont links/rechts im Original, im Vorschlag
const fuss=(k)=>`<div class=c style="bottom:${se?8:30}px"><div class=b>${k}</div><div class=l style="margin-top:4px">Selbst einstellen</div></div>`
const text=(h,m)=>`<div class=c style="top:${P.y+P.h+(se?16:32)}px"><h1 style="${se?'font-size:27px;line-height:32px':''}">${h}</h1><div class=m style="${se?'margin-top:4px':''}">${m}</div></div>`
