# Gegenlesen: frage-design-verabredet-stil-2

Stand: 2026-12-14 22:40 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-verabredet-stil-2-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-verabredet-soll.md docs/qualitaet/gegenlesen/eingabe/design-verabredet-stil-2/stil-A.png docs/qualitaet/gegenlesen/eingabe/design-verabredet-stil-2/stil-B.png docs/qualitaet/gegenlesen/eingabe/design-verabredet-stil-2/stil-C.png docs/qualitaet/gegenlesen/eingabe/design-verabredet-stil-2/stil-D.png · geschätzte Kosten: 0.62 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

# 1. Unabhängige Grundstile für PlanDuo

**Gestaltungsentscheidung:** PlanDuo sollte wie eine außergewöhnlich gut gestaltete App zur Wochenplanung wirken, nicht wie eine farblich abgewandelte Dating-App. Der Wunsch, etwas zu unternehmen, soll vor dem Wunsch entstehen, jemanden auszuwählen.

**Einordnung der Aussagen:**

- **Sicher:** Anforderungen aus dem Auftrag, Eigenschaften der mitgelieferten Bildschirmfotos und die nachfolgend definierten Gestaltungswerte.
- **Aus dem Gedächtnis:** Verfügbarkeit der gewählten Schriftfamilien bei Google Fonts. Nicht live überprüft.
- **Einschätzung:** Gestaltungsqualität, Eigenständigkeit, Zielgruppenwirkung und Punktbewertungen. Keine Ergebnisse aus Nutzertests.
- Die HTML-Entwürfe sind vollständige, eigenständige Prototypen. Ich kann sie hier nicht in einem Browser rendern oder pixelgenau abnehmen.

Die alte Programmheft-Ästhetik verwerfe ich vollständig. Alle drei Entwürfe verzichten außerdem auf Kartenstapel, Fortschrittsringe, dekorative Farbkreise und schwebende Schaltflächen mit Leuchteffekt.

## 1.1 Grundstil E – Doppelpunkt

**Idee:** Die Uhrzeit wird zum visuellen Eigentum von PlanDuo – mit einem charakteristischen zweifarbigen Doppelpunkt und einer ausgesprochen ruhigen, offenen Terminliste.

### Gestaltung

| Element | Hellmodus | Dunkelmodus |
|---|---|---|
| Hintergrund | `#FFFFFF` | `#101514` |
| Fläche | `#F3F8F6` | `#192320` |
| Akzent – Jade | `#007565` | `#54DCC0` |
| 2. Akzent – Minze | `#65DEB2` | `#98EBCF` |
| Schrift | `#17211F` | `#F1F7F5` |
| Neben-Schrift | `#586A65` | `#A8BCB5` |
| Linien | `#E3EBE8` | `#2B3935` |

| Merkmal | Festlegung |
|---|---|
| Schrift | Inter, 300 / 400 / 500 / 600 |
| Schriftgrößen | Uhrzeit 37 px, Überschrift 36 px, Aktivität 19 px, Metadaten 14–15 px |
| Ecken | 14 px bei Schaltflächen; keine umrahmten Plankarten |
| Schatten/Linien | Keine Schatten; offene, feine horizontale Linien |
| Markenzeichen 1 | Zweifarbiger Doppelpunkt aus leicht versetzten kurzen Strichen im Logo und jeder Uhrzeit |
| Markenzeichen 2 | Feste Uhrzeitspalte mit rechts anschließender Aktivität; Tagesnamen unterbrechen die Trennlinien |

**Warum das funktioniert:** Die eigene Formensprache entsteht aus dem wichtigsten Produktmerkmal und nicht aus einer aufgesetzten Illustration. Das ist auch bei ausgeschalteter Akzentfarbe noch erkennbar.

**Risiko:** Ohne sorgfältige typografische Umsetzung wirkt der Entwurf wie eine gewöhnliche Termin-App. Die Wärme muss aus den Aktivitäten und der Sprache kommen.

### Vollständiges HTML – `stil-E-doppelpunkt.html`

390 × 844 CSS-Pixel. Eigenständig, ausschließlich Inline-CSS, automatischer Dunkelmodus über `light-dark()` in unterstützenden Browsern. Die Navigation ist eine statische Darstellung.

