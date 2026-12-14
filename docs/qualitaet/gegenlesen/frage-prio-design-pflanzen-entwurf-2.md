# Gegenlesen: frage-prio-design-pflanzen-entwurf-2

Stand: 2026-12-14 22:40 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-pflanzen-entwurf-2-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-pflanzen-soll.md · geschätzte Kosten: 1.09 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Drei eigene Grundstile

**Mein Favorit ist A – „Feinblick“.** Sepalio sollte nicht wie eine schönere Sammlung von Pflanzenfotos aussehen, sondern wie ein außergewöhnlich gutes Werkzeug zum genauen Hinsehen. Die Pflanzen liefern die Farbe, die Oberfläche liefert die Ordnung.

### 1.1 Bewertungsgrundlage

| Kennzeichnung | Bedeutung |
|---|---|
| **Sicher** | Aus dem vorgelegten Auftrag beziehungsweise dem SOLL ableitbar oder unmittelbar am Entwurf überprüfbar. |
| **Gedächtnis** | Fachwissen ohne aktuelle externe Quellenprüfung. |
| **Einschätzung** | Meine gestalterische oder wirtschaftliche Beurteilung, keine gemessene Wirkung. |

**Sicher:** Der jüngere Gestaltungsstandard schlägt die älteren Herbar-, Etiketten- und Menüvorschläge. Ich übernehme deren sinnvolle Funktionen, nicht deren Formgebung.

**Einschränkung:** Mir liegen keine aktuellen Originalbildschirme von PictureThis vor. Die Abgrenzung erfolgt gegen das beschriebene Konkurrenzmuster, nicht gegen eine von mir überprüfte aktuelle App-Version. Einen bestandenen visuellen Konkurrenzvergleich würde ich deshalb noch nicht bescheinigen.

Da die sechs Aufbau-Punkte nicht einzeln definiert sind, verwende ich für den Vergleich: **Einstieg, Bildanteil, Informationsreihenfolge, Gruppierung, visuelle Führung und Platzierung der Hauptaktion.**

### 1.2 Die drei Richtungen

| | A · Feinblick | B · Lichtraum | C · Kontur |
|---|---|---|---|
| Inspiration | Eine moderne Makro-Kamera, die genau das eine übersehene Detail sichtbar macht. | Eine ruhige, hochwertig gesetzte Gesundheits-App, die komplexe Informationen durch Weißraum verständlich macht. | Ein präzises digitales Messinstrument, dessen Linien, Skalen und Ausschnitte zusammengehören. |
| Schriftpaar | SF Pro Display / SF Pro Text, Zahlen SF Pro Rounded | Plus Jakarta Sans / Inter | Manrope / Inter, Zahlen Manrope |
| Grundfläche | Weiß | Kühles Hellgrau | Weiß |
| Raumaufteilung | Freie Abschnitte, punktuelle Karten | Wenige großzügige, weiße Flächen | Zeilen, schmale Spalten, feine Trennlinien |
| Bildsprache | Einzelne Pflanzen und vergrößerte Details | Ruhige, größere Ausschnitte | Kleine präzise Ausschnitte mit Bezugslinien |
| Wiedererkennung | Nummerierte Detailpunkte und dreiteilige Sicherheitsskala | Violette Zwischenflächen und charakteristische Rundungen | Offene Messskalen und versetzte Linien |
| Stärke | Eigenständigkeit und Verständlichkeit | Zugänglichkeit und Pflegekomfort | Diagnose und Werkzeuge |
| Risiko | Zu viele Anmerkungen machen das Bild unruhig | Kann wie eine beliebige hochwertige Wellness-App wirken | Kann technisch und etwas kühl wirken |
| Meine Bewertung, geschätzt | **9/10** | **8/10** | **8/10** |

#### A · Feinblick — Favorit

```css
:root, .feinblick {
  --bg: #FFFFFF;
  --card: #FFFFFF;
  --ink: #191921;
  --sub: #6B7280;
  --line: #ECEDF0;
  --hair: #DCDDE5;
  --ac: #6A4BE0;
  --onac: #FFFFFF;
  --ac2: #5133B8;
  --warn: #AD3D16;
  --ok: #5133B8;
  --tint: #F0ECFD;
  --radius: 20px;
  --rule: 1px solid var(--line);
  --font: -apple-system, BlinkMacSystemFont, "SF Pro Text", Inter, sans-serif;
  --font-head: "SF Pro Display", -apple-system, Inter, sans-serif;
  --font-num: "SF Pro Rounded", ui-rounded, -apple-system, sans-serif;
}
```

#### B · Lichtraum

```css
.lichtraum {
  --bg: #F6F7F9;
  --card: #FFFFFF;
  --ink: #22212C;
  --sub: #6B7280;
  --line: #ECEDF0;
  --hair: #DCE0E8;
  --ac: #7152DC;
  --onac: #FFFFFF;
  --ac2: #5235B3;
  --warn: #AC3917;
  --ok: #5235B3;
  --tint: #F0ECFD;
  --radius: 24px;
  --rule: 1px solid var(--line);
  --font: Inter, -apple-system, sans-serif;
  --font-head: "Plus Jakarta Sans", -apple-system, sans-serif;
  --font-num: "Plus Jakarta Sans", ui-rounded, sans-serif;
}
```

#### C · Kontur

```css
.kontur {
  --bg: #FFFFFF;
  --card: #FAFAFB;
  --ink: #171821;
  --sub: #6B7280;
  --line: #ECEDF0;
  --hair: #D9DCE6;
  --ac: #6044D2;
  --onac: #FFFFFF;
  --ac2: #4831A5;
  --warn: #B13D18;
  --ok: #4831A5;
  --tint: #F0ECFD;
  --radius: 16px;
  --rule: 1px solid var(--line);
  --font: Inter, -apple-system, sans-serif;
  --font-head: Manrope, -apple-system, sans-serif;
  --font-num: Manrope, ui-rounded, sans-serif;
}
```

### 1.3 Gemeinsame Variablen für die folgenden HTML-Entwürfe

Die drei Stile sind austauschbar. Für die Vorschau genügt der `:root`-Block von Feinblick zusammen mit diesem Zusatz. Es werden keine externen Schrift- oder Bilddateien benötigt.

```css
:root {
  --pill: 999px;
  --small-radius: 16px;
  --soft: #F6F7F9;
  --warn-bg: #FFF3ED;
  --leaf: #397957;
  --leaf-light: #6BA277;
  --leaf-dark: #23583D;
  --vein: #BCD6AE;
  --photo: #F1F3F6;
  --damage: #B79668;
}
```

`--leaf`, `--leaf-light`, `--leaf-dark`, `--vein` und `--damage` werden ausschließlich innerhalb der botanischen Illustrationen verwendet. `--ok` ist absichtlich kein Grün. Eine erfolgreiche Bestimmung braucht keine grüne Markenfarbe.

### 1.4 Die eigenständige Formensprache von Feinblick

| Element | Festlegung |
|---|---|
| Sicherheitsanzeige | Drei kurze waagerechte Striche, stets zusammen mit einem ausgeschriebenen Urteil. Keine erfundenen Prozentwerte. |
| Detailpunkt | Kleine violette Zahl unmittelbar am Pflanzenmerkmal, mit feiner Verbindungslinie. |
| Gießstreifen | Sieben Tagespositionen, geplante Termine auf einer gemeinsamen Grundlinie; keine sieben Karten. |
| Hauptaktion | Eine gefüllte Pille, 48–52 px hoch. |
| Kamera im Menü | Eigene feine Kamerakontur, mittig, ohne übergroßen herausstehenden Kreis. |
| Schrift | Titel 26–32 px, Inhalt 15–17 px, ergänzende Angaben 13–14 px, Messwerte bis 56 px. |
| Giftstatus | Text vor Farbe; Orange nur für tatsächliche Warnungen. Fehlende Daten werden nicht als Entwarnung dargestellt. |
| Bewegung | Später: Detailpunkt und zugehörige Textzeile gemeinsam hervorheben. Keine dekorativen Daueranimationen. |

**Mein Widerspruch zum älteren Vorschlag:** Eine Herbar-Nummer ist noch kein Kundennutzen. Ein nachvollziehbares Pflanzenmerkmal ist einer. Ich würde das Entwicklungsbudget zuerst in die richtige Positionierung der Merkmale im Foto investieren, nicht in eine aufwendige Belegverwaltung.

## 2. Vierzehn statische HTML-Entwürfe im Stil Feinblick

**Hinweise zur Darstellung:**

- Jeder Block ist ein eigenständiger Smartphone-Rahmen mit 390 × 844 px.
- Die oberen 48–52 px bleiben für die Systemanzeige frei. Die Menüleiste steht fest; längere Inhalte sind innerhalb des Rahmens scrollbar.
- Die eingebetteten SVG-Pflanzen sind selbst gezeichnete Vorschauillustrationen anstelle externer Fotos. Im Produkt gehören dort das tatsächliche Nutzerfoto und dessen Detailausschnitte hin.
- Die Zeitpunkte, Messwerte, Bestimmungsstufen und Pflegeverläufe sind **Beispieldaten**, keine Messergebnisse.
- **Gedächtnis:** GIZ Bonn und ASPCA sind sachlich naheliegende Quellen für die dargestellten Efeu-Warnungen. Die konkreten Datensätze, Artenzuordnungen und Quellenverweise müssen vor Freigabe einzeln geprüft werden. Die Entwürfe ersetzen diese Prüfung nicht.

