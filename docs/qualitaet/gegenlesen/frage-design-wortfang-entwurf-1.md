# Gegenlesen: frage-design-wortfang-entwurf-1

Stand: 2026-12-15 01:13 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-wortfang-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-wortfang-soll.md docs/qualitaet/gegenlesen/eingabe/design-wortfang/m-1-heute.jpg docs/qualitaet/gegenlesen/eingabe/design-wortfang/m-2-runde.jpg docs/qualitaet/gegenlesen/eingabe/design-wortfang/m-3-fangen.jpg docs/qualitaet/gegenlesen/eingabe/design-wortfang/m-4-szenen.jpg docs/qualitaet/gegenlesen/eingabe/design-wortfang/m-5-woerter.jpg docs/qualitaet/gegenlesen/eingabe/design-wortfang/m-6-ich.jpg docs/qualitaet/gegenlesen/eingabe/design-wortfang/m-7-bezahl.jpg · geschätzte Kosten: 1.08 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Eigener Grundstil

**Name: Fundblatt**

**Inspiration:** Ein italienischer Stadtführer trifft auf das private Vokabelheft eines Reisenden – mit nummerierten Fundstücken, präzisen Drucklinien und handverlesenen Alltagsillustrationen.

**Schriftpaar (Google Fonts):**

- **Literata**, 500–700: Überschriften, italienische Wörter, Ortsnamen und große Kennzahlen.
- **Source Sans 3**, 400–700: Bedienung, Erklärungen, Preise und technische Angaben.

Beide Schriftfamilien sind mir aus dem Gedächtnis als Google Fonts bekannt. Die tatsächlichen Schriftdateien und alle benötigten Sprachzeichen sind vor der Integration zu prüfen.

```css
:root {
  --bg:        #F5F5FC;
  --card:      #FFFFFF;
  --ink:       #1D1934;
  --sub:       #5D5972;
  --line:      #CDCBDF;
  --hair:      1px;
  --ac:        #4D36BC;
  --onac:      #FFFFFF;
  --ac2:       #FFE36B;
  --warn:      #A62548;
  --ok:        #145E72;
  --tint:      #E7E2FF;
  --radius:    5px;
  --rule:      2px;
  --font:      "Source Sans 3", sans-serif;
  --font-head: "Literata", serif;
  --font-num:  "Source Sans 3", sans-serif;
}
```

### Gestalterische Handschrift

| Element | Festlegung | Zweck |
|---|---|---|
| Fundmarke | Leicht gedrehter gelber Papierstreifen mit Orts- und Fundnummer, etwa `BO / 02` | Wiedererkennung; verbindet Foto, Szene und Wiederholung |
| Fangrahmen | Vier offene violette Sucherecken um ein Fundstück | Eigene Bildsprache, unmittelbar aus der Kameraidee abgeleitet |
| Wortdruck | Große Serifenschrift für einzelne Lernwörter, nüchterne Sans für ihre Erklärung | Das Lernmaterial steht über der Bedienoberfläche |
| Lernkartei | Unterschiedlich hohe, beschriftete Karteifächer | Zeigt tatsächlich den Wiederholungsplan statt abstrakter Erfahrungspunkte |
| Navigation | Durchgehende Papierleiste mit beschriftetem, rechteckigem Kamerakopf | Auch ohne Kenntnis der Symbole verständlich |
| Farben | Violett = Handlung, Gelb = Fundstück, Petrol = bestätigt, Beerenrot = prüfen | Bedeutung statt Dekoration |

**Sicher aus der Vorlage:** Die sieben Vergleichsbilder erlauben einen konkreten strukturellen Vergleich. Sie belegen nicht, dass die gesamte aktuelle Duolingo-App genauso aussieht.

**Entwurfsannahmen:** Die zusätzlichen Szenen, Verteilungen und Beispieldaten unten sind fiktive UI-Inhalte, keine erhobenen Kennzahlen. Die SVG-Zeichnungen sind eigens angelegte Platzhalter für die späteren persönlichen Fotos. Sie sind Bestandteil des HTML, keine externen Bilder.

**Widerspruch zum Soll:** Der kamerabasierte persönliche Wortschatz ist das stärkste Produktargument. Ihn hinter einer gewöhnlichen Lernübersicht zu verstecken wäre ein Fehler. Umgekehrt darf die Kamera den täglichen Wiedereinstieg nicht verdrängen. Deshalb stehen auf dem Start immer beide Handlungen unmittelbar zur Verfügung.

Die folgenden Blöcke benötigen lediglich die oben definierten Variablen und die bereitgestellten Schriftarten. Sie sind statische Entwürfe, keine ausgeführten oder auf einem iPhone vermessenen Implementierungen.

## 2. Vierzehn statische Bildschirmvarianten

### 1-a Heute – Das Fundblatt: Ein persönliches Fundstück eröffnet die Seite, darunter stehen eine direkte Tagesrunde und das Reiseziel statt eines gestuften Lernpfads.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:700 24px var(--font-head)">Wortfang</b>
      <span style="font-size:15px;color:var(--ac);font-weight:700">18 Tage Serie</span>
    </div>
    <div style="display:flex;justify-content:space-between;margin:20px 0 9px;color:var(--sub);font-size:13px;letter-spacing:1px">
      <b>HEUTE · ITALIENISCH</b><span>DI, 15. DEZ.</span>
    </div>
    <div style="height:192px;background:var(--tint);position:relative">
      <svg viewBox="0 0 346 192" width="346" height="192" style="display:block">
        <path d="M18 40V17H41M305 17H328V40M18 152V175H41M305 175H328V152" style="fill:none;stroke:var(--ac);stroke-width:var(--rule)"/>
        <ellipse cx="220" cy="139" rx="87" ry="23" style="fill:var(--card);stroke:var(--ink);stroke-width:var(--rule)"/>
        <path d="M252 66Q302 52 286 91Q278 110 250 105" style="fill:var(--card);stroke:var(--ink);stroke-width:var(--rule)"/>
        <path d="M160 61L171 116Q174 137 210 137Q249 137 252 116L264 61Z" style="fill:var(--card);stroke:var(--ink);stroke-width:var(--rule)"/>
        <ellipse cx="212" cy="61" rx="52" ry="15" style="fill:var(--ink)"/>
        <ellipse cx="212" cy="60" rx="41" ry="10" style="fill:var(--ac)"/>
        <path d="M200 38Q189 28 200 18M222 38Q211 28 222 18" style="stroke:var(--ac);stroke-width:var(--rule);fill:none"/>
        <path d="M48 133Q72 69 128 82Q159 85 184 128L158 147Q134 109 105 119Q82 125 76 151Z" style="fill:var(--ac2);stroke:var(--ink);stroke-width:var(--rule)"/>
        <path d="M76 96L91 126M101 83L106 118M132 84L123 119M157 99L139 125" style="fill:none;stroke:var(--ink);stroke-width:var(--rule)"/>
      </svg>
      <b style="position:absolute;top:27px;left:29px;transform:rotate(-5deg);background:var(--ac2);padding:5px 10px;font-size:13px;letter-spacing:2px">BO / 02</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:10px 0">
      <b style="font:600 18px var(--font-head)">Bar Centrale, Bologna</b>
      <span style="color:var(--ac);font-size:15px">Szene öffnen ›</span>
    </div>
    <div style="margin-top:21px;font:700 35px/1.2 var(--font-head)">Deine Tagesrunde</div>
    <div style="font-size:18px;margin-top:8px">12 Aufgaben · etwa 4 Minuten</div>
    <div style="display:flex;align-items:center;gap:19px;margin-top:18px">
      <div style="background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:16px 22px;font-size:19px;font-weight:700;flex:1">Runde starten →</div>
      <div style="min-width:83px"><b style="font:700 29px var(--font-num)">31</b><div style="font-size:15px;color:var(--sub)">Wörter fällig</div></div>
    </div>
    <div style="margin-top:13px;font-size:15px;color:var(--sub)">Eine Runde reicht für deine Serie.</div>
    <div style="margin-top:25px;border-top:var(--rule) solid var(--ink);padding-top:15px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <b style="font-size:13px;letter-spacing:1.5px">DEINE REISE</b>
        <span style="color:var(--sub);font-size:15px">12.04.2027</span>
      </div>
      <div style="font:600 23px var(--font-head);margin-top:5px">Bologna</div>
      <div style="font-size:16px;margin-top:5px">Heute zuerst: im Café bestellen.</div>
    </div>
    <div style="margin-top:19px;color:var(--ok);font-size:15px">Freier Tag für diese Woche noch verfügbar.</div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:1fr 1fr 1.28fr 1fr .72fr;align-items:center;text-align:center;background:var(--card);border-top:var(--hair) solid var(--line);padding:8px 8px 29px;font-size:15px">
    <b style="color:var(--ac);border-bottom:var(--rule) solid var(--ac);line-height:44px">Heute</b>
    <span>Szenen</span>
    <b style="background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:5px 0">
      <svg width="25" height="21" viewBox="0 0 26 21" style="display:block;margin:auto;fill:none;stroke:var(--onac);stroke-width:var(--rule)"><path d="M2 6H7L9 3H17L19 6H24V19H2Z"/><circle cx="13" cy="12" r="4"/></svg>Fangen
    </b>
    <span>Wörter</span><span>Ich</span>
  </nav>