```html
<!doctype html>
<html lang="de">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>PlanDuo – Doppelpunkt</title>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600&display=swap" rel="stylesheet">
</head>
<body style="margin:0;color-scheme:light dark;
  --bg:light-dark(#FFFFFF,#101514);
  --surface:light-dark(#F3F8F6,#192320);
  --accent:light-dark(#007565,#54DCC0);
  --second:light-dark(#65DEB2,#98EBCF);
  --ink:light-dark(#17211F,#F1F7F5);
  --muted:light-dark(#586A65,#A8BCB5);
  --line:light-dark(#E3EBE8,#2B3935);
  background:var(--bg);color:var(--ink);
  font-family:Inter,system-ui,sans-serif;">

<div style="width:390px;height:844px;box-sizing:border-box;
  display:grid;grid-template-rows:204px 550px 90px;
  background:var(--bg);overflow:hidden;">

  <header style="padding:51px 22px 0;box-sizing:border-box;">
    <div style="display:flex;align-items:center;justify-content:space-between;">
      <div style="display:flex;align-items:center;gap:8px;
        font-size:19px;font-weight:600;letter-spacing:-.7px;">
        <svg width="14" height="24" viewBox="0 0 14 24" aria-hidden="true">
          <path d="M9 3L7 9" stroke="var(--accent)"
            stroke-width="5" stroke-linecap="round"/>
          <path d="M6 15L4 21" stroke="var(--second)"
            stroke-width="5" stroke-linecap="round"/>
        </svg>
        PlanDuo
      </div>
      <div style="display:flex;align-items:center;gap:6px;
        font-size:15px;color:var(--muted);">
        Wien
        <svg width="13" height="8" viewBox="0 0 13 8">
          <path d="M1 1L6.5 6.5L12 1" fill="none"
            stroke="currentColor" stroke-width="1.5"
            stroke-linecap="round" stroke-linejoin="round"/>
        </svg>
      </div>
    </div>

    <h1 style="margin:22px 0 11px;font-weight:500;
      font-size:36px;line-height:43px;letter-spacing:-1.8px;">
      Wochenblatt
    </h1>

    <div style="display:flex;align-items:center;
      justify-content:space-between;font-size:14px;">
      <span style="color:var(--muted);">14.–20. Dez.</span>
      <span style="color:var(--accent);font-weight:500;">
        Noch 2 Bewerbungen frei
      </span>
    </div>
  </header>

  <main style="padding:7px 22px 0;box-sizing:border-box;">

    <section style="height:175px;">
      <div style="display:flex;gap:15px;align-items:center;
        font-size:15px;font-weight:500;color:var(--muted);">
        Donnerstag, 17.
        <span style="height:1px;background:var(--line);flex:1;"></span>
      </div>

      <article style="display:grid;grid-template-columns:112px 1fr;
        gap:13px;margin-top:23px;">
        <time datetime="2026-12-17T18:30" aria-label="18:30"
          style="display:flex;align-items:center;align-self:start;
          font-size:37px;font-weight:300;letter-spacing:-2px;
          line-height:44px;font-variant-numeric:tabular-nums;">
          18<svg width="13" height="27" viewBox="0 0 13 27"
            style="margin:0 2px;" aria-hidden="true">
            <path d="M8 5L7 10" stroke="var(--accent)"
              stroke-width="3.5" stroke-linecap="round"/>
            <path d="M6 17L5 22" stroke="var(--second)"
              stroke-width="3.5" stroke-linecap="round"/>
          </svg>30
        </time>
        <div style="padding-top:3px;">
          <h2 style="margin:0;font-size:19px;line-height:25px;
            font-weight:500;letter-spacing:-.65px;">
            Keramik bemalen
          </h2>
          <div style="font-size:15px;color:var(--muted);
            margin-top:8px;">Neubau</div>
          <div style="font-size:14px;color:var(--muted);
            margin-top:9px;line-height:20px;">
            Lena, 34
            <span style="margin:0 4px;">·</span>
            2 Bewerbungen
          </div>
        </div>
      </article>
    </section>

    <section style="height:175px;">
      <div style="display:flex;gap:15px;align-items:center;
        font-size:15px;font-weight:500;color:var(--muted);">
        Freitag, 18.
        <span style="height:1px;background:var(--line);flex:1;"></span>
      </div>

      <article style="display:grid;grid-template-columns:112px 1fr;
        gap:13px;margin-top:23px;">
        <time datetime="2026-12-18T20:00" aria-label="20:00"
          style="display:flex;align-items:center;align-self:start;
          font-size:37px;font-weight:300;letter-spacing:-2px;
          line-height:44px;font-variant-numeric:tabular-nums;">
          20<svg width="13" height="27" viewBox="0 0 13 27"
            style="margin:0 2px;" aria-hidden="true">
            <path d="M8 5L7 10" stroke="var(--accent)"
              stroke-width="3.5" stroke-linecap="round"/>
            <path d="M6 17L5 22" stroke="var(--second)"
              stroke-width="3.5" stroke-linecap="round"/>
          </svg>00
        </time>
        <div style="padding-top:3px;">
          <h2 style="margin:0;font-size:19px;line-height:25px;
            font-weight:500;letter-spacing:-.65px;">
            Jazz im kleinen Club
          </h2>
          <div style="font-size:15px;color:var(--muted);
            margin-top:8px;">Josefstadt</div>
          <div style="font-size:14px;color:var(--muted);
            margin-top:9px;line-height:20px;">
            David, 42
            <span style="margin:0 4px;">·</span>
            1 Bewerbung
          </div>
        </div>
      </article>
    </section>

    <section style="height:175px;">
      <div style="display:flex;gap:15px;align-items:center;
        font-size:15px;font-weight:500;color:var(--muted);">
        Samstag, 19.
        <span style="height:1px;background:var(--line);flex:1;"></span>
      </div>

      <article style="display:grid;grid-template-columns:112px 1fr;
        gap:13px;margin-top:23px;">
        <time datetime="2026-12-19T11:00" aria-label="11:00"
          style="display:flex;align-items:center;align-self:start;
          font-size:37px;font-weight:300;letter-spacing:-2px;
          line-height:44px;font-variant-numeric:tabular-nums;">
          11<svg width="13" height="27" viewBox="0 0 13 27"
            style="margin:0 2px;" aria-hidden="true">
            <path d="M8 5L7 10" stroke="var(--accent)"
              stroke-width="3.5" stroke-linecap="round"/>
            <path d="M6 17L5 22" stroke="var(--second)"
              stroke-width="3.5" stroke-linecap="round"/>
          </svg>00
        </time>
        <div style="padding-top:3px;">
          <h2 style="margin:0;font-size:19px;line-height:25px;
            font-weight:500;letter-spacing:-.65px;">
            Spaziergang &amp; Kaffee
          </h2>
          <div style="font-size:15px;color:var(--muted);
            margin-top:8px;">Leopoldstadt</div>
          <div style="font-size:14px;color:var(--muted);
            margin-top:9px;line-height:20px;">
            Mira, 38
            <span style="margin:0 4px;">·</span>
            0 Bewerbungen
          </div>
        </div>
      </article>
    </section>
  </main>

  <nav aria-label="Hauptnavigation"
    style="border-top:1px solid var(--line);box-sizing:border-box;
    background:var(--bg);padding-top:6px;">
    <svg width="390" height="60" viewBox="0 0 390 60"
      role="img" aria-label="Pläne, Meine, Vorschlagen, Treffen, Ich"
      style="font-family:inherit;font-size:12px;">
      <g fill="none" stroke-width="1.7"
        stroke-linecap="round" stroke-linejoin="round">
        <g stroke="var(--accent)">
          <path d="M26 10H46M26 17H42M26 24H38"/>
        </g>
        <g stroke="var(--muted)">
          <path d="M96 7H112V28L104 23L96 28Z"/>
          <path d="M277 10H295V27H277ZM281 7V13M291 7V13M277 16H295"/>
          <circle cx="354" cy="12" r="5"/>
          <path d="M344 28C344 18 364 18 364 28"/>
        </g>
      </g>
      <rect x="135" y="3" width="120" height="50" rx="14"
        fill="var(--accent)"/>
      <path d="M195 10V26M187 18H203" stroke="var(--bg)"
        stroke-width="2" stroke-linecap="round"/>
      <g text-anchor="middle" font-weight="500">
        <text x="36" y="45" fill="var(--accent)">Pläne</text>
        <text x="104" y="45" fill="var(--muted)">Meine</text>
        <text x="195" y="44" fill="var(--bg)">Vorschlagen</text>
        <text x="286" y="45" fill="var(--muted)">Treffen</text>
        <text x="354" y="45" fill="var(--muted)">Ich</text>
      </g>
    </svg>
  </nav>
</div>
</body>
</html>
```

