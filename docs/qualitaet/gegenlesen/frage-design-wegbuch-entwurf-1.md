# Gegenlesen: frage-design-wegbuch-entwurf-1

Stand: 2026-12-14 18:09 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-wegbuch-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-wegbuch-soll.md · geschätzte Kosten: 1.04 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil

**Name: Durchschlag 07**

**Inspiration:** Die präzise Typografie eines gedruckten Fahrtenbuchs, die laufenden Nummern eines Belegblocks und die mechanische Skalierung eines Kilometerzählers – übersetzt in eine moderne iPhone-Oberfläche.

| Bestandteil | Entwurfsentscheidung |
|---|---|
| Hauptschrift | **Atkinson Hyperlegible**, Regular und Bold, Google Fonts |
| Zahlenschrift | **IBM Plex Mono**, Regular und SemiBold, Google Fonts |
| Grundfarbe | Kühles Papiergrau, weiße Schreibflächen, fast schwarze Schrift |
| Markenfarbe | Dunkles Karminrot – für aktive Entscheidungen und den aktuellen Fristtag |
| Zweitfarbe | Dunkles Violett – für technische Informationen und Änderungen |
| Formensprache | Satzspiegel, unterschiedlich starke Trennlinien, angeschnittene Nummernfahnen, wenige kleine Radien |
| Schriftstufen | 40–54 px Leitwerte, 28–34 px Überschriften, 18–21 px Hauptinhalte, 15–16 px Beschriftungen, 13–14 px ergänzende Metadaten |

```css
:root {
  --bg: #F0F1F4;
  --card: #FFFFFF;
  --ink: #191820;
  --sub: #535563;
  --line: #B5B8C3;
  --hair: 1px solid var(--line);
  --ac: #A40838;
  --onac: #FFFFFF;
  --ac2: #503497;
  --warn: #874000;
  --ok: #116044;
  --tint: #F8E5EB;
  --radius: 5px;
  --rule: 3px solid var(--ink);
  --font: "Atkinson Hyperlegible", sans-serif;
  --font-head: "Atkinson Hyperlegible", sans-serif;
  --font-num: "IBM Plex Mono", monospace;
}
```

**Drei eigene Markenzeichen auf dem Startbildschirm:**

1. **Fristkamm:** Sieben typografische Tageszähne verbinden Erfassungsdatum und Fälligkeit. Keine abstrakte Fortschrittsanzeige.
2. **Belegfahne:** Jede Fahrt trägt eine dauerhafte, kompakte Nummer wie `W/084`. Dieselbe Nummer steht im Eingang, im Buch, im Änderungsverlauf und im Bericht.
3. **Wischsatz:** Die beiden Wischrichtungen stehen ausgeschrieben an gegenüberliegenden Seiten einer durchgehenden Linie. Die Bedienung muss nicht durch Ausprobieren entdeckt werden.

**Einordnung der Sicherheit:**

- **Sicher aus der Vorlage:** Funktionsumfang, Menüstruktur und die dort beschriebenen Abläufe des Marktführers. Seine tatsächliche visuelle Gestaltung ist nicht belegt. Die geforderten drei Unterschiede lassen sich deshalb gegen den **beschriebenen Aufbau**, nicht gegen unbekannte Bildschirmbilder prüfen.
- **Aus dem Gedächtnis:** Beide Schriftfamilien sind über Google Fonts verfügbar. Für die fertige lokale App würde ich die benötigten Schriftschnitte mitliefern, nicht zur Laufzeit nachladen.
- **Entwurfsentscheidung:** Sämtliche nachfolgenden Namen, Beispielkennzeichen, Kilometerstände, Fristdarstellungen und Bewertungen sind eigene Musterwerte. Die Bildschirme zeigen den angestrebten Ausbauzustand, einschließlich später geplanter Funktionen.

**Zwei notwendige Widersprüche zum Soll:** Die sieben Tage sind hier eine konkrete Bearbeitungsfrist des Produkts, keine pauschale steuerrechtliche Zusicherung für Deutschland und Österreich. Und eine Prüfsummen-Kette allein beweist weder Unveränderbarkeit noch steuerliche Verwendbarkeit. Die Oberfläche muss deshalb überprüfbare Änderungen zeigen, statt Sicherheit durch ein Qualitätssiegel zu behaupten.

## 2. Bildschirmentwürfe

Die HTML-Blöcke verwenden ausschließlich die oben definierten Gestaltungsvariablen. Oben und unten bleibt Platz für die iPhone-Systembereiche. Die Entwürfe sind statisch; Wischbewegungen, Eingaben, Auswahlzustände und Navigation werden dargestellt, nicht implementiert.

### 1-a Fristenbuch: Statt Erfassungsschalter und neuer Karten führt ein siebentägiger Fristkamm in ein nach Fälligkeit sortiertes Belegregister mit eigener Wischleiste und festem Abschlussknopf.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 18px 0">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <b style="font:700 36px var(--font-head)">Eingang</b>
      <b style="font:600 18px var(--font-num);color:var(--ac)">03 OFFEN</b>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:17px;font-size:16px">
      <b>Älteste Fahrt · 7. Dez.</b>
      <b style="color:var(--ac)">Heute fällig</b>
    </div>
    <div style="display:grid;grid-template-columns:repeat(7,1fr);gap:4px;text-align:center;font:600 16px var(--font-num);margin-top:9px">
      <span style="border-top:var(--rule);padding-top:6px">08</span>
      <span style="border-top:var(--rule);padding-top:6px">09</span>
      <span style="border-top:var(--rule);padding-top:6px">10</span>
      <span style="border-top:var(--rule);padding-top:6px">11</span>
      <span style="border-top:var(--rule);padding-top:6px">12</span>
      <span style="border-top:var(--rule);padding-top:6px">13</span>
      <b style="background:var(--ac);color:var(--onac);line-height:33px">14</b>
    </div>
    <div style="font-size:14px;color:var(--sub);margin:7px 0 16px">Dezember 2026 · 7 Tage zum Einordnen</div>
    <div style="background:var(--card);border-top:var(--rule)">
      <div style="padding:13px 12px 15px;border-bottom:var(--hair)">
        <div style="display:flex;align-items:center;justify-content:space-between">
          <span style="margin-left:-12px;background:var(--ink);color:var(--onac);padding:4px 12px;font:600 14px var(--font-num)">W/084</span>
          <span style="font-size:15px">Mo, 07.12. · 08:10</span>
          <b style="color:var(--ac)">Heute</b>
        </div>
        <div style="display:flex;justify-content:space-between;align-items:baseline;margin:10px 0 5px">
          <b style="font-size:21px">München → Dachau</b>
          <b style="font:600 17px var(--font-num)">21 km</b>
        </div>
        <b style="font-size:16px;color:var(--ac2)">Geschäftlich · Pumpenwartung</b>
        <div style="font-size:15px;color:var(--sub);margin-top:3px">Kern GmbH · aus gespeichertem Ort</div>
      </div>
      <div style="padding:13px 12px 15px;border-bottom:var(--hair)">
        <div style="display:flex;justify-content:space-between;align-items:center">
          <span style="margin-left:-12px;background:var(--ink);color:var(--onac);padding:4px 12px;font:600 14px var(--font-num)">W/085</span>
          <span style="font-size:15px">Do, 10.12. · 17:20</span>
          <b>3 Tage</b>
        </div>
        <div style="display:flex;justify-content:space-between;margin:10px 0 5px">
          <b style="font-size:21px">Dachau → München</b>
          <b style="font:600 17px var(--font-num)">21 km</b>
        </div>
        <span style="font-size:16px;color:var(--sub)">Vorschlag: Privat</span>
      </div>
      <div style="padding:13px 12px 15px">
        <div style="display:flex;justify-content:space-between;align-items:center">
          <span style="margin-left:-12px;background:var(--ink);color:var(--onac);padding:4px 12px;font:600 14px var(--font-num)">W/086</span>
          <span style="font-size:15px">So, 13.12. · 11:10</span>
          <b>6 Tage</b>
        </div>
        <div style="display:flex;justify-content:space-between;margin:10px 0 5px">
          <b style="font-size:21px">München → Erding</b>
          <b style="font:600 17px var(--font-num)">36 km</b>
        </div>
        <span style="font-size:16px;color:var(--sub)">Vorschlag: Privat</span>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;border-top:var(--rule);padding-top:10px;font-size:17px">
      <b>← Privat</b><span style="font-size:14px;color:var(--sub)">wischen</span><b style="color:var(--ac)">Geschäftlich →</b>
    </div>
    <div style="font-size:15px;color:var(--sub);margin-top:12px">Antippen für Arbeitsweg oder Änderungen.</div>
  </div>
  <div style="position:absolute;bottom:109px;left:18px;right:18px">
    <div style="display:flex;justify-content:space-between;font-size:15px;margin-bottom:9px">
      <span style="color:var(--ok)">Auto-Erfassung aktiv</span>
      <b>3 Vorschläge</b>
    </div>
    <div style="background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:16px;text-align:center;font-size:20px;font-weight:700">Alle bestätigen (3)</div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:flex;align-items:center;justify-content:space-evenly;height:58px;padding-bottom:30px;border-top:var(--hair);background:var(--card);color:var(--sub);font-size:15px">
    <b style="color:var(--ac)">Eingang 3</b><span>Fahrten</span><b style="font-size:31px;color:var(--ink)">＋</b><span>Bericht</span><span>Mehr</span>
  </nav>