</div>
```

### 1-b Heute – Die Tagesausgabe: Eine große Fälligkeitszahl mit Herkunftsverteilung und ein kleiner persönlicher Fotoausschnitt ersetzen den vertikalen Stationsweg.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 36px var(--font-head)">Heute</b>
      <span style="font-size:15px;color:var(--sub)">Italienisch · 15. Dez.</span>
    </div>
    <div style="margin-top:17px;border-top:var(--rule) solid var(--ink);padding-top:14px;display:flex;align-items:center;gap:16px">
      <b style="font:700 80px/.98 var(--font-head);color:var(--ac)">31</b>
      <div style="font-size:22px;line-height:1.2">Wörter sind<br><b>heute fällig.</b></div>
    </div>
    <div style="display:flex;height:15px;margin-top:21px;gap:3px">
      <div style="flex:12;background:var(--ac)"></div>
      <div style="flex:11;background:var(--ink)"></div>
      <div style="flex:8;background:var(--ac2)"></div>
    </div>
    <div style="display:flex;justify-content:space-between;font-size:15px;margin-top:9px">
      <span><b>12</b> Küche</span><span><b>11</b> Café</span><span><b>8</b> unterwegs</span>
    </div>
    <div style="background:var(--ac);color:var(--onac);padding:17px 18px;margin-top:24px;border-radius:var(--radius);display:flex;justify-content:space-between;align-items:center">
      <div><b style="font-size:21px">Runde starten</b><div style="font-size:15px;margin-top:3px">12 Aufgaben · etwa 4 Minuten</div></div>
      <b style="font-size:29px">→</b>
    </div>
    <div style="font-size:15px;color:var(--sub);margin:11px 0 24px">Was heute übrig bleibt, kannst du später üben.</div>
    <div style="display:flex;justify-content:space-between;border-top:var(--hair) solid var(--line);padding-top:16px">
      <b style="font-size:14px;letter-spacing:1px">AUS DEINEM ALLTAG</b><span style="color:var(--ac);font-size:15px">Alle Szenen ›</span>
    </div>
    <div style="display:flex;gap:17px;align-items:center;margin-top:15px">
      <div style="position:relative;flex:0 0 136px;height:141px;background:var(--tint)">
        <svg width="136" height="141" viewBox="0 0 136 141">
          <path d="M12 30V12H30M106 12H124V30M12 111V129H30M106 129H124V111" style="fill:none;stroke:var(--ac);stroke-width:var(--rule)"/>
          <path d="M85 43Q119 37 112 60Q108 76 87 74" style="fill:var(--card);stroke:var(--ink);stroke-width:var(--rule)"/>
          <path d="M31 42L39 88Q59 105 83 88L94 42Z" style="fill:var(--card);stroke:var(--ink);stroke-width:var(--rule)"/>
          <ellipse cx="62" cy="42" rx="32" ry="9" style="fill:var(--ink)"/>
          <path d="M23 107H111" style="stroke:var(--ink);stroke-width:var(--rule)"/>
        </svg>
        <b style="position:absolute;left:19px;bottom:10px;padding:4px 8px;background:var(--ac2);transform:rotate(-5deg);font-size:12px;letter-spacing:1px">KÜ / 01</b>
      </div>
      <div>
        <div style="font-size:14px;color:var(--sub)">Meine Küche</div>
        <div style="font:600 23px var(--font-head);margin-top:6px">la tazza</div>
        <div style="font-size:17px;margin-top:3px">die Tasse</div>
        <div style="font-size:15px;color:var(--ac);margin-top:13px;font-weight:700">Anhören ›</div>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;border-top:var(--rule) solid var(--ink);padding-top:14px;margin-top:25px">
      <b style="font-size:18px">18 Tage Serie</b>
      <span style="font-size:15px;color:var(--ok)">1 freier Tag übrig</span>
    </div>
    <div style="margin-top:15px;font-size:16px">Reiseziel: Bologna · 12. April 2027</div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:1fr 1fr 1.28fr 1fr .72fr;align-items:center;text-align:center;background:var(--card);border-top:var(--hair) solid var(--line);padding:8px 8px 29px;font-size:15px">
    <b style="color:var(--ac);border-bottom:var(--rule) solid var(--ac);line-height:44px">Heute</b>
    <span>Szenen</span>
    <b style="background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:5px 0"><svg width="25" height="21" viewBox="0 0 26 21" style="display:block;margin:auto;fill:none;stroke:var(--onac);stroke-width:var(--rule)"><path d="M2 6H7L9 3H17L19 6H24V19H2Z"/><circle cx="13" cy="12" r="4"/></svg>Fangen</b>
    <span>Wörter</span><span>Ich</span>
  </nav>
</div>
```

### 2-a Tagesrunde – Das Hörblatt: Eine große Hörfläche, nummerierte Antwortzeilen und ein seitlicher Prüfknopf ersetzen Fortschrittsbalken, Satzblase und Wortkacheln.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 23px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <span style="color:var(--ac);font-size:17px;font-weight:600">Pause</span>
      <span style="font-size:15px;color:var(--sub)">Meine Küche</span>
      <b style="font:700 19px var(--font-num)">04 / 12</b>
    </div>
    <div style="margin-top:34px;font-size:13px;letter-spacing:2px;color:var(--sub);font-weight:700">ITALIENISCH HÖREN</div>
    <div style="margin-top:8px;font:600 31px/1.25 var(--font-head)">Was hörst du?</div>
  </div>
  <div style="margin-top:22px;background:var(--ac);color:var(--onac);padding:23px 23px 20px">
    <svg width="344" height="98" viewBox="0 0 344 98">
      <path d="M7 43V55M18 34V64M29 24V74M40 37V61M51 20V78M62 11V87M73 28V70M84 41V57M95 35V63M106 40V58M117 20V78M128 29V69M139 15V83M150 8V90M161 26V72M172 14V84M183 33V65M194 38V60M205 44V54M216 27V71M227 20V78M238 31V67M249 12V86M260 21V77M271 32V66M282 38V60M293 30V68M304 37V61M315 41V57M326 35V63M337 43V55" style="fill:none;stroke:var(--onac);stroke-width:var(--rule)"/>
    </svg>
    <div style="border-top:var(--hair) solid var(--onac);display:flex;justify-content:space-between;align-items:center;padding-top:15px">
      <b style="font-size:19px;display:flex;align-items:center;gap:10px">
        <svg width="17" height="19" viewBox="0 0 17 19"><path d="M2 1L16 9.5L2 18Z" style="fill:var(--onac)"/></svg>Noch einmal
      </b>
      <span style="font-size:17px">Langsam hören</span>
    </div>
  </div>
  <div style="padding:23px">
    <div style="font-size:16px;color:var(--sub);margin-bottom:12px">Wähle die deutsche Bedeutung.</div>
    <div style="border-top:var(--hair) solid var(--line);border-bottom:var(--hair) solid var(--line);padding:18px 12px;display:flex;align-items:center;gap:20px">
      <b style="font-size:15px;color:var(--sub)">A</b><span style="font-size:22px">die Pfanne</span>
    </div>
    <div style="background:var(--tint);border-left:var(--rule) solid var(--ac);padding:18px 12px;display:flex;align-items:center;gap:20px;color:var(--ac)">
      <b style="font-size:15px">B</b><b style="font-size:22px;flex:1">der Löffel</b>
      <svg width="23" height="18" viewBox="0 0 23 18"><path d="M2 9L9 16L21 2" style="fill:none;stroke:var(--ac);stroke-width:var(--rule)"/></svg>
    </div>
    <div style="border-bottom:var(--hair) solid var(--line);padding:18px 12px;display:flex;align-items:center;gap:20px">
      <b style="font-size:15px;color:var(--sub)">C</b><span style="font-size:22px">die Tasse</span>
    </div>
    <div style="margin-top:32px;display:flex;align-items:center;justify-content:space-between">
      <span style="font-size:17px;color:var(--sub)">Weiß ich nicht</span>
      <b style="background:var(--ac);color:var(--onac);padding:16px 27px;border-radius:var(--radius);font-size:19px">Prüfen →</b>
    </div>
    <div style="margin-top:22px;font-size:15px;color:var(--sub)">Du kannst das Wort beliebig oft anhören.</div>
  </div>
</div>
```

### 2-b Tagesrunde – Der Bildfund: Das eigene Motiv bildet die Aufgabe, während drei direkt antippbare Wortzeilen ohne nachgelagerten Prüfknopf die Antwort erfassen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 22px 0">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <span style="font-size:17px;color:var(--ac);font-weight:600">Pause</span>
      <b style="font-size:15px;letter-spacing:1px">BILD → WORT</b>
      <b style="font:700 19px var(--font-num)">04 / 12</b>
    </div>
    <div style="font:600 30px/1.27 var(--font-head);margin-top:29px">Wie heißt das<br>auf Italienisch?</div>
    <div style="height:249px;position:relative;background:var(--tint);margin-top:19px">
      <svg width="346" height="249" viewBox="0 0 346 249">
        <path d="M18 48V18H48M298 18H328V48M18 201V231H48M298 231H328V201" style="fill:none;stroke:var(--ac);stroke-width:var(--rule)"/>
        <path d="M31 201H314M31 211H314" style="fill:none;stroke:var(--line);stroke-width:var(--hair)"/>
        <g transform="rotate(34 173 124)">
          <path d="M173 26C144 26 136 78 159 96Q168 101 167 115L163 207Q164 222 173 222Q182 222 183 207L179 115Q178 101 187 96C210 78 202 26 173 26Z" style="fill:var(--card);stroke:var(--ink);stroke-width:var(--rule)"/>
          <path d="M173 39Q154 48 159 71Q161 82 172 87M173 114V207" style="fill:none;stroke:var(--ac);stroke-width:var(--rule)"/>
        </g>
      </svg>
      <b style="position:absolute;left:28px;bottom:23px;background:var(--ac2);padding:5px 10px;transform:rotate(-4deg);font-size:13px;letter-spacing:1px">KÜ / 01</b>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:10px;font-size:15px;color:var(--sub)">
      <span>Meine Küche</span><span>Dein Foto</span>
    </div>
    <div style="margin-top:24px;border-top:var(--rule) solid var(--ink)">
      <div style="padding:13px 4px;display:flex;justify-content:space-between;align-items:center;border-bottom:var(--hair) solid var(--line)">
        <span style="font:600 22px var(--font-head)">la padella</span><span style="font-size:22px;color:var(--ac)">→</span>
      </div>
      <div style="padding:13px 4px;display:flex;justify-content:space-between;align-items:center;border-bottom:var(--hair) solid var(--line)">
        <span style="font:600 22px var(--font-head)">il cucchiaio</span><span style="font-size:22px;color:var(--ac)">→</span>
      </div>
      <div style="padding:13px 4px;display:flex;justify-content:space-between;align-items:center;border-bottom:var(--hair) solid var(--line)">
        <span style="font:600 22px var(--font-head)">il bicchiere</span><span style="font-size:22px;color:var(--ac)">→</span>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:21px">
      <b style="color:var(--ac);font-size:17px">Auflösen</b>
      <span style="font-size:15px;color:var(--sub)">Tippen prüft sofort.</span>
    </div>
  </div>
</div>
```

