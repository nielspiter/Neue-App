# Gegenlesen: frage-design-schwangerschaft-entwurf-1

Stand: 2026-12-14 17:37 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft-soll.md docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft/m-1.jpg docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft/m-2.jpg docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft/m-3.jpg docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft/m-4.jpg docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft/m-5.jpg docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft/m-6.jpg · geschätzte Kosten: 0.90 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Eigener Grundstil: Nachtregister

**Inspiration:** Ein sorgfältig gesetzter astronomischer Taschenkalender, in dem Datumsfahnen, feine Messzeichnungen und unterschiedlich breite Textspalten auch bei wenig Licht Orientierung geben.

**Schriftpaar:** Newsreader (Überschriften, redaktionelle Akzente) und Source Sans 3 (Bedienung, Fließtext, Zahlen mit tabellarischer Laufweite). Beide kenne ich aus dem Google-Fonts-Katalog; die aktuelle Verfügbarkeit und die Zeichenabdeckung aller acht noch nicht benannten Sprachen habe ich nicht live geprüft.

```css
:root {
  --bg: #10192B;
  --card: #192840;
  --ink: #F1F4FC;
  --sub: #B7C8DF;
  --line: #607693;
  --hair: #354966;
  --ac: #FFDA78;
  --onac: #10192B;
  --ac2: #99CAFF;
  --warn: #FFAF99;
  --ok: #87DFC9;
  --tint: #243956;
  --radius: 5px;
  --rule: 1px;
  --font: "Source Sans 3", system-ui, sans-serif;
  --font-head: "Newsreader", Georgia, serif;
  --font-num: "Source Sans 3", system-ui, sans-serif;
}
```

| Gestaltungsentscheidung | Umsetzung |
|---|---|
| Eigene Marke 1: Datumsfahne | Goldener, unten eingeschnittener Papierstreifen. Kein Avatar, kein Statuskreis. |
| Eigene Marke 2: Erntemaß | Selbst gezeichnetes Lebensmittel mit Maßstrich und Endmarken. Der Vergleich dient der Größenvermittlung, nicht der Dekoration. |
| Hierarchie | Nachrichtenartige Serifentitel, kräftige Gebrauchsschrift, große tabellarische Zahlen, zurückhaltende Abschnittsbezeichnungen. |
| Flächen | Dunkelblauer Grund, einzelne durchgehende Farbflächen, überwiegend offene Zeilen. Keine Schatten. |
| Farbe | Gold für Handlung und Auswahl, Hellblau für Verweise, Apricot für Vorsicht, Türkis für bestätigte Zustände. Immer zusätzlich Text. |
| Nachtgebrauch | Dunkle Grundfläche ohne große weiße Lichtquellen. Ein heller Tagesmodus wäre für die fertige App zusätzlich sinnvoll. |
| Internationalisierung | Keine in Grafiken eingebrannten Texte; kurze Navigationsbegriffe, umbrechbare Inhalte, tabellarische Zahlen. |

**Einordnung der Verlässlichkeit:**

- **Sicher:** Die sechs Referenzbilder, die Vorgaben des Auftrags und die rechnerische Zuordnung von 23+4 zur 24. Schwangerschaftswoche. Bei 23+4 verbleiben bis 40+0 noch 115 Tage.
- **Aus dem Gedächtnis:** Schriftverfügbarkeit, allgemeine medizinische Orientierungstexte und die genannten Ernährungsquellen. Keine Live-Quellenprüfung.
- **Entwurf/Schätzung:** Sämtliche Beispielmesswerte, Erkennungsstufen, Termine, Nutzungszustände und gestalterischen Bewertungen. Keine erfundenen Nutzungsstudien oder Konversionszahlen.

**Zwei notwendige Richtigstellungen:** m-6 zeigt eine Artikel- und Lebensmittelsuche, kein individuelles Prüfergebnis. Außerdem wäre eine Darstellung von 23+4 als „23. Woche“ fachlich missverständlich. Die Entwürfe unterscheiden abgeschlossene Wochen und laufende Woche.

## 2. Zwölf statische HTML-Entwürfe

Die CSS-Variablen aus Abschnitt 1 werden vorausgesetzt. Die Schriften müssen im übergeordneten Dokument beziehungsweise lokal in der App bereitgestellt werden. Alle Zeichnungen sind eigenständige Inline-SVGs. Die oberen und unteren Reserven berücksichtigen die iPhone-Systembereiche, ohne eine künstliche Statusleiste nachzuzeichnen.

### 1-a Heute — Das Tagesblatt: Statt einer mittigen Babyillustration führen Datumsfahne, asymmetrische Wochenzahl, gezeichnetes Erntemaß und eine offene Handlungsliste durch den Tag.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 21px 0">
    <div style="display:flex;justify-content:space-between;align-items:flex-start">
      <div>
        <div style="font-size:17px;color:var(--sub)">Heute · 24. Schwangerschaftswoche</div>
        <div style="font:700 76px/1.04 var(--font-num);letter-spacing:-3px;font-variant-numeric:tabular-nums">23<span style="color:var(--ac)">+</span>4</div>
      </div>
      <div style="background:var(--ac);color:var(--onac);width:62px;height:96px;text-align:center;clip-path:polygon(0 0,100% 0,100% 100%,50% 89%,0 100%);font-size:14px;font-weight:700">
        <div style="padding-top:8px;letter-spacing:2px">MO</div>
        <div style="font:700 36px/1 var(--font-num)">14</div>DEZ
      </div>
    </div>
    <div style="font-size:18px;margin:6px 0 17px"><b>115 Tage</b> bis zum 8. April 2027</div>
    <div style="border-block:var(--rule) solid var(--line);display:flex;align-items:center;height:112px;gap:12px">
      <svg viewBox="0 0 152 94" width="152" height="94" style="flex-shrink:0">
        <g style="stroke:var(--ac2);stroke-width:calc(2 * var(--rule));fill:var(--tint)">
          <path d="M13 32 Q18 16 43 21 L119 33 Q141 35 143 51 Q141 67 121 68 L34 55 Q7 51 13 32Z"/>
          <path d="M18 30 L9 22 L4 27 L12 39 M24 30 Q57 29 125 45 M24 45 Q71 45 127 60" style="fill:none"/>
          <path d="M5 76 V87 M5 82 H144 M144 76 V87 M40 79 V85 M75 79 V85 M110 79 V85" style="stroke:var(--ac);stroke-width:var(--rule);fill:none"/>
        </g>
      </svg>
      <div>
        <div style="font-size:15px;color:var(--sub)">Etwa so lang wie eine</div>
        <div style="font:500 29px/1.2 var(--font-head);margin:4px 0">Zucchini</div>
        <div style="font-size:17px">ca. 30 cm · 600 g</div>
      </div>
    </div>
    <div style="margin:17px 0 14px;padding-left:13px;border-left:calc(3 * var(--rule)) solid var(--ac2)">
      <div style="color:var(--sub);font-size:15px">Nächste Vorsorge</div>
      <div style="font:500 25px/1.25 var(--font-head);margin-top:4px">Do., 17. Dez. · 10:30 Uhr</div>
      <div style="font-size:16px;color:var(--ac2)">Praxis am Park · Termin öffnen →</div>
    </div>
    <div style="font-size:19px">
      <div style="display:flex;justify-content:space-between;align-items:center;height:45px;border-top:var(--rule) solid var(--hair)">Tritte zählen <span style="color:var(--ac2)">→</span></div>
      <div style="display:flex;justify-content:space-between;align-items:center;height:45px;border-top:var(--rule) solid var(--hair)">Wehen messen <span style="color:var(--ac2)">→</span></div>
      <div style="display:flex;justify-content:space-between;align-items:center;height:45px;border-block:var(--rule) solid var(--hair)">Gewicht eintragen <span style="color:var(--ac2)">→</span></div>
    </div>
    <div style="margin-top:17px;font:500 24px var(--font-head)">Für heute</div>
    <div style="display:flex;justify-content:space-between;font-size:17px;margin:10px 0 15px">
      <span style="color:var(--ok)">✓ Folsäure</span><span>□ Jod abhaken</span>
    </div>
    <div style="display:flex;justify-content:space-between;font-size:17px">
      <b>Koffein</b><span>80 von 200 mg</span>
    </div>
    <div style="height:7px;background:var(--tint);margin-top:8px"><div style="width:40%;height:100%;background:var(--ac2)"></div></div>
    <div style="color:var(--ac2);font-size:16px;margin-top:8px">+ Getränk eintragen</div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:17% 18% 23% 26% 16%;align-items:center;text-align:center;height:64px;padding-bottom:26px;background:var(--card);color:var(--sub);font-size:15px;border-top:var(--rule) solid var(--line)">
    <b style="color:var(--ac)">Heute</b><span>Woche</span><b style="background:var(--tint);color:var(--ink);padding:9px 0;border-radius:var(--radius);line-height:1.1">Essen<br>prüfen</b><span>Werkzeuge</span><span>Ich</span>
  </nav>
