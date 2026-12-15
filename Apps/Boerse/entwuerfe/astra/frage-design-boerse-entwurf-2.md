# Gegenlesen: frage-design-boerse-entwurf-2

Stand: 2026-12-14 22:10 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-boerse-entwurf-2-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-boerse-soll.md docs/qualitaet/gegenlesen/eingabe/design-boerse-entwurf/m-1.jpg docs/qualitaet/gegenlesen/eingabe/design-boerse-entwurf/m-2.jpg docs/qualitaet/gegenlesen/eingabe/design-boerse-entwurf/m-3.jpg docs/qualitaet/gegenlesen/eingabe/design-boerse-entwurf/m-4.jpg docs/qualitaet/gegenlesen/eingabe/design-boerse-entwurf/m-5.jpg docs/qualitaet/gegenlesen/eingabe/design-boerse-entwurf/m-6.jpg docs/qualitaet/gegenlesen/eingabe/design-boerse-entwurf/m-7.jpg · geschätzte Kosten: 1.11 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Drei eigene Grundstile

**Meine gestalterische Entscheidung:** Die App soll eher wie ein präzises, modernes Messinstrument wirken als wie eine Börsen-App. Die eigenen Unterlagen sind das zentrale Gestaltungselement – aber ohne Papieroptik. Viel Weißraum, ausgesprochen gut lesbare Zahlen und wenige, inhaltlich begründete grafische Elemente.

| | A – Lichtmaß | B – Tiefenschärfe | C – Zwischenraum |
|---|---|---|---|
| Inspiration | Moderne Messinstrumente, optische Präzisionsgeräte | Technische Editorial-Gestaltung, übersichtliche Vergleichstafeln | Moderne Gesundheits- und Dokumenten-Apps |
| Hintergrund | Reinweiß | Sehr helles Eisblau | Fast weißes Blaugrau mit leichtem Violettanteil |
| Hauptakzent | Tiefes Himbeerrot | Tiefes Ozeanblau | Pflaumenviolett |
| Zweitakzent | Dunkles Petrol | Gedämpftes Violett | Dunkles Beerenrot |
| Schrift | Source Sans 3 / Manrope | IBM Plex Sans / Space Grotesk | DM Sans / Plus Jakarta Sans |
| Charakter | Leicht, präzise, eigenständig | Geordnet, sachlich, analytisch | Zugänglich, weich, unaufdringlich |
| Formen | Offene Flächen, einzelne abgerundete Ausschnitte | Schmale Messleisten, klare Ausrichtung, kleine Radien | Großzügige Zwischenräume, sanfte Rundungen |
| Eigene Gestaltungsidee | Zwei versetzte Messstriche markieren wichtige Werte | Zahlen und Beschriftungen teilen sich eine gemeinsame Messachse | Inhaltliche Zusammenhänge durch räumliche Nähe statt Umrandungen |
| Begründung | Größte Distanz zu den vorgelegten Börsen-Apps und zum bisherigen Hausstil | Besonders geeignet für Erfassung und Auswertung | Niedrige Einstiegshürde für Menschen ohne Börsenerfahrung |
| Risiko | Himbeerrot darf nicht als Verlustfarbe verstanden werden | Kann bei zu vielen Linien technisch wirken | Kann bei zu vielen Rundungen in gewöhnliche App-Optik kippen |

### A – Lichtmaß

```css
:root {
  --bg: #FFFFFF;
  --fg: #182331;
  --mute: #414E60;
  --ac: #92144D;
  --ac2: #005256;
  --card: #F3F6FA;
  --line: #D5DEE8;
  --radius: 14px;
  --font: "Source Sans 3", sans-serif;
  --font-head: "Manrope", sans-serif;
  --onac: #FFFFFF;
  --lw: 1.65px;
}
```

### B – Tiefenschärfe

```css
:root {
  --bg: #F5FAFE;
  --fg: #122A3A;
  --mute: #374F60;
  --ac: #064674;
  --ac2: #59317D;
  --card: #FFFFFF;
  --line: #CCDBE6;
  --radius: 7px;
  --font: "IBM Plex Sans", sans-serif;
  --font-head: "Space Grotesk", sans-serif;
  --onac: #FFFFFF;
  --lw: 1.5px;
}
```

### C – Zwischenraum

```css
:root {
  --bg: #FAF9FE;
  --fg: #24202E;
  --mute: #494457;
  --ac: #552681;
  --ac2: #803044;
  --card: #FFFFFF;
  --line: #DED9E9;
  --radius: 20px;
  --font: "DM Sans", sans-serif;
  --font-head: "Plus Jakarta Sans", sans-serif;
  --onac: #FFFFFF;
  --lw: 1.8px;
}
```

### Verbindliche Entscheidungen vor den Entwürfen

| Status | Entscheidung |
|---|---|
| **Sicher – fachlich** | Der verbrauchte Freistellungsauftrag einer einzelnen Bank ist nicht automatisch der verbrauchte persönliche Sparer-Pauschbetrag. Die Entwürfe unterscheiden das ausdrücklich. |
| **Sicher – fachlich** | Aus einer gewöhnlichen Wertpapierabrechnung lässt sich die Länder- und Branchenverteilung eines gesamten Welt-ETF nicht zuverlässig ableiten. Unbekannte Anteile werden sichtbar ausgewiesen. |
| **Sicher – fachlich** | Laufende Fondskosten sind nicht dasselbe wie unmittelbar abgebuchte Depot- und Ordergebühren. Ich trenne die Beträge, statt eine scheinbar exakte Gesamtrechnung vorzutäuschen. |
| **Sicher – rechnerisch** | Die folgenden Musterbestände ergeben zusammen 40.000,00 €. Die fünf Beispielgutschriften ergeben netto 552,00 €. Die Bildschirme verwenden zusammenhängende Beispieldaten. |
| **Aus dem Gedächtnis** | Die sechs genannten Schriftfamilien sind frei lizenzierte Google Fonts. Die konkreten Lizenzdateien der eingebundenen Versionen sind vor Auslieferung zu prüfen. |
| **Schätzung / Gestaltung** | Die gewählten Textfarben sind auf mindestens 7:1 Kontrast ausgelegt. Die Entwürfe sind nicht mit einem Browser, Kontrastprüfer oder den acht vollständigen Übersetzungen vermessen worden. Eine bestandene Prüfung behaupte ich nicht. |
| **Beispieldaten** | Alle Depotwerte, Transaktionen, Steuerbeträge und Kosten sind konstruierte, zusammenhängende Musterwerte – keine recherchierten Kurse oder tatsächlichen Abrechnungen. |

**Ein Widerspruch zum Soll:** Eine Freibetrag-Uhr, die allein aus unvollständigen Abrechnungen den persönlichen Restbetrag errechnet, wäre kein überzeugender Produktvorteil, sondern ein Vertrauensrisiko. Das bessere Produkt zeigt, was nachgewiesen ist, woher die Zahl kommt und was fehlt. Genau das wird hier zur gestalterischen Eigenheit.

## 2. Bildschirmvarianten 1–7

Jeder Codeblock ist eigenständig, einschließlich seines Variablensatzes. Die HTML-Wurzel misst 390 × 844 px. Die Schriften werden für die Vorschau über Google Fonts geladen; in der ausgelieferten App würde ich sie lokal mitliefern. Die Entwürfe verwenden modernes CSS-Nesting, keine Skripte und keine Bilddateien.

Die Ansichten zeigen den Funktionsumfang von Plus. Bedienelemente sind statische Entwurfselemente. Bei längeren Übersetzungen dürfen Inhaltsbereiche vertikal wachsen und scrollen; die untere Navigation bleibt stehen. Betriebssystem-Statussymbole sind bewusst nicht nachgezeichnet.

### Bildschirm 1 Variante X: Das offene Messblatt

Statt Kursverlauf, Zeitraumwahl und Firmenkürzeln stehen der dokumentierte Gesamtwert, ein geteiltes Freibetragszählwerk und eine nach Beträgen ausgerichtete Bestandsliste im Mittelpunkt.

```html
<div id="d1x" lang="de">
<style>
@import url('https://fonts.googleapis.com/css2?family=Manrope:wght@400;500;600&family=Source+Sans+3:wght@400;500;600&display=swap');
#d1x{
 --bg:#FFFFFF;--fg:#182331;--mute:#414E60;--ac:#92144D;--ac2:#005256;--card:#F3F6FA;--line:#D5DEE8;--radius:14px;--font:"Source Sans 3",sans-serif;--font-head:"Manrope",sans-serif;--onac:#FFFFFF;--lw:1.65px;
 width:390px;height:844px;background:var(--bg);color:var(--fg);font:17px/1.3 var(--font);font-variant-numeric:tabular-nums;display:flex;flex-direction:column;overflow:hidden;
 & *{box-sizing:border-box}
 & main{flex:1;overflow:auto;padding:33px 22px 15px}
 & button{font:inherit;color:inherit;background:none;border:0;padding:0;min-height:44px;min-width:44px;text-align:left;cursor:pointer}
 & header,& .row{display:flex;align-items:center;justify-content:space-between;gap:10px}
 & header strong{font:600 25px var(--font-head)}
 & header button{color:var(--ac);font-weight:600}
 & svg{fill:none;stroke:currentColor;stroke-width:var(--lw);stroke-linecap:round;stroke-linejoin:round;vertical-align:middle}
 & small{font:14px/1.35 var(--font);color:var(--mute);display:block}
 & .total{font:400 44px/1.22 var(--font-head);letter-spacing:-1.8px;margin:9px 0 4px}
 & section{margin:23px 0 14px}
 & section .row{margin-bottom:8px}
 & .meter{display:flex;align-items:center;gap:4px;margin:8px 0}
 & .meter i{font:500 28px var(--font-head);background:var(--card);border-radius:calc(var(--radius)/2);padding:4px 9px;font-style:normal;color:var(--ac)}
 & .meter span{margin-left:7px;font-size:17px}
 & .cost{border-block:1px solid var(--line);padding:12px 0}
 & .cost b{font:500 22px var(--font-head)}
 & h2{font:600 20px var(--font-head);margin:19px 0 4px}
 & .holding{display:flex;width:100%;align-items:center;justify-content:space-between;gap:8px;border-bottom:1px solid var(--line);padding:10px 0}
 & .holding span:last-child{text-align:right;white-space:nowrap;font-weight:600}
 & .holding small{margin-top:2px}
 & nav{display:grid;grid-template-columns:1fr 1.18fr 1.7fr 1fr .8fr;align-items:start;border-top:1px solid var(--line);padding:10px 5px 18px;background:var(--bg)}
 & nav button{text-align:center;font:14px/1.2 var(--font);overflow-wrap:anywhere;hyphens:auto;color:var(--mute)}
 & nav svg{display:block;width:25px;height:25px;margin:0 auto 5px}
 & nav [aria-current]{color:var(--ac);font-weight:600}
}
</style>
<main>
<header><strong>Mein Depot</strong><button>Auswertung <svg width="17" height="18" viewBox="0 0 18 18"><path d="M3 9h11M10 4l5 5-5 5"/></svg></button></header>
<p class="total">40.000,00 €</p>
<small>Stand: Depotauszug vom 30.11.2026</small>
<section>
<div class="row"><b>Freistellungsauftrag</b><small>Bank A · 2026</small></div>
<div class="meter" aria-label="320 Euro von 800 Euro genutzt">
<i>3</i><i>2</i><i>0</i><span>€ von 800 € genutzt</span>
</div>
<small>Noch 480 € bei dieser Bank · Stand 30.11.</small>
</section>
<div class="row cost">
<span>Gebühren 2026<small>Bis 30.11. direkt bezahlt</small></span>
<b>31,60 €</b>
</div>
<h2>4 Positionen</h2>
<div class="row"><small>Wertpapier · Stück</small><small>Wert · seit Kauf</small></div>
<button class="holding"><span>Vanguard FTSE All-World<small>120 Stück</small></span><span>18.000,00 €<small>+ 2.790,20 €</small></span></button>
<button class="holding"><span>iShares Core MSCI World<small>100 Stück</small></span><span>12.000,00 €<small>+ 1.200,00 €</small></span></button>
<button class="holding"><span>Allianz<small>20 Stück</small></span><span>6.000,00 €<small>+ 600,00 €</small></span></button>
<button class="holding"><span>Siemens<small>20 Stück</small></span><span>4.000,00 €<small>− 200,00 €</small></span></button>
<small style="margin-top:10px">Seit Kauf: Wert minus Einstand, ohne Ausschüttungen.</small>
</main>
<nav aria-label="Hauptmenü">
<button aria-current="page"><svg viewBox="0 0 24 24"><path d="M3 7l9-4 9 4-9 4zM3 12l9 4 9-4M3 17l9 4 9-4"/></svg>Depot</button>
<button><svg viewBox="0 0 24 24"><path d="M3 8V3h5M16 3h5v5M21 16v5h-5M8 21H3v-5M7 10h10M7 14h7"/></svg>Erfassen</button>
<button><svg viewBox="0 0 24 24"><path d="M5 4v7m7-9v12m7-8v5M9 11l3 3 3-3M3 16v4h18v-4"/></svg>Ausschüttungen</button>
<button><svg viewBox="0 0 24 24"><path d="M12 6Q7 2 2 4v15q5-2 10 2 5-4 10-2V4q-5-2-10 2v15M5 8l4 1"/></svg>Wissen</button>
<button><svg viewBox="0 0 24 24"><circle cx="12" cy="7" r="4"/><path d="M4 21v-2a8 6 0 0116 0v2M8 21h8"/></svg>Ich</button>
</nav>
</div>
```

