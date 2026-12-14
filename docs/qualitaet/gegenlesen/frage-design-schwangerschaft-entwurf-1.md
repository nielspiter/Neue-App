# Gegenlesen: frage-design-schwangerschaft-entwurf-1

Stand: 2026-12-14 18:44 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft-soll.md docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft/m-1.jpg docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft/m-2.jpg docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft/m-3.jpg docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft/m-4.jpg docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft/m-5.jpg docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft/m-6.jpg · geschätzte Kosten: 0.93 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Eigener Grundstil

**Name: Nachtatlas**

**Inspiration:** Ein naturkundlicher Feldführer trifft auf eine Seekarte bei Nacht – mit präzisen Maßstrichen, feinen botanischen Zeichnungen und großzügig gesetzten Kapitelüberschriften.

| Merkmal | Entscheidung |
|---|---|
| Schriftpaar | **Newsreader** für Überschriften und redaktionelle Aussagen, **Source Sans 3** für Bedienung, Fließtext und Zahlen; beide meines Wissens bei Google Fonts erhältlich. |
| Grundfarbe | Tiefes, leicht bläuliches Schieferblau statt Schwarz. Helle Schrift ohne grelles Reinweiß. |
| Akzent | Warmes Messinggelb für die wichtigste Handlung und die aktuelle Position; Eisblau für Verweise und Orientierung. |
| Formensprache | Offene Flächen, Buchsatz, Trennlinien, schmale Register, wenige bewusst gesetzte Farbflächen. |
| Schriftstufen | 64–80 px Leitwert, 30–40 px Kapitel, 20–24 px Zwischenüberschrift, 17–19 px Lesetext, 14–16 px Beschriftung. |
| Markenzeichen 1 | **Wochenlot:** sieben Tagesmarken mit einer gelben, nach unten spitz zulaufenden Datumsfahne. Kein Fortschrittsbalken für die gesamte Schwangerschaft. |
| Markenzeichen 2 | **Naturstich:** selbst gezeichnete, zweifarbige Lebensmittel-Illustrationen wie aus einem botanischen Bestimmungsbuch. |
| Markenzeichen 3 | **Randregister:** kleine, eisblaue Orientierungstexte neben großen, warmweißen Leseflächen. Nicht auf jedem Bildschirm gleich eingesetzt. |

```css
:root {
  --bg: #101F2B;
  --card: #192F40;
  --ink: #F2F5F7;
  --sub: #B8CBD7;
  --line: #496578;
  --hair: 1px;
  --ac: #FFD174;
  --onac: #142330;
  --ac2: #91DBFA;
  --warn: #FFAE96;
  --ok: #97E2CF;
  --tint: #214156;
  --radius: 6px;
  --rule: 2px;
  --font: "Source Sans 3", sans-serif;
  --font-head: "Newsreader", serif;
  --font-num: "Source Sans 3", sans-serif;
}
```

**Einordnung der Verlässlichkeit:**

- **Sicher:** Die nachfolgenden Entwürfe basieren auf den sechs vorgelegten Vergleichsbildern und dem Soll. Bei 23+4 sind es rechnerisch 115 Tage bis 40+0. Für die Beispieldaten setze ich den 14. Dezember 2026 und den 8. April 2027 konsistent ein.
- **Aus dem Gedächtnis:** Verfügbarkeit der Schriften und allgemeine medizinische Orientierungstexte. Lebensmittelquellen sind als redaktionelle Quellenzuordnung skizziert, nicht als nachgeschlagene Einzelbelege.
- **Entwurfsannahme:** Nachtatlas ist zunächst ein dunkles Erscheinungsbild. Für die veröffentlichte App würde ich zusätzlich eine helle Systemvariante entwickeln. Die HTML-Entwürfe sind nicht gerendert oder mit acht Sprachen und Dynamic Type geprüft.
- **Widerspruch zum Auftrag:** Die Definitionen der Kriterien A–F fehlen. Ich lege deshalb in Abschnitt 3 eine ausdrücklich vorläufige Bewertungsmatrix mit den verlangten Gewichten offen, statt eine vermeintlich vorgegebene Definition zu erfinden.

## 2. Zwölf Bildschirmentwürfe

Die CSS-Variablen aus Abschnitt 1 gelten für alle Blöcke. Die beiden Schriftfamilien müssen im umgebenden Dokument bereitstehen. Die oberen knapp 48 Pixel bleiben für die native Statusleiste frei; sämtliche Illustrationen und Diagramme sind eingebettete, eigenständige SVG-Zeichnungen.

### 1-a Heute – Das Tagesblatt: Anstelle des zentralen Babybilds stehen links der Schwangerschaftsstand, darunter ein Tagesmaß, ein Naturstich und eine unmittelbar bedienbare Tagesliste.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="margin:48px 20px 0;font-size:18px;line-height:24px">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <b style="font:600 33px var(--font-head)">Heute</b>
      <span style="font-size:16px;color:var(--sub)">Mo, 14. Dezember</span>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:8px">
      <b style="font:700 76px/84px var(--font-num);letter-spacing:-3px">23+4</b>
      <div style="text-align:right;line-height:23px">
        <b style="color:var(--ac)">24. Woche</b><br>
        Noch <b>115 Tage</b><br>
        <span style="color:var(--sub);font-size:16px">bis 8. April</span>
      </div>
    </div>
    <svg width="350" height="49" viewBox="0 0 350 49" style="display:block;margin:2px 0 9px">
      <path d="M0 8H350 M25 3V15 M75 3V15 M125 3V15 M175 3V15 M275 3V15 M325 3V15" style="stroke:var(--line);stroke-width:var(--rule);fill:none"/>
      <path d="M207 0H243V33L225 44L207 33Z" style="fill:var(--ac)"/>
      <g style="font:600 16px var(--font);fill:var(--sub);text-anchor:middle">
        <text x="25" y="37">Do</text><text x="75" y="37">Fr</text>
        <text x="125" y="37">Sa</text><text x="175" y="37">So</text>
        <text x="225" y="26" style="fill:var(--onac)">Mo</text>
        <text x="275" y="37">Di</text><text x="325" y="37">Mi</text>
      </g>
    </svg>
    <div style="display:flex;align-items:center;border-top:var(--hair) solid var(--line);border-bottom:var(--hair) solid var(--line);padding:5px 0">
      <svg width="139" height="102" viewBox="0 0 160 110">
        <g transform="translate(21 83) rotate(-29)" style="stroke:var(--ac);stroke-width:var(--hair);fill:none">
          <path d="M7 0Q12 -23 48 -22Q104 -23 126 -9Q141 0 126 9Q99 24 48 22Q12 22 7 0Z" style="stroke-width:var(--rule)"/>
          <path d="M11 0Q61 -5 133 0M16 -10Q62 -15 127 -7M16 10Q62 15 127 7M29 -19Q22 0 29 19M41 -21Q34 0 41 21M53 -22Q47 0 53 22M65 -22Q59 0 65 22M77 -21Q72 0 77 21M89 -20Q85 0 89 20M101 -17Q98 0 101 17M113 -13Q111 0 113 13M124 -8V8"/>
          <path d="M0 4Q20 43 83 32Q45 30 13 8M0 4Q9 -37 62 -35Q29 -27 13 -5M4 2L-12 3M7 8L-10 12" style="stroke:var(--ac2);stroke-width:var(--rule);fill:var(--bg)"/>
          <path d="M7 8Q35 33 67 31M5 -1Q18 -25 48 -31" style="stroke:var(--ac2)"/>
        </g>
      </svg>
      <div style="padding-left:12px">
        <span style="color:var(--sub);font-size:15px">Etwa so lang wie ein</span><br>
        <b style="font:600 27px/32px var(--font-head)">Maiskolben</b><br>
        <span style="font-size:17px">ca. 29 cm · 600 g</span>
      </div>
    </div>
    <div style="padding:15px 0;display:flex;align-items:center;justify-content:space-between">
      <div><span style="font-size:15px;color:var(--ac2)">Nächste Vorsorge</span><br><b>Fr, 18. Dez. · 10:30 Uhr</b></div>
      <span style="font-size:25px;color:var(--ac2)">→</span>
    </div>
    <div style="margin:0 -20px;background:var(--card);padding:0 20px;font-size:19px;font-weight:600">
      <div style="padding:12px 0;border-bottom:var(--hair) solid var(--line)"><span style="float:right;color:var(--ac2)">→</span>Tritte zählen</div>
      <div style="padding:12px 0;border-bottom:var(--hair) solid var(--line)"><span style="float:right;color:var(--ac2)">→</span>Wehen messen</div>
      <div style="padding:12px 0"><span style="float:right;color:var(--ac2)">＋</span>Gewicht eintragen</div>
    </div>
    <div style="display:flex;gap:36px;padding:19px 0;align-items:center">
      <span><b style="display:inline-block;width:23px;text-align:center;background:var(--ac);color:var(--onac);border-radius:var(--radius);margin-right:7px">✓</b>Folsäure</span>
      <span><i style="display:inline-block;width:21px;height:21px;border:var(--rule) solid var(--sub);border-radius:var(--radius);vertical-align:middle;margin-right:7px"></i>Jod</span>
    </div>
    <div style="border-top:var(--hair) solid var(--line);padding-top:13px">
      <div style="display:flex;justify-content:space-between"><b>Koffein heute</b><span>80 / 200 mg</span></div>
      <div style="height:7px;background:var(--line);margin-top:10px"><div style="width:40%;height:100%;background:var(--ac2)"></div></div>
      <div style="color:var(--ac2);font-size:16px;margin-top:8px">＋ Getränk eintragen</div>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:60px;padding:0 6px 23px;display:grid;grid-template-columns:72px 76px 82px 100px 48px;align-items:center;text-align:center;background:var(--card);border-top:var(--hair) solid var(--line);font-size:15px;color:var(--sub)">
    <b style="color:var(--ac);text-decoration:underline;text-underline-offset:7px">Heute</b><span>Woche</span><b style="background:var(--tint);color:var(--ink);padding:6px 0;border-radius:var(--radius);line-height:17px">Essen<br>prüfen</b><span>Werkzeuge</span><span>Ich</span>
  </nav>
