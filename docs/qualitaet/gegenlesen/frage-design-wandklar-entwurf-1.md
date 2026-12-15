# Gegenlesen: frage-design-wandklar-entwurf-1

Stand: 2026-12-15 01:13 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-wandklar-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-wandklar-soll.md docs/qualitaet/gegenlesen/eingabe/design-wandklar-entwurf/m-1.png docs/qualitaet/gegenlesen/eingabe/design-wandklar-entwurf/m-2.png docs/qualitaet/gegenlesen/eingabe/design-wandklar-entwurf/m-3.png docs/qualitaet/gegenlesen/eingabe/design-wandklar-entwurf/m-4.png docs/qualitaet/gegenlesen/eingabe/design-wandklar-entwurf/m-5.png docs/qualitaet/gegenlesen/eingabe/design-wandklar-entwurf/m-6.png docs/qualitaet/gegenlesen/eingabe/design-wandklar-entwurf/m-7.png · geschätzte Kosten: 0.94 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

# 1. Grundstil

## Wandklar – „Doppelfalz“

**Inspiration:** Ein sorgfältig gesetztes Architektur-Handbuch, in dem Wandaufnahmen, Beobachtungen und nächste Schritte wie auf einem gut lesbaren Befundblatt zusammenfinden.

**Schriftpaar:** Source Serif 4 für Überschriften und hervorgehobene Aussagen, Source Sans 3 für Bedienung und Fließtext. Für Datumsangaben und redaktionelle Kennzeichnungen die vorhandene System-Monospace-Schrift.

**Wissensstand:**
- **Sicher – aus der Vorlage:** Funktionsumfang, Einschränkungen der Einschätzung und Erscheinungsbild der sieben Vergleichsbilder.
- **Aus dem Gedächtnis:** Beide genannten Schriftfamilien sind über Google Fonts verfügbar. Die konkrete Darstellung mit den jeweiligen Schriftschnitten habe ich hier nicht im Browser geprüft.
- **Entwurfsentscheidung:** Farben, Abstände, Typografie, Beispielbefunde und sämtliche nachfolgenden Gestaltungsbewertungen sind eigene Vorschläge, keine empirisch belegten Wirkungsversprechen.

```css
:root {
  --bg: #F3F1F6;
  --fg: #241E2C;
  --mute: #62596C;
  --ac: #592584;
  --onac: #FFFFFF;
  --ac2: #E5D8F3;
  --card: #FFFFFF;
  --line: #C9C1D1;
  --radius: 5px;
  --stroke: 2px;
  --font: "Source Sans 3", Arial, sans-serif;
  --font-head: "Source Serif 4", Georgia, serif;
  --mono: ui-monospace, "SFMono-Regular", monospace;
  --ok: #176343;
  --warn: #984600;
  --bad: #A32637;
  --wall: #D8D5D4;
  --mold: #484247;
}
```

### Gestaltungsregeln

| Element | Festlegung |
|---|---|
| Eigene Marke 1: Doppelfalz | Zwei kurze parallele Linien vor redaktionellen Bezeichnungen. Wiedererkennung ohne Logo oder dekoratives Symbol. |
| Eigene Marke 2: Suchwinkel | Zwei gegenüberliegende, über das Foto hinausragende Winkel. Sie kennzeichnen die Aufnahme, nicht einen vermeintlich vermessenen Befall. |
| Eigene Marke 3: Randregister | Kompakte Beschriftungen für Datum, Aufnahme, Vergleich und Befund. Nicht für längere Texte. |
| Typografie | 36–44 px für Leitaussagen, 23–28 px für Abschnittstitel, 18–20 px für Inhalte und Hauptaktionen, 14–16 px für ergänzende Angaben. |
| Flächen | Kühler, leicht violetter Papiergrund, dunkle Schrift, gezielte violette Flächen. Weiß für tatsächliche Arbeitsbereiche, nicht für jede Textgruppe. |
| Dringlichkeit | Grün, Orange und Rot ausschließlich für die drei ausgeschriebenen Handlungsstufen. Niemals Farbe allein. |
| Fotos | Die Verläufe dienen ausschließlich den verlangten Foto-Platzhaltern. Keine Verläufe in der übrigen Oberfläche. |
| Navigation | Vier Ziele und eine deutlich als Aktion gestaltete mittlere Schaltfläche. Keine fünfte, inhaltlich leere Registerkarte. |
| Übersetzung | Keine Versalien für längere Bezeichnungen, keine erzwungenen Einzeiler für Inhalte, keine horizontale Verkleinerung der Schrift. |

**Wichtiger Widerspruch zum Briefing:** Acht Sprachen, gute Alterslesbarkeit und fünf dauerhaft ausgeschriebene Navigationsbeschriftungen lassen sich bei 390 px nicht für sämtliche Schriftvergrößerungen garantieren. Die Entwürfe zeigen die deutsche Normalgröße. In der Umsetzung müssen größere Schriftstufen eine angepasste Navigation erhalten. Einfach die Schrift zu verkleinern wäre die falsche Lösung.

# 2. Bildschirmentwürfe

Die HTML-Blöcke verwenden die gemeinsamen Variablen aus Abschnitt 1. Die Schriften werden im umgebenden Dokument bereitgestellt. Die Inhalte sind illustrative Anwendungszustände, keine tatsächlichen Auswertungen. Die reservierten oberen und unteren Abstände sind für die iPhone-Systembereiche gedacht.

### 1-a Aufnahmeblatt: Statt eines zentrierten Aufforderungssatzes mit zwei gleichrangigen Knöpfen führt ein bebildertes Aufnahmeblatt mit klarer Hauptaktion in die Prüfung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:54px 22px 0">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <div style="font:700 26px/1.2 var(--font-head)">Wandklar</div>
      <div style="font-size:16px;font-weight:600;color:var(--ac)">3 Prüfungen frei</div>
    </div>
    <div style="margin-top:34px;font:700 38px/1.12 var(--font-head);letter-spacing:-1px">Ist das Schimmel?</div>
    <div style="margin-top:12px;font-size:19px;line-height:1.35">Ein Foto hilft, den Fleck und die Dringlichkeit einzuschätzen.</div>
    <div style="margin-top:27px;color:var(--ac);font:600 14px/1.3 var(--mono);letter-spacing:1px">
      <span style="display:inline-block;width:32px;height:5px;border-block:var(--stroke) solid var(--ac);vertical-align:middle;margin-right:10px"></span>FOTOHILFE
    </div>
    <div style="position:relative;margin:16px 7px 0;height:165px;background:radial-gradient(ellipse 16% 26% at 44% 46%,var(--mold) 8%,var(--wall)),radial-gradient(ellipse 7% 10% at 57% 61%,var(--mold),var(--wall)),radial-gradient(ellipse 5% 8% at 59% 37%,var(--mold),var(--wall)),radial-gradient(ellipse 4% 9% at 34% 66%,var(--mold),var(--wall));background-blend-mode:darken">
      <div style="position:absolute;left:-7px;top:-7px;width:37px;height:27px;border-left:calc(2 * var(--stroke)) solid var(--ac);border-top:calc(2 * var(--stroke)) solid var(--ac)"></div>
      <div style="position:absolute;right:-7px;bottom:-7px;width:37px;height:27px;border-right:calc(2 * var(--stroke)) solid var(--ac);border-bottom:calc(2 * var(--stroke)) solid var(--ac)"></div>
      <div style="position:absolute;right:0;top:0;padding:5px 9px;background:var(--bg);font-size:14px;color:var(--mute)">Beispiel</div>
    </div>
    <div style="margin-top:17px;font-size:18px;line-height:1.3">Fotografiere auch etwas Wand rund um den Fleck.</div>
    <div style="margin-top:23px;background:var(--ac);color:var(--onac);padding:16px 18px;border-radius:var(--radius);display:flex;align-items:center;justify-content:space-between;font-size:20px;font-weight:700">
      <span>Kamera öffnen</span><span>→</span>
    </div>
    <div style="padding:13px 0;color:var(--ac);font-size:18px;font-weight:600;text-decoration:underline">Foto aus der Mediathek wählen</div>
    <div style="border-top:var(--stroke) solid var(--line);padding-top:13px;font-size:17px;line-height:1.35;color:var(--mute)">Nur das gewählte Foto wird zur Auswertung gesendet. Das Ergebnis ist kein Gutachten.</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1fr 1fr 104px 1fr 1fr;text-align:center;font:600 16px/56px var(--font);padding:8px 4px 30px;background:var(--card);border-top:var(--stroke) solid var(--line)">
    <b style="color:var(--ac);background:var(--ac2);border-bottom:calc(2 * var(--stroke)) solid var(--ac)">Prüfen</b>
    <span>Verlauf</span>
    <b style="background:var(--ac);color:var(--onac);border-radius:var(--radius)">Foto prüfen</b>
    <span>Lüften</span><span>Profil</span>
  </nav>
