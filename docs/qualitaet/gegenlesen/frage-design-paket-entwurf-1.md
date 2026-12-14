# Gegenlesen: frage-design-paket-entwurf-1

Stand: 2026-12-14 18:44 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-paket-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-paket-soll.md docs/qualitaet/gegenlesen/eingabe/design-paket/m-1-start.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-2-add.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-3-detail.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-4-pickup.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-5-returns.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-6-profile.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-7-welcome.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-8-menu.jpg · geschätzte Kosten: 1.06 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil

**Name: Eilsatz**

**Inspiration:** Die Mischung aus dem Satzspiegel einer Tageszeitung, dem Terminstreifen eines Dispositionsbuchs und den auffälligen Korrekturmarkierungen einer Druckerei.

**Schriftpaar:** Bricolage Grotesque für Überschriften und große Beträge, IBM Plex Sans für Bedienung, Erläuterungen und tabellarische Zahlen. Beide sind meines Wissens bei Google Fonts verfügbar.

### Gestaltungsregeln

| Element | Festlegung |
|---|---|
| Grundfarbe | Sehr dunkles Aubergine statt Schwarz oder Paketdienst-Blau |
| Aktionsfarbe | Kräftiges Violett, ausschließlich für bedienbare Elemente und Auswahl |
| Signalfarbe | Leuchtendes Rosa als typografischer Textmarker, nicht als Kartenhintergrund |
| Flächen | Kühles, fast weißes Lilagrau; Weiß für tatsächlich abgesetzte Arbeitsflächen |
| Überschriften | 32–46 px, ausgesprochen kräftig, linksbündig |
| Lesetext | 16–18 px; Nebeninformationen 14–15 px |
| Zahlen | Tabellarische Ziffern; große Beträge und Abholcodes ohne dekorative Symbole |
| Ecken | Zwei gegenüberliegende, unterschiedlich ausgeprägte Ecken; keine Sammlung gleichförmiger Karten |
| Navigation | Dunkle, schwebende Schriftleiste; rosa Plus als eigener, hochstehender Druckknopf |
| Status | Immer auch ausgeschrieben; Farbe ist niemals alleiniger Informationsträger |

**Die beiden Markenzeichen auf dem Start:**

1. **Terminspur:** Eine eigene schmale Spalte oder ein Band für den Zeitpunkt, räumlich getrennt vom Sendungsnamen. Die Zeit organisiert die Oberfläche, nicht der Paketdienst.
2. **Satzmarke:** Ein auffälliger rosa Textmarker hinter genau der Information, die eine Handlung verlangt. Nicht hinter jeder Überschrift und nicht als beliebiges Schmuckelement.

```css
:root {
  --bg: #F6F3F8;
  --card: #FFFFFF;
  --ink: #24162C;
  --sub: #594D61;
  --line: #88758F;
  --hair: #D5C9DA;
  --ac: #67228B;
  --onac: #FFFFFF;
  --ac2: #FFACDB;
  --warn: #98204B;
  --ok: #006352;
  --tint: #EBDDF2;
  --radius: 14px 2px 14px 2px;
  --rule: 2px;
  --font: "IBM Plex Sans", sans-serif;
  --font-head: "Bricolage Grotesque", sans-serif;
  --font-num: "IBM Plex Sans", sans-serif;
}
```

**Einordnung der Sicherheit:**

- **Sicher aus der Vorlage:** Die acht gezeigten Vergleichsaufbauten, die Pflichtfunktionen, der vorgegebene Navigationsaufbau und die Verbote.
- **Aus dem Gedächtnis:** Schriftverfügbarkeit und allgemeine iOS-Gestaltungsgrundsätze. Keine aktuelle Prüfung des App Stores oder der tatsächlichen pkge-Oberfläche.
- **Entwurfsentscheidung:** Farbwelt, Markenmerkmale, Bildschirmaufteilungen und sämtliche nachfolgenden Bewertungen. Die Sendungen, Codes, Adressen und Termine sind fiktive Demonstrationsdaten.
- **Nicht geprüft:** Tatsächliche Darstellung auf dem iPhone, Dynamic Type, alle acht Übersetzungen, Kontrastmessung und Bedienzeiten. Die HTML-Entwürfe sind statische Ansichten, keine vorgetäuschten Testergebnisse.

**Widerspruch zum Soll-Vorschlag:** `gradient` entfällt wegen des ausdrücklichen Verbots. Die Differenz von neun aus fünfzehn Konfigurationseinstellungen ist außerdem kein Beleg für gestalterische Eigenständigkeit. Entscheidend ist, was auf dem Bildschirm tatsächlich anders organisiert ist. Auch „Briefmarke“ übernehme ich bewusst nicht als Grundstil.

## 2. Die 16 Bildschirmvarianten

Die Variablen aus Abschnitt 1 und die beiden geladenen Schriftfamilien werden vorausgesetzt. Die Varianten zeigen teilweise unterschiedliche sinnvolle Arbeitszustände, damit auch Erkennungszweifel, Archiv und Erstattungen sichtbar werden. Ein Fingertipp wird jeweils durch die Darstellung einer bedienbaren Fläche angedeutet.

### 1-a Tagesausgabe: Ein Ankunftsband, eine eigenständige Terminspalte und ein vorgeschalteter Abholauftrag ersetzen die einheitliche Sendungsliste mit Suchfeld.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:16px 27px 0;height:35px;font:600 14px var(--font-num)">9:41<span style="float:right">5G　86 %</span></div>
  <div style="padding:0 21px">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <div style="font:800 38px/1.1 var(--font-head)">Sendungen</div>
      <b style="color:var(--ac);font-size:16px">Archiv →</b>
    </div>
    <div style="margin-top:16px;display:flex;justify-content:space-between;font-size:15px;color:var(--sub)">
      <b>Erwartete Zustellungen</b><span>Dezember</span>
    </div>
    <div style="display:grid;grid-template-columns:repeat(7,1fr);margin-top:8px;background:var(--card);border-bottom:var(--rule) solid var(--ink);text-align:center;font:600 14px/1.45 var(--font-num)">
      <div style="background:var(--ink);color:var(--onac);padding:7px 0">Mo<br><span style="font-size:20px">14</span><div style="background:var(--ac2);color:var(--ink);margin:3px 8px 0">1</div></div>
      <div style="padding:7px 0">Di<br><span style="font-size:20px">15</span><div style="background:var(--tint);margin:3px 8px 0">2</div></div>
      <div style="padding:7px 0">Mi<br><span style="font-size:20px">16</span><div style="margin-top:3px;color:var(--sub)">–</div></div>
      <div style="padding:7px 0">Do<br><span style="font-size:20px">17</span><div style="background:var(--tint);margin:3px 8px 0">1</div></div>
      <div style="padding:7px 0">Fr<br><span style="font-size:20px">18</span><div style="margin-top:3px;color:var(--sub)">–</div></div>
      <div style="padding:7px 0">Sa<br><span style="font-size:20px">19</span><div style="margin-top:3px;color:var(--sub)">–</div></div>
      <div style="padding:7px 0">So<br><span style="font-size:20px">20</span><div style="margin-top:3px;color:var(--sub)">–</div></div>
    </div>
    <div style="margin-top:19px;font:800 25px var(--font-head)">Heute zuerst</div>
    <div style="display:grid;grid-template-columns:83px 1fr;align-items:center;margin-top:9px;padding:13px 0;border-top:var(--rule) solid var(--ink);border-bottom:var(--rule) solid var(--hair)">
      <div style="font:700 15px var(--font-num);color:var(--warn)">BIS<br><span style="font-size:23px">18:00</span></div>
      <div><b style="font-size:18px"><span style="background:var(--ac2);padding:0 4px">Mütze abholen</span></b><div style="font-size:15px;color:var(--sub);margin-top:4px">Kiosk am Park · Hermes</div><div style="font-size:15px;color:var(--ac);margin-top:6px;font-weight:700">Abholcode zeigen →</div></div>
    </div>
    <div style="display:grid;grid-template-columns:83px 1fr;padding:13px 0;align-items:center;border-bottom:var(--rule) solid var(--hair)">
      <b>Heute</b><div><b style="font-size:18px">Leinenjacke</b><div style="color:var(--sub);font-size:15px">UPS · In Zustellung</div></div>
    </div>
    <div style="display:grid;grid-template-columns:83px 1fr;padding:13px 0;align-items:start;border-bottom:var(--rule) solid var(--hair)">
      <b>Di, 15.</b><div><b style="font-size:18px">Kaffeemühle</b><div style="color:var(--sub);font-size:15px">DHL · Unterwegs</div><div style="margin-top:12px"><b style="font-size:18px">Notizbücher</b></div><div style="color:var(--sub);font-size:15px">GLS · Im Paketzentrum</div></div>
    </div>
    <div style="display:grid;grid-template-columns:83px 1fr;padding:13px 0;align-items:center">
      <b>Do, 17.</b><div><b style="font-size:18px">Fahrradlicht</b><div style="color:var(--sub);font-size:15px">DPD · Angekündigt</div></div>
    </div>
    <div style="background:var(--tint);padding:13px 15px;border-left:var(--rule) solid var(--ac);display:flex;align-items:center;justify-content:space-between">
      <div style="font-size:15px"><b>Rücksendungen</b><br>2 Erstattungen offen</div>
      <b style="font:800 23px var(--font-head);color:var(--ac)">84,90 € →</b>
    </div>
  </div>
  <div style="position:absolute;bottom:25px;left:10px;right:10px;height:62px;display:grid;grid-template-columns:1fr 1fr 54px 1fr 1fr;align-items:center;text-align:center;background:var(--ink);color:var(--onac);border-radius:var(--radius);font-size:14px">
    <b style="color:var(--ac2)">Sendungen</b><span>Abholen</span><b style="background:var(--ac2);color:var(--ink);height:72px;margin-top:-10px;border-radius:var(--radius);font:700 43px/72px var(--font-head)">+</b><span>Rück-<br>sendungen</span><span>Ich</span>
  </div>
