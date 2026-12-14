# Gegenlesen: frage-design-satzbuch-2

Stand: 2026-12-14 22:40 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-satzbuch-2-auftrag.md · geschätzte Kosten: 0.81 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

**Urteilsgrundlage**

- **[Sicher]** Die Vorgaben des Inhabers und die im Auftrag beschriebenen Eigenschaften von Hevy. Die drei folgenden Entwürfe sind eigenständige Gestaltungsvorschläge.
- **[Gedächtnis]** Hevys weitere Gestaltung, die Verfügbarkeit der genannten Schriften bei Google Fonts und deren freie Lizenzierung. Keine aktuelle Prüfung der App-Versionen oder Lizenzdateien.
- **[Entwurf]** Sämtliche Farbwerte, Maße, Markenzeichen und Gestaltungssysteme sind meine Festlegungen.
- **[Schätzung]** Differenzierung, Modernität und erwartete Gebrauchstauglichkeit. Keine Nutzertests oder vorgetäuschten Messwerte.

Eine wichtige Abgrenzung vorweg: **Leichtigkeit entsteht nicht dadurch, dass sämtliche Texte grau und sämtliche Striche dünn werden.** Im laufenden Krafttraining müssen Gewicht, Wiederholungen und Bestätigung auch bei schlechter Beleuchtung und körperlicher Anstrengung sofort erkennbar sein. Die Zurückhaltung gehört in die Umgebung, nicht in die Bedienbarkeit.

Die HTML-Beispiele sind jeweils eigenständige, statische Dokumente mit zwei untereinanderstehenden 390-Pixel-Bildschirmen. Ausschließlich Inline-CSS und eingebettete SVGs, keine externen Abhängigkeiten. Für die exakte Typografie müssen die angegebenen Schriften lokal verfügbar sein; andernfalls greifen die angegebenen Ersatzschriften.

---

# Grundstil A — Takt

## 1. Name und Idee

**Takt** — Krafttraining als wiederkehrender persönlicher Rhythmus: ruhige Flächen, präzise Abstände und feine Verbindungen zwischen den Einheiten machen Kontinuität sichtbar, ohne sportliche Härte zu inszenieren.

Die Anmutung liegt zwischen hochwertiger Gesundheits-App und einem sehr aufgeräumten persönlichen Kalender. Charakter entsteht durch Petrol, viel Luft und die eigens entwickelte Rhythmusdarstellung.

## 2. Farbwerte

| Rolle | Hell | Dunkel |
|---|---|---|
| Hintergrund | `#F4F8F9` | `#101819` |
| Fläche | `#FFFFFF` | `#192426` |
| Linie | `#E1EAEB` | `#2B393B` |
| Text | `#142426` | `#EDF6F5` |
| Text leise | `#657779` | `#9CAFB0` |
| Akzent – Petrol | `#006E63` | `#63D9C5` |
| Akzentfläche – Mint | `#E1F5F0` | `#183D37` |
| Rekord/Hinweis | `#9B6300` | `#EBC277` |

**Dunkelmodus:** tiefes, entsättigtes Petrolgrau statt reinem Schwarz; Mint bleibt auf aktive Bedienelemente beschränkt.

**Farbdisziplin:** Kein mintfarbener Seitenhintergrund, keine dekorativen Farbverläufe. Petrol kennzeichnet ausschließlich Handlungen, aktuellen Stand und die eigene Trainingsspur.

## 3. Schriftpaar und Formensprache

| Element | Festlegung |
|---|---|
| Überschriften | Manrope Medium 500, SemiBold 600 |
| Fließtext | Inter Regular 400, Medium 500 |
| Zahlen | Inter Light 300, ersatzweise Regular 400, tabellarische Ziffern |
| Große Trainingswerte | 60–64 px |
| Seitentitel | 32 px, leicht negative Laufweite |
| Übungsname | 28 px |
| Normaltext | 16 px |
| Sekundärtext | 13–14 px |
| Große Flächen | 26 px Radius |
| Kleine Flächen | 16 px Radius |
| −/+ | Kreis, 52 × 52 px |
| Bestätigung | Kreis, 64 × 64 px |
| Schatten | `0 6px 24px rgba(28,65,66,.045)` |
| Linien | 1 px, keine dunklen Umrandungen |

**Entscheidung:** Eine einzige große Fokusfläche. Keine vier ineinandergeschachtelten Karten für Übung, Gewicht, Wiederholungen und Pause.

## 4. Eigenes Markenzeichen: die Taktspur

Eine zweizeilige Wochenansicht:

- Obere Punktreihe: Trainingstage der Vorwoche.
- Untere Punktreihe: Trainingstage dieser Woche.
- Eine dünne Verbindung führt vom ersten Training der Vorwoche zum ersten dieser Woche, vom zweiten zum zweiten usw.
- Nicht absolvierte Trainings werden nicht als rote Fehlstellen dargestellt.

Damit wird beispielsweise unmittelbar sichtbar: Letzte Woche Montag und Mittwoch, diese Woche Dienstag und Freitag. Der Rhythmus hat sich verschoben, ist aber nicht abgerissen.

Das ist eine andere Aussage als ein Zielring oder eine gewöhnliche Kalender-Streak.

**Abstand zu Hevy:**

| Merkmal | Eigenständige Lösung |
|---|---|
| Farbe | Petrol/Mint statt Blau |
| Schrift | Manrope/Inter mit ausgeprägt leichten Zahlen |
| Formen | Große, weiche Einzeloberfläche und kreisförmige Eingaben |
| Symbole | Verbundene Trainingspunkte als wiederkehrende Zeichensprache |
| Startanordnung | Wochenvergleich als Hauptinhalt, darunter offene Chronik |
| Wortwahl | „Deine Woche“, „Takt“, „Einheit“, „Satz abhaken“ |

**[Schätzung]** Gestalterisch 5–6 von 6 Merkmalen eigenständig. Strukturell insbesondere Wochenvergleich, Chronik ohne Karten-Feed, vertikale Satzeingabe und getrennte Abschlusszone. Die exakte Abwesenheit einer ähnlichen Darstellung bei der aktuellen Hevy-Version ist nicht verifiziert.

## 5. HTML-Beispiel — laufendes Training und Verlauf

