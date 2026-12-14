# Gegenlesen: frage-design-wegbuch-entwurf-1

Stand: 2026-12-14 18:44 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-wegbuch-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-wegbuch-soll.md · geschätzte Kosten: 1.00 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil: Streckensatz

**Inspiration:** Die typografische Ordnung eines gedruckten Fahrtennachweises trifft auf die weithin lesbaren Fristmarkierungen und Kilometeranzeigen eines Rallye-Roadbooks.

**Schriftpaar:** IBM Plex Sans (400, 500, 600, 700) für die Bedienung und IBM Plex Mono (400, 500, 600) für Kilometerstände, Fristen, Kennzeichen und Protokolle. Beide über Google Fonts erhältlich; für die App würde ich sie lokal mitliefern.

**Kennzeichnung der Aussagen:**

- **[S] Sicher:** ergibt sich unmittelbar aus dem Auftrag oder ist rechnerisch nachvollziehbar.
- **[G] Gedächtniswissen:** fachliche Einschätzung ohne aktuelle externe Überprüfung.
- **[E] Entwurfsentscheidung oder Schätzung:** einschließlich der späteren Bewertung.

**[S] Grenze des Vergleichs:** Der tatsächliche visuelle Aufbau von Driversnote ist nicht dokumentiert. Ich unterscheide deshalb je Entwurf mindestens drei strukturelle Merkmale gegenüber dem beschriebenen Aufbau. Eine nachgewiesene visuelle Unähnlichkeit kann ohne Vergleichsbilder niemand seriös bescheinigen.

### Gestaltungssystem

| Merkmal | Entscheidung |
|---|---|
| Grundfläche | Helles, leicht violett getöntes Papier statt neutralgrauer Kartenlandschaft |
| Schriftfarbe | Dunkle Aubergine statt Schwarz oder Marineblau |
| Hauptaktion | Kräftiges Violett, rechteckig, nahezu ohne Rundung |
| Frist | Signalgelb mit dunkler Schrift; zusätzliche Textangabe |
| Warnung | Dunkles Himbeerrot, niemals ausschließlich durch Farbe vermittelt |
| Zahlen | Monospace, rechtsbündig oder als eigenständige Kilometerzeile |
| Gliederung | Setzerlinien, Spalten, Einzüge und wechselnde Flächenbreiten |
| Größen | 15–17 px Fließtext, 19–24 px Zwischenüberschriften, 32–44 px Hauptwerte |
| Bedienflächen | Im Entwurf überwiegend 46–58 px hoch |
| Navigation | Durchgehende Satzleiste mit deutlich gesetztem Plus, keine schwebende Kapsel |

**Eigene Markenzeichen auf dem Start:**

1. **Fristlineal:** Sieben getrennte Abschnitte stehen für die sieben vergangenen beziehungsweise verbleibenden Tage. Der Fahrteintrag bekommt eine zeitliche Position statt eines dekorativen Fortschrittsrings.
2. **Wischweiche:** Zwei unterschiedlich breite, beschriftete Richtungsflächen unter der Strecke. Sie erklären den Wisch und dienen zugleich als antippbare Alternative.
3. **Kilometersatz:** Strecken in kräftiger Proportionalschrift, Kilometer daneben in deutlich abgesetzter Maschinenschrift. Dieses Prinzip setzt sich im Fahrtenbuch fort.

### CSS-Variablen

```css
:root {
  --bg: #F4F2F8;
  --card: #FFFFFF;
  --ink: #241B30;
  --sub: #594E65;
  --line: 1px solid #91869F;
  --hair: 1px solid #D1CADB;
  --ac: #5422A5;
  --onac: #FFFFFF;
  --ac2: #F5E64B;
  --warn: #A00D43;
  --ok: #00634F;
  --tint: #E9DFFD;
  --radius: 5px;
  --rule: 3px solid var(--ink);
  --font: "IBM Plex Sans", sans-serif;
  --font-head: "IBM Plex Sans", sans-serif;
  --font-num: "IBM Plex Mono", monospace;
}
```

**[E] Umsetzungshinweise:** Die folgenden Blöcke setzen diese Variablen und die geladenen Schriften voraus. Sie zeigen jeweils einen statischen Zustand, einschließlich einer oberen Freifläche für die iPhone-Systemanzeige. Die Ersteinrichtung hat bewusst noch keine Menüleiste.

**[G] Wichtiger Widerspruch zum Soll:** Sieben Tage sollte Wegbuch als konkret erklärte Prüf- und Erinnerungsfrist behandeln, nicht als allgemeine steuerliche Gültigkeitsgarantie. Ebenso darf „Alle bestätigen“ niemals fehlende Pflichtangaben übergehen. Eine technisch schnelle Sammelbestätigung ist kein Ersatz für eine korrekte Einordnung.

---

## 2. Vierzehn Bildschirm-Entwürfe

### 1-a Fristensatz: Ein nach Fälligkeit gesetztes Fristlineal, offene Strecken ohne Kartenrahmen und unmittelbar bedienbare Wischweichen ersetzen die Neuheitenliste mit Erfassungsschalter.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:700 34px var(--font-head)">Eingang</b>
      <span style="font:500 15px var(--font-num)">MO 14.12.26</span>
    </div>
    <div style="display:flex;align-items:center;gap:14px;margin-top:14px;border-top:var(--rule);background:var(--ac2);padding:12px">
      <b style="font:600 39px var(--font-num)">01</b>
      <div style="flex:1">
        <b style="font-size:20px">Heute fällig</b>
        <div style="font-size:15px">Fahrt vom 7. Dezember</div>
        <div style="display:flex;gap:4px;margin-top:9px;height:7px">
          <i style="flex:1;background:var(--ink)"></i><i style="flex:1;background:var(--ink)"></i><i style="flex:1;background:var(--ink)"></i><i style="flex:1;background:var(--ink)"></i><i style="flex:1;background:var(--ink)"></i><i style="flex:1;background:var(--ink)"></i><i style="flex:1;background:var(--ink)"></i>
        </div>
      </div>
    </div>
    <div style="padding:17px 0 16px;border-bottom:var(--rule)">
      <div style="display:flex;justify-content:space-between;font:500 15px var(--font-num);color:var(--sub)">
        <span>07.12. · 08:10–08:42</span><span>M WB 482</span>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:6px">
        <b style="font-size:21px">München → Garching</b>
        <b style="font:600 17px var(--font-num)">18,4 km</b>
      </div>
      <div style="font-size:16px;margin-top:5px">Anlage abnehmen · Isarwerk GmbH</div>
      <div style="color:var(--sub);font-size:15px;margin-top:3px">Vorschlag: geschäftlich · Details ›</div>
      <div style="display:grid;grid-template-columns:41% 59%;margin-top:13px;font-weight:600;font-size:17px;line-height:48px;text-align:center">
        <div style="background:var(--tint);color:var(--ac)">← Privat</div>
        <div style="background:var(--ac);color:var(--onac)">Geschäftlich →</div>
      </div>
    </div>
    <div style="padding-top:15px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <b style="font-size:17px">Noch 4 Tage</b>
        <div style="display:flex;gap:4px;width:139px;height:7px">
          <i style="flex:1;background:var(--ink)"></i><i style="flex:1;background:var(--ink)"></i><i style="flex:1;background:var(--ink)"></i><i style="flex:1;background:var(--tint)"></i><i style="flex:1;background:var(--tint)"></i><i style="flex:1;background:var(--tint)"></i><i style="flex:1;background:var(--tint)"></i>
        </div>
      </div>
      <div style="display:flex;justify-content:space-between;margin-top:10px;font:500 15px var(--font-num);color:var(--sub)">
        <span>11.12. · 17:25–17:58</span><span>M WB 482</span>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:6px">
        <b style="font-size:21px">Garching → München</b>
        <b style="font:600 17px var(--font-num)">18,6 km</b>
      </div>
      <div style="color:var(--sub);font-size:16px;margin-top:5px">Vorschlag: privat · Details ›</div>
      <div style="display:grid;grid-template-columns:41% 59%;margin-top:13px;font-weight:600;font-size:17px;line-height:48px;text-align:center">
        <div style="background:var(--tint);color:var(--ac)">← Privat</div>
        <div style="background:var(--ac);color:var(--onac)">Geschäftlich →</div>
      </div>
    </div>
  </div>
  <div style="position:absolute;bottom:104px;left:20px;right:20px">
    <div style="font-size:15px;color:var(--sub);margin-bottom:8px">2 vollständige Vorschläge · vorab prüfen</div>
    <div style="background:var(--ink);color:var(--onac);font-size:19px;font-weight:600;padding:15px 16px;display:flex;justify-content:space-between;border-radius:var(--radius)"><span>Alle bestätigen</span><span>2 ›</span></div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:84px;background:var(--card);border-top:var(--rule);display:grid;grid-template-columns:1.4fr 1fr 50px 1fr .85fr;align-items:start;text-align:center;font:600 16px/52px var(--font)">
    <b style="color:var(--ac);background:var(--tint)">Eingang 2</b><span>Fahrten</span><b style="background:var(--ac);color:var(--onac);font-size:26px">＋</b><span>Bericht</span><span>Mehr</span>
  </nav>