### 1-a Der zweite Blick: Statt einer bildfüllenden Kamera-Startseite führen ein kommentierter Pflanzenausschnitt, eine ruhige Wochenlinie und eine separate Bestimmungsaktion durch den Tag.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:52px 24px 102px;overflow:auto;font-size:15px;line-height:1.4">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <div style="font:600 30px var(--font-head);letter-spacing:-1px">Sepalio</div>
      <span style="color:var(--sub);font-size:14px">Mo, 14. Dezember</span>
    </div>
    <div style="margin-top:28px;color:var(--sub);font-size:14px">Zuletzt bestimmt</div>
    <div style="position:relative;height:180px;margin-top:8px;background:var(--soft);border-radius:var(--radius);overflow:hidden">
      <svg viewBox="0 0 174 180" width="174" height="180" style="position:absolute;right:0;top:0">
        <path d="M73 176Q76 123 96 90" fill="none" stroke="var(--leaf-dark)" stroke-width="5"/>
        <path d="M92 135Q35 130 17 84L42 86Q15 63 20 35L62 55Q58 16 93 5Q122 22 123 54L153 31Q170 71 141 90L165 84Q146 134 92 135" fill="var(--leaf)"/>
        <path d="M92 135L93 6M92 112L21 36M93 104L152 32M92 127L164 84M91 128L17 84" fill="none" stroke="var(--vein)" stroke-width="2"/>
        <path d="M118 59L143 43M52 82L32 66" fill="none" stroke="var(--ac)" stroke-width="1.5"/>
        <circle cx="145" cy="40" r="11" fill="var(--ac)"/>
        <circle cx="31" cy="64" r="11" fill="var(--ac)"/>
        <g fill="var(--onac)" text-anchor="middle" style="font:600 12px var(--font-num)"><text x="145" y="44">1</text><text x="31" y="68">2</text></g>
      </svg>
      <div style="position:relative;padding:22px 18px">
        <div style="font:600 27px var(--font-head)">Efeu</div>
        <div style="color:var(--sub);font-style:italic;font-size:14px">Hedera helix</div>
        <div style="display:flex;gap:4px;margin-top:20px">
          <i style="width:16px;height:4px;background:var(--ac);border-radius:var(--pill)"></i><i style="width:16px;height:4px;background:var(--ac);border-radius:var(--pill)"></i><i style="width:16px;height:4px;background:var(--ac);border-radius:var(--pill)"></i>
        </div>
        <div style="margin-top:6px;font-size:13px;color:var(--ac2)">Hohe Sicherheit</div>
        <div style="margin-top:16px;font-weight:600">2 Merkmale ›</div>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:28px">
      <span style="font:600 21px var(--font-head)">Heute gießen?</span>
      <span style="color:var(--ac);font-size:14px">Zum Garten ›</span>
    </div>
    <div style="margin-top:6px">Prüfen Sie die Erde beim Fensterblatt.</div>
    <div style="display:flex;justify-content:space-between;align-items:center;text-align:center;margin:18px 0 22px;font-size:13px;color:var(--sub)">
      <div style="background:var(--tint);color:var(--ac2);padding:7px 9px;border-radius:var(--small-radius)">Mo<br><b>14</b><br>●</div>
      <div>Di<br>15<br>·</div><div>Mi<br>16<br>·</div><div>Do<br>17<br><span style="color:var(--ac)">●</span></div><div>Fr<br>18<br>·</div><div>Sa<br>19<br><span style="color:var(--ac)">●</span></div><div>So<br>20<br>·</div>
    </div>
    <div style="border-top:var(--rule);padding-top:18px">
      <div style="font-weight:600">Im Dezember</div>
      <div style="color:var(--sub);margin-top:5px">Weniger Tageslicht, weniger Wachstum: Prüfen Sie die Erde vor dem Gießen.</div>
    </div>
    <div style="margin-top:24px;background:var(--ac);color:var(--onac);text-align:center;padding:15px;border-radius:var(--pill);font-weight:600">Pflanze bestimmen</div>
  </main>
  <nav style="position:absolute;inset:auto 18px 24px;height:66px;border-top:var(--rule);display:flex;align-items:center;justify-content:space-between;font-size:12px;color:var(--sub)">
    <b style="color:var(--ac)">Entdecken</b><span>Diagnose</span><span style="text-align:center;color:var(--ink)"><svg width="25" height="22" viewBox="0 0 26 22" style="fill:none;stroke:var(--ac);stroke-width:1.6"><path d="M3 6H7L9 3H17L19 6H23Q25 6 25 9V18Q25 20 22 20H4Q1 20 1 18V9Q1 6 3 6Z"/><circle cx="13" cy="13" r="4.5"/></svg><br>Bestimmen</span><span>Mein Garten</span><span>Profil</span>
  </nav>
</div>
```

### 1-b Heute im Garten: Der Start priorisiert eine konkrete Pflegeaufgabe, integriert die Kamera als kompakte Textaktion und zeigt die letzte Bestimmung erst nach dem Wochenverlauf.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:52px 24px 102px;overflow:auto;font-size:15px;line-height:1.4">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <span style="font:600 28px var(--font-head);letter-spacing:-1px">Entdecken</span>
      <span style="color:var(--ac);font-weight:600">Sepalio</span>
    </div>
    <div style="margin-top:27px;color:var(--sub)">Montag, 14. Dezember</div>
    <div style="font:600 29px/1.15 var(--font-head);letter-spacing:-.8px;margin-top:7px">Das Fensterblatt<br>braucht einen Blick.</div>
    <div style="margin-top:12px;color:var(--sub)">Ist die obere Erdschicht trocken?<br>Dann können Sie heute gießen.</div>
    <div style="margin-top:19px;display:grid;grid-template-columns:repeat(7,1fr);text-align:center;font-size:13px;color:var(--sub)">
      <b style="color:var(--ac)">Mo</b><span>Di</span><span>Mi</span><span>Do</span><span>Fr</span><span>Sa</span><span>So</span>
    </div>
    <svg viewBox="0 0 342 34" width="100%" height="34">
      <path d="M24 17H318" stroke="var(--hair)" stroke-width="1.5"/>
      <g fill="var(--hair)"><circle cx="73" cy="17" r="3"/><circle cx="122" cy="17" r="3"/><circle cx="220" cy="17" r="3"/><circle cx="318" cy="17" r="3"/></g>
      <circle cx="24" cy="17" r="12" fill="var(--tint)"/>
      <g fill="var(--ac)"><circle cx="24" cy="17" r="5"/><circle cx="171" cy="17" r="4"/><circle cx="269" cy="17" r="4"/></g>
    </svg>
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:14px">
      <span style="color:var(--sub)">3 Gießtermine diese Woche</span><span style="color:var(--ac);font-weight:600">Öffnen ›</span>
    </div>
    <div style="background:var(--ac);color:var(--onac);text-align:center;margin:26px 0;padding:15px;border-radius:var(--pill);font-weight:600">Neue Pflanze bestimmen</div>
    <div style="border-top:var(--rule);padding-top:20px;font-weight:600;font-size:18px">Ihr letzter Fund</div>
    <div style="display:flex;gap:16px;align-items:center;margin-top:12px">
      <svg width="104" height="104" viewBox="0 0 104 104" style="background:var(--photo);border-radius:var(--small-radius)">
        <path d="M15 88Q-1 49 36 19Q55 4 90 12Q99 48 66 77Q41 97 15 88" fill="var(--leaf-light)"/>
        <path d="M6 98L87 15M26 79L16 49M39 65L32 27M52 52L50 16M27 78L60 81M39 65L78 67M53 50L90 47" fill="none" stroke="var(--vein)" stroke-width="1.8"/>
        <circle cx="73" cy="28" r="11" fill="var(--ac)"/>
        <text x="73" y="32" fill="var(--onac)" text-anchor="middle" style="font:600 12px var(--font-num)">1</text>
      </svg>
      <div style="flex:1">
        <div style="font:600 21px var(--font-head)">Rotbuche</div>
        <div style="font-size:14px;color:var(--sub);font-style:italic">Fagus sylvatica</div>
        <div style="display:flex;gap:4px;margin:10px 0 5px">
          <i style="width:18px;height:4px;background:var(--ac);border-radius:var(--pill)"></i><i style="width:18px;height:4px;background:var(--ac);border-radius:var(--pill)"></i><i style="width:18px;height:4px;background:var(--hair);border-radius:var(--pill)"></i>
        </div>
        <div style="font-size:13px;color:var(--ac2)">Mittlere Sicherheit</div>
      </div>
      <span style="color:var(--sub)">›</span>
    </div>
    <div style="margin-top:23px;border-top:var(--rule);padding-top:16px">
      <b>Winterpflege</b>
      <div style="margin-top:5px;color:var(--sub)">Halten Sie empfindliche Blätter von kalten Fensterscheiben fern.</div>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 18px 24px;height:66px;border-top:var(--rule);display:flex;align-items:center;justify-content:space-between;font-size:12px;color:var(--sub)">
    <b style="color:var(--ac)">Entdecken</b><span>Diagnose</span><span style="text-align:center;color:var(--ink)"><svg width="25" height="22" viewBox="0 0 26 22" style="fill:none;stroke:var(--ac);stroke-width:1.6"><path d="M3 6H7L9 3H17L19 6H23Q25 6 25 9V18Q25 20 22 20H4Q1 20 1 18V9Q1 6 3 6Z"/><circle cx="13" cy="13" r="4.5"/></svg><br>Bestimmen</span><span>Mein Garten</span><span>Profil</span>
  </nav>
</div>
```

### 2-a Sichtbarer Beweis: Giftstatus vor Foto, direkt nummerierte Blattmerkmale und überprüfbare Doppelgänger ersetzen die dominante Ergebnisfotokarte mit bloßer Artbezeichnung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:48px 24px 102px;overflow:auto;font-size:15px;line-height:1.4">
    <div style="display:flex;justify-content:space-between;align-items:center"><span style="color:var(--ac)">‹ Zurück</span><b>Bestimmung</b><span style="color:var(--sub)">Teilen</span></div>
    <div style="background:var(--warn-bg);border-radius:var(--small-radius);padding:12px 14px;margin-top:16px;font-size:13px">
      <div style="font-weight:600;color:var(--warn);font-size:15px">Giftig für Kind, Hund und Katze</div>
      <div style="margin-top:4px">Bei Aufnahme: Giftnotruf bzw. Tierarzt.</div>
      <div style="margin-top:4px;color:var(--warn)">GIZ Bonn · ASPCA · Quellen ansehen ›</div>
    </div>
    <div style="margin-top:18px;font:600 29px var(--font-head);letter-spacing:-.6px">Gemeiner Efeu</div>
    <div style="display:flex;align-items:center;justify-content:space-between">
      <i style="color:var(--sub)">Hedera helix</i>
      <div style="display:flex;align-items:center;gap:4px;color:var(--ac2);font-size:13px">
        <i style="width:13px;height:4px;background:var(--ac);border-radius:var(--pill)"></i><i style="width:13px;height:4px;background:var(--ac);border-radius:var(--pill)"></i><i style="width:13px;height:4px;background:var(--ac);border-radius:var(--pill)"></i><span style="margin-left:3px">Hoch</span>
      </div>
    </div>
    <svg viewBox="0 0 342 196" width="100%" height="196" style="display:block;margin-top:15px;border-radius:var(--radius);background:var(--photo)">
      <path d="M151 200Q152 173 172 142" fill="none" stroke="var(--leaf-dark)" stroke-width="6"/>
      <path d="M171 157Q109 174 48 116L94 108Q61 84 58 31L130 62Q140 20 171 5Q207 29 219 65L289 32Q282 88 248 109L298 116Q237 166 171 157" fill="var(--leaf)"/>
      <path d="M171 157L171 6L131 65L59 32L96 107L49 116Q114 165 171 157" fill="var(--leaf-light)"/>
      <path d="M171 157V8M171 157L59 33M171 157L288 33M171 157L49 116M171 157L297 116M169 104L145 86M190 135L234 137" fill="none" stroke="var(--vein)" stroke-width="2.5"/>
      <path d="M219 65L250 19H275M131 113L85 149H56" fill="none" stroke="var(--ac)" stroke-width="1.6"/>
      <g fill="var(--ac)"><circle cx="280" cy="19" r="13"/><circle cx="48" cy="149" r="13"/></g>
      <g fill="var(--onac)" text-anchor="middle" style="font:600 14px var(--font-num)"><text x="280" y="24">1</text><text x="48" y="154">2</text></g>
      <text x="326" y="181" text-anchor="end" fill="var(--sub)" style="font:13px var(--font)">1 von 2</text>
    </svg>
    <div style="margin-top:19px;font:600 20px var(--font-head)">Erkannt an</div>
    <div style="display:flex;gap:12px;margin-top:10px"><b style="color:var(--ac)">1</b><span>Fünf deutlich ausgeprägte Blattlappen.</span></div>
    <div style="display:flex;gap:12px;margin-top:8px"><b style="color:var(--ac)">2</b><span>Helle Adern strahlen vom Blattstiel aus.</span></div>
    <div style="margin:20px 0;background:var(--ac);color:var(--onac);text-align:center;padding:15px;border-radius:var(--pill);font-weight:600">In meinem Garten speichern</div>
    <div style="border-top:var(--rule);padding-top:20px;font:600 20px var(--font-head)">Nicht verwechseln mit</div>
    <div style="margin-top:14px"><b>Dreispitzige Jungfernrebe</b><br><span style="color:var(--sub)">Meist gezähnter statt glatter Blattrand.</span></div>
    <div style="margin-top:14px"><b>Efeutute</b><br><span style="color:var(--sub)">Junge Blätter sind herzförmig und ungelappt.</span></div>
    <div style="margin-top:24px;border-top:var(--rule);padding-top:18px;font:600 20px var(--font-head)">Pflege auf einen Blick</div>
    <div style="line-height:2.1;margin:10px 0 24px">
      <div>Wasser · Mäßig feucht halten</div><div>Licht · Halbschatten</div><div>Boden · Durchlässig, humos</div><div>Temperatur · Eher kühl</div><div>Düngen · In der Wachstumszeit</div>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 18px 24px;height:66px;border-top:var(--rule);display:flex;align-items:center;justify-content:space-between;font-size:12px;color:var(--sub)">
    <span>Entdecken</span><span>Diagnose</span><b style="text-align:center;color:var(--ac)"><svg width="25" height="22" viewBox="0 0 26 22" style="fill:none;stroke:var(--ac);stroke-width:1.6"><path d="M3 6H7L9 3H17L19 6H23Q25 6 25 9V18Q25 20 22 20H4Q1 20 1 18V9Q1 6 3 6Z"/><circle cx="13" cy="13" r="4.5"/></svg><br>Bestimmen</b><span>Mein Garten</span><span>Profil</span>
  </nav>
