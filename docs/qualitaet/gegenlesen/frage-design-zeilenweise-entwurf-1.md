# Gegenlesen: frage-design-zeilenweise-entwurf-1

Stand: 2026-12-15 01:13 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-zeilenweise-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-zeilenweise-soll.md · geschätzte Kosten: 0.96 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil

### „Korrekturfahne“

**Inspiration:** Die Arbeitsfläche eines sorgfältigen Korrekturlesers: angeschnittene Schriftproben, kräftige Satzlinien, schmale Randvermerke und ein roter Stift für alles, was eine menschliche Entscheidung braucht.

| Bestandteil | Entscheidung |
|---|---|
| Hauptschrift | **Source Sans 3** (Google Fonts), 400/600/700, für Lesungen und Bedienung |
| Überschriftenschrift | **Barlow Condensed** (Google Fonts), 500/600/700, für Überschriften, Register und Zeilennummern |
| Grundfarbe | Kühles Mineralgrau, keine Papierimitation |
| Akzent | Zinnoberrot für Hauptaktionen, dunkles Petrol für Orientierung und geprüfte Lesungen |
| Konstruktion | Offene Satzflächen, kräftige Trennstriche, asymmetrische Spalten, kaum geschlossene Behälter |
| Markenzeichen 1 | **Zeilenprobe:** leicht geneigte Originalschrift auf einem angeschnittenen, mineralgrünen Streifen |
| Markenzeichen 2 | **Prüflineal:** ein Segment je Zeile, mit verständlicher Unterscheidung zwischen sicher, unsicher und unlesbar |
| Markenzeichen 3 | **Korrekturrand:** schmale Spalte für Zeilennummern, Fundstellen und offene Entscheidungen |
| Schriftgrößen | Lesung überwiegend 21–25 px, Bedienung 17–19 px, ergänzende Beschriftung 15–16 px |

```css
:root {
  --bg: #F2F5F3;
  --card: #FFFFFF;
  --ink: #182724;
  --sub: #52635F;
  --line: #ABC0B9;
  --hair: 1px solid var(--line);
  --ac: #B83225;
  --onac: #FFFFFF;
  --ac2: #075E55;
  --warn: #A6341D;
  --ok: #176B52;
  --tint: #DDEBE5;
  --radius: 4px;
  --rule: 3px solid var(--ink);
  --font: "Source Sans 3", sans-serif;
  --font-head: "Barlow Condensed", "Arial Narrow", sans-serif;
  --font-num: "Barlow Condensed", "Arial Narrow", sans-serif;
}
```

**Einordnung der Sicherheit:**

- **Sicher aus dem Auftrag:** Die drei Lesungsebenen, die sichtbaren Originalzeilen, die Prüfung unsicherer Wörter und die lokale Familienmappe sind die tragenden Unterschiede des Konzepts. Der tatsächliche Wettbewerbsvorsprung ist nicht belegt.
- **Aus dem Gedächtnis:** Beide Schriftfamilien sind bei Google Fonts erhältlich und unterstützen erweitertes Latein einschließlich der für die genannten Sprachen benötigten Zeichen. Vor Freigabe dennoch die konkret eingebundenen Schriftschnitte prüfen.
- **Entwurfsentscheidung:** Farben, Größen und Aufteilung sind meine Gestaltungsvorschläge, keine gemessenen Ergebnisse einer Untersuchung mit der Zielgruppe. Beide Schriften müssen für die Darstellung der HTML-Blöcke lokal bereitstehen; die Blöcke laden nichts nach.

**Drei bewusste Korrekturen am Soll:**

1. **Kein echter Sprachtausch bei automatischer Schrifterkennung.** Ein deutsches Kurrent-Foto wird durch Tauschen nicht zum englischen Original. Der verlangte Tausch bleibt sichtbar, ist vor der Erkennung aber inaktiv. Im Ergebnis darf er die Sprachansicht wechseln, niemals die Herkunft des Originals.
2. **Das Lineal zeigt die Einschätzung des Systems, nicht die tatsächliche Fehlerfreiheit.** Eine grüne Zeile kann einen unentdeckten Fehler enthalten. Deshalb keine erfundene Genauigkeitsprozentzahl.
3. **300 Seiten monatlich sind nicht unbegrenzt.** Die Grenze steht im Abo-Bereich ausdrücklich dabei. Auch die Zustimmung vor dem ersten Foto darf nicht zugunsten des Drei-Tipp-Ziels verschwinden.

## 2. Vierzehn Bildschirmvarianten

Die Beispiele verwenden zusammenhängende, für diesen Entwurf verfasste Musterinhalte; sie sind keine Transkriptionen nachgewiesener Archivstücke. Die Bildschirmflächen reservieren oben Platz für die iPhone-Systemanzeige und unten für die Bediengeste. Die HTML-Blöcke sind statische Ansichten, keine funktionierenden Bedienelemente.

### 1-a Die offene Lesung: Statt eines leeren Übersetzungsfelds steht die zuletzt gelesene Originalzeile mit Prüflineal und direktem Wiedereinstieg im Mittelpunkt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 22px 0">
    <div style="display:flex;align-items:baseline;justify-content:space-between;border-bottom:var(--rule);padding-bottom:9px">
      <b style="font:700 38px var(--font-head)">Zeilenweise</b>
      <span style="font-size:16px;color:var(--sub)">Meine Lesungen</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;height:49px;border-bottom:var(--hair);font-size:17px">
      <span>Kurrent · Deutsch</span><span style="color:var(--ac2)">⇄</span><b>Englisch ›</b>
    </div>
    <div style="margin-top:24px;display:flex;align-items:baseline;justify-content:space-between">
      <b style="font:600 19px var(--font-head);letter-spacing:1px;color:var(--ac2)">ZULETZT GELESEN</b>
      <span style="color:var(--sub);font-size:16px">Seite 1 von 2</span>
    </div>
    <div style="font:700 32px var(--font-head);margin:3px 0 15px">Feldpost aus Rendsburg</div>
    <div style="margin-left:-22px;padding:14px 12px 14px 22px;background:var(--tint);border-left:var(--rule);border-color:var(--ac2)">
      <i style="font:italic 23px var(--font);letter-spacing:.6px;display:block;transform:skewX(-8deg)">Liebe Mutter, wir ſind geſtern</i>
    </div>
    <div style="display:flex;align-items:baseline;margin-top:11px;gap:12px">
      <span style="font:600 19px var(--font-num);color:var(--ac2)">01</span>
      <span style="font-size:24px;line-height:1.22">Liebe Mutter, wir sind gestern</span>
    </div>
    <div style="margin-top:23px;display:flex;justify-content:space-between;font-size:16px">
      <b>Lesbarkeit dieser Seite</b><span style="color:var(--warn)">2 zu prüfen</span>
    </div>
    <div style="display:flex;gap:4px;height:13px;margin:9px 0">
      <span style="flex:1;background:var(--ok)"></span><span style="flex:1;background:var(--ok)"></span><span style="flex:1;background:var(--warn)"></span><span style="flex:1;background:var(--ok)"></span><span style="flex:1;background:var(--ok)"></span><span style="flex:1;background:var(--warn)"></span><span style="flex:1;background:var(--ok)"></span><span style="flex:1;background:var(--ok)"></span>
    </div>
    <div style="font-size:15px;color:var(--sub)">6 sicher · 2 unsicher · 0 unlesbar</div>
    <div style="display:flex;justify-content:space-between;align-items:center;background:var(--ac2);color:var(--onac);padding:13px 16px;margin-top:15px;border-radius:var(--radius);font-size:20px;font-weight:600">
      <span>Ab Zeile 3 weiterlesen</span><span>→</span>
    </div>
    <div style="display:flex;align-items:baseline;justify-content:space-between;margin-top:25px;border-bottom:var(--rule);padding-bottom:6px">
      <b style="font:600 25px var(--font-head)">Aus der Mappe</b><b style="color:var(--ac2)">Alle ›</b>
    </div>
    <div style="display:flex;justify-content:space-between;padding:12px 0;border-bottom:var(--hair);font-size:18px"><span>Taufe · Anna Weber</span><span style="color:var(--sub)">1843</span></div>
    <div style="display:flex;justify-content:space-between;padding:12px 0;font-size:18px"><span>Omas Pflaumenkuchen</span><span style="color:var(--sub)">1932</span></div>
  </div>
  <div style="position:absolute;bottom:108px;left:22px;right:22px;background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:15px 17px;display:flex;justify-content:space-between;font-size:21px;font-weight:700"><span>Neue Seite fotografieren</span><span>＋</span></div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:flex;align-items:center;justify-content:space-evenly;height:62px;padding-bottom:24px;border-top:var(--hair);background:var(--card);font:500 17px var(--font-head)"><b style="color:var(--ac)">Lesen</b><span>Mappe</span><b style="padding:11px 8px;background:var(--ac);color:var(--onac);border-radius:var(--radius)">Fotografieren</b><span>Wörterbuch</span><span>Ich</span></nav>
