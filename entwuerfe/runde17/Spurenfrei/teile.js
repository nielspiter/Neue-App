const SE=innerWidth<400, KEIN=location.hash=='#kein';
const sv=(p,s=20,w=2.2)=>`<svg width="${s}" height="${s}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round" style="flex:none">${p}</svg>`;
const I={x:(s)=>`<svg width="${s}" height="${s}" viewBox="0 0 24 24" style="flex:none"><path d="M7.4 1h9.2L23 7.4v9.2L16.6 23H7.4L1 16.6V7.4z" fill="#B3141F"/><path d="M8.4 8.4l7.2 7.2M15.6 8.4l-7.2 7.2" stroke="#fff" stroke-width="2.6" stroke-linecap="round"/></svg>`,
spur:(s)=>`<svg width="${s}" height="${s}" viewBox="0 0 24 24" style="flex:none"><circle cx="12" cy="12" r="9.5" fill="none" stroke="#B3141F" stroke-width="2.6" stroke-dasharray="4.6 2.86"/></svg>`,
info:(s,w=2.2)=>sv('<circle cx="12" cy="12" r="10"/><path d="M12 11v6M12 7.2v.1"/>',s,w),
stern:sv('<path d="M12 3l2.7 5.8 6.3.8-4.6 4.4 1.2 6.3L12 17.200l-5.600 3.100 1.200-6.300L3 9.600l6.300-.8z"/>',20,2),
pf:sv('<path d="M9 5l7 7-7 7"/>',18,2.4),
kam:sv('<path d="M3 8.500a2 2 0 0 1 2-2h2.500L9 4.200h6l1.500 2.300H19a2 2 0 0 1 2 2V17.500a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/><circle cx="12" cy="12.800" r="3.600"/>',24,2)};
const kopf=`<img class="st" src="a/st-${SE?'se':'air'}.png"><div class="kopf"><div class="wer"><span class="${KEIN?'':'an'}"><img src="a/face_ich_ok.png">Ich</span><span class="${KEIN?'an':''}"><img src="a/face_mia_ok.png">Mia</span></div><b class="m">${I.stern}Merken</b><b>Fertig</b></div>`;
const knopf=`<div class="knopf">${I.kam}Nächstes Produkt</div>`;
const andere=`<div class="andere"><img src="a/face_ich_ok.png"><div><b>Für dich nicht geeignet</b>Enthält Nüsse, Spur Sesam</div>${I.pf}</div>`;
const zeile=(t,s)=>`<div class="zeile"><div><b>${t}</b><small>${s}</small></div>${I.pf}</div>`;
const nein=`<div class="p" style="margin-top:6px"><h1 class="nein">${I.x(SE?30:34)}Nicht geeignet</h1><div style="margin-top:4px">Bei schwerer Allergie zählen auch Spuren.</div><div class="g">Keine Garantie: Rezepturen ändern sich,<br>die KI kann Fehler machen.</div></div>`;
const titel='Kein Treffer für Mia –<br>keine Garantie';