</div>
```

### 1-b Wandrand: Eine asymmetrische Bild-Text-Komposition erklärt zunächst den Nutzen und die Grenzen, während die Aufnahmeaktionen gemeinsam am unteren Rand liegen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:54px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <span style="font:700 27px var(--font-head)">Wandklar</span>
      <span style="font-size:16px;color:var(--ac);font-weight:600">3 Prüfungen frei</span>
    </div>
    <div style="margin-top:35px;display:grid;grid-template-columns:128px 1fr;gap:23px;align-items:center">
      <div style="position:relative;margin-left:6px;height:210px;background:radial-gradient(ellipse 35% 15% at 49% 39%,var(--mold) 8%,var(--wall)),radial-gradient(ellipse 14% 7% at 69% 50%,var(--mold),var(--wall)),radial-gradient(ellipse 8% 5% at 38% 57%,var(--mold),var(--wall));background-blend-mode:darken">
        <div style="position:absolute;left:-6px;top:-7px;width:32px;height:32px;border-top:calc(2 * var(--stroke)) solid var(--ac);border-left:calc(2 * var(--stroke)) solid var(--ac)"></div>
        <div style="position:absolute;right:-6px;bottom:-7px;width:32px;height:32px;border-right:calc(2 * var(--stroke)) solid var(--ac);border-bottom:calc(2 * var(--stroke)) solid var(--ac)"></div>
        <div style="position:absolute;bottom:0;left:0;background:var(--bg);padding:5px 7px;font-size:14px;color:var(--mute)">Beispiel</div>
      </div>
      <div>
        <div style="color:var(--ac);font:600 14px var(--mono)">
          <span style="display:inline-block;width:22px;height:5px;border-block:var(--stroke) solid var(--ac);margin-right:7px;vertical-align:middle"></span>FOTO
        </div>
        <div style="margin-top:13px;font:700 36px/1.12 var(--font-head);letter-spacing:-1px">Fleck an<br>der Wand?</div>
        <div style="margin-top:14px;font-size:18px;line-height:1.35">Lass ihn anhand eines Fotos einschätzen.</div>
      </div>
    </div>
    <div style="margin-top:36px;border-top:var(--stroke) solid var(--fg);padding-top:16px">
      <div style="font:700 24px/1.2 var(--font-head)">Was du erfährst</div>
      <div style="margin-top:9px;font-size:19px;line-height:1.35">Ob Schimmel möglich ist, was sonst dahinterstecken könnte und wie dringend du handeln solltest.</div>
    </div>
    <div style="margin-top:18px;font-size:18px;line-height:1.35;color:var(--mute)">Keine Bestimmung der Schimmelart und kein Gutachten.</div>
  </div>
  <div style="position:absolute;bottom:100px;left:0;right:0;background:var(--ac2);padding:17px 22px 20px">
    <div style="display:grid;grid-template-columns:1.2fr 1fr;gap:15px;align-items:center">
      <div style="background:var(--ac);color:var(--onac);padding:16px 8px;border-radius:var(--radius);font-weight:700;text-align:center;font-size:18px">Foto aufnehmen</div>
      <div style="color:var(--ac);font-size:18px;font-weight:600;text-decoration:underline">Foto auswählen</div>
    </div>
    <div style="margin-top:13px;font-size:17px;line-height:1.3">Nur dein gewähltes Foto wird zur Auswertung gesendet.</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1fr 1fr 104px 1fr 1fr;text-align:center;font:600 16px/56px var(--font);padding:8px 4px 30px;background:var(--card);border-top:var(--stroke) solid var(--line)">
    <b style="background:var(--ac2);color:var(--ac);border-bottom:calc(2 * var(--stroke)) solid var(--ac)">Prüfen</b>
    <span>Verlauf</span><b style="background:var(--ac);color:var(--onac);border-radius:var(--radius)">Foto prüfen</b>
    <span>Lüften</span><span>Profil</span>
  </nav>
</div>
```

### 2-a Offene Antwort: Anstelle des großen Fotos mit Drehkreis und Fortschrittsbalken steht eine redaktionelle Statusmeldung mit kleinem Aufnahmebeleg und Erklärung der Grenzen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:55px 23px 0">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <span style="font:700 25px var(--font-head)">Wandklar</span>
      <span style="font-size:17px;color:var(--ac);font-weight:600">Ansicht schließen</span>
    </div>
    <div style="margin-top:60px;font:600 15px var(--mono);color:var(--ac);letter-spacing:1px">
      <span style="display:inline-block;width:34px;height:5px;border-block:var(--stroke) solid var(--ac);vertical-align:middle;margin-right:10px"></span>FOTOPRÜFUNG
    </div>
    <div style="margin-top:19px;font:700 40px/1.13 var(--font-head);letter-spacing:-1px">Dein Foto wird<br>ausgewertet.</div>
    <div style="margin-top:18px;font-size:20px;line-height:1.4">Wir warten noch auf die Einschätzung der KI.</div>
    <div style="margin-top:34px;display:grid;grid-template-columns:100px 1fr;gap:20px;align-items:center;border-block:var(--stroke) solid var(--line);padding:20px 0">
      <div style="height:94px;background:radial-gradient(ellipse 25% 22% at 47% 44%,var(--mold),var(--wall)),radial-gradient(ellipse 9% 9% at 65% 62%,var(--mold),var(--wall)),radial-gradient(ellipse 7% 7% at 36% 66%,var(--mold),var(--wall));background-blend-mode:darken"></div>
      <div>
        <div style="font:700 22px var(--font-head)">Deine Aufnahme</div>
        <div style="margin-top:7px;color:var(--mute);font-size:18px">Heute, 09:41 Uhr</div>
        <div style="margin-top:5px;color:var(--mute);font-size:17px">Ein Foto gesendet</div>
      </div>
    </div>
    <div style="margin-top:37px;font:700 24px/1.25 var(--font-head)">Was ein Foto zeigen kann</div>
    <div style="margin-top:12px;font-size:19px;line-height:1.4">Die KI beurteilt sichtbare Auffälligkeiten. Sie kann weder die Feuchtigkeit in der Wand messen noch die Schimmelart bestimmen.</div>
  </div>
  <div style="position:absolute;bottom:46px;left:23px;right:23px;border-top:var(--stroke) solid var(--line);padding-top:16px;font-size:17px;line-height:1.4;color:var(--mute)">Das Ergebnis ist eine Einschätzung und ersetzt keine Untersuchung vor Ort.</div>
</div>
```

### 2-b Warteblatt: Eine schmale, durchgehende Bildspalte begleitet den Wartezustand, während die rechte Spalte Status und Aussagegrenzen ohne simulierten Fortschritt trennt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:54px 22px 0;display:flex;justify-content:space-between;align-items:center">
    <span style="font:700 26px var(--font-head)">Wandklar</span>
    <span style="font-size:17px;font-weight:600;color:var(--ac)">Schließen</span>
  </div>
  <div style="margin-top:35px;height:407px;display:grid;grid-template-columns:112px 1fr">
    <div style="position:relative;background:radial-gradient(ellipse 40% 10% at 42% 40%,var(--mold) 5%,var(--wall)),radial-gradient(ellipse 16% 5% at 68% 49%,var(--mold),var(--wall)),radial-gradient(ellipse 10% 3% at 37% 54%,var(--mold),var(--wall));background-blend-mode:darken">
      <div style="position:absolute;left:13px;bottom:16px;writing-mode:vertical-rl;transform:rotate(180deg);color:var(--fg);font:600 14px var(--mono);letter-spacing:2px">DEIN FOTO · AUSSCHNITT</div>
      <div style="position:absolute;top:13px;right:12px;width:28px;height:28px;border-top:calc(2 * var(--stroke)) solid var(--ac);border-right:calc(2 * var(--stroke)) solid var(--ac)"></div>
    </div>
    <div style="padding:29px 20px;background:var(--ac2)">
      <div style="font:600 14px var(--mono);color:var(--ac)">STATUS</div>
      <div style="margin-top:18px;font:700 33px/1.15 var(--font-head)">Warten auf die Antwort</div>
      <div style="margin-top:23px;font-size:19px;line-height:1.4">Das Foto wurde zur Auswertung übermittelt.</div>
      <div style="margin-top:20px;border-top:var(--stroke) solid var(--ac);padding-top:15px;font-size:18px;line-height:1.35">Es liegt noch kein Befund vor.</div>
    </div>
  </div>
  <div style="padding:28px 23px 0">
    <div style="font:700 25px/1.2 var(--font-head)">Keine Messung</div>
    <div style="margin-top:11px;font-size:19px;line-height:1.4">Ein Foto allein verrät nicht, wie feucht die Wand ist. Auch andere Ursachen können wie Schimmel aussehen.</div>
    <div style="margin-top:20px;font-size:18px;color:var(--mute);line-height:1.35">Die Einschätzung ersetzt kein Gutachten.</div>
  </div>
  <div style="position:absolute;bottom:42px;left:23px;right:23px;border-top:var(--stroke) solid var(--line);padding-top:15px;color:var(--ac);font-weight:600;font-size:18px">Zurück zu Prüfen</div>
</div>
```

