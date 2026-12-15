const {chromium}=require('playwright');const fs=require('fs');
const e=JSON.parse(fs.readFileSync('astra-entwuerfe.json'));
const vars='--bg:#F6F7F9;--fg:#111214;--mute:#6B7280;--ac:#FFC700;--ac2:#111214;--card:#FFFFFF;--line:#ECEDF0;--radius:20px;--font:-apple-system,system-ui,sans-serif;--font-head:-apple-system,system-ui,sans-serif;--ok:#00472E;--warn:#A26800;--bad:#AD0A22;--map1:#E9EEE6;--map2:#DCE6D6;--map3:#BFD3E6';
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:12*398+8,height:860}});
await p.setContent(`<body style="margin:0;background:#888;display:flex;gap:8px;padding:8px;${vars}">${e.map(x=>`<div style="width:390px;height:844px;overflow:hidden;flex:none">${x.html}</div>`).join('')}</body>`);
await p.screenshot({path:'astra-alle.png'});await b.close();})();
