# Gegenlesen: frage-design-wohnidee-entwurf-1

Stand: 2026-12-14 18:09 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-Ergebnis-L.jpg docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-Fahrplan-L.jpg docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-MeineRaeume-L.jpg docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-Menüleiste-L.jpg docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-Profil-L.jpg docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-Startseite-L.jpg docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-StilundBudget-L.jpg · geschätzte Kosten: 1.00 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil

**Sicher:** Der Marktführer setzt in den vorliegenden Bildschirmfotos auf Bildraster, rote Hauptaktionen, abgerundete Flächen und weitgehend unkommentierte Bildergebnisse. Wohnidee hat mit dem umsetzbaren, bepreisten Fahrplan einen wesentlich besseren Ansatzpunkt für eine eigene Identität als mit einem weiteren Bildgenerator.

**Aus dem Gedächtnis:** Fraunces und DM Sans sind bei Google Fonts verfügbar. **Entwurf und Schätzung:** Die Gestaltung, Beispielräume, Einrichtungspreise und Nutzungsstände sind eigens für diesen Entwurf entwickelt. Die Datenschutzangaben übernehme ich aus dem Auftrag; ihre technische Richtigkeit ist damit nicht überprüft.

```json
{
  "name": "Webkante",
  "inspiration": "Die Musterbücher einer Möbelstoffweberei: Jacquardgewebe, angeschnittene Stoffbahnen, farbige Webkanten, eingewebte Herstellerzeichen und groß gesetzte Kollektionsnamen.",
  "text": "Wohnidee soll sich anfühlen wie ein aufgeschlagenes Stoffmusterbuch, in dem man Materialien auswählt und zugleich eine Einrichtung plant. Das aus zwei Fäden gezeichnete W und die fünf unterschiedlich langen Stoffenden bilden die beiden wiederkehrenden Markenzeichen; Preisangaben und Fortschritt werden unmittelbar in diese Formensprache übersetzt.",
  "fonts": [
    "Fraunces:400,500,600,700",
    "DM Sans:400,500,600,700"
  ],
  "vars": {
    "--bg": "#F5F3FA",
    "--fg": "#191B26",
    "--mute": "#59596D",
    "--ac": "#A81051",
    "--ac2": "#86CEE3",
    "--card": "#FFFFFF",
    "--line": "#C8C5D4",
    "--tint": "#E5DDF8",
    "--onac": "#FFFFFF",
    "--radius": "2px",
    "--font": "'DM Sans', sans-serif",
    "--font-head": "'Fraunces', serif",
    "--mono": "'DM Sans', sans-serif",
    "--hw": "600",
    "--tt": "uppercase",
    "--bw": "1px",
    "--sh": "none",
    "--deco": "polygon(0 0,100% 0,calc(100% - 6px) 25%,100% 50%,calc(100% - 6px) 75%,100% 100%,0 100%)"
  }
}
```

Die Ziffern verwenden DM Sans mit tabellarischer Laufweite statt einer dritten Schriftfamilie. Für die folgenden HTML-Fragmente werden die beiden geladenen Schriftfamilien und die global gesetzten CSS-Variablen aus dem JSON vorausgesetzt.

## 2. Bildschirmvarianten

### Startseite – A1 – Das aufgeschlagene Musterbuch

Statt eines Werkzeugrasters eröffnet eine einzige raumbezogene Illustration mit eingewebtem W, fünf Stoffenden und einer unmissverständlichen ersten Handlung die App.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:54px;left:22px;right:22px;display:flex;align-items:center;gap:10px">
    <svg width="43" height="35" viewBox="0 0 43 35">
      <path d="M3 4L12 30L22 5L31 30L40 4" fill="none" stroke="var(--ac)" stroke-width="5"/>
      <path d="M2 15H15M19 15H27M31 15H41" stroke="var(--ac2)" stroke-width="4"/>
      <path d="M6 23H11M15 23H29M33 23H37" stroke="var(--fg)" stroke-width="2"/>
    </svg>
    <b style="font:var(--hw) 29px/1 var(--font-head)">Wohnidee</b>
  </header>
  <div style="position:absolute;top:119px;left:22px;font:var(--hw) 46px/1.04 var(--font-head);letter-spacing:-1.6px">
    Dein Zimmer,<br>dein Plan.
  </div>
  <svg style="position:absolute;top:236px;left:0" width="368" height="217" viewBox="0 0 368 217" aria-label="Wohnzimmer mit Sessel und Fenster">
    <path fill="var(--tint)" d="M0 0H368V217H0Z"/>
    <path fill="var(--card)" d="M245 0H350V157H245Z"/>
    <path fill="var(--ac2)" d="M253 0H342V148H253Z"/>
    <path stroke="var(--card)" stroke-width="6" d="M297 0V148M253 79H342"/>
    <path fill="var(--fg)" d="M0 162H368V217H0Z"/>
    <path fill="var(--mute)" d="M0 178L368 164V217H0Z"/>
    <path fill="var(--ac)" d="M230 0H254L248 159H220Z"/>
    <path d="M236 3L229 157M244 3L240 157" stroke="var(--onac)" stroke-width="2"/>
    <path fill="var(--card)" d="M31 24H119V111H31Z"/>
    <path fill="var(--ac2)" d="M41 35H108V100H41Z"/>
    <path fill="var(--fg)" d="M41 100L72 45L108 100Z"/>
    <circle cx="89" cy="51" r="11" fill="var(--ac)"/>
    <path stroke="var(--fg)" stroke-width="7" d="M77 151L69 196M167 151L178 196"/>
    <path fill="var(--ac)" d="M60 117Q48 71 79 68H147Q179 68 170 121L160 148H76Z"/>
    <path fill="var(--card)" d="M81 86H146L152 127H76Z"/>
    <path stroke="var(--ac2)" stroke-width="5" d="M88 88L81 123M104 88L97 123M120 88L113 123M136 88L129 123"/>
    <path fill="var(--ac)" d="M48 116Q60 108 75 124H155Q179 105 190 119L177 163H61Z"/>
    <path fill="var(--tint)" d="M65 129H172L162 143H73Z"/>
    <path stroke="var(--fg)" stroke-width="5" d="M220 139V195M257 139V195"/>
    <path fill="var(--card)" d="M205 132H271V142H205Z"/>
    <path fill="var(--ac2)" d="M226 105H250V132H226Z"/>
    <path stroke="var(--fg)" stroke-width="3" d="M238 105L232 83M238 105L250 89"/>
  </svg>
  <svg style="position:absolute;top:426px;right:22px" width="119" height="52" viewBox="0 0 119 52">
    <path fill="var(--card)" d="M0 0H21V30L10 37L0 30Z"/>
    <path fill="var(--tint)" d="M24 0H45V42L34 49L24 42Z"/>
    <path fill="var(--ac2)" d="M48 0H69V25L58 32L48 25Z"/>
    <path fill="var(--ac)" d="M72 0H93V37L82 44L72 37Z"/>
    <path fill="var(--fg)" d="M96 0H117V21L106 28L96 21Z"/>
  </svg>
  <div style="position:absolute;top:492px;left:22px;right:28px;font-size:18px;line-height:1.45">
    Ein Foto genügt. Du erfährst, was bleiben kann und was die Änderungen kosten.
  </div>
  <div style="position:absolute;top:584px;left:22px;right:22px;height:62px;background:var(--ac);color:var(--onac);clip-path:var(--deco);display:flex;align-items:center;padding:0 20px;gap:15px;font-size:19px;font-weight:700">
    <svg width="31" height="28" viewBox="0 0 31 28" fill="none" stroke="var(--onac)" stroke-width="2">
      <path d="M2 7H9L12 3H20L23 7H29V25H2Z"/>
      <circle cx="15.5" cy="16" r="6"/>
    </svg>
    Zimmer fotografieren
  </div>
  <div style="position:absolute;top:662px;left:22px;font-weight:700">3 Vorschläge gratis</div>
  <div style="position:absolute;top:694px;left:22px;color:var(--mute);font-size:14px">Dein Foto wird nicht gespeichert.</div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:106px;background:var(--fg);color:var(--card);display:flex;justify-content:space-around;text-align:center;font-size:14px">
    <div style="width:100px;border-top:5px solid var(--ac2);padding-top:12px;color:var(--ac2);font-weight:700">
      <svg width="30" height="25" viewBox="0 0 30 25" fill="none" stroke="var(--ac2)" stroke-width="2"><path d="M2 3L8 22L15 4L22 22L28 3M2 12H28"/></svg><br>Start
    </div>
    <div style="width:100px;padding-top:17px">
      <svg width="30" height="25" viewBox="0 0 30 25" fill="none" stroke="var(--card)" stroke-width="2"><path d="M5 22V3H19V22M10 22V8H25V22M2 22H28M20 14H23"/></svg><br>Räume
    </div>
    <div style="width:100px;padding-top:17px">
      <svg width="30" height="25" viewBox="0 0 30 25" fill="none" stroke="var(--card)" stroke-width="2"><circle cx="15" cy="8" r="5"/><path d="M4 23V19Q15 11 26 19V23M8 23H22"/></svg><br>Profil
    </div>
  </nav>