</div>
```

### 1-b Fristenpult: Eine Wochenachse, eine seitliche Datumsspalte und ein direkt sichtbarer Sperrgrund für die Sammelbestätigung bilden statt einzelner Fahrtkarten ein Arbeitsregister.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--onac);padding:54px 20px 20px">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <b style="font:700 32px var(--font-head)">2 offene Fahrten</b>
      <span style="font-size:15px">Eingang</span>
    </div>
    <div style="font-size:15px;margin:9px 0 11px">Fällig in den nächsten sieben Tagen</div>
    <div style="display:grid;grid-template-columns:repeat(7,1fr);gap:4px;text-align:center;font:500 15px var(--font-num)">
      <div style="background:var(--ac2);color:var(--ink);padding:7px 0">MO<br><b style="font-size:20px">14</b><br>1</div>
      <div style="padding:7px 0">DI<br><b style="font-size:20px">15</b><br>–</div>
      <div style="padding:7px 0">MI<br><b style="font-size:20px">16</b><br>–</div>
      <div style="padding:7px 0">DO<br><b style="font-size:20px">17</b><br>–</div>
      <div style="background:var(--tint);color:var(--ink);padding:7px 0">FR<br><b style="font-size:20px">18</b><br>1</div>
      <div style="padding:7px 0">SA<br><b style="font-size:20px">19</b><br>–</div>
      <div style="padding:7px 0">SO<br><b style="font-size:20px">20</b><br>–</div>
    </div>
  </div>
  <div style="margin:20px 20px 0;border-top:var(--rule)">
    <div style="display:grid;grid-template-columns:64px 1fr;gap:14px;padding:13px 0 16px;border-bottom:var(--line)">
      <div style="background:var(--ac2);padding:9px 0;text-align:center">
        <b style="font:600 25px var(--font-num)">07</b><br><span style="font-size:15px">DEZ</span>
        <div style="margin-top:16px;font-size:14px;font-weight:700">Heute<br>fällig</div>
      </div>
      <div>
        <div style="font:500 15px var(--font-num);color:var(--sub)">08:10–08:42 · 18,4 km</div>
        <b style="display:block;font-size:21px;margin-top:4px">München → Garching</b>
        <div style="font-size:16px;margin-top:4px">Anlage abnehmen</div>
        <div style="font-size:16px;color:var(--warn);font-weight:600;margin-top:4px">Geschäftspartner fehlt ›</div>
        <div style="display:grid;grid-template-columns:39% 61%;margin-top:12px;font-size:15px;font-weight:600;text-align:center;line-height:46px">
          <div style="background:var(--tint);color:var(--ac)">← Privat</div>
          <div style="background:var(--ac);color:var(--onac)">Geschäftlich →</div>
        </div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:64px 1fr;gap:14px;padding:15px 0;border-bottom:var(--rule)">
      <div style="background:var(--tint);padding:9px 0;text-align:center">
        <b style="font:600 25px var(--font-num)">11</b><br><span style="font-size:15px">DEZ</span>
        <div style="margin-top:16px;font-size:14px;font-weight:600">Noch<br>4 Tage</div>
      </div>
      <div>
        <div style="font:500 15px var(--font-num);color:var(--sub)">17:25–17:58 · 18,6 km</div>
        <b style="display:block;font-size:21px;margin-top:4px">Garching → München</b>
        <div style="font-size:16px;margin-top:6px">Privat vorgeschlagen</div>
        <div style="display:grid;grid-template-columns:39% 61%;margin-top:13px;font-size:15px;font-weight:600;text-align:center;line-height:46px">
          <div style="background:var(--tint);color:var(--ac)">← Privat</div>
          <div style="background:var(--ac);color:var(--onac)">Geschäftlich →</div>
        </div>
      </div>
    </div>
  </div>
  <div style="position:absolute;bottom:104px;left:20px;right:20px">
    <div style="font-size:16px;color:var(--warn);margin-bottom:9px;font-weight:600">Erst 1 fehlende Angabe ergänzen.</div>
    <div style="background:var(--tint);color:var(--sub);padding:15px;font-size:18px;font-weight:600;display:flex;justify-content:space-between"><span>Alle bestätigen</span><span>1 von 2 bereit</span></div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:84px;background:var(--card);border-top:var(--rule);display:grid;grid-template-columns:1.4fr 1fr 50px 1fr .85fr;align-items:start;text-align:center;font:600 16px/52px var(--font)">
    <b style="color:var(--ac);background:var(--tint)">Eingang 2</b><span>Fahrten</span><b style="background:var(--ac);color:var(--onac);font-size:26px">＋</b><span>Bericht</span><span>Mehr</span>
  </nav>
</div>
```

### 2-a Fahrtschein: Eine gedruckt wirkende Streckenkopfzeile, eine dauerhafte Dreifachauswahl und ein zusammenhängender Pflichtangabenblock ersetzen den mehrstufigen Einordnungsdialog.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:17px;color:var(--ac);font-weight:600">
      <span>‹ Eingang</span><span style="color:var(--sub);font:500 15px var(--font-num)">01 / 02</span>
    </div>
    <div style="display:flex;align-items:baseline;justify-content:space-between;margin-top:17px">
      <b style="font:700 31px var(--font-head)">Einordnen</b>
      <b style="background:var(--ac2);padding:5px 8px;font-size:15px">Heute fällig</b>
    </div>
    <div style="margin-top:14px;border-top:var(--rule);border-bottom:var(--line);padding:13px 0">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:23px">München → Garching</b>
        <b style="font:600 17px var(--font-num)">18,4 km</b>
      </div>
      <div style="font:500 15px var(--font-num);margin-top:7px;color:var(--sub)">07.12.26 · 08:10–08:42</div>
      <div style="font-size:16px;margin-top:5px">VW Golf · M WB 482 <span style="color:var(--ac)">ändern ›</span></div>
    </div>
    <div style="display:grid;grid-template-columns:1.35fr .75fr 1.1fr;margin:19px 0 18px;font-size:16px;font-weight:600;line-height:49px;text-align:center;background:var(--card)">
      <div style="background:var(--ac);color:var(--onac)">Geschäftlich</div>
      <div style="border-right:var(--hair)">Privat</div>
      <div>Arbeitsweg</div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:19px">Pflichtangaben</b><span style="color:var(--ok);font-size:15px;font-weight:600">3 von 3</span>
    </div>
    <div style="background:var(--card);border-top:var(--rule);margin-top:9px;padding:0 13px">
      <div style="padding:11px 0;border-bottom:var(--hair)">
        <div style="font-size:15px;color:var(--sub)">Reiseziel</div>
        <div style="font-size:18px;font-weight:600;display:flex;justify-content:space-between;margin-top:3px"><span>Zeppelinstr. 4, Garching</span><span style="color:var(--ac)">›</span></div>
      </div>
      <div style="padding:11px 0;border-bottom:var(--hair)">
        <div style="font-size:15px;color:var(--sub)">Zweck</div>
        <div style="font-size:18px;font-weight:600;display:flex;justify-content:space-between;margin-top:3px"><span>Anlage abnehmen</span><span style="color:var(--ac)">›</span></div>
      </div>
      <div style="padding:11px 0">
        <div style="font-size:15px;color:var(--sub)">Geschäftspartner</div>
        <div style="font-size:18px;font-weight:600;display:flex;justify-content:space-between;margin-top:3px"><span>Isarwerk GmbH</span><span style="color:var(--ac)">›</span></div>
      </div>
    </div>
    <div style="font-size:15px;color:var(--sub);margin-top:12px">Aus gespeichertem Ort vorgeschlagen.</div>
    <div style="font-size:16px;color:var(--ac);font-weight:600;margin-top:12px">Notiz ergänzen ＋</div>
  </div>
  <div style="position:absolute;bottom:104px;left:20px;right:20px;background:var(--ac);color:var(--onac);padding:16px;font-size:18px;font-weight:600;border-radius:var(--radius);display:flex;justify-content:space-between"><span>Geschäftlich bestätigen</span><span>→</span></div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:84px;background:var(--card);border-top:var(--rule);display:grid;grid-template-columns:1.4fr 1fr 50px 1fr .85fr;align-items:start;text-align:center;font:600 16px/52px var(--font)">
    <b style="color:var(--ac);background:var(--tint)">Eingang 2</b><span>Fahrten</span><b style="background:var(--ac);color:var(--onac);font-size:26px">＋</b><span>Bericht</span><span>Mehr</span>
  </nav>