</div>
```

### 1-b Heute — Der Terminplan: Eine durchgehende Tagesachse, ein herausgestellter Vorsorgetermin und eine nachgeordnete Größenzeichnung ersetzen die symmetrische Statistik und die zentralen Bildflächen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 20px 0">
    <div style="display:flex;gap:17px;align-items:center">
      <div style="width:65px;height:100px;flex-shrink:0;background:var(--ac);color:var(--onac);text-align:center;clip-path:polygon(0 0,100% 0,100% 100%,50% 88%,0 100%);font-size:15px;font-weight:700">
        <div style="padding-top:8px">MO</div><div style="font:700 37px/1.05 var(--font-num)">14</div>DEZ
      </div>
      <div>
        <div style="font:500 35px/1.1 var(--font-head)">24. Woche</div>
        <div style="font-size:19px;margin-top:5px"><b>23+4</b> · noch 115 Tage</div>
        <div style="font-size:16px;color:var(--sub)">Termin: 8. April 2027</div>
      </div>
    </div>
    <div style="margin:19px -20px 0;padding:17px 20px;background:var(--card);border-block:var(--rule) solid var(--line)">
      <div style="font-size:15px;color:var(--ac2);letter-spacing:1px">IN DREI TAGEN</div>
      <div style="font:500 30px/1.2 var(--font-head);margin:5px 0">Vorsorge in der Praxis</div>
      <div style="font-size:18px">17. Dezember · 10:30 Uhr <span style="color:var(--ac2)">→</span></div>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;height:111px">
      <div>
        <div style="color:var(--sub);font-size:15px">Ihr Baby, ungefähr</div>
        <div style="font:700 25px/1.4 var(--font-num)">30 cm · 600 g</div>
        <div style="font-size:16px">So lang wie eine Zucchini.</div>
      </div>
      <svg width="134" height="91" viewBox="0 0 150 100">
        <g style="stroke:var(--ac2);stroke-width:calc(2 * var(--rule));fill:var(--tint)">
          <path d="M13 25 Q23 11 42 21 L126 44 Q146 50 141 65 Q136 79 115 75 L32 47 Q9 44 13 25Z"/>
          <path d="M15 25 L8 15 L3 20 L12 34 M23 25 Q68 32 130 55 M24 37 Q76 49 128 68" style="fill:none"/>
          <path d="M5 83 V95 M5 89 H144 M144 83 V95 M40 86 V92 M75 86 V92 M110 86 V92" style="stroke:var(--ac);stroke-width:var(--rule);fill:none"/>
        </g>
      </svg>
    </div>
    <div style="font:500 26px var(--font-head);margin-bottom:13px">Heute im Blick</div>
    <div style="border-left:calc(2 * var(--rule)) solid var(--hair);padding:0 0 0 17px;margin-left:4px">
      <div style="font-size:17px;display:flex;justify-content:space-between;min-height:43px"><b>Folsäure</b><span style="color:var(--ok)">✓ Genommen</span></div>
      <div style="font-size:17px;display:flex;justify-content:space-between;min-height:43px"><b>Jod</b><span style="color:var(--ac2)">Als genommen markieren</span></div>
      <div style="font-size:17px;display:flex;justify-content:space-between">Koffein <b>80 / 200 mg</b></div>
      <div style="height:9px;background:var(--tint);margin:9px 0 6px"><div style="height:100%;width:40%;background:var(--ac)"></div></div>
      <div style="font-size:16px;color:var(--ac2)">Getränk hinzufügen →</div>
    </div>
    <div style="margin-top:20px;border-top:var(--rule) solid var(--line);padding-top:15px">
      <div style="display:flex;gap:10px;font-size:17px;font-weight:600">
        <div style="background:var(--ac);color:var(--onac);padding:13px 17px;border-radius:var(--radius)">Tritte zählen</div>
        <div style="padding:12px 14px;border:var(--rule) solid var(--ac2);color:var(--ac2);border-radius:var(--radius)">Wehen messen</div>
      </div>
      <div style="font-size:17px;margin-top:13px;color:var(--ac2)">Gewicht eintragen →</div>
    </div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:17% 18% 23% 26% 16%;align-items:center;text-align:center;height:64px;padding-bottom:26px;background:var(--card);color:var(--sub);font-size:15px;border-top:var(--rule) solid var(--line)">
    <b style="color:var(--ac)">Heute</b><span>Woche</span><b style="background:var(--tint);color:var(--ink);padding:9px 0;border-radius:var(--radius);line-height:1.1">Essen<br>prüfen</b><span>Werkzeuge</span><span>Ich</span>
  </nav>
</div>
```

### 2-a Wehen-Timer — Die Messleiste: Die laufende Messung steht links, die vergangenen Wehen werden als Dauerbalken dargestellt und die Stoppfläche liegt breit im unteren Greifbereich.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:49px 21px 0">
    <div style="display:flex;justify-content:space-between;color:var(--ac2);font-size:17px">
      <span>‹ Werkzeuge</span><span style="color:var(--sub)">39+2</span>
    </div>
    <div style="font:500 34px/1.2 var(--font-head);margin-top:17px">Wehen messen</div>
    <div style="display:flex;align-items:center;gap:19px;margin-top:11px">
      <div style="font:700 76px/1.1 var(--font-num);letter-spacing:-2px;font-variant-numeric:tabular-nums">00:42</div>
      <div style="font-size:16px;color:var(--ac);border-left:calc(3 * var(--rule)) solid var(--ac);padding-left:11px">Messung läuft<br><span style="color:var(--sub)">seit 09:40</span></div>
    </div>
    <div style="border-top:var(--rule) solid var(--line);margin-top:18px;padding-top:16px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <span style="font:500 24px var(--font-head)">Letzte Wehen</span>
        <span style="font-size:15px;color:var(--sub)">Dauer in Sekunden</span>
      </div>
      <div style="font-size:17px;font-variant-numeric:tabular-nums;margin-top:11px">
        <div style="display:grid;grid-template-columns:59px 1fr 48px;align-items:center;height:34px;gap:9px">09:34<div style="height:12px;background:var(--ac2);width:96.67%"></div><b>58 s</b></div>
        <div style="display:grid;grid-template-columns:59px 1fr 48px;align-items:center;height:34px;gap:9px">09:28<div style="height:12px;background:var(--ac2);width:90%"></div><b>54 s</b></div>
        <div style="display:grid;grid-template-columns:59px 1fr 48px;align-items:center;height:34px;gap:9px">09:21<div style="height:12px;background:var(--ac2);width:81.67%"></div><b>49 s</b></div>
      </div>
      <div style="margin-top:9px;font-size:17px;color:var(--sub)">Letzter Abstand: <b style="color:var(--ink)">6 Minuten</b> · Start zu Start</div>
    </div>
    <div style="margin-top:17px;border-block:var(--rule) solid var(--hair);padding:13px 0;font-size:16px;line-height:1.32">
      <b style="color:var(--ac2)">5–1–1 als Orientierung:</b> etwa alle 5 Minuten eine Wehe von 1 Minute, über 1 Stunde. Bei Unsicherheit früher anrufen.
    </div>
    <div style="font-size:17px;line-height:1.3;margin-top:15px;border-left:calc(3 * var(--rule)) solid var(--warn);padding-left:12px">
      <b style="color:var(--warn)">Nicht auf den Timer warten.</b><br>
      Bei Blutung, Fruchtwasserabgang oder starken Schmerzen sofort die Klinik anrufen.
    </div>
  </div>
  <div style="position:absolute;bottom:109px;left:20px;right:20px">
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:16px;margin-bottom:13px">
      <b style="color:var(--ac2)">Klinik anrufen</b><span style="color:var(--sub)">Akuter Notfall: 112 (DE)</span>
    </div>
    <div style="background:var(--ac);color:var(--onac);padding:20px 17px;border-radius:var(--radius);display:flex;align-items:center;justify-content:center;gap:15px;font-size:24px;font-weight:700">
      <span style="width:17px;height:17px;background:var(--onac)"></span>Wehe beenden
    </div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:17% 18% 23% 26% 16%;align-items:center;text-align:center;height:64px;padding-bottom:26px;background:var(--card);color:var(--sub);font-size:15px;border-top:var(--rule) solid var(--line)">
    <span>Heute</span><span>Woche</span><b style="background:var(--tint);color:var(--ink);padding:9px 0;border-radius:var(--radius);line-height:1.1">Essen<br>prüfen</b><b style="color:var(--ac)">Werkzeuge</b><span>Ich</span>
  </nav>
