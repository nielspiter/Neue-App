// 7 Bildschirme × 5 Varianten. Variante 1 = Nachzeichnung Otter (nur Vergleich).
const I = (id, c = "") => `<svg class="ic ${c}"><use href="#i-${id}"/></svg>`;
const SB = `<div class="sb"><span>9:41</span><span class="isl"></span><span class="sbr"><i></i><b></b></span></div>`;
const TABS = [["g", "pad", "Gespräche"], ["o", "kartei", "Ordner"], ["r", "", "Aufnehmen"], ["s", "lupe", "Suche"], ["i", "ich", "Ich"]];
const TAB = on => `<nav class="tb">${TABS.map(t => t[0] === "r"
  ? `<a class="mid"><span class="key"><i></i></span>Aufnehmen</a>`
  : `<a class="${t[0] === on ? "on" : ""}">${I(t[1])}${t[2]}</a>`).join("")}</nav>`;
// Otter: Startseite mit schwebendem runden Mikrofon, Leiste unten (Reiter vermutet)
const OTAB = on => `<nav class="otb"><a class="${on === "h" ? "on" : ""}">${I("home")}Start</a><a class="${on === "s" ? "on" : ""}">${I("lupe")}Suche</a><span></span><a>${I("pad")}Kanäle</a><a class="${on === "k" ? "on" : ""}">${I("ich")}Konto</a><span class="fab">${I("mic", "f")}</span></nav>`;
const scr = (body, cls = "") => `<div class="scr ${cls}">${SB}${body}<span class="home"></span></div>`;
const spk = (parts, w = 84) => `<span class="spk" style="width:${w}px">${parts.map(([f, n]) => `<i style="flex:${f};background:var(--sp${n})"></i>`).join("")}</span>`;
const who = (n, name) => `<span class="who" style="--c:var(--sp${n})">${name}</span>`;
function lvl(n, seed, cls = "") {
  let s = seed, h = "";
  for (let i = 0; i < n; i++) { s = (s * 9301 + 49297) % 233280; const v = Math.round(16 + Math.abs(Math.sin(i * .5)) * 52 + (s / 233280) * 30); h += `<i style="height:${Math.min(100, v)}%"></i>`; }
  return `<div class="lvl ${cls}">${h}</div>`;
}
const tape = (p, marks = [], cls = "") => `<div class="tape ${cls}"><b style="width:${p}%"></b>${marks.map(m => `<i style="left:${m}%"></i>`).join("")}<u style="left:${p}%"></u></div>`;
function vu(angle = 18, w = 118) {
  // Zeiger-Pegelmesser: Skala von -40° bis +40°
  let t = "";
  for (let a = -40; a <= 40; a += 10) {
    const r = Math.PI / 180 * a, x1 = 60 + Math.sin(r) * 46, y1 = 62 - Math.cos(r) * 46, x2 = 60 + Math.sin(r) * (a % 20 === 0 ? 38 : 41), y2 = 62 - Math.cos(r) * (a % 20 === 0 ? 38 : 41);
    t += `<line x1="${x1.toFixed(1)}" y1="${y1.toFixed(1)}" x2="${x2.toFixed(1)}" y2="${y2.toFixed(1)}" style="stroke:${a >= 30 ? "var(--rec)" : "var(--fg)"};stroke-width:1.5"/>`;
  }
  const r = Math.PI / 180 * angle;
  return `<svg class="vu" width="${w}" viewBox="0 0 120 72"><path d="M30.4 26.8A46 46 0 0 1 89.6 26.8" style="fill:none;stroke:var(--fg);stroke-width:1"/><path d="M89.6 26.8A46 46 0 0 1 104.2 46" style="fill:none;stroke:var(--rec);stroke-width:4"/>${t}<line x1="60" y1="66" x2="${(60 + Math.sin(r) * 50).toFixed(1)}" y2="${(66 - Math.cos(r) * 50).toFixed(1)}" style="stroke:var(--fg);stroke-width:1.6"/><rect x="52" y="62" width="16" height="10" style="fill:var(--fg)"/><text x="4" y="70" style="fill:var(--mute);font:600 8px var(--font-lab);letter-spacing:.08em">PEGEL</text></svg>`;
}

const S = [];

