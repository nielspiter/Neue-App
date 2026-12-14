# Gegenlesen: frage-design-paket-entwurf-1

Stand: 2026-12-14 16:38 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-paket-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-paket-soll.md docs/qualitaet/gegenlesen/eingabe/design-paket/m-1-start.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-2-add.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-3-detail.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-4-pickup.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-5-returns.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-6-profile.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-7-welcome.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-8-menu.jpg · geschätzte Kosten: 1.02 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Eigener Grundstil — „Satzspur“

**Inspiration:** Die typografische Ordnung eines gedruckten Fahrplans trifft auf die auffälligen Randmarkierungen einer redigierten Zeitungsseite.

Ich würde **nicht** den bereits vorgeschlagenen Stil „Briefmarke“ weiterentwickeln. Wer unabhängig entwirft, sollte nicht wieder bei Zackenrand, Abrisskante, Wochenband und denselben Schriften landen. Auch die vorgeschlagenen Einstellungen `tiles` und `gradient` widersprechen den verbindlichen Gestaltungsregeln. Die Regeln haben Vorrang.

### Gestaltungssystem

| Element | Entscheidung |
|---|---|
| Überschriften | **Fraunces**, 600–750, Google Fonts |
| Gebrauchsschrift | **Archivo**, 400–750, Google Fonts |
| Zahlen und Codes | Archivo mit Tabellenziffern, bewusst groß und kräftig |
| Grundfarbe | Sehr helles, kühles Flieder statt Weiß oder Creme |
| Akzent | Druckviolett, kontrastreich und unabhängig von den Paketdiensten |
| Zweitakzent | Dunkle Brombeere für Geld und besondere Aufmerksamkeit |
| Flächen | Durchgehende Papierflächen, Linien, einzelne eingefärbte Abschnitte |
| Geometrie | Überwiegend gerade Kanten; kleine Radien nur bei bedienbaren Elementen |
| Schriftstufen | 13–14 px Metadaten, 16–18 px Gebrauchstext, 22–28 px Zwischenüberschriften, 34–52 px Leitinformation |
| Markenzeichen 1 | **Datumsbruch:** großer Tag mit schräg abgesetztem, kleinerem Monat |
| Markenzeichen 2 | **Doppelschnitt:** zwei parallele schräge Druckstriche als Markierung der wichtigsten Handlung |
| Weitere Eigenheit | Beträge, Termine und Sendungszustände erhalten je nach Aufgabe unterschiedliche typografische Anordnungen |

```css
:root {
  --bg: #F6F4FA;
  --card: #FFFFFF;
  --ink: #20192D;
  --sub: #584F68;
  --line: #BDB5CB;
  --hair: 1px solid var(--line);
  --ac: #59259F;
  --onac: #FFFFFF;
  --ac2: #842452;
  --warn: #963047;
  --ok: #11634F;
  --tint: #E9E0F8;
  --radius: 5px;
  --rule: 2px solid var(--ink);
  --font: 'Archivo', sans-serif;
  --font-head: 'Fraunces', serif;
  --font-num: 'Archivo', sans-serif;
}
```

**Einordnung der Sicherheit**

- **Sicher aus dem Auftrag:** Pflichtfunktionen, Navigationsfolge, Ausschlussregeln und Aufbau der acht mitgelieferten Vergleichsbilder.
- **Aus dem Gedächtnis:** Fraunces und Archivo sind über Google Fonts erhältlich. Die konkrete Sprachabdeckung der benötigten acht Sprachen muss anhand der tatsächlich eingesetzten Schriftdateien geprüft werden.
- **Entwurfsurteil:** Eigenständigkeit, Lesbarkeit, Bediengeschwindigkeit und erwartete Wirkung der Varianten. Es liegen weder Nutzertests noch gerenderte Vergleichsmessungen vor.

Die folgenden HTML-Elemente setzen ausschließlich die obigen Variablen und die bereits geladenen beiden Schriftfamilien voraus. Alle Sendungen, Beträge, Nummern und Abholcodes sind **fiktive Beispieldaten**. Die Entwürfe zeigen unterschiedliche Nutzungssituationen, einschließlich Gratis- und Plus-Zuständen. Sie simulieren keine bereits funktionierende Paketdienst-API.

## 2. Die 16 Bildschirmentwürfe

### 1-a Tagesausgabe: Statt einer gleichförmigen Sendungsliste bestimmen Datum, dringendste Handlung und nach Aufgaben geordnete Abschnitte den Start.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="position:absolute;top:17px;left:26px;right:26px;font-size:14px;font-weight:700;display:flex;justify-content:space-between"><span>9:41</span><span>5G</span></div>
  <div style="padding:54px 21px 0">
    <div style="display:flex;align-items:center;justify-content:space-between;border-bottom:var(--rule);padding-bottom:13px">
      <div style="font-family:var(--font-num);font-weight:750;font-size:47px;letter-spacing:-3px;line-height:1">14<span style="color:var(--ac);font-weight:400">/</span><span style="font-size:25px;letter-spacing:-1px">12</span></div>
      <div style="flex:1;padding-left:16px"><div style="font-size:13px;color:var(--sub);font-weight:600">MONTAG</div><div style="font:700 25px var(--font-head)">Sendungen</div></div>
      <div style="font-size:15px;color:var(--ac);font-weight:650">Archiv</div>
    </div>
    <div style="padding:17px 15px 16px;background:var(--tint);margin-top:17px;border-left:var(--rule)">
      <div style="display:flex;align-items:center;gap:12px;color:var(--ac);font-size:14px;font-weight:700">
        <span style="width:5px;height:19px;border-inline:var(--rule);border-color:var(--ac);transform:skew(-17deg)"></span>HEUTE NOCH ABHOLEN
      </div>
      <div style="font:700 30px/1.13 var(--font-head);margin:10px 0">Bis 18 Uhr<br>zum Kiosk West.</div>
      <div style="display:flex;align-items:center;justify-content:space-between">
        <div style="font-size:15px;line-height:1.45">Leselampe<br><span style="color:var(--sub)">Hermes</span></div>
        <div style="background:var(--ac);color:var(--onac);padding:13px 16px;border-radius:var(--radius);font-weight:650">Code zeigen</div>
      </div>
    </div>
    <div style="font:650 24px var(--font-head);margin:22px 0 8px">Kommt als Nächstes</div>
    <div style="border-top:var(--rule);padding:14px 0;display:grid;grid-template-columns:76px 1fr;gap:10px">
      <div style="font-weight:700;color:var(--ac);font-size:17px">Heute</div>
      <div><div style="font-size:18px;font-weight:700">Sneaker</div><div style="margin-top:5px;font-size:15px;color:var(--sub)">DHL · In Zustellung</div><div style="font-size:13px;color:var(--sub);margin-top:4px">Heute erwartet · deine Angabe</div></div>
    </div>
    <div style="border-top:var(--hair);padding:14px 0;display:grid;grid-template-columns:76px 1fr;gap:10px">
      <div style="font-weight:700;font-size:17px">Mi. 16.</div>
      <div><div style="font-size:18px;font-weight:700">Kaffeemühle</div><div style="margin-top:5px;font-size:15px;color:var(--sub)">UPS · Unterwegs</div><div style="font-size:13px;color:var(--sub);margin-top:4px">Mittwoch erwartet · deine Angabe</div></div>
    </div>
    <div style="border-top:var(--rule);padding-top:15px;margin-top:5px">
      <div style="display:flex;justify-content:space-between;align-items:baseline"><span style="font:650 23px var(--font-head)">Rücksendungen</span><b style="font:750 23px var(--font-num);color:var(--ac2)">84,90 €</b></div>
      <div style="display:flex;justify-content:space-between;font-size:14px;color:var(--sub);margin-top:7px"><span>Wollpulli bis Mittwoch zurück</span><span>noch offen</span></div>
    </div>
  </div>
  <div style="position:absolute;bottom:31px;left:12px;right:12px;height:54px;background:var(--card);border:var(--rule);border-radius:var(--radius);display:grid;grid-template-columns:22fr 18fr 14fr 30fr 16fr;align-items:center;text-align:center;font-size:13px;font-weight:600">
    <span style="background:var(--tint);color:var(--ac);line-height:54px">Sendungen</span><span>Abholen</span><span style="background:var(--ac);color:var(--onac);font-size:31px;line-height:66px;margin:-6px 0;border-radius:var(--radius)">＋</span><span>Rücksendungen</span><span>Ich</span>
  </div>
