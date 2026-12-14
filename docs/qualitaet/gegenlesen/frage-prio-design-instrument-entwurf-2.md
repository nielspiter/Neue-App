# Gegenlesen: frage-prio-design-instrument-entwurf-2

Stand: 2026-12-14 22:10 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-instrument-entwurf-2-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-instrument-soll.md docs/qualitaet/gegenlesen/eingabe/design-instrument/marktfuehrer-1.jpg docs/qualitaet/gegenlesen/eingabe/design-instrument/marktfuehrer-2.jpg docs/qualitaet/gegenlesen/eingabe/design-instrument/marktfuehrer-3.jpg docs/qualitaet/gegenlesen/eingabe/design-instrument/marktfuehrer-4.jpg docs/qualitaet/gegenlesen/eingabe/design-instrument/marktfuehrer-5.jpg docs/qualitaet/gegenlesen/eingabe/design-instrument/marktfuehrer-6.jpg docs/qualitaet/gegenlesen/eingabe/design-instrument/marktfuehrer-7.jpg · geschätzte Kosten: 1.19 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

# design-instrument-soll.md

## 1. Drei eigene Grundstile

```json
[
  {
    "name": "Aqua Clara",
    "inspiration": "Die Präzision eines modernen digitalen Messinstruments, verbunden mit dem Weißraum einer sehr guten Gesundheits-App.",
    "fonts": "DM Sans",
    "vars": {
      "--bg": "#FFFFFF",
      "--fg": "#17282D",
      "--mute": "#5B6C74",
      "--ac": "#006F70",
      "--ac2": "#E6F3F4",
      "--warn": "#A65A12",
      "--on-ac": "#FFFFFF",
      "--card": "#F3F7F9",
      "--line": "#CFDCE1",
      "--hair": "#E5ECEF",
      "--radius": "18px",
      "--stroke": "1.25px",
      "--shadow": "0 4px 18px rgba(23,40,45,0.055)",
      "--font": "'DM Sans', sans-serif",
      "--font-head": "'DM Sans', sans-serif",
      "--font-mono": "ui-monospace, monospace"
    }
  },
  {
    "name": "Rubin",
    "inspiration": "Die selbstbewusste, asymmetrische Typografie eines zeitgenössischen Kulturkalenders mit einem einzigen präzisen Farbakzent.",
    "fonts": "Plus Jakarta Sans",
    "vars": {
      "--bg": "#FAFBFD",
      "--fg": "#242634",
      "--mute": "#636878",
      "--ac": "#AB2149",
      "--ac2": "#F9EAF0",
      "--warn": "#94600C",
      "--on-ac": "#FFFFFF",
      "--card": "#FFFFFF",
      "--line": "#D6DAE3",
      "--hair": "#E9ECF2",
      "--radius": "14px",
      "--stroke": "1px",
      "--shadow": "0 3px 14px rgba(36,38,52,0.045)",
      "--font": "'Plus Jakarta Sans', sans-serif",
      "--font-head": "'Plus Jakarta Sans', sans-serif",
      "--font-mono": "ui-monospace, monospace"
    }
  },
  {
    "name": "Nordlicht",
    "inspiration": "Die großzügigen Zahlen und ruhigen, räumlich getrennten Bedienelemente einer skandinavischen Trainings-App.",
    "fonts": "Barlow",
    "vars": {
      "--bg": "#F4F7FA",
      "--fg": "#202E3B",
      "--mute": "#586B7B",
      "--ac": "#385B93",
      "--ac2": "#E3EBF8",
      "--warn": "#9B5612",
      "--on-ac": "#FFFFFF",
      "--card": "#FFFFFF",
      "--line": "#CFD9E4",
      "--hair": "#E2E9F0",
      "--radius": "24px",
      "--stroke": "1.5px",
      "--shadow": "0 5px 22px rgba(32,46,59,0.06)",
      "--font": "'Barlow', sans-serif",
      "--font-head": "'Barlow', sans-serif",
      "--font-mono": "ui-monospace, monospace"
    }
  }
]
```

**Mein Favorit: Aqua Clara.** Nicht wegen der Farbe allein. Die Kombination aus neutraler Grotesk, weißem Hintergrund und Petrol eignet sich besonders gut für drei sehr unterschiedliche Aufgaben: ein fotografiertes Notenblatt betrachten, eine große Tempozahl aus Entfernung ablesen und nach dem Üben kleine Fortschritte vergleichen.

| Grundstil | Eigenständiges Gestaltungsprinzip | Stärke | Risiko |
|---|---|---|---|
| **Aqua Clara** | Offene Flächen, feine technische Diagramme, sparsame Petrolmarkierungen | Funktioniert vom Foto bis zum Tagebuch | Zu viele Trennlinien würden ihn gewöhnlich machen |
| Rubin | Größere Überschriften, deutlich asymmetrische Anordnung, kaum Flächen | Wiedererkennbarkeit und kultureller Charakter | Rubin kann mit Fehleranzeigen verwechselt werden |
| Nordlicht | Helle Grundfläche, einzelne schwebende weiße Arbeitsflächen, sehr leichte Zahlen | Besonders gut für Metronom und Üben | Gefahr einer austauschbaren Fitness-App |

**Einordnung:** Die Gestaltungsurteile sind meine Einschätzung. Die Schriftfamilien kenne ich aus dem Google-Fonts-Angebot aus dem Gedächtnis; der aktuelle Zeichenvorrat und die tatsächlich einzubindenden Schriftschnitte sind vor Freigabe zu prüfen. Die Farbwerte sind eigene Entwurfswerte, keine übernommenen Markenfarben.

Für Aqua Clara setze ich grundsätzlich auf **400 für Fließtext, 500–600 für Bedienelemente und 300–400 für große Zahlen**. Keine durchgehend fetten Überschriften. Keine Schatten unter jedem Listeneintrag.

---

## 2. Vierzehn statische Bildschirmentwürfe im Favoriten-Stil

**Verbindliche Auslegung der widersprüchlichen Vorgaben:**

- **Sicher aus dem Auftrag:** Die neuere Regel hat Vorrang: zwei saubere Durchgänge bei derselben Tempostufe, dann +4, höchstens bis zum Zieltempo. Nicht bereits nach einem Durchgang.
- **Sicher aus den gelieferten Dokumenten:** „Alles bleibt auf dem iPhone“ widerspricht der beschriebenen Fotoauswertung über einen Proxy. Die Entwürfe setzen die neue Vorgabe einer tatsächlich lokalen Verarbeitung voraus. Solange Fotos übertragen werden, darf die entsprechende Datenschutzaussage nicht veröffentlicht werden.
- **Sicher aus dem Produktkonzept:** Die Bewertung „Sauber“ stammt vom Übenden. Ich zeige keine erfundene automatische Spielerkennung.
- **Entwurfsannahmen:** Übungsminuten, Uhrzeiten, weitere Durchgänge, der Zustand von Plus und Zwischenziele sind illustrative Beispieldaten. Das Vorspiel liegt vom 14. Dezember aus 41 Tage entfernt. Die musikalischen Metadaten übernehme ich aus dem Auftrag, nicht aus einer unabhängigen Prüfung der Partitur.
- **Technischer Rahmen:** Jeder Block erhält die Variablen von Aqua Clara vom umgebenden Dokument. Die Schrift muss dort geladen sein. Die SVG-Noten sind schematische Stellvertreter für das eigene Foto, keine Wiedergabe der tatsächlichen Clementi-Partitur. Oben bleibt Platz für den iOS-Systembereich. Die statischen Entwürfe sind nicht interaktiv.

Die Kleinbuchstaben **a–f** in den Überschriften bezeichnen die sechs Aufbau-Unterschiede zum jeweils gelieferten Vergleichsbild: Hauptelement, Anordnung, Diagrammart, Hauptknöpfe, Gruppierung und Aufteilung.

