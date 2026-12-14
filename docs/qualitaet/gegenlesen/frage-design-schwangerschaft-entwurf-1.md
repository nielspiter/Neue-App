# Gegenlesen: frage-design-schwangerschaft-entwurf-1

Stand: 2026-12-14 20:11 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft-soll.md docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft/m-1.jpg docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft/m-2.jpg docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft/m-3.jpg docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft/m-4.jpg docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft/m-5.jpg docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft/m-6.jpg · geschätzte Kosten: 1.00 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil

### Nachtmaß

**Inspiration:** Ein sorgfältig gesetztes naturkundliches Handbuch trifft auf die beleuchteten Messinstrumente eines Nachtzugs – präzise, ruhig und auch um drei Uhr morgens lesbar.

| Merkmal | Entscheidung |
|---|---|
| Grundfarbe | Tiefes Tintenblau statt reinem Schwarz |
| Hauptakzent | Helles Schwefelgelb für die wichtigste Handlung und die aktuelle Zeitangabe |
| Zweitakzent | Eisblau für Verbindungen, Messungen und Navigation |
| Fließtext und Zahlen | IBM Plex Sans, 400/500/600/700 |
| Überschriften | Source Serif 4, 500/600/700 |
| Formensprache | Offene Flächen, angeschnittene Register, horizontale Lineale, wenige kurze Ecken |
| Hierarchie | Große Zeitangabe, redaktionelle Überschrift, Gebrauchstext, nachgeordnete Beschriftung |
| Illustrationen | Eigene einfarbige Strichzeichnungen mit sachlichem Bezug, keine dekorativen Babyfiguren |
| Bedienprinzip | Information oben, häufige Handlung in Daumenreichweite, kritische Hinweise nicht hinter einem Informationsknopf |

**Zwei verbindliche Markenzeichen auf „Heute“:**

1. **Das Tagesplus:** Die Schwangerschaftswoche wird als typografische Gleichung gesetzt. Das gelbe Plus ist das wiedererkennbare Satzzeichen der App.
2. **Das Erntemaß:** Das Lebensmittel erscheint als eigens gezeichnetes Exponat an einem Lineal. Der Größenvergleich wird tatsächlich visualisiert, statt lediglich ein Lebensmittel neben eine Zahl zu setzen.

Ein drittes, untergeordnetes Motiv ist das **Terminblatt** mit abgesetztem Datumsfeld.

### CSS-Variablen

```css
:root {
  --bg: #101C2C;
  --card: #192B40;
  --ink: #F1F5F9;
  --sub: #B3C5D8;
  --line: #49617B;
  --hair: #30465F;
  --ac: #F5D875;
  --onac: #172334;
  --ac2: #91D5FA;
  --warn: #FFB099;
  --ok: #94E1CB;
  --tint: #233D56;
  --radius: 6px;
  --rule: 1px;
  --font: "IBM Plex Sans", sans-serif;
  --font-head: "Source Serif 4", serif;
  --font-num: "IBM Plex Sans", sans-serif;
}
```

### Einordnung und Annahmen

| Wissensstand | Einordnung |
|---|---|
| **Sicher – aus dem Auftrag** | Funktionsumfang, Preise, kostenlose Kernfunktionen, Navigation, Ausschlüsse und dargestellte Vergleichsbildschirme. |
| **Sicher – rechnerisch** | 23+4 bedeutet 23 abgeschlossene Wochen und vier Tage, also die **24. Schwangerschaftswoche**. Bis 40+0 verbleiben 115 Tage. Am 14. Dezember 2026 ergibt das den 8. April 2027 als errechneten Termin. |
| **Aus dem Gedächtnis** | Beide vorgeschlagenen Schriftfamilien sind bei Google Fonts verfügbar. Die medizinischen Beispieltexte orientieren sich an allgemein bekannten Schwangerschaftsempfehlungen; sie sind nicht aktuell fachredaktionell geprüft. |
| **Entwurfsentscheidung** | Die Größenangaben sind gerundete Beispielwerte, keine individuellen Messwerte. Der Wehen-Timer zeigt eine andere Beispielsituation als „Heute“, nämlich 39+2. |
| **Schätzung** | Lesbarkeit, Platzbedarf, Wirkung und Bedienbarkeit sind gestalterisch eingeschätzt. Die HTML-Blöcke sind nicht im Browser oder auf einem iPhone vermessen. |

**Zwei Widersprüche zum Ausgangsmaterial:**

- M-6 zeigt **kein Ergebnis einer Essensprüfung**, sondern eine Lebensmittel- und Artikelsuche. Ich entwerfe das geforderte Ergebnis, nicht eine Variante dieser Suchseite.
- Die Grenze von 200 mg Koffein sollte nicht wie ein täglich zu erreichendes Ziel aussehen. Deshalb verwende ich eine begrenzte Messskala ohne Belohnungseffekt.

Die Schriftfamilien müssen im umgebenden Dokument geladen sein. Alle Zeichnungen sind Bestandteil des jeweiligen HTML-Blocks. Die dunkle Darstellung ist eine bewusste Grundgestaltung, kein automatisch invertierter Tagesmodus.

---

## 2. Zwölf statische Bildschirmvarianten