### 3-a Fangen – Die Sichtprüfung: Ein beschrifteter Bildausschnitt mit ausdrücklich ausgesondertem Zweifelsfall ersetzt die gleichförmige Liste vermeintlich sicherer Übersetzungen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <span style="color:var(--ac);font-size:16px">Verwerfen</span>
      <b style="font-size:13px;letter-spacing:1.5px">NEUER FUND</b>
      <span style="color:var(--ac);font-size:16px">Ändern</span>
    </div>
    <div style="font:600 29px var(--font-head);margin:17px 0 13px">Meine Küche</div>
    <div style="display:flex;align-items:center;gap:14px;background:var(--tint);padding:12px">
      <svg width="117" height="117" viewBox="0 0 117 117" style="flex:none">
        <path d="M6 23V6H23M94 6H111V23M6 94V111H23M94 111H111V94" style="fill:none;stroke:var(--ac);stroke-width:var(--rule)"/>
        <path d="M63 56L98 24Q103 20 107 25Q109 29 104 34L71 65" style="fill:var(--card);stroke:var(--ink);stroke-width:var(--rule)"/>
        <ellipse cx="47" cy="71" rx="35" ry="24" style="fill:var(--ink)"/>
        <ellipse cx="47" cy="66" rx="35" ry="24" style="fill:var(--card);stroke:var(--ink);stroke-width:var(--rule)"/>
        <ellipse cx="47" cy="66" rx="25" ry="15" style="fill:var(--tint);stroke:var(--ac);stroke-width:var(--rule)"/>
      </svg>
      <div>
        <b style="color:var(--warn);font-size:14px">1 WORT BITTE PRÜFEN</b>
        <div style="font:600 22px var(--font-head);margin-top:5px">la padella</div>
        <div style="font-size:17px">die Pfanne</div>
        <div style="font-size:15px;color:var(--sub);margin-top:3px">Mehrzahl: le padelle</div>
      </div>
    </div>
    <div style="font:500 16px/1.45 var(--font-head);margin-top:12px">La padella è sul fornello.</div>
    <div style="font-size:15px;color:var(--sub);margin-top:3px">Die Pfanne steht auf dem Herd.</div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:13px;font-size:16px;color:var(--ac)">
      <b>Anhören</b><b>Korrigieren</b>
      <b style="background:var(--ac);color:var(--onac);padding:11px 13px;border-radius:var(--radius)">Stimmt</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;border-top:var(--rule) solid var(--ink);padding-top:14px;margin-top:19px">
      <b style="color:var(--ok);font-size:15px">4 SICHER ERKANNT</b>
      <span style="color:var(--sub);font-size:14px">Zum Bearbeiten tippen</span>
    </div>
    <div style="margin-top:7px;font-size:17px">
      <div style="display:flex;justify-content:space-between;padding:9px 0;border-bottom:var(--hair) solid var(--line)"><b>la tazza</b><span>die Tasse　›</span></div>
      <div style="display:flex;justify-content:space-between;padding:9px 0;border-bottom:var(--hair) solid var(--line)"><b>il cucchiaio</b><span>der Löffel　›</span></div>
      <div style="display:flex;justify-content:space-between;padding:9px 0;border-bottom:var(--hair) solid var(--line)"><b>il bicchiere</b><span>das Glas　›</span></div>
      <div style="display:flex;justify-content:space-between;padding:9px 0;border-bottom:var(--hair) solid var(--line)"><b>la moka</b><span>die Espressokanne　›</span></div>
    </div>
    <div style="font-size:14px;color:var(--warn);margin-top:13px">Unbestätigte Wörter werden nicht mitgelernt.</div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:14px">
      <span style="font-size:16px;color:var(--ac)">Auswahl ändern</span>
      <b style="background:var(--ac);color:var(--onac);padding:15px 17px;border-radius:var(--radius);font-size:18px">4 Wörter sichern</b>
    </div>
  </div>
</div>
```

### 3-b Fangen – Die übersetzte Speisekarte: Ein zweisprachiger Belegausschnitt mit auswählbaren Fundwörtern und einer geöffneten Wortnotiz macht das Textfoto selbst zum Hauptelement.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <span style="font-size:17px;color:var(--ac)">Verwerfen</span>
      <b style="font-size:14px;letter-spacing:1px">TEXTFOTO</b>
      <span style="font-size:17px;color:var(--ac)">Ändern</span>
    </div>
    <div style="font:600 27px var(--font-head);margin-top:20px">Bar Centrale, Bologna</div>
    <div style="font-size:15px;color:var(--sub);margin-top:5px">Speisekarte · Italienisch → Deutsch</div>
    <div style="margin-top:19px;background:var(--card);padding:15px 14px;border-top:var(--rule) solid var(--ink);border-bottom:var(--rule) solid var(--ink)">
      <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:11px">
        <b style="letter-spacing:1px;font-size:14px">COLAZIONE</b>
        <b style="background:var(--ac2);transform:rotate(-4deg);padding:4px 9px;font-size:12px;letter-spacing:1px">BO / 02</b>
      </div>
      <div style="display:grid;grid-template-columns:1fr auto;gap:5px 10px;padding:10px 0;border-bottom:var(--hair) solid var(--line)">
        <b style="font:600 18px var(--font-head)">Caffè espresso</b><span>1,30 €</span>
        <span style="font-size:16px;color:var(--sub)">Espresso</span><b style="color:var(--ok);font-size:14px">Sicher</b>
      </div>
      <div style="display:grid;grid-template-columns:1fr auto;gap:5px 10px;padding:10px 0;border-bottom:var(--hair) solid var(--line)">
        <b style="font:600 18px var(--font-head)"><span style="background:var(--ac2)">Cornetto</span> semplice</b><span>1,80 €</span>
        <span style="font-size:16px;color:var(--sub)">Einfaches Hörnchen</span><b style="color:var(--ok);font-size:14px">Sicher</b>
      </div>
      <div style="display:grid;grid-template-columns:1fr auto;gap:5px 10px;padding:10px 0">
        <b style="font:600 18px var(--font-head)">Spremuta d’arancia</b><span>3,50 €</span>
        <span style="font-size:16px;color:var(--sub)">Frischer Orangensaft</span><b style="color:var(--ok);font-size:14px">Sicher</b>
      </div>
    </div>
    <div style="margin-top:19px;display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:17px">3 Wörter ausgewählt</b>
      <span style="color:var(--ac);font-size:16px">Auswahl ändern</span>
    </div>
    <div style="display:flex;gap:16px;align-items:baseline;margin-top:13px;font-size:16px">
      <span>il caffè</span>
      <b style="border-bottom:var(--rule) solid var(--ac);color:var(--ac);padding-bottom:6px">il cornetto</b>
      <span>la spremuta</span>
    </div>
    <div style="border-left:var(--rule) solid var(--ac);padding-left:13px;margin-top:17px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <b style="font:600 22px var(--font-head)">il cornetto</b>
        <b style="color:var(--ac);font-size:16px">Anhören</b>
      </div>
      <div style="font-size:16px;color:var(--sub);margin-top:4px">das Hörnchen · i cornetti</div>
      <div style="font-size:17px;margin-top:9px">Un cornetto, per favore.</div>
      <div style="display:flex;gap:22px;color:var(--ac);font-size:15px;margin-top:9px"><b>Bearbeiten</b><span>Entfernen</span></div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:21px">
      <span style="font-size:15px;color:var(--sub)">Als Szene</span>
      <b style="background:var(--ac);color:var(--onac);padding:15px 20px;border-radius:var(--radius);font-size:18px">3 Wörter merken →</b>
    </div>
  </div>
</div>
```

