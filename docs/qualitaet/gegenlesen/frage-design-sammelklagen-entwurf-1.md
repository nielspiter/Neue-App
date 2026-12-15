# Gegenlesen: frage-design-sammelklagen-entwurf-1

Stand: 2026-12-15 01:13 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-sammelklagen-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-sammelklagen-soll.md · geschätzte Kosten: 1.05 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil

### Restitu – Rückspur

**Inspiration:** Die Übersicht eines modernen Bankkontos trifft auf die Verlässlichkeit einer Sendungsverfolgung: Man erkennt sofort, wo ein Vorgang steht, was als Nächstes passiert und welches Geld tatsächlich angekommen ist.

**Kennzeichnung meiner Aussagen:**

- **[V] Vorgabe:** Aus dem Auftrag übernommen, nicht unabhängig überprüft.
- **[S] Sicher:** Rechnerisch nachvollziehbar oder unmittelbar aus dem vorliegenden Material ableitbar.
- **[G] Gedächtniswissen:** Fachwissen ohne aktuelle Prüfung der Originalquelle.
- **[E] Einschätzung:** Meine Produkt-, Gestaltungs- oder Wachstumsempfehlung. Keine erhobenen Nutzerdaten.

**[E] Gestaltungsentscheidung:** Restitu soll wie ein Werkzeug aussehen, dem man seine Unterlagen anvertraut. Nicht wie ein Anbieter, der an deren Verwertung verdient. Deshalb Kobaltblau, keine Firmenlogos, keine Geldschein-Symbolik, keine künstliche Dringlichkeit.

| Element | Festlegung |
|---|---|
| Markenname | Restitu |
| Stilname | Rückspur |
| Schriftpaar, Google Fonts | Inter Regular + Inter SemiBold |
| Zahlen | Inter Regular, tabellarische Ziffern |
| Hintergrund | Kühles, beinahe weißes Grau |
| Akzent | Kobaltblau |
| Karten | Weiß, 20 px Radius, feine Kontur, kein Schatten |
| Hauptaktion | Kobaltblaue Pille, mindestens 52 px hoch |
| Markenzeichen 1 | **Rückspur:** feine Linie mit Richtungswechsel – vom Beleg über den nächsten Schritt zur Erstattung |
| Markenzeichen 2 | **Rückhol-Bilanz:** maßstäbliche horizontale Betragslinien statt Kreisdiagramm |

Ich verwende bewusst zwei Schnitte derselben Schriftfamilie. Eine zweite dekorative Google-Fonts-Familie wäre mit der engeren Vorgabe „SF Pro oder Inter“ nicht sauber vereinbar.

```css
:root {
  --bg: #FAFAFB;
  --fg: #151922;
  --mute: #6B7280;
  --ac: #174CCB;
  --ac2: #EAF0FF;
  --card: #FFFFFF;
  --line: #ECEDF0;
  --radius: 20px;
  --font: "Inter", -apple-system, sans-serif;
  --font-head: "Inter", -apple-system, sans-serif;
  --ok: #137448;
  --warn: #946000;
  --bad: #B42332;
}
```

`--ac2` ist die helle Abstufung desselben Kobaltblaus, keine zweite Akzentfarbe. Die drei Ampelfarben bleiben ausschließlich der fachlichen Ergebniseinstufung vorbehalten. Eine heute endende Frist ist beispielsweise **nicht rot**.

### Vier notwendige Korrekturen am Vorschlag

| Punkt | Meine Entscheidung für die Entwürfe |
|---|---|
| **[S] Widerspruch beim Gratisumfang** | Der neuere Auftrag gewinnt: Prüfen und ein aktiver Fall gratis. Keine versteckte Begrenzung auf drei Fotos. Plus verkauft fortlaufende Verwaltung mehrerer Fälle, Erinnerungen und PDF-Export. |
| **[G] Fluganspruch** | Drei Stunden allein garantieren keine Zahlung. Entscheidend sind unter anderem Ankunftsverspätung, Anwendungsbereich und mögliche außergewöhnliche Umstände. „Sicherheit hoch“ darf sich nicht unbesehen auf die Auszahlung beziehen. |
| **[G] Fristen und Schlichtung** | Ein selbst gesetztes Antwortdatum ist nicht automatisch eine gesetzliche Ausschlussfrist. Auch ist nicht jede unbeantwortete Forderung sofort schlichtungsreif. Die frühere söp firmiert meines Wissens inzwischen als Schlichtungsstelle Reise & Verkehr. Vor Veröffentlichung aktuell prüfen. |
| **[S] Angebliche Provisionsersparnis** | Die Behauptung „Sie hätten 126 € abgegeben“ ist ohne konkretes Vergleichsangebot unbelegt. Bei angenommenen 30 % wären es rechnerisch 126,74 €. Ich zeige stattdessen ausschließlich die eigene Provision: 0 €. |

**[E] Wichtig:** Die im Auftrag verlangte Abgrenzung erreiche ich über Informationsarchitektur und Bedienfolge, nicht über dekorative Eigenheiten. Der ältere Aktenstapel- und Stempelvorschlag entfällt vollständig.

---

## 2. Zwölf Bildschirmvarianten

**Darstellungsrahmen:** Die zwölf Blöcke verwenden die CSS-Variablen aus Abschnitt 1 und benötigen keine weiteren eigenen CSS-Klassen. Es sind statische Entwürfe, keine funktionierenden Formulare. Die Menüleiste ist jeweils Bestandteil des Bildschirms.

**[V] Beispieldaten:** Simulierter Heute-Stand ist der 14.12.2026 entsprechend dem Auftrag. Die Verfahren, Gerichte, Beträge und Termine sind keine von mir verifizierten Live-Registerdaten. Wo entscheidende amtliche Angaben fehlen, erfinde ich sie nicht.

### 1-a Heute zuerst: Statt einer Liste verfügbarer Geldforderungen steht genau eine anstehende Handlung im Mittelpunkt.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="position:absolute;inset:48px 20px 100px;display:flex;flex-direction:column;font-size:15px;line-height:1.45">
    <header style="display:flex;align-items:center;justify-content:space-between">
      <div style="display:flex;align-items:center;gap:9px;font:600 21px var(--font-head)">
        <svg width="29" height="29" viewBox="0 0 32 32" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="color:var(--ac)"><path d="M6 6h12a9 9 0 0 1 0 18H6m6-6-6 6 6 6"/><circle cx="6" cy="6" r="2"/></svg>
        Restitu
      </div>
      <span style="font-size:13px;color:var(--mute)">Mo., 14. Dezember</span>
    </header>
    <h1 style="font:600 32px var(--font-head);margin:28px 0 20px">Ihre Fristen</h1>
    <section style="background:var(--card);border:1px solid var(--line);border-radius:var(--radius);padding:22px">
      <div style="display:flex;align-items:center;justify-content:space-between;color:var(--ac)">
        <span style="font-size:14px;font-weight:600">Antwort erwartet</span>
        <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><circle cx="12" cy="12" r="9"/><path d="M12 6v6l4 2"/></svg>
      </div>
      <div style="font:400 52px/1.2 var(--font-head);letter-spacing:-2px;margin:10px 0 16px">Heute</div>
      <div style="font:600 18px var(--font-head)">LH 1172 · Frankfurt → Lissabon</div>
      <div style="margin-top:7px;color:var(--mute)">400 € angefordert · 14.11. versandt</div>
      <div style="height:1px;background:var(--line);margin:20px 0"></div>
      <div style="font-weight:600">Hat die Fluggesellschaft geantwortet?</div>
      <div style="margin-top:8px;color:var(--mute);font-size:14px">Ihre erste Antwortfrist endet heute. Es ist keine gesetzliche Ausschlussfrist.</div>
    </section>
    <div style="margin:24px 0 12px;font:600 17px var(--font-head)">Zuletzt erledigt</div>
    <div style="display:flex;align-items:center;gap:14px;padding:16px;background:var(--card);border:1px solid var(--line);border-radius:var(--radius)">
      <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" style="color:var(--ac)"><circle cx="12" cy="12" r="9"/><path d="m7 12 3 3 7-7"/></svg>
      <div style="flex:1"><b>ICE 597</b><div style="color:var(--mute);font-size:13px;margin-top:3px">Zahlung eingetragen</div></div>
      <span style="font-size:19px">22,48 €</span>
    </div>
    <div style="margin-top:auto">
      <button style="width:100%;height:56px;border:0;border-radius:calc(var(--radius) * 2);background:var(--ac);color:var(--card);font:600 16px var(--font)">Antwortstatus eintragen</button>
      <div style="text-align:center;color:var(--mute);font-size:12px;margin-top:12px">BfJ-Anmeldung kostenlos · Keine Rechtsberatung</div>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;padding:10px 15px 24px;background:var(--card);border-top:1px solid var(--line);color:var(--mute);font:500 12px/20px var(--font)">
    <svg width="360" height="24" viewBox="0 0 360 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" style="position:absolute;top:10px;left:15px;pointer-events:none"><g style="color:var(--ac)"><circle cx="36" cy="12" r="9"/><path d="M36 6v6l4 2"/></g><path d="M99 9V4h5m8 0h5v5m0 6v5h-5m-8 0h-5v-5m0-3h18M170 9l10-6 10 6zM173 12v6m7-6v6m7-6v6m-17 3h20M242 6h8l3 3h9v11h-20zM315 21q9-12 18 0"/><circle cx="324" cy="8" r="4"/></svg>
    <a style="padding-top:28px;color:var(--ac);font-weight:600">Fristen</a><a style="padding-top:28px">Prüfen</a><a style="padding-top:28px">Verfahren</a><a style="padding-top:28px">Akten</a><a style="padding-top:28px">Ich</a>
  </nav>
