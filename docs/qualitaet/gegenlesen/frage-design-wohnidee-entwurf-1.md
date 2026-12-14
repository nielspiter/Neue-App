# Gegenlesen: frage-design-wohnidee-entwurf-1

Stand: 2026-12-14 19:23 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-Ergebnis-L.jpg docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-Fahrplan-L.jpg docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-MeineRaeume-L.jpg docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-Menüleiste-L.jpg docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-Profil-L.jpg docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-Startseite-L.jpg docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-StilundBudget-L.jpg · geschätzte Kosten: 0.97 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil

**Sicher:** Der Marktführer setzt in den vorliegenden Bildschirmfotos auf Bildraster, rote Aktionsflächen, abgerundete Rechtecke und eine weitgehend einheitliche Groteskschrift. Wohnidee hat mit dem umsetzbaren Einrichtungsplan den besseren Anlass für eine eigene Gestaltung als mit einem weiteren Bildgenerator.

**Aus dem Gedächtnis:** Fraunces und Atkinson Hyperlegible sind bei Google Fonts erhältlich. Die Schriftdateien müssen im späteren App-Projekt eingebunden werden.

**Entwurf und Schätzung:** Alle folgenden Gestaltungsentscheidungen, Beispielräume und Einrichtungskosten sind eigene Entwürfe. Die Abopreise und Datenschutzversprechen stammen aus dem Auftrag; Letztere sind technisch nicht überprüft. Die HTML-Entwürfe sind nicht im Browser vermessen.

```json
{
  "name": "Webkante",
  "inspiration": "Polsterstoff-Musterbücher, gewebte Möbelstoffe, angeschnittene Stoffbahnen und die typografische Gestaltung hochwertiger Wohnzeitschriften.",
  "text": "Das gewebte W und der charakteristische Fransensaum machen Wohnidee schon auf der Startseite erkennbar, ohne ein austauschbares Haus- oder KI-Symbol zu benötigen. Unterschiedlich breite Stoffbahnen, kräftige Satzschrift und präzise gesetzte Kostenangaben verbinden die sinnliche Auswahl einer Einrichtung mit der Verbindlichkeit eines umsetzbaren Plans.",
  "fonts": [
    "Atkinson Hyperlegible",
    "Fraunces"
  ],
  "vars": {
    "--bg": "#F7F6FB",
    "--fg": "#192338",
    "--mute": "#535D73",
    "--ac": "#A7114D",
    "--ac2": "#A7D2E9",
    "--card": "#FFFFFF",
    "--line": "#C9CDDB",
    "--tint": "#F6CDDC",
    "--onac": "#FFFFFF",
    "--radius": "2px 18px 2px 2px",
    "--font": "'Atkinson Hyperlegible', sans-serif",
    "--font-head": "'Fraunces', serif",
    "--mono": "'Atkinson Hyperlegible', sans-serif",
    "--hw": "650",
    "--tt": "none",
    "--bw": "1px",
    "--sh": "none",
    "--deco": "6px dashed var(--ac)"
  }
}
```

## 2. Bildschirmvarianten

### Startseite – A1 – Das aufgeschlagene Musterbuch

Anstelle des Werkzeugrasters eröffnet eine einzelne asymmetrisch gesetzte Wohnszene mit gewebtem W, Fransensaum und genau einer primären Handlung den Einstieg.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <div style="position:absolute;top:51px;left:24px;right:24px;display:flex;align-items:center;gap:9px">
    <svg width="42" height="33" viewBox="0 0 42 33">
      <path d="M3 3L12 29L21 10L30 29L39 3" fill="none" stroke="var(--ac)" stroke-width="6"/>
      <path d="M12 3L21 23L30 3" fill="none" stroke="var(--fg)" stroke-width="3"/>
    </svg>
    <b style="font:var(--hw) 27px var(--font-head)">Wohnidee</b>
    <span style="margin-left:auto;font-size:14px;color:var(--ac);font-weight:700">3 gratis</span>
  </div>
  <div style="position:absolute;top:118px;left:24px;font:var(--hw) 43px/1.04 var(--font-head);letter-spacing:-1.4px">
    Ein Plan für<br>dein <i style="color:var(--ac)">Zimmer.</i>
  </div>
  <div style="position:absolute;top:234px;left:24px;width:366px;height:227px;background:var(--ac2)">
    <svg width="366" height="227" viewBox="0 0 366 227" style="display:block">
      <rect width="366" height="227" fill="var(--ac2)"/>
      <path d="M0 171H366V227H0Z" fill="var(--card)"/>
      <rect x="240" y="0" width="110" height="144" fill="var(--card)"/>
      <path d="M295 0V144M240 73H350" stroke="var(--fg)" stroke-width="3"/>
      <path d="M225 0H255L242 171H216Z M337 0H366V171H345Z" fill="var(--tint)"/>
      <path d="M235 0L225 164M350 0L357 165" stroke="var(--ac)" stroke-width="2"/>
      <path d="M29 181L241 181L310 218H4Z" fill="var(--tint)"/>
      <path d="M30 190H255M25 198H270M19 206H285" stroke="var(--ac)" stroke-width="2" stroke-dasharray="12 5"/>
      <path d="M35 160V108Q35 85 57 85H185Q207 85 207 108V160Z" fill="var(--fg)"/>
      <path d="M24 127Q24 116 36 116H48V151H195V116H207Q219 116 219 127V166H24Z" fill="var(--ac)"/>
      <path d="M49 127H194V150H49Z" fill="var(--tint)"/>
      <path d="M120 129V149" stroke="var(--ac)" stroke-width="2"/>
      <path d="M43 166V179M198 166V179" stroke="var(--fg)" stroke-width="6"/>
      <path d="M68 94L105 101L99 132L62 125Z" fill="var(--card)"/>
      <path d="M140 98L174 92L181 125L147 131Z" fill="var(--ac2)"/>
      <path d="M283 172V88M267 172H299" stroke="var(--fg)" stroke-width="4"/>
      <path d="M266 60H300L311 93H255Z" fill="var(--ac)"/>
      <path d="M75 24H143V63H75Z" fill="var(--card)" stroke="var(--fg)" stroke-width="3"/>
      <path d="M83 55L100 33L113 49L127 35L136 55Z" fill="var(--ac2)"/>
      <path d="M238 183H319M247 183L240 208M310 183L317 208" stroke="var(--fg)" stroke-width="5"/>
    </svg>
    <div style="position:absolute;bottom:-9px;left:0;width:278px;border-bottom:var(--deco)"></div>
    <div style="position:absolute;top:0;left:0;background:var(--fg);color:var(--card);padding:7px 13px;font-size:13px;letter-spacing:1px">BEISPIEL</div>
  </div>
  <div style="position:absolute;top:495px;left:24px;width:332px;font-size:19px;line-height:1.35">
    Was bleibt, was sich ändern lässt und was es ungefähr kostet.
  </div>
  <div style="position:absolute;top:578px;left:24px;right:24px;height:64px;background:var(--ac);color:var(--onac);border-radius:var(--radius);display:flex;align-items:center;gap:15px;padding:0 19px;font-size:19px;font-weight:700">
    <svg width="29" height="25" viewBox="0 0 29 25">
      <path d="M2 7H8L11 3H18L21 7H27V23H2Z" fill="none" stroke="var(--onac)" stroke-width="2"/>
      <circle cx="14.5" cy="14.5" r="5" fill="none" stroke="var(--onac)" stroke-width="2"/>
    </svg>
    Zimmer fotografieren
    <span style="margin-left:auto;font-size:24px">→</span>
  </div>
  <div style="position:absolute;top:662px;left:24px;font-size:15px;color:var(--mute);width:325px">
    Dein Foto wird nur ausgewertet und nicht gespeichert.
    <div style="margin-top:9px;color:var(--fg);font-weight:700">3 Vorschläge kostenlos ausprobieren.</div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:94px;background:var(--fg);color:var(--card);display:flex;justify-content:space-around;font-size:16px">
    <div style="border-top:6px dashed var(--tint);padding:17px 17px 0;font-weight:700;color:var(--tint)">Start</div>
    <div style="padding-top:23px">Meine Räume</div>
    <div style="padding:23px 12px 0">Profil</div>
  </div>