</div>
```

### 1-b Tagesbeleg: Statt einer gleichgewichteten Fahrtenliste erhält die dringendste Fahrt eine große Arbeitsfläche mit seitlicher Fristskala, direkten Entscheidungen und einem kompakten Reststapel.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 18px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 33px var(--font-head)">Eingang</b>
      <span style="color:var(--sub);font-size:16px">3 offene Fahrten</span>
    </div>
    <div style="display:flex;justify-content:space-between;margin:20px 0 8px;align-items:baseline">
      <b style="font-size:17px;color:var(--ac)">Heute noch einordnen</b>
      <span style="font:600 14px var(--font-num)">14.12.26</span>
    </div>
    <div style="display:grid;grid-template-columns:1fr 54px;background:var(--card);border-top:var(--rule)">
      <div style="padding:14px 12px 16px 16px">
        <div style="display:flex;align-items:center;gap:12px">
          <b style="margin-left:-16px;padding:5px 14px;background:var(--ink);color:var(--onac);font:600 15px var(--font-num)">W/084</b>
          <span style="font-size:15px">Mo, 7. Dez. · 08:10</span>
        </div>
        <div style="font:600 43px var(--font-num);margin:15px 0 12px">21<span style="font-size:22px"> km</span></div>
        <div style="font-size:25px;line-height:1.17;font-weight:700">München<br>↓ Dachau</div>
        <div style="font-size:16px;color:var(--sub);margin:7px 0 14px">Schleißheimer Str. 18</div>
        <div style="border-top:var(--hair);padding-top:12px">
          <b style="font-size:18px;color:var(--ac2)">Pumpenwartung</b>
          <div style="font-size:16px;margin-top:4px">Kern GmbH</div>
          <div style="font-size:15px;color:var(--sub);margin-top:8px">Details oder Arbeitsweg ›</div>
        </div>
      </div>
      <div style="border-left:var(--hair);display:flex;flex-direction:column;justify-content:space-between;text-align:center;font:600 15px var(--font-num);padding-top:8px">
        <span style="font-size:12px;color:var(--sub)">DEZ</span>
        <span style="border-top:var(--hair);padding-top:4px">08</span>
        <span style="border-top:var(--hair);padding-top:4px">09</span>
        <span style="border-top:var(--hair);padding-top:4px">10</span>
        <span style="border-top:var(--hair);padding-top:4px">11</span>
        <span style="border-top:var(--hair);padding-top:4px">12</span>
        <span style="border-top:var(--hair);padding-top:4px">13</span>
        <b style="background:var(--ac);color:var(--onac);padding:12px 0">14</b>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:38% 62%;font-size:18px;font-weight:700;text-align:center">
      <div style="background:var(--ink);color:var(--onac);padding:15px 0">← Privat</div>
      <div style="background:var(--ac);color:var(--onac);padding:15px 0">Geschäftlich →</div>
    </div>
    <div style="margin:10px 0 20px;font-size:15px;color:var(--sub)">Tippen oder in Pfeilrichtung wischen.</div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;border-bottom:var(--rule);padding-bottom:8px">
      <b style="font-size:20px">Danach</b>
      <span style="color:var(--sub);font-size:15px">2 weitere</span>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;padding:13px 0;border-bottom:var(--hair)">
      <div><b style="font-size:17px">Dachau → München</b><div style="font-size:14px;color:var(--sub)">W/085 · Privat · 21 km</div></div>
      <b>3 Tage</b>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;padding:13px 0">
      <div><b style="font-size:17px">München → Erding</b><div style="font-size:14px;color:var(--sub)">W/086 · Privat · 36 km</div></div>
      <b>6 Tage</b>
    </div>
  </div>
  <div style="position:absolute;bottom:111px;left:18px;right:18px;border-top:var(--rule);padding-top:12px;display:flex;justify-content:space-between;align-items:center">
    <span style="color:var(--ok);font-size:15px">Erfassung aktiv</span>
    <b style="font-size:19px;color:var(--ac)">Alle bestätigen (3) →</b>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:flex;align-items:center;justify-content:space-evenly;height:58px;padding-bottom:30px;border-top:var(--hair);background:var(--card);color:var(--sub);font-size:15px">
    <b style="color:var(--ac)">Eingang 3</b><span>Fahrten</span><b style="font-size:31px;color:var(--ink)">＋</b><span>Bericht</span><span>Mehr</span>
  </nav>
</div>
```

### 2-a Schreibblatt: Statt eines nachgelagerten Zweckdialogs erscheinen Fahrtart, vollständige Pflichtangaben und Herkunft der Vorschläge auf einem beschrifteten Schreibblatt mit festem Speicherrand.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 18px 0">
    <div style="display:flex;justify-content:space-between;font-size:17px">
      <b style="color:var(--ac)">‹ Eingang</b>
      <span style="font:600 15px var(--font-num)">W/084</span>
    </div>
    <div style="font:700 32px var(--font-head);margin:17px 0 10px">Fahrt einordnen</div>
    <div style="border-top:var(--rule);padding:12px 0 15px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:22px">München → Dachau</b>
        <b style="font:600 18px var(--font-num)">21 km</b>
      </div>
      <div style="font-size:15px;color:var(--sub);margin-top:5px">07.12.2026 · 08:10–08:44 · M WB 728</div>
    </div>
    <div style="display:grid;grid-template-columns:1.4fr .8fr 1.2fr;background:var(--card);font-size:16px;font-weight:700;text-align:center;border-radius:var(--radius);overflow:hidden">
      <div style="padding:14px 2px;background:var(--ink);color:var(--onac)">Geschäftlich</div>
      <div style="padding:14px 2px;border-right:var(--hair)">Privat</div>
      <div style="padding:14px 2px">Arbeitsweg</div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin:23px 0 9px">
      <b style="font-size:20px">Pflichtangaben</b>
      <b style="font-size:15px;color:var(--ok)">3 von 3 ausgefüllt</b>
    </div>
    <div style="background:var(--card);border-top:var(--rule);padding:0 14px">
      <div style="padding:14px 0;border-bottom:var(--hair)">
        <div style="font-size:15px;color:var(--sub)">Reiseziel</div>
        <div style="display:flex;justify-content:space-between;align-items:center;margin-top:5px">
          <b style="font-size:19px">Schleißheimer Str. 18<br>85221 Dachau</b>
          <b style="font-size:22px;color:var(--ac)">›</b>
        </div>
      </div>
      <div style="padding:14px 0;border-bottom:var(--hair)">
        <div style="font-size:15px;color:var(--sub)">Reisezweck</div>
        <div style="display:flex;justify-content:space-between;margin-top:5px">
          <b style="font-size:19px">Pumpenwartung</b>
          <b style="font-size:22px;color:var(--ac)">›</b>
        </div>
      </div>
      <div style="padding:14px 0">
        <div style="font-size:15px;color:var(--sub)">Geschäftspartner</div>
        <div style="display:flex;justify-content:space-between;margin-top:5px">
          <b style="font-size:19px">Kern GmbH</b>
          <b style="font-size:22px;color:var(--ac)">›</b>
        </div>
      </div>
    </div>
    <div style="color:var(--ac2);font-size:16px;line-height:1.3;margin-top:12px">Vorschlag aus dem gespeicherten Ort „Kern GmbH“. Bitte Angaben prüfen.</div>
    <div style="padding:15px 0;font-size:17px;font-weight:700">＋ Notiz ergänzen</div>
  </div>
  <div style="position:absolute;bottom:108px;left:18px;right:18px">
    <div style="display:flex;justify-content:space-between;font-size:15px;margin-bottom:9px">
      <b style="color:var(--ac)">Heute fällig</b>
      <span>Bis 14.12.2026</span>
    </div>
    <div style="background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:16px;text-align:center;font-size:19px;font-weight:700">Geschäftlich bestätigen</div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:flex;align-items:center;justify-content:space-evenly;height:58px;padding-bottom:30px;border-top:var(--hair);background:var(--card);color:var(--sub);font-size:15px">
    <b style="color:var(--ac)">Eingang 3</b><span>Fahrten</span><b style="font-size:31px;color:var(--ink)">＋</b><span>Bericht</span><span>Mehr</span>
  </nav>
