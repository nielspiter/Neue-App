// Karte „Milo Tarven“, Liga 96/97, Nummer 45. Den Spieler gibt es nicht: Foto mit KI erzeugt, Rahmen und Schrift hier gesetzt.
// Aufruf: node spielerkarte.js <Foto> <Ziel.png>   (Ränder 54, 42, 46, 50 von 945 × 1320 wie ScreenshotSupport.demoGuides)
const {chromium}=require('/opt/node22/lib/node_modules/playwright'),fs=require('fs');
const [,,foto,ziel]=process.argv,W=945,H=1320,[l,r,t,b]=[54,42,46,50],w=W-l-r,h=H-t-b,leiste=124,k=w/880;
const svg=`<svg xmlns="http://www.w3.org/2000/svg" width="${W}" height="${H}" viewBox="0 0 ${W} ${H}">
<rect width="${W}" height="${H}" fill="#1D1A52"/><clipPath id="p"><rect x="${l}" y="${t}" width="${w}" height="${h}" rx="16"/></clipPath><g clip-path="url(#p)">
<image href="data:image/png;base64,${fs.readFileSync(foto).toString('base64')}" x="${l-62*k}" y="${t-4*k}" width="${1024*k}" height="${1536*k}"/>
<rect x="${l}" y="${H-b-leiste}" width="${w}" height="${leiste}" fill="#F2F1EC"/><rect x="${l}" y="${H-b-leiste}" width="${w}" height="7" fill="#C8202B"/></g>
<g font-family="Inter Display" fill="#1D1A52"><text x="${l+34}" y="${H-b-41}" font-weight="700" font-size="62" letter-spacing="-1.6">Milo Tarven</text>
<text x="${W-r-34}" y="${H-b-41}" text-anchor="end" font-weight="700" font-size="62" fill="#C8202B">45</text></g>
<text x="${l+30}" y="${t+62}" font-family="Inter Display" font-weight="600" font-size="36" fill="#fff">Liga 96/97</text></svg>`;
(async()=>{const o=await chromium.launch(),s=await o.newPage({viewport:{width:W,height:H},deviceScaleFactor:4});await s.setContent(`<body style="margin:0">${svg}`);await s.waitForTimeout(800);await s.screenshot({path:ziel});await o.close()})();
