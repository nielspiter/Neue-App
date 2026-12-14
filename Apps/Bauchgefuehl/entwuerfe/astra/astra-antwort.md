# Gegenlesen: frage-design-schwangerschaft-entwurf-1

Stand: 2026-12-14 19:23 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft-soll.md docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft/m-1.jpg docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft/m-2.jpg docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft/m-3.jpg docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft/m-4.jpg docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft/m-5.jpg docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft/m-6.jpg · geschätzte Kosten: 0.99 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil

**Name: Nachtmaß**

**Inspiration:** Ein nachts ablesbares Messinstrument trifft auf einen sorgfältig gesetzten, persönlichen Wochenalmanach.

**Schriftpaar:** DM Sans für Bedienung, Fließtext und tabellarische Zahlen; Source Serif 4 für redaktionelle Überschriften und persönliche Daten. Beide sind nach meinem Kenntnisstand aus dem Gedächtnis bei Google Fonts verfügbar. Keine der ausgeschlossenen Schriften.

**Gestalterische Entscheidung:** Durchgehend dunkles Marineblau, warmes Signalgelb für Handlungen, helles Blau für Orientierung. Keine simulierte Papieroberfläche. Große Zahlen dürfen allein stehen. Zusammengehörigkeit entsteht durch Abstände, Satz und Trennlinien – nicht durch Behälter um jeden Inhalt.

```css
:root {
  --bg: #101D2C;
  --card: #192C40;
  --ink: #F2F6FA;
  --sub: #B6C7D8;
  --line: #526C84;
  --hair: #31485F;
  --ac: #FFDA77;
  --onac: #142234;
  --ac2: #91D5FF;
  --warn: #FFAD96;
  --ok: #87DFC9;
  --tint: #223E57;
  --radius: 8px;
  --rule: 1px;
  --font: "DM Sans", system-ui, sans-serif;
  --font-head: "Source Serif 4", Georgia, serif;
  --font-num: "DM Sans", system-ui, sans-serif;
}
```

**Zwei wiederkehrende Markenzeichen auf Heute:**

- **Wochenkamm:** Sieben unterschiedlich gesetzte Striche für die sieben Tage einer Schwangerschaftswoche. Der gegenwärtige Tag überragt die anderen. Keine prozentuale Fortschrittsanzeige.
- **Küchenmaß:** Eine eigens gezeichnete Lebensmittelkontur über einer Maßskala, statt Babyillustration, Obstfoto oder Vergleichskachel. Die Skala beschreibt die ungefähre Länge, nicht die tatsächliche Bildschirmgröße.

**Einordnung der Verlässlichkeit:**

| Status | Geltungsbereich |
|---|---|
| Sicher | Die sechs gelieferten Vergleichsbilder, die Soll-Anforderungen, die vorgegebenen Preise und die Datumsrechnung der Beispiele. |
| Aus dem Gedächtnis | Schriftverfügbarkeit, medizinische Grundlagen, Lebensmittelhinweise und genannte Quellenorganisationen. Keine aktuelle Quellenprüfung. |
| Entwurfsentscheidung / Schätzung | Gestaltung, Inhaltsgewichtung, Beispielmesswerte, Erkennungssicherheit und spätere Bewertungen. Keine Nutzertests oder gemessenen Konversionswerte. |

Die HTML-Entwürfe verwenden den gemeinsamen Variablensatz. Die Schriften müssen in der Vorschauumgebung geladen sein. Der obere Freiraum ist für die native iPhone-Statusleiste vorgesehen. Die Inhaltsflächen können bei Überlänge vertikal scrollen; die untere Navigation bleibt stehen. Es handelt sich um statische Ansichten, nicht um funktionierende Bedienelemente.

**Wichtiger Widerspruch zum Soll:** Eine Fotoerkennung kann Rohmilch, Garzustand, Kühlkette oder gründliches Waschen nicht zuverlässig feststellen. Deshalb unterscheiden die Ergebnisentwürfe ausdrücklich zwischen erkannter Zutat und lebensmittelbezogener Empfehlung. Ebenso darf die Wehen-Faustregel keine Voraussetzung dafür sein, die Klinik zu kontaktieren.

## 2. Bildschirmentwürfe

### 1-a Heute – Tagesmaß: Statt Babybild im Mittelpunkt und drei gleichgewichteten Kennzahlen führt eine große Wochenzahl über ein gezeichnetes Längenmaß zum nächsten konkreten Termin.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:0 0 88px;padding:54px 22px 24px;overflow:auto;scrollbar-width:none;font-size:17px;line-height:1.35">
    <div style="display:flex;justify-content:space-between;color:var(--sub);font-size:16px">
      <span>Montag, 14. Dezember</span><b style="color:var(--ac2)">24. Woche</b>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin:9px 0 14px">
      <div style="font:700 78px/1.08 var(--font-num);letter-spacing:-4px;font-variant-numeric:tabular-nums">23<span style="color:var(--ac)">+</span>4</div>
      <div style="text-align:right">
        <svg width="124" height="39" viewBox="0 0 124 39" style="display:block;margin:0 0 6px auto">
          <path d="M5 12L1 34M24 12L20 34M43 12L39 34M62 12L58 34" stroke="var(--ac2)" style="stroke-width:calc(5 * var(--rule))"/>
          <path d="M82 2L76 37" stroke="var(--ac)" style="stroke-width:calc(7 * var(--rule))"/>
          <path d="M100 12L96 34M119 12L115 34" stroke="var(--line)" style="stroke-width:calc(5 * var(--rule))"/>
        </svg>
        <b style="font-size:17px">Noch 115 Tage</b>
      </div>
    </div>
    <div style="display:flex;align-items:center;gap:16px;padding:12px 0 17px;border-top:var(--rule) solid var(--hair)">
      <svg width="153" height="76" viewBox="0 0 153 76" style="flex-shrink:0">
        <path d="M8 31Q5 20 18 16Q74 7 137 21Q150 25 144 35Q140 43 127 40Q72 30 23 42Q10 44 8 31Z" fill="var(--tint)" stroke="var(--ac2)" style="stroke-width:calc(2 * var(--rule))"/>
        <path d="M17 25Q71 14 132 27M19 34Q75 22 134 34M28 21l3 4M50 31l3 3M84 19l3 4M112 32l3 3M5 55H148M5 47V62M29 51V59M53 51V59M77 47V62M101 51V59M125 51V59M148 47V62" fill="none" stroke="var(--ac2)" style="stroke-width:var(--rule)"/>
        <g fill="var(--sub)" style="font:12px var(--font-num)"><text x="2" y="75">0</text><text x="113" y="75">30 cm</text></g>
      </svg>
      <div><div style="color:var(--sub);font-size:15px">Ihr Baby, ungefähr</div><div style="font:600 21px/1.3 var(--font-head);margin:3px 0">Wie eine Salatgurke</div><b>30 cm · 600 g</b></div>
    </div>
    <div style="display:flex;align-items:center;gap:15px;background:var(--ac);color:var(--onac);padding:15px 16px;border-radius:var(--radius)">
      <div style="font-size:15px;text-align:center;line-height:1.1">Fr.<br><b style="font:700 34px var(--font-num)">18</b></div>
      <div style="flex:1;border-left:var(--rule) solid var(--onac);padding-left:15px"><b>Nächste Vorsorge</b><div style="margin-top:3px">10:30 · Praxis West</div></div>
      <b style="font-size:24px">→</b>
    </div>
    <div style="display:grid;grid-template-columns:1fr 1fr 1.1fr;margin:23px 0 26px;font-weight:600;color:var(--ac2);line-height:1.3">
      <div style="padding:4px 4px">Tritte<br>zählen</div>
      <div style="padding:4px 12px;border-left:var(--rule) solid var(--line)">Wehen<br>messen</div>
      <div style="padding:4px 0 4px 14px;border-left:var(--rule) solid var(--line)">Gewicht<br>eintragen</div>
    </div>
    <div style="font:600 28px var(--font-head);margin-bottom:7px">Für heute</div>
    <div style="display:flex;justify-content:space-between;align-items:center;height:49px;border-bottom:var(--rule) solid var(--hair)"><span>Folsäure</span><b style="color:var(--ok)">✓ Genommen</b></div>
    <div style="display:flex;justify-content:space-between;align-items:center;height:49px;border-bottom:var(--rule) solid var(--hair)"><span>Jod</span><span style="color:var(--ac)">□ Abhaken</span></div>
    <div style="display:flex;justify-content:space-between;margin:20px 0 10px"><b>Koffein</b><span style="font-variant-numeric:tabular-nums">80 von 200 mg</span></div>
    <div style="height:9px;background:var(--tint)"><div style="width:40%;height:100%;background:var(--ac2)"></div></div>
    <div style="color:var(--sub);font-size:15px;margin-top:8px">Heute noch höchstens 120 mg.</div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;box-sizing:border-box;height:88px;padding:6px 9px 32px;background:var(--card);border-top:var(--rule) solid var(--line);display:grid;grid-template-columns:64px 64px 100px 100px 44px;align-items:center;text-align:center;font:600 14px/44px var(--font);color:var(--sub)">
    <b style="color:var(--ac);border-bottom:calc(3 * var(--rule)) solid var(--ac)">Heute</b><span>Woche</span><span style="background:var(--tint);color:var(--ink);border-radius:var(--radius)">Essen prüfen</span><span>Werkzeuge</span><span>Ich</span>
  </nav>