</div>
```

### 2-b Fehlstelle: Statt einer allgemeinen Detailmaske steht die noch fehlende Angabe als konkrete Aufgabe im Mittelpunkt, während Route, Fahrtart und bereits geprüfte Angaben getrennte Bereiche bilden.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 18px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font-size:17px;color:var(--ac)">‹ Eingang</b>
      <b style="font:600 15px var(--font-num)">W/084</b>
    </div>
    <div style="margin-top:21px;display:grid;grid-template-columns:1fr 95px;gap:10px;align-items:end">
      <div>
        <div style="font-size:15px;color:var(--sub)">Mo, 7. Dez. · 08:10</div>
        <b style="font-size:25px;line-height:1.2">München<br>↓ Dachau</b>
      </div>
      <div style="text-align:right">
        <b style="font:600 36px var(--font-num)">21</b>
        <div style="font-size:16px">Kilometer</div>
      </div>
    </div>
    <div style="margin-top:17px;border-top:var(--rule);padding-top:12px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <b style="font-size:21px">Geschäftlich</b>
        <b style="color:var(--ac);font-size:16px">Ausgewählt</b>
      </div>
      <div style="display:flex;gap:26px;color:var(--sub);font-size:17px;padding:13px 0 17px">
        <span>Stattdessen:</span><b>Privat</b><b>Arbeitsweg</b>
      </div>
    </div>
    <div style="background:var(--tint);padding:17px 15px;border-top:var(--rule)">
      <div style="font:600 14px var(--font-num);color:var(--ac)">01 ANGABE FEHLT</div>
      <div style="font:700 26px var(--font-head);margin:8px 0 6px">Bei wem waren Sie?</div>
      <div style="font-size:16px;color:var(--sub)">Geschäftspartner eintragen</div>
      <div style="background:var(--card);padding:14px 11px;margin-top:12px;border-bottom:var(--rule);font-size:18px;color:var(--sub)">Name oder Unternehmen</div>
      <div style="display:flex;justify-content:space-between;align-items:baseline;padding-top:15px">
        <div><b style="font-size:18px">Kern GmbH</b><div style="font-size:14px;color:var(--sub)">Zuletzt an diesem Ort</div></div>
        <b style="font-size:16px;color:var(--ac)">Übernehmen</b>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin:19px 0 6px">
      <b style="font-size:19px">Bereits eingetragen</b>
      <span style="font-size:15px;color:var(--ok)">2 Angaben</span>
    </div>
    <div style="border-top:var(--hair);padding:11px 0;display:flex;justify-content:space-between;align-items:center">
      <div><div style="font-size:14px;color:var(--sub)">Reiseziel</div><b style="font-size:17px">Schleißheimer Str. 18, Dachau</b></div>
      <b style="font-size:20px">›</b>
    </div>
    <div style="border-top:var(--hair);padding:11px 0;display:flex;justify-content:space-between;align-items:center">
      <div><div style="font-size:14px;color:var(--sub)">Reisezweck</div><b style="font-size:17px">Pumpenwartung</b></div>
      <b style="font-size:20px">›</b>
    </div>
  </div>
  <div style="position:absolute;bottom:109px;left:18px;right:18px">
    <div style="font-size:15px;color:var(--warn);margin-bottom:8px">Erst nach Ergänzung bestätigen.</div>
    <div style="background:var(--card);color:var(--sub);border:var(--hair);border-radius:var(--radius);padding:15px;text-align:center;font-size:19px;font-weight:700">Fahrt bestätigen</div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:flex;align-items:center;justify-content:space-evenly;height:58px;padding-bottom:30px;border-top:var(--hair);background:var(--card);color:var(--sub);font-size:15px">
    <b style="color:var(--ac)">Eingang 3</b><span>Fahrten</span><b style="font-size:31px;color:var(--ink)">＋</b><span>Bericht</span><span>Mehr</span>
  </nav>
</div>
```

### 3-a Kilometerpult: Statt eines bloßen Einstiegs in die manuelle Fahrterfassung zeigt das Plus-Menü einen Kilometerzähler, zwei unmittelbare Eingabewege und eine eigenständige Startleiste.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 18px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 32px var(--font-head)">Eintragen</b>
      <b style="font-size:17px;color:var(--ac)">Schließen</b>
    </div>
    <div style="display:flex;justify-content:space-between;margin:23px 0 10px;font-size:17px">
      <b>VW Golf</b><b style="font:600 16px var(--font-num)">M WB 728⌄</b>
    </div>
    <div style="background:var(--ink);color:var(--onac);padding:18px 15px">
      <div style="font-size:16px">Rechnerischer Kilometerstand</div>
      <div style="font:600 42px var(--font-num);letter-spacing:1px;margin:9px 0 12px">42.618<span style="font-size:20px;letter-spacing:0"> km</span></div>
      <div style="display:grid;grid-template-columns:repeat(11,1fr);height:17px;align-items:end">
        <i style="border-left:var(--hair);height:17px"></i>
        <i style="border-left:var(--hair);height:8px"></i>
        <i style="border-left:var(--hair);height:8px"></i>
        <i style="border-left:var(--hair);height:8px"></i>
        <i style="border-left:var(--hair);height:8px"></i>
        <i style="border-left:var(--hair);height:17px"></i>
        <i style="border-left:var(--hair);height:8px"></i>
        <i style="border-left:var(--hair);height:8px"></i>
        <i style="border-left:var(--hair);height:8px"></i>
        <i style="border-left:var(--hair);height:8px"></i>
        <i style="border-left:var(--hair);height:17px"></i>
      </div>
      <div style="margin-top:10px;font-size:15px">Zuletzt abgelesen: 42.540 km · 30.11.</div>
    </div>
    <div style="background:var(--card);padding:15px">
      <b style="font-size:20px">Kilometerstand erfassen</b>
      <div style="display:grid;grid-template-columns:1fr 1fr;gap:9px;margin-top:13px;font-size:17px;text-align:center;font-weight:700">
        <div style="background:var(--ac);color:var(--onac);padding:14px 0;border-radius:var(--radius)">Tacho-Foto</div>
        <div style="border:var(--hair);padding:13px 0;border-radius:var(--radius)">Zahl eingeben</div>
      </div>
    </div>
    <div style="margin-top:25px;border-top:var(--rule);padding-top:16px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:23px">Fahrt von Hand</b>
        <b style="color:var(--ac);font-size:25px">→</b>
      </div>
      <div style="font-size:16px;color:var(--sub);margin:6px 0 16px">Eine bereits gefahrene Strecke ergänzen.</div>
      <div style="font-size:15px;color:var(--sub)">Letzte Orte</div>
      <div style="font-size:18px;font-weight:700;margin-top:5px">Erding · München · Dachau</div>
    </div>
  </div>
  <div style="position:absolute;left:18px;right:18px;bottom:109px;border-top:var(--rule);padding-top:15px">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:19px">Jetzt losfahren</b>
      <span style="font-size:15px;color:var(--sub)">Keine laufende Fahrt</span>
    </div>
    <div style="background:var(--ac);color:var(--onac);font-weight:700;font-size:20px;padding:17px;text-align:center;margin-top:12px;border-radius:var(--radius)">Fahrt starten</div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:flex;align-items:center;justify-content:space-evenly;height:58px;padding-bottom:30px;border-top:var(--hair);background:var(--card);color:var(--sub);font-size:15px">
    <span>Eingang 3</span><span>Fahrten</span><b style="font-size:34px;color:var(--ac)">＋</b><span>Bericht</span><span>Mehr</span>
  </nav>
</div>
```

### 3-b Fahrtenschreiber: Statt einer Auswahl gleichartiger Erfassungsbefehle dominiert die laufende Fahrt mit Zeit und Strecke, während Nachträge und Tachostand in einem getrennten Werkzeugbereich liegen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--onac);padding:53px 18px 24px">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font-size:19px">Aufzeichnung läuft</b>
      <span style="font:600 15px var(--font-num)">M WB 728</span>
    </div>
    <div style="font:600 49px var(--font-num);margin:25px 0 2px;letter-spacing:-2px">00:18:42</div>
    <div style="font-size:16px">Seit 09:12 Uhr · 14. Dezember</div>
    <div style="display:flex;justify-content:space-between;align-items:end;border-top:var(--hair);margin-top:22px;padding-top:16px">
      <div>
        <div style="font-size:15px">Startort</div>
        <b style="font-size:23px">Erding</b>
      </div>
      <div style="text-align:right">
        <div style="font-size:15px">Bisher</div>
        <b style="font:600 25px var(--font-num)">12,4 km</b>
      </div>
    </div>
  </div>
  <div style="padding:0 18px">
    <div style="background:var(--ac);color:var(--onac);padding:18px;text-align:center;font-size:22px;font-weight:700">Fahrt beenden</div>
    <div style="font-size:15px;color:var(--sub);margin:12px 0 28px">Bitte erst im Stand bedienen. Die Einordnung erfolgt anschließend im Eingang.</div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;padding-bottom:10px;border-bottom:var(--rule)">
      <b style="font-size:23px">Weitere Einträge</b>
      <b style="font-size:16px;color:var(--ac)">Schließen</b>
    </div>
    <div style="padding:18px 0;border-bottom:var(--hair)">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:21px">Fahrt von Hand</b>
        <b style="font-size:22px;color:var(--ac)">→</b>
      </div>
      <div style="font-size:16px;color:var(--sub);margin-top:5px">Vergangene Fahrt nachtragen</div>
    </div>
    <div style="padding:18px 0">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:21px">Kilometerstand</b>
        <span style="font:600 16px var(--font-num)">42.540 km</span>
      </div>
      <div style="font-size:15px;color:var(--sub);margin-top:5px">Letzte Ablesung am 30. November</div>
      <div style="display:flex;gap:22px;margin-top:16px;font-size:17px;color:var(--ac);font-weight:700">
        <span>Tacho fotografieren</span>
        <span>Zahl eingeben</span>
      </div>
    </div>
    <div style="border-top:var(--hair);padding-top:14px;font-size:15px;color:var(--sub);line-height:1.35">Die aktuelle Fahrt läuft weiter, wenn Sie dieses Menü schließen.</div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:flex;align-items:center;justify-content:space-evenly;height:58px;padding-bottom:30px;border-top:var(--hair);background:var(--card);color:var(--sub);font-size:15px">
    <span>Eingang 3</span><span>Fahrten</span><b style="font-size:34px;color:var(--ac)">＋</b><span>Bericht</span><span>Mehr</span>
  </nav>
</div>
```