### 1-a Pult – Der nächste Einsatz: Statt einer Kurskarte und eines Sternenpfads stehen der konkrete Übeauftrag, zwei musikalische Diagramme und direkt erreichbare Werkzeuge im Mittelpunkt (a, b, c, d, e, f).

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
<style>
.n1a{padding:51px 22px 0;font-size:16px;line-height:1.4}
.n1a *{box-sizing:border-box}
.n1a button{font:inherit;color:var(--ac);background:none;border:0;min-height:44px;min-width:44px;padding:0}
.n1a .row{display:flex;align-items:center;justify-content:space-between;gap:10px}
.n1a .sub{color:var(--mute);font-size:15px}
.n1a h1{font:500 38px/1.12 var(--font-head);letter-spacing:-1.5px;margin:7px 0}
.n1a h2{font:500 18px var(--font-head);margin:0}
.n1a .go{background:var(--ac);color:var(--on-ac);border-radius:var(--radius);height:54px;width:100%;font-weight:500;font-size:18px;margin-top:17px}
.n1a .tools{position:absolute;bottom:115px;left:22px;right:22px;display:flex;gap:12px}
.n1a .tools button{flex:1;background:var(--card);height:60px;border-radius:var(--radius);font-weight:500}
.n1a nav{position:absolute;bottom:26px;left:12px;right:12px;display:flex;justify-content:space-between;border-top:var(--stroke) solid var(--hair);padding-top:10px}
.n1a nav button{color:var(--mute);font-size:15px;min-width:52px}
.n1a nav svg{display:block;width:23px;height:23px;margin:0 auto 4px;fill:none;stroke:currentColor;stroke-width:var(--stroke);stroke-linecap:round;stroke-linejoin:round}
.n1a nav [aria-current]{color:var(--ac);font-weight:600}
</style>
<main class="n1a">
<div class="row"><span style="font-size:25px;font-weight:500">Pult</span><button>14. Dezember</button></div>
<div style="margin-top:20px" class="sub">Clementi · Sonatine op. 36 Nr. 1</div>
<h1>Takte 9–16</h1>
<div class="row"><span>Heute bei ♩ 76</span><span style="color:var(--warn)">Noch wackelig</span></div>
<button class="go">Abschnitt üben →</button>
<div class="row" style="margin-top:31px"><h2>Deine 38 Takte</h2><span class="sub">5 Abschnitte</span></div>
<svg viewBox="0 0 346 83" width="100%" style="display:block;margin-top:10px;font-size:15px">
<defs><pattern id="h1a" width="6" height="6" patternUnits="userSpaceOnUse" patternTransform="rotate(35)"><path d="M0 0V6" stroke="var(--warn)" stroke-width="var(--stroke)"/></pattern></defs>
<g style="rx:var(--radius)">
<rect x="1" y="4" width="68" height="15" rx="7" fill="var(--ac)"/>
<rect x="74" y="4" width="68" height="15" rx="7" fill="url(#h1a)" stroke="var(--warn)" stroke-width="var(--stroke)"/>
<g fill="var(--card)" stroke="var(--line)" stroke-width="var(--stroke)"><rect x="147" y="4" width="68" height="15" rx="7"/><rect x="220" y="4" width="68" height="15" rx="7"/><rect x="293" y="4" width="52" height="15" rx="7"/></g>
</g>
<g text-anchor="middle" fill="var(--fg)"><text x="35" y="43">1–8</text><text x="108" y="43" fill="var(--warn)">9–16</text><text x="181" y="43">17–24</text><text x="254" y="43">25–32</text><text x="319" y="43">33–38</text></g>
<g fill="var(--mute)"><text x="1" y="73">Sauber</text><text x="75" y="73">Wackelig</text><text x="195" y="73">3 offen</text></g>
</svg>
<div class="row" style="margin-top:19px"><h2>Tempo-Treppe</h2><span class="sub">Ziel ♩ 120</span></div>
<svg viewBox="0 0 346 105" width="100%" style="display:block;font-size:15px">
<path d="M12 74H38V69H64V64H90V59H116V54H142V49H168V44H194V39H220V34H246V29H272V24H298V19H324V14H338" fill="none" stroke="var(--line)" stroke-width="var(--stroke)" stroke-linejoin="round"/>
<path d="M12 74H38V69H64" fill="none" stroke="var(--ac)" stroke-width="var(--stroke)"/>
<circle cx="51" cy="69" r="5" fill="var(--ac)"/>
<text x="40" y="50" fill="var(--ac)" style="font-size:23px;font-weight:500">76</text>
<g fill="var(--mute)"><text x="4" y="97">72</text><text x="68" y="90">80</text><text x="309" y="41">120</text></g>
</svg>
<div class="sub">1 von 2 sauber · Danach auf ♩ 80</div>
<button style="margin-top:10px;text-align:left">Vorspiel in 41 Tagen · Fahrplan →</button>
<div class="tools">
<button>Metronom</button><button>Stimmgerät</button>
</div>
<nav aria-label="Hauptnavigation">
<button aria-current="page"><svg viewBox="0 0 24 24"><path d="M4 4H20L22 14H2ZM12 14V21M7 21H17"/></svg>Pult</button>
<button><svg viewBox="0 0 24 24"><path d="M5 3H16L20 7V20H5ZM16 3V8H20M8 12H17M8 16H15"/></svg>Stücke</button>
<button><svg viewBox="0 0 24 24"><path d="M3 7H7L9 4H15L17 7H21V20H3Z"/><circle cx="12" cy="13" r="4"/></svg>Foto</button>
<button><svg viewBox="0 0 24 24"><path d="M4 4H20V21H4ZM8 2V6M16 2V6M7 10H17M7 14H15"/></svg>Tagebuch</button>
<button><svg viewBox="0 0 24 24"><circle cx="12" cy="7" r="4"/><path d="M4 21C4 12 20 12 20 21"/></svg>Profil</button>
</nav>
</main>
</div>
```

### 1-b Pult – Tempo zuerst: Eine große aktuelle Tempozahl und eine direkt daran anschließende Treppe ersetzen die farbige Kursübersicht und die vertikale Lektionenfolge (a, b, c, d, e, f).

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
<style>
.n1b{padding:50px 22px 0;font-size:16px;line-height:1.4}
.n1b *{box-sizing:border-box}
.n1b button{font:inherit;min-height:44px;min-width:44px;padding:0;color:var(--ac);background:none;border:0}
.n1b .row{display:flex;justify-content:space-between;align-items:center;gap:8px}
.n1b .sub{font-size:15px;color:var(--mute)}
.n1b h1{font:500 27px/1.25 var(--font-head);letter-spacing:-.7px;margin:19px 0 3px}
.n1b .go{font-size:18px;background:var(--ac);color:var(--on-ac);border-radius:var(--radius);padding:0 25px;height:54px}
.n1b .tools{position:absolute;bottom:112px;left:22px;right:22px;border-top:var(--stroke) solid var(--hair);display:flex;gap:10px;padding-top:12px}
.n1b .tools button{flex:1;height:49px;border:var(--stroke) solid var(--line);border-radius:var(--radius)}
.n1b nav{position:absolute;bottom:26px;left:12px;right:12px;display:flex;justify-content:space-between;border-top:var(--stroke) solid var(--hair);padding-top:10px}
.n1b nav button{color:var(--mute);font-size:15px;min-width:52px}
.n1b nav svg{display:block;width:23px;height:23px;margin:0 auto 4px;fill:none;stroke:currentColor;stroke-width:var(--stroke);stroke-linecap:round;stroke-linejoin:round}
.n1b nav [aria-current]{color:var(--ac);font-weight:600}
</style>
<main class="n1b">
<div class="row"><span style="font-size:24px;font-weight:500">Pult</span><button>Fahrplan · 41 Tage</button></div>
<h1>Sonatine op. 36 Nr. 1</h1>
<div class="sub">Clementi · Heute Takte 9–16</div>
<div class="row" style="align-items:flex-end;margin-top:18px">
<div style="font-size:94px;font-weight:300;letter-spacing:-6px;line-height:1;color:var(--ac)">76</div>
<div style="padding-bottom:9px;text-align:right">Schläge / Minute<br><span class="sub">Ziel ♩ 120</span></div>
</div>
<svg viewBox="0 0 346 104" width="100%" style="display:block;font-size:15px">
<path d="M8 70H34V65H60V60H86V55H112V50H138V45H164V40H190V35H216V30H242V25H268V20H294V15H320V10H338" fill="none" stroke="var(--line)" stroke-width="var(--stroke)" stroke-linejoin="round"/>
<path d="M8 70H34V65H60" stroke="var(--ac)" stroke-width="var(--stroke)" fill="none"/>
<circle cx="47" cy="65" r="5" fill="var(--ac)"/>
<g fill="var(--mute)"><text x="5" y="95">72</text><text x="38" y="95" fill="var(--ac)">76</text><text x="69" y="89">80</text><text x="307" y="38">120</text></g>
</svg>
<div class="row"><div>1 von 2 sauber<br><span class="sub">Nächste Stufe: 80</span></div><button class="go">Jetzt üben</button></div>
<div style="margin-top:34px;border-top:var(--stroke) solid var(--hair);padding-top:20px">
<div class="row"><span style="font-weight:500;font-size:18px">Das ganze Stück</span><span class="sub">38 Takte</span></div>
<svg viewBox="0 0 346 65" width="100%" style="display:block;margin-top:12px;font-size:15px">
<defs><pattern id="h1b" width="7" height="7" patternUnits="userSpaceOnUse" patternTransform="rotate(35)"><path d="M0 0V7" stroke="var(--warn)" stroke-width="var(--stroke)"/></pattern></defs>
<rect x="1" y="6" width="68" height="19" rx="9" fill="var(--ac)"/>
<rect x="74" y="6" width="68" height="19" rx="9" fill="url(#h1b)" stroke="var(--warn)" stroke-width="var(--stroke)"/>
<g fill="var(--card)" stroke="var(--line)" stroke-width="var(--stroke)"><rect x="147" y="6" width="68" height="19" rx="9"/><rect x="220" y="6" width="68" height="19" rx="9"/><rect x="293" y="6" width="52" height="19" rx="9"/></g>
<g text-anchor="middle" fill="var(--mute)"><text x="35" y="49">1–8</text><text x="108" y="49" fill="var(--warn)">9–16</text><text x="181" y="49">17–24</text><text x="254" y="49">25–32</text><text x="319" y="49">33–38</text></g>
</svg>
<div class="sub">1 sauber · 1 wackelig · 3 offen</div>
</div>
<div style="margin-top:22px;color:var(--mute);font-size:15px">Lehrer-Notiz</div>
<div style="margin-top:4px;font-size:17px">Linke Hand in T. 12 leiser</div>
<div class="tools"><button>Metronom</button><button>Stimmgerät</button></div>
<nav aria-label="Hauptnavigation">
<button aria-current="page"><svg viewBox="0 0 24 24"><path d="M4 4H20L22 14H2ZM12 14V21M7 21H17"/></svg>Pult</button>
<button><svg viewBox="0 0 24 24"><path d="M5 3H16L20 7V20H5ZM16 3V8H20M8 12H17M8 16H15"/></svg>Stücke</button>
<button><svg viewBox="0 0 24 24"><path d="M3 7H7L9 4H15L17 7H21V20H3Z"/><circle cx="12" cy="13" r="4"/></svg>Foto</button>
<button><svg viewBox="0 0 24 24"><path d="M4 4H20V21H4ZM8 2V6M16 2V6M7 10H17M7 14H15"/></svg>Tagebuch</button>
<button><svg viewBox="0 0 24 24"><circle cx="12" cy="7" r="4"/><path d="M4 21C4 12 20 12 20 21"/></svg>Profil</button>
</nav>
</main>
</div>
```

### 2-a Notenblatt-Auswertung – Das eigene Blatt: Das fotografierte Blatt mit direkt zugeordneten Abschnittsrahmen ersetzt das Titelmotiv, die Schwierigkeitsmarken und die vorgegebenen Lektionen (a, b, c, e, f).

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
<style>
.n2a{padding:50px 22px 0;font-size:16px;line-height:1.4}
.n2a *{box-sizing:border-box}
.n2a button{background:none;border:0;font:inherit;color:var(--ac);min-height:44px;min-width:44px;padding:0}
.n2a .row{display:flex;align-items:center;justify-content:space-between;gap:8px}
.n2a h1{font:500 26px/1.25 var(--font-head);letter-spacing:-.7px;margin:13px 0 5px}
.n2a .sub{color:var(--mute);font-size:15px}
.n2a .photo{background:var(--card);padding:11px;border-radius:var(--radius);margin-top:20px}
.n2a .photo svg{display:block;width:100%;border-radius:var(--radius);background:var(--bg)}
.n2a .go{position:absolute;left:22px;right:22px;bottom:32px;width:346px;background:var(--ac);color:var(--on-ac);height:55px;border-radius:var(--radius);font-size:18px;font-weight:500}
</style>
<main class="n2a">
<div class="row"><button>‹ Foto</button><span style="font-weight:500">Auswertung</span><button>Ändern</button></div>
<h1>Sonatine op. 36 Nr. 1</h1>
<div class="sub">Muzio Clementi</div>
<div class="row" style="margin-top:15px;font-size:17px"><span>C-Dur</span><span>4/4</span><span>♩ 120</span><span>38 Takte</span></div>
<div class="photo">
<svg viewBox="0 0 324 382" role="img" aria-label="Eigenes Notenfoto mit fünf Abschnittsrahmen; Takte 9 bis 16 sind gestrichelt markiert">
<defs>
<g id="staff2a" stroke="var(--fg)" stroke-width="var(--stroke)" fill="none">
<path d="M0 4H231M0 10H231M0 16H231M0 22H231M0 28H231M0 4V28M58 4V28M116 4V28M174 4V28M231 4V28" opacity=".45"/>
<path d="M14 22V2M31 16V-4M46 19V0M74 25V5M88 19V-1H105V14M130 16V-3M147 10V30M163 7V27M187 19V-1H204V13M221 22V2"/>
<g fill="var(--fg)" stroke="none"><ellipse cx="11" cy="22" rx="4" ry="3"/><ellipse cx="28" cy="16" rx="4" ry="3"/><ellipse cx="43" cy="19" rx="4" ry="3"/><ellipse cx="71" cy="25" rx="4" ry="3"/><ellipse cx="85" cy="19" rx="4" ry="3"/><ellipse cx="102" cy="14" rx="4" ry="3"/><ellipse cx="127" cy="16" rx="4" ry="3"/><ellipse cx="150" cy="10" rx="4" ry="3"/><ellipse cx="166" cy="7" rx="4" ry="3"/><ellipse cx="184" cy="19" rx="4" ry="3"/><ellipse cx="201" cy="13" rx="4" ry="3"/><ellipse cx="218" cy="22" rx="4" ry="3"/></g>
</g>
</defs>
<text x="162" y="28" text-anchor="middle" fill="var(--mute)" style="font-size:15px">Sonatine · Op. 36 No. 1</text>
<g transform="rotate(-.5 162 190)">
<use href="#staff2a" x="72" y="58"/><use href="#staff2a" x="72" y="122"/><use href="#staff2a" x="72" y="186"/><use href="#staff2a" x="72" y="250"/><use href="#staff2a" transform="translate(72 314) scale(.79 1)"/>
</g>
<g fill="none" stroke="var(--ac)" stroke-width="var(--stroke)" style="rx:var(--radius)">
<rect x="8" y="43" width="308" height="60" rx="14"/>
<rect x="8" y="107" width="308" height="60" rx="14" stroke="var(--warn)" stroke-dasharray="6 4"/>
<rect x="8" y="171" width="308" height="60" rx="14"/>
<rect x="8" y="235" width="308" height="60" rx="14"/>
<rect x="8" y="299" width="258" height="60" rx="14"/>
</g>
<g style="font-size:15px;font-weight:500" fill="var(--ac)"><text x="20" y="79">1–8</text><text x="17" y="143" fill="var(--warn)">9–16</text><text x="13" y="207">17–24</text><text x="13" y="271">25–32</text><text x="13" y="335">33–38</text></g>
</svg>
</div>
<div class="row" style="margin-top:7px"><span style="font-size:18px;font-weight:500">5 Abschnitte</span><button>Aufteilung ändern</button></div>
<div style="font-size:15px;color:var(--warn)">Gestrichelt: T. 9–16 könnten schwer sein.</div>
<div class="sub" style="margin-top:8px">Bitte prüfe die erkannten Angaben.</div>
<button class="go">Übeplan übernehmen</button>
</main>
</div>
```

### 2-b Notenblatt-Auswertung – Erst prüfen, dann übernehmen: Ein kompakter Prüfdialog mit editierbaren Werten und einer zweispaltig markierten Fotovorschau ersetzt die lineare Lektionenauswahl (a, b, c, d, e, f).

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
<style>
.n2b{padding:50px 22px 0;font-size:16px;line-height:1.4}
.n2b *{box-sizing:border-box}
.n2b button{font:inherit;min-height:44px;min-width:44px;background:none;border:0;color:var(--ac);padding:0}
.n2b .row{display:flex;align-items:center;justify-content:space-between;gap:8px}
.n2b h1{font:500 31px/1.2 var(--font-head);letter-spacing:-1px;margin:15px 0 5px}
.n2b .sub{font-size:15px;color:var(--mute)}
.n2b .edit{width:100%;display:flex;justify-content:space-between;align-items:center;min-height:49px;border-bottom:var(--stroke) solid var(--hair);text-align:right}
.n2b .edit span:first-child{color:var(--mute)}
.n2b .photo{padding:12px;border-radius:var(--radius);background:var(--card);margin-top:15px}
.n2b .go{background:var(--ac);color:var(--on-ac);height:55px;padding:0 19px;font-weight:500;border-radius:var(--radius)}
</style>
<main class="n2b">
<div class="row"><button>‹ Zurück</button><span class="sub">Foto 1 von 1</span></div>
<h1>Stimmt alles?</h1>
<div class="sub">Du kannst jede Angabe korrigieren.</div>
<div style="margin-top:15px">
<button class="edit"><span>Stück</span><span>Sonatine op. 36 Nr. 1 ›</span></button>
<button class="edit"><span>Komponist</span><span>Clementi ›</span></button>
<button class="edit"><span>Tonart und Takt</span><span>C-Dur · 4/4 ›</span></button>
<button class="edit"><span>Tempo</span><span>♩ 120 ›</span></button>
<button class="edit"><span>Umfang</span><span>38 Takte ›</span></button>
</div>
<div class="row" style="margin-top:12px"><span style="font-weight:500;font-size:18px">5 Abschnitte</span><button>Rahmen ändern</button></div>
<div class="photo">
<svg viewBox="0 0 322 208" width="100%" style="display:block;background:var(--bg);border-radius:var(--radius)" role="img" aria-label="Foto des Notenblatts mit fünf Übeabschnitten">
<defs>
<g id="line2b" fill="none" stroke="var(--fg)" stroke-width="var(--stroke)">
<path d="M0 4H135M0 9H135M0 14H135M0 19H135M0 24H135M0 4V24M45 4V24M90 4V24M135 4V24" opacity=".45"/>
<path d="M10 19V0M26 14V-3M38 21V4M56 17V0H73V11M83 14V-2M101 19V1M115 14V-3H129V8"/>
<g fill="var(--fg)" stroke="none"><ellipse cx="7" cy="19" rx="3.5" ry="2.5"/><ellipse cx="23" cy="14" rx="3.5" ry="2.5"/><ellipse cx="35" cy="21" rx="3.5" ry="2.5"/><ellipse cx="53" cy="17" rx="3.5" ry="2.5"/><ellipse cx="70" cy="11" rx="3.5" ry="2.5"/><ellipse cx="80" cy="14" rx="3.5" ry="2.5"/><ellipse cx="98" cy="19" rx="3.5" ry="2.5"/><ellipse cx="112" cy="14" rx="3.5" ry="2.5"/><ellipse cx="126" cy="8" rx="3.5" ry="2.5"/></g>
</g>
</defs>
<use href="#line2b" x="14" y="34"/><use href="#line2b" x="173" y="34"/><use href="#line2b" x="14" y="100"/><use href="#line2b" x="173" y="100"/><use href="#line2b" x="14" y="166"/>
<g fill="none" stroke="var(--ac)" stroke-width="var(--stroke)">
<rect x="6" y="6" width="151" height="60" rx="13"/><rect x="165" y="6" width="151" height="60" rx="13" stroke="var(--warn)" stroke-dasharray="6 4"/><rect x="6" y="72" width="151" height="60" rx="13"/><rect x="165" y="72" width="151" height="60" rx="13"/><rect x="6" y="138" width="151" height="60" rx="13"/>
</g>
<g fill="var(--ac)" style="font-size:15px"><text x="15" y="25">T. 1–8</text><text x="174" y="25" fill="var(--warn)">T. 9–16</text><text x="15" y="91">T. 17–24</text><text x="174" y="91">T. 25–32</text><text x="15" y="157">T. 33–38</text></g>
</svg>
</div>
<div style="margin-top:12px;font-size:15px;color:var(--warn)">Gestrichelt = vermutlich schwer</div>
<div class="row" style="position:absolute;bottom:32px;left:22px;right:22px"><button>Neues Foto</button><button class="go">Übeplan übernehmen</button></div>
</main>
</div>
```

