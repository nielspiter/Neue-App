# Gegenlesen: frage-prio-design-vpn-entwurf-2

Stand: 2026-12-14 22:10 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-vpn-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-vpn-soll.md docs/qualitaet/gegenlesen/eingabe/design-vpn/m-1.jpg docs/qualitaet/gegenlesen/eingabe/design-vpn/m-2.jpg docs/qualitaet/gegenlesen/eingabe/design-vpn/m-3.jpg docs/qualitaet/gegenlesen/eingabe/design-vpn/m-4.jpg docs/qualitaet/gegenlesen/eingabe/design-vpn/m-5.jpg docs/qualitaet/gegenlesen/eingabe/design-vpn/m-6.jpg docs/qualitaet/gegenlesen/eingabe/design-vpn/m-7.jpg · geschätzte Kosten: 0.98 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Drei leichte, eigenständige Grundstile

**Kennzeichnung für die gesamte Ausarbeitung:**

- **[Sicher]** Vorgaben des Auftrags, unmittelbar aus den vorgelegten Bildschirmbildern ersichtliche Unterschiede und Eigenschaften der gelieferten Entwürfe.
- **[Gedächtnis]** Kenntnisse über iOS, Apple-Regeln und technische Möglichkeiten, ohne aktuelle Live-Prüfung der Dokumentation.
- **[Schätzung]** Gestaltungsurteile, Produktentscheidungen, Bewertungen und erwartetes Nutzerverhalten.

Alle dargestellten WLAN-Namen, Messwerte, Verbindungszeiten und Datenmengen sind **Beispielinhalte**, keine tatsächlichen Messungen.

### Stil I – Luftlinie

**Inspiration:** Die Übersichtlichkeit einer modernen Mobilitäts-App, verbunden mit der ruhigen Präzision eines gut gestalteten persönlichen Finanzwerkzeugs.

**Schriftpaar:** Manrope für Überschriften und große Zahlen, DM Sans für Bedienoberfläche und Fließtext. Beide Google Fonts.

Reines Weiß, tiefes Petrol als einziger dominanter Farbakzent, ein helleres Türkis für Strecken und Messwerte. Der charakteristische Bestandteil ist eine feine, waagrechte Verbindungslinie mit eigens gezeichneten Stationen.

```css
:root {
  --bg: #FFFFFF;
  --fg: #19272E;
  --mute: #586972;
  --ac: #00736D;
  --ac2: #149E95;
  --warn: #B53B53;
  --on-ac: #FFFFFF;
  --card: #F3F7F8;
  --line: #DCE6E9;
  --hair: 1px;
  --radius: 16px;
  --stroke: 1.5px;
  --font: "DM Sans", sans-serif;
  --font-head: "Manrope", sans-serif;
  --font-mono: ui-monospace, monospace;
}
```

**Eigenheiten:**

- Strecken statt Sicherheitswappen.
- Große, überwiegend mittelschwere Zustandsangaben.
- Freie Weißflächen statt ineinandergeschachtelter Karten.
- Petrol bedeutet Handlung oder bestätigte Verbindung, nicht pauschal Sicherheit.
- Kleine technische Angaben mit gleich breiten Ziffern.

### Stil II – Höhenluft

**Inspiration:** Die präzise Typografie und offene Raumaufteilung eines modernen Wetterinstruments bei klarem Himmel.

**Schriftpaar:** Outfit für Überschriften und Zahlen, Figtree für Fließtext und Bedienelemente. Beide Google Fonts.

Kühles, fast weißes Grau, klares Azur als Akzent, weiße Flächen ohne Schatten. Etwas geometrischer und technischer als Luftlinie.

```css
:root {
  --bg: #F5F8FC;
  --fg: #222B35;
  --mute: #586777;
  --ac: #0968B2;
  --ac2: #3697CE;
  --warn: #B34439;
  --on-ac: #FFFFFF;
  --card: #FFFFFF;
  --line: #DCE4ED;
  --hair: 1px;
  --radius: 20px;
  --stroke: 1.5px;
  --font: "Figtree", sans-serif;
  --font-head: "Outfit", sans-serif;
  --font-mono: ui-monospace, monospace;
}
```

**Eigenheiten:**

- Große, leichte Zahlen mit geometrischen Rundungen.
- Getrennte weiße Arbeitsflächen auf sehr hellem Hintergrund.
- Streckendiagramme mit kleinen senkrechten Messstrichen.
- Besonders geeignet für detaillierte WLAN-Prüfungen und Verlaufsauswertungen.

**Schwäche [Schätzung]:** Blau ist im VPN-Markt bereits stark besetzt. Trotz anderer Typografie und Aufteilung wäre die farbliche Eigenständigkeit geringer.

### Stil III – Freiraum

**Inspiration:** Die großzügige, asymmetrische Gestaltung einer modernen Architektur- und Wohnungs-App mit bewusst zurückhaltender Farbigkeit.

**Schriftpaar:** Plus Jakarta Sans für Überschriften, Public Sans für Fließtext und Bedienoberfläche. Beide Google Fonts.

Reines Weiß, nahezu schwarzer Text mit kühlem Einschlag und ein kräftiges, aber sparsam verwendetes Himbeerrosa. Die Verbindungslinie ist hier besonders fein.

```css
:root {
  --bg: #FFFFFF;
  --fg: #25262E;
  --mute: #666775;
  --ac: #B52367;
  --ac2: #DB528D;
  --warn: #A34514;
  --on-ac: #FFFFFF;
  --card: #F6F7FA;
  --line: #E2E4EB;
  --hair: 1px;
  --radius: 12px;
  --stroke: 1.5px;
  --font: "Public Sans", sans-serif;
  --font-head: "Plus Jakarta Sans", sans-serif;
  --font-mono: ui-monospace, monospace;
}
```

**Eigenheiten:**

- Überschriften stehen häufig links, ergänzende Angaben rechts.
- Wenige gefüllte Flächen, überwiegend Text und Trennlinien.
- Zustand wird stärker über Typografie als über Farbe vermittelt.
- Eigener Charakter weit außerhalb der üblichen VPN-Optik.

**Schwäche [Schätzung]:** Das Himbeerrosa konkurriert leichter mit Warnmeldungen. Die Farblogik verlangt mehr Disziplin.

### Mein Favorit: Luftlinie

| Kriterium | Luftlinie | Höhenluft | Freiraum |
|---|---|---|---|
| Leichtigkeit | Sehr hoch | Sehr hoch | Sehr hoch |
| Eigenständigkeit im VPN-Markt | Hoch | Mittel | Sehr hoch |
| Verständliche Zustandsfarben | Sehr gut | Gut | Befriedigend |
| Passung zum eigenen Zuhause | Sehr gut | Gut | Gut |
| Eignung für lange Nutzung | Sehr gut | Sehr gut | Gut |
| Gesamturteil [Schätzung] | **Favorit** | Zweite Wahl | Mutige Alternative |

**Warum Luftlinie:** Homevia sollte nicht aussehen wie eine Sicherheitssoftware, die einem gerade Angst machen möchte. Es sollte aussehen wie ein Werkzeug, mit dem das eigene Zuhause unterwegs erreichbar bleibt. Petrol, Weiß und die bewusst gezeichnete Strecke leisten das ohne zusätzliche Erklärungen.

---

## 2. Vierzehn statische HTML-Entwürfe

Alle folgenden Entwürfe verwenden **Luftlinie** aus Abschnitt 1.

**Hinweise zur Darstellung:**

- Die Variablen des Favoriten einmal im übergeordneten Dokument definieren und die beiden Schriftfamilien dort bereitstellen.
- Jeder HTML-Block enthält genau einen äußeren Telefoncontainer. Keine externen Bilder, keine Skripte. Die kleinen Streckenzeichnungen sind unmittelbar eingebettetes SVG.
- Oben und unten bleibt Raum für die iOS-Systembereiche. Diese werden nicht als falsche Systemoberfläche nachgezeichnet.
- Die Bedienflächen sind statische Darstellungen. Die echten iOS-Bedienelemente, dynamischen Schriftgrößen und Sprachvarianten gehören in die Implementierung.
- Bewusst nur drei Hauptbereiche: **Start – Tagebuch – Einstellungen**. WLAN-Prüfung und Zuhause sind direkt vom Start zugänglich; Einrichtung und Kauf sind untergeordnete Abläufe.

**Wichtige fachliche Abweichung vom Soll [Gedächtnis]:** Weder eine erfolgreiche Namensauflösung noch ein erfolgreicher TCP-Verbindungsversuch beweist allein, dass der VPN-Tunnel zum Router funktionieren wird. Die Entwürfe unterscheiden daher zwischen gefundenem Heimnamen, bestätigter Erreichbarkeit und bestehendem Tunnel. „Geschützt“ wird nicht als pauschales Versprechen verwendet.

