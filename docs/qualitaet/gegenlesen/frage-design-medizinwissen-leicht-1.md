# Gegenlesen: frage-design-medizinwissen-leicht-1

Stand: 2026-12-15 02:10 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-medizinwissen-leicht-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-medizinwissen-soll.md · geschätzte Kosten: 0.78 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Eigener Grundstil: „Leicht · Fundspur“

**Meine Wahl: Petrol-Türkis – nicht Himmelblau.** Genauer: ein dunkles, klares Petrol auf fast weißem Grund. TintaTempo soll sich wie ein hervorragend gestaltetes Lernwerkzeug anfühlen, nicht wie eine Gesundheits-App oder ein spielerischer Vokabeltrainer.

Das wichtigste gestalterische Merkmal leite ich unmittelbar aus dem Produktversprechen ab: **Jede Antwort lässt sich bis zu einer konkreten Stelle im eigenen Skript zurückverfolgen.** Das ist wertvoller als ein besonders hübsches Karteikartensymbol.

**Kennzeichnung im Folgenden:**  
**[Sicher]** Aus dem Auftrag ableitbar oder rechnerisch überprüfbar.  
**[Gedächtnis]** Bekanntes Fachwissen, hier nicht extern nachgeprüft.  
**[Urteil]** Meine gestalterische Einschätzung beziehungsweise Schätzung, keine Nutzerstudie.

### 1.1 Farbentscheidung

| Akzent | Urteil | Begründung |
|---|---|---|
| Himmelblau | Sehr gut, aber austauschbar | Zugänglich und frisch. Als alleinige Markenfarbe für eine Lern-App schwach differenzierend. |
| Violett | Gut | Passt zu anspruchsvollem Lernen, erinnert inzwischen aber stark an KI-Produkte. |
| Lila-Pink | Mittel | Eigenständig, aber für längere, konzentrierte Prüfungssitzungen unnötig modisch. |
| Koralle | Mittel | Menschlich und freundlich; konkurriert visuell mit dem wichtigen Fehlerrot. |
| **Petrol-Türkis** | **Meine Wahl** | Ruhig, präzise, fachlich, trotzdem nicht steril. Funktioniert hervorragend für Quellenmarkierungen und kleine Bedienelemente. |
| Limette | Schwach | Als heller Akzent schwierig lesbar, schnell Fitness- oder Gamification-Anmutung. |
| Schwarz | Gut | Sehr hochwertig umsetzbar, aber ohne zusätzliche Formensprache wenig eigene Identität. |

**[Urteil]** Petrol birgt seinerseits ein Verwechslungsrisiko mit Medizin-Apps. Deshalb würde ich ausdrücklich keine medizinischen Kreuze, Herzkurven, Stethoskope oder türkis eingefärbten Illustrationen verwenden.

### 1.2 Gestaltungswerte

| Element | Festlegung |
|---|---|
| Hintergrund | `#F7F8FA` |
| Karten | `#FFFFFF` |
| Primärtext | `#172125` |
| Sekundärtext | `#626E75` |
| Akzent | `#006F68` |
| Akzent, zurückgenommen | `#E5F4F1` |
| Akzent, Dunkelmodus | `#59D7C8` |
| Falsch | `#BC3543` auf `#FFF2F3` |
| Trennlinien | `#E8EBEE` |
| Kartenradius | 20 px |
| Antwortzeilen | 16 px |
| Außenabstand | 20 px |
| Karteninnenabstand | 18 px |
| Hauptknopf | 54 px hoch, vollständig gerundet |
| Haupttitel | 32 px, Gewicht 650 |
| Abschnittstitel | 19 px, Gewicht 600 |
| Fließtext | 16–17 px |
| Zusatzinformation | 13–14 px |
| Große Lernzahl | 86 px, Gewicht 350, gerundete Systemschrift |

**Ein konkreter Einwand gegen den Claude-Entwurf:** Das vorgeschlagene Himmelblau ist als gefüllter Hauptknopf mit weißer Beschriftung problematisch.

| Farbpaar | Kontrast, berechnet |
|---|---:|
| Weiß auf Himmelblau `#1A8FE3` | 3,45 : 1 |
| Weiß auf meinem Petrol `#006F68` | 6,05 : 1 |
| Weiß auf Fehlerrot `#E5484D` | ca. 3,9 : 1 |

**[Sicher]** Berechnung nach relativer sRGB-Luminanz.  
**[Gedächtnis]** WCAG AA verlangt für gewöhnlichen Text grundsätzlich 4,5 : 1, für ausreichend große Schrift 3 : 1. Das ist ein sinnvoller Qualitätsmaßstab, keine Behauptung über eine automatische App-Store-Ablehnung.

Himmelblau ist damit nicht verboten. Man muss aber zwischen dekorativem Akzent und einer lesbaren Knopffarbe unterscheiden.

### 1.3 Drei eigene Markenzeichen

| Markenzeichen | Ausführung | Funktion |
|---|---|---|
| **Fundklammer** | Zwei gegenüberliegende, abgerundete Aufnahme-Ecken um eine konkrete Textstelle, dazwischen eine sehr helle Petrolmarkierung. | Verbindet App-Symbol, Fotoergebnis und Begründung. |
| **Stapelspur** | Schmale, versetzt übereinanderliegende Kapseln neben der großen Fällig-Zahl. | Zeigt die Arbeitsmenge, ohne ein zusätzliches Statistikmodul zu benötigen. |
| **Prüfungslinie** | Horizontale Tagesstriche mit unterschiedlich langen Abschnittsmarkierungen und ausgeschriebenen Fächern. | Zeigt nicht nur die verbleibende Zeit, sondern auch, was wann gelernt wird. |

Hinzu kommt in der Analyse die **Fehlerspur**: die letzten Antworten je Fach in zeitlicher Reihenfolge. Sie zeigt, ob jemand gerade besser oder schlechter wird. Ein Prozentbalken kann das nicht.

**Bewusster Widerspruch zum älteren Soll-Konzept:** Die dort pauschal verbotenen runden Karten widersprechen dem neuen Standard. Ich verwende die Karten des neuen Standards, aber nicht als Ansammlung beliebiger Dashboard-Kacheln. Eine Karte gehört jeweils zu einem zusammenhängenden Arbeitsgegenstand. Die Hauptzahl auf dem Start liegt beispielsweise frei auf dem Hintergrund.

### 1.4 CSS-Variablen

Die folgenden Werte sind auch im ausführbaren HTML unter Punkt 2 enthalten.

```css
--bg: #F7F8FA;
--surface: #FFFFFF;
--ink: #172125;
--muted: #626E75;
--line: #E8EBEE;

--accent: #006F68;
--accent-soft: #E5F4F1;
--accent-darkmode: #59D7C8;

--wrong: #BC3543;
--wrong-soft: #FFF2F3;

--card: 20px;
--answer: 16px;
--pill: 999px;
--gutter: 20px;
--inset: 18px;

--font: -apple-system, BlinkMacSystemFont,
        "SF Pro Display", "Segoe UI", sans-serif;
--numbers: ui-rounded, "SF Pro Rounded",
           -apple-system, sans-serif;
```

---

## 2. HTML-Entwürfe – fünf Bildschirme à 390 × 844

### Gestaltungsentscheidung je Bildschirm