### 3-a Üben – Das Instrument bleibt im Mittelpunkt: Eine aus Entfernung ablesbare Tempoanzeige, das eigene Notenfoto und zwei gleichwertige Rückmeldungen ersetzen die Bildschirmklaviatur und die geführte Einzelnotenübung (a, b, c, d, e, f).

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
<style>
.n3a{padding:49px 22px 0;font-size:16px;line-height:1.4}
.n3a *{box-sizing:border-box}
.n3a button{font:inherit;color:var(--ac);min-height:44px;min-width:44px;background:none;border:0;padding:0}
.n3a .row{display:flex;align-items:center;justify-content:space-between;gap:10px}
.n3a .sub{font-size:15px;color:var(--mute)}
.n3a .tempo{font:300 104px/1 var(--font-head);letter-spacing:-6px;font-variant-numeric:tabular-nums}
.n3a .adjust{height:54px;width:54px;background:var(--card);border-radius:var(--radius);font-size:30px;font-weight:300}
.n3a .photo{background:var(--card);border-radius:var(--radius);padding:12px;margin-top:19px}
.n3a .answer{display:flex;gap:12px;margin-top:14px}
.n3a .answer button{flex:1;height:66px;border-radius:var(--radius);font-size:21px;font-weight:500}
.n3a .log{display:flex;justify-content:space-between;padding:9px 0;border-bottom:var(--stroke) solid var(--hair);font-size:15px}
</style>
<main class="n3a">
<div class="row"><button>‹ Pult</button><span style="font-size:18px;font-weight:500">Takte 9–16</span><button>Ende</button></div>
<div class="sub" style="text-align:center;margin-top:4px">Sonatine op. 36 Nr. 1 · 4/4</div>
<div class="row" style="margin:14px 15px 0">
<button class="adjust" aria-label="Tempo verringern">−</button><div class="tempo">76</div><button class="adjust" aria-label="Tempo erhöhen">+</button>
</div>
<div style="text-align:center;color:var(--mute);font-size:15px">♩ pro Minute · Ziel 120</div>
<div class="photo">
<svg viewBox="0 0 322 142" width="100%" style="display:block;background:var(--bg);border-radius:var(--radius)" role="img" aria-label="Ausschnitt des eigenen Notenfotos, Takte 9 bis 16">
<defs>
<g id="s3a" stroke="var(--fg)" stroke-width="var(--stroke)" fill="none">
<path d="M0 4H284M0 11H284M0 18H284M0 25H284M0 32H284M0 4V32M71 4V32M142 4V32M213 4V32M284 4V32" opacity=".5"/>
<path d="M14 25V2M33 18V-5H50V12M64 22V0M86 28V5M102 21V-2H119V15M133 11V34M156 18V-5M174 11V34M191 8V31M205 15V-8M229 22V0H246V13M262 18V-4M276 25V3"/>
<g fill="var(--fg)" stroke="none"><ellipse cx="10" cy="25" rx="5" ry="3.5"/><ellipse cx="29" cy="18" rx="5" ry="3.5"/><ellipse cx="46" cy="12" rx="5" ry="3.5"/><ellipse cx="60" cy="22" rx="5" ry="3.5"/><ellipse cx="82" cy="28" rx="5" ry="3.5"/><ellipse cx="98" cy="21" rx="5" ry="3.5"/><ellipse cx="115" cy="15" rx="5" ry="3.5"/><ellipse cx="137" cy="11" rx="5" ry="3.5"/><ellipse cx="152" cy="18" rx="5" ry="3.5"/><ellipse cx="178" cy="11" rx="5" ry="3.5"/><ellipse cx="195" cy="8" rx="5" ry="3.5"/><ellipse cx="201" cy="15" rx="5" ry="3.5"/><ellipse cx="225" cy="22" rx="5" ry="3.5"/><ellipse cx="242" cy="13" rx="5" ry="3.5"/><ellipse cx="258" cy="18" rx="5" ry="3.5"/><ellipse cx="272" cy="25" rx="5" ry="3.5"/></g>
</g>
</defs>
<use href="#s3a" x="19" y="28"/><use href="#s3a" x="19" y="95"/>
<g fill="var(--mute)" style="font-size:15px"><text x="18" y="18">9</text><text x="18" y="85">13</text></g>
</svg>
</div>
<div class="row" style="margin-top:8px"><span class="sub">Linke Hand in T. 12 leiser</span><button>Foto öffnen</button></div>
<button style="width:100%;background:var(--ac2);border-radius:var(--radius);height:49px;font-weight:500">Start · 4 Schläge einzählen</button>
<div class="row" style="margin-top:19px"><span style="font-weight:500">Wie war es?</span><span class="sub">1 von 2 sauber</span></div>
<div class="answer"><button style="background:var(--card);color:var(--fg)">Nochmal</button><button style="background:var(--ac);color:var(--on-ac)">Sauber</button></div>
<div class="sub" style="margin-top:12px;text-align:center">Noch einmal sauber → ♩ 80</div>
<div class="row" style="margin-top:10px"><span style="font-weight:500">Durchgänge</span><button>Alle ansehen</button></div>
<div class="log"><span>2. Durchgang</span><span>♩ 76</span><span style="color:var(--ac)">Sauber</span></div>
<div class="log"><span>1. Durchgang</span><span>♩ 76</span><span style="color:var(--warn)">Nochmal</span></div>
</main>
</div>
```

### 3-b Üben – Noten zuerst: Der Ausschnitt des eigenen Blatts erhält den größten zusammenhängenden Raum, während der Countdown und das Tempo als eigenständige Metronomsteuerung darunter liegen (a, b, c, d, e, f).

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
<style>
.n3b{padding:50px 22px 0;font-size:16px;line-height:1.4}
.n3b *{box-sizing:border-box}
.n3b button{font:inherit;min-height:44px;min-width:44px;background:none;color:var(--ac);border:0;padding:0}
.n3b .row{display:flex;justify-content:space-between;align-items:center;gap:10px}
.n3b .sub{font-size:15px;color:var(--mute)}
.n3b .photo{background:var(--card);border-radius:var(--radius);padding:10px;margin-top:9px}
.n3b .tempo{font:300 80px/1 var(--font-head);letter-spacing:-4px}
.n3b .answers{display:flex;gap:12px;margin-top:12px}
.n3b .answers button{height:62px;flex:1;border:var(--stroke) solid var(--line);border-radius:var(--radius);color:var(--mute);font-size:20px}
</style>
<main class="n3b">
<div class="row"><button>‹ Ende</button><span style="font-size:19px;font-weight:500">Takte 9–16</span><button>Optionen</button></div>
<div class="row" style="margin-top:10px"><span>Sonatine op. 36 Nr. 1</span><button>Vergrößern</button></div>
<div class="photo">
<svg viewBox="0 0 326 231" width="100%" style="display:block;background:var(--bg);border-radius:var(--radius)" role="img" aria-label="Vergrößerter Fotoausschnitt mit zwei Notensystemen">
<defs>
<g id="s3b" fill="none" stroke="var(--fg)" stroke-width="var(--stroke)">
<path d="M0 4H290M0 12H290M0 20H290M0 28H290M0 36H290M0 4V36M72 4V36M145 4V36M217 4V36M290 4V36" opacity=".48"/>
<path d="M15 28V3M32 20V-5H51V12M65 24V0M88 32V7M105 24V-1H123V16M135 12V37M157 20V-5M177 12V37M196 8V33M208 16V-9M233 24V-1H251V15M266 20V-5M280 28V3"/>
<g fill="var(--fg)" stroke="none"><ellipse cx="11" cy="28" rx="5" ry="3.5"/><ellipse cx="28" cy="20" rx="5" ry="3.5"/><ellipse cx="47" cy="12" rx="5" ry="3.5"/><ellipse cx="61" cy="24" rx="5" ry="3.5"/><ellipse cx="84" cy="32" rx="5" ry="3.5"/><ellipse cx="101" cy="24" rx="5" ry="3.5"/><ellipse cx="119" cy="16" rx="5" ry="3.5"/><ellipse cx="139" cy="12" rx="5" ry="3.5"/><ellipse cx="153" cy="20" rx="5" ry="3.5"/><ellipse cx="181" cy="12" rx="5" ry="3.5"/><ellipse cx="200" cy="8" rx="5" ry="3.5"/><ellipse cx="204" cy="16" rx="5" ry="3.5"/><ellipse cx="229" cy="24" rx="5" ry="3.5"/><ellipse cx="247" cy="15" rx="5" ry="3.5"/><ellipse cx="262" cy="20" rx="5" ry="3.5"/><ellipse cx="276" cy="28" rx="5" ry="3.5"/></g>
</g>
</defs>
<g fill="var(--mute)" style="font-size:15px"><text x="18" y="25">9</text><text x="18" y="133">13</text></g>
<use href="#s3b" x="18" y="43"/><use href="#s3b" x="18" y="151"/>
<path d="M238 95H300" stroke="var(--warn)" stroke-width="var(--stroke)" stroke-dasharray="4 4"/>
<text x="235" y="118" fill="var(--warn)" style="font-size:15px">T. 12</text>
</svg>
</div>
<div class="sub" style="margin-top:12px">Linke Hand in T. 12 leiser</div>
<div class="row" style="margin-top:20px">
<div><div class="tempo">76</div><div class="sub">♩ / Min. · 4/4</div></div>
<div style="text-align:right">
<div class="sub">Einzählen</div>
<div style="font-size:40px;font-weight:300;color:var(--ac)">3 <span style="font-size:18px;color:var(--mute)">2　1</span></div>
<div style="display:flex;gap:7px;justify-content:flex-end;margin-top:5px">
<svg viewBox="0 0 120 12" width="120"><circle cx="8" cy="6" r="5" fill="var(--ac)"/><circle cx="43" cy="6" r="5" fill="var(--ac)"/><circle cx="78" cy="6" r="5" fill="var(--line)"/><circle cx="113" cy="6" r="5" fill="var(--line)"/></svg>
</div>
</div>
</div>
<button style="width:100%;background:var(--ac2);border-radius:var(--radius);margin-top:19px;height:51px;font-size:18px">Einzählen stoppen</button>
<div class="row" style="margin-top:14px"><span>1 von 2 sauber</span><span class="sub">Danach ♩ 80</span></div>
<div class="answers"><button disabled>Nochmal</button><button disabled>Sauber</button></div>
<div class="sub" style="margin-top:10px">Nach dem Durchgang selbst bewerten.</div>
<div class="row" style="border-top:var(--stroke) solid var(--hair);margin-top:15px;padding-top:5px"><span class="sub">2 Durchgänge · zuletzt sauber</span><button>Protokoll</button></div>
</main>
</div>
```