### 1-a Heute – Das Erntemaß: Anstelle der zentralen Babyabbildung führen eine typografische Zeitangabe, ein gezeichnetes Größenlineal und ein direkt bedienbares Tagesprotokoll durch den Bildschirm.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
<div style="height:46px;box-sizing:border-box;padding:13px 25px;font-weight:600">9:41<svg width="54" height="16" style="float:right;fill:var(--ink)"><path d="M0 14v-3h3v3zM5 14V8h3v6zM10 14V5h3v9zM15 14V2h3v12zM27 3h23v10H27zM51 6h2v4h-2z"/></svg></div>
<div style="padding:7px 21px;font-size:16px;line-height:1.3">
<div style="color:var(--sub)">Montag, 14. Dezember<span style="float:right">2. Trimester</span></div>
<div style="display:flex;align-items:center;justify-content:space-between;margin:8px 0 14px">
<div><div style="font:600 76px/1 var(--font-num);letter-spacing:-4px">23<span style="color:var(--ac)">+</span>4</div><span style="color:var(--sub)">Wochen + Tage</span></div>
<div style="text-align:right"><div style="font:600 29px/1.3 var(--font-head)">115 Tage</div><div style="color:var(--sub)">bis 8. April</div></div>
</div>
<div style="border-top:var(--rule) solid var(--line);padding-top:12px">
<span style="float:right;color:var(--sub);padding-top:5px">ca. 30 cm · 600 g</span>
<div style="font:600 23px var(--font-head)">Ein Maiskolben</div>
<svg viewBox="0 0 348 94" width="348" height="94" style="display:block">
<g style="fill:none;stroke:var(--ac);stroke-width:calc(1.6 * var(--rule))">
<path d="M20 34Q31 13 80 12L270 14Q312 15 329 30Q310 48 263 49L75 51Q31 49 20 34Z"/>
<path d="M55 16Q150 23 308 21M43 25Q140 33 322 30M47 36Q150 42 311 39M71 13Q83 30 71 50M88 13Q100 30 88 50M105 13Q117 30 105 50M122 13Q134 30 122 50M139 13Q151 30 139 50M156 13Q168 30 156 50M173 13Q185 30 173 50M190 13Q202 30 190 50M207 13Q219 30 207 50M224 13Q236 30 224 50M241 13Q253 30 241 49M258 14Q270 30 258 49M275 15Q287 30 275 47M292 17Q304 30 292 44"/>
</g>
<path d="M15 42Q57 58 164 55Q91 45 53 26L17 31Z M18 30Q48 3 137 4Q72 12 29 39Z" style="fill:var(--tint);stroke:var(--ac2);stroke-width:calc(1.5 * var(--rule))"/>
<path d="M14 63H329M14 60v12M45 63v5M77 63v5M108 63v5M119 60v12M150 63v5M182 63v5M213 63v5M224 60v12M255 63v5M287 63v5M329 60v12" style="fill:none;stroke:var(--line);stroke-width:var(--rule)"/>
<g style="fill:var(--sub);font:13px var(--font-num)"><text x="10" y="88">0</text><text x="111" y="88">10</text><text x="216" y="88">20</text><text x="304" y="88">30 cm</text></g>
</svg>
</div>
<div style="display:flex;align-items:center;background:var(--card);border-left:calc(4 * var(--rule)) solid var(--ac2);margin:8px 0 15px;padding:10px 12px;gap:17px">
<div style="text-align:center;color:var(--ac2);font-size:13px">FR DEZ<div style="font:600 30px/1 var(--font-num)">18</div></div>
<div style="flex:1"><b style="font-size:18px">Vorsorge</b><div style="color:var(--sub)">10:30 · Praxis Weber</div></div><span style="font-size:24px">›</span>
</div>
<div style="font:600 21px var(--font-head);margin-bottom:3px">Schnell eintragen</div>
<div style="line-height:44px">
<div style="border-bottom:var(--rule) solid var(--hair)"><span style="float:right;color:var(--ac2)">→</span>Tritte zählen</div>
<div style="border-bottom:var(--rule) solid var(--hair)"><span style="float:right;color:var(--ac2)">→</span>Wehen messen</div>
<div><span style="float:right;color:var(--ac2)">+</span>Gewicht eintragen</div>
</div>
<div style="border-top:var(--rule) solid var(--line);padding-top:12px">
<div style="display:flex;align-items:center;gap:12px;height:36px"><span style="background:var(--ac);color:var(--onac);padding:2px 6px;border-radius:var(--radius)">✓</span>Folsäure<span style="margin-left:20px;border:var(--rule) solid var(--sub);width:23px;height:23px;border-radius:var(--radius)"></span>Jod</div>
<div style="margin:11px 0 8px"><span style="float:right;color:var(--sub)">80 von max. 200 mg</span>Koffein heute</div>
<div style="height:7px;background:var(--hair)"><div style="width:40%;height:100%;background:var(--ac2)"></div></div>
<div style="color:var(--ac2);margin-top:9px">+ Getränk eintragen</div>
</div>
</div>
<nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:69px 69px 110px 92px 50px;align-items:center;text-align:center;padding:10px 0 34px;background:var(--card);border-top:var(--rule) solid var(--line);font-size:14px;line-height:44px;font-weight:600;color:var(--sub)"><b style="color:var(--ac);border-bottom:calc(3 * var(--rule)) solid var(--ac)">Heute</b><span>Woche</span><span style="background:var(--tint);color:var(--ac2);border-radius:var(--radius)">Essen prüfen</span><span>Werkzeuge</span><span>Ich</span></nav>
</div>
```

### 1-b Heute – Das Terminblatt: Der nächste reale Termin erhält Vorrang, während ein senkrechtes Größenmaß und die danebenliegenden Handlungen die übliche mittige Bildschirmaufteilung ersetzen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
<div style="height:46px;box-sizing:border-box;padding:13px 25px;font-weight:600">9:41<svg width="54" height="16" style="float:right;fill:var(--ink)"><path d="M0 14v-3h3v3zM5 14V8h3v6zM10 14V5h3v9zM15 14V2h3v12zM27 3h23v10H27zM51 6h2v4h-2z"/></svg></div>
<div style="padding:7px 20px;font-size:16px">
<div style="display:flex;justify-content:space-between;align-items:end">
<div><div style="color:var(--sub)">Mo, 14. Dezember</div><div style="font:600 61px/1.15 var(--font-num);letter-spacing:-3px">23<span style="color:var(--ac)">+</span>4</div></div>
<div style="text-align:right;padding-bottom:6px"><div style="font:600 24px var(--font-head)">Noch 115 Tage</div><div style="color:var(--sub)">Termin: 8. April</div></div>
</div>
<div style="display:flex;margin:17px -20px 20px;background:var(--card);align-items:stretch">
<div style="background:var(--ac);color:var(--onac);width:91px;text-align:center;padding:12px 0;font-weight:600">Freitag<div style="font:600 44px/1 var(--font-num)">18</div>Dezember</div>
<div style="padding:13px 17px;flex:1"><span style="font-size:14px;color:var(--sub)">Nächster Termin</span><div style="font:600 25px var(--font-head);margin:3px 0">Vorsorge</div><div>10:30 · Praxis Weber <span style="float:right;color:var(--ac2)">→</span></div></div>
</div>
<div style="display:flex;gap:19px;height:250px">
<div style="width:119px;border-right:var(--rule) solid var(--line)">
<svg viewBox="0 0 115 190" width="115" height="190">
<path d="M25 9V175M17 9h12M20 26h5M20 43h5M17 64h12M20 83h5M20 101h5M17 120h12M20 139h5M20 157h5M17 175h12" style="stroke:var(--sub);stroke-width:var(--rule);fill:none"/>
<g style="font:12px var(--font-num);fill:var(--sub)"><text x="0" y="13">30</text><text x="0" y="68">20</text><text x="0" y="124">10</text><text x="7" y="180">0</text></g>
<g style="stroke:var(--ac);stroke-width:calc(1.5 * var(--rule));fill:none">
<path d="M70 10Q98 15 94 99Q96 151 70 173Q44 151 45 87Q40 18 70 10Z"/>
<path d="M55 22Q48 104 63 153M66 12Q60 110 70 165M76 13Q85 100 75 159M86 23Q93 108 82 148M48 32Q68 24 91 32M45 44Q68 36 94 44M45 56Q68 48 94 56M45 68Q68 60 94 68M45 80Q68 72 94 80M45 92Q68 84 94 92M46 104Q68 96 94 104M48 116Q68 108 92 116M49 128Q68 120 90 128M53 140Q68 132 87 140"/>
</g>
<path d="M70 175Q33 147 36 73Q43 133 82 159Z M70 175Q105 152 104 68Q91 120 63 161Z" style="fill:var(--tint);stroke:var(--ac2);stroke-width:calc(1.5 * var(--rule))"/>
</svg>
<div style="font-weight:600">Maiskolben</div><div style="font-size:14px;color:var(--sub)">ca. 30 cm<br>ca. 600 g</div>
</div>
<div style="flex:1;padding-top:4px">
<div style="font:600 23px var(--font-head);margin-bottom:11px">Eintragen</div>
<div style="padding:14px 0;border-bottom:var(--rule) solid var(--hair)"><span style="float:right;color:var(--ac2)">→</span>Tritte zählen</div>
<div style="padding:14px 0;border-bottom:var(--rule) solid var(--hair)"><span style="float:right;color:var(--ac2)">→</span>Wehen messen</div>
<div style="padding:14px 0"><span style="float:right;color:var(--ac2)">+</span>Gewicht</div>
<div style="color:var(--ac2);margin-top:11px">Zur 24. Woche →</div>
</div>
</div>
<div style="border-top:var(--rule) solid var(--line);margin-top:15px;padding-top:12px">
<div style="font:600 23px var(--font-head)">Tagesprotokoll</div>
<div style="line-height:42px;border-bottom:var(--rule) solid var(--hair)">Folsäure<span style="float:right;color:var(--ok)">✓ Genommen</span></div>
<div style="line-height:42px;border-bottom:var(--rule) solid var(--hair)">Jod<span style="float:right;color:var(--ac2)">Abhaken</span></div>
<div style="line-height:42px">Koffein<span style="float:right">80 / 200 mg <b style="color:var(--ac2);margin-left:8px">+</b></span></div>
<div style="height:6px;background:var(--hair)"><div style="background:var(--ac2);width:40%;height:100%"></div></div>
</div>
</div>
<nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:69px 69px 110px 92px 50px;align-items:center;text-align:center;padding:10px 0 34px;background:var(--card);border-top:var(--rule) solid var(--line);font-size:14px;line-height:44px;font-weight:600;color:var(--sub)"><b style="color:var(--ac);border-bottom:calc(3 * var(--rule)) solid var(--ac)">Heute</b><span>Woche</span><span style="background:var(--tint);color:var(--ac2);border-radius:var(--radius)">Essen prüfen</span><span>Werkzeuge</span><span>Ich</span></nav>
</div>
```