</div>
```

### 1-b Randregister: Ein durchgehender violetter Zeitrand ersetzt den üblichen Seitenkopf und ordnet Sendungen, Abholungen und Erstattungen gemeinsam nach Fälligkeit.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="position:absolute;left:0;top:0;width:85px;height:100%;background:var(--ac)"></div>
  <div style="position:absolute;top:17px;left:24px;right:25px;font-weight:700;font-size:14px;display:flex;justify-content:space-between"><span style="color:var(--onac)">9:41</span><span>5G</span></div>
  <div style="position:relative;padding-top:60px">
    <div style="display:grid;grid-template-columns:85px 1fr;align-items:center">
      <div style="color:var(--onac);text-align:center;font:750 33px var(--font-num);letter-spacing:-2px">14<span style="font-weight:400">/</span><span style="font-size:18px">12</span></div>
      <div style="padding:0 19px;display:flex;align-items:baseline;justify-content:space-between"><span style="font:700 30px var(--font-head)">Übersicht</span><span style="font-size:14px;font-weight:650;color:var(--ac)">Archiv</span></div>
    </div>
    <div style="display:grid;grid-template-columns:85px 1fr;margin-top:28px">
      <div style="text-align:center;color:var(--onac);padding-top:6px"><div style="font-size:13px;font-weight:700">HEUTE</div><div style="font-size:24px;font-weight:700;margin-top:7px">18:00</div></div>
      <div style="padding:0 20px">
        <div style="border-top:var(--rule);padding-top:13px;display:flex;align-items:center;gap:12px;color:var(--warn);font-weight:700;font-size:14px"><span style="width:5px;height:18px;border-inline:var(--rule);border-color:var(--warn);transform:skew(-17deg)"></span>LETZTER ABHOLTAG</div>
        <div style="font:700 29px/1.1 var(--font-head);margin:10px 0">Leselampe</div>
        <div style="font-size:16px;color:var(--sub)">Kiosk West · Hermes</div>
        <div style="font-weight:700;color:var(--ac);padding:15px 0">Abholcode öffnen →</div>
        <div style="border-top:var(--hair);padding:15px 0">
          <b style="font-size:19px">Sneaker</b>
          <div style="margin-top:6px;font-size:15px">DHL · In Zustellung</div>
          <div style="color:var(--sub);font-size:14px;margin-top:5px">Heute erwartet · selbst notiert</div>
        </div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:85px 1fr;margin-top:12px">
      <div style="text-align:center;color:var(--onac);padding-top:10px;font-weight:700"><div style="font-size:13px">DI.</div><div style="font-size:28px">15.</div></div>
      <div style="margin:0 20px;border-top:var(--rule);padding:13px 0">
        <div style="font-size:14px;font-weight:650;color:var(--ac2)">ERSTATTUNG ERWARTET</div>
        <div style="font:700 32px var(--font-num);margin:7px 0;color:var(--ac2)">54,90 €</div>
        <div style="font-size:15px">Jeans · am 7.12. zurück</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:85px 1fr;margin-top:10px">
      <div style="text-align:center;color:var(--onac);padding-top:10px;font-weight:700"><div style="font-size:13px">MI.</div><div style="font-size:28px">16.</div></div>
      <div style="margin:0 20px;border-top:var(--rule);padding-top:13px">
        <div style="font-size:18px;font-weight:700">Wollpulli zurücksenden</div>
        <div style="font-size:15px;color:var(--warn);margin-top:5px">Letzter Tag laut deiner Notiz</div>
        <div style="border-top:var(--hair);padding-top:13px;margin-top:15px;font-size:18px;font-weight:700">Kaffeemühle</div>
        <div style="font-size:15px;color:var(--sub);margin-top:5px">UPS · Mittwoch erwartet</div>
      </div>
    </div>
  </div>
  <div style="position:absolute;bottom:31px;left:12px;right:12px;height:54px;background:var(--card);border:var(--rule);border-radius:var(--radius);display:grid;grid-template-columns:22fr 18fr 14fr 30fr 16fr;align-items:center;text-align:center;font-size:13px;font-weight:600">
    <span style="background:var(--tint);color:var(--ac);line-height:54px">Sendungen</span><span>Abholen</span><span style="background:var(--ac);color:var(--onac);font-size:31px;line-height:66px;margin:-6px 0;border-radius:var(--radius)">＋</span><span>Rücksendungen</span><span>Ich</span>
  </div>
</div>
```

### 2-a Lesefenster: Statt eines Formulars mit Tastatur öffnet sich unmittelbar ein großer Scanner mit alternativer Einfügefunktion und nachgelagerter Dienstbestätigung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--onac);height:401px;position:relative">
    <div style="padding:17px 26px 0;font-size:14px;font-weight:700;display:flex;justify-content:space-between"><span>9:41</span><span>5G</span></div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:28px 22px 0">
      <span style="font:650 27px var(--font-head)">Nummer scannen</span><span style="font-size:15px">Schließen</span>
    </div>
    <div style="font-size:15px;padding:13px 22px">Barcode in den Rahmen halten.</div>
    <div style="position:absolute;top:167px;left:24px;right:24px;height:146px">
      <div style="position:absolute;top:0;left:0;width:43px;height:32px;border-top:var(--rule);border-left:var(--rule);border-color:var(--onac)"></div>
      <div style="position:absolute;top:0;right:0;width:43px;height:32px;border-top:var(--rule);border-right:var(--rule);border-color:var(--onac)"></div>
      <div style="position:absolute;bottom:0;left:0;width:43px;height:32px;border-bottom:var(--rule);border-left:var(--rule);border-color:var(--onac)"></div>
      <div style="position:absolute;bottom:0;right:0;width:43px;height:32px;border-bottom:var(--rule);border-right:var(--rule);border-color:var(--onac)"></div>
      <div style="position:absolute;top:25px;left:25px;right:25px;padding:14px;background:var(--card);color:var(--ink);transform:rotate(-4deg)">
        <div style="font:700 12px var(--font);letter-spacing:2px">SENDUNGSNUMMER</div>
        <div style="font:700 26px var(--font-num);letter-spacing:2px;white-space:nowrap;overflow:hidden">ⅡⅠⅢⅠⅡⅠⅢⅡⅠⅡⅢⅠⅡⅠⅢ</div>
        <div style="font:600 15px var(--font-num);letter-spacing:1px">00340434161234567890</div>
      </div>
    </div>
    <div style="position:absolute;bottom:17px;left:22px;font-size:14px">Das Kamerabild bleibt auf deinem iPhone.</div>
  </div>
  <div style="padding:20px 22px">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <div style="font-size:16px;color:var(--sub)">Nummer kopiert?</div>
      <div style="padding:13px 20px;border:var(--rule);border-color:var(--ac);border-radius:var(--radius);font-weight:700;color:var(--ac)">Einfügen</div>
    </div>
    <div style="border-top:var(--rule);margin-top:20px;padding-top:18px">
      <div style="color:var(--ok);font-weight:700;font-size:14px">NUMMER GELESEN</div>
      <div style="font:700 23px var(--font-num);letter-spacing:.5px;margin:9px 0 20px">00340434161234567890</div>
      <div style="display:flex;align-items:center;justify-content:space-between">
        <div><div style="font-size:14px;color:var(--sub)">Paketdienst erkannt</div><div style="font:700 27px var(--font-head);margin-top:5px">DHL</div></div>
        <div style="padding:12px 0;color:var(--ac);font-weight:700">Ändern</div>
      </div>
      <div style="font-size:16px;color:var(--ac);font-weight:600;margin-top:16px">Namen ergänzen</div>
    </div>
  </div>
  <div style="position:absolute;bottom:39px;left:22px;right:22px;background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:18px;text-align:center;font-size:18px;font-weight:700">Sendung speichern</div>
</div>
```

### 2-b Nummer zuerst: Eine große bearbeitbare Nummernzeile, zwei gleichberechtigte Eingabewege und ein eigener Prüfbereich ersetzen den Stapel aus Formularfeldern.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:17px 26px 0;font-size:14px;font-weight:700;display:flex;justify-content:space-between"><span>9:41</span><span>5G</span></div>
  <div style="padding:27px 22px 0">
    <div style="display:flex;justify-content:space-between;font-size:15px;font-weight:650;color:var(--ac)"><span>Schließen</span><span>Manuell eingeben</span></div>
    <div style="font:700 39px/1.12 var(--font-head);margin-top:37px">Eine Sendung<br>hinzufügen.</div>
    <div style="display:grid;grid-template-columns:1.15fr 1fr;gap:10px;margin-top:26px">
      <div style="background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:19px 8px;text-align:center;font-size:17px;font-weight:700">Einfügen</div>
      <div style="border:var(--rule);border-color:var(--ac);color:var(--ac);border-radius:var(--radius);padding:17px 8px;text-align:center;font-size:17px;font-weight:700">Scannen</div>
    </div>
    <div style="margin-top:37px;font-size:14px;color:var(--sub);font-weight:600">SENDUNGSNUMMER</div>
    <div style="border-bottom:var(--rule);padding:13px 0;font:700 23px var(--font-num);letter-spacing:.4px;display:flex;align-items:center;justify-content:space-between">
      <span>1Z999AA10123456784</span><span style="color:var(--ac);font-weight:400">×</span>
    </div>
    <div style="padding:18px 0;display:flex;align-items:center;justify-content:space-between">
      <div style="font-size:15px;font-weight:650;color:var(--ok)">Muster erkannt</div>
      <div style="font-size:15px;color:var(--ac);font-weight:650">Nummer bearbeiten</div>
    </div>
  </div>
  <div style="margin-top:7px;background:var(--tint);padding:23px 22px;display:grid;grid-template-columns:1fr auto;align-items:center">
    <div>
      <div style="font-size:14px;font-weight:650;color:var(--sub)">PASST DER PAKETDIENST?</div>
      <div style="font:700 36px var(--font-head);margin-top:6px">UPS</div>
    </div>
    <div style="font-size:16px;font-weight:700;color:var(--ac)">Andere wählen</div>
  </div>
  <div style="padding:23px 22px">
    <div style="font-size:15px;color:var(--sub)">Name, falls du möchtest</div>
    <div style="border-bottom:var(--hair);padding:11px 0;font-size:19px;font-weight:600">Kaffeemühle</div>
    <div style="font-size:14px;line-height:1.45;color:var(--sub);margin-top:19px">Zum Speichern ist kein Konto nötig. Du kannst den Namen später ändern.</div>
  </div>
  <div style="position:absolute;bottom:39px;left:22px;right:22px;display:flex;align-items:center;justify-content:space-between">
    <span style="font-size:15px;font-weight:600;color:var(--sub)">1 neue Sendung</span>
    <span style="background:var(--ac);color:var(--onac);padding:18px 25px;border-radius:var(--radius);font-size:18px;font-weight:700">Speichern →</span>
  </div>
</div>
```