| Bildschirm | Wichtigste Information | Hauptaktion | Bewusst weggelassen |
|---|---|---|---|
| **2.1 Lernen** | 24 Aufgaben heute, etwa 14 Minuten | Lernrunde starten | Begrüßung, Streak, Punkte, Suchfeld |
| **2.2 Fotoergebnis** | Was wurde aus meinem Material erzeugt? Stimmt es? | Stapel speichern | Erfolgskonfetti, KI-Illustration, erfundene Vertrauensprozente |
| **2.3 Fallfrage** | Warum war meine Antwort falsch? | Zweite Antwort prüfen | Vorzeitige Auflösung, dekorativer Timer |
| **2.4 Skripte** | Eigene Materialien und ihre Fundstellen | Stapel öffnen | Ordner-Kachelraster, separate Export-Startseite |
| **2.5 Ich** | Lernentwicklung und persönliche Einstellungen | Kontextabhängig | Profilbild, Ranglisten, erfundener Lernscore |

**Ausführung:** Der folgende Block ist eine vollständige HTML-Datei. Als `tintatempo-fundspur.html` speichern und im Browser öffnen. Die fünf Bildschirme stehen je nach Fensterbreite neben- oder untereinander.

- Exakt 390 × 844 CSS-Pixel je Bildschirm.
- Ausschließlich Inline-CSS, keine Stylesheets, keine externen Ressourcen.
- Systemschrift und selbst gezeichnete, eingebettete SVG-Symbole.
- Gemeinsame SVG-Definitionen für Menü, App-Zeichen und Fundstelle.
- Statische Designprototypen, keine funktionierende Lern- oder Kameralogik.
- Die abgebildete Skriptstelle ist ein eigens gesetztes Beispiel, kein angebliches Nutzerfoto.

**[Sicher]** Die Abmessungen sind im Code festgelegt. **Nicht verifiziert:** Ich habe hier keinen Browser zur Verfügung, um den tatsächlichen Font-Umbruch auf einem iPhone oder einen Screenshot-Vergleich zu prüfen.

