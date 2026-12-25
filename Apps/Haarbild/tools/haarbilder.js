// Zeichnet die Beispielbilder (keine echten Personen). Aufruf: node haarbilder.js braun:a:0:demo-ansatz-frueher ... (Person:Bereich a|o|w:Schritt:Name)
const {chromium}=require('/opt/node22/lib/node_modules/playwright');const fs=require('fs');
const P={braun:{col:[92,66,48],skin:[214,170,146],spec:[96,76,58],shine:1,grey:.0,thick:1,n:30000,dense:1,under:.8,wave:0,seed:11},
blond:{col:[150,118,82],skin:[226,184,162],spec:[58,54,46],shine:.8,grey:0,thick:.9,n:30000,dense:1,under:.6,wave:.12,seed:23},
schwarz:{col:[40,32,30],skin:[168,120,92],spec:[66,64,68],shine:.8,grey:.0,thick:1.1,n:30000,dense:1,under:.97,wave:0,seed:37},
grau:{col:[104,96,90],skin:[218,176,156],spec:[90,90,90],shine:.7,grey:.42,thick:.95,n:24000,dense:1,under:.7,wave:.06,seed:41}};
const S=[{step:0,bright:1,sat:.96,dx:0,dy:0,lx:0},{step:1,bright:1.05,sat:.92,dx:2,dy:-1,lx:.03},{step:2,bright:.98,sat:1,dx:-1,dy:1,lx:-.02}];
module.exports={P,S};
(async()=>{const jobs=process.argv.slice(2);const b=await chromium.launch({executablePath:'/usr/bin/google-chrome'}).catch(()=>chromium.launch());const p=await b.newPage();await p.goto('file://'+__dirname+'/haarbilder.html');
for(const j of jobs){const [who,kind,step,name]=j.split(':');const u=await p.evaluate(([k,o])=>draw(k,o),[kind,{...P[who],...S[+step]}]);fs.writeFileSync(__dirname+'/'+(name||`${who}-${kind}${step}`)+'.jpg',Buffer.from(u.split(',')[1],'base64'))}await b.close()})();