</div>
```

### 1-b Das Lesepult: Ein senkrechtes Prüflineal verbindet Originalproben und Lesungen zu einer kleinen Dokumentseite statt zu zwei Übersetzerfeldern.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 21px 0">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <b style="font:700 36px var(--font-head)">Lesen</b><span style="font-size:16px;color:var(--sub)">Deutsch ⇄ Englisch ›</span>
    </div>
    <div style="margin:15px 0 23px;padding:17px 16px;background:var(--ac);color:var(--onac);display:flex;justify-content:space-between;align-items:center;border-radius:var(--radius)">
      <b style="font-size:21px">Seite fotografieren</b><span style="font-size:26px">＋</span>
    </div>
    <div style="border-top:var(--rule);padding-top:10px;display:flex;justify-content:space-between;align-items:baseline">
      <span style="font:600 19px var(--font-head);color:var(--ac2);letter-spacing:1px">OFFENE LESUNG</span>
      <span style="font-size:16px;color:var(--sub)">Rezeptheft · 1932</span>
    </div>
    <div style="font:700 33px var(--font-head);margin:4px 0 15px">Pflaumenkuchen</div>
    <div style="display:flex;gap:15px">
      <div style="width:26px;display:flex;flex-direction:column;gap:5px;align-items:flex-start;font:600 16px var(--font-num)">
        <span style="border-left:var(--rule);border-color:var(--ok);padding-left:6px;flex:1">01</span>
        <span style="border-left:var(--rule);border-color:var(--ok);padding-left:6px;flex:1">02</span>
        <span style="border-left:var(--rule);border-color:var(--warn);padding-left:6px;flex:1;color:var(--warn)">03</span>
        <span style="border-left:var(--rule);border-color:var(--ok);padding-left:6px;flex:1">04</span>
        <span style="border-left:var(--rule);border-color:var(--line);padding-left:6px;flex:1">05</span>
        <span style="border-left:var(--rule);border-color:var(--ok);padding-left:6px;flex:1">06</span>
      </div>
      <div style="flex:1">
        <i style="display:block;background:var(--tint);padding:10px 9px;font-size:21px;letter-spacing:.5px">Ein Pfund Mehl nehme man</i>
        <div style="font-size:23px;line-height:1.2;padding:9px 0 16px">Ein Pfund Mehl nehme man</div>
        <i style="display:block;background:var(--tint);padding:10px 9px;font-size:21px;letter-spacing:.5px">und ein halbes Loth Zimmt.</i>
        <div style="font-size:23px;line-height:1.2;padding-top:9px">und ein halbes <u style="color:var(--warn)">Lot?</u> Zimt.</div>
      </div>
    </div>
    <div style="margin-top:15px;font-size:16px;color:var(--sub)">4 sicher · 1 unsicher · 1 unlesbar</div>
    <div style="padding:14px 0;display:flex;justify-content:space-between;color:var(--ac2);font-size:21px;font-weight:700;border-bottom:var(--rule)"><span>Im Rezept weiterlesen</span><span>→</span></div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin:21px 0 7px"><b style="font:600 26px var(--font-head)">Weitere Dokumente</b><span style="color:var(--ac2);font-weight:600">Mappe ›</span></div>
    <div style="border-top:var(--hair);padding:11px 0;display:flex;justify-content:space-between;font-size:18px"><b>Feldpost aus Rendsburg</b><span>1916</span></div>
    <div style="border-top:var(--hair);padding:11px 0;display:flex;justify-content:space-between;font-size:18px"><span>Taufe · Anna Weber</span><span>1843</span></div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:flex;align-items:center;justify-content:space-evenly;height:62px;padding-bottom:24px;border-top:var(--hair);background:var(--card);font:500 17px var(--font-head)"><b style="color:var(--ac)">Lesen</b><span>Mappe</span><b style="padding:11px 8px;background:var(--ac);color:var(--onac);border-radius:var(--radius)">Fotografieren</b><span>Wörterbuch</span><span>Ich</span></nav>
</div>
```

### 2-a Der Aufnahmetisch: Ein fester Dokumentrahmen und die ausdrückliche Freigabe der Fotoauswertung ersetzen die Live-Übersetzung über dem Kamerabild.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:47px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline"><b style="font:700 32px var(--font-head)">Seite aufnehmen</b><span style="font-size:17px;color:var(--ac2)">Abbrechen</span></div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:12px;padding:10px 0;border-top:var(--rule);border-bottom:var(--hair)">
      <div><div style="font-size:15px;color:var(--sub)">Schrift und Sprache</div><b style="font-size:18px">Automatisch</b></div>
      <span style="font-size:22px;color:var(--sub)">⇄</span>
      <div><div style="font-size:15px;color:var(--sub)">Übersetzen in</div><b style="font-size:18px;color:var(--ac2)">Englisch ›</b></div>
    </div>
  </div>
  <div style="margin-top:15px;height:305px;background:var(--ink);position:relative;overflow:hidden">
    <div style="position:absolute;inset:25px 71px 26px;background:var(--bg);padding:22px 14px;transform:rotate(-2deg);color:var(--sub)">
      <i style="display:block;text-align:right;font-size:15px;margin-bottom:15px">Rendsburg, 1916</i>
      <i style="display:block;font-size:18px;line-height:1.7;letter-spacing:.4px">Liebe Mutter,<br>wir ſind geſtern in<br>Rendsburg angekommen.<br>Der Hufner gab uns<br>Brod und Milch.<br>Dein Wilhelm</i>
    </div>
    <div style="position:absolute;inset:13px 58px;border:var(--rule);border-color:var(--tint)"></div>
    <div style="position:absolute;left:12px;bottom:12px;writing-mode:vertical-rl;transform:rotate(180deg);font:600 16px var(--font-head);letter-spacing:1px;color:var(--onac)">SEITE 1 VON 4</div>
  </div>
  <div style="padding:12px 20px 0">
    <div style="font-size:18px;font-weight:600">Alle vier Seitenränder ins Bild nehmen.</div>
    <div style="font-size:16px;color:var(--sub);margin-top:4px">Bis zu vier Fotos zu einem Brief verbinden.</div>
    <div style="border-top:var(--rule);margin-top:14px;padding-top:10px">
      <b style="font-size:18px">Vor dem ersten Foto</b>
      <div style="font-size:16px;line-height:1.3;margin-top:4px">Zur KI-Auswertung werden Seitenfoto und Zielsprache übertragen. Deine Mappe bleibt auf diesem iPhone.</div>
      <div style="font-size:16px;color:var(--ac2);font-weight:600;margin-top:7px">Empfänger und Datenschutz ansehen ›</div>
    </div>
    <div style="margin-top:13px;padding:14px 12px;background:var(--ac);color:var(--onac);font-size:19px;font-weight:700;border-radius:var(--radius);text-align:center">Zustimmen und Kamera freigeben</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:flex;align-items:center;justify-content:space-evenly;height:62px;padding-bottom:24px;border-top:var(--hair);background:var(--card);font:500 17px var(--font-head)"><span>Lesen</span><span>Mappe</span><b style="padding:11px 8px;background:var(--ac);color:var(--onac);border-radius:var(--radius)">Fotografieren</b><span>Wörterbuch</span><span>Ich</span></nav>
</div>
```

### 2-b Der Seitenstreifen: Eine seitliche Kontaktleiste ordnet bis zu vier aufgenommene Seiten vor der gemeinsamen Auswertung statt eine Übersetzung live einzublenden.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:47px 19px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:700 32px var(--font-head)">Ein Brief · 2 Seiten</b>
      <span style="color:var(--ac2);font-size:17px">Fertig</span>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;border-top:var(--rule);margin-top:11px;padding:11px 0 14px">
      <div><span style="font-size:15px;color:var(--sub)">Schrift und Sprache</span><br><b style="font-size:18px">Automatisch</b></div>
      <span style="font-size:21px;color:var(--sub)">⇄</span>
      <div><span style="font-size:15px;color:var(--sub)">Zielsprache</span><br><b style="font-size:18px;color:var(--ac2)">Englisch ›</b></div>
    </div>
  </div>
  <div style="margin:0 19px;display:flex;gap:10px;height:348px">
    <div style="position:relative;flex:1;background:var(--ink);overflow:hidden">
      <div style="position:absolute;left:16px;right:16px;top:20px;bottom:20px;background:var(--bg);padding:21px 12px;transform:rotate(1deg)">
        <i style="font-size:18px;line-height:1.75;letter-spacing:.3px;color:var(--sub)">Schreibe mir doch bald,<br>wie es Euch allen geht.<br>Hier iſt es recht kühl.<br>Grüße auch Vater und<br>die kleinen Geſchwiſter<br>von mir.<br><br>Dein Wilhelm</i>
      </div>
      <div style="position:absolute;inset:10px;border:var(--hair);border-color:var(--tint)"></div>
    </div>
    <div style="width:66px;display:flex;flex-direction:column;gap:8px">
      <div style="height:81px;background:var(--card);border:var(--hair);padding:5px;box-sizing:border-box">
        <b style="font:600 18px var(--font-num)">01</b>
        <i style="display:block;font-size:10px;line-height:1.3;color:var(--sub)">Liebe Mutter,<br>wir ſind geſtern<br>in Rendsburg<br>angekommen.</i>
      </div>
      <div style="height:81px;background:var(--tint);border:var(--rule);border-color:var(--ac2);padding:4px;box-sizing:border-box">
        <b style="font:700 18px var(--font-num);color:var(--ac2)">02</b>
        <i style="display:block;font-size:10px;line-height:1.3">Schreibe mir<br>doch bald,<br>wie es Euch<br>allen geht.</i>
      </div>
      <div style="height:81px;border:var(--hair);display:flex;align-items:center;justify-content:center;color:var(--ac2);font:600 21px var(--font-num)">＋ 03</div>
      <div style="height:81px;border:var(--hair);display:flex;align-items:center;justify-content:center;color:var(--sub);font:500 19px var(--font-num)">04</div>
    </div>
  </div>
  <div style="padding:0 19px">
    <div style="display:flex;justify-content:space-between;align-items:center;padding:13px 0;border-bottom:var(--hair);font-size:17px">
      <b>Seite 2 von 2</b><span style="color:var(--ac2)">Neu aufnehmen</span>
    </div>
    <div style="padding:14px 0;font-size:18px"><b style="color:var(--ac2)">✓</b> Als einen Brief verbinden</div>
    <div style="display:flex;gap:9px">
      <div style="flex:1;padding:15px 8px;border:var(--hair);border-color:var(--ac2);color:var(--ac2);font-weight:700;font-size:17px;text-align:center;border-radius:var(--radius)">＋ Weiteres Foto</div>
      <div style="flex:1;padding:15px 8px;background:var(--ac);color:var(--onac);font-weight:700;font-size:19px;text-align:center;border-radius:var(--radius)">Lesen →</div>
    </div>
    <div style="margin-top:12px;color:var(--sub);font-size:16px;line-height:1.3">Erst mit „Lesen“ werden beide Fotos zur Auswertung gesendet.</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:flex;align-items:center;justify-content:space-evenly;height:62px;padding-bottom:24px;border-top:var(--hair);background:var(--card);font:500 17px var(--font-head)"><span>Lesen</span><span>Mappe</span><b style="padding:11px 8px;background:var(--ac);color:var(--onac);border-radius:var(--radius)">Fotografieren</b><span>Wörterbuch</span><span>Ich</span></nav>
</div>
```