</div>
```

### 1-b Fristenpfad: Statt eines Angebotskatalogs zeigt eine vertikale Rückspur den bisherigen und den noch offenen Verfahrensweg.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="position:absolute;inset:48px 20px 100px;display:flex;flex-direction:column;font-size:15px;line-height:1.45">
    <header style="display:flex;justify-content:space-between;align-items:center">
      <span style="font:600 22px var(--font-head)">Restitu</span>
      <span style="color:var(--mute);font-size:14px">14.12.2026</span>
    </header>
    <h1 style="font:600 32px var(--font-head);margin:28px 0 6px">Was steht an?</h1>
    <div style="color:var(--mute);margin-bottom:24px">Ein offener Vorgang</div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:20px">
      <div><div style="font:600 20px var(--font-head)">LH 1172</div><div style="font-size:14px;color:var(--mute);margin-top:4px">Frankfurt → Lissabon</div></div>
      <div style="text-align:right"><div style="font-size:28px">400 €</div><div style="font-size:13px;color:var(--mute)">angefordert</div></div>
    </div>
    <section style="position:relative;padding:20px;background:var(--card);border:1px solid var(--line);border-radius:var(--radius)">
      <svg width="24" height="238" viewBox="0 0 24 238" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" style="position:absolute;left:18px;top:24px;color:var(--ac)">
        <path d="M12 20v65"/><path d="M12 109v94" stroke-dasharray="4 6" style="color:var(--mute)"/>
        <circle cx="12" cy="10" r="9"/><path d="m8 10 3 3 5-6"/>
        <circle cx="12" cy="97" r="10"/><circle cx="12" cy="97" r="4" fill="currentColor"/>
        <circle cx="12" cy="215" r="8" style="color:var(--mute)"/>
      </svg>
      <div style="margin-left:36px;height:87px">
        <div style="font-size:13px;color:var(--mute)">14. November</div>
        <div style="font-weight:600;margin-top:5px">Anschreiben versandt</div>
      </div>
      <div style="margin-left:36px;min-height:118px">
        <div style="font-size:14px;color:var(--ac);font-weight:600">Heute · 14. Dezember</div>
        <div style="font:600 19px var(--font-head);margin:5px 0">Antwort prüfen</div>
        <div style="font-size:14px;color:var(--mute)">Keine Antwort? Dann eine Erinnerung vorbereiten.</div>
      </div>
      <div style="margin-left:36px">
        <div style="font-size:13px;color:var(--mute)">Danach</div>
        <div style="font-weight:600;margin-top:4px">Schlichtung prüfen</div>
        <div style="font-size:14px;color:var(--mute);margin-top:5px">Sobald die Voraussetzungen erfüllt sind.</div>
      </div>
    </section>
    <div style="font-size:13px;color:var(--mute);margin:16px 4px">Die Antwortfrist haben Sie selbst gesetzt. Sie ist keine gesetzliche Ausschlussfrist.</div>
    <div style="margin-top:auto">
      <button style="width:100%;height:56px;background:var(--ac);color:var(--card);border:0;border-radius:calc(var(--radius) * 2);font:600 16px var(--font)">Flugakte öffnen</button>
      <div style="font-size:12px;color:var(--mute);text-align:center;margin-top:12px">BfJ-Anmeldung kostenlos · Keine Rechtsberatung</div>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;padding:10px 15px 24px;background:var(--card);border-top:1px solid var(--line);color:var(--mute);font:500 12px/20px var(--font)">
    <svg width="360" height="24" viewBox="0 0 360 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" style="position:absolute;left:15px;top:10px;pointer-events:none"><g style="color:var(--ac)"><circle cx="36" cy="12" r="9"/><path d="M36 6v6l4 2"/></g><path d="M99 9V4h5m8 0h5v5m0 6v5h-5m-8 0h-5v-5m0-3h18M170 9l10-6 10 6zM173 12v6m7-6v6m7-6v6m-17 3h20M242 6h8l3 3h9v11h-20zM315 21q9-12 18 0"/><circle cx="324" cy="8" r="4"/></svg>
    <a style="padding-top:28px;color:var(--ac);font-weight:600">Fristen</a><a style="padding-top:28px">Prüfen</a><a style="padding-top:28px">Verfahren</a><a style="padding-top:28px">Akten</a><a style="padding-top:28px">Ich</a>
  </nav>
</div>
```

### 2-a Ergebnis mit Begründung: Statt eines maximalen Werbebetrags erhält der Nutzer eine bedingte Berechnung inklusive überprüfbarer Eingabedaten.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="position:absolute;inset:48px 20px 100px;display:flex;flex-direction:column;font-size:15px;line-height:1.4">
    <header style="display:flex;align-items:center;justify-content:space-between;min-height:44px">
      <a style="display:flex;align-items:center;gap:6px;color:var(--ac);min-height:44px"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="m15 5-7 7 7 7"/></svg>Prüfen</a>
      <span style="color:var(--mute);font-size:13px">Aus Bordkarte</span>
    </header>
    <div style="margin-top:16px;font:600 21px var(--font-head)">LH 1172 · 08.11.</div>
    <div style="color:var(--mute);margin-top:5px">Frankfurt → Lissabon</div>
    <div style="margin:24px 0 4px;font:400 56px/1.1 var(--font-head);letter-spacing:-2px;font-variant-numeric:tabular-nums">400 €</div>
    <div style="display:flex;align-items:center;gap:8px;color:var(--ok);font-weight:600">
      <svg width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><circle cx="12" cy="12" r="9"/><path d="m7 12 3 3 7-7"/></svg>
      Kommt in Frage
    </div>
    <div style="font-size:14px;color:var(--mute);margin:8px 0 20px">Mögliche Zahlung: 0–400 €</div>
    <section style="background:var(--card);border:1px solid var(--line);border-radius:var(--radius);padding:4px 18px">
      <div style="display:flex;align-items:center;justify-content:space-between;min-height:52px;border-bottom:1px solid var(--line)"><span>Flugstrecke</span><b>1.880 km</b></div>
      <div style="display:flex;align-items:center;justify-content:space-between;min-height:52px;border-bottom:1px solid var(--line)"><span>Spätere Ankunft</span><b>3 h 40 min</b></div>
      <div style="display:flex;align-items:center;justify-content:space-between;min-height:52px"><span>Sicherheit des Satzes</span><b>Hoch</b></div>
    </section>
    <div style="margin:18px 2px 8px;font-weight:600">Was noch offen ist</div>
    <div style="font-size:14px;line-height:1.45">Außergewöhnliche Umstände können den Anspruch ausschließen. Bitte prüfen Sie auch Ihre tatsächliche Ankunftszeit.</div>
    <div style="margin-top:12px;color:var(--mute);font-size:12px;line-height:1.5">Quelle: Art. 5 und 7 VO (EG) 261/2004<br>EuGH, C-402/07 und C-432/07</div>
    <a style="display:flex;align-items:center;min-height:44px;color:var(--ac);font-size:14px">Ohne Foto: Flug-/Zugnummer und Datum</a>
    <div style="margin-top:auto">
      <button style="width:100%;height:56px;border:0;border-radius:calc(var(--radius) * 2);background:var(--ac);color:var(--card);font:600 16px var(--font)">Anschreiben vorbereiten</button>
      <div style="text-align:center;font-size:12px;color:var(--mute);margin-top:12px">BfJ-Anmeldung kostenlos · Keine Rechtsberatung</div>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;padding:10px 15px 24px;background:var(--card);border-top:1px solid var(--line);color:var(--mute);font:500 12px/20px var(--font)">
    <svg width="360" height="24" viewBox="0 0 360 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" style="position:absolute;left:15px;top:10px;pointer-events:none"><circle cx="36" cy="12" r="9"/><path d="M36 6v6l4 2"/><path style="color:var(--ac)" d="M99 9V4h5m8 0h5v5m0 6v5h-5m-8 0h-5v-5m0-3h18"/><path d="M170 9l10-6 10 6zM173 12v6m7-6v6m7-6v6m-17 3h20M242 6h8l3 3h9v11h-20zM315 21q9-12 18 0"/><circle cx="324" cy="8" r="4"/></svg>
    <a style="padding-top:28px">Fristen</a><a style="padding-top:28px;color:var(--ac);font-weight:600">Prüfen</a><a style="padding-top:28px">Verfahren</a><a style="padding-top:28px">Akten</a><a style="padding-top:28px">Ich</a>
  </nav>
