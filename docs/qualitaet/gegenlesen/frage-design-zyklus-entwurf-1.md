# Gegenlesen: frage-design-zyklus-entwurf-1

Stand: 2026-12-15 01:13 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-zyklus-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-zyklus-soll.md docs/qualitaet/gegenlesen/eingabe/zyklus/Heute-1.jpg docs/qualitaet/gegenlesen/eingabe/zyklus/Eintragen-1.jpg docs/qualitaet/gegenlesen/eingabe/zyklus/Kalender-1.jpg docs/qualitaet/gegenlesen/eingabe/zyklus/Verlauf-1.jpg docs/qualitaet/gegenlesen/eingabe/zyklus/Ich-1.jpg · geschätzte Kosten: 0.82 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil: Schnittmarke

**Inspiration:** Ein sorgfältig gesetzter deutscher Taschenkalender trifft auf die präzise Typografie gedruckter Fahrpläne – mit farbigen Datumsreitern, durchgehenden Zeitspannen und viel unbedruckter Fläche.

| Bestandteil | Entscheidung |
|---|---|
| Hauptschrift | **IBM Plex Sans**, 400/500/600 – sachlich, gut unterscheidbare Zeichen, auch für längere Beschriftungen |
| Überschriften | **Barlow Condensed**, 600/700 – schmale, kräftige Datumsangaben mit eigenständigem Schriftbild |
| Hauptfarbe | Tiefes Ultramarin statt der üblichen Pastellfarben von Zyklus-Apps |
| Zweitfarbe | Dunkles Petrol für geschätzte fruchtbare Tage |
| Akzent | Signalgelb, sparsam für den aktuellen Tag und die aktive Auswahl |
| Formensprache | Offene Flächen, Satzlinien, rechteckige Zeitbänder, kleine Ecken; ausschließlich die Menüleiste ist eine Pille |
| Markenzeichen 1 | **Datumsreiter:** gelber Abschnitt mit Wochentag und Datum, abgeschlossen durch eine doppelte Satzlinie |
| Markenzeichen 2 | **Datumsspange:** nach oben offene Klammer unter einem Zeitraum; vermittelt eine Schätzung statt eines vermeintlich exakten Termins |
| Markenzeichen 3 | **Zyklusband:** zusammenhängende, maßstäbliche Abschnitte statt einzelner Kreise oder Punkte |

```css
:root {
  --bg: #F2F5FA;
  --fg: #142641;
  --mute: #465B73;
  --ac: #193FB5;
  --ac2: #00636C;
  --ac3: #FFCF47;
  --card: #FFFFFF;
  --line: #A1B2C8;
  --radius: 28px;
  --font: "IBM Plex Sans", sans-serif;
  --font-head: "Barlow Condensed", sans-serif;
  --on-ac: #FFFFFF;
}
```

**Einordnung und verbindliche Entwurfsentscheidungen:**

- **Sicher:** Die Aufgabenstellung und das SOLL widersprechen sich beim Zyklus-Ring, bei der Position von „Eintragen“ und bei der Anzahl der Varianten. Ich folge dem konkreten Auftrag: kein Ring, Eintragen mittig, zwei Varianten je Bildschirm.
- **Aus dem Gedächtnis:** Beide Schriftfamilien sind über Google Fonts verfügbar und unterstützen mit den entsprechenden Zeichensätzen Deutsch und Polnisch. Für die fertige App würde ich die Schriftdateien lokal ausliefern. Die HTML-Blöcke setzen die zentral eingebundenen Schriften voraus.
- **Entwurf:** Alle zehn Ansichten verwenden zusammenhängende Beispieldaten. Heute ist Dienstag, der 15. Dezember 2026. Letzter Periodenbeginn: 1. Dezember. Die letzten drei abgeschlossenen Zyklen dauerten 29, 27 und 28 Tage. Der Mittelwert beträgt 28 Tage.
- **Bewusster Widerspruch zum SOLL:** Eine Spanne würde ich nicht erst ab mehr als sieben Tagen Schwankung zeigen. Auch bei regelmäßigen Zyklen ist der nächste Beginn keine Gewissheit. Die hier verwendete Spanne 28.–30. Dezember ist ein Gestaltungsbeispiel, kein medizinisch validiertes Prognoseintervall.
- **Darstellungsgrenze:** Statische Entwürfe, keine funktionsfähigen Formulare. Die sichtbaren Bedienfelder sind auf mindestens 44 pt ausgelegt. Tatsächliche Schriftmetriken, dynamische Schriftgrößen, polnische Übersetzungen und die Graustufen-Gegenprobe müssen am gerenderten Ergebnis geprüft werden.

## 2. Zehn Bildschirmvarianten

### 1-a Der nächste Termin: Eine typografische Datumsspange ersetzt den großen Kreis, während ein durchgehendes Wochenblatt und ein festes Aktionsband die Geschichten-Kacheln ablösen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="margin:48px 20px 0;display:flex;align-items:center;justify-content:space-between">
    <div style="background:var(--ac3);padding:7px 14px;border-right:5px double var(--fg);font:700 25px/1.2 var(--font-head)">DI 15</div>
    <div style="font:600 26px/1 var(--font-head)">Dezember 2026</div>
    <div style="color:var(--mute);font-size:14px">KW 51</div>
  </div>
  <div style="margin:14px 20px 0;display:grid;grid-template-columns:repeat(7,1fr);text-align:center;line-height:23px;font-size:14px;border-bottom:1px solid var(--line)">
    <div>Mo<br><b>14</b></div>
    <div style="background:var(--fg);color:var(--on-ac)">Di<br><b>15</b></div>
    <div>Mi<br><b>16</b></div><div>Do<br><b>17</b></div>
    <div>Fr<br><b>18</b></div><div>Sa<br><b>19</b></div><div>So<br><b>20</b></div>
  </div>
  <div style="margin:29px 20px 0">
    <div style="font-size:15px;font-weight:600;color:var(--mute);letter-spacing:1px">NÄCHSTE PERIODE · GESCHÄTZT</div>
    <div style="font:700 70px/1.12 var(--font-head);color:var(--ac)">28.–30. Dez.</div>
    <div style="height:10px;border:3px solid var(--ac);border-top:0"></div>
    <div style="display:flex;justify-content:space-between;margin-top:7px;color:var(--mute);font-size:14px">
      <span>In etwa 13–15 Tagen</span><span>Beginn</span>
    </div>
  </div>
  <div style="margin:24px 20px 0;padding:15px 0;border-top:1px solid var(--line);display:flex;align-items:center;gap:20px">
    <div style="font:700 48px/1 var(--font-head)">15<span style="font-size:22px">. Tag</span></div>
    <div style="border-left:3px solid var(--ac2);padding-left:12px;flex:1">
      <b style="color:var(--ac2)">Fruchtbare Tage</b>
      <div style="font-size:14px;margin-top:3px">Eisprung heute geschätzt</div>
    </div>
  </div>
  <div style="margin:4px 20px 0;background:var(--ac);color:var(--on-ac);padding:0 16px;line-height:54px;font-weight:600;display:flex;justify-content:space-between;border-radius:calc(var(--radius)/7)">
    <span>Periode hat begonnen</span><span style="font-size:23px">+</span>
  </div>
  <div style="margin:20px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;height:44px">
      <b style="font:600 25px var(--font-head)">Zuletzt eingetragen</b>
      <b style="color:var(--ac);font-size:14px;line-height:44px">Alle ansehen</b>
    </div>
    <div style="display:grid;grid-template-columns:76px 1fr;line-height:44px;border-top:1px solid var(--line);font-size:15px">
      <span style="color:var(--mute)">Heute</span><span>36,5 °C · Ausfluss wässrig</span>
    </div>
    <div style="display:grid;grid-template-columns:76px 1fr;line-height:44px;border-top:1px solid var(--line);font-size:15px">
      <span style="color:var(--mute)">14. Dez.</span><span>Gute Stimmung · LH-Test</span>
    </div>
    <div style="margin-top:10px;padding:13px 12px;background:var(--card);border-left:4px solid var(--ac3);font-size:14px">
      <b>Morgen, 07:00</b> · Temperatur messen
    </div>
    <div style="font-size:13px;color:var(--mute);margin-top:12px">Schätzungen sind nicht zur Verhütung geeignet.</div>
  </div>
  <div style="position:absolute;bottom:34px;left:10px;right:10px;display:grid;grid-template-columns:65px 78px 100px 72px 55px;text-align:center;line-height:54px;background:var(--fg);color:var(--on-ac);border-radius:var(--radius);overflow:hidden;font-size:14px">
    <b style="color:var(--ac3);text-decoration:underline;text-underline-offset:6px">Heute</b><span>Kalender</span><b style="background:var(--ac)">＋ Eintragen</b><span>Verlauf</span><span>Ich</span>
  </div>