</div>
```

### 1-b Heute – Die Tagesagenda: Ein groß gesetzter nächster Termin führt die Seite an, während Schwangerschaftsstand, Naturstich und Tagesaufgaben als unterschiedlich gewichtete Abschnitte folgen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 20px 19px;background:var(--card)">
    <div style="font-size:16px;color:var(--sub);display:flex;justify-content:space-between">
      <b style="color:var(--ink)">Heute · Mo, 14. Dez.</b><span>24. Woche</span>
    </div>
    <div style="font:600 35px/40px var(--font-head);margin:21px 0 13px">Ihre nächste Vorsorge</div>
    <div style="display:flex;align-items:center;gap:18px">
      <b style="font:700 66px/67px var(--font-num);color:var(--ac)">18</b>
      <div style="border-left:var(--hair) solid var(--line);padding-left:17px;font-size:19px;line-height:26px;flex:1">
        <b>Freitag, Dezember</b><br>10:30 Uhr
      </div>
      <span style="font-size:27px;color:var(--ac2)">→</span>
    </div>
  </div>
  <div style="margin:16px 20px 0;font-size:18px">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <b style="font:700 46px/52px var(--font-num)">23+4</b>
      <span>Noch <b style="color:var(--ac)">115 Tage</b> bis 8. April</span>
    </div>
    <svg width="350" height="46" viewBox="0 0 350 46" style="display:block;margin-top:5px">
      <path d="M0 8H350M25 3V15M75 3V15M125 3V15M175 3V15M275 3V15M325 3V15" style="stroke:var(--line);stroke-width:var(--rule);fill:none"/>
      <path d="M207 0H243V32L225 43L207 32Z" style="fill:var(--ac)"/>
      <g style="font:600 16px var(--font);fill:var(--sub);text-anchor:middle">
        <text x="25" y="36">Do</text><text x="75" y="36">Fr</text><text x="125" y="36">Sa</text><text x="175" y="36">So</text><text x="225" y="25" style="fill:var(--onac)">Mo</text><text x="275" y="36">Di</text><text x="325" y="36">Mi</text>
      </g>
    </svg>
    <div style="display:flex;align-items:center;justify-content:space-between;border-bottom:var(--hair) solid var(--line)">
      <div>
        <div style="font:600 25px/31px var(--font-head)">Ein Maiskolben</div>
        <span style="font-size:16px;color:var(--sub)">Als Größenvergleich</span>
        <div style="margin-top:4px">ca. 29 cm · 600 g</div>
      </div>
      <svg width="135" height="105" viewBox="0 0 160 110">
        <g transform="translate(21 83) rotate(-29)" style="stroke:var(--ac);stroke-width:var(--hair);fill:none">
          <path d="M7 0Q12 -23 48 -22Q104 -23 126 -9Q141 0 126 9Q99 24 48 22Q12 22 7 0Z" style="stroke-width:var(--rule)"/>
          <path d="M11 0Q61 -5 133 0M16 -10Q62 -15 127 -7M16 10Q62 15 127 7M29 -19Q22 0 29 19M41 -21Q34 0 41 21M53 -22Q47 0 53 22M65 -22Q59 0 65 22M77 -21Q72 0 77 21M89 -20Q85 0 89 20M101 -17Q98 0 101 17M113 -13Q111 0 113 13M124 -8V8"/>
          <path d="M0 4Q20 43 83 32Q45 30 13 8M0 4Q9 -37 62 -35Q29 -27 13 -5M4 2L-12 3M7 8L-10 12" style="stroke:var(--ac2);stroke-width:var(--rule);fill:var(--bg)"/>
          <path d="M7 8Q35 33 67 31M5 -1Q18 -25 48 -31" style="stroke:var(--ac2)"/>
        </g>
      </svg>
    </div>
    <div style="font:600 25px var(--font-head);margin:17px 0 10px">Für heute</div>
    <div style="display:flex;align-items:center;gap:30px;padding-bottom:15px">
      <span style="color:var(--ok)"><b style="margin-right:7px">✓</b>Folsäure</span>
      <span><i style="display:inline-block;width:18px;height:18px;vertical-align:middle;border:var(--rule) solid var(--sub);border-radius:var(--radius);margin-right:8px"></i>Jod</span>
    </div>
    <div style="display:flex;justify-content:space-between"><span>Koffein heute</span><b>80 / 200 mg</b></div>
    <div style="height:7px;background:var(--line);margin:9px 0 19px"><div style="height:100%;width:40%;background:var(--ac2)"></div></div>
    <div style="background:var(--ac);color:var(--onac);font-weight:700;font-size:20px;text-align:center;padding:15px;border-radius:var(--radius)">Tritte zählen</div>
    <div style="display:flex;justify-content:space-between;color:var(--ac2);font-weight:600;padding:17px 0;font-size:17px">
      <span>Wehen messen →</span><span>Gewicht eintragen →</span>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:60px;padding:0 6px 23px;display:grid;grid-template-columns:72px 76px 82px 100px 48px;align-items:center;text-align:center;background:var(--card);border-top:var(--hair) solid var(--line);font-size:15px;color:var(--sub)">
    <b style="color:var(--ac);text-decoration:underline;text-underline-offset:7px">Heute</b><span>Woche</span><b style="background:var(--tint);color:var(--ink);padding:6px 0;border-radius:var(--radius);line-height:17px">Essen<br>prüfen</b><span>Werkzeuge</span><span>Ich</span>
  </nav>
</div>
```

