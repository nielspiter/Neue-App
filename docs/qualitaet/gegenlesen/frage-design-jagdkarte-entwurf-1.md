# Gegenlesen: frage-design-jagdkarte-entwurf-1

Stand: 2026-12-14 22:40 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-jagdkarte-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-jagdkarte-entwurf/m-1.jpg docs/qualitaet/gegenlesen/eingabe/design-jagdkarte-entwurf/m-2.jpg docs/qualitaet/gegenlesen/eingabe/design-jagdkarte-entwurf/m-3.jpg docs/qualitaet/gegenlesen/eingabe/design-jagdkarte-entwurf/m-4.jpg docs/qualitaet/gegenlesen/eingabe/design-jagdkarte-entwurf/m-5.jpg docs/qualitaet/gegenlesen/eingabe/design-jagdkarte-entwurf/m-6.jpg · geschätzte Kosten: 0.00 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil – „Peilblatt“

**Inspiration:** Ein aufgeschlagenes Revierbuch, die Richtungsskala eines Peilkompasses und die kontrastreichen Beschriftungen eines nautischen Instruments – für die letzten Minuten Tageslicht übersetzt.

**Schriftpaar:** **Noto Sans** für Bedienung, Zahlen und Lesetexte; **Bitter** für Überschriften, Wildnamen und entscheidende Angaben. Eine sachliche Gebrauchsschrift neben einer kräftigen, charakteristischen Slab Serif.

**Drei eigene Markenzeichen:**

- **Witterungsfeder:** Die Geruchsrichtung erscheint als sich öffnende, dreifach gezeichnete Fahne statt als Pfeil mit Entfernungskreisen.
- **Lichtsaum:** Eine gelbe, gekerbte Zeitleiste zwischen Sonnenuntergang und Ende der bürgerlichen Dämmerung.
- **Reviermarken:** Abgeschnittene Ecken, Buchstabenkürzel und unterschiedliche geometrische Silhouetten kennzeichnen die Sitze. Keine gewöhnlichen Karten-Pins.

**Gestaltungsentscheidung:** Dunkles Tintenblau, Signalgelb und kaltes Kartenblau. Flache Farbflächen, typografische Hierarchie und bewusst gesetzte Trennlinien statt Schattenkarten. Gelb bedeutet Bedienung oder Zeit; die Sitzbewertung bekommt eine eigene, zusätzlich ausgeschriebene Farbcodierung.

```css
:root {
  --bg: #101927;
  --fg: #F4F7FC;
  --mute: #B8C8DC;
  --ac: #FFDA59;
  --ac2: #8BDDF5;
  --card: #1C2D43;
  --line: #506782;
  --radius: 3px;
  --font: "Noto Sans", sans-serif;
  --font-head: "Bitter", serif;
  --ok: #80E6BD;
  --warn: #FFD184;
  --bad: #FFA9BF;
  --map1: #394E6B;
  --map2: #203B50;
  --map3: #14647D;
}
```

**Einordnung der Aussagen:**

- **Sicher:** Die sechs vorgelegten Vergleichsbilder lassen sich hinsichtlich Aufbau, Gruppierung und Bedienanordnung beurteilen. Die Entwürfe verwenden keine der ausgeschlossenen Schriftfamilien.
- **Aus dem Gedächtnis:** Beide gewählten Schriftfamilien sind über Google Fonts erhältlich. Für die Umsetzung würde ich sie lokal einbinden und die tatsächliche Sprachabdeckung aller acht Zielsprachen prüfen.
- **Entwurfsentscheidung beziehungsweise Schätzung:** Farbwahl, Schriftgrößen, vermutete Bedienvorteile und spätere Bewertungen sind meine fachliche Einschätzung, keine Ergebnisse eines Nutzertests.
- **Wichtige Einschränkung:** Aus Graustufen-Nachzeichnungen lässt sich die tatsächliche Farbwelt des Wettbewerbers nicht bestimmen. Die Eigenständigkeit darf deshalb nicht auf einem behaupteten Farbunterschied beruhen.

## 2. Zwölf Bildschirmentwürfe

Alle Entwürfe verwenden die Variablen aus Abschnitt 1. Die obere Freifläche und der untere Abstand berücksichtigen beispielhaft die iPhone-Systembereiche. Die Schriftdateien müssen im umgebenden Dokument verfügbar sein.

Die Karten sind eigenständig konstruierte SVG-Illustrationen für den Entwurfsvergleich, keine Behauptung darüber, wie weit sich die Apple-Basiskarte später gestalten lässt. Ergänzende Zeit- und Wetterangaben sind illustrative Beispieldaten, teilweise aus den Vergleichsbildern übernommen.

### 1-a Windfeder: Statt Suchleiste, Entfernungskreisen und dreigeteilter Sitzkarte bestimmen Revierkopf, Witterungszeichnung und durchgehender Lichtsaum die Startansicht.

```html
<div class="jk" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:48px 18px 0;height:76px;display:flex;justify-content:space-between;align-items:center">
    <div><b style="font:700 27px var(--font-head)">Eichwald</b><div style="font-size:14px;color:var(--mute)">412 ha · Revier wechseln</div></div>
    <div style="text-align:right"><b style="font-size:21px;color:var(--ac2)">SW · 2 Bft</b><div style="font-size:14px">Wind von Hand</div></div>
  </div>
  <svg viewBox="0 0 390 454" width="390" height="454" style="display:block;font-family:var(--font)">
    <path fill="var(--map1)" d="M0 0H390V454H0Z"/>
    <path fill="var(--map2)" d="M0 0H280L253 56 191 87 167 155 90 172 71 242 0 275ZM390 125V454H170L190 405 274 366 260 298 324 254Z"/>
    <path fill="var(--map3)" d="M0 356Q98 387 174 328T390 300V328Q272 302 192 348T0 382Z"/>
    <g fill="none" stroke="currentColor">
      <path style="color:var(--line)" stroke-width="5" d="M-5 310Q98 288 157 193T395 65"/>
      <path style="color:var(--fg)" stroke-width="2" stroke-dasharray="10 5" d="M48 66L232 29 353 107 335 320 218 424 52 364 23 185Z"/>
      <g style="color:var(--ac2)">
        <path fill="var(--ac2)" fill-opacity=".18" d="M117 219Q166 96 250 34L325 111Q213 174 117 219Z"/>
        <path stroke-width="3" d="M117 219Q188 170 291 72M252 87L291 72 278 111"/>
        <path stroke-width="2" d="M154 183L169 133M191 151L210 93M165 181L216 169M214 139L260 129"/>
      </g>
    </g>
    <g fill="var(--bg)" font-size="20" font-weight="800" text-anchor="middle">
      <path fill="var(--ok)" d="M92 194H130L142 206V244H92Z"/>
      <text x="117" y="226">E</text>
      <path fill="var(--warn)" d="M277 220H325V268H277Z"/>
      <text x="301" y="251">B</text>
      <path fill="var(--bad)" d="M165 355L189 331 213 355 189 379Z"/>
      <text x="189" y="362">W</text>
    </g>
    <path fill="var(--bg)" d="M48 248H194V280H48Z"/>
    <text x="59" y="270" fill="var(--fg)" font-size="15" font-weight="700">Eichenkanzel</text>
    <g style="color:var(--fg)" stroke="currentColor" fill="none" stroke-width="2">
      <path d="M27 55V26M20 36L27 26 34 36"/>
    </g>
    <text x="21" y="20" fill="var(--fg)" font-size="13">N</text>
  </svg>
  <div style="display:flex;align-items:center;justify-content:space-between;padding:0 18px;height:85px;border-left:6px solid var(--ok);background:var(--card)">
    <div><b style="font:700 23px var(--font-head)">Eichenkanzel</b><div style="font-size:15px;margin-top:5px">Gut bei W, SW</div></div>
    <b style="font-size:20px;color:var(--ok)">passt</b>
  </div>
  <div style="padding:14px 18px">
    <div style="display:flex;justify-content:space-between;font-size:14px"><span>Sonne 16:18</span><b style="color:var(--ac)">Büchsenlicht bis ca. 16:59</b></div>
    <svg width="354" height="28" viewBox="0 0 354 28" style="color:var(--ac)" stroke="currentColor" fill="none">
      <path stroke-width="4" d="M1 15H353"/>
      <path stroke-width="2" d="M2 3V27M87 9V21M175 9V21M263 9V21M352 3V27"/>
    </svg>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1fr 1.15fr 56px 1fr .75fr;text-align:center;line-height:56px;font-size:15px;padding-bottom:24px;border-top:1px solid var(--line);background:var(--bg)">
    <b style="color:var(--ac);background:var(--card)">Karte</b><span>Strecke</span>
    <svg width="56" height="56" viewBox="0 0 56 56" style="background:var(--ac);color:var(--bg)" stroke="currentColor" stroke-width="3"><path d="M14 28H42M28 14V42"/></svg>
    <span>Ansitz</span><span>Ich</span>
  </nav>
</div>
```

