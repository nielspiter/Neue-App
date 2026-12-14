# Gegenlesen: frage-prio-design-fangbuch-entwurf-2

Stand: 2026-12-14 22:10 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-fangbuch-entwurf-2-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-fangbuch-soll.md · geschätzte Kosten: 1.12 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Drei leichte Grundstile

**Mein Favorit ist „Peilmaß“.** Nicht wegen der Farbe, sondern wegen der Informationsgestaltung: Das Messbrett wird zum wiederkehrenden Bestandteil der Oberfläche. Damit bekommt die App eine erkennbare Identität, die sich aus der Tätigkeit des Angelns ergibt – nicht aus Fisch-Illustrationen, dekorativen Wellen oder einem weiteren Karten-Dashboard.

**Kennzeichnung der Grundlage:**

- **Sicher aus dem Auftrag:** Gestaltungsstandard, Menüstruktur, Funktionsumfang und die dokumentierten Einschränkungen des vorhandenen Produkts.
- **Aus dem Gedächtnis:** Allgemeine Gestaltungsmuster von Fishbrain und iPhone-Apps. Einen aktuellen Bildschirm-für-Bildschirm-Vergleich mit Fishbrain kann ich hier nicht verifizieren.
- **Entwurfsurteil:** Stilwahl, Hierarchie, Abstände und Empfehlungen. Keine gemessenen Usability-Ergebnisse.
- **Beispieldaten:** Fangzahlen, Uhrzeiten, Köder und persönliche Rekorde sind zusammenhängende Demonstrationsdaten, keine Marktdaten.

### Stil A – Peilmaß · Favorit

**Inspiration:** Ein präzises digitales Messinstrument, kombiniert mit der Ruhe eines modernen privaten Tagebuchs.

**Schriftpaar:** SF Pro Display und SF Pro Text; SF Pro Rounded für Messwerte.

| Merkmal | Umsetzung |
|---|---|
| Grundfläche | Kühles, fast weißes Grau |
| Akzent | Kühles Petrol-Türkis |
| Zahlen | Groß, leicht, mit klar getrennten Einheiten |
| Eigenmerkmal 1 | Feine Messskala mit tatsächlicher Fanglänge |
| Eigenmerkmal 2 | Schmale Zeitachse für Schonzeiten |
| Karten | Weiß, weitgehend ohne Schatten, einzelne feine Konturen |
| Charakter | Präzise, ruhig, hochwertig, vertrauenswürdig |

```css
:root {
  --bg:#F7F8FA;
  --card:#FFFFFF;
  --ink:#15242C;
  --sub:#6B7280;
  --line:#ECEDF0;
  --hair:#B7C9CD;
  --ac:#007C89;
  --onac:#FFFFFF;
  --ac2:#005F6C;
  --warn:#A34E12;
  --ok:#16764D;
  --tint:#E9F6F7;
  --radius:20px;
  --rule:1px solid var(--line);
  --font:-apple-system,BlinkMacSystemFont,"SF Pro Text",Arial,sans-serif;
  --font-head:-apple-system,BlinkMacSystemFont,"SF Pro Display",Arial,sans-serif;
  --font-num:ui-rounded,"SF Pro Rounded","SF Pro Display",system-ui,sans-serif;
  --pill:999px;
}
```

Das etwas dunklere Petrol ist Absicht. Das vorgeschlagene hellere Türkis funktioniert hervorragend für Diagramme, aber nicht automatisch für kleine weiße Schrift auf einem gefüllten Knopf.

### Stil B – Freiwasser

**Inspiration:** Eine luftige Sport-App, deren große freie Flächen und horizontale Linien an den Blick über einen See erinnern.

**Schriftpaar:** Manrope und Inter.

| Merkmal | Umsetzung |
|---|---|
| Grundfläche | Reinweiß |
| Akzent | Kühles Türkis mit stärkerem Blauanteil |
| Zahlen | Geometrisch, leicht, großzügig |
| Eigenmerkmal 1 | Horizontale Gewässerprofile |
| Eigenmerkmal 2 | Durchgehende Zeitlinien statt abgegrenzter Diagrammkarten |
| Karten | Selten; vor allem Fläche und Trennlinien |
| Charakter | Offen, sportlich, modern |

```css
:root {
  --bg:#FFFFFF;
  --card:#F7FAFB;
  --ink:#122632;
  --sub:#6B7280;
  --line:#ECEDF0;
  --hair:#B5CBD3;
  --ac:#007D94;
  --onac:#FFFFFF;
  --ac2:#00637A;
  --warn:#A34E12;
  --ok:#16764D;
  --tint:#E8F7FB;
  --radius:24px;
  --rule:1px solid var(--line);
  --font:"Inter",-apple-system,Arial,sans-serif;
  --font-head:"Manrope",system-ui,sans-serif;
  --font-num:"Manrope",system-ui,sans-serif;
  --pill:999px;
}
```

**Schwäche:** Ohne hervorragende Typografie und wirklich gute Gewässergrafiken droht dieser Stil in Richtung einer beliebigen Fitness-App abzurutschen.

### Stil C – Klarstand

**Inspiration:** Eine zeitgemäße, redaktionell gesetzte Datensammlung mit der Übersichtlichkeit eines professionellen Sportprotokolls.

**Schriftpaar:** Plus Jakarta Sans und Inter mit tabellarischen Ziffern.

| Merkmal | Umsetzung |
|---|---|
| Grundfläche | Weiß mit sehr hellgrauen Abschnitten |
| Akzent | Kobaltblau als ausdrücklich erlaubte Alternative |
| Zahlen | Schmaler, tabellarisch ausgerichtet |
| Eigenmerkmal 1 | Fanglisten mit gemeinsamer Zentimeterachse |
| Eigenmerkmal 2 | Kalender mit präzisen Datumsmarken |
| Karten | Wenige, enger gerundet |
| Charakter | Sachlich, schnell erfassbar, stärker auf Vielangler ausgerichtet |

```css
:root {
  --bg:#FAFAFB;
  --card:#FFFFFF;
  --ink:#192334;
  --sub:#6B7280;
  --line:#ECEDF0;
  --hair:#BBC6DA;
  --ac:#315BCB;
  --onac:#FFFFFF;
  --ac2:#2447A5;
  --warn:#A34E12;
  --ok:#16764D;
  --tint:#EDF2FF;
  --radius:16px;
  --rule:1px solid var(--line);
  --font:"Inter",-apple-system,Arial,sans-serif;
  --font-head:"Plus Jakarta Sans",system-ui,sans-serif;
  --font-num:"Inter",system-ui,sans-serif;
  --pill:999px;
}
```

**Schwäche:** Sehr gut für Auswertungen, weniger eigenständig auf dem ersten App-Store-Bild. Blau rückt außerdem unnötig nahe an die im Auftrag beschriebene Konkurrenz.

### Auswahl

| Kriterium – mein Entwurfsurteil | Peilmaß | Freiwasser | Klarstand |
|---|---|---|---|
| Eigenständigkeit | Sehr hoch | Hoch | Mittel |
| Ablesbarkeit am Wasser | Sehr hoch | Hoch | Sehr hoch |
| Glaubwürdigkeit der Messung | Sehr hoch | Hoch | Hoch |
| Eignung für acht Sprachen | Hoch | Sehr hoch | Hoch |
| Wiedererkennung im Store | Sehr hoch | Hoch | Mittel |
| Gefahr eines generischen App-Looks | Gering | Mittel | Mittel |

**Entscheidung: Peilmaß.** Der stärkste Teil des Produkts ist nicht die Anzahl der gespeicherten Fische, sondern die vorsichtige Verbindung von Erkennung, Messung und Regelprüfung. Die Oberfläche sollte genau das ausstrahlen.

---

## 2. Vierzehn statische HTML-Entwürfe im Stil „Peilmaß“

### Verbindliche Entscheidungen für alle Varianten

1. **Kein „Darf mit“ als uneingeschränkte Erlaubnis.** Hier widerspricht der kurze Auftrag dem ausführlichen Soll. Das ausführliche Soll gewinnt: ein begründetes Tabellenergebnis, keine vermeintliche rechtliche Freigabe.
2. **Keine erfundenen Landesregeln.** Für die Ergebnisbeispiele nutze ich das im Auftrag ausdrücklich genannte hessische Entnahmefenster für Hecht. Eine dort nicht konkret belegte Schonzeit wird nicht ergänzt.
3. **Keine erfundenen KI-Prozentwerte.** „Gut erkennbar“ beziehungsweise „Art bestätigen“ ist glaubwürdiger als scheinpräzise 97 % ohne Kalibrierungsnachweis.
4. **Ein Hauptknopf.** Auf Heute ist es „Fang eintragen“, im Ergebnis die nächste erforderliche Handlung, sonst der Fang-Mittelknopf.
5. **Fangbuch und Statistik sind keine zusätzlichen Hauptreiter.** Beide sind von Heute beziehungsweise Ich erreichbar.
6. **Keine externen Ressourcen.** Die Fischdarstellungen sind eigens gezeichnete Inline-SVG-Fotoplatzhalter. Echte Fangfotos müssen im Produkt aus den vorhandenen Demo-Ressourcen kommen. Die Illustrationen sind ausdrücklich keine Empfehlung, echte Ergebnisfotos zu ersetzen.

Für die folgenden Blöcke gelten die CSS-Variablen von **Stil A**.

Die sechs Vergleichsachsen interpretiere ich mangels einer mitgelieferten vollständigen Fishbrain-Prüfmatrix als **Einstieg, Hauptinhalt, Informationshierarchie, Navigation, Hauptaktion und grafisches Leitmotiv**. Die Unterschiede werden bewusst auf mindestens drei dieser Achsen angelegt. Das ist ein konstruktiver Designvergleich, keine verifizierte Konkurrenzprüfung.

