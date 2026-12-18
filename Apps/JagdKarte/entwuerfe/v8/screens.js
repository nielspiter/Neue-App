// Entwürfe v8: Nachbau der 6 gebauten Bildschirme von VentoMap, so wie der aktuelle SwiftUI-Code (Stand 18.12.2026, Runde 5) sie zeigt.
// Kopie von v7 (17.12. mittags), angepasst an die Änderungen seither:
// Wind-Scheibe: Nordstrich nur noch bei r < 40, N/O/S/W fett und in Primärfarbe (Support.swift WindCompass);
// Ich: Revier-Minikarte mit cos(Breite)-Ausgleich (ProfileScreen.swift RevierOutline) – Umriss wie auf der Karte;
// Abschuss: Überschrift = gewähltes Wahlfeld („Rehbock, Jährling“), Zusammenfassung mit Datum nur wenn nicht heute (Forms.swift);
// Abschnittsköpfe überall in Satzschreibung (JagdKarteApp.swift `.textCase(nil)`);
// Strecke: Teilen als Symbol-Menü oben rechts in der Kopfzeile, keine schwebende Leiste (LogView.swift);
// Karte: Vorgabe Standard mit gedämpften Farben statt Hybrid (MapScreen.swift), Sitz-Namen frei mit hellem Schein (Support.swift FacilityPin);
// Plus-Menü: eine Karte mit 4 gleichwertigen Zeilen, Blatt 400 pt hoch (RootView.swift EntryMenu);
// Ansitz: Titel „Ansitz“, „Bester Sitz“, „Weitere Sitze“ (strings_gen.py).
// Quellen: Sources/Recipe.swift (Farben, Radius 20), Sources/Fonts.swift (Schriftrollen), Sources/Views/*.swift (Aufbau),
// Sources/Game.swift (Namen, Wahlfelder), PhotoCore TabShell `.dock` (Menüleiste), PremiumMetrics (Abstände 16/8/12/24, Knopfhöhe 50).
// Ersatzschrift: Inter statt SF Pro (SF ist unter Linux nicht vorhanden); große Zahlen Inter Light statt SF Pro Rounded Light.
// Aufruf: node screens.js  → bilder/1-karte.png … 6-ich.png (390×844 @2x) und bilder/alle.png.
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');

const D = JSON.parse(fs.readFileSync(path.join(__dirname, 'screens.json'), 'utf8'));

// ---------- Farben aus Recipe.swift (helles Erscheinungsbild) und iOS-Systemfarben ----------
const C = {
  signal: '#FFC700', signalTint: '#FFF7D6', ink: '#111214', onInk: '#FFFFFF', hairline: '#ECEDF0',
  good: '#00472E', borderline: '#A26800', bad: '#AD0A22',
  grouped: '#F2F2F7', card: '#FFFFFF', label: '#000000', secondary: 'rgba(60,60,67,0.6)', tertiaryLabel: 'rgba(60,60,67,0.3)',
  separator: 'rgba(60,60,67,0.29)', fill3: 'rgba(118,118,128,0.12)', readableSecondary: '#55555C'
};

// ---------- Windlogik aus Game.swift ----------
const DIRS = ['n', 'ne', 'e', 'se', 's', 'sw', 'w', 'nw'];
const DIR_DE = { n: 'N', ne: 'NO', e: 'O', se: 'SO', s: 'S', sw: 'SW', w: 'W', nw: 'NW' };
const deg = d => DIRS.indexOf(d) * 45;
const scentDeg = d => (deg(d) + 180) % 360;
const steps = (a, b) => { const x = Math.abs(DIRS.indexOf(a) - DIRS.indexOf(b)) % 8; return Math.min(x, 8 - x); };
function rate(wind, good) {
  if (!wind || !good.length) return 'unknown';
  const best = Math.min(...good.map(g => steps(g, wind)));
  return best === 0 ? 'good' : best === 1 ? 'borderline' : 'bad';
}
const FIT_DE = { good: 'passt', borderline: 'knapp', bad: 'heute nicht', unknown: 'offen' };
const FIT_ORDER = { good: 0, borderline: 1, bad: 2, unknown: 3 };
const fitColor = f => ({ good: C.good, borderline: C.borderline, bad: C.bad, unknown: C.secondary })[f];
const WIND = D.wind.dir;
const seats = D.einrichtungen.filter(f => f.seat).map(f => ({ ...f, fit: rate(WIND, f.good) }))
  .sort((a, b) => FIT_ORDER[a.fit] - FIT_ORDER[b.fit] || a.name.localeCompare(b.name));
const goodList = f => f.good.map(g => DIR_DE[g]).join(', ');
function reason(f) {
  if (!f.good.length) return 'Gute Windrichtungen fehlen noch';
  switch (f.fit) {
    case 'good': return `Wind ${DIR_DE[WIND]} passt (gut bei ${goodList(f)})`;
    case 'borderline': return `Knapp daneben, gut bei ${goodList(f)}`;
    case 'bad': return `Geruch zieht nach ${DIR_DE[DIRS[Math.round(scentDeg(WIND) / 45) % 8]]} (gut bei ${goodList(f)})`;
    default: return `Gute Windrichtungen: ${goodList(f)}`;
  }
}

