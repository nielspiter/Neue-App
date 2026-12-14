# Gegenlesen: frage-design-wegbuch-entwurf-1

Stand: 2026-12-14 20:11 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-wegbuch-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-wegbuch-soll.md · geschätzte Kosten: 0.99 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil: „Streckensatz“

**Inspiration:** Ein gedruckter Streckenfahrplan trifft auf das mechanische Rollenzählwerk eines Kilometerzählers – mit präzisen Zahlenkolonnen, angeschnittenen Farbflächen und wenigen, unübersehbaren Handlungsangeboten.

### Gestalterische Entscheidungen

| Element | Entscheidung |
|---|---|
| Grundton | Helles, leicht violettes Papier; fast schwarze Tinte; kräftiges Signalgelb |
| Hauptschrift | **Fira Sans**, Google Fonts, 400/500/600/700 |
| Überschriften | **Barlow Condensed**, Google Fonts, 600/700/800 |
| Zahlen | Barlow Condensed, bevorzugt mit gleich breiten Ziffern |
| Flächen | Zusammenhängende Satzflächen statt schwebender Karten |
| Trennung | Gedruckte Linien, Einzüge, Farbwechsel und bewusst freie Flächen |
| Hauptaktion | Gelbe, breite Druckfläche mit dunkler Beschriftung |
| Nebenaktion | Violetter Text oder violette Markierung |
| Warnung | Dunkles Himbeerrot, immer zusätzlich durch Text oder Zeichen erklärt |
| Navigation | Stabile untere Leiste, gelbes Plus, aktiver Reiter mit violetter Hinterlegung |
| Rhythmus | 56–64 px für zentrale Zahlen, 34–44 px für Überschriften, 17–19 px für Inhalte, 14–15 px für ergänzende Angaben |

### Eigene Markenzeichen

1. **Fristkamm:** Sieben nebeneinanderstehende Druckstriche zeigen die verstrichenen Tage einer Fahrt. Der letzte Strich wird bei Fälligkeit rot. Keine Kreisdiagramme.
2. **Kilometerschnitt:** Die Fahrtdistanz steht auf einem leicht schräg gesetzten gelben Abschnitt. Er erinnert an einen abgetrennten Abschnitt eines Fahrscheins.
3. **Tachofuge:** Kilometerstände bilden eine durchgehende Zahlenfolge. Die Endzahl einer Fahrt wird zum Anfang der nächsten; Unterbrechungen werden unmittelbar an dieser Stelle sichtbar.
4. **Korrektursatz:** Änderungen erscheinen eingerückt unter dem ursprünglichen Eintrag, mit alter Angabe, neuer Angabe und Zeitverzug.

Die ersten beiden Markenzeichen erscheinen in beiden Startvarianten.

### CSS-Variablen

```css
:root {
  --bg: #F5F3FA;
  --card: #FFFFFF;
  --ink: #241B31;
  --sub: #61556B;
  --line: #887C94;
  --hair: #D8D0E1;
  --ac: #FFD339;
  --onac: #21172D;
  --ac2: #65249B;
  --warn: #A51B46;
  --ok: #216344;
  --tint: #E9DDF8;
  --radius: 6px;
  --rule: 2px solid var(--ink);
  --font: "Fira Sans", sans-serif;
  --font-head: "Barlow Condensed", sans-serif;
  --font-num: "Barlow Condensed", sans-serif;
}
```

**Einordnung der Verlässlichkeit:**

- **Sicher aus dem Auftrag:** Funktionsumfang, gewünschte Bedienabläufe, gestalterische Ausschlüsse und beschriebene Unterschiede zum Leitbild.
- **Aus dem Fachgedächtnis:** Eigenschaften der Schriftfamilien, typische iPhone-Bedienmuster und grundlegende Anforderungen an verständliche Formulare. Nicht live überprüft.
- **Entwurfsentscheidung:** Sämtliche Farben, Maße, Markenzeichen, Anordnungen und Beispielinhalte.
- **Schätzung:** Erwartete Bedienbarkeit sowie die spätere Bewertung. Ohne Bildschirmaufnahmen des Wettbewerbers lässt sich die tatsächliche visuelle Eigenständigkeit nicht abschließend beurteilen.

**Wichtiger Widerspruch:** Drei abweichende Aufbaupunkte sind eine brauchbare interne Designprüfung, aber kein Nachweis für die Erfüllung von Apples Prüfregeln. Die Differenzierung muss auch im tatsächlichen Produktverhalten erkennbar sein.

---

## 2. Bildschirmvarianten

Die folgenden Blöcke setzen die gemeinsamen CSS-Variablen und die geladenen Schriftfamilien voraus. Jeder Block ist ein eigenständiges statisches Bildschirmmodell mit 390 × 844 px.

Die freie Fläche oben und unten berücksichtigt die iPhone-Systembereiche näherungsweise. Eingabefelder, Wischgesten und Knöpfe sind visualisiert, nicht programmiert.

Die Vergleichssätze beziehen sich ausschließlich auf den **beschriebenen** Wettbewerberaufbau. Bei unbekannten Wettbewerberdetails kennzeichne ich die fehlende Vergleichsgrundlage.

### 1-a Fristblatt: Statt einer chronologischen Kartenliste mit Erfassungsschalter stehen die älteste Frist, eine hervorgehobene Einzelfahrt und die feste Sammelaktion im Mittelpunkt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="display:flex;justify-content:space-between;font-size:15px;font-weight:500;color:var(--sub)">
      <span>MO · 14. DEZEMBER</span><span>L WB 240</span>
    </div>
    <div style="display:flex;align-items:baseline;justify-content:space-between;margin:4px 0 12px">
      <b style="font:800 48px/1 var(--font-head)">Eingang</b>
      <b style="font:700 26px var(--font-num)">3 offen</b>
    </div>
    <div style="background:var(--ink);color:var(--card);padding:17px 16px 0">
      <div style="display:flex;align-items:baseline;justify-content:space-between">
        <b style="font:700 29px var(--font-head);color:var(--ac)">Heute fällig</b>
        <span style="font-size:15px">Tag 7 von 7</span>
      </div>
      <div style="display:flex;gap:5px;height:8px;margin:9px 0 17px">
        <i style="flex:1;background:var(--ac)"></i><i style="flex:1;background:var(--ac)"></i>
        <i style="flex:1;background:var(--ac)"></i><i style="flex:1;background:var(--ac)"></i>
        <i style="flex:1;background:var(--ac)"></i><i style="flex:1;background:var(--ac)"></i>
        <i style="flex:1;background:var(--warn);outline:var(--rule);outline-color:var(--card)"></i>
      </div>
      <div style="font-size:15px">7. Dez. · 08:10–09:02 Uhr</div>
      <div style="display:flex;align-items:center;justify-content:space-between;margin:5px 0 10px">
        <div style="font:700 34px/1.03 var(--font-head)">Leipzig<br>→ Halle (Saale)</div>
        <div style="background:var(--ac);color:var(--onac);padding:6px 11px;transform:skew(-9deg);font:700 29px var(--font-num)">42 km</div>
      </div>
      <div style="font-size:17px;line-height:1.4">Geschäftlich vorgeschlagen<br>Standabnahme · Kern Messebau</div>
      <div style="display:flex;justify-content:space-between;align-items:center;margin:16px -16px 0;padding:15px 16px;background:var(--tint);color:var(--ink);font-weight:600">
        <span>← Privat</span><span style="color:var(--ac2)">Geschäftlich →</span>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:15px 0;border-bottom:var(--rule);border-color:var(--hair)">
      <div>
        <div style="font-size:14px;color:var(--sub)">9. Dez. · noch 2 Tage</div>
        <b style="font-size:18px;display:block;margin:4px 0">Halle → Leipzig</b>
        <span style="color:var(--sub);font-size:15px">Privat · 17:40 Uhr</span>
      </div>
      <b style="font:700 26px var(--font-num)">42 km</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:15px 0">
      <div>
        <div style="font-size:14px;color:var(--sub)">12. Dez. · noch 5 Tage</div>
        <b style="font-size:18px;display:block;margin:4px 0">Leipzig → Taucha</b>
        <span style="color:var(--sub);font-size:15px">Arbeitsweg · 07:35 Uhr</span>
      </div>
      <b style="font:700 26px var(--font-num)">12 km</b>
    </div>
  </div>
  <div style="position:absolute;bottom:108px;left:20px;right:20px">
    <div style="font-size:14px;color:var(--sub);margin-bottom:9px">Eine Fahrt antippen, um Angaben zu ändern.</div>
    <div style="background:var(--ac);color:var(--onac);padding:16px;border-radius:var(--radius);display:flex;justify-content:space-between;font-size:19px;font-weight:700">
      <span>Alle bestätigen</span><span>3 Fahrten →</span>
    </div>
  </div>
  <div style="position:absolute;inset:auto 0 0;height:88px;border-top:var(--rule);display:grid;grid-template-columns:1.25fr 1fr 54px 1fr 1fr;align-content:start;background:var(--card);font-size:15px;text-align:center;line-height:56px">
    <b style="background:var(--tint);color:var(--ac2)">Eingang 3</b><span>Fahrten</span><b style="background:var(--ac);color:var(--onac);font-size:30px">＋</b><span>Bericht</span><span>Mehr</span>
  </div>
