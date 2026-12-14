# Gegenlesen: frage-design-paket-entwurf-1

Stand: 2026-12-14 17:37 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-paket-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-paket-soll.md docs/qualitaet/gegenlesen/eingabe/design-paket/m-1-start.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-2-add.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-3-detail.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-4-pickup.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-5-returns.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-6-profile.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-7-welcome.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-8-menu.jpg · geschätzte Kosten: 0.95 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Eigener Grundstil

### „Einsatz“

**Inspiration:** Das Regiebuch eines Theaters, in dem eine schmale Stichwortspalte, kräftige Einsatzzeichen und präzise gesetzte Zeitangaben sofort erkennen lassen, wer wann etwas tun muss.

**Schriftpaar:** Barlow Condensed (600, 700) für Überschriften und Einsatzwörter, IBM Plex Sans (400, 500, 600, 700) für Inhalte und Zahlen. Beide nach meinem Kenntnisstand bei Google Fonts erhältlich.

**Kennzeichnung der Verlässlichkeit:**

- **[Sicher]** Aus dem gelieferten Auftrag, dem Soll-Konzept oder den sichtbaren Vergleichsbildern unmittelbar ableitbar.
- **[Gedächtnis]** Fachwissen ohne aktuelle externe Überprüfung.
- **[Entwurf]** Eigene gestalterische Entscheidung; keine empirisch nachgewiesene Überlegenheit.
- **[Schätzung]** Bewertungsurteil ohne Nutzertest.

[Sicher] Die acht Vergleichsbilder sind Nachzeichnungen. Sie erlauben einen Aufbauvergleich mit diesen Darstellungen, aber keinen verlässlichen Vergleich mit der gegenwärtigen Original-App. Insbesondere der vermutete Einstieg von pkge ist kein gesicherter Ist-Zustand.

[Entwurf] Ich verwende bewusst **nicht** den bereits im Soll-Konzept beschriebenen Briefmarkenstil. Keine Abrisskante, keine Briefmarkenzacken, kein Wochenband. Auch die vorgeschlagenen Einstellungen `tiles`, `cards` und `gradient` übernehme ich nicht: Sie widersprechen teilweise den verbindlichen Gestaltungsregeln.

```css
:root {
  --bg: #F3F2F6;
  --card: #FFFFFF;
  --ink: #21192D;
  --sub: #574E63;
  --line: #A69CAF;
  --hair: 1px solid var(--line);
  --ac: #6023A5;
  --onac: #FFFFFF;
  --ac2: #94F1D3;
  --warn: #991C49;
  --ok: #00634F;
  --tint: #E8DEF6;
  --radius: 6px;
  --rule: 3px solid var(--ink);
  --font: "IBM Plex Sans", system-ui, sans-serif;
  --font-head: "Barlow Condensed", "Arial Narrow", sans-serif;
  --font-num: "IBM Plex Sans", system-ui, sans-serif;
}
```

### Gestaltungsprinzipien

| Element | Entscheidung [Entwurf] |
|---|---|
| Erstes Markenzeichen | **Einsatzspalte:** links stehen Handlungen wie HOLEN, PRÜFEN, WARTEN statt Paketdienstlogos. |
| Zweites Markenzeichen | **Doppelstrich:** zwei versetzte Schrägstriche kennzeichnen den nächsten relevanten Einsatz. |
| Drittes Markenzeichen | **Datumsnotation:** kompakte, typografisch eingeklammerte Datumsangaben statt farbiger Statuspillen. |
| Farbe | Dunkles Violett für Aktionen, nahezu schwarzes Aubergine für Text und Menü, helles Mint ausschließlich als Signal auf dunklem Grund. |
| Schriftgrößen | 42–54 px für den Fokus, 26–34 px für Abschnitte, 16–19 px für Nutzinhalt, 13–15 px für Metadaten. |
| Flächen | Durchgehende Satzflächen, Linien und harte Farbwechsel. Keine Schatten. Kleine Radien nur bei Bedienelementen. |
| Diagramme | Ereignisprotokoll, nach Datum sortiertes Aufgabenregister und Erstattungsbuch statt abstrakter Fortschrittsanzeigen. |
| Internationalisierung | Einsatzspalten dürfen wachsen; Bezeichnungen dürfen umbrechen. Beträge und Codes bleiben zusammen. Keine Bedeutung ausschließlich durch Farbe. |

[Gedächtnis] Für die Umsetzung würde ich mindestens 44 × 44 pt große Bedienflächen anstreben. Die kompakte iPhone-Menüleiste mit fünf Einträgen und dem langen Wort „Rücksendungen“ ist dabei die schwierigste Vorgabe.

[Sicher] Sämtliche folgenden Sendungen, Codes, Adressen, Ereignisse und Beträge sind **fiktive Demonstrationsdaten**. Sie behaupten weder eine tatsächlich erfolgte Paketdienstabfrage noch die Gültigkeit eines Codes. Die Schriften müssen im umgebenden Dokument verfügbar sein. Die HTML-Blöcke sind statische Entwürfe, keine Funktions- oder Laufzeittests.

## 2. Bildschirmvarianten

### 1-a Einsatzliste: Statt einer gleichförmigen Sendungsliste führt eine Einsatzspalte durch die heute notwendigen Handlungen, getrennt von rein informativen Sendungsständen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:15px">
      <b style="letter-spacing:1px">PAKETLOTSE</b>
      <span style="color:var(--ac);font-weight:600">Archiv ↗</span>
    </div>
    <div style="display:flex;align-items:end;justify-content:space-between;margin:17px 0 14px">
      <div style="font:700 50px/1 var(--font-head)">Heute</div>
      <b style="font:600 20px var(--font-head);letter-spacing:1px">[ MO 14 DEZ ]</b>
    </div>
    <div style="background:var(--ac);color:var(--onac);padding:17px 16px 19px;display:flex;gap:14px">
      <div style="font:700 48px/1 var(--font-head);color:var(--ac2);letter-spacing:-3px">//</div>
      <div>
        <div style="font:600 17px var(--font-head);letter-spacing:1px;color:var(--ac2)">ZUERST ERLEDIGEN</div>
        <div style="font:700 29px/1.1 var(--font-head);margin:5px 0">Leselampe abholen</div>
        <div style="font-size:16px">Frist heute · Kiosk am Park</div>
        <div style="margin-top:14px;font-weight:700">Abholcode zeigen →</div>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:end;margin-top:22px;padding-bottom:9px;border-bottom:var(--rule)">
      <b style="font:700 26px var(--font-head)">Weitere Einsätze</b>
      <span style="font-size:14px;color:var(--sub)">3 Einträge</span>
    </div>
    <div style="display:grid;grid-template-columns:82px 1fr;gap:10px;padding:16px 0;border-bottom:var(--hair)">
      <b style="font:700 20px var(--font-head);color:var(--warn)">PRÜFEN</b>
      <div><b style="font-size:18px">Mantel · 64,90 €</b><div style="margin-top:4px;color:var(--sub);font-size:15px">Erstattung bis heute erwartet</div></div>
    </div>
    <div style="display:grid;grid-template-columns:82px 1fr;gap:10px;padding:16px 0;border-bottom:var(--hair)">
      <b style="font:700 20px var(--font-head);color:var(--ac)">WARTEN</b>
      <div><b style="font-size:18px">Kopfhörer</b><div style="margin-top:4px;color:var(--sub);font-size:15px">DHL · In Zustellung</div></div>
    </div>
    <div style="display:grid;grid-template-columns:82px 1fr;gap:10px;padding:16px 0;border-bottom:var(--hair)">
      <b style="font:700 20px var(--font-head)">SENDEN</b>
      <div><b style="font-size:18px">Wanderschuhe</b><div style="margin-top:4px;color:var(--sub);font-size:15px">Rücksendefrist: Mi, 16.12.</div></div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:18px 0">
      <b style="font-size:17px">Alle offenen Sendungen</b><b style="color:var(--ac)">4 ansehen →</b>
    </div>
    <div style="font-size:14px;color:var(--sub)">Letzte Aktualisierung: heute, 08:14 Uhr</div>
  </div>
  <nav style="position:absolute;bottom:32px;left:12px;width:366px;height:62px;display:grid;grid-template-columns:84px 73px 52px 111px 46px;align-items:center;text-align:center;background:var(--ink);color:var(--onac);border-radius:var(--radius);font-size:13px">
    <b style="color:var(--ac2)">Sendungen</b><span>Abholen</span>
    <b style="position:relative;top:-9px;background:var(--ac2);color:var(--ink);border-radius:var(--radius);font:600 36px/60px var(--font)">+</b>
    <span>Rücksendungen</span><span>Ich</span>
  </nav>
