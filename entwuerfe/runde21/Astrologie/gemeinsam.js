const W=innerWidth,H=innerHeight,se=H<700
const ic=(d,w=24)=>`<svg width=${w} height=${w} viewBox="0 0 24 24" fill=none stroke=currentColor stroke-width=2 stroke-linecap=round stroke-linejoin=round style="flex:none">${d}</svg>`
const pf=ic('<path d="M9 5l7 7-7 7"/>',18),kam=ic('<path d="M4 7.500h3.500L9 5h6l1.500 2.500H20a1.500 1.500 0 0 1 1.500 1.500v9a1.500 1.500 0 0 1-1.500 1.500H4A1.500 1.500 0 0 1 2.500 18V9A1.500 1.500 0 0 1 4 7.500z"/><circle cx=12 cy=13.200 r=3.600 />',22)
const sb=d=>se?`<img class="sb ${d?'d':''}" src=sb-se.png style="width:375px"><div class=uhr style="background:${d?'#1B2350':'#fff'};color:${d?'#fff':'#111318'}">19:14</div>`:`<img src=sb-${d?'dunkel':'hell'}.png style="position:absolute;z-index:9;top:0;left:0;width:420px">`
const dots=[...Array(8)].map((_,i)=>`<circle cx=${12+9*Math.cos(i*Math.PI/4)} cy=${12+9*Math.sin(i*Math.PI/4)} r=1.200 fill=currentColor />`).join('')
const tab='<div class=tab>'+[['Heute','<path d="M2 18h20M4 18a8 8 0 0 1 16 0M12 18L8.500 11.500"/>'],['Horoskop','<circle cx=12 cy=12 r=9 /><path d="M3 12h18M12 12l5-7.500"/>'],['Tagebuch',dots+'<circle cx=12 cy=12 r=1.300 />'],['Himmel','<circle cx=9 cy=10 r=4 /><path d="M2 19h20M18 7v.01M19 13v.01"/>'],['Profil','<circle cx=12 cy=8 r=4 /><path d="M4.500 20c1-7 14-7 15 0"/>']].map(([n,d],i)=>`<div class="${i?'':'an'}">${ic(d,se?21:25)}${n}</div>`).join('')+'</div>'
const home=se?'':'<div style="position:absolute;bottom:8px;left:50%;margin-left:-70px;width:140px;height:5px;border-radius:3px;background:#111318"></div>'
// Mond wie MoonDisc.swift: echtes Bild, 97 % beleuchtet, geneigt wie am Himmel über Wien
function mond(x,y,r){const k=.97,p=[];for(let i=0;i<=40;i++){const a=-Math.PI/2+Math.PI*i/40;p.push([(1-2*k)*Math.cos(a)*r,Math.sin(a)*r])}for(let i=0;i<=40;i++){const a=Math.PI/2+Math.PI*i/40;p.push([1.3*Math.cos(a)*r,1.3*Math.sin(a)*r])}
 return `<g transform="translate(${x} ${y}) rotate(-38)"><clipPath id=mc><circle r=${r} /></clipPath><filter id=mf><feGaussianBlur stdDeviation=${r*.036} /></filter><g clip-path=url(#mc)><image href=mondscheibe.png x=${-r} y=${-r} width=${2*r} height=${2*r} /><path d="M${p.map(q=>q.join(' ')).join('L')}Z" fill=#12193E fill-opacity=.93 filter=url(#mf) /></g></g>`}
const satz='Bring heute etwas zu Ende, das fast fertig ist.',datum='Dienstag, 22. Dezember'
const knopf=`<div class=k>Tag eintragen</div>`
const tipps=`<div class=r><div class=b>Eher tun</div><div>Einen Plan festmachen</div></div><div class=r><div class=b>Eher lassen</div><div>Alles allein stemmen wollen</div></div>`
const hinweis='Aspekta dient der Unterhaltung und Selbstbeobachtung. Astrologie ist keine Wissenschaft und ersetzt keine Beratung.'