### 1-a Luftlinie: Die Strecke, das persönliche Ziel und drei verständliche WLAN-Aussagen ersetzen Weltkarte, zentralen Schnellknopf und Länderblatt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="height:100%;box-sizing:border-box;padding:55px 24px 34px;display:flex;flex-direction:column">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <div style="font-family:var(--font-head);font-size:23px;font-weight:650;letter-spacing:-.9px">Homevia</div>
      <div style="font-size:14px;color:var(--mute)">Auto-Schutz aus ›</div>
    </div>
    <div style="margin-top:39px;font-family:var(--font-head);font-size:38px;font-weight:450;letter-spacing:-1.6px;line-height:1.18">Nicht verbunden</div>
    <div style="font-size:16px;color:var(--mute);margin-top:9px">Dein Tunnel nach Wien ist aus.</div>
    <div style="margin:37px 3px 0">
      <svg viewBox="0 0 336 45" width="100%" height="45" fill="none" style="stroke:var(--fg);stroke-width:var(--stroke);stroke-linecap:round;stroke-linejoin:round">
        <path d="M47 22H145 M191 22H287" stroke-dasharray="4 6" style="stroke:var(--mute)"/>
        <rect x="15" y="5" width="20" height="34" rx="4"/>
        <path d="M22 34H28 M153 17Q168 3 183 17 M158 22Q168 13 178 22 M163 27Q168 22 173 27 M168 32V33"/>
        <path d="M297 20L311 8L325 20 M300 18V36H322V18 M308 36V26H314V36"/>
      </svg>
      <div style="display:flex;justify-content:space-between;font-size:14px;color:var(--mute);margin-top:5px">
        <span>Handy</span><span>WLAN</span><span>Zuhause</span>
      </div>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:29px;padding:16px 0;border-top:var(--hair) solid var(--line);border-bottom:var(--hair) solid var(--line)">
      <div>
        <div style="font-size:14px;color:var(--mute)">Dein Ziel</div>
        <div style="font-size:18px;font-weight:550;margin-top:4px">FRITZ!Box 7590 · Wien 7.</div>
      </div>
      <div style="font-size:15px;color:var(--ac)">Ändern ›</div>
    </div>
    <div style="margin-top:28px;display:flex;align-items:center;justify-content:space-between">
      <div style="font-size:18px;font-weight:600">Café am Naschmarkt</div>
      <div style="font-size:15px;color:var(--ac)">Prüfung ›</div>
    </div>
    <div style="font-size:16px;line-height:1.45;margin-top:13px">
      <div style="color:var(--warn);display:flex;gap:10px"><span>–</span><span>Offenes WLAN, nicht verschlüsselt.</span></div>
      <div style="display:flex;gap:10px;margin-top:8px"><span style="color:var(--ac)">✓</span><span>Keine Anmeldeseite erkannt.</span></div>
      <div style="display:flex;gap:10px;margin-top:8px"><span style="color:var(--ac)">✓</span><span>Dein Router antwortet.</span></div>
    </div>
    <div style="margin-top:auto;padding:17px 20px;display:flex;justify-content:space-between;align-items:center;border-radius:var(--radius);background:var(--ac);color:var(--on-ac);font-size:18px;font-weight:550">
      <span>Nach Hause tunneln</span><span style="font-size:22px;line-height:1">→</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;border-top:var(--hair) solid var(--line);margin-top:26px;padding:19px 4px 8px;font-size:15px;color:var(--mute)">
      <span style="font-weight:600;color:var(--ac)">Start</span><span>Tagebuch</span><span>Einstellungen</span>
    </div>
  </div>
</div>
```

**Aufbau-Unterschiede [Sicher]:** a Strecke statt Karte, b Zeugnis vor Handlung, c Stationsdiagramm, d unterer linksbündiger Hauptknopf, e drei persönliche Prüfaussagen, f kein Länderblatt.

### 1-b Heimrichtung: Statt eines allgemeinen Sicherheitszustands steht das ausgewählte Zuhause als großes Ziel über einer kompakten Strecke und einem ausführlicheren WLAN-Zeugnis.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="height:100%;box-sizing:border-box;padding:55px 24px 34px;display:flex;flex-direction:column">
    <div style="display:flex;align-items:center;justify-content:space-between;font-size:16px">
      <span style="font-family:var(--font-head);font-size:22px;font-weight:650;letter-spacing:-.7px">Homevia</span>
      <span style="color:var(--ac)">Meine Zuhause ›</span>
    </div>
    <div style="margin-top:40px;color:var(--mute);font-size:15px">Dein Zuhause in</div>
    <div style="font-family:var(--font-head);font-size:47px;line-height:1.16;letter-spacing:-2px;font-weight:400;margin-top:3px">Wien 7.</div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:9px;font-size:16px">
      <span style="color:var(--mute)">FRITZ!Box 7590</span>
      <span style="font-weight:550">Tunnel aus</span>
    </div>
    <div style="margin-top:32px">
      <svg width="100%" height="24" viewBox="0 0 342 24" fill="none" style="stroke:var(--mute);stroke-width:var(--stroke)">
        <path d="M24 12H165 M177 12H318" stroke-dasharray="3 5"/>
        <circle cx="18" cy="12" r="5"/>
        <circle cx="171" cy="12" r="5"/>
        <path d="M318 11L324 5L330 11V19H318Z" style="stroke:var(--ac)"/>
      </svg>
      <div style="display:flex;justify-content:space-between;font-size:14px;color:var(--mute);margin-top:4px">
        <span>Handy</span><span>WLAN</span><span>Zuhause</span>
      </div>
    </div>
    <div style="border-top:var(--hair) solid var(--line);margin-top:32px;padding-top:22px">
      <div style="display:flex;justify-content:space-between;font-size:15px;color:var(--mute)">
        <span>Dein WLAN</span><span style="color:var(--ac)">Einzelheiten ›</span>
      </div>
      <div style="font-family:var(--font-head);font-weight:550;font-size:24px;letter-spacing:-.7px;margin-top:8px">Café am Naschmarkt</div>
      <div style="margin-top:17px;font-size:16px;line-height:1.45">
        <div style="display:flex;gap:12px;padding:8px 0">
          <span style="color:var(--warn);min-width:9px">•</span><span>Das WLAN ist offen und nicht verschlüsselt.</span>
        </div>
        <div style="display:flex;gap:12px;padding:8px 0">
          <span style="color:var(--ac);min-width:9px">•</span><span>Keine Anmeldung erkannt.</span>
        </div>
        <div style="display:flex;gap:12px;padding:8px 0">
          <span style="color:var(--ac);min-width:9px">•</span><span>Dein Zuhause antwortet.</span>
        </div>
      </div>
    </div>
    <div style="margin-top:auto">
      <div style="display:flex;align-items:center;justify-content:space-between;gap:14px">
        <div style="font-size:14px;color:var(--mute);line-height:1.4">Auto-Schutz<br><span style="color:var(--ac)">Einschalten ›</span></div>
        <div style="background:var(--ac);color:var(--on-ac);border-radius:var(--radius);padding:17px 15px;font-size:17px;font-weight:550;text-align:center;flex:1">Nach Hause tunneln</div>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;border-top:var(--hair) solid var(--line);margin-top:26px;padding:19px 4px 8px;font-size:15px;color:var(--mute)">
      <span style="font-weight:600;color:var(--ac)">Start</span><span>Tagebuch</span><span>Einstellungen</span>
    </div>
  </div>
</div>
```

**Aufbau-Unterschiede [Sicher]:** a persönliches Ziel als Hauptmotiv, b Ziel vor Zustand, c feines Stationsdiagramm, d geteilte Handlungszone, e WLAN-Zeugnis, f kein Such- oder Länderbereich.

**Zustandslogik für beide Startvarianten:**

| Tatsächlicher Zustand | Überschrift in 1-a | Strecke | Hauptaktion |
|---|---|---|---|
| Nicht verbunden | Nicht verbunden | Beide Abschnitte gestrichelt | Nach Hause tunneln |
| Verbindungsaufbau | Verbinde mit Wien … | Gestrichelt, noch nicht bestätigt | Abbrechen |
| Tunnel bestätigt | Mit Wien verbunden | Durchgezogen, Petrol | Verbindung trennen |
| Heimnetz nicht erreichbar | Wien nicht erreichbar | Gestrichelt | Erneut versuchen |
| Anmeldeseite erkannt | Erst im WLAN anmelden | Gestrichelt | Anmeldung ansehen |
| Zustand unbekannt | Verbindung wird geprüft | Gestrichelt | Status prüfen |

**Wichtig:** Die durchgezogene Strecke kennzeichnet den VPN-Tunnel, nicht die Verschlüsselungsart des WLANs. Ein offenes WLAN wird durch das Einschalten des VPN nicht zu einem verschlüsselten WLAN. Diese beiden Aussagen müssen getrennt bleiben.

---

### 2-a Klarer Befund: Eine konkrete Handlungsempfehlung und drei nachvollziehbare Prüfergebnisse ersetzen Schutzschalter, Warnband und Statistik-Kacheln.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="height:100%;box-sizing:border-box;padding:55px 24px 34px;display:flex;flex-direction:column">
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:16px">
      <span style="color:var(--ac)">‹ Start</span>
      <span style="font-size:14px;color:var(--mute)">Gerade geprüft</span>
    </div>
    <div style="font-family:var(--font-head);font-size:33px;font-weight:500;letter-spacing:-1.2px;margin-top:29px">WLAN-Prüfung</div>
    <div style="font-size:17px;margin-top:8px;color:var(--mute)">Hotel Kärntnerhof – Gäste</div>
    <div style="margin-top:37px">
      <div style="font-family:var(--font-head);font-size:29px;letter-spacing:-1px;font-weight:500;color:var(--warn);line-height:1.2">Zuerst anmelden</div>
      <div style="font-size:17px;line-height:1.5;margin-top:11px">Das Hotel verlangt eine Anmeldung, bevor du ins Internet kommst.</div>
    </div>
    <div style="margin-top:30px;border-top:var(--hair) solid var(--line)">
      <div style="padding:17px 0;border-bottom:var(--hair) solid var(--line)">
        <div style="font-size:14px;color:var(--mute)">01 · Verschlüsselung</div>
        <div style="font-size:18px;font-weight:500;margin-top:5px">Das WLAN ist verschlüsselt.</div>
      </div>
      <div style="padding:17px 0;border-bottom:var(--hair) solid var(--line)">
        <div style="font-size:14px;color:var(--mute)">02 · Anmeldung</div>
        <div style="font-size:18px;font-weight:500;margin-top:5px;color:var(--warn)">Eine Anmeldeseite wartet.</div>
      </div>
      <div style="padding:17px 0;border-bottom:var(--hair) solid var(--line)">
        <div style="font-size:14px;color:var(--mute)">03 · Zuhause in Wien</div>
        <div style="font-size:18px;font-weight:500;margin-top:5px">Noch nicht geprüft.</div>
      </div>
    </div>
    <div style="font-size:15px;line-height:1.5;color:var(--mute);margin-top:22px">
      Öffne auf deinem iPhone die WLAN-Einstellungen und wähle das Hotelnetz. Komm nach der Anmeldung hierher zurück.
    </div>
    <div style="margin-top:auto;background:var(--ac);color:var(--on-ac);border-radius:var(--radius);padding:17px 20px;display:flex;justify-content:space-between;font-size:17px;font-weight:550">
      <span>Erneut prüfen</span><span>↻</span>
    </div>
    <div style="padding:19px 0 10px;text-align:center;color:var(--ac);font-size:16px">Zurück zum Start</div>
  </div>