</div>
```

### Startseite – A2 – Der angefangene Raum

Statt bei jedem Öffnen wieder Werkzeuge anzubieten, stellt diese Variante den nächsten konkreten Arbeitsschritt eines vorhandenen Raums vor die Möglichkeit, einen neuen anzulegen.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <div style="position:absolute;top:52px;left:23px;right:23px;display:flex;align-items:center;gap:9px">
    <svg width="40" height="32" viewBox="0 0 42 33">
      <path d="M3 3L12 29L21 10L30 29L39 3" fill="none" stroke="var(--ac)" stroke-width="6"/>
      <path d="M12 3L21 23L30 3" fill="none" stroke="var(--fg)" stroke-width="3"/>
    </svg>
    <b style="font:var(--hw) 26px var(--font-head)">Wohnidee</b>
    <div style="margin-left:auto;display:flex;align-items:center;gap:8px;font-weight:700">
      Menü
      <svg width="24" height="22" viewBox="0 0 24 22">
        <path d="M1 4H23M7 11H23M1 18H17" stroke="var(--fg)" stroke-width="3"/>
      </svg>
    </div>
  </div>
  <div style="position:absolute;top:119px;left:23px;font-size:13px;letter-spacing:2px;font-weight:700;color:var(--ac)">ZU LETZT BEARBEITET</div>
  <div style="position:absolute;top:146px;left:21px;font:var(--hw) 43px/1.1 var(--font-head);letter-spacing:-1px">Wohnzimmer</div>
  <div style="position:absolute;top:213px;left:0;width:250px;height:210px">
    <svg width="250" height="210" viewBox="0 0 250 210">
      <rect width="250" height="210" fill="var(--tint)"/>
      <path d="M0 166H250V210H0Z" fill="var(--ac2)"/>
      <path d="M0 0H68V121H0Z" fill="var(--card)"/>
      <path d="M34 0V121M0 61H68" stroke="var(--fg)" stroke-width="2"/>
      <path d="M99 31H188V80H99Z" fill="var(--card)" stroke="var(--fg)" stroke-width="3"/>
      <path d="M108 70L127 44L143 59L159 41L180 70Z" fill="var(--ac2)"/>
      <path d="M40 148V113Q40 96 58 96H207Q224 96 224 113V151Z" fill="var(--fg)"/>
      <path d="M30 125H49V150H215V125H234V170H30Z" fill="var(--ac)"/>
      <path d="M50 131H214V150H50Z" fill="var(--card)"/>
      <path d="M132 131V150" stroke="var(--fg)" stroke-width="2"/>
      <path d="M47 170V184M216 170V184" stroke="var(--fg)" stroke-width="5"/>
      <path d="M72 107L103 114L97 138L65 132Z" fill="var(--ac2)"/>
      <path d="M6 194H240M6 202H240" stroke="var(--card)" stroke-width="3" stroke-dasharray="15 5"/>
    </svg>
  </div>
  <div style="position:absolute;top:213px;left:250px;right:0;height:210px;background:var(--fg);color:var(--card);padding:18px 14px;box-sizing:border-box">
    <div style="font:var(--hw) 45px/1 var(--font-head)">1<span style="font-size:23px;color:var(--ac2)"> / 4</span></div>
    <div style="font-size:15px;margin:6px 0 18px">erledigt</div>
    <div style="display:flex;gap:5px;height:11px">
      <div style="flex:1;background:var(--tint)"></div>
      <div style="flex:1;border:1px solid var(--ac2)"></div>
      <div style="flex:1;border:1px solid var(--ac2)"></div>
      <div style="flex:1;border:1px solid var(--ac2)"></div>
    </div>
    <div style="margin-top:21px;font-size:14px;color:var(--ac2)">Budget</div>
    <b style="font-size:23px">400 €</b>
  </div>
  <div style="position:absolute;top:423px;left:0;width:250px;border-bottom:var(--deco)"></div>
  <div style="position:absolute;top:463px;left:23px;font-size:14px;color:var(--ac);font-weight:700;letter-spacing:1px">ALS NÄCHSTES</div>
  <div style="position:absolute;top:490px;left:23px;width:332px;font:var(--hw) 29px/1.13 var(--font-head)">Die Sofawand in Puder streichen.</div>
  <div style="position:absolute;top:570px;left:23px;right:23px;display:flex;align-items:center;justify-content:space-between">
    <div style="font-size:17px">Geschätzt <b>45–70 €</b></div>
    <div style="display:flex;gap:3px;height:28px;width:111px">
      <div style="flex:2;background:var(--card);border:1px solid var(--line)"></div>
      <div style="flex:3;background:var(--tint)"></div>
      <div style="flex:2;background:var(--ac2)"></div>
      <div style="flex:1;background:var(--ac)"></div>
      <div style="flex:1;background:var(--fg)"></div>
    </div>
  </div>
  <div style="position:absolute;top:625px;left:23px;right:23px;height:59px;background:var(--ac);color:var(--onac);border-radius:var(--radius);display:flex;align-items:center;justify-content:space-between;padding:0 19px;font-size:19px;font-weight:700">
    Weiter im Fahrplan <span style="font-size:25px">→</span>
  </div>
  <div style="position:absolute;top:714px;left:23px;right:23px;border-top:var(--bw) solid var(--line);padding-top:18px;display:flex;align-items:center;gap:12px">
    <svg width="30" height="30" viewBox="0 0 30 30">
      <path d="M3 3H27V27H3ZM15 8V22M8 15H22" fill="none" stroke="var(--ac)" stroke-width="2.5"/>
    </svg>
    <div><b style="font-size:18px">Neues Zimmer fotografieren</b><div style="font-size:14px;color:var(--mute);margin-top:3px">Noch 2 Vorschläge gratis</div></div>
  </div>
</div>
```

### Stil und Budget – A1 – Die Stoffauswahl

Eine vertikale Auswahl charakteristischer Materialproben verbindet Stil und Budget auf einer Seite, statt nahezu identische Vorschaubilder in einem mehrstufigen Assistenten anzuordnen.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <div style="position:absolute;top:51px;left:23px;right:23px;display:flex;justify-content:space-between;align-items:center">
    <b style="color:var(--ac)">← Foto ändern</b>
    <span>Wohnzimmer</span>
  </div>
  <div style="position:absolute;top:100px;left:22px;font:var(--hw) 39px/1.1 var(--font-head);letter-spacing:-1px">Stil &amp; Budget</div>
  <div style="position:absolute;top:161px;left:24px;font-size:17px">Wie soll sich dein Raum anfühlen?</div>
  <div style="position:absolute;top:202px;left:0;right:23px;height:95px;background:var(--tint);display:flex;align-items:center">
    <svg width="102" height="95" viewBox="0 0 102 95">
      <rect width="102" height="95" fill="var(--ac2)"/>
      <path d="M12 0V95M39 0V95M66 0V95M93 0V95" stroke="var(--card)" stroke-width="14"/>
      <path d="M0 19H102M0 47H102M0 75H102" stroke="var(--fg)" stroke-width="2"/>
      <path d="M0 23H102M0 51H102M0 79H102" stroke="var(--ac)" stroke-width="2" stroke-dasharray="8 3"/>
    </svg>
    <div style="margin-left:16px">
      <b style="font:var(--hw) 24px var(--font-head)">Nordisch</b>
      <div style="font-size:15px;margin-top:4px">Hell, klar, gemütlich</div>
    </div>
    <svg width="25" height="23" viewBox="0 0 25 23" style="margin-left:auto;margin-right:13px">
      <path d="M2 10L10 19L23 3" stroke="var(--ac)" stroke-width="4" fill="none"/>
    </svg>
  </div>
  <div style="position:absolute;top:310px;left:24px;right:24px;height:71px;display:flex;align-items:center;gap:17px;border-bottom:var(--bw) solid var(--line)">
    <svg width="78" height="55" viewBox="0 0 78 55">
      <rect width="78" height="55" fill="var(--fg)"/>
      <path d="M0 0L26 27L0 55M26 0L52 27L26 55M52 0L78 27L52 55" fill="none" stroke="var(--ac2)" stroke-width="8"/>
    </svg>
    <div><b style="font-size:20px">Mid-Century</b><div style="font-size:15px;color:var(--mute)">Grafisch, ausdrucksvoll</div></div>
  </div>
  <div style="position:absolute;top:389px;left:24px;right:24px;height:69px;display:flex;align-items:center;gap:17px">
    <svg width="78" height="55" viewBox="0 0 78 55">
      <rect width="78" height="55" fill="var(--card)"/>
      <path d="M0 7H78M0 18H78M0 29H78M0 40H78M0 51H78" stroke="var(--line)" stroke-width="3"/>
      <path d="M24 0V55M29 0V55" stroke="var(--fg)" stroke-width="2"/>
    </svg>
    <div><b style="font-size:20px">Minimalistisch</b><div style="font-size:15px;color:var(--mute)">Ruhig, wenig Dekoration</div></div>
  </div>
  <div style="position:absolute;top:473px;left:119px;color:var(--ac);font-size:17px;font-weight:700;border-bottom:2px solid var(--ac)">Alle 16 Stile ansehen →</div>
  <div style="position:absolute;top:526px;left:24px;right:24px;border-top:3px solid var(--fg);padding-top:15px">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <b style="font:var(--hw) 24px var(--font-head)">Deine Obergrenze</b>
      <b style="font:var(--hw) 30px var(--font-head);color:var(--ac)">400 €</b>
    </div>
    <div style="display:flex;align-items:center;gap:7px;margin-top:17px;font-weight:700">
      <div style="flex:1;border:1px solid var(--line);text-align:center;padding:12px 0">200 €</div>
      <div style="flex:1;background:var(--fg);color:var(--card);text-align:center;padding:13px 0">400 €</div>
      <div style="flex:1;border:1px solid var(--line);text-align:center;padding:12px 0">800 €</div>
      <div style="flex:1;border:1px solid var(--line);text-align:center;padding:12px 0">Andere</div>
    </div>
    <div style="margin-top:11px;color:var(--mute);font-size:15px">Die Preise im Vorschlag sind Schätzungen.</div>
  </div>
  <div style="position:absolute;top:713px;left:24px;right:24px;height:62px;border-radius:var(--radius);background:var(--ac);color:var(--onac);display:flex;align-items:center;justify-content:space-between;padding:0 18px;font-size:19px;font-weight:700">Vorschlag erstellen <span style="font-size:26px">→</span></div>
  <div style="position:absolute;top:788px;left:24px;color:var(--mute);font-size:14px">Dein erster von 3 kostenlosen Vorschlägen</div>
