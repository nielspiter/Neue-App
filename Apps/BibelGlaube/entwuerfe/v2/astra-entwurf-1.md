# Gegenlesen: frage-design-bibel-entwurf-1

Stand: 2026-12-14 22:40 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-bibel-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-bibel-soll.md docs/qualitaet/gegenlesen/eingabe/design-bibel/marktfuehrer-1.jpg docs/qualitaet/gegenlesen/eingabe/design-bibel/marktfuehrer-2.jpg docs/qualitaet/gegenlesen/eingabe/design-bibel/marktfuehrer-3.jpg docs/qualitaet/gegenlesen/eingabe/design-bibel/marktfuehrer-4.jpg docs/qualitaet/gegenlesen/eingabe/design-bibel/marktfuehrer-5.jpg docs/qualitaet/gegenlesen/eingabe/design-bibel/marktfuehrer-6.jpg docs/qualitaet/gegenlesen/eingabe/design-bibel/marktfuehrer-7.jpg · geschätzte Kosten: 1.09 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil: Pfeifenwerk

**Inspiration:** die gestaffelten Pfeifen einer Kirchenorgel, der Satzspiegel einer gedruckten Bibel und die schmalen Register eines alten Notenarchivs. Keine nachgezeichnete Kirche, keine religiöse Dekoration um ihrer selbst willen.

Die App bekommt einen hellen, roséfarbenen Grund, tiefes Petrol als Druckfarbe, blass türkisfarbene Arbeitsflächen und kräftige, gerade Schnittkanten. Die Farbe erinnert eher an einen zweifarbigen Kunstdruck als an eine Wellness-App.

| Entscheidung | Ausführung und Begründung |
|---|---|
| Leseschrift | **Bitter**, kräftige Slab-Serif mit eigenständigem Schriftbild. Für Bibeltext, Überschriften und wichtige Zahlen. |
| Bedienschrift | **Fira Sans Condensed**, besonders für längere deutsche und übersetzte Bedienelemente. |
| Hierarchie | 36–52 px für den Mittelpunkt einer Seite, 19–24 px für Lesetext, 15–18 px für Bedienung und Orientierung. |
| Formen | Gerade Kanten, offene Flächen, unterschiedlich starke Satzlinien. Keine Schatten, keine schwebenden Karten. |
| Symbole | Eigene offene Strichzeichnungen: aufgehende Sonne zwischen Pfeifen, aufgeschlagenes Buch, Pfeifenregister, gefaltete Karte, Schreibblatt. |
| Fortschritt | **Pfeifenregister:** Für jeden Tag eines kurzen Plans steht eine Orgelpfeife. Gelesene Tage sind ausgefüllt, ausstehende nur umrandet. Bei langen Plänen werden Wochen zusammengefasst. Eine Zahl erklärt stets den tatsächlichen Stand. |
| Navigation | Fünf ausgeschriebene Ziele. Die aktive Seite erhält eine massive Druckfläche oder eine kräftige Satzlinie. |
| Ton | „Heute lesen“, „Noch zwei Tage offen“, „Für morgen“. Keine Belohnungsrhetorik, kein schlechtes Gewissen. |

### CSS-Grundwerte

```css
:root {
  --bg: #ffeff2;
  --fg: #102e30;
  --mute: #30484a;
  --ac: #00474b;
  --ac2: #ffd3dd;
  --card: #cfeeed;
  --line: #64898a;
  --radius: 0px;
  --font: "Fira Sans Condensed", sans-serif;
  --font-head: "Bitter", serif;
  --onac: #fff8fa;
  --lw: 2px;
}
```

### Einordnung und Grenzen

- **Sicher – aus den Vorlagen:** Alle sechs sichtbaren Merkmale werden gegenüber den beigelegten YouVersion-Nachzeichnungen verändert. Das Pfeifenregister ersetzt sowohl den Fortschrittsbalken als auch die üblichen Serienkreise.
- **Sicher – rechnerisch:** Die vorgesehenen Textfarbpaarungen erreichen nach der WCAG-Kontrastformel mindestens ungefähr 7,2:1. `--line` dient ausschließlich der Gliederung, nicht als Textfarbe.
- **Aus dem Gedächtnis:** Bitter und Fira Sans Condensed sind frei verfügbare Google-Fonts-Familien mit OFL-Lizenz und erweiterten lateinischen Zeichen. Die Lizenzdateien und tatsächlich ausgelieferten Schriftschnitte sind vor Veröffentlichung zu kontrollieren. Die Bibelzitate entsprechen meinem Kenntnisstand zu Luther 1912, nicht einem Abgleich mit eurer Quelldatei.
- **Entwurfsannahme:** Die Abstände und Schriftgrößen sind für 390 × 844 px ausgelegt. Eine gerenderte Prüfung sämtlicher acht Sprachen und der iOS-Schriftvergrößerung ist damit nicht ersetzt. Die Entwürfe vermeiden absichtlich feste Textbreiten, Kürzungspunkte und schmale beschriftete Kacheln.
- **Technisch:** Jeder HTML-Block enthält seine eigenen Variablen und Stile. Die beiden Schriftfamilien müssen lokal installiert beziehungsweise im Vorschauprojekt eingebunden sein. Externe Schriftabrufe widersprächen dem Offline- und Datenschutzversprechen.

**Zwei bewusste Widersprüche zum Soll:** Eine beliebige Notiz unter Tausenden lässt sich nicht ehrlich in höchstens zwei Tipps garantieren. Garantierbar ist der Zugang zur durchsuchbaren Notizsammlung in höchstens zwei Tipps. Und ein Plan-Tag mit zwei Tipps ist nur dann ein Produktvorteil, wenn der zweite Tipp nicht zum ungelesenen Abhaken verführt. Deshalb sitzt „Gelesen“ im tatsächlichen Lesefluss am Kapitelende.

Die folgenden Entwürfe verwenden durchgehend denselben Beispielzustand: Montag, 14. Dezember 2026, der Plan „Sieben Psalmen“, Tag 5 mit Psalm 23 und anschließend Psalm 27. So lassen sich die Bildschirme auch als zusammenhängendes Produkt beurteilen.

## 2. Bildschirmvarianten

### Bildschirm 1 Variante X: Das offene Tagesblatt

Statt eines zentrierten Bildverses mit Aktionsreihe und anschließendem Inhaltsstrom stehen ein links gesetzter Tagesvers, das unmittelbar anschließende Pfeifenregister und ein einziger großer Leseknopf im Mittelpunkt.

```html
<div id="pw1x">
<style>
#pw1x{--bg:#ffeff2;--fg:#102e30;--mute:#30484a;--ac:#00474b;--ac2:#ffd3dd;--card:#cfeeed;--line:#64898a;--radius:0px;--font:"Fira Sans Condensed",sans-serif;--font-head:"Bitter",serif;--onac:#fff8fa;--lw:2px;width:390px;height:844px;background:var(--bg);color:var(--fg);font:18px/1.3 var(--font);display:flex;flex-direction:column;overflow:hidden}
#pw1x *{box-sizing:border-box}
#pw1x button{font:inherit;color:inherit;background:none;border:0;border-radius:var(--radius);min-height:44px;min-width:44px;padding:0;text-align:left}
#pw1x main{flex:1;min-height:0;overflow:auto;padding:49px 23px 20px}
#pw1x header{display:flex;align-items:baseline;justify-content:space-between;border-bottom:4px solid var(--ac);padding-bottom:12px}
#pw1x h1{font:700 37px/1.1 var(--font-head);margin:0}
#pw1x small{font:600 15px/1.35 var(--font);color:var(--mute)}
#pw1x blockquote{font:500 27px/1.36 var(--font-head);margin:15px 0 5px}
#pw1x .label{font-size:15px;font-weight:700;letter-spacing:1.8px;text-transform:uppercase}
#pw1x article{margin-top:25px;border-top:1px solid var(--line);padding-top:20px}
#pw1x h2{font:700 26px/1.2 var(--font-head);margin:7px 0}
#pw1x .read{background:var(--ac);color:var(--onac);width:100%;display:flex;align-items:center;justify-content:space-between;font-size:22px;font-weight:600;padding:15px 19px;margin-top:20px}
#pw1x nav{display:grid;grid-template-columns:1fr 1fr 1fr 1.35fr .8fr;flex:none;border-top:2px solid var(--ac);padding:0 8px 27px}
#pw1x nav button{display:flex;flex-direction:column;align-items:center;justify-content:center;gap:4px;font-size:15px;font-weight:600;height:67px}
#pw1x nav svg{width:25px;height:25px;fill:none;stroke:var(--ac);stroke-width:var(--lw)}
#pw1x nav button[aria-current]{background:var(--ac);color:var(--onac)}
#pw1x nav button[aria-current] svg{stroke:var(--onac)}
</style>
<main>
<header><h1>Heute</h1><small>Montag, 14. Dezember</small></header>
<section style="padding-top:28px">
<span class="label">Wort für heute</span>
<blockquote>Dein Wort ist meines Fußes Leuchte und ein Licht auf meinem Wege.</blockquote>
<button style="font-weight:600;color:var(--ac);text-decoration:underline;text-underline-offset:5px">Psalm 119,105</button>
<small style="margin-left:12px">Luther 1912</small>
</section>
<article>
<span class="label">Mein Leseplan</span>
<h2>Sieben Psalmen</h2>
<section style="display:flex;align-items:end;justify-content:space-between;gap:15px;margin:13px 0">
<svg width="186" height="80" viewBox="0 0 186 80" role="img" aria-label="Vier von sieben Tagen gelesen">
<path fill="var(--ac)" d="M1 78V53L21 48V78ZM28 78V45L48 40V78ZM55 78V37L75 32V78ZM82 78V29L102 24V78Z"/>
<path fill="none" stroke="var(--ac)" stroke-width="var(--lw)" d="M109 77V21L129 16V77ZM136 77V13L156 8V77ZM163 77V5L183 1V77Z"/>
<path stroke="var(--bg)" stroke-width="3" d="M5 63H17M32 55H44M59 47H71M86 39H98"/>
<path stroke="var(--ac)" stroke-width="var(--lw)" d="M113 31H125M140 23H152M167 15H179"/>
</svg>
<section style="padding-bottom:2px"><strong style="display:block;font:700 26px var(--font-head)">Tag 5</strong><small>von 7 Tagen</small></section>
</section>
<small>4 Tage gelesen · Heute: Psalm 23</small>
<button class="read">Psalm 23 lesen<svg width="31" height="24" viewBox="0 0 31 24" fill="none" stroke="var(--onac)" stroke-width="var(--lw)"><path d="M1 12H28M18 2L28 12L18 22"/></svg></button>
</article>
</main>
<nav aria-label="Hauptmenü">
<button aria-current="page"><svg viewBox="0 0 28 28"><path d="M2 23H26M5 20V10M23 20V10M8 18a6 6 0 0112 0M14 3V8M5 5L8 8M23 5L20 8"/></svg>Heute</button>
<button><svg viewBox="0 0 28 28"><path d="M2 5Q9 3 14 8Q19 3 26 5V23Q19 21 14 25Q9 21 2 23ZM14 8V25M19 5V14L21 12L23 14V5"/></svg>Bibel</button>
<button><svg viewBox="0 0 28 28"><path d="M3 25V14L8 12V25ZM11 25V8L16 6V25ZM19 25V4L24 2V25ZM3 19H8M11 13H16M19 9H24"/></svg>Pläne</button>
<button><svg viewBox="0 0 28 28"><path d="M2 6L10 3L18 7L26 4V22L18 25L10 21L2 24ZM10 3V21M18 7V25M5 15L8 12M20 15L23 12"/></svg>Entdecken</button>
<button><svg viewBox="0 0 28 28"><path d="M20 15V25H3V4H15M9 20L10 15L22 3L26 7L14 19ZM19 6L23 10"/></svg>Ich</button>
</nav>
</div>
```

