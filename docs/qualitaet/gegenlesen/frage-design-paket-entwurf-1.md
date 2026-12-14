# Gegenlesen: frage-design-paket-entwurf-1

Stand: 2026-12-14 20:11 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-paket-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-paket-soll.md docs/qualitaet/gegenlesen/eingabe/design-paket/m-1-start.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-2-add.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-3-detail.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-4-pickup.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-5-returns.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-6-profile.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-7-welcome.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-8-menu.jpg · geschätzte Kosten: 1.04 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil

### Zweischlag

**Inspiration:** Gedruckte Abfahrtstafeln und die typografischen Register alter Versandkataloge – eine präzise, kontrastreiche Gebrauchsgrafik, bei der Termine wichtiger sind als Dekoration.

**Schriftpaar:** Barlow Condensed (600, 700) für Überschriften und große Termine; IBM Plex Sans (400, 500, 600, 700) für Bedienung, Beträge, Nummern und längere Texte. Beide bei Google Fonts erhältlich **[Gedächtnis]**.

```css
:root {
  --bg: #F5F3F9;
  --card: #FFFFFF;
  --ink: #21182E;
  --sub: #584E67;
  --line: #81748F;
  --hair: #D1C9DD;
  --ac: #5725A5;
  --onac: #FFFFFF;
  --ac2: #85366B;
  --warn: #91205A;
  --ok: #12604F;
  --tint: #E9E0FA;
  --radius: 6px;
  --rule: 2px;
  --font: "IBM Plex Sans", sans-serif;
  --font-head: "Barlow Condensed", sans-serif;
  --font-num: "IBM Plex Sans", sans-serif;
}
```

| Gestaltungsentscheidung | Umsetzung |
|---|---|
| Markenzeichen 1: Schrägdatum | Leicht geneigte violette Datumsmarke. Wiederkehrender Orientierungspunkt, kein dekoratives Logo. |
| Markenzeichen 2: Doppelsteg | Zwei unmittelbar benachbarte senkrechte Linien kennzeichnen den wichtigsten aktuellen Vorgang. |
| Markenzeichen 3: Registersatz | Einträge liegen auf gemeinsamen Grundlinien; rechtsbündige Beträge, linksbündige Termine, bewusst unterschiedliche Spaltenbreiten. |
| Farbe | Dunkles Aubergine für Text, kräftiges Violett für Bedienung, Brombeere für Handlungsbedarf, dunkles Petrol für Erledigtes. Keine Dienstfarbe als Leitfarbe. |
| Hierarchie | 38–48 px Hauptaussage, 23–30 px Zwischenüberschrift, 16–18 px Nutztext, 13–15 px ergänzende Angaben. |
| Flächen | Durchgehende Papierflächen, Trennlinien, vereinzelte farbige Abschnitte. Keine Sammlung freischwebender Inhaltskarten. |
| Navigation | Schwebende dunkle Leiste, angehobenes rechteckiges Plus, aktive Register durch Unterstreichung kenntlich. |
| Sprachen | Überschriften dürfen umbrechen. Keine Versalien für längere Bedienelemente. Zahlen mit tabellarischer Laufweite. Die schmale Menüleiste braucht einen eigenen Übersetzungstest. |

**Bewusster Widerspruch:** Der vorgeschlagene Aufbau mit `tiles`, `cards` und `gradient` ist keine sinnvolle Ausgangsbasis. Insbesondere der Verlauf widerspricht unmittelbar der späteren bindenden Vorgabe. Auch eine rechnerisch andere Kombination von neun Einstellungen beweist keine eigenständige Gestaltung.

**Einordnung der Angaben:**

- **[Sicher]** Grundlage sind die acht gelieferten Nachzeichnungen und die Anforderungen des Auftrags, nicht eine überprüfte aktuelle Version von pkge.
- **[Entwurf]** Alle folgenden Sendungen, Beträge, Codes und Statusmeldungen sind zusammenhängende, fiktive Beispieldaten für Montag, den 14. Dezember 2026. Keine tatsächlichen Paketdienstabfragen.
- **[Schätzung]** Lesbarkeit, Sprachreserve und Bedienwirkung sind Entwurfsurteile. Die HTML-Blöcke sind statisch konzipiert, nicht browser- oder gerätegetestet. Die Schriftdateien müssen in der umgebenden Vorschauseite bereitgestellt werden.

## 2. Bildschirmvarianten

### 1-a Wochenregister: Statt einer gleichförmigen Sendungsliste mit Suchfeld stehen ein Ankunftsband, nach Dringlichkeit geordnete Vorgänge und eine gemeinsame Geldzeile im Mittelpunkt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:19px 20px 0;font-variant-numeric:tabular-nums">
    <div style="display:flex;justify-content:space-between;font-size:14px;font-weight:600"><span>9:41</span><span>5G　86 %</span></div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:30px">
      <div style="font:700 42px/1 var(--font-head)">Sendungen</div>
      <div style="font-size:16px;font-weight:600;color:var(--ac)">Archiv</div>
    </div>
    <div style="display:flex;align-items:center;gap:13px;margin:23px 0 14px">
      <div style="background:var(--ac);color:var(--onac);padding:6px 12px;transform:skewX(-9deg);font:700 22px var(--font-head)">MO 14.</div>
      <div style="font-size:15px;color:var(--sub)">Dezember · erwartete Ankünfte</div>
    </div>
    <div style="display:grid;grid-template-columns:repeat(7,1fr);text-align:center;border-top:var(--rule) solid var(--ink);border-bottom:var(--rule) solid var(--ink);font-size:14px">
      <div style="padding:9px 0;background:var(--tint);color:var(--ac)">14<br><b style="font:700 29px var(--font-head)">1</b></div>
      <div style="padding:9px 0">15<br><span style="font:600 29px var(--font-head);color:var(--line)">–</span></div>
      <div style="padding:9px 0">16<br><b style="font:700 29px var(--font-head)">1</b></div>
      <div style="padding:9px 0">17<br><span style="font:600 29px var(--font-head);color:var(--line)">–</span></div>
      <div style="padding:9px 0">18<br><b style="font:700 29px var(--font-head)">1</b></div>
      <div style="padding:9px 0;color:var(--sub)">19<br><span style="font:600 29px var(--font-head)">–</span></div>
      <div style="padding:9px 0;color:var(--sub)">20<br><span style="font:600 29px var(--font-head)">–</span></div>
    </div>
    <div style="font:600 25px var(--font-head);margin:23px 0 11px">Heute und morgen</div>
    <div style="display:grid;grid-template-columns:1fr auto;align-items:center;padding:6px 0 6px 12px;border-left:calc(4 * var(--rule)) double var(--ac)">
      <div><b style="font-size:19px">Sneaker</b><br><span style="font-size:15px;color:var(--sub)">DHL · In Zustellung</span></div>
      <div style="text-align:right;color:var(--ac);font-size:15px"><b>Heute</b><br>erwartet</div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;border-top:var(--rule) solid var(--hair);margin-top:11px;padding:15px 0">
      <div><b style="font-size:18px">Fotobuch</b><br><span style="font-size:15px;color:var(--sub)">Kiosk West · Abholen</span></div>
      <div style="font-size:15px;text-align:right;color:var(--warn)"><b>Bis Di 15.</b><br>18:00 Uhr</div>
    </div>
    <div style="font:600 25px var(--font-head);margin:12px 0 6px">Später diese Woche</div>
    <div style="display:flex;justify-content:space-between;padding:12px 0;border-top:var(--rule) solid var(--ink)">
      <div><b>Kaffeemühle</b><br><span style="color:var(--sub);font-size:14px">UPS · Unterwegs</span></div><span style="font-size:15px">Mi 16. erwartet</span>
    </div>
    <div style="display:flex;justify-content:space-between;padding:12px 0;border-top:var(--rule) solid var(--hair)">
      <div><b>Notenständer</b><br><span style="color:var(--sub);font-size:14px">GLS · Unterwegs</span></div><span style="font-size:15px">Fr 18. erwartet</span>
    </div>
    <div style="margin-top:12px;padding:15px 14px;background:var(--tint);display:flex;align-items:center;justify-content:space-between">
      <div><b>Erstattungen offen</b><br><span style="font-size:14px;color:var(--sub)">Eine heute erwartet</span></div>
      <b style="font:700 29px var(--font-head);color:var(--ac)">84,90 €</b>
    </div>
  </div>
  <nav style="position:absolute;bottom:28px;left:10px;right:10px;height:62px;background:var(--ink);color:var(--onac);border-radius:calc(2 * var(--radius));display:grid;grid-template-columns:82px 75px 56px 104px 53px;align-items:center;text-align:center;font:500 13px var(--font)">
    <b style="line-height:43px;border-bottom:var(--rule) solid var(--onac)">Sendungen</b><span>Abholen</span><b style="background:var(--tint);color:var(--ac);border-radius:var(--radius);font:600 38px/52px var(--font);transform:translateY(-11px)">+</b><span>Rücksendungen</span><span>Ich</span>
  </nav>
