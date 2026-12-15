# Gegenlesen: frage-design-pflanzen-entwurf-1

Stand: 2026-12-15 01:13 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-pflanzen-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-pflanzen-soll.md docs/qualitaet/gegenlesen/eingabe/design-pflanzen/marktfuehrer-1-start.jpg docs/qualitaet/gegenlesen/eingabe/design-pflanzen/marktfuehrer-2-kamera.jpg docs/qualitaet/gegenlesen/eingabe/design-pflanzen/marktfuehrer-3-ergebnis.jpg docs/qualitaet/gegenlesen/eingabe/design-pflanzen/marktfuehrer-4-doktor.jpg docs/qualitaet/gegenlesen/eingabe/design-pflanzen/marktfuehrer-5-garten.jpg docs/qualitaet/gegenlesen/eingabe/design-pflanzen/marktfuehrer-6-profil.jpg · geschätzte Kosten: 1.25 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil: Blattfalz

**Inspiration:** Botanische Papiermodelle, gefaltete Landkarten und die präzisen Schnittzeichnungen alter naturkundlicher Lehrbücher. Eine Pflanze wird nicht als Dekoration behandelt, sondern als Gegenstand, den man genauer betrachtet.

Eine helle, eisblaue Fläche trägt dunkelblaue Schrift. Gefaltete Pflanzenzeichnungen in kräftigem Kobaltblau bilden die visuelle Identität. Karminrot ist für Handlungen, Warnungen und ausgewählte Stellen reserviert. Die Oberfläche hat weder Schatten noch schwebende Karten. Feine Trennlinien, angeschnittene Illustrationen, nummerierte Blattadern und asymmetrische Satzspiegel übernehmen die Gliederung.

**Warum dieser Stil:** Die App soll beim Spaziergang ebenso glaubwürdig wirken wie bei der Frage, ob eine Zimmerpflanze für die Katze gefährlich ist. Eine präzise naturkundliche Gestaltung passt dazu besser als Wellness-Ästhetik oder eine verspielte Gartenwelt. Die gefalteten Pflanzen sind als wiederkehrendes Erkennungszeichen auch für App-Symbol, Bildschirmfotos und lokale Pflanzen-Etiketten brauchbar.

### Gestaltungssystem

| Eigenschaft | Festlegung |
|---|---|
| Grundfläche | Eisblau, nicht Weiß |
| Text | Dunkles Tintenblau |
| Primärfarbe | Karminrot |
| Zweitfarbe | Kobaltblau |
| Überschriften | Barlow Condensed, 600/700, schmal und kräftig |
| Lesetext | IBM Plex Sans, 400/600 |
| Zahlen und Belegnummern | IBM Plex Mono, 500 |
| Schriftstufen | 38–58 px Hauptaussage, 22–29 px Abschnitt, 15–17 px Lesetext, 12–13 px Metadaten |
| Formen | Kleine Ecken, offene Flächen, sichtbare Falzkanten |
| Symbole | Eigene kantige Strichzeichnungen mit ausgesparten Schnittstellen |
| Diagramme | Blattadern als Merkmalszeiger, Gießkerben, Wurzelquerschnitt, Prüfstrecken |
| Navigation | Fünf Reiter mit rechteckiger mittiger Kamerataste |

**Schriften – aus dem Gedächtnis:** Barlow Condensed, IBM Plex Sans und IBM Plex Mono sind frei lizenzierte Google Fonts unter der SIL Open Font License. Die aktuellen Lizenzdateien und tatsächlich benötigten Sprachzeichen sind vor dem Einbau zu überprüfen.

```css
:root {
  --bg: #E2EDF8;
  --fg: #152E46;
  --mute: #445F78;
  --ac: #AA1945;
  --ac2: #3057AE;
  --card: #F3F7FD;
  --line: #98B2CC;
  --radius: 3px;
  --font: 'IBM Plex Sans', sans-serif;
  --font-head: 'Barlow Condensed', sans-serif;
  --font-num: 'IBM Plex Mono', monospace;
  --on-ac: #FFFFFF;
}
```

### Eigenständigkeit gegenüber der gelieferten Referenz

| Sichtbarer Punkt | PictureThis-Nachzeichnung | Blattfalz |
|---|---|---|
| Farbwelt | Graugrün, Weiß, Violett | Eisblau, Tintenblau, Karmin, Kobalt |
| Schrift | Breite, weiche Überschriften | Schmale Schauüberschrift und technische Zahlen |
| Formen | Runde Karten und Kapseln | Offene Satzflächen, Falzkanten und Linien |
| Symbole | Runde, violette Symbolflächen | Geometrische Strichzeichnungen |
| Startanordnung | Suche, Kacheln, Artikel, Aufgaben | Große Pflanzenstudie oder konkrete Tagesaufgabe |
| Wortwahl | Funktions- und Premiumbegriffe | Beobachtungen, Prüfaufträge und konkrete nächste Schritte |

**Sicher anhand der Vorlage:** Alle sechs sichtbaren Punkte werden bewusst verändert. Die folgenden Varianten verändern jeweils mindestens drei der geforderten Aufbaupunkte gegenüber der betreffenden Nachzeichnung.

**Technische Lesart:** Jeder Block ist einzeln verwendbar, enthält genau ein äußeres `div`, seine eigenen Variablen und seine eigenen SVG-Zeichnungen. Die Kamerabilder sind zeichnerische Stellvertreter für die spätere Live-Vorschau. Die Blöcke verwenden statische Bedienelemente, keine vorgetäuschte Funktionalität. Die Inhaltsbereiche können bei längeren Übersetzungen vertikal wachsen und scrollen. Die Navigation bleibt außerhalb des Inhaltsbereichs.

**Ehrliche Grenze:** Ohne Browserprüfung und acht vollständige Übersetzungssätze kann ich weder die Pixelpassung noch die Sprachpassung als getestet ausgeben. Die Entwürfe berücksichtigen Umbruch, flexible Zeilenhöhen und mindestens 44 px hohe Bedienelemente. Die botanischen Angaben sind Gestaltungsbeispiele aus dem Gedächtnis, keine fachlich freigegebenen Datensätze. Insbesondere die Giftquellen müssen vor Veröffentlichung artspezifisch verifiziert werden.

## 2. Bildschirmentwürfe

### Bildschirm 1 Variante X: Der große Ahorn

Statt Suchfeld, Funktionskacheln und Artikelkarten beherrscht eine angeschnittene Pflanzenstudie den Einstieg; unmittelbar darunter stehen die Aufnahme und ein linearer Gießstreifen.

```html
<div class="bf1x" lang="de">
<style>
@import url('https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@600;700&family=IBM+Plex+Mono:wght@500&family=IBM+Plex+Sans:wght@400;600&display=swap');
.bf1x{
--bg:#E2EDF8;--fg:#152E46;--mute:#445F78;--ac:#AA1945;--ac2:#3057AE;--card:#F3F7FD;--line:#98B2CC;--radius:3px;--font:'IBM Plex Sans',sans-serif;--font-head:'Barlow Condensed',sans-serif;--font-num:'IBM Plex Mono',monospace;--on-ac:#FFFFFF;
width:390px;height:844px;background:var(--bg);color:var(--fg);font:15px/1.32 var(--font);display:flex;flex-direction:column;overflow:hidden;isolation:isolate;
& *{box-sizing:border-box}
& :is(h1,h2,p,figure){margin:0}
& main{flex:1;min-height:0;overflow:auto;padding:43px 21px 19px}
& header,& aside,& footer{display:flex;align-items:center;justify-content:space-between;gap:10px}
& header{border-bottom:1px solid var(--fg);padding-bottom:10px}
& strong{font:700 25px/1 var(--font-head);letter-spacing:1px}
& small{font:500 12px/1.4 var(--font-num);color:var(--mute)}
& figure{position:relative;height:248px;margin:0 -21px;overflow:hidden}
& figure svg{width:100%;height:100%}
& figcaption{position:absolute;left:21px;bottom:18px;font-size:12px;color:var(--mute)}
& figcaption b{display:block;font-size:15px;color:var(--fg)}
& h1{font:700 49px/.98 var(--font-head);letter-spacing:-.5px}
& h2{font:600 24px/1.1 var(--font-head)}
& button{font:600 15px/1.2 var(--font);color:var(--fg);background:none;border:0;border-radius:var(--radius);min-height:44px;padding:7px;cursor:pointer}
& section{display:flex;gap:9px;margin:18px 0 10px}
& section button{flex:1;border:1px solid var(--ac2);color:var(--ac2);min-height:58px;display:flex;align-items:center;justify-content:center;gap:9px}
& section button:first-child{flex:1.35;background:var(--ac);border-color:var(--ac);color:var(--on-ac)}
& aside{margin-top:24px;border-top:1px solid var(--fg);padding-top:13px}
& aside button{color:var(--ac2)}
& article{display:grid;grid-template-columns:repeat(7,1fr);margin:6px 0 12px}
& article span{font:500 12px var(--font-num);text-align:center;padding:6px 0;border-bottom:4px solid var(--line)}
& article span:first-child{background:var(--ac2);color:var(--on-ac);border-color:var(--ac2)}
& article span:nth-child(4),& article span:nth-child(6){border-color:var(--ac2)}
& footer{font-size:15px;align-items:flex-start}
& footer b{display:block}
& nav{background:var(--card);border-top:1px solid var(--line);display:grid;grid-template-columns:1fr 1fr 1.25fr 1fr 1fr;align-items:stretch;padding:8px 7px 25px}
& nav button{font:600 12px/1.2 var(--font);padding:7px 1px;color:var(--mute);overflow-wrap:anywhere}
& nav svg{width:23px;height:23px;display:block;margin:0 auto 5px;fill:none;stroke:var(--mute);stroke-width:1.7}
& nav [aria-current]{color:var(--ac2)}
& nav [aria-current] svg{stroke:var(--ac2)}
& nav button:nth-child(3){background:var(--ac);color:var(--on-ac)}
& nav button:nth-child(3) svg{stroke:var(--on-ac)}
}
</style>
<main>
<header><strong>BLATTFALZ</strong><small>DI &nbsp;15.12.2026</small></header>
<figure>
<svg viewBox="0 0 390 248" role="img" aria-label="Gefaltete Zeichnung eines Spitz-Ahornblattes">
<path d="M21 22H369M21 226H369" stroke="var(--line)" stroke-dasharray="2 6"/>
<path d="M115 207L222 145L209 105L161 108L166 87L109 50L150 53L155 31L201 66L207 45L237 67L262 0L281 49L307 25L302 81L357 48L353 78L401 75L368 109L398 123L342 145L357 164L297 159L276 192L252 169L223 153Z" fill="var(--ac2)"/>
<path d="M222 149L262 0L281 49L307 25L302 81Z" fill="var(--fg)" opacity=".74"/>
<path d="M222 149L302 81L357 48L353 78L401 75Z" fill="var(--card)" opacity=".35"/>
<path d="M222 149L398 123L342 145L357 164L297 159Z" fill="var(--fg)" opacity=".55"/>
<path d="M222 149L109 50L150 53L155 31L201 66Z" fill="var(--card)" opacity=".38"/>
<path d="M222 149L207 45L237 67L262 0Z" fill="var(--card)" opacity=".2"/>
<path d="M222 149L161 108L166 87L109 50Z" fill="var(--fg)" opacity=".35"/>
<path d="M222 149L262 1M222 149L307 25M222 149L397 77M222 149L356 163M222 149L155 31M222 149L109 50M222 149L276 192" stroke="var(--bg)" stroke-width="1.2" fill="none"/>
<path d="M222 148Q182 180 140 191T89 239" fill="none" stroke="var(--ac)" stroke-width="4"/>
<path d="M25 42V24H43M347 225H365V207" stroke="var(--fg)" stroke-width="1.5" fill="none"/>
<path d="M25 81H77L132 63" stroke="var(--ac)" fill="none"/>
<text x="25" y="73" fill="var(--ac)" style="font:500 12px var(--font-num)">01</text>
</svg>
<figcaption><b>Spitz-Ahorn</b><i>Acer platanoides</i></figcaption>
</figure>
<h1>Was wächst<br>vor dir?</h1>
<section>
<button><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="var(--on-ac)" stroke-width="1.7"><path d="M2 7H7L9 4H15L17 7H22V20H2Z"/><circle cx="12" cy="13" r="4"/></svg>Kamera öffnen</button>
<button><svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke="var(--ac2)" stroke-width="1.7"><path d="M3 4H21V20H3ZM3 17L9 11L13 15L16 12L21 17"/><circle cx="16" cy="8" r="1"/></svg>Mediathek</button>
</section>
<small>HEUTE NOCH 3 BESTIMMUNGEN GRATIS</small>
<aside><h2>Gießwoche</h2><button>Garten öffnen →</button></aside>
<article><span>DI 15</span><span>MI 16</span><span>DO 17</span><span>FR 18</span><span>SA 19</span><span>SO 20</span><span>MO 21</span></article>
<footer><p><b>Heute · Basilikum</b>Erde prüfen</p><p><b>Freitag</b>Fensterblatt</p></footer>
</main>
<nav aria-label="Hauptmenü">
<button aria-current="page"><svg viewBox="0 0 24 24"><path d="M3 11L12 3L21 11V21H14V14H10V21H3ZM12 3V8"/></svg>Start</button>
<button><svg viewBox="0 0 24 24"><path d="M5 20L16 9M6 19Q1 6 20 3Q22 20 6 19M10 15L10 9M13 12H18"/></svg>Doktor</button>
<button><svg viewBox="0 0 24 24"><path d="M2 7H7L9 4H15L17 7H22V20H2Z"/><circle cx="12" cy="13" r="4"/></svg>Bestimmen</button>
<button><svg viewBox="0 0 24 24"><path d="M4 11H20L18 21H6ZM12 11V5L7 2M12 8L18 3M3 11H21"/></svg>Garten</button>
<button><svg viewBox="0 0 24 24"><path d="M4 21V17L9 13H15L20 17V21ZM8 6L12 2L16 6V9L12 12L8 9Z"/></svg>Profil</button>
</nav>
</div>
```

