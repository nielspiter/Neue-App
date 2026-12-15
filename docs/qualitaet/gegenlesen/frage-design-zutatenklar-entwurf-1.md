# Gegenlesen: frage-design-zutatenklar-entwurf-1

Stand: 2026-12-15 01:13 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-zutatenklar-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-zutatenklar-soll.md · geschätzte Kosten: 0.87 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil

**Name: Druckprobe**

**Inspiration:** Die Präzision eines Korrekturabzugs aus einer Druckerei, verbunden mit der unmittelbaren Lesbarkeit eines Zutatenetiketts und den Randanmerkungen eines sorgfältigen Prüfers.

**Schriftpaar:** Source Sans 3 für Lesetext und Bedienung, Barlow Condensed für Überschriften, E-Nummern und hervorgehobene Befunde. Beide aus Google Fonts.

```css
:root {
  --bg: #F1F3F8;
  --card: #FFFFFF;
  --ink: #152038;
  --sub: #48566D;
  --line: #253653;
  --hair: #BAC5D7;
  --ac: #2346B5;
  --onac: #FFFFFF;
  --ac2: #77358F;
  --warn: #895000;
  --ok: #24547B;
  --bad: #A41E49;
  --tint: #E1E8FF;
  --radius: 3px;
  --rule: 2px;
  --font: "Source Sans 3", sans-serif;
  --font-head: "Barlow Condensed", sans-serif;
  --font-num: "Barlow Condensed", sans-serif;
}
```

### Gestaltungsprinzipien

| Element | Umsetzung |
|---|---|
| Markenzeichen 1: Leseklammer | Zwei kräftige, eckige Seitenbegrenzungen um tatsächlich gelesenen oder zu fotografierenden Text. Keine Kameraattrappe. |
| Markenzeichen 2: Randverweis | Eine hochgestellte Verweisziffer im Zutatenwort führt zu einer gleich nummerierten, violetten Erläuterung. Wiederkehrende Verbindung zwischen Originaltext und Befund. |
| Markenzeichen 3: Befundzeile | Ernährungsweise, Urteil und Begründung bilden eine typografische Einheit. Keine Bewertungsskala. |
| Hierarchie | 38–46 px für Hauptbefunde, 22–30 px für Abschnittstitel, 17–19 px für Lesetext, 14–15 px für Nebeninformationen. |
| Flächen | Durchgehendes Papier, einzelne weiße Arbeitsflächen, sichtbare Trennlinien. Keine schwebenden Karten. |
| Farbe | Blau für Handlungen, Violett für Quellen und Verweise, dunkles Ocker für Ungewissheit, dunkles Himbeerrot für Widersprüche. Keine Farbcodierung nach Religion. |
| Navigation | Fünf beschriftete Ziele. Die Kamera ist eine rechteckige, größere Handlung in der Mitte, keine schwebende Kreistaste. |
| Sprachwechsel | Keine abgeschnittenen Fachbegriffe. Zeilenumbruch vor Verkleinerung; in der produktiven App dynamische Höhen und bei Bedarf vertikale Bewegung. |

**Wissensstand und Grenzen:**

- **Sicher aus dem Auftrag:** Produktanforderungen, Verbote, Bildschirmumfang und die übermittelte Beschreibung von Yuka. Ich behandle diese Beschreibung als Vergleichsgrundlage, nicht als selbst überprüfte Marktanalyse.
- **Aus dem Gedächtnis:** Verfügbarkeit der beiden Schriftfamilien bei Google Fonts sowie die grundsätzlichen Zutatenbeispiele. Die fachlichen Einstufungen sind illustrative Entwurfsinhalte, keine freigegebene religiöse oder lebensmittelrechtliche Datenbank.
- **Entwurfsentscheidung beziehungsweise Schätzung:** Gestaltung, Größen, Bedienprioritäten und sämtliche Bewertungen unter Punkt 3. Keine Nutzertests oder gemessenen Konversionsvorteile.
- **Wichtige Einschränkung:** Für Kamera, Zutaten-Detail und Lexikon beschreibt die Vorlage den Marktführer nicht vollständig. Drei nachweisbare Unterschiede zu unbekannten Originalbildschirmen kann niemand seriös garantieren. Dort vergleiche ich mit dem jeweils nächstliegenden beschriebenen Yuka-Muster und gestalte mindestens drei Aufbaupunkte eigenständig.
- Die Kriterien **A–F sind im Auftrag nicht definiert**. Die Gewichte sind vorgegeben. Meine ausdrücklich eigenen Arbeitsdefinitionen stehen unter Punkt 3.

Die HTML-Blöcke setzen die obigen Variablen und bereits geladene Schriften voraus. Sie sind statische Ansichten, keine funktionierenden Bedienelemente. Für die Veröffentlichung würde ich die Schriften lokal mitliefern und die tatsächlichen acht Sprachen einschließlich benötigter Schriftsysteme prüfen.

## 2. Vierzehn Bildschirmvarianten

### 1-a Die Leseprobe: Statt eines sofort geöffneten Barcode-Scanners stehen ein beschriftetes Zutatenbeispiel, eine breite Fotoaktion und ein nach Arbeitsaufgaben gegliederter Start im Mittelpunkt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:48px 20px 102px;display:flex;flex-direction:column;justify-content:space-between;line-height:1.25">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <strong style="font:700 36px var(--font-head)">Zutatenklar</strong>
      <span style="font-size:15px;color:var(--sub)">Auf diesem iPhone</span>
    </div>
    <div>
      <div style="font-size:16px">Geprüft für <b>Vegan · Halal</b> <span style="color:var(--ac)">ändern</span></div>
      <div style="margin-top:17px;font:700 42px/1 var(--font-head)">Die Liste zählt.</div>
      <div style="font-size:19px;margin-top:6px">Auch Importware. Kein Barcode nötig.</div>
    </div>
    <div>
      <div style="padding:14px 13px;background:var(--card);border-inline:var(--rule) solid var(--ac);font-size:19px;line-height:1.4">
        <b>Zutaten:</b> Glukosesirup, Zucker,<br>
        Gelatine, Farbstoff: <b style="color:var(--ac2)">E 120<sup>1</sup></b> …
      </div>
      <div style="color:var(--ac2);font-size:16px;margin-top:7px"><b>1</b> &nbsp; Karmin – Farbstoff tierischen Ursprungs</div>
      <div style="font-size:14px;color:var(--sub);margin-top:3px">Beispiel einer gelesenen Zutatenliste</div>
    </div>
    <div style="background:var(--ac);color:var(--onac);padding:17px 15px;border-radius:var(--radius);display:flex;justify-content:space-between;font-size:21px;font-weight:700">
      <span>Zutatenliste fotografieren</span><span>→</span>
    </div>
    <div style="border-top:var(--rule) solid var(--line);padding-top:10px">
      <div style="display:flex;justify-content:space-between;font:700 25px var(--font-head)"><span>Herstellerfragen</span><span style="color:var(--warn)">2 offen</span></div>
      <div style="font-size:17px;margin-top:6px">E 471 im Sesam-Knusperbrot</div>
      <div style="font-size:15px;color:var(--sub)">Seit 12. Mai · Warten auf Antwort</div>
    </div>
    <div style="border-top:var(--rule) solid var(--hair);padding-top:10px">
      <div style="font-size:15px;color:var(--sub)">Zuletzt geprüft</div>
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:19px">Waldbeer-Fruchtgummi</b><span style="color:var(--ac)">Ansehen</span>
      </div>
      <div style="font-size:16px;margin-top:3px"><b style="color:var(--bad)">Vegan: passt nicht</b> · Gelatine</div>
    </div>
    <div style="background:var(--card);border:var(--rule) solid var(--line);padding:13px;display:flex;justify-content:space-between;align-items:center">
      <span style="font-size:18px">E-Nummer suchen …</span><b style="color:var(--ac)">Offline →</b>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;height:64px;padding:0 6px 24px;display:grid;grid-template-columns:1fr 1fr 1.2fr 1fr 1fr;align-items:center;text-align:center;background:var(--card);border-top:var(--rule) solid var(--hair);font-size:15px">
    <strong style="color:var(--ac)">Prüfen</strong><span>Verlauf</span><b style="background:var(--ac);color:var(--onac);padding:13px 0;border-radius:var(--radius)">Kamera</b><span>Lexikon</span><span>Profil</span>
  </nav>