</div>
```

### 1-b Das Tagesblatt: Eine vertikale Tageschronik mit seitlichem Datumsreiter und nachgeordnetem Prognoseband ersetzt die zentrale Kreisfläche und die horizontalen Inhaltskacheln.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="background:var(--fg);color:var(--on-ac);padding:48px 20px 24px">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <div style="background:var(--ac3);color:var(--fg);border-right:5px double var(--fg);padding:7px 14px;font:700 25px/1.2 var(--font-head)">DI 15</div>
      <span style="font-size:15px">Dezember 2026</span>
    </div>
    <div style="display:flex;align-items:flex-end;gap:17px;margin-top:18px">
      <div style="font:700 94px/.95 var(--font-head);color:var(--ac3)">15</div>
      <div style="padding-bottom:5px">
        <div style="font:600 29px/1.1 var(--font-head)">Zyklustag</div>
        <div style="margin-top:5px;font-size:15px">Fruchtbare Phase · geschätzt</div>
      </div>
    </div>
    <div style="margin-top:17px;display:grid;grid-template-columns:repeat(7,1fr);line-height:45px;text-align:center;font-size:15px;border-top:1px solid var(--line)">
      <span>14</span><b style="background:var(--ac3);color:var(--fg)">15</b><span>16</span><span>17</span><span>18</span><span>19</span><span>20</span>
    </div>
  </div>
  <div style="margin:20px">
    <div style="display:grid;grid-template-columns:68px 1fr;gap:14px">
      <div style="color:var(--mute);font-size:14px;padding-top:5px">Heute</div>
      <div style="padding-left:14px;border-left:3px solid var(--ac2)">
        <div style="font:600 25px/1.1 var(--font-head);color:var(--ac2)">Eisprung geschätzt</div>
        <div style="font-size:15px;margin-top:8px;line-height:1.4">Die fruchtbaren Tage liegen ungefähr zwischen 10. und 16. Dezember.</div>
      </div>
    </div>
    <div style="margin-top:19px;display:grid;grid-template-columns:68px 1fr;gap:14px">
      <div style="color:var(--mute);font-size:14px;line-height:26px">07:05</div>
      <div style="padding-left:14px;border-left:3px solid var(--line);font-size:15px;line-height:26px">
        <b>36,5 °C</b> · Ausfluss wässrig
        <div style="color:var(--mute)">Gestern: LH-Test eingetragen</div>
      </div>
    </div>
    <div style="margin-top:20px;background:var(--card);padding:16px;border-left:5px solid var(--ac)">
      <div style="font-size:14px;color:var(--mute)">Nächste Periode · Beginn geschätzt</div>
      <div style="display:flex;align-items:flex-end;justify-content:space-between">
        <div style="font:700 43px/1.13 var(--font-head);color:var(--ac)">28.–30. Dez.</div>
        <div style="font-size:14px;padding-bottom:4px">13–15 Tage</div>
      </div>
      <div style="height:7px;border:2px solid var(--ac);border-top:0"></div>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:48px;font-size:14px">
      <b>Morgen · 07:00</b><span>Temperatur messen</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;background:var(--ac);color:var(--on-ac);padding:0 15px;min-height:52px;border-radius:calc(var(--radius)/7)">
      <b>Periode hat begonnen</b><span style="font-size:22px">+</span>
    </div>
    <div style="margin-top:11px;font-size:13px;color:var(--mute)">Schätzungen sind nicht zur Verhütung geeignet.</div>
  </div>
  <div style="position:absolute;bottom:34px;left:10px;right:10px;display:grid;grid-template-columns:65px 78px 100px 72px 55px;text-align:center;line-height:54px;background:var(--fg);color:var(--on-ac);border-radius:var(--radius);overflow:hidden;font-size:14px">
    <b style="color:var(--ac3);text-decoration:underline;text-underline-offset:6px">Heute</b><span>Kalender</span><b style="background:var(--ac)">＋ Eintragen</b><span>Verlauf</span><span>Ich</span>
  </div>
</div>
```