</div>
```

### 2-b Wehen-Timer — Die Abstandsspur: Zeit und Stoppfläche teilen sich einen Bedienbereich, während eine proportionale Zeitachse die Abstände anstelle einer Messwerttabelle zeigt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:49px 21px 0">
    <div style="color:var(--ac2);font-size:17px">‹ Werkzeuge</div>
    <div style="font:500 36px/1.2 var(--font-head);margin:17px 0">Wehen-Timer</div>
  </div>
  <div style="background:var(--card);display:grid;grid-template-columns:1fr 132px;padding:20px;gap:12px;align-items:stretch;border-block:var(--rule) solid var(--line)">
    <div>
      <div style="font-size:16px;color:var(--sub)">Laufende Wehe</div>
      <div style="font:700 60px/1.25 var(--font-num);font-variant-numeric:tabular-nums;letter-spacing:-2px">00:42</div>
      <div style="font-size:16px;color:var(--sub)">Beginn: 09:40 Uhr</div>
    </div>
    <div style="background:var(--ac);color:var(--onac);font-size:22px;font-weight:700;display:flex;flex-direction:column;justify-content:center;padding:0 16px;border-radius:var(--radius)">
      <div style="height:18px;width:18px;background:var(--onac);margin-bottom:10px"></div>Wehe<br>beenden
    </div>
  </div>
  <div style="padding:21px">
    <div style="font:500 26px var(--font-head)">Abstände der Starts</div>
    <div style="font-size:16px;color:var(--sub);margin-top:5px">Die letzten 19 Minuten</div>
    <div style="margin:22px 20px 0">
      <div style="display:grid;grid-template-columns:7fr 6fr 6fr;font-size:17px;text-align:center">
        <b>7 min</b><b>6 min</b><b>6 min</b>
      </div>
      <div style="height:19px;position:relative;margin:10px 0">
        <div style="position:absolute;left:0;right:0;top:8px;height:calc(2 * var(--rule));background:var(--line)"></div>
        <div style="position:absolute;left:0;top:0;height:19px;border-left:calc(3 * var(--rule)) solid var(--ac2)"></div>
        <div style="position:absolute;left:36.84%;top:0;height:19px;border-left:calc(3 * var(--rule)) solid var(--ac2)"></div>
        <div style="position:absolute;left:68.42%;top:0;height:19px;border-left:calc(3 * var(--rule)) solid var(--ac2)"></div>
        <div style="position:absolute;right:0;top:0;height:19px;border-right:calc(4 * var(--rule)) solid var(--ac)"></div>
      </div>
      <div style="position:relative;height:27px;font-size:15px;font-variant-numeric:tabular-nums">
        <span style="position:absolute;left:0;transform:translateX(-50%)">09:21</span>
        <span style="position:absolute;left:36.84%;transform:translateX(-50%)">09:28</span>
        <span style="position:absolute;left:68.42%;transform:translateX(-50%)">09:34</span>
        <b style="position:absolute;left:100%;transform:translateX(-50%);color:var(--ac)">09:40</b>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;font-size:17px;border-block:var(--rule) solid var(--hair);padding:14px 0;margin-top:10px">
      <span>Letzte Dauer: <b>58 s</b></span><span style="color:var(--ac2)">Verlauf öffnen →</span>
    </div>
    <div style="margin-top:20px;font-size:17px;line-height:1.35">
      <b>Faustregel 5–1–1</b><br>
      Alle 5 Minuten, jeweils etwa 1 Minute lang, über 1 Stunde. Keine Voraussetzung für einen Anruf.
    </div>
    <div style="margin-top:21px;padding-top:15px;border-top:calc(2 * var(--rule)) solid var(--warn);font-size:17px;line-height:1.3">
      <b style="color:var(--warn)">Bei Blutung, Fruchtwasserabgang oder starken Schmerzen sofort die Klinik anrufen.</b>
      <div style="margin-top:13px;display:flex;justify-content:space-between;align-items:center">
        <b style="color:var(--ac2);border:var(--rule) solid var(--ac2);padding:10px;border-radius:var(--radius)">Klinik anrufen</b>
        <span style="color:var(--sub);font-size:15px">Notfall: 112 (DE)</span>
      </div>
    </div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:17% 18% 23% 26% 16%;align-items:center;text-align:center;height:64px;padding-bottom:26px;background:var(--card);color:var(--sub);font-size:15px;border-top:var(--rule) solid var(--line)">
    <span>Heute</span><span>Woche</span><b style="background:var(--tint);color:var(--ink);padding:9px 0;border-radius:var(--radius);line-height:1.1">Essen<br>prüfen</b><b style="color:var(--ac)">Werkzeuge</b><span>Ich</span>
  </nav>
</div>
```

### 3-a Woche — Das Wochenkapitel: Eine redaktionelle Doppelseiten-Logik mit großem Thema, seitlicher Wochenzahl und vier offenen Abschnitten ersetzt Wochenkarussell, Babybild und Karten.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 21px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:17px;color:var(--ac2);height:44px">
      <span>‹ Woche 23</span><b style="color:var(--ink)">4–42 wählen</b><span>Woche 25 ›</span>
    </div>
    <div style="display:flex;align-items:center;gap:19px;border-block:var(--rule) solid var(--line);margin-top:9px;padding:14px 0">
      <div style="font:700 72px/1 var(--font-num);letter-spacing:-3px;color:var(--ac)">24</div>
      <div>
        <div style="font:500 27px var(--font-head)">Ihre Woche</div>
        <div style="font-size:17px;margin-top:5px">10.–16. Dezember</div>
        <div style="font-size:15px;color:var(--sub)">23+0 bis 23+6 · heute 23+4</div>
      </div>
    </div>
    <div style="font:500 39px/1.05 var(--font-head);margin:22px 0 9px">Was Ihr Baby<br>jetzt hören kann</div>
    <div style="font-size:18px;line-height:1.35">Geräusche von außen kommen gedämpft an. Auch Ihre Stimme ist Teil dieser vertrauten Klangwelt.</div>
    <div style="display:flex;align-items:center;gap:13px;margin:14px 0 19px">
      <svg viewBox="0 0 132 35" width="132" height="35">
        <path d="M2 18 H12 L17 11 L23 25 L29 4 L36 30 L42 13 L48 22 L54 18 H65 L71 13 L78 24 L84 8 L91 27 L98 14 L104 21 L110 18 H130" style="fill:none;stroke:var(--ac2);stroke-width:calc(2 * var(--rule))"/>
      </svg>
      <span style="font-size:16px;color:var(--sub)">Baby · ca. 30 cm, 600 g</span>
    </div>
    <div style="border-top:var(--rule) solid var(--hair);padding:16px 0">
      <div style="font:500 25px var(--font-head)">Ihr Körper</div>
      <div style="font-size:17px;line-height:1.35;margin-top:5px">Der wachsende Bauch kann den Rücken belasten. Wechseln Sie beim Sitzen öfter die Position.</div>
    </div>
    <div style="display:grid;grid-template-columns:78px 1fr;gap:10px;border-top:var(--rule) solid var(--hair);padding:15px 0">
      <b style="color:var(--ac2);font-size:17px">Zu tun</b>
      <div style="font-size:17px;line-height:1.3">Fragen für die nächste Vorsorge notieren.<div style="margin-top:7px;color:var(--ac2)">Notiz anlegen →</div></div>
    </div>
    <div style="padding:14px 13px;border-left:calc(3 * var(--rule)) solid var(--ac);background:var(--card);font-size:17px;line-height:1.3">
      <b style="color:var(--ac)">Nächster Meilenstein · 17. Dez.</b><br>Bei 24+0 sind 24 Wochen vollendet.
    </div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:17% 18% 23% 26% 16%;align-items:center;text-align:center;height:64px;padding-bottom:26px;background:var(--card);color:var(--sub);font-size:15px;border-top:var(--rule) solid var(--line)">
    <span>Heute</span><b style="color:var(--ac)">Woche</b><b style="background:var(--tint);color:var(--ink);padding:9px 0;border-radius:var(--radius);line-height:1.1">Essen<br>prüfen</b><span>Werkzeuge</span><span>Ich</span>
  </nav>