### Bildschirm 1 Variante Y: Die Bestandsleiter

Eine horizontal gestufte Bestandsleiter rückt die Zusammensetzung vor die Jahresinformationen und ersetzt sowohl den dominierenden Kurschart als auch die gleichförmige Positionsliste des Vorbilds.

```html
<div id="d1y" lang="de">
<style>
@import url('https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@400;500;600&family=Space+Grotesk:wght@400;500;600&display=swap');
#d1y{
 --bg:#F5FAFE;--fg:#122A3A;--mute:#374F60;--ac:#064674;--ac2:#59317D;--card:#FFFFFF;--line:#CCDBE6;--radius:7px;--font:"IBM Plex Sans",sans-serif;--font-head:"Space Grotesk",sans-serif;--onac:#FFFFFF;--lw:1.5px;
 width:390px;height:844px;background:var(--bg);color:var(--fg);font:17px/1.3 var(--font);font-variant-numeric:tabular-nums;display:flex;flex-direction:column;overflow:hidden;
 & *{box-sizing:border-box}
 & main{flex:1;overflow:auto;padding:35px 21px 16px}
 & button{font:inherit;color:inherit;border:0;background:none;min-height:44px;min-width:44px;padding:0;text-align:left}
 & svg{fill:none;stroke:currentColor;stroke-width:var(--lw);stroke-linecap:round;stroke-linejoin:round}
 & h1{font:500 21px var(--font-head);margin:0}
 & .amount{font:400 43px/1.2 var(--font-head);letter-spacing:-1.6px;margin:12px 0 5px}
 & small{display:block;font:14px/1.35 var(--font);color:var(--mute)}
 & .row{display:flex;align-items:center;justify-content:space-between;gap:8px}
 & .head{margin:19px 0 6px}
 & .head button{color:var(--ac);font-weight:600}
 & .pos{display:block;width:100%;margin:0 0 10px;padding:4px 0}
 & .pos b{white-space:nowrap;font-weight:500}
 & .track{display:block;height:5px;background:var(--line);margin:7px 0 4px;border-radius:var(--radius)}
 & .track i{display:block;height:100%;background:var(--ac);border-radius:var(--radius)}
 & section{background:var(--card);border-radius:var(--radius);padding:14px 15px;margin-top:18px}
 & section .row{margin:7px 0}
 & .tick{display:flex;gap:3px;align-items:center;margin:9px 0}
 & .tick i{height:19px;flex:1;background:var(--line)}
 & .tick i:nth-child(-n+8){background:var(--ac2)}
 & .fee{border-top:1px solid var(--line);padding-top:11px;margin-top:13px}
 & nav{display:grid;grid-template-columns:1fr 1.2fr 1.8fr 1fr .8fr;border-top:1px solid var(--line);padding:10px 4px 18px;background:var(--card);align-items:start}
 & nav button{text-align:center;font:13px/1.25 var(--font);overflow-wrap:anywhere;hyphens:auto;color:var(--mute)}
 & nav svg{display:block;width:25px;height:25px;margin:0 auto 5px}
 & nav [aria-current]{color:var(--ac);font-weight:600}
}
</style>
<main>
<h1>Depotwert</h1>
<p class="amount">40.000,00 €</p>
<small>Depotauszug · 30. November 2026</small>
<div class="row head"><strong>Wie sich der Wert verteilt</strong><button>Details ↗</button></div>
<button class="pos">
<span class="row"><span>Vanguard FTSE All-World</span><b>18.000 €</b></span>
<span class="track"><i style="width:45%"></i></span>
<small>120 Stück · 45 % · seit Kauf + 2.790,20 €</small>
</button>
<button class="pos">
<span class="row"><span>iShares Core MSCI World</span><b>12.000 €</b></span>
<span class="track"><i style="width:30%"></i></span>
<small>100 Stück · 30 % · seit Kauf + 1.200 €</small>
</button>
<button class="pos">
<span class="row"><span>Allianz</span><b>6.000 €</b></span>
<span class="track"><i style="width:15%"></i></span>
<small>20 Stück · 15 % · seit Kauf + 600 €</small>
</button>
<button class="pos">
<span class="row"><span>Siemens</span><b>4.000 €</b></span>
<span class="track"><i style="width:10%"></i></span>
<small>20 Stück · 10 % · seit Kauf − 200 €</small>
</button>
<small>Wertänderung ohne Ausschüttungen.</small>
<section>
<small>2026 · bis 30.11. · Bank A</small>
<div class="row"><strong>Freistellung</strong><b>320 / 800 €</b></div>
<div class="tick" aria-label="40 Prozent genutzt">
<i></i><i></i><i></i><i></i><i></i><i></i><i></i><i></i><i></i><i></i><i></i><i></i><i></i><i></i><i></i><i></i><i></i><i></i><i></i><i></i>
</div>
<small>480 € des Auftrags noch ungenutzt</small>
<div class="row fee"><span>Bezahlte Gebühren</span><strong>31,60 €</strong></div>
</section>
</main>
<nav aria-label="Hauptmenü">
<button aria-current="page"><svg viewBox="0 0 24 24"><path d="M3 7l9-4 9 4-9 4zM3 12l9 4 9-4M3 17l9 4 9-4"/></svg>Depot</button>
<button><svg viewBox="0 0 24 24"><path d="M3 8V3h5M16 3h5v5M21 16v5h-5M8 21H3v-5M7 10h10M7 14h7"/></svg>Erfassen</button>
<button><svg viewBox="0 0 24 24"><path d="M5 4v7m7-9v12m7-8v5M9 11l3 3 3-3M3 16v4h18v-4"/></svg>Ausschüttungen</button>
<button><svg viewBox="0 0 24 24"><path d="M12 6Q7 2 2 4v15q5-2 10 2 5-4 10-2V4q-5-2-10 2v15M5 8l4 1"/></svg>Wissen</button>
<button><svg viewBox="0 0 24 24"><circle cx="12" cy="7" r="4"/><path d="M4 21v-2a8 6 0 0116 0v2M8 21h8"/></svg>Ich</button>
</nav>
</div>
```

### Bildschirm 2 Variante X: Original und Übernahme

Anstelle eines leeren Transaktionsformulars zeigt die Ansicht einen typografisch rekonstruierten Dokumentausschnitt, die daraus übernommenen Angaben und einen gezielten Prüfhinweis mit seitlicher Speicheraktion.

```html
<div id="d2x" lang="de">
<style>
@import url('https://fonts.googleapis.com/css2?family=Manrope:wght@400;500;600&family=Source+Sans+3:wght@400;500;600&display=swap');
#d2x{
 --bg:#FFFFFF;--fg:#182331;--mute:#414E60;--ac:#92144D;--ac2:#005256;--card:#F3F6FA;--line:#D5DEE8;--radius:14px;--font:"Source Sans 3",sans-serif;--font-head:"Manrope",sans-serif;--onac:#FFFFFF;--lw:1.65px;
 width:390px;height:844px;background:var(--bg);color:var(--fg);font:17px/1.3 var(--font);font-variant-numeric:tabular-nums;display:flex;flex-direction:column;overflow:hidden;
 & *{box-sizing:border-box}
 & button{background:none;border:0;color:inherit;font:inherit;min-width:44px;min-height:44px;padding:0;text-align:left}
 & svg{fill:none;stroke:currentColor;stroke-width:var(--lw);stroke-linecap:round;stroke-linejoin:round;vertical-align:middle}
 & header,footer{display:flex;align-items:center;justify-content:space-between;gap:12px;padding:24px 22px 7px}
 & header button{color:var(--ac)}
 & main{flex:1;overflow:auto;padding:0 22px 12px}
 & h1{font:500 29px/1.2 var(--font-head);letter-spacing:-.6px;margin:8px 0 13px}
 & small{font:14px/1.35 var(--font);color:var(--mute);display:block}
 & figure{margin:0 0 15px;padding:15px;background:var(--card);border-radius:var(--radius)}
 & figure svg{color:var(--ac)}
 & .line{display:flex;justify-content:space-between;align-items:center;gap:8px;margin-top:8px}
 & .read{display:flex;justify-content:space-between;width:100%;align-items:center;gap:10px;border-bottom:1px solid var(--line);padding:9px 0}
 & .read b{text-align:right;font-weight:500}
 & .focus{color:var(--ac);border-bottom:2px solid var(--ac)}
 & .hint{font-size:15px;color:var(--ac);margin:5px 0 9px}
 & .total{font:500 25px var(--font-head)}
 & aside{border-left:2px solid var(--ac2);padding-left:12px;margin:15px 0}
 & footer{border-top:1px solid var(--line);padding:12px 22px 23px}
 & footer button{color:var(--ac)}
 & footer .save{background:var(--ac);color:var(--onac);border-radius:var(--radius);text-align:center;padding:12px 24px;font-weight:600}
}
</style>
<header>
<button><svg width="20" height="22" viewBox="0 0 24 24"><path d="M15 5l-7 7 7 7"/></svg> Zurück</button>
<small>Foto · Kaufabrechnung</small>
</header>
<main>
<h1>Stimmen die Angaben?</h1>
<figure>
<small><svg width="19" height="19" viewBox="0 0 24 24"><path d="M3 8V3h5M16 3h5v5M21 16v5h-5M8 21H3v-5M7 9h10M7 14h8"/></svg> Erkannter Ausschnitt</small>
<div class="line"><strong>Vanguard FTSE All-World</strong></div>
<div class="line"><span>40 Stück × 130,00 €</span><b>5.200,00 €</b></div>
<small style="margin-top:5px">Abrechnung vom 12.02.2026</small>
</figure>
<small>Zum Korrigieren eine Zeile antippen.</small>
<button class="read"><span>Wertpapier</span><b>Vanguard FTSE All-World</b></button>
<button class="read"><span>Art</span><b>Kauf</b></button>
<button class="read"><span>Datum</span><b>12.02.2026</b></button>
<button class="read"><span>Stück</span><b>40</b></button>
<button class="read"><span>Preis je Stück</span><b>130,00 €</b></button>
<button class="read focus"><span>Gebühren</span><b>4,90 € <svg width="18" height="18" viewBox="0 0 24 24"><path d="M4 20l5-1L21 7l-4-4L5 15zM14 6l4 4"/></svg></b></button>
<p class="hint">Die letzte Ziffer war schwer lesbar. Bitte prüfen.</p>
<button class="read"><span>Steuern</span><b>0,00 €</b></button>
<div class="line"><strong>Abgebucht</strong><b class="total">5.204,90 €</b></div>
<aside><small>Vergleiche zuerst den Endbetrag. Prüfe dann Stückzahl und Gebühren im Original.</small></aside>
</main>
<footer><button>Original ansehen</button><button class="save">Speichern</button></footer>
</div>
```

