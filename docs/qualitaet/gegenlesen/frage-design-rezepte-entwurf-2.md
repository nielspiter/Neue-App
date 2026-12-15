# Gegenlesen: frage-design-rezepte-entwurf-2

Stand: 2026-12-15 01:45 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-rezepte-entwurf-2-auftrag.md docs/qualitaet/gegenlesen/eingabe/DESIGN_STANDARD.md docs/qualitaet/gegenlesen/eingabe/design-rezepte-soll.md docs/qualitaet/gegenlesen/eingabe/design-rezepte/m-1.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/m-2.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/m-3.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/m-4.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/m-5.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/m-6.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/m-7.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/m-8.jpg · geschätzte Kosten: 0.84 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil

### Gabellinie — Kobaltblau

Ein helles, typografisch ruhiges Rezeptheft mit einer eigenen Zeichensprache für das Kochen und das Zusammenzählen von Zutaten. Keine Kochbuch-Nostalgie, keine dekorativen Lebensmittel-Emojis, keine austauschbaren Farbverläufe.

| Merkmal | Festlegung |
|---|---|
| Akzentfarbe hell | Kobaltblau `#3054DF` |
| Akzentfarbe dunkel | Helles Kobaltblau `#A6BBFF` |
| Tönung hell | `#EBF0FF` |
| Tönung dunkel | `#202C4C` |
| Hintergrund | Kühles Hellgrau `#F7F8FA` |
| Karten | Weiß, 22 px Radius, sehr leichter Schatten |
| Typografie | SF Pro, Titel überwiegend Semibold, große Mengenangaben Regular |
| Hauptaktion | Kobaltblaue Pille, 56 px hoch |
| Navigation | Weiße Leiste, feine Linien-Symbole, integrierte Schaltfläche „+ Rezept“ |
| Markenzeichen 1 | **Nudelwirbel:** eigens gezeichnete Gabel mit geschwungenen Spaghetti, auf dem Startbildschirm und im Rezept |
| Markenzeichen 2 | **Mengenbogen:** zwei feine, zusammenlaufende Linien verbinden die Einzelmengen zweier Rezepte mit der gesamten Einkaufsmenge |

**Begründung:** Der Mengenbogen macht die wichtigste produktbezogene Differenzierung sichtbar. Statt auf dem Start lediglich eine weitere Rezeptgalerie zu zeigen, demonstriert die App unmittelbar, was sie dem Nutzer abnimmt. Der Nudelwirbel gibt dem ansonsten bewusst zurückhaltenden System eine eigene Handschrift.

**Widerspruch zum bequemen Ansatz:** Weiß, abgerundete Karten und eine freundliche Akzentfarbe allein sind noch kein individueller Entwurf. Ebenso wenig genügt es, die vorliegenden Vergleichsbilder mit runden Ecken nachzubauen. Deshalb ändern sich Informationshierarchie, Rezeptdarstellung, Wochenplanung und Einkaufsdarstellung strukturell.

| Wissensstatus | Einordnung |
|---|---|
| **Sicher – aus den Unterlagen** | Funktionsumfang, Gestaltungsverbote, fünf kostenlose Wochenimporte, Bildschirmmaße und die sichtbaren Strukturen der acht Vergleichsbilder. |
| **Aus dem Gedächtnis** | Übliche iOS-Gestaltungskonventionen und der Einsatz von Systemschrift und großzügigen Berührungsflächen. Keine zusätzlichen App-Store-Regeln unterstellt. |
| **Entwurfsentscheidung / Schätzung** | Farbwirkung, Eigenständigkeit, Gebrauchstauglichkeit und die Bewertungen unter Punkt 3. |
| **Nicht verifiziert** | Freie Belegung von Kobaltblau im Stilregister, tatsächliche Darstellung auf Geräten, aktuelle Originaloberfläche von ReciMe und vorgeschriebener Blindtest. Die vorliegenden Vergleichsbilder sind die Bewertungsgrundlage. |

Die engeren Farbvorgaben des Auftrags werden eingehalten, obwohl die spätere Klarstellung im allgemeinen Standard weitere Akzentfarben zulässt.

### CSS-Variablen

Gemeinsame Grundlage für alle acht HTML-Blöcke. Die zusätzlichen Variablen definieren wiederkehrende Schriftstile, Linien und Rundungen. Die HTML-Blöcke benötigen darüber hinaus kein Stylesheet.

```css
:root {
  --bg: #F7F8FA;
  --card: #FFFFFF;
  --ink: #171B26;
  --sub: #656D7D;
  --line: #E9ECF2;
  --ac: #3054DF;
  --onac: #FFFFFF;
  --tint: #EBF0FF;
  --radius: 22px;
  --shadow: 0 4px 16px rgba(25,39,76,.045);
  --font: -apple-system, BlinkMacSystemFont, "SF Pro Text",
          "Segoe UI", Arial, sans-serif;

  --rule: 1px solid var(--line);
  --pill: 999px;
  --title: 600 30px/36px var(--font);
  --heading: 600 20px/26px var(--font);
  --body: 400 17px/24px var(--font);
  --strong: 600 17px/24px var(--font);
  --small: 400 14px/20px var(--font);
  --action: 600 16px/22px var(--font);
  --tab: 500 12px/18px var(--font);
  --number: 400 48px/54px var(--font);
}

@media (prefers-color-scheme: dark) {
  :root {
    --bg: #101116;
    --card: #1B1D25;
    --ink: #F5F6FA;
    --sub: #ABB2C2;
    --line: #30333D;
    --ac: #A6BBFF;
    --onac: #101A36;
    --tint: #202C4C;
    --shadow: 0 4px 16px rgba(0,0,0,.12);
  }
}
```

## 2. Acht Bildschirmentwürfe

Die Entwürfe zeigen den hellen Grundzustand bei entsprechend eingestelltem System. Oben bleibt Raum für die native iOS-Statusleiste, unten für den Home-Indikator. Illustrationen sind eigenständige Inline-SVGs. Die Bedienelemente sind entsprechend dem Auftrag statisch.