### 3-a Fünferleiste: Vier ausgeschriebene Ziele umgeben eine massive Fotoaktion, während darüber eine einzelne anstehende Aufgabe statt einer zahlenlastigen Wohnungsübersicht steht.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:53px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <span style="font:700 26px var(--font-head)">Wandklar</span>
      <span style="font:500 15px var(--mono);color:var(--mute)">14. Dez.</span>
    </div>
    <div style="margin-top:35px;color:var(--ac);font:600 14px var(--mono);letter-spacing:1px">
      <span style="display:inline-block;vertical-align:middle;width:32px;height:5px;border-block:var(--stroke) solid var(--ac);margin-right:10px"></span>HEUTE VORGESEHEN
    </div>
    <div style="margin-top:15px;font:700 37px/1.13 var(--font-head)">Kontrollfoto<br>im Bad</div>
    <div style="margin-top:12px;font-size:19px;line-height:1.35">Fensterlaibung links</div>
    <div style="margin-top:25px;display:grid;grid-template-columns:145px 1fr;gap:20px;align-items:center">
      <div style="height:142px;background:radial-gradient(ellipse 24% 20% at 44% 48%,var(--mold),var(--wall)),radial-gradient(ellipse 9% 8% at 65% 61%,var(--mold),var(--wall)),radial-gradient(ellipse 6% 6% at 37% 66%,var(--mold),var(--wall));background-blend-mode:darken"></div>
      <div>
        <div style="font:500 14px var(--mono);color:var(--mute)">LETZTES FOTO</div>
        <div style="margin-top:7px;font:700 24px var(--font-head)">10. Dez.</div>
        <div style="margin-top:13px;color:var(--warn);font-size:18px;font-weight:700">Bald handeln</div>
      </div>
    </div>
    <div style="margin-top:22px;font-size:18px;line-height:1.4">Fotografiere die Stelle möglichst aus derselben Richtung und bei ähnlichem Licht.</div>
    <div style="margin-top:22px;background:var(--ac);color:var(--onac);padding:16px 17px;border-radius:var(--radius);font-weight:700;font-size:19px;display:flex;justify-content:space-between">
      <span>Kontrollfoto aufnehmen</span><span>→</span>
    </div>
    <div style="padding:17px 0;font-size:18px;font-weight:600;color:var(--ac);text-decoration:underline">Frühere Aufnahmen ansehen</div>
    <div style="margin-top:10px;border-top:var(--stroke) solid var(--line);padding-top:15px;font-size:17px;color:var(--mute);line-height:1.35">Eine andere Stelle prüfen? Nutze „Foto prüfen“ in der Menüleiste.</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1fr 1fr 104px 1fr 1fr;text-align:center;font:600 16px/56px var(--font);padding:8px 4px 30px;background:var(--card);border-top:var(--stroke) solid var(--line)">
    <b style="color:var(--ac);background:var(--ac2);border-bottom:calc(2 * var(--stroke)) solid var(--ac)">Prüfen</b>
    <span>Verlauf</span>
    <b style="background:var(--ac);color:var(--onac);border-radius:var(--radius)">Foto prüfen</b>
    <span>Lüften</span><span>Profil</span>
  </nav>
</div>
```

### 3-b Mittelsteg: Eine dunkle Navigationsleiste mit erhöhtem, hochformatigem Fotoknopf trennt die vier Ziele räumlich und ersetzt die drei gleichförmigen Symbolregister.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:54px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <div style="font:700 26px var(--font-head)">Wandklar</div>
      <div style="color:var(--mute);font-size:17px">14. Dezember</div>
    </div>
    <div style="margin-top:30px;border-top:var(--stroke) solid var(--fg);padding-top:16px;font:600 15px var(--mono);color:var(--ac)">LETZTE STELLE</div>
    <div style="margin-top:12px;font:700 36px/1.16 var(--font-head)">Bad</div>
    <div style="margin-top:5px;font-size:19px">Links neben dem Fenster</div>
    <div style="position:relative;margin:23px 7px 0;height:195px;background:radial-gradient(ellipse 16% 23% at 47% 44%,var(--mold) 5%,var(--wall)),radial-gradient(ellipse 6% 9% at 61% 58%,var(--mold),var(--wall)),radial-gradient(ellipse 4% 7% at 37% 63%,var(--mold),var(--wall));background-blend-mode:darken">
      <div style="position:absolute;top:-7px;left:-7px;width:33px;height:28px;border-top:calc(2 * var(--stroke)) solid var(--ac);border-left:calc(2 * var(--stroke)) solid var(--ac)"></div>
      <div style="position:absolute;bottom:-7px;right:-7px;width:33px;height:28px;border-bottom:calc(2 * var(--stroke)) solid var(--ac);border-right:calc(2 * var(--stroke)) solid var(--ac)"></div>
      <span style="position:absolute;left:0;bottom:0;background:var(--card);padding:7px 12px;font:500 15px var(--mono)">10. Dez.</span>
    </div>
    <div style="margin-top:26px;display:flex;justify-content:space-between;align-items:baseline">
      <span style="font-weight:700;font-size:19px;color:var(--warn)">Bald handeln</span>
      <span style="font-size:17px;color:var(--ac);text-decoration:underline">Zum Befund</span>
    </div>
    <div style="margin-top:19px;font-size:19px;line-height:1.4">Heute ist ein Kontrollfoto vorgesehen. Das vorige Bild hilft dir, den Ausschnitt wiederzufinden.</div>
    <div style="margin-top:20px;border:var(--stroke) solid var(--ac);border-radius:var(--radius);padding:14px 15px;color:var(--ac);font-size:19px;font-weight:700">Kontrollfoto für das Bad →</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:106px;background:var(--fg);color:var(--onac);display:grid;grid-template-columns:1fr 1fr 94px 1fr 1fr;text-align:center;align-items:start;font:600 16px/58px var(--font)">
    <span style="border-top:calc(3 * var(--stroke)) solid var(--ac2);color:var(--ac2)">Prüfen</span>
    <span style="padding-top:6px">Verlauf</span>
    <div style="margin-top:-25px;background:var(--ac2);border:calc(2 * var(--stroke)) solid var(--fg);border-radius:var(--radius);color:var(--ac);font-size:18px;line-height:1.1;padding:12px 4px 14px;font-weight:700">
      <div style="position:relative;width:27px;height:17px;margin:0 auto 8px">
        <span style="position:absolute;top:0;left:0;width:10px;height:9px;border-left:var(--stroke) solid var(--ac);border-top:var(--stroke) solid var(--ac)"></span>
        <span style="position:absolute;bottom:0;right:0;width:10px;height:9px;border-right:var(--stroke) solid var(--ac);border-bottom:var(--stroke) solid var(--ac)"></span>
      </div>Foto<br>prüfen
    </div>
    <span style="padding-top:6px">Lüften</span>
    <span style="padding-top:6px">Profil</span>
  </nav>
</div>
```

### 4-a Bildpaar: Statt einer chronologischen Liste gleichartiger Prüfungen zeigt der Verlauf die ausgewählte Wandstelle mit zwei unmittelbar vergleichbaren Aufnahmen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:52px 22px 0">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <div style="font:700 35px var(--font-head)">Verlauf</div>
      <div style="font-size:17px;color:var(--ac);font-weight:600">Stelle wechseln</div>
    </div>
    <div style="margin-top:23px;padding-top:15px;border-top:var(--stroke) solid var(--fg)">
      <div style="font:700 26px/1.2 var(--font-head)">Bad</div>
      <div style="margin-top:4px;font-size:18px;color:var(--mute)">Fensterlaibung links</div>
    </div>
    <div style="margin-top:25px;display:grid;grid-template-columns:1fr 1fr;gap:10px">
      <div>
        <div style="font:600 15px var(--mono);color:var(--mute);margin-bottom:9px">10. DEZ.</div>
        <div style="height:187px;background:radial-gradient(ellipse 21% 17% at 45% 43%,var(--mold),var(--wall)),radial-gradient(ellipse 8% 7% at 62% 56%,var(--mold),var(--wall)),radial-gradient(ellipse 5% 5% at 36% 60%,var(--mold),var(--wall));background-blend-mode:darken"></div>
        <div style="margin-top:9px;font-size:17px;color:var(--mute)">Früher</div>
      </div>
      <div>
        <div style="font:600 15px var(--mono);color:var(--ac);margin-bottom:9px">14. DEZ.</div>
        <div style="height:187px;background:radial-gradient(ellipse 25% 20% at 45% 43%,var(--mold) 9%,var(--wall)),radial-gradient(ellipse 10% 9% at 62% 56%,var(--mold),var(--wall)),radial-gradient(ellipse 6% 5% at 36% 60%,var(--mold),var(--wall));background-blend-mode:darken"></div>
        <div style="margin-top:9px;font-size:17px;color:var(--ac);font-weight:600">Heute</div>
      </div>
    </div>
    <div style="margin-top:19px;border-left:calc(2 * var(--stroke)) solid var(--ac);padding-left:14px;font-size:18px;line-height:1.35">Der Fleck wirkt heute dunkler. Unterschiedliches Licht kann den Eindruck verändern.</div>
    <div style="margin-top:19px;display:flex;justify-content:space-between;align-items:center;font-size:18px">
      <span style="font-weight:700;color:var(--warn)">Bald handeln</span>
      <span style="color:var(--ac);text-decoration:underline">Zum Befund</span>
    </div>
    <div style="margin-top:21px;background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:15px 16px;font-size:19px;font-weight:700;display:flex;justify-content:space-between"><span>Kontrollfoto aufnehmen</span><span>→</span></div>
    <div style="padding:14px 0;font-size:18px;font-weight:600;color:var(--ac);text-decoration:underline">PDF-Bericht erstellen</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1fr 1fr 104px 1fr 1fr;text-align:center;font:600 16px/56px var(--font);padding:8px 4px 30px;background:var(--card);border-top:var(--stroke) solid var(--line)">
    <span>Prüfen</span>
    <b style="background:var(--ac2);color:var(--ac);border-bottom:calc(2 * var(--stroke)) solid var(--ac)">Verlauf</b>
    <b style="background:var(--ac);color:var(--onac);border-radius:var(--radius)">Foto prüfen</b>
    <span>Lüften</span><span>Profil</span>
  </nav>