### Bildschirm 1 Variante Y: Der heutige Leseschritt

Der Plan erhält gegenüber YouVersion den ersten Platz als großflächiger Arbeitsbereich, während der Tagesvers darunter wie ein eigener Buchabschnitt und die Navigation als ruhiges Wortregister erscheinen.

```html
<div id="pw1y">
<style>
#pw1y{--bg:#ffeff2;--fg:#102e30;--mute:#30484a;--ac:#00474b;--ac2:#ffd3dd;--card:#cfeeed;--line:#64898a;--radius:0px;--font:"Fira Sans Condensed",sans-serif;--font-head:"Bitter",serif;--onac:#fff8fa;--lw:2px;width:390px;height:844px;background:var(--bg);color:var(--fg);font:18px/1.3 var(--font);display:flex;flex-direction:column;overflow:hidden}
#pw1y *{box-sizing:border-box}
#pw1y button{font:inherit;color:inherit;background:none;border:0;border-radius:var(--radius);min-width:44px;min-height:44px;padding:0;text-align:left}
#pw1y main{flex:1;min-height:0;overflow:auto}
#pw1y header{display:flex;align-items:center;justify-content:space-between;padding:51px 23px 20px}
#pw1y header strong{font:700 33px var(--font-head)}
#pw1y small{font-size:16px}
#pw1y article{background:var(--ac);color:var(--onac);padding:24px 24px 27px}
#pw1y h1{font:600 42px/1.15 var(--font-head);margin:14px 0}
#pw1y .read{background:var(--card);color:var(--ac);padding:14px 18px;font-weight:700;display:flex;align-items:center;justify-content:space-between;width:100%;margin-top:23px;font-size:21px}
#pw1y blockquote{font:500 24px/1.43 var(--font-head);margin:13px 0 8px}
#pw1y nav{display:grid;grid-template-columns:1fr 1fr 1fr 1.35fr .8fr;padding:0 9px 29px;border-top:1px solid var(--line);flex:none}
#pw1y nav button{font-size:16px;font-weight:600;height:63px;text-align:center}
#pw1y nav button[aria-current]{border-top:5px solid var(--ac);background:var(--ac2);font-weight:700}
</style>
<main>
<header><strong>Heute</strong><small>Mo · 14. Dezember</small></header>
<article>
<section style="display:flex;align-items:center;justify-content:space-between;gap:12px">
<strong style="letter-spacing:1.5px;font-size:15px">SIEBEN PSALMEN</strong>
<small>Tag 5 von 7</small>
</section>
<h1>Psalm 23</h1>
<section style="display:flex;gap:20px;align-items:end">
<svg width="149" height="61" viewBox="0 0 149 61" role="img" aria-label="Vier gelesene Tage">
<path fill="var(--card)" d="M1 60V42L17 38V60ZM22 60V36L38 32V60ZM43 60V30L59 26V60ZM64 60V24L80 20V60Z"/>
<path stroke="var(--card)" stroke-width="var(--lw)" fill="none" d="M85 59V18L101 14V59ZM106 59V12L122 8V59ZM127 59V6L143 2V59Z"/>
<path stroke="var(--ac)" stroke-width="3" d="M4 49H14M25 43H35M46 37H56M67 31H77"/>
<path stroke="var(--card)" stroke-width="var(--lw)" d="M88 25H98M109 19H119M130 13H140"/>
</svg>
<small>Vier Tage<br>bereits gelesen</small>
</section>
<button class="read">Heute lesen
<svg width="31" height="24" viewBox="0 0 31 24" stroke="var(--ac)" stroke-width="var(--lw)" fill="none"><path d="M1 12H28M18 2L28 12L18 22"/></svg>
</button>
</article>
<section style="padding:32px 25px 20px">
<section style="display:flex;align-items:center;gap:12px">
<svg width="30" height="30" viewBox="0 0 30 30" fill="none" stroke="var(--ac)" stroke-width="var(--lw)"><path d="M2 26H28M5 22V12M25 22V12M9 21a6 6 0 0112 0M15 3V9M5 6L9 10M25 6L21 10"/></svg>
<strong style="font-size:16px;letter-spacing:1.5px">TAGESVERS</strong>
</section>
<blockquote>Dein Wort ist meines Fußes Leuchte und ein Licht auf meinem Wege.</blockquote>
<button style="color:var(--ac);font-weight:600;text-decoration:underline;text-underline-offset:5px">Psalm 119,105</button>
<small style="color:var(--mute);margin-left:12px">Luther 1912</small>
</section>
</main>
<nav aria-label="Hauptmenü">
<button aria-current="page">Heute</button><button>Bibel</button><button>Pläne</button><button>Entdecken</button><button>Ich</button>
</nav>
</div>
```

### Bildschirm 2 Variante X: Die Randglosse

Anstelle des fortlaufenden Textblocks und einer vom Vers getrennten unteren Werkzeugschublade erhält jeder Vers einen eigenen Absatz mit Randziffer und die Auswahl ihre Werkzeuge unmittelbar im Text.

```html
<div id="pw2x">
<style>
#pw2x{--bg:#ffeff2;--fg:#102e30;--mute:#30484a;--ac:#00474b;--ac2:#ffd3dd;--card:#cfeeed;--line:#64898a;--radius:0px;--font:"Fira Sans Condensed",sans-serif;--font-head:"Bitter",serif;--onac:#fff8fa;--lw:2px;width:390px;height:844px;background:var(--bg);color:var(--fg);font:18px/1.3 var(--font);display:flex;flex-direction:column;overflow:hidden}
#pw2x *{box-sizing:border-box}
#pw2x button{font:inherit;color:inherit;background:none;border:0;border-radius:var(--radius);min-width:44px;min-height:44px;padding:0}
#pw2x header{padding:46px 14px 12px;display:flex;align-items:center;justify-content:space-between;gap:5px;border-bottom:3px solid var(--ac)}
#pw2x header button{display:flex;justify-content:center;align-items:center;gap:5px;font-weight:600}
#pw2x header svg{fill:none;stroke:var(--ac);stroke-width:var(--lw)}
#pw2x main{flex:1;min-height:0;overflow:auto;padding:12px 18px 10px}
#pw2x .verse{display:grid;grid-template-columns:27px 1fr;gap:7px;padding:10px 5px}
#pw2x .verse p{font:400 19px/1.48 var(--font-head);margin:0}
#pw2x .verse b{font:700 17px/1.65 var(--font);text-align:center;color:var(--ac)}
#pw2x .tools{background:var(--card);border-left:4px solid var(--ac);padding:0 5px 10px}
#pw2x .tools section{display:grid;grid-template-columns:.85fr .85fr 1.42fr 1.12fr .85fr}
#pw2x .tools button{display:flex;flex-direction:column;align-items:center;justify-content:center;gap:4px;font-size:14px;font-weight:600;min-height:61px}
#pw2x .tools svg{width:25px;height:25px;fill:none;stroke:var(--ac);stroke-width:var(--lw)}
#pw2x footer{padding:13px 20px 31px;border-top:1px solid var(--line)}
#pw2x footer button{width:100%;background:var(--ac);color:var(--onac);font-weight:600;padding:14px 15px;font-size:20px;display:flex;justify-content:space-between;align-items:center}
</style>
<header>
<button style="font:700 21px var(--font-head)">Psalm 23<svg width="13" height="10" viewBox="0 0 13 10"><path d="M1 2L6.5 8L12 2"/></svg></button>
<button style="font-size:16px">Luther 1912<svg width="13" height="10" viewBox="0 0 13 10"><path d="M1 2L6.5 8L12 2"/></svg></button>
<button aria-label="Schriftgröße" style="font:600 22px var(--font-head)">Aa</button>
<button aria-label="Nachtmodus"><svg width="25" height="25" viewBox="0 0 28 28"><path d="M20 3A12 12 0 1025 19A11 11 0 0120 3Z"/></svg></button>
</header>
<main>
<section style="font-size:15px;color:var(--mute);padding:1px 5px 3px">Sieben Psalmen · Tag 5 von 7</section>
<section class="verse">
<b>4</b><p>Und ob ich schon wanderte im finstern Tal, fürchte ich kein Unglück; denn du bist bei mir, dein Stecken und Stab trösten mich.</p>
</section>
<section class="verse" style="background:var(--card);border-left:4px solid var(--ac);padding-left:1px">
<b>5</b><p>Du bereitest vor mir einen Tisch gegen meine Feinde. Du salbest mein Haupt mit Öl und schenkest mir voll ein.</p>
</section>
<aside class="tools" aria-label="Werkzeuge für Psalm 23,5">
<section>
<button><svg viewBox="0 0 28 28"><path d="M3 20L15 4L23 10L11 26H3ZM11 10L19 16M3 26H25"/></svg>Farbe</button>
<button><svg viewBox="0 0 28 28"><path d="M20 15V25H3V4H15M9 20L10 15L22 3L26 7L14 19ZM19 6L23 10"/></svg>Notiz</button>
<button><svg viewBox="0 0 28 28"><path d="M6 3H22V25L14 19L6 25ZM10 8H18"/></svg>Lesezeichen</button>
<button><svg viewBox="0 0 28 28"><path d="M9 9H25V25H9ZM4 19H3V3H19V5"/></svg>Kopieren</button>
<button><svg viewBox="0 0 28 28"><path d="M4 12V25H24V12M14 18V3M7 10L14 3L21 10"/></svg>Teilen</button>
</section>
</aside>
<section class="verse">
<b>6</b><p>Gutes und Barmherzigkeit werden mir folgen mein Leben lang, und ich werde bleiben im Hause des HERRN immerdar.</p>
</section>
<section style="display:flex;justify-content:center;padding:12px">
<svg width="83" height="13" viewBox="0 0 83 13" fill="none" stroke="var(--ac)" stroke-width="var(--lw)"><path d="M0 7H31M52 7H83M36 7L41 2L46 7L41 12Z"/></svg>
</section>
</main>
<footer>
<button>Tag 5 gelesen<svg width="27" height="23" viewBox="0 0 27 23" fill="none" stroke="var(--onac)" stroke-width="3"><path d="M2 11L10 19L25 3"/></svg></button>
</footer>
</div>
```

