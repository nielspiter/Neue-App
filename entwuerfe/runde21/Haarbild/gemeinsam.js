const SE=innerHeight<700,gleich=location.search.includes('gleich')
const ic=(d,w=25)=>`<svg width=${w} height=${w} viewBox="0 0 24 24">${d}</svg>`
const ecken='<div class=e><i></i><i></i><i></i><i></i></div>'
// Ausschnitt aus dem unveränderten Foto (880 x 1173): x, y, Breite in Fotopunkten
const foto=(n,x,y,b,w,inn='')=>`<div class=f style="background-image:url(${n}.jpg);background-size:${w*880/b}px auto;background-position:${-x*w/b}px ${-y*w/b}px">${inn}</div>`
const sb=`<img class=sb src=sb-${SE?'se':'air'}.png style="width:${SE?375:368}px">`
const unten=`<div class=unten><div class=k>Fotos vergleichen</div><div class=tab><div class=an>${ic('<path fill="currentColor" d="M3 11.500L12 4l9 7.500h-2.500V20h-4.500v-5h-4v5H5.500v-8.500z"/>')}Heute</div><div>${ic('<rect x=4 y=4 width=16 height=16 rx=2 /><path d="M12 4v16"/>')}Vergleich</div><div>${ic('<circle cx=12 cy=12 r=9 /><circle cx=12 cy=10 r=2.800 /><path d="M6.500 18.500c2-4 9-4 11 0"/>')}Ich</div></div></div>${SE?'':'<div style="position:absolute;bottom:8px;left:140px;width:140px;height:5px;border-radius:3px;background:#17181C"></div>'}`
const rat=`<div class="r rat"><h2>Ursache in einer Hautarztpraxis klären lassen</h2><p>Bei plötzlichem oder starkem Ausfall, Rötung oder Schmerzen bald.</p><p class=zwei><b>Behandlung nicht wegen dieser Fotos beenden.</b> Frag vorher in der Praxis nach.</p></div>`
const pf=ic('<path d="M9 5l7 7-7 7"/>',13)
const zonen=`<div class="r zonen"><div><img src=demo-oberkopf.jpg><span><b>Oberkopf ${pf}</b><small>kein Unterschied</small></span></div><div><img src=demo-wirbel.jpg><span><b>Wirbel ${pf}</b><small>kein Unterschied</small></span></div></div>`
const hinweis='Schätzungen aus Fotos, keine ärztliche Beratung.'
const tage=(a,b)=>`<div class=tage><span>${a}</span><span>${b}, neu</span></div>`
const W=(innerWidth-4)/2