### Bildschirm 1 Variante Y: Erst die Pflanze von heute

Anders als die gleichrangigen Funktionskarten der Referenz beginnt diese Variante mit einer konkreten Pflegeentscheidung, gefolgt von einer horizontalen Aufnahmestation und dem letzten Fund.

```html
<div class="bf1y" lang="de">
<style>
@import url('https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@600;700&family=IBM+Plex+Mono:wght@500&family=IBM+Plex+Sans:wght@400;600&display=swap');
.bf1y{
--bg:#E2EDF8;--fg:#152E46;--mute:#445F78;--ac:#AA1945;--ac2:#3057AE;--card:#F3F7FD;--line:#98B2CC;--radius:3px;--font:'IBM Plex Sans',sans-serif;--font-head:'Barlow Condensed',sans-serif;--font-num:'IBM Plex Mono',monospace;--on-ac:#FFFFFF;
width:390px;height:844px;display:flex;flex-direction:column;overflow:hidden;background:var(--bg);color:var(--fg);font:15px/1.35 var(--font);
& *{box-sizing:border-box}
& :is(h1,h2,p,figure){margin:0}
& main{flex:1;min-height:0;overflow:auto}
& header,& section,& article,& footer{display:flex;align-items:center;justify-content:space-between;gap:12px}
& header{padding:43px 20px 15px;background:var(--fg);color:var(--card)}
& strong{font:700 25px var(--font-head);letter-spacing:1px}
& small{font:500 12px/1.45 var(--font-num)}
& button{min-height:44px;padding:9px 12px;border:0;background:none;color:var(--fg);font:600 15px/1.2 var(--font);border-radius:var(--radius);cursor:pointer}
& figure{position:relative;background:var(--fg);color:var(--card);overflow:hidden;padding:17px 20px 23px}
& figure svg{position:absolute;right:-23px;bottom:0;width:174px;height:252px}
& figcaption{position:relative;width:66%}
& h1{font:700 46px/.99 var(--font-head);margin:9px 0 14px}
& figure button{background:var(--card);color:var(--fg);margin-top:18px}
& h2{font:700 28px/1.05 var(--font-head)}
& section{margin:15px 20px 8px}
& section button{padding:5px;color:var(--ac2)}
& ol{display:grid;grid-template-columns:repeat(7,1fr);margin:0 20px 23px;padding:0;list-style:none}
& li{font:500 12px var(--font-num);border-top:1px solid var(--line);text-align:center;padding-top:9px}
& li i{height:10px;width:10px;display:block;margin:9px auto 0;background:var(--line);transform:skew(-25deg)}
& li:first-child{color:var(--ac)}
& li:first-child i{background:var(--ac)}
& li:nth-child(4) i,& li:nth-child(6) i{background:var(--ac2)}
& article{padding:18px 20px;background:var(--ac2);color:var(--on-ac)}
& article button{background:var(--card);color:var(--ac2);padding:12px 16px}
& article p{margin-top:6px;font-size:13px}
& aside{display:flex;justify-content:space-between;align-items:center;padding:3px 20px 12px;border-bottom:1px solid var(--line)}
& aside button{color:var(--ac2);padding-left:0}
& aside small{color:var(--mute)}
& footer{padding:19px 20px}
& footer b{font:600 23px var(--font-head);display:block}
& footer small{color:var(--mute)}
& footer button{color:var(--ac2)}
& nav{display:grid;grid-template-columns:1fr 1fr 1.25fr 1fr 1fr;background:var(--card);border-top:1px solid var(--line);padding:8px 7px 25px}
& nav button{font:600 12px/1.2 var(--font);color:var(--mute);padding:7px 1px;overflow-wrap:anywhere}
& nav svg{display:block;width:23px;height:23px;margin:0 auto 5px;fill:none;stroke:var(--mute);stroke-width:1.7}
& nav [aria-current]{color:var(--ac2)}
& nav [aria-current] svg{stroke:var(--ac2)}
& nav button:nth-child(3){background:var(--ac);color:var(--on-ac)}
& nav button:nth-child(3) svg{stroke:var(--on-ac)}
}
</style>
<main>
<header><strong>BLATTFALZ</strong><small>DIENSTAG · 15.12.</small></header>
<figure>
<svg viewBox="0 0 174 252" role="img" aria-label="Gefalteter Basilikumzweig">
<path d="M78 252Q83 163 99 68M87 163L40 112M91 126L143 83M97 82L65 49" stroke="var(--line)" stroke-width="3" fill="none"/>
<path d="M88 166Q16 170 5 105L36 94L73 114Z" fill="var(--ac2)"/>
<path d="M88 166L5 105L36 94L73 114Z" fill="var(--line)"/>
<path d="M89 129Q82 57 162 58L165 94L139 126Z" fill="var(--ac2)"/>
<path d="M89 129L162 58L165 94L139 126Z" fill="var(--card)" opacity=".6"/>
<path d="M98 85L45 55L40 17L79 22L104 45Z" fill="var(--line)"/>
<path d="M98 85L40 17L79 22L104 45Z" fill="var(--ac2)"/>
<path d="M100 70L108 24L139 5L146 31L129 55Z" fill="var(--card)"/>
<path d="M100 70L139 5L146 31L129 55Z" fill="var(--ac2)"/>
<path d="M5 105L88 166M89 129L162 58M40 17L98 85M100 70L139 5" stroke="var(--bg)" stroke-width="1.4"/>
<path d="M45 200H132L120 252H57Z" fill="var(--ac)"/>
<path d="M45 200H88L120 252H57Z" fill="var(--card)" opacity=".2"/>
<path d="M38 198H139V209H38Z" fill="var(--line)"/>
</svg>
<figcaption>
<small>HEUTE IM GARTEN / 01</small>
<h1>Braucht dein Basilikum Wasser?</h1>
<p>Fühl zuerst die obere Erdschicht.</p>
<button>Pflege prüfen →</button>
</figcaption>
</figure>
<section><h2>Die nächsten 7 Tage</h2><button>Plan →</button></section>
<ol>
<li>DI 15<i></i></li><li>MI 16<i></i></li><li>DO 17<i></i></li><li>FR 18<i></i></li><li>SA 19<i></i></li><li>SO 20<i></i></li><li>MO 21<i></i></li>
</ol>
<article>
<svg width="44" height="55" viewBox="0 0 44 55" fill="none" stroke="var(--on-ac)" stroke-width="1.8" aria-hidden="true"><path d="M2 16V3H15M29 3H42V16M42 39V52H29M15 52H2V39M12 40L31 14M13 38Q6 14 33 11Q39 35 13 38M20 29L18 20M25 24H32"/></svg>
<span><h2>Neue Pflanze?</h2><p>Mit einem Foto anfangen.</p></span>
<button>Aufnehmen</button>
</article>
<aside><button>Mediathek öffnen</button><small>3 VON 3 GRATIS</small></aside>
<footer>
<svg width="51" height="59" viewBox="0 0 51 59" aria-hidden="true"><path d="M25 57L26 35L5 39L12 29L1 18L16 19L15 7L23 14L29 1L33 17L46 12L42 24L51 27L29 37Z" fill="var(--ac2)"/><path d="M26 35L29 1L33 17L46 12L42 24L51 27L29 37Z" fill="var(--fg)" opacity=".6"/><path d="M25 57L29 1M26 35L1 18M26 35L46 12" fill="none" stroke="var(--bg)"/></svg>
<span><small>LETZTER FUND · 037</small><b>Spitz-Ahorn</b><i>Acer platanoides</i></span>
<button>Herbar →</button>
</footer>
</main>
<nav aria-label="Hauptmenü">
<button aria-current="page"><svg viewBox="0 0 24 24"><path d="M3 11L12 3L21 11V21H14V14H10V21H3ZM12 3V8"/></svg>Start</button>
<button><svg viewBox="0 0 24 24"><path d="M5 20L16 9M6 19Q1 6 20 3Q22 20 6 19M10 15V9M13 12H18"/></svg>Doktor</button>
<button><svg viewBox="0 0 24 24"><path d="M2 7H7L9 4H15L17 7H22V20H2Z"/><circle cx="12" cy="13" r="4"/></svg>Bestimmen</button>
<button><svg viewBox="0 0 24 24"><path d="M4 11H20L18 21H6ZM12 11V5L7 2M12 8L18 3M3 11H21"/></svg>Garten</button>
<button><svg viewBox="0 0 24 24"><path d="M4 21V17L9 13H15L20 17V21ZM8 6L12 2L16 6V9L12 12L8 9Z"/></svg>Profil</button>
</nav>
</div>
```

### Bildschirm 2 Variante X: Offener Sucher

Anstelle eines dunklen quadratischen Fotorahmens mit zentralem Rundauslöser stehen eine randbreite Vorschau, vier offene Suchermarken und ein beschrifteter rechteckiger Auslöser im Mittelpunkt.

