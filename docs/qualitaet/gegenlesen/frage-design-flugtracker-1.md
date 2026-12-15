# Gegenlesen: frage-design-flugtracker-1

Stand: 2026-12-15 01:13 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-flugtracker-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-flugtracker-soll.md docs/qualitaet/gegenlesen/eingabe/design-flugtracker/claude-1.jpg docs/qualitaet/gegenlesen/eingabe/design-flugtracker/claude-2.jpg docs/qualitaet/gegenlesen/eingabe/design-flugtracker/claude-3.jpg docs/qualitaet/gegenlesen/eingabe/design-flugtracker/claude-4.jpg docs/qualitaet/gegenlesen/eingabe/design-flugtracker/claude-5.jpg docs/qualitaet/gegenlesen/eingabe/design-flugtracker/claude-6.jpg docs/qualitaet/gegenlesen/eingabe/design-flugtracker/marktfuehrer-1.jpg docs/qualitaet/gegenlesen/eingabe/design-flugtracker/marktfuehrer-2.jpg docs/qualitaet/gegenlesen/eingabe/design-flugtracker/marktfuehrer-3.jpg docs/qualitaet/gegenlesen/eingabe/design-flugtracker/marktfuehrer-4.jpg docs/qualitaet/gegenlesen/eingabe/design-flugtracker/marktfuehrer-5.jpg docs/qualitaet/gegenlesen/eingabe/design-flugtracker/marktfuehrer-6.jpg · geschätzte Kosten: 1.09 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

# Teil 1: Eigene Entwürfe (unabhängig)

## Grundstil: „Lotlinie“

**Inspiration:** Vermessungsmarkierungen auf dem Flughafenvorfeld, Flugplanbücher und die Typografie technischer Beschilderung. Keine Weltkarte, keine romantisierte Reisegrafik. Die Gestaltung folgt dem Prinzip: **Zeit ist die wichtigste Information, der Anschluss die wichtigste Beziehung.**

Ich würde Startbahn nicht als schönere Alternative zu Flighty positionieren, sondern als deutsches Arbeitsinstrument für die eigene Reise. Der Unterschied muss auch ohne Logo erkennbar sein.

### Gestaltungsentscheidungen

| Merkmal | Entscheidung | Begründung |
|---|---|---|
| Grundfläche | Helles, leicht violettes Papier | Eigenständig gegenüber den fünf ausgeschlossenen Farbwelten |
| Schriftfarbe | Sehr dunkles Pflaumenschwarz | Hoher Kontrast ohne die Härte von Reinweiß auf Schwarz |
| Primärfarbe | Technisches Violett | Handlungen, aktive Auswahl, Fluginformationen |
| Zweitfarbe | Helles Chartreuse | Markierung besonders wichtiger Informationen, nicht Dekoration |
| Überschriften | Barlow Condensed Bold | Schmale Beschilderungstypografie mit hoher Wiedererkennbarkeit |
| Leseschrift | IBM Plex Sans | Sachlich, gut differenzierte Zeichen, geeignet für Datentabellen |
| Markenzeichen 1 | Klappziffern mit horizontaler Trennfuge | Wiedererkennung bei Zeitangaben |
| Markenzeichen 2 | Perforierter Kontrollabschnitt | Zusammengehörige Fluginformationen im Detail |
| Markenzeichen 3 | Doppelte schräge Vermessungsmarke | Eigenes kleines Signet, auch als App-Icon weiterentwickelbar |
| Flächen | Linien und Satzspiegel statt schwebender Karten | Informationen bleiben sichtbar zusammenhängend |

**Bewusster Widerspruch zum Soll:** Den Bordkarten-Abriss verwende ich ausschließlich dort, wo tatsächlich ein Kontrollabschnitt sinnvoll ist. Wer jede Ergebnisliste, Statistik und Preisoption perforiert, macht aus einem Markenzeichen eine Schablone.

### CSS-Grundwerte

```css
--bg: #f2effb;
--fg: #251c33;
--mute: #645975;
--ac: #5634a8;
--ac2: #d5f36a;
--card: #ffffff;
--line: #b9aecb;
--radius: 3px;
--font: "IBM Plex Sans", sans-serif;
--font-head: "Barlow Condensed", sans-serif;
--onac: #ffffff;
--lw: 1px;
```

### Prüfgrundlage und Grenzen

| Kennzeichnung | Bedeutung |
|---|---|
| **[S] Sicher** | Direkt aus den gelieferten Bildschirmfotos, dem Soll oder rechnerisch ableitbar |
| **[G] Gedächtniswissen** | Fachwissen ohne aktuelle externe Überprüfung |
| **[E] Einschätzung** | Eigene Designentscheidung, Bewertung oder Prognose |

- **[S]** Das Soll widerspricht sich beim Menü. Ich verwende die ausdrücklich beauftragten **fünf** Menüpunkte einschließlich Rechte.
- **[S]** Die gelieferten Flighty-Abbildungen sind Nachzeichnungen. Mein Vergleich bezieht sich ausschließlich darauf, nicht auf eine behauptete aktuelle Originalversion.
- **[S]** Die geforderten sechs sichtbaren und sechs Aufbau-Merkmale sind nicht einzeln definiert. Ich operationalisiere sie unten.
- **[E]** Alle Flugzeiten, Flugzeugzuordnungen, Statistiken und Verspätungsfälle sind Demonstrationsdaten, keine verifizierten Flugdaten. Die Flugnummern und Strecken folgen der Vorgabe.
- Die HTML-Blöcke sind jeweils eigenständig angelegt, einschließlich Google-Fonts-Import, CSS-Variablen und eingebettetem SVG. Keine Skripte, keine externen Bilder. Moderne CSS-Verschachtelung vorausgesetzt. **Ich konnte die Entwürfe hier nicht rendern oder auf einem iPhone vermessen.** Eine pixelgenaue Abnahme behaupte ich deshalb nicht.

**Abstandsprüfung:** Sichtbar vergleiche ich Farbwelt, Typografie, Flächenform, Bildsprache, Informationsmarkierung und Navigation. Beim Aufbau vergleiche ich Kopfbereich, Hauptinformation, Gruppierung, Leseführung, Handlungsposition und Menüstruktur.

---

## Bildschirm 1 – Start „Ihre Flüge“

### Bildschirm 1 Variante X: Abflugschalter

Anders als Flighty eröffnet keine große Karte den Bildschirm, sondern die unmittelbar benötigte Abflugzeit mit Gate und anschließendem Umsteigeplan.

```html
<div class="lot1x">
<style>
@import url('https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@700&family=IBM+Plex+Sans:wght@400;600;700&display=swap');
.lot1x{
--bg:#f2effb;--fg:#251c33;--mute:#645975;--ac:#5634a8;--ac2:#d5f36a;--card:#fff;--line:#b9aecb;--radius:3px;--font:"IBM Plex Sans",sans-serif;--font-head:"Barlow Condensed",sans-serif;--onac:#fff;--lw:1px;
--rule:var(--lw) solid var(--line);
position:relative;box-sizing:border-box;width:390px;height:844px;padding:39px 19px 0;background:var(--bg);color:var(--fg);font:16px/1.3 var(--font);font-variant-numeric:tabular-nums;
& header,& .row{display:flex;align-items:center;justify-content:space-between}
& header{font:700 19px var(--font-head);letter-spacing:1.5px}
& mark{background:var(--ac2);color:var(--fg);padding:3px 7px;font:600 12px var(--font)}
& h1{font:700 43px/1 var(--font-head);margin:21px 0 15px}
& small{display:block;color:var(--mute);font:600 13px/1.4 var(--font);letter-spacing:.5px}
& .tabs{display:flex;gap:25px;border-bottom:var(--rule);color:var(--mute);margin-bottom:21px}
& .tabs b{color:var(--ac);border-bottom:3px solid var(--ac);padding-bottom:12px}
& time{display:flex;align-items:center;gap:3px;font:700 58px/1 var(--font-head);margin:6px 0}
& time b{position:relative;background:var(--fg);color:var(--onac);padding:1px 6px 5px;border-radius:var(--radius)}
& time b:after{content:"";position:absolute;inset:49% 0 auto;border-top:var(--lw) solid var(--mute)}
& .gate{font:700 37px var(--font-head);text-align:right}
& .route{font:700 33px var(--font-head);margin-top:10px}
& .connection{border-block:var(--rule);padding:16px 0;margin:19px 0}
& .strip{display:flex;height:35px;margin:10px 0;font:600 13px/35px var(--font);text-align:center}
& .strip span:first-child{flex:32;background:var(--ac);color:var(--onac)}
& .strip span:nth-child(2){flex:20;background:var(--line)}
& .strip b{flex:58;background:var(--ac2)}
& .next{padding:12px 0;border-bottom:var(--rule)}
& button{width:100%;height:49px;border:var(--lw) solid var(--ac);background:var(--bg);color:var(--ac);font:600 16px var(--font);margin-top:19px;border-radius:var(--radius)}
& nav{position:absolute;inset:auto 0 0;height:82px;display:grid;grid-template-columns:repeat(5,1fr);border-top:var(--rule);text-align:center;font:600 14px/53px var(--font);color:var(--mute)}
& nav b{color:var(--ac);border-top:4px solid var(--ac);line-height:45px}
}
</style>
<header><span><svg width="25" height="17" viewBox="0 0 25 17"><path d="M1 17L9 0H15L7 17ZM12 17L20 0H25L17 17Z" fill="var(--ac)"/></svg> STARTBAHN</span><mark>BEISPIEL</mark></header>
<h1>Ihre Flüge</h1>
<section class="tabs"><b>Kommend · 2</b><span>Vergangen</span></section>
<small>DIENSTAG, 15. DEZEMBER · OS 111</small>
<section class="row">
<time aria-label="06:50 Uhr"><b>0</b><b>6</b>:<b>5</b><b>0</b></time>
<section class="gate"><small>GATE</small>F 27</section>
</section>
<section class="row route"><span>VIE → FRA</span><span>08:15</span></section>
<section class="row"><small>Wien · Terminal 3</small><small>Frankfurt · Ankunft</small></section>
<section class="connection">
<section class="row"><strong>Umstieg in Frankfurt</strong><b>1 h 50</b></section>
<section class="strip"><span>Weg 32′</span><span>20′</span><b>58′ Puffer</b></section>
<section class="row"><small>Weg + 20 Min. vor Boarding</small><mark>GUT</mark></section>
<small>Geschätzte Reserve, keine Garantie.</small>
</section>
<small>WEITERFLUG · GLEICHER TAG</small>
<section class="next">
<section class="row"><strong>10:05 &nbsp; FRA → JFK</strong><b>12:55</b></section>
<section class="row"><small>LH 400 · New York</small><small>Ortszeiten</small></section>
</section>
<button>+ Flug hinzufügen</button>
<nav><b>Flüge</b><span>Suche</span><span>Rechte</span><span>Logbuch</span><span>Ich</span></nav>
</div>
```

**Stärke [E]:** Der Bildschirm beantwortet in wenigen Blicken „Wann? Wo? Schaffe ich den Anschluss?“.

**Schwäche [E]:** Die starke Gewichtung des nächsten Abflugs verdrängt bei vielen Buchungen die Übersicht.

### Bildschirm 1 Variante Y: Reiseachse

Anders als Flightys getrennte Flugkarten werden zusammengehörige Flüge als durchgehender Reiseweg mit dem Umstieg als eigenständigem Ereignis dargestellt.