// ---------- Linien-Symbole (SF-Symbol-artig, 24er Raster) ----------
const P = {
  'map': `<path d="M3 6.6 9 4l6 2.6L21 4v13.4L15 20l-6-2.6L3 20z"/><path d="M9 4v13.4M15 6.6V20"/>`,
  'map.fill': `<path d="M3 6.6 9 4l6 2.6L21 4v13.4L15 20l-6-2.6L3 20z" fill="currentColor"/><path d="M9 4.6v12.4M15 7.2v12.2" stroke="#fff" stroke-width="1.3"/>`,
  'list.bullet': `<circle cx="4.6" cy="6" r="1.3" fill="currentColor" stroke="none"/><circle cx="4.6" cy="12" r="1.3" fill="currentColor" stroke="none"/><circle cx="4.6" cy="18" r="1.3" fill="currentColor" stroke="none"/><path d="M9 6h11.5M9 12h11.5M9 18h11.5"/>`,
  'binoculars': `<path d="M3.2 14.5 5.4 6.2a2 2 0 0 1 1.9-1.5h1.4A1.8 1.8 0 0 1 10.5 6.5V15"/><path d="M20.8 14.5 18.6 6.2a2 2 0 0 0-1.9-1.5h-1.4a1.8 1.8 0 0 0-1.8 1.8V15"/><circle cx="6.6" cy="15.6" r="3.9"/><circle cx="17.4" cy="15.6" r="3.9"/><path d="M10.5 10.6h3"/>`,
  'binoculars.fill': `<path d="M3.2 14.5 5.4 6.2a2 2 0 0 1 1.9-1.5h1.4A1.8 1.8 0 0 1 10.5 6.5V15M20.8 14.5 18.6 6.2a2 2 0 0 0-1.9-1.5h-1.4a1.8 1.8 0 0 0-1.8 1.8V15" fill="currentColor"/><circle cx="6.6" cy="15.6" r="3.9" fill="currentColor"/><circle cx="17.4" cy="15.6" r="3.9" fill="currentColor"/><path d="M10.5 10.6h3"/>`,
  'person': `<circle cx="12" cy="7.8" r="3.9"/><path d="M4.2 20.2c.4-3.9 3.6-6.4 7.8-6.4s7.4 2.5 7.8 6.4z"/>`,
  'person.fill': `<circle cx="12" cy="7.8" r="3.9" fill="currentColor"/><path d="M4.2 20.2c.4-3.9 3.6-6.4 7.8-6.4s7.4 2.5 7.8 6.4z" fill="currentColor"/>`,
  'plus': `<path d="M12 4.5v15M4.5 12h15"/>`,
  'minus': `<path d="M5 12h14"/>`,
  'wind': `<path d="M3 8.5h10.5a3 3 0 1 0-3-3"/><path d="M3 12.5h15a3 3 0 1 1-3 3"/><path d="M3 16.5h7"/>`,
  'mappin.and.ellipse': `<path d="M12 3a4.8 4.8 0 0 1 4.8 4.8c0 3.4-4.8 9-4.8 9s-4.8-5.6-4.8-9A4.8 4.8 0 0 1 12 3z"/><circle cx="12" cy="7.8" r="1.6"/><ellipse cx="12" cy="18.6" rx="7.5" ry="2.6"/>`,
  'chevron.down': `<path d="m6.5 9.5 5.5 5.5 5.5-5.5"/>`,
  'chevron.right': `<path d="m9.5 6 6 6-6 6"/>`,
  'chevron.up.chevron.down': `<path d="m8 9.5 4-4 4 4M8 14.5l4 4 4-4"/>`,
  'square.3.layers.3d': `<path d="M12 3.5 20.5 8 12 12.5 3.5 8z"/><path d="m3.5 12 8.5 4.5 8.5-4.5"/><path d="m3.5 16 8.5 4.5 8.5-4.5"/>`,
  'scope': `<circle cx="12" cy="12" r="7.6"/><path d="M12 2.6v5M12 16.4v5M2.6 12h5M16.4 12h5"/><circle cx="12" cy="12" r="1" fill="currentColor"/>`,
  'eye': `<path d="M2.4 12S6 5.8 12 5.8 21.6 12 21.6 12 18 18.2 12 18.2 2.4 12 2.4 12z"/><circle cx="12" cy="12" r="3.2"/>`,
  'eye.fill': `<path d="M2.4 12S6 5.8 12 5.8 21.6 12 21.6 12 18 18.2 12 18.2 2.4 12 2.4 12z" fill="currentColor"/><circle cx="12" cy="12" r="3" fill="#111214" stroke="none"/>`,
  'chair.lounge': `<path d="M5.5 4.5 9 13.5h9.5"/><path d="M7.2 9.2h5"/><path d="m9 13.5-2.6 6M17.5 13.5l2 6"/><path d="M12.5 13.5 11 19.5"/>`,
  'house.lodge': `<path d="m2.8 11.4 9.2-7 9.2 7"/><path d="M5.2 9.6V20h13.6V9.6"/><path d="M10 20v-5.2h4V20"/>`,
  'circle.grid.cross': `<circle cx="12" cy="12" r="8.4"/><path d="M12 3.6v16.8M3.6 12h16.8"/><circle cx="7.8" cy="7.8" r="1" fill="currentColor"/><circle cx="16.2" cy="7.8" r="1" fill="currentColor"/><circle cx="7.8" cy="16.2" r="1" fill="currentColor"/><circle cx="16.2" cy="16.2" r="1" fill="currentColor"/>`,
  'video': `<rect x="2.8" y="6.6" width="12.6" height="10.8" rx="2.4"/><path d="m15.4 10.6 5.8-3.4v9.6l-5.8-3.4z"/>`,
  'pencil.and.outline': `<path d="M14.6 3.8 18.2 7.4 9 16.6H5.4V13z"/><path d="m12.6 5.8 3.6 3.6"/><path d="M3.5 20.4c2.6-1.4 4.6 1.2 7.6 0s5.2-1.3 9.4 0"/>`,
  'checkmark': `<path d="m5 12.6 4.6 4.6L19.4 7"/>`,
  'xmark': `<path d="m6 6 12 12M18 6 6 18"/>`,
  'calendar': `<rect x="3.2" y="5" width="17.6" height="15.6" rx="3"/><path d="M3.2 9.8h17.6M8 3v4M16 3v4"/>`,
  'line.3.horizontal.decrease.circle': `<circle cx="12" cy="12" r="9.2"/><path d="M7.2 9h9.6M9 12.4h6M10.8 15.8h2.4"/>`,
  'square.and.arrow.up': `<path d="M8.6 9.6H6.4a1.4 1.4 0 0 0-1.4 1.4v8.4a1.4 1.4 0 0 0 1.4 1.4h11.2a1.4 1.4 0 0 0 1.4-1.4V11a1.4 1.4 0 0 0-1.4-1.4h-2.2"/><path d="M12 14.6V3.4M8.4 6.8 12 3.2l3.6 3.6"/>`,
  'square.and.arrow.down': `<path d="M8.6 9.6H6.4a1.4 1.4 0 0 0-1.4 1.4v8.4a1.4 1.4 0 0 0 1.4 1.4h11.2a1.4 1.4 0 0 0 1.4-1.4V11a1.4 1.4 0 0 0-1.4-1.4h-2.2"/><path d="M12 3.4v11.2M8.4 11.2l3.6 3.6 3.6-3.6"/>`,
  'lock': `<rect x="5.2" y="10.6" width="13.6" height="10" rx="2.2" fill="currentColor"/><path d="M8.2 10.6V7.8a3.8 3.8 0 0 1 7.6 0v2.8"/>`,
  'camera': `<path d="M3.2 8.6a1.6 1.6 0 0 1 1.6-1.6h2.8l1.6-2.4h5.6l1.6 2.4h2.8a1.6 1.6 0 0 1 1.6 1.6v9.8a1.6 1.6 0 0 1-1.6 1.6H4.8a1.6 1.6 0 0 1-1.6-1.6z"/><circle cx="12" cy="13.2" r="3.6"/>`,
  'location.north.fill': `<path d="M12 2 19.6 21.2 12 16 4.4 21.2z" fill="currentColor"/>`,
  'arrow.up': `<path d="M12 20V4.5M5.5 11 12 4.5l6.5 6.5"/>`,
  'moon.circle': `<circle cx="12" cy="12" r="9.2"/><path d="M13.6 6.6a5.6 5.6 0 1 0 3.8 9.4 4.6 4.6 0 0 1-3.8-9.4z"/>`,
  'star': `<path d="m12 3.6 2.6 5.4 5.8.8-4.2 4.1 1 5.8L12 17l-5.2 2.7 1-5.8-4.2-4.1 5.8-.8z"/>`,
  'hand.raised': `<path d="M8.4 12.2V5.6a1.4 1.4 0 0 1 2.8 0v5.2M11.2 10.4V4.2a1.4 1.4 0 0 1 2.8 0v6.2M14 10.6V5.4a1.4 1.4 0 0 1 2.8 0v8.2c0 4-2.4 6.8-6 6.8-2.6 0-4-1.4-5.4-3.6l-2-3.4a1.3 1.3 0 0 1 2.2-1.4l1.6 2.2V7.6a1.4 1.4 0 0 1 2.8 0"/>`,
  'questionmark.circle': `<circle cx="12" cy="12" r="9.2"/><path d="M9.4 9.4a2.7 2.7 0 1 1 3.9 2.4c-.8.4-1.3 1-1.3 1.9v.5"/><circle cx="12" cy="17" r=".9" fill="currentColor" stroke="none"/>`
};
function ic(name, { s = 24, c = 'currentColor', w = 1.7, st = '' } = {}) {
  return `<svg width="${s}" height="${s}" viewBox="0 0 24 24" fill="none" stroke="${c}" color="${c}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round" style="flex:none;display:block;${st}">${P[name]}</svg>`;
}