```html
<!doctype html>
<html lang="de">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>TintaTempo – Leicht · Fundspur</title>
</head>

<body style="
  --bg:#F7F8FA;
  --surface:#FFFFFF;
  --ink:#172125;
  --muted:#626E75;
  --line:#E8EBEE;
  --accent:#006F68;
  --accent-soft:#E5F4F1;
  --accent-darkmode:#59D7C8;
  --wrong:#BC3543;
  --wrong-soft:#FFF2F3;
  --card:20px;
  --answer:16px;
  --pill:999px;
  --gutter:20px;
  --inset:18px;
  --font:-apple-system,BlinkMacSystemFont,'SF Pro Display',
         'Segoe UI',sans-serif;
  --numbers:ui-rounded,'SF Pro Rounded',-apple-system,sans-serif;
  margin:0;
  padding:24px;
  background:#DFE4E8;
  color:var(--ink);
  font:16px/1.35 var(--font);
  -webkit-font-smoothing:antialiased;
">

<!-- Gemeinsame, selbst gezeichnete SVG-Bausteine -->
<svg xmlns="http://www.w3.org/2000/svg"
     width="0" height="0"
     style="position:absolute;overflow:hidden"
     aria-hidden="true">
<defs>

  <!-- App-Zeichen: Aufnahme-Ecken und angekreuzte Antwort -->
  <g id="marke" fill="none" stroke="currentColor"
     stroke-width="2.2" stroke-linecap="round"
     stroke-linejoin="round">
    <path d="M3 10V6Q3 3 6 3H10
             M20 3H24Q27 3 27 6V10
             M27 20V24Q27 27 24 27H20
             M10 27H6Q3 27 3 24V20"/>
    <rect x="8" y="8" width="14" height="14" rx="4"/>
    <path d="M11 15L14 18L20 11.5"/>
  </g>

  <g id="pfeil" fill="none" stroke="currentColor"
     stroke-width="1.8" stroke-linecap="round"
     stroke-linejoin="round">
    <path d="M4 2L10 8L4 14"/>
  </g>

  <g id="lupe" fill="none" stroke="currentColor"
     stroke-width="1.8" stroke-linecap="round">
    <circle cx="9" cy="9" r="6"/>
    <path d="M13.5 13.5L19 19"/>
  </g>

  <g id="export" fill="none" stroke="currentColor"
     stroke-width="1.7" stroke-linecap="round"
     stroke-linejoin="round">
    <path d="M10 13V2M5 7L10 2L15 7
             M4 10H2V18Q2 20 4 20H16Q18 20 18 18V10H16"/>
  </g>

  <g id="richtig">
    <rect width="23" height="23" rx="7"
          fill="var(--accent-soft)"/>
    <path d="M6 11.5L10 15.5L17 7.5"
          fill="none" stroke="var(--accent)"
          stroke-width="1.8" stroke-linecap="round"
          stroke-linejoin="round"/>
  </g>

  <g id="falsch">
    <rect width="23" height="23" rx="7"
          fill="var(--wrong-soft)"/>
    <path d="M8 8L15 15M15 8L8 15"
          fill="none" stroke="var(--wrong)"
          stroke-width="1.8" stroke-linecap="round"/>
  </g>

  <!-- Statusleiste -->
  <g id="status" fill="var(--ink)">
    <text x="33" y="30" font-size="16"
          font-weight="600">9:41</text>
    <g transform="translate(284 18)">
      <rect x="0" y="8" width="3" height="4" rx="1"/>
      <rect x="5" y="6" width="3" height="6" rx="1"/>
      <rect x="10" y="3" width="3" height="9" rx="1"/>
      <rect x="15" y="0" width="3" height="12" rx="1"/>
    </g>
    <g transform="translate(309 18)"
       stroke="var(--ink)" fill="none"
       stroke-linecap="round" stroke-width="2">
      <path d="M0 3Q8 -3 16 3M3 6Q8 2 13 6M6 9Q8 7 10 9"/>
      <circle cx="8" cy="12" r="1" fill="var(--ink)"/>
    </g>
    <rect x="333" y="18" width="24" height="12"
          rx="3.5" fill="none" stroke="var(--ink)"/>
    <rect x="335" y="20" width="20" height="8" rx="2"/>
    <rect x="358.5" y="21" width="2" height="6" rx="1"/>
  </g>

  <!-- Navigation: bewusst mittiger Foto-Knopf -->
  <g id="navigation">
    <rect width="390" height="88" fill="white"/>
    <path d="M0 .5H390" stroke="var(--line)"/>

    <g transform="translate(46 0)"
       color="var(--lernen,var(--muted))">
      <g stroke="currentColor" fill="none"
         stroke-width="1.8" stroke-linejoin="round"
         stroke-linecap="round">
        <rect x="-10" y="12" width="20" height="15" rx="4"/>
        <path d="M-5 19L-1 23L5 16M-7 31H7"/>
      </g>
      <text text-anchor="middle" y="49" font-size="12"
            fill="currentColor" font-weight="550">Lernen</text>
    </g>

    <g transform="translate(121 0)"
       color="var(--skripte,var(--muted))">
      <g stroke="currentColor" fill="none"
         stroke-width="1.8" stroke-linecap="round">
        <rect x="-7" y="11" width="15" height="18" rx="3"/>
        <path d="M-11 15V29Q-11 32 -8 32H3
                 M-3 16H4M-3 20H4M-3 24H1"/>
      </g>
      <text text-anchor="middle" y="49" font-size="12"
            fill="currentColor" font-weight="550">Skripte</text>
    </g>

    <g transform="translate(195 0)">
      <rect x="-27" y="6" width="54" height="48" rx="18"
            fill="var(--accent-soft)"/>
      <g transform="translate(-15 15)" color="var(--accent)">
        <use href="#marke"/>
      </g>
    </g>

    <g transform="translate(302 0)"
       color="var(--ich,var(--muted))">
      <g stroke="currentColor" fill="none"
         stroke-width="1.8" stroke-linecap="round">
        <circle cy="16" r="5"/>
        <path d="M-10 31Q-9 23 0 23Q9 23 10 31"/>
      </g>
      <text text-anchor="middle" y="49" font-size="12"
            fill="currentColor" font-weight="550">Ich</text>
    </g>

    <rect x="128" y="76" width="134" height="5"
          rx="2.5" fill="#172125"/>
  </g>

  <g id="rahmen">
    <use href="#status"/>
    <use href="#navigation" y="756"/>
  </g>

  <!-- Muster eines fotografierten Skriptausschnitts -->
  <clipPath id="fotoausschnitt">
    <rect width="312" height="82" rx="12"/>
  </clipPath>

  <g id="fundstelle" clip-path="url(#fotoausschnitt)">
    <rect width="312" height="82" fill="#E9EDF0"/>
    <g transform="rotate(-1.25 156 41)">
      <rect x="7" y="-8" width="298" height="105"
            fill="#F9FAFB"/>
      <g font-size="12.5" fill="#576269">
        <text x="19" y="10">… Ende der Anspannungsphase.</text>
        <text x="19" y="76">Es folgt die Austreibungsphase …</text>
      </g>
      <rect x="15" y="19" width="279" height="38"
            rx="3" fill="#D8EEE9"/>
      <g font-size="12.5" fill="#263B3B">
        <text x="19" y="34">
          Übersteigt der Druck im linken Ventrikel
        </text>
        <text x="19" y="51">
          den Aortendruck, öffnet sich die Aortenklappe.
        </text>
      </g>
      <path d="M12 30V21Q12 16 17 16H27
               M297 46V55Q297 60 292 60H282"
            stroke="var(--accent)" stroke-width="2"
            stroke-linecap="round" fill="none"/>
    </g>
  </g>

  <!-- Sieben Tagesstriche -->
  <g id="woche" stroke="#AFBCBF" stroke-width="1.2">
    <path d="M0 0V16M10 5V16M20 5V16M30 5V16
             M40 5V16M50 5V16M60 5V16"/>
  </g>

</defs>
</svg>

<main style="
  display:flex;
  flex-wrap:wrap;
  gap:28px;
  justify-content:center;
  align-items:flex-start;
">

<!-- ===================================================
     2.1 START / LERNEN
     =================================================== -->

<section aria-label="Lernen" style="
  width:390px;height:844px;flex:none;
  position:relative;overflow:hidden;
  background:var(--bg);
  --lernen:var(--accent);
">
  <svg width="390" height="844" aria-hidden="true"
       style="position:absolute;inset:0;pointer-events:none">
    <use href="#rahmen"/>
  </svg>

  <div style="position:absolute;inset:52px 20px 88px">

    <div style="
      display:flex;align-items:center;
      justify-content:space-between;
      height:34px;margin-top:8px;
    ">
      <div style="
        display:flex;align-items:center;gap:9px;
        font-size:19px;font-weight:650;letter-spacing:-.6px;
      ">
        <svg width="29" height="29" viewBox="0 0 30 30"
             style="color:var(--accent)">
          <use href="#marke"/>
        </svg>
        TintaTempo
      </div>
      <span style="color:var(--muted);font-size:14px">
        Di., 15. Dez.
      </span>
    </div>

    <div style="
      display:flex;align-items:center;
      justify-content:space-between;
      margin-top:32px;
    ">
      <h1 style="
        margin:0;font-size:32px;line-height:38px;
        font-weight:650;letter-spacing:-1.25px;
      ">Heute fällig</h1>
      <span style="
        color:var(--accent);font-size:15px;font-weight:550;
      ">Anpassen</span>
    </div>

    <div style="
      display:flex;align-items:center;
      justify-content:space-between;
      margin-top:10px;height:96px;
    ">
      <div style="
        font-family:var(--numbers);
        font-size:86px;font-weight:350;line-height:1;
        letter-spacing:-5px;
        font-variant-numeric:tabular-nums;
      ">24</div>

      <!-- Sechs Stapelspuren für je vier Aufgaben -->
      <svg width="148" height="84" viewBox="0 0 148 84"
           role="img" aria-label="24 Aufgaben in sechs Vierergruppen">
        <rect x="34" y="66" width="108" height="9" rx="4.5"
              fill="#D3E6E3"/>
        <rect x="28" y="54" width="114" height="9" rx="4.5"
              fill="#BBDDD7"/>
        <rect x="22" y="42" width="120" height="9" rx="4.5"
              fill="#92CBC1"/>
        <rect x="16" y="30" width="126" height="9" rx="4.5"
              fill="#60B2A5"/>
        <rect x="10" y="18" width="132" height="9" rx="4.5"
              fill="#2E9387"/>
        <rect x="4" y="6" width="138" height="9" rx="4.5"
              fill="var(--accent)"/>
      </svg>
    </div>

    <div style="
      margin-top:5px;color:var(--muted);
      font-size:16px;line-height:22px;
    ">
      18 Karten · 6 Fallfragen · ca. 14 Min.
    </div>

    <div style="
      margin-top:24px;height:54px;
      border-radius:var(--pill);
      background:var(--accent);color:white;
      display:flex;align-items:center;justify-content:center;
      font-size:17px;font-weight:600;letter-spacing:-.25px;
    ">Lernrunde starten</div>

    <!-- Prüfungsplan -->
    <div style="
      margin-top:32px;padding:18px;
      background:white;border:1px solid var(--line);
      border-radius:var(--card);
    ">
      <div style="
        display:flex;align-items:center;
        justify-content:space-between;
      ">
        <span style="
          font-size:19px;font-weight:600;letter-spacing:-.45px;
        ">Prüfung am 12. Jan.</span>
        <span style="
          font-size:15px;font-weight:600;color:var(--accent);
        ">28 Tage</span>
      </div>

      <svg width="312" height="78" viewBox="0 0 312 78"
           style="display:block;margin-top:15px"
           role="img"
           aria-label="Vier Wochen: Herz, Niere, Pharma und Wiederholung">
        <g font-size="12.5" fill="var(--muted)">
          <text x="11" y="13" fill="var(--accent)"
                font-weight="600">Herz</text>
          <text x="81" y="13">Niere</text>
          <text x="151" y="13">Pharma</text>
          <text x="221" y="13">Mix</text>
        </g>
        <rect x="11" y="21" width="64" height="4" rx="2"
              fill="var(--accent)"/>
        <rect x="81" y="21" width="64" height="4" rx="2"
              fill="#B9D9D4"/>
        <rect x="151" y="21" width="64" height="4" rx="2"
              fill="#B9D9D4"/>
        <rect x="221" y="21" width="70" height="4" rx="2"
              fill="#B9D9D4"/>

        <use href="#woche" x="11" y="33"/>
        <use href="#woche" x="81" y="33"/>
        <use href="#woche" x="151" y="33"/>
        <use href="#woche" x="221" y="33"/>

        <path d="M11 30V53M291 30V53"
              stroke="var(--accent)" stroke-width="2"
              stroke-linecap="round"/>
        <g font-size="12" fill="var(--muted)">
          <text x="11" y="70">Heute</text>
          <text x="291" y="70" text-anchor="end">12. Jan.</text>
        </g>
      </svg>

      <div style="
        display:flex;justify-content:space-between;
        align-items:center;margin-top:8px;
        color:var(--accent);font-size:15px;font-weight:550;
      ">
        Fahrplan ansehen
        <svg width="14" height="16" style="color:var(--accent)">
          <use href="#pfeil"/>
        </svg>
      </div>
    </div>

    <div style="
      margin-top:26px;font-size:19px;
      font-weight:600;letter-spacing:-.45px;
    ">Gezielt üben</div>

    <div style="
      margin-top:11px;padding:15px 18px;
      border:1px solid var(--line);border-radius:20px;
      background:white;display:flex;align-items:center;
      justify-content:space-between;
    ">
      <div>
        <div style="font-size:17px;font-weight:600">Herzzyklus</div>
        <div style="font-size:14px;color:var(--muted);margin-top:4px">
          3 der letzten 5 Fragen falsch
        </div>
      </div>
      <svg width="14" height="16" style="color:var(--muted)">
        <use href="#pfeil"/>
      </svg>
    </div>

  </div>
</section>


<!-- ===================================================
     2.2 ERGEBNIS NACH FOTO
     =================================================== -->

<section aria-label="Ergebnis nach Foto" style="
  width:390px;height:844px;flex:none;
  position:relative;overflow:hidden;
  background:var(--bg);
">
  <svg width="390" height="844" aria-hidden="true"
       style="position:absolute;inset:0;pointer-events:none">
    <use href="#rahmen"/>
  </svg>

  <div style="
    position:absolute;inset:52px 20px 88px;
    display:flex;flex-direction:column;
  ">

    <div style="
      display:flex;align-items:center;
      justify-content:space-between;
      height:40px;flex:none;
      font-size:15px;
    ">
      <span style="color:var(--accent)">‹ Zurück</span>
      <span style="color:var(--muted)">Aus 2 Fotos</span>
    </div>

    <div style="
      display:flex;justify-content:space-between;
      align-items:center;margin-top:13px;
    ">
      <h1 style="
        margin:0;font-size:32px;font-weight:650;
        letter-spacing:-1.2px;line-height:38px;
      ">Herzzyklus</h1>
      <span style="font-size:14px;color:var(--accent)">
        Umbenennen
      </span>
    </div>

    <div style="
      margin-top:4px;color:var(--muted);
      font-size:15px;line-height:22px;
    ">12 Karten und 4 Fallfragen erstellt</div>

    <div style="
      margin-top:18px;padding:4px;
      display:flex;align-items:center;
      background:#E9EDF0;border-radius:14px;
      height:36px;flex:none;
      font-size:15px;font-weight:550;
    ">
      <div style="flex:1;text-align:center;color:var(--muted)">
        Karten · 12
      </div>
      <div style="
        flex:1;background:white;border-radius:11px;
        text-align:center;line-height:36px;
        color:var(--ink);
      ">Fallfragen · 4</div>
    </div>

    <div style="
      margin-top:14px;padding:18px 18px 0;
      border:1px solid var(--line);
      border-radius:var(--card);background:white;
    ">
      <div style="
        display:flex;justify-content:space-between;
        align-items:center;font-size:14px;
        color:var(--muted);line-height:20px;
      ">
        <span>Frage 1 von 4</span>
        <span style="color:var(--accent);font-weight:550">
          Vorschau ›
        </span>
      </div>

      <div style="
        margin-top:12px;font-size:20px;font-weight:600;
        letter-spacing:-.5px;line-height:26px;
      ">
        Wann öffnet sich die Aortenklappe?
      </div>

      <div style="
        margin-top:9px;font-size:16px;line-height:22px;
        color:#46545A;
      ">
        Wenn der Druck im linken Ventrikel den
        Aortendruck übersteigt.
      </div>

      <div style="
        margin-top:20px;display:flex;
        align-items:center;justify-content:space-between;
        font-size:13.5px;line-height:20px;
      ">
        <span style="font-weight:600;color:var(--accent)">
          Foto 2 · Abschnitt 3
        </span>
        <span style="color:var(--muted)">Vergrößern</span>
      </div>

      <svg width="312" height="82" viewBox="0 0 312 82"
           role="img" aria-label="Markierte Fundstelle im Skript"
           style="display:block;margin-top:8px;max-width:100%">
        <use href="#fundstelle"/>
      </svg>

      <div style="
        margin-top:14px;border-top:1px solid var(--line);
        display:flex;align-items:center;justify-content:space-between;
        height:50px;font-size:15px;font-weight:500;
      ">
        <span style="color:var(--accent)">Bearbeiten</span>
        <span style="color:var(--muted)">Verwerfen</span>
        <span style="color:var(--accent)">Weiter ›</span>
      </div>
    </div>

    <div style="
      display:flex;align-items:center;justify-content:space-between;
      margin-top:10px;height:48px;flex:none;
      padding:0 4px;
    ">
      <span style="font-size:16px;font-weight:550">
        9 Fachbegriffe prüfen
      </span>
      <svg width="14" height="16" style="color:var(--muted)">
        <use href="#pfeil"/>
      </svg>
    </div>

    <div style="
      margin-top:auto;margin-bottom:20px;
      height:54px;flex:none;border-radius:var(--pill);
      background:var(--accent);color:white;
      display:flex;align-items:center;justify-content:center;
      font-size:17px;font-weight:600;
    ">Stapel speichern</div>

  </div>
</section>


<!-- ===================================================
     2.3 FALLFRAGE – FALSCH, ZWEITE CHANCE
     =================================================== -->

<section aria-label="Fallfrage im zweiten Versuch" style="
  width:390px;height:844px;flex:none;
  position:relative;overflow:hidden;
  background:var(--bg);
  --lernen:var(--accent);
">
  <svg width="390" height="844" aria-hidden="true"
       style="position:absolute;inset:0;pointer-events:none">
    <use href="#rahmen"/>
  </svg>

  <div style="
    position:absolute;inset:52px 20px 88px;
    display:flex;flex-direction:column;
  ">

    <div style="
      display:flex;align-items:center;
      justify-content:space-between;
      height:40px;flex:none;
    ">
      <span style="font-size:15px;color:var(--accent)">
        ‹ Beenden
      </span>
      <span style="font-size:15px;color:var(--muted)">
        Lernmodus · 3 von 24
      </span>
    </div>

    <div style="
      margin-top:14px;display:flex;
      justify-content:space-between;align-items:center;
      font-size:15px;line-height:22px;
    ">
      <span style="color:var(--muted)">Herzzyklus</span>
      <span style="color:var(--accent);font-weight:600">
        2. Versuch
      </span>
    </div>

    <h1 style="
      margin:10px 0 0;
      font-size:21px;font-weight:600;
      line-height:27px;letter-spacing:-.55px;
    ">
      Im Herzmodell steigt der Druck im linken Ventrikel
      über den Aortendruck. Was passiert jetzt?
    </h1>

    <div style="
      height:46px;flex:none;display:flex;
      justify-content:space-between;align-items:center;
      font-size:14px;
    ">
      <span style="color:var(--muted)">Eine Antwort wählen</span>
      <span style="
        display:flex;align-items:center;gap:7px;
        color:var(--accent);font-weight:500;
      ">
        <svg width="20" height="20" viewBox="0 0 20 20">
          <path d="M14 5Q13 2 9 3Q4 3 5 7Q5 9 10 10
                   Q15 11 15 14Q15 18 10 18Q6 18 5 15
                   M2 10H18"
                fill="none" stroke="currentColor"
                stroke-width="1.7" stroke-linecap="round"/>
        </svg>
        Streichen
      </span>
    </div>

    <!-- Falscher erster Versuch, ohne Lösungsanzeige -->
    <div style="
      background:var(--wrong-soft);
      border:1px solid #EFCED3;
      border-radius:16px;padding:12px 14px;
    ">
      <div style="
        display:flex;align-items:center;gap:11px;
        color:var(--wrong);font-size:16px;font-weight:550;
      ">
        <span style="
          width:28px;height:28px;flex:none;border-radius:9px;
          background:white;display:grid;place-items:center;
          font-size:15px;font-weight:600;
        ">A</span>
        <span style="flex:1">Die Mitralklappe öffnet sich.</span>
        <svg width="18" height="18" viewBox="0 0 18 18">
          <path d="M4 4L14 14M14 4L4 14"
                stroke="currentColor" stroke-width="2"
                stroke-linecap="round"/>
        </svg>
      </div>

      <div style="
        margin-top:8px;font-size:14px;
        line-height:19px;color:#773941;
      ">
        Dafür müsste der Druck im linken Vorhof höher
        sein als in der linken Kammer.
      </div>

      <div style="
        margin-top:7px;font-size:13px;font-weight:550;
        color:var(--wrong);
      ">Foto 1 · Abschnitt 2 ›</div>
    </div>

    <!-- Bereits ausgeschlossene Antwort -->
    <div style="
      margin-top:8px;padding:0 14px;min-height:52px;
      display:flex;align-items:center;gap:11px;
      border-radius:16px;background:#F0F2F4;
      border:1px solid var(--line);color:#69757C;
    ">
      <span style="
        width:28px;height:28px;flex:none;border-radius:9px;
        display:grid;place-items:center;background:#E3E8EB;
        font-size:15px;font-weight:550;
      ">B</span>
      <span style="font-size:16px;text-decoration:line-through">
        Die Aortenklappe schließt sich.
      </span>
    </div>

    <div style="
      margin-top:8px;padding:0 14px;min-height:52px;
      display:flex;align-items:center;gap:11px;
      border-radius:16px;background:white;
      border:1px solid var(--line);
    ">
      <span style="
        width:28px;height:28px;flex:none;border-radius:9px;
        display:grid;place-items:center;background:var(--bg);
        font-size:15px;font-weight:550;
      ">C</span>
      <span style="font-size:16px">
        Die Aortenklappe öffnet sich.
      </span>
    </div>

    <div style="
      margin-top:8px;padding:0 14px;min-height:52px;
      display:flex;align-items:center;gap:11px;
      border-radius:16px;background:white;
      border:1px solid var(--line);
    ">
      <span style="
        width:28px;height:28px;flex:none;border-radius:9px;
        display:grid;place-items:center;background:var(--bg);
        font-size:15px;font-weight:550;
      ">D</span>
      <span style="font-size:16px">
        Alle Klappen bleiben geschlossen.
      </span>
    </div>

    <div style="
      margin-top:8px;padding:0 14px;min-height:52px;
      display:flex;align-items:center;gap:11px;
      border-radius:16px;background:white;
      border:1px solid var(--line);
    ">
      <span style="
        width:28px;height:28px;flex:none;border-radius:9px;
        display:grid;place-items:center;background:var(--bg);
        font-size:15px;font-weight:550;
      ">E</span>
      <span style="font-size:16px">
        Die Füllungsphase beginnt.
      </span>
    </div>

    <!-- Noch keine zweite Antwort ausgewählt -->
    <div style="
      margin-top:auto;margin-bottom:20px;
      height:54px;flex:none;
      background:#E5EAED;color:#67737A;
      border-radius:var(--pill);
      display:flex;align-items:center;justify-content:center;
      font-size:17px;font-weight:600;
    ">Antwort prüfen</div>

  </div>
</section>


<!-- ===================================================
     2.4 SKRIPTE
     =================================================== -->

<section aria-label="Skripte" style="
  width:390px;height:844px;flex:none;
  position:relative;overflow:hidden;
  background:var(--bg);
  --skripte:var(--accent);
">
  <svg width="390" height="844" aria-hidden="true"
       style="position:absolute;inset:0;pointer-events:none">
    <use href="#rahmen"/>
  </svg>

  <div style="position:absolute;inset:52px 20px 88px">

    <div style="
      margin-top:12px;display:flex;
      align-items:center;justify-content:space-between;
    ">
      <h1 style="
        margin:0;font-size:32px;font-weight:650;
        line-height:40px;letter-spacing:-1.2px;
      ">Skripte</h1>
      <span style="font-size:15px;color:var(--accent)">
        Sortieren
      </span>
    </div>

    <div style="
      margin-top:18px;height:46px;
      background:#E9EDF0;border-radius:14px;
      display:flex;align-items:center;gap:10px;
      padding:0 13px;color:var(--muted);font-size:16px;
    ">
      <svg width="21" height="21" style="color:var(--muted)">
        <use href="#lupe"/>
      </svg>
      Karten und Skripte suchen
    </div>

    <div style="
      margin-top:25px;font-size:19px;
      font-weight:600;letter-spacing:-.4px;
    ">Zuletzt geöffnet</div>

    <div style="
      margin-top:12px;padding:18px 18px 0;
      background:white;border-radius:20px;
      border:1px solid var(--line);
    ">
      <div style="
        display:flex;align-items:center;
        justify-content:space-between;
      ">
        <div style="
          font-size:21px;font-weight:600;letter-spacing:-.5px;
        ">Herzzyklus</div>
        <svg width="14" height="16" style="color:var(--muted)">
          <use href="#pfeil"/>
        </svg>
      </div>

      <div style="
        margin-top:3px;font-size:14px;color:var(--muted);
      ">12 Karten · 4 Fallfragen · 2 Fotos</div>

      <svg width="312" height="82" viewBox="0 0 312 82"
           style="display:block;margin-top:15px;max-width:100%"
           role="img" aria-label="Auszug aus dem Skript Herzzyklus">
        <use href="#fundstelle"/>
      </svg>

      <div style="
        margin-top:13px;border-top:1px solid var(--line);
        display:flex;align-items:center;
        justify-content:space-between;height:50px;
        font-size:14px;font-weight:550;color:var(--accent);
      ">
        <span>9 Fachbegriffe ›</span>
        <span style="display:flex;align-items:center;gap:6px">
          <svg width="19" height="21" viewBox="0 0 21 22"
               style="color:var(--accent)">
            <use href="#export"/>
          </svg>
          Für Anki exportieren
        </span>
      </div>
    </div>

    <div style="
      margin-top:25px;font-size:19px;
      font-weight:600;letter-spacing:-.4px;
    ">Weitere Stapel</div>

    <div style="
      margin-top:12px;background:white;
      padding:0 18px;border-radius:20px;
      border:1px solid var(--line);
    ">

      <div style="
        height:69px;display:flex;align-items:center;
        justify-content:space-between;
        border-bottom:1px solid var(--line);
      ">
        <div>
          <div style="font-size:17px;font-weight:550">
            Nierenfunktion
          </div>
          <div style="font-size:13.5px;color:var(--muted);margin-top:2px">
            30 Karten · 8 Fallfragen
          </div>
        </div>
        <span style="font-size:14px;color:var(--accent)">
          8 fällig
        </span>
      </div>

      <div style="
        height:69px;display:flex;align-items:center;
        justify-content:space-between;
        border-bottom:1px solid var(--line);
      ">
        <div>
          <div style="font-size:17px;font-weight:550">
            Betablocker
          </div>
          <div style="font-size:13.5px;color:var(--muted);margin-top:2px">
            20 Karten · 6 Fallfragen
          </div>
        </div>
        <span style="font-size:14px;color:var(--accent)">
          7 fällig
        </span>
      </div>

      <div style="
        height:69px;display:flex;align-items:center;
        justify-content:space-between;
      ">
        <div>
          <div style="font-size:17px;font-weight:550">
            Atmungsphysiologie
          </div>
          <div style="font-size:13.5px;color:var(--muted);margin-top:2px">
            18 Karten · 5 Fallfragen
          </div>
        </div>
        <span style="font-size:14px;color:var(--accent)">
          9 fällig
        </span>
      </div>

    </div>

  </div>
</section>


<!-- ===================================================
     2.5 ICH / LERNSTAND UND EINSTELLUNGEN
     =================================================== -->

<section aria-label="Ich und Lernstand" style="
  width:390px;height:844px;flex:none;
  position:relative;overflow:hidden;
  background:var(--bg);
  --ich:var(--accent);
">
  <svg width="390" height="844" aria-hidden="true"
       style="position:absolute;inset:0;pointer-events:none">
    <use href="#rahmen"/>
  </svg>

  <div style="position:absolute;inset:52px 20px 88px">

    <div style="
      margin-top:12px;display:flex;
      justify-content:space-between;align-items:center;
    ">
      <h1 style="
        margin:0;font-size:32px;font-weight:650;
        line-height:40px;letter-spacing:-1.2px;
      ">Ich</h1>
      <span style="
        font-size:14px;color:var(--accent);font-weight:550;
      ">Premium</span>
    </div>

    <div style="
      margin-top:23px;background:white;
      padding:18px;border:1px solid var(--line);
      border-radius:var(--card);
    ">

      <div style="
        display:flex;align-items:center;
        justify-content:space-between;
      ">
        <span style="
          font-size:19px;font-weight:600;letter-spacing:-.4px;
        ">Lernstand</span>
        <span style="font-size:14px;color:var(--accent)">
          Details ›
        </span>
      </div>

      <div style="margin-top:5px;color:var(--muted);font-size:14px">
        Die letzten 6 Antworten je Fach
      </div>

      <!-- Fehlerspur statt aggregiertem Prozentbalken -->
      <svg width="312" height="116" viewBox="0 0 312 116"
           style="display:block;margin-top:14px;max-width:100%"
           role="img"
           aria-label="Herz 3 von 6, Niere 5 von 6, Pharma 4 von 6 richtig">
        <g fill="var(--ink)" font-size="15" font-weight="500">
          <text x="0" y="18">Herz</text>
          <text x="0" y="58">Niere</text>
          <text x="0" y="98">Pharma</text>
        </g>

        <g transform="translate(100 0)">
          <use href="#richtig" x="0"/>
          <use href="#falsch" x="37"/>
          <use href="#falsch" x="74"/>
          <use href="#richtig" x="111"/>
          <use href="#falsch" x="148"/>
          <use href="#richtig" x="185"/>
        </g>

        <g transform="translate(100 40)">
          <use href="#falsch" x="0"/>
          <use href="#richtig" x="37"/>
          <use href="#richtig" x="74"/>
          <use href="#richtig" x="111"/>
          <use href="#richtig" x="148"/>
          <use href="#richtig" x="185"/>
        </g>

        <g transform="translate(100 80)">
          <use href="#richtig" x="0"/>
          <use href="#falsch" x="37"/>
          <use href="#richtig" x="74"/>
          <use href="#richtig" x="111"/>
          <use href="#falsch" x="148"/>
          <use href="#richtig" x="185"/>
        </g>
      </svg>

      <div style="font-size:13px;color:var(--muted)">
        Nur erste Versuche · Neueste Antwort rechts
      </div>
    </div>

    <div style="
      margin-top:24px;font-size:19px;
      font-weight:600;letter-spacing:-.4px;
    ">Einstellungen</div>

    <div style="
      margin-top:12px;background:white;
      border:1px solid var(--line);border-radius:20px;
      padding:0 18px;
    ">
      <div style="
        height:52px;display:flex;align-items:center;
        justify-content:space-between;
        border-bottom:1px solid var(--line);
      ">
        <span>Prüfung</span>
        <span style="color:var(--muted);font-size:15px">
          12. Januar 2027 ›
        </span>
      </div>

      <div style="
        height:52px;display:flex;align-items:center;
        justify-content:space-between;
        border-bottom:1px solid var(--line);
      ">
        <span>Erinnerung</span>
        <span style="color:var(--muted);font-size:15px">
          18:00 ›
        </span>
      </div>

      <div style="
        height:52px;display:flex;align-items:center;
        justify-content:space-between;
        border-bottom:1px solid var(--line);
      ">
        <span>Sprache</span>
        <span style="color:var(--muted);font-size:15px">
          Wie das iPhone ›
        </span>
      </div>

      <div style="
        height:52px;display:flex;align-items:center;
        justify-content:space-between;
        border-bottom:1px solid var(--line);
      ">
        <span>Abo verwalten</span>
        <span style="color:var(--muted);font-size:15px">
          Premium ›
        </span>
      </div>

      <div style="
        height:52px;display:flex;align-items:center;
        justify-content:space-between;
      ">
        <span>Datenschutz und KI</span>
        <svg width="14" height="16" style="color:var(--muted)">
          <use href="#pfeil"/>
        </svg>
      </div>
    </div>

    <div style="
      margin-top:17px;font-size:13px;
      color:var(--muted);line-height:19px;
    ">
      TintaTempo ist eine Lernhilfe für Prüfungen.<br>
      Keine Diagnose oder Behandlungsempfehlung.
    </div>

  </div>
</section>

</main>
</body>
</html>
```