</div>
```

### 4-b Aufnahmeregister: Eine nach Ort und Datum geordnete Fotomatrix ersetzt die Ereignisliste und öffnet den gewählten Eintrag unterhalb der Übersicht.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:52px 22px 0">
    <div style="font:700 35px var(--font-head)">Verlauf</div>
    <div style="margin-top:23px;display:flex;align-items:center;justify-content:space-between">
      <span style="font:700 24px var(--font-head)">Dezember 2026</span>
      <span style="color:var(--ac);font-size:22px;font-weight:700">←</span>
    </div>
    <div style="margin-top:20px;display:grid;grid-template-columns:100px repeat(3,1fr);gap:8px;text-align:center;align-items:center;font-size:17px">
      <span style="text-align:left;color:var(--mute)">Stelle</span>
      <span>3.</span><span>10.</span><b style="color:var(--ac)">14.</b>
      <b style="text-align:left">Bad</b>
      <span style="font-size:22px;color:var(--mute)">–</span>
      <div style="height:61px;background:radial-gradient(ellipse 23% 25% at 44% 44%,var(--mold),var(--wall)),radial-gradient(ellipse 10% 10% at 65% 62%,var(--mold),var(--wall));background-blend-mode:darken"></div>
      <div style="height:61px;outline:calc(2 * var(--stroke)) solid var(--ac);outline-offset:var(--stroke);background:radial-gradient(ellipse 27% 28% at 44% 44%,var(--mold) 10%,var(--wall)),radial-gradient(ellipse 11% 12% at 65% 62%,var(--mold),var(--wall));background-blend-mode:darken"></div>
      <b style="text-align:left">Küche</b>
      <div style="height:61px;background:radial-gradient(ellipse 17% 23% at 59% 55%,var(--mold),var(--wall)),radial-gradient(ellipse 7% 8% at 42% 42%,var(--mold),var(--wall));background-blend-mode:darken"></div>
      <span style="color:var(--mute);font-size:22px">–</span><span style="color:var(--mute);font-size:22px">–</span>
    </div>
    <div style="margin-top:13px;font-size:16px;color:var(--mute)">Strich: an diesem Tag kein Foto.</div>
    <div style="margin-top:24px;background:var(--card);border-top:calc(2 * var(--stroke)) solid var(--ac);padding:17px 16px">
      <div style="font:600 14px var(--mono);color:var(--ac)">AUSGEWÄHLT · 14. DEZ.</div>
      <div style="font:700 26px var(--font-head);margin-top:8px">Bad</div>
      <div style="font-size:18px;color:var(--mute)">Fensterlaibung links</div>
      <div style="font-size:19px;font-weight:700;color:var(--warn);margin-top:13px">Bald handeln</div>
      <div style="font-size:18px;line-height:1.35;margin-top:8px">Schimmel ist möglich. Auch ein älterer Feuchtefleck kommt infrage.</div>
    </div>
    <div style="margin-top:17px;border:var(--stroke) solid var(--ac);border-radius:var(--radius);padding:13px 15px;font-size:18px;font-weight:700;color:var(--ac)">Mit dem 10. Dez. vergleichen →</div>
    <div style="display:flex;justify-content:space-between;margin-top:17px;font-size:17px;color:var(--ac);text-decoration:underline"><span>Zum Befund</span><span>PDF-Bericht</span></div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1fr 1fr 104px 1fr 1fr;text-align:center;font:600 16px/56px var(--font);padding:8px 4px 30px;background:var(--card);border-top:var(--stroke) solid var(--line)">
    <span>Prüfen</span><b style="background:var(--ac2);color:var(--ac);border-bottom:calc(2 * var(--stroke)) solid var(--ac)">Verlauf</b>
    <b style="background:var(--ac);color:var(--onac);border-radius:var(--radius)">Foto prüfen</b>
    <span>Lüften</span><span>Profil</span>
  </nav>
</div>
```

### 5-a Handlungsbefund: Die Dringlichkeit und der nächste sinnvolle Schritt stehen vor dem kleinen Foto, während Sicherheit und zweite Erklärung ohne Prozentzahl oder Aufklappkarten sichtbar bleiben.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:51px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:17px">
      <span style="color:var(--ac);font-weight:600">← Zurück</span>
      <span style="color:var(--mute)">14. Dez. · Bad</span>
    </div>
    <div style="margin-top:26px;font:600 14px var(--mono);letter-spacing:1px;color:var(--ac)">
      <span style="display:inline-block;width:31px;height:5px;border-block:var(--stroke) solid var(--ac);margin-right:10px;vertical-align:middle"></span>EINSCHÄTZUNG
    </div>
    <div style="margin-top:14px;border-left:calc(3 * var(--stroke)) solid var(--warn);padding-left:14px">
      <div style="font:700 36px/1.15 var(--font-head);color:var(--warn)">Bald handeln</div>
      <div style="margin-top:6px;font-size:21px;font-weight:600">Schimmel ist möglich.</div>
    </div>
    <div style="margin-top:20px;font-size:19px;line-height:1.4">Dokumentiere die Stelle und kläre zeitnah, woher die Feuchtigkeit kommt. Informiere als Mieter deinen Vermieter.</div>
    <div style="margin-top:21px;display:grid;grid-template-columns:105px 1fr;gap:17px;align-items:center">
      <div style="height:115px;background:radial-gradient(ellipse 27% 21% at 46% 45%,var(--mold) 8%,var(--wall)),radial-gradient(ellipse 10% 9% at 65% 60%,var(--mold),var(--wall)),radial-gradient(ellipse 7% 6% at 33% 65%,var(--mold),var(--wall));background-blend-mode:darken"></div>
      <div style="font-size:18px;line-height:1.32">
        <b>Warum?</b>
        <div style="margin-top:5px">Die dunklen Punkte sind unregelmäßig verteilt. Das kann zu Schimmel passen.</div>
      </div>
    </div>
    <div style="margin-top:19px;border-top:var(--stroke) solid var(--line);padding-top:14px">
      <div style="font:700 23px/1.2 var(--font-head)">Wie sicher ist das?</div>
      <div style="margin-top:7px;font-size:18px;line-height:1.35">Die Einschätzung ist unsicher. Auch ein Fleck durch Kondenswasser ist möglich.</div>
      <div style="margin-top:8px;font-size:17px;line-height:1.3;color:var(--mute)">Keine Bestimmung der Schimmelart. Kein Gutachten.</div>
    </div>
    <div style="margin-top:18px;background:var(--ac);color:var(--onac);padding:15px 16px;border-radius:var(--radius);font-size:18px;font-weight:700;display:flex;justify-content:space-between"><span>Ursachen-Check starten</span><span>9 Fragen</span></div>
    <div style="margin-top:14px;font-size:18px;color:var(--ac);font-weight:600;text-decoration:underline">PDF-Bericht für den Vermieter</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1fr 1fr 104px 1fr 1fr;text-align:center;font:600 16px/56px var(--font);padding:8px 4px 30px;background:var(--card);border-top:var(--stroke) solid var(--line)">
    <b style="background:var(--ac2);color:var(--ac);border-bottom:calc(2 * var(--stroke)) solid var(--ac)">Prüfen</b>
    <span>Verlauf</span><b style="background:var(--ac);color:var(--onac);border-radius:var(--radius)">Foto prüfen</b>
    <span>Lüften</span><span>Profil</span>
  </nav>