### 4-a Stücke – Eigene Sammlung: Eine ruhige, nach letzter Verwendung sortierte Setliste mit tatsächlichem Übestand ersetzt die bunten Titelbilder, Genre-Filter und Schwierigkeitsstufen (a, b, c, d, e, f).

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
<style>
.n4a{padding:52px 22px 0;font-size:16px;line-height:1.4}
.n4a *{box-sizing:border-box}
.n4a button{font:inherit;min-height:44px;min-width:44px;background:none;color:var(--ac);border:0;padding:0}
.n4a .row{display:flex;align-items:center;justify-content:space-between;gap:9px}
.n4a .sub{font-size:15px;color:var(--mute)}
.n4a h1{font:500 35px/1.2 var(--font-head);letter-spacing:-1.2px;margin:0}
.n4a .item{display:block;width:100%;text-align:left;padding:22px 0;border-bottom:var(--stroke) solid var(--hair);color:var(--fg)}
.n4a .title{font-size:21px;font-weight:500;letter-spacing:-.4px}
.n4a nav{position:absolute;bottom:26px;left:12px;right:12px;display:flex;justify-content:space-between;border-top:var(--stroke) solid var(--hair);padding-top:10px}
.n4a nav button{color:var(--mute);font-size:15px;min-width:52px}
.n4a nav svg{display:block;width:23px;height:23px;margin:0 auto 4px;fill:none;stroke:currentColor;stroke-width:var(--stroke);stroke-linecap:round;stroke-linejoin:round}
.n4a nav [aria-current]{color:var(--ac);font-weight:600}
</style>
<main class="n4a">
<div class="row"><h1>Stücke</h1><button>Auswählen</button></div>
<div class="sub" style="margin-top:8px">2 eigene Notenblätter</div>
<button style="display:flex;align-items:center;gap:12px;background:var(--card);color:var(--mute);border-radius:var(--radius);width:100%;height:49px;padding:0 15px;margin-top:25px">
<svg viewBox="0 0 24 24" width="21" height="21" fill="none" stroke="var(--mute)" stroke-width="var(--stroke)"><circle cx="10" cy="10" r="7"/><path d="M15 15L21 21"/></svg>Stück oder Komponist suchen</button>
<div class="row" style="margin-top:17px"><span class="sub">Zuletzt geübt</span><button>Sortieren ↓</button></div>
<button class="item">
<div class="row"><span class="title">Sonatine op. 36 Nr. 1</span><span style="color:var(--ac);font-size:24px">›</span></div>
<div class="sub">Clementi · Klavier</div>
<svg viewBox="0 0 346 24" width="100%" style="display:block;margin:14px 0 7px">
<defs><pattern id="h4a" width="6" height="6" patternUnits="userSpaceOnUse" patternTransform="rotate(35)"><path d="M0 0V6" stroke="var(--warn)" stroke-width="var(--stroke)"/></pattern></defs>
<rect x="1" y="4" width="68" height="12" rx="6" fill="var(--ac)"/><rect x="74" y="4" width="68" height="12" rx="6" fill="url(#h4a)" stroke="var(--warn)" stroke-width="var(--stroke)"/>
<g fill="var(--card)" stroke="var(--line)" stroke-width="var(--stroke)"><rect x="147" y="4" width="68" height="12" rx="6"/><rect x="220" y="4" width="68" height="12" rx="6"/><rect x="293" y="4" width="52" height="12" rx="6"/></g>
</svg>
<div class="row"><span style="color:var(--ac)">T. 9–16 · ♩ 76</span><span class="sub">Heute</span></div>
</button>
<button class="item">
<div class="row"><span class="title">Air</span><span style="color:var(--ac);font-size:24px">›</span></div>
<div class="sub">Johann Sebastian Bach · Cello</div>
<div class="row" style="margin-top:16px"><span>Erster Abschnitt</span><span class="sub">12. Dez.</span></div>
</button>
<button style="display:flex;align-items:center;justify-content:center;width:100%;border:var(--stroke) solid var(--line);border-radius:var(--radius);height:54px;margin-top:31px;font-weight:500">+ Notenblatt fotografieren</button>
<div class="sub" style="margin-top:16px;text-align:center">Deine Stücke bleiben auf diesem iPhone.</div>
<nav aria-label="Hauptnavigation">
<button><svg viewBox="0 0 24 24"><path d="M4 4H20L22 14H2ZM12 14V21M7 21H17"/></svg>Pult</button>
<button aria-current="page"><svg viewBox="0 0 24 24"><path d="M5 3H16L20 7V20H5ZM16 3V8H20M8 12H17M8 16H15"/></svg>Stücke</button>
<button><svg viewBox="0 0 24 24"><path d="M3 7H7L9 4H15L17 7H21V20H3Z"/><circle cx="12" cy="13" r="4"/></svg>Foto</button>
<button><svg viewBox="0 0 24 24"><path d="M4 4H20V21H4ZM8 2V6M16 2V6M7 10H17M7 14H15"/></svg>Tagebuch</button>
<button><svg viewBox="0 0 24 24"><circle cx="12" cy="7" r="4"/><path d="M4 21C4 12 20 12 20 21"/></svg>Profil</button>
</nav>
</main>
</div>
```

### 4-b Stücke – Nach Instrument: Die Sammlung ist nach den tatsächlich gespielten Instrumenten gruppiert und zeigt eigene Fotovorschauen statt eines kommerziellen Liederkatalogs (a, b, d, e, f).

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
<style>
.n4b{padding:52px 22px 0;font-size:16px;line-height:1.4}
.n4b *{box-sizing:border-box}
.n4b button{font:inherit;min-height:44px;min-width:44px;background:none;border:0;color:var(--ac);padding:0}
.n4b .row{display:flex;align-items:center;justify-content:space-between;gap:12px}
.n4b .sub{font-size:15px;color:var(--mute)}
.n4b h1{font:500 34px/1.2 var(--font-head);letter-spacing:-1px;margin:0}
.n4b h2{font:500 20px var(--font-head);margin:0}
.n4b .entry{display:flex;align-items:center;width:100%;gap:18px;text-align:left;margin-top:12px;color:var(--fg)}
.n4b .sheet{flex:0 0 92px;width:92px;height:119px;border-radius:var(--radius);background:var(--card);padding:8px}
.n4b nav{position:absolute;bottom:26px;left:12px;right:12px;display:flex;justify-content:space-between;border-top:var(--stroke) solid var(--hair);padding-top:10px}
.n4b nav button{color:var(--mute);font-size:15px;min-width:52px}
.n4b nav svg{display:block;width:23px;height:23px;margin:0 auto 4px;fill:none;stroke:currentColor;stroke-width:var(--stroke);stroke-linecap:round;stroke-linejoin:round}
.n4b nav [aria-current]{color:var(--ac);font-weight:600}
</style>
<main class="n4b">
<div class="row"><h1>Stücke</h1><button>Suchen</button></div>
<div class="row" style="margin-top:12px"><span class="sub">2 Stücke</span><button>Nach Instrument ↓</button></div>
<div style="margin-top:30px">
<div class="row"><h2>Klavier</h2><span class="sub">1 Stück</span></div>
<button class="entry">
<svg class="sheet" viewBox="0 0 76 103" role="img" aria-label="Fotovorschau Sonatine">
<defs><g id="p4b" fill="none" stroke="var(--mute)" stroke-width="var(--stroke)">
<path d="M2 3H74M2 6H74M2 9H74M2 12H74M2 15H74M2 3V15M26 3V15M50 3V15M74 3V15" opacity=".45"/>
<path d="M10 12V2M19 9V0M34 12V2M43 8V0M59 10V0M68 13V3"/>
<g fill="var(--fg)" stroke="none"><circle cx="8" cy="12" r="2"/><circle cx="17" cy="9" r="2"/><circle cx="32" cy="12" r="2"/><circle cx="41" cy="8" r="2"/><circle cx="57" cy="10" r="2"/><circle cx="66" cy="13" r="2"/></g></g></defs>
<use href="#p4b" y="5"/><use href="#p4b" y="29"/><use href="#p4b" y="53"/><use href="#p4b" y="77"/>
<rect x="1" y="27" width="74" height="20" rx="7" fill="none" stroke="var(--warn)" stroke-width="var(--stroke)" stroke-dasharray="4 3"/>
</svg>
<span style="flex:1"><span style="display:block;font-size:20px;font-weight:500">Sonatine op. 36 Nr. 1</span><span class="sub">Clementi</span><span style="display:block;margin-top:13px;color:var(--ac)">Weiter bei T. 9–16</span></span>
</button>
</div>
<div style="margin-top:31px;border-top:var(--stroke) solid var(--hair);padding-top:23px">
<div class="row"><h2>Cello</h2><span class="sub">1 Stück</span></div>
<button class="entry">
<svg class="sheet" viewBox="0 0 76 103" role="img" aria-label="Fotovorschau Air">
<defs><g id="c4b" fill="none" stroke="var(--mute)" stroke-width="var(--stroke)">
<path d="M2 4H74M2 8H74M2 12H74M2 16H74M2 20H74M2 4V20M38 4V20M74 4V20" opacity=".45"/>
<path d="M12 16V2M29 12V0M49 8V22M67 16V2"/>
<g fill="var(--fg)" stroke="none"><ellipse cx="10" cy="16" rx="3" ry="2"/><ellipse cx="27" cy="12" rx="3" ry="2"/><ellipse cx="51" cy="8" rx="3" ry="2"/><ellipse cx="65" cy="16" rx="3" ry="2"/></g></g></defs>
<use href="#c4b" y="7"/><use href="#c4b" y="40"/><use href="#c4b" y="73"/>
</svg>
<span style="flex:1"><span style="display:block;font-size:20px;font-weight:500">Air</span><span class="sub">Johann Sebastian Bach</span><span style="display:block;margin-top:13px;color:var(--ac)">Abschnitt öffnen</span></span>
</button>
</div>
<button style="margin-top:40px;background:var(--ac2);border-radius:var(--radius);width:100%;height:54px;font-weight:500">Neues Notenblatt fotografieren</button>
<nav aria-label="Hauptnavigation">
<button><svg viewBox="0 0 24 24"><path d="M4 4H20L22 14H2ZM12 14V21M7 21H17"/></svg>Pult</button>
<button aria-current="page"><svg viewBox="0 0 24 24"><path d="M5 3H16L20 7V20H5ZM16 3V8H20M8 12H17M8 16H15"/></svg>Stücke</button>
<button><svg viewBox="0 0 24 24"><path d="M3 7H7L9 4H15L17 7H21V20H3Z"/><circle cx="12" cy="13" r="4"/></svg>Foto</button>
<button><svg viewBox="0 0 24 24"><path d="M4 4H20V21H4ZM8 2V6M16 2V6M7 10H17M7 14H15"/></svg>Tagebuch</button>
<button><svg viewBox="0 0 24 24"><circle cx="12" cy="7" r="4"/><path d="M4 21C4 12 20 12 20 21"/></svg>Profil</button>
</nav>
</main>
</div>
```