</div>
```

### 1-b Heute – Tageszettel: Statt einer zentralen Schwangerschaftsdarstellung ordnet eine seitliche Tagesmarkierung die Woche ein, während Termine und tägliche Handlungen den größten Raum erhalten.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:0 0 88px;padding:53px 22px 24px;overflow:auto;scrollbar-width:none;font-size:17px;line-height:1.35">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <strong style="font:600 33px var(--font-head)">Heute</strong><span style="color:var(--sub)">Mo., 14. Dezember</span>
    </div>
    <div style="display:flex;align-items:center;gap:16px;margin:13px 0 19px">
      <svg width="38" height="91" viewBox="0 0 38 91">
        <path d="M3 5H23M3 18H23M3 31H23M3 44H23" stroke="var(--ac2)" style="stroke-width:calc(4 * var(--rule))"/>
        <path d="M3 57H37" stroke="var(--ac)" style="stroke-width:calc(7 * var(--rule))"/>
        <path d="M3 70H23M3 83H23" stroke="var(--line)" style="stroke-width:calc(4 * var(--rule))"/>
      </svg>
      <div style="font:700 63px/1 var(--font-num);letter-spacing:-3px">23<span style="color:var(--ac)">+</span>4</div>
      <div style="margin-left:auto"><b style="color:var(--ac2)">24. Woche</b><div style="margin-top:6px">115 Tage<br>bis zum Termin</div></div>
    </div>
    <div style="border-left:calc(4 * var(--rule)) solid var(--ac);padding:4px 0 4px 14px">
      <div style="font-size:15px;color:var(--ac);font-weight:700">FR., 18. DEZEMBER · 10:30</div>
      <div style="font:600 23px var(--font-head);margin-top:4px">Vorsorge in der Praxis West</div>
    </div>
    <div style="margin:23px -22px 0;padding:16px 22px 19px;background:var(--card)">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <b style="font-size:18px">Einnahme</b><span style="color:var(--ok)">✓ Folsäure</span><span style="color:var(--ac)">□ Jod</span>
      </div>
      <div style="display:flex;align-items:baseline;justify-content:space-between;border-top:var(--rule) solid var(--line);margin-top:16px;padding-top:12px">
        <b>Koffein</b><span><b style="font:700 28px var(--font-num)">80</b> / 200 mg</span><b style="color:var(--ac)">+ Eintrag</b>
      </div>
      <div style="display:flex;gap:4px;height:8px;margin-top:9px">
        <div style="flex:2;background:var(--ac2)"></div><div style="flex:3;background:var(--line)"></div>
      </div>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;gap:13px;margin:16px 0 13px">
      <div><div style="color:var(--sub);font-size:15px">Ihr Baby, ungefähr</div><b style="font-size:19px">30 cm · 600 g</b><div style="font-size:16px;margin-top:2px">Wie eine Salatgurke</div></div>
      <svg width="157" height="76" viewBox="0 0 157 76">
        <path d="M12 35Q6 19 24 16Q75 5 140 22Q153 25 147 37Q143 43 132 41Q72 30 25 44Q14 45 12 35Z" fill="var(--tint)" stroke="var(--ac2)" style="stroke-width:calc(2 * var(--rule))"/>
        <path d="M18 26Q67 13 136 28M23 35Q77 22 136 35M32 21l3 3M67 28l3 4M101 20l3 4M6 55H151M6 47V62M30 51V59M54 51V59M78 47V62M102 51V59M126 51V59M151 47V62" stroke="var(--ac2)" fill="none" style="stroke-width:var(--rule)"/>
        <g fill="var(--sub)" style="font:12px var(--font-num)"><text x="3" y="75">0</text><text x="115" y="75">30 cm</text></g>
      </svg>
    </div>
    <div style="font:600 23px var(--font-head);margin:15px 0 5px">Schnell eintragen</div>
    <div style="display:flex;align-items:center;justify-content:space-between;height:49px;border-top:var(--rule) solid var(--hair)"><b>Tritte zählen</b><span style="color:var(--ac2)">Starten →</span></div>
    <div style="display:flex;align-items:center;justify-content:space-between;height:49px;border-top:var(--rule) solid var(--hair)"><b>Wehen messen</b><span style="color:var(--ac2)">Öffnen →</span></div>
    <div style="display:flex;align-items:center;justify-content:space-between;height:49px;border-top:var(--rule) solid var(--hair)"><b>Gewicht eintragen</b><span style="color:var(--ac2)">+ kg</span></div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;box-sizing:border-box;height:88px;padding:6px 9px 32px;background:var(--card);border-top:var(--rule) solid var(--line);display:grid;grid-template-columns:64px 64px 100px 100px 44px;align-items:center;text-align:center;font:600 14px/44px var(--font);color:var(--sub)">
    <b style="color:var(--ac);border-bottom:calc(3 * var(--rule)) solid var(--ac)">Heute</b><span>Woche</span><span style="background:var(--tint);color:var(--ink);border-radius:var(--radius)">Essen prüfen</span><span>Werkzeuge</span><span>Ich</span>
  </nav>
</div>
```

### 2-a Wehen-Timer – Intervallmesser: Statt eines riesigen mittigen Stoppkreises und einer Zahlentabelle stehen linksbündige Echtzeitmessung, vergleichbare Intervallbalken und eine unten befestigte Stoppfläche im Vordergrund.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:0 0 194px;padding:51px 22px 20px;overflow:auto;scrollbar-width:none;font-size:17px;line-height:1.35">
    <div style="display:flex;justify-content:space-between;align-items:center;color:var(--ac2);min-height:35px"><b>‹ Werkzeuge</b><span>39+2</span></div>
    <div style="margin-top:13px;font:600 27px var(--font-head)">Wehe läuft</div>
    <div style="display:flex;justify-content:space-between;align-items:end;margin:3px 0 19px">
      <b style="font:700 76px/1.05 var(--font-num);letter-spacing:-3px;font-variant-numeric:tabular-nums">00:42</b>
      <div style="color:var(--sub);padding-bottom:6px;font-size:16px">Beginn<br><b style="color:var(--ink)">09:40:18</b></div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;border-top:var(--rule) solid var(--line);padding-top:17px">
      <b>Abstand von Start zu Start</b><span style="color:var(--sub);font-size:15px">Min : Sek</span>
    </div>
    <div style="display:grid;grid-template-columns:64px 1fr 54px;gap:13px 9px;align-items:center;font:600 17px var(--font-num);font-variant-numeric:tabular-nums;margin:18px 0 10px">
      <span style="color:var(--sub);font-size:15px">09:29</span>
      <div style="height:13px;background:var(--tint)"><div style="height:100%;width:100%;background:var(--ac2)"></div></div><span style="text-align:right">6:10</span>
      <span style="color:var(--sub);font-size:15px">09:35</span>
      <div style="height:13px;background:var(--tint)"><div style="height:100%;width:91.9%;background:var(--ac2)"></div></div><span style="text-align:right">5:40</span>
      <span style="color:var(--ac);font-size:15px">09:40</span>
      <div style="height:13px;background:var(--tint)"><div style="height:100%;width:81.1%;background:var(--ac)"></div></div><b style="text-align:right;color:var(--ac)">5:00</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin:14px 0 19px;color:var(--sub);font-size:16px">
      <span>Letzte Dauer: <b style="color:var(--ink)">1:02</b></span><b style="color:var(--ac2)">Verlauf →</b>
    </div>
    <div style="border-top:var(--rule) solid var(--line);padding-top:15px">
      <b style="color:var(--ac2)">5–1–1 · Faustregel</b>
      <div style="margin-top:5px">Alle 5 Minuten eine Wehe von etwa 1 Minute, seit 1 Stunde: Klinik anrufen.</div>
    </div>
    <div style="border-left:calc(4 * var(--rule)) solid var(--warn);padding-left:13px;margin-top:19px;font-size:16px">
      <b style="color:var(--warn)">Nicht auf 5–1–1 warten.</b>
      <div style="margin-top:5px">Bei Blutung, Fruchtwasserabgang oder starken Schmerzen sofort die Klinik anrufen. Bei akuter Gefahr: 112.</div>
    </div>
  </main>
  <div style="position:absolute;bottom:88px;left:0;right:0;padding:10px 20px 17px;background:var(--bg)">
    <div style="background:var(--ac);color:var(--onac);border-radius:var(--radius);height:78px;display:flex;align-items:center;justify-content:space-between;padding:0 22px">
      <b style="font-size:23px">Wehe beenden</b><span style="font:700 23px var(--font-num)">00:42</span>
    </div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;box-sizing:border-box;height:88px;padding:6px 9px 32px;background:var(--card);border-top:var(--rule) solid var(--line);display:grid;grid-template-columns:64px 64px 100px 100px 44px;align-items:center;text-align:center;font:600 14px/44px var(--font);color:var(--sub)">
    <span>Heute</span><span>Woche</span><span style="background:var(--tint);color:var(--ink);border-radius:var(--radius)">Essen prüfen</span><b style="color:var(--ac);border-bottom:calc(3 * var(--rule)) solid var(--ac)">Werkzeuge</b><span>Ich</span>
  </nav>