</div>
```

### 1-b Aufmacher: Ein großflächiger Handlungsauftrag, eine nach Tagen verdichtete Vorschau und eine eigene Geldzeile ersetzen den gleichförmigen Listenanfang.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--onac);padding:16px 22px 24px">
    <div style="height:41px;font:600 14px var(--font-num)">9:41<span style="float:right">5G　86 %</span></div>
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:16px">
      <b>Sendungen · Mo, 14. Dezember</b><span style="color:var(--ac2)">Archiv →</span>
    </div>
    <div style="margin-top:28px;font:800 42px/1.03 var(--font-head)">Die Mütze<br>muss <span style="background:var(--ac2);color:var(--ink);padding:0 5px">heute</span><br>abgeholt werden.</div>
    <div style="margin-top:16px;font-size:17px;line-height:1.4">Bis 18 Uhr · Kiosk am Park<br>Aachener Straße 84, Köln</div>
    <div style="margin-top:20px;display:flex;justify-content:space-between;align-items:center">
      <b style="background:var(--ac2);color:var(--ink);border-radius:var(--radius);padding:13px 19px;font-size:17px">Zum Abholcode →</b>
      <span style="font-size:15px">Hermes</span>
    </div>
  </div>
  <div style="padding:20px 22px">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:800 26px var(--font-head)">Unterwegs</b>
      <span style="font-size:15px;color:var(--sub)">4 Sendungen</span>
    </div>
    <div style="display:grid;grid-template-columns:64px 1fr;margin-top:13px;border-top:var(--rule) solid var(--ink)">
      <div style="background:var(--tint);padding:12px 8px;font:700 14px var(--font-num)">MO<br><span style="font-size:25px">14</span></div>
      <div style="padding:12px 0 12px 15px"><b style="font-size:19px">Leinenjacke</b><div style="font-size:15px;color:var(--sub)">UPS · Heute erwartet</div></div>
      <div style="background:var(--tint);border-top:var(--rule) solid var(--hair);padding:12px 8px;font:700 14px var(--font-num)">DI<br><span style="font-size:25px">15</span></div>
      <div style="padding:12px 0 12px 15px;border-top:var(--rule) solid var(--hair)"><b style="font-size:18px">Kaffeemühle · Notizbücher</b><div style="font-size:15px;color:var(--sub)">DHL und GLS · Erwartet</div></div>
      <div style="background:var(--tint);border-top:var(--rule) solid var(--hair);padding:12px 8px;font:700 14px var(--font-num)">DO<br><span style="font-size:25px">17</span></div>
      <div style="padding:12px 0 12px 15px;border-top:var(--rule) solid var(--hair)"><b style="font-size:19px">Fahrradlicht</b><div style="font-size:15px;color:var(--sub)">DPD · Erwartet</div></div>
    </div>
    <div style="margin-top:20px;border-top:var(--rule) solid var(--ink);padding-top:12px;display:flex;justify-content:space-between;align-items:center">
      <div><b>Geld zurück</b><div style="font-size:15px;color:var(--sub)">2 Beträge offen</div></div>
      <b style="font:800 25px var(--font-head);color:var(--ac)">84,90 € →</b>
    </div>
  </div>
  <div style="position:absolute;bottom:25px;left:10px;right:10px;height:62px;display:grid;grid-template-columns:1fr 1fr 54px 1fr 1fr;align-items:center;text-align:center;background:var(--ink);color:var(--onac);border-radius:var(--radius);font-size:14px">
    <b style="color:var(--ac2)">Sendungen</b><span>Abholen</span><b style="background:var(--ac2);color:var(--ink);height:72px;margin-top:-10px;border-radius:var(--radius);font:700 43px/72px var(--font-head)">+</b><span>Rück-<br>sendungen</span><span>Ich</span>
  </div>
</div>
```

### 2-a Lesefenster: Ein großer Scannerbereich, ein eingeblendetes Erkennungsergebnis und eine einzige untere Speicheraktion ersetzen Formular, Tastatur und Premium-Schalter.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:16px 24px 0;background:var(--ink);color:var(--onac)">
    <div style="height:39px;font:600 14px var(--font-num)">9:41<span style="float:right">5G　86 %</span></div>
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:800 29px var(--font-head)">Nummer scannen</b><span style="color:var(--ac2);font-size:16px">Schließen</span>
    </div>
    <div style="margin-top:17px;font-size:16px">Strichcode oder Nummer ins Fenster halten.</div>
    <div style="height:201px;margin:23px 0 16px;position:relative;border:var(--rule) solid var(--ac2);border-radius:var(--radius);display:flex;align-items:center;justify-content:center">
      <div style="background:var(--card);color:var(--ink);width:267px;padding:19px 12px;transform:rotate(-4deg);font-family:var(--font-num)">
        <div style="font-size:13px;letter-spacing:2px">VERSANDETIKETT</div>
        <div style="font-weight:700;font-size:19px;margin:14px 0 6px;letter-spacing:1px">1Z 999 AA1 01 2345 6784</div>
        <div style="border-top:var(--rule) solid var(--ink);padding-top:7px;font-size:14px">Sendungsnummer</div>
      </div>
      <div style="position:absolute;bottom:8px;left:10px;background:var(--ac2);color:var(--ink);font-size:14px;font-weight:700;padding:4px 8px">Erfasst · Kamera pausiert</div>
    </div>
    <div style="display:flex;justify-content:space-between;padding-bottom:20px;font-size:16px;color:var(--ac2)"><b>Neu scannen</b><b>Nummer einfügen</b></div>
  </div>
  <div style="padding:23px">
    <div style="font-size:15px;color:var(--sub)">Erkannter Paketdienst</div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:4px">
      <b style="font:800 35px var(--font-head)">UPS</b>
      <b style="color:var(--ac);font-size:16px">Ändern →</b>
    </div>
    <div style="font:600 19px var(--font-num);margin-top:5px">1Z 999 AA1 01 2345 6784</div>
    <div style="margin-top:20px;padding:15px 0;border-top:var(--rule) solid var(--hair);border-bottom:var(--rule) solid var(--hair);color:var(--ac);font-size:17px;font-weight:600">+ Einen Namen vergeben <span style="color:var(--sub);font-size:14px;font-weight:400">(optional)</span></div>
    <div style="margin-top:16px;color:var(--sub);font-size:15px;line-height:1.4">Das Kamerabild bleibt auf deinem iPhone. Gespeichert wird die Nummer, nicht das Bild.</div>
  </div>
  <div style="position:absolute;bottom:34px;left:22px;right:22px;background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:18px;text-align:center;font-size:19px;font-weight:700">Sendung speichern</div>
</div>
```

### 2-b Entscheidungsdruck: Eine übergroße Nummer, zwei ausdrücklich auswählbare Dienstvorschläge und kombinierte Auswahl-Speicher-Aktionen ersetzen die stille Automatik eines klassischen Formulars.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:16px 24px 0;height:38px;font:600 14px var(--font-num)">9:41<span style="float:right">5G　86 %</span></div>
  <div style="padding:0 23px">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="color:var(--ac);font-size:16px">← Zurück</b>
      <b style="font-size:16px">Neue Sendung</b>
    </div>
    <div style="margin-top:31px;font:800 39px/1.06 var(--font-head)">Welcher Dienst<br>liefert das?</div>
    <div style="margin-top:22px;padding:17px 0;border-top:var(--rule) solid var(--ink);border-bottom:var(--rule) solid var(--ink)">
      <div style="font-size:15px;color:var(--sub)">Eingefügte Sendungsnummer</div>
      <div style="font:700 34px/1.5 var(--font-num);letter-spacing:1px;font-variant-numeric:tabular-nums">1234 5678 9012</div>
      <div style="display:flex;gap:28px;font-weight:600;color:var(--ac);font-size:16px"><span>Bearbeiten</span><span>Stattdessen scannen</span></div>
    </div>
    <div style="margin-top:23px;font-size:17px;line-height:1.45"><b style="background:var(--ac2);padding:0 4px">Nicht eindeutig.</b> Das Nummernmuster passt zu mehreren Paketdiensten. Bitte wähle selbst.</div>
    <div style="margin-top:22px;color:var(--sub);font-size:15px">Dienst wählen und speichern</div>
    <div style="margin-top:9px;background:var(--card);border-left:var(--rule) solid var(--ac)">
      <div style="padding:18px 15px;border-bottom:var(--rule) solid var(--hair);display:flex;align-items:center;justify-content:space-between">
        <b style="font:800 27px var(--font-head)">DHL</b><b style="color:var(--ac);font-size:16px">Speichern →</b>
      </div>
      <div style="padding:18px 15px;display:flex;align-items:center;justify-content:space-between">
        <b style="font:800 27px var(--font-head)">FedEx</b><b style="color:var(--ac);font-size:16px">Speichern →</b>
      </div>
    </div>
    <div style="padding:17px 0;color:var(--ac);font-size:17px;font-weight:700">Anderen Paketdienst auswählen →</div>
    <div style="margin-top:16px;background:var(--tint);padding:15px 16px;border-radius:var(--radius)">
      <div style="font-size:15px;color:var(--sub)">Name, wenn du möchtest</div>
      <div style="font-size:18px;margin-top:8px;font-weight:600">Kopfhörer <span style="float:right;color:var(--ac);font-size:15px">Ändern</span></div>
    </div>
  </div>
  <div style="position:absolute;bottom:36px;left:23px;right:23px;color:var(--sub);font-size:15px;line-height:1.4">Ohne deine Auswahl wird kein Paketdienst festgelegt und keine Abfrage gestartet.</div>
</div>
```