```html
<div class="lot1y">
<style>
@import url('https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@700&family=IBM+Plex+Sans:wght@400;600;700&display=swap');
.lot1y{
--bg:#f2effb;--fg:#251c33;--mute:#645975;--ac:#5634a8;--ac2:#d5f36a;--card:#fff;--line:#b9aecb;--radius:3px;--font:"IBM Plex Sans",sans-serif;--font-head:"Barlow Condensed",sans-serif;--onac:#fff;--lw:1px;
--rule:var(--lw) solid var(--line);
position:relative;box-sizing:border-box;width:390px;height:844px;padding:39px 19px 0;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font);font-variant-numeric:tabular-nums;
& header,& .row{display:flex;justify-content:space-between;align-items:center}
& header{font:700 19px var(--font-head);letter-spacing:1.5px}
& mark{background:var(--ac2);color:var(--fg);padding:3px 7px;font:600 12px var(--font)}
& h1{font:700 43px/1 var(--font-head);margin:22px 0 17px}
& small{display:block;font:600 13px/1.4 var(--font);color:var(--mute)}
& .tabs{display:flex;gap:24px;border-bottom:var(--rule);padding-bottom:12px;color:var(--mute)}
& .tabs b{color:var(--ac)}
& h2{font:700 31px/1.1 var(--font-head);margin:19px 0 5px}
& .axis{position:relative;margin:21px 0 15px}
& .axis svg{position:absolute;top:12px;left:86px}
& .stop{display:grid;grid-template-columns:79px 1fr;gap:28px;min-height:84px;position:relative}
& .stop strong{font:700 25px/1.1 var(--font-head)}
& .stop time{font:700 27px/1 var(--font-head)}
& time b{position:relative;background:var(--fg);color:var(--onac);padding:0 2px 2px;margin-right:1px;border-radius:var(--radius)}
& time b:after{content:"";position:absolute;inset:50% 0 auto;border-top:var(--lw) solid var(--mute)}
& .change{margin:0 0 20px 107px;padding:10px 12px;background:var(--ac2);border-left:4px solid var(--ac);position:relative}
& .change small{color:var(--fg)}
& .past{border-top:var(--rule);padding-top:15px}
& button{background:var(--ac);color:var(--onac);font:600 15px var(--font);border:0;padding:13px 15px;border-radius:var(--radius)}
& nav{position:absolute;inset:auto 0 0;height:82px;display:grid;grid-template-columns:repeat(5,1fr);border-top:var(--rule);text-align:center;font:600 14px/53px var(--font);color:var(--mute)}
& nav b{color:var(--ac);border-top:4px solid var(--ac);line-height:45px}
}
</style>
<header><span><svg width="25" height="17" viewBox="0 0 25 17"><path d="M1 17L9 0H15L7 17ZM12 17L20 0H25L17 17Z" fill="var(--ac)"/></svg> STARTBAHN</span><mark>BEISPIEL</mark></header>
<section class="row"><h1>Ihre Flüge</h1><button>+ Hinzufügen</button></section>
<section class="tabs"><b>Kommend · 2</b><span>Vergangen</span></section>
<h2>Wien bis New York</h2>
<small>DI · 15.12.2026 &nbsp; / &nbsp; 1 UMSTIEG</small>
<section class="axis">
<svg width="18" height="355" viewBox="0 0 18 355" aria-hidden="true">
<path d="M8 0V84M8 84V270M8 270V343" stroke="var(--ac)" stroke-width="3" fill="none"/>
<path d="M2 0H14V12H2ZM2 78H14V90H2ZM2 249H14V261H2ZM2 333H14V345H2Z" fill="var(--ac)"/>
</svg>
<section class="stop">
<time aria-label="06:50 Uhr"><b>0</b><b>6</b>:<b>5</b><b>0</b></time>
<section><strong>VIE · Wien</strong><small>OS 111 · Gate F 27</small><small>Terminal 3 · Sitz 14 A</small></section>
</section>
<section class="stop">
<time>08:15</time>
<section><strong>FRA · Frankfurt</strong><small>Ankunft · Terminal 1</small></section>
</section>
<section class="change">
<section class="row"><strong>Umstieg 1 h 50</strong><b>Gut</b></section>
<small>58 Min. geschätzter Puffer</small>
<svg style="position:static;display:block;margin-top:6px" width="200" height="6" viewBox="0 0 200 6">
<path d="M0 3H94" stroke="var(--mute)" stroke-width="6"/>
<path d="M97 3H200" stroke="var(--ac)" stroke-width="6"/>
</svg>
</section>
<section class="stop">
<time>10:05</time>
<section><strong>FRA · Frankfurt</strong><small>LH 400 · Gate Z 50</small><small>Sitz 32 K</small></section>
</section>
<section class="stop">
<time>12:55</time>
<section><strong>JFK · New York</strong><small>Ankunft · Terminal 1</small></section>
</section>
</section>
<section class="row past"><small>Alle Zeiten am jeweiligen Flughafen.</small><b>Details →</b></section>
<nav><b>Flüge</b><span>Suche</span><span>Rechte</span><span>Logbuch</span><span>Ich</span></nav>
</div>
```

**Stärke [E]:** Hier wird der Umstieg tatsächlich zum Produktmerkmal und nicht zum zusätzlichen Statistikfeld.

**Schwäche [E]:** Mehrere unabhängige Reisen brauchen eine klare Trennung. Die Zuordnung zweier Flüge zu einer Reise darf keine gemeinsame Buchung unterstellen.

---

## Bildschirm 2 – Flug hinzufügen

### Bildschirm 2 Variante X: Nummernschalter

Anders als Flightys universelle Suche trennt der Entwurf Flugnummer und Datum ausdrücklich und zeigt ohne zusätzlichen Suchknopf einen eindeutigen Treffer.

```html
<div class="lot2x">
<style>
@import url('https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@700&family=IBM+Plex+Sans:wght@400;600;700&display=swap');
.lot2x{
--bg:#f2effb;--fg:#251c33;--mute:#645975;--ac:#5634a8;--ac2:#d5f36a;--card:#fff;--line:#b9aecb;--radius:3px;--font:"IBM Plex Sans",sans-serif;--font-head:"Barlow Condensed",sans-serif;--onac:#fff;--lw:1px;
--rule:var(--lw) solid var(--line);
position:relative;box-sizing:border-box;width:390px;height:844px;padding:39px 19px 0;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font);font-variant-numeric:tabular-nums;
& header,& .row{display:flex;justify-content:space-between;align-items:center}
& header{font:700 19px var(--font-head);letter-spacing:1.5px}
& mark{background:var(--ac2);color:var(--fg);padding:3px 7px;font:600 12px var(--font)}
& h1{font:700 43px/1 var(--font-head);margin:21px 0 20px}
& label,& small{display:block;color:var(--mute);font:600 13px/1.4 var(--font)}
& input{box-sizing:border-box;width:100%;background:var(--card);color:var(--fg);font:700 36px var(--font-head);border:0;border-bottom:3px solid var(--ac);padding:6px 12px;margin:6px 0 15px;border-radius:var(--radius)}
& .dates{display:grid;grid-template-columns:repeat(4,1fr);gap:5px;margin:7px 0 23px}
& button{background:var(--bg);border:var(--lw) solid var(--line);color:var(--fg);font:600 14px var(--font);min-height:46px;border-radius:var(--radius)}
& .dates .active{color:var(--onac);background:var(--ac);border-color:var(--ac)}
& .match{border-block:var(--rule);padding:12px 0;margin:8px 0 13px}
& .airports{font:700 37px/1.1 var(--font-head);margin:5px 0}
& .add{width:100%;background:var(--ac);color:var(--onac);font:600 17px var(--font);height:53px;border:0}
& .manual{color:var(--ac);font-weight:600;padding:19px 0 8px}
& nav{position:absolute;inset:auto 0 0;height:82px;display:grid;grid-template-columns:repeat(5,1fr);border-top:var(--rule);text-align:center;font:600 14px/53px var(--font);color:var(--mute)}
& nav b{color:var(--ac);border-top:4px solid var(--ac);line-height:45px}
}
</style>
<header><span><svg width="25" height="17" viewBox="0 0 25 17"><path d="M1 17L9 0H15L7 17ZM12 17L20 0H25L17 17Z" fill="var(--ac)"/></svg> STARTBAHN</span><mark>BEISPIEL</mark></header>
<h1>Flug hinzufügen</h1>
<label for="flight2x">FLUGNUMMER</label>
<input id="flight2x" value="LH 400" readonly>
<small>ABFLUGDATUM · DEZEMBER 2026</small>
<section class="dates">
<button>Heute</button><button class="active">Di 15.</button><button>Mi 16.</button><button>Anderes</button>
</section>
<section class="row"><small>1 PASSENDER FLUG</small><mark>15.12.2026</mark></section>
<section class="match">
<section class="row"><strong>LH 400</strong><small>Lufthansa</small></section>
<section class="row airports"><span>FRA</span><svg width="135" height="18" viewBox="0 0 135 18"><path d="M0 9H131M122 1L131 9L122 17" fill="none" stroke="var(--ac)" stroke-width="2"/></svg><span>JFK</span></section>
<section class="row"><span>Frankfurt</span><span>New York</span></section>
<section class="row"><b>10:05</b><small>8 h 50</small><b>12:55</b></section>
</section>
<button class="add">LH 400 hinzufügen</button>
<section class="manual">Flug von Hand eintragen →</section>
<small>Fehlt der Flug? Flugnummer und Datum genügen für einen manuellen Eintrag.</small>
<nav><span>Flüge</span><b>Suche</b><span>Rechte</span><span>Logbuch</span><span>Ich</span></nav>
</div>
```

**Bedienfolge [E]:** Flugnummernfeld antippen → Datum wählen → Hinzufügen. Texteingabe zählt dabei nicht als einzelne Bedienhandlung.

**Wichtig:** Drei tatsächliche Bildschirmberührungen einschließlich Tastaturanschlägen sind bei manueller Eingabe unmöglich. Das Soll muss zwischen Eingabeschritten und einzelnen Berührungen unterscheiden.

### Bildschirm 2 Variante Y: Direkteintrag

Anders als Flightys Suchergebnisliste verarbeitet diese Variante Flugnummer und Datum als eine einzige Eingabe und stellt die erkannte Buchung unmittelbar zur Bestätigung bereit.

