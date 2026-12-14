# Gegenlesen: frage-design-wiederwert-entwurf-1

Stand: 2026-12-14 18:09 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-wiederwert-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/wiederwert-design/start-0-marktfuehrer.jpg docs/qualitaet/gegenlesen/eingabe/wiederwert-design/fotos-0-marktfuehrer.jpg docs/qualitaet/gegenlesen/eingabe/wiederwert-design/inserate-0-marktfuehrer.jpg docs/qualitaet/gegenlesen/eingabe/wiederwert-design/inserat-0-marktfuehrer.jpg docs/qualitaet/gegenlesen/eingabe/wiederwert-design/veroeffentlichen-0-marktfuehrer.jpg docs/qualitaet/gegenlesen/eingabe/wiederwert-design/profil-0-marktfuehrer.jpg · geschätzte Kosten: 0.91 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil

**Name: Druckbogen**

**Inspiration:** Ein gut gesetztes Warenverzeichnis aus einer Druckerei: kräftige Überschriften, unterschiedlich starke Trennlinien, handfeste Preisangaben und ein gelber Registerstreifen, der die nächste wichtige Stelle kennzeichnet.

**Schriftpaar (Google Fonts):**

| Schrift | Verwendung | Schnitte |
|---|---|---|
| **Source Sans 3** | Bedienung, Beschreibungen, Eingaben, Erläuterungen | 400, 600, 700 |
| **Bitter** | Überschriften, Artikelbezeichnungen, Geldbeträge | 600, 700, 800 |

Bitter bringt Eigenständigkeit, ohne die gesamte Bedienoberfläche mit einer Serifenschrift zu belasten. Beträge erhalten Tabellenziffern.

```css
:root {
  --bg: #F8F8FB;
  --card: #FFFFFF;
  --ink: #20192C;
  --sub: #595366;
  --line: 2px solid #20192C;
  --hair: 1px solid #BEB9CA;
  --ac: #542398;
  --onac: #FFFFFF;
  --ac2: #FFE36A;
  --warn: #9C3025;
  --ok: #135C50;
  --tint: #EDE7F8;
  --radius: 4px;
  --rule: 3px;
  --font: "Source Sans 3", sans-serif;
  --font-head: "Bitter", serif;
  --font-num: "Bitter", serif;
}
```

### Gestaltungsprinzipien

| Merkmal | Festlegung |
|---|---|
| **Markenzeichen 1: Doppelsteg** | Zwei unterschiedlich lange, gegeneinander versetzte Druckstriche in Violett und Gelb. Auf dem Start als Absender, nicht als Dekoration vor jeder Zeile. |
| **Markenzeichen 2: Wertreiter** | Kräftiger Betrag mit leicht hochgestelltem Währungszeichen auf gelbem Grund. Für Einnahmen und bewusst hervorgehobene Preise. |
| **Markenzeichen 3: Arbeitskante** | Eine violette Linie entlang des aktuell zu bearbeitenden Abschnitts. Keine Schattenkarte. |
| Farbdisziplin | Violett für Handlungen, Gelb für ausgewählte Informationen, Dunkelrot für fehlende Angaben, Dunkelpetrol für bestätigte Zustände. Status zusätzlich immer als Text. |
| Schriftstufen | 28–32 px Seitentitel, 20–24 px Abschnittstitel, 18 px Bedienung und Inhalt, 16 px Erläuterungen. Keine winzigen Feldbeschriftungen. |
| Flächen | Zusammengehöriges durch Abstand und Linien organisieren. Weiß nur dort einsetzen, wo es etwas vom Arbeitsgrund abhebt. |
| Bedienung | Wichtige Aktionen mit ausgeschriebenem Verb. Kein rätselhaftes Plus als einzige Möglichkeit, ein Teil anzulegen. |
| Große Schrift | Reihen dürfen umbrechen, Zahlen unter Bezeichnungen wandern, Inhalte vertikal wachsen. Keine Informationsvermittlung ausschließlich über Position oder Farbe. |
| Lokalisierung | Keine fest eingebauten Textbreiten für Schaltflächen. Währung, Zahlen und Datumsformat abhängig vom Markt. Die Beispiele zeigen Deutschland. |

**Einordnung der Aussagen:**

- **Sicher:** Die sechs vorgelegten Vergleichsbilder zeigen die beschriebenen Kachel-, Karten-, Formular- und Navigationsmuster. Die folgenden Entwürfe ändern deren Aufbau ausdrücklich.
- **Aus dem Gedächtnis, nicht aktuell nachgeschlagen:** Apple empfiehlt für interaktive Elemente grundsätzlich ausreichend große Berührungsflächen; 44 × 44 pt ist die bekannte Richtgröße. Für die native Umsetzung würde ich Dynamic Type und VoiceOver vorsehen.
- **Entwurfsannahme:** Sämtliche Artikelzustände, Beträge, Konten, Preisbegründungen und Bearbeitungsstände unten sind Beispieldaten, keine erhobenen Marktdaten.
- **Nicht verifiziert:** Die aktuellen Pflichtfelder, Übergabemöglichkeiten und Freigabeschritte der einzelnen Börsen. Die Entwürfe dürfen keine technische Unterstützung versprechen, die die jeweilige Integration nicht tatsächlich bietet.

**Wichtiger Widerspruch zum bequemen Produktansatz:** Wiederwert sollte weder auf dem Start noch beim Veröffentlichen eine einzige große Zahl „Online“ führen, wenn der Zustand nur aus der Übergabe an eine fremde App abgeleitet wurde. *Übergeben*, *vom Nutzer als veröffentlicht bestätigt* und *von der Börse bestätigt* sind unterschiedliche Zustände.

## 2. Die zwölf Bildschirmvarianten

Die HTML-Blöcke setzen die Variablen aus Abschnitt 1 und die beiden geladenen Schriftfamilien voraus. Die Fahrradzeichnungen sind eigenständige Inline-SVG-Platzhalter für Nutzerfotos. Die Ansichten sind statisch; Texteingaben, Navigation, Auswahlzustände und Schaltflächen zeigen den beabsichtigten Zustand.

Die Beispieldaten bilden einen gemeinsamen Stapel mit drei Teilen und sechs Inseraten. Die Bildschirme 4 und 5 zeigen spätere Bearbeitungsschritte.

### 1-a Arbeitszettel: Statt Kennzahlenkacheln und einer Artikelliste führt eine konkrete nächste Aufgabe in den Stapel, während Einnahmen und Neuerfassung eigene Arbeitsbereiche erhalten.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:48px 21px 36px;font-size:18px;line-height:1.28;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <div style="display:flex;gap:12px;align-items:center">
        <div style="width:35px">
          <div style="height:7px;background:var(--ac);width:31px"></div>
          <div style="height:7px;background:var(--ac2);width:25px;margin:4px 0 0 9px"></div>
        </div>
        <strong style="font:800 22px var(--font-head)">Wiederwert</strong>
      </div>
      <span style="color:var(--ac);font-weight:600">Profil</span>
    </div>
    <div style="margin:29px 0 12px;display:flex;justify-content:space-between;align-items:baseline;gap:8px;flex-wrap:wrap">
      <strong style="font:700 30px/1.15 var(--font-head)">Mein Stapel</strong>
      <span style="color:var(--ac);font-weight:600">Suchen</span>
    </div>
    <div style="border-top:var(--line);padding:11px 0;color:var(--sub)">3 Teile · 6 Inserate · 2 Angaben offen</div>
    <section style="background:var(--tint);border-left:var(--rule) solid var(--ac);padding:15px 15px 17px;margin:5px 0 21px">
      <div style="font-size:16px;color:var(--ac);font-weight:700;letter-spacing:.045em">ALS NÄCHSTES</div>
      <div style="font:700 22px/1.23 var(--font-head);margin:8px 0 5px">Kinderfahrrad 16 Zoll</div>
      <div>Bei eBay fehlt noch der Versand.</div>
      <div style="margin-top:15px;display:inline-block;background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:12px 19px;font-weight:700">Versand ergänzen →</div>
    </section>
    <div style="display:flex;justify-content:space-between;align-items:baseline;flex-wrap:wrap;gap:5px">
      <strong style="font:700 21px var(--font-head)">Alle drei Teile</strong>
      <span style="font-size:16px;color:var(--sub)">Preisvorschlag</span>
    </div>
    <div style="margin-top:9px;border-top:var(--line)">
      <div style="padding:12px 0;border-bottom:var(--hair);display:flex;justify-content:space-between;gap:8px">
        <div><b>Kinderfahrrad 16 Zoll</b><br><span style="color:var(--warn);font-size:16px">Versand fehlt · eBay</span></div>
        <b style="font:700 21px var(--font-num);white-space:nowrap">60 €</b>
      </div>
      <div style="padding:12px 0;border-bottom:var(--hair);display:flex;justify-content:space-between;gap:8px">
        <div><b>Lego Feuerwehr</b><br><span style="color:var(--ok);font-size:16px">Beide Inserate geprüft</span></div>
        <b style="font:700 21px var(--font-num);white-space:nowrap">25 €</b>
      </div>
      <div style="padding:12px 0;border-bottom:var(--hair);display:flex;justify-content:space-between;gap:8px">
        <div><b>Winterjacke Gr. 40</b><br><span style="color:var(--warn);font-size:16px">Material fehlt · Vinted</span></div>
        <b style="font:700 21px var(--font-num);white-space:nowrap">18 €</b>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin:20px 0;gap:10px;flex-wrap:wrap">
      <div><b>Einnahmen im Juni</b><br><span style="color:var(--sub);font-size:16px">2 verkaufte Teile · Ansehen</span></div>
      <div style="font:800 29px var(--font-num);font-variant-numeric:tabular-nums">72 <sup style="background:var(--ac2);font-size:17px;padding:1px 5px">€</sup></div>
    </div>
    <div style="border-top:var(--line);padding-top:14px;display:flex;align-items:center;justify-content:space-between;gap:10px;flex-wrap:wrap">
      <span style="color:var(--ac);font-weight:700">Alle Inserate</span>
      <div style="background:var(--ac);color:var(--onac);padding:14px 20px;border-radius:var(--radius);font-weight:700">Teil aufnehmen</div>
    </div>
  </div>