</div>
```

### 1-b Der Arbeitszettel: Statt einer Kamera als Startfläche bilden ein zuletzt gelesener Originaltext, ein offener Prüfauftrag und eine bodennahe Fotoaktion den Einstieg.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:48px 20px 102px;display:flex;flex-direction:column;justify-content:space-between;line-height:1.25">
    <div>
      <div style="display:flex;justify-content:space-between;align-items:center;border-bottom:var(--rule) solid var(--line);padding-bottom:9px">
        <b style="font:700 29px var(--font-head)">Zutatenklar</b><b style="color:var(--ac);font-size:16px">Vegan · Halal →</b>
      </div>
      <div style="font-size:15px;color:var(--sub);margin-top:14px">ZULETZT GEPRÜFT · HEUTE, 11:42</div>
      <div style="font:700 38px/1.05 var(--font-head);margin-top:5px">Waldbeer-Fruchtgummi</div>
    </div>
    <div style="background:var(--card);padding:16px 13px">
      <div style="border-inline:var(--rule) solid var(--ac);padding:0 10px;font-size:19px;line-height:1.45">
        Zucker, Glukosesirup,<br>
        <b style="color:var(--ac2)">Gelatine<sup>1</sup></b>, Citronensäure,<br>
        Farbstoff: E 120 …
      </div>
      <div style="margin-top:12px;font-size:17px;color:var(--ac2)"><b>1</b> &nbsp; Tierart nicht angegeben</div>
      <div style="margin-top:12px;padding-top:9px;border-top:var(--rule) solid var(--hair);display:flex;justify-content:space-between">
        <b style="color:var(--bad)">Vegan: passt nicht</b><b style="color:var(--warn)">Halal: fraglich</b>
      </div>
      <div style="margin-top:12px;color:var(--ac);font-weight:700">Prüfung fortsetzen →</div>
    </div>
    <div style="display:grid;grid-template-columns:53px 1fr;align-items:center;border-block:var(--rule) solid var(--line);padding:13px 0">
      <strong style="font:700 48px/1 var(--font-num);color:var(--warn)">02</strong>
      <div><b style="font-size:19px">Offene Herstellerfragen</b><br><span style="font-size:16px;color:var(--sub)">Sesam-Knusperbrot · E 471 und eine weitere</span></div>
    </div>
    <div>
      <div style="font:700 24px var(--font-head)">Schnell nachschlagen</div>
      <div style="margin-top:8px;display:flex;justify-content:space-between;padding:11px;background:var(--card);border-bottom:var(--rule) solid var(--ac)">
        <span>E-Nummer, z. B. E 471</span><b style="color:var(--ac)">Suchen</b>
      </div>
    </div>
    <div>
      <div style="font-size:18px;margin-bottom:9px"><b>Auch für Importware.</b> Kein Barcode nötig.</div>
      <div style="padding:16px 14px;background:var(--ac);color:var(--onac);font-size:21px;font-weight:700;border-radius:var(--radius)">Neue Zutatenliste fotografieren →</div>
      <div style="font-size:14px;color:var(--sub);margin-top:6px">Prüfung für Vegan und Halal · ohne Konto</div>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;height:64px;padding:0 6px 24px;display:grid;grid-template-columns:1fr 1fr 1.2fr 1fr 1fr;align-items:center;text-align:center;background:var(--card);border-top:var(--rule) solid var(--hair);font-size:15px">
    <strong style="color:var(--ac)">Prüfen</strong><span>Verlauf</span><b style="background:var(--ac);color:var(--onac);padding:13px 0;border-radius:var(--radius)">Kamera</b><span>Lexikon</span><span>Profil</span>
  </nav>
</div>
```

### 2-a Der Leserahmen: Anstelle einer Barcode-Erfassung bilden ein breites Textfenster, eine beschriftete Aufnahmereihenfolge und ein rechteckiger Auslöser die Kameraführung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:0 0 90px;background:var(--ink);color:var(--onac)">
    <div style="position:absolute;inset:48px 20px 16px;display:flex;flex-direction:column;justify-content:space-between">
      <div style="display:flex;justify-content:space-between;font-size:17px"><b>Abbrechen</b><span>Licht: aus</span></div>
      <div>
        <div style="font:700 36px/1.05 var(--font-head)">Die ganze Zutatenliste</div>
        <div style="margin-top:7px;font-size:18px">Von „Zutaten“ bis zum letzten Wort.</div>
      </div>
      <div style="border-inline:var(--rule) solid var(--onac);padding:22px 9px">
        <div style="background:var(--card);color:var(--ink);padding:18px 13px;transform:rotate(-2deg);font-size:18px;line-height:1.35">
          <div style="font:700 25px var(--font-head);border-bottom:var(--rule) solid var(--ink);padding-bottom:5px;margin-bottom:8px">WALDBEER-FRUCHTGUMMI</div>
          <b>Zutaten:</b> Glukosesirup, Zucker, Gelatine, Säuerungsmittel: Citronensäure, Farbstoff: E 120, Emulgator: E 471.
          <div style="border-top:var(--rule) solid var(--ink);margin-top:9px;padding-top:5px;font-size:15px">Kühl und trocken lagern.</div>
        </div>
      </div>
      <div style="font-size:17px">Spiegelungen vermeiden. Kleine Schrift? Näher herangehen.</div>
      <div>
        <div style="display:grid;grid-template-columns:1fr 1.3fr 1fr;gap:10px;font-size:16px">
          <div style="border-top:var(--rule) solid var(--onac);padding-top:7px"><b>1 · Liste</b></div>
          <div style="border-top:var(--rule) solid var(--sub);padding-top:7px">2 · Rest</div>
          <div style="border-top:var(--rule) solid var(--sub);padding-top:7px">3 · Siegel</div>
        </div>
        <div style="font-size:15px;margin-top:9px">Rest und Siegel nur bei Bedarf.</div>
      </div>
      <div style="background:var(--onac);color:var(--ink);padding:17px 12px;text-align:center;border-radius:var(--radius);font-size:22px;font-weight:700">Liste aufnehmen</div>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;height:64px;padding:0 6px 24px;display:grid;grid-template-columns:1fr 1fr 1.2fr 1fr 1fr;align-items:center;text-align:center;background:var(--card);border-top:var(--rule) solid var(--hair);font-size:15px">
    <span>Prüfen</span><span>Verlauf</span><strong style="background:var(--ac);color:var(--onac);padding:13px 0;border-radius:var(--radius)">Kamera</strong><span>Lexikon</span><span>Profil</span>
  </nav>
</div>
```

### 2-b Der Aufnahmebogen: Die Kamera wird mit einem sichtbaren Fotoverzeichnis, einer getrennten Prüffläche und einer eigenen Abschlussaktion statt eines einzelnen Scanvorgangs aufgebaut.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:48px 0 102px;display:flex;flex-direction:column;justify-content:space-between">
    <div style="padding:0 20px;display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 32px var(--font-head)">Liste ergänzen</b><b style="color:var(--ac)">Abbrechen</b>
    </div>
    <div style="background:var(--ink);padding:14px 20px;color:var(--onac)">
      <div style="display:flex;justify-content:space-between;font-size:16px"><b>Rest der Liste</b><span>Licht: an</span></div>
      <div style="margin:20px 0;border-inline:var(--rule) solid var(--onac);padding:12px">
        <div style="background:var(--card);color:var(--ink);padding:16px;transform:rotate(2deg);font-size:20px;line-height:1.4">
          … Säuerungsmittel:<br>
          <b>Citronensäure, Farbstoff:</b><br>
          E 120, Emulgator: E 471.
          <div style="margin-top:10px;font-size:16px;border-top:var(--rule) solid var(--ink);padding-top:6px">Mindestens haltbar bis: siehe Boden</div>
        </div>
      </div>
      <div style="font-size:16px;line-height:1.3">Eine Zeile vom ersten Foto erneut erfassen. So lässt sich der Übergang prüfen.</div>
    </div>
    <div style="margin:0 20px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font:700 25px var(--font-head)">Aufnahmebogen</b><span style="color:var(--sub)">1 von max. 3 Fotos</span>
      </div>
      <div style="display:grid;grid-template-columns:35px 1fr auto;gap:8px;padding:10px 0;border-bottom:var(--rule) solid var(--hair)">
        <b style="color:var(--ok)">01</b><span>Liste aufgenommen</span><b style="color:var(--ac)">Ansehen</b>
      </div>
      <div style="display:grid;grid-template-columns:35px 1fr auto;gap:8px;padding:10px 0;border-bottom:var(--rule) solid var(--hair)">
        <b style="color:var(--ac)">02</b><b>Rest der Liste</b><span style="color:var(--ac)">Jetzt</span>
      </div>
      <div style="display:grid;grid-template-columns:35px 1fr auto;gap:8px;padding:10px 0">
        <b>03</b><span>Siegel</span><span style="color:var(--sub)">Optional</span>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:1.35fr 1fr;gap:10px;margin:0 20px;font-size:18px;font-weight:700">
      <div style="text-align:center;padding:15px 4px;background:var(--ac);color:var(--onac);border-radius:var(--radius)">Rest aufnehmen</div>
      <div style="text-align:center;padding:13px 4px;border:var(--rule) solid var(--ac);color:var(--ac);border-radius:var(--radius)">Fertig</div>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;height:64px;padding:0 6px 24px;display:grid;grid-template-columns:1fr 1fr 1.2fr 1fr 1fr;align-items:center;text-align:center;background:var(--card);border-top:var(--rule) solid var(--hair);font-size:15px">
    <span>Prüfen</span><span>Verlauf</span><strong style="background:var(--ac);color:var(--onac);padding:13px 0;border-radius:var(--radius)">Kamera</strong><span>Lexikon</span><span>Profil</span>
  </nav>
</div>
```