**Wichtiger Produktwiderspruch:** Die Drei-Tipp-Grenze ist bei eindeutig erkanntem Dienst im Normalfall plausibel. Sie ist nicht universell haltbar. Eine erstmalige Kamerafreigabe, ein mehrdeutiges Nummernmuster oder eine manuelle Korrektur können zusätzliche Interaktionen erfordern. Die korrekte Dienstauswahl hat Vorrang vor der Tippzahl.

### 3-a Sendungsprotokoll: Eine große Statusaussage und ein nach Uhrzeiten gesetztes Ereignisprotokoll ersetzen Statuskarte, Kartenplatzhalter und Punkt-Zeitleiste.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:17px 26px 0;font-size:14px;font-weight:700;display:flex;justify-content:space-between"><span>9:41</span><span>5G</span></div>
  <div style="padding:28px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;font-weight:650;font-size:15px;color:var(--ac)"><span>← Sendungen</span><span>Bearbeiten</span></div>
    <div style="margin-top:29px;display:flex;align-items:baseline;justify-content:space-between;border-bottom:var(--rule);padding-bottom:12px">
      <span style="font:700 29px var(--font-head)">Sneaker</span><span style="font-weight:700;font-size:18px">DHL</span>
    </div>
    <div style="font:600 16px var(--font-num);margin-top:12px;display:flex;justify-content:space-between"><span>00340434161234567890</span><span style="color:var(--ac);font-size:14px">Kopieren</span></div>
    <div style="margin-top:27px;display:flex;align-items:center;gap:13px;color:var(--ac);font-size:14px;font-weight:700">
      <span style="width:5px;height:19px;border-inline:var(--rule);border-color:var(--ac);transform:skew(-17deg)"></span>LETZTER EINGETRAGENER STAND
    </div>
    <div style="font:700 39px/1.1 var(--font-head);margin:11px 0">In Zustellung</div>
    <div style="color:var(--sub);font-size:16px;line-height:1.5">Heute erwartet · von dir eingetragen<br>Zuletzt geändert um 08:14 Uhr</div>
    <div style="margin-top:19px;display:flex;align-items:center;gap:18px">
      <div style="padding:15px 18px;background:var(--ac);color:var(--onac);border-radius:var(--radius);font-weight:700;font-size:16px">Stand ändern</div>
      <div style="color:var(--ac);font-size:15px;font-weight:650">Erinnerung</div>
    </div>
    <div style="margin-top:31px;border-bottom:var(--rule);padding-bottom:9px;font:650 24px var(--font-head)">Verlauf</div>
    <div style="display:grid;grid-template-columns:76px 1fr;gap:12px;padding:14px 0;border-bottom:var(--hair)">
      <div style="font:700 19px var(--font-num);color:var(--ac)">08:14</div><div><b style="font-size:17px">In Zustellung</b><div style="font-size:14px;color:var(--sub);margin-top:4px">Mo. 14.12. · selbst eingetragen</div></div>
    </div>
    <div style="display:grid;grid-template-columns:76px 1fr;gap:12px;padding:14px 0;border-bottom:var(--hair)">
      <div style="font:650 19px var(--font-num)">05:02</div><div><b style="font-size:17px">Im Zustellzentrum</b><div style="font-size:14px;color:var(--sub);margin-top:4px">Mo. 14.12. · selbst eingetragen</div></div>
    </div>
    <div style="display:grid;grid-template-columns:76px 1fr;gap:12px;padding:14px 0">
      <div style="font:650 19px var(--font-num)">22:40</div><div><b style="font-size:17px">Im Paketzentrum</b><div style="font-size:14px;color:var(--sub);margin-top:4px">So. 13.12. · selbst eingetragen</div></div>
    </div>
  </div>
  <div style="position:absolute;bottom:39px;left:22px;right:22px;border-top:var(--rule);padding-top:17px;display:flex;justify-content:space-between;color:var(--ac);font-size:17px;font-weight:700"><span>Beim Paketdienst ansehen</span><span>↗</span></div>
</div>
```

### 3-b Statussatz: Ein zweigeteilter Statusbereich mit direkt auswählbaren Folgezuständen und einer horizontalen Tageschronik ersetzt die vertikale Standard-Detailseite.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--onac);padding:17px 22px 25px">
    <div style="display:flex;justify-content:space-between;font-weight:700;font-size:14px;padding:0 4px"><span>9:41</span><span>5G</span></div>
    <div style="display:flex;justify-content:space-between;margin-top:29px;font-size:15px"><span>← Zurück</span><span>Bearbeiten</span></div>
    <div style="margin-top:30px;font-size:17px;font-weight:600">Sneaker · DHL</div>
    <div style="font:700 42px/1.08 var(--font-head);margin-top:9px">In Zustellung.</div>
    <div style="margin-top:12px;font-size:16px;line-height:1.45">Heute erwartet.<br>Termin und Stand von dir eingetragen.</div>
    <div style="margin-top:22px;border-top:var(--hair);padding-top:14px;display:flex;justify-content:space-between;font:600 15px var(--font-num)">
      <span>00340434161234567890</span><span>Kopieren</span>
    </div>
  </div>
  <div style="padding:23px 22px">
    <div style="font:650 24px var(--font-head)">Stand aktualisieren</div>
    <div style="margin-top:13px;display:grid;grid-template-columns:1fr 1fr;gap:10px">
      <div style="padding:15px 7px;background:var(--ac);color:var(--onac);border-radius:var(--radius);font-size:16px;text-align:center;font-weight:700">Zugestellt</div>
      <div style="padding:13px 7px;border:var(--rule);border-color:var(--ac);border-radius:var(--radius);color:var(--ac);font-size:16px;text-align:center;font-weight:700">Abholbereit</div>
    </div>
    <div style="margin-top:16px;display:flex;justify-content:space-between;font-size:15px;font-weight:650;color:var(--ac)"><span>Anderer Stand</span><span>Erinnerung</span></div>
    <div style="margin-top:34px;font:650 24px var(--font-head)">Deine Einträge</div>
    <div style="display:grid;grid-template-columns:1fr 2fr;gap:14px;margin-top:16px">
      <div>
        <div style="border-bottom:var(--rule);padding:0 0 8px;font-size:15px;font-weight:700">So. 13.</div>
        <div style="font:700 19px var(--font-num);margin-top:13px">22:40</div>
        <div style="font-size:14px;line-height:1.4;margin-top:5px;color:var(--sub)">Im Paket&shy;zentrum</div>
      </div>
      <div>
        <div style="border-bottom:var(--rule);border-color:var(--ac);padding:0 0 8px;font-size:15px;font-weight:700;color:var(--ac)">Mo. 14. Dezember</div>
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px">
          <div><div style="font:700 19px var(--font-num);margin-top:13px">05:02</div><div style="font-size:14px;line-height:1.4;margin-top:5px;color:var(--sub)">Im Zustell&shy;zentrum</div></div>
          <div><div style="font:700 19px var(--font-num);margin-top:13px;color:var(--ac)">08:14</div><div style="font-size:14px;line-height:1.4;margin-top:5px;font-weight:700">In Zustellung</div></div>
        </div>
      </div>
    </div>
  </div>
  <div style="position:absolute;bottom:39px;left:22px;right:22px;background:var(--tint);padding:18px 14px;font-size:17px;font-weight:700;display:flex;justify-content:space-between;color:var(--ac)"><span>Beim Paketdienst ansehen</span><span>↗</span></div>
</div>
```

### 4-a Vorzeigefläche: Der Abholcode ist das Hauptobjekt einer eigenen Seite, während Ort, Frist und Erinnerung den Sendungsverlauf vollständig ersetzen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:17px 26px 0;font-size:14px;font-weight:700;display:flex;justify-content:space-between"><span>9:41</span><span>5G</span></div>
  <div style="padding:27px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline"><span style="font:700 34px var(--font-head)">Abholen</span><span style="font-size:15px;font-weight:650;color:var(--ac)">Bearbeiten</span></div>
    <div style="margin-top:17px;border-top:var(--rule);padding-top:15px;display:flex;align-items:center;justify-content:space-between"><b style="font-size:20px">Leselampe</b><span style="font-size:16px;color:var(--sub)">Hermes</span></div>
  </div>
  <div style="background:var(--card);margin-top:20px;padding:24px 22px 21px;border-top:var(--hair);border-bottom:var(--hair)">
    <div style="display:flex;justify-content:space-between;align-items:center"><span style="font-size:14px;font-weight:700;letter-spacing:1px;color:var(--sub)">ABHOLCODE</span><span style="font-size:15px;font-weight:650;color:var(--ac)">Ausblenden</span></div>
    <div style="font:750 65px/1.16 var(--font-num);font-variant-numeric:tabular-nums;letter-spacing:2px;margin:17px 0 12px">481 206</div>
    <div style="font-size:14px;color:var(--sub)">Von dir eingetragen · Hinweise des Dienstes beachten</div>
  </div>
  <div style="padding:23px 22px">
    <div style="font-size:14px;color:var(--warn);font-weight:700;display:flex;align-items:center;gap:12px">
      <span style="width:5px;height:18px;border-inline:var(--rule);border-color:var(--warn);transform:skew(-17deg)"></span>LETZTER ABHOLTAG
    </div>
    <div style="font:700 30px var(--font-head);margin-top:8px">Heute bis 18 Uhr</div>
    <div style="font-size:14px;color:var(--sub);margin-top:7px">Montag, 14. Dezember · deine Angabe</div>
    <div style="margin-top:20px;border-top:var(--hair);padding-top:17px;display:flex;justify-content:space-between;align-items:center">
      <div><b style="font-size:20px">Kiosk West</b><div style="font-size:16px;line-height:1.4;margin-top:6px;color:var(--sub)">Marktstraße 8<br>50667 Köln</div></div>
      <span style="font-size:16px;font-weight:700;color:var(--ac)">Route ↗</span>
    </div>
    <div style="margin-top:18px;border-top:var(--hair);padding:15px 0;display:flex;justify-content:space-between;font-size:15px">
      <span>Erinnerung um 16 Uhr</span><b style="color:var(--ac)">Ändern</b>
    </div>
    <div style="background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:17px;text-align:center;font-size:17px;font-weight:700;margin-top:5px">Als abgeholt markieren</div>
  </div>
  <div style="position:absolute;bottom:31px;left:12px;right:12px;height:54px;background:var(--card);border:var(--rule);border-radius:var(--radius);display:grid;grid-template-columns:22fr 18fr 14fr 30fr 16fr;align-items:center;text-align:center;font-size:13px;font-weight:600">
    <span>Sendungen</span><span style="background:var(--tint);color:var(--ac);line-height:54px">Abholen</span><span style="background:var(--ac);color:var(--onac);font-size:31px;line-height:66px;margin:-6px 0;border-radius:var(--radius)">＋</span><span>Rücksendungen</span><span>Ich</span>
  </div>