</div>
```

### 5-b Zwei Erklärungen: Der Befund stellt zwei mögliche Deutungen als offene Gegenüberstellung dar und schließt mit einer getrennten Handlungszone statt einer vermeintlich sicheren Diagnose.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:50px 22px 0">
    <div style="display:flex;justify-content:space-between;font-size:17px;color:var(--ac);font-weight:600">
      <span>← Zurück</span><span>PDF-Bericht</span>
    </div>
    <div style="margin-top:24px;display:grid;grid-template-columns:1fr 89px;gap:15px;align-items:center">
      <div>
        <div style="font:500 14px var(--mono);color:var(--mute)">BAD · 14. DEZ.</div>
        <div style="font:700 32px/1.13 var(--font-head);margin-top:9px">Was könnte das sein?</div>
      </div>
      <div style="height:101px;background:radial-gradient(ellipse 27% 22% at 44% 45%,var(--mold) 8%,var(--wall)),radial-gradient(ellipse 10% 9% at 65% 61%,var(--mold),var(--wall));background-blend-mode:darken"></div>
    </div>
    <div style="margin-top:22px;border-top:var(--stroke) solid var(--fg);display:grid;grid-template-columns:37px 1fr;gap:10px;padding-top:14px">
      <span style="font:700 28px var(--font-head);color:var(--ac)">A</span>
      <div>
        <div style="font:700 23px var(--font-head)">Schimmel</div>
        <div style="margin-top:5px;font-size:18px;line-height:1.33">Die dunklen, verstreuten Punkte könnten dafür sprechen.</div>
      </div>
    </div>
    <div style="margin-top:16px;border-top:var(--stroke) solid var(--line);display:grid;grid-template-columns:37px 1fr;gap:10px;padding-top:14px">
      <span style="font:700 28px var(--font-head);color:var(--ac)">B</span>
      <div>
        <div style="font:700 23px var(--font-head)">Feuchtefleck</div>
        <div style="margin-top:5px;font-size:18px;line-height:1.33">Auch getrocknetes Kondenswasser kann Spuren hinterlassen.</div>
      </div>
    </div>
    <div style="margin-top:17px;font-size:18px;line-height:1.35;color:var(--mute)"><b>Unsicher:</b> Das Foto reicht nicht aus, um die Ursache zu bestätigen.</div>
  </div>
  <div style="margin-top:19px;background:var(--card);border-left:calc(3 * var(--stroke)) solid var(--warn);padding:15px 22px 16px 17px">
    <div style="font:700 27px var(--font-head);color:var(--warn)">Bald handeln</div>
    <div style="font-size:18px;line-height:1.35;margin-top:6px">Halte die Stelle fest und lass die Feuchtigkeitsursache zeitnah klären.</div>
    <div style="margin-top:13px;color:var(--ac);font-size:18px;font-weight:700;text-decoration:underline">Ursachen-Check · 9 Fragen →</div>
  </div>
  <div style="padding:15px 22px 0;font-size:17px;line-height:1.3;color:var(--mute)">Keine Artbestimmung, kein Gutachten.</div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1fr 1fr 104px 1fr 1fr;text-align:center;font:600 16px/56px var(--font);padding:8px 4px 30px;background:var(--card);border-top:var(--stroke) solid var(--line)">
    <b style="background:var(--ac2);color:var(--ac);border-bottom:calc(2 * var(--stroke)) solid var(--ac)">Prüfen</b>
    <span>Verlauf</span><b style="background:var(--ac);color:var(--onac);border-radius:var(--radius)">Foto prüfen</b>
    <span>Lüften</span><span>Profil</span>
  </nav>
</div>
```

### 6-a Datenblatt: Statt eines Premium-Banners und einer langen Einstellungsliste stehen die lokale Speicherung, die Fotoübertragung und ein sachlicher Vertragsabschnitt im Vordergrund.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:52px 22px 0">
    <div style="font:700 36px var(--font-head)">Profil</div>
    <div style="margin-top:25px;font:600 14px var(--mono);letter-spacing:1px;color:var(--ac)">
      <span style="display:inline-block;width:31px;height:5px;border-block:var(--stroke) solid var(--ac);margin-right:10px;vertical-align:middle"></span>DEINE DATEN
    </div>
    <div style="margin-top:14px;font:700 27px/1.2 var(--font-head)">Auf diesem iPhone</div>
    <div style="margin-top:10px;font-size:19px;line-height:1.4">Deine Stellen und der Verlauf werden auf diesem Gerät gespeichert.</div>
    <div style="margin-top:13px;font-size:18px;line-height:1.35">Nur das zur Prüfung ausgewählte Foto wird zur Auswertung gesendet.</div>
    <div style="margin-top:12px;color:var(--ac);font-size:17px;text-decoration:underline">Datenschutz nachlesen</div>
    <div style="margin-top:24px;padding:18px 0;border-block:var(--stroke) solid var(--line)">
      <div style="font:700 25px var(--font-head)">Prüfungen &amp; Abo</div>
      <div style="margin-top:11px;display:flex;justify-content:space-between;align-items:baseline">
        <span style="font-size:18px">Kostenlos verfügbar</span>
        <b style="font-size:19px;color:var(--ac)">1 von 3</b>
      </div>
      <div style="margin-top:7px;font-size:18px;color:var(--mute)">Kein Abo aktiv.</div>
      <div style="margin-top:13px;font-size:18px;color:var(--ac);font-weight:700">Monats- und Jahresabo ansehen →</div>
      <div style="margin-top:12px;font-size:17px;color:var(--ac);text-decoration:underline">Käufe wiederherstellen</div>
    </div>
    <div style="margin-top:18px;font:700 23px var(--font-head)">App</div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;padding:14px 0;font-size:18px">
      <span>Sprache</span><span style="color:var(--ac);font-weight:600">Deutsch →</span>
    </div>
    <div style="display:flex;gap:24px;color:var(--ac);font-size:17px;text-decoration:underline;padding-top:7px">
      <span>Hilfe &amp; Kontakt</span><span>Bedingungen</span>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1fr 1fr 104px 1fr 1fr;text-align:center;font:600 16px/56px var(--font);padding:8px 4px 30px;background:var(--card);border-top:var(--stroke) solid var(--line)">
    <span>Prüfen</span><span>Verlauf</span>
    <b style="background:var(--ac);color:var(--onac);border-radius:var(--radius)">Foto prüfen</b>
    <span>Lüften</span>
    <b style="background:var(--ac2);color:var(--ac);border-bottom:calc(2 * var(--stroke)) solid var(--ac)">Profil</b>
  </nav>
</div>
```

### 6-b Prüfungsbuch: Ein transparentes Verbrauchsregister mit drei beschrifteten Einträgen ersetzt die Premium-Werbefläche und trennt den Abozugang von den Daten- und App-Einstellungen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:52px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <div style="font:700 35px var(--font-head)">Profil</div>
      <span style="font-size:17px;color:var(--ac);font-weight:600">Deutsch →</span>
    </div>
    <div style="margin-top:27px;font:600 14px var(--mono);color:var(--ac);letter-spacing:1px">KOSTENLOSE PRÜFUNGEN</div>
    <div style="margin-top:14px;font:700 31px/1.15 var(--font-head)">Eine ist noch frei.</div>
    <div style="margin-top:19px;border-top:var(--stroke) solid var(--fg);display:grid;grid-template-columns:42px 1fr auto;align-items:center;font-size:18px;line-height:45px">
      <span style="font-family:var(--mono);color:var(--mute)">01</span><span>10. Dezember</span><span style="color:var(--mute)">genutzt</span>
      <span style="font-family:var(--mono);color:var(--mute)">02</span><span>14. Dezember</span><span style="color:var(--mute)">genutzt</span>
      <b style="font-family:var(--mono);color:var(--ac)">03</b><b>Nächste Prüfung</b><b style="color:var(--ac)">frei</b>
    </div>
    <div style="border-top:var(--stroke) solid var(--line);padding-top:15px;font-size:18px;line-height:1.35">Kein Abo aktiv. Du entscheidest selbst, ob du danach ein Abo abschließt.</div>
    <div style="margin-top:16px;padding:14px 15px;border:var(--stroke) solid var(--ac);border-radius:var(--radius);color:var(--ac);font-weight:700;font-size:18px">Preise für Monat und Jahr →</div>
    <div style="margin-top:14px;color:var(--ac);font-size:17px;text-decoration:underline">Käufe wiederherstellen</div>
  </div>
  <div style="margin-top:23px;background:var(--ac2);padding:18px 22px">
    <div style="font:700 24px var(--font-head)">Daten auf diesem iPhone</div>
    <div style="margin-top:8px;font-size:18px;line-height:1.35">Der Verlauf bleibt auf deinem Gerät. Nur ausgewählte Fotos gehen zur Prüfung an die KI.</div>
    <div style="margin-top:11px;color:var(--ac);font-size:17px;font-weight:600;text-decoration:underline">Datenschutz</div>
  </div>
  <div style="padding:19px 22px 0;display:flex;justify-content:space-between;font-size:17px;color:var(--ac);font-weight:600">
    <span>Hilfe &amp; Kontakt</span><span>Bedingungen</span>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1fr 1fr 104px 1fr 1fr;text-align:center;font:600 16px/56px var(--font);padding:8px 4px 30px;background:var(--card);border-top:var(--stroke) solid var(--line)">
    <span>Prüfen</span><span>Verlauf</span>
    <b style="background:var(--ac);color:var(--onac);border-radius:var(--radius)">Foto prüfen</b>
    <span>Lüften</span>
    <b style="background:var(--ac2);color:var(--ac);border-bottom:calc(2 * var(--stroke)) solid var(--ac)">Profil</b>
  </nav>
</div>
```