### 2.1 Start/Lernen – Bewertung der eigenen Variante

**Die 24 ist der Held, nicht die Karte um die 24.**

Das ist eine bewusste Abweichung vom typischen Dashboard-Aufbau. Der Bildschirm hat drei deutlich unterschiedlich gewichtete Bereiche:

1. Was muss ich heute erledigen?
2. Wie viel Zeit bleibt mir?
3. Wo lohnt sich zusätzliches Üben?

Die Stapelspur darf in der Umsetzung nicht zu einer bedeutungslosen Illustration werden. Für den gezeigten Zustand entsprechen sechs Kapseln je vier Aufgaben. Bei größeren Mengen muss die Darstellung sinnvoll verdichtet werden. Die Zahl bleibt verbindlich.

Das Prüfungs-Lineal hat eine tatsächliche Zeitskala. Die Fachabschnitte sind keine Dekoration, sondern bilden den Fahrplan ab.

**[Urteil]** Dies ist der Bildschirm, auf dem mein Entwurf am ehesten den gewünschten Eindruck einer modernen Spitzen-App erreicht.

### 2.2 Fotoergebnis – der wichtigste Bildschirm des Produkts

Hier fällt aus meiner Sicht die Kaufentscheidung eher als auf der späteren Bezahlseite.

Der Nutzer muss nach dem ersten Foto drei Dinge erkennen:

- Die App hat aus meinem Material etwas Brauchbares erzeugt.
- Ich kann die fachliche Aussage unmittelbar überprüfen.
- Ich behalte die Kontrolle über meine Karten.

Deshalb erhält die Fundstelle erheblich mehr Fläche als ein kleines Dokumentensymbol mit dem Text „Quelle“.

**Unverzichtbare Zustände für die Umsetzung:**

| Zustand | Darstellung |
|---|---|
| Aussage direkt aus dem Foto | Fundklammer und lesbarer Originalausschnitt |
| Texterkennung unsicher | „Diese Stelle wurde nicht sicher erkannt.“ Dazu die betreffende Stelle öffnen. |
| Inhalt ergänzt | „Ergänzung, nicht aus deiner Vorlage – bitte im Lehrbuch prüfen.“ |
| Keine belastbare Fundstelle | Nicht als regulär belegte Karte übernehmen; zur Prüfung zurückstellen. |

Ich würde auf ein grünes oder petrolfarbenes „Verifiziert“-Siegel verzichten. Eine identifizierte Fundstelle beweist weder die medizinische Richtigkeit des Skripts noch die Korrektheit der daraus erzeugten Frage.

### 2.3 Fallfrage – die zweite Chance richtig gestalten

**Der Vorschlag enthält einen leicht zu übersehenden Produktkonflikt:** Eine vollständige Begründung nach dem ersten Fehler kann bereits die richtige Antwort verraten.