</div>
```

### Startseite – A2 – Das laufende Wohnprojekt

Anders als die permanente Werkzeugauswahl des Marktführers gewichtet diese Startseite den letzten Arbeitsstand und die Aufnahme eines weiteren Zimmers unterschiedlich stark.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <div style="position:absolute;inset:0 0 auto 0;height:337px;background:var(--fg);color:var(--card)">
    <div style="position:absolute;top:53px;left:22px;display:flex;gap:12px;align-items:center">
      <svg width="42" height="34" viewBox="0 0 43 35">
        <path d="M3 4L12 30L22 5L31 30L40 4" fill="none" stroke="var(--card)" stroke-width="5"/>
        <path d="M2 15H15M19 15H27M31 15H41" stroke="var(--ac2)" stroke-width="4"/>
        <path d="M6 23H11M15 23H29M33 23H37" stroke="var(--ac2)" stroke-width="2"/>
      </svg>
      <b style="font:var(--hw) 28px/1 var(--font-head)">Wohnidee</b>
    </div>
    <div style="position:absolute;top:116px;left:22px;font:var(--hw) 39px/1.09 var(--font-head)">Ein weiteres<br>Zimmer planen?</div>
    <div style="position:absolute;top:232px;left:22px;background:var(--ac2);color:var(--fg);padding:17px 27px 17px 18px;clip-path:var(--deco);display:flex;align-items:center;gap:15px;font-weight:700;font-size:17px">
      <svg width="25" height="23" viewBox="0 0 28 25" stroke="var(--fg)" stroke-width="2" fill="none"><path d="M2 7H8L11 3H17L20 7H26V23H2Z"/><circle cx="14" cy="15" r="5"/></svg>
      Neues Foto aufnehmen
    </div>
    <div style="position:absolute;top:303px;left:22px;font-size:14px;color:var(--ac2)">Noch 1 von 3 Vorschlägen gratis</div>
  </div>
  <svg style="position:absolute;right:20px;top:311px" width="106" height="64" viewBox="0 0 106 64">
    <path fill="var(--card)" d="M0 0H18V40L9 47L0 40Z"/>
    <path fill="var(--tint)" d="M22 0H40V51L31 58L22 51Z"/>
    <path fill="var(--ac2)" d="M44 0H62V34L53 41L44 34Z"/>
    <path fill="var(--ac)" d="M66 0H84V46L75 53L66 46Z"/>
    <path fill="var(--fg)" d="M88 0H106V30L97 37L88 30Z"/>
  </svg>
  <div style="position:absolute;top:390px;left:22px;letter-spacing:2px;text-transform:var(--tt);font-size:12px;font-weight:700;color:var(--mute)">Zuletzt bearbeitet</div>
  <div style="position:absolute;top:420px;left:22px;font:var(--hw) 35px/1.12 var(--font-head)">Wohnzimmer</div>
  <svg style="position:absolute;top:477px;left:22px" width="134" height="136" viewBox="0 0 134 136">
    <path fill="var(--tint)" d="M0 0H134V136H0Z"/>
    <path fill="var(--ac2)" d="M87 0H122V91H87Z"/>
    <path stroke="var(--card)" stroke-width="4" d="M104 0V91M87 47H122"/>
    <path fill="var(--fg)" d="M0 99H134V136H0Z"/>
    <path stroke="var(--mute)" stroke-width="5" d="M32 93L26 124M80 93L88 124"/>
    <path fill="var(--ac)" d="M21 75Q15 33 36 33H68Q88 33 81 76L94 70L88 102H20L12 70Z"/>
    <path fill="var(--card)" d="M32 49H70V77H32Z"/>
    <path stroke="var(--ac2)" stroke-width="4" d="M40 49V77M50 49V77M60 49V77"/>
    <path fill="var(--tint)" d="M27 80H80V87H27Z"/>
  </svg>
  <div style="position:absolute;top:476px;left:174px;right:20px">
    <div style="font-size:15px;color:var(--mute)">Als Nächstes</div>
    <div style="font-size:20px;font-weight:700;line-height:1.2;margin-top:6px">Leselampe auswählen</div>
    <div style="margin-top:19px;display:flex;gap:4px;height:11px">
      <span style="flex:1;background:var(--ac)"></span><span style="flex:1;background:var(--line)"></span><span style="flex:1;background:var(--line)"></span><span style="flex:1;background:var(--line)"></span>
    </div>
    <div style="margin-top:7px;font-size:14px">1 von 4 erledigt</div>
  </div>
  <div style="position:absolute;top:645px;left:22px;right:22px;border-top:var(--bw) solid var(--fg);padding-top:16px;display:flex;justify-content:space-between;align-items:center">
    <b style="font-size:18px;color:var(--ac)">Fahrplan fortsetzen</b>
    <svg width="43" height="20" viewBox="0 0 43 20" fill="none" stroke="var(--ac)" stroke-width="2"><path d="M0 10H40M30 1L40 10L30 19"/></svg>
  </div>
  <nav style="position:absolute;bottom:32px;left:18px;right:18px;height:65px;border-top:2px solid var(--fg);display:flex;align-items:center;justify-content:space-between;font-weight:700">
    <span style="background:var(--ac);color:var(--onac);clip-path:var(--deco);padding:13px 26px 13px 18px">Start</span>
    <span style="padding:13px">Räume</span>
    <span style="padding:13px">Profil</span>
  </nav>
</div>
```

### Stil und Budget – A1 – Die Stoffauswahl

An die Stelle des dreispaltigen Bilderrasters und des isolierten Weiter-Knopfs treten eine große ausgewählte Materialprobe, direkt vergleichbare Alternativen und ein gleichzeitig sichtbares Budget.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <div style="position:absolute;top:55px;left:22px;right:22px;display:flex;align-items:center;gap:12px">
    <svg width="26" height="20" viewBox="0 0 26 20" fill="none" stroke="var(--fg)" stroke-width="2"><path d="M25 10H2M12 1L2 10L12 19"/></svg>
    <span style="font-weight:600">Wohnzimmer</span>
    <span style="margin-left:auto;color:var(--ac);font-size:15px">Foto ändern</span>
  </div>
  <div style="position:absolute;top:111px;left:22px;font:var(--hw) 37px/1.1 var(--font-head)">Was gefällt dir?</div>
  <div style="position:absolute;top:175px;left:22px;right:22px;height:194px;background:var(--tint)">
    <svg width="158" height="194" viewBox="0 0 158 194">
      <path fill="var(--ac2)" d="M0 0H158V194H0Z"/>
      <path stroke="var(--card)" stroke-width="2" d="M0 18H158M0 38H158M0 58H158M0 78H158M0 98H158M0 118H158M0 138H158M0 158H158M0 178H158"/>
      <path fill="var(--fg)" d="M0 160H158V194H0Z"/>
      <path stroke="var(--fg)" stroke-width="7" d="M42 132L30 181M111 132L125 181"/>
      <path fill="var(--ac)" d="M26 92Q15 32 45 32H101Q131 32 119 92L137 82L129 137H26L14 82Z"/>
      <path fill="var(--tint)" d="M36 99H121L115 113H42Z"/>
      <path fill="var(--card)" d="M48 54H99L105 95H43Z"/>
      <path stroke="var(--ac)" stroke-width="3" d="M58 55L54 93M70 55L66 93M82 55L78 93M94 55L90 93"/>
    </svg>
    <div style="position:absolute;left:173px;top:17px;right:10px">
      <div style="display:flex;gap:7px;align-items:center;font-size:13px;font-weight:700;color:var(--ac)">
        <svg width="17" height="15" viewBox="0 0 17 15" stroke="var(--ac)" stroke-width="2" fill="none"><path d="M1 7L6 12L16 2"/></svg>
        Ausgewählt
      </div>
      <div style="font:var(--hw) 25px/1.09 var(--font-head);margin-top:19px">Mid-Century</div>
      <div style="font-size:15px;line-height:1.4;margin-top:13px">Schmale Beine, klare Linien und kräftige Stoffe.</div>
    </div>
  </div>
  <div style="position:absolute;top:388px;left:22px;right:22px;display:flex;align-items:center;gap:17px;font-size:14px;font-weight:600">
    <span>Japandi</span><span>Landhaus</span><span style="margin-left:auto;color:var(--ac);border-bottom:var(--bw) solid var(--ac)">Alle 16 Stile</span>
  </div>
  <div style="position:absolute;top:454px;left:22px;right:22px;border-top:2px solid var(--fg);padding-top:19px;display:flex;align-items:baseline;justify-content:space-between">
    <span style="font:var(--hw) 28px/1.1 var(--font-head)">Dein Budget</span>
    <b style="font-size:31px;color:var(--ac);font-variant-numeric:tabular-nums">300 €</b>
  </div>
  <div style="position:absolute;top:533px;left:22px;right:22px;font-size:15px;color:var(--mute)">Wie viel möchtest du höchstens ausgeben?</div>
  <svg style="position:absolute;top:574px;left:22px" width="346" height="40" viewBox="0 0 346 40">
    <path stroke="var(--line)" stroke-width="8" d="M1 20H345"/>
    <path stroke="var(--ac)" stroke-width="8" d="M1 20H173"/>
    <path fill="var(--fg)" d="M162 2H184V29L173 38L162 29Z"/>
    <path stroke="var(--card)" stroke-width="2" d="M169 8V26M177 8V26"/>
  </svg>
  <div style="position:absolute;top:622px;left:22px;right:22px;display:flex;justify-content:space-between;font-size:14px;color:var(--mute)">
    <span>0 €</span><span>600 €</span>
  </div>
  <div style="position:absolute;top:663px;left:22px;font-size:15px;font-weight:700;color:var(--ac)">Anderen Betrag eingeben</div>
  <div style="position:absolute;bottom:79px;left:22px;right:22px;padding:19px 20px;background:var(--ac);color:var(--onac);clip-path:var(--deco);display:flex;justify-content:space-between;align-items:center;font-size:18px;font-weight:700">
    Vorschlag erstellen
    <svg width="33" height="19" viewBox="0 0 33 19" stroke="var(--onac)" fill="none" stroke-width="2"><path d="M0 9H30M21 1L30 9L21 17"/></svg>
  </div>
  <div style="position:absolute;bottom:41px;left:22px;font-size:14px;color:var(--mute)">Dieser Vorschlag ist gratis.</div>