</div>
```

### 3-b Woche — Das Leseregister: Ein vertikales Kapitelregister mit schmaler Randspalte, typografischen Kapitelnummern und unten liegender Blätterleiste ersetzt die horizontale Wochenreihe und das dominante Bild.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 21px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:16px;color:var(--sub)">
      <span>10.–16. Dezember</span><span style="color:var(--ac2)">Alle Wochen 4–42 ↓</span>
    </div>
    <div style="font:500 47px/1.15 var(--font-head);margin:19px 0 4px">24. Woche</div>
    <div style="font-size:18px">23+0 bis 23+6 <span style="color:var(--ac)"> · Heute: 23+4</span></div>
    <div style="display:flex;gap:5px;margin:17px 0 24px;height:8px">
      <div style="flex:1;background:var(--ac2)"></div><div style="flex:1;background:var(--ac2)"></div><div style="flex:1;background:var(--ac2)"></div><div style="flex:1;background:var(--ac2)"></div><div style="flex:1;background:var(--ac)"></div><div style="flex:1;background:var(--hair)"></div><div style="flex:1;background:var(--hair)"></div>
    </div>
    <div style="display:grid;grid-template-columns:49px 1fr;gap:12px;border-top:var(--rule) solid var(--line);padding:16px 0">
      <span style="font:500 26px var(--font-head);color:var(--ac2)">01</span>
      <div>
        <div style="font:500 26px var(--font-head)">Ihr Baby</div>
        <div style="font-size:17px;line-height:1.35;margin-top:6px">Es hört gedämpfte Geräusche. Seine Bewegungen können Sie zunehmend deutlicher spüren.</div>
        <div style="font-weight:600;font-size:17px;margin-top:8px;color:var(--sub)">Etwa 30 cm lang · 600 g</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:49px 1fr;gap:12px;border-top:var(--rule) solid var(--hair);padding:15px 0">
      <span style="font:500 26px var(--font-head);color:var(--ac2)">02</span>
      <div>
        <div style="font:500 26px var(--font-head)">Ihr Körper</div>
        <div style="font-size:17px;line-height:1.35;margin-top:6px">Längeres Sitzen kann anstrengend werden. Kleine Pausen können guttun.</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:49px 1fr;gap:12px;border-top:var(--rule) solid var(--hair);padding:15px 0">
      <span style="font:500 26px var(--font-head);color:var(--ac2)">03</span>
      <div>
        <div style="font:500 26px var(--font-head)">Für die Vorsorge</div>
        <div style="font-size:17px;line-height:1.35;margin-top:6px">Welche Fragen möchten Sie am Donnerstag stellen?</div>
        <div style="color:var(--ac2);font-size:17px;margin-top:6px">Fragen festhalten →</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:49px 1fr;gap:12px;border-top:var(--rule) solid var(--hair);padding:15px 0">
      <span style="font:500 26px var(--font-head);color:var(--ac)">04</span>
      <div>
        <div style="font:500 25px var(--font-head)">Meilenstein</div>
        <div style="font-size:17px;line-height:1.3;margin-top:6px">Am 17. Dezember sind 24 Wochen vollendet.</div>
      </div>
    </div>
  </div>
  <div style="position:absolute;bottom:108px;left:21px;right:21px;border-top:var(--rule) solid var(--line);padding-top:15px;display:flex;justify-content:space-between;font-size:17px;color:var(--ac2)">
    <span>‹ Woche 23</span><b style="color:var(--ac)">Aktuell</b><span>Woche 25 ›</span>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:17% 18% 23% 26% 16%;align-items:center;text-align:center;height:64px;padding-bottom:26px;background:var(--card);color:var(--sub);font-size:15px;border-top:var(--rule) solid var(--line)">
    <span>Heute</span><b style="color:var(--ac)">Woche</b><b style="background:var(--tint);color:var(--ink);padding:9px 0;border-radius:var(--radius);line-height:1.1">Essen<br>prüfen</b><span>Werkzeuge</span><span>Ich</span>
  </nav>
</div>
```

### 4-a Werkzeuge — Das Sachregister: Eine schmale thematische Randspalte, offene Werkzeugzeilen und direkte Plus-Kennzeichnungen ersetzen das Kachelraster und den separaten Premium-Katalog.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 19px 0">
    <div style="font:500 38px/1.15 var(--font-head)">Werkzeuge</div>
    <div style="font-size:16px;color:var(--sub);margin:7px 0 18px">Ohne Plus nutzbar, soweit nicht markiert.</div>
    <div style="display:grid;grid-template-columns:87px 1fr;border-top:var(--rule) solid var(--line);padding:7px 0">
      <div style="padding-top:12px;color:var(--ac);font-size:16px;font-weight:600">Messen</div>
      <div style="font-size:18px">
        <div style="display:flex;align-items:center;justify-content:space-between;height:44px;border-bottom:var(--rule) solid var(--hair)"><b>Tritte zählen</b><span style="color:var(--ac2)">→</span></div>
        <div style="display:flex;align-items:center;justify-content:space-between;height:44px;border-bottom:var(--rule) solid var(--hair)"><b>Wehen-Timer</b><span style="color:var(--ac2)">→</span></div>
        <div style="display:flex;align-items:center;height:44px;border-bottom:var(--rule) solid var(--hair)">Gewicht &amp; Blutdruck</div>
        <div style="display:flex;align-items:center;height:44px">Beschwerden</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:87px 1fr;border-top:var(--rule) solid var(--line);padding:7px 0">
      <div style="padding-top:12px;color:var(--ac);font-size:16px;font-weight:600">Planen</div>
      <div style="font-size:18px">
        <div style="display:flex;align-items:center;height:44px;border-bottom:var(--rule) solid var(--hair)">Termine &amp; Erinnerungen</div>
        <div style="display:flex;align-items:center;height:44px;border-bottom:var(--rule) solid var(--hair)">Kliniktasche</div>
        <div style="display:flex;align-items:center;justify-content:space-between;height:44px;border-bottom:var(--rule) solid var(--hair)">Geburtsplan <b style="font-size:15px;color:var(--ac2)">Plus</b></div>
        <div style="display:flex;align-items:center;justify-content:space-between;height:44px">Namen <b style="font-size:15px;color:var(--ac2)">Plus</b></div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:87px 1fr;border-top:var(--rule) solid var(--line);padding:7px 0">
      <div style="padding-top:12px;color:var(--ac);font-size:16px;font-weight:600">Essen</div>
      <div style="font-size:18px">
        <div style="display:flex;align-items:center;height:44px;border-bottom:var(--rule) solid var(--hair)">Lebensmittel-Liste</div>
        <div style="display:flex;align-items:center;height:44px">Geprüftes Essen</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:87px 1fr;border-block:var(--rule) solid var(--line);padding:7px 0">
      <div style="padding-top:12px;color:var(--ac);font-size:16px;font-weight:600">Archiv</div>
      <div style="font-size:18px">
        <div style="display:flex;align-items:center;justify-content:space-between;height:44px;border-bottom:var(--rule) solid var(--hair)">Bauchfotos <b style="font-size:15px;color:var(--ac2)">Plus</b></div>
        <div style="display:flex;align-items:center;justify-content:space-between;height:44px">Bericht als PDF <b style="font-size:15px;color:var(--ac2)">Plus</b></div>
      </div>
    </div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:17% 18% 23% 26% 16%;align-items:center;text-align:center;height:64px;padding-bottom:26px;background:var(--card);color:var(--sub);font-size:15px;border-top:var(--rule) solid var(--line)">
    <span>Heute</span><span>Woche</span><b style="background:var(--tint);color:var(--ink);padding:9px 0;border-radius:var(--radius);line-height:1.1">Essen<br>prüfen</b><b style="color:var(--ac)">Werkzeuge</b><span>Ich</span>
  </nav>
