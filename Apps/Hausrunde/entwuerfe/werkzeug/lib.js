// Gemeinsame Bausteine für die Entwürfe (erzeugen nur statisches HTML mit Inline-Styles und var(--…)).
const P = (inner) => `<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">${inner}</div>`;

// Statusleiste
const SB = (c = 'var(--ink)') => `<div style="position:absolute;top:0;left:0;right:0;height:44px;display:flex;justify-content:space-between;align-items:center;padding:0 28px;font-weight:600;font-size:15px;color:${c}">9:41<svg width="62" height="12" viewBox="0 0 62 12" fill="currentColor"><rect y="7" width="3" height="5"/><rect x="5" y="5" width="3" height="7"/><rect x="10" y="3" width="3" height="9"/><rect x="15" y="1" width="3" height="11"/><rect x="36" y="1" width="22" height="10" rx="2" fill="none" stroke="currentColor"/><rect x="38" y="3" width="15" height="6"/></svg></div>`;

// Eigene Symbole (Strich, 24er Raster)
const IC = {
  band: '<path d="M2 10c4 0 5 4 10 4s6-6 10-6M2 15c4 0 5 1 10 1s6-3 10-3"/>',
  runde: '<path d="M6 17A8 8 0 1 1 12 20"/><path d="M12 20l-4 1 1-4"/><path d="M10 13l2-2 2 2v3h-4z"/>',
  verlauf: '<path d="M4 5h16M4 10h11M4 15h14M4 20h7"/>',
  ich: '<circle cx="12" cy="7" r="4"/><path d="M4 21c1-5 4-7 8-7s7 2 8 7"/>',
  play: '<path d="M7 4l13 8-13 8z" fill="currentColor"/>',
  lauf: '<circle cx="14" cy="4" r="2"/><path d="M6 21l4-6 3 2 1 5M9 11l3-4 4 3 3 1M12 7l-4 1-2 3"/>',
  rad: '<circle cx="5" cy="16" r="4"/><circle cx="19" cy="16" r="4"/><path d="M5 16l4-7h6l4 7M9 9l3 7h-7M13 5h3"/>',
  geh: '<circle cx="12" cy="4" r="2"/><path d="M9 22l2-7 3 3v4M11 15l1-6 3 3h3M12 9l-3 2-1 4"/>',
  pause: '<path d="M8 5v14M16 5v14"/>',
  stop: '<rect x="6" y="6" width="12" height="12" fill="currentColor"/>',
  karte: '<path d="M3 6l6-2 6 2 6-2v14l-6 2-6-2-6 2z M9 4v14 M15 6v14"/>',
  schloss: '<rect x="5" y="11" width="14" height="10"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/>',
  pfeil: '<path d="M9 5l7 7-7 7"/>',
  haus: '<path d="M4 11l8-7 8 7v9H4z"/>',
  // Marktführer-ähnliche Symbole (nur für die Nachzeichnung)
  home: '<path d="M3 11l9-7 9 7v9h-6v-6H9v6H3z"/>',
  map: '<path d="M3 6l6-2 6 2 6-2v14l-6 2-6-2-6 2zM9 4v14M15 6v14"/>',
  rec: '<circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="4" fill="currentColor"/>',
  grp: '<circle cx="8" cy="8" r="3"/><circle cx="16" cy="8" r="3"/><path d="M2 20c1-4 3-6 6-6s5 2 6 6M12 15c1-1 2-1 4-1 3 0 5 2 6 6"/>',
  you: '<circle cx="12" cy="8" r="4"/><path d="M4 21c1-4 4-6 8-6s7 2 8 6"/>',
  daumen: '<path d="M7 11v9H3v-9zM7 11l4-8c2 0 3 1 3 3l-1 4h6c1 0 2 1 2 2l-2 7c0 1-1 1-2 1H7"/>',
  sprech: '<path d="M4 5h16v11H9l-5 4z"/>',
  teilen: '<path d="M12 3v12M7 8l5-5 5 5M5 13v8h14v-8"/>',
  glocke: '<path d="M6 16V11a6 6 0 0 1 12 0v5l2 2H4zM10 21h4"/>',
  such: '<circle cx="11" cy="11" r="7"/><path d="M16 16l5 5"/>',
  pokal: '<path d="M7 4h10v5a5 5 0 0 1-10 0zM7 6H3c0 3 2 5 4 5M17 6h4c0 3-2 5-4 5M12 14v4M8 21h8"/>',
  zahn: '<circle cx="12" cy="12" r="3"/><path d="M12 2v3M12 19v3M2 12h3M19 12h3M5 5l2 2M17 17l2 2M5 19l2-2M17 7l2-2"/>',
};
const I = (k, s = 22, c = 'currentColor', w = 2) => `<svg width="${s}" height="${s}" viewBox="0 0 24 24" fill="none" stroke="${c}" stroke-width="${w}" stroke-linejoin="round" stroke-linecap="round">${IC[k]}</svg>`;

