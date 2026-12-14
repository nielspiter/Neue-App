# Gegenlesen: frage-design-wiederwert-entwurf-1

Stand: 2026-12-14 18:44 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-wiederwert-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/wiederwert-design/start-0-marktfuehrer.jpg docs/qualitaet/gegenlesen/eingabe/wiederwert-design/fotos-0-marktfuehrer.jpg docs/qualitaet/gegenlesen/eingabe/wiederwert-design/inserate-0-marktfuehrer.jpg docs/qualitaet/gegenlesen/eingabe/wiederwert-design/inserat-0-marktfuehrer.jpg docs/qualitaet/gegenlesen/eingabe/wiederwert-design/veroeffentlichen-0-marktfuehrer.jpg docs/qualitaet/gegenlesen/eingabe/wiederwert-design/profil-0-marktfuehrer.jpg · geschätzte Kosten: 0.89 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil

### Satz & Stapel

**Inspiration:** Die nummerierten Auftragszettel einer Druckerei treffen auf das übersichtlich gesetzte Kassenbuch eines guten Antiquariats.

| Merkmal | Entscheidung |
|---|---|
| Schriftpaar | **Bitter** für Überschriften und Preise, **Source Sans 3** für Bedienung, Erklärungen und Formularfelder. Beide bei Google Fonts. |
| Farbwelt | Papierweiß mit leicht violettem Einschlag, dunkle Druckfarbe, konzentriertes Pflaumenviolett, leuchtendes Etikettengelb. |
| Markenzeichen 1 | **Die Losnummer:** ein leicht schräg geschnittener gelber Nummernzettel. Die Nummer bleibt einem Teil durch alle Arbeitsschritte erhalten. |
| Markenzeichen 2 | **Der Wertstrich:** eine kräftige Drucklinie mit einer zweiten, feineren Linie darunter. Trennt Arbeitsbereiche und Geldbeträge. |
| Zusätzliches Erkennungsmerkmal | Preise in kräftiger Serifenschrift mit gleich breiten Ziffern. Geld sieht anders aus als Bedienung. |
| Flächen | Zusammenhängende Arbeitsflächen statt Kartenstapel. Farbe kennzeichnet die gerade anstehende Entscheidung. |
| Bedienung | Text statt rätselhafter Symbole. Primäraktionen mindestens 48 px hoch, ausreichend Abstand zwischen Entscheidungen. |
| Sprachstil | „Versand fehlt“, „Preis ändern“, „Bei eBay einstellen“ statt „Optimieren“, „Generieren“, „Jetzt loslegen“. |

```css
:root {
  --bg: #F6F5FA;
  --card: #FFFFFF;
  --ink: #211A2C;
  --sub: #554E62;
  --line: #9992A5;
  --hair: 1px solid var(--line);
  --ac: #572779;
  --onac: #FFFFFF;
  --ac2: #FFDF57;
  --warn: #91370C;
  --ok: #205B43;
  --tint: #EAE1F3;
  --radius: 4px;
  --rule: 3px solid var(--ink);
  --font: "Source Sans 3", Arial, sans-serif;
  --font-head: "Bitter", Georgia, serif;
  --font-num: "Bitter", Georgia, serif;
}
```

**Einordnung der Aussagen:**

- **Sicher:** Die sechs bereitgestellten Vergleichsbilder und die Anforderungen des Auftrags sind die Grundlage. Die Entwürfe übernehmen weder deren Seitenaufbau noch deren Farb- und Formensprache.
- **Aus dem Gedächtnis:** Beide Schriftfamilien sind bei Google Fonts verfügbar. Die übliche Apple-Empfehlung für ausreichend große Bedienziele liegt bei 44 × 44 pt. Die Entwürfe zielen bei wichtigen Aktionen darüber.
- **Entwurfsentscheidung:** Losnummern, Navigationsstruktur, Farben, Formulierungen und Prioritäten sind eigene Vorschläge, keine durch Nutzerstudien belegten Ergebnisse.
- **Beispieldaten:** Preise, Preisspannen, Zustände, Kontoverbindungen und Einnahmen sind erfundene Beispieldaten für die Darstellung. Insbesondere sind die Spannen keine erhobenen Marktpreise. Die konkreten Börsenfelder müssen in der Umsetzung gegen die aktuellen Schnittstellen und Kategorien geprüft werden.

**Widerspruch zum naheliegenden Ansatz:** Die wichtigste Einheit auf dem Startbildschirm ist das **Teil**, nicht das Inserat. Sonst werden aus 40 Teilen schnell 160 scheinbar unterschiedlichen Aufgaben. Erst beim Bearbeiten und Veröffentlichen wird die Börse zur maßgeblichen Einheit.

Für die HTML-Vorschauen gelten die obigen Variablen gemeinsam. Die Google Fonts müssen im umgebenden Dokument geladen sein. Die gezeichneten Fahrräder sind selbst erstellte Inline-SVG-Platzhalter für Nutzerfotos. Alle Ansichten haben eine scrollbar angelegte Innenfläche; die vorgegebene Gerätegröße ist keine Begrenzung der späteren Schriftgröße.

## 2. Bildschirmvarianten

### 1-a Arbeitsstapel: Statt vier gleichwertiger Zähler und einer Artikelliste steht die nächste konkrete Aufgabe über einem nummerierten Warenverzeichnis.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:53px 20px 36px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere;font-variant-numeric:tabular-nums">
    <div style="display:flex;align-items:center;justify-content:space-between;gap:12px;flex-wrap:wrap">
      <strong style="font:800 1.85rem/1.2 var(--font-head)">Wiederwert</strong>
      <u style="color:var(--ac);padding:12px 0;font-weight:600">Profil</u>
    </div>
    <div style="border-top:var(--rule);border-bottom:var(--hair);height:4px;margin:5px 0 19px"></div>
    <div style="display:flex;align-items:center;justify-content:space-between;gap:10px;flex-wrap:wrap">
      <div>
        <strong style="font:700 1.5rem/1.2 var(--font-head)">5 offene Teile</strong>
        <div style="color:var(--sub);margin-top:4px">2 davon online</div>
      </div>
      <button style="background:var(--ac);color:var(--onac);font:700 1.125rem var(--font);border:0;border-radius:var(--radius);padding:14px 16px">+ Neues Teil</button>
    </div>
    <div style="margin:22px -20px 0;padding:18px 20px 20px;background:var(--ac);color:var(--onac)">
      <div style="display:flex;align-items:center;gap:13px;flex-wrap:wrap">
        <b style="background:var(--ac2);color:var(--ink);padding:4px 10px;transform:skewX(-8deg);font-family:var(--font-num)">07</b>
        <strong style="letter-spacing:.06em;font-size:.96rem">ALS NÄCHSTES</strong>
      </div>
      <div style="font:700 1.55rem/1.25 var(--font-head);margin:13px 0 5px">Kinderfahrrad 16 Zoll</div>
      <div>eBay: Die Versandart fehlt.</div>
      <div style="margin-top:4px">Preisvorschlag: <b>60 €</b></div>
      <button style="margin-top:15px;background:var(--ac2);color:var(--ink);border:0;border-radius:var(--radius);font:700 1.125rem var(--font);padding:13px 19px">Versand ergänzen →</button>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap;margin-top:19px;padding-bottom:9px;border-bottom:var(--rule)">
      <b style="font:700 1.28rem var(--font-head)">Weitere Teile</b>
      <u style="color:var(--ac);font-weight:600">Suchen</u>
    </div>
    <div style="display:grid;grid-template-columns:auto minmax(0,1fr) auto;gap:10px;align-items:baseline;padding:13px 0;border-bottom:var(--hair)">
      <b style="font-family:var(--font-num);color:var(--sub)">08</b>
      <div><b>Lego Feuerwehr</b><div style="color:var(--ok)">2 Inserate fertig</div></div>
      <b style="font:700 1.2rem var(--font-num)">25 €</b>
    </div>
    <div style="display:grid;grid-template-columns:auto minmax(0,1fr) auto;gap:10px;align-items:baseline;padding:13px 0;border-bottom:var(--hair)">
      <b style="font-family:var(--font-num);color:var(--sub)">09</b>
      <div><b>Winterjacke Gr. 40</b><div style="color:var(--warn)">Zustand fehlt</div></div>
      <b style="font:700 1.2rem var(--font-num)">18 €</b>
    </div>
    <div style="display:flex;justify-content:space-between;flex-wrap:wrap;gap:8px;padding:15px 0;border-bottom:var(--hair)">
      <b>10　Stehlampe</b><span style="color:var(--ok)">Online</span>
    </div>
    <div style="display:flex;justify-content:space-between;flex-wrap:wrap;gap:8px;padding:15px 0">
      <b>11　Rucksack</b><span style="color:var(--ok)">Online</span>
    </div>
    <div style="border-top:var(--rule);padding-top:13px;display:flex;align-items:baseline;justify-content:space-between;gap:10px;flex-wrap:wrap">
      <u style="color:var(--ac);font-weight:700">2 Verkäufe ansehen</u>
      <b style="font:800 1.6rem var(--font-num)">76 €</b>
    </div>
    <div style="color:var(--sub);font-size:1rem;margin-top:8px">Offene Preise sind Vorschläge oder deine Angebotspreise.</div>
  </div>