```html
<div class="bf2x" lang="de">
<style>
@import url('https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@600;700&family=IBM+Plex+Mono:wght@500&family=IBM+Plex+Sans:wght@400;600&display=swap');
.bf2x{
--bg:#E2EDF8;--fg:#152E46;--mute:#445F78;--ac:#AA1945;--ac2:#3057AE;--card:#F3F7FD;--line:#98B2CC;--radius:3px;--font:'IBM Plex Sans',sans-serif;--font-head:'Barlow Condensed',sans-serif;--font-num:'IBM Plex Mono',monospace;--on-ac:#FFFFFF;
width:390px;height:844px;display:flex;flex-direction:column;overflow:hidden;background:var(--bg);color:var(--fg);font:15px/1.35 var(--font);
& *{box-sizing:border-box}
& :is(h1,p,figure){margin:0}
& button{background:none;border:0;color:var(--fg);font:600 15px/1.2 var(--font);min-width:44px;min-height:44px;padding:9px;border-radius:var(--radius);cursor:pointer}
& header{display:flex;align-items:center;justify-content:space-between;gap:8px;padding:39px 13px 8px}
& header b{font:600 23px var(--font-head)}
& header button:last-child{color:var(--ac2)}
& main{flex:1;min-height:0;overflow:auto}
& figure{height:428px;position:relative;overflow:hidden;background:var(--line)}
& figure>svg{width:100%;height:100%}
& figcaption{position:absolute;left:18px;bottom:16px;background:var(--fg);padding:10px 13px;color:var(--card);font-size:15px}
& section{padding:18px 20px 9px}
& h1{font:700 35px/1 var(--font-head);margin-bottom:8px}
& section p{color:var(--mute)}
& ol{list-style:none;display:grid;grid-template-columns:repeat(4,1fr);margin:16px 0 0;padding:0;gap:5px}
& li{border-top:3px solid var(--line);padding-top:7px;font-size:13px;color:var(--mute)}
& li:first-child{border-color:var(--ac2);color:var(--ac2);font-weight:600}
& li b{display:block;font:500 12px var(--font-num);margin-bottom:3px}
& aside{display:flex;align-items:center;justify-content:space-between;padding:0 13px 4px;gap:5px}
& aside button{color:var(--ac2)}
& aside small{font:500 12px var(--font-num);color:var(--mute)}
& footer{display:flex;padding:12px 18px 30px;gap:10px;border-top:1px solid var(--line);background:var(--card)}
& footer button{display:flex;justify-content:center;align-items:center;gap:9px;min-height:63px}
& footer button:first-child{border:1px solid var(--ac2);color:var(--ac2);flex:1}
& footer button:last-child{flex:1.8;background:var(--ac);color:var(--on-ac);font-size:16px}
}
</style>
<header>
<button aria-label="Schließen"><svg width="24" height="24" viewBox="0 0 24 24" stroke="var(--fg)" stroke-width="2" fill="none"><path d="M4 4L20 20M20 4L4 20"/></svg></button>
<b>Pflanze bestimmen</b>
<button>Fototipps</button>
</header>
<main>
<figure>
<svg viewBox="0 0 390 428" role="img" aria-label="Beispiel einer Kameravorschau mit großem Fensterblatt">
<path d="M0 0H390V428H0Z" fill="var(--line)"/>
<path d="M-20 330L390 8V-20H-20Z" fill="var(--bg)" opacity=".45"/>
<path d="M234 0L390 107V428H116Z" fill="var(--card)" opacity=".28"/>
<path d="M192 327Q84 359 35 422" fill="none" stroke="var(--fg)" stroke-width="11"/>
<path fill="var(--ac2)" fill-rule="evenodd" d="M187 338Q120 349 62 300L99 285L45 267L35 222L109 236L32 197L27 143L112 180L46 111Q71 41 156 66L190 104Q265 7 334 79L282 151L352 113L362 166L286 203L364 185L357 236L279 255L344 260L306 311L246 300L268 328Q231 363 187 338Z
M155 134Q122 92 119 122Q125 154 155 167Z
M229 120Q258 80 271 103Q259 134 225 153Z
M150 209Q101 166 107 199Q123 226 154 234Z
M240 193Q276 153 286 169Q290 184 236 217Z
M148 267Q111 244 114 260Q118 279 162 288Z
M231 249Q271 223 277 240Q267 260 225 268Z"/>
<path d="M187 338L190 104Q265 7 334 79L282 151L352 113L362 166L286 203L364 185L357 236L279 255L344 260L306 311L246 300L268 328Q231 363 187 338Z" fill="var(--fg)" opacity=".24"/>
<path d="M187 338L190 104M188 295L62 300M188 260L35 222M189 217L27 143M189 179L46 111M188 292L344 260M188 245L357 185M189 184L334 79" fill="none" stroke="var(--bg)" stroke-width="1.8" opacity=".8"/>
<path d="M22 83V24H81M309 24H368V83M368 345V404H309M81 404H22V345" fill="none" stroke="var(--fg)" stroke-width="6" opacity=".55"/>
<path d="M22 83V24H81M309 24H368V83M368 345V404H309M81 404H22V345" fill="none" stroke="var(--card)" stroke-width="3"/>
<path d="M180 213H210M195 198V228" stroke="var(--card)" stroke-width="1.5"/>
<path d="M143 35H247" stroke="var(--ac)" stroke-width="4"/>
</svg>
<figcaption>Das ganze Blatt im Bild behalten.</figcaption>
</figure>
<section>
<h1>Ein Foto reicht zum Start.</h1>
<p>Bei Unsicherheit fragen wir gezielt nach.</p>
<ol>
<li><b>01</b>Blatt</li>
<li><b>02</b>Blüte</li>
<li><b>03</b>Ganze Pflanze</li>
<li><b>04</b>Rinde / Frucht</li>
</ol>
</section>
<aside>
<button>Mehrere Fotos aufnehmen →</button>
<small>MAX. 4</small>
</aside>
</main>
<footer>
<button><svg width="23" height="23" viewBox="0 0 24 24" fill="none" stroke="var(--ac2)" stroke-width="1.7"><path d="M3 4H21V20H3ZM3 17L9 11L13 15L16 12L21 17"/><circle cx="16" cy="8" r="1.5"/></svg>Mediathek</button>
<button><svg width="28" height="28" viewBox="0 0 28 28" fill="none" stroke="var(--on-ac)" stroke-width="1.8"><path d="M2 9V2H9M19 2H26V9M26 19V26H19M9 26H2V19"/><circle cx="14" cy="14" r="6"/></svg>Foto &amp; bestimmen</button>
</footer>
</div>
```

### Bildschirm 2 Variante Y: Die vier Blickwinkel

Die Referenz kennt nur einen großen Sucher, während hier ein senkrechtes Aufnahmeprotokoll neben der Live-Vorschau bereits vorhandene und noch mögliche Blickwinkel unterscheidet.

```html
<div class="bf2y" lang="de">
<style>
@import url('https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@600;700&family=IBM+Plex+Mono:wght@500&family=IBM+Plex+Sans:wght@400;600&display=swap');
.bf2y{
--bg:#E2EDF8;--fg:#152E46;--mute:#445F78;--ac:#AA1945;--ac2:#3057AE;--card:#F3F7FD;--line:#98B2CC;--radius:3px;--font:'IBM Plex Sans',sans-serif;--font-head:'Barlow Condensed',sans-serif;--font-num:'IBM Plex Mono',monospace;--on-ac:#FFFFFF;
width:390px;height:844px;background:var(--bg);color:var(--fg);display:flex;flex-direction:column;overflow:hidden;font:15px/1.35 var(--font);
& *{box-sizing:border-box}
& :is(h1,h2,p,figure){margin:0}
& button{border:0;background:none;min-height:44px;min-width:44px;padding:8px;color:var(--fg);font:600 15px/1.25 var(--font);border-radius:var(--radius);cursor:pointer}
& header{display:flex;justify-content:space-between;align-items:center;padding:39px 13px 8px}
& header button:last-child{color:var(--ac2)}
& small{font:500 12px/1.4 var(--font-num);color:var(--mute)}
& main{flex:1;min-height:0;overflow:auto}
& h1{font:700 40px/1 var(--font-head);padding:9px 19px 18px}
& section{display:grid;grid-template-columns:102px 1fr;min-height:393px}
& ol{list-style:none;padding:0;margin:0;display:grid;grid-template-rows:repeat(4,1fr)}
& li{display:flex;border-top:1px solid var(--line)}
& li button{flex:1;font-size:13px;text-align:left;padding:8px 8px 8px 15px;color:var(--mute)}
& li svg{display:block;width:41px;height:35px;margin-bottom:3px}
& li small{display:block;font-size:12px}
& li:first-child button{color:var(--ac2)}
& li:nth-child(2){background:var(--fg)}
& li:nth-child(2) :is(button,small){color:var(--card)}
& li:last-child{border-bottom:1px solid var(--line)}
& figure{position:relative;background:var(--line);overflow:hidden;min-height:393px}
& figure>svg{width:100%;height:100%;position:absolute;inset:0}
& figcaption{position:absolute;bottom:15px;right:13px;left:13px;padding:10px;background:var(--card);font-size:13px}
& article{padding:17px 20px 0}
& h2{font:600 25px/1.1 var(--font-head);margin-bottom:6px}
& article p{color:var(--mute)}
& aside{display:flex;align-items:center;gap:10px;padding:15px 18px}
& aside button{flex:1;color:var(--ac2);border:1px solid var(--ac2);min-height:53px}
& aside button:last-child{flex:1.45;background:var(--ac2);color:var(--on-ac)}
& footer{background:var(--card);padding:12px 18px 29px;border-top:1px solid var(--line)}
& footer button{width:100%;display:flex;justify-content:space-between;align-items:center;gap:12px;background:var(--ac);color:var(--on-ac);padding:15px 18px;font-size:17px;min-height:59px}
}
</style>
<header><button>← Zurück</button><small>SERIE · 1 VON 4</small><button>Fototipps</button></header>
<main>
<h1>Zeig uns die Blüte.</h1>
<section>
<ol>
<li><button>
<svg viewBox="0 0 41 35"><path d="M7 30Q1 2 33 3Q38 30 7 30Z" fill="var(--ac2)"/><path d="M7 30L33 3L29 22Z" fill="var(--fg)" opacity=".45"/><path d="M3 34L33 3" stroke="var(--card)"/><path d="M25 26L30 31L40 20" fill="none" stroke="var(--ac)" stroke-width="3"/></svg>
Blatt<small>GESICHERT</small></button></li>
<li><button>
<svg viewBox="0 0 41 35" fill="none" stroke="var(--card)" stroke-width="1.6"><path d="M20 17Q5 18 6 8Q14 2 20 17Q17 1 25 2Q34 8 20 17Q37 6 38 18Q34 27 20 17Q31 31 22 33Q13 32 20 17Q6 32 3 24Q1 15 20 17Z"/></svg>
Blüte<small>JETZT</small></button></li>
<li><button>
<svg viewBox="0 0 41 35" fill="none" stroke="var(--mute)" stroke-width="1.6"><path d="M21 34V8M21 22Q7 22 5 11Q18 11 21 22ZM21 16Q23 3 35 4Q34 15 21 16ZM12 34H30"/></svg>
Ganze Pflanze<small>OPTIONAL</small></button></li>
<li><button>
<svg viewBox="0 0 41 35" fill="none" stroke="var(--mute)" stroke-width="1.6"><path d="M14 32Q1 15 15 9Q21 5 26 11Q40 7 35 24L28 32ZM22 10L24 2M23 6L33 3M12 15L16 24"/></svg>
Rinde / Frucht<small>OPTIONAL</small></button></li>
</ol>
<figure>
<svg viewBox="0 0 288 393" preserveAspectRatio="xMidYMid slice" role="img" aria-label="Beispiel einer Blüte in der Aufnahmevorschau">
<path d="M0 0H288V393H0Z" fill="var(--line)"/>
<path d="M0 300L288 35V393H0Z" fill="var(--bg)" opacity=".45"/>
<path d="M120 403Q150 265 144 161" fill="none" stroke="var(--fg)" stroke-width="8"/>
<path d="M134 309L42 276L17 220L102 237Z" fill="var(--ac2)"/>
<path d="M134 309L17 220L102 237Z" fill="var(--fg)" opacity=".4"/>
<path d="M144 172Q41 134 76 49Q152 33 144 172Z" fill="var(--card)"/>
<path d="M144 172Q154 20 210 42Q264 86 144 172Z" fill="var(--ac2)"/>
<path d="M144 172Q254 69 279 146Q270 213 144 172Z" fill="var(--card)"/>
<path d="M144 172Q282 193 227 259Q156 284 144 172Z" fill="var(--ac2)"/>
<path d="M144 172Q142 299 71 257Q28 192 144 172Z" fill="var(--card)"/>
<path d="M144 172Q7 233 14 150Q32 87 144 172Z" fill="var(--ac2)"/>
<path d="M144 172L76 49Q152 33 144 172M144 172L279 146Q270 213 144 172M144 172L71 257Q28 192 144 172" fill="var(--line)" opacity=".7"/>
<path d="M144 172L210 42M144 172L227 259M144 172L14 150" stroke="var(--bg)" stroke-width="1.5"/>
<path d="M116 157L144 139L173 157L168 190L136 202L113 181Z" fill="var(--ac)"/>
<path d="M144 139L168 190L113 181Z" fill="var(--fg)" opacity=".25"/>
<path d="M18 57V18H57M231 18H270V57M18 292V331H57M231 331H270V292" fill="none" stroke="var(--fg)" stroke-width="2"/>
</svg>
<figcaption>Seitliches Licht vermeiden. Die Blüte vollständig zeigen.</figcaption>
</figure>
</section>
<article><h2>Ein zweiter Blick hilft.</h2><p>Keine Blüte vorhanden? Überspringe sie oder nutze nur das erste Foto.</p></article>
<aside><button>Mediathek</button><button>Blüte aufnehmen</button></aside>
</main>
<footer><button>Mit 1 Foto bestimmen <svg width="25" height="24" viewBox="0 0 25 24" fill="none" stroke="var(--on-ac)" stroke-width="2"><path d="M2 12H22M14 4L22 12L14 20"/></svg></button></footer>
</div>
```

