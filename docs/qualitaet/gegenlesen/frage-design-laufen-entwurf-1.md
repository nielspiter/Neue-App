# Gegenlesen: frage-design-laufen-entwurf-1

Stand: 2026-12-15 01:13 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-laufen-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-laufen-soll.md docs/qualitaet/gegenlesen/eingabe/design-laufen/marktfuehrer-1.jpg docs/qualitaet/gegenlesen/eingabe/design-laufen/marktfuehrer-2.jpg docs/qualitaet/gegenlesen/eingabe/design-laufen/marktfuehrer-3.jpg docs/qualitaet/gegenlesen/eingabe/design-laufen/marktfuehrer-4.jpg docs/qualitaet/gegenlesen/eingabe/design-laufen/marktfuehrer-5.jpg docs/qualitaet/gegenlesen/eingabe/design-laufen/marktfuehrer-6.jpg · geschätzte Kosten: 0.00 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil: Messkante

**Inspiration:** Die präzise Typografie eines Schweizer Fahrplans trifft auf die Markierungen einer Laufbahn und die handschriftliche Logik eines persönlichen Trainingsbuchs.

| Entscheidung | Ausführung |
|---|---|
| Schriftpaar | **IBM Plex Sans** für Bedienung und Texte, **Barlow Condensed** für Überschriften und Messwerte; beide aus Google Fonts. |
| Farben | Kühles Papierweiß, fast schwarzes Nachtblau, kräftiges Kobalt. Signalgelb ausschließlich zur Hervorhebung auf dunklem Grund. |
| Raster | 20 px Außenabstand, durchgehende Trennlinien, absichtlich unterschiedlich große Flächen. Keine schwebenden Karten. |
| Typografie | Messwerte dominieren. Einheiten stehen unmittelbar am Wert. Beschriftungen sind auch ohne Farberkennung verständlich. |
| Markenzeichen | Durchgehendes Wochenband mit wechselnder Dicke und separater Zielmarke; persönliche Hausrunden-Tafel; vorzeichenbehaftete Abstandsanzeige. |
| Bedienung | Rechteckiger Startknopf, große zusammenhängende Bedienflächen, aktive Zustände durch Schriftgewicht und Farbe. |
| Tonfall | „Noch 6,4 km.“ · „12 Sekunden zurück.“ · „Auf diesem iPhone gespeichert.“ |

```css
:root {
  --bg: #F4F7FB;
  --card: #FFFFFF;
  --ink: #101D34;
  --sub: #43536A;
  --line: #B6C4D6;
  --hair: 1px;
  --ac: #143FBD;
  --onac: #FFFFFF;
  --ac2: #F5E64B;
  --warn: #98254B;
  --ok: #00634F;
  --tint: #DFE8FF;
  --radius: 4px;
  --rule: 2px;
  --font: "IBM Plex Sans", Arial, sans-serif;
  --font-head: "Barlow Condensed", "Arial Narrow", sans-serif;
  --font-num: "Barlow Condensed", "Arial Narrow", sans-serif;
}
```

**Einordnung der Aussagen:**

- **Sicher:** Die sechs gelieferten Vergleichsbilder und die Vorgaben des Auftrags bilden die Grundlage. Die Beispieldaten sind rechnerisch aufeinander abgestimmt: 39:01 minus 38:12 ergibt 49 Sekunden; 23,6 von 30 km lassen 6,4 km offen.
- **Aus dem Gedächtnis:** Verfügbarkeit der beiden Schriftfamilien bei Google Fonts. Für die App würde ich die benötigten Schnitte lokal mitliefern, nicht über einen externen Dienst laden.
- **Entwurf/Schätzung:** Sämtliche gestalterischen Entscheidungen, ergänzten Trainingsdaten und Bewertungen. Keine Nutzertests, keine tatsächlich gerenderten Gerätetests und keine vorgetäuschte Kontrast- oder Lokalisierungsprüfung.
- **Wichtiger Widerspruch:** Der Live-Vergleich darf beim zweiten Lauf nicht hinter Plus liegen. Das widerspräche dem eigenen Freigabetest. Mindestens der vollständige erste Hausrunden-Vergleich muss ohne Abo funktionieren.

## 2. Zwölf Bildschirmentwürfe

Die Blöcke verwenden ausschließlich die Variablen aus Abschnitt 1. Die Schriftfamilien müssen im umgebenden Dokument verfügbar sein. Die kleinen Streckenkarten sind selbst gezeichnete, statische SVG-Schemata, keine echten Kartendaten.

Als gemeinsamer Beispielzeitpunkt dient Samstag, der 12. Dezember 2026. Montag 5,0 km Gehen, Mittwoch 11,2 km Rad, Samstag 7,4 km Lauf ergeben die dargestellten 23,6 km.

Heute, Runden, Verlauf und Ich verwenden die feste Menüleiste. Aufzeichnung und Auswertung sind eigenständige Arbeitsansichten ohne ablenkende Hauptnavigation.

### 1-a Wochenblatt: Statt eines sozialen Kartenfeeds stehen die eigene Woche als zusammenhängendes Messband, eine persönliche Bestzeitentafel und drei direkte Startmöglichkeiten im Vordergrund.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:51px 20px 0">
    <div style="display:flex;align-items:end;justify-content:space-between">
      <b style="font:700 39px/1 var(--font-head)">Heute</b>
      <div style="text-align:right;font-size:14px;color:var(--sub)">Sa, 12. Dezember<br>Freiburg im Breisgau</div>
    </div>
    <div style="margin-top:19px;border-top:var(--rule) solid var(--ink);padding-top:12px;display:flex;justify-content:space-between;align-items:center">
      <b style="font-size:16px">Diese Woche</b>
      <span style="font-size:14px;color:var(--sub)">7.–13. Dez.</span>
    </div>
    <div style="display:flex;align-items:baseline;gap:9px">
      <b style="font:700 74px/1.05 var(--font-num)">23,6</b>
      <span style="font:600 25px var(--font-head)">von 30 km</span>
      <b style="margin-left:auto;color:var(--ac);font-size:15px">6,4 km übrig</b>
    </div>
    <svg viewBox="0 0 350 82" style="display:block;width:100%;height:82px">
      <path d="M0 41H350" style="stroke:var(--line);stroke-width:var(--hair)"/>
      <path d="M0 26H39L55 41H95L109 7.4H141L155 41H245L259 18.8H291L305 41H350L305 41L291 63.2H259L245 41H155L141 74.6H109L95 41H55L39 56H0Z" style="fill:var(--ac)"/>
      <path d="M275 5V77" style="stroke:var(--ink);stroke-width:var(--rule)"/>
      <g style="font:600 13px var(--font);fill:var(--onac);text-anchor:middle">
        <text x="24" y="46">5,0</text><text x="125" y="46">11,2</text>
      </g>
      <text x="275" y="46" style="text-anchor:middle;font:700 13px var(--font);fill:var(--ac2)">7,4</text>
    </svg>
    <div style="display:grid;grid-template-columns:repeat(7,1fr);text-align:center;font-size:14px;color:var(--sub)">
      <span>Mo</span><span>Di</span><span>Mi</span><span>Do</span><span>Fr</span><b style="color:var(--ac)">Sa</b><span>So</span>
    </div>
    <svg viewBox="0 0 350 37" style="display:block;width:100%;margin-top:8px">
      <path d="M0 8H350" style="stroke:var(--line);stroke-width:var(--rule)"/>
      <path d="M0 8H236" style="stroke:var(--ac);stroke-width:calc(3 * var(--rule))"/>
      <path d="M300 0V17" style="stroke:var(--ink);stroke-width:var(--rule)"/>
      <text x="300" y="32" style="fill:var(--ink);font:600 14px var(--font);text-anchor:middle">Ziel 30 km</text>
    </svg>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:12px;border-top:var(--rule) solid var(--ink);padding-top:12px">
      <b style="font:700 30px var(--font-head)">Hausrunden</b>
      <b style="color:var(--ac);font-size:15px">Alle 8 →</b>
    </div>
    <div style="display:grid;grid-template-columns:1fr 75px 76px;align-items:center;row-gap:13px;margin-top:8px">
      <span style="font-size:13px;color:var(--sub)">Strecke</span>
      <span style="font-size:13px;text-align:right;color:var(--sub)">Zuletzt</span>
      <span style="font-size:13px;text-align:right;color:var(--sub)">Bestzeit</span>
      <div><b>Seerunde</b><div style="font-size:14px;color:var(--sub)">Lauf · 7,4 km</div></div>
      <b style="font:600 24px var(--font-num);text-align:right">39:01</b>
      <b style="font:700 24px var(--font-num);text-align:right;color:var(--ac)">38:12</b>
      <div><b>Arbeitsweg</b><div style="font-size:14px;color:var(--sub)">Rad · 11,2 km</div></div>
      <b style="font:600 24px var(--font-num);text-align:right">26:40</b>
      <b style="font:700 24px var(--font-num);text-align:right;color:var(--ac)">25:58</b>
      <div><b>Kirchberg-Schleife</b><div style="font-size:14px;color:var(--sub)">Lauf · 5,1 km</div></div>
      <b style="font:600 24px var(--font-num);text-align:right">28:14</b>
      <b style="font:700 24px var(--font-num);text-align:right;color:var(--ac)">27:46</b>
    </div>
  </div>
  <div style="position:absolute;left:20px;right:20px;bottom:106px">
    <div style="font-size:14px;color:var(--sub);margin-bottom:9px">Direkt aufzeichnen</div>
    <div style="display:grid;grid-template-columns:1.6fr 1fr 1fr;gap:7px;text-align:center;font-weight:600">
      <div style="padding:18px 0;background:var(--ac);color:var(--onac);border-radius:var(--radius)">Lauf starten</div>
      <div style="padding:16px 0;border:var(--rule) solid var(--ink);border-radius:var(--radius)">Rad</div>
      <div style="padding:16px 0;border:var(--rule) solid var(--ink);border-radius:var(--radius)">Gehen</div>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:54px;padding:5px 0 30px;background:var(--card);border-top:var(--hair) solid var(--line);display:grid;grid-template-columns:1fr 1fr 84px 1fr 1fr;align-items:center;text-align:center;font-size:15px">
    <b style="color:var(--ac)">Heute</b><span>Runden</span><b style="background:var(--ac);color:var(--onac);padding:13px 0;border-radius:var(--radius)">Start</b><span>Verlauf</span><span>Ich</span>
  </nav>