</div>
```

### 1-b Fristenregister: Statt gleichgewichteter Fahrtkarten bilden eine gemeinsame Fristenachse, ein vorangestellter Sammelknopf und zeitlich gegliederte Zeilen den Eingang.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ac);color:var(--onac);padding:52px 20px 20px">
    <div style="display:flex;justify-content:space-between;font-size:15px;font-weight:600">
      <span>EINGANG</span><span>14.12.2026</span>
    </div>
    <div style="display:flex;gap:16px;align-items:center;margin:5px 0 13px">
      <b style="font:800 82px/.95 var(--font-num)">3</b>
      <div style="font:700 30px/1.08 var(--font-head)">Fahrten offen<br><span style="font-size:23px">Eine davon heute fällig</span></div>
    </div>
    <div style="background:var(--ink);color:var(--card);padding:15px 16px;display:flex;justify-content:space-between;font-size:18px;font-weight:600;border-radius:var(--radius)">
      <span>Alle bestätigen</span><span>96 km →</span>
    </div>
  </div>
  <div style="padding:18px 20px 0">
    <div style="display:grid;grid-template-columns:77px 1fr;align-items:center;color:var(--sub);font-size:14px;font-weight:600;padding-bottom:10px;border-bottom:var(--rule)">
      <span>FRIST</span><span>FAHRT · L WB 240</span>
    </div>
    <div style="display:grid;grid-template-columns:77px 1fr;padding:18px 0;border-bottom:var(--rule);border-color:var(--hair)">
      <div style="color:var(--warn)">
        <b style="font:700 27px var(--font-head)">Heute</b>
        <div style="display:flex;gap:3px;height:16px;margin-top:7px">
          <i style="width:5px;background:var(--ink)"></i><i style="width:5px;background:var(--ink)"></i>
          <i style="width:5px;background:var(--ink)"></i><i style="width:5px;background:var(--ink)"></i>
          <i style="width:5px;background:var(--ink)"></i><i style="width:5px;background:var(--ink)"></i>
          <i style="width:5px;background:var(--warn)"></i>
        </div>
      </div>
      <div>
        <div style="display:flex;justify-content:space-between;align-items:center">
          <b style="font-size:19px">Leipzig → Halle</b>
          <b style="background:var(--ac);color:var(--onac);padding:3px 7px;transform:skew(-9deg);font:700 21px var(--font-num)">42 km</b>
        </div>
        <div style="color:var(--sub);font-size:15px;margin:5px 0">7. Dez. · 08:10–09:02</div>
        <div style="font-weight:600;color:var(--ac2)">Geschäftlich</div>
        <div style="font-size:15px;margin-top:3px">Standabnahme · Kern Messebau</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:77px 1fr;padding:18px 0;border-bottom:var(--rule);border-color:var(--hair)">
      <div>
        <b style="font:700 29px var(--font-num)">2 Tage</b>
        <div style="display:flex;gap:3px;height:16px;margin-top:7px">
          <i style="width:5px;background:var(--ink)"></i><i style="width:5px;background:var(--ink)"></i>
          <i style="width:5px;background:var(--ink)"></i><i style="width:5px;background:var(--ink)"></i>
          <i style="width:5px;background:var(--ink)"></i><i style="width:5px;background:var(--hair)"></i>
          <i style="width:5px;background:var(--hair)"></i>
        </div>
      </div>
      <div>
        <div style="display:flex;justify-content:space-between;align-items:center"><b style="font-size:19px">Halle → Leipzig</b><b style="font:700 21px var(--font-num)">42 km</b></div>
        <div style="color:var(--sub);font-size:15px;margin:5px 0">9. Dez. · 17:40–18:32</div>
        <b>Privat</b>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:77px 1fr;padding:18px 0">
      <div>
        <b style="font:700 29px var(--font-num)">5 Tage</b>
        <div style="display:flex;gap:3px;height:16px;margin-top:7px">
          <i style="width:5px;background:var(--ink)"></i><i style="width:5px;background:var(--ink)"></i>
          <i style="width:5px;background:var(--hair)"></i><i style="width:5px;background:var(--hair)"></i>
          <i style="width:5px;background:var(--hair)"></i><i style="width:5px;background:var(--hair)"></i>
          <i style="width:5px;background:var(--hair)"></i>
        </div>
      </div>
      <div>
        <div style="display:flex;justify-content:space-between;align-items:center"><b style="font-size:19px">Leipzig → Taucha</b><b style="font:700 21px var(--font-num)">12 km</b></div>
        <div style="color:var(--sub);font-size:15px;margin:5px 0">12. Dez. · 07:35–07:58</div>
        <b>Arbeitsweg</b>
      </div>
    </div>
  </div>
  <div style="position:absolute;bottom:110px;left:20px;right:20px;padding:14px 0;border-top:var(--rule);display:flex;justify-content:space-between;font-weight:600">
    <span>← Privat</span><span style="color:var(--sub);font-size:14px">Wischen</span><span style="color:var(--ac2)">Geschäftlich →</span>
  </div>
  <div style="position:absolute;inset:auto 0 0;height:88px;border-top:var(--rule);display:grid;grid-template-columns:1.25fr 1fr 54px 1fr 1fr;align-content:start;background:var(--card);font-size:15px;text-align:center;line-height:56px">
    <b style="background:var(--tint);color:var(--ac2)">Eingang 3</b><span>Fahrten</span><b style="background:var(--ac);color:var(--onac);font-size:30px">＋</b><span>Bericht</span><span>Mehr</span>
  </div>
</div>
```

### 2-a Fahrtschein: Statt einer allgemeinen Zweckauswahl mit nachgelagerten Zusatzangaben erscheinen ein gesetzter Streckenkopf, eine dreiteilige Fahrtartwahl und ein zusammenhängender Pflichtangabenblock.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 20px 0">
    <div style="display:flex;justify-content:space-between;color:var(--ac2);font-size:17px;font-weight:600">
      <span>← Eingang</span><span>1 von 3</span>
    </div>
    <div style="margin-top:17px;border-top:var(--rule);padding-top:12px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <div style="font:700 36px/1.05 var(--font-head)">Leipzig<br>→ Halle (Saale)</div>
        <b style="background:var(--ac);color:var(--onac);padding:8px 13px;font:700 30px var(--font-num);transform:skew(-9deg)">42 km</b>
      </div>
      <div style="margin-top:10px;font-size:15px;color:var(--sub)">7. Dezember · 08:10–09:02 · L WB 240</div>
      <div style="display:flex;justify-content:space-between;margin:12px 0 19px;font-size:16px">
        <span>48.210 → 48.252 km</span><b style="color:var(--ac2)">Bearbeiten</b>
      </div>
    </div>
    <div style="font-size:15px;font-weight:600;margin-bottom:8px">Fahrtart</div>
    <div style="display:grid;grid-template-columns:1.35fr .8fr 1.2fr;text-align:center;font-size:15px;font-weight:600;line-height:48px;background:var(--card);border:var(--rule);border-color:var(--hair)">
      <b style="background:var(--ink);color:var(--card)">Geschäftlich</b><span>Privat</span><span>Arbeitsweg</span>
    </div>
    <div style="display:flex;justify-content:space-between;margin:23px 0 8px;align-items:baseline">
      <b style="font:700 27px var(--font-head)">Pflichtangaben</b>
      <span style="font-size:14px;color:var(--ok);font-weight:600">Vollständig</span>
    </div>
    <div style="background:var(--card);padding:0 15px;border-top:var(--rule)">
      <div style="padding:12px 0;border-bottom:var(--rule);border-color:var(--hair)">
        <div style="font-size:14px;color:var(--sub);margin-bottom:4px">Reiseziel</div>
        <b style="font-size:18px">Markt 1, 06108 Halle (Saale)</b>
      </div>
      <div style="padding:12px 0;border-bottom:var(--rule);border-color:var(--hair)">
        <div style="font-size:14px;color:var(--sub);margin-bottom:4px">Zweck der Fahrt</div>
        <b style="font-size:18px">Standabnahme</b>
      </div>
      <div style="padding:12px 0">
        <div style="font-size:14px;color:var(--sub);margin-bottom:4px">Geschäftspartner</div>
        <b style="font-size:18px">Kern Messebau GmbH</b>
      </div>
    </div>
    <div style="margin-top:13px;font-size:14px;line-height:1.4;color:var(--sub)">Angaben aus dem gespeicherten Ort übernommen. Bitte vor dem Bestätigen prüfen.</div>
  </div>
  <div style="position:absolute;bottom:110px;left:20px;right:20px">
    <div style="background:var(--ac);color:var(--onac);padding:17px 16px;border-radius:var(--radius);font-weight:700;font-size:19px;display:flex;justify-content:space-between">
      <span>Geschäftlich bestätigen</span><span>→</span>
    </div>
  </div>
  <div style="position:absolute;inset:auto 0 0;height:88px;border-top:var(--rule);display:grid;grid-template-columns:1.25fr 1fr 54px 1fr 1fr;align-content:start;background:var(--card);font-size:15px;text-align:center;line-height:56px">
    <b style="background:var(--tint);color:var(--ac2)">Eingang 3</b><span>Fahrten</span><b style="background:var(--ac);color:var(--onac);font-size:30px">＋</b><span>Bericht</span><span>Mehr</span>
  </div>