</div>
```

### 2-b Wehen-Timer – Zeitstreifen: Statt des zentralen Timers zeigt eine maßstäbliche horizontale Ereignisspur die letzten Wehen, während die laufende Messung zusammen mit dem Stoppknopf im unteren Bedienbereich sitzt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:0 0 235px;padding:51px 22px 18px;overflow:auto;scrollbar-width:none;font-size:17px;line-height:1.4">
    <div style="display:flex;justify-content:space-between;align-items:center;color:var(--ac2)"><b>‹ Werkzeuge</b><span>39+2</span></div>
    <div style="font:600 35px var(--font-head);margin:17px 0">Wehen messen</div>
    <div style="margin:0 -22px;padding:15px 22px;background:var(--card);border-top:calc(3 * var(--rule)) solid var(--warn)">
      <b style="color:var(--warn)">Sofort die Klinik anrufen</b>
      <div style="margin-top:5px">Bei Blutung, Fruchtwasserabgang oder starken Schmerzen. Bei akuter Gefahr: 112.</div>
    </div>
    <div style="display:flex;align-items:baseline;justify-content:space-between;margin-top:24px">
      <b style="font-size:19px">Die letzten 18 Minuten</b><span style="color:var(--ac2);font-size:15px">Verlauf →</span>
    </div>
    <div style="display:grid;grid-template-columns:35.2fr 32.3fr 28.5fr 4fr;margin:17px 0 6px;text-align:center;font:600 17px var(--font-num)">
      <span>6:10</span><span>5:40</span><span>5:00</span><span></span>
    </div>
    <svg width="346" height="55" viewBox="0 0 1052 55" preserveAspectRatio="none" style="display:block;background:var(--tint)">
      <path d="M0 0H51V55H0ZM370 0H428V55H370ZM710 0H772V55H710Z" fill="var(--ac2)"/>
      <path d="M1010 0H1052V55H1010Z" fill="var(--ac)"/>
    </svg>
    <div style="display:flex;justify-content:space-between;color:var(--sub);font-size:15px;margin-top:7px"><span>09:23</span><span>09:29</span><span>09:35</span><b style="color:var(--ac)">Jetzt</b></div>
    <div style="display:flex;gap:17px;align-items:center;color:var(--sub);font-size:15px;margin-top:14px">
      <span><b style="color:var(--ac2)">▰</b> Wehendauer</span><span><b style="color:var(--ac)">▰</b> Läuft gerade</span>
    </div>
    <div style="margin-top:19px;border-top:var(--rule) solid var(--line);padding-top:14px">
      <b>5–1–1 ist eine Orientierung</b>
      <div style="margin-top:5px;font-size:16px">Alle 5 Minuten, je 1 Minute, seit 1 Stunde: Klinik anrufen. Bei Unsicherheit auch früher.</div>
    </div>
  </main>
  <div style="position:absolute;bottom:88px;left:0;right:0;background:var(--card);border-top:var(--rule) solid var(--line);padding:17px 20px 21px">
    <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:9px"><b style="color:var(--ac)">Aktuelle Wehe</b><span style="color:var(--sub)">Seit 09:40:18</span></div>
    <div style="display:flex;justify-content:space-between;align-items:center;gap:12px">
      <b style="font:700 50px/1 var(--font-num);font-variant-numeric:tabular-nums;letter-spacing:-2px">00:42</b>
      <div style="flex:1;padding:20px 6px;background:var(--ac);color:var(--onac);border-radius:var(--radius);font-size:19px;font-weight:700;text-align:center">Wehe beenden</div>
    </div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;box-sizing:border-box;height:88px;padding:6px 9px 32px;background:var(--card);border-top:var(--rule) solid var(--line);display:grid;grid-template-columns:64px 64px 100px 100px 44px;align-items:center;text-align:center;font:600 14px/44px var(--font);color:var(--sub)">
    <span>Heute</span><span>Woche</span><span style="background:var(--tint);color:var(--ink);border-radius:var(--radius)">Essen prüfen</span><b style="color:var(--ac);border-bottom:calc(3 * var(--rule)) solid var(--ac)">Werkzeuge</b><span>Ich</span>
  </nav>
</div>
```

### 3-a Woche – Wochenblatt: Statt einer horizontalen Wochenreihe mit dominanter Babyillustration entsteht eine lesbare redaktionelle Seite mit einzeln anwählbaren Nachbarwochen und klar getrennten Wissensabschnitten.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:0 0 88px;padding:51px 23px 26px;overflow:auto;scrollbar-width:none;font-size:17px;line-height:1.42">
    <div style="display:flex;justify-content:space-between;align-items:center;color:var(--ac2);font-weight:600">
      <span style="line-height:44px">‹ 23. Woche</span><span style="font-size:15px;color:var(--sub)">4–42</span><span style="line-height:44px">25. Woche ›</span>
    </div>
    <div style="border-top:var(--rule) solid var(--line);margin-top:5px;padding-top:14px">
      <div style="font-size:15px;color:var(--ac);font-weight:700;letter-spacing:1px">IHRE AKTUELLE WOCHE</div>
      <h1 style="font:600 47px/1.1 var(--font-head);margin:5px 0 8px">24. Woche</h1>
      <div style="display:flex;justify-content:space-between;color:var(--sub);font-size:16px">
        <span>23+0 bis 23+6</span><span>10.–16. Dezember</span>
      </div>
    </div>
    <div style="margin:20px 0 19px;display:flex;align-items:center;gap:10px">
      <div style="height:6px;flex:4;background:var(--ac2)"></div><div style="height:15px;flex:1;background:var(--ac)"></div><div style="height:6px;flex:2;background:var(--line)"></div>
      <b style="color:var(--ac);font-size:15px">Heute 23+4</b>
    </div>
    <div style="font-size:15px;color:var(--ac2);font-weight:700">IHR BABY</div>
    <h2 style="font:600 28px/1.17 var(--font-head);margin:5px 0 8px">Geräusche von draußen</h2>
    <div>Ihr Baby kann zunehmend Geräusche wahrnehmen. Auch Ihre Stimme und Ihr Herzschlag gehören zu seiner Klangwelt.</div>
    <div style="color:var(--sub);margin-top:8px;font-size:16px">Richtwerte: etwa 30 cm und 600 g.</div>
    <div style="margin-top:21px;padding-top:16px;border-top:var(--rule) solid var(--hair)">
      <div style="font-size:15px;color:var(--ac2);font-weight:700">IHR KÖRPER</div>
      <div style="margin-top:6px">Der wachsende Bauch kann das Liegen unbequemer machen. Ein Kissen zwischen den Knien kann entlasten.</div>
    </div>
    <div style="margin:19px -23px 0;padding:15px 23px;background:var(--card)">
      <b style="color:var(--ac)">Ab 24+0 · Meilenstein</b>
      <div style="margin-top:5px">In Deutschland beginnt das übliche Zeitfenster für den Test auf Schwangerschaftsdiabetes.</div>
    </div>
    <div style="display:flex;gap:12px;align-items:start;margin-top:19px">
      <b style="color:var(--ac);font-size:25px;line-height:1.1">□</b><div><b>Diese Woche zu tun</b><div style="margin-top:3px">Beim nächsten Termin nach dem Test fragen.</div></div>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;box-sizing:border-box;height:88px;padding:6px 9px 32px;background:var(--card);border-top:var(--rule) solid var(--line);display:grid;grid-template-columns:64px 64px 100px 100px 44px;align-items:center;text-align:center;font:600 14px/44px var(--font);color:var(--sub)">
    <span>Heute</span><b style="color:var(--ac);border-bottom:calc(3 * var(--rule)) solid var(--ac)">Woche</b><span style="background:var(--tint);color:var(--ink);border-radius:var(--radius)">Essen prüfen</span><span>Werkzeuge</span><span>Ich</span>
  </nav>