</div>
```

**Aufbau-Unterschiede [Sicher]:** a konkrete Diagnose statt Schutzschalter, b Handlungsempfehlung zuerst, d Wiederholungsaktion unten, e drei inhaltliche Ergebnisse statt Zahlenkacheln, f eigenständige Detailseite.

### 2-b Prüfweg: Eine vertikale Prüfstrecke zeigt, welche Feststellungen zuverlässig möglich waren und wo Homevia noch keine Antwort geben kann.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="height:100%;box-sizing:border-box;padding:55px 24px 34px;display:flex;flex-direction:column">
    <div style="display:flex;justify-content:space-between;font-size:16px;color:var(--ac)">
      <span>‹ Start</span><span>Neu prüfen</span>
    </div>
    <div style="margin-top:35px;font-size:15px;color:var(--mute)">WLAN-Prüfung</div>
    <div style="font-family:var(--font-head);font-size:36px;letter-spacing:-1.6px;font-weight:450;margin-top:5px">ÖBB Railjet</div>
    <div style="font-size:16px;color:var(--mute);margin-top:8px">Geprüft um 09:41 Uhr</div>
    <div style="position:relative;margin-top:39px;margin-left:8px">
      <div style="position:absolute;left:0;top:10px;bottom:57px;border-left:var(--hair) solid var(--line)"></div>
      <div style="position:relative;padding-left:27px;margin-bottom:30px">
        <svg width="14" height="14" viewBox="0 0 14 14" style="position:absolute;left:-6px;top:5px;fill:var(--warn)">
          <circle cx="7" cy="7" r="4"/>
        </svg>
        <div style="font-size:19px;font-weight:550">Offenes WLAN</div>
        <div style="font-size:16px;line-height:1.45;margin-top:6px;color:var(--mute)">Die Funkverbindung zum Zug ist nicht verschlüsselt.</div>
      </div>
      <div style="position:relative;padding-left:27px;margin-bottom:30px">
        <svg width="14" height="14" viewBox="0 0 14 14" style="position:absolute;left:-6px;top:5px;fill:var(--ac2)">
          <circle cx="7" cy="7" r="4"/>
        </svg>
        <div style="font-size:19px;font-weight:550">Keine Anmeldung erkannt</div>
        <div style="font-size:16px;line-height:1.45;margin-top:6px;color:var(--mute)">Im Moment ist keine Anmeldeseite zu sehen.</div>
      </div>
      <div style="position:relative;padding-left:27px">
        <svg width="14" height="14" viewBox="0 0 14 14" style="position:absolute;left:-6px;top:5px;fill:var(--bg);stroke:var(--mute);stroke-width:var(--stroke)">
          <circle cx="7" cy="7" r="4"/>
        </svg>
        <div style="font-size:19px;font-weight:550">Zuhause noch unbestätigt</div>
        <div style="font-size:16px;line-height:1.45;margin-top:6px;color:var(--mute)">Die Adresse deiner FRITZ!Box wurde gefunden. Ob der Tunnel klappt, zeigt erst der Verbindungsversuch.</div>
      </div>
    </div>
    <div style="margin-top:auto;border-top:var(--hair) solid var(--line);padding-top:20px">
      <div style="display:flex;justify-content:space-between;font-size:15px;color:var(--mute)">
        <span>Verbindungsziel</span><span>Wien 7.</span>
      </div>
      <div style="margin-top:14px;background:var(--ac);color:var(--on-ac);padding:17px 18px;border-radius:var(--radius);font-size:17px;font-weight:550;display:flex;justify-content:space-between">
        <span>Verbindung versuchen</span><span>→</span>
      </div>
    </div>
  </div>
</div>
```

**Aufbau-Unterschiede [Sicher]:** a Prüfweg als Hauptmotiv, b Name des WLANs zuerst, c vertikale Ergebnisstrecke, d zielbezogene Aktion, e erklärende Befunde statt Statistik, f keine globale Schutzseite.

**Produktentscheidung [Schätzung]:** Die WLAN-Prüfung sollte kein zweites Dashboard werden. Bei einer wartenden Anmeldeseite ist „Zuerst anmelden“ hilfreicher als jede Ampelfarbe. Und ein unbekanntes Ergebnis ist besser als ein erfundenes grünes Häkchen.

---

### 3-a Mein Hauptziel: Das aktuell ausgewählte Zuhause erhält eine eigene typografische Hierarchie, während weitere Router ohne Suche und Länderreiter darunterstehen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="height:100%;box-sizing:border-box;padding:55px 24px 34px;display:flex;flex-direction:column">
    <div style="display:flex;align-items:center;justify-content:space-between;font-size:16px;color:var(--ac)">
      <span>‹ Start</span><span>Bearbeiten</span>
    </div>
    <div style="font-family:var(--font-head);font-size:33px;font-weight:500;letter-spacing:-1.25px;margin-top:31px">Meine Zuhause</div>
    <div style="font-size:16px;color:var(--mute);line-height:1.45;margin-top:9px">Wähle, wohin dich Homevia verbindet.</div>
    <div style="margin-top:37px;padding:22px 20px;background:var(--card);border-radius:var(--radius)">
      <div style="display:flex;justify-content:space-between;align-items:center;color:var(--ac);font-size:15px">
        <span>Ausgewähltes Ziel</span><span>✓</span>
      </div>
      <div style="font-family:var(--font-head);font-weight:450;font-size:33px;letter-spacing:-1.1px;margin-top:14px">Wien 7.</div>
      <div style="font-size:17px;margin-top:4px">FRITZ!Box 7590</div>
      <div style="display:flex;justify-content:space-between;align-items:center;margin-top:23px;color:var(--mute);font-size:14px">
        <span>Zuletzt heute, 08:40</span><span style="color:var(--ac);font-size:15px">Details ›</span>
      </div>
    </div>
    <div style="margin-top:35px;font-size:15px;color:var(--mute)">Weitere Zuhause</div>
    <div style="display:flex;align-items:center;justify-content:space-between;padding:19px 0;border-bottom:var(--hair) solid var(--line)">
      <div>
        <div style="font-size:19px;font-weight:500">Ferienwohnung Grado</div>
        <div style="font-size:15px;color:var(--mute);margin-top:5px">FRITZ!Box 7530</div>
      </div>
      <span style="color:var(--ac);font-size:15px">Wählen</span>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;padding:19px 0;border-bottom:var(--hair) solid var(--line)">
      <div>
        <div style="font-size:19px;font-weight:500">Büro</div>
        <div style="font-size:15px;color:var(--mute);margin-top:5px">Raspberry Pi</div>
      </div>
      <span style="color:var(--ac);font-size:15px">Wählen</span>
    </div>
    <div style="margin-top:auto;font-size:15px;color:var(--mute);line-height:1.45">Die Auswahl allein startet noch keine Verbindung.</div>
    <div style="border:var(--hair) solid var(--ac);border-radius:var(--radius);color:var(--ac);padding:16px 18px;margin-top:17px;font-size:17px;font-weight:550;display:flex;justify-content:space-between">
      <span>Zuhause hinzufügen</span><span>＋</span>
    </div>
  </div>
</div>
```

**Aufbau-Unterschiede [Sicher]:** a persönliches Hauptziel, b gewählter Router vor weiteren Einträgen, d separate Hinzufügen-Aktion, e zwei Gruppen statt alphabetischem Katalog, f vollständige Auswahlseite ohne Suchbereich.

### 3-b Kurze Wege: Eine nach letzter Nutzung angeordnete persönliche Zielliste mit direkter Auswahl ersetzt die durchsuchbare internationale Serverliste.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="height:100%;box-sizing:border-box;padding:55px 24px 34px;display:flex;flex-direction:column">
    <div style="display:flex;align-items:center;justify-content:space-between;font-size:16px;color:var(--ac)">
      <span>‹ Start</span><span>Bearbeiten</span>
    </div>
    <div style="font-family:var(--font-head);font-size:33px;font-weight:500;letter-spacing:-1.25px;margin-top:30px">Meine Zuhause</div>
    <div style="margin-top:12px;font-size:16px;color:var(--mute);line-height:1.45">Tippe auf ein Zuhause, um es als nächstes Ziel zu wählen.</div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:37px;padding-bottom:13px;border-bottom:var(--hair) solid var(--line);font-size:14px;color:var(--mute)">
      <span>Nach letzter Nutzung</span><span>3 Zuhause</span>
    </div>
    <div style="padding:21px 0;border-bottom:var(--hair) solid var(--line)">
      <div style="display:flex;align-items:center;justify-content:space-between;gap:16px">
        <div style="font-family:var(--font-head);font-weight:550;font-size:23px;letter-spacing:-.6px">Wien 7.</div>
        <div style="color:var(--ac);font-size:15px;white-space:nowrap">✓ Gewählt</div>
      </div>
      <div style="display:flex;justify-content:space-between;gap:8px;font-size:15px;color:var(--mute);margin-top:8px">
        <span>FRITZ!Box 7590</span><span>Heute, 08:40</span>
      </div>
    </div>
    <div style="padding:21px 0;border-bottom:var(--hair) solid var(--line)">
      <div style="display:flex;align-items:center;justify-content:space-between;gap:12px">
        <div style="font-family:var(--font-head);font-weight:500;font-size:22px;letter-spacing:-.6px">Ferienwohnung Grado</div>
        <div style="color:var(--ac);font-size:20px">›</div>
      </div>
      <div style="display:flex;justify-content:space-between;font-size:15px;color:var(--mute);margin-top:8px">
        <span>FRITZ!Box 7530</span><span>8. Dez.</span>
      </div>
    </div>
    <div style="padding:21px 0;border-bottom:var(--hair) solid var(--line)">
      <div style="display:flex;align-items:center;justify-content:space-between;gap:12px">
        <div style="font-family:var(--font-head);font-weight:500;font-size:22px;letter-spacing:-.6px">Büro</div>
        <div style="color:var(--ac);font-size:20px">›</div>
      </div>
      <div style="display:flex;justify-content:space-between;font-size:15px;color:var(--mute);margin-top:8px">
        <span>Raspberry Pi</span><span>2. Dez.</span>
      </div>
    </div>
    <div style="display:flex;gap:11px;align-items:center;margin-top:22px;padding:12px 0;color:var(--ac);font-size:17px;font-weight:550">
      <span style="font-size:23px;font-weight:400">＋</span><span>Weiteres Zuhause einrichten</span>
    </div>
    <div style="margin-top:auto;padding-top:18px;border-top:var(--hair) solid var(--line);font-size:15px;color:var(--mute);line-height:1.5">
      Deine Zugangsdaten bleiben auf diesem iPhone. Es gibt kein Homevia-Konto.
    </div>
  </div>
</div>
```