</div>
```

### 2-b Prüfrechnung: Statt eines vorangestellten Geldversprechens macht eine grafische Schwellenprüfung die Herleitung des Ergebnisses sichtbar.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="position:absolute;inset:48px 20px 100px;display:flex;flex-direction:column;font-size:15px;line-height:1.4">
    <header style="display:flex;align-items:center;justify-content:space-between">
      <div style="font:600 29px var(--font-head)">Ihre Prüfung</div>
      <a style="color:var(--ac);font-size:14px;line-height:44px">Daten ändern</a>
    </header>
    <section style="margin:20px 0;background:var(--card);border:1px solid var(--line);border-radius:var(--radius);padding:20px">
      <div style="display:flex;align-items:center;justify-content:space-between">
        <div style="font:600 28px var(--font-head)">FRA</div>
        <svg width="130" height="26" viewBox="0 0 130 26" fill="none" stroke="currentColor" stroke-width="1.6" style="color:var(--ac)"><circle cx="6" cy="13" r="4"/><path d="M10 13h110m-7-6 7 6-7 6"/><circle cx="124" cy="13" r="4"/></svg>
        <div style="font:600 28px var(--font-head)">LIS</div>
      </div>
      <div style="text-align:center;color:var(--mute);font-size:13px;margin-top:6px">LH 1172 · 08.11. · 1.880 km</div>
      <div style="height:1px;background:var(--line);margin:20px 0"></div>
      <div style="display:flex;justify-content:space-between"><span>Ankunftsverspätung</span><b>3 h 40 min</b></div>
      <svg width="100%" height="38" viewBox="0 0 306 38" fill="none" stroke="currentColor" stroke-linecap="round" style="display:block;margin-top:8px;color:var(--ac)">
        <path d="M5 20h296" stroke-width="6" style="color:var(--line)"/>
        <path d="M5 20h217" stroke-width="6"/>
        <path d="M183 7v26" stroke-width="1.6" style="color:var(--fg)"/>
        <circle cx="222" cy="20" r="5" fill="currentColor"/>
      </svg>
      <div style="display:flex;justify-content:space-between;color:var(--mute);font-size:12px"><span>0 h</span><span>Schwelle: 3 h</span><span>5 h</span></div>
    </section>
    <div style="font-size:14px;color:var(--ok);font-weight:600">Kommt in Frage</div>
    <div style="font:400 44px/1.2 var(--font-head);letter-spacing:-1.5px;margin:6px 0">0–400 €</div>
    <div style="font-size:14px;color:var(--mute)">Gesetzlicher Satz: 400 € · Sicherheit hoch</div>
    <div style="font-size:15px;margin-top:16px">Die Zeit- und Entfernungsschwellen sind erfüllt. Der Grund der Verspätung ist noch ungeklärt.</div>
    <div style="font-size:12px;color:var(--mute);margin-top:12px">Art. 5 und 7 VO (EG) 261/2004 · EuGH C-402/07<br>Keine garantierte Auszahlung.</div>
    <a style="display:flex;align-items:center;min-height:48px;color:var(--ac);font-size:14px">Ohne Foto: Flug-/Zugnummer und Datum</a>
    <div style="margin-top:auto">
      <button style="width:100%;height:56px;border:0;border-radius:calc(var(--radius) * 2);background:var(--ac);color:var(--card);font:600 16px var(--font)">Grund der Verspätung prüfen</button>
      <div style="text-align:center;color:var(--mute);font-size:12px;margin-top:12px">BfJ-Anmeldung kostenlos · Keine Rechtsberatung</div>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;padding:10px 15px 24px;background:var(--card);border-top:1px solid var(--line);color:var(--mute);font:500 12px/20px var(--font)">
    <svg width="360" height="24" viewBox="0 0 360 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" style="position:absolute;left:15px;top:10px;pointer-events:none"><circle cx="36" cy="12" r="9"/><path d="M36 6v6l4 2"/><path style="color:var(--ac)" d="M99 9V4h5m8 0h5v5m0 6v5h-5m-8 0h-5v-5m0-3h18"/><path d="M170 9l10-6 10 6zM173 12v6m7-6v6m7-6v6m-17 3h20M242 6h8l3 3h9v11h-20zM315 21q9-12 18 0"/><circle cx="324" cy="8" r="4"/></svg>
    <a style="padding-top:28px">Fristen</a><a style="padding-top:28px;color:var(--ac);font-weight:600">Prüfen</a><a style="padding-top:28px">Verfahren</a><a style="padding-top:28px">Akten</a><a style="padding-top:28px">Ich</a>
  </nav>
</div>
```

### 3-a Verbraucherregister: Statt einzelner verkaufsorientierter Fallkarten bietet eine durchsuchbare Verfahrensliste sachliche Angaben zu Belegen, Fristen und Beteiligten.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="position:absolute;inset:48px 20px 100px;display:flex;flex-direction:column;font-size:15px;line-height:1.4">
    <header style="display:flex;align-items:center;justify-content:space-between">
      <h1 style="font:600 31px var(--font-head);margin:0">Verfahren</h1>
      <span style="color:var(--ac);font-size:14px;line-height:44px">Deutschland</span>
    </header>
    <div style="display:flex;align-items:center;gap:12px;min-height:50px;padding:0 16px;margin:16px 0;background:var(--card);border:1px solid var(--line);border-radius:var(--radius);color:var(--mute)">
      <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><circle cx="10" cy="10" r="7"/><path d="m15 15 6 6"/></svg>
      Firma oder Thema suchen
    </div>
    <div style="font-size:13px;color:var(--mute);margin-bottom:12px">Drei Musterverfahren · Kein Live-Register</div>
    <section style="padding:0 16px;background:var(--card);border:1px solid var(--line);border-radius:var(--radius)">
      <article style="padding:17px 0;border-bottom:1px solid var(--line)">
        <div style="display:flex;justify-content:space-between;align-items:center;gap:8px">
          <b style="font-size:16px">Datenleck Soziales Netzwerk 2021</b>
          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" style="color:var(--ac);flex-shrink:0"><path d="m9 5 7 7-7 7"/></svg>
        </div>
        <div style="font-size:13px;color:var(--mute);margin:6px 0">vzbv · OLG Hamburg</div>
        <div style="font-size:14px;color:var(--ac)">Kein Beleg nötig zur Vorprüfung</div>
        <div style="font-size:13px;margin-top:5px">Frist: drei Wochen nach Verhandlungsschluss</div>
      </article>
      <article style="padding:17px 0;border-bottom:1px solid var(--line)">
        <b style="font-size:16px">Preiserhöhung Fernwärme</b>
        <div style="font-size:13px;color:var(--mute);margin:6px 0">Verbraucherzentrale · Musterfeststellung</div>
        <div style="font-size:14px;color:var(--ac)">Beleg nötig: Abrechnung</div>
        <div style="font-size:13px;margin-top:5px">Frist: amtlichen Termin prüfen</div>
      </article>
      <article style="padding:17px 0">
        <b style="font-size:16px">Kontogebühren ohne Zustimmung</b>
        <div style="font-size:13px;color:var(--mute);margin:6px 0">Abhilfeklage</div>
        <div style="font-size:14px;color:var(--ac)">Beleg nötig: Kontoauszug</div>
        <div style="font-size:13px;margin-top:5px">Frist: amtlichen Termin prüfen</div>
      </article>
    </section>
    <div style="font-size:13px;color:var(--mute);margin:16px 2px;line-height:1.5">Planungshinweis: Ein Verfahren dauert oft 2–5 Jahre. Der tatsächliche Verlauf kann abweichen.</div>
    <div style="margin-top:auto">
      <button style="width:100%;height:54px;border:0;border-radius:calc(var(--radius) * 2);background:var(--ac);color:var(--card);font:600 16px var(--font)">Passende Verfahren prüfen</button>
      <div style="text-align:center;font-size:12px;color:var(--mute);margin-top:12px">BfJ-Anmeldung kostenlos · Keine Rechtsberatung</div>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;padding:10px 15px 24px;background:var(--card);border-top:1px solid var(--line);color:var(--mute);font:500 12px/20px var(--font)">
    <svg width="360" height="24" viewBox="0 0 360 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" style="position:absolute;left:15px;top:10px;pointer-events:none"><circle cx="36" cy="12" r="9"/><path d="M36 6v6l4 2M99 9V4h5m8 0h5v5m0 6v5h-5m-8 0h-5v-5m0-3h18"/><path style="color:var(--ac)" d="M170 9l10-6 10 6zM173 12v6m7-6v6m7-6v6m-17 3h20"/><path d="M242 6h8l3 3h9v11h-20zM315 21q9-12 18 0"/><circle cx="324" cy="8" r="4"/></svg>
    <a style="padding-top:28px">Fristen</a><a style="padding-top:28px">Prüfen</a><a style="padding-top:28px;color:var(--ac);font-weight:600">Verfahren</a><a style="padding-top:28px">Akten</a><a style="padding-top:28px">Ich</a>
  </nav>
</div>
```

### 3-b Themenfinder: Statt einer nach möglichen Zahlungen sortierten Liste beginnt die Auswahl mit der Lebenssituation und den vorhandenen Unterlagen.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="position:absolute;inset:48px 20px 100px;display:flex;flex-direction:column;font-size:15px;line-height:1.4">
    <header style="display:flex;align-items:center;justify-content:space-between">
      <span style="font:600 22px var(--font-head)">Verfahren</span>
      <a style="color:var(--ac);font-size:14px;line-height:44px">Alle anzeigen</a>
    </header>
    <h1 style="font:600 30px/1.2 var(--font-head);letter-spacing:-.6px;margin:20px 0 8px">Was betrifft Sie?</h1>
    <div style="color:var(--mute);font-size:14px">Deutschland · Beispielkatalog</div>
    <div style="display:flex;gap:8px;margin:20px 0">
      <a style="flex:1;text-align:center;background:var(--ac2);color:var(--ac);border-radius:var(--radius);font-weight:600;line-height:46px">Daten</a>
      <a style="flex:1;text-align:center;background:var(--card);border:1px solid var(--line);border-radius:var(--radius);line-height:44px">Energie</a>
      <a style="flex:1;text-align:center;background:var(--card);border:1px solid var(--line);border-radius:var(--radius);line-height:44px">Bank</a>
    </div>
    <section style="padding:20px;background:var(--card);border:1px solid var(--line);border-radius:var(--radius)">
      <div style="display:flex;align-items:center;gap:10px;color:var(--ac);font-size:14px">
        <svg width="23" height="23" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"><path d="M12 3 4 6v6q0 6 8 10 8-4 8-10V6z"/><path d="m8 12 3 3 5-6"/></svg>
        Kein Beleg nötig zur Vorprüfung
      </div>
      <h2 style="font:600 22px/1.3 var(--font-head);margin:16px 0 8px">Datenleck Soziales Netzwerk 2021</h2>
      <div style="font-size:14px;color:var(--mute)">vzbv · OLG Hamburg · Musterangaben</div>
      <div style="margin:18px 0">Hatten Sie 2021 ein Nutzerkonto bei dem betroffenen Netzwerk?</div>
      <div style="border-top:1px solid var(--line);padding-top:14px;font-size:14px">Anmeldung bis drei Wochen nach Schluss der mündlichen Verhandlung.</div>
      <div style="margin-top:8px;color:var(--mute);font-size:13px">Konkretes Datum im BfJ-Register prüfen.</div>
    </section>
    <div style="margin-top:16px;font-size:13px;color:var(--mute);line-height:1.6">Weitere Themen: Fernwärme und Kontogebühren. Für die Vorprüfung dort ist ein Beleg nötig.</div>
    <div style="margin-top:10px;font-size:13px;color:var(--mute)">Dauert oft 2–5 Jahre · Planungsannahme</div>
    <div style="margin-top:auto">
      <button style="width:100%;height:56px;border:0;border-radius:calc(var(--radius) * 2);background:var(--ac);color:var(--card);font:600 16px var(--font)">Betroffenheit prüfen</button>
      <div style="text-align:center;font-size:12px;color:var(--mute);margin-top:12px">BfJ-Anmeldung kostenlos · Keine Rechtsberatung</div>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;padding:10px 15px 24px;background:var(--card);border-top:1px solid var(--line);color:var(--mute);font:500 12px/20px var(--font)">
    <svg width="360" height="24" viewBox="0 0 360 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" style="position:absolute;left:15px;top:10px;pointer-events:none"><circle cx="36" cy="12" r="9"/><path d="M36 6v6l4 2M99 9V4h5m8 0h5v5m0 6v5h-5m-8 0h-5v-5m0-3h18"/><path style="color:var(--ac)" d="M170 9l10-6 10 6zM173 12v6m7-6v6m7-6v6m-17 3h20"/><path d="M242 6h8l3 3h9v11h-20zM315 21q9-12 18 0"/><circle cx="324" cy="8" r="4"/></svg>
    <a style="padding-top:28px">Fristen</a><a style="padding-top:28px">Prüfen</a><a style="padding-top:28px;color:var(--ac);font-weight:600">Verfahren</a><a style="padding-top:28px">Akten</a><a style="padding-top:28px">Ich</a>
  </nav>
</div>
```