### 1-a Tagesmaß: Statt eines Gemeinschaftsfeeds stehen der aktuelle Angelplatz, eine Schonzeitachse und die tatsächlich gemessenen Tagesfänge im Mittelpunkt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:56px 24px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:15px;color:var(--sub)">
      <span>Montag, 14. Dezember</span>
      <span style="color:var(--ac);font-weight:600">Fangbuch ›</span>
    </div>
    <div style="font:600 34px var(--font-head);margin:16px 0 18px">Heute</div>
    <div style="background:var(--card);border:var(--rule);border-radius:var(--radius);padding:18px 20px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <div style="font:600 25px var(--font-head)">Ammersee</div>
        <span style="color:var(--ac);font-size:15px">Ändern</span>
      </div>
      <div style="color:var(--sub);font-size:15px;margin-top:5px">Bayern · Gummifisch 12 cm</div>
      <svg viewBox="0 0 300 26" style="width:100%;height:26px;margin-top:12px;display:block" fill="none" stroke="var(--ac)" stroke-width="1.3">
        <path d="M0 10 Q25 3 50 10 T100 10 T150 10 T200 10 T250 10 T300 10"/>
        <path d="M0 19 Q25 12 50 19 T100 19 T150 19 T200 19 T250 19 T300 19" opacity=".35"/>
      </svg>
    </div>
    <div style="margin:23px 0 10px;display:flex;justify-content:space-between;align-items:center">
      <span style="font:600 20px var(--font-head)">Schonzeit heute</span>
      <span style="color:var(--ac);font-size:15px">Kalender ›</span>
    </div>
    <div style="background:var(--card);border-radius:var(--radius);padding:16px 18px;border:var(--rule)">
      <div style="display:flex;justify-content:space-between;font-size:16px">
        <span>Aal</span><span style="color:var(--warn);font-weight:600">Je nach Gewässer</span>
      </div>
      <svg viewBox="0 0 300 30" style="width:100%;height:30px;display:block;margin:8px 0 2px">
        <path d="M2 15H298" stroke="var(--line)" stroke-width="5"/>
        <path d="M2 15H298" stroke="var(--warn)" stroke-width="3" opacity=".65"/>
        <path d="M2 9V21M102 9V21M199 9V21M298 9V21" stroke="var(--hair)"/>
        <path d="M243 2V28" stroke="var(--ink)" stroke-width="1.5"/>
      </svg>
      <div style="display:flex;justify-content:space-between;color:var(--sub);font-size:13px">
        <span>1. Okt.</span><span>Heute</span><span>31. Dez.</span>
      </div>
      <div style="font-size:12px;color:var(--sub);margin-top:10px">Bayern · AVBayFiG · Stand 28.11.2026</div>
    </div>
    <div style="margin:24px 0 10px;display:flex;justify-content:space-between;align-items:center">
      <span style="font:600 20px var(--font-head)">2 Fänge heute</span>
      <span style="color:var(--ac);font-size:15px">Statistik ›</span>
    </div>
    <div style="padding:0 4px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <span>Hecht <span style="color:var(--sub);font-size:14px">· 07:12</span></span>
        <span style="font:400 24px var(--font-num)">64 cm</span>
      </div>
      <svg viewBox="0 0 334 20" style="width:100%;height:20px;display:block;margin:3px 0 12px" fill="none">
        <path d="M0 12H334M1 4V17M42 8V17M83 4V17M125 8V17M167 4V17M209 8V17M250 4V17M292 8V17M333 4V17" stroke="var(--hair)"/>
        <path d="M0 12H267" stroke="var(--ac)" stroke-width="3"/>
        <path d="M267 1V19" stroke="var(--ac)" stroke-width="2"/>
      </svg>
      <div style="display:flex;justify-content:space-between;align-items:center">
        <span>Flussbarsch <span style="color:var(--sub);font-size:14px">· 08:26</span></span>
        <span style="font:400 24px var(--font-num)">28 cm</span>
      </div>
      <svg viewBox="0 0 334 20" style="width:100%;height:20px;display:block;margin-top:3px">
        <path d="M0 12H334M1 4V17M42 8V17M83 4V17M125 8V17M167 4V17M209 8V17M250 4V17M292 8V17M333 4V17" stroke="var(--hair)"/>
        <path d="M0 12H117" stroke="var(--ac)" stroke-width="3"/>
        <path d="M117 1V19" stroke="var(--ac)" stroke-width="2"/>
      </svg>
    </div>
  </div>
  <div style="position:absolute;bottom:107px;left:24px;right:24px;background:var(--ac);color:var(--onac);border-radius:var(--pill);text-align:center;padding:16px;font-size:18px;font-weight:600">Fang eintragen</div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:88px;box-sizing:border-box;padding-bottom:15px;background:var(--card);border-top:var(--rule);display:flex;justify-content:space-evenly;align-items:center;font-size:14px;color:var(--sub)">
    <span style="color:var(--ac);font-weight:600">Heute</span><span>Gewässer</span>
    <span style="text-align:center;color:var(--ink)"><svg viewBox="0 0 24 20" style="width:24px;height:20px;display:block;margin:0 auto 3px" fill="none" stroke="var(--ink)" stroke-width="1.5"><path d="M2 5H7L9 2H15L17 5H22V18H2Z"/><circle cx="12" cy="11" r="4"/></svg>Fang</span>
    <span>Beißzeit</span><span>Ich</span>
  </nav>
</div>
```

### 1-b Tagesprofil: Ein gemeinsames Messbrett zeigt die persönliche Tagesausbeute vor der Gewässerauswahl, der Regelprüfung und dem Kameraeinstieg.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:56px 24px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <span style="font:600 32px var(--font-head)">Heute</span>
      <span style="color:var(--sub);font-size:15px">Mo., 14. Dezember</span>
    </div>
    <div style="margin-top:27px;background:var(--card);border:var(--rule);border-radius:var(--radius);padding:20px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <div style="font:300 52px var(--font-num)">2 <span style="font:500 22px var(--font-head)">Fänge</span></div>
        <span style="color:var(--ac);font-size:15px">Fangbuch ›</span>
      </div>
      <div style="font-size:15px;color:var(--sub);margin-top:4px">Beide selbst gemessen</div>
      <svg viewBox="0 0 300 134" style="display:block;width:100%;margin:15px 0 3px;font-family:var(--font-num);font-size:12px">
        <g fill="var(--sub)"><text x="0" y="13">0</text><text x="68" y="13">20</text><text x="143" y="13">40</text><text x="218" y="13">60</text><text x="274" y="13">80 cm</text></g>
        <path d="M1 27H299M1 18V33M38 23V32M75 18V33M112 23V32M150 18V33M188 23V32M225 18V33M262 23V32M299 18V33" stroke="var(--hair)" fill="none"/>
        <path d="M1 49H240M1 99H105" stroke="var(--ac)" stroke-width="3"/>
        <path d="M240 40V58M105 90V108" stroke="var(--ac)" stroke-width="2"/>
        <g fill="var(--ink)" font-size="15"><text x="0" y="73">Hecht</text><text x="299" y="73" text-anchor="end">64 cm</text><text x="0" y="124">Flussbarsch</text><text x="299" y="124" text-anchor="end">28 cm</text></g>
      </svg>
    </div>
    <div style="margin:22px 0 4px;font:600 19px var(--font-head)">Am Wasser</div>
    <div style="display:flex;justify-content:space-between;padding:15px 0;border-bottom:var(--rule);font-size:16px">
      <span style="color:var(--sub)">Gewässer</span><span>Ammersee <span style="color:var(--ac)">›</span></span>
    </div>
    <div style="display:flex;justify-content:space-between;padding:15px 0;font-size:16px">
      <span style="color:var(--sub)">Köder</span><span>Gummifisch 12 cm <span style="color:var(--ac)">›</span></span>
    </div>
    <div style="margin-top:15px;font:600 19px var(--font-head)">Schonzeit heute</div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin:13px 0;font-size:16px">
      <span>Aal · Bayern</span><span style="color:var(--warn);font-weight:600">Je nach Gewässer</span>
    </div>
    <svg viewBox="0 0 342 22" style="width:100%;height:22px;display:block">
      <path d="M1 11H341" stroke="var(--hair)"/>
      <path d="M1 11H341" stroke="var(--warn)" stroke-width="3" opacity=".6"/>
      <path d="M1 5V17M116 5V17M227 5V17M341 5V17" stroke="var(--hair)"/>
      <path d="M278 0V22" stroke="var(--ink)" stroke-width="2"/>
    </svg>
    <div style="display:flex;justify-content:space-between;color:var(--sub);font-size:13px">
      <span>1. Okt.</span><span>1. Nov.</span><span>1. Dez.</span><span>31. Dez.</span>
    </div>
    <div style="font-size:12px;color:var(--sub);margin-top:10px">AVBayFiG · Stand 28.11.2026 · Kalender ›</div>
  </div>
  <div style="position:absolute;bottom:107px;left:24px;right:24px;background:var(--ac);color:var(--onac);border-radius:var(--pill);text-align:center;padding:16px;font-size:18px;font-weight:600">Fang eintragen</div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:88px;box-sizing:border-box;padding-bottom:15px;background:var(--card);border-top:var(--rule);display:flex;justify-content:space-evenly;align-items:center;font-size:14px;color:var(--sub)">
    <span style="color:var(--ac);font-weight:600">Heute</span><span>Gewässer</span>
    <span style="text-align:center;color:var(--ink)"><svg viewBox="0 0 24 20" style="width:24px;height:20px;display:block;margin:0 auto 3px" fill="none" stroke="var(--ink)" stroke-width="1.5"><path d="M2 5H7L9 2H15L17 5H22V18H2Z"/><circle cx="12" cy="11" r="4"/></svg>Fang</span>
    <span>Beißzeit</span><span>Ich</span>
  </nav>
</div>
```