</div>
```

### 1-b Streckenpult: Eine dunkle Hausrunden-Tafel mit Streckensilhouette eröffnet den Bildschirm, darunter steht das Wochenband senkrecht neben der Zielbilanz statt über einer Aktivitätsliste.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--onac);padding:53px 20px 20px">
    <div style="display:flex;justify-content:space-between;font-size:15px">
      <b>Heute · Freiburg</b><span>Sa, 12. Dez.</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:17px">
      <b style="font:700 34px var(--font-head)">Hausrunden</b>
      <b style="font-size:15px;color:var(--ac2)">Alle 8 →</b>
    </div>
    <div style="border-top:var(--hair) solid var(--sub);margin-top:6px;padding-top:10px;display:flex;align-items:center;gap:15px">
      <svg viewBox="0 0 110 92" style="width:110px;height:92px">
        <path d="M17 70L7 48L20 25L42 20L52 8L82 14L101 32L94 59L76 78L42 84Z" style="fill:none;stroke:var(--ac2);stroke-width:calc(2 * var(--rule))"/>
        <path d="M13 66H24V77H13Z" style="fill:var(--onac)"/>
      </svg>
      <div style="flex:1">
        <b style="font:700 29px var(--font-head)">Seerunde</b>
        <div style="font-size:15px">7,4 km · Lauf</div>
        <div style="display:flex;align-items:baseline;gap:9px;margin-top:3px">
          <b style="font:700 38px var(--font-num);color:var(--ac2)">38:12</b>
          <span style="font-size:14px">Bestzeit</span>
        </div>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;border-top:var(--hair) solid var(--sub);padding:12px 0">
      <b>Arbeitsweg</b><span>Rad · 11,2 km</span><b>25:58</b>
    </div>
    <div style="display:flex;justify-content:space-between;border-top:var(--hair) solid var(--sub);padding-top:12px">
      <b>Kirchberg-Schleife</b><span>5,1 km</span><b>27:46</b>
    </div>
  </div>
  <div style="padding:20px;display:grid;grid-template-columns:132px 1fr;gap:17px">
    <div style="display:flex;gap:7px">
      <div style="display:grid;grid-template-rows:repeat(7,30px);align-items:center;font-size:14px;color:var(--sub)">
        <span>Mo</span><span>Di</span><span>Mi</span><span>Do</span><span>Fr</span><b style="color:var(--ac)">Sa</b><span>So</span>
      </div>
      <svg viewBox="0 0 92 210" style="height:210px;width:92px">
        <path d="M46 0V210" style="stroke:var(--line);stroke-width:var(--hair)"/>
        <path d="M31 0V23L46 35V55L12.4 65V85L46 95V145L23.8 155V175L46 185V210V185L68.2 175V155L46 145V95L79.6 85V65L46 55V35L61 23V0Z" style="fill:var(--ac)"/>
        <g style="font:600 13px var(--font);fill:var(--onac);text-anchor:middle">
          <text x="46" y="19">5</text><text x="46" y="80">11,2</text><text x="46" y="170">7,4</text>
        </g>
      </svg>
    </div>
    <div style="border-left:var(--hair) solid var(--line);padding-left:16px">
      <b style="font-size:16px">Diese Woche</b>
      <div style="font:700 66px/1.1 var(--font-num);margin-top:9px">23,6<span style="font-size:24px"> km</span></div>
      <div style="font-size:16px;color:var(--sub)">Ziel: 30 km</div>
      <svg viewBox="0 0 180 25" style="display:block;width:100%;margin:12px 0">
        <path d="M0 13H180" style="stroke:var(--line);stroke-width:var(--rule)"/>
        <path d="M0 13H126" style="stroke:var(--ac);stroke-width:calc(4 * var(--rule))"/>
        <path d="M160 1V25" style="stroke:var(--ink);stroke-width:var(--rule)"/>
      </svg>
      <b style="font:600 23px var(--font-head);color:var(--ac)">Noch 6,4 km.</b>
    </div>
  </div>
  <div style="position:absolute;left:20px;right:20px;bottom:108px">
    <div style="display:flex;justify-content:space-between;font-size:14px;margin-bottom:9px"><b>Einheit starten</b><span style="color:var(--sub)">Ohne Konto</span></div>
    <div style="display:grid;grid-template-columns:1.2fr 1fr 1fr;background:var(--ac);color:var(--onac);border-radius:var(--radius);text-align:center;font:600 23px var(--font-head)">
      <div style="padding:16px 0">Laufen</div>
      <div style="padding:16px 0;border-left:var(--hair) solid var(--onac)">Rad</div>
      <div style="padding:16px 0;border-left:var(--hair) solid var(--onac)">Gehen</div>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:54px;padding:5px 0 30px;background:var(--card);border-top:var(--hair) solid var(--line);display:grid;grid-template-columns:1fr 1fr 84px 1fr 1fr;align-items:center;text-align:center;font-size:15px">
    <b style="color:var(--ac)">Heute</b><span>Runden</span><b style="background:var(--ac);color:var(--onac);padding:13px 0;border-radius:var(--radius)">Start</b><span>Verlauf</span><span>Ich</span>
  </nav>
</div>
```

**Verhaltensentscheidung für beide Startvarianten:** Die drei Sportflächen starten unmittelbar. Der Mittelknopf startet die zuletzt verwendete Sportart, standardmäßig Laufen. Kein vorgeschaltetes Bestätigungsblatt. Die Ein-Tipp-Zusage gilt nach der notwendigen erstmaligen Berechtigungsvergabe; beim allerersten Aufruf wäre sie unseriös.

### 2-a Zeitduell: Der eigene Rückstand ist die größte Anzeige, ergänzt durch eine symmetrische Abstandsskala, seitlich angeordnete Messwerte und eine breite Pausentaste statt dreier gestapelter Zahlen mit Rundknopf.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ac);color:var(--onac);padding:53px 20px 24px">
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:16px">
      <b>LAUF · GPS aktiv</b><span>Auto-Pause an</span>
    </div>
    <div style="margin-top:25px;font:600 29px var(--font-head)">Seerunde erkannt</div>
    <div style="display:flex;align-items:baseline;gap:12px;margin-top:2px">
      <b style="font:700 123px/.98 var(--font-num);color:var(--ac2)">+12</b>
      <b style="font:600 43px var(--font-num);color:var(--ac2)">s</b>
    </div>
    <div style="font-size:21px;font-weight:600;margin-top:7px">hinter deiner Bestzeit</div>
    <svg viewBox="0 0 350 54" style="display:block;width:100%;margin-top:22px">
      <path d="M10 15H340" style="stroke:var(--onac);stroke-width:var(--hair)"/>
      <path d="M10 10V20M65 10V20M120 10V20M175 2V28M230 10V20M285 10V20M340 10V20" style="stroke:var(--onac);stroke-width:var(--rule)"/>
      <path d="M175 15H241" style="stroke:var(--ac2);stroke-width:calc(4 * var(--rule))"/>
      <path d="M241 2V28" style="stroke:var(--ac2);stroke-width:calc(2 * var(--rule))"/>
      <g style="font:600 14px var(--font);fill:var(--onac)">
        <text x="0" y="49">−30 s</text><text x="175" y="49" text-anchor="middle">Bestzeit</text><text x="350" y="49" text-anchor="end">+30 s</text>
      </g>
    </svg>
  </div>
  <div style="padding:21px 20px">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <div><b style="font:700 65px/1 var(--font-num)">4,62</b><span style="font:600 26px var(--font-head)"> km</span></div>
      <div style="text-align:right;font-size:16px;line-height:1.5">von 7,40 km<br><b>2,78 km übrig</b></div>
    </div>
    <svg viewBox="0 0 350 24" style="display:block;width:100%;margin:11px 0 20px">
      <path d="M0 12H350" style="stroke:var(--line);stroke-width:calc(3 * var(--rule))"/>
      <path d="M0 12H218.5" style="stroke:var(--ac);stroke-width:calc(3 * var(--rule))"/>
      <path d="M218.5 0V24M349 3V21" style="stroke:var(--ink);stroke-width:var(--rule)"/>
    </svg>
    <div style="display:grid;grid-template-columns:1fr 1fr;border-top:var(--rule) solid var(--ink);padding-top:15px">
      <div>
        <div style="font-size:17px">Ø Tempo /km</div>
        <b style="font:700 54px/1.2 var(--font-num)">5:12</b>
      </div>
      <div style="padding-left:23px;border-left:var(--hair) solid var(--line)">
        <div style="font-size:17px">Laufzeit</div>
        <b style="font:700 54px/1.2 var(--font-num)">24:03</b>
      </div>
    </div>
    <div style="margin-top:21px;font-size:16px;color:var(--sub)">Bestzeit an dieser Stelle: <b style="color:var(--ink)">23:51</b></div>
  </div>
  <div style="position:absolute;bottom:50px;left:20px;right:20px;display:grid;grid-template-columns:1fr 112px;gap:10px;text-align:center;align-items:stretch">
    <div style="background:var(--ink);color:var(--onac);padding:19px 0;font:700 31px var(--font-head);border-radius:var(--radius)">Pause</div>
    <div style="border:var(--rule) solid var(--ink);padding:22px 0;font-size:18px;font-weight:600;border-radius:var(--radius)">Sperren</div>
  </div>