### 1 Start: Statt Suchfeld und zweispaltiger Rezeptgalerie stehen das heutige Gericht und die automatisch zusammengezählte Einkaufsmenge im Mittelpunkt.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="padding:48px 20px 0">
    <header style="display:flex;align-items:center;height:48px">
      <span style="font:var(--title);letter-spacing:-1px;flex:1">Rezeptheft</span>
      <span style="display:grid;place-items:center;width:44px;height:44px">
        <svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"><circle cx="10" cy="10" r="7"/><path d="m15 15 6 6"/></svg>
      </span>
      <span style="display:grid;place-items:center;width:44px;height:44px;border-radius:var(--pill);background:var(--card);box-shadow:var(--shadow)">
        <svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round"><circle cx="12" cy="8" r="4"/><path d="M4 21c0-9 16-9 16 0"/></svg>
      </span>
    </header>
    <section style="margin-top:16px;background:var(--tint);border-radius:var(--radius);height:196px;position:relative;overflow:hidden">
      <svg viewBox="0 0 145 196" width="145" height="196" style="position:absolute;right:0;top:0;color:var(--ac)" fill="none" stroke="currentColor" stroke-width="2.7" stroke-linecap="round" stroke-linejoin="round">
        <g transform="rotate(31 75 76)">
          <path d="M71-30V40Q71 50 59 57V92M79-30V40Q79 50 91 57V92M70 58V94M80 58V94"/>
        </g>
        <path d="M34 77C8 64 23 47 59 60S110 97 80 99S14 79 22 65M27 81C8 86 30 110 66 112S102 91 70 81S20 81 31 96C45 118 94 128 101 107M47 106C69 128 24 142 42 165S97 166 79 148S32 149 24 177M83 109C109 124 85 143 104 163S142 160 132 183"/>
      </svg>
      <div style="position:relative;padding:22px 18px">
        <div style="font:var(--small);color:var(--ac)">Heute Abend · 20 Min.</div>
        <div style="font:var(--title);font-size:26px;letter-spacing:-.9px;margin-top:7px">Zitronenpasta</div>
        <div style="font:var(--small);color:var(--sub)">Für 2 Personen</div>
        <div style="margin-top:18px;width:156px;text-align:center;background:var(--ac);color:var(--onac);border-radius:var(--pill);font:var(--action);line-height:48px">Kochen starten</div>
      </div>
    </section>
    <section style="margin-top:16px;padding:12px 18px 18px;background:var(--card);border-radius:var(--radius);box-shadow:var(--shadow)">
      <div style="display:flex;justify-content:space-between;align-items:center;height:40px;font:var(--strong)">Einkaufsliste
        <svg width="20" height="20" fill="none" stroke="var(--sub)" stroke-width="1.7"><path d="m7 4 6 6-6 6"/></svg>
      </div>
      <div style="display:flex;align-items:center;height:66px;gap:7px">
        <span style="font:var(--number);color:var(--ac)">3</span>
        <span style="font:var(--body)">Zitronen</span>
        <svg width="47" height="58" fill="none" stroke="var(--ac)" stroke-width="1.7">
          <path d="M2 29C24 29 14 10 44 10M2 29C24 29 14 48 44 48"/>
          <circle cx="3" cy="29" r="2.5" fill="var(--ac)"/>
        </svg>
        <div style="font:var(--small);line-height:38px;white-space:nowrap">2 · Pasta<br>1 · Ofenfeta</div>
      </div>
    </section>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:16px;height:48px;font:var(--heading)">Zuletzt gespeichert<span style="font:var(--action);color:var(--ac)">Alle</span></div>
    <section style="padding:0 18px;background:var(--card);border-radius:var(--radius);box-shadow:var(--shadow);font:var(--strong)">
      <div style="padding:10px 0"><span style="float:right;font:var(--small);color:var(--sub);margin-top:12px">25 Min.</span>Shakshuka<div style="font:var(--small);color:var(--sub)">Instagram</div></div>
      <div style="padding:10px 0;border-top:var(--rule)"><span style="float:right;font:var(--small);color:var(--sub);margin-top:12px">35 Min.</span>Ofenfeta<div style="font:var(--small);color:var(--sub)">Kochbuch-Foto</div></div>
      <div style="padding:10px 0;border-top:var(--rule)"><span style="float:right;font:var(--small);color:var(--sub);margin-top:12px">30 Min.</span>Linsen-Dal<div style="font:var(--small);color:var(--sub)">TikTok</div></div>
    </section>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:58px 90px 92px 60px 70px;justify-content:center;text-align:center;height:82px;padding-top:8px;background:var(--card);border-top:var(--rule);font:var(--tab);color:var(--sub);fill:none;stroke:currentColor;stroke-width:1.7;stroke-linejoin:round;stroke-linecap:round">
    <span style="color:var(--ac)"><svg width="24" height="24"><path d="M3 10 12 3l9 7v11h-6v-7H9v7H3Z"/></svg><br>Start</span>
    <span><svg width="24" height="24"><path d="M12 6Q7 3 2 5v15q5-2 10 1 5-3 10-1V5q-5-2-10 1v15"/></svg><br>Kochbücher</span>
    <span style="background:var(--tint);color:var(--ac);border-radius:var(--pill);font:var(--small);font-weight:600;line-height:46px;height:46px">+ Rezept</span>
    <span><svg width="24" height="24"><rect x="3" y="5" width="18" height="16" rx="4"/><path d="M7 3v5m10-5v5M3 11h18"/></svg><br>Plan</span>
    <span><svg width="24" height="24"><path d="M5 8h14l2 13H3ZM8 10V7a4 4 0 0 1 8 0v3"/></svg><br>Einkauf</span>
  </nav>