### 2-a Der Setzkasten: Direkt beschriftete rechteckige Auswahlfelder unterschiedlicher Breite, ein seitlich gesetzter Tageskopf und eine feste Speicherzeile ersetzen das Raster runder Symbolknöpfe.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="margin:48px 20px 0;display:flex;align-items:center;justify-content:space-between">
    <div style="font:700 35px/1.15 var(--font-head)">Eintragen</div>
    <div style="color:var(--ac);font-size:15px;line-height:44px">Schließen</div>
  </div>
  <div style="margin:12px 20px 0;display:grid;grid-template-columns:48px 1fr 48px;text-align:center;line-height:48px;background:var(--fg);color:var(--on-ac)">
    <span style="font-size:24px">‹</span><b style="background:var(--ac3);color:var(--fg)">Di, 15. Dez. · Heute</b><span style="font-size:24px">›</span>
  </div>
  <div style="position:absolute;top:169px;bottom:113px;left:20px;right:20px;overflow:auto">
    <div style="font:600 24px/1.2 var(--font-head);margin-bottom:9px">Blutung</div>
    <div style="display:flex;gap:6px;flex-wrap:wrap;font-size:15px;text-align:center">
      <span style="background:var(--card);line-height:44px;padding:0 15px;border-bottom:2px solid var(--line)">Leicht</span>
      <span style="background:var(--card);line-height:44px;padding:0 15px;border-bottom:2px solid var(--line)">Mittel</span>
      <span style="background:var(--card);line-height:44px;padding:0 15px;border-bottom:2px solid var(--line)">Stark</span>
      <span style="background:var(--card);line-height:44px;padding:0 15px;border-bottom:2px solid var(--line)">Schmierblutung</span>
    </div>
    <div style="font:600 24px/1.2 var(--font-head);margin:17px 0 9px">Schmerz &amp; Körper</div>
    <div style="display:flex;gap:6px;flex-wrap:wrap;font-size:15px">
      <b style="background:var(--ac);color:var(--on-ac);line-height:46px;padding:0 12px">✓ Krämpfe</b>
      <b style="background:var(--ac);color:var(--on-ac);line-height:46px;padding:0 12px">✓ Kopfschmerz</b>
      <b style="background:var(--ac);color:var(--on-ac);line-height:46px;padding:0 12px">✓ Brustspannen</b>
      <span style="background:var(--card);line-height:44px;padding:0 12px;border-bottom:2px solid var(--line)">Rückenschmerz</span>
    </div>
    <div style="font:600 24px/1.2 var(--font-head);margin:17px 0 9px">Stimmung</div>
    <div style="display:flex;gap:6px;flex-wrap:wrap;font-size:15px">
      <span style="background:var(--card);line-height:44px;padding:0 13px;border-bottom:2px solid var(--line)">Gut</span>
      <span style="background:var(--card);line-height:44px;padding:0 13px;border-bottom:2px solid var(--line)">Ruhig</span>
      <span style="background:var(--card);line-height:44px;padding:0 13px;border-bottom:2px solid var(--line)">Gereizt</span>
      <span style="background:var(--card);line-height:44px;padding:0 13px;border-bottom:2px solid var(--line)">Traurig</span>
    </div>
    <div style="margin-top:17px;border-top:1px solid var(--line);font-size:15px">
      <div style="display:flex;justify-content:space-between;line-height:46px;border-bottom:1px solid var(--line)"><b>Ausfluss</b><span style="color:var(--ac)">Wässrig ›</span></div>
      <div style="display:flex;justify-content:space-between;line-height:46px;border-bottom:1px solid var(--line)"><b>Basaltemperatur</b><span style="color:var(--ac)">36,5 °C ›</span></div>
      <div style="display:flex;justify-content:space-between;line-height:46px;border-bottom:1px solid var(--line)"><b>LH- &amp; Schwangerschaftstest</b><span>+</span></div>
      <div style="line-height:46px;border-bottom:1px solid var(--line)">Sex &amp; Lust</div>
      <div style="line-height:46px;border-bottom:1px solid var(--line)">Schlaf &amp; Energie</div>
      <div style="line-height:46px;border-bottom:1px solid var(--line)">Verdauung</div>
      <div style="line-height:46px;border-bottom:1px solid var(--line)">Pille genommen</div>
      <div style="line-height:46px">Notiz hinzufügen</div>
    </div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;background:var(--card);border-top:1px solid var(--line);padding:14px 20px 34px;display:flex;align-items:center;justify-content:space-between">
    <div style="font-size:14px"><b>3 Änderungen</b><br><span style="color:var(--mute)">Heute, 15. Dez.</span></div>
    <b style="background:var(--ac);color:var(--on-ac);line-height:52px;padding:0 30px;border-radius:calc(var(--radius)/7)">Speichern</b>
  </div>
</div>
```

### 2-b Die Schnellliste: Eine persönliche Ankreuzliste mit zuletzt verwendeten Einträgen, darunter ein aufklappbares Sachregister, ersetzt die gleichgewichtete Sammlung von Symbolgruppen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="background:var(--fg);color:var(--on-ac);padding:47px 20px 18px">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <div style="font:700 34px/1 var(--font-head)">Tagesprotokoll</div>
      <span style="line-height:44px;font-size:15px">Schließen</span>
    </div>
    <div style="display:flex;align-items:center;gap:12px;margin-top:10px">
      <b style="background:var(--ac3);color:var(--fg);padding:0 13px;line-height:46px;border-right:5px double var(--fg)">DI 15</b>
      <div style="flex:1;line-height:44px">Dezember 2026</div>
      <span style="line-height:44px;font-size:14px">Tag ändern</span>
    </div>
  </div>
  <div style="position:absolute;top:181px;bottom:111px;left:20px;right:20px;overflow:auto">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:600 25px/1.1 var(--font-head)">Oft eingetragen</b>
      <span style="color:var(--ac);line-height:44px;font-size:14px">Anpassen</span>
    </div>
    <div style="background:var(--card);font-size:16px">
      <div style="display:grid;grid-template-columns:46px 1fr;line-height:49px;border-bottom:1px solid var(--line)">
        <b style="text-align:center;background:var(--ac);color:var(--on-ac)">✓</b><b style="padding-left:15px">Krämpfe</b>
      </div>
      <div style="display:grid;grid-template-columns:46px 1fr;line-height:49px;border-bottom:1px solid var(--line)">
        <b style="text-align:center;background:var(--ac);color:var(--on-ac)">✓</b><b style="padding-left:15px">Kopfschmerz</b>
      </div>
      <div style="display:grid;grid-template-columns:46px 1fr;line-height:49px;border-bottom:1px solid var(--line)">
        <b style="text-align:center;background:var(--ac);color:var(--on-ac)">✓</b><b style="padding-left:15px">Brustspannen</b>
      </div>
      <div style="display:grid;grid-template-columns:46px 1fr;line-height:49px">
        <span style="text-align:center;color:var(--ac);font-size:22px;border-right:1px solid var(--line)">+</span><span style="padding-left:15px">Müde</span>
      </div>
    </div>
    <div style="margin-top:21px;font:600 25px/1.2 var(--font-head)">Nach Bereich</div>
    <div style="margin-top:9px;border-top:2px solid var(--fg);font-size:15px">
      <div style="display:flex;justify-content:space-between;line-height:48px;border-bottom:1px solid var(--line)"><b>Blutung</b><span style="color:var(--ac)">Auswählen ›</span></div>
      <div style="display:flex;justify-content:space-between;line-height:48px;border-bottom:1px solid var(--line)"><b>Schmerz, Körper &amp; Stimmung</b><span style="color:var(--ac)">3 ›</span></div>
      <div style="display:flex;justify-content:space-between;line-height:48px;border-bottom:1px solid var(--line)"><b>Ausfluss</b><span style="color:var(--ac)">Wässrig ›</span></div>
      <div style="display:flex;justify-content:space-between;line-height:48px;border-bottom:1px solid var(--line)"><b>Temperatur</b><span style="color:var(--ac)">36,5 °C ›</span></div>
      <div style="line-height:48px;border-bottom:1px solid var(--line)">LH-Test &amp; Schwangerschaftstest</div>
      <div style="line-height:48px;border-bottom:1px solid var(--line)">Sex &amp; Lust</div>
      <div style="line-height:48px;border-bottom:1px solid var(--line)">Schlaf, Energie &amp; Verdauung</div>
      <div style="line-height:48px;border-bottom:1px solid var(--line)">Pille genommen</div>
      <div style="line-height:48px">Notiz schreiben</div>
    </div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;padding:13px 20px 34px;background:var(--card);border-top:1px solid var(--line)">
    <div style="display:grid;grid-template-columns:94px 1fr;line-height:52px;text-align:center">
      <b style="background:var(--ac3);color:var(--fg)">3 neu</b>
      <b style="background:var(--ac);color:var(--on-ac)">Einträge speichern</b>
    </div>
  </div>
</div>
```

**Hinweis zu Bildschirm 2:** Beide Varianten sind modale Eingabeblätter. Die Speicherzeile ersetzt während der Eingabe bewusst die untere Menüleiste. Die weiteren Kategorien sind innerhalb des Blatts scrollbar; der Speicherknopf bleibt stehen. Die drei ausgewählten Beschwerden zeigen einen noch nicht gespeicherten Entwurf.

