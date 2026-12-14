# Gegenlesen: frage-design-wegbuch-entwurf-1

Stand: 2026-12-14 16:38 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-wegbuch-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-wegbuch-soll.md · geschätzte Kosten: 0.94 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil

### Wegbuch — Randspur

**Inspiration:** Die präzisen Spalten eines gedruckten Fahrtenbuchs treffen auf die kräftige Typografie von Bahnhofsbeschilderungen und die farbigen Fristmarken einer Papierregistratur.

| Merkmal | Entscheidung |
|---|---|
| Hauptschrift | **IBM Plex Sans** – 400, 500, 600, 700 |
| Zweitschrift | **IBM Plex Mono** – 400, 500, 600, 700 |
| Herkunft | Beide Google Fonts, aus dem Gedächtnis; für die App lokal einbinden. |
| Grundfläche | Kühles Papiergrau, fast schwarze Aubergine als Druckfarbe |
| Aktionsfarbe | Kräftiges Violett, sparsam eingesetzt |
| Signalfläche | Leuchtendes Zitronengelb mit dunkler Schrift |
| Typografie | Überschriften 30–38 px, Hauptinformationen 20–26 px, Bedienung 16–19 px, Metadaten 13–15 px |
| Formensprache | Satzspiegel, Trennstriche, Randmarken, versetzte Ortsnamen, fast rechtwinklige Flächen |
| Datenvisualisierung | Fristlineal, Kilometerketten, längenproportionale Streckenbalken |
| Navigation | Durchgehender dunkler Fußstreifen; aktiver Reiter gelb, Plus als typografisches Zeichen |

```css
:root {
  --bg: #F1F0F4;
  --card: #FFFFFF;
  --ink: #241C30;
  --sub: #62596E;
  --line: #C8C3D0;
  --hair: 1px solid var(--line);
  --ac: #5528A6;
  --onac: #FFFFFF;
  --ac2: #FFE34D;
  --warn: #972441;
  --ok: #176044;
  --tint: #E8E0F8;
  --radius: 4px;
  --rule: 3px solid var(--ink);
  --font: 'IBM Plex Sans', sans-serif;
  --font-head: 'IBM Plex Sans', sans-serif;
  --font-num: 'IBM Plex Mono', monospace;
}
```

### Eigene Markenzeichen

| Markenzeichen | Umsetzung | Funktion |
|---|---|---|
| **Fristfahne** | Gelbe Fläche mit schwerem schwarzem Anstrich und monospazierter Fristangabe | Dringlichkeit ist vor dem Lesen der Strecke erkennbar. |
| **Streckenbruch** | Ausgangsort links, Zielort eine Zeile tiefer und eingerückt, verbunden durch ein violettes ↘ | Start und Ziel bleiben auch bei langen Ortsnamen unterscheidbar. |
| **Kilometernaht** | Der Endstand einer Fahrt bildet unmittelbar den Anfang der nächsten Zeile. | Lücken werden räumlich sichtbar, nicht bloß durch eine Warnmeldung. |
| **Buchungsschnitt** | Eine kräftige horizontale Linie trennt Eingabe, Ergebnis und verbindliche Aktion. | Wiedererkennbarkeit ohne wiederkehrende Kartenlandschaft. |

Die ersten beiden Markenzeichen erscheinen auf **beiden Startvarianten**.

### Verlässlichkeit und notwendige Widersprüche

- **Sicher aus dem Auftrag:** Funktionsumfang, Zielgruppe, gewünschte Navigation, Ausschlüsse und die gelieferte Beschreibung des Wettbewerbers.
- **Nicht unabhängig überprüft:** Tatsächliche Bildschirmgestaltung, aktuelle Marktführerpreise, genaue Positionen der Bedienelemente und Wettbewerberfunktionen. Ohne Screenshots lässt sich die geforderte Abweichung in mindestens drei Aufbaupunkten konzeptionell entwerfen, aber nicht abschließend nachweisen. Die folgenden Überschriften nennen jeweils mindestens drei beabsichtigte Unterschiede.
- **Aus dem Gedächtnis:** Beide Schriftfamilien besitzen eine gute Auswahl an Schriftschnitten. Die Abdeckung der acht konkret vorgesehenen Sprachen muss trotzdem geprüft werden.
- **Entwurfsannahme:** Alle Fahrten, Firmen, Entfernungen, Kilometerstände und Berechnungsbeispiele sind fiktive Beispieldaten. Die Entwürfe zeigen den Zielzustand einschließlich späterer Funktionen. Tacho-Foto und Steuervergleich gehören nicht automatisch in die erste Testversion.
- **Widerspruch:** Sieben Tage sind als produktspezifische Prüffrist gestaltbar, aber keine pauschale Garantie steuerlicher Ordnungsmäßigkeit. Ein Geschäftswisch darf fehlende Pflichtangaben nicht stillschweigend ersetzen. „Alle bestätigen“ bedeutet deshalb: vollständige Vorschläge bestätigen, andernfalls zur Nachbearbeitung führen.
- **Widerspruch:** Eigenständige Gestaltung und zusätzliche Funktionen begründen keine sichere Freigabe nach Apples Richtlinien. Ebenso ist eine lokale Prüfsummenkette allein kein Beweis für Manipulationssicherheit.

## 2. Bildschirmentwürfe

Die Blöcke verwenden die gemeinsamen CSS-Variablen aus Abschnitt 1. Die Schriften müssen im umgebenden Dokument bereitstehen. Die reservierten Flächen oben und unten berücksichtigen das iPhone-Format. Es handelt sich um statische Entwürfe, nicht um funktionsfähige oder bereits auf einem Gerät getestete Oberflächen.

### 1-a Fristenregister: Statt Erfassungsschalter und chronologischer Kartenliste bestimmen Fristgruppen, versetzte Streckenzeilen und eine feststehende Abschlussleiste den Aufbau.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 21px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;font:500 14px var(--font-num)">
      <span>MO · 14.12.2026</span><span style="color:var(--ok)">Erfassung an</span>
    </div>
    <div style="display:flex;align-items:baseline;justify-content:space-between;margin:8px 0 14px">
      <b style="font:700 36px/1.1 var(--font-head)">Eingang</b>
      <b style="font:600 21px var(--font-num)">02 offen</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;border-top:var(--rule);padding:12px 0;font-size:16px">
      <b>← Privat</b><span style="color:var(--sub);font-size:14px">Wischen</span><b style="color:var(--ac)">Geschäftlich →</b>
    </div>
    <div style="background:var(--card);padding:15px 15px 13px">
      <div style="display:flex;align-items:center;justify-content:space-between">
        <b style="background:var(--ac2);border-left:var(--rule);padding:6px 10px;font:700 15px var(--font-num)">HEUTE FÄLLIG</b>
        <span style="font:500 14px var(--font-num)">07.12. · 16:10</span>
      </div>
      <div style="margin-top:14px;font-size:21px;line-height:1.3">Büro · München</div>
      <div style="font-size:23px;line-height:1.35;font-weight:700"><span style="color:var(--ac);margin-right:9px">↘</span>Isarbau · Garching</div>
      <div style="display:flex;justify-content:space-between;align-items:center;margin-top:12px">
        <b style="font:600 20px var(--font-num)">18 km</b><span style="color:var(--sub);font-size:15px">16:10–16:42</span>
      </div>
      <div style="border-top:var(--hair);margin-top:12px;padding-top:12px;display:flex;justify-content:space-between;font-size:16px">
        <span><b style="color:var(--ac)">Geschäftlich</b> · Abnahme</span><b style="color:var(--ac)">Ändern</b>
      </div>
    </div>
    <div style="margin-top:15px;border-top:var(--rule);padding:13px 15px;background:var(--card)">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <b style="font:600 15px var(--font-num)">MORGEN FÄLLIG</b>
        <span style="font:500 14px var(--font-num)">08.12. · 18:20</span>
      </div>
      <div style="margin-top:12px;font-size:21px">Pasing · Zuhause</div>
      <div style="font-size:23px;font-weight:700;line-height:1.4"><span style="color:var(--ac);margin-right:9px">↘</span>Starnberg</div>
      <div style="display:flex;justify-content:space-between;align-items:center;margin-top:10px">
        <b style="font:600 20px var(--font-num)">26 km</b><span style="font-size:15px;color:var(--sub)">18:20–18:58</span>
      </div>
      <div style="border-top:var(--hair);margin-top:12px;padding-top:12px;display:flex;justify-content:space-between;font-size:16px">
        <b>Privat</b><b style="color:var(--ac)">Ändern</b>
      </div>
    </div>
    <div style="font-size:14px;color:var(--sub);margin-top:13px">Prüffrist: 7 Tage ab Fahrtende.</div>
  </div>
  <div style="position:absolute;bottom:103px;left:21px;right:21px">
    <div style="display:flex;justify-content:space-between;margin-bottom:9px;font-size:15px">
      <span>2 vollständige Vorschläge</span><b style="font-family:var(--font-num)">44 km</b>
    </div>
    <div style="padding:16px;background:var(--ac);color:var(--onac);border-radius:var(--radius);font-size:19px;text-align:center;font-weight:600">Alle bestätigen</div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:60px;padding:0 7px 24px;background:var(--ink);color:var(--card);display:flex;align-items:center;justify-content:space-around;font-size:15px">
    <b style="color:var(--ac2)">Eingang 2</b><span>Fahrten</span><b style="font-size:34px">＋</b><span>Bericht</span><span>Mehr</span>
  </div>