### 2-a Wehen-Timer – Das Zeitprotokoll: Ein waagerechtes Dauerkdiagramm, ein sichtbarer Sicherheitshinweis und eine breite Stopptaste am unteren Rand ersetzen den dominierenden Kreis und die reine Wertetabelle.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
<div style="height:46px;box-sizing:border-box;padding:13px 25px;font-weight:600">9:41<svg width="54" height="16" style="float:right;fill:var(--ink)"><path d="M0 14v-3h3v3zM5 14V8h3v6zM10 14V5h3v9zM15 14V2h3v12zM27 3h23v10H27zM51 6h2v4h-2z"/></svg></div>
<div style="padding:6px 21px;font-size:16px;line-height:1.35">
<div style="color:var(--ac2);margin-bottom:16px">‹ Werkzeuge<span style="float:right;color:var(--sub)">39+2</span></div>
<div style="font:600 31px var(--font-head)">Wehen messen</div>
<div style="display:flex;gap:19px;align-items:center;margin:9px 0 20px">
<div style="font:600 74px/1 var(--font-num);letter-spacing:-3px;color:var(--ac);font-variant-numeric:tabular-nums">00:42</div>
<div style="color:var(--sub);font-size:15px"><b style="color:var(--ink)">Läuft</b><br>seit 09:41</div>
</div>
<div style="background:var(--card);padding:11px 13px;margin-bottom:17px;display:flex;justify-content:space-between;align-items:center"><span>Letzter Abstand<br><span style="font-size:14px;color:var(--sub)">Von Beginn zu Beginn</span></span><b style="font:600 27px var(--font-num)">05:00</b></div>
<div style="font:600 22px var(--font-head)">Dauer der letzten Wehen</div>
<div style="font-size:14px;color:var(--sub);margin:9px 0 4px"><span style="float:right">Min : Sek</span>Beginn</div>
<div style="font-variant-numeric:tabular-nums">
<div style="display:grid;grid-template-columns:60px 1fr 57px;align-items:center;height:34px">09:36<div style="height:9px;background:var(--ac2);width:100%"></div><b style="text-align:right">01:00</b></div>
<div style="display:grid;grid-template-columns:60px 1fr 57px;align-items:center;height:34px">09:30<div style="height:9px;background:var(--ac2);width:90%"></div><b style="text-align:right">00:54</b></div>
<div style="display:grid;grid-template-columns:60px 1fr 57px;align-items:center;height:34px">09:23<div style="height:9px;background:var(--ac2);width:80%"></div><b style="text-align:right">00:48</b></div>
</div>
<div style="color:var(--ac2);margin-top:6px">Gesamtes Protokoll →</div>
<div style="border-top:var(--rule) solid var(--line);margin-top:16px;padding-top:13px">
<b>5–1–1 ist eine Faustregel</b>
<div style="color:var(--sub);margin-top:5px">Etwa alle 5 Minuten, je 1 Minute lang, seit 1 Stunde. Im Zweifel früher anrufen.</div>
</div>
<div style="border-left:calc(3 * var(--rule)) solid var(--warn);padding-left:11px;margin-top:15px;font-size:15px">
<b style="color:var(--warn)">Blutung, Fruchtwasserabgang oder starke Schmerzen?</b> Sofort die Klinik anrufen. Bei akuter Gefahr: 112.
</div>
</div>
<div style="position:absolute;bottom:109px;left:20px;right:20px;background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:19px 20px;font-size:21px;font-weight:600;text-align:center"><svg width="16" height="16" style="fill:var(--onac);margin-right:12px"><path d="M0 0H16V16H0Z"/></svg>Wehe beenden</div>
<nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:69px 69px 110px 92px 50px;align-items:center;text-align:center;padding:10px 0 34px;background:var(--card);border-top:var(--rule) solid var(--line);font-size:14px;line-height:44px;font-weight:600;color:var(--sub)"><span>Heute</span><span>Woche</span><span style="background:var(--tint);color:var(--ac2);border-radius:var(--radius)">Essen prüfen</span><b style="color:var(--ac);border-bottom:calc(3 * var(--rule)) solid var(--ac)">Werkzeuge</b><span>Ich</span></nav>
</div>
```

### 2-b Wehen-Timer – Die Abstandsspur: Eine maßstäbliche Zeitachse macht die Abstände zum Hauptelement, während laufende Messung und Stopptaste gemeinsam die untere Bedienzone bilden.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
<div style="height:46px;box-sizing:border-box;padding:13px 25px;font-weight:600">9:41<svg width="54" height="16" style="float:right;fill:var(--ink)"><path d="M0 14v-3h3v3zM5 14V8h3v6zM10 14V5h3v9zM15 14V2h3v12zM27 3h23v10H27zM51 6h2v4h-2z"/></svg></div>
<div style="padding:7px 20px;font-size:16px;line-height:1.4">
<div><span style="color:var(--ac2)">‹ Werkzeuge</span><span style="float:right;color:var(--sub)">Wehen · 39+2</span></div>
<div style="margin-top:24px;color:var(--sub)">Letzter Abstand</div>
<div style="font:600 53px/1.15 var(--font-head);margin:3px 0">5 Minuten</div>
<div style="color:var(--sub)">Vom Beginn einer Wehe zur nächsten</div>
<svg viewBox="0 0 350 115" width="350" height="115" style="display:block;margin:12px 0 4px">
<path d="M21 53H327" style="stroke:var(--line);stroke-width:calc(2 * var(--rule));fill:none"/>
<path d="M21 31V72M140 31V72M242 31V72" style="stroke:var(--ac2);stroke-width:calc(4 * var(--rule));fill:none"/>
<path d="M327 26V76" style="stroke:var(--ac);stroke-width:calc(5 * var(--rule));fill:none"/>
<g style="font:600 16px var(--font-num);fill:var(--ink);text-anchor:middle">
<text x="80" y="24">7 Min.</text><text x="191" y="24">6 Min.</text><text x="283" y="24">5 Min.</text></g>
<g style="font:14px var(--font-num);fill:var(--sub);text-anchor:middle"><text x="22" y="95">09:23</text><text x="140" y="95">09:30</text><text x="242" y="95">09:36</text><text x="327" y="95" style="fill:var(--ac)">09:41</text></g>
</svg>
<div style="background:var(--card);padding:13px 15px">
<div style="display:flex;justify-content:space-between"><b>Letzte abgeschlossene Wehe</b><span>01:00</span></div>
<div style="margin-top:7px;color:var(--ac2)">Alle vier Messungen ansehen →</div>
</div>
<div style="display:flex;gap:14px;margin:20px 0;align-items:start">
<div style="font:600 28px var(--font-num);color:var(--ac2);white-space:nowrap">5–1–1</div>
<div><b>Nur eine Orientierung</b><div style="color:var(--sub);margin-top:5px">Alle 5 Minuten eine Wehe von etwa 1 Minute, seit 1 Stunde.</div></div>
</div>
<div style="border-top:var(--rule) solid var(--line);padding-top:14px">
<div style="font:600 21px var(--font-head);color:var(--warn)">Nicht auf die nächste Wehe warten</div>
<div style="margin-top:7px">Bei Blutung, Fruchtwasserabgang oder starken Schmerzen sofort die Klinik anrufen. Bei akuter Gefahr: 112.</div>
</div>
</div>
<div style="position:absolute;bottom:89px;left:0;right:0;background:var(--tint);padding:20px;display:flex;gap:15px;align-items:center">
<div style="flex:1"><div style="font-size:15px;color:var(--sub)">Aktuelle Wehe</div><div style="font:600 48px/1.15 var(--font-num);font-variant-numeric:tabular-nums">00:42</div></div>
<div style="background:var(--ac);color:var(--onac);padding:18px 23px;border-radius:var(--radius);font-size:20px;font-weight:600;line-height:1.2;text-align:center">Wehe<br>beenden</div>
</div>
<nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:69px 69px 110px 92px 50px;align-items:center;text-align:center;padding:10px 0 34px;background:var(--card);border-top:var(--rule) solid var(--line);font-size:14px;line-height:44px;font-weight:600;color:var(--sub)"><span>Heute</span><span>Woche</span><span style="background:var(--tint);color:var(--ac2);border-radius:var(--radius)">Essen prüfen</span><b style="color:var(--ac);border-bottom:calc(3 * var(--rule)) solid var(--ac)">Werkzeuge</b><span>Ich</span></nav>
</div>
```

