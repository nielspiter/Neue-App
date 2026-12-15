# Gegenlesen: frage-design-lichtprobe-entwurf-1

Stand: 2026-12-15 01:13 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-lichtprobe-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-lichtprobe-soll.md docs/qualitaet/gegenlesen/eingabe/design-lichtprobe/m-1.jpg docs/qualitaet/gegenlesen/eingabe/design-lichtprobe/m-2.jpg docs/qualitaet/gegenlesen/eingabe/design-lichtprobe/m-3.jpg docs/qualitaet/gegenlesen/eingabe/design-lichtprobe/m-4.jpg docs/qualitaet/gegenlesen/eingabe/design-lichtprobe/m-5.jpg · geschätzte Kosten: 1.02 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil: „Küstenabzug“

**Inspiration:** Siebdruckplakate alter Seebäder, die Passmarken einer Druckerei und mit Fettstift kommentierte Kontaktabzüge. Kein nachgebautes Fotolabor-Gerät. Das Bild ist der Arbeitsgegenstand, der Befund die handwerkliche Anweisung daneben.

**Gestalterische Entscheidung:** Zartes Druckrosa als Papier, dunkle Auberginentinte, kräftiges Ultraviolett für Handlungen, Zitronengelb für Markierungen im Bild und Karmin für Abweichungen. Unterschiedlich große Flächen, angeschnittene Abzüge, harte Schnittkanten, keine Schatten. Der Stil soll auch ohne Foto wiedererkennbar sein.

| Bestandteil | Festlegung | Begründung |
|---|---|---|
| Überschriften | Barlow Condensed, 700, 32–48 px | Plakativ, schmal, lässt Platz für längere Übersetzungen. |
| Bedienung und Lesetext | DM Sans, 500–700, 16–18 px | Ruhig, gut unterscheidbare Zahlen und Einheiten. |
| Messwerte | Barlow Condensed, 600–700, 23–30 px | Messwert fällt vor Erklärung ins Auge. |
| Kleine Beschriftungen | DM Sans, 15 px | Auch Bildnummern und Vertragsangaben bleiben lesbar. |
| Eigenes Zeichen | Fünf unterschiedlich hohe Druckstege, von einer Horizontlinie geschnitten | Verbindet Probestreifen und Bildbefund. |
| Befundmarken | Offenes Messkreuz, doppelte Horizontlinie, unterbrochene Fettstiftumrandung | Zeigen Ort und Art des Problems statt allgemeiner Werkzeug-Symbole. |
| Flächen | Schnittkanten, farbige Papierbahnen, einzelne Trennlinien | Keine Sammlung gleichartiger Karten. |

```css
:root {
  --bg: #F7DFED;
  --fg: #241536;
  --mute: #664C69;
  --ac: #4324BE;
  --ac2: #EFF655;
  --ac3: #AC164F;
  --card: #FFF9FC;
  --line: #AF8BAA;
  --radius: 0px;
  --font: "DM Sans", sans-serif;
  --font-head: "Barlow Condensed", sans-serif;
}
```

**Abstand zu CapCut:** Nach den fünf beigelegten Nachzeichnungen sind alle sechs sichtbaren Punkte anders angelegt: Farbwelt, Schrift, Formen, Symbole, Startanordnung und Wortwahl. Die Unterschiede im Aufbau stehen jeweils beim Entwurf.

**Einordnung der Aussagen und Grenzen der Lieferung:**

- **Sicher:** Preise, Gratisumfang, Funktionsumfang und die vier Reiter stammen aus dem Auftrag. Die Entwürfe sind eigenständige statische HTML-Fragmente. Jedes enthält seinen vollständigen Variablensatz und genau ein äußeres `div`. Die SVGs sind eigens gezeichnete Beispielszenen.
- **Aus dem Gedächtnis:** DM Sans und Barlow Condensed sind frei lizenzierte Google Fonts unter der SIL Open Font License. Für die App lokal einschließlich der benötigten lateinischen Zeichensätze bündeln. Kein Abruf bei Google. Eine aktuelle Lizenzprüfung habe ich hier nicht vorgenommen.
- **Entwurfsannahme:** Voll hebt auch das Wochenlimit auf. Das muss vor Veröffentlichung ausdrücklich als Produktentscheidung bestätigt werden.
- **Nicht geprüft:** Tatsächliche Darstellung der eingebetteten Schriften, alle acht Übersetzungen, VoiceOver und reale Geräte. Die Entwürfe verwenden flexible Textflächen, Umbruch, mindestens 44 px große Bedienelemente und vertikalen Überlauf statt abgeschnittener Übersetzungen. Acht Sprachfassungen als bereits geprüft zu bezeichnen, wäre unseriös.

Zwei fachliche Korrekturen am Soll: **+600 K ist hier der Korrekturvorschlag**, keine vermeintlich objektive Messung eines Blaustichs. Und bei der Person sind **−1,3 Stufen der Befund**, während **+1,3 Stufen die vorgeschlagene Reparatur** sind. Der Probestreifen variiert diesen Vorschlag, nicht den unkorrigierten Ausgangswert.

## 2. Bildschirmentwürfe

### Bildschirm 1 Variante X: Der letzte Abzug

Statt CapCuts Projektknopf, Werkzeugreihe und Projektliste stehen ein bereits untersuchter Abzug mit eingezeichnetem Befund, eine echte Belichtungsprobe und die neue Prüfung am unteren Bildschirmrand im Mittelpunkt.

```html
<div id="lp1x" lang="de">
<style>
#lp1x{
 --bg:#F7DFED;--fg:#241536;--mute:#664C69;--ac:#4324BE;
 --ac2:#EFF655;--ac3:#AC164F;--card:#FFF9FC;--line:#AF8BAA;
 --radius:0px;--font:"DM Sans",sans-serif;--font-head:"Barlow Condensed",sans-serif;
 width:390px;height:844px;box-sizing:border-box;overflow:auto;
 background:var(--bg);color:var(--fg);padding:40px 18px 25px;
 display:flex;flex-direction:column;font:500 16px/1.28 var(--font);
 overflow-wrap:anywhere;hyphens:auto;
 & *{box-sizing:border-box}
 &>*{flex:none}
 & button{font:700 16px/1.2 var(--font);min-width:44px;min-height:44px;
 border:0;border-radius:var(--radius);background:var(--bg);color:var(--fg);
 padding:8px;overflow-wrap:anywhere;hyphens:auto}
 & header{display:flex;align-items:center;gap:10px;min-height:49px}
 & header strong{font:700 35px/1 var(--font-head)}
 & header small{margin-left:auto;text-align:right;font-size:15px;color:var(--mute)}
 & .meta{display:flex;justify-content:space-between;gap:10px;
 margin:22px 0 7px;font-size:15px;color:var(--mute)}
 & svg{display:block}
 & .proof{display:grid;grid-template-columns:repeat(5,1fr);gap:3px;margin-top:4px}
 & .proof svg{width:100%;height:55px}
 & .ticket{display:flex;align-items:center;justify-content:space-between;
 gap:10px;text-align:left;background:var(--card);border-left:6px solid var(--ac3);
 padding:13px 12px;min-height:77px}
 & .ticket b{display:block;font:700 27px/1.08 var(--font-head)}
 & .ticket span{color:var(--ac)}
 & .recent{display:flex;align-items:center;justify-content:space-between;margin-top:13px}
 & .recent button{color:var(--ac);padding-right:0}
 & .film{display:grid;grid-template-columns:repeat(4,1fr);gap:5px}
 & .film button{padding:0;background:var(--fg)}
 & .film svg{width:100%;height:68px}
 & footer{margin-top:auto;padding-top:18px}
 & .go{background:var(--ac);color:var(--card);width:100%;min-height:58px;
 font:700 25px/1.1 var(--font-head);display:flex;align-items:center;
 justify-content:center;gap:14px}
 & nav{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));margin-top:13px;
 border-top:1px solid var(--line)}
 & nav button{padding:11px 2px;font-size:15px;color:var(--mute)}
 & nav button:first-child{border-top:4px solid var(--ac);color:var(--ac)}
}
</style>
<header>
 <svg width="37" height="37" viewBox="0 0 37 37" aria-hidden="true">
  <path fill="var(--ac)" d="M1 9h5v23H1zM8 4h5v28H8zM15 1h5v31h-5zM22 6h5v26h-5zM29 12h5v20h-5z"/>
  <path d="M0 23L37 17" stroke="var(--ac2)" stroke-width="4"/>
 </svg>
 <strong>Lichtprobe</strong>
 <small>Diese Woche<br><b>4 von 5 frei</b></small>
</header>
<section class="meta"><span>Zuletzt geprüft</span><span>Rügen · 16:42</span></section>
<svg width="354" height="269" viewBox="0 0 354 269" role="img"
 aria-label="Person am Meer, schiefer Horizont und Gesicht markiert">
 <defs>
  <g id="coast1x">
   <path fill="var(--line)" d="M0 0H354V269H0z"/>
   <circle cx="283" cy="57" r="31" fill="var(--card)"/>
   <path fill="var(--card)" d="M0 53Q48 22 81 53L138 59L0 67Z"/>
   <path fill="var(--ac)" d="M0 142L354 127V269H0Z"/>
   <path fill="var(--card)" d="M0 85L58 97L98 129L121 160L84 184L0 208Z"/>
   <path fill="var(--mute)" d="M0 78L55 86L98 129L36 116L0 124Z"/>
   <path stroke="var(--bg)" stroke-width="3" fill="none"
    d="M87 190l68-8m-26 22l97-6m48-35l62-4m-49 27l66-3M0 230l125-8"/>
   <path fill="var(--fg)" d="M184 162Q160 122 177 91Q187 66 216 75Q247 85 240 119L227 158Z"/>
   <path fill="var(--mute)" d="M191 103L224 92L232 110L242 119L233 124L230 142L212 148L212 173L185 169L195 135Z"/>
   <path fill="var(--fg)" d="M172 106Q176 69 208 73L233 89L204 103L192 124Z"/>
   <path fill="var(--ac3)" d="M143 269L151 192Q158 163 190 155L226 161Q259 171 264 205L283 269Z"/>
   <path fill="var(--bg)" d="M161 174L191 155L228 161L242 177L212 172L190 184Z"/>
   <path fill="var(--card)" d="M278 92l11-5 11 5-11-2zM305 86l8-5 8 5-8-2z"/>
  </g>
 </defs>
 <use href="#coast1x"/>
 <path d="M12 141L342 127M12 134H342" fill="none" stroke="var(--ac2)"
 stroke-width="2.5" stroke-dasharray="21 5"/>
 <path d="M167 115Q163 64 205 61Q252 58 257 111Q264 151 226 162
 Q184 175 165 134M176 86Q198 47 237 68" fill="none"
 stroke="var(--ac2)" stroke-width="3.5"/>
 <path d="M22 115V154M13 134H32M259 100L294 78" stroke="var(--ac2)" stroke-width="3"/>
 <path fill="var(--fg)" d="M11 154H89V189H11Z"/>
 <text x="20" y="179" font-size="22" font-weight="700" fill="var(--ac2)">2,4°</text>
</svg>
<section class="proof" aria-label="Fünf Belichtungsproben des Gesichts">
 <svg viewBox="162 67 94 89" preserveAspectRatio="xMidYMid slice"><use href="#coast1x" style="filter:brightness(.63)"/></svg>
 <svg viewBox="162 67 94 89" preserveAspectRatio="xMidYMid slice"><use href="#coast1x" style="filter:brightness(.86)"/></svg>
 <svg viewBox="162 67 94 89" preserveAspectRatio="xMidYMid slice"><use href="#coast1x" style="filter:brightness(1.1)"/></svg>
 <svg viewBox="162 67 94 89" preserveAspectRatio="xMidYMid slice"><use href="#coast1x" style="filter:brightness(1.37)"/></svg>
 <svg viewBox="162 67 94 89" preserveAspectRatio="xMidYMid slice"><use href="#coast1x" style="filter:brightness(1.65)"/></svg>
</section>
<button class="ticket">
 <b>3 Korrekturen</b>
 <span>Befund öffnen →</span>
</button>
<section class="recent"><b>Zuletzt gewählt</b><button>Alle ansehen</button></section>
<section class="film" aria-label="Bereits freigegebene Fotos">
 <button aria-label="Person am Meer auswählen"><svg viewBox="86 40 246 210"><use href="#coast1x"/></svg></button>
 <button aria-label="Kreideküste auswählen"><svg viewBox="0 55 151 142"><use href="#coast1x"/></svg></button>
 <button aria-label="Möwen auswählen"><svg viewBox="247 15 107 115"><use href="#coast1x"/></svg></button>
 <button aria-label="Meer auswählen"><svg viewBox="260 116 94 100"><use href="#coast1x"/></svg></button>
</section>
<footer>
 <button class="go">
  <svg width="28" height="28" viewBox="0 0 28 28" aria-hidden="true">
   <path d="M2 10V3H10M18 3H26V10M26 18V25H18M10 25H2V18M5 16L23 13"
    fill="none" stroke="var(--ac2)" stroke-width="2.5"/>
  </svg>
  Foto prüfen
 </button>
 <nav aria-label="Hauptnavigation">
  <button aria-current="page">Licht</button><button>Serien</button>
  <button>Archiv</button><button>Profil</button>
 </nav>
</footer>
</div>
```