</div>
```

### 2-b Prüfbogen: Statt eines gleichförmigen Fahrtformulars führen ein hervorgehobener fehlender Eintrag, eine senkrechte Fahrtartauswahl und ein auf die nächste Aufgabe zugeschnittener Hauptknopf durch die Prüfung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--card);padding:52px 20px 20px">
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:16px">
      <span>← Eingang</span><span style="color:var(--ac)">Heute fällig</span>
    </div>
    <div style="font:700 37px var(--font-head);margin-top:15px">Fahrt einordnen</div>
    <div style="margin-top:8px;font-size:18px;font-weight:600">Leipzig → Halle (Saale) · 42 km</div>
    <div style="font-size:15px;margin-top:6px">7. Dez. · 08:10–09:02 Uhr · L WB 240</div>
  </div>
  <div style="padding:18px 20px 0">
    <div style="display:grid;grid-template-columns:99px 1fr;align-items:start">
      <div style="font-size:15px;color:var(--sub);padding-top:14px;font-weight:600">FAHRTART</div>
      <div>
        <div style="background:var(--tint);color:var(--ac2);padding:14px 12px;font-weight:700;display:flex;justify-content:space-between;border-left:var(--rule);border-color:var(--ac2)">
          <span>Geschäftlich</span><span>✓</span>
        </div>
        <div style="padding:13px 12px;border-bottom:var(--rule);border-color:var(--hair)">Privat</div>
        <div style="padding:13px 12px">Arbeitsweg</div>
      </div>
    </div>
    <div style="margin:9px 0 0;border-top:var(--rule);padding-top:13px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font:700 27px var(--font-head)">Noch eine Angabe</b>
        <span style="font-size:15px;color:var(--sub)">2 von 3</span>
      </div>
      <div style="margin-top:12px;background:var(--card);border:var(--rule);border-color:var(--warn);padding:12px">
        <div style="font-weight:600;color:var(--warn);font-size:15px">Geschäftspartner · erforderlich</div>
        <div style="font-size:18px;color:var(--sub);padding-top:9px">Name oder Unternehmen</div>
      </div>
      <div style="margin:12px 0 7px;font-size:15px;color:var(--ac2);font-weight:600">Vorschlag: Kern Messebau GmbH</div>
      <div style="display:grid;grid-template-columns:85px 1fr;gap:10px;padding:13px 0;border-bottom:var(--rule);border-color:var(--hair)">
        <span style="color:var(--sub);font-size:15px">Reiseziel</span>
        <b>Markt 1, Halle (Saale)</b>
      </div>
      <div style="display:grid;grid-template-columns:85px 1fr;gap:10px;padding:13px 0">
        <span style="color:var(--sub);font-size:15px">Zweck</span>
        <b>Standabnahme</b>
      </div>
    </div>
  </div>
  <div style="position:absolute;bottom:109px;left:20px;right:20px">
    <div style="background:var(--ac);color:var(--onac);padding:17px 14px;font-weight:700;font-size:18px;border-radius:var(--radius);display:flex;justify-content:space-between">
      <span>Geschäftspartner ergänzen</span><span>→</span>
    </div>
  </div>
  <div style="position:absolute;inset:auto 0 0;height:88px;border-top:var(--rule);display:grid;grid-template-columns:1.25fr 1fr 54px 1fr 1fr;align-content:start;background:var(--card);font-size:15px;text-align:center;line-height:56px">
    <b style="background:var(--tint);color:var(--ac2)">Eingang 3</b><span>Fahrten</span><b style="background:var(--ac);color:var(--onac);font-size:30px">＋</b><span>Bericht</span><span>Mehr</span>
  </div>
</div>
```

### 3-a Schaltpult: Gegenüber dem beschriebenen Einstieg über Plus wird die manuelle Fahrt zur großen Schreibfläche, der Kilometerstand zum eigenen Instrument und die Aufzeichnung zur getrennten unteren Bedienzone.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <span style="font-size:15px;font-weight:600;color:var(--sub)">L WB 240 · ŠKODA OCTAVIA</span>
      <span style="color:var(--ac2);font-weight:600">Wechseln</span>
    </div>
    <div style="font:800 48px/1 var(--font-head);margin:13px 0 23px">Eintragen</div>
    <div style="background:var(--ac);color:var(--onac);padding:20px 18px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font:700 34px var(--font-head)">Fahrt von Hand</b>
        <b style="font-size:29px">→</b>
      </div>
      <div style="font-size:17px;margin-top:5px">Start, Ziel und Uhrzeit nachtragen.</div>
      <div style="border-top:var(--rule);border-color:var(--onac);margin-top:18px;padding-top:13px;font-size:15px">
        Zuletzt: Leipzig → Taucha · 12 km
      </div>
    </div>
    <div style="padding:22px 0 18px;border-bottom:var(--rule)">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font:700 31px var(--font-head)">Kilometerstand</b>
        <span style="color:var(--ac2);font-weight:600">Eintragen →</span>
      </div>
      <div style="display:flex;align-items:end;gap:12px;margin:11px 0">
        <div style="font:700 49px/1 var(--font-num);letter-spacing:3px;background:var(--ink);color:var(--card);padding:6px 12px">48.306</div>
        <b style="font:600 27px var(--font-num)">km</b>
      </div>
      <div style="font-size:15px;color:var(--sub);margin-bottom:16px">Zuletzt abgelesen am 12. Dezember</div>
      <div style="display:flex;gap:10px">
        <div style="background:var(--tint);color:var(--ac2);padding:13px 15px;flex:1;font-weight:600">Zahl eingeben</div>
        <div style="padding:13px 15px;border:var(--rule);border-color:var(--line);font-weight:600">Tacho-Foto</div>
      </div>
    </div>
    <div style="margin-top:19px">
      <div style="font-size:15px;color:var(--sub);font-weight:600">AUFZEICHNUNG</div>
      <div style="display:flex;justify-content:space-between;align-items:center;margin-top:7px">
        <div>
          <b style="font-size:19px">Fahrt starten</b>
          <div style="font-size:15px;margin-top:5px;color:var(--sub)">Keine Fahrt läuft.</div>
        </div>
        <div style="background:var(--ink);color:var(--card);padding:16px 24px;font-size:18px;font-weight:600;border-radius:var(--radius)">Start</div>
      </div>
    </div>
  </div>
  <div style="position:absolute;left:20px;right:20px;bottom:110px;color:var(--sub);font-size:14px;line-height:1.4">Nach dem Start kannst du die Fahrt hier wieder beenden.</div>
  <div style="position:absolute;inset:auto 0 0;height:88px;border-top:var(--rule);display:grid;grid-template-columns:1.25fr 1fr 54px 1fr 1fr;align-content:start;background:var(--card);font-size:15px;text-align:center;line-height:56px">
    <span>Eingang 3</span><span>Fahrten</span><b style="background:var(--ink);color:var(--card);font-size:30px">×</b><span>Bericht</span><span>Mehr</span>
  </div>
</div>
```

### 3-b Fahrtbetrieb: Eine laufende Aufzeichnung bestimmt die obere Bildschirmhälfte, während Nachtrag und Tachostand als getrennte Werkzeuge darunter statt in einem allgemeinen Plus-Dialog stehen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--card);padding:53px 20px 24px">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font-size:15px;color:var(--ac)">FAHRT LÄUFT</b>
      <span style="font-size:15px">L WB 240</span>
    </div>
    <div style="font:700 74px/1 var(--font-num);margin-top:17px;letter-spacing:1px">00:23:18</div>
    <div style="display:flex;justify-content:space-between;align-items:end;margin-top:14px">
      <div>
        <div style="font-size:15px;margin-bottom:5px">Gestartet um 09:12 Uhr</div>
        <b style="font-size:20px">Leipzig, Hauptbahnhof</b>
      </div>
      <b style="font:700 32px var(--font-num);color:var(--ac)">16 km</b>
    </div>
    <div style="border-top:var(--rule);border-color:var(--line);padding-top:13px;margin-top:19px;display:flex;justify-content:space-between;font-size:15px">
      <span>Startstand</span><b>48.306 km</b>
    </div>
    <div style="background:var(--ac);color:var(--onac);margin-top:19px;padding:18px 16px;display:flex;justify-content:space-between;align-items:center;border-radius:var(--radius)">
      <b style="font-size:20px">Fahrt beenden</b><span style="font-size:17px">→</span>
    </div>
  </div>
  <div style="padding:23px 20px 0">
    <div style="font:700 33px var(--font-head)">Weitere Einträge</div>
    <div style="display:grid;grid-template-columns:50px 1fr;gap:8px;padding:21px 0;border-bottom:var(--rule);border-color:var(--hair)">
      <b style="font:700 32px var(--font-num);color:var(--ac2)">01</b>
      <div>
        <div style="display:flex;justify-content:space-between;align-items:center"><b style="font-size:19px">Fahrt von Hand</b><span>→</span></div>
        <div style="font-size:15px;color:var(--sub);margin-top:6px;line-height:1.4">Eine frühere, nicht aufgezeichnete Fahrt nachtragen.</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:50px 1fr;gap:8px;padding:21px 0">
      <b style="font:700 32px var(--font-num);color:var(--ac2)">02</b>
      <div>
        <div style="display:flex;justify-content:space-between;align-items:center"><b style="font-size:19px">Kilometerstand</b><span>→</span></div>
        <div style="font-size:15px;color:var(--sub);margin-top:6px">Tacho fotografieren oder Zahl tippen.</div>
      </div>
    </div>
    <div style="background:var(--tint);padding:15px;font-size:15px;line-height:1.4;margin-top:6px">
      Die laufende Fahrt bleibt beim Wechsel zu anderen Seiten aktiv.
    </div>
  </div>
  <div style="position:absolute;inset:auto 0 0;height:88px;border-top:var(--rule);display:grid;grid-template-columns:1.25fr 1fr 54px 1fr 1fr;align-content:start;background:var(--card);font-size:15px;text-align:center;line-height:56px">
    <span>Eingang 3</span><span>Fahrten</span><b style="background:var(--ink);color:var(--card);font-size:30px">×</b><span>Bericht</span><span>Mehr</span>
  </div>
</div>
```

**Anmerkung zu 3-a und 3-b:** Das Tacho-Foto ist entsprechend dem Soll eine spätere Ausbaustufe. In Testversion 1 würde ich die Fotoaktion vollständig ausblenden, nicht als gesperrte oder funktionslose Schaltfläche zeigen. Variante b zeigt absichtlich den Betriebszustand nach dem Start; im Ruhezustand steht an derselben Stelle „Fahrt starten“.