```html
<!doctype html>
<html lang="de">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Takt — Training und Verlauf</title>
</head>
<body style="margin:0;background:#DCE5E7;font-family:Inter,-apple-system,BlinkMacSystemFont,'Segoe UI',sans-serif;color:#142426;-webkit-font-smoothing:antialiased;">

<main style="width:390px;margin:0 auto;display:flex;flex-direction:column;gap:24px;">

  <!-- Bildschirm 1: Laufendes Training -->
  <section style="width:390px;min-height:844px;box-sizing:border-box;background:#F4F8F9;padding:28px 20px 24px;display:flex;flex-direction:column;">

    <header style="display:flex;align-items:center;justify-content:space-between;">
      <button aria-label="Training minimieren" style="width:44px;height:44px;border:0;border-radius:50%;background:#FFFFFF;color:#142426;display:grid;place-items:center;">
        <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">
          <path d="M6 9l6 6 6-6"/>
        </svg>
      </button>
      <div style="text-align:center;">
        <div style="font-size:15px;font-weight:500;">Unterkörper A</div>
        <div style="font-size:13px;color:#657779;margin-top:4px;font-variant-numeric:tabular-nums;">18:42 min</div>
      </div>
      <button aria-label="Weitere Optionen" style="width:44px;height:44px;border:0;border-radius:50%;background:#FFFFFF;color:#142426;display:grid;place-items:center;">
        <svg width="22" height="22" viewBox="0 0 24 24" fill="currentColor">
          <circle cx="5" cy="12" r="1.6"/>
          <circle cx="12" cy="12" r="1.6"/>
          <circle cx="19" cy="12" r="1.6"/>
        </svg>
      </button>
    </header>

    <div style="display:flex;align-items:center;justify-content:space-between;margin:32px 5px 14px;font-size:14px;">
      <span style="color:#657779;">Übung 2 von 5</span>
      <span style="color:#006E63;font-weight:500;">Alle Übungen →</span>
    </div>

    <article style="background:#FFFFFF;border-radius:26px;padding:25px 22px 23px;box-shadow:0 6px 24px rgba(28,65,66,.045);">

      <div style="display:flex;align-items:center;justify-content:space-between;">
        <span style="color:#006E63;font-weight:500;font-size:15px;">Satz 2 von 4</span>
        <svg width="98" height="24" viewBox="0 0 98 24" aria-label="Ein Satz abgeschlossen, zweiter Satz aktiv">
          <path d="M9 12H89" stroke="#E1EAEB" stroke-width="1.5"/>
          <path d="M9 12H36" stroke="#006E63" stroke-width="1.5"/>
          <circle cx="9" cy="12" r="5" fill="#006E63"/>
          <circle cx="36" cy="12" r="8" fill="#E1F5F0"/>
          <circle cx="36" cy="12" r="5" stroke="#006E63" stroke-width="1.7" fill="#FFFFFF"/>
          <circle cx="63" cy="12" r="4" fill="#DCE7E8"/>
          <circle cx="89" cy="12" r="4" fill="#DCE7E8"/>
        </svg>
      </div>

      <h1 style="font-family:Manrope,Inter,sans-serif;font-size:29px;font-weight:600;letter-spacing:-1px;margin:14px 0 8px;">Kniebeuge</h1>
      <div style="display:flex;align-items:center;gap:7px;font-size:14px;color:#657779;">
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
          <path d="M3 11a9 9 0 1 1 2 7M3 5v6h6M12 7v5l3 2"/>
        </svg>
        Letztes Mal 80 kg × 5
      </div>

      <div style="margin-top:34px;text-align:center;color:#657779;font-size:14px;">Gewicht in kg</div>

      <div style="display:grid;grid-template-columns:52px 1fr 52px;align-items:center;margin-top:7px;">
        <button aria-label="Gewicht verringern" style="width:52px;height:52px;border:0;border-radius:50%;background:#F0F5F6;color:#142426;font:300 29px Inter,sans-serif;">−</button>
        <div style="text-align:center;font-size:64px;font-weight:300;line-height:1.15;letter-spacing:-3px;font-variant-numeric:tabular-nums;">80</div>
        <button aria-label="Gewicht erhöhen" style="width:52px;height:52px;border:0;border-radius:50%;background:#E1F5F0;color:#006E63;font:300 29px Inter,sans-serif;">+</button>
      </div>

      <div style="height:1px;background:#E1EAEB;margin:25px 3px 23px;"></div>

      <div style="text-align:center;color:#657779;font-size:14px;">Wiederholungen</div>

      <div style="display:grid;grid-template-columns:52px 1fr 52px;align-items:center;margin-top:7px;">
        <button aria-label="Wiederholungen verringern" style="width:52px;height:52px;border:0;border-radius:50%;background:#F0F5F6;color:#142426;font:300 29px Inter,sans-serif;">−</button>
        <div style="text-align:center;font-size:64px;font-weight:300;line-height:1.15;letter-spacing:-3px;font-variant-numeric:tabular-nums;">5</div>
        <button aria-label="Wiederholungen erhöhen" style="width:52px;height:52px;border:0;border-radius:50%;background:#E1F5F0;color:#006E63;font:300 29px Inter,sans-serif;">+</button>
      </div>

      <div style="display:flex;align-items:center;justify-content:center;gap:12px;margin-top:31px;">
        <button aria-label="Satz 2 abhaken" style="width:64px;height:64px;display:grid;place-items:center;border-radius:50%;border:0;background:#006E63;color:#FFFFFF;box-shadow:0 5px 12px rgba(0,110,99,.15);">
          <svg width="30" height="30" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M5 12l4.5 4.5L19 7"/>
          </svg>
        </button>
        <span style="font-weight:500;font-size:16px;color:#006E63;">Satz abhaken</span>
      </div>
    </article>

    <div style="flex:1;min-height:24px;"></div>

    <footer style="padding:16px 6px 9px;display:flex;align-items:center;justify-content:space-between;border-top:1px solid #E1EAEB;">
      <div style="display:flex;align-items:center;gap:14px;">
        <div style="width:44px;height:44px;border-radius:50%;background:#E1F5F0;display:grid;place-items:center;color:#006E63;">
          <svg width="23" height="23" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round">
            <circle cx="12" cy="14" r="8"/>
            <path d="M10 2h4M12 6V2M12 14V9M18 8l2-2"/>
          </svg>
        </div>
        <div>
          <div style="color:#657779;font-size:13px;margin-bottom:3px;">Pause nach dem Satz</div>
          <div style="font-size:28px;font-weight:400;letter-spacing:-1px;font-variant-numeric:tabular-nums;">1:30</div>
        </div>
      </div>
      <button style="background:none;border:0;color:#006E63;font:500 14px Inter,sans-serif;min-height:44px;">Ändern</button>
    </footer>

  </section>

  <!-- Bildschirm 2: Verlauf -->
  <section style="width:390px;min-height:844px;box-sizing:border-box;background:#F4F8F9;padding:38px 20px 18px;display:flex;flex-direction:column;">

    <header style="display:flex;justify-content:space-between;align-items:center;">
      <div>
        <div style="font-size:14px;color:#657779;">Freitag, 16. Mai</div>
        <h1 style="font-family:Manrope,Inter,sans-serif;font-size:32px;font-weight:600;letter-spacing:-1.3px;margin:7px 0 0;">Deine Woche</h1>
      </div>
      <div style="width:44px;height:44px;background:#E1F5F0;border-radius:50%;color:#006E63;display:grid;place-items:center;font-size:15px;font-weight:500;">LM</div>
    </header>

    <article style="background:#FFFFFF;border-radius:26px;margin-top:25px;padding:23px 20px 21px;box-shadow:0 6px 24px rgba(28,65,66,.045);">
      <div style="display:flex;align-items:baseline;justify-content:space-between;">
        <div>
          <span style="font-size:54px;font-weight:300;letter-spacing:-2.5px;">2</span>
          <span style="color:#657779;font-size:17px;margin-left:3px;">von 3 Einheiten</span>
        </div>
        <span style="font-size:13px;color:#006E63;">Wochenziel</span>
      </div>

      <div style="font-size:15px;margin:5px 0 19px;">Noch eine Einheit bis zum Ziel.</div>

      <svg width="100%" height="111" viewBox="0 0 310 111" role="img" aria-label="Vorwoche Montag, Mittwoch, Samstag. Diese Woche Dienstag und Freitag.">
        <g font-family="Inter,sans-serif" font-size="12" text-anchor="middle" fill="#657779">
          <text x="15" y="13">Mo</text>
          <text x="61" y="13">Di</text>
          <text x="107" y="13">Mi</text>
          <text x="153" y="13">Do</text>
          <text x="199" y="13" fill="#006E63" font-weight="600">Fr</text>
          <text x="245" y="13">Sa</text>
          <text x="291" y="13">So</text>
        </g>

        <path d="M15 42H291M15 91H291" stroke="#E1EAEB" stroke-width="1"/>

        <g fill="#E1EAEB">
          <circle cx="15" cy="42" r="2.5"/><circle cx="61" cy="42" r="2.5"/>
          <circle cx="107" cy="42" r="2.5"/><circle cx="153" cy="42" r="2.5"/>
          <circle cx="199" cy="42" r="2.5"/><circle cx="245" cy="42" r="2.5"/>
          <circle cx="291" cy="42" r="2.5"/>
          <circle cx="15" cy="91" r="2.5"/><circle cx="61" cy="91" r="2.5"/>
          <circle cx="107" cy="91" r="2.5"/><circle cx="153" cy="91" r="2.5"/>
          <circle cx="199" cy="91" r="2.5"/><circle cx="245" cy="91" r="2.5"/>
          <circle cx="291" cy="91" r="2.5"/>
        </g>

        <path d="M15 42C15 68 61 65 61 91M107 42C107 68 199 65 199 91" fill="none" stroke="#8BC8BA" stroke-width="1.8"/>

        <g fill="#FFFFFF" stroke="#91A7A8" stroke-width="1.6">
          <circle cx="15" cy="42" r="5"/>
          <circle cx="107" cy="42" r="5"/>
          <circle cx="245" cy="42" r="5"/>
        </g>

        <circle cx="199" cy="91" r="13" fill="#E1F5F0"/>
        <circle cx="61" cy="91" r="6" fill="#006E63"/>
        <circle cx="199" cy="91" r="6" fill="#006E63"/>
      </svg>

      <div style="display:flex;align-items:center;gap:22px;color:#657779;font-size:12px;margin-top:8px;">
        <span style="display:flex;align-items:center;gap:6px;">
          <i style="width:8px;height:8px;border:1.5px solid #91A7A8;border-radius:50%;"></i>Vorwoche
        </span>
        <span style="display:flex;align-items:center;gap:6px;">
          <i style="width:9px;height:9px;background:#006E63;border-radius:50%;"></i>Diese Woche
        </span>
      </div>
    </article>

    <div style="display:flex;align-items:center;justify-content:space-between;margin:32px 3px 7px;">
      <h2 style="font-family:Manrope,Inter,sans-serif;font-weight:600;font-size:21px;letter-spacing:-.5px;margin:0;">Letzte Einheiten</h2>
      <span style="font-size:14px;color:#006E63;">Alle →</span>
    </div>

    <div style="padding:0 3px;">
      <div style="display:flex;align-items:center;gap:16px;padding:19px 0;border-bottom:1px solid #E1EAEB;">
        <div style="width:34px;text-align:center;color:#657779;font-size:12px;">Fr<div style="font-size:22px;font-weight:400;color:#142426;margin-top:2px;">16</div></div>
        <div style="flex:1;">
          <div style="font-size:16px;font-weight:500;">Unterkörper A</div>
          <div style="color:#657779;font-size:13px;margin-top:5px;">46 min · 5 Übungen</div>
        </div>
        <span style="font-size:23px;color:#91A7A8;">›</span>
      </div>

      <div style="display:flex;align-items:center;gap:16px;padding:19px 0;border-bottom:1px solid #E1EAEB;">
        <div style="width:34px;text-align:center;color:#657779;font-size:12px;">Di<div style="font-size:22px;font-weight:400;color:#142426;margin-top:2px;">13</div></div>
        <div style="flex:1;">
          <div style="font-size:16px;font-weight:500;">Oberkörper</div>
          <div style="color:#657779;font-size:13px;margin-top:5px;">52 min · 6 Übungen</div>
        </div>
        <span style="font-size:23px;color:#91A7A8;">›</span>
      </div>

      <div style="display:flex;align-items:center;gap:16px;padding:19px 0;">
        <div style="width:34px;text-align:center;color:#657779;font-size:12px;">Sa<div style="font-size:22px;font-weight:400;color:#142426;margin-top:2px;">10</div></div>
        <div style="flex:1;">
          <div style="font-size:16px;font-weight:500;">Unterkörper B</div>
          <div style="color:#657779;font-size:13px;margin-top:5px;">41 min · 4 Übungen</div>
        </div>
        <span style="font-size:23px;color:#91A7A8;">›</span>
      </div>
    </div>

    <div style="flex:1;min-height:24px;"></div>

    <nav style="display:flex;justify-content:space-around;padding:15px 0 7px;border-top:1px solid #E1EAEB;font-size:12px;">
      <div style="display:flex;flex-direction:column;align-items:center;gap:6px;color:#006E63;font-weight:500;">
        <svg width="25" height="25" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7">
          <path d="M4 6C4 12 12 12 12 18M12 6C12 12 20 12 20 18"/>
          <circle cx="4" cy="6" r="2"/><circle cx="12" cy="6" r="2"/>
          <circle cx="12" cy="18" r="2" fill="currentColor"/><circle cx="20" cy="18" r="2" fill="currentColor"/>
        </svg>
        Verlauf
      </div>
      <div style="display:flex;flex-direction:column;align-items:center;gap:6px;color:#657779;">
        <svg width="25" height="25" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round">
          <rect x="4" y="3" width="16" height="18" rx="5"/>
          <path d="M8 9h8M8 14h5"/>
        </svg>
        Training
      </div>
      <div style="display:flex;flex-direction:column;align-items:center;gap:6px;color:#657779;">
        <svg width="25" height="25" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round">
          <circle cx="12" cy="8" r="4"/><path d="M4 21c0-5 3-7 8-7s8 2 8 7"/>
        </svg>
        Ich
      </div>
    </nav>

  </section>
</main>
</body>
</html>
```