### 3-a Die Lesefahne: Wiederkehrende Originalstreifen mit drei unmittelbar zugeordneten Textebenen ersetzen das einzelne große Übersetzungsergebnis.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:46px 19px 0">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <span style="color:var(--ac2);font-size:18px">‹ Lesen</span>
      <b style="font:600 23px var(--font-head)">Feldpost · 1916</b>
      <span style="font-size:16px;color:var(--ac2)">Merken</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;border-bottom:var(--rule);padding:13px 0;font-size:18px"><b>Kurrent · Deutsch</b><span style="color:var(--ac2)">⇄</span><b style="color:var(--ac2)">Englisch ›</b></div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:12px 0;font-size:17px;font-weight:600;color:var(--ac2)">
      <span>✓ Original</span><span>✓ Heute</span><span>✓ Übersetzung</span>
    </div>
  </div>
  <div style="margin:0 19px;border-top:var(--hair)">
    <div style="display:flex;gap:9px;margin-top:13px">
      <div style="width:26px;font:600 21px var(--font-num);color:var(--ac2)">03</div>
      <div style="flex:1">
        <i style="display:block;background:var(--tint);font-size:22px;line-height:1.3;padding:10px 8px;letter-spacing:.4px">Der Hufner gab uns Brod.</i>
        <div style="margin:8px 0 3px;font-size:15px;color:var(--sub)">Original-Abschrift</div>
        <div style="font-size:22px;line-height:1.2">Der <u style="color:var(--warn);font-weight:600">Hufner?</u> gab uns Brod.</div>
        <div style="margin:6px 0 3px;font-size:15px;color:var(--sub)">Heutige Schreibweise</div>
        <div style="font-size:22px;line-height:1.2">Der <u style="color:var(--warn)">Hufner?</u> gab uns Brot.</div>
        <div style="margin:6px 0 3px;font-size:15px;color:var(--sub)">Englisch</div>
        <div style="font-size:22px;line-height:1.2;color:var(--ac2)">The <u style="color:var(--warn)">farmer?</u> gave us bread.</div>
        <div style="margin-top:9px;font-size:17px;color:var(--warn);font-weight:600">Hufner oder Hüfner? Prüfen ›</div>
      </div>
    </div>
    <div style="display:flex;gap:9px;border-top:var(--hair);margin-top:15px;padding-top:13px">
      <div style="width:26px;font:600 21px var(--font-num);color:var(--ac2)">04</div>
      <div style="flex:1">
        <i style="display:block;background:var(--tint);font-size:22px;padding:10px 8px">und friſche Milch.</i>
        <div style="font-size:20px;margin:8px 0 4px"><span style="font-size:15px;color:var(--sub)">Original</span>　und friſche Milch.</div>
        <div style="font-size:20px;margin-bottom:4px"><span style="font-size:15px;color:var(--sub)">Heute</span>　und frische Milch.</div>
        <div style="font-size:20px;color:var(--ac2)"><span style="font-size:15px;color:var(--sub)">Englisch</span>　and fresh milk.</div>
      </div>
    </div>
  </div>
  <div style="position:absolute;left:19px;right:19px;bottom:103px;border-top:var(--rule);padding-top:11px">
    <div style="display:flex;justify-content:space-between;font-size:18px;font-weight:600;color:var(--ac2)"><span>Vorlesen</span><span>Kopieren</span><span>Teilen ›</span></div>
    <div style="display:flex;justify-content:space-between;font-size:15px;color:var(--sub);margin-top:6px"><span>Seite 1 von 2 · Zeilen 3–4</span><span>Text oder PDF</span></div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:flex;align-items:center;justify-content:space-evenly;height:62px;padding-bottom:24px;border-top:var(--hair);background:var(--card);font:500 17px var(--font-head)"><b style="color:var(--ac)">Lesen</b><span>Mappe</span><b style="padding:11px 8px;background:var(--ac);color:var(--onac);border-radius:var(--radius)">Fotografieren</b><span>Wörterbuch</span><span>Ich</span></nav>
</div>
```

### 3-b Die Zeilenlupe: Eine einzige vergrößerte Zeile mit eigener Navigation und aufklappbaren Lesungsebenen ersetzt den fortlaufenden Übersetzer.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:46px 21px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline"><span style="font-size:18px;color:var(--ac2)">‹ Taufe · 1843</span><b style="font-size:17px;color:var(--ac2)">In Mappe merken</b></div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:14px;padding:10px 0;border-top:var(--rule);border-bottom:var(--hair);font-size:18px"><b>Handschrift · Latein</b><span style="color:var(--sub)">⇄</span><b style="color:var(--ac2)">Deutsch ›</b></div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:14px 0">
      <span style="font-size:18px;color:var(--ac2)">‹ Zurück</span>
      <b style="font:600 25px var(--font-num)">Zeile 2 / 7</b>
      <span style="font-size:18px;color:var(--ac2)">Weiter ›</span>
    </div>
  </div>
  <div style="padding:20px 21px 22px;background:var(--tint);border-top:var(--rule);border-color:var(--ac2)">
    <div style="font-size:15px;font-weight:600;color:var(--ac2);margin-bottom:10px">BILDAUSSCHNITT · VERGRÖSSERN ›</div>
    <i style="display:block;font:italic 29px var(--font);line-height:1.35;letter-spacing:.5px;transform:skewX(-6deg)">Die XII Maii baptizata<br>est Anna Weber.</i>
  </div>
  <div style="padding:0 21px">
    <div style="padding:14px 0;border-bottom:var(--hair)">
      <div style="display:flex;justify-content:space-between;font-size:16px;color:var(--sub)"><b>Original-Abschrift</b><span>Ausblenden −</span></div>
      <div style="font-size:23px;line-height:1.23;margin-top:5px">Die XII Maii baptizata est Anna Weber.</div>
    </div>
    <div style="padding:13px 0;border-bottom:var(--hair)">
      <div style="display:flex;justify-content:space-between;font-size:16px;color:var(--sub)"><b>Heute · aufgelöst</b><span>Ausblenden −</span></div>
      <div style="font-size:22px;line-height:1.23;margin-top:5px">Die 12 Maii baptizata est Anna Weber.</div>
    </div>
    <div style="padding:13px 0;border-bottom:var(--rule)">
      <div style="display:flex;justify-content:space-between;font-size:16px;color:var(--ac2)"><b>Deutsch</b><span>Ausblenden −</span></div>
      <div style="font-size:25px;font-weight:600;color:var(--ac2);line-height:1.2;margin-top:5px">Am 12. Mai wurde Anna Weber getauft.</div>
    </div>
    <div style="margin-top:13px;font-size:17px;color:var(--ac2);font-weight:600">Name und Taufdatum prüfen ›</div>
  </div>
  <div style="position:absolute;bottom:105px;left:21px;right:21px;display:flex;align-items:center;justify-content:space-between;font-size:17px">
    <b style="padding:12px 14px;background:var(--ac2);color:var(--onac);border-radius:var(--radius)">Vorlesen</b><b>Kopieren</b><b>Text / PDF ›</b>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:flex;align-items:center;justify-content:space-evenly;height:62px;padding-bottom:24px;border-top:var(--hair);background:var(--card);font:500 17px var(--font-head)"><b style="color:var(--ac)">Lesen</b><span>Mappe</span><b style="padding:11px 8px;background:var(--ac);color:var(--onac);border-radius:var(--radius)">Fotografieren</b><span>Wörterbuch</span><span>Ich</span></nav>
</div>
```

