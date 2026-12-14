# Gegenlesen: frage-design-wegbuch-entwurf-1

Stand: 2026-12-14 17:37 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-wegbuch-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-wegbuch-soll.md · geschätzte Kosten: 1.03 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil

# Streckensatz

**Inspiration:** Deutsche Streckenfahrpläne, Kilometersteine und die Typografie gedruckter Fahrtenbücher – mit der Präzision eines Messinstruments, aber ohne die Optik einer Behördenanwendung.

| Eigenschaft | Entscheidung |
|---|---|
| Hauptschrift | **IBM Plex Sans**, 400, 500, 600, 700 – sachlich, gut unterscheidbare Zeichen, belastbar bei längeren Beschriftungen |
| Überschriften | **Barlow Condensed**, 600, 700 – schmal, charakteristisch, ermöglicht große Schrift auf wenig Fläche |
| Zahlen | IBM Plex Sans mit `font-variant-numeric:tabular-nums` |
| Grundfarbe | Sehr helles, kühles Fliedergrau statt Reinweiß |
| Druckfarbe | Fast schwarzes Aubergine |
| Bedienfarbe | Sattes Violett |
| Signalfarbe | Leuchtendes Zitronengelb, ausschließlich mit dunkler Schrift |
| Geometrie | Angeschnittene Flächen, durchgehende Trennlinien, wenige kleine Ecken, keine Schatten |
| Typografische Hierarchie | 42–64 px für Schlüsselwerte, 26–36 px für Überschriften, 16–19 px für Inhalte, 14–15 px für ergänzende Angaben |

```css
:root {
  --bg: #F3F2F7;
  --card: #FFFFFF;
  --ink: #24192F;
  --sub: #594F65;
  --line: #82758F;
  --hair: #D1CADB;
  --ac: #5222A5;
  --onac: #FFFFFF;
  --ac2: #E3F64B;
  --warn: #A20E40;
  --ok: #006449;
  --tint: #EAE3FA;
  --radius: 6px;
  --rule: 2px;
  --font: 'IBM Plex Sans', sans-serif;
  --font-head: 'Barlow Condensed', sans-serif;
  --font-num: 'IBM Plex Sans', sans-serif;
}
```

Die beiden Schriftfamilien sind vor der Darstellung der HTML-Entwürfe einzubinden. Für die fertige App würde ich die Schriftdateien lokal mitliefern.

### Eigene Markenzeichen

| Markenzeichen | Gestaltung | Funktion |
|---|---|---|
| **Fristlineal** | Sieben aufeinanderfolgende Tagesfelder, mit dunkler Achse und hervorgehobenen Fälligkeiten | Zeigt nicht bloß die Anzahl offener Fahrten, sondern wann tatsächlich Arbeit anfällt. |
| **Kilometerfahne** | Leicht schräg gestellte, zitronengelbe Fläche mit dunkler Kilometerzahl | Wiedererkennbarer Anker jeder Fahrt; die Entfernung ist auf einen Blick auffindbar. |
| **Buchkante** | Durchgehende senkrechte Linie zwischen aufeinanderfolgenden Tachoständen, unterbrochen bei einer Lücke | Macht die rechnerische Anschlussfähigkeit unmittelbar sichtbar. |
| **Wischsaum** | Ausgeschriebene Richtungsangaben an den äußeren Kanten einer Fahrt | Erklärt die Bedienung ohne Einführungstour und bietet eine sichtbare Alternative zur Geste. |

**Bewusst nicht:** Gelb als allgemeine Hauptknopffarbe. Es bezeichnet im Fahrtenbuch vor allem Kilometer und wichtige Messwerte. Violett bezeichnet Bedienhandlungen. Rot bezeichnet einen konkreten Handlungsbedarf, nicht bloß eine baldige Fälligkeit.

### Aussagegrenzen und Annahmen

- **Sicher aus dem Auftrag:** Funktionsumfang, Zielgruppe, untere Navigation, gewünschte Abläufe und die beschriebenen Merkmale des Leitbilds.
- **Nicht sicher:** Die tatsächliche Gestaltung von Driversnote. Es fehlen Bildschirmbilder. Die geforderten drei Aufbauunterschiede kann ich gegen den beschriebenen Aufbau entwerfen, nicht gegenüber der unbekannten tatsächlichen Oberfläche zertifizieren. Besonders bei Mehr und Ersteinrichtung ist die Vergleichsgrundlage dünn.
- **Aus dem Gedächtnis:** Die genannten Schriftfamilien sind bei Google Fonts verfügbar. Bei iPhone-Bedienelementen gelten ungefähr 44 × 44 Punkte als sinnvolle Mindestzielfläche. Die aktuelle Apple-Dokumentation habe ich hier nicht nachgeprüft.
- **Entwurfsannahmen:** Sämtliche Fahrten, Namen, Kilometerstände, Fristenanzeigen und Rechenbeispiele sind illustrativ. Die Beispiele zeigen den Stand vom 14. Dezember 2026; die einzelnen Bildschirme bilden teilweise unterschiedliche Bearbeitungsstände ab.
- **Wichtiger Widerspruch zum Soll:** Eine Sieben-Tage-Anzeige ist eine Produktfunktion, keine bescheinigte steuerliche Rechtssicherheit. Ebenso beweist eine Prüfsummenkette allein keine Unveränderbarkeit. Bei fehlenden Pflichtangaben darf ein Wisch nur die Einordnung vorbereiten, nicht den Eintrag als vollständig bestätigen.
- **Umfang:** Die HTMLs zeigen das Zielprodukt einschließlich späterer Funktionen. Tacho-Foto, automatische Erfassung und Vergleichsrechner sind deshalb nicht automatisch Bestandteil der ersten Veröffentlichung. Die acht Sprachen sind nicht benannt; die Entwürfe berücksichtigen Textreserven, ersetzen aber keine Lokalisierungsprüfung.
- **Darstellung:** Statische Ansichten mit reserviertem Raum für die iPhone-Systembereiche. Keine simulierten Systemleisten, keine versteckten Skripte. In der Umsetzung müssen die Inhalte vertikal scrollbar und die Schriftgrößen skalierbar sein.

## 2. Bildschirmvarianten

### 1-a Fristfahrplan: Statt Erfassungsschalter und gleichwertiger Fahrtenkarten bestimmen ein siebentägiger Fristfahrplan, chronologische Buchzeilen und eine feste untere Bestätigung den Aufbau.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 18px;background:var(--ink);color:var(--onac)">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 42px/1 var(--font-head)">Eingang</b>
      <span style="font-size:16px;color:var(--ac2)">2 Fahrten offen</span>
    </div>
    <div style="display:flex;justify-content:space-between;margin:19px 0 9px;font-size:14px">
      <span>FÄLLIG IM DEZEMBER</span><span>Heute, 14.12.</span>
    </div>
    <div style="display:grid;grid-template-columns:repeat(7,1fr);text-align:center;font:600 18px/1.5 var(--font-num);border-top:var(--rule) solid var(--line)">
      <div style="background:var(--ac2);color:var(--ink);padding:5px 0">14<br><b>1</b></div>
      <div style="padding:5px 0">15<br>–</div>
      <div style="padding:5px 0;background:var(--ac);color:var(--onac)">16<br>1</div>
      <div style="padding:5px 0">17<br>–</div>
      <div style="padding:5px 0">18<br>–</div>
      <div style="padding:5px 0">19<br>–</div>
      <div style="padding:5px 0">20<br>–</div>
    </div>
  </div>
  <div style="padding:16px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:700 26px var(--font-head);color:var(--warn)">Heute fällig</b>
      <span style="font-size:15px;color:var(--sub)">M-WB 72</span>
    </div>
    <div style="padding:13px 0;border-top:var(--rule) solid var(--ink);margin-top:6px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <span style="font-size:15px;color:var(--sub)">Mo, 7.12. · 08:14–08:49</span>
        <b style="background:var(--ac2);padding:5px 10px;transform:skewX(-8deg);font:700 18px var(--font-num)">27 km</b>
      </div>
      <div style="font:700 27px/1.2 var(--font-head);margin:6px 0">Sendling → Garching</div>
      <div style="font-size:16px">Anlagenprüfung · Isarwerk GmbH</div>
      <div style="font-size:14px;color:var(--sub);margin-top:4px">Vorschlag: geschäftlich</div>
      <div style="display:flex;justify-content:space-between;color:var(--ac);font-weight:600;padding:12px 0 4px">
        <span>← Privat</span><span>Geschäftlich →</span>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;border-top:var(--rule) solid var(--hair);padding-top:11px">
      <b style="font:700 23px var(--font-head)">Noch 2 Tage</b>
      <span style="font-size:14px;color:var(--sub)">Bis 16.12.</span>
    </div>
    <div style="padding-top:9px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <span style="font-size:15px;color:var(--sub)">Mi, 9.12. · 17:36–17:54</span>
        <b style="background:var(--ac2);padding:5px 10px;transform:skewX(-8deg);font:700 18px var(--font-num)">6 km</b>
      </div>
      <div style="font:700 26px var(--font-head);margin:5px 0">Schwabing → Haidhausen</div>
      <div style="font-size:15px;color:var(--sub)">Vorschlag: privat · Zuhause</div>
      <div style="display:flex;justify-content:space-between;color:var(--ac);font-weight:600;padding:12px 0">
        <span>← Privat</span><span>Geschäftlich →</span>
      </div>
    </div>
  </div>
  <div style="position:absolute;bottom:97px;left:20px;right:20px">
    <div style="text-align:center;font-size:14px;color:var(--sub);margin-bottom:8px">2 vollständige Vorschläge · vor Abschluss prüfen</div>
    <div style="background:var(--ac);color:var(--onac);padding:15px;text-align:center;border-radius:var(--radius);font-weight:600;font-size:18px">Alle bestätigen (2)</div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:1.3fr 1fr 56px 1fr .85fr;align-items:center;text-align:center;padding:8px 7px 25px;background:var(--card);border-top:var(--rule) solid var(--ink);font:600 15px var(--font)">
    <b style="color:var(--ac)">Eingang 2</b><span>Fahrten</span><b style="font:600 34px/48px var(--font-head);background:var(--ac);color:var(--onac);border-radius:var(--radius)">＋</b><span>Bericht</span><span>Mehr</span>
  </nav>
