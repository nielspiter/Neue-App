# Gegenlesen: frage-design-autolupe-v2-1

Stand: 2026-12-15 01:45 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-autolupe-v2-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-autolupe-v2/stile.jpg docs/qualitaet/gegenlesen/eingabe/design-autolupe-v2/garage-1.jpg · geschätzte Kosten: 0.74 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

# Autolupe – Grundstile v2 „leicht und modern“

## 1. Drei eigene Grundstile

**Mein grundsätzliches Urteil:** Autolupe braucht nicht noch eine andere Akzentfarbe für denselben Bildschirm. Es braucht eine andere Informationshierarchie. Das Auto und der Zustand des Autos sind das Produkt – nicht die Fahrgestellnummer, der Fortschrittsbalken oder die Liste gespeicherter Fahrzeuge.

### 1.1 Gestaltungsrichtungen

Drei bewusst unterschiedliche Kompositionen, nicht drei Farbvarianten desselben Entwurfs.

| | 1 · Flanke | 2 · Umlauf | 3 · Freilauf |
|---|---|---|---|
| Leitidee | Präzises, ruhiges Instrument | Reduzierte Verbraucher-App | Eigenständige Automobilmarke |
| Komposition | Befund links, Fahrzeug rechts | Horizontaler Rundgang, zentriert | Diagonales Fahrzeug, asymmetrisch |
| Markenfarbe | Tiefes Jadegrün `#006B50` | Himbeere `#A41550` | Blattgrün `#496B19` |
| Warnfarbe | Zinnober `#BB391D` | Rostorange `#AF4700` | Karminrot `#C02D46` |
| Hintergrund | Weiß | Weiß | Weiß |
| Fahrzeug | Technische Linienzeichnung | Sanfte, flächige Illustration | Reduzierte Designzeichnung |
| Große Zahl | 88 px, leicht | 84 px, leicht | 96 px, leicht |
| Hauptaktion | Helle Mintfläche | Helle Roséfläche | Helle Blattgrünfläche |
| Charakter | Sachlich, vertrauenswürdig | Zugänglich, freundlich | Beweglich, unverwechselbar |
| Bewusstes Risiko | Etwas technischer | Könnte zu weich wirken | Ungewöhnliche Orientierung |

**Sicher:** Die bisherigen drei Entwürfe unterscheiden sich primär in Farbe und Typografie, kaum im Aufbau. Ihre gemeinsamen Schwächen sind deshalb strukturell.

**Aus dem Gedächtnis:** Die gestalterische Stärke von Cal AI liegt unter anderem in der Konzentration auf eine dominante Kennzahl, großzügigen Flächen und geringer visueller Konkurrenz. Ich übernehme dieses Prinzip, nicht die konkrete Oberfläche.

**Meine Einschätzung:** Der größte Gewinn entsteht durch Weglassen. Keiner der folgenden Entwürfe braucht eine klassische Dashboard-Karte.

### Gemeinsame Produktentscheidungen

- **Keine FIN auf der Startseite.** Schon gar keine Aufschlüsselung der einzelnen Zeichen. Sie gehört in die Fahrzeugdetails.
- **Keine zweite Fahrzeugliste.** Fahrzeugwechsel über die Kopfzeile.
- **Kein Fortschrittsbalken.** Die zwölf Stationen sind bereits eine räumliche Zustandsübersicht.
- **Keine geschätzte Nachverhandlungssumme.** Ohne belastbare Grundlage ist sie eine unnötige Vertrauenshypothek.
- **Keine schwebende Hauptaktion.** Der Button steht regulär oberhalb der Navigation.
- **Warnungen nicht allein durch Farbe.** Auffällige Stationen erhalten zusätzlich eine gefüllte statt einer offenen Markierung.
- **Alle zwölf Stationen bleiben sichtbar.** Kein horizontales Scrollen und kein Aufklappen erforderlich.

Eine inhaltliche Unstimmigkeit des Auftrags löse ich bewusst: Wenn bereits drei Stellen auffällig sind, muss klar sein, woher dieses Ergebnis stammt. Deshalb steht bei der Zahl **„Letzter Rundgang“**. So kann die vorgegebene Hauptaktion „Besichtigung starten“ bestehen bleiben.

### Technische Umsetzung

Alle drei folgenden Dateien sind eigenständige HTML-Dokumente:

- exakt 390 × 844 CSS-Pixel
- keine externen Bilder, Schriftarten oder Bibliotheken
- keine JavaScript-Abhängigkeiten
- selbst gezeichnete Inline-SVGs für Fahrzeug und Symbole
- Gestaltungswerte über CSS-Variablen
- vier gleichberechtigte Navigationseinträge
- statische Designprototypen, keine simulierte App-Logik

**Einschränkung:** Ich kann den HTML-Code hier nicht im Browser rendern und pixelgenau gegenprüfen. Die Bewertung der eigenen Entwürfe bezieht sich deshalb auf die ausgearbeitete Gestaltung und Geometrie, nicht auf tatsächlich erzeugte Bildschirmfotos. Die Systemschrift kann je nach Betriebssystem leicht abweichen.

---

## 1.2 Grundstil 1 – Flanke

**Ein ruhiges Instrument für einen wichtigen Kauf.**

Die große Zahl und das Auto teilen sich die Bühne. Die drei konkreten Auffälligkeiten stehen unmittelbar unter der Zahl. Damit beantwortet dieser Bildschirm bereits ohne weiteren Tap, was am Auto problematisch ist.

Die Markenfarbe bleibt der Bedienung vorbehalten. Am Fahrzeug selbst bedeutet Rot ausschließlich: Hier muss ich genauer hinschauen.

**Datei: `01-flanke.html`**