### 4-a Tachoschiene: Statt einer chronologischen Sammlung einzelner Fahrten bildet eine fortlaufende Kilometerstandsschiene das Buch, deren sichtbare Unterbrechungen und eingerückte Korrekturzeilen unmittelbar prüfbar sind.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 18px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 34px var(--font-head)">Fahrten</b>
      <b style="font:600 16px var(--font-num);color:var(--ac)">M WB 728⌄</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:17px;border-bottom:var(--rule);padding-bottom:11px">
      <b style="font-size:26px;color:var(--ac)">‹</b><b style="font-size:22px">November 2026</b><b style="font-size:26px;color:var(--ac)">›</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;padding:11px 0">
      <b style="font-size:16px;color:var(--warn)">1 Lücke · 8 km</b>
      <span style="font-size:15px;color:var(--sub)">1 Änderung im Buch</span>
    </div>
    <div style="background:var(--card);padding:13px 10px 15px">
      <div style="display:grid;grid-template-columns:81px 1fr;gap:11px">
        <div style="font:600 15px var(--font-num);text-align:right;padding-right:8px;border-right:var(--hair)">42.480</div>
        <div style="padding-bottom:13px">
          <div style="display:flex;justify-content:space-between;font-size:14px;color:var(--sub)">
            <span>26.11. · 08:05</span><b style="font-family:var(--font-num)">W/081</b>
          </div>
          <div style="font-size:18px;font-weight:700;margin-top:6px">München → Dachau</div>
          <div style="font-size:15px;margin-top:4px">Geschäftlich · 21 km</div>
          <div style="margin-top:10px;padding-left:9px;border-left:var(--rule);color:var(--ac2);font-size:14px;line-height:1.4">
            <b>29.11. · Korrektur +3 Tage</b><br>
            Zweck: Inspektion → Wartung
          </div>
        </div>
        <div style="font:600 15px var(--font-num);text-align:right;padding-right:8px">42.501</div>
        <div style="border-top:var(--hair);padding-top:4px;font-size:14px;color:var(--sub)">Endstand W/081</div>
      </div>
      <div style="background:var(--tint);margin:9px -10px;padding:12px 10px;display:grid;grid-template-columns:81px 1fr;gap:11px;align-items:center;color:var(--warn)">
        <b style="font:600 17px var(--font-num);text-align:right;padding-right:8px">+8 km</b>
        <div><b style="font-size:17px">Strecke fehlt</b><div style="font-size:15px;margin-top:3px">Prüfen oder nachtragen →</div></div>
      </div>
      <div style="display:grid;grid-template-columns:81px 1fr;gap:11px">
        <div style="font:600 15px var(--font-num);text-align:right;padding-right:8px;border-right:var(--hair)">42.509</div>
        <div style="padding-bottom:14px">
          <div style="display:flex;justify-content:space-between;font-size:14px;color:var(--sub)">
            <span>27.11. · 16:10</span><b style="font-family:var(--font-num)">W/082</b>
          </div>
          <div style="font-size:18px;font-weight:700;margin-top:6px">Karlsfeld → München</div>
          <div style="font-size:15px;margin-top:4px">Privat · 21 km</div>
        </div>
        <div style="font:600 15px var(--font-num);text-align:right;padding-right:8px;border-right:var(--hair)">42.530</div>
        <div style="border-top:var(--hair);padding:10px 0 14px">
          <div style="display:flex;justify-content:space-between;font-size:14px;color:var(--sub)">
            <span>30.11. · 07:45</span><b style="font-family:var(--font-num)">W/083</b>
          </div>
          <div style="font-size:18px;font-weight:700;margin-top:6px">München → Büro</div>
          <div style="font-size:15px;margin-top:4px">Arbeitsweg · 10 km</div>
        </div>
        <b style="font:600 15px var(--font-num);text-align:right;padding-right:8px">42.540</b>
        <b style="font-size:15px;color:var(--ok)">Tacho abgelesen</b>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:17px;border-top:var(--rule);padding-top:12px">
      <span style="font-size:16px">Erfasste Strecke</span><b style="font:600 22px var(--font-num)">52 km</b>
    </div>
    <div style="font-size:16px;color:var(--ac2);font-weight:700;margin-top:14px">Gesamtes Änderungsprotokoll →</div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:flex;align-items:center;justify-content:space-evenly;height:58px;padding-bottom:30px;border-top:var(--hair);background:var(--card);color:var(--sub);font-size:15px">
    <span>Eingang 3</span><b style="color:var(--ac)">Fahrten</b><b style="font-size:31px;color:var(--ink)">＋</b><span>Bericht</span><span>Mehr</span>
  </nav>
</div>
```

### 4-b Kilometerbilanz: Statt einer Fahrtenliste mit nachträglichen Warnungen stehen die rechnerische Monatsbilanz, ein maßstäblicher Streckenbalken und ein separates Änderungsjournal vor beziehungsweise unter dem Register.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 18px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 30px var(--font-head)">November 2026⌄</b>
      <b style="color:var(--ac);font-size:16px">Filter</b>
    </div>
    <div style="display:flex;justify-content:space-between;margin:10px 0 18px;color:var(--sub);font-size:16px">
      <span>Fahrtenbuch</span><b style="font-family:var(--font-num)">M WB 728⌄</b>
    </div>
    <div style="background:var(--card);border-top:var(--rule);padding:15px 13px">
      <div style="display:flex;justify-content:space-between;font-size:15px;color:var(--sub)">
        <span>Monatsanfang</span><span>Monatsende</span>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:baseline;font:600 23px var(--font-num);margin-top:4px">
        <span>42.480</span><span style="font-size:17px">→</span><span>42.540</span>
      </div>
      <div style="display:flex;height:23px;margin:15px 0 8px;gap:3px">
        <div style="flex:21;background:var(--ink)"></div>
        <div style="flex:8;background:var(--warn)"></div>
        <div style="flex:21;background:var(--ink)"></div>
        <div style="flex:10;background:var(--ac2)"></div>
      </div>
      <div style="display:flex;justify-content:space-between;font-size:15px">
        <b>52 km eingetragen</b><b style="color:var(--warn)">8 km fehlen</b>
      </div>
      <div style="border-top:var(--hair);margin-top:15px;padding-top:13px;display:flex;justify-content:space-between;align-items:center">
        <div><b style="font-size:17px;color:var(--warn)">42.501 bis 42.509</b><div style="font-size:14px;color:var(--sub)">Zwischen 26. und 27. November</div></div>
        <b style="color:var(--ac);font-size:17px">Klären →</b>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin:20px 0 10px">
      <b style="font-size:22px">3 Fahrten</b>
      <span style="font-size:15px;color:var(--sub)">Aufsteigend</span>
    </div>
    <div style="border-top:var(--rule);font-size:16px">
      <div style="padding:11px 0;border-bottom:var(--hair)">
        <div style="display:flex;justify-content:space-between"><b>26.11. München → Dachau</b><b>21 km</b></div>
        <div style="display:flex;justify-content:space-between;margin-top:5px;font-size:14px">
          <span style="font-family:var(--font-num)">42.480 → 42.501</span><b style="color:var(--ac2)">W/081 geändert</b>
        </div>
      </div>
      <div style="padding:11px 0;border-bottom:var(--hair)">
        <div style="display:flex;justify-content:space-between"><b>27.11. Karlsfeld → München</b><b>21 km</b></div>
        <div style="display:flex;justify-content:space-between;margin-top:5px;font-size:14px">
          <span style="font-family:var(--font-num)">42.509 → 42.530</span><span>Privat</span>
        </div>
      </div>
      <div style="padding:11px 0;border-bottom:var(--hair)">
        <div style="display:flex;justify-content:space-between"><b>30.11. München → Büro</b><b>10 km</b></div>
        <div style="display:flex;justify-content:space-between;margin-top:5px;font-size:14px">
          <span style="font-family:var(--font-num)">42.530 → 42.540</span><span>Arbeitsweg</span>
        </div>
      </div>
    </div>
    <div style="margin-top:19px;border-left:var(--rule);padding-left:12px">
      <div style="display:flex;justify-content:space-between">
        <b style="font-size:18px">Änderungsjournal</b><b style="color:var(--ac2)">Alle ›</b>
      </div>
      <div style="font-size:15px;color:var(--ac2);margin-top:6px">W/081 · 29.11. · +3 Tage</div>
      <div style="font-size:16px;margin-top:4px">Zweck: Inspektion → Wartung</div>
    </div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:flex;align-items:center;justify-content:space-evenly;height:58px;padding-bottom:30px;border-top:var(--hair);background:var(--card);color:var(--sub);font-size:15px">
    <span>Eingang 3</span><b style="color:var(--ac)">Fahrten</b><b style="font-size:31px;color:var(--ink)">＋</b><span>Bericht</span><span>Mehr</span>
  </nav>
</div>
```

