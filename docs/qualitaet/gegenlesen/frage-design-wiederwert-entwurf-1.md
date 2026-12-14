# Gegenlesen: frage-design-wiederwert-entwurf-1

Stand: 2026-12-14 17:37 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-wiederwert-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/wiederwert-design/start-0-marktfuehrer.jpg docs/qualitaet/gegenlesen/eingabe/wiederwert-design/fotos-0-marktfuehrer.jpg docs/qualitaet/gegenlesen/eingabe/wiederwert-design/inserate-0-marktfuehrer.jpg docs/qualitaet/gegenlesen/eingabe/wiederwert-design/inserat-0-marktfuehrer.jpg docs/qualitaet/gegenlesen/eingabe/wiederwert-design/veroeffentlichen-0-marktfuehrer.jpg docs/qualitaet/gegenlesen/eingabe/wiederwert-design/profil-0-marktfuehrer.jpg · geschätzte Kosten: 0.89 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil: „Stapelwerk“

**Inspiration:** Ein gut gesetztes Warenverzeichnis aus einer Druckerei, kombiniert mit den nummerierten Abrisszetteln eines Flohmarkts.

**Schriftpaar:** Source Sans 3 für Bedienung und Lesetext, Bitter für Überschriften, Beträge und Artikelnummern. Beide sind Google Fonts.

```css
:root {
  --bg: #F7F6FA;
  --card: #FFFFFF;
  --ink: #211B30;
  --sub: #554F63;
  --line: #ADA6BB;
  --hair: 1px;
  --ac: #542298;
  --onac: #FFFFFF;
  --ac2: #FFDB55;
  --warn: #992E19;
  --ok: #14543E;
  --tint: #EDE6FB;
  --radius: 5px;
  --rule: 3px;
  --font: "Source Sans 3", sans-serif;
  --font-head: "Bitter", serif;
  --font-num: "Bitter", serif;
}
```

| Gestaltungsmittel | Festlegung |
|---|---|
| Markenzeichen 1 | **Drucksteg:** dunkler waagerechter Balken mit zwei unterschiedlich breiten gelben Unterbrechungen. |
| Markenzeichen 2 | **Nummernfahne:** gelber, rechts unten angeschnittener Artikelzettel. Dieselbe Artikelnummer begleitet ein Teil durch alle Börsen. |
| Typografie | 32–36 px für Hauptüberschriften, 21–25 px für Teile und Abschnitte, 18–19 px für Bedienung, 16 px für ergänzende Angaben. Ausgangsgrößen, keine Obergrenzen. |
| Farbe | Violett bedeutet Aktion, Gelb kennzeichnet Gegenstände und Aufmerksamkeit, Dunkelgrün bedeutet bestätigt. Fehler und fehlende Angaben werden zusätzlich ausgeschrieben. |
| Flächen | Zusammenhängende Papierflächen, Register, Einzüge und Trennlinien statt Kartenstapel. Keine Schatten. |
| Bedienung | Beschriftete Handlungen statt rätselhafter Symbole. Zielgröße mindestens 44 × 44 pt in der späteren iPhone-Umsetzung. |
| Große Schrift | Umbrechende Zeilen, wachsende Abschnitte, vertikales Scrollen. Keine abgeschnittenen Artikeltitel. Bei großen Schriftstufen wechseln zweispaltige Angaben untereinander. |

**Einordnung der Gewissheit:**

- **Sicher:** Die sechs gelieferten Referenzen zeigen überwiegend abgerundete Listen beziehungsweise Karten, konventionelle Formularfelder, pinkfarbene Aktionen und eine weitgehend gleichartige Informationshierarchie.
- **Aus dem Gedächtnis:** Apples Empfehlungen zu Dynamic Type und ausreichend großen Bedienflächen sowie die Verfügbarkeit der beiden Google Fonts. Nicht live nachgeprüft.
- **Entwurfsentscheidung:** Farbwelt, Typografie, konkrete Anordnung, Beispielzustände und sämtliche Bewertungen unten. Keine davon ist das Ergebnis eines Nutzertests.

Zwei fachliche Entscheidungen vorweg:

1. **Ein Teil ist nicht dasselbe wie ein Inserat.** Die Oberfläche muss diese beiden Ebenen konsequent auseinanderhalten. Drei Gegenstände können fünf Inserate ergeben, aber niemals fünf verkaufbare Gegenstände.
2. **„Veröffentlichen“ ist nicht dasselbe wie „Übergeben“.** Ein gemeinsamer Knopf, der für alle Börsen dieselbe Wirkung suggeriert, wäre bequem zu gestalten, aber sachlich falsch.

## 2. Statische HTML-Entwürfe

Die Blöcke verwenden die Variablen aus Abschnitt 1. Die beiden Schriftfamilien müssen im umgebenden Dokument geladen sein. Die eingebetteten SVG-Zeichnungen vertreten ausschließlich die späteren Nutzerfotos; sie sind keine vorgeschlagene Illustration anstelle echter Produktfotos.

Alle Inhalte einschließlich Kontonamen, Preisbegründungen und Verkaufsbeträgen sind Beispieldaten. Börsenspezifische Pflichtfelder und technische Übergabemöglichkeiten müssen vor der Umsetzung anhand der tatsächlichen Schnittstellen geprüft werden.

### 1-a Arbeitsregister: Anstelle von Kennzahlenkacheln und einer schwebenden Plus-Taste stehen ein nummerierter Warenbestand und die jeweils nächste Aufgabe im Mittelpunkt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:48px 21px 34px;font-size:1.125rem;line-height:1.28;overflow-wrap:anywhere">
    <div style="display:flex;align-items:center;justify-content:space-between;gap:10px;flex-wrap:wrap">
      <strong style="font:800 2rem/1.15 var(--font-head);letter-spacing:-1px">Wiederwert</strong>
      <b style="color:var(--ac);padding:10px 0">Profil</b>
    </div>
    <div style="height:8px;background:var(--ink);display:flex;gap:5px;margin:10px 0 21px">
      <span style="margin-left:68%;width:31px;background:var(--ac2)"></span>
      <span style="width:9px;background:var(--ac2)"></span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;flex-wrap:wrap;gap:8px">
      <strong style="font:700 1.65rem var(--font-head)">Mein Stapel</strong>
      <b style="color:var(--ac)">Suchen</b>
    </div>
    <div style="color:var(--sub);margin:4px 0 17px">3 Teile · 5 Inserate</div>
    <div style="background:var(--ac);color:var(--onac);padding:15px 17px;border-radius:var(--radius);display:flex;justify-content:space-between;align-items:center;gap:8px;font-weight:700;font-size:1.22rem">
      <span>Teil fotografieren</span><span style="font-size:1.5rem;line-height:1">＋</span>
    </div>
    <div style="display:flex;justify-content:space-between;gap:8px;flex-wrap:wrap;margin-top:25px;padding-bottom:8px;border-bottom:var(--rule) solid var(--ink);font-size:1rem;color:var(--sub)">
      <b>Zuletzt bearbeitet</b><span>Entwurfspreise</span>
    </div>
    <div style="padding:17px 0;border-bottom:var(--hair) solid var(--line)">
      <div style="display:flex;align-items:baseline;gap:10px;flex-wrap:wrap">
        <b style="background:var(--ac2);padding:4px 11px 4px 6px;clip-path:polygon(0 0,100% 0,100% 72%,84% 100%,0 100%);font:700 1rem var(--font-num)">07</b>
        <b style="flex:1 1 165px;font-size:1.22rem">Kinderfahrrad 16 Zoll</b>
        <strong style="font:700 1.22rem var(--font-num)">60 €</strong>
      </div>
      <div style="margin:7px 0 0 41px;color:var(--warn);font-weight:700">Versand fehlt bei Kleinanzeigen ›</div>
    </div>
    <div style="padding:17px 0;border-bottom:var(--hair) solid var(--line)">
      <div style="display:flex;align-items:baseline;gap:10px;flex-wrap:wrap">
        <b style="background:var(--ac2);padding:4px 11px 4px 6px;clip-path:polygon(0 0,100% 0,100% 72%,84% 100%,0 100%);font:700 1rem var(--font-num)">08</b>
        <b style="flex:1 1 165px;font-size:1.22rem">Lego Feuerwehr</b>
        <strong style="font:700 1.22rem var(--font-num)">25 €</strong>
      </div>
      <div style="margin:7px 0 0 41px;color:var(--warn);font-weight:700">Zustand fehlt bei eBay ›</div>
    </div>
    <div style="padding:17px 0;border-bottom:var(--hair) solid var(--line)">
      <div style="display:flex;align-items:baseline;gap:10px;flex-wrap:wrap">
        <b style="background:var(--ac2);padding:4px 11px 4px 6px;clip-path:polygon(0 0,100% 0,100% 72%,84% 100%,0 100%);font:700 1rem var(--font-num)">09</b>
        <b style="flex:1 1 165px;font-size:1.22rem">Winterjacke Gr. 40</b>
        <strong style="font:700 1.22rem var(--font-num)">18 €</strong>
      </div>
      <div style="margin:7px 0 0 41px;color:var(--ok);font-weight:700">Bereit für Vinted ›</div>
    </div>
    <div style="color:var(--ac);padding:17px 0;font-size:1.2rem;font-weight:700">Alle 5 Inserate ansehen →</div>
    <div style="background:var(--tint);padding:17px 15px;display:flex;align-items:center;justify-content:space-between;gap:12px;flex-wrap:wrap">
      <div><b>Verkäufe &amp; Einnahmen</b><div style="font-size:1rem;color:var(--sub)">Bisher als verkauft markiert</div></div>
      <strong style="font:700 1.6rem var(--font-num)">85 €</strong>
    </div>
  </div>