</div>
```

### 1-b Fristschieber: Eine einzelne priorisierte Fahrt ersetzt die gleichrangige Liste, ein Sieben-Tage-Lineal strukturiert den Kopf und die Einordnung erhält zwei direkte Flächen unter der Strecke.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--card);padding:54px 22px 23px">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 32px var(--font-head)">Eingang</b>
      <span style="font:500 16px var(--font-num)">01 / 02</span>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:18px">
      <b style="background:var(--ac2);color:var(--ink);border-left:var(--rule);padding:7px 12px;font:700 17px var(--font-num)">HEUTE FÄLLIG</b>
      <span style="font-size:15px">bis 16:42 Uhr</span>
    </div>
    <div style="display:flex;gap:5px;height:12px;margin-top:16px">
      <i style="flex:1;background:var(--card)"></i><i style="flex:1;background:var(--card)"></i><i style="flex:1;background:var(--card)"></i><i style="flex:1;background:var(--card)"></i><i style="flex:1;background:var(--card)"></i><i style="flex:1;background:var(--card)"></i><i style="flex:1;background:var(--ac2)"></i>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:6px;font:400 13px var(--font-num)"><span>07.12. · Fahrt</span><span>14.12. · Frist</span></div>
  </div>
  <div style="padding:22px">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <span style="font:500 15px var(--font-num)">16:10–16:42</span>
      <b style="font:700 31px var(--font-num)">18 km</b>
    </div>
    <div style="font-size:24px;margin-top:14px">Büro · München</div>
    <div style="font-size:26px;font-weight:700;margin-top:4px"><span style="color:var(--ac);margin-right:8px">↘</span>Isarbau · Garching</div>
    <div style="margin:20px 0 14px;border-top:var(--rule);padding-top:13px">
      <div style="font-size:14px;color:var(--sub)">Vorschlag aus gespeichertem Ort</div>
      <div style="display:flex;justify-content:space-between;align-items:center;margin-top:5px"><b style="font-size:18px">Bauabnahme</b><b style="font-size:16px;color:var(--ac)">Details ›</b></div>
      <div style="font-size:16px;margin-top:4px">Isarbau GmbH</div>
    </div>
    <div style="font-size:14px;color:var(--sub);margin-bottom:8px">Wischen oder antippen</div>
    <div style="display:flex;gap:8px;font-weight:600;font-size:17px">
      <div style="flex:4;padding:16px 4px;text-align:center;background:var(--card);border:var(--hair);border-radius:var(--radius)">← Privat</div>
      <div style="flex:6;padding:16px 4px;text-align:center;background:var(--ac);color:var(--onac);border-radius:var(--radius)">Geschäftlich →</div>
    </div>
    <div style="padding:13px 0;color:var(--ac);font-weight:600;font-size:16px">Als Arbeitsweg einordnen</div>
    <div style="border-top:var(--hair);padding-top:12px;display:flex;justify-content:space-between;align-items:center">
      <div><div style="font:500 13px var(--font-num);color:var(--sub)">DANACH · MORGEN</div><b style="font-size:17px">Pasing ↘ Starnberg</b></div>
      <b style="font:500 17px var(--font-num)">26 km ›</b>
    </div>
  </div>
  <div style="position:absolute;bottom:104px;left:22px;right:22px;border-top:var(--rule);display:flex;align-items:center;justify-content:space-between;padding-top:13px">
    <span style="font-size:15px">2 Vorschläge</span><b style="color:var(--ac);font-size:18px">Alle bestätigen →</b>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:60px;padding:0 7px 24px;background:var(--ink);color:var(--card);display:flex;align-items:center;justify-content:space-around;font-size:15px">
    <b style="color:var(--ac2)">Eingang 2</b><span>Fahrten</span><b style="font-size:34px">＋</b><span>Bericht</span><span>Mehr</span>
  </div>
</div>
```

### 2-a Buchungsbeleg: Ein ausgefüllter Beleg mit vorangestellter Strecke, direkt sichtbarer Dreifachauswahl und abgesetztem Pflichtangabenblock ersetzt den schrittweisen Zweckdialog.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 21px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:17px">
      <b style="color:var(--ac)">‹ Eingang</b><span style="font:500 14px var(--font-num)">07.12.2026</span>
    </div>
    <div style="font:700 34px/1.2 var(--font-head);margin-top:16px">Einordnen</div>
    <div style="border-top:var(--rule);margin-top:13px;padding:15px 0;display:flex;justify-content:space-between;align-items:center">
      <div style="font-size:18px;line-height:1.45">Büro · München<br><b><span style="color:var(--ac)">↘</span> Garching</b></div>
      <div style="text-align:right"><b style="font:700 25px var(--font-num)">18 km</b><div style="font-size:14px;color:var(--sub)">16:10–16:42</div></div>
    </div>
    <div style="font-size:15px;font-weight:600;margin:5px 0 8px">Fahrtart</div>
    <div style="display:flex;background:var(--card);border:var(--hair);border-radius:var(--radius);font-size:16px;font-weight:600;align-items:stretch">
      <div style="background:var(--ac);color:var(--onac);padding:14px 10px;flex:5;text-align:center">Geschäftlich</div>
      <div style="padding:14px 7px;flex:3;text-align:center">Privat</div>
      <div style="padding:14px 8px;flex:5;text-align:center;border-left:var(--hair)">Arbeitsweg</div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin:23px 0 10px">
      <b style="font-size:20px">Pflichtangaben</b>
      <span style="font-size:14px;color:var(--ok)">Vollständig</span>
    </div>
    <div style="background:var(--card);padding:0 15px;border-top:var(--rule)">
      <div style="padding:12px 0;border-bottom:var(--hair)">
        <div style="font-size:14px;color:var(--sub)">Reiseziel</div>
        <div style="font-size:18px;font-weight:600;margin-top:4px">Zeppelinstraße 6</div>
        <div style="font-size:17px">85748 Garching b. München</div>
      </div>
      <div style="padding:12px 0;border-bottom:var(--hair)">
        <div style="font-size:14px;color:var(--sub)">Zweck der Fahrt</div>
        <div style="font-size:18px;font-weight:600;margin-top:4px">Bauabnahme Halle 2</div>
      </div>
      <div style="padding:12px 0">
        <div style="font-size:14px;color:var(--sub)">Geschäftspartner</div>
        <div style="font-size:18px;font-weight:600;margin-top:4px">Isarbau GmbH</div>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;padding:16px 0 13px;border-bottom:var(--hair);font-size:16px">
      <span>Fahrzeug</span><b style="font-family:var(--font-num)">M WB 314 ›</b>
    </div>
    <div style="padding-top:14px;font-weight:600;color:var(--ac);font-size:16px">＋ Notiz ergänzen</div>
  </div>
  <div style="position:absolute;bottom:39px;left:21px;right:21px">
    <div style="margin-bottom:11px;color:var(--sub);font-size:14px">Vorschlag aus dem Ort „Isarbau“</div>
    <div style="background:var(--ac);color:var(--onac);padding:17px;text-align:center;border-radius:var(--radius);font-weight:600;font-size:19px">Geschäftlich bestätigen</div>
  </div>