</div>
```

### 1-b Abreißblatt: Eine einzelne dringende Fahrt erhält die Hauptfläche, weitere Fälligkeiten bilden eine schmale Terminspur, und die Sammelaktion wird bewusst der Einzelentscheidung untergeordnet.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 15px;display:flex;justify-content:space-between;align-items:baseline">
    <b style="font:700 40px var(--font-head)">Eingang</b>
    <span style="font-size:16px;color:var(--ac);font-weight:600">Alle bestätigen (2)</span>
  </div>
  <div style="display:grid;grid-template-columns:65px 1fr;margin:0 14px 0 0">
    <div style="text-align:center;padding-top:14px;font:600 16px var(--font-num)">
      <div style="background:var(--ink);color:var(--ac2);padding:12px 0;font-size:21px">14<br><span style="font-size:13px">DEZ</span></div>
      <div style="padding:17px 0;border-right:var(--rule) solid var(--hair)">15</div>
      <div style="background:var(--tint);color:var(--ac);padding:17px 0;border-right:var(--rule) solid var(--ac)">16</div>
      <div style="padding:17px 0;border-right:var(--rule) solid var(--hair)">17</div>
      <div style="padding:17px 0;border-right:var(--rule) solid var(--hair)">18</div>
      <div style="padding:17px 0;border-right:var(--rule) solid var(--hair)">19</div>
      <div style="padding:17px 0;border-right:var(--rule) solid var(--hair)">20</div>
    </div>
    <div style="background:var(--card);border-top:var(--rule) solid var(--ink);padding:19px 16px 16px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <b style="color:var(--warn);font-size:17px">Heute fällig</b>
        <span style="font-size:14px;color:var(--sub)">1 von 2</span>
      </div>
      <div style="margin-top:18px;color:var(--sub);font-size:15px">Mo, 7. Dezember · M-WB 72</div>
      <div style="margin-top:16px;font:700 37px/1.05 var(--font-head)">
        <div>Sendling</div>
        <div style="font:500 16px/2 var(--font);color:var(--sub)">08:14 Uhr ↓ 35 Minuten</div>
        <div>Garching</div>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;margin-top:14px">
        <span style="font-size:15px;color:var(--sub)">Ankunft 08:49</span>
        <b style="display:inline-block;transform:skewX(-8deg);background:var(--ac2);padding:5px 12px;font:700 23px var(--font-num)">27 km</b>
      </div>
      <div style="border-top:var(--rule) solid var(--hair);margin-top:16px;padding-top:13px">
        <div style="font-size:14px;color:var(--sub)">VORSCHLAG · GESCHÄFTLICH</div>
        <div style="font-size:18px;font-weight:600;margin-top:4px">Anlagenprüfung</div>
        <div style="font-size:16px">Isarwerk GmbH</div>
        <div style="color:var(--ac);font-size:16px;font-weight:600;margin-top:13px">Angaben bearbeiten →</div>
      </div>
      <div style="display:flex;margin-top:20px;gap:7px;text-align:center;font-weight:600">
        <div style="padding:14px 9px;flex:1;background:var(--tint);color:var(--ac);border-radius:var(--radius)">← Privat</div>
        <div style="padding:14px 9px;flex:1.5;background:var(--ac);color:var(--onac);border-radius:var(--radius)">Geschäftlich →</div>
      </div>
      <div style="text-align:center;font-size:14px;margin-top:10px;color:var(--sub)">Wischen oder antippen</div>
    </div>
  </div>
  <div style="margin:19px 20px 0 65px;padding:12px 0;border-top:var(--rule) solid var(--ink)">
    <div style="display:flex;justify-content:space-between;font-size:14px;color:var(--sub)"><span>ALS NÄCHSTES</span><span>16. Dezember</span></div>
    <div style="font:700 23px var(--font-head);margin-top:5px">Schwabing → Haidhausen</div>
    <div style="font-size:15px;color:var(--sub)">6 km · Privat vorgeschlagen</div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:1.3fr 1fr 56px 1fr .85fr;align-items:center;text-align:center;padding:8px 7px 25px;background:var(--card);border-top:var(--rule) solid var(--ink);font:600 15px var(--font)">
    <b style="color:var(--ac)">Eingang 2</b><span>Fahrten</span><b style="font:600 34px/48px var(--font-head);background:var(--ac);color:var(--onac);border-radius:var(--radius)">＋</b><span>Bericht</span><span>Mehr</span>
  </nav>
</div>
```

### 2-a Fahrtbeleg: Statt einer Auswahl mit nachgelagerten optionalen Angaben verbindet ein horizontaler Fahrtartenwechsel die Streckenkopfzeile, einen sichtbaren Pflichtangabenblock und eine feste Abschlussaktion.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="color:var(--ac);font-size:17px">‹ Eingang</b>
      <span style="color:var(--warn);font-size:15px;font-weight:600">Heute fällig</span>
    </div>
    <div style="font:700 40px var(--font-head);margin:17px 0 10px">Fahrt einordnen</div>
  </div>
  <div style="background:var(--ink);color:var(--onac);padding:15px 20px 17px">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <span style="font-size:15px">7.12.2026 · 08:14–08:49</span>
      <b style="transform:skewX(-8deg);background:var(--ac2);color:var(--ink);padding:4px 10px;font:700 19px var(--font-num)">27 km</b>
    </div>
    <div style="font:700 28px var(--font-head);margin:7px 0">Sendling → Garching</div>
    <div style="display:flex;justify-content:space-between;font-size:15px"><span>M-WB 72</span><span>42.180 → 42.207 km</span></div>
  </div>
  <div style="padding:18px 20px">
    <div style="display:grid;grid-template-columns:1.35fr .8fr 1.2fr;align-items:center;text-align:center;font:600 16px var(--font);background:var(--card);border-radius:var(--radius)">
      <div style="background:var(--ac);color:var(--onac);padding:14px 0;border-radius:var(--radius)">Geschäftlich</div>
      <div>Privat</div><div>Arbeitsweg</div>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:22px;align-items:baseline">
      <b style="font:700 24px var(--font-head)">Pflichtangaben</b>
      <span style="font-size:14px;color:var(--ok);font-weight:600">3 von 3 ausgefüllt</span>
    </div>
    <div style="border-top:var(--rule) solid var(--ink);margin-top:7px;padding:12px 0">
      <div style="color:var(--sub);font-size:14px">Reiseziel</div>
      <div style="font-size:18px;font-weight:600;margin-top:4px">Dieselstraße 6, 85748 Garching</div>
    </div>
    <div style="border-top:var(--rule) solid var(--hair);padding:12px 0">
      <div style="color:var(--sub);font-size:14px">Zweck der Fahrt</div>
      <div style="font-size:18px;font-weight:600;margin-top:4px">Anlagenprüfung</div>
    </div>
    <div style="border-top:var(--rule) solid var(--hair);padding:12px 0;border-bottom:var(--rule) solid var(--hair)">
      <div style="color:var(--sub);font-size:14px">Geschäftspartner</div>
      <div style="font-size:18px;font-weight:600;margin-top:4px">Isarwerk GmbH</div>
    </div>
    <div style="padding-top:16px;display:flex;justify-content:space-between;align-items:center">
      <span style="font-size:16px;color:var(--ac);font-weight:600">Notiz ergänzen</span>
      <span style="font-size:14px;color:var(--sub)">Optional</span>
    </div>
  </div>
  <div style="position:absolute;bottom:39px;left:20px;right:20px">
    <div style="color:var(--sub);font-size:15px;margin-bottom:13px">Angaben vom gespeicherten Ort übernommen. Bitte vor dem Eintragen prüfen.</div>
    <div style="background:var(--ac);color:var(--onac);font-weight:600;font-size:18px;text-align:center;padding:16px;border-radius:var(--radius)">Geschäftlich eintragen</div>
  </div>
</div>
```

### 2-b Satzprotokoll: Anstelle eines üblichen Detailformulars steht der spätere Buchungstext im Mittelpunkt, mit editierbaren Satzteilen, vertikaler Fahrtartenauswahl und einer konkreten Fehlstelle vor dem Abschluss.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 19px;background:var(--card)">
    <div style="display:flex;justify-content:space-between;color:var(--ac);font-size:16px;font-weight:600"><span>‹ Zurück</span><span>Fahrtdaten ändern</span></div>
    <div style="font:700 36px var(--font-head);margin-top:18px">Was war der Anlass?</div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:10px">
      <span style="font-size:16px">7. Dezember · M-WB 72</span>
      <b style="background:var(--ac2);padding:5px 10px;transform:skewX(-8deg);font:700 18px var(--font-num)">27 km</b>
    </div>
  </div>
  <div style="padding:4px 20px 0">
    <div style="display:flex;justify-content:space-between;padding:15px 0;border-bottom:var(--rule) solid var(--ac);color:var(--ac);font-size:18px;font-weight:700"><span>Geschäftlich</span><span>Ausgewählt</span></div>
    <div style="display:flex;justify-content:space-between;padding:14px 0;border-bottom:var(--rule) solid var(--hair);font-size:17px"><span>Privat</span><span style="color:var(--sub)">›</span></div>
    <div style="display:flex;justify-content:space-between;padding:14px 0;border-bottom:var(--rule) solid var(--hair);font-size:17px"><span>Arbeitsweg</span><span style="color:var(--sub)">›</span></div>
    <div style="font:700 24px var(--font-head);margin:21px 0 7px">Eintrag im Fahrtenbuch</div>
  </div>
  <div style="margin-left:20px;background:var(--card);border-left:5px solid var(--ac);padding:15px 18px 17px">
    <div style="font-size:15px;color:var(--sub);margin-bottom:7px">08:14 Uhr · München-Sendling</div>
    <div style="font-size:20px;line-height:1.55">
      Fahrt nach<br>
      <b style="color:var(--ac);border-bottom:var(--rule) solid var(--ac)">Dieselstraße 6, Garching</b><br>
      zur <b style="color:var(--ac);border-bottom:var(--rule) solid var(--ac)">Anlagenprüfung</b><br>
      bei
    </div>
    <div style="margin-top:8px;border-bottom:var(--rule) solid var(--warn);color:var(--warn);font-size:18px;padding:7px 0;font-weight:600">Geschäftspartner ergänzen</div>
    <div style="font:500 15px var(--font-num);margin-top:13px;color:var(--sub)">08:49 Uhr · 42.207 km</div>
  </div>
  <div style="margin:16px 20px;color:var(--ac);font-size:16px;font-weight:600">Vorschlag übernehmen: Isarwerk GmbH</div>
  <div style="position:absolute;bottom:39px;left:20px;right:20px">
    <div style="font-size:15px;color:var(--warn);font-weight:600;margin-bottom:10px">Eine Pflichtangabe fehlt noch.</div>
    <div style="background:var(--ac);color:var(--onac);padding:16px;text-align:center;font-size:18px;font-weight:600;border-radius:var(--radius)">Geschäftspartner eintragen</div>
    <div style="text-align:center;color:var(--ac);margin-top:15px;font-size:16px;font-weight:600">Später im Eingang bearbeiten</div>
  </div>
</div>
```

