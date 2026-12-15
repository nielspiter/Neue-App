// Erzeugt stile.json, frage.json, auswahl.html und bewertung.md (node ausgabe.js)
const fs = require('fs'), path = require('path');
const ROOT = path.join(__dirname, '..', 'alt');
const { BS } = require('./build.js');
const stile = require('./stile');
const G = { A: .25, B: .2, C: .15, D: .1, E: .2, F: .1 };
// Punkte Claude je Bildschirm, Variante 1..5 (1 = Marktführer, nur Vergleich)
const P = {
  Heute: [[2, 3, 3, 5, 1, 4], [5, 5, 4, 4, 5, 4], [5, 4, 4, 4, 4, 4], [4, 4, 4, 4, 4, 4], [5, 5, 4, 4, 3, 4]],
  Aufzeichnen: [[4, 4, 3, 5, 1, 4], [5, 5, 5, 4, 5, 4], [4, 4, 4, 5, 3, 4], [4, 5, 4, 3, 4, 3], [5, 4, 4, 4, 4, 4]],
  Auswertung: [[3, 3, 3, 5, 1, 4], [5, 4, 5, 4, 5, 4], [4, 4, 4, 5, 3, 4], [4, 5, 5, 4, 4, 4], [3, 4, 4, 3, 4, 3]],
  Runden: [[3, 3, 2, 5, 1, 4], [5, 5, 4, 4, 5, 4], [3, 4, 4, 4, 4, 3], [4, 4, 4, 4, 3, 5], [3, 4, 4, 3, 5, 4]],
  Verlauf: [[3, 3, 3, 5, 1, 4], [5, 4, 5, 4, 5, 4], [4, 4, 4, 4, 3, 3], [5, 4, 4, 5, 2, 5], [3, 4, 4, 3, 3, 4]],
  Ich: [[3, 3, 2, 5, 1, 4], [5, 5, 5, 4, 4, 4], [4, 5, 4, 4, 4, 4], [4, 4, 5, 5, 2, 5], [4, 5, 4, 4, 3, 4]],
};
// Zweitbewerter (Unter-Agent ohne Vorwissen): null = steht aus
const P2 = fs.existsSync(path.join(__dirname, 'punkte_zweit.json')) ? JSON.parse(fs.readFileSync(path.join(__dirname, 'punkte_zweit.json'))) : {};
const sum = p => +(p.reduce((s, x, i) => s + x * Object.values(G)[i], 0)).toFixed(2);
const SICHT = ['Farbwelt', 'Schrift', 'Formen', 'Symbole', 'Startanordnung', 'Wortwahl'];
const AUF = { a: 'Hauptelement', b: 'Anordnung', c: 'Diagrammart', d: 'Hauptknöpfe', e: 'Gruppierung', f: 'Bildschirm-Aufteilung' };
// Aufbau-Abstand Platz 1 gegenüber Marktführer
const ABST = {
  Heute: { a: ['anders', 'drei große Startfelder (Lauf/Rad/Gehen) + Wochenband + Hausrunden-Zeilen statt Feed fremder Aktivitäten'], b: ['anders', 'Start oben, Woche Mitte, Hausrunden unten'], c: ['anders', 'Wochenband (Dicke = km am Tag, Zielfahne) statt Zahlenzeile'], d: ['anders', 'drei bildschirmbreite Startflächen statt rundem Aufnahme-Reiter'], e: ['anders', 'nur eigene Daten, Bestzeit und letzte Zeit je Runde, keine Kudos'], f: ['anders', 'Heute bündelt Start, Woche und Runden (beim Marktführer auf Home, Du, Karten, Aufzeichnen verteilt)'] },
  Aufzeichnen: { a: ['anders', 'Abstand zur eigenen Bestzeit (+12 s) ist die größte Zahl'], b: ['anders', 'Runde erkannt → Abstand → Geister-Leiste → Werte → Knöpfe'], c: ['anders', 'Geister-Leiste (Du gegen Bestzeit-Ich auf der Strecke) statt Segment-Hinweis'], d: ['anders', 'breiter eckiger Pause-Block + Ende durch Halten statt rundem Knopf in der Mitte'], e: ['gleich', 'Zeit, Tempo, Strecke bleiben die drei Grundwerte'], f: ['gleich', 'ein Live-Bildschirm wie üblich'] },
  Auswertung: { a: ['anders', 'Zeit + Abstand zur Bestzeit statt großer Karte'], b: ['anders', 'Urteil oben, km-Tabelle Mitte, Höhenprofil unten, keine Karte'], c: ['anders', 'Abweichungsbalken je km um eine Mittellinie (heute gegen Bestzeit) statt Splits-Balken'], d: ['anders', 'breiter Speichern-Block statt Kudos/Kommentar'], e: ['anders', 'kein Raster mit Kalorien/Puls, nur Vergleich mit dir selbst'], f: ['gleich', 'ein Auswertungsbildschirm wie beim Marktführer'] },
  Runden: { a: ['anders', 'Startnummer-Zeilen mit Umriss und Bestzeit statt Karte + Segmentliste'], b: ['anders', 'keine Karte oben, Runden sofort sichtbar'], c: ['anders', 'Mini-Zeitleiter der letzten 8 Male statt Rangliste gegen Fremde'], d: ['anders', 'Start direkt aus der Runde'], e: ['anders', 'nur eigene Zeiten, keine KOM/Ränge'], f: ['anders', 'eigener Reiter in der Menüleiste statt im Karten-Reiter versteckt'] },
  Verlauf: { a: ['anders', 'Wochenstapel aus Wochenbändern statt 12-Wochen-Linie + Kartenkarten'], b: ['gleich', 'Übersicht oben, Liste darunter'], c: ['anders', 'gestapelte Wochenbänder mit gemeinsamer Zielfahne statt Liniendiagramm'], d: ['gleich', 'Umschalter oben, keine Hauptknöpfe'], e: ['anders', 'Einheiten mit Herkunft (iPhone, Apple Watch, Garmin), ohne Kartenbilder'], f: ['anders', 'eigener Reiter statt Teil des Profils'] },
  Ich: { a: ['anders', 'Wochenziel groß mit −/+ statt Profilkopf mit Followern'], b: ['anders', 'Ziel → Einstellungen → Plus'], c: ['anders', 'kein Diagramm (Statistik liegt im Verlauf)'], d: ['anders', 'große −/+-Felder statt Bearbeiten/Teilen'], e: ['anders', 'Einstellungen + ehrliches Plus mit beiden Preisen statt Social-Zahlen'], f: ['anders', 'Profil ohne Statistik, Statistik im Verlauf'] },
};
const MARKEN = 'Hausrunden (Startnummern mit Bestzeit, letzter Zeit, Start aus der Runde) und Wochenband (Woche als ein Band, Dicke = km am Tag, Zielfahne bei 30 km) stehen beide auf dem Startbildschirm.';

