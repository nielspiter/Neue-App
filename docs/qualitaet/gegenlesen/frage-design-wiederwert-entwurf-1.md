# Gegenlesen: frage-design-wiederwert-entwurf-1

Stand: 2026-12-14 20:11 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-wiederwert-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/wiederwert-design/start-0-marktfuehrer.jpg docs/qualitaet/gegenlesen/eingabe/wiederwert-design/fotos-0-marktfuehrer.jpg docs/qualitaet/gegenlesen/eingabe/wiederwert-design/inserate-0-marktfuehrer.jpg docs/qualitaet/gegenlesen/eingabe/wiederwert-design/inserat-0-marktfuehrer.jpg docs/qualitaet/gegenlesen/eingabe/wiederwert-design/veroeffentlichen-0-marktfuehrer.jpg docs/qualitaet/gegenlesen/eingabe/wiederwert-design/profil-0-marktfuehrer.jpg · geschätzte Kosten: 0.85 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil – Doppelfalz

**Inspiration:** Ein sorgfältig geführtes Verkaufsbuch trifft auf die farbigen Registerstreifen einer Werkstattmappe – mit kräftigem Druckbild, sichtbaren Ordnungsprinzipien und Platz für handfeste Entscheidungen.

**Schriftpaar:** Literata für Überschriften und ausgewählte Geldbeträge, Source Sans 3 für Bedienung, Inserate, Tabellen und Zahlen. Beide sind nach meinem Kenntnisstand bei Google Fonts erhältlich.

```css
:root {
  --bg: #F5F5FA;
  --card: #FFFFFF;
  --ink: #1C192B;
  --sub: #514E63;
  --line: #858197;
  --hair: 1px;
  --ac: #512692;
  --onac: #FFFFFF;
  --ac2: #FFE064;
  --warn: #992F16;
  --ok: #17583F;
  --tint: #EBE5FA;
  --radius: 5px;
  --rule: 3px;
  --font: "Source Sans 3", system-ui, sans-serif;
  --font-head: "Literata", Georgia, serif;
  --font-num: "Source Sans 3", system-ui, sans-serif;
}
```

| Gestaltungsentscheidung | Umsetzung |
|---|---|
| Markenzeichen 1: Doppelfalz | Zwei kurze, schräg stehende parallele Striche vor dem Namen Wiederwert. Auch ohne Bildmarke wiedererkennbar. |
| Markenzeichen 2: Registerzunge | Gelber, angeschnittener Papierstreifen, der unmittelbar am linken Bildschirmrand beginnt. Bezeichnet den aktuellen Stapel oder Arbeitsabschnitt. |
| Hierarchie | Literata für die Sache, Source Sans 3 für die Handlung. Große Zahlen nur dort, wo die Zahl selbst eine Entscheidung auslöst. |
| Flächen | Wechsel zwischen durchgehenden Arbeitsflächen, offenen Listen, Satzspiegeln und kräftigen Trennstrichen. Keine schwebenden Karten. |
| Farbe | Violett für Handlungen, Gelb zur Orientierung, Dunkelrot für fehlende Angaben, Dunkelgrün ausschließlich für bestätigte Zustände. Status immer zusätzlich ausgeschrieben. |
| Bedienung | Ausgeschriebene Tätigkeiten statt rätselhafter Symbole. Angestrebte Berührungsflächen mindestens 44 × 44 pt. |
| Große Schrift | Relative Schriftgrößen, umbrechende Zeilen, vertikal scrollbar. Bei großer Systemschrift sollen nebeneinanderstehende Werte untereinander wechseln. |

**Einordnung der Verlässlichkeit:**

- **Sicher:** Die sechs gelieferten Vergleichsbilder und die Anforderungen des Auftrags. Der Vergleich bezieht sich auf diese Nachzeichnungen, nicht auf sämtliche gegenwärtigen Versionen der genannten Apps.
- **Aus dem Gedächtnis:** Schriftverfügbarkeit und die iOS-Empfehlung für Berührungsflächen. Die aktuellen Feldschemata und Veröffentlichungsmöglichkeiten der einzelnen Börsen habe ich nicht live verifiziert.
- **Entwurfsannahmen:** Alle nachfolgenden Beträge, Preisbegründungen, Stapelgrößen, Kontozustände und Inseratsdaten sind Beispieldaten, keine erhobenen Marktdaten. Die Illustrationen vertreten Nutzerfotos.
- **Wichtiger Widerspruch:** Ein fertiger Entwurf ist noch kein veröffentlichtes Inserat. Eine geöffnete Börsen-App ist erst recht kein Veröffentlichungsnachweis. Diese Zustände müssen auch technisch getrennt bleiben.

## 2. Zwölf Bildschirmvarianten

Die HTML-Blöcke setzen die Variablen aus Abschnitt 1 voraus. Jeder Block ist eigenständig in seine Bildschirmfläche einsetzbar. Die Bedienelemente sind statische Darstellungen; die Arbeitsflächen erlauben vertikales Scrollen. Die Varianten sind nicht im Browser gerendert oder mit allen acht Sprachen getestet.

### 1-a Arbeitsbuch: Anstelle von vier Zählkacheln bestimmt die nächste tatsächlich fehlende Angabe die Übersicht, darunter steht der zusammengehörige Stapel.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:48px 20px 40px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:12px;margin-bottom:20px">
      <b style="font:700 1.45rem var(--font-head)"><i style="display:inline-block;width:6px;height:21px;border-left:var(--rule) solid var(--ac);border-right:var(--rule) solid var(--ac);transform:skew(-18deg);margin-right:9px"></i>Wiederwert</b>
      <b style="color:var(--ac);padding:10px 0">Profil</b>
    </div>
    <div style="margin:0 -20px;padding:18px 20px 22px;background:var(--ac);color:var(--onac)">
      <b style="display:inline-block;margin-left:-20px;padding:6px 17px 6px 20px;background:var(--ac2);color:var(--ink);border-top-right-radius:var(--radius);border-bottom-right-radius:var(--radius)">Stapel Flur</b>
      <div style="font:700 1.9rem/1.2 var(--font-head);margin:15px 0 12px">2 Angaben fehlen</div>
      <b>Kinderfahrrad 16 Zoll</b>
      <div>Kleinanzeigen braucht die PLZ.</div>
      <b style="display:inline-block;background:var(--card);color:var(--ac);padding:12px 18px;margin-top:17px;border-radius:var(--radius)">PLZ ergänzen</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;margin-top:20px;gap:6px">
      <b style="font:700 1.3rem var(--font-head)">3 Teile im Stapel</b>
      <b style="color:var(--ac);padding:11px 0">Suchen</b>
    </div>
    <div style="color:var(--sub);font-size:1rem;padding-bottom:9px;border-bottom:var(--rule) solid var(--ink)">Preisvorschläge</div>
    <div style="padding:11px 0;border-bottom:var(--hair) solid var(--line)">
      <div style="display:flex;justify-content:space-between;gap:15px"><b>Kinderfahrrad 16 Zoll</b><b style="font-family:var(--font-num)">60 €</b></div>
      <span style="color:var(--warn)">PLZ fehlt</span> · 2 Börsen
    </div>
    <div style="padding:11px 0;border-bottom:var(--hair) solid var(--line)">
      <div style="display:flex;justify-content:space-between;gap:15px"><b>Lego Feuerwehr</b><b>25 €</b></div>
      <span style="color:var(--warn)">Versand fehlt</span> · 2 Börsen
    </div>
    <div style="padding:11px 0;border-bottom:var(--hair) solid var(--line)">
      <div style="display:flex;justify-content:space-between;gap:15px"><b>Winterjacke Gr. 40</b><b>18 €</b></div>
      <span style="color:var(--ok)">Bereit zur Prüfung</span> · 1 Börse
    </div>
    <div style="display:flex;flex-wrap:wrap;justify-content:space-between;align-items:center;gap:10px;margin:18px 0">
      <b style="background:var(--ac);color:var(--onac);padding:13px 16px;border-radius:var(--radius)">Teil aufnehmen</b>
      <b style="color:var(--ac);padding:12px 0">5 Inserate ansehen</b>
    </div>
    <div style="border-top:var(--rule) solid var(--ink);padding-top:13px;display:flex;justify-content:space-between;flex-wrap:wrap;gap:7px">
      <span>2 verkauft</span><b>83 € Einnahmen</b>
    </div>
    <div style="color:var(--ac);font-weight:700;padding:12px 0">1 online · Verkauf eintragen</div>
  </div>