### Bildschirm 1 Variante Y: Der Auswahltisch

Anstelle eines leeren Projektstarters zeigt der Einstieg eine beschriftete Musterprüfung, eine asymmetrische Auswahl bereits freigegebener Fotos und einen vom Arbeitsbeispiel getrennten Prüfknopf.

```html
<div id="lp1y" lang="de">
<style>
#lp1y{
 --bg:#F7DFED;--fg:#241536;--mute:#664C69;--ac:#4324BE;
 --ac2:#EFF655;--ac3:#AC164F;--card:#FFF9FC;--line:#AF8BAA;
 --radius:0px;--font:"DM Sans",sans-serif;--font-head:"Barlow Condensed",sans-serif;
 width:390px;height:844px;box-sizing:border-box;overflow:auto;background:var(--bg);
 color:var(--fg);padding:0 0 25px;display:flex;flex-direction:column;
 font:500 16px/1.27 var(--font);overflow-wrap:anywhere;hyphens:auto;
 & *{box-sizing:border-box}
 &>*{flex:none}
 & button{font:700 16px/1.2 var(--font);min-width:44px;min-height:44px;
 background:var(--bg);color:var(--fg);padding:8px;border:0;
 border-radius:var(--radius);overflow-wrap:anywhere;hyphens:auto}
 & svg{display:block}
 & header{background:var(--ac);color:var(--card);padding:43px 19px 20px}
 & header section{display:flex;gap:10px;align-items:center}
 & header b{font:700 29px/1 var(--font-head)}
 & header small{margin-left:auto;font-size:15px}
 & h1{font:700 46px/.97 var(--font-head);margin:23px 0 0;max-width:310px}
 & .example{margin:0 19px;background:var(--fg);color:var(--card)}
 & .strips{display:grid;grid-template-columns:repeat(5,1fr);gap:3px;padding:6px 6px 0}
 & .strips svg{width:100%;height:125px}
 & .example p{margin:0;padding:12px;font-size:15px;display:flex;justify-content:space-between;gap:8px}
 & .example b{color:var(--ac2)}
 & main{padding:23px 19px 0}
 & h2{margin:0 0 10px;font:700 27px/1.06 var(--font-head)}
 & .pick{display:grid;grid-template-columns:1.65fr 1fr;gap:7px}
 & .pick button{padding:0;position:relative;background:var(--fg)}
 & .pick svg{width:100%;height:86px}
 & .pick button:first-child{grid-row:span 2;outline:4px solid var(--ac);
 outline-offset:-4px}
 & .pick button:first-child svg{height:179px}
 & .pick span{position:absolute;left:4px;bottom:4px;
 background:var(--ac);color:var(--card);padding:7px 10px;font-size:15px}
 & .other{color:var(--ac);padding-left:0;text-align:left}
 & footer{margin-top:auto;padding:12px 19px 0}
 & .go{width:100%;min-height:58px;background:var(--ac);color:var(--card);
 font:700 26px/1.1 var(--font-head)}
 & nav{margin-top:11px;display:grid;grid-template-columns:repeat(4,minmax(0,1fr))}
 & nav button{font-size:15px;padding:9px 2px;color:var(--mute)}
 & nav button:first-child{background:var(--fg);color:var(--ac2)}
}
</style>
<header>
 <section>
  <svg width="30" height="31" viewBox="0 0 30 31" aria-hidden="true">
   <path fill="var(--card)" d="M0 9H4V29H0ZM6 4H10V29H6ZM12 1H16V29H12ZM18 5H22V29H18ZM24 11H28V29H24Z"/>
   <path d="M0 22L30 16" stroke="var(--ac2)" stroke-width="3"/>
  </svg>
  <b>Lichtprobe</b><small>5 pro Woche gratis</small>
 </section>
 <h1>Welches Bild<br>soll ich prüfen?</h1>
</header>
<section class="example">
 <section class="strips" aria-label="Muster eines Probestreifens">
  <svg viewBox="0 0 66 125" preserveAspectRatio="xMidYMid slice">
   <defs>
    <g id="sample1y">
     <path fill="var(--line)" d="M0 0H330V125H0Z"/>
     <circle cx="265" cy="30" r="20" fill="var(--card)"/>
     <path fill="var(--ac)" d="M0 76L330 62V125H0Z"/>
     <path fill="var(--card)" d="M0 18L43 23L69 39L103 78L62 96L0 110Z"/>
     <path fill="var(--mute)" d="M0 10L43 17L69 39L21 28L0 43Z"/>
     <path fill="var(--fg)" d="M138 96L145 36H168L173 96ZM140 34L156 22L172 34Z"/>
     <path fill="var(--ac3)" d="M145 42H168L170 58H143Z"/>
     <path fill="var(--card)" d="M149 28H163V34H149Z"/>
     <path stroke="var(--bg)" stroke-width="2" d="M103 103L154 101M190 90L244 88M273 107L321 104"/>
    </g>
   </defs>
   <use href="#sample1y" style="filter:brightness(.65)"/>
   <path d="M0 69H66M7 75L66 73" stroke="var(--ac2)" stroke-width="2"/>
  </svg>
  <svg viewBox="66 0 66 125"><use href="#sample1y" style="filter:brightness(.82)"/>
   <path d="M66 69H132M66 73L132 70" stroke="var(--ac2)" stroke-width="2"/></svg>
  <svg viewBox="132 0 66 125"><use href="#sample1y"/>
   <path d="M132 69H198M132 70L198 68M143 16L134 20V40M176 17L185 21V40"
    fill="none" stroke="var(--ac2)" stroke-width="2.5"/></svg>
  <svg viewBox="198 0 66 125"><use href="#sample1y" style="filter:brightness(1.19)"/>
   <path d="M198 69H264M198 68L264 65" stroke="var(--ac2)" stroke-width="2"/></svg>
  <svg viewBox="264 0 66 125"><use href="#sample1y" style="filter:brightness(1.4)"/>
   <path d="M264 69H330M264 65L330 62" stroke="var(--ac2)" stroke-width="2"/></svg>
 </section>
 <p><span>Musterbefund</span><b>Horizont 2,4° schief</b></p>
</section>
<main>
 <h2>Zuletzt gewählt</h2>
 <section class="pick">
  <button aria-pressed="true" aria-label="Leuchtturm ausgewählt">
   <svg viewBox="50 0 220 125" preserveAspectRatio="xMidYMid slice"><use href="#sample1y"/></svg>
   <span>Leuchtturm</span>
  </button>
  <button aria-label="Kreideküste auswählen">
   <svg viewBox="0 10 119 87" preserveAspectRatio="xMidYMid slice"><use href="#sample1y"/></svg>
  </button>
  <button aria-label="Abendsonne auswählen">
   <svg viewBox="197 4 133 92" preserveAspectRatio="xMidYMid slice"><use href="#sample1y"/></svg>
  </button>
 </section>
 <button class="other">Anderes Foto oder Video wählen →</button>
</main>
<footer>
 <button class="go">Foto prüfen</button>
 <nav aria-label="Hauptnavigation">
  <button aria-current="page">Licht</button><button>Serien</button>
  <button>Archiv</button><button>Profil</button>
 </nav>
</footer>
</div>
```