</div>
```

### Stil und Budget – A2 – Erst der finanzielle Rahmen

Die finanzielle Obergrenze erhält die größte typografische Bedeutung, während jeweils nur ein Stil mit einer eigenen Raumillustration zur Auswahl steht.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <div style="position:absolute;top:0;left:0;right:0;height:310px;background:var(--fg);color:var(--card)">
    <div style="position:absolute;top:52px;left:24px;right:24px;display:flex;justify-content:space-between">
      <b>← Zum Foto</b><span style="color:var(--ac2)">Wohnzimmer</span>
    </div>
    <div style="position:absolute;top:105px;left:24px;font:var(--hw) 26px/1.15 var(--font-head)">Was möchtest du<br>höchstens ausgeben?</div>
    <div style="position:absolute;top:175px;left:21px;font:var(--hw) 70px/1 var(--font-head);letter-spacing:-2px;color:var(--tint)">400 €</div>
    <div style="position:absolute;top:196px;right:25px;border-bottom:2px solid var(--ac2);padding-bottom:4px;font-weight:700">Betrag ändern</div>
    <div style="position:absolute;top:268px;left:24px;right:24px;display:flex;gap:4px;height:10px">
      <div style="flex:2;background:var(--tint)"></div>
      <div style="flex:2;background:var(--tint)"></div>
      <div style="flex:2;border:1px solid var(--ac2)"></div>
      <div style="flex:2;border:1px solid var(--ac2)"></div>
      <div style="flex:2;border:1px solid var(--ac2)"></div>
    </div>
    <div style="position:absolute;top:281px;left:24px;right:24px;display:flex;justify-content:space-between;font-size:13px;color:var(--ac2)"><span>0 €</span><span>1.000 €</span></div>
  </div>
  <div style="position:absolute;top:335px;left:24px;right:24px;display:flex;align-items:baseline;justify-content:space-between">
    <b style="font:var(--hw) 26px var(--font-head)">Dein Wohnstil</b>
    <b style="color:var(--ac)">Alle 16 ansehen</b>
  </div>
  <div style="position:absolute;top:387px;left:24px;width:342px;height:173px;background:var(--ac2)">
    <svg width="342" height="173" viewBox="0 0 342 173">
      <rect width="342" height="173" fill="var(--ac2)"/>
      <rect x="18" y="0" width="89" height="119" fill="var(--card)"/>
      <path d="M62 0V119M18 55H107" stroke="var(--fg)" stroke-width="2"/>
      <path d="M0 127H342V173H0Z" fill="var(--card)"/>
      <path d="M135 124V75Q135 60 152 60H274Q289 60 289 75V124Z" fill="var(--tint)"/>
      <path d="M124 92H141V112H282V92H300V133H124Z" fill="var(--fg)"/>
      <path d="M142 101H280V113H142Z" fill="var(--card)"/>
      <path d="M139 133V143M287 133V143" stroke="var(--fg)" stroke-width="4"/>
      <path d="M156 70L189 77L182 104L149 97Z" fill="var(--ac)"/>
      <path d="M94 147H309L331 169H66Z" fill="var(--tint)"/>
      <path d="M94 154H315M86 161H323" stroke="var(--ac)" stroke-width="2" stroke-dasharray="9 6"/>
      <path d="M69 134V70M56 134H82" stroke="var(--fg)" stroke-width="3"/>
      <path d="M56 44H82L93 74H45Z" fill="var(--ac)"/>
      <path d="M187 14H242V46H187Z" fill="var(--card)" stroke="var(--fg)" stroke-width="2"/>
      <path d="M193 39L208 22L220 34L230 23L237 39Z" fill="var(--ac2)"/>
    </svg>
    <div style="position:absolute;top:0;right:0;background:var(--fg);color:var(--card);padding:7px 12px;font-size:14px">04 / 16</div>
    <div style="position:absolute;left:0;bottom:-6px;width:197px;border-bottom:var(--deco)"></div>
  </div>
  <div style="position:absolute;top:584px;left:24px;right:24px;display:flex;align-items:center;justify-content:space-between">
    <div style="font-size:28px;color:var(--ac);padding:7px 12px 7px 0">←</div>
    <div style="flex:1;padding-left:12px">
      <b style="font:var(--hw) 29px var(--font-head)">Nordisch</b>
      <div style="font-size:15px;color:var(--mute)">Helle Flächen, weiche Stoffe</div>
    </div>
    <div style="font-size:28px;background:var(--tint);padding:7px 13px">→</div>
  </div>
  <div style="position:absolute;top:668px;left:24px;font-size:15px;color:var(--mute)">Die Einrichtungskosten werden geschätzt.</div>
  <div style="position:absolute;top:710px;left:24px;right:24px;background:var(--ac);color:var(--onac);height:62px;border-radius:var(--radius);display:flex;justify-content:space-between;align-items:center;padding:0 18px;font-size:19px;font-weight:700">Vorschlag erstellen <span style="font-size:25px">→</span></div>
  <div style="position:absolute;top:787px;left:24px;font-size:14px">1. Vorschlag kostenlos</div>
</div>
```

### Ergebnis – A1 – Der Einrichtungsbrief

An die Stelle eines bildfüllenden Vorher-nachher-Vergleichs tritt ein lesbarer Einrichtungsbrief mit Bestand, fünf benannten Farben, vier Maßnahmen und nachvollziehbarer Kostenspanne.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <div style="position:absolute;top:50px;left:23px;right:23px;display:flex;justify-content:space-between;align-items:center">
    <b style="color:var(--ac)">← Zurück</b>
    <span style="font-size:14px;letter-spacing:1px">NORDISCH</span>
  </div>
  <div style="position:absolute;top:96px;left:22px;font:var(--hw) 38px/1.04 var(--font-head);letter-spacing:-1px">Mehr Ruhe im<br><i style="color:var(--ac)">Wohnzimmer.</i></div>
  <div style="position:absolute;top:193px;left:24px;right:24px;border-left:5px solid var(--ac2);padding-left:13px;font-size:16px">
    <b>Das bleibt:</b> Sofa, Stehlampe und Couchtisch. Die neue Wandfarbe verbindet alle drei.
  </div>
  <div style="position:absolute;top:263px;left:24px;right:24px">
    <b style="font-size:17px">Deine Farbkarte</b>
    <div style="display:flex;gap:4px;margin-top:10px;height:50px">
      <div style="flex:1;background:var(--card);border:1px solid var(--line)"></div>
      <div style="flex:1;background:var(--tint)"></div>
      <div style="flex:1;background:var(--ac2)"></div>
      <div style="flex:1;background:var(--ac)"></div>
      <div style="flex:1;background:var(--fg)"></div>
    </div>
    <div style="display:flex;gap:4px;margin-top:6px;font-size:13px">
      <span style="flex:1">Kreide</span><span style="flex:1">Puder</span><span style="flex:1">Eisblau</span><span style="flex:1">Himbeere</span><span style="flex:1">Tinte</span>
    </div>
  </div>
  <div style="position:absolute;top:392px;left:24px;right:24px">
    <div style="display:flex;justify-content:space-between;align-items:baseline;border-bottom:2px solid var(--fg);padding-bottom:10px">
      <b style="font:var(--hw) 24px var(--font-head)">Das ändert sich</b>
      <span style="font-size:14px;color:var(--mute)">Schätzung</span>
    </div>
    <div style="display:grid;grid-template-columns:35px 1fr 91px;align-items:center;height:47px;border-bottom:1px solid var(--line)">
      <b style="color:var(--ac);font:var(--hw) 21px var(--font-head)">01</b>
      <span>Sofa ans Fenster rücken</span>
      <b style="text-align:right;font-variant-numeric:tabular-nums">0 €</b>
    </div>
    <div style="display:grid;grid-template-columns:35px 1fr 91px;align-items:center;height:51px;border-bottom:1px solid var(--line)">
      <b style="color:var(--ac);font:var(--hw) 21px var(--font-head)">02</b>
      <span>Sofawand in Puder streichen</span>
      <b style="text-align:right;font-variant-numeric:tabular-nums">45–70 €</b>
    </div>
    <div style="display:grid;grid-template-columns:35px 1fr 91px;align-items:center;height:51px;border-bottom:1px solid var(--line)">
      <b style="color:var(--ac);font:var(--hw) 21px var(--font-head)">03</b>
      <span>Teppich in Eisblau auslegen</span>
      <b style="text-align:right;font-variant-numeric:tabular-nums">120–180 €</b>
    </div>
    <div style="display:grid;grid-template-columns:35px 1fr 91px;align-items:center;height:50px">
      <b style="color:var(--ac);font:var(--hw) 21px var(--font-head)">04</b>
      <span>Zwei Kissen in Himbeere ergänzen</span>
      <b style="text-align:right;font-variant-numeric:tabular-nums">30–50 €</b>
    </div>
  </div>
  <div style="position:absolute;top:650px;left:0;right:0;background:var(--tint);padding:15px 24px">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <b>Gesamt geschätzt</b><b style="font:var(--hw) 27px var(--font-head)">195–300 €</b>
    </div>
    <div style="font-size:14px;margin-top:3px">Dein Budget: 400 € · mindestens 100 € Reserve</div>
  </div>
  <div style="position:absolute;top:749px;left:24px;right:24px;height:59px;border-radius:var(--radius);background:var(--ac);color:var(--onac);display:flex;align-items:center;justify-content:space-between;padding:0 18px;font-size:19px;font-weight:700">In den Fahrplan übernehmen <span style="font-size:24px">→</span></div>