</div>
```

### 1-b Verkaufsbuch: Die Übersicht beginnt mit einer Einnahmenabrechnung und ordnet die vorhandenen Teile anschließend nach Arbeitszustand statt nach einer einheitlichen Artikelliste.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:48px 20px 40px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:12px">
      <b style="font:700 1.45rem var(--font-head)"><i style="display:inline-block;width:6px;height:21px;border-left:var(--rule) solid var(--ac);border-right:var(--rule) solid var(--ac);transform:skew(-18deg);margin-right:9px"></i>Wiederwert</b>
      <b style="color:var(--ac);padding:11px 0">Profil</b>
    </div>
    <div style="padding:23px 0 17px;border-bottom:var(--rule) solid var(--ink)">
      <div style="color:var(--sub)">Einnahmen aus 2 Verkäufen</div>
      <div style="display:flex;justify-content:space-between;align-items:baseline;flex-wrap:wrap;gap:8px">
        <b style="font:700 3.6rem/1.25 var(--font-head);color:var(--ac)">83 €</b>
        <b style="color:var(--ac)">Verkäufe ansehen</b>
      </div>
    </div>
    <div style="margin:18px 0 24px">
      <b style="display:inline-block;background:var(--ac2);margin-left:-20px;padding:6px 17px 6px 20px;border-top-right-radius:var(--radius);border-bottom-right-radius:var(--radius)">Online · 1 Teil</b>
      <div style="padding:14px 0 4px;font:700 1.3rem var(--font-head)">Schreibtischlampe</div>
      <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:8px">
        <span>Für 12 € angeboten</span>
        <b style="color:var(--ac);padding:12px 0">Verkauf eintragen</b>
      </div>
    </div>
    <div style="margin:0 -20px;padding:16px 20px;background:var(--tint);display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:12px">
      <div><b style="font:700 1.4rem var(--font-head)">Stapel Flur</b><br>3 Teile · 5 Inserate</div>
      <b style="padding:13px 16px;background:var(--ac);color:var(--onac);border-radius:var(--radius)">Teil aufnehmen</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:13px;flex-wrap:wrap">
      <b style="color:var(--warn)">Noch zu ergänzen</b><b style="padding:12px 0;color:var(--ac)">Suchen</b>
    </div>
    <div style="border-top:var(--hair) solid var(--line);padding:11px 0;display:flex;justify-content:space-between;gap:12px">
      <div><b>Kinderfahrrad 16 Zoll</b><br>Kleinanzeigen · PLZ</div><b>60 €</b>
    </div>
    <div style="border-top:var(--hair) solid var(--line);padding:11px 0;display:flex;justify-content:space-between;gap:12px">
      <div><b>Lego Feuerwehr</b><br>eBay · Versand</div><b>25 €</b>
    </div>
    <div style="margin-top:12px;color:var(--ok);font-weight:700;padding-bottom:8px">Vollständig</div>
    <div style="border-top:var(--hair) solid var(--line);padding:11px 0;display:flex;justify-content:space-between;gap:12px">
      <div><b>Winterjacke Gr. 40</b><br>Vinted</div><b>18 €</b>
    </div>
    <div style="font-size:1rem;color:var(--sub)">Stapelpreise sind Schätzungen.</div>
    <b style="display:block;color:var(--ac);padding:15px 0">Alle 5 Inserate prüfen</b>
  </div>
</div>
```

### 2-a Fotoatelier: Ein großes, tatsächlich beurteilbares Titelbild und eine ausgeschriebene Börsenwahl ersetzen die kleinen Fotoplatzhalter und das vorzeitige Eingabeformular.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:48px 20px 40px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:8px">
      <b style="color:var(--ac);padding:10px 0">Zurück</b>
      <span style="color:var(--sub)">Stapel Flur</span>
    </div>
    <div style="font:700 1.75rem var(--font-head);margin:8px 0 15px">Fotos auswählen</div>
    <div style="background:var(--tint);position:relative">
      <svg viewBox="0 0 350 190" style="width:100%;display:block" aria-label="Beispielfoto eines Kinderfahrrads">
        <path d="M0 161H350" stroke="var(--line)" stroke-width="var(--hair)"/>
        <g fill="none" stroke="var(--ink)" stroke-width="var(--rule)">
          <circle cx="82" cy="115" r="46"/><circle cx="268" cy="115" r="46"/>
          <path d="M82 69V161M36 115H128M268 69V161M222 115H314" stroke="var(--line)" stroke-width="var(--hair)"/>
          <path d="M82 115L137 65L171 115ZM137 65L232 65L171 115M232 65L268 115" stroke="var(--ac)" stroke-width="7"/>
          <path d="M137 65L129 43M110 43H147M232 65L225 33H252M171 115L184 136H199"/>
          <circle cx="171" cy="115" r="12" fill="var(--ac2)"/>
        </g>
      </svg>
      <b style="position:absolute;left:0;top:0;padding:6px 12px;background:var(--ac2)">Titelbild</b>
    </div>
    <div style="display:flex;justify-content:space-between;flex-wrap:wrap;align-items:center;gap:8px;padding:7px 0">
      <span>1 von 4 Fotos</span>
      <b style="padding:11px 0;color:var(--ac)">Foto hinzufügen</b>
    </div>
    <div style="border-top:var(--rule) solid var(--ink);padding-top:14px;margin-top:4px">
      <b style="font:700 1.4rem var(--font-head)">Für welche Börsen?</b>
      <div style="font-size:1rem;color:var(--sub);margin:5px 0 6px">Je Börse entsteht ein eigener Entwurf.</div>
    </div>
    <label style="display:flex;align-items:center;gap:13px;min-height:46px;border-bottom:var(--hair) solid var(--line)">
      <input type="checkbox" checked style="accent-color:var(--ac);width:23px;height:23px"><b>Kleinanzeigen</b>
    </label>
    <label style="display:flex;align-items:center;gap:13px;min-height:46px;border-bottom:var(--hair) solid var(--line)">
      <input type="checkbox" checked style="accent-color:var(--ac);width:23px;height:23px"><b>eBay</b>
    </label>
    <label style="display:flex;align-items:center;gap:13px;min-height:46px;border-bottom:var(--hair) solid var(--line)">
      <input type="checkbox" style="accent-color:var(--ac);width:23px;height:23px">Vinted
    </label>
    <label style="display:flex;align-items:center;gap:13px;min-height:46px;border-bottom:var(--hair) solid var(--line)">
      <input type="checkbox" style="accent-color:var(--ac);width:23px;height:23px">willhaben
    </label>
    <label style="display:flex;align-items:center;gap:13px;min-height:46px">
      <input type="checkbox" style="accent-color:var(--ac);width:23px;height:23px">Ricardo
    </label>
    <div style="display:flex;align-items:center;flex-wrap:wrap;gap:12px;margin-top:16px">
      <b style="background:var(--ac);color:var(--onac);padding:14px 18px;border-radius:var(--radius)">2 Entwürfe anlegen</b>
      <span style="font-size:1rem;color:var(--sub)">Noch nicht online.</span>
    </div>
  </div>