### Bildschirm 2 Variante Y: Das Schreibpult

Die Auswahl wird als seitlicher Satzspiegel mit einer senkrechten Werkzeugspalte organisiert, während Kapitelwahl und Lesedarstellung auf zwei unterschiedlich gewichteten Kopfzeilen liegen.

```html
<div id="pw2y">
<style>
#pw2y{--bg:#ffeff2;--fg:#102e30;--mute:#30484a;--ac:#00474b;--ac2:#ffd3dd;--card:#cfeeed;--line:#64898a;--radius:0px;--font:"Fira Sans Condensed",sans-serif;--font-head:"Bitter",serif;--onac:#fff8fa;--lw:2px;width:390px;height:844px;background:var(--bg);color:var(--fg);font:18px/1.3 var(--font);display:flex;flex-direction:column;overflow:hidden}
#pw2y *{box-sizing:border-box}
#pw2y button{font:inherit;color:inherit;background:none;border:0;border-radius:var(--radius);min-width:44px;min-height:44px;padding:0}
#pw2y header{padding:43px 20px 16px}
#pw2y header section{display:flex;align-items:center;justify-content:space-between;gap:9px}
#pw2y header button{display:flex;align-items:center;gap:8px;justify-content:center;font-weight:600}
#pw2y header svg{stroke:var(--ac);fill:none;stroke-width:var(--lw)}
#pw2y main{flex:1;min-height:0;overflow:auto;padding:0 17px}
#pw2y p{font:400 18px/1.52 var(--font-head);margin:0}
#pw2y aside{background:var(--ac);padding:8px 4px;display:flex;flex-direction:column;gap:5px}
#pw2y aside button{display:flex;flex-direction:column;align-items:center;justify-content:center;gap:6px;color:var(--onac);font-size:14px;font-weight:600;min-height:67px}
#pw2y aside svg{width:26px;height:26px;stroke:var(--onac);stroke-width:var(--lw);fill:none}
#pw2y footer{padding:15px 20px 30px}
#pw2y footer button{display:flex;justify-content:space-between;align-items:center;background:var(--ac);color:var(--onac);width:100%;padding:15px 18px;font-size:20px;font-weight:600}
</style>
<header>
<section style="border-bottom:1px solid var(--line);padding-bottom:5px">
<button>Luther 1912<svg width="15" height="10" viewBox="0 0 15 10"><path d="M1 2L7 8L14 2"/></svg></button>
<section>
<button aria-label="Schriftgröße" style="font:600 22px var(--font-head)">Aa</button>
<button aria-label="Nachtmodus"><svg width="24" height="24" viewBox="0 0 28 28"><path d="M20 3A12 12 0 1025 19A11 11 0 0120 3Z"/></svg></button>
</section>
</section>
<section style="padding-top:13px">
<button style="font:700 32px var(--font-head)">Psalm 23<svg width="18" height="14" viewBox="0 0 18 14"><path d="M1 3L9 11L17 3"/></svg></button>
<span style="font-size:16px;color:var(--mute)">Tag 5 von 7</span>
</section>
</header>
<main>
<section style="display:flex;align-items:center;justify-content:space-between;border-top:3px solid var(--ac);padding:0 10px;background:var(--card)">
<strong>Vers 5 ausgewählt</strong>
<button aria-label="Auswahl aufheben"><svg width="21" height="21" viewBox="0 0 21 21" stroke="var(--ac)" stroke-width="var(--lw)"><path d="M3 3L18 18M18 3L3 18"/></svg></button>
</section>
<section style="display:grid;grid-template-columns:1fr 94px;align-items:start;gap:13px">
<article>
<section style="background:var(--card);padding:13px 12px 17px">
<strong style="font-size:17px;display:block;margin-bottom:4px;color:var(--ac)">5</strong>
<p>Du bereitest vor mir einen Tisch gegen meine Feinde. Du salbest mein Haupt mit Öl und schenkest mir voll ein.</p>
</section>
<section style="padding:16px 12px 6px">
<strong style="font-size:17px;display:block;margin-bottom:4px;color:var(--ac)">6</strong>
<p>Gutes und Barmherzigkeit werden mir folgen mein Leben lang, und ich werde bleiben im Hause des HERRN immerdar.</p>
</section>
</article>
<aside aria-label="Verswerkzeuge">
<button><svg viewBox="0 0 28 28"><path d="M3 20L15 4L23 10L11 26H3ZM11 10L19 16M3 26H25"/></svg>Farbe</button>
<button><svg viewBox="0 0 28 28"><path d="M20 15V25H3V4H15M9 20L10 15L22 3L26 7L14 19ZM19 6L23 10"/></svg>Notiz</button>
<button><svg viewBox="0 0 28 28"><path d="M6 3H22V25L14 19L6 25ZM10 8H18"/></svg>Lesezeichen</button>
<button><svg viewBox="0 0 28 28"><path d="M9 9H25V25H9ZM4 19H3V3H19V5"/></svg>Kopieren</button>
<button><svg viewBox="0 0 28 28"><path d="M4 12V25H24V12M14 18V3M7 10L14 3L21 10"/></svg>Teilen</button>
</aside>
</section>
</main>
<footer><button>Tag 5 gelesen<svg width="27" height="23" viewBox="0 0 27 23" fill="none" stroke="var(--onac)" stroke-width="3"><path d="M2 11L10 19L25 3"/></svg></button></footer>
</div>
```

### Bildschirm 3 Variante X: Das Doppelregister

Die Buchwahl bleibt links sichtbar, während rechts ein unabhängiges Kapitelregister mit Bereichswechsel steht, statt ein Zahlenfeld mitten in die Buchliste einzuklappen.

```html
<div id="pw3x">
<style>
#pw3x{--bg:#ffeff2;--fg:#102e30;--mute:#30484a;--ac:#00474b;--ac2:#ffd3dd;--card:#cfeeed;--line:#64898a;--radius:0px;--font:"Fira Sans Condensed",sans-serif;--font-head:"Bitter",serif;--onac:#fff8fa;--lw:2px;width:390px;height:844px;background:var(--bg);color:var(--fg);font:18px/1.3 var(--font);display:flex;flex-direction:column;overflow:hidden}
#pw3x *{box-sizing:border-box}
#pw3x button,#pw3x input{font:inherit;color:inherit;background:none;border:0;border-radius:var(--radius);min-width:44px;min-height:44px;padding:0}
#pw3x header{padding:47px 20px 16px}
#pw3x header section{display:flex;align-items:center;justify-content:space-between}
#pw3x h1{font:700 29px/1.2 var(--font-head);margin:0}
#pw3x .search{display:flex;align-items:center;gap:11px;border-bottom:2px solid var(--ac);margin-top:15px;padding:0 4px}
#pw3x input{flex:1;min-width:0;font-size:18px}
#pw3x input::placeholder{color:var(--mute);opacity:1}
#pw3x main{display:grid;grid-template-columns:182px 1fr;flex:1;min-height:0;border-top:1px solid var(--line)}
#pw3x .books{overflow:auto;padding-bottom:25px}
#pw3x .books button{padding:11px 14px 11px 20px;display:block;width:100%;text-align:left;font-size:18px;min-height:47px}
#pw3x .books button[aria-current]{background:var(--ac);color:var(--onac);font-weight:700;border-right:5px solid var(--ac2)}
#pw3x .chapters{background:var(--card);padding:19px 11px;overflow:auto}
#pw3x h2{font:700 22px var(--font-head);margin:0 0 9px}
#pw3x small{font-size:15px;color:var(--mute)}
#pw3x .numbers{display:grid;grid-template-columns:repeat(3,1fr);gap:5px;margin-top:13px}
#pw3x .numbers button{font:600 20px var(--font-head);height:53px;border-bottom:1px solid var(--line)}
#pw3x .numbers button[aria-current]{background:var(--ac);color:var(--onac)}
#pw3x footer{display:flex;justify-content:space-between;align-items:center;padding:12px 20px 30px;border-top:2px solid var(--ac)}
#pw3x footer button{font-weight:600;color:var(--ac)}
</style>
<header>
<section><h1>Stelle wählen</h1><button style="font-size:17px">Schließen</button></section>
<label class="search">
<svg width="24" height="24" viewBox="0 0 28 28" fill="none" stroke="var(--ac)" stroke-width="var(--lw)"><circle cx="11" cy="11" r="8"/><path d="M17 17L26 26"/></svg>
<input aria-label="Buch oder Stelle" placeholder="Buch oder Stelle suchen">
</label>
</header>
<main>
<section class="books">
<button style="font-weight:700;font-size:16px;border-bottom:1px solid var(--line);display:flex;justify-content:space-between;align-items:center">Altes Testament<svg width="13" height="10" viewBox="0 0 13 10" fill="none" stroke="var(--ac)" stroke-width="var(--lw)"><path d="M1 2L6 8L12 2"/></svg></button>
<button>Esra</button>
<button>Nehemia</button>
<button>Esther</button>
<button>Hiob</button>
<button aria-current="true">Psalmen</button>
<button>Sprüche</button>
<button>Prediger</button>
<button>Hohelied</button>
<button>Jesaja</button>
<button>Jeremia</button>
<button>Klagelieder</button>
<button>Hesekiel</button>
<button>Daniel</button>
</section>
<section class="chapters">
<h2>Psalmen</h2>
<small>150 Kapitel</small>
<section style="display:flex;align-items:center;justify-content:space-between;margin-top:17px;border-top:1px solid var(--line);border-bottom:1px solid var(--line)">
<button aria-label="Vorige Kapitel"><svg width="15" height="23" viewBox="0 0 15 23" fill="none" stroke="var(--ac)" stroke-width="var(--lw)"><path d="M13 2L3 11L13 21"/></svg></button>
<strong style="font-size:17px">16–30</strong>
<button aria-label="Weitere Kapitel"><svg width="15" height="23" viewBox="0 0 15 23" fill="none" stroke="var(--ac)" stroke-width="var(--lw)"><path d="M2 2L12 11L2 21"/></svg></button>
</section>
<section class="numbers">
<button>16</button><button>17</button><button>18</button>
<button>19</button><button>20</button><button>21</button>
<button>22</button><button aria-current="true">23</button><button>24</button>
<button>25</button><button>26</button><button>27</button>
<button>28</button><button>29</button><button>30</button>
</section>
<button style="margin-top:13px;font-size:16px;text-decoration:underline;text-underline-offset:5px">Kapitel eingeben</button>
</section>
</main>
<footer>
<small>Zuletzt gelesen</small>
<button>Johannes 3</button>
<button>Psalm 23</button>
</footer>
</div>
```