</div>
```

### 2-b Kilometerkante: Eine senkrechte Streckenachse mit aktuellem Standort teilt die dunkle Anzeige asymmetrisch in Rundenfortschritt und groß gesetzte Laufwerte.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="position:absolute;inset:0;background:var(--ink);color:var(--onac);padding:53px 20px">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font-size:18px">Lauf · Seerunde</b>
      <span style="font-size:15px;color:var(--ac2)">GPS aktiv</span>
    </div>
    <div style="font-size:16px;margin-top:8px">Hausrunde erkannt · 7,4 km</div>
    <div style="display:grid;grid-template-columns:78px 1fr;gap:19px;margin-top:28px">
      <svg viewBox="0 0 78 454" style="width:78px;height:454px">
        <path d="M48 14V438" style="stroke:var(--sub);stroke-width:calc(3 * var(--rule))"/>
        <path d="M48 14V279" style="stroke:var(--ac2);stroke-width:calc(3 * var(--rule))"/>
        <path d="M37 14H60M37 71H60M37 129H60M37 186H60M37 243H60M37 300H60M37 358H60M37 415H60M30 438H66" style="stroke:var(--onac);stroke-width:var(--rule)"/>
        <path d="M25 279H77L65 268M77 279L65 290" style="stroke:var(--ac2);stroke-width:calc(2 * var(--rule));fill:none"/>
        <g style="font:600 16px var(--font);fill:var(--onac)">
          <text x="6" y="19">0</text><text x="6" y="76">1</text><text x="6" y="134">2</text><text x="6" y="191">3</text>
          <text x="6" y="248">4</text><text x="6" y="305">5</text><text x="6" y="363">6</text><text x="6" y="420">7</text>
          <text x="0" y="453">7,4</text>
        </g>
      </svg>
      <div>
        <div style="font-size:18px">Ø Tempo /km</div>
        <div style="font:700 92px/1 var(--font-num);margin:4px 0 18px">5:12</div>
        <div style="border-top:var(--hair) solid var(--sub);padding-top:13px">
          <span style="font-size:18px">Gelaufen</span>
          <div style="font:700 67px/1.1 var(--font-num)">4,62 <span style="font-size:29px">km</span></div>
        </div>
        <div style="margin-top:21px;padding:10px 12px;background:var(--ac2);color:var(--ink)">
          <b style="font:700 49px/1 var(--font-num)">+12 s</b>
          <div style="font-weight:600;font-size:17px">hinter Bestzeit</div>
        </div>
        <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:23px">
          <span style="font-size:18px">Zeit</span>
          <b style="font:700 45px var(--font-num)">24:03</b>
        </div>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;border-top:var(--hair) solid var(--sub);padding-top:17px;margin-top:19px;font-size:17px">
      <span>Noch 2,78 km</span><span>Auto-Pause an</span>
    </div>
    <div style="position:absolute;left:20px;right:20px;bottom:49px">
      <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:23px;font-size:17px">
        <b>Anzeige sperren</b><b>Karte öffnen</b>
      </div>
      <div style="text-align:center;padding:19px;background:var(--onac);color:var(--ink);font:700 32px var(--font-head);border-radius:var(--radius)">Aufzeichnung pausieren</div>
    </div>
  </div>
</div>
```

**Strenge Produktentscheidung für beide Live-Ansichten:** Kein direkt erreichbares Beenden während der laufenden Aufzeichnung. Pause → Beenden → automatisch lokal gespeichert. „Fertig“ verlässt anschließend nur die Auswertung, es speichert nicht erst dann. Damit bleibt der Speichervorgang kurz und versehentliches Beenden schwieriger.

### 3-a Sekundenbilanz: Die persönliche Zeitdifferenz und ihr Verlauf eröffnen die Auswertung, während Karte, Höhenprofil und Kilometerzeiten untergeordnet bleiben und soziale Aktionen vollständig entfallen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:50px 20px 0">
    <div style="display:flex;justify-content:space-between;font-size:16px">
      <b style="color:var(--ok)">Gespeichert</b><b style="color:var(--ac)">Fertig</b>
    </div>
    <div style="font:700 34px var(--font-head);margin-top:16px">Seerunde</div>
    <div style="font-size:15px;color:var(--sub)">Lauf · 12. Dezember · 09:14 · Freiburg</div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:7px">
      <b style="font:700 75px/1 var(--font-num)">39:01</b>
      <div style="text-align:right">
        <b style="font:700 34px var(--font-num);color:var(--warn)">+49 s</b>
        <div style="font-size:14px">Bestzeit 38:12</div>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;margin:10px 0 17px;font-size:17px;font-weight:600">
      <span>7,40 km</span><span>5:16 /km</span><span>64 m aufwärts</span>
    </div>
    <div style="border-top:var(--rule) solid var(--ink);padding-top:10px;display:flex;justify-content:space-between">
      <b>Abstand zur Bestzeit</b><span style="font-size:14px;color:var(--sub)">Sekunden</span>
    </div>
    <svg viewBox="0 0 350 100" style="width:100%;display:block;margin-top:5px">
      <path d="M23 12H340M23 45H340M23 78H340" style="stroke:var(--line);stroke-width:var(--hair)"/>
      <path d="M23 78L66 75.4L109 71.4L152 68.8L195 64.8L238 59.5L281 45L323 22.6L340 13.3V78H23Z" style="fill:var(--tint)"/>
      <path d="M23 78L66 75.4L109 71.4L152 68.8L195 64.8L238 59.5L281 45L323 22.6L340 13.3" style="fill:none;stroke:var(--ac);stroke-width:calc(1.5 * var(--rule))"/>
      <path d="M336 9H344V17H336Z" style="fill:var(--ac)"/>
      <g style="font:500 12px var(--font);fill:var(--sub)">
        <text x="0" y="16">50</text><text x="0" y="49">25</text><text x="7" y="82">0</text>
        <text x="23" y="96">Start</text><text x="109" y="96">2</text><text x="195" y="96">4</text><text x="281" y="96">6</text><text x="348" y="96" text-anchor="end">7,4 km</text>
      </g>
    </svg>
    <div style="display:grid;grid-template-columns:1fr 1fr;gap:14px;margin-top:13px">
      <div>
        <b style="font-size:15px">Strecke</b>
        <svg viewBox="0 0 168 90" style="width:100%;display:block;background:var(--card);margin-top:6px">
          <path d="M0 15L168 62M20 0L74 90M97 0L143 90M0 74L168 17" style="stroke:var(--line);stroke-width:var(--rule);fill:none"/>
          <path d="M58 33Q86 17 111 36L107 61L67 65L52 50Z" style="fill:var(--tint)"/>
          <path d="M33 68L19 43L37 20L72 15L93 8L129 18L150 43L136 69L93 81L52 77Z" style="stroke:var(--ac);stroke-width:calc(1.5 * var(--rule));fill:none"/>
          <path d="M29 64H37V72H29Z" style="fill:var(--ink)"/>
        </svg>
      </div>
      <div>
        <b style="font-size:15px">Höhenprofil</b>
        <svg viewBox="0 0 168 90" style="width:100%;display:block;margin-top:6px">
          <path d="M0 75L23 68L44 53L57 18L70 12L89 25L115 49L130 57L147 67L168 75V82H0Z" style="fill:var(--tint)"/>
          <path d="M0 75L23 68L44 53L57 18L70 12L89 25L115 49L130 57L147 67L168 75" style="stroke:var(--ac);stroke-width:var(--rule);fill:none"/>
          <text x="84" y="14" style="font:500 12px var(--font);fill:var(--sub)">274 m</text>
        </svg>
      </div>
    </div>
    <div style="border-top:var(--rule) solid var(--ink);margin-top:16px;padding-top:10px;display:flex;justify-content:space-between">
      <b>Kilometerzeiten</b><span style="color:var(--sub);font-size:14px">Zeit je Abschnitt</span>
    </div>
    <div style="display:grid;grid-template-columns:1fr 1fr;column-gap:26px;row-gap:7px;margin-top:10px;font-size:16px">
      <span>1 <b style="float:right;color:var(--ac)">5:08</b></span><span>5 <b style="float:right">5:21</b></span>
      <span>2 <b style="float:right">5:12</b></span><span>6 <b style="float:right">5:14</b></span>
      <span>3 <b style="float:right">5:19</b></span><span>7 <b style="float:right">5:13</b></span>
      <span>4 <b style="float:right">5:27</b></span><span>Rest 0,4 <b style="float:right">2:07</b></span>
    </div>
    <div style="margin-top:16px;color:var(--ac);font-weight:600;font-size:15px">Bestleistungen dieser Einheit →</div>
  </div>
  <div style="position:absolute;bottom:39px;left:20px;right:20px;display:grid;grid-template-columns:1fr 1.7fr;gap:10px;text-align:center;font-weight:600">
    <div style="padding:14px;border:var(--rule) solid var(--ink);border-radius:var(--radius)">GPX</div>
    <div style="padding:16px 0;background:var(--ac);color:var(--onac);border-radius:var(--radius)">Als Bild teilen</div>
  </div>