</div>
```

### 2-b Kontaktbogen: Eine nummerierte Fotoreihe mit erklärten Bildrollen und eine getrennte Auftragsauswahl ersetzen das Formular aus leeren Feldern und Börsenpillen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:48px 20px 40px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere">
    <div style="display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:10px;margin-bottom:14px">
      <b style="color:var(--ac);padding:11px 0">Zurück</b>
      <b style="color:var(--ac);padding:11px 0">Hilfe zu Fotos</b>
    </div>
    <div style="font:700 1.75rem var(--font-head)">Ein neues Teil</div>
    <div style="margin:10px 0 19px;color:var(--sub)">Erst die Bilder. Die Angaben entstehen daraus im nächsten Schritt.</div>
    <div style="border-top:var(--rule) solid var(--ink);padding-top:13px;display:flex;justify-content:space-between;align-items:baseline;flex-wrap:wrap">
      <b>2 von 4 Fotos</b><b style="color:var(--ac)">Reihenfolge ändern</b>
    </div>
    <div style="display:flex;gap:12px;margin-top:13px;flex-wrap:wrap">
      <div style="flex:1;min-width:135px">
        <svg viewBox="0 0 160 120" style="display:block;width:100%;background:var(--tint)" aria-label="Fahrrad von der Seite">
          <g fill="none" stroke="var(--ink)" stroke-width="var(--rule)">
            <circle cx="35" cy="77" r="24"/><circle cx="128" cy="77" r="24"/>
            <path d="M35 77L61 47L80 77ZM61 47H109L80 77M109 47L128 77" stroke="var(--ac)"/>
            <path d="M61 47L57 33H46M109 47L105 23H120"/>
          </g>
        </svg>
        <div style="padding:8px 0"><b>1</b> · Titelbild</div>
      </div>
      <div style="flex:1;min-width:135px">
        <svg viewBox="0 0 160 120" style="display:block;width:100%;background:var(--tint)" aria-label="Nahaufnahme des Vorderrads">
          <g fill="none" stroke="var(--ink)" stroke-width="var(--rule)">
            <circle cx="96" cy="77" r="60"/>
            <path d="M96 17V120M36 77H156M53 34L139 120M139 34L53 120" stroke="var(--line)" stroke-width="var(--hair)"/>
            <path d="M43 0L96 77" stroke="var(--ac)" stroke-width="8"/>
            <circle cx="96" cy="77" r="8" fill="var(--ac2)"/>
          </g>
        </svg>
        <div style="padding:8px 0"><b>2</b> · Detail</div>
      </div>
    </div>
    <div style="display:flex;gap:22px;flex-wrap:wrap;color:var(--ac);font-weight:700;padding:10px 0 20px">
      <span>Fotografieren</span><span>Aus Mediathek</span>
    </div>
    <div style="background:var(--card);margin:0 -20px;padding:19px 20px;border-top:var(--rule) solid var(--ac)">
      <b style="font:700 1.35rem var(--font-head)">Börsen auswählen</b>
      <label style="display:flex;align-items:center;justify-content:space-between;gap:12px;min-height:53px;border-bottom:var(--hair) solid var(--line)">
        <b>Kleinanzeigen</b><input type="checkbox" checked style="width:24px;height:24px;accent-color:var(--ac)">
      </label>
      <label style="display:flex;align-items:center;justify-content:space-between;gap:12px;min-height:53px;border-bottom:var(--hair) solid var(--line)">
        <b>eBay</b><input type="checkbox" checked style="width:24px;height:24px;accent-color:var(--ac)">
      </label>
      <div style="padding:14px 0;color:var(--ac);font-weight:700">Weitere Börsen auswählen</div>
      <div style="color:var(--sub);font-size:1rem">Vinted, willhaben, Ricardo</div>
    </div>
    <div style="padding-top:17px;display:flex;justify-content:space-between;align-items:center;gap:12px;flex-wrap:wrap">
      <div><b>1 Teil</b><br>2 Börsen</div>
      <b style="background:var(--ac);color:var(--onac);padding:14px 17px;border-radius:var(--radius)">Entwürfe anlegen</b>
    </div>
    <div style="margin-top:12px;color:var(--sub);font-size:1rem">Veröffentlicht wird erst nach deiner Freigabe.</div>
  </div>
</div>
```

### 3-a Teileverzeichnis: Statt dasselbe Teil in gleichförmigen Entwurfskarten zu wiederholen, zeigt ein gegliedertes Verzeichnis je Teil die zugehörigen Börsen und deren individuellen Arbeitsstand.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:48px 20px 40px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:12px;color:var(--ac);font-weight:700;padding:10px 0">
      <span>Übersicht</span><span>Teil suchen</span>
    </div>
    <b style="display:inline-block;margin:14px 0 12px -20px;padding:6px 15px 6px 20px;background:var(--ac2);border-top-right-radius:var(--radius);border-bottom-right-radius:var(--radius)">Stapel Flur</b>
    <div style="font:700 1.75rem var(--font-head)">5 Inserate für 3 Teile</div>
    <div style="margin:10px 0 15px;display:flex;flex-wrap:wrap;gap:10px">
      <b style="color:var(--warn)">2 unvollständig</b><span>·</span><b style="color:var(--ok)">3 bereit</b>
    </div>
    <label style="display:flex;gap:12px;align-items:center;min-height:46px;margin-bottom:11px">
      <input type="checkbox" style="width:23px;height:23px;accent-color:var(--ac)">Nur fehlende Angaben
    </label>
    <div style="border-top:var(--rule) solid var(--ink)">
      <div style="display:flex;justify-content:space-between;gap:12px;padding:13px 0 7px;flex-wrap:wrap">
        <b style="font:700 1.18rem var(--font-head)">Kinderfahrrad 16 Zoll</b><b>60 €</b>
      </div>
      <div style="margin-left:9px;padding-left:13px;border-left:var(--rule) solid var(--ac)">
        <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:7px;min-height:47px;border-bottom:var(--hair) solid var(--line)">
          <span>Kleinanzeigen</span><b style="color:var(--warn)">PLZ ergänzen</b>
        </div>
        <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:7px;min-height:47px">
          <span>eBay</span><b style="color:var(--ok)">Bereit</b>
        </div>
      </div>
    </div>
    <div style="border-top:var(--rule) solid var(--ink);margin-top:15px">
      <div style="display:flex;justify-content:space-between;gap:12px;padding:13px 0 7px;flex-wrap:wrap">
        <b style="font:700 1.18rem var(--font-head)">Lego Feuerwehr</b><b>25 €</b>
      </div>
      <div style="margin-left:9px;padding-left:13px;border-left:var(--rule) solid var(--ac)">
        <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:7px;min-height:47px;border-bottom:var(--hair) solid var(--line)">
          <span>Kleinanzeigen</span><b style="color:var(--ok)">Bereit</b>
        </div>
        <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:7px;min-height:47px">
          <span>eBay</span><b style="color:var(--warn)">Versand ergänzen</b>
        </div>
      </div>
    </div>
    <div style="border-top:var(--rule) solid var(--ink);margin-top:15px">
      <div style="display:flex;justify-content:space-between;gap:12px;padding:13px 0 7px;flex-wrap:wrap">
        <b style="font:700 1.18rem var(--font-head)">Winterjacke Gr. 40</b><b>18 €</b>
      </div>
      <div style="margin-left:9px;padding-left:13px;border-left:var(--rule) solid var(--ac);display:flex;justify-content:space-between;align-items:center;min-height:47px;flex-wrap:wrap">
        <span>Vinted</span><b style="color:var(--ok)">Bereit</b>
      </div>
    </div>
    <div style="margin:16px 0;color:var(--sub);font-size:1rem">Beträge sind Preisvorschläge, keine Verkaufserlöse.</div>
    <b style="display:inline-block;padding:14px 18px;background:var(--ac);color:var(--onac);border-radius:var(--radius)">3 bereite Inserate prüfen</b>
  </div>