### 3-a Stationsdruck: Ein groß gesetzter aktueller Stand, eine horizontale Folge tatsächlicher Stationen und eine separate Bedienzone ersetzen Karte, Statuskarte und Punktzeitleiste.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:16px 24px 0;height:36px;font:600 14px var(--font-num)">9:41<span style="float:right">5G　86 %</span></div>
  <div style="padding:0 22px">
    <div style="display:flex;justify-content:space-between;color:var(--ac);font-size:16px;font-weight:600"><span>← Sendungen</span><span>Bearbeiten</span></div>
    <div style="margin-top:24px;font-size:18px;font-weight:600">Leinenjacke · UPS</div>
    <div style="font:800 43px/1.05 var(--font-head);margin-top:7px">In Zustellung</div>
    <div style="margin-top:10px;font-size:17px"><span style="background:var(--ac2);padding:2px 5px;font-weight:700">Heute erwartet</span> · laut UPS</div>
    <div style="margin-top:14px;font:500 16px var(--font-num);color:var(--sub)">1Z 999 AA1 01 2345 6784 <b style="color:var(--ac);float:right">Kopieren</b></div>
  </div>
  <div style="background:var(--ink);color:var(--onac);margin-top:23px;padding:20px 22px 22px">
    <div style="font-size:15px;color:var(--ac2);font-weight:600">Bisherige Stationen</div>
    <div style="display:grid;grid-template-columns:1fr 1fr 1fr;margin-top:19px;font-size:16px">
      <div style="border-top:var(--rule) solid var(--ac2);padding-top:11px"><b>Hagen</b><div style="font-size:14px;margin-top:4px">13.12. · 22:40</div></div>
      <div style="border-top:var(--rule) solid var(--ac2);padding-top:11px"><b>Köln</b><div style="font-size:14px;margin-top:4px">14.12. · 05:02</div></div>
      <div style="border-top:var(--rule) solid var(--ac2);padding-top:11px"><b style="color:var(--ac2)">Zustelltour</b><div style="font-size:14px;margin-top:4px">14.12. · 08:14</div></div>
    </div>
  </div>
  <div style="padding:20px 22px">
    <div style="font:800 25px var(--font-head)">Verlauf</div>
    <div style="display:grid;grid-template-columns:87px 1fr;margin-top:12px;font-size:16px;line-height:1.4">
      <div style="padding:10px 0;border-top:var(--rule) solid var(--ink);font-weight:700">Mo, 14.</div>
      <div style="padding:10px 0;border-top:var(--rule) solid var(--ink)"><b>08:14</b>　In Zustellung<br><span style="color:var(--sub)">05:02　Zustellzentrum Köln</span></div>
      <div style="padding:10px 0;border-top:var(--rule) solid var(--hair);font-weight:700">So, 13.</div>
      <div style="padding:10px 0;border-top:var(--rule) solid var(--hair)">22:40　Paketzentrum Hagen</div>
      <div style="padding:10px 0;border-top:var(--rule) solid var(--hair);font-weight:700">Sa, 12.</div>
      <div style="padding:10px 0;border-top:var(--rule) solid var(--hair)">18:20　Versand angekündigt</div>
    </div>
    <div style="font-size:14px;color:var(--sub);margin-top:7px">Letzte Meldung von UPS · 08:14 Uhr</div>
  </div>
  <div style="position:absolute;bottom:34px;left:22px;right:22px">
    <div style="display:flex;gap:10px;align-items:center">
      <b style="flex:1;padding:15px 8px;background:var(--ac);color:var(--onac);border-radius:var(--radius);text-align:center;font-size:17px">Zugestellt</b>
      <b style="flex:1;padding:13px 8px;border:var(--rule) solid var(--ac);color:var(--ac);border-radius:var(--radius);text-align:center;font-size:16px">Anderer Stand</b>
    </div>
    <div style="margin-top:18px;color:var(--ac);font-size:17px;font-weight:600">Beim Paketdienst ansehen ↗</div>
  </div>
</div>
```

### 3-b Empfangsprotokoll: Ein archivierter Empfangsbeleg, eine datierte Ereignistabelle und getrennte Wiederherstellungs- und Löschaktionen ersetzen die kartenbasierte Detailansicht.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:16px 24px 0;height:37px;font:600 14px var(--font-num)">9:41<span style="float:right">5G　86 %</span></div>
  <div style="padding:0 22px">
    <div style="display:flex;justify-content:space-between;color:var(--ac);font-size:16px;font-weight:600"><span>← Archiv</span><span>Bearbeiten</span></div>
    <div style="margin-top:26px;font:800 38px/1.08 var(--font-head)">Leselampe</div>
    <div style="font-size:16px;color:var(--sub);margin-top:5px">DHL · 00340434161234567890</div>
    <div style="background:var(--card);margin-top:22px;border-top:var(--rule) solid var(--ink);padding:18px 15px 20px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <b style="font-size:14px;letter-spacing:1px;color:var(--ok)">ZUGESTELLT</b>
        <span style="font-size:14px;color:var(--sub)">Im Archiv</span>
      </div>
      <div style="display:flex;align-items:end;gap:18px;margin-top:12px">
        <div style="font:800 64px/1 var(--font-head)">14.</div>
        <div style="font-size:20px;line-height:1.3"><b>Dezember</b><br>Montag, 11:26 Uhr</div>
      </div>
      <div style="border-top:var(--rule) dashed var(--line);padding-top:14px;margin-top:17px;font-size:16px">An der Haustür übergeben<br><span style="color:var(--sub);font-size:15px">Quelle: DHL</span></div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:23px">
      <b style="font:800 24px var(--font-head)">Zeitprotokoll</b>
      <b style="color:var(--ac);font-size:15px">Stand ändern</b>
    </div>
    <div style="display:grid;grid-template-columns:68px 61px 1fr;font-size:15px;row-gap:15px;border-top:var(--rule) solid var(--ink);margin-top:12px;padding-top:13px;font-variant-numeric:tabular-nums">
      <b>12.12.</b><span>16:44</span><span>Elektronisch angekündigt</span>
      <b>13.12.</b><span>21:08</span><span>Sortiert in Neumünster</span>
      <b>14.12.</b><span>07:50</span><span>In Zustellung</span>
      <b>14.12.</b><span>11:26</span><b style="color:var(--ok)">Übergeben</b>
    </div>
    <div style="margin-top:21px;padding:14px 0;border-top:var(--rule) solid var(--hair);color:var(--ac);font-size:17px;font-weight:600">Beim Paketdienst ansehen ↗</div>
  </div>
  <div style="position:absolute;bottom:35px;left:22px;right:22px">
    <div style="background:var(--ink);color:var(--onac);padding:17px;text-align:center;font-weight:700;border-radius:var(--radius);font-size:18px">Wiederherstellen</div>
    <div style="margin-top:19px;display:flex;justify-content:space-between;font-size:16px"><b style="color:var(--ac)">Rücksendung anlegen</b><b style="color:var(--warn)">Löschen</b></div>
  </div>
</div>
```

### 4-a Abholschein: Ein herausnehmbar wirkender Vorzeigebeleg, eine Fristmarkierung und eine eigene Erinnerungszeile ersetzen die allgemeine Sendungsverfolgung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:16px 25px 0;height:36px;font:600 14px var(--font-num)">9:41<span style="float:right">5G　86 %</span></div>
  <div style="padding:0 22px">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:800 39px var(--font-head)">Abholen</b>
      <b style="font-size:16px;color:var(--ac)">Bearbeiten</b>
    </div>
    <div style="margin-top:7px;font-size:16px;color:var(--sub)">1 Sendung liegt bereit.</div>
    <div style="margin-top:21px;background:var(--card);border-top:var(--rule) solid var(--ink)">
      <div style="padding:18px 16px 16px">
        <div style="display:flex;justify-content:space-between;align-items:baseline">
          <b style="font:800 27px var(--font-head)">Mütze</b>
          <span style="font-size:16px">Hermes</span>
        </div>
        <div style="margin-top:7px;font-size:16px;color:var(--warn);font-weight:700">Letzter Abholtag: heute, 14.12.</div>
      </div>
      <div style="padding:18px 16px 20px;background:var(--tint);border-top:var(--rule) dashed var(--line);border-bottom:var(--rule) dashed var(--line)">
        <div style="display:flex;justify-content:space-between;font-size:15px"><b>DEIN ABHOLCODE</b><b style="color:var(--ac)">Ausblenden</b></div>
        <div style="font:700 58px/1.25 var(--font-num);letter-spacing:3px;font-variant-numeric:tabular-nums;margin-top:5px">73 18 46</div>
        <div style="font-size:15px;color:var(--sub)">Von dir aus der Abholmail übernommen.</div>
      </div>
      <div style="padding:17px 16px 20px">
        <b style="font-size:21px">Kiosk am Park</b>
        <div style="font-size:16px;line-height:1.4;margin-top:5px">Aachener Straße 84<br>50674 Köln</div>
        <div style="margin-top:12px;font-size:17px"><b style="background:var(--ac2);padding:2px 5px">Heute bis 18 Uhr</b></div>
      </div>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:20px;padding:14px 0;border-top:var(--rule) solid var(--ink);border-bottom:var(--rule) solid var(--hair)">
      <div><b style="font-size:17px">Erinnerung</b><div style="font-size:15px;color:var(--sub)">Heute um 16:30 Uhr</div></div>
      <b style="color:var(--ac)">Ändern →</b>
    </div>
    <div style="font-size:14px;color:var(--sub);line-height:1.35;margin-top:12px">Beachte die Abholhinweise des Paketdienstes. Gegebenenfalls Ausweis mitnehmen.</div>
    <div style="margin-top:17px;background:var(--ac);color:var(--onac);padding:16px;text-align:center;border-radius:var(--radius);font-size:18px;font-weight:700">Als abgeholt markieren</div>
  </div>
  <div style="position:absolute;bottom:25px;left:10px;right:10px;height:62px;display:grid;grid-template-columns:1fr 1fr 54px 1fr 1fr;align-items:center;text-align:center;background:var(--ink);color:var(--onac);border-radius:var(--radius);font-size:14px">
    <span>Sendungen</span><b style="color:var(--ac2)">Abholen</b><b style="background:var(--ac2);color:var(--ink);height:72px;margin-top:-10px;border-radius:var(--radius);font:700 43px/72px var(--font-head)">+</b><span>Rück-<br>sendungen</span><span>Ich</span>
  </div>