### 4-a Szenen – Das Fotoarchiv: Ein breites persönliches Titelmotiv, redaktionelle Archivzeilen und ein abgesetztes Startpaket ersetzen die gestapelten Kursabschnitte.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 22px 0">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <b style="font:700 35px var(--font-head)">Szenen</b>
      <span style="color:var(--ac);font-size:17px">Suchen</span>
    </div>
    <div style="display:flex;gap:24px;margin-top:15px;font-size:17px;border-bottom:var(--hair) solid var(--line)">
      <b style="padding-bottom:10px;color:var(--ac);border-bottom:var(--rule) solid var(--ac)">Meine Fotos</b>
      <span>Startpaket</span><span>Reise</span>
    </div>
    <div style="position:relative;margin-top:17px;height:161px;background:var(--tint)">
      <svg width="346" height="161" viewBox="0 0 346 161">
        <path d="M31 153V12H315V153" style="fill:var(--card);stroke:var(--ink);stroke-width:var(--rule)"/>
        <path d="M48 151V75H158V151M189 151V75H295V151" style="fill:var(--tint);stroke:var(--ink);stroke-width:var(--rule)"/>
        <path d="M31 12H315L332 63H14Z" style="fill:var(--ac2);stroke:var(--ink);stroke-width:var(--rule)"/>
        <path d="M65 12L51 63H83L94 12ZM128 12L121 63H153L157 12ZM191 12L193 63H225L220 12ZM254 12L265 63H297L283 12Z" style="fill:var(--ac)"/>
        <path d="M14 63Q34 87 54 63Q74 87 94 63Q114 87 134 63Q154 87 174 63Q194 87 214 63Q234 87 254 63Q274 87 294 63Q313 87 332 63" style="fill:var(--ac2);stroke:var(--ink);stroke-width:var(--rule)"/>
        <path d="M103 75V151M242 75V151M4 153H342M63 117H141M102 117V151M204 117H280M242 117V151" style="fill:none;stroke:var(--ink);stroke-width:var(--rule)"/>
        <path d="M83 97H113L107 112H89ZM223 97H253L247 112H229Z" style="fill:var(--card);stroke:var(--ink);stroke-width:var(--rule)"/>
      </svg>
      <b style="position:absolute;left:17px;bottom:15px;background:var(--ac2);padding:5px 10px;transform:rotate(-5deg);font-size:13px;letter-spacing:2px">BO / 02</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:12px">
      <b style="font:600 22px var(--font-head)">Bar Centrale, Bologna</b>
      <span style="font-size:22px;color:var(--ac)">›</span>
    </div>
    <div style="font-size:16px;color:var(--sub);margin-top:3px">7 Wörter · il cornetto, lo scontrino …</div>
    <div style="margin-top:21px;border-top:var(--rule) solid var(--ink)">
      <div style="padding:14px 0;display:flex;align-items:center;gap:15px;border-bottom:var(--hair) solid var(--line)">
        <b style="font-size:14px;color:var(--ac);letter-spacing:1px">KÜ / 01</b>
        <div style="flex:1"><b style="font:600 19px var(--font-head)">Meine Küche</b><div style="font-size:15px;color:var(--sub)">5 Wörter · heute</div></div>
        <span style="font-size:21px">›</span>
      </div>
      <div style="padding:14px 0;display:flex;align-items:center;gap:15px;border-bottom:var(--hair) solid var(--line)">
        <b style="font-size:14px;color:var(--ac);letter-spacing:1px">MA / 03</b>
        <div style="flex:1"><b style="font:600 19px var(--font-head)">Wochenmarkt</b><div style="font-size:15px;color:var(--sub)">6 Wörter · gestern</div></div>
        <span style="font-size:21px">›</span>
      </div>
    </div>
    <div style="margin-top:21px;background:var(--tint);padding:14px 16px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <b style="font-size:18px">12 Szenen zum Einstieg</b>
        <b style="color:var(--ac);font-size:19px">→</b>
      </div>
      <div style="font-size:15px;margin-top:5px">Café, Bahnhof, Arzt und mehr. Ohne Kamera.</div>
    </div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:1fr 1fr 1.28fr 1fr .72fr;align-items:center;text-align:center;background:var(--card);border-top:var(--hair) solid var(--line);padding:8px 8px 29px;font-size:15px">
    <span>Heute</span><b style="color:var(--ac);border-bottom:var(--rule) solid var(--ac);line-height:44px">Szenen</b>
    <b style="background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:5px 0"><svg width="25" height="21" viewBox="0 0 26 21" style="display:block;margin:auto;fill:none;stroke:var(--onac);stroke-width:var(--rule)"><path d="M2 6H7L9 3H17L19 6H24V19H2Z"/><circle cx="13" cy="12" r="4"/></svg>Fangen</b>
    <span>Wörter</span><span>Ich</span>
  </nav>
</div>
```

### 4-b Szenen – Der Anlassindex: Nach Alltagssituationen gegliederte Fundstellen mit Herkunft und Wortvorschau ersetzen eine lineare Folge freizuschaltender Lektionen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 22px 0">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <b style="font:700 35px var(--font-head)">Szenen</b>
      <span style="color:var(--ac);font-size:16px">Neu ordnen</span>
    </div>
    <div style="display:flex;align-items:center;gap:12px;margin-top:15px;padding:11px 13px;background:var(--card);border:var(--hair) solid var(--line);border-radius:var(--radius);font-size:17px;color:var(--sub)">
      <svg width="22" height="22" viewBox="0 0 22 22" style="fill:none;stroke:var(--sub);stroke-width:var(--rule)"><circle cx="9" cy="9" r="6.5"/><path d="M14 14L20 20"/></svg>Ort, Szene oder Wort suchen
    </div>
    <div style="display:flex;gap:20px;margin-top:17px;align-items:center;font-size:16px">
      <b style="background:var(--ac2);padding:4px 9px">Alle</b>
      <span>Eigene Fotos</span><span>Startpaket</span>
    </div>
    <div style="margin-top:24px;display:flex;gap:18px;border-top:var(--rule) solid var(--ink);padding-top:15px">
      <div style="flex:0 0 48px;font:600 32px var(--font-head);color:var(--ac)">01</div>
      <div style="flex:1">
        <b style="font:600 22px var(--font-head)">Essen &amp; Trinken</b>
        <div style="font-size:16px;display:flex;justify-content:space-between;margin-top:13px"><b>Bar Centrale, Bologna</b><span>›</span></div>
        <div style="color:var(--sub);font-size:15px;margin-top:4px">Eigenes Foto · 7 Wörter</div>
        <div style="font-size:16px;display:flex;justify-content:space-between;margin-top:15px"><b>Im Restaurant</b><span>›</span></div>
        <div style="color:var(--sub);font-size:15px;margin-top:4px">Startpaket · il menù, il conto …</div>
      </div>
    </div>
    <div style="margin-top:20px;display:flex;gap:18px;border-top:var(--hair) solid var(--line);padding-top:15px">
      <div style="flex:0 0 48px;font:600 32px var(--font-head);color:var(--ac)">02</div>
      <div style="flex:1">
        <b style="font:600 22px var(--font-head)">Unterwegs</b>
        <div style="font-size:16px;display:flex;justify-content:space-between;margin-top:12px"><b>Am Bahnhof</b><span>›</span></div>
        <div style="color:var(--sub);font-size:15px;margin-top:4px">Startpaket · il binario, il treno …</div>
        <div style="font-size:16px;display:flex;justify-content:space-between;margin-top:13px"><b>Fahrplan Bologna</b><span>›</span></div>
        <div style="color:var(--sub);font-size:15px;margin-top:4px">Eigenes Textfoto · 5 Wörter</div>
      </div>
    </div>
    <div style="margin-top:20px;display:flex;gap:18px;border-top:var(--hair) solid var(--line);padding-top:15px">
      <div style="flex:0 0 48px;font:600 32px var(--font-head);color:var(--ac)">03</div>
      <div style="flex:1">
        <b style="font:600 22px var(--font-head)">Zu Hause</b>
        <div style="font-size:16px;display:flex;justify-content:space-between;margin-top:12px"><b>Meine Küche</b><span>›</span></div>
        <div style="color:var(--sub);font-size:15px;margin-top:4px">Eigenes Foto · 5 Wörter</div>
      </div>
    </div>
    <div style="margin-top:20px;color:var(--ac);font-size:16px;font-weight:700">Alle 12 Startpaket-Szenen ansehen →</div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:1fr 1fr 1.28fr 1fr .72fr;align-items:center;text-align:center;background:var(--card);border-top:var(--hair) solid var(--line);padding:8px 8px 29px;font-size:15px">
    <span>Heute</span><b style="color:var(--ac);border-bottom:var(--rule) solid var(--ac);line-height:44px">Szenen</b>
    <b style="background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:5px 0"><svg width="25" height="21" viewBox="0 0 26 21" style="display:block;margin:auto;fill:none;stroke:var(--onac);stroke-width:var(--rule)"><path d="M2 6H7L9 3H17L19 6H24V19H2Z"/><circle cx="13" cy="12" r="4"/></svg>Fangen</b>
    <span>Wörter</span><span>Ich</span>
  </nav>
</div>
```