### 3-a Der Prüfbescheid: Ernährungsbezogene Texturteile, nach Ursache geordnete Zutaten und ein überprüfbarer Originaltext ersetzen Produktbild, Gesamtnote und Vor- beziehungsweise Nachteilslisten.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:48px 20px 100px;display:flex;flex-direction:column;justify-content:space-between;line-height:1.2">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="color:var(--ac)">← Zurück</b><b style="font-size:17px">Waldbeer-Fruchtgummi</b>
    </div>
    <div style="border-block:var(--rule) solid var(--line);padding:10px 0">
      <div style="font-size:17px;font-weight:700">VEGAN</div>
      <div style="font:700 45px/1 var(--font-head);color:var(--bad)">Passt nicht</div>
      <div style="font-size:18px;margin-top:5px">Gelatine und Karmin sind tierischen Ursprungs.</div>
      <div style="margin-top:11px;display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:17px">HALAL</b><b style="font:700 27px var(--font-head);color:var(--warn)">Fraglich</b>
      </div>
      <div style="font-size:16px">Tierart und Herstellung der Gelatine offen.</div>
    </div>
    <div>
      <div style="font:700 25px var(--font-head)">Auffällige Zutaten</div>
      <div style="padding:7px 0;border-bottom:var(--rule) solid var(--hair)">
        <div style="display:flex;justify-content:space-between"><b style="font-size:18px">Gelatine</b><span style="color:var(--ac2);font-size:15px">Tabelle + Packung →</span></div>
        <div style="font-size:16px">Tierischer Ursprung; Tierart fehlt.</div>
      </div>
      <div style="padding:7px 0;border-bottom:var(--rule) solid var(--hair)">
        <div style="display:flex;justify-content:space-between"><b style="font-size:18px">E 120 · Karmin</b><span style="color:var(--ac2);font-size:15px">Tabelle →</span></div>
        <div style="font-size:16px">Aus Insekten. Halal: unterschiedlich gesehen.</div>
      </div>
      <div style="padding-top:7px">
        <div style="display:flex;justify-content:space-between"><b style="font-size:18px">E 471</b><span style="color:var(--ac2);font-size:15px">Tabelle →</span></div>
        <div style="font-size:16px">Pflanzliche oder tierische Quelle möglich.</div>
      </div>
    </div>
    <div>
      <div style="display:flex;justify-content:space-between;margin-bottom:6px"><b>Gelesener Text</b><b style="color:var(--ac)">Mit Foto vergleichen</b></div>
      <div style="background:var(--card);border-inline:var(--rule) solid var(--ac);padding:9px 10px;font-size:16px;line-height:1.3">
        Glukosesirup, Zucker, <b>Gelatine</b>, Säuerungsmittel: Citronensäure, Farbstoff: <b>E 120</b>, Emulgator: <b>E 471</b>.
      </div>
    </div>
    <div>
      <div style="background:var(--ac);color:var(--onac);padding:14px;text-align:center;font-weight:700;font-size:19px;border-radius:var(--radius)">Hersteller fragen →</div>
      <div style="font-size:14px;color:var(--sub);margin-top:7px">Zutatenprüfung, kein religiöses Urteil. Kein Nachweis einer Zertifizierung.</div>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;height:64px;padding:0 6px 24px;display:grid;grid-template-columns:1fr 1fr 1.2fr 1fr 1fr;align-items:center;text-align:center;background:var(--card);border-top:var(--rule) solid var(--hair);font-size:15px">
    <strong style="color:var(--ac)">Prüfen</strong><span>Verlauf</span><b style="background:var(--ac);color:var(--onac);padding:13px 0;border-radius:var(--radius)">Kamera</b><span>Lexikon</span><span>Profil</span>
  </nav>
</div>
```

### 3-b Der kommentierte Abdruck: Ein annotierter Zutatenabsatz, getrennte Befundspalten und die unmittelbar sichtbare Herstellerfrage ersetzen die Bewertungsgrafik und den Alternativenknopf.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:48px 20px 100px;display:flex;flex-direction:column;justify-content:space-between;line-height:1.25">
    <div style="display:flex;justify-content:space-between"><b style="color:var(--ac)">← Prüfung</b><span>Waldbeer-Fruchtgummi</span></div>
    <div style="display:grid;grid-template-columns:1.1fr 1fr;border-block:var(--rule) solid var(--line);padding:11px 0">
      <div style="border-right:var(--rule) solid var(--hair)">
        <b>VEGAN</b>
        <div style="font:700 36px/1.1 var(--font-head);color:var(--bad)">Passt nicht</div>
        <div style="margin-top:4px">Gelatine, E 120</div>
      </div>
      <div style="padding-left:15px">
        <b>HALAL</b>
        <div style="font:700 36px/1.1 var(--font-head);color:var(--warn)">Fraglich</div>
        <div style="margin-top:4px">Herkunft offen</div>
      </div>
    </div>
    <div>
      <div style="display:flex;justify-content:space-between;align-items:baseline;margin-bottom:7px">
        <b style="font:700 24px var(--font-head)">So wurde gelesen</b><b style="color:var(--ac)">Foto öffnen</b>
      </div>
      <div style="background:var(--card);border-inline:var(--rule) solid var(--ac);padding:12px;font-size:19px;line-height:1.38">
        Glukosesirup, Zucker, <b style="color:var(--ac2)">Gelatine<sup>1</sup></b>, Säuerungsmittel: Citronensäure, Farbstoff: <b style="color:var(--ac2)">E 120<sup>2</sup></b>, Emulgator: <b style="color:var(--ac2)">E 471<sup>3</sup></b>.
      </div>
    </div>
    <div style="display:grid;grid-template-columns:29px 1fr;row-gap:10px;font-size:16px">
      <b style="font:700 25px var(--font-num);color:var(--ac2)">1</b>
      <div><b>Gelatine · tierisch</b><br>Tierart fehlt. <span style="color:var(--sub)">Packung + Tabelle →</span></div>
      <b style="font:700 25px var(--font-num);color:var(--ac2)">2</b>
      <div><b>Karmin · aus Insekten</b><br>Halal: unterschiedlich gesehen. <span style="color:var(--sub)">Tabelle →</span></div>
      <b style="font:700 25px var(--font-num);color:var(--ac2)">3</b>
      <div><b>E 471 · Ursprung offen</b><br>Pflanzlich oder tierisch. <span style="color:var(--sub)">Tabelle →</span></div>
    </div>
    <div style="background:var(--tint);padding:13px">
      <b style="font:700 24px var(--font-head)">Frage an den Hersteller</b>
      <div style="font-size:17px;margin:7px 0">„Von welcher Tierart stammt die Gelatine? Welche Rohstoffe verwenden Sie für E 471?“</div>
      <div style="display:flex;justify-content:space-between;color:var(--ac);font-weight:700"><span>Frage kopieren</span><span>Merken →</span></div>
    </div>
    <div style="color:var(--sub);font-size:14px">Kein religiöses Urteil. Bitte Text mit der Packung vergleichen.</div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;height:64px;padding:0 6px 24px;display:grid;grid-template-columns:1fr 1fr 1.2fr 1fr 1fr;align-items:center;text-align:center;background:var(--card);border-top:var(--rule) solid var(--hair);font-size:15px">
    <strong style="color:var(--ac)">Prüfen</strong><span>Verlauf</span><b style="background:var(--ac);color:var(--onac);padding:13px 0;border-radius:var(--radius)">Kamera</b><span>Lexikon</span><span>Profil</span>
  </nav>
</div>
```