</div>
```

### 1-b Verkaufsbuch: Statt einer gleich gewichteten Startübersicht öffnet sich ein Verkaufsbuch mit Einnahmenzeile, Arbeitsregistern und nach Bearbeitungsstand gegliederten Einträgen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:47px 21px 36px;font-size:18px;line-height:1.3;overflow-wrap:anywhere">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <div style="display:flex;gap:12px;align-items:center">
        <div style="width:34px"><div style="height:7px;width:30px;background:var(--ac)"></div><div style="height:7px;width:24px;background:var(--ac2);margin:4px 0 0 9px"></div></div>
        <b style="font:800 22px var(--font-head)">Wiederwert</b>
      </div>
      <span style="color:var(--ac);font-weight:600">Profil</span>
    </div>
    <div style="margin-top:23px;border-top:var(--line);border-bottom:var(--hair);padding:15px 0;display:flex;align-items:center;justify-content:space-between;gap:12px;flex-wrap:wrap">
      <div><div style="font-weight:700">Im Juni eingenommen</div><div style="color:var(--sub);font-size:16px">2 Verkäufe ansehen →</div></div>
      <div style="font:800 36px var(--font-num);font-variant-numeric:tabular-nums">72 <sup style="background:var(--ac2);padding:1px 5px;font-size:19px">€</sup></div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;gap:9px;flex-wrap:wrap;margin:24px 0 16px">
      <b style="font:700 28px var(--font-head)">Verkaufsbuch</b>
      <div style="padding:12px 14px;background:var(--ac);color:var(--onac);font-weight:700;border-radius:var(--radius)">Neues Teil</div>
    </div>
    <div style="display:flex;gap:22px;flex-wrap:wrap;border-bottom:var(--hair);font-weight:600">
      <span style="padding:8px 0;color:var(--ac);border-bottom:var(--rule) solid var(--ac)">Stapel 3</span>
      <span style="padding:8px 0">Inserate 6</span>
      <span style="padding:8px 0">Verkauft 2</span>
    </div>
    <div style="margin:18px 0 20px;padding:11px 0;border-bottom:var(--hair);color:var(--sub)">Teil oder Börse suchen</div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;gap:8px">
      <b style="font:700 21px var(--font-head);color:var(--warn)">Noch zu prüfen</b>
      <span style="font-size:16px;color:var(--sub)">Schätzung</span>
    </div>
    <div style="margin-top:10px;border-top:var(--line)">
      <div style="padding:14px 0;display:flex;gap:13px;border-bottom:var(--hair)">
        <span style="font:700 18px var(--font-num);color:var(--sub)">01</span>
        <div style="flex:1;min-width:0"><b>Kinderfahrrad 16 Zoll</b><div style="font-size:16px;margin-top:4px">eBay: Versand fehlt</div><div style="font-size:16px;color:var(--ok)">Kleinanzeigen: geprüft</div></div>
        <b style="white-space:nowrap;font:700 20px var(--font-num)">60 €</b>
      </div>
      <div style="padding:14px 0;display:flex;gap:13px;border-bottom:var(--hair)">
        <span style="font:700 18px var(--font-num);color:var(--sub)">02</span>
        <div style="flex:1;min-width:0"><b>Winterjacke Gr. 40</b><div style="font-size:16px;margin-top:4px">Vinted: Material fehlt</div><div style="font-size:16px;color:var(--ok)">eBay: geprüft</div></div>
        <b style="white-space:nowrap;font:700 20px var(--font-num)">18 €</b>
      </div>
    </div>
    <div style="margin-top:23px;font:700 21px var(--font-head)">Bereit zur Freigabe</div>
    <div style="border-top:var(--line);margin-top:10px;padding:14px 0;display:flex;gap:13px">
      <span style="font:700 18px var(--font-num);color:var(--sub)">03</span>
      <div style="flex:1"><b>Lego Feuerwehr</b><div style="font-size:16px;color:var(--ok);margin-top:4px">2 geprüfte Inserate</div></div>
      <b style="white-space:nowrap;font:700 20px var(--font-num)">25 €</b>
    </div>
    <div style="color:var(--ac);font-weight:700;padding:14px 0">Geprüfte Inserate ansehen →</div>
  </div>
</div>
```

### 2-a Fototisch: Statt eines vollständigen Eingabeformulars mit kleinen Fotokacheln stehen ein großes Titelbild, eindeutige Fotoaktionen und eine angekreuzte Börsenliste im Vordergrund.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:47px 21px 35px;font-size:18px;line-height:1.27;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;color:var(--ac);font-weight:600"><span>‹ Stapel</span><span>Abbrechen</span></div>
    <div style="font:700 29px/1.2 var(--font-head);margin:19px 0 13px">Teil aufnehmen</div>
    <div style="background:var(--tint);position:relative;border-bottom:var(--line)">
      <svg viewBox="0 0 340 165" style="display:block;width:100%;height:166px" role="img" aria-label="Beispielfoto eines Kinderfahrrads">
        <path d="M0 128H340V165H0Z" fill="var(--card)"/>
        <g fill="none" stroke="var(--sub)" stroke-width="var(--rule)">
          <circle cx="87" cy="108" r="41"/><circle cx="253" cy="108" r="41"/>
          <path d="M46 108H128M87 67V149M212 108H294M253 67V149"/>
        </g>
        <g fill="none" stroke="var(--ink)" stroke-width="var(--rule)">
          <circle cx="87" cy="108" r="45"/><circle cx="253" cy="108" r="45"/>
          <path d="M87 108L129 52L157 109H87M157 109L222 55L129 52M253 108L214 35L231 26H246M129 52L123 38M108 38H137"/>
        </g>
        <path d="M129 52L140 53L160 99L218 51L225 57L157 117Z" fill="var(--ac)"/>
        <circle cx="157" cy="109" r="10" fill="var(--ac2)" stroke="var(--ink)" stroke-width="var(--rule)"/>
        <path d="M157 109L170 126H183" fill="none" stroke="var(--ink)" stroke-width="var(--rule)"/>
      </svg>
      <span style="position:absolute;left:10px;top:10px;background:var(--ac2);padding:4px 9px;font-weight:700;font-size:16px">Titelbild</span>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;gap:8px;flex-wrap:wrap;padding:12px 0">
      <b>1 von 4 Fotos</b><span style="color:var(--ac);font-weight:600">Foto ändern</span>
    </div>
    <div style="display:flex;gap:10px;flex-wrap:wrap">
      <div style="flex:1;min-width:120px;padding:12px 8px;border:var(--rule) solid var(--ac);border-radius:var(--radius);color:var(--ac);font-weight:700;text-align:center">Noch ein Foto</div>
      <div style="flex:1;min-width:120px;padding:12px 8px;border:var(--hair);border-radius:var(--radius);font-weight:600;text-align:center">Aus Fotos</div>
    </div>
    <div style="font:700 23px/1.2 var(--font-head);margin:23px 0 9px">Wo möchtest du verkaufen?</div>
    <div style="border-top:var(--line)">
      <label style="display:flex;align-items:center;gap:13px;min-height:46px;border-bottom:var(--hair)">
        <input type="checkbox" checked style="width:23px;height:23px;accent-color:var(--ac);margin:0"><b>Kleinanzeigen</b>
      </label>
      <label style="display:flex;align-items:center;gap:13px;min-height:46px;border-bottom:var(--hair)">
        <input type="checkbox" checked style="width:23px;height:23px;accent-color:var(--ac);margin:0"><b>eBay</b><span style="color:var(--sub);margin-left:auto;font-size:16px">Verbunden</span>
      </label>
      <label style="display:flex;align-items:center;gap:13px;min-height:46px;border-bottom:var(--hair)">
        <input type="checkbox" style="width:23px;height:23px;accent-color:var(--ac);margin:0">Vinted
      </label>
      <label style="display:flex;align-items:center;gap:13px;min-height:46px;border-bottom:var(--hair)">
        <input type="checkbox" style="width:23px;height:23px;accent-color:var(--ac);margin:0">willhaben
      </label>
    </div>
    <div style="padding:12px 0;color:var(--ac);font-weight:600">Weitere Börsen anzeigen</div>
    <div style="margin:3px 0 11px;color:var(--sub);font-size:16px">Du prüfst beide Entwürfe vor dem Veröffentlichen.</div>
    <div style="background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:15px 17px;font-weight:700;display:flex;justify-content:space-between;gap:10px">
      <span>2 Inserate vorbereiten</span><span>→</span>
    </div>
  </div>