</div>
```

### 1-b Verkaufsbuch: Statt einer Statusübersicht mit schwebendem Plus stehen die verbuchten Einnahmen und ein umschaltbares Arbeitsregister im Mittelpunkt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere;font-variant-numeric:tabular-nums;padding-bottom:36px">
    <div style="padding:51px 20px 21px;background:var(--card)">
      <div style="display:flex;align-items:center;justify-content:space-between;gap:10px;flex-wrap:wrap">
        <strong style="font:800 1.6rem var(--font-head)">Wiederwert</strong>
        <u style="color:var(--ac);font-weight:600;padding:12px 0">Profil</u>
      </div>
      <div style="border-top:var(--rule);border-bottom:var(--hair);height:4px;margin:6px 0 20px"></div>
      <div style="color:var(--sub);font-weight:600">Einnahmen aus 2 Verkäufen</div>
      <div style="display:flex;align-items:flex-end;justify-content:space-between;gap:10px;flex-wrap:wrap;margin:3px 0 12px">
        <strong style="font:800 3.7rem/1.15 var(--font-num)">76 €</strong>
        <u style="color:var(--ac);padding:9px 0">Verkäufe ansehen</u>
      </div>
      <div style="color:var(--sub);font-size:1rem">Von dir als verkauft eingetragen.</div>
    </div>
    <div style="padding:19px 20px 0">
      <button style="background:var(--ac2);color:var(--ink);font:700 1.2rem var(--font);border:0;border-radius:var(--radius);padding:15px 19px;width:100%;text-align:left">+ Teil fotografieren</button>
      <div style="display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:9px;margin:21px 0 15px">
        <strong style="font:700 1.45rem var(--font-head)">Meine 5 Teile</strong>
        <u style="color:var(--ac);font-weight:600">Durchsuchen</u>
      </div>
      <div style="display:flex;gap:20px;flex-wrap:wrap;border-bottom:var(--hair)">
        <span style="padding:10px 0;color:var(--sub)">In Arbeit (3)</span>
        <strong style="padding:10px 0;color:var(--ac);border-bottom:var(--rule)">Online (2)</strong>
      </div>
      <div style="margin-top:17px;display:flex;gap:13px;align-items:baseline;flex-wrap:wrap">
        <b style="display:inline-block;background:var(--ac2);padding:5px 10px;transform:skewX(-8deg);font-family:var(--font-num)">10</b>
        <strong style="font:700 1.4rem var(--font-head)">Stehlampe</strong>
        <b style="margin-left:auto;font:700 1.3rem var(--font-num)">35 €</b>
      </div>
      <div style="margin:11px 0 14px">Kleinanzeigen · Angebotspreis</div>
      <button style="background:var(--ac);color:var(--onac);font:700 1.125rem var(--font);border:0;border-radius:var(--radius);padding:14px 17px">Als verkauft markieren</button>
      <div style="margin-top:21px;border-top:var(--hair);padding-top:16px;display:flex;gap:13px;align-items:baseline;flex-wrap:wrap">
        <b style="font-family:var(--font-num);color:var(--sub)">11</b>
        <strong style="font:700 1.3rem var(--font-head)">Rucksack</strong>
        <b style="margin-left:auto;font:700 1.3rem var(--font-num)">22 €</b>
      </div>
      <div style="margin:10px 0;color:var(--sub)">eBay · Angebotspreis</div>
      <div style="color:var(--ac);font-weight:700;padding:8px 0"><u>Als verkauft markieren</u></div>
      <div style="margin-top:15px;padding:14px;background:var(--tint)">Den tatsächlichen Verkaufspreis trägst du im nächsten Schritt ein.</div>
    </div>
  </div>
</div>
```

### 2-a Fototisch: Statt kleiner leerer Fotokacheln und eines vorzeitigen Inseratformulars dominieren das vorhandene Foto und eine ausgeschriebene Börsenauswahl.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:49px 20px 36px;font-size:1.125rem;line-height:1.25;overflow-wrap:anywhere">
    <div style="display:flex;align-items:center;justify-content:space-between;gap:12px;flex-wrap:wrap">
      <u style="color:var(--ac);padding:10px 0">Zurück</u>
      <b style="background:var(--ac2);padding:4px 10px;transform:skewX(-8deg);font-family:var(--font-num)">Teil 07</b>
    </div>
    <h1 style="font:800 1.85rem/1.2 var(--font-head);margin:8px 0 14px">Das Kinderfahrrad</h1>
    <div style="background:var(--tint);position:relative">
      <svg viewBox="0 0 350 190" style="display:block;width:100%;height:184px" aria-label="Beispielfoto Kinderfahrrad">
        <path d="M15 162 H335" fill="none" stroke="var(--line)" stroke-width="2"/>
        <g fill="none" stroke="var(--ink)" stroke-width="6">
          <circle cx="90" cy="113" r="45"/><circle cx="258" cy="113" r="45"/>
        </g>
        <g fill="none" stroke="var(--line)" stroke-width="2">
          <path d="M45 113H135M90 68V158M58 81L122 145M58 145L122 81M213 113H303M258 68V158M226 81L290 145M226 145L290 81"/>
        </g>
        <path d="M90 113L145 55L174 113ZM145 55L227 62L174 113M227 62L258 113" fill="none" stroke="var(--ac)" stroke-width="9" stroke-linejoin="round"/>
        <path d="M145 55L136 34M116 34H153M227 62L215 28H239" fill="none" stroke="var(--ink)" stroke-width="7" stroke-linecap="round"/>
        <circle cx="174" cy="113" r="12" fill="var(--ac2)" stroke="var(--ink)" stroke-width="3"/>
      </svg>
      <b style="position:absolute;left:0;bottom:0;background:var(--ink);color:var(--onac);padding:6px 12px;font-size:1rem">Titelbild · 1 von 4</b>
    </div>
    <div style="display:flex;gap:12px;flex-wrap:wrap;margin:10px 0 18px">
      <button style="flex:1 1 145px;background:var(--card);color:var(--ac);font:700 1.125rem var(--font);border:var(--hair);border-radius:var(--radius);padding:13px 6px">+ Foto machen</button>
      <button style="flex:1 1 120px;background:var(--card);color:var(--ac);font:700 1.125rem var(--font);border:var(--hair);border-radius:var(--radius);padding:13px 6px">Fotomediathek</button>
    </div>
    <h2 style="font:700 1.4rem var(--font-head);margin:0 0 8px">Für welche Börsen?</h2>
    <div style="border-top:var(--rule)">
      <label style="display:flex;align-items:center;gap:13px;min-height:48px;border-bottom:var(--hair)">
        <input checked type="checkbox" style="width:24px;height:24px;accent-color:var(--ac)">
        <b>Kleinanzeigen</b>
      </label>
      <label style="display:flex;align-items:center;gap:13px;min-height:48px;border-bottom:var(--hair)">
        <input checked type="checkbox" style="width:24px;height:24px;accent-color:var(--ac)">
        <b>eBay</b>
      </label>
      <label style="display:flex;align-items:center;gap:13px;min-height:48px;border-bottom:var(--hair)">
        <input type="checkbox" style="width:24px;height:24px;accent-color:var(--ac)">Vinted
      </label>
      <label style="display:flex;align-items:center;gap:13px;min-height:48px;border-bottom:var(--hair)">
        <input type="checkbox" style="width:24px;height:24px;accent-color:var(--ac)">willhaben
      </label>
      <label style="display:flex;align-items:center;gap:13px;min-height:48px">
        <input type="checkbox" style="width:24px;height:24px;accent-color:var(--ac)">Ricardo
      </label>
    </div>
    <div style="margin:10px 0;color:var(--sub)">Noch wird nichts veröffentlicht.</div>
    <button style="width:100%;background:var(--ac);color:var(--onac);font:700 1.2rem var(--font);border:0;border-radius:var(--radius);padding:15px 10px">2 Inserate vorbereiten →</button>
  </div>
