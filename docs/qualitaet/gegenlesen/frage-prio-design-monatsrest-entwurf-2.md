# Gegenlesen: frage-prio-design-monatsrest-entwurf-2

Stand: 2026-12-14 22:10 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-monatsrest-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-monatsrest-soll.md · geschätzte Kosten: 1.16 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

# 1. Drei eigene Grundstile

**Mein Favorit ist „Tagspur“.** Er gibt Monatsrest eine eigene visuelle Identität, ohne die App wie ein Finanzinstitut, ein Tabellenprogramm oder eine verspielte Spar-App aussehen zu lassen. Die Gestaltung beruht auf Typografie, Platz und dem Verlauf des Monats – nicht auf dekorativen Karten.

**Kennzeichnung meiner Aussagen:**

- **[Sicher]** Vorgaben aus dem Auftrag, Eigenschaften der unten stehenden Entwürfe und rechnerisch überprüfbare Beträge.
- **[Gedächtnis]** Verfügbarkeit und Eigenschaften der genannten Google Fonts sowie allgemeine Kenntnisse zur iPhone-Gestaltung. Keine aktuelle externe Überprüfung.
- **[Einschätzung]** Gestalterische Wirkung, Bedienbarkeit, Wettbewerbsvorsprung und Bewertungen. Keine vorgetäuschten Nutzertests.

**Zwei wichtige Einschränkungen:** Mir liegt Finanzguru ausschließlich als Beschreibung vor. Aufbau-Unterschiede kann ich gegenüber dieser Beschreibung beurteilen, nicht gegenüber einer unbekannten aktuellen App-Version. Die HTML-Entwürfe sind statische, nicht im Browser vermessene Prototypen.

## 1.1 Tagspur – Favorit

**Inspiration:** Eine moderne Tagesplanung, bei der der noch verfügbare Betrag und die verbleibende Zeit unmittelbar zusammengehören.

| Eigenschaft | Ausprägung |
|---|---|
| Schriftpaar | DM Sans + Manrope |
| Grundwirkung | Weiß, offen, präzise, leicht |
| Akzent | Klares Irisviolett, sparsam eingesetzt |
| Zahlen | Große Manrope-Ziffern mit leichter Strichstärke |
| Flächen | Weitgehend ununterbrochenes Weiß |
| Eigenes Motiv | Die offene Tagesmarke aus zwei feinen Strichen und der 31-teilige Monatsverlauf |
| Risiko | Ohne die charakteristische Zeitdarstellung könnte es eine generische Produktivitäts-App werden |

```css
:root {
  --bg: #FFFFFF;
  --card: #F6F7FB;
  --ink: #20232E;
  --sub: #606678;
  --line: #DCE0E9;
  --hair: #EDF0F5;
  --ac: #6542CE;
  --onac: #FFFFFF;
  --ac2: #536C99;
  --warn: #AD3956;
  --ok: #24734E;
  --tint: #F2EFFF;
  --radius: 18px;
  --rule: 1px;
  --font: 'DM Sans', sans-serif;
  --font-head: 'Manrope', sans-serif;
  --font-num: 'Manrope', sans-serif;
}
```

**Gestaltungsprinzip:** Beträge sind keine Überschriften in Kästen. Sie stehen selbstständig auf der Fläche. Violett bedeutet Handlung, Auswahl oder Gegenwart – nicht automatisch Einnahme oder positiver Kontostand.

---

## 1.2 Höhenluft

**Inspiration:** Die ruhige, funktionale Gestaltung eines modernen Outdoor-Messinstruments, das Orientierung vermittelt, ohne seine Messwerte zu dramatisieren.

| Eigenschaft | Ausprägung |
|---|---|
| Schriftpaar | Plus Jakarta Sans + Outfit |
| Grundwirkung | Kühles Hellgrau mit bewusst gesetzten weißen Bereichen |
| Akzent | Blattgrün mit zurückhaltendem Schieferblau |
| Zahlen | Offene, geometrische Ziffern |
| Flächen | Größere zusammenhängende Funktionsbereiche statt Einzelkarten |
| Eigenes Motiv | Fein beschriftete Messskalen und bewegliche Monatsmarken |
| Risiko | Grün ist im Finanzbereich stark besetzt; die Eigenständigkeit muss über den Aufbau entstehen |

```css
:root {
  --bg: #F5F7FA;
  --card: #FFFFFF;
  --ink: #202924;
  --sub: #5B6962;
  --line: #D8E1DD;
  --hair: #E8EDEA;
  --ac: #287443;
  --onac: #FFFFFF;
  --ac2: #526D90;
  --warn: #B04455;
  --ok: #287443;
  --tint: #E7F3EB;
  --radius: 22px;
  --rule: 1px;
  --font: 'Plus Jakarta Sans', sans-serif;
  --font-head: 'Outfit', sans-serif;
  --font-num: 'Outfit', sans-serif;
}
```

**Gestaltungsprinzip:** Die App misst den finanziellen Spielraum. Eine Skala ersetzt die typische Budgetkarte. Das Grün bleibt ein Akzent auf einem eindeutig kühlen Untergrund.

---

## 1.3 Freizeile

**Inspiration:** Eine zeitgenössische digitale Kulturzeitschrift mit großzügiger Typografie, asymmetrischen Überschriften und präzisen, kurzen Informationen.

| Eigenschaft | Ausprägung |
|---|---|
| Schriftpaar | Figtree + Urbanist |
| Grundwirkung | Weiß, persönlich, selbstbewusst |
| Akzent | Kühles Himbeerpink mit gedämpftem Blauton |
| Zahlen | Besonders leichte, große Ziffern |
| Flächen | Offene Zeilen, versetzte Beschriftungen, wenige Trennlinien |
| Eigenes Motiv | Seitlich eingerückte Tageszahlen und vertikale Ausgabenfolgen |
| Risiko | Der Akzent kann als modischer und weniger neutral wahrgenommen werden |

```css
:root {
  --bg: #FFFFFF;
  --card: #F7F8FC;
  --ink: #25232D;
  --sub: #696575;
  --line: #E2E0E9;
  --hair: #F0EFF5;
  --ac: #BB2864;
  --onac: #FFFFFF;
  --ac2: #536A94;
  --warn: #AD3846;
  --ok: #307458;
  --tint: #FCEEF5;
  --radius: 14px;
  --rule: 1px;
  --font: 'Figtree', sans-serif;
  --font-head: 'Urbanist', sans-serif;
  --font-num: 'Urbanist', sans-serif;
}
```

**Gestaltungsprinzip:** Der Monatsrest ist eine persönliche Alltagsinformation und keine Bankkennzahl. Die Oberfläche darf deshalb typografischer und weniger technisch wirken.

### Vergleich der Grundstile

**[Einschätzung]** Auf den konkreten Anwendungsfall bezogen:

| Eigenschaft | Tagspur | Höhenluft | Freizeile |
|---|---|---|---|
| Leichtigkeit | Sehr hoch | Hoch | Sehr hoch |
| Eigenständigkeit | Sehr hoch | Mittel bis hoch | Sehr hoch |
| Vertrauen bei Geldbeträgen | Hoch | Sehr hoch | Hoch |
| Eignung für dichte Buchungslisten | Sehr hoch | Hoch | Hoch |
| Eignung für tägliche Verwendung | Sehr hoch | Hoch | Hoch |
| Gefahr einer austauschbaren Finanzoptik | Gering | Mittel | Gering |
| Rang | **1** | 3 | 2 |

**[Gedächtnis]** Die sechs genannten Schriftfamilien sind Google Fonts. Vor der Übernahme sind tatsächliche Sprachabdeckung, Ziffernbreiten, verfügbare Schriftschnitte und insbesondere die Darstellung von Währungszeichen mit den konkret gewählten acht Sprachen zu prüfen.

**Meine Entscheidung:** Tagspur, nicht weil Violett angeblich besser verkauft – dafür habe ich keinen Beleg –, sondern weil dieser Stil die beste Verbindung aus eigenständiger Marke, täglicher Lesbarkeit und nüchterner Vertrauenswirkung bietet.

# 2. Vierzehn statische HTML-Entwürfe

## Gemeinsame Entwurfsgrundlage

Alle folgenden Blöcke verwenden die Variablen von **Tagspur**. Die beiden Schriftfamilien müssen vom umgebenden Dokument bereitgestellt werden. Die Blöcke enthalten selbst keine externen Abhängigkeiten.

Die oberen Freiräume sind für die iPhone-Systemanzeige reserviert. Bei der manuellen Eingabe und der Bonprüfung handelt es sich um vorübergehende Vollbildansichten, ohne konkurrierende Menüleiste. Das Profil ist eine untergeordnete Ansicht mit Rückweg.

### Durchgängiger Beispieldatensatz

**[Sicher]** Die Beträge der Entwürfe sind untereinander rechnerisch abgestimmt.

| Größe | Beispiel |
|---|---:|
| Heute | Montag, 14. Dezember 2026 |
| Monatseinnahmen | 2.600,00 € |
| Fixkosten des gesamten Monats | 1.125,00 € |
| Bisherige variable Ausgaben | 628,10 € |
| **Monatsrest** | **846,90 €** |
| Verbleibende Tage einschließlich heute | 18 |
| **Pro Tag noch** | **47,05 €** |
| Davon noch bevorstehende, bereits abgezogene Fixkosten | 175,00 € |
| Fixkosten im Jahr | 13.500,00 € |

Wichtig: Der Monatsrest ist **kein Kontostand**. Bereits berücksichtigte Fixkosten dürfen bei ihrer späteren Fälligkeit nicht ein zweites Mal abgezogen werden.

---