### 3-a Woche – Das Wochenkapitel: Eine redaktionelle Doppelseitenlogik mit großem Thema, eigenständiger Klangzeichnung und unterer Blätternavigation ersetzt Wochenkarussell, Babybild und Artikelkarten.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
<div style="height:46px;box-sizing:border-box;padding:13px 25px;font-weight:600">9:41<svg width="54" height="16" style="float:right;fill:var(--ink)"><path d="M0 14v-3h3v3zM5 14V8h3v6zM10 14V5h3v9zM15 14V2h3v12zM27 3h23v10H27zM51 6h2v4h-2z"/></svg></div>
<div style="padding:8px 22px;font-size:17px;line-height:1.4">
<div style="color:var(--ac2);font-size:16px">Alle Wochen 4–42<span style="float:right;color:var(--sub)">23+0 bis 23+6</span></div>
<div style="font:600 44px/1.2 var(--font-head);margin:20px 0 5px">24. Woche</div>
<div style="color:var(--ac);font-size:15px">Ihre aktuelle Woche · Tag 5</div>
<div style="position:relative;margin:21px -22px 18px;padding:14px 22px 17px;background:var(--card)">
<svg width="121" height="100" viewBox="0 0 121 100" style="position:absolute;right:8px;top:10px">
<g style="fill:none;stroke:var(--ac2);stroke-width:calc(1.7 * var(--rule))">
<path d="M3 50Q16 48 24 50T38 50M42 38Q57 50 42 62M51 28Q76 50 51 72M61 20Q96 50 61 80M72 12Q116 50 72 88M84 5Q135 50 84 95"/>
</g>
<path d="M3 50h6l4-10 5 20 6-28 5 35 5-17h5" style="fill:none;stroke:var(--ac);stroke-width:calc(2 * var(--rule))"/>
</svg>
<div style="color:var(--ac2);font-size:14px;letter-spacing:1px">MEILENSTEIN</div>
<div style="font:600 28px/1.15 var(--font-head);margin-top:8px">Die Welt<br>der Geräusche</div>
</div>
<div style="font:600 23px var(--font-head)">Ihr Baby</div>
<div style="margin-top:5px">Ihr Baby kann auf Geräusche reagieren. Auch Ihre Stimme und Ihr Herzschlag gehören zu seiner Klangwelt.</div>
<div style="margin-top:8px;color:var(--sub);font-size:15px">Richtwerte: etwa 30 cm und 600 g</div>
<div style="border-top:var(--rule) solid var(--hair);margin:16px 0 10px"></div>
<div style="font:600 23px var(--font-head)">Ihr Körper</div>
<div style="margin-top:5px">Der Bauch wächst. Vielleicht spüren Sie einen Zug an den Seiten oder merken, dass Sie öfter eine Pause brauchen.</div>
<div style="border-left:calc(3 * var(--rule)) solid var(--ac);padding-left:13px;margin-top:19px">
<b style="color:var(--ac)">Für diese Woche</b>
<div style="margin-top:5px">Notieren Sie Ihre Fragen für die nächste Vorsorge.</div>
</div>
</div>
<div style="position:absolute;bottom:106px;left:22px;right:22px;display:flex;justify-content:space-between;border-top:var(--rule) solid var(--line);padding-top:14px;color:var(--ac2);font-size:17px;font-weight:600"><span>← 23. Woche</span><span>25. Woche →</span></div>
<nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:69px 69px 110px 92px 50px;align-items:center;text-align:center;padding:10px 0 34px;background:var(--card);border-top:var(--rule) solid var(--line);font-size:14px;line-height:44px;font-weight:600;color:var(--sub)"><span>Heute</span><b style="color:var(--ac);border-bottom:calc(3 * var(--rule)) solid var(--ac)">Woche</b><span style="background:var(--tint);color:var(--ac2);border-radius:var(--radius)">Essen prüfen</span><span>Werkzeuge</span><span>Ich</span></nav>
</div>
```

### 3-b Woche – Das Seitenregister: Ein senkrechtes Wochenregister und ein asymmetrischer Lesebereich machen aus der horizontalen Bildergalerie ein direkt durchsuchbares Nachschlagewerk.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
<div style="height:46px;box-sizing:border-box;padding:13px 25px;font-weight:600">9:41<svg width="54" height="16" style="float:right;fill:var(--ink)"><path d="M0 14v-3h3v3zM5 14V8h3v6zM10 14V5h3v9zM15 14V2h3v12zM27 3h23v10H27zM51 6h2v4h-2z"/></svg></div>
<div style="margin:8px 20px 20px;display:flex;align-items:center;justify-content:space-between">
<div style="font:600 30px var(--font-head)">Wochenbuch</div>
<div style="color:var(--ac2);font-size:15px">Alle 4–42 ↓</div>
</div>
<div style="display:flex;align-items:stretch;min-height:600px">
<div style="width:67px;flex-shrink:0;background:var(--card);text-align:center;font:500 19px/56px var(--font-num);color:var(--sub)">
<div style="color:var(--ac2)">↑</div>
<div>21</div><div>22</div><div>23</div>
<div style="background:var(--ac);color:var(--onac);font-size:25px;font-weight:700;border-radius:0 var(--radius) var(--radius) 0;margin-right:-6px;position:relative">24</div>
<div>25</div><div>26</div><div>27</div><div>28</div>
<div style="color:var(--ac2)">↓</div>
</div>
<div style="flex:1;padding:0 19px 0 22px;font-size:16px;line-height:1.42">
<div style="font:600 36px/1.1 var(--font-head)">24. Woche</div>
<div style="margin:7px 0 17px;color:var(--sub)">23+0 – 23+6 · 2. Trimester</div>
<div style="border-top:calc(3 * var(--rule)) solid var(--ac2);padding-top:12px">
<div style="font-size:14px;color:var(--ac2);letter-spacing:1px">MEILENSTEIN</div>
<div style="font:600 24px/1.2 var(--font-head);margin:5px 0 8px">Geräusche wahrnehmen</div>
<div>Ihr Baby kann auf Stimmen und andere Geräusche reagieren.</div>
</div>
<div style="margin-top:18px">
<b style="font-size:18px">Ihr Baby</b>
<div style="margin-top:5px">Es bewegt sich regelmäßig und hat auch längere Ruhephasen.</div>
<div style="font:600 21px var(--font-num);color:var(--ac);margin-top:8px">ca. 30 cm · 600 g</div>
</div>
<div style="margin-top:17px;border-top:var(--rule) solid var(--hair);padding-top:12px">
<b style="font-size:18px">Ihr Körper</b>
<div style="margin-top:5px">Vielleicht fällt es Ihnen schwerer, eine angenehme Schlafposition zu finden.</div>
</div>
<div style="margin-top:17px;border-top:var(--rule) solid var(--hair);padding-top:12px">
<b style="font-size:18px">Zum Ausprobieren</b>
<div style="margin-top:5px">Ein Kissen zwischen den Knien kann die Seitenlage bequemer machen.</div>
</div>
<div style="color:var(--ac2);margin-top:20px;font-weight:600">Weiter zur 25. Woche →</div>
</div>
</div>
<nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:69px 69px 110px 92px 50px;align-items:center;text-align:center;padding:10px 0 34px;background:var(--card);border-top:var(--rule) solid var(--line);font-size:14px;line-height:44px;font-weight:600;color:var(--sub)"><span>Heute</span><b style="color:var(--ac);border-bottom:calc(3 * var(--rule)) solid var(--ac)">Woche</b><span style="background:var(--tint);color:var(--ac2);border-radius:var(--radius)">Essen prüfen</span><span>Werkzeuge</span><span>Ich</span></nav>
</div>
```

### 4-a Werkzeuge – Das Funktionsverzeichnis: Eine nach tatsächlichen Aufgaben gegliederte Liste mit seitlichen Registern und ausgeschriebenem Plus-Zusatz ersetzt Kachelraster, Symbolkreise und Premium-Sammelbereich.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
<div style="height:46px;box-sizing:border-box;padding:13px 25px;font-weight:600">9:41<svg width="54" height="16" style="float:right;fill:var(--ink)"><path d="M0 14v-3h3v3zM5 14V8h3v6zM10 14V5h3v9zM15 14V2h3v12zM27 3h23v10H27zM51 6h2v4h-2z"/></svg></div>
<div style="padding:7px 19px;font-size:16px">
<div style="font:600 34px var(--font-head);margin-bottom:13px">Werkzeuge</div>
<div style="background:var(--ac);color:var(--onac);padding:15px 16px;font-size:19px;font-weight:600;border-radius:var(--radius)"><span style="float:right">→</span>Wehen messen</div>
<div style="display:flex;border-top:var(--rule) solid var(--line);margin-top:17px">
<div style="width:84px;flex-shrink:0;padding-top:14px;color:var(--ac2);font:600 17px var(--font-head)">Messen</div>
<div style="flex:1;line-height:45px">
<div style="border-bottom:var(--rule) solid var(--hair)"><span style="float:right;color:var(--sub)">›</span>Tritte zählen</div>
<div style="border-bottom:var(--rule) solid var(--hair)"><span style="float:right;color:var(--sub)">›</span>Gewicht &amp; Blutdruck</div>
<div style="border-bottom:var(--rule) solid var(--hair)"><span style="float:right;color:var(--sub)">›</span>Beschwerden</div>
<div><span style="float:right;color:var(--ac);font-size:14px">Plus</span>Bericht als PDF</div>
</div>
</div>
<div style="display:flex;border-top:var(--rule) solid var(--line);margin-top:7px">
<div style="width:84px;flex-shrink:0;padding-top:14px;color:var(--ac2);font:600 17px var(--font-head)">Planen</div>
<div style="flex:1;line-height:45px">
<div style="border-bottom:var(--rule) solid var(--hair)"><span style="float:right;color:var(--sub);font-size:14px">18. Dez.</span>Termine</div>
<div style="border-bottom:var(--rule) solid var(--hair)"><span style="float:right;color:var(--sub);font-size:14px">7 / 12</span>Kliniktasche</div>
<div style="border-bottom:var(--rule) solid var(--hair)"><span style="float:right;color:var(--ac);font-size:14px">Plus</span>Geburtsplan</div>
<div style="border-bottom:var(--rule) solid var(--hair)"><span style="float:right;color:var(--ac);font-size:14px">Plus</span>Namen sammeln</div>
<div><span style="float:right;color:var(--ac);font-size:14px">Plus</span>Bauchfotos</div>
</div>
</div>
<div style="display:flex;border-top:var(--rule) solid var(--line);margin-top:7px">
<div style="width:84px;flex-shrink:0;padding-top:14px;color:var(--ac2);font:600 17px var(--font-head)">Essen</div>
<div style="flex:1;line-height:45px">
<div style="border-bottom:var(--rule) solid var(--hair)"><span style="float:right;color:var(--sub)">›</span>Lebensmittel-Liste</div>
<div><span style="float:right;color:var(--sub)">›</span>Geprüftes Essen</div>
</div>
</div>
<div style="margin-top:12px;color:var(--sub);font-size:14px;line-height:1.35;border-top:var(--rule) solid var(--hair);padding-top:10px">Termine können Sie mit einer Erinnerung versehen.</div>
</div>
<nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:69px 69px 110px 92px 50px;align-items:center;text-align:center;padding:10px 0 34px;background:var(--card);border-top:var(--rule) solid var(--line);font-size:14px;line-height:44px;font-weight:600;color:var(--sub)"><span>Heute</span><span>Woche</span><span style="background:var(--tint);color:var(--ac2);border-radius:var(--radius)">Essen prüfen</span><b style="color:var(--ac);border-bottom:calc(3 * var(--rule)) solid var(--ac)">Werkzeuge</b><span>Ich</span></nav>
</div>
```

### 4-b Werkzeuge – Weiterarbeiten: Ein konkreter angefangener Vorgang mit segmentierter Checkliste und ein anschließendes alphabetisches Register ersetzen die statische Rangfolge aus Gratis-Kacheln und gesperrter Liste.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
<div style="height:46px;box-sizing:border-box;padding:13px 25px;font-weight:600">9:41<svg width="54" height="16" style="float:right;fill:var(--ink)"><path d="M0 14v-3h3v3zM5 14V8h3v6zM10 14V5h3v9zM15 14V2h3v12zM27 3h23v10H27zM51 6h2v4h-2z"/></svg></div>
<div style="padding:6px 20px;font-size:16px">
<div style="font:600 31px var(--font-head);margin-bottom:14px">Werkzeuge</div>
<div style="margin:0 -20px;background:var(--card);padding:13px 20px 15px">
<div style="color:var(--sub);font-size:14px">ZULETZT GEÖFFNET</div>
<div style="display:flex;align-items:center;justify-content:space-between;margin-top:5px"><span style="font:600 24px var(--font-head)">Kliniktasche</span><b style="color:var(--ac2)">Weiter →</b></div>
<div style="display:flex;gap:4px;height:8px;margin:13px 0 8px">
<i style="flex:7;background:var(--ac)"></i><i style="flex:5;background:var(--line)"></i>
</div>
<div style="font-size:15px;color:var(--sub)">7 von 12 Dingen eingepackt</div>
</div>
<div style="display:flex;justify-content:space-between;align-items:center;margin:13px 0 3px">
<b style="color:var(--ac2);font-size:15px">WEITERE WERKZEUGE</b><span style="color:var(--sub);font-size:14px">A – Z</span>
</div>
<div style="font-size:16px;line-height:43px">
<div style="border-bottom:var(--rule) solid var(--hair)"><span style="float:right;color:var(--ac);font-size:14px">Plus</span><b style="display:inline-block;width:34px;color:var(--sub)">B</b>Bauchfotos</div>
<div style="border-bottom:var(--rule) solid var(--hair);padding-left:34px"><span style="float:right;color:var(--ac);font-size:14px">Plus</span>Bericht als PDF</div>
<div style="border-bottom:var(--rule) solid var(--line);padding-left:34px">Beschwerden</div>
<div style="border-bottom:var(--rule) solid var(--hair)"><span style="float:right;color:var(--ac);font-size:14px">Plus</span><b style="display:inline-block;width:34px;color:var(--sub)">G</b>Geburtsplan</div>
<div style="border-bottom:var(--rule) solid var(--hair);padding-left:34px">Geprüftes Essen</div>
<div style="border-bottom:var(--rule) solid var(--line);padding-left:34px">Gewicht &amp; Blutdruck</div>
<div style="border-bottom:var(--rule) solid var(--line)"><b style="display:inline-block;width:34px;color:var(--sub)">L</b>Lebensmittel-Liste</div>
<div style="border-bottom:var(--rule) solid var(--line)"><span style="float:right;color:var(--ac);font-size:14px">Plus</span><b style="display:inline-block;width:34px;color:var(--sub)">N</b>Namen sammeln</div>
<div style="border-bottom:var(--rule) solid var(--hair)"><b style="display:inline-block;width:34px;color:var(--sub)">T</b>Termine mit Erinnerung</div>
<div style="border-bottom:var(--rule) solid var(--line);padding-left:34px">Tritte zählen</div>
<div style="color:var(--ac);font-weight:600"><span style="float:right">→</span><b style="display:inline-block;width:34px;color:var(--sub)">W</b>Wehen messen</div>
</div>
</div>
<nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:69px 69px 110px 92px 50px;align-items:center;text-align:center;padding:10px 0 34px;background:var(--card);border-top:var(--rule) solid var(--line);font-size:14px;line-height:44px;font-weight:600;color:var(--sub)"><span>Heute</span><span>Woche</span><span style="background:var(--tint);color:var(--ac2);border-radius:var(--radius)">Essen prüfen</span><b style="color:var(--ac);border-bottom:calc(3 * var(--rule)) solid var(--ac)">Werkzeuge</b><span>Ich</span></nav>
</div>
```