/* ============ 1 START ============ */
S.push({
  nr: 1, key: "start", name: "Start: Gespräche", kurz: "Start",
  intro: "Der erste Bildschirm nach dem Öffnen. Hauptaufgaben: mit einem Tipp aufnehmen, das letzte Gespräch wiederfinden.",
  empf: 3,
  varianten: [
    { name: "Gesprächskarten mit rundem Mikrofon", marke: "marktfuehrer",
      text: "Nachzeichnung Otter: Menü-Knopf, Suchfeld, Werbekarte „Freunde einladen“, runde Karten mit Avatar-Kreisen und ein schwebender runder Mikrofon-Knopf.",
      html: scr(`<div class="bd ot">
<div class="row"><span class="ib">${I("menu")}</span><span class="h3 sp" style="text-align:center">Start</span><span class="av" style="--c:var(--ac)">AB</span></div>
<div class="ofield">${I("lupe")}Gespräche durchsuchen</div>
<div class="card opad row" style="background:var(--card2)"><span class="ocirc">${I("gift")}</span><div class="sp"><div class="h3">Freunde einladen</div><div class="sm mu">Für jede Einladung gibt es Gratis-Minuten.</div></div><span class="ochip">Einladen</span></div>
<div class="h3" style="margin-top:2px">Heute</div>
<div class="card opad"><div class="row"><span class="av s" style="--c:var(--sp1)">DY</span><span class="av s" style="--c:var(--sp2);margin-left:-14px">AB</span><div class="sp"><div class="h3">Arzttermin Dr. Yilmaz</div><div class="xs mu">09:10 · 18 Min.</div></div></div><div class="sm mu clip2" style="margin-top:6px">Das MRT zeigt eine leichte Reizung am Innenmeniskus, nichts Gerissenes …</div></div>
<div class="h3">Gestern</div>
<div class="card opad"><div class="row"><span class="av s" style="--c:var(--sp3)">FK</span><div class="sp"><div class="h3">Elterngespräch Klasse 3b</div><div class="xs mu">16:30 · 24 Min.</div></div></div><div class="sm mu clip2" style="margin-top:6px">Mia liest inzwischen flüssig, beim Rechnen brauchen wir noch …</div></div>
<div class="card opad"><div class="row"><span class="av s" style="--c:var(--sp2)">S1</span><div class="sp"><div class="h3">Vorlesung Statistik</div><div class="xs mu">10:15 · 81 Min.</div></div></div></div>
</div>${OTAB("h")}`) },
    { name: "Stenoblock-Rand", marke: "",
      text: "Statt Karten eine Liste wie ein Stenoblock: Uhrzeit und Dauer stehen in der Randspalte vor der roten Linie, Sprecher-Streifen zeigen, wer wie viel gesagt hat; Aufnehmen ist die eckige Taste in der Leiste, „Weiter mitschreiben“ steht ganz oben.",
      html: scr(`<div class="bd">
<div class="row" style="align-items:flex-end"><div class="sp"><div class="lab">Montag, 14. Dezember</div><h1 class="h1">Mitschriften</h1></div><span class="stamp">Nur auf <br>diesem iPhone</span></div>
<div class="cont row"><div class="sp"><div class="lab">Weiter mitschreiben</div><div class="h3">Elterngespräch Klasse 3b</div><div class="xs mu">angehalten bei <span class="num">24:05</span></div></div><span class="mini">${I("play", "f")}Fortsetzen</span></div>
<div class="mgl">
<div class="mg day"><div class="l"></div><div class="c"><span class="lab">Heute</span><span class="xs mu">2 Gespräche · 31 Min.</span></div></div>
<div class="mg"><div class="l"><b class="num">09:10</b><span class="num">18:42</span></div><div class="c"><div class="h3">Arzttermin Dr. Yilmaz – Knie</div><div class="q clip2">„Das MRT zeigt eine leichte Reizung am Innenmeniskus, nichts Gerissenes …“</div><div class="row meta">${spk([[35, 2], [65, 1]])}<span class="xs mu">Ich · Dr. Yilmaz</span><span class="fl" style="--c:var(--sp1)">Gesundheit</span></div></div></div>
<div class="mg"><div class="l"><b class="num">07:45</b><span class="num">12:18</span></div><div class="c"><div class="h3">Übergabe Lindenstraße 12</div><div class="q clip1">„Der Kratzer am Parkett war schon beim Einzug da …“</div><div class="row meta">${spk([[50, 2], [30, 1], [20, 3]])}<span class="fl" style="--c:var(--sp3)">Wohnung</span></div></div></div>
<div class="mg day"><div class="l"></div><div class="c"><span class="lab">Gestern</span></div></div>
<div class="mg"><div class="l"><b class="num">16:30</b><span class="num">24:05</span></div><div class="c"><div class="h3">Elterngespräch Klasse 3b</div><div class="q clip1">„Mia liest inzwischen flüssig, beim Rechnen …“</div><div class="row meta">${spk([[25, 2], [60, 1], [15, 3]])}<span class="fl" style="--c:var(--sp2)">Schule</span></div></div></div>
<div class="mg day"><div class="l"></div><div class="c"><span class="lab">Freitag, 11. Dez.</span></div></div>
<div class="mg"><div class="l"><b class="num">10:15</b><span class="num">1:21:40</span></div><div class="c"><div class="h3">Vorlesung Statistik – Kapitel 4</div><div class="q clip1">„Heute geht es um den Median und warum …“</div><div class="row meta">${spk([[92, 1], [8, 2]])}<span class="fl" style="--c:var(--sp2)">Studium</span></div></div></div>
</div></div>${TAB("g")}`) },
    { name: "Großes Aufnahmefeld oben", marke: "empfehlung",
      text: "Die obere Hälfte ist ein einziges breites Aufnahmefeld mit Einwilligungs-Satz; darunter nur die drei letzten Gespräche als kurze Zeilen statt Karten.",
      html: scr(`<div class="bd">
<div class="row"><h1 class="h1 sp">Gespräche</h1><span class="xs mu">38</span></div>
<div class="bigrec"><div class="lab" style="color:inherit;opacity:.8">Bereit · Deutsch · auf dem Gerät</div><div class="h1" style="font-size:34px">Aufnahme<br>beginnen</div><span class="bigkey"><i></i></span><div class="sm" style="opacity:.85">Vorher alle Beteiligten fragen, ob sie einverstanden sind.</div></div>
<div class="lab">Zuletzt</div>
<div class="mgl rmg">
<div class="mg"><div class="l"><b>09:10</b>heute</div><div class="c"><div class="h3">Arzttermin Dr. Yilmaz – Knie</div><div class="xs mu">18 Min. · Gesundheit</div>${spk([[3,1],[1,2],[4,1],[1,2],[2,3]], 150)}</div></div>
<div class="mg"><div class="l"><b>07:45</b>heute</div><div class="c"><div class="h3">Übergabe Lindenstraße 12</div><div class="xs mu">12 Min. · Wohnung</div>${spk([[2,2],[3,1],[1,3],[2,1],[2,2]], 100)}</div></div>
<div class="mg"><div class="l"><b>17:30</b>gestern</div><div class="c"><div class="h3">Elterngespräch Klasse 3b</div><div class="xs mu">24 Min. · Schule</div>${spk([[4,1],[2,2],[2,3],[3,1],[1,2]], 196)}</div></div>
</div>
<div class="row"><span class="trust sp">${I("lock")}Nur auf diesem iPhone</span><span class="sm" style="text-decoration:underline">Alle ansehen</span></div>
</div>${TAB("g")}`) },
    { name: "Wochenstapel", marke: "",
      text: "Oben ein Wochenstreifen, in dem jedes Gespräch ein Block in der Länge seiner Dauer ist; darunter die Gespräche des gewählten Tages mit Uhrzeit von–bis.",
      html: scr(`<div class="bd">
<div><div class="lab">KW 51 · 3 Std. 12 Min. mitgeschrieben</div><h1 class="h1">Diese Woche</h1></div>
<div class="week">${[["Mo", [18, 12], 1], ["Di", [], 0], ["Mi", [42], 0], ["Do", [8, 20, 6], 0], ["Fr", [81], 0], ["Sa", [], 0], ["So", [24], 0]].map(([d, b, on]) => `<div class="${on ? "on" : ""}"><span class="stk">${b.map(m => `<i style="height:${Math.max(4, Math.round(m * 1.1))}px"></i>`).join("")}</span><span class="xs">${d}</span></div>`).join("")}</div>
<div class="row"><span class="lab sp">Montag, 14.12.</span><span class="xs mu">2 Gespräche</span></div>
<div class="lines tall"><div><div class="row"><span class="num sm">09:10–09:28</span><span class="fl" style="--c:var(--sp1)">Gesundheit</span></div><div class="h3">Arzttermin Dr. Yilmaz – Knie</div><div class="sm mu clip1">Das MRT zeigt eine leichte Reizung …</div></div><div><div class="row"><span class="num sm">07:45–07:57</span><span class="fl" style="--c:var(--sp3)">Wohnung</span></div><div class="h3">Übergabe Lindenstraße 12</div><div class="sm mu clip1">Der Kratzer am Parkett war schon …</div></div></div>
</div>${TAB("g")}`) },
    { name: "Ordner-Reiter oben", marke: "",
      text: "Ordner stehen als Karteireiter direkt über der Liste, ein Tipp filtert; die Liste zeigt Titel, Tag und Dauer, das Suchfeld ist eine schmale Zeile.",
      html: scr(`<div class="bd">
<h1 class="h1">Gespräche</h1>
<div class="reiter"><span class="on">Alle 38</span><span>Gesundheit 4</span><span>Schule 6</span><span>Studium 23</span></div>
<div class="sline">${I("lupe")}<span class="mu sm">In allen Abschriften suchen</span></div>
<div class="lines tall">
<div><div class="h3">Arzttermin Dr. Yilmaz – Knie</div><div class="row xs mu"><span>Heute 09:10</span><span class="num">18:42</span><span>· Gesundheit</span></div></div>
<div><div class="h3">Übergabe Lindenstraße 12</div><div class="row xs mu"><span>Heute 07:45</span><span class="num">12:18</span><span>· Wohnung</span></div></div>
<div><div class="h3">Elterngespräch Klasse 3b</div><div class="row xs mu"><span>Gestern 16:30</span><span class="num">24:05</span><span>· Schule</span></div></div>
<div><div class="h3">Vorlesung Statistik – Kapitel 4</div><div class="row xs mu"><span>Fr 10:15</span><span class="num">1:21:40</span><span>· Studium</span></div></div>
<div><div class="h3">Kundentermin Bäckerei Ostermann</div><div class="row xs mu"><span>Do 14:00</span><span class="num">37:52</span><span>· Arbeit</span></div></div>
</div></div>${TAB("g")}`) }
  ],
  abstand: { sichtbar: { Farbwelt: "anders", Schrift: "anders", Formen: "anders", Symbole: "anders", Startanordnung: "anders", Wortwahl: "anders" },
    aufbau: { a: "anders", b: "anders", c: "anders", d: "anders", e: "anders", f: "anders" },
    notiz: "a Stenoblock-Liste statt Karten; b Kopf mit Stempel → Weiter mitschreiben → Tage statt Suche → Werbung → Karten; c Sprecher-Streifen (Otter: keine); d eckige Taste in der Leiste statt schwebendem runden Mikrofon; e Uhrzeit/Dauer in Randspalte, nach Tagen; f Ordner als eigener Reiter statt Seitenmenü." }
});