### 4-a Feld für Feld: Statt einer Anmeldung über einen Claim-Knopf bereitet Restitu einzelne kopierbare Angaben für das amtliche Formular vor.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="position:absolute;inset:48px 20px 100px;display:flex;flex-direction:column;font-size:15px;line-height:1.4">
    <header style="display:flex;justify-content:space-between;align-items:center">
      <a style="display:flex;align-items:center;gap:6px;min-height:44px;color:var(--ac)"><svg width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="m15 5-7 7 7 7"/></svg>Verfahren</a>
      <span style="font-size:13px;color:var(--mute)">Musterdaten</span>
    </header>
    <h1 style="font:600 27px/1.2 var(--font-head);margin:12px 0 6px">Ihre Angaben fürs BfJ</h1>
    <div style="color:var(--mute);font-size:14px">Datenleck 2021 · vzbv · OLG Hamburg</div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:18px">
      <span style="font:400 34px var(--font-head)">100–600 €</span>
      <span style="font-weight:600;color:var(--warn);font-size:14px">Unsicher</span>
    </div>
    <div style="font-size:12px;color:var(--mute);margin:5px 0 14px">Quelle: Beispieldaten · Auch 0 € sind möglich.</div>
    <section style="padding:4px 16px;background:var(--card);border:1px solid var(--line);border-radius:var(--radius)">
      <div style="display:flex;align-items:center;justify-content:space-between;min-height:75px;border-bottom:1px solid var(--line)">
        <div><div style="font-size:13px;color:var(--mute)">Name</div><div style="margin-top:4px">Erika Beispiel</div></div>
        <a style="font-size:14px;color:var(--ac);line-height:44px">Kopieren</a>
      </div>
      <div style="padding:14px 0">
        <div style="display:flex;align-items:center;justify-content:space-between"><span style="font-size:13px;color:var(--mute)">Sachverhalt · Mustertext</span><a style="font-size:14px;color:var(--ac);line-height:44px">Kopieren</a></div>
        <div style="line-height:1.5">Ich nutzte das soziale Netzwerk im Jahr 2021. Nach Auskunft des Anbieters war meine Telefonnummer von dem Datenleck betroffen.</div>
      </div>
    </section>
    <div style="font-size:13px;margin-top:14px;color:var(--mute);line-height:1.5">Nur zutreffende Angaben übernehmen. Firma, Aktenzeichen und Anmeldefrist müssen noch amtlich bestätigt werden.</div>
    <div style="font-size:13px;margin-top:12px">Sie melden sich selbst an. Beachten Sie auch die Hinweise zur Rücknahme im Register.</div>
    <div style="margin-top:auto">
      <button style="width:100%;height:56px;border:0;border-radius:calc(var(--radius) * 2);background:var(--ac);color:var(--card);font:600 16px var(--font)">Amtliches Register öffnen</button>
      <div style="font-size:12px;color:var(--mute);text-align:center;margin-top:12px">Anmeldung kostenlos · Keine Rechtsberatung</div>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;padding:10px 15px 24px;background:var(--card);border-top:1px solid var(--line);color:var(--mute);font:500 12px/20px var(--font)">
    <svg width="360" height="24" viewBox="0 0 360 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" style="position:absolute;left:15px;top:10px;pointer-events:none"><circle cx="36" cy="12" r="9"/><path d="M36 6v6l4 2M99 9V4h5m8 0h5v5m0 6v5h-5m-8 0h-5v-5m0-3h18"/><path style="color:var(--ac)" d="M170 9l10-6 10 6zM173 12v6m7-6v6m7-6v6m-17 3h20"/><path d="M242 6h8l3 3h9v11h-20zM315 21q9-12 18 0"/><circle cx="324" cy="8" r="4"/></svg>
    <a style="padding-top:28px">Fristen</a><a style="padding-top:28px">Prüfen</a><a style="padding-top:28px;color:var(--ac);font-weight:600">Verfahren</a><a style="padding-top:28px">Akten</a><a style="padding-top:28px">Ich</a>
  </nav>
</div>
```

### 4-b Sendefertiger Entwurf: Statt eines Vermittlungsauftrags erhält der Nutzer ein lesbares, selbst zu versendendes Anschreiben mit dokumentierten Berechnungsgrundlagen.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="position:absolute;inset:48px 20px 100px;display:flex;flex-direction:column;font-size:15px;line-height:1.4">
    <header style="display:flex;align-items:center;justify-content:space-between">
      <a style="display:flex;align-items:center;min-height:44px;gap:6px;color:var(--ac)"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="m15 5-7 7 7 7"/></svg>Flugprüfung</a>
      <a style="color:var(--ac);line-height:44px;font-size:14px">Bearbeiten</a>
    </header>
    <h1 style="font:600 30px var(--font-head);margin:14px 0 6px">Ihr Anschreiben</h1>
    <div style="color:var(--mute);font-size:14px">LH 1172 · 08.11. · Frankfurt → Lissabon</div>
    <section style="margin:20px 0 16px;background:var(--card);border:1px solid var(--line);border-radius:var(--radius);padding:20px">
      <div style="font:600 17px/1.4 var(--font-head)">Ausgleichszahlung für Flug LH 1172 am 08.11.2026</div>
      <div style="height:1px;background:var(--line);margin:16px 0"></div>
      <div style="font-size:15px;line-height:1.55">
        Guten Tag,<br><br>
        mein Flug von Frankfurt nach Lissabon erreichte sein Ziel mit einer Verspätung von 3 Stunden und 40 Minuten.<br><br>
        Ich bitte Sie um eine Ausgleichszahlung von 400 € gemäß Art. 7 der Verordnung (EG) Nr. 261/2004.<br><br>
        Mit freundlichen Grüßen<br>
        Erika Beispiel
      </div>
    </section>
    <div style="display:flex;justify-content:space-between;align-items:center">
      <span style="font-weight:600;color:var(--ok)">Kommt in Frage</span>
      <span>0–400 €</span>
    </div>
    <div style="font-size:12px;color:var(--mute);margin-top:7px">Satz: hohe Sicherheit · Art. 5 und 7 VO 261/2004<br>EuGH C-402/07 · Ausschlussgründe noch offen</div>
    <div style="margin-top:14px;font-size:14px">Buchungsdaten ergänzen und selbst versenden. Restitu verschickt nichts.</div>
    <div style="margin-top:auto">
      <button style="display:flex;align-items:center;justify-content:center;gap:10px;width:100%;height:56px;background:var(--ac);color:var(--card);border:0;border-radius:calc(var(--radius) * 2);font:600 16px var(--font)">
        <svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round"><path d="M8 8h13v13H8zM16 8V3H3v13h5"/></svg>
        Anschreiben kopieren
      </button>
      <div style="font-size:12px;color:var(--mute);text-align:center;margin-top:12px">BfJ-Anmeldung kostenlos · Keine Rechtsberatung</div>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;padding:10px 15px 24px;background:var(--card);border-top:1px solid var(--line);color:var(--mute);font:500 12px/20px var(--font)">
    <svg width="360" height="24" viewBox="0 0 360 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" style="position:absolute;left:15px;top:10px;pointer-events:none"><circle cx="36" cy="12" r="9"/><path d="M36 6v6l4 2"/><path style="color:var(--ac)" d="M99 9V4h5m8 0h5v5m0 6v5h-5m-8 0h-5v-5m0-3h18"/><path d="M170 9l10-6 10 6zM173 12v6m7-6v6m7-6v6m-17 3h20M242 6h8l3 3h9v11h-20zM315 21q9-12 18 0"/><circle cx="324" cy="8" r="4"/></svg>
    <a style="padding-top:28px">Fristen</a><a style="padding-top:28px;color:var(--ac);font-weight:600">Prüfen</a><a style="padding-top:28px">Verfahren</a><a style="padding-top:28px">Akten</a><a style="padding-top:28px">Ich</a>
  </nav>
</div>
```