```html
<!doctype html>
<html lang="de">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=390, initial-scale=1">
<title>Autolupe – Flanke</title>
<style>
:root {
  --width:390px;
  --height:844px;
  --inset:22px;
  --rows:94px 116px 464px 86px 84px;

  --white:#ffffff;
  --ink:#17241f;
  --muted:#68756f;
  --line:#e8eeeb;
  --brand:#006b50;
  --brand-ink:#005a43;
  --brand-soft:#d8f5e9;
  --warning:#bb391d;
  --metal:#f6f9f8;
  --glass:#e4efeb;
  --edge:#91a69e;
  --detail:#bdccc6;
  --wheel:#d9e3df;

  --font:"Helvetica Neue",-apple-system,BlinkMacSystemFont,
          "Segoe UI",Arial,sans-serif;
  --title:29px;
  --header:19px;
  --number:88px;
  --metric:18px;
  --body:14px;
  --small:13px;
  --nav:11px;
  --station:12px;
  --light:300;
  --normal:400;
  --medium:500;
  --bold:600;
  --stroke:1.35;
  --icon-stroke:1.55;
  --pin:11.5px;
  --cta-height:56px;
  --cta-radius:17px;
  --icon:23px;

  --s1:4px;
  --s2:8px;
  --s3:12px;
  --s4:16px;
  --s5:20px;
  --s6:24px;
  --s7:32px;
  --s8:36px;
}
* { box-sizing:border-box }
html { background:var(--white) }
body {
  margin:0 auto;
  width:var(--width);
  height:var(--height);
  display:grid;
  grid-template-rows:var(--rows);
  background:var(--white);
  color:var(--ink);
  font-family:var(--font);
  -webkit-font-smoothing:antialiased;
}
h1,h2,p { margin:0 }
button { font:inherit; border:0; cursor:pointer }
header,.vehicle,.summary,.action {
  padding-inline:var(--inset);
}
header,.identity,.switch,.action button,nav,nav span {
  display:flex;
  align-items:center;
}
header {
  padding-top:var(--s8);
  justify-content:space-between;
}
.identity {
  gap:var(--s2);
  font-size:var(--header);
  font-weight:var(--bold);
  letter-spacing:-.55px;
}
.icon {
  width:var(--icon);
  height:var(--icon);
  fill:none;
  stroke:currentColor;
  stroke-width:var(--icon-stroke);
  stroke-linecap:round;
  stroke-linejoin:round;
}
.identity .icon { color:var(--brand) }
.switch {
  background:transparent;
  padding:var(--s2) 0 var(--s2) var(--s2);
  color:var(--muted);
  gap:var(--s2);
  font-size:var(--small);
}
.switch .icon { width:var(--s4); height:var(--s4) }
.vehicle { padding-top:var(--s5) }
h1 {
  font-size:var(--title);
  font-weight:var(--medium);
  line-height:1.25;
  letter-spacing:-1.15px;
}
.vehicle p {
  margin-top:var(--s2);
  font-size:var(--body);
  line-height:1.5;
  color:var(--muted);
}
.summary {
  display:grid;
  grid-template-columns:148px 198px;
  align-items:center;
  padding-bottom:var(--s7);
}
.eyebrow {
  font-size:var(--small);
  color:var(--muted);
  line-height:1.4;
}
.count {
  margin-top:var(--s2);
  font-size:var(--number);
  font-weight:var(--light);
  line-height:1;
  letter-spacing:-5px;
  color:var(--warning);
}
h2 {
  margin-top:var(--s1);
  font-size:var(--metric);
  font-weight:var(--medium);
  letter-spacing:-.55px;
}
.faults {
  list-style:none;
  padding:0;
  margin:var(--s7) 0 0;
}
.faults li {
  display:flex;
  align-items:center;
  gap:var(--s2);
  height:38px;
  font-size:var(--body);
  white-space:nowrap;
}
.faults b {
  width:19px;
  color:var(--warning);
  font-weight:var(--bold);
}
.car {
  display:block;
  width:100%;
  height:auto;
}
.shell {
  fill:var(--metal);
  stroke:var(--edge);
  stroke-width:var(--stroke);
  stroke-linejoin:round;
}
.glass {
  fill:var(--glass);
  stroke:var(--edge);
  stroke-width:var(--stroke);
}
.seam {
  fill:none;
  stroke:var(--detail);
  stroke-width:var(--stroke);
  stroke-linecap:round;
}
.wheel { fill:var(--wheel) }
.pin circle {
  r:var(--pin);
  fill:var(--white);
  stroke:var(--detail);
  stroke-width:var(--stroke);
}
.pin text {
  text-anchor:middle;
  dominant-baseline:central;
  font:var(--medium) var(--station) var(--font);
  fill:var(--muted);
}
.pin .bad circle {
  fill:var(--warning);
  stroke:var(--warning);
}
.pin .bad text {
  fill:var(--white);
  font-weight:var(--bold);
}
.action button {
  width:100%;
  height:var(--cta-height);
  justify-content:space-between;
  padding-inline:var(--s6);
  background:var(--brand-soft);
  color:var(--brand-ink);
  border-radius:var(--cta-radius);
  font-size:17px;
  font-weight:var(--bold);
  letter-spacing:-.25px;
}
nav {
  border-top:1px solid var(--line);
  justify-content:space-around;
  padding-bottom:var(--s6);
}
nav span {
  width:25%;
  flex-direction:column;
  justify-content:center;
  gap:var(--s1);
  color:var(--muted);
  font-size:var(--nav);
  font-weight:var(--normal);
}
nav [aria-current] {
  color:var(--brand);
  font-weight:var(--bold);
}
</style>
</head>
<body>

<header>
  <div class="identity">
    <svg class="icon" viewBox="0 0 24 24" aria-hidden="true">
      <path d="M3 19V9l9-6 9 6v10M7 19v-7h10v7M7 15h10"/>
    </svg>
    Garage
  </div>
  <button class="switch" aria-label="Fahrzeug wechseln">
    1 von 3
    <svg class="icon" viewBox="0 0 24 24">
      <path d="m6 9 6 6 6-6"/>
    </svg>
  </button>
</header>

<section class="vehicle">
  <h1>VW Golf VII 1.4 TSI</h1>
  <p>03/2016 · 118.400 km · 12.900 €</p>
</section>

<main class="summary">
  <section>
    <p class="eyebrow">Letzter Rundgang</p>
    <div class="count">3</div>
    <h2>Stellen auffällig</h2>

    <ul class="faults">
      <li><b>1</b> Spaltmaß</li>
      <li><b>2</b> Lack rechts</li>
      <li><b>11</b> Reifenprofil</li>
    </ul>
  </section>

  <svg class="car" viewBox="0 0 200 380" role="img"
       aria-label="Fahrzeug von oben. Zwölf Stationen.
       Auffällig sind die Stationen 1, 2 und 11.">

    <g class="wheel">
      <rect x="36" y="80" width="10" height="44" rx="4"/>
      <rect x="154" y="80" width="10" height="44" rx="4"/>
      <rect x="36" y="254" width="10" height="44" rx="4"/>
      <rect x="154" y="254" width="10" height="44" rx="4"/>
    </g>

    <path class="shell"
      d="M100 42
         C68 42 48 47 44 66
         Q39 91 41 145
         L41 286
         Q40 321 57 331
         Q100 343 143 331
         Q160 321 159 286
         L159 145
         Q161 91 156 66
         C152 47 132 42 100 42Z"/>

    <path class="shell"
      d="M42 136 30 142 30 151 42 151Z
         M158 136 170 142 170 151 158 151Z"/>

    <path class="glass"
      d="M51 125
         Q100 108 149 125
         L138 159
         Q100 151 62 159Z"/>

    <path class="glass"
      d="M61 264
         Q100 270 139 264
         L148 290
         Q100 303 52 290Z"/>

    <path class="glass"
      d="M49 145 57 162 57 257 49 277Z
         M151 145 143 162 143 257 151 277Z"/>

    <g class="seam">
      <path d="M53 75Q100 63 147 75"/>
      <path d="M55 76 51 118M145 76 149 118"/>
      <path d="M52 60 71 56M148 60 129 56"/>
      <path d="M42 207H57M143 207H158"/>
      <path d="M57 165Q100 155 143 165"/>
      <path d="M57 254Q100 261 143 254"/>
      <path d="M56 314Q100 324 144 314"/>
      <path d="M54 304H68M132 304H146"/>
    </g>

    <g class="pin">
      <g class="bad" transform="translate(100 17)">
        <circle/><text>1</text>
      </g>
      <g class="bad" transform="translate(177 74)">
        <circle/><text>2</text>
      </g>
      <g transform="translate(182 194)">
        <circle/><text>3</text>
      </g>
      <g transform="translate(180 278)">
        <circle/><text>4</text>
      </g>
      <g transform="translate(100 362)">
        <circle/><text>5</text>
      </g>
      <g transform="translate(20 278)">
        <circle/><text>6</text>
      </g>
      <g transform="translate(18 194)">
        <circle/><text>7</text>
      </g>
      <g transform="translate(23 74)">
        <circle/><text>8</text>
      </g>
      <g transform="translate(100 94)">
        <circle/><text>9</text>
      </g>
      <g transform="translate(100 205)">
        <circle/><text>10</text>
      </g>
      <g class="bad" transform="translate(180 122)">
        <circle/><text>11</text>
      </g>
      <g transform="translate(100 311)">
        <circle/><text>12</text>
      </g>
    </g>
  </svg>
</main>

<div class="action">
  <button>
    Besichtigung starten
    <svg class="icon" viewBox="0 0 24 24">
      <path d="M4 12h16m-7-7 7 7-7 7"/>
    </svg>
  </button>
</div>

<nav aria-label="Hauptmenü">
  <span aria-current="page">
    <svg class="icon" viewBox="0 0 24 24">
      <path d="M3 20V9l9-6 9 6v11H3ZM7 20v-8h10v8M7 16h10"/>
    </svg>
    Garage
  </span>
  <span>
    <svg class="icon" viewBox="0 0 24 24">
      <path d="M5 3h10l4 4v14H5ZM14 3v5h5M8 12h8M8 16h6"/>
    </svg>
    Berichte
  </span>
  <span>
    <svg class="icon" viewBox="0 0 24 24">
      <path d="M8 5H4v16h16V5h-4M8 3h8v4H8Z
               M8 13l2 2 5-5M8 18h8"/>
    </svg>
    Checklisten
  </span>
  <span>
    <svg class="icon" viewBox="0 0 24 24">
      <circle cx="12" cy="8" r="4"/>
      <path d="M4 21v-2q0-5 8-5t8 5v2"/>
    </svg>
    Profil
  </span>
</nav>

</body>
</html>
```