</div>
```

### 4-b Abholrunde: Eine nach Abholorten gegliederte Erledigungsliste mit aufklappbarem Großcode ersetzt die Detailansicht einer einzelnen Sendung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:17px 26px 0;font-size:14px;font-weight:700;display:flex;justify-content:space-between"><span>9:41</span><span>5G</span></div>
  <div style="padding:28px 22px 0">
    <div style="font-size:14px;font-weight:700;color:var(--ac);letter-spacing:1px">ABHOLEN</div>
    <div style="font:700 35px/1.12 var(--font-head);margin-top:9px">Zwei Stopps.<br>Drei Pakete.</div>
    <div style="border-bottom:var(--rule);margin-top:24px;padding-bottom:10px;display:flex;align-items:baseline;justify-content:space-between">
      <div style="font-size:20px;font-weight:700">Kiosk West</div><div style="color:var(--warn);font-size:15px;font-weight:700">Heute bis 18 Uhr</div>
    </div>
    <div style="font-size:15px;color:var(--sub);line-height:1.5;margin:10px 0">Marktstraße 8, Köln<br>Erinnerung: 16 Uhr · <b style="color:var(--ac)">Ändern</b></div>
  </div>
  <div style="margin:14px 0 0 22px;padding:17px 22px 18px 15px;background:var(--ink);color:var(--onac)">
    <div style="display:flex;justify-content:space-between;font-size:15px;font-weight:650"><span>Leselampe · Hermes</span><span>Schließen</span></div>
    <div style="font:750 53px var(--font-num);letter-spacing:2px;margin-top:13px">481 206</div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:12px"><span style="font-size:13px">Eigener Abholcode</span><span style="padding:11px 15px;border:var(--hair);border-color:var(--onac);border-radius:var(--radius);font-weight:650;font-size:15px">Abgeholt</span></div>
  </div>
  <div style="padding:0 22px">
    <div style="display:flex;justify-content:space-between;align-items:center;padding:17px 0">
      <div><b style="font-size:17px">Handyhülle</b><div style="font-size:14px;color:var(--sub);margin-top:5px">Hermes · bis 16.12.</div></div>
      <b style="font-size:15px;color:var(--ac)">Code zeigen</b>
    </div>
    <div style="border-top:var(--rule);margin-top:10px;padding-top:16px">
      <div style="display:flex;justify-content:space-between;align-items:baseline"><b style="font-size:20px">Filiale am Ring</b><b style="font-size:15px">Bis Do. 17.12.</b></div>
      <div style="font-size:15px;color:var(--sub);margin-top:6px">Ringstraße 22, Köln</div>
      <div style="display:flex;justify-content:space-between;align-items:center;margin-top:16px">
        <div><b style="font-size:17px">Notizbuch</b><div style="font-size:14px;margin-top:5px;color:var(--sub)">DHL · kein Code notiert</div></div>
        <b style="font-size:15px;color:var(--ac)">Ergänzen</b>
      </div>
      <div style="font-size:15px;color:var(--ac);margin-top:14px;font-weight:650">Erinnerung einrichten</div>
    </div>
  </div>
  <div style="position:absolute;bottom:31px;left:12px;right:12px;height:54px;background:var(--card);border:var(--rule);border-radius:var(--radius);display:grid;grid-template-columns:22fr 18fr 14fr 30fr 16fr;align-items:center;text-align:center;font-size:13px;font-weight:600">
    <span>Sendungen</span><span style="background:var(--tint);color:var(--ac);line-height:54px">Abholen</span><span style="background:var(--ac);color:var(--onac);font-size:31px;line-height:66px;margin:-6px 0;border-radius:var(--radius)">＋</span><span>Rücksendungen</span><span>Ich</span>
  </div>
</div>
```

**Fachliche Einschränkung:** Ein numerischer Code ist kein allgemeingültiger Ersatz für Original-QR-Code, Ausweis, dynamischen Abholcode oder die App eines Paketdienstes. Die Oberfläche darf nur tatsächlich hinterlegte Nachweise anzeigen. Ich würde keine Aussage wie „Damit kannst du jedes Paket abholen“ freigeben.

### 5-a Offene Rechnung: Statt eines Zustellarchivs stehen ein offener Gesamtbetrag, eine getrennte Rücksendefrist und ein nach Erstattungsterminen geordnetes Geldbuch im Mittelpunkt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:17px 26px 0;font-size:14px;font-weight:700;display:flex;justify-content:space-between"><span>9:41</span><span>5G</span></div>
  <div style="padding:28px 22px 0">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <span style="font:700 27px var(--font-head)">Rücksendungen</span><span style="color:var(--ac);font-size:15px;font-weight:650">Erledigt</span>
    </div>
    <div style="margin-top:23px;border-top:var(--rule);padding-top:17px">
      <div style="font-size:15px;font-weight:650;color:var(--ac2)">NOCH OFFEN</div>
      <div style="font:750 53px/1.14 var(--font-num);letter-spacing:-2px;color:var(--ac2);margin-top:5px">84,90 €</div>
      <div style="font-size:15px;color:var(--sub);margin-top:8px">2 abgeschickte Rücksendungen</div>
    </div>
  </div>
  <div style="margin-top:23px;padding:17px 22px;background:var(--tint)">
    <div style="display:flex;align-items:center;gap:12px;font-size:14px;color:var(--warn);font-weight:700">
      <span style="width:5px;height:17px;border-inline:var(--rule);border-color:var(--warn);transform:skew(-17deg)"></span>NOCH ZURÜCKSCHICKEN
    </div>
    <div style="display:flex;align-items:baseline;justify-content:space-between;margin-top:11px"><b style="font-size:20px">Wollpulli</b><b style="font-size:17px">Bis Mi. 16.12.</b></div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:13px;font-size:15px"><span style="color:var(--sub)">Erinnerung: morgen</span><b style="color:var(--ac)">Abgeschickt →</b></div>
  </div>
  <div style="padding:22px">
    <div style="font:650 24px var(--font-head);padding-bottom:10px;border-bottom:var(--rule)">Geld ausstehend</div>
    <div style="padding:15px 0;border-bottom:var(--hair)">
      <div style="display:flex;justify-content:space-between;font-size:19px;font-weight:700"><span>Jeans</span><span style="font-family:var(--font-num)">54,90 €</span></div>
      <div style="font-size:15px;color:var(--sub);margin-top:6px">Abgeschickt am 7. Dezember</div>
      <div style="display:flex;justify-content:space-between;font-size:15px;align-items:baseline;margin-top:9px"><span>Bis morgen erwartet</span><b style="color:var(--ac)">Erhalten</b></div>
    </div>
    <div style="padding:15px 0;border-bottom:var(--hair)">
      <div style="display:flex;justify-content:space-between;font-size:19px;font-weight:700"><span>Schal</span><span style="font-family:var(--font-num)">30,00 €</span></div>
      <div style="font-size:15px;color:var(--sub);margin-top:6px">Abgeschickt am 10. Dezember</div>
      <div style="display:flex;justify-content:space-between;font-size:15px;align-items:baseline;margin-top:9px"><span>Bis 21.12. erwartet</span><b style="color:var(--ac)">Erhalten</b></div>
    </div>
    <div style="margin-top:13px;font-size:13px;line-height:1.4;color:var(--sub)">Fristen und Beträge nach deinen Angaben.</div>
  </div>
  <div style="position:absolute;bottom:31px;left:12px;right:12px;height:54px;background:var(--card);border:var(--rule);border-radius:var(--radius);display:grid;grid-template-columns:22fr 18fr 14fr 30fr 16fr;align-items:center;text-align:center;font-size:13px;font-weight:600">
    <span>Sendungen</span><span>Abholen</span><span style="background:var(--ac);color:var(--onac);font-size:31px;line-height:66px;margin:-6px 0;border-radius:var(--radius)">＋</span><span style="background:var(--tint);color:var(--ac);line-height:54px">Rücksendungen</span><span>Ich</span>
  </div>