### 5-a Druckbogen: Statt Berichtserstellung über Plus, Konfigurationsdialog und Downloadmenü stehen ein bereits gesetzter Dokumentausschnitt, direkte Exportknöpfe und eine nachgeordnete Jahresauswertung bereit.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 18px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 34px var(--font-head)">Bericht</b>
      <span style="font-size:15px;color:var(--ok)">Vorschau aktuell</span>
    </div>
    <div style="display:flex;justify-content:space-between;border-top:var(--rule);padding:14px 0;margin-top:15px">
      <div><div style="font-size:14px;color:var(--sub)">Zeitraum</div><b style="font-size:19px">Oktober 2026⌄</b></div>
      <div style="text-align:right"><div style="font-size:14px;color:var(--sub)">Fahrzeug</div><b style="font:600 17px var(--font-num)">M WB 728⌄</b></div>
    </div>
    <div style="background:var(--card);padding:18px 15px;border:var(--hair)">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:23px">Fahrtenbuch</b>
        <span style="font:600 13px var(--font-num)">01 / 04</span>
      </div>
      <div style="font-size:15px;margin:5px 0 12px">01.10.–31.10.2026 · VW Golf</div>
      <div style="display:flex;justify-content:space-between;border-top:var(--rule);padding:8px 0;font:600 15px var(--font-num)">
        <span>41.460 → 42.480</span><span>1.020 km</span>
      </div>
      <div style="border-top:var(--hair);padding:8px 0;font-size:14px">
        <div style="display:flex;justify-content:space-between">
          <b>01.10. München → Freising</b><b>39 km</b>
        </div>
        <div style="color:var(--sub);margin-top:3px">W/051 · Angebot · Hoffmann KG</div>
      </div>
      <div style="border-top:var(--hair);padding:8px 0;font-size:14px">
        <div style="display:flex;justify-content:space-between">
          <b>01.10. Freising → München</b><b>39 km</b>
        </div>
        <div style="color:var(--sub);margin-top:3px">W/052 · Rückfahrt zum Betrieb</div>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;border-top:var(--hair);padding-top:10px">
        <span style="font-size:14px;color:var(--ac2)">Mit Änderungsprotokoll</span>
        <b style="font-size:16px;color:var(--ac)">Öffnen ›</b>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:1.55fr 1fr;gap:10px;margin:13px 0 23px;font-size:18px;font-weight:700;text-align:center">
      <div style="background:var(--ac);color:var(--onac);padding:15px 0;border-radius:var(--radius)">PDF teilen</div>
      <div style="background:var(--card);border:var(--hair);padding:14px 0;border-radius:var(--radius)">CSV teilen</div>
    </div>
    <div style="border-top:var(--rule);padding-top:12px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:21px">Jahr 2026</b>
        <span style="font-size:15px;color:var(--sub)">Januar bis Oktober</span>
      </div>
      <div style="display:flex;height:17px;margin:13px 0 9px;gap:3px">
        <div style="flex:72;background:var(--ink)"></div>
        <div style="flex:28;background:var(--ac)"></div>
      </div>
      <div style="display:flex;justify-content:space-between;font-size:15px">
        <span><b>7.200 km</b> geschäftlich</span>
        <span style="color:var(--ac)"><b>2.800 km</b> privat</span>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:19px;border-top:var(--hair);padding-top:14px">
      <div><b style="font-size:18px">Vergleich mit der 1-%-Regel</b><div style="font-size:14px;color:var(--sub);margin-top:3px">Deutschland · Angaben ergänzen</div></div>
      <b style="font-size:24px;color:var(--ac)">→</b>
    </div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:flex;align-items:center;justify-content:space-evenly;height:58px;padding-bottom:30px;border-top:var(--hair);background:var(--card);color:var(--sub);font-size:15px">
    <span>Eingang 3</span><span>Fahrten</span><b style="font-size:31px;color:var(--ink)">＋</b><b style="color:var(--ac)">Bericht</b><span>Mehr</span>
  </nav>
</div>
```

### 5-b Jahresmaß: Statt eines Dokumentassistenten führt eine kilometerbezogene Jahresauswertung zu einer kompakten Monatsvorschau und einer dauerhaft erreichbaren zweigeteilten Exportleiste.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 18px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 32px var(--font-head)">Bericht</b>
      <b style="font:600 16px var(--font-num);color:var(--ac)">M WB 728⌄</b>
    </div>
    <div style="margin:21px 0 9px;display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:18px">Januar–Oktober 2026</b>
      <span style="font-size:15px;color:var(--sub)">Jahresstand</span>
    </div>
    <div style="border-top:var(--rule);padding-top:12px">
      <div style="font:600 43px var(--font-num)">10.000<span style="font-size:21px"> km</span></div>
      <div style="display:flex;justify-content:space-between;margin-top:14px;align-items:baseline">
        <b style="font-size:17px">Geschäftlich</b><b style="font:600 17px var(--font-num)">7.200 km</b>
      </div>
      <div style="height:13px;background:var(--card);margin-top:6px"><div style="width:72%;height:100%;background:var(--ink)"></div></div>
      <div style="display:flex;justify-content:space-between;margin-top:13px;align-items:baseline">
        <b style="font-size:17px;color:var(--ac)">Privat</b><b style="font:600 17px var(--font-num);color:var(--ac)">2.800 km</b>
      </div>
      <div style="height:13px;background:var(--card);margin-top:6px"><div style="width:28%;height:100%;background:var(--ac)"></div></div>
      <div style="display:flex;justify-content:space-between;margin-top:10px;color:var(--sub);font:400 13px var(--font-num)">
        <span>0</span><span>5.000</span><span>10.000 km</span>
      </div>
    </div>
    <div style="background:var(--tint);padding:13px 12px;margin-top:17px;display:flex;justify-content:space-between;align-items:center">
      <div><b style="font-size:18px">Fahrtenbuch oder 1-%-Regel?</b><div style="font-size:14px;margin-top:4px;color:var(--sub)">DE · Kosten und Listenpreis ergänzen</div></div>
      <b style="font-size:23px;color:var(--ac)">→</b>
    </div>
    <div style="margin-top:24px;border-top:var(--rule);padding-top:13px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:23px">Monatsbericht</b><b style="font-size:17px;color:var(--ac)">Okt. 2026⌄</b>
      </div>
      <div style="font-size:15px;color:var(--sub);margin-top:6px">01.10.–31.10. · VW Golf · M WB 728</div>
      <div style="background:var(--card);margin-top:13px;padding:14px">
        <div style="display:flex;justify-content:space-between">
          <b style="font-size:18px">Vorschau · 4 Seiten</b><b style="font-size:17px;color:var(--ac)">Öffnen ›</b>
        </div>
        <div style="display:flex;justify-content:space-between;font:600 15px var(--font-num);margin-top:10px;border-top:var(--hair);padding-top:10px">
          <span>41.460 → 42.480</span><span>1.020 km</span>
        </div>
        <div style="font-size:15px;color:var(--ac2);margin-top:8px">Änderungsprotokoll enthalten</div>
      </div>
    </div>
  </div>
  <div style="position:absolute;bottom:109px;left:18px;right:18px">
    <div style="display:flex;justify-content:space-between;font-size:15px;margin-bottom:8px">
      <span>Oktober 2026 teilen</span><b style="color:var(--ok)">Export bereit</b>
    </div>
    <div style="display:grid;grid-template-columns:1.6fr 1fr;text-align:center;font-size:19px;font-weight:700">
      <div style="padding:16px 0;background:var(--ac);color:var(--onac)">PDF teilen</div>
      <div style="padding:16px 0;background:var(--ink);color:var(--onac)">CSV teilen</div>
    </div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:flex;align-items:center;justify-content:space-evenly;height:58px;padding-bottom:30px;border-top:var(--hair);background:var(--card);color:var(--sub);font-size:15px">
    <span>Eingang 3</span><span>Fahrten</span><b style="font-size:31px;color:var(--ink)">＋</b><b style="color:var(--ac)">Bericht</b><span>Mehr</span>
  </nav>
</div>
```

### 6-a Bordverzeichnis: Statt eines kontobezogenen Einstellungsbereichs führt ein lokaler Datenstatus in ein typografisches Verzeichnis, dessen Gruppen die tatsächlichen Einstellungen bereits rechts in der Zeile zeigen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 18px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 34px var(--font-head)">Mehr</b>
      <span style="font-size:15px;color:var(--sub)">Wegbuch</span>
    </div>
    <div style="border-top:var(--rule);margin-top:16px;padding:13px 0 15px">
      <b style="font-size:21px">Auf diesem iPhone</b>
      <div style="font-size:16px;color:var(--sub);margin-top:4px">Kein Konto. Keine Synchronisierung.</div>
    </div>
    <div style="font:600 14px var(--font-num);color:var(--ac2);margin:7px 0 8px">01 / STAMMDATEN</div>
    <div style="background:var(--card);padding:0 12px;font-size:18px">
      <div style="display:flex;justify-content:space-between;align-items:center;min-height:48px;border-bottom:var(--hair)">
        <b>Fahrzeuge</b><span style="font-size:16px;color:var(--sub)">M WB 728 ›</span>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;min-height:48px;border-bottom:var(--hair)">
        <b>Gespeicherte Orte</b><span style="font-size:16px;color:var(--sub)">12 Orte ›</span>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;min-height:48px">
        <b>Arbeitszeiten</b><span style="font-size:16px;color:var(--sub)">Mo–Fr ›</span>
      </div>
    </div>
    <div style="font:600 14px var(--font-num);color:var(--ac2);margin:19px 0 8px">02 / ERFASSUNG</div>
    <div style="background:var(--card);padding:0 12px;font-size:18px">
      <div style="display:flex;justify-content:space-between;align-items:center;min-height:48px;border-bottom:var(--hair)">
        <b>Auto-Erfassung</b><b style="font-size:16px;color:var(--ok)">Aktiv ›</b>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;min-height:48px;border-bottom:var(--hair)">
        <b>Erinnerungen</b><span style="font-size:16px;color:var(--sub)">18:00 Uhr ›</span>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;min-height:48px">
        <b>Sprache</b><span style="font-size:16px;color:var(--sub)">Deutsch ›</span>
      </div>
    </div>
    <div style="font:600 14px var(--font-num);color:var(--ac2);margin:19px 0 8px">03 / DATEN UND ABO</div>
    <div style="background:var(--card);padding:0 12px;font-size:18px">
      <div style="display:flex;justify-content:space-between;align-items:center;min-height:48px;border-bottom:var(--hair)">
        <b>Sicherung</b><b style="font-size:15px;color:var(--warn)">Noch keine ›</b>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;min-height:48px;border-bottom:var(--hair)">
        <b>Datenschutz</b><span style="color:var(--sub)">›</span>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;min-height:48px">
        <b>Abo verwalten</b><span style="font-size:16px;color:var(--sub)">Gratis ›</span>
      </div>
    </div>
    <div style="font-size:14px;color:var(--sub);line-height:1.3;margin-top:11px">Gratis: Berichte für bis zu 15 Fahrten im Monat.</div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:flex;align-items:center;justify-content:space-evenly;height:58px;padding-bottom:30px;border-top:var(--hair);background:var(--card);color:var(--sub);font-size:15px">
    <span>Eingang 3</span><span>Fahrten</span><b style="font-size:31px;color:var(--ink)">＋</b><span>Bericht</span><b style="color:var(--ac)">Mehr</b>
  </nav>