### Gestalterische Beurteilung

**Stärke:** Die konkreten Probleme des Autos bleiben direkt sichtbar, ohne eine klassische Ergebnisliste mit Trennlinien, Unterüberschriften und Zusatzinformationen aufzubauen.

**Schwäche:** Die Zweispaltigkeit ist anfälliger für längere Texte. „Uneinheitliche Lackschicht“ beispielsweise würde diese Komposition beschädigen. Die Kurzbezeichnungen müssen redaktionell kontrolliert werden.

**Mein Einsatzgebiet:** Eine Autolupe, die Kompetenz und Seriosität über Lifestyle stellt.

---

## 1.3 Grundstil 2 – Umlauf

**Die zugänglichste Variante.**

Das Fahrzeug liegt horizontal. Die zwölf Stationen bilden einen feinen Rundgang um das Auto. Das ergibt eine visuelle Sprache, die nicht nach Werkstattsoftware aussieht.

Die horizontale Orientierung ist Absicht: Auf 390 Pixel Bildschirmbreite kann das Auto deutlich größer dargestellt werden, ohne den gesamten Bildschirm vertikal zu beanspruchen.

Die Himbeerfarbe ist ebenfalls eine bewusste Entscheidung gegen die typischen Autofarben. Sie ist weder Blau noch Violett und unterscheidet sich vom Grün zahlreicher Prüf- und Finanzprodukte.

**Datei: `02-umlauf.html`**