</div>
```

### 2-b Aufnahmezettel: Statt eines Formulars mit nachgeschalteten Börsenchips beginnt die Seite mit dem Auftrag und trennt die ausgewählten Börsen von einem beschrifteten Fotostreifen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding-bottom:36px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere">
    <div style="background:var(--ac);color:var(--onac);padding:51px 20px 24px">
      <div style="display:flex;align-items:center;justify-content:space-between;gap:10px;flex-wrap:wrap">
        <u style="padding:9px 0">Abbrechen</u>
        <b style="background:var(--ac2);color:var(--ink);padding:4px 10px;transform:skewX(-8deg);font-family:var(--font-num)">07</b>
      </div>
      <h1 style="font:800 1.9rem/1.2 var(--font-head);margin:14px 0 8px">Ein Teil, zwei Börsen</h1>
      <div>Du bekommst für jede Börse einen eigenen Entwurf.</div>
    </div>
    <div style="padding:20px">
      <div style="display:flex;justify-content:space-between;align-items:baseline;gap:10px;flex-wrap:wrap;padding-bottom:10px;border-bottom:var(--rule)">
        <b style="font:700 1.3rem var(--font-head)">Ausgewählt</b>
        <u style="color:var(--ac);font-weight:700">Börsen ändern</u>
      </div>
      <div style="display:flex;justify-content:space-between;gap:8px;flex-wrap:wrap;padding:15px 0;border-bottom:var(--hair)">
        <b>Kleinanzeigen</b><span style="color:var(--sub)">Übergabe</span>
      </div>
      <div style="display:flex;justify-content:space-between;gap:8px;flex-wrap:wrap;padding:15px 0">
        <b>eBay</b><span style="color:var(--sub)">Direkt verbunden</span>
      </div>
      <div style="margin:17px 0 13px;display:flex;justify-content:space-between;align-items:baseline;gap:10px;flex-wrap:wrap">
        <b style="font:700 1.35rem var(--font-head)">Deine Fotos</b>
        <span style="color:var(--sub)">2 von 4</span>
      </div>
      <div style="display:grid;grid-template-columns:1.7fr 1fr;gap:9px">
        <div>
          <svg viewBox="0 0 210 145" style="display:block;width:100%;height:145px;background:var(--tint)" aria-label="Fahrrad von der Seite">
            <g fill="none" stroke="var(--ink)" stroke-width="5">
              <circle cx="48" cy="93" r="32"/><circle cx="163" cy="93" r="32"/>
            </g>
            <path d="M48 93L86 50L108 93ZM86 50L142 55L108 93M142 55L163 93" fill="none" stroke="var(--ac)" stroke-width="7" stroke-linejoin="round"/>
            <path d="M86 50L80 31H64M142 55L132 26H150" fill="none" stroke="var(--ink)" stroke-width="6" stroke-linecap="round"/>
            <circle cx="108" cy="93" r="8" fill="var(--ac2)"/>
          </svg>
          <b style="display:block;background:var(--ac2);padding:7px 10px">1 · Titelbild</b>
        </div>
        <div>
          <svg viewBox="0 0 120 145" style="display:block;width:100%;height:145px;background:var(--card)" aria-label="Detail des Fahrradreifens">
            <circle cx="28" cy="112" r="79" fill="none" stroke="var(--ink)" stroke-width="12"/>
            <circle cx="28" cy="112" r="66" fill="none" stroke="var(--line)" stroke-width="3"/>
            <path d="M28 112L28 45M28 112L94 112M28 112L76 65M28 112L3 50" fill="none" stroke="var(--line)" stroke-width="2"/>
            <path d="M28 112L68 12" stroke="var(--ac)" stroke-width="10"/>
            <circle cx="28" cy="112" r="9" fill="var(--ac2)"/>
          </svg>
          <div style="padding:7px 0">2 · Reifen</div>
        </div>
      </div>
      <div style="display:flex;justify-content:space-between;gap:12px;flex-wrap:wrap;margin:10px 0 16px">
        <u style="color:var(--ac);font-weight:700;padding:10px 0">+ Foto ergänzen</u>
        <u style="color:var(--ac);padding:10px 0">Reihenfolge</u>
      </div>
      <div style="border-top:var(--rule);padding-top:16px">
        <div style="color:var(--sub);margin-bottom:13px">Erst du prüfst die Vorschläge. Danach entscheidest du über die Veröffentlichung.</div>
        <button style="background:var(--ac);color:var(--onac);font:700 1.2rem var(--font);border:0;border-radius:var(--radius);padding:15px 20px">Entwürfe erstellen →</button>
      </div>
    </div>
  </div>
</div>
```

### 3-a Inseratregister: Statt derselben Artikelkarte für jede Börse erscheint jedes Teil nur einmal mit untergeordneten, einzeln bearbeitbaren Börsenzeilen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:49px 20px 36px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere;font-variant-numeric:tabular-nums">
    <div style="display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap">
      <u style="color:var(--ac);padding:10px 0">Zum Stapel</u>
      <u style="color:var(--ac);padding:10px 0">Filtern</u>
    </div>
    <h1 style="font:800 1.95rem/1.2 var(--font-head);margin:6px 0">3 Teile, 5 Inserate</h1>
    <div style="margin:8px 0 20px"><b style="color:var(--warn)">2 unvollständig</b> · 3 fertig</div>
    <div style="border-top:var(--rule);padding-top:13px">
      <div style="display:flex;align-items:baseline;gap:10px;flex-wrap:wrap">
        <b style="background:var(--ac2);padding:4px 9px;transform:skewX(-8deg);font-family:var(--font-num)">07</b>
        <strong style="font:700 1.25rem var(--font-head)">Kinderfahrrad 16 Zoll</strong>
        <b style="font:700 1.2rem var(--font-num);margin-left:auto">60 €</b>
      </div>
      <div style="margin:12px 0 0 12px;border-left:var(--hair);padding-left:15px">
        <div style="background:var(--tint);padding:11px 10px;display:flex;justify-content:space-between;gap:8px;flex-wrap:wrap">
          <b>eBay</b><u style="color:var(--warn);font-weight:700">Versand fehlt →</u>
        </div>
        <div style="padding:13px 10px;display:flex;justify-content:space-between;gap:8px;flex-wrap:wrap">
          <span>Kleinanzeigen</span><b style="color:var(--ok)">Fertig</b>
        </div>
      </div>
    </div>
    <div style="border-top:var(--rule);padding-top:13px;margin-top:16px">
      <div style="display:flex;align-items:baseline;gap:10px;flex-wrap:wrap">
        <b style="background:var(--ac2);padding:4px 9px;transform:skewX(-8deg);font-family:var(--font-num)">08</b>
        <strong style="font:700 1.25rem var(--font-head)">Lego Feuerwehr</strong>
        <b style="font:700 1.2rem var(--font-num);margin-left:auto">25 €</b>
      </div>
      <div style="margin:12px 0 0 12px;border-left:var(--hair);padding-left:15px">
        <div style="padding:11px 10px;display:flex;justify-content:space-between;gap:8px;flex-wrap:wrap;border-bottom:var(--hair)">
          <span>eBay</span><b style="color:var(--ok)">Fertig</b>
        </div>
        <div style="padding:12px 10px;display:flex;justify-content:space-between;gap:8px;flex-wrap:wrap">
          <span>Kleinanzeigen</span><b style="color:var(--ok)">Fertig</b>
        </div>
      </div>
    </div>
    <div style="border-top:var(--rule);padding-top:13px;margin-top:16px">
      <div style="display:flex;align-items:baseline;gap:10px;flex-wrap:wrap">
        <b style="background:var(--ac2);padding:4px 9px;transform:skewX(-8deg);font-family:var(--font-num)">09</b>
        <strong style="font:700 1.25rem var(--font-head)">Winterjacke Gr. 40</strong>
        <b style="font:700 1.2rem var(--font-num);margin-left:auto">18 €</b>
      </div>
      <div style="margin:12px 0 0 12px;border-left:var(--hair);padding-left:15px">
        <div style="background:var(--tint);padding:11px 10px;display:flex;justify-content:space-between;gap:8px;flex-wrap:wrap">
          <b>Vinted</b><u style="color:var(--warn);font-weight:700">Zustand fehlt →</u>
        </div>
      </div>
    </div>
    <div style="border-top:var(--hair);margin-top:23px;padding-top:16px">
      <div style="color:var(--sub);margin-bottom:12px">Fertig bedeutet: alle Angaben vorhanden, noch nicht veröffentlicht.</div>
      <button style="background:var(--ac);color:var(--onac);border:0;border-radius:var(--radius);padding:15px 17px;font:700 1.125rem var(--font)">3 fertige Inserate prüfen →</button>
    </div>
  </div>