</div>
```

### 2-b Prüfseite: Die vorgeschlagene Fahrtart steht als große Aussage im Kopf, alternative Einordnungen bilden eine zweite Zeile und die Angaben erscheinen als nummeriertes Prüfprotokoll mit eigener Abschlusszone.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ac);color:var(--onac);padding:54px 22px 22px">
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:17px"><b>‹ Zurück</b><span style="font:500 15px var(--font-num)">18 km</span></div>
    <div style="font-size:15px;margin-top:20px">Vorgeschlagene Fahrtart</div>
    <div style="font:700 35px/1.2 var(--font-head);margin-top:3px">Geschäftlich</div>
    <div style="display:flex;gap:24px;margin-top:16px;font-size:16px">
      <b style="border-bottom:var(--hair);padding-bottom:5px">Privat wählen</b>
      <b style="border-bottom:var(--hair);padding-bottom:5px">Arbeitsweg wählen</b>
    </div>
  </div>
  <div style="padding:19px 22px">
    <div style="font:500 14px var(--font-num);color:var(--sub)">07.12.2026 · 16:10–16:42</div>
    <div style="font-size:21px;margin-top:8px">Büro · München</div>
    <div style="font-size:23px;font-weight:700"><span style="color:var(--ac);margin-right:9px">↘</span>Isarbau · Garching</div>
    <div style="display:flex;justify-content:space-between;margin-top:19px;align-items:baseline;border-bottom:var(--rule);padding-bottom:10px">
      <b style="font-size:21px">Angaben prüfen</b><span style="font-size:14px;color:var(--sub)">3 Pflichtfelder</span>
    </div>
    <div style="display:flex;gap:13px;border-bottom:var(--hair);padding:14px 0">
      <b style="font:600 17px var(--font-num);color:var(--ac)">01</b>
      <div style="flex:1"><div style="font-size:14px;color:var(--sub)">Reiseziel</div><b style="font-size:18px">Zeppelinstraße 6</b><div style="font-size:16px">85748 Garching b. München</div></div>
      <b style="color:var(--ac);font-size:22px">›</b>
    </div>
    <div style="display:flex;gap:13px;border-bottom:var(--hair);padding:14px 0">
      <b style="font:600 17px var(--font-num);color:var(--ac)">02</b>
      <div style="flex:1"><div style="font-size:14px;color:var(--sub)">Zweck</div><b style="font-size:18px">Bauabnahme Halle 2</b></div>
      <b style="color:var(--ac);font-size:22px">›</b>
    </div>
    <div style="display:flex;gap:13px;border-bottom:var(--hair);padding:14px 0">
      <b style="font:600 17px var(--font-num);color:var(--ac)">03</b>
      <div style="flex:1"><div style="font-size:14px;color:var(--sub)">Geschäftspartner</div><b style="font-size:18px">Isarbau GmbH</b></div>
      <b style="color:var(--ac);font-size:22px">›</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:15px;font-size:16px"><span style="font-family:var(--font-num)">M WB 314</span><b style="color:var(--ac)">Fahrzeug · Notiz ›</b></div>
  </div>
  <div style="position:absolute;bottom:39px;left:22px;right:22px">
    <div style="background:var(--tint);padding:12px 14px;font-size:15px;margin-bottom:10px">Alle Pflichtfelder sind ausgefüllt.</div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:17px;background:var(--ink);color:var(--card);font-weight:600;font-size:18px;border-radius:var(--radius)"><span>Fahrt bestätigen</span><span style="color:var(--ac2)">→</span></div>
  </div>
</div>
```

### 3-a Werkzeugfach: Eine eigene Arbeitsfläche mit großem Kilometerstand, gewichteter Hauptaktion und getrenntem Bereich für laufende Fahrten ersetzt den Einstieg über eine einzelne Plus-Aktion.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:700 34px var(--font-head)">Hinzufügen</b><b style="font-size:26px;color:var(--ac)">×</b>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;border-top:var(--rule);padding:14px 0;margin-top:13px">
      <span style="font-size:17px">Škoda Octavia</span><b style="font:600 17px var(--font-num)">M WB 314 ›</b>
    </div>
    <div style="background:var(--ac);color:var(--onac);padding:20px 17px 22px;border-radius:var(--radius);margin-top:8px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <b style="font:600 24px var(--font-head)">Fahrt von Hand</b><b style="font-size:29px">→</b>
      </div>
      <div style="margin-top:9px;font-size:16px;line-height:1.4">Start und Ziel wählen, Strecke prüfen und eintragen.</div>
    </div>
    <div style="font-size:14px;color:var(--sub);margin:14px 0 6px">Zuletzt verwendete Strecke</div>
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:17px">
      <b>Büro ↘ Isarbau</b><b style="color:var(--ac)">Übernehmen</b>
    </div>
    <div style="margin-top:25px;border-top:var(--rule);padding-top:14px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:22px">Kilometerstand</b><span style="font-size:14px;color:var(--sub)">zuletzt 06.12.</span>
      </div>
      <div style="font:600 36px var(--font-num);margin-top:9px;letter-spacing:1px">40.486 <span style="font-size:18px;letter-spacing:0">km</span></div>
      <div style="display:flex;margin-top:14px;gap:9px;font-weight:600;font-size:17px">
        <div style="background:var(--card);border:var(--hair);padding:14px 8px;text-align:center;flex:1;border-radius:var(--radius);color:var(--ac)">Zahl eintippen</div>
        <div style="background:var(--card);border:var(--hair);padding:14px 8px;text-align:center;flex:1;border-radius:var(--radius);color:var(--ac)">Tacho-Foto</div>
      </div>
    </div>
    <div style="margin-top:26px;border-top:var(--rule);padding-top:15px">
      <div style="font-size:15px;color:var(--sub);margin-bottom:9px">Keine manuelle Aufzeichnung aktiv</div>
      <div style="display:flex;justify-content:space-between;align-items:center;background:var(--ink);color:var(--card);padding:17px;border-radius:var(--radius)">
        <b style="font-size:19px">Fahrt starten</b><b style="color:var(--ac2);font-size:20px">→</b>
      </div>
      <div style="font-size:14px;margin-top:10px;color:var(--sub)">Nach der Ankunft hier wieder beenden.</div>
    </div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:60px;padding:0 7px 24px;background:var(--ink);color:var(--card);display:flex;align-items:center;justify-content:space-around;font-size:15px">
    <span>Eingang 2</span><span>Fahrten</span><b style="font-size:34px;color:var(--ac2)">＋</b><span>Bericht</span><span>Mehr</span>
  </div>
</div>
```

### 3-b Fahrtpult: Eine laufende Aufzeichnung dominiert als Live-Instrument den oberen Teil, während ein breiter Stoppknopf und ein zweigeteiltes Werkzeugverzeichnis die übrigen Aktionen ordnen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--card);padding:54px 22px 25px">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font-size:19px">Aufzeichnung</b><span style="font:500 16px var(--font-num)">M WB 314</span>
    </div>
    <div style="margin-top:24px;display:flex;justify-content:space-between;align-items:center">
      <b style="background:var(--ac2);color:var(--ink);font:600 14px var(--font-num);padding:6px 10px">FAHRT LÄUFT</b>
      <span style="font-size:15px">seit 09:12 Uhr</span>
    </div>
    <div style="font:600 48px/1.2 var(--font-num);margin-top:13px">00:28:41</div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:13px">
      <span style="font-size:16px">Ab Büro · München</span><b style="font:600 21px var(--font-num)">14,6 km</b>
    </div>
    <div style="background:var(--ac2);color:var(--ink);font-size:20px;font-weight:700;text-align:center;padding:17px;margin-top:24px;border-radius:var(--radius)">Fahrt beenden</div>
    <div style="font-size:14px;margin-top:12px">Anschließend im Eingang einordnen.</div>
  </div>
  <div style="padding:22px">
    <div style="font:700 26px var(--font-head);margin-bottom:14px">Weitere Einträge</div>
    <div style="border-top:var(--rule);padding:17px 0 16px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:21px">Kilometerstand</b><span style="font:500 16px var(--font-num)">40.486 km</span>
      </div>
      <div style="font-size:14px;color:var(--sub);margin-top:5px">Letzter bestätigter Stand · 06.12.</div>
      <div style="display:flex;gap:24px;align-items:center;color:var(--ac);font-weight:600;font-size:17px;margin-top:15px">
        <span>Zahl eingeben ›</span><span>Tacho-Foto ›</span>
      </div>
    </div>
    <div style="border-top:var(--hair);padding:15px 0">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:21px">Fahrt von Hand</b><b style="font-size:22px;color:var(--ac)">→</b>
      </div>
      <div style="font-size:16px;color:var(--sub);margin-top:6px;line-height:1.35">Eine frühere oder fehlende Fahrt nachtragen.</div>
    </div>
    <div style="border-top:var(--hair);padding-top:13px;color:var(--sub);font-size:14px">Ein neuer manueller Start ist nach dem Beenden möglich.</div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:60px;padding:0 7px 24px;background:var(--ink);color:var(--card);display:flex;align-items:center;justify-content:space-around;font-size:15px">
    <span>Eingang 2</span><span>Fahrten</span><b style="font-size:34px;color:var(--ac2)">＋</b><span>Bericht</span><span>Mehr</span>
  </div>
</div>
```