</div>
```

### 2 Rezept speichern: Eine eigenständige Importseite mit erkanntem Link, transparentem Wochenkontingent und vier Eingabefeldern ersetzt die modale Optionsliste.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="padding:48px 20px 0">
    <header style="display:flex;align-items:center;justify-content:space-between;height:48px">
      <span style="font:var(--title);letter-spacing:-1px">Rezept speichern</span>
      <span style="width:44px;height:44px;display:grid;place-items:center;background:var(--card);border-radius:var(--pill)">
        <svg width="22" height="22" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"><path d="M5 5l12 12M17 5 5 17"/></svg>
      </span>
    </header>
    <section style="margin-top:24px;padding:20px;background:var(--card);border-radius:var(--radius);box-shadow:var(--shadow)">
      <div style="display:flex;align-items:center;gap:12px;color:var(--ac);font:var(--strong)">
        <svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round"><path d="M10 14l4-4M8 16l-1 1a4 4 0 0 1-6-6l4-4a4 4 0 0 1 6 0M16 8l1-1a4 4 0 0 1 6 6l-4 4a4 4 0 0 1-6 0"/></svg>
        Link erkannt
      </div>
      <div style="font:var(--small);color:var(--sub);margin-top:8px">Aus deiner Zwischenablage</div>
      <div style="display:flex;align-items:center;justify-content:space-between;background:var(--bg);border-radius:16px;margin-top:16px;padding:0 14px;height:56px;font:var(--body)">
        instagram.com/reel/…
        <span style="font:var(--small);color:var(--ac)">Ändern</span>
      </div>
      <div style="text-align:center;margin-top:16px;background:var(--ac);color:var(--onac);border-radius:var(--pill);font:var(--strong);line-height:56px">Link importieren</div>
      <div style="margin-top:20px;display:flex;justify-content:space-between;align-items:center;font:var(--small)">
        <span style="font-weight:600">3 von 5 Importen frei</span>
        <span style="color:var(--sub)">Diese Woche</span>
      </div>
      <div style="display:flex;gap:6px;margin-top:10px">
        <span style="flex:1;height:5px;border-radius:var(--pill);background:var(--ac)"></span>
        <span style="flex:1;height:5px;border-radius:var(--pill);background:var(--ac)"></span>
        <span style="flex:1;height:5px;border-radius:var(--pill);background:var(--ac)"></span>
        <span style="flex:1;height:5px;border-radius:var(--pill);background:var(--line)"></span>
        <span style="flex:1;height:5px;border-radius:var(--pill);background:var(--line)"></span>
      </div>
    </section>
    <div style="margin:26px 0 14px;font:var(--heading)">Andere Möglichkeiten</div>
    <section style="display:grid;grid-template-columns:1fr 1fr;gap:12px;font:var(--action);fill:none;stroke:var(--ac);stroke-width:1.7;stroke-linecap:round;stroke-linejoin:round">
      <div style="padding:17px 14px;background:var(--card);border-radius:var(--radius);box-shadow:var(--shadow)">
        <svg width="28" height="28" viewBox="0 0 24 24"><path d="M4 5h16M4 10h12M4 15h16M4 20h8"/></svg>
        <div style="margin-top:12px">Text einfügen</div>
        <div style="font:var(--small);color:var(--sub);margin-top:4px">Aus Notizen</div>
      </div>
      <div style="padding:17px 14px;background:var(--card);border-radius:var(--radius);box-shadow:var(--shadow)">
        <svg width="28" height="28" viewBox="0 0 24 24"><path d="M3 7h4l2-3h6l2 3h4v13H3Z"/><circle cx="12" cy="13" r="4"/></svg>
        <div style="margin-top:12px">Foto aufnehmen</div>
        <div style="font:var(--small);color:var(--sub);margin-top:4px">Kochbuchseite</div>
      </div>
      <div style="padding:17px 14px;background:var(--card);border-radius:var(--radius);box-shadow:var(--shadow)">
        <svg width="28" height="28" viewBox="0 0 24 24"><rect x="5" y="2" width="14" height="20" rx="3"/><path d="m7 15 4-4 3 3 3-2M10 19h4"/></svg>
        <div style="margin-top:12px">Bildschirmfoto</div>
        <div style="font:var(--small);color:var(--sub);margin-top:4px">Fotos auswählen</div>
      </div>
      <div style="padding:17px 14px;background:var(--card);border-radius:var(--radius);box-shadow:var(--shadow)">
        <svg width="28" height="28" viewBox="0 0 24 24"><path d="m4 16 13-13 4 4L8 20l-5 1Zm10-10 4 4M13 21h8"/></svg>
        <div style="margin-top:12px">Von Hand</div>
        <div style="font:var(--small);color:var(--sub);margin-top:4px">Immer kostenlos</div>
      </div>
    </section>
    <div style="margin:28px 8px 0;text-align:center;font:var(--small);color:var(--sub)">Instagram, TikTok und Webseiten<br>Auswertung auf deinem iPhone. Ohne Konto.</div>
  </main>
</div>
```

**Produktdetail:** Das ist der Zustand nach verfügbarer beziehungsweise erlaubter Zwischenablageerkennung. Eine automatische, stets dialogfreie Übernahme würde ich nicht versprechen. Der Zähler muss tatsächlich verbleibende Importe anzeigen; das Balkendiagramm darf keine künstliche Verknappung erzeugen.

### 3 Prüfen nach Import: Die unsichere Zutatenmenge erscheint direkt in einer editierbaren Spaltenstruktur mit konkreten Korrekturmöglichkeiten statt unter einem großen Vorschaubild.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="padding:48px 20px 0">
    <header style="display:flex;align-items:center;justify-content:space-between;height:44px">
      <span style="font:var(--heading)">Import prüfen</span>
      <span style="font:var(--action);color:var(--ac)">Abbrechen</span>
    </header>
    <div style="margin-top:16px;font:var(--title);letter-spacing:-1px">Shakshuka</div>
    <div style="font:var(--small);color:var(--sub);margin-top:4px">Instagram · 25 Min. · 2 Portionen</div>
    <section style="margin-top:20px;padding:0 12px 8px;background:var(--card);border-radius:var(--radius);box-shadow:var(--shadow)">
      <div style="display:grid;grid-template-columns:68px 80px 1fr;padding:0 8px;font:var(--small);color:var(--sub);line-height:44px">
        <span>Menge</span><span>Einheit</span><span>Zutat</span>
      </div>
      <div style="padding:0 8px 12px;background:var(--tint);border-radius:16px">
        <div style="display:grid;grid-template-columns:68px 80px 1fr;font:var(--strong);line-height:48px">
          <span>1</span><span>Dose</span><span>Tomaten</span>
        </div>
        <div style="font:var(--small);color:var(--ac);display:flex;align-items:center;gap:7px">
          <svg width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"><circle cx="9" cy="9" r="8"/><path d="M6.5 6a2.5 2.5 0 1 1 4 2c-1 .7-1.5 1-1.5 2M9 13v.3"/></svg>
          Welche Dosengröße?
        </div>
        <div style="margin-top:10px;display:flex;gap:8px;text-align:center;font:var(--action);color:var(--ac)">
          <span style="flex:1;background:var(--card);border-radius:var(--pill);line-height:44px">400 g</span>
          <span style="flex:1;background:var(--card);border-radius:var(--pill);line-height:44px">800 g</span>
          <span style="flex:1;background:var(--card);border-radius:var(--pill);line-height:44px">Andere</span>
        </div>
      </div>
      <div style="display:grid;grid-template-columns:68px 80px 1fr;padding:0 8px;font:var(--body);line-height:48px">
        <span>4</span><span style="color:var(--sub)">Stück</span><span>Eier</span>
      </div>
      <div style="display:grid;grid-template-columns:68px 80px 1fr;padding:0 8px;border-top:var(--rule);font:var(--body);line-height:48px">
        <span>1</span><span style="color:var(--sub)">Stück</span><span>Zwiebel</span>
      </div>
      <div style="display:grid;grid-template-columns:68px 80px 1fr;padding:0 8px;border-top:var(--rule);font:var(--body);line-height:48px">
        <span>1</span><span style="color:var(--sub)">Stück</span><span>Rote Paprika</span>
      </div>
      <div style="display:grid;grid-template-columns:68px 80px 1fr;padding:0 8px;border-top:var(--rule);font:var(--body);line-height:48px">
        <span>2</span><span style="color:var(--sub)">Zehen</span><span>Knoblauch</span>
      </div>
      <div style="display:grid;grid-template-columns:68px 80px 1fr;padding:0 8px;border-top:var(--rule);font:var(--body);line-height:48px">
        <span>1</span><span style="color:var(--sub)">TL</span><span>Kreuzkümmel</span>
      </div>
    </section>
    <div style="display:flex;align-items:center;justify-content:space-between;height:64px;padding:0 18px;margin-top:16px;border-radius:var(--radius);background:var(--card);box-shadow:var(--shadow);font:var(--body)">
      Kochbuch
      <span style="display:flex;align-items:center;gap:10px;color:var(--ac);font:var(--action)">Schnell &amp; warm
        <svg width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.7"><path d="m4 7 5 5 5-5"/></svg>
      </span>
    </div>
  </main>
  <footer style="position:absolute;bottom:40px;left:20px;right:20px">
    <div style="text-align:center;margin-bottom:10px;font:var(--small);color:var(--sub)">Ohne Auswahl bleibt „1 Dose“ erhalten.</div>
    <div style="background:var(--ac);color:var(--onac);border-radius:var(--pill);font:var(--strong);line-height:56px;text-align:center">Rezept speichern</div>
  </footer>