### 1-a Tageslinie: Statt eines Kontodashboards mit Kacheln steht ein frei gesetztes Zahlenpaar über einem vollständigen Tagesstreifen und zwei offenen Listen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 24px 0">
    <div style="display:flex;align-items:center;justify-content:space-between;height:44px">
      <span style="font:600 19px var(--font-head)">Dezember 2026 ⌄</span>
      <span style="font-size:15px;color:var(--ac)">Profil</span>
    </div>
    <div style="margin-top:20px;font-size:16px;color:var(--sub)">Monatsrest</div>
    <div style="font:300 62px/1.18 var(--font-num);letter-spacing:-3px;font-variant-numeric:tabular-nums">846,90 <span style="font-size:40px">€</span></div>
    <div style="display:flex;align-items:center;gap:10px;margin-top:9px">
      <svg width="17" height="29" viewBox="0 0 17 29">
        <path d="M2 3V26 M9 3V18L15 24" style="fill:none;stroke:var(--ac);stroke-width:var(--rule)"/>
      </svg>
      <span style="font:600 25px var(--font-num);color:var(--ac)">47,05 €</span>
      <span style="font-size:16px">pro Tag noch</span>
    </div>
    <div style="font-size:13px;color:var(--sub);margin-top:10px">18 Tage ab heute · Fixkosten abgezogen</div>
    <div style="margin-top:31px;display:flex;justify-content:space-between;align-items:baseline">
      <span style="font:600 18px var(--font-head)">Ausgaben im Monat</span>
      <span style="font-size:13px;color:var(--sub)">628,10 €</span>
    </div>
    <svg width="342" height="103" viewBox="0 0 342 103" style="display:block;margin-top:8px">
      <path d="M0 76H342" style="stroke:var(--line);stroke-width:var(--rule)"/>
      <path d="M3 52h6v24H3z M14 28h6v48h-6z M25 61h6v15h-6z M36 13h6v63h-6z M47 68h6v8h-6z M58 45h6v31h-6z M69 40h6v36h-6z M91 20h6v56h-6z M102 49h6v27h-6z M113 34h6v42h-6z M124 33h6v43h-6z M135 54h6v22h-6z" style="fill:var(--ac2);opacity:.55"/>
      <path d="M146 50h6v26h-6z" style="fill:var(--ac)"/>
      <path d="M149 7V44 M155 7V18" style="stroke:var(--ac);stroke-width:var(--rule)"/>
      <path d="M160 69v7 M171 69v7 M182 69v7 M193 69v7 M204 69v7 M215 69v7 M226 69v7 M237 69v7 M248 69v7 M259 69v7 M270 69v7 M281 69v7 M292 69v7 M303 69v7 M314 69v7 M325 69v7 M336 69v7" style="stroke:var(--line);stroke-width:var(--rule)"/>
      <g style="font:12px var(--font);fill:var(--sub)">
        <text x="2" y="96">1.</text><text x="67" y="96">7.</text>
        <text x="128" y="96" style="fill:var(--ac)">Heute</text>
        <text x="215" y="96">21.</text><text x="320" y="96">31.</text>
      </g>
    </svg>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:22px">
      <span style="font:600 19px var(--font-head)">Als Nächstes fällig</span>
      <span style="color:var(--ac);font-size:14px">Alle</span>
    </div>
    <div style="font-size:13px;color:var(--sub);margin:5px 0 9px">Schon im Monatsrest berücksichtigt</div>
    <div style="display:grid;grid-template-columns:60px 1fr auto;row-gap:15px;align-items:center;font-size:15px">
      <span style="color:var(--sub)">16.12.</span><span>Strom</span><span style="font-family:var(--font-num)">80,00 €</span>
      <span style="color:var(--sub)">20.12.</span><span>Mobilfunk</span><span style="font-family:var(--font-num)">25,00 €</span>
      <span style="color:var(--sub)">28.12.</span><span>Nahverkehr</span><span style="font-family:var(--font-num)">70,00 €</span>
    </div>
    <div style="margin-top:26px;padding-top:18px;border-top:var(--rule) solid var(--line);display:flex;justify-content:space-between;align-items:baseline">
      <span style="font:600 19px var(--font-head)">Zuletzt gebucht</span>
      <span style="font-size:14px;color:var(--ac)">Alle</span>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:15px;font-size:16px"><span>Markt am Eck</span><span style="font-family:var(--font-num)">−32,40 €</span></div>
    <div style="display:flex;justify-content:space-between;margin-top:14px;font-size:16px"><span>Bäckerei Kranz</span><span style="font-family:var(--font-num)">−4,80 €</span></div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:64px;padding:0 10px 22px;border-top:var(--rule) solid var(--hair);display:grid;grid-template-columns:1fr 1.2fr 54px 1.2fr 1fr;align-items:center;text-align:center;color:var(--sub);font-size:14px">
    <b style="color:var(--ac)">Monat</b><span>Buchungen</span><span style="margin:auto;width:46px;line-height:46px;border-radius:var(--radius);background:var(--tint);color:var(--ac);font-size:29px">＋</span><span>Töpfe</span><span>Fix</span>
  </div>
</div>
```

### 1-b Restrechnung: Statt eines Kontostands mit Prognosekacheln zeigt die Seite eine nachvollziehbare Monatsrechnung und einen zeitlichen Verbrauchspfad.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:49px 24px 0">
    <div style="height:42px;display:flex;align-items:center;justify-content:space-between">
      <span style="font:600 19px var(--font-head)">Dezember ⌄</span>
      <span style="color:var(--ac);font-size:15px">Profil</span>
    </div>
    <div style="margin-top:25px;display:flex;justify-content:space-between;align-items:end">
      <div>
        <div style="font-size:15px;color:var(--sub)">Monatsrest</div>
        <div style="font:300 46px/1.35 var(--font-num);letter-spacing:-2px">846,90 €</div>
      </div>
      <div style="padding-bottom:6px">
        <div style="font-size:13px;color:var(--sub)">Pro Tag noch</div>
        <div style="display:flex;gap:6px;align-items:center;margin-top:8px;color:var(--ac)">
          <svg width="12" height="23"><path d="M1 2V21 M7 2V14L11 19" style="fill:none;stroke:var(--ac);stroke-width:var(--rule)"/></svg>
          <span style="font:500 25px var(--font-num)">47,05 €</span>
        </div>
      </div>
    </div>
    <div style="margin-top:23px;display:grid;grid-template-columns:1fr auto;row-gap:12px;font-size:15px">
      <span style="color:var(--sub)">Einnahmen</span><span style="text-align:right;font-family:var(--font-num)">2.600,00 €</span>
      <span style="color:var(--sub)">Alle Fixkosten</span><span style="text-align:right;font-family:var(--font-num)">−1.125,00 €</span>
      <span style="color:var(--sub)">Bisher ausgegeben</span><span style="text-align:right;font-family:var(--font-num)">−628,10 €</span>
    </div>
    <div style="margin-top:28px;padding:17px 16px 14px;background:var(--card);border-radius:var(--radius)">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <span style="font:600 16px var(--font-head)">Rest im Verlauf</span>
        <span style="color:var(--ac);font-size:13px">18 Tage übrig</span>
      </div>
      <svg width="310" height="124" viewBox="0 0 310 124" style="display:block;margin-top:10px">
        <path d="M0 95H310 M0 51H310 M0 8H310" style="fill:none;stroke:var(--line);stroke-width:var(--rule)"/>
        <path d="M3 10H13V17H23V19H33V29H43V30H53V35H63V41H73V41H83V50H93V54H103V61H113V68H123V72H133V76" style="fill:none;stroke:var(--ac);stroke-width:var(--rule)"/>
        <path d="M133 76V95 M139 76V87" style="stroke:var(--ac);stroke-width:var(--rule)"/>
        <circle cx="133" cy="76" r="3" style="fill:var(--ac)"/>
        <path d="M3 91v4 M13 91v4 M23 91v4 M33 91v4 M43 91v4 M53 91v4 M63 91v4 M73 91v4 M83 91v4 M93 91v4 M103 91v4 M113 91v4 M123 91v4 M143 91v4 M153 91v4 M163 91v4 M173 91v4 M183 91v4 M193 91v4 M203 91v4 M213 91v4 M223 91v4 M233 91v4 M243 91v4 M253 91v4 M263 91v4 M273 91v4 M283 91v4 M293 91v4 M303 91v4" style="stroke:var(--sub);stroke-width:var(--rule)"/>
        <g style="font:12px var(--font);fill:var(--sub)">
          <text x="0" y="116">1. Dez.</text>
          <text x="117" y="116" style="fill:var(--ac)">14.</text>
          <text x="269" y="116">31. Dez.</text>
          <text x="154" y="70" style="fill:var(--ac)">846,90 € heute</text>
        </g>
      </svg>
    </div>
    <div style="margin-top:25px;display:flex;justify-content:space-between;align-items:baseline">
      <span style="font:600 19px var(--font-head)">Noch fällig</span>
      <span style="color:var(--sub);font-size:14px">175,00 € abgezogen</span>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:15px">
      <div><span style="color:var(--sub);font-size:13px">16. Dez.</span><div style="margin-top:4px">Strom</div><div style="font:500 17px var(--font-num);margin-top:3px">80 €</div></div>
      <div><span style="color:var(--sub);font-size:13px">20. Dez.</span><div style="margin-top:4px">Mobilfunk</div><div style="font:500 17px var(--font-num);margin-top:3px">25 €</div></div>
      <div><span style="color:var(--sub);font-size:13px">28. Dez.</span><div style="margin-top:4px">Nahverkehr</div><div style="font:500 17px var(--font-num);margin-top:3px">70 €</div></div>
    </div>
    <div style="margin-top:24px;border-top:var(--rule) solid var(--line);padding-top:16px;font:600 18px var(--font-head)">Heute gebucht</div>
    <div style="display:flex;justify-content:space-between;margin-top:12px"><span>Markt am Eck</span><span>−32,40 €</span></div>
    <div style="display:flex;justify-content:space-between;margin-top:12px"><span>Bäckerei Kranz</span><span>−4,80 €</span></div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:64px;padding:0 10px 22px;border-top:var(--rule) solid var(--hair);display:grid;grid-template-columns:1fr 1.2fr 54px 1.2fr 1fr;align-items:center;text-align:center;color:var(--sub);font-size:14px">
    <b style="color:var(--ac)">Monat</b><span>Buchungen</span><span style="margin:auto;width:46px;line-height:46px;border-radius:var(--radius);background:var(--tint);color:var(--ac);font-size:29px">＋</span><span>Töpfe</span><span>Fix</span>
  </div>
</div>
```

---

### 2-a Betrag zuerst: Anstelle einer automatisch erzeugten Bankbuchung entsteht eine handgeführte Ausgabe mit unmittelbar sichtbarer Zahlentastatur und speichernden Kategorien.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 24px 0">
    <div style="height:44px;display:flex;justify-content:space-between;align-items:center">
      <span style="font-size:15px;color:var(--sub)">Abbrechen</span>
      <span style="font:600 17px var(--font-head)">Ausgabe</span>
      <span style="color:var(--ac);font-size:15px">Bon lesen</span>
    </div>
    <div style="margin-top:44px;color:var(--sub);font-size:16px">Betrag</div>
    <div style="display:flex;align-items:center;margin-top:6px;gap:6px">
      <span style="font:300 73px/1.22 var(--font-num);letter-spacing:-3px">4,80</span>
      <span style="height:60px;border-left:var(--rule) solid var(--ac)"></span>
      <span style="font:300 42px var(--font-num);color:var(--sub);margin-left:7px">€</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:24px;padding:15px 0;border-bottom:var(--rule) solid var(--line)">
      <span style="font-size:16px">Bäckerei Kranz</span>
      <span style="color:var(--sub);font-size:13px">Notiz ändern</span>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;padding:16px 0;font-size:15px">
      <span style="color:var(--sub)">Datum</span>
      <span style="color:var(--ac)">Heute, 14. Dezember ⌄</span>
    </div>
    <div style="margin-top:27px;font:600 18px var(--font-head)">Kategorie wählen</div>
    <div style="margin-top:5px;font-size:14px;color:var(--sub)">Ein Tipp speichert die Ausgabe.</div>
    <div style="display:flex;gap:9px;align-items:center;margin-top:17px;font-size:15px">
      <span style="background:var(--tint);border-radius:var(--radius);padding:13px 15px;color:var(--ac);font-weight:600">Lebensmittel</span>
      <span style="background:var(--card);border-radius:var(--radius);padding:13px 15px">Freizeit</span>
      <span style="color:var(--ac);padding:13px 4px">Alle ›</span>
    </div>
    <div style="margin-top:14px;font-size:13px;color:var(--sub)">Zuletzt verwendet: Lebensmittel</div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;padding:13px 24px 34px;background:var(--card);border-top:var(--rule) solid var(--hair)">
    <div style="display:grid;grid-template-columns:repeat(3,1fr);grid-auto-rows:58px;align-items:center;text-align:center;gap:2px;font:400 29px var(--font-num)">
      <span>1</span><span>2</span><span>3</span>
      <span>4</span><span>5</span><span>6</span>
      <span>7</span><span>8</span><span>9</span>
      <span>,</span><span>0</span>
      <span style="display:flex;justify-content:center">
        <svg width="29" height="24" viewBox="0 0 29 24">
          <path d="M10 3H26V21H10L2 12Z M13 8L21 16 M21 8L13 16" style="fill:none;stroke:var(--ink);stroke-width:var(--rule)"/>
        </svg>
      </span>
    </div>
  </div>
