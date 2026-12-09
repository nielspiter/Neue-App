// Prüft variants.json mit Playwright und schreibt Übersichten nach prev/<Schlüssel>.png (und vergrößerte Ausschnitte nach detail/)
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
const DIR = __dirname;
const V = JSON.parse(fs.readFileSync(path.join(DIR, 'variants.json'), 'utf8'));
const HS = { Start: 600, Name: 600, Zuordnung: 600, Anzeige: 660, Nachher: 660, Einnahmen: 640, Profil: 700, Boerse: 620 };
const only = process.argv.slice(2);
(async () => {
  const br = await chromium.launch();
  let total = 0;
  for (const key of Object.keys(V)) {
    if (only.length && !only.includes(key)) continue;
    if (!V[key].length) continue;
    const H = HS[key], N = V[key].length;
    const cells = V[key].map((v, i) => `<div class="w"><div class="cap">${v.rank}. ${v.name}</div><div class="ph" id="v${i}">${v.html}</div></div>`).join('');
    const html = `<!doctype html><html><head><meta charset="utf-8"><style>
      body{margin:0;background:#d9d9d9;font-family:Inter,system-ui,sans-serif}
      .g{display:grid;grid-template-columns:repeat(${N},260px);gap:14px 20px;padding:14px}
      .cap{font:600 12px Inter,sans-serif;height:18px;color:#111;white-space:nowrap;overflow:hidden}
      .ph{width:260px;height:${H}px}
    </style></head><body><div class="g">${cells}</div></body></html>`;
    const W = 28 + N * 260 + (N - 1) * 20, HH = 28 + 18 + H;
    for (const scale of [1, 2]) {
      const ctx = await br.newContext({ deviceScaleFactor: scale, viewport: { width: W, height: HH } });
      const page = await ctx.newPage();
      await page.setContent(html);
      await page.evaluate(() => document.fonts.ready);
      if (scale === 2) {
        fs.mkdirSync(path.join(DIR, 'detail'), { recursive: true });
        for (let a = 0; a < N; a += 3) {
          const n = Math.min(3, N - a);
          await page.screenshot({ path: path.join(DIR, 'detail', `${key}_${a / 3 + 1}.png`), clip: { x: 7 + a * 280, y: 7, width: n * 280, height: HH - 14 } });
        }
        await ctx.close();
        continue;
      }
      const res = await page.evaluate((H) => {
        const out = [];
        const parse = (c) => { const m = c.match(/rgba?\(([^)]+)\)/); if (!m) return null; const p = m[1].split(/[, /]+/).map(Number); return { r: p[0], g: p[1], b: p[2], a: p.length > 3 ? p[3] : 1 }; };
        const lum = (c) => { const f = (v) => { v /= 255; return v <= .03928 ? v / 12.92 : Math.pow((v + .055) / 1.055, 2.4); }; return .2126 * f(c.r) + .7152 * f(c.g) + .0722 * f(c.b); };
        const over = (top, bot) => ({ r: top.r * top.a + bot.r * (1 - top.a), g: top.g * top.a + bot.g * (1 - top.a), b: top.b * top.a + bot.b * (1 - top.a), a: 1 });
        const bgOf = (el) => {
          const layers = []; let n = el;
          const fin = (base) => layers.reduceRight((acc, l) => over(l, acc), base);
          while (n && n.nodeType === 1) {
            const cs = getComputedStyle(n);
            const bc = parse(cs.backgroundColor);
            if (bc && bc.a > 0) { if (bc.a >= 1) return fin(bc); layers.push(bc); }
            n = n.parentElement;
          }
          return fin({ r: 255, g: 255, b: 255, a: 1 });
        };
        document.querySelectorAll('.ph').forEach((ph, idx) => {
          const errs = []; const root = ph.firstElementChild;
          const rr = root.getBoundingClientRect();
          if (ph.children.length !== 1) errs.push('mehr als ein Wurzel-Element');
          if (Math.abs(rr.width - 260) > .01 || Math.abs(rr.height - H) > .01) errs.push(`Größe ${rr.width}x${rr.height}`);
          const rs = root.getAttribute('style') || '';
          if (!/position:relative/.test(rs) || !/overflow:hidden/.test(rs)) errs.push('Wurzel ohne position:relative/overflow:hidden');
          if (root.querySelector('script,style,img,link,[class]')) errs.push('verbotenes Element oder class');
          const nav = root.lastElementChild; const nt = nav.getBoundingClientRect().top;
          const desc = (el) => (el.textContent || '').trim().slice(0, 28) || el.tagName;
          const all = [...root.querySelectorAll('*')];
          let lastB = 0;
          for (const el of [root, ...all]) {
            const inSvg = el.closest('svg') && el.tagName.toLowerCase() !== 'svg';
            if (inSvg) continue;
            // Überlauf: Inhalt größer als der eigene Rahmen
            if (el.tagName.toLowerCase() !== 'svg' && el.clientWidth > 0 && el.clientHeight > 0) {
              if (el.scrollWidth > el.clientWidth + 1) errs.push(`Überlauf quer (${el.scrollWidth - el.clientWidth}px): ${desc(el)}`);
              if (el.scrollHeight > el.clientHeight + 1) errs.push(`Überlauf hoch (${el.scrollHeight - el.clientHeight}px): ${desc(el)}`);
            }
            if (el === root) continue;
            const r = el.getBoundingClientRect(); if (r.width < .5 || r.height < .5) continue;
            const inNav = nav.contains(el);
            if (!inNav && el.parentElement !== root) lastB = Math.max(lastB, r.bottom);
            if (r.bottom > rr.bottom + .6 || r.top < rr.top - .6 || r.left < rr.left - .6 || r.right > rr.right + .6) errs.push(`außerhalb: ${desc(el)} [${Math.round(r.left - rr.left)},${Math.round(r.top - rr.top)},${Math.round(r.right - rr.left)},${Math.round(r.bottom - rr.top)}]`);
            else if (!inNav && el.parentElement !== root && r.bottom > nt + .6) errs.push(`unter Leiste (${Math.round(r.bottom - nt)}px): ${desc(el)}`);
            let a = el.parentElement;
            while (a && a !== root.parentElement) {
              const cs = getComputedStyle(a);
              if (cs.overflow !== 'visible') { const ar = a.getBoundingClientRect(); if (r.right > ar.right + 1 || r.left < ar.left - 1 || r.bottom > ar.bottom + 1 || r.top < ar.top - 1) { errs.push(`abgeschnitten in ${a === root ? 'Wurzel' : 'Kasten'}: ${desc(el)}`); break; } }
              a = a.parentElement;
            }
            const p = el.parentElement; const ec = getComputedStyle(el);
            if (ec.position !== 'absolute' && p !== root.parentElement) { const pr = p.getBoundingClientRect(); if (r.right > pr.right + 1 || r.left < pr.left - 1) errs.push(`ragt seitlich aus Eltern: ${desc(el)} (${Math.round(Math.max(r.right - pr.right, pr.left - r.left))}px)`);
              if (r.bottom > pr.bottom + 1 || r.top < pr.top - 1) errs.push(`ragt oben/unten aus Eltern: ${desc(el)} (${Math.round(Math.max(r.bottom - pr.bottom, pr.top - r.top))}px)`); }
          }
          // Texte: Größe, Kontrast, Überlappung, Umbruch mitten im Wort
          const tw = document.createTreeWalker(root, NodeFilter.SHOW_TEXT); const trs = []; let tn;
          while ((tn = tw.nextNode())) {
            if (!tn.nodeValue.trim()) continue;
            const el = tn.parentElement; const cs = getComputedStyle(el);
            const fsz = parseFloat(cs.fontSize); if (fsz < 9) errs.push(`Schrift ${fsz}px: ${tn.nodeValue.trim().slice(0, 24)}`);
            const col = parse(cs.color); const b = bgOf(el);
            const c = col.a < 1 ? over(col, b) : col; const l1 = lum(c), l2 = lum(b); const cr = (Math.max(l1, l2) + .05) / (Math.min(l1, l2) + .05);
            if (cr < 4.5 && parseFloat(cs.opacity) === 1) errs.push(`Kontrast ${cr.toFixed(2)}: "${tn.nodeValue.trim().slice(0, 24)}" ${cs.color}`);
            const rg = document.createRange(); rg.selectNodeContents(tn);
            const vert = cs.writingMode !== 'horizontal-tb';
            for (const r of rg.getClientRects()) { if (r.width < 1) continue; const sh = r.height * .18; trs.push({ n: tn, t: tn.nodeValue.trim().slice(0, 18), l: r.left, r: r.right, top: r.top + (vert ? 0 : sh), b: r.bottom - (vert ? 0 : sh) }); }
            if (!vert) {
              const tx = tn.nodeValue; let prevTop = null;
              for (let i = 0; i < tx.length; i++) {
                if (/\s/.test(tx[i])) { prevTop = null; continue; }
                rg.setStart(tn, i); rg.setEnd(tn, i + 1); const cr2 = rg.getClientRects()[0]; if (!cr2) continue;
                if (prevTop !== null && Math.abs(cr2.top - prevTop) > 3 && !/[-›·,]/.test(tx[i - 1])) errs.push(`Umbruch im Wort: "${tx.slice(Math.max(0, i - 8), i)}|${tx.slice(i, i + 8)}"`);
                prevTop = cr2.top;
              }
            }
          }
          for (let i = 0; i < trs.length; i++) for (let j = i + 1; j < trs.length; j++) {
            const A = trs[i], B = trs[j]; if (A.n === B.n) continue;
            const w = Math.min(A.r, B.r) - Math.max(A.l, B.l), h = Math.min(A.b, B.b) - Math.max(A.top, B.top);
            if (w > 1 && h > 1) errs.push(`Text überlappt: "${A.t}" / "${B.t}"`);
          }
          out.push({ idx, errs: [...new Set(errs)], free: Math.round(nt - lastB) });
        });
        return out;
      }, H);
      for (const r of res) {
        const v = V[key][r.idx];
        const tag = `${key} ${v.rank} ${v.name} (frei ${r.free}px)`;
        if (r.errs.length) { total += r.errs.length; console.log('FEHLER ' + tag + '\n   ' + r.errs.slice(0, 14).join('\n   ')); } else console.log('ok     ' + tag);
      }
      fs.mkdirSync(path.join(DIR, 'prev'), { recursive: true });
      await page.screenshot({ path: path.join(DIR, 'prev', key + '.png'), fullPage: true });
      await ctx.close();
    }
  }
  console.log('Fehler gesamt: ' + total);
  await br.close();
})();