</div>
```

### 1-b Wiedereinstieg: Statt einer vollständigen gleichförmigen Artikelliste erhält die zuletzt unterbrochene Arbeit eine große, bebilderte Bühne vor dem übrigen Stapel.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:48px 21px 34px;font-size:1.125rem;line-height:1.28;overflow-wrap:anywhere">
    <div style="display:flex;align-items:center;justify-content:space-between;gap:10px;flex-wrap:wrap">
      <strong style="font:800 2rem var(--font-head);letter-spacing:-1px">Wiederwert</strong>
      <b style="color:var(--ac);padding:10px 0">Profil</b>
    </div>
    <div style="height:8px;background:var(--ink);display:flex;gap:5px;margin:9px 0 20px">
      <span style="margin-left:68%;width:31px;background:var(--ac2)"></span><span style="width:9px;background:var(--ac2)"></span>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;gap:12px;flex-wrap:wrap;margin-bottom:10px">
      <b style="font:700 1.38rem var(--font-head)">Hier weiterarbeiten</b>
      <b style="color:var(--ac)">Suchen</b>
    </div>
    <div style="background:var(--tint);position:relative">
      <svg viewBox="0 0 330 155" style="width:100%;display:block" aria-label="Beispielfoto Kinderfahrrad">
        <path d="M25 134H305" style="stroke:var(--line);stroke-width:var(--hair)"/>
        <g style="fill:none;stroke:var(--ink);stroke-width:var(--rule)">
          <circle cx="88" cy="96" r="37"/><circle cx="244" cy="96" r="37"/>
          <path d="M88 96L132 44L163 96H88L213 52L163 96M132 44L213 52L244 96" style="stroke:var(--ac);stroke-width:6"/>
          <path d="M132 44L126 29M110 29H143M213 52L207 23H231M163 96L175 107H186"/>
          <circle cx="163" cy="96" r="11"/>
        </g>
      </svg>
      <b style="position:absolute;top:12px;left:0;background:var(--ac2);padding:6px 17px 6px 10px;clip-path:polygon(0 0,100% 0,100% 74%,85% 100%,0 100%);font:700 1.1rem var(--font-num)">Nr. 07</b>
    </div>
    <div style="background:var(--card);padding:15px 15px 17px;border-bottom:var(--rule) solid var(--ink)">
      <div style="display:flex;justify-content:space-between;gap:8px;flex-wrap:wrap;font:700 1.25rem var(--font-head)">
        <span>Kinderfahrrad 16 Zoll</span><span>60 €</span>
      </div>
      <div style="margin:7px 0 13px;color:var(--sub)">Bei Kleinanzeigen fehlt noch die Angabe zum Versand.</div>
      <div style="display:inline-block;padding:13px 18px;background:var(--ac);color:var(--onac);font-weight:700;border-radius:var(--radius)">Versand ergänzen →</div>
    </div>
    <div style="margin-top:22px;display:flex;align-items:baseline;justify-content:space-between;gap:8px;flex-wrap:wrap">
      <strong style="font:700 1.4rem var(--font-head)">Im Stapel</strong><b style="color:var(--ac)">5 Inserate ›</b>
    </div>
    <div style="padding:13px 0;border-bottom:var(--hair) solid var(--line);display:flex;justify-content:space-between;gap:8px;flex-wrap:wrap">
      <div><b>Lego Feuerwehr</b><div style="color:var(--warn);font-size:1rem">Zustand ergänzen</div></div><b style="font-family:var(--font-num)">25 €</b>
    </div>
    <div style="padding:13px 0;display:flex;justify-content:space-between;gap:8px;flex-wrap:wrap">
      <div><b>Winterjacke Gr. 40</b><div style="color:var(--ok);font-size:1rem">Bereit für Vinted</div></div><b style="font-family:var(--font-num)">18 €</b>
    </div>
    <div style="background:var(--ac2);padding:15px 17px;margin-top:7px;font-size:1.2rem;font-weight:700;display:flex;justify-content:space-between;gap:8px">
      <span>Neues Teil aufnehmen</span><span>＋</span>
    </div>
    <div style="color:var(--ac);font-weight:700;padding:17px 0">Verkäufe &amp; Einnahmen · 85 € ›</div>
  </div>
</div>
```

### 2-a Fototisch: Ein großes Titelbild und eine prüfbare Börsenliste ersetzen kleine Fotoplatzhalter, vorzeitige Formularfelder und eng gesetzte Auswahlchips.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:46px 21px 34px;font-size:1.125rem;line-height:1.25;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;align-items:center;gap:8px;flex-wrap:wrap">
      <b style="color:var(--ac);padding:10px 0">‹ Stapel</b>
      <span style="color:var(--sub)">Neues Teil</span>
    </div>
    <div style="font:800 1.85rem/1.15 var(--font-head);margin:7px 0 13px">Fotos auswählen</div>
    <div style="background:var(--tint);position:relative;border-bottom:var(--rule) solid var(--ink)">
      <svg viewBox="0 0 348 157" style="width:100%;display:block" aria-label="Beispielfoto Kinderfahrrad">
        <path d="M24 138H324" style="stroke:var(--line);stroke-width:var(--hair)"/>
        <g style="fill:none;stroke:var(--ink);stroke-width:var(--rule)">
          <circle cx="95" cy="98" r="38"/><circle cx="253" cy="98" r="38"/>
          <path d="M95 98L138 45L167 98H95L221 50L167 98M138 45L221 50L253 98" style="stroke:var(--ac);stroke-width:6"/>
          <path d="M138 45L132 29M114 29H148M221 50L215 20H239M167 98L180 111H191"/>
          <circle cx="167" cy="98" r="11"/>
        </g>
      </svg>
      <b style="position:absolute;top:10px;left:0;background:var(--ac2);padding:5px 13px;font-size:1rem">Titelbild</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap;padding:12px 0">
      <b>1 von 4 Fotos</b><b style="color:var(--ac)">Entfernen</b>
    </div>
    <div style="display:flex;align-items:center;gap:12px;flex-wrap:wrap">
      <b style="padding:12px 15px;background:var(--ac);color:var(--onac);border-radius:var(--radius)">＋ Foto machen</b>
      <b style="padding:12px 5px;color:var(--ac)">Mediathek</b>
    </div>
    <div style="font:700 1.42rem var(--font-head);margin-top:21px;padding-bottom:9px;border-bottom:var(--rule) solid var(--ink)">Für welche Börsen?</div>
    <div style="background:var(--card)">
      <label style="display:flex;justify-content:space-between;align-items:center;padding:10px 11px;background:var(--tint);border-bottom:var(--hair) solid var(--line);font-weight:700">Kleinanzeigen<input type="checkbox" checked style="width:24px;height:24px;margin:0;accent-color:var(--ac)"></label>
      <label style="display:flex;justify-content:space-between;align-items:center;padding:10px 11px;background:var(--tint);border-bottom:var(--hair) solid var(--line);font-weight:700">eBay<input type="checkbox" checked style="width:24px;height:24px;margin:0;accent-color:var(--ac)"></label>
      <label style="display:flex;justify-content:space-between;align-items:center;padding:10px 11px;border-bottom:var(--hair) solid var(--line)">Vinted<input type="checkbox" style="width:24px;height:24px;margin:0;accent-color:var(--ac)"></label>
      <label style="display:flex;justify-content:space-between;align-items:center;padding:10px 11px;border-bottom:var(--hair) solid var(--line)">willhaben<input type="checkbox" style="width:24px;height:24px;margin:0;accent-color:var(--ac)"></label>
      <label style="display:flex;justify-content:space-between;align-items:center;padding:10px 11px">Ricardo<input type="checkbox" style="width:24px;height:24px;margin:0;accent-color:var(--ac)"></label>
    </div>
    <div style="margin:13px 0 10px;color:var(--sub);font-size:1rem">Noch wird nichts veröffentlicht.</div>
    <div style="background:var(--ac2);padding:15px 17px;display:flex;justify-content:space-between;gap:10px;font-size:1.2rem;font-weight:700">
      <span>2 Entwürfe erstellen</span><span>→</span>
    </div>
  </div>
