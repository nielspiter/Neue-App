const se=innerHeight<700,W=innerWidth
const kam='<svg width=22 height=19 viewBox="0 0 22 19" fill=none stroke=currentColor stroke-width=1.7><path d="M7 3.2 8.2 1.2h5.6L15 3.2h3.4A2.4 2.4 0 0 1 20.9 5.6v9.6a2.4 2.4 0 0 1-2.4 2.4H3.5a2.4 2.4 0 0 1-2.4-2.4V5.6a2.4 2.4 0 0 1 2.4-2.4z"/><circle cx=11 cy=10 r=4 /></svg>'
// z = Vergrößerung: Der Ausschnitt rückt vom linken Rand her, das Blatt bleibt sichtbar
const foto=(b,h,t,y=.56,z=1,stil='')=>{const w=W*z,H=w*820/1400,x=-(w-W)*.45;return `<div class=foto style="height:${h}px"><div style="position:absolute;inset:0;background:url(${b}) ${x}px ${Math.min(0,Math.max(h-H,h/2-H*y))}px/${w}px ${H}px no-repeat;${stil}"></div>${t?`<span class=tag>${t}</span>`:''}</div>`}
const farbe=i=>{const q=i/15;return `rgb(${250-41*q},${247-69*q},${237-107*q})`}
const zeige=(html)=>{const d=se?'se':'air';document.body.innerHTML=`<img class=sb src=leiste-${d}.png><main>${html}</main><div class=bot><p class=hin>Schätzung aus Handyfotos, kein Messgerät. Ersetzt keine Zahnärztin und keinen Zahnarzt.</p><div class=k>${kam}Foto machen</div></div><img class=tb src=menue-${d}.png>`}