</div>
```

### 5-b Geldverteilung: Eine proportional geteilte Betragsleiste und ein nach Handlungsbedarf aufgebautes Fristenregister ersetzen die chronologische Archivliste.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--onac);padding:17px 22px 23px">
    <div style="padding:0 4px;font-size:14px;font-weight:700;display:flex;justify-content:space-between"><span>9:41</span><span>5G</span></div>
    <div style="margin-top:28px;display:flex;justify-content:space-between;align-items:baseline"><span style="font:650 26px var(--font-head)">Rücksendungen</span><span style="font-size:15px">Erledigt</span></div>
    <div style="margin-top:24px;font-size:16px">Du wartest noch auf</div>
    <div style="font:750 49px var(--font-num);letter-spacing:-2px;margin-top:4px">84,90 €</div>
    <div style="display:flex;height:19px;gap:4px;margin-top:17px">
      <div style="flex:549;background:var(--onac)"></div><div style="flex:300;background:var(--line)"></div>
    </div>
    <div style="display:flex;justify-content:space-between;font-size:14px;font-weight:600;margin-top:9px"><span>Jeans · 54,90 €</span><span>Schal · 30,00 €</span></div>
  </div>
  <div style="padding:22px">
    <div style="font:650 26px var(--font-head)">Was ist wann zu tun?</div>
    <div style="font-size:14px;color:var(--sub);margin-top:8px">Termine nach deinen Angaben</div>
    <div style="margin-top:19px;border-top:var(--rule);display:grid;grid-template-columns:74px 1fr;gap:13px;padding:15px 0">
      <div style="font-weight:700;color:var(--ac2)"><div style="font-size:27px">15.</div><div style="font-size:14px">DEZ.</div></div>
      <div><div style="font-size:18px;font-weight:700">Erstattung prüfen</div><div style="font-size:15px;color:var(--sub);margin-top:6px">Jeans · am 7.12. abgeschickt</div><div style="font-size:15px;color:var(--ac);font-weight:650;margin-top:11px">54,90 € erhalten</div></div>
    </div>
    <div style="border-top:var(--hair);display:grid;grid-template-columns:74px 1fr;gap:13px;padding:15px 0">
      <div style="font-weight:700;color:var(--warn)"><div style="font-size:27px">16.</div><div style="font-size:14px">DEZ.</div></div>
      <div><div style="font-size:18px;font-weight:700">Wollpulli zurückgeben</div><div style="font-size:15px;color:var(--sub);margin-top:6px">Letzter Rücksendetag</div><div style="font-size:15px;color:var(--ac);font-weight:650;margin-top:11px">Als abgeschickt markieren</div></div>
    </div>
    <div style="border-top:var(--hair);display:grid;grid-template-columns:74px 1fr;gap:13px;padding:15px 0">
      <div style="font-weight:700"><div style="font-size:27px">21.</div><div style="font-size:14px">DEZ.</div></div>
      <div><div style="font-size:18px;font-weight:700">Erstattung prüfen</div><div style="font-size:15px;color:var(--sub);margin-top:6px">Schal · am 10.12. abgeschickt</div><div style="font-size:15px;color:var(--ac);font-weight:650;margin-top:11px">30,00 € erhalten</div></div>
    </div>
  </div>
  <div style="position:absolute;bottom:31px;left:12px;right:12px;height:54px;background:var(--card);border:var(--rule);border-radius:var(--radius);display:grid;grid-template-columns:22fr 18fr 14fr 30fr 16fr;align-items:center;text-align:center;font-size:13px;font-weight:600">
    <span>Sendungen</span><span>Abholen</span><span style="background:var(--ac);color:var(--onac);font-size:31px;line-height:66px;margin:-6px 0;border-radius:var(--radius)">＋</span><span style="background:var(--tint);color:var(--ac);line-height:54px">Rücksendungen</span><span>Ich</span>
  </div>
</div>
```

Die Betragsleiste in 5-b ist rechnerisch proportional zu den beiden offenen Beträgen. Sie ist kein vermeintlicher Fortschritt und suggeriert insbesondere nicht, dass eine Erstattung bereits unterwegs sei.

### 6-a Mein Datenbestand: Eine lokale Bestandsübersicht und ein offengelegter Datenfluss ersetzen das Premium-Werbebanner und die kontoorientierte Einstellungsseite.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:17px 26px 0;font-size:14px;font-weight:700;display:flex;justify-content:space-between"><span>9:41</span><span>5G</span></div>
  <div style="padding:27px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <span style="font:700 35px var(--font-head)">Ich</span><span style="font-size:16px;color:var(--ac);font-weight:650">Hilfe</span>
    </div>
    <div style="border-top:var(--rule);margin-top:16px;padding-top:20px">
      <div style="font-size:14px;font-weight:700;color:var(--sub)">DEIN IPHONE · KEIN KONTO</div>
      <div style="font:700 30px/1.15 var(--font-head);margin-top:12px">Deine Daten<br>bleiben bei dir.</div>
      <div style="font-size:16px;line-height:1.45;margin-top:11px">Namen, Notizen, Beträge und Abholcodes sind auf diesem Gerät gespeichert.</div>
    </div>
  </div>
  <div style="margin-top:20px;background:var(--tint);padding:17px 22px">
    <div style="display:flex;justify-content:space-between;align-items:baseline"><b style="font-size:17px">Automatische Abfrage</b><b style="font-size:15px;color:var(--sub)">Aus</b></div>
    <div style="font-size:15px;color:var(--sub);line-height:1.4;margin-top:8px">Bei aktivierter Abfrage werden Nummer und Paketdienst übermittelt.</div>
    <div style="margin-top:12px;font-size:15px;font-weight:700;color:var(--ac)">Datenblatt lesen →</div>
  </div>
  <div style="padding:21px 22px">
    <div style="display:flex;justify-content:space-between;align-items:baseline;border-bottom:var(--rule);padding-bottom:13px">
      <span style="font:650 23px var(--font-head)">Gratis</span><span style="font-size:16px;font-weight:650">3 von 5 offen</span>
    </div>
    <div style="padding:15px 0;border-bottom:var(--hair);display:flex;justify-content:space-between;font-size:16px;font-weight:600"><span>Plus ansehen</span><span style="color:var(--ac)">Ab 9,99 €/Jahr</span></div>
    <div style="padding:15px 0;border-bottom:var(--hair);display:flex;justify-content:space-between;font-size:16px;font-weight:600"><span>Erinnerungen</span><span style="color:var(--ac)">Verwalten</span></div>
    <div style="padding:15px 0;border-bottom:var(--hair);display:flex;justify-content:space-between;font-size:16px;font-weight:600"><span>Archiv</span><span style="color:var(--sub)">12 Sendungen</span></div>
    <div style="padding:15px 0;border-bottom:var(--hair);display:flex;justify-content:space-between;font-size:16px;font-weight:600"><span>Sprache</span><span style="color:var(--sub)">Deutsch</span></div>
    <div style="padding:15px 0;display:flex;justify-content:space-between;font-size:15px;color:var(--ac);font-weight:650"><span>Käufe wiederherstellen</span><span>Rechtliches</span></div>
  </div>
  <div style="position:absolute;bottom:31px;left:12px;right:12px;height:54px;background:var(--card);border:var(--rule);border-radius:var(--radius);display:grid;grid-template-columns:22fr 18fr 14fr 30fr 16fr;align-items:center;text-align:center;font-size:13px;font-weight:600">
    <span>Sendungen</span><span>Abholen</span><span style="background:var(--ac);color:var(--onac);font-size:31px;line-height:66px;margin:-6px 0;border-radius:var(--radius)">＋</span><span>Rücksendungen</span><span style="background:var(--tint);color:var(--ac);line-height:54px">Ich</span>
  </div>
</div>
```

### 6-b Erinnerungsregie: Eine direkt bedienbare Übersicht der vier Erinnerungsarten mit nachgeordnetem Abo- und Datenbereich ersetzt die Sammlung generischer Einstellungslinks.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:17px 26px 0;font-size:14px;font-weight:700;display:flex;justify-content:space-between"><span>9:41</span><span>5G</span></div>
  <div style="padding:27px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline"><span style="font:700 32px var(--font-head)">Ich</span><span style="font-size:15px;color:var(--ac);font-weight:650">Hilfe &amp; Kontakt</span></div>
    <div style="font:700 30px/1.14 var(--font-head);margin-top:27px">Woran soll ich<br>dich erinnern?</div>
    <div style="font-size:15px;color:var(--sub);margin-top:11px">Lokale Mitteilungen sind erlaubt.</div>
    <div style="margin-top:20px;border-top:var(--rule)">
      <div style="display:grid;grid-template-columns:1fr 110px;align-items:center;padding:13px 0;border-bottom:var(--hair)">
        <div><b style="font-size:17px">Liefertag</b><div style="font-size:14px;color:var(--sub);margin-top:4px">Am erwarteten Tag</div></div><b style="font-size:17px;color:var(--ac);text-align:right">08:00 Uhr</b>
      </div>
      <div style="display:grid;grid-template-columns:1fr 110px;align-items:center;padding:13px 0;border-bottom:var(--hair)">
        <div><b style="font-size:17px">Abholfrist</b><div style="font-size:14px;color:var(--sub);margin-top:4px">Vor Fristende</div></div><b style="font-size:17px;color:var(--ac);text-align:right">2 Stunden</b>
      </div>
      <div style="display:grid;grid-template-columns:1fr 110px;align-items:center;padding:13px 0;border-bottom:var(--hair)">
        <div><b style="font-size:17px">Rücksendefrist</b><div style="font-size:14px;color:var(--sub);margin-top:4px">Vor dem letzten Tag</div></div><b style="font-size:17px;color:var(--ac);text-align:right">1 Tag</b>
      </div>
      <div style="display:grid;grid-template-columns:1fr 110px;align-items:center;padding:13px 0;border-bottom:var(--rule)">
        <div><b style="font-size:17px">Erstattung</b><div style="font-size:14px;color:var(--sub);margin-top:4px">Am erwarteten Termin</div></div><b style="font-size:17px;color:var(--ac);text-align:right">10:00 Uhr</b>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:17px;font-size:16px;font-weight:650"><span>Archiv</span><span style="color:var(--ac)">Öffnen →</span></div>
    <div style="display:flex;justify-content:space-between;margin-top:18px;font-size:16px;font-weight:650"><span>Sprache</span><span style="color:var(--ac)">Deutsch</span></div>
  </div>
  <div style="background:var(--tint);margin-top:22px;padding:17px 22px">
    <div style="display:flex;justify-content:space-between;align-items:baseline"><b style="font-size:18px">Gratis · 3 von 5</b><b style="font-size:16px;color:var(--ac)">Plus ansehen</b></div>
    <div style="margin-top:13px;display:flex;justify-content:space-between;font-size:14px;font-weight:650;color:var(--ac)"><span>Daten &amp; Datenschutz</span><span>Käufe wiederherstellen</span></div>
    <div style="font-size:14px;color:var(--sub);margin-top:12px">Kein Konto · keine Werbung</div>
  </div>
  <div style="position:absolute;bottom:31px;left:12px;right:12px;height:54px;background:var(--card);border:var(--rule);border-radius:var(--radius);display:grid;grid-template-columns:22fr 18fr 14fr 30fr 16fr;align-items:center;text-align:center;font-size:13px;font-weight:600">
    <span>Sendungen</span><span>Abholen</span><span style="background:var(--ac);color:var(--onac);font-size:31px;line-height:66px;margin:-6px 0;border-radius:var(--radius)">＋</span><span>Rücksendungen</span><span style="background:var(--tint);color:var(--ac);line-height:54px">Ich</span>
  </div>
</div>
```