</div>
```

### 2-b Aufnahmeauftrag: Statt einer festen Formularfolge trennt ein nummerierter Aufnahmeauftrag die Börsenwahl von der Fotografie und ermöglicht die frühe Kontrolle der Zielbörsen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:47px 21px 35px;font-size:18px;line-height:1.3;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;color:var(--ac);font-weight:600"><span>‹ Übersicht</span><span>Verwerfen</span></div>
    <div style="font:700 29px/1.2 var(--font-head);margin:18px 0 20px">Ein neues Teil</div>
    <div style="display:flex;gap:13px;align-items:baseline;border-top:var(--line);padding-top:12px">
      <b style="font:700 24px var(--font-num);color:var(--ac)">01</b>
      <b style="font:700 22px var(--font-head)">Börsen auswählen</b>
    </div>
    <div style="margin:8px 0 9px 42px;color:var(--sub);font-size:16px">Aus deiner Vorauswahl übernommen</div>
    <div style="background:var(--card);padding:0 13px">
      <label style="display:flex;align-items:center;justify-content:space-between;gap:10px;min-height:49px;border-bottom:var(--hair)">
        <b>Kleinanzeigen</b><input type="checkbox" checked style="width:24px;height:24px;accent-color:var(--ac)">
      </label>
      <label style="display:flex;align-items:center;justify-content:space-between;gap:10px;min-height:49px">
        <b>eBay</b><input type="checkbox" checked style="width:24px;height:24px;accent-color:var(--ac)">
      </label>
    </div>
    <div style="padding:13px 0;color:var(--ac);font-weight:600">Vinted, willhaben, Ricardo und weitere</div>
    <div style="display:flex;align-items:baseline;gap:13px;margin:16px 0 14px;border-top:var(--line);padding-top:13px">
      <b style="font:700 24px var(--font-num);color:var(--ac)">02</b>
      <b style="font:700 22px var(--font-head)">Fotos aufnehmen</b>
    </div>
    <div style="display:flex;gap:14px;align-items:stretch;flex-wrap:wrap">
      <div style="flex:1;min-width:142px;background:var(--tint)">
        <svg viewBox="0 0 170 150" style="width:100%;height:146px;display:block" role="img" aria-label="Beispielfoto Kinderfahrrad">
          <path d="M0 113H170V150H0Z" fill="var(--card)"/>
          <g stroke="var(--ink)" stroke-width="var(--rule)" fill="none">
            <circle cx="39" cy="98" r="29"/><circle cx="131" cy="98" r="29"/>
            <path d="M39 98L62 57L79 98H39M79 98L112 57H62M131 98L106 39H124M62 57L58 46H48M48 46H68"/>
          </g>
          <path d="M62 57L69 57L81 91L109 53L114 60L79 103Z" fill="var(--ac)"/>
          <circle cx="79" cy="98" r="7" fill="var(--ac2)" stroke="var(--ink)" stroke-width="var(--rule)"/>
        </svg>
        <div style="background:var(--ac2);font-weight:700;padding:5px 10px;font-size:16px">1 · Titelbild</div>
      </div>
      <div style="flex:1;min-width:135px;padding-top:3px">
        <b style="font:700 22px var(--font-head)">1 von 4</b>
        <div style="margin-top:9px;padding:12px 0;border-top:var(--hair);color:var(--ac);font-weight:700">Fotografieren</div>
        <div style="padding:12px 0;border-top:var(--hair);color:var(--ac);font-weight:700">Auswählen</div>
        <div style="padding:10px 0;border-top:var(--hair);color:var(--sub)">Entfernen</div>
      </div>
    </div>
    <div style="margin:14px 0 24px;font-size:16px;color:var(--sub)">Zeig auch Gebrauchsspuren. So lässt sich der Zustand besser einschätzen.</div>
    <div style="border-top:var(--line);padding-top:15px">
      <div style="display:flex;align-items:center;justify-content:space-between;gap:12px;flex-wrap:wrap">
        <div><b>2 Entwürfe</b><div style="font-size:16px;color:var(--sub)">Noch nicht online</div></div>
        <div style="background:var(--ac);color:var(--onac);padding:15px 19px;border-radius:var(--radius);font-weight:700">Vorbereiten →</div>
      </div>
    </div>
  </div>
</div>
```

### 3-a Teileverzeichnis: Statt gleichartiger Karten je Inserat erscheint jedes Teil genau einmal mit seinen zugehörigen Börsen und deren konkreten Bearbeitungsständen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:47px 21px 36px;font-size:18px;line-height:1.28;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;color:var(--ac);font-weight:600"><span>‹ Stapel</span><span>Suchen</span></div>
    <div style="font:700 30px/1.2 var(--font-head);margin:20px 0 7px">Meine Inserate</div>
    <div style="color:var(--sub)">3 Teile · 6 Inserate</div>
    <div style="margin-top:18px;display:flex;gap:18px;align-items:baseline;flex-wrap:wrap;border-bottom:var(--hair)">
      <b style="color:var(--ac);border-bottom:var(--rule) solid var(--ac);padding:9px 0">Alle 6</b>
      <span style="padding:9px 0">Offen 2</span>
      <span style="padding:9px 0">Geprüft 4</span>
    </div>
    <div style="margin:19px 0 8px;display:flex;justify-content:space-between;align-items:baseline;gap:12px;flex-wrap:wrap">
      <b style="font:700 21px/1.25 var(--font-head)">Kinderfahrrad 16 Zoll</b>
      <span style="font:700 19px var(--font-num)">60 €</span>
    </div>
    <div style="border-top:var(--line)">
      <div style="border-left:var(--rule) solid var(--ac);background:var(--tint);padding:13px 10px;display:flex;justify-content:space-between;gap:8px;flex-wrap:wrap">
        <b>eBay</b><b style="color:var(--warn)">Versand fehlt →</b>
      </div>
      <div style="padding:13px 10px;display:flex;justify-content:space-between;gap:8px;flex-wrap:wrap;border-bottom:var(--hair)">
        <span>Kleinanzeigen</span><span style="color:var(--ok);font-weight:600">Geprüft</span>
      </div>
    </div>
    <div style="margin:22px 0 8px;display:flex;justify-content:space-between;align-items:baseline;gap:12px;flex-wrap:wrap">
      <b style="font:700 21px var(--font-head)">Lego Feuerwehr</b>
      <span style="font:700 19px var(--font-num)">25 €</span>
    </div>
    <div style="border-top:var(--line)">
      <div style="padding:13px 10px;display:flex;justify-content:space-between;gap:8px;flex-wrap:wrap;border-bottom:var(--hair)">
        <span>eBay</span><span style="color:var(--ok);font-weight:600">Geprüft</span>
      </div>
      <div style="padding:13px 10px;display:flex;justify-content:space-between;gap:8px;flex-wrap:wrap;border-bottom:var(--hair)">
        <span>Kleinanzeigen</span><span style="color:var(--ok);font-weight:600">Geprüft</span>
      </div>
    </div>
    <div style="margin:22px 0 8px;display:flex;justify-content:space-between;align-items:baseline;gap:12px;flex-wrap:wrap">
      <b style="font:700 21px var(--font-head)">Winterjacke Gr. 40</b>
      <span style="font:700 19px var(--font-num)">18 €</span>
    </div>
    <div style="border-top:var(--line)">
      <div style="padding:13px 10px;display:flex;justify-content:space-between;gap:8px;flex-wrap:wrap;border-bottom:var(--hair)">
        <b>Vinted</b><b style="color:var(--warn)">Material fehlt →</b>
      </div>
      <div style="padding:13px 10px;display:flex;justify-content:space-between;gap:8px;flex-wrap:wrap;border-bottom:var(--hair)">
        <span>eBay</span><span style="color:var(--ok);font-weight:600">Geprüft</span>
      </div>
    </div>
    <div style="font-size:16px;color:var(--sub);margin:13px 0">Preise sind Vorschläge. Noch nichts veröffentlicht.</div>
    <div style="display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap">
      <span style="font-weight:600;color:var(--ac)">Offene zuerst</span>
      <div style="background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:14px 16px;font-weight:700">4 zur Freigabe →</div>
    </div>
  </div>