### 7-a Tageslinie: Eine vertikale Zeitachse mit tatsächlich abhakbaren Lüftungsterminen ersetzt die Sammlung allgemeiner Maßnahmenkarten.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:52px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <div style="font:700 36px var(--font-head)">Lüften</div>
      <div style="font-size:17px;color:var(--ac);font-weight:600">Zeiten ändern</div>
    </div>
    <div style="margin-top:20px;font:600 14px var(--mono);color:var(--ac);letter-spacing:1px">
      <span style="display:inline-block;width:32px;height:5px;border-block:var(--stroke) solid var(--ac);vertical-align:middle;margin-right:10px"></span>HEUTE · 14. DEZ.
    </div>
    <div style="margin-top:14px;font:700 27px/1.2 var(--font-head)">Dein Lüftungsplan</div>
    <div style="margin-top:9px;font-size:18px;line-height:1.35">Eine von drei geplanten Lüftungen ist abgehakt.</div>
    <div style="position:relative;margin-top:24px">
      <div style="position:absolute;left:83px;top:19px;bottom:48px;border-left:var(--stroke) solid var(--line)"></div>
      <div style="position:relative;display:grid;grid-template-columns:72px 24px 1fr;gap:0;min-height:100px">
        <span style="padding-top:8px;font:600 19px var(--mono)">07:30</span>
        <span style="margin:12px 0 0 4px;width:15px;height:15px;background:var(--ac);border:var(--stroke) solid var(--ac)"></span>
        <div style="padding:6px 0 0 14px">
          <b style="font-size:19px">Morgens</b>
          <div style="margin-top:6px;color:var(--ac);font-size:17px">Erledigt · Rückgängig</div>
        </div>
      </div>
      <div style="position:relative;display:grid;grid-template-columns:72px 24px 1fr;min-height:124px">
        <span style="padding-top:8px;font:700 19px var(--mono);color:var(--ac)">12:30</span>
        <span style="margin:12px 0 0 4px;width:15px;height:15px;background:var(--bg);border:var(--stroke) solid var(--ac)"></span>
        <div style="padding:6px 0 0 14px">
          <b style="font-size:19px">Mittags</b>
          <div style="margin-top:10px;background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:12px;font-size:18px;font-weight:700;text-align:center">Als erledigt abhaken</div>
        </div>
      </div>
      <div style="position:relative;display:grid;grid-template-columns:72px 24px 1fr;min-height:88px">
        <span style="padding-top:8px;font:600 19px var(--mono)">18:00</span>
        <span style="margin:12px 0 0 4px;width:15px;height:15px;background:var(--bg);border:var(--stroke) solid var(--mute)"></span>
        <div style="padding:6px 0 0 14px">
          <b style="font-size:19px">Abends</b>
          <div style="margin-top:8px;font-size:17px;color:var(--ac);text-decoration:underline">Abhaken</div>
        </div>
      </div>
    </div>
    <div style="border-top:var(--stroke) solid var(--line);padding-top:17px">
      <div style="font:700 23px var(--font-head)">Stoßlüften</div>
      <div style="margin-top:8px;font-size:18px;line-height:1.35">Fenster weit öffnen statt dauerhaft kippen. Die passende Dauer hängt unter anderem vom Wetter ab.</div>
      <div style="margin-top:10px;font-size:17px;color:var(--mute);line-height:1.3">Ein Haken hält deine Angabe fest. Die App misst keine Luftfeuchtigkeit.</div>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1fr 1fr 104px 1fr 1fr;text-align:center;font:600 16px/56px var(--font);padding:8px 4px 30px;background:var(--card);border-top:var(--stroke) solid var(--line)">
    <span>Prüfen</span><span>Verlauf</span>
    <b style="background:var(--ac);color:var(--onac);border-radius:var(--radius)">Foto prüfen</b>
    <b style="background:var(--ac2);color:var(--ac);border-bottom:calc(2 * var(--stroke)) solid var(--ac)">Lüften</b>
    <span>Profil</span>
  </nav>
</div>
```

### 7-b Nächster Termin: Die nächste selbst festgelegte Uhrzeit wird zum typografischen Hauptelement, ergänzt durch eine einzelne große Erledigt-Aktion und ein kompaktes Tagesprotokoll.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:52px 22px 0">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <div style="font:700 34px var(--font-head)">Lüften</div>
      <span style="font-size:17px;color:var(--ac);font-weight:600">Plan ändern</span>
    </div>
    <div style="margin-top:22px;font-size:18px;color:var(--mute)">Montag, 14. Dezember</div>
  </div>
  <div style="margin-top:24px;background:var(--ac2);padding:22px 22px 24px;border-left:calc(3 * var(--stroke)) solid var(--ac)">
    <div style="font:600 14px var(--mono);color:var(--ac);letter-spacing:1px">NÄCHSTE LÜFTUNG</div>
    <div style="display:flex;align-items:baseline;gap:12px;margin-top:4px">
      <span style="font:700 72px/1.15 var(--font-head);letter-spacing:-3px;color:var(--ac)">12:30</span>
      <span style="font-size:23px;font-weight:600">Uhr</span>
    </div>
    <div style="margin-top:8px;font-size:19px;line-height:1.35">Öffne die Fenster zum Stoßlüften weit.</div>
    <div style="margin-top:18px;background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:16px;text-align:center;font-weight:700;font-size:20px">Ich habe gelüftet</div>
  </div>
  <div style="padding:23px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <div style="font:700 24px var(--font-head)">Heute</div>
      <span style="font-size:17px;color:var(--mute)">1 von 3 erledigt</span>
    </div>
    <div style="margin-top:15px;display:grid;grid-template-columns:82px 1fr auto;gap:0;align-items:center;font-size:18px;line-height:49px;border-top:var(--stroke) solid var(--line)">
      <span style="font-family:var(--mono)">07:30</span>
      <span style="font-weight:600;color:var(--ac)">Erledigt</span>
      <span style="font-size:16px;color:var(--ac);text-decoration:underline">Rückgängig</span>
      <span style="font-family:var(--mono)">12:30</span>
      <b>Als Nächstes</b><span></span>
      <span style="font-family:var(--mono)">18:00</span>
      <span>Offen</span>
      <span style="font-size:16px;color:var(--ac);text-decoration:underline">Abhaken</span>
    </div>
    <div style="border-top:var(--stroke) solid var(--line);padding-top:15px;font-size:17px;line-height:1.35;color:var(--mute)">Die Zeiten sind dein Plan, keine Messwerte. Lüften allein behebt nicht jede Ursache feuchter Wände.</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1fr 1fr 104px 1fr 1fr;text-align:center;font:600 16px/56px var(--font);padding:8px 4px 30px;background:var(--card);border-top:var(--stroke) solid var(--line)">
    <span>Prüfen</span><span>Verlauf</span>
    <b style="background:var(--ac);color:var(--onac);border-radius:var(--radius)">Foto prüfen</b>
    <b style="background:var(--ac2);color:var(--ac);border-bottom:calc(2 * var(--stroke)) solid var(--ac)">Lüften</b>
    <span>Profil</span>
  </nav>
</div>
```

# 3. Empfehlungen je Bildschirm

## 3.1 Bewertungsmaßstab A–F

**Im Auftrag fehlen die inhaltlichen Definitionen von A–F.** Die Gewichte sind angegeben, die Kriterien selbst nicht. Ich verwende deshalb folgende eigene Operationalisierung. Die Bewertungen sind fachliche Entwurfsschätzungen, keine Nutzertest-Ergebnisse.

| Kriterium | Gewicht | Bewertungsfrage |
|---|---:|---|
| A – Aufgabenerfüllung | 25 % | Versteht der Nutzer sofort, was er hier tun kann und was als Nächstes sinnvoll ist? |
| B – Ehrlichkeit und Vertrauen | 20 % | Vermeidet der Entwurf Scheinsicherheit, Angstverkauf und missverständliche Versprechen? |
| C – Eigenständigkeit | 15 % | Unterscheidet sich der Aufbau strukturell vom Vergleich und von austauschbaren KI-Oberflächen? |
| D – Markencharakter | 10 % | Ist Wandklar auch ohne Logo erkennbar? |
| E – Lesbarkeit und Bedienbarkeit | 20 % | Funktioniert die Hierarchie auch für ältere oder besorgte Nutzer? |
| F – Umsetzbarkeit und Übersetzung | 10 % | Verträgt der Aufbau längere Texte, verschiedene Zustände und acht Sprachen? |