// ---------- Wind-Kompass (Support.swift WindCompass, Canvas 1:1 übertragen) ----------
function compass(good, wind, size) {
  const fit = rate(wind, good);
  const c = size / 2, r = size / 2 - 1;
  const pt = (a, rad) => [c + Math.cos(a) * rad, c + Math.sin(a) * rad];
  let out = `<circle cx="${c}" cy="${c}" r="${r}" fill="#fff"/>`;
  for (const d of good) {
    const a0 = (deg(d) - 22.5 - 90) * Math.PI / 180, a1 = (deg(d) + 22.5 - 90) * Math.PI / 180;
    const [x0, y0] = pt(a0, r), [x1, y1] = pt(a1, r);
    const col = fitColor(fit === 'unknown' ? 'good' : fit);
    out += `<path d="M${c} ${c}L${x0.toFixed(2)} ${y0.toFixed(2)}A${r} ${r} 0 0 1 ${x1.toFixed(2)} ${y1.toFixed(2)}Z" fill="${col}" fill-opacity="${d === wind ? 0.9 : 0.28}"/>`;
  }
  out += `<circle cx="${c}" cy="${c}" r="${r}" fill="none" stroke="${C.hairline}" stroke-width="1"/>`;
  // Nordstrich nur bei kleiner Scheibe (r < 40); die große trägt „N“ statt Strich
  if (r < 40) out += `<path d="M${c} ${c - r}V${c - r + r * 0.25}" stroke="${C.secondary}" stroke-width="${Math.max(1, r * 0.02)}"/>`;
  // Runde 4, Nr. 4 / v7-Korrektur: ab r ≥ 40 Himmelsrichtungen N/O/S/W bei 0,78 r, Schrift max(10, r·0,16) fett, Primärfarbe
  if (r >= 40) for (const d of ['n', 'e', 's', 'w']) {
    const a = (deg(d) - 90) * Math.PI / 180, [x, y] = pt(a, r * 0.78);
    out += `<text x="${x.toFixed(2)}" y="${y.toFixed(2)}" text-anchor="middle" dominant-baseline="central" font-family="Inter" font-size="${Math.max(10, r * 0.16).toFixed(2)}" font-weight="700" fill="${C.label}">${DIR_DE[d]}</text>`;
  }
  if (wind) {
    const a = (scentDeg(wind) - 90) * Math.PI / 180;
    const tip = pt(a, r * 0.8), tail = [c - Math.cos(a) * r * 0.55, c - Math.sin(a) * r * 0.55];
    const rr = r * 0.32, l = a + Math.PI * 0.82, l2 = a - Math.PI * 0.82;
    out += `<path d="M${tail[0].toFixed(2)} ${tail[1].toFixed(2)}L${tip[0].toFixed(2)} ${tip[1].toFixed(2)}" stroke="${C.ink}" stroke-width="${Math.max(2, r * 0.05)}" stroke-linecap="round"/>`;
    out += `<path d="M${tip[0].toFixed(2)} ${tip[1].toFixed(2)}L${(tip[0] + Math.cos(l) * rr).toFixed(2)} ${(tip[1] + Math.sin(l) * rr).toFixed(2)}L${(tip[0] + Math.cos(l2) * rr).toFixed(2)} ${(tip[1] + Math.sin(l2) * rr).toFixed(2)}Z" fill="${C.ink}"/>`;
  }
  return `<svg width="${size}" height="${size}" style="flex:none;display:block">${out}</svg>`;
}

// ---------- Gemeinsame Bausteine ----------
const css = `*{box-sizing:border-box}
body{margin:0;font-family:"Inter",system-ui,sans-serif;color:#000;-webkit-font-smoothing:antialiased;font-feature-settings:"cv11","ss01"}
.ph{width:390px;height:844px;position:relative;overflow:hidden;background:${C.grouped};flex:none}
.body{font-size:17px;line-height:22px;letter-spacing:-.25px}
.strong{font-size:17px;line-height:22px;font-weight:600;letter-spacing:-.3px}
.note{font-size:13px;line-height:18px;letter-spacing:-.05px}
.sec{color:${C.secondary}}
.fig{font-weight:300;letter-spacing:-.6px;font-variant-numeric:tabular-nums}
.card{background:#fff;border:1px solid ${C.hairline};border-radius:20px;box-shadow:0 4px 8px rgba(0,0,0,.05)}
.mat{background:rgba(255,255,255,.78);backdrop-filter:blur(24px) saturate(1.6);-webkit-backdrop-filter:blur(24px) saturate(1.6)}
.sb{position:absolute;top:0;left:0;right:0;height:47px;display:flex;align-items:center;justify-content:space-between;padding:4px 26px 0 44px;z-index:50}
.sb .t{font-size:17px;font-weight:600;letter-spacing:-.3px;width:54px;text-align:center}
.home{position:absolute;bottom:8px;left:50%;width:134px;height:5px;margin-left:-67px;border-radius:3px;background:#000;z-index:60}
.ltitle{font-size:34px;line-height:41px;font-weight:700;letter-spacing:.2px;padding:0 16px}
.navrow{height:44px;display:flex;align-items:center;justify-content:space-between;padding:0 16px}
.grp{margin:0 16px;background:#fff;border-radius:10px;overflow:hidden}
.row{min-height:44px;display:flex;align-items:center;gap:8px;padding:11px 16px;position:relative}
.row+.row::before{content:"";position:absolute;top:0;left:16px;right:0;height:.5px;background:${C.separator}}
.row.ico+.row.ico::before{left:50px}
.hdr{font-size:13px;line-height:18px;color:${C.secondary};padding:0 32px 7px;letter-spacing:-.05px}
.ftr{font-size:13px;line-height:18px;color:${C.secondary};padding:7px 32px 0;letter-spacing:-.05px}
.seg{display:flex;height:32px;background:${C.fill3};border-radius:9px;padding:2px;gap:0}
.seg div{flex:1;display:flex;align-items:center;justify-content:center;font-size:13px;font-weight:500;border-radius:7px;white-space:nowrap;position:relative}
.seg div.on{background:#fff;font-weight:600;box-shadow:0 3px 8px rgba(0,0,0,.12),0 0 0 .5px rgba(0,0,0,.04)}
.seg div+div:not(.on):not(.after-on)::before{content:"";position:absolute;left:0;top:7px;bottom:7px;width:1px;background:rgba(60,60,67,.18)}
.chip{height:44px;display:inline-flex;align-items:center;gap:6px;padding:0 14px;border-radius:22px;font-size:17px;font-weight:600;letter-spacing:-.3px;white-space:nowrap}
.btnP{height:50px;border-radius:25px;background:${C.ink};color:#fff;display:flex;align-items:center;justify-content:center;gap:8px;font-size:17px;font-weight:600;letter-spacing:-.3px;padding:0 16px;text-align:center}
.btnS{height:50px;border-radius:25px;background:${C.fill3};color:#000;display:flex;align-items:center;justify-content:center;gap:8px;font-size:17px;font-weight:600;letter-spacing:-.3px;padding:0 16px;text-align:center}
.pillv{background:${C.fill3};border-radius:7px;padding:6px 11px;font-size:17px;line-height:22px;letter-spacing:-.25px;white-space:nowrap}
.fit{white-space:nowrap;overflow:hidden}`;