### Bildschirm 3 Variante Y: Die Stellenwahl

Statt Testament-Reitern, einer langen Buchliste und sämtlichen Kapitelzahlen kombiniert diese Variante eine direkte Stellenangabe mit Buchauswahl, großem Ziffernfeld und zuletzt gelesenen Stellen.

```html
<div id="pw3y">
<style>
#pw3y{--bg:#ffeff2;--fg:#102e30;--mute:#30484a;--ac:#00474b;--ac2:#ffd3dd;--card:#cfeeed;--line:#64898a;--radius:0px;--font:"Fira Sans Condensed",sans-serif;--font-head:"Bitter",serif;--onac:#fff8fa;--lw:2px;width:390px;height:844px;background:var(--bg);color:var(--fg);font:18px/1.3 var(--font);display:flex;flex-direction:column;overflow:hidden}
#pw3y *{box-sizing:border-box}
#pw3y button,#pw3y input{font:inherit;color:inherit;background:none;border:0;border-radius:var(--radius);min-width:44px;min-height:44px;padding:0}
#pw3y header{padding:48px 23px 13px;display:flex;align-items:center;justify-content:space-between}
#pw3y h1{font:700 29px var(--font-head);margin:0}
#pw3y main{flex:1;min-height:0;overflow:auto;padding:7px 23px 18px}
#pw3y small{font-size:15px;color:var(--mute);font-weight:600}
#pw3y .book{width:100%;display:flex;align-items:center;justify-content:space-between;text-align:left;border-bottom:3px solid var(--ac);font:600 27px var(--font-head);padding:10px 0}
#pw3y .preview{display:flex;align-items:end;justify-content:space-between;background:var(--card);padding:15px 19px;margin-top:17px}
#pw3y .numbers{display:grid;grid-template-columns:repeat(3,1fr);column-gap:12px;margin-top:12px}
#pw3y .numbers button{min-height:58px;border-bottom:1px solid var(--line);font:600 26px var(--font-head)}
#pw3y footer{padding:12px 23px 32px}
#pw3y footer button{background:var(--ac);color:var(--onac);font-size:21px;font-weight:600;width:100%;padding:15px 19px;display:flex;align-items:center;justify-content:space-between}
</style>
<header>
<h1>Stelle wählen</h1>
<button style="font-size:17px">Schließen</button>
</header>
<main>
<section style="display:flex;align-items:center;gap:13px;border-bottom:1px solid var(--line);padding-bottom:12px;margin-bottom:21px">
<svg width="24" height="24" viewBox="0 0 28 28" fill="none" stroke="var(--ac)" stroke-width="var(--lw)"><circle cx="11" cy="11" r="8"/><path d="M17 17L26 26"/></svg>
<input aria-label="Stelle direkt suchen" value="Psalm 23" style="width:100%;min-width:0;font-size:19px">
</section>
<small>BUCH</small>
<button class="book">Psalmen
<svg width="22" height="14" viewBox="0 0 22 14" fill="none" stroke="var(--ac)" stroke-width="var(--lw)"><path d="M2 2L11 11L20 2"/></svg>
</button>
<section class="preview">
<section><small>KAPITEL</small><strong style="display:block;font:700 46px/1.15 var(--font-head)">23</strong></section>
<small>1 bis 150</small>
</section>
<section class="numbers" aria-label="Kapitelnummer">
<button>1</button><button>2</button><button>3</button>
<button>4</button><button>5</button><button>6</button>
<button>7</button><button>8</button><button>9</button>
<button style="font:600 17px var(--font)">Löschen</button>
<button>0</button>
<button aria-label="Letzte Ziffer löschen"><svg width="31" height="24" viewBox="0 0 31 24" fill="none" stroke="var(--ac)" stroke-width="var(--lw)"><path d="M10 2H29V22H10L2 12ZM14 7L24 17M24 7L14 17"/></svg></button>
</section>
<section style="margin-top:21px">
<small>ZULETZT GELESEN</small>
<section style="display:flex;gap:24px">
<button style="font-weight:600;text-decoration:underline;text-underline-offset:5px">Johannes 3</button>
<button style="font-weight:600;text-decoration:underline;text-underline-offset:5px">Jesaja 41</button>
</section>
</section>
</main>
<footer>
<button>Psalm 23 öffnen<svg width="31" height="24" viewBox="0 0 31 24" fill="none" stroke="var(--onac)" stroke-width="var(--lw)"><path d="M1 12H28M18 2L28 12L18 22"/></svg></button>
</footer>
</div>
```

### Bildschirm 4 Variante X: Das Themenregister

Statt eines gleichförmigen Themenrasters mit erklärendem Hinweis über der Menüleiste zeigt die Seite einen offenen Themenindex, echte Lesestellen und fünf eigenständig gezeichnete Navigationszeichen.

```html
<div id="pw4x">
<style>
#pw4x{--bg:#ffeff2;--fg:#102e30;--mute:#30484a;--ac:#00474b;--ac2:#ffd3dd;--card:#cfeeed;--line:#64898a;--radius:0px;--font:"Fira Sans Condensed",sans-serif;--font-head:"Bitter",serif;--onac:#fff8fa;--lw:2px;width:390px;height:844px;background:var(--bg);color:var(--fg);font:18px/1.3 var(--font);display:flex;flex-direction:column;overflow:hidden}
#pw4x *{box-sizing:border-box}
#pw4x button,#pw4x input{font:inherit;color:inherit;background:none;border:0;border-radius:var(--radius);min-height:44px;min-width:44px;padding:0;text-align:left}
#pw4x main{flex:1;min-height:0;overflow:auto;padding:49px 22px 20px}
#pw4x h1{font:700 35px/1.2 var(--font-head);margin:0}
#pw4x h2{font:700 28px/1.2 var(--font-head);margin:0 0 13px}
#pw4x small{font-size:15px;color:var(--mute);font-weight:600;letter-spacing:1px}
#pw4x input{flex:1;min-width:0;font-size:18px}
#pw4x input::placeholder{color:var(--mute);opacity:1}
#pw4x .themes{display:flex;gap:6px 20px;flex-wrap:wrap;margin:7px 0 20px}
#pw4x .themes button{font-size:19px;font-weight:600}
#pw4x .themes button[aria-pressed=true]{border-bottom:4px solid var(--ac)}
#pw4x .passage{display:block;width:100%;border-top:1px solid var(--line);padding:13px 0 15px}
#pw4x .passage strong{font-size:17px;color:var(--ac)}
#pw4x .passage span{font:400 19px/1.42 var(--font-head);display:block;margin-top:5px}
#pw4x nav{display:grid;grid-template-columns:1fr 1fr 1fr 1.35fr .8fr;flex:none;border-top:2px solid var(--ac);padding:0 8px 27px}
#pw4x nav button{display:flex;flex-direction:column;align-items:center;justify-content:center;gap:4px;font-size:15px;font-weight:600;height:67px}
#pw4x nav svg{width:25px;height:25px;fill:none;stroke:var(--ac);stroke-width:var(--lw)}
#pw4x nav button[aria-current]{background:var(--ac);color:var(--onac)}
#pw4x nav button[aria-current] svg{stroke:var(--onac)}
</style>
<main>
<h1>Entdecken</h1>
<label style="display:flex;gap:13px;align-items:center;background:var(--card);padding:7px 15px;margin:21px 0 27px;border-bottom:3px solid var(--ac)">
<svg width="25" height="25" viewBox="0 0 28 28" fill="none" stroke="var(--ac)" stroke-width="var(--lw)"><circle cx="11" cy="11" r="8"/><path d="M17 17L26 26"/></svg>
<input aria-label="Bibeltext durchsuchen" placeholder="In der Bibel suchen">
</label>
<small>THEMENREGISTER</small>
<section class="themes">
<button aria-pressed="true">Trost</button>
<button>Hoffnung</button>
<button>Gebet</button>
<button>Vertrauen</button>
<button>Dank</button>
<button>Vergebung</button>
<button>Neuanfang</button>
</section>
<section style="border-top:4px solid var(--ac);padding-top:17px">
<h2>Worte zum Trost</h2>
<button class="passage">
<strong>Psalm 23,4</strong>
<span>… denn du bist bei mir, dein Stecken und Stab trösten mich.</span>
</button>
<button class="passage">
<strong>Psalm 121,2</strong>
<span>Meine Hilfe kommt von dem HERRN, der Himmel und Erde gemacht hat.</span>
</button>
<button style="display:flex;align-items:center;justify-content:space-between;width:100%;font-weight:600;border-top:1px solid var(--line);margin-top:4px;padding-top:9px">
Lesepläne zum Thema
<svg width="27" height="23" viewBox="0 0 27 23" fill="none" stroke="var(--ac)" stroke-width="var(--lw)"><path d="M1 12H25M16 3L25 12L16 21"/></svg>
</button>
</section>
</main>
<nav aria-label="Hauptmenü">
<button><svg viewBox="0 0 28 28"><path d="M2 23H26M5 20V10M23 20V10M8 18a6 6 0 0112 0M14 3V8M5 5L8 8M23 5L20 8"/></svg>Heute</button>
<button><svg viewBox="0 0 28 28"><path d="M2 5Q9 3 14 8Q19 3 26 5V23Q19 21 14 25Q9 21 2 23ZM14 8V25M19 5V14L21 12L23 14V5"/></svg>Bibel</button>
<button><svg viewBox="0 0 28 28"><path d="M3 25V14L8 12V25ZM11 25V8L16 6V25ZM19 25V4L24 2V25ZM3 19H8M11 13H16M19 9H24"/></svg>Pläne</button>
<button aria-current="page"><svg viewBox="0 0 28 28"><path d="M2 6L10 3L18 7L26 4V22L18 25L10 21L2 24ZM10 3V21M18 7V25M5 15L8 12M20 15L23 12"/></svg>Entdecken</button>
<button><svg viewBox="0 0 28 28"><path d="M20 15V25H3V4H15M9 20L10 15L22 3L26 7L14 19ZM19 6L23 10"/></svg>Ich</button>
</nav>
</div>
```