</div>
```

### 2-b Daumenablage: Statt einer klassischen Buchungsmaske liegt der speichernde Kategoriebereich unter dem Zahlenfeld in unmittelbarer Daumenreichweite.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:49px 24px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;height:42px">
      <span style="font-size:16px;color:var(--sub)">‹ Zurück</span>
      <span style="font-size:15px;color:var(--ac)">Heute, 14.12. ⌄</span>
    </div>
    <div style="display:flex;gap:23px;margin-top:29px;align-items:baseline">
      <span style="font:600 24px var(--font-head)">Ausgabe</span>
      <span style="color:var(--sub);font-size:16px">Einnahme</span>
    </div>
    <div style="display:flex;align-items:baseline;justify-content:space-between;margin-top:21px">
      <span style="font:300 63px/1.25 var(--font-num);letter-spacing:-3px">4,80 €</span>
      <span style="font-size:14px;color:var(--ac)">Löschen</span>
    </div>
    <div style="margin-top:15px;display:flex;align-items:center;justify-content:space-between;border-bottom:var(--rule) solid var(--line);padding:12px 0 18px;font-size:16px">
      <span>Bäckerei Kranz</span>
      <span style="color:var(--sub);font-size:14px">Notiz</span>
    </div>
    <div style="display:grid;grid-template-columns:repeat(3,1fr);grid-auto-rows:62px;align-items:center;text-align:center;font:400 31px var(--font-num);margin-top:20px">
      <span>1</span><span>2</span><span>3</span>
      <span>4</span><span>5</span><span>6</span>
      <span>7</span><span>8</span><span>9</span>
      <span>,</span><span>0</span>
      <span style="display:flex;justify-content:center">
        <svg width="30" height="24" viewBox="0 0 30 24">
          <path d="M10 3H27V21H10L2 12Z M13 8L21 16 M21 8L13 16" style="fill:none;stroke:var(--ink);stroke-width:var(--rule)"/>
        </svg>
      </span>
    </div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;padding:22px 24px 38px;background:var(--card);border-radius:var(--radius) var(--radius) 0 0">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <span style="font:600 17px var(--font-head)">Speichern als</span>
      <span style="color:var(--ac);font-size:15px">Alle Kategorien</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:18px;padding:15px 17px;border-radius:var(--radius);background:var(--tint);color:var(--ac)">
      <span style="font-weight:600;font-size:17px">Lebensmittel</span>
      <span style="font:500 17px var(--font-num)">4,80 €</span>
    </div>
    <div style="display:flex;justify-content:space-between;padding:19px 4px 8px;font-size:15px">
      <span>Freizeit</span><span>Mobilität</span><span>Sonstiges</span>
    </div>
  </div>
</div>
```

**Fachlicher Widerspruch zum Soll:** Drei Tipps sind für die manuelle Eingabe eines beliebigen Betrags nicht wörtlich erreichbar. Bereits das Tippen von „4,80“ benötigt mehrere Eingaben. Belastbar wäre das Versprechen **drei Bedienungsschritte**: öffnen, Betrag eingeben, Kategorie zum Speichern wählen. Zusätzlich muss der letzte Speichervorgang rückgängig gemacht werden können.

---

### 3-a Prüfzeilen: Statt einer automatisch kategorisierten Kontobewegung zeigt eine offene Ergebnisansicht sämtliche erkannten Bonangaben vor der ausdrücklichen Buchungsfreigabe.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:49px 24px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;height:42px">
      <span style="color:var(--sub);font-size:15px">‹ Neues Foto</span>
      <span style="display:flex;gap:8px;align-items:center;color:var(--ac);font-size:15px">
        <svg width="21" height="21" viewBox="0 0 21 21">
          <path d="M1 7V2H6 M15 2H20V7 M1 14V19H6 M15 19H20V14 M5 8H16 M5 12H13" style="fill:none;stroke:var(--ac);stroke-width:var(--rule)"/>
        </svg>
        Bon ansehen
      </span>
    </div>
    <h1 style="font:600 30px/1.2 var(--font-head);margin:25px 0 8px;letter-spacing:-.8px">Bon gelesen</h1>
    <div style="font-size:15px;color:var(--sub);line-height:1.45">Automatisch erkannt. Bitte prüfe die Angaben vor dem Buchen.</div>
    <div style="margin-top:24px;display:flex;align-items:center;justify-content:space-between">
      <div>
        <div style="font-size:14px;color:var(--sub)">Gesamtsumme</div>
        <div style="font:300 51px/1.3 var(--font-num);letter-spacing:-2px">32,40 €</div>
      </div>
      <span style="font-size:16px;color:var(--ac)">Ändern</span>
    </div>
    <div style="display:grid;grid-template-columns:100px 1fr auto;align-items:center;row-gap:21px;margin-top:23px;font-size:16px">
      <span style="color:var(--sub);font-size:14px">Geschäft</span><span>Markt am Eck</span><span style="color:var(--ac)">›</span>
      <span style="color:var(--sub);font-size:14px">Datum</span><span>14. Dezember 2026</span><span style="color:var(--ac)">›</span>
      <span style="color:var(--sub);font-size:14px">Kategorie</span><span>Lebensmittel</span><span style="color:var(--ac)">›</span>
    </div>
    <div style="margin-top:28px;padding-top:21px;border-top:var(--rule) solid var(--line)">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <span style="font:600 19px var(--font-head)">4 Posten</span>
        <span style="font-size:14px;color:var(--ac)">Bearbeiten</span>
      </div>
      <div style="display:grid;grid-template-columns:1fr auto;row-gap:15px;font-size:15px;margin-top:18px">
        <span>2 × Brot <span style="color:var(--sub)">à 3,20 €</span></span><span style="text-align:right;font-family:var(--font-num)">6,40 €</span>
        <span>Äpfel</span><span style="text-align:right;font-family:var(--font-num)">4,50 €</span>
        <span>Käse</span><span style="text-align:right;font-family:var(--font-num)">8,90 €</span>
        <span>Kaffee</span><span style="text-align:right;font-family:var(--font-num)">12,60 €</span>
      </div>
      <div style="display:flex;gap:8px;align-items:center;margin-top:19px;font-size:14px;color:var(--ok)">
        <svg width="17" height="15" viewBox="0 0 17 15"><path d="M1 7L6 12L16 2" style="fill:none;stroke:var(--ok);stroke-width:var(--rule)"/></svg>
        Postensumme stimmt mit 32,40 € überein
      </div>
    </div>
  </div>
  <div style="position:absolute;bottom:35px;left:24px;right:24px">
    <div style="text-align:center;font-size:13px;color:var(--sub);margin-bottom:13px">Noch nicht gebucht</div>
    <div style="border-radius:var(--radius);background:var(--ac);color:var(--onac);text-align:center;line-height:52px;font-size:17px;font-weight:600">Stimmt · 32,40 € buchen</div>
  </div>
</div>
```

### 3-b Prüffokus: Statt einer fertigen Banktransaktion steht zuerst die unsicher erkannte Angabe im Blick, während die übrigen Boninformationen nach Prüfrelevanz geordnet sind.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:49px 24px 0">
    <div style="height:42px;display:flex;align-items:center;justify-content:space-between">
      <span style="font-size:15px;color:var(--sub)">‹ Wiederholen</span>
      <span style="font-size:15px;color:var(--ac)">Original ansehen</span>
    </div>
    <div style="margin-top:28px;display:flex;align-items:center;gap:9px;color:var(--sub);font-size:14px">
      <svg width="21" height="21"><path d="M1 7V1H7 M14 1H20V7 M1 14V20H7 M14 20H20V14 M4 10H17" style="fill:none;stroke:var(--sub);stroke-width:var(--rule)"/></svg>
      Bon automatisch gelesen
    </div>
    <div style="margin-top:12px;font:600 27px var(--font-head);letter-spacing:-.5px">Markt am Eck</div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:4px">
      <span style="font:300 55px/1.3 var(--font-num);letter-spacing:-2px">32,40 €</span>
      <span style="color:var(--ac);font-size:15px">Ändern</span>
    </div>
    <div style="background:var(--card);border-radius:var(--radius);padding:17px 18px;margin-top:23px">
      <div style="display:flex;align-items:center;justify-content:space-between">
        <span style="font:600 17px var(--font-head);color:var(--warn)">Datum bitte prüfen</span>
        <span style="font-size:15px;color:var(--ac)">Ändern</span>
      </div>
      <div style="font-size:19px;margin-top:9px">14. Dezember 2026</div>
      <div style="font-size:14px;line-height:1.35;color:var(--sub);margin-top:7px">Die letzte Ziffer war auf dem Foto schwer lesbar.</div>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:23px;align-items:center">
      <span style="color:var(--sub);font-size:15px">Kategorie</span>
      <span style="color:var(--ac);font-size:16px">Lebensmittel ⌄</span>
    </div>
    <div style="margin-top:28px;display:flex;justify-content:space-between;align-items:baseline">
      <span style="font:600 19px var(--font-head)">Erkannte Posten</span>
      <span style="font-size:14px;color:var(--ac)">Ändern</span>
    </div>
    <div style="margin-top:12px;border-top:var(--rule) solid var(--line);padding-top:15px;display:grid;grid-template-columns:32px 1fr auto;row-gap:13px;font-size:15px">
      <span style="color:var(--sub)">2×</span><span>Brot</span><span style="text-align:right">6,40 €</span>
      <span style="color:var(--sub)">1×</span><span>Äpfel</span><span style="text-align:right">4,50 €</span>
      <span style="color:var(--sub)">1×</span><span>Käse</span><span style="text-align:right">8,90 €</span>
      <span style="color:var(--sub)">1×</span><span>Kaffee</span><span style="text-align:right">12,60 €</span>
    </div>
  </div>
  <div style="position:absolute;bottom:34px;left:24px;right:24px">
    <div style="font-size:14px;color:var(--sub);line-height:1.4;margin-bottom:14px">Bitte auch Betrag und Geschäft prüfen. Erst deine Bestätigung bucht die Ausgabe.</div>
    <div style="display:flex;align-items:center;justify-content:space-between">
      <span style="font-size:15px;color:var(--ac)">Alles ändern</span>
      <span style="background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:16px 21px;font-size:16px;font-weight:600">Stimmt · Buchen</span>
    </div>
  </div>
</div>
```

**Wichtig:** Variante 3-b setzt voraus, dass die Erkennung tatsächlich belastbare Hinweise auf unsichere Felder liefert. Eine frei erfundene Unsicherheitsmeldung wäre ebenso irreführend wie eine erfundene Erkennungsquote. Die Postensumme in 3-a bestätigt lediglich die rechnerische Übereinstimmung, nicht die Richtigkeit der Bilderkennung.

---