### 4-a Die Herkunftsakte: Ein groß gesetzter Stoffname, getrennte Belege und eine benutzereigene Ergänzung ersetzen das produktbezogene Bewertungsmuster des beschriebenen Marktführers.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:48px 20px 100px;display:flex;flex-direction:column;justify-content:space-between;line-height:1.25">
    <div style="display:flex;justify-content:space-between"><b style="color:var(--ac)">← Ergebnis</b><span style="color:var(--sub)">Waldbeer-Fruchtgummi</span></div>
    <div>
      <div style="display:flex;align-items:baseline;justify-content:space-between">
        <strong style="font:700 58px/1 var(--font-num)">E 471</strong>
        <b style="font:700 28px var(--font-head);color:var(--warn)">Fraglich</b>
      </div>
      <div style="font-size:19px;margin-top:6px;font-weight:700">Mono- und Diglyceride von Speisefettsäuren</div>
      <div style="margin-top:7px;font-size:16px;color:var(--sub)">Emulgator · Vegan und Halal</div>
    </div>
    <div style="border-top:var(--rule) solid var(--line);padding-top:9px">
      <b style="font:700 25px var(--font-head)">Warum offen?</b>
      <div style="font-size:18px;margin-top:5px">Die Fettsäuren können aus pflanzlichen oder tierischen Fetten stammen. Die Nummer allein verrät das nicht.</div>
    </div>
    <div>
      <b style="font:700 25px var(--font-head)">Was wir wissen</b>
      <div style="background:var(--card);padding:12px;margin-top:7px">
        <div style="display:grid;grid-template-columns:90px 1fr;gap:8px;font-size:16px">
          <b style="color:var(--ac2)">Packung</b><span>„Emulgator: E 471“</span>
          <b style="color:var(--ac2)">Tabelle</b><span>Beide Rohstoffquellen möglich.</span>
          <b style="color:var(--ac2)">Eigene Info</b><span>Noch nicht hinterlegt.</span>
        </div>
      </div>
    </div>
    <div style="border-left:var(--rule) solid var(--warn);padding-left:12px">
      <b style="font-size:18px;color:var(--warn)">Wird unterschiedlich gesehen</b>
      <div style="font-size:17px;margin-top:4px">Ob eine unbekannte Quelle genügt, hängt von der gewählten Auslegung ab.</div>
    </div>
    <div>
      <div style="font-size:17px;margin-bottom:9px">„Sind die für E 471 verwendeten Fettsäuren ausschließlich pflanzlichen Ursprungs?“</div>
      <div style="background:var(--ac);color:var(--onac);padding:13px;text-align:center;font-weight:700;font-size:18px;border-radius:var(--radius)">Herstellerfrage kopieren</div>
      <div style="color:var(--ac);font-size:18px;font-weight:700;padding-top:12px">Ich weiß mehr →</div>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;height:64px;padding:0 6px 24px;display:grid;grid-template-columns:1fr 1fr 1.2fr 1fr 1fr;align-items:center;text-align:center;background:var(--card);border-top:var(--rule) solid var(--hair);font-size:15px">
    <strong style="color:var(--ac)">Prüfen</strong><span>Verlauf</span><b style="background:var(--ac);color:var(--onac);padding:13px 0;border-radius:var(--radius)">Kamera</b><span>Lexikon</span><span>Profil</span>
  </nav>
</div>
```

### 4-b Die Beweiskette: Packungszitat, nummerierte Ableitung und ein ausdrücklich als persönliche Angabe geführter Nachtrag ersetzen eine isolierte Zutatenbewertung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:48px 20px 100px;display:flex;flex-direction:column;justify-content:space-between;line-height:1.25">
    <div style="display:flex;justify-content:space-between"><b style="color:var(--ac)">← Ergebnis</b><span>Sesam-Knusperbrot</span></div>
    <div>
      <div style="font:700 38px/1.05 var(--font-head)">Woher stammt E 471?</div>
      <div style="background:var(--card);border-inline:var(--rule) solid var(--ac);padding:13px;margin-top:12px;font-size:19px">
        „… Sesam, Salz, Emulgator: <b style="color:var(--ac2)">E 471<sup>1</sup></b>, Hefe.“
      </div>
    </div>
    <div style="display:grid;grid-template-columns:37px 1fr;row-gap:15px">
      <b style="font:700 30px var(--font-num);color:var(--ac2)">1</b>
      <div>
        <b style="font-size:18px">Auf der Packung</b>
        <div style="font-size:17px;margin-top:4px">Die Nummer ist angegeben. Der verwendete Rohstoff nicht.</div>
      </div>
      <b style="font:700 30px var(--font-num);color:var(--ac2)">2</b>
      <div>
        <b style="font-size:18px">Aus der Zutatentabelle</b>
        <div style="font-size:17px;margin-top:4px">Mono- und Diglyceride können aus pflanzlichen oder tierischen Fetten hergestellt werden.</div>
      </div>
      <b style="font:700 30px var(--font-num);color:var(--ac2)">3</b>
      <div>
        <b style="font-size:18px">Deine Angabe · 14. Mai</b>
        <div style="font-size:17px;margin-top:4px">„Hersteller nennt Sonnenblumenöl als einzige Quelle.“</div>
        <div style="font-size:15px;margin-top:4px;color:var(--sub)">Von dir eingetragen, nicht unabhängig geprüft.</div>
      </div>
    </div>
    <div style="background:var(--tint);padding:13px">
      <b style="font-size:17px">Für dieses Produkt · Vegan</b>
      <div style="font:700 25px/1.1 var(--font-head);color:var(--ok);margin-top:5px">Nichts Fragliches gefunden</div>
      <div style="font-size:16px;margin-top:6px">Bei E 471, unter Berücksichtigung deiner Angabe. Nicht auf andere Produkte übertragen.</div>
    </div>
    <div style="font-size:16px"><b style="color:var(--warn)">Halal: unterschiedlich gesehen.</b> Die Rohstoffangabe allein belegt keine Zertifizierung.</div>
    <div style="display:flex;justify-content:space-between;border-top:var(--rule) solid var(--line);padding-top:13px;color:var(--ac);font-size:17px;font-weight:700">
      <span>Ich weiß mehr →</span><span>Angabe ändern</span>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;height:64px;padding:0 6px 24px;display:grid;grid-template-columns:1fr 1fr 1.2fr 1fr 1fr;align-items:center;text-align:center;background:var(--card);border-top:var(--rule) solid var(--hair);font-size:15px">
    <strong style="color:var(--ac)">Prüfen</strong><span>Verlauf</span><b style="background:var(--ac);color:var(--onac);padding:13px 0;border-radius:var(--radius)">Kamera</b><span>Lexikon</span><span>Profil</span>
  </nav>
</div>
```

### 5-a Die Wiedervorlage: Statt einer chronologischen Bild- und Notenliste ordnet der Verlauf offene Rückfragen, gemerkte Produkte und Einkaufsvorhaben nach dem nächsten notwendigen Schritt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:48px 20px 100px;display:flex;flex-direction:column;justify-content:space-between;line-height:1.25">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <b style="font:700 39px var(--font-head)">Verlauf</b><b style="color:var(--ac)">Suchen</b>
    </div>
    <div>
      <div style="display:flex;justify-content:space-between;align-items:baseline;border-bottom:var(--rule) solid var(--line);padding-bottom:6px">
        <b style="font:700 27px var(--font-head)">Warten auf Antwort</b><b style="color:var(--warn)">2 offen</b>
      </div>
      <div style="background:var(--card);padding:13px">
        <div style="display:flex;justify-content:space-between"><b style="font-size:19px">Sesam-Knusperbrot</b><span style="color:var(--sub)">12. Mai</span></div>
        <div style="font-size:17px;margin-top:5px">E 471: Welche Rohstoffe werden verwendet?</div>
        <div style="color:var(--ac);font-weight:700;margin-top:9px">Antwort eintragen →</div>
      </div>
      <div style="border-bottom:var(--rule) solid var(--hair);padding:11px 0">
        <div style="display:flex;justify-content:space-between"><b style="font-size:18px">Vanille-Waffeln</b><span style="color:var(--sub)">10. Mai</span></div>
        <div style="font-size:16px;margin-top:4px">Alkohol als Trägerstoff im Aroma?</div>
      </div>
    </div>
    <div>
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font:700 26px var(--font-head)">Gemerkt</b><b style="color:var(--ac)">Alle 4 →</b>
      </div>
      <div style="margin-top:8px;font-size:18px"><b>Waldbeer-Fruchtgummi</b></div>
      <div style="font-size:16px;margin-top:4px;color:var(--bad)">Vegan: passt nicht · Gelatine, E 120</div>
    </div>
    <div style="border-top:var(--rule) solid var(--line);padding-top:10px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font:700 26px var(--font-head)">Einkaufsliste</b><b style="color:var(--ac)">Bearbeiten</b>
      </div>
      <div style="font-size:18px;padding:10px 0;border-bottom:var(--rule) solid var(--hair)">Hafer-Knusperflocken</div>
      <div style="font-size:18px;padding-top:10px">Tomaten-Cracker</div>
    </div>
    <div style="padding:13px;border:var(--rule) solid var(--ac);color:var(--ac);text-align:center;border-radius:var(--radius);font-weight:700;font-size:18px">Alle Prüfungen nach Datum →</div>
    <div style="font-size:14px;color:var(--sub)">Antworten werden nicht automatisch abgerufen.</div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;height:64px;padding:0 6px 24px;display:grid;grid-template-columns:1fr 1fr 1.2fr 1fr 1fr;align-items:center;text-align:center;background:var(--card);border-top:var(--rule) solid var(--hair);font-size:15px">
    <span>Prüfen</span><strong style="color:var(--ac)">Verlauf</strong><b style="background:var(--ac);color:var(--onac);padding:13px 0;border-radius:var(--radius)">Kamera</b><span>Lexikon</span><span>Profil</span>
  </nav>