</div>
```

### 1-b Tagesausgabe: Eine große Tagesaussage und ein getrenntes Aufgabenregister ersetzen die nach Sendungsnamen geordnete Standardliste.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:19px 20px 0;font-variant-numeric:tabular-nums">
    <div style="display:flex;justify-content:space-between;font-size:14px;font-weight:600"><span>9:41</span><span>5G　86 %</span></div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin:28px 0 21px">
      <b style="font:600 24px var(--font-head)">Sendungen</b>
      <span style="font-size:16px;color:var(--ac);font-weight:600">Archiv</span>
    </div>
    <div style="background:var(--ink);color:var(--onac);padding:19px 18px 21px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <span style="background:var(--tint);color:var(--ac);transform:skewX(-9deg);padding:5px 12px;font:700 20px var(--font-head)">MO 14. DEZ</span>
        <span style="font-size:14px">Dein Überblick</span>
      </div>
      <div style="font:700 44px/1.02 var(--font-head);margin:17px 0">Ein Paket wird<br>heute erwartet.</div>
      <div style="display:flex;justify-content:space-between;border-top:var(--rule) solid var(--line);padding-top:13px">
        <b style="font-size:19px">Sneaker</b><span style="font-size:15px">DHL · In Zustellung</span>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin:22px 0 11px">
      <b style="font:600 26px var(--font-head)">Nicht vergessen</b>
      <span style="color:var(--warn);font-size:14px">2 Aufgaben</span>
    </div>
    <div style="padding-left:13px;border-left:calc(4 * var(--rule)) double var(--warn)">
      <div style="display:grid;grid-template-columns:73px 1fr;gap:9px">
        <b style="color:var(--warn)">Heute</b>
        <div><b>49,95 € prüfen</b><br><span style="font-size:14px;color:var(--sub)">Leinenhose · Erstattung erwartet</span></div>
      </div>
      <div style="display:grid;grid-template-columns:73px 1fr;gap:9px;margin-top:17px">
        <b style="color:var(--warn)">Di 15.</b>
        <div><b>Fotobuch abholen</b><br><span style="font-size:14px;color:var(--sub)">Kiosk West · bis 18:00 Uhr</span></div>
      </div>
    </div>
    <div style="margin-top:24px;display:flex;justify-content:space-between;align-items:baseline;border-bottom:var(--rule) solid var(--ink);padding-bottom:8px">
      <b style="font:600 26px var(--font-head)">Unterwegs</b><span style="font-size:14px;color:var(--sub)">Erwartet</span>
    </div>
    <div style="display:grid;grid-template-columns:1fr 55px 62px;padding:13px 0;align-items:center">
      <b>Kaffeemühle</b><span style="color:var(--sub);font-size:14px">UPS</span><b style="text-align:right">Mi 16.</b>
    </div>
    <div style="display:grid;grid-template-columns:1fr 55px 62px;padding:13px 0;border-top:var(--rule) solid var(--hair)">
      <b>Notenständer</b><span style="color:var(--sub);font-size:14px">GLS</span><b style="text-align:right">Fr 18.</b>
    </div>
    <div style="padding-top:14px;border-top:var(--rule) solid var(--ink);display:flex;justify-content:space-between;font-size:16px;color:var(--ac)"><b>Erstattungen offen</b><b>84,90 €</b></div>
  </div>
  <nav style="position:absolute;bottom:28px;left:10px;right:10px;height:62px;background:var(--ink);color:var(--onac);border-radius:calc(2 * var(--radius));display:grid;grid-template-columns:82px 75px 56px 104px 53px;align-items:center;text-align:center;font:500 13px var(--font)">
    <b style="line-height:43px;border-bottom:var(--rule) solid var(--onac)">Sendungen</b><span>Abholen</span><b style="background:var(--tint);color:var(--ac);border-radius:var(--radius);font:600 38px/52px var(--font);transform:translateY(-11px)">+</b><span>Rücksendungen</span><span>Ich</span>
  </nav>
</div>
```

### 2-a Lesefenster: Ein Scanner mit unmittelbar darunter liegendem Erkennungsergebnis ersetzt das mehrzeilige Eingabeformular samt dauerhaft sichtbarer Tastatur.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--onac);padding:19px 20px 22px">
    <div style="display:flex;justify-content:space-between;font-size:14px;font-weight:600"><span>9:41</span><span>5G　86 %</span></div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin:27px 0 24px">
      <b style="font:700 32px var(--font-head)">Nummer scannen</b><span style="font-size:16px">Abbrechen</span>
    </div>
    <div style="height:198px;position:relative;background:var(--sub);overflow:hidden">
      <div style="position:absolute;width:275px;left:36px;top:39px;transform:rotate(-5deg);background:var(--card);color:var(--ink);padding:17px 5px;text-align:center">
        <div style="height:47px;display:flex;justify-content:center;gap:5px">
          <i style="width:5px;background:var(--ink)"></i><i style="width:2px;background:var(--ink)"></i><i style="width:8px;background:var(--ink)"></i><i style="width:3px;background:var(--ink)"></i><i style="width:6px;background:var(--ink)"></i><i style="width:2px;background:var(--ink)"></i><i style="width:8px;background:var(--ink)"></i><i style="width:4px;background:var(--ink)"></i><i style="width:3px;background:var(--ink)"></i><i style="width:9px;background:var(--ink)"></i><i style="width:4px;background:var(--ink)"></i><i style="width:7px;background:var(--ink)"></i><i style="width:3px;background:var(--ink)"></i><i style="width:5px;background:var(--ink)"></i><i style="width:8px;background:var(--ink)"></i><i style="width:3px;background:var(--ink)"></i>
        </div>
        <div style="margin-top:8px;font:500 15px var(--font-num);letter-spacing:2px">00340434161234567890</div>
      </div>
      <div style="position:absolute;inset:25px 15px;border:var(--rule) solid var(--tint)"></div>
      <div style="position:absolute;left:15px;right:15px;top:98px;border-top:var(--rule) solid var(--ac2)"></div>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:15px;font-size:15px"><span>Nummer erfasst</span><b>Neu scannen</b></div>
  </div>
  <div style="padding:24px 20px">
    <div style="border-left:calc(4 * var(--rule)) double var(--ac);padding-left:13px">
      <span style="color:var(--sub);font-size:14px">Erkannter Paketdienst</span>
      <div style="display:flex;align-items:center;justify-content:space-between"><b style="font:700 36px var(--font-head)">DHL</b><b style="color:var(--ac);font-size:16px">Ändern</b></div>
      <div style="font:500 20px var(--font-num);font-variant-numeric:tabular-nums">00340434161234567890</div>
    </div>
    <div style="margin-top:25px;padding:14px 0;border-top:var(--rule) solid var(--hair);border-bottom:var(--rule) solid var(--hair);display:flex;justify-content:space-between">
      <span>Name ergänzen</span><span style="color:var(--sub)">Optional</span>
    </div>
    <div style="font-size:14px;line-height:1.45;color:var(--sub);margin-top:17px">Die Erkennung läuft auf deinem iPhone. Das Kamerabild wird nicht übertragen.</div>
  </div>
  <div style="position:absolute;bottom:37px;left:20px;right:20px">
    <div style="padding:16px;background:var(--ac);color:var(--onac);font-weight:600;font-size:18px;text-align:center;border-radius:var(--radius)">Sendung speichern</div>
    <div style="text-align:center;color:var(--ac);font-size:16px;font-weight:600;padding:17px 0 4px">Stattdessen einfügen</div>
  </div>
</div>
```

### 2-b Nummer zuerst: Die eingefügte Nummer wird als groß gesetzter Beleg mit direkter Dienstauswahl statt als Bestandteil eines Einstellungsformulars dargestellt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:19px 20px 0">
    <div style="display:flex;justify-content:space-between;font-size:14px;font-weight:600"><span>9:41</span><span>5G　86 %</span></div>
    <div style="display:flex;justify-content:space-between;margin-top:30px;font-size:16px;color:var(--ac)"><span>Abbrechen</span><b>Scannen</b></div>
    <div style="font:700 43px/1.02 var(--font-head);margin:26px 0 20px">Neue Sendung</div>
    <div style="background:var(--tint);padding:18px 16px 21px">
      <div style="display:flex;justify-content:space-between;font-size:14px;color:var(--ac)"><b>Eingefügte Nummer</b><b>Bearbeiten</b></div>
      <div style="margin-top:14px;font:600 27px/1.25 var(--font-num);font-variant-numeric:tabular-nums;overflow-wrap:anywhere">1234 5678 9012</div>
    </div>
    <div style="margin-top:27px;border-left:calc(4 * var(--rule)) double var(--warn);padding-left:13px">
      <div style="font:600 28px/1.1 var(--font-head)">Welcher Paketdienst?</div>
      <div style="font-size:15px;line-height:1.4;color:var(--sub);margin-top:7px">Die Nummer ist nicht eindeutig. Wähle den Dienst aus deiner Versandmail.</div>
    </div>
    <div style="margin-top:22px;border-top:var(--rule) solid var(--ink)">
      <div style="padding:17px 4px;display:flex;justify-content:space-between;align-items:center">
        <b style="font-size:19px">FedEx</b><b style="color:var(--ac);font-size:15px">Wählen und speichern</b>
      </div>
      <div style="padding:17px 4px;border-top:var(--rule) solid var(--hair);display:flex;justify-content:space-between;align-items:center">
        <b style="font-size:19px">DHL</b><b style="color:var(--ac);font-size:15px">Wählen und speichern</b>
      </div>
      <div style="padding:17px 4px;border-top:var(--rule) solid var(--hair);border-bottom:var(--rule) solid var(--ink);color:var(--ac);font-weight:600">Anderen Dienst suchen</div>
    </div>
    <div style="margin-top:24px;display:flex;justify-content:space-between;align-items:center;font-size:16px"><span>Name ergänzen</span><span style="color:var(--sub)">Optional</span></div>
    <div style="margin-top:20px;color:var(--sub);font-size:14px;line-height:1.45">Noch nichts gespeichert. Die Nummer wurde nur auf diesem iPhone geprüft.</div>
  </div>
  <div style="position:absolute;bottom:40px;left:20px;right:20px;border:var(--rule) solid var(--ac);border-radius:var(--radius);padding:14px;text-align:center;font-weight:600;color:var(--ac)">Andere Nummer einfügen</div>
</div>
```