### 3-a Fahrpult: Statt unmittelbar die manuelle Fahrterfassung zu öffnen bietet Plus einen fahrzeugbezogenen Messstand, zwei beschriftete Erfassungszeilen und eine separate, daumennah platzierte Startfläche.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--onac);padding:53px 20px 25px">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:700 40px var(--font-head)">Erfassen</b>
      <span style="font-size:17px">Schließen</span>
    </div>
    <div style="margin-top:24px;display:flex;justify-content:space-between;font-size:17px">
      <b>Golf Variant</b><span>M-WB 72 ▾</span>
    </div>
    <div style="margin-top:23px;font-size:14px">LETZTER BESTÄTIGTER TACHOSTAND</div>
    <div style="display:flex;align-items:baseline;gap:9px;margin-top:2px">
      <b style="font:700 57px/1.2 var(--font-num);font-variant-numeric:tabular-nums;color:var(--ac2)">42.238</b>
      <span style="font-size:23px">km</span>
    </div>
    <div style="display:flex;justify-content:space-between;color:var(--onac);font-size:15px;margin-top:7px">
      <span>11. Dezember · 18:22</span><span>Von Hand</span>
    </div>
  </div>
  <div style="margin:22px 20px">
    <div style="font:700 25px var(--font-head);padding-bottom:8px;border-bottom:var(--rule) solid var(--ink)">Nachtragen</div>
    <div style="display:grid;grid-template-columns:1fr 24px;align-items:center;padding:17px 0;border-bottom:var(--rule) solid var(--hair)">
      <div><b style="font-size:20px">Fahrt von Hand</b><div style="color:var(--sub);font-size:15px;margin-top:4px">Start, Ziel und Zeitpunkt wählen</div></div>
      <b style="font-size:24px;color:var(--ac)">→</b>
    </div>
    <div style="display:grid;grid-template-columns:1fr 24px;align-items:center;padding:17px 0;border-bottom:var(--rule) solid var(--hair)">
      <div><b style="font-size:20px">Kilometerstand</b><div style="color:var(--sub);font-size:15px;margin-top:4px">Zahl eingeben oder Tacho fotografieren</div></div>
      <b style="font-size:24px;color:var(--ac)">→</b>
    </div>
  </div>
  <div style="position:absolute;left:20px;right:20px;bottom:106px">
    <div style="font:700 25px var(--font-head)">Jetzt unterwegs?</div>
    <div style="margin:6px 0 17px;font-size:16px;color:var(--sub);line-height:1.4">Vor der Abfahrt starten. Die Fahrt landet nach dem Beenden im Eingang.</div>
    <div style="display:flex;justify-content:space-between;align-items:center;background:var(--ac);color:var(--onac);padding:18px;border-radius:var(--radius)">
      <b style="font:700 26px var(--font-head)">Fahrt starten</b>
      <span style="font-size:17px">M-WB 72 →</span>
    </div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:1.3fr 1fr 56px 1fr .85fr;align-items:center;text-align:center;padding:8px 7px 25px;background:var(--card);border-top:var(--rule) solid var(--ink);font:600 15px var(--font)">
    <span>Eingang 2</span><span>Fahrten</span><b style="font:600 30px/48px var(--font-head);background:var(--ink);color:var(--onac);border-radius:var(--radius)">×</b><span>Bericht</span><span>Mehr</span>
  </nav>
</div>
```

### 3-b Laufzettel: Eine laufende Fahrt wird als Zeit- und Streckenprotokoll mit großer Beenden-Aktion dargestellt, während manuelle Erfassung und Tachostand in einer nachgeordneten Werkzeugleiste verbleiben.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 15px;display:flex;justify-content:space-between;align-items:center">
    <b style="font:700 36px var(--font-head)">Fahrt läuft</b>
    <span style="font-size:16px;color:var(--ac);font-weight:600">Schließen</span>
  </div>
  <div style="padding:18px 20px 20px;background:var(--tint);border-top:var(--rule) solid var(--ink)">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font-size:18px">Golf Variant</b>
      <span style="font-size:16px">M-WB 72</span>
    </div>
    <div style="margin-top:22px;font:700 62px/1 var(--font-num);font-variant-numeric:tabular-nums">00:23:16</div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:12px">
      <span style="font-size:15px;color:var(--sub)">Bisherige Fahrzeit</span>
      <b style="font:700 24px var(--font-num);background:var(--ac2);padding:4px 11px;transform:skewX(-8deg)">18,6 km</b>
    </div>
  </div>
  <div style="margin:25px 20px;display:grid;grid-template-columns:67px 1fr">
    <div style="font:600 16px var(--font-num);padding-top:3px">08:14</div>
    <div style="border-left:4px solid var(--ac);padding:0 0 24px 15px">
      <div style="font-size:15px;color:var(--sub)">Gestartet in</div>
      <b style="font-size:19px">München-Sendling</b>
      <div style="font-size:15px;color:var(--sub);margin-top:4px">Tacho zu Beginn: 42.238 km</div>
    </div>
    <div style="font:600 16px var(--font-num);padding-top:2px;color:var(--ac)">Jetzt</div>
    <div style="border-left:4px solid var(--line);padding:0 0 3px 15px">
      <b style="font-size:19px">Unterwegs</b>
      <div style="font-size:15px;color:var(--sub);margin-top:4px">Strecke wird aufgezeichnet.</div>
    </div>
  </div>
  <div style="margin:20px">
    <div style="background:var(--ink);color:var(--onac);padding:17px;text-align:center;font:700 26px var(--font-head);border-radius:var(--radius)">Fahrt beenden</div>
    <div style="font-size:15px;color:var(--sub);margin-top:9px">Erst nach dem Anhalten bedienen. Die Einordnung erfolgt anschließend.</div>
  </div>
  <div style="position:absolute;bottom:104px;left:20px;right:20px;border-top:var(--rule) solid var(--ink)">
    <div style="display:flex;justify-content:space-between;padding:15px 0;border-bottom:var(--rule) solid var(--hair);font-size:17px;font-weight:600"><span>Fahrt von Hand</span><span style="color:var(--ac)">Nachtragen →</span></div>
    <div style="display:flex;justify-content:space-between;padding:15px 0;font-size:17px;font-weight:600"><span>Kilometerstand</span><span style="color:var(--ac)">Erfassen →</span></div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:1.3fr 1fr 56px 1fr .85fr;align-items:center;text-align:center;padding:8px 7px 25px;background:var(--card);border-top:var(--rule) solid var(--ink);font:600 15px var(--font)">
    <span>Eingang 2</span><span>Fahrten</span><b style="font:600 30px/48px var(--font-head);background:var(--ink);color:var(--onac);border-radius:var(--radius)">×</b><span>Bericht</span><span>Mehr</span>
  </nav>
</div>
```

### 4-a Kilometerbuch: Statt einer allgemeinen Fahrtenliste mit Unterreiter führt eine fortlaufende Tachospalte durch den Monat, unterbricht sich an Lücken und ordnet Korrekturen unmittelbar ihrer Fahrt zu.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:50px 20px 14px">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 40px var(--font-head)">Fahrten</b>
      <b style="font-size:16px;color:var(--ac)">M-WB 72 ▾</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:13px">
      <span style="font-size:24px;color:var(--ac)">‹</span>
      <b style="font:700 26px var(--font-head)">Dezember 2026</b>
      <span style="font-size:24px;color:var(--ac)">›</span>
    </div>
  </div>
  <div style="background:var(--ink);color:var(--onac);display:flex;justify-content:space-between;align-items:center;padding:13px 20px">
    <span style="font-size:16px">3 Fahrten · 45 km</span>
    <b style="color:var(--ac2);font-size:16px">13 km ungeklärt</b>
  </div>
  <div style="margin:16px 17px 0">
    <div style="display:grid;grid-template-columns:92px 1fr;font-size:14px;color:var(--sub);padding-bottom:8px;border-bottom:var(--rule) solid var(--ink)">
      <span>TACHO · KM</span><span>FAHRT / VERLAUF</span>
    </div>
    <div style="display:grid;grid-template-columns:92px 1fr;padding-top:12px">
      <div style="font:600 17px var(--font-num);font-variant-numeric:tabular-nums">42.180</div>
      <div style="border-left:4px solid var(--ac);padding:0 0 13px 12px">
        <div style="font-size:14px;color:var(--sub)">7.12. · 08:14–08:49</div>
        <b style="font:700 23px var(--font-head)">Sendling → Garching</b>
        <div style="font-size:16px;margin-top:3px">Anlagenprüfung</div>
        <div style="display:flex;justify-content:space-between;margin-top:7px;font-size:15px">
          <span>Geschäftlich</span><b>27 km</b>
        </div>
      </div>
      <b style="font:600 17px var(--font-num)">42.207</b>
      <div style="border-left:4px dashed var(--warn);background:var(--card);padding:9px 9px 11px 12px">
        <b style="color:var(--warn);font-size:17px">13 km fehlen</b>
        <div style="font-size:14px;color:var(--sub);margin-top:3px">Zwischen 7. und 9.12.</div>
        <div style="font-weight:600;font-size:16px;color:var(--ac);margin-top:6px">Lücke klären →</div>
      </div>
      <b style="font:600 17px var(--font-num);padding-top:10px">42.220</b>
      <div style="border-left:4px solid var(--ac);padding:10px 0 12px 12px">
        <div style="font-size:14px;color:var(--sub)">9.12. · 17:36–17:54</div>
        <b style="font:700 22px var(--font-head)">Schwabing → Haidhausen</b>
        <div style="display:flex;justify-content:space-between;font-size:15px;margin-top:5px"><span>Privat</span><b>6 km</b></div>
      </div>
      <b style="font:600 17px var(--font-num)">42.226</b>
      <div style="border-left:4px solid var(--ac);padding:0 0 10px 12px">
        <div style="font-size:14px;color:var(--sub)">11.12. · 17:50–18:22</div>
        <b style="font:700 23px var(--font-head)">Haidhausen → Pasing</b>
        <div style="display:flex;justify-content:space-between;font-size:15px;margin-top:5px"><span>Geschäftlich · Aufmaß</span><b>12 km</b></div>
        <div style="background:var(--tint);padding:8px;margin-top:8px;font-size:14px">
          <b>Geändert am 14.12. · +3 Tage</b><br>
          Zweck: Akquise → Aufmaß<br>
          <b style="color:var(--ac)">Verlauf ansehen →</b>
        </div>
      </div>
      <b style="font:600 17px var(--font-num)">42.238</b>
      <div style="border-top:var(--rule) solid var(--ink);padding:6px 0 0 14px;font-size:14px;color:var(--sub)">Letzter bestätigter Stand</div>
    </div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:1.3fr 1fr 56px 1fr .85fr;align-items:center;text-align:center;padding:8px 7px 25px;background:var(--card);border-top:var(--rule) solid var(--ink);font:600 15px var(--font)">
    <span>Eingang 2</span><b style="color:var(--ac)">Fahrten</b><b style="font:600 34px/48px var(--font-head);background:var(--ac);color:var(--onac);border-radius:var(--radius)">＋</b><span>Bericht</span><span>Mehr</span>
  </nav>