### 5-a Ich – Die persönlichen Angaben: Der errechnete Termin wird zum Hauptelement einer ruhigen Einstellungsseite, auf der das optionale Abo unter den persönlichen Angaben statt als Werbebanner über ihnen steht.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
<div style="height:46px;box-sizing:border-box;padding:13px 25px;font-weight:600">9:41<svg width="54" height="16" style="float:right;fill:var(--ink)"><path d="M0 14v-3h3v3zM5 14V8h3v6zM10 14V5h3v9zM15 14V2h3v12zM27 3h23v10H27zM51 6h2v4h-2z"/></svg></div>
<div style="padding:7px 21px;font-size:16px;line-height:1.35">
<div style="display:flex;justify-content:space-between;align-items:center"><span style="font:600 32px var(--font-head)">Ich</span><span style="font-size:14px;color:var(--sub)">Ohne Konto</span></div>
<div style="margin-top:20px;color:var(--sub)">Errechneter Geburtstermin</div>
<div style="font:600 38px/1.25 var(--font-head);margin-top:2px">8. April 2027</div>
<div style="color:var(--ac2);margin-top:7px">Termin ändern →</div>
<div style="margin-top:18px;border-top:var(--rule) solid var(--line)">
<div style="padding:14px 0;border-bottom:var(--rule) solid var(--hair)"><span style="float:right;color:var(--ac2)">Vegetarisch ›</span>Ernährung</div>
<div style="padding:14px 0;border-bottom:var(--rule) solid var(--hair)"><span style="float:right;color:var(--ac2)">Unbekannt ›</span>Toxoplasmose-Schutz</div>
<div style="padding:14px 0;border-bottom:var(--rule) solid var(--hair)"><span style="float:right;color:var(--ac2)">Ein ›</span>Erinnerungen</div>
<div style="padding:14px 0"><span style="float:right;color:var(--ac2)">Deutsch ›</span>Sprache</div>
</div>
<div style="margin:7px -21px 0;background:var(--card);padding:16px 21px">
<div style="display:flex;align-items:center;justify-content:space-between"><span style="font:600 25px var(--font-head);color:var(--ac)">Plus</span><span style="color:var(--ac2);font-weight:600">Ansehen →</span></div>
<div style="margin-top:7px">Geburtsplan, Namen, Bauchfotos und PDF-Berichte.</div>
<div style="margin-top:10px;font-weight:600">29,99 € / Jahr oder 5,99 € / Monat</div>
<div style="margin-top:5px;color:var(--sub);font-size:14px">7 Tage gratis für Berechtigte. Danach automatische Verlängerung zum gewählten Preis, sofern nicht gekündigt.</div>
</div>
<div style="color:var(--sub);font-size:14px;line-height:1.4;margin-top:14px">Ihre Einträge bleiben auf diesem iPhone. Woche, Tritte, Wehen, Werte und Termine bleiben gratis.</div>
<div style="border-top:var(--rule) solid var(--line);margin-top:15px;padding-top:13px;color:var(--warn);font-weight:500">Schwangerschaft beenden …</div>
</div>
<nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:69px 69px 110px 92px 50px;align-items:center;text-align:center;padding:10px 0 34px;background:var(--card);border-top:var(--rule) solid var(--line);font-size:14px;line-height:44px;font-weight:600;color:var(--sub)"><span>Heute</span><span>Woche</span><span style="background:var(--tint);color:var(--ac2);border-radius:var(--radius)">Essen prüfen</span><span>Werkzeuge</span><b style="color:var(--ac);border-bottom:calc(3 * var(--rule)) solid var(--ac)">Ich</b></nav>
</div>
```

### 5-b Ich – Das Datenblatt: Ein gemeinsam bearbeitbarer persönlicher Steckbrief, ein eigener Gerätebereich und ein sachlicher Tarifvergleich ersetzen Kontokopf, Verkaufsbanner und das herkömmliche Einstellungsmenü.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
<div style="height:46px;box-sizing:border-box;padding:13px 25px;font-weight:600">9:41<svg width="54" height="16" style="float:right;fill:var(--ink)"><path d="M0 14v-3h3v3zM5 14V8h3v6zM10 14V5h3v9zM15 14V2h3v12zM27 3h23v10H27zM51 6h2v4h-2z"/></svg></div>
<div style="padding:8px 21px;font-size:16px;line-height:1.35">
<div style="font:600 30px var(--font-head)">Meine Angaben</div>
<div style="color:var(--sub);margin:5px 0 19px;font-size:15px">Nur auf diesem iPhone · Kein Konto</div>
<div style="border-left:calc(3 * var(--rule)) solid var(--ac2);padding-left:15px">
<div style="font-size:14px;color:var(--sub)">Errechneter Termin</div>
<div style="font:600 27px var(--font-head);margin:3px 0 10px">8. April 2027</div>
<div style="color:var(--sub);font-size:14px">Ernährung</div>
<div style="font-size:18px;margin-bottom:10px">Vegetarisch</div>
<div style="color:var(--sub);font-size:14px">Toxoplasmose-Schutz</div>
<div style="font-size:18px">Noch nicht bekannt</div>
<div style="color:var(--ac2);font-weight:600;margin-top:12px">Angaben bearbeiten →</div>
</div>
<div style="border-top:var(--rule) solid var(--line);margin-top:18px;padding-top:13px">
<div style="font:600 22px var(--font-head)">Auf diesem iPhone</div>
<div style="line-height:43px;border-bottom:var(--rule) solid var(--hair)">Erinnerungen<span style="float:right;color:var(--ac2)">Ein ›</span></div>
<div style="line-height:43px">Sprache<span style="float:right;color:var(--ac2)">Deutsch ›</span></div>
</div>
<div style="border-top:var(--rule) solid var(--line);padding-top:12px">
<div style="font:600 22px var(--font-head)"><span style="float:right;font:500 16px var(--font);color:var(--ac2);padding-top:5px">Details →</span>Optional: Plus</div>
<div style="display:grid;grid-template-columns:1fr 1fr;margin-top:11px">
<div style="border-right:var(--rule) solid var(--line)"><div style="font-size:14px;color:var(--sub)">Jährlich</div><b style="font:600 23px var(--font-num)">29,99 €</b></div>
<div style="padding-left:22px"><div style="font-size:14px;color:var(--sub)">Monatlich</div><b style="font:600 23px var(--font-num)">5,99 €</b></div>
</div>
<div style="font-size:14px;color:var(--sub);margin-top:9px">7 Tage gratis für Berechtigte, danach automatische Verlängerung zum gewählten Preis. Die Kernfunktionen bleiben gratis.</div>
</div>
<div style="border-top:var(--rule) solid var(--line);margin-top:17px;padding-top:14px;color:var(--warn)">Schwangerschaft beenden …</div>
</div>
<nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:69px 69px 110px 92px 50px;align-items:center;text-align:center;padding:10px 0 34px;background:var(--card);border-top:var(--rule) solid var(--line);font-size:14px;line-height:44px;font-weight:600;color:var(--sub)"><span>Heute</span><span>Woche</span><span style="background:var(--tint);color:var(--ac2);border-radius:var(--radius)">Essen prüfen</span><span>Werkzeuge</span><b style="color:var(--ac);border-bottom:calc(3 * var(--rule)) solid var(--ac)">Ich</b></nav>
</div>
```