### 3-a Laufzettel: Ein dominanter aktueller Stand, direkt bedienbare Statuswechsel und ein chronologisches Zeitregister ersetzen Karte, Statuskarte und vertikale Punktkette.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:19px 20px 0;font-variant-numeric:tabular-nums">
    <div style="display:flex;justify-content:space-between;font-size:14px;font-weight:600"><span>9:41</span><span>5G　86 %</span></div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:27px;color:var(--ac);font-size:16px;font-weight:600"><span>‹ Sendungen</span><span>Bearbeiten</span></div>
    <div style="margin-top:24px;display:flex;justify-content:space-between;align-items:baseline"><b style="font:700 40px var(--font-head)">Sneaker</b><b style="font-size:17px">DHL</b></div>
    <div style="font:500 16px var(--font-num);display:flex;justify-content:space-between;color:var(--sub);margin-top:3px"><span>00340434161234567890</span><span style="color:var(--ac)">Kopieren</span></div>
    <div style="margin:24px 0 16px;padding:7px 0 7px 15px;border-left:calc(4 * var(--rule)) double var(--ac)">
      <div style="font:700 36px/1.05 var(--font-head);color:var(--ac)">In Zustellung</div>
      <div style="font-size:17px;margin-top:8px">Heute erwartet · dein Eintrag</div>
    </div>
    <div style="display:flex;gap:10px">
      <div style="flex:1;background:var(--ac);color:var(--onac);font-size:16px;font-weight:600;padding:15px 9px;text-align:center;border-radius:var(--radius)">Als zugestellt markieren</div>
      <div style="color:var(--ac);font-size:15px;font-weight:600;padding:14px 12px;border:var(--rule) solid var(--ac);border-radius:var(--radius)">Anderer Stand</div>
    </div>
    <div style="margin-top:24px;display:flex;justify-content:space-between;align-items:baseline;border-bottom:var(--rule) solid var(--ink);padding-bottom:9px">
      <b style="font:600 27px var(--font-head)">Verlauf</b><span style="font-size:14px;color:var(--sub)">Von dir eingetragen</span>
    </div>
    <div style="display:grid;grid-template-columns:82px 1fr;padding:14px 0">
      <div style="font-size:15px"><b>Mo 14.</b><br>08:14</div>
      <div style="border-left:var(--rule) solid var(--ac);padding-left:14px"><b>In Zustellung</b><br><span style="font-size:14px;color:var(--sub)">Köln</span></div>
    </div>
    <div style="display:grid;grid-template-columns:82px 1fr;padding:13px 0;border-top:var(--rule) solid var(--hair)">
      <div style="font-size:15px"><b>Mo 14.</b><br>05:02</div>
      <div style="border-left:var(--rule) solid var(--line);padding-left:14px"><b>Im Zustellzentrum</b><br><span style="font-size:14px;color:var(--sub)">Köln</span></div>
    </div>
    <div style="display:grid;grid-template-columns:82px 1fr;padding:13px 0;border-top:var(--rule) solid var(--hair)">
      <div style="font-size:15px"><b>So 13.</b><br>22:40</div>
      <div style="border-left:var(--rule) solid var(--line);padding-left:14px"><b>Im Paketzentrum</b><br><span style="font-size:14px;color:var(--sub)">Hagen</span></div>
    </div>
    <div style="padding:15px 0;border-top:var(--rule) solid var(--ink);display:flex;justify-content:space-between;font-size:16px"><span>Erinnerung</span><b style="color:var(--ac)">Heute, 12:00</b></div>
  </div>
  <div style="position:absolute;left:20px;right:20px;bottom:39px">
    <div style="display:flex;justify-content:space-between;align-items:center;padding:16px;background:var(--tint);color:var(--ac);font-weight:600;border-radius:var(--radius)"><span>Beim Paketdienst ansehen</span><span>↗</span></div>
    <div style="font-size:13px;color:var(--sub);margin-top:9px">Öffnet die offizielle DHL-Seite.</div>
  </div>
</div>
```

### 3-b Wegstrecke: Eine waagerechte Stationsfolge mit abgeschlossenem Archivzustand rückt den tatsächlichen Versandweg statt einer Kartenfläche und einzelner Statuskarten in den Vordergrund.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--onac);padding:19px 20px 25px">
    <div style="display:flex;justify-content:space-between;font-size:14px;font-weight:600"><span>9:41</span><span>5G　86 %</span></div>
    <div style="display:flex;justify-content:space-between;margin:27px 0 25px"><span>‹ Archiv</span><span>Bearbeiten</span></div>
    <div style="font-size:15px;color:var(--tint)">DHL · Im Archiv</div>
    <div style="font:700 42px/1.05 var(--font-head);margin-top:5px">Wandregal</div>
    <div style="display:flex;justify-content:space-between;margin-top:20px;align-items:center">
      <b style="font-size:20px">Zugestellt</b><span style="font-size:15px">Sa 12.12. · 14:32</span>
    </div>
    <div style="font-size:14px;color:var(--tint);margin-top:5px">Von dir bestätigt</div>
  </div>
  <div style="padding:21px 20px;font-variant-numeric:tabular-nums">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:600 26px var(--font-head)">Drei Stationen</b>
      <span style="color:var(--ac);font-size:15px;font-weight:600">Stand ändern</span>
    </div>
    <div style="display:grid;grid-template-columns:1fr 1fr 1fr;margin-top:19px;font-size:14px;color:var(--sub)">
      <span>Do 10.</span><span style="text-align:center">Fr 11.</span><span style="text-align:right">Sa 12.</span>
    </div>
    <div style="height:18px;display:flex;justify-content:space-between;align-items:center;position:relative;margin:6px 4px">
      <div style="position:absolute;left:0;right:0;border-top:calc(2 * var(--rule)) solid var(--ac)"></div>
      <i style="position:relative;width:12px;height:12px;background:var(--ac)"></i><i style="position:relative;width:12px;height:12px;background:var(--ac)"></i><i style="position:relative;width:18px;height:18px;background:var(--ok)"></i>
    </div>
    <div style="display:grid;grid-template-columns:1fr 1fr 1fr;font-size:15px">
      <div><b>Abgabe</b><br><span style="color:var(--sub)">Berlin</span></div>
      <div style="text-align:center"><b>Sortierung</b><br><span style="color:var(--sub)">Hagen</span></div>
      <div style="text-align:right"><b style="color:var(--ok)">Zustellung</b><br><span style="color:var(--sub)">Köln</span></div>
    </div>
    <div style="margin-top:27px;padding:16px 0;border-top:var(--rule) solid var(--ink);border-bottom:var(--rule) solid var(--hair)">
      <div style="font-size:14px;color:var(--sub);margin-bottom:6px">Sendungsnummer</div>
      <div style="display:flex;justify-content:space-between;font:500 16px var(--font-num)"><span>00340434169876543210</span><span style="color:var(--ac)">Kopieren</span></div>
    </div>
    <div style="display:flex;justify-content:space-between;padding:17px 0;color:var(--ac);font-size:16px;font-weight:600;border-bottom:var(--rule) solid var(--hair)"><span>Beim Paketdienst ansehen</span><span>↗</span></div>
    <div style="margin-top:23px;font-size:15px;line-height:1.45;color:var(--sub)">Diese Sendung ist abgeschlossen. Du kannst sie jederzeit zurück in die offenen Sendungen holen.</div>
  </div>
  <div style="position:absolute;bottom:38px;left:20px;right:20px;display:flex;gap:12px;align-items:center">
    <div style="flex:1;background:var(--ac);color:var(--onac);padding:16px 8px;text-align:center;font-weight:600;border-radius:var(--radius)">Wiederherstellen</div>
    <div style="padding:16px 12px;color:var(--warn);font-weight:600">Löschen</div>
  </div>
</div>
```

### 4-a Schalterzettel: Ein vorzeigbarer Abholschein mit großem Code, eigener Abrisslinie und Frist ersetzt den gewöhnlichen Sendungsverlauf.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:19px 20px 0;font-variant-numeric:tabular-nums">
    <div style="display:flex;justify-content:space-between;font-size:14px;font-weight:600"><span>9:41</span><span>5G　86 %</span></div>
    <div style="margin:28px 0 19px;display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 42px var(--font-head)">Abholen</b><span style="font-size:15px;color:var(--sub)">1 von 2</span>
    </div>
    <div style="background:var(--card);border-top:calc(3 * var(--rule)) solid var(--ac)">
      <div style="padding:17px 17px 19px">
        <div style="display:flex;justify-content:space-between;align-items:center">
          <b style="font:600 27px var(--font-head)">Fotobuch</b>
          <span style="background:var(--tint);color:var(--ac);transform:skewX(-9deg);padding:5px 10px;font:700 18px var(--font-head)">DI 15.</span>
        </div>
        <div style="font-size:15px;color:var(--sub);margin-top:4px">Paketshop · Kiosk West</div>
        <div style="margin:25px 0 8px;font-size:15px;font-weight:600">Dein Abholcode</div>
        <div style="font:600 53px/1.12 var(--font-num);letter-spacing:3px">482 731</div>
        <div style="display:flex;justify-content:space-between;align-items:center;margin-top:15px">
          <span style="font-size:14px;color:var(--sub)">Aus deiner Nachricht</span><b style="color:var(--ac);font-size:15px">Vollbild</b>
        </div>
      </div>
      <div style="margin:0 8px;border-top:var(--rule) dashed var(--line)"></div>
      <div style="padding:17px">
        <div style="font-size:14px;color:var(--sub)">Abholort</div>
        <div style="display:flex;justify-content:space-between;align-items:center;margin-top:4px">
          <div><b style="font-size:17px">Venloer Straße 212</b><br><span style="font-size:15px">50823 Köln</span></div>
          <b style="font-size:15px;color:var(--ac)">Route ↗</b>
        </div>
        <div style="border-left:calc(4 * var(--rule)) double var(--warn);padding-left:12px;margin-top:19px">
          <b style="font-size:18px;color:var(--warn)">Bis morgen, 18:00 Uhr</b>
          <div style="font-size:15px;margin-top:5px">Erinnerung: heute um 17:00</div>
        </div>
      </div>
    </div>
    <div style="display:flex;align-items:center;gap:14px;margin-top:15px">
      <div style="flex:1;padding:15px 5px;background:var(--ac);color:var(--onac);text-align:center;font-weight:600;border-radius:var(--radius)">Abgeholt</div>
      <div style="color:var(--ac);font-size:15px;font-weight:600;padding:12px 0">Frist bearbeiten</div>
    </div>
    <div style="margin-top:22px;padding-top:13px;border-top:var(--rule) solid var(--ink);display:flex;justify-content:space-between;align-items:center">
      <div><b>Handyhülle</b><br><span style="font-size:14px;color:var(--sub)">Filiale 134 · Ehrenfeld</span></div>
      <b style="font-size:15px">Bis Fr 18.</b>
    </div>
  </div>
  <nav style="position:absolute;bottom:28px;left:10px;right:10px;height:62px;background:var(--ink);color:var(--onac);border-radius:calc(2 * var(--radius));display:grid;grid-template-columns:82px 75px 56px 104px 53px;align-items:center;text-align:center;font:500 13px var(--font)">
    <span>Sendungen</span><b style="line-height:43px;border-bottom:var(--rule) solid var(--onac)">Abholen</b><b style="background:var(--tint);color:var(--ac);border-radius:var(--radius);font:600 38px/52px var(--font);transform:translateY(-11px)">+</b><span>Rücksendungen</span><span>Ich</span>
  </nav>
