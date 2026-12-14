# Gegenlesen: frage-prio-design-fuehrerschein-entwurf-2

Stand: 2026-12-14 22:10 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-fuehrerschein-entwurf-2-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-fuehrerschein-entwurf/m-1.jpg docs/qualitaet/gegenlesen/eingabe/design-fuehrerschein-entwurf/m-2.jpg docs/qualitaet/gegenlesen/eingabe/design-fuehrerschein-entwurf/m-3.jpg docs/qualitaet/gegenlesen/eingabe/design-fuehrerschein-entwurf/m-4.jpg docs/qualitaet/gegenlesen/eingabe/design-fuehrerschein-entwurf/m-5.jpg docs/qualitaet/gegenlesen/eingabe/design-fuehrerschein-entwurf/m-6.jpg · geschätzte Kosten: 0.96 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Drei eigenständige Grundstile

Ich würde Etavo **nicht wie eine Fahrschul-App gestalten, sondern wie eine sehr gute persönliche Lern-App, die ihre eigene grafische Sprache aus dem Straßenverkehr entwickelt.** Der Unterschied ist wichtig: Die Straße liefert die Gestaltungsideen, nicht die Dekoration.

**Kennzeichnung:**  
**[Sicher]** = aus dem Auftrag, den sechs Vergleichsbildern oder rechnerisch ableitbar.  
**[Gedächtnis]** = Fachwissen ohne aktuelle externe Überprüfung.  
**[Entwurf]** = meine gestalterische Entscheidung.  
**[Schätzung]** = erwartete Wirkung, keine gemessenen Nutzerdaten.

### Stil A – Spurversatz · Favorit

**Inspiration:** Die präzisen, unterbrochenen Linien moderner Fahrbahnmarkierungen treffen auf die Leichtigkeit einer hochwertigen Gesundheits-App.

**Schriftpaar:** DM Sans für Bedienung und Lesetext, Plus Jakarta Sans für Überschriften und große Zahlen.

```css
--bg: #FFFFFF;
--fg: #202333;
--mute: #616779;
--ac: #5945C6;
--ac2: #FFD23F;
--card: #F3F4FA;
--line: #DFE2EC;
--radius: 18px;
--font: 'DM Sans', sans-serif;
--font-head: 'Plus Jakarta Sans', sans-serif;
--ok: #14765B;
--warn: #956000;
--bad: #BF354A;
```

| Element | Gestaltungsentscheidung |
|---|---|
| Grundwirkung | Weiß, präzise, persönlich, unangestrengt |
| Hauptakzent | Kühles Irisviolett für Aktionen und Auswahl |
| Markenakzent | Signalgelb ausschließlich für einzelne Markierungen |
| Typografie | Große Zahlen mit Gewicht 300, Überschriften 450–550 |
| Eigenes Markenzeichen 1 | **Etappenspur:** eine individuell geschwungene Strecke mit zwei charakteristischen Unterbrechungen |
| Eigenes Markenzeichen 2 | **Doppelmarkierung:** zwei kurze, schräg versetzte gelbe Linien als wiederkehrende Kennzeichnung der Tagesetappe |
| Eigenes Markenzeichen 3 | **Spannenlinie:** offene Intervall-Darstellung statt Fortschrittsring oder Ampel |
| Flächen | Überwiegend offen; hinterlegte Flächen nur für inhaltlich zusammengehörige Elemente |

### Stil B – Luftlinie

**Inspiration:** Die ruhige horizontale Ordnung eines modernen Verkehrsnetzes, verbunden mit der Klarheit einer reduzierten Kalender-App.

**Schriftpaar:** Noto Sans für Bedienung und Lesetext, Urbanist für Überschriften und Zahlen.

```css
--bg: #F7F9FC;
--fg: #192D37;
--mute: #586D77;
--ac: #00756E;
--ac2: #A8E6DC;
--card: #FFFFFF;
--line: #DCE6EA;
--radius: 24px;
--font: 'Noto Sans', sans-serif;
--font-head: 'Urbanist', sans-serif;
--ok: #167653;
--warn: #916000;
--bad: #BC3952;
```

| Element | Gestaltungsentscheidung |
|---|---|
| Grundwirkung | Frisch, ruhig, freundlich, etwas sportlicher |
| Komposition | Breite horizontale Abschnitte, viel Abstand zwischen den Aufgaben |
| Typografie | Runde, leichte Ziffern; ausgesprochen ruhiger Lesetext |
| Markenzeichen | Offene Haltestellenpunkte, horizontale Etappenachse |
| Diagramme | Dünne parallele Linien mit beschrifteten Endpunkten |
| Schwäche | Etwas weniger unverwechselbar; kann Richtung Fitness-App kippen |

### Stil C – Perspektive

**Inspiration:** Die asymmetrische Komposition zeitgenössischer Architektur-Apps, übersetzt in Fluchtlinien, Straßenkreuzungen und bewusst angeschnittene Verkehrsszenen.

**Schriftpaar:** Mulish für Bedienung und Lesetext, Schibsted Grotesk für Überschriften und Zahlen.

```css
--bg: #FFFFFF;
--fg: #282331;
--mute: #706779;
--ac: #A53373;
--ac2: #EBC5DE;
--card: #F6F5FA;
--line: #E6E2EC;
--radius: 14px;
--font: 'Mulish', sans-serif;
--font-head: 'Schibsted Grotesk', sans-serif;
--ok: #18735C;
--warn: #925D00;
--bad: #BB3547;
```

| Element | Gestaltungsentscheidung |
|---|---|
| Grundwirkung | Selbstbewusst, redaktionell, ungewöhnlich für den Markt |
| Komposition | Versetzte Textachsen, große freie Flächen, punktuelle Illustrationen |
| Typografie | Etwas schmaler und sachlicher in Überschriften |
| Markenzeichen | Fluchtpunkt, angeschnittene Linien, abstrahierte Kreuzungen |
| Diagramme | Direkt beschriftete Skalen und geometrische Ausschnitte |
| Schwäche | Schwieriger konsistent umzusetzen; höhere Anforderungen an Übersetzungen |

### Entscheidung

**Favorit: A – Spurversatz.**

| Kriterium | A | B | C |
|---|---:|---:|---:|
| Leichtigkeit | 5 | 5 | 5 |
| Eigenständigkeit im Fahrschulmarkt | 5 | 4 | 5 |
| Passung zu Etavo und App-Symbol | 5 | 3 | 4 |
| Eignung für dichtes Prüfungslernen | 5 | 5 | 4 |
| Erweiterbarkeit | 5 | 5 | 4 |
| Risiko einer modischen Sackgasse | Gering | Gering | Mittel |

**[Schätzung]** Bewertungen von 1 bis 5. Keine Nutzertests.

A gewinnt insbesondere deshalb, weil die beiden Unterbrechungen des feststehenden App-Symbols eine **eigene, wiedererkennbare Gestaltungssprache innerhalb der App** ermöglichen, ohne das Logo ständig zu wiederholen.

**[Gedächtnis]** Alle sechs genannten Schriftfamilien sind Google-Fonts-Familien. Keine steht in der mitgelieferten Ausschlussliste. Die vollständige Belegung eines darüber hinausgehenden Stilregisters und die Zeichenabdeckung der acht nicht näher bezeichneten Sprachen kann ich nicht überprüfen.

---

## 2. Zwölf statische Bildschirmentwürfe

Alle Entwürfe verwenden **Stil A – Spurversatz**. Die CSS-Variablen aus Aufgabe 1 werden im umgebenden Dokument bereitgestellt. Die Schriften sind dort separat zu laden beziehungsweise lokal einzubinden.

**Drei fachliche Korrekturen vorab:**

- **[Gedächtnis] Prüfungsregel:** Bei der Ersterteilung Klasse B reichen höchstens zehn Fehlerpunkte allein nicht als Bestehenskriterium. Zwei falsch beantwortete Fragen mit jeweils fünf Fehlerpunkten führen ebenfalls zum Nichtbestehen. Das gehört in die Ergebnislogik.
- **[Sicher] Prüfungsreife:** Aus den gelieferten Lernkastenzahlen lässt sich keine belastbare Bestehenswahrscheinlichkeit von 63–78 % ableiten. Ich demonstriere die gewünschte Darstellung, kennzeichne sie aber als Beispiel. Ohne validiertes Prognosemodell würde ich sie nicht veröffentlichen.
- **[Sicher] Ergebnisdaten:** Zwei Fehler in Technik und einer in Vorfahrt sind drei falsch beantwortete Fragen, nicht drei Fehlerpunkte. Die Entwürfe unterscheiden ausdrücklich zwischen Fragen und Punkten.

Die Frage-Varianten zeigen bewusst zwei relevante Zustände: **2a vor dem Prüfen, 2b nach dem Prüfen**. Die Illustrationen sind eigenständige schematische Verkehrsszenen, keine amtlichen Prüfungsmedien.