**Aufbau-Unterschiede [Sicher]:** a persönliche Zielliste mit Auswahlstatus, b Nutzungsreihenfolge statt Alphabet, d Hinzufügen direkt unter den Zielen, e Name und Gerät statt Land und Serverauswahl, f kein Suchfeld und keine Kategoriereiter.

**Strenger Einwand:** Eine Suchfunktion für drei Router ist keine professionelle Funktion, sondern unnötige Oberfläche. Erst wenn reale Nutzer regelmäßig viele Ziele verwalten, würde ich eine Suche ergänzen. Auch die letzte Nutzungszeit darf keine Plus-Tagebuchdaten voraussetzen, die im Gratiszustand gar nicht erhoben werden sollen.

---

### 4-a Drei ruhige Schritte: Eine unmittelbar lesbare Anleitung zum eigenen Router ersetzt Kontoerstellung, Registrierungsknopf und vorgezogene Systemabfrage.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="height:100%;box-sizing:border-box;padding:55px 24px 34px;display:flex;flex-direction:column">
    <div style="display:flex;justify-content:space-between;color:var(--ac);font-size:16px">
      <span>‹ Zurück</span><span>Hilfe</span>
    </div>
    <div style="font-family:var(--font-head);font-size:31px;font-weight:500;letter-spacing:-1.15px;line-height:1.22;margin-top:28px">FRITZ!Box einrichten</div>
    <div style="font-size:16px;line-height:1.5;margin-top:11px;color:var(--mute)">Am einfachsten geht es mit einem zweiten Bildschirm und dem QR-Code deiner FRITZ!Box.</div>
    <div style="margin-top:27px">
      <div style="display:flex;gap:16px;padding:15px 0;border-top:var(--hair) solid var(--line)">
        <div style="font-family:var(--font-head);font-size:28px;font-weight:400;color:var(--ac);min-width:24px;line-height:1.2">1</div>
        <div>
          <div style="font-size:18px;font-weight:550">FRITZ!Box öffnen</div>
          <div style="font-size:16px;color:var(--mute);line-height:1.45;margin-top:6px">Öffne im Heimnetz auf einem Computer oder Tablet fritz.box.</div>
        </div>
      </div>
      <div style="display:flex;gap:16px;padding:17px 0;border-top:var(--hair) solid var(--line)">
        <div style="font-family:var(--font-head);font-size:28px;font-weight:400;color:var(--ac);min-width:24px;line-height:1.2">2</div>
        <div>
          <div style="font-size:18px;font-weight:550">Verbindung anlegen</div>
          <div style="font-size:16px;line-height:1.45;margin-top:6px;color:var(--ac)">Internet › Freigaben ›<br>VPN (WireGuard)</div>
          <div style="font-size:16px;color:var(--mute);margin-top:6px;line-height:1.4">Füge eine Verbindung für ein einzelnes Gerät hinzu.</div>
        </div>
      </div>
      <div style="display:flex;gap:16px;padding:17px 0;border-top:var(--hair) solid var(--line)">
        <div style="font-family:var(--font-head);font-size:28px;font-weight:400;color:var(--ac);min-width:24px;line-height:1.2">3</div>
        <div>
          <div style="font-size:18px;font-weight:550">QR-Code scannen</div>
          <div style="font-size:16px;color:var(--mute);line-height:1.45;margin-top:6px">Lass den angezeigten Code auf dem Bildschirm geöffnet.</div>
        </div>
      </div>
    </div>
    <div style="margin-top:auto;font-size:14px;color:var(--mute);line-height:1.4">Danach fragt iOS, ob Homevia eine VPN-Verbindung einrichten darf.</div>
    <div style="margin-top:15px;background:var(--ac);color:var(--on-ac);padding:17px 18px;border-radius:var(--radius);display:flex;align-items:center;justify-content:space-between;font-size:17px;font-weight:550">
      <span>QR-Code scannen</span>
      <svg width="23" height="23" viewBox="0 0 24 24" fill="none" style="stroke:var(--on-ac);stroke-width:var(--stroke);stroke-linecap:round">
        <path d="M3 9V3H9 M15 3H21V9 M21 15V21H15 M9 21H3V15 M7 12H17"/>
      </svg>
    </div>
    <div style="text-align:center;color:var(--ac);padding:18px 0 5px;font-size:16px">IPSec-Daten von Hand eingeben</div>
  </div>
</div>
```

**Aufbau-Unterschiede [Sicher]:** a Routeranleitung statt Registrierung, b nachvollziehbare Reihenfolge, c nummerierter Einrichtungsweg, d Scanaktion und manueller Ausweg, e keine Kontogruppe, f keine überlagerte Systemabfrage.

### 4-b Menüfinder: Eine eigens gezeichnete Orientierung im Routermenü zeigt den entscheidenden Einrichtungsschritt, bevor Kamera und iOS-Berechtigung benötigt werden.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="height:100%;box-sizing:border-box;padding:55px 24px 34px;display:flex;flex-direction:column">
    <div style="display:flex;justify-content:space-between;font-size:16px;align-items:center">
      <span style="color:var(--ac)">‹ Zurück</span>
      <span style="font-size:14px;color:var(--mute)">FRITZ!Box einrichten</span>
    </div>
    <div style="margin-top:34px;font-family:var(--font-head);font-size:33px;font-weight:450;letter-spacing:-1.3px;line-height:1.2">Wo finde ich<br>den QR-Code?</div>
    <div style="margin-top:15px;font-size:17px;line-height:1.45">Öffne im eigenen WLAN auf einem zweiten Gerät <span style="font-weight:600">fritz.box</span> und melde dich an.</div>
    <div style="margin-top:26px;padding:19px 20px 23px;background:var(--card);border-radius:var(--radius)">
      <div style="font-size:14px;color:var(--mute);margin-bottom:15px">Menü deiner FRITZ!Box</div>
      <div style="font-size:18px;font-weight:500">Internet</div>
      <div style="margin:8px 0 0 7px;border-left:var(--hair) solid var(--line);padding:5px 0 0 21px;position:relative">
        <div style="position:absolute;left:0;top:17px;width:14px;border-top:var(--hair) solid var(--line)"></div>
        <div style="font-size:18px">Freigaben</div>
        <div style="position:relative;margin:9px 0 0 7px;border-left:var(--hair) solid var(--line);padding:7px 0 1px 21px">
          <div style="position:absolute;left:0;top:19px;width:14px;border-top:var(--hair) solid var(--line)"></div>
          <div style="color:var(--ac);font-size:18px;font-weight:600">VPN (WireGuard)</div>
        </div>
      </div>
      <div style="margin-top:20px;padding-top:15px;border-top:var(--hair) solid var(--line);display:flex;align-items:center;justify-content:space-between;color:var(--ac);font-size:16px">
        <span>Verbindung hinzufügen</span><span>＋</span>
      </div>
    </div>
    <div style="font-size:16px;line-height:1.45;margin-top:20px">
      Wähle ein einzelnes Gerät. Folge den Schritten, bis deine FRITZ!Box den QR-Code zeigt.
    </div>
    <div style="margin-top:13px;color:var(--ac);font-size:15px">Mein Menü sieht anders aus ›</div>
    <div style="margin-top:auto;color:var(--mute);font-size:14px;line-height:1.45">Homevia benötigt zum Scannen die Kamera. Anschließend bestätigst du die VPN-Einrichtung in iOS.</div>
    <div style="background:var(--ac);color:var(--on-ac);font-size:17px;padding:17px 18px;display:flex;align-items:center;justify-content:space-between;border-radius:var(--radius);margin-top:15px;font-weight:550">
      <span>QR-Code jetzt scannen</span><span>→</span>
    </div>
    <div style="padding:18px 0 5px;text-align:center;color:var(--ac);font-size:16px">Stattdessen IPSec-Daten eingeben</div>
  </div>
</div>
```

**Aufbau-Unterschiede [Sicher]:** a gezeichneter Routermenüweg, b Problemstellung vor Einrichtung, c eingerücktes Menüdiagramm, d auf den QR-Code bezogene Hauptaktion, e alternative Einrichtungsmethode, f keine Konto- oder Registrierungsfläche.

**Hier widerspreche ich dem Soll besonders deutlich:**

- **[Sicher]** Die technische Planung nennt WireGuard erst für Phase 2. Beide gewünschten QR-Entwürfe zeigen also einen späteren Funktionsstand. Sie dürfen nicht unverändert als Hauptweg einer reinen IPSec-Version veröffentlicht werden.
- **[Gedächtnis]** iOS kontrolliert die tatsächliche VPN-Systemabfrage. Homevia sollte sie erklären, aber nicht als eigene Oberfläche nachahmen.
- **[Schätzung]** Das größte Einrichtungsproblem ist nicht das Kamerasymbol, sondern der fehlende zweite Bildschirm. Ein Nutzer kann mit seiner Kamera keinen QR-Code auf demselben iPhone scannen. Ein lokaler Konfigurationsdatei-Import wäre deshalb eine wertvolle Ergänzung der WireGuard-Phase.
- **[Schätzung]** Der Hilfepunkt „Mein Menü sieht anders aus“ ist wichtiger als ein dekoratives Routerbild. Menüstände unterscheiden sich; genau dort werden Nutzer abbrechen.

---