### Bildschirm 3 Variante X: Die Beweiszeichnung

Statt einer großen Fotofläche mit nachgeschobenen Pflegekacheln beginnt das Ergebnis mit einer dreigeteilten Giftzeile und verbindet den Namen unmittelbar mit einer nummerierten Merkmalszeichnung.

```html
<div class="bf3x" lang="de">
<style>
@import url('https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@600;700&family=IBM+Plex+Mono:wght@500&family=IBM+Plex+Sans:wght@400;600&display=swap');
.bf3x{
--bg:#E2EDF8;--fg:#152E46;--mute:#445F78;--ac:#AA1945;--ac2:#3057AE;--card:#F3F7FD;--line:#98B2CC;--radius:3px;--font:'IBM Plex Sans',sans-serif;--font-head:'Barlow Condensed',sans-serif;--font-num:'IBM Plex Mono',monospace;--on-ac:#FFFFFF;
width:390px;height:844px;background:var(--bg);color:var(--fg);font:15px/1.3 var(--font);display:flex;flex-direction:column;overflow:hidden;
& *{box-sizing:border-box}
& :is(p,h1,h2,figure,dl,dd){margin:0}
& button{background:none;color:var(--ac2);font:600 15px/1.2 var(--font);border:0;border-radius:var(--radius);min-height:44px;min-width:44px;padding:7px;cursor:pointer}
& header{padding:37px 13px 5px;display:flex;align-items:center;justify-content:space-between;gap:8px}
& small{font:500 12px/1.4 var(--font-num);color:var(--mute)}
& main{flex:1;min-height:0;overflow:auto}
& aside{background:var(--ac);color:var(--on-ac);padding:13px 20px}
& aside section{display:grid;grid-template-columns:1.15fr 1fr 1fr}
& aside section span{padding-left:12px;border-left:1px solid var(--on-ac);font-size:13px}
& aside section span:first-child{padding-left:0;border:0}
& aside b{display:block;font:700 24px/1.1 var(--font-head)}
& aside p{font-size:13px;margin-top:9px}
& aside small{display:block;color:var(--on-ac);margin-top:5px;font:400 12px/1.35 var(--font)}
& article{padding:17px 20px 20px}
& h1{font:700 46px/.98 var(--font-head)}
& h2{font:600 25px/1.05 var(--font-head)}
& article>p{margin-top:5px}
& address{font:italic 17px var(--font);margin-top:4px}
& summary{list-style:none;display:flex;justify-content:space-between;align-items:center;margin:14px 0 5px;border-top:1px solid var(--line);padding-top:11px;gap:8px}
& summary b{color:var(--ac2);font-size:15px}
& figure{display:grid;grid-template-columns:49% 1fr;align-items:center;margin:9px 0 11px;gap:8px}
& figure>svg{width:100%;height:auto}
& figcaption p{margin:9px 0;font-size:15px}
& figcaption b{font:500 13px var(--font-num);color:var(--ac);margin-right:5px}
& article>section{border-top:1px solid var(--fg);padding:13px 0 5px}
& article>section p{margin:9px 0}
& article>section p b{display:block;color:var(--ac2)}
& dl{display:grid;grid-template-columns:102px 1fr;margin-top:9px;gap:0}
& dt,& dd{padding:8px 0;border-top:1px solid var(--line)}
& dt{font-weight:600}
& footer{flex-shrink:0;display:flex;gap:10px;padding:11px 18px 27px;background:var(--card);border-top:1px solid var(--line)}
& footer button{min-height:52px;flex:1;border:1px solid var(--ac2)}
& footer button:last-child{flex:1.65;background:var(--ac);color:var(--on-ac);border-color:var(--ac)}
}
</style>
<header><button>← Aufnahme</button><small>BELEG 038</small><button>Teilen</button></header>
<main>
<aside>
<section>
<span>Mensch / Kind<b>Giftig</b></span>
<span>Hund<b>Giftig</b></span>
<span>Katze<b>Giftig</b></span>
</section>
<p>Bei Aufnahme: Giftnotruf bzw. Tierarzt kontaktieren.</p>
<small>Quellen: NC State Extension · ASPCA</small>
</aside>
<article>
<h1>Fensterblatt</h1>
<address>Monstera deliciosa</address>
<summary>
<h2>Erkannt an</h2>
<b><svg width="43" height="15" viewBox="0 0 43 15" aria-hidden="true"><path d="M0 14L6 9H12V14ZM15 14L21 5H27V14ZM30 14L36 1H42V14Z" fill="var(--ac2)"/></svg> Sicherheit: hoch</b>
</summary>
<figure>
<svg viewBox="0 0 175 157" role="img" aria-label="Zwei markierte Erkennungsmerkmale am Fensterblatt">
<path d="M74 133L40 156" stroke="var(--fg)" stroke-width="3"/>
<path fill="var(--ac2)" fill-rule="evenodd" d="M74 133Q38 144 18 117L40 112L9 99L7 78L42 89L4 64L9 44L45 69L18 29Q45 3 74 32Q112 2 139 27L111 63L149 37L154 58L119 83L157 69L154 94L117 105L147 110L126 132L96 121L102 134Z
M56 49Q39 32 37 46Q43 60 57 65Z
M92 46Q111 27 115 41Q109 54 92 62Z
M55 81Q30 63 34 79Q45 90 56 94Z
M92 78Q111 60 118 68Q119 80 92 91Z"/>
<path d="M74 133L74 32M74 116L18 117M74 106L7 78M74 96L9 44M74 120L147 110M74 101L154 58M74 79L139 27" stroke="var(--bg)" fill="none" stroke-width="1.1"/>
<path d="M74 133L74 32Q112 2 139 27L111 63L149 37L154 58L119 83L157 69L154 94L117 105L147 110L126 132L96 121L102 134Z" fill="var(--fg)" opacity=".15"/>
<path d="M160 16H125L101 45M94 42L101 45L101 37M160 143H143L124 106M123 114L124 106L132 110" stroke="var(--ac)" stroke-width="1.8" fill="none"/>
<g fill="var(--ac)" style="font:500 13px var(--font-num)"><text x="151" y="12">01</text><text x="151" y="139">02</text></g>
</svg>
<figcaption>
<p><b>01</b>Geschlossene Löcher innerhalb der Blattfläche.</p>
<p><b>02</b>Tiefe Einschnitte bis zum Blattrand.</p>
</figcaption>
</figure>
<section>
<h2>Nicht verwechseln mit</h2>
<p><b>Monstera adansonii</b>Meist Löcher, aber ein geschlossener Blattrand.</p>
<p><b>Rhaphidophora tetrasperma</b>Meist Einschnitte, aber keine Innenlöcher.</p>
</section>
<section>
<h2>Pflege in Kürze</h2>
<dl>
<dt>Wasser</dt><dd>Obere Erdschicht antrocknen lassen.</dd>
<dt>Licht</dt><dd>Hell, ohne pralle Mittagssonne.</dd>
<dt>Boden</dt><dd>Locker und durchlässig.</dd>
<dt>Temperatur</dt><dd>Etwa 18–27 °C.</dd>
<dt>Düngen</dt><dd>In der Wachstumszeit sparsam.</dd>
</dl>
</section>
</article>
</main>
<footer><button>Etikett teilen</button><button>+ Im Garten speichern</button></footer>
</div>
```

### Bildschirm 3 Variante Y: Die offene Bestimmung

Wo die Referenz sofort einen endgültigen Namen mit Pflegeplan präsentiert, macht diese Variante die verbleibende Unsicherheit zum Hauptelement und bietet direkt den nächsten hilfreichen Blickwinkel an.

```html
<div class="bf3y" lang="de">
<style>
@import url('https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@600;700&family=IBM+Plex+Mono:wght@500&family=IBM+Plex+Sans:wght@400;600&display=swap');
.bf3y{
--bg:#E2EDF8;--fg:#152E46;--mute:#445F78;--ac:#AA1945;--ac2:#3057AE;--card:#F3F7FD;--line:#98B2CC;--radius:3px;--font:'IBM Plex Sans',sans-serif;--font-head:'Barlow Condensed',sans-serif;--font-num:'IBM Plex Mono',monospace;--on-ac:#FFFFFF;
width:390px;height:844px;display:flex;flex-direction:column;overflow:hidden;background:var(--bg);color:var(--fg);font:15px/1.32 var(--font);
& *{box-sizing:border-box}
& :is(h1,h2,p,figure,dl,dd){margin:0}
& button{min-height:44px;min-width:44px;background:none;border:0;border-radius:var(--radius);font:600 15px/1.25 var(--font);color:var(--ac2);padding:8px;cursor:pointer}
& header{display:flex;align-items:center;justify-content:space-between;padding:37px 13px 6px;gap:7px}
& small{font:500 12px/1.4 var(--font-num);color:var(--mute)}
& main{flex:1;min-height:0;overflow:auto}
& aside{margin:0 20px;border-top:4px solid var(--ac);border-bottom:1px solid var(--ac);padding:10px 0 11px}
& aside strong{font:700 23px var(--font-head);color:var(--ac)}
& aside section{display:flex;justify-content:space-between;gap:5px;margin:5px 0;font-weight:600;color:var(--ac);flex-wrap:wrap}
& aside p{font-size:13px}
& aside small{font:400 12px var(--font);display:block;margin-top:6px}
& article{padding:17px 20px 9px}
& h1{font:700 43px/.97 var(--font-head);margin:5px 0}
& h2{font:600 25px/1.05 var(--font-head)}
& article>small{color:var(--ac2)}
& article>p{margin:8px 0}
& figure{display:grid;grid-template-columns:47% 1fr;align-items:center;background:var(--fg);color:var(--card);padding:13px 20px;gap:12px}
& figure svg{width:100%}
& figcaption p{margin-top:9px}
& figcaption b{color:var(--card);font:500 13px var(--font-num)}
& section.bf3y-next{margin:12px 20px 16px}
& section.bf3y-next button{width:100%;margin-top:10px;background:var(--ac);color:var(--on-ac);min-height:52px}
& section.bf3y-next p{margin-top:6px}
& details{border-top:1px solid var(--line);margin:0 20px}
& summary{cursor:pointer;min-height:48px;padding:11px 0;font:600 22px var(--font-head)}
& details p{margin:0 0 12px}
& dl{display:grid;grid-template-columns:105px 1fr}
& dt,& dd{border-top:1px solid var(--line);padding:8px 0}
& dt{font-weight:600}
& footer{display:flex;gap:8px;justify-content:space-between;background:var(--card);border-top:1px solid var(--line);padding:9px 13px 25px}
}
</style>
<header><button>← Aufnahme</button><small>1 FOTO</small><button>Teilen</button></header>
<main>
<aside>
<strong>Vorsicht · möglicherweise giftig</strong>
<section><span>! Mensch / Kind</span><span>! Hund</span><span>! Katze</span></section>
<p>Art noch nicht bestätigt. Nach Aufnahme Giftnotruf oder Tierarzt kontaktieren.</p>
<small>Zum vermuteten Fensterblatt: NC State Extension · ASPCA</small>
</aside>
<article>
<small>BESTIMMUNG · MITTLERE SICHERHEIT</small>
<h1>Wahrscheinlich ein Fensterblatt.</h1>
<i>Monstera deliciosa</i>
<p>Die Blattform passt. Der Blattansatz ist auf dem Foto nicht zu sehen.</p>
</article>
<figure>
<svg viewBox="0 0 160 142" role="img" aria-label="Zwei erkennbare Merkmale und der fehlende Blattansatz">
<path fill="var(--ac2)" fill-rule="evenodd" d="M73 126L40 116L15 95L44 94L5 71L11 45L44 64L22 18Q45 0 73 25Q105 2 133 20L114 56L148 32L151 66L116 85L149 78L139 105L105 107L89 126Z
M55 44Q35 27 36 42Q42 55 56 58ZM91 45Q105 22 116 32Q107 50 91 56ZM53 77Q27 61 32 74Q43 85 58 88Z"/>
<path d="M73 126L73 25M73 105L15 95M73 85L11 45M73 104L139 105M73 82L148 32" fill="none" stroke="var(--card)" stroke-width="1.2"/>
<path d="M73 126L67 142" fill="none" stroke="var(--line)" stroke-dasharray="3 3" stroke-width="4"/>
<path d="M11 10L27 10L43 41M36 37L43 41L45 33M146 123L132 123L115 87M113 94L115 87L122 91" fill="none" stroke="var(--card)" stroke-width="1.5"/>
<g fill="var(--card)" style="font:500 12px var(--font-num)"><text x="0" y="10">01</text><text x="139" y="137">02</text></g>
</svg>
<figcaption><h2>Was passt?</h2><p><b>01</b> Innenlöcher im Blatt.</p><p><b>02</b> Einschnitte am äußeren Rand.</p></figcaption>
</figure>
<section class="bf3y-next">
<h2>Für mehr Sicherheit</h2>
<p>Fotografiere den Übergang zwischen Blattstiel und Blatt von unten.</p>
<button>Blattunterseite aufnehmen →</button>
</section>
<details open>
<summary>Zwei mögliche Doppelgänger</summary>
<p><b>Monstera adansonii</b><br>Der äußere Blattrand bleibt meist geschlossen.</p>
<p><b>Rhaphidophora tetrasperma</b><br>Die typischen Innenlöcher fehlen meist.</p>
</details>
<details open>
<summary>Pflege, falls bestätigt</summary>
<dl>
<dt>Wasser</dt><dd>Oberfläche antrocknen lassen.</dd>
<dt>Licht</dt><dd>Hell und indirekt.</dd>
<dt>Boden</dt><dd>Locker, durchlässig.</dd>
<dt>Temperatur</dt><dd>Etwa 18–27 °C.</dd>
<dt>Düngen</dt><dd>In der Wachstumszeit sparsam.</dd>
</dl>
</details>
</main>
<footer><button>Als offenen Fund merken</button><button>Etikett teilen</button></footer>
</div>
```