</div>
```

### 3-b Prüfliste: Statt einer langen Folge von Entwurfskarten werden zuerst ausschließlich die fehlenden Angaben bearbeitet, darunter folgt ein getrenntes Verzeichnis der freigabefähigen Inserate.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:47px 21px 35px;font-size:18px;line-height:1.28;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;gap:12px;color:var(--ac);font-weight:600">
      <span>‹ Übersicht</span><span>Nach Teil sortieren</span>
    </div>
    <div style="font:700 30px/1.15 var(--font-head);margin:22px 0 8px">Inserate prüfen</div>
    <div style="color:var(--sub)">6 Inserate für 3 Teile</div>
    <div style="display:flex;margin:17px 0 9px;gap:4px" aria-label="Vier von sechs Inseraten geprüft">
      <div style="height:8px;flex:4;background:var(--ac)"></div>
      <div style="height:8px;flex:2;background:var(--ac2)"></div>
    </div>
    <div style="display:flex;justify-content:space-between;gap:10px;font-size:16px">
      <b>4 geprüft</b><b style="color:var(--warn)">2 Angaben fehlen</b>
    </div>
    <div style="margin:26px 0 10px;font:700 23px var(--font-head)">Noch zu ergänzen</div>
    <div style="border-top:var(--line);background:var(--card)">
      <div style="padding:14px 13px;border-left:var(--rule) solid var(--ac)">
        <div style="display:flex;justify-content:space-between;gap:12px;flex-wrap:wrap">
          <b>Kinderfahrrad 16 Zoll</b><span style="font-size:16px;color:var(--sub)">eBay</span>
        </div>
        <div style="display:flex;justify-content:space-between;align-items:center;gap:10px;margin-top:10px;flex-wrap:wrap">
          <b style="color:var(--warn)">Versand fehlt</b>
          <div style="padding:11px 16px;background:var(--ac);color:var(--onac);font-weight:700;border-radius:var(--radius)">Ergänzen →</div>
        </div>
      </div>
      <div style="border-top:var(--hair);padding:14px 13px">
        <div style="display:flex;justify-content:space-between;gap:12px;flex-wrap:wrap">
          <b>Winterjacke Gr. 40</b><span style="font-size:16px;color:var(--sub)">Vinted</span>
        </div>
        <div style="display:flex;align-items:center;justify-content:space-between;gap:10px;margin-top:10px;flex-wrap:wrap">
          <b style="color:var(--warn)">Material fehlt</b>
          <span style="color:var(--ac);font-weight:700;padding:9px 0">Ergänzen →</span>
        </div>
      </div>
    </div>
    <div style="margin:25px 0 10px;display:flex;align-items:baseline;justify-content:space-between;gap:8px;flex-wrap:wrap">
      <b style="font:700 22px var(--font-head)">Bereit zur Freigabe</b>
      <b style="background:var(--ac2);padding:1px 8px">4</b>
    </div>
    <div style="border-top:var(--line)">
      <div style="padding:11px 0;border-bottom:var(--hair);display:flex;justify-content:space-between;align-items:baseline;gap:10px">
        <div><b>Kinderfahrrad 16 Zoll</b><br><span style="font-size:16px;color:var(--sub)">Kleinanzeigen</span></div>
        <b style="font:700 19px var(--font-num);white-space:nowrap">60 €</b>
      </div>
      <div style="padding:11px 0;border-bottom:var(--hair);display:flex;justify-content:space-between;align-items:baseline;gap:10px">
        <div><b>Lego Feuerwehr</b><br><span style="font-size:16px;color:var(--sub)">Kleinanzeigen und eBay</span></div>
        <b style="font:700 19px var(--font-num);white-space:nowrap">25 €</b>
      </div>
      <div style="padding:11px 0;border-bottom:var(--hair);display:flex;justify-content:space-between;align-items:baseline;gap:10px">
        <div><b>Winterjacke Gr. 40</b><br><span style="font-size:16px;color:var(--sub)">eBay</span></div>
        <b style="font:700 19px var(--font-num);white-space:nowrap">18 €</b>
      </div>
    </div>
    <div style="font-size:16px;color:var(--sub);margin:12px 0">Geprüft heißt noch nicht veröffentlicht.</div>
    <div style="border-top:var(--rule) solid var(--ac);padding:13px 0;color:var(--ac);font-weight:700;display:flex;justify-content:space-between">
      <span>4 Inserate zur Freigabe</span><span>→</span>
    </div>
  </div>
</div>
```

### 4-a Korrekturbogen: Statt einer großen Fotofläche über gleichartigen Eingabefeldern stehen die fehlende Angabe und die nachvollziehbare Preisschätzung vor einem kompakten Feldverzeichnis.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:47px 21px 36px;font-size:18px;line-height:1.27;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;align-items:center;gap:10px">
      <span style="color:var(--ac);font-weight:600">‹ Inserate</span>
      <b style="background:var(--tint);padding:6px 12px">eBay</b>
    </div>
    <div style="margin:17px 0 5px;font:700 26px/1.2 var(--font-head)">Kinderfahrrad 16 Zoll</div>
    <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap;color:var(--ac);font-weight:600;font-size:16px">
      <span>Titel bearbeiten</span><span>1 Foto ansehen</span>
    </div>
    <div style="margin:18px 0;border-left:var(--rule) solid var(--warn);background:var(--card);padding:13px 14px">
      <div style="font-weight:700;color:var(--warn)">Versand fehlt noch</div>
      <div style="margin:5px 0 10px;font-size:16px">Möchtest du das Fahrrad verschicken?</div>
      <div style="background:var(--ac);color:var(--onac);font-weight:700;border-radius:var(--radius);padding:13px 15px;display:flex;justify-content:space-between;gap:8px">
        <span>Versand festlegen</span><span>→</span>
      </div>
    </div>
    <div style="border-top:var(--line);padding-top:12px">
      <div style="display:flex;justify-content:space-between;align-items:baseline;gap:10px;flex-wrap:wrap">
        <b style="font:700 22px var(--font-head)">Dein Angebotspreis</b>
        <span style="font-size:16px;color:var(--ac);font-weight:600">Ändern</span>
      </div>
      <div style="margin:8px 0;display:flex;gap:18px;align-items:center;flex-wrap:wrap">
        <div style="font:800 32px var(--font-num)">60 <sup style="font-size:18px;background:var(--ac2);padding:1px 5px">€</sup></div>
        <div style="color:var(--sub);font-size:16px">Schätzung<br><b style="color:var(--ink)">50–70 €</b></div>
      </div>
      <div style="font-size:16px;color:var(--sub)">16 Zoll und guter Zustand sprechen dafür. Gebrauchsspuren am Lenker mindern den Wert.</div>
      <div style="margin:8px 0 16px;font-size:16px;font-weight:600;color:var(--ac)">Wie wurde das geschätzt?</div>
    </div>
    <div style="border-top:var(--line)">
      <div style="display:flex;justify-content:space-between;gap:12px;flex-wrap:wrap;padding:12px 0;border-bottom:var(--hair)">
        <span style="color:var(--sub)">Kategorie</span><b>Fahrräder › Kinder</b>
      </div>
      <div style="display:flex;justify-content:space-between;gap:12px;flex-wrap:wrap;padding:12px 0;border-bottom:var(--hair)">
        <span style="color:var(--sub)">Zustand</span><b>Gebraucht</b>
      </div>
      <div style="display:flex;justify-content:space-between;gap:12px;flex-wrap:wrap;padding:12px 0;border-bottom:var(--hair)">
        <span style="color:var(--sub)">Angebotsformat</span><b>Festpreis</b>
      </div>
      <div style="padding:12px 0">
        <div style="display:flex;justify-content:space-between;gap:10px">
          <span style="color:var(--sub)">Beschreibung</span>
          <span style="color:var(--ac);font-weight:600">Bearbeiten</span>
        </div>
        <div style="margin-top:6px">Gut erhaltenes Kinderfahrrad mit 16-Zoll-Rädern. Kleine Gebrauchsspuren am Lenker.</div>
      </div>
    </div>
    <div style="border-top:var(--hair);padding:12px 0;color:var(--ac);font-weight:600">Weitere eBay-Angaben ansehen →</div>
    <div style="font-size:16px;color:var(--sub)">Entwurf gespeichert. Noch nicht veröffentlicht.</div>
  </div>