</div>
```

### 3-b Woche – Randregister: Statt eines horizontalen Kalenders und einer mittigen Illustration führt ein vertikales Wochenregister durch einen schmaleren, typografisch gegliederten Lesebereich.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:0 0 88px;overflow:auto;scrollbar-width:none;padding:53px 20px 24px">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <div style="font:600 33px var(--font-head)">Wochenbuch</div><b style="color:var(--ac2);font-size:16px">Woche wählen</b>
    </div>
    <div style="display:grid;grid-template-columns:51px 1fr;gap:19px;margin-top:23px">
      <aside style="border-right:var(--rule) solid var(--line);color:var(--sub);text-align:center;font:600 18px var(--font-num)">
        <div style="font-size:14px;margin-right:10px">4</div>
        <div style="height:28px;border-left:var(--rule) solid var(--line);margin:7px 0 0 20px"></div>
        <div style="line-height:48px;margin-right:10px">22</div>
        <div style="line-height:48px;margin-right:10px">23</div>
        <div style="background:var(--ac);color:var(--onac);margin:2px 0 2px -5px;line-height:56px;font-size:23px;font-weight:700">24</div>
        <div style="line-height:48px;margin-right:10px">25</div>
        <div style="line-height:48px;margin-right:10px">26</div>
        <div style="height:39px;border-left:var(--rule) solid var(--line);margin:0 0 8px 20px"></div>
        <div style="font-size:14px;margin-right:10px">42</div>
        <div style="margin-top:50px;color:var(--ac);font-size:14px;writing-mode:vertical-rl;margin-left:12px;letter-spacing:1px">HEUTE · 23+4</div>
      </aside>
      <article style="font-size:17px;line-height:1.4">
        <div style="color:var(--ac);font-size:15px;font-weight:700">10.–16. DEZEMBER</div>
        <h1 style="font:600 36px/1.15 var(--font-head);margin:6px 0">24. Woche</h1>
        <div style="color:var(--sub)">23+0 bis 23+6</div>
        <div style="margin:16px 0;border-top:var(--rule) solid var(--hair);padding-top:13px">
          <b style="color:var(--ac2)">Ihr Baby</b>
          <div style="font:600 23px/1.25 var(--font-head);margin:4px 0 7px">Die Welt wird hörbar.</div>
          <div>Ihr Baby kann zunehmend Stimmen und andere Geräusche wahrnehmen.</div>
          <div style="color:var(--sub);font-size:16px;margin-top:6px">Etwa 30 cm · 600 g</div>
        </div>
        <div style="border-top:var(--rule) solid var(--hair);padding-top:13px">
          <b style="color:var(--ac2)">Ihr Körper</b>
          <div style="margin-top:6px">Der Bauch verändert Ihre Schlafposition. Probieren Sie ein Kissen zwischen den Knien aus.</div>
        </div>
        <div style="background:var(--tint);padding:12px 13px;margin:17px 0">
          <b style="color:var(--ac)">Meilenstein · ab 24+0</b>
          <div style="margin-top:5px;font-size:16px">In Deutschland beginnt die Zeit für den Test auf Schwangerschaftsdiabetes.</div>
        </div>
        <div style="border-left:calc(3 * var(--rule)) solid var(--ac2);padding-left:12px">
          <b>Zu tun</b><div style="margin-top:4px">Frage zum Test für die Vorsorge notieren.</div>
        </div>
      </article>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;box-sizing:border-box;height:88px;padding:6px 9px 32px;background:var(--card);border-top:var(--rule) solid var(--line);display:grid;grid-template-columns:64px 64px 100px 100px 44px;align-items:center;text-align:center;font:600 14px/44px var(--font);color:var(--sub)">
    <span>Heute</span><b style="color:var(--ac);border-bottom:calc(3 * var(--rule)) solid var(--ac)">Woche</b><span style="background:var(--tint);color:var(--ink);border-radius:var(--radius)">Essen prüfen</span><span>Werkzeuge</span><span>Ich</span>
  </nav>
</div>
```

### 4-a Werkzeuge – Handgriffe: Statt einer Kachelmatrix mit anschließendem Premium-Verzeichnis führt ein breiter direkter Wehen-Zugang in ein nach Tätigkeiten sortiertes Werkzeugverzeichnis.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:0 0 88px;padding:51px 22px 24px;overflow:auto;scrollbar-width:none;font-size:17px;line-height:1.3">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <h1 style="font:600 34px var(--font-head);margin:0">Werkzeuge</h1><span style="color:var(--sub);font-size:15px">24. Woche</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;background:var(--ac);color:var(--onac);padding:15px 17px;margin:14px 0 7px;border-radius:var(--radius)">
      <b style="font-size:21px">Wehen messen</b><b style="font-size:22px">→</b>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:49px;border-bottom:var(--rule) solid var(--hair)">
      <b>Tritte zählen</b><span style="color:var(--ac2);font-weight:600">Starten →</span>
    </div>
    <div style="font-size:14px;letter-spacing:1.2px;font-weight:700;color:var(--ac2);margin:18px 0 3px">FESTHALTEN</div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:44px;border-bottom:var(--rule) solid var(--hair)"><span>Gewicht &amp; Blutdruck</span><b style="color:var(--ac2)">+ Eintrag</b></div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:44px;border-bottom:var(--rule) solid var(--hair)"><span>Beschwerden</span><span style="color:var(--sub)">Tagebuch</span></div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:44px;border-bottom:var(--rule) solid var(--hair)"><span>Bauchfotos</span><b style="font-size:15px;color:var(--ac)">Plus</b></div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:44px"><span>Bericht als PDF</span><b style="font-size:15px;color:var(--ac)">Plus</b></div>
    <div style="font-size:14px;letter-spacing:1.2px;font-weight:700;color:var(--ac2);margin:16px 0 3px">VORBEREITEN</div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:44px;border-bottom:var(--rule) solid var(--hair)"><span>Termine &amp; Erinnerungen</span><span style="color:var(--sub)">18. Dez.</span></div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:44px;border-bottom:var(--rule) solid var(--hair)"><span>Kliniktasche</span><span style="color:var(--sub)">3 von 18</span></div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:44px;border-bottom:var(--rule) solid var(--hair)"><span>Geburtsplan</span><b style="font-size:15px;color:var(--ac)">Plus</b></div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:44px"><span>Namen sammeln</span><b style="font-size:15px;color:var(--ac)">Plus</b></div>
    <div style="font-size:14px;letter-spacing:1.2px;font-weight:700;color:var(--ac2);margin:16px 0 3px">NACHSCHLAGEN</div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:44px;border-bottom:var(--rule) solid var(--hair)"><span>Lebensmittelliste</span><span style="color:var(--ac2)">A–Z</span></div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:44px"><span>Geprüftes Essen</span><span style="color:var(--sub)">Verlauf →</span></div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;box-sizing:border-box;height:88px;padding:6px 9px 32px;background:var(--card);border-top:var(--rule) solid var(--line);display:grid;grid-template-columns:64px 64px 100px 100px 44px;align-items:center;text-align:center;font:600 14px/44px var(--font);color:var(--sub)">
    <span>Heute</span><span>Woche</span><span style="background:var(--tint);color:var(--ink);border-radius:var(--radius)">Essen prüfen</span><b style="color:var(--ac);border-bottom:calc(3 * var(--rule)) solid var(--ac)">Werkzeuge</b><span>Ich</span>
  </nav>
</div>
```

### 4-b Werkzeuge – Register: Statt gleichartiger Schaltflächen und einer Bezahlschranken-Gruppe teilt ein zweispaltiger Sachindex die Werkzeuge in konkrete Aufgabenbereiche mit gemeinsamem Messzugang.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:0 0 88px;padding:52px 21px 26px;overflow:auto;scrollbar-width:none;font-size:17px;line-height:1.3">
    <h1 style="font:600 35px var(--font-head);margin:0">Werkzeuge</h1>
    <div style="background:var(--card);margin:17px -21px 21px;padding:16px 21px 18px">
      <div style="font-size:15px;color:var(--sub);margin-bottom:11px">Direkt messen</div>
      <div style="display:flex;align-items:stretch;gap:18px">
        <div style="flex:1;border-bottom:calc(3 * var(--rule)) solid var(--ac2);padding:5px 0 12px">
          <b style="font:600 24px var(--font-head)">Tritte</b><div style="color:var(--ac2);margin-top:6px">Zählen →</div>
        </div>
        <div style="flex:1.2;background:var(--ac);color:var(--onac);padding:9px 15px;border-radius:var(--radius)">
          <b style="font:600 24px var(--font-head)">Wehen</b><div style="margin-top:5px;font-weight:600">Timer öffnen →</div>
        </div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:88px 1fr;gap:13px;padding:9px 0 12px;border-bottom:var(--rule) solid var(--line)">
      <div style="font:600 19px/1.2 var(--font-head);color:var(--ac2);padding-top:10px">Körper</div>
      <div>
        <div style="display:flex;align-items:center;min-height:45px">Gewicht &amp; Blutdruck</div>
        <div style="display:flex;align-items:center;min-height:45px;border-top:var(--rule) solid var(--hair)">Beschwerden</div>
        <div style="display:flex;justify-content:space-between;align-items:center;min-height:45px;border-top:var(--rule) solid var(--hair)">Bauchfotos <b style="color:var(--ac);font-size:15px">Plus</b></div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:88px 1fr;gap:13px;padding:10px 0;border-bottom:var(--rule) solid var(--line)">
      <div style="font:600 19px/1.2 var(--font-head);color:var(--ac2);padding-top:10px">Planung</div>
      <div>
        <div style="padding:8px 0"><b>Termine</b><div style="color:var(--sub);font-size:15px;margin-top:3px">Erinnerung: 18. Dez.</div></div>
        <div style="display:flex;align-items:center;min-height:45px;border-top:var(--rule) solid var(--hair)">Kliniktasche</div>
        <div style="display:flex;justify-content:space-between;align-items:center;min-height:45px;border-top:var(--rule) solid var(--hair)">Geburtsplan <b style="color:var(--ac);font-size:15px">Plus</b></div>
        <div style="display:flex;justify-content:space-between;align-items:center;min-height:45px;border-top:var(--rule) solid var(--hair)">Namen <b style="color:var(--ac);font-size:15px">Plus</b></div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:88px 1fr;gap:13px;padding:10px 0;border-bottom:var(--rule) solid var(--line)">
      <div style="font:600 19px var(--font-head);color:var(--ac2);padding-top:10px">Essen</div>
      <div><div style="display:flex;align-items:center;min-height:45px">Lebensmittelliste</div><div style="display:flex;align-items:center;min-height:45px;border-top:var(--rule) solid var(--hair)">Geprüftes Essen</div></div>
    </div>
    <div style="display:grid;grid-template-columns:88px 1fr;gap:13px;align-items:center;min-height:64px">
      <div style="font:600 19px var(--font-head);color:var(--ac2)">Export</div>
      <div style="display:flex;justify-content:space-between;align-items:center">Bericht als PDF <b style="color:var(--ac);font-size:15px">Plus</b></div>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;box-sizing:border-box;height:88px;padding:6px 9px 32px;background:var(--card);border-top:var(--rule) solid var(--line);display:grid;grid-template-columns:64px 64px 100px 100px 44px;align-items:center;text-align:center;font:600 14px/44px var(--font);color:var(--sub)">
    <span>Heute</span><span>Woche</span><span style="background:var(--tint);color:var(--ink);border-radius:var(--radius)">Essen prüfen</span><b style="color:var(--ac);border-bottom:calc(3 * var(--rule)) solid var(--ac)">Werkzeuge</b><span>Ich</span>
  </nav>
</div>
```