</div>
```

### 3-b Aufgabenliste: Die fehlenden Angaben stehen als unmittelbar bearbeitbare Aufgaben oberhalb einer getrennten Liste vollständiger Inserate, nicht in einer ungeordneten Kartenfolge.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:48px 20px 40px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;padding:10px 0;color:var(--ac);font-weight:700">
      <span>Stapel Flur</span><span>Nach Teil gruppieren</span>
    </div>
    <div style="font:700 1.85rem/1.25 var(--font-head);margin:17px 0 10px">Was noch fehlt</div>
    <div style="color:var(--sub)">5 Inserate · 3 Teile</div>
    <div style="margin:19px -20px 0;padding:18px 20px;background:var(--card);border-top:var(--rule) solid var(--warn)">
      <div style="display:flex;gap:14px;align-items:baseline">
        <b style="font:700 1.65rem var(--font-num);color:var(--warn)">01</b>
        <div style="flex:1">
          <b>PLZ für die Abholung</b>
          <div style="margin-top:6px">Kinderfahrrad 16 Zoll</div>
          <div style="color:var(--sub)">Kleinanzeigen · 60 €</div>
          <b style="display:inline-block;padding:12px 0;color:var(--ac)">PLZ eintragen</b>
        </div>
      </div>
      <div style="display:flex;gap:14px;align-items:baseline;border-top:var(--hair) solid var(--line);padding-top:13px">
        <b style="font:700 1.65rem var(--font-num);color:var(--warn)">02</b>
        <div style="flex:1">
          <b>Versandart auswählen</b>
          <div style="margin-top:6px">Lego Feuerwehr</div>
          <div style="color:var(--sub)">eBay · 25 €</div>
          <b style="display:inline-block;padding:12px 0;color:var(--ac)">Versand festlegen</b>
        </div>
      </div>
    </div>
    <div style="padding:20px 0 12px;border-bottom:var(--rule) solid var(--ink);display:flex;justify-content:space-between;align-items:baseline;gap:9px;flex-wrap:wrap">
      <b style="font:700 1.3rem var(--font-head)">Bereit zur Prüfung</b><b style="color:var(--ok)">3 Inserate</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;gap:12px;padding:11px 0;border-bottom:var(--hair) solid var(--line);flex-wrap:wrap">
      <div><b>Kinderfahrrad 16 Zoll</b><br>eBay</div><b>60 €</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;gap:12px;padding:11px 0;border-bottom:var(--hair) solid var(--line);flex-wrap:wrap">
      <div><b>Lego Feuerwehr</b><br>Kleinanzeigen</div><b>25 €</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;gap:12px;padding:11px 0;flex-wrap:wrap">
      <div><b>Winterjacke Gr. 40</b><br>Vinted</div><b>18 €</b>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;gap:12px;flex-wrap:wrap;margin-top:15px">
      <span style="font-size:1rem;color:var(--sub)">Preise geschätzt.</span>
      <b style="background:var(--ac);color:var(--onac);padding:13px 17px;border-radius:var(--radius)">3 Inserate prüfen</b>
    </div>
  </div>
</div>
```

### 4-a Prüfblatt: Das fehlende Pflichtfeld und die begründete Preisschätzung erhalten eigene Arbeitsbereiche vor den übrigen Börsenfeldern statt unter einem bildschirmfüllenden Foto zu verschwinden.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:48px 20px 40px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px">
      <b style="color:var(--ac);padding:11px 0">Inserate</b><b>Kleinanzeigen</b>
    </div>
    <div style="font:700 1.5rem/1.3 var(--font-head);margin:10px 0 13px">Kinderfahrrad 16 Zoll</div>
    <div style="margin:0 -20px;background:var(--card);padding:14px 20px 17px;border-top:var(--rule) solid var(--warn)">
      <b style="color:var(--warn)">Eine Pflichtangabe fehlt</b>
      <div style="margin:10px 0 7px">PLZ für die Abholung</div>
      <div style="display:flex;align-items:center;gap:12px;flex-wrap:wrap">
        <div style="flex:1;min-width:145px;border-bottom:var(--rule) solid var(--warn);padding:10px 6px;color:var(--sub);background:var(--bg)">PLZ eingeben</div>
        <b style="padding:12px 16px;background:var(--ac);color:var(--onac);border-radius:var(--radius)">Übernehmen</b>
      </div>
    </div>
    <div style="padding:17px 0 15px">
      <div style="display:flex;align-items:baseline;justify-content:space-between;flex-wrap:wrap;gap:10px">
        <b style="font:700 1.25rem var(--font-head)">Preisvorschlag</b><b style="color:var(--ac)">Ändern</b>
      </div>
      <div style="display:flex;align-items:baseline;gap:17px;flex-wrap:wrap;margin:6px 0">
        <b style="font:700 2.1rem var(--font-num);color:var(--ac)">60 € VB</b>
        <span>Spanne: 45–70 €</span>
      </div>
      <div style="color:var(--sub)">Schätzung für ein gebrauchtes 16-Zoll-Rad in gutem Zustand. Marke und Alter sind unbekannt.</div>
    </div>
    <div style="border-top:var(--rule) solid var(--ink);display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;padding:12px 0">
      <b style="font:700 1.2rem var(--font-head)">Inseratsangaben</b><b style="color:var(--ac)">2 Fotos ansehen</b>
    </div>
    <div style="padding:9px 0;border-bottom:var(--hair) solid var(--line)">
      <div style="color:var(--sub);font-size:1rem">Titel</div><b>Kinderfahrrad 16 Zoll</b>
    </div>
    <div style="padding:10px 0;border-bottom:var(--hair) solid var(--line)">
      <div style="color:var(--sub);font-size:1rem">Kategorie</div>Fahrräder &amp; Zubehör · Kinderfahrräder
    </div>
    <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap;padding:12px 0;border-bottom:var(--hair) solid var(--line)">
      <span style="color:var(--sub)">Zustand</span><b>Gut</b>
    </div>
    <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap;padding:12px 0;border-bottom:var(--hair) solid var(--line)">
      <span style="color:var(--sub)">Versand</span><b>Nur Abholung</b>
    </div>
    <div style="padding:12px 0">
      <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap"><span style="color:var(--sub)">Beschreibung</span><b style="color:var(--ac)">Bearbeiten</b></div>
      <div style="margin-top:6px">Gebrauchtes Kinderfahrrad mit 16-Zoll-Rädern. Normale Gebrauchsspuren. Besichtigung bei Abholung möglich.</div>
    </div>
    <b style="display:inline-block;color:var(--ac);padding:13px 0">Entwurf speichern und zurück</b>
  </div>