### 4-a Tachofuge: Statt einer gewöhnlichen Fahrtenliste mit separatem Änderungsanhang bilden durchlaufende Kilometerstände, eingeschobene Lücken und direkt gesetzte Korrekturzeilen das Fahrtenbuch.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:800 44px var(--font-head)">Fahrten</b>
      <span style="font-weight:600;color:var(--ac2)">L WB 240 ▾</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin:12px 0;padding:12px 0;border-top:var(--rule);border-bottom:var(--rule)">
      <b style="font-size:22px">←</b><b style="font-size:20px">November 2026</b><b style="font-size:22px">→</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <span style="font-size:15px;color:var(--sub)">Letzte 4 Fahrten des Monats</span>
      <b style="color:var(--warn);font-size:15px">1 Lücke</b>
    </div>
    <div style="margin-top:17px;display:grid;grid-template-columns:87px 1fr">
      <div style="font:700 23px var(--font-num);padding-top:1px">48.108</div>
      <div style="padding:0 0 15px 14px;border-left:var(--rule);border-color:var(--line)">
        <div style="font-size:14px;color:var(--sub)">25.11. · 07:35 · Arbeitsweg</div>
        <div style="display:flex;justify-content:space-between;margin-top:5px"><b>Leipzig → Taucha</b><b>12 km</b></div>
      </div>
      <div style="font:700 23px var(--font-num)">48.120</div>
      <div style="padding:0 0 15px 14px;border-left:var(--rule);border-color:var(--line)">
        <div style="font-size:14px;color:var(--sub)">26.11. · 17:20 · Arbeitsweg</div>
        <div style="display:flex;justify-content:space-between;margin-top:5px"><b>Taucha → Leipzig</b><b>12 km</b></div>
      </div>
      <div style="font:700 23px var(--font-num);color:var(--warn)">48.132</div>
      <div style="background:var(--card);border-left:var(--rule);border-color:var(--warn);padding:10px 10px 12px 14px;color:var(--warn)">
        <div style="display:flex;justify-content:space-between;align-items:baseline"><b style="font-size:18px">6 km fehlen</b><b>→</b></div>
        <div style="font-size:14px;margin-top:5px">Fahrt oder Tachostand prüfen</div>
      </div>
      <div style="font:700 23px var(--font-num);color:var(--warn);padding-top:10px">48.138</div>
      <div style="padding:13px 0 15px 14px;border-left:var(--rule);border-color:var(--line)">
        <div style="font-size:14px;color:var(--sub)">27.11. · 08:15 · Geschäftlich</div>
        <div style="display:flex;justify-content:space-between;margin-top:5px"><b>Leipzig → Grimma</b><b>36 km</b></div>
        <div style="font-size:15px;margin-top:4px">Abnahme · Holzbau Seidel</div>
        <div style="background:var(--tint);margin-top:10px;padding:9px 10px;color:var(--ac2);font-size:14px;line-height:1.4">
          <b>Geändert · +3 Tage</b><br>Zweck: Aufmaß → Abnahme
        </div>
      </div>
      <div style="font:700 23px var(--font-num)">48.174</div>
      <div style="padding:0 0 15px 14px;border-left:var(--rule);border-color:var(--line)">
        <div style="font-size:14px;color:var(--sub)">27.11. · 15:40 · Geschäftlich</div>
        <div style="display:flex;justify-content:space-between;margin-top:5px"><b>Grimma → Leipzig</b><b>36 km</b></div>
      </div>
      <div style="font:700 23px var(--font-num)">48.210</div>
      <div style="border-top:var(--rule);padding:8px 0 0 14px;font-size:15px;color:var(--sub)">Monatsende · km</div>
    </div>
  </div>
  <div style="position:absolute;bottom:110px;left:20px;right:20px;background:var(--ac);color:var(--onac);padding:16px;display:flex;justify-content:space-between;font-weight:700;font-size:18px;border-radius:var(--radius)">
    <span>Lücke prüfen</span><span>6 km →</span>
  </div>
  <div style="position:absolute;inset:auto 0 0;height:88px;border-top:var(--rule);display:grid;grid-template-columns:1.25fr 1fr 54px 1fr 1fr;align-content:start;background:var(--card);font-size:15px;text-align:center;line-height:56px">
    <span>Eingang 3</span><b style="background:var(--tint);color:var(--ac2)">Fahrten</b><b style="background:var(--ac);color:var(--onac);font-size:30px">＋</b><span>Bericht</span><span>Mehr</span>
  </div>
</div>
```

### 4-b Monatskontrolle: Statt eines reinen Fahrtverlaufs stehen eine rechnerische Monatsbilanz, eine eigene Abweichungszeile und das aufklappbare Änderungsprotokoll innerhalb des Buchs im Vordergrund.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--card);padding:52px 20px 19px">
    <div style="display:flex;justify-content:space-between;font-size:15px">
      <b>FAHRTENBUCH</b><span>L WB 240 ▾</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:9px">
      <b style="font:700 36px var(--font-head)">November 2026</b>
      <span style="font-size:22px">←　→</span>
    </div>
    <div style="display:flex;align-items:baseline;gap:12px;margin:9px 0 13px">
      <b style="font:700 51px/1 var(--font-num);color:var(--ac)">1.240 km</b>
      <span style="font-size:15px">Tachodifferenz</span>
    </div>
    <div style="display:flex;justify-content:space-between;border-top:var(--rule);border-color:var(--line);padding-top:11px;font-size:16px">
      <span>46.970 km</span><span>→</span><span>48.210 km</span>
    </div>
  </div>
  <div style="padding:17px 20px 0">
    <div style="display:flex;justify-content:space-between;font-size:16px">
      <span>Erfasste Fahrten</span><b>1.234 km</b>
    </div>
    <div style="display:flex;justify-content:space-between;font-size:17px;color:var(--warn);font-weight:600;padding:12px 0;border-bottom:var(--rule)">
      <span>Abweichung prüfen</span><span>6 km →</span>
    </div>
    <div style="display:flex;gap:22px;margin:17px 0 12px;align-items:baseline">
      <b style="font:700 26px var(--font-head)">Einträge</b>
      <span style="color:var(--ac2);font-weight:600">Änderungen (1)</span>
    </div>
    <div style="background:var(--card);padding:0 13px">
      <div style="padding:12px 0;border-bottom:var(--rule);border-color:var(--hair)">
        <div style="display:flex;justify-content:space-between;font-size:14px;color:var(--sub)"><span>27. Nov. · 15:40 Uhr</span><span>36 km</span></div>
        <div style="margin:5px 0;font-size:17px;font-weight:600">Grimma → Leipzig</div>
        <div style="font-size:15px">48.174 → 48.210 · Geschäftlich</div>
      </div>
      <div style="padding:12px 0">
        <div style="display:flex;justify-content:space-between;font-size:14px;color:var(--sub)"><span>27. Nov. · 08:15 Uhr</span><span>36 km</span></div>
        <div style="margin:5px 0;font-size:17px;font-weight:600">Leipzig → Grimma</div>
        <div style="font-size:15px">48.138 → 48.174 · Geschäftlich</div>
      </div>
      <div style="background:var(--tint);margin:0 -13px;padding:11px 13px;font-size:15px;line-height:1.35">
        <div style="display:flex;justify-content:space-between;color:var(--ac2);font-weight:600"><span>Änderung am 30.11.</span><span>+3 Tage</span></div>
        <div style="margin-top:5px">Zweck: Aufmaß → Abnahme</div>
      </div>
    </div>
    <div style="padding:15px 0;border-bottom:var(--rule);border-color:var(--hair);display:flex;justify-content:space-between;align-items:center;color:var(--warn)">
      <div><b>Lücke vor der Fahrt</b><div style="font-size:15px;margin-top:4px">48.132 → 48.138 km</div></div>
      <b style="font-size:17px">Prüfen →</b>
    </div>
  </div>
  <div style="position:absolute;inset:auto 0 0;height:88px;border-top:var(--rule);display:grid;grid-template-columns:1.25fr 1fr 54px 1fr 1fr;align-content:start;background:var(--card);font-size:15px;text-align:center;line-height:56px">
    <span>Eingang 3</span><b style="background:var(--tint);color:var(--ac2)">Fahrten</b><b style="background:var(--ac);color:var(--onac);font-size:30px">＋</b><span>Bericht</span><span>Mehr</span>
  </div>
</div>
```

**Fachlicher Vorbehalt:** Die Lücke darf nicht automatisch einer bestimmten Fahrt zugeschlagen werden. Eine rechnerische Differenz kann auch durch einen falsch eingegebenen Kilometerstand entstehen. „Lücke prüfen“ ist daher ehrlicher als „Fehlende Fahrt hinzufügen“.