### 5-a Wörter – Die Lernkartei: Fünf unterschiedlich gefüllte Wiederholungsfächer mit wählbarem Zeitabstand ersetzen den Übungsbanner und die unstrukturierte Vokabelliste.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 35px var(--font-head)">Wörter</b>
      <span style="font-size:17px;color:var(--ac)">Suchen</span>
    </div>
    <div style="margin-top:19px;display:flex;align-items:baseline;gap:12px">
      <b style="font:600 44px/1.1 var(--font-head)">214</b>
      <span style="font-size:18px">Wörter in deiner Kartei</span>
    </div>
    <div style="font-size:15px;color:var(--sub);margin-top:7px">Sortiert nach Wiederholungsabstand.</div>
    <div style="display:flex;gap:5px;align-items:flex-end;height:150px;margin-top:10px;border-bottom:var(--rule) solid var(--ink)">
      <div style="flex:1;text-align:center">
        <b style="font-size:18px">24</b>
        <div style="height:39px;margin-top:5px;background:var(--tint);border-top:var(--rule) solid var(--ac)"></div>
      </div>
      <div style="flex:1;text-align:center">
        <b style="font-size:18px">36</b>
        <div style="height:58px;margin-top:5px;background:var(--tint);border-top:var(--rule) solid var(--ac)"></div>
      </div>
      <div style="flex:1;text-align:center">
        <b style="font-size:18px;color:var(--ac)">42</b>
        <div style="height:68px;margin-top:5px;background:var(--ac);color:var(--onac);display:flex;justify-content:center;align-items:center;font-size:23px">↓</div>
      </div>
      <div style="flex:1;text-align:center">
        <b style="font-size:18px">52</b>
        <div style="height:84px;margin-top:5px;background:var(--tint);border-top:var(--rule) solid var(--ac)"></div>
      </div>
      <div style="flex:1;text-align:center">
        <b style="font-size:18px">60</b>
        <div style="height:97px;margin-top:5px;background:var(--tint);border-top:var(--rule) solid var(--ac)"></div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:repeat(5,1fr);gap:5px;text-align:center;font-size:15px;margin-top:8px">
      <span>1 Tag</span><span>3 Tage</span><b style="color:var(--ac)">7 Tage</b><span>14 Tage</span><span>30 Tage</span>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;background:var(--ac2);padding:12px 13px;margin-top:20px">
      <b style="font-size:17px">31 heute fällig</b><b style="font-size:16px">Runde starten →</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:24px;padding-bottom:11px;border-bottom:var(--rule) solid var(--ink)">
      <b style="font:600 22px var(--font-head)">Im 7-Tage-Fach</b>
      <span style="font-size:15px;color:var(--sub)">42 Wörter</span>
    </div>
    <div style="padding:13px 0;display:flex;justify-content:space-between;align-items:center;border-bottom:var(--hair) solid var(--line)">
      <div><b style="font:600 19px var(--font-head)">il cucchiaio</b><div style="font-size:16px;margin-top:3px">der Löffel</div></div>
      <div style="text-align:right;font-size:15px;color:var(--sub)">Meine Küche<div style="color:var(--ac);margin-top:5px">heute ›</div></div>
    </div>
    <div style="padding:13px 0;display:flex;justify-content:space-between;align-items:center;border-bottom:var(--hair) solid var(--line)">
      <div><b style="font:600 19px var(--font-head)">lo scontrino</b><div style="font-size:16px;margin-top:3px">der Kassenbon</div></div>
      <div style="text-align:right;font-size:15px;color:var(--sub)">Bar Centrale<div style="margin-top:5px">18. Dez. ›</div></div>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:17px;font-size:16px;color:var(--ac)">
      <b>Alle 42 ansehen →</b><span>Abstände erklärt</span>
    </div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:1fr 1fr 1.28fr 1fr .72fr;align-items:center;text-align:center;background:var(--card);border-top:var(--hair) solid var(--line);padding:8px 8px 29px;font-size:15px">
    <span>Heute</span><span>Szenen</span>
    <b style="background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:5px 0"><svg width="25" height="21" viewBox="0 0 26 21" style="display:block;margin:auto;fill:none;stroke:var(--onac);stroke-width:var(--rule)"><path d="M2 6H7L9 3H17L19 6H24V19H2Z"/><circle cx="13" cy="12" r="4"/></svg>Fangen</b>
    <b style="color:var(--ac);border-bottom:var(--rule) solid var(--ac);line-height:44px">Wörter</b><span>Ich</span>
  </nav>
</div>
```

### 5-b Wörter – Das persönliche Lexikon: Ein alphabetisches Register mit aufgeklapptem Wörterbucheintrag, Beispielsatz und Herkunft ersetzt den vorgeschalteten Übungsaufruf und die Lautsprecherliste.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 22px 0">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <b style="font:700 35px var(--font-head)">Wörter</b>
      <span style="font-size:16px;color:var(--sub)">214 Einträge</span>
    </div>
    <div style="display:flex;gap:12px;align-items:center;background:var(--card);padding:12px 13px;border:var(--hair) solid var(--line);border-radius:var(--radius);margin-top:17px;color:var(--sub);font-size:17px">
      <svg width="22" height="22" viewBox="0 0 22 22" style="fill:none;stroke:var(--sub);stroke-width:var(--rule)"><circle cx="9" cy="9" r="6.5"/><path d="M14 14L20 20"/></svg>Deutsch oder Italienisch suchen
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:16px;margin-top:17px">
      <b style="color:var(--ac);border-bottom:var(--rule) solid var(--ac);padding-bottom:7px">A bis Z</b>
      <span>31 fällig</span><span>Nach Szene</span><span>Kartei</span>
    </div>
    <div style="display:flex;align-items:flex-start;gap:15px;margin-top:20px;border-top:var(--rule) solid var(--ink);padding-top:10px">
      <b style="font:600 38px var(--font-head);color:var(--ac);width:35px">B</b>
      <div style="flex:1;padding:7px 0 15px">
        <div style="display:flex;align-items:center;justify-content:space-between">
          <b style="font:600 20px var(--font-head)">il bicchiere</b><span style="font-size:19px">›</span>
        </div>
        <div style="font-size:16px;margin-top:3px">das Glas</div>
      </div>
    </div>
    <div style="display:flex;align-items:flex-start;gap:15px;border-top:var(--hair) solid var(--line);padding-top:10px">
      <b style="font:600 38px var(--font-head);color:var(--ac);width:35px">C</b>
      <div style="flex:1">
        <div style="padding:7px 0 13px;border-bottom:var(--hair) solid var(--line)">
          <div style="display:flex;justify-content:space-between"><b style="font:600 20px var(--font-head)">il cornetto</b><span style="font-size:19px">›</span></div>
          <div style="font-size:16px;margin-top:3px">das Hörnchen</div>
        </div>
        <div style="margin-top:13px">
          <div style="display:flex;justify-content:space-between;align-items:center">
            <b style="font:600 23px var(--font-head);color:var(--ac)">il cucchiaio</b>
            <b style="font-size:16px;color:var(--ac)">Anhören</b>
          </div>
          <div style="font-size:17px;margin-top:5px">der Löffel · i cucchiai</div>
          <div style="margin-top:14px;padding:11px 12px;background:var(--tint)">
            <div style="font:500 17px/1.4 var(--font-head)">Il cucchiaio è nel cassetto.</div>
            <div style="font-size:16px;line-height:1.35;margin-top:5px">Der Löffel ist in der Schublade.</div>
          </div>
          <div style="margin-top:13px;display:flex;justify-content:space-between;font-size:15px">
            <span>Meine Küche ›</span><b style="color:var(--ok)">Bestätigt</b>
          </div>
          <div style="font-size:15px;margin-top:8px;color:var(--sub)">7-Tage-Fach · heute fällig</div>
          <div style="display:flex;gap:25px;margin-top:16px;color:var(--ac);font-size:16px">
            <b>Jetzt üben</b><span>Bearbeiten</span>
          </div>
        </div>
      </div>
    </div>
    <div style="border-top:var(--hair) solid var(--line);margin-top:20px;padding-top:12px;display:flex;gap:16px;align-items:baseline">
      <b style="font:600 29px var(--font-head);color:var(--ac)">F</b>
      <span style="font:600 18px var(--font-head)">la finestra</span>
    </div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:1fr 1fr 1.28fr 1fr .72fr;align-items:center;text-align:center;background:var(--card);border-top:var(--hair) solid var(--line);padding:8px 8px 29px;font-size:15px">
    <span>Heute</span><span>Szenen</span>
    <b style="background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:5px 0"><svg width="25" height="21" viewBox="0 0 26 21" style="display:block;margin:auto;fill:none;stroke:var(--onac);stroke-width:var(--rule)"><path d="M2 6H7L9 3H17L19 6H24V19H2Z"/><circle cx="13" cy="12" r="4"/></svg>Fangen</b>
    <b style="color:var(--ac);border-bottom:var(--rule) solid var(--ac);line-height:44px">Wörter</b><span>Ich</span>
  </nav>
</div>
```

### 6-a Ich – Der persönliche Reiseplan: Ein konkretes Lernziel und ein Wochenprotokoll mit freiem Tag ersetzen Avatar, soziale Kennzahlen und das Statistikraster.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 35px var(--font-head)">Ich</b>
      <span style="font-size:16px;color:var(--ac)">Plan ändern</span>
    </div>
    <div style="margin-top:20px;font-size:13px;letter-spacing:1.5px;font-weight:700;color:var(--sub)">ICH LERNE ITALIENISCH FÜR</div>
    <div style="position:relative;margin-top:6px">
      <b style="font:600 41px/1.2 var(--font-head)">Bologna</b>
      <b style="position:absolute;right:3px;top:12px;padding:6px 10px;background:var(--ac2);transform:rotate(-4deg);font-size:15px">12.04.2027</b>
    </div>
    <div style="font-size:17px;margin-top:9px">Reise · Grundlagen · 4 Minuten täglich</div>
    <div style="margin-top:24px;padding-top:15px;border-top:var(--rule) solid var(--ink)">
      <div style="display:flex;align-items:baseline;justify-content:space-between">
        <b style="font:600 25px var(--font-head)">18 Tage Serie</b>
        <span style="font-size:15px;color:var(--sub)">Diese Woche</span>
      </div>
      <div style="display:grid;grid-template-columns:repeat(7,1fr);gap:5px;margin-top:15px;text-align:center;font-size:14px;color:var(--sub)">
        <span>Mo</span><b style="color:var(--ac)">Di</b><span>Mi</span><span>Do</span><span>Fr</span><span>Sa</span><span>So</span>
      </div>
      <div style="display:grid;grid-template-columns:repeat(7,1fr);gap:5px;margin-top:6px;text-align:center;line-height:38px;font-size:16px">
        <b style="background:var(--ac);color:var(--onac)">14</b>
        <b style="background:var(--ac2);border-bottom:var(--rule) solid var(--ink)">15</b>
        <span style="background:var(--tint)">16</span><span style="background:var(--tint)">17</span><span style="background:var(--tint)">18</span><span style="background:var(--tint)">19</span><span style="background:var(--tint)">20</span>
      </div>
      <div style="margin-top:11px;font-size:16px;color:var(--ok);font-weight:600">Dein freier Tag ist noch verfügbar.</div>
      <div style="font-size:15px;color:var(--sub);margin-top:4px;line-height:1.35">Eine Pause pro Woche unterbricht die Serie nicht. Sie kostet nichts.</div>
    </div>
    <div style="margin-top:23px;border-top:var(--rule) solid var(--ink);padding-top:13px">
      <b style="font-size:13px;letter-spacing:1.5px">DEINE EINSTELLUNGEN</b>
      <div style="display:flex;align-items:center;justify-content:space-between;padding:13px 0;border-bottom:var(--hair) solid var(--line);font-size:17px">
        <span>App-Sprache</span><span style="color:var(--ac)">Wie das iPhone ›</span>
      </div>
      <div style="display:flex;align-items:center;justify-content:space-between;padding:13px 0;border-bottom:var(--hair) solid var(--line);font-size:17px">
        <span>Lernsprache</span><span style="color:var(--ac)">Italienisch ›</span>
      </div>
      <div style="display:flex;align-items:center;justify-content:space-between;padding:13px 0;border-bottom:var(--hair) solid var(--line);font-size:17px">
        <span>Erinnerung</span><span style="color:var(--ac)">18:30 Uhr ›</span>
      </div>
      <div style="display:flex;justify-content:space-between;padding:13px 0;border-bottom:var(--hair) solid var(--line);font-size:17px"><span>Fotos und Datenschutz</span><span>›</span></div>
      <div style="display:flex;justify-content:space-between;padding:13px 0;font-size:17px"><span>Abo und Käufe</span><span>›</span></div>
    </div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:1fr 1fr 1.28fr 1fr .72fr;align-items:center;text-align:center;background:var(--card);border-top:var(--hair) solid var(--line);padding:8px 8px 29px;font-size:15px">
    <span>Heute</span><span>Szenen</span>
    <b style="background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:5px 0"><svg width="25" height="21" viewBox="0 0 26 21" style="display:block;margin:auto;fill:none;stroke:var(--onac);stroke-width:var(--rule)"><path d="M2 6H7L9 3H17L19 6H24V19H2Z"/><circle cx="13" cy="12" r="4"/></svg>Fangen</b>
    <span>Wörter</span><b style="color:var(--ac);border-bottom:var(--rule) solid var(--ac);line-height:44px">Ich</b>
  </nav>