</div>
```

### 4 Rezept: Portionenumrechnung und eine direkt nutzbare Zutatenliste ersetzen das große Titelbild, die Nährwertkästen und die dominante Registerumschaltung.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="padding:48px 20px 0">
    <header style="display:flex;align-items:center;justify-content:space-between;height:44px">
      <span style="width:44px;height:44px;display:grid;place-items:center;background:var(--card);border-radius:var(--pill)">
        <svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"><path d="M20 12H4m7-7-7 7 7 7"/></svg>
      </span>
      <span style="font:var(--action);color:var(--ac);margin-left:auto;padding-right:18px">Zum Plan</span>
      <span style="width:44px;height:44px;display:grid;place-items:center">
        <svg width="26" height="20" fill="currentColor"><circle cx="5" cy="10" r="2"/><circle cx="13" cy="10" r="2"/><circle cx="21" cy="10" r="2"/></svg>
      </span>
    </header>
    <div style="position:relative;margin-top:20px">
      <svg width="76" height="69" viewBox="0 0 76 69" style="position:absolute;right:0;top:-5px;color:var(--ac)" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round">
        <path d="M65 3 42 25l-11 3-12 12M70 8 47 31l-3 10-12 12M35 34 24 45M40 38 29 50"/>
        <path d="M17 31C1 26 6 47 30 51S54 36 32 34 4 41 15 52 48 63 45 50M19 50C7 68 42 70 24 59"/>
      </svg>
      <div style="font:var(--title);letter-spacing:-1px">Zitronenpasta</div>
      <div style="margin-top:6px;color:var(--sub);font:var(--small)">20 Min. · Webseite</div>
    </div>
    <section style="margin-top:24px;background:var(--card);border-radius:var(--radius);box-shadow:var(--shadow);padding:16px 18px;display:flex;align-items:center;gap:12px">
      <span style="font:var(--number)">2</span>
      <span style="font:var(--body);flex:1">Portionen</span>
      <span style="display:grid;place-items:center;width:48px;height:48px;background:var(--tint);color:var(--ac);border-radius:var(--pill)">
        <svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"><path d="M5 12h14"/></svg>
      </span>
      <span style="display:grid;place-items:center;width:48px;height:48px;background:var(--tint);color:var(--ac);border-radius:var(--pill)">
        <svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"><path d="M5 12h14M12 5v14"/></svg>
      </span>
    </section>
    <div style="display:flex;align-items:center;justify-content:space-between;height:52px;margin-top:14px;font:var(--heading)">
      Zutaten
      <span style="font:var(--action);color:var(--ac)">Zum Einkauf</span>
    </div>
    <section style="background:var(--card);padding:4px 18px;border-radius:var(--radius);box-shadow:var(--shadow);font:var(--body)">
      <div style="line-height:46px"><span style="float:right;font-weight:600">200 g</span>Spaghetti</div>
      <div style="line-height:46px;border-top:var(--rule)"><span style="float:right;font-weight:600">2</span>Bio-Zitronen</div>
      <div style="line-height:46px;border-top:var(--rule)"><span style="float:right;font-weight:600">40 g</span>Parmesan</div>
      <div style="line-height:46px;border-top:var(--rule)"><span style="float:right;font-weight:600">2 EL</span>Olivenöl</div>
      <div style="line-height:46px;border-top:var(--rule)"><span style="float:right;font-weight:600">1 Bund</span>Basilikum</div>
      <div style="line-height:46px;border-top:var(--rule)"><span style="float:right;color:var(--sub)">Nach Geschmack</span>Salz</div>
    </section>
    <section style="display:flex;align-items:center;gap:12px;height:64px;padding:0 18px;margin-top:16px;background:var(--card);border-radius:var(--radius);box-shadow:var(--shadow)">
      <span style="font:var(--strong);flex:1">Zubereitung</span>
      <span style="font:var(--small);color:var(--sub)">5 Schritte</span>
      <svg width="20" height="20" fill="none" stroke="var(--sub)" stroke-width="1.7"><path d="m5 8 5 5 5-5"/></svg>
    </section>
  </main>
  <div style="position:absolute;bottom:40px;left:20px;right:20px;background:var(--ac);color:var(--onac);border-radius:var(--pill);font:var(--strong);line-height:56px;text-align:center">Kochen starten</div>
</div>
```

### 5 Kochmodus: Ein großer Fortschrittsring, eine eigenständige Mengenanzeige und beschriftete Großflächen ersetzen die schmalen Fortschrittsbalken und zwei kleinen Richtungstasten.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="padding:48px 20px 0">
    <header style="display:flex;align-items:center;justify-content:space-between;height:48px">
      <span style="font:var(--heading)">Zitronenpasta</span>
      <span style="font:var(--action);color:var(--ac);line-height:48px">Beenden</span>
    </header>
    <div style="width:154px;height:154px;position:relative;margin:26px auto 30px">
      <svg width="154" height="154" viewBox="0 0 154 154" fill="none">
        <circle cx="77" cy="77" r="69" stroke="var(--line)" stroke-width="7"/>
        <circle cx="77" cy="77" r="69" stroke="var(--ac)" stroke-width="7" stroke-linecap="round" stroke-dasharray="260.12 433.54" transform="rotate(-90 77 77)"/>
      </svg>
      <div style="position:absolute;inset:0;display:flex;flex-direction:column;align-items:center;justify-content:center">
        <span style="font:var(--small);color:var(--sub)">Schritt</span>
        <div style="display:flex;align-items:baseline;gap:4px">
          <span style="font:var(--number)">3</span>
          <span style="font:var(--heading);color:var(--sub);font-weight:400">/ 5</span>
        </div>
      </div>
    </div>
    <section style="background:var(--card);border-radius:var(--radius);box-shadow:var(--shadow);padding:22px">
      <div style="display:flex;align-items:center;gap:12px;padding-bottom:18px;border-bottom:var(--rule)">
        <span style="font:var(--number);color:var(--ac)">2</span>
        <span style="font:var(--heading);font-size:23px">Bio-Zitronen</span>
        <svg width="55" height="52" viewBox="0 0 55 52" style="margin-left:auto;color:var(--ac)" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
          <path d="M12 19C21 8 30 12 36 7Q38 5 41 8L44 14C53 26 39 41 22 42Q17 48 13 44L10 39Q1 32 12 19Z"/>
          <path d="M34 11Q18 10 17 2Q30 0 34 11ZM13 25Q16 19 23 18M15 31l1-1M20 33l1-1"/>
        </svg>
      </div>
      <div style="margin-top:21px;font:var(--title);font-size:29px;line-height:39px;letter-spacing:-.65px;font-weight:500">Die Schale fein abreiben. Dann beide Zitronen auspressen.</div>
    </section>
    <div style="margin-top:24px;display:flex;align-items:center;justify-content:center;gap:9px;font:var(--small);color:var(--sub)">
      <svg width="20" height="20" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"><circle cx="10" cy="10" r="4"/><path d="M10 1v2M10 17v2M1 10h2M17 10h2M4 4l1 1m10 10 1 1M4 16l1-1M15 5l1-1"/></svg>
      Bildschirm bleibt an
    </div>
  </main>
  <footer style="position:absolute;bottom:40px;left:20px;right:20px;display:grid;grid-template-columns:122px 1fr;gap:12px;text-align:center">
    <div style="background:var(--card);border:var(--rule);border-radius:var(--pill);font:var(--strong);line-height:66px">Zurück</div>
    <div style="display:flex;align-items:center;justify-content:center;gap:14px;background:var(--ac);color:var(--onac);border-radius:var(--pill);font:var(--heading);height:68px">
      Weiter
      <svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M4 12h16m-7-7 7 7-7 7"/></svg>
    </div>
  </footer>