</div>
```

### 4-b Monatsabgleich: Ein maßstäblicher Kilometerstreifen und ein vorangestellter Abgleich ersetzen die reine Fahrtenübersicht, darunter stehen die Fahrten als kompaktes Journal mit integriertem Änderungsnachweis.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:51px 20px 20px;background:var(--ink);color:var(--onac)">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:700 38px var(--font-head)">Dezember 2026 ▾</b>
      <span style="font-size:16px">M-WB 72 ▾</span>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:23px;font:600 17px var(--font-num)">
      <span>42.180 km</span><span>42.238 km</span>
    </div>
    <div style="display:flex;height:24px;margin-top:8px;gap:2px">
      <div style="flex:27;background:var(--onac)"></div>
      <div style="flex:13;background:var(--ac2)"></div>
      <div style="flex:6;background:var(--onac)"></div>
      <div style="flex:12;background:var(--onac)"></div>
    </div>
    <div style="display:flex;justify-content:space-between;font-size:15px;margin-top:9px">
      <span>45 km eingetragen</span><b style="color:var(--ac2)">13 km Lücke</b>
    </div>
  </div>
  <div style="padding:15px 20px;background:var(--card);border-bottom:var(--rule) solid var(--hair)">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:18px;color:var(--warn)">Anschluss fehlt</b>
      <b style="color:var(--ac);font-size:16px">Prüfen →</b>
    </div>
    <div style="font-size:15px;margin-top:5px">42.207 bis 42.220 km · 7.–9. Dezember</div>
  </div>
  <div style="padding:18px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 29px var(--font-head)">Fahrtenjournal</b>
      <span style="font-size:15px;color:var(--ac);font-weight:600">Änderungen (1)</span>
    </div>
    <div style="border-top:var(--rule) solid var(--ink);margin-top:10px;padding:13px 0">
      <div style="display:flex;justify-content:space-between;font-size:15px;color:var(--sub)"><span>07.12. · Geschäftlich</span><b>27 km</b></div>
      <div style="font:700 24px var(--font-head);margin:4px 0">Sendling → Garching</div>
      <div style="display:flex;justify-content:space-between;font-size:15px"><span>42.180 → 42.207</span><span>Anlagenprüfung</span></div>
    </div>
    <div style="border-top:var(--rule) solid var(--hair);padding:13px 0">
      <div style="display:flex;justify-content:space-between;font-size:15px;color:var(--sub)"><span>09.12. · Privat</span><b>6 km</b></div>
      <div style="font:700 24px var(--font-head);margin:4px 0">Schwabing → Haidhausen</div>
      <div style="font-size:15px">42.220 → 42.226</div>
    </div>
    <div style="border-top:var(--rule) solid var(--hair);padding:13px 0">
      <div style="display:flex;justify-content:space-between;font-size:15px;color:var(--sub)"><span>11.12. · Geschäftlich</span><b>12 km</b></div>
      <div style="font:700 24px var(--font-head);margin:4px 0">Haidhausen → Pasing</div>
      <div style="display:flex;justify-content:space-between;font-size:15px"><span>42.226 → 42.238</span><span>Aufmaß</span></div>
      <div style="border-left:4px solid var(--ac);padding:7px 11px;margin-top:10px;background:var(--tint);font-size:14px;line-height:1.4">
        <b>14.12. · Zweck korrigiert (+3 Tage)</b><br>
        Vorher: Akquise · Jetzt: Aufmaß
      </div>
    </div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:1.3fr 1fr 56px 1fr .85fr;align-items:center;text-align:center;padding:8px 7px 25px;background:var(--card);border-top:var(--rule) solid var(--ink);font:600 15px var(--font)">
    <span>Eingang 2</span><b style="color:var(--ac)">Fahrten</b><b style="font:600 34px/48px var(--font-head);background:var(--ac);color:var(--onac);border-radius:var(--radius)">＋</b><span>Bericht</span><span>Mehr</span>
  </nav>
</div>
```

### 5-a Druckfahne: Statt eines Berichtserstellungsdialogs mit anschließendem Speichern stehen eine unmittelbar aktualisierte Dokumentvorschau, direkte Formataktionen und ein separater Jahresstreifen auf derselben Seite.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:50px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 40px var(--font-head)">Bericht</b>
      <span style="font-size:16px;color:var(--ac);font-weight:600">M-WB 72 ▾</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin:13px 0 15px;border-bottom:var(--rule) solid var(--ink);padding-bottom:10px">
      <b style="font:700 26px var(--font-head)">November 2025</b>
      <span style="font-size:16px;color:var(--ac);font-weight:600">Zeitraum ändern</span>
    </div>
  </div>
  <div style="margin:0 20px;background:var(--card);padding:15px 16px;border-top:5px solid var(--ink)">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 24px var(--font-head)">Fahrtenbuch</b>
      <span style="font-size:14px;color:var(--sub)">Seite 1 von 3</span>
    </div>
    <div style="font-size:14px;color:var(--sub);margin-top:3px">01.–30.11.2025 · Golf Variant · M-WB 72</div>
    <div style="display:grid;grid-template-columns:57px 1fr 55px;font-size:14px;margin-top:13px;border-bottom:var(--rule) solid var(--ink);padding-bottom:5px;font-weight:600"><span>Datum</span><span>Strecke</span><span style="text-align:right">km</span></div>
    <div style="display:grid;grid-template-columns:57px 1fr 55px;font-size:14px;padding:8px 0;border-bottom:var(--rule) solid var(--hair)"><span>03.11.</span><span>München – Freising</span><span style="text-align:right">38</span></div>
    <div style="display:grid;grid-template-columns:57px 1fr 55px;font-size:14px;padding:8px 0;border-bottom:var(--rule) solid var(--hair)"><span>04.11.</span><span>Freising – München</span><span style="text-align:right">38</span></div>
    <div style="display:flex;justify-content:space-between;margin-top:10px;font-size:15px;font-weight:600"><span>12 Fahrten · 412 km</span><span style="color:var(--ac)">Vorschau →</span></div>
    <div style="margin-top:9px;font-size:14px;color:var(--ok)">Keine Kilometerlücke · Protokoll enthalten</div>
  </div>
  <div style="display:grid;grid-template-columns:1.4fr 1fr;gap:10px;margin:15px 20px">
    <div style="background:var(--ac);color:var(--onac);font-size:17px;font-weight:600;text-align:center;padding:15px 0;border-radius:var(--radius)">PDF teilen</div>
    <div style="background:var(--tint);color:var(--ac);font-size:17px;font-weight:600;text-align:center;padding:15px 0;border-radius:var(--radius)">CSV teilen</div>
  </div>
  <div style="margin:18px 20px 0;border-top:var(--rule) solid var(--ink);padding-top:12px">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 26px var(--font-head)">Jahr 2025</b>
      <b style="font:600 17px var(--font-num)">18.000 km</b>
    </div>
    <div style="display:flex;height:17px;margin:10px 0 8px">
      <div style="width:80%;background:var(--ac)"></div>
      <div style="width:20%;background:var(--ac2)"></div>
    </div>
    <div style="display:flex;justify-content:space-between;font-size:15px">
      <span><b>80 %</b> geschäftlich</span><span><b>20 %</b> privat</span>
    </div>
    <div style="display:flex;justify-content:space-between;font:500 15px var(--font-num);color:var(--sub);margin-top:3px"><span>14.400 km</span><span>3.600 km</span></div>
    <div style="display:flex;justify-content:space-between;align-items:center;background:var(--tint);margin-top:15px;padding:12px">
      <div><b style="font-size:16px">Vergleich mit der 1-%-Regel</b><div style="font-size:14px;color:var(--sub);margin-top:4px">DE · Vereinfachte Modellrechnung</div></div>
      <b style="font-size:23px;color:var(--ac)">→</b>
    </div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:1.3fr 1fr 56px 1fr .85fr;align-items:center;text-align:center;padding:8px 7px 25px;background:var(--card);border-top:var(--rule) solid var(--ink);font:600 15px var(--font)">
    <span>Eingang 2</span><span>Fahrten</span><b style="font:600 34px/48px var(--font-head);background:var(--ac);color:var(--onac);border-radius:var(--radius)">＋</b><b style="color:var(--ac)">Bericht</b><span>Mehr</span>
  </nav>