</div>
```

### 2-b Aufnahmezettel: Die vorausgewählten Börsen stehen vor dem Aufnahmebereich, während ein Kontaktbogen die unterschiedlichen Ansichten desselben Gegenstands zeigt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:46px 21px 34px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;align-items:center;gap:12px;flex-wrap:wrap">
      <b style="color:var(--ac);padding:10px 0">‹ Stapel</b><span style="color:var(--sub)">Neues Teil</span>
    </div>
    <div style="font:800 2rem/1.15 var(--font-head);margin:7px 0 17px">Wohin damit?</div>
    <div style="border-left:var(--rule) solid var(--ac);padding-left:15px">
      <div style="color:var(--sub);font-size:1rem">Aus deinen Voreinstellungen</div>
      <label style="display:flex;align-items:center;gap:13px;padding:11px 0;border-bottom:var(--hair) solid var(--line)">
        <input type="checkbox" checked style="width:24px;height:24px;accent-color:var(--ac);margin:0"><b>Kleinanzeigen</b>
      </label>
      <label style="display:flex;align-items:center;gap:13px;padding:11px 0">
        <input type="checkbox" checked style="width:24px;height:24px;accent-color:var(--ac);margin:0"><b>eBay</b>
      </label>
      <div style="color:var(--ac);font-weight:700;padding:9px 0">Weitere Börsen auswählen ›</div>
    </div>
    <div style="margin-top:23px;display:flex;align-items:baseline;justify-content:space-between;gap:10px;flex-wrap:wrap;border-bottom:var(--rule) solid var(--ink);padding-bottom:9px">
      <strong style="font:700 1.5rem var(--font-head)">Deine Fotos</strong>
      <b style="font-family:var(--font-num)">2 / 4</b>
    </div>
    <div style="display:flex;gap:8px;margin:13px 0">
      <div style="flex:1.65;background:var(--tint)">
        <svg viewBox="0 0 210 146" style="display:block;width:100%" aria-label="Beispielfoto Fahrrad">
          <g style="fill:none;stroke:var(--ink);stroke-width:var(--rule)">
            <circle cx="50" cy="94" r="29"/><circle cx="159" cy="94" r="29"/>
            <path d="M50 94L79 51L104 94H50L138 53L104 94M79 51L138 53L159 94" style="stroke:var(--ac);stroke-width:5"/>
            <path d="M79 51L74 36M61 36H87M138 53L134 29H152M104 94L118 106"/>
            <circle cx="104" cy="94" r="8"/>
          </g>
        </svg>
        <div style="padding:7px 10px;background:var(--ac2);font-weight:700;font-size:1rem">1 · Titelbild</div>
      </div>
      <div style="flex:1;background:var(--card);display:flex;flex-direction:column;justify-content:space-between">
        <svg viewBox="0 0 125 145" style="display:block;width:100%" aria-label="Beispielfoto Detail">
          <g style="fill:none;stroke:var(--ink);stroke-width:var(--rule)">
            <circle cx="81" cy="94" r="45"/>
            <path d="M-10 35L54 52L81 94M-8 109L54 52" style="stroke:var(--ac);stroke-width:6"/>
            <path d="M54 52L47 18H81M70 18H90"/>
            <circle cx="81" cy="94" r="5"/>
          </g>
        </svg>
        <div style="padding:7px 8px;background:var(--ink);color:var(--onac);font-size:1rem">2 · Detail</div>
      </div>
    </div>
    <div style="color:var(--sub);font-size:1rem">Bis zu vier Fotos vom selben Teil. Das erste Foto wird das Titelbild.</div>
    <div style="display:flex;gap:17px;align-items:center;flex-wrap:wrap;margin:11px 0 20px">
      <b style="color:var(--ac);padding:12px 0">＋ Foto hinzufügen</b>
      <b style="color:var(--ac);padding:12px 0">Bearbeiten</b>
    </div>
    <div style="background:var(--ink);color:var(--onac);padding:17px 16px">
      <div style="font-size:1rem">2 Fotos für 2 Börsen</div>
      <div style="margin-top:10px;background:var(--ac2);color:var(--ink);padding:13px 15px;font-weight:700;font-size:1.2rem">Entwürfe erstellen →</div>
      <div style="font-size:1rem;margin-top:10px">Du prüfst sie vor dem Veröffentlichen.</div>
    </div>
  </div>
</div>
```

### 3-a Teilregister: Statt jedes Inserat als eigenständige Karte zu wiederholen, fasst ein hierarchisches Register die Börsen unter dem jeweiligen Gegenstand zusammen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:46px 21px 34px;font-size:1.125rem;line-height:1.28;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;align-items:center;gap:12px;flex-wrap:wrap">
      <b style="color:var(--ac);padding:10px 0">‹ Stapel</b><b style="color:var(--ac)">Suchen</b>
    </div>
    <div style="font:800 2rem/1.15 var(--font-head);margin:8px 0 5px">5 Inserate</div>
    <div style="color:var(--sub)">3 Teile · 2 Angaben fehlen noch</div>
    <div style="display:flex;flex-wrap:wrap;align-items:center;gap:21px;border-bottom:var(--hair) solid var(--line);margin:14px 0 19px;font-weight:700">
      <span style="padding:11px 0;border-bottom:var(--rule) solid var(--ac);color:var(--ac)">Alle 5</span>
      <span style="padding:11px 0">Offen 2</span><span style="padding:11px 0">Bereit 3</span>
    </div>
    <div style="display:flex;align-items:center;gap:10px;flex-wrap:wrap;padding-bottom:9px;border-bottom:var(--rule) solid var(--ink)">
      <b style="font:700 1rem var(--font-num);background:var(--ac2);padding:5px 12px 5px 7px;clip-path:polygon(0 0,100% 0,100% 70%,82% 100%,0 100%)">07</b>
      <strong style="font:700 1.23rem var(--font-head)">Kinderfahrrad 16 Zoll</strong>
    </div>
    <div style="margin-left:16px">
      <div style="display:flex;justify-content:space-between;gap:8px;flex-wrap:wrap;padding:13px 0;border-bottom:var(--hair) solid var(--line)"><span>Kleinanzeigen</span><b style="color:var(--warn)">Versand fehlt ›</b></div>
      <div style="display:flex;justify-content:space-between;gap:8px;flex-wrap:wrap;padding:13px 0"><span>eBay</span><b style="color:var(--ok)">Bereit · 60 € ›</b></div>
    </div>
    <div style="display:flex;align-items:center;gap:10px;flex-wrap:wrap;padding:12px 0 9px;border-bottom:var(--rule) solid var(--ink)">
      <b style="font:700 1rem var(--font-num);background:var(--ac2);padding:5px 12px 5px 7px;clip-path:polygon(0 0,100% 0,100% 70%,82% 100%,0 100%)">08</b>
      <strong style="font:700 1.23rem var(--font-head)">Lego Feuerwehr</strong>
    </div>
    <div style="margin-left:16px">
      <div style="display:flex;justify-content:space-between;gap:8px;flex-wrap:wrap;padding:13px 0;border-bottom:var(--hair) solid var(--line)"><span>Kleinanzeigen</span><b style="color:var(--ok)">Bereit · 25 € ›</b></div>
      <div style="display:flex;justify-content:space-between;gap:8px;flex-wrap:wrap;padding:13px 0"><span>eBay</span><b style="color:var(--warn)">Zustand fehlt ›</b></div>
    </div>
    <div style="display:flex;align-items:center;gap:10px;flex-wrap:wrap;padding:12px 0 9px;border-bottom:var(--rule) solid var(--ink)">
      <b style="font:700 1rem var(--font-num);background:var(--ac2);padding:5px 12px 5px 7px;clip-path:polygon(0 0,100% 0,100% 70%,82% 100%,0 100%)">09</b>
      <strong style="font:700 1.23rem var(--font-head)">Winterjacke Gr. 40</strong>
    </div>
    <div style="margin-left:16px;display:flex;justify-content:space-between;gap:8px;flex-wrap:wrap;padding:13px 0"><span>Vinted</span><b style="color:var(--ok)">Bereit · 18 € ›</b></div>
    <div style="background:var(--tint);margin-top:18px;padding:15px">
      <div style="font-size:1rem;margin-bottom:10px">Bereit heißt vollständig, nicht veröffentlicht.</div>
      <div style="background:var(--ac);color:var(--onac);padding:14px;border-radius:var(--radius);font-weight:700">3 Inserate zur Freigabe →</div>
    </div>
  </div>
