# Gegenlesen: frage-design-eltern-entwurf-1

Stand: 2026-12-15 01:13 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-eltern-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-eltern-soll.md docs/qualitaet/gegenlesen/eingabe/design-eltern-entwurf/m-1.png docs/qualitaet/gegenlesen/eingabe/design-eltern-entwurf/m-2.png docs/qualitaet/gegenlesen/eingabe/design-eltern-entwurf/m-3.png docs/qualitaet/gegenlesen/eingabe/design-eltern-entwurf/m-4.png docs/qualitaet/gegenlesen/eingabe/design-eltern-entwurf/m-5.png docs/qualitaet/gegenlesen/eingabe/design-eltern-entwurf/m-6.png docs/qualitaet/gegenlesen/eingabe/design-eltern-entwurf/m-7.png docs/qualitaet/gegenlesen/eingabe/design-eltern-entwurf/m-8.png · geschätzte Kosten: 1.13 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstile

**Kennzeichnung:** **[S]** sicher aus dem Auftrag, den mitgelieferten Bildern oder nachrechenbar; **[G]** Wissen aus dem Gedächtnis, nicht aktuell nachgeschlagen; **[E]** eigener Entwurf, Einschätzung oder Annahme.

**[S]** Die acht Vergleichsbilder zeigen vor allem Verwaltungsoberflächen: Kopfzeile, Listen, Auswahlfelder, Kategorien und Funktionsknöpfe. Ich würde nicht versuchen, dieselbe Verwaltung hübscher zu machen. Das eigene Erkennungsmerkmal sollte die **ablesbare Bewegung zwischen zwei Zuhause** sein.

Vor den Entwürfen vier notwendige Korrekturen:

| Widerspruch im Auftrag | Entscheidung für die Entwürfe |
|---|---|
| „Alles bleibt auf dem iPhone“ und gleichzeitig Foto-KI über einen Proxy | **[S]** Beides zusammen stimmt nicht. Lokale Speicherung und externe Auswertung ausdrücklich unterscheiden. |
| Sechs Vorlagen plus eigenes Modell, aber nur fünf benannte Vorlagen | **[E]** 3-4-4-3 als sechste Vorlage ergänzen. Das Nestmodell braucht zusätzlich einen zeitlichen Rhythmus. |
| Betreuungstage und Geld auf derselben Waage | **[S]** Tage und Euro sind nicht vergleichbar. Gemeinsame Achse für die beiden Eltern, aber getrennte Maßeinheiten und Anzeigen. |
| Prüfsumme eines Berichts | **[S]** Eine Prüfsumme kann bei der Integritätsprüfung helfen. Sie bestätigt weder die Richtigkeit der Einträge noch deren Urheberschaft oder ursprünglichen Erstellungszeitpunkt. |

### Grundstil A – Webkante

**Inspiration:** Gewebte Kanten, Markierungen an Arbeitsmaterialien, präzise beschriftete Textilbahnen.

**[E] Begründung:** Zwei durchgehende Fäden bilden einen gemeinsamen Verlauf, ohne miteinander zu verschmelzen. Petrol und dunkles Karmin unterscheiden die Zuhause, ohne eine Ampel aus richtig und falsch zu bilden. Die schmale Überschrift schafft Platz für große Uhrzeiten. Die Oberfläche bleibt hell und ruhig, aber nicht verspielt.

| Eigenschaft | Ausführung |
|---|---|
| Zuhause A | Tiefes Petrol |
| Zuhause B | Dunkles Karmin |
| Wiedererkennungszeichen | Zweifarbige Bahn mit eingeschnittenen Übergabestellen |
| Leseschrift | Source Sans 3 |
| Überschriften | Barlow Condensed |
| Zahlen | IBM Plex Mono |
| Formen | Nahezu rechtwinklig, sichtbare Trennlinien, keine Schatten |
| Risiko | Karmin darf nicht zusätzlich als allgemeine Fehlerfarbe benutzt werden. |

```css
:root{
  --bg:#F6F8F7;
  --fg:#152928;
  --mute:#48605E;
  --ac:#00635F;
  --ac2:#A12B4D;
  --card:#FFFFFF;
  --line:#B1C5C1;
  --radius:2px;
  --font:"Source Sans 3",Arial,sans-serif;
  --font-head:"Barlow Condensed","Arial Narrow",Arial,sans-serif;
  --font-num:"IBM Plex Mono",monospace;
  --onac:#FFFFFF;
  --lw:1.5px;
}
```

### Grundstil B – Leitstand

**Inspiration:** Anzeigen in technischen Leitständen, beleuchtete Beschriftungen an Messinstrumenten, Pegelanzeigen.

**[E] Begründung:** Die App wirkt wie ein persönliches Instrument und nicht wie ein soziales Netzwerk. Cyan und Signalgelb sind auf dunklem Grund deutlich unterscheidbar. Besonders stark bei großen Uhrzeiten, der Pendel-Leiste und der Ausgabenrechnung.

| Eigenschaft | Ausführung |
|---|---|
| Zuhause A | Leuchtendes Cyan |
| Zuhause B | Signalgelb |
| Wiedererkennungszeichen | Unterbrochene Messlinien und senkrechte Ablesemarken |
| Leseschrift | IBM Plex Sans |
| Überschriften | Space Grotesk |
| Zahlen | IBM Plex Mono |
| Formen | Gerade Kanten, kräftige Linien, offene Flächen |
| Risiko | Als alleiniger Standardstil möglicherweise zu technisch und bei hellem Tageslicht weniger angenehm. |

```css
:root{
  --bg:#14191C;
  --fg:#F3F7F8;
  --mute:#B0C0C7;
  --ac:#43D7E4;
  --ac2:#FFCA28;
  --card:#20292E;
  --line:#586970;
  --radius:0px;
  --font:"IBM Plex Sans",Arial,sans-serif;
  --font-head:"Space Grotesk",Arial,sans-serif;
  --font-num:"IBM Plex Mono",monospace;
  --onac:#101719;
  --lw:2px;
}
```

### Grundstil C – Atlasrand

**Inspiration:** Sachliche Landkarten, Ortsregister und die Randbeschriftungen eines gedruckten Atlas.

**[E] Begründung:** Nicht die Trennung, sondern die Orientierung steht im Mittelpunkt. Die Kombination aus kräftiger Serifenschrift, schmalen Registerlinien und einer fast einfarbigen Gestaltung kann auf Dauer weniger anstrengend sein als ein durchgehend farbcodiertes Produkt.

| Eigenschaft | Ausführung |
|---|---|
| Zuhause A | Graphitschwarz |
| Zuhause B | Tiefes See-Blau |
| Wiedererkennungszeichen | Registermarken und versetzte Achsen |
| Leseschrift | Fira Sans |
| Überschriften | Bitter |
| Zahlen | Fira Mono |
| Formen | Flache Flächen, schmale Linien, nur leicht gebrochene Ecken |
| Risiko | Weniger unmittelbare Markenwirkung auf kleinen App-Store-Abbildungen. |

```css
:root{
  --bg:#F5F6F8;
  --fg:#20252D;
  --mute:#515D6C;
  --ac:#252B34;
  --ac2:#006D94;
  --card:#FFFFFF;
  --line:#B9C2CC;
  --radius:4px;
  --font:"Fira Sans",Arial,sans-serif;
  --font-head:"Bitter",Georgia,serif;
  --font-num:"Fira Mono",monospace;
  --onac:#FFFFFF;
  --lw:1.5px;
}
```

**Schriften und technische Grundlage**

- **[G]** Alle genannten Schriftfamilien sind meines Wissens über Google Fonts frei lizenziert verfügbar. Die konkrete Lizenzdatei der verwendeten Version vor Auslieferung mitnehmen.
- **[E]** Schriftdateien lokal mit der App ausliefern. Keine Schriftanfragen bei Google zur Laufzeit.
- Alle folgenden Varianten enthalten Grundstil A als schwach priorisierte Voreinstellung. Der jeweilige `:root`-Block von oben überschreibt diese. Dadurch lassen sich Aufbau und Farbwelt unabhängig voneinander vergleichen.
- Die eingebetteten Styles nutzen natives CSS-`@scope`, damit Varianten nebeneinander bestehen können.
- Die beiden Zuhause werden zusätzlich durch Namen, Position und Beschriftung unterschieden – nicht allein durch Farbe.
- **[S]** Der Beispielsaldo stimmt: 59,90 € × 50 % + 26,40 € × 50 % = 43,15 €. Bezahlte und abgelehnte Posten gehen nicht ein.
- **[E]** Ergänzte Beispieldaten wie Ärztin, Ansprechpartner, Mitgaben und Bundesland dienen der Darstellung und sind keine Angaben aus dem Soll.

## 2. Bildschirmvarianten

Die folgenden Entwürfe sind statische HTML-Prototypen, keine funktionsfähigen Formulare. Sie sind auf 390 × 844 px ausgelegt, mit mindestens 16 px Lesetext, 13 px Nebentext und mindestens 44 px hohen Bedienelementen. Für längere Übersetzungen sind Umbruch und vertikales Scrollen vorgesehen. **Nicht durchgeführt** wurden ein Browser-Bildvergleich, eine maschinelle Bytezählung und die tatsächliche Prüfung aller acht Übersetzungen. Ich würde diese Prüfungen nicht durch eine Behauptung ersetzen.

### Bildschirm 1 Variante X: Die Wechselkante
Statt Begrüßung, Benachrichtigungslisten und sechs Aktionskacheln stehen der heutige Aufenthaltsort, die nächste Übergabe und das durchgehende Zeitband im Mittelpunkt.