</div>
```

### 5-b Jahreskonto: Eine geteilte Ansicht kombiniert einen kompakten Monatsabschluss mit einem unmittelbar sichtbaren Jahresvergleich zweier Rechenwege statt einer mehrstufigen Exportstrecke.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:51px 20px 19px;background:var(--ink);color:var(--onac)">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 38px var(--font-head)">Bericht</b>
      <span style="font-size:16px">M-WB 72 ▾</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:20px">
      <b style="font:700 27px var(--font-head)">November 2025 ▾</b>
      <span style="font-size:15px;color:var(--ac2)">12 Fahrten</span>
    </div>
    <div style="font:700 43px var(--font-num);margin-top:5px">412 km</div>
    <div style="font-size:15px;margin-top:4px">320 km geschäftlich · 92 km privat</div>
  </div>
  <div style="padding:14px 20px 16px;background:var(--card)">
    <div style="display:flex;justify-content:space-between;font-size:16px;font-weight:600">
      <span>Vorschau · 3 Seiten</span><span style="color:var(--ac)">Öffnen →</span>
    </div>
    <div style="display:flex;justify-content:space-between;margin:10px 0 13px;padding:8px 0;font-size:14px;border-top:var(--rule) solid var(--hair);border-bottom:var(--rule) solid var(--hair)">
      <span>03.11. · München – Freising</span><b>38 km</b>
    </div>
    <div style="display:flex;gap:9px;font-size:17px;font-weight:600;text-align:center">
      <div style="flex:1;background:var(--ac);color:var(--onac);padding:13px 0;border-radius:var(--radius)">PDF teilen</div>
      <div style="flex:1;color:var(--ac);border:var(--rule) solid var(--ac);padding:11px 0;border-radius:var(--radius)">CSV teilen</div>
    </div>
  </div>
  <div style="padding:17px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 28px var(--font-head)">Jahresvergleich 2025</b>
      <span style="font-size:15px;color:var(--ac)">DE ▾</span>
    </div>
    <div style="font-size:15px;margin-top:5px">14.400 km geschäftlich · 3.600 km privat</div>
    <div style="margin-top:13px;padding-top:10px;border-top:var(--rule) solid var(--ink);font-size:14px;color:var(--sub)">GESCHÄTZTER PRIVATNUTZUNGSWERT</div>
    <div style="display:flex;justify-content:space-between;margin-top:12px;font-size:16px"><b>Fahrtenbuch</b><b>1.440 €</b></div>
    <div style="height:14px;background:var(--ac);width:33.333%;margin:6px 0 11px"></div>
    <div style="display:flex;justify-content:space-between;font-size:16px"><b>1-%-Regel</b><b>4.320 €</b></div>
    <div style="height:14px;background:var(--ink);margin:6px 0 10px"></div>
    <div style="font-size:14px;color:var(--sub);line-height:1.4">7.200 € Jahreskosten · 36.000 € Listenpreis.<br>Ohne Arbeitsweg oder Sonderfälle. Keine Steuerersparnisberechnung.</div>
    <div style="margin-top:10px;font-size:16px;font-weight:600;color:var(--ac)">Annahmen und Rechenweg ändern →</div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:1.3fr 1fr 56px 1fr .85fr;align-items:center;text-align:center;padding:8px 7px 25px;background:var(--card);border-top:var(--rule) solid var(--ink);font:600 15px var(--font)">
    <span>Eingang 2</span><span>Fahrten</span><b style="font:600 34px/48px var(--font-head);background:var(--ac);color:var(--onac);border-radius:var(--radius)">＋</b><b style="color:var(--ac)">Bericht</b><span>Mehr</span>
  </nav>
</div>
```

### 6-a Registerbuch: Drei typografisch getrennte Arbeitsbereiche mit sichtbaren Einstellungswerten, einem lokalen Datenhinweis und einer eigenen Tarifzeile ersetzen die kontozentrierte Einstellungsstruktur.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:50px 20px 14px;display:flex;justify-content:space-between;align-items:baseline">
    <b style="font:700 40px var(--font-head)">Mehr</b>
    <span style="font-size:15px;color:var(--sub)">Ohne Konto</span>
  </div>
  <div style="padding:12px 20px;background:var(--ink);color:var(--onac)">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:700 23px var(--font-head)">Auf diesem iPhone</b>
      <span style="color:var(--ac2);font-size:15px">Lokal gespeichert</span>
    </div>
    <div style="font-size:14px;margin-top:4px">Sicherung selbst erstellen und aufbewahren.</div>
  </div>
  <div style="margin:14px 20px 0;font-size:17px">
    <div style="font:700 23px var(--font-head);border-bottom:var(--rule) solid var(--ink);padding-bottom:5px">Fahrten vorbereiten</div>
    <div style="display:flex;justify-content:space-between;padding:11px 0;border-bottom:var(--rule) solid var(--hair)"><span>Fahrzeuge</span><span style="color:var(--sub)">M-WB 72 ›</span></div>
    <div style="display:flex;justify-content:space-between;padding:11px 0;border-bottom:var(--rule) solid var(--hair)"><span>Gespeicherte Orte</span><span style="color:var(--sub)">6 Orte ›</span></div>
    <div style="display:flex;justify-content:space-between;padding:11px 0"><span>Arbeitszeiten</span><span style="color:var(--sub)">Mo–Fr ›</span></div>
    <div style="font:700 23px var(--font-head);border-bottom:var(--rule) solid var(--ink);padding:8px 0 5px">Erfassung und Fristen</div>
    <div style="display:flex;justify-content:space-between;padding:11px 0;border-bottom:var(--rule) solid var(--hair)"><span>Auto-Erfassung</span><b style="color:var(--ac)">Aus ›</b></div>
    <div style="display:flex;justify-content:space-between;padding:11px 0"><span>Erinnerungen</span><span style="color:var(--sub)">18:00 Uhr ›</span></div>
    <div style="font:700 23px var(--font-head);border-bottom:var(--rule) solid var(--ink);padding:8px 0 5px">App und Daten</div>
    <div style="display:flex;justify-content:space-between;padding:11px 0;border-bottom:var(--rule) solid var(--hair)"><span>Sprache</span><span style="color:var(--sub)">Deutsch ›</span></div>
    <div style="display:flex;justify-content:space-between;padding:11px 0;border-bottom:var(--rule) solid var(--hair)"><span>Sicherung</span><b style="color:var(--ac)">Erstellen ›</b></div>
    <div style="display:flex;justify-content:space-between;padding:11px 0"><span>Datenschutz</span><span style="color:var(--ac)">Öffnen ›</span></div>
  </div>
  <div style="position:absolute;bottom:99px;left:20px;right:20px;background:var(--tint);padding:13px 12px">
    <div style="display:flex;justify-content:space-between;font-size:17px;font-weight:600">
      <span>Gratis-Tarif</span><span style="color:var(--ac)">Abo ansehen →</span>
    </div>
    <div style="font-size:14px;margin-top:4px">Berichte für bis zu 15 Fahrten pro Monat</div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:1.3fr 1fr 56px 1fr .85fr;align-items:center;text-align:center;padding:8px 7px 25px;background:var(--card);border-top:var(--rule) solid var(--ink);font:600 15px var(--font)">
    <span>Eingang 2</span><span>Fahrten</span><b style="font:600 34px/48px var(--font-head);background:var(--ac);color:var(--onac);border-radius:var(--radius)">＋</b><span>Bericht</span><b style="color:var(--ac)">Mehr</b>
  </nav>
</div>
```

### 6-b Betriebsblatt: Ein kompakter Fahrzeugkopf, eine zusammengefasste Erfassungskonfiguration und ein nummeriertes Datenregister gliedern die Einstellungen nach Arbeitsabläufen statt nach einzelnen Kontomenüs.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:51px 20px 14px">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 39px var(--font-head)">Mehr</b>
      <span style="font-size:15px;color:var(--sub)">Deutsch ▾</span>
    </div>
  </div>
  <div style="background:var(--ink);color:var(--onac);padding:18px 20px">
    <div style="display:flex;justify-content:space-between;font-size:15px">
      <span>AKTIVES FAHRZEUG</span><span style="color:var(--ac2)">Fahrzeuge →</span>
    </div>
    <div style="font:700 40px var(--font-head);margin-top:5px">M-WB 72</div>
    <div style="display:flex;justify-content:space-between;font-size:16px;margin-top:7px">
      <span>Golf Variant</span><span>42.238 km</span>
    </div>
  </div>
  <div style="padding:18px 20px;background:var(--card)">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 25px var(--font-head)">Erfassung</b>
      <b style="font-size:16px;color:var(--ac)">Auto-Erfassung: aus</b>
    </div>
    <div style="font-size:15px;color:var(--sub);margin:6px 0 12px">Fahrten derzeit von Hand starten oder nachtragen.</div>
    <div style="display:flex;justify-content:space-between;border-top:var(--rule) solid var(--hair);padding:12px 0;font-size:17px"><span>Arbeitszeiten</span><span>Mo–Fr, 8–17 Uhr ›</span></div>
    <div style="display:flex;justify-content:space-between;border-top:var(--rule) solid var(--hair);padding:12px 0;font-size:17px"><span>Orte</span><span>6 gespeichert ›</span></div>
    <div style="display:flex;justify-content:space-between;border-top:var(--rule) solid var(--hair);padding:12px 0 0;font-size:17px"><span>Erinnerungen</span><span>Täglich 18:00 ›</span></div>
  </div>
  <div style="padding:18px 20px 0">
    <div style="font:700 25px var(--font-head);padding-bottom:6px;border-bottom:var(--rule) solid var(--ink)">Daten und Tarif</div>
    <div style="display:grid;grid-template-columns:39px 1fr 22px;align-items:center;padding:11px 0;border-bottom:var(--rule) solid var(--hair)">
      <b style="font:600 17px var(--font-num);color:var(--sub)">01</b>
      <div><b style="font-size:17px">Sicherung</b><div style="font-size:14px;color:var(--sub)">Noch keine Datei erstellt</div></div>
      <span style="color:var(--ac)">→</span>
    </div>
    <div style="display:grid;grid-template-columns:39px 1fr 22px;align-items:center;padding:11px 0;border-bottom:var(--rule) solid var(--hair)">
      <b style="font:600 17px var(--font-num);color:var(--sub)">02</b>
      <div><b style="font-size:17px">Datenschutz</b><div style="font-size:14px;color:var(--sub)">Lokale Daten, kein Nutzerkonto</div></div>
      <span style="color:var(--ac)">→</span>
    </div>
    <div style="display:grid;grid-template-columns:39px 1fr 22px;align-items:center;padding:11px 0">
      <b style="font:600 17px var(--font-num);color:var(--sub)">03</b>
      <div><b style="font-size:17px">Abo und Gratis-Tarif</b><div style="font-size:14px;color:var(--sub)">15 Fahrten je Monatsbericht gratis</div></div>
      <span style="color:var(--ac)">→</span>
    </div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:1.3fr 1fr 56px 1fr .85fr;align-items:center;text-align:center;padding:8px 7px 25px;background:var(--card);border-top:var(--rule) solid var(--ink);font:600 15px var(--font)">
    <span>Eingang 2</span><span>Fahrten</span><b style="font:600 34px/48px var(--font-head);background:var(--ac);color:var(--onac);border-radius:var(--radius)">＋</b><span>Bericht</span><b style="color:var(--ac)">Mehr</b>
  </nav>
</div>
```