### 5-a Tagebuch – Übezeit und Verlauf: Ein vertikales Zeitdiagramm mit echten Übungsminuten und ein chronologisches Protokoll ersetzen Serienabzeichen, Sternesummen und Kennzahlenkacheln (a, b, c, d, e, f).

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
<style>
.n5a{padding:51px 22px 0;font-size:16px;line-height:1.4}
.n5a *{box-sizing:border-box}
.n5a button{font:inherit;background:none;border:0;color:var(--ac);min-width:44px;min-height:44px;padding:0}
.n5a .row{display:flex;align-items:center;justify-content:space-between;gap:8px}
.n5a .sub{font-size:15px;color:var(--mute)}
.n5a h1{font:500 31px/1.2 var(--font-head);letter-spacing:-1px;margin:0}
.n5a .entry{width:100%;display:flex;justify-content:space-between;align-items:center;padding:13px 0;border-bottom:var(--stroke) solid var(--hair);text-align:left;color:var(--fg)}
.n5a nav{position:absolute;bottom:26px;left:12px;right:12px;display:flex;justify-content:space-between;border-top:var(--stroke) solid var(--hair);padding-top:10px}
.n5a nav button{color:var(--mute);font-size:15px;min-width:52px}
.n5a nav svg{display:block;width:23px;height:23px;margin:0 auto 4px;fill:none;stroke:currentColor;stroke-width:var(--stroke);stroke-linecap:round;stroke-linejoin:round}
.n5a nav [aria-current]{color:var(--ac);font-weight:600}
</style>
<main class="n5a">
<div class="row"><h1>Tagebuch</h1><button>+ Eintrag</button></div>
<div class="row" style="margin-top:18px"><span class="sub">8.–14. Dezember</span><button>7 Tage ↓</button></div>
<div style="display:flex;align-items:baseline;gap:12px">
<span style="font-size:64px;font-weight:300;letter-spacing:-3px;line-height:1.08">52</span>
<span style="font-size:21px;color:var(--mute)">Minuten</span>
</div>
<svg viewBox="0 0 346 149" width="100%" style="display:block;margin-top:10px;font-size:15px" role="img" aria-label="Übezeit Dienstag bis Montag: 0, 0, 0, 14, 10, 16 und 12 Minuten">
<g fill="none" stroke="var(--hair)" stroke-width="var(--stroke)"><path d="M0 111H346M0 61H346M0 11H346"/></g>
<g fill="var(--ac2)"><rect x="159" y="41" width="27" height="70" rx="12"/><rect x="208" y="61" width="27" height="50" rx="12"/><rect x="257" y="31" width="27" height="80" rx="12"/></g>
<rect x="306" y="51" width="27" height="60" rx="12" fill="var(--ac)"/>
<g fill="var(--mute)" text-anchor="middle"><text x="25" y="137">Di</text><text x="74" y="137">Mi</text><text x="123" y="137">Do</text><text x="172" y="137">Fr</text><text x="221" y="137">Sa</text><text x="270" y="137">So</text><text x="319" y="137" fill="var(--ac)">Mo</text>
<text x="172" y="33">14</text><text x="221" y="53">10</text><text x="270" y="23">16</text><text x="319" y="43" fill="var(--ac)">12</text></g>
</svg>
<div class="row" style="margin-top:8px"><span style="font-size:19px;font-weight:500">Übeprotokoll</span><button>Alle Stücke ↓</button></div>
<button class="entry"><span><span style="font-weight:500">Heute · Sonatine</span><br><span class="sub">T. 9–16 · ♩ 76</span></span><span>12 Min. ›</span></button>
<button class="entry"><span><span style="font-weight:500">Gestern · Sonatine</span><br><span class="sub">T. 9–16 · ♩ 72 · 2 sauber</span></span><span>16 Min. ›</span></button>
<button class="entry"><span><span style="font-weight:500">12. Dez. · Air</span><br><span class="sub">Cello · Erster Abschnitt</span></span><span>10 Min. ›</span></button>
<button class="entry"><span><span style="font-weight:500">11. Dez. · Sonatine</span><br><span class="sub">T. 1–8 · sauber</span></span><span>14 Min. ›</span></button>
<div class="row" style="margin-top:10px"><span class="sub">Lehrer-Notiz</span><button>Bearbeiten</button></div>
<div style="font-size:17px">Linke Hand in T. 12 leiser</div>
<nav aria-label="Hauptnavigation">
<button><svg viewBox="0 0 24 24"><path d="M4 4H20L22 14H2ZM12 14V21M7 21H17"/></svg>Pult</button>
<button><svg viewBox="0 0 24 24"><path d="M5 3H16L20 7V20H5ZM16 3V8H20M8 12H17M8 16H15"/></svg>Stücke</button>
<button><svg viewBox="0 0 24 24"><path d="M3 7H7L9 4H15L17 7H21V20H3Z"/><circle cx="12" cy="13" r="4"/></svg>Foto</button>
<button aria-current="page"><svg viewBox="0 0 24 24"><path d="M4 4H20V21H4ZM8 2V6M16 2V6M7 10H17M7 14H15"/></svg>Tagebuch</button>
<button><svg viewBox="0 0 24 24"><circle cx="12" cy="7" r="4"/><path d="M4 21C4 12 20 12 20 21"/></svg>Profil</button>
</nav>
</main>
</div>
```

### 5-b Tagebuch – Der musikalische Rückblick: Eine einzelne Übesitzung mit Lehrer-Notiz, Tempostufen und Aufnahmevergleich wird anstelle einer allgemeinen Leistungsübersicht ausführlich dargestellt (a, b, c, d, e, f).

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
<style>
.n5b{padding:51px 22px 0;font-size:16px;line-height:1.4}
.n5b *{box-sizing:border-box}
.n5b button{font:inherit;background:none;color:var(--ac);border:0;min-height:44px;min-width:44px;padding:0}
.n5b .row{display:flex;align-items:center;justify-content:space-between;gap:10px}
.n5b .sub{font-size:15px;color:var(--mute)}
.n5b h1{font:500 31px/1.2 var(--font-head);letter-spacing:-1px;margin:0}
.n5b .note{background:var(--card);border-radius:var(--radius);padding:12px 17px 18px;margin-top:19px}
.n5b nav{position:absolute;bottom:26px;left:12px;right:12px;display:flex;justify-content:space-between;border-top:var(--stroke) solid var(--hair);padding-top:10px}
.n5b nav button{color:var(--mute);font-size:15px;min-width:52px}
.n5b nav svg{display:block;width:23px;height:23px;margin:0 auto 4px;fill:none;stroke:currentColor;stroke-width:var(--stroke);stroke-linecap:round;stroke-linejoin:round}
.n5b nav [aria-current]{color:var(--ac);font-weight:600}
</style>
<main class="n5b">
<div class="row"><h1>Tagebuch</h1><button>Alle Einträge</button></div>
<div class="row" style="margin-top:17px"><button aria-label="Voriger Tag" style="text-align:left;font-size:26px">‹</button><span>Montag, 14. Dezember</span><button aria-label="Nächster Tag" disabled style="color:var(--mute);font-size:26px;text-align:right">›</button></div>
<div style="margin-top:20px;font-size:24px;font-weight:500;letter-spacing:-.5px">Sonatine op. 36 Nr. 1</div>
<div class="sub" style="margin-top:4px">Clementi · Takte 9–16 · 12 Minuten</div>
<div class="note">
<div class="row"><span class="sub">Lehrer-Notiz</span><button>Ändern</button></div>
<div style="font-size:21px;line-height:1.35">Linke Hand in T. 12 leiser</div>
</div>
<div class="row" style="margin-top:22px"><span style="font-size:19px;font-weight:500">Dein Tempo</span><span class="sub">Gleiches Stück</span></div>
<svg viewBox="0 0 346 105" width="100%" style="display:block;margin-top:5px;font-size:15px" role="img" aria-label="Gestern Tempo 72, heute Tempo 76. Nächste Stufe 80 noch nicht erreicht.">
<path d="M9 60H122V40H235V20H337" fill="none" stroke="var(--line)" stroke-width="var(--stroke)" stroke-linejoin="round"/>
<path d="M9 60H122V40H180" fill="none" stroke="var(--ac)" stroke-width="var(--stroke)"/>
<circle cx="57" cy="60" r="4" fill="var(--ac)"/><circle cx="180" cy="40" r="5" fill="var(--ac)"/>
<g fill="var(--mute)" text-anchor="middle"><text x="57" y="45">♩ 72</text><text x="180" y="25" fill="var(--ac)" style="font-size:19px">♩ 76</text><text x="284" y="45">♩ 80</text><text x="57" y="91">Gestern</text><text x="180" y="91">Heute</text><text x="284" y="91">Nächste</text></g>
</svg>
<div class="row" style="padding:12px 0;border-bottom:var(--stroke) solid var(--hair)"><span>1. Durchgang · ♩ 76</span><span style="color:var(--warn)">Nochmal</span></div>
<div class="row" style="padding:12px 0;border-bottom:var(--stroke) solid var(--hair)"><span>2. Durchgang · ♩ 76</span><span style="color:var(--ac)">Sauber</span></div>
<div class="row" style="margin-top:15px"><span style="font-weight:500">Aufnahmen</span><button>Vergleichen</button></div>
<button style="background:var(--ac2);border-radius:var(--radius);width:100%;height:49px;padding:0 15px;display:flex;align-items:center;gap:13px">
<svg viewBox="0 0 20 20" width="18" height="18"><path d="M4 2L17 10L4 18Z" fill="var(--ac)"/></svg>
<span>2. Durchgang</span>
<svg viewBox="0 0 100 26" width="100" height="26" stroke="var(--ac)" stroke-width="var(--stroke)" stroke-linecap="round"><path d="M3 10V16M9 7V19M15 4V22M21 9V17M27 11V15M33 7V19M39 2V24M45 5V21M51 9V17M57 4V22M63 7V19M69 11V15M75 6V20M81 9V17M87 4V22M93 8V18M99 11V15"/></svg>
<span style="margin-left:auto;font-size:15px">0:28</span></button>
<nav aria-label="Hauptnavigation">
<button><svg viewBox="0 0 24 24"><path d="M4 4H20L22 14H2ZM12 14V21M7 21H17"/></svg>Pult</button>
<button><svg viewBox="0 0 24 24"><path d="M5 3H16L20 7V20H5ZM16 3V8H20M8 12H17M8 16H15"/></svg>Stücke</button>
<button><svg viewBox="0 0 24 24"><path d="M3 7H7L9 4H15L17 7H21V20H3Z"/><circle cx="12" cy="13" r="4"/></svg>Foto</button>
<button aria-current="page"><svg viewBox="0 0 24 24"><path d="M4 4H20V21H4ZM8 2V6M16 2V6M7 10H17M7 14H15"/></svg>Tagebuch</button>
<button><svg viewBox="0 0 24 24"><circle cx="12" cy="7" r="4"/><path d="M4 21C4 12 20 12 20 21"/></svg>Profil</button>
</nav>
</main>
</div>
```