### Bildschirm 2 Variante Y: Die Gegenrechnung

Die rechnerische Prüfung ist das Hauptelement, die Kaufdaten folgen als editierbare Rechnung mit getrennten Summanden und die Speicheraktion sitzt im Kopf statt unter einem allgemeinen Eingabeformular.

```html
<div id="d2y" lang="de">
<style>
@import url('https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600&family=Plus+Jakarta+Sans:wght@400;500;600&display=swap');
#d2y{
 --bg:#FAF9FE;--fg:#24202E;--mute:#494457;--ac:#552681;--ac2:#803044;--card:#FFFFFF;--line:#DED9E9;--radius:20px;--font:"DM Sans",sans-serif;--font-head:"Plus Jakarta Sans",sans-serif;--onac:#FFFFFF;--lw:1.8px;
 width:390px;height:844px;background:var(--bg);color:var(--fg);font:17px/1.35 var(--font);font-variant-numeric:tabular-nums;display:flex;flex-direction:column;overflow:hidden;
 & *{box-sizing:border-box}
 & button{font:inherit;color:inherit;background:none;border:0;padding:0;min-height:44px;min-width:44px;text-align:left}
 & svg{fill:none;stroke:currentColor;stroke-width:var(--lw);stroke-linecap:round;stroke-linejoin:round;vertical-align:middle}
 & header{display:flex;justify-content:space-between;align-items:center;padding:28px 22px 10px;color:var(--ac)}
 & header button:last-child{font-weight:600}
 & main{overflow:auto;flex:1;padding:8px 22px 25px}
 & small{font:14px/1.4 var(--font);display:block;color:var(--mute)}
 & h1{font:500 25px/1.25 var(--font-head);margin:10px 0}
 & .sum{font:400 40px/1.25 var(--font-head);letter-spacing:-1.4px;margin:6px 0}
 & .ok{color:var(--ac);margin:8px 0 22px}
 & section{background:var(--card);border-radius:var(--radius);padding:8px 17px}
 & .edit{display:flex;align-items:center;justify-content:space-between;width:100%;gap:12px;border-bottom:1px solid var(--line);padding:8px 0}
 & .edit b{text-align:right;font-weight:500}
 & .edit:last-child{border:0}
 & .eq{display:flex;justify-content:space-between;align-items:center;gap:10px;margin:16px 0}
 & .eq strong{font:500 23px var(--font-head);white-space:nowrap}
 & .source{color:var(--ac);font-weight:500}
 & aside{margin-top:11px}
 & aside p{margin:7px 0;font-size:15px;color:var(--mute)}
}
</style>
<header><button>Abbrechen</button><button>Speichern <svg width="20" height="20" viewBox="0 0 24 24"><path d="M4 12l5 5L20 6"/></svg></button></header>
<main>
<small>Fotografierte Kaufabrechnung · 12.02.2026</small>
<h1>So ergibt sich der Betrag</h1>
<p class="sum">5.204,90 €</p>
<div class="ok"><svg width="22" height="22" viewBox="0 0 24 24"><path d="M4 7h16M4 13h9M15 17l2 2 5-6"/></svg> Summe stimmt mit dem Beleg überein.</div>
<button class="edit"><span>Wertpapier</span><b>Vanguard FTSE All-World</b></button>
<button class="edit"><span>Buchung</span><b>Kauf · 12.02.2026</b></button>
<small style="margin:16px 0 8px">Erkannte Werte · zum Ändern antippen</small>
<section>
<button class="edit"><span>Stückzahl</span><b>40</b></button>
<button class="edit"><span>× Preis je Stück</span><b>130,00 €</b></button>
<div class="edit"><span>Kaufwert</span><b>5.200,00 €</b></div>
<button class="edit"><span>+ Gebühren</span><b>4,90 €</b></button>
<button class="edit"><span>+ Steuern</span><b>0,00 €</b></button>
</section>
<div class="eq"><span>Abbuchung</span><strong>5.204,90 €</strong></div>
<button class="source"><svg width="23" height="23" viewBox="0 0 24 24"><path d="M5 3h10l4 4v14H5zM15 3v5h4M8 12h8M8 16h6"/></svg> Foto mit Angaben vergleichen</button>
<aside>
<p>Auch bei passender Summe: Wertpapier und Datum im Original prüfen.</p>
<p>Falsch erkannt? Die betreffende Zeile antippen, nicht die ganze Abrechnung neu erfassen.</p>
</aside>
</main>
</div>
```

### Bildschirm 3 Variante X: Wörter am eigenen Beleg

Statt Wertpapiersuche, Trendkacheln und Beitragsstrom erschließt diese Wissensseite einen konkreten Abrechnungsausdruck mit eigener Erklärung und einem darunterliegenden Begriffsverzeichnis.

```html
<div id="d3x" lang="de">
<style>
@import url('https://fonts.googleapis.com/css2?family=Manrope:wght@400;500;600&family=Source+Sans+3:wght@400;500;600&display=swap');
#d3x{
 --bg:#FFFFFF;--fg:#182331;--mute:#414E60;--ac:#92144D;--ac2:#005256;--card:#F3F6FA;--line:#D5DEE8;--radius:14px;--font:"Source Sans 3",sans-serif;--font-head:"Manrope",sans-serif;--onac:#FFFFFF;--lw:1.65px;
 width:390px;height:844px;background:var(--bg);color:var(--fg);font:17px/1.4 var(--font);font-variant-numeric:tabular-nums;display:flex;flex-direction:column;overflow:hidden;
 & *{box-sizing:border-box}
 & main{flex:1;overflow:auto;padding:36px 23px 18px}
 & button{font:inherit;color:inherit;border:0;background:none;min-height:44px;min-width:44px;text-align:left;padding:0}
 & svg{fill:none;stroke:currentColor;stroke-width:var(--lw);stroke-linecap:round;stroke-linejoin:round;vertical-align:middle}
 & h1{font:500 34px var(--font-head);letter-spacing:-.8px;margin:0 0 14px}
 & small{font:14px/1.35 var(--font);color:var(--mute);display:block}
 & .search{display:flex;align-items:center;gap:12px;background:var(--card);border-radius:var(--radius);color:var(--mute);padding:12px 14px;width:100%}
 & article{margin:26px 0 27px}
 & .excerpt{display:flex;justify-content:space-between;align-items:center;padding:13px 0 10px;border-bottom:1px solid var(--line)}
 & .word{border-bottom:2px solid var(--ac);color:var(--ac);font-weight:600}
 & h2{font:500 25px/1.25 var(--font-head);margin:19px 0 8px}
 & p{margin:0 0 9px}
 & .example{border-left:2px solid var(--ac2);padding:5px 0 5px 13px;margin-top:16px}
 & .term{display:flex;width:100%;justify-content:space-between;gap:14px;align-items:center;border-bottom:1px solid var(--line);padding:10px 0}
 & .term span{color:var(--ac);font-size:22px}
 & nav{display:grid;grid-template-columns:1fr 1.18fr 1.7fr 1fr .8fr;align-items:start;border-top:1px solid var(--line);padding:10px 5px 18px;background:var(--bg)}
 & nav button{text-align:center;font:14px/1.2 var(--font);overflow-wrap:anywhere;hyphens:auto;color:var(--mute)}
 & nav svg{display:block;width:25px;height:25px;margin:0 auto 5px}
 & nav [aria-current]{color:var(--ac);font-weight:600}
}
</style>
<main>
<h1>Wissen</h1>
<button class="search"><svg width="23" height="23" viewBox="0 0 24 24"><circle cx="10" cy="10" r="6.5"/><path d="M15 15l6 6"/></svg> Begriff nachschlagen</button>
<article>
<small>Aus deiner Kaufabrechnung · 12.02.2026</small>
<div class="excerpt"><span class="word">Ordergebühr</span><strong>4,90 €</strong></div>
<h2>Wofür sind die 4,90 €?</h2>
<p>Deine Bank hat für die Ausführung dieses Kaufs eine Gebühr berechnet.</p>
<p>Sie kommt zum Preis der Wertpapiere hinzu.</p>
<div class="example">
<small>Bei deinem Kauf von 40 Stück</small>
<strong>5.200,00 € + 4,90 € = 5.204,90 €</strong>
</div>
</article>
<small>Weitere Begriffe aus deinen Unterlagen</small>
<button class="term">Einstandswert <span>›</span></button>
<button class="term">Laufende Fondskosten (TER) <span>›</span></button>
<button class="term">Thesaurierend <span>›</span></button>
<button class="term">Vorabpauschale <span>›</span></button>
<button class="term">Freistellungsauftrag <span>›</span></button>
</main>
<nav aria-label="Hauptmenü">
<button><svg viewBox="0 0 24 24"><path d="M3 7l9-4 9 4-9 4zM3 12l9 4 9-4M3 17l9 4 9-4"/></svg>Depot</button>
<button><svg viewBox="0 0 24 24"><path d="M3 8V3h5M16 3h5v5M21 16v5h-5M8 21H3v-5M7 10h10M7 14h7"/></svg>Erfassen</button>
<button><svg viewBox="0 0 24 24"><path d="M5 4v7m7-9v12m7-8v5M9 11l3 3 3-3M3 16v4h18v-4"/></svg>Ausschüttungen</button>
<button aria-current="page"><svg viewBox="0 0 24 24"><path d="M12 6Q7 2 2 4v15q5-2 10 2 5-4 10-2V4q-5-2-10 2v15M5 8l4 1"/></svg>Wissen</button>
<button><svg viewBox="0 0 24 24"><circle cx="12" cy="7" r="4"/><path d="M4 21v-2a8 6 0 0116 0v2M8 21h8"/></svg>Ich</button>
</nav>
</div>
```