### 3-a Der Bänderkalender: Zusammenhängende Zeitbänder, eine flächige Monatsmatrix und ein zweigeteilter Tagesinspektor ersetzen die gepunkteten Einzelkreise und die abgesetzte Informationskarte.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="margin:48px 20px 0;display:grid;grid-template-columns:1fr 48px 48px;align-items:center">
    <b style="font:700 35px/1.15 var(--font-head)">Dezember 2026</b>
    <span style="line-height:48px;text-align:center;font-size:28px;color:var(--ac)">‹</span>
    <span style="line-height:48px;text-align:center;font-size:28px;color:var(--ac)">›</span>
  </div>
  <div style="margin:12px 20px 0">
    <div style="display:grid;grid-template-columns:repeat(7,1fr);text-align:center;font-size:13px;color:var(--mute);line-height:29px">
      <span>MO</span><span>DI</span><span>MI</span><span>DO</span><span>FR</span><span>SA</span><span>SO</span>
    </div>
    <div style="display:grid;grid-template-columns:repeat(7,1fr);grid-auto-rows:47px;line-height:47px;text-align:center;font-size:16px;background:var(--card);border-top:2px solid var(--fg);border-bottom:2px solid var(--fg)">
      <span style="color:var(--mute)">30</span>
      <div style="grid-column:span 5;display:grid;grid-template-columns:repeat(5,1fr);background:var(--ac);color:var(--on-ac)">
        <b>1</b><b>2</b><b>3</b><b>4</b><b>5</b>
      </div>
      <span>6</span>
      <span>7</span><span>8</span><span>9</span>
      <div style="grid-column:span 4;display:grid;grid-template-columns:repeat(4,1fr);background:var(--ac2);color:var(--on-ac)">
        <span>10</span><span>11</span><span>12</span><span>13</span>
      </div>
      <u style="background:var(--ac2);color:var(--on-ac);text-underline-offset:5px">14</u>
      <b style="background:var(--ac3);color:var(--fg);border-bottom:5px solid var(--ac2);line-height:42px">15*</b>
      <span style="background:var(--ac2);color:var(--on-ac)">16</span>
      <span>17</span><span>18</span><span>19</span><span>20</span>
      <span>21</span><span>22</span><span>23</span><span>24</span><span>25</span><span>26</span><span>27</span>
      <div style="grid-column:span 3;display:grid;grid-template-columns:repeat(3,1fr);border:2px dashed var(--ac);color:var(--ac);line-height:43px">
        <b>28</b><b>29</b><b>30</b>
      </div>
      <span>31</span><span style="color:var(--mute)">1</span><span style="color:var(--mute)">2</span><span style="color:var(--mute)">3</span>
    </div>
    <div style="margin-top:14px;font-size:13px;display:flex;gap:9px 16px;flex-wrap:wrap">
      <span><b style="display:inline-block;background:var(--ac);width:17px;height:10px"></b> Periode</span>
      <span><b style="display:inline-block;border:2px dashed var(--ac);width:15px;height:8px"></b> Beginn geschätzt</span>
      <span><b style="display:inline-block;background:var(--ac2);width:17px;height:10px"></b> Fruchtbar geschätzt</span>
      <span><b>*</b> Eisprung geschätzt</span>
      <span><u>14</u> Mit Eintrag</span>
    </div>
    <div style="margin-top:18px;padding-top:13px;border-top:1px solid var(--line);display:grid;grid-template-columns:72px 1fr;gap:13px">
      <div style="background:var(--ac3);border-right:5px double var(--fg);text-align:center;padding:7px 0;align-self:start">
        <div style="font-size:13px">DI</div><b style="font:700 36px/1 var(--font-head)">15</b>
      </div>
      <div>
        <b style="font:600 24px/1.1 var(--font-head)">Zyklustag 15</b>
        <div style="font-size:15px;color:var(--ac2);margin-top:5px">Eisprung heute geschätzt</div>
        <div style="font-size:14px;margin-top:4px">36,5 °C · Wässriger Ausfluss</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:1fr 1fr;gap:7px;margin-top:17px;text-align:center;font-size:14px;font-weight:600">
      <div style="line-height:48px;background:var(--ac);color:var(--on-ac)">Tag bearbeiten</div>
      <div style="line-height:46px;border:1px solid var(--ac);color:var(--ac)">Periodentage ändern</div>
    </div>
    <div style="margin-top:14px;font-size:14px;color:var(--mute)">Nächster Beginn: 28.–30. Dez. · geschätzt</div>
    <div style="margin-top:7px;font-size:13px;color:var(--mute)">Nicht zur Verhütung geeignet.</div>
  </div>
  <div style="position:absolute;bottom:34px;left:10px;right:10px;display:grid;grid-template-columns:65px 78px 100px 72px 55px;text-align:center;line-height:54px;background:var(--fg);color:var(--on-ac);border-radius:var(--radius);overflow:hidden;font-size:14px">
    <span>Heute</span><b style="color:var(--ac3);text-decoration:underline;text-underline-offset:6px">Kalender</b><b style="background:var(--ac)">＋ Eintragen</b><span>Verlauf</span><span>Ich</span>
  </div>
</div>
```

### 3-b Das Wochenregister: Ein um neunzig Grad gedrehtes Kalenderraster mit Kalenderwochen als Spalten, vertikalen Zeitstreifen und einem Bearbeitungsfeld im Kopf ersetzt den üblichen Monatsaufbau.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:47px 20px 15px;background:var(--fg);color:var(--on-ac)">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:700 34px/1.2 var(--font-head)">Dezember</b>
      <span style="font-size:15px">2026</span>
      <div style="display:flex;font-size:26px;text-align:center">
        <span style="width:46px;line-height:46px">‹</span><span style="width:46px;line-height:46px">›</span>
      </div>
    </div>
    <div style="margin-top:10px;display:flex;justify-content:space-between;align-items:center">
      <div><b>Do, 3. Dezember</b><div style="font-size:14px;margin-top:4px">Periode · Tag 3 · Mittel</div></div>
      <b style="background:var(--ac3);color:var(--fg);padding:0 13px;line-height:46px;font-size:14px">Bearbeiten</b>
    </div>
  </div>
  <div style="margin:16px 20px 0">
    <div style="display:grid;grid-template-columns:50px repeat(5,1fr);text-align:center;font-size:13px;color:var(--mute);line-height:25px">
      <span>KW</span><b>49</b><b>50</b><b>51</b><b>52</b><b>53</b>
    </div>
    <div style="display:grid;grid-template-columns:50px repeat(5,1fr);grid-template-rows:repeat(7,45px);grid-auto-flow:column;text-align:center;line-height:45px;font-size:16px;background:var(--card);border-top:2px solid var(--fg)">
      <div style="grid-row:span 7;display:grid;grid-template-rows:repeat(7,45px);background:var(--bg);font-size:14px;color:var(--mute);text-align:left">
        <span>Mo</span><span>Di</span><span>Mi</span><span>Do</span><span>Fr</span><span>Sa</span><span>So</span>
      </div>
      <span style="color:var(--mute)">30</span>
      <b style="background:var(--ac);color:var(--on-ac)">1</b>
      <b style="background:var(--ac);color:var(--on-ac)">2</b>
      <b style="background:var(--ac3);color:var(--fg)">3</b>
      <b style="background:var(--ac);color:var(--on-ac)">4</b>
      <b style="background:var(--ac);color:var(--on-ac)">5</b>
      <span>6</span>
      <span>7</span><span>8</span><span>9</span>
      <div style="grid-row:span 4;display:grid;grid-template-rows:repeat(4,45px);background:var(--ac2);color:var(--on-ac)">
        <span>10</span><span>11</span><span>12</span><span>13</span>
      </div>
      <div style="grid-row:span 3;display:grid;grid-template-rows:repeat(3,45px);background:var(--ac2);color:var(--on-ac)">
        <u style="text-underline-offset:5px">14</u><b style="border-left:5px solid var(--ac3)">15*</b><span>16</span>
      </div>
      <span>17</span><span>18</span><span>19</span><span>20</span>
      <span>21</span><span>22</span><span>23</span><span>24</span><span>25</span><span>26</span><span>27</span>
      <div style="grid-row:span 3;display:grid;grid-template-rows:repeat(3,43px);border:2px dashed var(--ac);color:var(--ac)">
        <b>28</b><b>29</b><b>30</b>
      </div>
      <span>31</span><span style="color:var(--mute)">1</span><span style="color:var(--mute)">2</span><span style="color:var(--mute)">3</span>
    </div>
    <div style="display:flex;flex-wrap:wrap;gap:8px 15px;margin-top:13px;font-size:13px">
      <span style="color:var(--ac);font-weight:600">■ Periode</span>
      <span style="color:var(--ac2);font-weight:600">■ Fruchtbar geschätzt</span>
      <span>* Eisprung geschätzt</span><span><u>14</u> Eintrag</span>
      <span style="border-bottom:2px dashed var(--ac)">Beginn geschätzt</span>
    </div>
    <div style="margin-top:15px;border-top:1px solid var(--line);display:flex;align-items:center;justify-content:space-between;min-height:51px">
      <b style="font-size:15px">28.–30. Dez. geschätzt</b>
      <b style="color:var(--ac);font-size:14px;line-height:45px">Zu heute</b>
    </div>
    <div style="line-height:46px;text-align:center;background:var(--ac);color:var(--on-ac);font-weight:600">Periodentage bearbeiten</div>
    <div style="font-size:13px;color:var(--mute);margin-top:10px">Nicht zur Verhütung geeignet.</div>
  </div>
  <div style="position:absolute;bottom:34px;left:10px;right:10px;display:grid;grid-template-columns:65px 78px 100px 72px 55px;text-align:center;line-height:54px;background:var(--fg);color:var(--on-ac);border-radius:var(--radius);overflow:hidden;font-size:14px">
    <span>Heute</span><b style="color:var(--ac3);text-decoration:underline;text-underline-offset:6px">Kalender</b><b style="background:var(--ac)">＋ Eintragen</b><span>Verlauf</span><span>Ich</span>
  </div>
</div>
```