</div>
```

### 2-b Streckenakte: Eine vertikale Start-Ziel-Verbindung, buchungsartige Auswahlzeilen und eine kontextbezogene Fehleraktion machen die noch unvollständige Fahrt zum zentralen Gegenstand.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 20px 18px;background:var(--ink);color:var(--onac)">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <span style="font-size:17px">‹ Zurück</span>
      <span style="font:500 15px var(--font-num)">M WB 482</span>
    </div>
    <div style="display:flex;align-items:baseline;gap:12px;margin-top:15px">
      <b style="font:600 32px var(--font-num)">18,4 km</b>
      <span style="font-size:16px;color:var(--ac2)">7. Dezember</span>
    </div>
    <div style="display:grid;grid-template-columns:66px 1fr;gap:14px;margin-top:13px">
      <div style="font:500 16px/34px var(--font-num)">08:10<br>08:42</div>
      <div style="font-size:18px;font-weight:600;line-height:34px;padding-left:13px;background:var(--ac)">
        München · Büro<br>Garching · Isarwerk
      </div>
    </div>
  </div>
  <div style="padding:19px 20px 0">
    <b style="font:700 24px var(--font-head)">Wie war die Fahrt?</b>
    <div style="margin-top:12px;border-top:var(--rule)">
      <div style="display:flex;justify-content:space-between;padding:12px;background:var(--tint);font-size:18px;color:var(--ac);font-weight:700"><span>Geschäftlich</span><span>Ausgewählt</span></div>
      <div style="display:flex;justify-content:space-between;padding:12px;border-bottom:var(--hair);font-size:17px"><span>Privat</span><span>›</span></div>
      <div style="display:flex;justify-content:space-between;padding:12px;border-bottom:var(--line);font-size:17px"><span>Arbeitsweg</span><span>›</span></div>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:19px;align-items:center">
      <b style="font-size:19px">Geschäftliche Angaben</b>
      <span style="font:500 15px var(--font-num);color:var(--warn)">2 / 3</span>
    </div>
    <div style="border-top:var(--rule);margin-top:8px">
      <div style="display:grid;grid-template-columns:100px 1fr;gap:9px;padding:13px 0;border-bottom:var(--hair);font-size:16px">
        <span style="color:var(--sub)">Reiseziel</span><b>Zeppelinstr. 4, Garching ›</b>
      </div>
      <div style="display:grid;grid-template-columns:100px 1fr;gap:9px;padding:13px 0;border-bottom:var(--hair);font-size:16px">
        <span style="color:var(--sub)">Zweck</span><b>Anlage abnehmen ›</b>
      </div>
      <div style="padding:11px 0;color:var(--warn)">
        <div style="font-size:15px">Geschäftspartner · Pflichtangabe</div>
        <b style="font-size:19px">Name noch nicht eingetragen</b>
      </div>
    </div>
  </div>
  <div style="position:absolute;bottom:104px;left:20px;right:20px;background:var(--ac);color:var(--onac);padding:15px;font-size:18px;font-weight:600;border-radius:var(--radius);display:flex;justify-content:space-between"><span>Geschäftspartner ergänzen</span><span>→</span></div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:84px;background:var(--card);border-top:var(--rule);display:grid;grid-template-columns:1.4fr 1fr 50px 1fr .85fr;align-items:start;text-align:center;font:600 16px/52px var(--font)">
    <b style="color:var(--ac);background:var(--tint)">Eingang 2</b><span>Fahrten</span><b style="background:var(--ac);color:var(--onac);font-size:26px">＋</b><span>Bericht</span><span>Mehr</span>
  </nav>
</div>
```

### 3-a Kilometerlade: Eine von unten aufgezogene Werkzeugfläche verbindet den letzten Tachostand, drei unterschiedlich gewichtete Aktionen und den Fahrzeugwechsel statt eines direkten Einstiegs ins Fahrtformular.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:700 32px var(--font-head)">Eingang</b>
      <span style="font:500 15px var(--font-num)">MO 14.12.</span>
    </div>
    <div style="border-top:var(--rule);margin-top:14px;padding-top:13px">
      <b style="font-size:20px">2 offene Fahrten</b>
      <div style="font-size:16px;color:var(--sub);margin-top:6px">Die nächste Prüfung ist heute fällig.</div>
    </div>
  </div>
  <div style="position:absolute;top:211px;bottom:84px;left:0;right:0;background:var(--card);border-top:var(--rule);padding:19px 20px">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <b style="font:700 28px var(--font-head)">Hinzufügen</b>
      <span style="font-size:16px;font-weight:600;color:var(--ac)">Schließen</span>
    </div>
    <div style="margin-top:17px;padding:14px;background:var(--ink);color:var(--onac)">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <b style="font-size:17px">VW Golf</b>
        <span style="font:500 16px var(--font-num);color:var(--ac2)">M WB 482 ›</span>
      </div>
      <div style="font:600 32px var(--font-num);margin-top:10px">42.188,0 <span style="font-size:20px">km</span></div>
      <div style="font-size:15px;margin-top:4px">Letzter Stand · 11. Dezember</div>
    </div>
    <div style="margin-top:19px;border-top:var(--rule)">
      <div style="padding:14px 0;border-bottom:var(--hair);display:flex;justify-content:space-between;align-items:center">
        <div><b style="font-size:20px">Fahrt von Hand</b><div style="font-size:15px;color:var(--sub);margin-top:3px">Start, Ziel und Strecke eintragen</div></div>
        <b style="font-size:24px;color:var(--ac)">›</b>
      </div>
      <div style="padding:14px 0;border-bottom:var(--line);display:flex;justify-content:space-between;align-items:center">
        <div><b style="font-size:20px">Kilometerstand</b><div style="font-size:15px;color:var(--sub);margin-top:3px">Abgelesenen Wert eintragen</div></div>
        <b style="font-size:24px;color:var(--ac)">›</b>
      </div>
    </div>
    <div style="margin-top:22px;font-size:15px;color:var(--sub)">Jetzt losfahren</div>
    <div style="margin-top:7px;background:var(--ac);color:var(--onac);font-weight:600;font-size:20px;padding:16px;border-radius:var(--radius);display:flex;justify-content:space-between"><span>Fahrt starten</span><span>→</span></div>
    <div style="font-size:15px;color:var(--sub);margin-top:9px">Die Fahrt wird bis zum Beenden erfasst.</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:84px;background:var(--card);border-top:var(--rule);display:grid;grid-template-columns:1.4fr 1fr 50px 1fr .85fr;align-items:start;text-align:center;font:600 16px/52px var(--font)">
    <span>Eingang 2</span><span>Fahrten</span><b style="background:var(--ac2);color:var(--ink);font-size:26px">＋</b><span>Bericht</span><span>Mehr</span>
  </nav>
</div>
```

### 3-b Fahrtenschalter: Eine bildschirmfüllende Laufanzeige, eine fest verankerte Beenden-Aktion und ein nachgeordnetes Nachtragsregister machen aus dem Plus eine zustandsabhängige Bedienfläche.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--onac);padding:54px 20px 26px">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font-size:20px">Fahrt läuft</b>
      <span style="font:500 16px var(--font-num);color:var(--ac2)">M WB 482</span>
    </div>
    <div style="margin-top:28px;font:600 44px var(--font-num)">00:32:18</div>
    <div style="font-size:16px;margin-top:2px">Gestartet um 08:10 Uhr</div>
    <div style="margin-top:25px;background:var(--ac2);height:12px;width:78%"></div>
    <div style="display:flex;justify-content:space-between;margin-top:10px;align-items:baseline">
      <b style="font:600 25px var(--font-num)">18,4 km</b>
      <span style="font-size:15px">Bisher erfasst</span>
    </div>
    <div style="margin-top:21px;font-size:15px">Startort</div>
    <b style="font-size:21px">München · Büro</b>
  </div>
  <div style="padding:23px 20px 0">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <b style="font:700 23px var(--font-head)">Nachtragen</b>
      <span style="font:500 15px var(--font-num)">14.12.26</span>
    </div>
    <div style="border-top:var(--rule);margin-top:10px">
      <div style="padding:15px 0;display:flex;align-items:center;justify-content:space-between;border-bottom:var(--hair)">
        <div><b style="font-size:19px">Fahrt von Hand</b><div style="font-size:15px;color:var(--sub);margin-top:4px">Eine frühere Fahrt ergänzen</div></div>
        <b style="font-size:23px;color:var(--ac)">›</b>
      </div>
      <div style="padding:15px 0;display:flex;align-items:center;justify-content:space-between;border-bottom:var(--line)">
        <div><b style="font-size:19px">Kilometerstand</b><div style="font-size:15px;color:var(--sub);margin-top:4px">Letzter Stand: 42.188,0 km</div></div>
        <b style="font-size:23px;color:var(--ac)">›</b>
      </div>
    </div>
    <div style="font-size:16px;color:var(--sub);margin-top:17px">Nach dem Beenden erscheint die Fahrt im Eingang.</div>
  </div>
  <div style="position:absolute;bottom:104px;left:20px;right:20px">
    <div style="font-size:15px;color:var(--sub);margin-bottom:9px">Bitte nur im Stand bedienen.</div>
    <div style="background:var(--warn);color:var(--onac);font-size:20px;font-weight:600;padding:17px;border-radius:var(--radius);display:flex;justify-content:space-between"><span>Fahrt beenden</span><span>18,4 km</span></div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:84px;background:var(--card);border-top:var(--rule);display:grid;grid-template-columns:1.4fr 1fr 50px 1fr .85fr;align-items:start;text-align:center;font:600 16px/52px var(--font)">
    <span>Eingang 2</span><span>Fahrten</span><b style="background:var(--ac2);color:var(--ink);font-size:26px">＋</b><span>Bericht</span><span>Mehr</span>
  </nav>
</div>
```