</div>
```

### 6-b Ich – Der Sprachschreibtisch: Ein kompakter persönlicher Lernauftrag mit ausgeklappter Sprachauswahl ersetzt das öffentliche Profil und seine Erfolgsstatistiken.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 33px var(--font-head)">Ich</b>
      <span style="color:var(--ac);font-size:16px">18 Tage Serie</span>
    </div>
    <div style="margin-top:16px;border-top:var(--rule) solid var(--ink);padding-top:15px">
      <div style="display:flex;align-items:center;justify-content:space-between">
        <div style="font:600 23px var(--font-head)">Deutsch → Italienisch</div>
        <span style="font-size:19px;color:var(--ac)">›</span>
      </div>
      <div style="font-size:16px;margin-top:6px;color:var(--sub)">Bologna · 12. April 2027</div>
      <div style="font-size:16px;margin-top:5px">4 Minuten täglich · 1 freier Tag pro Woche</div>
    </div>
  </div>
  <div style="margin-top:23px;background:var(--card);padding:18px 22px 17px;border-top:var(--rule) solid var(--ac)">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:600 24px var(--font-head)">App-Sprache</b>
      <b style="font-size:17px;color:var(--ac)">Fertig</b>
    </div>
    <div style="font-size:15px;color:var(--sub);margin-top:5px">Die Sprache der Menüs und Erklärungen.</div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:13px;padding:11px 10px;background:var(--tint);font-size:17px">
      <b style="color:var(--ac)">Wie das iPhone</b>
      <span style="font-size:15px">Deutsch</span>
      <svg width="23" height="18" viewBox="0 0 23 18"><path d="M2 9L9 16L21 2" style="fill:none;stroke:var(--ac);stroke-width:var(--rule)"/></svg>
    </div>
    <div style="font-size:17px">
      <div style="display:flex;justify-content:space-between;padding:10px;border-bottom:var(--hair) solid var(--line)"><span>Deutsch</span><span style="color:var(--sub)">DE</span></div>
      <div style="display:flex;justify-content:space-between;padding:10px;border-bottom:var(--hair) solid var(--line)"><span>English</span><span style="color:var(--sub)">EN</span></div>
      <div style="display:flex;justify-content:space-between;padding:10px;border-bottom:var(--hair) solid var(--line)"><span>Español</span><span style="color:var(--sub)">ES</span></div>
      <div style="display:flex;justify-content:space-between;padding:10px;border-bottom:var(--hair) solid var(--line)"><span>Français</span><span style="color:var(--sub)">FR</span></div>
      <div style="display:flex;justify-content:space-between;padding:10px;border-bottom:var(--hair) solid var(--line)"><span>Italiano</span><span style="color:var(--sub)">IT</span></div>
      <div style="display:flex;justify-content:space-between;padding:10px;border-bottom:var(--hair) solid var(--line)"><span>Nederlands</span><span style="color:var(--sub)">NL</span></div>
      <div style="display:flex;justify-content:space-between;padding:10px;border-bottom:var(--hair) solid var(--line)"><span>Polski</span><span style="color:var(--sub)">PL</span></div>
      <div style="display:flex;justify-content:space-between;padding:10px"><span>Português</span><span style="color:var(--sub)">PT</span></div>
    </div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:1fr 1fr 1.28fr 1fr .72fr;align-items:center;text-align:center;background:var(--card);border-top:var(--hair) solid var(--line);padding:8px 8px 29px;font-size:15px">
    <span>Heute</span><span>Szenen</span>
    <b style="background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:5px 0"><svg width="25" height="21" viewBox="0 0 26 21" style="display:block;margin:auto;fill:none;stroke:var(--onac);stroke-width:var(--rule)"><path d="M2 6H7L9 3H17L19 6H24V19H2Z"/><circle cx="13" cy="12" r="4"/></svg>Fangen</b>
    <span>Wörter</span><b style="color:var(--ac);border-bottom:var(--rule) solid var(--ac);line-height:44px">Ich</b>
  </nav>
</div>
```

**Wichtiger Vorbehalt für Bildschirm 7:** Das Soll definiert Preise und Gratisleistung, aber kein vollständiges Bezahlpaket. Das ist keine kleine Textlücke, sondern eine offene Produktentscheidung.

Für beide folgenden Entwürfe setze ich dieselbe **ausdrückliche Testhypothese** voraus:

- Gratis: 12 Startpaket-Szenen, drei Objektfotos täglich, vollständige Tagesrunde.
- Plus: zusätzlich Textfotos mit Zeilenübersetzung und Reisepriorisierung.
- Keine Werbung und keine Energie-Sperre in beiden Fassungen.
- Beide Abos bieten im dargestellten Beispiel für einen berechtigten Neukunden sieben Testtage.

Das ist mein Gestaltungsvorschlag, keine bereits beschlossene Preisgrenze. Insbesondere würde ich **keine unbegrenzten KI-Fotos versprechen**, bevor die Kosten pro zahlendem Vielnutzer bekannt sind.

Die folgenden Datumsangaben verwenden als fiktiven Kaufzeitpunkt den 15.12.2026. Die tatsächlichen Konditionen müssen aus dem jeweiligen Store-Angebot bestimmt werden.

### 7-a Bezahlseite – Der klare Vertrag: Ein konkreter Reisevorteil, zwei offen ausgezeichnete Tarife und ein präziser Abbuchungshinweis ersetzen die Vergleichsmatrix und den großflächigen Verkaufsbildschirm.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:51px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font-size:14px;letter-spacing:1.5px;color:var(--ac)">WORTFANG PLUS</b>
      <span style="font-size:17px;color:var(--ac)">Schließen</span>
    </div>
    <div style="font:600 31px/1.22 var(--font-head);margin-top:22px">Deine Reise.<br>Dein Wortschatz.</div>
    <div style="font-size:17px;line-height:1.4;margin-top:14px">
      <b>Speisekarten verstehen.</b> Fotografiere Text und lies jede Zeile auf Deutsch.
    </div>
    <div style="font-size:17px;line-height:1.4;margin-top:9px">
      <b>Für Bologna üben.</b> Passende Szenen kommen vor deiner Reise zuerst.
    </div>
    <div style="margin-top:21px;border-top:var(--rule) solid var(--ink);padding-top:13px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font:600 21px var(--font-head)">Abo auswählen</b>
        <span style="font-size:15px;color:var(--sub)">7 Tage gratis</span>
      </div>
      <div style="margin-top:13px;border:var(--rule) solid var(--ac);border-radius:var(--radius);padding:12px 13px;background:var(--tint)">
        <div style="display:flex;justify-content:space-between;align-items:baseline">
          <b style="font-size:19px;color:var(--ac)">Jährlich</b>
          <b style="font:700 23px var(--font-num)">49,99 € / Jahr</b>
        </div>
        <div style="display:flex;justify-content:space-between;margin-top:5px;font-size:15px">
          <b style="color:var(--ac)">Ausgewählt</b><span>ca. 4,17 € pro Monat</span>
        </div>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:baseline;padding:15px 13px;border-bottom:var(--hair) solid var(--line)">
        <span style="font-size:18px">Monatlich</span>
        <b style="font:600 20px var(--font-num)">8,99 € / Monat</b>
      </div>
    </div>
    <div style="margin-top:16px;padding-left:12px;border-left:var(--rule) solid var(--ac)">
      <div style="font-size:17px"><b>Heute: 0 €.</b> Erste Abbuchung:</div>
      <div style="font-size:18px;margin-top:3px"><b>22.12.2026 · 49,99 €</b></div>
      <div style="font-size:15px;color:var(--sub);line-height:1.35;margin-top:6px">Danach automatische jährliche Verlängerung. Mindestens 24 Stunden vor Testende in den Apple-Abos kündigen, um die Zahlung zu vermeiden.</div>
    </div>
    <div style="margin-top:16px;background:var(--ac);color:var(--onac);padding:15px 16px;border-radius:var(--radius);display:flex;align-items:center;justify-content:space-between">
      <b style="font-size:19px">7 Tage gratis testen</b><b style="font-size:22px">→</b>
    </div>
    <div style="margin-top:15px;font-size:16px;line-height:1.35">
      <b>Gratis bleiben:</b> 12 Start-Szenen, täglich 3 Objektfotos und deine Tagesrunde.
    </div>
    <div style="margin-top:13px;display:flex;justify-content:space-between;align-items:center">
      <b style="font-size:17px;color:var(--ac)">Gratis weitermachen</b>
      <span style="font-size:15px;color:var(--ac)">Käufe wiederherstellen</span>
    </div>
    <div style="display:flex;gap:22px;margin-top:17px;font-size:15px;color:var(--sub)">
      <span style="text-decoration:underline">Datenschutz</span><span style="text-decoration:underline">Nutzungsbedingungen</span>
    </div>
  </div>