</div>
```

### 1-b Datumsregie: Statt nach Sendungen ist der Start nach Fälligkeit gegliedert, mit einem eigenen Geldstreifen und einem chronologischen Aufgabenregister.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--onac);padding:52px 20px 20px">
    <div style="display:flex;justify-content:space-between;font-size:15px"><b>PAKETLOTSE</b><span style="color:var(--ac2)">Archiv ↗</span></div>
    <div style="font:700 43px/1 var(--font-head);margin:20px 0 13px"><span style="color:var(--ac2)">//</span> Was ansteht</div>
    <div style="display:flex;justify-content:space-between;align-items:center;border-top:var(--hair);padding-top:14px">
      <div style="font-size:15px">Erstattungen<br>noch offen</div>
      <b style="font:600 32px var(--font-num);color:var(--ac2)">84,90 € ↗</b>
    </div>
  </div>
  <div style="padding:19px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:15px">
      <b style="font:700 25px var(--font-head)">Nach Datum</b>
      <span style="color:var(--ac);font-size:15px;font-weight:600">Nach Sendung ⇄</span>
    </div>
    <div style="display:grid;grid-template-columns:76px 1fr;border-top:var(--rule)">
      <div style="padding-top:13px;color:var(--ac)">
        <b style="font:700 29px var(--font-head)">[14]</b>
        <div style="font-size:14px;font-weight:700">HEUTE</div>
      </div>
      <div>
        <div style="padding:14px 0;border-bottom:var(--hair)">
          <b style="font-size:18px">Leselampe abholen</b>
          <div style="color:var(--warn);font-weight:600;margin-top:4px">Letzter Abholtag</div>
          <div style="margin-top:7px;color:var(--ac);font-weight:600">Zum Code →</div>
        </div>
        <div style="padding:13px 0;border-bottom:var(--hair)">
          <b>Mantel · 64,90 €</b>
          <div style="font-size:15px;margin-top:4px;color:var(--sub)">Erstattung erwartet</div>
        </div>
        <div style="padding:13px 0"><b>Kopfhörer</b><div style="font-size:15px;color:var(--sub);margin-top:4px">DHL · In Zustellung</div></div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:76px 1fr;border-top:var(--rule);padding:13px 0">
      <div><b style="font:700 29px var(--font-head)">[16]</b><div style="font-size:14px">MI</div></div>
      <div><b>Wanderschuhe</b><div style="font-size:15px;color:var(--sub);margin-top:4px">Letzter Rücksendetag</div></div>
    </div>
    <div style="display:grid;grid-template-columns:76px 1fr;border-top:var(--hair);padding:13px 0">
      <div><b style="font:700 29px var(--font-head)">[17]</b><div style="font-size:14px">DO</div></div>
      <div><b>Bettwäsche</b><div style="font-size:15px;color:var(--sub);margin-top:4px">Abholfrist im Paketshop</div></div>
    </div>
  </div>
  <nav style="position:absolute;bottom:32px;left:12px;width:366px;height:62px;display:grid;grid-template-columns:84px 73px 52px 111px 46px;align-items:center;text-align:center;background:var(--ink);color:var(--onac);border-radius:var(--radius);font-size:13px">
    <b style="color:var(--ac2)">Sendungen</b><span>Abholen</span>
    <b style="position:relative;top:-9px;background:var(--ac2);color:var(--ink);border-radius:var(--radius);font:600 36px/60px var(--font)">+</b>
    <span>Rücksendungen</span><span>Ich</span>
  </nav>
</div>
```

### 2-a Sofortscan: Anstelle des mehrteiligen Eingabeformulars öffnet das Plus unmittelbar einen großen Scanner mit anschließendem kompaktem Prüfabschnitt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--onac);padding:52px 20px 25px">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font-size:16px">Abbrechen</b><span style="font-size:14px;color:var(--ac2)">Kamera aktiv</span>
    </div>
    <div style="font:700 39px/1.1 var(--font-head);margin-top:23px">Nummer scannen</div>
    <div style="font-size:15px;margin-top:9px">Sendungsnummer in den Rahmen halten.</div>
    <div style="margin:29px 0 20px;border:var(--rule);border-color:var(--ac2);height:133px;display:flex;align-items:center;justify-content:center">
      <div style="background:var(--card);color:var(--ink);padding:14px 10px;transform:rotate(-3deg);text-align:left">
        <div style="font-size:12px;font-weight:600;letter-spacing:1px">SENDUNGSNUMMER</div>
        <div style="font:600 19px var(--font-num);margin-top:5px">00340434161234567890</div>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:16px">
      <b style="color:var(--ac2)">// Erfasst</b><b>Stattdessen einfügen</b>
    </div>
  </div>
  <div style="padding:23px 20px">
    <div style="font:700 31px var(--font-head)">Kurz prüfen</div>
    <div style="margin-top:15px;font:600 20px var(--font-num);font-variant-numeric:tabular-nums">00340434161234567890</div>
    <div style="padding:17px 0;border-bottom:var(--hair);display:flex;justify-content:space-between;align-items:center">
      <div><b style="font-size:19px">DHL</b><div style="color:var(--ok);font-size:14px;margin-top:3px">Am Nummernmuster erkannt</div></div>
      <b style="color:var(--ac)">Ändern</b>
    </div>
    <div style="padding:17px 0;border-bottom:var(--hair);color:var(--ac);font-weight:600">+ Namen ergänzen, falls gewünscht</div>
    <div style="font-size:14px;color:var(--sub);line-height:1.4;margin-top:17px">Das Kamerabild bleibt auf diesem iPhone.</div>
  </div>
  <div style="position:absolute;bottom:42px;left:20px;right:20px">
    <div style="background:var(--ac);color:var(--onac);padding:18px;border-radius:var(--radius);font-size:19px;font-weight:700;display:flex;justify-content:space-between">
      <span>Sendung speichern</span><span>→</span>
    </div>
  </div>
</div>
```

### 2-b Nummernwerkstatt: Die Nummer selbst ist das Hauptelement, und bei uneindeutiger Erkennung wird die Dienstwahl unmittelbar mit dem Speichern verbunden.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center"><b style="color:var(--ac)">← Zurück</b><span style="font-size:14px;color:var(--sub)">Neue Sendung</span></div>
    <div style="font:700 44px/1 var(--font-head);margin-top:28px">Welche Nummer?</div>
    <div style="display:flex;gap:12px;align-items:center;margin:23px 0 16px">
      <div style="background:var(--ac);color:var(--onac);padding:15px 20px;border-radius:var(--radius);font-weight:700">Einfügen</div>
      <div style="padding:14px 18px;color:var(--ac);font-weight:700">Scannen ↗</div>
    </div>
    <div style="background:var(--card);padding:17px 13px 20px;border-bottom:var(--rule)">
      <div style="display:flex;justify-content:space-between;font-size:14px;color:var(--sub)"><span>Aus der Zwischenablage</span><b style="color:var(--ac)">Bearbeiten</b></div>
      <div style="font:600 27px var(--font-num);margin-top:13px;letter-spacing:0.5px">123456789012</div>
    </div>
    <div style="margin-top:28px;display:flex;gap:13px">
      <b style="font:700 40px/1 var(--font-head);color:var(--warn)">//</b>
      <div>
        <div style="font:700 29px/1.1 var(--font-head)">Dienst nicht eindeutig.</div>
        <div style="font-size:16px;line-height:1.4;margin-top:8px">Welcher Paketdienst steht in deiner Versandmail?</div>
      </div>
    </div>
    <div style="margin-top:22px;border-top:var(--rule)">
      <div style="display:flex;justify-content:space-between;align-items:center;padding:19px 0;border-bottom:var(--hair)">
        <b style="font-size:20px">DHL</b><b style="color:var(--ac)">Als DHL speichern →</b>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;padding:19px 0;border-bottom:var(--hair)">
        <b style="font-size:20px">FedEx</b><b style="color:var(--ac)">Als FedEx speichern →</b>
      </div>
      <div style="padding:18px 0;color:var(--ac);font-weight:600">Anderen Paketdienst wählen</div>
    </div>
    <div style="margin-top:15px;color:var(--sub);font-size:15px;line-height:1.45">Du kannst der Sendung nach dem Speichern einen Namen geben.</div>
  </div>
  <div style="position:absolute;bottom:40px;left:20px;right:20px;border-top:var(--hair);padding-top:13px;color:var(--sub);font-size:14px">Keine automatische Auswahl bei Zweifeln.</div>
</div>
```