```html
<!doctype html>
<html lang="de">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=390, initial-scale=1">
<title>Autolupe – Umlauf</title>
<style>
:root {
  --width:390px;
  --height:844px;
  --inset:22px;
  --rows:94px 108px 264px 208px 86px 84px;

  --white:#ffffff;
  --ink:#261e22;
  --muted:#756b70;
  --line:#f0edef;
  --brand:#a41550;
  --brand-soft:#fce4ee;
  --brand-ink:#971147;
  --warning:#af4700;
  --orbit:#e8e0e4;
  --metal:#faf7f9;
  --glass:#f0e6eb;
  --edge:#b9a9b2;
  --detail:#d8cbd2;
  --wheel:#e8dfe4;

  --font:"Helvetica Neue",-apple-system,BlinkMacSystemFont,
         "Segoe UI",Arial,sans-serif;
  --title:30px;
  --header:19px;
  --number:84px;
  --metric:21px;
  --body:14px;
  --small:13px;
  --nav:11px;
  --station:12px;
  --light:300;
  --normal:400;
  --medium:500;
  --bold:600;
  --stroke:1.2;
  --icon-stroke:1.55;
  --pin:12px;
  --cta-height:56px;
  --cta-radius:28px;
  --icon:23px;

  --s1:4px;
  --s2:8px;
  --s3:12px;
  --s4:16px;
  --s5:20px;
  --s6:24px;
  --s7:32px;
  --s8:36px;
}
* { box-sizing:border-box }
html { background:var(--white) }
body {
  margin:0 auto;
  width:var(--width);
  height:var(--height);
  display:grid;
  grid-template-rows:var(--rows);
  background:var(--white);
  color:var(--ink);
  font-family:var(--font);
  -webkit-font-smoothing:antialiased;
}
h1,h2,p { margin:0 }
button { font:inherit; border:0; cursor:pointer }
header,.vehicle,.diagram,.action {
  padding-inline:var(--inset);
}
header,.identity,.switch,.result,.metric,
.action button,nav,nav span {
  display:flex;
  align-items:center;
}
header {
  padding-top:var(--s8);
  justify-content:space-between;
}
.identity {
  gap:var(--s2);
  font-size:var(--header);
  font-weight:var(--bold);
  letter-spacing:-.55px;
}
.icon {
  width:var(--icon);
  height:var(--icon);
  fill:none;
  stroke:currentColor;
  stroke-width:var(--icon-stroke);
  stroke-linecap:round;
  stroke-linejoin:round;
}
.identity .icon { color:var(--brand) }
.switch {
  background:transparent;
  padding:var(--s2) 0 var(--s2) var(--s2);
  color:var(--muted);
  gap:var(--s2);
  font-size:var(--small);
}
.switch .icon { width:var(--s4); height:var(--s4) }
.vehicle {
  text-align:center;
  padding-top:var(--s5);
}
h1 {
  font-size:var(--title);
  font-weight:var(--medium);
  letter-spacing:-1.2px;
  line-height:1.25;
}
.vehicle p {
  margin-top:var(--s2);
  font-size:var(--body);
  color:var(--muted);
  line-height:1.5;
}
.diagram {
  display:grid;
  align-content:center;
}
.car {
  display:block;
  width:100%;
  height:auto;
}
.orbit {
  stroke:var(--orbit);
  fill:none;
  stroke-width:var(--stroke);
}
.shell {
  fill:var(--metal);
  stroke:var(--edge);
  stroke-width:var(--stroke);
  stroke-linejoin:round;
}
.glass {
  fill:var(--glass);
  stroke:var(--edge);
  stroke-width:var(--stroke);
}
.seam {
  fill:none;
  stroke:var(--detail);
  stroke-width:var(--stroke);
  stroke-linecap:round;
}
.wheel { fill:var(--wheel) }
.pin circle {
  r:var(--pin);
  fill:var(--white);
  stroke:var(--detail);
  stroke-width:var(--stroke);
}
.pin text {
  fill:var(--muted);
  text-anchor:middle;
  dominant-baseline:central;
  font:var(--medium) var(--station) var(--font);
}
.pin .bad circle {
  fill:var(--warning);
  stroke:var(--warning);
}
.pin .bad text {
  fill:var(--white);
  font-weight:var(--bold);
}
.result {
  flex-direction:column;
  justify-content:center;
  padding-bottom:var(--s7);
  gap:var(--s2);
}
.eyebrow {
  color:var(--muted);
  font-size:var(--small);
  line-height:1.4;
}
.metric {
  justify-content:center;
  gap:var(--s4);
}
.number {
  font-size:var(--number);
  font-weight:var(--light);
  color:var(--warning);
  line-height:1;
  letter-spacing:-4px;
}
h2 {
  font-size:var(--metric);
  font-weight:var(--medium);
  letter-spacing:-.7px;
}
.metric p {
  color:var(--muted);
  font-size:var(--body);
  margin-top:var(--s2);
}
.action button {
  width:100%;
  height:var(--cta-height);
  justify-content:center;
  gap:var(--s3);
  background:var(--brand-soft);
  color:var(--brand-ink);
  border-radius:var(--cta-radius);
  font-size:17px;
  font-weight:var(--bold);
  letter-spacing:-.3px;
}
.action .icon {
  width:var(--s5);
  height:var(--s5);
}
nav {
  justify-content:space-around;
  border-top:1px solid var(--line);
  padding-bottom:var(--s6);
}
nav span {
  width:25%;
  flex-direction:column;
  justify-content:center;
  gap:var(--s1);
  color:var(--muted);
  font-size:var(--nav);
  font-weight:var(--normal);
}
nav [aria-current] {
  color:var(--brand);
  font-weight:var(--bold);
}
</style>
</head>
<body>

<header>
  <div class="identity">
    <svg class="icon" viewBox="0 0 24 24" aria-hidden="true">
      <ellipse cx="12" cy="12" rx="10" ry="7"/>
      <ellipse cx="12" cy="12" rx="5" ry="3.5"/>
    </svg>
    Garage
  </div>
  <button class="switch" aria-label="Fahrzeug wechseln">
    1 von 3
    <svg class="icon" viewBox="0 0 24 24">
      <path d="m6 9 6 6 6-6"/>
    </svg>
  </button>
</header>

<section class="vehicle">
  <h1>VW Golf VII 1.4 TSI</h1>
  <p>03/2016 · 118.400 km · 12.900 €</p>
</section>

<main class="diagram">
  <svg class="car" viewBox="0 0 350 242" role="img"
       aria-label="Das Fahrzeug zeigt nach links.
       Zwölf Stationen, davon 1, 2 und 11 auffällig.">

    <path class="orbit"
      d="M16 121
         C16 51 72 26 175 26
         S334 51 334 121
         S278 216 175 216
         S16 191 16 121Z"/>

    <g class="wheel">
      <rect x="78" y="60" width="38" height="9" rx="4"/>
      <rect x="78" y="173" width="38" height="9" rx="4"/>
      <rect x="239" y="60" width="38" height="9" rx="4"/>
      <rect x="239" y="173" width="38" height="9" rx="4"/>
    </g>

    <path class="shell"
      d="M45 121
         Q45 84 60 73
         Q73 64 112 65
         L262 65
         Q294 65 301 80
         Q311 121 301 162
         Q294 177 262 177
         L112 177
         Q73 178 60 169
         Q45 158 45 121Z"/>

    <path class="shell"
      d="M125 65 131 53 141 53 140 65Z
         M125 177 131 189 141 189 140 177Z"/>

    <path class="glass"
      d="M116 75
         Q102 121 116 167
         L148 156
         Q140 121 148 86Z"/>

    <path class="glass"
      d="M235 86
         Q241 121 235 156
         L261 166
         Q273 121 261 76Z"/>

    <path class="glass"
      d="M132 73 151 81 232 81 248 73Z
         M132 169 151 161 232 161 248 169Z"/>

    <g class="seam">
      <path d="M72 76Q60 121 72 166"/>
      <path d="M75 76 109 75M75 166 109 167"/>
      <path d="M59 91 55 107M59 151 55 135"/>
      <path d="M154 86Q144 121 154 156"/>
      <path d="M226 86Q236 121 226 156"/>
      <path d="M195 65V81M195 161V177"/>
      <path d="M284 78Q294 121 284 164"/>
      <path d="M293 82V96M293 146V160"/>
    </g>

    <g class="pin">
      <g class="bad" transform="translate(16 121)">
        <circle/><text>1</text>
      </g>
      <g class="bad" transform="translate(67 40)">
        <circle/><text>2</text>
      </g>
      <g transform="translate(183 26)">
        <circle/><text>3</text>
      </g>
      <g transform="translate(277 40)">
        <circle/><text>4</text>
      </g>
      <g transform="translate(334 121)">
        <circle/><text>5</text>
      </g>
      <g transform="translate(277 202)">
        <circle/><text>6</text>
      </g>
      <g transform="translate(183 216)">
        <circle/><text>7</text>
      </g>
      <g transform="translate(67 202)">
        <circle/><text>8</text>
      </g>
      <g transform="translate(84 121)">
        <circle/><text>9</text>
      </g>
      <g transform="translate(190 121)">
        <circle/><text>10</text>
      </g>
      <g class="bad" transform="translate(121 29)">
        <circle/><text>11</text>
      </g>
      <g transform="translate(276 121)">
        <circle/><text>12</text>
      </g>
    </g>
  </svg>
</main>

<section class="result">
  <p class="eyebrow">Letzter Rundgang</p>
  <div class="metric">
    <div class="number">3</div>
    <div>
      <h2>Stellen auffällig</h2>
      <p>9 ohne Befund</p>
    </div>
  </div>
</section>

<div class="action">
  <button>
    Besichtigung starten
    <svg class="icon" viewBox="0 0 24 24">
      <path d="M4 12h16m-7-7 7 7-7 7"/>
    </svg>
  </button>
</div>

<nav aria-label="Hauptmenü">
  <span aria-current="page">
    <svg class="icon" viewBox="0 0 24 24">
      <path d="M3 20V9l9-6 9 6v11H3ZM7 20v-8h10v8M7 16h10"/>
    </svg>
    Garage
  </span>
  <span>
    <svg class="icon" viewBox="0 0 24 24">
      <path d="M5 3h10l4 4v14H5ZM14 3v5h5M8 12h8M8 16h6"/>
    </svg>
    Berichte
  </span>
  <span>
    <svg class="icon" viewBox="0 0 24 24">
      <path d="M8 5H4v16h16V5h-4M8 3h8v4H8Z
               M8 13l2 2 5-5M8 18h8"/>
    </svg>
    Checklisten
  </span>
  <span>
    <svg class="icon" viewBox="0 0 24 24">
      <circle cx="12" cy="8" r="4"/>
      <path d="M4 21v-2q0-5 8-5t8 5v2"/>
    </svg>
    Profil
  </span>
</nav>

</body>
</html>
```