### 5-a Ich – Mein Termin: Statt Profilkarte, Konto und prominentem Premium-Banner bildet der persönliche errechnete Termin den Einstieg in eine sachliche Einstellungsseite mit nachgeordnetem Abo-Angebot.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:0 0 88px;padding:52px 22px 28px;overflow:auto;scrollbar-width:none;font-size:17px;line-height:1.35">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <h1 style="font:600 35px var(--font-head);margin:0">Ich</h1><span style="color:var(--sub);font-size:15px">Kein Konto erforderlich</span>
    </div>
    <div style="margin:22px 0 19px;border-left:calc(4 * var(--rule)) solid var(--ac);padding-left:15px">
      <div style="color:var(--sub);font-size:16px">Errechneter Termin</div>
      <div style="font:600 36px/1.2 var(--font-head);margin:4px 0">8. April 2027</div>
      <div style="display:flex;justify-content:space-between;align-items:center;color:var(--sub);font-size:16px;margin-top:7px"><span>Heute 23+4 · 24. Woche</span><b style="color:var(--ac2)">Ändern</b></div>
    </div>
    <div style="border-top:var(--rule) solid var(--line)">
      <div style="display:flex;justify-content:space-between;align-items:center;gap:13px;min-height:53px;border-bottom:var(--rule) solid var(--hair)">
        <span>Ernährung</span><span style="color:var(--ac2)">Vegetarisch ›</span>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;gap:12px;min-height:53px;border-bottom:var(--rule) solid var(--hair)">
        <span>Toxoplasmose-Schutz</span><span style="color:var(--ac2)">Unbekannt ›</span>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;min-height:53px;border-bottom:var(--rule) solid var(--hair)">
        <span>Erinnerungen</span><span style="color:var(--ac2)">Ein ›</span>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;min-height:53px;border-bottom:var(--rule) solid var(--line)">
        <span>Sprache</span><span style="color:var(--ac2)">Deutsch ›</span>
      </div>
    </div>
    <div style="color:var(--sub);font-size:15px;margin:15px 0 20px">Ihre Einträge und Fotos bleiben auf diesem iPhone. <b style="color:var(--ac2)">Datenschutz →</b></div>
    <div style="background:var(--card);margin:0 -22px;padding:16px 22px 18px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <b style="font:600 24px var(--font-head)">Plus</b><b style="color:var(--ac)">Ansehen →</b>
      </div>
      <div style="margin-top:7px;font-size:16px">Geburtsplan, Namen, Bauchfotos und PDF-Berichte.</div>
      <div style="margin-top:10px"><b>7 Tage gratis</b>, danach je nach Wahl<br>29,99 €/Jahr oder 5,99 €/Monat.</div>
      <div style="color:var(--sub);font-size:15px;margin-top:8px">Woche, Tritte, Wehen, Werte und Termine bleiben kostenlos.</div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:62px;color:var(--warn);font-weight:600;margin-top:7px">
      <span>Schwangerschaft beenden …</span><span>›</span>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;box-sizing:border-box;height:88px;padding:6px 9px 32px;background:var(--card);border-top:var(--rule) solid var(--line);display:grid;grid-template-columns:64px 64px 100px 100px 44px;align-items:center;text-align:center;font:600 14px/44px var(--font);color:var(--sub)">
    <span>Heute</span><span>Woche</span><span style="background:var(--tint);color:var(--ink);border-radius:var(--radius)">Essen prüfen</span><span>Werkzeuge</span><b style="color:var(--ac);border-bottom:calc(3 * var(--rule)) solid var(--ac)">Ich</b>
  </nav>
</div>
```

### 5-b Ich – Meine Angaben: Statt eines kontozentrierten Einstellungsmenüs gliedert eine persönliche Datenseite Schwangerschaft, Geräteeinstellungen und Kaufstatus in drei unterschiedlich gesetzte Abschnitte.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:0 0 88px;padding:51px 22px 25px;overflow:auto;scrollbar-width:none;font-size:17px;line-height:1.35">
    <div style="color:var(--ac2);font-size:15px;font-weight:700;letter-spacing:1px">ICH</div>
    <h1 style="font:600 35px/1.15 var(--font-head);margin:6px 0 10px">Meine Angaben</h1>
    <div style="font-size:16px;color:var(--sub);max-width:320px">Kein Konto. Ihre persönlichen Angaben bleiben auf diesem iPhone.</div>
    <div style="margin:22px 0 8px;display:flex;justify-content:space-between;align-items:center">
      <b style="font-size:19px">Schwangerschaft</b><b style="color:var(--ac2);font-size:16px">Bearbeiten</b>
    </div>
    <div style="border-top:var(--rule) solid var(--line);padding:13px 0 15px">
      <div style="display:grid;grid-template-columns:1fr 1fr;gap:17px 12px">
        <div style="grid-column:1/-1;display:flex;align-items:baseline;justify-content:space-between">
          <span style="color:var(--sub);font-size:16px">Errechneter Termin</span><b style="font:600 22px var(--font-head)">8. April 2027</b>
        </div>
        <div>
          <div style="color:var(--sub);font-size:15px">Ernährung</div><b style="display:block;margin-top:4px">Vegetarisch</b>
        </div>
        <div style="border-left:var(--rule) solid var(--line);padding-left:13px">
          <div style="color:var(--sub);font-size:15px;overflow-wrap:anywhere">Toxoplasmose-Schutz</div><b style="display:block;margin-top:4px">Unbekannt</b>
        </div>
      </div>
    </div>
    <div style="background:var(--card);margin:7px -22px 0;padding:9px 22px">
      <div style="display:flex;align-items:center;justify-content:space-between;height:48px;border-bottom:var(--rule) solid var(--line)"><span>Erinnerungen</span><b style="color:var(--ac2)">Ein ›</b></div>
      <div style="display:flex;align-items:center;justify-content:space-between;height:48px"><span>Sprache</span><b style="color:var(--ac2)">Deutsch ›</b></div>
    </div>
    <div style="display:flex;align-items:baseline;justify-content:space-between;margin-top:22px"><b style="font:600 25px var(--font-head)">Ihr Zugang</b><span style="color:var(--ok);font-weight:600">Kostenlos</span></div>
    <div style="margin:7px 0 14px;font-size:16px;color:var(--sub)">Woche, Tritte, Wehen, Werte und Termine bleiben frei zugänglich.</div>
    <div style="border-top:var(--rule) solid var(--hair);padding:14px 0">
      <div style="display:flex;justify-content:space-between;font-weight:700;color:var(--ac)"><span>Plus kennenlernen</span><span>→</span></div>
      <div style="font-size:16px;margin-top:6px">7 Tage gratis, danach 29,99 €/Jahr oder 5,99 €/Monat – je nach Auswahl.</div>
      <div style="margin-top:12px;font-size:16px;color:var(--ac2);font-weight:600">Käufe wiederherstellen</div>
    </div>
    <div style="border-top:var(--rule) solid var(--line);margin-top:5px;padding:19px 0;color:var(--warn);font-weight:600">Schwangerschaft beenden …</div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;box-sizing:border-box;height:88px;padding:6px 9px 32px;background:var(--card);border-top:var(--rule) solid var(--line);display:grid;grid-template-columns:64px 64px 100px 100px 44px;align-items:center;text-align:center;font:600 14px/44px var(--font);color:var(--sub)">
    <span>Heute</span><span>Woche</span><span style="background:var(--tint);color:var(--ink);border-radius:var(--radius)">Essen prüfen</span><span>Werkzeuge</span><b style="color:var(--ac);border-bottom:calc(3 * var(--rule)) solid var(--ac)">Ich</b>
  </nav>
</div>
```