---

## 1.2 Grundstil F – Stadtlinie

**Idee:** Die Woche erscheint als persönliche Route durch die Stadt – jeder vorgeschlagene Termin ist eine mögliche Haltestelle.

### Gestaltung

| Element | Hellmodus | Dunkelmodus |
|---|---|---|
| Hintergrund | `#F4F8FF` | `#10151E` |
| Fläche | `#FFFFFF` | `#171E29` |
| Akzent – Kobaltblau | `#2454D6` | `#90B1FF` |
| 2. Akzent – Himmel | `#83CAFF` | `#69B9F1` |
| Schrift | `#19202C` | `#F1F5FC` |
| Neben-Schrift | `#596779` | `#ADBACB` |
| Linien | `#E4EBF5` | `#303D50` |

| Merkmal | Festlegung |
|---|---|
| Schrift | Manrope, 300 / 400 / 500 / 600 |
| Schriftgrößen | Datum 40 px, Überschrift 36 px, Aktivität 21 px, Uhrzeit 19 px |
| Ecken | 26 px am Übergang von Kopf zu Inhalt, 16 px bei Schaltflächen |
| Schatten/Linien | Keine Schatten; fein gezeichnete, organisch gebogene Verbindungslinie |
| Markenzeichen 1 | Durchgehende Stadtlinie mit kurzen, horizontalen Haltestellen |
| Markenzeichen 2 | Große Tageszahl mit kleinem Wochentag links; Aktivität und Uhrzeit rechts |

**Warum das funktioniert:** Der Bildschirm zeigt keine Sammlung austauschbarer Angebote, sondern den Verlauf einer Woche. Das passt besonders gut zu einer urbanen Zielgruppe.

**Risiko:** Die Verbindungslinie darf nicht zu dominant werden. Sonst verwechselt man PlanDuo mit einer Verkehrs- oder Reise-App. Sie stellt ausdrücklich keine geografisch berechnete Route dar.

### Vollständiges HTML – `stil-F-stadtlinie.html`