```html
<div class="s">
<style>
:where(html){--bg:#F6F8F7;--fg:#152928;--mute:#48605E;--ac:#00635F;--ac2:#A12B4D;--card:#FFF;--line:#B1C5C1;--radius:2px;--font:"Source Sans 3",Arial,sans-serif;--font-head:"Barlow Condensed","Arial Narrow",Arial,sans-serif;--font-num:"IBM Plex Mono",monospace;--onac:#FFF;--lw:1.5px}
@scope{
:scope{width:390px;height:844px;display:grid;grid-template-rows:minmax(0,1fr) auto;background:var(--bg);color:var(--fg);font:16px/1.25 var(--font)}
*{box-sizing:border-box;margin:0}
main{padding:36px 20px 12px;overflow:auto}
button{font:inherit;color:inherit;background:none;border:0;min-height:44px;min-width:44px;padding:0;border-radius:var(--radius)}
header,.row,nav{display:flex;align-items:center;justify-content:space-between}
header,small{font-size:13px;color:var(--mute)}
header{font-weight:700;letter-spacing:1px}
h1{font:700 42px/1.1 var(--font-head);margin-top:19px}
.place{display:inline-block;font-size:25px;color:var(--ac);font-weight:700;border-bottom:5px solid var(--ac);padding-bottom:3px}
.next{margin-top:27px;border-left:5px solid var(--ac2);padding-left:14px}
time{font:600 45px/1.15 var(--font-num);letter-spacing:-2px}
.next b{color:var(--ac2)}
.bag{display:flex;align-items:center;gap:12px;padding:15px 0 21px}
h2{font:700 21px var(--font-head)}
.days{display:grid;grid-template-columns:repeat(14,1fr);text-align:center;font:13px var(--font-num);margin-top:12px}
.band{width:100%;display:block}
.ledger{margin-top:12px}
.axis{display:flex;justify-content:space-between;border-bottom:3px solid var(--fg);padding:5px 0;font-weight:700}
.open{display:flex;align-items:center;justify-content:space-between;width:100%;border-bottom:var(--lw) solid var(--line);text-align:left}
.photo{display:flex;align-items:center;justify-content:center;gap:12px;margin-top:17px;width:100%;background:var(--ac);color:var(--onac);min-height:54px;font-weight:700}
nav{border-top:var(--lw) solid var(--fg);padding:0 6px 22px}
nav button{flex:auto;font-size:13px;overflow-wrap:anywhere}
[aria-current]{font-weight:700;text-decoration:underline;text-underline-offset:6px}
}
</style>
<main>
<header><span>DI · 15. DEZEMBER</span><span>TANDO</span></header>
<h1>Leo, 8 &amp; Mia, 5</h1>
<div class="place">Heute bei mir</div>
<section class="next">
<small>Nächste Übergabe · Mi, 16. Dez.</small>
<div class="row"><time>16:30</time><b>an Jana</b></div>
<p>Kita Sonnenblume · Leo und Mia</p>
</section>
<div class="bag">
<svg width="30" height="34" viewBox="0 0 30 34" fill="none" stroke="currentColor" stroke-width="2"><path d="M10 8V5Q15 0 20 5V8M5 15Q5 7 15 7T25 15V31H5ZM5 18H25M10 22H20V28H10ZM2 16V27M28 16V27"/></svg>
<p><b>Mitgeben</b><br>Sportbeutel, Hausschuhe</p>
</div>
<section>
<div class="row"><h2>Die nächsten Wechsel</h2><small>14.–27. Dez.</small></div>
<div class="days"><span>14</span><b>15</b><span>16</span><span>17</span><span>18</span><span>19</span><span>20</span><span>21</span><span>22</span><span>23</span><span>24</span><span>25</span><span>26</span><span>27</span></div>
<svg class="band" viewBox="0 0 350 58">
<path fill="var(--ac)" d="M0 5H50V24H0ZM100 5H225V24H100Z"/>
<path fill="var(--ac2)" d="M50 5H100V24H50ZM225 5H350V24H225Z"/>
<path fill="var(--bg)" d="M44 4H56L50 15ZM94 4H106L100 15ZM219 4H231L225 15Z"/>
<path stroke="var(--fg)" d="M50 24V32M100 24V32M225 24V32"/>
<g fill="var(--fg)" text-anchor="middle" style="font:13px var(--font-num)"><text x="50" y="48">16:30</text><text x="100" y="48">16:30</text><text x="225" y="48">16:30</text></g>
</svg>
</section>
<section class="ledger">
<div class="axis"><span style="color:var(--ac)">Ich · 7 Tage</span><span style="color:var(--ac2)">Jana · 7 Tage</span></div>
<button class="open"><span>Jana schuldet dir</span><b>43,15 €</b></button>
<button class="open"><span>Tausch am 21. Dez.</span><span>Antwort offen</span></button>
</section>
<button class="photo"><svg width="25" height="25" viewBox="0 0 26 26" fill="none" stroke="currentColor" stroke-width="2"><path d="M2 8H7L10 4H16L19 8H24V22H2ZM8 15A5 5 0 1 0 18 15A5 5 0 1 0 8 15M20 11H22"/></svg>Foto: Brief oder Beleg</button>
</main>
<nav><button aria-current="page">Heute</button><button>Plan</button><button>Ausgaben</button><button>Kinder</button><button>Ich</button></nav>
</div>
```

### Bildschirm 1 Variante Y: Zwei Wochen am Stück
Die zweiwöchige Pendel-Leiste eröffnet den Bildschirm, während die nächste Übergabe als eigener großer Zeiteintrag und offene Punkte als kurze Arbeitsliste darunter folgen.

```html
<div class="s">
<style>
:where(html){--bg:#F6F8F7;--fg:#152928;--mute:#48605E;--ac:#00635F;--ac2:#A12B4D;--card:#FFF;--line:#B1C5C1;--radius:2px;--font:"Source Sans 3",Arial,sans-serif;--font-head:"Barlow Condensed","Arial Narrow",Arial,sans-serif;--font-num:"IBM Plex Mono",monospace;--onac:#FFF;--lw:1.5px}
@scope{
:scope{width:390px;height:844px;display:grid;grid-template-rows:minmax(0,1fr) auto;background:var(--bg);color:var(--fg);font:16px/1.25 var(--font)}
*{box-sizing:border-box;margin:0}
main{overflow:auto;padding:34px 20px 12px}
button{font:inherit;color:inherit;background:none;border:0;min-width:44px;min-height:44px;padding:0;border-radius:var(--radius)}
header,.row,nav{display:flex;justify-content:space-between;align-items:center}
h1{font:700 32px var(--font-head)}
small{font-size:13px;color:var(--mute)}
.who{margin-top:16px;font-size:22px;font-weight:700}
.who b{color:var(--ac)}
.days{display:grid;grid-template-columns:repeat(14,1fr);margin-top:22px;font:13px var(--font-num);text-align:center}
.days b{border-top:3px solid var(--fg)}
.band{display:block;width:100%}
.legend{font-size:14px;border-bottom:var(--lw) solid var(--line);padding-bottom:13px}
.next{margin:24px 0 15px;display:grid;grid-template-columns:76px 1fr;gap:15px}
.date{color:var(--ac2);border-right:3px solid var(--ac2);font-weight:bold}
.date b{font:600 38px var(--font-num);display:block}
time{font:600 44px/1 var(--font-num)}
.next p{margin-top:5px}
.take{padding:12px 0;border-top:var(--lw) solid var(--line)}
.photo{display:flex;gap:10px;align-items:center;font-weight:700;color:var(--ac);border-bottom:3px solid var(--ac)}
h2{font:700 23px var(--font-head);margin:24px 0 8px}
.task{display:flex;width:100%;justify-content:space-between;align-items:center;border-top:var(--lw) solid var(--line);text-align:left}
.task b{font-family:var(--font-num)}
nav{border-top:var(--lw) solid var(--fg);padding:0 6px 22px}
nav button{flex:auto;font-size:13px;overflow-wrap:anywhere}
[aria-current]{font-weight:700;text-decoration:underline;text-underline-offset:6px}
}
</style>
<main>
<header><h1>Heute</h1><small>Di, 15. Dezember 2026</small></header>
<p class="who">Leo, 8 und Mia, 5<br><b>bei mir</b> bis morgen</p>
<div class="days"><span>14</span><b>15</b><span>16</span><span>17</span><span>18</span><span>19</span><span>20</span><span>21</span><span>22</span><span>23</span><span>24</span><span>25</span><span>26</span><span>27</span></div>
<svg class="band" viewBox="0 0 350 77">
<path fill="var(--ac)" d="M0 5H50V37H0ZM100 5H225V37H100Z"/>
<path fill="var(--ac2)" d="M50 5H100V37H50ZM225 5H350V37H225Z"/>
<path fill="var(--bg)" d="M43 4H57L50 16ZM93 4H107L100 16ZM218 4H232L225 16Z"/>
<g fill="var(--onac)" text-anchor="middle" style="font:700 13px var(--font)"><text x="25" y="27">Ich</text><text x="75" y="27">Jana</text><text x="162" y="27">Ich</text><text x="287" y="27">Jana</text></g>
<path stroke="var(--fg)" fill="none" d="M50 37V47M100 37V47M225 37V47"/>
<g text-anchor="middle" fill="var(--fg)" style="font:13px var(--font-num)"><text x="50" y="64">16:30</text><text x="100" y="64">16:30</text><text x="225" y="64">16:30</text></g>
</svg>
<div class="row legend"><b>Ich · 7 Tage</b><span>14.–27. Dez.</span><b>Jana · 7 Tage</b></div>
<section class="next">
<div class="date">MI<b>16</b>DEZ</div>
<div><time>16:30</time><p><b>Übergabe an Jana</b><br>Kita Sonnenblume<br>Leo und Mia</p></div>
</section>
<p class="take"><b>Mitgeben:</b> Sportbeutel, Hausschuhe</p>
<button class="photo"><svg width="25" height="25" viewBox="0 0 26 26" fill="none" stroke="currentColor" stroke-width="2"><path d="M2 9V3H8M18 3H24V9M24 17V23H18M8 23H2V17M7 8H19V18H7ZM10 12H16M10 15H14"/></svg>Foto: Brief oder Beleg</button>
<h2>Noch offen</h2>
<button class="task"><span>Jana schuldet dir</span><b>43,15 €</b></button>
<button class="task"><span>Tausch · 21. Dez.</span><span>Antwort offen</span></button>
</main>
<nav><button aria-current="page">Heute</button><button>Plan</button><button>Ausgaben</button><button>Kinder</button><button>Ich</button></nav>
</div>
```

### Bildschirm 2 Variante X: Rhythmen lesen
Die Modelle werden als direkt vergleichbare Zeitmuster angeboten, nicht in einem geöffneten Auswahlmenü innerhalb eines Formulars.

