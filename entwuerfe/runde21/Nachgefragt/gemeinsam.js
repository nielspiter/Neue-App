const se=innerWidth<400,W=innerWidth,H=innerHeight,B=document.body;
const add=h=>B.insertAdjacentHTML('beforeend',h);
const tx=(x,y,s,size,cls='',w)=>add(`<div class="a ${cls} ${w?'':'n'}" style="left:${x}px;top:${y}px;font-size:${size}px;line-height:${size>40?1:1.24};${w?`width:${w}px`:''}">${s}</div>`);
const pill=(x,y,w,h,s,size,cls)=>add(`<div class="p ${cls}" style="left:${x}px;top:${y}px;width:${w}px;height:${h}px;font-size:${size}px">${s}</div>`);
const chev=(s=16)=>`<svg width=${s*.6} height=${s} viewBox="0 0 9 15" fill=none stroke=currentColor stroke-width=2.2 stroke-linecap=round stroke-linejoin=round><path d="M1.500 1.500l6 6-6 6"/></svg>`;
const chevL=`<svg width=10 height=17 viewBox="0 0 9 15" fill=none stroke=currentColor stroke-width=2.200 stroke-linecap=round stroke-linejoin=round><path d="M7.500 1.500l-6 6 6 6"/></svg>`;
const phone=`<svg width=24 height=24 viewBox="0 0 24 24" fill=none stroke=currentColor stroke-width=1.900 stroke-linejoin=round><path d="M22 16.900v3a2 2 0 0 1-2.200 2 19.800 19.800 0 0 1-8.600-3.100 19.500 19.500 0 0 1-6-6A19.800 19.800 0 0 1 2.100 4.200 2 2 0 0 1 4.100 2h3a2 2 0 0 1 2 1.700c.1 1 .4 1.900.7 2.800a2 2 0 0 1-.5 2.100L8.100 9.900a16 16 0 0 0 6 6l1.300-1.300a2 2 0 0 1 2.100-.4c.9.300 1.800.6 2.800.7a2 2 0 0 1 1.700 2z"/></svg>`;
const play=(y,d)=>`<div class=a style="left:20px;top:${y}px;width:${d}px;height:${d}px;border-radius:50%;background:#F3F5F7"><svg width=${d} height=${d} viewBox="0 0 48 48"><path d="M19 15.500v17l14-8.500z" fill="#0A6343" stroke="#0A6343" stroke-width=2 stroke-linejoin=round /></svg></div>`;
// Kordel wie CordInk: Rand, Fläche, Rillen, Licht
const C={e:'#8F1529',b:'#C5233B',l:'#EE6E80',g:'#7C1022'};
function cord(d,w,over=[]){const p=document.createElementNS('http://www.w3.org/2000/svg','path');p.setAttribute('d',d);const L=p.getTotalLength(),at=s=>p.getPointAtLength(Math.max(0,Math.min(L,s)));
 const seg=(a,z)=>{let l='',g='';for(let s=a;s<=z;s+=1.5){const q=at(s);l+=(l?'L':'M')+q.x.toFixed(1)+' '+q.y.toFixed(1)}
  const per=w*.62;for(let s=Math.ceil(a/per)*per;s<=z;s+=per){const k=w*.34,u=at(s-k),v=at(s+k),q=at(s),n=(i)=>{const c=at(i-1),e=at(i+1),h=Math.hypot(e.x-c.x,e.y-c.y)||1;return[(e.x-c.x)/h,(e.y-c.y)/h]},z1=w*.37,n1=n(s-k),n2=n(s+k),m=n(s);
   g+=`M${u.x-n1[1]*z1} ${u.y+n1[0]*z1}C${q.x-m[1]*z1*.6} ${q.y+m[0]*z1*.6} ${q.x+m[1]*z1*.6} ${q.y-m[0]*z1*.6} ${v.x+n2[1]*z1} ${v.y-n2[0]*z1}`}
  return [l,`<path d="${l}" stroke="${C.e}" stroke-width="${w}"/><path d="${l}" stroke="${C.b}" stroke-width="${w*.86}"/><path d="${g}" stroke="${C.g}" stroke-opacity=.75 stroke-width="${Math.max(.8,w*.1)}" stroke-linecap=round /><path d="${g}" transform="translate(${-w*.09} ${-w*.07})" stroke="${C.l}" stroke-opacity=.8 stroke-width="${Math.max(.6,w*.09)}" stroke-linecap=round />`]};
 if(over==='auto'){over=[];const P=[];for(let s=0;s<L;s+=1.5)P.push(at(s));let best=9,bj=0;P.forEach((p,i)=>{for(let j=i+40;j<P.length;j++){const h=Math.hypot(p.x-P[j].x,p.y-P[j].y);if(h<best){best=h;bj=j}}});if(best<3)over=[[(bj*1.5-w*3)/L,(bj*1.5+w*7)/L]]}let o=seg(0,L)[1];for(const [a,z] of over){const x=seg(a*L,z*L);o+=`<path d="${x[0]}" stroke="#fff" stroke-width="${w+1.6}"/>`+x[1]}return `<g fill=none>${o}</g>`}
// Haken wie CordInk.hook
const barb=i=>`M${76-1.2*i} 78V70C${76-1.2*i} 55 ${73-.7*i} ${43+3.5*i} ${69+.2*i} ${32+5*i}C${64+.6*i} ${50+2*i} ${56+2*i} ${64-i} ${47+3.5*i} ${75-2.2*i}C${54+2.5*i} ${74.5-2.5*i} ${60+1.5*i} ${72.5-2.5*i} ${64+1.2*i} ${69.5-2.5*i}V78Z`;
const hook=(x,y,s,rot=0,clip='')=>`<g transform="translate(${x} ${y}) rotate(${rot}) scale(${s})" fill=none ${clip}><circle r=8 stroke="${C.e}" stroke-width=6.500 /><path d="M0 9V92C0 140 70 140 70 92V76" stroke="${C.e}" stroke-width=12 /><path d="${barb(0)}" fill="${C.e}"/><circle r=8 stroke="${C.b}" stroke-width=4.200 /><path d="M0 9V92C0 140 70 140 70 92V76" stroke="${C.b}" stroke-width=9.600 /><path d="${barb(1)}" fill="${C.b}"/></g>`;
const svg=(h,z=1)=>add(`<svg class=k style="z-index:${z}" width=${W} height=${H}>${h}</svg>`);
const STEPS=['Nichts zahlen, nichts antippen.','Keine Daten, Codes oder Karten&nbsp;herausgeben.','Rufen Sie selbst an: unter einer Nummer, die Sie schon kennen, nicht der aus der Nachricht.'];
function steps(y,size,gap){let d=size*1.3;for(let i=0;i<3;i++){add(`<div class=num style="left:20px;top:${y-(d-size*1.24)/2}px;width:${d}px;height:${d}px;font-size:${size*.76}px">${i+1}</div><div class="a s st" style="left:${20+d+12}px;top:${y}px;width:${W-20-d-12-16}px;font-size:${size}px;line-height:1.24">${STEPS[i]}</div>`);const e=[...document.querySelectorAll('.st')].pop();y+=e.offsetHeight+gap}return y-gap}
add(`<img class=sb src=sb-${se?'se':'air'}.png style="width:${se?375:368}px" alt="">`);
pill(20,se?26:62,se?100:114,se?40:48,chevL+'Zurück',se?17:19,'back');