```html
<!doctype html>
<html lang="de">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>PlanDuo – Stadtlinie</title>
  <link href="https://fonts.googleapis.com/css2?family=Manrope:wght@300;400;500;600&display=swap" rel="stylesheet">
</head>
<body style="margin:0;color-scheme:light dark;
  --bg:light-dark(#F4F8FF,#10151E);
  --surface:light-dark(#FFFFFF,#171E29);
  --accent:light-dark(#2454D6,#90B1FF);
  --second:light-dark(#83CAFF,#69B9F1);
  --ink:light-dark(#19202C,#F1F5FC);
  --muted:light-dark(#596779,#ADBACB);
  --line:light-dark(#E4EBF5,#303D50);
  font-family:Manrope,system-ui,sans-serif;
  background:var(--bg);color:var(--ink);">

<div style="width:390px;height:844px;display:grid;
  grid-template-rows:202px 552px 90px;
  background:var(--bg);overflow:hidden;">

  <header style="padding:49px 23px 0;box-sizing:border-box;">
    <div style="display:flex;align-items:center;justify-content:space-between;">
      <div style="display:flex;align-items:center;gap:8px;
        font-weight:600;font-size:19px;letter-spacing:-.6px;">
        <svg width="27" height="25" viewBox="0 0 27 25"
          aria-hidden="true">
          <path d="M3 3C3 3 5 13 13 13H24"
            fill="none" stroke="var(--accent)"
            stroke-width="3.3" stroke-linecap="round"/>
          <path d="M3 22C3 22 5 13 13 13"
            fill="none" stroke="var(--second)"
            stroke-width="3.3" stroke-linecap="round"/>
        </svg>
        PlanDuo
      </div>
      <div style="display:flex;align-items:center;gap:7px;
        color:var(--muted);font-size:15px;">
        Wien
        <svg width="12" height="8" viewBox="0 0 12 8">
          <path d="M1 1L6 6L11 1" fill="none"
            stroke="currentColor" stroke-width="1.5"
            stroke-linecap="round" stroke-linejoin="round"/>
        </svg>
      </div>
    </div>

    <h1 style="font-size:36px;line-height:45px;letter-spacing:-1.6px;
      font-weight:500;margin:20px 0 12px;">
      Wochenblatt
    </h1>

    <div style="display:flex;justify-content:space-between;
      align-items:center;font-size:14px;">
      <span style="color:var(--muted);">14.–20. Dez.</span>
      <span style="font-weight:600;color:var(--accent);">
        Noch 2 Bewerbungen frei
      </span>
    </div>
  </header>

  <main style="position:relative;background:var(--surface);
    border-radius:26px 26px 0 0;padding-top:42px;box-sizing:border-box;">

    <svg width="38" height="414" viewBox="0 0 38 414"
      style="position:absolute;left:65px;top:43px;"
      aria-hidden="true">
      <path d="M19 16
        C19 67 9 85 9 107
        S19 153 19 186
        C19 224 29 246 29 270
        S19 315 19 356"
        fill="none" stroke="var(--second)"
        stroke-width="1.6" stroke-linecap="round"/>
      <path d="M13 16H25M13 186H25M13 356H25"
        fill="none" stroke="var(--accent)"
        stroke-width="3.5" stroke-linecap="round"/>
    </svg>

    <article style="display:grid;grid-template-columns:65px 1fr;
      column-gap:41px;height:170px;padding-right:20px;">
      <div style="text-align:right;">
        <div style="font-size:15px;font-weight:500;
          color:var(--muted);line-height:23px;">Do</div>
        <div style="font-size:40px;line-height:49px;
          font-weight:300;letter-spacing:-1.9px;">17</div>
      </div>
      <div>
        <div style="display:flex;align-items:baseline;gap:10px;">
          <time datetime="2026-12-17T18:30"
            style="font-size:19px;line-height:30px;
            color:var(--accent);font-weight:500;">18:30</time>
          <span style="color:var(--muted);font-size:15px;">Neubau</span>
        </div>
        <h2 style="margin:10px 0 11px;font-size:21px;line-height:28px;
          font-weight:500;letter-spacing:-.7px;">Keramik bemalen</h2>
        <div style="font-size:14px;color:var(--muted);">
          Lena, 34
          <span style="margin:0 6px;">·</span>
          2 Bewerbungen
        </div>
      </div>
    </article>

    <article style="display:grid;grid-template-columns:65px 1fr;
      column-gap:41px;height:170px;padding-right:20px;">
      <div style="text-align:right;">
        <div style="font-size:15px;font-weight:500;
          color:var(--muted);line-height:23px;">Fr</div>
        <div style="font-size:40px;line-height:49px;
          font-weight:300;letter-spacing:-1.9px;">18</div>
      </div>
      <div>
        <div style="display:flex;align-items:baseline;gap:10px;">
          <time datetime="2026-12-18T20:00"
            style="font-size:19px;line-height:30px;
            color:var(--accent);font-weight:500;">20:00</time>
          <span style="color:var(--muted);font-size:15px;">Josefstadt</span>
        </div>
        <h2 style="margin:10px 0 11px;font-size:21px;line-height:28px;
          font-weight:500;letter-spacing:-.7px;">Jazz im kleinen Club</h2>
        <div style="font-size:14px;color:var(--muted);">
          David, 42
          <span style="margin:0 6px;">·</span>
          1 Bewerbung
        </div>
      </div>
    </article>

    <article style="display:grid;grid-template-columns:65px 1fr;
      column-gap:41px;height:170px;padding-right:20px;">
      <div style="text-align:right;">
        <div style="font-size:15px;font-weight:500;
          color:var(--muted);line-height:23px;">Sa</div>
        <div style="font-size:40px;line-height:49px;
          font-weight:300;letter-spacing:-1.9px;">19</div>
      </div>
      <div>
        <div style="display:flex;align-items:baseline;gap:10px;">
          <time datetime="2026-12-19T11:00"
            style="font-size:19px;line-height:30px;
            color:var(--accent);font-weight:500;">11:00</time>
          <span style="color:var(--muted);font-size:15px;">Leopoldstadt</span>
        </div>
        <h2 style="margin:10px 0 11px;font-size:21px;line-height:28px;
          font-weight:500;letter-spacing:-.7px;">Spaziergang &amp; Kaffee</h2>
        <div style="font-size:14px;color:var(--muted);">
          Mira, 38
          <span style="margin:0 6px;">·</span>
          0 Bewerbungen
        </div>
      </div>
    </article>
  </main>

  <nav aria-label="Hauptnavigation"
    style="border-top:1px solid var(--line);box-sizing:border-box;
    background:var(--surface);padding-top:6px;">
    <svg width="390" height="60" viewBox="0 0 390 60"
      role="img" aria-label="Pläne, Meine, Vorschlagen, Treffen, Ich"
      style="font-family:inherit;font-size:12px;">
      <g fill="none" stroke-width="1.7"
        stroke-linecap="round" stroke-linejoin="round">
        <g stroke="var(--accent)">
          <path d="M26 10H46M26 17H42M26 24H38"/>
        </g>
        <g stroke="var(--muted)">
          <path d="M96 7H112V28L104 23L96 28Z"/>
          <path d="M277 10H295V27H277ZM281 7V13M291 7V13M277 16H295"/>
          <circle cx="354" cy="12" r="5"/>
          <path d="M344 28C344 18 364 18 364 28"/>
        </g>
      </g>
      <rect x="135" y="3" width="120" height="50" rx="16"
        fill="var(--accent)"/>
      <path d="M195 10V26M187 18H203" stroke="var(--surface)"
        stroke-width="2" stroke-linecap="round"/>
      <g text-anchor="middle" font-weight="500">
        <text x="36" y="45" fill="var(--accent)">Pläne</text>
        <text x="104" y="45" fill="var(--muted)">Meine</text>
        <text x="195" y="44" fill="var(--surface)">Vorschlagen</text>
        <text x="286" y="45" fill="var(--muted)">Treffen</text>
        <text x="354" y="45" fill="var(--muted)">Ich</text>
      </g>
    </svg>
  </nav>
</div>
</body>
</html>
```

---

## 1.3 Grundstil G – Zusammenlauf

**Idee:** Zwei feine Linien laufen zwischen Tag und Uhrzeit zusammen – eine zurückhaltende visuelle Metapher für zwei Menschen, die sich zu einem konkreten Zeitpunkt treffen.