### 1-b Sitzregister: Statt einer fast bildschirmfüllenden Einzelkarte verbindet die Startseite eine kompakte Revierzeichnung mit einer unmittelbar lesbaren Rangfolge aller Sitze.

```html
<div class="jk" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:48px 18px 0;height:68px;display:flex;align-items:center;justify-content:space-between">
    <b style="font:700 28px var(--font-head)">Eichwald</b>
    <span style="color:var(--ac2);font-size:16px">412 ha · Wechseln</span>
  </div>
  <div style="height:66px;background:var(--card);padding:0 18px">
    <div style="display:flex;align-items:baseline;justify-content:space-between;padding-top:8px"><span style="font-size:15px">Büchsenlicht · Richtwert</span><b style="font:700 24px var(--font-head);color:var(--ac)">16:59</b></div>
    <svg width="354" height="20" style="color:var(--ac)" stroke="currentColor" fill="none"><path stroke-width="3" d="M1 10H353"/><path d="M2 2V18M90 5V15M178 5V15M266 5V15M352 2V18"/></svg>
  </div>
  <svg width="390" height="302" viewBox="0 0 390 302" style="display:block;font-family:var(--font)">
    <path fill="var(--map1)" d="M0 0H390V302H0Z"/>
    <path fill="var(--map2)" d="M0 0H267L242 44 164 62 117 132 0 164ZM390 57V302H183L211 245 270 211 273 130Z"/>
    <path fill="var(--map3)" d="M0 256Q109 201 202 251T390 220V244Q289 309 195 272T0 276Z"/>
    <g stroke="currentColor" fill="none">
      <path style="color:var(--line)" stroke-width="4" d="M0 188Q180 161 390 10"/>
      <path style="color:var(--fg)" stroke-dasharray="9 5" stroke-width="2" d="M24 89L143 22 305 29 368 137 295 279 78 249Z"/>
      <g style="color:var(--ac2)">
        <path fill="var(--ac2)" fill-opacity=".2" d="M111 139Q142 51 200 15L246 64Q176 116 111 139Z"/>
        <path stroke-width="3" d="M111 139L222 40M193 48L222 40 214 69M144 108L157 67M162 94L203 91"/>
      </g>
    </g>
    <g font-size="19" font-weight="800" fill="var(--bg)" text-anchor="middle">
      <path fill="var(--ok)" d="M88 116H123L135 128V163H88Z"/><text x="111" y="146">E</text>
      <path fill="var(--warn)" d="M270 91H316V137H270Z"/><text x="293" y="121">B</text>
      <path fill="var(--bad)" d="M170 212L195 187 220 212 195 237Z"/><text x="195" y="219">W</text>
    </g>
    <text x="18" y="28" font-size="14" fill="var(--fg)">N</text>
    <path d="M24 60V34M17 43L24 34 31 43" fill="none" style="color:var(--fg)" stroke="currentColor" stroke-width="2"/>
  </svg>
  <div style="height:66px;padding:0 18px;display:flex;align-items:center;justify-content:space-between;background:var(--card)">
    <div><b style="font-size:19px;color:var(--ac2)">SW · 2 Bft</b><div style="font-size:14px">Witterung nach NO</div></div>
    <b style="color:var(--ac);font-size:16px">Wind ändern</b>
  </div>
  <div style="padding:0 18px">
    <div style="height:65px;display:flex;align-items:center;border-bottom:1px solid var(--line)">
      <b style="width:35px;color:var(--ok);font-size:22px">E</b><b style="flex:1;font:700 21px var(--font-head)">Eichenkanzel</b><b style="color:var(--ok)">passt</b>
    </div>
    <div style="height:65px;display:flex;align-items:center;border-bottom:1px solid var(--line)">
      <b style="width:35px;color:var(--warn);font-size:22px">B</b><b style="flex:1;font-size:18px">Buchenbock</b><b style="color:var(--warn)">knapp</b>
    </div>
    <div style="height:65px;display:flex;align-items:center">
      <b style="width:35px;color:var(--bad);font-size:22px">W</b><b style="flex:1;font-size:18px">Wiesenleiter</b><b style="color:var(--bad)">heute nicht</b>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1fr 1.15fr 56px 1fr .75fr;text-align:center;line-height:56px;font-size:15px;padding-bottom:24px;border-top:1px solid var(--line);background:var(--bg)">
    <b style="background:var(--card);color:var(--ac)">Karte</b><span>Strecke</span>
    <svg width="56" height="56" viewBox="0 0 56 56" style="background:var(--ac);color:var(--bg)" stroke="currentColor" stroke-width="3"><path d="M14 28H42M28 14V42"/></svg>
    <span>Ansitz</span><span>Ich</span>
  </nav>
</div>
```

### 2-a Wildzettel: Der automatisch gebildete Wildname führt das Formular an, darunter liegen direkt editierbare Feldgruppen und ganz unten eine breite Speicherfläche statt einer Navigationsleistenaktion.

```html
<div class="jk" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:48px 18px 0">
    <div style="height:56px;display:flex;align-items:center;justify-content:space-between">
      <span style="color:var(--ac2);display:flex;align-items:center;gap:8px">
        <svg width="20" height="22" viewBox="0 0 20 22" stroke="currentColor" fill="none" stroke-width="2.5"><path d="M16 2L6 11 16 20"/></svg>Zurück
      </span>
      <b style="font-size:15px">Abschuss · Eichwald</b>
    </div>
    <div style="padding:18px 0 20px;border-bottom:3px solid var(--ac)">
      <div style="color:var(--mute);font-size:13px;letter-spacing:1.6px">BEZEICHNUNG AUS DEINER AUSWAHL</div>
      <div style="font:700 31px var(--font-head);margin-top:8px">Rehbock, Jährling</div>
    </div>
    <div style="display:grid;grid-template-columns:1fr 1fr 1.15fr;gap:10px;margin-top:18px">
      <div style="padding:10px 8px;background:var(--card);border-bottom:2px solid var(--ac2)">
        <div style="font-size:13px;color:var(--mute)">Wildart</div><b style="display:block;margin-top:9px;font-size:17px">Rehwild</b>
      </div>
      <div style="padding:10px 8px;background:var(--card);border-bottom:2px solid var(--ac2)">
        <div style="font-size:13px;color:var(--mute)">Geschlecht</div><b style="display:block;margin-top:9px;font-size:17px">männl.</b>
      </div>
      <div style="padding:10px 8px;background:var(--card);border-bottom:2px solid var(--ac2)">
        <div style="font-size:13px;color:var(--mute)">Altersklasse</div><b style="display:block;margin-top:9px;font-size:17px">Jährling</b>
      </div>
    </div>
    <div style="height:91px;display:flex;align-items:center;justify-content:space-between;border-bottom:1px solid var(--line)">
      <div><b style="font-size:18px">Gewicht</b><div style="color:var(--mute);font-size:15px">aufgebrochen</div></div>
      <b style="font:700 32px var(--font-head);color:var(--ac2)">16,5 kg</b>
    </div>
    <div style="display:grid;grid-template-columns:1.45fr 1fr;gap:18px;padding:18px 0;border-bottom:1px solid var(--line)">
      <div><div style="font-size:14px;color:var(--mute)">Datum</div><b style="font-size:21px">14.12.2026</b></div>
      <div><div style="font-size:14px;color:var(--mute)">Uhrzeit</div><b style="font-size:21px">16:42</b></div>
    </div>
    <div style="display:grid;grid-template-columns:1.45fr 1fr;gap:18px;padding:18px 0;border-bottom:1px solid var(--line)">
      <div><div style="font-size:14px;color:var(--mute)">Ort oder Sitz</div><b style="font-size:19px">Eichenkanzel</b></div>
      <div><div style="font-size:14px;color:var(--mute)">Jagdart</div><b style="font-size:19px">Ansitz</b></div>
    </div>
    <div style="margin-top:22px;height:63px;display:flex;align-items:center;gap:15px;padding:0 16px;border:1px dashed var(--line);color:var(--ac2)">
      <svg width="29" height="25" viewBox="0 0 29 25" stroke="currentColor" fill="none" stroke-width="2"><path d="M2 7H8L11 3H18L21 7H27V23H2Z"/><circle cx="14.5" cy="14" r="5"/></svg>
      <b>Foto hinzufügen</b><span style="margin-left:auto;color:var(--mute);font-size:14px">optional</span>
    </div>
    <div style="color:var(--mute);font-size:14px;margin-top:18px;line-height:1.5">Wird der Strecke 2026/27 im Revier Eichwald zugeordnet.</div>
  </div>
  <div style="position:absolute;bottom:34px;left:18px;right:18px;background:var(--ac);color:var(--bg);border-radius:var(--radius);line-height:64px;text-align:center;font-size:20px;font-weight:800">Abschuss speichern</div>
</div>
```