### Bildschirm 3 Variante Y: Fragen statt Fachwörter

Eine nach Alltagsfragen gegliederte Wissensseite mit einer aufgefalteten Antwort und einem separaten alphabetischen Einstieg ersetzt die Suche nach handelbaren Titeln, Themenfilter und redaktionelle Karten.

```html
<div id="d3y" lang="de">
<style>
@import url('https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@400;500;600&family=Space+Grotesk:wght@400;500;600&display=swap');
#d3y{
 --bg:#F5FAFE;--fg:#122A3A;--mute:#374F60;--ac:#064674;--ac2:#59317D;--card:#FFFFFF;--line:#CCDBE6;--radius:7px;--font:"IBM Plex Sans",sans-serif;--font-head:"Space Grotesk",sans-serif;--onac:#FFFFFF;--lw:1.5px;
 width:390px;height:844px;background:var(--bg);color:var(--fg);font:17px/1.4 var(--font);font-variant-numeric:tabular-nums;display:flex;flex-direction:column;overflow:hidden;
 & *{box-sizing:border-box}
 & main{flex:1;overflow:auto;padding:35px 22px 18px}
 & button{font:inherit;color:inherit;background:none;border:0;min-height:44px;min-width:44px;text-align:left;padding:0}
 & svg{fill:none;stroke:currentColor;stroke-width:var(--lw);stroke-linecap:round;stroke-linejoin:round;vertical-align:middle}
 & header{display:flex;justify-content:space-between;align-items:center}
 & header button{color:var(--ac);font-size:16px}
 & h1{font:500 32px var(--font-head);margin:0}
 & h2{font:500 24px/1.25 var(--font-head);margin:29px 0 15px}
 & .question{border-top:1px solid var(--line);display:flex;justify-content:space-between;align-items:center;gap:14px;width:100%;padding:12px 0}
 & .question b{font-size:23px;font-weight:400;color:var(--ac)}
 & .open{color:var(--ac);font-weight:500}
 & article{background:var(--card);padding:15px 16px;border-radius:var(--radius);margin-bottom:14px}
 & article p{margin:0 0 11px}
 & article p:last-child{margin-bottom:0}
 & small{display:block;font:14px/1.4 var(--font);color:var(--mute)}
 & .index{margin-top:21px;border-left:3px solid var(--ac2);padding-left:14px}
 & .index button{font:500 20px var(--font-head);color:var(--ac2)}
 & nav{display:grid;grid-template-columns:1fr 1.2fr 1.8fr 1fr .8fr;border-top:1px solid var(--line);padding:10px 4px 18px;background:var(--card);align-items:start}
 & nav button{text-align:center;font:13px/1.25 var(--font);overflow-wrap:anywhere;hyphens:auto;color:var(--mute)}
 & nav svg{display:block;width:25px;height:25px;margin:0 auto 5px}
 & nav [aria-current]{color:var(--ac);font-weight:600}
}
</style>
<main>
<header><h1>Wissen</h1><button><svg width="21" height="21" viewBox="0 0 24 24"><circle cx="10" cy="10" r="6.5"/><path d="M15 15l6 6"/></svg> Suchen</button></header>
<h2>Was steht da eigentlich?</h2>
<button class="question open">Was bedeutet „thesaurierend“? <b>−</b></button>
<article>
<p>Der Fonds behält die Erträge und legt sie wieder an.</p>
<p>Du erhältst dafür normalerweise keine entsprechende Gutschrift auf dein Konto.</p>
<small>Der Gegenbegriff lautet „ausschüttend“.</small>
</article>
<button class="question">Warum ist der Einstand höher als der Kaufpreis? <b>+</b></button>
<button class="question">Wo sehe ich die Fondskosten? <b>+</b></button>
<button class="question">Was wurde von meiner Dividende abgezogen? <b>+</b></button>
<button class="question">Wofür steht die ISIN? <b>+</b></button>
<div class="index">
<small>Du kennst den Begriff schon?</small>
<button>Wörterbuch A–Z <svg width="23" height="23" viewBox="0 0 24 24"><path d="M4 12h15M13 6l6 6-6 6"/></svg></button>
<small>Abrechnung, Ausschüttung, Einstand, ETF …</small>
</div>
</main>
<nav aria-label="Hauptmenü">
<button><svg viewBox="0 0 24 24"><path d="M3 7l9-4 9 4-9 4zM3 12l9 4 9-4M3 17l9 4 9-4"/></svg>Depot</button>
<button><svg viewBox="0 0 24 24"><path d="M3 8V3h5M16 3h5v5M21 16v5h-5M8 21H3v-5M7 10h10M7 14h7"/></svg>Erfassen</button>
<button><svg viewBox="0 0 24 24"><path d="M5 4v7m7-9v12m7-8v5M9 11l3 3 3-3M3 16v4h18v-4"/></svg>Ausschüttungen</button>
<button aria-current="page"><svg viewBox="0 0 24 24"><path d="M12 6Q7 2 2 4v15q5-2 10 2 5-4 10-2V4q-5-2-10 2v15M5 8l4 1"/></svg>Wissen</button>
<button><svg viewBox="0 0 24 24"><circle cx="12" cy="7" r="4"/><path d="M4 21v-2a8 6 0 0116 0v2M8 21h8"/></svg>Ich</button>
</nav>
</div>
```

### Bildschirm 4 Variante X: Vom Einstand zum Wert

Ausgangspunkt ist der persönliche Bestand mit einer nachvollziehbaren Einstandsrechnung und datierten Käufen, nicht der Tageskurs mit Kurshistorie, Kennzahlenmatrix und Transaktionsknopf.

```html
<div id="d4x" lang="de">
<style>
@import url('https://fonts.googleapis.com/css2?family=Manrope:wght@400;500;600&family=Source+Sans+3:wght@400;500;600&display=swap');
#d4x{
 --bg:#FFFFFF;--fg:#182331;--mute:#414E60;--ac:#92144D;--ac2:#005256;--card:#F3F6FA;--line:#D5DEE8;--radius:14px;--font:"Source Sans 3",sans-serif;--font-head:"Manrope",sans-serif;--onac:#FFFFFF;--lw:1.65px;
 width:390px;height:844px;background:var(--bg);color:var(--fg);font:17px/1.35 var(--font);font-variant-numeric:tabular-nums;display:flex;flex-direction:column;overflow:hidden;
 & *{box-sizing:border-box}
 & header{padding:24px 22px 0}
 & main{flex:1;overflow:auto;padding:4px 22px 28px}
 & button{font:inherit;color:var(--ac);border:0;background:none;padding:0;min-height:44px;min-width:44px;text-align:left}
 & svg{fill:none;stroke:currentColor;stroke-width:var(--lw);stroke-linecap:round;stroke-linejoin:round;vertical-align:middle}
 & small{font:14px/1.35 var(--font);color:var(--mute);display:block}
 & h1{font:500 27px/1.22 var(--font-head);letter-spacing:-.6px;margin:7px 0}
 & .value{font:400 41px/1.22 var(--font-head);letter-spacing:-1.5px;margin:19px 0 5px}
 & .row{display:flex;justify-content:space-between;align-items:center;gap:12px;padding:7px 0}
 & .row b{white-space:nowrap;font-weight:500}
 & .calc{border-left:2px solid var(--ac2);padding-left:13px;margin:15px 0 11px}
 & .calc .row:last-child{border-top:1px solid var(--line);font-weight:600}
 & h2{font:600 20px var(--font-head);margin:20px 0 4px}
 & .buy{display:flex;width:100%;justify-content:space-between;align-items:center;gap:12px;color:var(--fg);border-bottom:1px solid var(--line);padding:9px 0}
 & .buy span:last-child{text-align:right;white-space:nowrap}
 & .income{border-bottom:1px solid var(--line);margin-top:9px}
 & article{background:var(--card);border-radius:var(--radius);padding:13px 15px;margin-top:19px}
 & article button{font:600 19px var(--font-head)}
 & article p{margin:0 0 5px}
}
</style>
<header><button><svg width="20" height="22" viewBox="0 0 24 24"><path d="M15 5l-7 7 7 7"/></svg> Depot</button></header>
<main>
<h1>Vanguard FTSE All-World</h1>
<small>Ausschüttender ETF · ISIN IE00B3RBWM25</small>
<p class="value">18.000,00 €</p>
<small>120 Stück × 150,00 € · Auszug vom 30.11.2026</small>
<div class="calc">
<div class="row"><span>Wert laut Auszug</span><b>18.000,00 €</b></div>
<div class="row"><span>− Einstand inkl. Gebühren</span><b>15.209,80 €</b></div>
<div class="row"><span>Seit Kauf</span><b>+ 2.790,20 €</b></div>
</div>
<small>Ohne Ausschüttungen und Steuern.</small>
<h2>Deine beiden Käufe</h2>
<button class="buy"><span>12.02.2026<small>40 Stück × 130,00 €</small></span><span>5.204,90 €<small>inkl. 4,90 € Gebühr</small></span></button>
<button class="buy"><span>08.01.2026<small>80 Stück × 125,00 €</small></span><span>10.004,90 €<small>inkl. 4,90 € Gebühr</small></span></button>
<div class="row"><span>Kaufgebühren zusammen</span><b>9,80 €</b></div>
<div class="row income"><span>Ausschüttungen netto<small>2026 bis 30.11.</small></span><b>192,00 €</b></div>
<article>
<button>Was ist das? <svg width="19" height="19" viewBox="0 0 24 24"><path d="M5 9l7 7 7-7"/></svg></button>
<p>Ein ETF bündelt viele Wertpapiere in einem Fonds. Dieser bildet einen weltweiten Aktienindex nach.</p>
</article>
</main>
</div>
```

### Bildschirm 4 Variante Y: Die Stückgeschichte

Eine vertikale Kaufspur mit aufsummierten Stückzahlen und vorangestellter Klartexterklärung ersetzt Kursgrafik, Marktstatistik und horizontale Detailreiter.