### 1-a Tageskurve: Statt einer Funktionsliste steht eine einzige heutige Aufgabe mit eigener Etappenspur und direkt erreichbarem Start im Mittelpunkt.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="position:absolute;inset:0 0 77px;overflow:auto;padding:53px 24px 24px">
    <div style="display:flex;align-items:center;justify-content:space-between;height:44px">
      <span style="font:500 25px var(--font-head)">Heute</span>
      <span style="font-size:14px;color:var(--mute)">Prüfung am 23.01.</span>
    </div>
    <div style="margin-top:32px;display:flex;align-items:center;gap:10px;font-size:16px;font-weight:550">
      <svg width="32" height="22" viewBox="0 0 32 22" style="color:var(--ac2)">
        <path d="M3 19L12 3M16 19L25 3" fill="none" stroke="currentColor" stroke-width="5"/>
      </svg>
      Etappe 12
    </div>
    <div style="position:relative;height:193px">
      <svg viewBox="0 0 180 190" width="180" height="190" style="position:absolute;right:0;top:0;color:var(--ac)">
        <path d="M11 177C102 182 177 145 125 106S39 27 153 15" fill="none" stroke="var(--card)" stroke-width="33"/>
        <path d="M11 177C102 182 177 145 125 106S39 27 153 15" fill="none" stroke="currentColor" stroke-width="1.5" stroke-dasharray="41 9 20 9"/>
        <circle cx="11" cy="177" r="5" fill="var(--ac)"/>
        <path d="M150 3V27M150 4H169L164 11L169 18H150" stroke="currentColor" stroke-width="1.5" fill="var(--ac2)"/>
      </svg>
      <div style="position:relative;padding-top:15px">
        <div style="font:300 94px/1.1 var(--font-head);letter-spacing:-5px">18</div>
        <div style="font:450 27px var(--font-head)">Fragen</div>
        <div style="margin-top:8px;color:var(--mute);font-size:15px">davon 6 Wiederholungen</div>
      </div>
    </div>
    <button style="display:flex;align-items:center;justify-content:space-between;width:100%;min-height:56px;padding:0 21px;border:0;border-radius:var(--radius);background:var(--ac);color:var(--bg);font:550 17px var(--font)">
      Etappe starten
      <svg width="25" height="24" viewBox="0 0 25 24"><path d="M3 12H22M15 5L22 12L15 19" fill="none" stroke="currentColor" stroke-width="1.5"/></svg>
    </button>
    <div style="margin-top:37px;border-top:1px solid var(--line);padding-top:21px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <span style="font:500 20px var(--font-head)">Prüfungsreife</span>
        <span style="font-size:13px;color:var(--mute)">Beispielwert</span>
      </div>
      <div style="font:350 40px/1.4 var(--font-head);letter-spacing:-1px;margin-top:8px">63–78 %</div>
      <div style="font-size:15px;color:var(--mute)">Geschätzte Bestehenschance</div>
      <svg viewBox="0 0 342 28" width="100%" height="28" style="margin:10px 0;color:var(--ac)">
        <path d="M2 14H340" stroke="var(--line)" stroke-width="1.5"/>
        <path d="M215 14H266M215 5V23M266 5V23" stroke="currentColor" stroke-width="2"/>
      </svg>
      <div style="font-size:16px;line-height:1.55">Vorfahrt sitzt schon gut.<br>Technik braucht noch Übung.</div>
      <a style="display:flex;align-items:center;min-height:44px;color:var(--ac);font-weight:550">Wie entsteht die Spanne?</a>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;font-size:14px;line-height:52px;padding-bottom:22px;border-top:1px solid var(--line)">
    <a style="color:var(--ac);font-weight:650;border-top:1.5px solid var(--ac)">Heute</a><a>Themen</a><a>Prüfung</a><a>Schilder</a><a>Ich</a>
  </nav>
</div>
```

### 1-b Abfahrt: Eine vertikale Tagesroute verbindet die nächste Aufgabe, ihre Zusammensetzung und die Prüfung, statt gleichwertige Funktionsflächen anzubieten.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="position:absolute;inset:0 0 77px;overflow:auto;padding:55px 24px 24px">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <span style="font:450 34px var(--font-head)">Deine Route</span>
      <span style="font-size:15px;color:var(--mute)">Klasse B</span>
    </div>
    <div style="margin-top:12px;color:var(--mute);font-size:16px">Jeden Tag eine Etappe.</div>
    <div style="position:relative;margin-top:36px;padding-left:50px">
      <svg width="43" height="371" viewBox="0 0 43 371" style="position:absolute;left:0;top:0;color:var(--ac)">
        <path d="M18 29V120Q18 138 29 149T35 177Q35 195 18 208V342" fill="none" stroke="var(--line)" stroke-width="1.5"/>
        <path d="M18 29V120Q18 138 29 149T35 177" fill="none" stroke="currentColor" stroke-width="1.5" stroke-dasharray="44 9 13 9"/>
        <path d="M7 25L16 6M20 25L29 6" stroke="var(--ac2)" stroke-width="5"/>
        <circle cx="35" cy="177" r="5" fill="var(--bg)" stroke="currentColor" stroke-width="1.5"/>
        <path d="M18 362V337H36L31 344L36 351H18" fill="var(--card)" stroke="currentColor" stroke-width="1.5"/>
      </svg>
      <div style="font-size:15px;font-weight:550;color:var(--ac)">HEUTE · ETAPPE 12</div>
      <div style="font:350 43px/1.25 var(--font-head);letter-spacing:-1.5px;margin:10px 0">18 Fragen</div>
      <div style="color:var(--mute);font-size:16px">12 neue · 6 zum Wiederholen</div>
      <button style="margin-top:20px;display:flex;align-items:center;justify-content:space-between;gap:26px;min-height:54px;padding:0 23px;background:var(--ac);color:var(--bg);font:550 17px var(--font);border:0;border-radius:var(--radius)">
        Jetzt loslegen
        <svg width="22" height="22" viewBox="0 0 22 22"><path d="M2 11H20M13 4L20 11L13 18" fill="none" stroke="currentColor" stroke-width="1.5"/></svg>
      </button>
      <div style="margin-top:38px;font:500 20px var(--font-head)">Danach</div>
      <div style="font-size:16px;line-height:1.5;margin-top:8px;color:var(--mute)">Was noch nicht sitzt, kommt in einer späteren Etappe wieder.</div>
      <div style="margin-top:44px;font:500 20px var(--font-head)">23.01. · Prüfung</div>
      <a style="display:flex;align-items:center;min-height:44px;color:var(--ac);font-size:15px">Termin ändern</a>
    </div>
    <div style="margin-top:29px;padding:19px 20px;background:var(--card);border-radius:var(--radius)">
      <div style="font:500 19px var(--font-head)">Wie bereit bist du?</div>
      <div style="font-size:15px;line-height:1.5;margin-top:8px;color:var(--mute)">Für eine verlässliche Spanne fehlen noch Prüfungsergebnisse.</div>
      <a style="display:flex;align-items:center;min-height:44px;color:var(--ac);font-weight:550">Übungsprüfung starten</a>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;font-size:14px;line-height:52px;padding-bottom:22px;border-top:1px solid var(--line)">
    <a style="color:var(--ac);font-weight:650;border-top:1.5px solid var(--ac)">Heute</a><a>Themen</a><a>Prüfung</a><a>Schilder</a><a>Ich</a>
  </nav>
</div>
```

### 2-a Erst die Frage: Die Aufgabenstellung führt vor dem Bild, während rechts angeordnete Auswahlfelder und eine einzelne Prüfaktion die klassische Prüfungsstruktur neu ordnen.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="position:absolute;inset:0;overflow:auto;padding:48px 24px 35px">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <button aria-label="Schließen" style="width:44px;height:44px;margin-left:-10px;background:none;border:0;color:var(--fg)">
        <svg width="24" height="24" viewBox="0 0 24 24"><path d="M5 5L19 19M19 5L5 19" stroke="currentColor" stroke-width="1.5"/></svg>
      </button>
      <span style="font-size:15px;color:var(--mute)">Etappe 12 · Frage 7 von 18</span>
      <button aria-label="Merken" style="width:44px;height:44px;background:none;border:0;color:var(--ac)">
        <svg width="22" height="24" viewBox="0 0 22 24"><path d="M4 3H18V21L11 16L4 21Z" fill="none" stroke="currentColor" stroke-width="1.5"/></svg>
      </button>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:25px;font-size:14px;color:var(--mute)">
      <span>Gefahrenlehre</span><span>4 Fehlerpunkte</span>
    </div>
    <h1 style="font:500 27px/1.25 var(--font-head);letter-spacing:-.5px;margin:11px 0 19px">Womit müssen Sie rechnen?</h1>
    <svg role="img" aria-label="Ein Ball rollt zwischen zwei parkenden Autos auf die Straße" viewBox="0 0 342 183" width="342" height="183" style="display:block;border-radius:var(--radius);background:var(--card);color:var(--mute)">
      <path d="M0 0H342V62H0Z" fill="var(--card)"/>
      <path d="M0 15H81V68H0M94 23H130V59H94M218 15H275V65H218M286 4H342V80H286" fill="var(--line)"/>
      <path d="M14 27H62M14 40H62M230 28H264M230 40H264M295 20H332M295 35H332" stroke="var(--bg)" stroke-width="7"/>
      <path d="M126 56H202L342 163V183H0V151Z" fill="var(--mute)" opacity=".28"/>
      <path d="M0 151L126 56M202 56L342 163" stroke="var(--bg)" stroke-width="3" fill="none"/>
      <path d="M160 60L156 75M152 87L145 109M139 127L127 173" stroke="var(--bg)" stroke-width="3"/>
      <path d="M199 72L205 57H230L237 73V88H199Z" fill="var(--ac)" opacity=".75"/>
      <path d="M205 71L209 61H227L231 71Z" fill="var(--card)"/>
      <path d="M202 81H210M226 81H234" stroke="var(--bg)" stroke-width="3"/>
      <path d="M254 125L263 94H312L326 125V160H254Z" fill="var(--mute)"/>
      <path d="M264 121L270 101H307L316 121Z" fill="var(--card)"/>
      <path d="M259 136H274M306 136H321" stroke="var(--bad)" stroke-width="5"/>
      <path d="M266 160V166M315 160V166" stroke="var(--fg)" stroke-width="8"/>
      <path d="M235 103L249 100M238 110L252 107" stroke="currentColor" stroke-width="1.5"/>
      <circle cx="219" cy="111" r="13" fill="var(--ac2)" stroke="currentColor" stroke-width="1"/>
      <path d="M207 108Q218 111 224 99M215 123Q217 110 231 113" fill="none" stroke="currentColor" stroke-width="1.5"/>
    </svg>
    <div style="margin:20px 0 8px;font-size:14px;color:var(--mute)">Mehrere Antworten sind möglich.</div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:67px;gap:12px;font-size:17px;border-bottom:1px solid var(--line)">
      Ein Kind läuft hinterher
      <svg width="26" height="26" viewBox="0 0 26 26" style="color:var(--ac)"><path d="M3 3H23V23H3Z" fill="currentColor"/><path d="M7 13L11 17L19 8" stroke="var(--bg)" stroke-width="2" fill="none"/></svg>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:67px;gap:12px;font-size:17px;border-bottom:1px solid var(--line)">
      Der Ball bleibt liegen
      <svg width="26" height="26" viewBox="0 0 26 26" style="color:var(--mute)"><path d="M3 3H23V23H3Z" fill="none" stroke="currentColor" stroke-width="1.5"/></svg>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:67px;gap:12px;font-size:17px">
      Ein Erwachsener holt den Ball
      <svg width="26" height="26" viewBox="0 0 26 26" style="color:var(--ac)"><path d="M3 3H23V23H3Z" fill="currentColor"/><path d="M7 13L11 17L19 8" stroke="var(--bg)" stroke-width="2" fill="none"/></svg>
    </div>
    <button style="margin-top:36px;width:100%;min-height:56px;background:var(--ac);color:var(--bg);border:0;border-radius:var(--radius);font:550 18px var(--font)">Prüfen</button>
  </main>