</div>
```

### 2-b Sicherheit zuerst: Eine zurückhaltende Kandidatenansicht, getrennte Risikohinweise und der gezielte Wunsch nach einem weiteren Foto machen Unsicherheit zum zentralen Ergebnis.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:48px 24px 102px;overflow:auto;font-size:15px;line-height:1.4">
    <div style="display:flex;justify-content:space-between"><span style="color:var(--ac)">‹ Fotos</span><b>Bestimmung</b><span style="color:var(--sub)">1 von 4</span></div>
    <div style="margin-top:18px;border-top:var(--rule);border-bottom:var(--rule);padding:12px 0">
      <div style="color:var(--warn);font-weight:600">Giftigkeit nicht sicher auszuschließen</div>
      <div style="margin-top:6px;font-size:14px">Kind · Hund · Katze: Kontakt vermeiden.</div>
      <div style="font-size:13px;margin-top:5px;color:var(--sub)">Verdacht auf Efeu · GIZ Bonn / ASPCA ›</div>
      <div style="font-size:13px;margin-top:4px">Bei Aufnahme: Giftnotruf oder Tierarzt.</div>
    </div>
    <div style="display:flex;gap:5px;align-items:center;margin-top:22px;color:var(--ac2);font-size:14px">
      <i style="width:24px;height:5px;background:var(--ac);border-radius:var(--pill)"></i><i style="width:24px;height:5px;background:var(--hair);border-radius:var(--pill)"></i><i style="width:24px;height:5px;background:var(--hair);border-radius:var(--pill)"></i>
      <span style="margin-left:6px">Geringe Sicherheit</span>
    </div>
    <div style="font:600 29px/1.17 var(--font-head);letter-spacing:-.6px;margin-top:10px">Noch nicht<br>eindeutig erkennbar.</div>
    <div style="color:var(--sub);margin-top:10px">Bitte fotografieren Sie die Blattunterseite und den Ansatz des Blattstiels.</div>
    <div style="display:flex;align-items:center;gap:16px;margin-top:18px">
      <svg viewBox="0 0 136 148" width="136" height="148" style="flex-shrink:0;border-radius:var(--radius);background:var(--photo)">
        <path d="M72 148L77 112" stroke="var(--leaf-dark)" stroke-width="5"/>
        <path d="M77 120Q13 121-13 76L15 60L-7 11L54 33L78-20L112 36L151 14L130 89Z" fill="var(--leaf)"/>
        <path d="M77 120L78 0M77 120L2 20M77 120L130 43M77 120L0 82" fill="none" stroke="var(--vein)" stroke-width="2"/>
        <path d="M75 119L103 132M42 72L17 57" fill="none" stroke="var(--ac)" stroke-width="1.5"/>
        <circle cx="108" cy="131" r="11" fill="var(--ac)"/><circle cx="16" cy="55" r="11" fill="var(--ac)"/>
        <g fill="var(--onac)" text-anchor="middle" style="font:600 12px var(--font-num)"><text x="108" y="135">1</text><text x="16" y="59">2</text></g>
      </svg>
      <div>
        <div style="font-weight:600">Bisher sichtbar</div>
        <div style="margin-top:12px;font-size:14px"><b style="color:var(--ac)">1</b> Blattansatz nur teilweise sichtbar</div>
        <div style="margin-top:10px;font-size:14px"><b style="color:var(--ac)">2</b> Helle, verzweigte Adern</div>
      </div>
    </div>
    <div style="margin-top:20px;background:var(--ac);color:var(--onac);padding:15px;text-align:center;font-weight:600;border-radius:var(--pill)">Weiteres Foto aufnehmen</div>
    <div style="margin-top:24px;border-top:var(--rule);padding-top:16px;font:600 19px var(--font-head)">Mögliche Arten</div>
    <div style="margin-top:12px"><b>Gemeiner Efeu?</b><br><i style="color:var(--sub)">Hedera helix</i></div>
    <div style="margin-top:14px">Auch möglich: <b>Jungfernrebe</b><br><span style="color:var(--sub)">Prüfen Sie den Blattrand auf Zähnchen.</span></div>
    <div style="margin-top:14px">Auch möglich: <b>Efeutute</b><br><span style="color:var(--sub)">Vergleichen Sie die Form des ganzen Blatts.</span></div>
    <div style="margin-top:22px;padding-top:16px;border-top:var(--rule);font-weight:600">Pflege-Steckbrief</div>
    <div style="color:var(--sub);margin-top:6px">Wasser, Licht, Boden, Temperatur und Dünger lassen sich erst nach einer verlässlicheren Bestimmung zuordnen.</div>
    <div style="color:var(--ac);font-weight:600;margin:20px 0">Als unbestimmte Pflanze speichern</div>
  </main>
  <nav style="position:absolute;inset:auto 18px 24px;height:66px;border-top:var(--rule);display:flex;align-items:center;justify-content:space-between;font-size:12px;color:var(--sub)">
    <span>Entdecken</span><span>Diagnose</span><b style="text-align:center;color:var(--ac)"><svg width="25" height="22" viewBox="0 0 26 22" style="fill:none;stroke:var(--ac);stroke-width:1.6"><path d="M3 6H7L9 3H17L19 6H23Q25 6 25 9V18Q25 20 22 20H4Q1 20 1 18V9Q1 6 3 6Z"/><circle cx="13" cy="13" r="4.5"/></svg><br>Bestimmen</b><span>Mein Garten</span><span>Profil</span>
  </nav>
</div>
```

**Wichtig:** 2-b ist bewusst kein gewöhnliches Ergebnis mit ausgegrautem Namen. Eine geringe Sicherheit muss die primäre Handlung ändern. Ein unzuverlässiges Ergebnis mit großem „Speichern“-Knopf wäre ein Produktfehler.

### 3-a Erst helfen: Eine einzelne Sofortmaßnahme, ein annotierter Schadensausschnitt und ein datierter Kontrolltermin strukturieren die Diagnose statt einer Sammlung gleichrangiger Ratgeberkarten.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:50px 24px 102px;overflow:auto;font-size:15px;line-height:1.4">
    <div style="display:flex;justify-content:space-between;align-items:center"><span style="color:var(--ac)">‹ Diagnose</span><span style="color:var(--sub)">3 Fotos · 14. Dez.</span></div>
    <div style="margin-top:24px;color:var(--sub)">Fensterblatt · Wohnzimmer</div>
    <div style="font:600 29px var(--font-head);letter-spacing:-.6px;margin-top:5px">Spinnmilben?</div>
    <div style="display:flex;gap:5px;align-items:center;margin-top:10px;font-size:14px;color:var(--ac2)">
      <i style="height:4px;width:22px;background:var(--ac);border-radius:var(--pill)"></i><i style="height:4px;width:22px;background:var(--ac);border-radius:var(--pill)"></i><i style="height:4px;width:22px;background:var(--hair);border-radius:var(--pill)"></i>
      <span style="margin-left:4px">Mittlere Wahrscheinlichkeit</span>
    </div>
    <div style="background:var(--tint);padding:18px 20px;border-radius:var(--radius);margin-top:20px">
      <div style="font-size:14px;color:var(--ac2);font-weight:600">Das hilft jetzt</div>
      <div style="font:600 20px/1.25 var(--font-head);margin-top:6px">Stellen Sie die Pflanze zunächst getrennt von den anderen auf.</div>
    </div>
    <div style="display:flex;gap:16px;margin-top:20px;align-items:center">
      <svg width="112" height="103" viewBox="0 0 112 103" style="flex-shrink:0;background:var(--photo);border-radius:var(--small-radius)">
        <path d="M-4 103V24Q46-12 112 10V84Q39 120-4 103" fill="var(--leaf)"/>
        <path d="M0 93L112 9M31 70L22 26M56 53L50 6M36 65L91 80M72 39L110 53" stroke="var(--vein)" stroke-width="2" fill="none"/>
        <g fill="var(--vein)"><circle cx="36" cy="31" r="2"/><circle cx="41" cy="37" r="2"/><circle cx="49" cy="28" r="2"/><circle cx="61" cy="33" r="2"/><circle cx="53" cy="41" r="2"/><circle cx="70" cy="28" r="2"/></g>
        <circle cx="48" cy="34" r="21" stroke="var(--onac)" stroke-width="1.5" fill="none"/>
        <path d="M66 25L86 15" stroke="var(--onac)" stroke-width="1.5"/>
        <circle cx="92" cy="15" r="11" fill="var(--ac)"/>
        <text x="92" y="19" text-anchor="middle" fill="var(--onac)" style="font:600 12px var(--font-num)">1</text>
      </svg>
      <div><b>Darauf kommt es an</b><div style="color:var(--sub);margin-top:5px;font-size:14px">Helle Sprenkel auf dem Blatt. Prüfen Sie die Unterseite auf feine Gespinste.</div></div>
    </div>
    <div style="font:600 20px var(--font-head);margin-top:24px">Die nächsten drei Schritte</div>
    <div style="display:flex;gap:15px;margin-top:14px"><b style="color:var(--ac)">1</b><span>Andere Pflanzen auf ähnliche Spuren prüfen.</span></div>
    <div style="display:flex;gap:15px;margin-top:13px"><b style="color:var(--ac)">2</b><span>Blattunterseiten mit einer Lupe ansehen.</span></div>
    <div style="display:flex;gap:15px;margin-top:13px"><b style="color:var(--ac)">3</b><span>Bei bestätigtem Befall die Blätter vorsichtig abduschen.</span></div>
    <div style="background:var(--ac);color:var(--onac);font-weight:600;text-align:center;padding:15px;border-radius:var(--pill);margin:22px 0">Nachkontrolle am 18. Dez. planen</div>
    <div style="border-top:var(--rule);padding:18px 0"><b>Was noch infrage kommt</b><div style="margin-top:7px;color:var(--sub)">Thripse: silbrige Stellen und dunkle Punkte prüfen. Trockene Luft allein erklärt die Sprenkel nicht zuverlässig.</div></div>
  </main>
  <nav style="position:absolute;inset:auto 18px 24px;height:66px;border-top:var(--rule);display:flex;align-items:center;justify-content:space-between;font-size:12px;color:var(--sub)">
    <span>Entdecken</span><b style="color:var(--ac)">Diagnose</b><span style="text-align:center;color:var(--ink)"><svg width="25" height="22" viewBox="0 0 26 22" style="fill:none;stroke:var(--ac);stroke-width:1.6"><path d="M3 6H7L9 3H17L19 6H23Q25 6 25 9V18Q25 20 22 20H4Q1 20 1 18V9Q1 6 3 6Z"/><circle cx="13" cy="13" r="4.5"/></svg><br>Bestimmen</span><span>Mein Garten</span><span>Profil</span>
  </nav>
