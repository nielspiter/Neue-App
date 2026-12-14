# Gegenlesen: frage-design-wiederwert-entwurf-1

Stand: 2026-12-14 19:23 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-wiederwert-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/wiederwert-design/start-0-marktfuehrer.jpg docs/qualitaet/gegenlesen/eingabe/wiederwert-design/fotos-0-marktfuehrer.jpg docs/qualitaet/gegenlesen/eingabe/wiederwert-design/inserate-0-marktfuehrer.jpg docs/qualitaet/gegenlesen/eingabe/wiederwert-design/inserat-0-marktfuehrer.jpg docs/qualitaet/gegenlesen/eingabe/wiederwert-design/veroeffentlichen-0-marktfuehrer.jpg docs/qualitaet/gegenlesen/eingabe/wiederwert-design/profil-0-marktfuehrer.jpg · geschätzte Kosten: 0.88 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil: „Losbuch“

**Inspiration:** Ein sorgfältig gesetzter Auktionskatalog trifft auf ein handliches Verkaufsbuch mit nummerierten Registerzungen, Preisnotizen und deutlich markierten offenen Arbeiten.

**Schriftpaar:** [Source Sans 3](https://fonts.google.com/specimen/Source+Sans+3) für Bedienung, Fließtext und Zahlen; [Bitter](https://fonts.google.com/specimen/Bitter) für Überschriften und die Namen der Teile. Beide sind Google Fonts.

```css
--bg: #F5F5FA;
--card: #FFFFFF;
--ink: #201D2B;
--sub: #565268;
--line: #898497;
--hair: 1px;
--ac: #55288B;
--onac: #FFFFFF;
--ac2: #F5DD58;
--warn: #983315;
--ok: #245740;
--tint: #ECE6F6;
--radius: 5px;
--rule: 3px;
--font: 'Source Sans 3', Arial, sans-serif;
--font-head: 'Bitter', Georgia, serif;
--font-num: 'Source Sans 3', Arial, sans-serif;
```

**Die zwei Markenzeichen auf dem Start:**

| Markenzeichen | Gestaltung | Funktion |
|---|---|---|
| **Loszunge** | Gelbes, links angesetztes Nummernschild mit dunkler Unterkante | Dasselbe Teil über verschiedene Börsen und Arbeitsschritte hinweg wiedererkennen. Die Nummer bleibt beim Teil. |
| **Doppelsteg** | Lange dunkle Satzlinie, darunter eine deutlich kürzere, versetzte violette Linie | Trennt den aktuellen Handgriff vom Bestand. Wiederkehrendes typografisches Erkennungszeichen statt dekorativer Illustration. |

**Gestaltungsentscheidungen:**

- Violett bedeutet Handlung, Gelb identifiziert ein Teil. Gelb ist ausdrücklich **keine** Warnfarbe.
- Große serifenbetonte Gegenstandsnamen, sachliche Bedienungsschrift, tabellarische Geldbeträge. Normaltext überwiegend 18 px, Nebeninformationen überwiegend 16 px, Überschriften 24–36 px.
- Flächen entstehen durch Satz, Einzüge, Linien und unterschiedliche Hintergrundfarben – nicht durch eine Sammlung identischer Karten.
- „Teil“, „Inserat“ und „Börse“ bleiben begrifflich getrennt. Drei Teile mit fünf Inseraten sind nicht fünf Teile.
- „Bereit“ bedeutet vollständig zur Prüfung beziehungsweise Veröffentlichung, nicht veröffentlicht. „Übergeben“ bedeutet nicht automatisch online.

**Einordnung der Sicherheit meiner Aussagen:**

| Kennzeichnung | Bedeutung |
|---|---|
| **Sicher** | Die sechs vorliegenden Vergleichsbilder, die Anforderungen des Auftrags und die im Code unmittelbar erkennbaren Gestaltungsunterschiede. |
| **Aus dem Gedächtnis** | Die allgemeine iOS-Empfehlung von mindestens 44 × 44 Punkten für Berührungsziele sowie die Orientierung an mindestens 4,5:1 Textkontrast für normalen Text. Keine aktuelle externe Richtlinienprüfung. |
| **Entwurf / Schätzung** | Alle Nutzerzahlen innerhalb der Bildschirme, Einnahmen, Preisbegründungen, Artikelzustände, Verbindungen und Bewertungen unter Punkt 3 sind illustrative Beispieldaten beziehungsweise fachliche Einschätzungen, keine Messwerte. |

**Technischer Rahmen für die zwölf Blöcke:** Die Variablen und das Schriftpaar werden im umgebenden Dokument bereitgestellt. Die äußere Fläche bleibt auftragsgemäß 390 × 844 px; innen wird bei größerer Schrift vertikal gescrollt. Die Fahrradzeichnungen sind eigens erstellte, eingebettete SVG-Platzhalter für Nutzerfotos. Keine externen Bilder. Die Bedienflächen sind statische Entwürfe, keine funktionsfähige Börsenintegration.

---

## 2. Die zwölf Bildschirmentwürfe

### 1-a Der nächste Handgriff: Statt vier gleichwertiger Zähler und einer Artikelliste steht die konkret nächste offene Arbeit über einem kompakten Verkaufsbuch.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:46px 20px 36px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere">
    <div style="display:flex;align-items:center;justify-content:space-between;gap:12px;flex-wrap:wrap">
      <strong style="font:800 1.75rem/1.2 var(--font-head)">Wiederwert</strong>
      <a style="color:var(--ac);font-weight:700;padding:11px 0">Profil</a>
    </div>
    <div style="border-top:var(--rule) solid var(--ink)"></div>
    <div style="width:32%;margin:4px 0 20px 17%;border-top:var(--rule) solid var(--ac)"></div>
    <div style="display:flex;align-items:center;gap:12px;flex-wrap:wrap">
      <b style="background:var(--ac2);margin-left:-20px;padding:6px 14px 6px 20px;border-bottom:var(--rule) solid var(--ink);font-family:var(--font-num)">Nr. 07</b>
      <b style="color:var(--warn)">Noch zu ergänzen</b>
    </div>
    <div style="font:750 1.8rem/1.18 var(--font-head);margin:13px 0 7px">Kinderfahrrad 16 Zoll</div>
    <div style="display:flex;justify-content:space-between;gap:12px;flex-wrap:wrap">
      <span>Kleinanzeigen</span><b style="font-family:var(--font-num)">60 €</b>
    </div>
    <div style="margin:10px 0 14px;color:var(--sub)">Abholung oder Versand? Diese Angabe fehlt noch.</div>
    <div style="display:inline-block;padding:14px 20px;background:var(--ac);color:var(--onac);font-weight:700;border-radius:var(--radius)">Versand ergänzen →</div>
    <div style="margin-top:25px;border-top:var(--rule) solid var(--ink);padding-top:12px;display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap">
      <strong style="font:750 1.4rem/1.2 var(--font-head)">Stapel · 12 Teile</strong>
      <a style="font-weight:700;color:var(--ac);padding:10px 0">Suchen</a>
    </div>
    <div style="display:flex;gap:10px;flex-wrap:wrap;margin:4px 0 10px">
      <div style="padding:11px 15px;border:var(--hair) solid var(--ac);color:var(--ac);border-radius:var(--radius);font-weight:700">+ Teil fotografieren</div>
      <a style="padding:11px 0;color:var(--ac);font-weight:700">Alle ansehen</a>
    </div>
    <div style="padding:13px 0;border-top:var(--hair) solid var(--line)">
      <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap">
        <b>Lego Feuerwehr</b><b style="font-family:var(--font-num)">25 €</b>
      </div>
      <div style="color:var(--sub);font-size:1rem">Nr. 08 · Auf eBay online</div>
      <a style="display:inline-block;padding:10px 0;color:var(--ac);font-weight:700">Als verkauft markieren</a>
    </div>
    <div style="padding:13px 0;border-top:var(--hair) solid var(--line)">
      <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap">
        <b>Winterjacke Gr. 40</b><b style="font-family:var(--font-num)">18 €</b>
      </div>
      <div style="color:var(--sub);font-size:1rem">Nr. 09 · Größe bei Vinted prüfen</div>
    </div>
    <div style="margin:8px -20px 0;padding:16px 20px;background:var(--tint);display:flex;align-items:baseline;justify-content:space-between;gap:12px;flex-wrap:wrap">
      <div><b>3 Teile verkauft</b><div style="font-size:1rem;color:var(--sub)">Einnahmen im Dezember</div></div>
      <strong style="font:800 1.8rem/1 var(--font-num)">94 €</strong>
    </div>
  </div>
</div>
```

### 1-b Das Verkaufsbuch: Statt eines Status-Dashboards eröffnet eine Einnahmenzeile ein nummeriertes, nach Arbeitsstand filterbares Bestandsregister.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:46px 20px 36px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;align-items:center;gap:12px;flex-wrap:wrap">
      <b style="font:750 1.6rem/1.2 var(--font-head)">Wiederwert</b>
      <a style="padding:12px 0;color:var(--ac);font-weight:700">Profil</a>
    </div>
    <div style="margin:12px -20px 0;padding:18px 20px;background:var(--ac);color:var(--onac)">
      <div style="font-size:1rem;font-weight:600">Einnahmen · Dezember</div>
      <div style="display:flex;align-items:baseline;justify-content:space-between;gap:12px;flex-wrap:wrap">
        <strong style="font:800 2.9rem/1.2 var(--font-num);font-variant-numeric:tabular-nums">94 €</strong>
        <span>3 Teile verkauft</span>
      </div>
      <div style="margin-top:8px;text-decoration:underline">Verkäufe ansehen →</div>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;gap:10px;flex-wrap:wrap;margin:22px 0 12px">
      <strong style="font:750 1.7rem/1.2 var(--font-head)">Mein Stapel</strong>
      <div style="background:var(--ac);color:var(--onac);font-weight:700;padding:12px 15px;border-radius:var(--radius)">+ Neues Teil</div>
    </div>
    <div style="border-top:var(--rule) solid var(--ink)"></div>
    <div style="width:34%;margin:4px 0 10px 16%;border-top:var(--rule) solid var(--ac)"></div>
    <div style="display:flex;gap:16px;flex-wrap:wrap;align-items:center">
      <b style="color:var(--ac);border-bottom:var(--rule) solid var(--ac);padding:10px 0">Alle 12</b>
      <span style="padding:10px 0">Offen 2</span>
      <span style="padding:10px 0">Online 6</span>
      <span style="color:var(--ac);padding:10px 0">Suchen</span>
    </div>
    <div style="padding:15px 0;border-top:var(--hair) solid var(--line)">
      <div style="display:flex;align-items:baseline;justify-content:space-between;gap:10px;flex-wrap:wrap">
        <b style="padding:4px 12px 4px 20px;background:var(--ac2);margin-left:-20px;border-bottom:var(--rule) solid var(--ink)">Nr. 07</b>
        <b style="font:750 1.4rem/1.2 var(--font-num)">60 €</b>
      </div>
      <div style="font:700 1.28rem/1.3 var(--font-head);margin:8px 0 4px">Kinderfahrrad 16 Zoll</div>
      <div style="color:var(--warn)">Kleinanzeigen: Versand fehlt</div>
      <div style="font-size:1rem;color:var(--sub)">eBay: bereit zur Prüfung</div>
    </div>
    <div style="padding:15px 0;border-top:var(--hair) solid var(--line)">
      <div style="display:flex;justify-content:space-between;align-items:baseline;gap:10px;flex-wrap:wrap">
        <b style="padding:4px 12px 4px 20px;background:var(--ac2);margin-left:-20px;border-bottom:var(--rule) solid var(--ink)">Nr. 08</b>
        <b style="font:750 1.4rem/1.2 var(--font-num)">25 €</b>
      </div>
      <div style="font:700 1.28rem/1.3 var(--font-head);margin:8px 0 4px">Lego Feuerwehr</div>
      <div style="display:flex;justify-content:space-between;align-items:center;gap:8px;flex-wrap:wrap">
        <span style="color:var(--ok)">eBay: online</span>
        <a style="color:var(--ac);font-weight:700;padding:9px 0">Verkauft melden</a>
      </div>
    </div>
    <div style="padding:15px 0;border-top:var(--hair) solid var(--line)">
      <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap">
        <b>Nr. 09 · Winterjacke Gr. 40</b><b>18 €</b>
      </div>
      <div style="color:var(--warn);margin-top:5px">Vinted: Größe prüfen</div>
    </div>
  </div>
</div>
```

### 2-a Das Titelbild: Statt einer kleinen Fotoreihe mit vorgezogenen Formularfeldern steht ein großes, überprüfbares Hauptfoto vor einer eindeutigen Börsenwahl.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:46px 20px 36px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;align-items:center;gap:12px;flex-wrap:wrap">
      <a style="color:var(--ac);font-weight:700;padding:11px 0">‹ Stapel</a>
      <b style="background:var(--ac2);padding:6px 12px;border-bottom:var(--rule) solid var(--ink)">Nr. 07</b>
    </div>
    <div style="font:750 1.8rem/1.2 var(--font-head);margin:8px 0 13px">Fotos aufnehmen</div>
    <div style="background:var(--tint);margin:0 -20px;position:relative">
      <svg viewBox="0 0 390 203" role="img" aria-label="Beispielaufnahme eines Kinderfahrrads" style="display:block;width:100%;height:auto">
        <path d="M0 152H390V203H0Z" style="fill:var(--card)"/>
        <g style="fill:none;stroke:var(--ink);stroke-width:var(--rule)">
          <circle cx="92" cy="130" r="50"/><circle cx="294" cy="130" r="50"/>
          <circle cx="92" cy="130" r="44"/><circle cx="294" cy="130" r="44"/>
          <path d="M92 86V174M48 130H136M61 99L123 161M61 161L123 99M294 86V174M250 130H338M263 99L325 161M263 161L325 99" style="stroke:var(--line);stroke-width:var(--hair)"/>
          <path d="M92 130L152 58L190 130H92L253 72L190 130L152 58L253 72" style="stroke:var(--ac);stroke-width:7"/>
          <path d="M294 130L246 45L263 32H286M151 59L144 40M125 39H162M190 130L206 144H219"/>
          <circle cx="190" cy="130" r="15" style="fill:var(--ac2)"/>
        </g>
      </svg>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap;padding:9px 0">
      <div><b>Hauptfoto</b><div style="font-size:1rem;color:var(--sub)">1 von 4 Fotos</div></div>
      <div style="padding:11px 15px;border:var(--hair) solid var(--ac);border-radius:var(--radius);font-weight:700;color:var(--ac)">+ Foto dazu</div>
    </div>
    <div style="border-top:var(--rule) solid var(--ink);margin-top:8px;padding-top:15px;font:750 1.45rem/1.2 var(--font-head)">Auf welchen Börsen?</div>
    <label style="display:flex;align-items:center;gap:13px;min-height:55px;border-bottom:var(--hair) solid var(--line)">
      <input type="checkbox" checked style="width:24px;height:24px;flex-shrink:0;accent-color:var(--ac)">
      <b style="flex:1">Kleinanzeigen</b><span style="font-size:1rem;color:var(--sub)">Übergabe</span>
    </label>
    <label style="display:flex;align-items:center;gap:13px;min-height:55px;border-bottom:var(--hair) solid var(--line)">
      <input type="checkbox" checked style="width:24px;height:24px;flex-shrink:0;accent-color:var(--ac)">
      <b style="flex:1">eBay</b><span style="font-size:1rem;color:var(--sub)">Verbunden</span>
    </label>
    <label style="display:flex;align-items:center;gap:13px;min-height:52px;border-bottom:var(--hair) solid var(--line)">
      <input type="checkbox" style="width:24px;height:24px;flex-shrink:0;accent-color:var(--ac)">
      <span>Vinted</span>
    </label>
    <a style="display:block;color:var(--ac);font-weight:700;padding:12px 0">Weitere Börsen anzeigen</a>
    <div style="background:var(--ac);color:var(--onac);padding:15px 18px;border-radius:var(--radius);font-weight:700;text-align:center;margin-top:5px">2 Inserate vorbereiten →</div>
    <div style="font-size:1rem;color:var(--sub);margin-top:9px">Erst Entwürfe. Du prüfst alles vor dem Abschicken.</div>
  </div>
</div>
```

### 2-b Der Aufnahmebogen: Statt leerer Artikel-Eingabefelder kombiniert eine schmale Bildstrecke mit zwei Aufnahmewegen die Fotos und eine ausführliche Börsen-Auswahlliste.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:46px 20px 36px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap">
      <a style="color:var(--ac);font-weight:700;padding:10px 0">‹ Zurück</a>
      <span style="color:var(--sub)">Teil Nr. 07</span>
    </div>
    <div style="font:750 1.8rem/1.2 var(--font-head);margin:9px 0 16px">Zwei Fotos vom Rad</div>
    <div style="display:grid;grid-template-columns:1.65fr 1fr;gap:8px">
      <div>
        <svg viewBox="0 0 210 131" role="img" aria-label="Hauptfoto des Fahrrads" style="display:block;width:100%;background:var(--tint)">
          <g style="fill:none;stroke:var(--ink);stroke-width:var(--rule)">
            <circle cx="48" cy="85" r="31"/><circle cx="161" cy="85" r="31"/>
            <path d="M48 85L84 39L103 85H48L139 45L103 85L84 39L139 45" style="stroke:var(--ac);stroke-width:5"/>
            <path d="M161 85L135 28H154M84 39L80 25H68M80 25H92"/>
            <circle cx="103" cy="85" r="8" style="fill:var(--ac2)"/>
          </g>
        </svg>
        <div style="font-size:1rem;font-weight:700;margin-top:5px">1 · Hauptfoto</div>
      </div>
      <div>
        <svg viewBox="0 0 127 131" role="img" aria-label="Detailaufnahme des Fahrradreifens" style="display:block;width:100%;background:var(--card)">
          <g style="fill:none;stroke:var(--ink);stroke-width:var(--rule)">
            <circle cx="63" cy="84" r="57"/><circle cx="63" cy="84" r="50"/>
            <path d="M63 34V131M13 84H113M28 49L98 119M28 119L98 49" style="stroke:var(--line)"/>
            <path d="M63 84L94 0" style="stroke:var(--ac);stroke-width:8"/>
          </g>
        </svg>
        <div style="font-size:1rem;margin-top:5px">2 · Detail</div>
      </div>
    </div>
    <div style="display:flex;gap:10px;flex-wrap:wrap;margin:13px 0 8px">
      <div style="padding:12px 15px;color:var(--ac);border:var(--hair) solid var(--ac);border-radius:var(--radius);font-weight:700">+ Aufnehmen</div>
      <div style="padding:12px 15px;color:var(--ac);font-weight:700">Mediathek</div>
    </div>
    <div style="font-size:1rem;color:var(--sub)">Noch 2 Fotos möglich · Reihenfolge ändern</div>
    <div style="background:var(--ink);color:var(--onac);padding:16px 20px;margin:22px -20px 0;display:flex;justify-content:space-between;align-items:baseline;gap:10px;flex-wrap:wrap">
      <b style="font:700 1.4rem/1.2 var(--font-head)">Börsen wählen</b>
      <span>2 gewählt</span>
    </div>
    <label style="display:flex;justify-content:space-between;align-items:center;gap:12px;padding:12px 0;border-bottom:var(--hair) solid var(--line)">
      <span><b>Kleinanzeigen</b><br><span style="font-size:1rem;color:var(--sub)">Später in der Börse abschicken</span></span>
      <input type="checkbox" checked style="width:26px;height:26px;flex-shrink:0;accent-color:var(--ac)">
    </label>
    <label style="display:flex;justify-content:space-between;align-items:center;gap:12px;padding:12px 0;border-bottom:var(--hair) solid var(--line)">
      <span><b>eBay</b><br><span style="font-size:1rem;color:var(--sub)">Direkt über dein verbundenes Konto</span></span>
      <input type="checkbox" checked style="width:26px;height:26px;flex-shrink:0;accent-color:var(--ac)">
    </label>
    <label style="display:flex;justify-content:space-between;align-items:center;gap:12px;padding:12px 0;border-bottom:var(--hair) solid var(--line)">
      <span>Vinted</span>
      <input type="checkbox" style="width:26px;height:26px;flex-shrink:0;accent-color:var(--ac)">
    </label>
    <div style="color:var(--ac);padding:12px 0;font-weight:700">willhaben, Ricardo und weitere</div>
    <div style="display:inline-block;background:var(--ac);padding:14px 19px;color:var(--onac);font-weight:700;border-radius:var(--radius)">Entwürfe erstellen →</div>
    <div style="font-size:1rem;color:var(--sub);margin-top:9px">Noch wird nichts veröffentlicht.</div>
  </div>
</div>
```

### 3-a Das Teilregister: Statt wiederholter Artikelkarten erhält jedes Teil genau eine Überschrift mit darunterliegenden, einzeln prüfbaren Börsenzeilen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:46px 20px 36px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;align-items:center;gap:12px;flex-wrap:wrap">
      <a style="color:var(--ac);font-weight:700;padding:11px 0">‹ Stapel</a>
      <a style="color:var(--ac);font-weight:700;padding:11px 0">Suchen</a>
    </div>
    <div style="font:750 1.85rem/1.2 var(--font-head)">3 Teile, 5 Inserate</div>
    <div style="display:flex;gap:18px;flex-wrap:wrap;padding:13px 0 15px">
      <b style="color:var(--warn)">2 unvollständig</b>
      <b style="color:var(--ok)">3 bereit</b>
    </div>
    <div style="border-top:var(--rule) solid var(--ink)"></div>
    <div style="width:35%;margin:4px 0 18px 15%;border-top:var(--rule) solid var(--ac)"></div>
    <div style="display:flex;align-items:baseline;gap:10px;flex-wrap:wrap">
      <b style="background:var(--ac2);padding:5px 11px 5px 20px;margin-left:-20px;border-bottom:var(--rule) solid var(--ink)">07</b>
      <strong style="font:700 1.27rem/1.3 var(--font-head)">Kinderfahrrad 16 Zoll</strong>
    </div>
    <div style="margin-left:24px;padding:12px 0;border-bottom:var(--hair) solid var(--line)">
      <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap"><b>Kleinanzeigen</b><b>60 €</b></div>
      <div style="color:var(--warn);font-weight:600;margin-top:3px">Versand ergänzen →</div>
    </div>
    <div style="margin-left:24px;padding:12px 0 18px">
      <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap"><b>eBay</b><b>60 €</b></div>
      <div style="color:var(--ok);margin-top:3px">Bereit · Ansehen →</div>
    </div>
    <div style="display:flex;align-items:baseline;gap:10px;flex-wrap:wrap;border-top:var(--hair) solid var(--line);padding-top:15px">
      <b style="background:var(--ac2);padding:5px 11px 5px 20px;margin-left:-20px;border-bottom:var(--rule) solid var(--ink)">08</b>
      <strong style="font:700 1.27rem/1.3 var(--font-head)">Lego Feuerwehr</strong>
    </div>
    <div style="margin-left:24px;padding:12px 0;border-bottom:var(--hair) solid var(--line)">
      <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap"><b>Kleinanzeigen</b><b>25 €</b></div>
      <div style="color:var(--ok)">Bereit · Ansehen →</div>
    </div>
    <div style="margin-left:24px;padding:12px 0 18px">
      <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap"><b>eBay</b><b>25 €</b></div>
      <div style="color:var(--ok)">Bereit · Ansehen →</div>
    </div>
    <div style="display:flex;align-items:baseline;gap:10px;flex-wrap:wrap;border-top:var(--hair) solid var(--line);padding-top:15px">
      <b style="background:var(--ac2);padding:5px 11px 5px 20px;margin-left:-20px;border-bottom:var(--rule) solid var(--ink)">09</b>
      <strong style="font:700 1.27rem/1.3 var(--font-head)">Winterjacke Gr. 40</strong>
    </div>
    <div style="margin-left:24px;padding:12px 0 18px">
      <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap"><b>Vinted</b><b>18 €</b></div>
      <div style="color:var(--warn);font-weight:600">Größe bestätigen →</div>
    </div>
    <div style="background:var(--tint);margin:0 -20px;padding:15px 20px">
      <div style="display:inline-block;background:var(--ac);color:var(--onac);padding:13px 17px;border-radius:var(--radius);font-weight:700">3 bereite Inserate prüfen →</div>
      <div style="color:var(--sub);font-size:1rem;margin-top:8px">Die anderen bleiben als Entwurf erhalten.</div>
    </div>
  </div>
</div>
```

### 3-b Die Korrekturliste: Statt fünf gleichrangiger Entwürfe erscheinen zuerst die zwei konkreten Fehler und erst danach die vollständigen Inserate als kompakte Kontrollliste.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:46px 20px 36px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere">
    <div style="display:flex;align-items:center;justify-content:space-between;gap:10px;flex-wrap:wrap">
      <a style="color:var(--ac);font-weight:700;padding:11px 0">‹ Stapel</a>
      <a style="color:var(--ac);font-weight:700;padding:11px 0">Nach Teil ordnen</a>
    </div>
    <div style="font:750 1.8rem/1.2 var(--font-head);margin:4px 0 7px">Das fehlt noch</div>
    <div style="color:var(--sub)">3 Teile · 5 Inserate insgesamt</div>
    <div style="margin:20px -20px 0;padding:16px 20px;background:var(--tint)">
      <div style="display:flex;align-items:baseline;gap:12px;flex-wrap:wrap">
        <strong style="font:800 2.5rem/1 var(--font-num);color:var(--warn)">2</strong>
        <b style="font:700 1.35rem/1.2 var(--font-head)">Angaben offen</b>
      </div>
      <div style="margin-top:17px;border-top:var(--hair) solid var(--line);padding-top:13px">
        <div style="font-weight:700">Kinderfahrrad 16 Zoll · 60 €</div>
        <div style="color:var(--sub);font-size:1rem;margin:4px 0 10px">Nr. 07 · Kleinanzeigen</div>
        <div style="display:inline-block;background:var(--ac);color:var(--onac);padding:12px 16px;border-radius:var(--radius);font-weight:700">Versand festlegen →</div>
      </div>
      <div style="margin-top:16px;border-top:var(--hair) solid var(--line);padding-top:13px">
        <div style="font-weight:700">Winterjacke Gr. 40 · 18 €</div>
        <div style="color:var(--sub);font-size:1rem;margin:4px 0 3px">Nr. 09 · Vinted</div>
        <a style="display:inline-block;color:var(--ac);font-weight:700;padding:11px 0">Größe bestätigen →</a>
      </div>
    </div>
    <div style="display:flex;align-items:baseline;justify-content:space-between;gap:10px;flex-wrap:wrap;margin:23px 0 12px">
      <strong style="font:750 1.45rem/1.2 var(--font-head)">Bereit zur Prüfung</strong>
      <b style="color:var(--ok)">3 Inserate</b>
    </div>
    <div style="border-top:var(--rule) solid var(--ink)"></div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;gap:12px;flex-wrap:wrap;padding:12px 0;border-bottom:var(--hair) solid var(--line)">
      <div><b>Kinderfahrrad 16 Zoll</b><div style="font-size:1rem;color:var(--sub)">eBay · Nr. 07</div></div>
      <b>60 €</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;gap:12px;flex-wrap:wrap;padding:12px 0;border-bottom:var(--hair) solid var(--line)">
      <div><b>Lego Feuerwehr</b><div style="font-size:1rem;color:var(--sub)">eBay · Nr. 08</div></div>
      <b>25 €</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;gap:12px;flex-wrap:wrap;padding:12px 0;border-bottom:var(--hair) solid var(--line)">
      <div><b>Lego Feuerwehr</b><div style="font-size:1rem;color:var(--sub)">Kleinanzeigen · Nr. 08</div></div>
      <b>25 €</b>
    </div>
    <div style="display:inline-block;margin-top:17px;padding:13px 16px;border:var(--hair) solid var(--ac);border-radius:var(--radius);color:var(--ac);font-weight:700">Nur die 3 bereiten ansehen →</div>
    <div style="font-size:1rem;color:var(--sub);margin-top:9px">Noch wurde nichts abgeschickt.</div>
  </div>
</div>
```

### 4-a Die Prüffahne: Statt eines großen Bildplatzhalters mit anschließendem Einheitsformular beginnt das Inserat mit dem offenen Pflichtfeld und zeigt danach den ausgefüllten Text wie einen Korrekturabzug.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:46px 20px 36px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap">
      <a style="color:var(--ac);font-weight:700;padding:11px 0">‹ Inserate</a>
      <a style="color:var(--ac);font-weight:700;padding:11px 0">2 Fotos ansehen</a>
    </div>
    <div style="display:flex;align-items:center;gap:12px;flex-wrap:wrap;margin:7px 0 13px">
      <b style="background:var(--ac2);margin-left:-20px;padding:5px 12px 5px 20px;border-bottom:var(--rule) solid var(--ink)">Nr. 07</b>
      <strong style="font:750 1.45rem/1.2 var(--font-head)">Kleinanzeigen</strong>
    </div>
    <div style="margin:0 -20px;padding:15px 20px;background:var(--tint)">
      <b style="color:var(--warn)">Noch offen: Versand</b>
      <div style="margin-top:6px;font-weight:600">Wie möchtest du das Rad übergeben?</div>
      <div style="display:flex;gap:18px;flex-wrap:wrap;margin-top:8px">
        <label style="display:flex;gap:7px;align-items:center;min-height:44px">
          <input type="radio" name="versand4a" style="width:23px;height:23px;accent-color:var(--ac)">Nur Abholung
        </label>
        <label style="display:flex;gap:7px;align-items:center;min-height:44px">
          <input type="radio" name="versand4a" style="width:23px;height:23px;accent-color:var(--ac)">Versand möglich
        </label>
      </div>
    </div>
    <div style="padding:15px 0;border-bottom:var(--hair) solid var(--line)">
      <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap;font-size:1rem">
        <span style="color:var(--sub)">Titel</span><b style="color:var(--ac)">Ändern</b>
      </div>
      <div style="font:700 1.45rem/1.25 var(--font-head);margin-top:5px">Kinderfahrrad 16 Zoll</div>
    </div>
    <div style="padding:12px 0;border-bottom:var(--hair) solid var(--line)">
      <div style="font-size:1rem;color:var(--sub)">Kategorie</div>
      <div style="margin-top:3px">Fahrräder › Kinderfahrräder <b style="color:var(--ac)">›</b></div>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;gap:10px;flex-wrap:wrap;padding:12px 0;border-bottom:var(--hair) solid var(--line)">
      <span style="color:var(--sub)">Zustand</span><b>Gut <span style="color:var(--ac)">›</span></b>
    </div>
    <div style="padding:12px 0;border-bottom:var(--hair) solid var(--line)">
      <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap;font-size:1rem">
        <span style="color:var(--sub)">Beschreibung</span><b style="color:var(--ac)">Ändern</b>
      </div>
      <div style="margin-top:5px">Gebrauchtes Kinderfahrrad mit 16-Zoll-Reifen. Kleine Kratzer am Rahmen.</div>
    </div>
    <div style="padding:14px 0">
      <div style="display:flex;justify-content:space-between;align-items:baseline;gap:12px;flex-wrap:wrap">
        <b>Dein Preis</b>
        <div style="font:800 1.65rem/1.2 var(--font-num);border-bottom:var(--rule) solid var(--ac);padding:0 6px 3px">60 €</div>
        <b style="color:var(--ac)">Ändern</b>
      </div>
      <div style="margin-top:9px;font-weight:700">Schätzung: 50–70 €</div>
      <div style="color:var(--sub);font-size:1rem;margin-top:4px">16 Zoll, gebraucht, sichtbare Kratzer. Marke und Alter sind nicht bestätigt.</div>
    </div>
    <div style="display:flex;align-items:center;gap:15px;flex-wrap:wrap;margin-top:7px">
      <div style="background:var(--ac);color:var(--onac);font-weight:700;padding:14px 17px;border-radius:var(--radius)">Entwurf speichern</div>
      <span style="font-size:1rem;color:var(--sub)">Nicht online</span>
    </div>
  </div>
</div>
```

### 4-b Der Preiszettel: Statt einer gleichförmigen Eingabemaske wird der änderbare Angebotspreis mit seiner Unsicherheit sichtbar vor einen gegliederten Inserattext gesetzt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:46px 20px 36px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap">
      <a style="color:var(--ac);font-weight:700;padding:11px 0">‹ Inserate</a>
      <b>Kleinanzeigen</b>
    </div>
    <div style="font:750 1.75rem/1.2 var(--font-head);margin:8px 0 5px">Kinderfahrrad 16 Zoll</div>
    <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap">
      <span style="color:var(--sub);font-size:1rem">Nr. 07 · Titel</span>
      <a style="font-weight:700;color:var(--ac)">Titel ändern</a>
    </div>
    <div style="margin:17px -20px 0;background:var(--card);padding:17px 20px;border-top:var(--rule) solid var(--ink);border-bottom:var(--hair) solid var(--line)">
      <div style="display:flex;align-items:center;justify-content:space-between;gap:12px;flex-wrap:wrap">
        <div>
          <div style="font-weight:600;color:var(--sub)">Angebotspreis</div>
          <div style="font:800 2.8rem/1.1 var(--font-num);font-variant-numeric:tabular-nums">60 €</div>
        </div>
        <div style="padding:12px 14px;color:var(--ac);font-weight:700;border:var(--hair) solid var(--ac);border-radius:var(--radius)">Preis ändern</div>
      </div>
      <div style="margin-top:14px;padding-top:11px;border-top:var(--hair) solid var(--line)">
        <b>Geschätzt: 50 bis 70 €</b>
        <div style="font-size:1rem;color:var(--sub);margin-top:5px">Für ein gebrauchtes 16-Zoll-Rad mit Kratzern. Ohne bestätigte Marke und Alter bleibt die Spanne unsicher.</div>
      </div>
    </div>
    <div style="display:flex;gap:12px;align-items:center;justify-content:space-between;flex-wrap:wrap;padding:15px 0 10px">
      <strong style="font:700 1.35rem/1.2 var(--font-head)">Dein Inserat</strong>
      <a style="color:var(--ac);font-weight:700">2 Fotos prüfen</a>
    </div>
    <div style="padding:12px 0;border-top:var(--hair) solid var(--line)">
      <div style="font-size:1rem;color:var(--sub)">Kategorie ändern</div>
      <b>Fahrräder › Kinderfahrräder</b>
    </div>
    <div style="padding:12px 0;border-top:var(--hair) solid var(--line);display:flex;justify-content:space-between;gap:12px;flex-wrap:wrap">
      <span>Zustand</span><b style="color:var(--ac)">Gut · Ändern</b>
    </div>
    <div style="padding:12px 0;border-top:var(--hair) solid var(--line)">
      <div style="color:var(--ac);font-weight:700;margin-bottom:5px">Beschreibung bearbeiten</div>
      <div>Gebrauchtes Kinderfahrrad mit 16-Zoll-Reifen. Kleine Kratzer am Rahmen.</div>
    </div>
    <div style="padding:13px 15px;background:var(--tint);border-left:var(--rule) solid var(--warn);margin-top:5px">
      <b style="color:var(--warn)">Versand noch nicht gewählt</b>
      <div style="display:flex;gap:15px;flex-wrap:wrap;margin-top:5px">
        <label style="display:flex;align-items:center;gap:7px;min-height:44px">
          <input type="radio" name="versand4b" style="width:23px;height:23px;accent-color:var(--ac)">Abholung
        </label>
        <label style="display:flex;align-items:center;gap:7px;min-height:44px">
          <input type="radio" name="versand4b" style="width:23px;height:23px;accent-color:var(--ac)">Versand
        </label>
      </div>
    </div>
    <div style="margin-top:15px;display:inline-block;background:var(--ac);color:var(--onac);padding:14px 19px;border-radius:var(--radius);font-weight:700">Entwurf speichern</div>
    <div style="color:var(--sub);font-size:1rem;margin-top:9px">Veröffentlichen ist ein eigener Schritt.</div>
  </div>
</div>
```

### 5-a Der Laufzettel: Statt Schaltern und eines großen Fortschrittsrings zeigt ein nummerierter Ablauf genau eine anstehende Veröffentlichung mit Preis, Konto und ausdrücklicher Freigabe.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:46px 20px 36px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;align-items:center;gap:12px;flex-wrap:wrap">
      <a style="color:var(--ac);font-weight:700;padding:11px 0">‹ Inserate</a>
      <span style="color:var(--sub)">1 von 2 Börsen</span>
    </div>
    <div style="font:750 1.85rem/1.2 var(--font-head);margin:8px 0 17px">Jetzt zu eBay</div>
    <div style="display:flex;gap:13px;align-items:stretch">
      <div style="width:39px;flex-shrink:0;font:800 2rem/1.1 var(--font-num);color:var(--ac);border-right:var(--rule) solid var(--ac)">1</div>
      <div style="flex:1;min-width:0">
        <div style="font-weight:700">Direkt veröffentlichen</div>
        <div style="color:var(--sub);font-size:1rem;margin-top:4px">Über dein verbundenes eBay-Konto</div>
      </div>
    </div>
    <div style="margin-top:18px;background:var(--card);border-top:var(--rule) solid var(--ink);padding:17px 16px">
      <b style="display:inline-block;background:var(--ac2);padding:5px 12px;border-bottom:var(--rule) solid var(--ink)">Nr. 07</b>
      <div style="font:750 1.45rem/1.25 var(--font-head);margin:13px 0 8px">Kinderfahrrad 16 Zoll</div>
      <div style="display:flex;align-items:baseline;justify-content:space-between;gap:12px;flex-wrap:wrap">
        <span>Dein Angebotspreis</span>
        <strong style="font:800 1.9rem/1.1 var(--font-num)">60 €</strong>
      </div>
      <div style="padding:12px 0;margin-top:12px;border-top:var(--hair) solid var(--line);border-bottom:var(--hair) solid var(--line)">
        <div>Zustand: Gut</div>
        <div style="margin-top:6px">Übergabe: Nur Abholung</div>
        <div style="margin-top:6px">2 Fotos</div>
      </div>
      <a style="display:inline-block;color:var(--ac);font-weight:700;padding:12px 0 2px">Ganzes Inserat prüfen →</a>
    </div>
    <div style="margin:17px 0 13px">
      <b>Mit dem nächsten Knopf stellst du dieses Inserat bei eBay ein.</b>
      <div style="font-size:1rem;color:var(--sub);margin-top:6px">Kleinanzeigen folgt erst danach. Dort schickst du selbst ab.</div>
    </div>
    <div style="padding:15px 17px;background:var(--ac);color:var(--onac);font-weight:700;border-radius:var(--radius);text-align:center">Bei eBay für 60 € einstellen</div>
    <div style="display:inline-block;color:var(--ac);font-weight:700;padding:13px 0">eBay vorerst überspringen</div>
    <div style="border-top:var(--hair) solid var(--line);padding-top:16px;display:flex;gap:13px;align-items:stretch;margin-top:5px">
      <div style="width:39px;flex-shrink:0;font:800 2rem/1.1 var(--font-num);color:var(--sub);border-right:var(--rule) solid var(--line)">2</div>
      <div style="flex:1;min-width:0">
        <b>Danach: Kleinanzeigen</b>
        <div style="color:var(--sub);font-size:1rem;margin-top:4px">Übergabe an die App oder Webseite. Noch nicht veröffentlicht.</div>
      </div>
    </div>
    <a style="display:inline-block;color:var(--ac);font-weight:700;padding:15px 0">Später weitermachen</a>
  </div>
</div>
```

### 5-b Der Übergabezettel: Statt eines vermeintlich gemeinsamen Veröffentlichungsknopfs stehen die zu übertragenden Inhalte und die manuelle Bestätigung des tatsächlichen Börsenstatus im Mittelpunkt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:46px 20px 36px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap">
      <a style="color:var(--ac);font-weight:700;padding:11px 0">‹ Übersicht</a>
      <span style="font-weight:700">Börse 2 von 2</span>
    </div>
    <div style="margin:7px -20px 0;padding:13px 20px;background:var(--tint);display:flex;justify-content:space-between;gap:12px;flex-wrap:wrap">
      <b>1 · eBay</b><b style="color:var(--ok)">Veröffentlichung bestätigt</b>
    </div>
    <div style="font:750 1.75rem/1.2 var(--font-head);margin:21px 0 8px">2 · Kleinanzeigen</div>
    <div style="font-weight:700;color:var(--warn)">Noch nicht abgeschickt</div>
    <div style="margin:10px 0 17px">Öffne die Börse und übernimm deine Angaben. Prüfe dort alles vor dem Abschicken.</div>
    <div style="border-top:var(--rule) solid var(--ink)"></div>
    <div style="width:35%;margin:4px 0 14px 15%;border-top:var(--rule) solid var(--ac)"></div>
    <div style="display:flex;align-items:baseline;justify-content:space-between;gap:10px;flex-wrap:wrap">
      <b style="background:var(--ac2);padding:5px 12px 5px 20px;margin-left:-20px;border-bottom:var(--rule) solid var(--ink)">Nr. 07</b>
      <span style="color:var(--sub);font-size:1rem">Deine Angaben</span>
    </div>
    <div style="padding:14px 0;border-bottom:var(--hair) solid var(--line)">
      <div style="display:flex;justify-content:space-between;gap:10px;align-items:baseline;flex-wrap:wrap">
        <strong style="font:700 1.22rem/1.3 var(--font-head)">Kinderfahrrad 16 Zoll</strong>
        <b style="color:var(--ac)">Kopieren</b>
      </div>
    </div>
    <div style="padding:13px 0;border-bottom:var(--hair) solid var(--line)">
      <div style="display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap">
        <b>Beschreibung</b><b style="color:var(--ac)">Kopieren</b>
      </div>
      <div style="font-size:1rem;margin-top:6px;color:var(--sub)">Gebrauchtes Kinderfahrrad mit 16-Zoll-Reifen. Kleine Kratzer am Rahmen.</div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;gap:12px;flex-wrap:wrap;padding:14px 0;border-bottom:var(--hair) solid var(--line)">
      <b>Nur Abholung</b>
      <strong style="font:800 1.5rem/1.1 var(--font-num)">60 €</strong>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;gap:12px;flex-wrap:wrap;padding:13px 0">
      <span>2 Fotos</span><a style="font-weight:700;color:var(--ac)">Fotos ansehen</a>
    </div>
    <div style="display:inline-block;background:var(--ac);color:var(--onac);padding:15px 18px;border-radius:var(--radius);font-weight:700;margin-top:5px">Kleinanzeigen öffnen →</div>
    <div style="font-size:1rem;color:var(--sub);margin-top:9px">Das Öffnen veröffentlicht noch nichts.</div>
    <div style="margin:18px -20px 0;background:var(--card);padding:15px 20px;border-top:var(--hair) solid var(--line)">
      <b>Nach deiner Rückkehr</b>
      <div style="margin-top:10px;padding:12px 14px;border:var(--hair) solid var(--ac);color:var(--ac);font-weight:700;border-radius:var(--radius)">Ich habe dort veröffentlicht</div>
      <div style="font-size:1rem;color:var(--sub);margin-top:9px">Nur bestätigen, wenn das Inserat wirklich online ist.</div>
    </div>
  </div>
</div>
```

### 6-a Das Verbindungsbuch: Statt eines Avatars und allgemeiner Menüpunkte zeigt das Profil den tatsächlichen Verbindungsweg jeder Börse und die wirksamen Voreinstellungen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:46px 20px 36px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere">
    <a style="display:inline-block;color:var(--ac);font-weight:700;padding:11px 0">‹ Zur Übersicht</a>
    <div style="font:750 1.9rem/1.2 var(--font-head);margin:8px 0 17px">Mein Profil</div>
    <div style="border-top:var(--rule) solid var(--ink)"></div>
    <div style="width:33%;margin:4px 0 17px 16%;border-top:var(--rule) solid var(--ac)"></div>
    <div style="font:700 1.4rem/1.2 var(--font-head)">Meine Börsen</div>
    <div style="margin:13px -20px 0;padding:15px 20px;background:var(--tint)">
      <div style="display:flex;justify-content:space-between;gap:12px;align-items:baseline;flex-wrap:wrap">
        <b style="font-size:1.25rem">eBay</b>
        <b style="color:var(--ok)">Verbunden</b>
      </div>
      <div style="margin-top:7px">Direkt einstellen, nachdem du das Inserat freigegeben hast.</div>
      <a style="display:inline-block;padding:12px 0 3px;color:var(--ac);font-weight:700">Verbindung verwalten →</a>
    </div>
    <div style="padding:14px 0;border-bottom:var(--hair) solid var(--line)">
      <b>Kleinanzeigen · Vinted</b>
      <div style="margin-top:5px;color:var(--sub);font-size:1rem">Übergabe an die jeweilige Börse. Keine Kontoverbindung in Wiederwert.</div>
    </div>
    <div style="padding:14px 0;border-bottom:var(--hair) solid var(--line)">
      <b>willhaben · Ricardo</b>
      <div style="margin-top:5px;color:var(--sub);font-size:1rem">Übergabe an die App oder Webseite.</div>
    </div>
    <div style="padding:13px 0;color:var(--sub);font-size:1rem">Dein Börsenpasswort gibst du nie in Wiederwert ein.</div>
    <div style="font:700 1.4rem/1.2 var(--font-head);margin:12px 0 10px">Für neue Teile</div>
    <div style="padding:13px 0;border-top:var(--hair) solid var(--line);display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap">
      <span>Land</span><b style="color:var(--ac)">Deutschland ›</b>
    </div>
    <div style="padding:13px 0;border-top:var(--hair) solid var(--line);display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap">
      <span>Versand</span><b style="color:var(--ac)">Jedes Mal fragen ›</b>
    </div>
    <div style="padding:13px 0;border-top:var(--hair) solid var(--line);display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap">
      <span>Börsen vorauswählen</span><b style="color:var(--ac)">2 Börsen ›</b>
    </div>
    <div style="padding:13px 0;border-top:var(--hair) solid var(--line);display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap">
      <span>App-Sprache</span><b style="color:var(--ac)">Deutsch ›</b>
    </div>
    <div style="display:flex;gap:16px;flex-wrap:wrap;padding:16px 0;border-top:var(--rule) solid var(--ink);font-weight:700;color:var(--ac)">
      <a>Abo verwalten</a><a>Datenschutz</a><a>Hilfe</a>
    </div>
  </div>
</div>
```

### 6-b Mein Verkaufsstandard: Statt einer Liste von Untermenüs lassen sich die wichtigsten Vorgaben direkt im Profil bearbeiten, während die Börsenverbindungen einen eigenen Abschnitt erhalten.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:100%;overflow:auto;box-sizing:border-box;padding:46px 20px 36px;font-size:1.125rem;line-height:1.3;overflow-wrap:anywhere">
    <div style="display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap">
      <a style="color:var(--ac);font-weight:700;padding:11px 0">‹ Stapel</a>
      <b>Profil</b>
    </div>
    <div style="font:750 1.8rem/1.2 var(--font-head);margin:8px 0 8px">So verkaufe ich</div>
    <div style="color:var(--sub)">Vorgaben für neue Teile. Du kannst sie bei jedem Inserat ändern.</div>
    <div style="margin:18px -20px 0;background:var(--card);padding:16px 20px;border-top:var(--rule) solid var(--ink)">
      <label style="display:block;font-weight:700">
        Verkaufsland
        <select style="display:block;width:100%;box-sizing:border-box;margin-top:6px;background:var(--bg);color:var(--ink);font:inherit;padding:11px;border:var(--hair) solid var(--line);border-radius:var(--radius)">
          <option>Deutschland</option><option>Österreich</option><option>Schweiz</option>
        </select>
      </label>
      <div style="font-weight:700;margin-top:16px">Börsen vorauswählen</div>
      <div style="display:flex;gap:16px;flex-wrap:wrap;margin:7px 0">
        <label style="display:flex;align-items:center;gap:7px;min-height:44px">
          <input type="checkbox" checked style="width:23px;height:23px;accent-color:var(--ac)">Kleinanzeigen
        </label>
        <label style="display:flex;align-items:center;gap:7px;min-height:44px">
          <input type="checkbox" checked style="width:23px;height:23px;accent-color:var(--ac)">eBay
        </label>
      </div>
      <a style="display:inline-block;color:var(--ac);font-weight:700;padding:7px 0 12px">Weitere Börsen auswählen</a>
      <label style="display:block;font-weight:700;margin-top:6px">
        Versand und Abholung
        <select style="display:block;width:100%;box-sizing:border-box;margin-top:6px;background:var(--bg);color:var(--ink);font:inherit;padding:11px;border:var(--hair) solid var(--line);border-radius:var(--radius)">
          <option>Jedes Mal fragen</option><option>Nur Abholung</option><option>Versand möglich</option>
        </select>
      </label>
      <div style="display:inline-block;margin-top:16px;padding:13px 17px;background:var(--ac);color:var(--onac);font-weight:700;border-radius:var(--radius)">Vorgaben speichern</div>
    </div>
    <div style="font:700 1.35rem/1.2 var(--font-head);margin:20px 0 12px">Konten und Übergabe</div>
    <div style="display:flex;justify-content:space-between;gap:10px;align-items:baseline;flex-wrap:wrap">
      <b>eBay</b><b style="color:var(--ok)">Verbunden</b>
      <a style="color:var(--ac);font-weight:700">Verwalten</a>
    </div>
    <div style="margin-top:9px;font-size:1rem;color:var(--sub)">Kleinanzeigen, Vinted, willhaben und Ricardo öffnest du bei der Übergabe. Dein Passwort bleibt bei der Börse.</div>
    <div style="display:flex;justify-content:space-between;gap:12px;flex-wrap:wrap;align-items:center;margin-top:15px;padding:13px 0;border-top:var(--hair) solid var(--line)">
      <b>App-Sprache</b><a style="font-weight:700;color:var(--ac)">Deutsch ändern ›</a>
    </div>
    <div style="display:flex;gap:16px;flex-wrap:wrap;padding:15px 0;border-top:var(--hair) solid var(--line);color:var(--ac);font-weight:700">
      <a>Abo verwalten</a><a>Hilfe</a><a>Datenschutz</a>
    </div>
  </div>
</div>
```

### Abgrenzung gegenüber den vorliegenden Vergleichsbildern

Die Mindestabstände würde ich nicht allein anhand der Farbe oder anderer leicht austauschbarer Eigenschaften beurteilen. Entscheidend ist, ob der Bildschirm auch in Graustufen noch einen eigenständigen Aufbau hätte.

**Kürzel Aufbau:** H = Hauptelement, A = Anordnung, D = Diagrammart, K = Lage/Form der Hauptknöpfe, G = Gruppierung, T = Bildschirm-Aufteilung.

**Kürzel sichtbar:** F = Farbwelt, S = Schrift, R = Formen, I = Symbole, A = Startanordnung, W = Wortwahl.

| Variante | Abweichender Aufbau | Anzahl | Sichtbare Unterschiede | Anzahl |
|---|---|---:|---|---:|
| 1-a | H, A, K, G, T | 5/6 | F, S, R, I, A, W | 6/6 |
| 1-b | H, A, K, G, T | 5/6 | F, S, R, I, A, W | 6/6 |
| 2-a | H, A, K, G, T | 5/6 | F, S, R, A, W | 5/6 |
| 2-b | H, A, K, G, T | 5/6 | F, S, R, I, A, W | 6/6 |
| 3-a | H, A, K, G, T | 5/6 | F, S, R, I, A, W | 6/6 |
| 3-b | H, A, K, G, T | 5/6 | F, S, R, I, A, W | 6/6 |
| 4-a | H, A, K, G, T | 5/6 | F, S, R, A, W | 5/6 |
| 4-b | H, A, K, G, T | 5/6 | F, S, R, A, W | 5/6 |
| 5-a | H, A, D, K, G, T | 6/6 | F, S, R, I, A, W | 6/6 |
| 5-b | H, A, D, K, G, T | 6/6 | F, S, R, I, A, W | 6/6 |
| 6-a | H, A, K, G, T | 5/6 | F, S, R, I, A, W | 6/6 |
| 6-b | H, A, K, G, T | 5/6 | F, S, R, I, A, W | 6/6 |

**Einordnung:** Das ist meine gestalterische Selbstprüfung gegen die gelieferten Nachzeichnungen, keine unabhängige Messung. Beim Diagrammkriterium vergebe ich beispielsweise keinen Unterschied, wenn weder Vorlage noch Entwurf ein Diagramm enthalten. Die tatsächlichen Markenfarben der Marktführer lassen sich aus den Graustufen-Nachzeichnungen allein nicht zuverlässig beurteilen; die eigene Farbwahl folgt daher zusätzlich den expliziten Ausschlüssen des Auftrags.

---

## 3. Empfehlung je Bildschirm

### Bewertungsmethode

Skala 1–5: **5 = sehr gut**, 4 = gut, 3 = brauchbar mit deutlichem Nachteil, 2 = schwach, 1 = ungeeignet.

| Kriterium | Gewicht |
|---|---:|
| A – Hauptaufgabe schnell | 25 % |
| B – Lesbar | 20 % |
| C – Ehrlich | 15 % |
| D – Vertrauter Ablauf | 10 % |
| E – Eigenständig, kein KI-Look | 20 % |
| F – Baubar und robust | 10 % |

Gesamtwert = gewichtete Einzelbewertungen, normiert auf 100. **Sämtliche Bewertungen sind fachliche Schätzungen vor Nutzertests.** Die Rechenwerte sollen die Entscheidung nachvollziehbar machen, nicht eine gemessene Überlegenheit vortäuschen.

### Gesamtwertung

| Bildschirm | Variante | A | B | C | D | E | F | Gesamt |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 1 Start | **a – Nächster Handgriff** | 5 | 5 | 5 | 4 | 5 | 4 | **96** |
| | b – Verkaufsbuch | 4 | 5 | 4 | 5 | 5 | 5 | 92 |
| 2 Fotos | **a – Titelbild** | 5 | 5 | 5 | 5 | 4 | 5 | **96** |
| | b – Aufnahmebogen | 4 | 4 | 5 | 5 | 5 | 4 | 89 |
| 3 Inserate | **a – Teilregister** | 5 | 5 | 5 | 5 | 5 | 4 | **98** |
| | b – Korrekturliste | 5 | 4 | 5 | 4 | 5 | 4 | 92 |
| 4 Ein Inserat | **a – Prüffahne** | 5 | 5 | 5 | 5 | 4 | 5 | **96** |
| | b – Preiszettel | 4 | 5 | 5 | 4 | 5 | 5 | 93 |
| 5 Veröffentlichen | **a – Laufzettel** | 5 | 5 | 5 | 5 | 5 | 4 | **98** |
| | b – Übergabezettel | 4 | 5 | 5 | 4 | 5 | 4 | 91 |
| 6 Profil | **a – Verbindungsbuch** | 5 | 5 | 5 | 5 | 4 | 5 | **96** |
| | b – Verkaufsstandard | 4 | 4 | 5 | 5 | 5 | 4 | 89 |

### 1. Start – Empfehlung: a

| Kriterium | Begründung |
|---|---|
| **A** | Ein laufender Verkaufsvorgang lässt sich direkt fortsetzen. Der Nutzer muss nicht erst die Bedeutung eines Zählers erschließen und anschließend den betreffenden Artikel suchen. |
| **B** | Gegenstandsname, fehlende Angabe und Handlung stehen unmittelbar beieinander. Das ist insbesondere für gelegentliche Nutzer wertvoll. |
| **C** | Die App benennt ein konkretes Hindernis. Einnahmen stehen getrennt von Angebotspreisen. |
| **D** | Der nächste Arbeitsschritt ist vertraut, das automatisch priorisierte Teil allerdings erklärungsbedürftiger als ein normales Bestandsregister. |
| **E** | Loszunge, Doppelsteg und die bewusst ungleich gewichteten Bereiche sind auch ohne Farbe erkennbar. |
| **F** | Die Priorisierung benötigt nachvollziehbare Regeln. Variante b wäre technisch etwas einfacher. |

**Strenger Einwand gegen b:** Einnahmen als Hauptelement sehen auf einem Produktbild gut aus. Bei einem Nutzer, der gerade mit 25 unverkauften Gegenständen beginnt, stehen dort jedoch möglicherweise wochenlang 0 €. Das ist keine hilfreiche Startseite.

Für a würde ich die Priorität nicht durch eine undurchsichtige Empfehlung bestimmen lassen: zuerst zuletzt bearbeitetes unvollständiges Teil, dann sonstige offene Angaben, dann bereite Inserate. Ist nichts offen, rückt „Teil fotografieren“ an die erste Stelle.

### 2. Fotos und Börsen – Empfehlung: a

| Kriterium | Begründung |
|---|---|
| **A** | Erst Bild prüfen, gegebenenfalls ergänzen, dann Börsen wählen. Keine vorgezogenen Felder, die Wiederwert eigentlich selbst ausfüllen soll. |
| **B** | Ein großes Bild ist zur Kontrolle von Schärfe, Ausschnitt und Hintergrund hilfreicher als zwei kleine Vorschaubilder. |
| **C** | „Inserate vorbereiten“ verspricht genau den nächsten Schritt. Das ist erheblich besser als ein mehrdeutiges „Weiter“. |
| **D** | Hauptfoto, weitere Aufnahme und Auswahlkästchen entsprechen vertrauten Bedienmustern. |
| **E** | Der bilddominierte Aufbau unterscheidet sich auch ohne Sonderformen deutlich von der Vorlage. |
| **F** | Eine Hauptbildfläche lässt sich einfacher an unterschiedliche Seitenverhältnisse und Schriftgrößen anpassen als die asymmetrische Mehrbildansicht von b. |

**Was ich aus b übernehmen würde:** Die explizite Wahl zwischen Kamera und Mediathek beim Hinzufügen eines Fotos. Diese Entscheidung darf nicht hinter einer ausschließlich als Kamera beschrifteten Funktion verschwinden.

Die erste Aufnahme sollte außerdem nicht voraussetzen, dass die App bereits weiß, was fotografiert wird. „Fotos aufnehmen“ ist als Standardüberschrift ehrlicher als ein automatisch erratener Gegenstandsname.

### 3. Inserate – Empfehlung: a

| Kriterium | Begründung |
|---|---|
| **A** | Nutzer erkennen das Teil einmal und sehen direkt, welche Börsen noch Arbeit verursachen. |
| **B** | Gegenstandsname auf erster Hierarchieebene, Börsen auf zweiter, fehlende Angaben auf dritter. Keine unnötige Wiederholung langer Namen. |
| **C** | Die Trennung von Teil und Inserat verhindert, dass mehrfach eingestellte Gegenstände mehrfach gezählt werden. |
| **D** | Aufklappbare beziehungsweise gruppierte Listen sind vertrauter als eine automatisch nach Fehlern sortierte Arbeitsansicht. |
| **E** | Die eingerückten Börsenzeilen mit stabiler Teilnummer sind eine eigenständige Darstellung des tatsächlichen Datenmodells. |
| **F** | Für große Stapel braucht die Ansicht einklappbare Gruppen, Suche und Filter. Die Grundstruktur bleibt trotzdem stabil. |

**Hier liegt die wichtigste Produktentscheidung aller sechs Bildschirme.**

Bei 40 Teilen und vier Börsen sind rechnerisch bis zu **160 Inserate** möglich. Eine flache Liste von 160 Karten ist keine ernsthafte Lösung. Sie ist schon bei deutlich kleineren Stapeln unnötig anstrengend.

Die Produktionsfassung von a benötigt deshalb:

- Filter „Alle“, „Angaben fehlen“, „Bereit“, „Online“.
- Eingeklappte Teilgruppen mit einer Zusammenfassung wie „3 von 4 bereit“.
- Automatisch ausgeklappte Gruppen mit offenen Angaben.
- Suche nach Gegenstandsname und Teilnummer.
- Erhalt der Scrollposition nach der Bearbeitung eines Inserats.

**Variante b würde ich nicht verwerfen.** Sie ist der ideale Inhalt des Filters „Angaben fehlen“, aber die schlechtere alleinige Gesamtübersicht.

### 4. Ein Inserat – Empfehlung: a

| Kriterium | Begründung |
|---|---|
| **A** | Das fehlende Feld wird zuerst bearbeitet. Der Nutzer muss nicht durch bereits ausgefüllte Angaben scrollen. |
| **B** | Titel, Kategorie, Zustand, Beschreibung und Preis sind lesbare Inhalte statt einer Fläche voller Eingaberahmen. |
| **C** | Angebotspreis und Schätzspanne bleiben getrennt. Die Begründung benennt ausdrücklich unbekannte Einflussgrößen. |
| **D** | Ein vorausgefülltes Formular mit abschnittsweiser Bearbeitung ist konventionell und leicht verständlich. |
| **E** | Das redaktionelle Korrekturlayout wirkt anders als ein generisches Verkaufsformular. Der Preiszettel b wäre gestalterisch noch eigenständiger. |
| **F** | Die Struktur lässt sich aus unterschiedlichen Felddefinitionen der Börsen erzeugen. Ein fest gestalteter Preis-Hauptbereich ist dafür nicht zwingend nötig. |

**Mein Widerspruch zum naheliegenden Preisfokus:** Der Preis ist wichtig, aber er ist nicht bei jedem Aufruf die Hauptaufgabe. Wer zum dritten Mal wegen eines fehlenden Versandfeldes zurückkommt, sollte nicht jedes Mal zuerst eine große Preisinszenierung sehen.

Die technische und inhaltliche Ehrlichkeit ist hier wichtiger als der Entwurf:

- Eine aus einem Foto vermutete Eigenschaft ist keine bestätigte Tatsache.
- „Funktionsfähig“, „vollständig“, „unfallfrei“ oder „Original“ dürfen nicht einfach aus der Bildanalyse als gesicherte Beschreibung entstehen.
- Eine Preisbegründung darf keine ausgewerteten Vergleichsverkäufe behaupten, wenn tatsächlich keine solchen Daten vorliegen.
- Der Nutzer muss den Preis unabhängig von der Schätzung ändern können.
- Die gezeigten Kategorien und Versandmöglichkeiten sind **Beispielfelder**, keine von mir verifizierten aktuellen Feldschemata von Kleinanzeigen oder eBay.

„Genau die Felder dieser Börse“ ist eine Anforderung an das gepflegte Datenmodell und die Integration. Kein HTML-Entwurf kann diese Anforderung für sich allein erfüllen.

### 5. Veröffentlichen – Empfehlung: a

| Kriterium | Begründung |
|---|---|
| **A** | Eine Börse, ein Inserat, eine eindeutig beschriftete Handlung. Keine Entscheidung über einen unklaren Sammelversand. |
| **B** | Nummerierter Ablauf statt abstraktem Ring. Gegenstand, Preis und Zielbörse sind gleichzeitig lesbar. |
| **C** | Der eBay-Knopf benennt die tatsächliche Veröffentlichung. Der andere Weg wird ausdrücklich als Übergabe beschrieben. |
| **D** | Eine schrittweise Freigabe ist für eine folgenreiche Aktion vertraut und nachvollziehbar. |
| **E** | Die nummerierte Ablaufspur ersetzt das übliche Dashboard- und Fortschrittsdesign. |
| **F** | Die Oberfläche ist einfach; die robuste Behandlung von Rückkehr, Fehlern und ungeklärtem Veröffentlichungsstatus ist anspruchsvoller. |

**Wichtige Einschränkung der Variantenwahl:** a und b zeigen bewusst unterschiedliche Zustände des Veröffentlichungsprozesses. Sie sind deshalb nicht vollständig austauschbar. Der Punktevergleich ist hier weniger aussagekräftig als bei den anderen Bildschirmen.

Ich würde **a als übergeordneten Ablauf bauen und b für den Übergabeschritt verwenden**. Eine einheitliche Oberfläche darf nicht vortäuschen, dass alle Börsen technisch gleich funktionieren.

| Tatsächlicher Zustand | Ehrliche Anzeige |
|---|---|
| Entwurf vollständig | Bereit zur Prüfung |
| Direkte Veröffentlichung ausdrücklich ausgelöst | Wird an eBay übermittelt |
| Erfolgreiche Veröffentlichung verlässlich bestätigt | Online |
| App oder Website einer anderen Börse geöffnet | An Börse übergeben |
| Nutzer kehrt ohne Bestätigung zurück | Veröffentlichung noch nicht bestätigt |
| Nutzer bestätigt den externen Erfolg | Als online markiert |
| Ausgang einer direkten Übermittlung unklar | Status unklar – vor erneutem Abschicken prüfen |

**Der Knopf „Alle veröffentlichen“ aus der Vergleichsdarstellung wäre für Wiederwert in dieser Form falsch.** Er suggeriert eine technische Fähigkeit und einen gemeinsamen Erfolg, die bei unterschiedlichen Übergabewegen nicht gewährleistet sind.

Auch das bloße Öffnen einer fremden App darf niemals ausreichen, um ein Inserat automatisch als online zu markieren.

### 6. Profil – Empfehlung: a

| Kriterium | Begründung |
|---|---|
| **A** | Die häufige Frage „Bin ich mit dieser Börse verbunden?“ ist unmittelbar beantwortet. |
| **B** | Verbindungsart und aktuelle Einstellung sind ausgeschrieben. Die Nutzer müssen keine Symbolbedeutungen erraten. |
| **C** | Eine bloße Übergabe wird nicht als verbundener Börsenaccount ausgegeben. Die Passwortgrenze wird sichtbar erklärt. |
| **D** | Einstellungen mit aktuellem Wert rechts sind ein vertrautes Muster. |
| **E** | Das Verbindungsbuch ist wesentlich eigenständiger als die übliche Avatar-und-Menü-Liste. |
| **F** | Die Übersicht bleibt auch bei weiteren Börsen, geänderten Verbindungsmöglichkeiten und zusätzlichen Sprachen ausbaufähig. |

**Gegen b spricht vor allem die Nutzungshäufigkeit.** Voreinstellungen werden vergleichsweise selten geändert – das ist meine Produktannahme, keine erhobene Nutzungsstatistik. Dafür sollte das Profil nicht dauerhaft wie ein umfangreicher Einrichtungsassistent aussehen.

Den Inhalt von b würde ich als Unterseite von „Für neue Teile“ verwenden. „Abo verwalten“ bleibt direkt auffindbar, nicht hinter Hilfe oder einer allgemeinen Kontoseite versteckt.

### Abschließende Entscheidung

| Bildschirm | Bauen | Aus der anderen Variante übernehmen |
|---|---|---|
| 1 Start | **1-a** | Bestandsfilter und Verkaufsbuch aus b |
| 2 Fotos | **2-a** | Offene Auswahl Kamera/Mediathek aus b |
| 3 Inserate | **3-a** | Korrekturliste aus b als Filteransicht |
| 4 Ein Inserat | **4-a** | Preisansicht aus b beim Bearbeiten des Preises |
| 5 Veröffentlichen | **5-a** | Übergabezettel aus b für nicht direkt verbundene Börsen |
| 6 Profil | **6-a** | Direkte Voreinstellungen aus b als Unterseite |

Dass sechsmal a gewinnt, liegt an der bewussten Variantenbildung: a ist jeweils auf die regelmäßig wiederkehrende Hauptaufgabe ausgelegt, b auf eine besondere alternative Perspektive. Ich würde nicht künstlich abwechseln, nur damit die Auswahl unabhängiger aussieht.

**Vor der Freigabe würde ich allerdings drei Dinge zwingend prüfen:**

1. **Große Schrift und acht Sprachen:** Die Entwürfe vermeiden weitgehend starre Höhen im Inhalt, sind aber nicht gerendert und nicht mit sämtlichen Übersetzungen getestet. Bei großer iOS-Schrift müssen insbesondere zweispaltige Zeilen in eine einspaltige Darstellung wechseln. Scrollbarkeit allein ist noch keine Barrierefreiheit.
2. **Der große Stapel:** Mit 40 Teilen und bis zu 160 Inseraten testen, nicht nur mit den drei hübschen Beispielen. Teil finden, eine Angabe ergänzen, zurückkehren und weiterarbeiten – ohne die Position zu verlieren.
3. **Verständnis der Veröffentlichung:** Nutzer müssen vor und nach jeder Aktion korrekt sagen können, ob ein Inserat bloß vorbereitet, an eine andere App übergeben oder tatsächlich veröffentlicht wurde.

**Mein Gesamturteil:** Wiederwert sollte nicht wie eine weitere Marktplatz-App aussehen. Die Börsen sind Schaufenster. Wiederwert ist der Arbeitsplatz davor. Der größte eigenständige Produktwert liegt deshalb nicht im Preisdiagramm, im Einnahmen-Dashboard oder in einer besonders auffälligen Kameraansicht, sondern in der zuverlässigen Organisation von vielen Teilen über mehrere Börsen hinweg. Genau das sollte der Aufbau sichtbar machen.