</div>
```

### 4-b Werkzeuge — Der Schnellfinder: Ein zuletzt verwendetes Werkzeug, eine durchsuchbare alphabetische Liste und ein eigener Zugriffsstatus ersetzen die feste Kachelauswahl und die Schlosszeilen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <div style="font:500 36px var(--font-head)">Werkzeuge</div>
      <span style="font-size:15px;color:var(--sub)">A–Z</span>
    </div>
    <div style="margin:14px 0 0;padding:11px 0;border-bottom:calc(2 * var(--rule)) solid var(--ac2);font-size:18px;color:var(--sub)">Werkzeug suchen …</div>
  </div>
  <div style="background:var(--card);border-bottom:var(--rule) solid var(--line);padding:13px 20px;margin-top:14px;display:flex;align-items:center;justify-content:space-between">
    <div>
      <div style="font-size:15px;color:var(--sub)">Zuletzt verwendet</div>
      <div style="font:500 26px var(--font-head);margin-top:4px">Tritte zählen</div>
    </div>
    <div style="background:var(--ac);color:var(--onac);font-weight:700;padding:12px 16px;border-radius:var(--radius);font-size:17px">Öffnen →</div>
  </div>
  <div style="padding:8px 20px 0;font-size:18px">
    <div style="display:flex;justify-content:space-between;align-items:center;height:41px;border-bottom:var(--rule) solid var(--hair)">Bauchfotos <b style="color:var(--ac2);font-size:15px">Plus</b></div>
    <div style="display:flex;justify-content:space-between;align-items:center;height:41px;border-bottom:var(--rule) solid var(--hair)">Bericht als PDF <b style="color:var(--ac2);font-size:15px">Plus</b></div>
    <div style="display:flex;align-items:center;height:41px;border-bottom:var(--rule) solid var(--hair)">Beschwerden</div>
    <div style="display:flex;justify-content:space-between;align-items:center;height:41px;border-bottom:var(--rule) solid var(--hair)">Geburtsplan <b style="color:var(--ac2);font-size:15px">Plus</b></div>
    <div style="display:flex;align-items:center;height:41px;border-bottom:var(--rule) solid var(--hair)">Geprüftes Essen</div>
    <div style="display:flex;align-items:center;height:41px;border-bottom:var(--rule) solid var(--hair)">Gewicht &amp; Blutdruck</div>
    <div style="display:flex;align-items:center;height:41px;border-bottom:var(--rule) solid var(--hair)">Kliniktasche</div>
    <div style="display:flex;align-items:center;height:41px;border-bottom:var(--rule) solid var(--hair)">Lebensmittel-Liste</div>
    <div style="display:flex;justify-content:space-between;align-items:center;height:41px;border-bottom:var(--rule) solid var(--hair)">Namen <b style="color:var(--ac2);font-size:15px">Plus</b></div>
    <div style="display:flex;justify-content:space-between;align-items:center;height:41px;border-bottom:var(--rule) solid var(--hair)">Termine &amp; Erinnerungen <span style="color:var(--sub);font-size:15px">17. Dez.</span></div>
    <div style="display:flex;align-items:center;height:41px;border-bottom:var(--rule) solid var(--hair)">Tritte zählen</div>
    <div style="display:flex;align-items:center;height:41px;border-bottom:var(--rule) solid var(--hair)"><b>Wehen-Timer</b></div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:17% 18% 23% 26% 16%;align-items:center;text-align:center;height:64px;padding-bottom:26px;background:var(--card);color:var(--sub);font-size:15px;border-top:var(--rule) solid var(--line)">
    <span>Heute</span><span>Woche</span><b style="background:var(--tint);color:var(--ink);padding:9px 0;border-radius:var(--radius);line-height:1.1">Essen<br>prüfen</b><b style="color:var(--ac)">Werkzeuge</b><span>Ich</span>
  </nav>
</div>
```

### 5-a Ich — Das persönliche Datenblatt: Der errechnete Termin übernimmt die Hauptrolle, Einstellungen erscheinen als zweispaltiges Datenblatt und Plus folgt erst nach den persönlichen Angaben.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 21px 0">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <div style="font:500 35px var(--font-head)">Ich</div>
      <span style="font-size:16px;color:var(--sub)">Kein Konto erforderlich</span>
    </div>
    <div style="margin:21px 0 16px;border-left:calc(3 * var(--rule)) solid var(--ac);padding-left:14px">
      <div style="font-size:16px;color:var(--sub)">Errechneter Termin</div>
      <div style="font:500 36px/1.2 var(--font-head);margin:4px 0">8. April 2027</div>
      <span style="font-size:17px;color:var(--ac2)">Termin ändern →</span>
    </div>
    <div style="border-block:var(--rule) solid var(--line);font-size:17px">
      <div style="display:flex;justify-content:space-between;align-items:center;height:49px;border-bottom:var(--rule) solid var(--hair)">Ernährung <span style="color:var(--ac2)">Vegetarisch ›</span></div>
      <div style="display:flex;justify-content:space-between;align-items:center;height:49px;border-bottom:var(--rule) solid var(--hair)">Toxoplasmose-Schutz <span style="color:var(--ac2)">Unbekannt ›</span></div>
      <div style="display:flex;justify-content:space-between;align-items:center;height:49px;border-bottom:var(--rule) solid var(--hair)">Erinnerungen <span style="color:var(--ac2)">Täglich, 08:00 ›</span></div>
      <div style="display:flex;justify-content:space-between;align-items:center;height:49px">Sprache <span style="color:var(--ac2)">Deutsch ›</span></div>
    </div>
    <div style="font-size:16px;color:var(--sub);margin-top:13px;line-height:1.3">Ihre Angaben bleiben auf diesem iPhone.</div>
    <div style="margin:18px -21px 0;padding:15px 21px 17px;background:var(--card);border-block:var(--rule) solid var(--hair)">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <span style="font:500 27px var(--font-head);color:var(--ac)">Bauchgefühl Plus</span>
        <span style="color:var(--ac2);font-size:16px">Ansehen →</span>
      </div>
      <div style="font-size:17px;line-height:1.3;margin:8px 0">Geburtsplan, Namen, Bauchfotos und PDF-Berichte.</div>
      <div style="font-size:17px;font-weight:700;line-height:1.4">7 Tage gratis, danach wahlweise<br>29,99 €/Jahr oder 5,99 €/Monat.</div>
      <div style="font-size:15px;line-height:1.3;color:var(--sub);margin-top:9px">Woche, Tritte, Wehen, Werte und Termine bleiben kostenlos.</div>
    </div>
    <div style="margin-top:19px;color:var(--warn);font-size:17px">Schwangerschaft beenden …</div>
    <div style="font-size:15px;color:var(--sub);margin-top:5px">Im nächsten Schritt wählen Sie das weitere Vorgehen.</div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:17% 18% 23% 26% 16%;align-items:center;text-align:center;height:64px;padding-bottom:26px;background:var(--card);color:var(--sub);font-size:15px;border-top:var(--rule) solid var(--line)">
    <span>Heute</span><span>Woche</span><b style="background:var(--tint);color:var(--ink);padding:9px 0;border-radius:var(--radius);line-height:1.1">Essen<br>prüfen</b><span>Werkzeuge</span><b style="color:var(--ac)">Ich</b>
  </nav>
</div>
```

### 5-b Ich — Die Privatsphäre zuerst: Eine groß gesetzte lokale Speicherzusage, aufgabenbezogene Einstellungsabschnitte und ein sachlicher Tarifvergleich ersetzen Kontoheader, Premiumbanner und Iconlisten.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 21px 0">
    <div style="font-size:16px;color:var(--ac);letter-spacing:1px;font-weight:700">ICH · MEINE DATEN</div>
    <div style="font:500 36px/1.08 var(--font-head);margin:16px 0 8px">Nur auf diesem<br>iPhone.</div>
    <div style="font-size:17px;color:var(--sub)">Kein Konto. Keine Anmeldung.</div>
    <div style="margin-top:20px;border-top:var(--rule) solid var(--line);padding-top:13px">
      <div style="font-size:16px;color:var(--sub)">Meine Schwangerschaft</div>
      <div style="font-size:19px;font-weight:600;margin-top:9px">Errechneter Termin: 8. April 2027</div>
      <div style="font-size:17px;margin-top:13px">Ernährung: vegetarisch</div>
      <div style="font-size:17px;margin-top:8px">Toxoplasmose-Schutz: unbekannt</div>
      <div style="font-size:17px;color:var(--ac2);margin-top:12px">Angaben bearbeiten →</div>
    </div>
    <div style="margin-top:17px;border-block:var(--rule) solid var(--line);padding:13px 0">
      <div style="font-size:16px;color:var(--sub)">App anpassen</div>
      <div style="display:flex;justify-content:space-between;font-size:17px;padding:13px 0">Erinnerungen <span style="color:var(--ac2)">08:00 Uhr ›</span></div>
      <div style="display:flex;justify-content:space-between;font-size:17px;padding:6px 0">Sprache <span style="color:var(--ac2)">Deutsch ›</span></div>
    </div>
    <div style="margin-top:20px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <span style="font:500 27px var(--font-head)">Plus entdecken</span><span style="color:var(--ac2);font-size:16px">Details →</span>
      </div>
      <div style="font-size:16px;color:var(--sub);line-height:1.3;margin-top:6px">Geburtsplan, Namen, Bauchfotos und PDF.</div>
      <div style="display:flex;justify-content:space-between;align-items:center;margin-top:12px;padding:12px 0;border-block:var(--rule) solid var(--hair);font-size:17px">
        <b>29,99 €/Jahr</b><span style="color:var(--sub)">oder</span><b>5,99 €/Monat</b>
      </div>
      <div style="font-size:16px;line-height:1.3;margin-top:9px"><b style="color:var(--ac)">7 Tage gratis, danach gewählter Tarif.</b><br>Woche, Tritte, Wehen, Werte und Termine bleiben gratis.</div>
    </div>
    <div style="margin-top:20px;padding-top:14px;border-top:var(--rule) solid var(--line);font-size:17px;color:var(--warn)">Schwangerschaft beenden …</div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:17% 18% 23% 26% 16%;align-items:center;text-align:center;height:64px;padding-bottom:26px;background:var(--card);color:var(--sub);font-size:15px;border-top:var(--rule) solid var(--line)">
    <span>Heute</span><span>Woche</span><b style="background:var(--tint);color:var(--ink);padding:9px 0;border-radius:var(--radius);line-height:1.1">Essen<br>prüfen</b><span>Werkzeuge</span><b style="color:var(--ac)">Ich</b>
  </nav>
</div>
```

