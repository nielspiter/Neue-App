const G={plane:"M 23 12 C 23 11 21.8 10.3 20.3 10.3 L 15.2 10.3 L 9.3 1.5 L 7.2 1.5 L 10.1 10.3 L 5.3 10.3 L 3.2 7.7 L 1.5 7.7 L 2.7 12 L 1.5 16.3 L 3.2 16.3 L 5.3 13.7 L 10.1 13.7 L 7.2 22.5 L 9.3 22.5 L 15.2 13.7 L 20.3 13.7 C 21.8 13.7 23 13 23 12 Z",
plus:"M 12 5 L 12 19 M 5 12 L 19 12",next:"M 9 5 L 16 12 L 9 19",
scales:"M 12 3.5 L 12 20 M 7.5 20.5 L 16.5 20.5 M 4.5 7.5 L 12 5.5 L 19.5 7.5 M 5 7.5 L 2 14 L 8 14 Z M 19 7.5 L 16 14 L 22 14 Z M 2 14 C 2 15.436 3.343 16.6 5 16.6 C 6.657 16.6 8 15.436 8 14 M 16 14 C 16 15.436 17.343 16.6 19 16.6 C 20.657 16.6 22 15.436 22 14",
book:"M 6.5 3.5 L 17.5 3.5 C 18.328 3.5 19 4.172 19 5 L 19 20.5 L 7 20.5 C 5.785 20.5 4.8 19.515 4.8 18.3 L 4.8 5.2 C 4.8 4.261 5.561 3.5 6.5 3.5 Z M 5 18.2 C 5.15 17.214 6.003 16.489 7 16.5 L 19 16.5 M 8.5 3.5 L 8.5 16.5",
person:"M 8.2 8.3 C 8.2 6.201 9.901 4.5 12 4.5 C 14.099 4.5 15.8 6.201 15.8 8.3 C 15.8 10.399 14.099 12.1 12 12.1 C 9.901 12.1 8.2 10.399 8.2 8.3 Z M 4.8 20 C 5.6 16.2 8.5 14.4 12 14.4 C 15.5 14.4 18.4 16.2 19.2 20"};
const SE=innerWidth<380;
const line=(g,w=1.75)=>`<path d="${G[g]}" fill="none" stroke="currentColor" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round"/>`;
const arrow=`<svg class="arr mu" viewBox="0 0 24 24">${line('next',2.6)}</svg>`;
const plane=(cx,cy,s,rot=0)=>`<path d="${G.plane}" fill="#142338" transform="translate(${cx} ${cy}) rotate(${rot}) scale(${s/24}) translate(-12 -12)"/>`;
document.body.insertAdjacentHTML('afterbegin',`<img class="sb" src="${SE?'sb-se.png':'sb-air.png'}">`);
document.body.insertAdjacentHTML('beforeend','<nav>'+[['plane','Flüge'],['plus','Neu'],['scales','Rechte'],['book','Logbuch'],['person','Ich']].map(([g,t],i)=>`<div class="${i?'':'on'}"><svg viewBox="0 0 24 24">${g=='plane'?`<path d="${G.plane}" fill="currentColor"/>`:line(g)}</svg>${t}</div>`).join('')+'</nav>');
document.querySelectorAll('arr').forEach(e=>e.outerHTML=arrow);
