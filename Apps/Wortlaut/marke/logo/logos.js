// Claude-Logoentwürfe für Fonotinta (Runde 1). Hell: Weiß, Dunkel: #0B0B0F. Akzent Kopiertinte #8C1C9A (v9; Orange ist an Estimaro vergeben).
const O = "#8C1C9A";
const L = {
  A: { name: "Welle wird Satz mit Punkt", idee: "Gesprochenes (Welle) wird zu einer geschriebenen Zeile und endet mit einem Punkt – Wort für Wort, abgeschlossen.",
    svg: (bg, fg) => `<rect width="1024" height="1024" fill="${bg}"/><g transform="translate(512 512) scale(1.32) translate(-500 -512)"><path d="M190 512 Q240 352 290 512 T390 512 T490 512 L680 512" fill="none" stroke="${O}" stroke-width="70" stroke-linecap="round" stroke-linejoin="round"/><circle cx="800" cy="512" r="62" fill="${fg}"/></g>` },
  B: { name: "F aus Zeitspalte", idee: "Die Zeitspalte der App (senkrechter oranger Strich) mit zwei Zeilen bildet ein F; die obere Zeile beginnt als Tonwelle.",
    svg: (bg, fg) => `<rect width="1024" height="1024" fill="${bg}"/><g transform="translate(512 512) scale(1.25) translate(-516 -512)"><rect x="292" y="232" width="72" height="560" rx="36" fill="${O}"/><path d="M440 340 Q470 270 500 340 T560 340" fill="none" stroke="${O}" stroke-width="56" stroke-linecap="round"/><path d="M560 340 L740 340 M440 512 L650 512" fill="none" stroke="${fg}" stroke-width="56" stroke-linecap="round"/></g>` },
  C: { name: "Tintentropfen mit Welle", idee: "Ein Tropfen frischer Tinte, durch den eine Stimme läuft: Ton wird zu Tinte.",
    svg: (bg, fg) => `<rect width="1024" height="1024" fill="${bg}"/><path d="M512 170 C590 280 770 450 770 630 A258 258 0 0 1 254 630 C254 450 434 280 512 170 Z" fill="${O}"/><path d="M330 640 Q375 545 420 640 T510 640 T600 640 T690 640" fill="none" stroke="${bg}" stroke-width="46" stroke-linecap="round" stroke-linejoin="round"/>` },
  D: { name: "Zwei Stimmen, eine Zeile", idee: "Zwei Sprechblasen-Punkte (zwei Sprecher) laufen in eine gemeinsame Schreibzeile – Gespräch wird Mitschrift.",
    svg: (bg, fg) => `<rect width="1024" height="1024" fill="${bg}"/><circle cx="330" cy="400" r="92" fill="${O}"/><circle cx="330" cy="640" r="92" fill="${fg}"/><path d="M480 400 L760 400 M480 640 L680 640" fill="none" stroke="${fg}" stroke-width="56" stroke-linecap="round"/><path d="M480 520 L720 520" fill="none" stroke="${O}" stroke-width="56" stroke-linecap="round"/>` }
};
module.exports = L;
if (require.main === module) {
  const fs = require("fs");
  for (const [k, v] of Object.entries(L)) for (const [m, bg, fg] of [["hell", "#FFFFFF", "#0F1115"], ["dunkel", "#0B0B0F", "#F5F6F8"]])
    fs.writeFileSync(`fonotinta-${k}-${m}.svg`, `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">${v.svg(bg, fg)}</svg>\n`);
}