```html
<div class="s">
<style>
:where(html){--bg:#F6F8F7;--fg:#152928;--mute:#48605E;--ac:#00635F;--ac2:#A12B4D;--card:#FFF;--line:#B1C5C1;--radius:2px;--font:"Source Sans 3",Arial,sans-serif;--font-head:"Barlow Condensed","Arial Narrow",Arial,sans-serif;--font-num:"IBM Plex Mono",monospace;--onac:#FFF;--lw:1.5px}
@scope{
:scope{width:390px;height:844px;display:grid;grid-template-rows:minmax(0,1fr) auto;background:var(--bg);color:var(--fg);font:16px/1.25 var(--font)}
*{box-sizing:border-box;margin:0}
main{padding:27px 20px 12px;overflow:auto}
button{min-height:44px;min-width:44px;padding:0;border:0;background:none;color:inherit;font:inherit;border-radius:var(--radius)}
header,.row,nav{display:flex;align-items:center;justify-content:space-between}
header small,small{font-size:13px;color:var(--mute)}
.steps{display:flex;gap:5px}
.steps i{height:4px;width:23px;background:var(--line)}
.steps i:nth-child(-n+3){background:var(--fg)}
h1{font:700 34px/1.1 var(--font-head);margin:8px 0}
.models{margin:18px 0 13px;border-top:var(--lw) solid var(--line)}
.models button{display:flex;align-items:center;justify-content:space-between;width:100%;min-height:48px;border-bottom:var(--lw) solid var(--line);text-align:left;padding:0 5px}
.models svg{width:126px;height:14px;flex:none}
.models [aria-pressed=true]{background:var(--card);border-left:5px solid var(--fg);padding-left:10px;font-weight:700}
.preview{border-top:3px solid var(--fg);padding-top:9px}
.preview strong{font:600 22px var(--font-num)}
.scale{display:flex;margin:8px 0}
.scale i{width:50%;height:8px;background:var(--ac)}
.scale i+i{background:var(--ac2)}
.go{background:var(--ac);color:var(--onac);width:100%;font-weight:700;margin-top:14px;min-height:50px}
nav{border-top:var(--lw) solid var(--fg);padding:0 6px 22px}
nav button{flex:auto;font-size:13px;overflow-wrap:anywhere}
[aria-current]{font-weight:700;text-decoration:underline;text-underline-offset:6px}
}
</style>
<main>
<header><button>Zurück</button><small>Schritt 3 von 5</small><span class="steps"><i></i><i></i><i></i><i></i><i></i></span></header>
<h1>Wie wechselt ihr?</h1>
<p>Ab 14. Dez. · Ich zuerst · 16:30</p>
<section class="models">
<button><span>7 / 7</span><svg viewBox="0 0 140 14"><path fill="var(--ac)" d="M0 0H70V14H0Z"/><path fill="var(--ac2)" d="M70 0H140V14H70Z"/></svg></button>
<button><span>2-2-3</span><svg viewBox="0 0 140 14"><path fill="var(--ac)" d="M0 0H20V14H0ZM40 0H70V14H40ZM90 0H110V14H90Z"/><path fill="var(--ac2)" d="M20 0H40V14H20ZM70 0H90V14H70ZM110 0H140V14H110Z"/></svg></button>
<button aria-pressed="true"><span>2-2-5-5</span><svg viewBox="0 0 140 14"><path fill="var(--ac)" d="M0 0H20V14H0ZM40 0H90V14H40Z"/><path fill="var(--ac2)" d="M20 0H40V14H20ZM90 0H140V14H90Z"/></svg></button>
<button><span>3-4-4-3</span><svg viewBox="0 0 140 14"><path fill="var(--ac)" d="M0 0H30V14H0ZM70 0H110V14H70Z"/><path fill="var(--ac2)" d="M30 0H70V14H30ZM110 0H140V14H110Z"/></svg></button>
<button><span>Jedes 2. Wochenende</span><svg viewBox="0 0 140 14"><path fill="var(--ac)" d="M0 0H110V14H0ZM130 0H140V14H130Z"/><path fill="var(--ac2)" d="M110 0H130V14H110Z"/></svg></button>
<button><span>Nestmodell</span><small>Eltern wechseln</small></button>
<button><span>Eigener Rhythmus</span><svg viewBox="0 0 140 14"><path stroke="var(--fg)" stroke-width="2" stroke-dasharray="7 4" d="M0 7H140"/></svg></button>
</section>
<section class="preview">
<div class="row"><b>Vorschau</b><small>14.–27. Dezember</small></div>
<div class="scale"><i></i><i></i></div>
<div class="row"><span style="color:var(--ac)">Ich · 7 Tage</span><span style="color:var(--ac2)">Jana · 7 Tage</span></div>
<div class="row"><strong>50 %</strong><strong>50 %</strong></div>
<small>Gezählt nach Übernachtungen.</small>
</section>
<button class="go">Weiter zur Übergabezeit</button>
</main>
<nav><button>Heute</button><button aria-current="page">Plan</button><button>Ausgaben</button><button>Kinder</button><button>Ich</button></nav>
</div>
```

### Bildschirm 2 Variante Y: Erst sehen, dann wählen
Eine große, beschriftete Vorschau erklärt den ausgewählten Rhythmus vor der Modellwahl und ersetzt das kleine Kalenderbild am Ende eines Eingabeformulars.

```html
<div class="s">
<style>
:where(html){--bg:#F6F8F7;--fg:#152928;--mute:#48605E;--ac:#00635F;--ac2:#A12B4D;--card:#FFF;--line:#B1C5C1;--radius:2px;--font:"Source Sans 3",Arial,sans-serif;--font-head:"Barlow Condensed","Arial Narrow",Arial,sans-serif;--font-num:"IBM Plex Mono",monospace;--onac:#FFF;--lw:1.5px}
@scope{
:scope{width:390px;height:844px;display:grid;grid-template-rows:minmax(0,1fr) auto;background:var(--bg);color:var(--fg);font:16px/1.25 var(--font)}
*{box-sizing:border-box;margin:0}
main{padding:30px 20px 12px;overflow:auto}
button{min-height:44px;min-width:44px;padding:0;border:0;background:none;font:inherit;color:inherit;border-radius:var(--radius)}
header,.row,nav{display:flex;align-items:center;justify-content:space-between}
small{font-size:13px;color:var(--mute)}
h1{font:700 35px var(--font-head);margin:13px 0 0}
.visual{background:var(--card);border-top:4px solid var(--fg);margin:13px 0 18px;padding:12px}
.visual svg{width:100%;display:block;margin:11px 0 4px}
.visual strong{font:600 25px var(--font-num)}
.explain{margin:10px 0 4px}
h2{font:700 21px var(--font-head);margin-top:18px}
.choices{display:flex;gap:7px;flex-wrap:wrap;margin-top:10px}
.choices button{border:var(--lw) solid var(--line);padding:0 12px;background:var(--card)}
.choices [aria-pressed=true]{background:var(--fg);color:var(--bg);border-color:var(--fg)}
.note{margin-top:13px;display:block}
.continue{display:flex;justify-content:space-between;width:100%;align-items:center;padding:0 15px;background:var(--ac);color:var(--onac);margin-top:18px;min-height:52px;font-weight:700}
nav{border-top:var(--lw) solid var(--fg);padding:0 6px 22px}
nav button{flex:auto;font-size:13px;overflow-wrap:anywhere}
[aria-current]{font-weight:700;text-decoration:underline;text-underline-offset:6px}
}
</style>
<main>
<header><button>Zurück</button><b>Plan einrichten</b><small>3 / 5</small></header>
<h1>2-2-5-5 im Alltag</h1>
<p>14.–27. Dezember · Beginn bei mir</p>
<section class="visual">
<div class="row"><b style="color:var(--ac)">Ich</b><b style="color:var(--ac2)">Jana</b></div>
<svg viewBox="0 0 322 91">
<path fill="var(--ac)" d="M0 10H46V44H0ZM92 10H207V44H92Z"/>
<path fill="var(--ac2)" d="M46 10H92V44H46ZM207 10H322V44H207Z"/>
<path fill="var(--card)" d="M40 9H52L46 20ZM86 9H98L92 20ZM201 9H213L207 20Z"/>
<g text-anchor="middle" fill="var(--onac)" style="font:700 18px var(--font-num)"><text x="23" y="35">2</text><text x="69" y="35">2</text><text x="149" y="35">5</text><text x="264" y="35">5</text></g>
<path stroke="var(--fg)" fill="none" d="M0 49V58H46V49M46 58H92V49M92 58H207V49M207 58H321V49"/>
<g fill="var(--fg)" text-anchor="middle" style="font:13px var(--font)"><text x="23" y="77">Ich</text><text x="69" y="77">Jana</text><text x="149" y="77">Ich</text><text x="264" y="77">Jana</text></g>
</svg>
<div class="row"><strong>7 T · 50 %</strong><strong>7 T · 50 %</strong></div>
<p class="explain">Montag und Dienstag bei mir, Mittwoch und Donnerstag bei Jana. Die Wochenenden wechseln.</p>
<small>14 Tage nach Übernachtungsort gezählt.</small>
</section>
<h2>Anderen Rhythmus wählen</h2>
<section class="choices">
<button>7 / 7</button><button>2-2-3</button><button aria-pressed="true">2-2-5-5</button><button>3-4-4-3</button><button>Jedes 2. Wochenende</button><button>Nestmodell</button><button>Eigener Plan</button>
</section>
<small class="note">Beim Nestmodell bleiben die Kinder am selben Ort. Den Rhythmus legst du anschließend fest.</small>
<button class="continue"><span>Weiter · Übergabe 16:30</span><svg width="25" height="20" viewBox="0 0 25 20" fill="none" stroke="currentColor" stroke-width="2"><path d="M1 10H23M15 2L23 10L15 18"/></svg></button>
</main>
<nav><button>Heute</button><button aria-current="page">Plan</button><button>Ausgaben</button><button>Kinder</button><button>Ich</button></nav>
</div>
```

### Bildschirm 3 Variante X: Die offene Rechnung
Ein einziger Saldo mit nachvollziehbarer Rechnung und getrennten abgeschlossenen Posten ersetzt die doppelte Saldoanzeige, Reiter und chronologische Verwaltungstabelle.

```html
<div class="s">
<style>
:where(html){--bg:#F6F8F7;--fg:#152928;--mute:#48605E;--ac:#00635F;--ac2:#A12B4D;--card:#FFF;--line:#B1C5C1;--radius:2px;--font:"Source Sans 3",Arial,sans-serif;--font-head:"Barlow Condensed","Arial Narrow",Arial,sans-serif;--font-num:"IBM Plex Mono",monospace;--onac:#FFF;--lw:1.5px}
@scope{
:scope{width:390px;height:844px;display:grid;grid-template-rows:minmax(0,1fr) auto;background:var(--bg);color:var(--fg);font:16px/1.25 var(--font)}
*{box-sizing:border-box;margin:0}
main{overflow:auto;padding:36px 20px 12px}
button{font:inherit;color:inherit;background:none;border:0;min-height:44px;min-width:44px;padding:0;text-align:left;border-radius:var(--radius)}
header,.row,nav{display:flex;align-items:center;justify-content:space-between}
h1{font:700 30px var(--font-head)}
small{font-size:13px;color:var(--mute)}
.saldo{margin:24px 0 20px}
.saldo strong{display:block;font:600 48px/1.2 var(--font-num);letter-spacing:-2px}
.axis{display:block;width:100%;margin:4px 0}
h2{font:700 22px var(--font-head);margin:19px 0 5px}
.entry{display:flex;align-items:center;justify-content:space-between;width:100%;border-top:var(--lw) solid var(--line);padding:10px 0;gap:8px}
.entry small{display:block;margin-top:3px}
.entry span:last-child{text-align:right;flex:none}
.money{font:600 17px var(--font-num)}
.sum{padding:10px 0;border-top:3px double var(--fg)}
.actions{display:flex;gap:13px;margin-top:17px}
.actions button{display:flex;gap:9px;align-items:center;justify-content:center;flex:1;min-height:52px;border:var(--lw) solid var(--fg)}
.actions button:first-child{background:var(--ac);color:var(--onac);border-color:var(--ac);font-weight:700}
nav{border-top:var(--lw) solid var(--fg);padding:0 6px 22px}
nav button{flex:auto;text-align:center;font-size:13px;overflow-wrap:anywhere}
[aria-current]{font-weight:700;text-decoration:underline;text-underline-offset:6px}
}
</style>
<main>
<header><h1>Ausgaben</h1><button>Dezember 2026</button></header>
<section class="saldo">
<p>Jana schuldet dir</p>
<strong>43,15 €</strong>
<svg class="axis" viewBox="0 0 350 29" fill="none" stroke-width="2">
<path stroke="var(--ac)" d="M0 5V22M0 14H175"/>
<path stroke="var(--ac2)" d="M350 5V22M175 14H350"/>
<path stroke="var(--fg)" d="M220 6L207 14L220 22M207 14H254M175 2V26"/>
</svg>
<div class="row"><b style="color:var(--ac)">Ich</b><small>Offener Saldo</small><b style="color:var(--ac2)">Jana</b></div>
</section>
<h2>So setzt er sich zusammen</h2>
<button class="entry">
<span><b>Winterjacke · Leo</b><small>14.12. · 59,90 € · 50/50</small></span>
<span><b class="money">29,95 €</b><small>Offen</small></span>
</button>
<button class="entry">
<span><b>Schwimmkurs · Leo</b><small>10.12. · 26,40 € · 50/50</small></span>
<span><b class="money">13,20 €</b><small>Offen</small></span>
</button>
<div class="row sum"><b>2 offene Anteile</b><b class="money">43,15 €</b></div>
<h2>Nicht im Saldo</h2>
<button class="entry"><span><b>Kita Dezember</b><small>182,00 € · Jana zahlt</small></span><span>Bezahlt<small>01.12.</small></span></button>
<button class="entry"><span><b>Brille · Mia</b><small>120,00 €</small></span><span>Abgelehnt<small>12.12.</small></span></button>
<div class="actions">
<button><svg width="25" height="25" viewBox="0 0 26 26" fill="none" stroke="currentColor" stroke-width="2"><path d="M2 8H7L10 4H16L19 8H24V22H2ZM8 15A5 5 0 1 0 18 15A5 5 0 1 0 8 15"/></svg>Belegfoto</button>
<button>Von Hand</button>
</div>
</main>
<nav><button>Heute</button><button>Plan</button><button aria-current="page">Ausgaben</button><button>Kinder</button><button>Ich</button></nav>
</div>
```

