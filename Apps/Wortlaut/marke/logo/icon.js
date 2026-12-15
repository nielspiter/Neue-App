// Rendert das App-Symbol (Logo C2 „Tintentropfen“, gemeinsamer Platz 1 Claude + Astra) als 1024er PNG ohne Transparenz.
// Aufruf: node icon.js  (Playwright vorinstalliert)
const { chromium } = require("playwright");
const fs = require("fs"), path = require("path");
const dir = __dirname;
(async () => {
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 1024, height: 1024 }, deviceScaleFactor: 1 });
  for (const [svg, out] of [["fonotinta-C2-hell.svg", "../../Resources/Assets.xcassets/AppIcon.appiconset/icon.png"], ["fonotinta-C2-dunkel.svg", "fonotinta-C2-dunkel.png"], ["fonotinta-C2-hell.svg", "fonotinta-C2-hell.png"]]) {
    await p.setContent(`<html><body style="margin:0">${fs.readFileSync(path.join(dir, svg), "utf8")}</body></html>`);
    await p.locator("svg").screenshot({ path: path.join(dir, out), omitBackground: false, type: "png" });
  }
  await b.close();
})();