### 4-a Kilometernaht: Eine fortlaufende Tachospalte ersetzt die gewöhnliche Fahrtenliste, Lücken unterbrechen die Kilometerkette räumlich und Korrekturen stehen unmittelbar bei der betroffenen Buchung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 19px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 33px var(--font-head)">Fahrten</b>
      <b style="font:600 16px var(--font-num);color:var(--ac)">M WB 314 ›</b>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:12px;padding:10px 0;border-top:var(--rule);border-bottom:var(--hair)">
      <b style="font-size:25px;color:var(--ac)">‹</b>
      <b style="font-size:22px">November 2026</b>
      <b style="font-size:25px;color:var(--ac)">›</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin:13px 0 17px">
      <span style="font-size:15px">18 Fahrten · 1 Korrektur</span><b style="background:var(--ac2);padding:5px 9px;font-size:15px">1 Lücke ›</b>
    </div>
    <div style="display:flex;justify-content:space-between;font:500 13px var(--font-num);color:var(--sub);margin-bottom:8px">
      <span>TACHO / KM</span><span>MO · 16. NOVEMBER</span>
    </div>
    <div style="display:flex;gap:13px;align-items:center">
      <b style="font:600 19px var(--font-num)">40.210</b><div style="flex:1;border-top:var(--hair)"></div>
    </div>
    <div style="margin-left:38px;border-left:var(--rule);padding:7px 0 8px 49px">
      <div style="display:flex;justify-content:space-between"><b style="font-size:18px">Büro ↘ Isarbau</b><b style="font:600 16px var(--font-num)">18 km</b></div>
      <div style="font-size:15px;margin-top:4px">08:10 · Geschäftlich</div>
      <div style="font-size:15px;color:var(--sub);margin-top:3px">Bauabnahme Halle 2</div>
      <div style="font-size:14px;color:var(--ac);font-weight:600;margin-top:7px">Zweck geändert · +3 Tage ›</div>
    </div>
    <div style="display:flex;gap:13px;align-items:center">
      <b style="font:600 19px var(--font-num)">40.228</b><div style="flex:1;border-top:var(--hair)"></div>
    </div>
    <div style="margin-left:38px;border-left:var(--rule);padding:8px 0 10px 49px">
      <div style="display:flex;justify-content:space-between"><b style="font-size:18px">Isarbau ↘ Büro</b><b style="font:600 16px var(--font-num)">19 km</b></div>
      <div style="font-size:15px;margin-top:5px">11:40 · Geschäftlich</div>
      <div style="font-size:15px;color:var(--sub);margin-top:3px">Rückfahrt vom Kunden</div>
    </div>
    <div style="display:flex;gap:13px;align-items:center">
      <b style="font:600 19px var(--font-num)">40.247</b><div style="flex:1;border-top:var(--hair)"></div>
    </div>
    <div style="display:flex;align-items:center;gap:13px;background:var(--ac2);margin:8px 0;padding:12px 10px;border-left:var(--rule)">
      <b style="font:700 20px var(--font-num)">+6 km</b>
      <div style="flex:1"><b style="font-size:17px">Strecke fehlt</b><div style="font-size:14px">Lücke prüfen ›</div></div>
    </div>
    <div style="display:flex;gap:13px;align-items:center">
      <b style="font:600 19px var(--font-num)">40.253</b><div style="flex:1;border-top:var(--hair)"></div>
    </div>
    <div style="margin-left:38px;border-left:var(--rule);padding:8px 0 10px 49px">
      <div style="display:flex;justify-content:space-between"><b style="font-size:18px">Büro ↘ Pasing</b><b style="font:600 16px var(--font-num)">9 km</b></div>
      <div style="font-size:15px;margin-top:4px">18:05 · Arbeitsweg</div>
    </div>
    <div style="display:flex;gap:13px;align-items:center">
      <b style="font:600 19px var(--font-num)">40.262</b><div style="flex:1;border-top:var(--hair)"></div>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:16px;color:var(--ac);font-size:16px;font-weight:600"><span>Zum Monatsanfang</span><span>Protokoll ›</span></div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:60px;padding:0 7px 24px;background:var(--ink);color:var(--card);display:flex;align-items:center;justify-content:space-around;font-size:15px">
    <span>Eingang 2</span><b style="color:var(--ac2)">Fahrten</b><b style="font-size:34px">＋</b><span>Bericht</span><span>Mehr</span>
  </div>
</div>
```

### 4-b Doppelblatt: Eine kompakte Buchungstabelle belegt die obere Hälfte, eine separate Kontrollzeile bündelt Abweichungen und ein aufgeklappter Vorher-Nachher-Vergleich ersetzt den ausschließlich externen Änderungsanhang.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:700 32px var(--font-head)">Fahrten</b><b style="font:600 16px var(--font-num);color:var(--ac)">M WB 314 ›</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin:14px 0">
      <b style="font-size:22px">November 2026 ›</b><span style="font-size:15px;color:var(--sub)">18 Fahrten</span>
    </div>
    <div style="display:flex;justify-content:space-between;padding:12px 11px;background:var(--ac2);border-left:var(--rule);font-size:16px">
      <b>6 km ungeklärt</b><b>Prüfen →</b>
    </div>
    <div style="font:600 14px var(--font-num);margin-top:20px">MO · 16.11.</div>
    <div style="display:grid;grid-template-columns:1fr 1fr 1fr;text-align:right;gap:4px;padding:9px 0;border-bottom:var(--rule);font-size:14px;color:var(--sub)">
      <span style="text-align:left">Fahrt</span><span>Tacho von</span><span>bis / km</span>
    </div>
    <div style="background:var(--tint);padding:11px 7px;border-bottom:var(--hair)">
      <div style="display:grid;grid-template-columns:1fr 1fr 1fr;align-items:center;text-align:right;font:600 16px var(--font-num)">
        <span style="text-align:left">08:10</span><span>40.210</span><span>40.228</span>
      </div>
      <div style="display:flex;justify-content:space-between;margin-top:6px;font-size:16px"><b>Büro ↘ Isarbau</b><b style="color:var(--ac)">+3 Tage</b></div>
    </div>
    <div style="padding:11px 7px;border-bottom:var(--hair)">
      <div style="display:grid;grid-template-columns:1fr 1fr 1fr;text-align:right;font:500 16px var(--font-num)">
        <span style="text-align:left">11:40</span><span>40.228</span><span>40.247</span>
      </div>
      <div style="margin-top:5px;font-size:16px">Isarbau ↘ Büro · 19 km</div>
    </div>
    <div style="padding:9px 7px;font:600 14px var(--font-num);color:var(--warn);border-bottom:var(--hair)">40.247 → 40.253 · 6 km fehlen</div>
    <div style="padding:11px 7px">
      <div style="display:grid;grid-template-columns:1fr 1fr 1fr;text-align:right;font:500 16px var(--font-num)">
        <span style="text-align:left">18:05</span><span>40.253</span><span>40.262</span>
      </div>
      <div style="margin-top:5px;font-size:16px">Büro ↘ Pasing · 9 km</div>
    </div>
  </div>
  <div style="position:absolute;bottom:84px;left:0;right:0;background:var(--card);border-top:var(--rule);padding:15px 20px 20px">
    <div style="display:flex;justify-content:space-between;align-items:center"><b style="font-size:21px">Änderungsverlauf</b><b style="color:var(--ac);font-size:19px">×</b></div>
    <div style="font:500 14px var(--font-num);color:var(--sub);margin-top:7px">19.11. · 10:14 · +3 Tage</div>
    <div style="display:grid;grid-template-columns:69px 1fr;gap:8px;margin-top:13px;font-size:16px;line-height:1.35">
      <span style="color:var(--sub)">Vorher</span><span>Kundentermin</span>
      <span style="color:var(--sub)">Danach</span><b>Bauabnahme Halle 2</b>
    </div>
    <div style="border-top:var(--hair);padding-top:11px;margin-top:13px;font-size:16px;color:var(--ac);font-weight:600">Vollständigen Eintrag öffnen →</div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:60px;padding:0 7px 24px;background:var(--ink);color:var(--card);display:flex;align-items:center;justify-content:space-around;font-size:15px">
    <span>Eingang 2</span><b style="color:var(--ac2)">Fahrten</b><b style="font-size:34px">＋</b><span>Bericht</span><span>Mehr</span>
  </div>
</div>
```