### 2-b Ereignisspur: Statt einer nach Formularrubriken gestapelten Tabelle erzählt eine vertikale Zeitspur zuerst das Ereignis und anschließend die Bestimmung des Wildes.

```html
<div class="jk" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:48px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;height:67px">
      <b style="font:700 28px var(--font-head)">Abschuss</b>
      <span style="color:var(--ac2);font-size:16px;line-height:56px">Abbrechen</span>
    </div>
    <div style="display:flex;gap:18px">
      <svg width="22" height="242" viewBox="0 0 22 242" stroke="currentColor" fill="none" style="color:var(--ac)">
        <path stroke-width="2" d="M11 19V218"/>
        <path stroke-width="4" d="M1 19H21M1 97H21M1 175H21"/>
      </svg>
      <div style="flex:1">
        <div style="height:78px">
          <div style="font-size:14px;color:var(--mute)">Zeitpunkt</div>
          <div style="display:flex;justify-content:space-between;align-items:baseline">
            <b style="font:700 27px var(--font-head)">12.12.2026</b><b style="color:var(--ac2);font-size:22px">16:41</b>
          </div>
        </div>
        <div style="height:78px">
          <div style="font-size:14px;color:var(--mute)">Eichwald · Ort oder Sitz</div>
          <b style="font-size:22px">Eichenkanzel</b>
        </div>
        <div style="height:78px">
          <div style="font-size:14px;color:var(--mute)">Jagdart</div>
          <div style="display:flex;align-items:center;justify-content:space-between">
            <b style="font-size:21px">Ansitz</b>
            <span style="font-size:16px;color:var(--ac2)">Ändern</span>
          </div>
        </div>
      </div>
    </div>
  </div>
  <div style="background:var(--card);padding:18px 20px 20px;border-left:5px solid var(--ac2)">
    <div style="font-size:13px;letter-spacing:1.6px;color:var(--mute)">WILD BESTIMMEN</div>
    <div style="font:700 27px var(--font-head);margin:7px 0 12px">Überläufer, männl.</div>
    <div style="display:flex;align-items:center;justify-content:space-between;height:56px;border-top:1px solid var(--line)">
      <span style="color:var(--mute)">Wildart</span><b style="font-size:18px">Schwarzwild</b>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;height:56px;border-top:1px solid var(--line)">
      <div><span style="color:var(--mute);font-size:13px">Geschlecht</span><br><b>männlich</b></div>
      <div style="text-align:right"><span style="color:var(--mute);font-size:13px">Altersklasse</span><br><b>Überläufer</b></div>
    </div>
  </div>
  <div style="margin:0 20px;display:flex;justify-content:space-between;align-items:center;height:86px;border-bottom:1px solid var(--line)">
    <div><b style="font-size:18px">Aufgebrochen</b><div style="color:var(--mute);font-size:14px">Gewicht in kg</div></div>
    <b style="font:700 32px var(--font-head);color:var(--ac2)">48 kg</b>
  </div>
  <div style="margin:0 20px;display:flex;align-items:center;gap:14px;height:62px;color:var(--ac2)">
    <svg width="26" height="26" viewBox="0 0 26 26" stroke="currentColor" fill="none" stroke-width="2"><path d="M2 6H8L10 3H16L18 6H24V23H2Z"/><circle cx="13" cy="14" r="5"/></svg>
    <b>Foto ergänzen</b>
  </div>
  <div style="position:absolute;left:20px;right:20px;bottom:34px;display:flex;align-items:center;justify-content:space-between;padding:0 20px;height:64px;background:var(--ac);color:var(--bg);border-radius:var(--radius)">
    <b style="font-size:20px">Eintrag sichern</b>
    <svg width="27" height="27" viewBox="0 0 27 27" stroke="currentColor" fill="none" stroke-width="3"><path d="M3 13L10 20 24 5"/></svg>
  </div>
</div>
```

### 3-a Revierkante: Statt eines unteren Aktionsblatts schiebt sich ein seitliches, nach Tätigkeiten gegliedertes Arbeitsverzeichnis neben einen stehen bleibenden Kartenausschnitt.

```html
<div class="jk" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <svg width="121" height="763" viewBox="0 0 121 763" style="position:absolute;left:0;top:0">
    <path fill="var(--map1)" d="M0 0H121V763H0Z"/>
    <path fill="var(--map2)" d="M0 0H121V177L89 228 27 209 0 281ZM0 491L65 416 121 465V763H0Z"/>
    <path fill="var(--map3)" d="M0 602Q83 575 121 498V537Q90 599 0 630Z"/>
    <g stroke="currentColor" fill="none">
      <path style="color:var(--line)" stroke-width="5" d="M-10 407L130 216"/>
      <path style="color:var(--fg)" stroke-width="2" stroke-dasharray="9 5" d="M117 83L23 135 32 356 11 534 108 689 135 610"/>
      <path style="color:var(--ac2)" stroke-width="3" d="M62 250L118 177M93 191L118 177 112 206"/>
    </g>
    <g fill="var(--bg)" font-size="19" font-weight="800" text-anchor="middle">
      <path fill="var(--ok)" d="M39 227H73L85 239V273H39Z"/><text x="62" y="257">E</text>
      <path fill="var(--warn)" d="M53 351H99V397H53Z"/><text x="76" y="381">B</text>
      <path fill="var(--bad)" d="M18 478L42 454 66 478 42 502Z"/><text x="42" y="485">W</text>
    </g>
  </svg>
  <div style="position:absolute;left:121px;right:0;top:0;bottom:81px;border-left:3px solid var(--ac);padding:56px 18px 0">
    <div style="font-size:15px;color:var(--mute)">Eichwald · 412 ha</div>
    <div style="font:700 29px var(--font-head);margin:10px 0 30px">Eintragen</div>
    <div style="font-size:13px;letter-spacing:1.6px;color:var(--ac)">BEOBACHTUNG</div>
    <div style="padding:17px 0;border-bottom:1px solid var(--line)">
      <b style="font:700 23px var(--font-head)">Abschuss</b>
      <div style="font-size:14px;color:var(--mute);margin-top:6px">Zur Strecke hinzufügen</div>
    </div>
    <div style="padding:17px 0;border-bottom:1px solid var(--line)">
      <b style="font:700 23px var(--font-head)">Sichtung</b>
      <div style="font-size:14px;color:var(--mute);margin-top:6px">Wild notieren</div>
    </div>
    <div style="font-size:13px;letter-spacing:1.6px;color:var(--ac2);margin-top:37px">REVIERARBEIT</div>
    <div style="padding:17px 0;border-bottom:1px solid var(--line)">
      <b style="font-size:20px">Einrichtung</b>
      <div style="font-size:14px;color:var(--mute);margin-top:6px">Auf der Karte setzen</div>
    </div>
    <div style="padding:17px 0;border-bottom:1px solid var(--line)">
      <b style="font-size:20px">Reviergrenze</b>
      <div style="font-size:14px;color:var(--mute);margin-top:6px">Zeichnen oder ändern</div>
    </div>
    <div style="margin-top:30px;display:flex;align-items:center;gap:12px;color:var(--ac2);height:56px">
      <svg width="23" height="22" viewBox="0 0 23 22" stroke="currentColor" fill="none" stroke-width="2"><path d="M21 11H2M11 2L2 11 11 20"/></svg>
      <b>Zurück zur Karte</b>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1fr 1.15fr 56px 1fr .75fr;text-align:center;line-height:56px;font-size:15px;padding-bottom:24px;border-top:1px solid var(--line);background:var(--bg)">
    <span>Karte</span><span>Strecke</span>
    <svg width="56" height="56" viewBox="0 0 56 56" style="background:var(--ac);color:var(--bg)" stroke="currentColor" stroke-width="3"><path d="M17 17L39 39M39 17L17 39"/></svg>
    <span>Ansitz</span><span>Ich</span>
  </nav>
</div>
```