### 3-a Ereignisprotokoll: Statt Statuskarte, Kartenplatzhalter und Punktzeitleiste erhält die Sendung einen groß gesetzten Ist-Stand und ein nach Tagen gegliedertes Ereignisprotokoll.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="color:var(--ac)">← Sendungen</b><b style="font-size:17px">Bearbeiten</b>
    </div>
    <div style="margin-top:28px;font-size:19px;font-weight:600">Kopfhörer · DHL</div>
    <div style="font:700 47px/1 var(--font-head);color:var(--ac);margin-top:9px">In Zustellung</div>
    <div style="margin-top:11px;font-size:16px">Heute erwartet · Angabe von DHL</div>
    <div style="margin-top:19px;display:flex;justify-content:space-between;align-items:center;border-top:var(--hair);border-bottom:var(--hair);padding:14px 0">
      <span style="font:500 16px var(--font-num)">00340434161234567890</span><b style="color:var(--ac);font-size:14px">Kopieren</b>
    </div>
    <div style="color:var(--ac);font-weight:700;padding:17px 0;font-size:17px">Beim Paketdienst ansehen ↗</div>
    <div style="display:flex;justify-content:space-between;align-items:end;border-bottom:var(--rule);padding-bottom:8px;margin-top:9px">
      <b style="font:700 28px var(--font-head)">Verlauf</b>
      <span style="font-size:14px;color:var(--sub)">Quelle: DHL</span>
    </div>
    <div style="font:700 18px var(--font-head);letter-spacing:1px;margin-top:13px;color:var(--ac)">[ MO 14 DEZ ]</div>
    <div style="display:grid;grid-template-columns:68px 1fr;padding:12px 0;border-bottom:var(--hair)">
      <b style="font:600 16px var(--font-num)">08:14</b>
      <div><b>In Zustellung</b><div style="font-size:14px;color:var(--sub)">Köln</div></div>
    </div>
    <div style="display:grid;grid-template-columns:68px 1fr;padding:12px 0;border-bottom:var(--hair)">
      <span>05:02</span><div>Im Zustellzentrum<div style="font-size:14px;color:var(--sub)">Köln</div></div>
    </div>
    <div style="font:700 18px var(--font-head);letter-spacing:1px;margin-top:13px">[ SO 13 DEZ ]</div>
    <div style="display:grid;grid-template-columns:68px 1fr;padding:12px 0;border-bottom:var(--hair)">
      <span>22:40</span><div>Im Paketzentrum bearbeitet<div style="font-size:14px;color:var(--sub)">Hagen</div></div>
    </div>
    <div style="padding-top:14px;color:var(--ac);font-weight:600">Frühere Ereignisse anzeigen</div>
  </div>
  <div style="position:absolute;left:20px;right:20px;bottom:40px">
    <div style="font-size:14px;color:var(--sub);margin-bottom:10px">Schon angekommen?</div>
    <div style="background:var(--ac);color:var(--onac);padding:17px;border-radius:var(--radius);font-weight:700;display:flex;justify-content:space-between">
      <span>Als zugestellt markieren</span><span>→</span>
    </div>
  </div>
</div>
```

### 3-b Stationswechsel: Ein kontrastreicher Statuskopf und eine horizontale Gegenüberstellung tatsächlicher Stationen ersetzen die große Karte und die durchgehend vertikale Darstellung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--onac);padding:52px 20px 25px">
    <div style="display:flex;justify-content:space-between;align-items:center"><b>← Zurück</b><span>Ändern</span></div>
    <div style="margin-top:25px;font:700 42px/1 var(--font-head)">Kopfhörer</div>
    <div style="margin-top:8px;color:var(--ac2);font:600 27px var(--font-head)">// In Zustellung</div>
    <div style="display:flex;justify-content:space-between;align-items:center;border-top:var(--hair);padding-top:15px;margin-top:20px;font-size:15px">
      <span>DHL · 00340434161234567890</span><b style="color:var(--ac2)">Kopie</b>
    </div>
  </div>
  <div style="padding:22px 20px 0">
    <div style="font:700 28px var(--font-head)">Letzte Stationen</div>
    <div style="display:grid;grid-template-columns:1fr 35px 1fr;align-items:center;margin-top:18px">
      <div style="border-top:var(--rule);padding-top:12px">
        <div style="font-size:14px;color:var(--sub)">So, 13.12.</div>
        <b style="font-size:22px">Hagen</b>
        <div style="font-size:15px;margin-top:5px">Paketzentrum</div>
      </div>
      <b style="text-align:center;font-size:23px;color:var(--ac)">→</b>
      <div style="border-top:var(--rule);border-color:var(--ac);padding-top:12px">
        <div style="font-size:14px;color:var(--sub)">Mo, 14.12.</div>
        <b style="font-size:22px;color:var(--ac)">Köln</b>
        <div style="font-size:15px;margin-top:5px">Zustellung</div>
      </div>
    </div>
    <div style="background:var(--tint);padding:16px;margin-top:24px">
      <b style="font-size:18px">Heute erwartet</b>
      <div style="font-size:14px;margin-top:5px">Angabe von DHL · kein Zeitfenster</div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:end;margin-top:23px;padding-bottom:9px;border-bottom:var(--rule)">
      <b style="font:700 25px var(--font-head)">Heute in Köln</b>
      <span style="font-size:14px">14.12.</span>
    </div>
    <div style="display:flex;gap:20px;padding:13px 0;border-bottom:var(--hair)"><b>08:14</b><b>In Zustellung</b></div>
    <div style="display:flex;gap:20px;padding:13px 0;border-bottom:var(--hair)"><span>05:02</span><span>Im Zustellzentrum</span></div>
    <div style="padding:15px 0;font-weight:600;color:var(--ac)">Gesamte Zeitleiste →</div>
  </div>
  <div style="position:absolute;bottom:40px;left:20px;right:20px">
    <div style="color:var(--ac);font-weight:700;padding:15px 0">Beim Paketdienst ansehen ↗</div>
    <div style="padding:16px;border:var(--rule);border-color:var(--ac);color:var(--ac);font-weight:700;border-radius:var(--radius)">Als zugestellt markieren</div>
  </div>
</div>
```

### 4-a Vorzeigen: Statt eines verkürzten Sendungsverlaufs stehen der groß gesetzte persönliche Abholcode, die heutige Frist und der konkrete Abholort im Vordergrund.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <div style="font:700 42px/1 var(--font-head)">Abholen</div>
      <span style="font-size:16px;color:var(--ac);font-weight:600">2 bereit</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:22px;padding:12px 0;border-top:var(--rule);border-bottom:var(--hair)">
      <b style="font-size:19px">Leselampe</b><b style="color:var(--warn)">Nur bis heute</b>
    </div>
  </div>
  <div style="margin-top:18px;padding:20px;background:var(--ink);color:var(--onac)">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="color:var(--ac2);font:700 20px var(--font-head);letter-spacing:1px">// DEIN ABHOLCODE</b>
      <span style="font-size:14px">Ausblenden</span>
    </div>
    <div style="font:700 56px/1.4 var(--font-num);letter-spacing:3px;font-variant-numeric:tabular-nums">M7K 48P</div>
    <div style="font-size:14px">Von dir eingetragen · Zum Vorzeigen</div>
  </div>
  <div style="padding:20px 20px 0">
    <div style="font:700 29px var(--font-head)">Kiosk am Park</div>
    <div style="font-size:17px;margin-top:5px">Neusser Straße 180, Köln</div>
    <div style="font-size:16px;color:var(--ac);font-weight:600;margin-top:13px">Weg anzeigen ↗</div>
    <div style="margin-top:21px;padding:14px 0;border-top:var(--hair);border-bottom:var(--hair);display:flex;justify-content:space-between;align-items:center">
      <div><b>Erinnerung</b><div style="font-size:14px;color:var(--sub);margin-top:4px">Heute um 16:00 Uhr</div></div>
      <b style="color:var(--ac)">Ändern</b>
    </div>
    <div style="background:var(--ac);color:var(--onac);font-weight:700;padding:16px;border-radius:var(--radius);margin-top:16px;display:flex;justify-content:space-between">
      <span>Als abgeholt markieren</span><span>→</span>
    </div>
    <div style="margin-top:21px;padding-top:12px;border-top:var(--rule);display:flex;justify-content:space-between;align-items:center">
      <div><b>Bettwäsche</b><div style="font-size:14px;color:var(--sub);margin-top:3px">Paketshop · bis Do, 17.12.</div></div>
      <b style="color:var(--ac)">Code →</b>
    </div>
  </div>
  <nav style="position:absolute;bottom:32px;left:12px;width:366px;height:62px;display:grid;grid-template-columns:84px 73px 52px 111px 46px;align-items:center;text-align:center;background:var(--ink);color:var(--onac);border-radius:var(--radius);font-size:13px">
    <span>Sendungen</span><b style="color:var(--ac2)">Abholen</b>
    <b style="position:relative;top:-9px;background:var(--ac2);color:var(--ink);border-radius:var(--radius);font:600 36px/60px var(--font)">+</b>
    <span>Rücksendungen</span><span>Ich</span>
  </nav>