### Bildschirm 4 Variante Y: Die Konkordanz

Die Seite beginnt als funktionierende Bibelsuche mit nach Büchern gegliederten Fundstellen, während unten ein reines Wortregister mit kräftiger Markierung die Symbolleiste ersetzt.

```html
<div id="pw4y">
<style>
#pw4y{--bg:#ffeff2;--fg:#102e30;--mute:#30484a;--ac:#00474b;--ac2:#ffd3dd;--card:#cfeeed;--line:#64898a;--radius:0px;--font:"Fira Sans Condensed",sans-serif;--font-head:"Bitter",serif;--onac:#fff8fa;--lw:2px;width:390px;height:844px;background:var(--bg);color:var(--fg);font:18px/1.3 var(--font);display:flex;flex-direction:column;overflow:hidden}
#pw4y *{box-sizing:border-box}
#pw4y button,#pw4y input{font:inherit;color:inherit;background:none;border:0;border-radius:var(--radius);min-width:44px;min-height:44px;padding:0;text-align:left}
#pw4y main{flex:1;min-height:0;overflow:auto}
#pw4y header{padding:49px 23px 24px;background:var(--ac);color:var(--onac)}
#pw4y h1{font:700 32px var(--font-head);margin:0 0 19px}
#pw4y header label{background:var(--bg);color:var(--fg);display:flex;align-items:center;gap:10px;padding:6px 10px 6px 15px}
#pw4y input{width:100%;min-width:0;font:500 22px var(--font-head)}
#pw4y header button{display:flex;align-items:center;justify-content:center}
#pw4y small{font-size:15px;font-weight:600;color:var(--mute)}
#pw4y h2{font:700 23px var(--font-head);margin:20px 0 8px}
#pw4y .hit{display:grid;grid-template-columns:58px 1fr;gap:9px;width:100%;border-top:1px solid var(--line);padding:15px 0;align-items:start}
#pw4y .hit b{font:700 17px/1.65 var(--font);color:var(--ac)}
#pw4y .hit span{font:400 19px/1.48 var(--font-head)}
#pw4y mark{background:var(--ac2);color:var(--fg);font-weight:600;padding:0 2px}
#pw4y nav{display:grid;grid-template-columns:1fr 1fr 1fr 1.35fr .8fr;padding:0 9px 29px;border-top:1px solid var(--line);flex:none}
#pw4y nav button{font-size:16px;font-weight:600;height:63px;text-align:center}
#pw4y nav button[aria-current]{border-top:5px solid var(--ac);background:var(--ac2);font-weight:700}
</style>
<main>
<header>
<h1>Entdecken</h1>
<label>
<svg width="26" height="26" viewBox="0 0 28 28" fill="none" stroke="var(--ac)" stroke-width="var(--lw)"><circle cx="11" cy="11" r="8"/><path d="M17 17L26 26"/></svg>
<input aria-label="Suchbegriff" value="Hirte">
<button aria-label="Suchbegriff löschen"><svg width="21" height="21" viewBox="0 0 21 21" stroke="var(--ac)" stroke-width="var(--lw)"><path d="M3 3L18 18M18 3L3 18"/></svg></button>
</label>
<section style="display:flex;justify-content:space-between;gap:12px;padding-top:12px">
<button style="font-size:17px;font-weight:600;text-decoration:underline;text-underline-offset:5px">Ganze Bibel</button>
<button style="font-size:17px">Luther 1912
<svg width="17" height="12" viewBox="0 0 17 12" fill="none" stroke="var(--onac)" stroke-width="var(--lw)" style="margin-left:8px"><path d="M1 2L8 9L16 2"/></svg>
</button>
</section>
</header>
<section style="padding:23px 23px 20px">
<small>FUNDSTELLEN NACH BUCH</small>
<h2>Psalmen</h2>
<button class="hit">
<b>23,1</b><span>… Der HERR ist mein <mark>Hirte</mark>; mir wird nichts mangeln.</span>
</button>
<h2>Johannes</h2>
<button class="hit">
<b>10,11</b><span>Ich bin der gute <mark>Hirte</mark>. Der gute <mark>Hirte</mark> läßt sein Leben für die Schafe.</span>
</button>
<button style="display:flex;justify-content:space-between;align-items:center;border-top:3px solid var(--ac);margin-top:23px;width:100%;font-weight:600;padding-top:11px">
Alle Fundstellen anzeigen
<svg width="28" height="23" viewBox="0 0 28 23" fill="none" stroke="var(--ac)" stroke-width="var(--lw)"><path d="M1 12H26M17 3L26 12L17 21"/></svg>
</button>
</section>
</main>
<nav aria-label="Hauptmenü">
<button>Heute</button><button>Bibel</button><button>Pläne</button><button aria-current="page">Entdecken</button><button>Ich</button>
</nav>
</div>
```

### Bildschirm 5 Variante X: Die Leseordnung

Die laufenden Pläne sind nach ihrer nächsten Handlung statt nach gleich aufgebauten Coverzeilen geordnet, mit offen sichtbarem Rückstand, eigener Fortschrittsgrafik und einem getrennten Zugang zu neuen Plänen.

```html
<div id="pw5x">
<style>
#pw5x{--bg:#ffeff2;--fg:#102e30;--mute:#30484a;--ac:#00474b;--ac2:#ffd3dd;--card:#cfeeed;--line:#64898a;--radius:0px;--font:"Fira Sans Condensed",sans-serif;--font-head:"Bitter",serif;--onac:#fff8fa;--lw:2px;width:390px;height:844px;background:var(--bg);color:var(--fg);font:18px/1.3 var(--font);display:flex;flex-direction:column;overflow:hidden}
#pw5x *{box-sizing:border-box}
#pw5x button{font:inherit;color:inherit;background:none;border:0;border-radius:var(--radius);min-height:44px;min-width:44px;padding:0;text-align:left}
#pw5x main{flex:1;min-height:0;overflow:auto;padding:49px 22px 22px}
#pw5x header{display:flex;align-items:center;justify-content:space-between;border-bottom:4px solid var(--ac);padding-bottom:14px}
#pw5x h1{font:700 35px/1.2 var(--font-head);margin:0}
#pw5x h2{font:700 24px/1.2 var(--font-head);margin:7px 0}
#pw5x small{font-size:15px;color:var(--mute);font-weight:600}
#pw5x .label{font-size:15px;font-weight:700;letter-spacing:1.4px}
#pw5x .inline{display:flex;justify-content:space-between;align-items:center;gap:12px}
#pw5x .primary{display:flex;align-items:center;justify-content:space-between;gap:15px;background:var(--ac);color:var(--onac);padding:13px 16px;width:100%;font-size:20px;font-weight:600;margin-top:17px}
#pw5x nav{display:grid;grid-template-columns:1fr 1fr 1fr 1.35fr .8fr;flex:none;border-top:2px solid var(--ac);padding:0 8px 27px}
#pw5x nav button{display:flex;flex-direction:column;align-items:center;justify-content:center;gap:4px;font-size:15px;font-weight:600;height:67px}
#pw5x nav svg{width:25px;height:25px;fill:none;stroke:var(--ac);stroke-width:var(--lw)}
#pw5x nav button[aria-current]{background:var(--ac);color:var(--onac)}
#pw5x nav button[aria-current] svg{stroke:var(--onac)}
</style>
<main>
<header>
<h1>Meine Pläne</h1>
<button aria-label="Erinnerungen" style="display:flex;align-items:center;justify-content:center">
<svg width="28" height="28" viewBox="0 0 28 28" stroke="var(--ac)" stroke-width="var(--lw)" fill="none"><path d="M4 21H24L21 16V10A7 7 0 007 10V16ZM11 24Q14 28 17 24M14 1V4"/></svg>
</button>
</header>
<article style="padding-top:22px">
<span class="label">HEUTE</span>
<section class="inline" style="align-items:end">
<section><h2>Sieben Psalmen</h2><small>Tag 5 von 7</small></section>
<svg width="115" height="60" viewBox="0 0 115 60" role="img" aria-label="Vier von sieben Tagen gelesen">
<path fill="var(--ac)" d="M1 59V41L13 38V59ZM17 59V35L29 32V59ZM33 59V29L45 26V59ZM49 59V23L61 20V59Z"/>
<path fill="none" stroke="var(--ac)" stroke-width="var(--lw)" d="M65 58V17L77 14V58ZM81 58V11L93 8V58ZM97 58V5L109 2V58Z"/>
<path stroke="var(--bg)" stroke-width="var(--lw)" d="M3 47H11M19 41H27M35 35H43M51 29H59"/>
<path stroke="var(--ac)" stroke-width="var(--lw)" d="M67 23H75M83 17H91M99 11H107"/>
</svg>
</section>
<button class="primary">Psalm 23 lesen<svg width="28" height="22" viewBox="0 0 28 22" fill="none" stroke="var(--onac)" stroke-width="var(--lw)"><path d="M1 11H26M17 2L26 11L17 20"/></svg></button>
</article>
<article style="background:var(--card);margin:25px -22px 0;padding:20px 22px 15px;border-top:2px solid var(--ac)">
<span class="label">NOCH OFFEN</span>
<h2>Johannes in 21 Tagen</h2>
<section class="inline">
<section><strong style="font:700 24px var(--font-head)">2 Tage</strong><small style="display:block;margin-top:3px">Johannes 8 und 9</small></section>
<button style="border:2px solid var(--ac);padding:9px 18px;font-weight:600">Aufholen</button>
</section>
<button style="font-size:16px;text-decoration:underline;text-underline-offset:5px;margin-top:5px">Zeitplan verschieben</button>
</article>
<section style="margin-top:22px">
<button class="inline" style="width:100%;border-bottom:1px solid var(--line);padding-bottom:10px;font:700 23px var(--font-head)">Neue Pläne finden
<svg width="27" height="27" viewBox="0 0 27 27" stroke="var(--ac)" stroke-width="var(--lw)"><path d="M13.5 2V25M2 13.5H25"/></svg>
</button>
<button style="font-size:17px;font-weight:600;margin-top:6px">Abgeschlossene Pläne</button>
</section>
</main>
<nav aria-label="Hauptmenü">
<button><svg viewBox="0 0 28 28"><path d="M2 23H26M5 20V10M23 20V10M8 18a6 6 0 0112 0M14 3V8M5 5L8 8M23 5L20 8"/></svg>Heute</button>
<button><svg viewBox="0 0 28 28"><path d="M2 5Q9 3 14 8Q19 3 26 5V23Q19 21 14 25Q9 21 2 23ZM14 8V25M19 5V14L21 12L23 14V5"/></svg>Bibel</button>
<button aria-current="page"><svg viewBox="0 0 28 28"><path d="M3 25V14L8 12V25ZM11 25V8L16 6V25ZM19 25V4L24 2V25ZM3 19H8M11 13H16M19 9H24"/></svg>Pläne</button>
<button><svg viewBox="0 0 28 28"><path d="M2 6L10 3L18 7L26 4V22L18 25L10 21L2 24ZM10 3V21M18 7V25M5 15L8 12M20 15L23 12"/></svg>Entdecken</button>
<button><svg viewBox="0 0 28 28"><path d="M20 15V25H3V4H15M9 20L10 15L22 3L26 7L14 19ZM19 6L23 10"/></svg>Ich</button>
</nav>
</div>
```