### 7-a Erst benutzen: Der Einstieg beginnt mit dem kostenlosen Produkt und einer echten ersten Handlung, während Plus als nachgeordnete, vollständig bepreiste Wahl erscheint.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:17px 26px 0;font-size:14px;font-weight:700;display:flex;justify-content:space-between"><span>9:41</span><span>5G</span></div>
  <div style="padding:28px 22px 0">
    <div style="display:flex;align-items:center;gap:13px">
      <span style="width:5px;height:22px;border-inline:var(--rule);border-color:var(--ac);transform:skew(-17deg)"></span>
      <b style="font-size:17px;letter-spacing:1px">PAKETLOTSE</b>
    </div>
    <div style="font:700 37px/1.1 var(--font-head);margin-top:28px">Was kommt?<br>Was muss zurück?</div>
    <div style="font-size:17px;line-height:1.45;margin-top:15px">Sendungen, Abholfristen und Rückgaben an einem Ort.</div>
    <div style="border-top:var(--rule);margin-top:22px;padding-top:17px">
      <div style="font:700 25px var(--font-head)">Gratis anfangen</div>
      <div style="font-size:16px;line-height:1.45;margin-top:8px">Bis zu 5 offene Sendungen. Kein Konto, keine Werbung, kein Probeabo nötig.</div>
      <div style="padding:17px 12px;background:var(--ac);color:var(--onac);border-radius:var(--radius);font-size:17px;font-weight:700;text-align:center;margin-top:17px">Erste Sendung hinzufügen →</div>
    </div>
  </div>
  <div style="margin-top:23px;background:var(--tint);padding:19px 22px">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <span style="font:700 23px var(--font-head)">Paketlotse Plus</span><span style="font-size:14px;color:var(--sub)">Freiwillig</span>
    </div>
    <div style="font-size:15px;line-height:1.4;margin-top:9px">Unbegrenzt viele Sendungen und die Summe ausstehender Erstattungen.</div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:17px">
      <b style="font-size:19px;font-family:var(--font-num)">9,99 € / Jahr</b><span style="font-size:15px;font-weight:650">1,99 € / Monat</span>
    </div>
    <div style="font-size:14px;color:var(--sub);margin-top:9px;line-height:1.4">Jahresabo: bei Berechtigung 7 Tage gratis, danach 9,99 € jährlich.</div>
    <div style="font-size:16px;font-weight:700;color:var(--ac);margin-top:14px">Angebote ansehen →</div>
  </div>
  <div style="padding:17px 22px 0">
    <div style="font-size:14px;line-height:1.4;color:var(--sub)">Abos verlängern sich automatisch bis zur Kündigung. Verwaltung im App Store.</div>
    <div style="display:flex;justify-content:space-between;margin-top:17px;font-size:14px;font-weight:650;color:var(--ac)"><span>Datenschutz</span><span>Nutzungsbedingungen</span></div>
    <div style="margin-top:15px;display:flex;justify-content:space-between;font-size:14px;font-weight:650;color:var(--ac)"><span>Käufe wiederherstellen</span><span>Überspringen</span></div>
  </div>
</div>
```

### 7-b Preistafel: Ein sachlicher Vergleich von Gratis, Jahr und Monat mit offen ausgewiesenem Folgepreis ersetzt die bilddominierte Premium-Einstiegsseite.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:17px 26px 0;font-size:14px;font-weight:700;display:flex;justify-content:space-between"><span>9:41</span><span>5G</span></div>
  <div style="padding:26px 22px 0">
    <div style="display:flex;justify-content:space-between;font-size:15px;font-weight:650"><span>Paketlotse Plus</span><span style="color:var(--ac)">Schließen</span></div>
    <div style="font:700 34px/1.12 var(--font-head);margin-top:27px">Mehr als fünf<br>Sendungen?</div>
    <div style="font-size:16px;line-height:1.45;margin-top:12px">Mit Plus behältst du alle im Blick und siehst, wie viel Geld noch offen ist.</div>
    <div style="margin-top:21px;border-top:var(--rule);font-size:15px">
      <div style="display:grid;grid-template-columns:1fr 73px 82px;padding:11px 0;border-bottom:var(--hair);font-weight:700"><span></span><span>Gratis</span><span style="color:var(--ac)">Plus</span></div>
      <div style="display:grid;grid-template-columns:1fr 73px 82px;padding:12px 0;border-bottom:var(--hair)"><span>Offene Sendungen</span><b>5</b><b style="color:var(--ac)">Beliebig</b></div>
      <div style="display:grid;grid-template-columns:1fr 73px 82px;padding:12px 0;border-bottom:var(--hair)"><span>Abholfristen</span><b>Ja</b><b style="color:var(--ac)">Ja</b></div>
      <div style="display:grid;grid-template-columns:1fr 73px 82px;padding:12px 0;border-bottom:var(--rule)"><span>Erstattungssumme</span><b>Nein</b><b style="color:var(--ac)">Ja</b></div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:19px;background:var(--tint);border:var(--rule);border-color:var(--ac);border-radius:var(--radius);padding:14px">
      <div><b style="font-size:18px">Jährlich</b><div style="font-size:14px;margin-top:5px;color:var(--ac);font-weight:650">7 Tage gratis</div></div>
      <div style="font:750 23px var(--font-num);color:var(--ac)">9,99 €</div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:15px 14px;border-bottom:var(--hair)"><span style="font-size:17px;font-weight:650">Monatlich</span><span style="font:700 20px var(--font-num)">1,99 €</span></div>
    <div style="font-size:14px;line-height:1.4;color:var(--sub);margin-top:14px">Ausgewählt: 7 Tage kostenlos, danach 9,99 € pro Jahr. Automatische Verlängerung bis zur Kündigung im App Store.</div>
    <div style="background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:17px 8px;text-align:center;font-weight:700;font-size:17px;margin-top:15px">7 Tage kostenlos testen</div>
    <div style="font-size:16px;color:var(--ac);font-weight:700;text-align:center;padding:15px 0">Mit Gratis fortfahren</div>
    <div style="display:flex;justify-content:space-between;font-size:13px;color:var(--ac);font-weight:650;border-top:var(--hair);padding-top:15px"><span>Wiederherstellen</span><span>Datenschutz</span><span>Bedingungen</span></div>
  </div>
</div>
```

**Strenges Urteil zur Bezahlseite:**

- 7-a ist der bessere Einstieg. 7-b ist die bessere eigentliche Kaufseite. Ich würde sie nicht als Alternativen für denselben Zeitpunkt behandeln.
- Die sieben Gratistage sind hier beispielhaft dem Jahresabo zugeordnet. Das ist eine **Entwurfsannahme**, keine bestätigte Store-Konfiguration. 7-b zeigt einen für das Probeabo berechtigten Nutzer.
- Der Jahrespreis entspricht rechnerisch rund **0,83 € pro Monat**. Zwölf Monatszahlungen kosten **23,88 €**. Der Jahrespreis liegt damit rund **58 %** darunter. Diese Rechnung ist sicher; die wirtschaftliche Tragfähigkeit des Preises ist es nicht.
- Ich widerspreche dem Vorschlag, spätere automatische Abfragen heute schon als bezahlten Produktvorteil zu verkaufen. Erst ausweisen, wenn sie funktionieren und verfügbar sind.
- **Aus dem Gedächtnis zu Apple:** Kaufbedingungen, Laufzeit, tatsächliche Preise, automatische Verlängerung und Wiederherstellung müssen verständlich zugänglich sein. Preise und Angebotsberechtigung sollten aus den tatsächlichen StoreKit-Daten kommen. Eine aktuelle Prüfung der einschlägigen Apple-Vorgaben und der konkreten Store-Konfiguration steht aus.