### 5-a Tagesverlauf: Ein persönlicher, chronologischer Verlauf mit echten Verbindungsabschnitten ersetzt die einzelne laufende Serververbindung und deren Live-Diagramm.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="height:100%;box-sizing:border-box;padding:55px 24px 34px;display:flex;flex-direction:column">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <div style="font-family:var(--font-head);font-size:33px;letter-spacing:-1.3px;font-weight:500">Tagebuch</div>
      <span style="font-size:16px;color:var(--ac)">Verwalten</span>
    </div>
    <div style="font-size:15px;color:var(--mute);margin-top:9px">Nur auf diesem iPhone gespeichert.</div>
    <div style="margin-top:33px;display:flex;justify-content:space-between;align-items:baseline">
      <span style="font-size:18px;font-weight:550">Heute · 14. Dezember</span>
      <span style="color:var(--ac);font-size:15px">Datum ›</span>
    </div>
    <div style="font-family:var(--font-head);font-size:43px;letter-spacing:-1.7px;line-height:1.2;font-weight:400;margin-top:15px;font-variant-numeric:tabular-nums">1 h 10 min</div>
    <div style="font-size:16px;color:var(--mute);margin-top:6px">Mit Wien verbunden · 174 MB</div>
    <div style="margin-top:28px;border-top:var(--hair) solid var(--line)">
      <div style="padding:20px 0;border-bottom:var(--hair) solid var(--line)">
        <div style="display:flex;justify-content:space-between;align-items:center;font-variant-numeric:tabular-nums">
          <span style="font-size:15px;color:var(--ac)">12:06 – 12:48</span><span style="font-size:15px;color:var(--mute)">42 min</span>
        </div>
        <div style="font-size:19px;font-weight:550;margin-top:8px">Café am Naschmarkt</div>
        <div style="display:flex;justify-content:space-between;margin-top:8px;font-size:15px;color:var(--mute)">
          <span>Wien 7. · Von Hand</span><span>126 MB</span>
        </div>
      </div>
      <div style="padding:20px 0;border-bottom:var(--hair) solid var(--line)">
        <div style="display:flex;justify-content:space-between;align-items:center;font-variant-numeric:tabular-nums">
          <span style="font-size:15px;color:var(--ac)">08:12 – 08:40</span><span style="font-size:15px;color:var(--mute)">28 min</span>
        </div>
        <div style="font-size:19px;font-weight:550;margin-top:8px">ÖBB Railjet</div>
        <div style="display:flex;justify-content:space-between;margin-top:8px;font-size:15px;color:var(--mute)">
          <span>Wien 7. · Automatisch</span><span>48 MB</span>
        </div>
      </div>
    </div>
    <div style="margin-top:25px;font-size:17px;font-weight:550">Gestern · 13. Dezember</div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:16px;gap:14px">
      <div>
        <div style="font-size:17px">Hotel Kärntnerhof – Gäste</div>
        <div style="font-size:15px;color:var(--mute);margin-top:5px">19:10 – 20:03 · Wien 7.</div>
      </div>
      <span style="font-size:15px;color:var(--mute);white-space:nowrap">93 MB</span>
    </div>
    <div style="margin-top:auto;color:var(--ac);font-size:15px;padding:12px 0">Ältere Einträge ansehen ›</div>
    <div style="display:flex;justify-content:space-between;align-items:center;border-top:var(--hair) solid var(--line);margin-top:14px;padding:19px 4px 8px;font-size:15px;color:var(--mute)">
      <span>Start</span><span style="font-weight:600;color:var(--ac)">Tagebuch</span><span>Einstellungen</span>
    </div>
  </div>
</div>
```

**Aufbau-Unterschiede [Sicher]:** a Tagesverlauf statt Live-Verbindung, b Tageszusammenfassung vor Einträgen, c chronologische Zeitabschnitte statt Geschwindigkeitskurve, d Verwaltung statt Trennen, e mehrere WLANs, f historische Ansicht.

### 5-b Zeitfenster: Eine maßstäbliche Tageslinie zeigt tatsächliche Tunnelzeiten und lässt Lücken sichtbar, statt mit einem Live-Datenstrom dauerhaften Schutz anzudeuten.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="height:100%;box-sizing:border-box;padding:55px 24px 34px;display:flex;flex-direction:column">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <div style="font-family:var(--font-head);font-size:33px;letter-spacing:-1.3px;font-weight:500">Tagebuch</div>
      <span style="font-size:16px;color:var(--ac)">Verwalten</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:32px;">
      <span style="color:var(--ac);font-size:24px">‹</span>
      <span style="font-size:18px;font-weight:500">Heute, 14. Dezember</span>
      <span style="color:var(--mute);font-size:24px">›</span>
    </div>
    <div style="margin-top:31px;font-size:15px;color:var(--mute)">Aktive Tunnelzeit</div>
    <div style="display:flex;align-items:baseline;gap:13px;margin-top:3px;font-variant-numeric:tabular-nums">
      <span style="font-family:var(--font-head);font-size:46px;letter-spacing:-1.8px;font-weight:400">70 min</span>
      <span style="font-size:17px;color:var(--mute)">in 2 Abschnitten</span>
    </div>
    <div style="margin-top:24px">
      <svg viewBox="0 0 342 55" width="100%" height="55" fill="none" style="stroke:var(--line);stroke-width:var(--hair)">
        <path d="M12 28H330 M12 12V44 M65 18V38 M118 18V38 M171 12V44 M224 18V38 M277 18V38 M330 12V44"/>
        <path d="M22.6 28H47.3 M229.3 28H266.4" style="stroke:var(--ac);stroke-width:var(--stroke);stroke-linecap:round"/>
        <g style="fill:var(--ac);stroke:none">
          <circle cx="22.6" cy="28" r="3.5"/>
          <circle cx="47.3" cy="28" r="3.5"/>
          <circle cx="229.3" cy="28" r="3.5"/>
          <circle cx="266.4" cy="28" r="3.5"/>
        </g>
      </svg>
      <div style="display:flex;justify-content:space-between;color:var(--mute);font-size:13px;font-variant-numeric:tabular-nums">
        <span>08:00</span><span>11:00</span><span>14:00</span>
      </div>
      <div style="font-size:14px;line-height:1.4;color:var(--mute);margin-top:18px"><span style="color:var(--ac)">━</span> Mit Wien verbunden · 174 MB insgesamt</div>
    </div>
    <div style="margin-top:28px;border-top:var(--hair) solid var(--line)">
      <div style="padding:19px 0;border-bottom:var(--hair) solid var(--line)">
        <div style="display:flex;justify-content:space-between;font-size:18px;font-weight:500"><span>ÖBB Railjet</span><span>48 MB</span></div>
        <div style="font-size:15px;color:var(--mute);margin-top:7px">08:12 – 08:40 · Automatisch</div>
      </div>
      <div style="padding:19px 0;border-bottom:var(--hair) solid var(--line)">
        <div style="display:flex;justify-content:space-between;font-size:18px;font-weight:500"><span>Café am Naschmarkt</span><span>126 MB</span></div>
        <div style="font-size:15px;color:var(--mute);margin-top:7px">12:06 – 12:48 · Von Hand</div>
      </div>
    </div>
    <div style="margin-top:auto;color:var(--mute);font-size:15px;line-height:1.5">Nur auf diesem iPhone. Die Linie zeigt aufgezeichnete Verbindungen, nicht deine gesamte Internetnutzung.</div>
    <div style="display:flex;justify-content:space-between;align-items:center;border-top:var(--hair) solid var(--line);margin-top:24px;padding:19px 4px 8px;font-size:15px;color:var(--mute)">
      <span>Start</span><span style="font-weight:600;color:var(--ac)">Tagebuch</span><span>Einstellungen</span>
    </div>
  </div>
</div>
```

**Aufbau-Unterschiede [Sicher]:** a historische Tunnelzeit, b Tagesauswahl vor Messwerten, c maßstäbliche Intervalllinie, d Verwaltung und Datumswechsel, e einzelne WLAN-Sitzungen, f keine Live-Steuerung.

**Technischer Vorbehalt [Gedächtnis]:** Das Tagebuch ist im Soll zu selbstverständlich beschrieben. Bei einem systemverwalteten IPSec-Tunnel ohne eigene Tunnel-Erweiterung sind lückenlose Hintergrundaufzeichnung, zuverlässige Zuordnung zu WLANs und genaue Datenmengen nicht einfach als gegeben anzunehmen.

Die sichere Produktregel lautet:

| Datenlage | Darstellung |
|---|---|
| Beginn und Ende bekannt | „08:12 – 08:40“ |
| Ende unbekannt | „Ab 08:12 · Ende nicht erfasst“ |
| Datenmenge nicht verfügbar | „Datenmenge nicht verfügbar“ |
| WLAN-Name nicht verfügbar | „WLAN-Name nicht verfügbar“ |
| Lücke im Tagebuch | Keine Behauptung über Schutz oder fehlenden Schutz |

Niemals einen unbekannten Messwert als „0 MB“ ausgeben. Niemals die Tagebuchfunktion als vollständig verkaufen, bevor die Aufzeichnung im Hintergrund praktisch nachgewiesen wurde.

---

### 6-a Schaltzentrale: Die wichtigste Automatik ist direkt bedienbar, während Konto, Avatar, Symbolkreise und verschachtelte Produktgruppen entfallen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="height:100%;box-sizing:border-box;padding:55px 24px 34px;display:flex;flex-direction:column">
    <div style="font-family:var(--font-head);font-size:33px;font-weight:500;letter-spacing:-1.3px">Einstellungen</div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:34px">
      <div style="font-size:23px;font-weight:550;letter-spacing:-.5px">Auto-Schutz</div>
      <div style="width:49px;height:29px;border-radius:var(--radius);background:var(--ac);padding:3px;box-sizing:border-box;display:flex;justify-content:flex-end;align-items:center">
        <div style="width:23px;height:23px;background:var(--on-ac);border-radius:var(--radius)"></div>
      </div>
    </div>
    <div style="font-size:16px;line-height:1.45;color:var(--mute);margin-top:10px">In fremden WLANs startet Homevia bei Bedarf die Verbindung nach Wien.</div>
    <div style="margin-top:22px;border-top:var(--hair) solid var(--line)">
      <div style="display:flex;align-items:center;justify-content:space-between;padding:16px 0;border-bottom:var(--hair) solid var(--line);font-size:17px">
        <span>Vertraute WLANs</span><span style="color:var(--ac);font-size:15px">2 Netze ›</span>
      </div>
      <div style="display:flex;align-items:center;justify-content:space-between;padding:16px 0;border-bottom:var(--hair) solid var(--line);font-size:17px">
        <span>Mobilfunk</span><span style="color:var(--mute);font-size:15px">Von Hand ›</span>
      </div>
      <div style="display:flex;align-items:center;justify-content:space-between;padding:16px 0;border-bottom:var(--hair) solid var(--line);font-size:17px">
        <span>Meine Zuhause</span><span style="color:var(--ac);font-size:15px">3 Ziele ›</span>
      </div>
    </div>
    <div style="margin-top:26px;font-size:15px;color:var(--mute)">Auf diesem iPhone</div>
    <div style="border-bottom:var(--hair) solid var(--line);padding:15px 0">
      <div style="display:flex;justify-content:space-between;align-items:center;font-size:17px;gap:8px">
        <span>Sprache</span><span style="font-size:15px;color:var(--ac)">Wie das iPhone ›</span>
      </div>
      <div style="font-size:14px;color:var(--mute);margin-top:8px;word-spacing:3px">DE · EN · FR · ES · IT · PT · NL · PL</div>
    </div>
    <div style="display:flex;justify-content:space-between;padding:16px 0;border-bottom:var(--hair) solid var(--line);font-size:17px">
      <span>Tagebuch &amp; Speicher</span><span style="color:var(--ac)">›</span>
    </div>
    <div style="display:flex;justify-content:space-between;padding:16px 0;border-bottom:var(--hair) solid var(--line);font-size:17px">
      <span>Datenschutz &amp; Hilfe</span><span style="color:var(--ac)">›</span>
    </div>
    <div style="margin-top:auto;display:flex;align-items:center;justify-content:space-between;padding-top:12px">
      <span style="font-size:17px;font-weight:550">Homevia Plus</span><span style="color:var(--ac);font-size:15px">Gekauft ›</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;border-top:var(--hair) solid var(--line);margin-top:23px;padding:19px 4px 8px;font-size:15px;color:var(--mute)">
      <span>Start</span><span>Tagebuch</span><span style="font-weight:600;color:var(--ac)">Einstellungen</span>
    </div>
  </div>