### Bildschirm 4 Variante X: Blick unter die Erde

Statt Krankheitsname, Prozentbalken und Maßnahmenliste zeigt der Doktor zunächst eine einzige überprüfbare Handlung am gezeichneten Topfquerschnitt und ordnet danach drei mögliche Ursachen ein.

```html
<div class="bf4x" lang="de">
<style>
@import url('https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@600;700&family=IBM+Plex+Mono:wght@500&family=IBM+Plex+Sans:wght@400;600&display=swap');
.bf4x{
--bg:#E2EDF8;--fg:#152E46;--mute:#445F78;--ac:#AA1945;--ac2:#3057AE;--card:#F3F7FD;--line:#98B2CC;--radius:3px;--font:'IBM Plex Sans',sans-serif;--font-head:'Barlow Condensed',sans-serif;--font-num:'IBM Plex Mono',monospace;--on-ac:#FFFFFF;
width:390px;height:844px;display:flex;flex-direction:column;overflow:hidden;background:var(--bg);color:var(--fg);font:15px/1.3 var(--font);
& *{box-sizing:border-box}
& :is(h1,h2,p,figure,ol){margin:0}
& button{min-height:44px;min-width:44px;background:none;border:0;color:var(--ac2);font:600 15px/1.2 var(--font);padding:8px;border-radius:var(--radius);cursor:pointer}
& main{flex:1;min-height:0;overflow:auto;padding:38px 20px 20px}
& header{display:flex;align-items:center;justify-content:space-between;border-bottom:1px solid var(--fg);padding-bottom:5px}
& header b{font:700 26px var(--font-head)}
& small{font:500 12px/1.4 var(--font-num);color:var(--mute)}
& article{padding:13px 0 10px}
& h1{font:700 40px/1 var(--font-head);margin:6px 0}
& h2{font:600 25px/1.1 var(--font-head)}
& figure{display:grid;grid-template-columns:44% 1fr;align-items:center;gap:12px;background:var(--fg);margin:1px -20px 15px;padding:11px 20px 14px;color:var(--card)}
& figure svg{width:100%}
& figure small{color:var(--line)}
& figcaption h2{font-size:28px;margin:5px 0 8px}
& figcaption p{font-size:15px}
& ol{padding:0;list-style:none;margin-top:8px}
& li{display:grid;grid-template-columns:29px 1fr;gap:7px;padding:10px 0;border-top:1px solid var(--line)}
& li>strong{font:600 25px/1 var(--font-head);color:var(--ac2)}
& li b{font-size:16px}
& li small{font:600 12px var(--font);color:var(--ac2);display:inline-block;margin-left:5px}
& li p{margin-top:4px;color:var(--mute)}
& aside{border-top:2px solid var(--ac2);padding-top:11px;display:flex;align-items:center;gap:12px;justify-content:space-between;margin-top:6px}
& aside b{display:block;font-size:16px}
& aside button{background:var(--ac);color:var(--on-ac);padding:12px 15px}
& nav{display:grid;grid-template-columns:1fr 1fr 1.25fr 1fr 1fr;background:var(--card);border-top:1px solid var(--line);padding:8px 7px 25px}
& nav button{font:600 12px/1.2 var(--font);color:var(--mute);padding:7px 1px;overflow-wrap:anywhere}
& nav svg{display:block;width:23px;height:23px;margin:0 auto 5px;fill:none;stroke:var(--mute);stroke-width:1.7}
& nav [aria-current]{color:var(--ac2)}
& nav [aria-current] svg{stroke:var(--ac2)}
& nav button:nth-child(3){background:var(--ac);color:var(--on-ac)}
& nav button:nth-child(3) svg{stroke:var(--on-ac)}
}
</style>
<main>
<header><b>Pflanzen-Doktor</b><button>Neuer Fall +</button></header>
<article>
<small>FALL 006 · BASILIKUM · 3 FOTOS</small>
<h1>Die Blätter hängen.</h1>
<p>Das kann an zu wenig oder zu viel Wasser liegen.</p>
</article>
<figure>
<svg viewBox="0 0 154 177" role="img" aria-label="Topfquerschnitt mit markierter Prüftiefe von zwei Zentimetern">
<path d="M74 74L72 24M72 45L32 26M73 38L113 19" fill="none" stroke="var(--line)" stroke-width="3"/>
<path d="M72 46L25 45L8 17L36 11L59 22Z" fill="var(--ac2)"/>
<path d="M72 46L8 17L36 11L59 22Z" fill="var(--line)"/>
<path d="M73 38L85 11L117 2L136 16L109 37Z" fill="var(--ac2)"/>
<path d="M73 38L117 2L136 16L109 37Z" fill="var(--line)"/>
<path d="M24 67H119L108 160H36Z" fill="var(--bg)"/>
<path d="M34 79H110L101 149H43Z" fill="var(--ac2)"/>
<path d="M34 79H110L108 99H37Z" fill="var(--line)"/>
<path d="M74 79L68 109L53 130M68 109L83 122L87 145M73 94L91 110L97 122M68 109L54 103" stroke="var(--card)" stroke-width="1.8" fill="none"/>
<path d="M19 65H124V78H19Z" fill="var(--card)"/>
<path d="M124 79H141M124 99H141M136 79V99" fill="none" stroke="var(--card)" stroke-width="1.3"/>
<path d="M1 90H29M22 84L29 90L22 96" stroke="var(--card)" stroke-width="2" fill="none"/>
<path d="M27 167H117" stroke="var(--line)" stroke-width="2"/>
<text x="112" y="116" fill="var(--card)" style="font:500 12px var(--font-num)">2 cm</text>
</svg>
<figcaption>
<small>JETZT NUR DAS</small>
<h2>Erde mit dem Finger prüfen.</h2>
<p>Fühl etwa zwei Zentimeter tief. Noch nicht auf Verdacht gießen.</p>
</figcaption>
</figure>
<h2>Was dahinterstecken könnte</h2>
<ol>
<li><strong>A</strong><span><b>Wassermangel</b><small>NAHELIEGEND</small><p>Erde trocken und Topf auffällig leicht?</p></span></li>
<li><strong>B</strong><span><b>Staunässe</b><small>MÖGLICH</small><p>Ist der Ballen nass oder steht Wasser im Übertopf?</p></span></li>
<li><strong>C</strong><span><b>Hitzestress</b><small>WENIGER NAHELIEGEND</small><p>Hängen die Blätter vor allem in der Mittagssonne?</p></span></li>
</ol>
<aside>
<span><small>NACHKONTROLLE · 16.12.</small><b>Morgen erneut fotografieren</b></span>
<button>Erinnern</button>
</aside>
</main>
<nav aria-label="Hauptmenü">
<button><svg viewBox="0 0 24 24"><path d="M3 11L12 3L21 11V21H14V14H10V21H3ZM12 3V8"/></svg>Start</button>
<button aria-current="page"><svg viewBox="0 0 24 24"><path d="M5 20L16 9M6 19Q1 6 20 3Q22 20 6 19M10 15V9M13 12H18"/></svg>Doktor</button>
<button><svg viewBox="0 0 24 24"><path d="M2 7H7L9 4H15L17 7H22V20H2Z"/><circle cx="12" cy="13" r="4"/></svg>Bestimmen</button>
<button><svg viewBox="0 0 24 24"><path d="M4 11H20L18 21H6ZM12 11V5L7 2M12 8L18 3M3 11H21"/></svg>Garten</button>
<button><svg viewBox="0 0 24 24"><path d="M4 21V17L9 13H15L20 17V21ZM8 6L12 2L16 6V9L12 12L8 9Z"/></svg>Profil</button>
</nav>
</div>
```

### Bildschirm 4 Variante Y: Die Prüfstrecke

Anstelle einer endgültig wirkenden Diagnose mit Fortschrittsbalken organisiert diese Variante den Fall als zeitliche Folge aus Beobachtung, überprüfbarer Vermutung und späterem Vergleichsfoto.