### 2-a Wehen-Timer – Die Messstation: Statt eines dominierenden runden Stoppknopfs und einer Datentabelle stehen Sicherheitshinweis, linksbündiger Messwert, breiter Stoppknopf und ein Dauerdiagramm im Mittelpunkt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="margin:48px 20px 0;font-size:18px">
    <div style="color:var(--ac2);font-size:17px">‹ Werkzeuge</div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin:13px 0 16px">
      <b style="font:600 34px var(--font-head)">Wehen messen</b>
      <span style="color:var(--sub)">23+4</span>
    </div>
    <div style="border-left:var(--rule) solid var(--warn);padding:3px 0 3px 13px;line-height:22px;font-size:17px">
      <b style="color:var(--warn)">Vor 37+0 nicht abwarten.</b><br>
      Bei Wehenverdacht, Blutung, Fruchtwasserabgang oder starken Schmerzen sofort die Klinik anrufen.
      <div style="color:var(--ac2);font-weight:700;margin-top:8px">Klinik anrufen →</div>
    </div>
    <div style="margin-top:21px;border-top:var(--hair) solid var(--line);padding-top:13px">
      <div style="display:flex;justify-content:space-between;color:var(--sub);font-size:16px">
        <b style="color:var(--ac)">Messung läuft</b><span>Beginn 09:41</span>
      </div>
      <div style="font:700 78px/85px var(--font-num);font-variant-numeric:tabular-nums;letter-spacing:-2px">00:42</div>
      <div style="font-size:17px;color:var(--sub)">Letzter Startabstand: <b style="color:var(--ink)">6 Min.</b></div>
    </div>
    <div style="margin:16px 0 23px;padding:21px 15px;background:var(--ac);color:var(--onac);font-size:23px;font-weight:700;border-radius:var(--radius);text-align:center">
      Wehe beenden
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:600 24px var(--font-head)">Letzte Wehen</b>
      <span style="font-size:15px;color:var(--sub)">Dauer in Sekunden</span>
    </div>
    <svg width="350" height="105" viewBox="0 0 350 105" style="display:block;margin:8px 0">
      <path d="M65 0V91M175 0V91M285 0V91" style="fill:none;stroke:var(--line);stroke-width:var(--hair)"/>
      <g style="fill:var(--ac2)">
        <rect x="65" y="7" width="213" height="12"/>
        <rect x="65" y="37" width="198" height="12"/>
        <rect x="65" y="67" width="180" height="12"/>
      </g>
      <g style="fill:var(--ink);font:600 16px var(--font-num)">
        <text x="0" y="19">09:35</text><text x="0" y="49">09:28</text><text x="0" y="79">09:20</text>
        <text x="302" y="19">58 s</text><text x="302" y="49">54 s</text><text x="302" y="79">49 s</text>
      </g>
      <g style="fill:var(--sub);font:14px var(--font)">
        <text x="62" y="103">0</text><text x="168" y="103">30</text><text x="278" y="103">60</text>
      </g>
    </svg>
    <div style="border-top:var(--hair) solid var(--line);padding-top:12px;font-size:16px;line-height:21px;color:var(--sub)">
      <b style="color:var(--ink)">5-1-1:</b> Orientierung am Termin – alle 5 Min., je 1 Min., seit 1 Std. Kein Grund, bei Beschwerden zu warten.
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:60px;padding:0 6px 23px;display:grid;grid-template-columns:72px 76px 82px 100px 48px;align-items:center;text-align:center;background:var(--card);border-top:var(--hair) solid var(--line);font-size:15px;color:var(--sub)">
    <span>Heute</span><span>Woche</span><b style="background:var(--tint);color:var(--ink);padding:6px 0;border-radius:var(--radius);line-height:17px">Essen<br>prüfen</b><b style="color:var(--ac);text-decoration:underline;text-underline-offset:7px">Werkzeuge</b><span>Ich</span>
  </nav>
</div>
```

### 2-b Wehen-Timer – Das Zeitprotokoll: Eine durchgehende vertikale Folge der Startzeiten ersetzt die Tabelle, während Messwert und Stoppaktion gemeinsam in einer breiten unteren Bedienfläche sitzen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="margin:48px 20px 0">
    <div style="display:flex;justify-content:space-between;font-size:17px;color:var(--ac2)">
      <span>‹ Werkzeuge</span><span>Verlauf ansehen</span>
    </div>
    <div style="font:600 36px var(--font-head);margin:16px 0">Wehenprotokoll</div>
    <div style="margin:0 -20px;padding:15px 20px;background:var(--card);font-size:17px;line-height:22px">
      <b style="color:var(--warn)">23+4 · Bei Wehenverdacht jetzt anrufen.</b>
      <div style="margin-top:5px">Auch bei Blutung, Fruchtwasserabgang oder starken Schmerzen sofort die Klinik kontaktieren.</div>
      <div style="color:var(--ac2);font-weight:700;margin-top:8px">Klinik anrufen →</div>
    </div>
    <div style="display:flex;justify-content:space-between;color:var(--sub);font-size:15px;margin:17px 0 11px">
      <span>Beginn</span><span>Startabstand und Dauer</span>
    </div>
    <div style="position:relative;font-size:18px;font-variant-numeric:tabular-nums">
      <div style="position:absolute;left:86px;top:10px;bottom:11px;border-left:var(--rule) solid var(--line)"></div>
      <div style="display:grid;grid-template-columns:76px 25px auto;align-items:center;position:relative">
        <b>09:41</b><b style="background:var(--ac);width:12px;height:12px;margin-left:5px;transform:rotate(45deg)"></b><b style="color:var(--ac)">Wehe läuft</b>
      </div>
      <div style="margin:6px 0 6px 111px;color:var(--sub);font-size:15px">6 Min. Abstand</div>
      <div style="display:grid;grid-template-columns:76px 25px auto;align-items:center;position:relative">
        <b>09:35</b><i style="height:2px;background:var(--ac2)"></i><span>58 Sekunden</span>
      </div>
      <div style="margin:6px 0 6px 111px;color:var(--sub);font-size:15px">7 Min. Abstand</div>
      <div style="display:grid;grid-template-columns:76px 25px auto;align-items:center;position:relative">
        <b>09:28</b><i style="height:2px;background:var(--ac2)"></i><span>54 Sekunden</span>
      </div>
      <div style="margin:6px 0 6px 111px;color:var(--sub);font-size:15px">8 Min. Abstand</div>
      <div style="display:grid;grid-template-columns:76px 25px auto;align-items:center;position:relative">
        <b>09:20</b><i style="height:2px;background:var(--ac2)"></i><span>49 Sekunden</span>
      </div>
    </div>
    <div style="margin-top:21px;padding-top:13px;border-top:var(--hair) solid var(--line);font-size:16px;line-height:21px;color:var(--sub)">
      <b style="color:var(--ink)">5-1-1 gilt nicht als Wartefrist.</b><br>
      Orientierung am Termin: alle 5 Min., jeweils 1 Min., seit 1 Std.
    </div>
  </div>
  <div style="position:absolute;bottom:106px;left:16px;right:16px;padding:16px;background:var(--ac);color:var(--onac);border-radius:var(--radius);display:flex;align-items:center;justify-content:space-between">
    <div><div style="font-size:15px;font-weight:600">Aktuelle Wehe</div><b style="font:700 48px/54px var(--font-num);font-variant-numeric:tabular-nums">00:42</b></div>
    <div style="border-left:var(--rule) solid var(--onac);padding:7px 0 7px 20px;font-size:23px;font-weight:700;line-height:27px">Wehe<br>beenden</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:60px;padding:0 6px 23px;display:grid;grid-template-columns:72px 76px 82px 100px 48px;align-items:center;text-align:center;background:var(--card);border-top:var(--hair) solid var(--line);font-size:15px;color:var(--sub)">
    <span>Heute</span><span>Woche</span><b style="background:var(--tint);color:var(--ink);padding:6px 0;border-radius:var(--radius);line-height:17px">Essen<br>prüfen</b><b style="color:var(--ac);text-decoration:underline;text-underline-offset:7px">Werkzeuge</b><span>Ich</span>
  </nav>
</div>
```