### 5-a Rückhol-Bilanz: Statt einer Summe theoretisch erreichbarer Forderungen trennt ein maßstäbliches Diagramm tatsächliche Eingänge von offenen und abgelehnten Beträgen.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="position:absolute;inset:48px 20px 100px;display:flex;flex-direction:column;font-size:15px;line-height:1.4">
    <header style="display:flex;justify-content:space-between;align-items:center">
      <h1 style="font:600 31px var(--font-head);margin:0">Ihre Akten</h1>
      <a style="font-size:14px;color:var(--ac);line-height:44px">Gesamtzeit</a>
    </header>
    <section style="margin-top:20px;padding:20px;background:var(--card);border:1px solid var(--line);border-radius:var(--radius)">
      <div style="display:flex;align-items:center;gap:9px;color:var(--ac);font-size:14px;font-weight:600">
        <svg width="24" height="24" viewBox="0 0 28 28" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M5 5h12a8 8 0 0 1 0 16H5m5-5-5 5 5 5"/><circle cx="5" cy="5" r="2"/></svg>
        Zurückgeholt
      </div>
      <div style="font:400 50px/1.2 var(--font-head);letter-spacing:-2px;margin:10px 0 14px;font-variant-numeric:tabular-nums">422,48 €</div>
      <div style="height:9px;background:var(--ac);border-radius:var(--radius)"></div>
      <div style="display:flex;justify-content:space-between;margin:22px 0 8px"><span>Offen</span><b>400,00 €</b></div>
      <div style="height:9px;background:var(--line);border-radius:var(--radius)"><div style="width:94.68%;height:9px;background:var(--fg);border-radius:var(--radius)"></div></div>
      <div style="display:flex;justify-content:space-between;margin:22px 0 8px"><span>Abgelehnt</span><b>0,00 €</b></div>
      <div style="height:9px;background:var(--line);border-radius:var(--radius)"></div>
      <div style="display:flex;justify-content:space-between;margin-top:22px;padding-top:16px;border-top:1px solid var(--line);font-size:14px"><span>Provision an Restitu</span><b>0,00 €</b></div>
    </section>
    <div style="display:flex;align-items:center;justify-content:space-between;margin:20px 0 8px">
      <span style="font:600 17px var(--font-head)">Aktuelle Akten</span>
      <a style="color:var(--ac);font-size:14px;line-height:44px">Alle</a>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:62px;border-bottom:1px solid var(--line)">
      <div><b>LH 1172</b><div style="font-size:13px;color:var(--mute)">Antwort ausstehend</div></div><span>400,00 €</span>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:62px">
      <div><b>ICE 597</b><div style="font-size:13px;color:var(--mute)">Zahlung eingetragen</div></div><span>22,48 €</span>
    </div>
    <div style="margin-top:auto">
      <button style="width:100%;height:54px;border:0;border-radius:calc(var(--radius) * 2);background:var(--ac);color:var(--card);font:600 16px var(--font)">Zahlung eintragen</button>
      <div style="font-size:12px;color:var(--mute);text-align:center;margin-top:12px">BfJ-Anmeldung kostenlos · Keine Rechtsberatung</div>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;padding:10px 15px 24px;background:var(--card);border-top:1px solid var(--line);color:var(--mute);font:500 12px/20px var(--font)">
    <svg width="360" height="24" viewBox="0 0 360 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" style="position:absolute;left:15px;top:10px;pointer-events:none"><circle cx="36" cy="12" r="9"/><path d="M36 6v6l4 2M99 9V4h5m8 0h5v5m0 6v5h-5m-8 0h-5v-5m0-3h18M170 9l10-6 10 6zM173 12v6m7-6v6m7-6v6m-17 3h20"/><path style="color:var(--ac)" d="M242 6h8l3 3h9v11h-20z"/><path d="M315 21q9-12 18 0"/><circle cx="324" cy="8" r="4"/></svg>
    <a style="padding-top:28px">Fristen</a><a style="padding-top:28px">Prüfen</a><a style="padding-top:28px">Verfahren</a><a style="padding-top:28px;color:var(--ac);font-weight:600">Akten</a><a style="padding-top:28px">Ich</a>
  </nav>
</div>
```

### 5-b Eingangsverlauf: Statt eines Geldzählers dokumentiert eine chronologische Rückspur jeden eingetragenen Zahlungseingang und die dazugehörige Akte.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="position:absolute;inset:48px 20px 100px;display:flex;flex-direction:column;font-size:15px;line-height:1.4">
    <header style="display:flex;align-items:center;justify-content:space-between">
      <span style="font:600 27px var(--font-head)">Rückhol-Konto</span>
      <a style="font-size:14px;line-height:44px;color:var(--ac)">Akten</a>
    </header>
    <div style="margin-top:24px;color:var(--mute)">Eingetragene Zahlungen</div>
    <div style="font:400 52px/1.2 var(--font-head);letter-spacing:-2px;margin-top:5px">422,48 €</div>
    <svg width="350" height="112" viewBox="0 0 350 112" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" style="color:var(--ac);margin:15px 0 6px">
      <path d="M4 100h342M4 58h342M4 16h342" style="color:var(--line)"/>
      <path d="M6 100h105V20h125v-4h105" stroke-width="2.5"/>
      <circle cx="111" cy="20" r="4" fill="currentColor"/>
      <circle cx="236" cy="16" r="4" fill="currentColor"/>
      <path d="M111 30v70m125-74v74" stroke-dasharray="3 6" style="color:var(--line)"/>
    </svg>
    <div style="display:flex;justify-content:space-between;color:var(--mute);font-size:12px"><span>Beginn</span><span>Erster Eingang</span><span>Zuletzt</span></div>
    <div style="display:flex;margin-top:22px;padding:16px 0;border-top:1px solid var(--line);border-bottom:1px solid var(--line)">
      <div style="flex:1"><div style="font-size:13px;color:var(--mute)">Offen</div><div style="font-size:24px;margin-top:4px">400 €</div></div>
      <div style="flex:1"><div style="font-size:13px;color:var(--mute)">Abgelehnt</div><div style="font-size:24px;margin-top:4px">0 €</div></div>
      <div style="flex:1"><div style="font-size:13px;color:var(--mute)">Provision</div><div style="font-size:24px;margin-top:4px">0 €</div></div>
    </div>
    <div style="font:600 18px var(--font-head);margin:22px 0 8px">Ihre Eingänge</div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:65px;border-bottom:1px solid var(--line)">
      <div><b>ICE 597 · 02.12.</b><div style="color:var(--mute);font-size:13px;margin-top:4px">74 min · 25 % von 89,90 €</div></div><span style="font-size:18px">22,48 €</span>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:57px">
      <div><b>Früherer Eingang</b><div style="font-size:13px;color:var(--mute)">Abgeschlossene Akte</div></div><span style="font-size:18px">400,00 €</span>
    </div>
    <div style="font-size:12px;color:var(--mute);margin-top:8px">Ihre Angaben · Kein Zugriff auf Ihr Bankkonto</div>
    <div style="margin-top:auto">
      <button style="width:100%;height:54px;border:0;border-radius:calc(var(--radius) * 2);background:var(--ac);color:var(--card);font:600 16px var(--font)">Offene Akte ansehen</button>
      <div style="font-size:12px;color:var(--mute);text-align:center;margin-top:12px">BfJ-Anmeldung kostenlos · Keine Rechtsberatung</div>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;padding:10px 15px 24px;background:var(--card);border-top:1px solid var(--line);color:var(--mute);font:500 12px/20px var(--font)">
    <svg width="360" height="24" viewBox="0 0 360 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" style="position:absolute;left:15px;top:10px;pointer-events:none"><circle cx="36" cy="12" r="9"/><path d="M36 6v6l4 2M99 9V4h5m8 0h5v5m0 6v5h-5m-8 0h-5v-5m0-3h18M170 9l10-6 10 6zM173 12v6m7-6v6m7-6v6m-17 3h20"/><path style="color:var(--ac)" d="M242 6h8l3 3h9v11h-20z"/><path d="M315 21q9-12 18 0"/><circle cx="324" cy="8" r="4"/></svg>
    <a style="padding-top:28px">Fristen</a><a style="padding-top:28px">Prüfen</a><a style="padding-top:28px">Verfahren</a><a style="padding-top:28px;color:var(--ac);font-weight:600">Akten</a><a style="padding-top:28px">Ich</a>
  </nav>
</div>
```