```html
<div class="lot2y">
<style>
@import url('https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@700&family=IBM+Plex+Sans:wght@400;600;700&display=swap');
.lot2y{
--bg:#f2effb;--fg:#251c33;--mute:#645975;--ac:#5634a8;--ac2:#d5f36a;--card:#fff;--line:#b9aecb;--radius:3px;--font:"IBM Plex Sans",sans-serif;--font-head:"Barlow Condensed",sans-serif;--onac:#fff;--lw:1px;
--rule:var(--lw) solid var(--line);
position:relative;box-sizing:border-box;width:390px;height:844px;padding:39px 19px 0;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font);font-variant-numeric:tabular-nums;
& header,& .row{display:flex;justify-content:space-between;align-items:center}
& header{font:700 19px var(--font-head);letter-spacing:1.5px}
& mark{background:var(--ac2);color:var(--fg);padding:3px 7px;font:600 12px var(--font)}
& h1{font:700 43px/1 var(--font-head);margin:21px 0 10px}
& small{display:block;color:var(--mute);font:400 14px/1.45 var(--font)}
& input{width:100%;box-sizing:border-box;border:0;border-bottom:3px solid var(--ac);font:700 38px var(--font-head);color:var(--fg);background:var(--bg);padding:9px 0;margin:13px 0 12px}
& .parsed{display:flex;gap:9px;align-items:center;margin-bottom:24px}
& .parsed span{background:var(--card);border:var(--rule);padding:11px 13px;font-weight:600}
& .parsed b{color:var(--ac);font-size:14px}
& .found{padding:15px 0 15px 15px;border-left:5px solid var(--ac)}
& h2{font:700 30px/1.1 var(--font-head);margin:5px 0 13px}
& .times{display:grid;grid-template-columns:70px 1fr;gap:7px 14px}
& .times b{font-size:19px}
& button{background:var(--ac);color:var(--onac);width:100%;font:600 17px var(--font);height:54px;border:0;border-radius:var(--radius);margin:19px 0}
& .alternative{border-top:var(--rule);padding:15px 0;color:var(--ac);font-weight:600}
& nav{position:absolute;inset:auto 0 0;height:82px;display:grid;grid-template-columns:repeat(5,1fr);border-top:var(--rule);text-align:center;font:600 14px/53px var(--font);color:var(--mute)}
& nav b{color:var(--ac);border-top:4px solid var(--ac);line-height:45px}
}
</style>
<header><span><svg width="25" height="17" viewBox="0 0 25 17"><path d="M1 17L9 0H15L7 17ZM12 17L20 0H25L17 17Z" fill="var(--ac)"/></svg> STARTBAHN</span><mark>BEISPIEL</mark></header>
<h1>Flug eintragen</h1>
<small>Flugnummer und Datum eintippen oder einfügen.</small>
<input aria-label="Flugnummer und Datum" value="OS 111 15.12.26" readonly>
<section class="parsed"><span>OS 111</span><span>Di, 15.12.2026</span><b>Ändern</b></section>
<section class="found">
<small>DIENSTAG · 15. DEZEMBER</small>
<h2>Wien → Frankfurt</h2>
<section class="times">
<b>06:50</b><section>VIE · Wien<small>Abflug · Terminal 3</small></section>
<b>08:15</b><section>FRA · Frankfurt<small>Ankunft · Terminal 1</small></section>
</section>
</section>
<button>OS 111 übernehmen</button>
<small>Übernommen werden nur die Flugdaten. Keine Verbindung zu Ihrem E-Mail-Postfach.</small>
<section class="alternative" style="margin-top:25px">Lieber einzelne Felder ausfüllen →</section>
<nav><span>Flüge</span><b>Suche</b><span>Rechte</span><span>Logbuch</span><span>Ich</span></nav>
</div>
```

**Stärke [E]:** Besonders schnell für wiederkehrende Nutzer und beim Einfügen aus einer Buchungsbestätigung.

**Schwäche [E]:** Mehrdeutige Daten, Codeshares und mehrsprachige Eingaben verursachen zusätzliche Fehlerfälle. Als einzige Eingabemethode wäre mir das zu riskant.

---

## Bildschirm 3 – Flugdetail

### Bildschirm 3 Variante X: Kontrollabschnitt

Anders als Flightys kartendominierter Detailansicht stehen hier Zeitabweichungen in einer gemeinsamen Tabelle, darunter folgt ein abtrennbarer Abschnitt für den Flughafen.

```html
<div class="lot3x">
<style>
@import url('https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@700&family=IBM+Plex+Sans:wght@400;600;700&display=swap');
.lot3x{
--bg:#f2effb;--fg:#251c33;--mute:#645975;--ac:#5634a8;--ac2:#d5f36a;--card:#fff;--line:#b9aecb;--radius:3px;--font:"IBM Plex Sans",sans-serif;--font-head:"Barlow Condensed",sans-serif;--onac:#fff;--lw:1px;
--rule:var(--lw) solid var(--line);
position:relative;box-sizing:border-box;width:390px;height:844px;padding:39px 19px 0;background:var(--bg);color:var(--fg);font:16px/1.32 var(--font);font-variant-numeric:tabular-nums;
& header,& .row{display:flex;justify-content:space-between;align-items:center}
& header{font:700 19px var(--font-head);letter-spacing:1px;color:var(--ac)}
& mark{background:var(--ac2);color:var(--fg);padding:3px 7px;font:600 12px var(--font)}
& h1{font:700 40px/1 var(--font-head);margin:16px 0 7px}
& small{display:block;color:var(--mute);font:600 13px/1.4 var(--font)}
& .ticket{background:var(--card);border:var(--lw) solid var(--fg);margin:17px 0;border-radius:var(--radius)}
& .schedule{display:grid;grid-template-columns:1fr 78px 117px;align-items:center;gap:12px 4px;padding:15px}
& .schedule strong{font:700 26px var(--font-head)}
& time{display:flex;gap:2px;align-items:center;font:700 30px/1 var(--font-head)}
& time b{background:var(--fg);color:var(--onac);padding:2px 3px 4px;position:relative;border-radius:var(--radius)}
& time b:after{content:"";position:absolute;inset:50% 0 auto;border-top:var(--lw) solid var(--mute)}
& time.late b{background:var(--ac)}
& .tear{position:relative;border-top:2px dashed var(--line);padding:13px 15px;display:flex;justify-content:space-between}
& .tear:before,& .tear:after{content:"";position:absolute;width:15px;height:15px;top:-9px;border:var(--lw) solid var(--fg);border-radius:50%;background:var(--bg)}
& .tear:before{left:-9px}
& .tear:after{right:-9px}
& .tear strong{font:700 29px var(--font-head)}
& .source{padding:14px 0;border-block:var(--rule);margin:8px 0 14px}
& .source strong{display:block;margin:5px 0}
& .actions{display:flex;gap:8px;margin-top:16px}
& button{flex:1;min-height:49px;border:var(--lw) solid var(--ac);background:var(--bg);color:var(--ac);font:600 15px var(--font);border-radius:var(--radius)}
& button:last-child{background:var(--ac);color:var(--onac);flex:1.55}
& nav{position:absolute;inset:auto 0 0;height:82px;display:grid;grid-template-columns:repeat(5,1fr);border-top:var(--rule);text-align:center;font:600 14px/53px var(--font);color:var(--mute)}
& nav b{color:var(--ac);border-top:4px solid var(--ac);line-height:45px}
}
</style>
<header><span>← FLÜGE &nbsp; / &nbsp; LH 400</span><mark>BEISPIEL</mark></header>
<h1>Frankfurt → New York</h1>
<section class="row"><small>DI · 15.12.2026</small><mark>ANKUNFT +15 MIN.</mark></section>
<section class="ticket">
<section class="schedule">
<small>ORT</small><small>PLAN</small><small>ERWARTET</small>
<section><b>FRA</b><small>Abflug</small></section><strong>10:05</strong>
<time aria-label="10:05 Uhr"><b>1</b><b>0</b>:<b>0</b><b>5</b></time>
<section><b>JFK</b><small>Ankunft</small></section><strong>12:55</strong>
<time class="late" aria-label="13:10 Uhr"><b>1</b><b>3</b>:<b>1</b><b>0</b></time>
</section>
<section class="tear">
<section><small>TERMINAL</small><strong>1</strong></section>
<section><small>GATE</small><strong>Z 50</strong></section>
<section><small>SITZ</small><strong>32 K</strong></section>
<section><small>BAND JFK</small><strong>–</strong></section>
</section>
</section>
<section class="row"><small>IHR FLUGZEUG</small><small>D-ABYA · B747-8</small></section>
<section class="source">
<section class="row"><strong>LH 401 · JFK → FRA</strong><mark>GELANDET</mark></section>
<section class="row"><span>Ankunft in Frankfurt</span><b>07:36</b></section>
<svg width="100%" height="8" viewBox="0 0 350 8" style="display:block;margin:12px 0 5px">
<path d="M0 4H350" stroke="var(--line)" stroke-width="2"/>
<path d="M0 4H255" stroke="var(--ac)" stroke-width="4"/>
<path d="M255 0V8M349 0V8" stroke="var(--fg)" stroke-width="2"/>
</svg>
<small>2 h 29 bis zum geplanten Abflug.</small>
</section>
<small>Ortszeiten · Beispieldaten, Stand 09:38 Uhr. Sitz von Ihnen eingetragen. Gepäckband noch offen.</small>
<section class="actions"><button>Teilen</button><button>Erinnerungen · Plus</button></section>
<nav><b>Flüge</b><span>Suche</span><span>Rechte</span><span>Logbuch</span><span>Ich</span></nav>
</div>
```

**Stärke [E]:** Der Kontrollabschnitt hat eine fachliche Funktion: Zeiten oben, benötigte Flughafeninformationen unten.

**Schwäche [E]:** Der grafische Streifen beim Zubringer ist noch zu wenig selbsterklärend. Er braucht eine klare Zeitachse oder sollte entfallen.

### Bildschirm 3 Variante Y: Gate-Priorität

Anders als Flightys geografischer Einstieg gewichtet diese Variante den nächsten Handlungspunkt – das Gate – stärker als die Flugstrecke.

```html
<div class="lot3y">
<style>
@import url('https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@700&family=IBM+Plex+Sans:wght@400;600;700&display=swap');
.lot3y{
--bg:#f2effb;--fg:#251c33;--mute:#645975;--ac:#5634a8;--ac2:#d5f36a;--card:#fff;--line:#b9aecb;--radius:3px;--font:"IBM Plex Sans",sans-serif;--font-head:"Barlow Condensed",sans-serif;--onac:#fff;--lw:1px;
--rule:var(--lw) solid var(--line);
position:relative;box-sizing:border-box;width:390px;height:844px;padding:39px 19px 0;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font);font-variant-numeric:tabular-nums;
& header,& .row{display:flex;justify-content:space-between;align-items:center}
& header{font:700 19px var(--font-head);color:var(--ac);letter-spacing:1px}
& mark{background:var(--ac2);color:var(--fg);padding:3px 7px;font:600 12px var(--font)}
& h1{font:700 43px/1 var(--font-head);margin:19px 0 6px}
& small{display:block;color:var(--mute);font:600 13px/1.45 var(--font)}
& .pass{display:grid;grid-template-columns:1fr 107px;background:var(--card);border:var(--lw) solid var(--fg);margin:17px 0;border-radius:var(--radius)}
& .main{padding:15px}
& .stub{position:relative;padding:15px 12px;border-left:2px dashed var(--mute);background:var(--ac2)}
& .stub:before,& .stub:after{content:"";position:absolute;width:14px;height:14px;left:-9px;border:var(--lw) solid var(--fg);border-radius:50%;background:var(--bg)}
& .stub:before{top:-9px}
& .stub:after{bottom:-9px}
& .stub small{color:var(--fg)}
& .stub strong{display:block;font:700 42px/1 var(--font-head);margin:2px 0 13px}
& time{display:flex;gap:2px;align-items:center;font:700 43px/1 var(--font-head);margin:8px 0}
& time b{background:var(--fg);color:var(--onac);padding:2px 5px 5px;position:relative;border-radius:var(--radius)}
& time b:after{content:"";position:absolute;inset:50% 0 auto;border-top:var(--lw) solid var(--mute)}
& .arrival{display:grid;grid-template-columns:1fr 1fr 1fr;gap:6px;padding:12px 0;border-block:var(--rule);margin:8px 0 20px}
& .arrival strong{font:700 31px var(--font-head)}
& .plane{margin:8px 0 15px;border-left:4px solid var(--ac);padding:3px 0 3px 12px}
& button{width:100%;height:48px;margin-top:15px;background:var(--bg);color:var(--ac);border:var(--lw) solid var(--ac);font:600 16px var(--font);border-radius:var(--radius)}
& nav{position:absolute;inset:auto 0 0;height:82px;display:grid;grid-template-columns:repeat(5,1fr);border-top:var(--rule);text-align:center;font:600 14px/53px var(--font);color:var(--mute)}
& nav b{color:var(--ac);border-top:4px solid var(--ac);line-height:45px}
}
</style>
<header><span>← FLÜGE</span><mark>BEISPIEL</mark></header>
<h1>LH 400 &nbsp; FRA → JFK</h1>
<small>DI · 15. DEZEMBER 2026 · LUFTHANSA</small>
<section class="pass">
<section class="main">
<small>ABFLUG · ERWARTET</small>
<time aria-label="10:05 Uhr"><b>1</b><b>0</b>:<b>0</b><b>5</b></time>
<b>Planmäßig um 10:05</b>
<small>Frankfurt · Terminal 1</small>
</section>
<section class="stub">
<small>GATE</small><strong>Z 50</strong>
<small>SITZ</small><b>32 K</b>
</section>
</section>
<section class="row"><b>Ankunft in New York</b><mark>+15 MIN.</mark></section>
<section class="arrival">
<section><small>GEPLANT</small><strong>12:55</strong></section>
<section><small>ERWARTET</small><strong style="color:var(--ac)">13:10</strong></section>
<section><small>BAND · T1</small><strong>Offen</strong></section>
</section>
<section class="row"><small>VORHERIGER FLUG</small><small>B747-8 · D-ABYA</small></section>
<section class="plane">
<b>LH 401 aus New York</b>
<small>07:36 in Frankfurt gelandet</small>
</section>
<section class="row">
<svg width="23" height="19" viewBox="0 0 23 19"><path d="M1 18L9 1H14L6 18ZM12 18L20 1H23L16 18Z" fill="var(--ac)"/></svg>
<small>Beispielstand 09:38 · Zeiten jeweils lokal</small>
</section>
<small style="margin-top:8px">Sitz selbst eingetragen.</small>
<button>Erinnerungen verwalten · Plus</button>
<nav><b>Flüge</b><span>Suche</span><span>Rechte</span><span>Logbuch</span><span>Ich</span></nav>
</div>
```