### 6-a Fortschritt – Der Fahrplan: Ein datierter Probenplan mit konkreten musikalischen Zwischenzielen ersetzt eine abstrakte Gesamtprozentzahl, Fortschrittsbalken und Abzeichen (a, b, c, d, e, f).

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
<style>
.n6a{padding:50px 22px 0;font-size:16px;line-height:1.4}
.n6a *{box-sizing:border-box}
.n6a button{font:inherit;min-height:44px;min-width:44px;padding:0;background:none;border:0;color:var(--ac)}
.n6a .row{display:flex;justify-content:space-between;align-items:center;gap:10px}
.n6a .sub{font-size:15px;color:var(--mute)}
.n6a h1{font:500 27px/1.2 var(--font-head);letter-spacing:-.7px;margin:20px 0 5px}
.n6a .step{position:relative;padding:0 0 23px 27px;margin-left:6px;border-left:var(--stroke) solid var(--line)}
.n6a .step::before{content:"";position:absolute;left:-6px;top:5px;width:10px;height:10px;border-radius:var(--radius);background:var(--bg);border:var(--stroke) solid var(--ac)}
.n6a .now::before{background:var(--ac)}
.n6a .step:last-child{border:0;padding-bottom:0}
.n6a .go{position:absolute;left:22px;right:22px;bottom:32px;width:346px;height:55px;border-radius:var(--radius);background:var(--ac);color:var(--on-ac);font-size:18px;font-weight:500}
</style>
<main class="n6a">
<div class="row"><button>‹ Pult</button><span style="font-weight:500;font-size:18px">Fahrplan</span><button>Ändern</button></div>
<h1>Vorspiel Musikschule</h1>
<div class="sub">24. Jänner · Sonatine op. 36 Nr. 1</div>
<div style="display:flex;align-items:baseline;gap:12px;margin-top:21px">
<span style="font-size:83px;font-weight:300;letter-spacing:-4px;line-height:1;color:var(--ac)">41</span>
<span style="font-size:23px">Tage bis dahin</span>
</div>
<div style="margin-top:25px;padding:17px 19px;background:var(--ac2);border-radius:var(--radius)">
<div class="row"><span style="font-size:20px;font-weight:500">Heute üben</span><span style="color:var(--ac);font-size:19px">12 Min.</span></div>
<div style="margin-top:6px">T. 9–16 bei ♩ 76 festigen</div>
<div class="sub" style="margin-top:5px">Danach T. 17–24 langsam lesen.</div>
</div>
<div class="row" style="margin-top:19px"><span style="font-size:19px;font-weight:500">Deine Zwischenziele</span><button>Anpassen</button></div>
<div style="margin-top:13px">
<div class="step now">
<div class="row"><span style="font-weight:500">Bis 21. Dezember</span><span style="color:var(--ac);font-size:15px">Jetzt</span></div>
<div class="sub">Alle fünf Abschnitte kennenlernen</div>
</div>
<div class="step">
<div style="font-weight:500">Bis 4. Jänner</div>
<div class="sub">Abschnitte sicher verbinden</div>
</div>
<div class="step">
<div style="font-weight:500">Bis 17. Jänner</div>
<div class="sub">Das ganze Stück durchspielen</div>
</div>
<div class="step">
<div style="font-weight:500">24. Jänner · Vorspiel</div>
<div class="sub">Leicht einspielen, dann auftreten</div>
</div>
</div>
<div class="sub" style="margin-top:23px">Vorschlag, keine Erfolgsgarantie. Du kannst den Plan jederzeit ändern.</div>
<button class="go">Heutige Übung starten</button>
</main>
</div>
```

### 6-b Fortschritt – Was noch zu tun ist: Die Bereitschaft jedes einzelnen Abschnitts und ein konkretes tägliches Zeitbudget treten an die Stelle einer abstrakten Stufenwertung und mehrerer dekorativer Erfolgsanzeigen (a, b, c, d, e, f).

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
<style>
.n6b{padding:50px 22px 0;font-size:16px;line-height:1.4}
.n6b *{box-sizing:border-box}
.n6b button{font:inherit;min-width:44px;min-height:44px;background:none;padding:0;border:0;color:var(--ac)}
.n6b .row{display:flex;align-items:center;justify-content:space-between;gap:8px}
.n6b .sub{color:var(--mute);font-size:15px}
.n6b h1{font:500 27px/1.25 var(--font-head);letter-spacing:-.7px;margin:15px 0 5px}
.n6b .part{display:grid;grid-template-columns:76px 1fr 65px;width:100%;align-items:center;text-align:left;min-height:49px;border-bottom:var(--stroke) solid var(--hair);color:var(--fg)}
.n6b .part span:last-child{text-align:right;color:var(--mute);font-size:15px}
.n6b .go{background:var(--ac);color:var(--on-ac);border-radius:var(--radius);height:54px;padding:0 20px;font-size:17px;font-weight:500}
</style>
<main class="n6b">
<div class="row"><button>‹ Pult</button><span style="font-weight:500">Fahrplan</span><button>Termin</button></div>
<h1>Vorspiel Musikschule</h1>
<div class="row"><span class="sub">24. Jänner</span><span style="color:var(--ac)">Noch 41 Tage</span></div>
<div style="margin-top:28px;font-size:19px;font-weight:500">Sonatine op. 36 Nr. 1</div>
<div class="sub" style="margin-top:4px">Deine Einschätzung · Ziel ♩ 120</div>
<svg viewBox="0 0 346 34" width="100%" style="display:block;margin-top:13px">
<defs><pattern id="h6b" width="6" height="6" patternUnits="userSpaceOnUse" patternTransform="rotate(35)"><path d="M0 0V6" stroke="var(--warn)" stroke-width="var(--stroke)"/></pattern></defs>
<rect x="1" y="5" width="68" height="17" rx="8" fill="var(--ac)"/><rect x="74" y="5" width="68" height="17" rx="8" fill="url(#h6b)" stroke="var(--warn)" stroke-width="var(--stroke)"/>
<g fill="var(--card)" stroke="var(--line)" stroke-width="var(--stroke)"><rect x="147" y="5" width="68" height="17" rx="8"/><rect x="220" y="5" width="68" height="17" rx="8"/><rect x="293" y="5" width="52" height="17" rx="8"/></g>
</svg>
<button class="part"><span>1–8</span><span style="color:var(--ac)">Sauber</span><span>Details</span></button>
<button class="part"><span>9–16</span><span style="color:var(--warn)">Wackelig</span><span>♩ 76</span></button>
<button class="part"><span>17–24</span><span class="sub">Noch offen</span><span>Öffnen</span></button>
<button class="part"><span>25–32</span><span class="sub">Noch offen</span><span>Öffnen</span></button>
<button class="part"><span>33–38</span><span class="sub">Noch offen</span><span>Öffnen</span></button>
<div class="row" style="margin-top:22px"><span style="font-size:19px;font-weight:500">Zeit für heute</span><button>Ändern</button></div>
<div class="row" style="align-items:flex-start;margin-top:6px">
<div><span style="font-size:60px;font-weight:300;letter-spacing:-3px;line-height:1">12</span><div class="sub">Minuten</div></div>
<div style="width:222px">
<div class="row"><span class="sub">Einspielen</span><span>3 Min.</span></div>
<div class="row" style="margin-top:9px"><span>T. 9–16 festigen</span><span>6 Min.</span></div>
<div class="row" style="margin-top:9px"><span class="sub">T. 17–24 lesen</span><span>3 Min.</span></div>
</div>
</div>
<div class="sub" style="margin-top:23px">Vorgeschlagene Aufteilung für heute.</div>
<div class="row" style="position:absolute;bottom:32px;left:22px;right:22px"><button>Wochenplan</button><button class="go">Übung starten</button></div>
</main>
</div>
```