</div>
```

### 3-b Fehlstellen zuerst: Statt einer chronologischen Sammlung gleichförmiger Entwürfe zeigt ein Arbeitszettel zuerst die zwei offenen Entscheidungen und darunter die fertigen Inserate nach Börse.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding-bottom:36px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere;font-variant-numeric:tabular-nums">
    <div style="padding:49px 20px 15px">
      <div style="display:flex;align-items:center;justify-content:space-between;gap:12px;flex-wrap:wrap">
        <u style="color:var(--ac);padding:10px 0">Zum Stapel</u>
        <u style="color:var(--ac);padding:10px 0">Nach Teil ordnen</u>
      </div>
      <div style="font:700 1.1rem var(--font);color:var(--sub);margin-top:10px">5 INSERATE FÜR 3 TEILE</div>
      <h1 style="font:800 1.85rem/1.22 var(--font-head);margin:8px 0 0">Noch zwei Angaben</h1>
    </div>
    <div style="background:var(--tint);padding:17px 20px 20px">
      <div style="display:flex;align-items:baseline;gap:10px;flex-wrap:wrap">
        <b style="background:var(--ac2);padding:4px 9px;transform:skewX(-8deg);font-family:var(--font-num)">07</b>
        <b style="font:700 1.24rem var(--font-head)">Kinderfahrrad 16 Zoll</b>
      </div>
      <div style="margin:9px 0 13px">eBay · 60 € · Versandart fehlt</div>
      <button style="background:var(--ac);color:var(--onac);border:0;border-radius:var(--radius);font:700 1.125rem var(--font);padding:13px 17px">Versand ergänzen →</button>
      <div style="margin:18px 0 15px;border-top:var(--hair)"></div>
      <div style="display:flex;align-items:baseline;gap:10px;flex-wrap:wrap">
        <b style="background:var(--ac2);padding:4px 9px;transform:skewX(-8deg);font-family:var(--font-num)">09</b>
        <b style="font:700 1.24rem var(--font-head)">Winterjacke Gr. 40</b>
      </div>
      <div style="margin:9px 0 13px">Vinted · 18 € · Zustand fehlt</div>
      <button style="background:var(--card);color:var(--ac);border:var(--hair);border-radius:var(--radius);font:700 1.125rem var(--font);padding:12px 17px">Zustand wählen →</button>
    </div>
    <div style="padding:20px">
      <div style="display:flex;align-items:baseline;justify-content:space-between;gap:10px;flex-wrap:wrap;padding-bottom:10px;border-bottom:var(--rule)">
        <b style="font:700 1.4rem var(--font-head)">3 fertige Inserate</b>
        <u style="color:var(--ac);font-weight:700">Prüfen</u>
      </div>
      <div style="font-weight:700;margin:14px 0 6px">Kleinanzeigen</div>
      <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap;padding:9px 0;border-bottom:var(--hair)">
        <span>07 · Kinderfahrrad 16 Zoll</span><b style="font-family:var(--font-num)">60 €</b>
      </div>
      <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap;padding:9px 0">
        <span>08 · Lego Feuerwehr</span><b style="font-family:var(--font-num)">25 €</b>
      </div>
      <div style="font-weight:700;margin:15px 0 6px">eBay</div>
      <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap;padding:9px 0;border-bottom:var(--hair)">
        <span>08 · Lego Feuerwehr</span><b style="font-family:var(--font-num)">25 €</b>
      </div>
      <div style="margin-top:14px;color:var(--sub)">Noch ist keines dieser Inserate online.</div>
    </div>
  </div>
</div>
```

### 4-a Preisblatt: Statt eines großen Bildkopfs mit gleichgewichteten Formularzeilen beginnt die Bearbeitung mit einem begründeten Preisvorschlag und einem kompakten Prüfverzeichnis.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:49px 20px 36px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere;font-variant-numeric:tabular-nums">
    <div style="display:flex;align-items:center;justify-content:space-between;gap:10px;flex-wrap:wrap">
      <u style="color:var(--ac);padding:10px 0">Zu den Inseraten</u>
      <b style="background:var(--ac2);padding:4px 10px;transform:skewX(-8deg);font-family:var(--font-num)">07 · eBay</b>
    </div>
    <h1 style="font:800 1.6rem/1.25 var(--font-head);margin:10px 0 15px">Kinderfahrrad 16 Zoll</h1>
    <div style="background:var(--tint);padding:17px 20px;margin:0 -20px">
      <b style="color:var(--ac)">Geschätzter Angebotspreis</b>
      <div style="display:flex;align-items:baseline;gap:15px;flex-wrap:wrap;margin:4px 0 7px">
        <strong style="font:800 2.8rem/1.2 var(--font-num)">60 €</strong>
        <u style="color:var(--ac);font-weight:700">Preis ändern</u>
      </div>
      <div style="display:flex;justify-content:space-between;gap:8px;align-items:center">
        <b style="font-family:var(--font-num)">50 €</b>
        <div style="flex:1;border-top:var(--rule);position:relative">
          <span style="position:absolute;left:50%;top:-9px;height:16px;border-left:var(--rule)"></span>
        </div>
        <b style="font-family:var(--font-num)">70 €</b>
      </div>
      <div style="margin-top:11px">Schätzspanne für ein gebrauchtes 16-Zoll-Rad in gutem Zustand. Marke nicht erkennbar.</div>
      <div style="margin-top:7px;color:var(--sub);font-size:1rem">Kein garantierter Verkaufspreis.</div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;gap:8px;flex-wrap:wrap;margin:18px 0 8px">
      <b style="font:700 1.3rem var(--font-head)">Angaben für eBay</b>
      <u style="color:var(--ac)">2 Fotos</u>
    </div>
    <div style="border-top:var(--rule)">
      <div style="padding:11px 0;border-bottom:var(--hair)">
        <div style="color:var(--sub);font-size:1rem">Titel</div>
        <b>Kinderfahrrad 16 Zoll, gut erhalten</b>
      </div>
      <div style="padding:11px 0;border-bottom:var(--hair);display:flex;justify-content:space-between;gap:8px;flex-wrap:wrap">
        <span style="color:var(--sub)">Kategorie</span><b>Kinderfahrräder</b>
      </div>
      <div style="padding:11px 0;border-bottom:var(--hair);display:flex;justify-content:space-between;gap:8px;flex-wrap:wrap">
        <span style="color:var(--sub)">Zustand</span><b>Gebraucht</b>
      </div>
      <div style="padding:11px 0;border-bottom:var(--hair);display:flex;justify-content:space-between;gap:8px;flex-wrap:wrap">
        <span style="color:var(--sub)">Angebotsformat</span><b>Sofort-Kaufen</b>
      </div>
      <div style="padding:11px 0;border-bottom:var(--hair)">
        <div style="display:flex;justify-content:space-between;gap:8px;flex-wrap:wrap">
          <span style="color:var(--sub)">Beschreibung</span><u style="color:var(--ac)">Bearbeiten</u>
        </div>
        <div style="margin-top:5px">Kinderfahrrad mit 16-Zoll-Rädern. Leichte Gebrauchsspuren am Rahmen.</div>
      </div>
    </div>
    <div style="margin:14px 0 10px;color:var(--warn);font-weight:700">Noch offen: Versandart</div>
    <button style="background:var(--ac);color:var(--onac);font:700 1.125rem var(--font);border:0;border-radius:var(--radius);padding:14px 19px">Versandart wählen →</button>
    <div style="color:var(--sub);margin-top:12px">Änderungen gelten nur für eBay.</div>
  </div>