/* ============ 2 AUFNAHME ============ */
const LIVE = [
  ["06:48", 1, "Dr. Y.", "Das MRT zeigt eine leichte Reizung am Innenmeniskus."],
  ["06:59", 2, "Ich", "Und woher kommt das?"],
  ["07:12", 1, "Dr. Y.", "Die Reizung kommt vom Laufen auf hartem Boden, das sieht man oft."],
  ["07:31", 2, "Ich", "Muss ich das operieren lassen?"],
  ["07:36", 1, "Dr. Y.", "Nein, erst einmal Physiotherapie, sechs Termine. Ich schreibe Ihnen eine Überweisung"]
];
S.push({
  nr: 2, key: "aufnahme", name: "Aufnahme läuft", kurz: "Aufnahme",
  intro: "Während das Gespräch läuft. Wichtig: sehen, dass aufgenommen wird, mitlesen, mit einem Tipp beenden.",
  empf: 4,
  varianten: [
    { name: "Mitlesen mit runden Knöpfen", marke: "marktfuehrer",
      text: "Nachzeichnung Otter: Kopf mit Zeit, Abschnitte mit Avatar-Kreis und „Sprecher 1/2“, unten Wellenlinie und runde Pause- und Stopp-Knöpfe.",
      html: scr(`<div class="bd ot">
<div class="row"><span class="ib">${I("down")}</span><div class="sp" style="text-align:center"><div class="h3">Aufnahme</div><div class="xs mu"><span class="ldot"></span> 07:42</div></div><span class="ib">${I("more")}</span></div>
<div class="row"><span class="av s" style="--c:var(--sp1)">S1</span><span class="h3">Sprecher 1</span><span class="xs mu">07:12</span></div>
<div class="sm" style="margin-top:-6px">Die Reizung kommt vom Laufen auf hartem Boden, das sieht man oft.</div>
<div class="row"><span class="av s" style="--c:var(--sp2)">S2</span><span class="h3">Sprecher 2</span><span class="xs mu">07:31</span></div>
<div class="sm" style="margin-top:-6px">Muss ich das operieren lassen?</div>
<div class="row"><span class="av s" style="--c:var(--sp1)">S1</span><span class="h3">Sprecher 1</span><span class="xs mu">07:36</span></div>
<div class="sm" style="margin-top:-6px">Nein, erst einmal Physiotherapie, sechs Termine. Ich schreibe Ihnen eine <span style="color:var(--ac);font-weight:600">Überweisung</span></div>
<div style="flex:1"></div>
<div class="card opad" style="margin:0 -6px 18px">${lvl(42, 3, "ac")}<div class="row" style="justify-content:center;gap:34px;margin-top:10px"><span class="oround">${I("pause")}</span><span class="oround big">${I("stop", "f")}</span><span class="oround">${I("cam")}</span></div></div>
</div>`) },
    { name: "Untertitel-Band", marke: "",
      text: "Die Live-Abschrift läuft wie Untertitel: die aktuelle Zeile groß, ältere klein darüber; oben ein Zeitcode, unten drei breite Tasten nebeneinander.",
      html: scr(`<div class="bd">
<div class="row"><span class="recl"><i></i>Aufnahme</span><span class="sp"></span><span class="num h3">00:07:42</span></div>
<div class="subs"><p class="xs mu">${who(1, "Dr. Yilmaz")} Die Reizung kommt vom Laufen auf hartem Boden.</p><p class="sm mu">${who(2, "Ich")} Muss ich das operieren lassen?</p><p class="cur">${who(1, "Dr. Yilmaz")}<br>Nein, erst einmal Physiotherapie, sechs Termine. Ich schreibe Ihnen eine Überweisung<span class="caret"></span></p></div>
<div style="flex:1"></div>
${lvl(46, 5)}
<div class="consent">Nur auf diesem iPhone · Alle Beteiligten einverstanden?</div>
<div class="keys3"><span>${I("flag")}Markieren</span><span>${I("pause")}Pause</span><span class="stop">${I("stop", "f")}Stopp</span></div>
</div>`) },
    { name: "Randzeit mit Zeigerpegel", marke: "",
      text: "Große Zeit links, daneben ein Zeiger-Pegel wie am Aufnahmegerät statt Wellenlinie; die Abschrift steht auf Linien mit Uhrzeit und Sprecher in der Randspalte; unten eine breite Stopp-Leiste statt runder Knöpfe.",
      html: scr(`<div class="bd">
<div class="row"><span class="recl"><i></i>Aufnahme läuft</span><span class="sp"></span><span class="stamp" style="font-size:9px">Nur auf diesem iPhone</span></div>
<div class="row" style="align-items:flex-end;gap:6px"><div class="sp"><div class="lab">Arzttermin Dr. Yilmaz</div><div class="num bigtime">07:42</div></div>${vu(20)}</div>
<div class="mgl ruled">${LIVE.map(([t, n, w, s], i) => `<div class="mg"><div class="l"><b class="num">${t}</b>${who(n, w)}</div><div class="c">${s}${i === LIVE.length - 1 ? `<span class="caret"></span>` : ""}</div></div>`).join("")}</div>
<div style="flex:1"></div>
<div class="consent">${I("lock")}Alle Beteiligten einverstanden? Bitte selbst kurz fragen.</div>
<div class="row ctl"><span class="sq">${I("flag")}<small>Markieren</small></span><span class="sq">${I("pause")}<small>Pause</small></span><span class="stopbar">${I("stop", "f")}Stopp</span></div>
</div>`) },
    { name: "Hosentasche", marke: "empfehlung",
      text: "Für Gespräche, bei denen das iPhone auf dem Tisch liegt: riesige Zeit, nur der letzte Satz, ein Stopp-Feld über die ganze Breite und unten zwei kleine Tasten.",
      html: scr(`<div class="bd">
<div class="row"><span class="recl"><i></i>Läuft</span><span class="sp"></span><span class="xs mu">Deutsch · auf dem Gerät</span></div>
<div class="num" style="font-size:88px;line-height:.95;font-weight:600;letter-spacing:-.04em;margin-top:18px">07:42</div>
<div class="mgl live" style="margin-top:6px">
<div class="mg prev"><div class="l"><b>07:31</b>${who(2, "Ich")}</div><div class="c">Muss ich das operieren lassen?</div></div>
<div class="mg"><div class="l"><b>07:36</b>${who(1, "Dr. Y.")}</div><div class="c">Nein, erst einmal Physiotherapie. Ich schreibe Ihnen eine Überweisung …</div></div>
</div>
<div style="flex:1"></div><div class="lab" style="font-size:14px;font-weight:500;color:var(--mute)">Wer spricht – bis jetzt</div><div class="spkl">${spk([[5,1],[2,2],[6,1],[1,2],[3,1],[1,2],[4,1]], 310)}</div><div class="row xs mu" style="margin-top:-6px"><span style="color:var(--sp1)">■ Dr. Y. 5 Min.</span><span style="margin-left:12px">■ Ich 2 Min.</span></div><div style="height:4px"></div>
<div class="row" style="gap:8px"><span class="btn o sp">${I("flag")}Markieren</span><span class="btn o sp">${I("pause")}Pause</span></div>
<div class="stopfield">${I("stop", "f")}Stopp</div>
<div class="consent">Alle Beteiligten einverstanden?</div>
</div>`) },
    { name: "Zwei Spalten", marke: "",
      text: "Wie ein Drehbuch: links steht, was ich sage, rechts das Gegenüber; die Tasten liegen senkrecht am rechten Rand, gut mit dem Daumen erreichbar.",
      html: scr(`<div class="bd">
<div class="row"><span class="recl"><i></i>07:42</span><span class="sp"></span><span class="xs mu">Arzttermin</span></div>
<div class="row lab" style="gap:0"><span class="sp">Ich</span><span class="sp" style="text-align:right">Dr. Yilmaz</span></div>
<div class="cols">
<p class="r">Die Reizung kommt vom Laufen auf hartem Boden.</p>
<p class="l">Muss ich das operieren lassen?</p>
<p class="r">Nein, erst einmal Physiotherapie, sechs Termine. Ich schreibe Ihnen eine Überweisung<span class="caret"></span></p>
</div>
<div style="flex:1"></div>
<div class="consent">Nur auf diesem iPhone · alle einverstanden?</div>
</div><div class="vkeys"><span>${I("flag")}</span><span>${I("pause")}</span><span class="stop">${I("stop", "f")}</span></div>`) }
  ],
  abstand: { sichtbar: { Farbwelt: "anders", Schrift: "anders", Formen: "anders", Symbole: "anders", Startanordnung: "anders", Wortwahl: "anders" },
    aufbau: { a: "anders", b: "gleich", c: "anders", d: "anders", e: "anders", f: "gleich" },
    notiz: "a große Zeit + Zeiger-Pegel statt Sprecher-Kreisen; b Reihenfolge Kopf–Text–Knöpfe bleibt (vertraut); c Zeiger-Pegel statt Wellenlinie; d breite Stopp-Leiste + eckige Tasten statt runder Knöpfe; e Uhrzeit und Sprecher in Randspalte, Einwilligungs-Zeile fest; f gleich (ein Bildschirm)." }
});