function statusBar(color = '#000') {
  const bars = [4, 6.5, 9, 11.5].map((h, i) => `<rect x="${i * 4.6}" y="${12 - h}" width="3" height="${h}" rx="1" fill="${color}"/>`).join('');
  const wifi = `<svg width="17" height="12" viewBox="0 0 17 12"><path d="M8.5 2.2c2.5 0 4.8 1 6.5 2.6l1.2-1.2A10.8 10.8 0 0 0 8.5.5 10.8 10.8 0 0 0 .8 3.6L2 4.8a9.2 9.2 0 0 1 6.5-2.6z" fill="${color}"/><path d="M8.5 5.6c1.6 0 3 .6 4.1 1.6l1.2-1.2a7.4 7.4 0 0 0-10.6 0l1.2 1.2c1.1-1 2.5-1.6 4.1-1.6z" fill="${color}"/><path d="m8.5 11.4 2.4-2.4a3.4 3.4 0 0 0-4.8 0z" fill="${color}"/></svg>`;
  const batt = `<svg width="27" height="13" viewBox="0 0 27 13"><rect x=".5" y=".5" width="23" height="12" rx="3.8" fill="none" stroke="${color}" stroke-opacity=".38"/><rect x="2" y="2" width="16.5" height="9" rx="2.4" fill="${color}"/><path d="M25 4.4v4.2c.8-.3 1.4-1.1 1.4-2.1s-.6-1.8-1.4-2.1z" fill="${color}" fill-opacity=".4"/></svg>`;
  return `<div class="sb" style="color:${color}"><span class="t">${D.uhrzeit}</span><span style="display:flex;gap:6px;align-items:center"><svg width="18" height="12">${bars}</svg>${wifi}${batt}</span></div>`;
}

// Menüleiste `.dock`: Karte · Strecke · [+] · Ansitz · Ich; gewählt = gefülltes Symbol in Tinte, sonst #55555C.
function tabBar(on) {
  const tabs = [['map', 'Karte', 'map'], ['log', 'Strecke', 'list.bullet'], null, ['sit', 'Ansitz', 'binoculars'], ['me', 'Ich', 'person']];
  const filled = { map: 'map.fill', binoculars: 'binoculars.fill', person: 'person.fill', 'list.bullet': 'list.bullet' };
  const cells = tabs.map(t => {
    if (!t) return `<div style="flex:1;display:flex;justify-content:center;height:48px;align-items:center"><div style="width:64px;height:64px;border-radius:32px;background:${C.ink};display:flex;align-items:center;justify-content:center;transform:translateY(-14px)">${ic('plus', { s: 26, c: '#fff', w: 2.6 })}</div></div>`;
    const sel = t[0] === on;
    const col = sel ? C.ink : C.readableSecondary;
    return `<div style="flex:1;height:48px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:4px;color:${col}">${ic(sel ? filled[t[2]] : t[2], { s: 25, c: col, w: sel ? 2 : 1.6 })}<span style="font-size:11px;line-height:13px;font-weight:500;letter-spacing:.05px">${t[1]}</span></div>`;
  }).join('');
  return `<div style="position:absolute;left:0;right:0;bottom:0;height:90px;background:#fff;border-top:.5px solid ${C.separator};z-index:40"><div style="display:flex;padding:8px 8px 0">${cells}</div></div><div class="home"></div>`;
}

// ---------- Karte Standard, gedämpft (MapScreen: Vorgabe `.standard(elevation: .realistic, emphasis: .muted)`) ----------
// Hell und ruhig wie eine Wanderkarte: blasses Grün für Wald, fast weißes Offenland, weiße Straßen mit grauer Kante,
// blasses Blau für Wasser, graue Ortsnamen mit weißem Schein, leichte Geländeschattierung (realistic elevation).
function mapLayer(h = 754) {
  const g = D.revier.grenze.map(p => p.join(',')).join(' ');
  const lab = (x, y, t, o = {}) => `<text x="${x}" y="${y}" font-family="Inter" font-size="${o.s || 11}" font-weight="${o.w || 500}" fill="${o.c || '#8A8A86'}" stroke="#fff" stroke-opacity=".9" stroke-width="2.6" paint-order="stroke" letter-spacing="${o.ls || 0}" ${o.rot ? `transform="rotate(${o.rot} ${x} ${y})"` : ''} text-anchor="${o.a || 'start'}">${t}</text>`;
  return `<svg width="390" height="${h}" style="position:absolute;top:0;left:0">
<defs>
 <filter id="relief" x="0" y="0" width="100%" height="100%"><feTurbulence type="fractalNoise" baseFrequency=".008" numOctaves="3" seed="5"/><feColorMatrix values="0 0 0 0 .45  0 0 0 0 .45  0 0 0 0 .42  0 0 0 -2.4 1.25"/></filter>
</defs>
<rect width="390" height="${h}" fill="#F3F2EE"/>
<!-- Wald (gedämpftes Grün) -->
<path d="M-10 250C40 244 120 220 190 206L226 232 244 300 300 330 360 300 400 288V540L330 560 262 600 206 630 120 572 40 580-10 592Z" fill="#DCE6D2"/>
<path d="M226 40 300 30 330 70 300 120 240 128 210 90Z" fill="#DCE6D2"/>
<path d="M-10 690 60 668 120 700 110 ${h}H-10Z" fill="#DCE6D2"/>
<!-- Wiese/Offenland leicht abgesetzt -->
<path d="M262 410 340 398 352 450 304 528 252 500Z" fill="#E6EDDD"/>
<path d="M90 300 150 290 170 340 120 360 80 340Z" fill="#E6EDDD"/>
<rect width="390" height="${h}" filter="url(#relief)" opacity=".22"/>
<!-- Wasser -->
<path d="M-6 690C90 660 160 702 232 652S330 600 396 622" stroke="#C6D8E4" stroke-width="5" fill="none" stroke-linecap="round"/>
<path d="M300 92c14-6 30-2 34 10s-8 22-22 22-26-6-26-14 4-14 14-18z" fill="#C6D8E4"/>
<!-- Straßen: Landstraße weiß mit grauer Kante, Wege dünn -->
<path d="M-10 276C80 262 150 232 216 208S330 168 400 150" stroke="#D9D7D0" stroke-width="7.5" fill="none"/>
<path d="M-10 276C80 262 150 232 216 208S330 168 400 150" stroke="#FFFFFF" stroke-width="5.5" fill="none"/>
<path d="M150 -10C160 60 176 140 196 212" stroke="#D9D7D0" stroke-width="5" fill="none"/>
<path d="M150 -10C160 60 176 140 196 212" stroke="#FFFFFF" stroke-width="3.5" fill="none"/>
<path d="M62 566C140 486 196 424 258 384S318 300 338 262" stroke="#FFFFFF" stroke-width="2" fill="none" stroke-dasharray="1 0"/>
<path d="M20 430C80 420 140 446 200 470S300 480 380 470" stroke="#FFFFFF" stroke-width="1.6" fill="none"/>
<path d="M230 760C236 700 250 650 262 612" stroke="#FFFFFF" stroke-width="1.6" fill="none"/>
<!-- Ortschaft unten links, außerhalb des Reviers -->
<g fill="#E4E2DC"><rect x="8" y="616" width="14" height="10" rx="1.5"/><rect x="28" y="610" width="12" height="11" rx="1.5"/><rect x="46" y="618" width="16" height="10" rx="1.5"/><rect x="14" y="634" width="12" height="9" rx="1.5"/><rect x="34" y="630" width="14" height="10" rx="1.5"/><rect x="56" y="636" width="12" height="9" rx="1.5"/></g>
${lab(10, 662, 'Lindenau', { s: 13, w: 600, c: '#6E6E6A' })}
${lab(110, 704, 'Mühlbach', { s: 11, w: 500, c: '#6F93AB', rot: -6 })}
${lab(150, 620, 'Eichwald', { s: 12, w: 500, c: '#7F9673', ls: 1.2 })}
<polygon points="${g}" fill="${C.signal}" fill-opacity=".08" stroke="${C.signal}" stroke-width="3" stroke-dasharray="9 6" stroke-linejoin="round"/>
</svg>`;
}
function entryDot([x, y], kind) {
  const bg = kind === 'harvest' ? C.signal : C.ink, fg = kind === 'harvest' ? C.ink : '#fff';
  return `<div style="position:absolute;left:${x - 11}px;top:${y - 11}px;width:22px;height:22px;border-radius:11px;background:${bg};border:2px solid #fff;display:flex;align-items:center;justify-content:center">${ic(kind === 'harvest' ? 'xmark' : 'eye', { s: 12, c: fg, w: 3 })}</div>`;
}
const KIND_SYM = { pulpit: 'house.lodge', highSeat: 'chair.lounge', bait: 'circle.grid.cross', camera: 'video' };
function pin(f) {
  const fit = f.seat ? rate(WIND, f.good) : 'unknown';
  const col = f.seat ? fitColor(fit) : C.ink;
  const [x, y] = f.at;
  const arrow = f.seat ? `<div style="position:absolute;left:0;top:0;width:30px;height:30px;transform:rotate(${scentDeg(WIND)}deg)"><div style="position:absolute;left:7px;top:-17px">${ic('arrow.up', { s: 16, c: col, w: 3 })}</div></div>` : '';
  return `<div style="position:absolute;left:${x - 15}px;top:${y - 15}px;width:30px;height:30px">${arrow}<div style="position:absolute;inset:0;background:#fff;border:2.5px solid ${col};border-radius:8px;display:flex;align-items:center;justify-content:center">${ic(KIND_SYM[f.kind], { s: 17, c: col, w: 2.1 })}</div>
<div style="position:absolute;top:32px;left:50%;transform:translateX(-50%);white-space:nowrap;font-size:11px;line-height:14px;font-weight:700;color:#000;text-shadow:.8px .8px 0 #fff,-.8px -.8px 0 #fff,0 0 2px rgba(255,255,255,.9),0 0 2px rgba(255,255,255,.9)">${f.name}</div></div>`;
}