</div>
```

### 4-b Korrekturfahne: Statt eines vollständigen Formulars von oben nach unten öffnet sich die fehlende Angabe unmittelbar neben dem Artikelkontext und vor der übrigen Kontrollansicht.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere;font-variant-numeric:tabular-nums;padding-bottom:36px">
    <div style="padding:49px 20px 17px;background:var(--card)">
      <div style="display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap">
        <u style="color:var(--ac);padding:10px 0">Zurück</u>
        <b style="color:var(--ac)">eBay · Entwurf</b>
      </div>
      <div style="display:flex;gap:14px;align-items:center;margin-top:8px;flex-wrap:wrap">
        <svg viewBox="0 0 105 84" style="width:100px;height:84px;background:var(--tint)" aria-label="Kinderfahrrad">
          <g fill="none" stroke="var(--ink)" stroke-width="3">
            <circle cx="23" cy="54" r="17"/><circle cx="81" cy="54" r="17"/>
          </g>
          <path d="M23 54L42 30L55 54ZM42 30L70 32L55 54M70 32L81 54" fill="none" stroke="var(--ac)" stroke-width="4"/>
          <path d="M42 30L39 20H30M70 32L65 16H74" fill="none" stroke="var(--ink)" stroke-width="3"/>
        </svg>
        <div style="flex:1 1 180px">
          <b style="font:700 1.35rem/1.25 var(--font-head)">Kinderfahrrad 16 Zoll</b>
          <div style="margin-top:8px;color:var(--sub)">Teil 07 · <u style="color:var(--ac)">2 Fotos</u></div>
        </div>
      </div>
    </div>
    <div style="background:var(--tint);padding:18px 20px 21px">
      <b style="background:var(--ac2);padding:4px 9px;display:inline-block;font-size:1rem">LETZTE OFFENE ANGABE</b>
      <h1 style="font:800 1.5rem/1.25 var(--font-head);margin:13px 0 10px">Wie kommt das Rad zum Käufer?</h1>
      <label style="display:flex;align-items:center;gap:12px;min-height:48px;border-bottom:var(--hair)">
        <input type="radio" name="versand4b" style="width:24px;height:24px;accent-color:var(--ac)">Nur Abholung
      </label>
      <label style="display:flex;align-items:center;gap:12px;min-height:48px">
        <input type="radio" name="versand4b" style="width:24px;height:24px;accent-color:var(--ac)">Versand anbieten
      </label>
      <div style="color:var(--sub);margin:6px 0 13px">Bei Versand folgen Paketart und Kosten.</div>
      <button disabled style="background:var(--card);color:var(--sub);font:700 1.125rem var(--font);border:var(--hair);border-radius:var(--radius);padding:13px 16px">Auswahl übernehmen</button>
    </div>
    <div style="padding:19px 20px">
      <div style="display:flex;align-items:baseline;justify-content:space-between;gap:9px;flex-wrap:wrap;border-bottom:var(--rule);padding-bottom:8px">
        <b style="font:700 1.35rem var(--font-head)">Übrige Angaben</b>
        <u style="color:var(--ac)">Bearbeiten</u>
      </div>
      <div style="padding:13px 0;border-bottom:var(--hair)">
        <div style="display:flex;align-items:baseline;gap:12px;flex-wrap:wrap">
          <b style="font:800 1.8rem var(--font-num)">60 €</b>
          <span>Schätzung: 50–70 €</span>
        </div>
        <div style="margin:6px 0;color:var(--sub)">16 Zoll, guter Zustand, Marke unklar. Der Verkaufspreis kann abweichen.</div>
        <u style="color:var(--ac);font-weight:700">Preis ändern</u>
      </div>
      <div style="padding:13px 0;border-bottom:var(--hair)">
        <div style="color:var(--sub);font-size:1rem">Titel und Kategorie</div>
        <b>Kinderfahrrad 16 Zoll, gut erhalten</b>
        <div>Kinderfahrräder · Gebraucht</div>
        <div>Sofort-Kaufen</div>
      </div>
      <div style="padding:13px 0">
        <div style="color:var(--sub);font-size:1rem">Beschreibung</div>
        Kinderfahrrad mit 16-Zoll-Rädern. Leichte Gebrauchsspuren am Rahmen.
      </div>
      <div style="color:var(--sub);margin-top:10px">Speichern veröffentlicht noch nichts.</div>
    </div>
  </div>
</div>
```

### 5-a Börsenfolge: Statt Börsenschaltern, Fortschrittsring und einer pauschalen Veröffentlichung zeigt die Seite einen einzelnen verbindlichen Auftrag mit ausdrücklich benannter Folgebörse.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:49px 20px 36px;font-size:1.125rem;line-height:1.35;overflow-wrap:anywhere;font-variant-numeric:tabular-nums">
    <div style="display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap">
      <u style="color:var(--ac);padding:10px 0">Zurück</u>
      <b style="font-family:var(--font-num)">Börse 1 von 2</b>
    </div>
    <h1 style="font:800 1.85rem/1.2 var(--font-head);margin:12px 0 17px">Bei eBay einstellen</h1>
    <div style="display:flex;align-items:center;gap:10px;flex-wrap:wrap;background:var(--ac2);padding:12px 15px">
      <b>Direkt verbunden</b>
      <span>· eBay-Konto</span>
    </div>
    <div style="border-top:var(--rule);border-bottom:var(--hair);height:4px;margin:23px 0 14px"></div>
    <div style="font-weight:600;color:var(--sub)">Teil 07 · 2 Fotos</div>
    <div style="font:700 1.45rem/1.3 var(--font-head);margin:7px 0 15px">Kinderfahrrad 16 Zoll, gut erhalten</div>
    <div style="display:flex;align-items:baseline;justify-content:space-between;gap:10px;flex-wrap:wrap;padding-bottom:12px;border-bottom:var(--hair)">
      <span>Dein Angebotspreis</span>
      <b style="font:800 2.1rem var(--font-num)">60 €</b>
    </div>
    <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap;padding:13px 0;border-bottom:var(--hair)">
      <span>Zustand</span><b>Gebraucht</b>
    </div>
    <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap;padding:13px 0;border-bottom:var(--hair)">
      <span>Übergabe</span><b>Nur Abholung</b>
    </div>
    <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap;padding:13px 0;border-bottom:var(--hair)">
      <span>Format</span><b>Sofort-Kaufen</b>
    </div>
    <div style="padding:13px 0;color:var(--ac);font-weight:700"><u>Ganzes Inserat ansehen und ändern</u></div>
    <div style="margin:8px 0 15px;background:var(--tint);padding:15px">
      <b>Diese Aktion veröffentlicht dein Inserat.</b>
      <div style="margin-top:6px">Wiederwert übermittelt es über deine Verbindung an eBay. Nur dieses eine Inserat.</div>
    </div>
    <button style="width:100%;background:var(--ac);color:var(--onac);font:700 1.2rem/1.3 var(--font);border:0;border-radius:var(--radius);padding:16px 12px">Jetzt bei eBay einstellen</button>
    <div style="padding:14px 0;color:var(--ac);font-weight:600"><u>Für später aufheben</u></div>
    <div style="margin-top:11px;border-top:var(--rule);padding-top:15px">
      <div style="font:700 1.2rem var(--font-head)">Danach: Kleinanzeigen</div>
      <div style="color:var(--sub);margin-top:6px">Dort prüfst und veröffentlichst du selbst. Es wird nichts automatisch weitergeschickt.</div>
    </div>
  </div>