</div>
```

### 4-b Anzeigenabzug: Statt eines durchgehenden Formulars wird das Inserat als lesbare Anzeige mit einzeln bearbeitbaren Textabschnitten und einem getrennten Preis- und Versandbereich dargestellt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:47px 21px 36px;font-size:18px;line-height:1.3;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;gap:12px;color:var(--ac);font-weight:600">
      <span>‹ Alle Inserate</span><span>Fotos ändern</span>
    </div>
    <div style="margin:20px 0 10px;display:flex;align-items:center;justify-content:space-between;gap:10px;flex-wrap:wrap">
      <b style="font:700 24px var(--font-head)">Entwurf für eBay</b>
      <span style="font-size:16px;color:var(--warn);font-weight:700">1 Angabe offen</span>
    </div>
    <article style="background:var(--card);border-top:var(--line);padding:15px">
      <div style="display:flex;align-items:baseline;justify-content:space-between;gap:8px;flex-wrap:wrap">
        <span style="color:var(--sub);font-size:16px">Fahrräder › Kinder</span>
        <span style="font-size:16px;color:var(--ac);font-weight:600">Ändern</span>
      </div>
      <div style="font:700 25px/1.24 var(--font-head);margin:12px 0 7px">Kinderfahrrad 16 Zoll</div>
      <div style="color:var(--ac);font-size:16px;font-weight:600">Titel bearbeiten</div>
      <div style="display:flex;gap:20px;align-items:center;flex-wrap:wrap;margin:15px 0">
        <strong style="font:800 30px var(--font-num)">60 €</strong>
        <span style="color:var(--sub)">Festpreis · Gebraucht</span>
      </div>
      <div style="border-top:var(--hair);padding-top:12px">
        Gut erhaltenes Kinderfahrrad mit 16-Zoll-Rädern. Kleine Gebrauchsspuren am Lenker.
      </div>
      <div style="font-size:16px;color:var(--ac);font-weight:600;margin-top:9px">Beschreibung bearbeiten</div>
    </article>
    <div style="background:var(--tint);padding:14px 15px;border-left:var(--rule) solid var(--ac)">
      <div style="display:flex;justify-content:space-between;gap:10px;align-items:baseline;flex-wrap:wrap">
        <b>Preisschätzung</b><b style="font:700 22px var(--font-num)">50–70 €</b>
      </div>
      <div style="font-size:16px;margin:7px 0">16 Zoll, guter Zustand, mit leichten Gebrauchsspuren. Kein garantierter Verkaufspreis.</div>
      <div style="display:flex;gap:17px;flex-wrap:wrap;color:var(--ac);font-weight:600;font-size:16px">
        <span>Preis ändern</span><span>Begründung ansehen</span>
      </div>
    </div>
    <div style="margin:20px 0 9px;display:flex;justify-content:space-between;align-items:baseline;gap:10px;flex-wrap:wrap">
      <b style="font:700 22px var(--font-head)">Versand</b>
      <span style="color:var(--warn);font-size:16px;font-weight:700">Bitte auswählen</span>
    </div>
    <div style="border-top:var(--line)">
      <label style="display:flex;align-items:center;gap:12px;min-height:47px;border-bottom:var(--hair)">
        <input type="radio" name="versand4b" style="width:23px;height:23px;accent-color:var(--ac);margin:0">Nur Abholung
      </label>
      <label style="display:flex;align-items:center;gap:12px;min-height:47px;border-bottom:var(--hair)">
        <input type="radio" name="versand4b" style="width:23px;height:23px;accent-color:var(--ac);margin:0">Versand einrichten
      </label>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;gap:12px;flex-wrap:wrap;margin:16px 0">
      <span style="color:var(--ac);font-weight:600">Alle Felder</span>
      <div style="padding:13px 17px;background:var(--ac);color:var(--onac);font-weight:700;border-radius:var(--radius)">Entwurf speichern</div>
    </div>
    <div style="color:var(--sub);font-size:16px">Speichern veröffentlicht nichts.</div>
  </div>
</div>
```

### 5-a Übergabezettel: Statt eines Fortschrittsrings mit Börsenschaltern erklärt eine einzelne aktive Übergabe, was vorbereitet ist und welchen Schritt der Nutzer selbst bei der Börse ausführt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:47px 21px 36px;font-size:18px;line-height:1.3;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;gap:12px;color:var(--ac);font-weight:600"><span>‹ Inserate</span><span>Später fortsetzen</span></div>
    <div style="font:700 29px/1.2 var(--font-head);margin:21px 0 8px">Veröffentlichen</div>
    <div style="color:var(--sub)">Kinderfahrrad 16 Zoll · 60 €</div>
    <div style="display:flex;margin:22px 0 23px;gap:13px;align-items:stretch">
      <div style="flex:1;border-top:var(--rule) solid var(--ac);padding-top:9px">
        <b style="font-size:16px;color:var(--ac)">1 · Jetzt</b><div style="font-weight:700;margin-top:3px">Kleinanzeigen</div>
      </div>
      <div style="flex:1;border-top:var(--hair);padding-top:11px">
        <span style="font-size:16px;color:var(--sub)">2 · Danach</span><div style="margin-top:3px">eBay</div>
      </div>
    </div>
    <div style="font:700 25px/1.2 var(--font-head)">Bei Kleinanzeigen öffnen</div>
    <div style="margin:12px 0 17px;padding:13px 14px;background:var(--tint);border-left:var(--rule) solid var(--ac)">
      <b>Du schickst das Inserat dort ab.</b>
      <div style="margin-top:5px;font-size:16px">Wiederwert kann die Veröffentlichung bei Kleinanzeigen nicht selbst bestätigen.</div>
    </div>
    <div style="font:700 20px var(--font-head);margin-bottom:9px">Zum Übernehmen</div>
    <div style="border-top:var(--line)">
      <div style="padding:12px 0;display:flex;justify-content:space-between;gap:12px;align-items:center;border-bottom:var(--hair)">
        <div><span style="font-size:16px;color:var(--sub)">Titel</span><br><b>Kinderfahrrad 16 Zoll</b></div>
        <span style="color:var(--ac);font-weight:600">Kopieren</span>
      </div>
      <div style="padding:13px 0;display:flex;justify-content:space-between;gap:12px;border-bottom:var(--hair)">
        <span>Beschreibung</span><span style="color:var(--ac);font-weight:600">Kopieren</span>
      </div>
      <div style="padding:13px 0;display:flex;justify-content:space-between;gap:12px;border-bottom:var(--hair)">
        <span>1 Foto · 60 € · Abholung</span><span style="color:var(--ac);font-weight:600">Ansehen</span>
      </div>
    </div>
    <div style="margin:15px 0 13px;color:var(--sub);font-size:16px">Übernimm fehlende Angaben in der Börse und prüfe dort noch einmal alle Felder.</div>
    <div style="padding:16px 17px;background:var(--ac);color:var(--onac);font-weight:700;border-radius:var(--radius);display:flex;justify-content:space-between;gap:10px">
      <span>Kleinanzeigen öffnen</span><span>↗</span>
    </div>
    <div style="margin:21px 0 0;padding-top:14px;border-top:var(--line)">
      <b>Schon dort veröffentlicht?</b>
      <div style="color:var(--ac);font-weight:600;padding:10px 0">Ja, als veröffentlicht markieren</div>
    </div>
    <div style="color:var(--sub);font-size:16px">Oder diese Börse überspringen und mit eBay fortfahren.</div>
  </div>
</div>
```

### 5-b Freigabeprotokoll: Statt eines gemeinsamen Veröffentlichungsknopfs dokumentiert ein chronologisches Protokoll den Zustand jeder Börse und stellt die nächste direkte Freigabe gesondert heraus.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:47px 21px 36px;font-size:18px;line-height:1.28;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;color:var(--ac);font-weight:600;gap:12px">
      <span>‹ Zurück</span><span>Unterbrechen</span>
    </div>
    <div style="font:700 29px/1.2 var(--font-head);margin:21px 0 9px">Freigabe je Börse</div>
    <div style="display:flex;align-items:baseline;justify-content:space-between;gap:10px;flex-wrap:wrap;padding-bottom:15px;border-bottom:var(--line)">
      <b>Kinderfahrrad 16 Zoll</b><b style="font:700 21px var(--font-num)">60 €</b>
    </div>
    <div style="display:flex;gap:15px;padding:17px 0;border-bottom:var(--hair)">
      <span style="font:700 22px var(--font-num);color:var(--sub)">01</span>
      <div style="flex:1">
        <b style="font:700 20px var(--font-head)">Kleinanzeigen</b>
        <div style="margin:5px 0;color:var(--warn);font-weight:600">Übergeben · Veröffentlichung offen</div>
        <div style="font-size:16px;color:var(--sub)">Du hast die Börse geöffnet. Ist das Inserat dort jetzt online?</div>
        <div style="margin-top:10px;display:flex;gap:18px;flex-wrap:wrap;color:var(--ac);font-weight:600">
          <span>Ja, bestätigen</span><span>Erneut öffnen</span>
        </div>
      </div>
    </div>
    <div style="margin:22px 0 12px;display:flex;gap:15px;align-items:baseline">
      <span style="font:700 22px var(--font-num);color:var(--ac)">02</span>
      <b style="font:700 24px var(--font-head)">eBay direkt</b>
    </div>
    <div style="border-left:var(--rule) solid var(--ac);background:var(--card);padding:14px">
      <div style="display:flex;justify-content:space-between;align-items:baseline;gap:9px;flex-wrap:wrap">
        <span style="font-size:16px;color:var(--sub)">Verbundenes Konto</span><b>meinrad27</b>
      </div>
      <div style="padding:12px 0;border-bottom:var(--hair);display:flex;justify-content:space-between;gap:10px">
        <span>Festpreis</span><b style="font:700 22px var(--font-num)">60 €</b>
      </div>
      <div style="padding:12px 0;border-bottom:var(--hair);display:flex;justify-content:space-between;gap:10px">
        <span>Übergabe</span><b>Nur Abholung</b>
      </div>
      <div style="color:var(--ac);font-weight:600;padding:13px 0 2px">Vollständiges Inserat prüfen →</div>
    </div>
    <div style="margin:17px 0 12px">
      <b style="background:var(--ac2);padding:2px 5px">Vor der Freigabe</b>
      <div style="margin-top:9px">Prüfe die Bedingungen und mögliche Gebühren bei eBay.</div>
    </div>
    <div style="background:var(--ac);color:var(--onac);padding:16px 17px;font-weight:700;border-radius:var(--radius);display:flex;justify-content:space-between;gap:10px">
      <span>Zur eBay-Freigabe</span><span>→</span>
    </div>
    <div style="margin-top:11px;color:var(--sub);font-size:16px">Erst deine abschließende Bestätigung löst die Veröffentlichung aus.</div>
    <div style="margin-top:15px;border-top:var(--hair);padding:13px 0;color:var(--ac);font-weight:600">Diese Börse überspringen</div>
  </div>
</div>
```