</div>
```

### Stil und Budget – A2 – Erst der finanzielle Rahmen

Diese Variante beginnt mit einem editierbaren Höchstbetrag und verwendet anschließend textile Stilproben in einer vertikalen Auswahlliste statt der gleichförmigen Fotokacheln des Marktführers.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <section style="position:absolute;top:0;left:0;right:0;height:306px;background:var(--fg);color:var(--card)">
    <div style="position:absolute;top:55px;left:22px;display:flex;align-items:center;gap:13px">
      <svg width="26" height="20" viewBox="0 0 26 20" stroke="var(--card)" stroke-width="2" fill="none"><path d="M25 10H2M12 1L2 10L12 19"/></svg>
      Wohnzimmer
    </div>
    <div style="position:absolute;top:108px;left:22px;font:var(--hw) 28px/1.12 var(--font-head)">Wie viel darf es kosten?</div>
    <div style="position:absolute;left:22px;top:148px;right:22px;display:flex;align-items:baseline;gap:20px">
      <b style="font-size:56px;letter-spacing:-2px;line-height:1.2;font-variant-numeric:tabular-nums">300 €</b>
      <span style="font-size:15px;color:var(--ac2);border-bottom:var(--bw) solid var(--ac2)">Betrag ändern</span>
    </div>
    <div style="position:absolute;top:235px;left:22px;right:22px;display:flex;align-items:center;justify-content:space-between;font-weight:600;font-size:15px">
      <span style="padding:10px 9px">0 €</span>
      <span style="padding:10px 9px">100 €</span>
      <span style="background:var(--ac2);color:var(--fg);padding:10px 18px;clip-path:var(--deco)">300 €</span>
      <span style="padding:10px 9px">500 €</span>
    </div>
  </section>
  <div style="position:absolute;top:341px;left:22px;right:22px;display:flex;align-items:baseline;justify-content:space-between">
    <span style="font:var(--hw) 30px/1.1 var(--font-head)">Welcher Stil?</span>
    <b style="font-size:15px;color:var(--ac)">Alle 16 ansehen</b>
  </div>
  <div style="position:absolute;top:401px;left:22px;right:22px;height:86px;display:flex;align-items:center;gap:17px;border-top:var(--bw) solid var(--line)">
    <svg width="72" height="57" viewBox="0 0 72 57">
      <path fill="var(--tint)" d="M0 0H72V57H0Z"/>
      <path stroke="var(--mute)" stroke-width="2" d="M12 0V57M24 0V57M36 0V57M48 0V57M60 0V57"/>
      <path stroke="var(--card)" stroke-width="3" d="M0 13H72M0 28H72M0 43H72"/>
    </svg>
    <div><b style="font-size:18px">Japandi</b><br><span style="font-size:14px;color:var(--mute)">Reduziert und ruhig</span></div>
  </div>
  <div style="position:absolute;top:488px;left:0;right:22px;height:99px;background:var(--tint);display:flex;align-items:center;gap:17px;padding-left:22px;clip-path:var(--deco)">
    <svg width="72" height="66" viewBox="0 0 72 66">
      <path fill="var(--ac2)" d="M0 0H72V66H0Z"/>
      <path fill="var(--ac)" d="M0 0H36L0 33ZM36 33H72L36 66ZM0 33H36L0 66ZM36 0H72L36 33Z"/>
      <path stroke="var(--fg)" stroke-width="3" d="M0 33H72M36 0V66"/>
    </svg>
    <div><b style="font-size:18px">Mid-Century</b><br><span style="font-size:14px">Holz und kräftige Farben</span></div>
    <svg style="margin-left:auto;margin-right:19px" width="23" height="21" viewBox="0 0 23 21" stroke="var(--ac)" stroke-width="3" fill="none"><path d="M2 10L9 17L21 3"/></svg>
  </div>
  <div style="position:absolute;top:588px;left:22px;right:22px;height:87px;display:flex;align-items:center;gap:17px;border-bottom:var(--bw) solid var(--line)">
    <svg width="72" height="57" viewBox="0 0 72 57">
      <path fill="var(--card)" d="M0 0H72V57H0Z"/>
      <path stroke="var(--ac2)" stroke-width="10" d="M9 0V57M36 0V57M63 0V57M0 14H72M0 43H72"/>
      <path stroke="var(--fg)" stroke-width="1" d="M22 0V57M49 0V57"/>
    </svg>
    <div><b style="font-size:18px">Landhaus</b><br><span style="font-size:14px;color:var(--mute)">Helle Stoffe und Muster</span></div>
  </div>
  <div style="position:absolute;top:711px;left:22px;right:22px;background:var(--ac);color:var(--onac);padding:19px 20px;font-size:18px;font-weight:700;display:flex;justify-content:space-between;align-items:center">
    Plan für 300 € erstellen
    <svg width="30" height="19" viewBox="0 0 30 19" stroke="var(--onac)" stroke-width="2" fill="none"><path d="M0 9H28M19 1L28 9L19 17"/></svg>
  </div>
  <div style="position:absolute;bottom:39px;left:22px;color:var(--mute);font-size:14px">Noch 1 von 3 Vorschlägen gratis.</div>
</div>
```

### Ergebnis – A1 – Der Einrichtungsbrief