### 2-a Grenzlinie: Das vorsichtige Urteil kommt vor dem Foto, die geschätzte Länge wird direkt gegen das Entnahmefenster gelegt und Nachmessen ersetzt die soziale Veröffentlichung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 24px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:16px">
      <span style="color:var(--ac)">‹ Zurück</span><span style="font-weight:600">Fang prüfen</span><span style="color:var(--ac)">Speichern</span>
    </div>
    <div style="margin-top:26px;color:var(--warn);font:600 28px var(--font-head)">Bitte nachmessen</div>
    <div style="font-size:16px;line-height:22px;margin-top:7px">Die Schätzung liegt auf beiden Seiten der 50-cm-Grenze.</div>
    <div style="background:var(--card);border:var(--rule);border-radius:var(--radius);margin-top:18px;padding:18px">
      <div style="display:flex;align-items:baseline;justify-content:space-between">
        <span style="font:300 46px var(--font-num);letter-spacing:-1px">48–54 <span style="font-size:23px">cm</span></span>
        <span style="font-size:14px;color:var(--sub)">geschätzt</span>
      </div>
      <svg viewBox="0 0 304 87" style="width:100%;display:block;font:12px var(--font-num);margin:5px 0 4px">
        <path d="M2 36H302M2 28V44M17 32V42M32 32V42M47 32V42M62 32V42M77 28V44M92 32V42M107 32V42M122 32V42M137 32V42M152 28V44M167 32V42M182 32V42M197 32V42M212 32V42M227 28V44M242 32V42M257 32V42M272 32V42M287 32V42M302 28V44" stroke="var(--hair)" fill="none"/>
        <path d="M122 21H212" stroke="var(--ac)" stroke-width="5"/>
        <path d="M122 15V27M212 15V27" stroke="var(--ac)" stroke-width="2"/>
        <path d="M152 3V64" stroke="var(--warn)" stroke-width="1.7"/>
        <g fill="var(--sub)"><text x="2" y="58">40</text><text x="70" y="58">45</text><text x="220" y="58">55</text><text x="302" y="58" text-anchor="end">60 cm</text></g>
        <text x="152" y="80" fill="var(--warn)" text-anchor="middle" font-size="14">50 cm · Untergrenze</text>
      </svg>
      <div style="border-top:var(--rule);padding-top:12px;font-size:15px;display:flex;justify-content:space-between">
        <span>Entnahmefenster</span><span style="font-weight:600">50–90 cm</span>
      </div>
    </div>
    <div style="display:flex;align-items:center;gap:16px;margin:18px 0">
      <div style="width:122px;height:86px;background:var(--tint);border-radius:var(--radius);overflow:hidden;flex-shrink:0">
        <svg viewBox="0 0 160 112" style="width:100%;height:100%" fill="none" stroke="var(--ac2)" stroke-width="1.3" stroke-linejoin="round">
          <path d="M9 52L30 43Q58 32 107 41L129 48L150 34L144 54L151 73L128 61Q83 78 41 65L19 61L9 58Z" fill="var(--card)"/>
          <path d="M86 38L102 25L111 42M91 68L105 82L113 65M46 60L60 77L67 64M11 57L31 55M36 43Q46 54 36 64M48 44Q90 47 128 53"/>
          <circle cx="28" cy="49" r="2.5" fill="var(--ac2)"/>
          <path d="M54 51L61 49M69 55L76 53M86 49L93 47M101 56L108 54M58 61L65 59M81 63L88 61" stroke="var(--ac)"/>
          <path d="M8 93H152M8 86V98M26 90V98M44 86V98M62 90V98M80 86V98M98 90V98M116 86V98M134 90V98M152 86V98" stroke="var(--hair)"/>
        </svg>
      </div>
      <div>
        <div style="font:600 23px var(--font-head)">Hecht</div>
        <div style="font-size:14px;color:var(--sub);margin:4px 0">Gut erkennbar · bestätigt</div>
        <div style="font-size:15px;color:var(--ac)">Art ändern ›</div>
      </div>
    </div>
    <div style="border-top:var(--rule);padding-top:15px;font-size:15px;line-height:22px">
      <div style="display:flex;justify-content:space-between"><span>Edersee · Hessen</span><span style="color:var(--ac)">Ändern</span></div>
      <div style="margin-top:6px;color:var(--warn);font-weight:600">Schonzeit noch selbst prüfen.</div>
      <div style="font-size:13px;color:var(--sub);line-height:18px;margin-top:8px">HFischV §§ 1–2 · Stand 28.11.2026<br>Vereins- und Gewässerregeln können strenger sein. Bitte selbst prüfen. Ohne Gewähr.</div>
    </div>
  </div>
  <div style="position:absolute;left:24px;right:24px;bottom:53px;background:var(--ac);color:var(--onac);border-radius:var(--pill);padding:17px;text-align:center;font-weight:600;font-size:18px">Messwert eintragen</div>
  <div style="position:absolute;bottom:23px;width:100%;text-align:center;color:var(--sub);font-size:13px">Ohne Messwert bleibt das Ergebnis offen.</div>
</div>
```

### 2-b Fangansicht: Das eigene Fangfoto und die überprüfbare Artbestimmung bilden eine zusammenhängende Messfläche mit anschließendem Regelvergleich statt eines teilbaren Beitrags.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 24px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:16px">
      <span style="color:var(--ac)">Schließen</span><span style="font-weight:600">Fang</span><span style="color:var(--ac)">Speichern</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin:23px 0 13px">
      <span style="font:600 25px var(--font-head);color:var(--warn)">Noch offen</span>
      <span style="font-size:15px">Bitte nachmessen</span>
    </div>
    <div style="height:181px;background:var(--tint);border-radius:var(--radius);overflow:hidden">
      <svg viewBox="0 0 342 181" style="width:100%;height:100%" fill="none" stroke="var(--ac2)" stroke-width="1.5" stroke-linejoin="round">
        <path d="M20 75L52 61Q101 41 209 51Q238 53 274 67L319 37L309 77L321 114L273 90Q208 112 117 106Q67 102 42 91L19 87Z" fill="var(--card)"/>
        <path d="M184 49L213 24L232 56M190 104L218 128L237 98M90 91L122 121L138 101M20 84L69 78M75 57Q97 77 76 99M88 62Q167 75 274 79"/>
        <circle cx="57" cy="69" r="5" fill="var(--ac2)"/>
        <path d="M313 50L290 73M313 103L290 83M116 68L130 64M143 79L156 75M177 65L190 61M204 83L219 79M106 89L119 85M159 92L173 88M231 69L245 66M244 88L254 85" stroke="var(--ac)" stroke-width="2"/>
        <path d="M20 148H322M20 137V156M50 142V156M80 137V156M110 142V156M140 137V156M171 142V156M201 137V156M231 142V156M261 137V156M291 142V156M322 137V156" stroke="var(--hair)"/>
        <g stroke="none" fill="var(--sub)" style="font:12px var(--font-num)"><text x="20" y="173">0</text><text x="130" y="173">20</text><text x="251" y="173">40</text><text x="322" y="173" text-anchor="end">50</text></g>
      </svg>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:18px">
      <span style="font:600 26px var(--font-head)">Hecht</span><span style="color:var(--ac);font-size:15px">Art ändern ›</span>
    </div>
    <div style="font-size:15px;color:var(--sub);line-height:21px;margin-top:4px">Gut erkennbar · Art bestätigt<br>Langes Maul, Rückenflosse weit hinten.</div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:17px;border-bottom:var(--rule);padding-bottom:12px">
      <span style="font:300 45px var(--font-num)">48–54 <span style="font-size:23px">cm</span></span><span style="font-size:14px;color:var(--sub)">geschätzt</span>
    </div>
    <div style="font-size:16px;padding:15px 0;line-height:25px">
      <div style="display:flex;justify-content:space-between"><span>Edersee · Hessen</span><span style="color:var(--ac)">Ändern</span></div>
      <div style="display:flex;justify-content:space-between"><span>Entnahmefenster</span><span style="font-weight:600">50–90 cm</span></div>
      <div style="display:flex;justify-content:space-between"><span>Schonzeit</span><span style="color:var(--warn)">Selbst prüfen</span></div>
    </div>
    <div style="font-size:15px;line-height:21px">Die geschätzte Länge kann unter 50 cm liegen. Erst am Messbrett nachmessen.</div>
    <div style="font-size:13px;color:var(--sub);line-height:18px;margin-top:13px">HFischV §§ 1–2 · Stand 28.11.2026<br>Vereins- und Gewässerregeln können strenger sein. Bitte selbst prüfen. Ohne Gewähr.</div>
  </div>
  <div style="position:absolute;bottom:53px;left:24px;right:24px;background:var(--ac);color:var(--onac);border-radius:var(--pill);text-align:center;padding:17px;font-weight:600;font-size:18px">Selbst nachmessen</div>
  <div style="position:absolute;bottom:23px;width:100%;text-align:center;color:var(--sub);font-size:13px">Speichern ist auch ohne Messwert möglich.</div>
</div>
```

**Zum Ergebnisbildschirm:** Die Menüleiste ist hier absichtlich ausgeblendet. Das Ergebnis ist ein vorübergehender Prüfvorgang, kein sechster Hauptbereich. Eine ständig sichtbare zweite Fangaktion würde vom dringendsten nächsten Schritt ablenken.