### 4-a Tachokette: Eine durchgehende Kilometerachse, unmittelbar eingeschobene Korrekturzeilen und räumlich sichtbare Bestandslücken ersetzen das gewöhnliche chronologische Fahrtenregister.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 33px var(--font-head)">Fahrten</b>
      <span style="font:500 16px var(--font-num);color:var(--ac)">M WB 482 ›</span>
    </div>
    <div style="margin-top:14px;display:flex;justify-content:space-between;align-items:center;border-top:var(--rule);border-bottom:var(--line);padding:11px 0">
      <b style="font-size:24px;color:var(--ac)">‹</b><b style="font-size:20px">Dezember 2026</b><b style="font-size:24px;color:var(--ac)">›</b>
    </div>
    <div style="display:flex;justify-content:space-between;font-size:15px;margin-top:13px">
      <span>2 gebucht · 2 offen</span><b style="color:var(--warn)">1 Lücke prüfen ›</b>
    </div>
    <div style="margin-top:19px;display:flex;align-items:center;gap:12px">
      <b style="font:600 23px var(--font-num)">42.100,0</b>
      <span style="font-size:15px;color:var(--sub)">km · Monatsanfang</span>
    </div>
    <div style="margin:5px 0 5px 12px;border-left:var(--rule);padding:9px 0 9px 15px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <span style="font:500 15px var(--font-num);color:var(--sub)">01.12. · 09:15</span>
        <b style="font:600 16px var(--font-num)">+22,4 km</b>
      </div>
      <b style="display:block;font-size:20px;margin-top:4px">München → Dachau</b>
      <div style="font-size:16px;margin-top:4px">Geschäftlich · Bauwerk Süd</div>
      <div style="background:var(--tint);padding:9px 10px;margin-top:10px">
        <div style="display:flex;justify-content:space-between;font-size:15px;color:var(--ac);font-weight:600"><span>Zweck korrigiert</span><span>+3 Tage ›</span></div>
        <div style="font-size:15px;margin-top:3px">Aufmaß → Abnahme</div>
      </div>
    </div>
    <b style="font:600 23px var(--font-num)">42.122,4</b>
    <div style="margin:6px 0 6px 12px;background:var(--ac2);padding:10px 13px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <b style="font-size:17px">6,0 km fehlen</b><b style="font-size:16px">Prüfen ›</b>
      </div>
      <div style="font-size:15px;margin-top:3px">Keine Fahrt zugeordnet</div>
    </div>
    <b style="font:600 23px var(--font-num)">42.128,4</b>
    <div style="margin:5px 0 5px 12px;border-left:var(--rule);padding:9px 0 9px 15px">
      <div style="display:flex;justify-content:space-between">
        <span style="font:500 15px var(--font-num);color:var(--sub)">02.12. · 16:40</span>
        <b style="font:600 16px var(--font-num)">+22,6 km</b>
      </div>
      <b style="display:block;font-size:20px;margin-top:4px">Dachau → München</b>
      <div style="font-size:16px;margin-top:4px">Privat</div>
    </div>
    <div style="display:flex;align-items:baseline;gap:12px">
      <b style="font:600 23px var(--font-num)">42.151,0</b>
      <span style="font-size:15px;color:var(--sub)">km · gebucht</span>
    </div>
    <div style="display:flex;justify-content:space-between;border-top:var(--line);margin-top:16px;padding-top:12px;font-size:16px;color:var(--ac);font-weight:600">
      <span>Änderungsprotokoll</span><span>1 Eintrag ›</span>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:84px;background:var(--card);border-top:var(--rule);display:grid;grid-template-columns:1.4fr 1fr 50px 1fr .85fr;align-items:start;text-align:center;font:600 16px/52px var(--font)">
    <span>Eingang 2</span><b style="color:var(--ac);background:var(--tint)">Fahrten</b><b style="background:var(--ac);color:var(--onac);font-size:26px">＋</b><span>Bericht</span><span>Mehr</span>
  </nav>
</div>
```

### 4-b Monatsjournal: Ein rechnerischer Monatsabschluss, eine tabellarische Kilometerführung und ein eigener Korrekturabschnitt trennen Buchbestand und Prüfbedarf deutlicher als eine einzige Liste aller Fahrten.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 20px 19px;background:var(--card)">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:700 29px var(--font-head)">Dezember 2026</b>
      <b style="font-size:20px;color:var(--ac)">‹　›</b>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:10px;font-size:16px;color:var(--ac);font-weight:600">
      <span>VW Golf · M WB 482 ›</span><span>Filter ›</span>
    </div>
    <div style="border-top:var(--rule);margin-top:16px;padding-top:11px">
      <div style="display:flex;justify-content:space-between;font:500 18px var(--font-num)"><span>42.100,0</span><span>→</span><span>42.151,0 km</span></div>
      <div style="display:flex;height:16px;margin-top:12px">
        <div style="width:43.92%;background:var(--ac)"></div>
        <div style="width:11.76%;background:var(--ac2)"></div>
        <div style="width:44.32%;background:var(--ink)"></div>
      </div>
      <div style="display:flex;justify-content:space-between;margin-top:8px;font-size:15px"><span>45,0 km gebucht</span><b style="color:var(--warn)">6,0 km ungeklärt</b></div>
    </div>
  </div>
  <div style="padding:18px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline"><b style="font-size:22px">Buchungen</b><span style="font-size:15px;color:var(--sub)">2 weitere offen</span></div>
    <div style="display:grid;grid-template-columns:1fr 103px 69px;font-size:14px;color:var(--sub);border-bottom:var(--rule);padding:11px 0 6px">
      <span>Datum / Strecke</span><span style="text-align:right">Endstand</span><span style="text-align:right">km</span>
    </div>
    <div style="display:grid;grid-template-columns:1fr 103px 69px;align-items:center;padding:12px 0;border-bottom:var(--hair)">
      <div><b style="font-size:16px">01.12. · Geschäft</b><div style="font-size:15px;margin-top:3px">München → Dachau</div></div>
      <b style="font:500 16px var(--font-num);text-align:right">42.122,4</b>
      <b style="font:500 16px var(--font-num);text-align:right">22,4</b>
    </div>
    <div style="padding:10px 8px;background:var(--ac2)">
      <div style="display:flex;justify-content:space-between;font-size:16px;font-weight:700"><span>Lücke</span><span>6,0 km ›</span></div>
      <div style="font:500 15px var(--font-num);margin-top:4px">42.122,4 → 42.128,4</div>
    </div>
    <div style="display:grid;grid-template-columns:1fr 103px 69px;align-items:center;padding:12px 0;border-bottom:var(--line)">
      <div><b style="font-size:16px">02.12. · Privat</b><div style="font-size:15px;margin-top:3px">Dachau → München</div></div>
      <b style="font:500 16px var(--font-num);text-align:right">42.151,0</b>
      <b style="font:500 16px var(--font-num);text-align:right">22,6</b>
    </div>
    <div style="margin-top:22px;background:var(--ink);color:var(--onac);padding:15px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <b style="font-size:19px">Änderungsprotokoll</b><span style="font:500 15px var(--font-num);color:var(--ac2)">01</span>
      </div>
      <div style="margin-top:12px;font-size:15px">04.12. · Fahrt vom 01.12. · +3 Tage</div>
      <div style="font-size:17px;margin-top:6px;font-weight:600">Zweck: Aufmaß → Abnahme</div>
      <div style="margin-top:11px;font-size:15px;color:var(--ac2)">Ursprünglichen Eintrag ansehen ›</div>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:84px;background:var(--card);border-top:var(--rule);display:grid;grid-template-columns:1.4fr 1fr 50px 1fr .85fr;align-items:start;text-align:center;font:600 16px/52px var(--font)">
    <span>Eingang 2</span><b style="color:var(--ac);background:var(--tint)">Fahrten</b><b style="background:var(--ac);color:var(--onac);font-size:26px">＋</b><span>Bericht</span><span>Mehr</span>
  </nav>
</div>
```

### 5-a Druckbogen: Eine unmittelbar sichtbare Dokumentvorschau, direkte Formataktionen und eine nachgelagerte Jahresauswertung ersetzen den Berichtsassistenten mit vorgeschalteter Neuerstellung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 33px var(--font-head)">Bericht</b>
      <span style="font-size:16px;color:var(--ac);font-weight:600">Optionen ›</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;border-top:var(--rule);border-bottom:var(--line);padding:13px 0;margin-top:14px">
      <b style="font-size:18px;color:var(--ac)">November 2025 ›</b>
      <span style="font:500 16px var(--font-num);color:var(--ac)">M WB 482 ›</span>
    </div>
    <div style="background:var(--card);padding:17px 15px 14px;margin-top:16px;border:var(--hair)">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:21px">Fahrtenbuch</b><span style="font:500 14px var(--font-num)">1 / 3</span>
      </div>
      <div style="font-size:15px;color:var(--sub);margin-top:4px">01.11.–30.11.2025 · VW Golf</div>
      <div style="display:grid;grid-template-columns:58px 1fr 65px;border-top:var(--rule);margin-top:12px;padding:8px 0;font-size:14px;color:var(--sub)">
        <span>Datum</span><span>Strecke</span><span style="text-align:right">km</span>
      </div>
      <div style="display:grid;grid-template-columns:58px 1fr 65px;border-top:var(--hair);padding:8px 0;font-size:15px">
        <span>03.11.</span><span>München → Dachau</span><span style="font-family:var(--font-num);text-align:right">22,4</span>
      </div>
      <div style="display:grid;grid-template-columns:58px 1fr 65px;border-top:var(--hair);padding:8px 0;font-size:15px">
        <span>04.11.</span><span>Dachau → München</span><span style="font-family:var(--font-num);text-align:right">22,6</span>
      </div>
      <div style="display:flex;justify-content:space-between;border-top:var(--line);padding-top:10px;font-size:16px;font-weight:600">
        <span>12 Fahrten</span><span style="font-family:var(--font-num)">742,0 km</span>
      </div>
      <div style="display:flex;justify-content:space-between;margin-top:11px;color:var(--ac);font-size:15px;font-weight:600">
        <span>1 Änderung im Anhang</span><span>Vorschau ›</span>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:1.35fr 1fr;gap:9px;margin-top:13px;text-align:center;font-size:18px;font-weight:600;line-height:55px">
      <div style="background:var(--ac);color:var(--onac);border-radius:var(--radius)">PDF teilen</div>
      <div style="background:var(--tint);color:var(--ac);border-radius:var(--radius)">CSV teilen</div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:23px;border-top:var(--rule);padding-top:12px">
      <b style="font-size:21px">Jahr 2025</b><b style="font:600 17px var(--font-num)">10.000 km</b>
    </div>
    <div style="display:flex;height:23px;margin-top:11px">
      <div style="width:80%;background:var(--ac)"></div><div style="width:20%;background:var(--ink)"></div>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:7px;font-size:15px">
      <span>Geschäftlich <b>80 %</b></span><span>Privat <b>20 %</b></span>
    </div>
    <div style="margin-top:17px;background:var(--tint);padding:12px">
      <div style="display:flex;justify-content:space-between;align-items:center;color:var(--ac)">
        <b style="font-size:17px">1-%-Regel vergleichen</b><b style="font-size:20px">›</b>
      </div>
      <div style="font-size:15px;margin-top:4px">Deutschland · Kosten und Listenpreis</div>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:84px;background:var(--card);border-top:var(--rule);display:grid;grid-template-columns:1.4fr 1fr 50px 1fr .85fr;align-items:start;text-align:center;font:600 16px/52px var(--font)">
    <span>Eingang 2</span><span>Fahrten</span><b style="background:var(--ac);color:var(--onac);font-size:26px">＋</b><b style="color:var(--ac);background:var(--tint)">Bericht</b><span>Mehr</span>
  </nav>