Bewertung je Kriterium von 1 bis 5. Gewichtete Gesamtnote auf einer Skala bis 100. Die Zahlen machen meine Abwägung nachvollziehbar, nicht objektiv.

## 3.2 Bewertungsmatrix

| Bildschirm | Variante | A | B | C | D | E | F | Gesamt |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 1 Start | **a – Aufnahmeblatt** | 5 | 5 | 4 | 5 | 5 | 4 | **95** |
| | b – Wandrand | 4 | 5 | 5 | 5 | 4 | 3 | 87 |
| 2 Warten | **a – Offene Antwort** | 5 | 5 | 4 | 4 | 5 | 5 | **95** |
| | b – Warteblatt | 4 | 5 | 5 | 5 | 3 | 3 | 83 |
| 3 Menüleiste | **a – Fünferleiste** | 5 | 5 | 4 | 4 | 5 | 4 | **93** |
| | b – Mittelsteg | 4 | 5 | 5 | 5 | 4 | 3 | 87 |
| 4 Verlauf | **a – Bildpaar** | 5 | 5 | 5 | 5 | 5 | 4 | **98** |
| | b – Aufnahmeregister | 4 | 5 | 5 | 4 | 3 | 3 | 81 |
| 5 Befund | **a – Handlungsbefund** | 5 | 5 | 5 | 4 | 5 | 4 | **96** |
| | b – Zwei Erklärungen | 4 | 5 | 5 | 5 | 4 | 4 | 89 |
| 6 Profil | **a – Datenblatt** | 4 | 5 | 4 | 4 | 5 | 5 | **90** |
| | b – Prüfungsbuch | 5 | 4 | 5 | 5 | 4 | 3 | 88 |
| 7 Lüften | a – Tageslinie | 4 | 5 | 5 | 4 | 4 | 3 | 85 |
| | **b – Nächster Termin** | 5 | 5 | 5 | 5 | 5 | 4 | **98** |

## 3.3 Begründung nach A–F

### 1. Start → a – Aufnahmeblatt

| Kriterium | Begründung |
|---|---|
| A | Die Person kommt wegen eines konkreten Flecks. Aufnahmehilfe und Kamera führen unmittelbar zur Lösung. |
| B | Übermittlung und Aussagegrenzen stehen vor der ersten Prüfung sichtbar im Bildschirm. |
| C | Der Bildleitfaden ersetzt das generische Zwei-Knopf-Onboarding. Variante b ist formal noch ungewöhnlicher. |
| D | Doppelfalz und Suchwinkel ergeben bereits beim ersten Kontakt eine eigene visuelle Sprache. |
| E | Die volle Textbreite ist deutlich robuster als der schmale Textstreifen neben dem Hochformatfoto in b. |
| F | Die Mediathek-Aktion kann problemlos mehrzeilig werden. Die zweispaltige Aktionszone in b ist empfindlicher. |

**Strenges Urteil:** Der Start darf keine verkleidete Verkaufsseite sein. Variante a beantwortet eine echte Nutzerfrage, bevor der Nutzer überhaupt bezahlt oder ein Foto hochlädt: Wie muss ich fotografieren?

Den doppelten Zugang über „Kamera öffnen“ und die mittlere Fotoaktion würde ich allerdings nach der ersten Prüfung reduzieren. Auf dem Erststart ist die Redundanz vertretbar, dauerhaft nicht.

### 2. Prüfen/Warten → a – Offene Antwort

| Kriterium | Begründung |
|---|---|
| A | Der aktuelle Zustand ist die größte Aussage. Keine konkurrierende Bildinszenierung. |
| B | Keine imaginären Prüfschritte, Prozentanzeigen oder erfundenen Restzeiten. |
| C | Der kleine Aufnahmebeleg und die redaktionelle Statusfläche unterscheiden sich strukturell vom Vergleich. |
| D | Doppelfalz, Serifenaussage und Aufnahmebeleg führen das Erscheinungsbild fort. |
| E | Ausreichend breite Textzeilen. Variante b verlangt unnötig viel Lesen in einer schmalen Spalte. |
| F | Die Statusmeldung lässt sich leicht durch echte Netzwerk-, Fehler- oder Wiederholungszustände ersetzen. |

**Strenges Urteil:** Eine schön animierte Lüge bleibt eine Lüge. Aussagen wie „Porenstruktur wird analysiert“ oder „Schimmelsporen werden identifiziert“ gehören hier nicht hin.

Für die echte App würde ich zusätzlich eine dezente, unbestimmte Aktivitätsanzeige verwenden, sofern tatsächlich eine Anfrage läuft. Kein prozentualer Balken ohne belastbare Fortschrittsdaten.

„Ansicht schließen“ ist nur dann richtig, wenn die Prüfung wirklich weiterläuft oder ihr Ergebnis später zuverlässig abrufbar ist. Andernfalls muss die App das tatsächliche Verhalten benennen.

### 3. Menüleiste → a – Fünferleiste

| Kriterium | Begründung |
|---|---|
| A | Die vier Bereiche sind eindeutig benannt; die Fotoaktion ist davon klar getrennt. |
| B | Ein konkretes Kontrollfoto wird nicht als neue, unabhängige Prüfung dargestellt. |
| C | Fünf Positionen, Textnavigation, zentraler Aktionsblock und reduzierter Aufgabenbereich statt drei Symbolregister. |
| D | Der violette Mittelknopf und die aktive Registerkante reichen als Wiedererkennung. |
| E | Ruhigere Blickführung als der hervorstehende Mittelsteg in b. Kein Dekodieren von Symbolen erforderlich. |
| F | Gleichmäßige Grundlinie und geringe Höhe vereinfachen Anpassungen. Die Beschriftungslängen bleiben ein reales Problem. |

**Strenges Urteil:** Ein großer Kamera-Knopf ist kein eigenständiges Produktkonzept. Variante b sieht markanter aus, nimmt aber mehr Platz ein und lässt den mittleren Knopf unnötig dominant erscheinen.

Außerdem besteht im Soll ein begriffliches Problem: **„Prüfen“ und „Foto prüfen“ sind sehr ähnlich.**

Ich halte die vorgegebene Benennung in den Entwürfen ein. Für das Produkt würde ich jedoch folgende Alternative testen:

> Übersicht · Verlauf · **Foto prüfen** · Lüften · Profil

Damit wird der Unterschied zwischen einem Ziel und einer Aktion sprachlich verständlicher.

### 4. Verlauf → a – Bildpaar

| Kriterium | Begründung |
|---|---|
| A | Die eigentliche Frage lautet nicht „Wann habe ich geprüft?“, sondern „Hat sich diese Stelle verändert?“. |
| B | Der sichtbare Unterschied wird beschrieben, aber nicht automatisch als Wachstum ausgegeben. |
| C | Ortsbezogener Bildvergleich statt Prüfungsliste. Die Abgrenzung ist inhaltlich und gestalterisch stark. |
| D | Die Bildfuge und die datierten Aufnahmen können zu einem zentralen Erkennungsmerkmal von Wandklar werden. |
| E | Zwei große Aufnahmen sind einfacher zu verstehen als eine Matrix mit vielen kleinen Feldern. |
| F | Frühere und heutige Aufnahme sind klar definierte Zustände. Für längere Verläufe braucht es zusätzlich eine Datumsauswahl. |

**Strenges Urteil:** Das ist der strategisch wichtigste Bildschirm nach dem Befund.

Der Marktführer verkauft eine einzelne Antwort. Wandklar kann zusätzlich eine nachvollziehbare Dokumentation über Zeit bieten. Das ist ein wesentlich glaubwürdigerer Grund für wiederkehrende Nutzung als ständig neue KI-Befunde.

Die Matrix in b ist interessant, aber eher eine spätere Zusatzansicht für Nutzer mit vielen Stellen. Für den ersten Produktstand würde ich sie nicht bauen.

**Keine automatischen Wachstumsaussagen allein aus der Größe des Flecks im Bild.** Abstand, Perspektive, Licht und Bildausschnitt können den Eindruck verändern.

### 5. Befund → a – Handlungsbefund

| Kriterium | Begründung |
|---|---|
| A | Dringlichkeit und nächster Schritt sind unmittelbar sichtbar. Das entspricht dem Anliegen einer besorgten Person. |
| B | Möglichkeit statt Diagnose, verbale Sicherheit, zweite Erklärung und Grenzen stehen offen im Hauptinhalt. |
| C | Die Seite ist ein Handlungsbefund, kein Foto mit Ergebnisprozent und Akkordeons. |
| D | Die farbige Randlinie kennzeichnet ausschließlich die Dringlichkeit. Das restliche Layout bleibt ruhig. |
| E | Die wichtigste Aussage lässt sich erfassen, ohne mehrere Bereiche zu öffnen oder weit nach unten zu scrollen. |
| F | Die Informationsstruktur lässt sich auf alle drei Stufen übertragen, ohne unterschiedliche Bildschirmtypen zu erfinden. |