### 6-a Klare Jahreswahl: Statt eines schwer erkennbaren Probeabos stehen der tatsächlich abgebuchte Jahrespreis, die kostenlose Alternative und die Verlängerung offen nebeneinander.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="position:absolute;inset:48px 24px 28px;display:flex;flex-direction:column;font-size:15px;line-height:1.4">
    <header style="display:flex;align-items:center;justify-content:space-between">
      <div style="display:flex;align-items:center;gap:9px;font:600 20px var(--font-head)">
        <svg width="27" height="27" viewBox="0 0 32 32" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="color:var(--ac)"><path d="M6 6h12a9 9 0 0 1 0 18H6m6-6-6 6 6 6"/><circle cx="6" cy="6" r="2"/></svg>
        Restitu Plus
      </div>
      <button aria-label="Schließen" style="display:grid;place-items:center;width:44px;height:44px;border:0;background:var(--bg);color:var(--fg)">
        <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"><path d="m5 5 14 14M19 5 5 19"/></svg>
      </button>
    </header>
    <h1 style="font:600 31px/1.2 var(--font-head);letter-spacing:-.6px;margin:24px 0 10px">Alle Fälle im Blick.</h1>
    <div style="color:var(--mute);line-height:1.5">Prüfen und einen Fall verfolgen bleibt kostenlos. Auch ohne Abo.</div>
    <section style="margin:22px 0 20px">
      <div style="display:flex;align-items:center;gap:12px;min-height:40px">
        <svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" style="color:var(--ac)"><path d="m4 12 5 5 11-11"/></svg>
        Beliebig viele aktive Fälle
      </div>
      <div style="display:flex;align-items:center;gap:12px;min-height:40px">
        <svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" style="color:var(--ac)"><path d="m4 12 5 5 11-11"/></svg>
        Erinnerungen für alle Fristen
      </div>
      <div style="display:flex;align-items:center;gap:12px;min-height:40px">
        <svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" style="color:var(--ac)"><path d="m4 12 5 5 11-11"/></svg>
        Belege als PDF zusammenstellen
      </div>
    </section>
    <section style="display:flex;flex-direction:column;gap:12px">
      <div style="display:flex;align-items:center;gap:14px;padding:18px;background:var(--ac2);border:1px solid var(--ac);border-radius:var(--radius)">
        <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" style="color:var(--ac)"><circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="5" fill="currentColor"/></svg>
        <div style="flex:1"><b>Jährlich</b><div style="font-size:13px;margin-top:4px">7 Tage gratis</div></div>
        <div style="text-align:right"><div style="font:600 22px var(--font-head)">19,99 €</div><div style="font-size:13px">pro Jahr</div></div>
      </div>
      <div style="display:flex;align-items:center;gap:14px;padding:18px;background:var(--card);border:1px solid var(--line);border-radius:var(--radius)">
        <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" style="color:var(--mute)"><circle cx="12" cy="12" r="9"/></svg>
        <div style="flex:1"><b>Monatlich</b><div style="font-size:13px;color:var(--mute);margin-top:4px">7 Tage gratis</div></div>
        <div style="text-align:right"><div style="font:600 22px var(--font-head)">2,99 €</div><div style="font-size:13px">pro Monat</div></div>
      </div>
    </section>
    <div style="margin-top:18px;font-size:14px;line-height:1.5">Danach 19,99 € pro Jahr. Automatische Verlängerung, bis Sie kündigen. Kündigung über Ihr App-Store-Konto.</div>
    <div style="font-size:13px;color:var(--mute);margin-top:10px">Keine Provision. Kein Wochenabo.</div>
    <div style="margin-top:auto">
      <button style="width:100%;height:56px;background:var(--ac);color:var(--card);border:0;border-radius:calc(var(--radius) * 2);font:600 16px var(--font)">7 Tage kostenlos testen</button>
      <a style="display:block;text-align:center;color:var(--ac);line-height:46px;font-size:15px">Kostenlos weitermachen</a>
      <div style="display:flex;justify-content:space-between;align-items:center;font-size:12px;color:var(--mute)"><a style="line-height:44px">Wiederherstellen</a><a style="line-height:44px">Datenschutz</a><a style="line-height:44px">Bedingungen</a></div>
      <div style="text-align:center;color:var(--mute);font-size:12px">BfJ-Anmeldung gratis · Keine Rechtsberatung</div>
    </div>
  </main>
</div>
```

### 6-b Kostenlos gegen Plus: Statt eines emotionalen Verkaufsversprechens erklärt eine direkte Leistungstabelle, wofür ein regelmäßiger Beitrag überhaupt anfällt.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="position:absolute;inset:48px 20px 28px;display:flex;flex-direction:column;font-size:15px;line-height:1.4">
    <header style="display:flex;align-items:center;justify-content:space-between">
      <span style="font:600 21px var(--font-head)">Restitu Plus</span>
      <a style="display:flex;align-items:center;gap:6px;min-height:44px;color:var(--ac);font-size:14px">Schließen<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7"><path d="m6 6 12 12M18 6 6 18"/></svg></a>
    </header>
    <h1 style="font:600 30px/1.2 var(--font-head);margin:20px 0 8px;letter-spacing:-.5px">Was brauchen Sie?</h1>
    <div style="color:var(--mute)">Für einen Fall reicht die Gratisversion.</div>
    <section style="background:var(--card);border:1px solid var(--line);border-radius:var(--radius);padding:6px 14px;margin:22px 0">
      <div style="display:grid;grid-template-columns:1fr 68px 68px;align-items:center;min-height:44px;font-size:14px;border-bottom:1px solid var(--line)">
        <span></span><b style="text-align:center">Gratis</b><b style="text-align:center;color:var(--ac)">Plus</b>
      </div>
      <div style="display:grid;grid-template-columns:1fr 68px 68px;align-items:center;min-height:48px;font-size:14px;border-bottom:1px solid var(--line)">
        <span>Prüfungen</span><span style="text-align:center">Alle</span><span style="text-align:center">Alle</span>
      </div>
      <div style="display:grid;grid-template-columns:1fr 68px 68px;align-items:center;min-height:48px;font-size:14px;border-bottom:1px solid var(--line)">
        <span>Aktive Fälle</span><span style="text-align:center">1</span><span style="text-align:center;color:var(--ac)">Alle</span>
      </div>
      <div style="display:grid;grid-template-columns:1fr 68px 68px;align-items:center;min-height:48px;font-size:14px;border-bottom:1px solid var(--line)">
        <span>Fristen-Wache</span><span style="text-align:center">1 Fall</span><span style="text-align:center;color:var(--ac)">Alle</span>
      </div>
      <div style="display:grid;grid-template-columns:1fr 68px 68px;align-items:center;min-height:48px;font-size:14px">
        <span>PDF-Belegmappe</span><span style="text-align:center;color:var(--mute)">Nein</span><span style="text-align:center;color:var(--ac)">Ja</span>
      </div>
    </section>
    <div style="display:flex;gap:8px;padding:5px;border-radius:var(--radius);background:var(--line)">
      <a style="flex:1;text-align:center;background:var(--card);border-radius:var(--radius);color:var(--ac);font-weight:600;line-height:46px">Monat</a>
      <a style="flex:1;text-align:center;line-height:46px">Jahr · 19,99 €</a>
    </div>
    <div style="display:flex;align-items:baseline;gap:10px;margin-top:20px">
      <span style="font:400 46px var(--font-head);letter-spacing:-1.5px">2,99 €</span>
      <span style="color:var(--mute)">pro Monat</span>
    </div>
    <div style="margin-top:8px;font-size:14px;line-height:1.5">7 Tage kostenlos. Danach monatlich 2,99 €, bis Sie im App Store kündigen.</div>
    <div style="font-size:13px;color:var(--mute);margin-top:10px">Keine Provision. Kein Wochenabo.</div>
    <div style="margin-top:auto">
      <button style="width:100%;height:56px;background:var(--ac);color:var(--card);border:0;border-radius:calc(var(--radius) * 2);font:600 16px var(--font)">Plus 7 Tage kostenlos testen</button>
      <a style="display:block;text-align:center;color:var(--ac);font-size:15px;line-height:48px">Bei Gratis bleiben</a>
      <div style="display:flex;justify-content:space-between;font-size:12px;color:var(--mute)"><a style="line-height:44px">Wiederherstellen</a><a style="line-height:44px">Datenschutz</a><a style="line-height:44px">Bedingungen</a></div>
      <div style="text-align:center;color:var(--mute);font-size:12px">BfJ-Anmeldung gratis · Keine Rechtsberatung</div>
    </div>
  </main>
</div>
```

### Umsetzungshinweise zu den zwölf Varianten

Diese Punkte gehören zur dargestellten Gestaltung, nicht zu einem zusätzlichen Bildschirmauftrag.

| Bereich | Verbindliche Konsequenz für die Umsetzung |
|---|---|
| Fristen | Jede Frist erhält intern einen Typ: gesetzlich, gerichtlich, vertraglich oder selbst gesetzt. Ein freundlicher Hinweis darf keine gesetzliche Sicherheit vortäuschen. |
| Prüfen | Die tatsächliche Ankunftsverspätung ist einer gewöhnlichen Bordkarte nicht zuverlässig zu entnehmen. Sie muss bestätigt oder über eine belastbare Datenquelle ermittelt werden. Flugnummer und Datum allein genügen ebenfalls nicht immer. |
| Bahn | **[S]** 89,90 € × 25 % = 22,475 €, kaufmännisch auf Cent gerundet 22,48 €. **[G]** Für den realen Anspruch zusätzlich die Voraussetzungen und Ausnahmen der VO (EU) 2021/782, insbesondere Art. 19, berücksichtigen. |
| Verfahren | „Beleg nötig“ beschreibt zunächst den Bedarf für die Vorprüfung, nicht automatisch eine amtliche Voraussetzung für die Registeranmeldung. |
| Verfahrensdauer | **[V]** „Oft 2–5 Jahre“ stammt aus dem Auftrag. **Nicht als erhobene Statistik veröffentlichen**, bevor die Aussage belastbar belegt ist. |
| Fall-Detail | Ein echter Fall benötigt bestätigte Firma, Verband, Gericht, Aktenzeichen, amtlichen Direktlink, aktuellen Friststand und Quellenabrufdatum. Bei fehlenden Daten keine fertige Anmeldung suggerieren. |
| Rückhol-Konto | **[S]** 422,48 € – 22,48 € = 400 €. In 5-b ist dieser Restbetrag illustrativ als früherer Eingang zusammengefasst, nicht als identifizierter weiterer Flugfall ausgegeben. Die offenen 400 € sind separat. |
| Ich | Betreiber mit echtem Namen und ladungsfähiger Anschrift, Kontakt, Datenschutz und Datenverarbeitung. Klare Aussage: „Restitu ist keine Kanzlei und kein Inkassodienst. Wir erhalten keine Provision.“ |
| Fotodaten | Die Fotoauswertung über einen Proxy darf nicht als vollständig lokale Verarbeitung beworben werden. Vor der ersten Übertragung klar erklären, was wohin gelangt und wie lange es verarbeitet wird. |
| Acht Sprachen | Die 390-px-Entwürfe sind deutschsprachige Referenzen. In der tatsächlichen App müssen Inhalte scrollen und umbrechen dürfen; keine fest verdrahteten Textcontainer. Lange Übersetzungen und vergrößerte Systemschrift separat prüfen. |
| Bezahlseite | Die dargestellten Probeangebote setzen berechtigte Neukunden voraus. Bei fehlender Probeberechtigung müssen Preistext und Hauptknopf dynamisch wechseln. Preise aus StoreKit übernehmen, nicht aus fest eingebauten Zeichenketten. |