### 6-a Essen prüfen — Das Prüfprotokoll: Ein handlungsorientiertes Gesamturteil, nach Vorsicht geordnete Zutaten und direkt zugeordnete Begründungen ersetzen Suche, Kategorien und Artikelvorschauen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 21px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:16px">
      <span style="color:var(--ac2)">‹ Neues Foto</span><span style="color:var(--sub)">Prüfergebnis · 3 Zutaten</span>
    </div>
    <div style="font:500 35px/1.08 var(--font-head);color:var(--warn);margin:20px 0 8px">Erst den Lachs<br>klären.</div>
    <div style="font-size:17px;line-height:1.3">Die Zubereitung ist auf dem Foto nicht sicher erkennbar.</div>
    <div style="margin:13px 0 17px;padding:10px 12px;background:var(--card);border-left:calc(3 * var(--rule)) solid var(--warn);font-size:16px;line-height:1.3">
      Schätzung aus dem Foto, kann sich irren.
    </div>
    <div style="border-top:var(--rule) solid var(--line);padding:13px 0">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:20px">Räucherlachs?</b><b style="font-size:17px;color:var(--warn)">Lieber nicht</b>
      </div>
      <div style="font-size:17px;line-height:1.3;margin:6px 0">Falls kalt geräuchert und nicht durcherhitzt: Listerienrisiko.</div>
      <div style="display:flex;justify-content:space-between;font-size:15px;color:var(--sub)">
        <span>Fotoerkennung: gering</span><span style="color:var(--ac2)">Quelle [1] · Ändern</span>
      </div>
    </div>
    <div style="border-top:var(--rule) solid var(--hair);padding:13px 0">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:20px">Gurke</b><b style="font-size:17px;color:var(--ac)">Mit Vorsicht</b>
      </div>
      <div style="font-size:17px;line-height:1.3;margin:6px 0">Vor dem Essen gründlich waschen. Das ist im Foto nicht prüfbar.</div>
      <div style="display:flex;justify-content:space-between;font-size:15px;color:var(--sub)">
        <span>Fotoerkennung: hoch</span><span style="color:var(--ac2)">Quelle [1] · Ändern</span>
      </div>
    </div>
    <div style="border-block:var(--rule) solid var(--hair);padding:13px 0">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:20px">Brot</b><b style="font-size:17px;color:var(--ok)">Passt</b>
      </div>
      <div style="font-size:17px;line-height:1.3;margin:6px 0">Durchgebackenes Brot ist grundsätzlich geeignet.</div>
      <div style="display:flex;justify-content:space-between;font-size:15px;color:var(--sub)">
        <span>Fotoerkennung: hoch</span><span style="color:var(--ac2)">Quelle [2] · Ändern</span>
      </div>
    </div>
    <div style="font-size:18px;color:var(--ac2);font-weight:600;padding:15px 0">+ Zutat ergänzen</div>
    <div style="font-size:14px;line-height:1.35;color:var(--sub)">
      [1] NHS · Foods to avoid in pregnancy<br>
      [2] NHS · Have a healthy diet in pregnancy
    </div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:17% 18% 23% 26% 16%;align-items:center;text-align:center;height:64px;padding-bottom:26px;background:var(--card);color:var(--sub);font-size:15px;border-top:var(--rule) solid var(--line)">
    <span>Heute</span><span>Woche</span><b style="background:var(--ac);color:var(--onac);padding:9px 0;border-radius:var(--radius);line-height:1.1">Essen<br>prüfen</b><span>Werkzeuge</span><span>Ich</span>
  </nav>
</div>
```

### 6-b Essen prüfen — Die Rückfrage: Eine entscheidungsrelevante Rückfrage mit drei Antwortwegen steht vor einer kompakten Zutatenprüfung, statt ein Foto vorschnell als eindeutiges Ergebnis zu behandeln.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 20px 0">
    <div style="display:flex;justify-content:space-between;font-size:16px">
      <span style="color:var(--ac2)">‹ Foto ersetzen</span><span style="color:var(--sub)">Essen prüfen</span>
    </div>
    <div style="font:500 32px/1.12 var(--font-head);margin:18px 0 8px">Wie wurde der Lachs zubereitet?</div>
    <div style="font-size:17px;line-height:1.3">Das lässt sich aus dem Bild nicht sicher ableiten.</div>
    <div style="background:var(--card);margin:15px -20px 0;padding:0 20px;border-block:var(--rule) solid var(--line);font-size:17px">
      <div style="display:flex;justify-content:space-between;align-items:center;min-height:46px;border-bottom:var(--rule) solid var(--hair)">Vollständig durcherhitzt <span style="color:var(--ac2)">→</span></div>
      <div style="display:flex;justify-content:space-between;align-items:center;min-height:46px;border-bottom:var(--rule) solid var(--hair)">Kalt geräuchert, nicht erhitzt <span style="color:var(--ac2)">→</span></div>
      <div style="display:flex;justify-content:space-between;align-items:center;min-height:46px;color:var(--ac)">Weiß ich nicht <span>→</span></div>
    </div>
    <div style="font-size:16px;line-height:1.3;margin-top:13px;color:var(--warn)">Schätzung aus dem Foto, kann sich irren.</div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin:17px 0 9px">
      <span style="font:500 25px var(--font-head)">Vorläufige Prüfung</span><span style="color:var(--ac2);font-size:16px">Bearbeiten</span>
    </div>
    <div style="display:grid;grid-template-columns:101px 1fr;gap:12px;border-top:var(--rule) solid var(--line);padding:11px 0">
      <div style="font-size:17px"><b>Lachs?</b><div style="font-size:14px;color:var(--sub);margin-top:4px">Erkennung:<br>gering</div></div>
      <div style="font-size:16px;line-height:1.3"><b style="color:var(--warn)">Lieber nicht, bis geklärt.</b><br>Kalt geräuchert besteht ein Listerienrisiko. <span style="color:var(--ac2)">[1]</span></div>
    </div>
    <div style="display:grid;grid-template-columns:101px 1fr;gap:12px;border-top:var(--rule) solid var(--hair);padding:11px 0">
      <div style="font-size:17px"><b>Gurke</b><div style="font-size:14px;color:var(--sub);margin-top:4px">Erkennung:<br>hoch</div></div>
      <div style="font-size:16px;line-height:1.3"><b style="color:var(--ac)">Mit Vorsicht</b><br>Gründlich waschen, um anhaftenden Schmutz zu entfernen. <span style="color:var(--ac2)">[1]</span></div>
    </div>
    <div style="display:grid;grid-template-columns:101px 1fr;gap:12px;border-block:var(--rule) solid var(--hair);padding:11px 0">
      <div style="font-size:17px"><b>Brot</b><div style="font-size:14px;color:var(--sub);margin-top:4px">Erkennung:<br>hoch</div></div>
      <div style="font-size:16px;line-height:1.3"><b style="color:var(--ok)">Passt</b><br>Durchgebackenes Brot ist grundsätzlich geeignet. <span style="color:var(--ac2)">[2]</span></div>
    </div>
    <div style="font-size:17px;color:var(--ac2);font-weight:600;margin:12px 0">+ Zutat ergänzen</div>
    <div style="font-size:14px;color:var(--sub);line-height:1.3">[1] NHS · Foods to avoid in pregnancy<br>[2] NHS · Have a healthy diet in pregnancy</div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:17% 18% 23% 26% 16%;align-items:center;text-align:center;height:64px;padding-bottom:26px;background:var(--card);color:var(--sub);font-size:15px;border-top:var(--rule) solid var(--line)">
    <span>Heute</span><span>Woche</span><b style="background:var(--ac);color:var(--onac);padding:9px 0;border-radius:var(--radius);line-height:1.1">Essen<br>prüfen</b><span>Werkzeuge</span><span>Ich</span>
  </nav>
</div>
```