### 7-a Profil – Einstellungen statt Mitgliedschaft: Direkt lesbare persönliche Einstellungen und eine sachliche Leistungsübersicht ersetzen Avatar, Kontodaten und auffälligen Premium-Balken (a, b, d, e, f).

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
<style>
.n7a{padding:51px 22px 0;font-size:16px;line-height:1.4}
.n7a *{box-sizing:border-box}
.n7a button{font:inherit;background:none;color:var(--ac);border:0;padding:0;min-height:44px;min-width:44px}
.n7a h1{font:500 34px/1.2 var(--font-head);letter-spacing:-1px;margin:0}
.n7a .row{display:flex;align-items:center;justify-content:space-between;gap:10px}
.n7a .sub{font-size:15px;color:var(--mute)}
.n7a .setting{display:flex;justify-content:space-between;gap:15px;align-items:center;width:100%;min-height:57px;text-align:left;border-bottom:var(--stroke) solid var(--hair)}
.n7a .setting span:first-child{color:var(--fg)}
.n7a .setting span:last-child{text-align:right;min-width:0}
.n7a h2{font:500 20px var(--font-head);margin:0}
.n7a nav{position:absolute;bottom:26px;left:12px;right:12px;display:flex;justify-content:space-between;border-top:var(--stroke) solid var(--hair);padding-top:10px}
.n7a nav button{color:var(--mute);font-size:15px;min-width:52px}
.n7a nav svg{display:block;width:23px;height:23px;margin:0 auto 4px;fill:none;stroke:currentColor;stroke-width:var(--stroke);stroke-linecap:round;stroke-linejoin:round}
.n7a nav [aria-current]{color:var(--ac);font-weight:600}
</style>
<main class="n7a">
<h1>Profil</h1>
<div class="sub" style="margin-top:7px">Deine Einstellungen · Kein Konto nötig</div>
<div style="margin-top:26px">
<button class="setting"><span>Instrument</span><span>Klavier ›</span></button>
<button class="setting"><span>Erinnerung</span><span>Täglich, 18:00 ›</span></button>
<button class="setting"><span>Sprache</span><span>Wie das iPhone ›</span></button>
</div>
<div class="sub" style="margin-top:12px;line-height:1.6">DE · EN · FR · ES · IT · PT · NL · PL</div>
<div class="row" style="margin-top:31px"><h2>NotaVolta Plus</h2><span style="color:var(--ac);font-size:15px">Aktiv</span></div>
<div style="margin-top:13px;font-size:16px">Unbegrenzt Stücke, Fahrplan und Aufnahmevergleich.</div>
<div class="sub" style="margin-top:10px">Ohne Plus: ein Stück, Metronom, Stimmgerät und Tagebuch.</div>
<div class="row" style="margin-top:8px"><button>Abo verwalten</button><button>Käufe wiederherstellen</button></div>
<div style="border-top:var(--stroke) solid var(--hair);margin-top:18px;padding-top:20px">
<h2>Datenschutz</h2>
<div class="sub" style="margin-top:11px;line-height:1.55">Notenfotos, Aufnahmen und Tagebuch bleiben auf deinem iPhone.</div>
<button style="margin-top:3px">Datenschutzerklärung ›</button>
</div>
<nav aria-label="Hauptnavigation">
<button><svg viewBox="0 0 24 24"><path d="M4 4H20L22 14H2ZM12 14V21M7 21H17"/></svg>Pult</button>
<button><svg viewBox="0 0 24 24"><path d="M5 3H16L20 7V20H5ZM16 3V8H20M8 12H17M8 16H15"/></svg>Stücke</button>
<button><svg viewBox="0 0 24 24"><path d="M3 7H7L9 4H15L17 7H21V20H3Z"/><circle cx="12" cy="13" r="4"/></svg>Foto</button>
<button><svg viewBox="0 0 24 24"><path d="M4 4H20V21H4ZM8 2V6M16 2V6M7 10H17M7 14H15"/></svg>Tagebuch</button>
<button aria-current="page"><svg viewBox="0 0 24 24"><circle cx="12" cy="7" r="4"/><path d="M4 21C4 12 20 12 20 21"/></svg>Profil</button>
</nav>
</main>
</div>
```

### 7-b Profil – Sprache direkt auswählen: Eine ausgeklappte Sprachauswahl steht zwischen den Übepräferenzen und einem zurückhaltenden kostenlosen Leistungsstatus, statt die Seite um eine Mitgliedsidentität aufzubauen (a, b, d, e, f).

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
<style>
.n7b{padding:50px 22px 0;font-size:16px;line-height:1.4}
.n7b *{box-sizing:border-box}
.n7b button{font:inherit;min-width:44px;min-height:44px;color:var(--ac);background:none;border:0;padding:0}
.n7b h1{font:500 32px/1.2 var(--font-head);letter-spacing:-1px;margin:0}
.n7b .row{display:flex;align-items:center;justify-content:space-between;gap:10px}
.n7b .sub{color:var(--mute);font-size:15px}
.n7b .pref{display:flex;align-items:center;justify-content:space-between;text-align:left;width:100%;min-height:50px;border-bottom:var(--stroke) solid var(--hair)}
.n7b .pref span:first-child{color:var(--fg)}
.n7b .langs{display:grid;grid-template-columns:1fr 1fr;column-gap:20px;margin-top:5px}
.n7b .langs button{text-align:left;color:var(--fg);padding-left:12px}
.n7b nav{position:absolute;bottom:26px;left:12px;right:12px;display:flex;justify-content:space-between;border-top:var(--stroke) solid var(--hair);padding-top:10px}
.n7b nav button{color:var(--mute);font-size:15px;min-width:52px}
.n7b nav svg{display:block;width:23px;height:23px;margin:0 auto 4px;fill:none;stroke:currentColor;stroke-width:var(--stroke);stroke-linecap:round;stroke-linejoin:round}
.n7b nav [aria-current]{color:var(--ac);font-weight:600}
</style>
<main class="n7b">
<div class="row"><h1>Profil</h1><span class="sub">Ohne Konto</span></div>
<div style="margin-top:19px">
<button class="pref"><span>Instrument</span><span>Klavier ›</span></button>
<button class="pref"><span>Erinnerung</span><span>18:00 ›</span></button>
</div>
<div class="row" style="margin-top:13px"><span style="font-size:19px;font-weight:500">Sprache</span><button>Schließen</button></div>
<button style="display:flex;align-items:center;justify-content:space-between;text-align:left;width:100%;height:48px;background:var(--ac2);padding:0 13px;border-radius:var(--radius)" aria-pressed="true"><span>Wie das iPhone</span><span>✓</span></button>
<div class="langs">
<button lang="de">Deutsch</button><button lang="en">English</button>
<button lang="fr">Français</button><button lang="es">Español</button>
<button lang="it">Italiano</button><button lang="pt">Português</button>
<button lang="nl">Nederlands</button><button lang="pl">Polski</button>
</div>
<div style="border-top:var(--stroke) solid var(--hair);margin-top:14px;padding-top:15px">
<div class="row"><span style="font-size:19px;font-weight:500">NotaVolta Plus</span><span class="sub">Nicht aktiv</span></div>
<div style="margin-top:8px;font-size:15px">Kostenlos: 1 Stück, Metronom, Stimmgerät und Tagebuch.</div>
<div class="sub" style="margin-top:7px">Plus: unbegrenzt Stücke, Fahrplan und Aufnahmevergleich.</div>
<div class="row" style="margin-top:3px"><button>Preise ansehen</button><button>Wiederherstellen</button></div>
</div>
<button class="pref"><span>Datenschutz</span><span>Auf diesem iPhone ›</span></button>
<nav aria-label="Hauptnavigation">
<button><svg viewBox="0 0 24 24"><path d="M4 4H20L22 14H2ZM12 14V21M7 21H17"/></svg>Pult</button>
<button><svg viewBox="0 0 24 24"><path d="M5 3H16L20 7V20H5ZM16 3V8H20M8 12H17M8 16H15"/></svg>Stücke</button>
<button><svg viewBox="0 0 24 24"><path d="M3 7H7L9 4H15L17 7H21V20H3Z"/><circle cx="12" cy="13" r="4"/></svg>Foto</button>
<button><svg viewBox="0 0 24 24"><path d="M4 4H20V21H4ZM8 2V6M16 2V6M7 10H17M7 14H15"/></svg>Tagebuch</button>
<button aria-current="page"><svg viewBox="0 0 24 24"><circle cx="12" cy="7" r="4"/><path d="M4 21C4 12 20 12 20 21"/></svg>Profil</button>
</nav>
</main>
</div>
```

---

## 3. Empfehlung je Bildschirm nach A–F

### 3.1 Bewertungsverfahren

**Alle Bewertungen sind meine fachlichen Einschätzungen**, keine Ergebnisse von Nutzertests, keine gemessenen Konversionsraten und keine Prognosen zum App-Store-Erfolg.

| Kriterium | Gewicht | Bewertungsfrage |
|---|---:|---|
| A – Hauptaufgabe schnell | 25 % | Erkennt und erreicht der Nutzer die nächste sinnvolle Handlung unmittelbar? |
| B – Lesbar | 20 % | Funktioniert die Darstellung auch auf einem Notenständer und bei flüchtigem Blick? |
| C – Ehrlich | 15 % | Unterscheidet die Oberfläche Beobachtung, Selbsteinschätzung und Vorschlag? |
| D – Vertrauter Ablauf | 10 % | Ist die Bedienung ohne eigene Einführung verständlich? |
| E – Eigenständig, leicht, modern | 20 % | Hat die Seite eine erkennbare eigene Identität ohne visuelles Gewicht? |
| F – Baubar und internationalisierbar | 10 % | Lässt sich der Aufbau mit dynamischen Textgrößen und acht Sprachen vernünftig umsetzen? |

Skala: **1 = schwach, 3 = ordentlich, 5 = sehr gut.**

Gewichtetes Gesamtergebnis:

`A × 5 + B × 4 + C × 3 + D × 2 + E × 4 + F × 2`

Maximal 100 Punkte. Die rechnerische Genauigkeit ist kein Beleg für eine entsprechende Genauigkeit des Urteils.

### 3.2 Vergleich aller 14 Varianten

| Bildschirm | Variante | A | B | C | D | E | F | Gesamt |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 1 Pult | **a – Der nächste Einsatz** | 5 | 5 | 5 | 5 | 5 | 4 | **98** |
| | b – Tempo zuerst | 4 | 5 | 5 | 4 | 5 | 4 | 91 |
| 2 Auswertung | **a – Das eigene Blatt** | 5 | 4 | 4 | 4 | 5 | 3 | **87** |
| | b – Erst prüfen | 4 | 4 | 5 | 5 | 4 | 4 | 85 |
| 3 Üben | **a – Instrument im Mittelpunkt** | 5 | 5 | 5 | 5 | 5 | 4 | **98** |
| | b – Noten zuerst | 4 | 5 | 5 | 4 | 5 | 4 | 91 |
| 4 Stücke | **a – Eigene Sammlung** | 5 | 5 | 5 | 5 | 4 | 5 | **96** |
| | b – Nach Instrument | 4 | 4 | 5 | 4 | 5 | 4 | 87 |
| 5 Tagebuch | **a – Übezeit und Verlauf** | 5 | 5 | 5 | 5 | 4 | 4 | **94** |
| | b – Musikalischer Rückblick | 4 | 5 | 5 | 4 | 5 | 4 | 91 |
| 6 Fahrplan | **a – Der Fahrplan** | 5 | 5 | 5 | 5 | 5 | 4 | **98** |
| | b – Was noch zu tun ist | 4 | 4 | 5 | 4 | 5 | 4 | 87 |
| 7 Profil | **a – Einstellungen** | 5 | 5 | 5 | 5 | 4 | 4 | **94** |
| | b – Sprache direkt auswählen | 4 | 4 | 5 | 4 | 4 | 3 | 81 |

### 3.3 Begründung und verbindliche Empfehlung

#### 1. Pult → 1-a

| Kriterium | Begründung |
|---|---|
| **A** | „Takte 9–16“ und „Abschnitt üben“ beantworten unmittelbar die entscheidende Frage: Was mache ich jetzt? |
| **B** | Abschnitt, Tempo, Fortschritt und Werkzeuge haben eine eindeutige Rangfolge. |
| **C** | „Noch wackelig“ und „1 von 2 sauber“ versprechen keinen automatisch festgestellten Lernerfolg. |
| **D** | Ein vertrauter Fortsetzen-Ablauf, ohne einen künstlichen Kurs nachzubauen. |
| **E** | Takt-Streifen und Tempo-Treppe gehören inhaltlich zusammen und geben NotaVolta eine eigene visuelle Sprache. |
| **F** | Die vertikale Anordnung lässt sich gut mitwachsen lassen; die Diagrammbeschriftung braucht eine alternative Ansicht für große Schrift. |

**Was ich von 1-b übernehme:** die Lehrer-Notiz unmittelbar vor dem Üben, sofern eine existiert.

**Was ich nicht übernehme:** die riesige 76 auf der Startseite. Sie ist visuell attraktiv, aber als primärer Startseiteninhalt falsch gewichtet. Die Tempozahl gehört vor allem auf den Übebildschirm.

#### 2. Notenblatt-Auswertung → 2-a

| Kriterium | Begründung |
|---|---|
| **A** | Der Nutzer sieht sofort, was aus seinem Foto geworden ist. Die Weiterverwendung benötigt eine einzige Hauptentscheidung. |
| **B** | Größere Fotovorschau als bei 2-b; trotzdem ist eine vergrößerbare Ansicht unverzichtbar. |
| **C** | Die schwierige Stelle wird als Vermutung gekennzeichnet. Korrekturen dürfen nicht versteckt sein. |
| **D** | Foto prüfen und Vorschlag übernehmen ist ein vertrautes Muster. Die Rahmenbearbeitung selbst muss selbsterklärend werden. |
| **E** | Das ist der eigenständigste Bildschirm der gesamten App und der beste visuelle Beweis ihres Nutzens. |
| **F** | Fotoauswertung und räumlich korrekte Rahmen sind technisch anspruchsvoll. Deshalb kein höherer Wert. |

**Meine klare Gegenposition zum Soll-Konzept:** Eine hübsche Auswertung mit fünf korrekt aussehenden Rahmen ist noch kein Nachweis, dass die Kernfunktion funktioniert.

Ein musikalischer Abschnitt kann in der Mitte eines Systems beginnen, über mehrere Systeme laufen und auf der nächsten Seite enden. Eine einzelne rechteckige Markierung je Abschnitt reicht dafür nicht.

Notwendig sind:

- mehrere zusammengehörige Rahmen pro Abschnitt;
- zuverlässige Zuordnung zu Seite und Taktnummer;
- Korrektur einzelner Abschnittsgrenzen;
- manuelle Eingabe, wenn Tempo oder Taktzahl nicht erkennbar sind;
- kein erfundenes Tempo bei fehlender Metronomangabe.

**2-b sollte als Korrekturansicht unter „Ändern“ erhalten bleiben.** Damit bekommt der Nutzer die stärkere visuelle Variante und trotzdem einen nachvollziehbaren Weg zur Berichtigung.

#### 3. Üben → 3-a

| Kriterium | Begründung |
|---|---|
| **A** | Tempo verändern, Metronom starten und bewerten sind unmittelbar zugänglich. |
| **B** | Die große Tempozahl und die 66 px hohen Rückmeldeflächen sind für die Nutzung am Instrument geeigneter als filigrane Steuerelemente. |
| **C** | Eigene Rückmeldung statt vorgetäuschter akustischer Qualitätsprüfung. |
| **D** | Minus, Plus, Start und zwei Antwortmöglichkeiten benötigen wenig Erklärung. |
| **E** | Das Produkt wirkt wie ein Werkzeug zum tatsächlichen Musizieren, nicht wie ein Lernspiel. |
| **F** | Die Hauptflächen sind einfach umzusetzen. Fotovergrößerung und unterschiedliche Instrumente verlangen zusätzliche Layoutzustände. |