```html
<div id="d4y" lang="de">
<style>
@import url('https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@400;500;600&family=Space+Grotesk:wght@400;500;600&display=swap');
#d4y{
 --bg:#F5FAFE;--fg:#122A3A;--mute:#374F60;--ac:#064674;--ac2:#59317D;--card:#FFFFFF;--line:#CCDBE6;--radius:7px;--font:"IBM Plex Sans",sans-serif;--font-head:"Space Grotesk",sans-serif;--onac:#FFFFFF;--lw:1.5px;
 width:390px;height:844px;background:var(--bg);color:var(--fg);font:17px/1.35 var(--font);font-variant-numeric:tabular-nums;display:flex;flex-direction:column;overflow:hidden;
 & *{box-sizing:border-box}
 & header{padding:24px 22px 0;display:flex;justify-content:space-between;align-items:center}
 & main{flex:1;overflow:auto;padding:0 22px 25px}
 & button{font:inherit;color:var(--ac);border:0;background:none;min-width:44px;min-height:44px;padding:0;text-align:left}
 & svg{fill:none;stroke:currentColor;stroke-width:var(--lw);stroke-linecap:round;stroke-linejoin:round;vertical-align:middle}
 & small{font:14px/1.4 var(--font);display:block;color:var(--mute)}
 & h1{font:500 27px/1.2 var(--font-head);letter-spacing:-.6px;margin:12px 0 5px}
 & article{margin:14px 0 20px;background:var(--card);border-radius:var(--radius);padding:10px 16px 15px}
 & article button{font-weight:600}
 & article p{margin:0}
 & .count{font:400 43px/1.2 var(--font-head);letter-spacing:-1px;margin:0 0 5px}
 & .history{margin:20px 0 15px}
 & .event{display:grid;grid-template-columns:30px 1fr auto;align-items:center;gap:8px;width:100%;min-height:76px;color:var(--fg)}
 & .event svg{color:var(--ac);height:76px;width:28px}
 & .event b{font-weight:500;text-align:right}
 & .row{display:flex;justify-content:space-between;align-items:center;gap:8px;padding:10px 0;border-top:1px solid var(--line)}
 & .row strong{font-weight:500;white-space:nowrap}
 & .worth{font:500 24px var(--font-head);color:var(--ac)}
}
</style>
<header><button><svg width="21" height="21" viewBox="0 0 24 24"><path d="M15 5l-7 7 7 7"/></svg> Depot</button><small>30.11.2026</small></header>
<main>
<h1>Vanguard FTSE All-World</h1>
<small>ETF · ISIN IE00B3RBWM25</small>
<article>
<button>Was ist das?</button>
<p>Ein börsengehandelter Fonds mit Aktien aus vielen Ländern. Diese Anteilsklasse zahlt Erträge aus.</p>
</article>
<p class="count">120 Stück</p>
<small>So ist dein Bestand entstanden</small>
<section class="history">
<button class="event">
<svg viewBox="0 0 28 76"><path d="M14 38v38M5 38h18M14 29v18"/></svg>
<span>08.01.2026<small>80 × 125,00 €</small></span>
<b>+ 80 Stück<small>10.004,90 €</small></b>
</button>
<button class="event">
<svg viewBox="0 0 28 76"><path d="M14 0v76M5 38h18M14 29v18"/></svg>
<span>12.02.2026<small>40 × 130,00 €</small></span>
<b>+ 40 Stück<small>5.204,90 €</small></b>
</button>
<div class="event">
<svg viewBox="0 0 28 76"><path d="M14 0v38h10M5 38h18"/></svg>
<span>Bestand<small>Depotauszug</small></span><b>120 Stück</b>
</div>
</section>
<div class="row"><span>Einstand<small>inkl. 9,80 € Gebühren</small></span><strong>15.209,80 €</strong></div>
<div class="row"><span>Wert am 30.11.</span><strong class="worth">18.000 €</strong></div>
<div class="row"><span>Seit Kauf<small>Ohne Ausschüttungen</small></span><strong>+ 2.790,20 €</strong></div>
<div class="row"><span>Netto ausgezahlt<small>2026 bis 30.11.</small></span><strong>192,00 €</strong></div>
</main>
</div>
```

### Bildschirm 5 Variante X: Die Gewichtswaage

Eine gemeinsame Gewichtsleiste, eine ausformulierte Konzentrationsfeststellung und getrennte Kostenarten ersetzen die beiden Donuts, die Kategorienumschaltung und die einzelne Renditekennzahl des Vorbilds.

```html
<div id="d5x" lang="de">
<style>
@import url('https://fonts.googleapis.com/css2?family=Manrope:wght@400;500;600&family=Source+Sans+3:wght@400;500;600&display=swap');
#d5x{
 --bg:#FFFFFF;--fg:#182331;--mute:#414E60;--ac:#92144D;--ac2:#005256;--card:#F3F6FA;--line:#D5DEE8;--radius:14px;--font:"Source Sans 3",sans-serif;--font-head:"Manrope",sans-serif;--onac:#FFFFFF;--lw:1.65px;
 width:390px;height:844px;background:var(--bg);color:var(--fg);font:17px/1.35 var(--font);font-variant-numeric:tabular-nums;display:flex;flex-direction:column;overflow:hidden;
 & *{box-sizing:border-box}
 & header{padding:24px 22px 0;display:flex;justify-content:space-between;align-items:center}
 & main{flex:1;overflow:auto;padding:0 22px 25px}
 & button{font:inherit;color:var(--ac);border:0;background:none;padding:0;min-height:44px;min-width:44px;text-align:left}
 & svg{fill:none;stroke:currentColor;stroke-width:var(--lw);stroke-linecap:round;stroke-linejoin:round;vertical-align:middle}
 & small{font:14px/1.35 var(--font);display:block;color:var(--mute)}
 & h1{font:500 30px var(--font-head);letter-spacing:-.7px;margin:6px 0 15px}
 & .finding{font:500 21px/1.35 var(--font-head);margin:8px 0 14px}
 & .finding b{font-weight:500;color:var(--ac);font-size:35px}
 & .balance{display:flex;gap:3px;height:17px}
 & .balance i{border-radius:calc(var(--radius)/4)}
 & .scale{width:100%;height:27px;color:var(--mute)}
 & .row{display:flex;align-items:center;justify-content:space-between;gap:10px;padding:5px 0}
 & .row b{font-weight:500;white-space:nowrap}
 & .detail{display:flex;width:100%;justify-content:space-between;align-items:center;gap:12px;border-top:1px solid var(--line);padding:7px 0;color:var(--fg)}
 & .detail span:last-child{text-align:right;color:var(--ac)}
 & h2{font:600 22px var(--font-head);margin:21px 0 0}
 & .costs{margin-top:9px;border-left:2px solid var(--ac2);padding-left:13px}
 & .sum{border-top:1px solid var(--line);padding-top:8px;font-weight:600}
 & .annual{background:var(--card);padding:11px 13px;border-radius:var(--radius);margin-top:13px}
}
</style>
<header><button><svg width="20" height="22" viewBox="0 0 24 24"><path d="M15 5l-7 7 7 7"/></svg> Depot</button><small>Stand: 30.11.2026</small></header>
<main>
<h1>Auswertung</h1>
<small>Gewicht im Depot · 40.000 € insgesamt</small>
<p class="finding"><b>45 %</b> liegen in einem ETF.</p>
<div class="balance" aria-label="Vanguard 45 Prozent, iShares 30 Prozent, Allianz 15 Prozent, Siemens 10 Prozent">
<i style="flex:45;background:var(--ac)"></i>
<i style="flex:30;background:var(--ac2)"></i>
<i style="flex:15;background:var(--fg)"></i>
<i style="flex:10;background:var(--mute)"></i>
</div>
<svg class="scale" viewBox="0 0 346 27"><path d="M1 2v6M87 2v4M173 2v7M259 2v4M345 2v6M165 17l8-8 8 8z"/></svg>
<div class="row"><span>Vanguard FTSE All-World</span><b>45 %</b></div>
<div class="row"><span>iShares Core MSCI World</span><b>30 %</b></div>
<div class="row"><span>Allianz / Siemens</span><b>15 % / 10 %</b></div>
<small style="margin:6px 0 13px">Ein Fonds ist nicht mit einem einzelnen Unternehmen gleichzusetzen.</small>
<button class="detail"><span>Länder<small>Deutschland direkt: 25 %</small></span><span>75 % offen ›</span></button>
<button class="detail"><span>Branchen<small>Versicherung 15 %, Industrie 10 %</small></span><span>75 % offen ›</span></button>
<button class="detail"><span>Fondsanbieter</span><span>Vanguard 45 % · iShares 30 %</span></button>
<small>Für die ETF-Inhalte fehlen Aufschlüsselungen.</small>
<h2>Kosten-Röntgen</h2>
<small>2026 bis 30.11. · aus den Abrechnungen</small>
<div class="costs">
<div class="row"><span>Ordergebühren</span><b>19,60 €</b></div>
<div class="row"><span>Depotgebühr</span><b>12,00 €</b></div>
<div class="row sum"><span>Direkt bezahlt</span><b>31,60 €</b></div>
</div>
<div class="annual">
<div class="row"><span>Fondskosten</span><b>ca. 58,20 €/Jahr</b></div>
<small>Hochrechnung mit dem Bestand vom 30.11. Im Fondswert berücksichtigt, keine zusätzliche Abbuchung.</small>
</div>
</main>
</div>
```

### Bildschirm 5 Variante Y: Erst die Rechnung

Die Ansicht beginnt mit einer detaillierten Gebührenrechnung und zeigt anschließend für jede Streuungsdimension, welcher Depotanteil tatsächlich zugeordnet werden kann, statt vollständige Kreisverteilungen vorzutäuschen.

```html
<div id="d5y" lang="de">
<style>
@import url('https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600&family=Plus+Jakarta+Sans:wght@400;500;600&display=swap');
#d5y{
 --bg:#FAF9FE;--fg:#24202E;--mute:#494457;--ac:#552681;--ac2:#803044;--card:#FFFFFF;--line:#DED9E9;--radius:20px;--font:"DM Sans",sans-serif;--font-head:"Plus Jakarta Sans",sans-serif;--onac:#FFFFFF;--lw:1.8px;
 width:390px;height:844px;background:var(--bg);color:var(--fg);font:17px/1.35 var(--font);font-variant-numeric:tabular-nums;display:flex;flex-direction:column;overflow:hidden;
 & *{box-sizing:border-box}
 & header{display:flex;justify-content:space-between;align-items:center;padding:23px 22px 0}
 & main{flex:1;overflow:auto;padding:4px 22px 25px}
 & button{font:inherit;color:var(--ac);background:none;border:0;padding:0;min-width:44px;min-height:44px;text-align:left}
 & svg{fill:none;stroke:currentColor;stroke-width:var(--lw);stroke-linecap:round;stroke-linejoin:round;vertical-align:middle}
 & small{font:14px/1.38 var(--font);display:block;color:var(--mute)}
 & h1{font:500 26px var(--font-head);margin:6px 0 11px}
 & .amount{font:400 43px/1.2 var(--font-head);letter-spacing:-1.4px;margin:7px 0}
 & .row{display:flex;justify-content:space-between;gap:12px;align-items:center;padding:7px 0}
 & .row b{font-weight:500;white-space:nowrap}
 & .fees{margin:15px 0 11px}
 & .fees .row{border-bottom:1px solid var(--line)}
 & article{background:var(--card);border-radius:var(--radius);padding:15px 17px}
 & article strong{display:block;color:var(--ac);font:500 22px var(--font-head);margin:5px 0}
 & h2{font:500 24px var(--font-head);margin:23px 0 5px}
 & .split{display:flex;gap:5px;height:7px;margin:4px 0 7px}
 & .split i{border-radius:var(--radius);background:var(--ac)}
 & .split i:last-child{background:var(--line)}
 & .fact{border-left:2px solid var(--ac2);padding:3px 0 3px 13px;margin:16px 0}
 & .fact p{margin:0}
}
</style>
<header><button><svg width="21" height="21" viewBox="0 0 24 24"><path d="M15 5l-7 7 7 7"/></svg> Depot</button><small>Stand: 30.11.2026</small></header>
<main>
<h1>Was hat das Depot gekostet?</h1>
<p class="amount">31,60 €</p>
<small>2026 bis 30.11. tatsächlich abgebucht</small>
<section class="fees">
<div class="row"><span>4 Ordergebühren</span><b>19,60 €</b></div>
<div class="row"><span>Depotgebühr</span><b>12,00 €</b></div>
</section>
<article>
<small>Davon getrennt: laufende Fondskosten</small>
<strong>ca. 58,20 € im Jahr</strong>
<small>Geschätzt anhand der Fondsangaben und des Bestands vom 30.11. Bereits im Fondswert enthalten.</small>
</article>
<h2>Was ist zugeordnet?</h2>
<small>Basis: 40.000 € Depotwert am 30.11.</small>
<div class="row"><span>Länder</span><b>25 % bekannt</b></div>
<div class="split"><i style="flex:25"></i><i style="flex:75"></i></div>
<small>Deutschland 25 % · ETF-Länder nicht erfasst</small>
<div class="row"><span>Branchen</span><b>25 % bekannt</b></div>
<div class="split"><i style="flex:25"></i><i style="flex:75"></i></div>
<small>Versicherung 15 % · Industrie 10 % · 75 % offen</small>
<div class="row"><span>Fondsanbieter</span><b>75 % des Depots</b></div>
<div class="split"><i style="flex:45"></i><i style="flex:30;background:var(--ac2)"></i><i style="flex:25"></i></div>
<small>Vanguard 45 % · iShares 30 % · Einzelaktien 25 %</small>
<div class="fact"><p>Die größte Position ist der Vanguard FTSE All-World mit 45 %.</p></div>
<button>Berechnung und Datenquellen ›</button>
</main>
</div>
```