</div>
```

### Ergebnis – A2 – Der Kostenentwurf

Die Kostenspanne wird zum Hauptelement einer Budgetgrafik, während eine kleine Raumskizze und die Farbkarte den Einrichtungsentwurf erklären, ohne ihn als fertiges KI-Foto auszugeben.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <div style="position:absolute;top:0;left:0;right:0;height:270px;background:var(--fg);color:var(--card)">
    <div style="position:absolute;top:51px;left:24px;right:24px;display:flex;justify-content:space-between">
      <b>← Zurück</b><span style="color:var(--ac2)">Wohnzimmer</span>
    </div>
    <div style="position:absolute;top:96px;left:24px;font-size:17px">Das kostet dein Vorschlag ungefähr</div>
    <div style="position:absolute;top:123px;left:21px;font:var(--hw) 50px/1.1 var(--font-head);color:var(--tint);letter-spacing:-1.5px">195–300 €</div>
    <div style="position:absolute;top:197px;left:24px;right:24px">
      <div style="height:19px;display:flex;position:relative">
        <div style="width:48.75%;background:var(--ac2)"></div>
        <div style="width:26.25%;background:var(--tint)"></div>
        <div style="width:25%;border:1px solid var(--ac2);box-sizing:border-box"></div>
        <div style="position:absolute;left:75%;top:-7px;height:33px;border-left:3px solid var(--card)"></div>
      </div>
      <div style="display:flex;justify-content:space-between;margin-top:10px;font-size:14px">
        <span>0 €</span><span style="color:var(--ac2)">Budget: 400 €</span>
      </div>
    </div>
  </div>
  <div style="position:absolute;top:282px;left:24px;right:24px;display:flex;gap:17px;font-size:13px;align-items:center">
    <span style="display:flex;gap:6px;align-items:center"><span style="width:13px;height:13px;background:var(--ac2)"></span>ab 195 €</span>
    <span style="display:flex;gap:6px;align-items:center"><span style="width:13px;height:13px;background:var(--tint)"></span>bis 300 €</span>
    <span style="margin-left:auto;font-weight:700">100 € Reserve</span>
  </div>
  <div style="position:absolute;top:327px;left:24px;width:134px;height:119px">
    <svg width="134" height="119" viewBox="0 0 134 119">
      <rect width="134" height="119" fill="var(--tint)"/>
      <rect x="10" y="0" width="43" height="62" fill="var(--card)"/>
      <path d="M31 0V62M10 32H53" stroke="var(--fg)" stroke-width="2"/>
      <path d="M0 90H134V119H0Z" fill="var(--card)"/>
      <path d="M15 78V59Q15 50 24 50H94Q104 50 104 59V78Z" fill="var(--fg)"/>
      <path d="M10 64H21V78H98V64H109V89H10Z" fill="var(--ac)"/>
      <path d="M22 69H97V78H22Z" fill="var(--card)"/>
      <path d="M35 53L51 57L48 71L32 67Z" fill="var(--ac2)"/>
      <path d="M20 89V96M99 89V96" stroke="var(--fg)" stroke-width="3"/>
      <path d="M18 98H110L129 116H0Z" fill="var(--ac2)"/>
      <path d="M119 87V39" stroke="var(--fg)" stroke-width="3"/>
      <path d="M111 24H127L132 42H106Z" fill="var(--ac)"/>
    </svg>
    <div style="position:absolute;bottom:-6px;left:0;width:95px;border-bottom:var(--deco)"></div>
  </div>
  <div style="position:absolute;top:322px;left:176px;width:192px">
    <b style="font:var(--hw) 25px var(--font-head)">Nordisch</b>
    <div style="margin-top:6px;font-size:16px"><b>Behalten:</b> Sofa, Lampe und Couchtisch.</div>
    <div style="display:flex;height:24px;gap:3px;margin-top:12px">
      <div title="Kreide" style="flex:1;background:var(--card);border:1px solid var(--line)"></div>
      <div title="Puder" style="flex:1.5;background:var(--tint)"></div>
      <div title="Eisblau" style="flex:1;background:var(--ac2)"></div>
      <div title="Himbeere" style="flex:0.7;background:var(--ac)"></div>
      <div title="Tinte" style="flex:0.7;background:var(--fg)"></div>
    </div>
    <div style="font-size:14px;color:var(--ac);font-weight:700;margin-top:6px">5 Farben ansehen →</div>
  </div>
  <div style="position:absolute;top:479px;left:24px;right:24px">
    <b style="font:var(--hw) 24px var(--font-head)">Vier Veränderungen</b>
    <div style="margin-top:14px;display:grid;grid-template-columns:28px 1fr 96px;gap:0 4px;align-items:center;font-size:16px">
      <b style="color:var(--ac)">1.</b><span>Sofa umstellen</span><b style="text-align:right">0 €</b>
      <div></div><div style="height:3px;background:var(--line);margin:8px 0 12px;width:3px"></div><div></div>
      <b style="color:var(--ac)">2.</b><span>Wand in Puder streichen</span><b style="text-align:right">45–70 €</b>
      <div></div><div style="height:5px;background:var(--ac2);margin:8px 0 12px;width:38.89%"></div><div></div>
      <b style="color:var(--ac)">3.</b><span>Eisblauen Teppich kaufen</span><b style="text-align:right">120–180 €</b>
      <div></div><div style="height:5px;background:var(--ac);margin:8px 0 12px;width:100%"></div><div></div>
      <b style="color:var(--ac)">4.</b><span>Zwei Kissen ergänzen</span><b style="text-align:right">30–50 €</b>
      <div></div><div style="height:5px;background:var(--ac2);margin:8px 0 12px;width:27.78%"></div><div></div>
    </div>
    <div style="font-size:13px;color:var(--mute)">Balken: jeweils oberer Schätzpreis</div>
  </div>
  <div style="position:absolute;top:737px;left:24px;right:24px;height:63px;border-radius:var(--radius);background:var(--ac);color:var(--onac);display:flex;align-items:center;justify-content:space-between;padding:0 19px;font-size:19px;font-weight:700">Fahrplan anlegen <span style="font-size:25px">→</span></div>
</div>
```

### Menüleiste – A1 – Der gewebte Seitenfuß