</div>
```

**Aufbau-Unterschiede [Sicher]:** a direkt bedienbare Automatik statt Profilkarte, b Erklärung unmittelbar unter der Funktion, d Schalter auf erster Ebene, e Gruppierung nach Verbindungsverhalten und Gerät, f offene Oberfläche ohne Kontoabschnitt.

### 6-b Meine Regeln: Die Einstellungen werden als verständliche Entscheidungen über das Verbindungsverhalten und eine direkt zugängliche Sprachauswahl aufgebaut.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="height:100%;box-sizing:border-box;padding:55px 24px 34px;display:flex;flex-direction:column">
    <div style="font-family:var(--font-head);font-size:32px;font-weight:500;letter-spacing:-1.2px">Einstellungen</div>
    <div style="margin-top:29px;font-size:21px;font-weight:550;line-height:1.3">Wann verbinden?</div>
    <div style="padding:15px 0;border-bottom:var(--hair) solid var(--line);display:flex;justify-content:space-between;font-size:17px;align-items:center">
      <span>Nur von Hand</span>
      <svg width="21" height="21" viewBox="0 0 21 21" fill="none" style="stroke:var(--mute);stroke-width:var(--stroke)"><circle cx="10.5" cy="10.5" r="8"/></svg>
    </div>
    <div style="padding:15px 0;display:flex;justify-content:space-between;align-items:center;font-size:17px;color:var(--ac);font-weight:550">
      <span>Auto-Schutz in fremden WLANs</span>
      <svg width="21" height="21" viewBox="0 0 21 21" fill="none" style="stroke:var(--ac);stroke-width:var(--stroke)"><circle cx="10.5" cy="10.5" r="8"/><circle cx="10.5" cy="10.5" r="4" style="fill:var(--ac)"/></svg>
    </div>
    <div style="padding:0 0 17px;font-size:15px;color:var(--mute);line-height:1.45">Bei Bedarf geht die Verbindung zu deinem Zuhause in Wien.</div>
    <div style="padding:14px 0;border-top:var(--hair) solid var(--line);border-bottom:var(--hair) solid var(--line);display:flex;justify-content:space-between;font-size:16px">
      <span>Vertraute WLANs</span><span style="color:var(--ac)">2 Ausnahmen ›</span>
    </div>
    <div style="margin-top:24px;font-size:21px;font-weight:550">Sprache</div>
    <div style="display:flex;justify-content:space-between;padding:13px 0;font-size:17px;color:var(--ac);font-weight:550">
      <span>Wie das iPhone</span><span>✓</span>
    </div>
    <div style="display:grid;grid-template-columns:1fr 1fr;column-gap:20px;border-top:var(--hair) solid var(--line);font-size:16px">
      <div style="padding:12px 0">Deutsch</div>
      <div style="padding:12px 0">English</div>
      <div style="padding:12px 0">Français</div>
      <div style="padding:12px 0">Español</div>
      <div style="padding:12px 0">Italiano</div>
      <div style="padding:12px 0">Português</div>
      <div style="padding:12px 0">Nederlands</div>
      <div style="padding:12px 0">Polski</div>
    </div>
    <div style="margin-top:auto;border-top:var(--hair) solid var(--line);display:flex;justify-content:space-between;align-items:center;font-size:16px;padding-top:16px">
      <span>Weitere Einstellungen</span><span style="color:var(--ac)">Öffnen ›</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;border-top:var(--hair) solid var(--line);margin-top:22px;padding:19px 4px 8px;font-size:15px;color:var(--mute)">
      <span>Start</span><span>Tagebuch</span><span style="font-weight:600;color:var(--ac)">Einstellungen</span>
    </div>
  </div>
</div>
```

**Aufbau-Unterschiede [Sicher]:** a konkrete Entscheidungsfrage statt Konto, b Verhalten vor Verwaltungsoptionen, d direkte Auswahl statt Untermenü, e ausgeschriebene Sprachen statt allgemeiner Profilgruppen, f zwei eigenständige Arbeitsbereiche.

**Zur Automatik [Gedächtnis]:** Das Wort „bei Bedarf“ ist absichtlich enthalten. Eine iOS-On-Demand-Regel ist nicht automatisch ein Beweis dafür, dass zu jedem Zeitpunkt sämtlicher Internetverkehr durch den Tunnel läuft. Auch ein vertrauter WLAN-Name allein belegt nicht die Identität eines Netzes.

Die Detailseite für vertraute WLANs sollte deshalb erklären:

> In diesen WLANs startet Homevia nicht automatisch. Ein WLAN-Name allein ist kein Sicherheitsnachweis.

---

### 7-a Der faire Unterschied: Eine kostenlose Grundfunktion und ein einziger klar bezifferter Einmalkauf ersetzen Laufzeitkarten, Rabatte und automatische Verlängerungen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="height:100%;box-sizing:border-box;padding:55px 24px 34px;display:flex;flex-direction:column">
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:16px">
      <span style="color:var(--ac)">‹ Zurück</span>
      <span style="color:var(--ac)">Gratis bleiben</span>
    </div>
    <div style="font-family:var(--font-head);font-size:35px;letter-spacing:-1.4px;font-weight:500;margin-top:28px">Homevia Plus</div>
    <div style="font-size:17px;line-height:1.45;margin-top:10px;color:var(--mute)">Dein eigener Router. Kein Konto. Kein Server-Abo.</div>
    <div style="margin-top:28px;border-top:var(--hair) solid var(--line);padding-top:17px">
      <div style="display:flex;align-items:baseline;justify-content:space-between">
        <span style="font-size:20px;font-weight:550">Gratis</span>
        <span style="font-size:15px;color:var(--mute)">Bleibt kostenlos</span>
      </div>
      <div style="line-height:1.65;font-size:16px;margin-top:10px;color:var(--mute)">
        <div>Ein Zuhause einrichten</div>
        <div>Von Hand verbinden</div>
        <div>WLAN prüfen</div>
      </div>
    </div>
    <div style="margin-top:22px;padding-top:19px;border-top:var(--hair) solid var(--line)">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <span style="font-size:21px;font-weight:550;color:var(--ac)">Plus</span>
        <span style="font-size:15px;color:var(--ac)">Zusätzlich zu Gratis</span>
      </div>
      <div style="font-size:17px;margin-top:13px;line-height:1.45">
        <div style="display:flex;gap:11px;margin-bottom:10px"><span style="color:var(--ac)">✓</span><span>Auto-Schutz in fremden WLANs</span></div>
        <div style="display:flex;gap:11px;margin-bottom:10px"><span style="color:var(--ac)">✓</span><span>Mehrere Zuhause</span></div>
        <div style="display:flex;gap:11px;margin-bottom:10px"><span style="color:var(--ac)">✓</span><span>Tagebuch auf dem iPhone</span></div>
        <div style="display:flex;gap:11px"><span style="color:var(--ac)">✓</span><span>Widget für den Home-Bildschirm</span></div>
      </div>
    </div>
    <div style="margin-top:auto;padding-top:18px;display:flex;align-items:baseline;gap:13px">
      <span style="font-family:var(--font-head);font-size:40px;letter-spacing:-1.5px;font-weight:450">9,99 €</span>
      <span style="font-size:16px;color:var(--mute)">einmalig · kein Abo</span>
    </div>
    <div style="margin-top:15px;background:var(--ac);color:var(--on-ac);border-radius:var(--radius);padding:17px 12px;text-align:center;font-size:17px;font-weight:550">Plus für 9,99 € kaufen</div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:19px 0 5px;color:var(--ac);font-size:15px">
      <span>Kauf wiederherstellen</span><span>Datenschutz</span>
    </div>
  </div>