</div>
```

### 3-b Lücken zuerst: Statt nach Gegenständen sortierter Entwurfskarten trennt eine Arbeitsliste die konkret fehlenden Angaben von bereits vollständigen Inseraten.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:46px 21px 34px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap">
      <b style="color:var(--ac);padding:10px 0">‹ Stapel</b><span style="color:var(--sub)">5 Inserate</span>
    </div>
    <div style="display:flex;align-items:baseline;gap:11px;flex-wrap:wrap;margin:12px 0 7px">
      <strong style="font:800 3.5rem/1 var(--font-num);color:var(--warn)">2</strong>
      <strong style="font:800 1.65rem/1.15 var(--font-head);flex:1 1 200px">Angaben fehlen</strong>
    </div>
    <div style="color:var(--sub);margin-bottom:19px">Ergänze nur das, was noch offen ist.</div>
    <div style="border-top:var(--rule) solid var(--ink);background:var(--card);padding:16px 14px">
      <div style="display:flex;justify-content:space-between;align-items:baseline;gap:8px;flex-wrap:wrap">
        <b style="font-size:1.2rem">Kinderfahrrad 16 Zoll</b>
        <span style="font-family:var(--font-num)">60 €</span>
      </div>
      <div style="color:var(--sub);margin:3px 0 12px">Kleinanzeigen</div>
      <div style="background:var(--ac2);padding:13px 12px;font-weight:700">Versand angeben →</div>
      <div style="margin:17px 0;border-top:var(--hair) solid var(--line)"></div>
      <div style="display:flex;justify-content:space-between;align-items:baseline;gap:8px;flex-wrap:wrap">
        <b style="font-size:1.2rem">Lego Feuerwehr</b>
        <span style="font-family:var(--font-num)">25 €</span>
      </div>
      <div style="color:var(--sub);margin:3px 0 12px">eBay</div>
      <div style="background:var(--ac2);padding:13px 12px;font-weight:700">Zustand auswählen →</div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;gap:8px;flex-wrap:wrap;margin-top:26px;padding-bottom:9px;border-bottom:var(--rule) solid var(--ink)">
      <strong style="font:700 1.45rem var(--font-head)">3 sind bereit</strong>
      <span style="color:var(--ok);font-size:1rem">Vollständig</span>
    </div>
    <div style="padding:11px 0;border-bottom:var(--hair) solid var(--line)">
      <b>Kinderfahrrad 16 Zoll</b>
      <div style="font-size:1rem;color:var(--sub)">eBay · 60 €</div>
    </div>
    <div style="padding:11px 0;border-bottom:var(--hair) solid var(--line)">
      <b>Lego Feuerwehr</b>
      <div style="font-size:1rem;color:var(--sub)">Kleinanzeigen · 25 €</div>
    </div>
    <div style="padding:11px 0">
      <b>Winterjacke Gr. 40</b>
      <div style="font-size:1rem;color:var(--sub)">Vinted · 18 €</div>
    </div>
    <div style="color:var(--ac);font-weight:700;padding:13px 0;font-size:1.2rem">Zur Freigabe der 3 Inserate →</div>
    <div style="font-size:1rem;color:var(--sub)">Noch keines wurde abgeschickt.</div>
  </div>
</div>
```

### 4-a Preisblatt: Statt eines langen Formulars mit gleichwertigen Eingabefeldern ordnet ein redaktionell gesetztes Datenblatt den gewählten Preis, seine Schätzung und die fehlende Pflichtangabe nach Bedeutung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:46px 21px 34px;font-size:1.125rem;line-height:1.28;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;gap:10px;align-items:center;flex-wrap:wrap">
      <b style="color:var(--ac);padding:10px 0">‹ Inserate</b><b>Kleinanzeigen</b>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;gap:8px;margin-top:7px;flex-wrap:wrap">
      <span style="color:var(--sub);font-size:1rem">Titel</span><b style="color:var(--ac);font-size:1rem">2 Fotos bearbeiten ›</b>
    </div>
    <div style="font:800 1.7rem/1.2 var(--font-head);padding:5px 0 13px;border-bottom:var(--rule) solid var(--ink)">Kinderfahrrad 16 Zoll</div>
    <div style="background:var(--tint);padding:14px 15px;margin-top:15px">
      <div style="display:flex;justify-content:space-between;align-items:center;gap:12px;flex-wrap:wrap">
        <div>
          <div style="font-size:1rem">Dein Angebotspreis</div>
          <strong style="font:800 2.15rem var(--font-num)">60 €</strong>
          <b style="margin-left:5px">VB</b>
        </div>
        <b style="color:var(--ac);padding:12px 0">Ändern ›</b>
      </div>
      <div style="border-top:var(--hair) solid var(--line);padding-top:10px;margin-top:9px">
        <b>Schätzung: 50–70 €</b>
        <div style="font-size:1rem;margin-top:4px;color:var(--sub)">16 Zoll, guter Zustand. Kratzer am Rahmen können den Preis mindern.</div>
      </div>
    </div>
    <div style="padding:13px 0;border-bottom:var(--hair) solid var(--line)">
      <div style="font-size:1rem;color:var(--sub)">Kategorie</div>
      <div style="display:flex;justify-content:space-between;gap:8px;margin-top:3px"><b>Fahrräder &amp; Zubehör</b><b style="color:var(--ac)">›</b></div>
    </div>
    <div style="padding:13px 0;border-bottom:var(--hair) solid var(--line);display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap">
      <span style="color:var(--sub)">Zustand</span><b>Gut <span style="color:var(--ac)">›</span></b>
    </div>
    <div style="padding:13px 0;border-bottom:var(--hair) solid var(--line)">
      <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap;font-size:1rem">
        <span style="color:var(--sub)">Beschreibung</span><b style="color:var(--ac)">Bearbeiten</b>
      </div>
      <div style="margin-top:5px">Kinderfahrrad mit 16-Zoll-Reifen. Kleine Kratzer am Rahmen.</div>
    </div>
    <div style="border-left:var(--rule) solid var(--warn);padding:3px 0 3px 13px;margin-top:16px">
      <b style="color:var(--warn)">Versand fehlt noch</b>
      <div style="display:flex;gap:8px;flex-wrap:wrap;margin-top:9px">
        <b style="background:var(--card);border:var(--hair) solid var(--ac);color:var(--ac);padding:12px 10px;border-radius:var(--radius)">Nur Abholung</b>
        <b style="background:var(--card);border:var(--hair) solid var(--ac);color:var(--ac);padding:12px 10px;border-radius:var(--radius)">Versand möglich</b>
      </div>
    </div>
    <div style="margin-top:18px;background:var(--ac);color:var(--onac);font-weight:700;padding:15px 16px;border-radius:var(--radius)">Entwurf speichern</div>
    <div style="font-size:1rem;color:var(--sub);margin-top:9px">Speichern veröffentlicht nichts.</div>
  </div>