Wo der Marktführer fast ausschließlich ein großes Vergleichsbild zeigt, legt Wohnidee offen, welche Möbel bleiben, welche fünf Farben zusammenpassen und was jeder einzelne Schritt kostet.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <div style="position:absolute;top:54px;left:22px;right:22px;display:flex;gap:13px;align-items:center">
    <svg width="25" height="19" viewBox="0 0 25 19" stroke="var(--fg)" stroke-width="2" fill="none"><path d="M25 9H2M11 1L2 9L11 18"/></svg>
    <span style="font-size:15px;font-weight:600">Wohnzimmer</span>
    <span style="margin-left:auto;font-size:14px;color:var(--ac);font-weight:700">Stil ändern</span>
  </div>
  <div style="position:absolute;top:101px;left:22px;font:var(--hw) 37px/1.08 var(--font-head);letter-spacing:-1px">Lesen am Fenster</div>
  <div style="position:absolute;top:153px;left:22px;font-size:14px;letter-spacing:1.5px;text-transform:var(--tt);color:var(--mute)">Mid-Century · bis 300 €</div>
  <div style="position:absolute;top:197px;left:0;right:22px;background:var(--tint);padding:17px 20px 18px 22px;display:flex;gap:16px;align-items:flex-start;clip-path:var(--deco)">
    <svg width="39" height="43" viewBox="0 0 39 43" stroke="var(--fg)" fill="none" stroke-width="2">
      <path d="M8 23V6H30V23M3 18H8L11 26H28L31 18H36V33H3ZM8 33L5 41M31 33L34 41M13 10H25V19H13Z"/>
    </svg>
    <div style="flex:1">
      <b style="font-size:17px">Das bleibt</b>
      <div style="margin-top:4px;font-size:15px">Dein Sessel und der Beistelltisch passen schon gut zusammen.</div>
    </div>
  </div>
  <div style="position:absolute;top:312px;left:22px;font:var(--hw) 23px/1.1 var(--font-head)">Deine fünf Farben</div>
  <div style="position:absolute;top:352px;left:22px;right:22px;display:flex;gap:4px;font-size:12px;font-weight:600">
    <div style="flex:1"><div style="height:39px;background:var(--card);border:var(--bw) solid var(--line)"></div><div style="margin-top:7px">Kreide</div></div>
    <div style="flex:1"><div style="height:52px;background:var(--tint)"></div><div style="margin-top:7px">Flieder</div></div>
    <div style="flex:1"><div style="height:44px;background:var(--ac2)"></div><div style="margin-top:7px">Eisblau</div></div>
    <div style="flex:1"><div style="height:57px;background:var(--ac)"></div><div style="margin-top:7px">Himbeere</div></div>
    <div style="flex:1"><div style="height:35px;background:var(--fg)"></div><div style="margin-top:7px">Tinte</div></div>
  </div>
  <div style="position:absolute;top:458px;left:22px;right:22px">
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-bottom:12px">
      <b style="font:var(--hw) 24px/1.1 var(--font-head)">Vier Änderungen</b>
      <span style="font-size:13px;color:var(--mute)">Schätzung</span>
    </div>
    <div style="display:grid;grid-template-columns:30px 1fr auto;row-gap:13px;align-items:baseline;font-size:15px;font-variant-numeric:tabular-nums">
      <b style="color:var(--ac)">01</b><span>Sessel zum Fenster drehen</span><b>0 €</b>
      <b style="color:var(--ac)">02</b><span>Leselampe ergänzen</span><b>45–75 €</b>
      <b style="color:var(--ac)">03</b><span>Teppich auslegen</span><b>90–140 €</b>
      <b style="color:var(--ac)">04</b><span>Kissenbezug wechseln</span><b>15–25 €</b>
    </div>
    <div style="margin-top:19px;padding-top:12px;border-top:2px solid var(--fg);display:flex;align-items:baseline;justify-content:space-between">
      <span style="font-weight:700">Gesamt, geschätzt</span>
      <b style="font-size:25px;font-variant-numeric:tabular-nums">150–240 €</b>
    </div>
  </div>
  <div style="position:absolute;bottom:55px;left:22px;right:22px;padding:20px;background:var(--ac);color:var(--onac);font-weight:700;font-size:18px;clip-path:var(--deco);display:flex;align-items:center;justify-content:space-between">
    Zum Fahrplan
    <svg width="36" height="20" viewBox="0 0 36 20" fill="none" stroke="var(--onac)" stroke-width="2"><path d="M0 10H33M23 1L33 10L23 19"/></svg>
  </div>
</div>
```

### Ergebnis – A2 – Die Budgetprobe

Das Hauptelement ist kein verschiebbares Vorher-nachher-Bild, sondern ein lesbares Kostenband mit Mindestschätzung, Preisspielraum und verbleibendem Budget.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <div style="position:absolute;top:0;left:0;right:0;height:318px;background:var(--fg);color:var(--card)">
    <div style="position:absolute;top:54px;left:22px;right:22px;display:flex;align-items:center;gap:13px">
      <svg width="25" height="19" viewBox="0 0 25 19" fill="none" stroke="var(--card)" stroke-width="2"><path d="M25 9H2M11 1L2 9L11 18"/></svg>
      <span>Wohnzimmer</span><span style="margin-left:auto;color:var(--ac2);font-size:14px">Mid-Century</span>
    </div>
    <div style="position:absolute;top:108px;left:22px;font-size:15px;color:var(--ac2);font-weight:600">Geschätzte Gesamtkosten</div>
    <div style="position:absolute;top:136px;left:22px;font:var(--hw) 46px/1.05 var(--font-head);letter-spacing:-1.5px">150–240 €</div>
    <svg style="position:absolute;left:22px;top:207px" width="346" height="38" viewBox="0 0 346 38" aria-label="Budget 300 Euro, davon 150 Euro Mindestkosten und bis zu 90 Euro Preisspielraum">
      <path fill="var(--ac2)" d="M0 0H173V35H0Z"/>
      <path fill="var(--tint)" d="M173 0H277V35H173Z"/>
      <path stroke="var(--fg)" stroke-width="2" d="M173 25L188 0M177 35L198 0M187 35L208 0M197 35L218 0M207 35L228 0M217 35L238 0M227 35L248 0M237 35L258 0M247 35L268 0M257 35L277 2M267 35L277 18"/>
      <path fill="none" stroke="var(--card)" stroke-width="1" d="M278 1H345V34H278Z"/>
    </svg>
    <div style="position:absolute;top:252px;left:22px;right:22px;display:flex;justify-content:space-between;font-size:13px">
      <span>0 €</span><span style="margin-left:69px">150 €</span><span>240 €</span><span>300 €</span>
    </div>
    <div style="position:absolute;top:283px;left:22px;font-size:15px;font-weight:600;color:var(--ac2)">Mindestens 60 € unter deinem Limit.</div>
  </div>
  <div style="position:absolute;top:345px;left:22px;right:22px">
    <div style="font:var(--hw) 28px/1.1 var(--font-head)">Deine Leseecke</div>
    <div style="margin-top:9px;font-size:15px">Sessel und Beistelltisch behalten. Die Lampe kommt links neben den Sessel.</div>
  </div>
  <div style="position:absolute;top:438px;left:22px;right:22px;display:grid;grid-template-columns:27px 1fr auto;align-items:center;gap:12px 5px;font-size:15px;font-variant-numeric:tabular-nums">
    <b style="font:var(--hw) 21px/1 var(--font-head);color:var(--ac)">1</b><span>Sessel zum Fenster drehen</span><b>0 €</b>
    <b style="font:var(--hw) 21px/1 var(--font-head);color:var(--ac)">2</b><span>Leselampe ergänzen</span><b>45–75 €</b>
    <b style="font:var(--hw) 21px/1 var(--font-head);color:var(--ac)">3</b><span>Teppich auslegen</span><b>90–140 €</b>
    <b style="font:var(--hw) 21px/1 var(--font-head);color:var(--ac)">4</b><span>Kissenbezug wechseln</span><b>15–25 €</b>
  </div>
  <div style="position:absolute;top:585px;left:22px;right:22px;border-top:var(--bw) solid var(--line);padding-top:14px">
    <b>Farbkarte</b>
    <div style="display:flex;height:27px;gap:3px;margin-top:10px">
      <div style="flex:3;background:var(--card);border:var(--bw) solid var(--line)"></div>
      <div style="flex:2;background:var(--tint)"></div>
      <div style="flex:2;background:var(--ac2)"></div>
      <div style="flex:1;background:var(--ac)"></div>
      <div style="flex:1;background:var(--fg)"></div>
    </div>
    <div style="font-size:13px;color:var(--mute);margin-top:8px">Kreide · Flieder · Eisblau · Himbeere · Tinte</div>
  </div>
  <div style="position:absolute;bottom:57px;left:22px;right:22px;display:flex;align-items:center;justify-content:space-between">
    <b style="color:var(--ac);font-size:15px">Plan ändern</b>
    <div style="background:var(--ac);color:var(--onac);font-weight:700;padding:19px 23px;clip-path:var(--deco);font-size:17px">Fahrplan starten</div>
  </div>
</div>
```

### Menüleiste – A1 – Die dunkle Webkante