### Gestaltung

| Element | Hellmodus | Dunkelmodus |
|---|---|---|
| Hintergrund | `#FFFFFF` | `#181216` |
| Fläche | `#FFF3F7` | `#291D24` |
| Akzent – Beere | `#923456` | `#F1A8C1` |
| 2. Akzent – Blütenrosa | `#ED9EBA` | `#DA82A4` |
| Schrift | `#251D22` | `#FBF2F6` |
| Neben-Schrift | `#6B5D65` | `#C0ADB7` |
| Linien | `#F0E5EA` | `#3B2B34` |

| Merkmal | Festlegung |
|---|---|
| Schrift | DM Sans, 300 / 400 / 500 / 600 |
| Schriftgrößen | Überschrift 37 px, Uhrzeit 34 px, Aktivität 23 px, Metadaten 14 px |
| Ecken | 17 px bei Schaltflächen, ansonsten offene Flächen |
| Schatten/Linien | Keine Schatten; sehr feine Trennung der Tagesabschnitte |
| Markenzeichen 1 | Zwei asymmetrische, zusammenlaufende Kurven zwischen Tag und Uhrzeit |
| Markenzeichen 2 | Großzügige, fast bildschirmbreite Aktivität; persönliche Angaben stehen darunter in der zweiten Reihe |

**Warum das funktioniert:** Der Entwurf ist etwas emotionaler als E und F, ohne Herzen, romantische Illustrationen oder Dating-Klischees einzusetzen.

**Risiko:** Die Beerenfarbe kann trotz zurückhaltender Verwendung in Richtung Kosmetik- oder Wellness-App kippen. Deshalb bleibt die eigentliche Oberfläche nahezu vollständig weiß.

### Vollständiges HTML – `stil-G-zusammenlauf.html`