### 5-a Drucktisch: Eine unmittelbar sichtbare Dokumentvorschau ersetzt den Erstellungsassistenten, Zeitraum und Fahrzeug stehen darüber und zwei direkte Exportflächen führen vor der Jahresauswertung zum Teilen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 33px var(--font-head)">Bericht</b><b style="font-size:16px;color:var(--ac)">Optionen ›</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;border-top:var(--rule);padding:14px 0;margin-top:12px">
      <b style="font-size:20px">Oktober 2026 ›</b><b style="font:600 16px var(--font-num);color:var(--ac)">M WB 314 ›</b>
    </div>
    <div style="background:var(--card);border:var(--hair);padding:15px 16px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:19px">Fahrtenbuch</b><span style="font:500 13px var(--font-num)">01 / 03</span>
      </div>
      <div style="font-size:14px;margin-top:4px">01.–31.10.2026 · Škoda Octavia</div>
      <div style="border-top:var(--rule);padding:10px 0;margin-top:10px;display:flex;justify-content:space-between;font:500 15px var(--font-num)">
        <span>39.840 → 40.200</span><b>360 km</b>
      </div>
      <div style="display:grid;grid-template-columns:1fr auto;gap:5px;font-size:15px">
        <span>Geschäftlich</span><b style="font-family:var(--font-num)">246 km</b>
        <span>Privat</span><b style="font-family:var(--font-num)">84 km</b>
        <span>Arbeitsweg</span><b style="font-family:var(--font-num)">30 km</b>
      </div>
      <div style="display:flex;justify-content:space-between;border-top:var(--hair);margin-top:10px;padding-top:10px;font-size:14px">
        <span>12 Fahrten · 1 Korrektur</span><b style="color:var(--ac)">Vorschau ›</b>
      </div>
    </div>
    <div style="display:flex;gap:9px;margin-top:13px;font-size:17px;font-weight:600">
      <div style="background:var(--ac);color:var(--onac);border-radius:var(--radius);flex:6;text-align:center;padding:16px 4px">PDF teilen</div>
      <div style="background:var(--card);color:var(--ac);border:var(--hair);border-radius:var(--radius);flex:4;text-align:center;padding:16px 4px">CSV teilen</div>
    </div>
    <div style="font-size:14px;color:var(--sub);margin-top:9px">Inklusive Änderungsprotokoll.</div>
    <div style="border-top:var(--rule);margin-top:20px;padding-top:13px;display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:21px">Jahr 2026 ›</b><b style="font:600 18px var(--font-num)">9.600 km</b>
    </div>
    <div style="display:flex;height:19px;margin-top:12px">
      <div style="width:62.5%;background:var(--ac)"></div><div style="width:25%;background:var(--ink)"></div><div style="width:12.5%;background:var(--ac2)"></div>
    </div>
    <div style="display:grid;grid-template-columns:1fr auto;gap:5px;margin-top:11px;font-size:15px">
      <b style="color:var(--ac)">Geschäftlich</b><span style="font-family:var(--font-num)">6.000 km</span>
      <b>Privat</b><span style="font-family:var(--font-num)">2.400 km</span>
      <span>Arbeitsweg</span><span style="font-family:var(--font-num)">1.200 km</span>
    </div>
    <div style="border-top:var(--hair);margin-top:14px;padding-top:13px">
      <div style="display:flex;justify-content:space-between;font-size:18px;color:var(--ac);font-weight:600"><span>Mit der 1-%-Regel vergleichen</span><span>›</span></div>
      <div style="font-size:14px;color:var(--sub);margin-top:5px">Deutschland · Kosten und Listenpreis ergänzen</div>
    </div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:60px;padding:0 7px 24px;background:var(--ink);color:var(--card);display:flex;align-items:center;justify-content:space-around;font-size:15px">
    <span>Eingang 2</span><span>Fahrten</span><b style="font-size:34px">＋</b><b style="color:var(--ac2)">Bericht</b><span>Mehr</span>
  </div>
</div>
```

### 5-b Jahresabrechnung: Eine horizontale Zeitraumsauswahl, ein kompakter Exportstreifen und ein unmittelbar lesbarer Vergleich zweier Jahreswerte ersetzen den mehrstufigen Dokumentdialog.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 21px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 32px var(--font-head)">Bericht</b><b style="font:600 16px var(--font-num);color:var(--ac)">M WB 314 ›</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;gap:8px;margin-top:17px;border-bottom:var(--rule);font-size:16px">
      <span style="padding:12px 7px">Monat</span><b style="background:var(--ink);color:var(--card);padding:12px 19px">Jahr 2025</b><span style="padding:12px 5px">Zeitraum ›</span>
    </div>
    <div style="background:var(--card);padding:15px;margin-top:12px">
      <div style="display:flex;justify-content:space-between;align-items:center"><b style="font-size:18px">01.01.–31.12.2025</b><b style="color:var(--ac);font-size:16px">Vorschau ›</b></div>
      <div style="font-size:15px;color:var(--sub);margin-top:7px">312 Fahrten · 4 Änderungen · 28 Seiten</div>
      <div style="display:flex;align-items:center;margin-top:13px;gap:16px">
        <b style="background:var(--ac);color:var(--onac);padding:13px 19px;border-radius:var(--radius);font-size:17px">PDF teilen</b>
        <b style="color:var(--ac);font-size:17px">CSV teilen →</b>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:21px">
      <b style="font-size:21px">Fahrleistung</b><b style="font:600 20px var(--font-num)">10.000 km</b>
    </div>
    <div style="display:flex;justify-content:space-between;font-size:15px;margin-top:12px"><b>Geschäftlich</b><span style="font-family:var(--font-num)">7.500 km · 75 %</span></div>
    <div style="height:12px;background:var(--line);margin-top:5px"><div style="height:100%;width:75%;background:var(--ac)"></div></div>
    <div style="display:flex;justify-content:space-between;font-size:15px;margin-top:11px"><b>Privat</b><span style="font-family:var(--font-num)">2.500 km · 25 %</span></div>
    <div style="height:12px;background:var(--line);margin-top:5px"><div style="height:100%;width:25%;background:var(--ink)"></div></div>
    <div style="font-size:14px;color:var(--sub);margin-top:9px">Arbeitsweg: 0 km</div>
    <div style="border-top:var(--rule);margin-top:18px;padding-top:12px">
      <div style="display:flex;justify-content:space-between;align-items:baseline"><b style="font-size:21px">Privatnutzung</b><b style="font-size:15px;color:var(--ac)">Annahmen ›</b></div>
      <div style="font-size:14px;color:var(--sub);margin-top:4px">DE · Dienstwagen · Jahresmodell</div>
      <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:12px;padding-bottom:8px;border-bottom:var(--hair)">
        <span style="font-size:17px">Fahrtenbuch</span><b style="font:600 22px var(--font-num);color:var(--ac)">2.400 €</b>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:9px">
        <span style="font-size:17px">1-%-Regel</span><b style="font:600 22px var(--font-num)">3.600 €</b>
      </div>
      <div style="font-size:14px;background:var(--tint);padding:10px 11px;line-height:1.35;margin-top:11px">Geldwerter Vorteil, nicht Steuerersparnis. Vereinfachte Beispielrechnung.</div>
    </div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:60px;padding:0 7px 24px;background:var(--ink);color:var(--card);display:flex;align-items:center;justify-content:space-around;font-size:15px">
    <span>Eingang 2</span><span>Fahrten</span><b style="font-size:34px">＋</b><b style="color:var(--ac2)">Bericht</b><span>Mehr</span>
  </div>
</div>
```

**Zur Rechnung in 5-b:** Fiktiver deutscher Arbeitnehmer-Dienstwagen, konventioneller Antrieb, volles Nutzungsjahr, keine Fahrten zur ersten Tätigkeitsstätte, vereinfachend 9.600 € berücksichtigungsfähige Jahreskosten und 30.000 € Bruttolistenpreis. Rechenweg: 25 % × 9.600 € = 2.400 € gegenüber 12 × 1 % × 30.000 € = 3.600 €. Die Arithmetik ist sicher; die steuerliche Anwendbarkeit im Einzelfall ist hier nicht geprüft. Kein Übertragen dieses Vergleichs auf Österreich.