</div>
```

### 2-b Direkt erklärt: Eine kompaktere Verkehrsszene und die unmittelbar an die Antworten anschließende Erklärung ersetzen die dauerhaft eingeblendete Prüfungssteuerung.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="position:absolute;inset:0;overflow:auto;padding:46px 24px 32px">
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:44px">
      <a style="color:var(--ac);display:flex;align-items:center;min-height:44px;gap:7px">
        <svg width="20" height="20" viewBox="0 0 20 20"><path d="M13 3L6 10L13 17" fill="none" stroke="currentColor" stroke-width="1.5"/></svg>
        Etappe
      </a>
      <span style="color:var(--mute);font-size:15px">7 von 18 · 4 Fehlerpunkte</span>
    </div>
    <svg role="img" aria-label="Ein Ball rollt aus einer Parklücke auf die Fahrbahn" viewBox="0 0 342 166" width="342" height="166" style="margin-top:13px;display:block;background:var(--card);border-radius:var(--radius);color:var(--mute)">
      <path d="M0 0H76V75H0M87 23H125V60H87M218 13H280V64H218M290 0H342V76H290" fill="var(--line)"/>
      <path d="M10 18H60M10 34H60M230 26H268M230 40H268M299 15H334M299 31H334" stroke="var(--bg)" stroke-width="7"/>
      <path d="M130 51H196L342 143V166H0V142Z" fill="var(--mute)" opacity=".28"/>
      <path d="M0 142L130 51M196 51L342 143" fill="none" stroke="var(--bg)" stroke-width="3"/>
      <path d="M161 59L157 71M154 81L148 103M143 119L132 160" stroke="var(--bg)" stroke-width="3"/>
      <path d="M200 68L206 52H231L239 68V84H200Z" fill="var(--ac)" opacity=".7"/>
      <path d="M206 66L210 56H228L233 66Z" fill="var(--card)"/>
      <path d="M204 76H212M227 76H235" stroke="var(--bg)" stroke-width="3"/>
      <path d="M254 117L266 89H309L325 117V149H254Z" fill="var(--mute)"/>
      <path d="M265 113L273 96H305L315 113Z" fill="var(--card)"/>
      <path d="M259 128H274M305 128H320" stroke="var(--bad)" stroke-width="5"/>
      <path d="M235 96L249 93M238 103L252 100" stroke="currentColor" stroke-width="1.5"/>
      <circle cx="219" cy="104" r="13" fill="var(--ac2)" stroke="currentColor"/>
      <path d="M207 101Q218 104 224 92M215 116Q217 103 231 106" stroke="currentColor" stroke-width="1.5" fill="none"/>
    </svg>
    <h1 style="font:500 25px/1.25 var(--font-head);margin:20px 0 12px">Womit müssen Sie rechnen?</h1>
    <div style="display:flex;gap:13px;align-items:center;min-height:52px;font-size:17px">
      <svg width="23" height="23" viewBox="0 0 23 23" style="color:var(--ok)"><path d="M3 3H20V20H3Z" fill="none" stroke="currentColor" stroke-width="1.5"/><path d="M6 11L10 15L17 7" fill="none" stroke="currentColor" stroke-width="2"/></svg>
      Ein Kind läuft hinterher
    </div>
    <div style="display:flex;gap:13px;align-items:center;min-height:52px;font-size:17px;color:var(--mute)">
      <svg width="23" height="23" viewBox="0 0 23 23"><path d="M3 3H20V20H3Z" fill="none" stroke="currentColor" stroke-width="1.5"/></svg>
      Der Ball bleibt liegen
    </div>
    <div style="display:flex;gap:13px;align-items:center;min-height:52px;font-size:17px">
      <svg width="23" height="23" viewBox="0 0 23 23" style="color:var(--ok)"><path d="M3 3H20V20H3Z" fill="none" stroke="currentColor" stroke-width="1.5"/><path d="M6 11L10 15L17 7" fill="none" stroke="currentColor" stroke-width="2"/></svg>
      Ein Erwachsener holt den Ball
    </div>
    <div style="margin-top:18px;background:var(--card);border-radius:var(--radius);padding:19px 20px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <span style="font:550 20px var(--font-head);color:var(--ok)">Richtig</span>
        <span style="font-size:14px;color:var(--mute)">0 Fehlerpunkte</span>
      </div>
      <div style="font-size:16px;line-height:1.5;margin-top:9px">Hinter den Autos siehst du nicht, wer dem Ball folgt. Werde langsamer und sei bereit zu bremsen.</div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:23px">
      <a style="color:var(--ac);min-height:44px;display:flex;align-items:center">Frage merken</a>
      <button style="display:flex;align-items:center;gap:20px;min-height:52px;padding:0 23px;background:var(--ac);color:var(--bg);border:0;border-radius:var(--radius);font:550 17px var(--font)">
        Weiter
        <svg width="22" height="22" viewBox="0 0 22 22"><path d="M2 11H20M13 4L20 11L13 18" fill="none" stroke="currentColor" stroke-width="1.5"/></svg>
      </button>
    </div>
  </main>
</div>
```

### 3-a Fehlerlinie: Eine offene Punkteskala mit direkt anschließender Themenanalyse ersetzt Erfolgskasten und nummeriertes Fragenraster.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="position:absolute;inset:0 0 77px;overflow:auto;padding:53px 24px 24px">
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:44px">
      <span style="font-size:16px;color:var(--mute)">Übungsprüfung · Klasse B</span>
      <a style="min-height:44px;display:flex;align-items:center;color:var(--ac)">Fertig</a>
    </div>
    <div style="margin-top:27px;font:450 37px/1.2 var(--font-head);letter-spacing:-1px;color:var(--ok)">Bestanden</div>
    <div style="display:flex;align-items:baseline;gap:13px;margin-top:10px">
      <span style="font:300 87px/1.15 var(--font-head);letter-spacing:-3px">8</span>
      <span style="font:450 23px var(--font-head)">Fehlerpunkte</span>
    </div>
    <div style="font-size:15px;color:var(--mute);margin-top:3px">27 von 30 Fragen richtig</div>
    <svg viewBox="0 0 342 75" width="100%" height="75" style="margin-top:15px;color:var(--mute);font:13px var(--font)">
      <path d="M8 33H334" stroke="var(--line)" stroke-width="1.5"/>
      <path d="M8 33H225" stroke="var(--ok)" stroke-width="2"/>
      <path d="M8 28V38M62 28V38M117 28V38M171 28V38M225 28V38M280 20V45M334 28V38" stroke="currentColor" stroke-width="1"/>
      <circle cx="225" cy="33" r="5" fill="var(--ok)"/>
      <text x="8" y="59" text-anchor="middle" fill="currentColor">0</text>
      <text x="117" y="59" text-anchor="middle" fill="currentColor">4</text>
      <text x="225" y="59" text-anchor="middle" fill="var(--ok)">8</text>
      <text x="280" y="59" text-anchor="middle" fill="currentColor">10</text>
      <text x="334" y="59" text-anchor="middle" fill="currentColor">12</text>
      <text x="280" y="13" text-anchor="middle" fill="currentColor">Grenze</text>
    </svg>
    <div style="font-size:14px;line-height:1.45;color:var(--mute)">Höchstens 10 Fehlerpunkte. Zwei falsche 5-Punkte-Fragen bedeuten trotzdem: nicht bestanden.</div>
    <div style="margin-top:29px;font:500 21px var(--font-head)">Deine 3 Fehler</div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:57px;border-bottom:1px solid var(--line);font-size:17px">
      <span>Technik</span>
      <span style="display:flex;align-items:center;gap:13px;color:var(--ac)">2 Fragen
        <svg width="18" height="18" viewBox="0 0 18 18"><path d="M6 3L12 9L6 15" fill="none" stroke="currentColor" stroke-width="1.5"/></svg>
      </span>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:57px;font-size:17px">
      <span>Vorfahrt</span>
      <span style="display:flex;align-items:center;gap:13px;color:var(--ac)">1 Frage
        <svg width="18" height="18" viewBox="0 0 18 18"><path d="M6 3L12 9L6 15" fill="none" stroke="currentColor" stroke-width="1.5"/></svg>
      </span>
    </div>
    <button style="margin-top:18px;width:100%;min-height:55px;border:0;border-radius:var(--radius);background:var(--ac);color:var(--bg);font:550 17px var(--font)">3 Fehler durchgehen</button>
    <a style="min-height:48px;display:flex;align-items:center;justify-content:center;color:var(--ac)">Alle 30 Antworten ansehen</a>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;font-size:14px;line-height:52px;padding-bottom:22px;border-top:1px solid var(--line)">
    <a>Heute</a><a>Themen</a><a style="color:var(--ac);font-weight:650;border-top:1.5px solid var(--ac)">Prüfung</a><a>Schilder</a><a>Ich</a>
  </nav>