### 3-b Arbeitsflächen: Zwei große Eintragsaktionen stehen oberhalb einer unverdeckten Revierkarte, während räumliche Bearbeitungen unmittelbar darunter angeordnet sind.

```html
<div class="jk" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="height:71px;padding:48px 18px 0;display:flex;align-items:center;justify-content:space-between">
    <b style="font:700 26px var(--font-head)">Eichwald</b><span style="font-size:16px;color:var(--ac2);line-height:56px">Schließen</span>
  </div>
  <div style="height:85px;margin-right:22px;display:flex;align-items:center;justify-content:space-between;padding:0 20px;background:var(--ac);color:var(--bg)">
    <b style="font:700 25px var(--font-head)">Abschuss erfassen</b>
    <svg width="30" height="30" stroke="currentColor" fill="none" stroke-width="2.5" viewBox="0 0 30 30"><path d="M4 15H26M15 4V26"/></svg>
  </div>
  <div style="height:85px;margin-left:22px;margin-top:7px;display:flex;align-items:center;gap:17px;padding:0 20px;background:var(--card);border-left:4px solid var(--ac2)">
    <svg width="33" height="28" stroke="currentColor" fill="none" stroke-width="2" viewBox="0 0 33 28" style="color:var(--ac2)"><path d="M2 14Q16-6 31 14 16 34 2 14Z"/><circle cx="16" cy="14" r="5"/></svg>
    <b style="font:700 23px var(--font-head)">Sichtung notieren</b>
  </div>
  <div style="height:57px;display:flex;align-items:center;padding:0 18px;font-size:14px;color:var(--mute);letter-spacing:1.5px">AUF DER KARTE</div>
  <svg width="390" height="242" viewBox="0 0 390 242" style="display:block;font-family:var(--font)">
    <path fill="var(--map1)" d="M0 0H390V242H0Z"/>
    <path fill="var(--map2)" d="M0 0H232L178 42 152 101 49 121 0 100ZM390 47V242H202L216 193 299 164 311 71Z"/>
    <path fill="var(--map3)" d="M0 188Q70 153 167 193T390 155V177Q292 245 156 213T0 209Z"/>
    <g fill="none" stroke="currentColor">
      <path style="color:var(--line)" stroke-width="4" d="M0 160Q199 110 390 19"/>
      <path style="color:var(--fg)" stroke-width="2" stroke-dasharray="8 5" d="M40 35L257 14 351 65 318 215 116 225 25 140Z"/>
    </g>
    <g fill="var(--bg)" font-size="18" font-weight="800" text-anchor="middle">
      <path fill="var(--ok)" d="M87 67H122L133 78V113H87Z"/><text x="110" y="97">E</text>
      <path fill="var(--warn)" d="M256 65H302V111H256Z"/><text x="279" y="95">B</text>
      <path fill="var(--bad)" d="M169 155L193 131 217 155 193 179Z"/><text x="193" y="162">W</text>
    </g>
  </svg>
  <div style="padding:16px 18px 0;display:grid;grid-template-columns:1.2fr 1fr;gap:12px">
    <div style="border-top:3px solid var(--ac2);padding-top:10px;min-height:71px">
      <b style="font-size:18px">Einrichtung<br>setzen</b>
    </div>
    <div style="border-top:3px solid var(--ac2);padding-top:10px;min-height:71px">
      <b style="font-size:18px">Grenze<br>zeichnen</b>
    </div>
  </div>
  <div style="padding:0 18px;font-size:14px;color:var(--mute)">Den Ort wählst du im nächsten Schritt.</div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1fr 1.15fr 56px 1fr .75fr;text-align:center;line-height:56px;font-size:15px;padding-bottom:24px;border-top:1px solid var(--line);background:var(--bg)">
    <span>Karte</span><span>Strecke</span>
    <svg width="56" height="56" viewBox="0 0 56 56" style="background:var(--ac);color:var(--bg)" stroke="currentColor" stroke-width="3"><path d="M17 17L39 39M39 17L17 39"/></svg>
    <span>Ansitz</span><span>Ich</span>
  </nav>
</div>
```

### 4-a Streckenblatt: Ein horizontaler Wildartenvergleich mit großer Gesamtzahl ersetzt Filter-Chips und Monatsrubriken als dominierendes Element der Streckenansicht.

```html
<div class="jk" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:48px 18px 0">
    <div style="height:64px;display:flex;align-items:center;justify-content:space-between">
      <b style="font:700 29px var(--font-head)">Strecke</b>
      <b style="font-size:16px;color:var(--ac2)">Eichwald</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;height:88px;border-top:1px solid var(--line)">
      <div style="display:flex;align-items:baseline;gap:9px">
        <b style="font:700 54px var(--font-head);color:var(--ac)">14</b><b style="font-size:20px">Stück</b>
      </div>
      <div style="text-align:right"><b style="font-size:19px">2026/27</b><div style="font-size:13px;color:var(--mute)">1. April – 31. März</div></div>
    </div>
    <div style="padding:8px 0 12px;border-bottom:1px solid var(--line)">
      <div style="height:53px;display:flex;align-items:center;gap:12px">
        <span style="width:118px;font-size:16px">Rehwild</span>
        <div style="flex:1;background:var(--card);height:14px"><div style="width:100%;height:14px;background:var(--ac2)"></div></div>
        <b style="width:23px;text-align:right;font-size:22px">7</b>
      </div>
      <div style="height:53px;display:flex;align-items:center;gap:12px">
        <span style="width:118px;font-size:16px">Schwarzwild</span>
        <div style="flex:1;background:var(--card);height:14px"><div style="width:71.43%;height:14px;background:var(--ac2)"></div></div>
        <b style="width:23px;text-align:right;font-size:22px">5</b>
      </div>
      <div style="height:53px;display:flex;align-items:center;gap:12px">
        <span style="width:118px;font-size:16px">Fuchs</span>
        <div style="flex:1;background:var(--card);height:14px"><div style="width:28.57%;height:14px;background:var(--ac2)"></div></div>
        <b style="width:23px;text-align:right;font-size:22px">2</b>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;height:64px">
      <b style="font:700 20px var(--font-head)">Zuletzt erlegt</b>
      <span style="color:var(--ac2);font-size:15px">Sichtungen · 38</span>
    </div>
    <div style="display:flex;gap:14px;align-items:center;height:71px;border-top:1px solid var(--line)">
      <b style="color:var(--ac);width:55px;font-size:16px">12.12.</b>
      <div><b style="font-size:17px">Überläufer, männl.</b><div style="color:var(--mute);font-size:15px">Eichenkanzel · 48 kg</div></div>
    </div>
    <div style="display:flex;gap:14px;align-items:center;height:71px;border-top:1px solid var(--line)">
      <b style="color:var(--ac);width:55px;font-size:16px">03.12.</b>
      <div><b style="font-size:17px">Fuchs, Rüde</b><div style="color:var(--mute);font-size:15px">Wiesenleiter · Ansitz</div></div>
    </div>
    <div style="display:flex;gap:14px;align-items:center;height:71px;border-top:1px solid var(--line)">
      <b style="color:var(--ac);width:55px;font-size:16px">21.11.</b>
      <div><b style="font-size:17px">Ricke, Altersklasse 2</b><div style="color:var(--mute);font-size:15px">Buchenbock · 14 kg</div></div>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;height:64px">
      <b style="color:var(--ac2);font-size:15px">Alle 14 ansehen</b>
      <div style="background:var(--ac);color:var(--bg);padding:0 14px;line-height:56px;border-radius:var(--radius);font-weight:800">Liste teilen</div>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1fr 1.15fr 56px 1fr .75fr;text-align:center;line-height:56px;font-size:15px;padding-bottom:24px;border-top:1px solid var(--line);background:var(--bg)">
    <span>Karte</span><b style="background:var(--card);color:var(--ac)">Strecke</b>
    <svg width="56" height="56" viewBox="0 0 56 56" style="background:var(--ac);color:var(--bg)" stroke="currentColor" stroke-width="3"><path d="M14 28H42M28 14V42"/></svg>
    <span>Ansitz</span><span>Ich</span>
  </nav>
</div>
```