**Stärke [E]:** Der Gate-Abschnitt ist auch unter Zeitdruck schnell erfassbar.

**Schwäche [E]:** Nach dem Abflug verliert diese Gewichtung ihren Sinn. In der tatsächlichen App muss die Priorität dann auf Ankunft, Anschluss und Gepäckband wechseln.

---

## Bildschirm 4 – Fluggastrechte EU 261

**Fachlicher Vorbehalt [G]:** Bei Verspätungen ist die tatsächliche Ankunft am maßgeblichen Endziel entscheidend, nicht bloß der Zeitpunkt der Landung. Bei verbundenen Flügen kann genau diese Unterscheidung den Anspruch verändern.

Für Variante X verwende ich deshalb ausdrücklich einen **einzeln gebuchten** OS 111 ohne Anschluss. Für Variante Y einen separaten Langstreckenfall mit LH 400. Die Rechtslage und etwaige Änderungen bis Dezember 2026 kann ich nicht live verifizieren.

### Bildschirm 4 Variante X: Anspruchsbescheid

Anders als die Flighty-Nachzeichnung führt diese Variante von einer vorläufigen Anspruchshöhe über die nachvollziehbare Berechnung direkt zum verwendbaren Schreiben.

```html
<div class="lot4x">
<style>
@import url('https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@700&family=IBM+Plex+Sans:wght@400;600;700&display=swap');
.lot4x{
--bg:#f2effb;--fg:#251c33;--mute:#645975;--ac:#5634a8;--ac2:#d5f36a;--card:#fff;--line:#b9aecb;--radius:3px;--font:"IBM Plex Sans",sans-serif;--font-head:"Barlow Condensed",sans-serif;--onac:#fff;--lw:1px;
--rule:var(--lw) solid var(--line);
position:relative;box-sizing:border-box;width:390px;height:844px;padding:39px 19px 0;background:var(--bg);color:var(--fg);font:16px/1.32 var(--font);font-variant-numeric:tabular-nums;
& header,& .row{display:flex;justify-content:space-between;align-items:center}
& header{font:700 19px var(--font-head);letter-spacing:1.5px}
& mark{background:var(--ac2);color:var(--fg);padding:3px 7px;font:600 12px var(--font)}
& h1{font:700 40px/1 var(--font-head);margin:19px 0 8px}
& small{display:block;color:var(--mute);font:400 13px/1.42 var(--font)}
& .amount{display:flex;gap:15px;align-items:center;margin:10px 0 5px}
& .amount strong{font:700 78px/1 var(--font-head);color:var(--ac)}
& .amount section{border-left:var(--rule);padding-left:14px;font-weight:600}
& .reasons{border-top:var(--rule);margin:15px 0 12px}
& .reasons .row{min-height:45px;border-bottom:var(--rule);font-size:15px}
& .warning{border-left:4px solid var(--ac);padding:4px 0 4px 12px;margin:14px 0}
& .warning small{font-size:14px}
& .deadline{padding:12px 0;border-block:var(--rule);margin:13px 0}
& button{width:100%;height:52px;border:0;background:var(--ac);color:var(--onac);font:600 17px var(--font);border-radius:var(--radius);margin:4px 0 10px}
& nav{position:absolute;inset:auto 0 0;height:82px;display:grid;grid-template-columns:repeat(5,1fr);border-top:var(--rule);text-align:center;font:600 14px/53px var(--font);color:var(--mute)}
& nav b{color:var(--ac);border-top:4px solid var(--ac);line-height:45px}
}
</style>
<header><span><svg width="25" height="17" viewBox="0 0 25 17"><path d="M1 17L9 0H15L7 17ZM12 17L20 0H25L17 17Z" fill="var(--ac)"/></svg> EU 261</span><mark>BEISPIEL</mark></header>
<h1>Ihr möglicher Anspruch</h1>
<small>OS 111 · VIE → FRA · 15.12.2026 · Einzelflug</small>
<section class="amount">
<strong>250 €</strong><section>Voraussichtlich<br>pro Person</section>
</section>
<section class="reasons">
<section class="row"><span>Ankunft laut Flugplan</span><b>08:15</b></section>
<section class="row"><span>Tatsächlich angekommen</span><b>11:56</b></section>
<section class="row"><span>Verspätung am Ziel</span><mark>3 H 41 MIN.</mark></section>
<section class="row"><span>Strecke · ca. 620 km</span><b>bis 1.500 km</b></section>
<section class="row"><span>Abflug in der EU</span><b>Ja</b></section>
</section>
<section class="warning">
<strong>Ursache noch offen</strong>
<small>Außergewöhnliche Umstände können den Anspruch ausschließen. Das Schreiben fragt den Grund mit ab.</small>
</section>
<section class="deadline">
<section class="row"><b>Frist bei deutschem Recht</b><b>31.12.2029</b></section>
<small>Regelfall bei Kenntnis im Jahr 2026.</small>
</section>
<button>Schreiben an die Airline kopieren</button>
<small>Unverbindliche Einschätzung, keine Rechtsberatung. Angaben vor dem Versand prüfen.</small>
<nav><span>Flüge</span><span>Suche</span><b>Rechte</b><span>Logbuch</span><span>Ich</span></nav>
</div>
```

**Stärke [E]:** Der Nutzer versteht, wie die Summe zustande kommt und welcher Faktor noch ungeklärt ist.

**Schwäche [E]:** Bei ungeklärter Ursache wirkt der große Geldbetrag trotzdem verbindlicher als die rechtliche Prüfung tatsächlich ist.

### Bildschirm 4 Variante Y: Prüfakte

Anders als Flightys reine Verspätungsinformation zeigt diese Variante zuerst den Prüfstatus und erst danach den bedingten Betrag einschließlich einer Vorschau des Schreibens.

```html
<div class="lot4y">
<style>
@import url('https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@700&family=IBM+Plex+Sans:wght@400;600;700&display=swap');
.lot4y{
--bg:#f2effb;--fg:#251c33;--mute:#645975;--ac:#5634a8;--ac2:#d5f36a;--card:#fff;--line:#b9aecb;--radius:3px;--font:"IBM Plex Sans",sans-serif;--font-head:"Barlow Condensed",sans-serif;--onac:#fff;--lw:1px;
--rule:var(--lw) solid var(--line);
position:relative;box-sizing:border-box;width:390px;height:844px;padding:39px 19px 0;background:var(--bg);color:var(--fg);font:16px/1.3 var(--font);font-variant-numeric:tabular-nums;
& header,& .row{display:flex;justify-content:space-between;align-items:center}
& header{font:700 19px var(--font-head);letter-spacing:1.5px}
& mark{background:var(--ac2);color:var(--fg);padding:3px 7px;font:600 12px var(--font)}
& h1{font:700 41px/1 var(--font-head);margin:18px 0 6px}
& small{display:block;color:var(--mute);font:400 13px/1.4 var(--font)}
& .checks{margin:17px 0 11px;border-top:var(--rule)}
& .check{display:grid;grid-template-columns:30px 1fr auto;align-items:center;gap:7px;border-bottom:var(--rule);padding:10px 0;font-size:15px}
& .check em{font:700 22px var(--font-head);color:var(--ac);font-style:normal}
& .sum{display:flex;align-items:center;gap:17px;padding:7px 0}
& .sum strong{font:700 58px/1 var(--font-head);color:var(--ac);white-space:nowrap}
& .letter{background:var(--card);border-left:4px solid var(--ac);padding:12px 14px;margin:13px 0;font-size:14px}
& .letter p{margin:6px 0}
& button{width:100%;height:50px;background:var(--ac);color:var(--onac);border:0;font:600 16px var(--font);border-radius:var(--radius);margin:12px 0 8px}
& nav{position:absolute;inset:auto 0 0;height:82px;display:grid;grid-template-columns:repeat(5,1fr);border-top:var(--rule);text-align:center;font:600 14px/53px var(--font);color:var(--mute)}
& nav b{color:var(--ac);border-top:4px solid var(--ac);line-height:45px}
}
</style>
<header><span><svg width="25" height="17" viewBox="0 0 25 17"><path d="M1 17L9 0H15L7 17ZM12 17L20 0H25L17 17Z" fill="var(--ac)"/></svg> PRÜFAKTE</span><mark>BEISPIEL</mark></header>
<h1>Fluggastrechte prüfen</h1>
<small>LH 400 · Frankfurt → New York · 15.12.2026</small>
<section class="checks">
<section class="check"><em>01</em><section>Abflug in der EU<small>Frankfurt, Deutschland</small></section><b>Erfüllt</b></section>
<section class="check"><em>02</em><section>Endziel erreicht<small>17:05 statt 12:55 Uhr</small></section><b>+4 h 10</b></section>
<section class="check"><em>03</em><section>Strecke über 3.500 km<small>Außerhalb der EU</small></section><b>Ja</b></section>
<section class="check"><em>04</em><section>Ursache der Verspätung</section><mark>OFFEN</mark></section>
</section>
<section class="sum"><strong>600 €</strong><section><b>Voraussichtlich</b><small>Wenn kein Ausschlussgrund vorliegt.</small></section></section>
<section class="letter">
<section class="row"><b>Entwurf an Lufthansa</b><small>Vorschau</small></section>
<p>Hiermit mache ich meinen Anspruch auf Ausgleichszahlung für Flug LH 400 geltend. Bitte teilen Sie mir auch die Ursache der Verspätung mit …</p>
</section>
<section class="row"><b>Regelfrist in Deutschland</b><b>31.12.2029</b></section>
<small>Bei deutschem Recht und Kenntnis 2026.</small>
<button>Vollständiges Schreiben kopieren</button>
<small>Außergewöhnliche Umstände können den Anspruch ausschließen. Keine Rechtsberatung.</small>
<nav><span>Flüge</span><span>Suche</span><b>Rechte</b><span>Logbuch</span><span>Ich</span></nav>
</div>
```