Drei beschriftete Ziele mit eigens gezeichneten Möbel- und Stoffzeichen ersetzen die vier gleich gewichteten Werkzeug-, Erstellen-, Entdecken- und Profilreiter des Marktführers.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <div style="position:absolute;top:52px;left:24px;right:24px;display:flex;justify-content:space-between;align-items:center">
    <svg width="40" height="32" viewBox="0 0 42 33">
      <path d="M3 3L12 29L21 10L30 29L39 3" fill="none" stroke="var(--ac)" stroke-width="6"/>
      <path d="M12 3L21 23L30 3" fill="none" stroke="var(--fg)" stroke-width="3"/>
    </svg>
    <b style="color:var(--ac)">+ Raum anlegen</b>
  </div>
  <div style="position:absolute;top:119px;left:22px;font:var(--hw) 40px/1.1 var(--font-head);letter-spacing:-1px">Meine Räume</div>
  <div style="position:absolute;top:186px;left:24px;right:24px;border-top:3px solid var(--fg);padding-top:17px">
    <div style="font-size:14px;letter-spacing:1.3px;color:var(--ac);font-weight:700">WEITERMACHEN</div>
    <div style="margin-top:8px;font:var(--hw) 29px var(--font-head)">Wohnzimmer</div>
    <div style="margin-top:11px">1 von 4 Schritten erledigt</div>
    <div style="display:flex;gap:6px;margin-top:14px;height:15px">
      <div style="flex:1;background:var(--ac)"></div>
      <div style="flex:1;background:var(--tint)"></div>
      <div style="flex:1;background:var(--tint)"></div>
      <div style="flex:1;background:var(--tint)"></div>
    </div>
  </div>
  <div style="position:absolute;top:355px;left:24px;right:0;background:var(--ac2);height:156px;padding:21px;box-sizing:border-box">
    <div style="font-size:15px;font-weight:700">Schritt 2 · 45–70 € geschätzt</div>
    <div style="font:var(--hw) 24px/1.15 var(--font-head);margin-top:8px;width:250px">Die Sofawand in Puder streichen.</div>
    <div style="margin-top:13px;font-weight:700">Zum Fahrplan →</div>
    <svg width="62" height="113" viewBox="0 0 62 113" style="position:absolute;right:13px;bottom:12px">
      <path d="M7 3H55V34H7Z" fill="var(--tint)" stroke="var(--fg)" stroke-width="3"/>
      <path d="M55 19H60V53H31V79" stroke="var(--fg)" stroke-width="3" fill="none"/>
      <path d="M23 75H39V110H23Z" fill="var(--ac)"/>
    </svg>
  </div>
  <div style="position:absolute;top:552px;left:24px;right:24px;border-top:1px solid var(--line);padding-top:17px;display:flex;align-items:center;justify-content:space-between">
    <div><b style="font:var(--hw) 25px var(--font-head)">Schlafzimmer</b><div style="margin-top:7px">2 von 5 Schritten erledigt</div></div>
    <span style="font-size:27px;color:var(--ac)">→</span>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:127px;background:var(--fg);color:var(--card);display:grid;grid-template-columns:104px 177px 109px">
    <div style="display:flex;flex-direction:column;align-items:center;gap:7px;padding-top:23px">
      <svg width="32" height="28" viewBox="0 0 32 28">
        <path d="M2 2L9 25L16 10L23 25L30 2" stroke="var(--card)" stroke-width="4" fill="none"/>
        <path d="M9 2L16 18L23 2" stroke="var(--ac2)" stroke-width="2" fill="none"/>
      </svg>
      <span style="font-size:16px">Start</span>
    </div>
    <div style="background:var(--tint);color:var(--fg);margin-bottom:28px;display:flex;flex-direction:column;align-items:center;gap:7px;padding-top:17px;border-top:var(--deco)">
      <svg width="37" height="28" viewBox="0 0 37 28">
        <path d="M6 15V7Q6 3 10 3H27Q31 3 31 7V15M2 12H8V18H29V12H35V23H2ZM7 23V27M30 23V27M18.5 12V18" stroke="var(--fg)" stroke-width="2.5" fill="none"/>
      </svg>
      <b style="font-size:17px">Meine Räume</b>
    </div>
    <div style="display:flex;flex-direction:column;align-items:center;gap:7px;padding-top:23px">
      <svg width="30" height="28" viewBox="0 0 30 28">
        <path d="M3 4H27M3 14H27M3 24H27" stroke="var(--card)" stroke-width="2.5"/>
        <path d="M8 0V8M21 10V18M12 20V28" stroke="var(--ac2)" stroke-width="6"/>
      </svg>
      <span style="font-size:16px">Profil</span>
    </div>
  </div>
</div>
```

### Menüleiste – A2 – Das ausklappbare Stoffregister

Ein geöffnetes typografisches Register mit direktem Rücksprung in den zuletzt bearbeiteten Fahrplan ersetzt die permanent sichtbare untere Werkzeugnavigation.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <div style="position:absolute;inset:0;background:var(--fg);color:var(--card)">
    <div style="position:absolute;top:52px;left:24px;right:24px;display:flex;align-items:center;gap:10px">
      <svg width="40" height="32" viewBox="0 0 42 33">
        <path d="M3 3L12 29L21 10L30 29L39 3" fill="none" stroke="var(--tint)" stroke-width="6"/>
        <path d="M12 3L21 23L30 3" fill="none" stroke="var(--ac2)" stroke-width="3"/>
      </svg>
      <b style="font:var(--hw) 25px var(--font-head)">Wohnidee</b>
      <div style="margin-left:auto;display:flex;gap:9px;align-items:center">
        Schließen
        <svg width="21" height="21" viewBox="0 0 21 21">
          <path d="M2 2L19 19M19 2L2 19" stroke="var(--card)" stroke-width="2.5"/>
        </svg>
      </div>
    </div>
    <div style="position:absolute;top:140px;left:24px;font-size:14px;letter-spacing:2px;color:var(--ac2)">MENÜ</div>
    <div style="position:absolute;top:179px;left:24px;right:24px;display:flex;align-items:baseline;gap:23px">
      <span style="font-size:15px;color:var(--tint)">01</span>
      <b style="font:var(--hw) 42px var(--font-head)">Start</b>
    </div>
    <div style="position:absolute;top:253px;left:0;right:17px;height:98px;background:var(--tint);color:var(--fg);display:flex;gap:22px;align-items:center;padding-left:24px">
      <span style="font-size:15px;color:var(--ac)">02</span>
      <b style="font:var(--hw) 37px var(--font-head);letter-spacing:-1px">Meine Räume</b>
      <div style="position:absolute;bottom:-6px;left:0;width:223px;border-bottom:6px dashed var(--tint)"></div>
    </div>
    <div style="position:absolute;top:383px;left:24px;right:24px;display:flex;align-items:baseline;gap:23px">
      <span style="font-size:15px;color:var(--tint)">03</span>
      <b style="font:var(--hw) 42px var(--font-head)">Profil</b>
    </div>
    <div style="position:absolute;top:478px;left:24px;right:24px;border-top:1px solid var(--mute);padding-top:20px">
      <div style="color:var(--ac2);font-size:14px;letter-spacing:1.5px">DIREKT WEITER</div>
      <div style="font:var(--hw) 27px var(--font-head);margin-top:13px">Wohnzimmer</div>
      <div style="margin-top:6px">Schritt 2: Sofawand streichen</div>
      <div style="display:flex;gap:5px;height:10px;margin:19px 0 12px">
        <div style="flex:1;background:var(--tint)"></div>
        <div style="flex:1;border:1px solid var(--ac2)"></div>
        <div style="flex:1;border:1px solid var(--ac2)"></div>
        <div style="flex:1;border:1px solid var(--ac2)"></div>
      </div>
      <div style="display:flex;align-items:center;justify-content:space-between"><span style="font-size:15px;color:var(--ac2)">1 von 4 erledigt</span><b style="font-size:18px">Zum Fahrplan →</b></div>
    </div>
    <div style="position:absolute;top:707px;left:24px;right:24px;height:62px;background:var(--card);color:var(--fg);display:flex;align-items:center;gap:15px;padding:0 18px;border-radius:var(--radius);font-size:18px;font-weight:700">
      <svg width="28" height="25" viewBox="0 0 28 25">
        <path d="M2 7H8L11 3H17L20 7H26V23H2Z" fill="none" stroke="var(--ac)" stroke-width="2"/>
        <circle cx="14" cy="14" r="5" fill="none" stroke="var(--ac)" stroke-width="2"/>
      </svg>
      Neues Zimmer aufnehmen
    </div>
    <div style="position:absolute;top:790px;left:24px;color:var(--ac2);font-size:14px">Deine Räume bleiben auf diesem iPhone.</div>
  </div>
</div>
```

### Meine Räume – A1 – Das Zimmerbuch