</div>
```

### 6 Wochenplan: Eine horizontale Siebentageauswahl mit eigener Tagesansicht zeigt alle drei Mahlzeiten und erlaubt ausdrücklich ungeplante Zeiträume statt einer fortlaufenden Abendessenliste.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="padding:48px 20px 0">
    <header style="display:flex;align-items:center;justify-content:space-between;height:48px">
      <span style="font:var(--title);letter-spacing:-1px">Wochenplan</span>
      <span style="font:var(--action);color:var(--ac);line-height:44px">Heute</span>
    </header>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:16px;height:44px;font:var(--strong)">
      <span style="display:grid;place-items:center;width:44px;height:44px">
        <svg width="22" height="22" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round"><path d="m14 4-7 7 7 7"/></svg>
      </span>
      14.–20. Dezember
      <span style="display:grid;place-items:center;width:44px;height:44px">
        <svg width="22" height="22" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round"><path d="m8 4 7 7-7 7"/></svg>
      </span>
    </div>
    <section style="display:grid;grid-template-columns:repeat(7,1fr);text-align:center;margin-top:10px;background:var(--card);padding:8px 0;border-radius:var(--radius);box-shadow:var(--shadow);font:var(--small);color:var(--sub)">
      <div style="padding:8px 0">Mo<div style="font:var(--heading);color:var(--ink);margin-top:5px">14</div><div style="height:5px;width:5px;background:var(--ac);border-radius:var(--pill);margin:7px auto 0"></div></div>
      <div style="padding:8px 0;background:var(--ac);color:var(--onac);border-radius:18px">Di<div style="font:var(--heading);margin-top:5px">15</div><div style="height:5px;width:5px;background:var(--onac);border-radius:var(--pill);margin:7px auto 0"></div></div>
      <div style="padding:8px 0">Mi<div style="font:var(--heading);color:var(--ink);margin-top:5px">16</div></div>
      <div style="padding:8px 0">Do<div style="font:var(--heading);color:var(--ink);margin-top:5px">17</div><div style="height:5px;width:5px;background:var(--ac);border-radius:var(--pill);margin:7px auto 0"></div></div>
      <div style="padding:8px 0">Fr<div style="font:var(--heading);color:var(--ink);margin-top:5px">18</div><div style="height:5px;width:5px;background:var(--ac);border-radius:var(--pill);margin:7px auto 0"></div></div>
      <div style="padding:8px 0">Sa<div style="font:var(--heading);color:var(--ink);margin-top:5px">19</div></div>
      <div style="padding:8px 0">So<div style="font:var(--heading);color:var(--ink);margin-top:5px">20</div></div>
    </section>
    <div style="font:var(--heading);margin:24px 0 12px">Heute, Dienstag</div>
    <section style="padding:0 18px;background:var(--card);border-radius:var(--radius);box-shadow:var(--shadow)">
      <div style="height:94px;display:flex;align-items:center;justify-content:space-between">
        <div><div style="font:var(--small);color:var(--sub)">Frühstück</div><div style="font:var(--body);color:var(--sub);margin-top:5px">Nicht geplant</div></div>
        <span style="color:var(--ac);font:var(--action);line-height:48px">+ Wählen</span>
      </div>
      <div style="height:96px;display:flex;align-items:center;justify-content:space-between;border-top:var(--rule)">
        <div><div style="font:var(--small);color:var(--sub)">Mittagessen</div><div style="font:var(--heading);margin-top:5px">Ofenfeta</div></div>
        <div style="font:var(--small);color:var(--sub)">35 Min.</div>
      </div>
      <div style="height:96px;display:flex;align-items:center;justify-content:space-between;border-top:var(--rule)">
        <div><div style="font:var(--small);color:var(--sub)">Abendessen</div><div style="font:var(--heading);margin-top:5px">Zitronenpasta</div></div>
        <div style="font:var(--small);color:var(--sub)">20 Min.</div>
      </div>
    </section>
    <div style="margin-top:22px;font:var(--strong);background:var(--ac);color:var(--onac);border-radius:var(--pill);text-align:center;line-height:56px">Zutaten auf die Einkaufsliste</div>
    <div style="text-align:center;font:var(--small);color:var(--sub);margin-top:10px">Für beide geplanten Mahlzeiten</div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:58px 90px 92px 60px 70px;justify-content:center;text-align:center;height:82px;padding-top:8px;background:var(--card);border-top:var(--rule);font:var(--tab);color:var(--sub);fill:none;stroke:currentColor;stroke-width:1.7;stroke-linejoin:round;stroke-linecap:round">
    <span><svg width="24" height="24"><path d="M3 10 12 3l9 7v11h-6v-7H9v7H3Z"/></svg><br>Start</span>
    <span><svg width="24" height="24"><path d="M12 6Q7 3 2 5v15q5-2 10 1 5-3 10-1V5q-5-2-10 1v15"/></svg><br>Kochbücher</span>
    <span style="background:var(--tint);color:var(--ac);border-radius:var(--pill);font:var(--small);font-weight:600;line-height:46px;height:46px">+ Rezept</span>
    <span style="color:var(--ac)"><svg width="24" height="24"><rect x="3" y="5" width="18" height="16" rx="4"/><path d="M7 3v5m10-5v5M3 11h18"/></svg><br>Plan</span>
    <span><svg width="24" height="24"><path d="M5 8h14l2 13H3ZM8 10V7a4 4 0 0 1 8 0v3"/></svg><br>Einkauf</span>
  </nav>
</div>
```