### 3-a Gewässerregister: Eine private, nach eigenen Fängen geordnete Gewässerliste ersetzt die öffentliche Karte, Ortsentdeckung und Gemeinschaftsbeiträge.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:56px 24px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <span style="font:600 32px var(--font-head)">Gewässer</span><span style="font-size:16px;color:var(--ac)">Anlegen</span>
    </div>
    <div style="margin-top:10px;color:var(--sub);font-size:16px">3 Gewässer · 36 eigene Fänge</div>
    <div style="display:flex;align-items:center;gap:12px;background:var(--card);border:var(--rule);border-radius:var(--pill);padding:14px 17px;margin:23px 0;font-size:16px;color:var(--sub)">
      <svg viewBox="0 0 20 20" style="width:19px;height:19px" stroke="var(--sub)" fill="none" stroke-width="1.6"><circle cx="8" cy="8" r="6"/><path d="M13 13L19 19"/></svg>
      Gewässer suchen
    </div>
    <div style="background:var(--card);border-radius:var(--radius);border:var(--rule);padding:0 18px">
      <div style="padding:19px 0;border-bottom:var(--rule)">
        <div style="display:flex;justify-content:space-between;align-items:center">
          <span style="font:600 21px var(--font-head)">Ammersee</span>
          <span style="font:400 28px var(--font-num)">18</span>
        </div>
        <div style="margin:6px 0 12px;font-size:15px;color:var(--sub)">Bayern · 3 Arten</div>
        <svg viewBox="0 0 304 16" style="width:100%;height:16px;display:block" fill="none">
          <path d="M0 8H304" stroke="var(--line)" stroke-width="3"/>
          <path d="M0 8H274" stroke="var(--ac)" stroke-width="3"/>
          <path d="M76 4V12M152 4V12M228 4V12M303 4V12" stroke="var(--hair)"/>
        </svg>
        <div style="font-size:15px;margin-top:8px">Bester Köder: Gummifisch 12 cm</div>
      </div>
      <div style="padding:19px 0;border-bottom:var(--rule)">
        <div style="display:flex;justify-content:space-between;align-items:center">
          <span style="font:600 21px var(--font-head)">Starnberger See</span>
          <span style="font:400 28px var(--font-num)">12</span>
        </div>
        <div style="margin:6px 0 12px;font-size:15px;color:var(--sub)">Bayern · 3 Arten</div>
        <svg viewBox="0 0 304 16" style="width:100%;height:16px;display:block" fill="none">
          <path d="M0 8H304" stroke="var(--line)" stroke-width="3"/>
          <path d="M0 8H182" stroke="var(--ac)" stroke-width="3"/>
          <path d="M76 4V12M152 4V12M228 4V12M303 4V12" stroke="var(--hair)"/>
        </svg>
        <div style="font-size:15px;margin-top:8px">Bester Köder: Spinner</div>
      </div>
      <div style="padding:19px 0">
        <div style="display:flex;justify-content:space-between;align-items:center">
          <span style="font:600 21px var(--font-head)">Edersee</span>
          <span style="font:400 28px var(--font-num)">6</span>
        </div>
        <div style="margin:6px 0 12px;font-size:15px;color:var(--sub)">Hessen · 2 Arten</div>
        <svg viewBox="0 0 304 16" style="width:100%;height:16px;display:block" fill="none">
          <path d="M0 8H304" stroke="var(--line)" stroke-width="3"/>
          <path d="M0 8H91" stroke="var(--ac)" stroke-width="3"/>
          <path d="M76 4V12M152 4V12M228 4V12M303 4V12" stroke="var(--hair)"/>
        </svg>
        <div style="font-size:15px;margin-top:8px">Bester Köder: Wobbler</div>
      </div>
    </div>
    <div style="display:flex;align-items:center;gap:10px;color:var(--sub);font-size:14px;line-height:20px;margin-top:23px">
      <svg viewBox="0 0 20 24" style="width:19px;height:23px;flex-shrink:0" stroke="var(--sub)" stroke-width="1.5" fill="none"><path d="M5 10V7C5 0 15 0 15 7V10M3 10H17V22H3ZM10 14V18"/></svg>
      Deine Gewässerliste bleibt auf diesem iPhone.
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:88px;box-sizing:border-box;padding-bottom:15px;background:var(--card);border-top:var(--rule);display:flex;justify-content:space-evenly;align-items:center;font-size:14px;color:var(--sub)">
    <span>Heute</span><span style="color:var(--ac);font-weight:600">Gewässer</span>
    <span style="background:var(--ac);color:var(--onac);border-radius:var(--pill);padding:12px 16px;font-weight:600">Fang</span>
    <span>Beißzeit</span><span>Ich</span>
  </nav>
</div>
```

### 3-b Stammgewässer: Das häufigste eigene Gewässer öffnet sich als persönliches Fangprofil mit Artenverteilung und Köderauswertung vor den übrigen privaten Plätzen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:56px 24px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <span style="font:600 32px var(--font-head)">Gewässer</span>
      <span style="font-size:16px;color:var(--ac)">Anlegen</span>
    </div>
    <div style="margin-top:24px;background:var(--card);border:var(--rule);border-radius:var(--radius);overflow:hidden">
      <div style="padding:20px 20px 0">
        <div style="display:flex;justify-content:space-between;align-items:baseline">
          <span style="font:600 25px var(--font-head)">Ammersee</span><span style="font-size:15px;color:var(--ac)">Öffnen ›</span>
        </div>
        <div style="color:var(--sub);font-size:15px;margin-top:5px">Bayern · Zuletzt heute</div>
      </div>
      <svg viewBox="0 0 342 75" style="display:block;width:100%;height:75px;margin-top:9px" stroke="var(--ac)" fill="none" stroke-width="1.2">
        <path d="M0 38Q45 6 83 27T161 29T248 23T342 33" opacity=".35"/>
        <path d="M0 46Q45 14 83 35T161 37T248 31T342 41" opacity=".55"/>
        <path d="M0 54Q45 22 83 43T161 45T248 39T342 49"/>
        <path d="M0 62Q45 30 83 51T161 53T248 47T342 57" opacity=".35"/>
      </svg>
      <div style="display:flex;align-items:baseline;gap:12px;padding:0 20px 14px">
        <span style="font:300 48px var(--font-num)">18</span>
        <span style="font-size:17px">Fänge aus 3 Arten</span>
      </div>
      <div style="margin:0 20px;border-top:var(--rule);padding:14px 0;font-size:15px;line-height:25px">
        <div style="display:flex;justify-content:space-between"><span>Hecht</span><span>8</span></div>
        <div style="display:flex;justify-content:space-between"><span>Flussbarsch</span><span>6</span></div>
        <div style="display:flex;justify-content:space-between"><span>Zander</span><span>4</span></div>
      </div>
      <div style="margin:0 20px;border-top:var(--rule);padding:15px 0 19px;font-size:15px">
        <div style="color:var(--sub);margin-bottom:5px">Bester Köder</div>
        <div style="display:flex;justify-content:space-between;align-items:center">
          <span style="font-weight:600">Gummifisch 12 cm</span><span>9 Fänge</span>
        </div>
      </div>
    </div>
    <div style="font:600 19px var(--font-head);margin:23px 0 4px">Weitere Gewässer</div>
    <div style="border-bottom:var(--rule);padding:14px 0">
      <div style="display:flex;justify-content:space-between;align-items:center;font-size:17px">
        <span style="font-weight:600">Starnberger See</span><span>12 Fänge ›</span>
      </div>
      <div style="font-size:14px;color:var(--sub);margin-top:6px">3 Arten · Bester Köder: Spinner</div>
    </div>
    <div style="padding:14px 0">
      <div style="display:flex;justify-content:space-between;align-items:center;font-size:17px">
        <span style="font-weight:600">Edersee</span><span>6 Fänge ›</span>
      </div>
      <div style="font-size:14px;color:var(--sub);margin-top:6px">2 Arten · Bester Köder: Wobbler</div>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:88px;box-sizing:border-box;padding-bottom:15px;background:var(--card);border-top:var(--rule);display:flex;justify-content:space-evenly;align-items:center;font-size:14px;color:var(--sub)">
    <span>Heute</span><span style="color:var(--ac);font-weight:600">Gewässer</span>
    <span style="background:var(--ac);color:var(--onac);border-radius:var(--pill);padding:12px 16px;font-weight:600">Fang</span>
    <span>Beißzeit</span><span>Ich</span>
  </nav>
</div>
```

### 4-a Fangchronik: Zeitlich gruppierte private Einträge, eine direkte Artensuche und offen ausgewiesene Messunsicherheit ersetzen Foto-Feed, Reaktionen und öffentliche Fangorte.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 24px 0">
    <div style="display:flex;justify-content:space-between;font-size:16px;color:var(--ac)">
      <span>‹ Heute</span><span>Statistik ›</span>
    </div>
    <div style="display:flex;align-items:baseline;justify-content:space-between;margin-top:18px">
      <span style="font:600 32px var(--font-head)">Fangbuch</span><span style="color:var(--sub);font-size:15px">36 Fänge</span>
    </div>
    <div style="display:flex;gap:12px;align-items:center;background:var(--card);border:var(--rule);border-radius:var(--pill);padding:14px 17px;margin-top:19px;font-size:16px;color:var(--sub)">
      <svg viewBox="0 0 20 20" style="width:19px;height:19px" fill="none" stroke="var(--sub)" stroke-width="1.5"><circle cx="8" cy="8" r="6"/><path d="M13 13L19 19"/></svg>
      Art, Gewässer oder Köder
    </div>
    <div style="display:flex;align-items:center;gap:20px;margin:19px 0 25px;font-size:15px">
      <span style="color:var(--ac);font-weight:600;border-bottom:2px solid var(--ac);padding-bottom:7px">Alle</span>
      <span style="padding-bottom:7px">Hecht</span><span style="padding-bottom:7px">Barsch</span><span style="padding-bottom:7px">Zander</span><span style="color:var(--ac);padding-bottom:7px">Mehr ›</span>
    </div>
    <div style="font:600 19px var(--font-head);margin-bottom:11px">Heute, 14. Dezember</div>
    <div style="background:var(--card);border:var(--rule);border-radius:var(--radius);padding:0 16px">
      <div style="display:flex;align-items:center;gap:13px;padding:17px 0;border-bottom:var(--rule)">
        <span style="font:400 14px var(--font-num);color:var(--sub)">08:26</span>
        <div style="flex:1">
          <div style="font-weight:600;font-size:17px">Flussbarsch</div>
          <div style="color:var(--sub);font-size:14px;margin-top:5px">Ammersee · Spinner</div>
        </div>
        <span style="font:400 21px var(--font-num)">28 cm</span>
      </div>
      <div style="display:flex;align-items:center;gap:13px;padding:17px 0">
        <span style="font:400 14px var(--font-num);color:var(--sub)">07:12</span>
        <div style="flex:1">
          <div style="font-weight:600;font-size:17px">Hecht</div>
          <div style="color:var(--sub);font-size:14px;margin-top:5px">Ammersee</div>
        </div>
        <span style="font:400 21px var(--font-num)">64 cm</span>
      </div>
    </div>
    <div style="font:600 19px var(--font-head);margin:24px 0 11px">Sonntag, 13. Dezember</div>
    <div style="background:var(--card);border:var(--rule);border-radius:var(--radius);padding:0 16px">
      <div style="display:flex;align-items:center;gap:13px;padding:17px 0;border-bottom:var(--rule)">
        <span style="font:400 14px var(--font-num);color:var(--sub)">18:24</span>
        <div style="flex:1">
          <div style="font-weight:600;font-size:17px">Zander</div>
          <div style="color:var(--sub);font-size:14px;margin-top:5px">Starnberger See</div>
        </div>
        <span style="font:400 21px var(--font-num)">59 cm</span>
      </div>
      <div style="padding:16px 0">
        <div style="display:flex;justify-content:space-between;align-items:center">
          <span style="font-size:14px;color:var(--sub)">16:10</span>
          <span style="font-size:16px;font-weight:600">Art nicht bestätigt</span>
        </div>
        <div style="display:flex;justify-content:space-between;margin-top:7px;font-size:14px;color:var(--sub)">
          <span>Starnberger See</span><span>31–35 cm · geschätzt</span>
        </div>
      </div>
    </div>
    <div style="font-size:15px;color:var(--ac);margin-top:22px">Alle Einträge durchsuchen ›</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:88px;box-sizing:border-box;padding-bottom:15px;background:var(--card);border-top:var(--rule);display:flex;justify-content:space-evenly;align-items:center;font-size:14px;color:var(--sub)">
    <span style="color:var(--ac);font-weight:600">Heute</span><span>Gewässer</span>
    <span style="background:var(--ac);color:var(--onac);border-radius:var(--pill);padding:12px 16px;font-weight:600">Fang</span>
    <span>Beißzeit</span><span>Ich</span>
  </nav>