// Kopfzeile + Wind-Kopf + Sitz-Reihe der Karte (MapScreen.topBar, windHead, seatStrip)
function mapScreen() {
  const harvestDots = D.strecke.map(h => entryDot(h.at, 'harvest')).join('');
  const seenDots = D.sichtungen.map(p => entryDot(p, 'seen')).join('');
  const pins = D.einrichtungen.map(pin).join('');
  const strip = seats.map(f => `<div class="card" style="flex:none;display:flex;align-items:center;gap:10px;padding:10px 14px;min-width:120px;min-height:56px">${compass(f.good, WIND, 32)}<div><div class="strong" style="white-space:nowrap">${f.name}</div><div class="note sec">${FIT_DE[f.fit]}</div></div></div>`).join('');
  const good = seats.filter(s => s.fit === 'good').length;
  return `<div style="position:absolute;left:0;top:0;width:390px;height:754px;overflow:hidden">${mapLayer()}${harvestDots}${seenDots}${pins}</div>
${statusBar()}
<div style="position:absolute;top:55px;left:16px;right:16px;display:flex;align-items:center;gap:8px;z-index:5">
  <div class="mat" style="height:44px;border-radius:22px;display:flex;align-items:center;gap:8px;padding:0 14px">${ic('mappin.and.ellipse', { s: 21, c: '#000', w: 1.8 })}<span class="strong">${D.revier.name}</span>${ic('chevron.down', { s: 14, c: '#000', w: 2.4 })}</div>
  <div style="flex:1"></div>
  <div class="mat" style="width:44px;height:44px;border-radius:22px;display:flex;align-items:center;justify-content:center">${ic('square.3.layers.3d', { s: 23, c: '#000', w: 1.7 })}</div>
</div>
<div class="card" style="position:absolute;top:107px;left:16px;right:16px;padding:12px;display:flex;align-items:center;gap:12px;z-index:5">
  <div style="width:44px;height:44px;border-radius:22px;background:${C.signal};display:flex;align-items:center;justify-content:center">${ic('wind', { s: 23, c: C.ink, w: 2.1 })}</div>
  <div style="min-width:0;flex:1"><div class="fit1" data-min=".7" style="font-size:20px;line-height:25px;font-weight:600;letter-spacing:-.35px">${DIR_DE[WIND]} ${D.wind.strength} · ${good === 0 ? 'Heute passt kein Sitz' : good === 1 ? '1 Sitz passt heute' : good + ' Sitze passen heute'}</div><div class="note sec" style="margin-top:2px">Büchsenlicht bis ${D.licht.dusk}</div></div>
</div>
<div style="position:absolute;left:16px;right:16px;top:676px;height:70px;overflow:hidden;z-index:5;-webkit-mask-image:linear-gradient(90deg,transparent 0,#000 4%,#000 96%,transparent 100%)">
  <div style="display:flex;gap:8px;padding:4px 12px">${strip}</div>
</div>`;
}

// ---------- 1 Karte ----------
const S = {};
S['1-karte'] = () => mapScreen() + tabBar('map');

// ---------- 2 Plus-Menü (EntryMenu im Blatt, Höhe .height(400), Hintergrund .regularMaterial) ----------
// Runde 5, Nr. 2: eine Karte mit vier gleichwertigen Zeilen: Kreis 40 pt (Abschuss Signalgelb, sonst tertiarySystemFill),
// Titel bodyStrong, Untertitel note einzeilig, Chevron tertiär; Trennlinie ab 70 pt; Zeilenabstand innen 16/12.
S['2-plus'] = () => {
  const kinds = [['scope', 'Abschuss', 'Ort, Zeit und Sitz werden übernommen', true], ['eye', 'Sichtung', 'Wild gesehen: Art, Anzahl, Uhrzeit'],
    ['chair.lounge', 'Einrichtung', 'Hochsitz, Kanzel, Kirrung, Wildkamera …'], ['pencil.and.outline', 'Revier zeichnen', 'Grenze Punkt für Punkt auf der Karte']];
  const rows = kinds.map(([sym, t, d, hl], i) => `<div style="display:flex;align-items:center;gap:14px;padding:12px 16px;position:relative">
    <div style="width:40px;height:40px;border-radius:20px;flex:none;background:${hl ? C.signal : C.fill3};display:flex;align-items:center;justify-content:center">${ic(sym, { s: 21, c: C.ink, w: 2.1 })}</div>
    <div style="flex:1;min-width:0"><div class="strong">${t}</div><div class="note sec fit1" style="margin-top:2px">${d}</div></div>
    ${ic('chevron.right', { s: 15, c: C.tertiaryLabel, w: 2.6 })}
    ${i < 3 ? `<div style="position:absolute;left:70px;right:0;bottom:0;height:.5px;background:${C.separator}"></div>` : ''}</div>`).join('');
  return `${mapScreen()}${tabBar('map')}
<div style="position:absolute;inset:0;background:rgba(0,0,0,.18);z-index:70"></div>
<div class="mat" style="position:absolute;left:0;right:0;top:444px;bottom:0;border-radius:12px 12px 0 0;z-index:80;background:rgba(246,246,248,.9);backdrop-filter:blur(40px) saturate(1.8);-webkit-backdrop-filter:blur(40px) saturate(1.8)">
  <div style="position:absolute;top:5px;left:50%;margin-left:-18px;width:36px;height:5px;border-radius:3px;background:rgba(60,60,67,.3)"></div>
  <div style="padding:16px;display:flex;flex-direction:column;gap:12px">
    <div style="display:flex;align-items:center;justify-content:space-between;height:32px"><span style="font-size:22px;font-weight:600;letter-spacing:-.4px">Eintragen</span><div style="width:32px;height:32px;border-radius:16px;background:${C.fill3};display:flex;align-items:center;justify-content:center">${ic('xmark', { s: 15, c: C.secondary, w: 2.4 })}</div></div>
    <div class="card" style="overflow:hidden">${rows}</div>
  </div>
  <div class="home"></div>
</div>`;
};