**Stärke [E]:** Der sichtbare Entwurf des Schreibens macht den Nutzen glaubwürdig, bevor der Nutzer auf die Schaltfläche tippt.

**Schwäche [E]:** Die nummerierten Prüfschritte beanspruchen Platz. Bei komplizierteren Fällen reicht ein einzelner Bildschirm nicht.

**[G] Freigabevorbehalt für beide Varianten:** Die im Soll genannte Regel „250/400/600 € und gegebenenfalls 50 %“ reicht nicht als vollständige Entscheidungslogik. Unter anderem müssen Anwendungsbereich, Fluggesellschaft, Annullierung und Vorabinformation, Ersatzbeförderung, einheitliche Buchung, Endziel, tatsächliche Ankunft und außergewöhnliche Umstände berücksichtigt werden. Eine deutsche Verjährungsfrist ist kein allgemeines EU-Recht.

---

## Bildschirm 5 – Logbuch

### Bildschirm 5 Variante X: Flugregister

Anders als Flightys Karten- und Statistikraster stellt das Flugregister die persönliche Flugliste in den Mittelpunkt und verdichtet die Kennzahlen in einer zusammenhängenden Kopfzeile.

```html
<div class="lot5x">
<style>
@import url('https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@700&family=IBM+Plex+Sans:wght@400;600;700&display=swap');
.lot5x{
--bg:#f2effb;--fg:#251c33;--mute:#645975;--ac:#5634a8;--ac2:#d5f36a;--card:#fff;--line:#b9aecb;--radius:3px;--font:"IBM Plex Sans",sans-serif;--font-head:"Barlow Condensed",sans-serif;--onac:#fff;--lw:1px;
--rule:var(--lw) solid var(--line);
position:relative;box-sizing:border-box;width:390px;height:844px;padding:39px 19px 0;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font);font-variant-numeric:tabular-nums;
& header,& .row{display:flex;justify-content:space-between;align-items:center}
& header{font:700 19px var(--font-head);letter-spacing:1.5px}
& mark{background:var(--ac2);color:var(--fg);padding:3px 7px;font:600 12px var(--font)}
& h1{font:700 43px/1 var(--font-head);margin:21px 0 17px}
& small{display:block;color:var(--mute);font:600 13px/1.4 var(--font)}
& .year{font:700 24px var(--font-head);color:var(--ac);border-bottom:2px solid var(--ac);padding:7px 0}
& .summary{display:flex;justify-content:space-between;border-block:2px solid var(--fg);padding:12px 0}
& .summary strong{font:700 39px/1.15 var(--font-head)}
& .countries{display:flex;justify-content:space-between;font-size:14px;padding:13px 0 20px}
& .list{border-top:var(--rule);margin-top:8px}
& .entry{display:grid;grid-template-columns:58px 1fr 64px;gap:7px;align-items:center;border-bottom:var(--rule);min-height:52px;font-size:15px}
& .entry>span:last-child{text-align:right}
& .entry small{font-size:12px}
& button{width:100%;border:var(--lw) solid var(--ac);background:var(--bg);color:var(--ac);height:50px;font:600 16px var(--font);border-radius:var(--radius);margin:18px 0 8px}
& nav{position:absolute;inset:auto 0 0;height:82px;display:grid;grid-template-columns:repeat(5,1fr);border-top:var(--rule);text-align:center;font:600 14px/53px var(--font);color:var(--mute)}
& nav b{color:var(--ac);border-top:4px solid var(--ac);line-height:45px}
}
</style>
<header><span><svg width="25" height="17" viewBox="0 0 25 17"><path d="M1 17L9 0H15L7 17ZM12 17L20 0H25L17 17Z" fill="var(--ac)"/></svg> STARTBAHN</span><mark>BEISPIEL</mark></header>
<section class="row"><h1>Ihr Logbuch</h1><span class="year">2026 ▾</span></section>
<section class="summary">
<section><small>FLÜGE</small><strong>18</strong></section>
<section><small>KILOMETER</small><strong>41.300</strong></section>
<section><small>FLUGZEIT</small><strong>62 h</strong></section>
</section>
<section class="countries"><span><b>12</b> Flughäfen</span><span><b>8</b> Länder</span><span><b>5</b> Airlines</span></section>
<section class="row"><b>Letzte Flüge</b><small>ENTFERNUNG · KM</small></section>
<section class="list">
<section class="entry"><span>02.11.</span><section><b>PMI → VIE</b><small>EW 9581</small></section><span>1.456</span></section>
<section class="entry"><span>08.09.</span><section><b>JFK → FRA</b><small>LH 401</small></section><span>6.190</span></section>
<section class="entry"><span>01.09.</span><section><b>FRA → JFK</b><small>LH 400</small></section><span>6.190</span></section>
<section class="entry"><span>03.08.</span><section><b>VIE → FRA</b><small>OS 111</small></section><span>620</span></section>
<section class="entry"><span>12.06.</span><section><b>VIE → LIS</b><small>TP 1271</small></section><span>2.310</span></section>
</section>
<section class="row" style="margin-top:12px"><b style="color:var(--ac)">Alle 18 Flüge anzeigen →</b></section>
<button>Als CSV exportieren · Plus</button>
<small>Entfernungen sind gerundete Luftlinien.</small>
<nav><span>Flüge</span><span>Suche</span><span>Rechte</span><b>Logbuch</b><span>Ich</span></nav>
</div>
```

**Stärke [E]:** Erfüllt als einziger der drei zu vergleichenden Registerentwürfe zusammen mit Y alle sechs im Soll genannten Statistikdimensionen sichtbar.

**Schwäche [E]:** Sehr funktional, wenig emotional. Die Übersicht ist als Werkzeug stärker als als teilbarer Jahresrückblick.

### Bildschirm 5 Variante Y: Streckenbuch

Anders als Flightys Weltkarte zeigt diese Variante die tatsächlich geflogenen Entfernungen als maßstäbliche Streifen direkt neben den jeweiligen Flugbucheinträgen.

```html
<div class="lot5y">
<style>
@import url('https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@700&family=IBM+Plex+Sans:wght@400;600;700&display=swap');
.lot5y{
--bg:#f2effb;--fg:#251c33;--mute:#645975;--ac:#5634a8;--ac2:#d5f36a;--card:#fff;--line:#b9aecb;--radius:3px;--font:"IBM Plex Sans",sans-serif;--font-head:"Barlow Condensed",sans-serif;--onac:#fff;--lw:1px;
--rule:var(--lw) solid var(--line);
position:relative;box-sizing:border-box;width:390px;height:844px;padding:39px 19px 0;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font);font-variant-numeric:tabular-nums;
& header,& .row{display:flex;justify-content:space-between;align-items:center}
& header{font:700 19px var(--font-head);letter-spacing:1.5px}
& mark{background:var(--ac2);color:var(--fg);padding:3px 7px;font:600 12px var(--font)}
& h1{font:700 42px/1 var(--font-head);margin:20px 0 15px}
& small{display:block;color:var(--mute);font:600 13px/1.4 var(--font)}
& .km{font:700 67px/1 var(--font-head);color:var(--ac);margin:5px 0}
& .km span{font-size:29px}
& .facts{border-block:var(--rule);padding:12px 0;margin:15px 0 19px}
& .facts .row:first-child{margin-bottom:8px}
& .facts span{font-size:14px}
& .item{padding:12px 0;border-bottom:var(--rule)}
& .item svg{display:block;margin-top:8px;width:100%;height:7px}
& .item b{font-size:16px}
& .item strong{font:700 21px var(--font-head)}
& button{width:100%;height:49px;border:var(--lw) solid var(--ac);color:var(--ac);background:var(--bg);font:600 16px var(--font);border-radius:var(--radius);margin-top:16px}
& nav{position:absolute;inset:auto 0 0;height:82px;display:grid;grid-template-columns:repeat(5,1fr);border-top:var(--rule);text-align:center;font:600 14px/53px var(--font);color:var(--mute)}
& nav b{color:var(--ac);border-top:4px solid var(--ac);line-height:45px}
}
</style>
<header><span><svg width="25" height="17" viewBox="0 0 25 17"><path d="M1 17L9 0H15L7 17ZM12 17L20 0H25L17 17Z" fill="var(--ac)"/></svg> STARTBAHN</span><mark>BEISPIEL</mark></header>
<section class="row"><h1>Logbuch</h1><b style="color:var(--ac)">2026 ▾</b></section>
<small>ZURÜCKGELEGTE LUFTLINIE</small>
<section class="km">41.300 <span>km</span></section>
<section class="facts">
<section class="row"><b>18 Flüge</b><b>62 Stunden in der Luft</b></section>
<section class="row"><span>12 Flughäfen</span><span>8 Länder</span><span>5 Airlines</span></section>
</section>
<section class="row"><b>Letzte Strecken</b><small>Alle 18 →</small></section>
<section class="item">
<section class="row"><b>PMI → VIE</b><small>02.11. · EW 9581</small><strong>1.456 km</strong></section>
<svg viewBox="0 0 350 7"><path d="M0 3.5H350" stroke="var(--line)" stroke-width="2"/><path d="M0 3.5H82" stroke="var(--ac)" stroke-width="7"/></svg>
</section>
<section class="item">
<section class="row"><b>JFK → FRA</b><small>08.09. · LH 401</small><strong>6.190 km</strong></section>
<svg viewBox="0 0 350 7"><path d="M0 3.5H350" stroke="var(--ac)" stroke-width="7"/></svg>
</section>
<section class="item">
<section class="row"><b>FRA → JFK</b><small>01.09. · LH 400</small><strong>6.190 km</strong></section>
<svg viewBox="0 0 350 7"><path d="M0 3.5H350" stroke="var(--ac)" stroke-width="7"/></svg>
</section>
<section class="item">
<section class="row"><b>VIE → FRA</b><small>03.08. · OS 111</small><strong>620 km</strong></section>
<svg viewBox="0 0 350 7"><path d="M0 3.5H350" stroke="var(--line)" stroke-width="2"/><path d="M0 3.5H35" stroke="var(--ac)" stroke-width="7"/></svg>
</section>
<small style="margin-top:12px">Streifen relativ zur längsten gezeigten Strecke.</small>
<button>Logbuch exportieren · CSV · Plus</button>
<nav><span>Flüge</span><span>Suche</span><span>Rechte</span><b>Logbuch</b><span>Ich</span></nav>
</div>
```

**Stärke [E]:** Die Visualisierung ergibt sich unmittelbar aus den Nutzerdaten und ist kein beliebiger Schmuck.

**Schwäche [E]:** Der Nutzer erfährt durch den Längenvergleich wenig, was er nicht bereits anhand der Strecken kennt. Die Flugliste verliert Platz.

---

## Bildschirm 6 – Bezahlseite

**[S] Preisrechnung:**

| Tarif | Berechnung | Tatsächlicher Betrag |
|---|---|---:|
| Monat | Einzelmonat | 2,99 € |
| Zwölf Einzelmonate | 12 × 2,99 € | 35,88 € |
| Jahr | Einmal jährlich | 19,99 € |
| Ersparnis gegenüber zwölf Einzelmonaten | 35,88 € − 19,99 € | 15,89 € |
| Prozentuale Ersparnis | 15,89 € / 35,88 € | 44,3 % |
| Rechnerischer Monatsbetrag im Jahresabo | 19,99 € / 12 | 1,67 € |

**Meine Entscheidungen:**