### 6-a Essen prüfen – Zutatenbefund: Statt Suchfeld, Kategorien und Artikelkarten beantwortet die Seite unmittelbar die entscheidende Sicherheitsfrage und begründet anschließend jede erkannte Zutat einzeln.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:0 0 88px;padding:51px 22px 26px;overflow:auto;scrollbar-width:none;font-size:17px;line-height:1.35">
    <div style="display:flex;justify-content:space-between;align-items:center;color:var(--ac2);font-size:16px;font-weight:600"><span>‹ Neues Foto</span><span>Aufnahme 12:36</span></div>
    <div style="font-size:15px;color:var(--sub);margin:20px 0 5px">Vermutlich eine Lachs-Bowl</div>
    <h1 style="font:600 35px/1.12 var(--font-head);color:var(--warn);margin:0 0 10px">Lachs zuerst prüfen</h1>
    <div style="font-size:18px">Ist der Lachs roh oder nur geräuchert? Dann lieber nicht essen.</div>
    <div style="background:var(--card);padding:12px 15px;margin:15px 0 19px;border-left:calc(4 * var(--rule)) solid var(--ac)">
      <b style="font-size:16px">Schätzung aus dem Foto, kann sich irren.</b>
      <div style="font-size:15px;color:var(--sub);margin-top:4px">Der Garzustand ist nicht erkennbar.</div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-bottom:8px">
      <b style="font:600 24px var(--font-head)">3 Zutaten</b><b style="color:var(--ac2);font-size:16px">Korrigieren</b>
    </div>
    <div style="border-top:var(--rule) solid var(--line);padding:13px 0">
      <div style="display:flex;justify-content:space-between;align-items:center"><b style="font-size:20px">Lachs</b><b style="color:var(--warn)">Lieber nicht, falls roh</b></div>
      <div style="margin-top:5px;font-size:16px">Roher oder geräucherter Fisch kann Krankheitserreger enthalten. Nur gut durchgegart essen.</div>
      <div style="display:flex;justify-content:space-between;gap:6px;color:var(--sub);font-size:15px;margin-top:7px"><span>Erkennung: mittel</span><span style="color:var(--ac2)">Quelle: BfR ↗</span></div>
    </div>
    <div style="border-top:var(--rule) solid var(--hair);padding:12px 0">
      <div style="display:flex;justify-content:space-between;align-items:center"><b style="font-size:20px">Salatgurke</b><b style="color:var(--ac)">Mit Vorsicht</b></div>
      <div style="margin-top:5px;font-size:16px">Rohes Gemüse gründlich waschen. Das ist auf dem Foto nicht zu prüfen.</div>
      <div style="display:flex;justify-content:space-between;color:var(--sub);font-size:15px;margin-top:7px"><span>Erkennung: hoch</span><span style="color:var(--ac2)">Quelle: BfR ↗</span></div>
    </div>
    <div style="border-top:var(--rule) solid var(--hair);padding:12px 0">
      <div style="display:flex;justify-content:space-between;align-items:center"><b style="font-size:20px">Reis</b><b style="color:var(--ok)">Passt, wenn frisch</b></div>
      <div style="margin-top:5px;font-size:16px">Frisch gekocht und heiß serviert. Nicht lange ungekühlt stehen lassen.</div>
      <div style="display:flex;justify-content:space-between;color:var(--sub);font-size:15px;margin-top:7px"><span>Erkennung: hoch</span><span style="color:var(--ac2)">Quelle: BfR ↗</span></div>
    </div>
    <div style="border:var(--rule) solid var(--ac2);border-radius:var(--radius);color:var(--ac2);font-weight:700;padding:13px 15px;margin-top:7px">+ Zutat ergänzen</div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;box-sizing:border-box;height:88px;padding:6px 9px 32px;background:var(--card);border-top:var(--rule) solid var(--line);display:grid;grid-template-columns:64px 64px 100px 100px 44px;align-items:center;text-align:center;font:600 14px/44px var(--font);color:var(--sub)">
    <span>Heute</span><span>Woche</span><b style="background:var(--ac);color:var(--onac);border-radius:var(--radius)">Essen prüfen</b><span>Werkzeuge</span><span>Ich</span>
  </nav>
</div>
```

### 6-b Essen prüfen – Rückfrage: Statt einer Wissenssammlung stellt der Bildschirm die nicht aus dem Bild beantwortbare Frage an erste Stelle und verbindet die Antwortmöglichkeiten unmittelbar mit dem Zutatenprotokoll.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:0 0 88px;padding:51px 22px 24px;overflow:auto;scrollbar-width:none;font-size:17px;line-height:1.35">
    <div style="display:flex;align-items:center;justify-content:space-between;color:var(--ac2);font-weight:600"><span>‹ Foto ändern</span><span style="color:var(--sub);font-size:15px">3 Zutaten erkannt</span></div>
    <div style="margin:19px -22px 0;background:var(--card);padding:18px 22px 20px">
      <div style="font-size:15px;color:var(--ac);font-weight:700;letter-spacing:1px">NOCH OFFEN · LACHS</div>
      <h1 style="font:600 31px/1.16 var(--font-head);margin:8px 0 10px">Ist der Fisch ganz durchgegart?</h1>
      <div style="color:var(--sub);font-size:16px">Das lässt sich vom Foto allein nicht sicher sagen.</div>
      <div style="display:flex;gap:10px;margin-top:16px;font-weight:700">
        <div style="flex:1;padding:13px 8px;text-align:center;border:var(--rule) solid var(--ac2);border-radius:var(--radius);color:var(--ac2)">Ja</div>
        <div style="flex:1;padding:13px 8px;text-align:center;border:var(--rule) solid var(--ac2);border-radius:var(--radius);color:var(--ac2)">Nein</div>
        <div style="flex:1.4;padding:13px 5px;text-align:center;background:var(--ac);border-radius:var(--radius);color:var(--onac)">Unklar</div>
      </div>
      <div style="border-left:calc(3 * var(--rule)) solid var(--warn);padding-left:12px;margin-top:15px">
        <b style="color:var(--warn)">Lieber nicht, solange unklar.</b>
        <div style="margin-top:4px;font-size:16px">Roher oder geräucherter Lachs kann Krankheitserreger enthalten.</div>
        <div style="margin-top:6px;font-size:15px;color:var(--sub)">Erkennung: mittel · <span style="color:var(--ac2)">BfR ↗</span></div>
      </div>
    </div>
    <div style="font:600 25px var(--font-head);margin:20px 0 9px">Außerdem erkannt</div>
    <div style="display:grid;grid-template-columns:6px 1fr;gap:13px;padding:11px 0 13px;border-top:var(--rule) solid var(--hair)">
      <div style="background:var(--ac)"></div>
      <div>
        <div style="display:flex;justify-content:space-between"><b>Salatgurke</b><b style="color:var(--ac)">Mit Vorsicht</b></div>
        <div style="margin-top:5px;font-size:16px">Vor dem Verzehr gründlich waschen.</div>
        <div style="color:var(--sub);font-size:15px;margin-top:6px">Erkennung: hoch · <span style="color:var(--ac2)">BfR ↗</span></div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:6px 1fr;gap:13px;padding:13px 0;border-top:var(--rule) solid var(--hair)">
      <div style="background:var(--ok)"></div>
      <div>
        <div style="display:flex;justify-content:space-between"><b>Reis</b><b style="color:var(--ok)">Passt, wenn frisch</b></div>
        <div style="margin-top:5px;font-size:16px">Frisch gekocht und heiß serviert.</div>
        <div style="color:var(--sub);font-size:15px;margin-top:6px">Erkennung: hoch · <span style="color:var(--ac2)">BfR ↗</span></div>
      </div>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:49px;border-top:var(--rule) solid var(--line);font-weight:600;color:var(--ac2)">
      <span>+ Zutat ergänzen</span><span>Korrigieren</span>
    </div>
    <div style="margin-top:8px;color:var(--sub);font-size:15px">Schätzung aus dem Foto, kann sich irren. Die Erkennung bewertet die Zuordnung der Zutat, nicht ihre Sicherheit.</div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;box-sizing:border-box;height:88px;padding:6px 9px 32px;background:var(--card);border-top:var(--rule) solid var(--line);display:grid;grid-template-columns:64px 64px 100px 100px 44px;align-items:center;text-align:center;font:600 14px/44px var(--font);color:var(--sub)">
    <span>Heute</span><span>Woche</span><b style="background:var(--ac);color:var(--onac);border-radius:var(--radius)">Essen prüfen</b><span>Werkzeuge</span><span>Ich</span>
  </nav>
</div>
```