// GameName.choices (Game.swift) für Rehwild: gleicher Name über Geschlechter → Geschlecht offen; gleicher Name über Alter → „, Altersklasse“
function gameChoices() {
  const name = (sex, age) => age === 'young' ? 'Rehkitz' : sex === 'male' ? 'Rehbock' : age === 'yearling' ? 'Schmalreh' : 'Ricke';
  const AGE = { young: 'Kitz/Kalb', yearling: 'Jährling', adult: 'mehrjährig' };
  const raw = [];
  for (const age of ['young', 'yearling', 'adult']) for (const sex of ['male', 'female']) {
    const n = name(sex, age), i = raw.findIndex(r => r.age === age && r.n === n);
    if (i >= 0) raw[i].sex = 'unknown'; else raw.push({ sex, age, n });
  }
  return raw.map(r => ({ ...r, title: raw.some(o => o.n === r.n && o.age !== r.age) ? `${r.n}, ${AGE[r.age]}` : r.n }));
}

// ---------- 3 Abschuss eintragen (HarvestForm: Form im großen Blatt, „Abschuss sichern“ unten) ----------
// Überschrift = Titel des gewählten Wahlfelds (GameName.choices), Zusammenfassung: heute nur Uhrzeit, sonst Datum + Uhrzeit.
S['3-abschuss'] = () => {
  const quick = ['Rehwild', 'Schwarzwild', 'Fuchs', 'Rotwild', 'Damwild', 'Feldhase', 'Mehr …'];
  // SelectChip (Support.swift): ausgewählt = Akzent 22 % + 1,5er Rand + Haken, sonst nur feine Linie
  const chip = (q, on) => on
    ? `<span class="chip" style="background:rgba(17,18,20,.22);box-shadow:inset 0 0 0 1.5px ${C.ink}">${ic('checkmark', { s: 14, c: '#000', w: 3 })}${q}</span>`
    : `<span class="chip" style="box-shadow:inset 0 0 0 .75px ${C.separator}">${q}</span>`;
  const chips = quick.map((q, i) => chip(q, i === 0)).join('');
  // GameName.choices(.reh) bei Voreinstellung sex = .male, age = .yearling
  const choices = gameChoices();
  const stueck = choices.map(c => chip(c.title, c.sex === 'male' && c.age === 'yearling')).join('');
  const stepper = `<div style="display:flex;height:32px;width:94px;background:${C.fill3};border-radius:8px;align-items:center;flex:none"><div style="flex:1;display:flex;justify-content:center">${ic('minus', { s: 18, c: '#000', w: 2 })}</div><div style="width:1px;height:18px;background:rgba(60,60,67,.25)"></div><div style="flex:1;display:flex;justify-content:center">${ic('plus', { s: 18, c: '#000', w: 2 })}</div></div>`;
  return `<div style="position:absolute;inset:0;background:#000"></div>
<div style="position:absolute;left:0;top:0;width:390px;height:844px;transform:translateY(47px) scale(.92);transform-origin:top center;border-radius:12px;overflow:hidden;filter:brightness(.62)">${mapScreen()}${tabBar('map')}</div>
${statusBar('#fff')}
<div style="position:absolute;left:0;right:0;top:57px;bottom:0;background:${C.grouped};border-radius:12px 12px 0 0;overflow:hidden;z-index:20">
  <div class="navrow" style="height:56px"><span class="body" style="color:${C.ink}">Abbrechen</span><span class="strong" style="position:absolute;left:0;right:0;text-align:center;pointer-events:none">Abschuss</span><span></span></div>
  <div style="padding:10px 32px 6px"><div class="fig fit2" data-min=".7" style="font-size:34px;line-height:41px;font-family:'Inter',sans-serif">${choices.find(c => c.sex === 'male' && c.age === 'yearling').title}</div></div>
  <div class="hdr" style="padding-top:22px">Wildart</div>
  <div class="grp"><div style="padding:10px 16px;display:flex;flex-wrap:wrap;gap:8px">${chips}</div></div>
  <div class="hdr" style="padding-top:22px">Geschlecht und Alter</div>
  <div class="grp"><div style="padding:10px 16px;display:flex;flex-wrap:wrap;gap:8px">${stueck}</div></div>
  <div style="height:22px"></div>
  <div class="grp">
    <div class="row body"><span style="flex:1">Gewicht (aufgebr.)</span><span class="sec">16,5 kg</span>${stepper}</div>
  </div>
  <div style="height:22px"></div>
  <div class="grp"><div class="row" style="gap:12px"><span class="strong" style="flex:1;min-width:0">15:38 · Eichenkanzel · Ansitz</span>${ic('chevron.right', { s: 15, c: C.ink, w: 2.6 })}</div></div>
  <div class="ftr">Vom Sitz oder vom eigenen Standort übernommen. Lange auf die Karte drücken, um genau dort einzutragen.</div>
  <div style="height:22px"></div>
  <div class="grp">
    <div class="row ico body" style="color:${C.ink};gap:12px">${ic('camera', { s: 22, c: C.ink, w: 1.7 })}<span>Foto hinzufügen</span></div>
    <div class="row body" style="color:${C.tertiaryLabel}">Notiz</div>
  </div>
  <div class="ftr">Fotos werden nur auf diesem iPhone gespeichert.</div>
</div>
<div style="position:absolute;left:0;right:0;bottom:0;padding:8px 16px 42px;z-index:30;background:rgba(249,249,250,.97);backdrop-filter:blur(30px);border-top:.5px solid rgba(60,60,67,.12)"><div class="btnP">Abschuss sichern</div></div>
<div class="home"></div>`;
};

// ---------- 4 Strecke (LogView: List mit Umschalter, Zusammenfassung, Monate; Teilen als Menü oben rechts vor dem Filter) ----------
S['4-strecke'] = () => {
  const s = D.streckeSumme;
  const max = Math.max(...s.arten.map(a => a.n));
  const bars = s.arten.map(a => `<div style="display:flex;flex-direction:column;gap:6px">
    <div style="display:flex;justify-content:space-between" class="strong"><span>${a.art}</span><span>${a.n}</span></div>
    <div style="height:8px;border-radius:4px;background:${C.fill3}"><div style="height:8px;border-radius:4px;background:${C.signal};width:${Math.max(8 / 3.26, a.n / max * 100)}%"></div></div>
    <div style="display:flex;flex-wrap:wrap;gap:6px">${a.zaehl.map(([n, k]) => `<span class="note" style="display:inline-flex;gap:6px;padding:5px 10px;border-radius:999px;box-shadow:inset 0 0 0 .75px ${C.separator}"><span>${n}</span><span style="font-weight:600;font-variant-numeric:tabular-nums">${k}</span></span>`).join('')}</div></div>`).join('');
  const groups = [...new Set(D.strecke.map(h => h.gruppe))];
  const rows = g => D.strecke.filter(h => h.gruppe === g).map(h => `<div class="row" style="gap:12px;padding-top:12px;padding-bottom:12px">
    <div style="width:44px;text-align:center;flex:none"><div style="font-size:22px;line-height:26px;font-weight:600;letter-spacing:-.4px;font-variant-numeric:tabular-nums">${h.tag}</div><div class="note sec">${h.monat}</div></div>
    <div style="flex:1;min-width:0"><div class="strong">${h.name}</div><div class="note sec">${h.detail}</div></div>
    <span class="note sec" style="background:${C.fill3};border-radius:10px;padding:3px 8px;flex:none">${h.jagd}</span></div>`).join('');
  return `${statusBar()}
<div style="position:absolute;top:47px;left:0;right:0">
  <div class="navrow">${ic('calendar', { s: 23, c: C.ink, w: 1.7 })}<div style="display:flex;align-items:center;gap:18px">${ic('square.and.arrow.up', { s: 23, c: C.ink, w: 1.7, st: 'margin-top:-3px' })}${ic('line.3.horizontal.decrease.circle', { s: 24, c: C.ink, w: 1.7 })}</div></div>
  <div class="ltitle" style="padding-top:2px;padding-bottom:8px">Strecke</div>
  <div style="margin:8px 16px 0">${`<div class="seg"><div class="on">Abschüsse · ${s.stueck}</div><div class="after-on">Sichtungen · ${s.sichtungen}</div></div>`}</div>
  <div style="height:20px"></div>
  <div class="grp" style="padding:18px 16px 18px;display:flex;flex-direction:column;gap:14px">
    <div style="display:flex;align-items:baseline;gap:8px"><span class="fig" style="font-size:56px;line-height:60px">${s.stueck}</span><span class="strong sec">Stück</span></div>
    ${bars}
  </div>
  <div class="ftr">Jagdjahr ${s.jagdjahr} (1. April bis 31. März)</div>
  ${groups.map(g => `<div class="hdr" style="padding-top:22px">${g}</div><div class="grp">${rows(g)}</div>`).join('')}
</div>
${tabBar('log')}`;
};