</div>
```

### 3-b Nächster Schritt: Das Ergebnis wird als kurze persönliche Auswertung mit priorisierter Nacharbeit statt als vollständige Prüfungsübersicht dargestellt.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="position:absolute;inset:0 0 77px;overflow:auto;padding:53px 24px 25px">
    <div style="font:500 24px var(--font-head);min-height:44px;display:flex;align-items:center">Dein Ergebnis</div>
    <div style="display:flex;align-items:center;gap:22px;margin-top:29px">
      <div style="flex:1">
        <div style="font:450 31px var(--font-head);letter-spacing:-.8px;color:var(--ok)">Bestanden</div>
        <div style="margin-top:10px;font-size:16px;line-height:1.5;color:var(--mute)">Übungsprüfung B<br>27 von 30 richtig</div>
      </div>
      <svg width="109" height="123" viewBox="0 0 109 123" style="color:var(--ac)">
        <path d="M6 114Q99 106 56 71T87 13" stroke="var(--card)" stroke-width="21" fill="none"/>
        <path d="M6 114Q99 106 56 71T87 13" stroke="currentColor" stroke-width="1.5" stroke-dasharray="24 7 9 7" fill="none"/>
        <path d="M83 32V4H105L99 12L105 20H83" stroke="currentColor" stroke-width="1.5" fill="var(--ac2)"/>
      </svg>
    </div>
    <div style="display:flex;align-items:baseline;gap:11px;border-top:1px solid var(--line);margin-top:25px;padding-top:18px">
      <span style="font:300 62px/1.1 var(--font-head)">8</span>
      <span style="font:450 21px var(--font-head)">Fehlerpunkte</span>
    </div>
    <div style="color:var(--mute);line-height:1.5;font-size:14px;margin:11px 0 25px">Grenze: 10 Punkte. Ausgenommen sind zwei falsche Fragen mit je 5 Punkten.</div>
    <div style="background:var(--card);border-radius:var(--radius);padding:21px">
      <div style="font:500 21px/1.3 var(--font-head)">Zuerst Technik üben</div>
      <div style="margin-top:9px;color:var(--mute);line-height:1.5;font-size:16px">Hier lagen 2 deiner 3 Fehler. Der andere war bei Vorfahrt.</div>
      <button style="margin-top:18px;min-height:52px;padding:0 20px;border:0;border-radius:var(--radius);background:var(--ac);color:var(--bg);font:550 16px var(--font)">Technikfehler ansehen</button>
    </div>
    <a style="display:flex;align-items:center;justify-content:space-between;min-height:55px;border-bottom:1px solid var(--line);font-size:16px;margin-top:14px">
      Alle 3 Fehler durchgehen
      <svg width="19" height="19" viewBox="0 0 19 19" style="color:var(--ac)"><path d="M6 3L13 9.5L6 16" fill="none" stroke="currentColor" stroke-width="1.5"/></svg>
    </a>
    <a style="display:flex;align-items:center;justify-content:space-between;min-height:55px;font-size:16px">
      Neue Übungsprüfung
      <svg width="19" height="19" viewBox="0 0 19 19" style="color:var(--ac)"><path d="M6 3L13 9.5L6 16" fill="none" stroke="currentColor" stroke-width="1.5"/></svg>
    </a>
    <div style="font-size:14px;color:var(--mute);line-height:1.45;margin-top:10px">Ein bestandenes Übungsergebnis ist noch keine Garantie für die Prüfung.</div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;font-size:14px;line-height:52px;padding-bottom:22px;border-top:1px solid var(--line)">
    <a>Heute</a><a>Themen</a><a style="color:var(--ac);font-weight:650;border-top:1.5px solid var(--ac)">Prüfung</a><a>Schilder</a><a>Ich</a>
  </nav>
</div>
```

### 4-a Lernstrecke: Vier direkt anwählbare Lernabschnitte entlang einer versetzten Route ersetzen die Liste gleichartiger Themen-Fortschrittsbalken.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="position:absolute;inset:0 0 77px;overflow:auto;padding:54px 24px 23px">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <h1 style="font:450 33px var(--font-head);margin:0;letter-spacing:-1px">Deine Strecke</h1>
      <span style="font-size:14px;color:var(--mute)">1.038 Fragen</span>
    </div>
    <div style="margin-top:14px;font-size:16px;line-height:1.5;color:var(--mute)">Jede Frage hat ihren Platz. Was du falsch beantwortest, kommt wieder.</div>
    <div style="position:relative;margin-top:26px;padding-left:58px">
      <svg width="48" height="287" viewBox="0 0 48 287" style="position:absolute;left:0;top:0;color:var(--ac)">
        <path d="M14 35C14 68 36 72 36 107S14 143 14 179S36 213 36 251" fill="none" stroke="var(--card)" stroke-width="21"/>
        <path d="M14 35C14 68 36 72 36 107S14 143 14 179S36 213 36 251" fill="none" stroke="currentColor" stroke-width="1.5" stroke-dasharray="20 6 12 6"/>
        <circle cx="14" cy="35" r="5" fill="var(--bg)" stroke="var(--mute)" stroke-width="1.5"/>
        <circle cx="36" cy="107" r="6" fill="var(--ac2)" stroke="var(--warn)" stroke-width="1"/>
        <circle cx="14" cy="179" r="5" fill="var(--bg)" stroke="currentColor" stroke-width="1.5"/>
        <path d="M34 262V237H48L43 244L48 250H34" fill="var(--ok)" stroke="var(--ok)" stroke-width="1.5"/>
      </svg>
      <a style="display:flex;align-items:center;justify-content:space-between;min-height:72px;border-bottom:1px solid var(--line)">
        <span style="font-size:18px">Neu</span>
        <span style="font:350 31px var(--font-head)">412</span>
      </a>
      <a style="display:flex;align-items:center;justify-content:space-between;min-height:72px;border-bottom:1px solid var(--line)">
        <span style="font-size:18px;color:var(--warn)">Unsicher</span>
        <span style="font:350 31px var(--font-head)">96</span>
      </a>
      <a style="display:flex;align-items:center;justify-content:space-between;min-height:72px;border-bottom:1px solid var(--line)">
        <span style="font-size:18px">Fast sicher</span>
        <span style="font:350 31px var(--font-head)">141</span>
      </a>
      <a style="display:flex;align-items:center;justify-content:space-between;min-height:72px">
        <span style="font-size:18px;color:var(--ok)">Sicher</span>
        <span style="font:350 31px var(--font-head)">389</span>
      </a>
    </div>
    <button style="width:100%;min-height:54px;margin-top:21px;background:var(--ac);color:var(--bg);border:0;border-radius:var(--radius);font:550 17px var(--font)">Unsichere Fragen üben</button>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:26px">
      <span style="font:500 21px var(--font-head)">Nach Thema</span>
      <a style="display:flex;align-items:center;min-height:44px;color:var(--ac)">Alle Themen</a>
    </div>
    <div style="display:flex;flex-wrap:wrap;gap:10px;margin-top:6px">
      <a style="display:flex;align-items:center;min-height:46px;padding:0 15px;border:1px solid var(--line);border-radius:var(--radius)">Technik</a>
      <a style="display:flex;align-items:center;min-height:46px;padding:0 15px;border:1px solid var(--line);border-radius:var(--radius)">Vorfahrt</a>
      <a style="display:flex;align-items:center;min-height:46px;padding:0 15px;border:1px solid var(--line);border-radius:var(--radius)">Schilder</a>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;font-size:14px;line-height:52px;padding-bottom:22px;border-top:1px solid var(--line)">
    <a>Heute</a><a style="color:var(--ac);font-weight:650;border-top:1.5px solid var(--ac)">Themen</a><a>Prüfung</a><a>Schilder</a><a>Ich</a>
  </nav>