/* ============ 3 ABSCHRIFT ============ */
S.push({
  nr: 3, key: "abschrift", name: "Abschrift", kurz: "Abschrift",
  intro: "Nach dem Stopp: lesen, an eine Stelle springen, Sprecher benennen, teilen.",
  empf: 2,
  varianten: [
    { name: "Reiter oben, Spieler unten", marke: "marktfuehrer",
      text: "Nachzeichnung Otter: runde Umschalter Zusammenfassung/Abschrift, Absätze mit Avatar-Kreis und Name, gespieltes Wort farbig, unten Spieler mit großem runden Play-Knopf.",
      html: scr(`<div class="bd ot">
<div class="row"><span class="ib">${I("back")}</span><span class="sp"></span><span class="ib">${I("share")}</span><span class="ib">${I("more")}</span></div>
<div><div class="h2" style="font-size:21px">Arzttermin Dr. Yilmaz</div><div class="xs mu">14. Dez. · 09:10 · 18 Min.</div></div>
<div class="oseg"><span>Zusammenfassung</span><span class="on">Abschrift</span></div>
<div class="row"><span class="av s" style="--c:var(--sp1)">DY</span><span class="h3">Dr. Yilmaz</span><span class="xs mu">07:12</span></div>
<div class="sm" style="margin-top:-6px">Die Reizung kommt vom Laufen auf hartem Boden, das sieht man oft.</div>
<div class="row"><span class="av s" style="--c:var(--sp2)">AB</span><span class="h3">Anna</span><span class="xs mu">07:31</span></div>
<div class="sm" style="margin-top:-6px">Muss ich das operieren lassen?</div>
<div class="row"><span class="av s" style="--c:var(--sp1)">DY</span><span class="h3">Dr. Yilmaz</span><span class="xs mu">07:36</span></div>
<div class="sm" style="margin-top:-6px">Nein, erst einmal Physiotherapie, sechs Termine. Ich schreibe Ihnen eine <span style="background:var(--ac);color:var(--ac-ink);border-radius:4px;padding:0 3px">Überweisung</span> zum Orthopäden.</div>
<div style="flex:1"></div>
<div class="card opad" style="margin:0 -6px 18px"><div class="otrk"><b style="width:41%"></b></div><div class="row xs mu" style="justify-content:space-between;margin-top:4px"><span>07:36</span><span>18:42</span></div><div class="row" style="justify-content:center;gap:30px;margin-top:6px"><span class="xs">1x</span><span>${I("b15")}</span><span class="oround big">${I("play", "f")}</span><span>${I("f15")}</span><span class="xs">${I("more")}</span></div></div>
</div>`) },
    { name: "Protokoll mit Randspalte", marke: "empfehlung",
      text: "Der Spieler ist ein schmales Band oben mit sichtbaren Markierungen; Uhrzeit und Sprecher-Etikett stehen in der Randspalte, das gespielte Wort ist gelb markiert, Reiter sind Wörter statt Umschalter.",
      html: scr(`<div class="bd">
<div class="row"><span class="ib">${I("back")}</span><span class="lab sp">Gesundheit</span><span class="tbtn">${I("share")}Teilen</span></div>
<div><h1 class="h1" style="font-size:24px">Arzttermin Dr. Yilmaz – Knie</h1><div class="xs mu num" style="margin-top:3px">Mo 14.12. · 09:10–09:29 · 2 Sprecher + 1 unbekannt</div></div>
<div>${tape(41, [18, 60, 77])}<div class="row" style="margin-top:8px"><span class="sq s">${I("play", "f")}</span><span>${I("b15")}</span><span>${I("f15")}</span><span class="sp"></span><span class="num sm">07:36 / 18:42</span><span class="xs tagb">1,0×</span></div></div>
<div class="wtabs"><span class="on">Abschrift</span><span>Wichtige Sätze</span><span>Markiert 3</span></div>
<div class="mgl ruled">
<div class="mg"><div class="l"><b class="num">07:12</b>${who(1, "Dr. Y.")}</div><div class="c">Die Reizung kommt vom Laufen auf hartem Boden, das sieht man oft.</div></div>
<div class="mg"><div class="l"><b class="num">07:31</b>${who(2, "Ich")}</div><div class="c">Muss ich das operieren lassen?</div></div>
<div class="mg"><div class="l"><b class="num">07:36</b>${who(1, "Dr. Y.")}<span class="flagm">${I("flag")}</span></div><div class="c">Nein, erst einmal Physiotherapie, sechs Termine. Ich schreibe Ihnen eine <span class="hl">Überweisung</span> zum Orthopäden.</div></div>
<div class="mg"><div class="l"><b class="num">08:02</b><span class="who q" style="--c:var(--mute)">Wer?</span></div><div class="c mu">Und das Rezept für die Salbe liegt vorne.</div></div>
</div></div>${TAB("g")}`) },
    { name: "Zusammenfassung zuerst", marke: "",
      text: "Oben stehen drei Kernpunkte und die Aufgaben mit Kästchen (nur wenn das iPhone selbst zusammenfassen kann, sonst „Wichtige Sätze“), die volle Abschrift folgt darunter.",
      html: scr(`<div class="bd">
<div class="row"><span class="ib">${I("back")}</span><span class="sp"></span><span class="tbtn">${I("share")}Teilen</span></div>
<h1 class="h1" style="font-size:25px">Arzttermin Dr. Yilmaz</h1>
<div class="box"><div class="lab">Auf diesem iPhone zusammengefasst</div><ul class="pts"><li>Leichte Reizung am Innenmeniskus, nichts gerissen.</li><li>Keine Operation, zuerst sechs Termine Physiotherapie.</li><li>Kontrolle in acht Wochen.</li></ul><div class="lab" style="margin-top:8px">Aufgaben</div><div class="chk"><i></i>Überweisung Orthopädie abholen</div><div class="chk"><i></i>Physiotherapie anrufen</div></div>
<div class="lab">Abschrift</div>
<div class="sm"><b>Dr. Yilmaz</b> <span class="mu num">07:12</span><br>Die Reizung kommt vom Laufen auf hartem Boden, das sieht man oft.</div>
<div class="sm"><b>Ich</b> <span class="mu num">07:31</span><br>Muss ich das operieren lassen?</div>
</div>${TAB("g")}`) },
    { name: "Wortprotokoll", marke: "",
      text: "Gesetzt wie ein Sitzungsprotokoll: Name mit Doppelpunkt vor dem Absatz, Pausen kursiv in Klammern, Zeitmarken klein am rechten Rand; Spieler als Zeile unter dem Titel.",
      html: scr(`<div class="bd">
<div class="row"><span class="ib">${I("back")}</span><span class="sp"></span><span class="tbtn">${I("share")}Teilen</span></div>
<div class="lab">Wortprotokoll · 14. Dezember 2026</div>
<h1 class="h1" style="font-size:25px">Arzttermin Dr. Yilmaz</h1>
<div class="row sm" style="border-top:var(--bw) solid var(--line);border-bottom:var(--bw) solid var(--line);padding:6px 0">${I("play", "f")}<span class="num">07:36 / 18:42</span><span class="sp"></span><span class="xs">Abschrift · Wichtige Sätze · Markiert</span></div>
<div class="proto"><p><span class="tm num">07:12</span><b>Dr. Yilmaz:</b> Die Reizung kommt vom Laufen auf hartem Boden, das sieht man oft.</p><p class="pz">(Pause, 4 Sekunden)</p><p><span class="tm num">07:31</span><b>Ich:</b> Muss ich das operieren lassen?</p><p><span class="tm num">07:36</span><b>Dr. Yilmaz:</b> Nein, erst einmal Physiotherapie, sechs Termine. Ich schreibe Ihnen eine <span class="hl">Überweisung</span> zum Orthopäden.</p><p class="pz">(Papierrascheln)</p></div>
</div>${TAB("g")}`) },
    { name: "Bandzähler unten", marke: "",
      text: "Unten ein festes Bedienfeld wie am Tonbandgerät mit Zählwerk und eckigen Tasten; oben Absätze, die Sprecher als farbiger Balken am linken Rand.",
      html: scr(`<div class="bd">
<div class="row"><span class="ib">${I("back")}</span><span class="h3 sp">Arzttermin Dr. Yilmaz</span><span class="ib">${I("share")}</span></div>
<div class="bar" style="--c:var(--sp1)"><div class="xs mu">Dr. Yilmaz · 07:12</div>Die Reizung kommt vom Laufen auf hartem Boden, das sieht man oft.</div>
<div class="bar" style="--c:var(--sp2)"><div class="xs mu">Ich · 07:31</div>Muss ich das operieren lassen?</div>
<div class="bar" style="--c:var(--sp1)"><div class="xs mu">Dr. Yilmaz · 07:36</div>Nein, erst einmal Physiotherapie, sechs Termine. Ich schreibe Ihnen eine <span class="hl">Überweisung</span>.</div>
<div style="flex:1"></div>
<div class="deck"><div class="row"><span class="counter num">0736</span><span class="sp xs" style="opacity:.8">von 18:42 · 1,0×</span></div>${tape(41, [18, 41, 77], "inv")}<div class="row keys" style="gap:6px"><span>${I("b15")}</span><span class="on">${I("play", "f")}</span><span>${I("f15")}</span><span>${I("flag")}</span></div></div>
</div>${TAB("g")}`) }
  ],
  abstand: { sichtbar: { Farbwelt: "anders", Schrift: "anders", Formen: "anders", Symbole: "anders", Startanordnung: "anders", Wortwahl: "anders" },
    aufbau: { a: "anders", b: "anders", c: "anders", d: "anders", e: "anders", f: "gleich" },
    notiz: "a Randspalten-Protokoll statt Avatar-Absätzen; b Spieler oben statt unten; c Band mit Markierungs-Strichen statt Schieberegler; d eckige Play-Taste im Band, „Teilen“ als beschrifteter Knopf; e Sprecher-Etikett + „Wer?“ zum Zuweisen direkt am Absatz; f Reiter Abschrift/Wichtige Sätze/Markiert wie Otter getrennt." }
});