</div>
```

### 5-b Jahresabrechnung: Eine kompakte Exportleiste, ein Kilometervergleich auf zwei Zeilen und ein offengelegter Rechenvergleich verlagern den Schwerpunkt von der Berichtserstellung zur wirtschaftlichen Auswertung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--onac);padding:53px 20px 20px">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 30px var(--font-head)">Bericht</b>
      <span style="font:500 16px var(--font-num);color:var(--ac2)">M WB 482 ›</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:19px">
      <b style="font-size:21px">November 2025 ›</b><span style="font-size:16px">12 Fahrten</span>
    </div>
    <div style="font-size:16px;margin-top:8px">742,0 km · 1 Änderung · 3 Seiten</div>
    <div style="margin-top:14px;display:grid;grid-template-columns:1.3fr 1fr;gap:8px;font-size:17px;line-height:49px;text-align:center;font-weight:600">
      <div style="background:var(--ac2);color:var(--ink)">PDF teilen</div><div style="background:var(--tint);color:var(--ac)">CSV teilen</div>
    </div>
    <div style="font-size:16px;margin-top:15px;display:flex;justify-content:space-between"><span>Dokumentvorschau öffnen</span><b>›</b></div>
  </div>
  <div style="padding:20px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 24px var(--font-head)">Nutzung 2025</b>
      <span style="font:500 16px var(--font-num)">10.000 km</span>
    </div>
    <div style="border-top:var(--rule);margin-top:11px;padding-top:11px">
      <div style="display:flex;justify-content:space-between;font-size:16px">
        <b>Geschäftlich · 80 %</b><span style="font-family:var(--font-num)">8.000 km</span>
      </div>
      <div style="height:13px;width:80%;background:var(--ac);margin-top:6px"></div>
      <div style="display:flex;justify-content:space-between;margin-top:14px;font-size:16px">
        <b>Privat · 20 %</b><span style="font-family:var(--font-num)">2.000 km</span>
      </div>
      <div style="height:13px;width:20%;background:var(--ink);margin-top:6px"></div>
    </div>
    <div style="border-top:var(--rule);margin-top:22px;padding-top:12px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:21px">Fahrtenbuch oder 1 %?</b><span style="font-size:15px;color:var(--ac);font-weight:600">DE</span>
      </div>
      <div style="font-size:15px;color:var(--sub);margin-top:5px">Beispiel: geldwerter Vorteil pro Jahr</div>
      <div style="margin-top:12px;background:var(--card);padding:0 12px">
        <div style="display:flex;justify-content:space-between;align-items:center;padding:11px 0;border-bottom:var(--hair)">
          <b style="font-size:17px">Fahrtenbuch</b><b style="font:600 20px var(--font-num);color:var(--ok)">2.000 €</b>
        </div>
        <div style="display:flex;justify-content:space-between;align-items:center;padding:11px 0">
          <b style="font-size:17px">1-%-Regel</b><b style="font:600 20px var(--font-num)">4.800 €</b>
        </div>
      </div>
      <div style="font-size:15px;color:var(--sub);line-height:1.4;margin-top:10px">Benziner · 12 Monate · kein Arbeitsweg<br>Bruttoliste 40.000 € · Kosten 10.000 €</div>
      <div style="font-size:16px;font-weight:600;color:var(--ac);margin-top:9px">Annahmen und Rechnung ändern ›</div>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:84px;background:var(--card);border-top:var(--rule);display:grid;grid-template-columns:1.4fr 1fr 50px 1fr .85fr;align-items:start;text-align:center;font:600 16px/52px var(--font)">
    <span>Eingang 2</span><span>Fahrten</span><b style="background:var(--ac);color:var(--onac);font-size:26px">＋</b><b style="color:var(--ac);background:var(--tint)">Bericht</b><span>Mehr</span>
  </nav>
</div>
```

### 6-a Sachregister: Drei typografisch getrennte Register, rechtsbündige Ist-Werte und ein eigener lokaler Datenbereich ersetzen eine kontozentrierte Einstellungssammlung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 34px var(--font-head)">Mehr</b><span style="font-size:15px;color:var(--sub)">Wegbuch · DE</span>
    </div>
    <div style="margin-top:16px;border-top:var(--rule);padding-top:9px">
      <div style="font:600 15px var(--font-num);color:var(--ac)">01 / FAHRBETRIEB</div>
      <div style="margin-top:5px">
        <div style="display:flex;justify-content:space-between;align-items:center;height:47px;border-bottom:var(--hair)"><b style="font-size:17px">Fahrzeuge</b><span style="font-size:16px;color:var(--sub)">M WB 482　›</span></div>
        <div style="display:flex;justify-content:space-between;align-items:center;height:47px;border-bottom:var(--hair)"><b style="font-size:17px">Orte</b><span style="font-size:16px;color:var(--sub)">8 gespeichert　›</span></div>
        <div style="display:flex;justify-content:space-between;align-items:center;height:47px"><b style="font-size:17px">Arbeitszeiten</b><span style="font-size:16px;color:var(--sub)">Mo–Fr　›</span></div>
      </div>
    </div>
    <div style="margin-top:12px;border-top:var(--rule);padding-top:9px">
      <div style="font:600 15px var(--font-num);color:var(--ac)">02 / ERFASSUNG</div>
      <div style="margin-top:5px">
        <div style="display:flex;justify-content:space-between;align-items:center;height:47px;border-bottom:var(--hair)"><b style="font-size:17px">Auto-Erfassung</b><span style="font-size:16px;color:var(--sub)">Aus　›</span></div>
        <div style="display:flex;justify-content:space-between;align-items:center;height:47px;border-bottom:var(--hair)"><b style="font-size:17px">Erinnerungen</b><span style="font-size:16px;color:var(--sub)">Täglich 18:00　›</span></div>
        <div style="display:flex;justify-content:space-between;align-items:center;height:47px"><b style="font-size:17px">Sprache</b><span style="font-size:16px;color:var(--sub)">Deutsch　›</span></div>
      </div>
    </div>
    <div style="margin-top:12px;border-top:var(--rule);padding-top:9px">
      <div style="font:600 15px var(--font-num);color:var(--ac)">03 / DATEN UND ABO</div>
      <div style="margin-top:5px">
        <div style="display:flex;justify-content:space-between;align-items:center;height:47px;border-bottom:var(--hair)"><b style="font-size:17px">Sicherung</b><span style="font-size:16px;color:var(--warn)">Noch keine　›</span></div>
        <div style="display:flex;justify-content:space-between;align-items:center;height:47px;border-bottom:var(--hair)"><b style="font-size:17px">Datenschutz</b><span style="font-size:16px;color:var(--sub)">Nur lokal　›</span></div>
        <div style="display:flex;justify-content:space-between;align-items:center;height:47px"><b style="font-size:17px">Abo verwalten</b><span style="font-size:16px;color:var(--ac);font-weight:600">Gratis　›</span></div>
      </div>
    </div>
    <div style="background:var(--tint);padding:12px;margin-top:12px;font-size:15px;line-height:1.35">
      <b>Ohne Konto.</b> Deine Fahrtdaten liegen auf diesem iPhone.
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:84px;background:var(--card);border-top:var(--rule);display:grid;grid-template-columns:1.4fr 1fr 50px 1fr .85fr;align-items:start;text-align:center;font:600 16px/52px var(--font)">
    <span>Eingang 2</span><span>Fahrten</span><b style="background:var(--ac);color:var(--onac);font-size:26px">＋</b><span>Bericht</span><b style="color:var(--ac);background:var(--tint)">Mehr</b>
  </nav>
