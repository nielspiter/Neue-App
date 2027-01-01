const SE=innerHeight<700,W=innerWidth
const kam='<svg width=22 height=19 viewBox="0 0 22 19" fill=none stroke=currentColor stroke-width=1.7><path d="M7 3.2 8.2 1.2h5.6L15 3.2h3.4A2.4 2.4 0 0 1 20.9 5.6v9.6a2.4 2.4 0 0 1-2.4 2.4H3.5a2.4 2.4 0 0 1-2.4-2.4V5.6a2.4 2.4 0 0 1 2.4-2.4z"/><circle cx=11 cy=10 r=4 /></svg>'
// Lippenmitte aus LipLine.swift, damit alle Muender auf gleicher Hoehe liegen. Fotos unveraendert, nur Ausschnitt.
const mitte={'beispiel-1':.5595,'beispiel-2':.5625,'beispiel-4':.5395,'demo-scan':.55}
const H=W*820/1400
const foto=(n,h,t,u='')=>{const y=Math.min(0,Math.max(h-H,h/2-H*mitte[n]));return `<div class=foto style="height:${h}px;background-image:url(${n}.jpg);background-size:${W}px ${H}px;background-position:0 ${y}px"><span class=tag>${t}${u?`<small>${u}</small>`:''}</span></div>`}
const farbe=i=>{const q=i/15;return `rgb(${250-41*q},${247-69*q},${237-107*q})`}
const zeige=(kopf,sub,html,hin,knopf='Foto 4 machen',leise)=>{const d=SE?'se':'air';document.body.innerHTML=`<img class=sb src=leiste-${d}.png><main><div class=kopf><h1>${kopf}</h1><p>${sub}</p></div>${html}</main><div class=bot><p class=hin>${hin}</p><div class="k ${leise?'leise':''}">${kam}${knopf}</div></div><div class=tb><img src=menue-${d}.png><div><span>Heute</span><span>Verlauf</span><span>Tagebuch</span><span>Ich</span></div></div>`}
const HIN='Schätzung aus Handyfotos, kein Messgerät. Ersetzt keine Zahnärztin und keinen Zahnarzt.'