</div>
```

### 4-b Ortsregister: Abholort und Öffnungszeit führen die Seite an, während eine dunkle Vorzeigeleiste und ein getrennter Abschlussbereich die Sendungshistorie verdrängen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:16px 25px 0;height:36px;font:600 14px var(--font-num)">9:41<span style="float:right">5G　86 %</span></div>
  <div style="padding:0 22px">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:19px">Abholen</b><b style="font-size:16px;color:var(--ac)">Alle Orte →</b>
    </div>
    <div style="margin-top:25px;font:800 42px/1.02 var(--font-head)">Kiosk<br>am Park</div>
    <div style="font-size:18px;margin-top:11px;line-height:1.35">Aachener Straße 84<br>50674 Köln</div>
    <div style="margin-top:19px;border-top:var(--rule) solid var(--ink);display:grid;grid-template-columns:107px 1fr;padding:15px 0">
      <div style="font:800 33px var(--font-head);color:var(--warn)">18:00</div>
      <div style="font-size:16px"><b>Heute schließt der Shop.</b><br>Letzter Abholtag: 14.12.</div>
    </div>
    <div style="font-size:15px;padding-bottom:17px;color:var(--sub)">Öffnungszeit von dir eingetragen.</div>
  </div>
  <div style="background:var(--ink);color:var(--onac);padding:21px 22px 24px">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font-size:19px">Mütze · Hermes</b><b style="color:var(--ac2);font-size:15px">Bearbeiten</b>
    </div>
    <div style="margin-top:20px;color:var(--ac2);font-size:15px;font-weight:700;letter-spacing:1px">ABHOLCODE</div>
    <div style="font:700 62px/1.2 var(--font-num);letter-spacing:2px;font-variant-numeric:tabular-nums">73 18 46</div>
    <div style="margin-top:9px;font-size:15px;display:flex;justify-content:space-between"><span>Aus deiner Abholmail</span><b style="color:var(--ac2)">Verbergen</b></div>
  </div>
  <div style="padding:20px 22px">
    <div style="display:grid;grid-template-columns:79px 1fr;align-items:center">
      <b style="font-size:19px;color:var(--ac)">16:30</b>
      <div><b style="font-size:17px">Erinnerung heute</b><div style="font-size:15px;color:var(--sub)">Auf diesem iPhone</div></div>
    </div>
    <div style="margin-top:16px;border-top:var(--rule) solid var(--hair);padding-top:13px;font-size:15px;color:var(--sub)">Abholbedingungen und Ausweisvorgaben in der Nachricht des Paketdienstes prüfen.</div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:18px">
      <b style="font-size:16px;color:var(--ac)">Zur Sendung →</b>
      <b style="font-size:17px;padding:15px 24px;background:var(--ac);color:var(--onac);border-radius:var(--radius)">Abgeholt</b>
    </div>
  </div>
  <div style="position:absolute;bottom:25px;left:10px;right:10px;height:62px;display:grid;grid-template-columns:1fr 1fr 54px 1fr 1fr;align-items:center;text-align:center;background:var(--ink);color:var(--onac);border-radius:var(--radius);font-size:14px">
    <span>Sendungen</span><b style="color:var(--ac2)">Abholen</b><b style="background:var(--ac2);color:var(--ink);height:72px;margin-top:-10px;border-radius:var(--radius);font:700 43px/72px var(--font-head)">+</b><span>Rück-<br>sendungen</span><span>Ich</span>
  </div>
</div>
```

### 5-a Offene Rechnung: Eine Geldsumme als Hauptelement, eine nach Arbeitszustand getrennte Buchführung und direkte Erstattungsaktionen ersetzen das reine Zustellarchiv.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:16px 25px 0;height:36px;font:600 14px var(--font-num)">9:41<span style="float:right">5G　86 %</span></div>
  <div style="padding:0 21px">
    <div style="font:800 33px/1.1 var(--font-head)">Rücksendungen</div>
    <div style="margin-top:21px;background:var(--ink);color:var(--onac);padding:18px 17px 20px;border-radius:var(--radius)">
      <div style="display:flex;justify-content:space-between;font-size:16px"><b>Noch offen</b><span style="color:var(--ac2)">2 Erstattungen</span></div>
      <div style="font:800 55px/1.15 var(--font-head);margin-top:4px;font-variant-numeric:tabular-nums">84,90 €</div>
      <div style="font-size:15px;margin-top:6px">Nächste Erstattung bis 16.12. erwartet</div>
    </div>
    <div style="margin-top:20px;display:flex;justify-content:space-between;align-items:center">
      <b style="font:800 23px var(--font-head)">Noch abschicken</b>
      <b style="font-size:15px;color:var(--ac)">+ Anlegen</b>
    </div>
    <div style="padding:12px 0;border-top:var(--rule) solid var(--ink);margin-top:9px;display:grid;grid-template-columns:1fr 104px;align-items:center">
      <div><b style="font-size:18px">Ledergürtel</b><div style="font-size:15px;margin-top:4px;color:var(--sub)">Rücksendezeit endet am 16.12.</div></div>
      <div style="text-align:right"><b style="background:var(--ac2);padding:2px 5px;font-size:16px">2 Tage</b><div style="margin-top:8px;color:var(--ac);font-size:15px;font-weight:600">Abschicken →</div></div>
    </div>
    <div style="font:800 23px var(--font-head);margin-top:18px">Geld ausstehend</div>
    <div style="margin-top:9px;border-top:var(--rule) solid var(--ink)">
      <div style="padding:13px 0;border-bottom:var(--rule) solid var(--hair)">
        <div style="display:flex;justify-content:space-between;font-weight:700;font-size:19px"><span>Wollmantel</span><span style="font-family:var(--font-num)">59,90 €</span></div>
        <div style="font-size:15px;color:var(--sub);margin-top:5px">Abgeschickt am 02.12. · DHL</div>
        <div style="display:flex;justify-content:space-between;align-items:center;margin-top:9px;font-size:15px"><b>Bis 16.12. erwartet</b><b style="color:var(--ac)">Erhalten? →</b></div>
      </div>
      <div style="padding:13px 0;border-bottom:var(--rule) solid var(--hair)">
        <div style="display:flex;justify-content:space-between;font-weight:700;font-size:19px"><span>Seidenschal</span><span style="font-family:var(--font-num)">25,00 €</span></div>
        <div style="font-size:15px;color:var(--sub);margin-top:5px">Abgeschickt am 04.12. · Hermes</div>
        <div style="display:flex;justify-content:space-between;align-items:center;margin-top:9px;font-size:15px"><b>Bis 18.12. erwartet</b><b style="color:var(--ac)">Erhalten? →</b></div>
      </div>
    </div>
    <div style="margin-top:15px;display:flex;justify-content:space-between;font-size:16px;font-weight:600;color:var(--ac)"><span>Erinnerungen</span><span>Erledigte ansehen →</span></div>
    <div style="margin-top:11px;color:var(--sub);font-size:14px">Beträge und Fristen aus deinen Einträgen.</div>
  </div>
  <div style="position:absolute;bottom:25px;left:10px;right:10px;height:62px;display:grid;grid-template-columns:1fr 1fr 54px 1fr 1fr;align-items:center;text-align:center;background:var(--ink);color:var(--onac);border-radius:var(--radius);font-size:14px">
    <span>Sendungen</span><span>Abholen</span><b style="background:var(--ac2);color:var(--ink);height:72px;margin-top:-10px;border-radius:var(--radius);font:700 43px/72px var(--font-head)">+</b><b style="color:var(--ac2)">Rück-<br>sendungen</b><span>Ich</span>
  </div>