```html
<!doctype html>
<html lang="de">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>PlanDuo – Zusammenlauf</title>
  <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@300;400;500;600&display=swap" rel="stylesheet">
</head>
<body style="margin:0;color-scheme:light dark;
  --bg:light-dark(#FFFFFF,#181216);
  --surface:light-dark(#FFF3F7,#291D24);
  --accent:light-dark(#923456,#F1A8C1);
  --second:light-dark(#ED9EBA,#DA82A4);
  --ink:light-dark(#251D22,#FBF2F6);
  --muted:light-dark(#6B5D65,#C0ADB7);
  --line:light-dark(#F0E5EA,#3B2B34);
  font-family:'DM Sans',system-ui,sans-serif;
  color:var(--ink);background:var(--bg);">

<div style="width:390px;height:844px;display:grid;
  grid-template-rows:184px 510px 60px 90px;
  background:var(--bg);overflow:hidden;">

  <header style="padding:50px 23px 0;box-sizing:border-box;">
    <div style="display:flex;align-items:center;justify-content:space-between;">
      <div style="display:flex;align-items:center;gap:8px;
        font-size:20px;letter-spacing:-.7px;font-weight:600;">
        <svg width="29" height="24" viewBox="0 0 29 24"
          aria-hidden="true">
          <path d="M2 3C15 3 10 12 27 12"
            fill="none" stroke="var(--accent)"
            stroke-width="3" stroke-linecap="round"/>
          <path d="M2 21C15 21 10 12 27 12"
            fill="none" stroke="var(--second)"
            stroke-width="3" stroke-linecap="round"/>
        </svg>
        PlanDuo
      </div>
      <div style="display:flex;align-items:center;gap:6px;
        color:var(--muted);font-size:15px;">
        Wien
        <svg width="12" height="8" viewBox="0 0 12 8">
          <path d="M1 1L6 6L11 1" fill="none"
            stroke="currentColor" stroke-width="1.5"
            stroke-linejoin="round" stroke-linecap="round"/>
        </svg>
      </div>
    </div>

    <h1 style="margin:18px 0 4px;font-size:37px;line-height:44px;
      font-weight:500;letter-spacing:-1.7px;">
      Wochenblatt
    </h1>
    <div style="font-size:15px;color:var(--muted);">
      14.–20. Dezember
    </div>
  </header>

  <main style="padding:0 23px;box-sizing:border-box;">

    <article style="height:170px;box-sizing:border-box;
      padding-top:17px;border-top:1px solid var(--line);">
      <div style="display:flex;align-items:center;gap:15px;">
        <span style="font-size:16px;font-weight:500;
          white-space:nowrap;">Donnerstag, 17.</span>

        <svg viewBox="0 0 130 28" preserveAspectRatio="none"
          style="height:28px;flex:1;min-width:0;" aria-hidden="true">
          <path d="M1 4C54 4 52 14 129 14"
            fill="none" stroke="var(--accent)"
            stroke-width="1.4" stroke-linecap="round"/>
          <path d="M1 24C54 24 52 14 129 14"
            fill="none" stroke="var(--second)"
            stroke-width="1.4" stroke-linecap="round"/>
        </svg>

        <time datetime="2026-12-17T18:30"
          style="font-size:34px;font-weight:300;
          line-height:44px;letter-spacing:-1.5px;
          font-variant-numeric:tabular-nums;">
          18:30
        </time>
      </div>

      <h2 style="margin:10px 0 13px;font-size:23px;line-height:29px;
        letter-spacing:-.7px;font-weight:500;">
        Keramik bemalen
      </h2>
      <div style="display:flex;justify-content:space-between;
        gap:6px;color:var(--muted);font-size:14px;">
        <span>Neubau · Lena, 34</span>
        <span>2 Bewerbungen</span>
      </div>
    </article>

    <article style="height:170px;box-sizing:border-box;
      padding-top:17px;border-top:1px solid var(--line);">
      <div style="display:flex;align-items:center;gap:15px;">
        <span style="font-size:16px;font-weight:500;
          white-space:nowrap;">Freitag, 18.</span>

        <svg viewBox="0 0 130 28" preserveAspectRatio="none"
          style="height:28px;flex:1;min-width:0;" aria-hidden="true">
          <path d="M1 4C54 4 52 14 129 14"
            fill="none" stroke="var(--accent)"
            stroke-width="1.4" stroke-linecap="round"/>
          <path d="M1 24C54 24 52 14 129 14"
            fill="none" stroke="var(--second)"
            stroke-width="1.4" stroke-linecap="round"/>
        </svg>

        <time datetime="2026-12-18T20:00"
          style="font-size:34px;font-weight:300;
          line-height:44px;letter-spacing:-1.5px;
          font-variant-numeric:tabular-nums;">
          20:00
        </time>
      </div>

      <h2 style="margin:10px 0 13px;font-size:23px;line-height:29px;
        letter-spacing:-.7px;font-weight:500;">
        Jazz im kleinen Club
      </h2>
      <div style="display:flex;justify-content:space-between;
        gap:6px;color:var(--muted);font-size:14px;">
        <span>Josefstadt · David, 42</span>
        <span>1 Bewerbung</span>
      </div>
    </article>

    <article style="height:170px;box-sizing:border-box;
      padding-top:17px;border-top:1px solid var(--line);">
      <div style="display:flex;align-items:center;gap:15px;">
        <span style="font-size:16px;font-weight:500;
          white-space:nowrap;">Samstag, 19.</span>

        <svg viewBox="0 0 130 28" preserveAspectRatio="none"
          style="height:28px;flex:1;min-width:0;" aria-hidden="true">
          <path d="M1 4C54 4 52 14 129 14"
            fill="none" stroke="var(--accent)"
            stroke-width="1.4" stroke-linecap="round"/>
          <path d="M1 24C54 24 52 14 129 14"
            fill="none" stroke="var(--second)"
            stroke-width="1.4" stroke-linecap="round"/>
        </svg>

        <time datetime="2026-12-19T11:00"
          style="font-size:34px;font-weight:300;
          line-height:44px;letter-spacing:-1.5px;
          font-variant-numeric:tabular-nums;">
          11:00
        </time>
      </div>

      <h2 style="margin:10px 0 13px;font-size:23px;line-height:29px;
        letter-spacing:-.7px;font-weight:500;">
        Spaziergang &amp; Kaffee
      </h2>
      <div style="display:flex;justify-content:space-between;
        gap:6px;color:var(--muted);font-size:14px;">
        <span>Leopoldstadt · Mira, 38</span>
        <span>0 Bewerbungen</span>
      </div>
    </article>
  </main>

  <aside style="display:flex;justify-content:space-between;
    align-items:center;padding:0 23px;background:var(--surface);
    box-sizing:border-box;">
    <span style="font-size:14px;color:var(--muted);">Diese Woche</span>
    <span style="font-size:15px;font-weight:500;color:var(--accent);">
      Noch 2 Bewerbungen frei
    </span>
  </aside>

  <nav aria-label="Hauptnavigation"
    style="border-top:1px solid var(--line);box-sizing:border-box;
    background:var(--bg);padding-top:6px;">
    <svg width="390" height="60" viewBox="0 0 390 60"
      role="img" aria-label="Pläne, Meine, Vorschlagen, Treffen, Ich"
      style="font-family:inherit;font-size:12px;">
      <g fill="none" stroke-width="1.7"
        stroke-linecap="round" stroke-linejoin="round">
        <g stroke="var(--accent)">
          <path d="M26 10H46M26 17H42M26 24H38"/>
        </g>
        <g stroke="var(--muted)">
          <path d="M96 7H112V28L104 23L96 28Z"/>
          <path d="M277 10H295V27H277ZM281 7V13M291 7V13M277 16H295"/>
          <circle cx="354" cy="12" r="5"/>
          <path d="M344 28C344 18 364 18 364 28"/>
        </g>
      </g>
      <rect x="135" y="3" width="120" height="50" rx="17"
        fill="var(--accent)"/>
      <path d="M195 10V26M187 18H203" stroke="var(--bg)"
        stroke-width="2" stroke-linecap="round"/>
      <g text-anchor="middle" font-weight="500">
        <text x="36" y="45" fill="var(--accent)">Pläne</text>
        <text x="104" y="45" fill="var(--muted)">Meine</text>
        <text x="195" y="44" fill="var(--bg)">Vorschlagen</text>
        <text x="286" y="45" fill="var(--muted)">Treffen</text>
        <text x="354" y="45" fill="var(--muted)">Ich</text>
      </g>
    </svg>
  </nav>
</div>
</body>
</html>
```

## 1.4 Empfehlung vor dem gemeinsamen Vergleich

**Ich empfehle E – Doppelpunkt als Grundstil.**

| Entscheidungsfrage | E – Doppelpunkt | F – Stadtlinie | G – Zusammenlauf |
|---|---|---|---|
| Was sieht man zuerst? | Uhrzeit und Aktivität | Datum und Wochenverlauf | Aktivität und Uhrzeit |
| Markenwirkung | Präzise, frisch | Urban, ungewöhnlich | Warm, erwachsen |
| Nähe zum gewünschten Cal-AI-Gefühl | Sehr hoch | Hoch | Sehr hoch |
| Eigenständiges Gestaltungssystem | Hoch | Sehr hoch | Hoch |
| Eignung für lange Übersetzungen | Mittel | Mittel | Hoch |
| Skalierung auf viele Pläne | Sehr gut | Gut | Gut |
| Größtes Risiko | Terminverwaltung | Verkehrs-App | Wellness-App |

E hat den besten Zusammenhang zwischen **Produktversprechen und visueller Identität**. Der Doppelpunkt funktioniert vom App-Symbol über die Terminbestätigung bis zur Erinnerung. Er benötigt weder Illustrationen noch eine aggressive Markenfarbe.