### 6-a Essen prüfen – Der Zutatenbefund: Ein begründetes Gesamturteil, eine nach Risiko geordnete Zutatenliste und eine gut sichtbare Korrekturmöglichkeit ersetzen Suche, Kategorien und redaktionelle Empfehlungen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
<div style="height:46px;box-sizing:border-box;padding:13px 25px;font-weight:600">9:41<svg width="54" height="16" style="float:right;fill:var(--ink)"><path d="M0 14v-3h3v3zM5 14V8h3v6zM10 14V5h3v12zM15 14V2h3v12zM27 3h23v10H27zM51 6h2v4h-2z"/></svg></div>
<div style="padding:7px 21px;font-size:16px;line-height:1.36">
<div style="font-size:15px;color:var(--ac2)">‹ Neues Foto<span style="float:right;color:var(--sub)">Speisekarte</span></div>
<div style="margin-top:19px;font:600 23px var(--font-head)">Frühstück mit Lachs</div>
<div style="font:600 39px/1.15 var(--font-head);color:var(--warn);margin:6px 0 8px">Lieber nicht</div>
<div>Der aufgeführte Räucherlachs ist der entscheidende Punkt.</div>
<div style="background:var(--tint);margin:15px 0;padding:12px 13px;border-left:calc(3 * var(--rule)) solid var(--ac2)">
<b style="font-size:15px">Schätzung aus dem Foto, kann sich irren.</b>
<div style="font-size:14px;color:var(--sub);margin-top:4px">Bitte Zutaten und Zubereitung prüfen.</div>
</div>
<div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:5px"><span style="font:600 22px var(--font-head)">Drei Zutaten</span><span style="color:var(--ac2);font-size:15px">Bearbeiten</span></div>
<div style="border-top:var(--rule) solid var(--line);padding:12px 0">
<div><span style="float:right;color:var(--warn);font-weight:600">Lieber nicht</span><b>Räucherlachs</b></div>
<div style="margin:5px 0;font-size:15px">Kalt geräucherter Fisch kann Listerien enthalten. Nicht kalt essen.</div>
<div style="font-size:14px;color:var(--sub)">Texterkennung: hoch</div>
</div>
<div style="border-top:var(--rule) solid var(--hair);padding:12px 0">
<div><span style="float:right;color:var(--ac);font-weight:600">Mit Vorsicht</span><b>Blattsalat</b></div>
<div style="margin:5px 0;font-size:15px">Nur frisch und gründlich gewaschen. Die Reinigung ist nicht erkennbar.</div>
<div style="font-size:14px;color:var(--sub)">Texterkennung: mittel</div>
</div>
<div style="border-top:var(--rule) solid var(--hair);padding:12px 0">
<div><span style="float:right;color:var(--ok);font-weight:600">Passt</span><b>Vollkornbrot</b></div>
<div style="margin:5px 0;font-size:15px">Durchgebackenes Brot ohne riskanten Belag ist grundsätzlich geeignet.</div>
<div style="font-size:14px;color:var(--sub)">Texterkennung: hoch</div>
</div>
<div style="font-size:14px;color:var(--ac2);border-top:var(--rule) solid var(--line);padding-top:10px">Quelle für die Hinweise: BfR · Schutz vor Lebensmittelinfektionen →</div>
</div>
<div style="position:absolute;bottom:105px;left:21px;right:21px;padding:13px 0;text-align:center;border:var(--rule) solid var(--ac2);border-radius:var(--radius);color:var(--ac2);font-weight:600">+ Zutat ergänzen</div>
<nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:69px 69px 110px 92px 50px;align-items:center;text-align:center;padding:10px 0 34px;background:var(--card);border-top:var(--rule) solid var(--line);font-size:14px;line-height:44px;font-weight:600;color:var(--sub)"><span>Heute</span><span>Woche</span><b style="background:var(--ac);color:var(--onac);border-radius:var(--radius)">Essen prüfen</b><span>Werkzeuge</span><span>Ich</span></nav>
</div>
```

### 6-b Essen prüfen – Die offene Frage: Die entscheidende unbekannte Zubereitungsart wird zur ersten Handlung, während bedingte Einzelurteile und Erkennungsstufen die vermeintliche Gewissheit einer Such- oder Ergebnisseite aufbrechen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
<div style="height:46px;box-sizing:border-box;padding:13px 25px;font-weight:600">9:41<svg width="54" height="16" style="float:right;fill:var(--ink)"><path d="M0 14v-3h3v3zM5 14V8h3v6zM10 14V5h3v9zM15 14V2h3v12zM27 3h23v10H27zM51 6h2v4h-2z"/></svg></div>
<div style="padding:7px 20px;font-size:16px;line-height:1.35">
<div style="color:var(--ac2);font-size:15px">‹ Foto ändern<span style="float:right;color:var(--sub)">Teller · 3 Zutaten</span></div>
<div style="font:600 31px/1.15 var(--font-head);margin:18px 0 8px">Eine Frage zum Lachs</div>
<div style="color:var(--ac);font-weight:600">Mit Vorsicht · Zubereitung unklar</div>
<div style="margin:11px 0 15px;color:var(--sub);font-size:15px">Schätzung aus dem Foto, kann sich irren. Die Art der Zubereitung lässt sich nicht sicher erkennen.</div>
<div style="background:var(--card);margin:0 -20px;padding:15px 20px 12px">
<div style="font:600 21px var(--font-head)">Wie wurde der Lachs zubereitet?</div>
<div style="margin-top:10px;border-top:var(--rule) solid var(--line);padding:11px 0"><span style="float:right;color:var(--ac2)">›</span>Vollständig durchgegart</div>
<div style="border-top:var(--rule) solid var(--hair);padding:11px 0"><span style="float:right;color:var(--ac2)">›</span>Roh oder kalt geräuchert</div>
<div style="border-top:var(--rule) solid var(--hair);padding:11px 0 4px;color:var(--ac2)">Ich weiß es nicht →</div>
</div>
<div style="font:600 22px var(--font-head);margin:16px 0 11px">Vorläufige Einschätzung</div>
<div style="border-left:calc(3 * var(--rule)) solid var(--warn);padding-left:12px">
<b>Lachs</b><span style="float:right;font-size:14px;color:var(--sub)">Erkennung: mittel</span>
<div style="font-size:15px;margin-top:4px"><b style="color:var(--warn)">Lieber nicht</b>, solange die Zubereitung unklar ist. Roher oder kalt geräucherter Fisch kann Krankheitserreger enthalten.</div>
</div>
<div style="border-left:calc(3 * var(--rule)) solid var(--ac);padding-left:12px;margin-top:13px">
<b>Blattsalat</b><span style="float:right;font-size:14px;color:var(--sub)">Erkennung: hoch</span>
<div style="font-size:15px;margin-top:4px"><b style="color:var(--ac)">Mit Vorsicht.</b> Nur frisch und gründlich gewaschen essen.</div>
</div>
<div style="border-left:calc(3 * var(--rule)) solid var(--ok);padding-left:12px;margin-top:13px">
<b>Brot</b><span style="float:right;font-size:14px;color:var(--sub)">Erkennung: hoch</span>
<div style="font-size:15px;margin-top:4px"><b style="color:var(--ok)">Passt</b>, wenn durchgebacken und ohne riskanten Belag.</div>
</div>
<div style="margin-top:15px;display:flex;justify-content:space-between;align-items:center;border-top:var(--rule) solid var(--line);padding-top:12px;color:var(--ac2)"><b>+ Zutat ergänzen</b><span style="font-size:14px">Quelle: BfR →</span></div>
</div>
<nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:69px 69px 110px 92px 50px;align-items:center;text-align:center;padding:10px 0 34px;background:var(--card);border-top:var(--rule) solid var(--line);font-size:14px;line-height:44px;font-weight:600;color:var(--sub)"><span>Heute</span><span>Woche</span><b style="background:var(--ac);color:var(--onac);border-radius:var(--radius)">Essen prüfen</b><span>Werkzeuge</span><span>Ich</span></nav>
</div>
```