</div>
```

### 3-b Ursachenvergleich: Drei geordnete Verdachtsursachen mit konkreten Prüfhinweisen, eine schmale Bildreihe und ein gemeinsamer Handlungsplan ersetzen die einzelne scheinbar definitive Diagnose.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:50px 24px 102px;overflow:auto;font-size:15px;line-height:1.4">
    <div style="display:flex;justify-content:space-between"><span style="color:var(--ac)">‹ Zurück</span><span style="color:var(--sub)">Fensterblatt</span></div>
    <div style="font:600 28px/1.15 var(--font-head);letter-spacing:-.6px;margin-top:22px">Warum werden die<br>Blätter gelb?</div>
    <div style="display:flex;align-items:center;gap:8px;margin-top:18px">
      <svg width="76" height="70" viewBox="0 0 76 70" style="background:var(--photo);border-radius:var(--small-radius)">
        <path d="M35 68L32 29" stroke="var(--leaf-dark)" stroke-width="3"/>
        <path d="M31 41Q-4 48 8 12Q20 1 36 10Q65-4 71 25Q61 51 31 41" fill="var(--leaf)"/>
        <path d="M33 40L34 10M34 31L11 16M34 30L65 15" stroke="var(--vein)" fill="none"/>
      </svg>
      <svg width="76" height="70" viewBox="0 0 76 70" style="background:var(--photo);border-radius:var(--small-radius)">
        <path d="M-12 66Q5-4 72 2Q86 75-12 66" fill="var(--leaf-light)"/>
        <path d="M25 55Q31 19 72 2Q79 55 25 55" fill="var(--damage)"/>
        <path d="M0 69L71 5M24 47L24 18M40 31L68 34" stroke="var(--vein)" stroke-width="2" fill="none"/>
      </svg>
      <svg width="76" height="70" viewBox="0 0 76 70" style="background:var(--photo);border-radius:var(--small-radius)">
        <path d="M38 42L25 0M38 42L61 0" stroke="var(--leaf)" stroke-width="5"/>
        <ellipse cx="38" cy="42" rx="32" ry="15" fill="var(--damage)"/>
        <path d="M6 42L14 65H62L70 42Q38 65 6 42" fill="var(--hair)"/>
      </svg>
      <span style="font-size:13px;color:var(--sub);margin-left:6px">3 Fotos<br>14. Dez.</span>
    </div>
    <div style="margin-top:24px;display:flex;justify-content:space-between;align-items:baseline"><b style="font:600 20px var(--font-head)">Mögliche Ursachen</b><span style="font-size:13px;color:var(--sub)">Prüfen Sie</span></div>
    <div style="margin-top:12px;padding:15px 0;border-top:var(--rule)">
      <div style="display:flex;justify-content:space-between"><b><span style="color:var(--ac)">A</span>　Zu nasse Erde</b><span style="color:var(--ac2);font-size:13px">Wahrscheinlich</span></div>
      <div style="color:var(--sub);margin:6px 0 0 28px">Bleibt die Erde mehrere Tage nass? Steht Wasser im Übertopf?</div>
    </div>
    <div style="padding:14px 0;border-top:var(--rule)">
      <div style="display:flex;justify-content:space-between"><b><span style="color:var(--ac)">B</span>　Lichtmangel</b><span style="color:var(--sub);font-size:13px">Möglich</span></div>
      <div style="color:var(--sub);margin:6px 0 0 28px">Ist der neue Austrieb klein und blass?</div>
    </div>
    <div style="padding:14px 0;border-top:var(--rule)">
      <div style="display:flex;justify-content:space-between"><b><span style="color:var(--ac)">C</span>　Blattalterung</b><span style="color:var(--sub);font-size:13px">Möglich</span></div>
      <div style="color:var(--sub);margin:6px 0 0 28px">Betrifft es nur ein einzelnes altes Blatt?</div>
    </div>
    <div style="border-top:var(--rule);padding-top:17px">
      <div style="font:600 20px var(--font-head)">Bevor Sie wieder gießen</div>
      <div style="margin-top:10px;line-height:1.8"><span style="color:var(--ac)">1</span>　Erdfeuchte prüfen.<br><span style="color:var(--ac)">2</span>　Stehendes Wasser abgießen.<br><span style="color:var(--ac)">3</span>　Abflusslöcher kontrollieren.</div>
    </div>
    <div style="margin:20px 0;background:var(--ac);color:var(--onac);text-align:center;padding:15px;border-radius:var(--pill);font-weight:600">Kontrollfoto für 21. Dez. planen</div>
  </main>
  <nav style="position:absolute;inset:auto 18px 24px;height:66px;border-top:var(--rule);display:flex;align-items:center;justify-content:space-between;font-size:12px;color:var(--sub)">
    <span>Entdecken</span><b style="color:var(--ac)">Diagnose</b><span style="text-align:center;color:var(--ink)"><svg width="25" height="22" viewBox="0 0 26 22" style="fill:none;stroke:var(--ac);stroke-width:1.6"><path d="M3 6H7L9 3H17L19 6H23Q25 6 25 9V18Q25 20 22 20H4Q1 20 1 18V9Q1 6 3 6Z"/><circle cx="13" cy="13" r="4.5"/></svg><br>Bestimmen</span><span>Mein Garten</span><span>Profil</span>
  </nav>
</div>
```

### 4-a Die Gartenlinie: Ein gemeinsamer Gießstreifen, eine nach Fälligkeit geordnete Pflanzenliste und ein direkt zugänglicher Haushaltsfilter ersetzen das Fotokartenraster.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:52px 24px 102px;overflow:auto;font-size:15px;line-height:1.4">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <div style="font:600 29px var(--font-head);letter-spacing:-.7px">Mein Garten</div>
      <span style="color:var(--ac);font-size:14px">Bearbeiten</span>
    </div>
    <div style="margin-top:24px;display:flex;justify-content:space-between;align-items:center"><b>14. – 20. Dezember</b><span style="color:var(--ac);font-size:20px">‹　›</span></div>
    <div style="padding:15px 0 12px;display:grid;grid-template-columns:repeat(7,1fr);text-align:center;font-size:13px;color:var(--sub);line-height:1.8">
      <div style="background:var(--tint);color:var(--ac2);border-radius:var(--small-radius);padding:5px 0">Mo<br><b>14</b><br>●</div>
      <div style="padding-top:5px">Di<br>15<br>·</div><div style="padding-top:5px">Mi<br>16<br>·</div>
      <div style="padding-top:5px">Do<br>17<br><span style="color:var(--ac)">●</span></div>
      <div style="padding-top:5px">Fr<br>18<br>·</div><div style="padding-top:5px">Sa<br>19<br><span style="color:var(--ac)">●</span></div><div style="padding-top:5px">So<br>20<br>·</div>
    </div>
    <div style="color:var(--sub);font-size:13px">●　Geplante Prüfung der Erdfeuchte</div>
    <div style="display:flex;gap:19px;align-items:center;margin-top:24px;border-bottom:var(--rule);font-size:14px">
      <b style="color:var(--ac);border-bottom:2px solid var(--ac);padding-bottom:10px">Alle 3</b>
      <span style="padding-bottom:10px;color:var(--sub)">Heute</span>
      <span style="padding-bottom:10px;color:var(--sub)">Für meine Katze giftig</span>
    </div>
    <div style="display:flex;gap:14px;align-items:center;padding:18px 0;border-bottom:var(--rule)">
      <svg width="68" height="74" viewBox="0 0 68 74" style="background:var(--photo);border-radius:var(--small-radius)">
        <path d="M30 74L34 42" stroke="var(--leaf-dark)" stroke-width="3"/>
        <path d="M34 60Q-2 52 5 22L20 28L7 13Q25-2 34 13Q48-3 62 15L49 27L64 24Q69 49 34 60" fill="var(--leaf)"/>
        <path d="M34 59V12M34 40L10 17M34 40L57 16M34 52L10 36M34 52L59 35" stroke="var(--vein)" fill="none" stroke-width="1.6"/>
      </svg>
      <div style="flex:1"><div style="font:600 18px var(--font-head)">Fensterblatt</div><div style="color:var(--sub);font-size:13px;margin-top:3px">Wohnzimmer</div><div style="color:var(--ac2);font-size:14px;margin-top:5px">Heute · Erde prüfen</div></div><span style="color:var(--sub)">›</span>
    </div>
    <div style="display:flex;gap:14px;align-items:center;padding:18px 0;border-bottom:var(--rule)">
      <svg width="68" height="74" viewBox="0 0 68 74" style="background:var(--photo);border-radius:var(--small-radius)">
        <path d="M25 75L32 49" stroke="var(--leaf-dark)" stroke-width="3"/>
        <path d="M32 58L4 41L17 37L9 14L26 23L33 4L44 23L61 12L52 36L65 41Z" fill="var(--leaf)"/>
        <path d="M32 58L33 5M32 58L10 15M32 58L59 14M32 58L4 41M32 58L65 41" fill="none" stroke="var(--vein)" stroke-width="1.5"/>
      </svg>
      <div style="flex:1"><div style="font:600 18px var(--font-head)">Efeu</div><div style="font-size:13px;margin-top:3px;color:var(--warn)">Giftig für Ihre Katze</div><div style="margin-top:5px;color:var(--sub);font-size:14px">Do, 17. Dez. · Erde prüfen</div></div><span style="color:var(--sub)">›</span>
    </div>
    <div style="display:flex;gap:14px;align-items:center;padding:18px 0">
      <svg width="68" height="74" viewBox="0 0 68 74" style="background:var(--photo);border-radius:var(--small-radius)">
        <path d="M11 60Q5 10 59 8Q69 56 11 60" fill="var(--leaf-light)"/>
        <path d="M6 68L58 10M17 54L14 29M29 41L29 15M24 46L51 48M38 30L59 30" stroke="var(--vein)" fill="none" stroke-width="1.6"/>
      </svg>
      <div style="flex:1"><div style="font:600 18px var(--font-head)">Rotbuche</div><div style="font-size:13px;color:var(--sub);margin-top:3px">Jungbaum · Terrasse</div><div style="font-size:14px;color:var(--sub);margin-top:5px">Sa, 19. Dez. · Erde prüfen</div></div><span style="color:var(--sub)">›</span>
    </div>
    <div style="margin-top:12px;padding:15px;background:var(--ac);color:var(--onac);border-radius:var(--pill);text-align:center;font-weight:600">Heutige Pflege eintragen</div>
  </main>
  <nav style="position:absolute;inset:auto 18px 24px;height:66px;border-top:var(--rule);display:flex;align-items:center;justify-content:space-between;font-size:12px;color:var(--sub)">
    <span>Entdecken</span><span>Diagnose</span><span style="text-align:center;color:var(--ink)"><svg width="25" height="22" viewBox="0 0 26 22" style="fill:none;stroke:var(--ac);stroke-width:1.6"><path d="M3 6H7L9 3H17L19 6H23Q25 6 25 9V18Q25 20 22 20H4Q1 20 1 18V9Q1 6 3 6Z"/><circle cx="13" cy="13" r="4.5"/></svg><br>Bestimmen</span><b style="color:var(--ac)">Mein Garten</b><span>Profil</span>
  </nav>