</div>
```

### 6-b Fahrzeugakte: Statt einer flachen Einstellungsliste stehen das aktive Fahrzeug, ein Ablaufplan der Erfassung und eine gesonderte lokale Datensicherung im Vordergrund.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 18px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 33px var(--font-head)">Mehr</b>
      <b style="font-size:16px;color:var(--ac)">Deutsch⌄</b>
    </div>
    <div style="margin-top:15px;background:var(--ink);color:var(--onac);padding:15px">
      <div style="display:flex;justify-content:space-between;font-size:15px">
        <span>Aktives Fahrzeug</span><b>Fahrzeuge ›</b>
      </div>
      <div style="font:600 33px var(--font-num);margin:9px 0 7px;letter-spacing:1px">M WB 728</div>
      <div style="display:flex;justify-content:space-between;font-size:16px">
        <span>VW Golf · Deutschland</span><span>42.618 km</span>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin:21px 0 11px">
      <b style="font-size:22px">Erfassung</b><b style="font-size:16px;color:var(--ok)">Automatisch an ›</b>
    </div>
    <div style="border-top:var(--rule);padding-top:11px">
      <div style="display:grid;grid-template-columns:86px 1fr;gap:12px;align-items:center;padding:4px 0 13px">
        <b style="font:600 15px var(--font-num)">08–17</b>
        <div style="border-left:var(--hair);padding-left:12px">
          <div style="display:flex;justify-content:space-between"><b style="font-size:18px">Arbeitszeiten</b><b>›</b></div>
          <div style="font-size:15px;color:var(--sub);margin-top:3px">Montag bis Freitag</div>
        </div>
      </div>
      <div style="display:grid;grid-template-columns:86px 1fr;gap:12px;align-items:center;padding:10px 0 13px;border-top:var(--hair)">
        <b style="font:600 15px var(--font-num)">18:00</b>
        <div style="border-left:var(--hair);padding-left:12px">
          <div style="display:flex;justify-content:space-between"><b style="font-size:18px">Erinnerungen</b><b>›</b></div>
          <div style="font-size:15px;color:var(--sub);margin-top:3px">Bei offenen Fahrten</div>
        </div>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;border-top:var(--hair);padding:13px 0">
        <b style="font-size:18px">Gespeicherte Orte</b><span style="font-size:16px;color:var(--sub)">12 Orte ›</span>
      </div>
    </div>
    <div style="margin-top:10px;background:var(--card);padding:14px;border-top:var(--rule)">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:20px">Lokale Daten</b><b style="font-size:15px;color:var(--ac)">Datenschutz ›</b>
      </div>
      <div style="font-size:15px;color:var(--sub);line-height:1.35;margin-top:7px">Nur auf diesem iPhone. Ohne Sicherung können Fahrten bei Geräteverlust verloren gehen.</div>
      <div style="font-size:17px;color:var(--ac);font-weight:700;margin-top:12px">Erste Sicherung erstellen →</div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;border-top:var(--hair);margin-top:17px;padding-top:13px">
      <div><b style="font-size:18px">Abo · Gratis</b><div style="font-size:14px;color:var(--sub);margin-top:3px">15 Fahrten je Monatsbericht</div></div>
      <b style="font-size:16px;color:var(--ac)">Verwalten ›</b>
    </div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:flex;align-items:center;justify-content:space-evenly;height:58px;padding-bottom:30px;border-top:var(--hair);background:var(--card);color:var(--sub);font-size:15px">
    <span>Eingang 3</span><span>Fahrten</span><b style="font-size:31px;color:var(--ink)">＋</b><span>Bericht</span><b style="color:var(--ac)">Mehr</b>
  </nav>
</div>
```

### 7-a Erster Bucheintrag: Statt einer Konto- und Berechtigungskette entsteht das erste Fahrzeug als vollständig sichtbarer Eröffnungsbeleg mit Kennzeichen, Anfangsstand und einem einzigen Abschlussknopf.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:55px 18px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:600 17px var(--font-num);letter-spacing:1px">WEGBUCH</b>
      <b style="font-size:16px;color:var(--ac)">Deutsch⌄</b>
    </div>
    <div style="font:700 35px var(--font-head);line-height:1.08;margin:27px 0 12px">Das erste<br>Fahrzeug anlegen</div>
    <div style="font-size:18px;color:var(--sub);line-height:1.35;max-width:330px">Kennzeichen und Kilometerstand genügen für den Anfang.</div>
    <div style="margin-top:24px;background:var(--card);border-top:var(--rule);padding:0 15px">
      <div style="display:flex;justify-content:space-between;align-items:center;padding:13px 0;border-bottom:var(--hair)">
        <span style="font:600 14px var(--font-num);color:var(--ac2)">W/000</span>
        <b style="font-size:16px">Anfangsstand</b>
      </div>
      <div style="padding:16px 0;border-bottom:var(--hair)">
        <div style="font-size:16px;color:var(--sub)">Kennzeichen</div>
        <div style="font:600 30px var(--font-num);letter-spacing:2px;margin-top:5px">M WB 728</div>
      </div>
      <div style="padding:16px 0;border-bottom:var(--hair)">
        <div style="font-size:16px;color:var(--sub)">Kilometerstand am Tacho</div>
        <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:5px">
          <b style="font:600 35px var(--font-num)">32.480</b><b style="font-size:21px">km</b>
        </div>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;padding:15px 0;border-bottom:var(--hair);font-size:17px">
        <span style="color:var(--sub)">Abgelesen am</span><b>02.01.2026⌄</b>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;padding:15px 0;font-size:17px">
        <span style="color:var(--sub)">Land</span><b>Deutschland⌄</b>
      </div>
    </div>
    <div style="border-left:var(--rule);padding-left:12px;margin-top:19px;line-height:1.35">
      <b style="font-size:17px">Ohne Konto</b>
      <div style="font-size:16px;color:var(--sub);margin-top:3px">Ihre Fahrten bleiben auf diesem iPhone.</div>
    </div>
  </div>
  <div style="position:absolute;bottom:45px;left:18px;right:18px">
    <div style="font-size:16px;line-height:1.3;color:var(--sub);margin-bottom:15px">Die automatische Erfassung können Sie anschließend einrichten.</div>
    <div style="background:var(--ac);color:var(--onac);border-radius:var(--radius);font-size:20px;font-weight:700;padding:18px;text-align:center">Fahrtenbuch anlegen →</div>
    <div style="font-size:15px;color:var(--sub);margin-top:15px">Keine Standortfreigabe für manuelle Einträge nötig.</div>
  </div>