### 4-a Die Zyklusbänder: Ein gemeinsames maßstäbliches Balkendiagramm, ein zusammenhängender Kennzahlensatz und eine eigene Berichtszeile ersetzen Durchschnittskarten und wiederholte Punktreihen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="margin:48px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:700 37px/1.15 var(--font-head)">Verlauf</b>
      <b style="color:var(--ac);font-size:14px;line-height:46px">3 Zyklen auswählen ›</b>
    </div>
    <div style="margin-top:15px;font-size:14px;color:var(--mute);letter-spacing:1px">SEPTEMBER – NOVEMBER 2026</div>
    <div style="margin-top:6px;display:flex;align-items:baseline;gap:10px">
      <b style="font:700 62px/1.08 var(--font-head);color:var(--ac)">28 Tage</b>
      <span style="font-size:16px">im Mittel</span>
    </div>
    <div style="font-size:15px;line-height:1.5">Zyklen zwischen <b>27 und 29 Tagen</b>.<br>Die Blutung dauerte im Mittel <b>5 Tage</b>.</div>
    <div style="margin-top:24px;border-top:2px solid var(--fg);padding-top:12px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font:600 25px/1.2 var(--font-head)">Länge je Zyklus</b>
        <span style="font-size:13px;color:var(--mute)">Tage</span>
      </div>
      <div style="margin:10px 38px 0 68px;display:flex;justify-content:space-between;color:var(--mute);font-size:12px">
        <span>0</span><span>10</span><span>20</span><span>30</span>
      </div>
      <div style="display:grid;grid-template-columns:68px 1fr 38px;align-items:center;min-height:44px;font-size:14px">
        <span>3. Nov.</span>
        <div style="height:20px;background:var(--card)"><div style="width:93.333%;height:100%;background:var(--fg)"><div style="height:100%;width:17.857%;background:var(--ac)"></div></div></div>
        <b style="text-align:right">28</b>
      </div>
      <div style="display:grid;grid-template-columns:68px 1fr 38px;align-items:center;min-height:44px;font-size:14px">
        <span>7. Okt.</span>
        <div style="height:20px;background:var(--card)"><div style="width:90%;height:100%;background:var(--fg)"><div style="height:100%;width:14.815%;background:var(--ac)"></div></div></div>
        <b style="text-align:right">27</b>
      </div>
      <div style="display:grid;grid-template-columns:68px 1fr 38px;align-items:center;min-height:44px;font-size:14px">
        <span>8. Sept.</span>
        <div style="height:20px;background:var(--card)"><div style="width:96.667%;height:100%;background:var(--fg)"><div style="height:100%;width:20.69%;background:var(--ac)"></div></div></div>
        <b style="text-align:right">29</b>
      </div>
      <div style="display:flex;gap:20px;font-size:13px;margin-top:5px">
        <span><b style="color:var(--ac)">■</b> Blutung</span><span>■ Übrige Zyklustage</span>
      </div>
      <div style="margin-top:12px;font-size:14px;color:var(--mute)">Aktuell: Tag 15 seit dem 1. Dezember</div>
    </div>
    <div style="margin-top:21px;border-top:1px solid var(--line);padding-top:13px">
      <b style="font:600 24px/1.15 var(--font-head)">Vor der Periode</b>
      <div style="display:flex;justify-content:space-between;line-height:35px;font-size:15px"><span>Kopfschmerz</span><b>2 von 3 Zyklen</b></div>
      <div style="display:flex;justify-content:space-between;line-height:30px;font-size:15px"><span>Brustspannen</span><b>2 von 3 Zyklen</b></div>
    </div>
    <div style="display:grid;grid-template-columns:1fr 68px;text-align:center;line-height:50px;margin-top:15px;font-size:15px">
      <b style="background:var(--ac);color:var(--on-ac)">Bericht für die Ärztin · PDF</b>
      <b style="border:1px solid var(--ac);color:var(--ac);line-height:48px">CSV</b>
    </div>
    <div style="margin-top:7px;color:var(--mute);font-size:13px">Die letzten 3 Zyklen sind kostenlos.</div>
  </div>
  <div style="position:absolute;bottom:34px;left:10px;right:10px;display:grid;grid-template-columns:65px 78px 100px 72px 55px;text-align:center;line-height:54px;background:var(--fg);color:var(--on-ac);border-radius:var(--radius);overflow:hidden;font-size:14px">
    <span>Heute</span><span>Kalender</span><b style="background:var(--ac)">＋ Eintragen</b><b style="color:var(--ac3);text-decoration:underline;text-underline-offset:6px">Verlauf</b><span>Ich</span>
  </div>