</div>
```

### 4-b Prüffahne: Die offene Frage steht vor einer lesbaren Inseratvorschau, sodass der Nutzer zunächst die Lücke schließen und anschließend den vorgeschlagenen Text kontrollieren kann.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:46px 21px 34px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap">
      <b style="color:var(--ac);padding:10px 0">‹ Inserate</b><b>Kleinanzeigen</b>
    </div>
    <div style="margin-top:9px;display:flex;align-items:center;gap:10px;flex-wrap:wrap">
      <b style="background:var(--ac2);padding:5px 13px 5px 8px;font:700 1rem var(--font-num);clip-path:polygon(0 0,100% 0,100% 70%,82% 100%,0 100%)">07</b>
      <b>Kinderfahrrad 16 Zoll</b>
    </div>
    <div style="background:var(--ink);color:var(--onac);padding:18px 16px;margin:16px 0 23px">
      <b style="color:var(--ac2);font-size:1rem">Noch eine Pflichtangabe</b>
      <div style="font:700 1.55rem/1.2 var(--font-head);margin:8px 0 15px">Wie möchtest du das Rad übergeben?</div>
      <div style="padding:13px 14px;background:var(--ac2);color:var(--ink);font-weight:700;display:flex;justify-content:space-between;gap:8px">
        <span>Nur Abholung</span><span>→</span>
      </div>
      <div style="padding:13px 14px;margin-top:8px;border:var(--hair) solid var(--onac);font-weight:700;display:flex;justify-content:space-between;gap:8px">
        <span>Versand anbieten</span><span>→</span>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;gap:10px;flex-wrap:wrap;border-bottom:var(--rule) solid var(--ink);padding-bottom:8px">
      <strong style="font:700 1.4rem var(--font-head)">Dein Entwurf</strong>
      <b style="color:var(--ac)">Bearbeiten ›</b>
    </div>
    <div style="background:var(--card);padding:15px 13px 17px">
      <div style="display:flex;justify-content:space-between;gap:8px;flex-wrap:wrap;color:var(--sub);font-size:1rem">
        <span>2 Fotos</span><span>Fahrräder &amp; Zubehör</span>
      </div>
      <div style="font:700 1.33rem var(--font-head);margin-top:9px">Kinderfahrrad 16 Zoll</div>
      <div style="font:800 1.6rem var(--font-num);margin-top:5px">60 € VB</div>
      <div style="margin:8px 0;color:var(--sub)">Zustand: Gut</div>
      <div>Kinderfahrrad mit 16-Zoll-Reifen. Kleine Kratzer am Rahmen.</div>
    </div>
    <div style="margin:15px 0;border-left:var(--rule) solid var(--ac);padding-left:13px">
      <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap">
        <b>Geschätzt: 50–70 €</b><b style="color:var(--ac)">Preis ändern</b>
      </div>
      <div style="font-size:1rem;color:var(--sub);margin-top:5px">Größe und Zustand sprechen für diese Spanne. Kratzer mindern den Wert.</div>
    </div>
    <div style="border-top:var(--hair) solid var(--line);padding:15px 0;color:var(--ac);font-weight:700;font-size:1.2rem">Entwurf speichern &amp; zurück</div>
    <div style="font-size:1rem;color:var(--sub)">Du entscheidest später über die Veröffentlichung.</div>
  </div>
</div>
```

### 5-a Übergabezettel: Anstelle einer Schalterliste mit Fortschrittsring zeigt die Seite genau eine aktive Börse, die erforderlichen Handgriffe und die tatsächliche Grenze der Übergabe.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:46px 21px 34px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap">
      <b style="color:var(--ac);padding:10px 0">‹ Inserate</b>
      <b style="font-family:var(--font-num)">Börse 1 von 2</b>
    </div>
    <div style="display:flex;gap:5px;margin:8px 0 18px">
      <span style="height:7px;flex:1;background:var(--ac)"></span>
      <span style="height:7px;flex:1;background:var(--line)"></span>
    </div>
    <div style="font:800 1.88rem/1.15 var(--font-head)">Kleinanzeigen</div>
    <div style="color:var(--warn);font-weight:700;margin:6px 0 15px">Noch nicht veröffentlicht</div>
    <div style="background:var(--card);padding:13px 14px;border-top:var(--rule) solid var(--ink)">
      <div style="display:flex;gap:9px;align-items:baseline;flex-wrap:wrap">
        <b style="font-size:1.2rem;flex:1 1 175px">Kinderfahrrad 16 Zoll</b>
        <strong style="font:700 1.25rem var(--font-num)">60 € VB</strong>
      </div>
      <div style="color:var(--sub);margin-top:4px;font-size:1rem">Nur Abholung · 2 Fotos</div>
    </div>
    <div style="padding:16px 0 10px;font:700 1.3rem var(--font-head)">1. Angaben mitnehmen</div>
    <div style="display:flex;justify-content:space-between;gap:12px;align-items:center;flex-wrap:wrap;padding:11px 0;border-bottom:var(--hair) solid var(--line)">
      <span>Titel</span><b style="color:var(--ac)">Titel kopieren</b>
    </div>
    <div style="display:flex;justify-content:space-between;gap:12px;align-items:center;flex-wrap:wrap;padding:11px 0;border-bottom:var(--hair) solid var(--line)">
      <span>Beschreibung</span><b style="color:var(--ac)">Text kopieren</b>
    </div>
    <div style="display:flex;justify-content:space-between;gap:12px;align-items:center;flex-wrap:wrap;padding:11px 0">
      <span>2 Fotos</span><b style="color:var(--ac)">Fotos sichern</b>
    </div>
    <div style="padding:10px 0 7px;font:700 1.3rem var(--font-head)">2. Bei der Börse abschicken</div>
    <div style="color:var(--sub);margin-bottom:13px">Dort einfügen, Fotos auswählen und selbst veröffentlichen.</div>
    <div style="padding:15px 16px;background:var(--ac);color:var(--onac);font-weight:700;border-radius:var(--radius);display:flex;justify-content:space-between;gap:10px">
      <span>Kleinanzeigen öffnen</span><span>↗</span>
    </div>
    <div style="margin-top:20px;padding:14px;background:var(--tint)">
      <b>Schon dort veröffentlicht?</b>
      <div style="margin:5px 0 11px;font-size:1rem;color:var(--sub)">Wir können das nicht selbst feststellen.</div>
      <div style="border:var(--hair) solid var(--ac);padding:12px;color:var(--ac);font-weight:700;border-radius:var(--radius)">Ja, als veröffentlicht markieren</div>
    </div>
    <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap;padding:17px 0">
      <span style="color:var(--sub)">Danach: eBay</span><b style="color:var(--ac)">Überspringen ›</b>
    </div>
  </div>
</div>
```

### 5-b Freigabefolge: Ein verbindlicher Prüfbeleg für das aktuelle eBay-Inserat und eine getrennte Warteliste ersetzen den pauschalen Veröffentlichungsbefehl.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:46px 21px 34px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap">
      <b style="color:var(--ac);padding:10px 0">‹ Inserate</b><span style="color:var(--sub)">1 von 2 Börsen</span>
    </div>
    <div style="font:800 1.86rem/1.15 var(--font-head);margin:10px 0 15px">Letzte Prüfung</div>
    <div style="background:var(--ink);color:var(--onac);padding:16px;display:flex;align-items:center;justify-content:space-between;gap:10px;flex-wrap:wrap">
      <strong style="font:800 1.55rem var(--font-head)">eBay</strong>
      <span style="color:var(--ac2);font-weight:700">Direkt verbunden</span>
    </div>
    <div style="background:var(--card);padding:16px">
      <div style="font-size:1rem;color:var(--sub)">Verkäuferkonto: radkeller07</div>
      <div style="font:700 1.37rem/1.2 var(--font-head);margin:13px 0">Kinderfahrrad 16 Zoll</div>
      <div style="display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap;padding:12px 0;border-top:var(--hair) solid var(--line)">
        <span>Festpreis</span><strong style="font:800 1.65rem var(--font-num)">60 €</strong>
      </div>
      <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap;padding:12px 0;border-top:var(--hair) solid var(--line)">
        <span>Zustand</span><b>Gebraucht</b>
      </div>
      <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap;padding:12px 0;border-top:var(--hair) solid var(--line)">
        <span>Übergabe</span><b>Nur Abholung</b>
      </div>
      <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap;padding:12px 0;border-top:var(--hair) solid var(--line)">
        <span>Fotos</span><b>2</b>
      </div>
      <div style="color:var(--ac);font-weight:700;padding:9px 0">Alle Angaben prüfen &amp; ändern ›</div>
    </div>
    <div style="padding:15px 0 12px">
      <b>Du gibst nur dieses Inserat frei.</b>
      <div style="font-size:1rem;color:var(--sub);margin-top:5px">Mit dem nächsten Tippen senden wir es über deine Verbindung an eBay.</div>
    </div>
    <div style="background:var(--ac);color:var(--onac);font-size:1.15rem;font-weight:700;padding:16px 14px;border-radius:var(--radius)">Jetzt bei eBay veröffentlichen →</div>
    <div style="margin-top:22px;padding-top:12px;border-top:var(--rule) solid var(--ink)">
      <div style="color:var(--sub);font-size:1rem">Danach · noch nicht begonnen</div>
      <div style="display:flex;gap:12px;align-items:baseline;justify-content:space-between;flex-wrap:wrap;margin-top:5px">
        <strong style="font:700 1.25rem var(--font-head)">Kleinanzeigen</strong>
        <b style="color:var(--ac)">Vorziehen ›</b>
      </div>
      <div style="color:var(--sub);font-size:1rem;margin-top:5px">Übergabe an die Börse. Dort schickst du das Inserat selbst ab.</div>
    </div>
    <div style="color:var(--ac);font-weight:700;padding:16px 0">Später weitermachen</div>
  </div>
</div>
```