---

## 3. Empfehlung je Bildschirm

### Bewertungsgrundlage

**Wichtige Einschränkung:** Im Auftrag stehen die Gewichte A–F, aber keine Definitionen der Buchstaben. Ich werde nicht behaupten, eure interne Bewertungsmatrix zu kennen. Für die folgende Bewertung verwende ich deshalb diese ausdrücklich vorläufige Zuordnung.

| Kriterium | Gewicht | Meine Arbeitsdefinition |
|---|---:|---|
| A | 25 % | Eigenständigkeit gegenüber dem Marktführer |
| B | 20 % | Verständlichkeit und Bedienbarkeit |
| C | 15 % | Lesbarkeit, insbesondere nachts und bei Müdigkeit |
| D | 10 % | Robustheit für Übersetzungen und größere Schrift |
| E | 20 % | Erfüllung des Solls, Vertrauen und medizinisch angemessene Darstellung |
| F | 10 % | Markencharakter und gestalterische Qualität |

Bewertung von 1 bis 5. Die Gesamtnote ist auf 100 Punkte umgerechnet.

**Alle nachfolgenden Bewertungen sind Expertenschätzungen, keine Ergebnisse von Nutzertests.**

### Bewertungsmatrix

| Bildschirm | Variante | A | B | C | D | E | F | Gewichtet |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Heute | **1-a** | 5 | 5 | 5 | 4 | 5 | 5 | **98** |
| | 1-b | 5 | 4 | 4 | 3 | 5 | 5 | 89 |
| Wehen-Timer | **2-a** | 5 | 5 | 5 | 4 | 5 | 4 | **96** |
| | 2-b | 5 | 4 | 4 | 4 | 5 | 5 | 91 |
| Woche | **3-a** | 5 | 5 | 5 | 5 | 5 | 5 | **100** |
| | 3-b | 5 | 4 | 4 | 3 | 5 | 4 | 87 |
| Werkzeuge | **4-a** | 5 | 5 | 4 | 4 | 5 | 4 | **93** |
| | 4-b | 5 | 3 | 4 | 3 | 4 | 4 | 79 |
| Ich | **5-a** | 4 | 5 | 5 | 4 | 5 | 4 | **91** |
| | 5-b | 5 | 4 | 5 | 5 | 4 | 4 | 90 |
| Essen prüfen | 6-a | 5 | 5 | 5 | 4 | 4 | 4 | 92 |
| | **6-b** | 5 | 5 | 4 | 4 | 5 | 5 | **95** |

Die 100 Punkte für 3-a bedeuten lediglich, dass ich innerhalb dieser groben, fünfstufigen Entwurfsskala keinen Abzug ansetze. Sie bedeuten ausdrücklich nicht, dass der Bildschirm fertig entwickelt oder validiert wäre.

### 3.1 Heute — Empfehlung: 1-a

| Kriterium | Begründung |
|---|---|
| A | Das Erntemaß ist deutlich weiter von der Vergleichsabbildung entfernt als ein weiterer Baby-Hero. Auch die Informationsarchitektur ist eine andere. |
| B | Woche, Restzeit, Größe, Termin und Einträge haben eine nachvollziehbare Lesereihenfolge. Keine seitliche Zuordnung erforderlich. |
| C | Die beiden wichtigsten Zeitangaben sind groß. Die horizontale Messzeichnung muss nicht gelesen werden, um die Angaben zu verstehen. |
| D | Die verfügbare Breite ist besser als in 1-b. Insbesondere die senkrechte Teilung von 1-b wird bei längeren Übersetzungen problematisch. |
| E | Alle geforderten Tagesfunktionen sind vorhanden. Das Koffein wird bewusst als Obergrenze bezeichnet. |
| F | Tagesplus und Erntemaß bilden zusammen die stärkste visuelle Identität der zwölf Entwürfe. |

**Strenges Urteil:** 1-b ist interessant, aber die Terminpriorisierung ist nicht für jeden Tag sinnvoll. Ein Bildschirm, dessen stärkstes Gestaltungselement nur gelegentlich relevant ist, hat ein strukturelles Problem.

Bei 1-a muss außerdem der Zustand ohne bevorstehenden Termin gestaltet werden. Keine leere Karte: eine einfache Zeile „Keine Vorsorge eingetragen · Termin hinzufügen“.

Die Größenzeichnung ist ein redaktioneller Aufwand. Wer dieses Markenzeichen wählt, muss es für alle vorgesehenen Wochen konsequent produzieren. Halbherzige Cliparts würden den Entwurf ruinieren.

### 3.2 Wehen-Timer — Empfehlung: 2-a

| Kriterium | Begründung |
|---|---|
| A | Messprotokoll statt rundem Instrument, horizontale Dauerbalken statt bloßer Tabelle, breite Stopptaste statt Kreis. |
| B | Während einer Wehe ist die laufende Dauer wichtiger als eine analytische Betrachtung der letzten Abstände. Die ganze untere Taste ist eindeutig. |
| C | Große, kontrastreiche Ziffern und ein ausgeschriebener Hauptknopf. Die Balken ergänzen die Zahlen, ersetzen sie nicht. |
| D | Die breite Taste verträgt längere Beschriftungen besser als die geteilte Bedienzone in 2-b. |
| E | 5–1–1 ist als Orientierung bezeichnet. Der Sicherheitshinweis steht dauerhaft im sichtbaren Bereich. |
| F | Die nüchterne Instrumentenanmutung passt zur Marke. 2-b ist grafisch origineller, aber weniger unmittelbar. |

**Strenges Urteil:** Das ist kein Ort für kreative Monetarisierung. Kein Plus-Hinweis, kein Testabo, kein Bewertungsdialog, keine Einblendung nach einer Messung.

Die App darf zudem aus gemessenen Zeiten keine scheinbar verbindliche medizinische Entscheidung ableiten. Die 5–1–1-Regel ist keine universelle Freigabe, bis zu einem bestimmten Zeitpunkt zu Hause zu warten.

Für die Umsetzung zwingend: laufende Messung bei gesperrtem Bildschirm erhalten, versehentliches Beenden korrigierbar machen und „Zurücksetzen“ aus der primären Bedienzone entfernen.

### 3.3 Woche — Empfehlung: 3-a

| Kriterium | Begründung |
|---|---|
| A | Redaktionelles Wochenkapitel statt Bilderkarussell. Der Meilenstein wird zum Titelthema. |
| B | Der Bildschirm kann wie ein kurzer Artikel gelesen werden. Vor- und Zurückblättern steht an einer erwartbaren Stelle. |
| C | Die volle Textbreite reduziert Umbrüche. Gute Trennung zwischen Überschriften und eigentlichem Inhalt. |
| D | Der weitgehend einspaltige Aufbau verträgt Textwachstum besser als das linke Register in 3-b. |
| E | Baby, Körper, Tipp und Meilenstein sind eigenständige Inhalte. Die Zuordnung zwischen 23+4 und 24. Woche ist fachlich sauber. |
| F | Das jeweilige Wochenmotiv erlaubt eine zusammenhängende Serie eigener Illustrationen, ohne künstlich einen Baby-Hero wiederholen zu müssen. |

**Strenges Urteil:** Eine Schwangerschaftswoche ist kein Katalogartikel. Die entscheidende Leistung dieser Seite ist gute Redaktion.

3-b wirkt eigenständig, verbraucht aber dauerhaft Bildschirmbreite für eine Funktion, die nur gelegentlich benötigt wird. Das Register würde ich als temporäre Wochenübersicht behalten, nicht als permanente Navigation.

Die Klangzeichnung in 3-a ist eine Illustration und darf nicht als gemessener oder medizinischer Kurvenverlauf ausgegeben werden.

### 3.4 Werkzeuge — Empfehlung: 4-a

| Kriterium | Begründung |
|---|---|
| A | Aufgabenregister statt Kachelgitter. Die Gruppierung folgt dem Vorhaben der Nutzerin und nicht dem Bezahlstatus. |
| B | „Messen“, „Planen“ und „Essen“ sind bessere Suchanker als eine alphabetische Liste. |
| C | Die Zeilen sind ruhig, deutlich getrennt und kommen ohne dekorative Symbole aus. |
| D | Die Kategorien beanspruchen etwas Breite. Bei längeren Übersetzungen müssen sie oberhalb ihrer Gruppe stehen können. |
| E | Alle Werkzeuge bleiben auffindbar. Kostenpflichtige Funktionen sind einzeln gekennzeichnet, ohne kostenlose Funktionen abzuwerten. |
| F | Der Registergedanke passt zum Wochenbuch und zum Tagesprotokoll. |

**Strenges Urteil:** 4-b ist die schwächste Variante der Serie. Die alphabetische Gruppierung muss in jeder Sprache neu aufgebaut werden. Außerdem ist „zuletzt geöffnet“ nicht gleichbedeutend mit „jetzt wichtig“.