</div>
```

### 5-b Das Prüfjournal: Eine datierte Textchronik mit Ereignissen, einer sichtbaren Weiterbearbeitung und getrennten Sammlungszugängen ersetzt die wiederholten Produktbild- und Bewertungszeilen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:48px 20px 100px;display:flex;flex-direction:column;justify-content:space-between;line-height:1.25">
    <div>
      <div style="font:700 40px var(--font-head)">Prüfjournal</div>
      <div style="font-size:16px;color:var(--sub);margin-top:4px">Prüfungen und eigene Ergänzungen</div>
    </div>
    <div style="display:flex;justify-content:space-between;border-block:var(--rule) solid var(--line);padding:12px 0;font-size:16px">
      <b>Journal</b><b style="color:var(--ac)">Gemerkt</b><b style="color:var(--ac)">Einkaufsliste</b>
    </div>
    <div style="background:var(--tint);padding:13px">
      <div style="display:flex;justify-content:space-between;align-items:baseline"><b style="font:700 25px var(--font-head)">Warten auf Antwort</b><b style="color:var(--warn)">2 Fragen</b></div>
      <div style="font-size:17px;margin-top:6px">Sesam-Knusperbrot und Vanille-Waffeln</div>
      <div style="font-size:17px;color:var(--ac);font-weight:700;margin-top:8px">Offene Fragen bearbeiten →</div>
    </div>
    <div style="display:grid;grid-template-columns:63px 1fr;row-gap:19px">
      <div style="font-size:15px;color:var(--sub)"><b>Heute</b><br>11:42</div>
      <div style="border-left:var(--rule) solid var(--line);padding-left:13px">
        <b style="font-size:19px">Waldbeer-Fruchtgummi</b>
        <div style="color:var(--bad);font-size:17px;margin-top:5px">Vegan: passt nicht</div>
        <div style="font-size:16px;margin-top:3px">Gelatine und Karmin gefunden.</div>
      </div>
      <div style="font-size:15px;color:var(--sub)"><b>14. Mai</b><br>16:10</div>
      <div style="border-left:var(--rule) solid var(--ac2);padding-left:13px">
        <b style="font-size:19px">Dinkel-Stangen</b>
        <div style="font-size:16px;margin-top:5px">Antwort zu E 471 eingetragen.</div>
        <b style="display:block;color:var(--ac2);margin-top:5px">Eigene Angabe ansehen →</b>
      </div>
      <div style="font-size:15px;color:var(--sub)"><b>12. Mai</b><br>09:15</div>
      <div style="border-left:var(--rule) solid var(--warn);padding-left:13px">
        <b style="font-size:19px">Sesam-Knusperbrot</b>
        <div style="font-size:16px;margin-top:5px">Als angefragt markiert.</div>
        <div style="font-size:16px;margin-top:3px;color:var(--warn)">E 471 · Herkunft offen</div>
      </div>
    </div>
    <div style="background:var(--card);padding:13px;display:flex;justify-content:space-between;border-bottom:var(--rule) solid var(--ac);font-size:17px">
      <span>Produkt oder Zutat suchen</span><b style="color:var(--ac)">→</b>
    </div>
    <div style="font-size:14px;color:var(--sub)">Dein Journal bleibt auf diesem iPhone.</div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;height:64px;padding:0 6px 24px;display:grid;grid-template-columns:1fr 1fr 1.2fr 1fr 1fr;align-items:center;text-align:center;background:var(--card);border-top:var(--rule) solid var(--hair);font-size:15px">
    <span>Prüfen</span><strong style="color:var(--ac)">Verlauf</strong><b style="background:var(--ac);color:var(--onac);padding:13px 0;border-radius:var(--radius)">Kamera</b><span>Lexikon</span><span>Profil</span>
  </nav>
</div>
```

### 6-a Das Nummernregister: Eine frei zugängliche nummerische Nachschlagetabelle, direkt anwählbare Stoffbereiche und ausgeschriebene Herkunftshinweise ersetzen das beschriebene Muster einer produktbezogenen Suche.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:48px 20px 100px;display:flex;flex-direction:column;justify-content:space-between;line-height:1.25">
    <div>
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font:700 39px var(--font-head)">E-Nummern</b><b style="color:var(--ok)">Gratis · offline</b>
      </div>
      <div style="font-size:17px;margin-top:4px">Nach Nummer oder Stoffname suchen.</div>
    </div>
    <div style="background:var(--card);display:flex;align-items:center;border:var(--rule) solid var(--line);border-radius:var(--radius);padding:9px 13px;gap:12px">
      <b style="font:700 31px var(--font-num);color:var(--ac)">E</b>
      <span style="font-size:18px;flex:1">z. B. 471 oder Karmin</span><b style="color:var(--ac)">→</b>
    </div>
    <div>
      <div style="font-size:15px;color:var(--sub);margin-bottom:8px">NUMMERNBEREICH</div>
      <div style="display:flex;justify-content:space-between;font:700 22px var(--font-num);color:var(--ac)">
        <span>100</span><span>200</span><span>300</span><span>400</span><span>500</span><span>600</span><span>Weitere</span>
      </div>
    </div>
    <div>
      <div style="font:700 25px var(--font-head);border-bottom:var(--rule) solid var(--line);padding-bottom:8px">Ausgewählte Einträge</div>
      <div style="display:grid;grid-template-columns:75px 1fr;gap:8px;padding:12px 0;border-bottom:var(--rule) solid var(--hair)">
        <b style="font:700 28px var(--font-num);color:var(--ac)">E 100</b>
        <div><b style="font-size:19px">Kurkumin</b><br><span style="font-size:16px">Gelber Farbstoff aus Kurkuma.</span></div>
      </div>
      <div style="display:grid;grid-template-columns:75px 1fr;gap:8px;padding:12px 0;border-bottom:var(--rule) solid var(--hair)">
        <b style="font:700 28px var(--font-num);color:var(--ac)">E 120</b>
        <div><b style="font-size:19px">Karmin</b><br><span style="font-size:16px">Roter Farbstoff aus Insekten.</span></div>
      </div>
      <div style="display:grid;grid-template-columns:75px 1fr;gap:8px;padding:12px 0;border-bottom:var(--rule) solid var(--hair)">
        <b style="font:700 28px var(--font-num);color:var(--ac)">E 322</b>
        <div><b style="font-size:19px">Lecithine</b><br><span style="font-size:16px">Verschiedene Quellen möglich.</span></div>
      </div>
      <div style="display:grid;grid-template-columns:75px 1fr;gap:8px;padding:12px 0;border-bottom:var(--rule) solid var(--hair)">
        <b style="font:700 28px var(--font-num);color:var(--ac)">E 471</b>
        <div><b style="font-size:18px">Mono- und Diglyceride</b><br><span style="font-size:16px">Fettquelle nicht aus der Nummer erkennbar.</span></div>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;font-size:18px;color:var(--ac);font-weight:700"><span>Alle Einträge anzeigen</span><span>→</span></div>
    <div style="font-size:15px;color:var(--sub)">Das Lexikon erklärt Stoffe. Es prüft keine konkrete Packung.</div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;height:64px;padding:0 6px 24px;display:grid;grid-template-columns:1fr 1fr 1.2fr 1fr 1fr;align-items:center;text-align:center;background:var(--card);border-top:var(--rule) solid var(--hair);font-size:15px">
    <span>Prüfen</span><span>Verlauf</span><b style="background:var(--ac);color:var(--onac);padding:13px 0;border-radius:var(--radius)">Kamera</b><strong style="color:var(--ac)">Lexikon</strong><span>Profil</span>
  </nav>
</div>
```

### 6-b Das Stoffblatt: Ein sofort lesbarer Lexikoneintrag, eine redaktionelle Erklärung der Unsicherheit und Rückverweise auf eigene Prüfungen ersetzen eine primär produktorientierte Trefferliste.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:48px 20px 100px;display:flex;flex-direction:column;justify-content:space-between;line-height:1.25">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 33px var(--font-head)">Lexikon</b><b style="color:var(--ok)">Offline · kostenlos</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;background:var(--card);padding:12px;border-bottom:var(--rule) solid var(--ac)">
      <b style="font-size:20px">E 471</b><b style="color:var(--ac)">Andere Suche →</b>
    </div>
    <div>
      <div style="font-size:15px;color:var(--sub)">EMULGATOR</div>
      <div style="font:700 57px/1 var(--font-num);margin:4px 0">E 471</div>
      <b style="font-size:21px">Mono- und Diglyceride von Speisefettsäuren</b>
    </div>
    <div style="border-block:var(--rule) solid var(--line);padding:13px 0">
      <div style="font:700 24px var(--font-head)">Wozu wird der Stoff verwendet?</div>
      <div style="margin-top:6px;font-size:18px">Er hilft, Fett und Wasser miteinander zu vermischen, etwa in Backwaren.</div>
    </div>
    <div style="background:var(--tint);padding:13px">
      <b style="font:700 25px var(--font-head);color:var(--warn)">Was bleibt offen?</b>
      <div style="margin-top:6px;font-size:18px">Pflanzliche und tierische Rohstoffe sind möglich. Achte auf Zusätze wie „pflanzlich“ oder frage nach.</div>
      <div style="margin-top:9px;font-size:15px;color:var(--ac2)">Herkunft der Erklärung: Zutatentabelle</div>
    </div>
    <div>
      <div style="font:700 24px var(--font-head)">In deinen Prüfungen</div>
      <div style="display:flex;justify-content:space-between;padding:9px 0;border-bottom:var(--rule) solid var(--hair)">
        <b>Sesam-Knusperbrot</b><span style="color:var(--warn)">Frage offen</span>
      </div>
      <div style="display:flex;justify-content:space-between;padding-top:9px">
        <b>Waldbeer-Fruchtgummi</b><span style="color:var(--ac)">Ansehen</span>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;color:var(--ac);font-size:17px;font-weight:700">
      <span>← Nummernregister</span><span>Frage kopieren</span>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;height:64px;padding:0 6px 24px;display:grid;grid-template-columns:1fr 1fr 1.2fr 1fr 1fr;align-items:center;text-align:center;background:var(--card);border-top:var(--rule) solid var(--hair);font-size:15px">
    <span>Prüfen</span><span>Verlauf</span><b style="background:var(--ac);color:var(--onac);padding:13px 0;border-radius:var(--radius)">Kamera</b><strong style="color:var(--ac)">Lexikon</strong><span>Profil</span>
  </nav>
</div>
```