### Gestalterische Beurteilung

**Stärke:** Die zwölf Stationen werden zur eigentlichen Produktillustration. Das Auto ist nicht mehr eine kleine technische Skizze neben einer Tabelle.

**Schwäche:** Die horizontale Ausrichtung könnte die Orientierung bei der realen Besichtigung erschweren. Außerdem liegen Himbeere und Rostorange näher beieinander, als mir für ein Warnsystem lieb ist. Die gefüllten Warnmarkierungen sind deshalb unverzichtbar.

**Mein Einsatzgebiet:** Eine bewusst niedrigschwellige App für Menschen, die wenig Erfahrung mit Gebrauchtwagen haben.

---

## 1.4 Grundstil 3 – Freilauf

**Der Entwurf mit dem größten Potenzial für eine eigene visuelle Identität.**

Das Auto steht diagonal. Es nutzt die längste verfügbare Achse des Bildschirms und erzeugt zwei freie Bereiche: oben links für den Befund, unten rechts für die unauffälligen Stationen.

Der Weißraum ist hier kein übrig gebliebener Platz, sondern Teil der Komposition.

Die Marke erhält ein frisches Blattgrün. Anders als beim bisherigen „Frischluft“ wird diese Farbe nicht gleichzeitig für Mängel verwendet.

**Datei: `03-freilauf.html`**