### 6-a Verbindungsblatt: Statt hinter einem Profilbild und allgemeinen Menüzeilen verborgener Einstellungen zeigt die Seite den tatsächlichen Verbindungsstatus und die wichtigsten Vorgaben unmittelbar.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:46px 21px 34px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere">
    <div style="color:var(--ac);font-weight:700;padding:10px 0">‹ Stapel</div>
    <div style="font:800 2rem/1.15 var(--font-head);margin:8px 0 20px">Profil</div>
    <div style="font:700 1.4rem var(--font-head);padding-bottom:8px;border-bottom:var(--rule) solid var(--ink)">Deine Börsen</div>
    <div style="background:var(--tint);padding:16px 14px">
      <div style="display:flex;justify-content:space-between;align-items:baseline;gap:10px;flex-wrap:wrap">
        <strong style="font:700 1.4rem var(--font-head)">eBay</strong>
        <b style="color:var(--ok)">Verbunden</b>
      </div>
      <div style="margin:5px 0 8px">Konto: radkeller07</div>
      <div style="color:var(--sub);font-size:1rem">Direkt veröffentlichen, aber nur nach deiner Freigabe.</div>
      <div style="color:var(--ac);font-weight:700;padding:12px 0 3px">Verbindung verwalten ›</div>
    </div>
    <div style="padding:14px 0">
      <b>Übergabe ohne Verbindung</b>
      <div style="margin-top:5px">Kleinanzeigen, Vinted, willhaben und Ricardo</div>
      <div style="color:var(--sub);font-size:1rem;margin-top:7px">Die Anmeldung erfolgt bei der Börse. Wiederwert braucht kein Passwort.</div>
    </div>
    <div style="font:700 1.4rem var(--font-head);margin-top:11px;padding-bottom:8px;border-bottom:var(--rule) solid var(--ink)">Voreinstellungen</div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;gap:10px;flex-wrap:wrap;padding:14px 0;border-bottom:var(--hair) solid var(--line)">
      <span>Neue Teile</span><b style="color:var(--ac)">2 Börsen ›</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;gap:10px;flex-wrap:wrap;padding:14px 0;border-bottom:var(--hair) solid var(--line)">
      <span>Versand</span><b style="color:var(--ac)">Immer fragen ›</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;gap:10px;flex-wrap:wrap;padding:14px 0;border-bottom:var(--hair) solid var(--line)">
      <span>Sprache</span><b style="color:var(--ac)">Deutsch ›</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;gap:10px;flex-wrap:wrap;padding:14px 0;border-bottom:var(--hair) solid var(--line)">
      <span>Region</span><b style="color:var(--ac)">Deutschland · € ›</b>
    </div>
    <div style="margin-top:19px;background:var(--card);padding:14px;border-left:var(--rule) solid var(--ac);color:var(--ac);font-weight:700">Abo verwalten ›</div>
    <div style="display:flex;flex-wrap:wrap;gap:21px;color:var(--ac);font-weight:700;padding:16px 0">
      <span>Hilfe</span><span>Datenschutz</span><span>Impressum</span>
    </div>
  </div>
</div>
```

### 6-b Standardzettel: Anstelle einer abstrakten Kontomenüliste erklärt ein zusammenhängender Einstellungsbeleg in Alltagssprache, wie das nächste Teil vorbereitet wird.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:46px 21px 34px;font-size:1.125rem;line-height:1.35;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap">
      <b style="color:var(--ac);padding:10px 0">‹ Stapel</b>
      <b style="color:var(--ac)">Deutsch ›</b>
    </div>
    <div style="font:800 2rem/1.15 var(--font-head);margin:8px 0 19px">Dein Profil</div>
    <div style="background:var(--ac2);padding:12px 15px;font:700 1.35rem var(--font-head)">Für jedes neue Teil</div>
    <div style="background:var(--card);padding:16px 15px;border-bottom:var(--rule) solid var(--ink)">
      <div style="font-size:1.15rem">
        Ich erstelle Inserate für
        <b style="color:var(--ac);border-bottom:var(--hair) solid var(--ac)">Kleinanzeigen und eBay</b>.
      </div>
      <div style="font-size:1.15rem;margin-top:17px">
        Beim Versand soll Wiederwert
        <b style="color:var(--ac);border-bottom:var(--hair) solid var(--ac)">jedes Mal fragen</b>.
      </div>
      <div style="font-size:1.15rem;margin-top:17px">
        Meine Region ist
        <b style="color:var(--ac);border-bottom:var(--hair) solid var(--ac)">Deutschland</b>.
        Beträge sehe ich in <b>Euro</b>.
      </div>
      <div style="margin-top:18px;padding:13px 14px;background:var(--ac);color:var(--onac);border-radius:var(--radius);font-weight:700">Voreinstellungen ändern</div>
      <div style="font-size:1rem;color:var(--sub);margin-top:10px">Bestehende Inserate bleiben unverändert.</div>
    </div>
    <div style="font:700 1.4rem var(--font-head);margin:24px 0 12px">Kontoverbindungen</div>
    <div style="border-left:var(--rule) solid var(--ok);padding-left:13px">
      <div style="display:flex;justify-content:space-between;align-items:baseline;gap:8px;flex-wrap:wrap">
        <b>eBay · radkeller07</b><b style="color:var(--ok)">Verbunden</b>
      </div>
      <div style="color:var(--ac);font-weight:700;padding:11px 0">Verbindung verwalten ›</div>
    </div>
    <div style="margin-top:10px;color:var(--sub);font-size:1rem">Bei Kleinanzeigen, Vinted, willhaben und Ricardo meldest du dich direkt bei der Börse an. Kein Passwort in Wiederwert.</div>
    <div style="margin-top:22px;border-top:var(--rule) solid var(--ink)">
      <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap;padding:14px 0;border-bottom:var(--hair) solid var(--line)">
        <b>Abo</b><b style="color:var(--ac)">Verwalten ›</b>
      </div>
      <div style="display:flex;gap:19px;flex-wrap:wrap;padding:15px 0;color:var(--ac);font-weight:700">
        <span>Hilfe</span><span>Datenschutz</span><span>Impressum</span>
      </div>
    </div>
  </div>
</div>
```

## 3. Empfehlung je Bildschirm

**Bewertungsverfahren:** Eigene fachliche Einschätzung auf einer Skala von 1 (schwach) bis 5 (sehr gut). Keine gemessenen Nutzerwerte. Gesamtpunktzahl aus den vorgegebenen Gewichten, auf 100 normiert:

**Gesamt = 5A + 4B + 3C + 2D + 4E + 2F**

| Nr. | Variante | A 25 % | B 20 % | C 15 % | D 10 % | E 20 % | F 10 % | Gesamt |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 1 | **a Arbeitsregister** | 5 | 5 | 5 | 5 | 4 | 5 | **96** |
| 1 | b Wiedereinstieg | 4 | 4 | 5 | 4 | 5 | 4 | 87 |
| 2 | **a Fototisch** | 5 | 5 | 5 | 5 | 4 | 5 | **96** |
| 2 | b Aufnahmezettel | 4 | 4 | 4 | 4 | 5 | 4 | 84 |
| 3 | **a Teilregister** | 5 | 5 | 5 | 5 | 4 | 5 | **96** |
| 3 | b Lücken zuerst | 5 | 4 | 5 | 4 | 5 | 4 | 92 |
| 4 | a Preisblatt | 4 | 5 | 5 | 5 | 4 | 5 | 91 |
| 4 | **b Prüffahne** | 5 | 4 | 5 | 4 | 5 | 4 | **92** |
| 5 | **a Übergabezettel** | 5 | 5 | 5 | 4 | 4 | 5 | **94** |
| 5 | b Freigabefolge | 4 | 4 | 5 | 5 | 5 | 4 | 89 |
| 6 | **a Verbindungsblatt** | 5 | 5 | 5 | 5 | 4 | 5 | **96** |
| 6 | b Standardzettel | 4 | 4 | 5 | 4 | 5 | 3 | 85 |