</div>
```

### 4-b Pflegeagenda: Eine horizontale Terminlinie, ein großer heutiger Auftrag und anschließend nach Datum gruppierte Textzeilen machen aus der Pflanzensammlung eine Arbeitsliste.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:52px 24px 102px;overflow:auto;font-size:15px;line-height:1.4">
    <div style="font:600 29px var(--font-head);letter-spacing:-.7px">Mein Garten</div>
    <div style="margin-top:20px;display:flex;gap:28px;border-bottom:var(--rule)">
      <b style="padding-bottom:10px;color:var(--ac);border-bottom:2px solid var(--ac)">Pflegeplan</b><span style="color:var(--sub)">Pflanzen (3)</span><span style="color:var(--sub)">Verlauf</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:20px"><b>Diese Woche</b><span style="font-size:14px;color:var(--sub)">14. – 20. Dez.</span></div>
    <div style="margin-top:14px;display:grid;grid-template-columns:repeat(7,1fr);text-align:center;color:var(--sub);font-size:13px"><b style="color:var(--ac)">Mo</b><span>Di</span><span>Mi</span><span>Do</span><span>Fr</span><span>Sa</span><span>So</span></div>
    <svg viewBox="0 0 342 40" width="100%" height="40">
      <path d="M24 20H318" stroke="var(--hair)" stroke-width="1.5"/>
      <g stroke="var(--hair)" stroke-width="1.5"><path d="M73 16V24M122 16V24M220 16V24M318 16V24"/></g>
      <circle cx="24" cy="20" r="14" fill="var(--tint)"/>
      <g fill="var(--ac)"><circle cx="24" cy="20" r="5"/><circle cx="171" cy="20" r="5"/><circle cx="269" cy="20" r="5"/></g>
    </svg>
    <div style="border:var(--rule);border-radius:var(--radius);padding:20px;margin-top:10px">
      <div style="display:flex;justify-content:space-between;align-items:center"><b style="color:var(--ac2);font-size:14px">Heute · 9:00 Uhr</b><span style="color:var(--sub);font-size:13px">1 Aufgabe</span></div>
      <div style="font:600 25px var(--font-head);margin-top:13px">Fensterblatt</div>
      <div style="color:var(--sub);margin-top:6px">Erde prüfen. Ist sie noch feucht, verschieben Sie den Termin.</div>
      <div style="margin-top:18px;text-align:center;background:var(--ac);color:var(--onac);padding:14px;border-radius:var(--pill);font-weight:600">Pflege eintragen</div>
      <div style="margin-top:13px;text-align:center;font-size:14px;color:var(--ac)">Auf morgen verschieben</div>
    </div>
    <div style="font:600 20px var(--font-head);margin-top:25px">Als Nächstes</div>
    <div style="display:flex;gap:18px;align-items:center;padding:16px 0;border-bottom:var(--rule)">
      <div style="color:var(--sub);min-width:48px;font-size:13px">Do<br><b style="font:500 22px var(--font-num);color:var(--ink)">17.</b></div>
      <div style="flex:1"><b>Efeu</b><div style="color:var(--sub);font-size:14px;margin-top:4px">Erdfeuchte prüfen · 9:00 Uhr</div></div><span style="color:var(--sub)">›</span>
    </div>
    <div style="display:flex;gap:18px;align-items:center;padding:16px 0;border-bottom:var(--rule)">
      <div style="color:var(--sub);min-width:48px;font-size:13px">Sa<br><b style="font:500 22px var(--font-num);color:var(--ink)">19.</b></div>
      <div style="flex:1"><b>Rotbuche</b><div style="color:var(--sub);font-size:14px;margin-top:4px">Kübel kontrollieren · 11:00 Uhr</div></div><span style="color:var(--sub)">›</span>
    </div>
    <div style="display:flex;justify-content:space-between;padding:18px 0;color:var(--ac);font-size:14px"><span>Giftige Pflanzen für meine Katze</span><span>›</span></div>
  </main>
  <nav style="position:absolute;inset:auto 18px 24px;height:66px;border-top:var(--rule);display:flex;align-items:center;justify-content:space-between;font-size:12px;color:var(--sub)">
    <span>Entdecken</span><span>Diagnose</span><span style="text-align:center;color:var(--ink)"><svg width="25" height="22" viewBox="0 0 26 22" style="fill:none;stroke:var(--ac);stroke-width:1.6"><path d="M3 6H7L9 3H17L19 6H23Q25 6 25 9V18Q25 20 22 20H4Q1 20 1 18V9Q1 6 3 6Z"/><circle cx="13" cy="13" r="4.5"/></svg><br>Bestimmen</span><b style="color:var(--ac)">Mein Garten</b><span>Profil</span>
  </nav>
</div>
```

### 5-a Meine Pflanze: Ein kompakter Pflanzenkopf, eine konkrete nächste Pflegeentscheidung und ein chronologischer Verlauf ersetzen die großformatige Artpräsentation mit verstreuten Pflegemodulen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:50px 24px 102px;overflow:auto;font-size:15px;line-height:1.4">
    <div style="display:flex;justify-content:space-between;color:var(--ac)"><span>‹ Mein Garten</span><span>Bearbeiten</span></div>
    <div style="display:flex;align-items:center;gap:16px;margin-top:24px">
      <svg width="96" height="104" viewBox="0 0 96 104" style="background:var(--photo);border-radius:var(--radius)">
        <path d="M42 108L48 53" stroke="var(--leaf-dark)" stroke-width="4"/>
        <path d="M47 86Q4 78 5 40L27 48L7 29L14 12L36 30L26 6Q41 3 48 19Q67 1 81 10L65 31L91 20L86 44L66 52L92 49Q81 80 47 86" fill="var(--leaf)"/>
        <path d="M47 85L48 19M47 62L10 28M47 55L85 20M47 74L12 55M47 74L83 55" stroke="var(--vein)" stroke-width="2" fill="none"/>
        <g fill="var(--photo)"><ellipse cx="37" cy="44" rx="3" ry="7"/><ellipse cx="57" cy="38" rx="3" ry="7"/></g>
      </svg>
      <div style="flex:1"><div style="font:600 25px var(--font-head);letter-spacing:-.6px">Fensterblatt</div><i style="display:block;color:var(--sub);font-size:14px;margin-top:4px">Monstera deliciosa</i><div style="margin-top:10px">Wohnzimmer</div></div>
    </div>
    <div style="margin-top:15px;color:var(--warn);font-size:14px">Giftig für Ihre Katze · Hinweise ansehen ›</div>
    <div style="margin-top:23px;background:var(--soft);padding:19px;border-radius:var(--radius)">
      <div style="color:var(--ac2);font-size:14px;font-weight:600">Heute um 9:00 Uhr</div>
      <div style="font:600 21px var(--font-head);margin-top:7px">Zeit für die Fingerprobe</div>
      <div style="margin-top:7px;color:var(--sub)">Ist die obere Erdschicht trocken? Gießen Sie nur bei Bedarf.</div>
      <div style="background:var(--ac);color:var(--onac);text-align:center;padding:14px;border-radius:var(--pill);font-weight:600;margin-top:17px">Pflege eintragen</div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:24px"><div style="font:600 20px var(--font-head)">Pflegeplan</div><span style="color:var(--ac);font-size:14px">Anpassen</span></div>
    <div style="display:flex;justify-content:space-between;border-bottom:var(--rule);padding:14px 0"><span>Erdfeuchte prüfen</span><span style="color:var(--sub)">Alle 7 Tage</span></div>
    <div style="display:flex;justify-content:space-between;border-bottom:var(--rule);padding:14px 0"><span>Düngen</span><span style="color:var(--sub)">Winterpause</span></div>
    <div style="display:flex;justify-content:space-between;padding:14px 0"><span>Erinnerungen</span><span style="color:var(--ac)">Ein · 9:00 Uhr ›</span></div>
    <div style="font:600 20px var(--font-head);margin-top:15px">Verlauf</div>
    <div style="display:flex;gap:22px;margin-top:13px"><span style="color:var(--sub)">7. Dez.</span><span>Gegossen</span></div>
    <div style="display:flex;gap:22px;margin-top:13px"><span style="color:var(--sub)">1. Dez.</span><span>Neues Blatt fotografiert</span></div>
    <div style="margin:22px 0;color:var(--ac)">Standort mit dem Lichtmesser prüfen ›</div>
  </main>
  <nav style="position:absolute;inset:auto 18px 24px;height:66px;border-top:var(--rule);display:flex;align-items:center;justify-content:space-between;font-size:12px;color:var(--sub)">
    <span>Entdecken</span><span>Diagnose</span><span style="text-align:center;color:var(--ink)"><svg width="25" height="22" viewBox="0 0 26 22" style="fill:none;stroke:var(--ac);stroke-width:1.6"><path d="M3 6H7L9 3H17L19 6H23Q25 6 25 9V18Q25 20 22 20H4Q1 20 1 18V9Q1 6 3 6Z"/><circle cx="13" cy="13" r="4.5"/></svg><br>Bestimmen</span><b style="color:var(--ac)">Mein Garten</b><span>Profil</span>
  </nav>