```html
<!doctype html>
<html lang="de">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=390, initial-scale=1">
<title>Autolupe – Freilauf</title>
<style>
:root {
  --width:390px;
  --height:844px;
  --inset:22px;
  --rows:94px 102px 478px 86px 84px;
  --plot-width:346px;
  --plot-height:460px;

  --white:#ffffff;
  --ink:#20261d;
  --muted:#6a7366;
  --line:#e9eee6;
  --brand:#496b19;
  --brand-ink:#35520d;
  --brand-soft:#e1f6b9;
  --warning:#c02d46;
  --metal:#f7faf5;
  --glass:#e2eddb;
  --edge:#9caf95;
  --detail:#c5d3c0;
  --wheel:#dbe7d6;
  --halo:#f4f9f0;

  --font:"Helvetica Neue",-apple-system,BlinkMacSystemFont,
         "Segoe UI",Arial,sans-serif;
  --title:29px;
  --header:19px;
  --number:96px;
  --metric:17px;
  --body:14px;
  --small:13px;
  --nav:11px;
  --station:12px;
  --light:300;
  --normal:400;
  --medium:500;
  --bold:600;
  --stroke:1.3;
  --icon-stroke:1.55;
  --pin:12px;
  --cta-height:56px;
  --cta-radius:14px;
  --icon:23px;

  --s1:4px;
  --s2:8px;
  --s3:12px;
  --s4:16px;
  --s5:20px;
  --s6:24px;
  --s7:32px;
  --s8:36px;
}
* { box-sizing:border-box }
html { background:var(--white) }
body {
  margin:0 auto;
  width:var(--width);
  height:var(--height);
  display:grid;
  grid-template-rows:var(--rows);
  font-family:var(--font);
  background:var(--white);
  color:var(--ink);
  -webkit-font-smoothing:antialiased;
}
h1,h2,p { margin:0 }
button { font:inherit; border:0; cursor:pointer }
header,.vehicle,.action {
  padding-inline:var(--inset);
}
header,.identity,.switch,.action button,nav,nav span {
  display:flex;
  align-items:center;
}
header {
  padding-top:var(--s8);
  justify-content:space-between;
}
.identity {
  gap:var(--s2);
  font-size:var(--header);
  font-weight:var(--bold);
  letter-spacing:-.55px;
}
.icon {
  width:var(--icon);
  height:var(--icon);
  fill:none;
  stroke:currentColor;
  stroke-width:var(--icon-stroke);
  stroke-linecap:round;
  stroke-linejoin:round;
}
.identity .icon { color:var(--brand) }
.switch {
  padding:var(--s2) 0 var(--s2) var(--s2);
  background:transparent;
  color:var(--muted);
  font-size:var(--small);
  gap:var(--s2);
}
.switch .icon { width:var(--s4); height:var(--s4) }
.vehicle { padding-top:var(--s5) }
h1 {
  font-size:var(--title);
  font-weight:var(--medium);
  line-height:1.25;
  letter-spacing:-1.15px;
}
.vehicle p {
  margin-top:var(--s2);
  color:var(--muted);
  font-size:var(--body);
  line-height:1.5;
}
main {
  display:grid;
  place-items:center;
}
.plot {
  width:var(--plot-width);
  height:var(--plot-height);
  position:relative;
}
.car {
  width:100%;
  height:100%;
  display:block;
}
.result {
  position:absolute;
  left:0;
  top:var(--s3);
}
.eyebrow {
  color:var(--muted);
  font-size:var(--small);
  line-height:1.45;
}
.number {
  margin-top:var(--s1);
  color:var(--warning);
  font-size:var(--number);
  font-weight:var(--light);
  letter-spacing:-6px;
  line-height:1;
}
h2 {
  margin-top:var(--s1);
  font-size:var(--metric);
  font-weight:var(--medium);
  letter-spacing:-.45px;
}
.clean {
  position:absolute;
  right:0;
  bottom:42px;
  color:var(--muted);
  font-size:var(--body);
  text-align:right;
  line-height:1.55;
}
.clean strong {
  display:block;
  color:var(--ink);
  font-size:var(--metric);
  font-weight:var(--medium);
  letter-spacing:-.4px;
}
.halo { fill:var(--halo) }
.shell {
  fill:var(--metal);
  stroke:var(--edge);
  stroke-width:var(--stroke);
  stroke-linejoin:round;
}
.glass {
  fill:var(--glass);
  stroke:var(--edge);
  stroke-width:var(--stroke);
}
.wheel { fill:var(--wheel) }
.seam {
  stroke:var(--detail);
  stroke-width:var(--stroke);
  stroke-linecap:round;
  fill:none;
}
.pin circle {
  r:var(--pin);
  fill:var(--white);
  stroke:var(--detail);
  stroke-width:var(--stroke);
}
.pin text {
  text-anchor:middle;
  dominant-baseline:central;
  font:var(--medium) var(--station) var(--font);
  fill:var(--muted);
}
.pin .bad circle {
  fill:var(--warning);
  stroke:var(--warning);
}
.pin .bad text {
  fill:var(--white);
  font-weight:var(--bold);
}
.action button {
  width:100%;
  height:var(--cta-height);
  justify-content:space-between;
  padding-inline:var(--s6);
  background:var(--brand-soft);
  color:var(--brand-ink);
  border-radius:var(--cta-radius);
  font-size:17px;
  font-weight:var(--bold);
  letter-spacing:-.3px;
}
nav {
  justify-content:space-around;
  border-top:1px solid var(--line);
  padding-bottom:var(--s6);
}
nav span {
  width:25%;
  flex-direction:column;
  justify-content:center;
  gap:var(--s1);
  color:var(--muted);
  font-size:var(--nav);
  font-weight:var(--normal);
}
nav [aria-current] {
  color:var(--brand);
  font-weight:var(--bold);
}
</style>
</head>
<body>

<header>
  <div class="identity">
    <svg class="icon" viewBox="0 0 24 24" aria-hidden="true">
      <path d="M3 19 12 5h9L12 19H3Z"/>
      <path d="m10 19 9-14"/>
    </svg>
    Garage
  </div>
  <button class="switch" aria-label="Fahrzeug wechseln">
    1 von 3
    <svg class="icon" viewBox="0 0 24 24">
      <path d="m6 9 6 6 6-6"/>
    </svg>
  </button>
</header>

<section class="vehicle">
  <h1>VW Golf VII 1.4 TSI</h1>
  <p>03/2016 · 118.400 km · 12.900 €</p>
</section>

<main>
  <div class="plot">

    <svg class="car" viewBox="0 0 346 460" role="img"
         aria-label="Fahrzeug in diagonaler Draufsicht.
         Von zwölf Stationen sind 1, 2 und 11 auffällig.">

      <g transform="translate(173 230) rotate(32)">

        <ellipse class="halo" rx="75" ry="174"/>

        <g class="wheel">
          <rect x="-66" y="-111" width="10" height="44" rx="4"/>
          <rect x="56" y="-111" width="10" height="44" rx="4"/>
          <rect x="-66" y="66" width="10" height="44" rx="4"/>
          <rect x="56" y="66" width="10" height="44" rx="4"/>
        </g>

        <path class="shell"
          d="M0-151
             C-36-151-54-143-58-124
             Q-62-95-61-45
             L-61 107
             Q-61 137-43 145
             Q0 157 43 145
             Q61 137 61 107
             L61-45
             Q62-95 58-124
             C54-143 36-151 0-151Z"/>

        <path class="shell"
          d="M-60-54-73-47-73-38-60-39Z
             M60-54 73-47 73-38 60-39Z"/>

        <path class="glass"
          d="M-50-68
             Q0-84 50-68
             L39-32
             Q0-40-39-32Z"/>

        <path class="glass"
          d="M-40 72
             Q0 79 40 72
             L49 100
             Q0 113-49 100Z"/>

        <path class="glass"
          d="M-52-49-44-29-44 65-52 89Z
             M52-49 44-29 44 65 52 89Z"/>

        <g class="seam">
          <path d="M-48-119Q0-130 48-119"/>
          <path d="M-46-119-50-78M46-119 50-78"/>
          <path d="M-46-133-27-138M46-133 27-138"/>
          <path d="M-60 14H-44M44 14H60"/>
          <path d="M-40-26Q0-34 40-26"/>
          <path d="M-40 65Q0 72 40 65"/>
          <path d="M-45 126Q0 136 45 126"/>
          <path d="M-47 114H-33M33 114H47"/>
        </g>
      </g>

      <!-- Die Nummern bleiben trotz Drehung aufrecht. -->
      <g class="pin">
        <g class="bad" transform="translate(276 65)">
          <circle/><text>1</text>
        </g>
        <g class="bad" transform="translate(306 172)">
          <circle/><text>2</text>
        </g>
        <g transform="translate(248 277)">
          <circle/><text>3</text>
        </g>
        <g transform="translate(188 367)">
          <circle/><text>4</text>
        </g>
        <g transform="translate(70 395)">
          <circle/><text>5</text>
        </g>
        <g transform="translate(44 277)">
          <circle/><text>6</text>
        </g>
        <g transform="translate(98 183)">
          <circle/><text>7</text>
        </g>
        <g transform="translate(167 85)">
          <circle/><text>8</text>
        </g>
        <g transform="translate(230 138)">
          <circle/><text>9</text>
        </g>
        <g transform="translate(173 230)">
          <circle/><text>10</text>
        </g>
        <g class="bad" transform="translate(281 221)">
          <circle/><text>11</text>
        </g>
        <g transform="translate(106 337)">
          <circle/><text>12</text>
        </g>
      </g>
    </svg>

    <section class="result">
      <p class="eyebrow">Letzter Rundgang</p>
      <div class="number">3</div>
      <h2>Stellen auffällig</h2>
    </section>

    <p class="clean">
      <strong>9 Stationen</strong>
      ohne Befund
    </p>

  </div>
</main>

<div class="action">
  <button>
    Besichtigung starten
    <svg class="icon" viewBox="0 0 24 24">
      <path d="M4 12h16m-7-7 7 7-7 7"/>
    </svg>
  </button>
</div>

<nav aria-label="Hauptmenü">
  <span aria-current="page">
    <svg class="icon" viewBox="0 0 24 24">
      <path d="M3 20V9l9-6 9 6v11H3ZM7 20v-8h10v8M7 16h10"/>
    </svg>
    Garage
  </span>
  <span>
    <svg class="icon" viewBox="0 0 24 24">
      <path d="M5 3h10l4 4v14H5ZM14 3v5h5M8 12h8M8 16h6"/>
    </svg>
    Berichte
  </span>
  <span>
    <svg class="icon" viewBox="0 0 24 24">
      <path d="M8 5H4v16h16V5h-4M8 3h8v4H8Z
               M8 13l2 2 5-5M8 18h8"/>
    </svg>
    Checklisten
  </span>
  <span>
    <svg class="icon" viewBox="0 0 24 24">
      <circle cx="12" cy="8" r="4"/>
      <path d="M4 21v-2q0-5 8-5t8 5v2"/>
    </svg>
    Profil
  </span>
</nav>

</body>
</html>
```

### Gestalterische Beurteilung

**Stärke:** Die Komposition besitzt eine eigenständige Silhouette. Selbst als kleines App-Store-Bild dürfte man die diagonale Fahrzeugzeichnung und die große Zahl noch erkennen.

**Schwäche:** Die ungewohnte Orientierung ist kein kostenloser Gewinn. Während einer tatsächlichen Besichtigung würde ich das Fahrzeug wieder senkrecht und möglichst eindeutig mit der Front nach oben darstellen. Die Garage darf emotionaler sein als das Arbeitswerkzeug.

