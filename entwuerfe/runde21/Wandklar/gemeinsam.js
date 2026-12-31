const W=innerWidth,H=innerHeight,se=H<700
const ic=(d,w=24)=>`<svg class=i width=${w} height=${w} viewBox="0 0 24 24"><path d="${d}"/></svg>`
const pf=ic('M9 5l7 7-7 7',17)
const sb=`<img class=sb src=sb-${se?'se':'air'}.png style="width:${se?375:368}px">`
const tab=`<div class=tab style="height:${se?56:82}px">`+[['Prüfen','M4 8V6a2 2 0 0 1 2-2h2M16 4h2a2 2 0 0 1 2 2v2M20 16v2a2 2 0 0 1-2 2h-2M8 20H6a2 2 0 0 1-2-2v-2M12 9.500a2.500 2.500 0 1 0 0 5 2.500 2.500 0 0 0 0-5'],['Verlauf','M4 5v4h4M4.500 9a8 8 0 1 1-.5 4M12 8v4.500l3 1.500'],['Neue Stelle','M12 3.500a8.500 8.500 0 1 0 0 17 8.500 8.500 0 0 0 0-17M12 8v8M8 12h8'],['Lüften','M3 9h11a2.500 2.500 0 1 0-2.500-2.500M3 13h15a2.500 2.500 0 1 1-2.500 2.500M3 17h8a2 2 0 1 1-2 2'],['Profil','M12 3.500a8.500 8.500 0 1 0 0 17 8.500 8.500 0 0 0 0-17M12 7.500a2.700 2.700 0 1 0 0 5.400 2.700 2.700 0 0 0 0-5.400M6.500 18c1.500-4 9.500-4 11 0']].map(([n,d],i)=>`<div class="${i?'':'an'}" style="${se?'padding-top:6px':''}">${ic(d,se?23:26)}${n}</div>`).join('')+'</div>'
const home=se?'':'<div style="position:absolute;bottom:8px;left:50%;margin-left:-70px;width:140px;height:5px;border-radius:3px;background:#0F1217"></div>'
// weiche geschlossene Linie durch die Umrisspunkte der App (DemoOutline)
function weg(p,X,Y){const q=p.map(([x,y])=>[X(x),Y(y)]),n=q.length,g=i=>q[(i+n)%n],f=v=>v.map(t=>t.toFixed(1)).join(' ');let d='M'+f(q[0]);for(let i=0;i<n;i++){const a=g(i-1),b=g(i),c=g(i+1),e=g(i+2);d+='C'+f([b[0]+(c[0]-a[0])/6,b[1]+(c[1]-a[1])/6])+' '+f([c[0]-(e[0]-b[0])/6,c[1]-(e[1]-b[1])/6])+' '+f(c)}return d+'Z'}
// Foto 1024x1536, s = Punkte je Bildpunkt, ox/oy = Lage der linken oberen Ecke
const neu=d=>`<path d="${d}" fill=none stroke=#fff stroke-width=7 /><path d="${d}" fill=none stroke=#0EA5E9 stroke-width=4.500 />`
const alt=d=>`<path d="${d}" fill=none stroke=#fff stroke-width=5 /><path d="${d}" fill=none stroke=#0284C7 stroke-width=3 stroke-dasharray="8 5" />`
const lage=(s,ox,oy)=>[x=>ox+x*1024*s,y=>oy+y*1536*s]
const box=`<div class=box style="${se?'padding:11px 14px':''}"><p class=b>Nicht selbst entfernen,${se?'<br>':' '}Fachfirma holen.</p><p style="text-wrap:balance">Bei dir wohnen empfindliche Menschen: Nutzt den Raum möglichst wenig.</p></div>`