### Bildschirm 3 Variante Y: Vom Anteil zum Saldo
Die beiden offenen Anteile werden proportional als gemeinsame Rechnung dargestellt, während bereits bearbeitete Ausgaben räumlich vom offenen Betrag getrennt bleiben.

```html
<div class="s">
<style>
:where(html){--bg:#F6F8F7;--fg:#152928;--mute:#48605E;--ac:#00635F;--ac2:#A12B4D;--card:#FFF;--line:#B1C5C1;--radius:2px;--font:"Source Sans 3",Arial,sans-serif;--font-head:"Barlow Condensed","Arial Narrow",Arial,sans-serif;--font-num:"IBM Plex Mono",monospace;--onac:#FFF;--lw:1.5px}
@scope{
:scope{width:390px;height:844px;display:grid;grid-template-rows:minmax(0,1fr) auto;background:var(--bg);color:var(--fg);font:16px/1.25 var(--font)}
*{box-sizing:border-box;margin:0}
main{padding:34px 20px 12px;overflow:auto}
button{font:inherit;color:inherit;background:none;border:0;min-width:44px;min-height:44px;padding:0;border-radius:var(--radius)}
header,.row,nav{display:flex;justify-content:space-between;align-items:center}
h1{font:700 32px var(--font-head)}
small{font-size:13px;color:var(--mute)}
.snap{display:flex;align-items:center;gap:8px;color:var(--ac);font-weight:bold}
.total{background:var(--card);padding:18px 15px;margin:16px 0;border-bottom:4px solid var(--fg)}
.total strong{display:block;font:600 44px/1.25 var(--font-num)}
.total svg{width:100%;display:block;margin:12px 0 4px}
.total small{display:block;margin-top:10px}
h2{font:700 22px var(--font-head);margin:19px 0 7px}
.item{display:grid;grid-template-columns:1fr auto;align-items:center;text-align:left;width:100%;padding:11px 0;border-bottom:var(--lw) solid var(--line);gap:4px}
.item strong{font:600 17px var(--font-num)}
.item span:last-child{text-align:right}
.closed{display:flex;gap:13px;align-items:stretch;margin-top:13px}
.closed i{width:4px;background:var(--line)}
.closed button{flex:1;text-align:left}
.closed small{display:block;margin-top:3px}
.manual{margin-top:17px;border-bottom:2px solid var(--fg);font-weight:700}
nav{border-top:var(--lw) solid var(--fg);padding:0 6px 22px}
nav button{flex:auto;font-size:13px;overflow-wrap:anywhere}
[aria-current]{font-weight:700;text-decoration:underline;text-underline-offset:6px}
}
</style>
<main>
<header><h1>Ausgaben</h1><button class="snap"><svg width="24" height="26" viewBox="0 0 24 26" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 2H21V23L17 20L12 23L7 20L3 23ZM7 7H17M7 11H17M7 15H13"/></svg>Belegfoto</button></header>
<section class="total">
<p>Jana schuldet dir</p>
<strong>43,15 €</strong>
<svg viewBox="0 0 320 56">
<path fill="var(--fg)" d="M0 0H221V16H0Z"/>
<path fill="var(--mute)" d="M224 0H320V16H224Z"/>
<path stroke="var(--fg)" fill="none" d="M0 19V27H221V19M224 19V27H319V19"/>
<g fill="var(--fg)" text-anchor="middle" style="font:13px var(--font-num)"><text x="110" y="46">29,95 €</text><text x="272" y="46">13,20 €</text></g>
</svg>
<small>Dezember 2026 · 2 offene Anteile</small>
</section>
<h2>Offen</h2>
<button class="item"><b>Winterjacke · Leo</b><strong>29,95 €</strong><small>14.12. · Gesamt 59,90 €</small><span>50/50</span></button>
<button class="item"><b>Schwimmkurs · Leo</b><strong>13,20 €</strong><small>10.12. · Gesamt 26,40 €</small><span>50/50</span></button>
<h2>Außerhalb der Rechnung</h2>
<section class="closed"><i></i><button><div class="row"><b>Kita Dezember</b><span>182,00 €</span></div><small>Jana zahlt · Bezahlt am 01.12.</small></button></section>
<section class="closed"><i></i><button><div class="row"><b>Brille · Mia</b><span>120,00 €</span></div><small>Abgelehnt am 12.12.</small></button></section>
<button class="manual">Ausgabe von Hand erfassen</button>
</main>
<nav><button>Heute</button><button>Plan</button><button aria-current="page">Ausgaben</button><button>Kinder</button><button>Ich</button></nav>
</div>
```

### Bildschirm 4 Variante X: Drei Vorschläge
Statt einen einzelnen Termin über zahlreiche Formularfelder anzulegen, prüft der Nutzer drei erkannte Termine gemeinsam und übernimmt nur seine Auswahl.

```html
<div class="s">
<style>
:where(html){--bg:#F6F8F7;--fg:#152928;--mute:#48605E;--ac:#00635F;--ac2:#A12B4D;--card:#FFF;--line:#B1C5C1;--radius:2px;--font:"Source Sans 3",Arial,sans-serif;--font-head:"Barlow Condensed","Arial Narrow",Arial,sans-serif;--font-num:"IBM Plex Mono",monospace;--onac:#FFF;--lw:1.5px}
@scope{
:scope{width:390px;height:844px;display:grid;grid-template-rows:minmax(0,1fr) auto;background:var(--bg);color:var(--fg);font:16px/1.25 var(--font)}
*{box-sizing:border-box;margin:0}
main{padding:29px 20px 12px;overflow:auto}
button{font:inherit;color:inherit;background:none;border:0;padding:0;min-height:44px;min-width:44px;border-radius:var(--radius)}
header,.row,nav{display:flex;justify-content:space-between;align-items:center}
small{font-size:13px;color:var(--mute)}
.intro{display:flex;gap:16px;align-items:center;margin:19px 0 7px}
.intro strong{font:600 65px/1 var(--font-num);color:var(--ac)}
h1{font:700 31px/1.05 var(--font-head)}
.lead{margin-bottom:23px}
article{border-top:var(--lw) solid var(--line);padding:13px 0 8px;display:grid;grid-template-columns:44px 1fr;gap:5px}
article:first-of-type{border-top:3px solid var(--fg)}
.check{align-self:start;display:flex;align-items:center;justify-content:flex-start}
.check svg{width:27px;height:27px}
h2{font:700 23px var(--font-head)}
.change{font-weight:700;text-decoration:underline;text-underline-offset:4px}
.uncertain{display:flex;align-items:center;gap:7px;border-left:3px solid var(--fg);padding:7px 9px;background:var(--card);margin:9px 0 1px}
.uncertain b{font-family:var(--font-num)}
.go{width:100%;background:var(--ac);color:var(--onac);font-weight:bold;margin-top:18px;min-height:54px}
.foot{display:block;margin-top:11px}
nav{border-top:var(--lw) solid var(--fg);padding:0 6px 22px}
nav button{flex:auto;font-size:13px;overflow-wrap:anywhere}
[aria-current]{font-weight:700;text-decoration:underline;text-underline-offset:6px}
}
</style>
<main>
<header><button>Abbrechen</button><small>Elternbrief · Foto 1</small></header>
<section class="intro"><strong>3</strong><h1>Termine<br>erkannt</h1></section>
<p class="lead">Prüfe die Angaben aus dem Brief. Nichts ist bisher eingetragen.</p>
<article>
<button class="check" aria-pressed="false" aria-label="Elternabend nicht ausgewählt"><svg viewBox="0 0 28 28"><path d="M3 3H25V25H3Z" fill="none" stroke="var(--fg)" stroke-width="2"/></svg></button>
<section>
<small>DO · 7. JANUAR 2027</small>
<h2>Elternabend</h2>
<div class="uncertain"><b>19:00 ?</b><span>Uhrzeit unsicher</span></div>
<div class="row"><small>Bitte im Brief prüfen</small><button class="change">Ändern</button></div>
</section>
</article>
<article>
<button class="check" aria-pressed="true" aria-label="Schulfrei ausgewählt"><svg viewBox="0 0 28 28"><path d="M3 3H25V25H3Z" fill="var(--ac)"/><path d="M7 14L12 19L21 9" stroke="var(--onac)" stroke-width="2.5" fill="none"/></svg></button>
<section><small>FR · 22. JANUAR 2027</small><h2>Schulfrei</h2><div class="row"><span>Ganztägig</span><button class="change">Ändern</button></div></section>
</article>
<article>
<button class="check" aria-pressed="true" aria-label="Ausflug ausgewählt"><svg viewBox="0 0 28 28"><path d="M3 3H25V25H3Z" fill="var(--ac)"/><path d="M7 14L12 19L21 9" stroke="var(--onac)" stroke-width="2.5" fill="none"/></svg></button>
<section><small>DI · 2. FEBRUAR 2027</small><h2>Ausflug Tierpark</h2><div class="row"><span>8 € mitgeben</span><button class="change">Ändern</button></div></section>
</article>
<button class="go">2 Termine übernehmen</button>
<small class="foot">Der Elternabend bleibt zunächst unberücksichtigt.</small>
</main>
<nav><button aria-current="page">Heute</button><button>Plan</button><button>Ausgaben</button><button>Kinder</button><button>Ich</button></nav>
</div>
```

### Bildschirm 4 Variante Y: Die Prüfstelle
Eine einzige unsichere Angabe erhält eine eigene Korrekturfläche, während die übrigen erkannten Termine in einer kompakten Übernahmeliste stehen.