### 3-a Woche – Das Wochenkapitel: An die Stelle von horizontalem Wochenkarussell, Babybild und Artikelkarte tritt eine redaktionelle Doppelseite mit Kapitelnavigation, Leitgeschichte und hervorgehobenem Meilenstein.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="margin:48px 20px 0;font-size:18px;line-height:25px">
    <div style="display:flex;justify-content:space-between;align-items:center;color:var(--ac2);font-size:17px">
      <span>‹ Woche 23</span><b style="color:var(--ink)">4–42 wählen</b><span>Woche 25 ›</span>
    </div>
    <div style="border-top:var(--hair) solid var(--line);margin-top:18px;padding-top:19px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font:600 39px/45px var(--font-head)">24. Woche</b>
        <span style="font-size:17px;color:var(--ac)">23+0 bis 23+6</span>
      </div>
      <div style="color:var(--sub);font-size:16px;margin-top:3px">Zweites Trimester · Sie sind bei 23+4</div>
    </div>
    <div style="margin-top:26px;color:var(--ac2);font-size:15px;letter-spacing:2px;font-weight:700">IHR BABY</div>
    <div style="font:500 38px/41px var(--font-head);margin:6px 0 12px">Eine Welt<br>voller Geräusche</div>
    <div>Ihr Baby kann Geräusche von außen wahrnehmen. Auch Ihre Stimme und Ihr Herzschlag gehören zu seiner Klangwelt.</div>
    <div style="display:flex;align-items:center;gap:17px;margin:18px -20px;background:var(--card);padding:15px 20px">
      <svg width="90" height="59" viewBox="0 0 90 59" style="flex-shrink:0">
        <path d="M0 30H8L12 20L17 39L22 9L28 49L34 16L39 39L45 27L50 33L55 4L61 54L66 13L71 42L77 23L82 30H90" style="stroke:var(--ac);stroke-width:var(--rule);fill:none"/>
      </svg>
      <div style="font-size:17px;line-height:23px">
        <b style="color:var(--ac)">Meilenstein</b><br>
        Das Gehör entwickelt sich weiter.
      </div>
    </div>
    <div style="font:600 27px var(--font-head);margin:21px 0 9px">Ihr Körper</div>
    <div>Der wachsende Bauch verändert Ihren Schwerpunkt. Beim längeren Stehen kann sich das im Rücken bemerkbar machen.</div>
    <div style="border-top:var(--hair) solid var(--line);margin-top:20px;padding-top:14px;display:flex;gap:16px">
      <b style="color:var(--ac2);font-size:16px;min-width:61px">Zu tun</b>
      <div>Fragen für die nächste Vorsorge notieren.<div style="font-weight:600;color:var(--ac2);margin-top:7px">Notiz anlegen →</div></div>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:60px;padding:0 6px 23px;display:grid;grid-template-columns:72px 76px 82px 100px 48px;align-items:center;text-align:center;background:var(--card);border-top:var(--hair) solid var(--line);font-size:15px;color:var(--sub)">
    <span>Heute</span><b style="color:var(--ac);text-decoration:underline;text-underline-offset:7px">Woche</b><b style="background:var(--tint);color:var(--ink);padding:6px 0;border-radius:var(--radius);line-height:17px">Essen<br>prüfen</b><span>Werkzeuge</span><span>Ich</span>
  </nav>
</div>
```

### 3-b Woche – Das Randregister: Ein vertikales Wochenregister am linken Rand erschließt vier direkt lesbare Themenabschnitte, ohne Bildbühne und ohne horizontale Wochenauswahl.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:49px 19px 18px;display:flex;justify-content:space-between;align-items:baseline">
    <b style="font:600 33px var(--font-head)">Ihre Wochen</b>
    <span style="color:var(--ac2);font-size:17px">Woche 4–42 ▾</span>
  </div>
  <div style="display:grid;grid-template-columns:73px 1fr;border-top:var(--hair) solid var(--line)">
    <div style="background:var(--card);padding-top:16px;min-height:640px;text-align:center;font:600 22px var(--font-num);color:var(--sub)">
      <div style="font-size:14px;margin-bottom:12px">SSW</div>
      <div style="padding:14px 0;color:var(--ac2)">↑</div>
      <div style="padding:16px 0">21</div>
      <div style="padding:16px 0">22</div>
      <div style="padding:16px 0">23</div>
      <div style="background:var(--ac);color:var(--onac);font-size:30px;padding:10px 0">24</div>
      <div style="padding:16px 0">25</div>
      <div style="padding:16px 0">26</div>
      <div style="padding:16px 0">27</div>
      <div style="padding:14px 0;color:var(--ac2)">↓</div>
      <div style="font-size:15px;line-height:19px;color:var(--ac2);margin-top:22px">Zurück<br>zu heute</div>
    </div>
    <div style="padding:23px 18px 0;font-size:18px;line-height:24px">
      <div style="color:var(--ac);font-size:16px;font-weight:600">23+0 bis 23+6</div>
      <div style="font:600 34px/39px var(--font-head);margin:5px 0 4px">24. Woche</div>
      <div style="color:var(--sub);font-size:16px">Heute: 23+4</div>
      <div style="margin:23px 0 8px;font:600 25px var(--font-head)">Ihr Körper</div>
      <div>Der Bauch wächst. Eine bequeme Seitenlage kann das Ausruhen erleichtern.</div>
      <div style="border-top:var(--hair) solid var(--line);margin-top:17px;padding-top:18px">
        <div style="font:600 25px var(--font-head);margin-bottom:8px">Ihr Baby</div>
        <div>Ihr Baby bewegt Arme und Beine. Vielleicht erkennen Sie schon bestimmte aktive Zeiten.</div>
      </div>
      <div style="margin-top:18px;padding:12px 0 12px 13px;border-left:var(--rule) solid var(--ac)">
        <b style="color:var(--ac);font-size:16px">Meilenstein</b>
        <div style="margin-top:3px">Geräusche von außen können Ihr Baby erreichen.</div>
      </div>
      <div style="font:600 25px var(--font-head);margin:19px 0 8px">Diese Woche</div>
      <div>Fragen für die Vorsorge sammeln.</div>
      <div style="margin-top:10px;color:var(--ac2);font-weight:600">＋ Frage notieren</div>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:60px;padding:0 6px 23px;display:grid;grid-template-columns:72px 76px 82px 100px 48px;align-items:center;text-align:center;background:var(--card);border-top:var(--hair) solid var(--line);font-size:15px;color:var(--sub)">
    <span>Heute</span><b style="color:var(--ac);text-decoration:underline;text-underline-offset:7px">Woche</b><b style="background:var(--tint);color:var(--ink);padding:6px 0;border-radius:var(--radius);line-height:17px">Essen<br>prüfen</b><span>Werkzeuge</span><span>Ich</span>
  </nav>
</div>
```

### 4-a Werkzeuge – Das Sachregister: Statt Kachelgitter und separater Premiumliste gliedern schmale Randüberschriften ein offenes Verzeichnis nach tatsächlichen Aufgaben.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="margin:48px 18px 0">
    <div style="font:600 35px var(--font-head);margin-bottom:18px">Werkzeuge</div>
    <div style="display:grid;grid-template-columns:91px 1fr;border-top:var(--rule) solid var(--line);padding:7px 0">
      <b style="font-size:15px;line-height:20px;color:var(--ac2);padding-top:12px">Messen</b>
      <div style="font-size:19px;line-height:23px">
        <div style="padding:11px 0;border-bottom:var(--hair) solid var(--line)"><span style="float:right;color:var(--ac2)">→</span>Tritte zählen</div>
        <div style="padding:11px 0;border-bottom:var(--hair) solid var(--line)"><span style="float:right;color:var(--ac2)">→</span>Wehen-Timer</div>
        <div style="padding:11px 0"><span style="float:right;color:var(--ac2)">→</span>Gewicht &amp; Blutdruck</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:91px 1fr;border-top:var(--hair) solid var(--line);padding:7px 0">
      <b style="font-size:15px;line-height:20px;color:var(--ac2);padding-top:12px">Festhalten</b>
      <div style="font-size:19px;line-height:23px">
        <div style="padding:11px 0;border-bottom:var(--hair) solid var(--line)"><span style="float:right;color:var(--ac2)">→</span>Beschwerden</div>
        <div style="padding:11px 0;border-bottom:var(--hair) solid var(--line)"><b style="float:right;font-size:15px;color:var(--ac)">Plus</b>Bauchfotos</div>
        <div style="padding:11px 0"><b style="float:right;font-size:15px;color:var(--ac)">Plus</b>Bericht als PDF</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:91px 1fr;border-top:var(--hair) solid var(--line);padding:7px 0">
      <b style="font-size:15px;line-height:20px;color:var(--ac2);padding-top:12px">Planen</b>
      <div style="font-size:19px;line-height:23px">
        <div style="padding:9px 0;border-bottom:var(--hair) solid var(--line)"><span style="float:right;color:var(--ac2)">→</span>Termine<div style="font-size:15px;line-height:18px;color:var(--sub)">Mit Erinnerungen</div></div>
        <div style="padding:11px 0;border-bottom:var(--hair) solid var(--line)"><span style="float:right;color:var(--ac2)">→</span>Kliniktasche</div>
        <div style="padding:11px 0;border-bottom:var(--hair) solid var(--line)"><b style="float:right;font-size:15px;color:var(--ac)">Plus</b>Geburtsplan</div>
        <div style="padding:11px 0"><b style="float:right;font-size:15px;color:var(--ac)">Plus</b>Namen</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:91px 1fr;border-top:var(--hair) solid var(--line);padding:7px 0">
      <b style="font-size:15px;line-height:20px;color:var(--ac2);padding-top:12px">Essen</b>
      <div style="font-size:19px;line-height:23px">
        <div style="padding:11px 0;border-bottom:var(--hair) solid var(--line)"><span style="float:right;color:var(--ac2)">→</span>Lebensmittel-Liste</div>
        <div style="padding:11px 0"><span style="float:right;color:var(--ac2)">→</span>Geprüftes Essen</div>
      </div>
    </div>
    <div style="padding-top:8px;border-top:var(--hair) solid var(--line);font-size:15px;color:var(--sub)">
      <b style="color:var(--ac)">Plus</b> kennzeichnet kostenpflichtige Extras.
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:60px;padding:0 6px 23px;display:grid;grid-template-columns:72px 76px 82px 100px 48px;align-items:center;text-align:center;background:var(--card);border-top:var(--hair) solid var(--line);font-size:15px;color:var(--sub)">
    <span>Heute</span><span>Woche</span><b style="background:var(--tint);color:var(--ink);padding:6px 0;border-radius:var(--radius);line-height:17px">Essen<br>prüfen</b><b style="color:var(--ac);text-decoration:underline;text-underline-offset:7px">Werkzeuge</b><span>Ich</span>
  </nav>