</div>
```

### 4-b Abholrunde: Eine nach Frist sortierte Ortsübersicht verbindet mehrere Abholstellen mit einem fest abgesetzten Vorzeigebereich.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:19px 20px 0;font-variant-numeric:tabular-nums">
    <div style="display:flex;justify-content:space-between;font-size:14px;font-weight:600"><span>9:41</span><span>5G　86 %</span></div>
    <div style="font:700 42px/1.05 var(--font-head);margin:30px 0 9px">Zwei Abholstellen</div>
    <div style="display:flex;justify-content:space-between;font-size:15px;color:var(--sub)"><span>Nach Frist sortiert</span><b style="color:var(--ac)">Bearbeiten</b></div>
    <div style="margin-top:25px;border-top:var(--rule) solid var(--ink);padding-top:16px;display:grid;grid-template-columns:71px 1fr;gap:12px">
      <div style="color:var(--warn)">
        <b style="font:700 34px/1 var(--font-head)">15.</b><br><span style="font-size:15px">Di · Dez</span>
      </div>
      <div style="border-left:calc(4 * var(--rule)) double var(--ac);padding-left:13px">
        <b style="font-size:20px">Kiosk West</b>
        <div style="font-size:15px;margin-top:4px">Fotobuch · Paketshop</div>
        <div style="font-size:15px;color:var(--sub);margin-top:6px">Venloer Straße 212, Köln</div>
        <div style="font-size:16px;color:var(--warn);font-weight:600;margin-top:9px">Morgen bis 18:00 Uhr</div>
        <div style="color:var(--ac);font-size:15px;margin-top:12px;display:flex;justify-content:space-between"><b>Route ↗</b><b>Erinnerung ändern</b></div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:71px 1fr;gap:12px;margin-top:20px;padding:16px 0;border-top:var(--rule) solid var(--hair);border-bottom:var(--rule) solid var(--ink)">
      <div><b style="font:700 34px/1 var(--font-head)">18.</b><br><span style="font-size:15px">Fr · Dez</span></div>
      <div style="padding-left:20px">
        <b style="font-size:19px">Filiale 134</b>
        <div style="font-size:15px;margin-top:4px">Handyhülle · Ehrenfeld</div>
        <div style="font-weight:600;color:var(--ac);margin-top:9px;font-size:15px">Abholnachricht ansehen</div>
      </div>
    </div>
  </div>
  <div style="margin-top:22px;background:var(--ink);color:var(--onac);padding:19px 20px">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <span style="font-size:15px;color:var(--tint)">Code für Kiosk West</span><b style="font-size:15px">Vollbild</b>
    </div>
    <div style="font:600 50px/1.2 var(--font-num);letter-spacing:3px;margin:9px 0;font-variant-numeric:tabular-nums">482 731</div>
    <div style="display:flex;justify-content:space-between;align-items:center">
      <span style="font-size:14px;color:var(--tint)">Heute 17:00 erinnern</span>
      <b style="background:var(--tint);color:var(--ac);padding:11px 15px;border-radius:var(--radius)">Abgeholt</b>
    </div>
  </div>
  <nav style="position:absolute;bottom:28px;left:10px;right:10px;height:62px;background:var(--ink);color:var(--onac);border-radius:calc(2 * var(--radius));display:grid;grid-template-columns:82px 75px 56px 104px 53px;align-items:center;text-align:center;font:500 13px var(--font)">
    <span>Sendungen</span><b style="line-height:43px;border-bottom:var(--rule) solid var(--onac)">Abholen</b><b style="background:var(--tint);color:var(--ac);border-radius:var(--radius);font:600 38px/52px var(--font);transform:translateY(-11px)">+</b><span>Rücksendungen</span><span>Ich</span>
  </nav>
</div>
```

### 5-a Offene Rechnung: Ein Geldregister mit Gesamtsumme, getrennten Rücksendefristen und einzeln bestätigbaren Erstattungen ersetzt das passive Archiv zugestellter Pakete.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:19px 20px 0;font-variant-numeric:tabular-nums">
    <div style="display:flex;justify-content:space-between;font-size:14px;font-weight:600"><span>9:41</span><span>5G　86 %</span></div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:28px">
      <b style="font:700 38px var(--font-head)">Rücksendungen</b><b style="color:var(--ac);font-size:15px">Erledigt</b>
    </div>
    <div style="margin-top:25px;padding:18px 0 20px;border-top:var(--rule) solid var(--ink);border-bottom:calc(3 * var(--rule)) double var(--ink)">
      <div style="font-size:16px;font-weight:500">Noch nicht erstattet</div>
      <div style="display:flex;align-items:baseline;justify-content:space-between;margin-top:2px">
        <b style="font:600 53px/1.15 var(--font-num);letter-spacing:-2px;color:var(--ac)">84,90 €</b>
        <span style="font-size:14px;color:var(--sub)">2 Beträge</span>
      </div>
    </div>
    <div style="font:600 25px var(--font-head);margin:20px 0 12px">Geld ausstehend</div>
    <div style="border-left:calc(4 * var(--rule)) double var(--warn);padding-left:12px">
      <div style="display:flex;justify-content:space-between;align-items:center"><b style="font-size:18px">Leinenhose</b><b style="font-size:19px">49,95 €</b></div>
      <div style="font-size:14px;color:var(--sub);margin-top:5px">Abgeschickt am 04.12.</div>
      <div style="display:flex;justify-content:space-between;align-items:center;margin-top:10px">
        <b style="font-size:15px;color:var(--warn)">Heute erwartet</b>
        <b style="font-size:15px;color:var(--ac)">Erhalten?</b>
      </div>
    </div>
    <div style="margin-top:15px;padding:15px 0 15px 20px;border-top:var(--rule) solid var(--hair)">
      <div style="display:flex;justify-content:space-between"><b style="font-size:18px">Leselicht</b><b style="font-size:19px">34,95 €</b></div>
      <div style="font-size:14px;color:var(--sub);margin-top:5px">Abgeschickt am 08.12.</div>
      <div style="display:flex;justify-content:space-between;align-items:center;margin-top:10px"><span style="font-size:15px">Bis Fr 18.12. erwartet</span><b style="font-size:15px;color:var(--ac)">Erhalten?</b></div>
    </div>
    <div style="margin-top:8px;padding:15px;background:var(--tint)">
      <div style="font:600 24px var(--font-head)">Noch abschicken</div>
      <div style="display:flex;justify-content:space-between;margin-top:11px"><b>Wollmantel</b><b style="color:var(--warn)">Bis Mi 16.12.</b></div>
      <div style="display:flex;justify-content:space-between;margin-top:13px;font-size:15px;color:var(--ac)"><b>Erinnerung ändern</b><b>Abgeschickt</b></div>
    </div>
    <div style="font-size:14px;color:var(--sub);margin-top:13px">Fristen und Beträge aus deinen Einträgen.</div>
  </div>
  <nav style="position:absolute;bottom:28px;left:10px;right:10px;height:62px;background:var(--ink);color:var(--onac);border-radius:calc(2 * var(--radius));display:grid;grid-template-columns:82px 75px 56px 104px 53px;align-items:center;text-align:center;font:500 13px var(--font)">
    <span>Sendungen</span><span>Abholen</span><b style="background:var(--tint);color:var(--ac);border-radius:var(--radius);font:600 38px/52px var(--font);transform:translateY(-11px)">+</b><b style="line-height:43px;border-bottom:var(--rule) solid var(--onac)">Rücksendungen</b><span>Ich</span>
  </nav>
