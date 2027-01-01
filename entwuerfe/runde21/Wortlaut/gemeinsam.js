const SE=innerWidth<400; if(SE)document.body.classList.add('se');
const S=[0,15,21,34,45,57,67,89,96,118,126,143,152,176,184,205,214,232,246,262,271,298,306,330,338,359,366,392,401,424,434,466,476,504],LEN=504;
const I={back:'<path d="M15 5l-7 7 7 7"/>',share:'<path d="M12 15V3M8 7l4-4 4 4M7 10H5v11h14V10h-2"/>',check:'<path d="M5 12.5l4.5 4.5L19 7.5"/>',lock:'<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V8a4 4 0 018 0v3"/>',chev:'<path d="M9 5l7 7-7 7"/>'};
const ic=(n,s=22,w=2)=>`<svg class="i" width="${s}" height="${s}" viewBox="0 0 24 24" style="stroke-width:${w}">${I[n]}</svg>`;
const play=(s,c='currentColor')=>`<svg width="${s}" height="${s}" viewBox="0 0 24 24" fill="${c}"><path d="M7 4.2v15.6c0 .8.9 1.3 1.6.8l11.6-7.8c.6-.4.6-1.2 0-1.6L8.600 3.400C7.900 2.900 7 3.400 7 4.200z"/></svg>`;
const dots='<svg width="22" height="22" viewBox="0 0 24 24" fill="currentColor"><circle cx="5" cy="12" r="2.100"/><circle cx="12" cy="12" r="2.100"/><circle cx="19" cy="12" r="2.100"/></svg>';
document.body.insertAdjacentHTML('afterbegin',`<img class="sb" src="${SE?'sb-se':'sb-air'}.png"><div class="nav"><div class="r">${ic('back')}</div><div class="t">Arzttermin Dr. Brandt<small>Heute, 8:10, 8 Min.</small></div><div class="r">${ic('share')}</div><div class="r">${dots}</div></div><div class="tabs"><span>Abschrift</span><span>Markiert 2</span><span class="on">Zusammenfassung</span></div><div class="home"></div>`);
const NOTE=`<div class="note">${ic('lock',15)}<span>Auf diesem iPhone zusammengefasst. Bitte mit der Abschrift vergleichen.</span></div>`;