**Der Übebildschirm ist wichtiger als die Startseite.** Hier entscheidet sich, ob jemand NotaVolta tatsächlich mehrfach pro Woche benutzt.

Ich würde 3-a mit den folgenden Zuständen umsetzen:

| Zustand | Sichtbare Hauptaktion |
|---|---|
| Bereit | Start · 4 Schläge einzählen |
| Einzählen | Große verbleibende Zahl, Abbrechen |
| Spielen | Metronom stoppen, Tempo ablesen |
| Durchgang beendet | Nochmal / Sauber |
| Zweimal sauber | Neue Tempostufe anzeigen und nächsten Start anbieten |
| Zieltempo erreicht | Tempo halten oder Abschnitt wechseln |

Den Countdown von **3-b** würde ich als temporären Zustand von 3-a übernehmen. Die Rückmeldeknöpfe sind erst nach dem Durchgang aktiv.

**Wichtiger Einwand zur Tempo-Treppe:** Zwei saubere Durchgänge sind eine brauchbare Produktregel, aber keine wissenschaftlich belegte universelle Lernmethode. Der Nutzer muss das Tempo jederzeit halten oder reduzieren können. Eine zwangsweise Erhöhung wäre insbesondere für langsames Präzisionsüben schlecht.

#### 4. Stücke → 4-a

| Kriterium | Begründung |
|---|---|
| **A** | Kürzester Weg zum zuletzt geübten Stück und zum relevanten Abschnitt. |
| **B** | Titel, Komponist, Instrument und Übestand sind ohne Öffnen sichtbar. |
| **C** | Die Liste besteht ausschließlich aus eigenen Stücken; keine angedeutete externe Bibliothek. |
| **D** | Suche, Sortierung und Liste sind vertraute iPhone-Muster. |
| **E** | Der Takt-Streifen gibt der ansonsten bewusst konventionellen Liste einen eigenen Charakter. |
| **F** | Textzeilen können wachsen. Eine Liste skaliert besser als eine Anordnung mit festen Vorschaumaßen. |

**4-b ist keine schlechte Gestaltung, aber die falsche Grundeinstellung.** Nach Instrument zu gruppieren, hilft besonders denjenigen, die mehrere Instrumente spielen. Wie groß diese Nutzergruppe ist, weiß ich nicht.

Deshalb:

- Standard: zuletzt geübt.
- Weitere Sortierungen: Titel, Komponist, Instrument.
- Optional: Fotovorschau aus 4-b.
- Bei wenigen Stücken: Suche zunächst kompakt zugänglich, nicht zwingend dauerhaft als große Fläche.

Die kostenlose Begrenzung auf ein Stück darf nicht dazu führen, dass die App wie eine leere Verkaufsfläche aussieht. Der Mehrwert von Plus gehört an den konkreten Versuch, ein weiteres Stück hinzuzufügen.

#### 5. Tagebuch → 5-a

| Kriterium | Begründung |
|---|---|
| **A** | Nutzer sehen die letzte Übung und die vergangenen Tage auf einen Blick. |
| **B** | Die Übungsdauer hat eine verständliche Einheit, die Einträge zeigen den musikalischen Kontext. |
| **C** | Minuten sind tatsächlich erfassbare Daten. Keine künstlich präzise Qualitätskennzahl. |
| **D** | Zeitraum, Zeitdiagramm und chronologischer Verlauf sind vertraut. |
| **E** | Der Verlauf ist sachlich und leicht, wenn auch weniger unverwechselbar als der stückbezogene Rückblick aus 5-b. |
| **F** | Das Diagramm bleibt überschaubar. Die einzelnen Protokolleinträge müssen mehrzeilig werden dürfen. |

**5-b ist für mich keine verworfene Variante, sondern die Detailansicht von 5-a.**

Die logische Hierarchie lautet:

`Tagebuch → Übesitzung → Durchgänge → Aufnahmevergleich`

Damit liegt auch der kostenpflichtige Aufnahmevergleich an einer sinnvollen Stelle: bei einer vorhandenen Aufnahme, nicht als dauerhafte Werbung oberhalb des Tagebuchs.

**Widerspruch zum alten Leitbild:** Serien und Sterne würde ich nicht als zentrale Rückkehrmechanik einbauen. Bei einer Musikschul-App sind spielfreie Tage kein zuverlässiger Hinweis auf mangelnde Motivation. Eine sachliche Erinnerung und eine konkrete nächste Übung sind hier aus meiner Sicht glaubwürdiger.

#### 6. Fortschritt bis zum Auftritt → 6-a

| Kriterium | Begründung |
|---|---|
| **A** | Termin, verbleibende Zeit und heutiger Arbeitsauftrag werden sofort verständlich. |
| **B** | Die zeitliche Abfolge lässt sich schneller erfassen als eine zusätzliche Tabelle aller Abschnitte. |
| **C** | Zwischenziele sind Vorschläge, keine garantierte Auftrittsbereitschaft. |
| **D** | Ein datierter Plan entspricht der vertrauten Organisation einer Vorbereitung. |
| **E** | Der Fahrplan ist ein eigenständiges Nutzenversprechen statt einer generischen Fortschrittsstatistik. |
| **F** | Die vertikale Zeitleiste ist für längere Texte geeignet. Terminverschiebungen und Neuberechnungen brauchen saubere Produktlogik. |

**6-a ist der aussichtsreichste Kandidat für die Kommunikation von Plus.** Das ist meine Einschätzung, keine gemessene Zahlungsbereitschaft.

Der Unterschied ist wesentlich:

| Schwache Aussage | Bessere Aussage |
|---|---|
| 35 % geschafft | Noch 41 Tage bis zum Vorspiel |
| 23 Sterne | T. 9–16 bei ♩ 76 festigen |
| Nächste Stufe freischalten | Bis 4. Jänner die Abschnitte verbinden |
| Du bist im Plan | Vorschlag für heute: 12 Minuten |

Die 12 Minuten dürfen allerdings **nicht als angeblich berechnete notwendige Mindestzeit** erscheinen, solange es dafür kein nachvollziehbares Modell gibt. Dafür fehlen unter anderem verfügbarer Übeumfang, individuelle Lerngeschwindigkeit und tatsächlicher Schwierigkeitsgrad.

Ich würde den Nutzer bei der Fahrplanerstellung ausdrücklich fragen:

1. Wann ist der Auftritt?
2. An welchen Tagen kannst du üben?
3. Wie viel Zeit möchtest du ungefähr einplanen?

Erst daraus entsteht ein ehrlicher, anpassbarer Vorschlag.

#### 7. Profil → 7-a

| Kriterium | Begründung |
|---|---|
| **A** | Die aktuellen Einstellungen sind direkt erkennbar und mit einem Tipp erreichbar. |
| **B** | Ruhige Zeilen und klare Abschnittsüberschriften statt einer langen verdichteten Auswahl. |
| **C** | Kein erfundener Mitgliedsstatus, kein notwendiges Konto und eine verständliche Trennung von kostenlos und Plus. |
| **D** | Die Seite orientiert sich am vertrauten Einstellungsprinzip des iPhones. |
| **E** | Bewusste Zurückhaltung; die Seite versucht nicht, durch Dekoration Markenwirkung zu erzwingen. |
| **F** | Gut als native Einstellungsliste umsetzbar. Ausführliche Sprachwahl und Aboverwaltung benötigen eigene Ansichten. |

**7-b wird die Sprachauswahl, nicht das Standardprofil.** Dort sollten die Sprachen jeweils in ihrer eigenen Sprache ausgeschrieben sein. Die Kürzel in 7-a sind zur Demonstration des verlangten Umfangs sichtbar; in der endgültigen App würde ich sie aus der Hauptansicht entfernen.

Für Plus würde ich drei sachlich unterschiedliche Zustände vorsehen:

| Zustand | Profilanzeige | Handlung |
|---|---|---|
| Kostenlos | Kostenloser Umfang und zusätzliche Plus-Funktionen | Preise ansehen |
| Probezeit | Tatsächliche Probezeit und nächster Abrechnungszeitpunkt | Abo verwalten |
| Bezahlt | Tatsächlicher Plus-Status und gegebenenfalls Verlängerungsdatum | Abo verwalten |

**Aus dem Gedächtnis zu Apple, nicht aktuell nachgeschlagen:** Bei automatisch verlängerbaren Abonnements müssen die angebotenen Leistungen und die tatsächlich anfallenden Kosten verständlich kommuniziert werden. Mechanismen zur Wiederherstellung wiederherstellbarer Käufe und die einschlägigen Datenschutz- und Nutzungsbedingungen sind ebenfalls zu berücksichtigen. Die konkrete geltende Richtlinienfassung ist vor Einreichung zu prüfen.

Die genannten **4,99 € monatlich, 29,99 € jährlich und sieben Tage Probezeit bleiben Annahmen**. Ich würde sie nicht fest in das Profil einbauen. Maßgeblich sind das konfigurierte, tatsächlich verfügbare Angebot, die lokalisierte Store-Preisangabe und die individuelle Berechtigung für eine Probezeit.

### 3.4 Endgültige Auswahl

| Bildschirm | Hauptentwurf | Aus der anderen Variante übernehmen |
|---|---|---|
| **1 Pult** | **1-a** | Lehrer-Notiz aus 1-b |
| **2 Auswertung** | **2-a** | Korrekturansicht aus 2-b |
| **3 Üben** | **3-a** | Countdown und vergrößerter Fotozustand aus 3-b |
| **4 Stücke** | **4-a** | Optionale Instrumentengruppierung aus 4-b |
| **5 Tagebuch** | **5-a** | Sitzungsdetail und Aufnahmevergleich aus 5-b |
| **6 Fahrplan** | **6-a** | Zeitaufteilung aus 6-b |
| **7 Profil** | **7-a** | Vollständige Sprachauswahl aus 7-b |

Dass siebenmal die a-Variante gewinnt, ist kein Zufall: Ich habe die a-Entwürfe konsequent auf die häufigste Hauptaufgabe ausgelegt und die b-Entwürfe auf jeweils einen stärkeren alternativen Schwerpunkt. Mehrere dieser Alternativen sind als zweite Ebene sinnvoller als als Standardansicht.

**Vor der Designfreigabe sind vier Prüfungen zwingend:**

1. **Echtes Notenmaterial:** Mehrseitige Fotos, schiefe Aufnahmen, Klavier-Doppelsysteme, Einzelstimmen, Wiederholungen und systemübergreifende Abschnitte. Ohne funktionierende Rahmenzuordnung ist der wichtigste Differenzierungsfaktor nur eine schöne Illustration.
2. **Nutzung am Instrument:** Tempo und Rückmeldungen aus tatsächlicher Spielentfernung prüfen. Die 390 × 844 px großen Standbilder ersetzen diesen Test nicht.
3. **Barrierefreiheit und Übersetzungen:** Die statischen Mock-ups müssen in der App durch mitwachsende, scrollbare Layouts ersetzt werden. Keine abgeschnittenen Texte bei großer Schrift. Tippflächen in der nativen Umsetzung mindestens 44 × 44 pt vorsehen. Farbe darf nie das einzige Statusmerkmal sein.
4. **Datenschutz und Produktwahrheit:** Die lokale Fotoauswertung technisch nachweisen oder die Datenschutzaussagen ändern. Die App-Store-Datenangaben müssen zur tatsächlichen Implementierung passen.

**Zur Eigenständigkeit gegenüber Simply Piano:** Die geforderten mindestens drei Aufbau-Unterschiede sind nach meiner gestalterischen Prüfung bei allen 14 Varianten vorhanden. Das ist jedoch ein internes Designkriterium und keine mir bekannte offizielle Apple-Freigaberegel. Insbesondere folgt daraus keine garantierte Zulassung nach Richtlinie 4.3.

Mein abschließendes Urteil: **NotaVolta sollte nicht wie eine leichtere Ausgabe von Simply Piano aussehen. Es sollte aussehen wie das beste Werkzeug für jemanden, der bereits mit seinen eigenen Noten vor seinem Instrument sitzt.** Genau dafür sind das eigene markierte Notenfoto, der Takt-Streifen und die Tempo-Treppe die richtigen drei visuellen Erkennungsmerkmale.