Drei eindeutig benannte Ziele mit eigens gezeichneten Linienzeichen und einer eingewebten Aktivmarkierung ersetzen die vier generischen Symbolplätze und die doppelte rote Hervorhebung des Marktführers.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <div style="position:absolute;top:57px;left:22px;font-size:14px;font-weight:700;color:var(--ac);text-transform:var(--tt);letter-spacing:2px">Wohnidee</div>
  <div style="position:absolute;top:101px;left:22px;font:var(--hw) 39px/1.1 var(--font-head)">Meine Räume</div>
  <div style="position:absolute;top:177px;left:22px;right:22px;border-top:2px solid var(--fg);padding-top:14px;font-size:15px;display:flex;justify-content:space-between">
    <b>In Arbeit</b><span>1 Raum</span>
  </div>
  <svg style="position:absolute;left:22px;top:225px" width="346" height="186" viewBox="0 0 346 186">
    <path fill="var(--tint)" d="M0 0H346V186H0Z"/>
    <path fill="var(--card)" d="M208 0H318V143H208Z"/>
    <path fill="var(--ac2)" d="M216 0H310V136H216Z"/>
    <path stroke="var(--card)" stroke-width="5" d="M263 0V136M216 70H310"/>
    <path fill="var(--fg)" d="M0 143H346V186H0Z"/>
    <path stroke="var(--mute)" stroke-width="7" d="M65 131L54 170M146 131L156 170"/>
    <path fill="var(--ac)" d="M47 96Q35 44 67 44H139Q165 44 155 96L175 87L166 145H45L31 87Z"/>
    <path fill="var(--card)" d="M70 61H134L139 103H64Z"/>
    <path stroke="var(--ac2)" stroke-width="5" d="M81 61L76 102M96 61L91 102M111 61L106 102M126 61L121 102"/>
    <path fill="var(--tint)" d="M54 109H153L147 121H60Z"/>
    <path fill="var(--ac)" d="M197 0H217L210 143H187Z"/>
  </svg>
  <div style="position:absolute;top:436px;left:22px;right:22px">
    <div style="font:var(--hw) 29px/1.1 var(--font-head)">Wohnzimmer</div>
    <div style="display:flex;justify-content:space-between;margin-top:15px;font-size:15px"><span>1 von 4 Schritten</span><span>Budget 300 €</span></div>
    <div style="display:flex;gap:5px;height:12px;margin-top:12px">
      <span style="flex:1;background:var(--ac)"></span><span style="flex:1;background:var(--line)"></span><span style="flex:1;background:var(--line)"></span><span style="flex:1;background:var(--line)"></span>
    </div>
  </div>
  <div style="position:absolute;top:583px;left:22px;right:22px;display:flex;align-items:center;justify-content:space-between;border-top:var(--bw) solid var(--line);padding-top:21px">
    <div><b style="font:var(--hw) 25px/1.1 var(--font-head)">Flur</b><div style="margin-top:7px;font-size:14px;color:var(--mute)">3 von 3 erledigt</div></div>
    <svg width="31" height="25" viewBox="0 0 31 25" stroke="var(--ac)" stroke-width="3" fill="none"><path d="M2 11L11 21L29 3"/></svg>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:106px;background:var(--fg);color:var(--card);display:flex;justify-content:space-around;text-align:center;font-size:14px">
    <div style="width:100px;padding-top:17px">
      <svg width="30" height="25" viewBox="0 0 30 25" fill="none" stroke="var(--card)" stroke-width="2"><path d="M2 3L8 22L15 4L22 22L28 3M2 12H28"/></svg><br>Start
    </div>
    <div style="width:100px;border-top:5px solid var(--ac2);padding-top:12px;color:var(--ac2);font-weight:700">
      <svg width="30" height="25" viewBox="0 0 30 25" fill="none" stroke="var(--ac2)" stroke-width="2"><path d="M5 22V3H19V22M10 22V8H25V22M2 22H28M20 14H23"/></svg><br>Räume
    </div>
    <div style="width:100px;padding-top:17px">
      <svg width="30" height="25" viewBox="0 0 30 25" fill="none" stroke="var(--card)" stroke-width="2"><circle cx="15" cy="8" r="5"/><path d="M4 23V19Q15 11 26 19V23M8 23H22"/></svg><br>Profil
    </div>
  </nav>
</div>
```

### Menüleiste – A2 – Das Stoffregister

Diese Navigation verwendet beschriftete Register mit angeschnittener aktiver Stoffbahn und einer räumlich getrennten Aufnahmeaktion statt gleichwertiger Symbolknöpfe einschließlich eines unklaren Entdecken-Bereichs.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <div style="position:absolute;top:55px;left:22px;display:flex;align-items:center;gap:11px">
    <svg width="37" height="31" viewBox="0 0 43 35">
      <path d="M3 4L12 30L22 5L31 30L40 4" fill="none" stroke="var(--ac)" stroke-width="5"/>
      <path d="M2 15H15M19 15H27M31 15H41" stroke="var(--ac2)" stroke-width="4"/>
    </svg>
    <span style="font:var(--hw) 25px/1 var(--font-head)">Wohnidee</span>
  </div>
  <div style="position:absolute;top:125px;left:22px;font:var(--hw) 40px/1.05 var(--font-head)">Zwei Räume.<br>Deine Pläne.</div>
  <div style="position:absolute;top:250px;left:0;right:23px;background:var(--tint);padding:21px 19px 24px 22px">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <b style="font:var(--hw) 26px/1.1 var(--font-head)">Wohnzimmer</b><b>1 / 4</b>
    </div>
    <div style="display:flex;gap:4px;height:22px;margin-top:19px">
      <div style="flex:1;background:var(--ac)"></div><div style="flex:1;background:var(--card)"></div><div style="flex:1;background:var(--card)"></div><div style="flex:1;background:var(--card)"></div>
    </div>
    <div style="margin-top:16px;font-size:15px">Nächster Schritt: Leselampe ergänzen</div>
    <div style="margin-top:24px;display:flex;align-items:center;justify-content:space-between;color:var(--ac);font-weight:700">
      Fahrplan öffnen
      <svg width="39" height="18" viewBox="0 0 39 18" stroke="var(--ac)" stroke-width="2" fill="none"><path d="M0 9H37M28 1L37 9L28 17"/></svg>
    </div>
  </div>
  <div style="position:absolute;top:478px;left:22px;right:22px;border-top:var(--bw) solid var(--line);padding-top:19px;display:flex;justify-content:space-between;align-items:center">
    <span style="font:var(--hw) 25px/1.1 var(--font-head)">Flur</span>
    <span style="display:flex;align-items:center;gap:10px;font-size:15px">
      <svg width="22" height="19" viewBox="0 0 22 19" stroke="var(--ac)" stroke-width="2" fill="none"><path d="M1 8L8 16L21 2"/></svg>
      Fertig
    </span>
  </div>
  <div style="position:absolute;bottom:141px;right:18px;left:18px;border-top:var(--bw) solid var(--line);padding-top:19px;display:flex;align-items:center;justify-content:space-between">
    <span style="font-size:14px;color:var(--mute)">Noch 1 gratis</span>
    <div style="display:flex;align-items:center;gap:10px;background:var(--fg);color:var(--card);padding:15px 18px;font-size:16px;font-weight:700">
      <svg width="25" height="23" viewBox="0 0 28 25" stroke="var(--card)" stroke-width="2" fill="none"><path d="M2 7H8L11 3H17L20 7H26V23H2Z"/><circle cx="14" cy="15" r="5"/></svg>
      Raum aufnehmen
    </div>
  </div>
  <nav style="position:absolute;bottom:32px;left:18px;right:18px;height:65px;border-top:2px solid var(--fg);display:flex;align-items:center;justify-content:space-between;font-weight:700">
    <span style="padding:13px">Start</span>
    <span style="background:var(--ac);color:var(--onac);clip-path:var(--deco);padding:13px 26px 13px 18px">Räume</span>
    <span style="padding:13px">Profil</span>
  </nav>
</div>
```

### Meine Räume – A1 – Das Projektverzeichnis