</div>
```

### 5-b Übergabeschein: Statt eines gemeinsamen Veröffentlichungsknopfs wird die externe Börse als eigener Arbeitsort mit kopierbaren Angaben und getrennter Rückmeldung dargestellt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding-bottom:36px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere;font-variant-numeric:tabular-nums">
    <div style="padding:49px 20px 18px;background:var(--card)">
      <div style="display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap">
        <u style="color:var(--ac);padding:10px 0">Zur Übersicht</u>
        <b style="font-family:var(--font-num)">2 von 2</b>
      </div>
      <div style="display:flex;gap:10px;align-items:baseline;flex-wrap:wrap;margin-top:12px">
        <b style="background:var(--ac2);padding:4px 10px;transform:skewX(-8deg);font-family:var(--font-num)">07</b>
        <b>Kinderfahrrad 16 Zoll</b>
      </div>
      <div style="margin-top:12px;color:var(--ok);font-weight:700">eBay: Veröffentlichung bestätigt</div>
    </div>
    <div style="padding:18px 20px 21px;background:var(--ac);color:var(--onac)">
      <h1 style="font:800 1.6rem/1.25 var(--font-head);margin:0 0 10px">Weiter zu Kleinanzeigen</h1>
      <div>Hier bereitest du die Angaben vor. Abschicken musst du das Inserat bei Kleinanzeigen selbst.</div>
    </div>
    <div style="padding:18px 20px">
      <div style="display:flex;align-items:baseline;justify-content:space-between;gap:10px;flex-wrap:wrap;border-bottom:var(--rule);padding-bottom:10px">
        <b style="font:700 1.3rem var(--font-head)">Zum Übernehmen</b>
        <b style="font:800 1.5rem var(--font-num)">60 €</b>
      </div>
      <div style="padding:12px 0;border-bottom:var(--hair)">
        <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap">
          <b>Titel</b><u style="color:var(--ac);font-weight:700">Kopieren</u>
        </div>
        <div style="margin-top:5px">Kinderfahrrad 16 Zoll, gut erhalten</div>
      </div>
      <div style="padding:12px 0;border-bottom:var(--hair)">
        <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap">
          <b>Beschreibung</b><u style="color:var(--ac);font-weight:700">Kopieren</u>
        </div>
        <div style="margin-top:5px">Kinderfahrrad mit 16-Zoll-Rädern. Leichte Gebrauchsspuren am Rahmen. Nur Abholung.</div>
      </div>
      <div style="padding:12px 0;border-bottom:var(--hair)">
        <b>2 Fotos</b>
        <div style="color:var(--sub);margin-top:4px">Bei Kleinanzeigen hinzufügen, falls sie nicht übernommen werden.</div>
      </div>
      <div style="padding:12px 0;color:var(--ac);font-weight:600"><u>Alle Angaben ansehen</u></div>
      <button style="background:var(--ac2);color:var(--ink);border:0;border-radius:var(--radius);font:700 1.2rem var(--font);padding:16px 14px;width:100%">Kleinanzeigen öffnen ↗</button>
      <div style="margin-top:10px;color:var(--sub)">Das Öffnen veröffentlicht noch nichts.</div>
      <div style="margin-top:21px;padding-top:15px;border-top:var(--rule)">
        <b style="font:700 1.22rem var(--font-head)">Wieder zurück?</b>
        <div style="margin:7px 0 12px">Nur bestätigen, wenn dein Inserat dort wirklich online ist.</div>
        <button style="background:var(--card);color:var(--ac);border:var(--hair);border-radius:var(--radius);font:700 1.125rem var(--font);padding:13px 15px">Als veröffentlicht markieren</button>
        <div style="padding:14px 0;color:var(--ac)"><u>Später fortsetzen</u></div>
      </div>
    </div>
  </div>
</div>
```

### 6-a Verbindungsbuch: Statt eines Avatars und einer Liste unbestimmter Untermenüs zeigt die Seite sofort den tatsächlichen Verbindungsstatus und die gespeicherten Vorgaben.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:49px 20px 36px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere">
    <div style="display:flex;align-items:center;justify-content:space-between;gap:10px;flex-wrap:wrap">
      <u style="color:var(--ac);padding:10px 0">Zum Stapel</u>
      <span style="color:var(--sub)">Profil</span>
    </div>
    <h1 style="font:800 1.85rem/1.2 var(--font-head);margin:10px 0 19px">Deine Börsen</h1>
    <div style="background:var(--tint);padding:17px 20px;margin:0 -20px">
      <div style="display:flex;align-items:baseline;justify-content:space-between;gap:10px;flex-wrap:wrap">
        <b style="font:700 1.5rem var(--font-head)">eBay</b>
        <strong style="color:var(--ok)">Verbunden</strong>
      </div>
      <div style="margin-top:10px">Direkt einstellen, wenn du jedes Inserat bestätigst.</div>
      <div style="margin-top:12px;color:var(--ac);font-weight:700"><u>Verbindung verwalten</u></div>
    </div>
    <div style="margin-top:20px;padding-bottom:10px;border-bottom:var(--rule)">
      <b style="font:700 1.22rem var(--font-head)">Übergabe an die Börse</b>
    </div>
    <div style="padding:13px 0;border-bottom:var(--hair)">Kleinanzeigen · Vinted</div>
    <div style="padding:13px 0;border-bottom:var(--hair)">willhaben · Ricardo</div>
    <div style="color:var(--sub);margin-top:11px">Dort meldest du dich selbst an. Wiederwert fragt nie nach deinem Börsenpasswort.</div>
    <div style="margin:24px 0 0;display:flex;align-items:baseline;justify-content:space-between;gap:10px;flex-wrap:wrap;padding-bottom:10px;border-bottom:var(--rule)">
      <b style="font:700 1.28rem var(--font-head)">Voreinstellungen</b>
      <u style="color:var(--ac);font-weight:700">Ändern</u>
    </div>
    <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap;padding:13px 0;border-bottom:var(--hair)">
      <span>Sprache</span><b>Deutsch</b>
    </div>
    <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap;padding:13px 0;border-bottom:var(--hair)">
      <span>Land</span><b>Deutschland</b>
    </div>
    <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap;padding:13px 0;border-bottom:var(--hair)">
      <span>Versand</span><b>Jedes Mal fragen</b>
    </div>
    <div style="padding:13px 0;border-bottom:var(--hair)">
      <div style="color:var(--sub)">Börsen für neue Teile</div>
      <b>Kleinanzeigen und eBay</b>
    </div>
    <div style="display:flex;gap:18px;flex-wrap:wrap;padding:19px 0;color:var(--ac);font-weight:700">
      <u>Abo verwalten</u><u>Hilfe</u><u>Datenschutz</u>
    </div>
  </div>
</div>
```

### 6-b Einstellbogen: Statt einer Kontoseite mit Symbolzeilen ist das Profil ein direkt bearbeitbarer Voreinstellungsbogen mit eigenem Abschnitt für die Börsenverbindung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding-bottom:36px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere">
    <div style="background:var(--ac);color:var(--onac);padding:49px 20px 23px">
      <div style="display:flex;justify-content:space-between;align-items:center;gap:12px;flex-wrap:wrap">
        <u style="padding:10px 0">Abbrechen</u>
        <b style="color:var(--ac2)">Profil</b>
      </div>
      <h1 style="font:800 1.7rem/1.25 var(--font-head);margin:10px 0">Für jedes neue Teil</h1>
      <div>Diese Vorgaben kannst du beim Anlegen jederzeit ändern.</div>
    </div>
    <div style="padding:19px 20px">
      <label style="display:block;font-weight:700">Sprache der App
        <select style="display:block;box-sizing:border-box;width:100%;background:var(--card);color:var(--ink);font:600 1.125rem var(--font);border:var(--hair);border-radius:var(--radius);padding:12px 10px;margin:7px 0 15px">
          <option>Deutsch</option>
        </select>
      </label>
      <label style="display:block;font-weight:700">Verkaufsland
        <select style="display:block;box-sizing:border-box;width:100%;background:var(--card);color:var(--ink);font:600 1.125rem var(--font);border:var(--hair);border-radius:var(--radius);padding:12px 10px;margin:7px 0 17px">
          <option>Deutschland</option>
          <option>Österreich</option>
          <option>Schweiz</option>
        </select>
      </label>
      <div style="border-top:var(--rule);padding-top:13px">
        <strong style="font:700 1.3rem var(--font-head)">Börsen vorauswählen</strong>
        <div style="display:flex;gap:13px;flex-wrap:wrap;margin:8px 0">
          <label style="display:flex;gap:8px;align-items:center;min-height:46px">
            <input type="checkbox" checked style="width:23px;height:23px;accent-color:var(--ac)">Kleinanzeigen
          </label>
          <label style="display:flex;gap:8px;align-items:center;min-height:46px">
            <input type="checkbox" checked style="width:23px;height:23px;accent-color:var(--ac)">eBay
          </label>
        </div>
        <u style="color:var(--ac);font-weight:600">Weitere Börsen auswählen</u>
      </div>
      <div style="margin-top:18px;padding:13px 0;border-top:var(--hair)">
        <label style="display:flex;gap:10px;align-items:flex-start;font-weight:600">
          <input type="checkbox" checked style="width:24px;height:24px;flex-shrink:0;accent-color:var(--ac)">Bei der Versandart immer nachfragen
        </label>
      </div>
      <button style="margin:6px 0 21px;background:var(--ac2);color:var(--ink);font:700 1.125rem var(--font);border:0;border-radius:var(--radius);padding:15px 17px">Vorgaben speichern</button>
      <div style="border-top:var(--rule);padding-top:14px">
        <b style="font:700 1.3rem var(--font-head)">Börsenverbindung</b>
        <div style="display:flex;gap:10px;justify-content:space-between;flex-wrap:wrap;padding:12px 0">
          <b style="color:var(--ok)">eBay verbunden</b>
          <u style="color:var(--ac)">Verwalten</u>
        </div>
        <div style="color:var(--sub)">Andere Börsen öffnest du zur Übergabe. Passwörter gibst du nur bei der Börse ein.</div>
      </div>
      <div style="display:flex;gap:17px;flex-wrap:wrap;border-top:var(--hair);padding-top:16px;margin-top:18px;color:var(--ac);font-weight:600">
        <u>Abo verwalten</u><u>Datenschutz</u><u>Hilfe</u>
      </div>
    </div>
  </div>
</div>
```