Die Begründung muss deshalb zunächst nur die gewählte Antwort widerlegen.

| Zustand | Verhalten |
|---|---|
| Noch keine Auswahl | Alle verfügbaren Antworten neutral, Prüfknopf deaktiviert |
| Antwort ausgewählt | Petrolfarbene Auswahl, Prüfknopf aktiv |
| Erster Fehler | Gewählte Antwort rot, lokale Begründung, zweite Chance |
| Durchgestrichen | Antwort abgeschwächt und durchgestrichen; reversibel |
| Zweiter Versuch richtig | Richtige Antwort markieren, vollständige Erklärung und Fundstelle anzeigen |
| Zweiter Versuch falsch | Auflösen, beide Fehler erklären, richtige Antwort und Quelle anzeigen |
| Prüfungsmodus | Keine unmittelbaren Hinweise oder zweiten Versuche; Auswertung am Ende |

Die Fundstelle des ersten Fehlers darf ebenfalls nicht unbemerkt die richtige Lösung anzeigen. Falls sich das bei einer konkreten Frage nicht verhindern lässt, muss das Öffnen der vollständigen Quelle als bewusstes Auflösen behandelt werden.

**[Urteil]** Für den Lernstand sollte der erste Versuch maßgeblich bleiben. Wer dreimal erst beim zweiten Versuch richtig liegt, hat fachlich nicht denselben Lernstand wie jemand mit drei richtigen Erstversuchen.