</div>
```

### 4-b Ortsregister: Statt einer einzelnen Sendungsdetailseite bündelt ein nach Abholorten sortiertes Register mehrere Sendungen und zeigt Codes erst innerhalb des ausgewählten Ortes.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="font-size:15px;color:var(--sub);font-weight:600">ABHOLEN · 2 ORTE</div>
    <div style="font:700 42px/1.05 var(--font-head);margin-top:12px">Wohin musst du?</div>
    <div style="display:flex;justify-content:space-between;margin-top:19px;font-size:15px"><b style="color:var(--ac)">Nach Frist</b><span>Nach Ort sortieren</span></div>
    <div style="padding:15px 0;border-top:var(--rule);margin-top:16px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <b style="font:700 24px var(--font-head);color:var(--warn)">[ HEUTE ]</b>
        <b style="color:var(--ac)">Route ↗</b>
      </div>
      <div style="font:700 29px var(--font-head);margin-top:7px">Kiosk am Park</div>
      <div style="font-size:16px;margin-top:4px">Neusser Straße 180, Köln</div>
    </div>
    <div style="border-left:var(--rule);border-color:var(--ac);padding:4px 0 5px 15px">
      <div style="display:flex;justify-content:space-between">
        <b style="font-size:18px">Leselampe</b><span style="font-size:14px;color:var(--sub)">Hermes</span>
      </div>
      <div style="background:var(--card);padding:12px 13px;margin-top:12px">
        <div style="font-size:14px;color:var(--sub)">Dein eingetragener Code</div>
        <div style="font:700 43px/1.35 var(--font-num);letter-spacing:2px">M7K 48P</div>
        <b style="font-size:15px;color:var(--ac)">Code ausblenden</b>
      </div>
      <div style="margin-top:15px;display:flex;justify-content:space-between;align-items:center;font-size:15px">
        <span>Erinnerung: 16:00</span><b style="color:var(--ac)">Ändern</b>
      </div>
      <div style="margin-top:17px;font-weight:700;color:var(--ac)">Abholung bestätigen →</div>
    </div>
    <div style="border-top:var(--rule);margin-top:20px;padding-top:13px">
      <b style="font:700 20px var(--font-head)">[ DO 17 DEZ ]</b>
      <div style="display:flex;justify-content:space-between;align-items:center;margin-top:7px">
        <div><b style="font-size:18px">Paketshop am Ring</b><div style="color:var(--sub);font-size:15px;margin-top:5px">Bettwäsche · 1 Sendung</div></div>
        <b style="color:var(--ac)">Öffnen</b>
      </div>
    </div>
  </div>
  <nav style="position:absolute;bottom:32px;left:12px;width:366px;height:62px;display:grid;grid-template-columns:84px 73px 52px 111px 46px;align-items:center;text-align:center;background:var(--ink);color:var(--onac);border-radius:var(--radius);font-size:13px">
    <span>Sendungen</span><b style="color:var(--ac2)">Abholen</b>
    <b style="position:relative;top:-9px;background:var(--ac2);color:var(--ink);border-radius:var(--radius);font:600 36px/60px var(--font)">+</b>
    <span>Rücksendungen</span><span>Ich</span>
  </nav>
</div>
```

### 5-a Erstattungsbuch: An die Stelle des Archivs tritt ein rechnerisch nachvollziehbares Erstattungsbuch mit getrennten Bereichen für ausstehendes Geld und noch nicht abgeschickte Ware.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <span style="font:700 32px var(--font-head)">Rücksendungen</span>
      <b style="color:var(--ac);font-size:15px">+ Erfassen</b>
    </div>
    <div style="margin-top:24px;background:var(--ink);color:var(--onac);padding:17px 16px 19px">
      <div style="font-size:16px;font-weight:600;color:var(--ac2)">// NOCH OFFEN</div>
      <div style="font:700 45px/1.35 var(--font-num);font-variant-numeric:tabular-nums">84,90 €</div>
      <div style="font-size:15px">2 abgeschickte Rücksendungen</div>
    </div>
    <div style="font:700 27px var(--font-head);margin-top:21px;border-bottom:var(--rule);padding-bottom:8px">Geld ausstehend</div>
    <div style="padding:14px 0;border-bottom:var(--hair)">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <b style="font-size:19px">Mantel</b><b style="font:600 20px var(--font-num)">64,90 €</b>
      </div>
      <div style="font-size:15px;color:var(--sub);margin-top:5px">Abgeschickt am 02.12.</div>
      <div style="display:flex;justify-content:space-between;align-items:center;margin-top:8px">
        <b style="color:var(--warn);font-size:15px">Bis heute erwartet</b>
        <b style="color:var(--ac);font-size:15px">Prüfen →</b>
      </div>
    </div>
    <div style="padding:14px 0;border-bottom:var(--hair)">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <b style="font-size:19px">Gürtel</b><b style="font:600 20px var(--font-num)">20,00 €</b>
      </div>
      <div style="font-size:15px;color:var(--sub);margin-top:5px">Abgeschickt am 08.12.</div>
      <div style="font-size:15px;margin-top:8px">Bis 21.12. erwartet</div>
    </div>
    <div style="font:700 27px var(--font-head);margin-top:20px;border-bottom:var(--rule);padding-bottom:8px">Noch abschicken</div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:14px 0">
      <div><b style="font-size:18px">Wanderschuhe</b><div style="color:var(--sub);font-size:15px;margin-top:4px">Frist: Mi, 16.12.</div></div>
      <b style="color:var(--ac)">Erledigen →</b>
    </div>
    <div style="font-size:14px;color:var(--sub);margin-top:7px">Beträge und Termine von dir eingetragen.</div>
  </div>
  <nav style="position:absolute;bottom:32px;left:12px;width:366px;height:62px;display:grid;grid-template-columns:84px 73px 52px 111px 46px;align-items:center;text-align:center;background:var(--ink);color:var(--onac);border-radius:var(--radius);font-size:13px">
    <span>Sendungen</span><span>Abholen</span>
    <b style="position:relative;top:-9px;background:var(--ac2);color:var(--ink);border-radius:var(--radius);font:600 36px/60px var(--font)">+</b>
    <b style="color:var(--ac2)">Rücksendungen</b><span>Ich</span>
  </nav>
</div>
```

### 5-b Fälligkeitsregie: Statt einer historischen Liste führt die nächste konkrete Entscheidung durch ein chronologisches Register von Erstattungen und Rücksendefristen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font-size:15px;letter-spacing:0.5px">RÜCKSENDUNGEN</b>
      <b style="color:var(--ac)">+ Erfassen</b>
    </div>
    <div style="font:700 39px/1.05 var(--font-head);margin:24px 0 17px">Ist das Geld<br>schon da?</div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:12px 0;border-top:var(--rule);border-bottom:var(--hair)">
      <span style="font-weight:600">Insgesamt noch offen</span>
      <b style="font:700 25px var(--font-num);color:var(--ac)">84,90 €</b>
    </div>
    <div style="margin-top:19px;display:grid;grid-template-columns:72px 1fr;gap:8px">
      <div style="color:var(--warn)"><b style="font:700 33px var(--font-head)">[14]</b><div style="font-size:14px;font-weight:700">HEUTE</div></div>
      <div>
        <div style="display:flex;justify-content:space-between;align-items:center"><b style="font-size:20px">Mantel</b><b style="font:600 18px var(--font-num)">64,90 €</b></div>
        <div style="font-size:15px;line-height:1.4;margin-top:6px">Am 02.12. abgeschickt.<br>Erstattung bis heute erwartet.</div>
        <div style="background:var(--ac);color:var(--onac);padding:14px 12px;border-radius:var(--radius);font-weight:700;margin-top:14px">Als erstattet markieren</div>
        <div style="color:var(--ac);font-weight:600;margin-top:13px">Später erinnern</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:72px 1fr;gap:8px;margin-top:19px;padding:15px 0;border-top:var(--rule)">
      <div><b style="font:700 30px var(--font-head)">[16]</b><div style="font-size:14px">MI</div></div>
      <div><b style="font-size:18px">Wanderschuhe</b><div style="margin-top:5px;font-size:15px">Letzter Tag zum Abschicken</div><div style="margin-top:9px;font-weight:600;color:var(--ac)">Versand eintragen →</div></div>
    </div>
    <div style="display:grid;grid-template-columns:72px 1fr;gap:8px;padding:15px 0;border-top:var(--hair)">
      <div><b style="font:700 30px var(--font-head)">[21]</b><div style="font-size:14px">MO</div></div>
      <div>
        <div style="display:flex;justify-content:space-between"><b style="font-size:18px">Gürtel</b><b>20,00 €</b></div>
        <div style="font-size:15px;color:var(--sub);line-height:1.45;margin-top:5px">Abgeschickt am 08.12.<br>Erstattung bis 21.12. erwartet.</div>
      </div>
    </div>
    <div style="color:var(--sub);font-size:14px">Alle Termine von dir eingetragen.</div>
  </div>
  <nav style="position:absolute;bottom:32px;left:12px;width:366px;height:62px;display:grid;grid-template-columns:84px 73px 52px 111px 46px;align-items:center;text-align:center;background:var(--ink);color:var(--onac);border-radius:var(--radius);font-size:13px">
    <span>Sendungen</span><span>Abholen</span>
    <b style="position:relative;top:-9px;background:var(--ac2);color:var(--ink);border-radius:var(--radius);font:600 36px/60px var(--font)">+</b>
    <b style="color:var(--ac2)">Rücksendungen</b><span>Ich</span>
  </nav>
</div>
```