F ist der interessantere Herausforderer, wenn maximale Eigenständigkeit das Hauptziel ist. G ist die emotionalere Alternative.

**Ein Vorbehalt für alle drei:** Die dargestellten großzügigen Abstände sind für drei Beispielpläne ausgelegt. Im echten Produkt muss die Liste mit mehreren Plänen pro Tag, langen Aktivitätstiteln, dynamischen Schriftgrößen und den acht vorgesehenen Sprachen getestet werden. Gleiche feste Zeilenhöhen wären dort ein Fehler.

---

# 2. Gemeinsame Bewertung aller sieben Grundstile

**Methodische Grenze:** Eine echte Blindprüfung kann ich nicht ehrlich behaupten. Die Herkunft der vier Bilder ist mir bekannt, und ich kenne meine eigenen Entwürfe. Außerdem liegen A–D als gerenderte Bilder, E–G dagegen als HTML vor. Ich bewerte deshalb nach demselben Raster, ohne Teil 1 nachträglich zu verändern. Die Bewertung von E–G ist bis zum Rendervergleich vorläufig.

## 2.1 Bewertungsmaßstab

Alle Kriterien gleich gewichtet. 1 = unzureichend, 3 = ordentlich, 5 = ausgezeichnet.

| Kürzel | Kriterium | Woran ich es festmache |
|---|---|---|
| A | Leicht und modern | Weißraum, Gewichte, visuelle Ruhe, frische Wirkung, Nähe zum gewünschten Cal-AI-Stil |
| B | Eigenständig | Wiedererkennbarkeit ohne Logo und Markenfarbe; keine austauschbare KI-App-Schablone |
| C | Produkt und Zielgruppe | Termin vor Person, nachvollziehbare Wochenstruktur, erwachsene Ansprache |
| D | Lesbarkeit und Klarheit | Textgrößen, Kontrast, Umbrüche, verständliche Navigation, Informationshierarchie |
| E | Agenturqualität | Durchgängiges Gestaltungssystem, Detailpräzision, kontrollierte Proportionen |

**Sperrkriterium A:** Ich setze mindestens 4 von 5 Punkten für die engere Auswahl an. Das ist meine Bewertungsentscheidung, keine vorgegebene Messgrenze.

## 2.2 Punktetabelle

**Alle Punkte sind fachliche Einschätzungen, keine gemessenen Nutzerpräferenzen.**

| Platz | Grundstil | A | B | C | D | E | Summe / 25 | Urteil |
|---:|---|---:|---:|---:|---:|---:|---:|---|
| **1** | **E – Doppelpunkt** | **5** | **4** | **5** | **5** | **4** | **23** | Favorit |
| **2** | **F – Stadtlinie** | **4** | **5** | **5** | **4** | **4** | **22** | Stärkste Eigenständigkeit |
| **3** | **G – Zusammenlauf** | **5** | **4** | **4** | **4** | **4** | **21** | Wärmste Alternative |
| 4 | A – Türkis/Weiß | 5 | 2 | 3 | 3 | 3 | **16** | Beste vorhandene Ausgangsbasis |
| 5 | D – Hellblau/Orange | 4 | 2 | 3 | 3 | 3 | **15** | Freundlich, aber generisch |
| 6 | B – Rosa/Violett | 4 | 2 | 3 | 3 | 2 | **14** | Zu nah an bekannten Dating-Mustern |
| 7 | C – Blau/Limette | 3 | 2 | 3 | 2 | 2 | **12** | Sperrkriterium nicht erfüllt |

Die Platzierung der drei eigenen Entwürfe an der Spitze ist wegen der genannten methodischen Einschränkungen **keine unabhängige Bestätigung**. Insbesondere die Lesbarkeits- und Agenturpunkte müssen am tatsächlichen Rendering überprüft werden.

## 2.3 Einzelkritik und jeweils zwei konkrete Verbesserungen

| Stil | Strenges Urteil | Verbesserung 1 | Verbesserung 2 |
|---|---|---|---|
| **A** | Sehr angenehm hell. Gute leichte Uhrzeiten. Der restliche Aufbau ist allerdings eine bekannte Dashboard-Schablone. | Fortschrittsring und graue Kontingentkarte durch eine einzige ruhige Textzeile ersetzen. | Karten und Bewerbungs-Pillen auflösen; Tagesabschnitte mit breiterer Aktivitätsspalte schaffen. |
| **B** | Ordentlich, aber Rosa plus Violett und die stark gerundeten Flächen erzeugen einen vorhersehbaren Dating-App-Eindruck. | Violett vollständig streichen und nur einen erwachseneren, deutlich gedämpften Hauptakzent behalten. | Graue Kartenflächen entfernen und die dadurch gewonnene Breite für Aktivitätstitel und größere Metadaten nutzen. |
| **C** | Unruhigste Typografie. Der Kopf beansprucht zu viel Platz; der dritte Plan verschwindet teilweise hinter der Navigation. | Überschrift auf eine klare Hauptzeile und eine untergeordnete Zahlenzeile reduzieren. | Rechte Bewerbungs-Pillen unter den Titel verschieben; Navigation mit eigenem, reserviertem Inhaltsabstand versehen. |
| **D** | Freundlich, aber wirkt eher wie ein Fitness-Tracker oder eine allgemeine Freizeit-App. Zu viele dekorative Rundungen. | Hellblauen Hintergrundverlauf und Kartenschatten entfernen; eine ruhige Flächenhierarchie herstellen. | Uhrzeiten in kontrastreicherer Schriftfarbe setzen und Orange ausschließlich für eine sinnvolle Zustandsanzeige verwenden. |
| **E** | Am klarsten auf den Termin konzentriert. Gefahr einer etwas nüchternen Kalenderästhetik. | Aktivitätstitel bei langen Texten kontrolliert zweizeilig umbrechen; Metadaten dürfen nicht in die Zeitspalte rutschen. | Den zweifarbigen Doppelpunkt optisch am echten Schriftbild ausrichten und für kleine Größen eine monochrome Variante entwickeln. |
| **F** | Eigenständigster Entwurf. Allerdings investiert die linke Datumsspalte relativ viel Breite in eine Information, die sich wiederholt. | Bei mehreren Plänen am selben Tag das Datum nur einmal zeigen und die Verbindungslinie entsprechend verkürzen. | Die Linie auf dichten Listen dezenter machen und die Scanbarkeit der eigentlichen Aktivität prüfen. |
| **G** | Erwachsen und leicht. Die wiederholten Kurven könnten bei längeren Listen dekorativ und mechanisch wirken. | Verbindungskurven nur einmal pro Tagesgruppe verwenden, nicht bei jedem einzelnen Plan. | Das Kontingent versuchsweise oben unterbringen; unten konkurriert es mit der zentralen Aktion „Vorschlagen“. |