</div>
```

### 7-b Bezahlseite – Die Kostenübersicht: Ein linksbündiger Rechnungsaufbau mit ausgewähltem Monatstarif und vorangestelltem Gratisumfang ersetzt die Verkaufsargumente in einer Funktionsmatrix.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <span style="font-size:17px;color:var(--ac)">‹ Zurück</span>
      <b style="font-size:14px;letter-spacing:1.5px">WORTFANG PLUS</b>
    </div>
    <div style="font:600 31px/1.25 var(--font-head);margin-top:22px">Was kostet Plus?</div>
    <div style="background:var(--tint);padding:15px;margin-top:16px">
      <b style="font-size:17px;color:var(--ac)">Auch ohne Abo</b>
      <div style="font-size:16px;line-height:1.4;margin-top:5px">12 Start-Szenen, 3 Objektfotos pro Tag und deine vollständige Tagesrunde.</div>
    </div>
    <div style="margin-top:16px;font-size:17px;line-height:1.4">
      <b>Plus ergänzt:</b> Textfotos Zeile für Zeile übersetzen und vor der Reise gezielt für deinen Zielort üben.
    </div>
    <div style="display:flex;gap:0;margin-top:20px;border:var(--hair) solid var(--ac);border-radius:var(--radius);overflow:hidden">
      <div style="flex:1;padding:13px 10px;background:var(--ac);color:var(--onac)">
        <b style="font-size:17px">Monatlich</b>
        <div style="font:700 22px var(--font-num);margin-top:5px">8,99 €</div>
        <span style="font-size:15px">pro Monat</span>
      </div>
      <div style="flex:1;padding:13px 10px;background:var(--card)">
        <b style="font-size:17px">Jährlich</b>
        <div style="font:700 22px var(--font-num);margin-top:5px">49,99 €</div>
        <span style="font-size:15px">pro Jahr</span>
      </div>
    </div>
    <div style="margin-top:21px;border-top:var(--rule) solid var(--ink)">
      <div style="display:flex;justify-content:space-between;align-items:baseline;padding:14px 0;border-bottom:var(--hair) solid var(--line)">
        <div><b style="font-size:18px">Heute</b><div style="font-size:15px;color:var(--sub)">7 Tage testen</div></div>
        <b style="font:700 25px var(--font-num)">0,00 €</b>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:baseline;padding:14px 0;border-bottom:var(--hair) solid var(--line)">
        <div><b style="font-size:18px">Am 22.12.2026</b><div style="font-size:15px;color:var(--sub)">Erste Abbuchung</div></div>
        <b style="font:700 25px var(--font-num)">8,99 €</b>
      </div>
      <div style="display:flex;justify-content:space-between;padding:12px 0;font-size:16px">
        <span>Danach automatisch</span><b>8,99 € / Monat</b>
      </div>
    </div>
    <div style="font-size:15px;line-height:1.35;color:var(--sub);margin-top:3px">Mindestens 24 Stunden vor Ende der Testphase in den Apple-Abos kündigen, wenn du nicht zahlen möchtest.</div>
    <div style="display:flex;justify-content:space-between;align-items:center;gap:12px;margin-top:17px">
      <b style="font-size:16px;color:var(--ac)">Gratis bleiben</b>
      <b style="font-size:17px;background:var(--ac);color:var(--onac);padding:16px 14px;border-radius:var(--radius)">7 Tage gratis testen</b>
    </div>
    <div style="display:flex;justify-content:space-between;font-size:15px;color:var(--ac);margin-top:21px">
      <span>Käufe wiederherstellen</span><span>Datenschutz</span>
    </div>
    <div style="margin-top:13px;color:var(--sub);font-size:15px;text-decoration:underline">Nutzungsbedingungen</div>
  </div>
</div>
```

## 3. Empfehlung je Bildschirm

### Bewertungsmaßstab

Der Auftrag nennt die Gewichte A–F, definiert aber nicht die zugehörigen Bewertungskriterien. Ich verwende deshalb transparent die sechs genannten Aufbau-Punkte in ihrer ursprünglichen Reihenfolge. Das ist meine **Arbeitsinterpretation**, keine Behauptung über ein nicht vorliegendes Bewertungsdokument.

| Kürzel | Gewicht | Bewertungsgegenstand |
|---|---:|---|
| A | 25 % | Hauptelement: Eigenständigkeit, Relevanz und Erkennbarkeit |
| B | 20 % | Anordnung: Blickführung und Verständlichkeit |
| C | 15 % | Diagrammart beziehungsweise sachgerechte Darstellung des Zustands |
| D | 10 % | Lage und Form der Hauptknöpfe, Handlungskosten |
| E | 20 % | Gruppierung: inhaltlicher Zusammenhang und Bedienlogik |
| F | 10 % | Bildschirmaufteilung, Platzreserven und Anpassbarkeit |
| | **100 %** | |

Bewertung von 1 bis 5, wobei 5 sehr gut bedeutet. Bei Seiten ohne sinnvolles Diagramm bewerte ich unter C die Darstellung des relevanten Zustands. Ein zusätzliches Diagramm wäre dort kein Selbstzweck.

**Alle Einzelbewertungen sind meine fachliche Einschätzung, keine Testergebnisse.** Die gewichteten Gesamtwerte sind daraus berechnet.

### 3.1 Gesamtvergleich

| Bildschirm | Variante | A | B | C | D | E | F | Gewichtet / 5 |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Heute | **1-a Fundblatt** | 5 | 5 | 4 | 5 | 5 | 4 | **4,75** |
| | 1-b Tagesausgabe | 4 | 4 | 5 | 5 | 4 | 4 | 4,25 |
| Tagesrunde | **2-a Hörblatt** | 5 | 5 | 4 | 5 | 4 | 5 | **4,65** |
| | 2-b Bildfund | 5 | 4 | 4 | 4 | 5 | 4 | 4,45 |
| Fangen | **3-a Sichtprüfung** | 5 | 5 | 5 | 4 | 5 | 4 | **4,80** |
| | 3-b Speisekarte | 4 | 5 | 4 | 5 | 5 | 4 | 4,50 |
| Szenen | 4-a Fotoarchiv | 5 | 4 | 4 | 5 | 4 | 4 | 4,35 |
| | **4-b Anlassindex** | 4 | 5 | 4 | 4 | 5 | 5 | **4,50** |
| Wörter | 5-a Lernkartei | 5 | 4 | 5 | 4 | 4 | 4 | 4,40 |
| | **5-b Lexikon** | 4 | 5 | 4 | 5 | 5 | 5 | **4,60** |
| Ich | **6-a Reiseplan** | 5 | 5 | 5 | 4 | 5 | 4 | **4,80** |
| | 6-b Sprachschreibtisch | 4 | 4 | 4 | 5 | 5 | 4 | 4,30 |
| Bezahlseite | **7-a Klarer Vertrag** | 5 | 5 | 5 | 5 | 5 | 4 | **4,90** |
| | 7-b Kostenübersicht | 4 | 5 | 5 | 5 | 4 | 5 | 4,55 |

### 3.2 Begründung nach A–F

| Bildschirm | A – Hauptelement | B – Anordnung | C – Darstellung | D – Hauptknopf | E – Gruppierung | F – Aufteilung |
|---|---|---|---|---|---|---|
| **1-a** | Das persönliche Motiv erklärt das Produkt ohne Werbetext. | Foto → kurze Runde → Anlass. | Fälligkeit ist sichtbar, beherrscht aber nicht die Seite. | Start unmittelbar erreichbar; Kamera bleibt zentral. | Reise und aktuelle Szene ergeben einen sinnvollen Zusammenhang. | Genügend Platz für ein ausdrucksstarkes Motiv; lange Ortsnamen müssen umbrechen dürfen. |
| **2-a** | Die Hörfläche ist aufgabenspezifisch und eigenständig. | Erst hören, dann verstehen, dann antworten. | Der Aufgabenzähler ist ehrlich und platzsparend. | Bewusste Bestätigung reduziert versehentliche Antworten. | Hören und Antworten sind klar getrennt. | Sehr gut für wechselnde Wortlängen geeignet. |
| **3-a** | Unsicherheit wird zum sichtbaren Teil des Produkts. | Prüffall steht vor Routinevokabeln. | Keine erfundene Erkennungsgenauigkeit in Prozent. | Sicheres Speichern ohne Zwang zur Korrektur. | Bestätigte und unsichere Wörter sind getrennt. | Für acht Wörter ist Scrollen erforderlich; Speicheraktion dann fest verankern. |
| **4-b** | Die Situationen entsprechen dem Bedarf der Zielgruppe. | Die Suche steht vor dem Stöbern. | Herkunft ist wichtiger als ein künstlicher Lernfortschritt. | Szenen öffnen direkt, ohne Zwischenknopf. | Eigene und vorbereitete Inhalte werden sinnvoll zusammengeführt. | Wächst erheblich besser mit der Sammlung. |
| **5-b** | Wörterbuch statt generischer Statistikseite. | Suchen → finden → verstehen. | Fälligkeit und Fach bleiben am einzelnen Wort sichtbar. | Anhören, Üben und Bearbeiten liegen am Wort. | Artikel, Plural, Satz, Übersetzung und Herkunft gehören zusammen. | Erweiterbar um längere Beispielsätze und zusätzliche Sprachen. |
| **6-a** | Der persönliche Anlass ersetzt das soziale Profil. | Lernziel vor Statistik und Einstellungen. | Der Wochenstreifen erklärt die Serienregel. | Planänderung ist direkt erreichbar. | Lernplan und technische Einstellungen sind getrennt. | Gute Hauptseite; Sprachauswahl gehört auf eine Folgeseite. |
| **7-a** | Der Nutzen steht vor dem Zahlungsabschluss. | Leistung → Tarif → Kosten → Entscheidung. | Zahlungszeitpunkt und Verlängerung sind explizit. | Klarer Abschluss und sichtbarer kostenloser Ausweg. | Preise und Gratisumfang sind inhaltlich getrennt. | In langen Übersetzungen ist eine scrollbare Umsetzung zwingend. |