### Bildschirm 2 Variante X: Das Messblatt

Anstelle von Exportkopf, Zeitleiste und Werkzeugleiste verbindet eine nummerierte Bildmarkierung vier konkrete Prüfergebnisse mit drei einzeln ausführbaren Reparaturen und einer gemeinsamen Hauptaktion.

```html
<div id="lp2x" lang="de">
<style>
#lp2x{
 --bg:#F7DFED;--fg:#241536;--mute:#664C69;--ac:#4324BE;
 --ac2:#EFF655;--ac3:#AC164F;--card:#FFF9FC;--line:#AF8BAA;
 --radius:0px;--font:"DM Sans",sans-serif;--font-head:"Barlow Condensed",sans-serif;
 width:390px;height:844px;box-sizing:border-box;overflow:auto;background:var(--bg);
 color:var(--fg);padding:39px 17px 24px;display:flex;flex-direction:column;
 font:500 16px/1.23 var(--font);overflow-wrap:anywhere;hyphens:auto;
 & *{box-sizing:border-box}
 &>*{flex:none}
 & button{border:0;border-radius:var(--radius);font:700 16px/1.2 var(--font);
 min-height:44px;min-width:44px;padding:8px;background:var(--bg);color:var(--ac);
 overflow-wrap:anywhere;hyphens:auto}
 & header{display:flex;align-items:center;gap:10px;margin-bottom:12px}
 & header button{padding:0}
 & header h1{font:700 35px/1 var(--font-head);margin:0}
 & header span{margin-left:auto;font-size:15px;color:var(--mute)}
 & svg{display:block}
 & .caption{display:flex;align-items:center;justify-content:space-between;
 background:var(--fg);color:var(--card);padding:7px 11px;gap:12px;font-size:15px}
 & .caption b{color:var(--ac2)}
 & main{margin-top:13px}
 & article{display:grid;grid-template-columns:28px minmax(0,1fr) minmax(90px,32%);
 gap:6px;align-items:center;padding:10px 0;border-bottom:1px solid var(--line)}
 & article>strong{color:var(--ac3);font:700 25px/1 var(--font-head);align-self:start}
 & article b{display:block;font:700 23px/1.06 var(--font-head)}
 & article p{margin:4px 0 0;font-size:15px;color:var(--mute)}
 & article button{background:var(--card);padding:8px 6px}
 & .sharp{display:flex;gap:14px;align-items:center;min-height:52px}
 & .sharp strong{font:700 22px/1 var(--font-head)}
 & .sharp span{font-size:15px;color:var(--mute)}
 & footer{margin-top:auto;padding-top:12px}
 & .go{display:flex;align-items:center;justify-content:space-between;gap:10px;width:100%;
 background:var(--ac);color:var(--card);min-height:60px;padding:12px 19px;
 font:700 26px/1.1 var(--font-head)}
 & .go span{font:700 16px/1.2 var(--font);color:var(--ac2)}
 & footer p{margin:10px 0 0;font-size:15px;color:var(--mute)}
}
</style>
<header>
 <button aria-label="Zurück">
  <svg width="33" height="27" viewBox="0 0 33 27">
   <path d="M30 13H3L15 2M3 13L15 25" fill="none" stroke="var(--ac)" stroke-width="3"/>
  </svg>
 </button>
 <h1>Befund</h1><span>Rügen · Bild 07</span>
</header>
<svg width="356" height="237" viewBox="0 0 356 237" role="img"
 aria-label="Markierung 1 am Horizont, 2 am Gesicht, 3 an der weißen Kreideküste">
 <path fill="var(--line)" d="M0 0H356V237H0Z"/>
 <circle cx="298" cy="45" r="28" fill="var(--card)"/>
 <path fill="var(--ac)" d="M0 131L356 116V237H0Z"/>
 <path fill="var(--card)" d="M0 55L52 69L73 100L114 141L85 164L0 184Z"/>
 <path fill="var(--mute)" d="M0 43L49 55L76 101L33 83L0 92Z"/>
 <path d="M19 194L106 177M97 199L171 188M261 176L341 169M298 202L354 196"
 fill="none" stroke="var(--bg)" stroke-width="3"/>
 <path fill="var(--fg)" d="M177 147Q156 111 176 76Q192 47 226 64Q254 79 244 126L219 150Z"/>
 <path fill="var(--mute)" d="M194 89L228 79L233 96L243 109L234 113L229 131L212 136L215 161L184 156L194 126Z"/>
 <path fill="var(--fg)" d="M171 99Q177 54 207 59L237 76L218 88L202 90L187 121Z"/>
 <path fill="var(--ac3)" d="M129 237L145 178L181 143L224 150L258 175L284 237Z"/>
 <path fill="var(--bg)" d="M158 164L181 144L226 149L247 173L209 160L188 177Z"/>
 <path d="M15 130L342 116M15 123H342" stroke="var(--ac2)" stroke-width="2.5" stroke-dasharray="17 4"/>
 <path d="M163 91Q171 39 222 46Q268 54 257 111Q253 151 219 153Q180 157 165 123M179 68Q196 38 232 51"
 stroke="var(--ac2)" stroke-width="3.3" fill="none"/>
 <path d="M31 79H52M41 68V91M24 68V59H33M62 81V95H50"
 stroke="var(--ac3)" stroke-width="3" fill="none"/>
 <path fill="var(--ac2)" d="M303 128H335V159H303ZM252 18H284V49H252ZM66 29H98V60H66Z"/>
 <path d="M268 49L247 64M81 60L53 78M318 128V112"
 fill="none" stroke="var(--ac2)" stroke-width="3"/>
 <g fill="var(--fg)" font-size="20" font-weight="700">
  <text x="313" y="151">1</text><text x="262" y="41">2</text><text x="76" y="52">3</text>
 </g>
</svg>
<section class="caption"><b>3 Dinge richten</b><span>1 in Ordnung</span></section>
<main>
 <article>
  <strong>1</strong>
  <section><b>Horizont 2,4° schief</b><p>Meer fällt nach links.</p></section>
  <button>Richten</button>
 </article>
 <article>
  <strong>2</strong>
  <section><b>Person −1,3 Stufen</b><p>Gesicht im Schatten.</p></section>
  <button>Aufhellen</button>
 </article>
 <article>
  <strong>3</strong>
  <section><b>Blaustich</b><p>Weiß wärmer: +600 K.</p></section>
  <button>Wärmen</button>
 </article>
 <section class="sharp">
  <strong>Schärfe passt.</strong><span>Augen klar erkennbar.</span>
 </section>
</main>
<footer>
 <button class="go">Alles richten <span>3 Punkte →</span></button>
 <p>Erst ansehen, dann sichern. Original bleibt erhalten.</p>
</footer>
</div>
```

### Bildschirm 2 Variante Y: Der Prüffalz

Der wichtigste Befund wird als vergrößerter Bildausschnitt neben seiner Erklärung gezeigt, während zwei kleinere Bildbeweise und eine obere Sammelaktion die Videovorschau und die untere Werkzeugleiste ersetzen.