### 4-b Jagdjahrregister: Das Jagdjahr wird als aufklappbares Wildartenverzeichnis organisiert, nicht als chronologische Liste mit vorgeschalteten Filtern.

```html
<div class="jk" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:48px 18px 0">
    <div style="height:55px;display:flex;align-items:center;justify-content:space-between">
      <b style="color:var(--ac2);font-size:16px">Eichwald</b>
      <span style="font-size:16px">Sichtungen · 38</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:end;padding-bottom:17px">
      <div><div style="font-size:14px;color:var(--mute)">STRECKE IM JAGDJAHR</div><b style="font:700 35px var(--font-head)">2026/27</b></div>
      <b style="font-size:21px;color:var(--ac)">14 Stück</b>
    </div>
    <svg width="354" height="40" viewBox="0 0 354 40" style="font-family:var(--font);color:var(--mute)">
      <path d="M1 9H353M2 1V17M31 5V13M60 5V13M89 1V17M118 5V13M147 5V13M176 1V17M205 5V13M234 5V13M263 1V17M292 5V13M321 5V13M352 1V17" stroke="currentColor" fill="none"/>
      <g font-size="12" fill="var(--mute)"><text x="0" y="34">Apr</text><text x="78" y="34">Jul</text><text x="165" y="34">Okt</text><text x="252" y="34">Jan</text><text x="324" y="34">Mär</text></g>
    </svg>
    <div style="display:flex;align-items:center;gap:14px;height:64px;border-bottom:1px solid var(--line)">
      <svg width="18" height="20" viewBox="0 0 18 20" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 2L13 10 4 18"/></svg>
      <b style="flex:1;font:700 22px var(--font-head)">Rehwild</b><b style="font-size:23px">7</b>
    </div>
    <div style="display:flex;align-items:center;gap:14px;height:64px;color:var(--ac2)">
      <svg width="18" height="20" viewBox="0 0 18 20" fill="none" stroke="currentColor" stroke-width="2"><path d="M1 6L9 15 17 6"/></svg>
      <b style="flex:1;font:700 22px var(--font-head)">Schwarzwild</b><b style="font-size:23px">5</b>
    </div>
  </div>
  <div style="margin:0 18px;background:var(--card);border-left:4px solid var(--ac2);padding:0 14px">
    <div style="height:66px;display:flex;align-items:center;justify-content:space-between;border-bottom:1px solid var(--line)">
      <div><b>Überläufer, männl.</b><div style="font-size:14px;color:var(--mute)">Eichenkanzel · 48 kg</div></div><b style="font-size:15px">12.12.</b>
    </div>
    <div style="height:66px;display:flex;align-items:center;justify-content:space-between;border-bottom:1px solid var(--line)">
      <div><b>Frischling, weibl.</b><div style="font-size:14px;color:var(--mute)">Eichenkanzel · 22 kg</div></div><b style="font-size:15px">08.11.</b>
    </div>
    <div style="height:66px;display:flex;align-items:center;justify-content:space-between;border-bottom:1px solid var(--line)">
      <div><b>Überläufer, weibl.</b><div style="font-size:14px;color:var(--mute)">Eichenkanzel · 41 kg</div></div><b style="font-size:15px">24.10.</b>
    </div>
    <div style="line-height:53px;font-size:15px;color:var(--ac2)">2 weitere Einträge anzeigen</div>
  </div>
  <div style="margin:0 18px;display:flex;align-items:center;gap:14px;height:62px;border-bottom:1px solid var(--line)">
    <svg width="18" height="20" viewBox="0 0 18 20" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 2L13 10 4 18"/></svg>
    <b style="flex:1;font:700 22px var(--font-head)">Fuchs</b><b style="font-size:23px">2</b>
  </div>
  <div style="margin:14px 18px 0;background:var(--ac);color:var(--bg);line-height:56px;text-align:center;font-weight:800;border-radius:var(--radius)">Gesamte Strecke teilen · 14</div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1fr 1.15fr 56px 1fr .75fr;text-align:center;line-height:56px;font-size:15px;padding-bottom:24px;border-top:1px solid var(--line);background:var(--bg)">
    <span>Karte</span><b style="background:var(--card);color:var(--ac)">Strecke</b>
    <svg width="56" height="56" viewBox="0 0 56 56" style="background:var(--ac);color:var(--bg)" stroke="currentColor" stroke-width="3"><path d="M14 28H42M28 14V42"/></svg>
    <span>Ansitz</span><span>Ich</span>
  </nav>
</div>
```

### 5-a Windentscheid: Statt mit Temperatur und Stundenwetter beginnt die Seite mit dem Ergebnis des Sitzvergleichs und einer erklärenden Windrose.

```html
<div class="jk" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:48px 18px 0">
    <div style="height:56px;display:flex;align-items:center;justify-content:space-between">
      <b style="font-size:17px">Eichwald</b><span style="font-size:15px;color:var(--mute)">Heute · 14. Dezember</span>
    </div>
    <div style="font-size:14px;color:var(--mute);letter-spacing:1.4px">WINDVERGLEICH</div>
    <div style="font:700 29px var(--font-head);margin:5px 0 8px">Eichenkanzel <span style="color:var(--ok)">passt</span></div>
    <div style="display:flex;align-items:center;height:177px;gap:13px">
      <svg width="172" height="172" viewBox="0 0 172 172" style="font-family:var(--font)">
        <path fill="var(--ok)" fill-opacity=".24" d="M86 86L27 62A64 64 0 0 0 62 145Z"/>
        <g fill="none" stroke="currentColor">
          <circle cx="86" cy="86" r="63" style="color:var(--line)" stroke-width="2"/>
          <path style="color:var(--line)" d="M86 23V149M23 86H149M42 42L130 130M42 130L130 42"/>
          <path style="color:var(--ok)" stroke-width="5" d="M27 62A64 64 0 0 0 62 145"/>
          <path style="color:var(--ac2)" stroke-width="4" d="M41 131L131 41M108 46L131 41 126 64"/>
        </g>
        <g fill="var(--fg)" font-size="14" font-weight="700" text-anchor="middle">
          <text x="86" y="15">N</text><text x="86" y="168">S</text><text x="9" y="91">W</text><text x="163" y="91">O</text>
          <text x="24" y="151" fill="var(--ac2)">SW</text>
        </g>
      </svg>
      <div style="flex:1">
        <div style="font-size:14px;color:var(--mute)">Wind aus</div>
        <div style="font:700 30px var(--font-head);color:var(--ac2)">SW</div>
        <b style="font-size:19px">2 Bft</b>
        <div style="margin-top:15px;font-size:15px;line-height:1.5">Gute Richtungen<br><b style="color:var(--ok)">W und SW</b></div>
      </div>
    </div>
    <div style="display:flex;height:56px;background:var(--card);align-items:center;justify-content:space-between;padding:0 13px">
      <span style="font-size:15px">Wind von Hand</span><b style="font-size:15px;color:var(--ac2)">Quelle ändern</b>
    </div>
    <div style="height:65px;display:flex;align-items:center;justify-content:space-between;border-bottom:1px solid var(--line)">
      <div><b style="font-size:18px">Buchenbock</b><div style="font-size:14px;color:var(--mute)">Gut bei S, SO</div></div><b style="color:var(--warn)">knapp</b>
    </div>
    <div style="height:65px;display:flex;align-items:center;justify-content:space-between;border-bottom:1px solid var(--line)">
      <div><b style="font-size:18px">Wiesenleiter</b><div style="font-size:14px;color:var(--mute)">Gut bei N, NO</div></div><b style="color:var(--bad)">heute nicht</b>
    </div>
    <div style="display:flex;align-items:baseline;justify-content:space-between;margin-top:15px">
      <b style="font:700 19px var(--font-head)">Büchsenlicht</b>
      <b style="font-size:19px;color:var(--ac)">ca. 07:31 – 16:59</b>
    </div>
    <svg width="354" height="28" stroke="currentColor" style="color:var(--ac)" fill="none">
      <path stroke-width="4" d="M1 14H353"/><path stroke-width="2" d="M2 2V26M44 6V22M310 6V22M352 2V26"/>
    </svg>
    <div style="font-size:15px;display:flex;justify-content:space-between"><span>Sonne 08:12 – 16:18</span><span>Mond 22 %</span></div>
    <div style="margin-top:15px;color:var(--mute);font-size:14px;line-height:1.45">Windbewertung nach deinen Angaben am Sitz. Lichtzeiten sind Richtwerte.</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1fr 1.15fr 56px 1fr .75fr;text-align:center;line-height:56px;font-size:15px;padding-bottom:24px;border-top:1px solid var(--line);background:var(--bg)">
    <span>Karte</span><span>Strecke</span>
    <svg width="56" height="56" viewBox="0 0 56 56" style="background:var(--ac);color:var(--bg)" stroke="currentColor" stroke-width="3"><path d="M14 28H42M28 14V42"/></svg>
    <b style="background:var(--card);color:var(--ac)">Ansitz</b><span>Ich</span>
  </nav>
</div>
```