### 6-a Sachregister: Ein typografisches Inhaltsverzeichnis mit drei nummerierten Funktionsgruppen, rechtsstehenden Istwerten und einer eigenständigen lokalen Datenzeile ersetzt die kontozentrierte Einstellungsstruktur.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 21px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 35px var(--font-head)">Mehr</b><span style="font-size:15px;color:var(--sub)">Ohne Konto</span>
    </div>
    <div style="display:flex;gap:13px;align-items:baseline;padding:11px 0 8px;border-top:var(--rule);margin-top:19px">
      <b style="font:600 15px var(--font-num);color:var(--ac)">01</b><b style="font-size:21px">Grunddaten</b>
    </div>
    <div style="background:var(--card);padding:0 13px;font-size:17px">
      <div style="display:flex;justify-content:space-between;padding:12px 0;border-bottom:var(--hair)"><span>Fahrzeuge</span><b style="font:500 16px var(--font-num)">M WB 314 ›</b></div>
      <div style="display:flex;justify-content:space-between;padding:12px 0;border-bottom:var(--hair)"><span>Gespeicherte Orte</span><b style="color:var(--ac)">8 ›</b></div>
      <div style="display:flex;justify-content:space-between;padding:12px 0"><span>Arbeitszeiten</span><span style="color:var(--sub)">Mo–Fr ›</span></div>
    </div>
    <div style="display:flex;gap:13px;align-items:baseline;padding:13px 0 8px;border-top:var(--rule);margin-top:15px">
      <b style="font:600 15px var(--font-num);color:var(--ac)">02</b><b style="font-size:21px">Aufzeichnung</b>
    </div>
    <div style="font-size:17px">
      <div style="display:flex;justify-content:space-between;padding:11px 0;border-bottom:var(--hair)"><span>Auto-Erfassung</span><b style="color:var(--ok)">An ›</b></div>
      <div style="display:flex;justify-content:space-between;padding:11px 0;border-bottom:var(--hair)"><span>Erinnerungen</span><span style="color:var(--sub)">18:00 Uhr ›</span></div>
      <div style="display:flex;justify-content:space-between;padding:11px 0"><span>Berichtsoptionen</span><b style="color:var(--ac)">›</b></div>
    </div>
    <div style="display:flex;gap:13px;align-items:baseline;padding:12px 0 8px;border-top:var(--rule);margin-top:12px">
      <b style="font:600 15px var(--font-num);color:var(--ac)">03</b><b style="font-size:21px">App und Daten</b>
    </div>
    <div style="font-size:17px">
      <div style="display:flex;justify-content:space-between;padding:10px 0;border-bottom:var(--hair)"><span>Sprache</span><span style="color:var(--sub)">Deutsch ›</span></div>
      <div style="display:flex;justify-content:space-between;padding:10px 0;border-bottom:var(--hair)"><span>Sicherung</span><b style="color:var(--ac)">Datei erstellen ›</b></div>
      <div style="display:flex;justify-content:space-between;padding:10px 0;border-bottom:var(--hair)"><span>Abo verwalten</span><b>Gratis ›</b></div>
      <div style="display:flex;justify-content:space-between;padding:10px 0"><span>Datenschutz</span><b style="color:var(--ac)">›</b></div>
    </div>
    <div style="font-size:14px;color:var(--sub);border-top:var(--hair);padding-top:11px">Dein Fahrtenbuch wird auf diesem iPhone geführt.</div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:60px;padding:0 7px 24px;background:var(--ink);color:var(--card);display:flex;align-items:center;justify-content:space-around;font-size:15px">
    <span>Eingang 2</span><span>Fahrten</span><b style="font-size:34px">＋</b><span>Bericht</span><b style="color:var(--ac2)">Mehr</b>
  </div>
</div>
```

### 6-b Betriebszustand: Der tatsächliche Erfassungsstatus steht anstelle eines Profils im Vordergrund, häufige Einstellungen bilden eine Arbeitsgruppe und die Sicherung erhält eine eigene deutlich hervorgehobene Handlung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 21px 0">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <b style="font:700 34px var(--font-head)">Mehr</b><b style="font:500 15px var(--font-num)">M WB 314</b>
    </div>
    <div style="border-top:var(--rule);margin-top:15px;padding-top:14px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <b style="font-size:21px">Auto-Erfassung</b>
        <b style="font:600 15px var(--font-num);background:var(--ac2);padding:6px 10px">AN</b>
      </div>
      <div style="font-size:15px;line-height:1.35;margin-top:7px">Standort und Bewegung freigegeben.</div>
      <div style="font-size:16px;font-weight:600;color:var(--ac);margin-top:9px">Erfassung prüfen oder ausschalten ›</div>
    </div>
    <div style="margin-top:19px;background:var(--card);padding:0 14px;font-size:17px">
      <div style="display:flex;justify-content:space-between;padding:13px 0;border-bottom:var(--hair)"><b>Fahrzeuge</b><span style="color:var(--sub)">1 Fahrzeug ›</span></div>
      <div style="display:flex;justify-content:space-between;padding:13px 0;border-bottom:var(--hair)"><b>Orte</b><span style="color:var(--sub)">8 gespeichert ›</span></div>
      <div style="display:flex;justify-content:space-between;padding:13px 0;border-bottom:var(--hair)"><b>Arbeitszeiten</b><span style="color:var(--sub)">Mo–Fr ›</span></div>
      <div style="display:flex;justify-content:space-between;padding:13px 0"><b>Erinnerungen</b><span style="color:var(--sub)">18:00 Uhr ›</span></div>
    </div>
    <div style="margin-top:18px;border-top:var(--rule);padding-top:12px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:21px">Lokale Sicherung</b><span style="font-size:14px;color:var(--sub)">02.12.2026</span>
      </div>
      <div style="font-size:15px;line-height:1.35;margin-top:5px">Kein Wegbuch-Konto. Sichere deine Daten vor einem Gerätewechsel.</div>
      <div style="background:var(--tint);color:var(--ac);padding:13px;margin-top:10px;font-size:17px;font-weight:600;display:flex;justify-content:space-between;border-radius:var(--radius)"><span>Sicherungsdatei erstellen</span><span>→</span></div>
    </div>
    <div style="margin-top:16px;border-top:var(--hair);font-size:17px">
      <div style="padding:11px 0;display:flex;justify-content:space-between;border-bottom:var(--hair)"><span>Sprache</span><b>Deutsch ›</b></div>
      <div style="padding:11px 0;display:flex;justify-content:space-between;border-bottom:var(--hair)"><span>Abo und Gratisumfang</span><b style="color:var(--ac)">Gratis ›</b></div>
      <div style="padding:11px 0;display:flex;justify-content:space-between"><span>Datenschutz</span><b style="color:var(--ac)">›</b></div>
    </div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:60px;padding:0 7px 24px;background:var(--ink);color:var(--card);display:flex;align-items:center;justify-content:space-around;font-size:15px">
    <span>Eingang 2</span><span>Fahrten</span><b style="font-size:34px">＋</b><span>Bericht</span><b style="color:var(--ac2)">Mehr</b>
  </div>
</div>
```

### 7-a Erstes Blatt: Ein einziger Fahrzeugbeleg ersetzt die kontobasierte Einrichtung, der Anfangskilometerstand erhält die größte Eingabefläche und eine unmittelbar verfügbare Abschlussaktion trennt Einrichtung von Berechtigungen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:57px 23px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:600 16px var(--font-num);letter-spacing:1px">WEGBUCH</b><b style="font-size:16px;color:var(--ac)">Deutsch ›</b>
    </div>
    <div style="font:700 37px/1.05 var(--font-head);margin-top:28px">Dein erstes<br>Fahrzeug</div>
    <div style="font-size:18px;line-height:1.4;margin-top:15px">Kennzeichen und Tacho ablesen. Damit beginnt dein Fahrtenbuch.</div>
    <div style="border-top:var(--rule);margin-top:25px;padding-top:15px">
      <div style="display:flex;justify-content:space-between;align-items:center;font-size:17px">
        <span>Land des Fahrtenbuchs</span><b style="color:var(--ac)">Deutschland ›</b>
      </div>
      <div style="font-size:16px;font-weight:600;margin-top:23px">Kennzeichen</div>
      <div style="background:var(--card);border:var(--hair);border-radius:var(--radius);padding:15px;margin-top:7px;font:600 26px var(--font-num);letter-spacing:2px">M WB 314</div>
      <div style="font-size:16px;font-weight:600;margin-top:22px">Aktueller Kilometerstand</div>
      <div style="display:flex;justify-content:space-between;align-items:baseline;background:var(--card);border-bottom:var(--rule);padding:15px;margin-top:7px">
        <b style="font:600 35px var(--font-num)">40.486</b>
        <span style="font-size:20px;color:var(--sub)">km</span>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;margin-top:12px;font-size:15px">
        <span style="color:var(--sub)">Stand vom 14.12.2026</span><b style="color:var(--ac)">Ändern</b>
      </div>
      <div style="font-size:16px;font-weight:600;color:var(--ac);padding-top:20px">＋ Fahrzeugname ergänzen</div>
    </div>
    <div style="border-top:var(--hair);margin-top:24px;padding-top:14px;font-size:15px;line-height:1.4;color:var(--sub)">Der Kilometerstand ist dein Anfangswert. Spätere Korrekturen bleiben im Verlauf sichtbar.</div>
  </div>
  <div style="position:absolute;bottom:40px;left:23px;right:23px">
    <div style="font-size:15px;line-height:1.4;margin-bottom:13px"><b>Ohne Konto.</b> Deine Einträge liegen auf diesem iPhone.</div>
    <div style="display:flex;justify-content:space-between;align-items:center;background:var(--ac);color:var(--onac);padding:18px;border-radius:var(--radius);font-size:19px;font-weight:600"><span>Fahrzeug anlegen</span><span>→</span></div>
    <div style="font-size:14px;color:var(--sub);margin-top:12px">Auto-Erfassung kannst du danach einschalten.</div>
  </div>