</div>
```

### 5-b Fristenbuch: Eine gemeinsame Tagesachse, zwei getrennte Fristarten und eine unten abgeschlossene Geldbilanz ersetzen die nach Zustellung sortierte Archivliste.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:16px 25px 0;height:36px;font:600 14px var(--font-num)">9:41<span style="float:right">5G　86 %</span></div>
  <div style="padding:0 22px">
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:16px"><b>Rücksendungen</b><b style="color:var(--ac)">+ Neu anlegen</b></div>
    <div style="margin-top:23px;font:800 37px/1.05 var(--font-head)">Was bis Freitag<br>ansteht.</div>
    <div style="margin-top:17px;font-size:15px;color:var(--sub)">Dezember · Fristen aus deinen Einträgen</div>
    <div style="display:grid;grid-template-columns:repeat(5,1fr);margin-top:10px;border-bottom:var(--rule) solid var(--ink);font-size:15px;text-align:center">
      <div style="background:var(--ink);color:var(--onac);padding:10px 0">Mo<br><b style="font-size:24px">14</b><div style="font-size:13px;color:var(--ac2)">Heute</div></div>
      <div style="padding:10px 0">Di<br><b style="font-size:24px">15</b></div>
      <div style="background:var(--ac2);padding:10px 0">Mi<br><b style="font-size:24px">16</b><div style="font-size:13px">2 Fristen</div></div>
      <div style="padding:10px 0">Do<br><b style="font-size:24px">17</b></div>
      <div style="background:var(--tint);padding:10px 0">Fr<br><b style="font-size:24px">18</b><div style="font-size:13px">1 Frist</div></div>
    </div>
    <div style="display:grid;grid-template-columns:68px 1fr;margin-top:21px">
      <div style="font:800 30px var(--font-head);padding-right:10px;color:var(--ac)">16.</div>
      <div style="padding:0 0 17px 15px;border-left:var(--rule) solid var(--ac)">
        <div style="font-size:14px;font-weight:700;color:var(--warn);letter-spacing:1px">ZURÜCKSCHICKEN</div>
        <div style="font-size:19px;font-weight:700;margin-top:4px">Ledergürtel</div>
        <div style="font-size:15px;margin-top:5px;color:var(--ac);font-weight:600">Als abgeschickt markieren →</div>
        <div style="border-top:var(--rule) solid var(--hair);padding-top:13px;margin-top:15px">
          <div style="font-size:14px;font-weight:700;color:var(--sub)">ERSTATTUNG ERWARTET</div>
          <div style="display:flex;justify-content:space-between;font-size:18px;margin-top:5px"><b>Wollmantel</b><b>59,90 €</b></div>
          <div style="font-size:15px;color:var(--sub);margin-top:5px">Abgeschickt am 02.12.</div>
        </div>
      </div>
      <div style="font:800 30px var(--font-head);color:var(--ac);padding-top:13px">18.</div>
      <div style="padding:15px 0 12px 15px;border-left:var(--rule) solid var(--line);border-top:var(--rule) solid var(--hair)">
        <div style="font-size:14px;font-weight:700;color:var(--sub)">ERSTATTUNG ERWARTET</div>
        <div style="display:flex;justify-content:space-between;font-size:18px;margin-top:5px"><b>Seidenschal</b><b>25,00 €</b></div>
        <div style="font-size:15px;color:var(--sub);margin-top:5px">Abgeschickt am 04.12.</div>
      </div>
    </div>
    <div style="margin-top:19px;background:var(--tint);padding:14px;display:flex;justify-content:space-between;align-items:center">
      <div><b style="font-size:16px">Noch offen</b><div style="color:var(--sub);font-size:14px">2 Erstattungen</div></div>
      <b style="font:800 32px var(--font-head)">84,90 €</b>
    </div>
    <div style="margin-top:15px;display:flex;justify-content:space-between;font-size:15px;color:var(--ac);font-weight:700"><span>Erinnerungen</span><span>Erstattung eintragen →</span></div>
  </div>
  <div style="position:absolute;bottom:25px;left:10px;right:10px;height:62px;display:grid;grid-template-columns:1fr 1fr 54px 1fr 1fr;align-items:center;text-align:center;background:var(--ink);color:var(--onac);border-radius:var(--radius);font-size:14px">
    <span>Sendungen</span><span>Abholen</span><b style="background:var(--ac2);color:var(--ink);height:72px;margin-top:-10px;border-radius:var(--radius);font:700 43px/72px var(--font-head)">+</b><b style="color:var(--ac2)">Rück-<br>sendungen</b><span>Ich</span>
  </div>
</div>
```

### 6-a Datenblatt: Eine verständliche Gegenüberstellung lokaler und übermittelter Daten, eine Nutzungsanzeige und ein zurückhaltender Tarifabschluss ersetzen Premium-Werbung und Kontomenüs.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:16px 25px 0;height:36px;font:600 14px var(--font-num)">9:41<span style="float:right">5G　86 %</span></div>
  <div style="padding:0 22px">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:800 40px var(--font-head)">Ich</b>
      <b style="font-size:16px;color:var(--ac)">Hilfe →</b>
    </div>
    <div style="margin-top:18px;font:800 29px/1.1 var(--font-head)">Was bleibt hier?<br>Was geht raus?</div>
    <div style="margin-top:19px;border-top:var(--rule) solid var(--ink)">
      <div style="padding:15px 0;display:grid;grid-template-columns:95px 1fr;gap:12px;border-bottom:var(--rule) solid var(--hair)">
        <b style="font-size:16px;color:var(--ok)">Auf dem<br>iPhone</b>
        <div style="font-size:16px;line-height:1.4">Namen, Sendungen, Beträge, Notizen und Abholcodes.</div>
      </div>
      <div style="padding:15px 0;display:grid;grid-template-columns:95px 1fr;gap:12px;border-bottom:var(--rule) solid var(--hair)">
        <b style="font-size:16px">Bei einer<br>Abfrage</b>
        <div style="font-size:16px;line-height:1.4">Nur Sendungsnummer und Paketdienst an den jeweiligen Abfragedienst.</div>
      </div>
      <div style="padding:14px 0;display:flex;justify-content:space-between;align-items:center">
        <b style="font-size:16px">Automatische Abfrage</b><span style="font-size:15px;color:var(--sub)">Nicht aktiv</span>
      </div>
    </div>
    <div style="background:var(--tint);padding:13px 15px;margin-top:6px;font-size:16px;line-height:1.4"><b>Kein Konto nötig.</b><br>Keine Werbung. Kein Postfachzugriff.</div>
    <div style="margin-top:19px;font-size:17px">
      <div style="padding:12px 0;border-top:var(--rule) solid var(--ink);display:flex;justify-content:space-between"><b>Erinnerungen</b><span style="color:var(--ac)">Festlegen →</span></div>
      <div style="padding:12px 0;border-top:var(--rule) solid var(--hair);display:flex;justify-content:space-between"><b>Sprache</b><span style="color:var(--ac)">Deutsch →</span></div>
      <div style="padding:12px 0;border-top:var(--rule) solid var(--hair);display:flex;justify-content:space-between"><b>Datenschutz und Daten</b><span style="color:var(--ac)">Öffnen →</span></div>
    </div>
    <div style="margin-top:14px;padding:15px;background:var(--ink);color:var(--onac);border-radius:var(--radius)">
      <div style="display:flex;justify-content:space-between;align-items:baseline"><b style="font-size:19px">Gratis</b><span style="font-size:15px">3 von 5 offen</span></div>
      <div style="margin-top:10px;font-size:16px;font-weight:600;color:var(--ac2)">Plus und Preise ansehen →</div>
    </div>
  </div>
  <div style="position:absolute;bottom:25px;left:10px;right:10px;height:62px;display:grid;grid-template-columns:1fr 1fr 54px 1fr 1fr;align-items:center;text-align:center;background:var(--ink);color:var(--onac);border-radius:var(--radius);font-size:14px">
    <span>Sendungen</span><span>Abholen</span><b style="background:var(--ac2);color:var(--ink);height:72px;margin-top:-10px;border-radius:var(--radius);font:700 43px/72px var(--font-head)">+</b><span>Rück-<br>sendungen</span><b style="color:var(--ac2)">Ich</b>
  </div>
</div>
```

### 6-b Erinnerungsplan: Eine direkt bearbeitbare Tagesplanung, eine eigene Tarifzeile und nachrangige Datenlinks ersetzen die nach Einstellungsarten gruppierten Menükarten.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:16px 25px 0;height:36px;font:600 14px var(--font-num)">9:41<span style="float:right">5G　86 %</span></div>
  <div style="padding:0 22px">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <b style="font:800 35px var(--font-head)">Ich</b>
      <b style="background:var(--tint);padding:7px 11px;font-size:15px;color:var(--ac);border-radius:var(--radius)">Plus verwalten →</b>
    </div>
    <div style="margin-top:23px;font:800 32px/1.1 var(--font-head)">Wann soll ich<br>dich erinnern?</div>
    <div style="font-size:15px;color:var(--sub);margin-top:9px">Standardzeiten für neue Einträge.</div>
    <div style="margin-top:20px;border-top:var(--rule) solid var(--ink);font-variant-numeric:tabular-nums">
      <div style="display:grid;grid-template-columns:85px 1fr;align-items:center;padding:15px 0;border-bottom:var(--rule) solid var(--hair)">
        <b style="font:700 22px var(--font-num);color:var(--ac)">08:00</b>
        <div><b style="font-size:17px">Liefertag</b><div style="font-size:15px;color:var(--sub)">Am erwarteten Tag</div></div>
      </div>
      <div style="display:grid;grid-template-columns:85px 1fr;align-items:center;padding:15px 0;border-bottom:var(--rule) solid var(--hair)">
        <b style="font:700 22px var(--font-num);color:var(--ac)">16:30</b>
        <div><b style="font-size:17px">Abholfrist</b><div style="font-size:15px;color:var(--sub)">Einen Tag vorher</div></div>
      </div>
      <div style="display:grid;grid-template-columns:85px 1fr;align-items:center;padding:15px 0;border-bottom:var(--rule) solid var(--hair)">
        <b style="font:700 22px var(--font-num);color:var(--ac)">09:00</b>
        <div><b style="font-size:17px">Rücksendefrist</b><div style="font-size:15px;color:var(--sub)">Drei Tage vorher</div></div>
      </div>
      <div style="display:grid;grid-template-columns:85px 1fr;align-items:center;padding:15px 0">
        <b style="font:700 22px var(--font-num);color:var(--ac)">18:00</b>
        <div><b style="font-size:17px">Erstattung</b><div style="font-size:15px;color:var(--sub)">Am eingetragenen Stichtag</div></div>
      </div>
    </div>
    <div style="background:var(--tint);padding:14px 15px;display:flex;justify-content:space-between;align-items:center;font-size:15px">
      <div><b>Mitteilungen erlaubt</b><br>Auf diesem iPhone</div><b style="color:var(--ac)">Prüfen →</b>
    </div>
    <div style="margin-top:20px;font:800 22px var(--font-head)">Weitere Einstellungen</div>
    <div style="font-size:16px;line-height:1.4">
      <div style="padding:10px 0;border-bottom:var(--rule) solid var(--hair);display:flex;justify-content:space-between"><span>Sprache</span><b style="color:var(--ac)">Deutsch →</b></div>
      <div style="padding:10px 0;border-bottom:var(--rule) solid var(--hair);display:flex;justify-content:space-between"><span>Daten und Abfragen</span><b style="color:var(--ac)">Ansehen →</b></div>
      <div style="padding:10px 0;display:flex;justify-content:space-between"><span>Hilfe und Kontakt</span><b style="color:var(--ac)">Öffnen →</b></div>
    </div>
  </div>
  <div style="position:absolute;bottom:25px;left:10px;right:10px;height:62px;display:grid;grid-template-columns:1fr 1fr 54px 1fr 1fr;align-items:center;text-align:center;background:var(--ink);color:var(--onac);border-radius:var(--radius);font-size:14px">
    <span>Sendungen</span><span>Abholen</span><b style="background:var(--ac2);color:var(--ink);height:72px;margin-top:-10px;border-radius:var(--radius);font:700 43px/72px var(--font-head)">+</b><span>Rück-<br>sendungen</span><b style="color:var(--ac2)">Ich</b>
  </div>
</div>
```