### 7-a Das Regelblatt: Eine lokale Auswahlmatrix, ausdrücklich erläuterte Prüfregeln und ein nachrangiger Abobereich ersetzen die Kontozentrale mit Premium-Werbung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:48px 20px 100px;display:flex;flex-direction:column;justify-content:space-between;line-height:1.25">
    <div>
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font:700 38px var(--font-head)">Mein Prüfprofil</b><b style="color:var(--ok)">Lokal</b>
      </div>
      <div style="font-size:16px;margin-top:4px">Kein Konto. Dein Profil wird nicht verschickt.</div>
    </div>
    <div>
      <div style="font:700 25px var(--font-head)">Ernährungsweisen</div>
      <div style="font-size:15px;color:var(--sub);margin:3px 0 7px">Mehrfachauswahl möglich</div>
      <div style="background:var(--card);padding:0 12px">
        <div style="display:flex;justify-content:space-between;padding:10px 0;border-bottom:var(--rule) solid var(--hair)"><b style="font-size:18px">Vegan</b><b style="color:var(--ac)">Ausgewählt</b></div>
        <div style="display:flex;justify-content:space-between;padding:10px 0;border-bottom:var(--rule) solid var(--hair)"><span style="font-size:18px">Vegetarisch</span><span style="color:var(--sub)">Auswählen</span></div>
        <div style="display:flex;justify-content:space-between;padding:10px 0;border-bottom:var(--rule) solid var(--hair)"><b style="font-size:18px">Halal</b><b style="color:var(--ac)">Ausgewählt</b></div>
        <div style="display:flex;justify-content:space-between;padding:10px 0"><span style="font-size:18px">Koscher</span><span style="color:var(--sub)">Auswählen</span></div>
      </div>
    </div>
    <div>
      <div style="display:flex;align-items:baseline;justify-content:space-between">
        <b style="font:700 25px var(--font-head)">Prüfstrenge</b><b style="color:var(--ac)">Ändern →</b>
      </div>
      <div style="font-size:18px;margin-top:5px"><b>Auch mögliche Konflikte anzeigen</b></div>
      <div style="font-size:16px;color:var(--sub);margin-top:4px">Unbekannte Herkunft bleibt als „fraglich“ sichtbar.</div>
    </div>
    <div style="border-top:var(--rule) solid var(--line);padding-top:9px">
      <b style="font:700 24px var(--font-head)">Einzelne Themen</b>
      <div style="display:flex;justify-content:space-between;padding:9px 0;border-bottom:var(--rule) solid var(--hair)"><span>Alkohol im Aroma</span><b style="color:var(--ac)">Nachfragen →</b></div>
      <div style="display:flex;justify-content:space-between;padding:9px 0"><span>Tierische Hilfsstoffe</span><b style="color:var(--ac)">Anzeigen →</b></div>
    </div>
    <div style="border-top:var(--rule) solid var(--line);padding-top:11px">
      <div style="display:flex;justify-content:space-between;font-size:17px"><b>Sprache · 8 Sprachen</b><b style="color:var(--ac)">Deutsch →</b></div>
      <div style="display:flex;justify-content:space-between;font-size:17px;margin-top:16px"><b>Abo</b><b style="color:var(--ac)">Angebote &amp; Verwaltung →</b></div>
      <div style="margin-top:10px;font-size:15px;color:var(--ac)">Käufe wiederherstellen</div>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;height:64px;padding:0 6px 24px;display:grid;grid-template-columns:1fr 1fr 1.2fr 1fr 1fr;align-items:center;text-align:center;background:var(--card);border-top:var(--rule) solid var(--hair);font-size:15px">
    <span>Prüfen</span><span>Verlauf</span><b style="background:var(--ac);color:var(--onac);padding:13px 0;border-radius:var(--radius)">Kamera</b><span>Lexikon</span><strong style="color:var(--ac)">Profil</strong>
  </nav>
</div>
```

### 7-b Die Regelvorschau: Eine konkrete Beispielzutat veranschaulicht die Wirkung persönlicher Einstellungen, während ein zusammengefasster Regelbereich und ein separater Verwaltungsfuß die Kontostruktur ersetzen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <main style="position:absolute;inset:48px 20px 100px;display:flex;flex-direction:column;justify-content:space-between;line-height:1.25">
    <div>
      <div style="font:700 37px var(--font-head)">So wird für dich geprüft</div>
      <div style="font-size:16px;color:var(--sub);margin-top:5px">Deine Angaben bleiben auf dem iPhone.</div>
    </div>
    <div style="border-block:var(--rule) solid var(--line);padding:12px 0">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font:700 29px var(--font-head)">Vegan · Halal</b><b style="color:var(--ac)">Bearbeiten</b>
      </div>
      <div style="margin-top:6px;font-size:16px">Weitere Auswahl: Vegetarisch und Koscher</div>
    </div>
    <div>
      <div style="font:700 25px var(--font-head)">Prüfstrenge</div>
      <div style="background:var(--ac);color:var(--onac);padding:13px;margin-top:7px;font-size:17px;font-weight:700;border-radius:var(--radius)">Auch mögliche Konflikte anzeigen</div>
      <div style="padding:11px 0;font-size:17px;color:var(--ac);font-weight:700">Andere Einstellung wählen →</div>
    </div>
    <div style="background:var(--card);padding:14px">
      <div style="font-size:15px;color:var(--sub)">BEISPIEL DEINER EINSTELLUNG</div>
      <div style="border-inline:var(--rule) solid var(--ac);padding:9px 12px;margin-top:10px;font-size:19px">
        „… Zucker, natürliches <b style="color:var(--ac2)">Aroma<sup>1</sup></b> …“
      </div>
      <div style="font-size:17px;margin-top:10px;color:var(--ac2)"><b>1</b> &nbsp; Alkohol im Aroma</div>
      <div style="font-size:17px;margin-top:5px"><b style="color:var(--warn)">Halal: fraglich</b> – Trägerstoff nicht angegeben. Kein Nachweis für Alkohol.</div>
      <div style="color:var(--ac);font-weight:700;margin-top:10px">Regel für Aromen ändern →</div>
    </div>
    <div style="display:flex;justify-content:space-between;font-size:18px;font-weight:700;color:var(--ac)">
      <span>Alle Einzelthemen</span><span>→</span>
    </div>
    <div style="border-top:var(--rule) solid var(--line);padding-top:11px">
      <div style="display:flex;justify-content:space-between"><b>Sprache</b><b style="color:var(--ac)">Deutsch · 8 Sprachen →</b></div>
      <div style="display:flex;justify-content:space-between;margin-top:14px"><b>Abo verwalten</b><b style="color:var(--ac)">Angebote →</b></div>
      <div style="display:flex;justify-content:space-between;margin-top:13px;font-size:15px;color:var(--ac)"><span>Käufe wiederherstellen</span><span>Datenschutz</span></div>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;height:64px;padding:0 6px 24px;display:grid;grid-template-columns:1fr 1fr 1.2fr 1fr 1fr;align-items:center;text-align:center;background:var(--card);border-top:var(--rule) solid var(--hair);font-size:15px">
    <span>Prüfen</span><span>Verlauf</span><b style="background:var(--ac);color:var(--onac);padding:13px 0;border-radius:var(--radius)">Kamera</b><span>Lexikon</span><strong style="color:var(--ac)">Profil</strong>
  </nav>
</div>
```

## 3. Empfehlung je Bildschirm

### Bewertungsmaßstab

Da die Bedeutungen von A–F fehlen, verwende ich folgende Arbeitsdefinitionen. Das sind **meine Kriterien, nicht angeblich übernommene Vorgaben**.

| Kriterium | Gewicht | Bewertungsfrage |
|---|---:|---|
| A – Aufgabenerfüllung | 25 % | Erreicht der Nutzer im Supermarkt schnell und fehlerarm sein eigentliches Ziel? |
| B – Vertrauen und fachliche Redlichkeit | 20 % | Sind Grenzen, Belege, Unsicherheit und eigene Angaben verständlich auseinandergehalten? |
| C – Eigenständigkeit | 15 % | Unterscheiden sich Aufbau, Blickführung und Interaktion vom beschriebenen Marktführer? |
| D – Markenprägung | 10 % | Wäre der Bildschirm auch ohne App-Namen als Zutatenklar erkennbar? |
| E – Lesbarkeit und Robustheit | 20 % | Funktioniert das Konzept bei grellem Licht, langen Übersetzungen, kleinen Geräten und größerer Schrift? |
| F – Wiederkehr und Abo-Potenzial | 10 % | Schafft die Gestaltung einen nachvollziehbaren Grund zur Wiederverwendung oder späteren Bezahlung, ohne künstliche Hürden? |