</div>
```

### 7-b Nullpunkt: Ein typografisches Tachoinstrument eröffnet die Einrichtung, die Kennzeichenzeile folgt als zweiter Schritt im selben Bildschirm und ein zusammengefasster Startbeleg bildet den Abschluss.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--card);padding:55px 22px 25px">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:600 15px var(--font-num);letter-spacing:1px">WEGBUCH</b><span style="font-size:16px">Deutsch ›</span>
    </div>
    <div style="font:700 33px/1.15 var(--font-head);margin-top:25px">Wo beginnt<br>dein Fahrtenbuch?</div>
    <div style="font-size:16px;margin-top:17px">Aktueller Kilometerstand</div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;border-bottom:var(--hair);padding:9px 0">
      <b style="font:600 44px var(--font-num);color:var(--ac2)">40.486</b><b style="font-size:23px">km</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:15px;margin-top:13px">
      <span>14.12.2026 · 09:12</span><b style="color:var(--ac2)">Stand ändern ›</b>
    </div>
  </div>
  <div style="padding:23px 22px">
    <div style="font:700 25px var(--font-head)">Welches Fahrzeug?</div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:17px;font-size:16px">
      <b>Kennzeichen</b><b style="color:var(--ac)">Deutschland ›</b>
    </div>
    <div style="padding:14px 15px;border:var(--hair);background:var(--card);font:600 27px var(--font-num);letter-spacing:2px;margin-top:8px;border-radius:var(--radius)">M WB 314</div>
    <div style="margin-top:14px;padding:12px 0;border-bottom:var(--hair);display:flex;justify-content:space-between;align-items:center;font-size:17px">
      <span>Fahrzeugname</span><span style="color:var(--sub)">Optional ›</span>
    </div>
    <div style="margin-top:22px;display:flex;gap:13px;align-items:flex-start">
      <b style="background:var(--ac2);border-left:var(--rule);padding:7px 9px;font:600 15px var(--font-num)">START</b>
      <div style="font-size:16px;line-height:1.4">Erster Eintrag für <b>M WB 314</b> bei <b>40.486 km</b>. Diesen Wert bitte am Tacho prüfen.</div>
    </div>
  </div>
  <div style="position:absolute;bottom:40px;left:22px;right:22px">
    <div style="border-top:var(--rule);padding-top:14px;margin-bottom:15px;font-size:16px;line-height:1.4">Kein Konto erforderlich. Standortzugriff erst bei Einrichtung der Auto-Erfassung.</div>
    <div style="background:var(--ac);color:var(--onac);text-align:center;border-radius:var(--radius);padding:18px;font-size:19px;font-weight:600">Fahrtenbuch beginnen</div>
  </div>
</div>
```

## 3. Empfehlung je Bildschirm

### Bewertungsmaßstab

**Wichtige Lücke im Auftrag:** Die Gewichte A–F stehen fest, die inhaltliche Definition der sechs Kriterien fehlt. Ich verwende deshalb folgende ausdrücklich eigene Arbeitsdefinition. Ohne die fehlende Bewertungsmatrix wäre eine Behauptung, exakt nach euren Kriterien bewertet zu haben, unseriös.

| Kriterium | Gewicht | Arbeitsdefinition |
|---|---:|---|
| **A** | 25 % | Aufgabenverständnis: Ist die wichtigste Handlung unmittelbar verständlich? |
| **B** | 20 % | Bedienungsaufwand: Wie direkt gelingt die Kernaufgabe, auch bei täglicher Wiederholung? |
| **C** | 15 % | Lesbarkeit: Hierarchie, Kontrast, Erfassbarkeit draußen und im stehenden Fahrzeug |
| **D** | 10 % | Eigenständigkeit: erkennbare Produktidentität und struktureller Abstand zum beschriebenen Marktführer |
| **E** | 20 % | Fehlervermeidung und Vertrauen: Datenqualität, Nachvollziehbarkeit, keine irreführenden Aussagen |
| **F** | 10 % | Robustheit: lange Übersetzungen, größere Schrift, unterschiedliche Datenmengen und technische Umsetzbarkeit |

Bewertung von 1 bis 5. Sämtliche Einzelnoten sind **Designerschätzungen**, keine Nutzertestresultate. Die gewichteten Summen sind daraus berechnet.

### 3.1 Gesamtbewertung aller Varianten

| Bildschirm | Variante | A | B | C | D | E | F | /100 |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Eingang | **1-a** | 5 | 5 | 4 | 5 | 5 | 4 | **95** |
| | 1-b | 4 | 4 | 5 | 5 | 4 | 4 | 85 |
| Einordnen | **2-a** | 5 | 5 | 4 | 4 | 5 | 4 | **93** |
| | 2-b | 4 | 4 | 5 | 5 | 4 | 5 | 87 |
| Plus-Menü | **3-a** | 5 | 5 | 5 | 4 | 4 | 5 | **94** |
| | 3-b | 4 | 4 | 5 | 5 | 5 | 4 | 89 |
| Fahrten | **4-a** | 5 | 4 | 4 | 5 | 5 | 4 | **91** |
| | 4-b | 4 | 4 | 4 | 4 | 5 | 4 | 84 |
| Bericht | **5-a** | 5 | 5 | 4 | 4 | 5 | 4 | **93** |
| | 5-b | 4 | 5 | 4 | 5 | 4 | 3 | 84 |
| Mehr | 6-a | 4 | 4 | 4 | 4 | 4 | 5 | 82 |
| | **6-b** | 5 | 5 | 4 | 4 | 5 | 4 | **93** |
| Ersteinrichtung | **7-a** | 5 | 5 | 5 | 4 | 5 | 4 | **96** |
| | 7-b | 4 | 5 | 5 | 5 | 4 | 4 | 89 |

### 3.2 Einzelentscheidungen

#### 1. Eingang → a — Fristenregister

| Kriterium | Urteil |
|---|---|
| A | Der Nutzer sieht sofort, was offen ist und welche Fahrt zuerst behandelt werden muss. |
| B | Ein Wisch bleibt möglich, gleichzeitig sind mehrere Vorschläge vor einer Sammelbestätigung vergleichbar. |
| C | Die gelbe Fristfahne ist schneller zu erfassen als ein ausschließlich numerischer Fristwert. Variante b ist bei genau einer Fahrt stärker. |
| D | Fristfahne, Streckenbruch und Gruppierung nach Fälligkeit bilden bereits eine eigene Startseitenidentität. |
| E | Die Zuordnung ist vor dem Bestätigen sichtbar. Das ist wichtiger als eine besonders spektakuläre Einzelansicht. |
| F | Vertikale Gruppen vertragen mehr Fahrten, wechselnde Datumsformate und längere Ortsnamen. |

**Strenge Entscheidung:** Kein permanenter großer Auto-Erfassungsschalter auf dem Start. Ein deaktivierter oder gestörter Erfassungszustand muss allerdings unmittelbar sichtbar sein. „Erfassung an“ darf nicht mit „Erfassung funktioniert zuverlässig“ verwechselt werden.

Beim Wischen muss eine nicht farbabhängige Rückmeldung erscheinen. Zusätzlich eine unmittelbar erreichbare Rückgängig-Aktion; bereits verbindlich gespeicherte Änderungen müssen nachvollziehbar bleiben.

#### 2. Einordnen → a — Buchungsbeleg

| Kriterium | Urteil |
|---|---|
| A | Die drei Fahrtarten sind gleichberechtigt sichtbar. Niemand muss erst die vorgeschlagene Aussage gedanklich korrigieren. |
| B | Ein falscher Vorschlag lässt sich direkt ändern; das Formular ist bereits ausgefüllt. |
| C | Die klare Trennung zwischen Feldname und Inhalt funktioniert besser als ein langer Fließtext. |
| D | Der Belegcharakter ist eigenständig, wenn auch weniger markant als der violette Kopf von b. |
| E | Fehlende oder falsche Angaben lassen sich gezielt vor dem Speichern auffinden. |
| F | Die Dreifachauswahl ist die Schwachstelle. Bei langen Übersetzungen auf mehrzeilige oder vertikale Auswahl wechseln. |

**Strenge Entscheidung:** Nicht bei jeder Fahrt alle Felder erzwingen. Privat, Arbeitsweg und geschäftliche Nutzung benötigen unterschiedliche Eingabelogik. Die sichtbaren Pflichtfelder folgen hier dem vorgegebenen Soll, nicht einer abschließend verifizierten länderübergreifenden Rechtsprüfung.

Ein gespeicherter Kundenort ist außerdem kein Beweis für den konkreten Reisezweck. „Bauabnahme“ darf vorgeschlagen, aber nicht erfunden werden.

#### 3. Plus-Menü → a — Werkzeugfach