### Bildschirm 6 Variante X: Das Auszahlungsjahr

Zwölf beschriftete horizontale Monatsstreifen in zwei Halbjahresgruppen und eine Brutto-Netto-Gegenrechnung ersetzen Säulenchart, Jahreschips und unkommentierte Dividendenliste.

```html
<div id="d6x" lang="de">
<style>
@import url('https://fonts.googleapis.com/css2?family=Manrope:wght@400;500;600&family=Source+Sans+3:wght@400;500;600&display=swap');
#d6x{
 --bg:#FFFFFF;--fg:#182331;--mute:#414E60;--ac:#92144D;--ac2:#005256;--card:#F3F6FA;--line:#D5DEE8;--radius:14px;--font:"Source Sans 3",sans-serif;--font-head:"Manrope",sans-serif;--onac:#FFFFFF;--lw:1.65px;
 width:390px;height:844px;background:var(--bg);color:var(--fg);font:17px/1.3 var(--font);font-variant-numeric:tabular-nums;display:flex;flex-direction:column;overflow:hidden;
 & *{box-sizing:border-box}
 & main{flex:1;overflow:auto;padding:32px 21px 18px}
 & button{font:inherit;color:inherit;background:none;border:0;padding:0;min-height:44px;min-width:44px;text-align:left}
 & svg{fill:none;stroke:currentColor;stroke-width:var(--lw);stroke-linecap:round;stroke-linejoin:round;vertical-align:middle}
 & header,.row{display:flex;align-items:center;justify-content:space-between;gap:10px}
 & h1{font:500 26px var(--font-head);letter-spacing:-.65px;margin:0}
 & header button{color:var(--ac);font-weight:600}
 & small{display:block;font:14px/1.35 var(--font);color:var(--mute)}
 & .sum{font:400 42px/1.2 var(--font-head);letter-spacing:-1.5px;margin:14px 0 3px}
 & .tax{padding:12px 0;border-bottom:1px solid var(--line);margin-bottom:16px}
 & .tax span:last-child{text-align:right}
 & .months{display:grid;grid-template-columns:1fr 1fr;column-gap:23px;margin:10px 0}
 & .month{display:grid;grid-template-columns:30px 1fr 48px;gap:5px;align-items:center;height:28px;font:14px var(--font)}
 & .month b{text-align:right;font-weight:500}
 & .month i{height:6px;background:var(--line);border-radius:var(--radius)}
 & .month i em{display:block;height:100%;background:var(--ac2);border-radius:var(--radius)}
 & h2{font:600 20px var(--font-head);margin:19px 0 4px}
 & .credit{width:100%;display:grid;grid-template-columns:48px 1fr auto;gap:9px;align-items:center;padding:7px 0;border-bottom:1px solid var(--line)}
 & .credit b{white-space:nowrap;font-weight:500}
 & .credit time{font-size:15px;color:var(--mute)}
 & nav{display:grid;grid-template-columns:1fr 1.18fr 1.7fr 1fr .8fr;align-items:start;border-top:1px solid var(--line);padding:10px 5px 18px;background:var(--bg)}
 & nav button{text-align:center;font:14px/1.2 var(--font);overflow-wrap:anywhere;hyphens:auto;color:var(--mute)}
 & nav svg{display:block;width:25px;height:25px;margin:0 auto 5px}
 & nav [aria-current]{color:var(--ac);font-weight:600}
}
</style>
<main>
<header><h1>Ausschüttungen</h1><button>2026 <svg width="17" height="17" viewBox="0 0 24 24"><path d="M5 9l7 7 7-7"/></svg></button></header>
<p class="sum">552,00 €</p>
<small>Netto gutgeschrieben · Stand 30.11.2026</small>
<div class="row tax">
<span>616,00 €<small>Brutto</small></span>
<svg width="33" height="24" viewBox="0 0 33 24"><path d="M5 12h23"/></svg>
<span>64,00 €<small>Einbehaltene Steuer</small></span>
</div>
<small>Netto nach Monaten · in Euro</small>
<div class="months">
<section>
<div class="month">Jan<i></i><b>–</b></div>
<div class="month">Feb<i><em style="width:33.33%"></em></i><b>90 €</b></div>
<div class="month">Mär<i><em style="width:20%"></em></i><b>54 €</b></div>
<div class="month">Apr<i></i><b>–</b></div>
<div class="month">Mai<i><em style="width:100%"></em></i><b>270 €</b></div>
<div class="month">Jun<i><em style="width:23.7%"></em></i><b>64 €</b></div>
</section>
<section>
<div class="month">Jul<i></i><b>–</b></div>
<div class="month">Aug<i></i><b>–</b></div>
<div class="month">Sep<i><em style="width:27.41%"></em></i><b>74 €</b></div>
<div class="month">Okt<i></i><b>–</b></div>
<div class="month">Nov<i></i><b>–</b></div>
<div class="month">Dez<i></i><b>offen</b></div>
</section>
</div>
<small>– Keine Gutschrift erfasst. Dezember liegt nach dem Standdatum.</small>
<h2>5 Gutschriften</h2>
<button class="credit"><time>25.09.</time><span>Vanguard FTSE All-World</span><b>74,00 €</b></button>
<button class="credit"><time>25.06.</time><span>Vanguard FTSE All-World</span><b>64,00 €</b></button>
<button class="credit"><time>12.05.</time><span>Allianz</span><b>270,00 €</b></button>
<button class="credit"><time>26.03.</time><span>Vanguard FTSE All-World</span><b>54,00 €</b></button>
<button class="credit"><time>19.02.</time><span>Siemens</span><b>90,00 €</b></button>
</main>
<nav aria-label="Hauptmenü">
<button><svg viewBox="0 0 24 24"><path d="M3 7l9-4 9 4-9 4zM3 12l9 4 9-4M3 17l9 4 9-4"/></svg>Depot</button>
<button><svg viewBox="0 0 24 24"><path d="M3 8V3h5M16 3h5v5M21 16v5h-5M8 21H3v-5M7 10h10M7 14h7"/></svg>Erfassen</button>
<button aria-current="page"><svg viewBox="0 0 24 24"><path d="M5 4v7m7-9v12m7-8v5M9 11l3 3 3-3M3 16v4h18v-4"/></svg>Ausschüttungen</button>
<button><svg viewBox="0 0 24 24"><path d="M12 6Q7 2 2 4v15q5-2 10 2 5-4 10-2V4q-5-2-10 2v15M5 8l4 1"/></svg>Wissen</button>
<button><svg viewBox="0 0 24 24"><circle cx="12" cy="7" r="4"/><path d="M4 21v-2a8 6 0 0116 0v2M8 21h8"/></svg>Ich</button>
</nav>
</div>
```

### Bildschirm 6 Variante Y: Der Monatslauf

Ein durchgehendes Januar-bis-Dezember-Register verbindet Monatsmarken, einzelne Gutschriften und Steuerabzüge direkt miteinander, statt Diagramm und Transaktionsliste als voneinander getrennte Bereiche zu behandeln.