Bewertung von 1 bis 5: 1 = erhebliche Schwäche, 3 = brauchbar, 5 = besonders überzeugend. Die gewichtete Gesamtnote ist das arithmetische Ergebnis dieser **subjektiven Entwurfsbewertung**, kein gemessener Produktwert. Diese interne Bewertungsmethode gehört selbstverständlich nicht in die App.

### Bewertungsmatrix

| Bildschirm | Variante | A | B | C | D | E | F | Gewichtet / 5 |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 1 Start | **a** | 5 | 4 | 5 | 5 | 4 | 4 | **4,50** |
| | b | 4 | 4 | 5 | 5 | 4 | 5 | 4,35 |
| 2 Kamera | **a** | 5 | 4 | 4 | 4 | 5 | 3 | **4,35** |
| | b | 4 | 5 | 5 | 4 | 3 | 4 | 4,15 |
| 3 Ergebnis | **a** | 5 | 5 | 5 | 4 | 4 | 4 | **4,60** |
| | b | 4 | 5 | 5 | 5 | 3 | 5 | 4,35 |
| 4 Zutat | a | 5 | 4 | 4 | 4 | 5 | 4 | 4,45 |
| | **b** | 4 | 5 | 5 | 5 | 4 | 5 | **4,55** |
| 5 Verlauf | **a** | 5 | 5 | 5 | 4 | 4 | 5 | **4,70** |
| | b | 4 | 5 | 4 | 4 | 4 | 5 | 4,30 |
| 6 Lexikon | **a** | 5 | 4 | 5 | 4 | 5 | 4 | **4,60** |
| | b | 4 | 5 | 5 | 5 | 4 | 4 | 4,45 |
| 7 Profil | **a** | 5 | 5 | 4 | 3 | 5 | 4 | **4,55** |
| | b | 4 | 5 | 5 | 5 | 3 | 4 | 4,25 |

### 1. Start – Empfehlung **a: Die Leseprobe**

| Kriterium | Begründung |
|---|---|
| A | Der Hauptzweck ist ohne Vorwissen verständlich. Die Kamera ist mit einem Tipp erreichbar. |
| B | Das beschriftete Beispiel vermittelt, was die App überhaupt beurteilen kann. |
| C | Textprobe, Arbeitsaufträge und Lexikoneinstieg schaffen eine eigenständige Startarchitektur. |
| D | Leseklammer und Randverweis stehen bereits im ersten sichtbaren Arbeitsbereich. |
| E | Die Flächen haben unterschiedliche Größen und klare Prioritäten. Variante b wird bei langen Produktnamen empfindlicher. |
| F | Variante b ist stärker für Wiederkehrer; a gewinnt durch den verständlicheren Erstkontakt. |

**Strenger Einwand:** Ein Beispielprodukt dauerhaft prominent anzuzeigen, wäre verschenkter Platz. Nach den ersten erfolgreichen Prüfungen würde ich diesen Bereich mit einer echten letzten Prüfung oder einer offenen Frage belegen. Die Struktur von a bleibt bestehen, der Inhalt wird nützlicher.

Der Satz „Die Liste zählt“ ist Markenkommunikation. **„Auch Importware. Kein Barcode nötig.“ ist das eigentliche Verkaufsargument.** Dieses darf bei Platzmangel nicht dem Slogan geopfert werden.

### 2. Kamera – Empfehlung **a: Der Leserahmen**

| Kriterium | Begründung |
|---|---|
| A | Ein dominanter Auslöser, ein klares Aufnahmeziel und keine konkurrierende Abschlussaktion. |
| B | Die Anleitung lenkt auf Vollständigkeit statt auf vermeintlich erfolgreiche Erkennung. |
| C | Textfenster, aufgabenspezifische Aufnahmefolge und rechteckiger Auslöser sind konzeptionell eigenständig. |
| D | Das Textfenster übersetzt die Leseklammer in eine funktionale Kameraführung. |
| E | Große Schrift und wenig konkurrierender Inhalt helfen unter schwierigen Aufnahmebedingungen. |
| F | Eine zuverlässige Aufnahme ist wichtiger für Wiederkehr als zusätzliche Kamerafunktionen. |

**Strenger Einwand:** Drei Fotos dürfen nicht als drei obligatorische Schritte erscheinen. Der häufigste gewünschte Ablauf sollte sein:

**Liste fotografieren → Ergebnis.**

„Rest der Liste“ und „Siegel“ sind Ergänzungen. Den Aufnahmebogen aus b würde ich erst nach dem ersten Foto einblenden, wenn der Nutzer weitere Aufnahmen braucht.

Außerdem ist ein automatisch aktivierter Blitz bei glänzender Verpackung keine gute Standardannahme. Die Beleuchtung braucht eine leicht erreichbare manuelle Steuerung.

### 3. Ergebnis – Empfehlung **a: Der Prüfbescheid**

| Kriterium | Begründung |
|---|---|
| A | Das relevante Urteil ist sofort lesbar; die Gründe folgen ohne Zwischenstufe. |
| B | Zutat, Grund, Quelle und Originaltext bleiben getrennt überprüfbar. |
| C | Keine Gesamtnote, keine schematische Ernährungsbewertung und keine Alternativenwerbung. |
| D | Die Befundtypografie trägt die Marke; die Randverweise von b sollten zusätzlich übernommen werden. |
| E | Untereinanderstehende Ernährungsweisen sind robuster als zwei feste Spalten, besonders bei Übersetzungen. |
| F | Die Herstellerfrage führt zu einer sinnvollen zweiten Nutzung statt zu bloßem Ergebnisverbrauch. |

**Das Ergebnis ist der wichtigste Bildschirm der App.** Hier würde ich nicht auf gestalterische Eleganz optimieren, sondern auf die Vermeidung falscher Sicherheit.

Die vier Zustände benötigen verbindliche, voneinander unterscheidbare Darstellungen:

| Zustand | Darstellung | Unmittelbare Folgehandlung |
|---|---|---|
| Nichts Fragliches gefunden | Dunkelblau, ausgeschrieben; ausdrücklich auf gelesene Zutaten und gewählte Regeln bezogen | Text vergleichen |
| Fraglich | Dunkles Ocker; offene Information direkt benennen | Hersteller fragen |
| Passt nicht | Dunkles Himbeerrot; konkrete widersprechende Zutat nennen | Grund ansehen |
| Nicht vollständig gelesen | Großes Texturteil mit sichtbarer Beschreibung der Lücke, keine beruhigende Ersatzbewertung | Fehlenden Teil aufnehmen |

**Ich widerspreche dem Soll in einem wichtigen Detail:** Ein einziges großes Urteil oben reicht bei mehreren aktivierten Ernährungsweisen nicht aus. Ein globales „Passt nicht“ kann für eine Ernährungsweise richtig und für eine andere irreführend sein.

Deshalb muss jeder Befund seine Ernährungsweise unmittelbar bei sich tragen.

Außerdem sind Lesestand und fachlicher Befund nicht dasselbe. Beispiel:

> **Vegan: Passt nicht**  
> Gelatine eindeutig gelesen.  
> **Liste nicht vollständig gelesen:** Das Ende fehlt.

Ein bereits sicher erkannter Widerspruch darf nicht verschwinden, nur weil ein weiterer Teil der Liste fehlt. Umgekehrt darf eine unvollständige Liste niemals zu „Nichts Fragliches gefunden“ führen.

### 4. Zutat – Empfehlung **b: Die Beweiskette**

| Kriterium | Begründung |
|---|---|
| A | Etwas langsamer als a, aber die zusätzlichen Leseschritte erfüllen auf einer Detailseite einen echten Zweck. |
| B | Packungsangabe, Tabellenwissen und persönliche Information sind nachvollziehbar getrennt. |
| C | Die Beweiskette ist eine eigenständige Informationsarchitektur statt einer vergrößerten Ergebniszeile. |
| D | Randverweis und Leseklammer bilden eine zusammenhängende visuelle Grammatik. |
| E | Nummerierte Abschnitte können bei langen Texten nach unten wachsen. |
| F | Die persönliche Ergänzung schafft einen konkreten Grund, später zu einem Produkt zurückzukehren. |

**Wichtigste fachliche Korrektur:** Die vier im Auftrag genannten Herkunftsarten dürfen nicht so dargestellt werden, als hätten sie denselben Beweiswert.