Statt einer Galerie austauschbarer Ergebnisbilder zeigt ein hierarchisches Zimmerbuch den aktuellen Arbeitsschritt, den Fortschritt und die geplanten Kosten jedes Raums.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <div style="position:absolute;top:54px;left:24px;right:24px;display:flex;justify-content:space-between;align-items:center">
    <div style="font-size:14px;font-weight:700;letter-spacing:1px;color:var(--ac)">3 RÄUME</div>
    <b style="color:var(--ac);font-size:17px">+ Neuer Raum</b>
  </div>
  <div style="position:absolute;top:99px;left:22px;font:var(--hw) 40px/1.1 var(--font-head);letter-spacing:-1px">Meine Räume</div>
  <div style="position:absolute;top:169px;left:0;right:24px;background:var(--fg);color:var(--card);height:239px;box-sizing:border-box;padding:18px 20px 18px 24px">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <b style="font:var(--hw) 28px var(--font-head)">Wohnzimmer</b>
      <span style="font-size:15px;color:var(--ac2)">Nordisch</span>
    </div>
    <div style="display:flex;gap:6px;margin-top:18px;height:13px">
      <div style="flex:1;background:var(--tint)"></div>
      <div style="flex:1;border:1px solid var(--ac2)"></div>
      <div style="flex:1;border:1px solid var(--ac2)"></div>
      <div style="flex:1;border:1px solid var(--ac2)"></div>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:8px;font-size:15px">
      <span>1 von 4 erledigt</span><span style="color:var(--ac2)">Budget 400 €</span>
    </div>
    <div style="margin-top:18px;display:flex;align-items:baseline;justify-content:space-between">
      <span style="font-size:15px">Plan geschätzt</span>
      <b style="font:var(--hw) 24px var(--font-head)">195–300 €</b>
    </div>
    <div style="border-top:1px solid var(--mute);margin-top:13px;padding-top:13px;display:flex;justify-content:space-between;align-items:center">
      <div style="color:var(--tint);font-size:17px;font-weight:700">Sofawand streichen</div>
      <span style="font-size:23px">→</span>
    </div>
    <div style="position:absolute;bottom:-6px;left:0;width:177px;border-bottom:var(--deco)"></div>
  </div>
  <div style="position:absolute;top:445px;left:24px;right:24px">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:var(--hw) 25px var(--font-head)">Schlafzimmer</b>
      <b style="font-size:22px;color:var(--ac)">→</b>
    </div>
    <div style="display:flex;gap:4px;height:10px;margin-top:12px">
      <div style="flex:1;background:var(--ac)"></div>
      <div style="flex:1;background:var(--ac)"></div>
      <div style="flex:1;background:var(--line)"></div>
      <div style="flex:1;background:var(--line)"></div>
      <div style="flex:1;background:var(--line)"></div>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:9px;font-size:15px"><span>2 von 5 erledigt</span><span>Budget <b>600 €</b></span></div>
    <div style="margin-top:6px;color:var(--mute);font-size:15px">Plan geschätzt: 320–490 €</div>
  </div>
  <div style="position:absolute;top:585px;left:24px;right:24px;border-top:1px solid var(--line);padding-top:17px">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:var(--hw) 25px var(--font-head)">Flur</b>
      <b style="font-size:22px;color:var(--ac)">→</b>
    </div>
    <div style="display:flex;gap:4px;height:10px;margin-top:12px">
      <div style="flex:1;background:var(--ac)"></div>
      <div style="flex:1;background:var(--ac)"></div>
      <div style="flex:1;background:var(--ac)"></div>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:9px;font-size:15px"><b style="color:var(--ac)">3 von 3 erledigt</b><span>Budget <b>150 €</b></span></div>
    <div style="margin-top:6px;color:var(--mute);font-size:15px">Plan geschätzt: 65–110 €</div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:94px;background:var(--fg);color:var(--card);display:flex;justify-content:space-around;font-size:16px">
    <div style="padding:23px 12px 0">Start</div>
    <div style="border-top:6px dashed var(--tint);padding:17px 12px 0;font-weight:700;color:var(--tint)">Meine Räume</div>
    <div style="padding:23px 12px 0">Profil</div>
  </div>
</div>
```

### Meine Räume – A2 – Der Budgetvergleich

Eine gemeinsame Euro-Skala macht die unterschiedlichen finanziellen Rahmen der Räume vergleichbar, statt gespeicherte Bilder in gleich großen Quadraten zu sammeln.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <div style="position:absolute;top:52px;left:24px;right:24px;display:flex;justify-content:space-between;align-items:center">
    <b style="font:var(--hw) 22px var(--font-head)">Wohnidee</b>
    <div style="display:flex;gap:8px;align-items:center;font-weight:700">Menü
      <svg width="24" height="22" viewBox="0 0 24 22"><path d="M1 4H23M7 11H23M1 18H17" stroke="var(--fg)" stroke-width="3"/></svg>
    </div>
  </div>
  <div style="position:absolute;top:106px;left:22px;font:var(--hw) 39px/1.1 var(--font-head);letter-spacing:-1px">Meine Räume</div>
  <div style="position:absolute;top:166px;left:0;right:0;background:var(--tint);padding:18px 24px 20px">
    <div style="font-size:15px;font-weight:700">Alle drei Pläne zusammen</div>
    <div style="font:var(--hw) 39px/1.2 var(--font-head);margin-top:4px">580–900 €</div>
    <div style="display:flex;justify-content:space-between;margin-top:6px;font-size:15px"><span>Geschätzte Kosten</span><b>Budget 1.150 €</b></div>
  </div>
  <div style="position:absolute;top:310px;left:24px;right:24px">
    <div style="display:flex;align-items:center;gap:8px;font-size:14px">
      <span style="width:20px;height:12px;background:var(--ac)"></span> Plan bis
      <span style="margin-left:12px;width:3px;height:19px;background:var(--fg)"></span> Budget
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:14px;font-size:13px;color:var(--mute)">
      <span>0 €</span><span>200 €</span><span>400 €</span><span>600 €</span>
    </div>
    <div style="height:6px;border-top:1px solid var(--line);display:flex;justify-content:space-between">
      <i style="border-left:1px solid var(--line)"></i><i style="border-left:1px solid var(--line)"></i><i style="border-left:1px solid var(--line)"></i><i style="border-left:1px solid var(--line)"></i>
    </div>
  </div>
  <div style="position:absolute;top:394px;left:24px;right:24px">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <b style="font:var(--hw) 23px var(--font-head)">Wohnzimmer</b>
      <b style="color:var(--ac)">1 / 4 erledigt →</b>
    </div>
    <div style="position:relative;margin-top:11px;height:17px;background:var(--line)">
      <div style="width:50%;height:100%;background:var(--ac)"></div>
      <div style="position:absolute;top:-5px;left:66.67%;height:27px;border-left:3px solid var(--fg)"></div>
    </div>
    <div style="margin-top:9px;display:flex;justify-content:space-between;font-size:15px"><span>195–300 €</span><span>Budget 400 €</span></div>
  </div>
  <div style="position:absolute;top:501px;left:24px;right:24px">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <b style="font:var(--hw) 23px var(--font-head)">Schlafzimmer</b>
      <b style="color:var(--ac)">2 / 5 erledigt →</b>
    </div>
    <div style="position:relative;margin-top:11px;height:17px;background:var(--line)">
      <div style="width:81.67%;height:100%;background:var(--ac)"></div>
      <div style="position:absolute;top:-5px;right:0;height:27px;border-left:3px solid var(--fg)"></div>
    </div>
    <div style="margin-top:9px;display:flex;justify-content:space-between;font-size:15px"><span>320–490 €</span><span>Budget 600 €</span></div>
  </div>
  <div style="position:absolute;top:608px;left:24px;right:24px">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <b style="font:var(--hw) 23px var(--font-head)">Flur</b>
      <b style="color:var(--ac)">3 / 3 erledigt →</b>
    </div>
    <div style="position:relative;margin-top:11px;height:17px;background:var(--line)">
      <div style="width:18.33%;height:100%;background:var(--ac)"></div>
      <div style="position:absolute;top:-5px;left:25%;height:27px;border-left:3px solid var(--fg)"></div>
    </div>
    <div style="margin-top:9px;display:flex;justify-content:space-between;font-size:15px"><span>65–110 €</span><span>Budget 150 €</span></div>
  </div>
  <div style="position:absolute;top:731px;left:24px;right:24px;height:62px;background:var(--fg);color:var(--card);border-radius:var(--radius);padding:0 19px;display:flex;align-items:center;justify-content:space-between;font-size:19px;font-weight:700">
    Weiteren Raum anlegen <span style="font-size:28px;color:var(--tint)">+</span>
  </div>
</div>
```

### Fahrplan – A1 – Die abhakbare Arbeitsfolge