```html
<div class="bf4y" lang="de">
<style>
@import url('https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@600;700&family=IBM+Plex+Mono:wght@500&family=IBM+Plex+Sans:wght@400;600&display=swap');
.bf4y{
--bg:#E2EDF8;--fg:#152E46;--mute:#445F78;--ac:#AA1945;--ac2:#3057AE;--card:#F3F7FD;--line:#98B2CC;--radius:3px;--font:'IBM Plex Sans',sans-serif;--font-head:'Barlow Condensed',sans-serif;--font-num:'IBM Plex Mono',monospace;--on-ac:#FFFFFF;
width:390px;height:844px;display:flex;flex-direction:column;overflow:hidden;background:var(--bg);color:var(--fg);font:15px/1.32 var(--font);
& *{box-sizing:border-box}
& :is(h1,h2,p,figure,dl,dd){margin:0}
& button{min-height:44px;min-width:44px;background:none;border:0;color:var(--ac2);font:600 15px/1.2 var(--font);padding:8px;border-radius:var(--radius);cursor:pointer}
& small{font:500 12px/1.4 var(--font-num);color:var(--mute)}
& main{flex:1;min-height:0;overflow:auto;padding:37px 20px 20px}
& header{display:flex;align-items:center;justify-content:space-between}
& header b{font:700 25px var(--font-head)}
& figure{display:grid;grid-template-columns:1.3fr 1fr;align-items:center;padding:13px 0 8px;border-top:1px solid var(--fg);gap:8px}
& figure svg{width:100%}
& h1{font:700 38px/1 var(--font-head);margin:5px 0 8px}
& h2{font:600 25px/1.1 var(--font-head)}
& article{display:grid;grid-template-columns:49px 1fr;gap:12px;margin-top:9px}
& article>aside{display:flex;flex-direction:column;align-items:center;gap:6px}
& article>aside b{font:500 13px var(--font-num);color:var(--ac)}
& article>aside i{width:2px;flex:1;min-height:30px;background:var(--line)}
& article>aside svg{width:19px;height:19px}
& section{padding-bottom:13px}
& section p{margin-top:6px}
& section>button{background:var(--ac);color:var(--on-ac);padding:12px 19px;margin-top:10px}
& dl{margin-top:9px}
& dt{border-top:1px solid var(--line);padding:8px 0 0;font-weight:600}
& dt em{font:600 12px var(--font);color:var(--ac2);margin-left:6px}
& dd{margin:3px 0 9px;color:var(--mute)}
& footer{margin-top:4px;border-top:1px solid var(--fg);padding-top:12px;display:flex;gap:9px;align-items:center}
& footer button{border:1px solid var(--ac2)}
& nav{display:grid;grid-template-columns:1fr 1fr 1.25fr 1fr 1fr;background:var(--card);border-top:1px solid var(--line);padding:8px 7px 25px}
& nav button{font:600 12px/1.2 var(--font);color:var(--mute);padding:7px 1px;overflow-wrap:anywhere}
& nav svg{display:block;width:23px;height:23px;margin:0 auto 5px;fill:none;stroke:var(--mute);stroke-width:1.7}
& nav [aria-current]{color:var(--ac2)}
& nav [aria-current] svg{stroke:var(--ac2)}
& nav button:nth-child(3){background:var(--ac);color:var(--on-ac)}
& nav button:nth-child(3) svg{stroke:var(--on-ac)}
}
</style>
<main>
<header><b>Doktor / Verlauf</b><button>Neuer Fall +</button></header>
<figure>
<figcaption>
<small>FENSTERBLATT · 4 FOTOS</small>
<h1>Braune Blattspitzen</h1>
<p>Der Schaden sitzt vor allem an den Rändern.</p>
</figcaption>
<svg viewBox="0 0 150 170" role="img" aria-label="Blattzeichnung mit markierten geschädigten Spitzen">
<path d="M21 168L68 116" stroke="var(--fg)" stroke-width="3"/>
<path d="M67 125L16 111L9 91L39 98L4 67L16 42L42 67L26 20L64 9L78 36L111 5L135 32L108 62L143 45L147 77L104 98L142 94L119 126L81 138Z" fill="var(--ac2)"/>
<path d="M67 125L78 36L111 5L135 32L108 62L143 45L147 77L104 98L142 94L119 126L81 138Z" fill="var(--fg)" opacity=".42"/>
<path d="M67 125L78 36M68 115L4 67M70 99L26 20M69 112L147 77M70 90L135 32M67 125L119 126" fill="none" stroke="var(--bg)" stroke-width="1.2"/>
<path d="M4 67L16 42L21 51L15 64L20 81ZM111 5L127 23L112 21L98 27ZM142 94L119 126L111 118L121 100Z" fill="var(--ac)"/>
<path d="M7 40L5 24H19M109 1H138V17M140 110V135H118" fill="none" stroke="var(--ac)" stroke-width="1.6"/>
</svg>
</figure>
<article>
<aside><b>15.12.</b><svg viewBox="0 0 19 19"><path d="M9 1L18 9L9 18L1 9Z" fill="var(--ac)"/></svg><i></i></aside>
<section>
<h2>Heute prüfen</h2>
<p>Kontrolliere, ob der Topfballen innen noch feucht ist.</p>
<button>Prüfung festhalten</button>
</section>
</article>
<article>
<aside><svg viewBox="0 0 19 19"><path d="M9 1L18 9L9 18L1 9Z" fill="none" stroke="var(--ac2)" stroke-width="2"/></svg><i></i></aside>
<section>
<h2>Drei mögliche Gründe</h2>
<dl>
<dt>A · Unregelmäßiges Gießen<em>eher passend</em></dt>
<dd>Trocknet der Ballen wiederholt ganz aus?</dd>
<dt>B · Trockene Raumluft<em>möglich</em></dt>
<dd>Steht die Pflanze direkt an der Heizung?</dd>
<dt>C · Salzansammlung<em>möglich</em></dt>
<dd>Sind helle Ablagerungen auf der Erde sichtbar?</dd>
</dl>
</section>
</article>
<article>
<aside><b>22.12.</b><svg viewBox="0 0 19 19"><path d="M9 1L18 9L9 18L1 9Z" fill="none" stroke="var(--mute)" stroke-dasharray="3 2" stroke-width="2"/></svg></aside>
<section>
<h2>Wächst der Schaden?</h2>
<p>Dasselbe Blatt aus demselben Winkel fotografieren.</p>
<footer><button>Foto vormerken</button><small>IN 7 TAGEN</small></footer>
</section>
</article>
</main>
<nav aria-label="Hauptmenü">
<button><svg viewBox="0 0 24 24"><path d="M3 11L12 3L21 11V21H14V14H10V21H3ZM12 3V8"/></svg>Start</button>
<button aria-current="page"><svg viewBox="0 0 24 24"><path d="M5 20L16 9M6 19Q1 6 20 3Q22 20 6 19M10 15V9M13 12H18"/></svg>Doktor</button>
<button><svg viewBox="0 0 24 24"><path d="M2 7H7L9 4H15L17 7H22V20H2Z"/><circle cx="12" cy="13" r="4"/></svg>Bestimmen</button>
<button><svg viewBox="0 0 24 24"><path d="M4 11H20L18 21H6ZM12 11V5L7 2M12 8L18 3M3 11H21"/></svg>Garten</button>
<button><svg viewBox="0 0 24 24"><path d="M4 21V17L9 13H15L20 17V21ZM8 6L12 2L16 6V9L12 12L8 9Z"/></svg>Profil</button>
</nav>
</div>
```

### Bildschirm 5 Variante X: Das Gießpartitur-System

Statt eines Rasters gleich großer Pflanzenkarten bringt eine gemeinsame Wochenpartitur alle Pflanzen, ihre Prüftage und die unmittelbar fällige Handlung in einen vergleichbaren Zusammenhang.

```html
<div class="bf5x" lang="de">
<style>
@import url('https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@600;700&family=IBM+Plex+Mono:wght@500&family=IBM+Plex+Sans:wght@400;600&display=swap');
.bf5x{
--bg:#E2EDF8;--fg:#152E46;--mute:#445F78;--ac:#AA1945;--ac2:#3057AE;--card:#F3F7FD;--line:#98B2CC;--radius:3px;--font:'IBM Plex Sans',sans-serif;--font-head:'Barlow Condensed',sans-serif;--font-num:'IBM Plex Mono',monospace;--on-ac:#FFFFFF;
width:390px;height:844px;display:flex;flex-direction:column;overflow:hidden;background:var(--bg);color:var(--fg);font:15px/1.32 var(--font);
& *{box-sizing:border-box}
& :is(h1,h2,p,figure){margin:0}
& button{min-height:44px;min-width:44px;border:0;background:none;color:var(--ac2);font:600 15px/1.2 var(--font);padding:8px;border-radius:var(--radius);cursor:pointer}
& small{font:500 12px/1.35 var(--font-num);color:var(--mute)}
& main{flex:1;min-height:0;overflow:auto;padding:42px 20px 21px}
& header,& aside,& footer{display:flex;align-items:center;justify-content:space-between;gap:9px}
& h1{font:700 43px/1 var(--font-head)}
& h2{font:600 25px/1.1 var(--font-head)}
& header button{border:1px solid var(--ac2)}
& menu{padding:0;margin:13px 0 15px;display:flex;gap:14px;border-bottom:1px solid var(--line)}
& menu button{padding:6px 0;color:var(--mute)}
& menu button:first-child{border-bottom:3px solid var(--ac2);color:var(--ac2)}
& figure{margin-top:12px}
& table{width:100%;border-collapse:collapse;table-layout:fixed}
& th,& td{height:46px;border-bottom:1px solid var(--line);text-align:center;padding:0}
& th{font:500 12px var(--font-num);color:var(--mute);height:38px}
& :is(th,td):first-child{width:119px;text-align:left;overflow-wrap:anywhere}
& td:first-child{font-size:15px;font-weight:600}
& td button{padding:0;color:var(--fg);text-align:left;font-size:15px;width:100%}
& :is(th,td):nth-child(2){background:var(--card)}
& th:nth-child(2){color:var(--ac)}
& td svg{width:23px;height:28px}
& figcaption{font-size:12px;color:var(--mute);padding:10px 0}
& figcaption b{color:var(--ac2)}
& article{border-left:4px solid var(--ac);padding:4px 0 4px 13px;margin:11px 0 16px}
& article p{margin:6px 0 9px}
& article button{margin-right:7px;padding:10px 13px}
& article button:first-of-type{background:var(--ac);color:var(--on-ac)}
& section{border-top:1px solid var(--fg);padding-top:9px}
& section button{padding-left:0}
& footer{border-top:1px solid var(--line);padding:5px 0}
& footer button{padding-left:0}
& nav{display:grid;grid-template-columns:1fr 1fr 1.25fr 1fr 1fr;background:var(--card);border-top:1px solid var(--line);padding:8px 7px 25px}
& nav button{font:600 12px/1.2 var(--font);color:var(--mute);padding:7px 1px;overflow-wrap:anywhere}
& nav svg{display:block;width:23px;height:23px;margin:0 auto 5px;fill:none;stroke:var(--mute);stroke-width:1.7}
& nav [aria-current]{color:var(--ac2)}
& nav [aria-current] svg{stroke:var(--ac2)}
& nav button:nth-child(3){background:var(--ac);color:var(--on-ac)}
& nav button:nth-child(3) svg{stroke:var(--on-ac)}
}
</style>
<main>
<header><h1>Mein Garten</h1><button>+ Pflanze</button></header>
<menu><button>Gießplan</button><button>Pflanzen · 4</button><button>Herbar · 38</button></menu>
<aside><h2>15.–21. Dezember</h2><small>PRÜFTAGE</small></aside>
<figure>
<table aria-label="Gießplan der nächsten sieben Tage">
<thead><tr><th>PFLANZE</th><th>Di<br>15</th><th>Mi<br>16</th><th>Do<br>17</th><th>Fr<br>18</th><th>Sa<br>19</th><th>So<br>20</th><th>Mo<br>21</th></tr></thead>
<tbody>
<tr>
<td><button>Basilikum</button></td>
<td><svg viewBox="0 0 23 28"><path d="M12 1L21 18L17 25H6L2 18Z" fill="var(--ac)"/><path d="M12 1V25L2 18Z" fill="var(--card)" opacity=".35"/></svg></td>
<td></td><td></td>
<td><svg viewBox="0 0 23 28"><path d="M12 1L21 18L17 25H6L2 18Z" fill="var(--ac2)"/><path d="M12 1V25L2 18Z" fill="var(--card)" opacity=".35"/></svg></td>
<td></td><td></td>
<td><svg viewBox="0 0 23 28"><path d="M12 1L21 18L17 25H6L2 18Z" fill="var(--ac2)"/></svg></td>
</tr>
<tr>
<td><button>Fensterblatt</button></td><td></td><td></td><td></td>
<td><svg viewBox="0 0 23 28"><path d="M12 1L21 18L17 25H6L2 18Z" fill="var(--ac2)"/><path d="M12 1V25L2 18Z" fill="var(--card)" opacity=".35"/></svg></td>
<td></td><td></td><td></td>
</tr>
<tr>
<td><button>Zitronenbaum</button></td><td></td><td></td><td></td><td></td><td></td>
<td><svg viewBox="0 0 23 28"><path d="M12 1L21 18L17 25H6L2 18Z" fill="var(--ac2)"/></svg></td><td></td>
</tr>
<tr>
<td><button>Orchidee</button></td><td></td><td></td><td></td><td></td><td></td>
<td><svg viewBox="0 0 23 28"><path d="M12 1L21 18L17 25H6L2 18Z" fill="var(--ac2)"/></svg></td><td></td>
</tr>
</tbody>
</table>
<figcaption><b>Tropfen = Erde prüfen.</b> Nicht automatisch gießen.</figcaption>
</figure>
<article>
<small>HEUTE · KÜCHENFENSTER</small>
<h2>Basilikum</h2>
<p>Ist die obere Erdschicht trocken?</p>
<button>Gegossen</button><button>Noch feucht</button>
</article>
<section>
<aside><button>Gieß- und Düngezeiten →</button><button>Verlauf</button></aside>
<footer><button>Für meine Katze giftig</button><small>FILTER</small></footer>
<footer><button>Licht am Standort messen →</button>
<svg width="58" height="25" viewBox="0 0 58 25" fill="none" stroke="var(--ac2)" stroke-width="1.5"><path d="M2 23H56M6 23V16M16 23V11M26 23V14M36 23V7M46 23V3M56 23V9M3 14L16 7L26 10L46 1"/></svg></footer>
</section>
</main>
<nav aria-label="Hauptmenü">
<button><svg viewBox="0 0 24 24"><path d="M3 11L12 3L21 11V21H14V14H10V21H3ZM12 3V8"/></svg>Start</button>
<button><svg viewBox="0 0 24 24"><path d="M5 20L16 9M6 19Q1 6 20 3Q22 20 6 19M10 15V9M13 12H18"/></svg>Doktor</button>
<button><svg viewBox="0 0 24 24"><path d="M2 7H7L9 4H15L17 7H22V20H2Z"/><circle cx="12" cy="13" r="4"/></svg>Bestimmen</button>
<button aria-current="page"><svg viewBox="0 0 24 24"><path d="M4 11H20L18 21H6ZM12 11V5L7 2M12 8L18 3M3 11H21"/></svg>Garten</button>
<button><svg viewBox="0 0 24 24"><path d="M4 21V17L9 13H15L20 17V21ZM8 6L12 2L16 6V9L12 12L8 9Z"/></svg>Profil</button>
</nav>
</div>
```