### Bildschirm 5 Variante Y: Der aufgefaltete Plan

Statt mehrerer gleichwertiger Planvorschauen erscheint der aktuelle Plan als unmittelbar bedienbare Tagesfolge mit Seitenregister, während Rückstand und neue Pläne den Anfang und das Ende der Seite bilden.

```html
<div id="pw5y">
<style>
#pw5y{--bg:#ffeff2;--fg:#102e30;--mute:#30484a;--ac:#00474b;--ac2:#ffd3dd;--card:#cfeeed;--line:#64898a;--radius:0px;--font:"Fira Sans Condensed",sans-serif;--font-head:"Bitter",serif;--onac:#fff8fa;--lw:2px;width:390px;height:844px;background:var(--bg);color:var(--fg);font:18px/1.3 var(--font);display:flex;flex-direction:column;overflow:hidden}
#pw5y *{box-sizing:border-box}
#pw5y button{font:inherit;color:inherit;background:none;border:0;border-radius:var(--radius);min-width:44px;min-height:44px;padding:0;text-align:left}
#pw5y main{flex:1;min-height:0;overflow:auto}
#pw5y header{padding:48px 22px 15px;display:flex;justify-content:space-between;align-items:center}
#pw5y h1{font:700 35px var(--font-head);margin:0}
#pw5y h2{font:700 25px/1.25 var(--font-head);margin:0}
#pw5y small{font-size:15px;color:var(--mute);font-weight:600}
#pw5y .days{display:grid;grid-template-columns:55px 1fr;align-items:stretch;margin-top:16px}
#pw5y .days button{display:flex;align-items:center;justify-content:space-between;gap:10px;padding:8px 12px 8px 15px;border-bottom:1px solid var(--line);width:100%;min-height:49px;font-size:18px}
#pw5y .days button svg{width:21px;height:21px;stroke:var(--ac);fill:none;stroke-width:var(--lw);flex:none}
#pw5y .days button[aria-current]{background:var(--ac);color:var(--onac);font-weight:600;min-height:56px}
#pw5y nav{display:grid;grid-template-columns:1fr 1fr 1fr 1.35fr .8fr;padding:0 9px 29px;border-top:1px solid var(--line);flex:none}
#pw5y nav button{font-size:16px;font-weight:600;height:63px;text-align:center}
#pw5y nav button[aria-current]{border-top:5px solid var(--ac);background:var(--ac2);font-weight:700}
</style>
<main>
<header>
<h1>Lesepläne</h1>
<button style="font-weight:600;display:flex;gap:8px;align-items:center">
<svg width="20" height="20" viewBox="0 0 20 20" stroke="var(--ac)" stroke-width="var(--lw)"><path d="M10 1V19M1 10H19"/></svg>
Neuer Plan
</button>
</header>
<section style="padding:14px 22px;background:var(--ac2);display:flex;align-items:center;justify-content:space-between;gap:10px">
<section>
<strong style="font-size:18px">Johannes in 21 Tagen</strong>
<small style="display:block;margin-top:3px">2 Tage noch offen</small>
</section>
<button style="text-decoration:underline;text-underline-offset:5px;font-weight:700">Aufholen</button>
</section>
<article style="padding:24px 22px 0">
<section style="display:flex;align-items:center;justify-content:space-between;gap:8px">
<h2>Sieben Psalmen</h2>
<button aria-label="Erinnerung für diesen Plan" style="text-align:center"><svg width="26" height="26" viewBox="0 0 28 28" stroke="var(--ac)" stroke-width="var(--lw)" fill="none"><path d="M4 21H24L21 16V10A7 7 0 007 10V16ZM11 24Q14 28 17 24M14 1V4"/></svg></button>
</section>
<small>4 von 7 Tagen gelesen</small>
<section class="days">
<svg width="55" height="350" viewBox="0 0 55 350" role="img" aria-label="Vier abgeschlossene und drei offene Tage">
<path fill="var(--ac)" d="M3 12L21 7V39H3ZM3 61L25 56V88H3ZM3 110L29 105V137H3ZM3 159L33 154V186H3Z"/>
<path fill="none" stroke="var(--ac)" stroke-width="var(--lw)" d="M3 208L37 203V235H3ZM3 260L41 255V287H3ZM3 309L45 304V336H3Z"/>
<path stroke="var(--bg)" stroke-width="var(--lw)" d="M7 21H17M7 70H21M7 119H25M7 168H29"/>
<path stroke="var(--ac)" stroke-width="var(--lw)" d="M7 217H33M7 269H37M7 318H41"/>
</svg>
<section>
<button>1 · Psalm 1<svg viewBox="0 0 24 24"><path d="M2 12L9 19L22 5"/></svg></button>
<button>2 · Psalm 8<svg viewBox="0 0 24 24"><path d="M2 12L9 19L22 5"/></svg></button>
<button>3 · Psalm 13<svg viewBox="0 0 24 24"><path d="M2 12L9 19L22 5"/></svg></button>
<button>4 · Psalm 19<svg viewBox="0 0 24 24"><path d="M2 12L9 19L22 5"/></svg></button>
<button aria-current="step">5 · Psalm 23<strong style="font-size:16px">Lesen</strong></button>
<button>6 · Psalm 27<small>Morgen</small></button>
<button>7 · Psalm 121<small>16. Dez.</small></button>
</section>
</section>
</article>
<section style="margin:17px 22px 10px;border-top:3px solid var(--ac);padding-top:8px">
<button style="display:flex;justify-content:space-between;align-items:center;width:100%;font-weight:600">Weitere Pläne entdecken
<svg width="27" height="23" viewBox="0 0 27 23" fill="none" stroke="var(--ac)" stroke-width="var(--lw)"><path d="M1 12H25M16 3L25 12L16 21"/></svg></button>
</section>
</main>
<nav aria-label="Hauptmenü">
<button>Heute</button><button>Bibel</button><button aria-current="page">Pläne</button><button>Entdecken</button><button>Ich</button>
</nav>
</div>
```

### Bildschirm 6 Variante X: Die fünfte Pfeife

Anstelle von Siegerhaken, Wochenkreisen, Teilen und dem sofortigen nächsten Tag zeigt eine große musikalische Fortschrittszeichnung den abgeschlossenen Leseschritt und führt mit einem einzigen Knopf zurück.

```html
<div id="pw6x">
<style>
#pw6x{--bg:#ffeff2;--fg:#102e30;--mute:#30484a;--ac:#00474b;--ac2:#ffd3dd;--card:#cfeeed;--line:#64898a;--radius:0px;--font:"Fira Sans Condensed",sans-serif;--font-head:"Bitter",serif;--onac:#fff8fa;--lw:2px;width:390px;height:844px;background:var(--bg);color:var(--fg);font:18px/1.3 var(--font);display:flex;flex-direction:column;overflow:hidden}
#pw6x *{box-sizing:border-box}
#pw6x button{font:inherit;color:inherit;background:none;border:0;border-radius:var(--radius);min-width:44px;min-height:44px;padding:0}
#pw6x main{flex:1;min-height:0;overflow:auto;padding:54px 25px 20px}
#pw6x h1{font:700 39px/1.17 var(--font-head);margin:18px 0 9px}
#pw6x small{font-size:16px;color:var(--mute)}
#pw6x .label{font-size:15px;font-weight:700;letter-spacing:1.5px}
#pw6x footer{padding:13px 25px 34px}
#pw6x footer button{display:flex;align-items:center;justify-content:space-between;background:var(--ac);color:var(--onac);font-size:22px;font-weight:600;width:100%;padding:16px 20px}
</style>
<main>
<header style="display:flex;justify-content:space-between;align-items:center;gap:15px;border-bottom:4px solid var(--ac);padding-bottom:15px">
<span class="label">SIEBEN PSALMEN</span>
<small>14. Dezember</small>
</header>
<h1>Tag 5<br>geschafft.</h1>
<small>Psalm 23 ist gelesen.</small>
<figure style="margin:28px 0 0">
<svg width="100%" height="200" viewBox="0 0 340 200" role="img" aria-label="Die ersten fünf von sieben Pfeifen sind ausgefüllt">
<path fill="var(--ac)" d="M4 194V130L40 120V194ZM52 194V111L88 101V194ZM100 194V92L136 82V194ZM148 194V73L184 63V194Z"/>
<path fill="var(--card)" stroke="var(--ac)" stroke-width="3" d="M196 193V54L232 44V193Z"/>
<path fill="none" stroke="var(--ac)" stroke-width="3" d="M244 193V35L280 25V193ZM292 193V16L328 6V193Z"/>
<path stroke="var(--bg)" stroke-width="5" d="M11 148H33M59 129H81M107 110H129M155 91H177"/>
<path stroke="var(--ac)" stroke-width="4" d="M203 72H225M251 53H273M299 34H321"/>
<path stroke="var(--ac)" stroke-width="3" fill="none" d="M202 125L212 135L227 114M0 197H335"/>
</svg>
<figcaption style="display:flex;justify-content:space-between;align-items:center;gap:10px;padding-top:9px">
<strong style="font-size:18px">5 von 7 Tagen gelesen</strong>
<small>Noch 2 Tage</small>
</figcaption>
</figure>
<section style="margin-top:33px;background:var(--card);padding:18px 19px;display:flex;align-items:center;gap:19px">
<strong style="font:700 51px/1 var(--font-head)">5</strong>
<section><strong style="display:block;font-size:20px">Tage in Folge</strong><small>Seit dem 10. Dezember</small></section>
</section>
<section style="display:flex;justify-content:space-between;align-items:center;margin-top:26px;border-top:1px solid var(--line);padding-top:17px">
<small>Für morgen</small>
<strong style="font:600 23px var(--font-head)">Psalm 27</strong>
</section>
</main>
<footer>
<button>Fertig
<svg width="30" height="24" viewBox="0 0 30 24" stroke="var(--onac)" stroke-width="var(--lw)" fill="none"><path d="M2 12H28M18 2L28 12L18 22"/></svg>
</button>
</footer>
</div>
```