**Strenge Kritik am eigenen Entwurf:** Takt ist sehr zugänglich, aber Petrol und weiße Rundkarten allein sind noch keine Marke. Ohne Taktspur, charakteristische Typografie und konsequent reduzierte Flächenanzahl könnte daraus eine austauschbare Gesundheits-App werden. Die Taktspur muss außerdem verständlich bleiben, wenn jemand fünfmal pro Woche trainiert.

---

# Grundstil B — Lot

## 1. Name und Idee

**Lot** — Krafttraining als präzises, persönliches Messen: Gewichte, Wiederholungen und Fortschritte stehen in einem offenen typografischen Raster, dessen feste Bezugslinien selbst kleine Steigerungen sichtbar machen.

Das ist der sachlichste der drei Entwürfe. Keine Wellness-Optik, keine Sportwerbung, keine allgegenwärtigen Karten. Eher ein hochwertig gestaltetes digitales Messinstrument.

## 2. Farbwerte

| Rolle | Hell | Dunkel |
|---|---|---|
| Hintergrund | `#FFFFFF` | `#131519` |
| Fläche | `#F5F7FA` | `#1C1F25` |
| Linie | `#E4E7ED` | `#30343D` |
| Text | `#1A1D25` | `#F1F3F7` |
| Text leise | `#68707E` | `#A4ACBA` |
| Akzent – Beere | `#A12B50` | `#FF91B3` |
| Akzentfläche | `#FBEFF3` | `#422432` |
| Rekord/Hinweis | `#087565` | `#69D5BD` |

**Dunkelmodus:** neutrales, leicht kühles Anthrazit; die Bezugslinien bleiben erkennbar, die Akzentfarbe wird heller und deutlich weniger flächenhaft eingesetzt.

**Farbdisziplin:** Der Beerenton ist kein allgemeiner Dekorationsfarbton. Er zeigt den aktuellen Satz, die aktive Referenz und die nächste relevante Handlung. Grün erscheint ausschließlich bei tatsächlichen Leistungsverbesserungen.

## 3. Schriftpaar und Formensprache

| Element | Festlegung |
|---|---|
| Überschriften | Instrument Sans Medium 500, SemiBold 600 |
| Fließtext | Source Sans 3 Regular 400, Medium 500 |
| Zahlen | Source Sans 3 Light 300, tabellarische Ziffern |
| Große Trainingswerte | 76 px |
| Seitentitel | 34 px |
| Übungsname | 36 px |
| Normaltext | 17 px |
| Sekundärtext | 14 px |
| Große Flächen | 18 px Radius, selten eingesetzt |
| Bedienelemente | 14–16 px Radius |
| −/+ | 58 × 54 px |
| Bestätigung | 60 × 60 px, weich gerundetes Quadrat |
| Schatten | Keine |
| Linien | 1 px, strukturell eingesetzt |

**Entscheidung:** Die Fokus-Karte ist hier eine funktionale Einheit, kein sichtbarer Kasten. Der komplette weiße Bildschirm bildet die Fokusfläche. Gewicht und Wiederholungen stehen gleichzeitig und gleichberechtigt nebeneinander.

Das ist bewusster Widerspruch zur verbreiteten Annahme, jeder zusammengehörige Inhalt benötige einen eigenen Hintergrund.

## 4. Eigenes Markenzeichen: das Lastlot

Ein vertikales Vergleichsdiagramm für eine ausgewählte Wiederholungszahl.

Beispiel Kniebeuge, genau fünf Wiederholungen:

- Die senkrechte Bezugslinie entspricht 80 kg.
- Jede horizontale Zeile entspricht einem Trainingstag.
- Pro Tag wird der schwerste tatsächlich absolvierte Satz mit genau fünf Wiederholungen gezeigt.
- Punkte links vom Lot liegen darunter, Punkte rechts darüber.
- Der Abstand entspricht der tatsächlichen Gewichtsdifferenz.

So kann der Nutzer ohne Interpretation einer geschätzten Maximalkraft erkennen: Wo stehe ich bei vergleichbarer Leistung?

**Wichtig:** Keine Vermischung eines Satzes mit drei Wiederholungen und eines Satzes mit zehn Wiederholungen. Keine vorgetäuschte Präzision durch eine undurchsichtige Leistungskennzahl.