### 4-a Tagesjournal: Statt einer kontobezogenen Umsatzfolge gliedern Tagesausgaben und ausgeschriebene Kategorien die Buchungen ohne Bank- oder Händlersymbole.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:49px 24px 0">
    <div style="height:44px;display:flex;align-items:center;justify-content:space-between">
      <span style="font:600 29px var(--font-head);letter-spacing:-.9px">Buchungen</span>
      <span style="font-size:15px;color:var(--ac)">Profil</span>
    </div>
    <div style="margin-top:24px;display:flex;align-items:center;gap:11px;padding:14px 15px;border-radius:var(--radius);background:var(--card);color:var(--sub);font-size:15px">
      <svg width="21" height="21" viewBox="0 0 21 21">
        <circle cx="8.5" cy="8.5" r="6.5" style="fill:none;stroke:var(--sub);stroke-width:var(--rule)"/>
        <path d="M13 13L19 19" style="stroke:var(--sub);stroke-width:var(--rule)"/>
      </svg>
      Geschäft, Notiz oder Betrag suchen
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:18px">
      <span style="font-size:16px">Dezember 2026 ⌄</span>
      <span style="display:flex;gap:8px;align-items:center;color:var(--ac);font-size:15px">
        <svg width="21" height="19"><path d="M1 4H20 M1 10H20 M1 16H20 M6 1V7 M15 7V13 M9 13V19" style="stroke:var(--ac);stroke-width:var(--rule)"/></svg>
        Filter
      </span>
    </div>
    <div style="margin-top:30px;display:flex;justify-content:space-between;align-items:baseline">
      <span style="font:600 19px var(--font-head)">Heute, 14. Dezember</span>
      <span style="color:var(--sub);font-size:14px">−37,20 €</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:17px 0;border-bottom:var(--rule) solid var(--hair)">
      <div><div style="font-size:17px">Markt am Eck</div><div style="margin-top:5px;font-size:14px;color:var(--sub)">Lebensmittel · Bon vorhanden</div></div>
      <span style="font:500 17px var(--font-num)">−32,40 €</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:17px 0">
      <div><div style="font-size:17px">Bäckerei Kranz</div><div style="margin-top:5px;font-size:14px;color:var(--sub)">Lebensmittel</div></div>
      <span style="font:500 17px var(--font-num)">−4,80 €</span>
    </div>
    <div style="margin-top:17px;display:flex;justify-content:space-between;align-items:baseline">
      <span style="font:600 19px var(--font-head)">Gestern, 13. Dezember</span>
      <span style="color:var(--sub);font-size:14px">−30,90 €</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:17px 0;border-bottom:var(--rule) solid var(--hair)">
      <div><div style="font-size:17px">Kino Lichtweg</div><div style="margin-top:5px;font-size:14px;color:var(--sub)">Freizeit</div></div>
      <span style="font:500 17px var(--font-num)">−18,90 €</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:17px 0">
      <div><div style="font-size:17px">Café Kiesel</div><div style="margin-top:5px;font-size:14px;color:var(--sub)">Freizeit</div></div>
      <span style="font:500 17px var(--font-num)">−12,00 €</span>
    </div>
    <div style="margin-top:17px;display:flex;justify-content:space-between;align-items:baseline">
      <span style="font:600 19px var(--font-head)">Samstag, 12. Dezember</span>
      <span style="color:var(--sub);font-size:14px">−61,00 €</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:17px 0">
      <div><div style="font-size:17px">Radwerk Nord</div><div style="margin-top:5px;font-size:14px;color:var(--sub)">Mobilität</div></div>
      <span style="font:500 17px var(--font-num)">−61,00 €</span>
    </div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:64px;padding:0 10px 22px;background:var(--bg);border-top:var(--rule) solid var(--hair);display:grid;grid-template-columns:1fr 1.2fr 54px 1.2fr 1fr;align-items:center;text-align:center;color:var(--sub);font-size:14px">
    <span>Monat</span><b style="color:var(--ac)">Buchungen</b><span style="margin:auto;width:46px;line-height:46px;border-radius:var(--radius);background:var(--tint);color:var(--ac);font-size:29px">＋</span><span>Töpfe</span><span>Fix</span>
  </div>
</div>
```

### 4-b Datumsachse: Statt einer gleichförmigen Umsatzliste bilden eine navigierbare Tagesreihe und eine seitliche Datumsspalte die beiden Orientierungsebenen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 24px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;height:44px">
      <span style="font:600 27px var(--font-head)">Buchungen</span>
      <span style="font-size:15px;color:var(--ac)">Profil</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:19px;color:var(--sub)">
      <span style="display:flex;align-items:center;gap:9px;font-size:15px">
        <svg width="21" height="21"><circle cx="8" cy="8" r="6" style="fill:none;stroke:var(--sub);stroke-width:var(--rule)"/><path d="M13 13L20 20" style="stroke:var(--sub);stroke-width:var(--rule)"/></svg>
        Buchungen durchsuchen
      </span>
      <span style="color:var(--ac);font-size:15px">Filter</span>
    </div>
    <div style="margin-top:17px;border-top:var(--rule) solid var(--line);padding-top:18px;display:flex;justify-content:space-between">
      <span style="font:600 17px var(--font-head)">Dezember 2026 ⌄</span>
      <span style="font-size:14px;color:var(--sub)">Alle Töpfe ⌄</span>
    </div>
    <div style="display:grid;grid-template-columns:repeat(7,1fr);text-align:center;gap:3px;margin-top:17px;font-size:13px;color:var(--sub)">
      <div style="padding:9px 0">Di<div style="font-size:18px;margin-top:6px;color:var(--ink)">8</div></div>
      <div style="padding:9px 0">Mi<div style="font-size:18px;margin-top:6px;color:var(--ink)">9</div></div>
      <div style="padding:9px 0">Do<div style="font-size:18px;margin-top:6px;color:var(--ink)">10</div></div>
      <div style="padding:9px 0">Fr<div style="font-size:18px;margin-top:6px;color:var(--ink)">11</div></div>
      <div style="padding:9px 0">Sa<div style="font-size:18px;margin-top:6px;color:var(--ink)">12</div></div>
      <div style="padding:9px 0">So<div style="font-size:18px;margin-top:6px;color:var(--ink)">13</div></div>
      <div style="padding:9px 0;background:var(--tint);color:var(--ac);border-radius:var(--radius)">Mo<div style="font-size:18px;margin-top:6px;font-weight:600">14</div></div>
    </div>
    <div style="display:grid;grid-template-columns:53px 1fr;margin-top:32px">
      <div style="color:var(--ac)"><div style="font:400 29px var(--font-num)">14</div><div style="font-size:13px">Heute</div></div>
      <div>
        <div style="display:flex;justify-content:space-between;font-size:16px"><span>Markt am Eck</span><span>−32,40 €</span></div>
        <div style="margin-top:5px;color:var(--sub);font-size:13px">Lebensmittel · Bon</div>
        <div style="display:flex;justify-content:space-between;font-size:16px;margin-top:20px"><span>Bäckerei Kranz</span><span>−4,80 €</span></div>
        <div style="margin-top:5px;color:var(--sub);font-size:13px">Lebensmittel</div>
        <div style="margin-top:15px;text-align:right;color:var(--sub);font-size:14px">Tagessumme −37,20 €</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:53px 1fr;margin-top:21px;padding-top:21px;border-top:var(--rule) solid var(--hair)">
      <div style="color:var(--sub)"><div style="font:400 29px var(--font-num)">13</div><div style="font-size:13px">So</div></div>
      <div>
        <div style="display:flex;justify-content:space-between;font-size:16px"><span>Kino Lichtweg</span><span>−18,90 €</span></div>
        <div style="margin-top:5px;color:var(--sub);font-size:13px">Freizeit</div>
        <div style="display:flex;justify-content:space-between;font-size:16px;margin-top:20px"><span>Café Kiesel</span><span>−12,00 €</span></div>
        <div style="margin-top:5px;color:var(--sub);font-size:13px">Freizeit</div>
        <div style="margin-top:15px;text-align:right;color:var(--sub);font-size:14px">Tagessumme −30,90 €</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:53px 1fr;margin-top:21px;padding-top:21px;border-top:var(--rule) solid var(--hair)">
      <span style="font:400 29px var(--font-num);color:var(--sub)">12</span>
      <div><div style="display:flex;justify-content:space-between"><span>Radwerk Nord</span><span>−61,00 €</span></div><div style="color:var(--sub);font-size:13px;margin-top:5px">Mobilität</div></div>
    </div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:64px;padding:0 10px 22px;background:var(--bg);border-top:var(--rule) solid var(--hair);display:grid;grid-template-columns:1fr 1.2fr 54px 1.2fr 1fr;align-items:center;text-align:center;color:var(--sub);font-size:14px">
    <span>Monat</span><b style="color:var(--ac)">Buchungen</b><span style="margin:auto;width:46px;line-height:46px;border-radius:var(--radius);background:var(--tint);color:var(--ac);font-size:29px">＋</span><span>Töpfe</span><span>Fix</span>
  </div>
</div>
```

---

### 5-a Offene Töpfe: Statt horizontaler Budgetfortschrittsbalken stehen schmale offene Füllstände neben dem tatsächlich noch verfügbaren Betrag jeder Kategorie.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:49px 24px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;height:44px">
      <span style="font:600 30px var(--font-head);letter-spacing:-.8px">Töpfe</span>
      <span style="font-size:15px;color:var(--ac)">Profil</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:19px">
      <span style="font-size:16px">Dezember 2026 ⌄</span>
      <span style="font-size:15px;color:var(--ac)">＋ Neuer Topf</span>
    </div>
    <div style="margin-top:28px;color:var(--sub);font-size:15px">In deinen drei Töpfen noch frei</div>
    <div style="font:300 47px/1.3 var(--font-num);letter-spacing:-1.8px">191,90 €</div>
    <div style="font-size:14px;line-height:1.4;color:var(--sub)">478,10 € von 670,00 € ausgegeben</div>
    <div style="margin-top:25px;display:flex;gap:19px;align-items:center;padding-bottom:22px;border-bottom:var(--rule) solid var(--hair)">
      <svg width="57" height="88" viewBox="0 0 57 88" style="flex-shrink:0">
        <path d="M6 34H51V68Q51 81 38 81H19Q6 81 6 68Z" style="fill:var(--tint)"/>
        <path d="M6 6V68Q6 81 19 81H38Q51 81 51 68V6" style="fill:none;stroke:var(--line);stroke-width:var(--rule)"/>
        <path d="M6 34H51 M6 6H15 M42 6H51" style="fill:none;stroke:var(--ac);stroke-width:var(--rule)"/>
        <text x="28" y="59" text-anchor="middle" style="font:500 13px var(--font);fill:var(--ac)">62 %</text>
      </svg>
      <div style="flex:1">
        <div style="display:flex;justify-content:space-between;align-items:baseline"><span style="font:600 18px var(--font-head)">Lebensmittel</span><span style="color:var(--ac)">›</span></div>
        <div style="margin-top:6px;font-size:18px">151,60 € frei</div>
        <div style="margin-top:6px;color:var(--sub);font-size:14px">248,40 € von 400 €</div>
        <div style="margin-top:5px;color:var(--sub);font-size:13px">Im November bis 14.: 216,00 €</div>
      </div>
    </div>
    <div style="display:flex;gap:19px;align-items:center;padding:21px 0;border-bottom:var(--rule) solid var(--hair)">
      <svg width="57" height="88" viewBox="0 0 57 88" style="flex-shrink:0">
        <path d="M6 12H51V68Q51 81 38 81H19Q6 81 6 68Z" style="fill:var(--tint)"/>
        <path d="M6 6V68Q6 81 19 81H38Q51 81 51 68V6" style="fill:none;stroke:var(--line);stroke-width:var(--rule)"/>
        <path d="M6 12H51 M6 6H15 M42 6H51" style="stroke:var(--warn);stroke-width:var(--rule)"/>
        <text x="28" y="52" text-anchor="middle" style="font:500 13px var(--font);fill:var(--warn)">93 %</text>
      </svg>
      <div style="flex:1">
        <div style="display:flex;justify-content:space-between"><span style="font:600 18px var(--font-head)">Freizeit</span><span style="color:var(--ac)">›</span></div>
        <div style="margin-top:6px;font-size:18px;color:var(--warn)">11,10 € frei</div>
        <div style="margin-top:6px;color:var(--sub);font-size:14px">138,90 € von 150 €</div>
        <div style="margin-top:5px;color:var(--sub);font-size:13px">Im November bis 14.: 146,00 €</div>
      </div>
    </div>
    <div style="display:flex;gap:19px;align-items:center;padding:21px 0">
      <svg width="57" height="88" viewBox="0 0 57 88" style="flex-shrink:0">
        <path d="M6 24H51V68Q51 81 38 81H19Q6 81 6 68Z" style="fill:var(--tint)"/>
        <path d="M6 6V68Q6 81 19 81H38Q51 81 51 68V6" style="fill:none;stroke:var(--line);stroke-width:var(--rule)"/>
        <path d="M6 24H51 M6 6H15 M42 6H51" style="stroke:var(--ac);stroke-width:var(--rule)"/>
        <text x="28" y="55" text-anchor="middle" style="font:500 13px var(--font);fill:var(--ac)">76 %</text>
      </svg>
      <div style="flex:1">
        <div style="display:flex;justify-content:space-between"><span style="font:600 18px var(--font-head)">Mobilität</span><span style="color:var(--ac)">›</span></div>
        <div style="margin-top:6px;font-size:18px">29,20 € frei</div>
        <div style="margin-top:6px;color:var(--sub);font-size:14px">90,80 € von 120 €</div>
        <div style="margin-top:5px;color:var(--sub);font-size:13px">Im November bis 14.: 84,00 €</div>
      </div>
    </div>
    <div style="font-size:14px;color:var(--sub)">Ohne Topf ausgegeben: 150,00 €</div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:64px;padding:0 10px 22px;background:var(--bg);border-top:var(--rule) solid var(--hair);display:grid;grid-template-columns:1fr 1.2fr 54px 1.2fr 1fr;align-items:center;text-align:center;color:var(--sub);font-size:14px">
    <span>Monat</span><span>Buchungen</span><span style="margin:auto;width:46px;line-height:46px;border-radius:var(--radius);background:var(--tint);color:var(--ac);font-size:29px">＋</span><b style="color:var(--ac)">Töpfe</b><span>Fix</span>
  </div>