</div>
```

**Aufbau-Unterschiede [Sicher]:** a funktionaler Vergleich statt Abopaketen, b kostenlose Leistung zuerst, c textlicher Leistungsumfang statt Laufzeitkarten, d eindeutig bezifferter Kaufknopf, e zwei Produktzustände ohne Rabatte, f sichtbarer kostenloser Ausweg.

### 7-b Unterwegs von selbst: Ein konkreter Alltagseinsatz der Automatik führt zum transparenten Einmalkauf, statt den Nutzer eine Vertragslaufzeit auswählen zu lassen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="height:100%;box-sizing:border-box;padding:55px 24px 34px;display:flex;flex-direction:column">
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:16px">
      <span style="color:var(--ac)">‹ Zurück</span><span style="color:var(--mute)">Homevia Plus</span>
    </div>
    <div style="margin-top:30px;font-family:var(--font-head);font-size:34px;line-height:1.2;font-weight:450;letter-spacing:-1.3px">Im nächsten Café<br>geht es von selbst.</div>
    <div style="font-size:16px;color:var(--mute);line-height:1.5;margin-top:13px">Mit Auto-Schutz startet Homevia in fremden WLANs bei Bedarf den Tunnel nach Hause.</div>
    <div style="margin:24px 0 0;padding:16px 0 20px;border-top:var(--hair) solid var(--line);border-bottom:var(--hair) solid var(--line)">
      <div style="display:flex;justify-content:space-between;align-items:baseline;font-size:15px">
        <span>Café am Naschmarkt</span><span style="color:var(--ac)">Wien 7.</span>
      </div>
      <svg viewBox="0 0 342 27" width="100%" height="27" fill="none" style="stroke:var(--ac);stroke-width:var(--stroke);stroke-linecap:round;stroke-linejoin:round">
        <path d="M7 14H330 M323 7L330 14L323 21"/>
        <circle cx="7" cy="14" r="4" style="fill:var(--bg)"/>
        <circle cx="171" cy="14" r="4" style="fill:var(--bg)"/>
      </svg>
      <div style="font-size:14px;color:var(--mute)">Beispiel: automatisch verbunden</div>
    </div>
    <div style="font-size:18px;font-weight:550;margin-top:22px">Außerdem in Plus</div>
    <div style="font-size:16px;line-height:1.5;margin-top:9px">
      <div style="padding:4px 0">Mehrere Zuhause verwalten</div>
      <div style="padding:4px 0">Verbindungen im Tagebuch ansehen</div>
      <div style="padding:4px 0">Widget für den Home-Bildschirm</div>
    </div>
    <div style="margin-top:21px;border-top:var(--hair) solid var(--line);padding-top:16px;font-size:15px;line-height:1.45;color:var(--mute)">
      <span style="color:var(--fg);font-weight:550">Weiterhin gratis:</span> ein Zuhause, Verbinden von Hand und die WLAN-Prüfung.
    </div>
    <div style="margin-top:auto;display:flex;align-items:baseline;justify-content:space-between;gap:12px">
      <span style="font-family:var(--font-head);font-size:38px;font-weight:450;letter-spacing:-1.4px">9,99 €</span>
      <span style="font-size:15px;color:var(--mute)">Einmalkauf · kein Abo</span>
    </div>
    <div style="margin-top:13px;background:var(--ac);color:var(--on-ac);border-radius:var(--radius);padding:17px 12px;text-align:center;font-size:17px;font-weight:550">Plus für 9,99 € kaufen</div>
    <div style="display:flex;justify-content:space-between;color:var(--ac);font-size:15px;padding:18px 0 4px">
      <span>Gratis bleiben</span><span>Kauf wiederherstellen</span>
    </div>
  </div>
</div>
```

**Aufbau-Unterschiede [Sicher]:** a konkreter Anwendungsfall, b Nutzen vor Preis, c persönliche Beispielstrecke, d bezifferte Kaufaktion mit Gratisalternative, e funktionsbezogene Zusatzleistungen, f keine Laufzeiten oder Paketwahl.

**Zum Geschäftsmodell [Schätzung]:** Der Einmalkauf ist die richtige Positionierung für ein Produkt ohne eigene gemietete VPN-Server. Daraus folgt aber nicht, dass 9,99 € der richtige Preis ist. Die Zahl ist eine plausible Ausgangsannahme, keine validierte Zahlungsbereitschaft.

Ich würde weder einen erfundenen Vergleichspreis noch einen durchgestrichenen Mondpreis einsetzen. Der glaubwürdigste Verkaufsgrund lautet:

> Dein eigener Router. Einmal bezahlen. Kein Server-Abo.

Die Kaufseite sollte beim Aufruf einer Plus-Funktion erscheinen, nicht vor der ersten kostenlosen Verbindung. Der Nutzer muss erst feststellen können, dass Homevia mit seinem Router funktioniert.

---

## 3. Empfehlung je Bildschirm nach A–F

### Bewertungsmethode

**[Schätzung]** Die folgenden Werte sind meine fachliche Entwurfsbewertung, keine Ergebnisse eines Nutzertests oder einer Konversionsmessung.

| Kürzel | Kriterium | Gewicht |
|---|---|---:|
| A | Hauptaufgabe schnell erledigen | 25 % |
| B | Lesbarkeit und visuelle Hierarchie | 20 % |
| C | Ehrliche, verständliche Aussagen | 15 % |
| D | Vertrauter Ablauf | 10 % |
| E | Eigenständigkeit, kein KI-Look | 20 % |
| F | Baubarkeit, acht Sprachen, große Schrift | 10 % |

Bewertung je Kriterium von **1 bis 5**, wobei 5 die beste Bewertung ist. Die gewichtete Gesamtpunktzahl beträgt höchstens 100.

### Bewertungsmatrix

| Bildschirm | Variante | A | B | C | D | E | F | Gesamt |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 1 Start | **a** | 5 | 5 | 5 | 4 | 5 | 4 | **96** |
| | b | 4 | 4 | 5 | 4 | 5 | 4 | 87 |
| 2 WLAN-Prüfung | **a** | 5 | 5 | 5 | 5 | 4 | 5 | **96** |
| | b | 4 | 4 | 5 | 4 | 5 | 4 | 87 |
| 3 Meine Zuhause | a | 4 | 5 | 5 | 4 | 4 | 5 | 89 |
| | **b** | 5 | 4 | 5 | 5 | 5 | 4 | **94** |
| 4 Einrichten | a | 4 | 4 | 5 | 5 | 4 | 4 | 85 |
| | **b** | 5 | 5 | 5 | 4 | 5 | 4 | **96** |
| 5 Tagebuch | **a** | 5 | 5 | 5 | 5 | 4 | 5 | **96** |
| | b | 4 | 4 | 5 | 4 | 5 | 3 | 85 |
| 6 Einstellungen | **a** | 5 | 5 | 5 | 5 | 4 | 5 | **96** |
| | b | 4 | 4 | 5 | 4 | 5 | 3 | 85 |
| 7 Bezahlseite | **a** | 5 | 5 | 5 | 5 | 4 | 5 | **96** |
| | b | 4 | 5 | 5 | 4 | 5 | 4 | 91 |

Die hohen Entwurfswerte beurteilen die vorgeschlagene Oberfläche unter der Voraussetzung, dass ihre Funktionen tatsächlich vorhanden sind. Sie sind ausdrücklich **keine technische Freigabe** des Soll-Konzepts.

### 3.1 Start – Empfehlung 1-a

| Kriterium | Begründung |
|---|---|
| **A – schnell** | Der Hauptknopf nimmt die gesamte verfügbare Breite ein. Die Automatik konkurriert nicht unmittelbar mit der wichtigsten Handlung. |
| **B – lesbar** | Zustand, Strecke, Ziel und WLAN-Befund haben voneinander unterscheidbare Schriftstufen und ausreichenden Abstand. |
| **C – ehrlich** | „Nicht verbunden“ beschreibt einen überprüfbaren Zustand. Es behauptet nicht, dass ohne VPN zwangsläufig jede Verbindung unsicher wäre. |
| **D – vertraut** | Eine hervorgehobene Hauptaktion unten und eine feste Hauptnavigation sind leicht zu verstehen. |
| **E – eigenständig** | Die gezeichnete Verbindung aus Handy, WLAN und Zuhause bildet zusammen mit dem Zeugnis die stärkste eigene Bildsprache. |
| **F – baubar** | Das einspaltige Zeugnis kann bei langen Übersetzungen vertikal wachsen. Die drei Stationsbeschriftungen benötigen einen eigenen Großschrifttest. |

**Entscheidung:** 1-a ist das Gesicht der App. 1-b sieht ebenfalls modern aus, verschiebt den Schwerpunkt aber vom Verbindungszustand auf das ausgewählte Zuhause. Das ist interessant, nicht besser.

Den Ausdruck „Nach Hause tunneln“ würde ich vor Veröffentlichung gegen **„Mit Zuhause verbinden“** testen. „Tunneln“ ist zwar markant, aber für einen Teil der vorgesehenen Laien bereits Fachsprache.

### 3.2 WLAN-Prüfung – Empfehlung 2-a

| Kriterium | Begründung |
|---|---|
| **A – schnell** | Die erforderliche nächste Handlung steht über den Prüfergebnissen. |
| **B – lesbar** | Jede Prüfung hat eine kleine Bezeichnung und eine größere verständliche Antwort. |
| **C – ehrlich** | Noch nicht ausgeführte Prüfungen werden als solche bezeichnet. |
| **D – vertraut** | Befund, Erklärung und erneute Prüfung bilden einen bekannten Diagnoseablauf. |
| **E – eigenständig** | Keine Statistikattrappe, keine Warnfläche und kein globaler Schutzschalter. |
| **F – baubar** | Die vertikale Reihenfolge bleibt auch mit mehrzeiligen Übersetzungen verständlich. |

**Entscheidung:** 2-a gewinnt als primäre Diagnose. Von 2-b würde ich die ehrliche Abstufung der Erreichbarkeit übernehmen.

Die eigentliche Prüfungslogik sollte mindestens folgende Ergebnisse zulassen:

| Prüfung | Mögliche verständliche Ergebnisse |
|---|---|
| Verschlüsselung | Verschlüsselt / Offen / Nicht feststellbar |
| Anmeldung | Anmeldung erkannt / Keine Anmeldung erkannt / Nicht prüfbar |
| Zuhause | Tunnel bestätigt / Router antwortet / Nur Adresse gefunden / Nicht erreichbar / Noch nicht geprüft |

**[Gedächtnis]** Informationen zum aktuellen WLAN sind unter iOS an Voraussetzungen geknüpft. Eine fehlende Berechtigung oder nicht verfügbare Information darf nicht als offenes WLAN interpretiert werden.

### 3.3 Meine Zuhause – Empfehlung 3-b

| Kriterium | Begründung |
|---|---|
| **A – schnell** | Die gesamte Zeile ist als Auswahl vorgesehen. Alle drei Ziele sind unmittelbar sichtbar. |
| **B – lesbar** | Persönliche Namen sind größer als technische Gerätenamen und Zeitangaben. |
| **C – ehrlich** | „Gewählt“ ist klar von „Verbunden“ getrennt. |
| **D – vertraut** | Eine überschaubare Auswahlliste entspricht geläufigen iPhone-Abläufen. |
| **E – eigenständig** | Persönliche Orte und Nutzungszeit statt Länder, Flaggen und Servernummern. |
| **F – baubar** | Lange Ortsnamen müssen umbrechen können. Bei großer Schrift wandert der Auswahlstatus unter den Namen. |

**Entscheidung:** Keine Sonderkarte für das erste Zuhause. Gerade bei wenigen Geräten ist die kompakte Liste das bessere Werkzeug.

Für die kostenlose Version empfehle ich denselben Bildschirm mit einem Ziel. Erst die Betätigung von „Weiteres Zuhause einrichten“ führt zur Erklärung von Plus. Nicht vorher sperren und keine frei erfundenen Beispielrouter als angeblich vorhandene Ziele anzeigen.