Wo der Marktführer sein erzeugtes Bild bereits als fertiges Ergebnis behandelt, beginnt hier die eigentliche Umsetzung mit einer nach Kosten und Reihenfolge gegliederten Arbeitsliste.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <div style="position:absolute;top:51px;left:24px;right:24px;display:flex;justify-content:space-between;align-items:center">
    <b style="color:var(--ac)">← Meine Räume</b>
    <span style="font-size:15px">Wohnzimmer</span>
  </div>
  <div style="position:absolute;top:99px;left:22px;font:var(--hw) 40px/1.1 var(--font-head);letter-spacing:-1px">Dein Fahrplan</div>
  <div style="position:absolute;top:165px;left:24px;right:24px;display:flex;justify-content:space-between;align-items:baseline">
    <b style="font-size:18px">1 von 4 erledigt</b>
    <span style="color:var(--mute);font-size:15px">Noch drei Schritte</span>
  </div>
  <div style="position:absolute;top:202px;left:24px;right:24px;display:flex;gap:6px;height:16px">
    <div style="flex:1;background:var(--ac)"></div>
    <div style="flex:1;background:var(--tint)"></div>
    <div style="flex:1;background:var(--tint)"></div>
    <div style="flex:1;background:var(--tint)"></div>
  </div>
  <div style="position:absolute;top:251px;left:24px;right:24px;display:flex;align-items:center;gap:15px">
    <svg width="30" height="30" viewBox="0 0 30 30">
      <path d="M2 2H28V28H2Z" fill="var(--fg)"/>
      <path d="M7 14L13 21L24 8" fill="none" stroke="var(--card)" stroke-width="3"/>
    </svg>
    <div style="flex:1;color:var(--mute)">
      <div style="font-size:14px">01 · Erledigt</div>
      <div style="font-size:17px;text-decoration:line-through">Sofa ans Fenster rücken</div>
    </div>
    <b>0 €</b>
  </div>
  <div style="position:absolute;top:319px;left:0;right:0;height:183px;background:var(--tint);box-sizing:border-box;padding:18px 24px">
    <div style="display:flex;gap:15px;align-items:flex-start">
      <svg width="30" height="30" viewBox="0 0 30 30" style="flex-shrink:0;margin-top:3px">
        <path d="M2 2H28V28H2Z" fill="var(--card)" stroke="var(--ac)" stroke-width="3"/>
      </svg>
      <div style="flex:1">
        <div style="font-size:14px;font-weight:700;color:var(--ac);letter-spacing:1px">02 · ALS NÄCHSTES</div>
        <div style="font:var(--hw) 23px/1.15 var(--font-head);margin-top:6px">Sofawand in Puder streichen</div>
        <div style="margin-top:9px;font-size:15px">Erst eine kleine Fläche testen und bei Tageslicht ansehen.</div>
        <div style="display:flex;justify-content:space-between;align-items:center;margin-top:10px">
          <b>45–70 €</b><b style="font-size:15px;color:var(--ac)">Details →</b>
        </div>
      </div>
    </div>
  </div>
  <div style="position:absolute;top:527px;left:24px;right:24px;display:flex;gap:15px;align-items:center;border-bottom:1px solid var(--line);padding-bottom:19px">
    <svg width="30" height="30" viewBox="0 0 30 30" style="flex-shrink:0">
      <path d="M2 2H28V28H2Z" fill="none" stroke="var(--fg)" stroke-width="2"/>
    </svg>
    <div style="flex:1"><div style="font-size:14px;color:var(--mute)">03</div><b style="font-size:17px">Teppich in Eisblau auslegen</b></div>
    <b style="white-space:nowrap">120–180 €</b>
  </div>
  <div style="position:absolute;top:620px;left:24px;right:24px;display:flex;gap:15px;align-items:center">
    <svg width="30" height="30" viewBox="0 0 30 30" style="flex-shrink:0">
      <path d="M2 2H28V28H2Z" fill="none" stroke="var(--fg)" stroke-width="2"/>
    </svg>
    <div style="flex:1"><div style="font-size:14px;color:var(--mute)">04</div><b style="font-size:17px">Zwei Kissen in Himbeere ergänzen</b></div>
    <b style="white-space:nowrap">30–50 €</b>
  </div>
  <div style="position:absolute;top:715px;left:24px;right:24px;border-top:3px solid var(--fg);padding-top:14px">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:17px">Plan gesamt</b><b style="font:var(--hw) 25px var(--font-head)">195–300 €</b>
    </div>
    <div style="font-size:14px;color:var(--mute);margin-top:5px">Schätzung · Dein Budget beträgt 400 €.</div>
    <div style="font-size:15px;color:var(--ac);font-weight:700;margin-top:10px">Farbkarte und Vorschlag ansehen →</div>
  </div>
</div>
```

### Fahrplan – A2 – Ein Schritt nach dem anderen

Anstelle einer Abschlussseite mit Speichern- und Teilen-Knöpfen erhält die aktuelle Aufgabe eine eigene Arbeitsansicht mit Materialhinweis, Farbmuster und eindeutiger Erledigt-Handlung.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <div style="position:absolute;top:51px;left:24px;right:24px;display:flex;align-items:center;justify-content:space-between">
    <b style="color:var(--ac)">← Wohnzimmer</b><b>Alle Schritte</b>
  </div>
  <div style="position:absolute;top:104px;left:24px;right:24px;display:flex;align-items:flex-start;gap:5px">
    <div style="flex:1">
      <div style="height:10px;background:var(--fg)"></div>
      <div style="font-size:14px;margin-top:7px;font-weight:700">1 · fertig</div>
    </div>
    <div style="flex:1.6">
      <div style="height:10px;background:var(--ac)"></div>
      <div style="font-size:14px;margin-top:7px;color:var(--ac);font-weight:700">2 · jetzt</div>
    </div>
    <div style="flex:1">
      <div style="height:10px;background:var(--line)"></div>
      <div style="font-size:14px;margin-top:7px">3</div>
    </div>
    <div style="flex:1">
      <div style="height:10px;background:var(--line)"></div>
      <div style="font-size:14px;margin-top:7px">4</div>
    </div>
  </div>
  <div style="position:absolute;top:170px;left:0;right:0;background:var(--tint);height:218px">
    <div style="position:absolute;top:21px;left:23px;color:var(--ac);font-size:14px;letter-spacing:1.5px;font-weight:700">SCHRITT 2 VON 4</div>
    <div style="position:absolute;top:53px;left:22px;width:245px;font:var(--hw) 34px/1.07 var(--font-head);letter-spacing:-0.7px">Die Wand hinter dem Sofa streichen.</div>
    <div style="position:absolute;bottom:17px;left:24px;font-size:17px"><b>45–70 €</b> geschätzt</div>
    <svg width="112" height="195" viewBox="0 0 112 195" style="position:absolute;right:0;bottom:0">
      <path d="M16 12H99V53H16Z" fill="var(--ac)" stroke="var(--fg)" stroke-width="3"/>
      <path d="M24 14V51M35 14V51M46 14V51M57 14V51M68 14V51M79 14V51M90 14V51" stroke="var(--tint)" stroke-width="2"/>
      <path d="M99 32H107V78H57V121" stroke="var(--fg)" stroke-width="4" fill="none"/>
      <path d="M45 110H69V180L57 191L45 180Z" fill="var(--fg)"/>
      <path d="M57 120V173" stroke="var(--ac2)" stroke-width="4"/>
    </svg>
    <div style="position:absolute;left:0;bottom:-6px;width:190px;border-bottom:var(--deco)"></div>
  </div>
  <div style="position:absolute;top:423px;left:24px;right:24px;display:flex;align-items:center;gap:16px">
    <div style="width:70px;height:64px;background:var(--tint);border:1px solid var(--line)"></div>
    <div style="flex:1">
      <div style="font-size:14px;color:var(--mute)">Farbton aus deinem Vorschlag</div>
      <b style="font:var(--hw) 26px var(--font-head)">Puder</b>
    </div>
    <span style="font-size:24px;color:var(--ac)">→</span>
  </div>
  <div style="position:absolute;top:520px;left:24px;right:24px">
    <b style="font-size:19px">Bevor du loslegst</b>
    <div style="font-size:17px;line-height:1.4;margin-top:9px">Nimm eine kleine Farbprobe mit nach Hause. Prüfe sie morgens und abends direkt neben dem Sofa.</div>
    <div style="font-size:15px;color:var(--mute);margin-top:10px">Ein Bildschirm zeigt Farbe nicht verbindlich an.</div>
  </div>
  <div style="position:absolute;top:671px;left:24px;right:24px;height:64px;background:var(--ac);color:var(--onac);border-radius:var(--radius);display:flex;align-items:center;gap:15px;padding:0 18px;font-size:19px;font-weight:700">
    <svg width="28" height="28" viewBox="0 0 28 28">
      <path d="M2 2H26V26H2Z" fill="none" stroke="var(--onac)" stroke-width="2"/>
      <path d="M6 13L12 20L23 7" fill="none" stroke="var(--onac)" stroke-width="3"/>
    </svg>
    Als erledigt markieren
  </div>
  <div style="position:absolute;top:761px;left:24px;right:24px;display:flex;align-items:center;justify-content:space-between">
    <div><div style="font-size:14px;color:var(--mute)">Danach · Schritt 3</div><b style="font-size:17px">Teppich in Eisblau auswählen</b></div>
    <span style="font-size:25px;color:var(--ac)">→</span>
  </div>
</div>
```

### Profil – A1 – Das persönliche Kontingent