</div>
```

### 4-b Korrekturabzug: Das Inserat erscheint als zusammenhängender lesbarer Anzeigentext mit getrennten Bearbeitungsabschnitten und einer ausdrücklich als intern gekennzeichneten Preisberatung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:48px 20px 40px;font-size:1.125rem;line-height:1.35;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;flex-wrap:wrap;gap:8px;align-items:center">
      <b style="color:var(--ac);padding:10px 0">Zurück</b><span>Entwurf · Kleinanzeigen</span>
    </div>
    <div style="display:flex;align-items:center;flex-wrap:wrap;gap:12px;padding:13px 0 16px">
      <div style="flex:1;min-width:190px">
        <div style="font:700 1.6rem/1.25 var(--font-head)">Kinderfahrrad 16 Zoll</div>
        <b style="color:var(--ac);display:inline-block;padding-top:10px">Titel ändern</b>
      </div>
      <div style="width:91px;text-align:left">
        <svg viewBox="0 0 100 76" style="width:100%;display:block;background:var(--tint)" aria-label="Kinderfahrrad">
          <g fill="none" stroke="var(--ink)" stroke-width="var(--rule)">
            <circle cx="21" cy="47" r="15"/><circle cx="79" cy="47" r="15"/>
            <path d="M21 47L37 29L50 47ZM37 29H67L50 47M67 29L79 47" stroke="var(--ac)"/>
            <path d="M37 29L34 20H28M67 29L64 14H74"/>
          </g>
        </svg>
        <b style="color:var(--ac);font-size:1rem">2 Fotos</b>
      </div>
    </div>
    <div style="background:var(--card);margin:0 -20px;padding:17px 20px;border-top:var(--rule) solid var(--ink)">
      <div style="display:flex;align-items:baseline;justify-content:space-between;flex-wrap:wrap;gap:9px">
        <b style="font:700 1.9rem var(--font-num)">60 € VB</b>
        <b style="color:var(--ac)">Preis ändern</b>
      </div>
      <div style="margin:12px 0">Gebrauchtes Kinderfahrrad mit 16-Zoll-Rädern. Normale Gebrauchsspuren. Besichtigung bei Abholung möglich.</div>
      <b style="display:inline-block;color:var(--ac);padding:8px 0">Beschreibung bearbeiten</b>
      <div style="border-top:var(--hair) solid var(--line);margin-top:10px;padding-top:12px">
        <div style="color:var(--sub);font-size:1rem">Kategorie</div>
        <div>Fahrräder &amp; Zubehör · Kinderfahrräder</div>
      </div>
      <div style="display:flex;gap:20px;flex-wrap:wrap;margin-top:13px">
        <div><span style="color:var(--sub);font-size:1rem">Zustand</span><br><b>Gut</b></div>
        <div><span style="color:var(--sub);font-size:1rem">Versand</span><br><b>Nur Abholung</b></div>
      </div>
      <b style="display:inline-block;color:var(--ac);padding:12px 0 4px">Angaben ändern</b>
    </div>
    <div style="margin:18px 0;padding-left:14px;border-left:var(--rule) solid var(--ac)">
      <b>Nur für dich: Preisschätzung</b>
      <div style="font:700 1.3rem var(--font-num);margin:5px 0">45–70 €</div>
      <div style="color:var(--sub)">Guter Zustand und Radgröße sprechen für 60 €. Ohne Marke und Alter bleibt die Spanne breit.</div>
    </div>
    <div style="border-top:var(--rule) solid var(--warn);padding-top:13px">
      <b style="color:var(--warn)">Noch nicht vollständig</b>
      <div style="margin:6px 0 13px">Für die Abholung fehlt die Postleitzahl.</div>
      <b style="display:inline-block;padding:13px 18px;background:var(--ac);color:var(--onac);border-radius:var(--radius)">PLZ ergänzen</b>
    </div>
    <div style="color:var(--sub);font-size:1rem;margin-top:14px">Dieser Entwurf ist nicht veröffentlicht.</div>
  </div>
</div>
```

### 5-a Einzel-Freigabe: Statt eines Fortschrittsrings und eines pauschalen Veröffentlichungsbefehls erhält jede Börse eine eigene, ausdrücklich beschriftete Freigabe mit kontrollierbarer Zusammenfassung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:48px 20px 40px;font-size:1.125rem;line-height:1.35;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;padding:10px 0 19px">
      <b style="color:var(--ac)">Zurück zu den Inseraten</b><span>1 von 2</span>
    </div>
    <div style="display:flex;gap:7px;margin-bottom:22px" aria-label="Erste von zwei Börsen">
      <div style="flex:1;border-top:var(--rule) solid var(--ac)"></div>
      <div style="flex:1;border-top:var(--rule) solid var(--line)"></div>
    </div>
    <b style="display:inline-block;margin-left:-20px;padding:6px 17px 6px 20px;background:var(--ac2);border-top-right-radius:var(--radius);border-bottom-right-radius:var(--radius)">Jetzt: eBay</b>
    <div style="font:700 1.85rem/1.25 var(--font-head);margin:16px 0 10px">Inserat freigeben</div>
    <div style="color:var(--sub)">Dein eBay-Konto ist verbunden.</div>
    <div style="margin:21px -20px 0;background:var(--card);padding:20px;border-top:var(--rule) solid var(--ink)">
      <b style="font:700 1.3rem var(--font-head)">Kinderfahrrad 16 Zoll</b>
      <div style="display:flex;justify-content:space-between;align-items:baseline;gap:10px;flex-wrap:wrap;margin:13px 0 15px">
        <b style="font:700 2rem var(--font-num)">60 €</b><span>Festpreis</span>
      </div>
      <div style="display:flex;justify-content:space-between;flex-wrap:wrap;gap:10px;padding:12px 0;border-top:var(--hair) solid var(--line)">
        <span style="color:var(--sub)">Zustand</span><b>Gebraucht</b>
      </div>
      <div style="display:flex;justify-content:space-between;flex-wrap:wrap;gap:10px;padding:12px 0;border-top:var(--hair) solid var(--line)">
        <span style="color:var(--sub)">Lieferung</span><b>Nur Abholung</b>
      </div>
      <div style="display:flex;justify-content:space-between;flex-wrap:wrap;gap:10px;padding:12px 0;border-top:var(--hair) solid var(--line)">
        <span style="color:var(--sub)">Bilder</span><b>2 Fotos</b>
      </div>
      <b style="display:inline-block;padding:9px 0;color:var(--ac)">Ganzes Inserat prüfen</b>
    </div>
    <div style="margin:18px 0">
      <b>Was passiert beim Tippen?</b>
      <div style="margin-top:5px">Du beauftragst eBay, dieses Inserat zu veröffentlichen. Andere Börsen bleiben unberührt.</div>
    </div>
    <b style="display:inline-block;background:var(--ac);color:var(--onac);padding:15px 18px;border-radius:var(--radius)">Bei eBay veröffentlichen</b>
    <div style="padding:13px 0;color:var(--ac);font-weight:700">Für später aufheben</div>
    <div style="margin-top:12px;padding-top:14px;border-top:var(--hair) solid var(--line)">
      <span style="color:var(--sub)">Danach · 2 von 2</span>
      <div style="margin:5px 0"><b>Kleinanzeigen</b></div>
      <span>Dort selbst prüfen und abschicken.</span>
    </div>
  </div>
</div>
```

### 5-b Übergabezettel: Eine offene Reihenfolge mit belegten Zuständen und einem eigenen Übergabeabschnitt ersetzt die irreführende Kombination aus Börsenschaltern und allgemeinem Sendevorgang.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:48px 20px 40px;font-size:1.125rem;line-height:1.35;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:12px;padding:10px 0 17px">
      <b style="color:var(--ac)">Inserate</b><span>2 Börsen</span>
    </div>
    <div style="font:700 1.65rem/1.25 var(--font-head)">Kinderfahrrad 16 Zoll</div>
    <div style="margin-top:7px;color:var(--sub)">Veröffentlichen · 60 €</div>
    <div style="margin-top:21px;padding:15px 0;border-top:var(--rule) solid var(--ink);display:flex;gap:15px;align-items:baseline">
      <b style="font:700 1.5rem var(--font-num);color:var(--ok)">01</b>
      <div style="flex:1">
        <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap">
          <b>eBay</b><b style="color:var(--ok)">Online</b>
        </div>
        <div style="margin-top:5px;color:var(--sub)">Von eBay bestätigt.</div>
        <b style="display:inline-block;color:var(--ac);padding:11px 0 2px">Inserat ansehen</b>
      </div>
    </div>
    <div style="margin:3px -20px 0;padding:17px 20px;background:var(--card);border-top:var(--rule) solid var(--ac)">
      <div style="display:flex;gap:15px;align-items:baseline">
        <b style="font:700 1.5rem var(--font-num);color:var(--ac)">02</b>
        <div style="flex:1">
          <b style="font:700 1.25rem var(--font-head)">Kleinanzeigen</b>
          <div style="margin-top:5px;color:var(--warn);font-weight:700">Noch nicht veröffentlicht</div>
        </div>
      </div>
      <div style="margin:16px 0 12px">Öffne Kleinanzeigen. Prüfe dort die Angaben und schicke das Inserat selbst ab.</div>
      <div style="background:var(--tint);padding:12px 14px">
        <b>Für die Übergabe</b>
        <div style="display:flex;justify-content:space-between;align-items:center;gap:8px;flex-wrap:wrap;margin-top:6px">
          <span>Titel und Text</span><b style="color:var(--ac);padding:11px 0">Kopieren</b>
        </div>
        <div style="display:flex;justify-content:space-between;align-items:center;gap:8px;flex-wrap:wrap;border-top:var(--hair) solid var(--line)">
          <span>2 Fotos</span><b style="color:var(--ac);padding:11px 0">Fotos sichern</b>
        </div>
      </div>
      <b style="display:inline-block;background:var(--ac);color:var(--onac);padding:14px 17px;border-radius:var(--radius);margin-top:17px">Kleinanzeigen öffnen</b>
      <div style="font-size:1rem;color:var(--sub);margin-top:10px">Das Öffnen veröffentlicht noch nichts.</div>
    </div>
    <div style="padding:19px 0 13px">
      <b style="font:700 1.2rem var(--font-head)">Schon abgeschickt?</b>
      <div style="margin:8px 0 12px">Bestätige das erst, wenn dein Inserat bei Kleinanzeigen online ist.</div>
      <b style="display:inline-block;color:var(--ac);padding:11px 15px;border:var(--rule) solid var(--ac);border-radius:var(--radius)">Als veröffentlicht markieren</b>
    </div>
    <b style="display:inline-block;color:var(--ac);padding:11px 0">Später fortsetzen</b>
  </div>
</div>
```