</div>
```

### 5-b Vergleichspunkte: Statt gefüllter Budgetbalken visualisieren zwei verbundene Messpunkte pro Kategorie den Unterschied zum gleichen Zeitpunkt des Vormonats.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:49px 24px 0">
    <div style="height:44px;display:flex;align-items:center;justify-content:space-between">
      <span style="font:600 29px var(--font-head)">Töpfe</span>
      <span style="font-size:15px;color:var(--ac)">Profil</span>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:21px">
      <span>Dezember ⌄</span><span style="font-size:15px;color:var(--ac)">＋ Topf anlegen</span>
    </div>
    <div style="margin-top:29px;font-size:15px;color:var(--sub)">Ausgaben bis zum 14.</div>
    <div style="font:300 47px/1.35 var(--font-num);letter-spacing:-1.8px">478,10 €</div>
    <div style="font-size:15px;color:var(--sub)">32,10 € mehr als im November</div>
    <div style="margin-top:26px;display:flex;align-items:center;gap:20px;color:var(--sub);font-size:14px">
      <span style="display:flex;align-items:center;gap:7px"><svg width="12" height="12"><circle cx="6" cy="6" r="4.5" style="fill:var(--ac)"/></svg>Dezember</span>
      <span style="display:flex;align-items:center;gap:7px"><svg width="12" height="12"><circle cx="6" cy="6" r="4.5" style="fill:var(--bg);stroke:var(--sub);stroke-width:var(--rule)"/></svg>November</span>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:18px;font-size:12px;color:var(--sub)"><span>0 %</span><span>50 %</span><span>Topflimit</span></div>
    <div style="margin-top:19px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <span style="font:600 18px var(--font-head)">Lebensmittel</span><span style="font-size:15px">151,60 € frei</span>
      </div>
      <svg width="342" height="34" viewBox="0 0 342 34">
        <path d="M5 17H337 M5 12V22 M171 12V22 M337 9V25" style="stroke:var(--line);stroke-width:var(--rule)"/>
        <path d="M184 17H211" style="stroke:var(--ac);stroke-width:var(--rule)"/>
        <circle cx="184" cy="17" r="5" style="fill:var(--bg);stroke:var(--sub);stroke-width:var(--rule)"/>
        <circle cx="211" cy="17" r="5" style="fill:var(--ac)"/>
      </svg>
      <div style="display:flex;justify-content:space-between;font-size:14px;color:var(--sub)"><span>248,40 € von 400 €</span><span>Nov. 216,00 €</span></div>
    </div>
    <div style="margin-top:30px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <span style="font:600 18px var(--font-head)">Freizeit</span><span style="font-size:15px;color:var(--warn)">11,10 € frei</span>
      </div>
      <svg width="342" height="34" viewBox="0 0 342 34">
        <path d="M5 17H337 M5 12V22 M171 12V22 M337 9V25" style="stroke:var(--line);stroke-width:var(--rule)"/>
        <path d="M312 17H328" style="stroke:var(--ac);stroke-width:var(--rule)"/>
        <circle cx="328" cy="17" r="5" style="fill:var(--bg);stroke:var(--sub);stroke-width:var(--rule)"/>
        <circle cx="312" cy="17" r="5" style="fill:var(--ac)"/>
      </svg>
      <div style="display:flex;justify-content:space-between;font-size:14px;color:var(--sub)"><span>138,90 € von 150 €</span><span>Nov. 146,00 €</span></div>
    </div>
    <div style="margin-top:30px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <span style="font:600 18px var(--font-head)">Mobilität</span><span style="font-size:15px">29,20 € frei</span>
      </div>
      <svg width="342" height="34" viewBox="0 0 342 34">
        <path d="M5 17H337 M5 12V22 M171 12V22 M337 9V25" style="stroke:var(--line);stroke-width:var(--rule)"/>
        <path d="M237 17H256" style="stroke:var(--ac);stroke-width:var(--rule)"/>
        <circle cx="237" cy="17" r="5" style="fill:var(--bg);stroke:var(--sub);stroke-width:var(--rule)"/>
        <circle cx="256" cy="17" r="5" style="fill:var(--ac)"/>
      </svg>
      <div style="display:flex;justify-content:space-between;font-size:14px;color:var(--sub)"><span>90,80 € von 120 €</span><span>Nov. 84,00 €</span></div>
    </div>
    <div style="margin-top:28px;padding-top:17px;border-top:var(--rule) solid var(--line);font-size:14px;color:var(--sub);display:flex;justify-content:space-between">
      <span>Ohne Topf</span><span>150,00 €</span>
    </div>
    <div style="font-size:14px;color:var(--ac);margin-top:17px">Alle Kategorien auswerten ›</div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:64px;padding:0 10px 22px;background:var(--bg);border-top:var(--rule) solid var(--hair);display:grid;grid-template-columns:1fr 1.2fr 54px 1.2fr 1fr;align-items:center;text-align:center;color:var(--sub);font-size:14px">
    <span>Monat</span><span>Buchungen</span><span style="margin:auto;width:46px;line-height:46px;border-radius:var(--radius);background:var(--tint);color:var(--ac);font-size:29px">＋</span><b style="color:var(--ac)">Töpfe</b><span>Fix</span>
  </div>
</div>
```

**Fachliche Entscheidung:** Ich vergleiche den 1.–14. Dezember mit dem 1.–14. November, nicht mit dem gesamten November. Andernfalls würde die App gerade zu Monatsbeginn regelmäßig eine wenig aussagekräftige Verbesserung suggerieren. Bei frei gewähltem Monatsbeginn muss entsprechend derselbe Abschnitt der jeweiligen Budgetperiode verglichen werden.

---

### 6-a Fälligkeitskalender: Statt einer gewöhnlichen Vertragsliste bildet ein Monatskalender die Hauptnavigation zu den konkreten Fixkostenterminen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 24px 0">
    <div style="height:44px;display:flex;align-items:center;justify-content:space-between">
      <span style="font:600 29px var(--font-head);letter-spacing:-.7px">Fixkosten</span>
      <span style="font-size:15px;color:var(--ac)">Profil</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:21px">
      <div><div style="font-size:14px;color:var(--sub)">Pro Monat</div><div style="font:300 36px/1.4 var(--font-num);letter-spacing:-1px">1.125 €</div></div>
      <div><div style="font-size:14px;color:var(--sub)">Pro Jahr</div><div style="font:400 23px/1.5 var(--font-num)">13.500 €</div></div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:21px">
      <span style="font:600 17px var(--font-head)">Dezember 2026 ⌄</span>
      <span style="font-size:15px;color:var(--ac)">＋ Eintragen</span>
    </div>
    <div style="display:grid;grid-template-columns:repeat(7,1fr);grid-auto-rows:29px;text-align:center;align-items:center;font-size:14px;margin-top:13px">
      <span style="color:var(--sub)">Mo</span><span style="color:var(--sub)">Di</span><span style="color:var(--sub)">Mi</span><span style="color:var(--sub)">Do</span><span style="color:var(--sub)">Fr</span><span style="color:var(--sub)">Sa</span><span style="color:var(--sub)">So</span>
      <span></span><span style="color:var(--ac);font-weight:600;text-decoration:underline">1</span><span>2</span><span>3</span><span>4</span><span>5</span><span>6</span>
      <span>7</span><span>8</span><span>9</span><span>10</span><span>11</span><span>12</span><span>13</span>
      <span style="background:var(--tint);color:var(--ac);border-radius:var(--radius);line-height:29px">14</span><span>15</span><span style="color:var(--ac);font-weight:600;text-decoration:underline">16</span><span>17</span><span>18</span><span>19</span><span style="color:var(--ac);font-weight:600;text-decoration:underline">20</span>
      <span>21</span><span>22</span><span>23</span><span>24</span><span>25</span><span>26</span><span>27</span>
      <span style="color:var(--ac);font-weight:600;text-decoration:underline">28</span><span>29</span><span>30</span><span>31</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:22px">
      <span style="font:600 18px var(--font-head)">Nächste Termine</span>
      <span style="font-size:13px;color:var(--sub)">Bereits abgezogen</span>
    </div>
    <div style="display:grid;grid-template-columns:55px 1fr auto;align-items:start;row-gap:19px;margin-top:18px;font-size:16px">
      <span style="color:var(--ac);font:500 17px var(--font-num)">16.12.</span>
      <div>Strom<div style="color:var(--sub);font-size:13px;line-height:1.5;margin-top:3px">Monatlich · 1 Monat Frist</div></div><span>80,00 €</span>
      <span style="color:var(--ac);font:500 17px var(--font-num)">20.12.</span>
      <div>Mobilfunk<div style="font-size:13px;line-height:1.5;margin-top:3px;color:var(--sub)">Monatlich · 1 Monat Frist</div></div><span>25,00 €</span>
      <span style="color:var(--ac);font:500 17px var(--font-num)">28.12.</span>
      <div>Nahverkehr<div style="font-size:13px;line-height:1.5;margin-top:3px;color:var(--sub)">Monatlich · bis zum 10.</div></div><span>70,00 €</span>
      <span style="color:var(--sub);font:500 17px var(--font-num)">01.01.</span>
      <div>Miete<div style="font-size:13px;line-height:1.5;margin-top:3px;color:var(--sub)">Monatlich · 3 Monate Frist</div></div><span>950,00 €</span>
    </div>
    <div style="margin-top:24px;color:var(--ac);font-size:15px">Kündigungsfristen ansehen ›</div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:64px;padding:0 10px 22px;background:var(--bg);border-top:var(--rule) solid var(--hair);display:grid;grid-template-columns:1fr 1.2fr 54px 1.2fr 1fr;align-items:center;text-align:center;color:var(--sub);font-size:14px">
    <span>Monat</span><span>Buchungen</span><span style="margin:auto;width:46px;line-height:46px;border-radius:var(--radius);background:var(--tint);color:var(--ac);font-size:29px">＋</span><span>Töpfe</span><b style="color:var(--ac)">Fix</b>
  </div>