</div>
```

### 4-b Streckenprofil: Die Verteilung aller Fragen wird als zusammenhängende proportionale Fahrbahn dargestellt und anschließend mit gezielter Themenwahl verbunden.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="position:absolute;inset:0 0 77px;overflow:auto;padding:54px 24px 25px">
    <h1 style="font:450 33px var(--font-head);letter-spacing:-1px;margin:0">Themen</h1>
    <div style="margin-top:26px;font-size:15px;color:var(--mute)">Deine Lernstrecke</div>
    <div style="display:flex;align-items:baseline;gap:10px;margin-top:4px">
      <span style="font:300 58px/1.2 var(--font-head);letter-spacing:-2px">389</span>
      <span style="font:450 20px var(--font-head)">von 1.038 sicher</span>
    </div>
    <svg viewBox="0 0 342 54" width="100%" height="54" style="margin-top:13px;color:var(--mute)">
      <path d="M0 12H133V42H0Z" fill="var(--line)"/>
      <path d="M137 12H165V42H137Z" fill="var(--ac2)"/>
      <path d="M169 12H212V42H169Z" fill="var(--ac)" opacity=".32"/>
      <path d="M216 12H342V42H216Z" fill="var(--ok)" opacity=".55"/>
      <path d="M0 27H342" stroke="var(--bg)" stroke-width="1.5" stroke-dasharray="12 7"/>
    </svg>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:46px">
      <span style="font-size:16px">Neu</span>
      <span style="font:400 22px var(--font-head)">412</span>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:46px">
      <span style="font-size:16px;color:var(--warn)">Unsicher</span>
      <span style="font:400 22px var(--font-head)">96</span>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:46px">
      <span style="font-size:16px;color:var(--ac)">Fast sicher</span>
      <span style="font:400 22px var(--font-head)">141</span>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:46px">
      <span style="font-size:16px;color:var(--ok)">Sicher</span>
      <span style="font:400 22px var(--font-head)">389</span>
    </div>
    <div style="padding-top:22px;margin-top:16px;border-top:1px solid var(--line)">
      <div style="font:500 22px var(--font-head)">Gezielt lernen</div>
      <div style="display:flex;align-items:center;gap:12px;padding:0 16px;min-height:52px;margin-top:16px;border-radius:var(--radius);background:var(--card);color:var(--mute)">
        <svg width="22" height="22" viewBox="0 0 22 22"><circle cx="9" cy="9" r="6" stroke="currentColor" stroke-width="1.5" fill="none"/><path d="M14 14L20 20" stroke="currentColor" stroke-width="1.5"/></svg>
        Thema suchen
      </div>
      <div style="display:flex;align-items:center;justify-content:space-between;min-height:65px;border-bottom:1px solid var(--line)">
        <div><div style="font-size:17px">Technik</div><div style="font-size:14px;color:var(--mute);margin-top:3px">2 Fehler in der letzten Prüfung</div></div>
        <a style="min-width:44px;min-height:44px;display:grid;place-items:center;color:var(--ac)">Üben</a>
      </div>
      <div style="display:flex;align-items:center;justify-content:space-between;min-height:65px">
        <div><div style="font-size:17px">Vorfahrt</div><div style="font-size:14px;color:var(--mute);margin-top:3px">1 Fehler in der letzten Prüfung</div></div>
        <a style="min-width:44px;min-height:44px;display:grid;place-items:center;color:var(--ac)">Üben</a>
      </div>
      <a style="display:flex;align-items:center;min-height:44px;color:var(--ac)">Alle Themen ansehen</a>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;font-size:14px;line-height:52px;padding-bottom:22px;border-top:1px solid var(--line)">
    <a>Heute</a><a style="color:var(--ac);font-weight:650;border-top:1.5px solid var(--ac)">Themen</a><a>Prüfung</a><a>Schilder</a><a>Ich</a>
  </nav>
</div>
```

### 5-a Schild verstanden: Ein kompaktes Erkennungsergebnis führt direkt zu einer gezeichneten Verkehrssituation und passenden Fragen statt zu einer Schildergalerie.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="position:absolute;inset:0 0 77px;overflow:auto;padding:52px 24px 23px">
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:44px">
      <span style="font:500 24px var(--font-head)">Schild erkannt</span>
      <a style="display:flex;align-items:center;min-height:44px;gap:7px;color:var(--ac);font-size:15px">
        <svg width="21" height="21" viewBox="0 0 22 22"><path d="M2 7H6L8 4H14L16 7H20V19H2Z" stroke="currentColor" stroke-width="1.5" fill="none"/><circle cx="11" cy="13" r="4" stroke="currentColor" stroke-width="1.5" fill="none"/></svg>
        Neu scannen
      </a>
    </div>
    <div style="display:flex;align-items:center;gap:21px;margin-top:33px">
      <svg role="img" aria-label="Zeichen 205, Vorfahrt gewähren" width="111" height="102" viewBox="0 0 112 102" style="flex-shrink:0;color:var(--bad)">
        <path d="M10 10H102L56 91Z" fill="var(--bg)" stroke="currentColor" stroke-width="10" stroke-linejoin="round"/>
      </svg>
      <div>
        <div style="font-size:14px;color:var(--mute)">Zeichen 205</div>
        <h1 style="font:500 26px/1.2 var(--font-head);letter-spacing:-.6px;margin:7px 0 9px">Vorfahrt gewähren</h1>
        <div style="font-size:14px;color:var(--ok)">Erkennung: hoch</div>
      </div>
    </div>
    <div style="font-size:18px;line-height:1.5;margin:28px 0 20px">Lass den Verkehr auf der anderen Straße zuerst fahren. Warte, wenn es nötig ist.</div>
    <svg role="img" aria-label="Kreuzung: Das quer fahrende Auto hat Vorfahrt, das einbiegende Auto wartet" viewBox="0 0 342 181" width="342" height="181" style="display:block;background:var(--card);border-radius:var(--radius);color:var(--mute)">
      <path d="M0 27H342V109H217V181H125V109H0Z" fill="var(--line)"/>
      <path d="M0 68H342M171 117V181" stroke="var(--bg)" stroke-width="2" stroke-dasharray="12 8"/>
      <path d="M174 116H214" stroke="var(--bg)" stroke-width="4" stroke-dasharray="6 4"/>
      <path d="M45 75H93V98H45Z" fill="var(--ac)"/>
      <path d="M54 78H62V95H54ZM78 78H86V95H78Z" fill="var(--card)"/>
      <path d="M104 86H279M267 76L279 86L267 96" stroke="var(--ac)" stroke-width="1.5" fill="none"/>
      <path d="M181 129H205V172H181Z" fill="var(--mute)"/>
      <path d="M184 137H202V145H184ZM184 157H202V165H184Z" fill="var(--card)"/>
      <path d="M238 128V161" stroke="currentColor" stroke-width="2"/>
      <path d="M222 113H254L238 140Z" fill="var(--bg)" stroke="var(--bad)" stroke-width="4" stroke-linejoin="round"/>
      <text x="263" y="152" fill="currentColor" style="font:14px var(--font)">Du</text>
      <path d="M255 149H211" fill="none" stroke="currentColor" stroke-width="1"/>
    </svg>
    <div style="font-size:15px;line-height:1.45;color:var(--mute);margin-top:15px">Anders als beim Stoppschild musst du nicht grundsätzlich anhalten.</div>
    <button style="display:flex;align-items:center;justify-content:space-between;width:100%;min-height:55px;margin-top:25px;padding:0 20px;border:0;border-radius:var(--radius);background:var(--ac);color:var(--bg);font:550 17px var(--font)">
      14 passende Fragen üben
      <svg width="22" height="22" viewBox="0 0 22 22"><path d="M2 11H20M13 4L20 11L13 18" fill="none" stroke="currentColor" stroke-width="1.5"/></svg>
    </button>
    <a style="display:flex;align-items:center;justify-content:center;min-height:48px;color:var(--ac);font-size:15px">Falsches Schild erkannt?</a>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;font-size:14px;line-height:52px;padding-bottom:22px;border-top:1px solid var(--line)">
    <a>Heute</a><a>Themen</a><a>Prüfung</a><a style="color:var(--ac);font-weight:650;border-top:1.5px solid var(--ac)">Schilder</a><a>Ich</a>
  </nav>
</div>
```

### 5-b Der Unterschied: Eine konkrete Gegenüberstellung mit dem Stoppschild ersetzt die unkommentierte Reihe ähnlicher Verkehrszeichen.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="position:absolute;inset:0 0 77px;overflow:auto;padding:51px 24px 23px">
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:44px">
      <a style="display:flex;align-items:center;min-height:44px;gap:7px;color:var(--ac)">
        <svg width="19" height="19" viewBox="0 0 19 19"><path d="M12 3L5 9.5L12 16" fill="none" stroke="currentColor" stroke-width="1.5"/></svg>
        Kamera
      </a>
      <span style="font-size:14px;color:var(--ok)">Hohe Erkennungssicherheit</span>
    </div>
    <div style="position:relative;margin-top:32px">
      <div style="font-size:15px;color:var(--mute)">Dein Foto · Zeichen 205</div>
      <h1 style="font:450 34px/1.2 var(--font-head);margin:12px 0 0;letter-spacing:-1px">Vorfahrt gewähren</h1>
    </div>
    <div style="display:flex;align-items:center;gap:23px;margin-top:24px">
      <svg role="img" aria-label="Vorfahrt gewähren" width="132" height="121" viewBox="0 0 132 121" style="flex-shrink:0;color:var(--bad)">
        <path d="M11 12H121L66 108Z" stroke="currentColor" stroke-width="12" stroke-linejoin="round" fill="var(--bg)"/>
      </svg>
      <div style="font-size:17px;line-height:1.5">Andere haben Vorfahrt. Du musst warten, wenn du sie sonst behinderst.</div>
    </div>
    <div style="margin-top:34px;padding-top:23px;border-top:1px solid var(--line)">
      <div style="font:500 21px var(--font-head)">Musst du immer anhalten?</div>
      <div style="font:400 28px var(--font-head);color:var(--ac);margin-top:12px">Nein.</div>
      <div style="font-size:16px;line-height:1.5;margin-top:6px;color:var(--mute)">Wenn die Straße frei und übersichtlich ist, darfst du vorsichtig weiterfahren.</div>
    </div>
    <div style="display:flex;align-items:center;gap:18px;margin-top:22px;padding:17px;background:var(--card);border-radius:var(--radius)">
      <svg role="img" aria-label="Stoppschild, Zeichen 206" width="73" height="73" viewBox="0 0 74 74" style="color:var(--bad);flex-shrink:0">
        <path d="M22 3H52L71 22V52L52 71H22L3 52V22Z" fill="currentColor"/>
        <path d="M24 7H50L67 24V50L50 67H24L7 50V24Z" stroke="var(--bg)" stroke-width="1.5" fill="none"/>
        <text x="37" y="43" text-anchor="middle" fill="var(--bg)" style="font:700 17px var(--font-head)">STOP</text>
      </svg>
      <div style="font-size:15px;line-height:1.45">
        <div style="font-weight:550;margin-bottom:4px">Anders bei Zeichen 206</div>
        Hier musst du immer vollständig anhalten.
      </div>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:25px;gap:8px">
      <button style="min-height:54px;padding:0 20px;background:var(--ac);color:var(--bg);border:0;border-radius:var(--radius);font:550 16px var(--font)">14 Fragen üben</button>
      <a style="display:flex;align-items:center;min-height:48px;color:var(--ac);font-size:15px">Neu fotografieren</a>
    </div>
    <a style="display:flex;min-height:44px;align-items:center;color:var(--mute);font-size:14px">Erkennung korrigieren</a>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;font-size:14px;line-height:52px;padding-bottom:22px;border-top:1px solid var(--line)">
    <a>Heute</a><a>Themen</a><a>Prüfung</a><a style="color:var(--ac);font-weight:650;border-top:1.5px solid var(--ac)">Schilder</a><a>Ich</a>
  </nav>
</div>
```