```html
<div id="lp2y" lang="de">
<style>
#lp2y{
 --bg:#F7DFED;--fg:#241536;--mute:#664C69;--ac:#4324BE;
 --ac2:#EFF655;--ac3:#AC164F;--card:#FFF9FC;--line:#AF8BAA;
 --radius:0px;--font:"DM Sans",sans-serif;--font-head:"Barlow Condensed",sans-serif;
 width:390px;height:844px;box-sizing:border-box;overflow:auto;background:var(--card);
 color:var(--fg);display:flex;flex-direction:column;padding:0 0 25px;
 font:500 16px/1.27 var(--font);overflow-wrap:anywhere;hyphens:auto;
 & *{box-sizing:border-box}
 &>*{flex:none}
 & button{min-height:44px;min-width:44px;border:0;border-radius:var(--radius);
 background:var(--card);color:var(--ac);font:700 16px/1.2 var(--font);padding:9px;
 overflow-wrap:anywhere;hyphens:auto}
 & svg{display:block}
 & header{padding:40px 17px 13px;background:var(--fg);display:flex;
 justify-content:space-between;align-items:center;gap:8px}
 & header button{background:var(--fg);color:var(--card)}
 & header button:last-child{background:var(--ac2);color:var(--fg);padding:11px 16px}
 & .focus{background:var(--fg);color:var(--card);padding:13px 0 22px 18px;
 display:grid;grid-template-columns:minmax(0,1fr) 48%;gap:13px}
 & .focus svg{width:100%;height:100%;min-height:275px}
 & .focus small{font-size:15px;color:var(--bg)}
 & h1{margin:14px 0 8px;font:700 39px/.98 var(--font-head)}
 & .focus b{font:700 34px/1.05 var(--font-head);color:var(--ac2)}
 & .focus p{margin:10px 0 19px;font-size:16px}
 & .focus button{background:var(--card);width:100%}
 & main{padding:19px 17px 0}
 & h2{margin:0 0 9px;font:700 27px/1.1 var(--font-head)}
 & article{display:grid;grid-template-columns:82px minmax(0,1fr) minmax(77px,26%);
 align-items:center;gap:10px;padding:12px 0;border-top:1px solid var(--line)}
 & article b{font:700 22px/1.05 var(--font-head)}
 & article p{font-size:15px;color:var(--mute);margin:5px 0 0}
 & article button{background:var(--bg);padding:7px 3px}
 & aside{display:flex;align-items:center;gap:12px;
 border-top:2px solid var(--fg);padding:15px 0}
 & aside b{font:700 23px/1 var(--font-head)}
 & footer{margin-top:auto;padding:12px 18px 0}
 & footer button{padding-left:0;text-align:left}
 & footer p{font-size:15px;color:var(--mute);margin:0}
}
</style>
<header>
 <button>← Licht</button><button>Alles richten · 3</button>
</header>
<section class="focus">
 <section>
  <small>Bild 07 · Person</small>
  <h1>Gesicht zu dunkel.</h1>
  <b>−1,3 Stufen</b>
  <p>Der Himmel ist hell. Das Gesicht liegt im Schatten.</p>
  <button>Aufhellen</button>
 </section>
 <svg viewBox="0 0 178 290" preserveAspectRatio="xMidYMid slice"
 role="img" aria-label="Gesicht in einer gelben Fettstiftmarkierung">
  <path fill="var(--line)" d="M0 0H178V290H0Z"/>
  <path fill="var(--ac)" d="M0 169L178 161V290H0Z"/>
  <path fill="var(--fg)" d="M31 180Q2 105 21 63Q42 10 100 33Q162 41 153 129L114 181Z"/>
  <path fill="var(--mute)" d="M61 91L124 64L134 93L151 111L138 117L128 151L101 162L106 205L55 193L66 142Z"/>
  <path fill="var(--fg)" d="M17 92Q29 30 82 26L135 47L126 72L88 81L62 111L40 129Z"/>
  <path d="M104 96L121 93M119 132L133 130" stroke="var(--fg)" stroke-width="4"/>
  <path fill="var(--ac3)" d="M0 290V215L46 174L111 180L161 207L178 290Z"/>
  <path fill="var(--bg)" d="M15 211L46 174L111 180L143 206L98 195L67 218Z"/>
  <path d="M12 79Q4 31 56 12Q126-6 164 53Q185 144 128 172Q70 194 24 144
   M20 54Q36 6 94 9" fill="none" stroke="var(--ac2)" stroke-width="4"/>
  <path d="M70 109H98M84 95V123" stroke="var(--ac2)" stroke-width="2.5"/>
 </svg>
</section>
<main>
 <h2>Außerdem im Bild</h2>
 <article>
  <svg width="82" height="78" viewBox="0 0 82 78" role="img" aria-label="Schiefe Meereslinie">
   <path fill="var(--line)" d="M0 0H82V78H0Z"/>
   <path fill="var(--ac)" d="M0 42L82 38V78H0Z"/>
   <circle cx="60" cy="17" r="11" fill="var(--card)"/>
   <path d="M5 42L77 38M5 40H77M12 23V55" stroke="var(--ac2)" stroke-width="2"/>
  </svg>
  <section><b>2,4° schief</b><p>Horizont links tiefer.</p></section>
  <button>Richten</button>
 </article>
 <article>
  <svg width="82" height="78" viewBox="0 0 82 78" role="img" aria-label="Weißpunkt an der Kreideküste">
   <path fill="var(--ac)" d="M0 0H82V78H0Z"/>
   <path fill="var(--line)" d="M0 0H82V39H0Z"/>
   <path fill="var(--card)" d="M0 13L28 21L57 53L0 69Z"/>
   <path d="M15 34H38M26 23V46" stroke="var(--ac3)" stroke-width="3"/>
  </svg>
  <section><b>Blaustich</b><p>Vorschlag: +600 K.</p></section>
  <button>Wärmen</button>
 </article>
 <aside>
  <svg width="35" height="27" viewBox="0 0 35 27" aria-hidden="true">
   <path d="M2 13H33M7 6V20M13 2V25M19 5V22M25 7V19"
    stroke="var(--ac)" stroke-width="2.5"/>
  </svg>
  <b>Schärfe in Ordnung</b>
 </aside>
</main>
<footer>
 <button>Ganzes Original ansehen →</button>
 <p>Alle Änderungen lassen sich zurücknehmen.</p>
</footer>
</div>
```

### Bildschirm 3 Variante X: Die Fünffach-Lupe

Statt eines abstrakten Helligkeitsreglers und sechs Werkzeugkreisen liegen fünf direkt vergleichbare Ausschnitte desselben Gesichts über dem Abzug, mit eindeutig markierter Wahl und numerisch erklärtem Ergebnis.

```html
<div id="lp3x" lang="de">
<style>
#lp3x{
 --bg:#F7DFED;--fg:#241536;--mute:#664C69;--ac:#4324BE;
 --ac2:#EFF655;--ac3:#AC164F;--card:#FFF9FC;--line:#AF8BAA;
 --radius:0px;--font:"DM Sans",sans-serif;--font-head:"Barlow Condensed",sans-serif;
 width:390px;height:844px;box-sizing:border-box;overflow:auto;
 background:var(--fg);color:var(--card);display:flex;flex-direction:column;
 padding:39px 0 24px;font:500 16px/1.27 var(--font);
 overflow-wrap:anywhere;hyphens:auto;
 & *{box-sizing:border-box}
 &>*{flex:none}
 & button{min-height:44px;min-width:44px;border:0;border-radius:var(--radius);
 background:var(--fg);color:var(--card);font:700 16px/1.2 var(--font);
 padding:9px;overflow-wrap:anywhere;hyphens:auto}
 & svg{display:block}
 & header{display:flex;align-items:center;justify-content:space-between;
 padding:0 16px 12px;gap:9px}
 & header button{padding:5px 0}
 & header b{font:700 29px/1 var(--font-head)}
 & .photo{position:relative}
 & .photo>svg{width:100%;height:336px}
 & .photo span{position:absolute;left:16px;top:14px;color:var(--card);
 background:var(--fg);padding:7px 10px;font-size:15px}
 & .strip{display:grid;grid-template-columns:repeat(5,minmax(0,1fr));gap:4px;
 margin:-63px 12px 0;padding:5px;background:var(--fg);position:relative}
 & .strip button{padding:0;background:var(--fg);border:2px solid var(--mute);
 font-size:16px;font-variant-numeric:tabular-nums}
 & .strip svg{width:100%;height:110px}
 & .strip span{display:block;padding:10px 0}
 & .strip button[aria-pressed=true]{border:3px solid var(--ac2);
 background:var(--ac2);color:var(--fg)}
 & .scale{display:flex;justify-content:space-between;gap:8px;
 padding:3px 18px;color:var(--bg);font-size:15px}
 & main{padding:21px 19px 0}
 & h1{font:700 38px/1 var(--font-head);margin:0;color:var(--ac2)}
 & main p{margin:9px 0 0;max-width:345px}
 & .tools{display:flex;justify-content:space-between;gap:10px;
 border-top:1px solid var(--mute);margin-top:14px}
 & .tools button{padding:10px 0}
 & footer{margin-top:auto;padding:14px 18px 0}
 & footer button{width:100%;background:var(--ac2);color:var(--fg);
 font:700 25px/1.1 var(--font-head);min-height:58px}
}
</style>
<header>
 <button>← Befund</button><b>Gesicht aufhellen</b>
</header>
<section class="photo">
 <svg viewBox="0 0 390 336" role="img" aria-label="Vorschau der aufgehellten Person am Meer">
  <defs>
   <g id="scene3x">
    <path fill="var(--line)" d="M0 0H390V336H0Z"/>
    <circle cx="321" cy="62" r="36" fill="var(--card)"/>
    <path fill="var(--ac)" d="M0 176H390V336H0Z"/>
    <path fill="var(--card)" d="M0 86L65 107L122 185L72 219L0 241Z"/>
    <path fill="var(--mute)" d="M0 68L69 97L122 185L67 139L0 138Z"/>
    <path d="M10 262L95 249M286 209L364 204M307 232L390 226"
     stroke="var(--bg)" stroke-width="3"/>
    <path fill="var(--fg)" d="M146 204Q117 147 140 99Q166 42 225 61Q280 79 273 152L242 209Z"/>
    <g id="skin3x">
     <path fill="var(--mute)" d="M176 110L242 86L251 119L270 143L254 150L245 184L216 194L217 235L162 221L176 166Z"/>
     <path d="M220 129L238 126M232 166L246 163" stroke="var(--fg)" stroke-width="4"/>
    </g>
    <path fill="var(--fg)" d="M132 129Q145 55 201 55L252 78L235 104L195 112L171 148L158 154Z"/>
    <path fill="var(--ac3)" d="M78 336L102 249L158 204L224 213L291 253L321 336Z"/>
    <path fill="var(--bg)" d="M120 246L158 204L225 213L267 239L213 225L176 255Z"/>
   </g>
  </defs>
  <use href="#scene3x"/>
  <use href="#skin3x" style="filter:brightness(1.55)"/>
  <path d="M143 111V80H171M248 80H279V110M279 170V199H249M165 199H143V173"
   fill="none" stroke="var(--ac2)" stroke-width="3"/>
 </svg>
 <span>Vorschau · nur Gesicht</span>
</section>
<section class="strip" aria-label="Helligkeit gegenüber dem Vorschlag">
 <button aria-pressed="false" aria-label="Eine Stufe dunkler">
  <svg viewBox="157 56 118 153" preserveAspectRatio="xMidYMid slice">
   <use href="#scene3x"/><use href="#skin3x" style="filter:brightness(1.08)"/>
  </svg><span>−1</span>
 </button>
 <button aria-pressed="false" aria-label="Eine halbe Stufe dunkler">
  <svg viewBox="157 56 118 153" preserveAspectRatio="xMidYMid slice">
   <use href="#scene3x"/><use href="#skin3x" style="filter:brightness(1.29)"/>
  </svg><span>−0,5</span>
 </button>
 <button aria-pressed="true" aria-label="Vorschlag gewählt">
  <svg viewBox="157 56 118 153" preserveAspectRatio="xMidYMid slice">
   <use href="#scene3x"/><use href="#skin3x" style="filter:brightness(1.55)"/>
  </svg><span>0</span>
 </button>
 <button aria-pressed="false" aria-label="Eine halbe Stufe heller">
  <svg viewBox="157 56 118 153" preserveAspectRatio="xMidYMid slice">
   <use href="#scene3x"/><use href="#skin3x" style="filter:brightness(1.83)"/>
  </svg><span>+0,5</span>
 </button>
 <button aria-pressed="false" aria-label="Eine Stufe heller">
  <svg viewBox="157 56 118 153" preserveAspectRatio="xMidYMid slice">
   <use href="#scene3x"/><use href="#skin3x" style="filter:brightness(2.14)"/>
  </svg><span>+1</span>
 </button>
</section>
<section class="scale"><span>Dunkler</span><span>Vorschlag</span><span>Heller</span></section>
<main>
 <h1>+1,3 Stufen</h1>
 <p>Die mittlere Probe gleicht den Schatten aus. Der Himmel bleibt unverändert.</p>
 <section class="tools">
  <button>Original ansehen</button><button>Feiner wählen →</button>
 </section>
</main>
<footer><button>Diese Probe übernehmen</button></footer>
</div>
```