</div>
```

### 3-b Laufprotokoll: Ein farbiger Ergebnisstreifen führt in ein zweispaltiges Protokoll aus Abschnittszeiten und Streckenzeichnung, ergänzt durch eine ausdrücklich gekennzeichnete private Teilen-Funktion.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--onac);padding:51px 20px 21px">
    <div style="display:flex;justify-content:space-between;font-size:16px"><span>Auf dem iPhone gespeichert</span><b style="color:var(--ac2)">Fertig</b></div>
    <div style="display:flex;align-items:baseline;justify-content:space-between;margin-top:20px">
      <b style="font:700 34px var(--font-head)">Seerunde</b>
      <span style="font-size:15px">12.12.26 · Lauf</span>
    </div>
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <b style="font:700 72px/1.1 var(--font-num)">39:01</b>
      <b style="font:700 41px var(--font-num);color:var(--ac2)">+49 s</b>
    </div>
    <div style="display:flex;justify-content:space-between;font-size:16px;margin-top:4px">
      <span>7,40 km · 5:16 /km</span><span>Bestzeit 38:12</span>
    </div>
  </div>
  <div style="display:grid;grid-template-columns:133px 1fr;gap:18px;padding:20px">
    <div>
      <b style="font:600 23px var(--font-head)">Abschnitte</b>
      <div style="display:flex;justify-content:space-between;color:var(--sub);font-size:14px;margin-top:9px"><span>km</span><span>Zeit</span></div>
      <div style="line-height:1.77;font-size:17px;margin-top:5px">
        <div style="border-top:var(--hair) solid var(--line)">1 <b style="float:right;color:var(--ac)">5:08</b></div>
        <div style="border-top:var(--hair) solid var(--line)">2 <b style="float:right">5:12</b></div>
        <div style="border-top:var(--hair) solid var(--line)">3 <b style="float:right">5:19</b></div>
        <div style="border-top:var(--hair) solid var(--line)">4 <b style="float:right">5:27</b></div>
        <div style="border-top:var(--hair) solid var(--line)">5 <b style="float:right">5:21</b></div>
        <div style="border-top:var(--hair) solid var(--line)">6 <b style="float:right">5:14</b></div>
        <div style="border-top:var(--hair) solid var(--line)">7 <b style="float:right">5:13</b></div>
        <div style="border-top:var(--hair) solid var(--line)">0,4 <b style="float:right">2:07</b></div>
      </div>
    </div>
    <div>
      <b style="font:600 23px var(--font-head)">Freiburg</b>
      <svg viewBox="0 0 199 175" style="width:100%;display:block;background:var(--card);margin-top:11px">
        <path d="M0 30L199 70M18 0L76 175M145 0L161 175M0 132L199 95M93 0L40 175" style="fill:none;stroke:var(--line);stroke-width:var(--rule)"/>
        <path d="M69 54Q98 31 128 52L144 88L111 127L71 117L50 89Z" style="fill:var(--tint)"/>
        <path d="M39 131L19 87L40 43L74 33L90 14L146 25L181 63L168 113L134 146L72 157Z" style="fill:none;stroke:var(--ac);stroke-width:calc(2 * var(--rule))"/>
        <path d="M34 126H44V136H34Z" style="fill:var(--ink)"/>
        <text x="98" y="90" style="font:500 13px var(--font);text-anchor:middle;fill:var(--sub)">See</text>
      </svg>
      <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:9px"><b>Höhe</b><span style="font-size:15px">+64 m</span></div>
      <svg viewBox="0 0 199 62" style="display:block;width:100%;margin-top:7px">
        <path d="M0 55L26 50L46 34L74 5L92 12L122 35L155 44L199 55V61H0Z" style="fill:var(--tint)"/>
        <path d="M0 55L26 50L46 34L74 5L92 12L122 35L155 44L199 55" style="stroke:var(--ac);stroke-width:var(--rule);fill:none"/>
      </svg>
    </div>
  </div>
  <div style="margin:0 20px;border-top:var(--rule) solid var(--ink);padding-top:12px">
    <b style="font:600 24px var(--font-head)">Schnellste Abschnitte heute</b>
    <div style="display:flex;justify-content:space-between;font-size:18px;margin-top:8px">
      <span>1 km <b>5:08</b></span><span>5 km <b>26:27</b></span>
    </div>
    <div style="margin-top:16px;color:var(--ac);font-weight:600">Alle persönlichen Bestleistungen →</div>
  </div>
  <div style="position:absolute;left:20px;right:20px;bottom:37px">
    <div style="font-size:14px;color:var(--sub);margin-bottom:9px">Im geteilten Bild fehlen Start- und Zielbereich.</div>
    <div style="display:flex;align-items:center;gap:19px">
      <div style="background:var(--ac);color:var(--onac);padding:16px 22px;border-radius:var(--radius);font-weight:600">Bildvorschau</div>
      <b style="color:var(--ac)">GPX exportieren</b>
    </div>
  </div>
</div>
```

**Datenschutzentscheidung:** „Als Bild teilen“ führt zunächst in eine Vorschau mit ausgeblendeter Schutzzone. Der separate GPX-Export darf nicht stillschweigend denselben Schutz suggerieren. Enthält er die vollständige Spur, muss das vor dem Export ausdrücklich dastehen.

### 4-a Streckenregister: Statt einer großen Suchkarte mit fremden Segmenten zeigt ein typografisches Register eigene Streckensilhouetten, Wiederholungen und direkt vergleichbare Bestzeiten.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <b style="font:700 39px var(--font-head)">Hausrunden</b>
      <b style="color:var(--ac)">Suchen</b>
    </div>
    <div style="font-size:16px;color:var(--sub);margin-top:4px">8 Strecken · automatisch erkannt</div>
    <div style="display:flex;gap:24px;align-items:center;margin-top:20px;border-bottom:var(--hair) solid var(--line);font-size:16px">
      <b style="padding:12px 0;border-bottom:var(--rule) solid var(--ac);color:var(--ac)">Alle 8</b>
      <span>Lauf 5</span><span>Rad 2</span><span>Gehen 1</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:20px">
      <b style="font-size:15px">Zuletzt genutzt ↓</b>
      <span style="font-size:14px;color:var(--sub)">Eigene Bestzeit</span>
    </div>
    <div style="display:grid;grid-template-columns:65px 1fr 69px;gap:10px;align-items:center;padding:16px 0;border-top:var(--rule) solid var(--ink);margin-top:9px">
      <svg viewBox="0 0 65 58" style="width:65px;height:58px">
        <path d="M11 46L4 27L13 14L27 11L34 4L51 9L61 24L56 41L42 52L22 54Z" style="stroke:var(--ac);stroke-width:calc(1.5 * var(--rule));fill:none"/>
      </svg>
      <div>
        <b style="font:700 25px var(--font-head)">Seerunde</b>
        <div style="font-size:15px">Lauf · 7,4 km</div>
        <div style="font-size:14px;color:var(--sub);margin-top:3px">18-mal · heute 39:01</div>
      </div>
      <div style="text-align:right"><b style="font:700 29px var(--font-num);color:var(--ac)">38:12</b><div style="font-size:14px;margin-top:4px">+49 s</div></div>
    </div>
    <div style="display:grid;grid-template-columns:65px 1fr 69px;gap:10px;align-items:center;padding:16px 0;border-top:var(--hair) solid var(--line)">
      <svg viewBox="0 0 65 58" style="width:65px;height:58px">
        <path d="M5 50L18 38L15 29L29 26L35 13L53 17L60 5" style="stroke:var(--ac);stroke-width:calc(1.5 * var(--rule));fill:none"/>
        <path d="M2 47H8V53H2ZM57 2H63V8H57Z" style="fill:var(--ink)"/>
      </svg>
      <div>
        <b style="font:700 25px var(--font-head)">Arbeitsweg</b>
        <div style="font-size:15px">Rad · 11,2 km</div>
        <div style="font-size:14px;color:var(--sub);margin-top:3px">32-mal · Mi 26:40</div>
      </div>
      <div style="text-align:right"><b style="font:700 29px var(--font-num);color:var(--ac)">25:58</b><div style="font-size:14px;margin-top:4px">+42 s</div></div>
    </div>
    <div style="display:grid;grid-template-columns:65px 1fr 69px;gap:10px;align-items:center;padding:16px 0;border-top:var(--hair) solid var(--line)">
      <svg viewBox="0 0 65 58" style="width:65px;height:58px">
        <path d="M7 48L10 26L24 7L31 19L41 8L59 31L51 47L28 53Z" style="stroke:var(--ac);stroke-width:calc(1.5 * var(--rule));fill:none"/>
      </svg>
      <div>
        <b style="font:700 22px var(--font-head)">Kirchberg-Schleife</b>
        <div style="font-size:15px">Lauf · 5,1 km</div>
        <div style="font-size:14px;color:var(--sub);margin-top:3px">9-mal · 3. Dez. 28:14</div>
      </div>
      <div style="text-align:right"><b style="font:700 29px var(--font-num);color:var(--ac)">27:46</b><div style="font-size:14px;margin-top:4px">+28 s</div></div>
    </div>
    <div style="display:grid;grid-template-columns:65px 1fr 69px;gap:10px;align-items:center;padding:16px 0;border-top:var(--hair) solid var(--line)">
      <svg viewBox="0 0 65 58" style="width:65px;height:58px">
        <path d="M5 41L13 21L46 8L60 20L38 49L20 48Z" style="stroke:var(--ac);stroke-width:calc(1.5 * var(--rule));fill:none"/>
      </svg>
      <div><b style="font:700 24px var(--font-head)">Dreisamweg</b><div style="font-size:15px">Gehen · 5,0 km</div><div style="font-size:14px;color:var(--sub)">6-mal · Mo 52:30</div></div>
      <div style="text-align:right"><b style="font:700 29px var(--font-num);color:var(--ac)">49:20</b><div style="font-size:14px">+3:10</div></div>
    </div>
    <div style="border-top:var(--hair) solid var(--line);padding-top:14px;display:flex;justify-content:space-between;font-size:15px">
      <b style="color:var(--ac)">4 weitere Strecken</b><span style="color:var(--sub)">Erkennung erklären</span>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:54px;padding:5px 0 30px;background:var(--card);border-top:var(--hair) solid var(--line);display:grid;grid-template-columns:1fr 1fr 84px 1fr 1fr;align-items:center;text-align:center;font-size:15px">
    <span>Heute</span><b style="color:var(--ac)">Runden</b><b style="background:var(--ac);color:var(--onac);padding:13px 0;border-radius:var(--radius)">Start</b><span>Verlauf</span><span>Ich</span>
  </nav>