### 4-a Der Wortbeleg: Der vergrößerte Schriftbefund und zwei ausdrücklich unsichere Lesarten stehen vor jeder Erklärung oder Übersetzung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:47px 22px 0">
    <div style="display:flex;justify-content:space-between;font-size:17px;color:var(--ac2)"><span>‹ Zur Lesung</span><span>Seite 1 · Zeile 3</span></div>
    <div style="font:700 36px var(--font-head);margin:14px 0 10px">Welches Wort steht hier?</div>
    <div style="border-top:var(--rule);padding-top:10px;font-size:16px;color:var(--sub)">Originalausschnitt · vergrößert</div>
  </div>
  <div style="position:relative;background:var(--tint);margin:10px 0 0;padding:25px 0 26px;overflow:hidden;white-space:nowrap">
    <i style="display:block;margin-left:-12px;font:italic 46px var(--font);transform:skewX(-9deg);letter-spacing:2px;color:var(--sub)">Der <b style="font-weight:600;color:var(--ink);border-bottom:var(--rule);border-color:var(--warn)">Hufner</b> gab uns</i>
  </div>
  <div style="padding:0 22px">
    <div style="font-size:19px;line-height:1.35;margin-top:13px">„Der <u style="color:var(--warn)">Hufner?</u> gab uns Brod.“</div>
    <div style="margin-top:19px;display:flex;align-items:baseline;justify-content:space-between;border-bottom:var(--rule);padding-bottom:6px">
      <b style="font:600 25px var(--font-head)">Zwei Lesarten</b><span style="font-size:16px;color:var(--warn)">Noch offen</span>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;padding:13px 0;border-bottom:var(--hair)">
      <div><b style="font-size:25px">Hufner</b><div style="font-size:16px;color:var(--sub)">Eher wahrscheinlich</div></div>
      <b style="font-size:17px;color:var(--ac2)">Übernehmen ›</b>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;padding:13px 0;border-bottom:var(--hair)">
      <div><b style="font-size:25px">Hüfner</b><div style="font-size:16px;color:var(--sub)">Auch möglich</div></div>
      <b style="font-size:17px;color:var(--ac2)">Übernehmen ›</b>
    </div>
    <div style="margin-top:17px;border-left:var(--rule);border-color:var(--ac2);padding-left:13px">
      <b style="font:600 23px var(--font-head)">Was bedeutet „Hufner“?</b>
      <div style="font-size:18px;line-height:1.3;margin:5px 0">Ein Bauer, der eine Hufe Land bewirtschaftete. Auch „Hüfner“ ist regional gebräuchlich.</div>
      <b style="color:var(--ac2);font-size:16px">Im Wörterbuch nachlesen ›</b>
    </div>
  </div>
  <div style="position:absolute;left:22px;right:22px;bottom:105px;display:flex;align-items:center;justify-content:space-between;border-top:var(--rule);padding-top:13px;font-size:17px;font-weight:600"><span style="color:var(--ac2)">Selbst eintragen</span><span style="color:var(--warn)">Offen lassen</span></div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:flex;align-items:center;justify-content:space-evenly;height:62px;padding-bottom:24px;border-top:var(--hair);background:var(--card);font:500 17px var(--font-head)"><b style="color:var(--ac)">Lesen</b><span>Mappe</span><b style="padding:11px 8px;background:var(--ac);color:var(--onac);border-radius:var(--radius)">Fotografieren</b><span>Wörterbuch</span><span>Ich</span></nav>
</div>
```

### 4-b Die Randprüfung: Eine nummerierte Belegstelle mit Buchstabenvergleich und getrenntem Bestätigungsschritt ersetzt das gewöhnliche Übersetzungs-Wortfenster.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:47px 21px 0">
    <div style="display:flex;align-items:baseline;justify-content:space-between"><span style="font-size:18px;color:var(--ac2)">‹ Feldpost</span><b style="font-size:16px;color:var(--warn)">1 von 2 offenen Wörtern</b></div>
    <div style="display:flex;gap:16px;align-items:baseline;margin-top:16px;padding-bottom:10px;border-bottom:var(--rule)">
      <span style="font:600 37px var(--font-num);color:var(--ac2)">03</span><b style="font:700 33px var(--font-head)">Lesart prüfen</b>
    </div>
    <i style="display:block;margin:13px 0 8px;background:var(--tint);padding:11px;font-size:22px">Der <u style="color:var(--warn)">Hufner</u> gab uns Brod.</i>
    <div style="display:flex;gap:13px;margin-top:12px">
      <div style="width:38px;writing-mode:vertical-rl;transform:rotate(180deg);font:600 17px var(--font-head);letter-spacing:1px;color:var(--sub);text-align:center">ORIGINALWORT</div>
      <div style="flex:1;background:var(--card);border-top:var(--hair);border-bottom:var(--hair);padding:19px 10px">
        <i style="display:block;font:italic 60px var(--font);transform:skewX(-9deg);letter-spacing:3px">Hufner</i>
      </div>
    </div>
    <div style="font-size:17px;line-height:1.3;color:var(--sub);margin-top:10px">Sind über dem zweiten Buchstaben zwei Punkte zu erkennen?</div>
    <div style="margin-top:19px;border-top:var(--rule)">
      <div style="display:flex;justify-content:space-between;align-items:center;background:var(--tint);padding:12px 10px;border-left:var(--rule);border-color:var(--ac2)">
        <b style="font-size:25px">H<span style="color:var(--ac2)">u</span>fner</b><span style="font-size:16px;color:var(--ac2)">Eher wahrscheinlich</span>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;padding:12px 13px;border-bottom:var(--hair)">
        <b style="font-size:25px">H<span style="color:var(--warn)">ü</span>fner</b><span style="font-size:16px;color:var(--sub)">Weniger sicher</span>
      </div>
    </div>
    <div style="margin-top:13px;font-size:18px;line-height:1.35"><b>Beide Formen:</b> Bauer mit einer Hufe Land. Die Schreibweise konnte regional variieren.</div>
    <div style="display:flex;justify-content:space-between;color:var(--ac2);font-size:17px;font-weight:600;margin-top:13px"><span>Begriff ansehen ›</span><span>Eigene Lesart ›</span></div>
  </div>
  <div style="position:absolute;bottom:104px;left:21px;right:21px;display:flex;align-items:center;justify-content:space-between">
    <b style="font-size:17px;color:var(--warn)">Offen lassen</b>
    <b style="font-size:18px;background:var(--ac2);color:var(--onac);padding:14px 12px;border-radius:var(--radius)">Hufner bestätigen</b>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:flex;align-items:center;justify-content:space-evenly;height:62px;padding-bottom:24px;border-top:var(--hair);background:var(--card);font:500 17px var(--font-head)"><b style="color:var(--ac)">Lesen</b><span>Mappe</span><b style="padding:11px 8px;background:var(--ac);color:var(--onac);border-radius:var(--radius)">Fotografieren</b><span>Wörterbuch</span><span>Ich</span></nav>
</div>
```

### 5-a Das Personenregister: Eine alphabetische Familienmappe verbindet Dokumente und belegte Lebensereignisse statt lediglich gespeicherte Übersetzungen aufzulisten.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:47px 21px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline;border-bottom:var(--rule);padding-bottom:9px">
      <b style="font:700 37px var(--font-head)">Meine Mappe</b><span style="font-size:17px;color:var(--ac2)">Bearbeiten</span>
    </div>
    <div style="padding:12px 0;font-size:18px;color:var(--sub);border-bottom:var(--hair)">Person oder Dokument suchen …</div>
    <div style="display:flex;gap:24px;align-items:center;padding:15px 0 10px;font-size:18px">
      <b style="color:var(--ac2);border-bottom:var(--rule);border-color:var(--ac2);padding-bottom:5px">Personen</b>
      <span>Dokumente</span><span>Daten</span>
    </div>
    <div style="display:flex;gap:15px;margin-top:11px">
      <div style="width:27px;font:700 40px var(--font-head);color:var(--ac2)">W</div>
      <div style="flex:1">
        <div style="display:flex;justify-content:space-between;align-items:baseline">
          <b style="font-size:25px">Anna Weber</b><span style="font-size:16px;color:var(--sub)">2 Belege</span>
        </div>
        <div style="font-size:16px;color:var(--sub);margin-top:2px">Kirchenbuch · 1843</div>
        <i style="display:block;background:var(--tint);padding:11px 8px;font-size:20px;margin-top:11px">baptizata est Anna Weber.</i>
        <div style="margin-top:13px;display:flex;align-items:baseline;justify-content:space-between"><b style="font:600 23px var(--font-head)">Namen &amp; Daten</b><span style="color:var(--ac2);font-weight:600">Kopieren</span></div>
        <div style="margin-top:6px;border-top:var(--hair);padding:9px 0;display:flex;justify-content:space-between;font-size:17px"><span>Geburt</span><span style="color:var(--warn)">10. Mai 1843?</span></div>
        <div style="border-top:var(--hair);padding:9px 0;display:flex;justify-content:space-between;font-size:17px"><span>Taufe</span><b>12. Mai 1843</b></div>
        <div style="font-size:16px;color:var(--warn);margin:4px 0 12px">Geburtsdatum am Original prüfen ›</div>
        <div style="border-top:var(--rule);padding-top:10px;font-size:18px">
          <div style="display:flex;justify-content:space-between"><b>Taufeintrag</b><span style="color:var(--ac2)">Seite 1 ›</span></div>
          <div style="display:flex;justify-content:space-between;margin-top:11px"><span>Heiratsurkunde</span><span style="color:var(--ac2)">1866 ›</span></div>
        </div>
        <div style="border-top:var(--hair);padding-top:13px;margin-top:17px;display:flex;justify-content:space-between;align-items:baseline"><b style="font-size:22px">Wilhelm Weber</b><span style="color:var(--ac2)">1 Brief ›</span></div>
        <div style="font-size:17px;color:var(--sub);margin-top:5px">Feldpost · Rendsburg · 1916</div>
      </div>
    </div>
  </div>
  <div style="position:absolute;bottom:106px;left:21px;right:21px;border-top:var(--rule);padding-top:12px;display:flex;justify-content:space-between;font-size:18px"><b>Ohne Zuordnung</b><span style="color:var(--ac2)">Rezeptheft ›</span></div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:flex;align-items:center;justify-content:space-evenly;height:62px;padding-bottom:24px;border-top:var(--hair);background:var(--card);font:500 17px var(--font-head)"><span>Lesen</span><b style="color:var(--ac)">Mappe</b><b style="padding:11px 8px;background:var(--ac);color:var(--onac);border-radius:var(--radius)">Fotografieren</b><span>Wörterbuch</span><span>Ich</span></nav>