</div>
```

### 4-b Längenjournal: Eine gemeinsame Zentimeterachse macht die eigene Fanghistorie vergleichbar, während Tagesgliederung und Schätzbereiche die üblichen Beitragskarten ersetzen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 24px 0">
    <div style="display:flex;justify-content:space-between;color:var(--ac);font-size:16px"><span>‹ Heute</span><span>Statistik ›</span></div>
    <div style="font:600 32px var(--font-head);margin:18px 0">Fangbuch</div>
    <div style="display:flex;gap:10px;align-items:center">
      <div style="display:flex;flex:1;gap:10px;align-items:center;background:var(--card);border:var(--rule);border-radius:var(--pill);padding:13px 15px;color:var(--sub);font-size:15px">
        <svg viewBox="0 0 20 20" style="width:18px;height:18px" fill="none" stroke="var(--sub)" stroke-width="1.5"><circle cx="8" cy="8" r="6"/><path d="M13 13L19 19"/></svg>
        Suchen
      </div>
      <div style="font-size:15px;color:var(--ac);border:var(--rule);border-radius:var(--pill);background:var(--card);padding:13px 16px">Alle Arten ⌄</div>
    </div>
    <div style="margin-top:24px;font-size:15px;color:var(--sub);display:flex;justify-content:space-between">
      <span>36 eigene Fänge</span><span>Länge in cm</span>
    </div>
    <svg viewBox="0 0 342 40" style="width:100%;height:40px;display:block;margin-top:8px;font:12px var(--font-num)">
      <path d="M1 28H341M1 20V34M43 24V34M86 20V34M128 24V34M171 20V34M214 24V34M256 20V34M299 24V34M341 20V34" stroke="var(--hair)"/>
      <g fill="var(--sub)"><text x="0" y="13">0</text><text x="78" y="13">20</text><text x="163" y="13">40</text><text x="248" y="13">60</text><text x="342" y="13" text-anchor="end">80</text></g>
    </svg>
    <div style="font:600 19px var(--font-head);margin:16px 0">Heute</div>
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <span style="font-size:17px;font-weight:600">Flussbarsch</span><span style="font:400 22px var(--font-num)">28 cm</span>
    </div>
    <svg viewBox="0 0 342 16" style="width:100%;height:16px;display:block">
      <path d="M1 8H341" stroke="var(--line)" stroke-width="3"/>
      <path d="M1 8H120M120 1V15" stroke="var(--ac)" stroke-width="2.5"/>
    </svg>
    <div style="font-size:14px;color:var(--sub)">08:26 · Ammersee · Spinner</div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:17px">
      <span style="font-size:17px;font-weight:600">Hecht</span><span style="font:400 22px var(--font-num)">64 cm</span>
    </div>
    <svg viewBox="0 0 342 16" style="width:100%;height:16px;display:block">
      <path d="M1 8H341" stroke="var(--line)" stroke-width="3"/>
      <path d="M1 8H273M273 1V15" stroke="var(--ac)" stroke-width="2.5"/>
    </svg>
    <div style="font-size:14px;color:var(--sub)">07:12 · Ammersee · Gummifisch 12 cm</div>
    <div style="font:600 19px var(--font-head);margin:25px 0 16px;border-top:var(--rule);padding-top:18px">13. Dezember</div>
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <span style="font-size:17px;font-weight:600">Zander</span><span style="font:400 22px var(--font-num)">59 cm</span>
    </div>
    <svg viewBox="0 0 342 16" style="width:100%;height:16px;display:block">
      <path d="M1 8H341" stroke="var(--line)" stroke-width="3"/>
      <path d="M1 8H252M252 1V15" stroke="var(--ac)" stroke-width="2.5"/>
    </svg>
    <div style="font-size:14px;color:var(--sub)">18:24 · Starnberger See</div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:18px">
      <span style="font-size:16px;font-weight:600">Art nicht bestätigt</span><span style="font:400 18px var(--font-num)">31–35 cm</span>
    </div>
    <svg viewBox="0 0 342 16" style="width:100%;height:16px;display:block">
      <path d="M1 8H341" stroke="var(--line)" stroke-width="3"/>
      <path d="M133 8H150M133 1V15M150 1V15" stroke="var(--sub)" stroke-width="2"/>
    </svg>
    <div style="font-size:14px;color:var(--sub)">16:10 · Starnberger See · geschätzt</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:88px;box-sizing:border-box;padding-bottom:15px;background:var(--card);border-top:var(--rule);display:flex;justify-content:space-evenly;align-items:center;font-size:14px;color:var(--sub)">
    <span style="color:var(--ac);font-weight:600">Heute</span><span>Gewässer</span>
    <span style="background:var(--ac);color:var(--onac);border-radius:var(--pill);padding:12px 16px;font-weight:600">Fang</span>
    <span>Beißzeit</span><span>Ich</span>
  </nav>
</div>
```

### 5-a Rekordbrett: Eigene gemessene Rekorde werden auf einer gemeinsamen Längenskala statt über öffentliche Ranglisten, Erfolgskacheln oder soziale Vergleiche dargestellt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 24px 0">
    <div style="display:flex;justify-content:space-between;color:var(--ac);font-size:16px"><span>‹ Fangbuch</span><span>Jahresliste ›</span></div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin:18px 0">
      <span style="font:600 32px var(--font-head)">Statistik</span>
      <span style="font-size:16px;color:var(--ac)">2026 ⌄</span>
    </div>
    <div style="display:flex;align-items:baseline;gap:12px">
      <span style="font:300 54px var(--font-num)">36</span><span style="font-size:21px">Fänge</span>
    </div>
    <div style="font-size:16px;color:var(--sub);margin-top:3px">4 bestätigte Arten · 14 Angeltage</div>
    <div style="margin-top:24px;background:var(--card);border:var(--rule);border-radius:var(--radius);padding:17px 18px">
      <div style="font:600 20px var(--font-head)">Rekorde je Art</div>
      <div style="font-size:14px;color:var(--sub);margin:6px 0 13px">Nur selbst gemessene, bestätigte Fänge</div>
      <svg viewBox="0 0 304 240" style="display:block;width:100%;font-family:var(--font-num)">
        <g fill="var(--sub)" font-size="12">
          <text x="1" y="12">0</text><text x="54" y="12">20</text><text x="114" y="12">40</text><text x="175" y="12">60</text><text x="235" y="12">80</text><text x="303" y="12" text-anchor="end">100 cm</text>
        </g>
        <path d="M1 24H303M1 18V30M31 21V29M61 18V30M92 21V29M122 18V30M152 21V29M182 18V30M212 21V29M243 18V30M273 21V29M303 18V30" stroke="var(--hair)"/>
        <g font-size="16" fill="var(--ink)">
          <text x="1" y="57">Hecht</text><text x="303" y="57" text-anchor="end">82 cm</text>
          <text x="1" y="107">Zander</text><text x="303" y="107" text-anchor="end">71 cm</text>
          <text x="1" y="157">Karpfen</text><text x="303" y="157" text-anchor="end">68 cm</text>
          <text x="1" y="207">Flussbarsch</text><text x="303" y="207" text-anchor="end">36 cm</text>
        </g>
        <path d="M1 72H303M1 122H303M1 172H303M1 222H303" stroke="var(--line)" stroke-width="3"/>
        <path d="M1 72H249M1 122H215M1 172H206M1 222H110" stroke="var(--ac)" stroke-width="3"/>
        <path d="M249 64V80M215 114V130M206 164V180M110 214V230" stroke="var(--ac)" stroke-width="2"/>
      </svg>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:22px">
      <span style="font:600 19px var(--font-head)">Bester Köder</span><span style="color:var(--ac);font-size:15px">Alle ›</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:13px">
      <span style="font-size:17px">Gummifisch 12 cm</span>
      <span style="font:400 22px var(--font-num)">14 Fänge</span>
    </div>
    <div style="font-size:13px;line-height:18px;color:var(--sub);margin-top:12px">32 Fänge mit bestätigter Art und Messwert.<br>4 weitere zählen nicht für Rekorde oder Köder.</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:88px;box-sizing:border-box;padding-bottom:15px;background:var(--card);border-top:var(--rule);display:flex;justify-content:space-evenly;align-items:center;font-size:14px;color:var(--sub)">
    <span style="color:var(--ac);font-weight:600">Heute</span><span>Gewässer</span>
    <span style="background:var(--ac);color:var(--onac);border-radius:var(--pill);padding:12px 16px;font-weight:600">Fang</span>
    <span>Beißzeit</span><span>Ich</span>
  </nav>