Statt eines pauschalen PRO-Banners zeigt das Profil zuerst den tatsächlich verbleibenden Gratisumfang und stellt anschließend beide Abopreise gleich verständlich gegenüber.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <div style="position:absolute;top:53px;left:24px;right:24px;display:flex;align-items:center;justify-content:space-between">
    <svg width="38" height="30" viewBox="0 0 42 33">
      <path d="M3 3L12 29L21 10L30 29L39 3" fill="none" stroke="var(--ac)" stroke-width="6"/>
      <path d="M12 3L21 23L30 3" fill="none" stroke="var(--fg)" stroke-width="3"/>
    </svg>
    <span style="font-size:15px;color:var(--mute)">Wohnidee</span>
  </div>
  <div style="position:absolute;top:100px;left:22px;font:var(--hw) 40px/1.1 var(--font-head)">Profil</div>
  <div style="position:absolute;top:164px;left:0;right:24px;height:126px;background:var(--ac2);padding:16px 20px 16px 24px;box-sizing:border-box">
    <div style="display:flex;align-items:baseline;gap:12px">
      <b style="font:var(--hw) 40px/1 var(--font-head)">2 von 3</b>
      <b style="font-size:17px">noch gratis</b>
    </div>
    <div style="display:flex;gap:7px;height:16px;margin-top:13px">
      <div style="flex:1;background:var(--fg)"></div>
      <div style="flex:1;background:var(--card)"></div>
      <div style="flex:1;background:var(--card)"></div>
    </div>
    <div style="margin-top:7px;font-size:14px">1 Vorschlag verwendet · kein aktives Abo</div>
  </div>
  <div style="position:absolute;top:318px;left:24px;right:24px">
    <b style="font:var(--hw) 25px var(--font-head)">Wohnidee im Abo</b>
    <div style="display:grid;grid-template-columns:1.15fr 1fr;gap:16px;margin-top:14px">
      <div style="border-top:4px solid var(--ac);padding-top:9px">
        <b style="font:var(--hw) 27px var(--font-head);color:var(--ac)">29,99 €</b>
        <div style="font-size:16px">pro Jahr</div>
      </div>
      <div style="border-top:2px solid var(--fg);padding-top:11px">
        <b style="font:var(--hw) 27px var(--font-head)">5,99 €</b>
        <div style="font-size:16px">pro Monat</div>
      </div>
    </div>
    <div style="margin-top:15px;display:flex;align-items:center;justify-content:space-between;background:var(--ac);color:var(--onac);padding:13px 16px;border-radius:var(--radius);font-weight:700;font-size:17px">
      Abo-Details ansehen <span style="font-size:20px">→</span>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:13px;font-size:15px;color:var(--ac);font-weight:700">
      <span>Käufe wiederherstellen</span><span>Abo verwalten</span>
    </div>
  </div>
  <div style="position:absolute;top:551px;left:24px;right:24px;border-top:1px solid var(--line);padding-top:15px;display:flex;justify-content:space-between;align-items:center">
    <b style="font-size:17px">Sprache</b>
    <span>Deutsch · 8 Sprachen <b style="color:var(--ac)">→</b></span>
  </div>
  <div style="position:absolute;top:611px;left:24px;right:24px">
    <div style="display:flex;align-items:center;gap:9px">
      <svg width="23" height="24" viewBox="0 0 23 24">
        <path d="M3 9H20V22H3ZM7 9V6Q7 2 11.5 2Q16 2 16 6V9M11.5 13V18" stroke="var(--fg)" stroke-width="2" fill="none"/>
      </svg>
      <b style="font-size:17px">Deine Daten</b>
    </div>
    <div style="margin-top:7px;font-size:15px;line-height:1.35">Fotos werden nur ausgewertet, nicht gespeichert. Deine Räume bleiben auf dem iPhone.</div>
    <div style="display:flex;gap:18px;margin-top:12px;font-size:14px;color:var(--ac);font-weight:700">
      <span>Datenschutz</span><span>Nutzungsbedingungen</span>
    </div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:94px;background:var(--fg);color:var(--card);display:flex;justify-content:space-around;font-size:16px">
    <div style="padding:23px 12px 0">Start</div>
    <div style="padding-top:23px">Meine Räume</div>
    <div style="border-top:6px dashed var(--tint);padding:17px 16px 0;font-weight:700;color:var(--tint)">Profil</div>
  </div>
</div>
```

### Profil – A2 – Die Daten und der Vertrag

Ein grafisch erklärter Datenweg und eine sachliche Vertragsübersicht ersetzen das verkaufsorientierte PRO-Banner und die undifferenzierte Liste des Marktführers.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <div style="position:absolute;top:52px;left:24px;right:24px;display:flex;justify-content:space-between;align-items:center">
    <b style="font:var(--hw) 23px var(--font-head)">Wohnidee</b>
    <div style="display:flex;gap:8px;align-items:center;font-weight:700">Menü
      <svg width="24" height="22" viewBox="0 0 24 22"><path d="M1 4H23M7 11H23M1 18H17" stroke="var(--fg)" stroke-width="3"/></svg>
    </div>
  </div>
  <div style="position:absolute;top:102px;left:22px;font:var(--hw) 39px/1.1 var(--font-head)">Dein Profil</div>
  <div style="position:absolute;top:163px;left:24px;right:24px;display:flex;align-items:center;justify-content:space-between;border-top:2px solid var(--fg);padding-top:15px">
    <div><b style="font-size:18px">App-Sprache</b><div style="font-size:14px;color:var(--mute);margin-top:3px">8 Sprachen verfügbar</div></div>
    <b style="color:var(--ac);font-size:18px">Deutsch →</b>
  </div>
  <div style="position:absolute;top:243px;left:0;right:0;height:201px;background:var(--fg);color:var(--card);padding:17px 24px;box-sizing:border-box">
    <b style="font:var(--hw) 24px var(--font-head)">Was mit dem Foto passiert</b>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:19px">
      <div style="width:89px">
        <svg width="46" height="33" viewBox="0 0 46 33">
          <path d="M2 9H12L16 3H29L33 9H43V31H2Z" fill="none" stroke="var(--ac2)" stroke-width="3"/>
          <circle cx="23" cy="19" r="7" fill="none" stroke="var(--ac2)" stroke-width="3"/>
        </svg>
        <div style="font-size:14px;margin-top:4px">Aufnahme</div>
      </div>
      <span style="color:var(--tint);font-size:22px;margin-right:10px">→</span>
      <div style="width:104px">
        <svg width="45" height="33" viewBox="0 0 45 33">
          <path d="M3 12V3H13M32 3H42V12M42 21V30H32M13 30H3V21M2 16H43" fill="none" stroke="var(--ac2)" stroke-width="3"/>
          <path d="M13 9H32M13 23H32" stroke="var(--card)" stroke-width="2"/>
        </svg>
        <div style="font-size:14px;margin-top:4px">Auswertung</div>
      </div>
      <span style="color:var(--tint);font-size:22px;margin-right:11px">→</span>
      <div style="width:98px">
        <svg width="43" height="33" viewBox="0 0 43 33">
          <path d="M5 3H38V30H5ZM9 25L18 15L25 22L31 17L35 23" fill="none" stroke="var(--ac2)" stroke-width="2"/>
          <path d="M3 1L40 32" stroke="var(--tint)" stroke-width="4"/>
        </svg>
        <div style="font-size:14px;margin-top:4px">Keine Ablage</div>
      </div>
    </div>
    <div style="margin-top:15px;font-size:15px;line-height:1.35">Das Foto wird nicht gespeichert. Deine Räume bleiben auf diesem iPhone.</div>
    <div style="position:absolute;bottom:-6px;left:0;width:162px;border-bottom:var(--deco)"></div>
  </div>
  <div style="position:absolute;top:475px;left:24px;right:24px">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:var(--hw) 26px var(--font-head)">Dein Zugang</b>
      <span style="font-size:15px;color:var(--ac);font-weight:700">Kostenlos</span>
    </div>
    <div style="margin-top:12px;display:flex;align-items:center;gap:12px">
      <div style="display:flex;gap:4px;height:25px;width:83px">
        <div style="flex:1;background:var(--fg)"></div>
        <div style="flex:1;background:var(--tint)"></div>
        <div style="flex:1;background:var(--tint)"></div>
      </div>
      <span><b>2 von 3</b> Vorschlägen übrig</span>
    </div>
    <div style="margin-top:20px;border-top:1px solid var(--line);padding-top:13px;display:flex;justify-content:space-between;align-items:baseline">
      <span>Jahresabo</span><b style="font-size:19px">29,99 € / Jahr</b>
    </div>
    <div style="margin-top:10px;display:flex;justify-content:space-between;align-items:baseline">
      <span>Monatsabo</span><b style="font-size:19px">5,99 € / Monat</b>
    </div>
    <div style="margin-top:16px;background:var(--tint);padding:13px 15px;display:flex;justify-content:space-between;align-items:center;font-weight:700;font-size:17px">
      Abos vergleichen <span style="color:var(--ac);font-size:21px">→</span>
    </div>
    <div style="display:flex;justify-content:space-between;font-size:15px;color:var(--ac);font-weight:700;margin-top:18px">
      <span>Käufe wiederherstellen</span><span>Abo verwalten</span>
    </div>
  </div>
  <div style="position:absolute;top:762px;left:24px;right:24px;border-top:1px solid var(--line);padding-top:15px;display:flex;justify-content:space-between;font-size:15px;font-weight:700">
    <span>Datenschutz →</span><span>Nutzungsbedingungen →</span>
  </div>
</div>
```