### 2.4 Skripte – Export auffindbar, aber nicht dominant

Anki-Export und Fachbegriffe gehören zum jeweiligen Stapel. Nicht in die globalen Einstellungen und nicht ausschließlich in ein verstecktes Drei-Punkte-Menü.

Die geöffnete Stapelansicht kann anschließend weitere Aktionen aufnehmen. Auf der Übersicht genügen die wichtigsten.

Der Skriptausschnitt erfüllt zusätzlich eine Wiedererkennungsfunktion: Studierende erkennen ihr eigenes Material oft leichter an einer konkreten Seite als an einem automatisch vergebenen Titel.

**Kritik an meiner eigenen Variante:** Die großen Quellenausschnitte dürfen nicht bei jedem Stapel wiederholt werden. Schon bei zehn Stapeln würde die Übersicht unnötig lang. Deshalb bekommt ausschließlich der zuletzt geöffnete Stapel diese Sonderbehandlung.

### 2.5 Ich – Analyse ohne erfundenen Gesamtscore

Die Fehlerspur soll eine konkrete Frage beantworten: **Werde ich in diesem Fach gerade sicherer?**

Sechs Antworten reichen nicht für eine belastbare Aussage über die allgemeine Prüfungsreife. Deshalb werden hier weder ein hochgerechneter Wissensstand noch ein Prozentwert zur Bestehenswahrscheinlichkeit angezeigt.

Die Darstellung unterscheidet:

- Erfolg und Fehler durch **Form und Farbe**.
- Frühere und aktuelle Antworten durch die **zeitliche Reihenfolge**.
- Tatsächliche Beherrschung und zweite Chancen durch die **Auswertung des Erstversuchs**.

Anstelle eines Profilbildes steht die persönliche Lernentwicklung im Vordergrund. Das passt zu einer App ohne Benutzerkonto.

### Gemeinsame Schwachstelle: Menü und Foto-Knopf

Der vorgegebene Aufbau mit drei Menüeinträgen und einem exakt mittigen Foto-Knopf ist geometrisch schwieriger, als er klingt.

Vier gleichwertige Elemente lassen sich nicht gleichzeitig gleichmäßig verteilen und eines davon exakt mittig platzieren.

Ich habe deshalb links Lernen und Skripte gruppiert und rechts Ich mit mehr Freiraum platziert. Der Foto-Knopf sitzt exakt bei 195 px.

**[Urteil]** Diese Asymmetrie ist vertretbar, aber noch nicht überzeugend genug, um sie ungeprüft als endgültige Navigation festzuschreiben. Besonders im Lernmodus würde ich außerdem eine reduzierte Navigationsvariante testen, damit ein versehentlicher Wechsel zur Kamera keine Sitzung unterbricht.

---

## 3. Blindbewertung: „Leicht · Fundspur“ gegen „Leicht · Himmelblau“

**Ehrliche methodische Einschränkung:** Eine echte Blindbewertung ist hier nicht möglich. Ich kenne die Urheberschaft beider Konzepte, habe meinen eigenen Entwurf ausgearbeitet und vom Himmelblau-Entwurf lediglich die Beschreibung. Ich kann daher eine vergleichende Konzeptbewertung liefern, aber keinen gleichwertigen visuellen Blindtest behaupten.

Für den Vergleich bewerte ich die zugrunde liegenden Gestaltungsentscheidungen, nicht die Tatsache, dass eine Variante bereits als HTML vorliegt.

### 3.1 Bewertung nach den drei geforderten Kriterien

Alle Punkte sind **[Urteil]**, keine empirischen Messwerte. Zehn Punkte sind jeweils die beste Bewertung. Beim dritten Kriterium bedeuten zehn Punkte eine besonders geringe Verwechslungsgefahr.

| Kriterium | Leicht · Himmelblau | Leicht · Fundspur | Gewinner |
|---|---:|---:|---|
| **a) Leicht und modern wie eine Spitzen-App?** | **9,0/10** | 8,5/10 | Himmelblau |
| **b) Menschliches Designstudio statt KI-Standard?** | 7,5/10 | **9,0/10** | Fundspur |
| **c) Geringe Verwechslungsgefahr mit anderen Lern-Apps?** | 7,0/10 | **8,5/10** | Fundspur |
| **Gesamt, gleich gewichtet** | **7,8/10** | **8,7/10** | **Fundspur** |