```html
<div class="s">
<style>
:where(html){--bg:#F6F8F7;--fg:#152928;--mute:#48605E;--ac:#00635F;--ac2:#A12B4D;--card:#FFF;--line:#B1C5C1;--radius:2px;--font:"Source Sans 3",Arial,sans-serif;--font-head:"Barlow Condensed","Arial Narrow",Arial,sans-serif;--font-num:"IBM Plex Mono",monospace;--onac:#FFF;--lw:1.5px}
@scope{
:scope{width:390px;height:844px;display:grid;grid-template-rows:minmax(0,1fr) auto;background:var(--bg);color:var(--fg);font:16px/1.25 var(--font)}
*{box-sizing:border-box;margin:0}
main{padding:28px 20px 12px;overflow:auto}
button{min-width:44px;min-height:44px;border:0;background:none;color:inherit;font:inherit;padding:0;border-radius:var(--radius)}
header,.row,nav{display:flex;justify-content:space-between;align-items:center}
small{font-size:13px;color:var(--mute)}
h1{font:700 33px/1.1 var(--font-head);margin:16px 0 8px}
.focus{background:var(--card);padding:16px;border-top:4px solid var(--fg);margin:20px 0 23px}
.focus h2{font:700 24px var(--font-head)}
.time{display:flex;align-items:center;gap:13px;margin:13px 0}
.time strong{font:600 38px var(--font-num);border-bottom:3px dotted var(--fg)}
.time span{font-weight:700}
.actions{display:flex;gap:10px;margin-top:15px}
.actions button{padding:0 9px;border:var(--lw) solid var(--fg);flex:1}
.actions button:last-child{background:var(--fg);color:var(--bg)}
h2{font:700 22px var(--font-head)}
.entry{display:grid;grid-template-columns:44px 1fr auto;align-items:center;gap:5px;border-bottom:var(--lw) solid var(--line);padding:10px 0}
.entry small{display:block;margin-bottom:3px}
.entry button:first-child{text-align:left}
.entry button:last-child{text-decoration:underline;text-underline-offset:4px}
.go{display:block;width:100%;background:var(--ac);color:var(--onac);min-height:53px;font-weight:700;margin:21px 0 8px}
nav{border-top:var(--lw) solid var(--fg);padding:0 6px 22px}
nav button{flex:auto;font-size:13px;overflow-wrap:anywhere}
[aria-current]{font-weight:700;text-decoration:underline;text-underline-offset:6px}
}
</style>
<main>
<header><button>Abbrechen</button><button>Original ansehen</button></header>
<h1>Eine Uhrzeit prüfen</h1>
<p>3 Termine aus dem Elternbrief erkannt.</p>
<section class="focus">
<small>DO · 7. JANUAR 2027</small>
<h2>Elternabend</h2>
<div class="time"><strong>19:00</strong><span>Unsicher</span></div>
<p>Stimmt die Uhrzeit mit dem Brief überein?</p>
<div class="actions"><button>Zeit ändern</button><button>Bestätigen</button></div>
</section>
<h2>Zur Übernahme ausgewählt</h2>
<section class="entry">
<button aria-pressed="true" aria-label="Schulfrei abwählen"><svg width="26" height="26" viewBox="0 0 26 26"><path fill="var(--ac)" d="M2 2H24V24H2Z"/><path d="M6 13L11 18L20 8" fill="none" stroke="var(--onac)" stroke-width="2.5"/></svg></button>
<p><small>FR · 22. JAN. 2027</small><b>Schulfrei</b><br>Ganztägig</p><button>Ändern</button>
</section>
<section class="entry">
<button aria-pressed="true" aria-label="Ausflug abwählen"><svg width="26" height="26" viewBox="0 0 26 26"><path fill="var(--ac)" d="M2 2H24V24H2Z"/><path d="M6 13L11 18L20 8" fill="none" stroke="var(--onac)" stroke-width="2.5"/></svg></button>
<p><small>DI · 2. FEB. 2027</small><b>Ausflug Tierpark</b><br>8 € mitgeben</p><button>Ändern</button>
</section>
<button class="go">Nur diese 2 übernehmen</button>
<small>Ohne Bestätigung wird der Elternabend nicht eingetragen.</small>
</main>
<nav><button aria-current="page">Heute</button><button>Plan</button><button>Ausgaben</button><button>Kinder</button><button>Ich</button></nav>
</div>
```

### Bildschirm 5 Variante X: Was man sofort wissen muss
Anstelle eines Rasters aus zehn Kategorien erscheinen Allergie, medizinische Angaben, Betreuung und Kontakte direkt auf dem geöffneten Kinderblatt.

```html
<div class="s">
<style>
:where(html){--bg:#F6F8F7;--fg:#152928;--mute:#48605E;--ac:#00635F;--ac2:#A12B4D;--card:#FFF;--line:#B1C5C1;--radius:2px;--font:"Source Sans 3",Arial,sans-serif;--font-head:"Barlow Condensed","Arial Narrow",Arial,sans-serif;--font-num:"IBM Plex Mono",monospace;--onac:#FFF;--lw:1.5px}
@scope{
:scope{width:390px;height:844px;display:grid;grid-template-rows:minmax(0,1fr) auto;background:var(--bg);color:var(--fg);font:16px/1.25 var(--font)}
*{box-sizing:border-box;margin:0}
main{padding:32px 20px 12px;overflow:auto}
button{font:inherit;color:inherit;background:none;border:0;min-width:44px;min-height:44px;padding:0;border-radius:var(--radius)}
header,.row,nav{display:flex;justify-content:space-between;align-items:center}
small{font-size:13px;color:var(--mute)}
header button{font-weight:700}
h1{font:700 44px var(--font-head)}
h1 span{font:400 17px var(--font)}
.important{background:var(--fg);color:var(--bg);padding:15px 16px;margin:18px 0 23px}
.important b{font:700 27px var(--font-head);display:block;margin:5px 0}
.important span{font-size:13px;letter-spacing:1px}
h2{font:700 23px var(--font-head);margin:19px 0 4px}
.detail{display:grid;grid-template-columns:112px 1fr;align-items:center;min-height:48px;border-bottom:var(--lw) solid var(--line);gap:7px}
.detail span:first-child{color:var(--mute)}
.sizes{display:flex;align-items:end;gap:30px;border-top:var(--lw) solid var(--line);padding-top:10px}
.sizes b{font:600 31px var(--font-num);display:block}
.person{display:flex;width:100%;justify-content:space-between;align-items:center;border-top:var(--lw) solid var(--line);text-align:left;min-height:50px}
.person svg{width:25px;height:25px;color:var(--ac)}
nav{border-top:var(--lw) solid var(--fg);padding:0 6px 22px}
nav button{flex:auto;font-size:13px;overflow-wrap:anywhere}
[aria-current]{font-weight:700;text-decoration:underline;text-underline-offset:6px}
}
</style>
<main>
<header><button>Zu Leo</button><small>KINDER · 2 VON 2</small><button>Bearbeiten</button></header>
<h1>Mia <span>5 Jahre</span></h1>
<section class="important">
<span>ALLERGIE</span>
<b>Erdnuss-Allergie</b>
<p>Medikamente: keine Angabe</p>
</section>
<h2>Gesundheit und Betreuung</h2>
<div class="detail"><span>Ärztin</span><b>Dr. Aylin Kaya</b></div>
<div class="detail"><span>Praxis</span><span>Kinderarztpraxis am Park</span></div>
<div class="detail"><span>Kita</span><b>Sonnenblume</b></div>
<h2>Größen</h2>
<section class="sizes">
<p><small>Schuhe</small><b>28</b></p>
<p><small>Kleidung</small><b>110</b></p>
<svg width="123" height="42" viewBox="0 0 123 42" fill="none" stroke="var(--mute)" stroke-width="1.5"><path d="M1 33H122M2 33V8M14 33V23M26 33V17M38 33V23M50 33V8M62 33V23M74 33V17M86 33V23M98 33V8M110 33V23M122 33V17"/></svg>
</section>
<h2>Notfallkontakte</h2>
<button class="person" aria-label="Kontakt Jana öffnen"><span><b>Jana</b> · Mutter</span><svg viewBox="0 0 26 26" fill="none" stroke="currentColor" stroke-width="2"><path d="M6 3L11 8L8 12Q10 16 14 18L18 15L23 20L20 23Q6 21 3 6Z"/></svg></button>
<button class="person" aria-label="Kontakt Kai öffnen"><span><b>Kai</b> · Onkel</span><svg viewBox="0 0 26 26" fill="none" stroke="currentColor" stroke-width="2"><path d="M6 3L11 8L8 12Q10 16 14 18L18 15L23 20L20 23Q6 21 3 6Z"/></svg></button>
</main>
<nav><button>Heute</button><button>Plan</button><button>Ausgaben</button><button aria-current="page">Kinder</button><button>Ich</button></nav>
</div>
```

### Bildschirm 5 Variante Y: Das persönliche Register
Ein seitlich gegliedertes Register ordnet die Informationen nach konkreten Alltagssituationen und zeigt die tatsächlichen Werte statt der Namen weiterer Untermenüs.

```html
<div class="s">
<style>
:where(html){--bg:#F6F8F7;--fg:#152928;--mute:#48605E;--ac:#00635F;--ac2:#A12B4D;--card:#FFF;--line:#B1C5C1;--radius:2px;--font:"Source Sans 3",Arial,sans-serif;--font-head:"Barlow Condensed","Arial Narrow",Arial,sans-serif;--font-num:"IBM Plex Mono",monospace;--onac:#FFF;--lw:1.5px}
@scope{
:scope{width:390px;height:844px;display:grid;grid-template-rows:minmax(0,1fr) auto;background:var(--bg);color:var(--fg);font:16px/1.25 var(--font)}
*{box-sizing:border-box;margin:0}
main{padding:34px 20px 12px;overflow:auto}
button{font:inherit;color:inherit;background:none;border:0;min-width:44px;min-height:44px;padding:0;border-radius:var(--radius)}
header,.row,nav{display:flex;align-items:center;justify-content:space-between}
small{font-size:13px;color:var(--mute)}
header{border-bottom:var(--lw) solid var(--fg)}
header button:first-child{font-weight:700}
h1{font:700 42px/1.2 var(--font-head)}
.name{margin:18px 0 21px}
.name b{font:600 25px var(--font-num)}
.group{display:grid;grid-template-columns:94px 1fr;gap:14px;padding:17px 0;border-top:var(--lw) solid var(--line)}
.group>small{font-weight:700;letter-spacing:.5px}
.group h2{font:700 22px/1.15 var(--font-head);margin-bottom:9px}
.group p+p{margin-top:8px}
.health{border-top:4px solid var(--fg)}
.health h2{font-size:25px}
.group section{min-width:0}
.num{font:600 28px var(--font-num)}
.contact{display:flex;align-items:center;gap:10px;text-align:left;width:100%}
.contact svg{width:22px;height:22px;flex:none}
.edit{margin-top:8px;padding:0 16px;border:var(--lw) solid var(--fg);font-weight:700}
nav{border-top:var(--lw) solid var(--fg);padding:0 6px 22px}
nav button{flex:auto;font-size:13px;overflow-wrap:anywhere}
[aria-current]{font-weight:700;text-decoration:underline;text-underline-offset:6px}
}
</style>
<main>
<header><button>Meine Kinder</button><button>Leo anzeigen</button></header>
<section class="row name"><h1>Mia</h1><b>5 Jahre</b></section>
<article class="group health">
<small>MEDIZIN</small>
<section>
<h2>Erdnuss-Allergie</h2>
<p><small>Ärztin</small><br>Dr. Aylin Kaya</p>
<p><small>Medikamente</small><br>Keine Angabe</p>
</section>
</article>
<article class="group">
<small>ALLTAG</small>
<section><h2>Kita Sonnenblume</h2><p>Kindertagesstätte</p></section>
</article>
<article class="group">
<small>ANZIEHEN</small>
<section>
<div class="row"><p>Schuhe</p><b class="num">28</b></div>
<div class="row"><p>Kleidung</p><b class="num">110</b></div>
<svg width="100%" height="22" viewBox="0 0 228 22" fill="none" stroke="var(--mute)" stroke-width="1.5"><path d="M1 18H227M1 18V2M23 18V10M45 18V10M67 18V2M89 18V10M111 18V10M133 18V2M155 18V10M177 18V10M199 18V2M221 18V10"/></svg>
</section>
</article>
<article class="group">
<small>NOTFALL</small>
<section>
<button class="contact"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M5 2L10 7L7 11Q9 15 13 17L17 14L22 19L19 22Q5 20 2 5Z"/></svg><span><b>Jana</b> · Mutter</span></button>
<button class="contact"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M5 2L10 7L7 11Q9 15 13 17L17 14L22 19L19 22Q5 20 2 5Z"/></svg><span><b>Kai</b> · Onkel</span></button>
</section>
</article>
<button class="edit">Mias Angaben bearbeiten</button>
</main>
<nav><button>Heute</button><button>Plan</button><button>Ausgaben</button><button aria-current="page">Kinder</button><button>Ich</button></nav>
</div>
```