**Mein Einsatzgebiet:** Eine verbraucherorientierte Marke, die sich deutlich von Fahrzeughistorien-Diensten und Werkstattsoftware absetzen möchte.

---

## 1.5 Kontrolle gegen die Gestaltungsvorgaben

| Vorgabe | Flanke | Umlauf | Freilauf |
|---|:---:|:---:|:---:|
| 390 × 844 | ✓ | ✓ | ✓ |
| Weißer Hintergrund | ✓ | ✓ | ✓ |
| Moderne Grotesk | ✓ | ✓ | ✓ |
| Große, leichte Zahl | ✓ | ✓ | ✓ |
| Fahrzeug in Draufsicht | ✓ | ✓ | ✓ |
| Zwölf nummerierte Stationen | ✓ | ✓ | ✓ |
| Drei auffällige Stellen | ✓ | ✓ | ✓ |
| Marken- und Warnfarbe verschieden | ✓ | ✓ | ✓ |
| Eine Hauptaktion | ✓ | ✓ | ✓ |
| Vier Navigationseinträge | ✓ | ✓ | ✓ |
| Keine dunklen Balken | ✓ | ✓ | ✓ |
| Keine schweren Rahmen | ✓ | ✓ | ✓ |
| Keine schwebende Hauptaktion | ✓ | ✓ | ✓ |
| Kein FIN-Kastengitter | ✓ | ✓ | ✓ |
| Kein Beige, Creme oder Papier | ✓ | ✓ | ✓ |
| Kein Blau oder Violett | ✓ | ✓ | ✓ |
| Keine Schreibmaschinenzahlen | ✓ | ✓ | ✓ |
| Keine externen Assets | ✓ | ✓ | ✓ |

**Wichtig für die spätere Umsetzung:** Die sichtbaren Stationskreise haben bewusst einen kleinen Durchmesser. Sie sind Zustandsmarkierungen, keine bereits fertig ausgearbeiteten Touch-Ziele. Falls sie einzeln bedienbar werden, brauchen sie größere unsichtbare Trefferflächen und eine Prüfung auf Überschneidungen.

Aus dem Gedächtnis: Apples Human Interface Guidelines empfehlen für Touch-Ziele grundsätzlich 44 × 44 Punkte. Das ist hier ein ergonomischer Richtwert, keine von mir aktuell nachgeschlagene App-Store-Zulassungsregel.

---

# 2. Blindbewertung aller sechs Stile

## 2.1 Bewertungsmethode

Eine **echte Blindbewertung** kann ich nicht ehrlich behaupten: Ich kenne die drei mitgelieferten Entwürfe und habe die anderen drei selbst entwickelt. Außerdem liegen mir nur die mitgelieferten Entwürfe als gerenderte Bildschirmfotos vor.

Ich verwende deshalb eine gemischte A–F-Zuordnung und dieselben Kriterien für alle sechs. Die Zuordnung löse ich erst nach der Bewertung auf.

### Kriterien

| Kriterium | Gewicht | Entscheidende Frage |
|---|---:|---|
| Leichtigkeit und Weißraum | 25 % | Hat der Bildschirm Luft oder besteht er aus konkurrierenden Elementen? |
| Informationshierarchie | 20 % | Verstehe ich Fahrzeug, Ergebnis und nächsten Schritt unmittelbar? |
| Eigenständigkeit | 20 % | Könnte ich diese App ohne Logo wiedererkennen? |
| Gebrauchswert | 20 % | Hilft die Gestaltung tatsächlich beim Gebrauchtwagenkauf? |
| Vertrauen und Seriosität | 15 % | Wirkt die App glaubwürdig genug für eine teure Kaufentscheidung? |

Die Gewichtungen und Punkte sind **meine subjektive Designbewertung**, keine empirisch erhobenen Messwerte.

Für die binäre Frage „KI-Standard“ bewerte ich insbesondere austauschbare Dashboard-Kompositionen, beliebige Akzentfarben, erwartbare Kartenlayouts, dekorative Bedienelemente und fehlende visuelle Eigenständigkeit. Das ist ausdrücklich kein Nachweis dafür, ob ein Entwurf mit KI erstellt wurde.

## 2.2 Bewertung A–F

| Stil | Leicht & modern? | KI-Standard? | Urteil |
|---|:---:|:---:|---|
| **A** | **Ja** | **Nein** | Eigenständige diagonale Komposition. Zahl und Fahrzeug dominieren. Ungewöhnlich, ohne dekorativ überladen zu sein. |
| **B** | **Nein** | **Ja** | Technische Informationsdichte, generische violette Produktsprache, zu viele gleich wichtige Elemente. |
| **C** | **Ja** | **Nein** | Gute Verbindung von konkretem Gebrauchswert und ruhiger Gestaltung. Etwas sachlicher als A. |
| **D** | **Nein** | **Eher ja** | Freundliche Farbgebung, aber zu viele Informationsebenen. Die bessere Farbe löst das grundsätzliche Layoutproblem nicht. |
| **E** | **Ja** | **Eher nein** | Sehr zugänglich. Ungewöhnliche Fahrzeugdarstellung, jedoch etwas konventionelle zentrierte Verbraucher-App-Komposition. |
| **F** | **Nein** | **Eher nein** | Markanter als B, aber visuell laut. Die Warnfarbe konkurriert mit der Bedienung und dem restlichen Informationssystem. |

## 2.3 Punktevergleich

Je Kriterium maximal zehn Punkte. Gesamtwertung gewichtet und auf ganze Punkte gerundet.

| Stil | Leichtigkeit | Hierarchie | Eigenständigkeit | Gebrauchswert | Vertrauen | Gesamt |
|---|---:|---:|---:|---:|---:|---:|
| **A** | 9 | 9 | 10 | 8 | 8 | **89/100** |
| **C** | 9 | 9 | 8 | 9 | 9 | **88/100** |
| **E** | 9 | 9 | 8 | 7 | 8 | **83/100** |
| **D** | 5 | 6 | 5 | 8 | 7 | **61/100** |
| **F** | 4 | 5 | 6 | 8 | 6 | **57/100** |
| **B** | 4 | 5 | 3 | 8 | 6 | **51/100** |

Der Abstand zwischen A und C ist gestalterisch nicht belastbar. Ein einziger gelungener beziehungsweise misslungener Typografie- oder Illustrationseingriff könnte die Reihenfolge umdrehen.

## 2.4 Auflösung

| Platz | Kennung | Grundstil | Herkunft |
|---:|:---:|---|---|
| **1** | **A** | **Freilauf** | Neuer Entwurf |
| **2** | **C** | **Flanke** | Neuer Entwurf |
| **3** | **E** | **Umlauf** | Neuer Entwurf |
| **4** | **D** | **Frischluft** | Mitgeliefert |
| **5** | **F** | **Signal** | Mitgeliefert |
| **6** | **B** | **Glasklar** | Mitgeliefert |

Dass alle drei neuen Entwürfe vorne liegen, ist auch durch die Aufgabenstellung begünstigt: Sie wurden gezielt auf die bereits benannten Schwächen der Vorgänger hin entwickelt. Das ist kein unabhängiger Nachweis ihrer Überlegenheit.