### 6-a Verbindungsregister: Statt eines Avatars mit allgemeiner Menüliste stehen die tatsächlichen Verbindungen, ihre Möglichkeiten und die wichtigsten Vorgaben unmittelbar im Profil.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:47px 21px 36px;font-size:18px;line-height:1.28;overflow-wrap:anywhere">
    <div style="color:var(--ac);font-weight:600">‹ Übersicht</div>
    <div style="font:700 30px var(--font-head);margin:19px 0 22px">Profil &amp; Börsen</div>
    <div style="display:flex;justify-content:space-between;gap:10px;align-items:baseline;flex-wrap:wrap;margin-bottom:10px">
      <b style="font:700 22px var(--font-head)">Direkte Verbindung</b>
      <span style="font-size:16px;color:var(--sub)">1 Konto</span>
    </div>
    <div style="background:var(--card);border-top:var(--line);border-left:var(--rule) solid var(--ac);padding:14px">
      <div style="display:flex;justify-content:space-between;gap:10px;align-items:baseline;flex-wrap:wrap">
        <b style="font:700 22px var(--font-head)">eBay</b>
        <b style="color:var(--ok)">Verbunden</b>
      </div>
      <div style="margin:6px 0 12px">Konto: meinrad27</div>
      <div style="color:var(--ac);font-weight:600">Verbindung verwalten →</div>
    </div>
    <div style="margin:12px 0 20px;color:var(--sub);font-size:16px">Die Anmeldung erfolgt bei eBay. Wiederwert fragt nie nach deinem Börsenpasswort.</div>
    <div style="font:700 21px var(--font-head);margin-bottom:9px">Übergabe an die Börse</div>
    <div style="border-top:var(--line)">
      <div style="padding:12px 0;display:flex;justify-content:space-between;gap:12px;flex-wrap:wrap;border-bottom:var(--hair)">
        <b>Kleinanzeigen</b><span style="color:var(--sub)">App oder Website</span>
      </div>
      <div style="padding:12px 0;display:flex;justify-content:space-between;gap:12px;flex-wrap:wrap;border-bottom:var(--hair)">
        <b>Vinted</b><span style="color:var(--sub)">App oder Website</span>
      </div>
      <div style="padding:12px 0;color:var(--ac);font-weight:600">Weitere Börsen ansehen →</div>
    </div>
    <div style="margin:16px 0 9px;font:700 21px var(--font-head)">Voreinstellungen</div>
    <div style="border-top:var(--line)">
      <div style="padding:13px 0;border-bottom:var(--hair)">
        <div style="color:var(--sub);font-size:16px">Börsen für neue Teile</div>
        <div style="display:flex;justify-content:space-between;gap:10px;margin-top:4px;flex-wrap:wrap">
          <b>Kleinanzeigen, eBay</b><span style="color:var(--ac);font-weight:600">Ändern</span>
        </div>
      </div>
      <div style="display:flex;justify-content:space-between;gap:10px;padding:13px 0;border-bottom:var(--hair);flex-wrap:wrap">
        <span>Land</span><b style="color:var(--ac)">Deutschland ›</b>
      </div>
      <div style="display:flex;justify-content:space-between;gap:10px;padding:13px 0;border-bottom:var(--hair);flex-wrap:wrap">
        <span>Sprache</span><b style="color:var(--ac)">Deutsch ›</b>
      </div>
    </div>
    <div style="display:flex;gap:19px;flex-wrap:wrap;margin-top:20px;color:var(--ac);font-weight:600">
      <span>Abo verwalten</span><span>Datenschutz</span><span>Hilfe</span>
    </div>
  </div>
</div>
```

### 6-b Verkaufsprofil: Statt einer Kontomenüliste bildet ein direkt veränderbarer Satz von Verkaufsvorgaben den Einstieg, während Verbindungen und Vertragsverwaltung getrennt darunterliegen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:47px 21px 36px;font-size:18px;line-height:1.28;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;color:var(--ac);font-weight:600">
      <span>‹ Stapel</span><span>Hilfe</span>
    </div>
    <div style="font:700 29px/1.2 var(--font-head);margin:20px 0 7px">Mein Verkaufsprofil</div>
    <div style="color:var(--sub);font-size:16px">Diese Vorgaben kannst du je Teil ändern.</div>
    <div style="margin:20px 0 13px;border-top:var(--line);padding-top:13px">
      <b style="font:700 22px var(--font-head)">Neue Teile</b>
    </div>
    <div style="background:var(--tint);padding:15px 15px 5px">
      <div style="font-weight:700;margin-bottom:6px">Börsen vorauswählen</div>
      <label style="display:flex;gap:13px;align-items:center;min-height:45px;border-bottom:var(--hair)">
        <input type="checkbox" checked style="width:23px;height:23px;margin:0;accent-color:var(--ac)">Kleinanzeigen
      </label>
      <label style="display:flex;gap:13px;align-items:center;min-height:45px;border-bottom:var(--hair)">
        <input type="checkbox" checked style="width:23px;height:23px;margin:0;accent-color:var(--ac)">eBay
      </label>
      <label style="display:flex;gap:13px;align-items:center;min-height:45px;border-bottom:var(--hair)">
        <input type="checkbox" style="width:23px;height:23px;margin:0;accent-color:var(--ac)">Vinted
      </label>
      <div style="color:var(--ac);font-weight:600;padding:12px 0">Alle Börsen auswählen …</div>
    </div>
    <div style="margin:18px 0;display:flex;gap:13px;flex-wrap:wrap">
      <div style="flex:1;min-width:140px;border-bottom:var(--hair);padding:4px 0 11px">
        <div style="font-size:16px;color:var(--sub)">Land</div>
        <b style="display:block;margin-top:5px;color:var(--ac)">Deutschland ›</b>
      </div>
      <div style="flex:1;min-width:140px;border-bottom:var(--hair);padding:4px 0 11px">
        <div style="font-size:16px;color:var(--sub)">Sprache</div>
        <b style="display:block;margin-top:5px;color:var(--ac)">Deutsch ›</b>
      </div>
    </div>
    <div style="border-top:var(--line);padding-top:13px">
      <div style="font:700 22px var(--font-head)">Verbindung zu eBay</div>
      <div style="margin:12px 0;display:flex;justify-content:space-between;align-items:baseline;gap:12px;flex-wrap:wrap">
        <b>meinrad27</b><b style="color:var(--ok)">Verbunden</b>
      </div>
      <div style="color:var(--sub);font-size:16px">Anmeldung ausschließlich bei der Börse. Andere Börsen öffnest du zur Übergabe selbst.</div>
      <div style="padding:13px 0;color:var(--ac);font-weight:600">Konto wechseln oder trennen →</div>
    </div>
    <div style="margin-top:11px;border-top:var(--line);padding-top:14px">
      <div style="display:flex;align-items:center;justify-content:space-between;gap:10px;flex-wrap:wrap">
        <b style="font:700 21px var(--font-head)">Mein Abo</b>
        <div style="color:var(--ac);border:var(--rule) solid var(--ac);border-radius:var(--radius);padding:10px 16px;font-weight:700">Verwalten</div>
      </div>
      <div style="display:flex;gap:20px;flex-wrap:wrap;margin-top:17px;color:var(--ac);font-weight:600;font-size:16px">
        <span>Datenschutz</span><span>Impressum</span><span>Über Wiederwert</span>
      </div>
    </div>
  </div>
</div>
```

## 3. Empfehlung je Bildschirm

### Bewertungsverfahren

**Schätzung und fachliches Urteil, keine Testergebnisse.** Je Kriterium 1 bis 5 Punkte. 5 bedeutet sehr gute Erfüllung des konkreten Auftrags, nicht nachgewiesene Überlegenheit gegenüber existierenden Apps.

| Kürzel | Kriterium | Gewicht |
|---|---|---:|
| A | Hauptaufgabe schnell erledigen | 25 % |
| B | Lesbarkeit und Zugänglichkeit | 20 % |
| C | Ehrliche Darstellung von Preis, Zustand und Handlung | 15 % |
| D | Vertrauter Ablauf | 10 % |
| E | Eigenständigkeit, kein KI-Look | 20 % |
| F | Baubarkeit und Robustheit | 10 % |

Gewichtete Gesamtpunktzahl: `5A + 4B + 3C + 2D + 4E + 2F`, maximal 100.

### Gesamtwertung