</div>
```

### 5-b Fristenlineal: Eine gemeinsame Datumsachse zeigt den Abstand zwischen Versand und erwarteter Erstattung, anstatt Rücksendungen als abgeschlossene Sendungen aufzulisten.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:19px 20px 0;font-variant-numeric:tabular-nums">
    <div style="display:flex;justify-content:space-between;font-size:14px;font-weight:600"><span>9:41</span><span>5G　86 %</span></div>
    <div style="margin-top:29px;font:700 39px var(--font-head)">Rücksendungen</div>
    <div style="margin-top:17px;background:var(--ink);color:var(--onac);padding:16px;display:flex;justify-content:space-between;align-items:center">
      <div><b style="font-size:17px">Noch offen</b><br><span style="color:var(--tint);font-size:14px">2 Erstattungen</span></div>
      <b style="font:600 34px var(--font-num)">84,90 €</b>
    </div>
    <div style="margin-top:21px;display:flex;justify-content:space-between;align-items:center"><b style="font:600 26px var(--font-head)">Dezember</b><span style="font-size:14px;color:var(--sub)">Versand bis Erstattung</span></div>
    <div style="position:relative;margin-top:15px;height:241px">
      <div style="position:absolute;left:71.43%;top:23px;bottom:4px;border-left:var(--rule) dashed var(--warn)"></div>
      <div style="display:flex;justify-content:space-between;font-size:14px;color:var(--sub);border-bottom:var(--rule) solid var(--line);padding-bottom:7px">
        <span>04.</span><span>06.</span><span>08.</span><span>10.</span><span>12.</span><b style="color:var(--warn)">14.</b><span>16.</span><span>18.</span>
      </div>
      <div style="position:relative;margin-top:17px;display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:17px;background:var(--bg)">Leinenhose</b><b style="background:var(--bg)">49,95 €</b>
      </div>
      <div style="margin-top:9px;height:12px;width:71.43%;background:var(--ac2);position:relative">
        <div style="position:absolute;right:0;top:-4px;height:20px;width:5px;background:var(--warn)"></div>
      </div>
      <div style="margin-top:9px;font-size:14px;color:var(--warn);font-weight:600;position:relative"><span style="background:var(--bg)">04.12. verschickt · heute erwartet</span></div>
      <div style="position:relative;display:flex;justify-content:space-between;align-items:baseline;margin-top:23px">
        <b style="font-size:17px;background:var(--bg)">Leselicht</b><b style="background:var(--bg)">34,95 €</b>
      </div>
      <div style="margin-top:9px;height:12px;margin-left:28.57%;background:var(--ac);position:relative">
        <div style="position:absolute;right:0;top:-4px;height:20px;width:5px;background:var(--ac)"></div>
      </div>
      <div style="margin-top:9px;font-size:14px;position:relative"><span style="background:var(--bg)">08.12. verschickt · bis 18.12. erwartet</span></div>
    </div>
    <div style="display:flex;justify-content:space-between;border-top:var(--rule) solid var(--ink);padding-top:13px;color:var(--ac);font-size:15px;font-weight:600"><span>Erstattung eintragen</span><span>Erledigte ansehen</span></div>
    <div style="border-left:calc(4 * var(--rule)) double var(--warn);padding-left:13px;margin-top:25px">
      <b style="font:600 25px var(--font-head)">Vorher noch abschicken</b>
      <div style="margin-top:8px;display:flex;justify-content:space-between"><b>Wollmantel</b><b style="color:var(--warn)">Bis Mi 16.12.</b></div>
      <div style="margin-top:12px;font-size:15px;color:var(--ac);font-weight:600">Erinnerung: morgen um 10:00</div>
    </div>
  </div>
  <nav style="position:absolute;bottom:28px;left:10px;right:10px;height:62px;background:var(--ink);color:var(--onac);border-radius:calc(2 * var(--radius));display:grid;grid-template-columns:82px 75px 56px 104px 53px;align-items:center;text-align:center;font:500 13px var(--font)">
    <span>Sendungen</span><span>Abholen</span><b style="background:var(--tint);color:var(--ac);border-radius:var(--radius);font:600 38px/52px var(--font);transform:translateY(-11px)">+</b><b style="line-height:43px;border-bottom:var(--rule) solid var(--onac)">Rücksendungen</b><span>Ich</span>
  </nav>
</div>
```

### 6-a Datenbeleg: Eine sichtbare Bilanz der lokalen und übertragenen Daten steht vor den Einstellungen und ersetzt den üblichen Premium-Werbeblock samt Kontoanmeldung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:19px 20px 0">
    <div style="display:flex;justify-content:space-between;font-size:14px;font-weight:600"><span>9:41</span><span>5G　86 %</span></div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:27px">
      <b style="font:700 43px var(--font-head)">Ich</b><span style="font-size:15px;color:var(--sub)">Ohne Konto</span>
    </div>
    <div style="margin-top:17px;padding:17px;background:var(--card);border-top:calc(3 * var(--rule)) solid var(--ac)">
      <b style="font:600 27px var(--font-head)">Was bleibt auf dem iPhone?</b>
      <div style="display:grid;grid-template-columns:94px 1fr;gap:9px;margin-top:17px;font-size:15px;line-height:1.4">
        <b style="color:var(--ok)">Lokal</b>
        <span>Namen, Beträge, Notizen, Abholcodes und Sendungen</span>
      </div>
      <div style="display:grid;grid-template-columns:94px 1fr;gap:9px;border-top:var(--rule) dashed var(--hair);margin-top:13px;padding-top:13px;font-size:15px;line-height:1.4">
        <b>Abfrage</b>
        <span>Ausgeschaltet. Keine automatische Übertragung.</span>
      </div>
      <div style="font-size:14px;color:var(--sub);line-height:1.4;margin-top:12px">Bei eingeschalteter Abfrage: nur Sendungsnummer und Paketdienst.</div>
      <div style="display:flex;justify-content:space-between;margin-top:15px;color:var(--ac);font-weight:600"><span>Datenblatt öffnen</span><span>›</span></div>
    </div>
    <div style="font:600 25px var(--font-head);margin-top:21px;padding-bottom:8px;border-bottom:var(--rule) solid var(--ink)">Einstellungen</div>
    <div style="display:flex;justify-content:space-between;padding:14px 0;border-bottom:var(--rule) solid var(--hair)"><b>Erinnerungen</b><span style="color:var(--ac)">4 Arten ›</span></div>
    <div style="display:flex;justify-content:space-between;padding:14px 0;border-bottom:var(--rule) solid var(--hair)"><span>Sprache</span><span style="color:var(--sub)">Deutsch ›</span></div>
    <div style="display:flex;justify-content:space-between;padding:14px 0;border-bottom:var(--rule) solid var(--hair)"><span>Darstellung</span><span style="color:var(--sub)">Wie iPhone ›</span></div>
    <div style="display:flex;justify-content:space-between;padding:15px 0;border-bottom:var(--rule) solid var(--ink)"><span>Hilfe und Kontakt</span><span style="color:var(--ac)">›</span></div>
    <div style="margin-top:16px;display:flex;justify-content:space-between;align-items:center">
      <div><b>Dein Tarif: Gratis</b><br><span style="font-size:14px;color:var(--sub)">Bis zu 5 offene Sendungen</span></div>
      <b style="font-size:15px;color:var(--ac)">Plus ansehen</b>
    </div>
  </div>
  <nav style="position:absolute;bottom:28px;left:10px;right:10px;height:62px;background:var(--ink);color:var(--onac);border-radius:calc(2 * var(--radius));display:grid;grid-template-columns:82px 75px 56px 104px 53px;align-items:center;text-align:center;font:500 13px var(--font)">
    <span>Sendungen</span><span>Abholen</span><b style="background:var(--tint);color:var(--ac);border-radius:var(--radius);font:600 38px/52px var(--font);transform:translateY(-11px)">+</b><span>Rücksendungen</span><b style="line-height:43px;border-bottom:var(--rule) solid var(--onac)">Ich</b>
  </nav>
</div>
```

### 6-b Erinnerungsplan: Ein unmittelbar lesbarer Plan für vier Erinnerungsarten ersetzt die werbliche Einstellungsseite mit verschachtelten Untermenüs.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:19px 20px 0;font-variant-numeric:tabular-nums">
    <div style="display:flex;justify-content:space-between;font-size:14px;font-weight:600"><span>9:41</span><span>5G　86 %</span></div>
    <div style="margin-top:28px;display:flex;justify-content:space-between;align-items:center">
      <b style="font:700 39px var(--font-head)">Ich</b><span style="color:var(--sub);font-size:15px">Kein Konto nötig</span>
    </div>
    <div style="margin-top:19px;border-left:calc(4 * var(--rule)) double var(--ac);padding-left:13px">
      <b style="font:600 31px/1.1 var(--font-head)">Wann soll das iPhone<br>mich erinnern?</b>
      <div style="font-size:14px;color:var(--sub);margin-top:7px">Standardzeiten für neue Einträge</div>
    </div>
    <div style="background:var(--card);margin-top:19px;padding:0 13px;border-top:var(--rule) solid var(--ink)">
      <div style="display:flex;justify-content:space-between;align-items:center;padding:14px 0">
        <div><b>Liefertag</b><br><span style="font-size:14px;color:var(--sub)">Am selben Tag</span></div><b style="color:var(--ac);font-size:18px">09:00 ›</b>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;border-top:var(--rule) solid var(--hair);padding:14px 0">
        <div><b>Abholfrist</b><br><span style="font-size:14px;color:var(--sub)">Einen Tag vorher</span></div><b style="color:var(--ac);font-size:18px">17:00 ›</b>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;border-top:var(--rule) solid var(--hair);padding:14px 0">
        <div><b>Rücksendefrist</b><br><span style="font-size:14px;color:var(--sub)">Zwei Tage vorher</span></div><b style="color:var(--ac);font-size:18px">10:00 ›</b>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;border-top:var(--rule) solid var(--hair);padding:14px 0">
        <div><b>Erstattung</b><br><span style="font-size:14px;color:var(--sub)">Am erwarteten Tag</span></div><b style="color:var(--ac);font-size:18px">16:00 ›</b>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;padding:13px 0;font-size:15px"><b style="color:var(--ok)">Mitteilungen erlaubt</b><span style="color:var(--ac)">Ändern</span></div>
    <div style="margin-top:8px;border-top:var(--rule) solid var(--ink)">
      <div style="display:flex;justify-content:space-between;padding:13px 0;border-bottom:var(--rule) solid var(--hair)"><span>Sprache und Darstellung</span><span style="color:var(--ac)">›</span></div>
      <div style="display:flex;justify-content:space-between;padding:13px 0;border-bottom:var(--rule) solid var(--hair)"><span>Daten auf dem iPhone</span><span style="color:var(--ac)">Datenblatt ›</span></div>
      <div style="display:flex;justify-content:space-between;padding:13px 0"><span>Hilfe und Kontakt</span><span style="color:var(--ac)">›</span></div>
    </div>
    <div style="padding:12px;background:var(--tint);display:flex;justify-content:space-between"><b>Plus · Jahresabo</b><b style="color:var(--ac)">Verwalten</b></div>
  </div>
  <nav style="position:absolute;bottom:28px;left:10px;right:10px;height:62px;background:var(--ink);color:var(--onac);border-radius:calc(2 * var(--radius));display:grid;grid-template-columns:82px 75px 56px 104px 53px;align-items:center;text-align:center;font:500 13px var(--font)">
    <span>Sendungen</span><span>Abholen</span><b style="background:var(--tint);color:var(--ac);border-radius:var(--radius);font:600 38px/52px var(--font);transform:translateY(-11px)">+</b><span>Rücksendungen</span><b style="line-height:43px;border-bottom:var(--rule) solid var(--onac)">Ich</b>
  </nav>
</div>
```