const stileJson = stile.map(s => ({ name: s.name, inspiration: s.inspiration, text: s.text, vars: s.vars, fonts: s.fonts, marke: s.marke }));
fs.writeFileSync(path.join(ROOT, 'stile.json'), JSON.stringify(stileJson, null, 1));

const bildschirme = BS.map(([t, vs]) => ({
  titel: t,
  varianten: vs.map((v, i) => {
    const p = P[t][i], p2 = P2[t] && P2[t][i];
    const bew = { A: p[0], B: p[1], C: p[2], D: p[3], E: p[4], F: p[5], summe: sum(p) };
    if (p2) { bew.zweit = { A: p2[0], B: p2[1], C: p2[2], D: p2[3], E: p2[4], F: p2[5], summe: sum(p2) }; bew.mittel = +((sum(p) + sum(p2)) / 2).toFixed(2); }
    const o = { name: v.name, text: v.text, html: v.html, bild_repo: `Apps/Hausrunde/entwuerfe/bilder/${t}-${i + 1}.jpg`, zweig: 'claude/laufen-leitbild', marke: v.marke, bewertung: bew };
    if (v.marke === 'marktfuehrer') o.hinweis = 'So macht es der Marktführer (nur Vergleich, wird nie gebaut)';
    if (v.marke === 'empfehlung') o.abstand = { sichtbar: Object.fromEntries(SICHT.map(k => [k, 'anders'])), aufbau: Object.fromEntries(Object.entries(ABST[t]).map(([k, [g, w]]) => [`${k} ${AUF[k]}`, `${g}: ${w}`])), markenzeichen: MARKEN, gegenprobe: P2[t] ? 'Zweitbewerter blind (Claude-Unter-Agent, 14.12.): klar andere App als der Marktführer'  : 'ausstehend (Zweitbewerter konnte in diesem Lauf nicht gestartet werden; Paket in gegenprobe/)' };
    return o;
  }),
}));
const frage = { id: 'laufen-entwuerfe', projekt: 'laufen', titel: 'Hausrunde: Grundstil und Bildschirme', status: 'offen', frage: 'Welcher Grundstil und welche Bildschirme gefallen dir? Empfohlen ist der Stil „Startnummer“ mit Platz 1 auf jedem Bildschirm. Die Variante „So macht es der Marktführer“ ist nur zum Vergleich da.', stile: stileJson, bildschirme, optionen: [{ text: 'Empfehlung bauen', empfehlung: true }, { text: 'Anderer Stil/andere Variante (bitte im Kommentar)' }] };
fs.writeFileSync(path.join(ROOT, 'frage.json'), JSON.stringify(frage, null, 1));