/* ============ 4 ORDNER ============ */
const FIC = { Gesundheit: "heart", Studium: "cap", Schule: "pencil", Arbeit: "case", Wohnung: "home" };
const FOLD = [["Gesundheit", 4, "2 Std. 10 Min.", "heute", 1, "Arzttermin Dr. Yilmaz – Knie", 26], ["Studium", 14, "19 Std.", "Freitag", 2, "Vorlesung Statistik – Kapitel 4", 100], ["Schule", 6, "2 Std. 25 Min.", "gestern", 3, "Elterngespräch Klasse 3b", 30], ["Arbeit", 11, "6 Std. 40 Min.", "Donnerstag", 2, "Kundentermin Bäckerei Ostermann", 48], ["Wohnung", 3, "41 Min.", "heute", 1, "Wohnungsübergabe Lindenstr. 12", 10]];
S.push({
  nr: 4, key: "ordner", name: "Ordner", kurz: "Ordner",
  intro: "Gespräche sortieren. Beim Marktführer ist „Ordner anlegen“ schwer zu finden (Kritik im Leitbild).",
  empf: 4,
  varianten: [
    { name: "Seitenmenü mit Ordnern", marke: "marktfuehrer",
      text: "Nachzeichnung Otter: Ordner liegen in einem Seitenmenü über der abgedunkelten Startseite, kleines „+“ oben, dazu die Minuten-Anzeige.",
      html: scr(`<div class="bd ot" style="opacity:.35">
<div class="ofield">${I("lupe")}Gespräche durchsuchen</div><div class="card opad" style="height:110px"></div><div class="card opad" style="height:110px"></div><div class="card opad" style="height:110px"></div></div>
<div class="drawer ot"><div class="row"><span class="av" style="--c:var(--ac)">AB</span><div class="sp"><div class="h3">Anna B.</div><div class="xs mu">Basic</div></div></div>
<div class="dl on">${I("home")}Start</div><div class="dl">${I("pad")}Meine Gespräche</div><div class="dl">${I("ich")}Geteilt mit mir</div>
<div class="row" style="margin-top:8px"><span class="xs mu sp" style="font-weight:600">ORDNER</span><span class="xs">${I("plus")}</span></div>
${FOLD.map(f => `<div class="dl">${I("kartei")}<span class="sp">${f[0]}</span><span class="xs mu">${f[1]}</span></div>`).join("")}
<div style="flex:1"></div><div class="xs mu">212 von 300 Minuten genutzt</div><div class="otrk"><b style="width:70%"></b></div></div>`) },
    { name: "Karteikasten", marke: "",
      text: "Ordner sind gestaffelte Karteikarten mit Reiter, Zahl, Gesamtdauer und zuletzt hinzugefügtem Gespräch; „Neuer Ordner“ ist eine breite gestrichelte Leiste ganz oben statt eines kleinen Plus.",
      html: scr(`<div class="bd">
<div><div class="lab">5 Ordner · 47 Gespräche</div><h1 class="h1">Ordner</h1></div>
<div class="newf">${I("plus")}Neuer Ordner</div>
<div class="kartei">${FOLD.map((f, i) => `<div class="kc" style="--c:var(--sp${f[4]})"><span class="kt" style="margin-left:${(i % 3) * 34}%">${f[0]}</span><div class="kb"><div class="row"><span class="h2 sp">${f[0]}</span><span class="num h2">${f[1]}</span></div><div class="xs mu">${f[2]} · zuletzt ${f[3]}</div><div class="q sm clip1">„${f[5]}“</div></div></div>`).join("")}</div>
</div>${TAB("o")}`) },
    { name: "Bandlänge", marke: "",
      text: "Jeder Ordner ist eine Zeile mit einem Band, dessen Länge der aufgenommenen Zeit entspricht; so sieht man sofort, wo am meisten liegt.",
      html: scr(`<div class="bd">
<div class="row"><h1 class="h1 sp">Ordner</h1><span class="tbtn">${I("plus")}Neu</span></div>
<div class="xs mu">Länge des Bandes = aufgenommene Zeit</div>
${FOLD.map(f => `<div class="blen"><div class="row"><span class="h3 sp">${f[0]}</span><span class="sm mu">${f[1]} Gespräche</span></div><div class="row"><span class="bl" style="width:${f[6]}%;background:var(--sp${f[4]})"></span><span class="num xs">${f[2]}</span></div></div>`).join("")}
</div>${TAB("o")}`) },
    { name: "Etiketten-Liste", marke: "empfehlung",
      text: "Kompakte Liste mit farbigem Etikett je Ordner; Bearbeiten und Neu oben rechts, alles auf einen Blick ohne Blättern.",
      html: scr(`<div class="bd">
<div class="row"><h1 class="h1 sp">Ordner</h1><span class="sm" style="text-decoration:underline">Bearbeiten</span></div>
<div class="lines tall">${FOLD.map(f => `<div class="row"><span class="ficon">${I(FIC[f[0]])}</span><div class="sp"><div class="h3">${f[0]}</div><div class="xs mu">${f[1]} Gespräche · ${f[2]}</div></div>${I("chev")}</div>`).join("")}<div class="row mu">${I("plus")}<span class="h3">Neuer Ordner</span></div></div>
</div>${TAB("o")}`) },
    { name: "Ordner mit Vorschau", marke: "",
      text: "Jeder Ordner zeigt seine zwei neuesten Gespräche direkt darunter; ein Tipp auf ein Gespräch öffnet es, ohne erst in den Ordner zu wechseln.",
      html: scr(`<div class="bd">
<div class="row"><h1 class="h1 sp">Ordner</h1><span class="sq s">${I("plus")}</span></div>
<div class="pv"><div class="row"><span class="dot" style="background:var(--sp1)"></span><span class="h2 sp">Gesundheit</span><span class="xs mu">4</span></div><div class="sm">Arzttermin Dr. Yilmaz – Knie <span class="mu num">18:42</span></div><div class="sm">Hausarzt Blutwerte <span class="mu num">09:15</span></div></div>
<div class="pv"><div class="row"><span class="dot" style="background:var(--sp2)"></span><span class="h2 sp">Studium</span><span class="xs mu">23</span></div><div class="sm">Vorlesung Statistik – Kapitel 4 <span class="mu num">1:21:40</span></div><div class="sm">Sprechstunde Prof. Hahn <span class="mu num">14:02</span></div></div>
<div class="pv"><div class="row"><span class="dot" style="background:var(--sp3)"></span><span class="h2 sp">Schule</span><span class="xs mu">6</span></div><div class="sm">Elterngespräch Klasse 3b <span class="mu num">24:05</span></div><div class="sm">Elternabend Herbst <span class="mu num">58:30</span></div></div>
<div class="sm mu">+ 2 weitere Ordner</div>
</div>${TAB("o")}`) }
  ],
  abstand: { sichtbar: { Farbwelt: "anders", Schrift: "anders", Formen: "anders", Symbole: "anders", Startanordnung: "anders", Wortwahl: "anders" },
    aufbau: { a: "anders", b: "anders", c: "gleich", d: "anders", e: "anders", f: "anders" },
    notiz: "a Karteikarten statt Menüzeilen; b „Neuer Ordner“ zuerst; c keine Diagramme bei beiden; d breite Leiste statt kleinem Plus; e Zahl + Dauer + letztes Gespräch je Ordner; f eigener Reiter statt Seitenmenü." }
});