### 7-a Erst ausprobieren: Eine konkrete Produktvorschau und der ausdrücklich kostenlose Einstieg stehen über einem freiwilligen Tarifvergleich statt unter einer Premium-Illustration.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:19px 20px 0">
    <div style="display:flex;justify-content:space-between;font-size:14px;font-weight:600"><span>9:41</span><span>5G　86 %</span></div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:28px">
      <b style="font:600 23px var(--font-head)">Paketlotse</b><span style="color:var(--ac);font-size:15px;font-weight:600">Überspringen</span>
    </div>
    <div style="font:700 42px/1.04 var(--font-head);margin-top:20px">Was kommt?<br>Was fehlt noch?</div>
    <div style="margin-top:16px;background:var(--tint);padding:15px 14px">
      <div style="font-size:13px;color:var(--sub);margin-bottom:10px">Beispiel aus dem Tagesüberblick</div>
      <div style="display:grid;grid-template-columns:75px 1fr;gap:9px;border-left:calc(4 * var(--rule)) double var(--ac);padding-left:10px;font-size:15px">
        <b>Heute</b><span>Sneaker erwartet</span>
        <b>Di 15.</b><span>Fotobuch abholen</span>
        <b style="color:var(--ac)">84,90 €</b><span>Erstattungen offen</span>
      </div>
    </div>
    <div style="margin-top:19px;font-size:16px;line-height:1.4"><b>5 offene Sendungen gratis.</b><br>Ohne Konto, ohne Werbung.</div>
    <div style="margin-top:12px;background:var(--ink);color:var(--onac);padding:15px;text-align:center;font-size:17px;font-weight:600;border-radius:var(--radius)">Kostenlos anfangen</div>
    <div style="margin-top:21px;display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:600 27px var(--font-head)">Optional: Plus</b><span style="font-size:14px;color:var(--sub)">Für Vielbesteller</span>
    </div>
    <div style="font-size:15px;line-height:1.4;margin-top:6px">Unbegrenzt offene Sendungen und alle ausstehenden Erstattungen als Summe.</div>
    <div style="margin-top:13px;padding:11px 0;border-top:var(--rule) solid var(--ink);display:flex;justify-content:space-between;align-items:center">
      <div><b>Jahresabo</b><br><span style="font-size:14px;color:var(--sub)">7 Tage gratis, danach</span></div>
      <b style="color:var(--ac);font-size:18px">9,99 €/Jahr ›</b>
    </div>
    <div style="padding:11px 0;border-top:var(--rule) solid var(--hair);border-bottom:var(--rule) solid var(--ink);display:flex;justify-content:space-between;align-items:center">
      <div><b>Monatsabo</b><br><span style="font-size:14px;color:var(--sub)">Ab sofort</span></div>
      <b style="color:var(--ac);font-size:18px">1,99 €/Monat ›</b>
    </div>
    <div style="font-size:13px;line-height:1.4;color:var(--sub);margin-top:12px">Abos verlängern sich automatisch bis zur Kündigung. Verwaltung im App Store.</div>
    <div style="margin-top:13px;color:var(--ac);font-size:14px;font-weight:600">Käufe wiederherstellen</div>
    <div style="display:flex;gap:22px;margin-top:12px;color:var(--ac);font-size:13px"><span>Datenschutz</span><span>Nutzungsbedingungen</span></div>
  </div>
</div>
```

### 7-b Tarifblatt: Eine direkte Gegenüberstellung der kostenlosen und kostenpflichtigen Funktionen mit klarer Preisentscheidung ersetzt das bildlastige Premium-Versprechen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--onac);padding:19px 20px 23px">
    <div style="display:flex;justify-content:space-between;font-size:14px;font-weight:600"><span>9:41</span><span>5G　86 %</span></div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:27px">
      <b style="font:600 23px var(--font-head)">Paketlotse Plus</b><span style="font-size:15px">Nicht jetzt</span>
    </div>
    <div style="font:700 39px/1.05 var(--font-head);margin-top:19px">Mehr als fünf Pakete<br>gleichzeitig?</div>
    <div style="font-size:15px;color:var(--tint);margin-top:10px">Dann lohnt sich ein Blick auf Plus.</div>
  </div>
  <div style="padding:20px">
    <div style="display:grid;grid-template-columns:1fr 62px 86px;border-bottom:var(--rule) solid var(--ink);padding-bottom:9px;align-items:end">
      <b style="font-size:15px">Dein Umfang</b><b style="text-align:right;font-size:15px">Gratis</b><b style="text-align:right;color:var(--ac);font-size:17px">Plus</b>
    </div>
    <div style="display:grid;grid-template-columns:1fr 62px 86px;padding:13px 0;font-size:15px;align-items:center">
      <span>Offene Sendungen</span><b style="text-align:right">5</b><b style="text-align:right;color:var(--ac);font-size:14px">Unbegrenzt</b>
    </div>
    <div style="display:grid;grid-template-columns:1fr 62px 86px;padding:13px 0;font-size:15px;border-top:var(--rule) solid var(--hair)">
      <span>Fristerinnerungen</span><span style="text-align:right">Ja</span><b style="text-align:right;color:var(--ac)">Ja</b>
    </div>
    <div style="display:grid;grid-template-columns:1fr 62px 86px;padding:13px 0;font-size:15px;border-top:var(--rule) solid var(--hair)">
      <span>Erstattungssumme</span><span style="text-align:right">Nein</span><b style="text-align:right;color:var(--ac)">Ja</b>
    </div>
    <div style="font-size:14px;color:var(--sub);margin:5px 0 16px">Beide ohne Werbung und ohne Konto.</div>
    <div style="padding:13px 14px;background:var(--tint);border-left:calc(4 * var(--rule)) double var(--ac)">
      <div style="display:flex;justify-content:space-between;align-items:center"><b style="font-size:17px">Jahr · ausgewählt</b><b style="font-size:18px;color:var(--ac)">9,99 €</b></div>
      <div style="font-size:14px;margin-top:5px">7 Tage gratis, danach 9,99 € pro Jahr.</div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:14px 4px">
      <span>Monat wählen</span><b>1,99 €/Monat</b>
    </div>
    <div style="padding:15px 7px;text-align:center;color:var(--onac);background:var(--ac);font-size:17px;font-weight:600;border-radius:var(--radius)">Jahresabo 7 Tage gratis testen</div>
    <div style="font-size:13px;color:var(--sub);line-height:1.4;margin-top:10px">Danach 9,99 €/Jahr. Automatische Verlängerung bis zur Kündigung im App Store.</div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:16px;font-size:14px;color:var(--ac);font-weight:600"><span>Gratis weiternutzen</span><span>Käufe wiederherstellen</span></div>
    <div style="display:flex;gap:20px;color:var(--ac);font-size:13px;margin-top:15px"><span>Datenschutz</span><span>Nutzungsbedingungen</span></div>
  </div>
</div>
```