### 6-a Verbindungsbuch: Statt Avatar und allgemeiner Menüpunkte stehen der tatsächliche Verbindungsweg jeder Börsenart und die verfügbaren Voreinstellungen unmittelbar im Profil.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:48px 20px 40px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:12px;padding:10px 0 17px">
      <b style="color:var(--ac)">Übersicht</b><span>Wiederwert</span>
    </div>
    <div style="font:700 1.9rem var(--font-head)">Mein Profil</div>
    <div style="margin:11px 0 19px;color:var(--sub)">Börsen, Sprache und Vorgaben für neue Inserate.</div>
    <div style="margin:0 -20px;background:var(--card);padding:18px 20px;border-top:var(--rule) solid var(--ac)">
      <b style="font:700 1.3rem var(--font-head)">Direkt verbunden</b>
      <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;padding:15px 0">
        <div><b style="font-size:1.3rem">eBay</b><br><span style="color:var(--ok)">Verbindung aktiv</span></div>
        <b style="color:var(--ac);padding:11px 0">Verwalten</b>
      </div>
      <div style="padding:11px 0 0;border-top:var(--hair) solid var(--line);color:var(--sub)">Du meldest dich bei eBay an. Wiederwert benötigt dein Passwort nicht.</div>
    </div>
    <div style="padding:20px 0 17px">
      <b style="font:700 1.3rem var(--font-head)">Übergabe an die Börse</b>
      <div style="margin:11px 0"><b>Kleinanzeigen, Vinted, willhaben, Ricardo</b></div>
      <div style="color:var(--sub)">Keine Kontoverbindung nötig. Du prüfst und veröffentlichst in der jeweiligen App oder auf der Webseite.</div>
    </div>
    <div style="border-top:var(--rule) solid var(--ink);padding-top:14px">
      <b style="font:700 1.3rem var(--font-head)">Voreinstellungen</b>
      <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;padding:15px 0;border-bottom:var(--hair) solid var(--line)">
        <span>Land</span><b style="color:var(--ac)">Deutschland</b>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;padding:15px 0;border-bottom:var(--hair) solid var(--line)">
        <span>App-Sprache</span><b style="color:var(--ac)">Deutsch</b>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;padding:15px 0;border-bottom:var(--hair) solid var(--line)">
        <span>Versand</span><b style="color:var(--ac)">Je Teil fragen</b>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;padding:15px 0">
        <span>Börsen vorwählen</span><b style="color:var(--ac)">2 ausgewählt</b>
      </div>
    </div>
    <div style="border-top:var(--rule) solid var(--ink);padding:17px 0;display:flex;gap:22px;flex-wrap:wrap;color:var(--ac);font-weight:700">
      <span>Abo verwalten</span><span>Datenschutz</span><span>Hilfe</span>
    </div>
  </div>
</div>
```

### 6-b Verkaufsregeln: Eine direkt bearbeitbare Zusammenfassung der persönlichen Verkaufsvorgaben ersetzt das zentrale Profilbild und die gleichrangige Navigation durch Untermenüs.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:48px 20px 40px;font-size:1.125rem;line-height:1.35;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;padding:10px 0 19px">
      <b style="color:var(--ac)">Zurück</b><b>Profil</b>
    </div>
    <div style="font:700 1.8rem/1.25 var(--font-head)">So verkaufe ich</div>
    <div style="margin:13px 0 20px;color:var(--sub)">Diese Angaben gelten für neue Entwürfe. Du kannst sie jederzeit ändern.</div>
    <div style="margin:0 -20px;padding:17px 20px 20px;background:var(--tint)">
      <div style="color:var(--sub)">Land und Währung</div>
      <div style="display:flex;justify-content:space-between;align-items:baseline;flex-wrap:wrap;gap:9px;margin-top:5px">
        <b style="font:700 1.25rem var(--font-head)">Deutschland · EUR</b>
        <b style="color:var(--ac);padding:9px 0">Ändern</b>
      </div>
      <div style="border-top:var(--hair) solid var(--line);margin-top:10px;padding-top:12px">Sprache der App</div>
      <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;margin-top:4px">
        <b style="font-size:1.25rem">Deutsch</b>
        <b style="color:var(--ac);padding:10px 0">Sprache wählen</b>
      </div>
    </div>
    <div style="padding:17px 0 15px">
      <b style="font:700 1.3rem var(--font-head)">Meine Börsen</b>
      <div style="margin:9px 0 12px">Bei neuen Teilen bereits ausgewählt:</div>
      <div style="border-left:var(--rule) solid var(--ac);padding-left:14px">
        <b>Kleinanzeigen</b>
        <div style="color:var(--sub)">Übergabe an App oder Webseite</div>
        <div style="margin-top:13px"><b>eBay</b> · <span style="color:var(--ok)">Verbunden</span></div>
        <div style="color:var(--sub)">Direkt nach deiner Freigabe</div>
      </div>
      <div style="display:flex;gap:19px;flex-wrap:wrap;color:var(--ac);font-weight:700;padding:14px 0 5px">
        <span>Auswahl ändern</span><span>eBay verwalten</span>
      </div>
    </div>
    <div style="border-top:var(--rule) solid var(--ink);padding:14px 0">
      <b style="font:700 1.25rem var(--font-head)">Versandvorgabe</b>
      <label style="display:flex;align-items:center;gap:12px;min-height:47px;margin-top:8px">
        <input type="radio" name="versand6b" checked style="width:22px;height:22px;accent-color:var(--ac)"><b>Für jedes Teil neu fragen</b>
      </label>
      <label style="display:flex;align-items:center;gap:12px;min-height:47px">
        <input type="radio" name="versand6b" style="width:22px;height:22px;accent-color:var(--ac)">Abholung vorwählen
      </label>
    </div>
    <div style="border-top:var(--hair) solid var(--line);padding:14px 0;color:var(--sub);font-size:1rem">Keine Börsenpasswörter in Wiederwert. Keine automatische Veröffentlichung.</div>
    <div style="display:flex;gap:19px;flex-wrap:wrap;color:var(--ac);font-weight:700;padding:12px 0">
      <span>Abo</span><span>Datenschutz</span><span>Hilfe</span>
    </div>
  </div>
</div>
```

## 3. Empfehlung je Bildschirm

### Bewertungsverfahren

**Meine fachliche Einschätzung, keine gemessenen Nutzerdaten.** Je Kriterium 1–5 Punkte. Gewichtung exakt nach Auftrag. Die gewichtete Gesamtwertung beträgt maximal 100 Punkte.

| Kriterium | Gewicht | 5 Punkte bedeuten |
|---|---:|---|
| A – Hauptaufgabe schnell | 25 % | Richtiger nächster Schritt ohne unnötige Suche oder Eingabe. |
| B – Lesbar | 20 % | Klare Hierarchie, verständliche Sprache und belastbare Orientierung bei eingeschränktem Sehvermögen. |
| C – Ehrlich | 15 % | Schätzung, Entwurf, Freigabe und tatsächliche Veröffentlichung sind unmissverständlich getrennt. |
| D – Vertrauter Ablauf | 10 % | Bekannte Bedienmuster ohne überraschenden Zustandswechsel. |
| E – Eigenständig | 20 % | Erkennbar eigene visuelle und strukturelle Lösung statt umgefärbter Vorlage. |
| F – Baubar und robust | 10 % | Beherrschbare Zustandslogik, Übersetzbarkeit und Eignung für größere Datenmengen. |