</div>
```

### 4-b Werkzeuge – Der Schnellzugriff: Zwei frei zugängliche Messwerkzeuge bilden eine asymmetrische Bedienleiste über einem alphabetischen Verzeichnis mit integrierter Plus-Kennzeichnung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="margin:48px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:600 35px var(--font-head)">Werkzeuge</b>
      <span style="color:var(--ac2);font-size:16px">Suchen →</span>
    </div>
    <div style="margin:18px -20px 19px;background:var(--tint);padding:17px 20px;display:grid;grid-template-columns:1fr 137px;align-items:center;gap:13px">
      <div>
        <div style="color:var(--sub);font-size:15px;margin-bottom:4px">Schnell starten</div>
        <b style="font:600 25px/30px var(--font-head)">Tritte zählen</b>
        <div style="font-size:16px;color:var(--ac2);margin-top:6px">Öffnen →</div>
      </div>
      <div style="background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:13px 9px;text-align:center;font-weight:700;font-size:19px;line-height:23px">Wehen-<br>Timer</div>
    </div>
    <div style="color:var(--sub);font-size:15px;letter-spacing:1px;padding-bottom:8px;border-bottom:var(--rule) solid var(--line)">WEITERE WERKZEUGE · A–Z</div>
    <div style="font-size:18px;line-height:22px">
      <div style="padding:11px 0;border-bottom:var(--hair) solid var(--line)"><b style="float:right;color:var(--ac);font-size:15px">Plus</b>Bauchfotos</div>
      <div style="padding:11px 0;border-bottom:var(--hair) solid var(--line)"><b style="float:right;color:var(--ac);font-size:15px">Plus</b>Bericht als PDF</div>
      <div style="padding:11px 0;border-bottom:var(--hair) solid var(--line)"><span style="float:right;color:var(--ac2)">→</span>Beschwerden</div>
      <div style="padding:11px 0;border-bottom:var(--hair) solid var(--line)"><b style="float:right;color:var(--ac);font-size:15px">Plus</b>Geburtsplan</div>
      <div style="padding:11px 0;border-bottom:var(--hair) solid var(--line)"><span style="float:right;color:var(--ac2)">→</span>Geprüftes Essen</div>
      <div style="padding:11px 0;border-bottom:var(--hair) solid var(--line)"><span style="float:right;color:var(--ac2)">→</span>Gewicht &amp; Blutdruck</div>
      <div style="padding:11px 0;border-bottom:var(--hair) solid var(--line)"><span style="float:right;color:var(--ac2)">→</span>Kliniktasche</div>
      <div style="padding:11px 0;border-bottom:var(--hair) solid var(--line)"><span style="float:right;color:var(--ac2)">→</span>Lebensmittel-Liste</div>
      <div style="padding:11px 0;border-bottom:var(--hair) solid var(--line)"><b style="float:right;color:var(--ac);font-size:15px">Plus</b>Namen</div>
      <div style="padding:11px 0"><span style="float:right;color:var(--ac2)">→</span>Termine mit Erinnerung</div>
    </div>
    <div style="color:var(--sub);font-size:15px;margin-top:11px">Tritte, Wehen, Werte und Termine bleiben gratis.</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:60px;padding:0 6px 23px;display:grid;grid-template-columns:72px 76px 82px 100px 48px;align-items:center;text-align:center;background:var(--card);border-top:var(--hair) solid var(--line);font-size:15px;color:var(--sub)">
    <span>Heute</span><span>Woche</span><b style="background:var(--tint);color:var(--ink);padding:6px 0;border-radius:var(--radius);line-height:17px">Essen<br>prüfen</b><b style="color:var(--ac);text-decoration:underline;text-underline-offset:7px">Werkzeuge</b><span>Ich</span>
  </nav>
</div>
```

### 5-a Ich – Das persönliche Blatt: Der errechnete Termin ersetzt den Kontokopf, persönliche Angaben erscheinen als offener Satzspiegel und das Abo folgt erst nach den Einstellungen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="margin:48px 20px 0;font-size:18px">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:600 35px var(--font-head)">Ich</b>
      <span style="font-size:15px;color:var(--sub)">Auf diesem iPhone</span>
    </div>
    <div style="margin-top:22px">
      <div style="color:var(--ac2);font-size:16px">Errechneter Termin</div>
      <div style="display:flex;align-items:center;justify-content:space-between;margin-top:5px">
        <b style="font:600 38px/45px var(--font-head)">8. April 2027</b>
        <span style="font-size:16px;color:var(--ac2)">Ändern</span>
      </div>
      <div style="font-size:16px;color:var(--sub);margin-top:4px">24. Woche · Noch 115 Tage</div>
    </div>
    <div style="border-top:var(--rule) solid var(--line);margin-top:21px">
      <div style="padding:14px 0;border-bottom:var(--hair) solid var(--line);display:flex;justify-content:space-between">
        <span>Ernährung</span><span style="color:var(--ac2)">Vegetarisch ›</span>
      </div>
      <div style="padding:14px 0;border-bottom:var(--hair) solid var(--line);display:flex;justify-content:space-between">
        <span>Toxoplasmose-Schutz</span><span style="color:var(--ac2)">Unbekannt ›</span>
      </div>
      <div style="padding:14px 0;border-bottom:var(--hair) solid var(--line);display:flex;justify-content:space-between">
        <span>Erinnerungen</span><span style="color:var(--ac2)">Aktiv ›</span>
      </div>
      <div style="padding:14px 0;display:flex;justify-content:space-between">
        <span>Sprache</span><span style="color:var(--ac2)">Deutsch ›</span>
      </div>
    </div>
    <div style="background:var(--card);padding:17px 20px;margin:13px -20px 0">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font:600 27px var(--font-head);color:var(--ac)">Plus</b>
        <b style="font-size:17px;color:var(--ac2)">Angebot ansehen →</b>
      </div>
      <div style="font-size:17px;line-height:22px;margin-top:7px">Geburtsplan, Namen, Bauchfotos und PDF-Berichte.</div>
      <div style="font-size:17px;line-height:23px;font-weight:600;margin-top:10px">29,99 € / Jahr oder 5,99 € / Monat</div>
      <div style="font-size:15px;color:var(--sub);line-height:20px;margin-top:5px">7 Tage gratis für Berechtigte, danach zum gewählten Preis. Automatische Verlängerung bis zur Kündigung.</div>
    </div>
    <div style="font-size:16px;line-height:21px;color:var(--sub);padding:15px 0;border-bottom:var(--hair) solid var(--line)">
      Woche, Tritte, Wehen, Werte und Termine bleiben kostenlos.
    </div>
    <div style="padding:15px 0;color:var(--warn);font-size:17px;font-weight:600">Schwangerschaft in der App beenden …</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:60px;padding:0 6px 23px;display:grid;grid-template-columns:72px 76px 82px 100px 48px;align-items:center;text-align:center;background:var(--card);border-top:var(--hair) solid var(--line);font-size:15px;color:var(--sub)">
    <span>Heute</span><span>Woche</span><b style="background:var(--tint);color:var(--ink);padding:6px 0;border-radius:var(--radius);line-height:17px">Essen<br>prüfen</b><span>Werkzeuge</span><b style="color:var(--ac);text-decoration:underline;text-underline-offset:7px">Ich</b>
  </nav>