| Bildschirm | Variante | A | B | C | D | E | F | Gesamt |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 1 Start | **a Arbeitszettel** | 5 | 5 | 5 | 4 | 5 | 4 | **96** |
| | b Verkaufsbuch | 4 | 4 | 5 | 5 | 5 | 5 | 91 |
| 2 Fotos | **a Fototisch** | 5 | 5 | 5 | 5 | 4 | 5 | **96** |
| | b Aufnahmeauftrag | 4 | 4 | 5 | 4 | 5 | 4 | 87 |
| 3 Inserate | a Teileverzeichnis | 4 | 5 | 5 | 5 | 4 | 5 | 91 |
| | **b Prüfliste** | 5 | 5 | 5 | 4 | 5 | 4 | **96** |
| 4 Einzelinserat | **a Korrekturbogen** | 5 | 5 | 5 | 5 | 4 | 4 | **94** |
| | b Anzeigenabzug | 4 | 4 | 5 | 4 | 5 | 4 | 87 |
| 5 Veröffentlichen | **a Übergabezettel** | 5 | 5 | 5 | 5 | 4 | 5 | **96** |
| | b Freigabeprotokoll | 4 | 4 | 5 | 4 | 5 | 4 | 87 |
| 6 Profil | **a Verbindungsregister** | 5 | 5 | 5 | 5 | 4 | 5 | **96** |
| | b Verkaufsprofil | 4 | 5 | 5 | 4 | 5 | 4 | 91 |

### 1. Start – Empfehlung a: Arbeitszettel

| Kriterium | Begründung |
|---|---|
| **A** | Ein Tipp führt direkt zum fehlenden Versand. Der Nutzer muss nicht erst einen Statusfilter öffnen und anschließend den richtigen Artikel finden. |
| **B** | Klare Reihenfolge: nächste Aufgabe, Teile, Einnahmen, Neuerfassung. Weniger konkurrierende Register als in b. |
| **C** | Preisvorschläge und tatsächlich erzielte Einnahmen sind getrennt. Keine Addition geschätzter Verkaufspreise zu vermeintlichem Guthaben. |
| **D** | Die Liste ist vertraut. Die vorangestellte Arbeitsaufforderung ist ungewöhnlicher als ein klassisches Verkaufsbuch. |
| **E** | Doppelsteg, Wertreiter und Arbeitskante bilden eine wiedererkennbare eigene Gestalt. |
| **F** | Die Auswahl der nächsten Aufgabe braucht eine nachvollziehbare Priorisierung; das ist zusätzlicher Produktaufwand gegenüber b. |

**Strenge Auflage:** Bei 40 Teilen darf der Start nicht alle 40 zeigen. Als Startwert würde ich höchstens drei bis fünf relevante Teile und anschließend „Alle 40 Teile“ testen. Keine endlose Übersicht, die die Einnahmen und das Aufnehmen eines neuen Teils verdrängt.

Die nächste Aufgabe sollte zunächst regelbasiert bestimmt werden:

1. Unterbrochene Veröffentlichung fortsetzen.
2. Bereits begonnene Prüfung fortsetzen.
3. Fehlende Pflichtangabe ergänzen.
4. Geprüfte Inserate freigeben.
5. Neues Teil aufnehmen.

Das ist eine vorgeschlagene Priorität, keine empirisch ermittelte optimale Reihenfolge.

### 2. Fotos und Börsen – Empfehlung a: Fototisch

| Kriterium | Begründung |
|---|---|
| **A** | Das Foto steht zuerst. Die nächste Aufnahme und die Übernahme vorhandener Fotos sind sofort erreichbar. |
| **B** | Große Bildkontrolle und ausgeschriebene Börsennamen. Keine kleinen Auswahlchips mit geringer Trefferfläche. |
| **C** | „Inserate vorbereiten“ beschreibt das Ergebnis. Es wird nicht suggeriert, dass bereits veröffentlicht wird. |
| **D** | Fotografieren, auswählen, weiter: vertrauter Ablauf. |
| **E** | Das breite Titelbild und die darunterliegende Auswahlliste unterscheiden sich deutlich von Fotoquadraten und Eingabeformular. |
| **F** | Eine vertikale Liste wächst zuverlässig mit Börsenzahl und Schriftgröße. Die zweispaltige Fotoanordnung in b ist anfälliger. |

**Widerspruch zum Marktführer:** Titel, Preis, Kategorie und Zustand gehören hier nicht als leere Pflichtfelder hinein. Genau diese Arbeit soll Wiederwert abnehmen.

**Vor dem Bau ergänzen:** Bei mehreren Bildern braucht a eine sichtbare Bildfolge mit eindeutiger Möglichkeit, das Titelbild zu wechseln, ein Foto zu entfernen und ein weiteres aufzunehmen. Kein unbeschriftetes Wischen als einzige Bedienmöglichkeit.

Die Vorauswahl aus b würde ich trotzdem übernehmen. Sie darf die Börsen nur vorselektieren, niemals die Prüfung oder Freigabe ersetzen.

### 3. Inserate – Empfehlung b: Prüfliste

| Kriterium | Begründung |
|---|---|
| **A** | Offene Angaben stehen unabhängig von der Größe des Stapels zuerst. Das vermeidet die Suche zwischen bereits erledigten Inseraten. |
| **B** | Konkrete Fehlertexte schlagen abstrakte Statussymbole. Die fertigen Inserate sind optisch nachgeordnet. |
| **C** | „Geprüft“, „bereit“ und „veröffentlicht“ bleiben getrennt. Die Freigabehandlung ist eindeutig als nächster Schritt formuliert. |
| **D** | Das Teileverzeichnis a ist vertrauter. Deshalb bleibt es als alternative Sortierung erreichbar. |
| **E** | Die Verbindung aus Aufgabenliste und Freigabeverzeichnis ist für diesen konkreten Mehrbörsenfall charakteristisch. |
| **F** | Erfordert eine zuverlässige Zuordnung fehlender Angaben zu Teil, Börse und Feld. Dafür ist die gleiche Datenstruktur ohnehin Voraussetzung. |

**Das ist der wichtigste Bildschirm des Produkts.** Hier entscheidet sich, ob Wiederwert bei einem größeren Stapel tatsächlich Arbeit spart oder lediglich sechs einzelne Formulare schöner darstellt.

Bei 40 Teilen mit vier Börsen entstehen rechnerisch bis zu **160 Inserate**. Eine Kartenliste mit 160 Einträgen halte ich für das falsche Grundmodell.

Die tatsächliche Umsetzung sollte zusätzlich folgende Fälle behandeln:

| Fall | Richtige Darstellung |
|---|---|
| Dasselbe Material fehlt bei drei Börsen | Eine gemeinsame Aufgabe anbieten, sofern Bedeutung und zulässige Werte tatsächlich übereinstimmen. |
| Eine Börse verlangt einen abweichenden Zustand | Eigene Aufgabe für diese Börse. |
| Drei Pflichtfelder fehlen bei einem Inserat | „3 Angaben fehlen“, darunter die konkreten Felder. |
| Ein Teil ist bereits auf einer Börse veröffentlicht | Veröffentlichten Zustand erhalten; nicht wieder pauschal als Entwurf behandeln. |
| Teil wurde verkauft | Offene Inserate auf anderen Börsen zur Beendigung vorlegen. Nicht behaupten, sie seien bereits beendet. |

**Ein entscheidender Unterschied:** Eine Menge von 160 Inseraten bedeutet nicht automatisch 160 getrennte Bearbeitungsaufgaben. Zulässige gemeinsame Änderungen sind ein wesentliches Produktmerkmal.

### 4. Einzelinserat – Empfehlung a: Korrekturbogen

| Kriterium | Begründung |
|---|---|
| **A** | Das tatsächlich fehlende Feld kommt zuerst. Der Nutzer muss es nicht zwischen vorhandenen Angaben suchen. |
| **B** | Klar getrennte Abschnitte und eine große Preisangabe. Lange beschreibende Texte können normal umbrechen. |
| **C** | Angebotspreis, Schätzung, Spanne und Begründung sind unterscheidbar. |
| **D** | Beschriftete Formularzeilen sind vertrauter als die Bearbeitung eines Anzeigenabzugs. |
| **E** | Die Gewichtung von Korrektur und Preis statt der Fotofläche schafft Eigenständigkeit. |
| **F** | Dynamische Felder und wechselnde Börsenanforderungen machen einen flexiblen Aufbau nötig. Der Anzeigenabzug b löst das nicht besser. |

**Nicht verhandelbar:** Die Beispielbegründung zum Fahrrad darf nur erscheinen, wenn die genannten Produktmerkmale tatsächlich festgestellt oder vom Nutzer bestätigt wurden.

Eine optisch überzeugende, aber erfundene Preisbegründung wäre schlimmer als gar keine.

| Datengrundlage | Zulässige Darstellung |
|---|---|
| Nur allgemeine Schätzung anhand von Foto und Angaben | „Grobe Schätzung anhand deiner Angaben“ |
| Tatsächlich ausgewertete aktive Vergleichsangebote | „Vergleich mit angebotenen Artikeln“ |
| Tatsächlich verfügbare abgeschlossene Verkäufe | „Vergleich mit erzielten Verkaufspreisen“ |
| Zu wenig belastbare Informationen | „Für eine verlässliche Schätzung fehlen Angaben.“ |
| Nutzer verändert den vorgeschlagenen Preis | „Dein Angebotspreis“ getrennt von der unveränderten ursprünglichen Schätzung |