</div>
```

### 7-b Nullpunkt: Statt eines mehrstufigen allgemeinen Einstiegs beginnt die Einrichtung mit einem dominanten Tachostand, einer alternativen Fotoeingabe und einer nachgeordneten Fahrzeugzuordnung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:55px 18px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:600 17px var(--font-num)">WEGBUCH</b>
      <span style="font-size:16px;color:var(--ac)">Deutsch⌄</span>
    </div>
    <div style="font:700 32px var(--font-head);line-height:1.1;margin:28px 0 12px">Wo beginnt Ihr<br>Fahrtenbuch?</div>
    <div style="font-size:17px;color:var(--sub);line-height:1.35">Lesen Sie den aktuellen Stand am Kilometerzähler Ihres Fahrzeugs ab.</div>
  </div>
  <div style="margin-top:22px;background:var(--ink);color:var(--onac);padding:19px 18px 22px">
    <div style="display:flex;justify-content:space-between;font-size:15px">
      <span>Kilometerstand</span><span>02.01.2026⌄</span>
    </div>
    <div style="display:flex;align-items:baseline;gap:12px;margin:13px 0 16px">
      <b style="font:600 49px var(--font-num);letter-spacing:1px">32.480</b><b style="font-size:22px">km</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;border-top:var(--hair);padding-top:14px">
      <b style="font-size:17px">Zahl bearbeiten</b><span style="font-size:15px">oder</span><b style="font-size:17px">Tacho-Foto</b>
    </div>
  </div>
  <div style="padding:23px 18px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:23px">Fahrzeug zuordnen</b>
      <span style="font:600 14px var(--font-num);color:var(--ac2)">W/000</span>
    </div>
    <div style="border-top:var(--rule);margin-top:12px;padding:15px 0;border-bottom:var(--hair)">
      <div style="font-size:16px;color:var(--sub)">Kennzeichen</div>
      <div style="font:600 29px var(--font-num);letter-spacing:2px;margin-top:6px">M WB 728</div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:15px 0;border-bottom:var(--hair);font-size:17px">
      <span>Land des Fahrtenbuchs</span><b>Deutschland⌄</b>
    </div>
    <div style="font-size:16px;line-height:1.35;color:var(--sub);margin-top:17px">Dieser Stand bildet den Anfang Ihrer Kilometerkette. Spätere Korrekturen bleiben sichtbar.</div>
  </div>
  <div style="position:absolute;bottom:46px;left:18px;right:18px">
    <div style="display:flex;justify-content:space-between;margin-bottom:13px;font-size:16px">
      <b>Kein Konto nötig</b><span style="color:var(--sub)">Lokal auf dem iPhone</span>
    </div>
    <div style="background:var(--ac);color:var(--onac);border-radius:var(--radius);font-size:20px;font-weight:700;padding:18px;text-align:center">Anfangsstand speichern</div>
    <div style="font-size:15px;color:var(--sub);margin-top:14px">Danach: erste Fahrt eintragen oder automatische Erfassung einrichten.</div>
  </div>
</div>
```

Bei der Ersteinrichtung entfällt in beiden Varianten die Menüleiste bewusst bis zum Anlegen des ersten Fahrzeugs. Es handelt sich um einen vorgelagerten Einrichtungsvorgang, nicht um einen sechsten Reiter. Danach beginnt die reguläre Navigation mit dem Eingang.

## 3. Empfehlungen je Bildschirm nach A–F

**Bewertungsgrundlage:** Der Auftrag nennt Gewichte, aber keine Definitionen für A–F. Ich werde keine vermeintlich vorgegebenen Kriterien erfinden. Für diese Bewertung verwende ich deshalb folgende ausdrücklich **eigene Operationalisierung**.

| Kriterium | Gewicht | Bewertungsfrage |
|---|---:|---|
| A – Aufgabenerfüllung | 25 % | Wie schnell und fehlerarm gelingt die Hauptaufgabe? |
| B – Eigenständigkeit | 20 % | Wie deutlich unterscheiden sich Aufbau und Bedienkonzept vom beschriebenen Leitbild? |
| C – Lesbarkeit | 15 % | Sind Hierarchie, Kontrast, Zahlen und Zustände auch unter ungünstigen Bedingungen verständlich? |
| D – Markencharakter | 10 % | Ist der Bildschirm als Wegbuch wiedererkennbar? |
| E – Produkttauglichkeit | 20 % | Funktioniert der Entwurf auch mit realen Daten, Fehlern, Korrekturen und Zustandswechseln? |
| F – Umsetzbarkeit | 10 % | Wie robust ist er für acht Sprachen, größere Schrift und native iPhone-Implementierung? |

**Bewertungen sind fachliche Schätzungen von 1 bis 10**, keine Ergebnisse eines Nutzertests. Die gewichteten Gesamtwerte sind daraus berechnet.

### 3.1 Bewertungsmatrix

| Bildschirm | Variante | A | B | C | D | E | F | Gesamt / 10 |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Eingang | **1-a Fristenbuch** | 9 | 9 | 9 | 9 | 9 | 8 | **8,90** |
| | 1-b Tagesbeleg | 8 | 9 | 8 | 9 | 8 | 7 | 8,20 |
| Einordnen | **2-a Schreibblatt** | 9 | 8 | 9 | 8 | 9 | 8 | **8,60** |
| | 2-b Fehlstelle | 8 | 9 | 8 | 9 | 8 | 7 | 8,20 |
| Plus-Menü | **3-a Kilometerpult** | 9 | 8 | 9 | 8 | 9 | 9 | **8,70** |
| | 3-b Fahrtenschreiber | 8 | 9 | 9 | 9 | 8 | 7 | 8,35 |
| Fahrten | **4-a Tachoschiene** | 9 | 10 | 9 | 9 | 9 | 8 | **9,10** |
| | 4-b Kilometerbilanz | 8 | 9 | 8 | 9 | 8 | 7 | 8,20 |
| Bericht | **5-a Druckbogen** | 9 | 8 | 9 | 9 | 9 | 8 | **8,70** |
| | 5-b Jahresmaß | 8 | 9 | 8 | 8 | 8 | 8 | 8,20 |
| Mehr | 6-a Bordverzeichnis | 9 | 8 | 9 | 7 | 9 | 9 | 8,60 |
| | **6-b Fahrzeugakte** | 9 | 9 | 9 | 9 | 9 | 8 | **8,90** |
| Ersteinrichtung | **7-a Erster Bucheintrag** | 10 | 8 | 9 | 8 | 9 | 9 | **8,95** |
| | 7-b Nullpunkt | 8 | 9 | 9 | 9 | 8 | 8 | 8,45 |

### 3.2 Entscheidung und Begründung

#### 1. Eingang → Variante a

| Kriterium | Begründung |
|---|---|
| A | Mehrere Fahrten gleichzeitig überblicken, einordnen und gesammelt bestätigen. |
| B | Fristkamm, Belegregister, Fälligkeitssortierung und Wischsatz verändern den beschriebenen Aufbau deutlich. |
| C | Die wichtigste Information „Heute“ steht vor allen anderen Zuständen. |
| D | Hier entsteht die stärkste Kombination aus Fristkamm und Belegfahne. |
| E | Ein Register funktioniert auch bei 30 offenen Fahrten besser als ein formatfüllender Einzelbeleg. |
| F | Die festen Spalten für Datum und Frist brauchen bei Übersetzungen eine alternative zweizeilige Darstellung. |

**Unbedingt ändern, bevor gebaut wird:** „Alle bestätigen“ darf keine unvollständigen geschäftlichen Fahrten stillschweigend übernehmen. Die zweite Bestätigung muss beispielsweise lauten: „3 vollständige Vorschläge übernehmen. 2 Fahrten bleiben offen.“

Außerdem ist ein Wisch nicht automatisch eine abgeschlossene Einordnung. Fehlen Pflichtangaben, muss der Wisch gezielt zur Ergänzung führen. Das Versprechen „jede Fahrt mit einem Wisch“ wäre sonst zu weitgehend.

#### 2. Einordnen → Variante a

| Kriterium | Begründung |
|---|---|
| A | Die drei geschäftlichen Angaben sind gleichzeitig sichtbar und kontrollierbar. |
| B | Durchgehendes Schreibblatt statt verschiedener nachgelagerter Auswahlmasken. |
| C | Feldbezeichnungen bleiben nach dem Ausfüllen sichtbar. |
| D | Nummerierung und Satzlinien führen die Gestaltung des Buchs fort. |
| E | Vollständige und unvollständige Datensätze lassen sich mit derselben Grundstruktur behandeln. |
| F | Normale beschriftete Eingabefelder sind robuster als eine wechselnde Frageoberfläche. |

**Von b übernehmen:** die gezielte Hervorhebung der fehlenden Angabe. Variante b ist als eigener Fehlerzustand wertvoller denn als regulärer Bildschirm.

Die Fahrtart „Arbeitsweg“ darf nicht lediglich als Unteroption von „Privat“ versteckt werden. Sie braucht eine eigene verständliche Auswahl und eine eigenständige spätere Auswertung.

#### 3. Plus-Menü → Variante a

| Kriterium | Begründung |
|---|---|
| A | Alle drei Kernaufgaben sind ohne weitere Auswahl sichtbar. |
| B | Der Kilometerstand und die beiden unmittelbaren Eingabewege sind eine eigenständige Informationsarchitektur. |
| C | Der große Zahlenwert ist sofort erfassbar. |
| D | Das Kilometerpult passt zur mechanisch-typografischen Markenidee. |
| E | Es funktioniert auch ohne laufende Aufzeichnung und ohne automatische Erfassung. |
| F | Die Gliederung bleibt bei längeren Beschriftungen relativ stabil. |

**Strenger Einwand:** Die Varianten zeigen unterschiedliche Betriebszustände. Sie sind deshalb nicht vollständig direkt vergleichbar. Die richtige Produktentscheidung lautet **a im Ruhezustand, wesentliche Elemente aus b bei laufender Fahrt**.

Der rechnerische Stand und der tatsächlich abgelesene Tachostand müssen sprachlich und technisch getrennt bleiben. Ein errechneter Wert darf niemals wie eine echte Ablesung behandelt werden.

Die Taktskala in a würde ich nur behalten, wenn sie später einen fachlichen Wert erhält, beispielsweise die Abweichung zur letzten Ablesung. Als reine Dekoration ist sie verzichtbar.

#### 4. Fahrten → Variante a

| Kriterium | Begründung |
|---|---|
| A | Ein fehlender Streckenabschnitt ist genau dort sichtbar, wo er entstanden ist. |
| B | Die Kilometerstandsschiene verändert Hauptelement, Anordnung, Gruppierung und Darstellung der Änderungen. |
| C | Anfangs- und Endstände lassen sich direkt untereinander vergleichen. |
| D | Das Buch besitzt eine charakteristische visuelle Grammatik statt gewöhnlicher Fahrtenkarten. |
| E | Änderungen können in ihrem ursprünglichen Zusammenhang erscheinen. |
| F | Die feste Zahlenspalte lässt ausreichend Platz für einen umbruchfähigen Beschreibungsteil. |