</div>
```

### 5-b Ich – Einstellungen mit Kontext: Eine zweigeteilte Kapitelansicht verbindet Termin und Datenschutz im Kopf mit erklärenden Einstellungen und einem sachlichen Preisvergleich statt eines Premium-Werbebanners.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 20px 19px;background:var(--card)">
    <div style="font:600 33px var(--font-head)">Meine Angaben</div>
    <div style="display:flex;align-items:center;gap:18px;margin-top:17px">
      <div style="font:700 56px/58px var(--font-num);color:var(--ac)">23+4</div>
      <div style="font-size:17px;line-height:23px;border-left:var(--hair) solid var(--line);padding-left:17px">
        <span style="color:var(--sub)">Errechneter Termin</span><br>
        <b>8. April 2027</b> <span style="color:var(--ac2)">›</span>
      </div>
    </div>
    <div style="color:var(--sub);font-size:16px;margin-top:13px">Kein Konto. Ihre Angaben bleiben auf dem iPhone.</div>
  </div>
  <div style="padding:17px 20px 0;font-size:18px;line-height:23px">
    <div style="display:grid;grid-template-columns:87px 1fr">
      <b style="font-size:15px;color:var(--ac2);padding-top:9px">Persönlich</b>
      <div>
        <div style="padding:8px 0 12px;border-bottom:var(--hair) solid var(--line)">
          <span style="float:right;color:var(--ac2)">›</span><b>Ernährung</b>
          <div style="font-size:16px;color:var(--sub)">Vegetarisch</div>
        </div>
        <div style="padding:12px 0">
          <span style="float:right;color:var(--ac2)">›</span><b>Toxoplasmose-Schutz</b>
          <div style="font-size:16px;color:var(--sub)">Status unbekannt</div>
        </div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:87px 1fr;border-top:var(--hair) solid var(--line);padding-top:6px">
      <b style="font-size:15px;color:var(--ac2);padding-top:11px">App</b>
      <div>
        <div style="padding:11px 0;border-bottom:var(--hair) solid var(--line)">
          <span style="float:right;color:var(--ac2);font-size:16px">Aktiv ›</span>Erinnerungen
        </div>
        <div style="padding:11px 0">
          <span style="float:right;color:var(--ac2);font-size:16px">Deutsch ›</span>Sprache
        </div>
      </div>
    </div>
    <div style="border-top:var(--rule) solid var(--line);margin-top:8px;padding-top:15px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font:600 25px var(--font-head)">Plus entdecken</b><span style="color:var(--ac2);font-weight:600">Details →</span>
      </div>
      <div style="display:flex;justify-content:space-between;margin-top:12px;font-size:17px">
        <span>Jahresabo</span><b>29,99 € / Jahr</b>
      </div>
      <div style="display:flex;justify-content:space-between;padding:7px 0;font-size:17px">
        <span>Monatsabo</span><b>5,99 € / Monat</b>
      </div>
      <div style="font-size:15px;line-height:20px;color:var(--sub)">7 Tage gratis für Berechtigte. Danach gewählter Preis bis zur Kündigung. Woche, Tritte, Wehen, Werte und Termine bleiben gratis.</div>
    </div>
    <div style="border-top:var(--hair) solid var(--line);margin-top:17px;padding-top:14px;color:var(--warn);font-size:17px;font-weight:600">Schwangerschaft in der App beenden …</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:60px;padding:0 6px 23px;display:grid;grid-template-columns:72px 76px 82px 100px 48px;align-items:center;text-align:center;background:var(--card);border-top:var(--hair) solid var(--line);font-size:15px;color:var(--sub)">
    <span>Heute</span><span>Woche</span><b style="background:var(--tint);color:var(--ink);padding:6px 0;border-radius:var(--radius);line-height:17px">Essen<br>prüfen</b><span>Werkzeuge</span><b style="color:var(--ac);text-decoration:underline;text-underline-offset:7px">Ich</b>
  </nav>
</div>
```

### 6-a Essen prüfen – Das Prüfprotokoll: Statt Suchfeld, Filterchips und Artikelübersicht erscheint ein nach möglichem Risiko geordnetes Zutatenprotokoll mit sichtbarer Erkennungsunsicherheit und Quellen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="margin:48px 20px 0;font-size:17px;line-height:22px">
    <div style="display:flex;justify-content:space-between;color:var(--ac2)">
      <span>‹ Neues Foto</span><span>Zutaten ändern</span>
    </div>
    <div style="font:600 34px/39px var(--font-head);margin:17px 0 9px">Drei Zutaten erkannt</div>
    <div style="color:var(--sub);font-size:16px;line-height:21px">Schätzung aus dem Foto, kann sich irren. Bitte prüfen Sie die Zutaten und Zubereitung.</div>
    <div style="margin:17px -20px 0;padding:15px 20px;background:var(--card)">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font:600 25px var(--font-head)">Lachs</b>
        <b style="color:var(--warn);font-size:18px">Lieber nicht*</b>
      </div>
      <div style="margin-top:7px">* Falls kalt geräuchert: Listerien sind möglich. Die Zubereitung ist auf dem Foto nicht sicher erkennbar.</div>
      <div style="display:flex;justify-content:space-between;margin-top:10px;font-size:15px">
        <span style="color:var(--sub)">Erkennung: unsicher</span><span style="color:var(--ac2)">BfR · Listerien ↗</span>
      </div>
      <div style="font-weight:700;color:var(--ac2);margin-top:11px">Zubereitung angeben →</div>
    </div>
    <div style="padding:16px 0;border-bottom:var(--hair) solid var(--line)">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font:600 24px var(--font-head)">Blattsalat</b><b style="color:var(--ac)">Mit Vorsicht</b>
      </div>
      <div style="margin-top:7px">Gründlich waschen. Ob das bereits geschehen ist, zeigt das Foto nicht.</div>
      <div style="font-size:15px;display:flex;justify-content:space-between;margin-top:9px">
        <span style="color:var(--sub)">Erkennung: mittel</span><span style="color:var(--ac2)">Gesund ins Leben ↗</span>
      </div>
    </div>
    <div style="padding:16px 0">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font:600 24px var(--font-head)">Brot</b><b style="color:var(--ok)">Passt</b>
      </div>
      <div style="margin-top:7px">Durchgebackenes Brot ohne weiteren Belag ist grundsätzlich geeignet.</div>
      <div style="font-size:15px;display:flex;justify-content:space-between;margin-top:9px">
        <span style="color:var(--sub)">Erkennung: hoch</span><span style="color:var(--ac2)">Gesund ins Leben ↗</span>
      </div>
    </div>
    <div style="margin-top:7px;border:var(--rule) solid var(--ac2);border-radius:var(--radius);padding:13px;text-align:center;color:var(--ac2);font-size:18px;font-weight:700">＋ Zutat ergänzen</div>
    <div style="color:var(--sub);font-size:15px;line-height:20px;margin-top:12px">Die Erkennungsstufe beschreibt das Foto, nicht die Sicherheit des Essens.</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:60px;padding:0 6px 23px;display:grid;grid-template-columns:72px 76px 82px 100px 48px;align-items:center;text-align:center;background:var(--card);border-top:var(--hair) solid var(--line);font-size:15px;color:var(--sub)">
    <span>Heute</span><span>Woche</span><b style="background:var(--ac);color:var(--onac);padding:6px 0;border-radius:var(--radius);line-height:17px">Essen<br>prüfen</b><span>Werkzeuge</span><span>Ich</span>
  </nav>