### 5-b Lichtfahrplan: Eine vertikale Tagesachse mit Dämmerungsgrenzen und ein kompakter Windvergleich ersetzen die drei übereinandergestellten Wetter- und Informationskästen.

```html
<div class="jk" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:48px 18px 0">
    <div style="display:flex;align-items:center;justify-content:space-between;height:60px">
      <b style="font:700 26px var(--font-head)">Ansitz heute</b><span style="color:var(--ac2)">Eichwald</span>
    </div>
    <div style="padding:14px 0 12px;border-top:1px solid var(--line)">
      <div style="color:var(--mute);font-size:15px">14. Dezember · Büchsenlicht bis etwa</div>
      <div style="display:flex;align-items:baseline;justify-content:space-between">
        <b style="font:700 52px var(--font-head);color:var(--ac)">16:59</b>
        <span style="font-size:17px">3 °C · bedeckt</span>
      </div>
    </div>
    <div style="height:204px;display:flex;gap:12px">
      <svg width="29" height="195" viewBox="0 0 29 195" stroke="currentColor" fill="none">
        <path style="color:var(--line)" stroke-width="3" d="M14 15V183"/>
        <path style="color:var(--ac)" stroke-width="6" d="M14 15V57M14 141V183"/>
        <path style="color:var(--ac)" stroke-width="2" d="M1 15H27M4 57H24M4 141H24M1 183H27"/>
        <path style="color:var(--ac2)" stroke-width="2" d="M4 99H24"/>
      </svg>
      <div style="flex:1;font-size:16px">
        <div style="height:42px;display:flex;gap:17px"><b style="color:var(--ac)">07:31</b><span>Dämmerungsbeginn</span></div>
        <div style="height:42px;display:flex;gap:17px"><b>08:12</b><span>Sonnenaufgang</span></div>
        <div style="height:42px;display:flex;gap:17px"><b style="color:var(--ac2)">11:04</b><span>Mondaufgang · 22 %</span></div>
        <div style="height:42px;display:flex;gap:17px"><b>16:18</b><span>Sonnenuntergang</span></div>
        <div style="height:42px;display:flex;gap:17px"><b style="color:var(--ac)">16:59</b><span>Dämmerungsende</span></div>
      </div>
    </div>
    <div style="font-size:13px;color:var(--mute);padding-bottom:14px">Bürgerliche Dämmerung · auf dem Gerät berechnet</div>
  </div>
  <div style="background:var(--card);padding:0 18px;display:flex;justify-content:space-between;align-items:center;height:76px">
    <div><div style="font-size:14px;color:var(--mute)">Wind aus Wetterdaten</div><b style="font:700 23px var(--font-head);color:var(--ac2)">SW · 2 Bft</b></div>
    <b style="font-size:16px;color:var(--ac)">Von Hand</b>
  </div>
  <div style="padding:0 18px">
    <div style="height:68px;display:flex;align-items:center;justify-content:space-between;border-bottom:1px solid var(--line)">
      <div><b style="font:700 20px var(--font-head)">Eichenkanzel</b><div style="font-size:14px;color:var(--mute)">W, SW</div></div>
      <b style="color:var(--ok);font-size:18px">passt</b>
    </div>
    <div style="height:62px;display:flex;align-items:center;justify-content:space-between;border-bottom:1px solid var(--line)">
      <div><b style="font-size:17px">Buchenbock</b><div style="font-size:14px;color:var(--mute)">S, SO</div></div>
      <b style="color:var(--warn)">knapp</b>
    </div>
    <div style="height:62px;display:flex;align-items:center;justify-content:space-between">
      <div><b style="font-size:17px">Wiesenleiter</b><div style="font-size:14px;color:var(--mute)">N, NO</div></div>
      <b style="color:var(--bad)">heute nicht</b>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1fr 1.15fr 56px 1fr .75fr;text-align:center;line-height:56px;font-size:15px;padding-bottom:24px;border-top:1px solid var(--line);background:var(--bg)">
    <span>Karte</span><span>Strecke</span>
    <svg width="56" height="56" viewBox="0 0 56 56" style="background:var(--ac);color:var(--bg)" stroke="currentColor" stroke-width="3"><path d="M14 28H42M28 14V42"/></svg>
    <b style="background:var(--card);color:var(--ac)">Ansitz</b><span>Ich</span>
  </nav>
</div>
```

### 6-a Datenhoheit: Statt Profilavatar und hervorgehobener Abozeile eröffnet die lokale Datenhaltung mit einer unmittelbar erreichbaren Dateisicherung die Verwaltungsseite.

```html
<div class="jk" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:48px 18px 0">
    <div style="height:65px;display:flex;justify-content:space-between;align-items:center">
      <b style="font:700 28px var(--font-head)">Meine Daten</b>
      <svg width="32" height="38" viewBox="0 0 32 38" stroke="currentColor" fill="none" stroke-width="2.2" style="color:var(--ac2)"><rect x="6" y="2" width="20" height="34" rx="3"/><path d="M12 6H20M13 32H19"/></svg>
    </div>
    <div style="border-left:4px solid var(--ac2);padding:4px 0 5px 14px">
      <b style="font-size:19px">Auf diesem iPhone</b>
      <div style="font-size:15px;line-height:1.45;color:var(--mute);margin-top:5px">Keine Synchronisierung durch die App. Sichere deine Revierdaten als Datei.</div>
    </div>
    <div style="margin-top:16px;display:flex;align-items:center;justify-content:space-between;height:58px;padding:0 15px;background:var(--ac);color:var(--bg);border-radius:var(--radius)">
      <b style="font-size:18px">Sicherung erstellen</b>
      <svg width="26" height="27" viewBox="0 0 26 27" stroke="currentColor" fill="none" stroke-width="2.5"><path d="M13 2V18M6 11L13 18 20 11M2 17V24H24V17"/></svg>
    </div>
    <div style="height:53px;display:flex;align-items:center;color:var(--ac2);font-weight:700">Sicherungsdatei einlesen</div>
    <div style="height:44px;display:flex;align-items:center;justify-content:space-between;border-top:1px solid var(--line)">
      <b style="font:700 20px var(--font-head)">Reviere</b>
      <span style="color:var(--ac2);font-size:15px">Verwalten</span>
    </div>
    <div style="display:flex;align-items:center;gap:14px;height:59px">
      <div style="width:7px;height:41px;background:var(--ok)"></div>
      <div style="flex:1"><b style="font-size:18px">Eichwald</b><div style="font-size:14px;color:var(--mute)">9 Einrichtungen</div></div><b>412 ha</b>
    </div>
    <div style="display:flex;align-items:center;gap:14px;height:59px">
      <div style="width:7px;height:41px;background:var(--line)"></div>
      <div style="flex:1"><b style="font-size:18px">Moorbruch</b><div style="font-size:14px;color:var(--mute)">4 Einrichtungen</div></div><b>186 ha</b>
    </div>
  </div>
  <div style="margin-top:10px;padding:14px 18px;background:var(--card)">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <b style="font-size:18px">Jahresabo</b><b style="color:var(--ac)">22,99 € / Jahr</b>
    </div>
    <div style="font-size:14px;margin-top:5px;color:var(--mute)">Verlängert sich am 21.12.2027</div>
    <div style="display:flex;justify-content:space-between;align-items:center;height:52px;font-size:15px;color:var(--ac2)">
      <b>Abo verwalten</b><span>Käufe wiederherstellen</span>
    </div>
  </div>
  <div style="padding:0 18px">
    <div style="height:54px;display:flex;align-items:center;justify-content:space-between;border-bottom:1px solid var(--line)">
      <b>Sprache</b><span style="color:var(--ac2)">Deutsch</span>
    </div>
    <div style="height:53px;display:flex;align-items:center;justify-content:space-between;font-size:15px">
      <span>Datenschutz &amp; Rechtliches</span><span style="color:var(--bad)">Löschen</span>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1fr 1.15fr 56px 1fr .75fr;text-align:center;line-height:56px;font-size:15px;padding-bottom:24px;border-top:1px solid var(--line);background:var(--bg)">
    <span>Karte</span><span>Strecke</span>
    <svg width="56" height="56" viewBox="0 0 56 56" style="background:var(--ac);color:var(--bg)" stroke="currentColor" stroke-width="3"><path d="M14 28H42M28 14V42"/></svg>
    <span>Ansitz</span><b style="background:var(--card);color:var(--ac)">Ich</b>
  </nav>
</div>
```