## 2.4 Was an A–D grundsätzlich nicht überzeugt

Hier widerspreche ich dem Vorschlag deutlich: **A–D sind keine vier ausreichend unabhängigen Grundstile. Es sind überwiegend vier Farb- und Typografievarianten desselben Layouts.**

Das ist auf den mitgelieferten Bildschirmfotos direkt erkennbar.

| Beobachtung | Produkt- und Gestaltungsproblem |
|---|---|
| Identischer zweizeiliger Einstieg „Diese Woche / 12 Pläne in deiner Nähe“ | Zwei fast gleich gewichtete Überschriften konkurrieren um Aufmerksamkeit. |
| Identischer Fortschrittsring | Im Soll ausdrücklich ausgeschlossen. Außerdem wird eine Bewerbung damit wie ein zu erreichendes Fitnessziel dargestellt. |
| Identische abgerundete Tagesfilter | Funktional möglich, aber kein eigenständiges Gestaltungsmotiv. |
| Identische Dreispaltenstruktur pro Karte | Die Aktivität wird zwischen Uhrzeit und Bewerbungszahl eingequetscht. |
| Identische farbige Bewerbungs-Pillen | Die Konkurrenzsituation wird stärker hervorgehoben als die Person oder der Stadtteil. |
| Identisches zweifarbiges Punktlogo | Kein erkennbarer Bezug zu Plan, Termin oder Begegnung. |
| Vier weitgehend gleich aussehende leere Navigationssymbole | Die Bedienung ist noch nicht überzeugend ausgearbeitet. |
| Leuchtender Plusknopf ohne sichtbare Beschriftung | Die zentrale Produktaktion „Vorschlagen“ wird nicht ausdrücklich erklärt. |

### Zusätzlich: drei konkrete inhaltliche Fehler

**1. Die chronologische Ordnung stimmt nicht.**

In den vorliegenden Bildern ist Samstag ausgewählt. Die Termine erscheinen in der Reihenfolge 15:00, 19:30, 11:00. Für ein Wochenblatt ist das unlogisch, sofern keine andere Sortierung erklärt wird.

**2. Die sichtbare Tagesauswahl überschreitet die Kalenderwoche.**

Freitag, 18., bis Dienstag, 22., ist ein rollierender Zeitraum, keine einzelne Kalenderwoche. Das kann ein sinnvolles Produktkonzept sein – dann sollte die Überschrift aber nicht schlicht „Diese Woche“ lauten. Besonders problematisch wird diese Unklarheit beim wöchentlichen Bewerbungskontingent.

**3. Das Kontingent vermischt zwei unterschiedliche Vorgänge.**

„Noch 2 Bewerbungen frei“ und „Dein Plan ‚Flohmarkt‘ hat 2 Antworten“ stehen gemeinsam in einer Statusfläche. Gleichzeitig erscheint der Flohmarkt in der Liste. Dadurch entsteht vermeidbare Unklarheit:

- Welche Bewerbungen habe ich selbst noch zur Verfügung?
- Welche Antworten habe ich erhalten?
- Ist der angezeigte Flohmarkt mein eigener oder ein fremder Plan?

Ausgehende Bewerbungen gehören zum Kontingent. Eingehende Antworten gehören zu **Meine** – gegebenenfalls mit einer zurückhaltenden Benachrichtigung an diesem Navigationseintrag.

## 2.5 Gemeinsamer Platz 1–3 und Entscheidung

| Platz | Grundstil | Entscheidung |
|---:|---|---|
| **1** | **E – Doppelpunkt** | Als ersten funktionsfähigen iPhone-Prototyp umsetzen. |
| **2** | **F – Stadtlinie** | Als strukturell eigenständigen Gegenentwurf für den Nutzertest behalten. |
| **3** | **G – Zusammenlauf** | Als emotionalere Alternative testen, insbesondere hinsichtlich Wärme und Vertrauen. |

**Bester Entwurf der mitgelieferten Bilder: A.** Seine Helligkeit, die leichten Uhrzeiten und die zurückhaltende Grundfarbe sind überzeugend. Ich würde jedoch nicht einfach A weiter polieren. Sein Problem ist weniger die Farbe als die Informationsarchitektur.

Für die endgültige Entscheidung würde ich alle sieben Varianten mit **identischen Inhalten, identischer Bildschirmgröße und ohne sichtbare Stilbezeichnungen** rendern und tatsächlich blind vergleichen lassen. Der wichtigste Test wäre nicht „Welche App sieht schöner aus?“, sondern:

> „Du hast Samstagvormittag Zeit. Was könntest du unternehmen, in welchem Stadtteil, und wie oft kannst du dich diese Woche noch bewerben?“

Wenn ein Entwurf diese Frage schnell und fehlerfrei beantwortbar macht und trotzdem Lust auf das Treffen erzeugt, ist er der richtige Grundstil für PlanDuo.
