const { chromium } = require("playwright");
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:375,height:800},colorScheme:"dark"});
await p.goto("file:///home/user/Neue-App/Apps/Wortlaut/entwuerfe/auswahl.html",{waitUntil:"networkidle"});
console.log("scrollW",await p.evaluate(()=>document.documentElement.scrollWidth));
await p.screenshot({path:"/tmp/claude-0/s/324145194824/scratchpad/mob.png"});
await p.evaluate(()=>document.querySelector('#start').scrollIntoView());
await p.screenshot({path:"/tmp/claude-0/s/324145194824/scratchpad/mob2.png"});
await b.close();})();