### 7-a Erst die Sendung: Ein konkretes Arbeitsbeispiel, ein kostenloser Haupteinstieg und ein nachrangiger Preisverweis ersetzen die vorgeschaltete Premium-Verkaufsseite.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:16px 25px 0;height:43px;font:600 14px var(--font-num)">9:41<span style="float:right">5G　86 %</span></div>
  <div style="padding:0 23px">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:800 23px var(--font-head)">Paketlotse</b><span style="font-size:15px;color:var(--sub)">Ohne Konto</span>
    </div>
    <div style="margin-top:35px;font:800 43px/1.04 var(--font-head)">Was kommt?<br>Was muss weg?<br><span style="background:var(--ac2);padding:0 4px">Was fehlt?</span></div>
    <div style="margin-top:18px;font-size:17px;line-height:1.4;color:var(--sub)">Sendungen, Abholfristen und Rücksendungen an einem Ort.</div>
    <div style="margin-top:24px;padding:15px 16px 6px;background:var(--card);border-top:var(--rule) solid var(--ink)">
      <div style="font-size:14px;letter-spacing:1px;font-weight:700;color:var(--sub)">SO KANN DEIN TAG AUSSEHEN</div>
      <div style="display:grid;grid-template-columns:77px 1fr;align-items:center;padding:14px 0;border-bottom:var(--rule) solid var(--hair)">
        <b style="font-size:15px">Heute</b><div><b style="font-size:18px">Leinenjacke</b><div style="font-size:15px;color:var(--sub)">In Zustellung</div></div>
      </div>
      <div style="display:grid;grid-template-columns:77px 1fr;align-items:center;padding:14px 0;border-bottom:var(--rule) solid var(--hair)">
        <b style="font-size:15px;color:var(--warn)">18:00</b><div><b style="font-size:18px">Mütze abholen</b><div style="font-size:15px;color:var(--sub)">Kiosk am Park</div></div>
      </div>
      <div style="display:grid;grid-template-columns:77px 1fr;align-items:center;padding:14px 0">
        <b style="font-size:15px">16.12.</b><div><b style="font-size:18px">Gürtel zurückschicken</b><div style="font-size:15px;color:var(--sub)">Frist in zwei Tagen</div></div>
      </div>
    </div>
    <div style="margin-top:22px;font-size:17px;line-height:1.45"><b>5 offene Sendungen gratis.</b><br>Keine Werbung. Keine Anmeldung.</div>
  </div>
  <div style="position:absolute;bottom:34px;left:23px;right:23px">
    <div style="background:var(--ac);padding:18px 12px;text-align:center;color:var(--onac);font-weight:700;font-size:19px;border-radius:var(--radius)">Erste Sendung hinzufügen →</div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:17px"><b style="font-size:16px;color:var(--ac)">Plus ansehen →</b><span style="font-size:15px;color:var(--sub)">Ab 9,99 € pro Jahr</span></div>
    <div style="margin-top:16px;font-size:15px;color:var(--ac)">Datenschutz</div>
  </div>
</div>
```

### 7-b Preiszettel: Ein offener Leistungsvergleich, zwei vollständig bezifferte Laufzeiten und ein sichtbarer Gratis-Ausgang ersetzen das bilddominierte Einstiegsangebot.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:16px 25px 0;height:36px;font:600 14px var(--font-num)">9:41<span style="float:right">5G　86 %</span></div>
  <div style="padding:0 22px">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font-size:18px">Paketlotse</b>
      <b style="font-size:16px;color:var(--ac)">Gratis weiter →</b>
    </div>
    <div style="font:800 37px/1.05 var(--font-head);margin-top:23px">Brauchst du<br>mehr als fünf?</div>
    <div style="margin-top:13px;font-size:16px;color:var(--sub);line-height:1.4">Du kannst Paketlotse auch ohne Abo nutzen.</div>
    <div style="display:grid;grid-template-columns:1fr 69px 77px;font-size:15px;margin-top:21px;align-items:stretch">
      <b style="padding:10px 0;border-bottom:var(--rule) solid var(--ink)">Leistungen</b>
      <b style="padding:10px 0;text-align:center;border-bottom:var(--rule) solid var(--ink)">Gratis</b>
      <b style="padding:10px 0;text-align:center;background:var(--ink);color:var(--ac2);border-bottom:var(--rule) solid var(--ink)">Plus</b>
      <span style="padding:12px 0;border-bottom:var(--rule) solid var(--hair)">Offene Sendungen</span>
      <b style="padding:12px 0;text-align:center;border-bottom:var(--rule) solid var(--hair)">5</b>
      <b style="padding:12px 0;text-align:center;background:var(--tint);border-bottom:var(--rule) solid var(--hair)">Ohne Limit</b>
      <span style="padding:12px 0;border-bottom:var(--rule) solid var(--hair)">Abholcodes</span>
      <span style="padding:12px 0;text-align:center;border-bottom:var(--rule) solid var(--hair)">Ja</span>
      <b style="padding:12px 0;text-align:center;background:var(--tint);border-bottom:var(--rule) solid var(--hair)">Ja</b>
      <span style="padding:12px 0;border-bottom:var(--rule) solid var(--hair)">Lokale Erinnerungen</span>
      <span style="padding:12px 0;text-align:center;border-bottom:var(--rule) solid var(--hair)">Ja</span>
      <b style="padding:12px 0;text-align:center;background:var(--tint);border-bottom:var(--rule) solid var(--hair)">Ja</b>
      <span style="padding:12px 0">Erstattungssumme</span>
      <span style="padding:12px 0;text-align:center">Nein</span>
      <b style="padding:12px 0;text-align:center;background:var(--tint)">Ja</b>
    </div>
    <div style="margin-top:21px;padding:13px 15px;border:var(--rule) solid var(--ac);border-radius:var(--radius);background:var(--card);display:flex;align-items:center;justify-content:space-between">
      <div><b style="font-size:18px">Jährlich</b><div style="font-size:14px;color:var(--ac);font-weight:600">Ausgewählt</div></div>
      <b style="font:800 24px var(--font-head)">9,99 €/Jahr</b>
    </div>
    <div style="padding:15px;display:flex;justify-content:space-between;align-items:center;border-bottom:var(--rule) solid var(--hair)">
      <b style="font-size:17px">Monatlich</b><b style="font-size:18px">1,99 €/Monat</b>
    </div>
    <div style="margin-top:16px;font-size:15px;line-height:1.4"><b>7 Tage kostenlos, danach 9,99 € pro Jahr.</b><br>Das Abo verlängert sich automatisch, sofern du es nicht kündigst. Verwaltung im App Store.</div>
    <div style="margin-top:16px;background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:17px 10px;text-align:center;font-size:18px;font-weight:700">7 Tage kostenlos testen</div>
    <div style="margin-top:16px;display:flex;justify-content:space-between;align-items:center;color:var(--ac);font-size:15px;font-weight:600"><span>Käufe wiederherstellen</span><span>Gratis nutzen</span></div>
    <div style="margin-top:15px;color:var(--ac);font-size:15px">Datenschutz　·　Nutzungsbedingungen</div>
  </div>
</div>
```