</div>
```

### 6-b Terminspur: Statt einer alphabetischen Vertragsübersicht trennt eine vertikale Terminfolge Zahlungstage von den unabhängig davon relevanten Kündigungsterminen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 24px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;height:44px">
      <span style="font:600 29px var(--font-head)">Fixkosten</span>
      <span style="color:var(--ac);font-size:15px">Profil</span>
    </div>
    <div style="margin-top:22px;display:flex;justify-content:space-between;align-items:center">
      <span style="font-size:15px;color:var(--sub)">Jeden Monat eingeplant</span>
      <span style="font-size:15px;color:var(--ac)">＋ Neu</span>
    </div>
    <div style="font:300 48px/1.35 var(--font-num);letter-spacing:-1.8px">1.125,00 €</div>
    <div style="font-size:15px;color:var(--sub)">4 Einträge · 13.500,00 € im Jahr</div>
    <div style="margin-top:26px;padding:17px 18px;background:var(--card);border-radius:var(--radius)">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <span style="font:600 17px var(--font-head)">Nächste Kündigungsfrist</span>
        <span style="color:var(--ac)">›</span>
      </div>
      <div style="display:flex;justify-content:space-between;margin-top:13px">
        <span>Mobilfunk</span><span style="font-weight:600;color:var(--ac)">31. Dezember</span>
      </div>
      <div style="margin-top:7px;font-size:13px;color:var(--sub)">Zum 31. Januar 2027 · 1 Monat Frist</div>
    </div>
    <div style="margin-top:26px;display:flex;justify-content:space-between;align-items:baseline">
      <span style="font:600 19px var(--font-head)">Zahlungstage</span>
      <span style="font-size:14px;color:var(--ac)">Alle Verträge</span>
    </div>
    <div style="margin-top:22px;display:grid;grid-template-columns:57px 19px 1fr auto;grid-auto-rows:72px;font-size:16px">
      <span style="font:500 17px var(--font-num)">16.12.</span>
      <svg width="18" height="72"><path d="M5 11V72" style="stroke:var(--line);stroke-width:var(--rule)"/><circle cx="5" cy="10" r="3" style="fill:var(--ac)"/></svg>
      <div>Strom<div style="font-size:13px;color:var(--sub);margin-top:5px">Monatlich · 1 Monat Frist</div></div>
      <span style="font-family:var(--font-num)">80 €</span>
      <span style="font:500 17px var(--font-num)">20.12.</span>
      <svg width="18" height="72"><path d="M5 0V72" style="stroke:var(--line);stroke-width:var(--rule)"/><circle cx="5" cy="10" r="3" style="fill:var(--ac)"/></svg>
      <div>Mobilfunk<div style="font-size:13px;color:var(--sub);margin-top:5px">Monatlich · 1 Monat Frist</div></div>
      <span style="font-family:var(--font-num)">25 €</span>
      <span style="font:500 17px var(--font-num)">28.12.</span>
      <svg width="18" height="72"><path d="M5 0V72" style="stroke:var(--line);stroke-width:var(--rule)"/><circle cx="5" cy="10" r="3" style="fill:var(--ac)"/></svg>
      <div>Nahverkehr<div style="font-size:13px;color:var(--sub);margin-top:5px">Monatlich · bis zum 10.</div></div>
      <span style="font-family:var(--font-num)">70 €</span>
      <span style="font:500 17px var(--font-num);color:var(--sub)">01.01.</span>
      <svg width="18" height="72"><path d="M5 0V10" style="stroke:var(--line);stroke-width:var(--rule)"/><circle cx="5" cy="10" r="3" style="fill:var(--sub)"/></svg>
      <div>Miete<div style="font-size:13px;color:var(--sub);margin-top:5px">Monatlich · 3 Monate Frist</div></div>
      <span style="font-family:var(--font-num)">950 €</span>
    </div>
    <div style="font-size:14px;color:var(--sub);line-height:1.45">Im Dezember noch fällig: 175,00 €.<br>Im Monatsrest bereits berücksichtigt.</div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:64px;padding:0 10px 22px;background:var(--bg);border-top:var(--rule) solid var(--hair);display:grid;grid-template-columns:1fr 1.2fr 54px 1.2fr 1fr;align-items:center;text-align:center;color:var(--sub);font-size:14px">
    <span>Monat</span><span>Buchungen</span><span style="margin:auto;width:46px;line-height:46px;border-radius:var(--radius);background:var(--tint);color:var(--ac);font-size:29px">＋</span><span>Töpfe</span><b style="color:var(--ac)">Fix</b>
  </div>
</div>
```

Die Kündigungsfristen sind hier erfundene Vertragsdaten, keine Aussagen über gesetzliche Fristen. Die App muss zwischen Zahlungsrhythmus, nächster Fälligkeit, Vertragsende und letztmöglichem Kündigungstermin unterscheiden. Das sind vier unterschiedliche Informationen.

---

### 7-a Mein Monat: Statt eines allgemeinen Mehr-Menüs mit Konto- und Vermittlungsfunktionen beginnt das Profil unmittelbar mit den persönlichen Berechnungsgrundlagen des Haushaltsbuchs.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 24px 0">
    <div style="height:44px;display:flex;align-items:center;justify-content:space-between">
      <span style="font-size:16px;color:var(--ac)">‹ Monat</span>
      <span style="font-size:15px;color:var(--ac)">Hilfe</span>
    </div>
    <h1 style="font:600 31px/1.2 var(--font-head);margin:17px 0 8px;letter-spacing:-.8px">Profil</h1>
    <div style="font-size:15px;color:var(--sub)">Ohne App-Konto und ohne Bankzugang</div>
    <div style="font:600 19px var(--font-head);margin-top:32px">Dein Monat</div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:19px 0 13px">
      <span style="font-size:16px">Monatsbeginn</span>
      <span style="font-size:16px;color:var(--ac)">1. des Monats ›</span>
    </div>
    <div style="font-size:14px;color:var(--sub);line-height:1.45;max-width:300px">Du kannst auch deinen Gehaltstag als Beginn wählen.</div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:19px;padding:16px 0;border-top:var(--rule) solid var(--hair)">
      <span style="font-size:16px">Währung</span><span style="color:var(--ac)">Euro (€) ›</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:16px 0;border-top:var(--rule) solid var(--hair)">
      <span style="font-size:16px">Sprache</span><span style="color:var(--ac)">Deutsch ›</span>
    </div>
    <div style="font:600 19px var(--font-head);margin-top:23px">Deine Daten</div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:17px">
      <div><div style="font-size:16px">Buchungen exportieren</div><div style="font-size:13px;color:var(--sub);margin-top:5px">CSV für Tabellenprogramme</div></div>
      <span style="display:flex;align-items:center;gap:7px;color:var(--ac);font-size:15px">
        <svg width="20" height="24" viewBox="0 0 20 24"><path d="M10 15V2 M4 8L10 2L16 8 M2 12V22H18V12" style="fill:none;stroke:var(--ac);stroke-width:var(--rule)"/></svg>
        Teilen
      </span>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:24px;font-size:16px"><span>Sicherung</span><span style="color:var(--ac)">Öffnen ›</span></div>
    <div style="display:flex;justify-content:space-between;margin-top:24px;font-size:16px"><span>Datenschutz &amp; Bonerkennung</span><span style="color:var(--ac)">›</span></div>
    <div style="margin-top:30px;padding:18px;background:var(--card);border-radius:var(--radius)">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <span style="font:600 18px var(--font-head)">Monatsrest Premium</span>
        <span style="color:var(--ac);font-size:14px">Verwalten</span>
      </div>
      <div style="margin-top:9px;font-size:15px">Jahresabo · 29,99 €</div>
      <div style="margin-top:6px;color:var(--sub);font-size:14px">Nächste Verlängerung am 8.12.2027</div>
    </div>
    <div style="margin-top:21px;display:flex;justify-content:space-between;font-size:14px;color:var(--ac)">
      <span>Käufe wiederherstellen</span><span>Impressum</span>
    </div>
  </div>
</div>
```

### 7-b Datenhoheit: Statt eines kontozentrierten Profilbereichs stellt die Seite den Speicherort, die Datenmitnahme und den tatsächlichen Abostatus vor die allgemeinen Einstellungen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 24px 0">
    <div style="height:44px;display:flex;align-items:center;justify-content:space-between">
      <span style="color:var(--ac);font-size:16px">‹ Zurück</span>
      <span style="font:600 17px var(--font-head)">Profil</span>
      <span style="color:var(--ac);font-size:15px">Hilfe</span>
    </div>
    <div style="margin-top:27px;font:600 28px/1.19 var(--font-head);letter-spacing:-.7px">Dein Haushaltsbuch</div>
    <div style="font-size:15px;color:var(--sub);line-height:1.45;margin-top:10px">Deine Buchungen sind auf diesem iPhone gespeichert. Du brauchst kein App-Konto.</div>
    <div style="margin-top:24px;display:flex;gap:24px;align-items:center">
      <div style="display:flex;align-items:center;gap:9px;border-radius:var(--radius);padding:14px 17px;background:var(--tint);color:var(--ac);font-size:15px;font-weight:600">
        <svg width="20" height="22" viewBox="0 0 20 22"><path d="M10 14V1 M4 7L10 1L16 7 M2 11V20H18V11" style="fill:none;stroke:var(--ac);stroke-width:var(--rule)"/></svg>
        CSV exportieren
      </div>
      <span style="color:var(--ac);font-size:15px">Sicherung ›</span>
    </div>
    <div style="margin-top:24px;display:flex;justify-content:space-between;padding-bottom:22px;border-bottom:var(--rule) solid var(--line)">
      <span style="font-size:15px">Datenschutz und Bonverarbeitung</span>
      <span style="color:var(--ac)">›</span>
    </div>
    <div style="margin-top:24px;display:flex;justify-content:space-between;align-items:baseline">
      <span style="font:600 20px var(--font-head)">Dein Zeitraum</span>
      <span style="font-size:15px;color:var(--ac)">Ändern</span>
    </div>
    <div style="margin-top:13px;font:400 23px var(--font-num)">1. – 31. Dezember</div>
    <svg width="342" height="38" viewBox="0 0 342 38" style="display:block;margin-top:10px">
      <path d="M5 20H337 M5 11V29 M337 11V29 M82 15V25 M182 15V25 M260 15V25" style="fill:none;stroke:var(--line);stroke-width:var(--rule)"/>
      <path d="M5 20H149 M149 4V34 M155 4V15" style="fill:none;stroke:var(--ac);stroke-width:var(--rule)"/>
      <circle cx="149" cy="20" r="3.5" style="fill:var(--ac)"/>
    </svg>
    <div style="font-size:14px;color:var(--sub)">Monatsbeginn: 1. des Monats</div>
    <div style="display:flex;justify-content:space-between;margin-top:25px;font-size:16px">
      <span>Währung</span><span style="color:var(--ac)">Euro (€) ›</span>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:22px;font-size:16px">
      <span>Sprache</span><span style="color:var(--ac)">Deutsch ›</span>
    </div>
    <div style="margin-top:29px;padding-top:22px;border-top:var(--rule) solid var(--line)">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <span style="font:600 19px var(--font-head)">Dein Abo</span>
        <span style="font-size:15px;color:var(--ac)">Verwalten ›</span>
      </div>
      <div style="font-size:16px;margin-top:13px">Premium · 29,99 € pro Jahr</div>
      <div style="font-size:14px;color:var(--sub);margin-top:7px">Verlängerung am 8. Dezember 2027</div>
      <div style="font-size:14px;color:var(--ac);margin-top:18px">Käufe wiederherstellen</div>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:26px;font-size:14px;color:var(--sub)">
      <span>Impressum</span><span>Nutzungsbedingungen</span>
    </div>
  </div>
</div>
```

**Entscheidender Ehrlichkeitspunkt zum Profil:** Das Soll enthält einen Widerspruch zwischen „alles auf dem iPhone“ und der vorgesehenen Bonerkennung über einen Proxy. Falls Bild- oder Boninformationen zur Verarbeitung das Gerät verlassen, ist die uneingeschränkte Aussage „Alles bleibt auf dem iPhone“ nicht zulässig als sachliche Produktbeschreibung. Deshalb behaupten die Profilentwürfe nur lokale Speicherung der Buchungen und bieten einen eigenen Einstieg zur Bonverarbeitung.