**Abstand zu Hevy:**

| Merkmal | Eigenständige Lösung |
|---|---|
| Farbe | Weiß, kühles Grau und Beere |
| Schrift | Offene, unterschiedlich große Messziffern |
| Formen | Flächenloses Raster statt Karten-Feed |
| Symbole | Lotlinie, Messpunkte, offene Vergleichszeichen |
| Startanordnung | Großes verbliebenes Wochenziel, anschließend datierte Textchronik |
| Wortwahl | „Noch eine Einheit“, „Bezugsgewicht“, „Vergleich“, „Satz eintragen“ |

**[Schätzung]** Gestalterisch 5–6 von 6 Merkmalen eigenständig. Strukturell eigenständig durch typografischen Zieleinstieg, Chronik ohne Karten, zweispaltigen Fokus, getrennte Abschlusszeile und vertikalen Übungsvergleich.

## 5. HTML-Beispiel — laufendes Training und Übungsstatistik

```html
<!doctype html>
<html lang="de">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Lot — Training und Übung</title>
</head>
<body style="margin:0;background:#E2E6ED;font-family:'Source Sans 3',-apple-system,BlinkMacSystemFont,'Segoe UI',sans-serif;color:#1A1D25;-webkit-font-smoothing:antialiased;">

<main style="width:390px;margin:0 auto;display:flex;flex-direction:column;gap:24px;">

  <!-- Bildschirm 1: Laufendes Training -->
  <section style="width:390px;min-height:844px;background:#FFFFFF;padding:27px 24px 27px;box-sizing:border-box;display:flex;flex-direction:column;">

    <header style="display:flex;align-items:center;justify-content:space-between;">
      <button aria-label="Training minimieren" style="width:44px;height:44px;background:none;border:0;padding:0;display:flex;align-items:center;color:#1A1D25;">
        <svg width="25" height="25" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
          <path d="M5 9l7 7 7-7"/>
        </svg>
      </button>
      <span style="font-size:16px;font-weight:500;">Unterkörper A</span>
      <span style="font-size:15px;color:#68707E;font-variant-numeric:tabular-nums;">18:42</span>
    </header>

    <div style="margin-top:39px;display:flex;align-items:center;justify-content:space-between;">
      <span style="color:#68707E;font-size:15px;">Übung 2 von 5</span>
      <button style="border:0;background:none;color:#A12B50;font:500 15px 'Source Sans 3',sans-serif;padding:0;">Übungen ansehen</button>
    </div>

    <h1 style="font-family:'Instrument Sans',sans-serif;font-size:36px;font-weight:500;letter-spacing:-1.5px;line-height:1.15;margin:12px 0 14px;">Kniebeuge</h1>

    <div style="font-size:16px;color:#68707E;">
      Letztes Mal <span style="color:#1A1D25;font-weight:500;">80 kg × 5</span>
    </div>

    <div style="margin-top:34px;display:flex;align-items:center;justify-content:space-between;border-top:1px solid #E4E7ED;padding-top:19px;">
      <span style="font-size:17px;font-weight:500;color:#A12B50;">Satz 2 von 4</span>
      <svg width="112" height="28" viewBox="0 0 112 28" aria-label="Erster Satz abgeschlossen, zweiter Satz aktiv">
        <path d="M5 15H107" stroke="#E4E7ED" stroke-width="1"/>
        <path d="M10 8v14" stroke="#1A1D25" stroke-width="1.7" stroke-linecap="round"/>
        <path d="M41 3v22" stroke="#A12B50" stroke-width="2" stroke-linecap="round"/>
        <path d="M72 10v10M103 10v10" stroke="#C4C9D3" stroke-width="1.5" stroke-linecap="round"/>
        <circle cx="41" cy="15" r="4" fill="#A12B50"/>
      </svg>
    </div>

    <div style="display:grid;grid-template-columns:1fr 1px 1fr;align-items:stretch;margin-top:43px;">

      <div style="padding-right:15px;text-align:center;">
        <div style="font-size:16px;color:#68707E;">Gewicht · kg</div>
        <div style="font-size:76px;font-weight:300;letter-spacing:-3.5px;line-height:1.15;margin:11px 0 23px;font-variant-numeric:tabular-nums;">80</div>

        <div style="display:flex;justify-content:center;gap:10px;">
          <button aria-label="Gewicht verringern" style="width:58px;height:54px;background:#F5F7FA;border:0;color:#1A1D25;border-radius:15px;font:300 30px 'Source Sans 3',sans-serif;">−</button>
          <button aria-label="Gewicht erhöhen" style="width:58px;height:54px;background:#F5F7FA;border:0;color:#1A1D25;border-radius:15px;font:300 30px 'Source Sans 3',sans-serif;">+</button>
        </div>
      </div>

      <div style="background:#E4E7ED;"></div>

      <div style="padding-left:15px;text-align:center;">
        <div style="font-size:16px;color:#68707E;">Wiederholungen</div>
        <div style="font-size:76px;font-weight:300;letter-spacing:-3.5px;line-height:1.15;margin:11px 0 23px;font-variant-numeric:tabular-nums;">5</div>

        <div style="display:flex;justify-content:center;gap:10px;">
          <button aria-label="Wiederholungen verringern" style="width:58px;height:54px;background:#F5F7FA;border:0;color:#1A1D25;border-radius:15px;font:300 30px 'Source Sans 3',sans-serif;">−</button>
          <button aria-label="Wiederholungen erhöhen" style="width:58px;height:54px;background:#F5F7FA;border:0;color:#1A1D25;border-radius:15px;font:300 30px 'Source Sans 3',sans-serif;">+</button>
        </div>
      </div>
    </div>

    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:37px;padding:19px 0;border-top:1px solid #E4E7ED;">
      <span style="font-size:15px;color:#68707E;">Satz 1</span>
      <div style="display:flex;align-items:center;gap:12px;font-size:17px;">
        80 kg × 5
        <svg width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="#087565" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round">
          <path d="M5 12l4.5 4.5L19 7"/>
        </svg>
      </div>
    </div>

    <div style="flex:1;min-height:23px;"></div>

    <div style="display:flex;justify-content:space-between;align-items:center;padding:10px 0 24px;">
      <div>
        <div style="font-family:'Instrument Sans',sans-serif;font-size:21px;font-weight:500;letter-spacing:-.5px;">Satz eintragen</div>
        <div style="font-size:15px;color:#68707E;margin-top:5px;">80 kg × 5 Wiederholungen</div>
      </div>
      <button aria-label="Satz 2 eintragen" style="width:60px;height:60px;border-radius:18px;background:#A12B50;color:#FFFFFF;border:0;display:grid;place-items:center;">
        <svg width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
          <path d="M5 12l4.5 4.5L19 7"/>
        </svg>
      </button>
    </div>

    <footer style="border-top:1px solid #E4E7ED;padding-top:21px;display:flex;justify-content:space-between;align-items:center;">
      <div style="display:flex;gap:10px;align-items:center;color:#68707E;">
        <svg width="23" height="23" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round">
          <circle cx="12" cy="14" r="8"/>
          <path d="M10 2h4M12 6V2M12 14l3-4"/>
        </svg>
        <span style="font-size:16px;">Pause danach</span>
      </div>
      <button style="background:none;border:0;padding:0;min-height:44px;color:#1A1D25;font:300 31px 'Source Sans 3',sans-serif;letter-spacing:-1px;font-variant-numeric:tabular-nums;">1:30 <span style="font-size:20px;color:#68707E;">›</span></button>
    </footer>

  </section>

  <!-- Bildschirm 2: Übung -->
  <section style="width:390px;min-height:844px;background:#FFFFFF;padding:27px 24px 26px;box-sizing:border-box;display:flex;flex-direction:column;">

    <header style="display:flex;justify-content:space-between;align-items:center;">
      <button style="display:flex;align-items:center;gap:6px;background:none;border:0;min-height:44px;color:#68707E;font:400 16px 'Source Sans 3',sans-serif;padding:0;">
        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
          <path d="M15 5l-7 7 7 7"/>
        </svg>
        Übungen
      </button>
      <button aria-label="Optionen" style="background:none;border:0;width:44px;height:44px;font-size:22px;color:#1A1D25;">···</button>
    </header>

    <h1 style="font-family:'Instrument Sans',sans-serif;font-size:35px;letter-spacing:-1.4px;font-weight:500;margin:24px 0 7px;">Kniebeuge</h1>
    <div style="font-size:15px;color:#68707E;">Langhantel · 12 Einheiten</div>

    <div style="display:flex;gap:27px;margin-top:28px;border-bottom:1px solid #E4E7ED;font-size:16px;">
      <span style="color:#A12B50;font-weight:500;border-bottom:1.5px solid #A12B50;padding-bottom:12px;">Vergleich</span>
      <span style="color:#68707E;padding-bottom:12px;">Verlauf</span>
      <span style="color:#68707E;padding-bottom:12px;">Rekorde</span>
    </div>

    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:26px;">
      <span style="color:#68707E;font-size:15px;">Schwerster Satz mit</span>
      <button style="background:#F5F7FA;border:0;color:#1A1D25;border-radius:13px;min-height:44px;padding:0 13px;font:500 15px 'Source Sans 3',sans-serif;">5 Wiederholungen⌄</button>
    </div>

    <div style="display:flex;align-items:baseline;gap:7px;margin-top:17px;">
      <span style="font-size:61px;font-weight:300;letter-spacing:-3px;">82,5</span>
      <span style="font-size:24px;font-weight:300;">kg</span>
      <span style="font-size:15px;color:#087565;margin-left:auto;">Bestwert</span>
    </div>

    <div style="font-size:15px;color:#68707E;margin-top:2px;">15. Mai · 2,5 kg über dem Bezugsgewicht</div>

    <div style="display:flex;align-items:center;justify-content:space-between;margin:31px 0 13px;">
      <h2 style="font-family:'Instrument Sans',sans-serif;font-size:20px;font-weight:500;letter-spacing:-.5px;margin:0;">Lastlot</h2>
      <span style="font-size:14px;color:#A12B50;">Bezug: 80 kg</span>
    </div>

    <svg width="342" height="259" viewBox="0 0 342 259" role="img" aria-label="Fünf Wiederholungen: 19. Mai 80 kg, 15. Mai 82,5 kg, 12. Mai 77,5 kg, 8. Mai 75 kg.">
      <g font-family="Source Sans 3,sans-serif" font-size="12" fill="#68707E" text-anchor="middle">
        <text x="92" y="15">75</text>
        <text x="145" y="15">77,5</text>
        <text x="198" y="15" fill="#A12B50" font-weight="600">80</text>
        <text x="251" y="15">82,5</text>
      </g>

      <path d="M92 27V244M145 27V244M251 27V244" stroke="#EEF0F4" stroke-width="1" stroke-dasharray="2 5"/>
      <path d="M198 27V244" stroke="#A12B50" stroke-width="1.3"/>

      <g stroke="#E4E7ED" stroke-width="1">
        <path d="M76 53H267"/>
        <path d="M76 108H267"/>
        <path d="M76 163H267"/>
        <path d="M76 218H267"/>
      </g>

      <g font-family="Source Sans 3,sans-serif" font-size="14" fill="#68707E">
        <text x="0" y="58">19. Mai</text>
        <text x="0" y="113">15. Mai</text>
        <text x="0" y="168">12. Mai</text>
        <text x="0" y="223">08. Mai</text>
      </g>

      <path d="M198 108H251" stroke="#087565" stroke-width="1.5"/>
      <path d="M145 163H198M92 218H198" stroke="#9FA8B7" stroke-width="1.5"/>

      <circle cx="198" cy="53" r="10" fill="#FBEFF3"/>
      <circle cx="198" cy="53" r="5" fill="#A12B50"/>
      <circle cx="251" cy="108" r="5.5" fill="#087565"/>
      <circle cx="145" cy="163" r="5" fill="#68707E"/>
      <circle cx="92" cy="218" r="5" fill="#68707E"/>

      <g font-family="Source Sans 3,sans-serif" font-size="16" text-anchor="end" fill="#1A1D25">
        <text x="340" y="58">80 kg</text>
        <text x="340" y="113" fill="#087565">82,5 kg</text>
        <text x="340" y="168">77,5 kg</text>
        <text x="340" y="223">75 kg</text>
      </g>
    </svg>

    <div style="border-top:1px solid #E4E7ED;padding-top:17px;display:flex;justify-content:space-between;align-items:center;">
      <div>
        <div style="font-size:15px;color:#68707E;">Seit dem 8. Mai</div>
        <div style="font-size:22px;font-weight:400;color:#087565;margin-top:4px;">+5 kg bei 5 Wdh.</div>
      </div>
      <button style="border:0;background:none;min-height:44px;color:#A12B50;font:500 15px 'Source Sans 3',sans-serif;">Zeitraum ändern</button>
    </div>

  </section>
</main>
</body>
</html>
```

