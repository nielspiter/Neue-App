const fs=require("fs");const B=require("./bewertung.js"),S=require("./screens.js"),T=require("./themes.js");
const f=n=>n.toFixed(2).replace(".",",");
let m=`# Wortlaut: Selbstbewertung der Entwürfe (Claude, Fassung 3)

Stand 14.12.2026 · Seite: \`auswahl.html\` · Bilder: \`bilder-v3/\` · Daten: \`stile.json\`, \`varianten.json\`.
Gewichte nach SOLL Nachtrag 17:15: **A** Hauptaufgabe schnell 25 % · **B** lesbar 20 % · **C** ehrlich 15 % · **D** vertrauter Ablauf 10 % ·
**E** eigenständig inkl. kein KI-Look 20 % · **F** baubar/robust (8 Sprachen, große Schrift, kleine iPhones) 10 %. Punkte 1–5, Summe gewichtet (max. 5,00).
Variante 1 ist je Bildschirm die Nachzeichnung von Otter und wird nicht bewertet (kann nicht Platz 1 werden).
Nur ein Bewerter (dieser Chat). Gegenprobe durch zweites Modell/Astra und Graustufen-Vergleich stehen noch aus.

`;
for(const s of S){
 m+=`## ${s.nr} · ${s.name}\n\n| Variante | A | B | C | D | E | F | Summe | Begründung |\n|---|---|---|---|---|---|---|---|---|\n`;
 const sc=B.screens[s.key];
 const best=Object.entries(sc).sort((a,b)=>b[1].summe-a[1].summe||b[1].A-a[1].A)[0][0];
 for(let i=2;i<=5;i++){const o=sc[i];m+=`| ${i} ${s.varianten[i-1].name}${+best===i?" **(Platz 1)**":""} | ${o.A} | ${o.B} | ${o.C} | ${o.D} | ${o.E} | ${o.F} | **${f(o.summe)}** | ${o.warum} |\n`;}
 if(+best!==s.empf) throw new Error("Platz 1 passt nicht: "+s.key);
 const a=s.abstand;
 m+=`\nAbstand Platz 1 zu Otter: sichtbar ${Object.entries(a.sichtbar).map(([k,v])=>k+" "+v).join(", ")} (${Object.values(a.sichtbar).filter(x=>x==="anders").length}/6); Aufbau ${Object.entries(a.aufbau).map(([k,v])=>k+" "+v).join(", ")} (${Object.values(a.aufbau).filter(x=>x==="anders").length}/6). ${a.notiz}\n\n`;
}
m+=`## Grundstile\n\n| Stil | A | B | C | D | E | F | Summe | Begründung |\n|---|---|---|---|---|---|---|---|---|\n`;
for(const t of T){const o=B.themes[t.id];m+=`| ${t.name}${t.marke?" **(Platz 1)**":""} | ${o.A} | ${o.B} | ${o.C} | ${o.D} | ${o.E} | ${o.F} | **${f(o.summe)}** | ${o.warum} |\n`;}
m+=`\n## Markenzeichen (Startbildschirm)\n\n${B.markenzeichen.map(x=>"- "+x).join("\n")}\n\n## KI-Muster\n\n${B.ki_muster_genutzt.map(x=>"- "+x).join("\n")}\n\n## Offen\n\n- Gegenprobe ohne Vorwissen (Unter-Agent/Astra, Graustufen-Bilder \`bilder-v3/grau-*\`) noch nicht gelaufen.\n- Stilregister (\`koordination/STILREGISTER.md\` auf \`cznay1\`) noch nicht um die 5 Stile ergänzt (dieser Lauf durfte nur in \`entwuerfe/\` schreiben).\n- Preise sind Beispiele (Handbuch Teil E offen).\n`;
fs.writeFileSync("/home/user/Neue-App/Apps/Wortlaut/entwuerfe/bewertung-claude.md",m);