### 7-a Erste Buchzeile: Anstelle einer Konto- und Berechtigungsabfolge beginnt die Einrichtung mit einem einzigen Fahrzeugformular, einer sichtbaren Anfangsbuchung und dem direkten Übergang ins Fahrtenbuch.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 23px var(--font-head)">WEGBUCH</b>
      <span style="font-size:16px;color:var(--ac);font-weight:600">Deutsch ▾</span>
    </div>
    <div style="font:700 44px/1.05 var(--font-head);margin-top:29px">Das erste Fahrzeug</div>
    <div style="font-size:17px;line-height:1.45;color:var(--sub);margin-top:12px">Zwei Angaben für den Anfang. Kein Konto und keine Standortfreigabe nötig.</div>
    <div style="margin-top:25px">
      <label style="display:block;font-size:16px;font-weight:600;margin-bottom:8px">Kennzeichen</label>
      <div style="display:flex;background:var(--card);border:var(--rule) solid var(--line);border-radius:var(--radius);align-items:center">
        <span style="font-size:18px;padding:15px 13px;border-right:var(--rule) solid var(--hair);color:var(--ac);font-weight:600">DE ▾</span>
        <input readonly value="M-WB 72" style="min-width:0;width:210px;border:0;background:var(--card);color:var(--ink);font:700 28px var(--font-num);padding:10px 15px">
      </div>
    </div>
    <div style="margin-top:23px">
      <label style="display:block;font-size:16px;font-weight:600;margin-bottom:8px">Aktueller Kilometerstand</label>
      <div style="display:flex;align-items:center;justify-content:space-between;background:var(--card);border:var(--rule) solid var(--ac);border-radius:var(--radius);padding:4px 14px">
        <input readonly value="42.180" style="min-width:0;width:225px;border:0;background:var(--card);color:var(--ink);font:700 35px var(--font-num);padding:7px 0;font-variant-numeric:tabular-nums">
        <span style="font-size:19px;color:var(--sub)">km</span>
      </div>
      <div style="font-size:15px;color:var(--sub);margin-top:7px">Gesamtkilometer vom Tacho, nicht den Tageszähler.</div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:17px 0;margin-top:9px;border-bottom:var(--rule) solid var(--hair)">
      <span style="font-size:16px">Stand abgelesen am</span><b style="color:var(--ac);font-size:16px">07.12.2026 ▾</b>
    </div>
  </div>
  <div style="margin:20px 22px 0;background:var(--ink);color:var(--onac);padding:14px 16px">
    <div style="font-size:14px">ERSTE ZEILE IM FAHRTENBUCH</div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:8px">
      <b style="font-size:18px">M-WB 72</b>
      <b style="font:700 25px var(--font-num);color:var(--ac2)">42.180 km</b>
    </div>
  </div>
  <div style="position:absolute;bottom:39px;left:22px;right:22px">
    <div style="font-size:15px;color:var(--sub);margin-bottom:12px">Deine Einträge werden auf diesem iPhone gespeichert.</div>
    <div style="padding:17px;background:var(--ac);color:var(--onac);text-align:center;font-size:18px;font-weight:600;border-radius:var(--radius)">Fahrtenbuch anlegen</div>
    <div style="font-size:14px;text-align:center;margin-top:13px;color:var(--ac)">Datenschutz und Bedingungen</div>
  </div>
</div>
```

### 7-b Nullpunkt: Der Tachostand bildet als großer Ausgangswert den Einstieg, während Kennzeichen und Ablesedatum darunter angeordnet und Berechtigungen ausdrücklich auf später verschoben werden.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 21px 23px;background:var(--ink);color:var(--onac)">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:700 23px var(--font-head)">WEGBUCH</b>
      <span style="font-size:16px">Deutsch ▾</span>
    </div>
    <div style="margin-top:32px;font:700 40px/1.05 var(--font-head)">Wo beginnt dein Buch?</div>
    <div style="font-size:16px;margin-top:15px;line-height:1.4">Lies den gesamten Kilometerstand deines Fahrzeugs ab.</div>
    <div style="display:flex;align-items:baseline;justify-content:space-between;margin-top:24px;padding-bottom:9px;border-bottom:var(--rule) solid var(--ac2)">
      <input readonly value="42.180" style="background:var(--ink);color:var(--ac2);font:700 58px/1 var(--font-num);font-variant-numeric:tabular-nums;min-width:0;width:270px;border:0;padding:0">
      <span style="font-size:23px">km</span>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:15px;font-size:16px">
      <span>Von Hand eingegeben</span><b style="color:var(--ac2)">Tacho-Foto →</b>
    </div>
  </div>
  <div style="padding:24px 21px 0">
    <div style="font:700 27px var(--font-head)">Welches Fahrzeug?</div>
    <div style="display:flex;align-items:center;margin-top:14px;padding:12px 0;border-bottom:var(--rule) solid var(--ink)">
      <div style="width:90px;font-size:18px;color:var(--ac);font-weight:600">DE ▾</div>
      <input readonly value="M-WB 72" style="background:var(--bg);color:var(--ink);font:700 29px var(--font-num);border:0;width:230px;padding:0">
    </div>
    <div style="display:flex;justify-content:space-between;font-size:16px;margin-top:8px;color:var(--sub)">
      <span>Land</span><span>Kennzeichen</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:24px;padding:15px 0;border-top:var(--rule) solid var(--hair);border-bottom:var(--rule) solid var(--hair)">
      <span style="font-size:17px">Ablesedatum</span><b style="color:var(--ac);font-size:17px">7. Dezember 2026 ▾</b>
    </div>
    <div style="margin-top:19px;border-left:5px solid var(--ac);padding:4px 0 4px 13px">
      <b style="font-size:17px">Ohne Konto starten</b>
      <div style="font-size:15px;color:var(--sub);line-height:1.4;margin-top:4px">Standort und Bewegung werden erst benötigt, wenn du die automatische Erfassung einschaltest.</div>
    </div>
  </div>
  <div style="position:absolute;bottom:40px;left:21px;right:21px">
    <div style="font-size:15px;margin-bottom:12px;color:var(--sub)">Bitte prüfe den Anfangsstand vor dem Speichern.</div>
    <div style="padding:17px;background:var(--ac);color:var(--onac);display:flex;justify-content:space-between;align-items:center;font-size:18px;font-weight:600;border-radius:var(--radius)">
      <span>Fahrzeug speichern</span><span>→</span>
    </div>
    <div style="font-size:14px;text-align:center;color:var(--ac);margin-top:14px">Datenschutz und Bedingungen</div>
  </div>
</div>
```

## 3. Empfehlung je Bildschirm

### Bewertungsverfahren

**Die Gewichtungen A–F sind vorgegeben, ihre inhaltlichen Definitionen fehlen jedoch im Auftrag.** Ich kann deshalb keine Bewertung nach einer vermeintlich bekannten internen Bewertungsmatrix abgeben. Für eine entscheidungsfähige Empfehlung verwende ich folgende ausdrücklich eigene Zuordnung:

| Kriterium | Gewicht | Bewertungsfrage |
|---|---:|---|
| **A – Aufgabenerfüllung** | 25 % | Wie unmittelbar erreicht der Nutzer sein eigentliches Ziel? |
| **B – Verständlichkeit und Lesbarkeit** | 20 % | Ist der Zustand auch bei kurzer Aufmerksamkeit und draußen verständlich? |
| **C – Fehlersicherheit und Vertrauen** | 15 % | Verhindert die Gestaltung unvollständige, versehentliche oder missverständliche Einträge? |
| **D – Internationalisierung** | 10 % | Wie gut verträgt der Aufbau längere Begriffe, andere Zahlenformate und größere Schrift? |
| **E – Eigenständigkeit und Markenwirkung** | 20 % | Ist das ein eigenständiges Wegbuch oder lediglich eine anders eingefärbte Standard-App? |
| **F – Umsetzbarkeit** | 10 % | Wie zuverlässig und wirtschaftlich lässt sich der Entwurf in der ersten Version umsetzen? |

**Alle folgenden Bewertungen sind fachliche Schätzungen**, keine Ergebnisse von Nutzertests. Skala 1–5. Gesamtwert von 100, berechnet als `5A + 4B + 3C + 2D + 4E + 2F`.

### Bewertungsmatrix

| Bildschirm | Variante | A | B | C | D | E | F | Gesamt |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 1 Eingang | **a Fristfahrplan** | 5 | 5 | 4 | 4 | 5 | 4 | **93** |
| | b Abreißblatt | 4 | 4 | 5 | 3 | 5 | 4 | 85 |
| 2 Einordnen | **a Fahrtbeleg** | 5 | 5 | 5 | 4 | 4 | 5 | **94** |
| | b Satzprotokoll | 4 | 4 | 4 | 2 | 5 | 3 | 78 |
| 3 Plus | **a Fahrpult** | 5 | 5 | 4 | 5 | 4 | 5 | **93** |
| | b Laufzettel | 4 | 5 | 5 | 4 | 5 | 3 | 89 |
| 4 Fahrten | **a Kilometerbuch** | 5 | 4 | 5 | 4 | 5 | 4 | **92** |
| | b Monatsabgleich | 4 | 5 | 4 | 4 | 5 | 4 | 88 |
| 5 Bericht | **a Druckfahne** | 5 | 5 | 5 | 4 | 4 | 5 | **94** |
| | b Jahreskonto | 4 | 4 | 3 | 4 | 5 | 3 | 79 |
| 6 Mehr | **a Registerbuch** | 5 | 5 | 5 | 4 | 4 | 5 | **94** |
| | b Betriebsblatt | 4 | 4 | 4 | 4 | 5 | 4 | 84 |
| 7 Ersteinrichtung | **a Erste Buchzeile** | 5 | 5 | 5 | 5 | 4 | 5 | **96** |
| | b Nullpunkt | 4 | 5 | 4 | 4 | 5 | 3 | 86 |