</div>
```

### 6-b Essen prüfen – Die Rückfrage: Eine entscheidungsrelevante Frage zur Zubereitung erhält Vorrang vor dem vorläufigen Zutatenbefund und ersetzt die redaktionelle Entdeckungsseite des Vergleichsbilds.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="margin:48px 20px 0;font-size:17px;line-height:22px">
    <div style="display:flex;justify-content:space-between;color:var(--ac2)">
      <span>‹ Foto ändern</span><span>3 Zutaten</span>
    </div>
    <div style="margin:17px -20px 0;background:var(--card);padding:18px 20px">
      <div style="font-size:15px;font-weight:700;letter-spacing:1px;color:var(--ac)">EINE ANGABE FEHLT</div>
      <div style="font:600 33px/37px var(--font-head);margin:9px 0">Wie wurde der Lachs zubereitet?</div>
      <div style="color:var(--sub);font-size:16px;line-height:21px">Schätzung aus dem Foto, kann sich irren. Die Zubereitung ist nicht erkennbar.</div>
      <div style="margin-top:14px;color:var(--ac2);font-size:18px;font-weight:600">
        <div style="padding:10px 0;border-top:var(--hair) solid var(--line)"><span style="float:right">→</span>Ganz durchgegart</div>
        <div style="padding:10px 0;border-top:var(--hair) solid var(--line)"><span style="float:right">→</span>Roh oder kalt geräuchert</div>
        <div style="padding:10px 0 4px;border-top:var(--hair) solid var(--line)"><span style="float:right">→</span>Ich weiß es nicht</div>
      </div>
    </div>
    <div style="font:600 25px var(--font-head);margin:17px 0 12px">Vorläufige Einschätzung</div>
    <div style="border-left:var(--rule) solid var(--warn);padding-left:12px">
      <div style="display:flex;justify-content:space-between"><b>Lachs</b><b style="color:var(--warn)">Lieber nicht</b></div>
      <div style="font-size:16px;line-height:20px;margin-top:4px">Solange roh oder kalt geräuchert möglich ist: Listerienrisiko.</div>
      <div style="font-size:15px;color:var(--sub);margin-top:4px">Unsicher erkannt · <span style="color:var(--ac2)">BfR ↗</span></div>
    </div>
    <div style="border-left:var(--rule) solid var(--ac);padding-left:12px;margin-top:15px">
      <div style="display:flex;justify-content:space-between"><b>Blattsalat</b><b style="color:var(--ac)">Mit Vorsicht</b></div>
      <div style="font-size:16px;line-height:20px;margin-top:4px">Vor dem Essen gründlich waschen.</div>
      <div style="font-size:15px;color:var(--sub);margin-top:4px">Erkennung: mittel · <span style="color:var(--ac2)">Gesund ins Leben ↗</span></div>
    </div>
    <div style="border-left:var(--rule) solid var(--ok);padding-left:12px;margin-top:15px">
      <div style="display:flex;justify-content:space-between"><b>Brot</b><b style="color:var(--ok)">Passt</b></div>
      <div style="font-size:16px;line-height:20px;margin-top:4px">Wenn durchgebacken und ohne Belag.</div>
      <div style="font-size:15px;color:var(--sub);margin-top:4px">Erkennung: hoch · <span style="color:var(--ac2)">Gesund ins Leben ↗</span></div>
    </div>
    <div style="margin-top:17px;padding-top:13px;border-top:var(--hair) solid var(--line);display:flex;justify-content:space-between;color:var(--ac2);font-size:17px;font-weight:600">
      <span>＋ Zutat ergänzen</span><span>Liste ändern</span>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:60px;padding:0 6px 23px;display:grid;grid-template-columns:72px 76px 82px 100px 48px;align-items:center;text-align:center;background:var(--card);border-top:var(--hair) solid var(--line);font-size:15px;color:var(--sub)">
    <span>Heute</span><span>Woche</span><b style="background:var(--ac);color:var(--onac);padding:6px 0;border-radius:var(--radius);line-height:17px">Essen<br>prüfen</b><span>Werkzeuge</span><span>Ich</span>
  </nav>
</div>
```

## 3. Empfehlung je Bildschirm

### Bewertungsgrundlage A–F

**Wichtig:** Die Gewichte sind vorgegeben, die Bedeutungen nicht. Folgende Zuordnung ist meine Arbeitsannahme. Sie ist keine nachträglich behauptete Vorgabe aus dem Soll.

| Kriterium | Gewicht | Bewertungsfrage |
|---|---:|---|
| A – Eigenständigkeit | 25 % | Unterscheiden sich Aufbau, Schwerpunkt und visuelle Mechanik substanziell vom Vergleich? |
| B – Gebrauchstauglichkeit | 20 % | Findet und bedient eine müde Nutzerin die wichtigste Funktion schnell? |
| C – Lesbarkeit | 15 % | Funktionieren Hierarchie, Kontrast, Schrift und Informationsdichte auch nachts? |
| D – Markenwirkung | 10 % | Ist der Bildschirm wiedererkennbar, hochwertig und frei von austauschbarer Vorlagenästhetik? |
| E – Produkttreue und Vertrauen | 20 % | Erfüllt der Bildschirm das Soll vollständig, ohne medizinische oder kommerzielle Scheinsicherheit? |
| F – Umsetzbarkeit | 10 % | Ist das Konzept nativ, barrierearm und in acht Sprachen realistisch umsetzbar? |

**Bewertung:** 1 = unzureichend, 3 = brauchbar mit relevanten Schwächen, 5 = sehr stark. Alle Einzelnoten sind **meine Schätzung**, keine Nutzertestdaten. Gewichtete Ergebnisse sind aus diesen Schätzungen berechnet.

### Bewertung der zwölf Varianten

| Bildschirm | Variante | A | B | C | D | E | F | Gesamt / 100 |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Heute | **1-a Tagesblatt** | 5 | 5 | 4 | 5 | 5 | 4 | **95** |
| | 1-b Tagesagenda | 5 | 3 | 4 | 5 | 4 | 4 | 83 |
| Wehen-Timer | 2-a Messstation | 4 | 5 | 5 | 4 | 5 | 4 | 91 |
| | **2-b Zeitprotokoll** | 5 | 5 | 4 | 5 | 5 | 4 | **95** |
| Woche | **3-a Wochenkapitel** | 5 | 5 | 5 | 5 | 5 | 4 | **98** |
| | 3-b Randregister | 5 | 4 | 3 | 5 | 4 | 3 | 82 |
| Werkzeuge | **4-a Sachregister** | 5 | 4 | 4 | 5 | 5 | 3 | **89** |
| | 4-b Schnellzugriff | 4 | 4 | 4 | 4 | 4 | 4 | 80 |
| Ich | **5-a Persönliches Blatt** | 4 | 5 | 5 | 4 | 5 | 5 | **93** |
| | 5-b Einstellungen | 5 | 4 | 4 | 4 | 4 | 3 | 83 |
| Essen prüfen | 6-a Prüfprotokoll | 5 | 4 | 5 | 4 | 4 | 4 | 88 |
| | **6-b Rückfrage** | 5 | 5 | 4 | 5 | 5 | 3 | **93** |

### Begründung nach A–F

| Bildschirm | Wahl | A – Eigenständigkeit | B – Gebrauch | C – Lesbarkeit | D – Marke | E – Vertrauen | F – Umsetzung |
|---|---|---|---|---|---|---|---|
| Heute | **1-a** | Tagesmaß und Naturstich statt Babybühne. | Der tägliche Stand bleibt immer oben. | Klarer Leitwert; unterer Bereich etwas dicht. | Beide Hauptmarkenzeichen wirken zusammen. | Keine künstlich priorisierte Messfunktion. | Tagesmaß und Übersetzungen benötigen flexible Breiten. |
| Wehen-Timer | **2-b** | Vertikale Chronologie und untere Messfläche statt Rundknopf. | Stoppfläche unten ist einhändig besser erreichbar. | Zeiten und Abstände klar; Hinweise verlangen Platz. | Eigenständige Zeitspur. | Kein falsches Abwarten vor dem Termin. | Fixierte Bedienfläche muss auch bei großer Schrift sichtbar bleiben. |
| Woche | **3-a** | Redaktionelles Kapitel statt Bilderkarussell. | Inhalt unmittelbar erfassbar; eindeutige Vor-/Zurückwahl. | Volle Textbreite schlägt das Seitenregister. | Stärkster Einsatz der Serifenschrift. | Alle vier Wocheninhalte sichtbar. | Redaktioneller Aufwand, technisch einfach. |
| Werkzeuge | **4-a** | Sachregister statt Kacheln und Premiumabteilung. | Aufgabenbezogene Suche ist verständlicher als alphabetische Suche. | Gute Scanbarkeit, teilweise knapp. | Randüberschriften ergeben einen eigenen Charakter. | Kostenpflichtige Funktionen korrekt am Einsatzort gekennzeichnet. | Lange Übersetzungen sind eine echte Schwachstelle der Randspalte. |
| Ich | **5-a** | Termin statt Konto und Werbebanner. | Einstellungen mit aktuellem Wert sofort sichtbar. | Ruhige vertikale Leserichtung. | Konsistent, bewusst zurückhaltend. | Preise, kostenlose Funktionen und sensible Abschlussaktion getrennt. | Einfachstes lokalisiertes Layout der sechs Gewinner. |
| Essen prüfen | **6-b** | Rückfragebasierte Entscheidungsoberfläche statt Artikelsammlung. | Nutzerin kann die wichtigste Unsicherheit direkt beseitigen. | Etwas dichter als 6-a, aber klare Priorität. | Ein charakteristischer Produktmoment, nicht nur ein schöner Bericht. | Zubereitung wird nicht aus einem Foto erfunden. | Höherer Aufwand für Regeln, Rückfragen und redaktionelle Quellen. |