### 7 Einkaufsliste: Zusammengefasste Zutaten mit nachvollziehbaren Einzelmengen und rechts erreichbaren Abhakflächen ersetzen die wiederholten Einzelpositionen je Rezept.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="padding:48px 20px 0">
    <header style="font:var(--title);letter-spacing:-1px;line-height:48px">Einkaufsliste</header>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:10px;height:54px">
      <div style="display:flex;align-items:baseline;gap:8px">
        <span style="font:var(--number)">4</span>
        <span style="font:var(--body);color:var(--sub)">von 6 offen</span>
      </div>
      <span style="display:flex;align-items:center;gap:8px;font:var(--small);font-weight:600;background:var(--card);padding:0 14px;height:44px;border-radius:var(--pill);box-shadow:var(--shadow)">
        Nach Gang
        <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="1.6"><path d="m3 6 5 5 5-5"/></svg>
      </span>
    </div>
    <div style="height:5px;margin-top:14px;border-radius:var(--pill);background:var(--line)">
      <div style="height:5px;width:33.33%;border-radius:var(--pill);background:var(--ac)"></div>
    </div>
    <div style="font:var(--heading);margin:24px 0 12px">Obst &amp; Gemüse</div>
    <section style="padding:0 16px;background:var(--card);border-radius:var(--radius);box-shadow:var(--shadow)">
      <div style="display:flex;align-items:center;justify-content:space-between;height:104px">
        <div>
          <div style="font:var(--heading)">3 Zitronen</div>
          <div style="font:var(--small);color:var(--ac);margin-top:5px">aus 2 Rezepten</div>
        </div>
        <svg width="36" height="56" fill="none" stroke="var(--ac)" stroke-width="1.6"><path d="M3 28C20 28 12 10 34 10M3 28C20 28 12 46 34 46"/><circle cx="3" cy="28" r="2" fill="var(--ac)"/></svg>
        <div style="font:var(--small);line-height:36px;color:var(--sub)">2 · Pasta<br>1 · Ofenfeta</div>
        <span style="width:44px;height:56px;display:grid;place-items:center">
          <svg width="30" height="30" fill="none" stroke="var(--sub)" stroke-width="1.5"><circle cx="15" cy="15" r="13"/></svg>
        </span>
      </div>
      <div style="display:flex;align-items:center;justify-content:space-between;height:74px;border-top:var(--rule)">
        <div style="font:var(--strong)">2 Zucchini<div style="font:var(--small);color:var(--sub);margin-top:3px">Ofenfeta</div></div>
        <span style="width:44px;height:56px;display:grid;place-items:center">
          <svg width="30" height="30" fill="none" stroke="var(--sub)" stroke-width="1.5"><circle cx="15" cy="15" r="13"/></svg>
        </span>
      </div>
      <div style="display:flex;align-items:center;justify-content:space-between;height:74px;border-top:var(--rule)">
        <div style="font:var(--strong)">1 Bund Basilikum<div style="font:var(--small);color:var(--sub);margin-top:3px">Zitronenpasta</div></div>
        <span style="width:44px;height:56px;display:grid;place-items:center">
          <svg width="30" height="30" fill="none" stroke="var(--sub)" stroke-width="1.5"><circle cx="15" cy="15" r="13"/></svg>
        </span>
      </div>
    </section>
    <div style="font:var(--heading);margin:22px 0 12px">Kühlregal</div>
    <section style="display:flex;align-items:center;justify-content:space-between;height:76px;padding:0 16px;background:var(--card);border-radius:var(--radius);box-shadow:var(--shadow)">
      <div style="font:var(--strong)">200 g Feta<div style="font:var(--small);color:var(--sub);margin-top:3px">Ofenfeta</div></div>
      <span style="width:44px;height:56px;display:grid;place-items:center">
        <svg width="30" height="30" fill="none" stroke="var(--sub)" stroke-width="1.5"><circle cx="15" cy="15" r="13"/></svg>
      </span>
    </section>
    <div style="margin-top:14px;height:48px;display:flex;align-items:center;justify-content:center;gap:10px;font:var(--action);color:var(--ac)">
      2 erledigte Artikel anzeigen
      <svg width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.6"><path d="m4 7 5 5 5-5"/></svg>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:58px 90px 92px 60px 70px;justify-content:center;text-align:center;height:82px;padding-top:8px;background:var(--card);border-top:var(--rule);font:var(--tab);color:var(--sub);fill:none;stroke:currentColor;stroke-width:1.7;stroke-linejoin:round;stroke-linecap:round">
    <span><svg width="24" height="24"><path d="M3 10 12 3l9 7v11h-6v-7H9v7H3Z"/></svg><br>Start</span>
    <span><svg width="24" height="24"><path d="M12 6Q7 3 2 5v15q5-2 10 1 5-3 10-1V5q-5-2-10 1v15"/></svg><br>Kochbücher</span>
    <span style="background:var(--tint);color:var(--ac);border-radius:var(--pill);font:var(--small);font-weight:600;line-height:46px;height:46px">+ Rezept</span>
    <span><svg width="24" height="24"><rect x="3" y="5" width="18" height="16" rx="4"/><path d="M7 3v5m10-5v5M3 11h18"/></svg><br>Plan</span>
    <span style="color:var(--ac)"><svg width="24" height="24"><path d="M5 8h14l2 13H3ZM8 10V7a4 4 0 0 1 8 0v3"/></svg><br>Einkauf</span>
  </nav>