</div>
```

### 5-b Die Familienchronik: Eine chronologische Belegliste mit Jahresrand, Personenfilter und gesondertem Dokumentbestand bildet das Zentrum statt einer Favoritensammlung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:47px 21px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline"><b style="font:700 37px var(--font-head)">Familienmappe</b><span style="color:var(--ac2);font-size:17px">Suchen</span></div>
    <div style="border-top:var(--rule);margin-top:12px;display:flex;justify-content:space-between;padding:13px 0;border-bottom:var(--hair);font-size:18px">
      <b style="color:var(--ac2)">Alle Personen ›</b><span>Nach Datum ›</span>
    </div>
    <div style="display:flex;align-items:baseline;justify-content:space-between;margin:20px 0 12px">
      <b style="font:600 27px var(--font-head)">Namen &amp; Daten</b><b style="font-size:16px;color:var(--ac2)">Liste kopieren</b>
    </div>
    <div style="display:flex;gap:13px">
      <div style="width:55px;font:600 25px var(--font-num);color:var(--ac2)">1843</div>
      <div style="flex:1;border-left:var(--rule);border-color:var(--ac2);padding-left:13px">
        <b style="font-size:21px">Anna Weber</b>
        <div style="font-size:18px;margin-top:5px;color:var(--warn)">10. Mai? · Geburt</div>
        <div style="font-size:18px;margin-top:4px">12. Mai · Taufe</div>
        <div style="font-size:16px;color:var(--ac2);margin-top:7px;font-weight:600">Kirchenbuch · Zeilen 1–2 ›</div>
        <i style="display:block;background:var(--tint);padding:9px;margin:9px 0 17px;font-size:18px">Die XII Maii baptizata est …</i>
      </div>
    </div>
    <div style="display:flex;gap:13px;margin-top:6px">
      <div style="width:55px;font:600 25px var(--font-num);color:var(--ac2)">1866</div>
      <div style="flex:1;border-left:var(--rule);border-color:var(--ac2);padding:0 0 15px 13px">
        <b style="font-size:21px">Anna Weber</b>
        <div style="font-size:18px;margin-top:4px">8. Juni · Hochzeit</div>
        <div style="font-size:16px;color:var(--ac2);margin-top:6px">Heiratsurkunde · Seite 1 ›</div>
      </div>
    </div>
    <div style="display:flex;gap:13px;margin-top:6px">
      <div style="width:55px;font:600 25px var(--font-num);color:var(--ac2)">1916</div>
      <div style="flex:1;border-left:var(--rule);border-color:var(--line);padding:0 0 12px 13px">
        <b style="font-size:21px">Wilhelm Weber</b>
        <div style="font-size:18px;margin-top:4px">Feldpost aus Rendsburg</div>
        <div style="font-size:16px;color:var(--sub);margin-top:5px">Brief · 2 Seiten ›</div>
      </div>
    </div>
    <div style="border-top:var(--rule);margin-top:19px;padding-top:10px;display:flex;justify-content:space-between;align-items:baseline"><b style="font:600 24px var(--font-head)">Dokumente</b><span style="color:var(--ac2)">Alle ansehen ›</span></div>
    <div style="font-size:17px;margin-top:10px;display:flex;justify-content:space-between"><span>Briefe und Urkunden</span><span>3</span></div>
    <div style="font-size:17px;margin-top:9px;display:flex;justify-content:space-between"><span>Rezeptheft · ohne Person</span><span>1</span></div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:flex;align-items:center;justify-content:space-evenly;height:62px;padding-bottom:24px;border-top:var(--hair);background:var(--card);font:500 17px var(--font-head)"><span>Lesen</span><b style="color:var(--ac)">Mappe</b><b style="padding:11px 8px;background:var(--ac);color:var(--onac);border-radius:var(--radius)">Fotografieren</b><span>Wörterbuch</span><span>Ich</span></nav>
</div>
```

### 6-a Das aufgeschlagene Register: Ein alphabetisches Fachwörterbuch mit eingebettetem Begriffsartikel und Kategorienrand ersetzt die freie Übersetzungseingabe.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:47px 21px 0">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <b style="font:700 36px var(--font-head)">Wörterbuch</b><span style="font-size:16px;color:var(--ac2)">Offline verfügbar</span>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:14px;padding:12px 13px;border:var(--hair);background:var(--card);border-radius:var(--radius)">
      <span style="font-size:21px">Hufner</span><span style="font-size:20px;color:var(--sub)">×</span>
    </div>
    <div style="margin-top:16px;border-top:var(--rule);padding-top:11px">
      <div style="display:flex;align-items:baseline;justify-content:space-between">
        <span style="font:600 19px var(--font-head);letter-spacing:.8px;color:var(--ac2)">BERUFE UND STÄNDE</span>
        <span style="font-size:16px;color:var(--sub)">H</span>
      </div>
      <div style="margin-top:8px;display:flex;gap:14px">
        <div style="width:32px;display:flex;flex-direction:column;gap:13px;font:600 19px var(--font-head);color:var(--sub);border-right:var(--hair)">
          <span>F</span><span>G</span><b style="color:var(--ac);font-size:25px">H</b><span>I</span><span>J</span><span>K</span>
        </div>
        <div style="flex:1">
          <div style="font:700 37px var(--font-head)">Hufner</div>
          <div style="font-size:17px;color:var(--sub)">auch: Hüfner · Hübner</div>
          <div style="font-size:21px;line-height:1.32;margin-top:10px">Ein Bauer, der eine Hufe Land bewirtschaftete.</div>
          <div style="font-size:18px;line-height:1.35;margin-top:9px">Die Größe einer Hufe war je nach Ort und Zeit verschieden.</div>
          <div style="font-size:17px;color:var(--ac2);margin-top:11px;font-weight:600">Siehe auch: Hufe ›</div>
        </div>
      </div>
    </div>
    <div style="margin-top:16px;background:var(--tint);padding:12px 13px;border-left:var(--rule);border-color:var(--ac2)">
      <b style="font-size:16px;color:var(--ac2)">Fundstelle in deiner Mappe</b>
      <i style="display:block;font-size:20px;margin:5px 0">„Der Hufner gab uns Brod.“</i>
      <span style="font-size:16px;color:var(--sub)">Feldpost 1916 · Zeile 3 ›</span>
    </div>
    <div style="margin-top:19px;border-top:var(--rule);padding-top:8px;font:600 24px var(--font-head)">Nach Themen stöbern</div>
    <div style="display:flex;justify-content:space-between;padding:10px 0;border-bottom:var(--hair);font-size:18px"><span>Berufe und Stände</span><span>›</span></div>
    <div style="display:flex;justify-content:space-between;padding:10px 0;border-bottom:var(--hair);font-size:18px"><span>Maße und Gewichte</span><span>›</span></div>
    <div style="display:flex;justify-content:space-between;padding:10px 0;border-bottom:var(--hair);font-size:18px"><span>Krankheiten</span><span>›</span></div>
    <div style="display:flex;justify-content:space-between;padding:10px 0;font-size:18px"><span>Kirchenbuch-Kürzel</span><span>›</span></div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:flex;align-items:center;justify-content:space-evenly;height:62px;padding-bottom:24px;border-top:var(--hair);background:var(--card);font:500 17px var(--font-head)"><span>Lesen</span><span>Mappe</span><b style="padding:11px 8px;background:var(--ac);color:var(--onac);border-radius:var(--radius)">Fotografieren</b><b style="color:var(--ac)">Wörterbuch</b><span>Ich</span></nav>
</div>
```

### 6-b Die Begriffssammlung: Eine thematisch gegliederte Nachschlagefläche zeigt zusammengehörige historische Begriffe und ihre tatsächliche Verwendung statt eines Sprachpaars.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:47px 21px 0">
    <div style="font:700 36px var(--font-head)">Alte Begriffe verstehen</div>
    <div style="margin:5px 0 17px;color:var(--sub);font-size:17px">Wörterbuch auf diesem iPhone</div>
    <div style="display:flex;justify-content:space-between;padding:11px 0;border-bottom:var(--rule);font-size:20px">
      <span style="color:var(--sub)">Wort oder Kürzel suchen …</span><b style="color:var(--ac2)">Suchen</b>
    </div>
    <div style="margin-top:17px;display:flex;justify-content:space-between;align-items:center">
      <b style="font:600 27px var(--font-head)">Kirchenbuch-Kürzel</b>
      <span style="font-size:20px;color:var(--ac2)">−</span>
    </div>
    <div style="margin-top:12px;background:var(--tint);padding:15px 13px">
      <div style="display:flex;align-items:baseline;gap:16px">
        <b style="font:700 36px var(--font-head);color:var(--ac2)">bapt.</b>
        <span style="font-size:21px;font-weight:600">getauft</span>
      </div>
      <div style="font-size:17px;color:var(--sub);margin-top:3px">Latein: baptizatus / baptizata</div>
      <div style="font-size:18px;line-height:1.35;margin-top:10px">Bezeichnet im Taufeintrag die Taufe. Das Datum ist nicht automatisch das Geburtsdatum.</div>
      <i style="display:block;margin-top:12px;font-size:20px;border-top:var(--hair);padding-top:9px">„Anna, bapt. die XII Maii“</i>
      <div style="font-size:18px;color:var(--ac2);margin-top:4px">Anna, getauft am 12. Mai</div>
    </div>
    <div style="display:flex;align-items:baseline;gap:15px;padding:12px 0;border-bottom:var(--hair)">
      <b style="width:64px;font:600 24px var(--font-head)">nat.</b><span style="font-size:18px;flex:1">geboren</span><span>›</span>
    </div>
    <div style="display:flex;align-items:baseline;gap:15px;padding:12px 0;border-bottom:var(--hair)">
      <b style="width:64px;font:600 24px var(--font-head)">obiit</b><span style="font-size:18px;flex:1">starb</span><span>›</span>
    </div>
    <div style="margin-top:19px;border-top:var(--rule);padding-top:10px;font-size:16px;color:var(--sub)">WEITERE THEMEN</div>
    <div style="display:flex;justify-content:space-between;font-size:19px;padding:10px 0;border-bottom:var(--hair)"><b>Berufe und Stände</b><span>＋</span></div>
    <div style="display:flex;justify-content:space-between;font-size:19px;padding:10px 0;border-bottom:var(--hair)"><b>Maße und Gewichte</b><span>＋</span></div>
    <div style="display:flex;justify-content:space-between;font-size:19px;padding:10px 0"><b>Krankheiten</b><span>＋</span></div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:flex;align-items:center;justify-content:space-evenly;height:62px;padding-bottom:24px;border-top:var(--hair);background:var(--card);font:500 17px var(--font-head)"><span>Lesen</span><span>Mappe</span><b style="padding:11px 8px;background:var(--ac);color:var(--onac);border-radius:var(--radius)">Fotografieren</b><b style="color:var(--ac)">Wörterbuch</b><span>Ich</span></nav>
</div>
```