### 6-a Mein Bestand: Statt eines Premium-Werbeblocks über Einstellungen beginnt die Seite mit dem tatsächlichen Nutzungsumfang und den lokal verwalteten Daten.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="font:700 44px/1 var(--font-head)">Mein Paketlotse</div>
    <div style="margin-top:20px;display:flex;justify-content:space-between;align-items:end;border-bottom:var(--rule);padding-bottom:12px">
      <div><b style="font:700 27px var(--font-head)">Gratis</b><div style="font-size:15px;color:var(--sub);margin-top:4px">Ohne Konto · ohne Werbung</div></div>
      <b style="color:var(--ac)">Plus ansehen</b>
    </div>
    <div style="padding:17px 0">
      <div style="display:flex;align-items:baseline;gap:11px">
        <b style="font:700 35px var(--font-num)">4 von 5</b>
        <span style="font-size:16px">Sendungen offen</span>
      </div>
      <div style="display:flex;gap:5px;margin-top:10px">
        <div style="height:9px;flex:1;background:var(--ac)"></div>
        <div style="height:9px;flex:1;background:var(--ac)"></div>
        <div style="height:9px;flex:1;background:var(--ac)"></div>
        <div style="height:9px;flex:1;background:var(--ac)"></div>
        <div style="height:9px;flex:1;background:var(--tint)"></div>
      </div>
    </div>
    <div style="font:700 25px var(--font-head);margin-top:10px;padding-bottom:8px;border-bottom:var(--rule)">Auf diesem iPhone</div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:14px 0;border-bottom:var(--hair)"><b>Archiv</b><span style="color:var(--ac)">18 Sendungen →</span></div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:14px 0;border-bottom:var(--hair)"><b>Erinnerungen</b><span style="color:var(--ac)">Verwalten →</span></div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:14px 0;border-bottom:var(--hair)"><b>Automatische Abfrage</b><span style="color:var(--sub)">Aus</span></div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:14px 0;border-bottom:var(--hair)"><b>Sprache</b><span style="color:var(--ac)">Deutsch →</span></div>
    <div style="margin-top:21px;font:700 25px var(--font-head);padding-bottom:8px;border-bottom:var(--rule)">Daten &amp; Hilfe</div>
    <div style="font-size:15px;line-height:1.45;color:var(--sub);margin-top:12px">Namen, Beträge und Abholcodes bleiben auf deinem iPhone.</div>
    <div style="display:flex;justify-content:space-between;margin-top:15px;color:var(--ac);font-weight:600;font-size:15px"><span>Datenschutz →</span><span>Hilfe &amp; Kontakt →</span></div>
  </div>
  <nav style="position:absolute;bottom:32px;left:12px;width:366px;height:62px;display:grid;grid-template-columns:84px 73px 52px 111px 46px;align-items:center;text-align:center;background:var(--ink);color:var(--onac);border-radius:var(--radius);font-size:13px">
    <span>Sendungen</span><span>Abholen</span>
    <b style="position:relative;top:-9px;background:var(--ac2);color:var(--ink);border-radius:var(--radius);font:600 36px/60px var(--font)">+</b>
    <span>Rücksendungen</span><b style="color:var(--ac2)">Ich</b>
  </nav>
</div>
```

### 6-b Kontrollpult: Statt Kontofunktionen und einer einheitlichen Einstellungsliste stehen die tatsächlich eingerichteten Erinnerungen in einem eigenen Steuerbereich über dem Tarif.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--onac);padding:52px 20px 23px">
    <div style="display:flex;justify-content:space-between;align-items:center"><b style="font-size:16px">ICH</b><span style="color:var(--ac2)">Hilfe ↗</span></div>
    <div style="font:700 38px/1.08 var(--font-head);margin-top:22px">Woran soll ich<br>dich erinnern?</div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding-top:16px;margin-top:18px;border-top:var(--hair)">
      <span style="font-size:15px;color:var(--ac2)">Mitteilungen erlaubt</span><b>Ändern →</b>
    </div>
  </div>
  <div style="padding:10px 20px 0">
    <div style="display:grid;grid-template-columns:1fr auto;gap:12px;align-items:center;padding:13px 0;border-bottom:var(--hair)">
      <b>Liefertag</b><span style="color:var(--ok);font-weight:600">08:00 Uhr</span>
    </div>
    <div style="display:grid;grid-template-columns:1fr auto;gap:12px;align-items:center;padding:13px 0;border-bottom:var(--hair)">
      <b>Abholfrist</b><span style="color:var(--ok);font-weight:600">1 Tag vorher</span>
    </div>
    <div style="display:grid;grid-template-columns:1fr auto;gap:12px;align-items:center;padding:13px 0;border-bottom:var(--hair)">
      <b>Rücksendefrist</b><span style="color:var(--ok);font-weight:600">2 Tage vorher</span>
    </div>
    <div style="display:grid;grid-template-columns:1fr auto;gap:12px;align-items:center;padding:13px 0;border-bottom:var(--hair)">
      <b>Erstattung</b><span style="color:var(--ok);font-weight:600">Am Fälligkeitstag</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:22px;padding-bottom:10px;border-bottom:var(--rule)">
      <b style="font:700 25px var(--font-head)">Dein Tarif</b><b style="color:var(--ac)">Vergleichen →</b>
    </div>
    <div style="margin-top:13px;font-size:17px"><b>Gratis</b> · 4 von 5 Sendungen offen</div>
    <div style="margin-top:7px;color:var(--sub);font-size:15px">Plus: 9,99 € im Jahr oder 1,99 € im Monat</div>
    <div style="margin-top:21px;border-top:var(--rule);display:flex;justify-content:space-between;align-items:center;padding:14px 0;border-bottom:var(--hair)">
      <b>Archiv &amp; Daten</b><b style="color:var(--ac)">Öffnen →</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:14px 0;font-size:15px;color:var(--ac);font-weight:600">
      <span>Sprache</span><span>Datenschutz</span><span>Abfrage</span>
    </div>
  </div>
  <nav style="position:absolute;bottom:32px;left:12px;width:366px;height:62px;display:grid;grid-template-columns:84px 73px 52px 111px 46px;align-items:center;text-align:center;background:var(--ink);color:var(--onac);border-radius:var(--radius);font-size:13px">
    <span>Sendungen</span><span>Abholen</span>
    <b style="position:relative;top:-9px;background:var(--ac2);color:var(--ink);border-radius:var(--radius);font:600 36px/60px var(--font)">+</b>
    <span>Rücksendungen</span><b style="color:var(--ac2)">Ich</b>
  </nav>
</div>
```