### a) Leicht und modern wie eine Spitzen-App?

**Sieger: Himmelblau.**

Das helle Blau wirkt spontan zugänglicher. Zusammen mit der gerundeten Zahlenfamilie, den weißen Karten und den Antwortkästchen entsteht vermutlich ein sehr freundlicher Einstieg.

Petrol wirkt konzentrierter, aber auch etwas erwachsener und schwerer. Bei zu großzügiger Verwendung könnte meine Variante in Richtung professionelle Verwaltungssoftware kippen.

| Himmelblau | Fundspur |
|---|---|
| Frischer erster Eindruck | Ruhigerer erster Eindruck |
| Sehr geeignet für den ersten Kontakt | Sehr geeignet für konzentriertes Lernen |
| Freundlich und unkompliziert | Fachlich und präzise |
| Schwäche bei weißem Knopftext | Hoher Textkontrast |
| Gefahr einer generischen Consumer-App | Gefahr einer zu sachlichen Fach-App |

Wer ausschließlich die optische Nähe zum genannten Cal-AI-Maßstab bewertet, sollte zunächst Himmelblau bevorzugen.

### b) Menschliches Studio oder KI-Standard?

**Sieger: Fundspur.**

Der Unterschied liegt nicht in der Akzentfarbe. Eine KI kann genauso leicht Petrol wie Himmelblau verwenden.

Entscheidend ist, ob die Oberfläche Merkmale enthält, die ein Designer aus der konkreten Arbeitsweise der Nutzer abgeleitet hat.

| Gestaltungselement | Bewertung |
|---|---|
| Abgerundete Antwortkästchen | Sinnvoll, aber grundsätzlich auch in vielen anderen Produkten denkbar |
| Gestapelte Kapseln | Gute Verbindung zur Lernmenge |
| Prüfungs-Lineal | Eigenständig, sofern es tatsächlich den Plan abbildet |
| Fundklammer im eigenen Skript | Sehr starke Verbindung zum spezifischen Produktnutzen |
| Fehlerspur nach Erstversuchen | Funktional begründete, eigenständige Analyse |
| Freistehende Lernzahl | Bewusste Hierarchie statt Standard-Dashboard |

**[Urteil]** Der Himmelblau-Vorschlag hat bereits bessere Ideen als ein gewöhnlicher KI-Entwurf. Insbesondere Stapelkante und Prüfungs-Lineal sind erhaltenswert. Ihm fehlt in der vorliegenden Beschreibung aber die konsequente visuelle Ausarbeitung des eigentlichen Alleinstellungsmerkmals.

Ein menschliches Studio hätte hoffentlich genau dort angesetzt: beim Übergang vom eigenen Foto zur überprüfbaren Prüfungsfrage.

### c) Verwechslung mit anderen Lern- und Karteikarten-Apps?

**Sieger: Fundspur – allerdings nicht aufgrund von Petrol.**

**[Gedächtnis]** Blau- und Violetttöne sind im Umfeld digitaler Lernwerkzeuge und allgemeiner Produktivitäts-Apps verbreitet. Türkis und Petrol sind wiederum im medizinischen Umfeld keineswegs ungewöhnlich. Das ist eine allgemeine Marktbeobachtung, kein aktueller systematischer App-Store-Vergleich.

| Mögliche Verwechslung | Himmelblau | Fundspur |
|---|---|---|
| Allgemeiner Karteikartentrainer | Eher hoch | Mittel |
| KI-Werkzeug zum Lernen | Mittel | Eher gering |
| Medizinische Wissensbibliothek | Eher gering | Mittel |
| Allgemeine Gesundheits-App | Mittel | Mittel |
| Eigenständiges Werkzeug für fotografierte Prüfungsvorlagen | Mittel | Hoch erkennbar |

Die letzte Zeile bewertet die positive Wiedererkennbarkeit.

Mein Prüfmaßstab wäre: **App-Name, Logo und Farbe aus einem Screenshot entfernen. Ist dann noch erkennbar, welches Produkt das ist?**

Bei der Fundklammer mit fotografiertem Skriptausschnitt und direkter Verbindung zur generierten Prüfungsfrage lautet meine Einschätzung eher ja. Bei einer großen Fällig-Zahl mit blauem Startknopf eher nein.

**[Sicher]** Eine eigenständige visuelle Sprache ist allerdings kein Nachweis dafür, dass Apple die App unter Richtlinie 4.3 akzeptieren wird. Dafür ist die tatsächlich umgesetzte Produktfunktion wesentlich. Eine Farbentscheidung löst kein App-Review-Problem.

---

### 3.2 Endplatzierung

| Platz | Entwurf | Empfehlung |
|---:|---|---|
| **1** | **Leicht · Fundspur – Petrol-Türkis** | Als Grundlage für die nächste Designrunde übernehmen. |
| **2** | **Leicht · Himmelblau** | Als ernsthafte Vergleichsvariante behalten, insbesondere wegen der freundlicheren optischen Leichtigkeit. |

**Meine Entscheidung ist nicht, alle Claude-Ideen zu verwerfen.** Stapelkante, Prüfungs-Lineal und die abgerundeten Antwortformen sind sinnvoll. Die wichtigere Veränderung ist, dass die eigene Quelle zum dominierenden Identitätsmerkmal der App wird.

### 3.3 Die drei wichtigsten Änderungen für den Sieger

| Priorität | Änderung | Konkreter Abnahmemaßstab |
|---:|---|---|
| **1** | **Fundklammer über den gesamten Produktablauf vereinheitlichen.** | App-Symbol, Fotoaufnahme, Ergebnis, Kartenrückseite und Auflösung verwenden dieselbe erkennbare Eckengeometrie. Jede vorhandene Originalfundstelle öffnet sich direkt an der relevanten Textstelle. |
| **2** | **Petrol optisch leichter einsetzen und die Navigation verfeinern.** | Maximal ein kräftig gefüllter Hauptknopf pro Bildschirm; keine vollständig eingefärbten Karten. Mittiger Foto-Knopf ohne optische Konkurrenz zur Hauptaktion. Die unausgewogene Verteilung der Menüeinträge auf echten Geräten testen. |
| **3** | **Stapelspur und Prüfungslinie mit echten Extremzuständen gestalten.** | Entwürfe für 0, 1, 24 und 150 fällige Aufgaben sowie 3, 28 und 180 Tage bis zur Prüfung. Keine unlesbaren Markierungen, keine irreführende Skalierung, keine dekorativ vorgetäuschten Daten. |

### Abschließendes Urteil

**Ich würde TintaTempo in Petrol-Türkis zur nächsten Runde schicken.** Allerdings nicht als generische Kombination aus weißen Karten und dunklem Petrolknopf. Das wäre lediglich ein Farbwechsel gegenüber dem bisherigen Vorschlag.

Die eigentliche Designentscheidung lautet:

> **TintaTempo ist die Lern-App, in der du bei jeder Frage sofort siehst, wo das in deinem eigenen Skript stand.**

Wenn sich dieses Versprechen bereits in einem einzelnen App-Store-Screenshot erkennen lässt, hat die Gestaltung ihren wichtigsten Auftrag erfüllt.