</div>
```

### 4-b Persönliche Zeitentafel: Eine ausgewählte Hausrunde mit eigener Zeitverteilung und datierter Vergleichsliste ersetzt die Kartensuche samt Segmentranglisten.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:700 36px var(--font-head)">Hausrunden</b>
      <b style="font-size:16px;color:var(--ac)">Alle 8 öffnen</b>
    </div>
    <div style="display:flex;gap:19px;margin-top:18px;align-items:center;border-bottom:var(--hair) solid var(--line);font-size:15px">
      <b style="padding:12px 0;border-bottom:var(--rule) solid var(--ac);color:var(--ac)">Seerunde</b>
      <span>Arbeitsweg</span><span>Kirchberg …</span>
    </div>
  </div>
  <div style="background:var(--ink);color:var(--onac);padding:18px 20px 21px;margin-top:16px">
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:16px">
      <b>Lauf · 7,4 km</b><span>18 Aufzeichnungen</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:6px">
      <div>
        <b style="font:700 65px/1.1 var(--font-num);color:var(--ac2)">38:12</b>
        <div style="font-size:15px">Bestzeit · 5. Dezember</div>
      </div>
      <svg viewBox="0 0 120 90" style="width:120px;height:90px">
        <path d="M18 68L9 45L24 22L43 18L57 6L89 13L111 35L101 61L80 78L42 84Z" style="fill:none;stroke:var(--onac);stroke-width:calc(2 * var(--rule))"/>
        <path d="M13 63H23V73H13Z" style="fill:var(--ac2)"/>
      </svg>
    </div>
  </div>
  <div style="padding:18px 20px">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 25px var(--font-head)">Die letzten 8 Läufe</b>
      <span style="font-size:14px;color:var(--sub)">Zeit in min</span>
    </div>
    <svg viewBox="0 0 350 132" style="display:block;width:100%;margin-top:7px">
      <path d="M45 13H345M45 56H345M45 99H345" style="stroke:var(--line);stroke-width:var(--hair)"/>
      <path d="M51 20V99M92 40V99M133 30V99M174 61V99M215 49V99M256 72V99M297 94V99M338 73V99" style="stroke:var(--ac);stroke-width:calc(6 * var(--rule))"/>
      <path d="M45 94H345" style="stroke:var(--ink);stroke-width:var(--rule)"/>
      <path d="M292 89H302V99H292Z" style="fill:var(--ink)"/>
      <g style="font:500 13px var(--font);fill:var(--sub)">
        <text x="0" y="18">41:20</text><text x="0" y="61">39:40</text><text x="0" y="104">38:00</text>
        <text x="45" y="125">Okt.</text><text x="173" y="125">Nov.</text><text x="345" y="125" text-anchor="end">Heute</text>
      </g>
    </svg>
    <div style="display:grid;grid-template-columns:1fr 73px 86px;row-gap:12px;align-items:center;border-top:var(--rule) solid var(--ink);padding-top:11px">
      <span style="font-size:14px;color:var(--sub)">Datum</span><span style="text-align:right;font-size:14px;color:var(--sub)">Zeit</span><span style="text-align:right;font-size:14px;color:var(--sub)">Abstand</span>
      <b>Heute</b><b style="text-align:right">39:01</b><b style="text-align:right">+49 s</b>
      <b>5. Dezember</b><b style="text-align:right;color:var(--ac)">38:12</b><b style="text-align:right;color:var(--ac)">Bestzeit</b>
      <span>28. November</span><b style="text-align:right">39:03</b><span style="text-align:right">+51 s</span>
      <span>21. November</span><b style="text-align:right">39:56</b><span style="text-align:right">+1:44</span>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:19px;font-size:15px">
      <b style="color:var(--ac)">Alle 18 Zeiten →</b><span style="color:var(--sub)">Runde bearbeiten</span>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:54px;padding:5px 0 30px;background:var(--card);border-top:var(--hair) solid var(--line);display:grid;grid-template-columns:1fr 1fr 84px 1fr 1fr;align-items:center;text-align:center;font-size:15px">
    <span>Heute</span><b style="color:var(--ac)">Runden</b><b style="background:var(--ac);color:var(--onac);padding:13px 0;border-radius:var(--radius)">Start</b><span>Verlauf</span><span>Ich</span>
  </nav>
</div>
```

**Widerspruch zum bequemen Produktentwurf:** „Automatisch erkannt“ darf nicht „automatisch und unwiderruflich zusammengelegt“ heißen. Die Detailansicht braucht eine Möglichkeit, falsch erkannte Aufzeichnungen aus einer Runde zu entfernen, Runden umzubenennen und ähnliche Strecken getrennt zu halten. Das ist wichtiger als eine besonders hübsche Trendkurve.

### 5-a Kalenderbuch: Ein echter Monatskalender mit Tageskilometern und genau einer ausgewählten Einheit ersetzt das Trenddiagramm mit darunter fortgesetztem Kartenfeed.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 39px var(--font-head)">Verlauf</b>
      <b style="color:var(--ac)">Suchen</b>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:16px">
      <b style="font-size:26px;color:var(--ac)">←</b>
      <b style="font:600 26px var(--font-head)">Dezember 2026</b>
      <b style="font-size:26px;color:var(--sub)">→</b>
    </div>
    <div style="display:flex;align-items:baseline;justify-content:space-between;margin:7px 0 18px">
      <b style="font:700 40px var(--font-num)">47,3 <span style="font-size:22px">km</span></b>
      <span style="font-size:16px">6 Einheiten</span>
      <b style="font-size:15px;color:var(--ac)">Alle Sportarten</b>
    </div>
    <div style="display:grid;grid-template-columns:repeat(7,1fr);text-align:center;font-size:14px;color:var(--sub);padding:8px 0;border-top:var(--rule) solid var(--ink)">
      <b>Mo</b><b>Di</b><b>Mi</b><b>Do</b><b>Fr</b><b>Sa</b><b>So</b>
    </div>
    <div style="display:grid;grid-template-columns:repeat(7,1fr);grid-auto-rows:52px;text-align:center;font-size:16px;line-height:23px;background:var(--card);border-top:var(--hair) solid var(--line);border-bottom:var(--hair) solid var(--line)">
      <div style="color:var(--sub)">30</div>
      <div style="background:var(--tint)">1<br><b style="font-size:14px;color:var(--ac)">11,2</b></div>
      <div>2</div>
      <div style="background:var(--tint)">3<br><b style="font-size:14px;color:var(--ac)">5,1</b></div>
      <div>4</div>
      <div style="background:var(--tint)">5<br><b style="font-size:14px;color:var(--ac)">7,4</b></div>
      <div>6</div>
      <div style="background:var(--tint)">7<br><b style="font-size:14px;color:var(--ac)">5,0</b></div>
      <div>8</div>
      <div style="background:var(--tint)">9<br><b style="font-size:14px;color:var(--ac)">11,2</b></div>
      <div>10</div><div>11</div>
      <div style="background:var(--ac);color:var(--onac);font-weight:700">12<br><span style="font-size:14px">7,4</span></div>
      <div>13</div>
      <div>14</div><div>15</div><div>16</div><div>17</div><div>18</div><div>19</div><div>20</div>
      <div>21</div><div>22</div><div>23</div><div>24</div><div>25</div><div>26</div><div>27</div>
      <div>28</div><div>29</div><div>30</div><div>31</div>
    </div>
    <div style="font-size:14px;color:var(--sub);margin-top:9px">Blaue Zahlen: Kilometer an diesem Tag</div>
    <div style="margin-top:19px;border-top:var(--rule) solid var(--ink);padding-top:12px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <b style="font-size:15px">Samstag, 12. Dezember</b>
        <span style="font-size:15px;color:var(--sub)">09:14 Uhr</span>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:8px">
        <b style="font:700 31px var(--font-head)">Seerunde</b>
        <b style="font:700 37px var(--font-num)">39:01</b>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;font-size:16px">
        <span>Lauf · 7,4 km · 5:16 /km</span>
        <b style="color:var(--ac)">Öffnen →</b>
      </div>
      <div style="margin-top:13px;font-size:15px;color:var(--sub)">49 Sekunden hinter deiner Bestzeit.</div>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:54px;padding:5px 0 30px;background:var(--card);border-top:var(--hair) solid var(--line);display:grid;grid-template-columns:1fr 1fr 84px 1fr 1fr;align-items:center;text-align:center;font-size:15px">
    <span>Heute</span><span>Runden</span><b style="background:var(--ac);color:var(--onac);padding:13px 0;border-radius:var(--radius)">Start</b><b style="color:var(--ac)">Verlauf</b><span>Ich</span>
  </nav>