### Kontrolle der strukturellen Eigenständigkeit

Bewertung gegenüber dem jeweils zugehörigen vorgelegten Vergleichsbild. Ein Haken bedeutet eine **inhaltlich erkennbare strukturelle Veränderung**; andere Farben oder Schriftarten allein zählen nicht. Nicht vorhandene Diagramme werte ich nicht automatisch als Unterschied.

| Variante | Hauptelement | Anordnung | Diagrammart | Hauptknöpfe | Gruppierung | Aufteilung | Summe |
|---|:---:|:---:|:---:|:---:|:---:|:---:|---:|
| 1-a | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6 |
| 1-b | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6 |
| 2-a | — | ✓ | ✓ | ✓ | ✓ | ✓ | 5 |
| 2-b | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6 |
| 3-a | ✓ | ✓ | — | ✓ | ✓ | ✓ | 5 |
| 3-b | ✓ | ✓ | — | ✓ | ✓ | ✓ | 5 |
| 4-a | ✓ | ✓ | — | ✓ | ✓ | ✓ | 5 |
| 4-b | ✓ | ✓ | — | ✓ | ✓ | ✓ | 5 |
| 5-a | ✓ | ✓ | — | ✓ | ✓ | ✓ | 5 |
| 5-b | ✓ | ✓ | — | ✓ | ✓ | ✓ | 5 |
| 6-a | ✓ | ✓ | — | ✓ | ✓ | ✓ | 5 |
| 6-b | ✓ | ✓ | — | ✓ | ✓ | ✓ | 5 |

**Einschränkung:** Das ist eine gestalterische Prüfung anhand der sechs definierten Aufbau-Punkte, keine rechtliche Freigabe. Insbesondere ist das vorgelegte m-6 entgegen seiner Bezeichnung keine erkennbare Ergebnisansicht einer Fotoanalyse, sondern eine Lebensmittel- und Artikelübersicht. Die strukturelle Abgrenzung zu diesem Bild ist deshalb leicht; eine Abgrenzung zu einer unbekannten tatsächlichen Ergebnisansicht kann ich nicht bestätigen.

### Was ich vor der Umsetzung verbindlich ändern oder absichern würde

| Priorität | Bildschirm | Entscheidung |
|---|---|---|
| **P0** | Wehen-Timer | **5-1-1 nicht pauschal als Handlungsgrenze verwenden.** Bei der dargestellten Schwangerschaftswoche 23+4 wäre das besonders problematisch. Schwangerschaftswoche, Warnzeichen und individuelle ärztliche Empfehlungen müssen Vorrang haben. Die medizinischen Texte einschließlich der Unterscheidung zwischen Klinik- und Notruf müssen fachlich freigegeben werden. |
| **P0** | Essen prüfen | **Eine Fotoerkennung ist kein Sicherheitsnachweis.** Temperatur, Pasteurisierung, Waschzustand, Kühlkette und versteckte Zutaten sind aus einem Tellerfoto häufig nicht zuverlässig feststellbar. Deshalb 6-b. Bei unbekannten entscheidenden Angaben darf es kein vorbehaltloses positives Gesamturteil geben. |
| **P0** | Essen prüfen | Die Quellenbeschriftungen im Entwurf sind noch keine ausreichende Belegführung. Jede produktive Regel braucht eine konkrete überprüfte Quelle, Geltungsbereich, redaktionellen Prüfstand und nachvollziehbare Zuordnung zur Zutat. Keine erfundenen Konfidenzwerte. |
| **P0** | Ich / Plus | **„Alles bleibt auf dem iPhone“ ist ein technisches Versprechen.** Es darf nur stehen bleiben, wenn Fotoanalyse, Speicherung, Diagnostik, Sicherungen und gegebenenfalls Drittanbieter-Dienste dazu passen. Ein serverbasierter Fotoanalysedienst wäre damit ohne Änderung des Versprechens unvereinbar. |
| **P1** | Heute | Folsäure und Jod nicht als universell richtige tägliche Pflicht darstellen. Abhaken erst nach individueller Einrichtung, ohne unaufgeforderte Dosierungs- oder Einnahmeempfehlung. Kein Schuld erzeugender Serienzähler. |
| **P1** | Heute | 1-b macht den nächsten Termin zu wichtig. Was passiert nach einem Termin oder ohne eingetragenen Termin? 1-a besitzt den stabileren Aufbau über die gesamte Schwangerschaft. |
| **P1** | Ich / Plus | Die dargestellte Probephase ist eine Produktannahme. Ob sie für beide Laufzeiten gilt, fehlt im Soll. Im echten Kaufprozess tatsächliche Store-Preise, Berechtigung, anschließende Zahlung und Verlängerung eindeutig ausweisen. |
| **P1** | Ich | Das Beenden der Schwangerschaft ist kein Abo-Kündigungsprozess. Getrennte, sensible Folgeseite mit Wahlmöglichkeiten für Erinnerungen und gespeicherte Daten; bei laufendem Plus zusätzlich einen sachlichen Hinweis zur Aboverwaltung. |
| **P1** | Alle | Keine erzwungene Ein-Bildschirm-Darstellung in Produktion. Größere Schrift, Übersetzungen und kleinere Geräte müssen vertikales Scrollen erlauben. Bei 4-a wird das Randregister bei Platzmangel zur Abschnittsüberschrift. Die Mindestgröße von 44 × 44 pt für Bedienziele entspricht meiner Erinnerung an Apples Gestaltungsempfehlungen; die statischen Entwürfe sind kein Nachweis ihrer vollständigen Einhaltung. |
| **P2** | Heute / Woche | Die Naturstiche sind ein echtes Differenzierungsmerkmal, verursachen aber laufenden Illustrationsaufwand. Lieber wenige sorgfältig entwickelte Größenvergleiche als zahlreiche unkontrolliert erzeugte Motive. |

**Zum Abo selbst:** 29,99 € jährlich gegenüber 5,99 € monatlich ergibt rechnerisch einen Jahrespreisvorteil von rund 58,3 % gegenüber zwölf Monatszahlungen. Das ist Mathematik, kein Beleg für eine optimale Preisgestaltung. Die Schwangerschaft ist ein zeitlich begrenzter Nutzungsanlass. Gerade deshalb würde ich das Monatsabo nicht verstecken und keine künstliche Jahresbindung durch eine irreführende Monatsäquivalenz bewerben.

Aus dem Gedächtnis verlangt Apple bei automatisch verlängernden Abos unter anderem eine verständliche Darstellung der Leistung und der Zahlungsbedingungen sowie einen fortlaufenden Gegenwert. Die aktuelle konkrete Richtlinienfassung habe ich nicht überprüft. Eine separate Kaufansicht muss vor Veröffentlichung einschließlich Wiederherstellung von Käufen, Vertragsinformationen, Datenschutz und tatsächlicher Store-Konfiguration geprüft werden. Die hier entworfene Ich-Seite ist bewusst **keine abschließende Kaufansicht**.

**Meine Gesamtentscheidung: 1-a · 2-b · 3-a · 4-a · 5-a · 6-b.** Das ergibt eine zusammenhängende Marke, ohne sechs Varianten derselben Kartenoberfläche zu bauen. Der stärkste visuelle Unterschied zum Marktführer ist das Tagesblatt. Der stärkste potenzielle Produktunterschied ist die ehrliche, rückfragebasierte Essensprüfung. Letztere sollte vor einer aufwendigen Illustrationsproduktion technisch und fachlich validiert werden.