**Abgrenzungsprüfung der zwölf Entwürfe**

Die sechs Aufbaupunkte bezeichne ich hier als **H** Hauptelement, **A** Anordnung, **D** Diagrammart, **K** Lage/Form der Hauptknöpfe, **G** Gruppierung und **T** Bildschirmaufteilung. Ein fehlendes Diagramm auf beiden Vergleichsseiten zähle ich ausdrücklich nicht als Unterschied.

| Entwurf | Anders | Konkrete strukturelle Unterschiede |
|---|---|---|
| 1-a | H A D K G T | Wochenzahl statt Babybild, Maßzeichnung, Terminfläche, Schnellwege und Tagesprotokoll |
| 1-b | H A D K G T | Vertikaler Wochenkamm, Handlungen zuerst, Maßzeichnung weiter unten, dreizeiliges Werkzeugverzeichnis |
| 2-a | H A D K G T | Zahlenanzeige links, Intervallbalken, feste Stoppfläche unten, eigener Sicherheitsbereich |
| 2-b | H A D K G T | Ereignisspur, Warnung zuerst, Messung und Bedienung unten zusammengefasst |
| 3-a | H A K G T | Wochenblatt, Nachbarwochen statt Zahlenkarussell, Wissensabschnitte und Arbeitsauftrag |
| 3-b | H A K G T | Vertikales Register, asymmetrische Lesespalte, unmittelbar sichtbare Themen |
| 4-a | H A K G T | Direkter Timerzugang, einspaltige Tätigkeitsgruppen, Plus innerhalb der Sachgruppen |
| 4-b | H A K G T | Messleiste und zweispaltiger Sachindex statt Kacheln und Premium-Block |
| 5-a | H A K G T | Termin statt Profil, lokale Daten, nachgeordnetes Plus-Angebot, separate Beendigungsaktion |
| 5-b | H A K G T | Persönliches Datenblatt, gemeinsames Bearbeiten, Geräteeinstellungen und Kaufstatus getrennt |
| 6-a | H A K G T | Handlungsempfehlung statt Suche, strukturierte Zutatenprüfung, Korrektur und Ergänzen |
| 6-b | H A K G T | Rückfrage mit Antwortauswahl, hervorgehobene offene Zutat, nachgeordnetes Prüfprotokoll |

**Ehrliche Einschränkung:** m-6 zeigt erkennbar ein Lebensmittelverzeichnis mit redaktionellen Artikeln, kein tatsächliches Foto-Prüfergebnis. Die strukturelle Abgrenzung gegenüber dem gelieferten Bild ist eindeutig. Eine Abgrenzung gegenüber einer möglicherweise existierenden, aber nicht gelieferten Ergebnisansicht von Pregnancy+ kann ich nicht bestätigen.

Die Prüfung ist eine Entwurfsprüfung auf Grundlage des Codes. Ich habe die zwölf Blöcke nicht in einem Browser gerendert, ihre exakten Bytegrößen nicht gemessen und keine achtsprachigen Layouttests durchgeführt.

## 3. Empfehlung je Bildschirm

Im Auftrag stehen die Gewichte A–F, aber **keine Definitionen der sechs Bewertungskriterien**. Ich erfinde deshalb keine vermeintlich vorhandene Bewertungsmatrix. Für die Entscheidung verwende ich folgende ausdrücklich vorläufige Arbeitsdefinitionen:

| Kriterium | Gewicht | Arbeitsdefinition |
|---|---:|---|
| A | 25 % | Aufgabenerfüllung und Geschwindigkeit: Versteht und erledigt die Nutzerin die wichtigste Aufgabe unmittelbar? |
| B | 20 % | Lesbarkeit und Bedienbarkeit bei Müdigkeit, nachts und einhändig |
| C | 15 % | Eigenständigkeit, Markenqualität und Abstand zum Marktführer |
| D | 10 % | Umsetzbarkeit, längere Übersetzungen und größere Schrift |
| E | 20 % | Sicherheit, Vertrauen, Fehlervermeidung und verständliche Kommunikation |
| F | 10 % | Produktwert, Wiederkehr und nachhaltiges Abo-Potenzial |

Bewertung von 1 bis 10. Alle Einzelwerte sind **meine Schätzungen**, keine gemessenen Ergebnisse. Die gewichtete Summe ist rechnerisch daraus abgeleitet. Unterschiede von wenigen Zehntelpunkten sind keine statistisch belastbaren Vorteile.

### Gesamtwertung

| Bildschirm | Variante | A | B | C | D | E | F | Gewichtet / 10 |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Heute | **1-a** | 9 | 9 | 9 | 8 | 9 | 9 | **8,90** |
| | 1-b | 9 | 8 | 9 | 7 | 9 | 9 | 8,60 |
| Wehen-Timer | **2-a** | 10 | 9 | 9 | 9 | 9 | 8 | **9,15** |
| | 2-b | 8 | 8 | 10 | 7 | 9 | 8 | 8,40 |
| Woche | **3-a** | 9 | 9 | 8 | 9 | 9 | 8 | **8,75** |
| | 3-b | 8 | 7 | 10 | 6 | 8 | 8 | 7,90 |
| Werkzeuge | **4-a** | 9 | 9 | 8 | 9 | 9 | 9 | **8,85** |
| | 4-b | 8 | 8 | 9 | 6 | 9 | 8 | 8,15 |
| Ich | **5-a** | 9 | 9 | 8 | 9 | 9 | 9 | **8,85** |
| | 5-b | 8 | 8 | 9 | 7 | 9 | 8 | 8,25 |
| Essen prüfen | 6-a | 8 | 9 | 8 | 9 | 8 | 9 | 8,40 |
| | **6-b** | 9 | 8 | 9 | 8 | 10 | 9 | **8,90** |

### 1. Heute → a

| Kriterium | Begründung |
|---|---|
| A | Die drei häufigsten Orientierungsfragen – welche Woche, wie lange noch, wann zur Vorsorge – werden ohne Suchen beantwortet. |
| B | Die Wochenzahl bleibt auch mit wenig Aufmerksamkeit lesbar. Das horizontale Maß ist ruhiger als die verdichtete Tageszettel-Variante. |
| C | Wochenkamm und Küchenmaß sind beide unmittelbar sichtbar. Das ist der stärkste Markenbildschirm der Serie. |
| D | Die breite Terminfläche verträgt Übersetzungen eher als die nebeneinanderliegenden Einnahmeaktionen von b. Die drei Schnellwege brauchen trotzdem eine Umbruchstrategie. |
| E | Richtwerte und persönliche Daten stehen nicht gleichrangig nebeneinander. Die Terminangabe ist klarer als eine allgemeine Tagesempfehlung. |
| F | Die Mischung aus wechselnder Schwangerschaftsentwicklung und täglicher Dokumentation bietet einen plausiblen Wiederkehrgrund, ohne das Abo aufzudrängen. |

**Änderung vor Umsetzung:** Die gelbe Terminfläche ist sehr dominant. Sie sollte nur bei tatsächlich bevorstehenden Terminen so stark hervorgehoben werden. Ohne Termin darf dort nicht dauerhaft „Termin hinzufügen“ in Warnsignalgröße stehen. Folsäure und Jod nur anzeigen, wenn die Nutzerin die jeweilige Einnahmeerinnerung eingerichtet hat.

Außerdem würde ich Koffein nicht als auszuschöpfendes Tagesbudget formulieren. Statt „Heute noch höchstens 120 mg“ besser: **„Tageshöchstwert: 200 mg“**. Die Restmenge ist mathematisch richtig, die Verhaltenswirkung aber fragwürdig.

### 2. Wehen-Timer → a

| Kriterium | Begründung |
|---|---|
| A | Die wichtigste Handlung hat eine fast bildschirmbreite, ortsfeste Fläche. Niemand muss während einer Wehe einen kleinen Knopf suchen. |
| B | Große tabellarische Zeit und wenige konkurrierende Signale. In b sind die maßstäblichen kurzen Wehenereignisse schwieriger zu unterscheiden. |
| C | Die horizontalen Intervalle bilden die relevante Veränderung ab, statt lediglich eine Uhr dekorativ zu inszenieren. |
| D | Einfache Balken sind leichter zu lokalisieren, zu vergrößern und mit VoiceOver verständlich zu beschreiben als eine maßstäbliche Ereignisspur. |
| E | Dauer und Abstand werden getrennt erklärt. Der Sicherheitshinweis ist unmittelbar sichtbar. |
| F | Hier entsteht Vertrauen durch zuverlässige kostenlose Funktion, nicht durch Verkaufsdruck. |

**Änderung vor Umsetzung:** Während einer laufenden Messung würde ich die untere Menüleiste auf diesem Unterbildschirm nach Möglichkeit ausblenden und den Stoppbereich vergrößern. In den Entwürfen ist sie wegen der bindenden Menüvorgabe enthalten.