### Bildschirm 6 Variante X: Erst die Vorschau
Der Nutzer sieht bereits vor dem Teilen den entstehenden Bericht mit Zeitraum und Inhalt, statt zunächst eine lange Liste von Berichtstypen und Filtern auszufüllen.

```html
<div class="s">
<style>
:where(html){--bg:#F6F8F7;--fg:#152928;--mute:#48605E;--ac:#00635F;--ac2:#A12B4D;--card:#FFF;--line:#B1C5C1;--radius:2px;--font:"Source Sans 3",Arial,sans-serif;--font-head:"Barlow Condensed","Arial Narrow",Arial,sans-serif;--font-num:"IBM Plex Mono",monospace;--onac:#FFF;--lw:1.5px}
@scope{
:scope{width:390px;height:844px;display:grid;grid-template-rows:minmax(0,1fr) auto;background:var(--bg);color:var(--fg);font:16px/1.25 var(--font)}
*{box-sizing:border-box;margin:0}
main{padding:28px 20px 12px;overflow:auto}
button{font:inherit;color:inherit;background:none;border:0;min-width:44px;min-height:44px;padding:0;border-radius:var(--radius)}
header,.row,nav{display:flex;justify-content:space-between;align-items:center}
small{font-size:13px;color:var(--mute)}
h1{font:700 33px var(--font-head);margin:10px 0}
.period{width:100%;display:flex;align-items:center;justify-content:space-between;border-bottom:var(--lw) solid var(--fg)}
.options{display:flex;gap:14px;flex-wrap:wrap;margin:4px 0 12px}
.options button{display:flex;gap:6px;align-items:center}
.options svg{width:21px;height:21px}
.paper{background:var(--card);border:var(--lw) solid var(--line);padding:16px;margin:7px 0 17px}
.paper h2{font:700 23px var(--font-head);margin:6px 0}
.paper p{margin:8px 0}
.paper hr{border:0;border-top:var(--lw) solid var(--line);margin:12px 0}
.hash{font:13px var(--font-num)}
.formats{display:flex;border-bottom:var(--lw) solid var(--line)}
.formats button{flex:1}
.formats [aria-pressed=true]{border-bottom:4px solid var(--fg);font-weight:700}
.privacy{margin:16px 0 10px}
.share{background:var(--ac);color:var(--onac);display:flex;gap:12px;justify-content:center;align-items:center;width:100%;min-height:52px;font-weight:700}
nav{border-top:var(--lw) solid var(--fg);padding:0 6px 22px}
nav button{flex:auto;font-size:13px;overflow-wrap:anywhere}
[aria-current]{font-weight:700;text-decoration:underline;text-underline-offset:6px}
}
</style>
<main>
<header><button>Zurück</button><small>ICH / BERICHTE</small></header>
<h1>Bericht zusammenstellen</h1>
<button class="period"><b>01.–15. Dezember 2026</b><span>Ändern</span></button>
<section class="options">
<button aria-pressed="true"><svg viewBox="0 0 22 22"><path fill="var(--ac)" d="M1 1H21V21H1Z"/><path d="M5 11L9 15L17 6" fill="none" stroke="var(--onac)" stroke-width="2"/></svg>Plan</button>
<button aria-pressed="true"><svg viewBox="0 0 22 22"><path fill="var(--ac)" d="M1 1H21V21H1Z"/><path d="M5 11L9 15L17 6" fill="none" stroke="var(--onac)" stroke-width="2"/></svg>Ausgaben</button>
<button aria-pressed="false"><svg viewBox="0 0 22 22"><path d="M2 2H20V20H2Z" fill="none" stroke="var(--fg)" stroke-width="2"/></svg>Notizen</button>
</section>
<div class="row"><b>Vorschau</b><small>Seite 1 von 2</small></div>
<article class="paper">
<small>01.12.–15.12.2026</small>
<h2>Leo und Mia</h2>
<p><b>Betreuungsplan</b><br>14.–15.12. · bei mir</p>
<p><b>Erfasste Ausgaben</b><br>2 offene Anteile · 43,15 €</p>
<hr>
<small>Prüfsumme je Seite · Beispiel, gekürzt</small>
<p class="hash">SHA-256 · 81C4…A92F</p>
</article>
<section class="formats"><button aria-pressed="true">PDF</button><button>.ics · Plan</button><button>Text</button></section>
<p class="privacy">Nur du entscheidest, wer ihn bekommt.</p>
<button class="share"><svg width="25" height="26" viewBox="0 0 25 26" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 17V2M5 9L12 2L19 9M7 13H2V24H23V13H18"/></svg>PDF im Teilen-Menü öffnen</button>
</main>
<nav><button>Heute</button><button>Plan</button><button>Ausgaben</button><button>Kinder</button><button aria-current="page">Ich</button></nav>
</div>
```

### Bildschirm 6 Variante Y: Inhalt und Ausgabe
Drei unterschiedliche Exportwege werden vor der Zusammenstellung erklärt, wobei eine offene Inhaltsübersicht die lange Auswahl aus gegenseitig ausschließenden Berichtsarten ersetzt.

```html
<div class="s">
<style>
:where(html){--bg:#F6F8F7;--fg:#152928;--mute:#48605E;--ac:#00635F;--ac2:#A12B4D;--card:#FFF;--line:#B1C5C1;--radius:2px;--font:"Source Sans 3",Arial,sans-serif;--font-head:"Barlow Condensed","Arial Narrow",Arial,sans-serif;--font-num:"IBM Plex Mono",monospace;--onac:#FFF;--lw:1.5px}
@scope{
:scope{width:390px;height:844px;display:grid;grid-template-rows:minmax(0,1fr) auto;background:var(--bg);color:var(--fg);font:16px/1.25 var(--font)}
*{box-sizing:border-box;margin:0}
main{padding:32px 20px 12px;overflow:auto}
button{font:inherit;color:inherit;background:none;border:0;min-height:44px;min-width:44px;padding:0;border-radius:var(--radius)}
header,.row,nav{display:flex;align-items:center;justify-content:space-between}
small{font-size:13px;color:var(--mute)}
h1{font:700 34px/1.1 var(--font-head);margin:12px 0 17px}
.kind{display:grid;grid-template-columns:78px 1fr;gap:12px;text-align:left;align-items:center;width:100%;padding:7px 10px;min-height:54px;border-left:4px solid var(--line)}
.kind b{font:600 19px var(--font-num)}
.kind[aria-pressed=true]{border-color:var(--ac);background:var(--card)}
.kind small{display:block}
h2{font:700 22px var(--font-head);margin:18px 0 5px}
.date{border-bottom:var(--lw) solid var(--fg);width:100%;text-align:left;font-weight:700}
.content{display:flex;gap:18px;flex-wrap:wrap}
.content button{border-bottom:var(--lw) solid var(--line)}
.content [aria-pressed=true]{font-weight:bold;border-bottom:4px solid var(--fg)}
.preview{margin:16px 0;padding:12px 0 12px 14px;border-left:3px solid var(--fg)}
.preview p{margin:7px 0}
.preview code{font:13px var(--font-num)}
.privacy{margin:14px 0}
.share{display:flex;justify-content:space-between;align-items:center;padding:0 15px;background:var(--ac);color:var(--onac);min-height:52px;width:100%;font-weight:700}
nav{border-top:var(--lw) solid var(--fg);padding:0 6px 22px}
nav button{flex:auto;font-size:13px;overflow-wrap:anywhere}
[aria-current]{font-weight:700;text-decoration:underline;text-underline-offset:6px}
}
</style>
<main>
<header><button>Zurück</button><small>BERICHTE UND EXPORT</small></header>
<h1>Was möchtest du teilen?</h1>
<button class="kind" aria-pressed="true"><b>PDF</b><span>Lesbarer Bericht<small>Mit Prüfsumme je Seite</small></span></button>
<button class="kind"><b>.ics</b><span>Kalenderdatei<small>Nur Termine aus dem Plan</small></span></button>
<button class="kind"><b>Text</b><span>Kurze Zusammenfassung<small>Zum manuellen Weitergeben</small></span></button>
<h2>Zeitraum</h2>
<button class="date">01.12.2026 – 15.12.2026</button>
<h2>Bereiche</h2>
<section class="content"><button aria-pressed="true">Plan</button><button aria-pressed="true">Ausgaben</button><button aria-pressed="false">Notizen</button></section>
<section class="preview">
<div class="row"><b>PDF-Vorschau</b><small>Seite 1 / 2</small></div>
<p>Leo und Mia · Dezember 2026<br>14.–15.12. · bei mir<br>Offene Anteile: 43,15 €</p>
<small>Prüfsumme · Beispiel, gekürzt</small><br>
<code>SHA-256 · 81C4…A92F</code>
</section>
<p class="privacy">Nur du entscheidest, wer ihn bekommt.</p>
<button class="share"><span>Teilen-Menü öffnen</span><svg width="26" height="26" viewBox="0 0 26 26" fill="none" stroke="currentColor" stroke-width="2"><path d="M13 17V2M6 9L13 2L20 9M8 13H3V24H23V13H18"/></svg></button>
</main>
<nav><button>Heute</button><button>Plan</button><button>Ausgaben</button><button>Kinder</button><button aria-current="page">Ich</button></nav>
</div>
```

### Bildschirm 7 Variante X: Mein Gerät
An die Stelle eines Benutzerkontos treten der lokale Speicherort, direkt sichtbare Spracheinstellungen und die Kontrolle über die eigenen Daten.