### 7-a Die persönlichen Einstellungen: Eine hierarchische Arbeitsfläche trennt Lesesprache, Bedienung, Seitenkontingent und Datenverarbeitung ohne Profilbild oder Werbekopf.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:47px 21px 0">
    <div style="display:flex;align-items:baseline;justify-content:space-between;border-bottom:var(--rule);padding-bottom:9px">
      <b style="font:700 37px var(--font-head)">Ich</b><span style="font-size:16px;color:var(--sub)">Kein Konto erforderlich</span>
    </div>
    <div style="margin-top:17px;font:600 25px var(--font-head);color:var(--ac2)">Beim Lesen</div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:12px 0;border-bottom:var(--hair);font-size:18px"><span>Übersetzen in</span><b>Englisch ›</b></div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:12px 0;border-bottom:var(--hair);font-size:18px"><span>App-Sprache</span><b>Deutsch ›</b></div>
    <div style="padding:9px 0;font-size:16px;line-height:1.45;color:var(--sub)">Deutsch · English · Français · Español<br>Italiano · Português · Nederlands · Polski</div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:10px 0;border-top:var(--hair);font-size:18px"><span>Schriftgröße</span><b>Wie auf dem iPhone ›</b></div>
    <div style="margin-top:16px;border-top:var(--rule);padding-top:10px;display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:600 25px var(--font-head)">Seiten und Abo</b><span style="font-size:16px;color:var(--ac2)">Verwalten ›</span>
    </div>
    <div style="margin-top:12px;padding:13px;background:var(--tint);border-left:var(--rule);border-color:var(--ac2)">
      <b style="font-size:21px">Noch 2 Seiten gratis</b>
      <div style="font-size:17px;line-height:1.35;margin-top:5px">1 von 3 kostenlosen Seiten gelesen. Danach entscheidest du, ob du etwas kaufen möchtest.</div>
    </div>
    <div style="padding:11px 0;font-size:17px;color:var(--ac2);font-weight:600">Käufe wiederherstellen ›</div>
    <div style="margin-top:10px;border-top:var(--rule);padding-top:10px;font:600 25px var(--font-head)">Deine Daten</div>
    <div style="font-size:17px;line-height:1.35;margin-top:8px">Mappe, Lesungen und Notizen bleiben auf diesem iPhone.</div>
    <div style="font-size:17px;line-height:1.35;margin-top:7px">Fotos und Zielsprache werden zur KI-Auswertung übertragen.</div>
    <div style="font-size:17px;font-weight:600;color:var(--ac2);margin-top:12px">Datenschutz und Zustimmung ›</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:flex;align-items:center;justify-content:space-evenly;height:62px;padding-bottom:24px;border-top:var(--hair);background:var(--card);font:500 17px var(--font-head)"><span>Lesen</span><span>Mappe</span><b style="padding:11px 8px;background:var(--ac);color:var(--onac);border-radius:var(--radius)">Fotografieren</b><span>Wörterbuch</span><b style="color:var(--ac)">Ich</b></nav>
</div>
```

### 7-b Der Datenpass: Ein sichtbarer Unterschied zwischen lokalen und übertragenen Daten sowie ein offener Preisvergleich ersetzen die übliche abonnementzentrierte Einstellungsseite.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:47px 21px 0">
    <div style="display:flex;align-items:baseline;justify-content:space-between"><b style="font:700 35px var(--font-head)">Meine Einstellungen</b><span style="font-size:16px;color:var(--sub)">Ich</span></div>
    <div style="margin:13px -21px 0;padding:13px 21px 16px;background:var(--tint);border-top:var(--rule);border-color:var(--ac2)">
      <b style="font:600 24px var(--font-head);color:var(--ac2)">Was bleibt auf dem iPhone?</b>
      <div style="display:flex;gap:12px;margin-top:9px;font-size:17px;line-height:1.25"><b style="width:91px">Nur hier</b><span style="flex:1">Mappe, Lesungen, Notizen und Einstellungen</span></div>
      <div style="display:flex;gap:12px;margin-top:9px;font-size:17px;line-height:1.25"><b style="width:91px">An die KI</b><span style="flex:1">Seitenfoto und Zielsprache zur Auswertung</span></div>
      <div style="margin-top:11px;font-weight:600;font-size:16px;color:var(--ac2)">Datenschutz und Einwilligung ›</div>
    </div>
    <div style="display:flex;justify-content:space-between;font-size:18px;padding:15px 0 11px;border-bottom:var(--hair)"><span>Übersetzen in</span><b>Englisch ›</b></div>
    <div style="display:flex;justify-content:space-between;font-size:18px;padding:11px 0"><span>App-Sprache</span><b>Deutsch ›</b></div>
    <div style="font-size:16px;line-height:1.4;color:var(--sub)">Deutsch · English · Français · Español<br>Italiano · Português · Nederlands · Polski</div>
    <div style="border-top:var(--rule);padding-top:11px;margin-top:19px;display:flex;align-items:baseline;justify-content:space-between">
      <b style="font:600 26px var(--font-head)">Weitere Seiten</b><span style="font-size:16px;color:var(--sub)">3 gratis gelesen</span>
    </div>
    <div style="margin-top:9px;font-size:17px;line-height:1.3">Monats- und Jahresabo: jeweils bis zu 300 Seiten pro Monat.</div>
    <div style="padding:10px 0;border-bottom:var(--hair);display:flex;justify-content:space-between;align-items:center;font-size:18px"><span>Monatsabo</span><b>6,99 € / Monat ›</b></div>
    <div style="padding:10px 0;border-bottom:var(--hair);display:flex;justify-content:space-between;align-items:center;font-size:18px"><span>Jahresabo</span><b>39,99 € / Jahr ›</b></div>
    <div style="padding:11px 0;border-bottom:var(--hair);display:flex;justify-content:space-between;align-items:center;font-size:18px"><span>50 Seiten</span><b>9,99 € einmalig ›</b></div>
    <div style="font-size:16px;line-height:1.3;color:var(--sub);margin-top:9px">Abos verlängern sich automatisch bis zur Kündigung. Das Seitenpaket ist kein Abo.</div>
    <div style="display:flex;justify-content:space-between;margin-top:13px;color:var(--ac2);font-size:16px;font-weight:600"><span>Abo verwalten ›</span><span>Käufe wiederherstellen ›</span></div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:flex;align-items:center;justify-content:space-evenly;height:62px;padding-bottom:24px;border-top:var(--hair);background:var(--card);font:500 17px var(--font-head)"><span>Lesen</span><span>Mappe</span><b style="padding:11px 8px;background:var(--ac);color:var(--onac);border-radius:var(--radius)">Fotografieren</b><span>Wörterbuch</span><b style="color:var(--ac)">Ich</b></nav>
</div>
```

## 3. Empfehlung je Bildschirm

### Bewertungsgrundlage A–F

**Wichtige Einschränkung:** Der Auftrag nennt die Gewichte von A–F, aber nicht die Bedeutung der sechs Kriterien. Eine angeblich exakte Bewertung nach eurem internen Verfahren wäre deshalb erfunden. Ich verwende folgende ausdrücklich vorläufige Definitionen.

| Kriterium | Gewicht | Meine Arbeitsdefinition |
|---|---:|---|
| A | 25 % | **Aufgabenerfüllung:** Wie unmittelbar gelingt die zentrale Nutzeraufgabe? |
| B | 20 % | **Eigenständigkeit:** Wie deutlich unterscheidet sich der Aufbau vom beschriebenen Leitbild? |
| C | 15 % | **Lesbarkeit:** Schrift, Orientierung, visuelle Belastung und Eignung für 45–75 Jahre |
| D | 10 % | **Gestaltungsqualität:** Hierarchie, Wiedererkennung, handwerkliche Konsequenz |
| E | 20 % | **Vertrauen:** Nachprüfbarkeit, Fehlertransparenz, Datenschutz und ehrliche Kaufentscheidung |
| F | 10 % | **Produktwert:** Wiederkehr, sinnvoller Funktionszugang und Unterstützung der Zahlungsbereitschaft ohne Druck |