### Bildschirm 3 Variante Y: Der geteilte Abzug

An die Stelle von Schieberegler, Werkzeugkarussell und kleinem Bestätigungshaken tritt ein durchgehendes Bild aus fünf unterschiedlich belichteten Bahnen mit separatem Vorher-nachher-Beleg und beschrifteter Übernahme.

```html
<div id="lp3y" lang="de">
<style>
#lp3y{
 --bg:#F7DFED;--fg:#241536;--mute:#664C69;--ac:#4324BE;
 --ac2:#EFF655;--ac3:#AC164F;--card:#FFF9FC;--line:#AF8BAA;
 --radius:0px;--font:"DM Sans",sans-serif;--font-head:"Barlow Condensed",sans-serif;
 width:390px;height:844px;box-sizing:border-box;overflow:auto;background:var(--bg);
 color:var(--fg);padding:39px 0 23px;display:flex;flex-direction:column;
 font:500 16px/1.25 var(--font);overflow-wrap:anywhere;hyphens:auto;
 & *{box-sizing:border-box}
 &>*{flex:none}
 & button{min-width:44px;min-height:44px;border:0;border-radius:var(--radius);
 background:var(--bg);color:var(--ac);font:700 16px/1.2 var(--font);padding:8px;
 overflow-wrap:anywhere;hyphens:auto}
 & svg{display:block}
 & header{display:flex;align-items:center;justify-content:space-between;padding:0 18px}
 & header button{padding:8px 0}
 & header span{font-size:15px;color:var(--mute)}
 & h1{font:700 43px/.99 var(--font-head);margin:12px 18px 16px}
 & .bands{display:grid;grid-template-columns:repeat(5,minmax(0,1fr));
 background:var(--fg);gap:2px}
 & .bands button{padding:0;background:var(--fg);color:var(--card);
 font-variant-numeric:tabular-nums}
 & .bands svg{width:100%;height:295px}
 & .bands span{display:block;padding:12px 0}
 & .bands button[aria-pressed=true]{outline:4px solid var(--ac2);
 outline-offset:-4px;background:var(--ac2);color:var(--fg);z-index:1}
 & .note{margin:13px 18px 19px;font-size:15px;color:var(--mute)}
 & .compare{margin:0 18px;display:grid;grid-template-columns:83px 83px minmax(0,1fr);
 gap:9px;align-items:start}
 & .compare svg{width:100%;height:93px}
 & .compare section>span{display:block;font-size:15px;margin-top:4px}
 & .value{padding-left:4px}
 & .value b{font:700 31px/1 var(--font-head);color:var(--ac)}
 & .value p{margin:7px 0 0;font-size:15px}
 & footer{margin-top:auto;padding:16px 18px 0}
 & footer section{display:flex;justify-content:space-between;
 border-top:1px solid var(--line);gap:14px}
 & footer section button{padding:8px 0}
 & .go{background:var(--ac);color:var(--card);width:100%;min-height:57px;
 font:700 25px/1.1 var(--font-head)}
}
</style>
<header><button>← Befund</button><span>Person · Belichtung</span></header>
<h1>Eine Probe wählen.</h1>
<section class="bands" aria-label="Fünf Belichtungsbahnen">
 <button aria-pressed="false" aria-label="Eine Stufe unter dem Vorschlag">
  <svg viewBox="0 0 78 295" preserveAspectRatio="none">
   <defs>
    <g id="portrait3y">
     <path fill="var(--line)" d="M0 0H390V295H0Z"/>
     <path fill="var(--ac)" d="M0 171H390V295H0Z"/>
     <circle cx="341" cy="47" r="36" fill="var(--card)"/>
     <path fill="var(--card)" d="M0 83L88 128L115 175L0 219Z"/>
     <path fill="var(--fg)" d="M97 216Q39 98 115 36Q201-25 285 48Q329 95 308 184L269 240Z"/>
     <path fill="var(--mute)" d="M154 95L265 61L276 107L302 136L284 144L269 183L221 186L219 246L141 239L154 167Z"/>
     <path fill="var(--fg)" d="M92 136Q79 33 166 13L268 30L291 71L214 73L167 122L132 137Z"/>
     <path d="M229 103L255 100M254 156L275 152" stroke="var(--fg)" stroke-width="5"/>
     <path fill="var(--ac3)" d="M6 295L59 240L140 204L219 221L327 238L390 295Z"/>
     <path fill="var(--bg)" d="M112 219L139 203L222 220L276 232L238 250L188 236L158 254Z"/>
    </g>
   </defs>
   <use href="#portrait3y" style="filter:brightness(.77)"/>
  </svg><span>−1</span>
 </button>
 <button aria-pressed="false" aria-label="Eine halbe Stufe unter dem Vorschlag">
  <svg viewBox="78 0 78 295" preserveAspectRatio="none">
   <use href="#portrait3y" style="filter:brightness(.99)"/>
  </svg><span>−0,5</span>
 </button>
 <button aria-pressed="false" aria-label="Vorschlag">
  <svg viewBox="156 0 78 295" preserveAspectRatio="none">
   <use href="#portrait3y" style="filter:brightness(1.23)"/>
  </svg><span>0</span>
 </button>
 <button aria-pressed="true" aria-label="Eine halbe Stufe über dem Vorschlag gewählt">
  <svg viewBox="234 0 78 295" preserveAspectRatio="none">
   <use href="#portrait3y" style="filter:brightness(1.52)"/>
  </svg><span>+0,5</span>
 </button>
 <button aria-pressed="false" aria-label="Eine Stufe über dem Vorschlag">
  <svg viewBox="312 0 78 295" preserveAspectRatio="none">
   <use href="#portrait3y" style="filter:brightness(1.85)"/>
  </svg><span>+1</span>
 </button>
</section>
<p class="note">0 ist der Vorschlag: +1,3 Stufen. Die Bahnen zeigen die Abweichung davon.</p>
<section class="compare">
 <section>
  <svg viewBox="137 27 160 174" preserveAspectRatio="xMidYMid slice">
   <use href="#portrait3y"/>
  </svg>
  <span>Original</span>
 </section>
 <section>
  <svg viewBox="137 27 160 174" preserveAspectRatio="xMidYMid slice">
   <use href="#portrait3y" style="filter:brightness(1.52)"/>
  </svg>
  <span>Gewählt</span>
 </section>
 <section class="value">
  <b>+1,8 Stufen</b>
  <p>Etwas heller als vorgeschlagen.</p>
 </section>
</section>
<footer>
 <section><button>Zurück auf 0</button><button>Feiner wählen</button></section>
 <button class="go">+1,8 Stufen übernehmen</button>
</footer>
</div>
```

### Bildschirm 4 Variante X: Der Kontaktbogen

Statt der versetzten Vorlagengalerie mit Nutzungszahlen gibt es einen vollständigen sechsspaltigen Kontaktbogen, einen Befundschlüssel für fünf Ausnahmen und zwei getrennte Arbeitsaufträge.