</div>
```

### 4-b Das Praxisblatt: Eine druckähnliche Berichtsvorschau mit tabellarischen Messwerten, gesondertem Beschwerdevergleich und prominentem PDF-Zugang ersetzt die chronologische Kartenansicht.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="margin:48px 20px 0;display:flex;justify-content:space-between;align-items:center">
    <b style="font:700 36px/1.1 var(--font-head)">Mein Verlauf</b>
    <b style="color:var(--ac);line-height:46px;font-size:14px">Zeitraum ›</b>
  </div>
  <div style="margin:14px 20px 0;background:var(--card);border-top:7px solid var(--ac);padding:17px 15px 15px">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:600 28px/1.1 var(--font-head)">Zyklusbericht</b>
      <span style="background:var(--ac3);padding:5px 8px;font-size:13px;font-weight:600">3 Zyklen</span>
    </div>
    <div style="margin-top:5px;color:var(--mute);font-size:14px">8. September bis 30. November 2026</div>
    <div style="margin-top:19px;display:grid;grid-template-columns:1fr 70px 78px;border-bottom:2px solid var(--fg);font-size:13px;color:var(--mute);line-height:29px">
      <span>Beginn</span><span style="text-align:right">Zyklus</span><span style="text-align:right">Blutung</span>
    </div>
    <div style="display:grid;grid-template-columns:1fr 70px 78px;line-height:43px;border-bottom:1px solid var(--line);font-size:15px">
      <span>8. Sept.</span><b style="text-align:right">29 T.</b><span style="text-align:right">6 T.</span>
    </div>
    <div style="display:grid;grid-template-columns:1fr 70px 78px;line-height:43px;border-bottom:1px solid var(--line);font-size:15px">
      <span>7. Okt.</span><b style="text-align:right">27 T.</b><span style="text-align:right">4 T.</span>
    </div>
    <div style="display:grid;grid-template-columns:1fr 70px 78px;line-height:43px;border-bottom:1px solid var(--line);font-size:15px">
      <span>3. Nov.</span><b style="text-align:right">28 T.</b><span style="text-align:right">5 T.</span>
    </div>
    <div style="display:grid;grid-template-columns:1fr 70px 78px;line-height:43px;color:var(--ac);font-size:15px">
      <b>Mittelwert</b><b style="text-align:right">28 T.</b><b style="text-align:right">5 T.</b>
    </div>
    <div style="font-size:14px;padding:10px 0;border-top:2px solid var(--fg)">Kürzester und längster Zyklus: 27–29 Tage.</div>
    <div style="font:600 23px/1.2 var(--font-head);margin-top:11px">Beschwerden vor der Periode</div>
    <div style="margin-top:9px;display:grid;grid-template-columns:125px 1fr 39px;gap:8px;align-items:center;font-size:14px;min-height:31px">
      <span>Kopfschmerz</span><div style="height:11px;background:var(--bg)"><div style="height:100%;width:66.667%;background:var(--ac2)"></div></div><b>2/3</b>
    </div>
    <div style="display:grid;grid-template-columns:125px 1fr 39px;gap:8px;align-items:center;font-size:14px;min-height:31px">
      <span>Brustspannen</span><div style="height:11px;background:var(--bg)"><div style="height:100%;width:66.667%;background:var(--ac2)"></div></div><b>2/3</b>
    </div>
    <div style="margin-top:12px;color:var(--mute);font-size:13px;line-height:1.4">Eigene Einträge, keine Diagnose.<br>Nicht zur Verhütung geeignet.</div>
  </div>
  <div style="margin:13px 20px 0;display:grid;grid-template-columns:1fr 68px;gap:8px;text-align:center;font-size:15px">
    <b style="background:var(--ac);color:var(--on-ac);line-height:51px">PDF erstellen</b>
    <b style="color:var(--ac);border:1px solid var(--ac);line-height:49px">CSV</b>
  </div>
  <div style="margin:9px 20px 0;color:var(--mute);font-size:13px">Kostenlos für die letzten drei Zyklen.</div>
  <div style="position:absolute;bottom:34px;left:10px;right:10px;display:grid;grid-template-columns:65px 78px 100px 72px 55px;text-align:center;line-height:54px;background:var(--fg);color:var(--on-ac);border-radius:var(--radius);overflow:hidden;font-size:14px">
    <span>Heute</span><span>Kalender</span><b style="background:var(--ac)">＋ Eintragen</b><b style="color:var(--ac3);text-decoration:underline;text-underline-offset:6px">Verlauf</b><span>Ich</span>
  </div>
</div>
```

### 5-a Die Werkbank: Direkt veränderbare Ziele, nebeneinandergesetzte Längeneinstellungen und ein eigener Datenbereich ersetzen Profilkopf, Werbebanner und die durchgehende Symbolliste.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="margin:48px 20px 0;display:flex;justify-content:space-between;align-items:center">
    <b style="font:700 36px/1.2 var(--font-head)">Mein Zyklusbuch</b>
    <span style="font-size:13px;color:var(--mute)">Ohne Konto</span>
  </div>
  <div style="position:absolute;top:115px;bottom:104px;left:20px;right:20px;overflow:auto">
    <div style="font:600 24px/1.15 var(--font-head)">Mein Ziel</div>
    <div style="margin-top:10px;display:grid;grid-template-columns:1fr 1fr;font-size:15px;line-height:21px;text-align:center">
      <div style="border:1px solid var(--ac);color:var(--ac);padding:13px 5px;display:flex;align-items:center;justify-content:center">Zyklus verfolgen</div>
      <b style="background:var(--ac);color:var(--on-ac);padding:13px 5px;display:flex;align-items:center;justify-content:center">✓ Schwanger werden</b>
    </div>
    <div style="font:600 24px/1.15 var(--font-head);margin-top:23px">Übliche Längen</div>
    <div style="display:grid;grid-template-columns:1fr 1fr;gap:18px;margin-top:11px">
      <div style="border-top:2px solid var(--fg);padding-top:9px">
        <span style="font-size:14px;color:var(--mute)">Zyklus</span>
        <div style="display:flex;align-items:center;justify-content:space-between;min-height:47px">
          <b style="font:600 29px var(--font-head)">28 Tage</b><span style="font-size:22px;color:var(--ac)">›</span>
        </div>
      </div>
      <div style="border-top:2px solid var(--fg);padding-top:9px">
        <span style="font-size:14px;color:var(--mute)">Periode</span>
        <div style="display:flex;align-items:center;justify-content:space-between;min-height:47px">
          <b style="font:600 29px var(--font-head)">5 Tage</b><span style="font-size:22px;color:var(--ac)">›</span>
        </div>
      </div>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;padding:13px 0;border-top:1px solid var(--line);gap:10px">
      <div style="font-size:15px;flex:1"><b>Fruchtbare Tage</b><div style="color:var(--mute);font-size:14px;margin-top:3px">Geschätzt anzeigen</div></div>
      <div style="display:grid;grid-template-columns:52px 52px;line-height:44px;text-align:center;font-size:14px">
        <span style="background:var(--card)">Aus</span><b style="background:var(--ac2);color:var(--on-ac)">Ein</b>
      </div>
    </div>
    <div style="border-top:1px solid var(--line);display:flex;justify-content:space-between;align-items:center;min-height:51px;font-size:15px">
      <b>Erinnerungen</b><span style="color:var(--ac)">2 aktiv ›</span>
    </div>
    <div style="border-top:1px solid var(--line);display:flex;justify-content:space-between;align-items:center;min-height:51px;font-size:15px">
      <b>Sprache</b><span style="color:var(--ac)">Deutsch ›</span>
    </div>
    <div style="margin-top:14px;padding:15px;background:var(--fg);color:var(--on-ac)">
      <b style="font:600 24px/1.15 var(--font-head)">Meine Daten</b>
      <div style="font-size:14px;margin-top:6px;line-height:1.4">Einträge auf diesem iPhone. Du entscheidest, was du exportierst.</div>
      <div style="display:flex;justify-content:space-between;margin-top:9px;align-items:center;font-size:14px">
        <b style="color:var(--ac3);line-height:46px">Daten sichern</b>
        <span style="line-height:46px;text-decoration:underline">Daten löschen</span>
      </div>
    </div>
    <div style="line-height:48px;border-bottom:1px solid var(--line);font-size:15px">Abo verwalten</div>
    <div style="line-height:48px;font-size:15px">Datenschutz &amp; Hinweise</div>
  </div>
  <div style="position:absolute;bottom:34px;left:10px;right:10px;display:grid;grid-template-columns:65px 78px 100px 72px 55px;text-align:center;line-height:54px;background:var(--fg);color:var(--on-ac);border-radius:var(--radius);overflow:hidden;font-size:14px">
    <span>Heute</span><span>Kalender</span><b style="background:var(--ac)">＋ Eintragen</b><span>Verlauf</span><b style="color:var(--ac3);text-decoration:underline;text-underline-offset:6px">Ich</b>
  </div>