---

## 3. Empfehlung je Bildschirm

### 3.1 Bewertungsmaßstab A–F

**[S] Im Auftrag stehen die Gewichte, aber keine inhaltlichen Definitionen von A–F.** Ich werde keine angeblich vorliegenden Kriterien erfinden. Für eine nachvollziehbare Entscheidung verwende ich daher folgende ausdrücklich eigene Operationalisierung.

| Kriterium | Gewicht | Bewertungsfrage |
|---|---:|---|
| **A – Verständlichkeit und Vertrauen** | 25 % | Begreift ein skeptischer Verbraucher sofort, was angezeigt wird und was nicht garantiert ist? |
| **B – Aufgabenerfüllung** | 20 % | Erreicht er den nächsten sinnvollen Schritt mit möglichst wenig Aufwand? |
| **C – Eigenständigkeit** | 15 % | Erkennbar Restitu statt einer übersetzten US-Claim-App oder austauschbaren App-Vorlage? |
| **D – Visuelle Qualität** | 10 % | Stimmen Hierarchie, Typografie, Weißraum und Designstandard? |
| **E – Produkt- und Umsatzwirkung** | 20 % | Entsteht nachvollziehbarer wiederkehrender Nutzen beziehungsweise eine faire Kaufmotivation? |
| **F – Umsetzbarkeit und Risiken** | 10 % | Realistisch lokalisierbar, technisch tragfähig, rechtlich und hinsichtlich App Review weniger riskant? |

**[E] Alle folgenden Einzelnoten sind Experteneinschätzungen von 0 bis 10, keine Testergebnisse.** Die gewichtete Gesamtnote ist rechnerisch daraus abgeleitet. Eine hohe Bewertung ersetzt keine Rechts- oder App-Store-Prüfung.

### 3.2 Bewertungsmatrix

| Bildschirm | A | B | C | D | E | F | Gewichtet / 10 |
|---|---:|---:|---:|---:|---:|---:|---:|
| **1-a Heute zuerst** | 10 | 10 | 8 | 9 | 9 | 9 | **9,30** |
| 1-b Fristenpfad | 9 | 8 | 10 | 9 | 8 | 8 | 8,65 |
| 2-a Ergebnis mit Begründung | 9 | 10 | 8 | 9 | 9 | 8 | 8,95 |
| **2-b Prüfrechnung** | 10 | 9 | 10 | 9 | 9 | 8 | **9,30** |
| **3-a Verbraucherregister** | 9 | 10 | 8 | 9 | 8 | 9 | **8,85** |
| 3-b Themenfinder | 9 | 8 | 9 | 9 | 8 | 8 | 8,50 |
| **4-a Feld für Feld** | 10 | 10 | 10 | 8 | 9 | 8 | **9,40** |
| 4-b Sendefertiger Entwurf | 9 | 9 | 8 | 9 | 8 | 8 | 8,55 |
| **5-a Rückhol-Bilanz** | 10 | 9 | 10 | 9 | 9 | 9 | **9,40** |
| 5-b Eingangsverlauf | 8 | 8 | 9 | 9 | 8 | 7 | 8,15 |
| 6-a Klare Jahreswahl | 9 | 9 | 7 | 9 | 9 | 9 | 8,70 |
| **6-b Kostenlos gegen Plus** | 10 | 10 | 9 | 8 | 9 | 9 | **9,35** |

### 3.3 Entscheidung mit Begründung nach A–F

#### Bildschirm 1 – Fristen: **1-a Heute zuerst**

| Kriterium | Begründung |
|---|---|
| A | „Heute“ und „Hat die Fluggesellschaft geantwortet?“ verstehen auch Menschen ohne juristische Vorkenntnisse. |
| B | Der Nutzer kann unmittelbar den Antwortstatus eintragen. Kein Umweg über die gesamte Akte. |
| C | Der Einstieg über persönliche Handlungspflichten statt möglicher Geldbeträge unterscheidet Restitu strukturell. |
| D | Die große Zeitangabe erhält eine klare Funktion. Sie ist keine bloße typografische Dekoration. |
| E | Die Fristen-Wache ist ein plausibler Grund, Restitu erneut zu öffnen. |
| F | Weniger Sonderfälle im Startbildschirm als bei einem vollständig verzweigten Verfahrensablauf. |

**[E] Bedingung:** Für neue Nutzer ohne vorhandene Akte braucht 1-a einen eigenen Leerzustand. Nicht „Keine Fristen vorhanden“, sondern:

> **Was möchten Sie prüfen?**  
> Fotografieren Sie ein Ticket oder suchen Sie nach einem Verfahren. Die erste Prüfung ist kostenlos.

Hauptknopf: **„Erste Prüfung starten“**.

Sonst startet die App ausgerechnet bei neuen Nutzern mit ihrem wertlosesten Bildschirm.

---

#### Bildschirm 2 – Prüfen-Ergebnis: **2-b Prüfrechnung**

| Kriterium | Begründung |
|---|---|
| A | Die Strecke, die Zeitgrenze und der noch ungeklärte Verspätungsgrund sind nachvollziehbar. |
| B | Die Variante fordert vor dem Anschreiben zur Klärung eines wesentlichen offenen Punkts auf. |
| C | Die visuelle Schwellenprüfung kann ein wiedererkennbares Restitu-Bedienelement für Flug und Bahn werden. |
| D | Die horizontale Linie nutzt den vorhandenen Platz sinnvoll und bleibt leicht. |
| E | Ein nachvollziehbares Ergebnis baut eher dauerhaftes Vertrauen auf als ein möglichst großer Erstbetrag. |
| F | Die Darstellung benötigt geprüfte Grenzfälle sowie eine barrierefreie Textalternative. |

**[E] Bewusster Widerspruch zum üblichen Wachstumsvorschlag:** Ich würde nicht automatisch 2-a wählen, nur weil die großen 400 € wahrscheinlich attraktiver in einem App-Store-Screenshot aussehen.

Für diese Zielgruppe ist der entscheidende Moment nicht „Wie viel könnte ich bekommen?“, sondern **„Warum soll ich Ihnen das glauben?“**

Die Antwort darauf ist 2-b.

---

#### Bildschirm 3 – Verfahren: **3-a Verbraucherregister**

| Kriterium | Begründung |
|---|---|
| A | Nutzer erkennen, dass es sich um ein Verzeichnis handelt und nicht um persönlich zugesicherte Ansprüche. |
| B | Wer eine Firma oder ein bekanntes Verfahren sucht, erreicht es direkt über die Suche. |
| C | Registerlogik, Belegbedarf und Fristangaben ersetzen Logo-, Prämien- und Claim-Logik. |
| D | Eine gemeinsame Fläche mit Trennlinien wirkt ruhiger als viele freistehende Karten. |
| E | Die Suche eignet sich für Nutzer, die über Berichterstattung oder einen konkreten Verbraucherskandal kommen. |
| F | Ein Register lässt sich leichter über mehrere Länder und unterschiedliche Verfahrensarten erweitern als eine starre Themenzuordnung. |

**[E] Wichtigste Ergänzung:** Ein Verfahren darf in den Suchergebnissen nicht nur unter seiner juristischen Bezeichnung auffindbar sein. Die Suche benötigt mindestens:

- Firma und geläufige Markennamen,
- Produkt und Vertragsart,
- gebräuchliche Medienbezeichnungen,
- Gericht und Aktenzeichen,
- betroffenen Zeitraum.

Ein Verbraucher sucht eher nach „Fernwärme Rechnung“ als nach „Musterfeststellungsklage“.

---

#### Bildschirm 4 – Fall-Detail: **4-a Feld für Feld**

| Kriterium | Begründung |
|---|---|
| A | Der Nutzer sieht exakt, welche Angaben er übernimmt und wo seine eigene Verantwortung beginnt. |
| B | Feldweises Kopieren reduziert den Wechselaufwand zwischen App und BfJ-Formular. |
| C | Hier liegt die stärkste eigenständige Produktleistung gegenüber einer bloßen Fallübersicht. |
| D | Funktional stärker als dekorativ; die einzelnen Datenfelder tragen die Gestaltung. |
| E | Überzeugt durch tatsächlich eingesparte Arbeit und erhöht die Wahrscheinlichkeit einer weiteren Nutzung. |
| F | Erfordert eine dauerhafte Pflege der amtlichen Formularstruktur und eine Prüfung der rechtlichen Grenzen. |

**[E] 4-b ist trotzdem keine Wegwerfvariante.** Die beiden Varianten bilden zwei unterschiedliche Ausgabekanäle ab:

- Verbandsklage: **4-a** als Grundmuster für die selbstständige Registeranmeldung.
- Flug und Bahn: **4-b** als Grundmuster für ein selbst zu versendendes Schreiben.

Für die Produktidentität gewinnt 4-a. Für die vollständige App werden beide Ausgabetechniken gebraucht.