</div>
```

**Bewusste Ausnahme beim Hauptknopf:** Im Supermarkt ist das Abhaken die Hauptaktion. Ein zusätzlicher großer blauer Knopf wie „Einkauf abschließen“ würde hier eine nicht verlangte Funktion erfinden und wertvollen Platz beanspruchen. Ich würde ihn nicht einbauen. Die gesamte jeweilige Artikelzeile sollte in der nativen Umsetzung als Berührungsfläche dienen, nicht nur der sichtbare Kreis.

**Fachliche Bedingung:** Zusammenzählen nur bei tatsächlich kompatiblen Zutaten und Einheiten. „1 Dose Tomaten“ ohne bekannte Größe darf nicht stillschweigend mit „400 g Tomaten“ zu „800 g“ verrechnet werden. Der Mengenbogen muss echte, nachvollziehbare Ausgangsmengen darstellen.

### 8 Kochbücher: Eine große Gesamtübersicht und eine einspaltige Sammlungsliste mit Rezeptvorschau ersetzen das gleichförmige Raster aus sechs Bildkacheln.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="padding:48px 20px 0">
    <header style="display:flex;align-items:center;justify-content:space-between;height:48px">
      <span style="font:var(--title);letter-spacing:-1px">Kochbücher</span>
      <span style="width:44px;height:44px;display:grid;place-items:center;background:var(--card);border-radius:var(--pill);box-shadow:var(--shadow)">
        <svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"><circle cx="10" cy="10" r="7"/><path d="m15 15 6 6"/></svg>
      </span>
    </header>
    <section style="height:134px;margin-top:18px;padding:0 20px;background:var(--tint);border-radius:var(--radius);display:flex;align-items:center;justify-content:space-between">
      <div>
        <div style="display:flex;align-items:baseline;gap:9px">
          <span style="font:var(--number);color:var(--ac);font-size:52px">42</span>
          <span style="font:var(--heading)">Rezepte</span>
        </div>
        <div style="display:flex;align-items:center;gap:7px;color:var(--ac);font:var(--action);margin-top:9px">
          Alle ansehen
          <svg width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round"><path d="M2 9h14m-6-6 6 6-6 6"/></svg>
        </div>
      </div>
      <svg width="108" height="98" viewBox="0 0 108 98" fill="none" stroke="var(--ac)" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
        <path d="M53 28Q31 12 8 21v56q25-8 45 8 20-16 46-8V21Q76 12 53 28v57"/>
        <path d="M17 32q15-4 27 5M17 44q15-4 27 5M17 56q11-3 20 2M66 62q9-5 23-4"/>
        <path d="M84 5 71 28l-7 3-5 10M89 8 76 31l1 7-5 10M69 35l-5 9M73 38l-5 9"/>
        <path d="M58 36c-9 0-6 13 10 14s14-10 1-11-20 8-5 15"/>
      </svg>
    </section>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:20px;height:44px;font:var(--heading)">
      Meine Sammlungen
      <span style="font:var(--small);color:var(--sub)">5 Kochbücher</span>
    </div>
    <section style="padding:0 18px;background:var(--card);border-radius:var(--radius);box-shadow:var(--shadow)">
      <div style="height:66px;display:flex;align-items:center;justify-content:space-between">
        <div style="font:var(--strong)">Schnell &amp; warm<div style="font:var(--small);color:var(--sub)">Zuletzt: Shakshuka</div></div>
        <span style="font:var(--heading);font-weight:400;color:var(--sub)">12</span>
      </div>
      <div style="height:66px;display:flex;align-items:center;justify-content:space-between;border-top:var(--rule)">
        <div style="font:var(--strong)">Backen<div style="font:var(--small);color:var(--sub)">Zuletzt: Omas Apfelkuchen</div></div>
        <span style="font:var(--heading);font-weight:400;color:var(--sub)">9</span>
      </div>
      <div style="height:66px;display:flex;align-items:center;justify-content:space-between;border-top:var(--rule)">
        <div style="font:var(--strong)">Sonntag<div style="font:var(--small);color:var(--sub)">Zuletzt: Pilzrisotto</div></div>
        <span style="font:var(--heading);font-weight:400;color:var(--sub)">7</span>
      </div>
      <div style="height:66px;display:flex;align-items:center;justify-content:space-between;border-top:var(--rule)">
        <div style="font:var(--strong)">Weihnachtsbäckerei<div style="font:var(--small);color:var(--sub)">Zuletzt: Vanillekipferl</div></div>
        <span style="font:var(--heading);font-weight:400;color:var(--sub)">6</span>
      </div>
      <div style="height:66px;display:flex;align-items:center;justify-content:space-between;border-top:var(--rule)">
        <div style="font:var(--strong)">Für Gäste<div style="font:var(--small);color:var(--sub)">Zuletzt: Zitronenpasta</div></div>
        <span style="font:var(--heading);font-weight:400;color:var(--sub)">5</span>
      </div>
    </section>
    <div style="margin-top:20px;text-align:center;background:var(--ac);color:var(--onac);border-radius:var(--pill);font:var(--strong);line-height:56px">Kochbuch anlegen</div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:58px 90px 92px 60px 70px;justify-content:center;text-align:center;height:82px;padding-top:8px;background:var(--card);border-top:var(--rule);font:var(--tab);color:var(--sub);fill:none;stroke:currentColor;stroke-width:1.7;stroke-linejoin:round;stroke-linecap:round">
    <span><svg width="24" height="24"><path d="M3 10 12 3l9 7v11h-6v-7H9v7H3Z"/></svg><br>Start</span>
    <span style="color:var(--ac)"><svg width="24" height="24"><path d="M12 6Q7 3 2 5v15q5-2 10 1 5-3 10-1V5q-5-2-10 1v15"/></svg><br>Kochbücher</span>
    <span style="background:var(--tint);color:var(--ac);border-radius:var(--pill);font:var(--small);font-weight:600;line-height:46px;height:46px">+ Rezept</span>
    <span><svg width="24" height="24"><rect x="3" y="5" width="18" height="16" rx="4"/><path d="M7 3v5m10-5v5M3 11h18"/></svg><br>Plan</span>
    <span><svg width="24" height="24"><path d="M5 8h14l2 13H3ZM8 10V7a4 4 0 0 1 8 0v3"/></svg><br>Einkauf</span>
  </nav>
</div>
```

## 3. A–F-Selbstbewertung

**Bewertungsgrundlage:** Die Gewichtungen A25, B20, C15, D10, E20, F10 sind vorgegeben. Die konkreten Bedeutungen der sechs Buchstaben und die Definition der sechs Aufbau-Punkte fehlen in den übermittelten Unterlagen. Ich verwende deshalb folgende ausdrücklich eigene Arbeitsdefinitionen, nicht angeblich verbindliche Projektdefinitionen.

| Kriterium | Max. | Arbeitsdefinition |
|---|---:|---|
| A | 25 | Einhaltung des Designstandards, Leichtigkeit, visuelle Qualität |
| B | 20 | Produktfunktion und Erfüllung des jeweiligen Bildschirmzwecks |
| C | 15 | Strukturelle Eigenständigkeit gegenüber dem Vergleichsbild |
| D | 10 | Markeneigenständigkeit und Wiedererkennbarkeit |
| E | 20 | Bedienbarkeit, Lesbarkeit, Zielgrößen, Einsatzbedingungen |
| F | 10 | Umsetzungskonsistenz, Lokalisierbarkeit und technische Robustheit |
| **Gesamt** | **100** | |

### Selbstbewertung je Bildschirm

Alle Punkte sind **Schätzungen des Entwurfs**, keine Testergebnisse.