Kein Premium-Hinweis, keine Bewertungseinladung und kein Kaufdialog im Timer. Die laufende Zeit muss nach Display-Sperre, Hintergrundwechsel und erneutem Öffnen korrekt vorliegen. Außerdem fehlt im Soll eine besonders wichtige Unterscheidung: regelmäßige Wehen deutlich vor dem errechneten Termin dürfen nicht einfach mit derselben 5–1–1-Orientierung behandelt werden. Die endgültigen Texte benötigen geburtshilfliche Freigabe und lokale Anpassung der Notrufangaben.

### 3. Woche → a

| Kriterium | Begründung |
|---|---|
| A | Die vier Soll-Inhalte sind als zusammenhängende Seite erfassbar. Keine zusätzliche Navigation nötig, um den eigentlichen Wocheninhalt zu lesen. |
| B | Fast die gesamte Bildschirmbreite steht für Text zur Verfügung. Das ist bei längeren Absätzen entscheidend. |
| C | Redaktionelle Typografie und handlungsorientierter Abschluss schaffen Abstand zur bildzentrierten Konkurrenz. Das Randregister von b ist gestalterisch allerdings origineller. |
| D | Einspaltiger Satz verträgt längere Wörter und größere Schrift wesentlich besser. |
| E | Die Unterscheidung zwischen 24. Woche und 23+4 wird sichtbar erklärt. Die zeitliche Einordnung des nächsten Meilensteins bleibt konkret. |
| F | Jede neue Woche liefert einen nachvollziehbaren Anlass zum Wiederkommen. Der Wert entsteht durch die Qualität der Inhalte, nicht durch deren künstliche Aufteilung. |

**Änderung vor Umsetzung:** Zusätzlich zu den beiden Nachbarwochen muss die Überschrift eine direkte Wochenauswahl von 4–42 öffnen. Der kleine Wochenbalken ist der erste Kandidat zum Streichen, wenn er im Test nicht verstanden wird.

Die 39 Wocheninhalte sind redaktionell erheblich wichtiger als eine weitere Illustrationsbibliothek. Ich würde für die Veröffentlichung eine medizinische Prüfung, Quellenstand und länderspezifische Vorsorgeinformationen vorsehen.

### 4. Werkzeuge → a

| Kriterium | Begründung |
|---|---|
| A | Nutzerinnen finden Funktionen nach Tätigkeit. Sie müssen nicht erst wissen, welcher Tarif die Funktion freischaltet. |
| B | Durchgehende breite Zeilen, klare Reihenfolge und wenig visuelle Reibung. |
| C | Die handlungsorientierte Sortierung unterschreitet bewusst die grafische Komplexität des Marktführers. |
| D | Keine dauerhafte linke Spalte, die für jede Übersetzung Platz reserviert. Das ist der wesentliche Vorteil gegenüber b. |
| E | Wehen und Tritte sind sofort zugänglich. Keine Schlösser an gesundheitlich wichtigen Grundfunktionen. |
| F | Plus-Funktionen stehen im relevanten Nutzungskontext. Das ist ein plausiblerer Einstieg in ein Angebot als ein separater Block gesperrter Funktionen. |

**Änderung vor Umsetzung:** Der gelbe Timerzugang muss nicht vom positiven Test bis zur Geburt gleich dominant sein. Seine visuelle Priorität darf mit dem Schwangerschaftsverlauf steigen; seine Position und Verfügbarkeit sollten stabil bleiben.

Ich würde bei „Gewicht & Blutdruck“ nach dem Öffnen zwei eindeutige Eintragsmöglichkeiten anbieten. Eine kombinierte Eingabemaske erzwingt unnötige Entscheidungen.

### 5. Ich → a

| Kriterium | Begründung |
|---|---|
| A | Errechneter Termin und die wichtigsten persönlichen Einstellungen sind unmittelbar zugänglich. |
| B | Die linksbündigen Einstellungen mit rechts stehendem aktuellem Wert lassen sich schnell überfliegen. |
| C | Ein persönliches Datum als Hauptelement wirkt eigenständig, ohne ein künstliches Profil oder Avatar zu benötigen. |
| D | Einspaltige Einstellungen sind robuster als die mehrspaltige Datenübersicht von b. |
| E | Lokale Speicherung, kostenlose Funktionen und Preise werden verständlich voneinander getrennt. |
| F | Plus nennt konkrete Leistungen und tatsächliche Zahlungszeiträume, statt mit einem abstrakten Freischaltversprechen zu werben. |

**Änderung vor Umsetzung:** „Käufe wiederherstellen“ aus Variante b übernehmen. „Schwangerschaft beenden“ muss in einen sensibel gestalteten eigenen Ablauf führen, niemals unmittelbar Daten löschen.

**Zum Abo bin ich skeptischer als das Soll:** 29,99 € jährlich gegenüber 5,99 € monatlich sind vorgegeben, aber die Jahreslaufzeit passt nicht automatisch zur zeitlich begrenzten Schwangerschaft. Der Jahresbetrag entspricht rechnerisch ungefähr fünf Monatszahlungen. Ab der sechsten Monatszahlung ist der Jahrespreis günstiger – vorausgesetzt, die Nutzerin benötigt die App tatsächlich so lange.

Daraus folgt:

- Den Jahrespreis nicht mit zwölf fiktiven Nutzungsmonaten schönrechnen.
- Beide Abrechnungsbeträge deutlich nennen.
- Sieben kostenlose Tage nur anzeigen, wenn das jeweilige Angebot für die Nutzerin verfügbar ist.
- Vor dem Abschluss Verlängerung, Preis nach der Testphase und Kündigungsweg verständlich darstellen.
- Die kostenlose Nutzbarkeit der Kernfunktionen nicht hinter einem unklaren Schließen-Knopf verstecken.

Das sind meine Produktempfehlungen; die konkreten aktuellen App-Store-Vorgaben habe ich hier nicht live geprüft. Die gezeigte Ich-Seite ist keine vollständige Kaufansicht.

### 6. Essen prüfen → b

| Kriterium | Begründung |
|---|---|
| A | Die Nutzerin beantwortet zuerst genau die Frage, von der die Empfehlung abhängt. |
| B | Es gibt mehr Bedienaufwand als bei a, aber deutlich weniger zusammenhängenden Erklärungstext vor der entscheidenden Handlung. |
| C | Eine situative Rückfrage statt eines bebilderten Artikelverzeichnisses schafft eine eigenständige Produktfunktion. |
| D | Die Antwortauswahl benötigt eine alternative vertikale Darstellung für lange Übersetzungen und große Schrift. |
| E | Die wesentliche Ungewissheit wird nicht hinter einem vermeintlich präzisen Gesamturteil versteckt. Eine unbekannte Eigenschaft bleibt unbekannt. |
| F | Die nachvollziehbare Prüfung konkreter Mahlzeiten kann ein echter Wiederkehrgrund sein. Eine schnelle, aber unzuverlässige Ampel wäre kurzfristig attraktiver und langfristig schädlicher. |

**Änderung vor Umsetzung:** Die Formulierung „Schätzung aus dem Foto, kann sich irren“ zusätzlich direkt unter die Überschrift setzen. „Unklar“ darf nicht aussehen wie die vom System bereits bestätigte Antwort; die gelbe Fläche ist deshalb erst nach aktiver Auswahl angemessen.

Die angegebenen Erkennungsstufen sind illustrative Beispieldaten. Für die Produktion müssen sie aus einem tatsächlich validierten Verfahren stammen. **„Erkennung hoch“ ist keine Aussage darüber, ob eine Speise sicher ist.**

Die Quellenverweise „BfR“ sind im Entwurf Platzhalter für die konkrete Quellenansicht des Bundesinstituts für Risikobewertung. Eine bloße Organisationsabkürzung reicht für die Veröffentlichung nicht. Jede Regel braucht eine tatsächlich geprüfte Fundstelle, einen Geltungsbereich und einen überprüfbaren Stand.

**Noch ein wesentlicher Produktkonflikt:** Das Soll verspricht gleichzeitig vollständige lokale Verarbeitung und Fotoerkennung von Tellern, Packungen sowie Speisekarten in acht Sprachen. Das ist keine kleine Zusatzfunktion. Vor einer Vermarktung als Kernversprechen muss auf den unterstützten iPhones nachgewiesen werden, welche Erkennungsqualität, Verarbeitungszeit und Sprachabdeckung lokal tatsächlich erreichbar sind. Ist das nicht belastbar möglich, würde ich zuerst eine lokale Lebensmittelsuche mit manueller Zutatenbestätigung veröffentlichen – nicht unbemerkt auf einen externen Bilderkennungsdienst wechseln.

---

**Meine Auswahl für den ersten gemeinsamen interaktiven Prototyp: 1-a · 2-a · 3-a · 4-a · 5-a · 6-b.**

Dass fünfmal a gewinnt, ist kein gestalterisches Qualitätsmerkmal. Die b-Varianten zeigen bewusst stärkere räumliche Experimente. Die meisten verlieren an nutzbarer Breite oder Bedienbarkeit. Beim Essen dagegen ist die zusätzliche Rückfrage kein überflüssiger Schritt, sondern der entscheidende Sicherheitsgewinn.
