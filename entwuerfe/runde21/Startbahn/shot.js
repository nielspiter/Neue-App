const {chromium}=require('/opt/node-tools/node_modules/playwright');
(async()=>{const b=await chromium.launch();for(const n of ['a','b'])for(const se of [0,1]){const p=await b.newPage({viewport:se?{width:375,height:667}:{width:420,height:912},deviceScaleFactor:2});await p.goto(`file://${__dirname}/${n}.html`);await p.evaluate(()=>document.fonts.ready);
console.log(n,se,await p.evaluate(()=>[document.querySelector('main').getBoundingClientRect().bottom,document.querySelector('nav').getBoundingClientRect().top,document.documentElement.scrollWidth]));
await p.screenshot({path:`${__dirname}/${n}${se?'-se':''}.png`})}await b.close()})()