```html
<div class="s">
<style>
:where(html){--bg:#F6F8F7;--fg:#152928;--mute:#48605E;--ac:#00635F;--ac2:#A12B4D;--card:#FFF;--line:#B1C5C1;--radius:2px;--font:"Source Sans 3",Arial,sans-serif;--font-head:"Barlow Condensed","Arial Narrow",Arial,sans-serif;--font-num:"IBM Plex Mono",monospace;--onac:#FFF;--lw:1.5px}
@scope{
:scope{width:390px;height:844px;display:grid;grid-template-rows:minmax(0,1fr) auto;background:var(--bg);color:var(--fg);font:16px/1.25 var(--font)}
*{box-sizing:border-box;margin:0}
main{padding:33px 20px 12px;overflow:auto}
button{font:inherit;color:inherit;background:none;border:0;min-height:44px;min-width:44px;padding:0;border-radius:var(--radius)}
header,.row,nav{display:flex;align-items:center;justify-content:space-between}
h1{font:700 38px var(--font-head)}
small{font-size:13px;color:var(--mute)}
.device{display:flex;gap:16px;align-items:center;margin:15px 0 18px;border-bottom:3px solid var(--fg);padding-bottom:15px}
.device svg{width:44px;height:50px;flex:none;color:var(--ac)}
.device small{display:block;margin-top:4px}
h2{font:700 22px var(--font-head);margin:15px 0 3px}
.setting{display:flex;width:100%;align-items:center;justify-content:space-between;text-align:left;gap:10px;border-bottom:var(--lw) solid var(--line);min-height:48px}
.setting b{color:var(--ac)}
.language{display:flex;flex-wrap:wrap;justify-content:space-between}
.language button{font:600 15px var(--font-num);min-width:44px;flex:1 0 25%}
.language button:first-child{flex-basis:100%;text-align:left;font:700 16px var(--font);display:flex;align-items:center;gap:10px}
.language button:first-child svg{color:var(--ac)}
.delete{margin-top:12px;font-weight:700;text-decoration:underline;text-underline-offset:4px}
nav{border-top:var(--lw) solid var(--fg);padding:0 6px 22px}
nav button{flex:auto;font-size:13px;overflow-wrap:anywhere}
[aria-current]{font-weight:700;text-decoration:underline;text-underline-offset:6px}
}
</style>
<main>
<header><h1>Ich</h1><button>Hilfe</button></header>
<section class="device">
<svg viewBox="0 0 44 50" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M8 2H36V48H8ZM16 7H28M18 42H26M15 21H29V34H15ZM18 21V17A4 4 0 0 1 26 17V21M22 26V30"/></svg>
<p><b>Auf diesem iPhone gespeichert</b><small>Kein Konto · kein automatischer Abgleich</small></p>
</section>
<h2>Schutz und Sicherung</h2>
<button class="setting" role="switch" aria-checked="true"><span>Face-ID-Sperre</span><b>Ein</b></button>
<button class="setting"><span>Datensicherung</span><span>Verschlüsselte Datei</span></button>
<button class="setting"><span>Foto-Auswertung</span><span>Einwilligung</span></button>
<h2>Sprache</h2>
<section class="language">
<button aria-pressed="true"><svg width="22" height="22" viewBox="0 0 22 22" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M2 11L8 17L20 4"/></svg>Wie das iPhone</button>
<button>DE</button><button>EN</button><button>FR</button><button>ES</button><button>IT</button><button>PT</button><button>NL</button><button>PL</button>
</section>
<button class="setting"><span>Bundesland</span><b>NRW</b></button>
<button class="setting"><span>Buch und Berichte</span><span>Öffnen</span></button>
<button class="setting"><span>Abo</span><b>Gratis</b></button>
<button class="delete">Daten löschen</button>
</main>
<nav><button>Heute</button><button>Plan</button><button>Ausgaben</button><button>Kinder</button><button aria-current="page">Ich</button></nav>
</div>
```

### Bildschirm 7 Variante Y: Der persönliche Schlüssel
Eine auffällige lokale Sperre eröffnet die Einstellungen, gefolgt von einer offenen Auswahl für Sprache und Region sowie einem getrennten Bereich für Sicherung und Löschung.

```html
<div class="s">
<style>
:where(html){--bg:#F6F8F7;--fg:#152928;--mute:#48605E;--ac:#00635F;--ac2:#A12B4D;--card:#FFF;--line:#B1C5C1;--radius:2px;--font:"Source Sans 3",Arial,sans-serif;--font-head:"Barlow Condensed","Arial Narrow",Arial,sans-serif;--font-num:"IBM Plex Mono",monospace;--onac:#FFF;--lw:1.5px}
@scope{
:scope{width:390px;height:844px;display:grid;grid-template-rows:minmax(0,1fr) auto;background:var(--bg);color:var(--fg);font:16px/1.25 var(--font)}
*{box-sizing:border-box;margin:0}
main{padding:33px 20px 12px;overflow:auto}
button{font:inherit;color:inherit;background:none;border:0;min-height:44px;min-width:44px;padding:0;border-radius:var(--radius)}
header,.row,nav{display:flex;justify-content:space-between;align-items:center}
h1{font:700 36px var(--font-head)}
h2{font:700 23px var(--font-head);margin:17px 0 5px}
small{font-size:13px;color:var(--mute)}
.lock{margin:16px 0 19px;background:var(--fg);color:var(--bg);padding:14px 15px}
.lock svg{width:67px;height:36px}
.lock button{font-weight:bold;border-bottom:2px solid var(--bg)}
.lock p{margin-top:9px}
.languages{display:grid;grid-template-columns:repeat(4,1fr);border-bottom:var(--lw) solid var(--line)}
.languages button{font:600 15px var(--font-num)}
.languages button:first-child{grid-column:1/-1;font:700 16px var(--font);text-align:left;color:var(--ac);border-left:4px solid var(--ac);padding-left:10px}
.line{display:flex;align-items:center;justify-content:space-between;text-align:left;width:100%;border-bottom:var(--lw) solid var(--line);gap:10px;min-height:46px}
.line small{text-align:right}
.tools{display:flex;justify-content:space-between;gap:8px;margin:10px 0}
.tools button{border:var(--lw) solid var(--fg);padding:0 12px}
.delete{display:block;margin-top:14px;border-bottom:2px solid var(--fg)}
nav{border-top:var(--lw) solid var(--fg);padding:0 6px 22px}
nav button{flex:auto;font-size:13px;overflow-wrap:anywhere}
[aria-current]{font-weight:700;text-decoration:underline;text-underline-offset:6px}
}
</style>
<main>
<header><h1>Mein iPhone</h1><small>Ohne Konto</small></header>
<section class="lock">
<div class="row">
<svg viewBox="0 0 67 36" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M28 18A13 13 0 1 1 15 5Q24 5 28 13H64V23H57V29H50V23H42V18ZM10 18A5 5 0 1 0 20 18A5 5 0 1 0 10 18"/></svg>
<button role="switch" aria-checked="true">Face ID · Ein</button>
</div>
<p>App beim Öffnen entsperren</p>
</section>
<h2>Sprache und Ferien</h2>
<section class="languages">
<button aria-pressed="true">Wie das iPhone</button>
<button>DE</button><button>EN</button><button>FR</button><button>ES</button><button>IT</button><button>PT</button><button>NL</button><button>PL</button>
</section>
<button class="line"><span>Bundesland</span><b>NRW</b></button>
<h2>Meine Daten</h2>
<button class="line"><span>Datensicherung</span><small>Verschlüsselte Datei</small></button>
<button class="line"><span>Foto-KI</span><small>Externe Auswertung</small></button>
<section class="tools">
<button>Buch und Berichte</button><button>Abo · Gratis</button>
</section>
<small>Plan und Einträge werden lokal gespeichert. Eine Sicherung erstellst du selbst.</small>
<button class="delete">Alle lokalen Daten löschen</button>
</main>
<nav><button>Heute</button><button>Plan</button><button>Ausgaben</button><button>Kinder</button><button aria-current="page">Ich</button></nav>
</div>
```

### Bildschirm 8 Variante X: Ein Plus, zwei Laufzeiten
Anstatt mehrere kostenpflichtige Leistungsstufen zu stapeln, zeigt die Seite zuerst den dauerhaft kostenlosen Umfang und anschließend genau ein Plus-Angebot mit zwei Laufzeiten.

```html
<div class="s">
<style>
:where(html){--bg:#F6F8F7;--fg:#152928;--mute:#48605E;--ac:#00635F;--ac2:#A12B4D;--card:#FFF;--line:#B1C5C1;--radius:2px;--font:"Source Sans 3",Arial,sans-serif;--font-head:"Barlow Condensed","Arial Narrow",Arial,sans-serif;--font-num:"IBM Plex Mono",monospace;--onac:#FFF;--lw:1.5px}
@scope{
:scope{width:390px;height:844px;display:grid;grid-template-rows:minmax(0,1fr) auto;background:var(--bg);color:var(--fg);font:16px/1.25 var(--font)}
*{box-sizing:border-box;margin:0}
main{padding:25px 20px 12px;overflow:auto}
button{font:inherit;color:inherit;background:none;border:0;min-height:44px;min-width:44px;padding:0;border-radius:var(--radius)}
header,.row,nav{display:flex;justify-content:space-between;align-items:center}
small{font-size:13px;color:var(--mute)}
h1{font:700 34px/1.1 var(--font-head);margin:14px 0 9px}
.free{border-left:4px solid var(--fg);padding-left:12px;margin:19px 0}
.free b{display:block;margin-bottom:3px}
.plus{border-top:3px solid var(--fg);padding-top:11px}
h2{font:700 24px var(--font-head)}
ul{padding:0;list-style:none;margin:8px 0 14px}
li{display:flex;gap:11px;align-items:center;padding:4px 0}
li:before{content:"";height:2px;width:17px;flex:none;background:var(--ac)}
.price{width:100%;display:flex;align-items:center;justify-content:space-between;padding:0 12px;min-height:55px;border:var(--lw) solid var(--line);margin-top:7px;text-align:left}
.price b{font:600 20px var(--font-num)}
.price[aria-pressed=true]{border:2px solid var(--ac);background:var(--card)}
.price span{display:flex;align-items:center;gap:8px}
.price svg{width:21px;height:21px}
.trial{margin:14px 0 7px}
.go{width:100%;background:var(--ac);color:var(--onac);font-weight:700;min-height:52px}
.renew{display:block;margin-top:8px}
.legal{display:flex;gap:12px;flex-wrap:wrap;justify-content:space-between}
.legal button{font-size:13px;text-decoration:underline;text-underline-offset:3px}
nav{border-top:var(--lw) solid var(--fg);padding:0 6px 22px}
nav button{flex:auto;font-size:13px;overflow-wrap:anywhere}
[aria-current]{font-weight:700;text-decoration:underline;text-underline-offset:6px}
}
</style>
<main>
<header><b>Tando Plus</b><button>Gratis weiter</button></header>
<h1>Mehr als der Plan.</h1>
<p>Jana braucht kein Abo.</p>
<section class="free"><b>Bleibt gratis</b><p>Heute, Betreuungsplan und Kinder-Infos.</p></section>
<section class="plus">
<h2>Das kommt mit Plus dazu</h2>
<ul><li>Ausgaben aufteilen und Saldo sehen</li><li>Briefe und Belege per Foto auslesen</li><li>Schulferien je Bundesland</li><li>Berichte als PDF erstellen</li></ul>
</section>
<button class="price" aria-pressed="true">
<span><svg viewBox="0 0 22 22"><path fill="var(--ac)" d="M1 1H21V21H1Z"/><path d="M5 11L9 15L17 6" fill="none" stroke="var(--onac)" stroke-width="2"/></svg>Jährlich</span><b>29,99 €</b>
</button>
<button class="price" aria-pressed="false">
<span><svg viewBox="0 0 22 22"><path d="M2 2H20V20H2Z" fill="none" stroke="var(--fg)" stroke-width="2"/></svg>Monatlich</span><b>3,99 €</b>
</button>
<p class="trial"><b>7 Tage gratis</b>, danach 29,99 € pro Jahr.</p>
<button class="go">7 Tage gratis testen</button>
<small class="renew">Automatische jährliche Verlängerung bis zur Kündigung. Verwaltung über dein Apple-Abo.</small>
<section class="legal"><button>Käufe wiederherstellen</button><button>Datenschutz</button><button>AGB</button></section>
</main>
<nav><button>Heute</button><button>Plan</button><button>Ausgaben</button><button>Kinder</button><button aria-current="page">Ich</button></nav>
</div>
```