/* ============ 5 SUCHE ============ */
S.push({
  nr: 5, key: "suche", name: "Suche", kurz: "Suche",
  intro: "Ein Wort in allen Abschriften finden und direkt an die Stelle springen.",
  empf: 5,
  varianten: [
    { name: "Ergebniskarten", marke: "marktfuehrer",
      text: "Nachzeichnung Otter: rundes Suchfeld, runde Filter-Chips, Ergebnisse als Karten mit Titel, Datum und markiertem Wort.",
      html: scr(`<div class="bd ot">
<div class="ofield" style="color:var(--fg)">${I("lupe")}Überweisung<span class="sp"></span>${I("x")}</div>
<div class="row" style="gap:6px"><span class="ochip on">Alle</span><span class="ochip">Meine</span><span class="ochip">Geteilt</span><span class="ochip">Datum</span></div>
<div class="xs mu">3 Gespräche</div>
<div class="card opad"><div class="h3">Arzttermin Dr. Yilmaz</div><div class="xs mu">14. Dez. · 18 Min.</div><div class="sm" style="margin-top:6px">… schreibe ich Ihnen eine <span class="omark">Überweisung</span> zum Orthopäden …</div></div>
<div class="card opad"><div class="h3">Hausarzt Blutwerte</div><div class="xs mu">3. Feb. · 9 Min.</div><div class="sm" style="margin-top:6px">… die <span class="omark">Überweisung</span> gilt ein Quartal …</div></div>
<div class="card opad"><div class="h3">Übergabe Lindenstraße 12</div><div class="xs mu">14. Dez. · 12 Min.</div><div class="sm" style="margin-top:6px">… die Kaution kommt per <span class="omark">Überweisung</span> zurück …</div></div>
</div>${OTAB("s")}`) },
    { name: "Fundstellen mit Randzeit", marke: "",
      text: "Treffer sind nach Gespräch gruppiert, jede Fundstelle hat ihre Uhrzeit in der Randspalte und „Zur Stelle“ springt direkt in die Abschrift; oben steht die Zahl der Stellen statt einer Kartenliste.",
      html: scr(`<div class="bd">
<div class="sfield">${I("lupe")}<b>Überweisung</b><span class="sp"></span>${I("x")}</div>
<div class="wtabs"><span class="on">Alle</span><span>Gesundheit</span><span>Wohnung</span><span>Zeitraum ▾</span></div>
<h2 class="h2" style="font-size:22px">5 Stellen in 3 Gesprächen</h2>
<div class="mgl">
<div class="mg day"><div class="l"></div><div class="c"><span class="h3">Arzttermin Dr. Yilmaz – Knie</span><span class="xs mu">heute</span></div></div>
<div class="mg"><div class="l"><b class="num">07:36</b>${who(1, "Dr. Y.")}</div><div class="c sm">… schreibe ich Ihnen eine <span class="hl">Überweisung</span> zum Orthopäden. <span class="go">Zur Stelle ›</span></div></div>
<div class="mg"><div class="l"><b class="num">16:02</b>${who(2, "Ich")}</div><div class="c sm">Brauche ich für die Physio auch eine <span class="hl">Überweisung</span>? <span class="go">Zur Stelle ›</span></div></div>
<div class="mg day"><div class="l"></div><div class="c"><span class="h3">Wohnungsübergabe Lindenstr. 12</span><span class="xs mu">heute</span></div></div>
<div class="mg"><div class="l"><b class="num">10:05</b>${who(3, "Hr. Kurz")}</div><div class="c sm">Die Kaution kommt per <span class="hl">Überweisung</span> zurück. <span class="go">Zur Stelle ›</span></div></div>
<div class="mg day"><div class="l"></div><div class="c"><span class="h3">Hausarzt Blutwerte</span><span class="xs mu">3. Feb.</span></div></div>
<div class="mg"><div class="l"><b class="num">04:51</b>${who(1, "Dr. S.")}</div><div class="c sm">Die <span class="hl">Überweisung</span> gilt ein Quartal. <span class="go">Zur Stelle ›</span></div></div>
</div></div>${TAB("s")}`) },
    { name: "Treffer auf dem Band", marke: "",
      text: "Jedes Gespräch zeigt ein Band über die ganze Länge, auf dem die Treffer als Striche liegen; ein Tipp auf einen Strich spielt die Stelle ab.",
      html: scr(`<div class="bd">
<div class="sfield">${I("lupe")}<b>Überweisung</b><span class="sp"></span>${I("x")}</div>
<div class="lab">5 Stellen · Striche zeigen, wo im Gespräch</div>
<div class="hitb"><div class="row"><span class="h3 sp">Arzttermin Dr. Yilmaz</span><span class="num xs mu">18:42</span></div>${tape(0, [41, 86])}<div class="sm">… eine <span class="hl">Überweisung</span> zum Orthopäden …</div></div>
<div class="hitb"><div class="row"><span class="h3 sp">Wohnungsübergabe Lindenstr.</span><span class="num xs mu">12:18</span></div>${tape(0, [82])}<div class="sm">… per <span class="hl">Überweisung</span> zurück.</div></div>
<div class="hitb"><div class="row"><span class="h3 sp">Hausarzt Blutwerte</span><span class="num xs mu">09:15</span></div>${tape(0, [52, 70])}<div class="sm">Die <span class="hl">Überweisung</span> gilt ein Quartal.</div></div>
</div>${TAB("s")}`) },
    { name: "Vor dem Tippen", marke: "",
      text: "Bevor man tippt, schlägt die Suche zuletzt gesuchte Wörter, Personen und Ordner vor; so findet man oft ohne Tastatur ans Ziel.",
      html: scr(`<div class="bd">
<h1 class="h1">Suche</h1>
<div class="sfield">${I("lupe")}<span class="mu">Wort, Person oder Ordner</span></div>
<div class="lab">Zuletzt gesucht</div>
<div class="lines"><div class="row">${I("lupe")}<span class="sp">Überweisung</span></div><div class="row">${I("lupe")}<span class="sp">Kaution</span></div><div class="row">${I("lupe")}<span class="sp">Klassenfahrt</span></div></div>
<div class="lab">Personen</div>
<div class="row" style="flex-wrap:wrap;gap:6px">${who(1, "Dr. Yilmaz")}${who(3, "Frau Kraus")}${who(2, "Prof. Hahn")}${who(1, "Hr. Kurz")}</div>
<div class="lab">Ordner</div>
<div class="row" style="flex-wrap:wrap;gap:6px"><span class="fl" style="--c:var(--sp1)">Gesundheit</span><span class="fl" style="--c:var(--sp2)">Studium</span><span class="fl" style="--c:var(--sp3)">Schule</span></div>
</div>${TAB("s")}`) },
    { name: "Satzliste", marke: "empfehlung",
      text: "Nur die gefundenen Sätze untereinander, neuester zuerst, die Quelle klein darunter; sehr dicht, gut zum Überfliegen.",
      html: scr(`<div class="bd">
<div class="sfield">${I("lupe")}<b>Überweisung</b><span class="sp"></span><span class="xs mu">5</span></div>
<div class="mgl rmg">
<div class="mg"><div class="l">bei<b>07:36</b></div><div class="c"><div>„… Ich schreibe Ihnen eine <span class="hl">Überweisung</span> zum Orthopäden.“</div><div class="xs mu">Arzttermin · heute</div></div></div>
<div class="mg"><div class="l">bei<b>16:02</b></div><div class="c"><div>„Brauche ich für die Physio auch eine <span class="hl">Überweisung</span>?“</div><div class="xs mu">Arzttermin · heute</div></div></div>
<div class="mg"><div class="l">bei<b>10:05</b></div><div class="c"><div>„Die Kaution kommt per <span class="hl">Überweisung</span> zurück.“</div><div class="xs mu">Übergabe Lindenstraße · heute</div></div></div>
<div class="mg"><div class="l">bei<b>04:51</b></div><div class="c"><div>„Die <span class="hl">Überweisung</span> gilt ein Quartal.“</div><div class="xs mu">Hausarzt · 3. Feb.</div></div></div>
<div class="mg"><div class="l">bei<b>06:20</b></div><div class="c"><div>„Ohne <span class="hl">Überweisung</span> zahlen Sie selbst.“</div><div class="xs mu">Hausarzt · 3. Feb.</div></div></div>
</div></div></div>${TAB("s")}`) }
  ],
  abstand: { sichtbar: { Farbwelt: "anders", Schrift: "anders", Formen: "anders", Symbole: "anders", Startanordnung: "anders", Wortwahl: "anders" },
    aufbau: { a: "anders", b: "anders", c: "gleich", d: "anders", e: "anders", f: "anders" },
    notiz: "a Fundstellen-Zeilen statt Karten; b Zahl der Stellen als Überschrift; c keine Diagramme; d „Zur Stelle“ je Fundstelle statt ganzer Karte; e mehrere Stellen je Gespräch gruppiert mit Sprecher; f Suche als eigener Reiter statt Feld auf der Startseite." }
});