</div>
```

### 6-b Betriebszustand: Ein hervorgehobener Sicherungsstatus, eine nach Handlungsbedarf geordnete Einstellungsliste und ein separater Tarifabschluss stellen den Betrieb des lokalen Fahrtenbuchs vor Kontoverwaltung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 20px 18px;background:var(--ink);color:var(--onac)">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 32px var(--font-head)">Mehr</b>
      <span style="font-size:15px;color:var(--ac2)">Ohne Konto</span>
    </div>
    <div style="font-size:17px;margin-top:14px">Fahrtenbuch auf diesem iPhone</div>
    <div style="margin-top:12px;background:var(--ac2);color:var(--ink);padding:13px">
      <b style="font-size:19px">Noch keine Sicherung</b>
      <div style="font-size:15px;margin-top:3px">Bei Geräteverlust können Daten fehlen.</div>
      <div style="display:flex;justify-content:space-between;font-size:17px;font-weight:700;margin-top:13px"><span>Sicherung erstellen</span><span>→</span></div>
    </div>
  </div>
  <div style="padding:17px 20px 0">
    <b style="font-size:20px">Dein Fahrtenbuch</b>
    <div style="border-top:var(--rule);margin-top:9px">
      <div style="display:flex;align-items:center;justify-content:space-between;height:46px;border-bottom:var(--hair)"><b style="font-size:17px">Fahrzeuge</b><span style="font:500 15px var(--font-num);color:var(--ac)">M WB 482 ›</span></div>
      <div style="display:flex;align-items:center;justify-content:space-between;height:46px;border-bottom:var(--hair)"><b style="font-size:17px">Gespeicherte Orte</b><span style="font-size:16px;color:var(--sub)">8 ›</span></div>
      <div style="display:flex;align-items:center;justify-content:space-between;height:46px;border-bottom:var(--hair)"><b style="font-size:17px">Arbeitszeiten</b><span style="font-size:16px;color:var(--sub)">08:00–17:00 ›</span></div>
      <div style="display:flex;align-items:center;justify-content:space-between;height:46px;border-bottom:var(--hair)"><b style="font-size:17px">Auto-Erfassung</b><span style="font-size:16px;color:var(--sub)">Aus ›</span></div>
      <div style="display:flex;align-items:center;justify-content:space-between;height:46px;border-bottom:var(--hair)"><b style="font-size:17px">Erinnerungen</b><span style="font-size:16px;color:var(--sub)">18:00 Uhr ›</span></div>
      <div style="display:flex;align-items:center;justify-content:space-between;height:46px;border-bottom:var(--hair)"><b style="font-size:17px">Sprache</b><span style="font-size:16px;color:var(--sub)">Deutsch ›</span></div>
      <div style="display:flex;align-items:center;justify-content:space-between;height:46px;border-bottom:var(--line)"><b style="font-size:17px">Datenschutz</b><span style="font-size:16px;color:var(--sub)">Lokal ›</span></div>
    </div>
    <div style="margin-top:17px;background:var(--tint);padding:13px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:19px">Gratis-Tarif</b><span style="font-size:16px;color:var(--ac);font-weight:600">Abo ansehen ›</span>
      </div>
      <div style="font-size:15px;margin-top:7px">Berichte für bis zu 15 Fahrten je Monat.</div>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:84px;background:var(--card);border-top:var(--rule);display:grid;grid-template-columns:1.4fr 1fr 50px 1fr .85fr;align-items:start;text-align:center;font:600 16px/52px var(--font)">
    <span>Eingang 2</span><span>Fahrten</span><b style="background:var(--ac);color:var(--onac);font-size:26px">＋</b><span>Bericht</span><b style="color:var(--ac);background:var(--tint)">Mehr</b>
  </nav>
</div>
```

### 7-a Erstes Blatt: Ein einziger Fahrzeugbogen mit Kennzeichen, Anfangsstand und Ablesedatum ersetzt den kontobasierten Einstieg samt vorgeschalteter Berechtigungskette.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:55px 23px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:600 18px var(--font-num);letter-spacing:2px">WEGBUCH</b>
      <span style="font-size:16px;color:var(--ac);font-weight:600">Deutsch ›</span>
    </div>
    <div style="margin-top:35px;border-top:var(--rule);padding-top:15px">
      <b style="display:block;font:700 36px/1.12 var(--font-head)">Dein erstes<br>Fahrzeug</b>
      <div style="font-size:18px;line-height:1.4;color:var(--sub);margin-top:12px">Zwei Angaben genügen für den Start.</div>
    </div>
    <div style="margin-top:29px">
      <div style="font-size:17px;font-weight:600">Kennzeichen</div>
      <div style="background:var(--card);margin-top:9px;border-bottom:var(--rule);display:flex;align-items:center">
        <div style="align-self:stretch;background:var(--ink);color:var(--onac);padding:20px 15px;font:600 20px var(--font-num)">D</div>
        <div style="font:600 29px var(--font-num);letter-spacing:2px;padding-left:17px">M WB 482</div>
      </div>
    </div>
    <div style="margin-top:25px">
      <div style="font-size:17px;font-weight:600">Aktueller Kilometerstand</div>
      <div style="display:flex;align-items:baseline;justify-content:space-between;background:var(--card);margin-top:9px;padding:13px 15px;border-bottom:var(--rule)">
        <b style="font:600 34px var(--font-num)">42.188</b><span style="font-size:21px;color:var(--sub)">km</span>
      </div>
      <div style="font-size:15px;line-height:1.4;margin-top:8px;color:var(--sub)">Gesamtstrecke vom Tacho, nicht den Tageskilometerzähler.</div>
    </div>
    <div style="margin-top:17px;border-top:var(--hair);border-bottom:var(--hair);display:flex;justify-content:space-between;align-items:center;padding:14px 0;font-size:16px">
      <b>Abgelesen am</b><span style="color:var(--ac);font-weight:600">Heute, 14.12.2026 ›</span>
    </div>
    <div style="margin-top:21px;color:var(--ac);font-size:17px;font-weight:600">Fahrzeugnamen ergänzen ＋</div>
  </div>
  <div style="position:absolute;bottom:48px;left:23px;right:23px">
    <div style="background:var(--tint);padding:13px;font-size:16px;line-height:1.35;margin-bottom:15px">
      <b>Kein Konto erforderlich.</b><br>Deine Daten bleiben auf diesem iPhone.
    </div>
    <div style="display:flex;justify-content:space-between;background:var(--ac);color:var(--onac);padding:17px;font-size:19px;font-weight:600;border-radius:var(--radius)"><span>Fahrtenbuch anlegen</span><span>→</span></div>
  </div>
</div>
```

### 7-b Nullpunkt: Eine dominante Tachostandseingabe, ein daran anschließender Fahrzeugnachweis und ein direkter Einstieg in die erste Erfassung setzen den Ausgangskilometer statt der Registrierung an den Anfang.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:55px 22px 25px;background:var(--ink);color:var(--onac)">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <b style="font:600 17px var(--font-num);letter-spacing:2px">WEGBUCH</b>
      <span style="font-size:16px;color:var(--ac2)">Deutsch ›</span>
    </div>
    <b style="display:block;font:700 31px/1.18 var(--font-head);margin-top:32px">Bei welchem Stand<br>startet dein Buch?</b>
    <div style="font-size:16px;margin-top:13px">Lies die Gesamtkilometer am Tacho ab.</div>
    <div style="margin-top:23px;display:flex;gap:4px;align-items:center;font:600 34px var(--font-num)">
      <div style="background:var(--card);color:var(--ink);width:46px;line-height:64px;text-align:center">4</div>
      <div style="background:var(--card);color:var(--ink);width:46px;line-height:64px;text-align:center">2</div>
      <div style="font-size:24px">.</div>
      <div style="background:var(--card);color:var(--ink);width:46px;line-height:64px;text-align:center">1</div>
      <div style="background:var(--card);color:var(--ink);width:46px;line-height:64px;text-align:center">8</div>
      <div style="background:var(--card);color:var(--ink);width:46px;line-height:64px;text-align:center">8</div>
      <span style="font-size:20px;margin-left:7px;color:var(--ac2)">km</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:17px;font-size:16px">
      <span>Ablesedatum</span><b style="color:var(--ac2)">14.12.2026 ›</b>
    </div>
  </div>
  <div style="padding:26px 22px 0">
    <b style="font:700 25px var(--font-head)">Welches Fahrzeug?</b>
    <div style="border-top:var(--rule);margin-top:13px">
      <div style="display:flex;justify-content:space-between;align-items:center;padding:15px 0;border-bottom:var(--hair)">
        <span style="font-size:17px">Zulassungsland</span><b style="font-size:17px;color:var(--ac)">Deutschland ›</b>
      </div>
      <div style="padding:15px 0;border-bottom:var(--line)">
        <div style="font-size:16px;color:var(--sub)">Kennzeichen</div>
        <div style="font:600 27px var(--font-num);margin-top:6px;letter-spacing:2px">M WB 482</div>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;padding:15px 0;border-bottom:var(--hair)">
        <span style="font-size:17px">Name, optional</span><b style="font-size:17px">VW Golf</b>
      </div>
    </div>
    <div style="margin-top:21px;font-size:16px;line-height:1.4;color:var(--sub)">Standortzugriff ist für manuelle Einträge nicht nötig.</div>
  </div>
  <div style="position:absolute;bottom:48px;left:22px;right:22px">
    <div style="font-size:16px;font-weight:600;margin-bottom:12px">Lokal auf diesem iPhone · ohne Konto</div>
    <div style="background:var(--ac);color:var(--onac);display:flex;justify-content:space-between;font-weight:600;font-size:19px;padding:17px;border-radius:var(--radius)"><span>Fahrzeug speichern</span><span>→</span></div>
  </div>
</div>
```