**Strenge Kritik am eigenen Entwurf:** Lot ist am weitesten vom typischen Fitness-App-Design entfernt. Es ist zugleich der Entwurf mit dem größten Risiko, zu nüchtern und nach einem Statistikwerkzeug auszusehen. Besonders die zweispaltige Eingabe muss mit `127,5 kg`, dreistelligen Wiederholungszahlen und vergrößerten Systemschriften getestet werden. Die Schriftgröße muss bei Bedarf adaptiv sinken oder die Anordnung wechseln.

---

# Grundstil C — Bogen

## 1. Name und Idee

**Bogen** — Jeder Satz hinterlässt eine kleine, individuelle Kurve; aus der Abfolge dieser Kurven entsteht eine lesbare Signatur des eigenen Trainings.

Die Grundwirkung ist hell, freundlich und ausgesprochen reduziert. Statt klassischer Fitness-Symbolik entsteht Wiedererkennung durch eine einfache, aus den tatsächlichen Trainingsdaten abgeleitete Zeichensprache.

## 2. Farbwerte

| Rolle | Hell | Dunkel |
|---|---|---|
| Hintergrund | `#F3F6FA` | `#101419` |
| Fläche | `#FFFFFF` | `#1A2028` |
| Linie | `#E3E8EF` | `#303945` |
| Text | `#19212D` | `#F1F5FA` |
| Text leise | `#657285` | `#A1ADBE` |
| Akzent – Orange | `#BE450F` | `#FF9562` |
| Akzentfläche – Eisgrau | `#EBEFF5` | `#26303D` |
| Rekord/Hinweis | `#087467` | `#65D7C5` |

**Dunkelmodus:** bläuliches Graphit mit warmer, punktueller Aktivfarbe; kein leuchtender orangefarbener Flächenhintergrund.

**Farbdisziplin:** Die Hauptaktion bleibt nahezu schwarz auf Weiß. Orange markiert ausschließlich den gegenwärtigen Satz und die aktive Position in Diagrammen. Dadurch ist der Stil auch ohne Orange erkennbar.

## 3. Schriftpaar und Formensprache

| Element | Festlegung |
|---|---|
| Überschriften | Plus Jakarta Sans Medium 500, SemiBold 600 |
| Fließtext | Outfit Regular 400, Medium 500 |
| Zahlen | Outfit Light 300, Regular 400 |
| Große Trainingswerte | 68 px |
| Seitentitel | 31 px |
| Übungsname | 30 px |
| Normaltext | 16 px |
| Sekundärtext | 14 px |
| Große Flächen | 30 px Radius |
| Kleine Flächen | 18 px Radius |
| −/+ | Kreis, 48 × 48 px |
| Bestätigung | Kreis, 66 × 66 px |
| Schatten | `0 8px 28px rgba(27,42,67,.045)` |
| Diagramme | 1,5–2 px Linien mit runden Enden |

**Entscheidung:** Die große Darstellung `80 × 5` wird zentral zum visuellen Gegenstand. Sie wird nicht aus einer Tabellenzeile abgeleitet. Oberhalb der Zahlen stehen die Plus-Tasten, unterhalb die Minus-Tasten.

Das ist stärker gestaltet als die übliche Eingabe, aber auch die Variante, deren Bedienbarkeit am kritischsten geprüft werden muss.

## 4. Eigenes Markenzeichen: der Satzbogen

Ein Satz entspricht einem offenen Bogen mit fester Breite.

- Die Höhe des Bogens entspricht der Zahl der Wiederholungen.
- Unter jedem abgeschlossenen Bogen steht der exakte Wert.
- Der aktuelle Satz wird als unterbrochener orangefarbener Bogen dargestellt.
- Kommende Sätze haben lediglich eine kurze, helle Grundlinie.
- Abgeschlossene Sätze erscheinen als durchgezogene dunkle Bögen.