- Kein Live-Stand als verkaufte Leistung, solange die Schnittstelle fehlt.
- Kein Versprechen einer Kündigungserinnerung, solange deren zuverlässige Zustellung nicht nachgewiesen ist.
- Der kostenlose Rechte-Prüfer bleibt ausdrücklich sichtbar.
- Sieben Tage Test nur beim Jahresangebot und nur bei entsprechender Berechtigung; dies ist hier eine Produktannahme.
- Beide Varianten zeigen eine tatsächlich verfügbare kostenlose Alternative.

### Bildschirm 6 Variante X: Tarifblatt

Anders als Flightys Pro-Verkaufsfläche bietet dieser Entwurf einen direkten Leistungsvergleich mit sichtbarer Gesamtabrechnung und gleichwertig auffindbarer Gratisoption.

```html
<div class="lot6x">
<style>
@import url('https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@700&family=IBM+Plex+Sans:wght@400;600;700&display=swap');
.lot6x{
--bg:#f2effb;--fg:#251c33;--mute:#645975;--ac:#5634a8;--ac2:#d5f36a;--card:#fff;--line:#b9aecb;--radius:3px;--font:"IBM Plex Sans",sans-serif;--font-head:"Barlow Condensed",sans-serif;--onac:#fff;--lw:1px;
--rule:var(--lw) solid var(--line);
position:relative;box-sizing:border-box;width:390px;height:844px;padding:39px 19px 0;background:var(--bg);color:var(--fg);font:16px/1.3 var(--font);font-variant-numeric:tabular-nums;
& header,& .row{display:flex;justify-content:space-between;align-items:center}
& header{font:600 15px var(--font);color:var(--ac)}
& mark{background:var(--ac2);color:var(--fg);padding:3px 7px;font:600 12px var(--font)}
& h1{font:700 43px/1 var(--font-head);margin:17px 0 6px}
& small{display:block;color:var(--mute);font:400 13px/1.4 var(--font)}
& .compare{margin:14px 0}
& .feature{display:grid;grid-template-columns:1fr 65px 65px;align-items:center;border-bottom:var(--rule);min-height:35px;font-size:15px}
& .feature span:not(:first-child),& .feature b{text-align:center}
& .feature b{color:var(--ac)}
& .feature:first-child{font-weight:600}
& .plan{display:flex;gap:10px;align-items:center;padding:11px;border:var(--rule);margin-bottom:7px;border-radius:var(--radius)}
& .plan svg{flex:none}
& .plan strong{font:700 24px/1 var(--font-head)}
& .selected{border:2px solid var(--ac);background:var(--card)}
& .grow{flex:1}
& button{width:100%;height:50px;border:0;background:var(--ac);color:var(--onac);font:600 17px var(--font);border-radius:var(--radius);margin:11px 0 8px}
& .links{display:flex;justify-content:space-between;color:var(--ac);font:600 13px var(--font);margin-top:12px}
& nav{position:absolute;inset:auto 0 0;height:82px;display:grid;grid-template-columns:repeat(5,1fr);border-top:var(--rule);text-align:center;font:600 14px/53px var(--font);color:var(--mute)}
& nav b{color:var(--ac);border-top:4px solid var(--ac);line-height:45px}
}
</style>
<header><span>← Gratis weiternutzen</span><mark>BEISPIEL</mark></header>
<h1>Startbahn Plus</h1>
<small>Mehr Flüge und Erinnerungen. Ohne App-Konto.</small>
<section class="compare">
<section class="feature"><span>Leistung</span><span>Gratis</span><b>Plus</b></section>
<section class="feature"><span>Kommende Flüge</span><span>3</span><b>Alle</b></section>
<section class="feature"><span>Rechte-Prüfer</span><span>Ja</span><b>Ja</b></section>
<section class="feature"><span>Logbuch</span><span>Ja</span><b>Ja</b></section>
<section class="feature"><span>Erinnerungen</span><span>–</span><b>Ja</b></section>
<section class="feature"><span>CSV-Export</span><span>–</span><b>Ja</b></section>
</section>
<section class="plan selected">
<svg width="20" height="20" viewBox="0 0 20 20"><path d="M1 1H19V19H1Z" stroke="var(--ac)" stroke-width="2" fill="none"/><path d="M5 5H15V15H5Z" fill="var(--ac)"/></svg>
<section class="grow"><b>Jahr</b> <mark>−44 %</mark><small>7 Tage gratis, dann</small><strong>19,99 € pro Jahr</strong></section>
</section>
<section class="plan">
<svg width="20" height="20" viewBox="0 0 20 20"><path d="M1 1H19V19H1Z" stroke="var(--mute)" stroke-width="2" fill="none"/></svg>
<section class="grow"><b>Monat</b><small>Ohne Probezeit</small></section><strong>2,99 €</strong>
</section>
<small>44 % günstiger als zwölf Monatsabos.</small>
<button>7 Tage kostenlos testen</button>
<small>Danach 19,99 € jährlich. Automatische Verlängerung bis zur Kündigung in den Apple-Abonnements.</small>
<section class="links"><span>Käufe wiederherstellen</span><span>Datenschutz</span><span>AGB</span></section>
<nav><span>Flüge</span><span>Suche</span><span>Rechte</span><span>Logbuch</span><b>Ich</b></nav>
</div>
```

**Stärke [E]:** Die Entscheidung ist überprüfbar. Es wird nicht suggeriert, dass der Rechte-Prüfer Plus voraussetzt.

**Schwäche [E]:** Der Vergleich macht schonungslos sichtbar, wie klein der Mehrwert von Plus vor Einführung echter Flugdaten ist. Das ist kein Gestaltungsfehler, sondern ein Produktproblem.

### Bildschirm 6 Variante Y: Reisebedarf

Anders als Flightys pauschale Pro-Werbung beginnt diese Variante mit dem konkreten Nutzungsanlass und bevorzugt für eine einzelne Reise ausdrücklich das Monatsabo.

```html
<div class="lot6y">
<style>
@import url('https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@700&family=IBM+Plex+Sans:wght@400;600;700&display=swap');
.lot6y{
--bg:#f2effb;--fg:#251c33;--mute:#645975;--ac:#5634a8;--ac2:#d5f36a;--card:#fff;--line:#b9aecb;--radius:3px;--font:"IBM Plex Sans",sans-serif;--font-head:"Barlow Condensed",sans-serif;--onac:#fff;--lw:1px;
--rule:var(--lw) solid var(--line);
position:relative;box-sizing:border-box;width:390px;height:844px;padding:39px 19px 0;background:var(--bg);color:var(--fg);font:16px/1.32 var(--font);font-variant-numeric:tabular-nums;
& header,& .row{display:flex;justify-content:space-between;align-items:center}
& header{font:600 15px var(--font);color:var(--ac)}
& mark{background:var(--ac2);color:var(--fg);padding:3px 7px;font:600 12px var(--font)}
& h1{font:700 42px/1.02 var(--font-head);margin:19px 0 10px}
& small{display:block;color:var(--mute);font:400 13px/1.42 var(--font)}
& .free{border-block:var(--rule);padding:13px 0;margin:15px 0}
& .free small{font-size:14px;margin-top:4px}
& .benefit{display:grid;grid-template-columns:31px 1fr;align-items:center;padding:6px 0}
& .benefit b{color:var(--ac);font:700 23px var(--font-head)}
& .option{padding:12px;margin-top:9px;border:var(--rule);border-radius:var(--radius)}
& .option strong{font:700 26px var(--font-head)}
& .selected{border:2px solid var(--ac);background:var(--card)}
& .selected small{margin-top:2px}
& button{width:100%;margin:14px 0 8px;height:51px;border:0;background:var(--ac);color:var(--onac);font:600 17px var(--font);border-radius:var(--radius)}
& .links{display:flex;justify-content:space-between;color:var(--ac);font:600 13px var(--font);margin-top:13px}
& nav{position:absolute;inset:auto 0 0;height:82px;display:grid;grid-template-columns:repeat(5,1fr);border-top:var(--rule);text-align:center;font:600 14px/53px var(--font);color:var(--mute)}
& nav b{color:var(--ac);border-top:4px solid var(--ac);line-height:45px}
}
</style>
<header><span>← Ohne Plus weiter</span><mark>BEISPIEL</mark></header>
<h1>Plus für Ihre nächste Reise</h1>
<section class="free">
<section class="row"><b>Gratis behalten</b><b>0 €</b></section>
<small>Bis zu 3 kommende Flüge, Logbuch und der vollständige Rechte-Prüfer.</small>
</section>
<b>Mit Plus zusätzlich</b>
<section class="benefit"><b>01</b><span>Unbegrenzt Flüge eintragen</span></section>
<section class="benefit"><b>02</b><span>Vor dem Abflug erinnern lassen</span></section>
<section class="benefit"><b>03</b><span>Logbuch als CSV exportieren</span></section>
<section class="option selected">
<section class="row">
<span><svg width="18" height="16" viewBox="0 0 18 16"><path d="M1 8L7 14L17 1" stroke="var(--ac)" stroke-width="3" fill="none"/></svg> <b>Monat</b></span>
<strong>2,99 € / Monat</strong>
</section>
<small>Für eine kurze Reise · sofort kostenpflichtig</small>
</section>
<section class="option">
<section class="row"><b>Jahr</b><strong>19,99 € / Jahr</strong></section>
<small>7 Tage gratis für Berechtigte, danach jährlich.</small>
</section>
<button>Für 2,99 € monatlich abonnieren</button>
<small>Das Monatsabo verlängert sich automatisch. In den Apple-Abonnements kündbar. Kein Einmalkauf.</small>
<section class="links"><span>Käufe wiederherstellen</span><span>Datenschutz</span><span>AGB</span></section>
<nav><span>Flüge</span><span>Suche</span><span>Rechte</span><span>Logbuch</span><b>Ich</b></nav>
</div>
```

**Stärke [E]:** Glaubwürdiger für Gelegenheitsflieger. Die Zahlung wird nicht hinter einem kostenlosen Test versteckt.

**Schwäche [E]:** Die Vorauswahl des Monatsabos könnte die Jahresabschlussquote reduzieren. Ob das tatsächlich passiert, ist ohne Experiment unbekannt.

**[G] App-Store-Vorbehalt:** Preise und Angebotsberechtigung müssen aus StoreKit stammen. Die statischen Entwürfe setzen beispielhaft ein verfügbares deutsches Angebot voraus. Datenschutz, Nutzungsbedingungen und Wiederherstellung müssen tatsächlich erreichbar sein. Für ein automatisch verlängerndes Abonnement ist außerdem ein fortlaufender Nutzen relevant. Eine aktuelle Prüfung der Apple-Richtlinien habe ich nicht durchgeführt; ich behaupte keine Freigabegarantie.

---

## Abstandsprüfung der zwölf eigenen Varianten

**[E] Entwurfsprüfung nach den oben definierten Kriterien, keine unabhängige Blindprüfung.** Je höher der Wert, desto mehr Merkmale unterscheiden sich von der gelieferten Flighty-Nachzeichnung.

| Bildschirm | Variante | Sichtbar anders / 6 | Aufbau anders / 6 | Hauptunterschied im Aufbau |
|---|---|---:|---:|---|
| 1 | X | 6 | 6 | Abflugzeit und Gate statt Kartenkopf |
| 1 | Y | 6 | 6 | Durchgehende Reiseachse statt Flugkarten |
| 2 | X | 6 | 4 | Datum vor Treffer, gesonderte Bestätigung |
| 2 | Y | 6 | 5 | Kombinierte Eingabe mit erkannter Buchung |
| 3 | X | 6 | 6 | Zeittabelle mit Kontrollabschnitt |
| 3 | Y | 6 | 6 | Gate-Priorität und getrennte Ankunft |
| 4 | X | 6 | 6 | Anspruchsberechnung statt Verspätungsmeldung |
| 4 | Y | 6 | 6 | Prüfakte mit Schreiben |
| 5 | X | 6 | 6 | Register statt Kartenstatistik |
| 5 | Y | 6 | 6 | Streckenvergleich statt Kennzahlenraster |
| 6 | X | 6 | 5 | Leistungsvergleich mit sichtbarer Gratisoption |
| 6 | Y | 6 | 5 | Reisebedarf und Monatsentscheidung |