Auch 4-a würde ich nicht völlig unverändert veröffentlichen: Der gelbe Wehen-Knopf ist während der frühen Schwangerschaft überproportional prominent. Die hervorgehobene Funktion sollte über die Schwangerschaft hinweg sinnvoll wechseln oder von der Nutzerin selbst gewählt werden können. Der Wehen-Timer muss unabhängig davon jederzeit zugänglich bleiben.

### 3.5 Ich — Empfehlung: 5-a

| Kriterium | Begründung |
|---|---|
| A | Kein fingiertes Konto, kein Avatar, kein Verkaufsbanner als Kopfbereich. Der errechnete Termin bestimmt die Seite. |
| B | Persönliche Angaben lassen sich direkt über ihre jeweilige Zeile erreichen. In 5-b muss erst der gemeinsame Bearbeitungsmodus geöffnet werden. |
| C | Die Seite bleibt auch mit Preisen und Erläuterungen überblickbar. Der besonders sensible Abschluss ist getrennt. |
| D | Die Anordnung von Bezeichnung und Wert muss bei langen Übersetzungen auf zwei Zeilen wechseln können. Hier ist 5-b robuster. |
| E | Preise, Testzeitraum, Verlängerung, Plus-Leistungen und kostenlose Kernfunktionen werden angemessen voneinander unterschieden. |
| F | Weniger spektakulär als 5-b, aber überzeugender als persönlicher Verwaltungsbereich. |

**Strenges Urteil zum Abo:** Die Plus-Präsentation gehört auf diese Seite, aber nicht an deren Anfang. Wer gerade den Geburtstermin korrigieren oder Erinnerungen abschalten möchte, hat keine Kaufabsicht signalisiert.

Die vorgeschlagenen Preise ergeben folgende Rechnung:

| Tarif | Rechnerischer Vergleich |
|---|---:|
| Monat | 5,99 € |
| Sechs Monate einzeln | 35,94 € |
| Neun Monate einzeln | 53,91 € |
| Jahr | 29,99 € |
| Jahrespreis auf zwölf Monate umgelegt | ca. 2,50 €/Monat |
| Preisvorteil gegenüber zwölf Einzelmonaten | ca. 58,3 % |

**Sicher:** Bereits sechs bezahlte Einzelmonate kosten mehr als das Jahresabo.

**Kritischer Punkt:** Die Kernnutzung endet laut Soll mit der Geburt. Das Jahresabo umfasst für viele Käuferinnen also Monate, in denen die App keinen vorgesehenen Nutzen mehr bietet. Das macht den Jahrespreis nicht automatisch falsch, wohl aber eine aggressive Bewerbung mit zwölf Monaten Vergleichsnutzung fragwürdig.

Ich würde den tatsächlichen Jahrespreis deutlich nennen und den Monatspreis nicht künstlich verstecken. Eine spätere Laufzeitoption für die verbleibende Schwangerschaft wäre als Produktidee prüfenswert, nicht als bereits belegter Wachstumsvorteil.

**App-Store-Einordnung aus dem Gedächtnis:** Ein tatsächlicher Kaufbildschirm erfordert mehr als die hier gezeigte Plus-Vorschau, insbesondere klare Abonnementbedingungen, Zugriff auf die einschlägigen rechtlichen Informationen und eine Wiederherstellung bereits gekaufter Berechtigungen. Die aktuelle Fassung der Apple-Vorgaben habe ich hier nicht live überprüft. Die Testberechtigung und die tatsächlich verfügbaren Preise müssen aus der jeweiligen Store-Konfiguration kommen.

**Zum sensiblen Abschluss:** „Schwangerschaft beenden“ ist mehrdeutig und emotional belastet. Für die nächste Entwurfsrunde würde ich „Begleitung beenden oder pausieren“ testen. Die Folgeansicht muss ohne Kaufangebot, Schuldgefühl oder unnötige Rückfragen funktionieren. Erinnerungen müssen sich unmittelbar abstellen lassen.

### 3.6 Essen prüfen — Empfehlung: 6-b

| Kriterium | Begründung |
|---|---|
| A | Das Erscheinungsbild ist eine konkrete Entscheidungshilfe statt einer Lebensmittelbibliothek. Keine Suche, Artikelteaser oder Kategorien als Hauptelement. |
| B | Die Nutzerin wird unmittelbar zu der Information geführt, die für die Einschätzung tatsächlich fehlt. |
| C | Etwas dichter als 6-a. Die Handlung ist dennoch klarer als ein pauschales Ergebnis mit nachgeschobenem Warntext. |
| D | Die Antwortoptionen stehen untereinander und können in längeren Sprachen wachsen. Die Zutatenbeschriftungen benötigen eine flexible zweite Zeile. |
| E | Die Grenzen der Bilderkennung sind Bestandteil der Interaktion. Es entsteht weniger leicht der Eindruck, ein Foto könne Lebensmittelsicherheit beweisen. |
| F | Die Kombination aus kurzer Rückfrage und farblich getrenntem Zutatenbefund ist eigenständig und produktprägend. |

**Strenges Urteil:** Die größte Schwäche des gesamten Solls ist nicht die Gestaltung, sondern die implizite Annahme, ein Foto könne eine hinreichend sichere Essensfreigabe liefern.

Ein Foto kann unter anderem nicht zuverlässig belegen:

- ob ein Produkt pasteurisiert wurde,
- ob ein Lebensmittel vollständig durchgegart ist,
- wie lange es ungekühlt stand,
- ob Gemüse gründlich gewaschen wurde,
- welche nicht sichtbaren Zutaten enthalten sind.

Deshalb empfehle ich die Logik von 6-b als Standard. **6-a bleibt der geeignete Ergebniszustand, wenn die entscheidenden Informationen bereits bekannt oder bestätigt sind.** Beide Varianten haben unterschiedliche beispielhafte Eingangsinformationen: eine lesbare Speisekarte beziehungsweise ein Tellerfoto.

Zwei Begriffe müssen produktseitig strikt getrennt werden:

| Anzeige | Bedeutung |
|---|---|
| Erkennung: hoch / mittel / niedrig | Wie belastbar die Zuordnung einer Zutat zum Bild oder Text ist |
| Passt / mit Vorsicht / lieber nicht | Die bedingte ernährungsbezogene Einschätzung bei den bekannten Angaben |

Hohe Erkennungssicherheit bedeutet nicht hohe Lebensmittelsicherheit. Das Wort „Sicherheitsstufe“ aus dem Soll ist dafür zu unscharf.

Die Quellenbezeichnung BfR in den Entwürfen ist ein **redaktioneller Quellenplatzhalter auf Grundlage meines Gedächtnisses**, keine Behauptung einer geprüften Einzelreferenz für jede Beispielzutat. Vor Veröffentlichung braucht jede hinterlegte Regel eine tatsächlich überprüfte, auffindbare Quelle und einen dokumentierten Bearbeitungsstand.

### Abschließende Kontrolle der Eigenständigkeit

Die folgende Zuordnung verwendet die sechs vom Auftrag vorgegebenen Aufbau-Punkte. Dabei bedeutet ✓ eine von mir beurteilte wesentliche Abweichung. Ein Strich bedeutet, dass ich für diesen Punkt keine eigenständige Abweichung beanspruche.

| Variante | Hauptelement | Anordnung | Diagrammart | Hauptknöpfe | Gruppierung | Aufteilung | Summe |
|---|---|---|---|---|---|---|---:|
| 1-a | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6 |
| 1-b | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6 |
| 2-a | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6 |
| 2-b | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6 |
| 3-a | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 |
| 3-b | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 |
| 4-a | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 |
| 4-b | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6 |
| 5-a | ✓ | ✓ | – | ✓ | ✓ | – | 4 |
| 5-b | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 |
| 6-a | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 |
| 6-b | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 |

Das ist eine gestalterische Gegenprüfung anhand der vorgelegten Vergleichsbilder, keine rechtliche Unbedenklichkeitsbescheinigung.

### Empfohlene Serie

| Bildschirm | Auswahl | Prägendes Element |
|---|---|---|
| Heute | **1-a** | Tagesplus und Erntemaß |
| Wehen-Timer | **2-a** | Dauerprotokoll und breite Stopptaste |
| Woche | **3-a** | Redaktionelles Wochenkapitel |
| Werkzeuge | **4-a** | Aufgabenregister |
| Ich | **5-a** | Persönliche Angaben vor dem Abo |
| Essen prüfen | **6-b** | Entscheidende Rückfrage vor dem endgültigen Urteil |

**Mein Gesamturteil:** Diese Serie hat eine erkennbare Familie, ohne sechs gleich aussehende Seiten zu produzieren. Ihr stärkster gestalterischer Besitz ist das Erntemaß, ihr stärkster potenzieller Produktunterschied die ehrliche, korrigierbare Essensprüfung.

Vor einer Entwicklungsfreigabe würde ich drei Dinge verlangen: echte Tests mit großer Systemschrift und den längsten der acht Übersetzungen, eine medizinisch-redaktionelle Prüfung der kritischen Texte und einen technischen Nachweis, dass die versprochene lokale Essensprüfung auf den unterstützten iPhones tatsächlich funktioniert. Keinen dieser Nachweise ersetzt ein guter Entwurf.