### 7-a Erst der Nutzen: Statt einer vorgeschalteten Bezahlseite beginnt der Einstieg mit einer unmittelbar nutzbaren Eingabe und einem beispielhaften Anwendungsfall.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:55px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font-size:15px;letter-spacing:1px">PAKETLOTSE</b>
      <span style="color:var(--ac);font-size:15px;font-weight:600">Überspringen</span>
    </div>
    <div style="font:700 51px/1.02 var(--font-head);margin-top:35px">Was kommt?<br>Was muss weg?<br><span style="color:var(--ac)">Was fehlt?</span></div>
    <div style="font-size:18px;line-height:1.4;margin-top:16px">Deine Lieferungen, Abholfristen und Rückzahlungen an einem Ort.</div>
    <div style="margin-top:25px;border-top:var(--rule);padding-top:12px">
      <div style="font-size:14px;color:var(--sub);letter-spacing:1px">SO SIEHT DAS AUS · BEISPIEL</div>
      <div style="display:grid;grid-template-columns:77px 1fr;gap:9px;padding:14px 0;border-bottom:var(--hair)">
        <b style="color:var(--ac);font:700 20px var(--font-head)">HEUTE</b>
        <div><b>Leselampe abholen</b><div style="color:var(--sub);font-size:15px;margin-top:4px">Code direkt zur Hand</div></div>
      </div>
      <div style="display:grid;grid-template-columns:77px 1fr;gap:9px;padding:14px 0;border-bottom:var(--hair)">
        <b style="color:var(--ac);font:700 20px var(--font-head)">OFFEN</b>
        <div><b>64,90 € für den Mantel</b><div style="color:var(--sub);font-size:15px;margin-top:4px">Erstattung im Blick behalten</div></div>
      </div>
    </div>
    <div style="margin-top:20px;font-size:16px;line-height:1.5"><b>Kein Konto. Keine Werbung.</b><br>Bis zu fünf offene Sendungen gratis.</div>
  </div>
  <div style="position:absolute;left:22px;right:22px;bottom:39px">
    <div style="background:var(--ac);color:var(--onac);padding:18px;border-radius:var(--radius);font-weight:700;font-size:19px;display:flex;justify-content:space-between">
      <span>Erste Sendung scannen</span><span>→</span>
    </div>
    <div style="padding:15px 0;color:var(--ac);font-size:17px;font-weight:700">Nummer einfügen</div>
    <div style="font-size:14px;color:var(--sub);line-height:1.35">Die Kamera wird erst beim Scannen benötigt.</div>
  </div>
</div>
```

### 7-b Offener Tarifvergleich: Statt eines Premium-Vollbilds mit Werbegrafik und Vorteilscheckliste stehen kostenloser Einstieg und vollständige Abo-Kosten gleichberechtigt im Satzspiegel.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font-size:15px;letter-spacing:1px">PAKETLOTSE</b>
      <b style="color:var(--ac);font-size:16px">Schließen</b>
    </div>
    <div style="font:700 40px/1.05 var(--font-head);margin-top:24px">Wie viele Pakete<br>hast du unterwegs?</div>
    <div style="margin-top:21px;padding:14px 0;border-top:var(--rule);border-bottom:var(--hair)">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <b style="font:700 25px var(--font-head)">Bis zu fünf offene</b><b style="font-size:19px">0 €</b>
      </div>
      <div style="font-size:15px;margin-top:6px">Sendungen, Abholcodes und Fristen.</div>
      <div style="font-weight:700;color:var(--ac);margin-top:13px;font-size:17px">Gratis starten →</div>
    </div>
    <div style="margin-top:18px;font:700 28px var(--font-head)">Paketlotse Plus</div>
    <div style="font-size:16px;line-height:1.4;margin-top:6px">Unbegrenzt offene Sendungen und die Summe deiner ausstehenden Erstattungen.</div>
    <div style="background:var(--tint);border-left:var(--rule);border-color:var(--ac);padding:13px;margin-top:15px">
      <div style="display:flex;justify-content:space-between;align-items:center"><b>Jahresabo</b><b style="font:700 20px var(--font-num)">9,99 €/Jahr</b></div>
      <div style="font-size:14px;color:var(--ac);font-weight:600;margin-top:4px">Ausgewählt · 7 Tage gratis testen</div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:15px 13px;border-bottom:var(--hair)">
      <b>Monatsabo</b><b style="font:600 18px var(--font-num)">1,99 €/Monat</b>
    </div>
    <div style="margin-top:15px;font-size:14px;line-height:1.4">Nach 7 Tagen 9,99 € pro Jahr. Das Abo verlängert sich automatisch, bis du es kündigst. Verwaltung im App Store.</div>
    <div style="background:var(--ac);color:var(--onac);font-weight:700;font-size:17px;padding:16px;border-radius:var(--radius);margin-top:15px;display:flex;justify-content:space-between">
      <span>7 Tage gratis testen</span><span>→</span>
    </div>
    <div style="margin-top:16px;color:var(--ac);font-size:15px;font-weight:600">Käufe wiederherstellen</div>
    <div style="display:flex;gap:23px;margin-top:13px;color:var(--ac);font-size:14px"><span>Datenschutz</span><span>Nutzungsbedingungen</span></div>
  </div>
</div>
```

### 8-a Schwebende Setzleiste: Eine dunkle, vom Bildschirmrand abgesetzte Wortleiste mit erhöhtem Plus ersetzt die feststehende Symbolnavigation und den Hinzufügen-Knopf oben rechts.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font-size:15px;letter-spacing:1px">SENDUNGEN</b>
      <b style="color:var(--ac)">Bearbeiten</b>
    </div>
    <div style="font:700 43px var(--font-head);margin-top:18px">Dein Bestand</div>
    <div style="display:flex;gap:25px;margin-top:17px;padding-bottom:13px;border-bottom:var(--rule);font-size:17px">
      <b style="color:var(--ac)">Offen · 4</b><span>Archiv · 18</span>
    </div>
    <div style="padding:15px 0;display:flex;justify-content:space-between;align-items:center;border-bottom:var(--hair)">
      <div><b style="font-size:18px">Leselampe</b><div style="font-size:15px;color:var(--sub);margin-top:4px">Hermes · Abholbereit</div></div>
      <b style="color:var(--warn);font:700 20px var(--font-head)">[ HEUTE ]</b>
    </div>
    <div style="padding:15px 0;display:flex;justify-content:space-between;align-items:center;border-bottom:var(--hair)">
      <div><b style="font-size:18px">Kopfhörer</b><div style="font-size:15px;color:var(--sub);margin-top:4px">DHL · In Zustellung</div></div>
      <b style="font:700 20px var(--font-head)">[ 14 DEZ ]</b>
    </div>
    <div style="padding:15px 0;display:flex;justify-content:space-between;align-items:center;border-bottom:var(--hair)">
      <div><b style="font-size:18px">Bettwäsche</b><div style="font-size:15px;color:var(--sub);margin-top:4px">Paketshop · Abholbereit</div></div>
      <b style="font:700 20px var(--font-head)">[ 17 DEZ ]</b>
    </div>
    <div style="padding:15px 0;display:flex;justify-content:space-between;align-items:center;border-bottom:var(--hair)">
      <div><b style="font-size:18px">Bücherregal</b><div style="font-size:15px;color:var(--sub);margin-top:4px">GLS · Angekündigt</div></div>
      <span style="font-size:14px;color:var(--sub)">Kein Termin</span>
    </div>
    <div style="margin-top:30px;padding-top:15px;border-top:var(--rule)">
      <div style="display:flex;justify-content:space-between;align-items:center"><b style="font:700 25px var(--font-head)">Zuletzt zugestellt</b><b style="color:var(--ac)">Archiv →</b></div>
      <div style="margin-top:13px;font-size:16px"><b>Roman „Der Schwarm“</b></div>
      <div style="font-size:15px;margin-top:5px;color:var(--sub)">Gestern zugestellt · Deutsche Post</div>
      <div style="display:flex;gap:22px;margin-top:17px;font-size:15px;font-weight:600"><span style="color:var(--ac)">Wiederherstellen</span><span style="color:var(--warn)">Löschen</span></div>
    </div>
  </div>
  <nav style="position:absolute;bottom:32px;left:12px;width:366px;height:62px;display:grid;grid-template-columns:84px 73px 52px 111px 46px;align-items:center;text-align:center;background:var(--ink);color:var(--onac);border-radius:var(--radius);font-size:13px">
    <b style="color:var(--ac2)">Sendungen</b><span>Abholen</span>
    <b style="position:relative;top:-9px;background:var(--ac2);color:var(--ink);border-radius:var(--radius);font:600 36px/60px var(--font)">+</b>
    <span>Rücksendungen</span><span>Ich</span>
  </nav>