### 5-a Druckbogen: Statt Berichtserstellung über Plus, Konfigurationsfolge und nachträglichen Download erscheinen Zeitraum, unmittelbare Dokumentvorschau und beide Teilaktionen auf einer Seite.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:800 44px var(--font-head)">Bericht</b>
      <span style="color:var(--ac2);font-weight:600">L WB 240 ▾</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin:10px 0 14px;border-top:var(--rule);padding-top:13px">
      <span style="font-size:17px">Zeitraum</span><b style="font-size:18px">November 2026 ▾</b>
    </div>
    <div style="background:var(--card);border-top:var(--rule);padding:15px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font:700 25px var(--font-head)">FAHRTENBUCH</b>
        <span style="font-size:14px;color:var(--sub)">Vorschau ↗</span>
      </div>
      <div style="font-size:14px;margin:5px 0 12px">01.11.–30.11.2026 · L WB 240</div>
      <div style="display:grid;grid-template-columns:1fr auto;gap:8px;font-size:15px;border-top:var(--rule);border-bottom:var(--rule);border-color:var(--hair);padding:10px 0">
        <span>Kilometerstand Anfang</span><b>46.970 km</b>
        <span>Kilometerstand Ende</span><b>48.210 km</b>
        <b>Gesamtstrecke</b><b>1.240 km</b>
      </div>
      <div style="display:flex;justify-content:space-between;margin-top:11px;font-size:14px;color:var(--ok)">
        <b>Keine offene Lücke</b><span>1 Änderung im Anhang</span>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:1.5fr 1fr;gap:10px;margin-top:13px">
      <div style="background:var(--ac);color:var(--onac);padding:16px;text-align:center;border-radius:var(--radius);font-size:18px;font-weight:700">PDF teilen</div>
      <div style="border:var(--rule);padding:14px 8px;text-align:center;border-radius:var(--radius);font-size:17px;font-weight:600">CSV teilen</div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin:23px 0 9px">
      <b style="font:700 29px var(--font-head)">Jahreskilometer</b>
      <b style="color:var(--ac2)">2025 ▾</b>
    </div>
    <div style="display:flex;height:18px">
      <div style="width:62.5%;background:var(--ink)"></div><div style="width:25%;background:var(--ac2)"></div><div style="width:12.5%;background:var(--ac)"></div>
    </div>
    <div style="display:grid;grid-template-columns:1fr auto;gap:6px;font-size:15px;margin-top:11px">
      <span>Geschäftlich · 62,5 %</span><b>7.500 km</b>
      <span style="color:var(--ac2)">Privat · 25 %</span><b>3.000 km</b>
      <span>Arbeitsweg · 12,5 %</span><b>1.500 km</b>
    </div>
    <div style="border-top:var(--rule);margin-top:15px;padding-top:13px;display:flex;justify-content:space-between;align-items:center">
      <div><b style="font-size:17px">Fahrtenbuch oder 1 %?</b><div style="font-size:14px;margin-top:4px;color:var(--sub)">Vergleich für Deutschland</div></div>
      <b style="font-size:23px;color:var(--ac2)">→</b>
    </div>
  </div>
  <div style="position:absolute;inset:auto 0 0;height:88px;border-top:var(--rule);display:grid;grid-template-columns:1.25fr 1fr 54px 1fr 1fr;align-content:start;background:var(--card);font-size:15px;text-align:center;line-height:56px">
    <span>Eingang 3</span><span>Fahrten</span><b style="background:var(--ac);color:var(--onac);font-size:30px">＋</b><b style="background:var(--tint);color:var(--ac2)">Bericht</b><span>Mehr</span>
  </div>
</div>
```

### 5-b Jahresrechnung: Statt eines dokumentzentrierten Berichtsdialogs führt eine Kilometerbilanz mit horizontalen Vergleichsbalken zu einer getrennten Exportzeile und einer offen dargestellten Modellrechnung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:800 42px var(--font-head)">Bericht</b>
      <span style="color:var(--ac2);font-weight:600">L WB 240 ▾</span>
    </div>
    <div style="margin-top:10px;background:var(--ink);color:var(--card);padding:15px 16px 18px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <span style="font-weight:600">Jahr 2025 ▾</span><b style="font:700 37px var(--font-num)">12.000 km</b>
      </div>
      <div style="display:flex;justify-content:space-between;font-size:15px;margin:14px 0 5px"><span>Geschäftlich</span><b>7.500 km</b></div>
      <div style="width:100%;height:12px;background:var(--ac)"></div>
      <div style="display:flex;justify-content:space-between;font-size:15px;margin:12px 0 5px"><span>Privat</span><b>3.000 km</b></div>
      <div style="width:40%;height:12px;background:var(--tint)"></div>
      <div style="display:flex;justify-content:space-between;font-size:15px;margin:12px 0 5px"><span>Arbeitsweg</span><b>1.500 km</b></div>
      <div style="width:20%;height:12px;background:var(--card)"></div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:18px">
      <b style="font:700 28px var(--font-head)">Monat ausgeben</b>
      <b style="font-size:16px;color:var(--ac2)">Nov. 2026 ▾</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:11px;padding:13px 0;border-top:var(--rule);border-bottom:var(--rule)">
      <div><b>1.240 km</b><div style="font-size:14px;color:var(--sub);margin-top:4px">Mit Änderungsprotokoll</div></div>
      <b style="color:var(--ac2)">Vorschau →</b>
    </div>
    <div style="display:flex;gap:10px;margin:13px 0 19px">
      <div style="background:var(--ac);color:var(--onac);flex:1;padding:15px 10px;text-align:center;font-weight:700;font-size:18px;border-radius:var(--radius)">PDF teilen</div>
      <div style="background:var(--tint);color:var(--ac2);flex:1;padding:15px 10px;text-align:center;font-weight:600;font-size:18px;border-radius:var(--radius)">CSV teilen</div>
    </div>
    <div style="font:700 26px var(--font-head)">Privatnutzung im Vergleich</div>
    <div style="font-size:14px;color:var(--sub);margin:4px 0 9px">DE · Modelljahr 2025 · Beispielwerte</div>
    <div style="display:grid;grid-template-columns:1fr auto;gap:8px;font-size:16px">
      <span>Fahrtenbuch · 25 % privat</span><b>2.500 €</b>
      <span>1-%-Regel · 12 Monate</span><b>4.800 €</b>
    </div>
    <div style="font-size:14px;line-height:1.35;color:var(--sub);margin-top:10px">10.000 € Kosten, 40.000 € Listenpreis. Ohne Arbeitsweg-Zuschlag. Kein Steuerbetrag.</div>
    <div style="margin-top:9px;color:var(--ac2);font-weight:600">Annahmen bearbeiten →</div>
  </div>
  <div style="position:absolute;inset:auto 0 0;height:88px;border-top:var(--rule);display:grid;grid-template-columns:1.25fr 1fr 54px 1fr 1fr;align-content:start;background:var(--card);font-size:15px;text-align:center;line-height:56px">
    <span>Eingang 3</span><span>Fahrten</span><b style="background:var(--ac);color:var(--onac);font-size:30px">＋</b><b style="background:var(--tint);color:var(--ac2)">Bericht</b><span>Mehr</span>
  </div>
</div>
```

**Bewusste Zustandsunterschiede:** Bildschirm 4 zeigt eine noch ungeklärte Novemberlücke. Bildschirm 5 zeigt den späteren Zustand nach ihrer Aufklärung. Die Jahreszahlen sind davon unabhängige Beispieldaten für das abgeschlossene Jahr 2025.

**Rechner:** Die Beispielrechnung in 5-b ist arithmetisch nachvollziehbar, aber kein vollständiger steuerlicher Vergleich. Arbeitswege, Fahrzeugtyp, Anwendbarkeit der jeweiligen Methode und weitere steuerliche Besonderheiten müssen vor der Umsetzung fachlich geprüft werden. Einen pauschalen „Du sparst 2.300 €“-Hinweis würde ich ausdrücklich ablehnen.

### 6-a Werkverzeichnis: Statt gleichrangiger Einstellungskategorien stehen Fahrzeug und Erfassungsstatus an erster Stelle, gefolgt von zwei kompakten Sachregistern und einer eigenständigen lokalen Datenverwaltung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:800 44px var(--font-head)">Mehr</b>
      <span style="font-size:15px;color:var(--sub)">Kein Konto nötig</span>
    </div>
    <div style="background:var(--ink);color:var(--card);padding:16px;margin-top:13px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <b style="font:700 31px var(--font-num);letter-spacing:1px">L WB 240</b>
        <span style="font-size:15px;color:var(--ac);font-weight:600">Fahrzeuge →</span>
      </div>
      <div style="margin-top:5px;font-size:16px">Škoda Octavia · 48.306 km</div>
    </div>
    <div style="font:700 26px var(--font-head);margin:18px 0 7px">Erfassung</div>
    <div style="border-top:var(--rule)">
      <div style="display:flex;justify-content:space-between;padding:13px 0;border-bottom:var(--rule);border-color:var(--hair);font-size:17px">
        <span>Auto-Erfassung</span><b style="color:var(--ac2)">Aus →</b>
      </div>
      <div style="display:flex;justify-content:space-between;padding:13px 0;border-bottom:var(--rule);border-color:var(--hair);font-size:17px">
        <span>Gespeicherte Orte</span><span style="color:var(--sub)">8 Orte →</span>
      </div>
      <div style="display:flex;justify-content:space-between;padding:13px 0;border-bottom:var(--rule);border-color:var(--hair);font-size:17px">
        <span>Arbeitszeiten</span><span style="color:var(--sub)">Mo–Fr →</span>
      </div>
      <div style="display:flex;justify-content:space-between;padding:13px 0;font-size:17px">
        <span>Erinnerungen</span><span style="color:var(--sub)">18:00 Uhr →</span>
      </div>
    </div>
    <div style="font:700 26px var(--font-head);margin:12px 0 7px">App &amp; Daten</div>
    <div style="border-top:var(--rule)">
      <div style="display:flex;justify-content:space-between;padding:13px 0;border-bottom:var(--rule);border-color:var(--hair);font-size:17px">
        <span>Sprache</span><span style="color:var(--sub)">Deutsch →</span>
      </div>
      <div style="display:flex;justify-content:space-between;padding:13px 0;border-bottom:var(--rule);border-color:var(--hair);font-size:17px">
        <span>Abo verwalten</span><b style="color:var(--ac2)">Gratis →</b>
      </div>
      <div style="display:flex;justify-content:space-between;padding:13px 0;border-bottom:var(--rule);border-color:var(--hair);font-size:17px">
        <span>Datenschutz</span><span>→</span>
      </div>
      <div style="display:flex;justify-content:space-between;padding:13px 0;font-size:17px">
        <span>Lokale Sicherung</span><span>→</span>
      </div>
    </div>
    <div style="font-size:14px;color:var(--sub);line-height:1.4;margin-top:10px">Dein Fahrtenbuch wird auf diesem iPhone gespeichert.</div>
  </div>
  <div style="position:absolute;inset:auto 0 0;height:88px;border-top:var(--rule);display:grid;grid-template-columns:1.25fr 1fr 54px 1fr 1fr;align-content:start;background:var(--card);font-size:15px;text-align:center;line-height:56px">
    <span>Eingang 3</span><span>Fahrten</span><b style="background:var(--ac);color:var(--onac);font-size:30px">＋</b><span>Bericht</span><b style="background:var(--tint);color:var(--ac2)">Mehr</b>
  </div>