| Herkunft | Geeignete Kennzeichnung | Grenze |
|---|---|---|
| Tabelle | „Aus der Zutatentabelle“ | Allgemeines Stoffwissen, keine Kenntnis der konkreten Charge |
| Packung | „Auf der Packung gelesen“ | Texterkennung kann falsch sein; Fotovergleich anbieten |
| Eigene Angabe | „Von dir eingetragen“ | Produktbezogen und änderbar; nicht als unabhängig bestätigt darstellen |
| KI-Vermutung | „Vermutung – nicht bestätigt“ | Keine automatische Entwarnung und kein Ersatz für fehlende Angaben |

Ich würde den Nachtrag „Ich weiß mehr“ als strukturierte Eingabe gestalten: Information, Herkunft der Information, Datum und betroffene Zutat. Eine Herstellerantwort zu einem bestimmten Knusperbrot darf niemals zur allgemeinen Neubewertung von E 471 führen.

Und: Eine mögliche KI-Vermutung darf fachlich nicht stillschweigend zur Tatsache werden. Wenn beispielsweise eine Tierart nicht angegeben ist, ist die korrekte Aussage häufig schlicht **„Nicht angegeben“**.

### 5. Verlauf – Empfehlung **a: Die Wiedervorlage**

| Kriterium | Begründung |
|---|---|
| A | Offene Aufgaben sind schneller erreichbar als in einer durchgehenden Chronik. |
| B | Der Status einer Herstellerfrage wird nicht mit einer vorliegenden Antwort verwechselt. |
| C | Arbeitsstatus statt Produktbild und Note ist die deutlich eigenständigere Gruppierung. |
| D | Die redaktionellen Abschnittslinien und ausgeschriebenen Befunde passen zur Grundgestaltung. |
| E | Wiederkehrende Handlungen sind leicht auffindbar; chronologischer Zugriff bleibt als Unteransicht erhalten. |
| F | Hier entsteht das stärkste Potenzial für wiederkehrende Nutzung und langfristig wertvolle persönliche Organisation. |

**Der Verlauf ist nicht das Archiv. Er ist die Wiedervorlage.**

Genau darin liegt ein Vorteil gegenüber einer gewöhnlichen Scanner-App. Eine ungeklärte Zutat wird zu einer bearbeitbaren Aufgabe und später zu einem nachvollziehbaren persönlichen Wissenseintrag.

Dabei braucht es ehrliche Zustände:

| Status | Wann zulässig? |
|---|---|
| Frage vorbereitet | Die App hat eine Frage formuliert. |
| Frage kopiert | Der Nutzer hat sie kopiert. |
| Warten auf Antwort | Der Nutzer hat ausdrücklich bestätigt, die Anfrage verschickt zu haben, oder ein entsprechender Versand wurde tatsächlich festgestellt. |
| Antwort eingetragen | Eine Antwort wurde manuell ergänzt. |
| Erledigt | Der Nutzer hat den Vorgang abgeschlossen. |

Das bloße Kopieren einer E-Mail darf niemals automatisch „Warten auf Antwort“ auslösen.

Bei einer vollständig lokalen App ist zudem keine automatische Beobachtung des E-Mail-Postfachs zu unterstellen.

### 6. Lexikon – Empfehlung **a: Das Nummernregister**

| Kriterium | Begründung |
|---|---|
| A | Eingabe einer Nummer oder eines Namens ist die unmittelbarste Hauptaufgabe. |
| B | Das Register trennt allgemeine Stoffinformationen von konkreten Produkturteilen. |
| C | Die systematische Nummernordnung ist dem Gegenstand angemessen und unabhängig von einer Produktsuche. |
| D | Die charakteristisch gesetzten E-Nummern können ein eigenes Erkennungsmerkmal werden. |
| E | Zwei Spalten für Nummer und Erklärung sind robust, solange der Erklärungstext umbrechen darf. |
| F | Ein tatsächlich kostenloses Offline-Werkzeug kann regelmäßige Nutzung erzeugen, ohne einen Kauf zu erzwingen. |

**Variante b würde ich nicht verwerfen.** Sie ist die richtige Folgeseite nach der Suche, aber der schwächere Einstieg in ein Nachschlagewerk.

Die Suche sollte mindestens die naheliegenden Schreibweisen als gleichwertig behandeln:

- `471`
- `E471`
- `E 471`
- `e-471`
- Stoffname und geläufige Bezeichnungen in den unterstützten Sprachen

Das ist eine Produktanforderung meinerseits, keine Behauptung über vorhandene Funktionen.

**Geschäftlich würde ich das Versprechen „gratis und offline“ unangetastet lassen.** Gerade eine ohne Anmeldung und ohne Bezahlschranke funktionierende E-Nummern-Suche ist ein glaubwürdiger Einstieg in die App. Ein Abo-Hinweis unmittelbar nach der ersten erfolgreichen Suche würde diesen Vorteil unnötig schwächen.

### 7. Profil – Empfehlung **a: Das Regelblatt**

| Kriterium | Begründung |
|---|---|
| A | Alle Ernährungsweisen sind unmittelbar auffindbar und Mehrfachauswahl ist verständlich. |
| B | Die lokale Speicherung und die Auswirkung der Strenge werden direkt erklärt. |
| C | Persönliche Prüfregeln statt Kontoverwaltung bilden das Hauptelement. |
| D | Weniger markant als b; das ist auf einer Einstellungsseite ein vertretbarer Nachteil. |
| E | Lange Bezeichnungen und zusätzliche Themen lassen sich in vertikalen Zeilen besser unterbringen. |
| F | Das Abo bleibt auffindbar, konkurriert aber nicht mit der Einrichtung des eigentlichen Produkts. |

**Ich würde den Begriff „Strenge“ nicht unkritisch übernehmen.** Er kann so wirken, als ordne die App religiöse Überzeugungen nach einer vom Hersteller festgelegten Rangfolge.

Besser:

| Weniger geeignet | Besser |
|---|---|
| Locker | Nur eindeutig erkennbare Konflikte hervorheben |
| Normal | Auch ungeklärte Zutaten hervorheben |
| Streng | Zusätzliche mögliche Konflikte hervorheben |
| Eigene religiöse Strenge | Meine Prüfregeln |

Die Auswahl darf beeinflussen, **was besonders hervorgehoben wird**, nicht, ob erkannte Risiken oder fehlende Informationen verschwiegen werden.

Die Regelvorschau aus b würde ich nach einer Änderung kontextbezogen anzeigen. Sie erklärt die Wirkung einer Einstellung wesentlich besser als ein abstrakter Schalter.

**Abo:** Im Profil gehören Angebote, Verwaltung und Wiederherstellung an einen auffindbaren, aber nicht dominanten Platz. Konkrete Preise oder Paketleistungen sind nicht vorgegeben; ich habe deshalb keine erfunden.

Aus dem Gedächtnis würde ich für die spätere Kaufansicht insbesondere auf verständliche Leistungsbeschreibung, tatsächlichen Preis, Abrechnungszeitraum, Verlängerungsbedingungen, Wiederherstellung sowie erreichbare Datenschutz- und Nutzungsbedingungen achten. Das ist keine aktuell überprüfte App-Store-Regelprüfung.

### Abschließende Auswahl und Gegenprüfung der Eigenständigkeit

Legende: **H** Hauptelement · **A** Anordnung · **D** Diagrammart beziehungsweise Bewertungsdarstellung · **K** Hauptknöpfe · **G** Gruppierung · **T** Bildschirmaufteilung.

| Bildschirm | Auswahl | Eigenständig gestaltete Aufbaupunkte | Aus der anderen Variante übernehmen |
|---|---|---|---|
| 1 Start | **a** | H, A, K, G, T | Echte letzte Prüfung für Wiederkehrer |
| 2 Kamera | **a** | H, A, K, G, T | Aufnahmebogen nach dem ersten Foto |
| 3 Ergebnis | **a** | H, A, D, K, G, T | Nummerierte Randverweise und sichtbare Frage |
| 4 Zutat | **b** | H, A, D, K, G, T | Kurze Begründung unmittelbar unter dem Stoffnamen |
| 5 Verlauf | **a** | H, A, D, K, G, T | Chronologisches Prüfjournal als Unteransicht |
| 6 Lexikon | **a** | H, A, K, G, T | Stoffblatt als Suchergebnis |
| 7 Profil | **a** | H, A, K, G, T | Beispielvorschau nach Regeländerung |

Die Tabelle benennt bewusst gestaltete Unterschiede zum übermittelten Referenzmuster. Sie ersetzt keinen visuellen Originalvergleich der nicht dokumentierten Marktführer-Bildschirme.

**Mein Gesamturteil:** Zutatenklar sollte aussehen wie ein präzises, persönliches Prüfwerkzeug – nicht wie eine freundlichere Lebensmittelbewertungs-App. Der wichtigste Wiedererkennungswert ist nicht der Blauton, sondern die sichtbare Verbindung zwischen **gelesenem Wort, belegbarer Erklärung und nächstem Handlungsschritt**.

Das ist zugleich die stärkste Produktpositionierung: nicht mehr Sicherheit versprechen, als eine Zutatenliste hergibt, sondern besser erklären, was tatsächlich bekannt ist und was noch geklärt werden muss.