```html
<div id="lp4x" lang="de">
<style>
#lp4x{
 --bg:#F7DFED;--fg:#241536;--mute:#664C69;--ac:#4324BE;
 --ac2:#EFF655;--ac3:#AC164F;--card:#FFF9FC;--line:#AF8BAA;
 --radius:0px;--font:"DM Sans",sans-serif;--font-head:"Barlow Condensed",sans-serif;
 width:390px;height:844px;box-sizing:border-box;overflow:auto;
 background:var(--bg);color:var(--fg);display:flex;flex-direction:column;
 padding:39px 16px 24px;font:500 16px/1.26 var(--font);
 overflow-wrap:anywhere;hyphens:auto;
 & *{box-sizing:border-box}
 &>*{flex:none}
 & button{min-height:44px;min-width:44px;padding:8px;border:0;
 border-radius:var(--radius);background:var(--bg);color:var(--ac);
 font:700 16px/1.2 var(--font);overflow-wrap:anywhere;hyphens:auto}
 & svg{display:block}
 & header{display:flex;justify-content:space-between;align-items:center;gap:10px}
 & header button{padding:8px 0}
 & header span{font-size:15px;color:var(--mute)}
 & h1{font:700 47px/.98 var(--font-head);margin:8px 0}
 & .intro{font-size:16px;margin:0 0 17px}
 & .sheet{display:grid;grid-template-columns:repeat(6,minmax(0,1fr));
 gap:5px;background:var(--fg);padding:7px}
 & .sheet button{position:relative;padding:0;min-width:44px;
 background:var(--fg);color:var(--card);font-size:15px;text-align:left}
 & .sheet svg{width:100%;height:53px}
 & .sheet span{display:block;font-size:15px;line-height:21px;padding-left:3px}
 & .sheet .check{outline:3px solid var(--ac2);outline-offset:-3px;
 background:var(--ac2);color:var(--fg)}
 & .sheet .check:after{content:"";position:absolute;top:5px;right:6px;
 width:14px;height:10px;border-top:3px solid var(--ac2);
 border-right:3px solid var(--ac2)}
 & .legend{background:var(--fg);color:var(--card);padding:9px 11px 14px;
 display:flex;justify-content:space-between;gap:8px;font-size:15px}
 & .legend b{color:var(--ac2)}
 & article{display:flex;align-items:center;gap:13px;padding:16px 0 9px;
 border-bottom:1px solid var(--line)}
 & article>strong{font:700 48px/.96 var(--font-head);color:var(--ac3)}
 & article b{font:700 24px/1.05 var(--font-head)}
 & article p{margin:4px 0;font-size:15px;color:var(--mute)}
 & footer{margin-top:auto;padding-top:12px}
 & footer button{width:100%;min-height:53px}
 & .go{background:var(--ac);color:var(--card);font:700 25px/1.1 var(--font-head)}
 & .save{margin-top:7px;border:2px solid var(--ac)}
}
</style>
<header><button>← Serien</button><span>24 Fotos · Vorschau</span></header>
<h1>Rügen</h1>
<p class="intro">Horizont richten, Licht und Farbe angleichen. Jedes Foto einzeln gemessen.</p>
<svg width="0" height="0" aria-hidden="true">
 <defs>
  <g id="sea4x">
   <path fill="var(--line)" d="M0 0H54V54H0Z"/>
   <path fill="var(--ac)" d="M0 27H54V54H0Z"/>
   <circle cx="41" cy="11" r="7" fill="var(--card)"/>
   <path d="M4 39L29 37M32 44L51 42" stroke="var(--bg)" stroke-width="2"/>
  </g>
  <g id="cliff4x">
   <use href="#sea4x"/>
   <path fill="var(--card)" d="M0 9L20 14L36 32L0 43Z"/>
   <path fill="var(--mute)" d="M0 6L21 11L30 25L0 18Z"/>
  </g>
  <g id="tower4x">
   <use href="#sea4x"/>
   <path fill="var(--card)" d="M12 43L16 12H27L32 43Z"/>
   <path fill="var(--ac3)" d="M15 21H29L30 29H14ZM13 12L22 5L30 12Z"/>
   <path fill="var(--fg)" d="M0 42L32 37L54 48V54H0Z"/>
  </g>
  <g id="person4x">
   <use href="#sea4x"/>
   <path fill="var(--fg)" d="M18 29Q10 10 24 7Q40 5 37 24L32 32Z"/>
   <path fill="var(--mute)" d="M23 17L33 13L38 22L32 28L25 27Z"/>
   <path fill="var(--ac3)" d="M9 54L14 34L26 27L40 32L49 54Z"/>
  </g>
  <g id="boat4x">
   <use href="#sea4x"/>
   <path fill="var(--card)" d="M25 6V32H7ZM28 12L42 32H28Z"/>
   <path fill="var(--ac3)" d="M6 34H45L37 41H14Z"/>
  </g>
  <g id="dune4x">
   <use href="#sea4x"/>
   <path fill="var(--bg)" d="M0 29L27 36L54 23V54H0Z"/>
   <path d="M10 49L7 29M12 45L20 29M33 49L41 34M35 44L31 31"
    stroke="var(--mute)" stroke-width="2"/>
  </g>
 </defs>
</svg>
<section class="sheet" aria-label="24 Fotos, davon fünf noch zu prüfen">
 <button aria-label="Bild 1, bereit"><svg viewBox="0 0 54 54"><use href="#cliff4x"/></svg><span>01</span></button>
 <button aria-label="Bild 2, bereit"><svg viewBox="0 0 54 54"><use href="#tower4x"/></svg><span>02</span></button>
 <button class="check" aria-label="Bild 3, prüfen"><svg viewBox="0 0 54 54"><use href="#person4x" style="filter:brightness(.7)"/></svg><span>03</span></button>
 <button aria-label="Bild 4, bereit"><svg viewBox="0 0 54 54"><use href="#boat4x"/></svg><span>04</span></button>
 <button aria-label="Bild 5, bereit"><svg viewBox="0 0 54 54"><use href="#dune4x"/></svg><span>05</span></button>
 <button aria-label="Bild 6, bereit"><svg viewBox="0 0 54 54"><use href="#sea4x"/></svg><span>06</span></button>
 <button aria-label="Bild 7, bereit"><svg viewBox="0 0 54 54"><use href="#person4x"/></svg><span>07</span></button>
 <button class="check" aria-label="Bild 8, prüfen"><svg viewBox="0 0 54 54"><use href="#sea4x" transform="rotate(-6 27 27) scale(1.06)"/></svg><span>08</span></button>
 <button aria-label="Bild 9, bereit"><svg viewBox="3 3 47 47"><use href="#cliff4x"/></svg><span>09</span></button>
 <button aria-label="Bild 10, bereit"><svg viewBox="0 0 54 54"><use href="#dune4x" transform="translate(54 0) scale(-1 1)"/></svg><span>10</span></button>
 <button class="check" aria-label="Bild 11, prüfen"><svg viewBox="4 4 44 44"><use href="#boat4x" style="filter:brightness(1.35)"/></svg><span>11</span></button>
 <button aria-label="Bild 12, bereit"><svg viewBox="0 0 54 54"><use href="#tower4x" transform="translate(54 0) scale(-1 1)"/></svg><span>12</span></button>
 <button aria-label="Bild 13, bereit"><svg viewBox="0 0 54 54"><use href="#dune4x"/></svg><span>13</span></button>
 <button aria-label="Bild 14, bereit"><svg viewBox="3 2 49 49"><use href="#person4x"/></svg><span>14</span></button>
 <button aria-label="Bild 15, bereit"><svg viewBox="0 0 54 54"><use href="#boat4x" transform="translate(54 0) scale(-1 1)"/></svg><span>15</span></button>
 <button aria-label="Bild 16, bereit"><svg viewBox="0 0 54 54"><use href="#sea4x"/></svg><span>16</span></button>
 <button class="check" aria-label="Bild 17, prüfen"><svg viewBox="0 0 54 54"><use href="#cliff4x" style="filter:brightness(1.4)"/></svg><span>17</span></button>
 <button aria-label="Bild 18, bereit"><svg viewBox="2 2 46 46"><use href="#tower4x"/></svg><span>18</span></button>
 <button aria-label="Bild 19, bereit"><svg viewBox="0 0 54 54"><use href="#boat4x"/></svg><span>19</span></button>
 <button aria-label="Bild 20, bereit"><svg viewBox="0 0 54 54"><use href="#cliff4x" transform="translate(54 0) scale(-1 1)"/></svg><span>20</span></button>
 <button aria-label="Bild 21, bereit"><svg viewBox="0 0 54 54"><use href="#dune4x"/></svg><span>21</span></button>
 <button class="check" aria-label="Bild 22, prüfen"><svg viewBox="8 7 39 39"><use href="#person4x" style="filter:brightness(.64)"/></svg><span>22</span></button>
 <button aria-label="Bild 23, bereit"><svg viewBox="0 0 54 54"><use href="#tower4x"/></svg><span>23</span></button>
 <button aria-label="Bild 24, bereit"><svg viewBox="0 0 54 54"><use href="#sea4x" style="filter:brightness(1.16)"/></svg><span>24</span></button>
</section>
<section class="legend"><span>19 bereit</span><b>Gelb: 5 noch prüfen</b></section>
<article>
 <strong>5</strong>
 <section><b>brauchen einen Blick</b><p>Gesichter, Horizont und helle Stellen.</p></section>
</article>
<footer>
 <button class="go">5 Fotos durchsehen →</button>
 <button class="save">Nur die 19 fertigen sichern</button>
</footer>
</div>
```

### Bildschirm 4 Variante Y: Die Ausnahmen zuerst

Anstelle einer gleichwertigen Galerie aller Bilder zeigt die Seite fünf begründete Ausnahmen als Arbeitsliste, fasst die übrigen 19 gesondert zusammen und trennt Überprüfen von Sichern.