**Das ist der stärkste Entwurf der gesamten App.**

Der Marktvergleich aus der Vorlage beschreibt ein Änderungsprotokoll im Bericht. Eine direkt lesbare, fortlaufende Kilometerkette mit sichtbaren Korrekturen ist demgegenüber ein verständlicher eigener Produktnutzen.

Dafür müssen die angezeigten Werte tatsächlich konsistent sein:

| Kontrollrechnung des Beispiels | Wert |
|---|---:|
| Monatsanfang | 42.480 km |
| Monatsende | 42.540 km |
| Tatsächliche Differenz der Stände | 60 km |
| Summe erfasster Fahrten | 52 km |
| Ungeklärte Differenz | **8 km** |

Eine fehlende Strecke ist ein Klärungsbedarf, kein Beweis dafür, dass der Nutzer eine Fahrt vergessen hat. Ablesefehler und Messabweichungen kommen ebenfalls als Ursache infrage.

**Von b übernehmen:** die Monatsbilanz als aufklappbare Prüfzusammenfassung. Nicht dauerhaft oberhalb des Buchs, sonst verdrängt sie das eigentliche Register.

#### 5. Bericht → Variante a

| Kriterium | Begründung |
|---|---|
| A | Zeitraum, Fahrzeug und PDF-Ausgabe sind unmittelbar erreichbar. |
| B | Die Dokumentvorschau ersetzt den beschriebenen Erstellungs- und Downloadablauf. |
| C | Die Gliederung entspricht der tatsächlichen Aufgabe: prüfen, ausgeben, anschließend auswerten. |
| D | Der gesetzte Druckbogen bildet die Gestaltung des digitalen Buchs im Export ab. |
| E | Vorschau, Änderungsverlauf und Ausgabestatus lassen sich nachvollziehbar miteinander verbinden. |
| F | Der Dokumentausschnitt lässt sich unabhängig von der App-Sprache skalieren und öffnen. |

Der Nutzer öffnet „Bericht“ hauptsächlich, weil er **einen Bericht benötigt**. Nicht, weil er eine Jahresstatistik betrachten möchte. Deshalb lehne ich b als Standard ab.

Den Vergleich zur 1-%-Regel würde ich nicht als sofortiges Sparversprechen umsetzen. Ohne die erforderlichen Fahrzeug-, Kosten- und Nutzungsangaben wäre ein prominent angezeigtes Ergebnis irreführend. Für Österreich gehört die deutsche Vergleichsfunktion nicht unverändert in die Oberfläche.

**Wichtig für das Abo:** Die Gratisgrenze der Vorlage ist nicht eindeutig. An einer Stelle sind es 15 Fahrten im Monat, beim Leitbild dagegen 15 Fahrten im Bericht. Meine Empfehlung ist eindeutig:

- Fahrten unbegrenzt erfassen und bearbeiten.
- Berichtsgrenze von Anfang an sichtbar erklären.
- Kein stillschweigend abgeschnittener Monatsbericht.
- Keine Überraschungsbezahlseite erst nach dem vermeintlich erfolgreichen Export.
- Bereits vorhandene eigene Daten dürfen nicht mit einer unklaren Bezahlschranke verwechselt werden.

Die gezeigte direkte Exportoberfläche setzt einen für den jeweiligen Bericht freigeschalteten Zustand voraus.

#### 6. Mehr → Variante b

| Kriterium | Begründung |
|---|---|
| A | Das aktive Fahrzeug und die wichtigsten Erfassungsbedingungen sind direkt überprüfbar. |
| B | Fahrzeugakte, zeitliche Erfassungsdarstellung und lokale Datenverwaltung ersetzen eine gewöhnliche Einstellungsliste. |
| C | Das Kennzeichen verhindert Verwechslungen bei mehreren Fahrzeugen. |
| D | Der dunkle Fahrzeugkopf nimmt das Kilometerpult und die Zahlentypografie wieder auf. |
| E | Die lokale Speicherung und das Risiko fehlender Sicherungen werden sichtbar gemacht. |
| F | Einzelne Zeit- und Textspalten müssen bei großen Schriftgrößen umbrechen. |

**Hier widerspreche ich dem bequemen Teil des Solls besonders deutlich:** „Alles bleibt auf dem iPhone“ ist gleichzeitig Verkaufsargument und erhebliches Verlustrisiko.

Eine App, deren zentrale Aufgabe die langfristige Dokumentation ist, sollte eine nachvollziehbare Sicherungs- und Wiederherstellungsfunktion nicht auf unbestimmte Zeit verschieben. Ein PDF ist kein vollständiger Ersatz für eine wiederherstellbare Datenbank einschließlich Änderungsverlauf.

Die Formulierung „Nur auf diesem iPhone“ ist außerdem erst nach technischer Prüfung aller Sicherungs-, Export- und Betriebssystempfade belastbar. Insbesondere muss geklärt sein, wie das Betriebssystem mit App-Daten in Gerätesicherungen umgeht.

#### 7. Ersteinrichtung → Variante a

| Kriterium | Begründung |
|---|---|
| A | Die notwendige Aufgabe ist ohne Einführungstour, Konto oder vorgezogene Berechtigungsabfragen lösbar. |
| B | Eröffnungsbeleg statt mehrstufiger Kontoeinrichtung. |
| C | Kennzeichen, Anfangsstand und Datum sind gemeinsam kontrollierbar. |
| D | `W/000` bereitet die spätere Belegkette vor. |
| E | Manuelle Nutzung funktioniert unabhängig von Foto und automatischer Erfassung. |
| F | Standardfelder und ein Abschlussknopf sind bei Übersetzungen und größeren Schriftgrößen besonders robust. |

**Keine Kameraabfrage, keine Standortabfrage, keine Abo-Anfrage vor dem ersten Fahrzeug.** Erst muss der Nutzer verstehen, was er gerade anlegt.

Die vorgelagerte Fotoeingabe aus b wäre für die erste Testversion zusätzlich eine unnötige technische Abhängigkeit. Sie kann später als Alternative direkt innerhalb des Kilometerstandsfelds ergänzt werden.

Die gezeigten Werte sind ausgefüllte Musterzustände. In der echten Ersteinrichtung dürfen weder ein erfundenes Kennzeichen noch ein beispielhafter Kilometerstand als bereits gültige Eingabe erscheinen.

### 3.3 Verbindliche Gesamtauswahl

| Bildschirm | Bauen | Aus der anderen Variante übernehmen |
|---|---|---|
| 1 Eingang | **a – Fristenbuch** | Direkte Privat-/Geschäftlich-Auswahl als Alternative zum Wischen |
| 2 Einordnen | **a – Schreibblatt** | Hervorgehobene einzelne Fehlstelle |
| 3 Plus | **a – Kilometerpult** | Laufende Fahrt mit großem Beenden-Knopf |
| 4 Fahrten | **a – Tachoschiene** | Aufklappbare Kilometerbilanz |
| 5 Bericht | **a – Druckbogen** | Jahresvergleich als vertiefende Ansicht |
| 6 Mehr | **b – Fahrzeugakte** | Vollständiges, erweiterbares Einstellungsverzeichnis |
| 7 Ersteinrichtung | **a – Erster Bucheintrag** | Spätere optionale Fotoeingabe |

**Abschließende Qualitätsgrenzen:**

- **Layout:** Die statischen HTML-Entwürfe sind nicht auf echten Geräten gerendert oder mit acht Sprachen getestet. Für die Umsetzung müssen Scrollbereiche, dynamische Schriftgrößen, mehrzeilige Beschriftungen, Tastaturzustände und ausreichend große Bedienflächen geprüft werden. Eine feste Höhe von 844 px ist ein Entwurfsformat, kein Produktionslayout.
- **Bedienung:** Wischen braucht immer eine sichtbare Alternative. Das gilt insbesondere für mehrdeutige Fahrten und Arbeitswege.
- **App Store:** Aus dem Gedächtnis betreffen Apples Richtlinien 4.1 unter anderem Nachahmungen und 4.3 unter anderem Spam beziehungsweise unzureichend eigenständige Apps. Die Vorgabe „drei von sechs Aufbaupunkten anders“ ist jedoch eine **interne Entwurfsregel, keine mir bekannte Apple-Freigabeformel**. Die aktuelle Richtlinienfassung wäre vor Einreichung gesondert zu prüfen.
- **Markenstrategie:** Wegbuch sollte nicht über „Driversnote, aber günstiger“ definiert werden. Das ist leicht kopierbar und bindet die Wahrnehmung dauerhaft an den Wettbewerber.

**Mein Urteil:** Die eigenständigste Produktkombination ist **Fristkamm im Eingang, Tachoschiene im Buch und Druckbogen im Bericht**. Diese drei Elemente erzählen gemeinsam, was Wegbuch besser machen will: rechtzeitig einordnen, Kilometer nachvollziehen und Änderungen sichtbar ausgeben. Dafür lohnt sich ein eigener visueller Stil – und dafür lässt sich wesentlich überzeugender ein Abo begründen als für einen weiteren hübschen Kilometerzähler.