Beispiel: Kniebeuge mit `5 / 5 / 4 / 4` Wiederholungen erzeugt eine kleine Folge von zwei höheren und zwei niedrigeren Bögen.

Dieselbe Form kann in der laufenden Übung, der letzten Einheit, im Übungsverlauf und als vereinfachtes App-Symbol auftreten.

**Produktregel:** Die Höhen müssen innerhalb eines Vergleichs dieselbe Skala haben. Bei stark unterschiedlichen Wiederholungsbereichen darf die App nicht stillschweigend irreführend skalieren. Gewichte müssen separat lesbar bleiben.

**Abstand zu Hevy:**

| Merkmal | Eigenständige Lösung |
|---|---|
| Farbe | Fast monochrome Oberfläche mit sparsamem Orange |
| Schrift | Geometrische, offene Zahlen aus Outfit |
| Formen | Große zusammenhängende Fokusfläche und frei stehende Bögen |
| Symbole | Wiederholungsbögen als eigene Bildsprache |
| Startanordnung | Letzte tatsächliche Leistung als Einstieg, anschließend Wochenziel und Chronik |
| Wortwahl | „Dein letzter Satz“, „Satz fertig“, „Heute“, „Im Blick“ |

**[Schätzung]** Gestalterisch 5–6 von 6 Merkmalen eigenständig. Strukturell eigenständig durch leistungsbezogenen Start, anders positioniertes Wochenziel, Bogenvergleich, vertikale Stellglieder und gekoppelte Abschluss-/Pausenzone.

## 5. HTML-Beispiel — laufendes Training und Verlauf