Anstelle der gleich großen Fotokacheln erhalten offene und abgeschlossene Räume unterschiedliche Flächengewichte, eigene Fortschrittsbahnen und unmittelbar sichtbare Budgets.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <div style="position:absolute;top:56px;left:22px;right:22px;display:flex;justify-content:space-between;align-items:center">
    <span style="font:var(--hw) 35px/1.1 var(--font-head)">Meine Räume</span>
    <svg width="43" height="37" viewBox="0 0 43 37" fill="none" stroke="var(--ac)" stroke-width="2"><path d="M3 18H40M22 1V35M3 11V4H10M33 32H40V25"/></svg>
  </div>
  <div style="position:absolute;top:137px;left:22px;right:22px;display:flex;align-items:center;gap:13px">
    <b style="font-size:13px;letter-spacing:1.7px;text-transform:var(--tt)">In Arbeit</b>
    <span style="flex:1;height:1px;background:var(--fg)"></span>
    <span style="font-size:14px">1 Raum</span>
  </div>
  <svg style="position:absolute;top:178px;left:22px" width="143" height="201" viewBox="0 0 143 201">
    <path fill="var(--tint)" d="M0 0H143V201H0Z"/>
    <path fill="var(--ac2)" d="M90 0H134V150H90Z"/>
    <path stroke="var(--card)" stroke-width="4" d="M111 0V150M90 78H134"/>
    <path fill="var(--ac)" d="M78 0H92L86 148H71Z"/>
    <path fill="var(--fg)" d="M0 149H143V201H0Z"/>
    <path stroke="var(--mute)" stroke-width="6" d="M32 141L23 183M100 141L110 183"/>
    <path fill="var(--ac)" d="M20 106Q10 56 34 56H89Q113 56 104 106L121 96L112 152H19L8 96Z"/>
    <path fill="var(--card)" d="M39 73H85L91 112H33Z"/>
    <path stroke="var(--ac2)" stroke-width="4" d="M48 74L42 111M61 74L55 111M74 74L68 111M84 74L78 111"/>
    <path fill="var(--tint)" d="M26 119H105L99 132H32Z"/>
  </svg>
  <div style="position:absolute;top:185px;left:180px;right:17px">
    <div style="font:var(--hw) 24px/1.1 var(--font-head)">Wohnzimmer</div>
    <div style="font-size:14px;margin-top:8px;color:var(--mute)">Mid-Century</div>
    <div style="margin-top:29px;font-size:14px">Budget</div>
    <b style="font-size:27px;font-variant-numeric:tabular-nums">300 €</b>
    <div style="margin-top:10px;font-size:14px;color:var(--mute)">Plan: 150–240 €</div>
  </div>
  <div style="position:absolute;top:403px;left:22px;right:22px">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <b>1 von 4 erledigt</b><span style="color:var(--ac);font-size:15px;font-weight:700">Weiterarbeiten</span>
    </div>
    <div style="height:16px;margin-top:12px;display:flex;gap:5px">
      <div style="flex:1;background:var(--ac)"></div><div style="flex:1;background:var(--line)"></div><div style="flex:1;background:var(--line)"></div><div style="flex:1;background:var(--line)"></div>
    </div>
  </div>
  <div style="position:absolute;top:510px;left:22px;right:22px;display:flex;align-items:center;gap:13px">
    <b style="font-size:13px;letter-spacing:1.7px;text-transform:var(--tt)">Abgeschlossen</b>
    <span style="flex:1;height:1px;background:var(--line)"></span>
    <span style="font-size:14px">1 Raum</span>
  </div>
  <div style="position:absolute;top:552px;left:22px;right:22px;display:flex;gap:17px;align-items:center">
    <svg width="82" height="100" viewBox="0 0 82 100">
      <path fill="var(--ac2)" d="M0 0H82V100H0Z"/>
      <path fill="var(--fg)" d="M0 76H82V100H0Z"/>
      <path fill="var(--card)" d="M14 9H53V76H14Z"/>
      <path fill="var(--tint)" d="M20 15H47V76H20Z"/>
      <path stroke="var(--fg)" stroke-width="2" d="M39 45H45M58 19H76M61 19V39M72 19V39"/>
      <path fill="var(--ac)" d="M9 79H65L76 93H3Z"/>
    </svg>
    <div style="flex:1">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <span style="font:var(--hw) 25px/1 var(--font-head)">Flur</span><b>120 €</b>
      </div>
      <div style="font-size:14px;margin-top:10px">3 von 3 erledigt</div>
      <div style="display:flex;gap:4px;margin-top:10px;height:8px">
        <span style="flex:1;background:var(--ac)"></span><span style="flex:1;background:var(--ac)"></span><span style="flex:1;background:var(--ac)"></span>
      </div>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:106px;background:var(--fg);color:var(--card);display:flex;justify-content:space-around;text-align:center;font-size:14px">
    <div style="width:100px;padding-top:17px">
      <svg width="30" height="25" viewBox="0 0 30 25" fill="none" stroke="var(--card)" stroke-width="2"><path d="M2 3L8 22L15 4L22 22L28 3M2 12H28"/></svg><br>Start
    </div>
    <div style="width:100px;border-top:5px solid var(--ac2);padding-top:12px;color:var(--ac2);font-weight:700">
      <svg width="30" height="25" viewBox="0 0 30 25" fill="none" stroke="var(--ac2)" stroke-width="2"><path d="M5 22V3H19V22M10 22V8H25V22M2 22H28M20 14H23"/></svg><br>Räume
    </div>
    <div style="width:100px;padding-top:17px">
      <svg width="30" height="25" viewBox="0 0 30 25" fill="none" stroke="var(--card)" stroke-width="2"><circle cx="15" cy="8" r="5"/><path d="M4 23V19Q15 11 26 19V23M8 23H22"/></svg><br>Profil
    </div>
  </nav>
</div>
```

### Meine Räume – A2 – Das Budgetbuch

Diese Variante verzichtet bewusst auf eine Bildergalerie und macht die geschätzten Kosten beider Räume auf derselben Euro-Skala vergleichbar.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <div style="position:absolute;top:55px;left:22px;right:22px;display:flex;align-items:center;justify-content:space-between">
    <span style="font:var(--hw) 35px/1.1 var(--font-head)">Meine Räume</span>
    <span style="font-size:15px;font-weight:700;color:var(--ac)">+ Neu</span>
  </div>
  <div style="position:absolute;top:129px;left:0;right:0;height:159px;background:var(--fg);color:var(--card)">
    <div style="position:absolute;top:19px;left:22px;font-size:15px">Beide Räume zusammen</div>
    <div style="position:absolute;top:46px;left:22px;font:var(--hw) 41px/1.1 var(--font-head)">215–340 €</div>
    <div style="position:absolute;top:108px;left:22px;right:22px;font-size:15px;color:var(--ac2);display:flex;justify-content:space-between">
      <span>Geschätzte Kosten</span><b>420 € Budget</b>
    </div>
  </div>
  <div style="position:absolute;top:316px;left:22px;right:22px">
    <div style="display:flex;justify-content:space-between;font-size:13px;color:var(--mute)">
      <span>0 €</span><span>100 €</span><span>200 €</span><span>300 €</span>
    </div>
    <div style="margin-top:10px;height:1px;background:var(--line)"></div>
  </div>
  <div style="position:absolute;top:368px;left:22px;right:22px">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <span style="font:var(--hw) 26px/1.1 var(--font-head)">Wohnzimmer</span>
      <b style="font-size:15px">150–240 €</b>
    </div>
    <svg style="margin-top:12px;display:block" width="346" height="30" viewBox="0 0 346 30" aria-label="Wohnzimmer, Schätzung 150 bis 240 Euro bei 300 Euro Budget">
      <path fill="var(--line)" d="M0 5H345V25H0Z"/>
      <path fill="var(--ac)" d="M0 5H173V25H0Z"/>
      <path fill="var(--ac2)" d="M173 5H277V25H173Z"/>
      <path stroke="var(--fg)" stroke-width="3" d="M344 0V30"/>
    </svg>
    <div style="margin-top:9px;display:flex;justify-content:space-between;font-size:14px">
      <b style="color:var(--ac)">1 von 4 erledigt</b><span>Budget 300 €</span>
    </div>
  </div>
  <div style="position:absolute;top:505px;left:22px;right:22px">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <span style="font:var(--hw) 26px/1.1 var(--font-head)">Flur</span>
      <b style="font-size:15px">65–100 €</b>
    </div>
    <svg style="margin-top:12px;display:block" width="346" height="30" viewBox="0 0 346 30" aria-label="Flur, Schätzung 65 bis 100 Euro bei 120 Euro Budget">
      <path fill="var(--line)" d="M0 5H138V25H0Z"/>
      <path fill="var(--ac)" d="M0 5H75V25H0Z"/>
      <path fill="var(--ac2)" d="M75 5H115V25H75Z"/>
      <path stroke="var(--fg)" stroke-width="3" d="M138 0V30"/>
    </svg>
    <div style="margin-top:9px;display:flex;justify-content:space-between;font-size:14px">
      <b>3 von 3 erledigt</b><span>Budget 120 €</span>
    </div>
  </div>
  <div style="position:absolute;top:642px;left:22px;right:22px;border-top:var(--bw) solid var(--line);padding-top:15px;display:flex;gap:14px;flex-wrap:wrap;font-size:13px;color:var(--mute)">
    <span style="display:flex;align-items:center;gap:6px"><i style="width:15px;height:11px;background:var(--ac)"></i>Minimum</span>
    <span style="display:flex;align-items:center;gap:6px"><i style="width:15px;height:11px;background:var(--ac2)"></i>Preisspanne</span>
    <span style="display:flex;align-items:center;gap:6px"><i style="width:3px;height:15px;background:var(--fg)"></i>Budget</span>
  </div>
  <nav style="position:absolute;bottom:32px;left:18px;right:18px;height:65px;border-top:2px solid var(--fg);display:flex;align-items:center;justify-content:space-between;font-weight:700">
    <span style="padding:13px">Start</span>
    <span style="background:var(--ac);color:var(--onac);clip-path:var(--deco);padding:13px 26px 13px 18px">Räume</span>
    <span style="padding:13px">Profil</span>
  </nav>
</div>
```

### Fahrplan – A1 – Die abhakbare Webbahn