</div>
```

### 5-b Wachstum verstehen: Eine fotografische Entwicklungsreihe, eine vertikale Ereignislinie und ein nachgeordneter Pflegeplan machen die eigene Pflanzengeschichte zum Einstieg.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:50px 24px 102px;overflow:auto;font-size:15px;line-height:1.4">
    <div style="display:flex;justify-content:space-between;color:var(--ac)"><span>‹ Garten</span><span>Bearbeiten</span></div>
    <div style="margin-top:22px;font:600 29px var(--font-head);letter-spacing:-.7px">Fensterblatt</div>
    <div style="color:var(--sub);margin-top:4px"><i>Monstera deliciosa</i> · Wohnzimmer</div>
    <div style="font-size:14px;color:var(--warn);margin-top:10px">Giftig für Katzen · Details ›</div>
    <div style="display:flex;gap:12px;margin-top:19px">
      <div style="flex:1">
        <svg viewBox="0 0 165 122" width="100%" height="122" style="display:block;background:var(--photo);border-radius:var(--radius)">
          <path d="M81 122L67 42M81 122L105 66" stroke="var(--leaf-dark)" stroke-width="4" fill="none"/>
          <path d="M66 78Q8 51 35 17Q50 4 67 21Q89 2 104 26L88 39L107 37Q104 65 66 78" fill="var(--leaf-light)"/>
          <path d="M105 89Q75 61 100 45Q113 34 139 54Q147 82 105 89" fill="var(--leaf)"/>
          <path d="M66 77L66 21M66 58L34 28M105 89L131 51" fill="none" stroke="var(--vein)" stroke-width="2"/>
        </svg>
        <div style="margin-top:7px;color:var(--sub);font-size:13px">1. Oktober</div>
      </div>
      <div style="flex:1">
        <svg viewBox="0 0 165 122" width="100%" height="122" style="display:block;background:var(--photo);border-radius:var(--radius)">
          <path d="M79 123L42 49M79 123L119 68M79 123L86 32" stroke="var(--leaf-dark)" stroke-width="4" fill="none"/>
          <path d="M48 91Q-3 72 10 35L32 49L20 21Q45 7 53 32Q80 14 88 43Q89 77 48 91" fill="var(--leaf)"/>
          <path d="M112 94Q65 65 94 41Q124 16 151 50Q164 78 112 94" fill="var(--leaf-light)"/>
          <path d="M88 59Q55 42 64 15Q75 0 89 12Q118-6 122 24Q118 52 88 59" fill="var(--leaf)"/>
          <path d="M48 91L49 28M112 94L137 43M88 59L89 12M47 61L16 39" fill="none" stroke="var(--vein)" stroke-width="2"/>
        </svg>
        <div style="margin-top:7px;color:var(--ac2);font-size:13px">1. Dezember</div>
      </div>
    </div>
    <div style="margin-top:24px;font:600 20px var(--font-head)">Ihre Einträge</div>
    <div style="margin:16px 0 0 5px;padding-left:20px;border-left:1px solid var(--hair)">
      <div style="position:relative;padding-bottom:20px">
        <i style="position:absolute;left:-25px;top:6px;width:9px;height:9px;background:var(--ac);border-radius:var(--pill)"></i>
        <div style="font-weight:600">Heute · Erde prüfen</div><div style="font-size:14px;color:var(--sub);margin-top:4px">Erinnerung um 9:00 Uhr</div>
      </div>
      <div style="position:relative;padding-bottom:20px">
        <i style="position:absolute;left:-24px;top:6px;width:7px;height:7px;background:var(--hair);border-radius:var(--pill)"></i>
        <div>7. Dezember · Gegossen</div><div style="color:var(--sub);font-size:14px;margin-top:4px">Erde war oben trocken.</div>
      </div>
      <div style="position:relative">
        <i style="position:absolute;left:-24px;top:6px;width:7px;height:7px;background:var(--hair);border-radius:var(--pill)"></i>
        <div>1. Dezember · Neues Blatt</div><div style="color:var(--sub);font-size:14px;margin-top:4px">Foto hinzugefügt</div>
      </div>
    </div>
    <div style="padding:15px;margin-top:22px;color:var(--onac);background:var(--ac);font-weight:600;text-align:center;border-radius:var(--pill)">Neuen Eintrag anlegen</div>
    <div style="border-top:var(--rule);padding-top:17px;margin-top:22px;display:flex;justify-content:space-between"><b>Pflegeplan</b><span style="color:var(--ac)">Ändern ›</span></div>
    <div style="margin:8px 0 20px;color:var(--sub)">Erde alle 7 Tage prüfen · Düngen pausiert<br>Erinnerungen eingeschaltet</div>
  </main>
  <nav style="position:absolute;inset:auto 18px 24px;height:66px;border-top:var(--rule);display:flex;align-items:center;justify-content:space-between;font-size:12px;color:var(--sub)">
    <span>Entdecken</span><span>Diagnose</span><span style="text-align:center;color:var(--ink)"><svg width="25" height="22" viewBox="0 0 26 22" style="fill:none;stroke:var(--ac);stroke-width:1.6"><path d="M3 6H7L9 3H17L19 6H23Q25 6 25 9V18Q25 20 22 20H4Q1 20 1 18V9Q1 6 3 6Z"/><circle cx="13" cy="13" r="4.5"/></svg><br>Bestimmen</span><b style="color:var(--ac)">Mein Garten</b><span>Profil</span>
  </nav>
</div>
```

### 6-a Licht auf einer Linie: Ein leichter Messwert, eine offene horizontale Skala und eine standortbezogene Einordnung ersetzen das typische kreisförmige Instrument mit mehreren Zusatzkarten.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:50px 24px 102px;overflow:auto;font-size:15px;line-height:1.45">
    <div style="display:flex;justify-content:space-between;align-items:center"><span style="color:var(--ac)">‹ Werkzeuge</span><span style="color:var(--ac)">Anleitung</span></div>
    <div style="font:600 29px var(--font-head);margin-top:23px;letter-spacing:-.7px">Lichtmesser</div>
    <div style="color:var(--sub);margin-top:6px">Fensterblatt · Wohnzimmer</div>
    <div style="margin-top:44px;text-align:center">
      <div style="font-size:14px;color:var(--sub)">Geschätzte Beleuchtungsstärke</div>
      <div style="margin-top:10px;display:flex;gap:9px;align-items:baseline;justify-content:center">
        <span style="font:300 30px var(--font-num);color:var(--sub)">≈</span>
        <span style="font:300 56px var(--font-num);letter-spacing:-2px">1.200</span>
        <span style="font:400 21px var(--font-num);color:var(--sub)">Lux</span>
      </div>
      <div style="margin-top:9px;color:var(--ac2);font-weight:600;font-size:18px">Mittlere Helligkeit</div>
    </div>
    <svg viewBox="0 0 342 100" width="100%" height="100" style="display:block;margin-top:19px">
      <path d="M8 48H334" stroke="var(--hair)" stroke-width="3"/>
      <path d="M101 48H247" stroke="var(--tint)" stroke-width="12" stroke-linecap="round"/>
      <path d="M8 39V57M49 43V53M90 43V53M131 43V53M172 39V57M213 43V53M254 43V53M295 43V53M334 39V57" stroke="var(--sub)" stroke-width="1"/>
      <path d="M185 19V67" stroke="var(--ac)" stroke-width="2"/>
      <circle cx="185" cy="48" r="7" fill="var(--ac)"/>
      <g fill="var(--sub)" style="font:13px var(--font)"><text x="5" y="84">Wenig</text><text x="171" y="84" text-anchor="middle">Mittel</text><text x="337" y="84" text-anchor="end">Viel</text></g>
    </svg>
    <div style="border-top:var(--rule);padding-top:20px;margin-top:15px">
      <div style="font:600 20px var(--font-head)">Passt der Standort?</div>
      <div style="margin-top:8px">Das Fensterblatt bevorzugt helles, indirektes Licht. Vergleichen Sie diesen Platz mit einem näher am Fenster.</div>
    </div>
    <div style="display:flex;gap:15px;margin-top:23px;align-items:center">
      <svg width="59" height="62" viewBox="0 0 59 62" style="flex-shrink:0;fill:none;stroke:var(--ac);stroke-width:1.6;stroke-linecap:round">
        <rect x="18" y="10" width="24" height="43" rx="5"/><path d="M24 47H35M30 4V0M12 11L6 6M48 11L54 6M7 24H1M52 24H58"/><circle cx="30" cy="17" r="3"/>
      </svg>
      <div style="font-size:14px;color:var(--sub)">Messen Sie auf Blatthöhe, ohne die Kamera zu verdecken oder das Licht selbst abzuschatten.</div>
    </div>
    <div style="margin-top:26px;background:var(--ac);color:var(--onac);padding:15px;text-align:center;border-radius:var(--pill);font-weight:600">Messwert festhalten</div>
    <div style="text-align:center;color:var(--sub);margin-top:13px;font-size:13px">Kamera-Schätzung · kein kalibriertes Messgerät</div>
  </main>
  <nav style="position:absolute;inset:auto 18px 24px;height:66px;border-top:var(--rule);display:flex;align-items:center;justify-content:space-between;font-size:12px;color:var(--sub)">
    <span>Entdecken</span><span>Diagnose</span><span style="text-align:center;color:var(--ink)"><svg width="25" height="22" viewBox="0 0 26 22" style="fill:none;stroke:var(--ac);stroke-width:1.6"><path d="M3 6H7L9 3H17L19 6H23Q25 6 25 9V18Q25 20 22 20H4Q1 20 1 18V9Q1 6 3 6Z"/><circle cx="13" cy="13" r="4.5"/></svg><br>Bestimmen</span><b style="color:var(--ac)">Mein Garten</b><span>Profil</span>
  </nav>
</div>
```

### 6-b Welcher Platz ist heller: Eine vergleichende Messung, zwei unmittelbar beschriftete Standortlinien und eine konkrete Standortentscheidung ersetzen die isolierte Lux-Anzeige.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:50px 24px 102px;overflow:auto;font-size:15px;line-height:1.45">
    <div style="display:flex;justify-content:space-between"><span style="color:var(--ac)">‹ Lichtmesser</span><span style="color:var(--sub)">2 Standorte</span></div>
    <div style="font:600 29px/1.15 var(--font-head);letter-spacing:-.7px;margin-top:25px">Wo steht Ihr<br>Fensterblatt besser?</div>
    <div style="margin-top:14px;color:var(--sub)">Vergleichen Sie zwei Plätze zur gleichen Tageszeit.</div>
    <div style="margin-top:28px;background:var(--soft);border-radius:var(--radius);padding:20px">
      <div style="display:flex;justify-content:space-between;align-items:center"><span style="font-weight:600">Am Nordfenster</span><span style="color:var(--ac2);font-size:13px">Aktuell</span></div>
      <div style="display:flex;align-items:baseline;gap:9px;margin-top:17px">
        <span style="font:300 26px var(--font-num);color:var(--sub)">≈</span>
        <span style="font:300 52px var(--font-num);letter-spacing:-2px">2.400</span>
        <span style="font-size:20px;color:var(--sub)">Lux</span>
      </div>
      <div style="margin-top:5px;color:var(--ac2)">Heller als am Regal</div>
    </div>
    <div style="margin-top:28px;font:600 20px var(--font-head)">Direkter Vergleich</div>
    <div style="display:flex;justify-content:space-between;margin-top:18px;font-size:14px"><span>Regal · 11:08 Uhr</span><span style="color:var(--sub)">ca. 600 Lux</span></div>
    <div style="margin-top:9px;height:6px;background:var(--soft);border-radius:var(--pill)"><div style="height:6px;width:25%;background:var(--hair);border-radius:var(--pill)"></div></div>
    <div style="display:flex;justify-content:space-between;margin-top:20px;font-size:14px"><span>Fenster · 11:10 Uhr</span><span style="color:var(--ac2)">ca. 2.400 Lux</span></div>
    <div style="margin-top:9px;height:6px;background:var(--ac);border-radius:var(--pill)"></div>
    <div style="margin-top:27px;border-top:var(--rule);padding-top:19px">
      <div style="font-weight:600">Der hellere Platz ist einen Versuch wert.</div>
      <div style="color:var(--sub);margin-top:7px">Prüfen Sie zusätzlich direkte Mittagssonne, Zugluft und die Temperatur am Fenster.</div>
    </div>
    <div style="margin-top:24px;background:var(--ac);color:var(--onac);padding:15px;border-radius:var(--pill);font-weight:600;text-align:center">Vergleich speichern</div>
    <div style="margin-top:13px;text-align:center;color:var(--sub);font-size:13px">Richtwerte aus der Kamera, keine exakten Luxwerte.</div>
  </main>
  <nav style="position:absolute;inset:auto 18px 24px;height:66px;border-top:var(--rule);display:flex;align-items:center;justify-content:space-between;font-size:12px;color:var(--sub)">
    <span>Entdecken</span><span>Diagnose</span><span style="text-align:center;color:var(--ink)"><svg width="25" height="22" viewBox="0 0 26 22" style="fill:none;stroke:var(--ac);stroke-width:1.6"><path d="M3 6H7L9 3H17L19 6H23Q25 6 25 9V18Q25 20 22 20H4Q1 20 1 18V9Q1 6 3 6Z"/><circle cx="13" cy="13" r="4.5"/></svg><br>Bestimmen</span><b style="color:var(--ac)">Mein Garten</b><span>Profil</span>
  </nav>
</div>
```