</div>
```

### 8-b Einzugsfach: Das mittige Plus öffnet unmittelbar einen integrierten Eingabebereich über einer zweigeteilten schwebenden Navigation, statt zum oberen Bildschirmrand zu führen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font-size:15px;letter-spacing:1px">PAKETLOTSE</b><span style="color:var(--ac)">Archiv ↗</span>
    </div>
    <div style="font:700 43px var(--font-head);margin-top:15px">Unterwegs</div>
    <div style="margin-top:16px;border-top:var(--rule);padding:16px 0;border-bottom:var(--hair);display:grid;grid-template-columns:80px 1fr;gap:8px">
      <b style="font:700 20px var(--font-head);color:var(--ac)">HEUTE</b>
      <div><b style="font-size:18px">Kopfhörer</b><div style="color:var(--sub);font-size:15px;margin-top:4px">DHL · In Zustellung</div></div>
    </div>
    <div style="padding:16px 0;border-bottom:var(--hair);display:grid;grid-template-columns:80px 1fr;gap:8px">
      <b style="font:700 20px var(--font-head);color:var(--warn)">HOLEN</b>
      <div><b style="font-size:18px">Leselampe</b><div style="color:var(--sub);font-size:15px;margin-top:4px">Noch bis heute</div></div>
    </div>
  </div>
  <div style="position:absolute;bottom:120px;left:12px;right:12px;background:var(--ink);color:var(--onac);padding:20px 17px;border-radius:var(--radius)">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:700 28px var(--font-head)">Neue Sendung</b>
      <span style="font-size:15px;color:var(--ac2)">Schließen</span>
    </div>
    <div style="margin-top:14px;font-size:15px">Nummer in den Rahmen halten.</div>
    <div style="border:var(--rule);border-color:var(--ac2);height:118px;margin-top:13px;display:flex;align-items:center;justify-content:center">
      <div style="background:var(--card);color:var(--ink);padding:12px;transform:rotate(-3deg)">
        <div style="font-size:12px;letter-spacing:1px">SENDUNGSNUMMER</div>
        <b style="font:600 18px var(--font-num)">00340434161234567890</b>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:15px">
      <div><b style="color:var(--ac2)">DHL erkannt</b><div style="font-size:14px;margin-top:4px">Dienst ändern</div></div>
      <b style="font-size:15px">Einfügen</b>
    </div>
    <div style="background:var(--ac2);color:var(--ink);border-radius:var(--radius);padding:15px;margin-top:18px;font-weight:700;display:flex;justify-content:space-between">
      <span>Sendung speichern</span><span>→</span>
    </div>
  </div>
  <nav style="position:absolute;bottom:32px;left:12px;right:12px;display:grid;grid-template-columns:151px 54px 151px;gap:5px;align-items:center;font-size:13px">
    <div style="height:62px;background:var(--card);border-radius:var(--radius);display:flex;justify-content:space-evenly;align-items:center">
      <b style="color:var(--ac)">Sendungen</b><span>Abholen</span>
    </div>
    <div style="height:70px;background:var(--ac);color:var(--onac);text-align:center;border-radius:var(--radius)">
      <div style="font:600 33px/43px var(--font)">+</div><b style="font-size:13px">Neu</b>
    </div>
    <div style="height:62px;background:var(--card);border-radius:var(--radius);display:flex;justify-content:space-evenly;align-items:center">
      <span>Rücksendungen</span><span>Ich</span>
    </div>
  </nav>
</div>
```

## 3. Empfehlung je Bildschirm

### Bewertungsmaßstab

[Sicher] Der Auftrag nennt die Gewichte A–F, aber **keine ausdrücklichen Definitionen der sechs Buchstaben**. Ich ordne ihnen deshalb die sechs genannten Aufbau-Punkte in ihrer vorgegebenen Reihenfolge zu. Falls intern ein anderer Kriterienkatalog gemeint ist, müssten die Bewertungen neu berechnet werden.

| Kriterium | Gewicht | Meine Arbeitsdefinition |
|---|---:|---|
| A | 25 % | Hauptelement: richtige Information im Mittelpunkt, eigenständiger Fokus |
| B | 20 % | Anordnung: Blickführung, Lesbarkeit, sinnvolle Reihenfolge |
| C | 15 % | Diagrammart: sachgerechte Informationsdarstellung; auch bewusster Verzicht auf unnötige Diagramme |
| D | 10 % | Lage und Form der Hauptknöpfe: Erreichbarkeit, Eindeutigkeit, Handlungsweg |
| E | 20 % | Gruppierung: fachlich richtige Zusammenfassung und Trennung |
| F | 10 % | Bildschirm-Aufteilung: eigenständige, nutzbare Flächenverteilung |

[Schätzung] Je Kriterium 1–5 Punkte. Die gewichtete Gesamtpunktzahl entspricht `5A + 4B + 3C + 2D + 4E + 2F`. Maximal 100 Punkte. Es sind Entwurfsurteile, **keine gemessenen Nutzungswerte**.

### Bewertung aller 16 Varianten

| Bildschirm | Variante | A | B | C | D | E | F | Gesamt |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 1 Start | **a** | 5 | 5 | 4 | 4 | 5 | 5 | **95** |
| | b | 4 | 5 | 4 | 4 | 4 | 5 | 86 |
| 2 Hinzufügen | a | 5 | 4 | 4 | 5 | 4 | 4 | 87 |
| | **b** | 5 | 5 | 4 | 5 | 5 | 4 | **95** |
| 3 Detail | **a** | 5 | 5 | 5 | 5 | 5 | 4 | **98** |
| | b | 5 | 4 | 3 | 5 | 4 | 4 | 84 |
| 4 Abholen | **a** | 5 | 5 | 4 | 5 | 5 | 5 | **97** |
| | b | 4 | 4 | 5 | 4 | 5 | 4 | 87 |
| 5 Rücksendungen | a | 5 | 4 | 5 | 4 | 5 | 4 | 92 |
| | **b** | 5 | 5 | 5 | 5 | 4 | 5 | **96** |
| 6 Ich | **a** | 5 | 5 | 4 | 4 | 5 | 4 | **93** |
| | b | 4 | 4 | 4 | 5 | 4 | 5 | 84 |
| 7 Einstieg | **a** | 5 | 5 | 4 | 5 | 5 | 5 | **97** |
| | b | 3 | 4 | 4 | 4 | 4 | 4 | 75 |
| 8 Menüleiste | **a** | 5 | 5 | 4 | 5 | 5 | 5 | **97** |
| | b | 4 | 4 | 4 | 5 | 4 | 5 | 84 |

### Empfehlungen mit Begründung nach A–F

| Nr. | Wahl | A – Hauptelement | B – Anordnung | C – Darstellung |
|---|---|---|---|---|
| 1 | **a** | Die dringendste Handlung gewinnt, nicht die zuletzt hinzugefügte Sendung. | Erst Frist, dann übrige Aufgaben, dann Bestand. | Einsatzspalte funktioniert ohne zusätzliche Symbolsprache. |
| 2 | **b** | Die Nummer bleibt der Gegenstand der Handlung. | Eingabe vor Dienstwahl, keine unnötigen Formularfelder. | Eine Unsicherheit wird als Auswahl dargestellt, nicht als vermeintliche Gewissheit. |
| 3 | **a** | Der tatsächliche Status steht vor Herkunft und Verlauf. | Chronologie ist sofort verständlich. | Das Ereignisprotokoll ist genauer als eine angedeutete Route. |
| 4 | **a** | Der Code ist am Schalter die wichtigste Information. | Code, Ort, Erinnerung und Bestätigung stehen in Gebrauchsreihenfolge. | Große Zeichen statt einer irrelevanten Transportchronologie. |
| 5 | **b** | Die nächste Geld- oder Versandentscheidung ist zentral. | Fälligkeiten bestimmen die Reihenfolge. | Der Kalenderindex bildet konkrete Termine statt geschätzter Fortschritte ab. |
| 6 | **a** | Tarif und tatsächliche Nutzung sind sichtbar, ohne dass ein Kauf dominiert. | Verwaltung vor Hilfe und Rechtstexten. | Die fünf Kapazitätssegmente entsprechen einer tatsächlich endlichen Menge. |
| 7 | **a** | Der Produktnutzen kommt vor dem Kauf. | Erklärung, Demonstration, erste Handlung. | Ein echtes Anwendungsbeispiel erklärt mehr als Premium-Häkchen. |
| 8 | **a** | Die mittige Hinzufügen-Funktion ist unverwechselbar. | Ein stabiler Navigationsort bleibt über alle Hauptbereiche erhalten. | Wörter reichen; fünf zusätzliche Symbole würden keinen ausreichenden Nutzen bringen. |