Statt den Vorgang mit einem Bild und der Meldung „Fertig!“ zu beenden, führt diese Ansicht vier konkret abhakbare Arbeiten entlang eines durchgehenden Fadens.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <div style="position:absolute;top:55px;left:22px;right:22px;display:flex;gap:13px;align-items:center">
    <svg width="25" height="19" viewBox="0 0 25 19" fill="none" stroke="var(--fg)" stroke-width="2"><path d="M25 9H2M11 1L2 9L11 18"/></svg>
    <span style="font-weight:600">Wohnzimmer</span><span style="margin-left:auto;color:var(--ac);font-size:15px">Vorschlag</span>
  </div>
  <div style="position:absolute;top:109px;left:22px;font:var(--hw) 39px/1.07 var(--font-head)">Dein Fahrplan</div>
  <div style="position:absolute;top:174px;left:22px;right:22px;display:flex;align-items:center;gap:15px">
    <div style="flex:1;display:flex;height:17px;gap:4px">
      <span style="flex:1;background:var(--ac)"></span><span style="flex:1;background:var(--line)"></span><span style="flex:1;background:var(--line)"></span><span style="flex:1;background:var(--line)"></span>
    </div>
    <b style="font-size:15px">1 von 4 erledigt</b>
  </div>
  <svg style="position:absolute;top:254px;left:33px" width="4" height="357" viewBox="0 0 4 357">
    <path d="M2 0V357" stroke="var(--line)" stroke-width="2" stroke-dasharray="5 6"/>
    <path d="M2 0V87" stroke="var(--ac)" stroke-width="2"/>
  </svg>
  <div style="position:absolute;top:239px;left:22px;right:22px;display:flex;gap:17px;align-items:flex-start">
    <svg width="27" height="27" viewBox="0 0 27 27"><path fill="var(--ac)" d="M0 0H27V27H0Z"/><path d="M5 13L11 20L23 6" stroke="var(--onac)" stroke-width="3" fill="none"/></svg>
    <div style="flex:1">
      <div style="display:flex;justify-content:space-between;font-weight:600;color:var(--mute);font-size:15px">
        <span style="text-decoration:line-through">Sessel zum Fenster drehen</span><span>0 €</span>
      </div>
      <div style="margin-top:6px;font-size:14px;color:var(--mute)">Erledigt</div>
    </div>
  </div>
  <div style="position:absolute;top:324px;left:22px;right:22px;display:flex;gap:17px;align-items:flex-start">
    <svg width="27" height="27" viewBox="0 0 27 27"><path fill="var(--bg)" stroke="var(--ac)" stroke-width="3" d="M2 2H25V25H2Z"/></svg>
    <div style="flex:1">
      <div style="font-size:13px;font-weight:700;letter-spacing:1.5px;color:var(--ac);text-transform:var(--tt)">Als Nächstes</div>
      <div style="font:var(--hw) 24px/1.1 var(--font-head);margin-top:9px">Leselampe ergänzen</div>
      <div style="font-size:15px;margin-top:10px">Links neben den Sessel stellen. Der Schirm soll das Licht auf das Buch lenken.</div>
      <div style="margin-top:10px;font-weight:700;font-variant-numeric:tabular-nums">45–75 €</div>
    </div>
  </div>
  <div style="position:absolute;top:509px;left:22px;right:22px;display:flex;gap:17px;align-items:flex-start">
    <svg width="27" height="27" viewBox="0 0 27 27"><path fill="var(--bg)" stroke="var(--fg)" stroke-width="2" d="M2 2H25V25H2Z"/></svg>
    <div style="flex:1">
      <div style="display:flex;justify-content:space-between;font-weight:700;font-size:16px"><span>Teppich auslegen</span><span>90–140 €</span></div>
      <div style="font-size:14px;color:var(--mute);margin-top:7px">Etwa 120 × 170 cm</div>
    </div>
  </div>
  <div style="position:absolute;top:597px;left:22px;right:22px;display:flex;gap:17px;align-items:flex-start">
    <svg width="27" height="27" viewBox="0 0 27 27"><path fill="var(--bg)" stroke="var(--fg)" stroke-width="2" d="M2 2H25V25H2Z"/></svg>
    <div style="flex:1">
      <div style="display:flex;justify-content:space-between;font-weight:700;font-size:16px"><span>Kissenbezug wechseln</span><span>15–25 €</span></div>
      <div style="display:flex;align-items:center;gap:8px;margin-top:8px;font-size:14px;color:var(--mute)"><span style="width:28px;height:16px;background:var(--ac2)"></span>Eisblau</div>
    </div>
  </div>
  <div style="position:absolute;bottom:47px;left:22px;right:22px;border-top:2px solid var(--fg);padding-top:15px">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <span style="font-weight:600">Noch offen, geschätzt</span>
      <b style="font-size:24px;font-variant-numeric:tabular-nums">150–240 €</b>
    </div>
    <div style="margin-top:10px;font-size:14px;color:var(--mute)">Dein Budget: 300 €</div>
  </div>
</div>
```

### Fahrplan – A2 – Ein Schritt nach dem anderen

Diese Variante stellt die nächste tatsächlich auszuführende Aufgabe mit Handlungsanweisung und Erledigt-Knopf in den Vordergrund, nicht das Speichern oder Teilen einer Visualisierung.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <div style="position:absolute;top:54px;left:22px;right:22px;display:flex;gap:12px;align-items:center">
    <svg width="25" height="19" viewBox="0 0 25 19" fill="none" stroke="var(--fg)" stroke-width="2"><path d="M25 9H2M11 1L2 9L11 18"/></svg>
    <b>Fahrplan</b><span style="margin-left:auto;font-size:15px;color:var(--mute)">Wohnzimmer</span>
  </div>
  <div style="position:absolute;top:107px;left:22px;right:22px;display:flex;gap:7px;align-items:center">
    <svg width="33" height="28" viewBox="0 0 33 28">
      <path fill="var(--ac)" d="M0 0H33V28H0Z"/>
      <path stroke="var(--onac)" stroke-width="2" fill="none" d="M7 13L14 20L26 7"/>
    </svg>
    <div style="height:28px;flex:1;background:var(--fg);color:var(--card);display:flex;align-items:center;padding-left:12px;font-size:14px;font-weight:600">Schritt 2 von 4</div>
    <span style="width:33px;height:28px;background:var(--line)"></span>
    <span style="width:33px;height:28px;background:var(--line)"></span>
  </div>
  <section style="position:absolute;top:163px;left:0;right:0;height:324px;background:var(--fg);color:var(--card)">
    <svg style="position:absolute;right:17px;top:19px" width="103" height="160" viewBox="0 0 103 160" fill="none">
      <path d="M48 52V143M24 146H73" stroke="var(--ac2)" stroke-width="5"/>
      <path fill="var(--tint)" d="M24 9H72L92 56H4Z"/>
      <path stroke="var(--ac)" stroke-width="4" d="M34 10L25 55M48 10V55M62 10L72 55"/>
      <path d="M60 56V78" stroke="var(--card)" stroke-width="2"/>
      <path fill="var(--ac2)" d="M56 75H64V84H56Z"/>
    </svg>
    <div style="position:absolute;left:22px;top:24px;font-size:13px;letter-spacing:1.8px;color:var(--ac2);font-weight:700;text-transform:var(--tt)">Jetzt an der Reihe</div>
    <div style="position:absolute;left:22px;top:61px;font:var(--hw) 33px/1.09 var(--font-head)">Leselampe<br>ergänzen</div>
    <div style="position:absolute;left:22px;top:153px;color:var(--ac2);font-weight:700;font-size:20px">45–75 €</div>
    <div style="position:absolute;top:199px;left:22px;right:22px;font-size:16px;line-height:1.43">Stell die Lampe links neben den Sessel. Prüfe im Sitzen, ob der Schirm blendet.</div>
    <div style="position:absolute;bottom:17px;left:22px;display:flex;gap:13px;align-items:center;color:var(--fg);background:var(--ac2);padding:14px 24px 14px 15px;font-weight:700;clip-path:var(--deco)">
      <svg width="23" height="19" viewBox="0 0 23 19" stroke="var(--fg)" stroke-width="3" fill="none"><path d="M2 8L9 16L21 2"/></svg>
      Als erledigt markieren
    </div>
  </section>
  <div style="position:absolute;top:519px;left:22px;right:22px">
    <div style="font:var(--hw) 25px/1.1 var(--font-head)">Danach</div>
    <div style="margin-top:19px;display:grid;grid-template-columns:30px 1fr auto;row-gap:18px;font-size:15px;align-items:baseline">
      <b style="color:var(--ac)">03</b><span>Teppich auslegen</span><b>90–140 €</b>
      <b style="color:var(--ac)">04</b><span>Kissenbezug wechseln</span><b>15–25 €</b>
    </div>
  </div>
  <div style="position:absolute;top:655px;left:22px;right:22px;border-top:var(--bw) solid var(--line);padding-top:17px;display:flex;align-items:center;gap:12px;font-size:15px;color:var(--mute)">
    <svg width="21" height="18" viewBox="0 0 21 18" stroke="var(--ac)" stroke-width="2" fill="none"><path d="M1 8L8 15L20 2"/></svg>
    <span style="text-decoration:line-through">Sessel zum Fenster drehen</span>
    <b style="margin-left:auto">0 €</b>
  </div>
  <div style="position:absolute;bottom:52px;left:22px;right:22px;display:flex;justify-content:space-between;align-items:center;border-top:2px solid var(--fg);padding-top:17px">
    <span style="font-size:15px">Gesamt, geschätzt</span><b style="font-size:21px">150–240 €</b>
  </div>
</div>
```

### Profil – A1 – Der persönliche Bezugszettel

