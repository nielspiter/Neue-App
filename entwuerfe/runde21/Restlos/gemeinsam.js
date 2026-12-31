const W=innerWidth,se=innerHeight<700;if(se)document.body.className='se';
const B={rice:[.12,.27,.88,.9],greens:[.158,.215,.882,.868],tomato:[.13,.145,.853,.85],feta:[.069,.249,.931,.889],zucchini:[.128,.207,.9,.792],egg:[.128,.198,.868,.87]};
let H='';const add=s=>H+=s;
// Zeichnung mit Hoehe h, Mitte cx, Fuss auf y
const food=(n,cx,y,h)=>{const[a,b,c,d]=B[n],s=h/(d-b),w=(c-a)*s;add(`<div class=f style="left:${cx-w/2}px;top:${y-h}px;width:${w}px;height:${h}px"><img src="art/warm_${n}.svg" style="width:${s}px;height:${s}px;left:${-a*s}px;top:${-b*s}px"></div>`)};
const plank=(y,d,t,taper)=>add(`<div class="plank ${t?'t':''}" style="top:${y-d}px;height:${d}px"><i style="clip-path:polygon(${taper}px 0,calc(100% - ${taper}px) 0,100% 100%,0 100%)"></i></div>`);
const cap=(cx,y,html,cls='')=>add(`<div class="cap ${cls}" style="left:${cx}px;top:${y}px">${html}</div>`);
const box=(y,html,cls='')=>add(`<div class="abs ${cls}" style="top:${y}px">${html}</div>`);
const ic=(p,s=22)=>`<svg class=i width=${s} height=${s} viewBox="0 0 24 24">${p}</svg>`;
const cam=ic('<path d="M4 7h3.5L9 4.5h6L16.500 7H20a1.500 1.500 0 0 1 1.500 1.500v9.500a1.500 1.500 0 0 1-1.500 1.500H4a1.500 1.500 0 0 1-1.500-1.500V8.500A1.500 1.500 0 0 1 4 7z"/><circle cx=12 cy=13 r=3.700 />'),plus=ic('<path d="M12 5v14M5 12h14"/>'),me=ic('<circle cx=12 cy=12 r=9.500 /><circle cx=12 cy=10 r=3.200 /><path d="M6 19c1-3 3.500-4 6-4s5 1 6 4"/>');
const chev=ic('<path d="M9 5l7 7-7 7"/>',16);
const top_=()=>{add(`<img class=sb src=sb-${se?'se':'air'}.png>`);box(se?22:60,`<span>Dienstag, 29. Dezember</span><div class=r>${plus}</div><div class=r>${cam}</div><div class=r>${me}</div>`,'top')};
const tabs=()=>{const t=[['Kühlschrank','<rect x=6 y=3 width=12 height=18 rx=2.500 /><path d="M6 10h12M9 6v1.500M9 13v2.500"/>'],['Rezepte','<path d="M12 6c-2-1.500-5-2-9-1.500V18c4-.5 7 0 9 1.500 2-1.500 5-2 9-1.500V4.500C17 4 14 4.500 12 6zM12 6v13"/>'],['Einkauf','<path d="M2.500 4H5l2.500 11h11L21 7H6"/><circle cx=9 cy=19 r=1.200 /><circle cx=17 cy=19 r=1.200 />'],['Gerettet','<circle cx=12 cy=12 r=9.500 /><path d="M9 7v10M7.500 7v3h3V7M15 17V7c1.500 1 1.500 4 0 6"/>']];
add(`<div class=tabs>${t.map((x,i)=>`<div class="${i?'':'on'}">${ic(x[1],se?20:23)}${x[0]}</div>`).join('')}</div>${se?'':'<div class=home></div>'}`)};
const HINT='Tage geschätzt, das Datum auf der Packung gilt.<br>Bei Allergie bitte jede Packung selbst prüfen.';
const D={m:['Morgen','--soon'],z:['In 2 Tagen','--two'],s:['Später','--ter'],h:['Heute','--red']};
const day=(n,k)=>`<b>${n}</b><span style="font-weight:600;color:var(${D[k][1]})">${D[k][0]}</span>`;