## 3. Empfehlung je Bildschirm

### Bewertungsverfahren

**Schätzung, keine Messergebnisse.** Bewertung von 1 bis 5 je Kriterium. Die Gewichtung entspricht dem Auftrag. 5 bedeutet sehr gut, 3 brauchbar mit deutlichen Einschränkungen, 1 ungeeignet.

| Kürzel | Kriterium | Gewicht |
|---|---|---:|
| A | Hauptaufgabe schnell erledigen | 25 % |
| B | Lesbarkeit, insbesondere für Ältere | 20 % |
| C | Ehrlichkeit und Verständlichkeit der Konsequenzen | 15 % |
| D | Vertrauter Ablauf | 10 % |
| E | Eigenständigkeit, kein KI-Look | 20 % |
| F | Baubarkeit und Robustheit | 10 % |

Gesamtwert = Summe der gewichteten Einzelbewertungen, geteilt durch 5. Maximal 100 Punkte. Die numerische Genauigkeit dient nur der nachvollziehbaren Gewichtung, nicht dem Vortäuschen empirischer Gewissheit.

| Bildschirm | Variante | A | B | C | D | E | F | Gesamt |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 1 Start | **a Arbeitsstapel** | 5 | 4 | 5 | 4 | 5 | 4 | **92** |
| | b Verkaufsbuch | 3 | 5 | 5 | 4 | 5 | 4 | 86 |
| 2 Fotos und Börsen | **a Fototisch** | 5 | 5 | 5 | 5 | 4 | 5 | **96** |
| | b Aufnahmezettel | 4 | 4 | 5 | 4 | 5 | 4 | 87 |
| 3 Inserate | a Inseratregister | 4 | 5 | 5 | 5 | 4 | 5 | 91 |
| | **b Fehlstellen zuerst** | 5 | 5 | 5 | 4 | 5 | 4 | **96** |
| 4 Ein Inserat | a Preisblatt | 4 | 5 | 5 | 5 | 4 | 5 | 91 |
| | **b Korrekturfahne** | 5 | 4 | 5 | 4 | 5 | 4 | **92** |
| 5 Veröffentlichen | **a Börsenfolge** | 5 | 5 | 5 | 5 | 4 | 5 | **96** |
| | b Übergabeschein | 4 | 4 | 5 | 4 | 5 | 3 | 85 |
| 6 Profil | **a Verbindungsbuch** | 5 | 5 | 5 | 5 | 4 | 5 | **96** |
| | b Einstellbogen | 4 | 4 | 5 | 5 | 4 | 4 | 85 |

### 1. Start – Empfehlung a: Arbeitsstapel

| Kriterium | Begründung |
|---|---|
| A | Ein offenes Problem lässt sich unmittelbar bearbeiten. Bei b muss der Nutzer zunächst sein Arbeitsregister finden. |
| B | Große Artikelnamen und ausgeschriebene Zustände. Abzug für die vergleichsweise dichte Restliste. |
| C | Offene Angebotspreise und tatsächlich erfasste Einnahmen bleiben getrennt. |
| D | Vertraute Artikelliste, ergänzt um eine priorisierte Aufgabe. |
| E | Losnummer, Wertstrich und die farbige Arbeitsfläche ergeben ein eigenständiges Erscheinungsbild. |
| F | Mit einer gewöhnlichen Liste und einem hervorgehobenen Datensatz umsetzbar. Die Priorisierung verlangt zusätzliche Logik. |

**Unbedingt aus b übernehmen:** Die unmittelbar erreichbare Aktion „Als verkauft markieren“ für bereits veröffentlichte Teile. Dafür die beiden Online-Zeilen in a als aufklappbare Arbeitszeilen ausführen.

**Nicht übernehmen:** Einnahmen als größtes Element des normalen Starts. Wer gerade einen Keller ausräumt, möchte zunächst Dinge loswerden. Ein Kassenstand von 0 € ist für neue Nutzer außerdem keine hilfreiche Hauptbotschaft.

**Für 40 Teile:** Suche und Filter dürfen nicht erst am Ende der Liste erscheinen. Bei großen Stapeln oberhalb der ersten Artikelzeile dauerhaft erreichbar machen.

### 2. Fotos und Börsen – Empfehlung a: Fototisch

| Kriterium | Begründung |
|---|---|
| A | Foto aufnehmen, Börsen ankreuzen, Entwürfe anfordern. Kein Umweg über ein weiteres Auswahlmenü. |
| B | Eine Börse pro Zeile mit großer Auswahlfläche ist auch bei eingeschränkter Feinmotorik brauchbar. |
| C | „2 Inserate vorbereiten“ benennt das Ergebnis. Keine Verwechslung mit Veröffentlichung. |
| D | Fotomediathek, Kamera und Kontrollkästchen sind bekannte Bedienmuster. |
| E | Großes tatsächliches Objekt statt Platzhalterreihe. Weniger eigenständig als b, aber zweckmäßiger. |
| F | Einfaches Zustandsmodell mit null bis vier Fotos und einer Menge ausgewählter Börsen. |

**Strenger Einwand:** Ein Titel wie „Das Kinderfahrrad“ darf vor einer verlässlichen Erkennung nicht einfach behauptet werden. Vor der Erkennung muss dort „Neues Teil“ stehen. Der gezeigte Zustand setzt einen bereits vorliegenden Titelvorschlag voraus.

**Für Stapelverkäufer:** Nach erfolgreichem Vorbereiten eine zusätzliche Aktion „Nächstes Teil fotografieren“ anbieten. Die gewählten Börsen dürfen als Voreinstellung erhalten bleiben, müssen aber sichtbar bleiben.

Die manuelle Eingabe von Titel, Kategorie und Zustand auf diesem Bildschirm würde das Produktversprechen unmittelbar schwächen.

### 3. Inserate – Empfehlung b: Fehlstellen zuerst

| Kriterium | Begründung |
|---|---|
| A | Der Nutzer muss nicht erst die unvollständigen Inserate zwischen vollständigen suchen. |
| B | Problem und zugehörige Handlung stehen direkt beieinander. Keine Entschlüsselung von Statussymbolen. |
| C | „Fertig“ wird ausdrücklich von „online“ getrennt. |
| D | Aufgabenlisten sind vertraut. Die objektbezogene Variante a ist für Nutzer klassischer Artikellisten dennoch etwas konventioneller. |
| E | Die Zusammensetzung aus Fehlstellen und Börsenverzeichnis ist für Wiederwert spezifisch. |
| F | Benötigt stabile Gruppierung, Sortierung und Rückkehrlogik nach dem Bearbeiten. |

**Hier liegt nach meiner Einschätzung die größte Produktchance.** Ein Marktplatz muss seine Inserate verwalten. Wiederwert muss die verbleibende Arbeit über mehrere Marktplätze hinweg reduzieren.

Für den echten Betrieb braucht b folgende Reihenfolge:

1. Noch fehlende Pflichtangaben.
2. Angaben, die ausdrücklich geprüft werden müssen.
3. Vollständige, noch nicht veröffentlichte Inserate.
4. Begonnene, nicht bestätigte Übergaben.
5. Bestätigte Veröffentlichungen.

Wichtig: **Zwei fehlende Angaben sind nicht zwingend zwei unvollständige Inserate.** Die Oberfläche darf diese Zahlen nicht gleichsetzen.

Die Ansicht aus a bleibt als alternative Sortierung „Nach Teil ordnen“ erhalten. Das ist keine zweite Hauptnavigation, sondern dieselbe Datenmenge in einer anderen Ordnung.

### 4. Ein Inserat – Empfehlung b: Korrekturfahne