</div>
```

### 5-b Der Datentresor: Die lokale Datenhaltung bildet das Hauptelement, während ein kompakter Einstellungsbogen und ein eigener Verwaltungsabschluss das klassische Profil mit Abo-Werbung ersetzen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="background:var(--fg);color:var(--on-ac);padding:48px 20px 18px">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:600 23px/1.2 var(--font-head)">Mein Zyklusbuch</b>
      <span style="border-left:4px solid var(--ac3);padding-left:9px;font-size:14px">Ohne Konto</span>
    </div>
    <div style="font:700 43px/1.03 var(--font-head);margin-top:17px">Deine Einträge.<br><span style="color:var(--ac3)">Auf diesem iPhone.</span></div>
    <div style="font-size:14px;line-height:1.4;margin-top:12px">Kein Benutzerkonto. Keine Übertragung an unsere Server.</div>
    <div style="margin-top:15px;display:flex;justify-content:space-between;align-items:center;font-size:14px">
      <b style="background:var(--ac3);color:var(--fg);padding:0 15px;line-height:46px">Daten sichern</b>
      <span style="line-height:46px;text-decoration:underline">Export &amp; Datenschutz</span>
    </div>
  </div>
  <div style="position:absolute;top:306px;left:20px;right:20px;bottom:105px;overflow:auto">
    <div style="font:600 26px/1.2 var(--font-head)">So nutze ich die App</div>
    <div style="margin-top:13px;display:grid;grid-template-columns:100px 1fr;align-items:center;min-height:51px;border-top:2px solid var(--fg);font-size:15px">
      <span style="color:var(--mute)">Ziel</span><b style="color:var(--ac);text-align:right">Schwanger werden ›</b>
    </div>
    <div style="display:grid;grid-template-columns:100px 1fr;align-items:center;min-height:51px;border-top:1px solid var(--line);font-size:15px">
      <span style="color:var(--mute)">Längen</span><b style="text-align:right">Zyklus 28 · Periode 5 Tage ›</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:65px;gap:12px;border-top:1px solid var(--line)">
      <div style="font-size:15px;flex:1">Fruchtbare Tage<br><span style="color:var(--mute);font-size:14px">Geschätzt</span></div>
      <div style="display:grid;grid-template-columns:48px 48px;line-height:44px;text-align:center;font-size:14px">
        <span style="background:var(--card)">Aus</span><b style="background:var(--ac2);color:var(--on-ac)">Ein</b>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:52px;border-top:1px solid var(--line);font-size:15px">
      <span>Erinnerungen</span><b style="color:var(--ac)">2 aktiv ›</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:52px;border-top:1px solid var(--line);font-size:15px">
      <span>Sprache</span><b style="color:var(--ac)">Deutsch ›</b>
    </div>
    <div style="margin-top:18px;font:600 24px/1.2 var(--font-head)">Verwaltung</div>
    <div style="margin-top:9px;display:flex;justify-content:space-between;align-items:center;min-height:48px;border-top:2px solid var(--fg);font-size:15px">
      <b>Abo verwalten</b><span style="color:var(--ac)">Öffnen ›</span>
    </div>
    <div style="line-height:48px;border-top:1px solid var(--line);font-size:15px">Hinweise &amp; Hilfe</div>
    <div style="margin-top:13px;border:1px solid var(--fg);text-align:center;line-height:48px;font-size:15px">Alle Einträge löschen …</div>
    <div style="font-size:13px;color:var(--mute);line-height:1.4;margin:12px 0">Vor dem Löschen ist eine Bestätigung erforderlich.</div>
  </div>
  <div style="position:absolute;bottom:34px;left:10px;right:10px;display:grid;grid-template-columns:65px 78px 100px 72px 55px;text-align:center;line-height:54px;background:var(--fg);color:var(--on-ac);border-radius:var(--radius);overflow:hidden;font-size:14px">
    <span>Heute</span><span>Kalender</span><b style="background:var(--ac)">＋ Eintragen</b><span>Verlauf</span><b style="color:var(--ac3);text-decoration:underline;text-underline-offset:6px">Ich</b>
  </div>
</div>
```

## 3. Empfehlung je Bildschirm und Bewertung nach A–F

**Wichtige Einschränkung:** Der Auftrag nennt die sechs Gewichte, aber nicht die Definitionen der sechs Bewertungskriterien. Ich erfinde deshalb keine angeblich projektinternen Definitionen. Für dieses unabhängige Gegenlesen verwende ich folgende ausdrücklich vorläufige Operationalisierung:

| Kriterium | Gewicht | Bewertungsmaßstab |
|---|---:|---|
| A | 25 % | Aufgabenerfüllung und Bediengeschwindigkeit |
| B | 20 % | Eigenständigkeit gegenüber Flo, insbesondere Aufbau und Silhouette |
| C | 15 % | Visuelle Hierarchie, Lesbarkeit, Verständlichkeit |
| D | 10 % | Markencharakter und Wiedererkennbarkeit |
| E | 20 % | Produktnutzen, Vertrauen und dauerhafter Gebrauchswert |
| F | 10 % | Umsetzbarkeit, Barrierearmut und Robustheit bei Übersetzungen |

Bewertung von 0 bis 10. Gesamtwert = gewichtete Summe, auf 100 Punkte umgerechnet.

**Alle Einzelbewertungen sind fachliche Einschätzungen, keine gemessenen Nutzerergebnisse.** Die Gesamtwerte sind daraus berechnet.

### 3.1 Bewertungsmatrix

| Bildschirm | Variante | A | B | C | D | E | F | Gesamt |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Heute | **1-a** | 9 | 9 | 9 | 10 | 9 | 8 | **90,0** |
| Heute | 1-b | 8 | 10 | 8 | 9 | 8 | 8 | 85,0 |
| Eintragen | **2-a** | 9 | 8 | 9 | 8 | 9 | 8 | **86,0** |
| Eintragen | 2-b | 8 | 9 | 9 | 8 | 8 | 9 | 84,5 |
| Kalender | **3-a** | 9 | 8 | 9 | 9 | 9 | 8 | **87,0** |
| Kalender | 3-b | 6 | 10 | 7 | 9 | 7 | 7 | 75,5 |
| Verlauf | **4-a** | 9 | 9 | 9 | 9 | 9 | 8 | **89,0** |
| Verlauf | 4-b | 8 | 9 | 9 | 8 | 9 | 9 | 86,5 |
| Ich | **5-a** | 9 | 9 | 9 | 8 | 9 | 8 | **88,0** |
| Ich | 5-b | 8 | 9 | 8 | 9 | 9 | 8 | 85,0 |

### 3.2 Begründung der Auswahl