Bewertung von 0 bis 10 Punkten je Kriterium. Gesamtwert = gewichtete Summe × 10.

**Alle folgenden Einzelnoten sind fachliche Schätzungen**, keine Nutzertest-, Conversion- oder Marktwerte. Die Nachkommastellen entstehen ausschließlich durch die Gewichtung.

### Vergleich aller 14 Entwürfe

| Bildschirm | Variante | A | B | C | D | E | F | Gesamt / 100 |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 1 Lesen | **a · Offene Lesung** | 9 | 9 | 9 | 9 | 9 | 9 | **90,0** |
| | b · Lesepult | 8 | 10 | 8 | 9 | 8 | 8 | 85,0 |
| 2 Fotografieren | a · Aufnahmetisch | 8 | 8 | 9 | 8 | 10 | 7 | 84,5 |
| | **b · Seitenstreifen** | 10 | 9 | 8 | 9 | 9 | 9 | **91,0** |
| 3 Ergebnis | **a · Lesefahne** | 10 | 10 | 8 | 9 | 10 | 10 | **96,0** |
| | b · Zeilenlupe | 8 | 9 | 10 | 9 | 9 | 8 | 88,0 |
| 4 Wort-Detail | **a · Wortbeleg** | 9 | 9 | 9 | 9 | 10 | 8 | **91,0** |
| | b · Randprüfung | 8 | 10 | 8 | 9 | 9 | 8 | 87,0 |
| 5 Mappe | **a · Personenregister** | 9 | 9 | 9 | 8 | 9 | 10 | **90,0** |
| | b · Familienchronik | 8 | 10 | 8 | 9 | 8 | 9 | 86,0 |
| 6 Wörterbuch | a · Register | 8 | 9 | 8 | 9 | 9 | 8 | 85,0 |
| | **b · Begriffssammlung** | 9 | 9 | 9 | 9 | 9 | 8 | **89,0** |
| 7 Ich | **a · Einstellungen** | 9 | 8 | 9 | 8 | 10 | 9 | **89,0** |
| | b · Datenpass | 8 | 9 | 8 | 9 | 9 | 8 | 85,0 |

### Begründung nach A–F

#### 1. Lesen — Empfehlung **a**

| Kriterium | Begründung |
|---|---|
| A | Der letzte Brief und die nächste offene Zeile sind sofort auffindbar. Neue Aufnahme und Weiterlesen sind getrennte, verständliche Handlungen. |
| B | Der Einstieg über ein existentes Dokument, eine Originalprobe und das horizontale Prüflineal ist eigenständig. Das senkrechte Lineal von b wäre noch ungewöhnlicher, aber nicht nützlicher. |
| C | Eine breite Lesespalte ist für lange deutsche Wörter und größere Schrift günstiger als der dauerhafte Seitenrand von b. |
| D | Die Abfolge aus Originalstreifen, großer Abschrift und Prüflineal ergibt ein wiedererkennbares Bild. |
| E | Die zwei unsicheren Zeilen sind vor dem Wiedereinstieg sichtbar. Keine scheinpräzise Prozentanzeige. |
| F | Der gespeicherte Arbeitsstand schafft einen konkreten Rückkehrgrund. Das ist für diese episodisch genutzte App wertvoller als eine allgemeine Startseite. |

**Vor Umsetzung ändern:** Den roten Foto-Knopf in der Navigation optisch zurücknehmen, wenn bereits der große rote Foto-Knopf auf dem Start sichtbar ist. Zwei gleich stark betonte Einstiege in dieselbe Handlung sind unnötig.

Für den ersten Start fehlt naturgemäß die letzte Lesung. Dafür sollte dieselbe Fläche linksbündig ein eindeutig bezeichnetes Beispieldokument zeigen, mit „Beispiel ansehen“ und „Eigene Seite fotografieren“. Keine erfundene persönliche Mappe.

#### 2. Fotografieren — Empfehlung **b**

| Kriterium | Begründung |
|---|---|
| A | Die Zahl und Reihenfolge der Seiten sowie der Abschluss der Aufnahme sind unmittelbar erkennbar. |
| B | Der seitliche Kontaktstreifen und das Zusammenstellen eines Briefs unterscheiden die Kamera strukturell vom Live-Übersetzungsmodus. |
| C | Die Vorschau ist etwas kleiner als bei a. Die Vorschaubilder müssen vergrößerbar sein; ihre Miniaturschrift ist ausdrücklich kein Lesetext. |
| D | Die Seitenzahlen greifen das spätere Zeilenregister auf. |
| E | „Erst mit Lesen senden“ ermöglicht eine sinnvolle letzte Kontrolle, sofern die technische Umsetzung dieses Versprechen wirklich erfüllt. |
| F | Ein mehrseitiger Brief ist ein natürlicher Nutzungsvorgang und kein künstlich eingeführter Premium-Vorteil. |

**Strenger Vorbehalt:** Die beiden Varianten zeigen unterschiedliche Zustände des Aufnahmevorgangs. Für einen sinnvollen Produktionsentwurf braucht b zwingend die Erstzustimmung aus a. Das ist keine optionale Gestaltung.

Der reguläre Ablauf bleibt:

| Zustand | Handlung |
|---|---|
| 1 | Fotografieren öffnen |
| 2 | Auslösen |
| 3 | Lesen |

Beim ersten Mal kommen Einwilligung und gegebenenfalls die iOS-Kameraberechtigung hinzu. Diese Schritte sollte man nicht aus der Zählung verschwinden lassen.

Vor der Kameraerlaubnis darf die in 2-a dargestellte Dokumentansicht nur eine **klar gekennzeichnete Beispielvorschau** sein, kein vermeintlich bereits aktives Live-Bild.

#### 3. Ergebnis — Empfehlung **a**

| Kriterium | Begründung |
|---|---|
| A | Mehrere aufeinanderfolgende Zeilen sind der eigentliche Produktnutzen. Der Leser muss nicht nach jeder Zeile weiterblättern. |
| B | Die wiederholte Kombination aus Bildstreifen, Abschrift, heutiger Schreibweise und Übersetzung ist die stärkste strukturelle Abgrenzung zum Leitbild. |
| C | Die Darstellung ist informationsreich. Deshalb ist b als zuschaltbare Großansicht sinnvoll, nicht als reguläre Leseweise. |
| D | Der Korrekturrand liefert Orientierung, ohne die ganze Seite in gleichförmige Karten zu zerlegen. |
| E | Jede Übersetzung bleibt ihrer Quelle zugeordnet. Unsicherheit wird bis in die abgeleiteten Ebenen weitergetragen. |
| F | Hier muss der Nutzer den Unterschied zu einem allgemeinen Übersetzer tatsächlich erleben. Kein anderer Bildschirm kann ein schwaches Ergebnis kompensieren. |

**Drei verbindliche Korrekturen für die Umsetzung:**

- Die Ebenen dürfen nicht unabhängig so ausgeschaltet werden, dass allein die Übersetzung ohne Originalbeleg übrig bleibt. Beim Ausblenden der Abschrift muss mindestens der Originalbildstreifen sichtbar bleiben.
- Die Beschriftung der Ebenen muss über alle Zeilen hinweg konsistent sein. In der statischen Variante ist die zweite Zeile absichtlich kompakter; im Produkt sollte diese Verdichtung vom gewählten Lesemodus abhängen.
- „Heute“ ist nicht automatisch für jede Quellsprache sinnvoll. Bei Kirchenbuch-Latein lautet die entsprechende Funktion besser **„Aufgelöst“** oder **„Normalisiert“**. Man darf keine künstliche dritte Textfassung erzeugen, nur um drei Ebenen zu füllen.

**Das ist der Bildschirm, an dem ich die App zuerst prototypisieren würde.**

#### 4. Wort-Detail — Empfehlung **a**

| Kriterium | Begründung |
|---|---|
| A | Beleg, Alternativen, Erklärung und eigene Eingabe sind in der natürlichen Reihenfolge angeordnet. |
| B | Ein konkreter Handschriftenausschnitt als Entscheidungsgrundlage ist etwas grundlegend anderes als das Nachschlagen einer allgemeinen Übersetzung. |
| C | Große Wortformen und kurze verbale Sicherheitsstufen sind verständlicher als numerische Modellwerte. |
| D | Eine einzige starke Schriftprobe genügt. Der zusätzliche Korrekturrand aus b ist hier nicht nötig. |
| E | Keine Alternative ist vorausgewählt. „Offen lassen“ ist eine vollwertige Handlung und kein Fehlerzustand. |
| F | Eigene Korrekturen erhöhen den persönlichen Wert der gespeicherten Lesung. |

**Widerspruch zu einem naheliegenden Produktfehler:** Die App darf nicht grundsätzlich zwei Lesarten erzwingen. Wenn nur eine ernsthafte Lesart existiert, zeigt sie eine. Wenn keine vertretbar ist, lautet das Ergebnis „Nicht lesbar“.

In b ist außerdem die Frage nach den zwei Punkten nur vertretbar, wenn dieser Buchstabenunterschied tatsächlich für den vorliegenden Befund relevant ist. Eine automatisch erfundene paläografische Begründung wäre schlimmer als gar keine Erklärung.

#### 5. Mappe — Empfehlung **a**