```html
<div id="lp4y" lang="de">
<style>
#lp4y{
 --bg:#F7DFED;--fg:#241536;--mute:#664C69;--ac:#4324BE;
 --ac2:#EFF655;--ac3:#AC164F;--card:#FFF9FC;--line:#AF8BAA;
 --radius:0px;--font:"DM Sans",sans-serif;--font-head:"Barlow Condensed",sans-serif;
 width:390px;height:844px;box-sizing:border-box;overflow:auto;background:var(--card);
 color:var(--fg);padding:0 0 24px;display:flex;flex-direction:column;
 font:500 16px/1.25 var(--font);overflow-wrap:anywhere;hyphens:auto;
 & *{box-sizing:border-box}
 &>*{flex:none}
 & svg{display:block}
 & button{min-width:44px;min-height:44px;padding:8px;
 background:var(--card);border:0;border-radius:var(--radius);color:var(--ac);
 font:700 16px/1.2 var(--font);overflow-wrap:anywhere;hyphens:auto}
 & header{padding:38px 18px 19px;background:var(--ac);color:var(--card)}
 & header section{display:flex;align-items:center;justify-content:space-between;gap:9px}
 & header button{padding:7px 0;background:var(--ac);color:var(--card)}
 & header h1{font:700 44px/1 var(--font-head);margin:14px 0 9px}
 & header h1 b{color:var(--ac2)}
 & header p{margin:0;font-size:15px}
 & .ready{background:var(--bg);display:flex;gap:10px;
 justify-content:space-between;align-items:center;padding:11px 18px}
 & .ready b{font:700 25px/1 var(--font-head)}
 & .ready button{background:var(--bg);padding-right:0}
 & main{padding:6px 18px 0}
 & main button{display:grid;align-items:center;text-align:left;width:100%;
 grid-template-columns:64px minmax(0,1fr) 25px;gap:11px;padding:10px 0;
 color:var(--fg);border-bottom:1px solid var(--line)}
 & main button>svg:first-child{width:64px;height:61px}
 & main b{display:block;font:700 22px/1.05 var(--font-head)}
 & main small{display:block;font:500 15px/1.2 var(--font);color:var(--mute);margin-top:5px}
 & main em{color:var(--ac3);font-style:normal}
 & footer{margin-top:auto;padding:14px 18px 0}
 & footer button{width:100%}
 & .go{background:var(--ac);color:var(--card);min-height:55px;
 font:700 23px/1.1 var(--font-head)}
 & footer p{font-size:15px;color:var(--mute);margin:9px 0 0}
}
</style>
<header>
 <section><button>← Serien</button><span>Rügen · 24 Fotos</span></section>
 <h1><b>5</b> brauchen einen Blick.</h1>
 <p>Gleiche Richtung, eigene Korrektur je Bild.</p>
</header>
<section class="ready">
 <b>19 sind fertig.</b><button>Alle 24 ansehen →</button>
</section>
<svg width="0" height="0" aria-hidden="true">
 <defs>
  <g id="water4y">
   <path fill="var(--line)" d="M0 0H64V61H0Z"/>
   <path fill="var(--ac)" d="M0 33L64 30V61H0Z"/>
   <circle cx="48" cy="13" r="8" fill="var(--card)"/>
   <path d="M4 45L38 43M29 54L61 51" stroke="var(--bg)" stroke-width="2"/>
  </g>
  <g id="face4y">
   <use href="#water4y"/>
   <path fill="var(--fg)" d="M15 36Q3 17 20 7Q44-3 48 19L42 38Z"/>
   <path fill="var(--mute)" d="M25 19L40 13L47 25L40 32L30 32Z"/>
   <path fill="var(--ac3)" d="M6 61L12 42L29 31L48 38L60 61Z"/>
   <path d="M12 17Q15 0 34 3Q57 5 51 28Q47 44 25 38Q11 36 12 17"
    fill="none" stroke="var(--ac2)" stroke-width="2.5"/>
  </g>
  <g id="arrow4y">
   <path d="M2 12H21L13 4M21 12L13 20" fill="none" stroke="var(--ac)" stroke-width="2.5"/>
  </g>
 </defs>
</svg>
<main>
 <button>
  <svg viewBox="0 0 64 61"><use href="#face4y"/></svg>
  <section><b><em>03</em> · Gesicht dunkel</b><small>Wie weit aufhellen?</small></section>
  <svg width="24" height="24"><use href="#arrow4y"/></svg>
 </button>
 <button>
  <svg viewBox="0 0 64 61">
   <use href="#water4y"/>
   <path d="M2 33L62 30M2 31H62M13 19V45" stroke="var(--ac2)" stroke-width="2"/>
  </svg>
  <section><b><em>08</em> · Horizont unklar</b><small>Meereslinie bestätigen.</small></section>
  <svg width="24" height="24"><use href="#arrow4y"/></svg>
 </button>
 <button>
  <svg viewBox="0 0 64 61">
   <use href="#water4y"/>
   <path fill="var(--card)" d="M32 5V36H7ZM35 13L54 36H35Z"/>
   <path fill="var(--ac3)" d="M7 38H57L49 46H17Z"/>
   <path d="M17 12V6H25M36 6H44V14M11 28V36H20" fill="none"
    stroke="var(--ac2)" stroke-width="3"/>
  </svg>
  <section><b><em>11</em> · Segel zu hell</b><small>Kaum Zeichnung im Weiß.</small></section>
  <svg width="24" height="24"><use href="#arrow4y"/></svg>
 </button>
 <button>
  <svg viewBox="0 0 64 61">
   <use href="#water4y"/>
   <path fill="var(--card)" d="M0 8L31 17L46 38L0 51Z"/>
   <path fill="var(--mute)" d="M0 3L31 10L41 30L0 20Z"/>
   <path d="M12 31H33M22 21V41" stroke="var(--ac3)" stroke-width="3"/>
  </svg>
  <section><b><em>17</em> · Kreideküste</b><small>Weißpunkt überprüfen.</small></section>
  <svg width="24" height="24"><use href="#arrow4y"/></svg>
 </button>
 <button>
  <svg viewBox="5 2 53 53">
   <use href="#face4y" transform="translate(64 0) scale(-1 1)" style="filter:brightness(.76)"/>
  </svg>
  <section><b><em>22</em> · Person im Schatten</b><small>Aufhellung vergleichen.</small></section>
  <svg width="24" height="24"><use href="#arrow4y"/></svg>
 </button>
</main>
<footer>
 <button class="go">Mit Bild 03 anfangen →</button>
 <button>Nur die 19 fertigen sichern</button>
 <p>Die übrigen fünf bleiben unverändert.</p>
</footer>
</div>
```

### Bildschirm 5 Variante X: Der ehrliche Tarifzettel

Statt Werbefoto, Vorteils-Häkchen und zweier Tarifkarten mit einem Probeabo-Knopf beginnt die Seite mit dem echten Gratisumfang und bietet drei direkt beschriftete Kaufhandlungen einschließlich Dauerkauf.

```html
<div id="lp5x" lang="de">
<style>
#lp5x{
 --bg:#F7DFED;--fg:#241536;--mute:#664C69;--ac:#4324BE;
 --ac2:#EFF655;--ac3:#AC164F;--card:#FFF9FC;--line:#AF8BAA;
 --radius:0px;--font:"DM Sans",sans-serif;--font-head:"Barlow Condensed",sans-serif;
 width:390px;height:844px;box-sizing:border-box;overflow:auto;background:var(--bg);
 color:var(--fg);display:flex;flex-direction:column;padding:0 0 23px;
 font:500 16px/1.25 var(--font);overflow-wrap:anywhere;hyphens:auto;
 & *{box-sizing:border-box}
 &>*{flex:none}
 & svg{display:block}
 & button{min-height:44px;min-width:44px;background:var(--bg);color:var(--ac);
 padding:8px;border:0;border-radius:var(--radius);font:700 16px/1.2 var(--font);
 overflow-wrap:anywhere;hyphens:auto}
 & header{padding:38px 18px 17px}
 & header section{display:flex;justify-content:space-between;align-items:center;gap:10px}
 & header section b{font:700 29px/1 var(--font-head)}
 & header button{padding-right:0}
 & header h1{margin:20px 0 8px;font:700 42px/.98 var(--font-head)}
 & header p{margin:0;max-width:346px}
 & .free{display:flex;gap:13px;align-items:center;margin-top:6px}
 & .free svg{flex:none}
 & .full{padding:18px;background:var(--ac);color:var(--card)}
 & .full b{font:700 31px/1 var(--font-head);color:var(--ac2)}
 & .full p{margin:8px 0 0}
 & main{padding:8px 18px 0}
 & main>button{display:grid;grid-template-columns:minmax(0,1fr) auto;
 width:100%;align-items:center;gap:11px;text-align:left;padding:14px 0;
 border-bottom:1px solid var(--line);color:var(--fg)}
 & main b{display:block;font:700 25px/1 var(--font-head)}
 & main small{display:block;font:500 15px/1.2 var(--font);margin-top:5px;color:var(--mute)}
 & main strong{display:block;background:var(--ac);color:var(--card);
 padding:13px 12px;font-size:17px;font-variant-numeric:tabular-nums}
 & main>button:last-child strong{background:var(--fg);color:var(--ac2)}
 & aside{padding:13px 18px 0;color:var(--mute);font-size:15px}
 & aside p{margin:0 0 8px}
 & footer{margin-top:auto;padding:4px 18px 0}
 & footer>button{padding:7px 0;width:100%;text-align:left}
 & footer section{display:flex;justify-content:space-between;flex-wrap:wrap;
 border-top:1px solid var(--line);gap:0 15px}
 & footer section button{font-size:15px;padding:7px 0}
}
</style>
<header>
 <section><b>Lichtprobe</b><button>Gratis bleiben ×</button></section>
 <h1>5 Befunde pro Woche. Gratis.</h1>
 <section class="free">
  <svg width="83" height="63" viewBox="0 0 83 63" role="img" aria-label="Fünf freie Prüfungen pro Woche">
   <path fill="var(--ac)" d="M0 15H13V58H0ZM17 8H30V58H17ZM34 1H47V58H34ZM51 8H64V58H51ZM68 15H81V58H68Z"/>
   <path d="M0 43L83 29" stroke="var(--ac2)" stroke-width="5"/>
  </svg>
  <p>Mit Reparatur, voller Auflösung und ohne Wasserzeichen.</p>
 </section>
</header>
<section class="full">
 <b>Was Voll dazugibt</b>
 <p>Kein Wochenlimit. Serien mit bis zu 50 Fotos und Videos bis 60 Sekunden.</p>
</section>
<main aria-label="Lichtprobe Voll kaufen">
 <button aria-label="Lichtprobe Voll für 3,99 Euro monatlich abonnieren">
  <section><b>Monatsabo</b><small>Monatlich abonnieren</small></section>
  <strong>3,99 € →</strong>
 </button>
 <button aria-label="Lichtprobe Voll für 24,99 Euro jährlich abonnieren">
  <section><b>Jahresabo</b><small>Jährlich abonnieren</small></section>
  <strong>24,99 € →</strong>
 </button>
 <button aria-label="Lichtprobe Voll einmalig für 49,99 Euro kaufen">
  <section><b>Für immer</b><small>Einmal kaufen · kein Abo</small></section>
  <strong>49,99 € →</strong>
 </button>
</main>
<aside>
 <p>Abos verlängern sich automatisch zum angegebenen Preis. Keine Probezeit.</p>
 <p>Kündigen auf dem iPhone: Einstellungen → dein Name → Abonnements.</p>
</aside>
<footer>
 <button>Käufe wiederherstellen</button>
 <section>
  <button>Datenschutz</button><button>Nutzungsbedingungen</button>
 </section>
</footer>
</div>
```

### Bildschirm 5 Variante Y: Der Anlasskauf

Die Bezahlseite setzt bei der konkreten Serie mit 24 Fotos an, erläutert den Unterschied zur Gratisprüfung und trennt die Wahl zwischen drei Laufzeiten von der ausdrücklich bepreisten Kaufbestätigung.