## 2.5 Strenges Gegenlesen der bisherigen drei Stile

### Signal

Die Farbe ist nicht das eigentliche Problem. Die Anzahl ihrer unterschiedlichen Bedeutungen ist das Problem.

Rot beziehungsweise Rotorange steht gleichzeitig für:

- hervorgehobene FIN-Zeichen,
- auffällige Fahrzeugstationen,
- die große Ergebniszahl,
- die Hauptaktion,
- den aktiven Navigationseintrag.

**Das ist ein semantischer Fehler im Designsystem.** Ein Nutzer sollte nicht erst aus dem Kontext herausfinden müssen, ob die App ihn gerade vor einem Mangel warnt oder zum Tippen einlädt.

Die kräftige Farbe könnte als eigenständige Markenfarbe funktionieren, wenn die Warnlogik anders gelöst würde. Im vorliegenden Entwurf funktioniert das nicht ausreichend.

### Glasklar

Der schwächste Kandidat.

Der Name verspricht Klarheit, die Oberfläche liefert aber dieselbe Informationsdichte wie Signal. Violett verbessert weder die Leseführung noch den Gebrauchswert. Zusammen mit dem leicht getönten Hintergrund und dem schwebenden Hauptbutton entsteht eine sehr vertraute, austauschbare App-Anmutung.

**Ich würde diesen Stil vollständig einstellen.** Nicht weiter optimieren.

### Frischluft

Der beste bisherige Entwurf. Die interne Favorisierung ist nachvollziehbar.

Aber ich widerspreche der bequemen Schlussfolgerung, dass man jetzt nur noch Frischluft etwas aufhellen müsse.

Die entscheidenden Probleme bleiben:

1. Die wichtigste Zahl ist zu klein für ihre inhaltliche Bedeutung.
2. Die FIN erhält deutlich zu viel Aufmerksamkeit.
3. Der Rundgang konkurriert mit einer vollständigen Ergebnisliste.
4. Die Nachverhandlungsschätzung öffnet eine weitere Informationsebene.
5. Die gemerkten Fahrzeuge eröffnen nochmals eine weitere Aufgabe.
6. Die Hauptaktion unterbricht die Navigation.
7. Grün kennzeichnet sowohl die Marke als auch potenzielle Mängel.

Besonders auffällig: **Der Bildschirm besitzt im unteren Bereich bereits viel leere Fläche und wirkt trotzdem zu dicht.**

Das ist ein wichtiger Unterschied. Das Problem ist nicht allein die Menge des Weißraums, sondern seine Verteilung. Oben wird Information gestapelt, unten bleibt Platz übrig.

## 2.6 Vergleich mit dem mitgelieferten Marktführer-Bildschirm

| Aspekt | Marktführer-Bildschirm | Bisherige Autolupe-Entwürfe | Neue Entwürfe |
|---|---|---|---|
| Primäre Aufgabe | Bericht abrufen | Mehrere Aufgaben gleichzeitig | Besichtigung starten |
| Dominantes Element | FIN-Eingabe und Hauptaktion | FIN, Fahrzeug, Befund und Listen konkurrieren | Fahrzeug und Befund |
| Hauptaktion | In den Inhalt integriert | Schwebend in der Navigation | Oberhalb der Navigation |
| Visuelle Hierarchie | Klar | Zu flach | Stark reduziert |
| Navigation | Drei Einträge | Vier Einträge plus Hauptaktion | Vier Einträge |
| Informationsdichte | Niedrig | Hoch | Niedrig bis mittel |
| Eigenständiges Produktmotiv | FIN-Prüfung | Fahrzeugzeichnung | Fahrzeug mit zwölf Stationen |

**Sicher aus dem Screenshot:** Der Marktführer trennt die Hauptaufgabe deutlich von den erklärenden Informationen und der Navigation.

**Nicht sicher:** Ob diese Aufteilung höhere Abschlussraten, Umsätze oder langfristige Bindung erzeugt. Aus einem Screenshot lässt sich das nicht ableiten.

Ich würde vom Marktführer die Disziplin bei der Aufgabenpriorisierung übernehmen, aber nicht seine konkrete Farbwelt oder die große Eingabefläche.

Autolupe hat mit dem geführten Rundgang etwas visuell Interessanteres als eine FIN-Eingabe. Das sollte die Marke ausnutzen.

---

## 2.7 Platz 1 – Freilauf

**Meine Empfehlung für die nächste Designrunde ist Freilauf.**

Nicht, weil Blattgrün grundsätzlich besser wäre als Jadegrün. Sondern weil die Komposition das größte Potenzial besitzt, zu einem wiedererkennbaren Produktmerkmal zu werden.

| Entscheidung | Empfehlung |
|---|---|
| Grundkomposition | Freilauf |
| Fahrzeugillustration | Diagonale Draufsicht in der Garage |
| Markenfarbe | Blattgrün zunächst beibehalten |
| Warnfarbe | Karminrot, konsequent getrennt |
| Zahlendarstellung | Groß, leicht, proportional |
| Fahrzeugwechsel | Unauffällig in der Kopfzeile |
| Hauptaktion | Helle, vollbreite Fläche ohne Schwebeeffekt |
| Navigation | Vier Einträge, keine zusätzliche aktive Linie |
| Konkrete Mängel | Über die Stationen beziehungsweise den Bericht erreichbar |
| FIN | Fahrzeugdetails |
| Weitere Fahrzeuge | Fahrzeugauswahl |
| Fortschritt | Erst innerhalb der laufenden Besichtigung |

### Was ich vor einer endgültigen Entscheidung noch prüfen würde

Drei konkrete Risiken, keine weitere allgemeine Geschmacksrunde:

| Prüffrage | Vergleich | Konsequenz |
|---|---|---|
| Verstehen Nutzer sofort, welche Fahrzeugseite betroffen ist? | Freilauf gegen Flanke | Bei Orientierungsproblemen gewinnt Flanke. |
| Erkennen Nutzer den hellen Button zuverlässig als Hauptaktion? | Helle gegen etwas kräftigere Markenfläche | Gegebenenfalls Sättigung erhöhen, nicht Schatten hinzufügen. |
| Verstehen Nutzer, dass die drei Stellen aus einer früheren Besichtigung stammen? | Ergebnis mit und ohne Zeitbezug | Ergebniszustand eindeutiger formulieren. |

**Meine Schlussentscheidung:** Freilauf als gestalterischen Favoriten ausarbeiten, Flanke als sachlichen Gegenkandidaten behalten, Umlauf nicht weiterverfolgen.

Von den bisherigen drei Entwürfen würde ich keinen unverändert in die nächste Runde übernehmen.

Der entscheidende Fortschritt ist weder die neue Farbe noch die neue Schrift. Es ist der Wechsel von einem **vollständigen Fahrzeug-Dashboard zu einem klaren Startbildschirm für genau eine Aufgabe.**