**Strenges Urteil:** Variante b ist gestalterisch interessant, aber die Gleichrangigkeit von A und B kann eine nicht belegte Gleichwahrscheinlichkeit suggerieren. Genau diese Art von Scheingenauigkeit soll Wandklar vermeiden.

Für den Befund würde ich folgende sprachliche Logik verbindlich machen:

| Bestandteil | Geeignet | Ungeeignet |
|---|---|---|
| Befund | „Schimmel ist möglich.“ | „Schimmel erkannt.“ |
| Sicherheit | „Die Einschätzung ist unsicher.“ | „87 % sicher.“ |
| Alternative | „Auch ein Feuchtefleck kommt infrage.“ | „Andere Ursachen ausgeschlossen.“ |
| Dringlichkeit | „Bald handeln.“ | „Gefahrenstufe 2 von 3.“ |
| Veränderung | „Auf dem neuen Foto wirkt die Stelle dunkler.“ | „Befall um 18 % gewachsen.“ |
| Größe | Keine Angabe ohne geeignete Grundlage | „17 cm Schimmel.“ |

Die Dringlichkeit darf außerdem nicht einfach aus der vermeintlichen KI-Sicherheit abgeleitet werden. Eine unsichere Einschätzung kann trotzdem Anlass zur fachlichen Abklärung geben.

### 6. Profil → a – Datenblatt

| Kriterium | Begründung |
|---|---|
| A | Nutzer finden Datenhaltung, verfügbare Prüfungen, Abozugang und Sprache in sachlich getrennten Abschnitten. |
| B | Die App erläutert zuerst, was mit privaten Wohnungsfotos geschieht. Kein künstlicher Verbrauchsdruck. |
| C | Die Gruppierung nach Daten und Vertrag ist eigenständiger als eine klassische Liste mit Premium-Banner. |
| D | Das Randregister funktioniert auch ohne Foto als gestalterische Klammer. |
| E | Weniger Zahlenspalten und keine Abhängigkeit von einer präzisen tabellarischen Ausrichtung. |
| F | Die Struktur bleibt bei null, einer oder drei verfügbaren Prüfungen sowie bei aktivem Abo verwendbar. |

**Strenges Urteil:** Variante b sieht zunächst überzeugender aus. Sie ist aber auf einen sehr kurzen Abschnitt der Kundenbeziehung optimiert: die ersten drei kostenlosen Prüfungen.

Danach wird das Prüfungsbuch entweder bedeutungslos oder muss vollständig ersetzt werden. Das ist für ein dauerhaftes Profil keine gute Grundlage.

Aus Abosicht würde ich folgende Zustände vorsehen:

| Zustand | Hauptinformation | Aktion |
|---|---|---|
| Noch keine Prüfung | 3 Prüfungen frei | Preise ansehen |
| Zwei Prüfungen genutzt | 1 Prüfung frei | Preise ansehen |
| Freie Prüfungen verbraucht | Keine kostenlose Prüfung mehr verfügbar | Monats- und Jahresabo vergleichen |
| Aktives Abo | Tatsächlicher Tarif und Vertragsstatus | Abo verwalten |
| Beendetes Abo mit Restlaufzeit | Tatsächliches Ende der bezahlten Laufzeit | Abo verwalten |

**Aus dem Gedächtnis, nicht aktuell gegen Apples Dokumentation geprüft:** Bei automatisch verlängernden Abos sind insbesondere eine verständliche Darstellung von Leistung, Preis, Laufzeit und Verlängerung sowie die Wiederherstellung entsprechender Käufe wichtig. Vor Veröffentlichung würde ich die aktuellen Apple-Vorgaben unmittelbar prüfen.

Ich habe bewusst keine Preise erfunden. Der eigentliche Kaufbildschirm ist nicht Bestandteil der sieben beauftragten Bildschirme.

### 7. Lüften → b – Nächster Termin

| Kriterium | Begründung |
|---|---|
| A | Die häufigste Aktion ist mit einem großen Knopf erreichbar. Die nächste Zeit ist sofort erkennbar. |
| B | Die Uhrzeit wird als geplanter Termin dargestellt, nicht als sensorisch ermittelter Bedarf. |
| C | Ein konkret nutzbarer Tagesplan ist etwas anderes als die allgemeinen Maßnahmenkarten des Vergleichs. |
| D | Die übergroße Serifenuhrzeit auf der violetten Arbeitsfläche schafft einen eigenen Bildschirmcharakter. |
| E | Sehr große Zeitangabe und einfacher Erledigt-Knopf. Die Tageslinie in a verlangt mehr visuelle Zuordnung. |
| F | Uhrzeit, Aktion und Tagesprotokoll lassen sich separat anpassen. Unterschiedliche Tagespläne bleiben möglich. |

**Strenges Urteil:** Der Lüftungsbereich ist nur dann ein gutes Bindungsinstrument, wenn er für den Nutzer einen eigenständigen Nutzen hat.

Ein täglicher Haken beweist weder ausreichendes Lüften noch sinkende Feuchtigkeit noch eine erfolgreiche Schimmelvermeidung. Deshalb keine gesundheitsbezogenen Erfolgsanzeigen, keine künstlichen Schutzprozente und keine beschämenden Serienabbrüche.

Nach der letzten Lüftung sollte der Bildschirm beispielsweise sagen:

> **Für heute abgehakt.**  
> Du hast alle geplanten Lüftungen eingetragen.

Nicht:

> Deine Wohnung ist heute vor Schimmel geschützt.

## 3.4 Prüfung der strukturellen Eigenständigkeit

Die folgende Zuordnung ist meine gestalterische Einschätzung anhand der gelieferten Vergleichsbilder. Ich zähle keine bloßen Farb- oder Schriftwechsel als strukturellen Unterschied.

**H** = Hauptelement · **A** = Anordnung · **D** = Diagrammart · **K** = Hauptknöpfe · **G** = Gruppierung · **T** = Bildschirm-Aufteilung

| Variante | H | A | D | K | G | T | Unterschiede |
|---|:---:|:---:|:---:|:---:|:---:|:---:|---:|
| 1-a Aufnahmeblatt | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5/6 |
| 1-b Wandrand | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5/6 |
| 2-a Offene Antwort | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6/6 |
| 2-b Warteblatt | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6/6 |
| 3-a Fünferleiste | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6/6 |
| 3-b Mittelsteg | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6/6 |
| 4-a Bildpaar | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5/6 |
| 4-b Aufnahmeregister | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6/6 |
| 5-a Handlungsbefund | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5/6 |
| 5-b Zwei Erklärungen | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5/6 |
| 6-a Datenblatt | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5/6 |
| 6-b Prüfungsbuch | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5/6 |
| 7-a Tageslinie | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6/6 |
| 7-b Nächster Termin | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5/6 |

Bei den Wartebildschirmen werte ich den bewussten Verzicht auf die vorhandene Fortschrittsdarstellung als Änderung der Diagrammdarstellung. Selbst ohne diesen Punkt bleiben beide deutlich über der Mindestanforderung.

Die HTML-Entwürfe sind statische Gestaltungsvorschläge. Eine tatsächliche Pixelprüfung, Prüfung sämtlicher Übersetzungen, dynamischer Schriftgrößen und VoiceOver-Bedienung steht noch aus. Gerade beim Befund würde ich bei Platzmangel grundsätzlich scrollen lassen, statt die Schrift zu verkleinern oder die Unsicherheit auszublenden.

## 3.5 Endauswahl

| Bildschirm | Entscheidung | Prägendes Element |
|---|---|---|
| 1 Start | **1-a** | Aufnahmehilfe mit Suchwinkeln |
| 2 Prüfen/Warten | **2-a** | Ehrliche Statusmeldung |
| 3 Menüleiste | **3-a** | Textnavigation mit mittlerer Fotoaktion |
| 4 Verlauf | **4-a** | Früher-heute-Bildpaar |
| 5 Befund | **5-a** | Dringlichkeit vor Diagnose |
| 6 Profil | **6-a** | Datenhaltung vor Abowerbung |
| 7 Lüften | **7-b** | Nächster Termin und direkte Erledigt-Aktion |

**Meine Gesamtentscheidung:** Wandklar sollte wie ein verständliches Werkzeug zur Beobachtung einer Wohnung wirken, nicht wie ein KI-Scanner mit angeschlossenem Aboshop.

Die stärkste gestalterische und wirtschaftliche Kombination ist **4-a plus 5-a**: Der Befund schafft Vertrauen, der Bildvergleich liefert einen nachvollziehbaren Grund zur Wiederkehr. Der Lüftungsplan kann diesen Nutzen ergänzen. Er sollte ihn nicht künstlich ersetzen.

Das ist auch meine wichtigste Kritik an einer rein auf Prüfungen ausgerichteten Abostrategie: Wer nach einem einzigen Foto beruhigt ist, hat möglicherweise keinen weiteren Bedarf. Wiederkehrender Wert entsteht durch echte Dokumentation, Vergleich und Unterstützung über Zeit – nicht durch eine immer dramatischer inszenierte erste Antwort.