// ---------- 5 Ansitz (SitView: Wind + Büchsenlicht, Sitze mit Wind-Kompass, Licht, Mond) ----------
S['5-ansitz'] = () => {
  const cards = seats.slice(1).map(f => `<div class="card" style="padding:14px;display:flex;align-items:center;gap:14px">${compass(f.good, WIND, 52)}
    <div style="flex:1;min-width:0;display:flex;flex-direction:column;gap:4px"><div style="display:flex;align-items:baseline;gap:8px"><span style="font-size:20px;line-height:25px;font-weight:600;letter-spacing:-.35px;flex:1">${f.name}</span><span class="strong" style="color:${fitColor(f.fit)};white-space:nowrap">${FIT_DE[f.fit]}</span></div>
    <div class="note sec">${reason(f)}</div></div></div>`).join('');
  const L = D.licht;
  return `${statusBar()}
<div style="position:absolute;top:47px;left:0;right:0">
  <div class="navrow" style="justify-content:flex-end"><span class="strong" style="display:flex;align-items:center;gap:4px;color:${C.ink}">Heute${ic('chevron.down', { s: 12, c: C.ink, w: 2.8 })}</span></div>
  <div class="ltitle" style="padding-top:2px">Ansitz</div>
  <div style="padding:16px;display:flex;flex-direction:column;gap:24px">
    <div class="card" style="display:flex">
      <div style="flex:1;padding:12px;min-height:96px;display:flex;flex-direction:column;gap:2px">
        <div class="note sec">Wind jetzt</div>
        <div style="display:flex;align-items:baseline;gap:6px">${ic('location.north.fill', { s: 19, c: '#000', w: 0, st: `transform:rotate(${scentDeg(WIND)}deg);align-self:center` })}<span class="fig" style="font-size:40px;line-height:46px">${DIR_DE[WIND]} ${D.wind.strength}</span></div>
        <div class="note sec">${D.wind.strength} Bft · von Hand</div>
      </div>
      <div style="width:1px;background:${C.hairline};margin:12px 0"></div>
      <div style="flex:1;padding:12px;min-height:96px;display:flex;flex-direction:column;gap:2px">
        <div class="note sec">Büchsenlicht bis</div>
        <div class="fig" style="font-size:40px;line-height:46px">${L.dusk}</div>
        <div class="note sec">noch ${L.rest}</div>
      </div>
    </div>
    <div class="card" style="padding:16px;display:flex;align-items:center;gap:20px">${compass(seats[0].good, WIND, 132)}
      <div style="flex:1;min-width:0;display:flex;flex-direction:column;gap:6px"><div class="note sec">Bester Sitz</div><div style="font-size:24px;line-height:29px;font-weight:600;letter-spacing:-.45px">${seats[0].name}</div><div class="strong" style="color:${fitColor(seats[0].fit)}">${FIT_DE[seats[0].fit]}</div></div></div>
    <div style="display:flex;flex-direction:column;gap:8px">
      <div style="font-size:22px;line-height:28px;font-weight:600;letter-spacing:-.4px">Weitere Sitze</div>
      ${cards}
    </div>
    <div class="card" style="padding:16px;display:flex;flex-direction:column;gap:12px">
      <div class="note sec">Büchsenlicht (Richtwert)</div>
      <div class="strong" style="font-variant-numeric:tabular-nums">${L.dawn} – ${L.dusk}</div>
      ${sunArc(L, 326)}
      <div style="display:flex;justify-content:space-between">${[[L.sunrise, 'Aufgang'], [L.sunset, 'Untergang'], [L.night, 'Nachtzeit ab']].map(([v, t]) => `<div><div class="strong" style="font-variant-numeric:tabular-nums">${v}</div><div class="note sec">${t}</div></div>`).join('')}</div>
    </div>
  </div>
</div>
${tabBar('sit')}`;
};

// SunArc (SitView.swift): Bogen Aufgang→Untergang, Dämmerungsband, Sonne zur aktuellen Uhrzeit
function sunArc(L, w, h = 84) {
  const m = t => { const [a, b] = t.split(':').map(Number); return a * 60 + b; };
  const s0 = m(L.dawn), s1 = m(L.dusk), x = t => (m(t) - s0) / (s1 - s0) * w, base = h - 6;
  const x0 = x(L.sunrise), x1 = x(L.sunset), cy = -h * 0.6;
  const tx = Math.min(Math.max(m(D.uhrzeit), s0), s1), txx = (tx - s0) / (s1 - s0) * w, p = (txx - x0) / Math.max(x1 - x0, 1);
  const ty = p >= 0 && p <= 1 ? base - 4 * p * (1 - p) * (base + h * 0.6) / 2 : base;
  return `<svg width="${w}" height="${h}" style="display:block"><path d="M0 ${base}H${w}" stroke="${C.secondary}" stroke-opacity=".4"/>
<path d="M${x0} ${base}Q${(x0 + x1) / 2} ${cy} ${x1} ${base}" stroke="${C.borderline}" stroke-width="3" fill="none"/>
<rect x="0" y="${base - 3}" width="${w}" height="6" rx="3" fill="${C.ink}" fill-opacity=".35"/>
<circle cx="${txx}" cy="${ty}" r="7" fill="${C.borderline}"/></svg>`;
}