### Bildschirm 5 Variante Y: Das Fundverzeichnis

Anders als die Fotokacheln der Referenz trennt diese Variante die aktiv gepflegten Pflanzen von einem chronologischen, nummerierten Fundverzeichnis mit individuell gezeichneten Blattsilhouetten.

```html
<div class="bf5y" lang="de">
<style>
@import url('https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@600;700&family=IBM+Plex+Mono:wght@500&family=IBM+Plex+Sans:wght@400;600&display=swap');
.bf5y{
--bg:#E2EDF8;--fg:#152E46;--mute:#445F78;--ac:#AA1945;--ac2:#3057AE;--card:#F3F7FD;--line:#98B2CC;--radius:3px;--font:'IBM Plex Sans',sans-serif;--font-head:'Barlow Condensed',sans-serif;--font-num:'IBM Plex Mono',monospace;--on-ac:#FFFFFF;
width:390px;height:844px;display:flex;flex-direction:column;overflow:hidden;background:var(--bg);color:var(--fg);font:15px/1.3 var(--font);
& *{box-sizing:border-box}
& :is(h1,h2,p,figure,ol){margin:0}
& button{min-height:44px;min-width:44px;border:0;background:none;color:var(--ac2);font:600 15px/1.2 var(--font);padding:8px;border-radius:var(--radius);cursor:pointer}
& small{font:500 12px/1.3 var(--font-num);color:var(--mute)}
& main{flex:1;min-height:0;overflow:auto}
& header{padding:41px 20px 12px;display:flex;align-items:center;justify-content:space-between;gap:9px}
& header b{font:700 29px var(--font-head)}
& header button{padding-right:0}
& aside{background:var(--fg);color:var(--card);padding:15px 20px}
& aside section{display:flex;justify-content:space-between;align-items:center;gap:10px}
& aside small{color:var(--line)}
& aside strong{font:600 25px var(--font-head);display:block;margin-top:2px}
& aside button{color:var(--card);border:1px solid var(--line);padding:10px 13px}
& aside ol{display:grid;grid-template-columns:repeat(7,1fr);list-style:none;padding:0;gap:4px;margin-top:16px}
& aside li{font:500 12px var(--font-num);border-bottom:3px solid var(--line);padding-bottom:6px;text-align:center}
& aside li:first-child,& aside li:nth-child(4),& aside li:nth-child(6){border-color:var(--card)}
& aside li:first-child{background:var(--ac);padding-top:3px}
& aside p{font-size:13px;margin-top:9px}
& menu{display:flex;justify-content:space-between;gap:9px;padding:0;margin:9px 20px 0;border-bottom:1px solid var(--line)}
& menu button{padding:6px 0;color:var(--mute)}
& menu button:last-child{border-bottom:3px solid var(--ac2);color:var(--ac2)}
& article{padding:15px 20px}
& h1{font:700 39px/1 var(--font-head)}
& h2{font:600 24px/1.1 var(--font-head)}
& article>p{margin:7px 0 15px;color:var(--mute)}
& figure{display:grid;grid-template-columns:73px 1fr 47px;align-items:center;gap:10px;border-top:1px solid var(--line);padding:11px 0}
& figure>svg{width:70px;height:77px}
& figure button{font:500 21px var(--font-num);padding:0}
& figure i{font-size:15px}
& figure small{display:block;margin:0 0 3px}
& footer{display:flex;justify-content:space-between;align-items:center;border-top:1px solid var(--fg);gap:10px}
& footer button{padding:8px 0}
& nav{display:grid;grid-template-columns:1fr 1fr 1.25fr 1fr 1fr;background:var(--card);border-top:1px solid var(--line);padding:8px 7px 25px}
& nav button{font:600 12px/1.2 var(--font);color:var(--mute);padding:7px 1px;overflow-wrap:anywhere}
& nav svg{display:block;width:23px;height:23px;margin:0 auto 5px;fill:none;stroke:var(--mute);stroke-width:1.7}
& nav [aria-current]{color:var(--ac2)}
& nav [aria-current] svg{stroke:var(--ac2)}
& nav button:nth-child(3){background:var(--ac);color:var(--on-ac)}
& nav button:nth-child(3) svg{stroke:var(--on-ac)}
}
</style>
<main>
<header><b>Garten &amp; Funde</b><button>+ Pflanze</button></header>
<aside>
<section>
<span><small>HEUTE · ERDE PRÜFEN</small><strong>Basilikum</strong></span>
<button>Gießplan →</button>
</section>
<ol><li>Di 15</li><li>Mi 16</li><li>Do 17</li><li>Fr 18</li><li>Sa 19</li><li>So 20</li><li>Mo 21</li></ol>
<p>Danach: Freitag · Fensterblatt</p>
</aside>
<menu><button>Pflanzen · 4</button><button>Pflegeverlauf</button><button>Herbar · 38</button></menu>
<article>
<h1>Meine Funde</h1>
<p>Jede Bestimmung bleibt als Beleg auf diesem iPhone.</p>
<figure>
<svg viewBox="0 0 70 77" role="img" aria-label="Fensterblatt">
<path d="M29 59L12 75" stroke="var(--fg)" stroke-width="2"/>
<path fill="var(--ac2)" fill-rule="evenodd" d="M29 59L9 51L20 46L4 36L5 22L22 33L10 14Q20 2 32 15Q47 0 60 9L49 26L66 17L66 31L51 40L66 38L59 53L42 49L44 61Z M24 24Q12 14 17 25L25 32Z M41 23Q52 10 54 18L41 29Z M24 39Q11 29 16 39L25 45Z"/>
<path d="M29 59L32 15M30 48L4 36M31 43L66 17M30 52L59 53" stroke="var(--bg)" fill="none"/>
<path d="M29 59L32 15L60 9L49 26L66 17L66 31L51 40L66 38L59 53L42 49L44 61Z" fill="var(--fg)" opacity=".2"/>
</svg>
<figcaption><small>038 / 15.12.2026</small><h2>Fensterblatt</h2><i>Monstera deliciosa</i></figcaption>
<button aria-label="Beleg 038 öffnen">→</button>
</figure>
<figure>
<svg viewBox="0 0 70 77" role="img" aria-label="Spitz-Ahorn">
<path d="M30 55L23 76" stroke="var(--ac)" stroke-width="2"/>
<path d="M30 55L9 56L14 45L1 29L17 31L13 16L27 24L36 1L43 23L57 11L55 30L69 26L60 43L67 50L43 51L38 62Z" fill="var(--ac2)"/>
<path d="M30 55L36 1L43 23L57 11L55 30L69 26L60 43L67 50L43 51L38 62Z" fill="var(--fg)" opacity=".47"/>
<path d="M30 55L36 1M30 55L13 16M30 55L1 29M30 55L57 11M30 55L69 26" stroke="var(--card)" fill="none"/>
</svg>
<figcaption><small>037 / 12.12.2026</small><h2>Spitz-Ahorn</h2><i>Acer platanoides</i></figcaption>
<button aria-label="Beleg 037 öffnen">→</button>
</figure>
<figure>
<svg viewBox="0 0 70 77" role="img" aria-label="Basilikumzweig">
<path d="M34 77L34 21M34 52L8 31M34 41L60 22" stroke="var(--fg)" stroke-width="2" fill="none"/>
<path d="M34 59L12 54L2 30L23 31L34 44Z" fill="var(--ac2)"/>
<path d="M34 59L2 30L23 31L34 44Z" fill="var(--fg)" opacity=".45"/>
<path d="M34 45L40 20L66 15L63 36L49 45Z" fill="var(--ac2)"/>
<path d="M34 45L66 15L63 36L49 45Z" fill="var(--fg)" opacity=".5"/>
<path d="M34 29L15 17L17 2L36 7L42 17Z" fill="var(--ac2)"/>
<path d="M34 29L17 2L36 7L42 17Z" fill="var(--line)"/>
</svg>
<figcaption><small>036 / 09.12.2026</small><h2>Basilikum</h2><i>Ocimum basilicum</i></figcaption>
<button aria-label="Beleg 036 öffnen">→</button>
</figure>
<footer><button>Nur giftig für meine Tiere</button><button>Alle Funde →</button></footer>
</article>
</main>
<nav aria-label="Hauptmenü">
<button><svg viewBox="0 0 24 24"><path d="M3 11L12 3L21 11V21H14V14H10V21H3ZM12 3V8"/></svg>Start</button>
<button><svg viewBox="0 0 24 24"><path d="M5 20L16 9M6 19Q1 6 20 3Q22 20 6 19M10 15V9M13 12H18"/></svg>Doktor</button>
<button><svg viewBox="0 0 24 24"><path d="M2 7H7L9 4H15L17 7H22V20H2Z"/><circle cx="12" cy="13" r="4"/></svg>Bestimmen</button>
<button aria-current="page"><svg viewBox="0 0 24 24"><path d="M4 11H20L18 21H6ZM12 11V5L7 2M12 8L18 3M3 11H21"/></svg>Garten</button>
<button><svg viewBox="0 0 24 24"><path d="M4 21V17L9 13H15L20 17V21ZM8 6L12 2L16 6V9L12 12L8 9Z"/></svg>Profil</button>
</nav>
</div>
```

### Bildschirm 6 Variante X: Die offene Rechnung

Statt eines dominanten Premium-Werbebanners zeigt das Profil zuerst das verbleibende Gratis-Kontingent, anschließend eine sachliche Preistabelle und unmittelbar zugängliche Vertragsfunktionen.