</div>
```

### 5-b Köderbilanz: Die persönliche Köderverteilung führt durch das Angeljahr und wird durch eine kompakte Rekordtabelle ohne Abzeichen, Ranglisten oder Community-Daten ergänzt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 24px 0">
    <div style="display:flex;justify-content:space-between;font-size:16px;color:var(--ac)"><span>‹ Fangbuch</span><span>Jahresliste ›</span></div>
    <div style="font:600 32px var(--font-head);margin-top:18px">Dein Angeljahr</div>
    <div style="display:flex;align-items:baseline;gap:12px;margin:14px 0 6px">
      <span style="font:300 48px var(--font-num)">2026</span>
      <span style="font-size:15px;color:var(--ac)">Jahr ändern ⌄</span>
    </div>
    <div style="font-size:17px">36 Fänge · 4 Arten · 14 Angeltage</div>
    <div style="margin-top:25px;border-top:var(--rule);padding-top:18px">
      <div style="font:600 20px var(--font-head)">Womit sie gebissen haben</div>
      <div style="color:var(--sub);font-size:14px;margin-top:7px">32 bestätigte und gemessene Fänge</div>
      <svg viewBox="0 0 342 169" style="width:100%;display:block;margin-top:12px;font-family:var(--font);font-size:15px">
        <g fill="var(--ink)">
          <text x="0" y="18">Gummifisch 12 cm</text><text x="342" y="18" text-anchor="end">14</text>
          <text x="0" y="60">Spinner</text><text x="342" y="60" text-anchor="end">9</text>
          <text x="0" y="102">Wobbler</text><text x="342" y="102" text-anchor="end">6</text>
          <text x="0" y="144">Mais</text><text x="342" y="144" text-anchor="end">3</text>
        </g>
        <path d="M1 30H341M1 72H341M1 114H341M1 156H341" stroke="var(--line)" stroke-width="5"/>
        <path d="M1 30H318M1 72H205M1 114H137M1 156H69" stroke="var(--ac)" stroke-width="5"/>
      </svg>
    </div>
    <div style="background:var(--card);border:var(--rule);border-radius:var(--radius);padding:17px 18px;margin-top:13px">
      <div style="display:flex;justify-content:space-between;font:600 19px var(--font-head);margin-bottom:10px">
        <span>Rekorde je Art</span><span style="font:400 14px var(--font);color:var(--sub)">gemessen</span>
      </div>
      <div style="display:flex;justify-content:space-between;padding:8px 0;border-bottom:var(--rule);font-size:16px"><span>Hecht</span><span style="font-family:var(--font-num)">82 cm</span></div>
      <div style="display:flex;justify-content:space-between;padding:8px 0;border-bottom:var(--rule);font-size:16px"><span>Zander</span><span style="font-family:var(--font-num)">71 cm</span></div>
      <div style="display:flex;justify-content:space-between;padding:8px 0;border-bottom:var(--rule);font-size:16px"><span>Karpfen</span><span style="font-family:var(--font-num)">68 cm</span></div>
      <div style="display:flex;justify-content:space-between;padding:8px 0 2px;font-size:16px"><span>Flussbarsch</span><span style="font-family:var(--font-num)">36 cm</span></div>
    </div>
    <div style="color:var(--sub);font-size:13px;line-height:18px;margin-top:14px">Schätzungen und unbestätigte Arten zählen nicht für Rekorde oder Köder.</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:88px;box-sizing:border-box;padding-bottom:15px;background:var(--card);border-top:var(--rule);display:flex;justify-content:space-evenly;align-items:center;font-size:14px;color:var(--sub)">
    <span style="color:var(--ac);font-weight:600">Heute</span><span>Gewässer</span>
    <span style="background:var(--ac);color:var(--onac);border-radius:var(--pill);padding:12px 16px;font-weight:600">Fang</span>
    <span>Beißzeit</span><span>Ich</span>
  </nav>
</div>
```

### 6-a Stundenband: Ein horizontales 24-Stunden-Profil aus ausschließlich eigenen Fangzeiten ersetzt öffentliche Vorhersagen, Kartenebenen und allgemeine Beißindizes.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:56px 24px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <span style="font:600 32px var(--font-head)">Beißzeit</span>
      <span style="color:var(--ac);font-size:16px">2026 ⌄</span>
    </div>
    <div style="font-size:16px;color:var(--sub);margin-top:9px">36 eigene Fänge · Alle Gewässer</div>
    <div style="background:var(--card);border:var(--rule);border-radius:var(--radius);padding:18px;margin-top:23px">
      <div style="font:600 19px var(--font-head)">Wann es bei dir beißt</div>
      <svg viewBox="0 0 304 184" style="width:100%;display:block;margin:15px 0 7px;font:12px var(--font-num)">
        <path d="M22 15H302M22 55H302M22 95H302M22 135H302" stroke="var(--line)"/>
        <g fill="var(--sub)"><text x="3" y="19">6</text><text x="3" y="59">4</text><text x="3" y="99">2</text><text x="3" y="139">0</text></g>
        <g stroke="var(--ac)" stroke-width="6">
          <path d="M86 135V115M98 135V55M110 135V-5M121 135V75M133 135V115M145 135V115M168 135V115M191 135V115M203 135V115M215 135V95M226 135V75M238 135V15M250 135V75M261 135V115M273 135V115" transform="translate(0 8) scale(1 .94)"/>
        </g>
        <path d="M22 135H302M22 135V142M69 135V142M115 135V142M162 135V142M209 135V142M255 135V142M302 135V142" stroke="var(--hair)"/>
        <g fill="var(--sub)"><text x="22" y="158" text-anchor="middle">0</text><text x="69" y="158" text-anchor="middle">4</text><text x="115" y="158" text-anchor="middle">8</text><text x="162" y="158" text-anchor="middle">12</text><text x="209" y="158" text-anchor="middle">16</text><text x="255" y="158" text-anchor="middle">20</text><text x="302" y="158" text-anchor="end">24</text></g>
        <path d="M92 173H115M232 173H255" stroke="var(--ac)" stroke-width="3"/>
      </svg>
      <div style="display:flex;justify-content:space-between;color:var(--sub);font-size:13px">
        <span>Fänge je Stunde</span><span>Uhrzeit</span>
      </div>
    </div>
    <div style="font:600 19px var(--font-head);margin:22px 0 9px">Häufigste Zeitfenster</div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:10px 0;border-bottom:var(--rule)">
      <span style="font:400 23px var(--font-num)">06–08 Uhr</span><span style="font-size:16px">11 Fänge</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:10px 0">
      <span style="font:400 23px var(--font-num)">18–20 Uhr</span><span style="font-size:16px">9 Fänge</span>
    </div>
    <div style="font-size:14px;color:var(--sub);line-height:20px;margin-top:6px">Deine bisherigen Fänge, keine Vorhersage. Wie lange du jeweils geangelt hast, ist nicht berücksichtigt.</div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:23px">
      <span style="font:600 19px var(--font-head)">Schonzeit-Kalender</span><span style="color:var(--ac);font-size:15px">Alle ›</span>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:13px;font-size:15px">
      <span>Aal · Bayern</span><span style="color:var(--warn)">Je nach Gewässer</span>
    </div>
    <div style="font-size:13px;color:var(--sub);margin-top:6px">1. Okt. – 31. Dez. · AVBayFiG · Stand 28.11.2026</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:88px;box-sizing:border-box;padding-bottom:15px;background:var(--card);border-top:var(--rule);display:flex;justify-content:space-evenly;align-items:center;font-size:14px;color:var(--sub)">
    <span>Heute</span><span>Gewässer</span>
    <span style="background:var(--ac);color:var(--onac);border-radius:var(--pill);padding:12px 16px;font-weight:600">Fang</span>
    <span style="color:var(--ac);font-weight:600">Beißzeit</span><span>Ich</span>
  </nav>
</div>
```

### 6-b Fangstunden: Zwei parallele Zwölfstundenachsen machen Morgen und Abend direkt vergleichbar und verbinden die persönliche Fanghistorie mit einem eigenen Schonzeit-Kalender.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:56px 24px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <span style="font:600 32px var(--font-head)">Beißzeit</span><span style="color:var(--ac);font-size:16px">2026 ⌄</span>
    </div>
    <div style="font-size:15px;color:var(--sub);margin-top:10px">Aus deinen 36 Fängen</div>
    <div style="margin-top:22px;font:300 45px var(--font-num);letter-spacing:-1px">06–08 <span style="font-size:25px">Uhr</span></div>
    <div style="font-size:17px;margin-top:5px">11 Fänge am frühen Morgen</div>
    <div style="font-size:15px;color:var(--sub);margin-top:7px">Danach: 18–20 Uhr mit 9 Fängen</div>
    <div style="margin-top:22px;background:var(--card);border:var(--rule);border-radius:var(--radius);padding:17px 18px">
      <div style="font:600 18px var(--font-head)">Der ganze Angeltag</div>
      <svg viewBox="0 0 304 229" style="width:100%;display:block;margin-top:10px;font:12px var(--font-num)">
        <text x="0" y="15" fill="var(--sub)" font-size="13">Mitternacht bis Mittag</text>
        <path d="M2 90H302M2 56H302M2 22H302M2 204H302M2 170H302M2 136H302" stroke="var(--line)"/>
        <g stroke="var(--ac)" stroke-width="9">
          <path d="M139 90V81M164 90V54M189 90V27M214 90V63M239 90V81M264 90V81"/>
          <path d="M14 204V195M64 204V195M89 204V195M114 204V186M139 204V177M164 204V150M189 204V177M214 204V195M239 204V195"/>
        </g>
        <g fill="var(--sub)">
          <text x="2" y="105">00</text><text x="77" y="105">03</text><text x="152" y="105">06</text><text x="227" y="105">09</text><text x="302" y="105" text-anchor="end">12</text>
          <text x="0" y="129" font-size="13">Mittag bis Mitternacht</text>
          <text x="2" y="221">12</text><text x="77" y="221">15</text><text x="152" y="221">18</text><text x="227" y="221">21</text><text x="302" y="221" text-anchor="end">24</text>
        </g>
      </svg>
    </div>
    <div style="color:var(--sub);font-size:14px;line-height:19px;margin-top:13px">Fänge je Stunde, keine Prognose. Die Angelzeit pro Stunde ist nicht bekannt.</div>
    <div style="border-top:var(--rule);padding-top:17px;margin-top:19px">
      <div style="display:flex;align-items:center;justify-content:space-between">
        <span style="font:600 19px var(--font-head)">Schonzeit-Kalender</span><span style="color:var(--ac);font-size:15px">Öffnen ›</span>
      </div>
      <div style="display:flex;justify-content:space-between;margin:13px 0 8px;font-size:15px">
        <span>Aal · Bayern</span><span style="color:var(--warn)">Je nach Gewässer</span>
      </div>
      <svg viewBox="0 0 342 15" style="width:100%;height:15px;display:block">
        <path d="M1 8H341" stroke="var(--warn)" stroke-width="3" opacity=".6"/>
        <path d="M1 2V14M116 2V14M227 2V14M341 2V14" stroke="var(--hair)"/>
        <path d="M278 0V15" stroke="var(--ink)" stroke-width="2"/>
      </svg>
      <div style="font-size:12px;color:var(--sub);margin-top:7px">1. Okt. – 31. Dez. · AVBayFiG · Stand 28.11.2026</div>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:88px;box-sizing:border-box;padding-bottom:15px;background:var(--card);border-top:var(--rule);display:flex;justify-content:space-evenly;align-items:center;font-size:14px;color:var(--sub)">
    <span>Heute</span><span>Gewässer</span>
    <span style="background:var(--ac);color:var(--onac);border-radius:var(--pill);padding:12px 16px;font-weight:600">Fang</span>
    <span style="color:var(--ac);font-weight:600">Beißzeit</span><span>Ich</span>
  </nav>
</div>
```