// ---------- 6 Ich (ProfileScreen: Reviere mit Umriss und Hektar, Sprache, Jagd, Abo) ----------
// RevierOutline (ProfileScreen.swift): Grad mit cos(Breite)-Ausgleich – Seitenverhältnis wie auf der Karte. Die Kartenpunkte in
// screens.json sind winkeltreu (Mercator), lokal also schon im Verhältnis Länge·cos(Breite) : Breite → unverändert übernehmen.
// Sitze als Punkte, Durchmesser max(4, 7 % der Größe), Tinte.
function outline(pts, size, seatPts = []) {
  const P2 = q => [q[0], q[1]];
  const g = pts.map(P2), xs = g.map(p => p[0]), ys = g.map(p => p[1]);
  const minX = Math.min(...xs), minY = Math.min(...ys), w = Math.max(...xs) - minX, h = Math.max(...ys) - minY;
  const sc = Math.min((size - 8) / w, (size - 8) / h), ox = (size - w * sc) / 2, oy = (size - h * sc) / 2;
  const T = p => [ox + (p[0] - minX) * sc, oy + (p[1] - minY) * sc];
  const d = g.map((p, i) => { const [x, y] = T(p); return `${i ? 'L' : 'M'}${x.toFixed(1)} ${y.toFixed(1)}`; }).join('') + 'Z';
  const dot = Math.max(4, size * 0.07);
  const dots = seatPts.map(q => { const [x, y] = T(P2(q)); return `<circle cx="${x.toFixed(1)}" cy="${y.toFixed(1)}" r="${dot / 2}" fill="${C.ink}"/>`; }).join('');
  return `<svg width="${size}" height="${size}" style="flex:none;background:${C.fill3};border-radius:12px"><path d="${d}" fill="${C.signalTint}" stroke="${C.ink}" stroke-width="1.5" stroke-linejoin="round"/>${dots}</svg>`;
}
S['6-ich'] = () => {
  const nEinr = D.einrichtungen.length;
  const lab = (i, t) => `<div class="row ico body" style="color:${C.ink};gap:12px">${ic(i, { s: 22, c: C.ink, w: 1.7 })}<span>${t}</span></div>`;
  return `${statusBar()}
<div style="position:absolute;top:47px;left:0;right:0">
  <div style="height:44px"></div>
  <div class="ltitle" style="padding-top:2px;padding-bottom:14px">Ich</div>
  <div class="hdr" style="padding-top:8px">Meine Reviere</div>
  <div class="grp"><div class="row" style="gap:14px;padding-top:17px;padding-bottom:17px">${outline(D.revier.grenze, 72, D.einrichtungen.filter(f => f.seat).map(f => f.at))}
    <div style="flex:1;min-width:0"><div class="strong">${D.revier.name}</div><div class="note sec">Einrichtungen: ${nEinr}</div></div>
    <span class="fig" style="font-size:26px;line-height:32px;white-space:nowrap">${D.revier.hektar} ha</span></div></div>
  <div style="height:22px"></div>
  <div class="grp"><div class="row body"><span style="flex:1">Sprache</span><span style="display:flex;align-items:center;gap:4px" class="sec">Wie das iPhone${ic('chevron.up.chevron.down', { s: 13, c: C.secondary, w: 2.2 })}</span></div></div>
  <div class="ftr">Gilt sofort für alle Texte dieser App.</div>
  <div class="hdr" style="padding-top:22px">Jagd</div>
  <div class="grp">
    <div class="row body"><span style="flex:1">Bundesland/Land</span><span style="display:flex;align-items:center;gap:4px" class="sec">${D.revier.region}${ic('chevron.up.chevron.down', { s: 13, c: C.secondary, w: 2.2 })}</span></div>
    <div class="row" style="gap:8px">${[['square.and.arrow.up', 'Sichern'], ['square.and.arrow.down', 'Einlesen']].map(([i, t]) => `<div style="flex:1;min-width:0;height:34px;border-radius:8px;background:rgba(17,18,20,.08);color:${C.ink};display:flex;align-items:center;justify-content:center;gap:6px;padding:0 12px">${ic(i, { s: 19, c: C.ink, w: 1.8 })}<span class="body fit1" data-min=".8" style="font-size:17px">${t}</span></div>`).join('')}</div>
  </div>
  <div class="ftr">Die Sicherung ist eine Textdatei mit allen Revieren, Einrichtungen und Einträgen (ohne Fotos). Lege sie in „Dateien“ ab.</div>
  <div class="hdr" style="padding-top:22px">Abo</div>
  <div class="grp">${lab('star', 'Premium ansehen')}<div class="row body" style="color:${C.ink}">Käufe wiederherstellen</div></div>
</div>
${tabBar('me')}`;
};

// ---------- Darstellen ----------
// SwiftUI `.lineLimit(1).minimumScaleFactor(x)`: Text wird bis auf x verkleinert; passt er dann noch nicht, endet er mit „…“
// (so schneidet auch der Code ab). `.fit1` mit `data-min` bildet das nach; was trotzdem gekürzt wird, meldet die Prüfung.
const fitScript = `{ // eigener Block: setContent behält den globalen Bereich, „const“ würde sonst beim 2. Bildschirm scheitern
const cut = [];
for (const el of document.querySelectorAll('.fit1')) {
  el.style.whiteSpace = 'nowrap'; el.style.overflow = 'hidden'; el.style.textOverflow = 'ellipsis'; el.style.minWidth = '0';
  const base = parseFloat(getComputedStyle(el).fontSize), min = parseFloat(el.dataset.min || '1');
  let f = base;
  while (el.scrollWidth > el.clientWidth + 0.5 && f > base * min + 0.01) { f = Math.max(base * min, f - 0.25); el.style.fontSize = f + 'px'; }
  if (el.scrollWidth > el.clientWidth + 0.5) cut.push(el.textContent.trim() + ' (Code kürzt mit …)');
}
// .lineLimit(2).minimumScaleFactor(x): umbrechen an Wortgrenzen; passt es nicht in 2 Zeilen (oder ein Wort nicht in die Breite), bis x verkleinern.
for (const el of document.querySelectorAll('.fit2')) {
  el.style.whiteSpace = 'normal'; el.style.overflowWrap = 'normal'; el.style.minWidth = '0';
  const base = parseFloat(getComputedStyle(el).fontSize), lh = parseFloat(getComputedStyle(el).lineHeight) / base, min = parseFloat(el.dataset.min || '1');
  const over = () => el.scrollWidth > el.clientWidth + 0.5 || el.getBoundingClientRect().height > 2 * lh * parseFloat(el.style.fontSize || base) + 1;
  let f = base;
  while (over() && f > base * min + 0.01) { f = Math.max(base * min, f - 0.25); el.style.fontSize = f + 'px'; el.style.lineHeight = (lh * f) + 'px'; }
  if (over()) cut.push(el.textContent.trim() + ' (passt nicht in 2 Zeilen)');
}
// Prüfung: Text, der über seinen Rahmen hinausläuft
const bad = [];
for (const el of document.querySelectorAll('.ph *')) {
  if (el.classList.contains('fit1') || el.classList.contains('fit2')) continue;
  if (el.children.length === 0 && el.textContent.trim() && (el.scrollWidth > el.clientWidth + 1) && getComputedStyle(el).overflow === 'hidden') bad.push(el.textContent.trim());
}
window.__clip = bad.concat(cut); }`;
const page = body => `<!doctype html><html><head><meta charset="utf-8"><style>${css}</style></head><body>${body}<script>${fitScript}</script></body></html>`;

(async () => {
  const out = path.join(__dirname, 'bilder');
  fs.mkdirSync(out, { recursive: true });
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  for (const k of D.screens) {
    await p.setContent(page(`<div class="ph">${S[k]()}</div>`), { waitUntil: 'load' });
    await p.evaluate(() => document.fonts.ready);
    const clip = await p.evaluate(() => window.__clip);
    if (clip.length) console.log(k, 'abgeschnitten:', clip);
    await p.screenshot({ path: path.join(out, `${k}.png`) });
  }
  const W = D.screens.length * 390 + (D.screens.length + 1) * 24;
  await p.setViewportSize({ width: W, height: 844 + 48 });
  await p.setContent(page(`<div style="display:flex;gap:24px;padding:24px;background:#D5D7DC">${D.screens.map(k => `<div class="ph" style="border-radius:28px;box-shadow:0 8px 30px rgba(0,0,0,.15)">${S[k]()}</div>`).join('')}</div>`), { waitUntil: 'load' });
  await p.evaluate(() => document.fonts.ready);
  await p.screenshot({ path: path.join(out, 'alle.png') });
  await b.close();
  console.log('fertig:', D.screens.map(k => k + '.png').join(', '), '+ alle.png');
})();