---

## 3. Empfehlungen und Bewertung nach A–F

**[S] Die Gewichte sind vorgegeben, die inhaltlichen Definitionen von A–F fehlen im Auftrag.** Ich verwende deshalb folgende ausdrücklich eigene Operationalisierung. Ich würde keine angeblich vorgegebene Bewertungsmatrix erfinden.

### Bewertungsmaßstab

| Kriterium | Gewicht | Bewertet wird |
|---|---:|---|
| **A – Aufgabenerfüllung** | 25 % | Geschwindigkeit, Vollständigkeit, Erkennbarkeit der Hauptaktion |
| **B – Eigenständigkeit** | 20 % | Struktureller Abstand zum beschriebenen Marktführer, eigene Produktidentität |
| **C – Lesbarkeit** | 15 % | Kontrast, Blickführung, Ablesbarkeit draußen und im stehenden Fahrzeug |
| **D – Lokalisierung** | 10 % | Platz für längere Wörter, Zahlenformate und größere Schriften |
| **E – Vertrauen und Fehlerschutz** | 20 % | Nachvollziehbarkeit, Schutz vor Fehlbuchungen, verständliche Zustände |
| **F – Umsetzbarkeit** | 10 % | Entwicklungsaufwand, Wartbarkeit, Wiederverwendung sinnvoller Komponenten |

**[E] Einzelwerte von 1 bis 10.** Keine gemessenen Nutzertests, keine Conversion-Prognosen. Die Gesamtwerte sind gewichtete Mittelwerte.

### Ergebnis aller 14 Varianten

| Bildschirm | Variante | A 25 % | B 20 % | C 15 % | D 10 % | E 20 % | F 10 % | Gesamt |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 1 Eingang | **a Fristensatz** | 9 | 9 | 9 | 8 | 9 | 8 | **8,80** |
| | b Fristenpult | 8 | 9 | 8 | 6 | 9 | 7 | 8,10 |
| 2 Einordnen | **a Fahrtschein** | 9 | 8 | 9 | 7 | 9 | 9 | **8,60** |
| | b Streckenakte | 8 | 9 | 8 | 8 | 9 | 8 | 8,40 |
| 3 Plus | **a Kilometerlade** | 9 | 8 | 9 | 9 | 9 | 9 | **8,80** |
| | b Fahrtenschalter | 8 | 9 | 9 | 8 | 8 | 7 | 8,25 |
| 4 Fahrten | **a Tachokette** | 9 | 10 | 9 | 8 | 10 | 7 | **9,10** |
| | b Monatsjournal | 8 | 9 | 7 | 6 | 9 | 8 | 8,05 |
| 5 Bericht | **a Druckbogen** | 10 | 8 | 8 | 8 | 9 | 8 | **8,70** |
| | b Jahresabrechnung | 8 | 9 | 9 | 8 | 8 | 6 | 8,15 |
| 6 Mehr | **a Sachregister** | 9 | 8 | 9 | 8 | 9 | 10 | **8,80** |
| | b Betriebszustand | 8 | 9 | 8 | 8 | 10 | 8 | 8,60 |
| 7 Ersteinrichtung | **a Erstes Blatt** | 10 | 8 | 9 | 9 | 9 | 10 | **9,15** |
| | b Nullpunkt | 8 | 10 | 9 | 7 | 8 | 7 | 8,35 |

### 1. Eingang — Empfehlung: a Fristensatz

| Kriterium | Begründung |
|---|---|
| A | Die nächste Entscheidung ist unmittelbar sichtbar. Der Nutzer muss keinen Kalender interpretieren. |
| B | Fristlineal, Wischweiche und Kilometersatz bilden eine zusammenhängende eigene Designsprache. |
| C | Volle Bildschirmbreite für Strecke und Fahrzweck. Die Datumsspalte aus b kostet wertvollen Platz. |
| D | Längere Ortsnamen können umbrechen; die beiden Wischrichtungen bleiben verständlich. |
| E | Die fällige Fahrt steht vor den weniger dringenden. Die Sammelaktion ist räumlich getrennt. |
| F | Ein einheitliches Fahrtzeilenmodell und eine abgeleitete Fristdarstellung genügen. |

**Aus b übernehmen:** den konkreten Sperrgrund bei unvollständigen Pflichtangaben.

**Unbedingt ändern:** Die Sammelaktion muss zuerst eine überprüfbare Zusammenfassung öffnen und erst im zweiten Schritt tatsächlich buchen. Bei zehn Fahrten, davon zwei unvollständig, muss die App eindeutig sagen, ob acht oder zehn verarbeitet werden.

Die Wischrichtung darf zudem nie der einzige Bedienweg sein. Ein versehentlicher Wisch braucht eine unmittelbar erreichbare Rücknahme mit sauberer Änderungsdokumentation.

### 2. Einordnen — Empfehlung: a Fahrtschein

| Kriterium | Begründung |
|---|---|
| A | Alle geschäftlichen Pflichtangaben sind im Beispiel gleichzeitig sichtbar und erreichbar. |
| B | Der Fahrtschein ist ein eigener, auf Vollständigkeit ausgerichteter Dokumenttyp. |
| C | Ort, Zweck und Geschäftspartner sind jeweils eigenständig beschriftet. Keine rätselhaften Symbolfelder. |
| D | Die horizontale Dreifachauswahl ist die Schwachstelle; bei langen Übersetzungen muss sie vertikal werden. |
| E | Die Hauptaktion nennt die tatsächliche Buchungsart. Das reduziert Fehlbestätigungen. |
| F | Ein dynamisches Formular ist einfacher zu testen als mehrere verschachtelte Auswahlzustände. |

**Aus b übernehmen:** den Wechsel der Hauptaktion von „Bestätigen“ zu beispielsweise „Geschäftspartner ergänzen“, solange etwas fehlt.

**Widerspruch zum Soll:** Ein gespeicherter Ort ist noch kein zuverlässiger Fahrzweck. Wer regelmäßig denselben Betrieb besucht, kann dort zur Abnahme, Reparatur, Besprechung oder privat erscheinen. Vorbelegung ja; ungeprüfte automatische Buchung nein.

Bei Auswahl „Privat“ müssen geschäftliche Eingabefelder verschwinden. Bei „Arbeitsweg“ braucht es eine eigene fachliche Behandlung, nicht bloß eine dritte Farbe.

### 3. Plus — Empfehlung: a Kilometerlade

| Kriterium | Begründung |
|---|---|
| A | Alle drei Kernaktionen sind ohne Zwischenmenü erreichbar. |
| B | Der aktuelle Fahrzeug- und Kilometerkontext macht das Plus zu einem Werkzeug statt zu einem generischen Aktionsmenü. |
| C | Große, getrennte Aktionen sind leichter erfassbar als drei gleichwertige Symbole. |
| D | Zweizeilige Beschreibungen verkraften längere Übersetzungen. |
| E | Der Nutzer sieht vor dem Eintrag, welches Fahrzeug betroffen ist. |
| F | Im Grundzustand genügt eine normale modale Werkzeugansicht mit drei Navigationseinstiegen. |

**Aus b übernehmen:** eine eigenständige Darstellung für die laufende Erfassung. Das ist kein konkurrierendes Gestaltungskonzept, sondern ein sinnvoller Folgezustand von a.

Den violetten Startknopf würde ich bei laufender Fahrt durch einen eindeutig anders bezeichneten Beenden-Knopf ersetzen.

**Nicht übernehmen:** den gelben Balken aus b ohne nachvollziehbares Bezugsmaximum. Ohne bekannte Gesamtstrecke hat eine halb gefüllte Streckenanzeige keine belastbare Aussage. Das wäre Dekoration.

### 4. Fahrten — Empfehlung: a Tachokette

**Das ist der stärkste Entwurf des gesamten Produkts.**

| Kriterium | Begründung |
|---|---|
| A | Die Frage „Wo fehlen Kilometer?“ lässt sich direkt im Fahrtverlauf beantworten. |
| B | Eine fortlaufende Kilometerkette ist wesentlich charakteristischer als eine weitere Liste mit Datum und Strecke. |
| C | Die Kilometerstände haben Vorrang vor erläuternden Informationen. |
| D | Kein enges Tabellenraster, deshalb mehr Spielraum bei langen Orts- und Zweckbezeichnungen. |
| E | Korrekturen und fehlende Kilometer befinden sich unmittelbar an der betroffenen Stelle. |
| F | Anspruchsvoller, weil Darstellung und Datenmodell dieselbe nachvollziehbare Reihenfolge garantieren müssen. |

**[S] Zahlenprüfung des Beispiels:**

| Vorgang | Kilometerstand |
|---|---:|
| Monatsanfang | 42.100,0 km |
| Erste Fahrt +22,4 km | 42.122,4 km |
| Ungeklärte Differenz +6,0 km | 42.128,4 km |
| Zweite Fahrt +22,6 km | 42.151,0 km |
| Gebuchte Strecke | 45,0 km |
| Veränderung des Tachostands | 51,0 km |