```html
<div id="d6y" lang="de">
<style>
@import url('https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@400;500;600&family=Space+Grotesk:wght@400;500;600&display=swap');
#d6y{
 --bg:#F5FAFE;--fg:#122A3A;--mute:#374F60;--ac:#064674;--ac2:#59317D;--card:#FFFFFF;--line:#CCDBE6;--radius:7px;--font:"IBM Plex Sans",sans-serif;--font-head:"Space Grotesk",sans-serif;--onac:#FFFFFF;--lw:1.5px;
 width:390px;height:844px;background:var(--bg);color:var(--fg);font:17px/1.3 var(--font);font-variant-numeric:tabular-nums;display:flex;flex-direction:column;overflow:hidden;
 & *{box-sizing:border-box}
 & main{flex:1;overflow:auto;padding:31px 21px 16px}
 & button{font:inherit;color:inherit;background:none;border:0;min-height:44px;min-width:44px;padding:0;text-align:left}
 & svg{fill:none;stroke:currentColor;stroke-width:var(--lw);stroke-linecap:round;stroke-linejoin:round;vertical-align:middle}
 & header{display:flex;justify-content:space-between;align-items:center;gap:8px}
 & h1{font:500 25px var(--font-head);margin:0}
 & header button{font-weight:500;color:var(--ac)}
 & small{font:14px/1.35 var(--font);display:block;color:var(--mute)}
 & .total{display:flex;align-items:end;justify-content:space-between;gap:9px;margin:18px 0 8px}
 & .total strong{font:400 36px/1.15 var(--font-head);letter-spacing:-1px}
 & .total span:last-child{text-align:right}
 & .rule{border-top:1px solid var(--line);margin:16px 0 7px;padding-top:9px}
 & .month{display:grid;grid-template-columns:40px 5px 1fr;align-items:center;gap:10px;min-height:26px;width:100%}
 & .month time{font-size:15px;color:var(--mute)}
 & .month>i{height:15px;background:var(--line);border-radius:var(--radius)}
 & button.month{padding:5px 0;min-height:53px}
 & button.month>i{height:40px;background:var(--ac)}
 & .booking{display:flex;justify-content:space-between;gap:6px;align-items:center}
 & .booking b{white-space:nowrap;text-align:right;font-weight:500}
 & .booking small{margin-top:2px}
 & .empty{border-bottom:1px solid var(--line)}
 & nav{display:grid;grid-template-columns:1fr 1.2fr 1.8fr 1fr .8fr;border-top:1px solid var(--line);padding:10px 4px 18px;background:var(--card);align-items:start}
 & nav button{text-align:center;font:13px/1.25 var(--font);overflow-wrap:anywhere;hyphens:auto;color:var(--mute)}
 & nav svg{display:block;width:25px;height:25px;margin:0 auto 5px}
 & nav [aria-current]{color:var(--ac);font-weight:600}
}
</style>
<main>
<header><h1>Ausschüttungen</h1><button>2026 <svg width="17" height="17" viewBox="0 0 24 24"><path d="M5 9l7 7 7-7"/></svg></button></header>
<div class="total">
<span><strong>552,00 €</strong><small>Netto erhalten</small></span>
<span>64,00 €<small>Steuer einbehalten</small></span>
</div>
<small>616,00 € brutto · Stand 30.11.2026</small>
<div class="rule"><small>Monat · Gutschrift · Nettobetrag</small></div>
<div class="month"><time>Jan</time><i></i><span class="empty"></span></div>
<button class="month"><time>Feb</time><i></i><span class="booking"><span>Siemens<small>19.02. · Steuer 10 €</small></span><b>90 €</b></span></button>
<button class="month"><time>Mär</time><i></i><span class="booking"><span>Vanguard FTSE All-World<small>26.03. · Steuer 6 €</small></span><b>54 €</b></span></button>
<div class="month"><time>Apr</time><i></i><span class="empty"></span></div>
<button class="month"><time>Mai</time><i></i><span class="booking"><span>Allianz<small>12.05. · Steuer 30 €</small></span><b>270 €</b></span></button>
<button class="month"><time>Jun</time><i></i><span class="booking"><span>Vanguard FTSE All-World<small>25.06. · Steuer 8 €</small></span><b>64 €</b></span></button>
<div class="month"><time>Jul</time><i></i><span class="empty"></span></div>
<div class="month"><time>Aug</time><i></i><span class="empty"></span></div>
<button class="month"><time>Sep</time><i></i><span class="booking"><span>Vanguard FTSE All-World<small>25.09. · Steuer 10 €</small></span><b>74 €</b></span></button>
<div class="month"><time>Okt</time><i></i><span class="empty"></span></div>
<div class="month"><time>Nov</time><i></i><span class="empty"></span></div>
<div class="month"><time>Dez</time><i></i><small>Noch nicht im Auszug</small></div>
<small style="margin-top:15px">Leere Zeilen: keine Gutschrift erfasst. Es werden nur vorhandene Belege gezeigt.</small>
</main>
<nav aria-label="Hauptmenü">
<button><svg viewBox="0 0 24 24"><path d="M3 7l9-4 9 4-9 4zM3 12l9 4 9-4M3 17l9 4 9-4"/></svg>Depot</button>
<button><svg viewBox="0 0 24 24"><path d="M3 8V3h5M16 3h5v5M21 16v5h-5M8 21H3v-5M7 10h10M7 14h7"/></svg>Erfassen</button>
<button aria-current="page"><svg viewBox="0 0 24 24"><path d="M5 4v7m7-9v12m7-8v5M9 11l3 3 3-3M3 16v4h18v-4"/></svg>Ausschüttungen</button>
<button><svg viewBox="0 0 24 24"><path d="M12 6Q7 2 2 4v15q5-2 10 2 5-4 10-2V4q-5-2-10 2v15M5 8l4 1"/></svg>Wissen</button>
<button><svg viewBox="0 0 24 24"><circle cx="12" cy="7" r="4"/><path d="M4 21v-2a8 6 0 0116 0v2M8 21h8"/></svg>Ich</button>
</nav>
</div>
```

### Bildschirm 7 Variante X: Meine Angaben und Daten

Land, Steuerangaben und lokale Datenhoheit stehen vor dem unauffälligen Abonnementstatus, während Profilbild, Benutzerkonto, Follower und verkaufsorientierte Premiumfläche entfallen.

```html
<div id="d7x" lang="de">
<style>
@import url('https://fonts.googleapis.com/css2?family=Manrope:wght@400;500;600&family=Source+Sans+3:wght@400;500;600&display=swap');
#d7x{
 --bg:#FFFFFF;--fg:#182331;--mute:#414E60;--ac:#92144D;--ac2:#005256;--card:#F3F6FA;--line:#D5DEE8;--radius:14px;--font:"Source Sans 3",sans-serif;--font-head:"Manrope",sans-serif;--onac:#FFFFFF;--lw:1.65px;
 width:390px;height:844px;background:var(--bg);color:var(--fg);font:17px/1.35 var(--font);font-variant-numeric:tabular-nums;display:flex;flex-direction:column;overflow:hidden;
 & *{box-sizing:border-box}
 & main{flex:1;overflow:auto;padding:35px 22px 19px}
 & button{font:inherit;color:inherit;background:none;border:0;min-height:44px;min-width:44px;text-align:left;padding:0}
 & svg{fill:none;stroke:currentColor;stroke-width:var(--lw);stroke-linecap:round;stroke-linejoin:round;vertical-align:middle}
 & h1{font:500 32px var(--font-head);letter-spacing:-.7px;margin:0 0 7px}
 & h2{font:600 20px var(--font-head);margin:23px 0 8px}
 & small{display:block;font:14px/1.35 var(--font);color:var(--mute)}
 & .privacy{display:flex;align-items:center;gap:12px;margin-bottom:21px}
 & .privacy svg{color:var(--ac2);flex-shrink:0}
 & .countries{display:flex;gap:9px;margin:9px 0 12px}
 & .countries button{flex:1;border:1px solid var(--line);border-radius:var(--radius);text-align:center;font-weight:500}
 & .countries [aria-pressed=true]{color:var(--ac);border:2px solid var(--ac);background:var(--card)}
 & .item{display:flex;width:100%;align-items:center;justify-content:space-between;gap:10px;padding:11px 0;border-bottom:1px solid var(--line)}
 & .item span:last-child{text-align:right;color:var(--ac)}
 & .exports{display:flex;gap:11px;margin:9px 0}
 & .exports button{flex:1;color:var(--ac);background:var(--card);border-radius:var(--radius);text-align:center}
 & .danger{color:var(--ac);margin-top:4px}
 & .subscription{border-left:2px solid var(--ac2);padding-left:13px;margin-top:18px}
 & .subscription .item{border:0;padding:0}
 & nav{display:grid;grid-template-columns:1fr 1.18fr 1.7fr 1fr .8fr;align-items:start;border-top:1px solid var(--line);padding:10px 5px 18px;background:var(--bg)}
 & nav button{text-align:center;font:14px/1.2 var(--font);overflow-wrap:anywhere;hyphens:auto;color:var(--mute)}
 & nav svg{display:block;width:25px;height:25px;margin:0 auto 5px}
 & nav [aria-current]{color:var(--ac);font-weight:600}
}
</style>
<main>
<h1>Ich</h1>
<div class="privacy">
<svg width="31" height="34" viewBox="0 0 31 34"><path d="M8 2h15q3 0 3 3v24q0 3-3 3H8q-3 0-3-3V5q0-3 3-3zM13 28h5M10 15l4 4 7-8"/></svg>
<span>Auf diesem iPhone gespeichert<small>Kein Benutzerkonto erforderlich.</small></span>
</div>
<h2>Land für Steuerangaben</h2>
<div class="countries">
<button aria-pressed="true">DE</button>
<button aria-pressed="false">AT</button>
<button aria-pressed="false">CH</button>
</div>
<small>Deutschland · Übersicht, keine Steuerberatung</small>
<button class="item"><span>Freistellungsauftrag<small>Bank A · 2026 · Stand 30.11.</small></span><span>800 € ›</span></button>
<button class="item"><span>Sprache</span><span>Wie das iPhone ›</span></button>
<small style="margin-top:9px">DE · EN · FR · ES · IT · PT · NL · PL</small>
<h2>Meine Daten</h2>
<small>Depot und Buchungen exportieren</small>
<div class="exports">
<button><svg width="20" height="20" viewBox="0 0 24 24"><path d="M12 3v12M7 10l5 5 5-5M4 15v6h16v-6"/></svg> CSV</button>
<button><svg width="20" height="20" viewBox="0 0 24 24"><path d="M5 3h10l4 4v14H5zM15 3v5h4M8 12h8M8 16h6"/></svg> PDF</button>
</div>
<button class="danger">Alle Daten löschen …</button>
<div class="subscription">
<button class="item"><span>Plus · Jahresabo<small>Aktiv</small></span><span>Verwalten ›</span></button>
</div>
<button class="item"><span>Dokumentauswertung</span><span>Nur lokal ›</span></button>
<button class="item"><span>Datenschutz und Hinweise</span><span>›</span></button>
</main>
<nav aria-label="Hauptmenü">
<button><svg viewBox="0 0 24 24"><path d="M3 7l9-4 9 4-9 4zM3 12l9 4 9-4M3 17l9 4 9-4"/></svg>Depot</button>
<button><svg viewBox="0 0 24 24"><path d="M3 8V3h5M16 3h5v5M21 16v5h-5M8 21H3v-5M7 10h10M7 14h7"/></svg>Erfassen</button>
<button><svg viewBox="0 0 24 24"><path d="M5 4v7m7-9v12m7-8v5M9 11l3 3 3-3M3 16v4h18v-4"/></svg>Ausschüttungen</button>
<button><svg viewBox="0 0 24 24"><path d="M12 6Q7 2 2 4v15q5-2 10 2 5-4 10-2V4q-5-2-10 2v15M5 8l4 1"/></svg>Wissen</button>
<button aria-current="page"><svg viewBox="0 0 24 24"><circle cx="12" cy="7" r="4"/><path d="M4 21v-2a8 6 0 0116 0v2M8 21h8"/></svg>Ich</button>
</nav>
</div>
```

### Bildschirm 7 Variante Y: Der persönliche Datenraum

Eine eigene Darstellung des lokalen Speicherorts, ein kompakter Einstellungsabschnitt und räumlich getrennte Verwaltungsaktionen ersetzen die soziale Profilseite mit Premiumbanner und zwei allgemeinen Optionslisten.