### Bildschirm 8 Variante Y: Der Moment, in dem Plus hilft
Die Bezahlseite beginnt mit einem konkreten Arbeitsablauf vom Elternbrief zum Kalendereintrag, anstatt den Nutzer mit einer Rangfolge kostenpflichtiger Pakete zu konfrontieren.

```html
<div class="s">
<style>
:where(html){--bg:#F6F8F7;--fg:#152928;--mute:#48605E;--ac:#00635F;--ac2:#A12B4D;--card:#FFF;--line:#B1C5C1;--radius:2px;--font:"Source Sans 3",Arial,sans-serif;--font-head:"Barlow Condensed","Arial Narrow",Arial,sans-serif;--font-num:"IBM Plex Mono",monospace;--onac:#FFF;--lw:1.5px}
@scope{
:scope{width:390px;height:844px;display:grid;grid-template-rows:minmax(0,1fr) auto;background:var(--bg);color:var(--fg);font:16px/1.25 var(--font)}
*{box-sizing:border-box;margin:0}
main{padding:25px 20px 12px;overflow:auto}
button{font:inherit;color:inherit;background:none;border:0;min-height:44px;min-width:44px;padding:0;border-radius:var(--radius)}
header,.row,nav{display:flex;align-items:center;justify-content:space-between}
small{font-size:13px;color:var(--mute)}
h1{font:700 33px/1.08 var(--font-head);margin:12px 0 8px}
.demo{margin:16px 0;padding:14px;background:var(--card);border-top:3px solid var(--fg)}
.demo svg{display:block;width:100%;margin-bottom:8px}
.demo p{font-weight:700}
.benefits{padding-left:12px;border-left:4px solid var(--ac);margin-bottom:16px}
.benefits p{margin-top:5px}
.free{border-top:var(--lw) solid var(--line);padding-top:12px}
.plans{display:flex;gap:9px;margin:16px 0 12px}
.plans button{flex:1;text-align:left;padding:10px;border:var(--lw) solid var(--line)}
.plans b{display:block;font:600 22px var(--font-num);margin-bottom:3px}
.plans [aria-pressed=true]{border:2px solid var(--ac);background:var(--card)}
.plans span{font-size:14px}
.go{display:flex;gap:12px;justify-content:center;align-items:center;width:100%;min-height:52px;background:var(--ac);color:var(--onac);font-weight:700;margin:9px 0}
.legal{display:flex;flex-wrap:wrap;gap:12px;justify-content:space-between}
.legal button{font-size:13px;text-decoration:underline;text-underline-offset:3px}
nav{border-top:var(--lw) solid var(--fg);padding:0 6px 22px}
nav button{flex:auto;font-size:13px;overflow-wrap:anywhere}
[aria-current]{font-weight:700;text-decoration:underline;text-underline-offset:6px}
}
</style>
<main>
<header><b>Tando Plus</b><button>Gratis weiter</button></header>
<h1>Aus einem Brief<br>werden drei Termine.</h1>
<section class="demo">
<svg viewBox="0 0 322 69" fill="none" stroke-width="2">
<path stroke="var(--fg)" d="M2 3H48L61 16V65H2ZM48 3V16H61M11 24H50M11 34H50M11 44H36M11 54H43"/>
<path stroke="var(--mute)" d="M76 34H113M103 24L113 34L103 44"/>
<path stroke="var(--ac)" d="M135 3V65M135 11H151M135 34H151M135 57H151"/>
<g fill="var(--fg)" stroke="none" style="font:16px var(--font)"><text x="160" y="17">Elternabend</text><text x="160" y="40">Schulfrei</text><text x="160" y="63">Ausflug Tierpark</text></g>
</svg>
<p>Fotografieren. Prüfen. Übernehmen.</p>
<small>Foto-KI nur nach deiner Zustimmung.</small>
</section>
<section class="benefits">
<b>Außerdem mit Plus</b>
<p>Ausgaben und Saldo, Schulferien je Bundesland und PDF-Berichte.</p>
</section>
<p class="free"><b>Gratis bleiben:</b> Heute, Plan und Kinder.<br>Jana braucht kein Abo.</p>
<section class="plans">
<button aria-pressed="true"><b>3,99 €</b><span>pro Monat · gewählt</span></button>
<button aria-pressed="false"><b>29,99 €</b><span>pro Jahr</span></button>
</section>
<p>7 Tage gratis, danach 3,99 € monatlich.</p>
<button class="go">Plus 7 Tage gratis testen</button>
<small>Verlängert sich automatisch monatlich, bis du kündigst. Verwaltung über dein Apple-Abo.</small>
<section class="legal"><button>Käufe wiederherstellen</button><button>Datenschutz</button><button>AGB</button></section>
</main>
<nav><button>Heute</button><button>Plan</button><button>Ausgaben</button><button>Kinder</button><button aria-current="page">Ich</button></nav>
</div>
```

## 3. Empfehlung je Bildschirm und Grundstil

### Auswahl der Bildschirmvarianten

**[E]** Meine Auswahl nach Informationshierarchie, Eigenständigkeit, Fehlerrisiko und wahrscheinlicher Alltagstauglichkeit. Das ist eine Designentscheidung, kein Ergebnis eines Nutzertests.

| Nr. | Bildschirm | Empfehlung | Entscheidender Vorteil | Vor Umsetzung ändern oder prüfen |
|---:|---|:---:|---|---|
| 1 | Heute | **X** | Die wichtigste Antwort kommt zuerst: Kinder bei mir, morgen 16:30 Übergabe. Die Wechselkante hat das größte Markenpotenzial. | Die Pendel-Leiste muss auch bei verschiedenen Plänen für Leo und Mia funktionieren. |
| 2 | Plan-Assistent | **X** | Zeitmuster direkt vergleichen, statt die Bedeutung von Zahlenfolgen auswendig kennen zu müssen. | Gewähltes Modell zusätzlich mit einem ausgeschriebenen Satz aus Y erklären. |
| 3 | Ausgaben | **X** | Der Saldo ist rechnerisch nachvollziehbar. Das ist wichtiger als ein attraktives Diagramm. | Richtung der Forderung mit echten Testeltern prüfen; bei umgekehrtem Saldo muss die Sprache eindeutig mitwechseln. |
| 4 | Foto-Ergebnis | **Y** | Der unsichere Wert wird zur eigentlichen Aufgabe. Das verhindert eher unbemerkte Fehler als eine gewöhnliche Auswahlliste. | Bestätigen darf einen Termin nicht automatisch ohne erkennbare Auswahl übernehmen. Originalausschnitt direkt erreichbar machen. |
| 5 | Kinder-Infos | **X** | Allergie und Ansprechpartner ohne weitere Navigation sichtbar. | „Keine Angabe“ konsequent von „Keine Medikamente“ unterscheiden. |
| 6 | Bericht | **X** | Der Nutzer versteht vor dem Teilen, was die Datei enthalten wird. | Exakte Seitenvorschau statt symbolischer Zusammenfassung; Prüfsummenformat technisch festlegen. |
| 7 | Ich | **X** | Das Gerät statt eines Kontos ist der Ausgangspunkt. Passt am besten zum Produktversprechen. | Speicherort, letzte erfolgreiche Sicherung und externe Foto-Auswertung konkreter benennen. |
| 8 | Bezahlseite | **X** | Einfachste Erklärung des Geschäftsmodells. Keine erfundenen Beliebtheitsangaben, keine Tarifleiter, keine Verwechslung von Monatspreis und Jahresabbuchung. | Y als kontextbezogene Alternative nach dem Antippen der Fotofunktion testen, nicht als generelle Bezahlseite. |

### Rangfolge der Grundstile

| Platz | Grundstil | Urteil | Einsatz |
|---:|---|---|---|
| **1** | **Webkante** | Stärkstes Verhältnis aus Eigenständigkeit, Alltagsruhe und visueller Unterscheidbarkeit der Zuhause. | Hauptgestaltung der App und Grundlage für App-Store-Abbildungen. |
| 2 | Atlasrand | Sehr gut lesbar und sachlich, besonders überzeugend bei sensiblen Informationen und Berichten. | Vergleichsentwurf für einen Nutzertest, insbesondere für Kinder-Infos und Export. |
| 3 | Leitstand | Eigenständig und präzise, als alleinige Grundgestaltung aber zu technisch. | Ausgangspunkt für einen separat abgestimmten Dunkelmodus. |

### Abschließende Freigabeentscheidung

| Prüfpunkt | Urteil |
|---|---|
| Eigenständigkeit gegenüber den mitgelieferten Vergleichsbildern | **[E]** Auf Entwurfsebene deutlich gegeben: andere Farbwelt, Typografie, Formensprache, Symbolik, Startanordnung und Wortwahl. Die tatsächliche visuelle Prüfung der gerenderten Varianten steht aus. |
| Acht Sprachen | **[S]** Nicht allein durch ausreichend breite deutsche Bedienelemente nachgewiesen. Insbesondere Französisch, Portugiesisch und Polnisch mit echten Übersetzungen und vergrößerter Schrift testen. |
| Lokale Datenhaltung | **[S]** Das uneingeschränkte Versprechen „Alles bleibt auf dem iPhone“ ist mit der beschriebenen Foto-KI nicht vereinbar. Das ist ein Freigabehindernis für diese Formulierung. |
| Abo-Darstellung | **[G]** Preis, Laufzeit, Leistungsumfang, automatische Verlängerung, Wiederherstellung und erreichbare rechtliche Informationen sind für eine transparente Apple-Abo-Oberfläche wesentlich. Die aktuellen Apple-Vorgaben vor Einreichung nochmals prüfen. |
| Gratiszeitraum | **[S]** Die dargestellten sieben Tage dürfen nur angeboten werden, wenn das ausgewählte Produkt und der konkrete Nutzer dafür berechtigt sind. Die Entwürfe zeigen diesen Angebotszustand. |
| Preiswahl | **[S]** Zwölf Monatszahlungen ergeben 47,88 €. Der Jahrespreis spart 17,89 € beziehungsweise rund 37,4 %. **[E]** Das ist ein plausibler Testpreis, aber keine nachgewiesene Zahlungsbereitschaft. |
| Produktnutzen ohne gemeinsamen Zugang | **[E]** Größtes wirtschaftliches Risiko. Kein Grundstil und keine Bezahlseite lösen die Frage, ob ein Elternteil den Plan dauerhaft allein pflegt. Den vorgesehenen Zweiwochentest nicht überspringen. |

**Meine klare Empfehlung: Webkante mit 1X, 2X, 3X, 4Y, 5X, 6X, 7X und 8X.** Die Pendel-Leiste ist das Erkennungszeichen. Die überprüfbare Ausgabenrechnung schafft Vertrauen. Die kontrollierte Übernahme aus einem Elternbrief ist die stärkste Demonstration des kostenpflichtigen Nutzens. Diese drei Dinge sollten die App tragen – nicht die schiere Anzahl ihrer Funktionen.