</div>
```

### 6-b Betriebszustand: Anstelle einer langen Konfigurationsliste stehen der Zustand der lokalen Daten, direkt veränderbare Erfassungsregeln und ein nach Aufgaben gegliedertes zweispaltiges Verzeichnis im Vordergrund.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="font:800 44px var(--font-head)">Mehr</div>
    <div style="background:var(--tint);padding:17px 16px;margin-top:12px;border-left:var(--rule);border-color:var(--ac2)">
      <b style="font:700 27px var(--font-head)">Nur auf diesem iPhone</b>
      <div style="font-size:15px;line-height:1.4;margin-top:5px">Kein Wegbuch-Konto. Keine automatische Übertragung an uns.</div>
      <div style="margin-top:13px;display:flex;justify-content:space-between;align-items:center">
        <span style="font-size:14px;color:var(--sub)">Noch keine Sicherung</span>
        <b style="color:var(--ac2);font-size:15px">Jetzt sichern →</b>
      </div>
    </div>
    <div style="margin-top:20px;font:700 27px var(--font-head)">Im Alltag</div>
    <div style="margin-top:7px;border-top:var(--rule)">
      <div style="display:flex;justify-content:space-between;align-items:center;padding:12px 0;border-bottom:var(--rule);border-color:var(--hair)">
        <div><b style="font-size:17px">Auto-Erfassung</b><div style="font-size:14px;color:var(--sub);margin-top:3px">Fahrten selbst starten</div></div>
        <div style="display:flex;font-size:15px;font-weight:600"><span style="background:var(--ink);color:var(--card);padding:10px 13px">Aus</span><span style="background:var(--card);padding:10px 13px">An</span></div>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;padding:14px 0;border-bottom:var(--rule);border-color:var(--hair)">
        <span>Erinnerung bei offenen Fahrten</span><b style="color:var(--ac2)">18:00</b>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;padding:14px 0">
        <span>Arbeitszeiten</span><b style="color:var(--ac2)">08–17 Uhr →</b>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:110px 1fr;border-top:var(--rule);margin-top:9px;padding:15px 0">
      <b style="font:700 23px var(--font-head)">Verwalten</b>
      <div style="font-size:17px">
        <div style="display:flex;justify-content:space-between;padding:3px 0 13px"><span>Fahrzeuge</span><b>1 →</b></div>
        <div style="display:flex;justify-content:space-between;padding:10px 0;border-top:var(--rule);border-color:var(--hair)"><span>Orte</span><b>8 →</b></div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:110px 1fr;border-top:var(--rule);padding:14px 0">
      <b style="font:700 23px var(--font-head)">Wegbuch</b>
      <div style="font-size:16px">
        <div style="display:flex;justify-content:space-between;padding:4px 0 12px"><span>Sprache</span><span>Deutsch →</span></div>
        <div style="display:flex;justify-content:space-between;padding:10px 0;border-top:var(--rule);border-color:var(--hair)"><span>Abo</span><b style="color:var(--ac2)">Gratis →</b></div>
        <div style="padding:10px 0;border-top:var(--rule);border-color:var(--hair)">Datenschutz →</div>
      </div>
    </div>
  </div>
  <div style="position:absolute;inset:auto 0 0;height:88px;border-top:var(--rule);display:grid;grid-template-columns:1.25fr 1fr 54px 1fr 1fr;align-content:start;background:var(--card);font-size:15px;text-align:center;line-height:56px">
    <span>Eingang 3</span><span>Fahrten</span><b style="background:var(--ac);color:var(--onac);font-size:30px">＋</b><span>Bericht</span><b style="background:var(--tint);color:var(--ac2)">Mehr</b>
  </div>
</div>
```

**Produktkritik:** „Alles bleibt auf dem iPhone“ darf nicht darüber hinwegtäuschen, dass ohne unabhängige Sicherung bei Geräteverlust auch das Fahrtenbuch verloren gehen kann. Eine Sicherung auf demselben Gerät löst dieses Problem nicht. Eine freiwillige, möglichst verschlüsselte Sicherungsdatei an einem vom Nutzer gewählten Speicherort wäre die sauberere Produktlösung. Das müsste mit dem lokalen Versprechen ausdrücklich abgeglichen werden.

### 7-a Erster Tachostand: Statt Konto und vorgelagerter Berechtigungsfolge bilden ein Fahrzeugformular, ein typografisches Zählwerk und eine einzelne Abschlussaktion den Einstieg.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:58px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:700 24px var(--font-head);letter-spacing:1px">WEGBUCH</b>
      <span style="font-size:15px;color:var(--ac2);font-weight:600">Deutsch ▾</span>
    </div>
    <div style="border-top:var(--rule);margin-top:19px;padding-top:20px">
      <div style="font:800 48px/.99 var(--font-head)">Dein erstes<br>Fahrzeug</div>
      <div style="font-size:18px;line-height:1.4;color:var(--sub);margin-top:14px">Zwei Angaben reichen, um das Fahrtenbuch anzulegen.</div>
    </div>
    <div style="margin-top:28px">
      <div style="font-size:16px;font-weight:600;margin-bottom:8px">Kennzeichen</div>
      <div style="display:flex;align-items:stretch;background:var(--card);border:var(--rule);border-color:var(--line)">
        <div style="background:var(--tint);color:var(--ac2);display:flex;align-items:center;padding:0 15px;font-weight:700;font-size:17px">DE</div>
        <div style="font:700 34px var(--font-num);letter-spacing:3px;padding:10px 16px">L WB 240</div>
      </div>
    </div>
    <div style="margin-top:26px">
      <div style="display:flex;justify-content:space-between;align-items:baseline;margin-bottom:8px">
        <b style="font-size:16px">Aktueller Kilometerstand</b><span style="font-size:14px;color:var(--sub)">in km</span>
      </div>
      <div style="background:var(--ink);color:var(--card);display:flex;align-items:baseline;justify-content:space-between;padding:14px 18px">
        <b style="font:700 58px/1 var(--font-num);letter-spacing:5px">48.210</b>
        <b style="font:600 27px var(--font-num);color:var(--ac)">km</b>
      </div>
      <div style="font-size:15px;line-height:1.4;color:var(--sub);margin-top:10px">Den Gesamtstand vom Tacho ablesen, nicht den Tageskilometerzähler.</div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:23px;padding:15px 0;border-top:var(--rule);border-bottom:var(--rule);border-color:var(--hair)">
      <span style="font-size:17px">Abgelesen am</span>
      <b style="color:var(--ac2);font-size:17px">01.12.2026 ▾</b>
    </div>
  </div>
  <div style="position:absolute;left:22px;right:22px;bottom:48px">
    <div style="font-size:15px;color:var(--sub);line-height:1.4;margin-bottom:17px">Kein Konto nötig. Deine Einträge werden auf diesem iPhone gespeichert.</div>
    <div style="background:var(--ac);color:var(--onac);padding:19px 16px;font-size:19px;font-weight:700;display:flex;justify-content:space-between;border-radius:var(--radius)">
      <span>Fahrtenbuch anlegen</span><span>→</span>
    </div>
  </div>
</div>
```

### 7-b Startbeleg: Gegenüber dem beschriebenen konto- und berechtigungsreichen Einstieg stehen eine große Startkilometerzahl, ein darunter gesetzter Eröffnungsbeleg und eine erst später angebotene automatische Erfassung im Vordergrund.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--card);padding:55px 22px 25px">
    <div style="display:flex;justify-content:space-between;font-size:15px">
      <b style="letter-spacing:1px">WEGBUCH</b><span>Deutsch ▾</span>
    </div>
    <div style="font:700 37px/1.05 var(--font-head);margin-top:29px">Bei welchem Kilometer<br>geht es los?</div>
    <div style="display:flex;justify-content:space-between;align-items:end;margin-top:24px;border-bottom:var(--rule);border-color:var(--ac);padding-bottom:12px">
      <b style="font:700 73px/.95 var(--font-num);letter-spacing:3px;color:var(--ac)">48.210</b>
      <span style="font:600 34px var(--font-num)">km</span>
    </div>
    <div style="font-size:15px;margin-top:13px;line-height:1.4">Gesamtstand eingeben. Jede weitere Fahrt schließt an diesen Wert an.</div>
  </div>
  <div style="padding:23px 22px 0">
    <div style="font:700 28px var(--font-head)">Erster Eintrag</div>
    <div style="margin-top:12px;background:var(--card);border-top:var(--rule);padding:0 15px">
      <div style="padding:14px 0;border-bottom:var(--rule);border-color:var(--hair)">
        <div style="font-size:14px;color:var(--sub)">Kennzeichen</div>
        <div style="display:flex;justify-content:space-between;align-items:center;margin-top:4px">
          <b style="font:700 30px var(--font-num);letter-spacing:2px">L WB 240</b>
          <span style="color:var(--ac2);font-weight:600">Ändern</span>
        </div>
      </div>
      <div style="padding:15px 0;display:flex;justify-content:space-between;align-items:center;border-bottom:var(--rule);border-color:var(--hair)">
        <span>Ablesedatum</span><b>01.12.2026 ▾</b>
      </div>
      <div style="padding:15px 0;display:flex;justify-content:space-between;align-items:center">
        <span>Land</span><b>Deutschland</b>
      </div>
    </div>
    <div style="margin-top:21px;display:grid;grid-template-columns:34px 1fr;gap:8px">
      <b style="font:700 27px var(--font-num);color:var(--ac2)">→</b>
      <div style="font-size:16px;line-height:1.4">
        <b>Du kannst sofort loslegen.</b>
        <div style="color:var(--sub);margin-top:4px">Eine automatische Erfassung lässt sich später einschalten.</div>
      </div>
    </div>
  </div>
  <div style="position:absolute;bottom:48px;left:22px;right:22px">
    <div style="background:var(--ac);color:var(--onac);padding:19px 17px;display:flex;justify-content:space-between;font-weight:700;font-size:19px;border-radius:var(--radius)">
      <span>Ersten Eintrag speichern</span><span>→</span>
    </div>
    <div style="font-size:14px;color:var(--sub);margin-top:13px">Ohne Konto · Speicherung auf diesem iPhone</div>
  </div>
</div>
```