| Kriterium | Begründung |
|---|---|
| A | Personen sind ein plausibler Einstieg für Familienforscher; Briefe und Urkunden bleiben unmittelbar zugänglich. |
| B | Die Verbindung von Personen, Dokumenten, Ereignissen und Quellenstellen bildet ein eigenes Ordnungssystem. |
| C | Namen sind schneller zu erfassen als eine lange Zeitleiste mit wiederkehrenden Jahreszahlen und unbekannten Lücken. |
| D | Der alphabetische Rand schafft Orientierung mit wenig grafischem Aufwand. |
| E | Unsichere Daten können direkt zur Quelle zurückführen. Eine Chronik suggeriert leichter eine bereits bewiesene Familiengeschichte. |
| F | Eine wachsende persönliche Dokumentensammlung ist der stärkste plausible Grund für längerfristige Nutzung. |

**Wichtig:** Gleiche Namen sind kein Beweis für dieselbe Person. Die App darf zwei „Anna Weber“ nicht automatisch zu einer Person verschmelzen.

Die Zuordnung braucht mindestens diese Unterscheidung:

| Status | Bedeutung |
|---|---|
| Aus Dokument erkannt | Name oder Datum wurde aus der Quelle ausgelesen. |
| Zuordnung vorgeschlagen | Die Verbindung zu einer gespeicherten Person ist noch unbestätigt. |
| Von mir bestätigt | Der Nutzer hat die Zuordnung ausdrücklich vorgenommen. |

Unbestätigte Geburts-, Tauf-, Hochzeits- und Sterbedaten dürfen beim Kopieren ihre Unsicherheitskennzeichnung nicht verlieren.

Die Chronik aus b würde ich erst ergänzen, wenn genügend bestätigte Ereignisse vorliegen.

#### 6. Wörterbuch — Empfehlung **b**

| Kriterium | Begründung |
|---|---|
| A | Suche und thematisches Stöbern funktionieren auch dann, wenn die historische Schreibweise unbekannt ist. |
| B | Die verständliche Auflösung eines Taufeintrags unterscheidet das Angebot stärker vom gewöhnlichen zweisprachigen Lexikon. |
| C | Die ganze Breite steht der Erklärung zur Verfügung. Das schmale Alphabetregister aus a kostet unnötig Platz. |
| D | Der Wechsel zwischen geöffnetem Artikel und knappen Verweisen erzeugt eine ruhige, eigenständige Hierarchie. |
| E | Die Unterscheidung zwischen Taufdatum und Geburtsdatum verhindert einen konkreten genealogischen Fehlschluss. |
| F | Das Offline-Wörterbuch liefert auch ohne neue Fotoauswertung einen nachvollziehbaren Nutzen. |

**Fachlicher Anspruch:** Ein Wörterbuch alter Begriffe braucht redaktionell geprüfte Bedeutungen, Zeit- und Regionalhinweise sowie Suchvarianten. Ein automatisch formulierter Absatz pro Wort wäre kein belastbarer Vorteil.

Die Funktion „Fundstelle in deiner Mappe“ aus a würde ich übernehmen. Sie ist nützlicher als das Alphabetregister.

#### 7. Ich — Empfehlung **a**

| Kriterium | Begründung |
|---|---|
| A | Sprache, Schriftgröße, verbleibende Seiten und Datenschutz sind ohne Umwege erreichbar. |
| B | Die Ordnung folgt der tatsächlichen Arbeit mit Dokumenten und setzt kein Nutzerkonto voraus. |
| C | Weniger konkurrierende Informationen als bei b. Die Sprachauswahl bleibt von den Kaufoptionen getrennt. |
| D | Zurückhaltende Gestaltung ist hier besser als ein weiteres dominantes Markenzeichen. |
| E | Die kostenlosen Seiten und die Datenübertragung sind vor einem Kauf verständlich. |
| F | Ein nachvollziehbares Kontingent ist die bessere Grundlage für einen freiwilligen Kauf als eine dauerhaft sichtbare Preistabelle. |

Die Gegenüberstellung „Nur hier / An die KI“ aus b ist allerdings präziser. Ich würde sie in a übernehmen.

**Die drei Preise aus dem Soll sind Annahmen, keine bestätigte Preisstrategie.** Insbesondere das Seitenpaket ist wirtschaftlich nicht sauber positioniert:

| Angebot | Rechnerischer Vergleich |
|---|---|
| Monat 6,99 € | Bis zu 300 Seiten, bei vollständiger Nutzung rund 2,33 Cent je Seite |
| Jahr 39,99 € | Rechnerisch rund 3,33 € monatlich; bei vollständiger Nutzung des monatlichen Kontingents rund 1,11 Cent je Seite |
| 50 Seiten 9,99 € | Rund 19,98 Cent je Seite |

**Sicher gerechnet:** Das einmalige Paket kostet 3 € mehr als ein Monatsabo und liefert nur ein Sechstel seines maximalen Seitenumfangs. Bei voller Nutzung ist sein Seitenpreis über achtmal so hoch.

Für Nutzer, die ausdrücklich kein Abo wollen, kann ein Aufpreis funktionieren. Ob er in dieser Höhe akzeptiert wird, ist aber ungeprüft. Ich würde das Angebot nicht unverändert als faire Alternative bezeichnen.

**Aus dem Gedächtnis, nicht gegen die aktuelle Fassung der App-Store-Regeln geprüft:** Für eine tatsächliche iOS-Kaufansicht sind unter anderem die eindeutige Darstellung des Abrechnungszeitraums, der tatsächlichen Kosten und der Verlängerung sowie die einschlägigen Kauf-, Datenschutz- und Vertragsinformationen zu berücksichtigen. 7-b ist eine Preisübersicht im Profil, keine vollständige, freigabefertige Kaufansicht.

### Kontrolle der geforderten Eigenständigkeit

Zur Abgrenzung verwende ich die sechs im Auftrag ausdrücklich genannten Aufbau-Punkte — unabhängig von den vorläufigen Bewertungskriterien A–F.

| Kürzel | Aufbau-Punkt |
|---|---|
| H | Hauptelement |
| A | Anordnung |
| D | Diagrammart bzw. eigenständige visuelle Informationsdarstellung |
| K | Lage und Form der Hauptknöpfe |
| G | Gruppierung |
| T | Bildschirm-Aufteilung |

| Variante | Abweichende Aufbau-Punkte | Anzahl | Sichtbarer Hauptunterschied |
|---|---|---:|---|
| 1-a | H, A, D, K, G, T | 6 | Dokumentwiedereinstieg mit Prüflineal |
| 1-b | H, A, D, K, G, T | 6 | Vertikales Zeilenregister |
| 2-a | H, A, K, G, T | 5 | Aufnahmebereich mit Freigabezone |
| 2-b | H, A, K, G, T | 5 | Seitenfolge neben Dokumentvorschau |
| 3-a | H, A, K, G, T | 5 | Fortlaufende dreistufige Lesefahne |
| 3-b | H, A, K, G, T | 5 | Einzelzeile mit Quellenlupe |
| 4-a | H, A, K, G, T | 5 | Beleg und konkurrierende Lesarten |
| 4-b | H, A, K, G, T | 5 | Buchstabenprüfung im Korrekturrand |
| 5-a | H, A, G, T | 4 | Personenindex mit Quellenbelegen |
| 5-b | H, A, D, G, T | 5 | Chronologische Ereignisachse |
| 6-a | H, A, G, T | 4 | Historisches Register mit Fundstelle |
| 6-b | H, A, G, T | 4 | Thematische Begriffsauflösung |
| 7-a | H, A, G, T | 4 | Lesekonfiguration und Seitenkontingent |
| 7-b | H, A, G, T | 4 | Datenpass und Vertragsvergleich |

**Einschränkung:** Das ist ein Entwurfsvergleich anhand der gelieferten Beschreibung, kein nachgewiesener Screenshot-Abgleich mit iTranslate. Insbesondere für Wort-Detail, Sammlung und Einstellungen fehlt eine ausreichende Beschreibung der tatsächlichen Konkurrenzbildschirme. Dort kann ich die Drei-Punkte-Regel gestalterisch anstreben, aber nicht seriös als extern verifiziert abhaken.

### Abschließende Auswahl

| Bildschirm | Bauen | Aus der anderen Variante übernehmen |
|---|---|---|
| 1 · Lesen | **a** | Dokumentart als ergänzende Orientierung |
| 2 · Fotografieren | **b** | Erstzustimmung und klarer Seitenrahmen |
| 3 · Ergebnis | **a** | Zeilenlupe als zuschaltbare Großansicht |
| 4 · Wort-Detail | **a** | Gezielter Buchstabenvergleich, sofern fachlich begründet |
| 5 · Mappe | **a** | Chronik später als alternative Ansicht |
| 6 · Wörterbuch | **b** | Fundstellen in der eigenen Mappe |
| 7 · Ich | **a** | Gegenüberstellung lokaler und übertragener Daten |

**Mein Gesamturteil:** Die Gestaltung sollte nicht versuchen, iTranslate für ältere Menschen umzufärben. Der überzeugende Kern ist eine überprüfbare Lesung historischer Dokumente. Dafür sind die Originalstreifen, die Zuordnung je Zeile und der ehrliche Umgang mit Unsicherheit wesentlich wichtiger als die Nähe zum Übersetzer-Leitbild.

Der größte Freigabefehler wäre, diese Gestaltung bereits als Beleg für ein tragfähiges Produkt zu behandeln. Die Erkennung historischer Handschriften, die Häufigkeit unbemerkter Fehler und die tatsächlichen Kosten pro Seite sind weiterhin ungeprüft. **Zuerst müssen 3-a und 4-a mit echten, unabhängig transkribierten Quellen bestehen. Erst danach würde ich den vollständigen Ausbau der App freigeben.**