**Technischer Vorbehalt, Gedächtnis:** Ein iPhone liefert über die üblichen öffentlichen Kamera-APIs nicht einfach einen verlässlichen, kalibrierten Umgebungslichtwert in Lux. Kamerabelichtung und Motivreflexion beeinflussen eine Schätzung. Der Lichtmesser muss geräteübergreifend gegen ein Referenzgerät validiert werden. Wenn das nicht ausreichend gelingt, würde ich die Zahlen zugunsten eines relativen Standortvergleichs reduzieren. Eine hübsche Skala heilt kein Messproblem.

### 7-a Mein Haushalt: Haushaltsrisiken vor Abonnement, ausgeschriebene Einstellungen und eine verständliche Datenübersicht ersetzen die werbliche Profilfläche mit Premium-Banner.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:52px 24px 102px;overflow:auto;font-size:15px;line-height:1.4">
    <div style="display:flex;justify-content:space-between;align-items:baseline"><div style="font:600 29px var(--font-head);letter-spacing:-.7px">Profil</div><span style="color:var(--sub);font-size:14px">Ohne Konto</span></div>
    <div style="margin-top:27px;font:600 21px var(--font-head)">Ihr Haushalt</div>
    <div style="color:var(--sub);margin-top:6px">Wessen Gift-Hinweise sollen wir besonders hervorheben?</div>
    <div style="border:var(--rule);border-radius:var(--radius);padding:0 17px;margin-top:16px">
      <div style="display:flex;justify-content:space-between;align-items:center;padding:13px 0;border-bottom:var(--rule)">
        <span>Kinder</span><div style="display:flex;align-items:center;gap:11px"><span style="color:var(--sub);font-size:13px">Nein</span><div style="width:48px;height:28px;border-radius:var(--pill);background:var(--hair);position:relative"><i style="position:absolute;top:3px;left:3px;width:22px;height:22px;border-radius:var(--pill);background:var(--card)"></i></div></div>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;padding:13px 0;border-bottom:var(--rule)">
        <span>Hund</span><div style="display:flex;align-items:center;gap:11px"><span style="color:var(--sub);font-size:13px">Nein</span><div style="width:48px;height:28px;border-radius:var(--pill);background:var(--hair);position:relative"><i style="position:absolute;top:3px;left:3px;width:22px;height:22px;border-radius:var(--pill);background:var(--card)"></i></div></div>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;padding:13px 0">
        <span>Katze</span><div style="display:flex;align-items:center;gap:11px"><span style="color:var(--ac2);font-size:13px">Ja</span><div style="width:48px;height:28px;border-radius:var(--pill);background:var(--ac);position:relative"><i style="position:absolute;top:3px;right:3px;width:22px;height:22px;border-radius:var(--pill);background:var(--card)"></i></div></div>
      </div>
    </div>
    <div style="margin-top:10px;color:var(--sub);font-size:13px">Alle Gift-Hinweise bleiben unabhängig von Ihrer Auswahl sichtbar.</div>
    <div style="margin-top:23px;font:600 20px var(--font-head)">Einstellungen</div>
    <div style="display:flex;justify-content:space-between;padding:15px 0;border-bottom:var(--rule)"><span>Sprache</span><span style="color:var(--sub)">Deutsch　›</span></div>
    <div style="display:flex;justify-content:space-between;padding:15px 0;border-bottom:var(--rule)"><span>Erinnerungen</span><span style="color:var(--sub)">Ein　›</span></div>
    <div style="display:flex;justify-content:space-between;padding:15px 0;border-bottom:var(--rule)"><span>Abonnement</span><span style="color:var(--sub)">Kostenlos　›</span></div>
    <div style="display:flex;justify-content:space-between;padding:15px 0"><span>Datenschutz</span><span style="color:var(--sub)">Daten ansehen　›</span></div>
    <div style="margin-top:14px;background:var(--tint);border-radius:var(--radius);padding:17px">
      <b style="color:var(--ac2)">Was bleibt auf Ihrem iPhone?</b>
      <div style="margin-top:6px;font-size:14px">Garten, Haushalt und Erinnerungen. Für die Fotoanalyse werden verkleinerte Bilder und die Sprache an einen KI-Dienst übermittelt.</div>
    </div>
    <div style="margin:20px 0;background:var(--ac);color:var(--onac);border-radius:var(--pill);text-align:center;padding:15px;font-weight:600">Auswahl übernehmen</div>
  </main>
  <nav style="position:absolute;inset:auto 18px 24px;height:66px;border-top:var(--rule);display:flex;align-items:center;justify-content:space-between;font-size:12px;color:var(--sub)">
    <span>Entdecken</span><span>Diagnose</span><span style="text-align:center;color:var(--ink)"><svg width="25" height="22" viewBox="0 0 26 22" style="fill:none;stroke:var(--ac);stroke-width:1.6"><path d="M3 6H7L9 3H17L19 6H23Q25 6 25 9V18Q25 20 22 20H4Q1 20 1 18V9Q1 6 3 6Z"/><circle cx="13" cy="13" r="4.5"/></svg><br>Bestimmen</span><span>Mein Garten</span><b style="color:var(--ac)">Profil</b>
  </nav>
</div>
```

### 7-b Klarer Vertrag: Ein sachlicher Vertragsstatus, unmittelbar erreichbare Kündigungsverwaltung und zusammengefasste Haushaltsangaben machen das Profil zur Kontrollansicht statt zur Verkaufsseite.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:52px 24px 102px;overflow:auto;font-size:15px;line-height:1.4">
    <div style="font:600 29px var(--font-head);letter-spacing:-.7px">Ihr Sepalio</div>
    <div style="color:var(--sub);margin-top:6px">Einstellungen und Abonnement</div>
    <div style="margin-top:24px;border:var(--rule);border-radius:var(--radius);padding:20px">
      <div style="display:flex;justify-content:space-between;align-items:center"><b style="font:600 19px var(--font-head)">Jahresabo</b><span style="color:var(--ac2);font-size:14px">Aktiv</span></div>
      <div style="display:flex;align-items:baseline;gap:8px;margin-top:15px"><span style="font:300 40px var(--font-num);letter-spacing:-1px">24,99 €</span><span style="color:var(--sub)">pro Jahr</span></div>
      <div style="margin-top:7px;color:var(--sub);font-size:14px">Nächste Verlängerung: 14. Juni 2027</div>
      <div style="margin-top:18px;border-radius:var(--pill);background:var(--ac);color:var(--onac);text-align:center;padding:14px;font-weight:600">Abo verwalten oder kündigen</div>
      <div style="color:var(--ac);text-align:center;margin-top:13px;font-size:14px">Käufe wiederherstellen</div>
    </div>
    <div style="margin-top:26px;font:600 20px var(--font-head)">Persönlich</div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:15px 0;border-bottom:var(--rule)">
      <div><b>Haushalt</b><div style="color:var(--sub);font-size:14px;margin-top:4px">Katze · Keine Kinder, kein Hund</div></div><span style="color:var(--sub)">›</span>
    </div>
    <div style="display:flex;justify-content:space-between;padding:15px 0;border-bottom:var(--rule)"><span>Sprache</span><span style="color:var(--sub)">Deutsch　›</span></div>
    <div style="display:flex;justify-content:space-between;padding:15px 0;border-bottom:var(--rule)"><span>Pflege-Erinnerungen</span><span style="color:var(--sub)">Ein　›</span></div>
    <div style="display:flex;justify-content:space-between;padding:15px 0"><span>Gespeicherte Pflanzen</span><span style="color:var(--sub)">3　›</span></div>
    <div style="margin-top:19px;font:600 20px var(--font-head)">Ihre Daten</div>
    <div style="margin-top:9px;color:var(--sub);font-size:14px">Kein Sepalio-Konto erforderlich. Nur Fotos zur Analyse und die Sprache werden an den KI-Dienst weitergeleitet.</div>
    <div style="margin-top:15px;color:var(--ac)">Datenschutz und Fotoverarbeitung ›</div>
    <div style="margin-top:17px;color:var(--ac)">Lokale Daten verwalten ›</div>
    <div style="margin:22px 0;color:var(--sub);font-size:14px">Nutzungsbedingungen　·　Impressum</div>
  </main>
  <nav style="position:absolute;inset:auto 18px 24px;height:66px;border-top:var(--rule);display:flex;align-items:center;justify-content:space-between;font-size:12px;color:var(--sub)">
    <span>Entdecken</span><span>Diagnose</span><span style="text-align:center;color:var(--ink)"><svg width="25" height="22" viewBox="0 0 26 22" style="fill:none;stroke:var(--ac);stroke-width:1.6"><path d="M3 6H7L9 3H17L19 6H23Q25 6 25 9V18Q25 20 22 20H4Q1 20 1 18V9Q1 6 3 6Z"/><circle cx="13" cy="13" r="4.5"/></svg><br>Bestimmen</span><span>Mein Garten</span><b style="color:var(--ac)">Profil</b>
  </nav>
</div>
```

Der Preis in 7-b ist die jüngere Preisannahme aus dem SOLL, kein recherchierter Marktpreis und keine Aussage über die optimale Zahlungsbereitschaft. In der realen App müssen Preis und Vertragsstatus aus StoreKit kommen.

## 3. Empfehlung je Bildschirm

### 3.1 Meine verbindliche Auswahl für den ersten Prototyp