**Wichtiger Produktwiderspruch bei Beißzeit:** Die häufigste Fangzeit ist nicht automatisch die beste Beißzeit. Wer überwiegend morgens angelt, wird vermutlich morgens die meisten Fänge eintragen. Ohne dokumentierte Angelstunden fehlt der Nenner für eine Erfolgsquote. Ich würde deshalb weder „Beste Fangchance“ noch „Heute beißt es um 7 Uhr“ schreiben.

### 7-a Persönliches Fangbuch: Ein privater Jahresüberblick, die regionalen Regelquellen und unmittelbar erreichbare Aboverwaltung ersetzen Profilfoto, Follower und öffentliche Aktivitäten.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:56px 24px 0">
    <div style="font:600 32px var(--font-head)">Ich</div>
    <div style="background:var(--card);border:var(--rule);border-radius:var(--radius);padding:19px 20px;margin-top:22px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <span style="font:600 19px var(--font-head)">Mein Fangbuch</span>
        <span style="font-size:15px;color:var(--ac)">Statistik ›</span>
      </div>
      <div style="display:flex;align-items:baseline;gap:12px;margin-top:10px">
        <span style="font:300 50px var(--font-num)">36</span><span style="font-size:19px">Fänge in 2026</span>
      </div>
      <svg viewBox="0 0 300 20" style="display:block;width:100%;height:20px;margin:8px 0">
        <path d="M1 10H299M1 2V18M31 6V18M61 2V18M91 6V18M121 2V18M151 6V18M181 2V18M211 6V18M241 2V18M271 6V18M299 2V18" stroke="var(--hair)"/>
        <path d="M1 10H215" stroke="var(--ac)" stroke-width="2.5"/>
      </svg>
      <div style="font-size:15px;color:var(--sub)">4 Arten · 14 Angeltage · 3 Gewässer</div>
    </div>
    <div style="font:600 19px var(--font-head);margin:23px 0 8px">Region und Regeln</div>
    <div style="padding:0 17px;background:var(--card);border:var(--rule);border-radius:var(--radius);font-size:16px">
      <div style="display:flex;justify-content:space-between;padding:15px 0;border-bottom:var(--rule)">
        <span>Bundesland</span><span style="color:var(--ac)">Bayern ›</span>
      </div>
      <div style="display:flex;justify-content:space-between;padding:15px 0;border-bottom:var(--rule)">
        <span>Zielfische</span><span style="color:var(--ac)">3 Arten ›</span>
      </div>
      <div style="display:flex;justify-content:space-between;padding:15px 0;border-bottom:var(--rule)">
        <span>Regeln und Quellen</span><span style="color:var(--ac)">Ansehen ›</span>
      </div>
      <div style="display:flex;justify-content:space-between;padding:15px 0">
        <span>Vereinsregeln</span><span style="color:var(--ac)">Bearbeiten ›</span>
      </div>
    </div>
    <div style="margin-top:20px;padding:0 17px;background:var(--card);border:var(--rule);border-radius:var(--radius);font-size:16px">
      <div style="display:flex;justify-content:space-between;padding:15px 0;border-bottom:var(--rule)">
        <span>Sprache</span><span style="color:var(--ac)">Deutsch ›</span>
      </div>
      <div style="display:flex;justify-content:space-between;padding:15px 0;border-bottom:var(--rule)">
        <span>Abo verwalten oder kündigen</span><span style="color:var(--ac)">›</span>
      </div>
      <div style="display:flex;justify-content:space-between;padding:15px 0">
        <span>Datenschutz und Daten</span><span style="color:var(--ac)">›</span>
      </div>
    </div>
    <div style="font-size:14px;color:var(--sub);line-height:19px;margin-top:15px">Kein öffentliches Profil. Kein Konto für dein Fangbuch erforderlich.</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:88px;box-sizing:border-box;padding-bottom:15px;background:var(--card);border-top:var(--rule);display:flex;justify-content:space-evenly;align-items:center;font-size:14px;color:var(--sub)">
    <span>Heute</span><span>Gewässer</span>
    <span style="background:var(--ac);color:var(--onac);border-radius:var(--pill);padding:12px 16px;font-weight:600">Fang</span>
    <span>Beißzeit</span><span style="color:var(--ac);font-weight:600">Ich</span>
  </nav>
</div>
```

### 7-b Datenhoheit: Das Profil beginnt mit dem eigenen Datenbestand und seiner Verarbeitung, danach folgen Regelabdeckung, persönliche Einstellungen und eine offen sichtbare Kündigungsmöglichkeit.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:56px 24px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <span style="font:600 32px var(--font-head)">Ich</span><span style="font-size:16px;color:var(--ac)">Fangbuch ›</span>
    </div>
    <div style="display:flex;align-items:baseline;gap:10px;margin-top:21px">
      <span style="font:300 50px var(--font-num)">36</span><span style="font-size:20px">private Fänge</span>
    </div>
    <div style="font-size:15px;color:var(--sub);margin-top:5px">4 Arten · 3 Gewässer · 14 Angeltage</div>
    <div style="background:var(--card);border:var(--rule);border-radius:var(--radius);padding:18px;margin-top:20px">
      <div style="display:flex;align-items:center;justify-content:space-between">
        <span style="font:600 19px var(--font-head)">Deine Daten</span>
        <svg viewBox="0 0 20 24" style="width:19px;height:23px" stroke="var(--ac)" stroke-width="1.5" fill="none"><path d="M5 10V7C5 0 15 0 15 7V10M3 10H17V22H3ZM10 14V18"/></svg>
      </div>
      <div style="font-size:15px;line-height:21px;margin-top:12px">Fangbuch und Gewässerliste bleiben auf deinem iPhone.</div>
      <div style="border-top:var(--rule);margin-top:13px;padding-top:12px;font-size:14px;line-height:20px;color:var(--sub)">Zur Fotoauswertung: Foto, Bundesland und Zielfische. Für optionales Wetter: ungefährer Standort.</div>
      <div style="font-size:15px;color:var(--ac);margin-top:12px">Datenschutz und Export ›</div>
    </div>
    <div style="font:600 19px var(--font-head);margin:23px 0 3px">Regeln am Wasser</div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:13px 0;border-bottom:var(--rule);font-size:16px">
      <span>Bundesland</span><span style="color:var(--ac)">Bayern ›</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:13px 0;border-bottom:var(--rule);font-size:16px">
      <span>Zielfische und Vereinsregeln</span><span style="color:var(--ac)">›</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:13px 0;font-size:16px">
      <div>
        <div>Regelquellen</div>
        <div style="font-size:13px;color:var(--sub);margin-top:5px">5 Bundesländer · Stand 28.11.2026</div>
      </div>
      <span style="color:var(--ac)">Ansehen ›</span>
    </div>
    <div style="margin-top:12px;background:var(--card);border:var(--rule);border-radius:var(--radius);padding:0 17px">
      <div style="display:flex;justify-content:space-between;padding:14px 0;border-bottom:var(--rule);font-size:16px">
        <span>Sprache</span><span style="color:var(--ac)">Deutsch ›</span>
      </div>
      <div style="display:flex;justify-content:space-between;padding:14px 0;font-size:16px">
        <span>Abo verwalten oder kündigen</span><span style="color:var(--ac)">›</span>
      </div>
    </div>
    <div style="margin-top:15px;font-size:15px;color:var(--ac)">Statistik und Jahresliste ›</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:88px;box-sizing:border-box;padding-bottom:15px;background:var(--card);border-top:var(--rule);display:flex;justify-content:space-evenly;align-items:center;font-size:14px;color:var(--sub)">
    <span>Heute</span><span>Gewässer</span>
    <span style="background:var(--ac);color:var(--onac);border-radius:var(--pill);padding:12px 16px;font-weight:600">Fang</span>
    <span>Beißzeit</span><span style="color:var(--ac);font-weight:600">Ich</span>
  </nav>
</div>
```

### Abgleich der Eigenständigkeit

Die folgende Tabelle dokumentiert die beabsichtigten strukturellen Unterschiede. Sie ersetzt keinen direkten Vergleich mit aktuellen Fishbrain-Bildschirmfotos.

| Bildschirm | Eigener Einstieg | Eigene Informationshierarchie | Eigenes grafisches Leitmotiv | Eigene Handlung |
|---|---|---|---|---|
| 1 Heute | Tatsächlicher Angelplatz oder Tag | Schonzeit und persönliche Fänge | Messskala und Schonzeitachse | Fang dokumentieren |
| 2 Ergebnis | Vorsichtiges Urteil | Messunsicherheit vor Veröffentlichung | Bereich mit Grenzlinie | Nachmessen |
| 3 Gewässer | Private Gewässerliste | Eigene Fangzahlen und Köder | Vergleichsachsen beziehungsweise Gewässerlinien | Gewässer frei anlegen |
| 4 Fangbuch | Chronik nach Datum | Messwert und Bestätigungsstatus | Zeitregister beziehungsweise Längenjournal | Suchen und Art filtern |
| 5 Statistik | Eigenes Angeljahr | Nur belastbare Rekorde | Rekordbrett | Jahresliste |
| 6 Beißzeit | Eigene Fanghistorie | Häufigkeit statt Prognose | Lineares Stundenband | Zeitraum untersuchen |
| 7 Ich | Eigener Datenbestand | Regeln und Datenschutz | Redaktioneller Zahlenkopf | Daten und Abo verwalten |