| Kriterium | Begründung |
|---|---|
| A | Wer auf „Versand ergänzen“ tippt, landet unmittelbar bei der Versandentscheidung. |
| B | Die aktuelle Frage ist hervorragend lesbar. Für die übrigen Angaben ist a übersichtlicher. |
| C | Die fehlende Angabe wird nicht erfunden. Schätzung, Spanne und Unsicherheit bleiben sichtbar. |
| D | Auswahl und Übernahme sind vertraut, der kontextabhängige Einstieg ist etwas anspruchsvoller. |
| E | Der offene Korrekturabschnitt unterscheidet sich deutlich von gewöhnlichen Inseratformularen. |
| F | Die modularen Felder müssen je Börse und Kategorie korrekt zusammengesetzt werden. |

**Knappste Entscheidung des Vergleichs.** Einen Punkt Differenz würde ich nicht als belastbaren Sieg verkaufen.

Meine konkrete Umsetzung wäre: b als Grundaufbau, aber den Preismechanismus aus a übernehmen, sobald der Nutzer den Preis bearbeitet.

| Einstieg | Zuerst sichtbarer Bereich |
|---|---|
| „Versand ergänzen“ | Versandmöglichkeiten |
| „Zustand wählen“ | Zustandsauswahl |
| „Preis prüfen“ | Preis, Schätzspanne und Begründung |
| Allgemeines Öffnen des Inserats | Zusammenfassung und noch offene Angaben |

**Unverzichtbare Ehrlichkeitsregel:** Die Preisbegründung darf ausschließlich auf tatsächlich vorhandenen Informationen beruhen. Keine behaupteten Vergleichsverkäufe, wenn keine vorliegen. Keine behauptete Vollständigkeit eines Lego-Sets anhand eines einzelnen Fotos. Keine erfundenen Gebrauchsspuren.

Die Beispielbeschreibung im Entwurf ist folglich nur zulässig, wenn die Gebrauchsspuren erkennbar oder vom Nutzer bestätigt sind.

### 5. Veröffentlichen – Empfehlung a: Börsenfolge

| Kriterium | Begründung |
|---|---|
| A | Eine Börse, ein Gegenstand, eine verbindliche Entscheidung. |
| B | Preis und Verkaufsbedingungen sind unmittelbar vor dem Abschicken kontrollierbar. |
| C | Die unmittelbare Konsequenz des Knopfs wird vor der Aktion genannt. |
| D | Entspricht dem vertrauten Muster einer abschließenden Bestätigung. |
| E | Der Aufbau als verbindlicher Auftragszettel ersetzt den austauschbaren Fortschrittsring. |
| F | Die direkte Verbindung erleichtert die Rückmeldung. Externe Übergaben sind störanfälliger. |

**Wichtiger Widerspruch zur Aufgabenlogik:** Hier sind a und b nicht vollständig austauschbare Entwürfe. Die beiden Übertragungswege brauchen zwangsläufig unterschiedliche Bedienzustände. Ein einheitlicher Hauptknopf für beide wäre schlechter, selbst wenn das Design dadurch konsistenter aussähe.

Ich empfehle a als übergeordneten Aufbau und b als zwingenden Sonderzustand für externe Börsen.

| Technischer Zustand | Zulässige Anzeige bzw. Aktion |
|---|---|
| eBay verbunden, Inserat vollständig | „Jetzt bei eBay einstellen“ |
| Übermittlung läuft | „Wird an eBay übermittelt“ |
| Erfolgreiche Rückmeldung der Börse | „Veröffentlichung bestätigt“ |
| Ergebnis nach Unterbrechung unklar | „Veröffentlichung noch nicht bestätigt“ |
| Externe App oder Webseite geöffnet | „An Kleinanzeigen übergeben“ bzw. „Kleinanzeigen geöffnet“ – abhängig davon, was tatsächlich gelang |
| Externe Veröffentlichung durch Nutzer bestätigt | „Von dir als veröffentlicht markiert“ |
| Übergabe nicht abgeschlossen | „Später fortsetzen“ |

**Öffnen ist keine Veröffentlichung. Übergeben ist keine Veröffentlichung. Eine erfolgreiche Übermittlung ist noch nicht zwingend eine bestätigte Veröffentlichung.**

Für die direkte eBay-Veröffentlichung muss vor der endgültigen Aktion zusätzlich geklärt sein, ob konkrete Gebühren oder andere verbindliche Bedingungen anfallen. Der Entwurf behauptet keine Gebührenfreiheit.

### 6. Profil – Empfehlung a: Verbindungsbuch

| Kriterium | Begründung |
|---|---|
| A | Der Nutzer erkennt den Verbindungszustand ohne Öffnen eines Untermenüs. |
| B | Nur wenige, klar überschriebene Gruppen. Gespeicherte Werte sind sofort sichtbar. |
| C | Direktverbindung und externe Übergabe werden nicht als gleichartige Kontoverbindungen dargestellt. |
| D | Der Wechsel zwischen Übersicht und Bearbeitung ist vertraut. |
| E | Kein erfundener Profilbedarf durch Avatar, Benutzername oder dekorative Kontokacheln. |
| F | Anzeige gespeicherter Einstellungen ist robuster als eine dauerhaft geöffnete Bearbeitungsmaske. |

Die Bearbeitungsseite hinter „Ändern“ kann weitgehend aus b entstehen. Die Auswahl der acht Sprachen gehört dorthin, nicht als acht permanente Zeilen in die Übersicht.

**Wichtig für DACH:** Sprache, Verkaufsland und Währung dürfen nicht einfach gleichgesetzt werden. Eine deutschsprachige Person in der Schweiz benötigt nicht automatisch deutsche Börsenvorgaben oder Europreise.

### Abschließender Entwurfsabgleich

Die folgende Prüfung ist eine **gestalterische Selbsteinschätzung anhand der sechs gelieferten Bilder**, keine unabhängige Abnahme.

Aufbau: **H** Hauptelement · **A** Anordnung · **D** Diagrammart · **K** Hauptknöpfe · **G** Gruppierung · **T** Bildschirmaufteilung.

Sichtbar: **F** Farbwelt · **S** Schrift · **O** Formen · **I** Symbole · **P** Startanordnung · **W** Wortwahl.

| Variante | Anders im Aufbau | Anzahl | Anders sichtbar | Anzahl |
|---|---|---:|---|---:|
| 1a | H, A, K, G, T | 5/6 | F, S, O, I, P, W | 6/6 |
| 1b | H, A, K, G, T | 5/6 | F, S, O, I, P, W | 6/6 |
| 2a | H, A, K, G, T | 5/6 | F, S, O, I, P, W | 6/6 |
| 2b | H, A, K, G, T | 5/6 | F, S, O, I, P, W | 6/6 |
| 3a | H, A, K, G, T | 5/6 | F, S, O, P, W | 5/6 |
| 3b | H, A, K, G, T | 5/6 | F, S, O, P, W | 5/6 |
| 4a | H, A, D, K, G, T | 6/6 | F, S, O, P, W | 5/6 |
| 4b | H, A, K, G, T | 5/6 | F, S, O, I, P, W | 6/6 |
| 5a | H, A, D, K, G, T | 6/6 | F, S, O, I, P, W | 6/6 |
| 5b | H, A, D, K, G, T | 6/6 | F, S, O, I, P, W | 6/6 |
| 6a | H, A, K, G, T | 5/6 | F, S, O, I, P, W | 6/6 |
| 6b | H, A, K, G, T | 5/6 | F, S, O, I, P, W | 6/6 |

Eine fehlende Diagrammart auf beiden Seiten habe ich nicht als Unterschied gewertet. Ebenso habe ich nicht jede Seite mit veränderter Symbolsprache bewertet, wenn bereits die Vorlage praktisch keine Symbole enthält.

**Noch nicht nachgewiesen:** echtes Verhalten bei maximaler iOS-Schriftvergrößerung, vollständige Darstellung aller acht Sprachen, VoiceOver-Reihenfolge, Kontraste unter realem Sonnenlicht und die tatsächliche Integration der unterschiedlichen Börsen. Statische HTML-Entwürfe können das nicht beweisen. Die Verwendung relativer Schriftgrößen, umbrechender Zeilen und scrollbar angelegter Inhalte ist dafür eine Voraussetzung, kein bestandener Test.

**Meine Auswahl für den ersten baubaren Prototyp: 1a → 2a → 3b → 4b → 5a → 6a.** Dazu der externe Übergabezustand aus 5b.

Der entscheidende Wiedererkennungswert ist nicht nur das violett-gelbe Erscheinungsbild. Es ist die konsequente Trennung zwischen **einem Gegenstand, mehreren Inseraten und der einen Entscheidung, die gerade noch fehlt**. Das sollte Wiederwert besser können als jede einzelne Marktplatz-App.