| Nr. | Bildschirm | A /25 | B /20 | C /15 | D /10 | E /20 | F /10 | Gesamt /100 |
|---:|---|---:|---:|---:|---:|---:|---:|---:|
| 1 | Start | 22 | 18 | 14 | 9 | 17 | 7 | **87** |
| 2 | Rezept speichern | 22 | 19 | 14 | 6 | 18 | 7 | **86** |
| 3 | Prüfen nach Import | 21 | 18 | 14 | 7 | 17 | 7 | **84** |
| 4 | Rezept | 22 | 18 | 13 | 8 | 18 | 8 | **87** |
| 5 | Kochmodus | 23 | 19 | 14 | 8 | 19 | 8 | **91** |
| 6 | Wochenplan | 22 | 18 | 15 | 7 | 17 | 7 | **86** |
| 7 | Einkaufsliste | 21 | 19 | 14 | 9 | 18 | 7 | **88** |
| 8 | Kochbücher | 22 | 17 | 14 | 8 | 17 | 8 | **86** |
| | **Mittelwert** | **21,9** | **18,3** | **14,0** | **7,8** | **17,6** | **7,4** | **86,9** |

### Prüfung des strukturellen Abstands

Meine sechs Vergleichspunkte sind: **① Kopfbereich, ② primärer Inhaltsaufbau, ③ Gruppierung der Informationen, ④ Darstellung einzelner Datensätze, ⑤ Hauptaktion, ⑥ Navigation beziehungsweise Bildschirmwechsel.**

Reine Farb- und Schriftänderungen zähle ich ausdrücklich nicht als strukturelle Unterschiede.

| Nr. | Abweichende Punkte | Anzahl | Wesentliche Unterschiede |
|---:|---|---:|---|
| 1 | ①②③④⑤⑥ | **6/6** | Integrierte Suche, illustrierte Tageskarte, Mengenbogen, einspaltige Historie, direkter Kochstart, neue Menüleiste |
| 2 | ①②③④⑤⑥ | **6/6** | Vollbild statt Sheet, erkannter Link als Hauptinhalt, Kontingentanzeige, Eingaberaster, direkter Import, Schließen im Kopf |
| 3 | ①②③④⑤ | **5/6** | Prüfkopf, kein großes Vorschaubild, unsichere Menge zuerst, Spalteneditor, Speichern unten |
| 4 | ①②③④⑤ | **5/6** | Kopfaktionen, kompakter Rezeptkopf, Portionssteuerung, Mengen rechts, Zubereitung als aufklappbarer Abschnitt |
| 5 | ①②③④⑤⑥ | **6/6** | Beenden rechts, Fortschrittsring, zentrale Schrittkarte, Mengenanzeige vor Anweisung, große beschriftete Aktionen, neue Schrittnavigation |
| 6 | ①②③④⑤⑥ | **6/6** | Heute-Steuerung, Wochenauswahl horizontal, Tagesansicht, Mahlzeitenplätze, Einkaufsübergabe, neue Menüleiste |
| 7 | ①②③④⑥ | **5/6** | Fortschrittsübersicht, Sortierauswahl, gruppierte Karten, Mengenbogen und zusammengefasste Artikel, neue Menüleiste |
| 8 | ①②③④⑤⑥ | **6/6** | Suchsymbol, große Gesamtübersicht, Sammlungsliste, Rezeptvorschau, Anlegen unten, neue Menüleiste |

Damit überschreiten alle acht Entwürfe nach dieser Arbeitsdefinition die geforderte Schwelle von drei Punkten. Eine verbindliche Abnahme anhand eines anderen projektinternen Sechs-Punkte-Rasters ist damit nicht vorweggenommen.

### Strenge Gegenprüfung

| Nr. | Größte verbleibende Schwäche | Konsequenz vor Freigabe |
|---:|---|---|
| 1 | Die Rezeptliste verliert ohne echte Rezeptfotos an Appetitlichkeit und visueller Wiedererkennung. | Mit echten, lokal verfügbaren Rezeptfotos gegen die typografische Variante testen. Den Mengenbogen behalten. |
| 2 | Die vier Eingabekarten können bei längeren französischen und portugiesischen Bezeichnungen eng werden. | Mehrzeilige Beschriftungen und flexible Kartenhöhen vorsehen. Import nach verweigertem Zwischenablagezugriff testen. |
| 3 | Der Spalteneditor ist bei langen Zutatenbezeichnungen der kritischste Bildschirm. | Mehrzeilige Zutaten, numerische Tastatur, Einheitenwechsel, zusätzliche Zutaten und offene Tastatur prüfen. |
| 4 | Fehlendes großes Rezeptfoto verbessert die Informationsdichte, kann aber die emotionale Bindung verschlechtern. | Vorhandene Originalfotos optional zugänglich machen. Keine erfundenen Nährwerte ergänzen. |
| 5 | Die große Schrift funktioniert für den gezeigten Schritt, nicht automatisch für lange importierte Anweisungen. | Lange Schritte scrollbar machen, Bedientasten festhalten und aus 50–70 cm Entfernung testen. |
| 6 | Die Tagesansicht ist deutlich übersichtlicher, kostet aber den direkten Vergleich mehrerer Abendessen. | Prüfen, ob die Orientierungspunkte unter den Wochentagen für die Wochenübersicht genügen. |
| 7 | Zwei Herkunftsrezepte passen gut; fünf Herkunftsrezepte würden die Zeile überladen. | Bei mehr als zwei Quellen kompakte Zusammenfassung und aufklappbare Aufschlüsselung verwenden. |
| 8 | Eine rein typografische Sammlungsliste ist effizient, wirkt aber weniger persönlich als echte Kochbuchcover. | Optional ein eigenes lokales Cover zulassen, ohne zum zweispaltigen Vergleichsraster zurückzukehren. |

### Freigabeurteil

| Pflichtprüfung | Status |
|---|---|
| Erlaubte Hintergrund- und Akzentfarben | Nach Codeprüfung eingehalten |
| Systemschrift, feine Karten, Rundungen | Nach Codeprüfung eingehalten |
| Keine verbotenen Retro-Elemente | Nach Codeprüfung eingehalten |
| Zwei Markenzeichen auf Start | Vorhanden |
| Keine schwarze Menüleiste mit rundem Plus | Eingehalten |
| Abstand zum Vergleichsbild | Nach eigener Arbeitsdefinition eingehalten |
| Kobaltblau im Stilregister frei | **Offen** |
| Darstellung aller acht Sprachen | **Nicht getestet** |
| Automatische Prüfung der HTML-Größen und Bildschirmüberläufe | **Nicht durchgeführt** |
| Gerätesichtprüfung und tatsächliche Berührungsziele | **Nicht durchgeführt** |
| Vorgeschriebener unabhängiger Blindtest | **Nicht durchgeführt** |

**Mein Urteil: starker Kandidat für die nächste Entwurfsrunde, noch kein freigegebener Platz 1.** Der Kochmodus ist der funktional stärkste Bildschirm. Der Mengenbogen ist das überzeugendste Markenzeichen, weil er eine echte Produktleistung erklärt. Das größte gestalterische Risiko ist dagegen die fehlende kulinarische Bildwelt: Eine Rezepte-App darf leicht wie Cal AI sein, sollte aber nicht wie ein Finanz- oder Produktivitätswerkzeug wirken. Genau diesen Punkt würde ich vor der endgültigen Auswahl am strengsten prüfen.