</div>
```

### 5-b Kilometerjournal: Eine fortlaufende, nach Wochen gegliederte Buchführung mit Datumsrand und kompakten Messzeilen ersetzt große Aktivitätskarten, Kartenbilder und das allgemeine Fortschrittsdiagramm.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 39px var(--font-head)">Verlauf</b>
      <b style="color:var(--ac)">Suchen</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:16px;padding-bottom:14px">
      <b style="font-size:18px">Dezember 2026 ↓</b>
      <span style="font-size:15px;color:var(--ac)">Alle Sportarten ↓</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;background:var(--ink);color:var(--onac);padding:12px 11px">
      <b style="font-size:16px">7.–13. Dezember</b>
      <b style="font:700 25px var(--font-num);color:var(--ac2)">23,6 km</b>
    </div>
    <div style="display:grid;grid-template-columns:48px 1fr 74px;gap:12px;align-items:center;padding:13px 0">
      <div style="border-right:var(--rule) solid var(--ac);line-height:1">
        <b style="font:700 30px var(--font-num)">12</b><div style="font-size:14px">Sa</div>
      </div>
      <div><b style="font-size:18px">Seerunde</b><div style="font-size:14px;color:var(--sub);margin-top:4px">Lauf · 5:16 /km</div></div>
      <div style="text-align:right"><b style="font:700 24px var(--font-num)">7,4 km</b><div style="font-size:15px">39:01</div></div>
    </div>
    <div style="display:grid;grid-template-columns:48px 1fr 74px;gap:12px;align-items:center;padding:13px 0;border-top:var(--hair) solid var(--line)">
      <div style="border-right:var(--rule) solid var(--line);line-height:1"><b style="font:700 30px var(--font-num)">09</b><div style="font-size:14px">Mi</div></div>
      <div><b style="font-size:18px">Arbeitsweg</b><div style="font-size:14px;color:var(--sub);margin-top:4px">Rad · 25,2 km/h</div></div>
      <div style="text-align:right"><b style="font:700 24px var(--font-num)">11,2 km</b><div style="font-size:15px">26:40</div></div>
    </div>
    <div style="display:grid;grid-template-columns:48px 1fr 74px;gap:12px;align-items:center;padding:13px 0;border-top:var(--hair) solid var(--line)">
      <div style="border-right:var(--rule) solid var(--line);line-height:1"><b style="font:700 30px var(--font-num)">07</b><div style="font-size:14px">Mo</div></div>
      <div><b style="font-size:18px">Dreisamweg</b><div style="font-size:14px;color:var(--sub);margin-top:4px">Gehen · 10:30 /km</div></div>
      <div style="text-align:right"><b style="font:700 24px var(--font-num)">5,0 km</b><div style="font-size:15px">52:30</div></div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;background:var(--tint);padding:11px;margin-top:7px">
      <b style="font-size:16px">30. Nov.–6. Dez.</b>
      <b style="font:700 25px var(--font-num)">23,7 km</b>
    </div>
    <div style="display:grid;grid-template-columns:48px 1fr 74px;gap:12px;align-items:center;padding:13px 0">
      <div style="border-right:var(--rule) solid var(--line);line-height:1"><b style="font:700 30px var(--font-num)">05</b><div style="font-size:14px">Sa</div></div>
      <div><b style="font-size:18px">Seerunde</b><div style="font-size:14px;color:var(--ac);margin-top:4px;font-weight:600">Persönliche Bestzeit</div></div>
      <div style="text-align:right"><b style="font:700 24px var(--font-num)">7,4 km</b><div style="font-size:15px">38:12</div></div>
    </div>
    <div style="display:grid;grid-template-columns:48px 1fr 74px;gap:12px;align-items:center;padding:13px 0;border-top:var(--hair) solid var(--line)">
      <div style="border-right:var(--rule) solid var(--line);line-height:1"><b style="font:700 30px var(--font-num)">03</b><div style="font-size:14px">Do</div></div>
      <div><b style="font-size:16px">Kirchberg-Schleife</b><div style="font-size:14px;color:var(--sub);margin-top:4px">Lauf · 5:32 /km</div></div>
      <div style="text-align:right"><b style="font:700 24px var(--font-num)">5,1 km</b><div style="font-size:15px">28:14</div></div>
    </div>
    <div style="display:grid;grid-template-columns:48px 1fr 74px;gap:12px;align-items:center;padding:13px 0;border-top:var(--hair) solid var(--line)">
      <div style="border-right:var(--rule) solid var(--line);line-height:1"><b style="font:700 30px var(--font-num)">01</b><div style="font-size:14px">Di</div></div>
      <div><b style="font-size:18px">Arbeitsweg</b><div style="font-size:14px;color:var(--sub);margin-top:4px">Rad · 24,7 km/h</div></div>
      <div style="text-align:right"><b style="font:700 24px var(--font-num)">11,2 km</b><div style="font-size:15px">27:15</div></div>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:54px;padding:5px 0 30px;background:var(--card);border-top:var(--hair) solid var(--line);display:grid;grid-template-columns:1fr 1fr 84px 1fr 1fr;align-items:center;text-align:center;font-size:15px">
    <span>Heute</span><span>Runden</span><b style="background:var(--ac);color:var(--onac);padding:13px 0;border-radius:var(--radius)">Start</b><b style="color:var(--ac)">Verlauf</b><span>Ich</span>
  </nav>
</div>
```

### 6-a Mein Archiv: An die Stelle von Avatar, Followerzahlen und Abo-Werbebanner treten der lokale Datenbestand, konkrete Datenschutzkontrollen und nach Zweck geordnete Einstellungen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 39px var(--font-head)">Ich</b>
      <span style="font-size:15px;color:var(--sub)">Kein Konto</span>
    </div>
    <div style="border-top:var(--rule) solid var(--ink);margin-top:15px;padding-top:12px">
      <b style="font-size:16px">Mein Lauf- und Radtagebuch</b>
      <div style="display:flex;align-items:center;gap:16px;margin-top:3px">
        <b style="font:700 76px/1.1 var(--font-num);color:var(--ac)">142</b>
        <div style="font-size:17px;line-height:1.5"><b>Einheiten</b><br><span style="color:var(--sub)">seit März 2026</span></div>
      </div>
      <div style="font-size:15px;color:var(--sub)">Auf diesem iPhone gespeichert.</div>
    </div>
    <div style="margin-top:20px;background:var(--ink);color:var(--onac);padding:15px 16px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <b style="font:600 24px var(--font-head)">Privat teilen</b>
        <b style="color:var(--ac2)">Schutz an</b>
      </div>
      <div style="font-size:15px;line-height:1.4;margin-top:7px">Start und Ziel werden in geteilten Bildern ausgeblendet.</div>
      <div style="margin-top:12px;font-size:15px;font-weight:600;color:var(--ac2)">Schutzzone prüfen →</div>
    </div>
    <div style="margin-top:19px;display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 25px var(--font-head)">Aufzeichnung</b>
      <span style="font-size:14px;color:var(--sub)">Lauf · Rad · Gehen</span>
    </div>
    <div style="display:flex;justify-content:space-between;border-top:var(--hair) solid var(--line);padding:12px 0;margin-top:6px">
      <span>Wochenziel</span><b style="color:var(--ac)">30 km</b>
    </div>
    <div style="display:flex;justify-content:space-between;border-top:var(--hair) solid var(--line);padding:12px 0">
      <span>Auto-Pause</span><b style="color:var(--ac)">Ein</b>
    </div>
    <div style="display:flex;justify-content:space-between;border-top:var(--hair) solid var(--line);padding:12px 0">
      <span>Einheiten</span><b style="color:var(--ac)">Kilometer</b>
    </div>
    <div style="display:flex;justify-content:space-between;border-top:var(--hair) solid var(--line);padding:12px 0">
      <span>Sprache</span><b style="color:var(--ac)">Wie das iPhone</b>
    </div>
    <div style="display:flex;justify-content:space-between;border-top:var(--rule) solid var(--ink);padding:13px 0;font-weight:600">
      <span>Apple Health</span><span style="color:var(--ac)">Verbunden →</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;border-top:var(--hair) solid var(--line);padding:12px 0">
      <b>Daten &amp; Export</b><b style="color:var(--ac)">Öffnen →</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;border-top:var(--hair) solid var(--line);padding:12px 0">
      <span>Hausrunde Plus</span><b style="color:var(--ac)">Ansehen</b>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:54px;padding:5px 0 30px;background:var(--card);border-top:var(--hair) solid var(--line);display:grid;grid-template-columns:1fr 1fr 84px 1fr 1fr;align-items:center;text-align:center;font-size:15px">
    <span>Heute</span><span>Runden</span><b style="background:var(--ac);color:var(--onac);padding:13px 0;border-radius:var(--radius)">Start</b><span>Verlauf</span><b style="color:var(--ac)">Ich</b>
  </nav>