| Kriterium | Urteil |
|---|---|
| A | Die drei Werkzeuge sind klar voneinander getrennt. |
| B | Die letzte Strecke spart Eingaben; Zahl und Foto sind direkt erreichbar. |
| C | Der letzte bestätigte Tachostand ist groß genug, um ihn mit dem Fahrzeug abzugleichen. |
| D | Unterschiedlich gewichtete Aktionen statt eines generischen Menüs mit drei identischen Zeilen. |
| E | Die aktive Aufzeichnung ist in b deutlich besser gelöst. |
| F | Neue Erfassungsmethoden lassen sich ergänzen, ohne das gesamte Menü neu zu bauen. |

**Strenge Entscheidung:** Hier wäre ein ausschließliches Entweder-oder fachlich falsch. **3-a ist der Ruhezustand, 3-b der Betriebszustand.** Sobald eine manuelle Fahrt läuft, muss die Funktion zum Beenden Vorrang bekommen.

Für Testversion 1 die Fotoaktion vollständig entfernen, solange die Funktion nicht verfügbar ist. Keine ausgegrauten Zukunftsversprechen.

#### 4. Fahrten → a — Kilometernaht

| Kriterium | Urteil |
|---|---|
| A | Ein Fahrtenbuch ist mehr als ein Aktivitätenfeed. Die Kilometerkette zeigt unmittelbar die eigentliche Buchungslogik. |
| B | Eine fehlende Strecke lässt sich an ihrer tatsächlichen Position untersuchen. |
| C | Die gemeinsame Tachospalte hilft beim vertikalen Vergleich. Für fünf- und sechsstellige Kilometerstände muss ausreichend Breite reserviert bleiben. |
| D | Die Kilometernaht ist aus meiner Sicht das stärkste eigenständige Gestaltungselement aller 14 Entwürfe. |
| E | Abweichungen und Änderungen werden nicht hinter einem Export versteckt. |
| F | Die Spalte bleibt stabil; Ortsnamen und Zwecke dürfen darunter umbrechen. |

**Strenge Entscheidung:** Diese Ansicht ist ein stärkeres Verkaufsargument als der Steuervergleich.

Aber: Die App muss zwischen **abgelesenem, berechnetem und nachträglich korrigiertem Tachostand** unterscheiden. Das darf nicht im Detailbildschirm verschwinden. Eine Differenz kann aus einer fehlenden Fahrt, einem fehlerhaften Stand oder einer ungenauen Erfassung entstehen. Deshalb im echten Produkt besser „6 km ungeklärt“ als eine vorschnelle Tatsachenbehauptung.

Den Vorher-Nachher-Bereich von 4-b würde ich als aufgeklapptes Detail in 4-a übernehmen.

#### 5. Bericht → a — Drucktisch

| Kriterium | Urteil |
|---|---|
| A | Der Bericht ist bereits da. Der Nutzer muss ihn nicht erst über einen Assistenten erzeugen. |
| B | Reiter, Zeitraum, Teilen entspricht bei passenden Voreinstellungen dem angestrebten kurzen Ablauf. |
| C | Die Vorschau zeigt die wichtigsten Zahlen ohne winzige Abbildung einer vollständigen DIN-A4-Seite. |
| D | Dokument und Export stehen vor dem Diagramm. Das unterscheidet die Seite von einem gewöhnlichen Statistik-Dashboard. |
| E | Der Steuervergleich verdrängt keine fehlenden Fahrten, ungeklärten Differenzen oder Exporthinweise. |
| F | Neue Berichtsoptionen können hinter „Optionen“ ergänzt werden; das Hauptlayout bleibt stabil. |

**Strenge Entscheidung:** PDF ist das Produktversprechen. Der Steuervergleich ist ein Zusatznutzen, kein gleichrangiger Hauptzweck.

Drei verbindliche Produktentscheidungen:

1. **Keine veraltete Vorschau:** Wird eine Fahrt geändert, darf der nächste Export nicht unbeabsichtigt den alten Stand enthalten.
2. **Keine stille Gratisbegrenzung:** Wenn beispielsweise 23 Fahrten erfasst wurden, dürfen niemals unbemerkt nur 15 Fahrten im Dokument erscheinen. Den Umfang vor dem Export eindeutig erklären.
3. **Keine pauschale Steuerersparnis:** Geldwerter Vorteil, Betriebsausgaben und tatsächlich zu zahlende Steuer sind nicht dasselbe. Deutschland und Österreich benötigen getrennte fachliche Modelle.

#### 6. Mehr → b — Betriebszustand

| Kriterium | Urteil |
|---|---|
| A | Die wichtigste betriebliche Frage wird zuerst beantwortet: Kann die App meine Fahrten erfassen? |
| B | Fahrzeuge, Orte, Arbeitszeiten und Erinnerungen sind unmittelbar erreichbar. |
| C | Auf einen kleinteiligen Symbolkatalog wird verzichtet; Zustände und Bezeichnungen bleiben lesbar. |
| D | Die Seite wirkt wie eine Betriebsverwaltung und nicht wie ein umgestaltetes Benutzerkonto. |
| E | Die lokale Datensicherung erhält das Gewicht, das sie bei einer App ohne eigenes Konto benötigt. |
| F | Die zusätzlichen Erklärungstexte brauchen bei Übersetzungen mehr Platz; vertikales Scrollen ist erforderlich. |

**Strenge Entscheidung:** „Alles bleibt auf dem iPhone“ ist nur dann überzeugend, wenn Geräteverlust, Gerätewechsel, Wiederherstellung und Export verstanden werden.

Eine manuelle Sicherungsdatei muss auch **wieder eingelesen** werden können. Sonst verkauft die Oberfläche eine Sicherheit, die das Produkt nicht liefert. Die Datenschutztexte müssen zudem korrekt zwischen lokaler Verarbeitung, selbst ausgelöstem Teilen, Sicherungsziel und etwaigen Betriebssystem-Backups unterscheiden.

Das Abo gehört sichtbar hierher, aber nicht als dauernde Werbefläche über den sicherheitsrelevanten Einstellungen.

#### 7. Ersteinrichtung → a — Erstes Blatt

| Kriterium | Urteil |
|---|---|
| A | Man erkennt unmittelbar, welche zwei wesentlichen Angaben benötigt werden. |
| B | Kein Konto, kein vorgelagerter Funktionsrundgang und keine unnötige Fahrzeugkonfiguration. |
| C | Kennzeichen und Kilometerstand haben ausreichend große, unterschiedlich gewichtete Eingabeflächen. |
| D | Die Beleggestaltung passt zum späteren Fahrtenbuch. Variante b ist optisch auffälliger, aber nicht verständlicher. |
| E | Der Nutzer versteht die Bedeutung des Anfangsstands, bevor er ihn speichert. |
| F | Eingaben lassen sich untereinander umbrechen; die vollständige Ansicht muss mit eingeblendeter Tastatur scrollbar bleiben. |

**Strenge Entscheidung:** Keine vier Berechtigungsdialoge vor dem ersten erkennbaren Nutzen. Erst Fahrzeug anlegen, anschließend Auto-Erfassung verständlich und mit einer manuellen Alternative anbieten.

Den Kilometerstand nicht ungeprüft vorbelegen. Die Beispielwerte in den Entwürfen zeigen den ausgefüllten Zustand, nicht die tatsächlichen Standardwerte einer Erstinstallation.

### 3.3 Endgültige Auswahl

| Bildschirm | Bauen | Gezielt aus der zweiten Variante übernehmen |
|---|---|---|
| Eingang | **1-a** | Fristlineal bei einer einzelnen dringenden Fahrt |
| Einordnen | **2-a** | Deutliche Feldnavigation und Prüfgedanke aus 2-b |
| Plus-Menü | **3-a** | 3-b vollständig als Zustand einer laufenden Fahrt |
| Fahrten | **4-a** | Aufklappbarer Vorher-Nachher-Vergleich |
| Bericht | **5-a** | Zwei getrennte Vergleichswerte aus 5-b erst in der späteren Rechneransicht |
| Mehr | **6-b** | Berichtsoptionen aus 6-a ergänzen |
| Ersteinrichtung | **7-a** | Explizite Zusammenfassung des Anfangsstands aus 7-b |

**Mein Gesamturteil:** Wegbuch sollte nicht versuchen, die hübschere Version einer automatischen Fahrtenliste zu sein. Es sollte wie ein außergewöhnlich gut bedienbares, nachvollziehbares Buch aussehen. Die Fristfahne löst das tägliche Problem, die Kilometernaht das monatliche und die sichtbare Änderungshistorie das Vertrauensproblem.

Diese drei Eigenschaften würde ich gestalterisch und technisch vor dem Steuervergleich, dem Tacho-Foto und weiteren Komfortfunktionen absichern. Sie ergeben zusammen eine deutlich überzeugendere Produktidentität als der bloße Anspruch, günstiger als der Marktführer zu sein.