**[G] Rechtlicher Einwand:** Die Annahme „Wir reichen nichts ein, deshalb ist es keine Rechtsdienstleistung“ ist zu bequem. Auch die individualisierte Prüfung eines konkreten Sachverhalts und die daraus abgeleitete rechtliche Empfehlung können unter das RDG fallen. Maßgeblich ist die tatsächliche Leistung, nicht allein der abschließende Versandknopf oder der Hinweis „Keine Rechtsberatung“.

Diese Prüfung gehört **vor** den vollständigen Ausbau des Regelwerks.

---

#### Bildschirm 5 – Akten: **5-a Rückhol-Bilanz**

| Kriterium | Begründung |
|---|---|
| A | Eingegangene und noch offene Beträge bleiben klar getrennt. |
| B | Die zugehörigen offenen Akten sind direkt erreichbar. |
| C | Die drei maßstäblichen Betragslinien sind ein geeignetes eigenes Markenzeichen. |
| D | Große Zahl, feine Linien und wenig Farbe ergeben eine ruhige Finanzübersicht. |
| E | Der Nutzer erkennt bei einer Verlängerungsentscheidung den bereits dokumentierten Nutzen. |
| F | Funktioniert auch bei wenigen Fällen. Der historische Verlauf 5-b wirkt bei nur einer Zahlung schnell leer oder künstlich. |

**[S] Rechenprüfung des Diagramms:**

| Betrag | Verhältnis zum größten Betrag |
|---|---:|
| Zurückgeholt 422,48 € | 100 % |
| Offen 400,00 € | 94,68 % |
| Abgelehnt 0,00 € | 0 % |

**[E] Den Ausdruck „Rückhol-Konto“ würde ich als Markenidee behalten, im Produkt aber vorsichtig einsetzen.** Restitu führt kein Bankkonto und verwahrt kein Geld. „Ihre Akten“ als Überschrift und „Zurückgeholt“ als Bilanzwert sind präziser.

Außerdem muss in der echten App erkennbar sein, ob ein Betrag manuell eingetragen oder durch einen Beleg bestätigt wurde. „Gespart“ und „zurückgeholt“ sind ebenfalls nicht dasselbe.

---

#### Bildschirm 6 – Bezahlseite: **6-b Kostenlos gegen Plus**

| Kriterium | Begründung |
|---|---|
| A | Die dauerhaft kostenlose Leistung ist ebenso konkret beschrieben wie das kostenpflichtige Angebot. |
| B | Die Tabelle beantwortet unmittelbar die entscheidende Kaufentscheidung: Reicht mir Gratis? |
| C | Die Bezahlseite beginnt mit dem tatsächlichen Bedarf, nicht mit Verlustangst oder einer konstruierten Sparsumme. |
| D | Etwas sachlicher und dichter als 6-a, dafür sehr gut vergleichbar. |
| E | Nutzer mit mehreren Fällen sehen einen nachvollziehbaren Grund für Plus. Nutzer ohne diesen Bedarf werden nicht in ein unnötiges Probeabo gedrängt. |
| F | Klare Laufzeit und Verlängerung, sichtbare kostenlose Alternative und Wiederherstellung. Tatsächliche StoreKit-Integration bleibt erforderlich. |

**[S] Preisrechnung:**

| Modell | Kosten |
|---|---:|
| Monat | 2,99 € |
| Zwölf einzelne Monate | 35,88 € |
| Jahr | 19,99 € |
| Rechnerischer Monatswert des Jahresabos | 1,67 € |
| Differenz bei zwölf Monaten Nutzung | 15,89 € |
| Rechnerischer Jahresvorteil | 44,29 % |

Das Jahresabo ist ab dem siebten bezahlten Nutzungsmonat günstiger als die entsprechende Zahl einzelner Monatszahlungen. Das ist eine belastbare Preisargumentation. Eine ausgedachte Provisionsersparnis ist es nicht.

**[E] Ich würde die Monatsauswahl in 6-b für den ersten Test beibehalten und gegen die Jahresvorauswahl aus 6-a testen.** Ohne Daten behaupte ich nicht, welche Voreinstellung mehr nachhaltigen Umsatz erzielt.

Bewertet werden sollten nicht nur Probeabo-Abschlüsse, sondern insbesondere:

1. Übergang vom Probeabo zur ersten Zahlung.
2. Tatsächliche weitere Nutzung nach der ersten Zahlung.
3. Verlängerungs- und Erstattungsverhalten.
4. Anteil der zahlenden Nutzer mit mindestens zwei aktiven Fällen.
5. Beschwerden über unerwartete Abbuchungen.

### 3.4 Abgrenzung zum beschriebenen Marktführer

Auch die sechs geforderten Aufbau-Punkte sind im Auftrag nicht einzeln definiert. Deshalb verwende ich für die verlangte Prüfung diese sechs sichtbaren Strukturmerkmale:

1. Einstieg und primäres Informationsobjekt.
2. Anordnung der Inhalte.
3. Betragsdarstellung.
4. Hauptaktion.
5. Verfahrens- und Vertrauensdarstellung.
6. Navigation beziehungsweise Interaktionsfolge.

**[E] Vergleichsgrundlage ist ausschließlich die im Auftrag enthaltene Beschreibung von Catch und Settlemate, keine aktuelle unabhängige Sichtprüfung.**

| Variante | Abweichende Aufbau-Punkte | Wesentliche Differenz |
|---|---|---|
| 1-a | 1, 2, 3, 4, 5, 6 | Persönliche Frist vor fremdem Angebot |
| 1-b | 1, 2, 4, 5, 6 | Vorgangspfad statt Katalog |
| 2-a | 1, 3, 4, 5, 6 | Bedingte Einzelberechnung |
| 2-b | 1, 2, 3, 4, 5, 6 | Sichtbare Schwellenprüfung |
| 3-a | 1, 2, 3, 4, 5 | Sachregister statt Prämienkarten |
| 3-b | 1, 2, 3, 4, 5, 6 | Lebenssituation und Vorprüfung |
| 4-a | 1, 2, 3, 4, 5, 6 | Amtliche Formularfelder statt Vermittlung |
| 4-b | 1, 2, 3, 4, 5, 6 | Eigener Brief statt Fremdeinreichung |
| 5-a | 1, 2, 3, 4, 5 | Tatsächliche Zahlungsbilanz |
| 5-b | 1, 2, 3, 4, 5 | Persönlicher Eingangsverlauf |
| 6-a | 1, 3, 4, 5 | Gesamtpreis und kostenlose Alternative |
| 6-b | 1, 2, 3, 4, 5 | Leistungsentscheidung statt Prämienverkauf |

Alle Varianten erreichen auf dieser Grundlage mindestens drei eigenständige Strukturpunkte. Das ist eine begründete Entwurfsprüfung, keine Garantie gegen einen späteren Einwand wegen Ähnlichkeit.

### 3.5 Endentscheidung

| Bildschirm | Bauen | Entscheidendes Element |
|---|---|---|
| 1. Fristen | **1-a** | Heute und die nächste konkrete Handlung |
| 2. Prüfen | **2-b** | Nachvollziehbare Schwellenprüfung |
| 3. Verfahren | **3-a** | Durchsuchbares Verbraucherregister |
| 4. Fall-Detail | **4-a** | Feldweise kopierbare Angaben |
| 5. Akten | **5-a** | Maßstäbliche Rückhol-Bilanz |
| 6. Bezahlseite | **6-b** | Ehrlicher Funktionsvergleich |

### Abschließendes Urteil als Abo-Berater

**[E] Das Produkt ist überzeugender als sein bisheriges Abomodell.** Das ist der zentrale Befund.

Der größte Denkfehler im Soll-Konzept ist die Annahme, zusätzliche Fahrgastrechte lösten automatisch das Problem der seltenen Nutzung. Auch erhebliche Flug- oder Bahnverspätungen sind für viele Verbraucher kein regelmäßiges Ereignis. Zwei selten benötigte Funktionen ergeben noch keine belastbare Abogewohnheit.

Der zweite Denkfehler wäre, diesen Mangel mit einer aggressiveren Bezahlseite ausgleichen zu wollen.

**[G] App-Store-Einordnung:** Apple verlangt meines Wissens für automatisch verlängernde Abonnements einen fortlaufenden Nutzen, insbesondere im Rahmen von Guideline 3.1.2. Eine einmalige Anspruchsberechnung mit anschließendem Standardbrief ist dafür eine schwache Grundlage. Laufend gepflegte Verfahrensdaten, aktualisierte Fristen, aktive Fallverwaltung und wiederkehrende Erinnerungen sind deutlich plausibler. Auch die Eigenständigkeit gegenüber anderen Apps im Portfolio ist unter den Gesichtspunkten von 4.3 relevant. Beides ist vor Einreichung anhand der dann geltenden Originalrichtlinien zu prüfen.

Meine Freigabe wäre deshalb an drei Bedingungen geknüpft:

| Priorität | Bedingung |
|---|---|
| **1. Recht** | Belastbare Prüfung der individualisierten Anspruchsbewertung, Textgenerierung und Fristberechnung vor dem vollständigen Bau. |
| **2. Produkt** | Ein realer Nutzer schafft den vorgegebenen Zwei-Minuten-Test mit einem bestätigten amtlichen Verfahren und versteht anschließend eindeutig, dass er selbst handeln muss. |
| **3. Geschäftsmodell** | Nachweis, dass Nutzer für fortlaufende Fallpflege zahlen wollen – nicht bloß aus Versehen nach einem siebentägigen Probeabo. |

**Meine Entscheidung: Restitu in der Kombination 1-a / 2-b / 3-a / 4-a / 5-a / 6-b prototypisieren.** Keine Stempel, keine Provisionsvergleiche, keine Prämienjagd. Die stärkste Positionierung lautet:

> **Restitu zeigt Ihnen, was möglich ist, was noch fehlt und was Sie als Nächstes tun können. Ohne Provision.**