### 1. Eingang – Empfehlung: a, Fristfahrplan

Der wichtigste Bildschirm der App. Hier entscheidet sich, ob Wegbuch eine Gewohnheit wird oder eine weitere Anwendung, die am Monatsende Arbeit verursacht.

| Kriterium | Begründung |
|---|---|
| A | Mehrere Fahrten sind unmittelbar erfassbar. Nutzer können einzeln wischen oder vollständige Vorschläge gesammelt prüfen. |
| B | Die Reihenfolge beantwortet drei Fragen: Wie viel ist offen? Was ist dringend? Was muss ich tun? |
| C | Sichtbare Vorschläge sind besser als eine versteckte automatische Entscheidung. Allerdings bleibt das Risiko unaufmerksamer Sammelbestätigung. |
| D | Ganze Fahrtenzeilen können über mehrere Zeilen wachsen. Die schmale Inhaltsspalte von b verträgt lange Ortsnamen schlechter. |
| E | Fristlineal, Kilometerfahne und Wischsaum bilden zusammen die stärkste wiedererkennbare Oberfläche der App. |
| F | Eine gruppierte Liste mit sieben Tagesfeldern ist überschaubarer als ein dynamisch aktualisierter Stapel einzelner Fahrten. |

**Verbindliche Nachbesserungen:**

- „Alle bestätigen“ öffnet zunächst eine konkrete Zusammenfassung: beispielsweise „1 geschäftlich, 1 privat“. Der zweite Tipp schließt ab.
- Fehlen Reiseziele, Zwecke oder erforderliche Geschäftspartner, lautet die Aktion beispielsweise **„3 vollständige bestätigen“**, nicht „Alle“.
- Ein Wisch muss kurzzeitig rückgängig gemacht werden können. Bei bereits protokollierten Einträgen ist das eine nachvollziehbare Gegenänderung, kein heimliches Entfernen.
- Überfällige Fahrten erhalten eine eigene Gruppe **vor** dem Fristlineal. Sie dürfen nicht verschwinden, weil ihr Fälligkeitsdatum außerhalb der kommenden sieben Tage liegt.
- Bei leerem Eingang kein riesiger Erfolgshaken. Links oben: „Keine offenen Fahrten“, darunter letzter geprüfter Kilometerstand und nächste sinnvolle Aufgabe.

**Aufbauabweichungen:** Hauptelement, Anordnung, Diagrammart, Hauptaktion, Gruppierung, Bildschirmaufteilung.

### 2. Einordnen – Empfehlung: a, Fahrtbeleg

Hier gewinnt die konventionellere Variante. Das ist kein gestalterischer Unfall, sondern eine bewusste Entscheidung.

| Kriterium | Begründung |
|---|---|
| A | Alle erforderlichen Angaben sind gleichzeitig erreichbar. Keine unnötige Abfolge von Einzelfragen. |
| B | Die Feldbezeichnungen entsprechen den Begriffen, die der Nutzer später im Fahrtenbuch sucht. |
| C | Fehlende Angaben lassen sich einzeln kennzeichnen; Fahrzeug und Tachostände bleiben sichtbar. |
| D | Das Satzprotokoll b wird wegen unterschiedlicher Satzstellung, Flexion und Präpositionen schnell zum Lokalisierungsproblem. |
| E | Der dunkle Streckenbeleg und die Kilometerfahne übernehmen die eigenständige Formensprache des Eingangs. |
| F | Standardisierte Eingabefelder lassen sich zuverlässiger validieren, fokussieren und mit Bildschirmleseprogrammen bedienen. |

**Verbindliche Nachbesserungen:**

- Bei „Privat“ keine unnötigen Geschäftspartnerfelder anzeigen. Eine private Fahrt darf nicht implizit ein ausgefülltes Geschäftsprotokoll verlangen.
- „Arbeitsweg“ nicht als Unterart von „geschäftlich“ verstecken.
- Bei längerer Übersetzung oder großer Systemschrift die drei Fahrtarten untereinander statt in einer schmalen Segmentleiste darstellen.
- Einen wiederkehrenden Geschäftspartner vorzuschlagen ist sinnvoll. Einen konkreten Geschäftszweck ohne Prüfung aus der Adresse abzuleiten ist riskant.
- „3 von 3 ausgefüllt“ bedeutet ausschließlich Vollständigkeit der Eingabefelder, nicht sachliche oder steuerliche Richtigkeit.

**Aufbauabweichungen:** Hauptelement, Gruppierung der Pflichtangaben, Lage der Abschlussaktion, Bildschirmaufteilung.

### 3. Plus – Empfehlung: a, Fahrpult; b als Betriebszustand übernehmen

Hier ist eine reine Entweder-oder-Entscheidung produktseitig zu bequem. **Im Ruhezustand a, während einer laufenden Aufzeichnung die wesentlichen Elemente aus b.**

| Kriterium | Begründung |
|---|---|
| A | a erfüllt die eigentliche Aufgabe des Plus-Menüs: drei verschiedene Einstiege ohne Umweg. |
| B | Der aktive Wagen ist unmittelbar erkennbar. Das senkt die Wahrscheinlichkeit einer Erfassung beim falschen Fahrzeug. |
| C | b bietet die bessere Kontrolle, sobald eine Fahrt läuft. Ein zweiter Start muss dann ausgeschlossen sein. |
| D | Zweizeilige Aktionszeilen sind für längere Übersetzungen erheblich robuster als kleine Schnellaktionsflächen. |
| E | Der hervorgehobene letzte Tachostand macht das Menü zum fahrtenbuchspezifischen Werkzeug statt zu einem beliebigen Plus-Menü. |
| F | a funktioniert bereits ohne Kameraerkennung und laufende Standortauswertung. |

**Verbindliche Nachbesserungen:**

- In Testversion 1 steht bei fehlender Fotofunktion ausschließlich „Kilometerstand eingeben“. Keine Attrappe einer zukünftigen Funktion.
- Ist noch keine automatische Erfassung vorhanden, muss „Fahrt starten“ klar zwischen manueller Zeiterfassung und tatsächlicher Streckenaufzeichnung unterscheiden.
- Bei laufender Fahrt wird „Fahrt starten“ durch „Fahrt beenden“ ersetzt. Dieser Zustand muss auch außerhalb des Plus-Menüs sichtbar sein.
- Ein versehentliches Schließen der Ansicht beendet niemals automatisch die Fahrt.
- Die geschätzte Strecke darf nicht als abgelesener Tachostand dargestellt werden.

**Aufbauabweichungen:** Hauptelement, Gruppierung, Hauptknöpfe, horizontale und vertikale Aufteilung.

### 4. Fahrten – Empfehlung: a, Kilometerbuch

**Das ist für mich der stärkste eigenständige Produktentwurf der gesamten App.** Den würde ich nicht zugunsten einer optisch aufgeräumteren Standardliste aufgeben.

| Kriterium | Begründung |
|---|---|
| A | Die zentrale Aufgabe ist nicht nur das Wiederfinden einer Fahrt, sondern das Prüfen eines zusammenhängenden Fahrtenbuchs. |
| B | Die Tachospalte erfordert etwas mehr Aufmerksamkeit als eine normale Liste, macht danach aber die Logik unmittelbar verständlich. |
| C | Ein fehlender Kilometerabschnitt erscheint genau dort, wo er entstanden ist. Änderungen stehen bei ihrer ursprünglichen Fahrt. |
| D | Die räumliche Trennung von Zahl und Beschreibung erlaubt mehrzeilige Orts- und Zweckangaben. |
| E | Buchkante, gemeinsame Tachostände und eingebettete Korrekturzeilen ergeben einen eigenständigen, fachlich begründeten Aufbau. |
| F | Höherer Aufwand als eine gewöhnliche Liste. Die eigentliche Schwierigkeit liegt jedoch im Datenmodell, nicht in der Darstellung. |

**Verbindliche Nachbesserungen:**

- Die Buchkante darf nicht bloß dekorativ sein. Jede Verbindung muss aus den gespeicherten Anfangs- und Endständen abgeleitet werden.
- Eine Lücke braucht mindestens die Optionen „Fahrt nachtragen“, „Tachostand prüfen“ und „Unstimmigkeit erklären“. Einfaches Löschen ist keine saubere Lösung.
- Auch Überschneidungen und rückläufige Kilometerstände müssen erkannt werden.
- Die App muss Herkunft und Qualität eines Kilometerstands unterscheiden: **abgelesen, aus Foto bestätigt, berechnet, geschätzt**.
- Das vollständige Änderungsprotokoll braucht Zeitpunkt, vorherigen Wert, neuen Wert und gegebenenfalls Änderungsgrund.
- Der Kilometerabschnitt über eine Monatsgrenze hinweg darf bei der Monatsfilterung nicht aus der Prüfung fallen.

Aus b würde ich den **Monatsabgleich** als aufklappbare Zusatzansicht übernehmen. Maßstäbliche Streifen sind zur Übersicht gut, aber schlecht darin, eine sehr kleine Lücke zwischen mehreren tausend Kilometern sichtbar zu machen.

**Aufbauabweichungen:** Hauptelement, Anordnung, Diagrammart, Gruppierung, Bildschirmaufteilung.

### 5. Bericht – Empfehlung: a, Druckfahne

Der Nutzer möchte in erster Linie einen Bericht abgeben. Er möchte nicht jeden Monat ein Finanzdashboard bedienen.

| Kriterium | Begründung |
|---|---|
| A | Fahrzeug, Monat und PDF liegen unmittelbar vor. Bei passender Vorauswahl ist kein separater Erstellungsdialog nötig. |
| B | Die Dokumentvorschau macht den Unterschied zwischen ausgewähltem Monat und Jahresstatistik deutlich. |
| C | Kilometerlücken und Protokollumfang lassen sich am Exportpunkt sichtbar machen. Der Vergleichsrechner wird nicht mit dem eigentlichen Bericht verwechselt. |
| D | Eine separate Berechnungsansicht hat ausreichend Platz für länderspezifische Begriffe und Annahmen. |
| E | Die Druckfahne setzt das Motiv des materiellen Fahrtenbuchs fort, ohne Papieroptik nachzuahmen. |
| F | Der Bericht ist unabhängig vom wesentlich aufwendigeren Steuervergleich veröffentlichbar. |