Eine Angebotsspanne ist kein statistisches Konfidenzintervall. Ich würde deshalb weder eine scheinpräzise Trefferwahrscheinlichkeit noch eine erfundene Genauigkeitsanzeige ergänzen.

Die in 4-a dargestellte Feldliste ist außerdem **kein verbindliches eBay-Feldschema**. Dieses muss für Kategorie, Angebotsformat, Land und tatsächliche Schnittstelle bestimmt werden. Pflichtfelder dürfen nicht hinter „Weitere Angaben“ versteckt sein.

### 5. Veröffentlichen – Empfehlung a: Übergabezettel

| Kriterium | Begründung |
|---|---|
| **A** | Genau eine Börse und eine unmittelbar ausführbare Hauptaktion. |
| **B** | Der nächste Schritt ist ausgeschrieben. Es gibt keine unklare Kreisgrafik oder mehrere gleich gewichtete Schalter. |
| **C** | Die fremde Börse bestätigt den Versand des Inserats. Wiederwert verwechselt das Öffnen der Börse nicht mit erfolgreicher Veröffentlichung. |
| **D** | Die schrittweise Übergabe entspricht dem vertrauten Wechsel zwischen Apps. |
| **E** | Der Übergabezettel ist eine eigene, sachbezogene Darstellungsform. |
| **F** | Funktioniert auch mit eingeschränkten Übergabemöglichkeiten und ohne sichere Rückmeldung der Fremd-App. |

**Aber:** Die direkte eBay-Freigabe aus b muss als eigener Zustand in den Ablauf von a übernommen werden. Die beiden Varianten zeigen bewusst unterschiedliche Phasen. Es wäre falsch, für alle Börsen denselben Veröffentlichungsknopf zu verwenden.

| Tatsächliche Funktion | Passender Hauptknopf | Danach zulässiger Status |
|---|---|---|
| Fremde Börse öffnen | „Kleinanzeigen öffnen“ | Geöffnet bzw. Übergabe begonnen |
| Text in Zwischenablage übertragen | „Beschreibung kopieren“ | Kopiert |
| Nutzer bestätigt Veröffentlichung selbst | „Als veröffentlicht markieren“ | Vom Nutzer bestätigt |
| Direkte eBay-Freigabe vorbereiten | „Zur eBay-Freigabe“ | Freigabe ausstehend |
| Technisch wirksame direkte Veröffentlichung nach Prüfung | „Jetzt auf eBay veröffentlichen“ | Wird übermittelt |
| Erfolgreiche Rückmeldung der Börse | Keine weitere Freigabe | Von eBay bestätigt |
| Rückmeldung bleibt aus | „Status prüfen“ | Status unbekannt |

Der letzte Fall ist besonders wichtig. Bei einem Zeitüberschreitungsfehler darf Wiederwert nicht blind ein zweites Inserat erzeugen.

**Ich würde „Alle veröffentlichen“ aus dem vorgeschlagenen Produktvokabular streichen.** Es klingt schnell, verschleiert aber die Unterschiede zwischen den Börsen. „4 Inserate zur Freigabe“ ist ehrlicher und lässt trotzdem Stapelverarbeitung zu.

### 6. Profil – Empfehlung a: Verbindungsregister

| Kriterium | Begründung |
|---|---|
| **A** | Der Nutzer erkennt sofort, welches Konto verbunden ist und welche Börsen nur übergeben werden. |
| **B** | Einspaltige Abschnitte mit klaren Überschriften funktionieren auch bei langen Übersetzungen. |
| **C** | Verbindung, externe Anmeldung und einfache Übergabe werden nicht gleichgesetzt. |
| **D** | Kontoverwaltung und Voreinstellungen bleiben an vertrauten Stellen. |
| **E** | Keine austauschbare Avatarseite, sondern ein Funktionsverzeichnis der tatsächlich nutzbaren Börsen. |
| **F** | Zusätzliche Börsen und Verbindungszustände lassen sich als Zeilen und Abschnitte ergänzen. |

**Nicht übernehmen:** Ein ausgegrautes „Nicht verbunden“ hinter jeder Börse, für die es grundsätzlich keine direkte Verbindung gibt. Das wirkt wie ein Defekt, obwohl die App bestimmungsgemäß funktioniert.

Die direkte Bearbeitung der Börsenvorauswahl aus 6-b würde ich als Unterseite von 6-a verwenden.

Für das Abo gilt als Produktentscheidung: **„Abo verwalten“ muss zuverlässig auffindbar bleiben.** Die Profilseite darf nicht zur permanenten Verkaufsfläche werden. Der Auftrag enthält keine Tarif- oder Kaufstruktur; deshalb ist hier bewusst weder ein fiktiver Abopreis noch eine erfundene Restlaufzeit eingesetzt.

### Kontrolle der verbindlichen Gestaltungsabstände

Die folgende Prüfung ist mein Entwurfsurteil anhand der gelieferten Vergleichsbilder, keine gemessene visuelle Ähnlichkeitsanalyse.

**Aufbau:** H = Hauptelement, A = Anordnung, D = Diagrammart, K = Hauptknöpfe, G = Gruppierung, T = Bildschirmaufteilung.

| Entwurf | Geänderte Aufbaupunkte | Anzahl | Besonders sichtbarer Unterschied |
|---|---|---:|---|
| 1-a | H, A, K, G, T | 5/6 | Arbeitsauftrag statt Statuskacheln |
| 1-b | H, A, K, G, T | 5/6 | Verkaufsbuch mit Einnahmenkopf und Registern |
| 2-a | H, A, K, G, T | 5/6 | Großes Titelbild und vertikale Börsenwahl |
| 2-b | H, A, K, G, T | 5/6 | Nummerierte Aufträge und seitliche Fotoaktionen |
| 3-a | H, A, K, G, T | 5/6 | Teil als Überschrift, Börsen als Unterzeilen |
| 3-b | H, A, D, K, G, T | 6/6 | Aufgabenliste mit linearem Bearbeitungsstand |
| 4-a | H, A, K, G, T | 5/6 | Fehlendes Feld vor Preis und Feldverzeichnis |
| 4-b | H, A, K, G, T | 5/6 | Anzeigenabzug statt Eingabestapel |
| 5-a | H, A, D, K, G, T | 6/6 | Einzelschritt statt Fortschrittsring |
| 5-b | H, A, D, K, G, T | 6/6 | Chronologisches Freigabeprotokoll |
| 6-a | H, A, K, G, T | 5/6 | Verbindungsregister statt Avatar und Menü |
| 6-b | H, A, K, G, T | 5/6 | Direkt bearbeitbare Verkaufsvorgaben |

Bei allen zwölf Varianten sind mindestens diese fünf sichtbaren Merkmale absichtlich geändert:

1. **Farbwelt:** Druckviolett und Gelb statt der Akzentwelt der Vorlagen.
2. **Schrift:** Kombination aus betonter Serifenschrift und humanistischer Bedienungsschrift.
3. **Formen:** Linien, Druckflächen und kleine Ecken statt gleichmäßig gerundeter Karten und Pillen.
4. **Startanordnung:** Jeweils anderer Einstieg in die eigentliche Aufgabe.
5. **Wortwahl:** Konkrete Handlungen und Bearbeitungszustände statt allgemeiner Sammelbegriffe.

Die Symbole werte ich vorsichtshalber nicht pauschal als sechsten Unterschied, weil auch die Vergleichsbilder teilweise kaum Symbole enthalten.

**Noch nicht nachgewiesen** sind die tatsächliche Darstellung mit geladenen Schriften, der Umbruch in allen acht Sprachen, die Bedienbarkeit bei maximaler Schriftvergrößerung und die Lesbarkeit unter direkter Sonne. Die statischen Entwürfe sind dafür eine Grundlage, aber kein Ersatz für gerenderte Ansichten und Gerätetests.

### Endauswahl

| Bildschirm | Bauen | Aus der anderen Variante übernehmen |
|---|---|---|
| 1 Start | **1-a Arbeitszettel** | Arbeitsregister aus b für den vollständigen Stapel |
| 2 Fotos | **2-a Fototisch** | Gespeicherte Börsenvorauswahl aus b |
| 3 Inserate | **3-b Prüfliste** | Teileverzeichnis aus a als alternative Ansicht |
| 4 Einzelinserat | **4-a Korrekturbogen** | Direkt auswählbare Versandoptionen aus b |
| 5 Veröffentlichen | **5-a Übergabezettel** | Protokoll und direkte eBay-Freigabe aus b |
| 6 Profil | **6-a Verbindungsregister** | Bearbeitbare Voreinstellungen aus b als Unterseite |

**Mein Gesamturteil:** Die stärkste Eigenständigkeit von Wiederwert entsteht nicht durch die violette Farbe oder die Serifenschrift. Sie entsteht dadurch, dass die App viele Teile und viele Börsen als zusammenhängende Verkaufsarbeit organisiert. Der Nutzer soll nicht 40 Anzeigen verwalten müssen, sondern beispielsweise drei fehlende Angaben ergänzen, sieben Inserate freigeben und zwei Verkäufe abschließen. Genau diesen Unterschied muss die Oberfläche auf den ersten Blick sichtbar machen.