Alle zwölf bestehen nach meiner Einschätzung die vorgegebene Entwurfsschwelle. **Nicht nachgewiesen** ist der zusätzliche Abstand zu bereits vergebenen internen Aufbau-Varianten, weil deren Vergleichsbestand nicht vorliegt.

---

# Teil 2: Bewertung aller Entwürfe

## Bewertungsmaßstab

Alle nachfolgenden Punktzahlen sind **[E] fachliche Einschätzungen**, keine statistisch erhobenen Nutzerbewertungen.

| Kriterium | Max. | Worauf ich tatsächlich achte |
|---|---:|---|
| A – Eigenständigkeit | 25 | Eigene Formensprache, funktionale Markenzeichen, Wiedererkennung |
| B – Klarheit | 20 | Informationspriorität, Lesbarkeit, Widerspruchsfreiheit, Verständlichkeit |
| C – Bedienbarkeit | 15 | Handlungswege, Fehlertoleranz, erkennbare Bedienelemente |
| D – Thema | 10 | Glaubwürdigkeit als Flugprodukt statt beliebiger App |
| E – Abstand zu Flighty | 20 | Eigenständigkeit der sichtbaren Gestaltung und Informationsarchitektur |
| F – Umsetzbarkeit SwiftUI | 10 | Layoutkomplexität, native Elemente, Anpassbarkeit, Wartbarkeit |
| **Gesamt** | **100** | |

**Strenge der Bewertung:** Claude erhält keinen Abzug dafür, dass seine Entwürfe bereits als Bild vorliegen. Umgekehrt erhalten meine HTML-Entwürfe keinen Bonus für theoretisch mögliche Funktionen. Nicht sichtbare oder ungeprüfte Funktionalität gilt bei allen als nicht nachgewiesen.

Ein wichtiger Unterschied bleibt: Claudes Bilder sind unmittelbar visuell überprüfbar, meine Varianten bislang nur auf Entwurfs- und Codeebene. Kleine Punktabstände sind daher keine belastbare Rangfolge nach Nutzertest.

---

## Bildschirm 1 – Ihre Flüge

### Bewertung

| Entwurf | Urteil | Größte Stärke | Größtes Problem |
|---|---|---|---|
| Claude | Agentur | Eigenständiger, sofort erkennbarer Bordkartenstil | Der nächste Flug erscheint zweimal; die übrigen Flüge sind typografisch klein |
| X | Agentur | Sehr schnelle Orientierung vor dem Abflug | Optisch und funktional stark auf genau einen Flug zugeschnitten |
| Y | Agentur | Verbindet zwei Flüge zu einer nachvollziehbaren Reise | Die vertikale Achse muss bei unterschiedlichen Inhalten zuverlässig mitwachsen |

**[S] Bei Claude fällt konkret auf:** Der große OS-111-Abschnitt und der erste Eintrag der kommenden Flüge wiederholen dieselbe Information. Die Klappziffern mit „OK“ sehen gestaltet aus, erklären aber weniger als ein ausgeschriebenes „Planmäßig“.

### Platz 1: **Y – Reiseachse**

Die Variante löst das anspruchsvollere Problem der gesamten Reise und macht den Umstieg als Produktvorteil wesentlich besser sichtbar als eine Sammlung einzelner Flugkarten.

### Je eine Verbesserung

| Entwurf | Verbesserung |
|---|---|
| Claude | Den nächsten Flug aus der nachfolgenden Liste entfernen und dort mit „Weitere Flüge“ beginnen. |
| X | Den Umsteigestreifen bei Direktflügen durch eine kompakte, nützliche Check-in-Information ersetzen. |
| Y | Die Achse aus echten Zeilenpositionen erzeugen, nicht aus einer statisch positionierten SVG-Linie. |

**Fachlicher Einwand [E]:** „58 Minuten Puffer – gut“ darf nur erscheinen, wenn der zugrunde liegende Weg und die angesetzte Reserve sachlich begründbar sind. Andernfalls genügt die gesicherte Aussage „1 h 50 zwischen den Flügen“.

---

## Bildschirm 2 – Flug hinzufügen

### Bewertung

| Entwurf | Urteil | Größte Stärke | Größtes Problem |
|---|---|---|---|
| Claude | Agentur | Verständliches Formular, sichtbarer Treffer, überzeugende Bordkartenalternative | Kleine Datumsschaltflächen; Scanner und Datenschutzversprechen sind funktional nicht belegt |
| X | Agentur, zurückhaltend | Klarste Trennung der Eingaben und gut lesbare Trefferprüfung | Weniger markant als Claudes Entwurf |
| Y | Agenturidee, noch nicht produktreif | Schnellster denkbarer Weg für erfahrene Nutzer | Parser und Datumsinterpretation verursachen zusätzliche Fehlermöglichkeiten |

**[S]** Claudes Variante ergänzt einen Bordkartenscanner, der im Pflichtenkatalog nicht verlangt wird. Die sichtbare Aussage, dass das Bild nicht gespeichert werde, ist ein technisches Versprechen und darf nicht allein aus einem Designentwurf übernommen werden.

### Platz 1: **Claude – Flug eintragen**

Claude verbindet die fachlich verständliche Standardsuche mit einer sinnvollen alternativen Eingabemethode und erreicht dabei die stärkste produktspezifische Gestaltung.

### Je eine Verbesserung

| Entwurf | Verbesserung |
|---|---|
| Claude | Die Datumswahl auf großzügige, tatsächlich bequem antippbare Flächen vergrößern. |
| X | Die primäre Bestätigung im Tastaturzustand dauerhaft sichtbar halten. |
| Y | Bei unklarem Datum oder mehreren Treffern automatisch auf die getrennte Eingabe wechseln. |

**[G]** Rund 44 × 44 Punkte sind ein sinnvoller iOS-Richtwert für Berührungsflächen. Die tatsächliche Trefferfläche lässt sich aus Claudes Screenshot allein nicht feststellen.

**Strenger Freigabetest:** Keine dieser drei Varianten beweist anhand eines Standbilds die Einhaltung der Drei-Schritte-Vorgabe. Dazu braucht es einen interaktiven Test einschließlich Tastatur, Datumswahl und mehrerer Treffer.

---

## Bildschirm 3 – Flugdetail

### Bewertung

| Entwurf | Urteil | Größte Stärke | Größtes Problem |
|---|---|---|---|
| Claude | Agentur | Sehr ausgeprägte Markenidentität; geplante und erwartete Zeiten direkt nebeneinander | Kleine Beschriftungen, fehlende sichtbare Terminal- und Bandangaben |
| X | Agentur | Vollständigste zusammenhängende Informationsdarstellung | Der zusätzliche Zubringerstreifen ist noch nicht sauber begründet |
| Y | Agentur | Hervorragende unmittelbare Gate-Orientierung | Für die Zeit nach dem Abflug in dieser statischen Gewichtung ungeeignet |

**[S]** Bei Claude fehlen auf dem gelieferten Detailbild Terminal und Gepäckband, obwohl diese ausdrücklich im Pflichtenkatalog stehen. Außerdem werden vier Klappziffernblöcke gleichzeitig eingesetzt. Dadurch konkurrieren geplante und tatsächlich relevante Zeiten optisch miteinander.

**[G]** Die Kombination von Registrierung, Flugzeugtyp und vorherigem Flug muss aus einer belastbaren Datenquelle stammen. Die Registrierung allein beweist nicht, dass die Maschine tatsächlich den vorgesehenen Anschluss fliegen wird.

### Platz 1: **X – Kontrollabschnitt**

X trennt Soll- und Erwartungszeiten verständlich, erfüllt die meisten Detailpflichten sichtbar und setzt das Bordkartenmotiv dort ein, wo es die Informationsarchitektur verbessert.

### Je eine Verbesserung

| Entwurf | Verbesserung |
|---|---|
| Claude | Nur die erwarteten Zeiten als Klappziffern darstellen und den frei werdenden Platz für Terminal und Band verwenden. |
| X | Den nicht eindeutig skalierten Zubringerstreifen durch eine beschriftete Bodenzeit ersetzen. |
| Y | Nach dem Abflug automatisch den hervorgehobenen Gate-Abschnitt auf Ankunft und Gepäckband umstellen. |

---

## Bildschirm 4 – Fluggastrechte

### Bewertung

| Entwurf | Urteil | Größte Stärke | Größtes Problem |
|---|---|---|---|
| Claude | Agentur | Stärkste unmittelbare Inszenierung des finanziellen Nutzens | Betrag und Stempel vermitteln mehr Sicherheit als die ungeklärte Ursache erlaubt |
| X | Agentur | Sehr nachvollziehbare Herleitung mit geringer Leselast | Bedingtheit des Anspruchs könnte stärker hervortreten |
| Y | Agentur | Nachvollziehbare Prüfakte mit konkretem Arbeitsergebnis | Mehr Text, weniger unmittelbare emotionale Wirkung |

### Ein konkreter Fehler im Claude-Entwurf

**[S]** Das Bild nennt Palma–Wien mit **1.362 km**.

**[E]** Aus den ungefähren geografischen Flughafenpositionen ergibt sich für PMI–VIE eher eine Größenordnung von rund **1.450 bis 1.460 km**. Die konkrete Distanz muss mit den tatsächlich hinterlegten Flughafenkoordinaten und der festgelegten Großkreisformel nachgerechnet werden.

Die Abweichung ändert in diesem Beispiel voraussichtlich nicht die 250-Euro-Stufe. Trotzdem ist sie für eine App, die gerade mit der korrekten Berechnung wirbt, ein ernst zu nehmender Qualitätsmangel.

**[G]** Besonders problematisch ist außerdem der unbedingte Fristaufdruck. Bei einem Flug Palma–Wien folgt aus dem bloßen Sachverhalt keine automatische Anwendbarkeit deutschen Verjährungsrechts.

### Platz 1: **Y – Prüfakte**

Y ist der überzeugendste Entwurf für ein echtes Produkt, weil er nicht nur Geld verspricht, sondern den Nutzer erkennen lässt, was geprüft wurde, was offenbleibt und welches Schreiben er tatsächlich erhält.

### Je eine Verbesserung

| Entwurf | Verbesserung |
|---|---|
| Claude | Den roten EU-261-Stempel durch einen gut sichtbaren Prüfstatus „Ursache noch offen“ ersetzen. |
| X | Die ungeklärte Ursache unmittelbar neben dem Betrag sichtbar machen. |
| Y | Vor dem Kopieren eine aufklappbare vollständige und bearbeitbare Briefvorschau anbieten. |

**Mein wichtigster Einwand gegen alle drei:** Der Prüfer darf nicht ausschließlich den attraktiven positiven Fall gestalten. „Kein Anspruch“, „Angaben fehlen“, „Anspruch möglicherweise gekürzt“ und „Sachverhalt rechtlich nicht eindeutig“ sind gleichwertige Produktionszustände. Ohne diese ist der Vorsprung nicht freigabereif.

---

## Bildschirm 5 – Logbuch

### Bewertung