| Nr. | Empfehlung | Begründung | Was ich aus der anderen Variante übernehme |
|---|---|---|---|
| 1 · Entdecken | **1-a** | Erklärt das Besondere an Sepalio bereits vor der nächsten Bestimmung. Merkmalsnummern, Sicherheitsstriche und Gießstreifen ergeben drei eigene Markenzeichen. | Die sprachlich konkrete Pflegefrage aus 1-b. |
| 2 · Ergebnis | **2-a** | Der wichtigste Bildschirm der gesamten App. Der Nutzer sieht Gefahr, Art, Sicherheit und Begründung in einer nachvollziehbaren Reihenfolge. | **2-b vollständig als zwingenden Unsicherheitszustand.** |
| 3 · Diagnose | **3-a** | Der Nutzer möchte zuerst wissen, was er jetzt tun kann. Ein sofort verständlicher, risikoarmer Handlungsschritt schlägt lange Ursachenlisten. | Den Ursachenvergleich A–C aus 3-b unterhalb des Handlungsplans. |
| 4 · Mein Garten | **4-a** | Die Pflanze bleibt das Hauptobjekt. Die Aufgaben werden sichtbar, ohne einen Kalender zur Voraussetzung zu machen. | Verschieben und die kompakte Tagesübersicht aus 4-b. |
| 5 · Pflanzen-Detail | **5-a** | Der Pflegeplan und seine nächste Entscheidung sind ohne Umweg erreichbar. Das ist die häufiger wiederkehrende Aufgabe. | Die fotografische Entwicklungsreihe aus 5-b im Verlauf. |
| 6 · Lichtmesser | **6-b** | Der Vergleich beantwortet eine tatsächliche Nutzerfrage. Er ist wertvoller als eine isolierte, potenziell ungenaue Zahl. | Die Messanleitung und die klare Kennzeichnung als Schätzung aus 6-a. |
| 7 · Profil | **7-a** | Der Haushalt ist ein fachlicher Produktvorteil. Das Profil soll weder Profilbild noch Verkaufsfläche brauchen. | Die vollständige, ehrliche Vertragsverwaltung aus 7-b für zahlende Nutzer. |

**Gesamtauswahl: 1-a · 2-a · 3-a · 4-a · 5-a · 6-b · 7-a.**

Das ist bewusst keine ausgewogene Verteilung zwischen den Varianten. Ich würde nicht aus gestalterischer Eitelkeit auf sieben Bildschirmen sieben unterschiedliche Bedienprinzipien einführen.

### 3.2 Prüfung der strukturellen Abgrenzung

Die folgende Tabelle benennt die geplanten Unterschiede gegen das im Auftrag beschriebene PictureThis-Muster. Sie ist keine Behauptung über unbekannte aktuelle Konkurrenzbildschirme.

| Bildschirm | Einstieg | Bildanteil | Reihenfolge | Gruppierung | Visuelle Führung | Hauptaktion |
|---|---|---|---|---|---|---|
| 1-a | Letzter Fund | Ausschnitt | Fund vor Pflege | Freie Abschnitte | Detailpunkte | Separate Pille |
| 2-a | Giftstatus | Kompaktes Beweisbild | Risiko vor Art | Merkmale und Doppelgänger | Zahlen am Blatt | Speichern nach Begründung |
| 3-a | Verdacht | Schadensausschnitt | Soforthilfe vor Ursachen | Ein Handlungsplan | Prüfstelle | Nachkontrolle |
| 4-a | Wochenplanung | Kleine Pflanzenbilder | Fälligkeit vor Sammlung | Listenzeilen | Gießstreifen | Pflege eintragen |
| 5-a | Eigene Pflanze | Kleiner Pflanzenkopf | Aufgabe vor Wissen | Plan und Verlauf | Nächster Termin | Tatsächliche Pflege |
| 6-b | Standortfrage | Keine Fotokarte | Vergleich vor Bewertung | Zwei Messungen | Relative Linien | Vergleich speichern |
| 7-a | Haushalt | Kein Profilbild | Risiken vor Abo | Sachliche Einstellungen | Text und Schalter | Auswahl übernehmen |

**Einschätzung:** Die Entwürfe haben ausreichend eigene Aufbauentscheidungen für einen ersten visuellen Vergleich. Für die endgültige Abnahme müssen die tatsächlichen Konkurrenzansichten nebeneinandergelegt werden. Die Forderung „mindestens drei von sechs“ ist sonst zu bequem erfüllbar.

### 3.3 Was ich vor der Umsetzung am SOLL korrigieren würde

Diese Punkte betreffen unmittelbar die empfohlenen Bildschirme, nicht bloß spätere technische Feinheiten.

| Priorität | Bildschirm | Problem | Meine Vorgabe |
|---|---|---|---|
| **P0** | 2 | Giftstatus hängt von einer möglicherweise falschen Artbestimmung ab. | Bei unsicherer Art keine Entwarnung. Auch die Risiken plausibler Alternativen berücksichtigen. |
| **P0** | 2 | Eine KI kann richtige Merkmalsbeschreibungen an falschen Bildstellen platzieren. | Merkmalspositionen separat testen. Bei unzuverlässiger Lokalisierung lieber keine Punkte als erfundene Beweise. |
| **P0** | 2 | Drei Sicherheitsstufen könnten lediglich die Selbsteinschätzung eines Sprachmodells wiedergeben. | Stufen empirisch anhand geprüfter Bestimmungen kalibrieren. Keine ungeprüften Modellprozente anzeigen. |
| **P0** | 2, 7 | „Alles nur auf dem iPhone“ widerspricht der Übertragung an Proxy und KI-Anbieter. | Plattform und Datenverarbeitung sprachlich trennen. Vor der ersten Übermittlung transparent informieren und die erforderliche Zustimmung einholen. |
| **P0** | 1, 7 | Drei Gratisbestimmungen insgesamt und drei täglich stehen gleichzeitig im SOLL. | Vor Entwicklung des Zählers genau ein Geschäftsmodell festlegen. |
| **P1** | 3 | Eine Wahrscheinlichkeitsangabe ist noch keine verlässliche Krankheitsdiagnose. | Verdachtsursache, sichtbarer Befund, Gegenprüfung und risikoarme Erstmaßnahme getrennt speichern. |
| **P1** | 4, 5 | Ein starrer Gießplan kann Pflanzen schaden. | Erinnerung zur Feuchteprüfung, nicht automatisch zum Gießen. „Noch feucht“ ist ein eigener sinnvoller Eintrag. |
| **P1** | 6 | Ein schön gestalteter Luxwert suggeriert Messgenauigkeit. | Erst kalibrieren und testen, dann numerische Aussage freigeben. Andernfalls relativer Vergleich. |
| **P1** | Alle | Acht Sprachen werden genannt, lange Texte aber noch nicht tatsächlich geprüft. | Pseudolokalisierung, alle acht Sprachen und größere iOS-Schriftgrößen auf kleinen Geräten testen. |

### 3.4 Die drei wirtschaftlich wichtigsten Entscheidungen

#### A. Die kostenlose Bestimmung muss die Qualität tatsächlich beweisen

**Einschätzung:** Ich würde zum Start nicht drei Gratisbestimmungen täglich versprechen.

Bei drei kostenlosen Bestimmungen täglich kann ein erheblicher Teil der gelegentlichen Nutzer seinen gesamten Bedarf kostenlos decken. Das ist kein theoretischer Schönheitsfehler, sondern berührt unmittelbar den Zahlungsgrund und die variablen Kosten der Fotoanalyse.

Mein erster zu testender Tarif:

| Leistung | Kostenlos | Abonnement |
|---|---|---|
| Bestimmung | Drei vollständige Erstbestimmungen | Erweiterte Nutzung mit transparenten Bedingungen |
| Giftinformationen | Immer zugänglich für vorhandene Ergebnisse | Ebenfalls enthalten |
| Grundpflege | Immer zugänglich für vorhandene Ergebnisse | Ebenfalls enthalten |
| Merkmalsbegründung | Vollständig bei Gratisbestimmungen | Vollständig |
| Erste Diagnose | Eine vollständige Probe | Weitere Diagnosen und Nachkontrollen |
| Garten | Kleine nutzbare Sammlung | Erweiterte Sammlung und Pflegeplanung |
| Standortvergleich | Ein einfacher Vergleich | Gespeicherte Vergleiche und Verlauf |

Die konkrete Begrenzung der Gartengröße würde ich noch nicht festschreiben. Dafür fehlen Nutzungsdaten.

#### B. Keine Preisoptimierung vortäuschen

**Sicher:** Im SOLL stehen unterschiedliche Jahrespreisannahmen.

**Einschätzung:** Für den ersten Verkaufstest würde ich mit **24,99 € jährlich und 3,99 € monatlich** beginnen. Kein Wochenabo, kein vorausgewähltes erzwungenes Testabo, kein künstlicher Countdown.

Der Jahrespreis entspricht rechnerisch rund 2,08 € monatlich. Die tatsächliche jährliche Abbuchung muss trotzdem deutlich sichtbar bleiben.

**Gedächtnis zu den App-Store-Regeln:** Apple verlangt bei automatisch verlängernden Abonnements unter anderem nachvollziehbare Vertragsinformationen und fortlaufenden Nutzwert. Die einschlägigen Bereiche sind insbesondere die Richtlinien zu In-App-Käufen und Abonnements unter 3.1 sowie zum Datenschutz unter 5.1. Die aktuelle Fassung ist vor Einreichung zu prüfen.

Die interne Vorgabe „keine Bezahlseite vor dem ersten Ergebnis“ ist eine gute Produktentscheidung. Sie ist nicht mit einer allgemeinen Apple-Vorschrift gleichzusetzen.

Auch die interne Drei-von-sechs-Regel ist kein nachgewiesener Freibrief im Sinne von Apple 4.3.

#### C. Die erste Sitzung braucht keinen Garten

Der Startentwurf 1-a zeigt bewusst einen wiederkehrenden Nutzer. Für die erste Nutzung darf man nicht einfach die Karte „Zuletzt bestimmt“ und den leeren Gießstreifen stehen lassen.

| Zustand | Oberer Bereich | Unterer Bereich |
|---|---|---|
| Erste Nutzung | Eine echte, als Beispiel erkennbare Pflanze mit zwei erklärten Merkmalen | „Pflanze bestimmen“ |
| Erste Bestimmung abgeschlossen | Eigenes Ergebnis mit Sicherheit und Merkmalen | „In meinem Garten speichern“ |
| Erste Pflanze gespeichert | Nächste sinnvolle Pflegeprüfung | Gießstreifen und weitere Bestimmung |
| Mehrere Pflanzen | Letzter Fund und heutige Aufgaben | Garten und Saison-Tipp |

Keine leeren Diagramme. Keine künstlichen Erfolgsmeldungen. Keine Begrüßungsseite, die erklärt, dass man Pflanzen fotografieren kann.

### 3.5 Schlussurteil

**Feinblick ist für Sepalio die richtige Richtung.** Nicht wegen der violetten Farbe allein, sondern weil die Oberfläche das Leistungsversprechen sichtbar macht.

Die wichtigste Bildschirmfolge ist:

> **Pflanze fotografieren → Risiko erkennen → Bestimmung verstehen → eigenes Exemplar pflegen.**

Wenn ich einen einzigen Bildschirm für die erste Blindprüfung fertigstellen lassen dürfte, wäre es **2-a mit dem Unsicherheitszustand 2-b**.

Dort entscheidet sich, ob Sepalio tatsächlich eine bessere Pflanzen-App wird oder lediglich eine weitere hübsche Oberfläche vor demselben KI-Dienst.