### 8-a Druckknopf: Eine schwebende Fünferleiste mit erhöhtem Mittelknopf, direkte Archivumschaltung und ein aufgeklappter Listeneintrag ersetzen die dreiteilige Bodennavigation mit Plus im Kopf.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:16px 25px 0;height:37px;font:600 14px var(--font-num)">9:41<span style="float:right">5G　86 %</span></div>
  <div style="padding:0 22px">
    <div style="font:800 38px var(--font-head)">Sendungen</div>
    <div style="display:flex;gap:26px;align-items:center;border-bottom:var(--rule) solid var(--ink);margin-top:19px;font-size:17px">
      <b style="color:var(--sub);padding:12px 0">Offen · 5</b>
      <b style="background:var(--ink);color:var(--onac);padding:12px 20px;border-radius:var(--radius)">Archiv</b>
    </div>
    <div style="margin-top:23px;font:800 25px var(--font-head)">Im Dezember</div>
    <div style="border-top:var(--rule) solid var(--ink);margin-top:12px">
      <div style="display:grid;grid-template-columns:78px 1fr;align-items:start;padding:15px 0">
        <div style="font:700 17px var(--font-num)">14.12.</div>
        <div><b style="font-size:19px">Leselampe</b><div style="font-size:15px;color:var(--sub);margin-top:4px">DHL · Zugestellt um 11:26 Uhr</div></div>
      </div>
      <div style="background:var(--tint);padding:15px 14px">
        <div style="font-size:16px">Wieder in die offene Liste aufnehmen?</div>
        <div style="margin-top:14px;display:flex;justify-content:space-between;align-items:center">
          <b style="color:var(--ac);font-size:16px">Wiederherstellen</b><b style="color:var(--warn);font-size:16px">Löschen</b>
        </div>
      </div>
      <div style="display:grid;grid-template-columns:78px 1fr;align-items:center;padding:17px 0;border-bottom:var(--rule) solid var(--hair)">
        <b>11.12.</b><div><b style="font-size:18px">Ladekabel</b><div style="font-size:15px;color:var(--sub)">Amazon · Zugestellt</div></div>
      </div>
      <div style="display:grid;grid-template-columns:78px 1fr;align-items:center;padding:17px 0;border-bottom:var(--rule) solid var(--hair)">
        <b>09.12.</b><div><b style="font-size:18px">Buch „Der Schwarm“</b><div style="font-size:15px;color:var(--sub)">Deutsche Post · Zugestellt</div></div>
      </div>
      <div style="display:grid;grid-template-columns:78px 1fr;align-items:center;padding:17px 0;border-bottom:var(--rule) solid var(--hair)">
        <b>02.12.</b><div><b style="font-size:18px">Ersatzteile fürs Rad</b><div style="font-size:15px;color:var(--sub)">GLS · Zugestellt</div></div>
      </div>
    </div>
    <div style="margin-top:19px;font-weight:600;color:var(--ac);font-size:16px">November anzeigen →</div>
  </div>
  <div style="position:absolute;bottom:25px;left:10px;right:10px;height:66px;display:grid;grid-template-columns:1fr 1fr 58px 1fr 1fr;align-items:center;text-align:center;background:var(--ink);color:var(--onac);border-radius:var(--radius);font-size:14px">
    <b style="color:var(--ac2)">Sendungen</b><span>Abholen</span>
    <div style="height:83px;margin-top:-17px;background:var(--ac2);color:var(--ink);border-radius:var(--radius)">
      <b style="display:block;font:800 42px/52px var(--font-head)">+</b><b style="font-size:14px">Neu</b>
    </div>
    <span>Rück-<br>sendungen</span><span>Ich</span>
  </div>
</div>
```

### 8-b Aufklappleiste: Das mittlere Plus öffnet eine mit der schwebenden Navigation verbundene Eingabefläche mit zwei gleich erreichbaren Erfassungswegen statt eines separaten Kopfknopfs.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:16px 25px 0;height:37px;font:600 14px var(--font-num)">9:41<span style="float:right">5G　86 %</span></div>
  <div style="padding:0 22px">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <b style="font:800 38px var(--font-head)">Sendungen</b><b style="color:var(--ac);font-size:16px">Archiv →</b>
    </div>
    <div style="margin-top:21px;padding:15px 0;border-top:var(--rule) solid var(--ink);border-bottom:var(--rule) solid var(--hair);display:grid;grid-template-columns:83px 1fr">
      <b style="font-size:16px;color:var(--warn)">18:00</b>
      <div><b style="font-size:19px;background:var(--ac2);padding:0 4px">Mütze abholen</b><div style="color:var(--sub);font-size:15px;margin-top:5px">Kiosk am Park</div></div>
    </div>
    <div style="display:grid;grid-template-columns:83px 1fr;align-items:center;padding:16px 0;border-bottom:var(--rule) solid var(--hair)">
      <b>Heute</b><div><b style="font-size:19px">Leinenjacke</b><div style="font-size:15px;color:var(--sub)">UPS · In Zustellung</div></div>
    </div>
    <div style="display:grid;grid-template-columns:83px 1fr;align-items:center;padding:16px 0;border-bottom:var(--rule) solid var(--hair)">
      <b>Di, 15.</b><div><b style="font-size:19px">Kaffeemühle</b><div style="font-size:15px;color:var(--sub)">DHL · Unterwegs</div></div>
    </div>
    <div style="display:grid;grid-template-columns:83px 1fr;align-items:center;padding:16px 0">
      <b>Di, 15.</b><div><b style="font-size:19px">Notizbücher</b><div style="font-size:15px;color:var(--sub)">GLS · Im Paketzentrum</div></div>
    </div>
  </div>
  <div style="position:absolute;left:10px;right:10px;bottom:25px;background:var(--ink);color:var(--onac);border-radius:var(--radius)">
    <div style="padding:21px 15px 17px">
      <div style="display:flex;align-items:center;justify-content:space-between">
        <b style="font:800 27px var(--font-head)">Neue Sendung</b>
        <span style="color:var(--ac2);font-size:15px">Schließen</span>
      </div>
      <div style="margin-top:9px;font-size:15px;line-height:1.4">Wähle, woher die Nummer kommt.</div>
      <div style="background:var(--ac2);color:var(--ink);margin-top:19px;padding:15px;border-radius:var(--radius)">
        <div style="display:flex;justify-content:space-between;align-items:center"><b style="font-size:21px">Scannen</b><b style="font-size:21px">→</b></div>
        <div style="font-size:15px;margin-top:4px">Etikett oder Abholschein</div>
      </div>
      <div style="margin-top:10px;border:var(--rule) solid var(--line);padding:13px 15px;border-radius:var(--radius)">
        <div style="display:flex;justify-content:space-between;align-items:center"><b style="font-size:20px">Nummer einfügen</b><b style="color:var(--ac2);font-size:21px">→</b></div>
        <div style="font-size:15px;margin-top:4px">Aus der Zwischenablage</div>
      </div>
      <div style="padding:15px 0 4px;color:var(--ac2);font-size:16px;font-weight:600">Nummer selbst eintippen →</div>
    </div>
    <div style="height:65px;display:grid;grid-template-columns:1fr 1fr 54px 1fr 1fr;align-items:center;text-align:center;border-top:var(--rule) solid var(--line);font-size:14px">
      <b style="color:var(--ac2)">Sendungen</b><span>Abholen</span>
      <b style="height:65px;background:var(--ac2);color:var(--ink);font:700 39px/65px var(--font-head);border-radius:var(--radius)">×</b>
      <span>Rück-<br>sendungen</span><span>Ich</span>
    </div>
  </div>
</div>
```

## 3. Empfehlung je Bildschirm nach A–F

**Wichtige Einschränkung:** Der Auftrag nennt die sechs Gewichte, definiert aber die Bedeutung von A–F nicht. Ich erfinde deshalb keine angeblich bestehende Bewertungsordnung. Für diese unabhängige Bewertung verwende ich folgende ausdrücklich eigene Operationalisierung der sechs Kriterien.

| Kriterium | Gewicht | Bewertungsfrage |
|---|---:|---|
| A – Eigenständigkeit | 25 % | Ist der Aufbau erkennbar anders als die Referenz und als übliche Abo-App-Schablonen? |
| B – Aufgabenerfüllung | 20 % | Kommt der Nutzer schnell und ohne Umwege zum eigentlichen Ziel? |
| C – Lesbarkeit | 15 % | Funktionieren Hierarchie, Kontraste, Zahlen und Informationsdichte voraussichtlich auch draußen? |
| D – Übertragbarkeit | 10 % | Wie gut verträgt der Aufbau längere Übersetzungen, andere Daten und größere Schrift? |
| E – Produktwert und Vertrauen | 20 % | Unterstützt der Entwurf die Pflichtfunktionen, den Vorsprung und ein ehrliches Bezahlmodell? |
| F – Umsetzbarkeit | 10 % | Ist der Aufbau mit überschaubarem Entwicklungs- und Pflegeaufwand belastbar realisierbar? |

Die Punkte sind **meine Designschätzung**, keine gemessene Nutzbarkeit und keine Prognose der Abschlussquote. Skala 0–10 je Kriterium, gewichtetes Ergebnis auf 100 Punkte.

### 3.1 Bewertung aller Varianten

| Bildschirm | Variante | A | B | C | D | E | F | Gewichtet |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Start | **1-a Tagesausgabe** | 9 | 9 | 9 | 8 | 10 | 8 | **90,0** |
| | 1-b Aufmacher | 10 | 7 | 9 | 6 | 8 | 8 | 82,5 |
| Hinzufügen | **2-a Lesefenster** | 9 | 10 | 9 | 8 | 9 | 7 | **89,0** |
| | 2-b Entscheidungsdruck | 9 | 8 | 9 | 8 | 10 | 9 | 89,0 |
| Detail | **3-a Stationsdruck** | 9 | 9 | 9 | 7 | 10 | 8 | **89,0** |
| | 3-b Empfangsprotokoll | 9 | 8 | 9 | 8 | 9 | 9 | 87,0 |
| Abholen | **4-a Abholschein** | 9 | 10 | 10 | 8 | 10 | 9 | **94,5** |
| | 4-b Ortsregister | 9 | 8 | 10 | 8 | 9 | 9 | 88,5 |
| Rücksendungen | **5-a Offene Rechnung** | 10 | 10 | 9 | 8 | 10 | 9 | **95,5** |
| | 5-b Fristenbuch | 10 | 8 | 8 | 7 | 9 | 7 | 85,0 |
| Ich | **6-a Datenblatt** | 10 | 8 | 9 | 8 | 10 | 9 | **91,5** |
| | 6-b Erinnerungsplan | 9 | 9 | 9 | 8 | 9 | 8 | 88,0 |
| Einstieg | **7-a Erst die Sendung** | 10 | 10 | 9 | 8 | 10 | 9 | **95,5** |
| | 7-b Preiszettel | 9 | 8 | 8 | 7 | 9 | 8 | 83,5 |
| Menüleiste | **8-a Druckknopf** | 9 | 10 | 8 | 7 | 9 | 9 | **88,5** |
| | 8-b Aufklappleiste | 9 | 9 | 8 | 8 | 9 | 8 | 86,5 |

### 3.2 Entscheidungsbegründung nach A–F