| Bildschirm | Empfehlung | Begründung nach A–F |
|---|---|---|
| **Heute** | **1-a – Der nächste Termin** | **A:** Die wichtigste Frage wird zuerst beantwortet. **B:** Kein Kreis, keine zentrale Knopfkomposition, keine Geschichten. **C:** Eindeutige Reihenfolge Zeitraum → heutiger Zustand → Handlung. **D:** Datumsreiter und Datumsspange ergeben eine eigene Identität. **E:** Die Unsicherheit der Prognose ist sichtbar. **F:** Normale Text- und Stapellayouts genügen. |
| **Eintragen** | **2-a – Der Setzkasten** | **A:** Die drei gezeigten Beschwerden sind einschließlich Öffnen und Speichern in fünf Tipps eintragbar. **B:** Textbasierte Auswahl statt Symbolraster. **C:** Eindeutige Auswahlzustände mit Haken und Fläche. **D:** Die rechteckige Satzgestaltung bleibt erhalten. **E:** Auch ohne bisherige Einträge sofort brauchbar. **F:** Fließende Zeilenumbrüche statt fester Spalten. |
| **Kalender** | **3-a – Der Bänderkalender** | **A:** Bekannte Leserichtung. **B:** Zeitbänder statt einzelner Tagesmarkierungen. **C:** Zusammengehörige Zeiträume werden als solche wahrgenommen. **D:** Die horizontale Spanne verbindet Kalender und Startseite. **E:** Prognosen und tatsächliche Blutungen sind unterscheidbar. **F:** Die übliche Siebentagesmatrix ist technisch unproblematisch. |
| **Verlauf** | **4-a – Die Zyklusbänder** | **A:** Vergleich und Bericht sind unmittelbar erreichbar. **B:** Ein gemeinsames Diagramm statt Karten und Punktreihen. **C:** Einheitlicher Maßstab. **D:** Das Zyklusband wird zum wiederkehrenden Produktmerkmal. **E:** Veränderungen über längere Zeiträume lassen sich sinnvoll ausbauen. **F:** Einfache Balken sind leichter zugänglich als komplexe Diagramme. |
| **Ich** | **5-a – Die Werkbank** | **A:** Ziel und Einstellungen sind direkt änderbar. **B:** Einstellungsfläche statt Benutzerprofil mit Werbung. **C:** Trennung zwischen Ziel, Messwerten und Daten. **D:** Der dunkle Datenbereich ist charakteristisch, ohne die Seite zu beherrschen. **E:** Vertrauen ohne übertriebene Datenschutzwerbung. **F:** Standardbedienelemente und wenige Sonderfälle. |

### 3.3 Aufbau-Abstand zu Flo

Die folgende Gegenprüfung bezieht sich auf die **sechs ausdrücklich genannten Aufbau-Punkte**, nicht auf bloße Farb- oder Schriftwechsel.

**● = wesentlich anders**, **– = gleich oder nicht hinreichend anders**.

| Variante | Hauptelement | Anordnung | Diagrammart | Hauptknöpfe | Gruppierung | Aufteilung | Anders |
|---|:---:|:---:|:---:|:---:|:---:|:---:|---:|
| 1-a | ● | ● | ● | ● | ● | ● | **6/6** |
| 1-b | ● | ● | ● | ● | ● | ● | **6/6** |
| 2-a | ● | ● | – | ● | – | ● | **4/6** |
| 2-b | ● | ● | – | ● | ● | ● | **5/6** |
| 3-a | – | – | ● | ● | ● | ● | **4/6** |
| 3-b | ● | ● | ● | ● | ● | ● | **6/6** |
| 4-a | ● | ● | ● | ● | ● | ● | **6/6** |
| 4-b | ● | ● | ● | ● | ● | ● | **6/6** |
| 5-a | ● | ● | – | ● | ● | ● | **5/6** |
| 5-b | ● | ● | – | ● | ● | ● | **5/6** |

**Einschätzung:** Alle Varianten erreichen nach meiner strukturellen Prüfung die Mindestanforderung. Besonders bei 3-a bleibt der klassische Monatskalender absichtlich erhalten. Ihn allein zur Erhöhung des Abstandswerts umzubauen, wäre schlechte Produktarbeit. 3-b zeigt genau diesen Zielkonflikt: größtmögliche Eigenständigkeit, aber höhere Orientierungskosten.

Die gesonderten sechs *sichtbaren* Merkmale aus dem internen Verfahren sind im Auftrag nicht definiert. Deren Bestehen sowie die Graustufen-Gegenprobe behaupte ich daher nicht.

### 3.4 Was ich vor der Umsetzung ändern beziehungsweise absichern würde

| Priorität | Punkt | Strenges Urteil |
|---|---|---|
| P0 | **Drei Symptome in fünf Tipps** | Mit 2-a für die sichtbare Kombination erreichbar. Für drei beliebige Symptome aus drei eingeklappten Kategorien dagegen nicht. Der Freigabetest muss konkrete Kombinationen festlegen oder das Eingabeblatt alle häufigen Symptome unmittelbar anbieten. |
| P0 | **Datenschutzversprechen** | „Nichts verlässt das iPhone“ ist zu absolut, solange Gerätesicherung, Export, Diagnoseprotokolle und mögliche spätere Health-Anbindung nicht technisch geprüft sind. Keine solche Behauptung allein aufgrund der Verwendung von SwiftData freigeben. |
| P0 | **Prognose und Kinderwunsch** | Die geschätzte fruchtbare Phase darf nicht ausschließlich durch Farbe ausgedrückt werden. Kalender und Tagesansicht brauchen auch textliche Unterscheidungen. Die Darstellung ist keine Freigabe des medizinischen oder regulatorischen Konzepts. |
| P0 | **Periodenbeginn in einem Tipp** | Nach dem Tipp unmittelbar speichern und eine erreichbare Rückgängig-Aktion anbieten. Keine routinemäßige Bestätigungsabfrage. Fehlerhafte Eingaben wären sonst unnötig umständlich zu korrigieren. |
| P1 | **Bericht** | 4-a als regulären Verlauf bauen, 4-b als Vorschau nach „Bericht erstellen“ weiterverwenden. Die zweite Variante ist zu wertvoll, um sie nach der Auswahl zu verwerfen. |
| P1 | **Kinderwunsch-Schalter** | Die gezeigten Ansichten setzen eine Genehmigung dieser Funktion und den aktivierten Schalter voraus. Bei ausgeschaltetem Schalter sämtliche betroffenen Texte, Kalenderbänder und Legenden entfernen – nicht lediglich ausgrauen. |
| P1 | **Personalisierung** | Die Schnellliste von 2-b erst nach vorhandenen Einträgen als optionale Ergänzung zu 2-a anbieten. Bei Erstbenutzung gibt es noch kein ehrliches „Oft eingetragen“. |
| P1 | **Abo** | Keinen Testabo-Banner auf „Ich“ übernehmen. Den kostenpflichtigen Mehrwert dort erklären, wo er tatsächlich entsteht: längerer Berichtszeitraum, zusätzliche Muster und Kinderwunsch-Kurven. Der kostenlose Dreizyklusbericht muss ohne Kaufdialog erreichbar bleiben. |
| P1 | **Übersetzungen** | Die feste Geometrie der fünf Menübeschriftungen ist der empfindlichste Teil des Entwurfs. Für die Umsetzung flexible Breiten und geprüfte kurze Übersetzungen vorsehen. Nicht einfach alle Schriftgrößen reduzieren. |

**Meine Gesamtempfehlung: 1-a · 2-a · 3-a · 4-a · 5-a.**

Dass fünfmal Variante a gewinnt, ist hier kein Auswahlprinzip: Die a-Varianten priorisieren die alltägliche Benutzung, die b-Varianten untersuchen bewusst eigenständigere Organisationsformen. Besonders 3-b würde ich trotz seiner gestalterischen Eigenständigkeit nicht bauen.

Der stärkste gemeinsame Nenner ist die **Darstellung von Zeit als Spanne statt als Kreis**. Sie grenzt Zyklusbuch von Flo ab, passt sachlich zu unsicheren Prognosen und lässt sich von der Startseite über den Kalender bis zum ärztlichen Bericht durchhalten.
