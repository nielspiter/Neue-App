const W=innerWidth,H=innerHeight,se=H<700
const ic=(d,w=24)=>`<svg class=i width=${w} height=${w} viewBox="0 0 24 24"><path d="${d}"/></svg>`
const pf=ic('M9 5l7 7-7 7',17),ab=ic('M5 9l7 7 7-7',15),plus=ic('M12 4v16M4 12h16',19)
const sb=`<img class=sb src=sb-${se?'se':'air'}.png style="width:${se?375:368}px">`
const kopf=(bg='#F1F5F6')=>`<div class=kopf><div class=pille style="background:${bg}">Weißes Auto ${ab}</div><div class=pille style="background:${bg};padding-left:12px">${plus}Auto prüfen</div></div>`
const tab=`<div class=tab style="${se?'height:54px':''}">`+[['Garage','M4 20V9l8-5 8 5v11M8 20v-8h8v8M8 16h8'],['Berichte','M5 4h14v16H5zM9 9h6M9 12h6M9 15h3'],['Checklisten','M4 6l1.5 1.5L8 5M4 13l1.5 1.5L8 12M12 6h8M12 13h8M12 19h8M5 19h1'],['Profil','M12 4a4 4 0 1 0 0 8 4 4 0 0 0 0-8M4.500 20c1-7 14-7 15 0']].map(([n,d],i)=>`<div class="${i?'':'an'}" style="${se?'padding-top:5px':''}">${ic(d,se?22:25)}${n}</div>`).join('')+'</div>'
const home=se?'':'<div style="position:absolute;bottom:8px;left:50%;margin-left:-70px;width:140px;height:5px;border-radius:3px;background:#101820"></div>'
// Autozeichnung aus CarShape.swift / CarPicture.swift (weißer Lack, hell)
function auto(h,punkt=true){const o=Math.min(Math.max(h*.005,1),2.2)*1200/h,f=Math.min(Math.max(h*.0027,.6),1.3)*1200/h,E='#25323A'
 const a=(k,c,w,x='')=>`<path d="${CAR[k]}" fill="${c}" stroke="${w?E:'none'}" stroke-width="${w}" ${x}/>`,l=(k,w,op,c=E)=>`<path d="${CAR[k]}" fill=none stroke="${c}" stroke-opacity=${op} stroke-width=${w} stroke-linecap=round />`
 return `<svg width=${h*616/1200} height=${h} viewBox="0 0 616 1200" style="overflow:visible;display:block"><defs><linearGradient id=q><stop stop-opacity=.18 /><stop offset=.16 stop-opacity=.05 /><stop offset=.4 stop-color=#fff stop-opacity=.15 /><stop offset=.6 stop-color=#fff stop-opacity=.15 /><stop offset=.84 stop-opacity=.05 /><stop offset=1 stop-opacity=.18 /></linearGradient><linearGradient id=v x2=0 y2=1><stop stop-opacity=.12 /><stop offset=.08 stop-opacity=0 /><stop offset=.92 stop-opacity=0 /><stop offset=1 stop-opacity=.14 /></linearGradient></defs>`
 +a('wheels','#39444B',f)+a('mirrors','#F4F6F7',o)+a('body','#F4F6F7',0)+a('body','url(#q)',0)+a('body','url(#v)',o)+l('panels',f,.3)+l('seams',f,.5)+a('glass','#5C6E79',f)+a('roof','#F6F8F8',0)+a('roof','url(#q)',f)+a('headlights','#D3E0E6',f)+a('taillights','#97A0A5',f)+a('lampCores','#9FB2BC',f)+l('shine',f,.5,'#fff')+l('handles',o,.6)+a('antenna',E,0)
 +(punkt?`<circle cx=504 cy=46 r=${7*1200/h} fill=#E5392B stroke=#fff stroke-width=${2*1200/h} />`:'')+'</svg>'}
const stopp=location.search.includes('stopp')
const stoppKasten=`<div class=stopp><b>Nicht weiterfahren</b>Rote Warnleuchte: Öldruck. Sicher anhalten, Motor aus, nicht weiterfahren. Erst muss eine Werkstatt oder der Pannendienst nachsehen.</div>`
const hand=`<p class=warn style="margin-top:12px">Handbremsleuchte an: Handbremse. Handbremse lösen. Geht die Leuchte nicht aus, nicht fahren.</p>`