| Bildschirm | Wahl | A – Eigenständigkeit | B – Aufgabe | C – Lesbarkeit | D – Übertragbarkeit | E – Produktwert | F – Umsetzung |
|---|---|---|---|---|---|---|---|
| 1 Start | **a** | Terminspur und Ankunftsband tragen die Identität. | Alle offenen Aufgaben bleiben sichtbar. | Klare Tagesgliederung statt großflächiger Inszenierung. | Kürzere dynamische Texte als bei b. | Verknüpft Zustellung, Abholung und Geld. | Kalenderlogik erforderlich, aber beherrschbar. |
| 2 Hinzufügen | **a** | Arbeitsfenster statt Eingabeformular. | Schnellster regulärer Scanweg. | Große Nummer und Dienstkontrolle. | Ergebnis kann umbrechen. | Herkunft und Speicherung nachvollziehbar. | Kamerazustände sind aufwendiger. |
| 3 Detail | **a** | Stationen statt Karte. | Statuskorrektur unmittelbar erreichbar. | Der aktuelle Stand dominiert. | Stationsnamen sind die Schwachstelle. | Trennt Dienstmeldung und manuelle Handlung. | Gemeinsames Ereignismodell genügt. |
| 4 Abholen | **a** | Eigenständiger Vorzeigebeleg. | Code ohne Suche erreichbar. | Sehr große Ziffern und eindeutige Frist. | Adresse und Hinweise flexibel. | Stärkste unmittelbare Alltagshilfe. | Wenig besondere Logik. |
| 5 Rücksendungen | **a** | Geldbuch statt Paketarchiv. | Erst offene Beträge, dann Handlungen. | Beträge rechtsbündig, Fristen ausgeschrieben. | Keine feste Kalenderbreite. | Macht den bezahlbaren Mehrwert unmittelbar verständlich. | Einfacher als ein dynamisches Fristenlineal. |
| 6 Ich | **a** | Datenfluss als Hauptinhalt. | Wichtigste Einstellungen direkt erreichbar. | Kurze sachliche Absätze. | Zweispalter muss bei großer Schrift auflösen. | Privacy-Versprechen konkretisiert. | Wenige Sonderzustände. |
| 7 Einstieg | **a** | Produktdemonstration statt Kaufaufforderung. | Erster Gebrauch sofort möglich. | Reale Beispiele statt Vorteilsfloskeln. | Überschrift muss flexibel umbrechen. | Vertrauen vor Abo-Abschluss. | Kein Kaufzwang im ersten Ablauf. |
| 8 Menü | **a** | Erhöhter Arbeitsknopf statt Plus in der Kopfzeile. | Ein unmittelbarer Einstieg. | Aktiver Bereich sichtbar. | Fünf Beschriftungen bleiben anspruchsvoll. | Die zwei Differenzierungsfunktionen sind dauerhaft erreichbar. | Weniger Zustandslogik als bei b. |

Dass achtmal **a** gewinnt, ist kein Grund, künstlich zwei schlechtere Varianten auszuwählen. Allerdings sind insbesondere 2-b, 3-b und 7-b keine wegzuwerfenden Entwürfe: Sie lösen andere Zustände derselben Arbeitsabläufe.

### 3.3 Prüfung der geforderten Aufbauunterschiede

Zur Kontrolle der bindenden Drei-von-sechs-Regel:

- **H:** Hauptelement
- **A:** Anordnung
- **D:** Diagrammart
- **K:** Lage oder Form der Hauptknöpfe
- **G:** Gruppierung
- **T:** Bildschirm-Aufteilung

Ein Strich bedeutet, dass ich den Unterschied nicht sicher genug als eigenen Punkt anrechnen würde. Insbesondere zähle ich das bloße Fehlen eines ungeeigneten Diagramms nicht als neue Diagrammart.

| Variante | H | A | D | K | G | T | Unterschiede |
|---|:---:|:---:|:---:|:---:|:---:|:---:|---:|
| 1-a | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6 |
| 1-b | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 |
| 2-a | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 |
| 2-b | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 |
| 3-a | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6 |
| 3-b | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6 |
| 4-a | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 |
| 4-b | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 |
| 5-a | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 |
| 5-b | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6 |
| 6-a | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 |
| 6-b | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 |
| 7-a | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 |
| 7-b | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 |
| 8-a | – | ✓ | – | ✓ | ✓ | ✓ | 4 |
| 8-b | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 |

**Ergebnis meiner strukturellen Prüfung:** Alle 16 Varianten erreichen nach meiner Einordnung mindestens vier Punkte. Das ist eine Beurteilung anhand der vorliegenden Nachzeichnungen, kein unabhängiger Blindtest und kein Nachweis rechtlicher Unbedenklichkeit.

### 3.4 Verbindliche Korrekturen vor der Umsetzung

Hier widerspreche ich mehreren bequemen Annahmen des Soll-Konzepts. Sie beeinflussen unmittelbar, welche Entwürfe tatsächlich freigabefähig sind.

| Priorität | Problem | Meine Entscheidung |
|---|---|---|
| **Sperrfehler** | Höchstens drei Tipps und gleichzeitig niemals einen unsicheren Dienst übernehmen. | Regulär: Plus → Einfügen → Speichern. Beim Scan: Plus → automatische Erfassung → Speichern. Bei Mehrdeutigkeit kombinierte Aktion aus 2-b verwenden. Bei manueller Dienstauswahl darf der sichere Ausnahmeweg länger sein. |
| **Sperrfehler** | Ungeprüfte Dienstekennung. | Die Beispielnummern sind keine geprüften Erkennungsregeln. Vor Freigabe echte Testfälle je Dienst sowie kollidierende, abgeschnittene und ungültige Nummern prüfen. |
| **Sperrfehler** | Erinnerung wird als garantiert dargestellt. | Ohne Mitteilungsberechtigung keine Behauptung „Erinnerung aktiv“. Abgelehnte Berechtigung, geänderte Frist, Zeitzonenwechsel und entfernte Sendung prüfen. |
| **Sperrfehler** | Abholcode wird möglicherweise mit einer offiziellen Abholberechtigung verwechselt. | Nur übernommenen Code darstellen. Keine selbst erzeugten Ersatz-Barcodes, keine Behauptung, ein Zahlencode genüge bei jedem Anbieter. |
| **Hoch** | „Nichts wird dort gespeichert“ steht als Zusage im Datenblatt. | Eine interne Inhaberzusage belegt nicht das Verhalten externer Abfragedienste. Verarbeitung, Protokolle und Aufbewahrung tatsächlich klären. Erst dann entsprechend formulieren. |
| **Hoch** | Automatische Abfrage und Mitteilungen werden als künftige Plus-Vorteile verkauft. | Nicht verfügbare Funktionen gehören nicht in die aktuelle Kaufbegründung. Lokale Fristerinnerungen und automatische Paketstatusmeldungen sauber trennen. |
| **Hoch** | 7-Tage-Test wird unterschiedslos jedem angeboten. | Angebot nur entsprechend der tatsächlichen Testberechtigung und Store-Konfiguration anzeigen. Andernfalls den unmittelbar berechneten Preis zeigen. |
| **Hoch** | Acht Sprachen und 390 Pixel werden durch eine deutsche Ansicht vermeintlich abgedeckt. | Echte Übersetzungen und größere Systemschrift testen. Navigation, Dienstnamen, Beträge und Kalenderbeschriftungen besonders prüfen. |
| **Mittel** | Abo wird vor dem ersten erlebten Produktnutzen angeboten. | 7-a als echten Einstieg verwenden; 7-b erst beim freiwilligen Tarifaufruf oder an einer nachvollziehbaren Plus-Grenze. |

**App-Store-Einordnung aus dem Gedächtnis, nicht aktuell nachgeschlagen:** Bei automatisch verlängernden Abos sind insbesondere transparente Laufzeit und Preisangaben, verständliche Probezeitfolgen, Wiederherstellung von Käufen sowie zugängliche Datenschutz- und Nutzungsbedingungen relevant. Die gezeichnete Variante 7-b ist dafür eine gestalterische Grundlage, keine geprüfte Store-Freigabe. Preise und Angebotsberechtigung müssen aus der tatsächlichen Store-Konfiguration kommen.

### 3.5 Endgültige Zusammenstellung

| Funktion | Hauptentwurf | Ergänzender Zustand |
|---|---|---|
| Sendungen | **1-a** | Aufmacher aus 1-b nur bei einer außergewöhnlich dringenden Aufgabe, nicht als dauerhafter Seitenkopf |
| Hinzufügen | **2-a** | 2-b bei unklarer Diensterkennung |
| Sendungsdetail | **3-a** | 3-b für zugestellte und archivierte Sendungen |
| Abholen | **4-a** | Ortsinformationen aus 4-b bei mehreren Sendungen am selben Abholort |
| Rücksendungen | **5-a** | 5-b als spätere optionale Fristenansicht |
| Ich | **6-a** | 6-b als Unterseite für Erinnerungen |
| Einstieg | **7-a** | 7-b als freiwillige Bezahlseite |
| Navigation | **8-a** | 8-b als Alternative testen, falls der direkte Scanner beim Einfügen stört |

**Mein Gesamturteil:** Der stärkste eigenständige Produktkern ist nicht die Paketverfolgung selbst. Es ist die Kombination aus **Tagesübersicht, vorzeigbarem Abholschein und offenem Erstattungsbetrag**. Genau diese drei Dinge müssen beim ersten Blick als zusammengehöriges Produkt verständlich werden.

Der Entwurf 5-a ist deshalb für mich der wichtigste der gesamten Serie. Wenn dieser Bildschirm im Nutzertest keinen erkennbaren Mehrwert gegenüber einer gewöhnlichen Sendungsliste erzeugt, würde ich weder eine aufwendigere Bezahlseite noch einen aggressiveren Abo-Einstieg bauen. Dann fehlt zunächst ein ausreichend überzeugender Grund für das Abonnement.