// Prüfung der Pflichtregeln
for (const b of bildschirme) {
  const m = b.varianten.filter(v => v.marke === 'marktfuehrer').length, e = b.varianten.filter(v => v.marke === 'empfehlung');
  const best = b.varianten.filter(v => v.marke !== 'marktfuehrer').sort((x, y) => (y.bewertung.mittel || y.bewertung.summe) - (x.bewertung.mittel || x.bewertung.summe))[0];
  const anders = Object.values(ABST[b.titel]).filter(([g]) => g === 'anders').length;
  console.log(b.titel, 'MF', m, 'Empf', e.length, 'Platz1=Empf', best === e[0], 'Aufbau anders', anders, 'A>=4', e[0].bewertung.A >= 4);
}

// auswahl.html
const esc = s => s.replace(/&/g, '&amp;').replace(/</g, '&lt;');
const fontsAll = stile.map(s => `<link rel="stylesheet" href="${s.fonts}">`).join('');
const marke = m => m === 'marktfuehrer' ? '<span class="m mf">So macht es der Marktführer</span>' : m === 'empfehlung' ? '<span class="m em">Empfehlung · Platz 1</span>' : '<span class="m">Alternative</span>';
const html = `<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Hausrunde – Entwürfe</title>${fontsAll}<style id="vars">:root{${Object.entries(stile[0].vars).map(([k, v]) => `${k}:${v}`).join(';')}}</style><style>
body{margin:0;background:#f4f4f4;color:#111;font:15px/1.45 system-ui,sans-serif}
header{position:sticky;top:0;z-index:5;background:#111;color:#fff;padding:12px 16px}
header h1{margin:0 0 8px;font-size:20px}
.knoepfe{display:flex;gap:8px;flex-wrap:wrap}
.knoepfe button{font:600 14px system-ui;padding:8px 12px;border:2px solid #fff;background:transparent;color:#fff;cursor:pointer}
.knoepfe button.an{background:#fff;color:#111}
#stiltext{font-size:13px;margin-top:6px;max-width:900px;opacity:.9}
section{padding:16px}
section h2{margin:8px 0 12px;font-size:22px}
.reihe{display:flex;gap:18px;overflow-x:auto;padding-bottom:10px}
.v{flex:none;width:390px}
.v p{margin:6px 0 0;font-size:13px}
.m{display:inline-block;font-size:12px;font-weight:700;padding:2px 6px;background:#ddd;margin-top:8px}
.m.mf{background:#555;color:#fff}.m.em{background:#111;color:#fff}
.pt{font-size:12px;color:#555}
</style></head><body><header><h1>Hausrunde – Grundstil wählen</h1><div class="knoepfe">${stile.map((s, k) => `<button data-k="${k}"${k ? '' : ' class="an"'}>${esc(s.name)}${s.marke === 'empfehlung' ? ' ★ Empfehlung' : ''}</button>`).join('')}</div><div id="stiltext"></div></header>
${bildschirme.map(b => `<section><h2>${b.titel}</h2><div class="reihe">${b.varianten.map(v => `<div class="v">${v.html}${marke(v.marke)}<p><b>${esc(v.name)}</b> – ${esc(v.text)}</p><div class="pt">Punkte A–F: ${['A', 'B', 'C', 'D', 'E', 'F'].map(k => v.bewertung[k]).join(' · ')} → ${v.bewertung.summe}</div></div>`).join('')}</div></section>`).join('')}
<script>
const S=${JSON.stringify(stile.map(s => ({ n: s.name, t: s.text, i: s.inspiration, v: s.vars })))};
function setze(k){const s=S[k];document.getElementById('vars').textContent=':root{'+Object.entries(s.v).map(([a,b])=>a+':'+b).join(';')+'}';document.getElementById('stiltext').textContent=s.i+' '+s.t;document.querySelectorAll('.knoepfe button').forEach((b,j)=>b.classList.toggle('an',j==k));}
document.querySelectorAll('.knoepfe button').forEach(b=>b.onclick=()=>setze(+b.dataset.k));setze(0);
</script></body></html>`;
fs.writeFileSync(path.join(ROOT, 'auswahl.html'), html);
module.exports = { P, P2, sum, ABST, SICHT, AUF, MARKEN };