/* ============ 6 BEZAHLSEITE ============ */
const ROWS = [["Aufnehmen und Abschrift", "✓", "✓"], ["Gespräche je Woche", "3", "unbegrenzt"], ["Länge je Gespräch", "ohne Grenze", "ohne Grenze"], ["Suche in allen Abschriften", "✓", "✓"], ["Export als PDF und Untertitel", "–", "✓"], ["Ordner", "2", "unbegrenzt"], ["Zusammenfassung*", "–", "✓"]];
S.push({
  nr: 6, key: "bezahl", name: "Bezahlseite", kurz: "Bezahl",
  intro: "Erscheint erst nach der ersten fertigen Abschrift. Ehrlich: was gratis bleibt, was das Abo kostet, wann abgebucht wird.",
  empf: 5,
  varianten: [
    { name: "Upgrade-Seite mit Vorteilsliste", marke: "marktfuehrer",
      text: "Nachzeichnung Otter: großer Titel, Vorteile mit Häkchen, runder Umschalter Monat/Jahr, großer runder Knopf „Kostenlos testen“, Kleingedrucktes unten.",
      html: scr(`<div class="bd ot">
<div class="row"><span class="ib">${I("x")}</span></div>
<div class="h1" style="font-size:28px;text-align:center;font-family:var(--font);font-weight:700">Mehr mit Pro</div>
<div class="sm mu" style="text-align:center">Mehr Minuten, mehr Funktionen.</div>
<div class="olist">${["1.200 Minuten im Monat", "90 Minuten je Gespräch", "Dateien hochladen", "Erweiterte Suche", "Export in mehrere Formate"].map(t => `<div class="row"><span class="ochk">${I("check")}</span>${t}</div>`).join("")}</div>
<div class="oseg"><span>Monatlich</span><span class="on">Jährlich</span></div>
<div style="text-align:center"><div class="h1" style="font-family:var(--font);font-weight:700;font-size:30px">8,33 €<span class="sm mu" style="font-weight:400"> / Monat</span></div><div class="xs mu">jährlich abgerechnet</div></div>
<div style="flex:1"></div>
<div class="obtn">Kostenlos testen</div>
<div class="xs mu" style="text-align:center;margin-bottom:22px">Abo verlängert sich automatisch. Nutzungsbedingungen · Datenschutz</div>
</div>`) },
    { name: "Gegenüberstellung mit Erinnerungsband", marke: "",
      text: "Eine Tabelle „Bleibt gratis | Mit Plus“ statt Vorteilsliste, darunter ein Band Heute – Erinnerung – erste Abbuchung; Jahr und Monat als eckige Wahlzeilen, „Gratis weiter“ ist ein gleich großer Knopf.",
      html: scr(`<div class="bd" style="gap:10px">
<div class="row"><span class="lab sp">Wortlaut Plus</span><span class="sm" style="text-decoration:underline">Schließen</span></div>
<h1 class="h1" style="font-size:26px">Gratis bleibt viel.<br>Plus gibt dazu.</h1>
<table class="cmp"><tr><th></th><th>Gratis</th><th>Plus</th></tr>${ROWS.map(r => `<tr><td>${r[0]}</td><td>${r[1]}</td><td><b>${r[2]}</b></td></tr>`).join("")}</table>
<div class="tl"><div class="tln"><i style="left:0"></i><i style="left:70%"></i><i style="left:100%"></i></div><div class="row xs"><span class="sp"><b>Heute</b><br>Test beginnt</span><span class="sp" style="text-align:center"><b>Tag 5</b><br>wir erinnern</span><span class="sp" style="text-align:right"><b>Tag 7</b><br>erste Abbuchung</span></div></div>
<div class="plan on"><span class="rd"></span><span class="sp"><b>Jahr</b> <span class="num">39,99 €</span> <span class="xs mu">= 3,33 € im Monat</span></span><span class="stamp" style="font-size:8.5px">−44 %</span></div>
<div class="plan"><span class="rd"></span><span class="sp"><b>Monat</b> <span class="num">5,99 €</span></span></div>
<div class="row" style="gap:8px"><span class="btn sp">7 Tage testen</span><span class="btn o sp">Gratis weiter</span></div>
<div class="xs mu" style="margin-bottom:20px">Beispielpreise. Kein Wochenabo. Kündbar in den iPhone-Einstellungen. *nur wenn Ihr iPhone das selbst kann.</div>
</div>`) },
    { name: "Ein Satz, ein Preis", marke: "",
      text: "Sehr kurz: ein Satz, was Plus kann, ein Preis pro Jahr, ein Knopf; die volle Tabelle liegt hinter „Was genau?“.",
      html: scr(`<div class="bd">
<div class="row"><span class="sp"></span><span class="ib">${I("x")}</span></div>
<div style="flex:.6"></div>
<div class="lab">Ihre erste Abschrift ist fertig.</div>
<h1 class="h1" style="font-size:36px">Unbegrenzt mitschreiben, als PDF teilen.</h1>
<div class="h2" style="font-family:var(--font);font-weight:500">39,99 € im Jahr. 7 Tage gratis, Erinnerung an Tag 5.</div>
<div class="sm" style="text-decoration:underline">Was genau bleibt gratis?</div>
<div style="flex:1"></div>
<span class="btn">7 Tage testen</span>
<span class="btn o">Ohne Abo weiter</span>
<div class="xs mu" style="margin-bottom:20px">Beispielpreis. Auch als Monatsabo: 5,99 €.</div>
</div>`) },
    { name: "Erst fragen, dann vorschlagen", marke: "",
      text: "Die Seite fragt zuerst, wie oft man aufnimmt, und schlägt dann ehrlich vor: bei wenig Gesprächen reicht gratis.",
      html: scr(`<div class="bd">
<div class="row"><span class="lab sp">Passt gratis für Sie?</span><span class="ib">${I("x")}</span></div>
<h1 class="h1" style="font-size:28px">Wie oft nehmen Sie Gespräche auf?</h1>
<div class="plan"><span class="rd"></span><span class="sp"><b>Ab und zu</b><br><span class="xs mu">bis 3 in der Woche</span></span></div>
<div class="plan on"><span class="rd"></span><span class="sp"><b>Oft</b><br><span class="xs mu">Vorlesungen, Kundentermine</span></span></div>
<div class="box"><div class="lab">Unser Vorschlag</div><div class="h3">Plus im Jahr: 39,99 €</div><div class="sm">Unbegrenzte Gespräche, Export als PDF und Untertitel, Ordner. Bei „ab und zu“ reicht gratis.</div></div>
<div style="flex:1"></div>
<span class="btn">7 Tage testen</span>
<div class="xs mu" style="margin-bottom:20px">Erinnerung an Tag 5, Abbuchung an Tag 7. Beispielpreise.</div>
</div>`) },
    { name: "Preis-Etiketten", marke: "empfehlung",
      text: "Zwei große Preis-Etiketten nebeneinander (Jahr, Monat), darunter drei Zeilen, was Plus dazugibt; der Test-Ablauf steht direkt auf dem Knopf.",
      html: scr(`<div class="bd">
<div class="row"><span class="sp"></span><span class="ib">${I("x")}</span></div>
<h1 class="h1" style="font-size:30px">Wortlaut Plus</h1>
<div class="row" style="gap:10px;align-items:stretch"><div class="ptag on"><span class="lab">Jahr</span><span class="num big" style="white-space:nowrap">39,99<small>€</small></span><span class="xs">3,33 € im Monat</span></div><div class="ptag"><span class="lab">Monat</span><span class="num big" style="white-space:nowrap">5,99<small>€</small></span><span class="xs">pro Monat</span></div></div>
<div><div class="ben">${I("pad")}<div>Unbegrenzt viele Gespräche<small>gratis: 3 pro Woche</small></div></div><div class="ben">${I("share")}<div>Export als PDF, Text und Untertitel<small>mit Sprechern und Zeitmarken</small></div></div><div class="ben">${I("flag")}<div>Wichtige Sätze und Zusammenfassung<small>auf dem iPhone erstellt</small></div></div><div class="ben">${I("lock")}<div>Bleibt alles auf Ihrem iPhone<small>auch mit Plus – nichts wird hochgeladen</small></div></div></div>
<div style="flex:1"></div>
<div class="xs" style="margin-bottom:6px">7 Tage kostenlos, danach 39,99 € pro Jahr. Verlängert sich automatisch, jederzeit in den Einstellungen kündbar.</div><span class="btn" style="height:58px;flex-direction:column;gap:0">7 Tage testen<small class="xs" style="font-weight:500">Erinnerung an Tag 5</small></span>
<div class="sm" style="text-align:center;text-decoration:underline;margin-bottom:20px">Gratis weiter nutzen</div>
</div>`) }
  ],
  abstand: { sichtbar: { Farbwelt: "anders", Schrift: "anders", Formen: "anders", Symbole: "anders", Startanordnung: "anders", Wortwahl: "anders" },
    aufbau: { a: "anders", b: "anders", c: "anders", d: "anders", e: "anders", f: "gleich" },
    notiz: "a Vergleichstabelle statt Häkchen-Liste; b Tabelle → Zeitband → Pläne; c Zeitband Heute–Erinnerung–Abbuchung (Otter: keins); d zwei gleich große Knöpfe nebeneinander statt eines großen runden; e gratis und Plus nebeneinander; f eine Seite wie bei Otter." }
});