### 6-a Mein Termin: Das persönliche Prüfungsziel bildet den Einstieg, während der Einmalkauf erst nach den tatsächlich benötigten Einstellungen erscheint.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="position:absolute;inset:0 0 77px;overflow:auto;padding:54px 24px 24px">
    <h1 style="font:450 33px var(--font-head);letter-spacing:-1px;margin:0">Ich</h1>
    <div style="margin-top:32px;display:flex;align-items:center;justify-content:space-between">
      <div>
        <div style="font-size:15px;color:var(--mute)">Meine Theorieprüfung</div>
        <div style="font:300 57px/1.25 var(--font-head);letter-spacing:-2px;margin-top:3px">23.01.</div>
      </div>
      <svg width="125" height="98" viewBox="0 0 125 98" style="color:var(--ac)">
        <path d="M5 87C73 86 97 68 72 48S58 14 107 13" stroke="var(--card)" stroke-width="19" fill="none"/>
        <path d="M5 87C73 86 97 68 72 48S58 14 107 13" stroke="currentColor" stroke-width="1.5" stroke-dasharray="29 8 14 8" fill="none"/>
        <path d="M102 30V3H122L117 11L122 18H102" fill="var(--ac2)" stroke="currentColor" stroke-width="1.5"/>
      </svg>
    </div>
    <a style="display:flex;align-items:center;min-height:44px;color:var(--ac)">Termin ändern</a>
    <div style="margin-top:19px;border-top:1px solid var(--line)">
      <a style="display:flex;align-items:center;justify-content:space-between;min-height:62px;border-bottom:1px solid var(--line);font-size:17px">
        <span>Führerschein</span><span style="color:var(--mute)">Klasse B</span>
      </a>
      <a style="display:flex;align-items:center;justify-content:space-between;min-height:62px;font-size:17px">
        <span>Sprache</span>
        <span style="display:flex;align-items:center;gap:11px;color:var(--ac)">Deutsch
          <svg width="18" height="18" viewBox="0 0 18 18"><path d="M6 3L12 9L6 15" stroke="currentColor" stroke-width="1.5" fill="none"/></svg>
        </span>
      </a>
    </div>
    <div style="display:flex;align-items:flex-start;gap:13px;margin-top:23px">
      <svg width="25" height="29" viewBox="0 0 25 29" style="flex-shrink:0;color:var(--mute)">
        <rect x="5" y="2" width="15" height="25" rx="3" fill="none" stroke="currentColor" stroke-width="1.5"/>
        <path d="M10 23H15" stroke="currentColor" stroke-width="1.5"/>
      </svg>
      <div style="font-size:15px;line-height:1.5;color:var(--mute)">Dein Lernstand bleibt auf diesem iPhone. Du brauchst kein Konto.</div>
    </div>
    <div style="margin-top:28px;background:var(--card);padding:21px;border-radius:var(--radius)">
      <div style="display:flex;align-items:baseline;justify-content:space-between;gap:8px">
        <span style="font:500 20px var(--font-head)">Bis zur Prüfung</span>
        <span style="font:400 23px var(--font-head)">9,99 €</span>
      </div>
      <div style="margin-top:8px;color:var(--mute);font-size:15px">Einmal zahlen. Kein Abo.</div>
      <a style="margin-top:9px;display:flex;align-items:center;justify-content:space-between;min-height:44px;color:var(--ac);font-weight:550">
        Kaufdetails ansehen
        <svg width="22" height="22" viewBox="0 0 22 22"><path d="M2 11H20M13 4L20 11L13 18" fill="none" stroke="currentColor" stroke-width="1.5"/></svg>
      </a>
    </div>
    <div style="display:flex;justify-content:space-between;gap:8px;margin-top:14px;font-size:14px;color:var(--mute)">
      <a style="min-height:44px;display:flex;align-items:center">Kauf wiederherstellen</a>
      <a style="min-height:44px;display:flex;align-items:center">Datenschutz</a>
      <a style="min-height:44px;display:flex;align-items:center">Hilfe</a>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;font-size:14px;line-height:52px;padding-bottom:22px;border-top:1px solid var(--line)">
    <a>Heute</a><a>Themen</a><a>Prüfung</a><a>Schilder</a><a style="color:var(--ac);font-weight:650;border-top:1.5px solid var(--ac)">Ich</a>
  </nav>
</div>
```

### 6-b Mein Lernplan: Ein offen gestalteter persönlicher Planungssatz und ein eigenständiger Datenschutzabschnitt ersetzen die klassische Konto- und Einstellungsverwaltung.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="position:absolute;inset:0 0 77px;overflow:auto;padding:54px 24px 24px">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <h1 style="margin:0;font:450 32px var(--font-head);letter-spacing:-1px">Mein Lernplan</h1>
      <span style="font-size:15px;color:var(--mute)">Klasse B</span>
    </div>
    <div style="margin-top:33px;font:350 30px/1.48 var(--font-head);letter-spacing:-.6px">
      Ich lerne auf
      <a style="display:inline-flex;align-items:center;min-height:44px;color:var(--ac);border-bottom:1px solid var(--ac)">Deutsch</a>
      für meine Prüfung am
      <a style="display:inline-flex;align-items:center;min-height:44px;color:var(--ac);border-bottom:1px solid var(--ac)">23.01.</a>
    </div>
    <div style="display:flex;gap:12px;align-items:center;margin-top:15px;color:var(--mute);font-size:14px;line-height:1.5">
      <svg width="28" height="21" viewBox="0 0 28 21" style="flex-shrink:0;color:var(--ac2)">
        <path d="M3 18L11 3M15 18L23 3" stroke="currentColor" stroke-width="4"/>
      </svg>
      Deine Tagesetappen richten sich nach Termin und Lernstand.
    </div>
    <div style="border-top:1px solid var(--line);margin-top:31px;padding-top:24px">
      <div style="font:500 21px var(--font-head)">Nur auf deinem iPhone</div>
      <div style="font-size:16px;line-height:1.5;color:var(--mute);margin-top:10px">Dein Lernstand wird lokal gespeichert. Ein neues Gerät übernimmt ihn nicht automatisch über ein Etavo-Konto.</div>
      <a style="display:flex;align-items:center;min-height:48px;color:var(--ac)">Mehr zum Datenschutz</a>
    </div>
    <div style="border-top:1px solid var(--line);margin-top:13px;padding-top:23px">
      <div style="font:500 21px var(--font-head)">Bis zur Prüfung</div>
      <div style="display:flex;align-items:baseline;gap:13px;margin-top:10px">
        <span style="font:350 37px var(--font-head);letter-spacing:-1px">9,99 €</span>
        <span style="font-size:15px;color:var(--mute)">einmalig · kein Abo</span>
      </div>
      <div style="display:flex;align-items:center;gap:16px;margin-top:17px">
        <button style="min-height:52px;padding:0 22px;background:var(--ac);border:0;border-radius:var(--radius);color:var(--bg);font:550 16px var(--font)">Kaufdetails</button>
        <a style="display:flex;align-items:center;min-height:48px;font-size:15px;color:var(--ac)">Wiederherstellen</a>
      </div>
    </div>
    <div style="display:flex;gap:24px;flex-wrap:wrap;margin-top:24px;color:var(--mute);font-size:15px">
      <a style="display:flex;align-items:center;min-height:44px">Hilfe</a>
      <a style="display:flex;align-items:center;min-height:44px">Impressum</a>
      <a style="display:flex;align-items:center;min-height:44px">Über Etavo</a>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;font-size:14px;line-height:52px;padding-bottom:22px;border-top:1px solid var(--line)">
    <a>Heute</a><a>Themen</a><a>Prüfung</a><a>Schilder</a><a style="color:var(--ac);font-weight:650;border-top:1.5px solid var(--ac)">Ich</a>
  </nav>
</div>
```

---

## 3. Empfehlung je Bildschirm nach A–F

### Bewertungsverfahren

**[Schätzung]** Gestalterisches Fachurteil, keine gemessene Gebrauchstauglichkeit. Bewertet wird von 1 bis 5, anschließend gewichtet auf 100 Punkte.

| Kürzel | Kriterium | Gewicht |
|---|---|---:|
| A | Hauptaufgabe schnell erreichbar | 25 % |
| B | Lesbarkeit und visuelle Hierarchie | 20 % |
| C | Ehrlichkeit und Verständlichkeit | 15 % |
| D | Vertrauter Ablauf | 10 % |
| E | Eigenständigkeit, kein KI-Look | 20 % |
| F | Baubarkeit, acht Sprachen, große Schrift | 10 % |

Berechnung: **Gesamtpunkte = 5A + 4B + 3C + 2D + 4E + 2F.**

### Gesamtbewertung

