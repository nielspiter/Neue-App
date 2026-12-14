const { chromium } = require("playwright");
const L = require("./logos.js");
const ic = (k, m, px) => { const [bg, fg] = m === "hell" ? ["#FFFFFF", "#0F1115"] : ["#0B0B0F", "#F5F6F8"];
  return `<svg width="${px}" height="${px}" viewBox="0 0 1024 1024" style="border-radius:${px * .2237}px;box-shadow:0 0 0 1px rgba(0,0,0,.08)">${L[k].svg(bg, fg)}</svg>`; };
const neutral = ["#34C759", "#0A84FF", "#FF9F0A", "#5E5CE6", "#FF375F", "#64D2FF", "#8E8E93", "#30D158", "#BF5AF2", "#FFD60A", "#AC8E68"];
(async () => {
  const b = await chromium.launch(); const p = await b.newPage({ deviceScaleFactor: 1 });
  let h = `<body style="margin:0;font:14px -apple-system,Inter,sans-serif;background:#F6F7F9;padding:20px"><h3 style="margin:0 0 12px">Fonotinta – Symbol-Entwürfe A–D (je hell | dunkel, 180 / 60 / 29 px)</h3>`;
  for (const k of Object.keys(L)) h += `<div style="display:flex;gap:18px;align-items:center;margin-bottom:16px"><b style="width:24px;font-size:22px">${k}</b>${["hell", "dunkel"].map(m => `<div style="display:flex;gap:14px;align-items:center;padding:14px;background:${m === "hell" ? "#fff" : "#1c1c22"};border-radius:16px">${ic(k, m, 180)}${ic(k, m, 60)}${ic(k, m, 29)}</div>`).join("")}</div>`;
  await p.setContent(h + "</body>"); await p.setViewportSize({ width: 1060, height: 900 });
  await p.screenshot({ path: "fonotinta-entwuerfe.png", fullPage: true });
  for (const k of Object.keys(L)) {
    const cells = []; for (let i = 0; i < 16; i++) cells.push(i === 6 ? `<div style="text-align:center">${ic(k, "hell", 60)}<div style="color:#fff;font-size:11px;margin-top:4px">Fonotinta</div></div>` : `<div style="text-align:center"><div style="width:60px;height:60px;border-radius:13.4px;background:${neutral[i % neutral.length]};margin:auto"></div><div style="color:#fff;font-size:11px;margin-top:4px">App</div></div>`);
    await p.setContent(`<body style="margin:0;width:390px;height:520px;background:linear-gradient(160deg,#3a4a6b,#1d2333);display:grid;grid-template-columns:repeat(4,1fr);gap:22px 0;padding:50px 18px;box-sizing:border-box;font-family:-apple-system,Inter,sans-serif">${cells.join("")}</body>`);
    await p.setViewportSize({ width: 390, height: 520 }); await p.screenshot({ path: `fonotinta-start-${k}.png` });
  }
  await b.close();
})();