### 6-b Revierkonto: Statt einer allgemeinen Profil- und Einstellungsliste steht das tatsächlich genutzte Gratisrevier mit einer abzählbaren Einrichtungsgrenze und einem transparenten Tarifvergleich im Mittelpunkt.

```html
<div class="jk" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:48px 18px 0">
    <div style="display:flex;align-items:center;justify-content:space-between;height:60px">
      <b style="font:700 26px var(--font-head)">Mein Revier</b>
      <b style="color:var(--ok);font-size:17px">Gratis</b>
    </div>
    <div style="padding:14px 0;border-top:1px solid var(--line)">
      <div style="display:flex;align-items:baseline;justify-content:space-between">
        <b style="font:700 30px var(--font-head)">Eichwald</b><span style="font-size:17px">412 ha</span>
      </div>
      <div style="font-size:15px;color:var(--mute);margin-top:7px">1 Revier · 3 von 8 Einrichtungen</div>
      <svg width="354" height="43" viewBox="0 0 354 43" style="display:block">
        <g fill="var(--ac2)">
          <path d="M0 8H31L39 16V35H0Z"/>
          <path d="M45 8H76L84 16V35H45Z"/>
          <path d="M90 8H121L129 16V35H90Z"/>
        </g>
        <g fill="none" stroke="currentColor" style="color:var(--line)" stroke-width="2">
          <path d="M136 9H166L173 16V34H136Z"/>
          <path d="M181 9H211L218 16V34H181Z"/>
          <path d="M226 9H256L263 16V34H226Z"/>
          <path d="M271 9H301L308 16V34H271Z"/>
          <path d="M316 9H346L353 16V34H316Z"/>
        </g>
      </svg>
      <div style="color:var(--ac2);font-weight:700;line-height:48px">Revier verwalten</div>
    </div>
  </div>
  <div style="background:var(--card);padding:17px 18px">
    <b style="font:700 22px var(--font-head)">Wenn du mehr brauchst</b>
    <div style="font-size:15px;line-height:1.45;color:var(--mute);margin-top:7px">Weitere Reviere oder mehr als acht Einrichtungen mit Abo.</div>
    <div style="display:flex;align-items:center;justify-content:space-between;height:54px;border-bottom:1px solid var(--line)">
      <span>Jahresabo</span><b style="font-size:19px">22,99 € / Jahr</b>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;height:54px">
      <span>Monatsabo</span><b style="font-size:19px">2,99 € / Monat</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;height:56px">
      <b style="color:var(--ac)">Abo ansehen</b>
      <span style="font-size:14px;color:var(--ac2)">Käufe wiederherstellen</span>
    </div>
  </div>
  <div style="padding:11px 18px 0">
    <b style="font:700 20px var(--font-head)">Daten &amp; Gerät</b>
    <div style="font-size:14px;color:var(--mute);margin-top:4px">Revierdaten lokal auf diesem iPhone.</div>
    <div style="display:flex;justify-content:space-between;align-items:center;height:53px;color:var(--ac2);font-size:15px;border-bottom:1px solid var(--line)">
      <b>Datei sichern</b><b>Datei einlesen</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;height:53px;border-bottom:1px solid var(--line)">
      <b>Sprache</b><span style="color:var(--ac2)">Deutsch</span>
    </div>
    <div style="line-height:49px;font-size:15px">Datenschutz &amp; Rechtliches</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1fr 1.15fr 56px 1fr .75fr;text-align:center;line-height:56px;font-size:15px;padding-bottom:24px;border-top:1px solid var(--line);background:var(--bg)">
    <span>Karte</span><span>Strecke</span>
    <svg width="56" height="56" viewBox="0 0 56 56" style="background:var(--ac);color:var(--bg)" stroke="currentColor" stroke-width="3"><path d="M14 28H42M28 14V42"/></svg>
    <span>Ansitz</span><b style="background:var(--card);color:var(--ac)">Ich</b>
  </nav>
</div>
```

## 3. Empfehlung je Bildschirm nach A–F

**Vorbehalt:** Der Auftrag nennt die Gewichte, definiert aber nicht, wofür A–F stehen. Ich werde keine angeblich vorgegebenen Bewertungskriterien erfinden. Für eine trotzdem entscheidungsfähige Empfehlung verwende ich folgende ausdrücklich eigene Zuordnung.

| Kriterium | Gewicht | Meine Operationalisierung |
|---|---:|---|
| A | 25 % | Bedienbarkeit draußen: Trefferflächen, Handschuhe, geringe Präzisionsanforderungen |
| B | 20 % | Aufgabenerfüllung: Wie unmittelbar wird das eigentliche Nutzerproblem gelöst? |
| C | 15 % | Lesbarkeit, Orientierung und Informationshierarchie |
| D | 10 % | Eigenständigkeit gegenüber dem Marktführer |
| E | 20 % | Vertrauen, Verständlichkeit, Fehlervermeidung und ehrliche Monetarisierung |
| F | 10 % | Umsetzbarkeit, Sprachreserve, Skalierung auf unterschiedliche Datenmengen |

Bewertung von 1 bis 10. **Sämtliche Einzelnoten sind fachliche Schätzungen, keine Messwerte.** Der gewichtete Gesamtwert ist daraus rechnerisch abgeleitet.

### Bewertungsmatrix

| Bildschirm | Variante | A | B | C | D | E | F | Gesamt / 10 |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 1 Karte | **a – Windfeder** | 9 | 9 | 9 | 9 | 8 | 8 | **8,70** |
| | b – Sitzregister | 8 | 9 | 9 | 9 | 9 | 6 | 8,45 |
| 2 Abschuss | **a – Wildzettel** | 9 | 9 | 9 | 8 | 9 | 7 | **8,70** |
| | b – Ereignisspur | 8 | 8 | 8 | 9 | 9 | 8 | 8,30 |
| 3 Plus | **a – Revierkante** | 9 | 9 | 9 | 10 | 9 | 7 | **8,90** |
| | b – Arbeitsflächen | 9 | 8 | 8 | 9 | 8 | 7 | 8,25 |
| 4 Strecke | **a – Streckenblatt** | 9 | 9 | 9 | 9 | 9 | 8 | **8,90** |
| | b – Jagdjahrregister | 8 | 8 | 8 | 9 | 9 | 8 | 8,30 |
| 5 Ansitz | **a – Windentscheid** | 9 | 10 | 9 | 10 | 9 | 8 | **9,20** |
| | b – Lichtfahrplan | 8 | 8 | 9 | 9 | 9 | 8 | 8,45 |
| 6 Ich | a – Datenhoheit | 9 | 9 | 9 | 8 | 10 | 8 | 9,00 |
| | **b – Revierkonto** | 9 | 9 | 9 | 10 | 10 | 8 | **9,20** |