</div>
```

### 6-b Einstellbuch: Eine sachlich nummerierte Bedienseite mit direkt sichtbaren Einstellungen, Datenzugriff und zurückhaltender Preisangabe ersetzt das soziale Profil und seine Leistungsstatistik.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 37px var(--font-head)">Einstellungen</b>
      <span style="font-size:15px;color:var(--sub)">Ich</span>
    </div>
    <div style="margin-top:16px;padding:13px 0;border-top:var(--rule) solid var(--ink);border-bottom:var(--hair) solid var(--line);display:flex;align-items:center;justify-content:space-between">
      <div>
        <b style="font-size:17px">Privates Tagebuch</b>
        <div style="font-size:14px;color:var(--sub);margin-top:4px">Seit März 2026 · ohne Konto</div>
      </div>
      <b style="font:700 37px var(--font-num);color:var(--ac)">142 <span style="font-size:18px">Einheiten</span></b>
    </div>
    <div style="display:grid;grid-template-columns:35px 1fr;gap:10px;margin-top:18px">
      <b style="font:700 25px var(--font-num);color:var(--ac)">01</b>
      <div>
        <b style="font:700 25px var(--font-head)">Training</b>
        <div style="display:flex;justify-content:space-between;padding:12px 0;align-items:center">
          <span>Wochenziel</span><b style="color:var(--ac)">30 km →</b>
        </div>
        <div style="display:flex;justify-content:space-between;padding:11px 0;border-top:var(--hair) solid var(--line);align-items:center">
          <span>Auto-Pause</span><b style="color:var(--ac)">Ein →</b>
        </div>
        <div style="display:flex;justify-content:space-between;align-items:center;padding-top:10px;border-top:var(--hair) solid var(--line)">
          <span>Entfernungen</span>
          <div style="display:flex;border:var(--rule) solid var(--ac);border-radius:var(--radius);font-weight:600">
            <span style="padding:7px 15px;background:var(--ac);color:var(--onac)">km</span>
            <span style="padding:7px 15px;color:var(--ac)">mi</span>
          </div>
        </div>
        <div style="display:flex;justify-content:space-between;align-items:center;margin-top:15px">
          <span>Sprache</span><b style="color:var(--ac)">Wie das iPhone →</b>
        </div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:35px 1fr;gap:10px;margin-top:19px;padding-top:13px;border-top:var(--rule) solid var(--ink)">
      <b style="font:700 25px var(--font-num);color:var(--ac)">02</b>
      <div>
        <b style="font:700 25px var(--font-head)">Daten &amp; Privatsphäre</b>
        <div style="display:flex;justify-content:space-between;margin-top:12px">
          <span>Bild-Schutzzone</span><b style="color:var(--ok)">Aktiv →</b>
        </div>
        <div style="display:flex;justify-content:space-between;margin-top:13px">
          <span>Apple Health</span><b style="color:var(--ac)">Zugriffe →</b>
        </div>
        <div style="display:flex;justify-content:space-between;margin-top:13px">
          <span>Training exportieren</span><b style="color:var(--ac)">GPX →</b>
        </div>
        <div style="font-size:14px;color:var(--sub);line-height:1.4;margin-top:10px">Dein Tagebuch bleibt auch ohne Plus vollständig.</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:35px 1fr;gap:10px;margin-top:16px;border-top:var(--rule) solid var(--ink);padding-top:12px">
      <b style="font:700 25px var(--font-num);color:var(--ac)">03</b>
      <div>
        <div style="display:flex;justify-content:space-between;align-items:baseline">
          <b style="font:700 25px var(--font-head)">Hausrunde Plus</b>
          <b style="font-size:15px;color:var(--ac)">Ansehen →</b>
        </div>
        <div style="font-size:15px;margin-top:5px">3,99 € monatlich oder 24,99 € jährlich.</div>
        <div style="font-size:14px;color:var(--sub);margin-top:4px">Bilanzen und Trainingspläne.</div>
      </div>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:54px;padding:5px 0 30px;background:var(--card);border-top:var(--hair) solid var(--line);display:grid;grid-template-columns:1fr 1fr 84px 1fr 1fr;align-items:center;text-align:center;font-size:15px">
    <span>Heute</span><span>Runden</span><b style="background:var(--ac);color:var(--onac);padding:13px 0;border-radius:var(--radius)">Start</b><span>Verlauf</span><b style="color:var(--ac)">Ich</b>
  </nav>
</div>
```

**Für die Umsetzung:** Die Preisangaben in 6-b sind ausdrücklich die Annahmen des Auftrags, keine geprüften aktuellen Storepreise. In der App werden die tatsächlich verfügbaren lokalisierten Preise eingesetzt. Die Ansicht ist ein Einstieg ins Angebot, keine vollständige Kaufseite.

## 3. Empfehlung je Bildschirm nach A–F

### Bewertungsgrundlage

Der Auftrag nennt die Gewichtungen, aber **keine Definitionen für A–F**. Eine angeblich verbindliche Interpretation wäre erfunden. Ich verwende deshalb folgende ausdrücklich eigene Arbeitsdefinitionen.

| Kriterium | Gewicht | Was ich bewerte |
|---|---:|---|
| A – Produktnutzen | 25 % | Erfüllt die Ansicht ihre Hauptaufgabe? Macht sie Hausrunde als eigenes Produkt wertvoll? |
| B – Lesbarkeit | 20 % | Informationshierarchie, Blickerfassung, Sonne, Bewegung, Kontrastkonzept. |
| C – Bedienung | 15 % | Erreichbarkeit, Eindeutigkeit, Fehlbedienungsrisiko, benötigte Schritte. |
| D – Robustheit | 10 % | Lange Texte, acht Sprachen, unterschiedliche Datenmengen und Zustände. |
| E – Eigenständigkeit | 20 % | Abstand zum gelieferten Marktführer, Wiedererkennbarkeit, Vermeidung generischer KI-Muster. |
| F – Umsetzbarkeit | 10 % | Technische Komplexität, Pflegeaufwand und realistisches Einführungsrisiko. |

**Bewertung: Schätzung, keine Messung.** Skala 1–5 je Kriterium. 5 bedeutet hervorragend, 4 gut, 3 brauchbar mit deutlichem Nachbesserungsbedarf. Gesamtwert = Summe der gewichteten Einzelnoten, umgerechnet auf 100 Punkte.

### 3.1 Bewertungsmatrix

| Bildschirm | Variante | A 25 % | B 20 % | C 15 % | D 10 % | E 20 % | F 10 % | Gesamt |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Heute | **1-a Wochenblatt** | 5 | 5 | 5 | 4 | 5 | 4 | **96** |
| | 1-b Streckenpult | 5 | 4 | 4 | 3 | 5 | 4 | 87 |
| Aufzeichnen | **2-a Zeitduell** | 5 | 5 | 5 | 4 | 5 | 4 | **96** |
| | 2-b Kilometerkante | 4 | 4 | 4 | 3 | 5 | 3 | 80 |
| Auswertung | **3-a Sekundenbilanz** | 5 | 4 | 4 | 3 | 5 | 4 | **87** |
| | 3-b Laufprotokoll | 4 | 4 | 4 | 3 | 4 | 4 | 78 |
| Runden | **4-a Streckenregister** | 5 | 4 | 5 | 4 | 4 | 5 | **90** |
| | 4-b Persönliche Zeitentafel | 4 | 4 | 3 | 3 | 5 | 4 | 79 |
| Verlauf | 5-a Kalenderbuch | 4 | 4 | 4 | 4 | 5 | 4 | 84 |
| | **5-b Kilometerjournal** | 5 | 5 | 5 | 4 | 4 | 5 | **94** |
| Ich | **6-a Mein Archiv** | 5 | 4 | 5 | 4 | 5 | 5 | **94** |
| | 6-b Einstellbuch | 4 | 4 | 4 | 3 | 4 | 5 | 80 |