```html
<div id="lp5y" lang="de">
<style>
#lp5y{
 --bg:#F7DFED;--fg:#241536;--mute:#664C69;--ac:#4324BE;
 --ac2:#EFF655;--ac3:#AC164F;--card:#FFF9FC;--line:#AF8BAA;
 --radius:0px;--font:"DM Sans",sans-serif;--font-head:"Barlow Condensed",sans-serif;
 width:390px;height:844px;box-sizing:border-box;overflow:auto;background:var(--card);
 color:var(--fg);display:flex;flex-direction:column;padding:0 0 22px;
 font:500 16px/1.23 var(--font);overflow-wrap:anywhere;hyphens:auto;
 & *{box-sizing:border-box}
 &>*{flex:none}
 & svg{display:block}
 & button{min-height:44px;min-width:44px;background:var(--card);color:var(--ac);
 padding:8px;border:0;border-radius:var(--radius);font:700 16px/1.2 var(--font);
 overflow-wrap:anywhere;hyphens:auto}
 & header{padding:37px 17px 17px;background:var(--fg);color:var(--card)}
 & .top{display:flex;justify-content:space-between;align-items:center;gap:10px}
 & .top b{font:700 25px/1 var(--font-head)}
 & .top button{background:var(--fg);color:var(--card);padding-right:0}
 & .hero{display:grid;grid-template-columns:121px minmax(0,1fr);gap:15px;
 margin-top:13px;align-items:center}
 & h1{font:700 38px/.98 var(--font-head);margin:0 0 9px;color:var(--ac2)}
 & header p{margin:0;font-size:15px}
 & .terms{padding:14px 18px;background:var(--bg)}
 & .terms p{margin:0;font-size:15px}
 & .terms p+p{margin-top:8px}
 & main{padding:15px 18px 0}
 & h2{font:700 28px/1 var(--font-head);margin:0 0 10px}
 & .plans button{display:grid;grid-template-columns:24px minmax(0,1fr) auto;
 gap:10px;align-items:center;width:100%;text-align:left;
 color:var(--fg);border-bottom:1px solid var(--line);padding:11px 8px;min-height:54px}
 & .plans button[aria-pressed=true]{background:var(--ac);color:var(--card)}
 & .plans i{display:block;width:20px;height:20px;border:2px solid var(--mute)}
 & .plans button[aria-pressed=true] i{border-color:var(--ac2);
 background:var(--ac2);outline:3px solid var(--ac);outline-offset:-6px}
 & .plans strong{font:700 23px/1 var(--font-head);font-variant-numeric:tabular-nums}
 & .renew{margin:12px 0;color:var(--mute);font-size:15px}
 & .buy{width:100%;min-height:57px;background:var(--fg);color:var(--ac2);
 font:700 23px/1.1 var(--font-head);padding:12px}
 & footer{padding:9px 18px 0;margin-top:auto}
 & footer>button{width:100%;text-align:left;padding:6px 0}
 & footer section{display:flex;justify-content:space-between;gap:0 12px;flex-wrap:wrap;
 border-top:1px solid var(--line)}
 & footer section button{font-size:15px;padding:7px 0}
}
</style>
<header>
 <section class="top">
  <b>Lichtprobe Voll</b><button>Nicht jetzt ×</button>
 </section>
 <section class="hero">
  <svg width="121" height="124" viewBox="0 0 121 124" role="img"
   aria-label="Kontaktabzug der ausgewählten Rügen-Fotos">
   <defs>
    <g id="print5y">
     <path fill="var(--line)" d="M0 0H52V52H0Z"/>
     <path fill="var(--ac)" d="M0 28L52 25V52H0Z"/>
     <circle cx="39" cy="10" r="7" fill="var(--card)"/>
     <path fill="var(--card)" d="M0 10L17 16L33 34L0 42Z"/>
     <path fill="var(--mute)" d="M0 6L16 10L26 24L0 19Z"/>
    </g>
   </defs>
   <path fill="var(--ac2)" d="M0 7H112V124H0Z"/>
   <path fill="var(--card)" d="M6 0H121V116H6Z"/>
   <use href="#print5y" x="10" y="4"/>
   <use href="#print5y" x="65" y="4" style="filter:brightness(.76)"/>
   <use href="#print5y" x="10" y="60" style="filter:brightness(1.24)"/>
   <use href="#print5y" x="65" y="60"/>
   <path fill="var(--ac3)" d="M21 46L27 18H37L43 46ZM74 101L82 77H94L100 101Z"/>
   <path fill="var(--fg)" d="M24 20L32 12L40 20ZM79 77L88 70L97 77Z"/>
   <path d="M11 32H60M66 86H115" stroke="var(--ac2)" stroke-width="2"/>
  </svg>
  <section>
   <h1>24 Fotos in einem Zug.</h1>
   <p>Deine Serie „Rügen“ gemeinsam richten. Jedes Bild einzeln prüfen.</p>
  </section>
 </section>
</header>
<section class="terms">
 <p><b>Voll:</b> Serien bis 50 Fotos, Videos bis 60 Sekunden und kein Wochenlimit.</p>
 <p><b>Gratis:</b> 5 Befunde samt Reparatur pro Woche. Volle Auflösung, kein Wasserzeichen.</p>
</section>
<main>
 <h2>Wie lange?</h2>
 <section class="plans" aria-label="Kaufart auswählen">
  <button aria-pressed="false">
   <i aria-hidden="true"></i><span>Pro Monat</span><strong>3,99 €</strong>
  </button>
  <button aria-pressed="true">
   <i aria-hidden="true"></i><span>Pro Jahr</span><strong>24,99 €</strong>
  </button>
  <button aria-pressed="false">
   <i aria-hidden="true"></i><span>Einmalig · kein Abo</span><strong>49,99 €</strong>
  </button>
 </section>
 <p class="renew">Jahresabo: 24,99 € pro Jahr. Verlängert sich automatisch. Kündigen unter Einstellungen → dein Name → Abonnements.</p>
 <button class="buy">Für 24,99 € jährlich abonnieren</button>
</main>
<footer>
 <button>Käufe wiederherstellen</button>
 <section><button>Datenschutz</button><button>Nutzungsbedingungen</button></section>
</footer>
</div>
```

## 3. Empfehlung je Bildschirm

**Bewertung: fachliches Urteil, keine gemessenen Konversions- oder Nutzungsdaten.**

| Bildschirm | Wahl | Ausschlaggebender Grund | Was ich vor dem Bau ändern würde |
|---|---|---|---|
| **1 · Startseite** | **X** | Der letzte echte Befund beweist den Nutzen sofort. Die Kombination aus markiertem Bild und fünf Proben ist das stärkste Wiedererkennungsmerkmal der App. | Beim allerersten Start den Musterabzug aus Y verwenden, eindeutig als Beispiel gekennzeichnet. Danach nur eigene, freigegebene Fotos. |
| **2 · Befund** | **X** | Alle vier Ergebnisse sind sichtbar, räumlich zugeordnet und einzeln behandelbar. Der Nutzer muss nicht erst herausfinden, welche Werkzeuge passen. | Eine bereits ausgeführte Korrektur unmittelbar in „Gerichtet · Rückgängig“ verwandeln. Keine stillschweigende Speicherung. |
| **3 · Probestreifen** | **X** | Fünfmal dieselbe Gesichtspartie ermöglicht einen fairen Vergleich. Y sieht stärker nach Dunkelkammer aus, ist aber als Entscheidungshilfe schlechter: Unterschiedliche Bildstellen verfälschen den Vergleich. | Die mittlere Probe zusätzlich mit einer kleinen geometrischen Kerbe kennzeichnen. Bei Farbkorrekturen einen neutralen Referenzausschnitt wählen. |
| **4 · Serie** | **Y** | Die eigentliche Aufgabe besteht darin, fünf Ausnahmen zu beurteilen, nicht 24 Miniaturen zu entziffern. Die Liste nennt für jedes Bild einen konkreten Grund. | X als Ansicht hinter „Alle 24 ansehen“ behalten. Den Kontaktbogen nicht zum obligatorischen Zwischenschritt machen. |
| **5 · Bezahlseite** | **Y** | Der Kaufanlass ist verständlich, der Gratisumfang ehrlich und der gewählte Abopreis steht direkt auf der Kaufhandlung. Keine Verwechslung zwischen Auswahl und Kauf. | Je nach Anlass den Kopf austauschen: Serie, Video oder erreichtes Wochenlimit. Nie eine fiktive Serie oder einen künstlichen Zeitdruck anzeigen. |

**Drei Einwände gegen den bequemen Teil des Solls:**

| Thema | Urteil | Konsequenz |
|---|---|---|
| **Preisarchitektur** | **Sicher, rechnerisch:** Zwölf Monatszahlungen kosten 47,88 €. Das Jahr spart gegenüber monatlicher Zahlung rund 47,8 %. Zwei Jahreszahlungen kosten 49,98 € – einen Cent weniger als der Dauerkauf. | Der Dauerkauf ist ausgesprochen attraktiv für langfristige Nutzer. Das kann gewollt sein, schwächt aber das Abo-Geschäft. Die drei Preise nicht allein deshalb bestätigen, weil sie unter CapCut liegen. |
| **Fotozugriff** | **Aus dem Gedächtnis:** PHPicker allein verschafft keinen allgemeinen Zugriff auf die neuesten Aufnahmen der Fotomediathek. Auch nicht-destruktives Zurückschreiben über PhotoKit erfordert einen tatsächlich passenden Zugriffs- und Speicherablauf. | „Zuletzt gewählt“ statt „Zuletzt aufgenommen“ verwenden, solange nur ausgewählte Bilder zugänglich sind. Nicht versprechen, automatisch das letzte Kamerafoto zu prüfen. |
| **App-Store-Prüfung** | **Aus dem Gedächtnis, keine aktuelle Regelprüfung:** Eine eigenständige Oberfläche beseitigt weder das Risiko nach Apples Richtlinie 4.3 noch ersetzt sie den erforderlichen fortlaufenden Nutzen eines automatisch verlängernden Abos. | Im Prüfertext den konkreten Ablauf **Befund → lokalisierte Reparatur → vergleichbare Proben → einzeln geprüfte Serie** demonstrieren. StoreKit-Preise lokalisiert beziehen, Wiederherstellung und Vertragsverweise funktionsfähig machen. Keine Freigabe als sicher unterstellen. |

**Meine klare Produktwahl: 1X → 2X → 3X → 4Y → 5Y.** Der entscheidende Unterschied zu einem gewöhnlichen Fotoeditor ist nicht die Farbwelt. Es ist die Arbeitsteilung: Lichtprobe findet und erklärt das Problem; der Nutzer beurteilt ein sichtbares Ergebnis, statt ein Werkzeug bedienen zu müssen.