| Bildschirm | Variante | A | B | C | D | E | F | Gesamt |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Heute | **1a Tageskurve** | 5 | 5 | 4 | 5 | 5 | 4 | **95** |
| | 1b Abfahrt | 4 | 4 | 5 | 4 | 5 | 4 | 87 |
| Frage | **2a Erst die Frage** | 5 | 5 | 5 | 4 | 4 | 5 | **94** |
| | 2b Direkt erklärt | 4 | 4 | 5 | 5 | 4 | 4 | 85 |
| Ergebnis | **3a Fehlerlinie** | 5 | 5 | 5 | 5 | 5 | 4 | **98** |
| | 3b Nächster Schritt | 4 | 5 | 5 | 4 | 5 | 5 | 93 |
| Themen | **4a Lernstrecke** | 5 | 5 | 5 | 4 | 5 | 4 | **96** |
| | 4b Streckenprofil | 4 | 5 | 5 | 5 | 4 | 5 | 91 |
| Schilder | **5a Schild verstanden** | 5 | 5 | 5 | 4 | 5 | 4 | **96** |
| | 5b Der Unterschied | 4 | 5 | 5 | 5 | 5 | 4 | 93 |
| Ich | **6a Mein Termin** | 5 | 5 | 4 | 5 | 4 | 5 | **93** |
| | 6b Mein Lernplan | 4 | 4 | 4 | 3 | 5 | 3 | 80 |

Dass jeweils a gewinnt, ist kein Zufall: Die a-Varianten sind meine konsequenteren Produktentwürfe, die b-Varianten bewusste Alternativen mit anderen gestalterischen Prioritäten. Bei der Frage sind die beiden Zustände zudem nicht als sauberer A/B-Test vergleichbar.

### 3.1 Heute – Empfehlung: 1a Tageskurve

| Kriterium | Begründung |
|---|---|
| **A** | 18 Fragen, sechs Wiederholungen, ein Startknopf. Kein Menü muss vor dem Lernen verstanden werden. |
| **B** | Große Zahl und getrennte Informationshierarchie sind schneller erfassbar als die narrative Route von 1b. |
| **C** | Die Prüfungsreife bleibt sichtbar, muss aber bei unzureichenden Daten durch den ehrlichen Zustand aus 1b ersetzt werden. |
| **D** | Eine klar erkennbare Hauptaktion entspricht dem erwartbaren Ablauf einer täglichen Lern-App. |
| **E** | Etappenspur, Doppelmarkierung und Spannenlinie ergeben bereits auf dem ersten Bildschirm drei eigene Gestaltungsmittel. |
| **F** | Übersetzbare, voneinander unabhängige Texte. Die dekorative Kurve muss bei großer Schrift verkleinert oder ausgeblendet werden. |

**Meine verbindliche Änderung:** Die Grafik darf niemals auf Kosten des Startknopfs wachsen. „Etappe starten“ muss auch bei größeren Textstufen möglichst ohne Scrollen erreichbar bleiben.

**Nicht übernehmen:** die übliche zusätzliche Serie aus Streak-Zähler, Tagesziel, XP, Abzeichen und Wochenkalender. Etavo hat bereits einen echten Grund zur täglichen Rückkehr: den Prüfungstermin.

### 3.2 Frage – Empfehlung: 2a mit dem Erklärzustand aus 2b

| Kriterium | Begründung |
|---|---|
| **A** | Frage zuerst, dann Szene, dann Auswahl, dann eine einzige Aktion. |
| **B** | Die größere Szene und großzügigen Antwortzeilen von 2a sind für kurze Lernsitzungen besser. |
| **C** | Auswahl und sachliche Richtigkeit werden getrennt. Violett bedeutet ausgewählt, Grün bedeutet nach Prüfung richtig. |
| **D** | Die Checkboxen bleiben erkennbar. Im eigentlichen Prüfungsmodus würde ich ihre vertraute Platzierung links bevorzugen. |
| **E** | Andere Reihenfolge und Steuerung als beim Marktführer, ohne die Lernaufgabe künstlich neu zu erfinden. |
| **F** | Flexible Antwortzeilen sind gut umsetzbar. Bei langen Texten dürfen Checkboxen nicht schrumpfen. |

**Hier widerspreche ich einem Teil des Auftrags:** „Wie in der echten Prüfung“ und „möglichst viele Aufbaupunkte anders“ sind bei diesem Bildschirm teilweise gegenläufige Ziele. Prüfungsnähe ist wichtiger als gestalterische Originalität.

Ich würde zwei Modi sauber trennen:

| Merkmal | Tagesetappe | Übungsprüfung |
|---|---|---|
| Aktion | Prüfen | Weiter / Prüfung abgeben |
| Erklärung | Unmittelbar nach Antwort | Erst nach Abgabe |
| Richtigkeitsanzeige | Sofort | Nicht während der Prüfung |
| Wiederholung | Lernabhängig | Keine Eingriffe in den laufenden Prüfungsbogen |
| Gestaltung | Etavo-eigen | Möglichst nah am tatsächlichen Prüfungsablauf |

**[Gedächtnis]** Für einen ernsthaften Anspruch auf Prüfungsnähe sind aktuelle, rechtmäßig verwendbare Prüfungsinhalte und korrekte Prüfungsmedien entscheidender als ein ähnliches Interface. Die gezeichneten Szenen hier sind Gestaltungsmuster.

### 3.3 Prüfungsergebnis – Empfehlung: 3a Fehlerlinie

| Kriterium | Begründung |
|---|---|
| **A** | Bestanden, acht Fehlerpunkte und drei konkrete Fehler sind sofort erkennbar. |
| **B** | Eine dominante Zahl, eine Skala, zwei Themen. Deutlich weniger visuelles Suchen als bei 30 Nummernfeldern. |
| **C** | Die Ausnahmeregel steht direkt bei der Bestehensgrenze. Fragen und Fehlerpunkte werden nicht vermischt. |
| **D** | Ergebnis → Fehler ansehen → alle Antworten. Der erwartete Ablauf bleibt erhalten. |
| **E** | Die direkt beschriftete Fehlerlinie ist ein eigenständiges, fachlich begründetes Diagramm. |
| **F** | Die Skala ist einfach zu zeichnen, benötigt aber dynamische Grenzen bei deutlich schlechteren Ergebnissen. |

**Wichtig:** Die Skala darf nicht fest bei zwölf Punkten enden. Sie ist im Beispiel passend, muss im Produkt aber auch größere Fehlerpunktzahlen abbilden.

Die Prüfungsauswertung muss mindestens diese Fälle korrekt behandeln:

| Ergebnis | Erwartete Ausgabe |
|---|---|
| 8 Fehlerpunkte | Bestanden |
| 10 Fehlerpunkte, keine zwei falschen Fünfer | Bestanden |
| 10 Fehlerpunkte aus zwei falschen Fünfern | Nicht bestanden |
| 11 Fehlerpunkte | Nicht bestanden |

**[Gedächtnis]** Bezogen auf die Ersterteilung Klasse B; die konkrete Prüfungslogik vor Veröffentlichung anhand der aktuellen maßgeblichen Vorschriften verifizieren.

Aus 3b würde ich den Hinweis übernehmen, dass eine einzelne bestandene Übungsprüfung keine Bestehensgarantie darstellt. Allerdings nicht als dauerhaften Warntext auf jedem Ergebnis, sondern bei der erstmaligen Erklärung der Prüfungsreife.

### 3.4 Themen und Lernstand – Empfehlung: 4a Lernstrecke

| Kriterium | Begründung |
|---|---|
| **A** | Der Nutzer kann einen Lernabschnitt unmittelbar öffnen oder gezielt eine Schwäche bearbeiten. |
| **B** | Vier Zustände, vier große Zahlen, keine Sammlung winziger Prozentbalken. |
| **C** | Die Zahlen zeigen tatsächliche Fragenmengen. Keine künstlich berechnete Gesamtfortschrittszahl. |
| **D** | „Nach Thema“ bleibt erreichbar, auch wenn die Lernstrecke das primäre Ordnungsprinzip ist. |
| **E** | Die Route übersetzt den Lernkasten in die Markenidee. Dies ist der stärkste eigenständige Bildschirm des Konzepts. |
| **F** | Vier flexible Zeilen sind robust. Die Route muss sich in der Höhe an die Zeilen anpassen. |

**[Sicher]** Die Beispieldaten sind konsistent:

412 + 96 + 141 + 389 = **1.038 Fragen**.

Aber: „389 sicher“ ist nicht dasselbe wie „37,5 % prüfungsbereit“. Diese Gleichsetzung wäre bequem, aber fachlich falsch.

Ich würde die Bezeichnungen im Produkt vereinheitlichen:

| Lernzustand | Sichtbarer Name | Erklärung beim Öffnen |
|---|---|---|
| Neu | Neu | Noch nicht bearbeitet |
| Unsicher | Unsicher | Diese Fragen brauchen Wiederholung |
| Fast | Fast sicher | Schon richtig beantwortet, aber noch nicht gefestigt |
| Sicher | Sicher | Nach den Lernregeln ausreichend gefestigt |

Die exakten Wechselbedingungen muss die Lernlogik bestimmen, nicht das Interface.

**Kritik an beiden Varianten:** Im Menü heißt der Bereich „Themen“. Dann dürfen die eigentlichen Themen nicht hinter zwei weiteren Navigationsebenen verschwinden. Aus 4b würde ich deshalb die Themensuche für die Ansicht „Alle Themen“ übernehmen.

### 3.5 Schild-Kamera – Empfehlung: 5a Schild verstanden

| Kriterium | Begründung |
|---|---|
| **A** | Schild, Bedeutung und passende Fragen sind ohne Umwege verfügbar. |
| **B** | Name und Zeichen stehen zusammen. Die zweite Illustration erklärt die Anwendung statt das Schild nur größer zu wiederholen. |
| **C** | Erkennungssicherheit und Verkehrsregel sind getrennt. Eine falsche Erkennung lässt sich korrigieren. |
| **D** | Fotografieren → Ergebnis → erneut fotografieren bleibt vertraut. |
| **E** | Die schematische Verkehrssituation ist ein echter Unterschied zu einer gewöhnlichen Schilderdatenbank. |
| **F** | Der Aufbau ist einfach. Der Aufwand steckt in den fachlich korrekten, unterschiedlichen Verkehrssituationen. |