| Entwurf | Urteil | Größte Stärke | Größtes Problem |
|---|---|---|---|
| Claude | Agentur | Die Erdumrundung ist ein merkfähiger emotionaler Vergleich | Die Statistik bleibt unvollständig; die Klappziffern werden zum Dekorationseffekt |
| X | Agentur, funktional | Vollständigste und am schnellsten auswertbare Registeransicht | Wenig erzählerischer Charakter |
| Y | Agentur | Eigene, datenbasierte Bildsprache ohne Weltkarte | Streifen beanspruchen Platz, obwohl ihr Informationsgewinn begrenzt ist |

**[S]** Claude stellt 18 Flüge, 41.300 km und 62 Stunden dar. Die Rechnung 41.300 − 40.075 = 1.225 km stimmt. Flughäfen, Länder und Airlines fehlen jedoch sichtbar.

Die Erdumrundung ist als Vergleich verständlich. Sie ist keine Aussage darüber, dass der Nutzer tatsächlich einmal geografisch um die Erde gereist ist.

### Platz 1: **X – Flugregister**

X erfüllt das Logbuch-Soll am vollständigsten und macht die tatsächlich wiederverwendbaren Flugdaten leichter zugänglich als die stärker dekorierten Alternativen.

### Je eine Verbesserung

| Entwurf | Verbesserung |
|---|---|
| Claude | Die fehlenden Statistikdimensionen unter der Hauptzeile ergänzen und dafür die Erdvergleichsgrafik verkleinern. |
| X | Die drei sekundären Kennzahlen als Filter zur jeweiligen Flugliste nutzbar machen. |
| Y | Die Streifenansicht als wählbare Analyseansicht statt als dauerhafte Standardliste anbieten. |

**[E] Produktentscheidung:** Für die tägliche Verwendung würde ich X bauen. Für einen späteren teilbaren Jahresrückblick würde ich Claudes Erdvergleich übernehmen, nicht dessen gesamte Registergestaltung.

---

## Bildschirm 6 – Bezahlseite

### Bewertung

| Entwurf | Urteil | Größte Stärke | Größtes Problem |
|---|---|---|---|
| Claude | Agentur | Sehr klare Vergleichstabelle und eine eigenständige Jahresoption | Verkauf einer noch nicht verfügbaren Leistung; unvollständige sichtbare Vertragsinformationen |
| X | Agentur | Transparentester vergleichbarer Kaufentscheid | Die geringe Anzahl exklusiver Leistungen ist unmittelbar sichtbar |
| Y | Agentur, redaktionell | Ehrlichster Einstieg für Nutzer mit nur einer Reise | Die Unterscheidung von Gratis und Plus verlangt etwas mehr Lesen |

### Was an Claudes Bezahlseite korrigiert werden muss

| Beobachtung | Einordnung | Urteil |
|---|---|---|
| 19,99 € jährlich und 2,99 € monatlich | [S] | Korrekt dargestellt |
| −44 % | [S] | Rechnerisch richtig, Vergleichsbasis sollte ausdrücklich genannt werden |
| 1,67 € im Monat | [S] | Rechnerisch korrekt; Jahresgesamtpreis bleibt hinreichend hervorgehoben |
| Live-Stand mit Sternchen „sobald verfügbar“ | [S] | Nicht als vorhandenen Plus-Vorteil verkaufen |
| Erinnerung zwei Tage vor Ende | [S] | Ungeprüftes Leistungsversprechen |
| Keine sichtbare Wiederherstellung | [S] | Im gezeigten Entwurf ergänzen |
| Keine sichtbaren Datenschutz- und Vertragslinks | [S] | Im gezeigten Entwurf ergänzen |
| Keine unmittelbar erkennbare Rückkehr zu Gratis | [S] | Im gezeigten Entwurf ergänzen |
| Automatische Verlängerung und Belastung nach Test | [G] | Vor Abschluss klar und zusammenhängend erklären |

### Platz 1: **X – Tarifblatt**

X stellt das vollständige wirtschaftliche Angebot am verständlichsten dar und kommt ohne ein noch nicht lieferbares Plus-Versprechen aus.

### Je eine Verbesserung

| Entwurf | Verbesserung |
|---|---|
| Claude | Die zukünftige Live-Leistung entfernen und den Platz für Kündigungs-, Wiederherstellungs- und Vertragsinformationen nutzen. |
| X | Die Schaltfläche zusätzlich mit der konkreten Folgebelastung formulieren, beispielsweise „7 Tage gratis, dann 19,99 €/Jahr“. |
| Y | Jahres- und Monatsoption nachweisbar testen, statt aus der Häufigkeit der Reisen eine optimale Vorauswahl abzuleiten. |

### Das größere Problem hinter der Bezahlseite

**[E] Ich würde die derzeitige Fassung 1 nicht allein wegen der schön gestalteten Bezahlseite als tragfähiges Abo-Produkt freigeben.**

Ein Nutzer bezahlt gegenwärtig für:

- mehr als drei kommende Flüge,
- lokale Erinnerungen,
- Tabellenexport.

Der stärkste behauptete Vorsprung, der Fluggastrechte-Prüfer, bleibt sinnvollerweise gratis. Das ist gut für Vertrauen und potenziell für Empfehlungen, aber kein Beleg dafür, dass genügend Nutzer Plus kaufen werden.

**[G]** Apple erwartet bei automatisch verlängernden Abonnements fortlaufenden Nutzen. Daraus folgt nicht, dass diese konkrete App abgelehnt würde. Es folgt aber, dass der Soll-Vermerk „Live-Stand, sobald Schnittstelle“ das kommerzielle und regulatorische Risiko nicht erledigt.

**[E]** 19,99 € sind ein testbarer Preisvorschlag, kein validierter Zielpreis. Ohne Datenlizenzkosten, Abwanderung und beobachtete Zahlungsbereitschaft kann hierzu keine ehrliche Wirtschaftlichkeitsfreigabe erfolgen.

---

## Gesamturteil zur Gestaltung

### KI-Standard oder Agentur?

| Entwurfsfamilie | Urteil | Begründung |
|---|---|---|
| Claude – Bordkarte | **Agentur** | Besonders konsistente Markenwelt, jedoch teilweise zu viel wiederholte Inszenierung |
| X – Lotlinie | **Agentur, produktorientiert** | Stärkste Informationsdisziplin und überwiegend gute technische Übertragbarkeit |
| Y – Lotlinie | **Agentur, konzeptionell** | Höchste Variation der Informationsarchitektur, stellenweise höhere Umsetzungsrisiken |

Keiner der drei Entwurfswege ist für mich bloßer KI-Standard. Alle vermeiden die typischen austauschbaren App-Baukästen grundsätzlich.

**Claude hat die unmittelbar stärkere, bereits sichtbar belegte Markenpersönlichkeit.** Lotlinie ist aus meiner Sicht das belastbarere System für ein datenintensives Produkt. Ob die violette Farbwelt und die schmale Überschrift auf echten Geräten ebenso stark funktionieren, muss erst eine gerenderte Gegenüberstellung zeigen.

Ich würde nicht sechs voneinander unabhängige Gewinner unverändert zusammensetzen. Das ergäbe eine App mit wechselnden Schriftwelten, Flächenregeln und Navigationskonventionen. Ich würde die **Informationsarchitektur der jeweiligen Sieger in ein einziges Gestaltungssystem übertragen.**

### Empfohlene Zusammenstellung

| Bildschirm | Übernehmen | Unverzichtbares Merkmal |
|---|---|---|
| 1 – Ihre Flüge | Y | Durchgehende Reiseachse und erklärbarer Umsteigepuffer |
| 2 – Hinzufügen | Claude | Getrennte Eingabe, direkter Treffer, alternative Erfassung |
| 3 – Detail | X | Zeittabelle und funktionaler Bordkartenabriss |
| 4 – Rechte | Y | Prüfstatus und sichtbares Schreiben |
| 5 – Logbuch | X | Vollständiges Flugregister |
| 6 – Bezahlseite | X | Ehrlicher Leistungsvergleich mit tatsächlichen Preisen |

---

## Abschließende Punktetabelle

**A** Eigenständigkeit · **B** Klarheit · **C** Bedienbarkeit · **D** Thema · **E** Abstand zu Flighty · **F** Umsetzbarkeit SwiftUI

Alle Punkte sind **[E]**, einschließlich der Reihenfolge. Bei den eigenen Varianten bewerte ich die beabsichtigte Gestaltung, nicht eine bereits nachgewiesene Renderingqualität.

| Bildschirm | Entwurf | A /25 | B /20 | C /15 | D /10 | E /20 | F /10 | Gesamt /100 | Einordnung | Platz |
|---|---|---:|---:|---:|---:|---:|---:|---:|---|---:|
| 1 Start | Claude | 23 | 16 | 12 | 10 | 19 | 9 | **89** | Agentur | 3 |
| 1 Start | X | 22 | 18 | 13 | 9 | 20 | 9 | **91** | Agentur | 2 |
| 1 Start | **Y** | **24** | **19** | **14** | **10** | **20** | **8** | **95** | **Agentur** | **1** |
| 2 Hinzufügen | **Claude** | **23** | **19** | **14** | **10** | **18** | **9** | **93** | **Agentur** | **1** |
| 2 Hinzufügen | X | 21 | 19 | 14 | 9 | 18 | 10 | **91** | Agentur | 2 |
| 2 Hinzufügen | Y | 23 | 16 | 12 | 8 | 19 | 7 | **85** | Agenturidee | 3 |
| 3 Detail | Claude | 24 | 16 | 12 | 10 | 20 | 8 | **90** | Agentur | 3 |
| 3 Detail | **X** | **23** | **19** | **14** | **10** | **20** | **9** | **95** | **Agentur** | **1** |
| 3 Detail | Y | 23 | 18 | 14 | 10 | 20 | 8 | **93** | Agentur | 2 |
| 4 Rechte | Claude | 23 | 15 | 12 | 9 | 20 | 9 | **88** | Agentur | 3 |
| 4 Rechte | X | 22 | 18 | 14 | 9 | 20 | 9 | **92** | Agentur | 2 |
| 4 Rechte | **Y** | **24** | **19** | **14** | **9** | **20** | **9** | **95** | **Agentur** | **1** |
| 5 Logbuch | Claude | 23 | 17 | 12 | 10 | 19 | 9 | **90** | Agentur | 2 |
| 5 Logbuch | **X** | **21** | **20** | **14** | **9** | **20** | **10** | **94** | **Agentur** | **1** |
| 5 Logbuch | Y | 22 | 17 | 12 | 9 | 20 | 9 | **89** | Agentur | 3 |
| 6 Bezahlseite | Claude | 23 | 15 | 11 | 10 | 19 | 9 | **87** | Agentur | 3 |
| 6 Bezahlseite | **X** | **21** | **19** | **14** | **9** | **19** | **10** | **92** | **Agentur** | **1** |
| 6 Bezahlseite | Y | 22 | 18 | 13 | 8 | 19 | 10 | **90** | Agentur | 2 |
| **Gesamt** | **Claude** | **139** | **98** | **73** | **59** | **115** | **53** | **537/600 · 89,5 %** | **Agentur** | **3** |
| **Gesamt** | **X** | **130** | **113** | **83** | **55** | **117** | **57** | **555/600 · 92,5 %** | **Agentur** | **1** |
| **Gesamt** | **Y** | **138** | **107** | **79** | **54** | **118** | **51** | **547/600 · 91,2 %** | **Agentur** | **2** |
| **Jeweiliger Sieger** | **Y / Claude / X / Y / X / X** | **136** | **115** | **84** | **57** | **117** | **55** | **564/600 · 94,0 %** | **Agentur** | **–** |