Die Punktabstände sind keine statistische Aussage. Insbesondere bei Bildschirm 4 ist die Entscheidung knapp genug, dass ein kleiner qualitativer Nutzertest sie umkehren könnte.

### 3.1 Start – Empfehlung 1a

| Kriterium | Begründung |
|---|---|
| A – Hauptaufgabe | Fotografieren und Weiterarbeiten sind gleich auf der ersten Ansicht erreichbar. Kein zuletzt bearbeitetes Teil blockiert den Rest. |
| B – Lesbarkeit | Artikeltitel, Betrag und fehlende Angabe haben unterschiedliche typografische Rollen. Die Gegenstände lassen sich zeilenweise überfliegen. |
| C – Ehrlichkeit | Entwurfspreise und tatsächliche Verkaufseinnahmen sind getrennt. Es gibt keine erfundene Erfolgskennzahl. |
| D – Vertrautheit | Eine Bestandsliste versteht man auch ohne Einführung. |
| E – Eigenständigkeit | Drucksteg, Nummernfahnen und handlungsorientierte Unterzeilen schaffen eine erkennbare Identität. |
| F – Robustheit | Funktioniert mit drei ebenso wie mit vierzig Teilen. Erweiterbar um Suche, Filter und Sortierung. |

**Strenge Einschränkung:** Die Nummernfahne darf nicht zur bloßen Dekoration verkommen. Artikelnummern müssen dauerhaft und eindeutig sein. Werden sie bei jeder Sortierung neu vergeben, ist das Markenzeichen funktional wertlos.

Bei größeren Stapeln würde ich zusätzlich eine dauerhaft erreichbare Filterleiste für **Offen · Bereit · Online · Verkauft** vorsehen, aber ausdrücklich keine vier Kennzahlenkacheln.

### 3.2 Fotos und Börsen – Empfehlung 2a

| Kriterium | Begründung |
|---|---|
| A | Das erste Foto führt unmittelbar zur Auswahl der gewünschten Börsen. Keine vorzeitige Dateneingabe. |
| B | Alle fünf Beispielbörsen sind ausgeschrieben und haben eigene Bedienzeilen. |
| C | „2 Entwürfe erstellen“ beschreibt die tatsächliche Wirkung deutlich besser als „Weiter“. |
| D | Fotoaufnahme, Mediathek und Mehrfachauswahl sind vertraute Bedienmuster. |
| E | Das große Titelbild mit Druckkante und die gelbe Ergebnisaktion unterscheiden sich von der Referenz. |
| F | Zusätzliche Börsen lassen sich als weitere Zeilen ergänzen. Lange Übersetzungen benötigen keine horizontal scrollenden Auswahlchips. |

2b ist für häufige Verkäufer attraktiv, weil es Voreinstellungen nutzt. Trotzdem würde ich die Börsenauswahl nicht standardmäßig hinter einer weiteren Aktion verstecken.

**Von 2b übernehmen:** den Kontaktbogen, sobald mehrere Fotos vorliegen. Zusätzlich muss ein Nutzer das Titelbild wechseln, Fotos entfernen und die Reihenfolge korrigieren können.

**Wichtig:** Vier Fotos sind die Obergrenze laut Auftrag. Die Referenzangaben „5 Fotos“ dürfen nicht versehentlich in die eigene Gestaltung wandern.

### 3.3 Inserate – Empfehlung 3a

| Kriterium | Begründung |
|---|---|
| A | Der Nutzer findet sowohl einen Gegenstand als auch die zugehörigen problematischen Inserate unmittelbar. |
| B | Die Hierarchie Teil → Börse → Angabe ist klar. Der Produkttitel wird nicht viermal wiederholt. |
| C | Vollständigkeit und Veröffentlichung sind getrennte Zustände. |
| D | Aufklappbare bzw. gruppierte Listen sind vertraut. |
| E | Nummeriertes Warenregister statt einer Sammlung unabhängiger Entwurfskarten. |
| F | Eine gemeinsame Artikelidentität mit mehreren Börseneinträgen ist auch technisch die robustere Grundlage. |

**Das ist die wichtigste strukturelle Entscheidung des gesamten Produkts.**

Bei 40 Teilen und vier Börsen entstehen rechnerisch bis zu 160 Inserate. Eine flache Liste mit 160 fast gleichartigen Karten wäre ein erheblicher Bedienfehler.

3b ist trotzdem wertvoll: Ich würde seine Aufgabenstruktur als Inhalt des Filters **„Offen“** aus 3a übernehmen.

| Zustand | Darstellung |
|---|---|
| Ein Teil, vier Börsen, alle vollständig | Kompakte Artikelzeile mit „4 bereit“, bei Bedarf ausklappen. |
| Ein Teil, vier Börsen, eine Angabe fehlt | Betroffene Börse und konkrete Lücke unmittelbar zeigen. |
| Ein Teil auf zwei Börsen veröffentlicht | „2 online“ am Gegenstand, einzelne Börsen darunter. |
| Teil verkauft | Einnahme einmal erfassen; offene und veröffentlichte Inserate desselben Gegenstands zur Nachbearbeitung vorlegen. |

Das letzte Verhalten ist besonders wichtig: **Ein Verkauf darf nicht viermal als Einnahme gezählt werden.** Ebenso wenig darf Wiederwert behaupten, fremde Inserate beendet zu haben, wenn lediglich eine Erinnerung oder Übergabe möglich ist.

### 3.4 Ein Inserat – Empfehlung 4b

| Kriterium | Begründung |
|---|---|
| A | Die noch offene Pflichtangabe steht vor dem bereits automatisch ausgefüllten Rest. |
| B | Die Vorschau ist verständlich; das Preisblatt 4a ist bei umfangreichen Änderungen allerdings übersichtlicher. |
| C | Gewählter Preis und geschätzte Spanne sind ausdrücklich getrennt. |
| D | Die Vorschau ist vertraut, die vorgeschaltete Einzelfrage weniger konventionell. |
| E | Das Zusammenspiel aus direkter Frage, Inseratvorschau und Preisbegründung vermittelt einen eigenen Produktcharakter. |
| F | Die dynamische Auswahl der nächsten Pflichtfrage ist anspruchsvoller als ein statisch aufgebautes Formular. |

Ich würde 4b als **Prüfmodus** und die Feldstruktur aus 4a als **Bearbeitungsmodus** verwenden.

Ein wichtiger Einwand gegen die Produktidee: Automatisches Ausfüllen ist nur dann wertvoll, wenn der Nutzer auch erkennt, **was die App nicht sicher weiß**.

| Feld | Empfohlenes Verhalten |
|---|---|
| Titel | Vorschlag erstellen, direkt änderbar. |
| Beschreibung | Keine nicht erkennbaren Eigenschaften behaupten. |
| Zustand | Vorschlagen, aber bei Unsicherheit ausdrücklich bestätigen lassen. |
| Kategorie | Tatsächliche Kategorie der jeweiligen Börse verwenden. |
| Preis | Angebotspreis getrennt von Schätzspanne und Begründung. |
| Versand | Nicht allein aus einem Foto ableiten. |
| Börsenspezifische Pflichtfelder | Nur die für die konkrete Kategorie und Börse benötigten Angaben anfordern. |

Die Beispielspanne 50–70 € ist **keine Marktpreisauskunft**. Für das echte Produkt muss die Begründung aus der tatsächlich verfügbaren Preisgrundlage entstehen. Wenn keine belastbaren Vergleichsdaten vorliegen, darf die App nicht „ähnliche Verkäufe“ als Quelle erfinden.

Außerdem würde ich 4b vor der Umsetzung an einem Punkt korrigieren: „Nur Abholung“ und „Versand anbieten“ sollten bei unbekannter Präferenz optisch gleichwertig sein. Die gelbe Hervorhebung des ersten Weges im Entwurf ist zwar gestalterisch wirksam, kann aber eine sachlich unbegründete Vorauswahl suggerieren.

### 3.5 Veröffentlichen – Empfehlung 5a