Bei der Ersteinrichtung fehlt die Menüleiste absichtlich: Ohne angelegtes Fahrzeug führen vier der fünf Ziele zunächst in einen unbrauchbaren Zustand. Nach dem Speichern öffnet sich der Eingang, nicht eine Abo-Seite und auch nicht automatisch ein Berechtigungsdialog.

---

## 3. Empfehlung je Bildschirm nach A–F

### Bewertungsgrundlage

**Im Auftrag fehlen die Definitionen von A–F.** Die Gewichtungen sind angegeben, die inhaltlichen Kriterien nicht. Ich kann deshalb keine Bewertung nach euren möglicherweise intern vorhandenen Definitionen behaupten.

Für eine trotzdem entscheidungsfähige Empfehlung verwende ich folgende offen ausgewiesene Ersatzdefinitionen:

| Kriterium | Gewicht | Bewertet wird |
|---|---:|---|
| A – Aufgabenerfüllung | 25 % | Geschwindigkeit, Verständlichkeit, Zahl unnötiger Schritte |
| B – Orientierung und Lesbarkeit | 20 % | Blickführung, Erkennbarkeit wichtiger Angaben, Nutzung unterwegs |
| C – Eigenständigkeit | 15 % | Unterschied zum beschriebenen Marktführer, Wiedererkennbarkeit |
| D – Gestalterische Qualität | 10 % | Typografie, Rhythmus, bewusste Komposition |
| E – Vertrauen und Fehlersicherheit | 20 % | Nachvollziehbarkeit, Vermeidung falscher Angaben und irreführender Aussagen |
| F – Umsetzbarkeit | 10 % | Entwicklungsaufwand, Skalierung, lange Übersetzungen, Erweiterbarkeit |

**Sämtliche folgenden Punkte sind subjektive Expertenschätzungen**, keine gemessenen Testergebnisse. Skala 1–10; die Gesamtnote wird mit den vorgegebenen Gewichten berechnet.

### Bewertungsmatrix

| Bildschirm | Variante | A | B | C | D | E | F | Gewichtet |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Eingang | **1-a** | 9 | 9 | 9 | 9 | 9 | 8 | **8,90** |
| | 1-b | 8 | 8 | 10 | 9 | 8 | 7 | 8,30 |
| Einordnen | **2-a** | 9 | 9 | 8 | 9 | 9 | 9 | **8,85** |
| | 2-b | 8 | 8 | 9 | 8 | 10 | 8 | 8,55 |
| Plus-Menü | **3-a** | 9 | 9 | 9 | 9 | 8 | 8 | **8,70** |
| | 3-b | 8 | 9 | 9 | 9 | 9 | 7 | 8,55 |
| Fahrten | **4-a** | 9 | 9 | 10 | 10 | 10 | 7 | **9,25** |
| | 4-b | 8 | 8 | 8 | 8 | 9 | 9 | 8,30 |
| Bericht | **5-a** | 10 | 9 | 8 | 9 | 9 | 9 | **9,10** |
| | 5-b | 7 | 8 | 9 | 9 | 7 | 6 | 7,60 |
| Mehr | **6-a** | 9 | 9 | 7 | 8 | 9 | 10 | **8,70** |
| | 6-b | 8 | 8 | 9 | 8 | 9 | 7 | 8,25 |
| Ersteinrichtung | **7-a** | 10 | 9 | 8 | 9 | 9 | 10 | **9,20** |
| | 7-b | 8 | 9 | 9 | 9 | 9 | 8 | 8,65 |

### 3.1 Eingang – Empfehlung **1-a Fristblatt**

| Kriterium | Begründung |
|---|---|
| A | Die dringendste Fahrt ist unmittelbar bearbeitbar. Die Sammelaktion bleibt erreichbar. |
| B | Der Blick fällt zuerst auf die Frist, dann auf Strecke und Zweck, erst danach auf weitere Fahrten. |
| C | Fristkamm, Kilometerschnitt und dunkle Hauptfahrt ergeben eine eigenständige Startansicht. |
| D | Die bewusst asymmetrische Hierarchie vermeidet das typische Karten-Dashboard. |
| E | Ein falscher Zweck fällt vor dem Bestätigen eher auf als in einer verdichteten Tabellenzeile. |
| F | Die hervorgehobene Fahrt braucht eine flexible Höhe; das ist beherrschbar. |

**Strenges Urteil:** 1-b ist grafisch reizvoller, aber als tägliches Werkzeug schlechter. Die Fristen pro Zeile werden bei zehn oder zwanzig offenen Fahrten zu wiederholtem visuellem Lärm.

**Vor Umsetzung ändern:**

- Die Sammelaktion muss zunächst eine kurze Prüfzusammenfassung öffnen.
- Unvollständige geschäftliche Fahrten dürfen nicht unbemerkt durch „Alle bestätigen“ rutschen.
- Bei mehr als einer heute fälligen Fahrt muss deren Gesamtzahl sichtbar sein.
- Der Fristkamm darf nicht die einzige Information über den Termin liefern.
- Arbeitsweg muss zusätzlich zur Wischbedienung direkt erreichbar bleiben.

Ein Wisch sollte eine vollständige, plausible Vorbelegung bestätigen. **Er darf keine fehlenden Geschäftsdaten erfinden.**

### 3.2 Einordnen – Empfehlung **2-a Fahrtschein**

| Kriterium | Begründung |
|---|---|
| A | Vorhandene Angaben lassen sich in einer Blickfolge kontrollieren und bestätigen. |
| B | Strecke, Fahrtart und geschäftliche Angaben sind eindeutig getrennt. |
| C | Der Streckenkopf verbindet den Bildschirm sichtbar mit dem Eingang. |
| D | Unterschiedliche Schriftgrößen übernehmen die Orientierung, nicht dekorative Symbole. |
| E | Sämtliche für diesen Eingabezustand notwendigen Inhalte bleiben gemeinsam sichtbar. |
| F | Ein zusammenhängender Formularblock ist leichter zu lokalisieren als eine stark verschachtelte Prüfung. |

**Von 2-b übernehmen:** die explizite Darstellung der fehlenden Angabe.

Der beste fertige Bildschirm ist deshalb 2-a mit folgendem Verhalten:

| Zustand | Hauptknopf |
|---|---|
| Geschäftlich, vollständig | Geschäftlich bestätigen |
| Geschäftlich, Geschäftspartner fehlt | Geschäftspartner ergänzen |
| Privat | Privat bestätigen |
| Arbeitsweg | Arbeitsweg bestätigen |
| Unplausible Kilometerfolge | Kilometerstand prüfen |

Nicht alle Pflichtfelder dürfen bei jeder Fahrtart unverändert stehen bleiben. Für private Fahrten ist insbesondere die unnötige Abfrage geschäftlicher Details eine schlechte Produktentscheidung.

Die endgültige Feldpflicht für Deutschland und Österreich muss fachlich getrennt geprüft werden.

### 3.3 Plus-Menü – Empfehlung **3-a Schaltpult**

| Kriterium | Begründung |
|---|---|
| A | Die in der ersten Testversion zentrale manuelle Eingabe ist am schnellsten auffindbar. |
| B | Start einer Fahrt und Nachtrag einer früheren Fahrt sind unmissverständlich getrennt. |
| C | Das typografische Tachoinstrument hat eine eigene visuelle Identität. |
| D | Drei unterschiedlich gewichtete Bereiche statt dreier austauschbarer Menüknöpfe. |
| E | Der zuletzt abgelesene Kilometerstand liefert Kontext vor der Eingabe. |
| F | Bereits ohne automatische Erfassung und Tacho-Foto sinnvoll nutzbar. |

**Wichtig:** 3-a und 3-b würde ich letztlich nicht als konkurrierende dauerhafte Layouts behandeln.

- Keine laufende Fahrt: **3-a**
- Laufende Fahrt: **3-b**

Die Priorität darf sich mit dem tatsächlichen Zustand ändern. Während einer Aufzeichnung ist „Fahrt beenden“ wichtiger als jeder Nachtrag.

Ein weiterer Unterschied muss technisch und sprachlich sauber bleiben:

- Gemessener Tachostand
- Manuell eingegebener Tachostand
- Aus der Fahrtdistanz errechneter Tachostand

Diese drei Werte sind nicht gleich zuverlässig. Die App darf einen errechneten Stand nicht als abgelesenen Stand präsentieren.

### 3.4 Fahrten – Empfehlung **4-a Tachofuge**

| Kriterium | Begründung |
|---|---|
| A | Eine Abweichung lässt sich direkt zwischen zwei Kilometerständen erkennen und anwählen. |
| B | Der Nutzer muss die Endzahl der vorherigen Fahrt nicht im Gedächtnis behalten. |
| C | Das stärkste eigenständige Produktmerkmal aller 14 Entwürfe. |
| D | Das Gestaltungsmittel erklärt den Sachverhalt selbst. Die Linie ist keine Dekoration. |
| E | Unstimmigkeiten und nachträgliche Änderungen erscheinen genau dort, wo sie entstanden sind. |
| F | Aufwendiger als eine Standardliste: variable Zeilenhöhen, Zeitrichtung, Änderungen und Lücken müssen zusammen funktionieren. |

**Das ist der Bildschirm, mit dem Wegbuch seine Existenzberechtigung am überzeugendsten zeigt.**

Die Prüfsummenkette allein ist für die meisten Nutzer abstrakt. Die Tachofuge übersetzt das Versprechen eines nachvollziehbaren Fahrtenbuchs in eine unmittelbar verständliche Oberfläche.

Drei Bedingungen für die Umsetzung:

1. Der identische Kilometerstand darf zwischen zwei aufeinanderfolgenden Fahrten tatsächlich nur einmal gesetzt werden.
2. Korrekturen müssen alte und neue Angaben sowie den Änderungszeitpunkt zugänglich halten.
3. Eine ungeklärte Differenz darf nicht durch Sortierung, Filter oder Monatswechsel verschwinden.

**Aus 4-b übernehmen:** die rechnerische Monatsbilanz – aber als aufrufbare Monatszusammenfassung, nicht als ständig dominierendes Kopfstück.

Die sichtbare Prüfsumme selbst gehört in eine technische Detailansicht. Eine kryptografische Zeichenfolge auf der Hauptseite würde nur Sicherheitskompetenz inszenieren.

### 3.5 Bericht – Empfehlung **5-a Druckbogen**

| Kriterium | Begründung |
|---|---|
| A | Fahrzeug und Zeitraum wählen, anschließend direkt teilen. Das entspricht dem angestrebten Kernablauf. |
| B | Das Dokument dominiert; die Jahresauswertung bleibt erkennbar sekundär. |
| C | Direkte Ausgabe ohne vorgeschaltetes Anlegen eines Berichts unterscheidet den Ablauf vom beschriebenen Leitbild. |
| D | Eine kleine gesetzte Dokumentvorschau passt zum Produkt besser als ein generisches Analyse-Dashboard. |
| E | Der Nutzer sieht Kilometerstände, Gesamtstrecke und Änderungsstatus vor der Ausgabe. |
| F | Die erste Version funktioniert vollständig ohne Steuervergleichsrechner. |

**5-b würde ich als Hauptbericht ablehnen.**

Der Nutzer kommt am Monatsende wegen eines Dokuments. Die geschäftliche Nutzung nach Kilometern und ein möglicher steuerlicher Vergleich sind Zusatznutzen. Sie dürfen dem Export nicht im Weg stehen.

Der direkte Export ist auch ein sinnvoller Ort für eine transparente Gratisgrenze. Falls die vorgesehene Grenze übernommen wird, muss eindeutig sein, ob sie sich auf erfasste oder auf ausgegebene Fahrten bezieht.

Beispiel für eine ehrliche Darstellung einer **Berichtsgrenze**:

> November enthält 23 Fahrten. Im Gratisumfang lassen sich Berichte mit bis zu 15 Fahrten je Monat ausgeben.

Nicht erst nach der Erstellung und nicht hinter einem scheinbar funktionierenden Teilen-Knopf darüber informieren.

**Zum Rechner:** Deutschland und Österreich dürfen nicht denselben Vergleich vorgesetzt bekommen. Die deutsche 1-%-Regel ist kein universelles Produktmodul für beide Märkte.

### 3.6 Mehr – Empfehlung **6-a Werkverzeichnis**

| Kriterium | Begründung |
|---|---|
| A | Einstellungen sind durch ihre Namen und aktuellen Werte unmittelbar auffindbar. |
| B | Die Aufteilung nach Erfassung sowie App und Daten ist leicht zu überfliegen. |
| C | Weniger eigenständig als 6-b, aber ausreichend mit dem übrigen Produkt verbunden. |
| D | Der Fahrzeugkopf liefert Charakter, ohne die Einstellungsseite zu übergestalten. |
| E | Die Speicherung auf dem Gerät wird sachlich erklärt. |
| F | Die Zeilen können neue Funktionen und längere Übersetzungen leichter aufnehmen. |

**Hier sollte man ausdrücklich nicht um jeden Preis originell sein.** Einstellungen sind kein Ort, an dem der Nutzer eine neue Bedienlogik lernen möchte.

Von 6-b würde ich den Sicherungshinweis übernehmen, allerdings zustandsabhängig:

| Zustand | Darstellung |
|---|---|
| Noch keine Fahrten | Kein Warnhinweis |
| Fahrten vorhanden, keine Sicherung | Dezenter Hinweis auf fehlende Sicherung |
| Sicherung vorhanden | Datum der letzten erfolgreichen Sicherung |
| Sicherung fehlgeschlagen | Sichtbarer Fehler mit erneuter Aktion |

Die Aboverwaltung bekommt eine normale, leicht auffindbare Zeile. Kein dauerhaftes Werbebanner über dem Fahrzeug und keine künstliche Warnfarbe für den Gratisstatus.

### 3.7 Ersteinrichtung – Empfehlung **7-a Erster Tachostand**

| Kriterium | Begründung |
|---|---|
| A | Zwei zentrale Eingaben, eine Abschlussaktion, keine vorgelagerte Registrierung. |
| B | Der Nutzer sieht sofort, welche Informationen er am Fahrzeug ablesen muss. |
| C | Kennzeichen und Rollenzählwerk schaffen einen sachbezogenen Einstieg. |
| D | Eine große Überschrift und ein einziges dominantes Instrument reichen aus. |
| E | Der Hinweis auf den Gesamtkilometerstand verhindert eine plausible Fehleingabe. |
| F | Keine Abhängigkeit von Standortberechtigung, automatischer Erfassung oder Fotoerkennung. |

**7-b ist die bessere Präsentationsfolie, 7-a das bessere Produkt.**

Der erste Erfolg besteht nicht darin, sämtliche Berechtigungen einzusammeln. Er besteht darin, dass ein Fahrzeug mit einem verlässlichen Anfangsstand angelegt ist.

Das Datum sollte standardmäßig auf heute stehen und nur bei Bedarf verändert werden. Die Beispielwerte in den Entwürfen sind ausgefüllte Musterzustände, keine tatsächlich vorbefüllten Produktionswerte.

### Zusammenstellung für die erste umsetzbare Version

| Bildschirm | Basis | Gezielt übernehmen |
|---|---|---|
| 1 Eingang | **1-a** | Fristenpriorisierung aus 1-b bei mehreren dringenden Fahrten |
| 2 Einordnen | **2-a** | Fehlende-Angabe-Zustand aus 2-b |
| 3 Plus-Menü | **3-a** | Wechsel zu 3-b bei laufender Aufzeichnung |
| 4 Fahrten | **4-a** | Aufrufbare Monatsbilanz aus 4-b |
| 5 Bericht | **5-a** | Rechner aus 5-b ausschließlich als gesonderte spätere Ansicht |
| 6 Mehr | **6-a** | Zustandsabhängiger Sicherungshinweis aus 6-b |
| 7 Ersteinrichtung | **7-a** | Erklärung zur späteren Auto-Erfassung aus 7-b |

Dass hier alle sieben a-Varianten gewinnen, ist kein Zufall: Die a-Entwürfe priorisieren jeweils die unmittelbare Kernaufgabe, die b-Entwürfe untersuchen alternative Informationshierarchien und besondere Betriebszustände.

### Abschließendes Urteil

Die größte Gefahr ist nicht, dass Wegbuch zu wenig dekorative Eigenständigkeit besitzt. Die größte Gefahr ist, dass es eine optisch ansprechende Fahrtenliste wird, deren eigentlicher Vertrauensvorteil unsichtbar bleibt.

Deshalb würde ich die gestalterische und technische Entwicklungsarbeit in dieser Reihenfolge absichern:

1. **Tachofuge:** der sichtbar nachvollziehbare Zusammenhang aller Kilometerstände.
2. **Fristblatt:** die klare Antwort auf die Frage, welche Fahrt jetzt Aufmerksamkeit benötigt.
3. **Fahrtschein:** eine schnelle, aber nicht leichtfertige Bestätigung.
4. **Druckbogen:** ein ohne Berichtskonfiguration erreichbarer Export.

Vor der endgültigen Freigabe sind reale iPhone-Tests mit großen Schriftgrößen, langen Übersetzungen, sehr langen Orts- und Firmennamen, vielen offenen Fahrten und hellem Tageslicht notwendig. Die statischen Entwürfe belegen diese Eigenschaften noch nicht. Ebenso wenig belegen sie eine bestimmte steuerrechtliche oder App-Store-rechtliche Zulässigkeit.

**Meine Positionierung für das Design lautet: Wegbuch ist kein Dashboard für gefahrene Kilometer. Es ist ein sorgfältig geführtes Buch, bei dem man sofort sieht, was noch nicht stimmt.**
