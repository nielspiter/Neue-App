const W=innerWidth,Hh=innerHeight,se=Hh<700
const bump=(q,m,w)=>Math.exp(-(((q-m)/w)**2)/2),step=(q,m,w)=>1/(1+Math.exp(-(q-m)/w)),g=.53
const body=q=>13+17*step(q,-4,4.6)+6*bump(q,14.5,8)
const rd=q=>{let f=q-(61+2.5*g),r=f<0?33+3*g:35+4*g,t=f/r;return Math.abs(t)<1?Math.pow(1-t*t,.56):0}
const reach=q=>{let s=0,w=0;for(let o=-8;o<=8;o++){let k=Math.exp(-o*o/(2*2.9*2.9));s+=k*(body(q+o)+(8+44*g)*rd(q+o));w+=k}return s/w-13.3}
const AQ=62+3*g,max=reach(AQ)
// apex: weitester Punkt (x,y), unit: Hoehe je Hundertstel, neck: Abstand oben, tail: x am unteren Ende
function belly({ax,ay,unit,neck,tail,from=0,to,dome}){let d='';for(let y=from;y<=to;y+=1.5){let q=(y-ay)/unit+AQ,r=reach(q)/max,base=q<AQ?neck:tail;
 if(q>AQ){let lo=reach(108)/max;r=(r-lo)/(1-lo)} if(dome){let t=Math.abs(y-ay)/(y<ay?ay-from:to-ay);r=Math.pow(Math.max(0,1-Math.pow(t,2.3)),.5)} d+=(d?'L':'M')+(base+(ax-base)*r).toFixed(1)+' '+y}
 return `<svg style="position:absolute;left:0;top:0" width=${W} height=${Hh}><path fill="#B23A7A" d="${d}L-9 ${to}L-9 ${from}Z"/></svg>`}
const warn=`<svg width=22 height=20 viewBox="0 0 22 20"><path fill="#A85800" d="M9.3 1.4a2 2 0 0 1 3.4 0l8 14.2a2 2 0 0 1-1.7 3H3a2 2 0 0 1-1.7-3z"/><path stroke="#fff" stroke-width=2.2 stroke-linecap=round d="M11 6.6v5M11 15.2v.1"/></svg>`
const chev=`<svg class="i m" width=9 height=15 viewBox="0 0 9 15"><path d="M1.5 1.5l6 6-6 6"/></svg>`
const top_=y=>`<img class=sb src=sb-${se?'se':'air'}.png style="${se?'width:375px':'width:368px'}"><div class=top style="top:${y}px"><div class=r><svg width=20 height=22 viewBox="0 0 20 22"><path d="M10 14V2M6 5.5L10 1.7l4 3.8M6 8.5H2.5v11h15v-11H14"/></svg></div><div class=r><svg width=16 height=16 viewBox="0 0 16 16"><path d="M2 2l12 12M14 2L2 14"/></svg></div></div>`
const home=se?'':'<div style="position:absolute;bottom:8px;left:50%;margin-left:-70px;width:140px;height:5px;border-radius:3px;background:#111827"></div>'