### 8-a Werkzeuglade: Das mittige Plus öffnet unmittelbar über der schwebenden Leiste zwei große Erfassungswege, während der aktuelle Tageskontext sichtbar bleibt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:19px 20px 0">
    <div style="display:flex;justify-content:space-between;font-size:14px;font-weight:600"><span>9:41</span><span>5G　86 %</span></div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:28px"><b style="font:700 41px var(--font-head)">Sendungen</b><span style="color:var(--ac);font-weight:600">Archiv</span></div>
    <div style="display:flex;gap:14px;align-items:center;margin-top:23px">
      <span style="background:var(--ac);color:var(--onac);font:700 21px var(--font-head);padding:5px 12px;transform:skewX(-9deg)">MO 14.</span>
      <b style="font:600 24px var(--font-head)">Heute und morgen</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;border-left:calc(4 * var(--rule)) double var(--ac);padding:7px 0 7px 12px;margin-top:22px">
      <div><b style="font-size:19px">Sneaker</b><br><span style="font-size:15px;color:var(--sub)">DHL · In Zustellung</span></div>
      <b style="color:var(--ac);font-size:15px">Heute erwartet</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:16px 0;border-top:var(--rule) solid var(--hair);margin-top:15px">
      <div><b style="font-size:18px">Fotobuch</b><br><span style="font-size:15px;color:var(--sub)">Kiosk West · Abholen</span></div>
      <b style="color:var(--warn);font-size:15px">Bis Di 15.</b>
    </div>
    <div style="display:flex;justify-content:space-between;padding:16px 0;border-top:var(--rule) solid var(--hair)">
      <div><b>Kaffeemühle</b><br><span style="font-size:15px;color:var(--sub)">UPS · Unterwegs</span></div>
      <span style="font-size:15px">Mi 16. erwartet</span>
    </div>
  </div>
  <div style="position:absolute;bottom:111px;left:10px;right:10px;background:var(--card);border-top:calc(3 * var(--rule)) solid var(--ac);padding:18px 17px 20px">
    <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:13px">
      <b style="font:600 29px var(--font-head)">Sendung hinzufügen</b><span style="color:var(--ac);font-size:14px">Schließen</span>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;padding:15px 12px;background:var(--ac);color:var(--onac);border-radius:var(--radius)">
      <div><b style="font-size:19px">Scannen</b><br><span style="font-size:14px">Etikett oder Abholschein</span></div>
      <div style="width:29px;height:24px;border:var(--rule) solid var(--onac);display:flex;align-items:center"><div style="width:100%;border-top:var(--rule) solid var(--onac)"></div></div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:16px 3px;border-bottom:var(--rule) solid var(--hair)">
      <div><b style="font-size:18px;color:var(--ac)">Nummer einfügen</b><br><span style="font-size:14px;color:var(--sub)">Aus einer Mail oder Nachricht</span></div><b style="font-size:23px;color:var(--ac)">›</b>
    </div>
    <div style="display:flex;justify-content:space-between;color:var(--ac);font-size:15px;font-weight:600;padding-top:16px"><span>Von Hand eingeben</span><span>Rücksendung anlegen</span></div>
  </div>
  <nav style="position:absolute;bottom:28px;left:10px;right:10px;height:62px;background:var(--ink);color:var(--onac);border-radius:calc(2 * var(--radius));display:grid;grid-template-columns:82px 75px 56px 104px 53px;align-items:center;text-align:center;font:500 13px var(--font)">
    <b style="line-height:43px;border-bottom:var(--rule) solid var(--onac)">Sendungen</b><span>Abholen</span><b style="background:var(--ac);color:var(--onac);border-radius:var(--radius);font:500 34px/52px var(--font);transform:translateY(-11px)">×</b><span>Rücksendungen</span><span>Ich</span>
  </nav>
</div>
```

### 8-b Direktleser: Das mittlere Plus verwandelt den unteren Teil des aktuellen Registers direkt in einen Scanner mit alternativer Einfügefunktion statt eine weitere Auswahlseite aufzurufen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:19px 20px 0">
    <div style="display:flex;justify-content:space-between;font-size:14px;font-weight:600"><span>9:41</span><span>5G　86 %</span></div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:28px">
      <b style="font:700 41px var(--font-head)">Sendungen</b><b style="color:var(--ac);font-size:16px">Archiv</b>
    </div>
    <div style="display:flex;align-items:center;gap:13px;margin-top:23px">
      <span style="font:700 21px var(--font-head);color:var(--onac);background:var(--ac);padding:5px 12px;transform:skewX(-9deg)">MO 14.</span>
      <span style="font-size:16px">Eine Ankunft erwartet</span>
    </div>
    <div style="margin-top:20px;border-top:var(--rule) solid var(--ink)">
      <div style="display:flex;justify-content:space-between;align-items:center;padding:14px 0">
        <div><b style="font-size:18px">Sneaker</b><br><span style="font-size:15px;color:var(--sub)">DHL · In Zustellung</span></div>
        <b style="color:var(--ac);font-size:15px">Heute</b>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;padding:14px 0;border-top:var(--rule) solid var(--hair)">
        <div><b style="font-size:18px">Fotobuch</b><br><span style="font-size:15px;color:var(--sub)">Kiosk West · Abholen</span></div>
        <b style="color:var(--warn);font-size:15px">Bis Di 15.</b>
      </div>
    </div>
  </div>
  <div style="position:absolute;left:0;right:0;bottom:0;height:458px;background:var(--ink);color:var(--onac)">
    <div style="padding:20px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <b style="font:600 30px var(--font-head)">Etikett erfassen</b><span style="font-size:15px;color:var(--tint)">Abbrechen</span>
      </div>
      <div style="font-size:14px;color:var(--tint);margin-top:6px">Den Strichcode in den Rahmen halten.</div>
      <div style="height:145px;background:var(--sub);position:relative;margin-top:15px">
        <div style="position:absolute;top:22px;left:18px;width:42px;height:26px;border-left:calc(2 * var(--rule)) solid var(--onac);border-top:calc(2 * var(--rule)) solid var(--onac)"></div>
        <div style="position:absolute;top:22px;right:18px;width:42px;height:26px;border-right:calc(2 * var(--rule)) solid var(--onac);border-top:calc(2 * var(--rule)) solid var(--onac)"></div>
        <div style="position:absolute;bottom:22px;left:18px;width:42px;height:26px;border-left:calc(2 * var(--rule)) solid var(--onac);border-bottom:calc(2 * var(--rule)) solid var(--onac)"></div>
        <div style="position:absolute;bottom:22px;right:18px;width:42px;height:26px;border-right:calc(2 * var(--rule)) solid var(--onac);border-bottom:calc(2 * var(--rule)) solid var(--onac)"></div>
        <div style="position:absolute;top:72px;left:30px;right:30px;border-top:var(--rule) solid var(--tint)"></div>
      </div>
      <div style="display:flex;align-items:center;justify-content:space-between;margin-top:15px">
        <div style="background:var(--tint);color:var(--ac);font-weight:600;padding:13px 15px;border-radius:var(--radius)">Nummer einfügen</div>
        <div style="font-size:15px;font-weight:600">Von Hand eingeben</div>
      </div>
      <div style="font-size:13px;color:var(--tint);margin-top:12px">Das Kamerabild bleibt auf deinem iPhone.</div>
    </div>
  </div>
  <nav style="position:absolute;bottom:28px;left:10px;right:10px;height:62px;background:var(--card);color:var(--ink);border-radius:calc(2 * var(--radius));display:grid;grid-template-columns:82px 75px 56px 104px 53px;align-items:center;text-align:center;font:500 13px var(--font)">
    <b style="line-height:43px;border-bottom:var(--rule) solid var(--ac)">Sendungen</b><span>Abholen</span><b style="background:var(--ac);color:var(--onac);border-radius:var(--radius);font:500 34px/52px var(--font);transform:translateY(-11px)">×</b><span>Rücksendungen</span><span>Ich</span>
  </nav>
</div>
```

## 3. Empfehlung je Bildschirm

**Vorbehalt [Sicher]:** Der Auftrag nennt die Gewichte A–F, aber nicht deren inhaltliche Definitionen. Ich erfinde deshalb keine angeblich vorhandene Bewertungsrichtlinie. Für die nachfolgende Empfehlung verwende ich dieses ausdrücklich eigene Arbeitsraster.

| Kriterium | Gewicht | Bewertungsfrage |
|---|---:|---|
| A – Aufgabenerfolg | 25 % | Erkennt und erledigt der Nutzer seine wichtigste Aufgabe? |
| B – Eigenständigkeit | 20 % | Ist die Informationsarchitektur erkennbar anders als beim Leitbild? |
| C – Lesbarkeit | 15 % | Funktioniert der Bildschirm auch bei kurzem Blick und schlechtem Licht? |
| D – Bedienökonomie | 10 % | Wie viele Entscheidungen, Tipps und Handbewegungen benötigt er? |
| E – Produktwert und Vertrauen | 20 % | Vermittelt er den tatsächlichen Mehrwert, ohne falsche Erwartungen zu erzeugen? |
| F – Robustheit | 10 % | Verträgt er lange Wörter, andere Datenmengen und Ausnahmezustände? |

**Bewertungsmethode [Schätzung]:** Je Kriterium erhält die stärkere Variante dessen Gewicht, bei Gleichstand beide die Hälfte. Die resultierenden Punkte sind relative Entwurfsurteile, keine gemessenen Nutzertestergebnisse.

### 3.1 Entscheidungstabelle

| Bildschirm | A 25 | B 20 | C 15 | D 10 | E 20 | F 10 | a : b | Empfehlung |
|---|:---:|:---:|:---:|:---:|:---:|:---:|---:|---|
| 1 Start | a | b | a | a | = | a | 70 : 30 | **1-a Wochenregister** |
| 2 Hinzufügen | a | a | = | b | b | b | 52,5 : 47,5 | **2-a Lesefenster** |
| 3 Detail | a | b | a | a | a | a | 80 : 20 | **3-a Laufzettel** |
| 4 Abholen | a | a | a | a | = | b | 80 : 20 | **4-a Schalterzettel** |
| 5 Rücksendungen | a | b | a | a | a | a | 80 : 20 | **5-a Offene Rechnung** |
| 6 Ich | b | a | b | b | a | = | 45 : 55 | **6-b Erinnerungsplan** |
| 7 Einstieg | a | a | b | a | a | b | 75 : 25 | **7-a Erst ausprobieren** |
| 8 Menü/Plus | a | b | a | b | a | a | 70 : 30 | **8-a Werkzeuglade** |

### 3.2 Begründung nach A–F

