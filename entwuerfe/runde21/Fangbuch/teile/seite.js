const se=innerHeight<700,W=innerWidth,H=innerHeight;
const sig=status('5:52','').match(/<svg.*<\/svg>/)[0];
const kopf=w=>se?`<div class="stse ${w}"><b>5:52</b>${sig}</div>`:status('5:52',w);
const chev=`<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" style="opacity:.6;flex:none"><path d="M9.500 6l6 6-6 6"/></svg>`;
const warn=c=>`<svg width="20" height="20" viewBox="0 0 24 24"><path d="M10.300 3.700 1.900 18.200A2 2 0 0 0 3.600 21.200h16.800a2 2 0 0 0 1.700-3L13.700 3.700a2 2 0 0 0-3.400 0z" fill="${c}"/><path d="M12 9v5M12 17.300v.1" stroke="${c=='#fff'?'#07434F':'#fff'}" stroke-width="2.200" stroke-linecap="round"/></svg>`;
// Foto so gross, dass 0 bis 55 cm zwischen die Raender passen. 0 = Maul, 52 cm = Schwanzende.
const m=se?12:14,cm=(W-m-16)/55,iw=52*cm/(.8672-.0710),ih=iw*1024/1536,x0=m-.0710*iw,X=c=>m+c*cm;
const foto=(top,h,y)=>`<div style="left:0;top:${top}px;width:${W}px;height:${h}px;overflow:hidden"><img src="teile/demo-forelle.jpg" style="position:absolute;left:${x0}px;top:${-y}px;width:${iw}px;height:${ih}px"></div>`;
const seite=h=>document.body.innerHTML=`<div class="s" style="width:${W}px;height:${H}px">${h}</div>`;
const grenze='Leicht zu verwechseln und gerade in bestimmten Gewässern geschont: Meerforelle, Lachs, Huchen.';
const quelle=c=>`Mit dem amtlichen Text verglichen am 30.12.2026, ohne Gewähr. <span style="color:${c};font-weight:600" class="nw">Beim Amt prüfen</span>`;