Auch eine CSV-Datei ist nicht automatisch eine vollständige Sicherung. „Sicherung“ darf nur angeboten werden, wenn tatsächlich eine wiederherstellbare Sicherung verfügbar ist.

# 3. Empfehlung je Bildschirm nach A–F

## 3.1 Bewertungsmaßstab

Die Gewichte A–F sind im Auftrag vorgegeben, die **inhaltlichen Definitionen der Buchstaben fehlen** jedoch in beiden mitgelieferten Dateien. Ich erfinde deshalb keine angeblich verbindlichen internen Kriterien, sondern lege meine Bewertungsinterpretation offen.

| Kriterium | Gewicht | Meine verwendete Definition |
|---|---:|---|
| **A** | 25 % | Kernnutzen: Wie schnell versteht der Nutzer die wichtigste Information oder Aufgabe? |
| **B** | 20 % | Bedienung: Erreichbarkeit, Aufwand, Klarheit der Aktionen, Fehlervermeidung |
| **C** | 15 % | Lesbarkeit und Hierarchie: Typografie, Dichte, Kontrast, Zuordnung |
| **D** | 10 % | Markenwirkung: Wiedererkennbarkeit, bewusste gestalterische Details |
| **E** | 20 % | Eigenständigkeit: Abstand zur beschriebenen Marktführerstruktur und Vermeidung der verbotenen Gestaltungsmuster |
| **F** | 10 % | Robustheit: lange Übersetzungen, variable Beträge, Sonderfälle, Umsetzbarkeit |

Bewertung von 0 bis 10. Gesamtwert auf einer Skala von 0 bis 100:

`Gesamt = A × 2,5 + B × 2 + C × 1,5 + D × 1 + E × 2 + F × 1`

**[Einschätzung]** Alle Einzelbewertungen sind fachliche Entwurfsurteile, keine Messwerte. Die gewichteten Gesamtergebnisse sind aus diesen Urteilen berechnet.

## 3.2 Bewertungsmatrix aller 14 Varianten

| Bildschirm | Variante | A | B | C | D | E | F | Gesamt |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Monat | **1-a Tageslinie** | 10 | 9 | 9 | 10 | 10 | 8 | **94,5** |
| Monat | 1-b Restrechnung | 9 | 8 | 8 | 9 | 9 | 7 | 84,5 |
| Ausgabe | **2-a Betrag zuerst** | 10 | 9 | 9 | 8 | 9 | 8 | **90,5** |
| Ausgabe | 2-b Daumenablage | 9 | 9 | 8 | 9 | 10 | 7 | 88,5 |
| Bon | **3-a Prüfzeilen** | 10 | 9 | 9 | 8 | 10 | 9 | **93,5** |
| Bon | 3-b Prüffokus | 9 | 8 | 9 | 9 | 10 | 6 | 87,0 |
| Buchungen | **4-a Tagesjournal** | 10 | 9 | 10 | 7 | 8 | 9 | **90,0** |
| Buchungen | 4-b Datumsachse | 8 | 8 | 8 | 9 | 10 | 6 | 83,0 |
| Töpfe | **5-a Offene Töpfe** | 10 | 9 | 9 | 10 | 10 | 8 | **94,5** |
| Töpfe | 5-b Vergleichspunkte | 8 | 7 | 8 | 9 | 10 | 7 | 82,0 |
| Fix | 6-a Fälligkeitskalender | 9 | 8 | 8 | 9 | 10 | 7 | 86,5 |
| Fix | **6-b Terminspur** | 10 | 9 | 9 | 9 | 9 | 8 | **91,5** |
| Profil | **7-a Mein Monat** | 10 | 9 | 9 | 7 | 8 | 9 | **88,5** |
| Profil | 7-b Datenhoheit | 9 | 8 | 9 | 9 | 9 | 8 | 87,0 |

## 3.3 Entscheidung und Begründung nach A–F

### Bildschirm 1 – Monat: **1-a Tageslinie**

| Kriterium | Begründung |
|---|---|
| **A** | Die 846,90 € sind unübersehbar. Die unmittelbar folgende Tageszahl beantwortet die zweite Kernfrage ohne Interpretation. |
| **B** | Keine Auswahl eines Kontos, keine vorgeschaltete Analyse, kein notwendiges Öffnen einer Kachel. |
| **C** | Der Wechsel zwischen 62-px-Zahl, 25-px-Tageswert, Abschnittstiteln und Buchungszeilen schafft eine eindeutige Hierarchie. |
| **D** | Die offene Tagesmarke und der durchgehende 31-Tage-Streifen ergeben zwei wiederkehrende, produktspezifische Markenzeichen. |
| **E** | Restbetrag statt Kontostand, Tagesverteilung statt Kreisdiagramm, offene Listen statt Dashboardkacheln. |
| **F** | Die Zahl benötigt bei fünfstelligen Beträgen eine adaptive Schriftgröße. Der Tagesstreifen muss sich auf abweichende Monatslängen einstellen. |

**Strenge Kritik an 1-b:** Die Restrechnung ist fachlich gut, aber als täglicher Start zu erklärungsbedürftig. Die Menschen werden nicht jeden Morgen nachrechnen wollen, wie die App zu ihrer Zahl kommt.

**Übernehmen:** Die Restrechnung aus 1-b als Detailansicht beim Antippen der Monatsrest-Zahl.

**Nicht übernehmen:** Eine dekorative Zukunftskurve, die eine Genauigkeit vortäuscht, welche ohne vollständige Erfassung der Ausgaben nicht besteht.

---

### Bildschirm 2 – Ausgabe: **2-a Betrag zuerst**

| Kriterium | Begründung |
|---|---|
| **A** | Die aktive Betragseingabe ist vom ersten Blick an offensichtlich. |
| **B** | Die Kategorie ist unmittelbar oberhalb des Zahlenfelds erreichbar und speichert ohne weiteren Bestätigungsschritt. |
| **C** | Betrag, optionale Angaben und Abschlussaktion bleiben räumlich getrennt. |
| **D** | Die übergroße, leichte Betragszahl setzt die Typografie des Starts fort. |
| **E** | Der Aufbau ist eine direkte Eingabefläche und keine nachgebildete Kontobuchungsmaske. |
| **F** | Persönliche Kategorien können in die Zeile nachrücken. Eine lange Kategorie benötigt einen flexiblen Umbruch oder eine Auswahlliste. |

**Strenge Kritik an 2-b:** Der Kategoriebereich ist ergonomisch interessant, verschiebt aber das Zahlenfeld ungewöhnlich weit nach oben. Die große vorgewählte Kategorie könnte zudem wie ein gewöhnlicher Speichern-Knopf wahrgenommen werden.

**Verbindliche Produktentscheidung:** Nach dem Speichern muss eine gut erreichbare Aktion „Rückgängig“ erscheinen. Sofortspeicherung ohne einfache Korrektur ist bei einer Finanz-App eine unnötige Fehlerquelle.

**Zusätzlicher Widerspruch:** Wenn das mittlere Plus zunächst ein Auswahlmenü mit drei Optionen öffnet, kostet die manuelle Ausgabe einen zusätzlichen Bedienungsschritt. Der Ablauf muss gegen das versprochene Ziel geprüft werden. Die Oberfläche allein löst diesen Widerspruch nicht.

---

### Bildschirm 3 – Bon: **3-a Prüfzeilen**

| Kriterium | Begründung |
|---|---|
| **A** | Gesamtsumme und Händler lassen sich sofort prüfen. Der Status „Noch nicht gebucht“ beseitigt Zweifel. |
| **B** | Einzelne Angaben sind direkt änderbar. Der Abschluss nennt den zu buchenden Betrag ausdrücklich. |
| **C** | Die wichtigste Zahl ist groß; Einzelposten folgen in einer ruhigen, gut vergleichbaren Liste. |
| **D** | Der selbst gezeichnete Erkennungsrahmen und die offenen Prüfreihen passen zum restlichen System. |
| **E** | Erkennung, Prüfung und Freigabe eines Bons sind ein eigenständiger Vorgang ohne Entsprechung in der beschriebenen Kontodashboard-Struktur. |
| **F** | Funktioniert auch dann, wenn das Erkennungsmodell keine zuverlässigen Unsicherheitsinformationen liefert. |

**Strenge Kritik an 3-b:** Die Variante wäre gut, wenn die Erkennungsqualität technisch nachweisbar je Feld bewertet werden kann. Ohne diese Grundlage ist sie ein Gestaltungsvorschlag für eine Funktion, die möglicherweise gar nicht existiert.

**Verbindliche Fehlerzustände für die Umsetzung:**

- Betrag nicht erkannt: kein aktiver Buchungsknopf, bevor ein gültiger Betrag eingegeben wurde.
- Postensumme weicht ab: beide Summen neutral anzeigen, keine stillschweigende Korrektur.
- Bon möglicherweise bereits erfasst: Hinweis mit Vergleich der vorhandenen Buchung.
- Unlesbares Foto: „Neues Foto“ und „Betrag selbst eingeben“ anbieten.
- Lange Bons: Posten einklappbar und scrollbar; Bestätigung erreichbar halten.
- Posten nicht im Tarif enthalten: Die notwendige Prüfung von Summe, Geschäft und Datum darf dadurch nicht blockiert werden.

Diese Seite ist zusammen mit dem Startbildschirm die wichtigste produktseitige Differenzierung.

---

### Bildschirm 4 – Buchungen: **4-a Tagesjournal**

| Kriterium | Begründung |
|---|---|
| **A** | Händler, Betrag und Tag werden ohne Interpretationsaufwand erfasst. |
| **B** | Breites Suchfeld, sichtbarer Filter und vollständige Buchungszeilen erleichtern das Wiederfinden. |
| **C** | Die gesamte Breite steht für die wesentlichen Informationen zur Verfügung. |
| **D** | Weniger charakteristisch als 4-b, aber bewusst zurückhaltend. |
| **E** | Tagesausgaben, Bonstatus und Kategorien ersetzen Kontogruppierung, Händlerlogos und Bankbezug. |
| **F** | Lange Geschäftsnamen, größere Zahlen und Übersetzungen lassen sich deutlich besser unterbringen. |

**Strenge Kritik an 4-b:** Die Datumsachse sieht eigenständiger aus, kostet aber dauerhaft 53 Pixel horizontale Nutzfläche – gerade dort, wo längere deutsche und fremdsprachige Bezeichnungen Platz benötigen.

**Bewusste Entscheidung:** Diese Seite soll zuverlässig und unspektakulär sein. Eine Buchungsliste muss nicht auf Kosten der Lesbarkeit originell wirken.

Die Suchfunktion muss auch Beträge in lokaler Schreibweise, Geschäft, Notiz und Kategorie unterstützen. Eine Volltextsuche über Bonposten wäre erst dann zu versprechen, wenn diese tatsächlich gespeichert und durchsuchbar sind.

---

### Bildschirm 5 – Töpfe: **5-a Offene Töpfe**

| Kriterium | Begründung |
|---|---|
| **A** | „151,60 € frei“ ist unmittelbar handlungsrelevant. Ein Prozentwert allein wäre schwächer. |
| **B** | Jeder Topf ist als zusammenhängende Zeile auswählbar; das Anlegen ist oben erreichbar. |
| **C** | Erkennbarer Zusammenhang zwischen Kategorie, verfügbarem Betrag, Verbrauch und zeitgleichem Vormonatswert. |
| **D** | Die feinen offenen Füllstände sind ein drittes eigenständiges Markenmotiv neben Tagesmarke und Monatsstreifen. |
| **E** | Kein Kreisdiagramm, keine Standard-Budgetbalken und kein gleichförmiges Kartenraster. |
| **F** | Der Füllstand ist auch für unterschiedliche Kategorien wiederverwendbar. Überschreitungen benötigen einen gesonderten Zustand. |