// Menüleiste der eigenen App als ein SVG. art: 'block' (Startnummer-Block), 'flach', 'balken'
function TB(akt, art = 'block') {
  const it = [['Heute', 'band', 39], ['Runden', 'runde', 117], ['Verlauf', 'verlauf', 273], ['Ich', 'ich', 351]];
  let g = it.map(([t, k, x]) => { const on = t === akt, c = on ? 'var(--ink)' : 'var(--sub)';
    return `<g transform="translate(${x - 11} 10)" stroke="${c}">${IC[k]}</g><text x="${x}" y="50" fill="${c}" font-weight="${on ? 700 : 500}">${t}</text>${on ? `<rect x="${x - 9}" y="56" width="18" height="3" fill="var(--ac)" stroke="none"/>` : ''}`; }).join('');
  if (art === 'block') g += `<rect x="162" y="-10" width="66" height="60" rx="2" fill="var(--ac)" stroke="var(--ink)" stroke-width="3"/><path d="M188 4l14 9-14 9z" fill="var(--onac)" stroke="none"/><text x="195" y="40" fill="var(--onac)" font-weight="700" style="font-family:var(--font-head)" letter-spacing="1">START</text>`;
  else if (art === 'balken') g += `<rect x="153" y="6" width="84" height="40" rx="3" fill="var(--ink)" stroke="none"/><path d="M174 19l10 7-10 7z" fill="var(--bg)" stroke="none"/><text x="207" y="31" fill="var(--bg)" font-weight="700" font-size="14">Start</text>`;
  else g += `<rect x="169" y="2" width="52" height="52" rx="6" fill="var(--ac)" stroke="none"/><path d="M188 16l16 12-16 12z" fill="var(--onac)" stroke="none"/>`;
  return `<div style="position:absolute;left:0;right:0;bottom:0;height:84px;border-top:1px solid var(--hair);background:var(--bg)"><svg width="390" height="84" overflow="visible" style="font-family:var(--font)" font-size="11" text-anchor="middle" fill="none" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">${g.replace(/<text/g, '<text stroke="none"')}</svg></div>`;
}

// Menüleiste des Marktführers (Nachzeichnung)
function TBM(akt) {
  const it = [['Home', 'home'], ['Karten', 'map'], ['Aufzeichnen', 'rec'], ['Gruppen', 'grp'], ['Du', 'you']];
  const g = it.map(([t, k], i) => { const x = 39 + i * 78, c = t === akt ? 'var(--ac)' : 'var(--sub)';
    return `<g transform="translate(${x - 12} 8)" stroke="${c}">${IC[k].replace('fill="currentColor"', `fill="${c}"`)}</g><text x="${x}" y="48" fill="${c}" stroke="none">${t}</text>`; }).join('');
  return `<div style="position:absolute;left:0;right:0;bottom:0;height:84px;border-top:1px solid var(--hair);background:var(--card)"><svg width="390" height="84" style="font-family:var(--font)" font-size="10" text-anchor="middle" fill="none" stroke-width="1.6" stroke-linejoin="round">${g}</svg></div>`;
}

// Karte: Seerunde (viewBox 0 0 300 200)
const SEE = 'M48 150L40 124L50 100L58 74L86 62L116 52L132 40L160 38L188 44L212 46L238 62L258 80L266 108L256 130L238 148L214 166L180 174L150 182L120 176L96 178L70 166Z';
const SEE_SEE = 'M104 120C98 98 120 80 150 82S200 96 196 120S168 146 140 142S108 138 104 120Z';
function KARTE(w, h, extra = '', col = 'var(--ac)', sw = 5, vb = '0 0 300 200') {
  return `<svg width="${w}" height="${h}" viewBox="${vb}" preserveAspectRatio="xMidYMid slice" style="display:block"><rect x="-200" y="-200" width="700" height="600" fill="var(--tint)"/><path d="M-60 34C80 30 140 12 360 18M-60 96C70 90 120 104 360 74M-60 168C90 150 200 176 360 140M-60 250C90 236 200 262 360 230M30 -80C50 70 40 130 72 300M152 -80C140 60 176 130 164 300M236 -80C250 80 228 140 262 300" stroke="var(--hair)" stroke-width="3" fill="none"/><path d="M-60 206C60 184 120 200 190 186S270 170 360 176" stroke="var(--hair)" stroke-width="9" fill="none"/><path d="${SEE_SEE}" fill="var(--hair)"/><path d="${SEE}" fill="none" stroke="${col}" stroke-width="${sw}" stroke-linejoin="round"/>${extra}</svg>`;
}