```html
<div class="bf6x" lang="de">
<style>
@import url('https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@600;700&family=IBM+Plex+Mono:wght@500&family=IBM+Plex+Sans:wght@400;600&display=swap');
.bf6x{
--bg:#E2EDF8;--fg:#152E46;--mute:#445F78;--ac:#AA1945;--ac2:#3057AE;--card:#F3F7FD;--line:#98B2CC;--radius:3px;--font:'IBM Plex Sans',sans-serif;--font-head:'Barlow Condensed',sans-serif;--font-num:'IBM Plex Mono',monospace;--on-ac:#FFFFFF;
width:390px;height:844px;display:flex;flex-direction:column;overflow:hidden;background:var(--bg);color:var(--fg);font:15px/1.3 var(--font);
& *{box-sizing:border-box}
& :is(h1,h2,p,figure,dl,dd){margin:0}
& button,& select{min-height:44px;min-width:44px;background:none;border:0;border-radius:var(--radius);color:var(--ac2);font:600 15px/1.25 var(--font);padding:8px;cursor:pointer}
& small{font:500 12px/1.35 var(--font-num);color:var(--mute)}
& main{flex:1;min-height:0;overflow:auto;padding:42px 20px 18px}
& header,& section,& aside,& footer{display:flex;justify-content:space-between;align-items:center;gap:8px}
& header{border-bottom:1px solid var(--fg);padding-bottom:12px}
& h1{font:700 41px/1 var(--font-head)}
& h2{font:600 26px/1.1 var(--font-head)}
& figure{display:grid;grid-template-columns:120px 1fr;align-items:center;gap:13px;padding:15px 0}
& figure svg{width:116px;height:101px}
& figure b{display:block;font:700 30px/1 var(--font-head);margin-bottom:5px}
& figcaption p{margin-bottom:6px}
& article{border-top:1px solid var(--fg);padding:13px 0 7px}
& article>p{margin-top:6px}
& dl{display:grid;grid-template-columns:1fr 1fr;gap:0;margin-top:12px}
& dt,& dd{border-top:1px solid var(--line);padding:10px 0}
& dd{text-align:right;font:500 16px var(--font-num)}
& dt{font-weight:600}
& article>small{display:block;font:400 13px/1.35 var(--font);margin:3px 0 11px}
& article>button{width:100%;background:var(--ac2);color:var(--on-ac);min-height:48px}
& aside{flex-wrap:wrap;border-bottom:1px solid var(--fg);margin-bottom:8px}
& aside button{padding:6px 0}
& section{border-bottom:1px solid var(--line);padding:3px 0}
& section label{font-weight:600}
& select{max-width:65%;padding-left:5px}
& section button,& footer button{padding:6px 0;text-align:left}
& footer{flex-wrap:wrap;padding-top:2px}
& footer button{font-size:13px}
& nav{display:grid;grid-template-columns:1fr 1fr 1.25fr 1fr 1fr;background:var(--card);border-top:1px solid var(--line);padding:8px 7px 25px}
& nav button{font:600 12px/1.2 var(--font);color:var(--mute);padding:7px 1px;overflow-wrap:anywhere}
& nav svg{display:block;width:23px;height:23px;margin:0 auto 5px;fill:none;stroke:var(--mute);stroke-width:1.7}
& nav [aria-current]{color:var(--ac2)}
& nav [aria-current] svg{stroke:var(--ac2)}
& nav button:nth-child(3){background:var(--ac);color:var(--on-ac)}
& nav button:nth-child(3) svg{stroke:var(--on-ac)}
}
</style>
<main>
<header><h1>Profil</h1><small>OHNE KONTO</small></header>
<figure>
<svg viewBox="0 0 116 101" role="img" aria-label="Zwei von drei Bestimmungen sind noch verfügbar">
<path d="M13 97L87 12M42 63L23 33M58 45L91 44" fill="none" stroke="var(--fg)" stroke-width="2"/>
<path d="M41 65L13 53L3 15L31 24L45 43Z" fill="var(--ac2)"/>
<path d="M41 65L3 15L31 24L45 43Z" fill="var(--fg)" opacity=".4"/>
<path d="M55 48L79 35L112 41L91 63L70 65Z" fill="var(--ac2)"/>
<path d="M55 48L112 41L91 63L70 65Z" fill="var(--fg)" opacity=".45"/>
<path d="M71 31L67 9L87 2L100 20L87 33Z" fill="none" stroke="var(--mute)" stroke-width="1.6" stroke-dasharray="4 3"/>
<path d="M71 31L87 2" stroke="var(--mute)" fill="none" stroke-dasharray="3 2"/>
<path d="M4 86H111" stroke="var(--line)" stroke-dasharray="2 4"/>
</svg>
<figcaption>
<b>Noch 2 von 3</b>
<p>Bestimmungen heute gratis.</p>
<small>MORGEN WIEDER 3</small>
</figcaption>
</figure>
<article>
<h2>Mehr bestimmen</h2>
<p>Für mehr als drei Bestimmungen am Tag.</p>
<dl>
<dt>Monatlich</dt><dd>3,99 € / Monat</dd>
<dt>Jährlich</dt><dd>24,99 € / Jahr</dd>
</dl>
<small>Automatische Verlängerung bis zur Kündigung. Gift-Hinweise und Grundpflege bleiben gratis.</small>
<button>Abos vergleichen</button>
</article>
<aside><button>Abo verwalten / kündigen</button><button>Käufe wiederherstellen</button></aside>
<section>
<label for="bf6x-language">Sprache</label>
<select id="bf6x-language">
<option selected>Wie iPhone</option>
<option>Deutsch</option>
<option>English</option>
<option>Français</option>
<option>Español</option>
<option>Italiano</option>
<option>Português</option>
<option>Nederlands</option>
<option>Polski</option>
</select>
</section>
<section><button>Kinder und Haustiere</button><button>Bearbeiten →</button></section>
<section><button>Erinnerungen</button><button>Einstellen →</button></section>
<section><button>Hilfe und Kontakt</button><button>Öffnen →</button></section>
<footer><button>Datenschutz</button><button>Nutzungsbedingungen</button></footer>
</main>
<nav aria-label="Hauptmenü">
<button><svg viewBox="0 0 24 24"><path d="M3 11L12 3L21 11V21H14V14H10V21H3ZM12 3V8"/></svg>Start</button>
<button><svg viewBox="0 0 24 24"><path d="M5 20L16 9M6 19Q1 6 20 3Q22 20 6 19M10 15V9M13 12H18"/></svg>Doktor</button>
<button><svg viewBox="0 0 24 24"><path d="M2 7H7L9 4H15L17 7H22V20H2Z"/><circle cx="12" cy="13" r="4"/></svg>Bestimmen</button>
<button><svg viewBox="0 0 24 24"><path d="M4 11H20L18 21H6ZM12 11V5L7 2M12 8L18 3M3 11H21"/></svg>Garten</button>
<button aria-current="page"><svg viewBox="0 0 24 24"><path d="M4 21V17L9 13H15L20 17V21ZM8 6L12 2L16 6V9L12 12L8 9Z"/></svg>Profil</button>
</nav>
</div>
```

### Bildschirm 6 Variante Y: Mein Gerät, meine Auswahl

Während die Referenz das Profil als Verkaufsfläche mit nachgeordneten Einstellungszeilen nutzt, stellt diese Variante Gerätesprache, Haushalt und lokale Nutzung vor eine zurückhaltende, vollständig ausgeschriebene Abo-Sektion.

```html
<div class="bf6y" lang="de">
<style>
@import url('https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@600;700&family=IBM+Plex+Mono:wght@500&family=IBM+Plex+Sans:wght@400;600&display=swap');
.bf6y{
--bg:#E2EDF8;--fg:#152E46;--mute:#445F78;--ac:#AA1945;--ac2:#3057AE;--card:#F3F7FD;--line:#98B2CC;--radius:3px;--font:'IBM Plex Sans',sans-serif;--font-head:'Barlow Condensed',sans-serif;--font-num:'IBM Plex Mono',monospace;--on-ac:#FFFFFF;
width:390px;height:844px;display:flex;flex-direction:column;overflow:hidden;background:var(--bg);color:var(--fg);font:15px/1.32 var(--font);
& *{box-sizing:border-box}
& :is(h1,h2,p,figure){margin:0}
& button{min-height:44px;min-width:44px;background:none;border:0;border-radius:var(--radius);color:var(--ac2);font:600 15px/1.2 var(--font);padding:8px;cursor:pointer}
& small{font:500 12px/1.35 var(--font-num);color:var(--mute)}
& main{flex:1;min-height:0;overflow:auto}
& header{padding:42px 20px 15px}
& h1{font:700 39px/1 var(--font-head)}
& h2{font:600 25px/1.1 var(--font-head)}
& header p{margin-top:7px}
& figure{display:grid;grid-template-columns:1fr 112px;gap:8px;align-items:center;background:var(--fg);padding:16px 20px;color:var(--card)}
& figure svg{width:110px;height:66px}
& figure small{color:var(--line)}
& figure b{font:700 28px/1 var(--font-head);display:block;margin:5px 0}
& figure p{font-size:13px}
& article{padding:15px 20px 0}
& menu{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));margin:10px 0 12px;padding:0;border-top:1px solid var(--line)}
& menu button{border-bottom:1px solid var(--line);border-radius:var(--radius);padding:8px 2px;font-size:15px;font-weight:400;text-align:left;overflow-wrap:anywhere}
& menu button[aria-pressed=true]{background:var(--ac2);color:var(--on-ac);font-weight:600;padding-left:8px}
& aside,& footer{display:flex;justify-content:space-between;align-items:center;gap:7px;flex-wrap:wrap}
& aside{border-bottom:1px solid var(--line)}
& aside button,& footer button{padding:6px 0}
& section{margin:13px 20px 0;padding:12px 0 2px;border-top:2px solid var(--fg)}
& section>p{margin-top:7px}
& section strong{font:500 17px var(--font-num)}
& section small{display:block;margin:7px 0;font:400 13px/1.3 var(--font)}
& section>button{background:var(--ac2);color:var(--on-ac);padding:11px 16px}
& footer{margin:0 20px;border-top:1px solid var(--line)}
& footer button{font-size:14px}
& nav{display:grid;grid-template-columns:1fr 1fr 1.25fr 1fr 1fr;background:var(--card);border-top:1px solid var(--line);padding:8px 7px 25px}
& nav button{font:600 12px/1.2 var(--font);color:var(--mute);padding:7px 1px;overflow-wrap:anywhere}
& nav svg{display:block;width:23px;height:23px;margin:0 auto 5px;fill:none;stroke:var(--mute);stroke-width:1.7}
& nav [aria-current]{color:var(--ac2)}
& nav [aria-current] svg{stroke:var(--ac2)}
& nav button:nth-child(3){background:var(--ac);color:var(--on-ac)}
& nav button:nth-child(3) svg{stroke:var(--on-ac)}
}
</style>
<main>
<header>
<h1>Deine Einstellungen</h1>
<p>Kein Konto nötig. Dein Garten bleibt auf diesem iPhone.</p>
</header>
<figure>
<figcaption><small>GRATIS · HEUTE</small><b>2 Fotoserien übrig</b><p>3 Bestimmungen pro Tag.</p></figcaption>
<svg viewBox="0 0 110 66" role="img" aria-label="Zwei von drei täglichen Bestimmungen verfügbar">
<path d="M4 60L18 5L32 60Z" fill="var(--card)"/>
<path d="M18 5L32 60H18Z" fill="var(--line)"/>
<path d="M40 60L54 5L68 60Z" fill="var(--card)"/>
<path d="M54 5L68 60H54Z" fill="var(--line)"/>
<path d="M76 60L90 5L104 60Z" fill="none" stroke="var(--line)" stroke-width="1.5" stroke-dasharray="4 3"/>
<path d="M0 64H109" stroke="var(--line)" stroke-width="1"/>
</svg>
</figure>
<article>
<h2>Sprache</h2>
<menu aria-label="App-Sprache">
<button aria-pressed="true">Wie iPhone</button>
<button>Deutsch</button>
<button>English</button>
<button>Français</button>
<button>Español</button>
<button>Italiano</button>
<button>Português</button>
<button>Nederlands</button>
<button>Polski</button>
</menu>
<aside><b>Mein Haushalt</b><button>Katze · Ändern →</button></aside>
<aside><b>Erinnerungen</b><button>Verwalten →</button></aside>
</article>
<section>
<h2>Bestimmungen im Abo</h2>
<p><strong>24,99 €</strong> pro Jahr<br><strong>3,99 €</strong> pro Monat</p>
<small>Für mehr Bestimmungen. Automatische Verlängerung bis zur Kündigung. Gift-Hinweise und Grundpflege bleiben gratis.</small>
<button>Leistungen ansehen</button>
<aside><button>Abo kündigen</button><button>Käufe wiederherstellen</button></aside>
</section>
<footer><button>Hilfe</button><button>Datenschutz</button><button>Bedingungen</button></footer>
</main>
<nav aria-label="Hauptmenü">
<button><svg viewBox="0 0 24 24"><path d="M3 11L12 3L21 11V21H14V14H10V21H3ZM12 3V8"/></svg>Start</button>
<button><svg viewBox="0 0 24 24"><path d="M5 20L16 9M6 19Q1 6 20 3Q22 20 6 19M10 15V9M13 12H18"/></svg>Doktor</button>
<button><svg viewBox="0 0 24 24"><path d="M2 7H7L9 4H15L17 7H22V20H2Z"/><circle cx="12" cy="13" r="4"/></svg>Bestimmen</button>
<button><svg viewBox="0 0 24 24"><path d="M4 11H20L18 21H6ZM12 11V5L7 2M12 8L18 3M3 11H21"/></svg>Garten</button>
<button aria-current="page"><svg viewBox="0 0 24 24"><path d="M4 21V17L9 13H15L20 17V21ZM8 6L12 2L16 6V9L12 12L8 9Z"/></svg>Profil</button>
</nav>
</div>
```

## 3. Meine Empfehlung je Bildschirm

Vor der Auswahl drei Punkte, an denen ich dem Soll ausdrücklich widerspreche:

- **Preis und Gratis-Kontingent sind noch keine belastbare Produktentscheidung.** Drei Bestimmungen täglich entsprechen rechnerisch bis zu 1.095 Bestimmungen in einem gewöhnlichen Jahr. Das Soll selbst geht von einer Nutzung mehrmals im Monat aus. Damit dürfte ein erheblicher Teil der Zielgruppe überhaupt keinen Anlass zum Abonnieren haben. Das ist eine wirtschaftliche Einschätzung, keine gemessene Konversionsrate. Ich würde die vorgeschlagenen Preise zunächst als Testannahme beibehalten, aber das Kontingent gegen alternative Modelle testen. Gift-Hinweise und Grundpflege bleiben grundsätzlich frei zugänglich.
- **