**5b hat trotzdem einen erheblichen Produktwert:** Der Vergleich mit einem leicht verwechselbaren Schild ist ein hervorragendes zusätzliches Lernformat. Ich würde ihn als aufklappbaren Abschnitt „Nicht verwechseln“ in 5a übernehmen.

Drei verpflichtende Erkennungszustände:

| Erkennung | Darstellung | Aktion |
|---|---|---|
| Hoch | „Wahrscheinlich Zeichen 205“ beziehungsweise klar gekennzeichnete hohe Erkennungssicherheit | Bedeutung und passende Fragen |
| Unsicher | Zwei oder wenige plausible Treffer zur Auswahl | „Welches Schild ist es?“ |
| Nicht ausreichend | Keine scheinbar sichere Zuordnung | „Näher herangehen und erneut fotografieren“ |

**[Entwurf]** Die Schwellenwerte dafür gehören nicht ins Designkonzept. Sie müssen anhand tatsächlich gemessener Erkennungsqualität bestimmt werden.

Ich würde außerdem niemals „98 % sicher“ anzeigen, nur weil ein Bilderkennungsmodell intern einen entsprechenden Rohwert liefert. Eine numerische Modellbewertung ist nicht automatisch eine zuverlässige Wahrscheinlichkeit.

### 3.6 Ich – Empfehlung: 6a Mein Termin

| Kriterium | Begründung |
|---|---|
| **A** | Der häufig benötigte Prüfungstermin ist sofort auffindbar. |
| **B** | Termin, Sprache, lokale Speicherung und Kauf sind eigenständig lesbare Abschnitte. |
| **C** | Kein Abo ist klar benannt. Der tatsächliche Umfang und die Laufzeit des Kaufs müssen noch festgelegt werden. |
| **D** | Bekannte Einstellungszeilen sind hier sinnvoller als eine neuartige Bedienmetapher. |
| **E** | Der große Termin mit kleiner Etappenspur setzt die Marke fort, ohne aus den Einstellungen eine Werbeseite zu machen. |
| **F** | Einzelne Einstellungszeilen sind erheblich übersetzungsfreundlicher als der zusammengesetzte Satz aus 6b. |

**6b würde ich verwerfen.** Der Satz „Ich lerne auf Deutsch für meine Prüfung am 23.01.“ wirkt in einem deutschen Entwurf schön. In acht Sprachen mit anderer Wortstellung, grammatischen Fällen und großen Textstufen wird er unnötig teuer und fehleranfällig.

#### Kritischer Punkt: „Bis zur Prüfung“ für 9,99 €

Hier ist nicht die Optik das größte Problem, sondern das noch unvollständig definierte Leistungsversprechen.

| Offene Frage | Meine Empfehlung |
|---|---|
| Was passiert bei einer verschobenen Prüfung? | Keine erneute Zahlung nur wegen einer Terminverschiebung. |
| Was passiert nach dem Nichtbestehen? | Weiterlernen ermöglichen, ohne einen neuen Kauf zu erzwingen. |
| Was passiert bei einer Neuinstallation? | Kauf wiederherstellbar gestalten. |
| Was passiert mit dem lokalen Lernstand? | Kaufberechtigung und Lernstand ausdrücklich getrennt erklären. |
| Wie lange besteht der Zugang? | Vor dem Kauf konkret und verständlich angeben. |
| Sind spätere Fragenkataloge enthalten? | Nur zusagen, was wirtschaftlich und lizenzrechtlich tatsächlich geliefert werden kann. |

**[Gedächtnis]** Für eine dauerhaft freigeschaltete digitale Funktion kommt auf iOS grundsätzlich ein nicht verbrauchbarer In-App-Kauf in Betracht. StoreKit-Produktart, aktuelle Apple-Vorgaben und Wiederherstellungsverhalten sollten vor Veröffentlichung noch einmal geprüft werden.

**[Entwurf]** Wenn die Lizenz- und Betriebskosten es zulassen, würde ich „Bis zur Prüfung“ als Nutzenversprechen verwenden, nicht als technische Abschaltung am eingetragenen Prüfungstag.

Ein Einmalkauf, der wegen einer Terminänderung plötzlich seinen Wert verliert, erzeugt genau das Misstrauen, von dem sich Etavo mit „Kein Abo“ eigentlich absetzen will.

### 3.7 Kontrolle der Eigenständigkeit gegenüber den sechs Vergleichsbildern

**[Sicher]** Die strukturelle Gegenüberstellung orientiert sich an den tatsächlich beigefügten sechs Graustufenbildern. Die Originalfarben lassen sich daraus nicht verifizieren. Deshalb rechne ich die Farbwelt bei der folgenden konservativen Sichtprüfung nicht als gesicherten Unterschied an.

**Aufbau:** H = Hauptelement, A = Anordnung, D = Diagrammart, K = Hauptknopf, G = Gruppierung, T = Bildschirmaufteilung.

**Sichtbar:** S = Schriftgestaltung, F = Formen, Y = Symbole, L = Startanordnung, W = Wortwahl. Die Farbwelt ist bewusst nicht mitgezählt.

| Variante | Abweichende Aufbaupunkte | Anzahl | Abweichende sichtbare Punkte | Anzahl |
|---|---|---:|---|---:|
| 1a | H, A, D, K, G, T | 6 | S, F, Y, L, W | 5 |
| 1b | H, A, D, K, G, T | 6 | S, F, Y, L, W | 5 |
| 2a | A, K, G, T | 4 | S, F, Y, L, W | 5 |
| 2b | H, A, K, G, T | 5 | S, F, Y, L, W | 5 |
| 3a | H, A, D, K, G, T | 6 | S, F, Y, L, W | 5 |
| 3b | H, A, D, K, G, T | 6 | S, F, Y, L, W | 5 |
| 4a | H, A, D, K, G, T | 6 | S, F, Y, L, W | 5 |
| 4b | H, A, D, K, G, T | 6 | S, F, Y, L, W | 5 |
| 5a | H, A, K, G, T | 5 | S, F, Y, L, W | 5 |
| 5b | H, A, K, G, T | 5 | S, F, Y, L, W | 5 |
| 6a | H, A, K, G, T | 5 | S, F, Y, L, W | 5 |
| 6b | H, A, K, G, T | 5 | S, F, Y, L, W | 5 |

**[Schätzung]** Dies ist eine gestalterische Selbstprüfung anhand der benannten Kriterien, keine unabhängige Prüfung und keine rechtliche Freigabe. Bei „Schriftgestaltung“ bewerte ich insbesondere Größe, Gewicht und Hierarchie, nicht die unbekannte Originalschrift des Marktführers.

### 3.8 Was vor der Umsetzung noch zwingend geprüft werden muss

Die HTML-Blöcke sind statische Entwürfe für 390 × 844 px. Sie sind nicht mit acht realen Sprachfassungen oder großen Bedienungshilfen-Schriftstufen gerendert und getestet worden. Das wäre eine Scheingenauigkeit, die ich nicht behaupten möchte.

| Priorität | Prüfung | Konsequenz |
|---|---|---|
| P0 | Belastbarkeit der Bestehensprognose | Ohne Validierung keine persönliche Prozentchance veröffentlichen |
| P0 | Fachlich korrekte Prüfungslogik | Einschließlich Sonderfall mit zwei Fünf-Punkte-Fragen |
| P0 | Kaufumfang und Nutzungsdauer | Vor Gestaltung der endgültigen Kaufseite festlegen |
| P0 | Erkennungsqualität der Schild-Kamera | Unsichere Ergebnisse nicht als Tatsachen darstellen |
| P1 | Acht Sprachfassungen | Navigation, lange Themenbezeichnungen und Antworttexte mit echten Übersetzungen prüfen |
| P1 | Große Schrift | Inhalte vertikal wachsen lassen; Illustrationen nötigenfalls reduzieren |
| P1 | Bedienflächen | Mindestens 44 pt auch bei Icons und gemeinsam anklickbaren Antwortzeilen sicherstellen |
| P1 | Kontraste | Tatsächliche Kombinationen einschließlich aller Statusfarben und SVG-Texte messen |
| P1 | Schriftabdeckung | Gegebenenfalls sprachspezifische System-Fallbacks einsetzen |
| P1 | Lokale Speicherung | Verhalten bei Gerätewechsel, Löschung und Wiederherstellung verständlich dokumentieren |

## Abschließende Entscheidung

| Bildschirm | Übernehmen | Ergänzung aus der Alternative |
|---|---|---|
| Heute | **1a** | Ehrlicher Zustand ohne belastbare Prognose aus 1b |
| Frage | **2a** | Erklärung und Weiter-Aktion aus 2b |
| Ergebnis | **3a** | Priorisierte Nacharbeit aus 3b |
| Themen | **4a** | Themensuche aus 4b |
| Schilder | **5a** | Verwechslungsvergleich aus 5b |
| Ich | **6a** | Ausführlichere Erklärung der lokalen Speicherung aus 6b |

**Meine stärkste Empfehlung:** Die Etappenspur sollte das wiedererkennbare Gestaltungsmittel von Etavo werden – nicht eine bestimmte Kartenform, nicht eine möglichst auffällige Markenfarbe und schon gar nicht ein dekoratives Maskottchen.

Sie macht auf dem Start die heutige Aufgabe sichtbar, erklärt im Lernkasten die Methode und führt im Profil zum Prüfungstermin. Damit hat sie auf jedem dieser Bildschirme einen anderen, inhaltlich begründeten Zweck.

Das ist der entscheidende Unterschied zwischen einer bloß hübschen Oberfläche und einer eigenständigen Produktgestaltung.