| Bildschirm | Variante | A | B | C | D | E | F | Gesamt |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 1 Start | **a Arbeitsbuch** | 5 | 5 | 5 | 4 | 5 | 4 | **96** |
| | b Verkaufsbuch | 4 | 4 | 5 | 4 | 5 | 4 | 87 |
| 2 Fotos | **a Fotoatelier** | 5 | 5 | 5 | 5 | 4 | 5 | **96** |
| | b Kontaktbogen | 4 | 4 | 5 | 4 | 5 | 4 | 87 |
| 3 Inserate | **a Teileverzeichnis** | 5 | 5 | 5 | 5 | 5 | 4 | **98** |
| | b Aufgabenliste | 5 | 4 | 5 | 4 | 5 | 3 | 90 |
| 4 Ein Inserat | **a Prüfblatt** | 5 | 5 | 5 | 4 | 4 | 4 | **92** |
| | b Korrekturabzug | 4 | 5 | 5 | 4 | 5 | 4 | 91 |
| 5 Veröffentlichen | a Einzel-Freigabe | 5 | 5 | 5 | 5 | 4 | 4 | 94 |
| | **b Übergabezettel** | 5 | 5 | 5 | 4 | 5 | 4 | **96** |
| 6 Profil | **a Verbindungsbuch** | 5 | 5 | 5 | 5 | 4 | 5 | **96** |
| | b Verkaufsregeln | 4 | 5 | 5 | 4 | 5 | 4 | 91 |

### 1. Start – Empfehlung: a, Arbeitsbuch

| Kriterium | Begründung |
|---|---|
| A | Der Nutzer kann die nächste fehlende Angabe direkt ergänzen. Er muss nicht erst herausfinden, was die Zahl in einer Statuskachel bedeutet. |
| B | Die große, kontrastreiche Arbeitsfläche führt den Blick. Die Teile darunter bleiben als offene Liste lesbar. |
| C | Einnahmen stehen getrennt von geschätzten Angebotspreisen. |
| D | Übersicht, konkrete nächste Aufgabe, Teileliste und Aufnahme entsprechen dem tatsächlichen Arbeitsablauf. |
| E | Doppelfalz, Registerzunge, violette Arbeitsfläche und buchartige Liste ergeben ein eigenes Startbild. |
| F | Die Auswahl der nächsten Aufgabe erfordert eine eindeutige Priorisierung. Die Darstellung selbst ist unkompliziert. |

**Strenges Urteil:** Die Einnahmen als dominantes Hauptelement von 1-b sind verführerisch, aber für neue Nutzer die falsche Entscheidung. Ein großes „0 €“ macht das Produkt beim ersten Öffnen schlechter. Wiederwert soll zunächst Arbeit abnehmen, nicht fehlende Verkaufserfolge vorführen.

**Für die Umsetzung:** Bei einem neuen Konto übernimmt „Erstes Teil fotografieren“ den Platz der nächsten Aufgabe. Bei einem vollständigen Stapel erscheint „Bereite Inserate prüfen“. Bei 40 Teilen zeigt der Start nur einen begrenzten Ausschnitt und einen klaren Zugang zur vollständigen Liste.

### 2. Fotos und Börsen – Empfehlung: a, Fotoatelier

| Kriterium | Begründung |
|---|---|
| A | Foto beurteilen, Börsen ankreuzen, Entwürfe erhalten. Keine zusätzlichen Formulare vor der eigentlichen Leistung. |
| B | Das größere Bild erleichtert die Beurteilung von Ausschnitt, Schärfe und sichtbaren Mängeln. |
| C | „Entwürfe anlegen“ beschreibt die Wirkung des Knopfs. „Weiter“ tut das nicht. |
| D | Kontrollkästchen sind eine vertraute Mehrfachauswahl; alle verfügbaren Börsen sind unmittelbar sichtbar. |
| E | Fotoatelier statt Artikelstammdatenformular. Eigenständig, ohne die Bedienung künstlich neu zu erfinden. |
| F | Eine einfache Liste mit unabhängigen Auswahlzuständen lässt sich robust erweitern und übersetzen. |

**Strenges Urteil:** 2-b sieht redaktionell interessanter aus, verlangt aber mehr Aufmerksamkeit und versteckt weitere Börsen. Das ist bei einem Werkzeug, das mehrfach hintereinander verwendet wird, kein guter Tausch.

**Für die Umsetzung:** Die Börsen des vorherigen Teils dürfen vorgewählt werden, sofern die Auswahl jederzeit sichtbar ist. Nicht ungefragt dieselbe Auswahl für jedes Produkt übernehmen. Eine Winterjacke hat andere sinnvolle Zielbörsen als ein Kinderfahrrad.

### 3. Inserate – Empfehlung: a, Teileverzeichnis

| Kriterium | Begründung |
|---|---|
| A | Eine Sache erscheint genau einmal als übergeordneter Eintrag. Die fehlende Information lässt sich unmittelbar der richtigen Börse zuordnen. |
| B | Die eingerückten Börsenzeilen und kräftigen Teiltrenner erzeugen eine verständliche Eltern-Kind-Beziehung. |
| C | „Bereit“ bezeichnet einen vollständigen Entwurf, nicht ein bereits veröffentlichtes Angebot. |
| D | Der Privatverkäufer denkt zunächst an sein Fahrrad und danach an die einzelnen Börsen. Die Oberfläche folgt diesem mentalen Modell. |
| E | Hierarchisches Verzeichnis statt mehrfach wiederholter Inseratskarten. Der strukturelle Abstand zur Vorlage ist erheblich. |
| F | Bis zu 40 Teile mit je vier Börsen erfordern einklappbare Gruppen, Filter und zuverlässige Rückkehr zur zuletzt bearbeiteten Stelle. |

**Das ist der wichtigste Bildschirm des Produkts.** Eine hübsche Startseite kann eine unbrauchbare Stapelverwaltung nicht retten.

Bei 40 Teilen und vier Börsen entstehen bis zu **160 Inserate**. Das ist rechnerisch sicher aus dem Auftrag ableitbar. Eine flache Kartenliste ist dafür keine ernsthafte Lösung.

Für die Serienversion würde ich ergänzen:

- Standardmäßig unvollständige Teile aufklappen, vollständige zusammenfassen.
- Filter „Nur fehlende Angaben“ mit beibehaltener Teilgruppierung.
- Weitere Filter für Börse und Veröffentlichungszustand.
- Fast identische Angaben nach ausdrücklicher Bestätigung auf weitere Börsen übertragen.
- Abweichende Börsenpreise direkt an der jeweiligen Börsenzeile zeigen. Den gemeinsamen Preis am Teil nur dann zeigen, wenn er tatsächlich gemeinsam gilt.

Die Aufgabenansicht aus 3-b eignet sich als **zusätzliche Arbeitsansicht**, nicht als einzige Informationsarchitektur.

### 4. Ein Inserat – Empfehlung: a, Prüfblatt

| Kriterium | Begründung |
|---|---|
| A | Das blockierende Pflichtfeld steht dort, wo der Nutzer nach dem Antippen von „PLZ ergänzen“ landet. |
| B | Preis, Schätzspanne, Begründung und Börsenfelder sind unterscheidbar, ohne eine Vielzahl grauer Eingabeflächen zu erzeugen. |
| C | Die Einschätzung nennt ihre Unsicherheit. Der Nutzer kann den Angebotspreis selbst festlegen. |
| D | Bearbeiten nach Feldern entspricht der vertrauten Arbeit mit einem Inserat. |
| E | Das Prüfblatt ist eigenständig, wenn auch gestalterisch weniger charakteristisch als 4-b. |
| F | Unterschiedliche Pflichtfelder lassen sich in einer datengetriebenen Feldstruktur darstellen. Freitext und Sonderfelder brauchen trotzdem eigene Komponenten. |