```html
<div id="d7y" lang="de">
<style>
@import url('https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600&family=Plus+Jakarta+Sans:wght@400;500;600&display=swap');
#d7y{
 --bg:#FAF9FE;--fg:#24202E;--mute:#494457;--ac:#552681;--ac2:#803044;--card:#FFFFFF;--line:#DED9E9;--radius:20px;--font:"DM Sans",sans-serif;--font-head:"Plus Jakarta Sans",sans-serif;--onac:#FFFFFF;--lw:1.8px;
 width:390px;height:844px;background:var(--bg);color:var(--fg);font:17px/1.35 var(--font);font-variant-numeric:tabular-nums;display:flex;flex-direction:column;overflow:hidden;
 & *{box-sizing:border-box}
 & main{flex:1;overflow:auto;padding:34px 22px 20px}
 & button{font:inherit;color:inherit;background:none;border:0;padding:0;min-height:44px;min-width:44px;text-align:left}
 & svg{fill:none;stroke:currentColor;stroke-width:var(--lw);stroke-linecap:round;stroke-linejoin:round;vertical-align:middle}
 & h1{font:500 29px var(--font-head);letter-spacing:-.6px;margin:0 0 17px}
 & h2{font:500 21px var(--font-head);margin:23px 0 7px}
 & small{display:block;font:14px/1.4 var(--font);color:var(--mute)}
 & article{display:flex;align-items:center;gap:17px;background:var(--card);border-radius:var(--radius);padding:17px}
 & article svg{color:var(--ac);flex-shrink:0}
 & article strong{font:500 20px var(--font-head);display:block;margin-bottom:6px}
 & .action{color:var(--ac);font-weight:500}
 & .line{display:flex;align-items:center;justify-content:space-between;gap:12px;width:100%;border-bottom:1px solid var(--line);padding:11px 0}
 & .line span:last-child{text-align:right;color:var(--ac)}
 & .language{margin-top:7px}
 & .tools{margin:17px 0 0;display:flex;gap:18px;align-items:center}
 & .tools button{color:var(--ac);font-weight:500}
 & .subscription{display:flex;justify-content:space-between;align-items:center;gap:12px;border-block:1px solid var(--line);padding:10px 0;margin-top:13px}
 & .subscription button{color:var(--ac)}
 & .delete{color:var(--ac2);margin-top:8px}
 & nav{display:grid;grid-template-columns:1fr 1.18fr 1.8fr 1fr .8fr;align-items:start;border-top:1px solid var(--line);background:var(--card);padding:10px 4px 18px}
 & nav button{text-align:center;font:13px/1.25 var(--font);overflow-wrap:anywhere;hyphens:auto;color:var(--mute)}
 & nav svg{display:block;width:25px;height:25px;margin:0 auto 5px}
 & nav [aria-current]{color:var(--ac);font-weight:600}
}
</style>
<main>
<h1>Meine Einstellungen</h1>
<article>
<svg width="66" height="85" viewBox="0 0 66 85">
<path d="M17 3h32q5 0 5 5v69q0 5-5 5H17q-5 0-5-5V8q0-5 5-5zM27 76h12M27 8h12"/>
<path d="M20 26h18l8 8v25H20zM38 26v9h8M25 42h16M25 48h12M25 54h8"/>
<path d="M5 34v18M61 34v18"/>
</svg>
<span><strong>Auf diesem Gerät</strong><small>Depot und Unterlagen werden lokal gespeichert. Keine Bankverbindung.</small></span>
</article>
<button class="action">Dokumenterkennung: nur lokal ›</button>
<h2>Persönliche Angaben</h2>
<button class="line"><span>Steuerland<small>DE · AT · CH</small></span><span>Deutschland ›</span></button>
<button class="line"><span>Freistellungsauftrag<small>Bank A · 2026 · Stand 30.11.</small></span><span>800 € ›</span></button>
<button class="line"><span>Sprache</span><span>Wie das iPhone ›</span></button>
<small class="language">DE · EN · FR · ES · IT · PT · NL · PL</small>
<h2>Unterlagen mitnehmen</h2>
<div class="tools">
<button><svg width="22" height="22" viewBox="0 0 24 24"><path d="M12 3v12M7 10l5 5 5-5M4 15v6h16v-6"/></svg> CSV exportieren</button>
<button>PDF erstellen</button>
</div>
<div class="subscription">
<span>Plus<small>Jahresabo aktiv</small></span>
<button>Abo verwalten ›</button>
</div>
<button class="action">Datenschutz und Hinweise ›</button>
<br>
<button class="delete">Lokale Daten löschen …</button>
<small>Löscht das Depot auf diesem Gerät, nicht das Abonnement.</small>
</main>
<nav aria-label="Hauptmenü">
<button><svg viewBox="0 0 24 24"><path d="M3 7l9-4 9 4-9 4zM3 12l9 4 9-4M3 17l9 4 9-4"/></svg>Depot</button>
<button><svg viewBox="0 0 24 24"><path d="M3 8V3h5M16 3h5v5M21 16v5h-5M8 21H3v-5M7 10h10M7 14h7"/></svg>Erfassen</button>
<button><svg viewBox="0 0 24 24"><path d="M5 4v7m7-9v12m7-8v5M9 11l3 3 3-3M3 16v4h18v-4"/></svg>Ausschüttungen</button>
<button><svg viewBox="0 0 24 24"><path d="M12 6Q7 2 2 4v15q5-2 10 2 5-4 10-2V4q-5-2-10 2v15M5 8l4 1"/></svg>Wissen</button>
<button aria-current="page"><svg viewBox="0 0 24 24"><circle cx="12" cy="7" r="4"/><path d="M4 21v-2a8 6 0 0116 0v2M8 21h8"/></svg>Ich</button>
</nav>
</div>
```

## 3. Empfehlung

### Bester Grundstil: A – Lichtmaß

**Ich würde Lichtmaß bauen.** Nicht drei Stile innerhalb derselben App mischen. Die gewählten Y-Varianten übernehmen in der Umsetzung die Farben, Schriften, Linienbreiten und Radien von Lichtmaß, behalten aber ihren jeweiligen Aufbau.

Der wichtigste Grund für die Wahl ist nicht die Himbeerfarbe. Es ist die Möglichkeit, mit einer eigenen, wiedererkennbaren Formensprache aus Messstrichen, Gegenrechnungen und dokumentierten Werten auszukommen, ohne die App durch dekorative Elemente schwer zu machen.

| Bildschirm | Wahl | Ausschlaggebender Grund | Vor Umsetzung ändern |
|---|---|---|---|
| **1 · Depot** | **X** | Die eigenen Kernfunktionen sind sofort erkennbar. Y sieht trotz des anderen Aufbaus stärker nach gewöhnlichem Depot-Tracker aus. | Das Zählwerk muss auch vierstellige Aufträge und Centbeträge tragen. Den Einstieg in die Auswertung dauerhaft sichtbar halten. |
| **2 · Erfassen** | **X** | Die Erkennung durch Vergleich mit der Quelle überprüfen zu können, ist wertvoller als eine schöne Eingabemaske. | Die automatische Gegenrechnung aus Y übernehmen. Bei unsicherer Erkennung vor dem Speichern eine ausdrückliche Prüfung verlangen. |
| **3 · Wissen und Menü** | **X** | Die Erklärung einer tatsächlich angefallenen Gebühr ist wesentlich eigenständiger als ein allgemeines Börsenwörterbuch. | Die Frageansicht aus Y als zusätzlichen Zugang zum Wörterbuch anbieten. |
| **4 · Position** | **Y** | Die Stückgeschichte erklärt auch ohne Börsenerfahrung, wie ein Bestand entstanden ist. Sie ist besonders eigenständig. | Den aktuellen dokumentierten Positionswert näher an die Stückzahl rücken. Längere Kaufhistorien zunächst zusammenfassen. |
| **5 · Auswertung** | **X** | Die Gewichtswaage ist ein wiedererkennbares Produktelement. Der Kostenabschnitt macht den Unterschied zwischen tatsächlich gezahlten und geschätzten Kosten sichtbar. | Die Datenabdeckung aus Y übernehmen. Die Branchen und Länder nur mit belastbarer Quelle ausweisen. |
| **6 · Ausschüttungen** | **X** | Die zwölf Monatsstreifen geben einen schnellen Jahresüberblick, ohne den üblichen Dividendenchart zu kopieren. | Beim Antippen einer Gutschrift die Brutto-Steuer-Netto-Aufteilung aus Y zeigen. |
| **7 · Ich** | **Y** | Lokale Speicherung und Datenkontrolle sind hier das eigentliche Vertrauensversprechen. Das Abo wird nicht künstlich zum Mittelpunkt gemacht. | Die direkte Länderauswahl aus X übernehmen. Löschen nur mit eigener Bestätigung und eindeutiger Erklärung der Folgen. |

### Strenge Gegenprüfung der empfohlenen Kombination

| Anforderung | Urteil | Begründung |
|---|---|---|
| Leicht und modern | **Entwurf erfüllt** | Weißraum, leichte Zahlen, weitgehend offene Flächen, keine schweren Bänder oder Papiernachahmungen. |
| Eigenständige Farbwelt | **Erfüllt** | Himbeere, dunkles Petrol und kühles Weiß statt der genannten Hauskombinationen. |
| Eigenständige Schrift | **Erfüllt** | Kombination zweier eigener Schriftfamilien, keine reine Systemschrift. |
| Eigenständige Formen | **Erfüllt** | Messleisten, Zählwerk, Rechenklammern, Kaufspur und Monatsstreifen. |
| Eigenständige Symbole | **Erfüllt im Entwurf** | Selbst gezeichnete SVG-Pfade; keine übernommenen Firmenlogos oder Symbolbibliotheken. |
| Eigenständige Startanordnung | **Erfüllt** | Dokumentierter Wert, Freistellung und bezahlte Gebühren statt Performancechart. |
| Eigenständige Wortwahl | **Erfüllt** | Eigene Unterlagen, Herkunft der Zahlen und verständliche Rechnungen statt Marktbeobachtung. |
| Mindestens drei Aufbauunterschiede je Bildschirm | **Nach Sichtvergleich erfüllt** | Die Unterschiede sind jeweils unmittelbar vor dem betreffenden HTML-Entwurf benannt. |
| Höchstens ein KI-Standardmuster | **Nach gestalterischer Einschätzung erfüllt** | Keine gleichförmige Kartenlandschaft, keine Kachelmatrix, keine Verlaufsflächen, keine dekorativen Symbolkreise. |
| Schriftgrößen und Tippflächen | **Im CSS vorgesehen** | Lesetext 17 px, Nebentext mindestens 13 px, Bedienelemente grundsätzlich mindestens 44 px. Tatsächliche Maße durch Rendering prüfen. |
| Textkontrast ≥ 7:1 | **Noch nicht abgenommen** | Dunkle Textfarben sind vorgesehen; jede tatsächlich verwendete Kombination muss automatisiert geprüft werden. |
| Acht Sprachen | **Noch nicht abgenommen** | Flexible Inhaltsbereiche sind vorhanden. Die fünfteilige Navigation ist der kritischste Bereich, insbesondere bei langen Übersetzungen. |
| App-Store-Eigenständigkeit | **Keine Freigabegarantie** | Gestaltung allein genügt nicht. Entscheidend ist der tatsächlich funktionierende, eigenständige dokumentbasierte Nutzen. |

**Mein abschließendes Urteil:** Der stärkste Bildschirm dieser App ist nicht das Depot. Es ist **2X – die überprüfbare Übernahme einer eigenen Abrechnung**. Erst dadurch werden Kosten, Ausschüttungen, Einstand und Steuerübersicht zu einem zusammenhängenden Produkt.

Eine hübsche Depotübersicht ohne laufende Kurse ist gegenüber etablierten Trackern ein schwaches Angebot. Eine App, die meine eigenen Finanzunterlagen nachvollziehbar aufschlüsselt und mir jede Zahl erklären kann, hat dagegen einen eigenständigen Grund, installiert und wiederholt benutzt zu werden. Darauf würde ich die gesamte Gestaltung ausrichten.