**Abgleich mit der bindenden Aufbau-Regel.** Die folgende Einstufung ist meine konservative gestalterische Einschätzung anhand der gelieferten Vergleichsbilder, keine rechtliche Ähnlichkeitsprüfung. Ein Strich bedeutet, dass ich diesen Punkt nicht als eigenständigen Unterschied anrechne.

| Variante | Hauptelement | Anordnung | Diagrammart | Hauptknöpfe | Gruppierung | Aufteilung | Summe |
|---|---|---|---|---|---|---|---:|
| 1-a | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6 |
| 1-b | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6 |
| 2-a | — | ✓ | ✓ | ✓ | ✓ | ✓ | 5 |
| 2-b | — | ✓ | ✓ | ✓ | ✓ | ✓ | 5 |
| 3-a | ✓ | ✓ | — | ✓ | ✓ | ✓ | 5 |
| 3-b | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6 |
| 4-a | ✓ | ✓ | — | ✓ | ✓ | ✓ | 5 |
| 4-b | ✓ | ✓ | — | ✓ | ✓ | ✓ | 5 |
| 5-a | ✓ | ✓ | — | ✓ | ✓ | ✓ | 5 |
| 5-b | ✓ | ✓ | — | ✓ | ✓ | ✓ | 5 |
| 6-a | ✓ | ✓ | — | ✓ | ✓ | ✓ | 5 |
| 6-b | ✓ | ✓ | — | ✓ | ✓ | ✓ | 5 |

Beim Timer rechne ich die laufende Zeit ausdrücklich **nicht** als anderes Hauptelement an. Das ist seine unvermeidliche Kernfunktion. Bei m-6 ist der Vergleich wegen des unterschiedlichen Bildschirmzwecks nur eingeschränkt aussagekräftig.

## 3. Empfehlung je Bildschirm

### Bewertungsgrundlage A–F

**Im Auftrag fehlen die Definitionen von A–F.** Vorgegeben sind ausschließlich die Gewichte. Ich erfinde deshalb keine angeblich vereinbarte Bewertungsmethodik, sondern verwende folgende ausdrücklich vorläufige Zuordnung.

| Kriterium | Gewicht | Meine Arbeitsdefinition |
|---|---:|---|
| A | 25 % | Aufgabenlösung, Verständlichkeit und Handlungssicherheit |
| B | 20 % | Lesbarkeit, Nachtgebrauch, Bedienbarkeit bei Müdigkeit |
| C | 15 % | Eigenständigkeit gegenüber dem Marktführer und Markenwirkung |
| D | 10 % | Visuelle Qualität, Hierarchie und gestalterische Präzision |
| E | 20 % | Produktnutzen, Wiederkehr, Vertrauen und vertretbare Monetarisierung |
| F | 10 % | Umsetzbarkeit, Barrierearmut und Internationalisierung |

Bewertung von 1 bis 5. Die Gesamtwerte sind gewichtete **Experteneinschätzungen**, keine Messergebnisse. Eine 5 bedeutet hier „sehr überzeugende Entwurfsrichtung“, nicht Produktionsreife.

### Gesamtwertung

| Bildschirm | Variante | A | B | C | D | E | F | Gewichtet / 5 |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Heute | **1-a** | 5 | 5 | 5 | 5 | 5 | 4 | **4,90** |
| | 1-b | 4 | 4 | 5 | 4 | 4 | 3 | 4,05 |
| Wehen-Timer | **2-a** | 5 | 5 | 4 | 5 | 5 | 4 | **4,75** |
| | 2-b | 4 | 4 | 5 | 4 | 4 | 3 | 4,05 |
| Woche | **3-a** | 5 | 4 | 5 | 5 | 5 | 4 | **4,70** |
| | 3-b | 4 | 4 | 4 | 4 | 4 | 4 | 4,00 |
| Werkzeuge | **4-a** | 5 | 5 | 5 | 4 | 5 | 3 | **4,70** |
| | 4-b | 4 | 3 | 4 | 4 | 4 | 4 | 3,80 |
| Ich | **5-a** | 5 | 5 | 4 | 4 | 5 | 4 | **4,65** |
| | 5-b | 4 | 4 | 5 | 5 | 4 | 4 | 4,25 |
| Essen prüfen | 6-a | 4 | 4 | 4 | 5 | 4 | 4 | 4,10 |
| | **6-b** | 5 | 4 | 5 | 4 | 5 | 3 | **4,50** |

### 1. Heute — Empfehlung 1-a

| Kriterium | Begründung |
|---|---|
| A | Schwangerschaftsstand, Restzeit und nächster Termin sind ohne Suche erfassbar. Alle drei Schnellwege sind gleichberechtigt. |
| B | Große Wochenzahl, klare Zeilen, wenig konkurrierende Flächen. 1-b verlangt mehr horizontale Blickwechsel. |
| C | Datumsfahne und Erntemaß bilden gemeinsam eine wiedererkennbare Signatur ohne Babybild. |
| D | Die Spannung zwischen großer Gebrauchszahl, feiner Zeichnung und Serifentermin wirkt gestaltet statt zusammengestellt. |
| E | Die Startseite löst tägliche Aufgaben. Das ist ein plausiblerer Wiederkehrgrund als ein weiterer wechselnder Artikel. |
| F | Vertikale Schnellwege sind robuster bei längeren Übersetzungen als die nebeneinanderstehenden Aktionen aus 1-b. |

**Strenges Urteil:** 1-b ist ordentlich, aber die Hervorhebung von „Tritte zählen“ ist inhaltlich nicht für jede Schwangerschaftswoche sinnvoll. Ein Schwangerschaftsbegleiter ab positivem Test darf nicht von Anfang an dieselben Werkzeuge gleich prominent anbieten.

Für die Umsetzung müssen Folsäure und Jod konfigurierbar sein. Die Oberfläche darf keine individuelle Supplementierung unterstellen. Ebenso ist die Koffeinanzeige eine dokumentierte Einnahmemenge, keine Aufforderung, bis zur Grenze aufzufüllen.

### 2. Wehen-Timer — Empfehlung 2-a

| Kriterium | Begründung |
|---|---|
| A | Die breite Stoppfläche ist kaum mit einer anderen Aktion zu verwechseln. Die Notfallinformation bleibt sichtbar. |
| B | Die laufende Dauer ist auch mit kurzem Blick erkennbar. Der Daumen muss nicht zum oberen Bildschirmrand. |
| C | Balkendiagramm und untere Bedienfläche lösen sich klar vom kreisförmigen Marktführer-Timer. |
| D | Die Balken kodieren tatsächlich eine Messgröße; sie sind keine dekorative Oberfläche. |
| E | Ein verlässlicher kostenloser Timer schafft Vertrauen. In diesem Moment ist ein Plus-Hinweis geschäftlich und menschlich fehlplatziert. |
| F | Eine breite Stoppfläche lässt sich leichter für lange Beschriftungen, VoiceOver und große Schriftgrößen adaptieren. |

**Strenges Urteil:** 2-b ist der interessantere Diagrammentwurf, aber nicht das bessere Akutwerkzeug. Die Zeitachse fordert mehr Aufmerksamkeit, und die Stoppfläche liegt zu hoch.

Die Faustregel 5–1–1 ist laut Auftrag gewünscht, darf aber **niemals als Freigabekriterium oder Warteanweisung** funktionieren. Schwangerschaftswoche, individuelle Anweisungen und Warnzeichen können andere Entscheidungen erfordern. Die endgültigen medizinischen Texte gehören in eine fachliche Prüfung.

### 3. Woche — Empfehlung 3-a

| Kriterium | Begründung |
|---|---|
| A | Das Kapitel beantwortet eine konkrete inhaltliche Frage und verbindet sie mit einem praktischen nächsten Schritt. |
| B | Eine klare Hauptgeschichte ist für müde Leserinnen leichter als vier formal gleichwertige Registerabschnitte. |
| C | Das typografische Wochenkapitel kann ein eigenes redaktionelles Erkennungszeichen werden. |
| D | Der Wechsel zwischen Titel, Zahl, Fließtext und schmaler Aufgabenzeile erzeugt einen bewussten Leserhythmus. |
| E | Wöchentliche Themen bieten einen nachvollziehbaren Rückkehranlass, ohne Belohnungsmechanik oder künstlichen Zeitdruck. |
| F | Inhalte können modular aufgebaut und bei längeren Übersetzungen vertikal verlängert werden. |