**Die Entscheidung ist hier knapp.** 4-b ist die bessere Leseansicht. 4-a ist die bessere Arbeitsansicht.

Der Nutzer kommt aber überwiegend aus einer konkreten Aufgabe. Wer „Versand ergänzen“ antippt, darf nicht erst eine vollständige Anzeige lesen müssen.

**Wichtig zur Preislogik:** „45–70 €“ ist nicht automatisch eine ehrliche Schätzung, nur weil es eine Spanne ist. Die Spanne muss fachlich begründet sein. Wenn Wiederwert weder Marke noch Modell zuverlässig kennt, muss genau diese Unsicherheit genannt werden. Keine erfundenen Vergleichsverkäufe, keine behaupteten Marktpreise ohne passende Datenbasis, keine dekorativen Genauigkeitsprozente.

Die Preisbegründung aus 4-b würde ich deshalb in 4-a ausdrücklich mit **„Nur für dich“** kennzeichnen. Sie darf nicht versehentlich Teil der öffentlichen Beschreibung werden.

### 5. Veröffentlichen – Empfehlung: b, Übergabezettel

| Kriterium | Begründung |
|---|---|
| A | Der Nutzer erkennt die aktuelle Börse, bereits abgeschlossene Schritte und die noch erforderliche Handlung. |
| B | Nummerierte Stationen mit ausgeschriebenen Zuständen sind verständlicher als ein Fortschrittsring mit unbekannter Bedeutung. |
| C | Öffnen, Übergeben, Abschicken und bestätigtes Veröffentlichen bleiben getrennte Ereignisse. |
| D | Der Wechsel zwischen Wiederwert und einer anderen App benötigt etwas Erklärung, wird aber konkret angekündigt. |
| E | Der Übergabezettel ist eine eigene Darstellung, die unmittelbar aus der besonderen Funktionsweise des Produkts entsteht. |
| F | Die Oberfläche ist gut baubar. Anspruchsvoll ist die korrekte Wiederaufnahme nach einem App-Wechsel oder einer unterbrochenen Freigabe. |

**Hier widerspreche ich der Vergleichsvorlage am entschiedensten.** Ein globaler Knopf „Jetzt veröffentlichen“ wäre bei gemischten Veröffentlichungswegen ein falsches Leistungsversprechen.

Die Varianten zeigen bewusst zwei unterschiedliche Zustände. Meine Empfehlung ist das Ablaufmodell aus **5-b**, mit dem eindeutigen direkten Freigabeknopf aus **5-a**, sobald eBay die aktive Station ist.

Die folgende Zustandsunterscheidung ist eine **Produktempfehlung**, keine behauptete Vorgabe der Börsen:

| Tatsächliches Ereignis | Angezeigter Zustand | Nicht anzeigen |
|---|---|---|
| Pflichtfelder vollständig | Bereit zur Prüfung | Online |
| Nutzer hat die externe Börse geöffnet | Börse geöffnet | Veröffentlicht |
| Nutzer hat die Angaben kopiert | Angaben kopiert | Erfolgreich eingestellt |
| Direkte Veröffentlichung angefordert, Antwort ausstehend | Bestätigung ausstehend | Online |
| Direkte Veröffentlichung technisch bestätigt | Online · von eBay bestätigt | Nur „Fertig“ |
| Nutzer bestätigt externe Veröffentlichung | Online · von dir bestätigt | Von der Börse bestätigt |
| Technischer Ausgang ungeklärt | Status prüfen | Fehlgeschlagen oder Online ohne Beleg |

**Zusätzliche Pflicht für ein glaubwürdiges Produkt:** Nach dem Verkauf eines Teils müssen die übrigen aktiven Inserate desselben Teils sichtbar werden. Wiederwert soll den Nutzer beim Beenden dieser Inserate unterstützen, aber niemals deren erfolgreiche Entfernung behaupten, solange sie nicht bestätigt ist.

### 6. Profil – Empfehlung: a, Verbindungsbuch

| Kriterium | Begründung |
|---|---|
| A | Die wichtigste Vertrauensfrage – welche Börsen tatsächlich verbunden sind – wird ohne weiteres Untermenü beantwortet. |
| B | Drei klare inhaltliche Bereiche statt einer Folge gleich aussehender Einstellungszeilen. |
| C | Die Oberfläche suggeriert keine nicht vorhandene Kontoverbindung. Die Passwortgrenze wird verständlich erklärt. |
| D | Land, Sprache, Versand und Kontoverwaltung bleiben an einem erwartbaren Ort. |
| E | Die Gliederung nach tatsächlicher Funktionsweise unterscheidet sich deutlich vom austauschbaren Avatar-Profil. |
| F | Die Verbindung eines Kontos und die Voreinstellung einer Börse können unabhängig voneinander verwaltet werden. |

**Strenges Urteil:** 6-b ist die angenehmere Verkaufsberatung, aber das schwächere Profil. Es beantwortet weniger zuverlässig die Frage, welche Berechtigungen Wiederwert tatsächlich besitzt.

Land, App-Sprache, Inseratssprache und Währung dürfen außerdem nicht zu einer einzigen Einstellung zusammenfallen. Ein Nutzer in der Schweiz kann beispielsweise eine deutsche Oberfläche und französische Inserate benötigen. Die konkrete Sprachunterstützung der Börsen ist separat zu verifizieren.

### Abgleich mit den verbindlichen Gestaltungsregeln

Die folgenden Einordnungen sind meine gestalterische Prüfung anhand der gelieferten Vergleichsbilder, keine automatisierte Bildähnlichkeitsmessung.

Abkürzungen für den Aufbau: **H** Hauptelement, **A** Anordnung, **D** Diagrammart, **K** Hauptknöpfe, **G** Gruppierung, **T** Bildschirm-Aufteilung.

Abkürzungen für sichtbare Merkmale: **F** Farbwelt, **S** Schrift, **O** Formen, **Y** Symbole, **R** Startanordnung, **W** Wortwahl.

| Variante | Veränderte Aufbaupunkte | Anzahl | Veränderte sichtbare Punkte | Anzahl |
|---|---|---:|---|---:|
| 1-a | H, A, K, G, T | 5/6 | F, S, O, Y, R, W | 6/6 |
| 1-b | H, A, K, G, T | 5/6 | F, S, O, Y, R, W | 6/6 |
| 2-a | H, A, K, G, T | 5/6 | F, S, O, Y, R, W | 6/6 |
| 2-b | H, A, K, G, T | 5/6 | F, S, O, Y, R, W | 6/6 |
| 3-a | H, A, K, G, T | 5/6 | F, S, O, R, W | 5/6 |
| 3-b | H, A, K, G, T | 5/6 | F, S, O, R, W | 5/6 |
| 4-a | H, A, K, G, T | 5/6 | F, S, O, R, W | 5/6 |
| 4-b | H, A, K, G, T | 5/6 | F, S, O, R, W | 5/6 |
| 5-a | H, A, D, K, G, T | 6/6 | F, S, O, Y, R, W | 6/6 |
| 5-b | H, A, D, K, G, T | 6/6 | F, S, O, Y, R, W | 6/6 |
| 6-a | H, A, G, T | 4/6 | F, S, O, Y, R, W | 6/6 |
| 6-b | H, A, K, G, T | 5/6 | F, S, O, Y, R, W | 6/6 |

Eine Diagrammart habe ich nur dort als verändert gewertet, wo die Vergleichsvorlage tatsächlich eine entsprechende Fortschrittsdarstellung besitzt.

**Endauswahl: 1-a → 2-a → 3-a → 4-a → 5-b → 6-a.**

Der entscheidende eigenständige Produktgedanke ist nicht die violette Farbe, sondern die durchgängige Unterscheidung zwischen **Teil, Inserat, fehlender Angabe, Freigabe und tatsächlichem Verkauf**. Genau daran sollte Wiederwert erkennbar besser sein als eine gewöhnliche Marktplatz-App.