| Kriterium | Begründung |
|---|---|
| A | Es ist immer erkennbar, welche Börse gerade bearbeitet wird und was der Nutzer als Nächstes tun muss. |
| B | Einzelne Handlungen, nummerierte Abschnitte und große beschriftete Aktionen sind verständlicher als ein abstrakter Fortschrittsring. |
| C | Der Unterschied zwischen Öffnen, Übergeben und tatsächlichem Veröffentlichen bleibt sichtbar. |
| D | Der Wechsel zwischen Apps ist weniger bequem, entspricht aber dem gegebenen Ablauf. |
| E | Die Übergabe als schrittweiser Arbeitszettel hebt sich deutlich von der Schalterliste ab. |
| F | Die Gestaltung setzt keinen universellen Veröffentlichungsmechanismus voraus. |

**Hier wäre eine dogmatische Entscheidung zwischen a und b fachlich falsch.**

Die Gestaltung muss vom technischen Veröffentlichungsweg abhängen. 5a ist mein Grundmuster für die Abfolge. Der Freigabebeleg von 5b gehört zwingend in den direkt verbundenen eBay-Weg.

| Tatsächlicher Vorgang | Zulässige Beschriftung | Nicht verwenden |
|---|---|---|
| Daten lokal vorbereitet | „Bereit zur Übergabe“ | „Veröffentlicht“ |
| Fremde App geöffnet | „Kleinanzeigen geöffnet“ | „Inserat online“ |
| Nutzer meldet Erfolg zurück | „Als veröffentlicht markiert“ | „Von Kleinanzeigen bestätigt“ |
| Direkte eBay-Freigabe | „Jetzt bei eBay veröffentlichen“ | „Alle veröffentlichen“ |
| Bestätigte erfolgreiche Veröffentlichung | „Bei eBay veröffentlicht“ | Vorzeitig angezeigter Erfolg |
| Unklarer Übermittlungsstatus | „Status prüfen“ | Blindes erneutes Absenden |

**Technische Einschränkung von 5a:** Die einzeln gezeigten Kopierhandlungen sind eine konservative Rückfalllösung, nicht das gewünschte Komfortniveau. Wo eine unterstützte strukturierte Übergabe möglich ist, sollte diese bevorzugt werden.

Außerdem überschreibt ein weiterer Kopiervorgang den vorherigen Inhalt der üblichen Systemzwischenablage. Zwei Knöpfe „Titel kopieren“ und „Text kopieren“ dürfen deshalb nicht den Eindruck erwecken, man könne beides nacheinander kopieren und anschließend unabhängig einfügen. Die endgültige Interaktion muss das berücksichtigen.

Ob und wie sich konkrete Börsen vorbefüllen lassen, ist hier **nicht verifiziert**.

### 3.6 Profil – Empfehlung 6a

| Kriterium | Begründung |
|---|---|
| A | Konto, Verbindungszustand, Sprache und Voreinstellungen sind unmittelbar erreichbar. |
| B | Werte stehen direkt neben oder unter ihren Bezeichnungen. |
| C | Eine echte Kontoverbindung wird sichtbar von einer reinen Übergabe unterschieden. |
| D | Die Einstellungsliste entspricht vertrauten iPhone-Konventionen. |
| E | Das Verbindungsblatt und die typografischen Kapitel bilden eine eigenständige Alternative zum Avatar-Menü. |
| F | Einzelne Einstellungen lassen sich unabhängig übersetzen, erweitern und testen. |

6b sieht interessanter aus, ist aber für acht Sprachen die riskantere Entscheidung. Veränderliche Satzteile, grammatische Fälle und eingebettete Bedienelemente werden bei Übersetzungen schnell zu einem Wartungsproblem.

**Ein Profilbild würde ich nicht einführen.** Die App verkauft keine soziale Identität. Ohne konkrete Funktion verbraucht ein Avatar nur die wertvollste Bildschirmfläche.

Bei Sprache und Region würde ich zudem drei Dinge technisch getrennt halten:

- Sprache der App.
- Sprache des Inserats.
- Markt beziehungsweise Währung der ausgewählten Börse.

Ein deutschsprachiger Schweizer Nutzer braucht nicht automatisch Europreise. Eine Änderung der Oberflächensprache darf keine bereits vorbereiteten Inserate stillschweigend umschreiben.

### 3.7 Abgleich mit den verbindlichen Gestaltungsregeln

Eigene visuelle Prüfung der Entwürfe gegen die gelieferten Bilder, keine unabhängige Designprüfung. Die Zahlen sind meine konservative Einordnung der erkennbaren Abweichungen.

**Aufbau:** H = Hauptelement, A = Anordnung, D = Diagrammart, K = Knöpfe, G = Gruppierung, T = Bildschirmaufteilung.

**Sichtbar:** F = Farbwelt, S = Schrift, O = Formen, I = Symbole, A = Startanordnung, W = Wortwahl.

| Variante | Aufbau anders | Anzahl | Sichtbar anders | Anzahl |
|---|---|---:|---|---:|
| 1a | H, A, K, G, T | 5/6 | F, S, O, I, A, W | 6/6 |
| 1b | H, A, K, G, T | 5/6 | F, S, O, I, A, W | 6/6 |
| 2a | H, A, K, G, T | 5/6 | F, S, O, I, A, W | 6/6 |
| 2b | H, A, K, G, T | 5/6 | F, S, O, I, A, W | 6/6 |
| 3a | H, A, K, G, T | 5/6 | F, S, O, A, W | 5/6 |
| 3b | H, A, K, G, T | 5/6 | F, S, O, A, W | 5/6 |
| 4a | H, A, K, G, T | 5/6 | F, S, O, A, W | 5/6 |
| 4b | H, A, K, G, T | 5/6 | F, S, O, A, W | 5/6 |
| 5a | H, A, D, K, G, T | 6/6 | F, S, O, I, A, W | 6/6 |
| 5b | H, A, D, K, G, T | 6/6 | F, S, O, I, A, W | 6/6 |
| 6a | H, A, K, G, T | 5/6 | F, S, O, I, A, W | 6/6 |
| 6b | H, A, K, G, T | 5/6 | F, S, O, I, A, W | 6/6 |

Die Diagrammart habe ich bewusst nur bei Bildschirm 5 als Abweichung gezählt. Wo weder Referenz noch Entwurf ein Diagramm besitzen, gibt es auch keinen Punkt für eine angeblich andere Diagrammart.

Beide Startvarianten tragen den Drucksteg und die angeschnittene Nummernfahne.

Noch wichtiger: Das Erfüllen dieser formalen Abweichungsregeln ist **kein Nachweis** für gute Bedienbarkeit oder eine erfolgreiche App-Store-Prüfung.

### 3.8 Abschließende Bauentscheidung

| Bildschirm | Bauen | Aus der anderen Variante übernehmen |
|---|---|---|
| 1 Start | **1a** | Wiedereinstieg als kompakter Hinweis bei unterbrochener Arbeit. |
| 2 Fotos | **2a** | Kontaktbogen bei mehreren Fotos. |
| 3 Inserate | **3a** | Aufgabenansicht von 3b im Filter „Offen“. |
| 4 Einzelinserat | **4b** | Preisblatt und vollständige Feldbearbeitung aus 4a. |
| 5 Veröffentlichen | **5a** | Verbindlicher Prüfbeleg von 5b bei direkter eBay-Veröffentlichung. |
| 6 Profil | **6a** | Hinweis, dass geänderte Vorgaben bestehende Entwürfe nicht verändern. |

**Vor Freigabe der Gestaltung würde ich vier Prüfungen verbindlich verlangen:**

1. **Stapeltest:** 40 Teile mit jeweils vier Inseraten, gemischten Zuständen und ähnlich benannten Artikeln.
2. **Lesbarkeitstest:** große iOS-Schriftstufen, längste tatsächlich unterstützte Übersetzungen, Tageslicht und kleine Bildschirmbreiten. Die statischen 390-px-Entwürfe allein belegen diese Eigenschaften nicht.
3. **Veröffentlichungstest:** Nutzer müssen ohne Erklärung sagen können, ob ein Inserat gerade vorbereitet, übergeben oder tatsächlich online ist.
4. **Verkaufstest:** Ein Gegenstand wird auf einer Börse verkauft, ist aber auf zwei anderen noch aktiv. Der Nutzer muss verstehen, welche weiteren Handlungen nötig sind und warum nur ein Verkauf verbucht wird.

Meine klare Position: **Wiederwert sollte wie ein verlässliches Werkzeug für einen ganzen Haushalt aussehen, nicht wie eine einzelne Marktplatz-App mit automatischer Texterstellung.** Der größte eigenständige Produktwert liegt in der Verwaltung vieler Gegenstände über mehrere Börsen hinweg. Genau das muss bereits auf dem ersten Bildschirm erkennbar sein.