### 8-a Satzleiste: Eine schwebende Fünferleiste mit erhöhtem Mittelknopf und typografischen Reitern ersetzt die bodengebundene Dreiernavigation und das Plus im oberen Seitenkopf.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:17px 26px 0;font-size:14px;font-weight:700;display:flex;justify-content:space-between"><span>9:41</span><span>5G</span></div>
  <div style="padding:28px 22px 0">
    <div style="display:flex;align-items:baseline;justify-content:space-between"><span style="font:700 32px var(--font-head)">Sendungen</span><span style="font-size:15px;color:var(--ac);font-weight:650">Suchen</span></div>
    <div style="display:flex;gap:25px;margin-top:22px;border-bottom:var(--rule);font-weight:650;font-size:16px">
      <span style="padding:0 0 12px;color:var(--sub)">Offen</span><span style="padding:0 0 10px;color:var(--ac);border-bottom:var(--rule);border-color:var(--ac)">Archiv · 12</span>
    </div>
    <div style="margin-top:24px;font-size:14px;font-weight:700;color:var(--sub);letter-spacing:1px">DEZEMBER 2026</div>
    <div style="display:grid;grid-template-columns:52px 1fr;gap:13px;padding:17px 0;border-bottom:var(--hair)">
      <span style="font:700 24px var(--font-num)">12.</span>
      <div><div style="font-size:19px;font-weight:700">Buch „Der Schwarm“</div><div style="font-size:15px;color:var(--sub);margin-top:6px">DHL · Zugestellt</div></div>
    </div>
    <div style="margin:0 -22px;padding:18px 22px;background:var(--tint);display:grid;grid-template-columns:52px 1fr;gap:13px">
      <span style="font:700 24px var(--font-num);color:var(--ac)">11.</span>
      <div><div style="font-size:19px;font-weight:700">Ladegerät</div><div style="font-size:15px;color:var(--sub);margin-top:6px">DHL · Zugestellt</div>
        <div style="font-size:14px;color:var(--sub);margin-top:12px">Am 11.12. archiviert</div>
        <div style="display:flex;justify-content:space-between;align-items:center;margin-top:17px;font-size:15px;font-weight:700"><span style="color:var(--ac)">Wiederherstellen</span><span style="color:var(--warn)">Löschen</span></div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:52px 1fr;gap:13px;padding:17px 0;border-bottom:var(--hair)">
      <span style="font:700 24px var(--font-num)">09.</span>
      <div><div style="font-size:19px;font-weight:700">Pullover</div><div style="font-size:15px;color:var(--sub);margin-top:6px">Hermes · Zugestellt</div></div>
    </div>
    <div style="display:grid;grid-template-columns:52px 1fr;gap:13px;padding:17px 0;border-bottom:var(--hair)">
      <span style="font:700 24px var(--font-num)">02.</span>
      <div><div style="font-size:19px;font-weight:700">Schreibtischlampe</div><div style="font-size:15px;color:var(--sub);margin-top:6px">DPD · Zugestellt</div></div>
    </div>
    <div style="margin-top:23px;font-size:14px;font-weight:700;color:var(--sub);letter-spacing:1px">NOVEMBER 2026</div>
  </div>
  <div style="position:absolute;bottom:110px;left:22px;right:22px;display:flex;align-items:center;gap:12px;font-size:15px;color:var(--ac);font-weight:650">
    <span style="width:5px;height:18px;border-inline:var(--rule);border-color:var(--ac);transform:skew(-17deg)"></span>Mit ＋ scannen oder einfügen
  </div>
  <div style="position:absolute;bottom:31px;left:12px;right:12px;height:54px;background:var(--card);border:var(--rule);border-radius:var(--radius);display:grid;grid-template-columns:22fr 18fr 14fr 30fr 16fr;align-items:center;text-align:center;font-size:13px;font-weight:600">
    <span style="background:var(--tint);color:var(--ac);line-height:54px">Sendungen</span><span>Abholen</span><span style="background:var(--ac);color:var(--onac);font-size:31px;line-height:66px;margin:-6px 0;border-radius:var(--radius)">＋</span><span>Rücksendungen</span><span>Ich</span>
  </div>
</div>
```

### 8-b Einzugsschacht: Ein direkt über der dunklen Fünferleiste geöffnetes Aufnahmefach vereint Scanner und Einfügen, ohne zunächst auf eine Formularseite zu wechseln.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:17px 26px 0;font-size:14px;font-weight:700;display:flex;justify-content:space-between"><span>9:41</span><span>5G</span></div>
  <div style="padding:28px 22px 0">
    <div style="display:flex;align-items:baseline;justify-content:space-between"><span style="font:700 32px var(--font-head)">Sendungen</span><span style="font-size:15px;color:var(--ac);font-weight:650">Archiv</span></div>
    <div style="margin-top:23px;border-top:var(--rule);padding:15px 0;display:grid;grid-template-columns:76px 1fr;gap:12px">
      <b style="font-size:16px;color:var(--ac)">Heute</b>
      <div><b style="font-size:19px">Sneaker</b><div style="margin-top:6px;font-size:15px;color:var(--sub)">DHL · In Zustellung</div></div>
    </div>
    <div style="border-top:var(--hair);padding:15px 0;display:grid;grid-template-columns:76px 1fr;gap:12px">
      <b style="font-size:16px">Mi. 16.</b>
      <div><b style="font-size:19px">Kaffeemühle</b><div style="margin-top:6px;font-size:15px;color:var(--sub)">UPS · Mittwoch erwartet</div></div>
    </div>
    <div style="border-top:var(--hair);padding:15px 0;display:grid;grid-template-columns:76px 1fr;gap:12px">
      <b style="font-size:15px;color:var(--sub)">Offen</b>
      <div><b style="font-size:19px">Bettwäsche</b><div style="margin-top:6px;font-size:15px;color:var(--sub)">GLS · Kein Termin notiert</div></div>
    </div>
  </div>
  <div style="position:absolute;bottom:108px;left:0;right:0;background:var(--card);border-top:var(--rule);padding:20px 22px">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <span style="font:700 27px var(--font-head)">Neue Sendung</span><span style="font-size:15px;font-weight:650;color:var(--ac)">Schließen</span>
    </div>
    <div style="position:relative;height:141px;background:var(--ink);color:var(--onac);margin-top:16px">
      <div style="position:absolute;top:20px;left:19px;width:35px;height:23px;border-top:var(--rule);border-left:var(--rule);border-color:var(--onac)"></div>
      <div style="position:absolute;top:20px;right:19px;width:35px;height:23px;border-top:var(--rule);border-right:var(--rule);border-color:var(--onac)"></div>
      <div style="position:absolute;bottom:20px;left:19px;width:35px;height:23px;border-bottom:var(--rule);border-left:var(--rule);border-color:var(--onac)"></div>
      <div style="position:absolute;bottom:20px;right:19px;width:35px;height:23px;border-bottom:var(--rule);border-right:var(--rule);border-color:var(--onac)"></div>
      <div style="position:absolute;top:60px;left:43px;font-size:16px;font-weight:600">Barcode in den Rahmen halten</div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:16px">
      <div style="font-size:15px;color:var(--sub);line-height:1.4">Nummer aus einer<br>Versandmail?</div>
      <div style="font-size:17px;font-weight:700;background:var(--ac);color:var(--onac);padding:15px 24px;border-radius:var(--radius)">Einfügen</div>
    </div>
    <div style="font-size:15px;font-weight:650;color:var(--ac);margin-top:17px">Nummer selbst eingeben</div>
  </div>
  <div style="position:absolute;bottom:30px;left:12px;right:12px;height:60px;background:var(--ink);color:var(--onac);border-radius:var(--radius);display:grid;grid-template-columns:22fr 18fr 14fr 30fr 16fr;align-items:center;text-align:center;font-size:13px;font-weight:600">
    <span>Sendungen</span><span>Abholen</span><span style="background:var(--tint);color:var(--ac);font-size:32px;line-height:72px;margin:-6px 0;border-radius:var(--radius)">＋</span><span>Rücksendungen</span><span>Ich</span>
  </div>
</div>
```

## 3. Empfehlung je Bildschirm nach A–F

Die Gewichtungen sind vorgegeben, **die inhaltlichen Definitionen von A–F fehlen jedoch im Auftrag und im Soll-Konzept**. Ich würde nicht so tun, als kennte ich eine interne Bewertungsmatrix.

Für diese Gegenprüfung verwende ich deshalb folgende ausdrücklich vorläufige Zuordnung.

| Kriterium | Gewicht | Bewertungsfrage |
|---|---:|---|
| A – Aufgabenerfüllung | 25 % | Erfüllt der Bildschirm die konkrete Kernaufgabe und die einschlägigen Pflichtpunkte? |
| B – Informationshierarchie | 20 % | Ist draußen und auf den ersten Blick erkennbar, was zählt? |
| C – Bedienaufwand | 15 % | Wie schnell, eindeutig und einhändig lässt sich die Aufgabe erledigen? |
| D – Sprachrobustheit | 10 % | Verträgt der Aufbau längere Wörter, andere Zahlenformate und größere Schrift? |
| E – Eigenständigkeit | 20 % | Unterscheidet sich die Konstruktion wirklich vom Vergleichsbild und von generischen App-Mustern? |
| F – Vertrauen und Fehlerschutz | 10 % | Vermeidet die Oberfläche falsche Erwartungen, unklare Kosten und versehentliche Aktionen? |

**Bewertungsverfahren:** Pro Kriterium erhält die bessere Variante das zugehörige Gewicht. Bei Gleichstand wird es geteilt. Die Ergebnisse sind gewichtete **Entwurfspräferenzen**, keine gemessenen Produktqualitäten oder prognostizierten Conversion-Raten.

### 3.1 Ergebnis

| Nr. | Bildschirm | A 25 | B 20 | C 15 | D 10 | E 20 | F 10 | Punkte a : b | Empfehlung |
|---|---|---|---|---|---|---|---|---:|---|
| 1 | Start | a | a | a | a | b | a | 80 : 20 | **a** |
| 2 | Hinzufügen | a | b | a | b | a | b | 60 : 40 | **a** |
| 3 | Detail | a | a | b | a | b | a | 65 : 35 | **a** |
| 4 | Abholen | a | a | a | a | b | a | 80 : 20 | **a** |
| 5 | Rücksendungen | a | a | a | a | b | a | 80 : 20 | **a** |
| 6 | Ich | b | b | b | a | b | a | 20 : 80 | **b** |
| 7 | Einstieg | a | a | a | a | a | a | 100 : 0 | **a** |
| 8 | Menüleiste | a | a | b | a | b | a | 65 : 35 | **a** |