| Nr. | Wahl | D – Hauptknöpfe | E – Gruppierung | F – Aufteilung |
|---|---|---|---|---|
| 1 | **a** | Direkter Sprung zum Abholcode. | Handlungsbedarf getrennt von Information. | Ungleichgewicht zugunsten des wichtigsten Einsatzes. |
| 2 | **b** | Dienstwahl und Speichern können zusammenfallen. | Erfassung und Klärung bleiben getrennt. | Keine dauerhaft raumgreifende Tastatur oder Kamera. |
| 3 | **a** | Manuelle Bestätigung unten, offizielle Quelle oben. | Tagesgruppen statt zusammenhangloser Ereignisse. | Keine künstlich freigehaltene Kartenfläche. |
| 4 | **a** | Abholung unten bestätigen; Code ohne Scrollen. | Ort, Frist und Code gehören zu genau einer Sendung. | Dunkle Vorzeigefläche bildet einen eigenen Gebrauchszustand. |
| 5 | **b** | Geld als erhalten markieren oder später erinnern. | Unterschiedliche Vorgänge könnten noch deutlicher gekennzeichnet werden. | Der nächste Termin erhält mehr Raum als spätere Termine. |
| 6 | **a** | Plus ist auffindbar, aber nicht aufdringlich. | Lokale Daten, Einstellungen und Tarif sind getrennt. | Kapazitätsanzeige bleibt kompakt. |
| 7 | **a** | Sofort beginnen statt erst einen Kaufdialog schließen. | Produktbeispiel ist vom eigenen Datenbestand getrennt. | Keine Werbeillustration nimmt den Platz der ersten Handlung ein. |
| 8 | **a** | Plus dauerhaft erreichbar und deutlich abgesetzt. | Die fünf Bereiche bilden eine zusammenhängende Navigation. | Eine Leiste verbraucht weniger Platz als das aufgeklappte Einzugsfach. |

### Prüfung der vorgeschriebenen Eigenständigkeit

[Entwurf] Die folgende Tabelle zählt nur strukturelle Abweichungen, nicht bloße Farb- oder Schriftwechsel. Ein fehlender Diagrammtyp wird nicht automatisch als Unterschied gewertet.

**H** = Hauptelement · **A** = Anordnung · **D** = Diagrammart · **K** = Knöpfe · **G** = Gruppierung · **F** = Bildschirm-Aufteilung.

| Variante | H | A | D | K | G | F | Anders | Wesentlicher Unterschied zur Nachzeichnung |
|---|:---:|:---:|:---:|:---:|:---:|:---:|---:|---|
| 1-a | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5/6 | Einsatzregie statt Suchfeld und Paketliste |
| 1-b | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6/6 | Datumsregister mit Erstattungskopf |
| 2-a | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5/6 | Scanner statt Formular |
| 2-b | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5/6 | Entscheidungsfläche statt Eingabemaske |
| 3-a | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6/6 | Tagesprotokoll statt Karte und Punktverlauf |
| 3-b | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6/6 | Stationsvergleich statt Kartenplatzhalter |
| 4-a | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6/6 | Codefläche statt Sendungschronologie |
| 4-b | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6/6 | Ortsregister statt einzelner Sendung |
| 5-a | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6/6 | Finanzbuch statt Archiv |
| 5-b | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6/6 | Fälligkeiten statt abgeschlossener Lieferungen |
| 6-a | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6/6 | Nutzungsstand statt Premium-Werbekopf |
| 6-b | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5/6 | Erinnerungssteuerung statt Kontomenü |
| 7-a | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6/6 | Nutzungsbeispiel statt Bezahlseite |
| 7-b | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5/6 | Gratisoption als eigener Tarifabschnitt |
| 8-a | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5/6 | Schwebende Wortleiste mit Mittelaktion |
| 8-b | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5/6 | Integriertes Eingabefach und geteilte Navigation |

**Beide Startvarianten erfüllen die Vorgabe von mindestens zwei Markenzeichen:**

- **1-a:** Doppelstrich, Einsatzspalte, geklammerte Datumsnotation.
- **1-b:** Doppelstrich, geklammerter Datumsindex, typografischer Geldstreifen.

Das ist eine eigene Strukturprüfung, kein bestandener Blindtest. Ohne gerenderte Ansichten, unabhängige Beurteiler und Nutzer kann ich den geforderten Eindruck „klar andere App“ nicht als nachgewiesen ausgeben.

### Strenges Gesamturteil

**Meine Produktionsauswahl: 1-a · 2-b · 3-a · 4-a · 5-b · 6-a · 7-a · 8-a.**

Einige Entscheidungen des Soll-Konzepts würde ich vor der Umsetzung ausdrücklich korrigieren:

| Punkt | Urteil und Konsequenz |
|---|---|
| Drei Tipps | **[Sicher]** Im Normalfall ist `Plus → Einfügen → Speichern` darstellbar. Bei Uneindeutigkeit kann 2-b Auswahl und Speichern verbinden. Berechtigungsdialoge, abgelehnte Kamerafreigabe und eine Dienstsuche sprengen jedoch unter Umständen die drei Tipps. Den Normalfall messen, Ausnahmefälle separat ausweisen. |
| Scanner als zwangsläufiger Einstieg | **[Schätzung]** Eine Paketnummer aus einer Versandmail auf demselben iPhone lässt sich nicht mit dessen eigener Kamera vom Display scannen. Deshalb gewinnt 2-b. Scannen muss verfügbar sein, aber Einfügen ist mindestens gleich wichtig. |
| Automatische Erkennung | **[Sicher]** Die dargestellten Zuordnungen sind Beispiele, keine geprüften Nummernmuster. Vor allem Amazon und überlappende Nummernbereiche müssen mit echten Testfällen geprüft werden. Erkennung ist kein Zustellstatus. |
| Abholcode | **[Gedächtnis]** Ein statisch gespeicherter Code ist nicht bei jedem Paketdienst ein gültiger Abholnachweis. Manche Verfahren verwenden dynamische Codes oder eine eigene App. Keine universelle Abholfähigkeit versprechen. 4-a sollte im Alltag zunächst einen ausdrücklichen „Code zeigen“-Zustand besitzen. |
| Rücksende-Wächter | **[Entwurf]** Das ist die stärkste eigenständige Produktidee. Die Summe muss aus tatsächlich offenen Rückzahlungen entstehen, nicht aus sämtlichen erfassten Warenwerten. Teilrückzahlungen und abweichende Erstattungsbeträge gehören ins Datenmodell. |
| Fünf Gratis-Sendungen | **[Schätzung]** Eine plausible Testhypothese, kein validierter Preisanker. Es muss eindeutig festgelegt sein, ob Rücksendungen mitzählen. Bereits gespeicherte Fristen und Codes dürfen bei erreichtem Limit nicht unzugänglich werden. |
| Preis | **[Sicher]** 1,99 € × 12 sind 23,88 €. Das Jahresabo für 9,99 € liegt damit rund 58 % darunter. Das ist ein erheblicher Abstand, aber kein Beweis für optimale Zahlungsbereitschaft. Ich würde die vorgeschlagenen Preise zunächst testen und nicht mit ungeprüften Konkurrenzpreisen rechtfertigen. |
| Bezahlseite | **[Entwurf]** 7-b nicht verwerfen, sondern als freiwillig aufgerufene Bezahlseite hinter „Plus ansehen“ verwenden. Die erste Begegnung bleibt 7-a. Die spätere automatische Abfrage nicht als bereits kaufbaren Vorteil darstellen. |
| App-Store-Umsetzung | **[Gedächtnis]** Laufzeit, tatsächlich berechneter Preis, Verlängerung, Wiederherstellung, Datenschutz und Nutzungsbedingungen klar darstellen. Den Testzeitraum nur bei tatsächlicher Berechtigung anbieten. Preise und Angebotsdaten aus StoreKit beziehen. Die aktuellen Apple-Vorgaben vor Einreichung prüfen. |
| Datenschutz | **[Sicher]** Die Inhaberfreigabe für das Datenblatt ist kein technischer Nachweis der Nicht-Speicherung durch externe Abfragedienste. Erst Verträge, Protokollierung und tatsächliche Datenflüsse prüfen; vorher keine absolute Zusicherung veröffentlichen. |
| Acht Sprachen | **[Entwurf]** Die Menüleiste ist die größte noch offene gestalterische Schwachstelle. Die vorliegenden deutschen 390-px-Entwürfe sind nicht automatisch für längere Übersetzungen oder große Bedienungshilfenschriften geeignet. Umbruch, dynamische Breiten und eine angepasste Navigationsdarstellung müssen real getestet werden. |

**Entscheidend ist nicht, ob Paketlotse schöner als pkge aussieht.** Der neue Aufbau muss im Alltag schneller beantworten, was heute erledigt werden muss und welches Geld noch fehlt. Dafür halte ich die Kombination aus Einsatzliste, Abholcode und Fälligkeitsregie für deutlich überzeugender als eine weitere hübsch gestaltete Paketliste.