**Strenges Urteil:** 3-b ist systematischer, aber zu austauschbar. 3-a gewinnt nur, wenn die Redaktion wirklich unterschiedliche Wochenkapitel produziert. Dieselbe Überschrift mit ausgetauschtem Lebensmittel wäre keine redaktionelle Leistung.

Die Schallkurve in 3-a ist eine Illustration, kein gemessenes Signal. In der Produktion darf sie nicht als medizinischer Messwert erscheinen.

### 4. Werkzeuge — Empfehlung 4-a

| Kriterium | Begründung |
|---|---|
| A | „Messen“, „Planen“, „Essen“ und „Archiv“ bilden verständliche Handlungskategorien. |
| B | Stabile Positionen und mindestens 44 px hohe Entwurfszeilen vereinfachen die wiederholte Benutzung. |
| C | Das seitliche Sachregister unterscheidet sich deutlich von Kachel- und Iconkatalogen. |
| D | Unterschiedlich lange Gruppen erzeugen einen sinnvollen asymmetrischen Seitenaufbau. |
| E | Plus wird am tatsächlichen Bedarf sichtbar. Kostenlose Kernfunktionen stehen vor kostenpflichtigen Extras. |
| F | Die schmale Randspalte ist der Schwachpunkt: Bei großer Schrift muss die Gruppenbezeichnung nach oben wechseln. |

**Strenges Urteil:** Die alphabetische Sortierung von 4-b ist bequem für das Entwicklungsteam, aber nicht zwangsläufig für die Nutzerin. Wer unter Stress Wehen messen möchte, sollte nicht bis zum Buchstaben W suchen müssen.

Bei ungefähr zwölf Werkzeugen würde ich zunächst keine Suche bauen. Erst wenn Beobachtungen aus Nutzertests ein Auffindbarkeitsproblem zeigen, rechtfertigt sie ihren Platz.

### 5. Ich — Empfehlung 5-a

| Kriterium | Begründung |
|---|---|
| A | Der errechnete Termin und sämtliche wichtigen Einstellungen sind direkt erkennbar. |
| B | Konkrete Einstellungswerte sind leichter zu überfliegen als die zusammengefassten Aussagen von 5-b. |
| C | Der Verzicht auf Avatar, Konto und Premiumbanner schafft Abstand zur Referenz. |
| D | Der deutlich gesetzte Termin gibt der ansonsten funktionalen Seite eine eigene Hierarchie. |
| E | Plus benennt Gegenleistung und Preis. Die kostenlose Basis wird nicht verschleiert. |
| F | Das Datenblatt ist mit nativen Einstellungszeilen vergleichsweise unkompliziert umzusetzen. |

**Strenges Urteil zu den Preisen:** 29,99 €/Jahr und 5,99 €/Monat ergeben rechnerisch eine Jahresersparnis von rund 58,3 % gegenüber zwölf Monatszahlungen. Bereits etwas mehr als fünf Monatszahlungen kosten so viel wie das Jahresabo.

Das ist für eine zeitlich begrenzte Lebensphase kein automatisch überzeugendes Angebot.

| Rechnung | Betrag |
|---|---:|
| 1 Monat | 5,99 € |
| 5 Monate | 29,95 € |
| 6 Monate | 35,94 € |
| 9 Monate | 53,91 € |
| 12 Monate | 71,88 € |
| Jahresabo | 29,99 € |

**Mein Einwand:** Ein automatisch verlängerndes Jahresabo für ein Produkt, dessen definierter Nutzen mit der Geburt endet, erzeugt einen offensichtlichen Vertrauenskonflikt. Ich würde zusätzlich einen nicht automatisch verlängernden Zugang für eine Schwangerschaft als Produkt- und Preistest erwägen. Ob dieser wirtschaftlich überlegen ist, weiß ich nicht.

Die beiden HTML-Entwürfe zeigen eine **Tarifinformation, keine vollständige Kaufansicht**. Für die Darstellung wurde angenommen, dass beide Tarife eine entsprechende Testphase bieten. Das ist vor Umsetzung anhand der tatsächlichen Store-Konfiguration und individuellen Berechtigung zu prüfen.

Aus dem Gedächtnis zu Apples Abo-Vorgaben: Preis, Laufzeit, Verlängerung und Bedingungen der Testphase müssen transparent kommuniziert werden; Wiederherstellung sowie Vertrags- und Datenschutzinformationen sind im Kaufkonzept zu berücksichtigen. Die aktuellen Regeln habe ich nicht live geprüft. Eine App-Store-Freigabe leite ich daraus ausdrücklich nicht ab.

Ein weiterer wesentlicher Punkt: **„Schwangerschaft beenden“ darf nicht lediglich „Baby geboren“ bedeuten.** Der Folgeablauf muss auch einen Schwangerschaftsverlust respektvoll berücksichtigen, Erinnerungen unmittelbar abschaltbar machen und Archivierung oder Löschung getrennt anbieten. Kein Verkaufsangebot in diesem Ablauf.

### 6. Essen prüfen — Empfehlung 6-b

| Kriterium | Begründung |
|---|---|
| A | Die Rückfrage adressiert genau die Information, die ein Foto häufig nicht liefern kann: die Zubereitung. |
| B | Eine verständliche Frage ist leichter zu verarbeiten als mehrere gleichzeitig zu interpretierende Sicherheitsbewertungen. |
| C | Ein interaktiver Prüfprozess bietet eine deutlich eigenständigere Produktidee als ein Lebensmittelmagazin. |
| D | Die Rückfrage und die nachgelagerte Zutatenprüfung haben klar verschiedene visuelle Rollen. |
| E | Ehrlich kommunizierte Unsicherheit ist für Vertrauen wertvoller als eine scheinbar perfekte Sofortantwort. |
| F | Bedingte Rückfragen, Zutatenkorrekturen und geprüfte Entscheidungsregeln erfordern wesentlich mehr Entwicklungs- und Redaktionsarbeit. |

**Hier widerspreche ich dem Soll am deutlichsten:** „Foto → Urteil“ ist als alleinige Produktlogik zu bequem und für diesen Anwendungsfall potenziell irreführend.

Eine Fotoerkennung kann beispielsweise einen Fisch erkennen, ohne zuverlässig festzustellen, ob er kalt geräuchert, ausreichend erhitzt oder unter geeigneten Bedingungen gelagert wurde.

Die Anwendung muss mindestens drei verschiedene Aussagen auseinanderhalten:

| Aussage | Beispiel | Bedeutung |
|---|---|---|
| Erkennungssicherheit | „Vermutlich Lachs“ | Wie sicher wurde die Zutat identifiziert? |
| Informationsvollständigkeit | „Zubereitung unbekannt“ | Welche entscheidenden Angaben fehlen noch? |
| Ernährungsempfehlung | „Lieber nicht, bis geklärt“ | Was folgt aus den bekannten Informationen nach geprüften Regeln? |

Ein hoher Erkennungswert ist **keine hohe Lebensmittelsicherheit**. Prozentangaben ohne nachgewiesene Kalibrierung würde ich überhaupt nicht anzeigen. Auch die qualitativen Erkennungsstufen der Entwürfe sind Beispielzustände, keine Behauptung über die Leistungsfähigkeit eines vorhandenen Modells.

Die NHS-Quellenbezeichnungen sind aus dem Gedächtnis gewählte Quellenbeispiele. Vor Veröffentlichung wären konkrete Fundstellen, Aktualität, lokale fachliche Empfehlungen und die Ableitung jeder einzelnen Regel zu prüfen. Für Deutschland würde ich vorrangig einschlägige deutsche Fachquellen redaktionell auswerten.

Und zuletzt: Das Versprechen **„Alles bleibt auf dem iPhone“** gilt auch für Tellerfotos, Speisekarten, Texterkennung und Zutatenanalyse. Eine externe Bilderkennungs-API wäre keine harmlose technische Abweichung, sondern ein Widerspruch zum zentralen Produktversprechen.

---

**Meine verbindliche Designempfehlung: 1-a · 2-a · 3-a · 4-a · 5-a · 6-b.**

Diese Kombination ergibt eine zusammenhängende App, ohne sechs gleichförmige Seiten zu erzeugen: Tagesblatt, Messinstrument, Wochenkapitel, Sachregister, Datenblatt und geführte Prüfung.

Die Entwürfe sind statische Designvorschläge, keine getesteten Produktionsoberflächen. Vor einer gestalterischen Freigabe würde ich insbesondere das tatsächliche Rendering auf 390 px, größere Systemschrift, lange Übersetzungen, VoiceOver, Kontraste, die Bedienung des Timers und die medizinischen Aussagen prüfen. Eine erfolgreiche Prüfung dieser Punkte behaupte ich hier nicht.