| Bildschirm | A – Aufgabe | B – Eigenständigkeit | C – Lesbarkeit | D – Bedienung | E – Wert/Vertrauen | F – Robustheit |
|---|---|---|---|---|---|---|
| **1-a** | Mehrere erwartete Ankünfte gleichzeitig sichtbar. | b ist mit der satzförmigen Tagesausgabe noch eigenwilliger. | a verschwendet weniger Fläche für eine einzelne Aussage. | Fristen und Geld ohne Registerwechsel erreichbar. | Beide zeigen den Mehrwert gegenüber reiner Verfolgung. | a skaliert mit weiteren Tabellenzeilen besser. |
| **2-a** | Ein Etikett kann ohne Formular erfasst werden. | Der Scanner bestimmt die gesamte obere Bildschirmhälfte. | Beide zeigen Nummer und Ergebnis deutlich. | b spart bei Mehrdeutigkeit die zusätzliche Speicherentscheidung. | b macht die bestehende Unsicherheit ausdrücklich sichtbar. | b funktioniert auch ohne Kamerazugriff und bei unbekannten Nummern. |
| **3-a** | Aktueller Stand und nächster Handlungsschritt stehen unmittelbar zusammen. | b unterscheidet sich durch die horizontale Strecke stärker. | a erlaubt vollständige Statusbezeichnungen. | Der wichtigste Statuswechsel braucht einen Tipp. | Manuelle Herkunft und offizieller Paketdienst sind sauber getrennt. | Neue Ereignisse lassen sich ohne Umbau ergänzen. |
| **4-a** | Wesentliches an der Ladentheke: Code, Ort und Frist. | Der eigenständige Abholbeleg ist ein wiedererkennbares Produktmerkmal. | Größter zusammenhängender Codebereich. | Abgeholt direkt am Beleg bestätigen. | Beide machen Fristen sichtbar. | b bewältigt viele Abholstellen und unterschiedliche Abholverfahren besser. |
| **5-a** | Betrag, Versanddatum und nächste Handlung sind pro Rücksendung eindeutig. | b besitzt die ungewöhnlichere Visualisierung. | Die Geldtabelle verlangt keine Achseninterpretation. | Erstattung unmittelbar zur betreffenden Rücksendung bestätigen. | Weniger Gefahr, vergangene Zeit als erreichten Bearbeitungsfortschritt zu missverstehen. | a funktioniert auch mit drei Monaten Abstand oder fehlendem Erwartungsdatum. |
| **6-b** | Häufiger benötigte Einstellungen sind direkt sichtbar. | a ist mit dem Datenbeleg origineller. | Die vier Uhrzeiten sind schneller überprüfbar. | Weniger Untermenüs bei Erinnerungsänderungen. | a erklärt das Datenschutzversprechen überzeugender. | Beide benötigen zusätzliche Detailseiten für Sonderfälle. |
| **7-a** | Erst die App benutzen, dann gegebenenfalls kaufen. | Die Produktvorschau ersetzt die generische Premium-Werbung. | b erleichtert den unmittelbaren Funktionsvergleich. | Kostenloser Einstieg ohne Suchaufwand. | Keine künstliche Zugangssperre, kein unbelegtes Live-Versprechen. | b ist als gesonderte Tarifseite besser wiederverwendbar. |
| **8-a** | Die häufigsten beiden Erfassungswege sind gleich beim Öffnen verständlich. | b ist mit dem integrierten Scanner auffälliger. | a trennt Handlungsoptionen klar vom Hintergrund. | b spart beim Scanner einen Tipp. | a verlangt keine Kamera, bevor der Nutzer überhaupt scannen will. | a bleibt bei verweigerter Kameraberechtigung und weiteren Erfassungswegen brauchbar. |

### 3.3 Strukturabstand zu den acht Vorlagen

**[Entwurfsprüfung]** Ich zähle nur tatsächlich veränderte Aufbauentscheidungen, keine Farbe, Schrift oder Umbenennung. Die Zahlen sind eine strukturelle Gegenprüfung anhand der gelieferten Nachzeichnungen, keine unabhängige Blindprüfung.

H = Hauptelement, A = Anordnung, D = Diagrammart, K = Hauptknöpfe, G = Gruppierung, T = Bildschirm-Aufteilung.

| Variante | H | A | D | K | G | T | Unterschiede | Wesentlicher Abstand |
|---|:---:|:---:|:---:|:---:|:---:|:---:|---:|---|
| 1-a | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6 | Wochenband und Aufgabenregister |
| 1-b | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 | Tagesaussage mit separater Aufgabenliste |
| 2-a | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 | Scanner vor Eingabefeldern |
| 2-b | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 | Nummernbeleg mit Entscheidungszeilen |
| 3-a | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6 | Zeitregister statt Karte und Punktkette |
| 3-b | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6 | Waagerechte Ortsfolge und Archivaktionen |
| 4-a | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6 | Abholbeleg statt Versandchronik |
| 4-b | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6 | Ortsregister mit separatem Codebereich |
| 5-a | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 | Erstattungsbuch statt Zustellarchiv |
| 5-b | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6 | Geldsumme und Datumsachse |
| 6-a | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 | Datenbilanz vor Einstellungen |
| 6-b | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 | Erinnerungsplan statt Premium-Einstieg |
| 7-a | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 | Produktbeispiel und Gratis-Einstieg |
| 7-b | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 | Leistungs- und Tarifvergleich |
| 8-a | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 | Fünf Register mit geöffneter Werkzeuglade |
| 8-b | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 | Direkt integrierter Scanner |

### 3.4 Was ich vor der Freigabe ausdrücklich ändern würde

Diese Punkte beeinflussen die empfohlenen Bildschirme unmittelbar.

| Priorität | Betroffen | Problem | Entscheidung |
|---|---|---|---|
| **Sperrpunkt** | 2, 8 | Drei Tipps und eine zusätzliche Dienstauswahl sind nicht automatisch miteinander vereinbar. | Normalfall: Plus → Scannen/Einfügen → Speichern. Mehrdeutigkeit: ausdrücklich beschriftetes „Wählen und speichern“ aus 2-b. Manuelle Suche separat messen. |
| **Sperrpunkt** | 1, 3 | Ohne angeschlossenen Abfragedienst entsteht leicht der Eindruck automatischer Verfolgung. | Manuell gepflegte Daten entsprechend kennzeichnen. Keine versprochene Aktualität, keine erfundene Ankunft. |
| **Sperrpunkt** | 4 | Ein selbst eingetragener Zahlencode ist kein universell gültiger Abholnachweis. | Nur tatsächlich erhaltene statische Codes anzeigen. Bei dynamischem Code, erforderlicher Dienst-App oder Identitätsprüfung auf das Originalverfahren verweisen. Keinen Ersatzcode generieren. |
| **Sperrpunkt** | 6 | „Nichts wird dort gespeichert“ ist eine technische und vertragliche Behauptung, keine Designentscheidung. | Vor Veröffentlichung Anbieterbedingungen und Protokollierung prüfen; vorher keine absolute Zusicherung verwenden. |
| **Hoch** | 5 | Der wichtigste Vorsprung darf in der kostenlosen Fassung nicht vollständig unsichtbar sein. | Einzelne Rücksendungen, Fristen und Erstattungen kostenlos nutzbar lassen. Die gemeinsame Geldübersicht und unbegrenzte Verwaltung als Plus-Nutzen testen. |
| **Hoch** | 7 | Eine sofortige Abo-Seite beim ersten Öffnen verlangt Vertrauen, bevor der Nutzer Nutzen erlebt hat. | 7-a als Einstieg; 7-b erst beim ausdrücklich gewählten Tarifvergleich oder am sinnvollen Nutzungslimit. |
| **Hoch** | 7 | Der Entwurf nimmt einen siebentägigen Test beim Jahresabo an. Das ist noch keine bestätigte Store-Konfiguration. | Tatsächliche Preise, Laufzeiten und Angebotsberechtigung aus StoreKit verwenden. Ohne Berechtigung keinen kostenlosen Test anzeigen. |
| **Hoch** | 8 | Fünf beschriftete Positionen einschließlich „Rücksendungen“ sind auf 390 px bereits eng. | Bei großen Schriftstufen und allen acht Sprachen reale Layouts prüfen. Nicht durch pauschales Verkleinern der Schrift lösen. |

**App-Store-Einordnung [Gedächtnis]:** Bei automatisch verlängerbaren Abos sind verständliche Angaben zu Leistung, Preis, Laufzeit und Verlängerung sowie erreichbare Datenschutz- und Nutzungsbedingungen wesentlich. Die angebotenen Käufe müssen wiederherstellbar sein. Ich habe die am 14.12.2026 gültigen Apple-Richtlinien nicht live geprüft; die Entwürfe sind deshalb keine Zusicherung einer Store-Freigabe.

**Preisurteil [Schätzung]:** 9,99 € jährlich und 1,99 € monatlich sind brauchbare Testpreise, aber kein belegtes Optimum. Das Jahresabo ist gegenüber zwölf Monatszahlungen rechnerisch rund **58,2 % günstiger**. Das ist ein beträchtlicher Abstand. Ohne funktionierende automatische Statusabfrage würde ich besonders das Monatsabo nicht offensiv bewerben.

**Meine endgültige Kombination: 1-a · 2-a · 3-a · 4-a · 5-a · 6-b · 7-a · 8-a.**

Dabei sind 2-b als notwendiger Unsicherheitszustand, 3-b als Archivzustand, der Datenbeleg aus 6-a und 7-b als freiwillige Tarifseite ausdrücklich weiterzuverwenden. Sie sind funktional zu wertvoll, um sie lediglich als unterlegene Gestaltungsvarianten abzulegen.

Der stärkste eigene Produktkern ist nicht der Scanner und auch nicht die violette Gestaltung. **Es ist die gemeinsame Sicht auf erwartete Pakete, drohende Fristen und noch fehlendes Geld.** Genau das muss der Startbildschirm innerhalb weniger Sekunden verständlich machen.