/* ============ 7 ICH ============ */
S.push({
  nr: 7, key: "ich", name: "Ich (Profil)", kurz: "Ich",
  intro: "Speicher, Sprache der Erkennung, Export, Einwilligungs-Hinweis, Abo. Kein Konto nötig.",
  empf: 2,
  varianten: [
    { name: "Konto mit Minutenbalken", marke: "marktfuehrer",
      text: "Nachzeichnung Otter: runder Avatar, Name und E-Mail, Tarif-Chip, Minuten-Balken, darunter Zeilen mit Symbolen bis „Abmelden“.",
      html: scr(`<div class="bd ot">
<div class="h3" style="text-align:center">Konto</div>
<div style="text-align:center"><span class="av xl" style="--c:var(--ac)">AB</span><div class="h2" style="font-family:var(--font);font-weight:700;margin-top:8px">Anna B.</div><div class="xs mu">anna@beispiel.de</div><span class="ochip" style="display:inline-block;margin-top:6px">Basic</span></div>
<div class="card opad"><div class="row sm"><span class="sp">Minuten diesen Monat</span><b>212 / 300</b></div><div class="otrk" style="margin-top:8px"><b style="width:70%"></b></div></div>
<div class="card" style="padding:0 14px">${[["ich", "Kontoeinstellungen"], ["cal", "Kalender verbinden"], ["share", "Verbundene Apps"], ["help", "Hilfe"], ["x", "Abmelden"]].map(r => `<div class="orow">${I(r[0])}<span class="sp">${r[1]}</span>${I("chev")}</div>`).join("")}</div>
</div>${OTAB("k")}`) },
    { name: "Datenblatt des iPhones", marke: "empfehlung",
      text: "Statt Avatar und Minutenbalken steht oben ein Datenblatt „Wohin gehen Ihre Gespräche? Nirgendwohin.“ mit 0 Byte übertragen, darunter ein geteilter Speicherstreifen und Einstellungen mit Randspalten-Etiketten.",
      html: scr(`<div class="bd">
<h1 class="h1">Ich</h1>
<div class="sheet"><div class="trust">${I("lock")}Wohin gehen Ihre Gespräche?</div><div class="h2" style="font-size:24px">Nirgendwohin.</div><div class="sr"><span>Ton</span><b>auf diesem iPhone</b></div><div class="sr"><span>Abschrift</span><b>auf diesem iPhone</b></div><div class="sr"><span>Übertragen</span><b class="num">0 Byte</b></div><span class="stamp corner">Geprüft</span></div>
<div class="row" style="padding:2px 2px 0"><span class="lab sp">Speicher</span><span class="sm">Wortlaut belegt <b class="num">2,1 GB</b></span></div>
<div class="row xs mu" style="gap:12px;margin-top:-4px;padding:0 2px"><span>Ton 2,1 GB</span><span>Text 18 MB</span><span>38 Gespräche</span></div>
<div class="mgl set noline">
<div class="mg"><div class="l lab">Erkennung</div><div class="c row"><span class="sp">Deutsch · geladen</span>${I("chev")}</div></div>
<div class="mg"><div class="l lab">Export</div><div class="c row"><span class="sp">PDF mit Zeitmarken</span>${I("chev")}</div></div>
<div class="mg"><div class="l lab">Hinweis</div><div class="c row"><span class="sp">Vor jeder Aufnahme an Einwilligung erinnern</span><span class="tg on"></span></div></div>
<div class="mg"><div class="l lab">Abo</div><div class="c row"><span class="sp">Gratis · 2 von 3 diese Woche</span>${I("chev")}</div></div>
<div class="mg"><div class="l lab">Löschen</div><div class="c row danger"><span class="sp">Alle Gespräche löschen</span></div></div>
</div></div>${TAB("i")}`) },
    { name: "Gruppierte Einstellungen", marke: "",
      text: "Aufgebaut wie die iPhone-Einstellungen: Gruppen mit Überschrift, Schalter direkt in der Zeile; vertraut, aber ohne eigenes Gesicht.",
      html: scr(`<div class="bd">
<h1 class="h1">Ich</h1>
<div class="lab">Aufnahme</div>
<div class="grp"><div class="row"><span class="sp">Sprache</span><span class="mu sm">Deutsch</span></div><div class="row"><span class="sp">An Einwilligung erinnern</span><span class="tg on"></span></div><div class="row"><span class="sp">Live-Aktivität</span><span class="tg on"></span></div></div>
<div class="lab">Teilen</div>
<div class="grp"><div class="row"><span class="sp">Format</span><span class="mu sm">PDF</span></div><div class="row"><span class="sp">Sprecher zeigen</span><span class="tg on"></span></div><div class="row"><span class="sp">Zeitmarken zeigen</span><span class="tg"></span></div></div>
<div class="lab">Daten</div>
<div class="grp"><div class="row"><span class="sp">Speicher</span><span class="mu sm">2,1 GB</span></div><div class="row"><span class="sp">Datenblatt</span><span class="mu sm">nichts übertragen</span></div><div class="row" style="color:var(--rec)"><span class="sp">Alle Gespräche löschen</span></div></div>
</div>${TAB("i")}`) },
    { name: "Speicher je Ordner", marke: "",
      text: "Oben der Speicher als Balken je Ordner mit „Ton löschen, Text behalten“ – wer wenig Platz hat, sieht sofort, wo er sparen kann.",
      html: scr(`<div class="bd">
<h1 class="h1">Ich</h1>
<div class="lab">Speicher auf diesem iPhone · 2,1 GB</div>
${FOLD.map(f => `<div class="blen"><div class="row"><span class="sm sp">${f[0]}</span><span class="num xs mu">${(f[6] * 0.012).toFixed(2).replace(".", ",")} GB</span></div><span class="bl" style="width:${f[6]}%;background:var(--sp${f[4]})"></span></div>`).join("")}
<span class="btn o">Ton älter als 1 Jahr löschen, Text behalten</span>
<div class="lines"><div class="row"><span class="sp">Sprache der Erkennung</span><span class="sm mu">Deutsch</span></div><div class="row"><span class="sp">Export</span><span class="sm mu">PDF</span></div><div class="row"><span class="sp">Abo</span><span class="sm mu">Gratis</span></div></div>
</div>${TAB("i")}`) },
    { name: "Was möchten Sie ändern?", marke: "",
      text: "Statt Einstellungsliste große Fragen als Textknöpfe („Andere Sprache erkennen“, „Weniger Platz brauchen“); für Menschen, die Einstellungen sonst meiden.",
      html: scr(`<div class="bd">
<h1 class="h1">Was möchten Sie ändern?</h1>
${["Eine andere Sprache erkennen", "Weniger Speicher brauchen", "Anders teilen (PDF, Text, Untertitel)", "Erinnerung an Einwilligung", "Mein Abo ansehen", "Alles löschen"].map((t, i) => `<div class="qbtn${i === 5 ? " warn" : ""}"><span class="sp">${t}</span>${I("chev")}</div>`).join("")}
<div class="xs mu">Wortlaut hat kein Konto und überträgt nichts.</div>
</div>${TAB("i")}`) }
  ],
  abstand: { sichtbar: { Farbwelt: "anders", Schrift: "anders", Formen: "anders", Symbole: "anders", Startanordnung: "anders", Wortwahl: "anders" },
    aufbau: { a: "anders", b: "anders", c: "anders", d: "gleich", e: "anders", f: "gleich" },
    notiz: "a Datenblatt statt Avatar; b Datenblatt → Speicher → Einstellungen; c geteilter Speicherstreifen statt Minutenbalken; d Zeilen mit Pfeil wie üblich; e Einstellungen mit Etikett in Randspalte; f ein Bildschirm wie bei Otter." }
});

module.exports = S;