### 1. Karte – Empfehlung: a, Windfeder

| Kriterium | Begründung |
|---|---|
| A | Die flächige Karte bleibt ein zusammenhängendes Bediengebiet. Große Sitzmarken statt kleiner Punkte. |
| B | Revier, Wind, ausgewählter Sitz und Dämmerungsende sind unmittelbar sichtbar. |
| C | Drei klar unterscheidbare Ebenen: Revierkopf, räumliche Darstellung, ausgewählter Sitz. |
| D | Witterungsfeder, gekappte Reviermarken und Lichtsaum bilden eine erkennbare eigene Bildsprache. |
| E | Windquelle und gute Richtungen sind nachvollziehbar. Das Urteil steht nicht allein als unerklärtes Farbsignal da. |
| F | Die Karte skaliert besser auf 25 Einrichtungen als das ständig ausgeklappte Sitzregister von b. |

**Mein Einwand gegen b:** Das sieht mit drei Sitzen ausgezeichnet aus. Mit zwölf Sitzen entsteht entweder eine zweite scrollende Oberfläche oder eine versteckte Rangfolge. Außerdem nimmt b der Ansitzseite ihre wichtigste Aufgabe ab. Die beiden Tabs würden sich unnötig kannibalisieren.

**Vor Umsetzung ändern:** Standort, Kartensuche und Kartenoptionen müssen erreichbar sein. Ich würde sie als aufrufbare Werkzeugleiste ergänzen, nicht die permanente Suchleiste des Vergleichs übernehmen. Die sichtbaren Markensymbole brauchen in der nativen Umsetzung großzügige, von der gezeichneten Form unabhängige Trefferflächen.

### 2. Abschuss – Empfehlung: a, Wildzettel

| Kriterium | Begründung |
|---|---|
| A | Ein großer Speicherknopf unten ist wesentlich verlässlicher zu treffen als ein kleiner Textknopf oben rechts. |
| B | Der automatisch zusammengesetzte Wildname bestätigt sofort, was eingetragen wird. |
| C | Gewicht, Zeitpunkt und Zuordnung lassen sich abschnittsweise kontrollieren. |
| D | Der Wildname als Hauptelement und die Feldmatrix lösen sich deutlich vom gewöhnlichen iOS-Listenformular. |
| E | Zusammenfassung und sichtbare Jagdjahreszuordnung verringern das Risiko einer falschen Eintragung. |
| F | Die drei nebeneinanderstehenden Bestimmungsfelder sind der Schwachpunkt. Lange Übersetzungen müssen auf zwei Zeilen oder in eine andere Anordnung wechseln können. |

**Der eigentliche Produktgewinn ist nicht das schönere Formular.** Es ist die automatische, fachlich korrekte Bezeichnung ohne zusätzliche manuelle Texteingabe.

Dafür braucht es ein geprüftes Datenmodell. Keine bloße Verkettung von Wildart, Geschlecht und Altersklasse. Deutsche und österreichische Bezeichnungen sowie regionale Unterschiede gehören fachlich validiert.

Bei b gefällt mir die Ereignisspur. Sie verbraucht jedoch Platz für eine Reihenfolge, die der Nutzer nicht unbedingt braucht.

### 3. Plus-Menü – Empfehlung: a, Revierkante

| Kriterium | Begründung |
|---|---|
| A | Großzügige, durchgehende Aktionsflächen. Keine kleinen sekundären Symbolziele. |
| B | Trennung zwischen Einträgen und Änderungen an der Revierkarte ist unmittelbar verständlich. |
| C | Die vier Aktionen haben eine eindeutige Lesereihenfolge und jeweils einen erklärenden Untertitel. |
| D | Die seitliche Bildschirmteilung ist die deutlichste strukturelle Abweichung vom Vergleichsmenü. |
| E | Keine Handlung wird durch einen übermächtigen gelben Hauptknopf zum vermeintlichen Standard erklärt. |
| F | Der schmale Aktionsbereich benötigt bei langen Übersetzungen mehrzeilige Texte und gegebenenfalls Scrollbarkeit. |

**Widerspruch zu b:** „Abschuss erfassen“ als einzige große gelbe Fläche sieht entschlossen aus, ist aber ohne Nutzungsdaten eine willkürliche Priorisierung. Sichtungen könnten erheblich häufiger eingetragen werden. Das wissen wir nicht.

Die Gewichtung sollte erst nach tatsächlicher Nutzung entschieden werden. Bis dahin ist a die neutralere und belastbarere Lösung.

In der Umsetzung würde ich die Gruppenüberschrift „Beobachtung“ in **„Einträge“** ändern. Ein Abschuss und eine Sichtung sind unterschiedliche Vorgänge; die gemeinsame Rubrik sollte beide sauber umfassen.

### 4. Strecke – Empfehlung: a, Streckenblatt

| Kriterium | Begründung |
|---|---|
| A | Ganze Balkenzeilen können als Filter dienen. Das trifft sich besser als einzelne kleine Filter-Chips. |
| B | Gesamtstrecke und Zusammensetzung sind ohne Interaktion erfassbar. Die Liste ist unmittelbar erreichbar. |
| C | Zahlen bleiben sichtbar; die Balken ergänzen sie lediglich. Keine Interpretation eines Kreisdiagramms erforderlich. |
| D | Die quantitative Darstellung und das vorangestellte Datum verändern die gesamte visuelle Grammatik. |
| E | Absolute Werte statt dekorativer Prozentangaben. Die Aggregation ist anhand der Einträge kontrollierbar. |
| F | Balken lassen sich leicht für weitere Wildarten ergänzen. Ab vielen Arten ist eine eingeklappte Übersicht erforderlich. |

**Wichtig:** Die Balken stellen hier einen Vergleich relativ zur häufigsten Wildart dar. Sie sind keine Abschussplanerfüllung. Die App sollte keine Zielerreichung suggerieren, wenn keine belastbaren Ziele hinterlegt sind.

Variante b hat eine gute Idee: das gegliederte Wildartenregister. Diese würde ich als alternative Sortierung der vollständigen Liste behalten, aber nicht zum ersten Streckenbildschirm machen.

Für die Funktion „Liste teilen“ würde ich vor dem Export eine verständliche Vorschau vorsehen. Standardmäßig sollten sensible Ortsangaben und Fotos nicht ungefragt Bestandteil der geteilten Datei sein.

### 5. Ansitz – Empfehlung: a, Windentscheid

| Kriterium | Begründung |
|---|---|
| A | Das Resultat ist in großer Schrift lesbar, ohne dass der Nutzer eine Wettertabelle entschlüsseln muss. |
| B | Die Seite beantwortet ihre namensgebende Frage direkt. |
| C | Windrose, Quelle, weitere Sitze und Lichtzeiten bilden eine klare Hierarchie. |
| D | Eine ergebnisorientierte Winddarstellung ist wesentlich eigenständiger als die bekannte Wetter-App-Abfolge. |
| E | Die Grundlage des Vergleichs ist sichtbar; die Aussage wird als Bewertung nach hinterlegten Angaben eingeordnet. |
| F | Die Komponenten lassen sich unabhängig voneinander erweitern. Wetterdetails können eine nachgeordnete Ansicht erhalten. |

**Das ist für mich der stärkste der zwölf Entwürfe.** Nicht wegen der Windrose, sondern weil die Seite eine Entscheidungshilfe statt einer weiteren allgemeinen Wetterübersicht anbietet.

Drei verbindliche Korrekturen vor der Umsetzung:

1. **„Passt“ ist keine umfassende Empfehlung.** Die Bewertung bezieht sich ausdrücklich auf den Vergleich mit den hinterlegten Windrichtungen. Die App darf daraus keine allgemeine Sicherheits- oder Erfolgsaussage machen.
2. **„Knapp“ braucht eine dokumentierte, fachlich geprüfte Definition.** Die Zuordnung im Entwurf ist illustrativ. Im Auftrag fehlt eine verbindliche Bewertungsregel.
3. **Die Lichtzeiten bleiben Richtwerte.** Bürgerliche Dämmerung ist kein automatischer Nachweis rechtlicher Zulässigkeit oder ausreichender Sicht.

Variante b würde ich als vertiefende Ansicht „Sonne & Mond