### 3.4 Einrichten – Empfehlung 4-b

| Kriterium | Begründung |
|---|---|
| **A – schnell** | Der konkrete Menüweg beseitigt die größte sichtbare Hürde der Einrichtung. |
| **B – lesbar** | Die räumliche Einrückung vermittelt die Menüfolge besser als ein langer Satz mit mehreren Pfeilen. |
| **C – ehrlich** | Ein zweites Gerät, die Kameranutzung und die spätere iOS-Bestätigung sind vorab benannt. |
| **D – vertraut** | Die Menüfolge ist nachvollziehbar; ein klassischer nummerierter Assistent wie 4-a wäre etwas vertrauter. |
| **E – eigenständig** | Eine nützliche Routerzeichnung statt austauschbarer Registrierung oder Sicherheitsillustration. |
| **F – baubar** | Eine eigene schematische Menüzeichnung lässt sich lokalisieren. Router- und FRITZ!OS-Unterschiede brauchen gepflegte Inhalte. |

**Entscheidung:** 4-b hat den größten potenziellen Produktwert aller vierzehn Vorschläge. Nicht aufgrund seiner Ästhetik, sondern weil es ein konkretes Problem löst, das der Nutzer außerhalb der App hat.

Ich würde allerdings zwei getrennte technische Freigaben vorsehen:

| Entwicklungsstand | Zulässiger Haupteinstieg |
|---|---|
| Phase 1: IPSec und IKEv2 | Geführte Dateneingabe mit tatsächlich unterstützten Routerkonfigurationen |
| Phase 2: WireGuard funktionsfähig | QR-Menüfinder aus 4-b, dazu manueller IPSec-Ausweg |

**[Schätzung]** Eine nur technisch lauffähige IPSec-Version ohne überzeugenden Einrichtungsweg wäre noch keine überzeugende Markteinführung für Laien.

### 3.5 Tagebuch – Empfehlung 5-a

| Kriterium | Begründung |
|---|---|
| **A – schnell** | Uhrzeit, WLAN, Zuhause, Dauer und Datenmenge lassen sich direkt ablesen. |
| **B – lesbar** | Einträge benötigen keine Diagrammlegende. Die Tagesdauer ist sofort erfassbar. |
| **C – ehrlich** | Aufgezeichnete Verbindungen werden als einzelne Sitzungen dargestellt, nicht als angeblich vollständiger Sicherheitsnachweis. |
| **D – vertraut** | Chronologische Listen sind für zurückliegende Vorgänge ein vertrautes Muster. |
| **E – eigenständig** | Homevia protokolliert persönliche Verbindungswege statt eines Server-Datenstroms. |
| **F – baubar** | Eine Liste bleibt mit größeren Schriften nutzbar und benötigt weniger Sonderlogik als ein maßstäbliches Zeitdiagramm. |

**Entscheidung:** 5-a. Der grafisch reizvollere Entwurf 5-b ist eine mögliche spätere Ergänzung, sobald die Aufzeichnung nachweislich zuverlässig arbeitet. Bei fünf Minuten Tunnelzeit über einen Zeitraum von 24 Stunden würde die reine Zeitlinie sonst schnell unbrauchbar.

**Zusätzliche Produktanforderung [Schätzung]:** Unter „Verwalten“ gehören mindestens „Einträge löschen“, „Aufzeichnung ausschalten“ und eine verständliche Einstellung zur Aufbewahrungsdauer. Lokale Speicherung allein macht einen Orts- und Zeitverlauf nicht unbedenklich.

### 3.6 Einstellungen – Empfehlung 6-a

| Kriterium | Begründung |
|---|---|
| **A – schnell** | Auto-Schutz kann mit einer direkten Handlung geändert werden. |
| **B – lesbar** | Wenige logisch zusammengehörende Zeilen, keine konkurrierenden Symbole. |
| **C – ehrlich** | Das tatsächliche Verhalten der Automatik ist neben dem Schalter erklärt. |
| **D – vertraut** | Schalter und weiterführende Zeilen entsprechen üblichen iPhone-Einstellungen. |
| **E – eigenständig** | Kein Profil ohne Konto und kein künstlicher Avatar. |
| **F – baubar** | Die Sprachauswahl erhält einen eigenen Bildschirm; damit sind auch große Schriften und alle acht Sprachbezeichnungen realistisch darstellbar. |

**Entscheidung:** 6-a. Die ausgeschriebene Sprachauswahl aus 6-b würde ich unverändert als inhaltliche Grundlage für den Unterbildschirm verwenden, jedoch bei größerer Schrift einspaltig.

Außerdem würde ich den Namen **„Profil“ vollständig streichen**. Ohne Konto hat die App Einstellungen, aber kein Nutzerprofil. Ein künstliches Profil wäre hier bloß ein Überbleibsel des Marktführers.

### 3.7 Bezahlseite – Empfehlung 7-a

| Kriterium | Begründung |
|---|---|
| **A – schnell** | Der Nutzer erkennt ohne Tarifauswahl, was er bereits besitzt und wofür er bezahlt. |
| **B – lesbar** | Gratis, Plus und Preis sind drei deutlich getrennte Abschnitte. |
| **C – ehrlich** | Einmalkauf, kein Abo, kostenlose Alternative, Preis und Wiederherstellung sind sichtbar. |
| **D – vertraut** | Ein einzelner Kaufknopf mit konkretem Preis und Wiederherstellungsoption ist leicht verständlich. |
| **E – eigenständig** | Keine Laufzeitwahl, Rabattmechanik oder künstliche Paketstaffelung. |
| **F – baubar** | Die Listen sind leichter zu lokalisieren als eine mehrspaltige Vergleichstabelle oder eine illustrative Verkaufsseite. |

**Entscheidung:** 7-a als Standardkaufseite. 7-b eignet sich als spätere, kontextbezogene Alternative, wenn der Nutzer ausdrücklich Auto-Schutz einschalten möchte.

Dabei würde ich der Überschrift von 7-b in der Umsetzung die absolute Gewissheit nehmen: „Im nächsten Café geht es von selbst“ ist verkäuferisch stärker, verspricht aber mehr, als iOS unter allen Umständen gewährleisten kann. **„Automatisch nach Hause verbinden“** ist die belastbarere Formulierung.

#### Preis und App-Store-Regeln für diesen Bildschirm

| Thema | Meine Empfehlung | Einordnung |
|---|---|---|
| 9,99 € | Als Ausgangspreis beibehalten, nicht als bewiesen optimal betrachten. | Schätzung |
| Produktart | Dauerhafte Plus-Freischaltung als nicht verbrauchbarer In-App-Kauf umsetzen. | Gedächtnis |
| Preisanzeige | Angezeigten Preis aus den lokalisierten StoreKit-Produktdaten beziehen, nicht fest in die App schreiben. | Gedächtnis |
| Wiederherstellung | Bezahlseite und Einstellungen bieten einen gut sichtbaren Zugang zur Wiederherstellung. | Gedächtnis |
| Kaufzeitpunkt | Erst bei einer ausdrücklich aufgerufenen Plus-Funktion. | Schätzung |
| Gratisversion | Eine tatsächlich funktionierende Verbindung ohne Kauf ermöglichen. | Sichere Auftragsvorgabe |
| Rabatte | Keine künstlichen Streichpreise oder erfundenen Einsparungen. | Schätzung |
| VPN-App-Prüfung | Apples spezielle VPN-Vorgaben, insbesondere Richtlinie 5.4, zusätzlich zu den allgemeinen Kaufregeln prüfen. | Gedächtnis |

**Ein ernstes App-Store-Risiko:** Nach meiner Erinnerung enthält Apples VPN-Richtlinie 5.4 unter anderem Anforderungen an die verwendeten VPN-Schnittstellen, die Einreichung durch eine Organisation und eine klare Information über Datenerhebung und -verwendung vor Kauf beziehungsweise Nutzung des Dienstes. Die aktuelle Originalfassung muss vor Veröffentlichung geprüft werden. Eine zuverlässige Aussage über die Zulassung dieser konkreten App ist ohne diese Prüfung nicht möglich.

Auch die Formulierung „Keine Daten erhoben“ im Soll ist keine automatische Folge davon, dass Homevia keinen eigenen VPN-Server betreibt. Maßgeblich sind die tatsächlich implementierten Datenflüsse einschließlich aller eingebundenen Dienste.

---

### Abschließende Auswahl

| Bildschirm | Umsetzen | Aus der anderen Variante übernehmen |
|---|---|---|
| 1 Start | **1-a Luftlinie** | Den gut sichtbaren Zugang „Meine Zuhause“ aus 1-b |
| 2 WLAN-Prüfung | **2-a Klarer Befund** | Die Unterscheidung von gefundener Adresse und bestätigter Verbindung aus 2-b |
| 3 Meine Zuhause | **3-b Kurze Wege** | Den ausdrücklichen Hinweis aus 3-a, dass Auswählen noch nicht verbindet |
| 4 Einrichten | **4-b Menüfinder** | Die klare Schrittfolge aus 4-a für weiterführende Hilfe |
| 5 Tagebuch | **5-a Tagesverlauf** | Die präzise Erklärung des Aufzeichnungsumfangs aus 5-b |
| 6 Einstellungen | **6-a Schaltzentrale** | Die ausgeschriebenen Sprachbezeichnungen aus 6-b |
| 7 Bezahlseite | **7-a Der faire Unterschied** | Den konkreten Alltagsnutzen aus 7-b bei kontextbezogenen Kaufaufrufen |

**Mein Gesamturteil [Schätzung]:** Homevia sollte nicht versuchen, NordVPN mit weniger Servern und schöneren Farben zu sein. Das wäre ein schwaches Produkt. Der stärkere Ansatz ist ein eigenständiges, leichtes Werkzeug für den eigenen Router: persönliche Strecke, verständliche WLAN-Prüfung, geführte Einrichtung und ein ehrlicher Einmalkauf.

Die größte Gefahr liegt dabei nicht in der Gestaltung, sondern im Abstand zwischen den versprochenen und den technisch nachgewiesenen Funktionen. Insbesondere QR-Einrichtung, automatische Verbindungen, WLAN-Erkennung und vollständiges Tagebuch müssen auf echten Geräten funktionieren, bevor sie zum Verkaufsargument werden. **Erst die Verlässlichkeit macht aus der leichten Oberfläche eine gute App.**