Anstelle eines dominanten PRO-Werbebanners zeigt das Profil zuerst die tatsächlich verbleibenden Gratisvorschläge und anschließend beide Abopreise ohne versteckten Monatsvergleich.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <div style="position:absolute;top:54px;left:22px;font:var(--hw) 38px/1.1 var(--font-head)">Dein Profil</div>
  <div style="position:absolute;top:125px;left:22px;right:22px;display:flex;align-items:center;gap:22px">
    <svg width="105" height="84" viewBox="0 0 105 84" aria-label="Zwei von drei Gratisvorschlägen verbraucht">
      <path fill="var(--line)" d="M0 0H29V54L14 65L0 54Z"/>
      <path fill="var(--line)" d="M37 0H66V54L51 65L37 54Z"/>
      <path fill="var(--ac)" d="M74 0H103V70L88 81L74 70Z"/>
      <path stroke="var(--fg)" stroke-width="2" fill="none" d="M6 25L13 32L24 17M43 25L50 32L61 17"/>
      <path stroke="var(--onac)" stroke-width="2" d="M82 14V49M89 14V49M96 14V49"/>
    </svg>
    <div style="flex:1">
      <div style="font:var(--hw) 24px/1.1 var(--font-head)">Noch 1 gratis</div>
      <div style="margin-top:8px;font-size:14px;color:var(--mute)">2 von 3 Vorschlägen verwendet.</div>
    </div>
  </div>
  <div style="position:absolute;top:234px;left:22px;right:22px;border-top:2px solid var(--fg);padding-top:16px">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <span style="font:var(--hw) 25px/1.08 var(--font-head)">Abonnement</span>
      <span style="font-size:14px;color:var(--mute)">Kein aktives Abo</span>
    </div>
    <div style="margin-top:18px;display:grid;grid-template-columns:1fr auto;gap:12px;font-variant-numeric:tabular-nums">
      <span>Jährlich</span><b>29,99 € / Jahr</b>
      <span>Monatlich</span><b>5,99 € / Monat</b>
    </div>
    <div style="margin-top:19px;display:flex;align-items:center;justify-content:space-between">
      <div style="background:var(--ac);color:var(--onac);clip-path:var(--deco);padding:13px 21px 13px 15px;font-size:15px;font-weight:700">Abos ansehen</div>
      <span style="font-size:14px;color:var(--ac);font-weight:600">Käufe wiederherstellen</span>
    </div>
  </div>
  <div style="position:absolute;top:445px;left:22px;right:22px;display:flex;align-items:center;justify-content:space-between;padding:17px 0;border-top:var(--bw) solid var(--line);border-bottom:var(--bw) solid var(--line)">
    <b>Sprache</b>
    <span style="display:flex;align-items:center;gap:12px;font-size:15px">Deutsch · 8 Sprachen
      <svg width="13" height="18" viewBox="0 0 13 18" fill="none" stroke="var(--fg)" stroke-width="2"><path d="M2 1L10 9L2 17"/></svg>
    </span>
  </div>
  <div style="position:absolute;top:536px;left:22px;right:22px">
    <div style="font:var(--hw) 23px/1.1 var(--font-head)">Deine Daten</div>
    <div style="margin-top:10px;font-size:15px;line-height:1.45">Das Foto wird nur zur Auswertung gesendet und nicht gespeichert. Deine Räume bleiben auf diesem iPhone.</div>
    <div style="margin-top:20px;display:flex;gap:23px;color:var(--ac);font-size:14px;font-weight:600">
      <span>Datenschutz</span><span>Nutzungsbedingungen</span>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:106px;background:var(--fg);color:var(--card);display:flex;justify-content:space-around;text-align:center;font-size:14px">
    <div style="width:100px;padding-top:17px">
      <svg width="30" height="25" viewBox="0 0 30 25" fill="none" stroke="var(--card)" stroke-width="2"><path d="M2 3L8 22L15 4L22 22L28 3M2 12H28"/></svg><br>Start
    </div>
    <div style="width:100px;padding-top:17px">
      <svg width="30" height="25" viewBox="0 0 30 25" fill="none" stroke="var(--card)" stroke-width="2"><path d="M5 22V3H19V22M10 22V8H25V22M2 22H28M20 14H23"/></svg><br>Räume
    </div>
    <div style="width:100px;border-top:5px solid var(--ac2);padding-top:12px;color:var(--ac2);font-weight:700">
      <svg width="30" height="25" viewBox="0 0 30 25" fill="none" stroke="var(--ac2)" stroke-width="2"><circle cx="15" cy="8" r="5"/><path d="M4 23V19Q15 11 26 19V23M8 23H22"/></svg><br>Profil
    </div>
  </nav>
</div>
```

### Profil – A2 – Wo deine Räume bleiben

Diese Variante macht den Umgang mit privaten Wohnungsfotos zum ersten inhaltlichen Abschnitt und ordnet das Abonnement als transparenten Tarifvergleich darunter ein, statt mit einem Verkaufsbanner zu beginnen.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <div style="position:absolute;top:54px;left:22px;right:22px;display:flex;align-items:baseline;justify-content:space-between">
    <span style="font:var(--hw) 37px/1.1 var(--font-head)">Profil</span>
    <span style="font-size:15px;color:var(--ac);font-weight:700">Deutsch · 8 Sprachen</span>
  </div>
  <section style="position:absolute;top:129px;left:0;right:0;height:231px;background:var(--tint)">
    <div style="position:absolute;top:20px;left:22px;font:var(--hw) 26px/1.1 var(--font-head)">Was passiert mit dem Foto?</div>
    <svg style="position:absolute;top:74px;left:22px" width="76" height="116" viewBox="0 0 76 116" fill="none">
      <path stroke="var(--fg)" stroke-width="3" d="M4 4H54V111H4ZM20 12H38M21 102H37"/>
      <path fill="var(--card)" d="M10 22H48V94H10Z"/>
      <path fill="var(--ac2)" d="M15 31H43V58H15Z"/>
      <path fill="var(--ac)" d="M16 80V65H37V80H44V87H12V80Z"/>
      <path stroke="var(--ac)" stroke-width="3" d="M45 45H72M62 35L72 45L62 55"/>
      <path stroke="var(--fg)" stroke-width="2" stroke-dasharray="3 4" d="M70 64V87H54"/>
    </svg>
    <div style="position:absolute;top:72px;left:116px;right:20px;font-size:15px;line-height:1.45">
      <b>Zur Auswertung gesendet.</b>
      <div style="margin-top:5px">Das Foto wird nicht gespeichert.</div>
      <div style="margin-top:13px">Deine Räume bleiben auf diesem iPhone.</div>
    </div>
  </section>
  <div style="position:absolute;top:391px;left:22px;right:22px">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <span style="font:var(--hw) 27px/1.1 var(--font-head)">Deine Vorschläge</span>
      <b style="color:var(--ac);font-size:16px">1 gratis</b>
    </div>
    <div style="margin-top:16px;display:flex;gap:5px;height:13px">
      <div style="flex:1;background:var(--line)"></div>
      <div style="flex:1;background:var(--line)"></div>
      <div style="flex:1;background:var(--ac);clip-path:var(--deco)"></div>
    </div>
    <div style="margin-top:9px;font-size:14px;color:var(--mute)">2 von 3 Gratisvorschlägen verwendet</div>
  </div>
  <div style="position:absolute;top:511px;left:22px;right:22px;border-top:2px solid var(--fg);padding-top:15px">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:17px">Abo wählen</b>
      <span style="font-size:14px;color:var(--mute)">Derzeit ohne Abo</span>
    </div>
    <div style="display:flex;align-items:baseline;gap:13px;margin-top:16px;font-variant-numeric:tabular-nums">
      <b style="font-size:23px">29,99 €</b><span style="font-size:14px">/ Jahr</span>
      <span style="height:22px;width:1px;background:var(--line)"></span>
      <b style="font-size:23px">5,99 €</b><span style="font-size:14px">/ Monat</span>
    </div>
    <div style="margin-top:21px;display:flex;justify-content:space-between;align-items:center;color:var(--ac);font-size:14px;font-weight:700">
      <span style="border-bottom:var(--bw) solid var(--ac)">Tarife vergleichen</span>
      <span>Käufe wiederherstellen</span>
    </div>
  </div>
  <div style="position:absolute;top:685px;left:22px;right:22px;display:flex;justify-content:space-between;color:var(--mute);font-size:14px">
    <span>Datenschutz</span>
    <span>Nutzungsbedingungen</span>
  </div>
  <nav style="position:absolute;bottom:32px;left:18px;right:18px;height:65px;border-top:2px solid var(--fg);display:flex;align-items:center;justify-content:space-between;font-weight:700">
    <span style="padding:13px">Start</span>
    <span style="padding:13px">Räume</span>
    <span style="background:var(--ac);color:var(--onac);clip-path:var(--deco);padding:13px 26px 13px 18px">Profil</span>
  </nav>
</div>
```