Genau diese Differenz muss Wegbuch seinem Nutzer erklären können.

**Aus b übernehmen:** den kompakten rechnerischen Monatsabschluss, aber als aufklappbaren Abschnitt oberhalb der Tachokette.

**Wichtiger fachlicher Einwand:** Die Prüfsummenkette darf nicht mit dem sichtbaren Kilometerverlauf verwechselt werden.

- Die Kilometerkette erklärt die zurückgelegte Strecke.
- Die Prüfsummenkette dokumentiert technische Veränderungen am Datenbestand.
- Das Änderungsprotokoll erklärt dem Menschen, was wann geändert wurde.

Das sind drei unterschiedliche Aufgaben.

**[G]** Eine ausschließlich lokal gespeicherte Prüfsummenkette beweist für sich genommen keine externe Unveränderbarkeit des gesamten Datenbestands. Sie ist deshalb ein technischer Bestandteil des Produkts, kein ausreichendes steuerliches Verkaufsargument.

### 5. Bericht — Empfehlung: a Druckbogen

| Kriterium | Begründung |
|---|---|
| A | Der Monatsbericht ist ohne vorgeschalteten Erstellungsassistenten erreichbar. |
| B | Die bereits vorhandene Druckvorschau macht den Bericht zu einem Ergebnis statt zu einem Formular. |
| C | Primäres PDF und sekundäres CSV sind klar unterschieden. |
| D | Die kompakte Vorschautabelle kann mit einer reduzierten Spaltenauswahl lokalisiert werden. |
| E | Vor dem Teilen sind Fahrzeug, Zeitraum, Anzahl der Fahrten und Änderungsanhang sichtbar. |
| F | Für die erste Version genügt ein gemeinsames Berichtsmodell für Vorschau und Export. |

**Aus b übernehmen:** die offengelegte Berechnung des Jahresvergleichs auf einem eigenen Folgebildschirm.

**[S] Rechenprüfung des vereinfachten Beispiels aus 5-b:**

| Rechengröße | Beispielwert |
|---|---:|
| Jahresfahrleistung | 10.000 km |
| Privatfahrten | 2.000 km |
| Privatanteil | 20 % |
| Angenommene jährliche Fahrzeugkosten | 10.000 € |
| Vereinfachter Fahrtenbuchansatz | 2.000 € |
| Angenommener Bruttolistenpreis | 40.000 € |
| Vereinfachter 1-%-Ansatz für zwölf Monate | 4.800 € |
| Unterschied der beiden Bemessungswerte | 2.800 € |

**[G]** Die fachlichen Voraussetzungen dieser vereinfachten Berechnung müssen vor einer Veröffentlichung steuerlich überprüft werden. Das Beispiel unterstellt insbesondere einen gewöhnlichen Verbrenner, keine zusätzlichen Arbeitswegansätze und zwölf volle Monate.

**2.800 € Unterschied sind ausdrücklich keine 2.800 € Steuerersparnis.** Diese Verwechslung wäre ein gravierender Vertrauensfehler.

Den Rechner würde ich außerdem erst freischalten, wenn die nötigen Fahrzeug- und Kostendaten vorhanden sind. Für Österreich gehört die deutsche 1-%-Berechnung nicht einfach übersetzt in die Oberfläche.

### 6. Mehr — Empfehlung: a Sachregister

| Kriterium | Begründung |
|---|---|
| A | Alle regelmäßig benötigten Einstellungen sind ohne Suchbewegung durch Werbeflächen erreichbar. |
| B | Die nummerierten Sachgruppen und Ist-Werte geben der Seite eine eigene Ordnung. |
| C | Die Zeilen sind ruhig, ohne unnötige Piktogramme, und der aktuelle Zustand ist lesbar. |
| D | Bei Platzmangel kann der Wert unter den Titel wechseln. |
| E | Datensicherung und Datenschutz sind nicht im Abo-Bereich versteckt. |
| F | Einfache, gut wiederverwendbare Einstellungszeilen mit wenigen Varianten. |

**Aus b übernehmen:** eine deutliche Sicherungswarnung, sobald ein relevanter ungesicherter Datenbestand vorhanden ist.

**[E] Produktentscheidung:** Die Sicherungswarnung sollte nicht bei jedem Öffnen der leeren App erscheinen. Sie gewinnt erst an Bedeutung, wenn tatsächlich etwas verloren gehen kann.

„Alles lokal“ ist ein starkes Argument gegen Kontozwang. Es kann gleichzeitig ein erhebliches Verlustrisiko sein. Wer das eine bewirbt und das andere versteckt, verkauft kein vertrauenswürdiges Fahrtenbuch.

Die im Entwurf gezeigte Tarifbeschreibung folgt bewusst der **Berichtsgrenze**. Eine Begrenzung der gesamten Erfassung auf 15 Fahrten wäre ein anderes, erheblich riskanteres Produktversprechen.

### 7. Ersteinrichtung — Empfehlung: a Erstes Blatt

| Kriterium | Begründung |
|---|---|
| A | Zwei notwendige Eingaben, ein vorbelegtes Datum und eine eindeutige Abschlussaktion. |
| B | Der Nutzer beginnt mit einem Fahrzeugnachweis, nicht mit einer Registrierung oder einer Werbepräsentation. |
| C | Kennzeichen und Gesamtkilometer sind visuell unmissverständlich. |
| D | Ein normales Zahlenfeld verarbeitet unterschiedlich lange Kilometerstände zuverlässiger als feste Einzelziffern. |
| E | Das Ablesedatum gibt dem Anfangsstand seinen notwendigen zeitlichen Bezug. |
| F | Standard-Eingabefelder, Zahlentastatur und Datumswahl genügen für die erste Version. |

**Aus b übernehmen:** den ausdrücklichen Hinweis, dass manuelle Einträge keinen Standortzugriff voraussetzen.

**Nicht übernehmen:** die fest auf fünf Ziffern ausgelegte Tachoanzeige. Sie sieht eigenständig aus, versagt aber beispielsweise bei einem Fahrzeug mit 184.300 km. Auch Einfügen, Korrigieren und größere Schrift würden dadurch unnötig kompliziert.

**[G]** Standort- und Bewegungserlaubnisse würde ich erst bei der bewussten Aktivierung der entsprechenden Funktion erklären und anfordern. Die erste manuelle Fahrt darf nicht davon abhängen.

---

### Abschließende Entscheidung

| Bildschirm | Bauentscheidung | Wichtigste Ergänzung |
|---|---|---|
| 1 Eingang | **1-a** | Sperrgrund für unvollständige Sammelbestätigung |
| 2 Einordnen | **2-a** | Hauptaktion zeigt konkret fehlende Angabe |
| 3 Plus | **3-a** | Laufzustand aus 3-b, ohne bedeutungslosen Balken |
| 4 Fahrten | **4-a** | Aufklappbare rechnerische Monatsübersicht |
| 5 Bericht | **5-a** | Jahresvergleich aus 5-b als eigener Folgebildschirm |
| 6 Mehr | **6-a** | Situative Sicherungswarnung aus 6-b |
| 7 Ersteinrichtung | **7-a** | Erklärung zum optionalen Standortzugriff |

Dass siebenmal a gewinnt, ist kein Gleichstand zwischen den Konzepten: Die a-Varianten lösen jeweils die häufigste Kernaufgabe, während die b-Varianten bewusst einen stärkeren Schwerpunkt auf einen Sonderzustand oder eine ergänzende Funktion legen. Mehrere dieser Sonderzustände sind dennoch wertvoll genug für die Umsetzung.

**[E] Vor der Freigabe bestehen vier verbindliche Prüfaufgaben:**

1. **Layout:** Alle 14 Entwürfe tatsächlich mit geladenen Schriften rendern. Die statischen HTML-Blöcke sind konzeptionell dimensioniert, nicht durch einen Browser-Screenshot oder einen automatisierten Überlauftest verifiziert.
2. **Zugänglichkeit:** Größere Systemschrift, lange Ortsnamen, schmalere iPhones und lange Übersetzungen testen. Die endgültige App braucht dynamische Zeilenhöhen und scrollbare Inhalte statt der hier verlangten festen Ausschnitte.
3. **Eigenständigkeit:** Nach Vorliegen echter Vergleichsbilder die sechs Aufbaupunkte erneut prüfen. Die interne Drei-von-sechs-Regel ist eine sinnvolle Entwurfsprüfung, aber keine garantierte App-Store-Freigabe.
4. **Fachlichkeit:** Fristlogik, Änderungsprotokoll, Kennzeichnung berechneter gegenüber abgelesenen Kilometerständen und Export gemeinsam prüfen. Diese vier Dinge sind wesentlich wichtiger als die letzte typografische Verfeinerung.

**Mein Gesamturteil:** Wegbuch sollte nicht versuchen, wie ein günstigerer automatischer Fahrtentracker auszusehen. Es sollte wie ein besonders verständliches, digital geführtes Fahrtenbuch aussehen. Die beiden entscheidenden Produktmerkmale dafür sind das **Fristlineal im Eingang und die Tachokette im Fahrtenbuch**. An diesen beiden Stellen entsteht eine eigene Identität mit unmittelbar erkennbarem Gebrauchswert.