```html
<!doctype html>
<html lang="de">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Bogen — Training und Verlauf</title>
</head>
<body style="margin:0;background:#DCE3ED;font-family:Outfit,-apple-system,BlinkMacSystemFont,'Segoe UI',sans-serif;color:#19212D;-webkit-font-smoothing:antialiased;">

<main style="width:390px;margin:0 auto;display:flex;flex-direction:column;gap:24px;">

  <!-- Bildschirm 1: Laufendes Training -->
  <section style="width:390px;min-height:844px;background:#F3F6FA;padding:28px 18px 24px;box-sizing:border-box;display:flex;flex-direction:column;">

    <header style="display:flex;align-items:center;justify-content:space-between;padding:0 4px;">
      <button aria-label="Training minimieren" style="width:44px;height:44px;border:0;border-radius:50%;background:#FFFFFF;color:#19212D;display:grid;place-items:center;">
        <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
          <path d="M6 9l6 6 6-6"/>
        </svg>
      </button>

      <div style="text-align:center;">
        <div style="font-size:16px;font-weight:500;">Unterkörper A</div>
        <div style="color:#657285;font-size:13px;margin-top:4px;">18:42 min · Übung 2 von 5</div>
      </div>

      <button aria-label="Übungsübersicht" style="width:44px;height:44px;border:0;border-radius:50%;background:#FFFFFF;color:#19212D;display:grid;place-items:center;">
        <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round">
          <path d="M8 6h12M8 12h9M8 18h12"/>
          <circle cx="4" cy="6" r="1" fill="currentColor"/>
          <circle cx="4" cy="12" r="1" fill="currentColor"/>
          <circle cx="4" cy="18" r="1" fill="currentColor"/>
        </svg>
      </button>
    </header>

    <article style="background:#FFFFFF;margin-top:25px;border-radius:30px;padding:27px 23px 25px;box-shadow:0 8px 28px rgba(27,42,67,.045);">

      <div style="display:flex;align-items:center;justify-content:space-between;">
        <span style="font-size:15px;color:#BE450F;font-weight:500;">Satz 2 von 4</span>
        <button aria-label="Information zur Übung" style="border:0;border-radius:50%;width:28px;height:28px;background:#F3F6FA;color:#657285;font:400 16px Outfit,sans-serif;">i</button>
      </div>

      <h1 style="font-family:'Plus Jakarta Sans',sans-serif;font-size:30px;letter-spacing:-1.1px;font-weight:600;margin:9px 0 8px;">Kniebeuge</h1>

      <div style="font-size:15px;color:#657285;">Letztes Mal 80 kg × 5</div>

      <svg width="100%" height="83" viewBox="0 0 308 83" role="img" aria-label="Satz eins mit fünf Wiederholungen abgeschlossen. Satz zwei mit fünf Wiederholungen in Bearbeitung.">
        <path d="M5 51H303" stroke="#EBEFF5" stroke-width="1"/>
        <path d="M5 51C5 8 67 8 67 51" fill="none" stroke="#19212D" stroke-width="2" stroke-linecap="round"/>
        <path d="M84 51C84 8 146 8 146 51" fill="none" stroke="#BE450F" stroke-width="2" stroke-dasharray="4 4" stroke-linecap="round"/>
        <path d="M163 51h62M242 51h61" fill="none" stroke="#D5DDE8" stroke-width="1.5" stroke-linecap="round"/>
        <circle cx="5" cy="51" r="2.5" fill="#19212D"/>
        <circle cx="67" cy="51" r="2.5" fill="#19212D"/>
        <circle cx="84" cy="51" r="2.5" fill="#BE450F"/>
        <circle cx="146" cy="51" r="2.5" fill="#BE450F"/>
        <g font-family="Outfit,sans-serif" font-size="13" text-anchor="middle">
          <text x="36" y="73" fill="#19212D">5 Wdh.</text>
          <text x="115" y="73" fill="#BE450F">Jetzt</text>
          <text x="194" y="73" fill="#657285">3</text>
          <text x="273" y="73" fill="#657285">4</text>
        </g>
      </svg>

      <div style="height:1px;background:#E3E8EF;margin:12px 0 25px;"></div>

      <div style="display:grid;grid-template-columns:1fr 34px 1fr;align-items:center;text-align:center;">

        <div style="display:flex;flex-direction:column;align-items:center;">
          <div style="font-size:14px;color:#657285;margin-bottom:14px;">Gewicht · kg</div>
          <button aria-label="Gewicht erhöhen" style="width:48px;height:48px;background:#EBEFF5;border:0;border-radius:50%;color:#19212D;font:300 29px Outfit,sans-serif;">+</button>
          <div style="font-size:68px;font-weight:300;letter-spacing:-3px;line-height:1.12;margin:12px 0 15px;font-variant-numeric:tabular-nums;">80</div>
          <button aria-label="Gewicht verringern" style="width:48px;height:48px;background:#F3F6FA;border:0;border-radius:50%;color:#19212D;font:300 29px Outfit,sans-serif;">−</button>
        </div>

        <div style="color:#9BA7B8;font-size:32px;font-weight:300;margin-top:30px;">×</div>

        <div style="display:flex;flex-direction:column;align-items:center;">
          <div style="font-size:14px;color:#657285;margin-bottom:14px;">Wiederholungen</div>
          <button aria-label="Wiederholungen erhöhen" style="width:48px;height:48px;background:#EBEFF5;border:0;border-radius:50%;color:#19212D;font:300 29px Outfit,sans-serif;">+</button>
          <div style="font-size:68px;font-weight:300;letter-spacing:-3px;line-height:1.12;margin:12px 0 15px;font-variant-numeric:tabular-nums;">5</div>
          <button aria-label="Wiederholungen verringern" style="width:48px;height:48px;background:#F3F6FA;border:0;border-radius:50%;color:#19212D;font:300 29px Outfit,sans-serif;">−</button>
        </div>

      </div>

      <div style="font-size:14px;color:#657285;text-align:center;margin-top:25px;">Wert antippen, um ihn einzugeben</div>
    </article>

    <div style="flex:1;min-height:23px;"></div>

    <footer style="display:flex;justify-content:space-between;align-items:center;padding:0 12px 9px;">

      <div style="display:flex;flex-direction:column;gap:5px;">
        <span style="font-size:14px;color:#657285;">Pause danach</span>
        <button aria-label="Pausendauer einstellen" style="display:flex;align-items:center;gap:8px;border:0;background:none;padding:0;color:#19212D;font:300 34px Outfit,sans-serif;letter-spacing:-1px;font-variant-numeric:tabular-nums;">
          1:30
          <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="#657285" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
            <path d="M6 9l6 6 6-6"/>
          </svg>
        </button>
      </div>

      <button aria-label="Satz 2 abschließen" style="display:flex;align-items:center;gap:12px;background:none;border:0;padding:0;color:#19212D;font:500 17px Outfit,sans-serif;">
        Satz fertig
        <span style="display:grid;place-items:center;width:66px;height:66px;border-radius:50%;background:#19212D;color:#FFFFFF;">
          <svg width="31" height="31" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round">
            <path d="M5 12l4.5 4.5L19 7"/>
          </svg>
        </span>
      </button>

    </footer>

    <div style="display:flex;justify-content:center;align-items:center;gap:5px;font-size:14px;color:#657285;margin-top:17px;">
      Danach: <span style="color:#19212D;">Kniebeuge · Satz 3</span>
    </div>

  </section>

  <!-- Bildschirm 2: Verlauf -->
  <section style="width:390px;min-height:844px;background:#F3F6FA;padding:36px 18px 19px;box-sizing:border-box;display:flex;flex-direction:column;">

    <header style="display:flex;align-items:center;justify-content:space-between;padding:0 5px;">
      <div>
        <div style="font-size:14px;color:#657285;">Freitag, 16. Mai</div>
        <h1 style="font-family:'Plus Jakarta Sans',sans-serif;font-weight:600;font-size:31px;letter-spacing:-1.3px;margin:6px 0 0;">Dein Verlauf</h1>
      </div>

      <svg width="51" height="35" viewBox="0 0 51 35" aria-label="Bogen">
        <path d="M2 28C2 8 15 8 15 28M19 28C19 0 32 0 32 28" stroke="#19212D" stroke-width="2" fill="none" stroke-linecap="round"/>
        <path d="M36 28C36 12 49 12 49 28" stroke="#BE450F" stroke-width="2" fill="none" stroke-linecap="round"/>
      </svg>
    </header>

    <article style="background:#FFFFFF;border-radius:30px;margin-top:25px;padding:23px 22px 20px;box-shadow:0 8px 28px rgba(27,42,67,.045);">

      <div style="display:flex;justify-content:space-between;align-items:center;">
        <span style="font-size:14px;color:#657285;">Heute · Unterkörper A</span>
        <span style="font-size:14px;color:#657285;">46 min</span>
      </div>

      <div style="display:flex;align-items:center;justify-content:space-between;margin-top:18px;">
        <h2 style="font-family:'Plus Jakarta Sans',sans-serif;font-size:24px;font-weight:600;letter-spacing:-.8px;margin:0;">Kniebeuge</h2>
        <span style="font-size:22px;font-weight:300;">80 kg</span>
      </div>

      <svg width="100%" height="111" viewBox="0 0 310 111" role="img" aria-label="Vier Sätze mit 80 Kilogramm: fünf, fünf, vier und vier Wiederholungen.">
        <path d="M5 75H305" stroke="#E3E8EF" stroke-width="1"/>
        <g fill="none" stroke-width="2" stroke-linecap="round">
          <path d="M5 75C5 -5 66 -5 66 75" stroke="#19212D"/>
          <path d="M84 75C84 -5 145 -5 145 75" stroke="#19212D"/>
          <path d="M163 75C163 11 224 11 224 75" stroke="#19212D"/>
          <path d="M242 75C242 11 303 11 303 75" stroke="#BE450F"/>
        </g>
        <g fill="#19212D">
          <circle cx="5" cy="75" r="2.5"/><circle cx="66" cy="75" r="2.5"/>
          <circle cx="84" cy="75" r="2.5"/><circle cx="145" cy="75" r="2.5"/>
          <circle cx="163" cy="75" r="2.5"/><circle cx="224" cy="75" r="2.5"/>
        </g>
        <g fill="#BE450F">
          <circle cx="242" cy="75" r="2.5"/><circle cx="303" cy="75" r="2.5"/>
        </g>
        <g text-anchor="middle" fill="#19212D" font-family="Outfit,sans-serif" font-size="15">
          <text x="35" y="100">5</text>
          <text x="114" y="100">5</text>
          <text x="193" y="100">4</text>
          <text x="272" y="100" fill="#BE450F">4</text>
        </g>
      </svg>

      <div style="display:flex;justify-content:space-between;align-items:center;color:#657285;font-size:14px;margin-top:8px;">
        <span>4 Sätze · 18 Wiederholungen</span>
        <span style="color:#19212D;">Details →</span>
      </div>

      <div style="border-top:1px solid #E3E8EF;margin-top:18px;padding-top:15px;display:flex;justify-content:space-between;align-items:center;">
        <span style="font-size:15px;">Weitere 4 Übungen</span>
        <span style="color:#657285;font-size:21px;">›</span>
      </div>

    </article>

    <div style="padding:0 6px;margin-top:28px;">
      <div style="display:flex;justify-content:space-between;align-items:center;">
        <div>
          <div style="font-size:15px;color:#657285;">Wochenziel</div>
          <div style="font-size:23px;letter-spacing:-.5px;margin-top:5px;">
            <span style="font-weight:500;">2</span> von 3 Trainings
          </div>
        </div>
        <svg width="107" height="47" viewBox="0 0 107 47" aria-label="Zwei von drei Trainings abgeschlossen">
          <path d="M2 39C2 0 31 0 31 39M39 39C39 0 68 0 68 39" fill="none" stroke="#19212D" stroke-width="2" stroke-linecap="round"/>
          <path d="M76 39C76 0 105 0 105 39" fill="none" stroke="#A8B4C4" stroke-width="1.7" stroke-dasharray="3 4" stroke-linecap="round"/>
        </svg>
      </div>

      <div style="display:flex;justify-content:space-between;align-items:center;margin-top:29px;">
        <h2 style="font-family:'Plus Jakarta Sans',sans-serif;font-size:20px;letter-spacing:-.5px;font-weight:600;margin:0;">Davor</h2>
        <span style="font-size:14px;color:#657285;">Alle ansehen →</span>
      </div>

      <div style="padding:17px 0;display:flex;align-items:center;justify-content:space-between;border-bottom:1px solid #E3E8EF;">
        <div>
          <div style="font-size:17px;font-weight:500;">Oberkörper</div>
          <div style="color:#657285;font-size:14px;margin-top:4px;">Dienstag · 6 Übungen</div>
        </div>
        <span style="font-size:17px;font-weight:400;">52 min</span>
      </div>

      <div style="padding:17px 0;display:flex;align-items:center;justify-content:space-between;">
        <div>
          <div style="font-size:17px;font-weight:500;">Unterkörper B</div>
          <div style="color:#657285;font-size:14px;margin-top:4px;">10. Mai · 4 Übungen</div>
        </div>
        <span style="font-size:17px;font-weight:400;">41 min</span>
      </div>
    </div>

    <div style="flex:1;min-height:19px;"></div>

    <nav style="display:flex;justify-content:space-around;padding:13px 0 5px;border-top:1px solid #E3E8EF;font-size:13px;">
      <div style="display:flex;flex-direction:column;align-items:center;gap:5px;color:#19212D;font-weight:500;">
        <svg width="26" height="26" viewBox="0 0 26 26" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round">
          <path d="M2 20C2 7 8 7 8 20M10 20C10 0 16 0 16 20"/>
          <path d="M18 20C18 9 24 9 24 20" stroke="#BE450F"/>
        </svg>
        Verlauf
      </div>
      <div style="display:flex;flex-direction:column;align-items:center;gap:5px;color:#657285;">
        <svg width="26" height="26" viewBox="0 0 26 26" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round">
          <rect x="4" y="4" width="18" height="18" rx="6"/>
          <path d="M13 9v8M9 13h8"/>
        </svg>
        Training
      </div>
      <div style="display:flex;flex-direction:column;align-items:center;gap:5px;color:#657285;">
        <svg width="26" height="26" viewBox="0 0 26 26" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round">
          <circle cx="13" cy="8" r="4"/><path d="M5 22c0-4 3-7 8-7s8 3 8 7"/>
        </svg>
        Ich
      </div>
    </nav>

  </section>
</main>
</body>
</html>
```

**Strenge Kritik am eigenen Entwurf:** Der Satzbogen ist das stärkste visuelle Markenzeichen der drei Entwürfe, aber nicht automatisch das beste Diagramm. Zwei Probleme sind real:

1. Fünf und sechs Wiederholungen lassen sich anhand der Bogenhöhe allein schlechter unterscheiden als anhand einer Zahl.
2. Die gleiche Bogenform bezeichnet in der Übung Wiederholungen, beim Wochenziel dagegen absolvierte Einheiten. Diese Doppeldeutigkeit würde ich vor einer Veröffentlichung beseitigen. Das Wochenziel sollte dann eine eigenständige, typografische Darstellung erhalten.

Die Bögen dürfen nie zur Verpflichtung werden, jeden Bildschirm mit Kurven zu dekorieren.

---

# Platz 1 — Takt

## Vergleich und Entscheidung

**[Schätzung]** Bewertungsmatrix als fachliches Gestaltungsurteil, nicht als empirisches Testergebnis. Skala 1–10.

| Kriterium | Takt | Lot | Bogen |
|---|---:|---:|---:|
| Leichtigkeit und Modernität | **9** | 9 | **9** |
| Nähe zur gewünschten Cal-AI-Anmutung | **9** | 7 | **9** |
| Eigenständigkeit gegenüber Hevy | 8 | **9** | **9** |
| Unmittelbare Bedienbarkeit im Training | **9** | 8 | 7 |
| Lesbarkeit bei körperlicher Anstrengung | **9** | 8 | 8 |
| Wiedererkennbarkeit | 8 | 8 | **10** |
| Nutzwert des Markenzeichens | 8 | **9** | 7 |
| Übertragbarkeit auf alle fünf Bildschirmtypen | **9** | 8 | 8 |
| Risiko eines austauschbaren KI-Entwurfs | Mittel | **Gering** | Gering |
| Risiko einer komplizierten Bedienung | **Gering** | Gering | Mittel |
| **Gesamturteil** | **Platz 1** | **Platz 2** | **Platz 3** |

## Prüfung des Mindestabstands zu Hevy

Der Auftrag nennt für die Gestaltung sechs Kriterien, für den Aufbau jedoch keine sechs konkreten Vergleichsmerkmale. Ich verwende deshalb für den Aufbau folgende eigenständige Prüfliste, statt eine objektiv geprüfte Übereinstimmungszahl vorzutäuschen.

| Aufbaukriterium | Takt | Lot | Bogen |
|---|---|---|---|
| 1. Einstieg der Startseite | Wochenrhythmus | Verbleibendes Ziel | Letzte konkrete Leistung |
| 2. Darstellung Wochenziel | Verbundene Trainingspunkte | Typografische Aussage | Offene Bogenfolge |
| 3. Darstellung vergangener Trainings | Datierte offene Chronik | Textregister | Ausgewählte Übung und Kurzchronik |
| 4. Eingabe des aktuellen Satzes | Zwei vertikale Eingabezeilen | Zwei parallele Eingabespalten | Große Multiplikationsdarstellung |
| 5. Abschluss und Pause | Getrennte Bereiche | Abschlusszeile und Zeitzeile | Gemeinsame untere Bedienzone |
| 6. Charakteristische Statistik | Wochenvergleich | Vertikaler Gewichtsvergleich | Wiederholungsprofil |

**[Schätzung]** Alle drei Entwürfe bieten ausreichend strukturelle Eigenständigkeit, um den geforderten Mindestabstand plausibel zu erreichen. Eine verbindliche Aussage „mindestens 4/6 und 3/6 erfüllt“ erfordert allerdings aktuelle, vergleichbare Hevy-Bildschirme. Insbesondere Schrift und Wortwahl würde ich ohne diesen Vergleich nicht als sicher bestandene Kriterien zählen.

## Warum Takt gewinnt

**1. Die wichtigste Handlung ist am besten gelöst.**

Eine Krafttrainings-App wird nicht primär durch den schönsten Statistikbildschirm gut. Sie wird gut, wenn der Nutzer zwischen zwei anstrengenden Sätzen ohne Nachdenken den richtigen Wert ändern und bestätigen kann.

Bei Takt sind Gewicht und Wiederholungen eindeutig getrennt. Beide Minus-Tasten liegen links, beide Plus-Tasten rechts. Der Haken besitzt eine eigene Position. Es gibt wenig Interpretationsarbeit.

**2. Der Stil verträgt reale, unordentliche Daten.**

`82,5 kg`, `127,5 kg`, zwölf Wiederholungen, längere Übungsnamen und unterschiedliche Satzanzahlen sind keine Sonderfälle. Die vertikale Anordnung lässt dafür mehr Platz als die beiden anderen Entwürfe.

**3. Die gewünschte Leichtigkeit bleibt auch bei mehr Funktionen erhalten.**

| Bildschirm | Umsetzung im Stil Takt |
|---|---|
| Verlauf | Taktspur, Wochenziel, offene Trainingschronik |
| Training | Eine hervorgehobene nächste Routine, darunter schlichte Routinenliste |
| Laufendes Training | Eine Fokusfläche, große Zahlen, separate Pausen-Uhr |
| Übung | Große letzte Leistung, feines Vergleichsdiagramm, datierte Satzhistorie |
| Ich | Wenige große Kennzahlen, Trainingsrhythmus und persönliche Bestleistungen |

**4. Die Markensprache hat eine inhaltliche Grundlage.**

Takt steht für Wiederkehr und persönliche Beständigkeit. Das funktioniert für Anfänger genauso wie für erfahrene Kraftsportler. Die App muss weder Lautstärke noch Härte noch künstliche Motivation inszenieren.

## Was ich vor der Freigabe bei Takt noch ändern würde

- Den gesamten Bereich „Satz abhaken“ einschließlich Beschriftung zu einer gemeinsamen Trefferfläche machen.
- Die großen Trainingsziffern auf einem echten iPhone mit Gewicht 300 und 400 vergleichen. Im Zweifel **400 statt 300**.
- Die Taktspur gegen eine einfachere Wochenansicht testen. Wenn Nutzer die Verbindungen nicht unmittelbar verstehen, vereinfachen – nicht durch ein Tutorial retten.
- Sicherstellen, dass die Pausen-Uhr nach der Bestätigung klar vom Zustand „vorgesehene Pausendauer“ in den laufenden Countdown wechselt.
- Keine weiteren dekorativen Karten hinzufügen. Der verfügbare Weißraum ist ein Teil der Gestaltung und keine ungenutzte Werbefläche für zusätzliche Funktionen.
- Für die häufigste Trainingseingabe keine Animation vorsehen, die den nächsten Bedienvorgang verzögert.

## Abschließende Selbstprüfung

| Prüffrage | Takt | Lot | Bogen |
|---|---|---|---|
| Leicht & modern wie eine aktuelle Spitzen-App? | **Ja** | **Ja** | **Ja** |
| Sieht nach KI-Standard aus? | **Nein, sofern konsequent umgesetzt** | **Nein** | **Nein** |
| Gefahr eines gewöhnlichen Komponentenbaukastens? | Mittel | Gering | Gering |
| Beige, Creme, Sand oder Papier? | Nein | Nein | Nein |
| Dunkles Hauptdesign? | Nein | Nein | Nein |
| Dicke Fortschrittsbalken oder schwere Rahmen? | Nein | Nein | Nein |
| Retro-, Stempel- oder Etikettenästhetik? | Nein | Nein | Nein |
| Schmuckschrift oder Serifenschrift? | Nein | Nein | Nein |
| Lila Verläufe, Glitzer oder andere KI-Klischees? | Nein | Nein | Nein |
| Eigenständiges, produktbezogenes Markenzeichen? | Ja | Ja | Ja |

**Mein ehrliches Schlussurteil:** Takt ist der beste Grundstil für das tatsächliche Produkt. Lot ist der interessanteste Gegenentwurf, falls mehr Eigenständigkeit und weniger Gesundheits-App-Anmutung gewünscht werden. Bogen besitzt das größte Potenzial für ein unverwechselbares Markenzeichen, verlangt aber mehr gestalterische und ergonomische Disziplin.

Ich würde **Takt als vollständiges Gestaltungssystem weiterentwickeln**, nicht aus allen drei Stilen die vermeintlich schönsten Einzelteile zusammensetzen. Genau diese Mischung führt häufig zurück zu dem uneinheitlichen, übergestalteten Eindruck, den der Inhaber gerade loswerden möchte.