**Strenge Kritik an 5-b:** Das Vergleichsdiagramm ist analytisch besser, aber als primäre Budgetansicht zu anspruchsvoll. Zwei Punkte und eine Verbindungslinie sind erklärungsbedürftiger als „11,10 € frei“.

**Übernehmen:** Vergleichspunkte aus 5-b als optionale zweite Ansicht „Vergleichen“.

**Wichtige mathematische Regel:** Töpfe sind eine Aufteilung des verfügbaren Geldes. Die Topflimits dürfen nicht zusätzlich als Ausgaben vom Monatsrest abgezogen werden.

Bei Überschreitung zeigt ein Topf beispielsweise:

> **23,40 € über dem Limit**  
> 173,40 € von 150,00 € ausgegeben

Der Füllstand darf dabei nicht über die gesamte Benutzeroberfläche hinauswachsen. Die Zahl muss die Überschreitung vollständig erklären.

---

### Bildschirm 6 – Fix: **6-b Terminspur**

| Kriterium | Begründung |
|---|---|
| **A** | Die Seite beantwortet unmittelbar, wie viel gebunden ist, welche Kündigungsfrist ansteht und wann die nächste Zahlung fällig wird. |
| **B** | Zahlungen werden chronologisch gelesen. Der nächste relevante Kündigungstermin ist separat erreichbar. |
| **C** | Weniger kleine Ziffern und mehr Platz für Vertragsinformationen als in der Kalenderansicht. |
| **D** | Die feine Terminspur setzt das Zeitmotiv der Startseite in einer anderen Richtung fort. |
| **E** | Zahlungsagenda und Kündigungsfrist bilden zwei getrennte Informationsebenen statt einer gewöhnlichen Vertragsliste. |
| **F** | Quartals- und Jahreszahlungen lassen sich in dieselbe Terminfolge einordnen. Viele Verträge erfordern Filter und eine längere Liste. |

**Strenge Kritik an 6-a:** Der Kalender ist optisch überzeugend, aber bei vier bis acht Fixkostenterminen pro Monat enthält er viele informationsarme Tage. Ein erheblicher Teil der ersten Ansicht wird verwendet, um zu zeigen, dass an den meisten Tagen nichts passiert.

**Übernehmen:** Kalender als umschaltbare Zweitansicht, nicht als primäre Fixkostenseite.

**Fachlich zwingende Unterscheidung:**

| Darstellung | Bedeutung |
|---|---|
| Diesen Monat fällig | Tatsächliche Zahlungsverpflichtungen innerhalb der gewählten Periode |
| Durchschnitt pro Monat | Auf zwölf Monate umgelegte regelmäßige Kosten |
| Pro Jahr | Summe der vorgesehenen jährlichen Verpflichtungen |
| Noch fällig | Der Teil der aktuellen Periode, dessen Zahlungstermin noch bevorsteht |

Bei einer jährlich fälligen Versicherung sind diese Werte nicht identisch. Eine pauschale Division durch zwölf reicht für die Berechnung des tatsächlichen Monatsrests nicht aus, sofern kein ausdrücklich definiertes Rücklagensystem existiert.

---

### Bildschirm 7 – Profil: **7-a Mein Monat**

| Kriterium | Begründung |
|---|---|
| **A** | Die Einstellungen, die den Monatsrest unmittelbar beeinflussen, stehen vor administrativen Funktionen. |
| **B** | Monatsbeginn, Währung, Sprache, Export und Abo sind direkt auffindbar. |
| **C** | Wenige Ebenen, klare Zuordnung der aktuellen Werte, keine dekorativen Kontosymbole. |
| **D** | Die Seite nimmt die Marke bewusst zurück. Die App muss sich nicht in jedem Einstellungsmenü erneut erklären. |
| **E** | Das Profil verwaltet das persönliche Haushaltsbuch statt Bankkonten oder Vermittlungsangebote. |
| **F** | Einfache Zeilengruppen sind für mehrere Sprachen und zusätzliche Einstellungen belastbarer. |

**Strenge Kritik an 7-b:** Der Zeitstrahl im Profil ist konsistent gestaltet, liefert dort aber zu wenig zusätzliche Information. Der Platz ist besser für den tatsächlichen Monatsbeginn, die Datensicherung und verständliche Aboangaben eingesetzt.

**Nicht verhandelbar bei der Umsetzung:**

- Aktueller Abostatus, Preis und Verlängerungsinformation stammen aus den tatsächlichen Kaufdaten.
- „Verwalten“ darf nicht auf eine weitere Verkaufsseite führen.
- „Käufe wiederherstellen“ bleibt sichtbar erreichbar.
- Der kostenlose und der zahlende Zustand erhalten jeweils zutreffende Texte.
- Eine Änderung der Währung darf historische Beträge nicht unbemerkt wirtschaftlich umdeuten.
- Die Bonverarbeitung beschreibt den realen Datenfluss.

**[Gedächtnis]** Für die konkrete App-Store-Einreichung sind insbesondere Apples aktuelle Vorgaben zu Abonnements, wiederherstellbaren Käufen und Datenschutz nochmals am Original zu prüfen. Die bloße Existenz einer Profilzeile erfüllt nicht automatisch alle Anforderungen.

## 3.4 Prüfung der Eigenständigkeit

Die folgende Tabelle bezieht sich auf die sieben empfohlenen Varianten. Sie nennt je Bildschirm mindestens drei bewusst anders ausgearbeitete Aufbaupunkte.

**[Einschätzung]** Bei Funktionen, für die keine entsprechende Finanzguru-Ansicht beschrieben ist, handelt es sich um eine eigenständige Konzeption, nicht um einen nachgewiesenen visuellen Vergleich mit einer tatsächlich geöffneten Konkurrenzansicht.

| Gewinner | Hauptelement | Anordnung / Aufteilung | Diagrammart | Hauptaktion | Gruppierung |
|---|---|---|---|---|---|
| **1-a** | Monatsrest und Tagesbetrag | Freie Zahlenfläche über zwei Listen | 31-teiliger Tagesstreifen | Zentrale Erfassung statt bankbezogener Aktion | Fixkosten und letzte eigene Buchungen |
| **2-a** | Aktiver Betrag | Oben Betrag, mittig optionale Angaben, unten Zahlenfeld | Nicht erforderlich | Kategorie speichert direkt | Eingabe statt Bankdaten |
| **3-a** | Zu bestätigende Bonsumme | Prüfreihen und Einzelposten | Rechnerischer Postenabgleich | Betragsbezogene Freigabe unten | Erkanntes und noch nicht Gebuchtes |
| **4-a** | Tagesjournal | Breite Suche vor offener Liste | Nicht erforderlich | Suche und Filter über der Liste | Kalendertage mit Tagessumme und Bonstatus |
| **5-a** | Verbleibender Betrag je Topf | Schmale Füllstände neben Textinformationen | Offener vertikaler Füllstand | Topf direkt anlegen | Kategorie mit zeitgleichem Vormonatsvergleich |
| **6-b** | Nächster Handlungstermin | Kündigungsfrist vor Zahlungsagenda | Vertikale Terminspur | Manueller Neueintrag | Fristen getrennt von Zahlungen |
| **7-a** | Berechnungsgrundlagen | Persönlicher Monat vor Daten und Abo | Nicht erforderlich | Direkter CSV-Export | Haushaltsbuch statt Kontoverwaltung |

Die beiden verpflichtenden Start-Markenzeichen sind eindeutig festgelegt:

1. **Tagesmarke:** die offene Doppelmarkierung neben dem täglichen Spielraum, wiederkehrend an der heutigen Position des Zeitverlaufs.
2. **Monatsstreifen:** die vollständige Budgetperiode mit echten Tagesausgaben und zurückhaltenden Markierungen der verbleibenden Tage.

Zusätzliche sichtbare Unterscheidungsmerkmale sind Irisviolett statt Petrol, Manrope-Zahlen statt banktypischer Dashboardtypografie, offene Weißflächen statt Kartenraster und vertikale Topf-Füllstände statt Fortschrittsbalken.

Eine Garantie, Apples Prüfung nach Richtlinie 4.3 zu bestehen, wäre daraus nicht ableitbar. **[Gedächtnis]** Die Anzahl abweichender Gestaltungselemente ist kein mir bekannter verbindlicher Apple-Schwellenwert. Die 3-von-6- und 4-von-6-Regeln sind hier interne Qualitätsanforderungen.

## 3.5 Endgültige Bauempfehlung

| Bildschirm | Bauen | Aus der Alternative übernehmen |
|---|---|---|
| 1 Monat | **1-a Tageslinie** | Restrechnung als aufrufbare Detailansicht |
| 2 Ausgabe | **2-a Betrag zuerst** | Gute Daumenerreichbarkeit und direkte Kategoriewahl |
| 3 Bon | **3-a Prüfzeilen** | Unsichere Felder hervorheben, sofern technisch begründet |
| 4 Buchungen | **4-a Tagesjournal** | Optionales Springen zu einem Datum |
| 5 Töpfe | **5-a Offene Töpfe** | Vergleichspunkte als zusätzliche Auswertung |
| 6 Fix | **6-b Terminspur** | Kalender als alternative Darstellung |
| 7 Profil | **7-a Mein Monat** | Kurze, zutreffende Erklärung zur Datenspeicherung |

**Grundstil: Tagspur.**

### Freigabebedingungen vor der tatsächlichen Umsetzung

Die Gestaltung würde ich als Richtung freigeben, aber nicht ungeprüft als fertige Produktionsoberfläche. Folgende Fälle müssen noch real dargestellt und getestet werden:

| Prüffall | Erwartung |
|---|---|
| Monatsrest −327,80 € | „Es fehlen 327,80 €“ statt eines irreführenden negativen Tagesbudgets |
| Monatsrest 0,00 € | Verständlicher neutraler Zustand, keine künstlich positive Botschaft |
| Monatsrest 12.846,90 € | Keine abgeschnittenen Beträge oder Währungszeichen |
| Monatsbeginn am 25. | Durchgehende Periode über zwei Kalendermonate |
| Letzter Tag der Periode | Kein Rechenfehler durch null verbleibende Tage |
| 35 Bonposten | Scrollbare Prüfung mit erreichbarer Bestätigung |
| 18 Töpfe | Lesbare Liste, Filter und sinnvolle Sortierung |
| 40 Fixkosten | Terminspur bleibt navigierbar |
| Große Systemschrift | Kein Überdecken von Beträgen, Aktionen oder Menüeinträgen |
| Acht Sprachen | Tatsächliche Übersetzungstests statt bloß reservierter Leerflächen |
| Ausfall der Bonerkennung | Manuelle Eingabe bleibt vollständig verfügbar |
| Keine Internetverbindung | Handbuchungen, Monatsrechnung und lokale Auswertung funktionieren |
| Gratis- und Premiumzustand | Unterschiedliche, ehrliche Funktions- und Aboangaben |

**Mein abschließendes Urteil:** Die stärkste Lösung ist keine abgespeckte Finanzguru-Oberfläche. Monatsrest sollte als **tägliche Antwort auf eine persönliche Geldfrage** gestaltet werden. Der Nutzer öffnet die App, sieht 846,90 € und unmittelbar darunter 47,05 € pro Tag. Er versteht, dass seine Fixkosten bereits berücksichtigt sind. Alles Weitere ordnet sich dieser Information unter.

Genau diese Konzentration ist die eigentliche Chance der App – nicht eine größere Zahl an Diagrammen, Vertragsfunktionen oder Premium-Extras.