### Bildschirm 6 Variante Y: Die Lesespur

Die Bestätigung wird zu einem persönlichen, chronologisch gesetzten Lesebeleg mit den tatsächlich gelesenen Kapiteln, statt den Abschluss als teilbare Auszeichnung zu inszenieren.

```html
<div id="pw6y">
<style>
#pw6y{--bg:#ffeff2;--fg:#102e30;--mute:#30484a;--ac:#00474b;--ac2:#ffd3dd;--card:#cfeeed;--line:#64898a;--radius:0px;--font:"Fira Sans Condensed",sans-serif;--font-head:"Bitter",serif;--onac:#fff8fa;--lw:2px;width:390px;height:844px;background:var(--bg);color:var(--fg);font:18px/1.3 var(--font);display:flex;flex-direction:column;overflow:hidden}
#pw6y *{box-sizing:border-box}
#pw6y button{font:inherit;color:inherit;background:none;border:0;border-radius:var(--radius);min-width:44px;min-height:44px;padding:0}
#pw6y main{flex:1;min-height:0;overflow:auto}
#pw6y header{background:var(--ac);color:var(--onac);padding:53px 25px 28px}
#pw6y h1{font:700 36px/1.2 var(--font-head);margin:22px 0 10px}
#pw6y h2{font:700 28px/1.2 var(--font-head);margin:0 0 16px}
#pw6y small{font-size:16px}
#pw6y .journal{margin:0;padding:0;list-style:none}
#pw6y .journal li{display:grid;grid-template-columns:75px 35px 1fr;gap:11px;align-items:center;min-height:49px;border-top:1px solid var(--line)}
#pw6y .journal time{font-size:16px;color:var(--mute)}
#pw6y .journal svg{width:26px;height:33px;stroke:var(--ac);stroke-width:var(--lw);fill:none}
#pw6y .journal span{font:500 19px var(--font-head)}
#pw6y footer{padding:12px 25px 33px}
#pw6y footer button{width:100%;background:var(--ac);color:var(--onac);padding:16px 20px;font-size:22px;font-weight:600}
</style>
<main>
<header>
<section style="display:flex;justify-content:space-between;align-items:center;gap:15px">
<strong style="font-size:15px;letter-spacing:1.5px">SIEBEN PSALMEN</strong>
<small>Tag 5 von 7</small>
</section>
<h1>Für heute<br>geschafft.</h1>
<section style="display:flex;align-items:center;gap:12px">
<svg width="25" height="24" viewBox="0 0 25 24" stroke="var(--card)" stroke-width="3" fill="none"><path d="M2 12L9 19L23 4"/></svg>
<span>Psalm 23 gelesen</span>
</section>
</header>
<article style="padding:30px 25px 20px">
<h2>5 Tage in Folge</h2>
<ol class="journal">
<li>
<time>10. Dez.</time>
<svg viewBox="0 0 26 33"><path d="M4 31V19L16 15V31ZM7 23H13"/></svg>
<span>Psalm 1</span>
</li>
<li>
<time>11. Dez.</time>
<svg viewBox="0 0 26 33"><path d="M4 31V16L16 12V31ZM7 20H13"/></svg>
<span>Psalm 8</span>
</li>
<li>
<time>12. Dez.</time>
<svg viewBox="0 0 26 33"><path d="M4 31V13L16 9V31ZM7 17H13"/></svg>
<span>Psalm 13</span>
</li>
<li>
<time>13. Dez.</time>
<svg viewBox="0 0 26 33"><path d="M4 31V10L16 6V31ZM7 14H13"/></svg>
<span>Psalm 19</span>
</li>
<li style="background:var(--card);margin:0 -10px;padding:0 10px;border-top:2px solid var(--ac)">
<time>Heute</time>
<svg viewBox="0 0 26 33"><path d="M4 31V7L16 3V31Z" fill="var(--ac)"/><path d="M7 11H13" stroke="var(--card)"/></svg>
<span style="font-weight:700">Psalm 23</span>
</li>
</ol>
<section style="margin-top:28px;padding-top:17px;border-top:3px solid var(--ac);display:flex;align-items:baseline;justify-content:space-between">
<small style="color:var(--mute)">Morgen · Tag 6</small>
<strong style="font:600 22px var(--font-head)">Psalm 27</strong>
</section>
</article>
</main>
<footer><button>Fertig</button></footer>
</div>
```

### Bildschirm 7 Variante X: Das private Archiv

Anstelle von Profilbild, sozialen Kennzahlen und einer langen gleichförmigen Menüliste beginnt „Ich“ mit der eigenen Suche und einer tatsächlich lesbaren Notiz, gefolgt von zwei klar getrennten Funktionsgruppen.

```html
<div id="pw7x">
<style>
#pw7x{--bg:#ffeff2;--fg:#102e30;--mute:#30484a;--ac:#00474b;--ac2:#ffd3dd;--card:#cfeeed;--line:#64898a;--radius:0px;--font:"Fira Sans Condensed",sans-serif;--font-head:"Bitter",serif;--onac:#fff8fa;--lw:2px;width:390px;height:844px;background:var(--bg);color:var(--fg);font:18px/1.3 var(--font);display:flex;flex-direction:column;overflow:hidden}
#pw7x *{box-sizing:border-box}
#pw7x button,#pw7x input{font:inherit;color:inherit;background:none;border:0;border-radius:var(--radius);min-width:44px;min-height:44px;padding:0;text-align:left}
#pw7x main{flex:1;min-height:0;overflow:auto;padding:48px 22px 18px}
#pw7x h1{font:700 36px/1.2 var(--font-head);margin:0}
#pw7x small{font-size:15px;font-weight:600;color:var(--mute)}
#pw7x input{flex:1;min-width:0;font-size:17px}
#pw7x input::placeholder{color:var(--mute);opacity:1}
#pw7x .row{display:flex;align-items:center;justify-content:space-between;width:100%;border-bottom:1px solid var(--line);min-height:48px;gap:15px;font-size:19px}
#pw7x .row strong{font-weight:600}
#pw7x .row svg{width:22px;height:22px;stroke:var(--ac);stroke-width:var(--lw);fill:none}
#pw7x nav{display:grid;grid-template-columns:1fr 1fr 1fr 1.35fr .8fr;flex:none;border-top:2px solid var(--ac);padding:0 8px 27px}
#pw7x nav button{display:flex;flex-direction:column;align-items:center;justify-content:center;gap:4px;font-size:15px;font-weight:600;height:67px}
#pw7x nav svg{width:25px;height:25px;fill:none;stroke:var(--ac);stroke-width:var(--lw)}
#pw7x nav button[aria-current]{background:var(--ac);color:var(--onac)}
#pw7x nav button[aria-current] svg{stroke:var(--onac)}
</style>
<main>
<header style="display:flex;justify-content:space-between;align-items:center;gap:10px">
<h1>Ich</h1>
<section style="display:flex;align-items:center;gap:7px">
<svg width="20" height="23" viewBox="0 0 20 23" stroke="var(--ac)" stroke-width="var(--lw)" fill="none"><path d="M2 10H18V21H2ZM5 10V6A5 5 0 0115 6V10M10 14V18"/></svg>
<small>Auf diesem iPhone</small>
</section>
</header>
<label style="display:flex;align-items:center;gap:10px;background:var(--card);border-bottom:3px solid var(--ac);padding:6px 13px;margin:17px 0 23px">
<svg width="24" height="24" viewBox="0 0 28 28" fill="none" stroke="var(--ac)" stroke-width="var(--lw)"><circle cx="11" cy="11" r="8"/><path d="M17 17L26 26"/></svg>
<input aria-label="Notizen und Markierungen suchen" placeholder="Notizen und Markierungen suchen">
</label>
<section>
<section style="display:flex;align-items:center;justify-content:space-between;gap:10px">
<strong style="font:700 24px var(--font-head)">Notizen</strong>
<button style="font-size:17px;font-weight:600;text-decoration:underline;text-underline-offset:5px">Nach Buch</button>
</section>
<button style="display:block;border-left:4px solid var(--ac);width:100%;padding:7px 0 8px 15px;margin:5px 0 13px">
<small>Psalm 23,4 · 13. Dezember</small>
<span style="display:block;font:400 19px/1.42 var(--font-head);margin-top:5px">Den Satz „du bist bei mir“ möchte ich mir für den Besuch am Dienstag merken.</span>
</button>
<button class="row"><strong>Alle Notizen</strong><svg viewBox="0 0 24 24"><path d="M2 12H22M14 4L22 12L14 20"/></svg></button>
</section>
<section style="margin-top:12px">
<button class="row"><strong>Markierungen</strong><svg viewBox="0 0 24 24"><path d="M2 12H22M14 4L22 12L14 20"/></svg></button>
<button class="row"><strong>Lesezeichen</strong><svg viewBox="0 0 24 24"><path d="M2 12H22M14 4L22 12L14 20"/></svg></button>
<button class="row"><strong>Gebete</strong><svg viewBox="0 0 24 24"><path d="M2 12H22M14 4L22 12L14 20"/></svg></button>
</section>
<section style="margin-top:23px;border-top:3px solid var(--ac);display:flex;justify-content:space-between;gap:10px;padding-top:6px">
<button style="font-size:17px;font-weight:600">Einstellungen</button>
<button style="font-size:17px;font-weight:600">Über die Texte</button>
</section>
</main>
<nav aria-label="Hauptmenü">
<button><svg viewBox="0 0 28 28"><path d="M2 23H26M5 20V10M23 20V10M8 18a6 6 0 0112 0M14 3V8M5 5L8 8M23 5L20 8"/></svg>Heute</button>
<button><svg viewBox="0 0 28 28"><path d="M2 5Q9 3 14 8Q19 3 26 5V23Q19 21 14 25Q9 21 2 23ZM14 8V25M19 5V14L21 12L23 14V5"/></svg>Bibel</button>
<button><svg viewBox="0 0 28 28"><path d="M3 25V14L8 12V25ZM11 25V8L16 6V25ZM19 25V4L24 2V25ZM3 19H8M11 13H16M19 9H24"/></svg>Pläne</button>
<button><svg viewBox="0 0 28 28"><path d="M2 6L10 3L18 7L26 4V22L18 25L10 21L2 24ZM10 3V21M18 7V25M5 15L8 12M20 15L23 12"/></svg>Entdecken</button>
<button aria-current="page"><svg viewBox="0 0 28 28"><path d="M20 15V25H3V4H15M9 20L10 15L22 3L26 7L14 19ZM19 6L23 10"/></svg>Ich</button>
</nav>
</div>
```