### 3.2 Begründung und verbindliche Auswahl meinerseits

| Bildschirm | Wahl | Begründung nach A–F |
|---|---|---|
| **1. Heute** | **a** | **A:** Beide Markenzeichen sofort sichtbar. **B:** Die Woche wird in natürlicher Leserichtung verstanden. **C:** Alle Sportarten direkt startbar. **D:** Die horizontale Tagesachse funktioniert grundsätzlich in acht Sprachen, benötigt aber lokalisierte Kurzformen. **E:** Persönliche Tafel statt fremder Aktivitäten. **F:** Einfacher als die senkrechte Mischdarstellung von b. |
| **2. Aufzeichnen** | **a** | **A:** Der eigentliche Kauf- und Wechselgrund steht im Mittelpunkt: die eigene Runde. **B:** Größter Einzelwert ist der Abstand, nicht irgendeine Laufzeit. **C:** Breite, eindeutig beschriftete Pause. **D:** Einheiten und Beschriftungen können getrennt umbrechen. **E:** Die Abstandsskala ist eine eigene visuelle Sprache. **F:** Kein komplizierter seitlicher Kilometermaßstab. |
| **3. Auswertung** | **a** | **A:** Beantwortet nicht nur „Wie schnell war ich?“, sondern auch „Wo habe ich Zeit verloren?“. **B:** Ergebnis vor Detailwerten. **C:** Kein zusätzlicher Speicherzwang. **D:** Die dichteste Gewinneransicht; benötigt in der echten App Scrollen und flexible Abschnittshöhen. **E:** Persönliche Differenzkurve statt Kartenkopf. **F:** Die benötigten Vergleichsdaten fallen prinzipiell bereits beim Live-Vergleich an. |
| **4. Runden** | **a** | **A:** Der Nutzer kann zwischen allen Strecken wählen. **B:** Silhouetten und Namen erlauben schnelle Zuordnung. **C:** Keine vorausgewählte Strecke, die erst gewechselt werden muss. **D:** Zweizeilige Streckennamen lassen sich vorsehen. **E:** Register statt öffentlicher Segmentkarte. **F:** Eine sortierte Liste ist verlässlicher als eine kombinierte Auswahl- und Analyseansicht. |
| **5. Verlauf** | **b** | **A:** Sichtbar ist das tatsächliche Tagebuch, nicht zunächst sein Kalender. **B:** Sechs Einheiten ohne Kartenballast. **C:** Jede Einheit unmittelbar erreichbar. **D:** Mehrere Einheiten am selben Tag sind problemlos möglich. **E:** Die Wochenbuchführung hat eine eigene Struktur, wenngleich weniger ungewöhnlich als a. **F:** Sehr gut als native, lange Liste umsetzbar. |
| **6. Ich** | **a** | **A:** Der Datenbesitz wird zum zentralen Vertrauensbeweis. **B:** 142 Einheiten sind relevanter als ein Avatar. **C:** Schutzzone und Datenzugriff sind auffindbar. **D:** Die einzelnen Einstellungszeilen lassen sich dynamisch vergrößern. **E:** Gegenentwurf zum sozialen Leistungsprofil. **F:** Fast vollständig mit üblichen nativen Bausteinen umsetzbar. |

### 3.3 Prüfung der Eigenständigkeit gegenüber den gelieferten Bildern

Die sechs Aufbau-Punkte des Auftrags lassen sich direkt vergleichen:

- **H:** Hauptelement
- **A:** Anordnung
- **D:** Diagrammart beziehungsweise zentrale Datendarstellung
- **K:** Lage und Form der Hauptknöpfe
- **G:** Gruppierung
- **T:** Bildschirm-Aufteilung

**Meine visuelle Entwurfseinschätzung:** ✓ = deutlich anders; – = ähnlich, nicht vorhanden oder nicht sinnvoll als Unterschied anrechenbar. Keine unabhängige Blindprüfung.

| Variante | H | A | D | K | G | T | Anders | Entscheidender Unterschied |
|---|:---:|:---:|:---:|:---:|:---:|:---:|---:|---|
| 1-a | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6/6 | Wochenband, Bestzeitentafel, Direktstart |
| 1-b | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6/6 | Dunkle Streckentafel, senkrechtes Band |
| 2-a | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6/6 | Abstand dominiert, breite Bedienleiste |
| 2-b | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6/6 | Streckenachse mit seitlichen Werten |
| 3-a | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6/6 | Ergebnis und Differenzkurve vor Karte |
| 3-b | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6/6 | Zweispaltiges Laufprotokoll |
| 4-a | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6/6 | Persönliches Register ohne Suchkarte |
| 4-b | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6/6 | Einzelstrecke und eigene Zeitenhistorie |
| 5-a | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6/6 | Monatskalender statt Diagramm und Feed |
| 5-b | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5/6 | Wochenjournal mit Datumsrand |
| 6-a | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5/6 | Datenarchiv und Schutzfläche |
| 6-b | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5/6 | Nummeriertes Einstellbuch |

Die zusätzlich verlangten sechs **sichtbaren** Vergleichskriterien sind im Auftrag nicht einzeln definiert. Für eine eigene Vorprüfung würde ich Farbwelt, Schriftbild, Formensprache, Bild-/Diagrammsprache, Bedienelemente und redaktionellen Ton verwenden. Die Entwürfe sind auf mindestens vier Unterschiede ausgelegt. Ich würde die endgültige Erfüllung aber erst anhand tatsächlich gerenderter Ansichten und einer unabhängigen Gegenprüfung bestätigen.

**Wichtig:** Diese interne 3-von-6- beziehungsweise 4-von-6-Regel ist kein nachgewiesener Prüfmaßstab von Apple und keine Garantie für eine Freigabe. Aus dem Gedächtnis: Apples Richtlinien 4.1 und 4.3 betreffen unter anderem Nachahmungen beziehungsweise Spam und mangelnde Differenzierung. Eine aktuelle Prüfung des Wortlauts habe ich hier nicht vorgenommen. Der eigenständige Produktnutzen ist wichtiger als eine bloße Zahl abweichender Gestaltungsmerkmale.

### 3.4 Was ich vor der Freigabe der Gewinner noch ändern würde

| Priorität | Problem | Konkrete Entscheidung |
|---|---|---|
| **P0** | Live-Vergleich ohne belastbare Zuordnung | Erst nach ausreichend sicherer Streckenerkennung den Rückstand anzeigen. Vorher „Strecke wird erkannt“. Bei Unsicherheit keinen erfundenen Sekundenwert fortschreiben. |
| **P0** | Falsche Sportart beim Mittelknopf | Letzte Sportart am Mittelknopf sichtbar machen, beispielsweise „Start“ mit „Lauf“ darunter. Die drei Direktstarts auf Heute bleiben erhalten. |
| **P0** | Wochenband ist ohne Erklärung nicht selbstverständlich | Beim ersten Auftreten beschriften: „Dicker = mehr Kilometer“. Die Zielmarke ausdrücklich als kumuliertes Wochenziel von der Tagesdicke unterscheiden. |
| **P0** | Lauf- und Radkilometer sind kein gleichwertiges Belastungsmaß | Gemischtes Kilometerziel nur als bewusste Nutzerwahl. Alternativ getrennte Ziele je Sportart. Nicht suggerieren, dass 30 km Rad dieselbe Trainingsleistung wie 30 km Lauf sind. |
| **P0** | Zu absolute Datenschutzzusage | „Dein Tagebuch liegt auf deinem iPhone“ statt pauschal „Nichts verlässt das Handy“. Kartenabrufe, ausdrücklich erlaubte Health-Zugriffe, Exporte und spätere iCloud-Funktionen getrennt erklären. |
| **P0** | Acht Sprachen und größere Systemschrift | Keine festen Zeilenhöhen für Inhalte. Französische, polnische und deutsche Langtexte sowie vergrößerte Schrift auf kleinen iPhones prüfen. Die statischen 390-px-Entwürfe sind kein Nachweis dafür. |
| **P1** | Auswertung 3-a ist bereits dicht | Nach Ergebnis und Differenzkurve vertikal scrollen lassen. Keine Verkleinerung der Zahlen, nur um sämtliche Pflichtfunktionen in den ersten Bildschirm zu pressen. |
| **P1** | Das Journal allein zeigt Trainingsrhythmen schlechter | 5-a als optional umschaltbare Kalenderansicht behalten, nicht als zusätzlichen Hauptmenüpunkt. |
| **P1** | 4-b ist für die Übersicht zu spezialisiert | Als Folgeseite von 4-a verwenden. Dadurch bleibt der stärkste Teil von b erhalten, ohne die Übersicht zu verschlechtern. |
| **P1** | Plus-Angebot könnte den Wechselgrund zerstören | Aufzeichnen, vollständiger Verlauf, Hausrunden-Erkennung, eigene Bestzeit und grundlegender Live-Vergleich gratis. Plus über vertiefte Langzeitauswertungen und Pläne verkaufen. Keine rückwirkende Datensperre. |
| **P1** | Abo-Preis ist bislang eine Behauptung | 3,99 €/Monat und 24,99 €/Jahr als zu testende Hypothese behandeln. Aus dem Entwurf lässt sich weder Zahlungsbere