### 3.3 Prüfung des Abstands zum Marktführer

Hier bewerte ich ausschließlich den Aufbau gegenüber den bereitgestellten Vergleichsbildern, nicht Schrift, Farben oder den Austausch einzelner Symbole.

**Legende:** ● = strukturell deutlich anders; – = ähnlich oder nicht sinnvoll vergleichbar.

| Variante | Hauptelement | Anordnung | Diagrammart | Hauptknöpfe | Gruppierung | Aufteilung | Anders |
|---|:---:|:---:|:---:|:---:|:---:|:---:|---:|
| 1-a | ● | ● | ● | ● | ● | ● | **6/6** |
| 1-b | ● | ● | ● | ● | ● | ● | **6/6** |
| 2-a | ● | ● | ● | ● | ● | ● | **6/6** |
| 2-b | ● | ● | ● | ● | ● | ● | **6/6** |
| 3-a | ● | ● | – | ● | ● | ● | **5/6** |
| 3-b | ● | ● | – | ● | ● | ● | **5/6** |
| 4-a | ● | ● | ● | ● | ● | ● | **6/6** |
| 4-b | ● | ● | ● | ● | ● | ● | **6/6** |
| 5-a | ● | ● | ● | ● | ● | ● | **6/6** |
| 5-b | ● | ● | – | ● | ● | ● | **5/6** |
| 6-a | ● | ● | ● | ● | ● | ● | **6/6** |
| 6-b | ● | ● | ● | ● | ● | ● | **6/6** |
| 7-a | ● | ● | ● | – | ● | ● | **5/6** |
| 7-b | ● | ● | ● | ● | ● | ● | **6/6** |

Die Einschätzung ist bewusst strukturell. Beispielsweise erhält 7-a für den breiten Abschlussknopf keinen Unterschiedspunkt, obwohl die Farbe, Beschriftung und Umgebung anders sind.

Beide Startvarianten besitzen mindestens zwei eigene, wiederkehrende Markenmerkmale: **Fundmarke und Fangrahmen**.

### 3.4 Was ich tatsächlich bauen würde

| Bildschirm | Entscheidung | Was aus der anderen Variante erhalten bleibt |
|---|---|---|
| Heute | **1-a** | Herkunftsverteilung aus 1-b als aufklappbare Erklärung der Fälligkeit |
| Tagesrunde | **2-a** | 2-b als regulärer Bild-Aufgabentyp innerhalb derselben Runde |
| Fangen | **3-a** | 3-b zwingend als eigener Ergebniszustand für Textfotos |
| Szenen | **4-b** | Persönliche Fotoausschnitte aus 4-a innerhalb ausgewählter Fundstellen |
| Wörter | **5-b** | 5-a als zweite Ansicht „Kartei“; nicht streichen |
| Ich | **6-a** | 6-b als echte Unterseite zur Sprachwahl |
| Bezahlseite | **7-a** | Rechnungsdarstellung aus 7-b für die Erläuterung der Kosten |

Gerade bei **2, 3 und 6** wäre es falsch, die unterlegene Variante vollständig wegzuwerfen. Die Entwürfe zeigen unterschiedliche sinnvolle Zustände des Produkts, nicht bloß konkurrierende Oberflächen.

### 3.5 Strenge Freigabevorbehalte

Die folgenden Punkte beeinflussen unmittelbar die empfohlenen Bildschirme. Ohne Klärung würde ich die Entwürfe nicht als freigabereif bezeichnen.

| Priorität | Problem | Urteil und konkrete Änderung |
|---|---|---|
| **P0** | 31 fällige Wörter, aber nur 10–15 Aufgaben | Ein einzelner Sprachlernvorgang kann nicht stillschweigend als Erledigung aller Fälligkeiten gelten. Auf 1-a steht deshalb bewusst „Eine Runde reicht für deine Serie“. Rückstände müssen sichtbar und ohne Strafe weiterbearbeitbar bleiben. |
| **P0** | Unsichere KI-Wörter | Ein Modellurteil ist kein Wahrheitsbeweis. „Sicher erkannt“ nur bei hinreichend geprüfter Klassifikation verwenden. Andernfalls neutral „Vorschläge“ schreiben. Unsichere Artikel nicht ungeprüft in dauerhafte Wiederholungen übernehmen. |
| **P0** | Fehlendes Bezahlpaket | Erst die Leistungsgrenze festlegen, dann die Bezahlseite finalisieren. Die Entwürfe machen die derzeitige Lücke sichtbar. Ein Jahrespreis allein ist kein Abo-Nutzen. |
| **P0** | Acht Oberflächensprachen | Keine festen Textbreiten für Schaltflächen, keine erzwungenen Einzeiler, keine abgeschnittenen Preis- oder Kündigungshinweise. Navigation und Bezahlseite mit langen Übersetzungen und vergrößerter Schrift testen. |
| **P0** | Fotoübertragung | Nicht behaupten, alles bleibe auf dem Gerät. Vor dem ersten Upload verständlich erklären, dass ein verkleinertes Foto und die Sprachangaben zur Auswertung übertragen werden. Die tatsächliche Verarbeitungskette muss die Aussage tragen. |
| **P1** | Bildaufgaben lösen sich selbst | Ein Foto mit fünf Gegenständen ist keine eindeutige Frage. In 2-b muss später der tatsächlich abgefragte Gegenstand ausgeschnitten oder eindeutig markiert sein. |
| **P1** | Übungszahl bei Fehlern | Das Soll sagt zugleich 10–15 Aufgaben und Fehler verlängerten die Übung. Den Zähler nicht rückwärts laufen lassen. Zusätzliche Wiederholungen als eigenen freiwilligen Abschlussblock ausweisen. |
| **P1** | App-Sprache und Muttersprache | Das Soll setzt beides praktisch gleich. Das ist für mehrsprachige Erwachsene unbequem. Ein deutschsprachiger Nutzer kann sein iPhone auf Englisch eingestellt haben und trotzdem deutsche Erklärungen wollen. Die Datenstruktur sollte diese Einstellungen getrennt führen. |

#### Preise und App-Store-Regeln

**Sicher berechnet:**

| Kennzahl | Wert |
|---|---:|
| Zwölf Monatszahlungen à 8,99 € | 107,88 € |
| Jahreszahlung | 49,99 € |
| Effektiver Monatspreis bei Jahreszahlung | 4,17 € |
| Differenz gegenüber zwölf Monatszahlungen | 57,89 € |
| Rechnerischer Preisnachlass | 53,66 % |

**Meine Einschätzung:** Der Abstand zwischen Monats- und Jahrespreis ist groß. Für Menschen mit einer bevorstehenden Reise ist das Monatsabo kein bloßer Vergleichspreis, sondern möglicherweise die vernünftigere Wahl. Ich würde es weder verstecken noch künstlich unattraktiv gestalten. Ob 49,99 € jährlich tragfähig sind, lässt sich aus den genannten Konkurrenzpreisen nicht ableiten.

**Aus dem Gedächtnis, nicht live gegen Apples Regelstand vom Dezember 2026 geprüft:** Bei automatisch verlängernden Abos sind insbesondere klare Angaben über Leistung, Laufzeit und Preis sowie zugängliche Datenschutz- und Nutzungsbedingungen wichtig. Kaufwiederherstellung, tatsächliche Testberechtigung, Kündigungsinformation und lokalisierte Store-Preise gehören in die Implementierung. Auch den verwendeten 24-Stunden-Hinweis würde ich unmittelbar vor Veröffentlichung gegen Apples aktuelle Verbraucherinformationen prüfen.

Der Hinweis auf **Apple 4.3** im Soll verdient ebenfalls Widerspruch: Eine eigene Farbwelt und drei abweichende Aufbaupunkte sind **keine offizielle Apple-Freigaberegel**. Die hier verlangte Abstandsprüfung ist ein sinnvoller interner Designmaßstab, aber kein Schutzversprechen gegenüber App Review. Der stärkste Nachweis für Eigenständigkeit ist der tatsächlich funktionierende Ablauf **eigenes Foto → überprüfbare persönliche Szene → dauerhafte Wiederholung**.

**Endempfehlung: 1-a · 2-a · 3-a · 4-b · 5-b · 6-a · 7-a.** Wortfang sollte sich wie eine persönliche, wachsende Sammlung aus dem eigenen Leben anfühlen – nicht wie ein Sprachkurs, dem nachträglich eine Kamera hinzugefügt wurde.