**Verbindliche Nachbesserungen:**

- Vorausgewählt wird der letzte sinnvoll abschließbare Monat, nicht zwangsläufig der aktuelle, noch unvollständige Monat.
- Die Vorschau muss denselben Datenstand verwenden wie die tatsächlich exportierte Datei. Eine hübsche, aber unabhängige HTML-Vorschau reicht nicht.
- Offene Fahrten, Lücken und nach dem Export vorgenommene Änderungen müssen vor dem Teilen eindeutig bezeichnet werden.
- Ein Bericht mit ungeklärten Lücken darf als vorläufiger Export möglich sein, sollte aber nicht als vollständig erscheinen.
- CSV und PDF müssen den Umfang ihres Änderungsprotokolls ausdrücklich erkennen lassen.

**Zum Vergleichsrechner:** Die Zahlen in Variante b sind bewusst vereinfachte Rechenbeispiele:

| Beispielannahme | Wert |
|---|---:|
| Jahresfahrleistung | 18.000 km |
| Privatanteil | 3.600 km = 20 % |
| Beispielhafte Jahreskosten | 7.200 € |
| Beispielhafter Listenpreis | 36.000 € |
| Vereinfachter anteiliger Kostenwert | 7.200 € × 20 % = 1.440 € |
| Vereinfachter pauschaler Jahreswert | 36.000 € × 1 % × 12 = 4.320 € |

Die Differenz von 2.880 € ist **keine errechnete Steuerersparnis**. Die Modellrechnung lässt unter anderem Arbeitswege, besondere Fahrzeugarten, steuerliche Voraussetzungen und individuelle Besteuerung außer Betracht. Die tatsächlichen Berechnungsregeln müssen vor Veröffentlichung fachlich und nach Rechtsstand geprüft werden.

Für Österreich würde ich diese deutsche Vergleichsfunktion nicht einfach übersetzen und ausliefern.

**Aufbauabweichungen:** Hauptelement, Anordnung, Diagrammart, Hauptknöpfe, Gruppierung, Bildschirmaufteilung.

### 6. Mehr – Empfehlung: a, Registerbuch

Einstellungen sollen auffindbar sein. Sie müssen nicht der kreativste Bildschirm des Produkts werden.

| Kriterium | Begründung |
|---|---|
| A | Jede im Soll wesentliche Einstellung ist unmittelbar erreichbar. |
| B | Die aktuellen Werte stehen direkt neben den Einstellungen. Kein Rätselraten anhand dekorativer Symbole. |
| C | Datensicherung und lokaler Speicherort sind sichtbar. Der Tarif ist auffindbar, ohne sämtliche Funktionen optisch zu überlagern. |
| D | Zeilen können bei längeren Bezeichnungen auf zweizeilige Darstellung wechseln. |
| E | Die Gliederung als Register passt zum Fahrtenbuch. b hat etwas mehr visuelle Eigenständigkeit, aber weniger Klarheit. |
| F | Eine robuste Standardliste mit individuellen Abschnittsüberschriften ist einfach zu pflegen und barrierearm umsetzbar. |

**Verbindliche Nachbesserungen:**

- Die Sicherung ist keine Nebensache. Bei rein lokaler Speicherung ist sie eine wesentliche Vertrauensfunktion.
- Eine Wiederherstellung muss vor dem produktiven Einsatz getestet sein. „Sicherung erstellen“ ohne zuverlässige Wiederherstellung ist wertlos.
- „Kein Konto“ und „keine eigene Cloud“ sind nicht gleichbedeutend mit der Garantie, dass Daten niemals in einer Gerätesicherung oder einer vom Nutzer gewählten externen Ablage landen. Die Datenschutzaussagen müssen der tatsächlichen Konfiguration entsprechen.
- Abo-Verwaltung, Kaufwiederherstellung und Tarifbedingungen gehören an auffindbare Stellen.
- Die Sprache darf bei der Ersteinrichtung nicht die steuerliche Länderzuordnung bestimmen.

**Zur Gratisgrenze widerspreche ich dem unpräzisen Soll ausdrücklich:** „15 Fahrten im Monat“ kann drei völlig verschiedene Geschäftsmodelle meinen.

| Modell | Urteil |
|---|---|
| Ab der 16. Fahrt keine Aufzeichnung mehr | Ablehnen. Gefährdet die Vollständigkeit des Fahrtenbuchs. |
| Weitere Fahrten aufzeichnen, aber vollständigen Monatsbericht beschränken | Vertretbar, wenn vorab und verständlich kommuniziert. |
| Eingetragene Daten nach Überschreiten der Grenze nicht mehr zugänglich machen | Ablehnen. Massiver Vertrauensverlust. |

Meine Entwürfe unterstellen das zweite Modell. Die Grenze muss sich auf den **Kalendermonat der Fahrten** beziehen und darf nicht durch eine irreführende Formulierung als Grenze je erzeugter Datei erscheinen. Ob 15 der wirtschaftlich richtige Wert ist, lässt sich aus dem Wettbewerber allein nicht ableiten.

**Aufbauabweichungen:** Hauptelement, Gruppierung, Datenstatus, Bildschirmaufteilung. Die tatsächliche Einstellungsoberfläche des Leitbilds ist allerdings nicht hinreichend dokumentiert, um diese Unterschiede visuell abschließend nachzuweisen.

### 7. Ersteinrichtung – Empfehlung: a, Erste Buchzeile

Das erste Erfolgserlebnis ist kein durchgeklickter Einführungstext. Es ist ein korrekt angelegtes Fahrzeug mit nachvollziehbarem Anfangsstand.

| Kriterium | Begründung |
|---|---|
| A | Zwei wesentliche Eingaben, vorbesetztes Ablesedatum, eine Abschlussaktion. |
| B | Die Reihenfolge Kennzeichen → Kilometerstand entspricht dem normalen Verständnis „Welches Fahrzeug, welcher Stand?“. |
| C | Die Vorschau der ersten Buchzeile schafft eine zweite Kontrollmöglichkeit für den besonders wichtigen Anfangsstand. |
| D | Vollbreite Felder vertragen unterschiedliche Kennzeichenformate, Zahlendarstellungen und Bezeichnungen. |
| E | Die erste Buchzeile überträgt das zentrale Produktmotiv unmittelbar in die Einrichtung. |
| F | Kein Kamera-, Konto- oder Berechtigungsablauf als Voraussetzung für den Einstieg. |

**Verbindliche Nachbesserungen:**

- Die Beispielwerte der Entwürfe dürfen in einer echten leeren Installation niemals als speicherbare Voreinstellungen erscheinen.
- Die Tastatur für das Kennzeichen muss Buchstaben und Ziffern sinnvoll unterstützen; der Kilometerstand erhält eine numerische Eingabe.
- Scheinbar ungewöhnliche, aber plausible Kilometerstände nicht starr verbieten. Stattdessen eine gezielte Kontrollfrage einbauen.
- Das Ablesedatum ist erforderlich, sollte aber sinnvoll auf heute voreingestellt werden.
- Kennzeichenland und steuerlich verwendetes Länderprofil sind unterschiedliche Sachverhalte. Nicht automatisch gleichsetzen.
- Keine Standortabfrage beim ersten Start, solange die App auch ohne Standort sinnvoll verwendbar ist.
- Keine Bezahlseite zwischen dem Speichern des Fahrzeugs und der ersten nutzbaren Fahrt.

Den großen Tachowert aus b würde ich später für die **wiederkehrende Kilometerstandserfassung** einsetzen. Dort ist er fachlich noch besser aufgehoben als in der Ersteinrichtung.

**Aufbauabweichungen:** Hauptelement, Eingabereihenfolge, Hauptaktion, Gruppierung, Bildschirmaufteilung. Der visuelle Vergleich bleibt mangels Originalansichten vorläufig.

### Gesamtentscheidung

| Bildschirm | Übernehmen | Aus der anderen Variante bewahren |
|---|---|---|
| 1 Eingang | **1-a** | Große Einzelentscheidung bei besonders dringenden oder unvollständigen Fahrten |
| 2 Einordnen | **2-a** | Konkrete Aufforderung zum Ergänzen einer fehlenden Angabe |
| 3 Plus | **3-a** | Laufender Betriebszustand aus 3-b |
| 4 Fahrten | **4-a** | Aufklappbarer Monatsabgleich aus 4-b |
| 5 Bericht | **5-a** | Eigenständige Vergleichsseite aus 5-b für eine spätere Version |
| 6 Mehr | **6-a** | Expliziter Sicherungsstatus aus 6-b |
| 7 Ersteinrichtung | **7-a** | Große Tachoeingabe aus 7-b für spätere Kilometerstandserfassungen |

Dass siebenmal a gewinnt, liegt daran, dass ich jeweils die erste Variante als unmittelbar produktionsorientierten Entwurf und die zweite als bewusst stärker veränderte Alternative angelegt habe. Die Alternativen sind damit keine sieben gleichwertigen Experimente, sondern gezielte Gegenentwürfe. Die Punktzahlen sind entsprechend kein empirischer Beleg für eine Überlegenheit.

**Meine strengste Produktentscheidung:** Ich würde Wegbuch nicht primär über den günstigeren Preis, die Zahl der Funktionen oder den späteren Steuerrechner positionieren. Das lässt sich zu leicht nachbauen.

Ich würde **Fristfahrplan und Kilometerbuch** zum eigentlichen Produktkern machen: Der eine zeigt, was noch erledigt werden muss. Das andere zeigt, ob das Ergebnis tatsächlich zusammenpasst. Zusammen mit der nachvollziehbaren Änderungshistorie ergibt das eine verständliche, demonstrierbare Eigenständigkeit – technisch und visuell.

Ob diese Eigenständigkeit für eine konkrete App-Store-Prüfung genügt, lässt sich daraus nicht garantieren. Die im Soll genannten Apple-Regelnummern und deren aktuelle Auslegung müssten vor Einreichung anhand der dann gültigen Richtlinien geprüft werden. Eine bestimmte Anzahl anders gestalteter Bildschirmelemente ist jedenfalls keine belastbare Zusage für eine Freigabe.