---

## 3. Empfehlung je Bildschirm

### 3.1 Auswahl

| Nr. | Bildschirm | Empfehlung | Begründung | Was ich aus der anderen Variante übernehmen würde |
|---|---|---|---|---|
| 1 | Heute | **a** | Der Angelplatz und die anstehenden Aufgaben sind wichtiger als die bisherige Tagesausbeute. Funktioniert auch vor dem ersten Fang. | Die gemeinsame, vollständig beschriftete Messskala aus b. |
| 2 | Fang-Ergebnis | **a** | Das wichtigste Urteil ist sofort sichtbar. Die Überschneidung der Schätzung mit der Grenze lässt sich visuell nachvollziehen. | Den kurzen Erkennungsgrund und die größere Fotoansicht aus b, bei Bedarf aufklappbar. |
| 3 | Gewässer | **a** | Gleichwertiger Zugriff auf alle Gewässer. Schnelleres Wiederfinden, auch bei vielen eigenen Plätzen. | Das deutlich ausführlichere Gewässerprofil aus b als nachgelagerten Detailbildschirm. |
| 4 | Fangbuch | **b** | Das Längenjournal ist eigenständig und macht aus einer gewöhnlichen Liste ein vergleichbares Fangprotokoll. | Die deutliche Tagesgliederung und die unmittelbar erreichbaren Artfilter aus a. |
| 5 | Statistik | **a** | Das Rekordbrett ist ein glaubwürdiges Markenzeichen und gibt dem Nutzer einen konkreten Grund, wiederzukommen. | Die vollständige Köderauswertung aus b als weiterer Abschnitt. |
| 6 | Beißzeit | **a** | 24 Stunden auf einer Achse lassen sich schneller erfassen als zwei getrennte Diagramme. | Die große Zeitangabe aus b, sobald ausreichend aussagekräftige Daten vorhanden sind. |
| 7 | Ich | **b** | Datenschutz wird als Produktvorteil sichtbar, nicht als verstecktes Kleingedrucktes. Die Regelabdeckung bleibt nachvollziehbar. | Die direkte Erreichbarkeit der einzelnen Vereinsregeln aus a. |

**Meine Auswahl für die erste zusammenhängende Designfassung:**

> **1a · 2a · 3a · 4b · 5a · 6a · 7b**

### 3.2 Was ich vor der Umsetzung noch korrigieren würde

| Priorität | Bildschirm | Korrektur | Grund |
|---|---|---|---|
| Sehr hoch | 1a | Auf Heute einen hervorragenden Zustand ohne bisherigen Fang gestalten. | Der erste Kontakt findet wahrscheinlich ohne gefülltes Fangbuch statt. |
| Sehr hoch | 2a | Nachmessen als konkreten Eingabevorgang mit ausdrücklicher Bestätigung „Selbst gemessen“ gestalten. | Eine bearbeitete Schätzung ist noch kein Messwert. |
| Sehr hoch | 2a | Alle Urteilszustände mit identischer Hierarchie ausarbeiten. | Eine einzige schön gestaltete Beispielkarte beweist noch keine brauchbare Regelprüfung. |
| Sehr hoch | 2a | Den echten Fang im Foto vergrößerbar machen. | Der Nutzer muss die vorgeschlagene Art selbst prüfen können. |
| Hoch | 3a | „Bester Köder“ durch „Meiste Fänge mit“ ersetzen. | Ohne Wissen über die Einsatzdauer ist „bester“ statistisch nicht gerechtfertigt. |
| Hoch | 4b | Wechsel zwischen Längenjournal und kompakter Liste ermöglichen, ohne einen zusätzlichen Hauptreiter einzuführen. | Vielangler brauchen bei mehreren hundert Einträgen eine dichtere Darstellung. |
| Hoch | 5a | Ausgeschlossene Fänge nachvollziehbar aufschlüsseln. | Der Unterschied zwischen 36 Einträgen und 32 auswertbaren Fängen darf nicht nach Datenverlust aussehen. |
| Hoch | 6a | Bei wenigen Fängen keine scheinbar belastbare Hauptzeit herausstellen. | Ein einzelner Fang um 7 Uhr begründet noch kein persönliches Beißmuster. |
| Hoch | 7b | Datenschutzformulierungen mit dem tatsächlichen Netzwerkverkehr des Veröffentlichungsstands abgleichen. | „Alles nur auf dem iPhone“ widerspricht der dokumentierten externen Fotoauswertung. |

### 3.3 Besonders wichtiger Zustand: Heute vor dem ersten Fang

Der größte konzeptionelle Fehler vieler Statistik-Apps ist, ausschließlich den bereits erfolgreichen Bestandsnutzer zu gestalten. Ein Dashboard mit 36 Fängen ist leicht attraktiv zu machen. Der Käufer kommt aber mit null Fängen.

Für **1a** würde ich deshalb folgende Zustände festlegen:

| Zustand | Hauptinhalt | Hauptknopf |
|---|---|---|
| Erster Start nach Einrichtung | Gewässer wählen, regionale Regeln, kurzer Hinweis zur Fotoauswertung | Fang fotografieren |
| Angeltag ohne Fang | Aktuelles Gewässer, Köder, heutige Schonzeiten | Fang eintragen |
| Erster Fang gespeichert | Tatsächliches Foto, Art, Messwert oder Schätzung | Nächsten Fang eintragen |
| Mehrere Fänge | Tagesliste mit Messskalen | Fang eintragen |
| Region nicht geprüft | Klarer Hinweis auf fehlende Regelprüfung, Fangbuch weiterhin verwendbar | Fang eintragen |
| Keine Netzverbindung | Manueller Eintrag und vorhandene lokale Regeltabelle | Von Hand eintragen |

Keine erfundenen Musterfänge im regulären privaten Fangbuch. Demonstrationsdaten gehören ausschließlich in einen ausdrücklich erkennbaren Demo-Modus.

### 3.4 Die Ergebnisansicht entscheidet über die Qualität der gesamten App

Die ausgewählte **2a** sollte mindestens folgende Zustände bewältigen:

| Sachlage | Erste Zeile | Hauptaktion |
|---|---|---|
| Art unsicher | Art bestätigen | Art prüfen |
| Kein brauchbarer Größenbezug | Länge nicht bestimmbar | Selbst nachmessen |
| Schätzung überschneidet die Untergrenze | Bitte nachmessen | Messwert eintragen |
| Schätzung liegt vollständig über dem Mindestmaß, Messwert erforderlich | Bitte nachmessen | Messwert eintragen |
| Gemessene Länge unter dem Mindestmaß | Laut Tabelle untermaßig | Zurücksetzen-Hinweis gemäß geprüfter Regel |
| Gemessene Länge über einem zulässigen Entnahmefenster | Über dem Entnahmefenster | Regelhinweis beachten |
| Gewässerabhängige Schonzeit | Gewässerregel prüfen | Regel ansehen |
| Region oder Tabelle nicht geprüft | Keine geprüfte Auskunft | Selbst prüfen |
| Alle notwendigen Voraussetzungen erfüllt | Laut Tabelle maßig, keine Schonzeit | Fang speichern |

Das ist kein optionaler Feinschliff. Diese Zustände sind wesentlicher Bestandteil des Produktversprechens.

### 3.5 Gestalterische Abnahme

**Sicher:** Die HTML-Blöcke sind als statische Entwürfe angelegt, ohne externe Bilder, externe Skripte oder voneinander abhängige Bildschirmkomponenten.

**Nicht verifiziert:** Tatsächliche Darstellung auf mehreren iPhones, exakte Bytezahl jedes gerenderten Blocks, Dynamic Type, VoiceOver, acht vollständige Übersetzungen und die Produktwirkung im Blindvergleich. Dafür sind Render- und Gerätetests erforderlich. Die starren 390 × 844 px sind ausschließlich das geforderte Präsentationsformat, keine Empfehlung für die produktive Layouttechnik.

| Prüfpunkt | Meine Abnahmebedingung |
|---|---|
| Lesbarkeit | Wesentliche Urteilsaussage auch bei hellem Tageslicht und großer Systemschrift erfassbar |
| Lokalisierung | Keine abgeschnittenen Urteile, Regelquellen oder Kauf- und Kündigungstexte |
| Bedienung | Großzügige Berührungsflächen; keine verdeckten Listeneinträge |
| Ergebnis | Kein positiver Status, wenn notwendige Informationen fehlen |
| Diagramme | Schätzbereich und Messwert auch ohne Farbwahrnehmung unterscheidbar |
| Eigenständigkeit | Messbrett, Tageschronik und Stundenband ohne Logo als zusammengehörige App erkennbar |
| Datenschutz | Keine weitergehende Behauptung als der tatsächliche Datenfluss erlaubt |
| Abo | Fangbuch und manuelle Einträge bleiben ohne Kauf brauchbar; Kündigung leicht auffindbar |

**Mein abschließendes Urteil:** Peilmaß ist die stärkste Richtung, weil die App damit weder wie ein verkleinertes Fishbrain noch wie ein beliebiger KI-Fotoerkenner wirkt. Der Nutzer sieht ein privates, präzises Angelwerkzeug.

Ich würde allerdings keinerlei weitere Designpunkte mit einer vermeintlichen Veröffentlichungsreife verwechseln. Laut mitgeliefertem letzten Prüfstand fehlen insbesondere der Freigabelauf mit echten Fotos, der Gerätetest und die rechtliche Prüfung. Ein hervorragend gestaltetes falsches Urteil wäre für dieses Produkt gefährlicher als eine mittelmäßige Oberfläche.