Bei Bildschirm 7 ist der vollständige Vorzug für a ausdrücklich auf den **Erstkontakt** bezogen. Als Bezahlseite nach Erreichen der Gratisgrenze würde das Urteil anders ausfallen.

### 3.2 Begründung nach allen sechs Kriterien

| Bildschirm | A – Aufgabe | B – Hierarchie | C – Bedienung | D – Sprachen | E – Eigenständigkeit | F – Vertrauen |
|---|---|---|---|---|---|---|
| **1-a** | Alle drei Produktversprechen unmittelbar sichtbar | Dringendste Abholung vor normalen Lieferungen | Code direkt erreichbar | Volle Breite statt permanentem Seitenrand | 1-b ist mutiger und unverwechselbarer | Angaben und erwartete Termine besser unterscheidbar |
| **2-a** | Scanner unmittelbar verfügbar | 2-b ist ruhiger und leichter zu überblicken | Kein vorgeschalteter Moduswahlschritt beim Scan | 2-b benötigt weniger Raum für das Kamerafenster | Das große Lesefenster prägt den ganzen Aufbau | 2-b betont die Dienstprüfung stärker |
| **3-a** | Mehr Ereignisse sauber untereinander darstellbar | Uhrzeit, Zustand und Herkunft klar getrennt | 3-b erlaubt häufige Folgezustände direkt | Keine engen Ereignisspalten | 3-b besitzt den stärkeren eigenständigen Aufbau | Weniger Gefahr eines versehentlichen Zustandswechsels |
| **4-a** | Zeigt genau den Nachweis, den man vor Ort benötigt | Größte und klarste Codefläche | Wenig Bedienung am Schalter | Adressen können über mehrere Zeilen laufen | 4-b ist als ortsbezogene Runde origineller | Weniger Verwechslungsgefahr zwischen Codes |
| **5-a** | Summe, unversandte Rückgabe und Erstattungen klar getrennt | Offener Betrag ist dominant | Abschicken und Erhalten unmittelbar möglich | Weniger schmale Spalten | 5-b besitzt die eigenständigere Diagrammform | Kein Missverständnis zwischen erwarteten und bereits erhaltenen Beträgen |
| **6-b** | Die vier lokalen Erinnerungsarten werden konkret | Nutzer sehen aktive Einstellungen statt Produktbeschreibungen | Änderungen ohne zusätzliche Unterseite | 6-a kommt mit längeren Beschriftungen besser zurecht | Erinnerungsregie statt Standard-Einstellungsseite | 6-a erklärt den Datenfluss überzeugender |
| **7-a** | Beginnt mit der ersten Sendung statt mit dem Kauf | Gratis und Plus eindeutig gewichtet | Ermöglicht einen direkten Produktstart | Fließtext statt enger Vergleichstabelle | Produktorientierter Einstieg statt typischer Paywall | Kein vorgezogener Abodruck |
| **8-a** | Stabile Navigation, unabhängig vom Arbeitszustand | Aktiver Bereich und Hauptaktion klar getrennt | 8-b hält die vorhandene Liste beim Hinzufügen sichtbar | Die normale Leiste lässt mehr Raum für variable Inhalte | Das Aufnahmefach von 8-b ist eigenständiger | Keine Unklarheit, ob eine Kamera gerade aktiv ist |

### 3.3 Strukturelle Gegenprüfung zum Marktführer

Die folgende Prüfung bezieht sich ausschließlich auf die gelieferten Graustufen-Nachzeichnungen. Sie ist keine Behauptung über die gegenwärtig tatsächlich ausgelieferte pkge-Version.

**Aufbau-Punkte:** H = Hauptelement, A = Anordnung, D = Diagrammart, K = Lage/Form der Hauptknöpfe, G = Gruppierung, T = Bildschirm-Aufteilung.

Ich rechne einen bloßen Farb-, Schrift- oder Beschriftungswechsel ausdrücklich **nicht** als strukturelle Abweichung.

| Variante | Abweichende Aufbau-Punkte | Anzahl | Wesentlicher Unterschied |
|---|---|---:|---|
| 1-a | H, A, K, G, T | 5 | Handlungsschwerpunkt und thematische Abschnitte |
| 1-b | H, A, K, G, T | 5 | Durchgehender Zeitrand und gemischtes Fälligkeitsregister |
| 2-a | H, A, K, G, T | 5 | Kamera statt Eingabeformular |
| 2-b | H, A, K, G, T | 5 | Nummernarbeitsfläche und separater Prüfbereich |
| 3-a | H, A, D, K, G, T | 6 | Zeitprotokoll statt Punktverlauf und Karte |
| 3-b | H, A, D, K, G, T | 6 | Direkte Folgezustände und horizontale Tageschronik |
| 4-a | H, A, K, G, T | 5 | Vorzeigecode, Frist und Standort |
| 4-b | H, A, K, G, T | 5 | Mehrere Abholorte und aufklappbare Codes |
| 5-a | H, A, K, G, T | 5 | Forderungsübersicht statt Zustellarchiv |
| 5-b | H, A, D, K, G, T | 6 | Betragsdiagramm und Fristenregister |
| 6-a | H, A, K, G, T | 5 | Datenbestand vor Tarif und Einstellungen |
| 6-b | H, A, K, G, T | 5 | Direkt einstellbare Erinnerungsübersicht |
| 7-a | H, A, K, G, T | 5 | Gratis-Einstieg vor dem Kaufangebot |
| 7-b | H, A, K, G, T | 5 | Funktionsvergleich statt Werbeillustration |
| 8-a | H, A, K, G, T | 5 | Fünfernavigation und zentraler erhöhter Knopf |
| 8-b | H, A, K, G, T | 5 | Geöffnetes Aufnahmefach über schwebender Navigation |

**Ergebnis der Entwurfsprüfung:** Alle 16 Varianten überschreiten nach meiner strukturellen Beurteilung die geforderten drei Abweichungen. Beide Startvarianten enthalten Datumsbruch und Doppelschnitt. Das ist eine begründete Vorprüfung, kein bestandener unabhängiger Blindtest.

### 3.4 Verbindliche Änderungen vor der Umsetzung

| Priorität | Betroffen | Änderung | Begründung |
|---|---|---|---|
| **Sperre** | 2-a | Bei unsicherer Erkennung eine echte Dienstauswahl einblenden, Speichern bis zur Auswahl verhindern | P3 und Freigabetest sind wichtiger als die Drei-Tipp-Werbung. |
| **Sperre** | 3-a | Herkunft und Aktualität jedes Status dauerhaft erhalten | Manuelle Einträge dürfen nicht wie aktuelle Dienstmeldungen aussehen. |
| **Sperre** | 4-a | Originalnachweis, manuellen Code und reine Abholnotiz technisch unterscheiden | Ein selbst notierter Code ist nicht automatisch ein gültiger Abholnachweis. |
| **Sperre** | 5-a | Offene Summe erst nach bestätigtem Versand berücksichtigen; Teil- und Vollerstattung unterscheiden | Sonst kann die wichtigste Geldzahl sachlich falsch sein. |
| **Sperre** | 6-b | Erinnerung bei fehlender Systemberechtigung sichtbar als nicht aktiv kennzeichnen | Eine konfigurierte Zeit ist noch keine funktionierende Erinnerung. |
| **Sperre** | 7-a/b | Tatsächliche Store-Preise und individuelle Probeabo-Berechtigung verwenden | Kein kostenloser Test versprechen, wenn keiner verfügbar ist. |
| **Hoch** | 1–8 | Alle acht Sprachen mit größeren Systemschriftstufen rendern und prüfen | Eine deutsche 390-px-Nachzeichnung beweist keine Lokalisierbarkeit. |
| **Hoch** | 8-a | Kürzere lokalisierte Reiterbezeichnungen beziehungsweise zweizeilige Beschriftungen vorbereiten | „Rücksendungen“ ist bereits im Deutschen der Platzengpass. |
| **Hoch** | 8-a | Löschen bestätigen beziehungsweise rückgängig machen lassen | Archivbereinigung darf keinen versehentlichen Datenverlust produzieren. |
| **Hoch** | 6-a/b | Aussage zur serverseitigen Nicht-Speicherung erst nach technischer und vertraglicher Prüfung verwenden | Eine Zustimmung des Inhabers ist kein Nachweis über Protokolle und Speicherverhalten externer Dienste. |

**Meine endgültige Kombination: 1-a · 2-a · 3-a · 4-a · 5-a · 6-b · 7-a · 8-a.** Dazu 7-b als gesonderte Kaufseite nach freiwilligem Aufruf oder beim Erreichen der Gratisgrenze.

Der stärkste Bildschirm ist **5-a**. Dort entsteht ein nachvollziehbarer Grund, Paketlotse überhaupt zusätzlich zu den kostenlosen Paketdienst-Apps zu benutzen. Der zweitstärkste ist **4-a**. Beide Vorteile würde ich im Produkt und in der Vermarktung deutlich höher gewichten als die Anzahl unterstützter Paketdienste.

Den Preis von 9,99 € jährlich würde ich als Testpreis akzeptieren, nicht als wirtschaftlich geprüften Endpreis. Ebenso wenig würde ich den gestalterischen Vorsprung schon als bestätigt verbuchen. **Ein eigenständiger Aufbau ist hier plausibel entworfen; ein überlegener Gebrauchswert muss erst am funktionierenden Produkt bewiesen werden.**