// Silhouetten der Hausrunden (viewBox 0 0 60 40)
const SIL = {
  see: 'M10 30L8 25L10 20L12 15L17 12L23 10L26 8L32 8L38 9L42 9L48 12L52 16L53 22L51 26L48 30L43 33L36 35L30 36L24 35L19 36L14 33Z',
  weg: 'M4 34L14 30L20 22L30 20L36 12L48 10L56 4',
  kirch: 'M8 32L12 14L22 6L30 14L44 10L52 22L40 34Z',
  drei: 'M6 20C14 10 22 30 30 20S46 10 54 20',
};
const S = (k, w = 60, h = 40, c = 'var(--ink)', sw = 3) => `<svg width="${w}" height="${h}" viewBox="0 0 60 40"><path d="${SIL[k]}" fill="none" stroke="${c}" stroke-width="${sw}" stroke-linejoin="round" stroke-linecap="round"/></svg>`;

// Wochenband: Woche als Band, Länge = Kilometer kumuliert, Dicke = km am Tag, Wochenziel als Fahne
// tage: [[label, km, sport]]
const WOCHE = [['Mo', 1.8, 'g'], ['Di', 0, ''], ['Mi', 11.2, 'r'], ['Do', 0, ''], ['Fr', 3.2, 'l'], ['Sa', 7.4, 'l'], ['So', 0, 'offen']];
function BAND(W = 350, H = 92, opt = {}) {
  const ziel = 30, max = 32, px = (W - 16) / max, cy = opt.cy || 40, dick = opt.dick || 3.6, r = Math.round;
  let x = 4, out = '', lab = '';
  const knot = 2, T = (x, y, t, a = 'middle', c = '', w = 700, s = 11) => `<text x="${r(x)}" y="${r(y)}"${a != 'middle' ? ` text-anchor="${a}"` : ''}${s != 11 ? ` font-size="${s}"` : ''}${w != 700 ? ` font-weight="${w}"` : ''}${c ? ` fill="${c}"` : ''}>${t}</text>`;
  for (const [t, km, sp] of WOCHE) {
    if (sp === 'offen') {
      out += `<path d="M${r(x)} ${cy}H${r(4 + ziel * px)}" stroke="var(--sub)" stroke-width="2" stroke-dasharray="3 4"/>`;
      lab += T((x + 4 + ziel * px) / 2 - 6, cy + 28, 'So · noch 6,4', 'middle', 'var(--sub)', 600);
      break;
    }
    if (!km) { out += `<circle cx="${r(x)}" cy="${cy}" r="3.5" fill="var(--bg)" stroke="var(--ink)" stroke-width="2"/>`; lab += T(x, cy - 10, t, 'middle', 'var(--sub)', 600, 10); continue; }
    const w = km * px, h = r(Math.max(km * dick, 6) / 2), x0 = r(x), x1 = r(x + w), q = r(Math.min(w * 0.3, 14)), m = r(x + w / 2);
    const fill = opt.heute && t === 'Sa' ? 'var(--ac)' : sp === 'g' ? 'var(--sub)' : 'var(--ink)';
    out += `<path d="M${x0} ${cy - knot}C${x0 + q} ${cy - h} ${x0 + q} ${cy - h} ${m} ${cy - h}S${x1 - q} ${cy - h} ${x1} ${cy - knot}V${cy + knot}C${x1 - q} ${cy + h} ${x1 - q} ${cy + h} ${m} ${cy + h}S${x0 + q} ${cy + h} ${x0} ${cy + knot}Z" fill="${fill}"/>`;
    if (sp === 'r') out += `<path d="M${x0 + 10} ${cy}H${x1 - 10}" stroke="var(--bg)" stroke-width="2" stroke-dasharray="6 5"/>`;
    lab += T(w < 30 ? x0 : m, cy + 28, `${t} ${String(km).replace('.', ',')}`, w < 30 ? 'start' : 'middle');
    x += w;
  }
  const gx = r(4 + ziel * px);
  const flag = `<path d="M${gx} ${cy - 34}V${cy + 16}" stroke="var(--ink)" stroke-width="2"/><path d="M${gx} ${cy - 34}h-26v14h26" fill="var(--ac2)" stroke="var(--ink)" stroke-width="1.5"/>${T(gx - 13, cy - 23, 30, 'middle', '', 700, 10)}`;
  return `<svg width="${W}" height="${H}" style="display:block;font-family:var(--font)" font-size="11" font-weight="700" text-anchor="middle" fill="var(--ink)">${out}${flag}${lab}</svg>`;
}

module.exports = { P, SB, I, IC, TB, TBM, KARTE, SEE, S, SIL, BAND, WOCHE };