### Bildschirm 7 Variante Y: Das persönliche Stellenverzeichnis

Statt eines klassischen Profils mit Funktionsliste öffnet sich ein nach Bibelbüchern geordnetes Arbeitsverzeichnis, in dem Notizen und Markierungen direkt nebeneinander auffindbar sind und die Verwaltung räumlich getrennt bleibt.

```html
<div id="pw7y">
<style>
#pw7y{--bg:#ffeff2;--fg:#102e30;--mute:#30484a;--ac:#00474b;--ac2:#ffd3dd;--card:#cfeeed;--line:#64898a;--radius:0px;--font:"Fira Sans Condensed",sans-serif;--font-head:"Bitter",serif;--onac:#fff8fa;--lw:2px;width:390px;height:844px;background:var(--bg);color:var(--fg);font:18px/1.3 var(--font);display:flex;flex-direction:column;overflow:hidden}
#pw7y *{box-sizing:border-box}
#pw7y button,#pw7y input{font:inherit;color:inherit;background:none;border:0;border-radius:var(--radius);min-width:44px;min-height:44px;padding:0;text-align:left}
#pw7y main{flex:1;min-height:0;overflow:auto}
#pw7y header{padding:47px 22px 17px;background:var(--card)}
#pw7y h1{font:700 30px/1.2 var(--font-head);margin:0}
#pw7y h2{font:700 24px/1.2 var(--font-head);margin:0}
#pw7y small{font-size:15px;color:var(--mute);font-weight:600}
#pw7y input{flex:1;min-width:0;font-size:18px}
#pw7y input::placeholder{color:var(--mute);opacity:1}
#pw7y .entry{display:grid;grid-template-columns:67px 1fr;align-items:start;gap:10px;border-top:1px solid var(--line);padding:12px 0;width:100%}
#pw7y .entry b{font-size:17px;color:var(--ac)}
#pw7y .entry span{font:400 18px/1.4 var(--font-head)}
#pw7y .entry small{display:block;margin-bottom:4px}
#pw7y nav{display:grid;grid-template-columns:1fr 1fr 1fr 1.35fr .8fr;padding:0 9px 29px;border-top:1px solid var(--line);flex:none}
#pw7y nav button{font-size:16px;font-weight:600;height:63px;text-align:center}
#pw7y nav button[aria-current]{border-top:5px solid var(--ac);background:var(--ac2);font-weight:700}
</style>
<main>
<header>
<section style="display:flex;justify-content:space-between;align-items:center;gap:12px">
<h1>Meine Stellen</h1>
<button aria-label="Einstellungen" style="display:flex;justify-content:center;align-items:center">
<svg width="28" height="28" viewBox="0 0 28 28" fill="none" stroke="var(--ac)" stroke-width="var(--lw)"><path d="M3 6H15M21 6H25M3 14H7M13 14H25M3 22H15M21 22H25M15 3H21V9H15ZM7 11H13V17H7ZM15 19H21V25H15Z"/></svg>
</button>
</section>
<label style="display:flex;align-items:center;gap:12px;border-bottom:2px solid var(--ac);margin-top:12px">
<svg width="24" height="24" viewBox="0 0 28 28" fill="none" stroke="var(--ac)" stroke-width="var(--lw)"><circle cx="11" cy="11" r="8"/><path d="M17 17L26 26"/></svg>
<input aria-label="Eigene Einträge durchsuchen" placeholder="Wort oder Bibelstelle suchen">
</label>
<section style="display:flex;gap:18px;align-items:center;margin-top:8px;flex-wrap:wrap">
<button style="font-weight:700;border-bottom:4px solid var(--ac)">Alle</button>
<button style="font-size:17px;font-weight:600">Notizen</button>
<button style="font-size:17px;font-weight:600">Markierungen</button>
</section>
</header>
<article style="padding:21px 22px 0">
<section style="display:flex;align-items:center;justify-content:space-between;gap:10px;margin-bottom:6px">
<h2>Psalmen</h2>
<button style="font-size:16px;font-weight:600;display:flex;gap:8px;align-items:center">Buch wählen
<svg width="15" height="10" viewBox="0 0 15 10" fill="none" stroke="var(--ac)" stroke-width="var(--lw)"><path d="M1 2L7 8L14 2"/></svg></button>
</section>
<button class="entry">
<b>23,4</b>
<section><small>Notiz</small><span>Den Satz „du bist bei mir“ möchte ich mir für den Besuch am Dienstag merken.</span></section>
</button>
<button class="entry">
<b>119,105</b>
<section><small>Markierung</small><span style="background:var(--ac2)">Dein Wort ist meines Fußes Leuchte …</span></section>
</button>
</article>
<section style="padding:13px 22px 0">
<section style="display:flex;justify-content:space-between;gap:15px;border-top:3px solid var(--ac);padding:7px 0">
<button style="display:flex;align-items:center;gap:9px;font-weight:600">
<svg width="23" height="26" viewBox="0 0 24 28" fill="none" stroke="var(--ac)" stroke-width="var(--lw)"><path d="M4 3H20V25L12 19L4 25ZM8 8H16"/></svg>
Lesezeichen
</button>
<button style="display:flex;align-items:center;gap:9px;font-weight:600">
<svg width="26" height="26" viewBox="0 0 28 28" fill="none" stroke="var(--ac)" stroke-width="var(--lw)"><path d="M3 23L8 13L10 4Q14 1 14 5V15L18 8Q21 6 22 10L18 22L11 26M14 15L11 19M18 22L24 25"/></svg>
Gebete
</button>
</section>
<section style="display:flex;justify-content:space-between;gap:10px;border-top:1px solid var(--line);padding-top:6px">
<button style="font-size:17px">Einstellungen</button>
<button style="font-size:17px">Über die Texte</button>
</section>
</section>
</main>
<nav aria-label="Hauptmenü">
<button>Heute</button><button>Bibel</button><button>Pläne</button><button>Entdecken</button><button aria-current="page">Ich</button>
</nav>
</div>
```

## 3. Meine Empfehlung je Bildschirm

**Bewertungsgrundlage:** eigene Entwurfsentscheidung, keine gemessene Nutzerpräferenz. Ich gewichte Lesbarkeit, unmittelbare Verständlichkeit und die drei behaupteten Produktvorteile höher als gestalterische Originalität allein.

| Nr. | Bildschirm | Wahl | Entscheidender Grund | Schwäche der Alternative |
|---:|---|:---:|---|---|
| 1 | Heute | **X** | Das tägliche Bibelwort bleibt der eigentliche Anlass des Öffnens. Der Plan ist trotzdem ohne Umweg erreichbar. | Y macht den Plan zur Hauptsache und die Bibel beinahe zum Zusatz. |
| 2 | Lesen | **X** | Die Verswerkzeuge haben einen eindeutigen Bezug zum ausgewählten Text. Die volle Lesebreite bleibt weitgehend erhalten. | Y verengt die Zeilen für ältere Leser zu stark und verursacht unnötige Umbrüche. |
| 3 | Stelle wählen | **X** | Bücher und Kapitel bleiben gleichzeitig sichtbar. Auch Menschen ohne sichere Kenntnis der Stellenangabe finden sich zurecht. | Y ist schnell für geübte Bibelleser, verlangt anderen aber zu viel Vorwissen ab. |
| 4 | Entdecken / Menü | **X** | Beschriftete Symbole verbessern die Orientierung. Die Seite bietet auch ohne eingegebenen Suchbegriff einen sinnvollen Einstieg. | Y ist ein guter Suchzustand, aber ein schwächerer Einstieg in „Entdecken“. |
| 5 | Lesepläne | **X** | Heute lesen, aufholen und neue Pläne finden sind drei sofort unterscheidbare Handlungen. | Y verbraucht zu viel Raum für einen einzelnen Plan und skaliert schlecht auf Jahrespläne. |
| 6 | Tag geschafft | **X** | Hier wird das Pfeifenregister zum wiedererkennbaren Markenzeichen. Der Abschluss bleibt ruhig und eindeutig. | Y dokumentiert gründlich, verlängert aber gedanklich eine bereits erledigte Aufgabe. |
| 7 | Ich | **Y** | Das Stellenverzeichnis macht den behaupteten Notizvorteil zum tatsächlichen Produktkern. Ein Profil ohne Konto braucht keine Profilinszenierung. | X ist zugänglich, bleibt aber stärker eine Verwaltungsseite. |

**Für die gemeinsame Umsetzung:** Auf Bildschirm 7 würde ich selbstverständlich die Menüleiste aus 4X übernehmen. Die Navigation ist eine systemweite Entscheidung und darf nicht zwischen Varianten wechseln.

Mein strengstes Urteil betrifft nicht die Gestaltung, sondern den behaupteten Vorsprung: **Das Pfeifenregister schafft Wiedererkennbarkeit, aber keinen Zahlungsgrund.** Der erfolgversprechendste Teil dieser Entwürfe ist 7Y in Verbindung mit 2X. Erst wenn das Anlegen, Wiederfinden und erneute Lesen persönlicher Gedanken erheblich angenehmer ist als bei der kostenlosen Alternative, entsteht hier ein plausibler Grund für langfristige Nutzung und möglicherweise ein Abo. Das ist eine Produkthypothese, noch kein Nachfragebeleg.
