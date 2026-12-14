# Gegenlesen: frage-design-wegbuch-entwurf-1

Stand: 2026-12-14 19:23 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-wegbuch-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-wegbuch-soll.md · geschätzte Kosten: 0.97 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil

### Wegbuch — „Kilometersatz“

**Inspiration:** Die präzise Typografie eines mechanischen Kilometerzählers trifft auf die Informationsordnung eines gedruckten Streckenbuchs und die Signalwirkung gelber Fahrbahnmarkierungen.

**Schriftpaar:** IBM Plex Sans (400, 500, 600, 700) und IBM Plex Mono (500, 600, 700), beide bei Google Fonts erhältlich. Für die App lokal einbinden, nicht zur Laufzeit von Google laden.

```css
:root {
  --bg: #F3F2F6;
  --card: #FFFFFF;
  --ink: #211D2B;
  --sub: #595365;
  --line: #B9B4C3;
  --hair: 1px solid var(--line);
  --ac: #FFDA32;
  --onac: #211B13;
  --ac2: #562E91;
  --warn: #A32236;
  --ok: #176047;
  --tint: #E7DFF6;
  --radius: 4px;
  --rule: 3px solid var(--ink);
  --font: "IBM Plex Sans", sans-serif;
  --font-head: "IBM Plex Sans", sans-serif;
  --font-num: "IBM Plex Mono", monospace;
}
```

| Gestaltungsmittel | Festlegung |
|---|---|
| Grundfläche | Kühles, sehr helles Papiergrau. Weiß nur für tatsächlich bearbeitbare oder hervorgehobene Flächen. |
| Hauptmarke 1: Kilometerfalz | Gelber, rechtsbündiger Abschnitt mit schwarzer Monospace-Zahl. Kennzeichnet die gefahrene Strecke, nicht irgendeine Kennzahl. |
| Hauptmarke 2: Fristlineal | Sieben Teilstriche bzw. Datumspositionen, die den zeitlichen Handlungsbedarf sichtbar machen. Kein dekorativer Fortschrittsbalken. |
| Hauptmarke 3: Buchkante | Kräftiger dunkler Trennstrich vor verbindlichen Aktionen und zwischen abgeschlossenen Buchabschnitten. |
| Typografie | 32–42 px für Seitentitel und Schlüsselzahlen, 19–24 px für Orte und Hauptaufgaben, 16–18 px für Bedienelemente, 14–15 px für Zusatzinformationen. |
| Farben | Gelb = Handlung oder Kilometerfalz; Violett = Auswahl; Dunkelrot = tatsächlicher Handlungsbedarf; Dunkelgrün = überprüfter Zustand. Farbe nie als einziges Signal. |
| Bedienung | Große rechteckige Aktionsflächen, überwiegend zeilenbasierte Auswahl, keine schwebenden Karten. Wischen bekommt eine sichtbare Alternative. |
| Sprache | Keine fest vorgegebenen Textbreiten für Feldbezeichnungen im späteren Produkt. Zahlen, Einheiten und Kennzeichen bleiben möglichst zusammen. |

**Einordnung der Sicherheit meiner Aussagen:**

- **Sicher aus dem Auftrag:** Funktionsumfang, Zielgruppe, lokale Speicherung und der beschriebene Aufbau des Vergleichsprodukts. Letzterer ist eine bereitgestellte Beschreibung, keine von mir überprüfte Sichtung der App.
- **Aus dem Gedächtnis:** Apples Gestaltungsrichtlinien verwenden 44 × 44 Punkte als übliche Mindestzielgröße für berührbare Elemente. Die App-Review-Regeln zu Nachahmungen und wiederholten Apps sind keine mathematische Gestaltungsprüfung. Drei abweichende Aufbaupunkte garantieren keine Freigabe.
- **Entwurfsentscheidung:** Farben, Abstände, Schriftgrößen, Prioritäten und sämtliche folgenden Bewertungen. Sie sind nicht durch Nutzertests abgesichert. Alle Fahrtdaten sind fiktive, absichtlich zusammenhängende Beispieldaten.

**Zwei notwendige Widersprüche zum Soll:**

1. Eine geschäftliche Fahrt mit fehlenden Pflichtangaben darf nicht durch einen Wisch oder „Alle bestätigen“ unbemerkt abgeschlossen werden. Der Ein-Wisch-Ablauf gilt für vollständige Vorschläge. Andernfalls öffnet sich „Einordnen“.
2. Die sieben Tage behandle ich als vorgegebene Bearbeitungsfrist des Produkts, nicht als pauschale Rechtsgarantie für sämtliche Fahrten und beide Länder. Der deutsche 1-%-Vergleich gehört nicht ungeprüft in die österreichische Oberfläche.

## 2. Bildschirm-Entwürfe

Die folgenden 14 Blöcke verwenden ausschließlich die Variablen aus Abschnitt 1. Die Schriften müssen im umgebenden Dokument geladen sein. Die Entwürfe sind statisch; Wischbewegungen, Eingaben, Auswahlzustände und Navigation sind visuell dargestellt, nicht implementiert.

Die Unterschiede beziehen sich jeweils auf den **beschriebenen** Aufbau des Marktführers. Wo dessen tatsächliche Bildschirmaufteilung unbekannt ist, sind sie Entwurfsabgrenzungen und keine behaupteten Beobachtungen. Die spätere Ausbaustufe mit Tacho-Foto, Auto-Erfassung und Vergleichsrechner ist in ausgewählten Varianten bereits sichtbar.

### 1-a Fristlineal: Ein datiertes Sieben-Tage-Lineal, nach Fälligkeit geordnete Buchzeilen und eine feste Sammelaktion ersetzen den oberen Erfassungsschalter und die Folge einzelner Fahrtkarten.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 20px 0">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <b style="font:700 36px/44px var(--font-head)">Eingang</b>
      <span style="font:600 17px var(--font-num)">03 offen</span>
    </div>
    <div style="font-size:15px;color:var(--sub);margin-top:3px">Montag, 14. Dezember · BN WK 42</div>
    <div style="margin-top:23px;border-top:var(--rule);padding-top:10px">
      <div style="display:flex;justify-content:space-between;font-size:15px">
        <b>Frist endet im Dezember</b>
        <b style="color:var(--warn)">1 heute</b>
      </div>
      <div style="display:grid;grid-template-columns:repeat(7,1fr);gap:4px;margin-top:10px;text-align:center;font:600 17px/33px var(--font-num)">
        <div style="background:var(--ac);color:var(--onac);border-bottom:var(--rule)">14</div>
        <div style="border-bottom:var(--hair);color:var(--sub)">15</div>
        <div style="background:var(--tint);border-bottom:var(--rule)">16</div>
        <div style="border-bottom:var(--hair);color:var(--sub)">17</div>
        <div style="border-bottom:var(--hair);color:var(--sub)">18</div>
        <div style="background:var(--tint);border-bottom:var(--rule)">19</div>
        <div style="border-bottom:var(--hair);color:var(--sub)">20</div>
      </div>
      <div style="display:grid;grid-template-columns:repeat(7,1fr);gap:4px;text-align:center;font:500 14px/24px var(--font-num)">
        <b>1</b><span></span><b>1</b><span></span><span></span><b>1</b><span></span>
      </div>
    </div>
    <div style="margin-top:12px;border-top:var(--rule)">
      <div style="padding:13px 0 15px;border-bottom:var(--hair)">
        <span style="float:right;background:var(--ac);color:var(--onac);padding:7px 8px;font:700 17px var(--font-num)">18 km</span>
        <b style="font-size:15px;color:var(--warn)">Heute fällig</b>
        <div style="font-size:23px;font-weight:700;margin:5px 0">Bonn → Siegburg</div>
        <div style="font-size:15px;color:var(--sub)">07.12. · 08:10–08:42</div>
        <div style="font-size:16px;margin-top:5px"><b>Geschäftlich</b> · Druckabnahme</div>
      </div>
      <div style="padding:13px 0 15px;border-bottom:var(--hair)">
        <span style="float:right;background:var(--ac);color:var(--onac);padding:7px 8px;font:700 17px var(--font-num)">18 km</span>
        <b style="font-size:15px;color:var(--ac2)">Noch 2 Tage</b>
        <div style="font-size:23px;font-weight:700;margin:5px 0">Siegburg → Bonn</div>
        <div style="font-size:15px;color:var(--sub)">09.12. · 13:10–13:42</div>
        <div style="font-size:16px;margin-top:5px"><b>Privat</b> · Vorschlag</div>
      </div>
      <div style="padding:13px 0 15px;border-bottom:var(--hair)">
        <span style="float:right;background:var(--ac);color:var(--onac);padding:7px 8px;font:700 17px var(--font-num)">22 km</span>
        <b style="font-size:15px;color:var(--ac2)">Noch 5 Tage</b>
        <div style="font-size:23px;font-weight:700;margin:5px 0">Bonn → Brühl</div>
        <div style="font-size:15px;color:var(--sub)">12.12. · 10:15–10:48</div>
        <div style="font-size:16px;margin-top:5px"><b>Geschäftlich</b> · Aufmaß</div>
      </div>
    </div>
  </div>
  <div style="position:absolute;bottom:108px;left:20px;right:20px">
    <div style="display:flex;justify-content:space-between;font-size:15px;font-weight:600;margin-bottom:12px">
      <span>← Privat</span><span style="color:var(--sub)">Wischen</span><span>Geschäftlich →</span>
    </div>
    <div style="background:var(--ink);color:var(--card);padding:16px;text-align:center;font-size:18px;font-weight:700;border-radius:var(--radius)">Alle bestätigen · 3</div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1.35fr 1fr 52px 1fr .85fr;align-items:center;text-align:center;height:64px;padding-bottom:24px;background:var(--card);border-top:var(--rule);font-size:15px">
    <b style="color:var(--ac2)">Eingang 3</b><span>Fahrten</span><b style="background:var(--ac);color:var(--onac);font-size:31px;line-height:48px;border-radius:var(--radius)">＋</b><span>Bericht</span><span>Mehr</span>
  </div>
</div>
```

### 1-b Abreißzettel: Eine einzelne dringende Fahrt, ein rückwärts lesbarer Friststreifen und zwei direkte Entscheidungsflächen stehen über einer kompakten Warteschlange statt einer gleichgewichteten Kartenliste.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <b style="font-size:33px">Eingang</b>
      <span style="font:600 15px var(--font-num)">01 / 03</span>
    </div>
    <div style="margin-top:20px;background:var(--ink);color:var(--card);padding:16px 16px 13px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:24px;color:var(--ac)">Heute fällig</b>
        <span style="font:500 15px var(--font-num)">14.12.</span>
      </div>
      <div style="display:grid;grid-template-columns:repeat(7,1fr);gap:4px;margin:14px 0 7px">
        <div style="height:8px;background:var(--line)"></div><div style="background:var(--line)"></div><div style="background:var(--line)"></div><div style="background:var(--line)"></div><div style="background:var(--line)"></div><div style="background:var(--line)"></div><div style="background:var(--ac)"></div>
      </div>
      <div style="display:flex;justify-content:space-between;font-size:14px"><span>Gefahren am 07.12.</span><b>Tag 7</b></div>
    </div>
    <div style="background:var(--card);padding:17px 16px 0;border-bottom:var(--rule)">
      <span style="float:right;background:var(--ac);color:var(--onac);font:700 21px var(--font-num);padding:9px 10px;margin-right:-16px">18 km</span>
      <div style="font:500 15px var(--font-num);color:var(--sub)">08:10 — 08:42</div>
      <div style="font-size:32px;font-weight:700;line-height:38px;margin-top:11px">Bonn<br>→ Siegburg</div>
      <div style="margin-top:13px;font-size:18px;font-weight:600">Druckabnahme</div>
      <div style="font-size:16px;color:var(--sub);margin-top:3px">Kern Druck GmbH · BN WK 42</div>
      <div style="display:flex;justify-content:space-between;align-items:center;margin-top:14px;border-top:var(--hair);min-height:45px;font-size:15px">
        <span>Vorschlag: geschäftlich</span><b style="color:var(--ac2)">Ändern</b>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:1fr 1.35fr;gap:6px;margin-top:9px;font-size:17px;font-weight:700;text-align:center">
      <div style="line-height:52px;background:var(--tint);color:var(--ac2);border-radius:var(--radius)">← Privat</div>
      <div style="line-height:52px;background:var(--ac);color:var(--onac);border-radius:var(--radius)">Geschäftlich →</div>
    </div>
    <div style="font-size:14px;color:var(--sub);margin-top:8px">Tippen oder die Fahrt zur Seite wischen.</div>
    <div style="display:flex;align-items:baseline;justify-content:space-between;margin-top:22px;border-bottom:var(--rule);padding-bottom:8px">
      <b style="font-size:20px">Danach</b><span style="font-size:15px">2 Fahrten</span>
    </div>
    <div style="padding:11px 0;border-bottom:var(--hair);font-size:16px">
      <span style="float:right;font:600 15px var(--font-num)">18 km</span><b>Siegburg → Bonn</b>
      <div style="font-size:14px;color:var(--sub);margin-top:3px">Privat · fällig am 16.12.</div>
    </div>
    <div style="padding:11px 0;border-bottom:var(--hair);font-size:16px">
      <span style="float:right;font:600 15px var(--font-num)">22 km</span><b>Bonn → Brühl</b>
      <div style="font-size:14px;color:var(--sub);margin-top:3px">Aufmaß · fällig am 19.12.</div>
    </div>
  </div>
  <div style="position:absolute;bottom:103px;left:20px;right:20px;line-height:46px;text-align:center;font-size:17px;font-weight:700;color:var(--ac2);border:var(--hair);border-radius:var(--radius)">Alle bestätigen · 3</div>
  <div style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1.35fr 1fr 52px 1fr .85fr;align-items:center;text-align:center;height:64px;padding-bottom:24px;background:var(--card);border-top:var(--rule);font-size:15px">
    <b style="color:var(--ac2)">Eingang 3</b><span>Fahrten</span><b style="background:var(--ac);color:var(--onac);font-size:31px;line-height:48px;border-radius:var(--radius)">＋</b><span>Bericht</span><span>Mehr</span>
  </div>
</div>
```

### 2-a Streckensatz: Ein zweizeiliger Streckenplan, eine dreiteilige Fahrtartwahl und ein geschlossenes Pflichtangabenregister ersetzen die schrittweise Auswahl von Zweck und optionalen Details.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:51px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:16px">
      <b style="color:var(--ac2)">‹ Eingang</b><b style="color:var(--warn)">Heute fällig</b>
    </div>
    <div style="font:700 34px/42px var(--font-head);margin:15px 0 13px">Einordnen</div>
    <div style="border-top:var(--rule);border-bottom:var(--hair);padding:13px 0">
      <span style="float:right;background:var(--ac);color:var(--onac);font:700 18px var(--font-num);padding:8px">18 km</span>
      <div style="display:grid;grid-template-columns:69px 1fr;align-items:center;row-gap:7px">
        <span style="font:500 15px var(--font-num)">08:10</span><b style="font-size:21px">Bonn</b>
        <span style="font:500 15px var(--font-num)">08:42</span><b style="font-size:21px">Siegburg</b>
      </div>
      <div style="font-size:15px;margin-top:11px;color:var(--sub)">Mo., 07.12.2026 · Golf · BN WK 42</div>
    </div>
    <div style="font-size:15px;font-weight:600;margin-top:19px">Fahrtart</div>
    <div style="display:grid;grid-template-columns:1.35fr .8fr 1.15fr;gap:3px;text-align:center;font-size:15px;font-weight:600;margin-top:8px">
      <div style="background:var(--ink);color:var(--card);line-height:48px;border-radius:var(--radius)">Geschäftlich</div>
      <div style="background:var(--card);line-height:48px;border-radius:var(--radius)">Privat</div>
      <div style="background:var(--card);line-height:48px;border-radius:var(--radius)">Arbeitsweg</div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:23px">
      <b style="font-size:21px">Pflichtangaben</b>
      <b style="font-size:14px;color:var(--ok)">3 von 3 ausgefüllt</b>
    </div>
    <div style="background:var(--card);border-top:var(--rule);margin-top:9px;padding:0 13px">
      <div style="padding:11px 0;border-bottom:var(--hair)">
        <div style="font-size:14px;color:var(--sub)">Reiseziel</div>
        <div style="font-size:18px;font-weight:600;margin-top:4px">Markt 12, 53721 Siegburg</div>
      </div>
      <div style="padding:11px 0;border-bottom:var(--hair)">
        <div style="font-size:14px;color:var(--sub)">Zweck der Fahrt</div>
        <div style="font-size:18px;font-weight:600;margin-top:4px">Druckabnahme</div>
      </div>
      <div style="padding:11px 0">
        <div style="font-size:14px;color:var(--sub)">Geschäftspartner</div>
        <div style="font-size:18px;font-weight:600;margin-top:4px">Kern Druck GmbH</div>
      </div>
    </div>
    <div style="font-size:15px;line-height:21px;color:var(--sub);padding-top:11px">Aus dem gespeicherten Ort übernommen. Zum Ändern auf den Eintrag tippen.</div>
  </div>
  <div style="position:absolute;left:20px;right:20px;bottom:109px;background:var(--ac);color:var(--onac);text-align:center;font-size:18px;font-weight:700;line-height:56px;border-radius:var(--radius)">Geschäftlich bestätigen</div>
  <div style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1.35fr 1fr 52px 1fr .85fr;align-items:center;text-align:center;height:64px;padding-bottom:24px;background:var(--card);border-top:var(--rule);font-size:15px">
    <b style="color:var(--ac2)">Eingang 3</b><span>Fahrten</span><b style="background:var(--ac);color:var(--onac);font-size:31px;line-height:48px;border-radius:var(--radius)">＋</b><span>Bericht</span><span>Mehr</span>
  </div>
</div>
```

### 2-b Buchungsprobe: Eine Vorschau des späteren Bucheintrags, eine sichtbare Fehlstelle und einzeln beschriftete Korrekturzeilen stellen die Vollständigkeit vor die Bestätigung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="display:flex;justify-content:space-between;font-size:16px;font-weight:600">
      <span style="color:var(--ac2)">‹ Zurück</span><span>07.12.2026</span>
    </div>
    <div style="margin-top:21px;font-size:32px;font-weight:700">Fahrt prüfen</div>
    <div style="font-size:16px;color:var(--sub);margin-top:4px">So erscheint die Fahrt im Buch:</div>
    <div style="background:var(--ink);color:var(--card);padding:17px 15px;margin-top:14px">
      <div style="display:flex;justify-content:space-between;font:500 15px var(--font-num)"><span>BN WK 42</span><span>08:10–08:42</span></div>
      <div style="font-size:23px;font-weight:700;margin-top:17px">Bonn → Siegburg</div>
      <div style="margin-top:7px;font-size:16px">Markt 12, 53721 Siegburg</div>
      <div style="margin-top:16px;border-top:var(--hair);padding-top:12px;font-size:16px;line-height:24px">
        <span style="float:right;background:var(--ac);color:var(--onac);font:700 17px var(--font-num);padding:7px">18 km</span>
        <b>Geschäftlich</b><br>Druckabnahme
      </div>
      <div style="font-size:15px;margin-top:8px;color:var(--ac);font-weight:600">Geschäftspartner fehlt</div>
    </div>
    <div style="font-size:15px;margin-top:18px;font-weight:600">Fahrtart ändern</div>
    <div style="display:flex;justify-content:space-between;align-items:center;height:48px;border-bottom:var(--hair);font-size:16px">
      <b style="color:var(--ac2);border-bottom:var(--rule);padding:12px 0">Geschäftlich</b>
      <span>Privat</span><span>Arbeitsweg</span>
    </div>
    <div style="margin-top:16px;font-size:19px;font-weight:700">Angaben ergänzen</div>
    <div style="margin-top:9px;background:var(--card);border-left:var(--rule);border-color:var(--warn);padding:12px">
      <div style="font-size:14px;color:var(--warn);font-weight:600">Geschäftspartner · erforderlich</div>
      <div style="font-size:18px;color:var(--sub);margin-top:5px">Firma oder Name eingeben</div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:15px;min-height:48px;border-bottom:var(--hair)">
      <span>Zuletzt an diesem Ort</span><b style="color:var(--ac2)">Kern Druck GmbH</b>
    </div>
    <div style="font-size:16px;font-weight:600;line-height:44px;color:var(--ac2)">Reiseziel oder Zweck ändern →</div>
  </div>
  <div style="position:absolute;left:20px;right:20px;bottom:109px">
    <div style="background:var(--ac);color:var(--onac);text-align:center;font-weight:700;font-size:18px;line-height:55px;border-radius:var(--radius)">Geschäftspartner ergänzen</div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1.35fr 1fr 52px 1fr .85fr;align-items:center;text-align:center;height:64px;padding-bottom:24px;background:var(--card);border-top:var(--rule);font-size:15px">
    <b style="color:var(--ac2)">Eingang 3</b><span>Fahrten</span><b style="background:var(--ac);color:var(--onac);font-size:31px;line-height:48px;border-radius:var(--radius)">＋</b><span>Bericht</span><span>Mehr</span>
  </div>
</div>
```

### 3-a Schreibpult: Ein fahrzeugbezogenes Aktionsblatt mit sichtbarem Tachostand, unterschiedlich gewichteten Eingabemöglichkeiten und einer getrennten Startfläche ersetzt den direkten Einstieg in ein Fahrtformular.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--card);height:303px;padding:52px 20px 0;box-sizing:border-box">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <b style="font-size:17px">Golf · BN WK 42</b>
      <span style="font-size:15px;color:var(--ac)">Fahrzeug ändern</span>
    </div>
    <div style="margin-top:39px;font-size:15px">Letzter eingetragener Tachostand</div>
    <div style="margin-top:7px;font:600 45px/56px var(--font-num)">42.386<span style="font-size:22px"> km</span></div>
    <div style="display:flex;align-items:flex-end;gap:5px;height:24px;margin-top:6px;border-bottom:var(--hair)">
      <div style="width:3px;height:20px;background:var(--ac)"></div>
      <div style="flex:1;height:9px;border-left:var(--hair)"></div>
      <div style="flex:1;height:9px;border-left:var(--hair)"></div>
      <div style="flex:1;height:9px;border-left:var(--hair)"></div>
      <div style="flex:1;height:9px;border-left:var(--hair)"></div>
      <div style="flex:1;height:18px;border-left:var(--hair)"></div>
      <div style="flex:1;height:9px;border-left:var(--hair)"></div>
      <div style="flex:1;height:9px;border-left:var(--hair)"></div>
      <div style="flex:1;height:9px;border-left:var(--hair)"></div>
      <div style="flex:1;height:9px;border-left:var(--hair)"></div>
      <div style="height:20px;border-left:var(--hair)"></div>
    </div>
    <div style="font-size:15px;margin-top:12px">12.12.2026 · Brühl</div>
  </div>
  <div style="padding:22px 20px">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font-size:30px">Eintragen</b>
      <span style="font-size:16px;color:var(--ac2);font-weight:600">Schließen</span>
    </div>
    <div style="margin-top:20px;border-top:var(--rule);padding:19px 0;border-bottom:var(--hair)">
      <span style="float:right;font-size:25px">→</span>
      <b style="font-size:23px">Fahrt von Hand</b>
      <div style="margin-top:5px;font-size:16px;color:var(--sub)">Start, Ziel und gefahrene Strecke</div>
    </div>
    <div style="padding:18px 0;border-bottom:var(--hair)">
      <span style="float:right;font-size:25px">→</span>
      <b style="font-size:23px">Kilometerstand</b>
      <div style="margin-top:5px;font-size:16px;color:var(--sub)">Aktuellen Wert vom Tacho eingeben</div>
    </div>
    <div style="margin-top:24px;font-size:16px;font-weight:600">Jetzt losfahren?</div>
    <div style="background:var(--ac);color:var(--onac);font-size:20px;font-weight:700;line-height:60px;padding:0 15px;border-radius:var(--radius);margin-top:9px">
      Fahrt starten <span style="float:right">→</span>
    </div>
    <div style="font-size:15px;color:var(--sub);margin-top:10px">Die Aufzeichnung endet, wenn du sie stoppst.</div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1.35fr 1fr 52px 1fr .85fr;align-items:center;text-align:center;height:64px;padding-bottom:24px;background:var(--card);border-top:var(--rule);font-size:15px">
    <span>Eingang 3</span><span>Fahrten</span><b style="background:var(--ink);color:var(--card);font-size:30px;line-height:48px;border-radius:var(--radius)">×</b><span>Bericht</span><span>Mehr</span>
  </div>
</div>
```

### 3-b Fahrtenschalter: Eine zustandsabhängige Aufzeichnungsfläche, eine direkt erreichbare Tachoauswahl und ein nachgeordneter Handeintrag bilden ein Bedienfeld statt eines gewöhnlichen Hinzufügen-Menüs.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:31px">Neue Eingabe</b><span style="font-size:16px;color:var(--ac2);font-weight:600">Fertig</span>
    </div>
    <div style="font-size:16px;color:var(--sub);margin-top:6px">Golf · BN WK 42</div>
    <div style="margin-top:25px;padding:17px 15px;background:var(--ac);color:var(--onac)">
      <div style="display:flex;justify-content:space-between;font-size:16px;font-weight:600">
        <span>Fahrt läuft</span><span>seit 13:10 Uhr</span>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:baseline;border-bottom:var(--rule);padding:13px 0 12px">
        <b style="font:700 40px var(--font-num)">8,4 km</b>
        <span style="font:600 20px var(--font-num)">00:17</span>
      </div>
      <div style="font-size:16px;margin-top:12px">Start: Kölnstraße 8, Brühl</div>
      <div style="background:var(--ink);color:var(--card);border-radius:var(--radius);margin-top:18px;text-align:center;font-size:19px;font-weight:700;line-height:56px">Fahrt beenden</div>
      <div style="font-size:15px;margin-top:10px">Danach im Eingang einordnen.</div>
    </div>
    <div style="margin-top:28px;border-top:var(--rule);padding-top:14px">
      <b style="font-size:24px">Kilometerstand</b>
      <div style="font-size:16px;margin-top:5px;color:var(--sub)">Letzter Stand: 42.386 km</div>
      <div style="display:grid;grid-template-columns:1fr 1fr;gap:7px;margin-top:14px;font-size:17px;font-weight:600;text-align:center">
        <div style="background:var(--card);border:var(--hair);line-height:54px;border-radius:var(--radius)">Zahl eingeben</div>
        <div style="background:var(--tint);color:var(--ac2);line-height:56px;border-radius:var(--radius)">Tacho-Foto</div>
      </div>
    </div>
    <div style="margin-top:25px;border-top:var(--hair);padding:18px 0">
      <span style="float:right;font-size:25px">→</span>
      <b style="font-size:22px">Fahrt von Hand</b>
      <div style="font-size:16px;margin-top:5px;color:var(--sub)">Eine frühere Fahrt nachtragen</div>
    </div>
    <div style="margin-top:14px;border-left:var(--rule);padding:3px 12px;font-size:15px;line-height:21px;color:var(--sub)">Eingaben bitte nur bei stehendem Fahrzeug vornehmen.</div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1.35fr 1fr 52px 1fr .85fr;align-items:center;text-align:center;height:64px;padding-bottom:24px;background:var(--card);border-top:var(--rule);font-size:15px">
    <span>Eingang 3</span><span>Fahrten</span><b style="background:var(--ink);color:var(--card);font-size:30px;line-height:48px;border-radius:var(--radius)">×</b><span>Bericht</span><span>Mehr</span>
  </div>
</div>
```

### 4-a Tachokette: Eine durchgehende Kilometerachse, unmittelbar zwischen Fahrten eingetragene Lücken und eingebettete Korrekturzeilen machen aus der Fahrtensammlung ein fortlaufendes Buch.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:51px 20px 0">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <b style="font-size:34px">Fahrten</b>
      <b style="font-size:16px;color:var(--ac2)">BN WK 42 ▾</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;border-top:var(--rule);border-bottom:var(--hair);margin-top:17px;height:54px">
      <span style="font-size:25px">‹</span><b style="font-size:21px">November 2026</b><span style="font-size:25px">›</span>
    </div>
    <div style="display:flex;justify-content:space-between;font-size:15px;margin-top:13px">
      <b style="color:var(--warn)">1 Lücke · 4 km</b><span>1 Korrektur</span><b style="color:var(--ac2)">Filtern</b>
    </div>
    <div style="display:grid;grid-template-columns:88px 1fr;align-items:center;font-size:14px;color:var(--sub);margin-top:24px;padding-bottom:8px;border-bottom:var(--rule)">
      <span>Tacho / km</span><span>Fahrt und Änderungen</span>
    </div>
    <div style="display:grid;grid-template-columns:88px 1fr;margin-top:12px">
      <div style="font:600 16px var(--font-num);padding-top:2px">42.160</div>
      <div style="border-left:var(--rule);padding:0 0 16px 13px">
        <div style="display:flex;justify-content:space-between;align-items:baseline">
          <span style="font-size:15px;color:var(--sub)">24.11. · 08:10</span>
          <b style="font:600 16px var(--font-num)">18 km</b>
        </div>
        <div style="font-size:20px;font-weight:700;margin-top:5px">Bonn → Siegburg</div>
        <div style="font-size:15px;margin-top:4px">Geschäftlich · Kundentermin</div>
      </div>
      <div style="font:600 16px var(--font-num);padding-top:10px">42.178</div>
      <div style="border-left:var(--rule);border-top:var(--hair);padding:10px 0 16px 13px">
        <div style="display:flex;justify-content:space-between;align-items:baseline">
          <span style="font-size:15px;color:var(--sub)">25.11. · 17:20</span>
          <b style="font:600 16px var(--font-num)">18 km</b>
        </div>
        <div style="font-size:20px;font-weight:700;margin-top:5px">Siegburg → Bonn</div>
        <div style="font-size:15px;margin-top:4px">Privat</div>
      </div>
      <div style="font:600 16px var(--font-num);padding-top:9px;color:var(--warn)">42.196</div>
      <div style="background:var(--ac);color:var(--onac);padding:9px 10px 11px 13px;border-left:var(--rule)">
        <b style="font-size:18px">4 km fehlen</b>
        <div style="font-size:15px;margin-top:4px">42.196 → 42.200</div>
        <div style="font-size:16px;font-weight:700;margin-top:8px">Lücke prüfen →</div>
      </div>
      <div style="font:600 16px var(--font-num);padding-top:14px">42.200</div>
      <div style="border-left:var(--rule);padding:14px 0 12px 13px">
        <div style="display:flex;justify-content:space-between;align-items:baseline">
          <span style="font-size:15px;color:var(--sub)">26.11. · 09:30</span>
          <b style="font:600 16px var(--font-num)">22 km</b>
        </div>
        <div style="font-size:20px;font-weight:700;margin-top:5px">Bonn → Brühl</div>
        <div style="font-size:15px;margin-top:4px">Geschäftlich · Abnahme</div>
        <div style="margin-top:10px;padding:8px;background:var(--tint);color:var(--ac2);font-size:14px;line-height:20px">
          <b>29.11. · Korrektur +3 Tage</b><br>Zweck: Aufmaß → Abnahme
        </div>
      </div>
      <div style="font:600 16px var(--font-num)">42.222</div>
      <div style="border-top:var(--rule);font-size:15px;padding:7px 0 0 13px;color:var(--sub)">Endstand dieses Ausschnitts</div>
    </div>
    <div style="margin-top:20px;font-size:16px;font-weight:600;color:var(--ac2)">Gesamtes Änderungsprotokoll →</div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1.35fr 1fr 52px 1fr .85fr;align-items:center;text-align:center;height:64px;padding-bottom:24px;background:var(--card);border-top:var(--rule);font-size:15px">
    <span>Eingang 3</span><b style="color:var(--ac2)">Fahrten</b><b style="background:var(--ac);color:var(--onac);font-size:31px;line-height:48px;border-radius:var(--radius)">＋</b><span>Bericht</span><span>Mehr</span>
  </div>
</div>
```

### 4-b Monatsprüfung: Ein vorangestellter Kilometerabgleich, eine gesonderte Abweichungsfläche und tabellarische Buchungen mit anschließendem Änderungsjournal ersetzen den gewöhnlichen Fahrtverlauf mit Unterreitern.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:32px">November</b><b style="font:600 18px var(--font-num)">2026 ▾</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;height:45px;font-size:16px">
      <b style="color:var(--ac2)">Golf · BN WK 42 ▾</b>
      <span>‹ Monat ›</span>
    </div>
    <div style="background:var(--ink);color:var(--card);padding:15px">
      <div style="display:flex;justify-content:space-between;font-size:15px"><span>24.–26. November</span><span>Tachoabgleich</span></div>
      <div style="display:flex;align-items:baseline;justify-content:space-between;font:600 24px var(--font-num);margin-top:11px">
        <span>42.160</span><span>→</span><span>42.222</span>
      </div>
      <div style="display:flex;height:15px;margin:13px 0 9px">
        <div style="width:93.55%;background:var(--card)"></div><div style="flex:1;background:var(--ac)"></div>
      </div>
      <div style="display:flex;justify-content:space-between;font-size:15px"><span>58 km eingetragen</span><b style="color:var(--ac)">4 km offen</b></div>
    </div>
    <div style="background:var(--ac);color:var(--onac);padding:12px 14px;font-size:16px">
      <b>42.196–42.200 km fehlen</b>
      <div style="display:flex;justify-content:space-between;margin-top:5px;font-size:15px"><span>Nach dem 25.11.</span><b>Lücke prüfen →</b></div>
    </div>
    <div style="display:flex;align-items:baseline;justify-content:space-between;margin-top:21px">
      <b style="font-size:21px">Buchungen</b><b style="font-size:15px;color:var(--ac2)">Filter</b>
    </div>
    <div style="margin-top:8px;border-top:var(--rule)">
      <div style="padding:10px 0;border-bottom:var(--hair)">
        <div style="display:flex;justify-content:space-between;font-size:17px"><b>24.11. · Bonn → Siegburg</b><b>18 km</b></div>
        <div style="display:flex;justify-content:space-between;margin-top:4px;font-size:14px;color:var(--sub)"><span>Geschäftlich</span><span style="font-family:var(--font-num)">42.160–42.178</span></div>
      </div>
      <div style="padding:10px 0;border-bottom:var(--hair)">
        <div style="display:flex;justify-content:space-between;font-size:17px"><b>25.11. · Siegburg → Bonn</b><b>18 km</b></div>
        <div style="display:flex;justify-content:space-between;margin-top:4px;font-size:14px;color:var(--sub)"><span>Privat</span><span style="font-family:var(--font-num)">42.178–42.196</span></div>
      </div>
      <div style="padding:10px 0;border-bottom:var(--hair)">
        <div style="display:flex;justify-content:space-between;font-size:17px"><b>26.11. · Bonn → Brühl</b><b>22 km</b></div>
        <div style="display:flex;justify-content:space-between;margin-top:4px;font-size:14px;color:var(--sub)"><span>Geschäftlich</span><span style="font-family:var(--font-num)">42.200–42.222</span></div>
      </div>
    </div>
    <div style="margin-top:19px;font-size:19px;font-weight:700">Änderungsjournal</div>
    <div style="margin-top:8px;border-left:var(--rule);padding:5px 0 5px 12px">
      <div style="display:flex;justify-content:space-between;font-size:15px"><b>29.11. · Fahrt vom 26.11.</b><b style="color:var(--ac2)">+3 Tage</b></div>
      <div style="font-size:16px;margin-top:5px">Zweck: Aufmaß → Abnahme</div>
      <div style="font-size:15px;color:var(--ac2);margin-top:6px;font-weight:600">Verlauf öffnen →</div>
    </div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1.35fr 1fr 52px 1fr .85fr;align-items:center;text-align:center;height:64px;padding-bottom:24px;background:var(--card);border-top:var(--rule);font-size:15px">
    <span>Eingang 3</span><b style="color:var(--ac2)">Fahrten</b><b style="background:var(--ac);color:var(--onac);font-size:31px;line-height:48px;border-radius:var(--radius)">＋</b><span>Bericht</span><span>Mehr</span>
  </div>
</div>
```

### 5-a Druckfahne: Eine sofort sichtbare Dokumentvorschau, bereits gesetzte Monats- und Fahrzeugfilter und getrennte Exportflächen ersetzen den mehrstufigen Berichtsassistenten mit nachträglichem Download.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:51px 20px 0">
    <div style="font-size:34px;font-weight:700">Bericht</div>
    <div style="display:flex;align-items:center;justify-content:space-between;border-top:var(--rule);border-bottom:var(--hair);margin-top:14px;min-height:54px">
      <b style="font-size:19px">Oktober 2026 ▾</b>
      <b style="font-size:16px;color:var(--ac2)">BN WK 42 ▾</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:15px;font-size:15px">
      <b>PDF-Vorschau</b><b style="color:var(--ac2)">Vergrößern →</b>
    </div>
    <div style="background:var(--card);padding:16px;margin-top:8px;border:var(--hair)">
      <div style="display:flex;justify-content:space-between;align-items:baseline;font-size:14px">
        <b style="font-size:21px">Fahrtenbuch</b><span>Seite 1 / 3</span>
      </div>
      <div style="font-size:14px;margin-top:4px;color:var(--sub)">01.–31.10.2026 · Golf · BN WK 42</div>
      <div style="display:flex;justify-content:space-between;border-top:var(--rule);margin-top:12px;padding-top:8px">
        <b style="font-size:16px">12 Fahrten</b><b style="font:600 17px var(--font-num)">384 km</b>
      </div>
      <div style="display:grid;grid-template-columns:1fr auto;font-size:14px;line-height:23px;margin-top:7px">
        <span>Geschäftlich</span><span>266 km</span>
        <span>Privat</span><span>118 km</span>
      </div>
      <div style="border-top:var(--hair);padding-top:8px;margin-top:7px;font-size:14px;color:var(--sub)">Mit Einzelstrecken und Änderungsprotokoll</div>
    </div>
    <div style="display:grid;grid-template-columns:1.35fr 1fr;gap:7px;font-size:17px;font-weight:700;text-align:center;margin-top:13px">
      <div style="background:var(--ac);color:var(--onac);line-height:54px;border-radius:var(--radius)">PDF teilen</div>
      <div style="border:var(--hair);line-height:52px;border-radius:var(--radius)">CSV teilen</div>
    </div>
    <div style="margin-top:25px;border-top:var(--rule);padding-top:13px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:22px">Jahr 2026</b><b style="font:600 17px var(--font-num)">7.200 km</b>
      </div>
      <div style="display:flex;height:22px;margin-top:14px">
        <div style="width:70%;background:var(--ink)"></div><div style="width:30%;background:var(--ac)"></div>
      </div>
      <div style="display:grid;grid-template-columns:1fr auto auto;gap:7px 13px;align-items:center;margin-top:10px;font-size:16px">
        <b>Geschäftlich</b><span style="font-family:var(--font-num)">5.040 km</span><b>70 %</b>
        <span>Privat</span><span style="font-family:var(--font-num)">2.160 km</span><b>30 %</b>
      </div>
      <div style="font-size:14px;color:var(--sub);margin-top:7px">Bis 14.12. · ohne offene Fahrten</div>
    </div>
    <div style="margin-top:16px;border-top:var(--hair);padding-top:13px">
      <b style="font-size:17px;color:var(--ac2)">Mit der 1-%-Regel vergleichen →</b>
      <div style="font-size:14px;color:var(--sub);margin-top:4px">Deutschland · persönliche Beispielrechnung</div>
    </div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1.35fr 1fr 52px 1fr .85fr;align-items:center;text-align:center;height:64px;padding-bottom:24px;background:var(--card);border-top:var(--rule);font-size:15px">
    <span>Eingang 3</span><span>Fahrten</span><b style="background:var(--ac);color:var(--onac);font-size:31px;line-height:48px;border-radius:var(--radius)">＋</b><b style="color:var(--ac2)">Bericht</b><span>Mehr</span>
  </div>
</div>
```

### 5-b Jahresmaßstab: Ein horizontaler Nutzungsvergleich, eine unmittelbar lesbare Beispielrechnung und ein kompakter Monatsauszug verbinden Jahresauswertung und Export auf einer einzigen Arbeitsfläche.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:51px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:33px">Bericht</b><b style="font-size:16px;color:var(--ac2)">BN WK 42 ▾</b>
    </div>
    <div style="background:var(--card);border-top:var(--rule);margin-top:18px;padding:12px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <b style="font-size:21px">Oktober 2026 ▾</b>
        <b style="font-size:15px;color:var(--ac2)">Vorschau →</b>
      </div>
      <div style="font-size:16px;margin-top:7px">12 Fahrten · 384 km · 3 Seiten</div>
      <div style="display:flex;justify-content:space-between;margin-top:9px;font-size:14px;color:var(--sub);border-top:var(--hair);padding-top:8px">
        <span>266 km geschäftlich</span><span>118 km privat</span>
      </div>
      <div style="display:grid;grid-template-columns:1.2fr 1fr;gap:7px;text-align:center;font-size:17px;font-weight:700;margin-top:12px">
        <div style="background:var(--ac);color:var(--onac);line-height:49px;border-radius:var(--radius)">PDF teilen</div>
        <div style="background:var(--tint);color:var(--ac2);line-height:49px;border-radius:var(--radius)">CSV teilen</div>
      </div>
    </div>
    <div style="margin-top:23px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:23px">Nutzung 2026</b><b style="font:600 17px var(--font-num)">7.200 km</b>
      </div>
      <div style="font-size:14px;color:var(--sub);margin-top:4px">Eingeordnete Fahrten bis 14.12.</div>
      <div style="display:flex;justify-content:space-between;font-size:16px;margin-top:13px"><b>Geschäftlich · 70 %</b><span>5.040 km</span></div>
      <div style="height:15px;background:var(--tint);margin-top:5px"><div style="width:70%;height:15px;background:var(--ink)"></div></div>
      <div style="display:flex;justify-content:space-between;font-size:16px;margin-top:12px"><b>Privat · 30 %</b><span>2.160 km</span></div>
      <div style="height:15px;background:var(--tint);margin-top:5px"><div style="width:30%;height:15px;background:var(--ac2)"></div></div>
    </div>
    <div style="margin-top:24px;border-top:var(--rule);padding-top:12px">
      <div style="display:flex;justify-content:space-between;align-items:baseline"><b style="font-size:21px">1-%-Vergleich</b><span style="font-size:14px;color:var(--sub)">DE · Beispiel</span></div>
      <div style="font-size:15px;margin-top:6px">Geldwerter Vorteil für 12 Monate</div>
      <div style="margin-top:11px;display:grid;grid-template-columns:1fr auto;gap:8px;font-size:17px">
        <b>Fahrtenbuch</b><b style="font:600 18px var(--font-num)">2.520 €</b>
        <span>1-%-Regel</span><span style="font:500 18px var(--font-num)">4.320 €</span>
      </div>
      <div style="font-size:14px;line-height:19px;color:var(--sub);margin-top:10px">Annahme: 36.000 € Listenpreis, 8.400 € Kosten, 30 % privat, kein Arbeitsweg. Keine Steuerersparnis ausgewiesen.</div>
      <div style="font-size:16px;font-weight:600;color:var(--ac2);margin-top:10px">Annahmen bearbeiten →</div>
    </div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1.35fr 1fr 52px 1fr .85fr;align-items:center;text-align:center;height:64px;padding-bottom:24px;background:var(--card);border-top:var(--rule);font-size:15px">
    <span>Eingang 3</span><span>Fahrten</span><b style="background:var(--ac);color:var(--onac);font-size:31px;line-height:48px;border-radius:var(--radius)">＋</b><b style="color:var(--ac2)">Bericht</b><span>Mehr</span>
  </div>
</div>
```

**Fachliche Grenze von 5-b:** Die Beträge sind eine ausdrücklich vereinfachte, fiktive Rechenprobe mit zwölf Monaten und den dargestellten Annahmen. Sie sind weder eine individuelle Steuerberechnung noch ein Ergebnis, das sich allein aus den bisher erfassten Jahreskilometern ableiten lässt. Vor einer Veröffentlichung braucht der Rechner eine gesonderte steuerfachliche Prüfung.

### 6-a Sachregister: Ein typografisches Register mit hervorgehobener Fahrzeugzeile, funktionsbezogenen Abschnitten und einer eigenen lokalen Datenverwaltung tritt an die Stelle einer kontozentrierten Einstellungsübersicht.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:51px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:34px">Mehr</b><span style="font-size:15px;color:var(--sub)">Ohne Konto</span>
    </div>
    <div style="margin-top:17px;border-top:var(--rule);padding:13px 0;border-bottom:var(--hair)">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <b style="font-size:21px">Fahrzeuge</b><b style="font:600 17px var(--font-num);background:var(--ac);color:var(--onac);padding:6px 9px">BN WK 42</b>
      </div>
      <div style="font-size:15px;color:var(--sub);margin-top:5px">Golf · 42.386 km zuletzt eingetragen</div>
    </div>
    <div style="margin-top:18px;font-size:15px;font-weight:700;color:var(--ac2)">Fahrten erfassen</div>
    <div style="margin-top:5px;font-size:17px">
      <div style="display:flex;align-items:center;justify-content:space-between;height:46px;border-bottom:var(--hair)"><b>Orte</b><span style="font-size:15px;color:var(--sub)">8 gespeichert ›</span></div>
      <div style="display:flex;align-items:center;justify-content:space-between;height:46px;border-bottom:var(--hair)"><b>Arbeitszeiten</b><span style="font-size:15px;color:var(--sub)">Mo–Fr ›</span></div>
      <div style="display:flex;align-items:center;justify-content:space-between;height:46px;border-bottom:var(--hair)"><b>Auto-Erfassung</b><span style="font-size:15px;color:var(--ok);font-weight:600">Aktiv ›</span></div>
      <div style="display:flex;align-items:center;justify-content:space-between;height:46px;border-bottom:var(--hair)"><b>Erinnerungen</b><span style="font-size:15px;color:var(--sub)">18:00 Uhr ›</span></div>
    </div>
    <div style="margin-top:20px;font-size:15px;font-weight:700;color:var(--ac2)">Auf diesem iPhone</div>
    <div style="margin-top:5px;font-size:17px">
      <div style="display:flex;align-items:center;justify-content:space-between;height:46px;border-bottom:var(--hair)"><b>Datensicherung</b><span style="font-size:15px;color:var(--sub)">Exportieren ›</span></div>
      <div style="display:flex;align-items:center;justify-content:space-between;height:46px;border-bottom:var(--hair)"><b>Datenschutz</b><span style="font-size:15px;color:var(--sub)">Berechtigungen ›</span></div>
      <div style="display:flex;align-items:center;justify-content:space-between;height:46px;border-bottom:var(--hair)"><b>Sprache</b><span style="font-size:15px;color:var(--sub)">Deutsch ›</span></div>
    </div>
    <div style="margin-top:20px;border-top:var(--rule);padding-top:12px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:20px">Abo verwalten</b><b style="color:var(--ac2);font-size:16px">Gratis ›</b>
      </div>
      <div style="font-size:15px;color:var(--sub);margin-top:5px;line-height:21px">Berichte für bis zu 15 Fahrten pro Monat.</div>
    </div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1.35fr 1fr 52px 1fr .85fr;align-items:center;text-align:center;height:64px;padding-bottom:24px;background:var(--card);border-top:var(--rule);font-size:15px">
    <span>Eingang 3</span><span>Fahrten</span><b style="background:var(--ac);color:var(--onac);font-size:31px;line-height:48px;border-radius:var(--radius)">＋</b><span>Bericht</span><b style="color:var(--ac2)">Mehr</b>
  </div>
</div>
```

### 6-b Betriebsblatt: Ein lesbarer Erfassungsstatus, ein kompakter Wochenplan und eine vorrangige Sicherungsaufforderung ordnen die Einstellungen nach dem laufenden Betrieb statt nach technischen Kategorien.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:50px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:33px">Mehr</b><span style="font-size:15px;color:var(--sub)">Nur auf diesem iPhone</span>
    </div>
    <div style="margin-top:16px;background:var(--ink);color:var(--card);padding:14px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:20px">Auto-Erfassung</b><b style="color:var(--ac);font-size:17px">Aktiv ›</b>
      </div>
      <div style="font-size:15px;margin-top:5px">Golf · BN WK 42</div>
      <div style="border-top:var(--hair);margin-top:12px;padding-top:10px;display:flex;justify-content:space-between;font-size:15px">
        <b>Arbeitszeiten ›</b><span>08:00–17:00</span>
      </div>
      <div style="display:grid;grid-template-columns:repeat(7,1fr);gap:4px;margin-top:9px;text-align:center;font:600 15px/29px var(--font-num)">
        <span style="background:var(--ac);color:var(--onac)">Mo</span><span style="background:var(--ac);color:var(--onac)">Di</span><span style="background:var(--ac);color:var(--onac)">Mi</span><span style="background:var(--ac);color:var(--onac)">Do</span><span style="background:var(--ac);color:var(--onac)">Fr</span><span style="border:var(--hair)">Sa</span><span style="border:var(--hair)">So</span>
      </div>
    </div>
    <div style="font-size:17px">
      <div style="display:flex;justify-content:space-between;align-items:center;height:49px;border-bottom:var(--hair)"><b>Fahrzeuge</b><span style="font-size:15px">1 Fahrzeug ›</span></div>
      <div style="display:flex;justify-content:space-between;align-items:center;height:49px;border-bottom:var(--hair)"><b>Gespeicherte Orte</b><span style="font-size:15px">8 Orte ›</span></div>
      <div style="display:flex;justify-content:space-between;align-items:center;height:49px;border-bottom:var(--hair)"><b>Erinnerungen</b><span style="font-size:15px">Täglich 18:00 ›</span></div>
    </div>
    <div style="margin-top:18px;padding:11px 12px;background:var(--card);border-left:var(--rule);border-color:var(--warn)">
      <b style="font-size:18px">Noch keine Sicherung</b>
      <div style="font-size:15px;line-height:20px;margin-top:4px;color:var(--sub)">Bei Verlust des iPhones fehlen dir sonst möglicherweise deine Fahrten.</div>
      <div style="font-size:16px;font-weight:700;color:var(--ac2);margin-top:9px">Sicherung exportieren →</div>
    </div>
    <div style="margin-top:17px;border-top:var(--rule);font-size:17px">
      <div style="display:flex;justify-content:space-between;align-items:center;height:47px;border-bottom:var(--hair)"><b>Sprache</b><span style="font-size:15px">Deutsch ›</span></div>
      <div style="display:flex;justify-content:space-between;align-items:center;height:47px;border-bottom:var(--hair)"><b>Datenschutz</b><span style="font-size:15px">Einstellungen ›</span></div>
      <div style="display:flex;justify-content:space-between;align-items:center;height:47px;border-bottom:var(--hair)"><b>Abo</b><span style="font-size:15px;color:var(--ac2);font-weight:600">Gratis verwalten ›</span></div>
    </div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:1.35fr 1fr 52px 1fr .85fr;align-items:center;text-align:center;height:64px;padding-bottom:24px;background:var(--card);border-top:var(--rule);font-size:15px">
    <span>Eingang 3</span><span>Fahrten</span><b style="background:var(--ac);color:var(--onac);font-size:31px;line-height:48px;border-radius:var(--radius)">＋</b><span>Bericht</span><b style="color:var(--ac2)">Mehr</b>
  </div>
</div>
```

### 7-a Erster Eintrag: Ein einziges Fahrzeugblatt, eine typografisch hervorgehobene Kilometerbasis und ein unmittelbarer Einstieg ins Buch ersetzen die Abfolge aus Kontoerstellung und vorgezogenen Berechtigungsabfragen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:56px 22px 0">
    <div style="display:flex;align-items:baseline;justify-content:space-between;border-bottom:var(--rule);padding-bottom:12px">
      <b style="font-size:22px">Wegbuch</b>
      <span style="font-size:15px;color:var(--ac2);font-weight:600">Deutsch ▾</span>
    </div>
    <div style="font:700 36px/42px var(--font-head);margin-top:30px">Das erste<br>Fahrzeug</div>
    <div style="font-size:17px;line-height:24px;color:var(--sub);margin-top:12px">Kennzeichen und Tachostand bilden den Anfang deines Fahrtenbuchs.</div>
    <div style="margin-top:29px">
      <div style="font-size:16px;font-weight:600">Kennzeichen</div>
      <div style="margin-top:8px;background:var(--card);border-bottom:var(--rule);padding:13px 14px;font:600 25px/34px var(--font-num)">BN WK 42</div>
    </div>
    <div style="margin-top:22px">
      <div style="font-size:16px;font-weight:600">Aktueller Tachostand</div>
      <div style="margin-top:8px;background:var(--card);border-bottom:var(--rule);padding:12px 14px;display:flex;justify-content:space-between;align-items:baseline">
        <b style="font:600 34px/40px var(--font-num)">35.186</b>
        <b style="font-size:19px">km</b>
      </div>
      <div style="font-size:15px;line-height:21px;color:var(--sub);margin-top:8px">Ganze Kilometer vom Tacho übernehmen.</div>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:18px;border-top:var(--hair);border-bottom:var(--hair);min-height:51px;font-size:16px">
      <span>Abgelesen am</span><b style="color:var(--ac2)">01.01.2026 ▾</b>
    </div>
    <div style="margin-top:21px;font-size:16px;font-weight:600;color:var(--ac2)">Fahrzeugname ergänzen →</div>
    <div style="margin-top:24px;border-left:var(--rule);padding:3px 0 3px 12px;font-size:15px;line-height:21px;color:var(--sub)">
      Kein Konto nötig. Standortzugriff erst, wenn du die automatische Erfassung einschaltest.
    </div>
  </div>
  <div style="position:absolute;bottom:44px;left:22px;right:22px">
    <div style="background:var(--ac);color:var(--onac);line-height:59px;text-align:center;font-size:19px;font-weight:700;border-radius:var(--radius)">Fahrtenbuch anlegen →</div>
    <div style="font-size:14px;color:var(--sub);margin-top:12px">Deine Einträge werden lokal gespeichert.</div>
  </div>
</div>
```

### 7-b Kilometer null: Ein großformatiger Kilometerzähler, ein darunterliegender Fahrzeugabschnitt und der Verzicht auf eine vorgelagerte Einführung stellen den messbaren Ausgangspunkt vor die übrige Einrichtung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--card);padding:54px 20px 26px">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:21px">Wegbuch</b><span style="font-size:15px;color:var(--ac)">Deutsch ▾</span>
    </div>
    <div style="font-size:31px;font-weight:700;margin-top:31px;line-height:37px">Wo beginnt dein<br>Fahrtenbuch?</div>
    <div style="font-size:16px;margin-top:15px">Tachostand in ganzen Kilometern</div>
    <div style="display:grid;grid-template-columns:repeat(6,1fr);gap:4px;margin-top:13px;font:600 37px/65px var(--font-num);text-align:center">
      <span style="background:var(--card);color:var(--sub)">0</span>
      <span style="background:var(--card);color:var(--ink)">3</span>
      <span style="background:var(--card);color:var(--ink)">5</span>
      <span style="background:var(--card);color:var(--ink)">1</span>
      <span style="background:var(--card);color:var(--ink)">8</span>
      <span style="background:var(--ac);color:var(--onac)">6</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:11px;font-size:15px">
      <span>35.186 km</span><b style="color:var(--ac)">Zahl ändern</b>
    </div>
  </div>
  <div style="padding:23px 20px 0">
    <div style="font-size:23px;font-weight:700">Welches Fahrzeug?</div>
    <div style="font-size:15px;color:var(--sub);margin-top:15px">Kennzeichen</div>
    <div style="margin-top:6px;background:var(--card);border-bottom:var(--rule);padding:12px;font:600 25px var(--font-num)">BN WK 42</div>
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:54px;border-bottom:var(--hair);font-size:16px">
      <span>Datum der Ablesung</span><b style="color:var(--ac2)">01.01.2026 ▾</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:54px;border-bottom:var(--hair);font-size:16px">
      <span>Fahrzeugname</span><span style="color:var(--sub)">Optional ›</span>
    </div>
    <div style="margin-top:23px">
      <b style="font-size:18px">Ohne Anmeldung.</b>
      <div style="font-size:16px;line-height:23px;margin-top:5px;color:var(--sub)">Das erste Fahrzeug bleibt auf deinem iPhone. Weitere kannst du später ergänzen.</div>
    </div>
  </div>
  <div style="position:absolute;left:20px;right:20px;bottom:45px">
    <div style="background:var(--ac);color:var(--onac);line-height:58px;text-align:center;font-weight:700;font-size:19px;border-radius:var(--radius)">Mit 35.186 km beginnen →</div>
    <div style="font-size:14px;margin-top:12px;color:var(--sub)">Du kannst anschließend direkt Fahrten eintragen.</div>
  </div>
</div>
```

## 3. Empfehlung je Bildschirm

### Bewertungsmaßstab A–F

**Im Auftrag stehen die Gewichte, aber nicht die Definitionen von A–F.** Ich werde keine vermeintlich verbindlichen Kriterien erfinden und stillschweigend als eure ausgeben. Für eine dennoch vergleichbare Empfehlung verwende ich folgende ausdrücklich eigene Arbeitsdefinition:

| Kriterium | Gewicht | Bewertungsfrage |
|---|---:|---|
| **A – Aufgabenerfüllung** | 25 % | Erledigt die Oberfläche die Kernaufgabe vollständig und schützt sie vor falschen Einträgen? |
| **B – Bedienbarkeit** | 20 % | Sind Bedeutung und nächste Handlung schnell erfassbar, auch unterwegs und bei ungünstigem Licht? |
| **C – Eigenständigkeit** | 15 % | Unterscheiden sich Informationsarchitektur und Hauptelemente vom beschriebenen Vergleichsprodukt? |
| **D – Markenqualität** | 10 % | Ist die Gestaltung wiedererkennbar, absichtsvoll und frei von austauschbarer App-Ästhetik? |
| **E – Robustheit** | 20 % | Funktioniert das Konzept mit langen Texten, größeren Schriften, vielen Fahrten und Fehlerzuständen? |
| **F – Umsetzbarkeit** | 10 % | Ist der Nutzen mit dem Umfang der ersten Testversion wirtschaftlich erreichbar? |

Bewertung von 1 bis 5 Punkten je Kriterium. Die Gesamtwertung ist das gewichtete Ergebnis auf 100 Punkte normiert. **Alle Einzelbewertungen sind fachliche Einschätzungen, keine Messergebnisse.** Insbesondere ist die Textrobustheit noch nicht in acht Sprachen getestet.

### Ergebnis

| Bildschirm | Variante | A | B | C | D | E | F | Gesamt |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 1 Eingang | **a – Fristlineal** | 5 | 5 | 5 | 5 | 4 | 5 | **96** |
| | b – Abreißzettel | 4 | 5 | 5 | 5 | 4 | 4 | 89 |
| 2 Einordnen | **a – Streckensatz** | 5 | 5 | 4 | 4 | 5 | 5 | **95** |
| | b – Buchungsprobe | 4 | 4 | 5 | 5 | 4 | 4 | 85 |
| 3 Plus | **a – Schreibpult** | 5 | 5 | 4 | 4 | 5 | 5 | **95** |
| | b – Fahrtenschalter | 5 | 4 | 5 | 5 | 4 | 3 | 88 |
| 4 Fahrten | **a – Tachokette** | 5 | 5 | 5 | 5 | 4 | 4 | **94** |
| | b – Monatsprüfung | 5 | 4 | 4 | 4 | 3 | 5 | 83 |
| 5 Bericht | **a – Druckfahne** | 5 | 5 | 4 | 4 | 5 | 5 | **95** |
| | b – Jahresmaßstab | 4 | 4 | 5 | 5 | 3 | 3 | 79 |
| 6 Mehr | a – Sachregister | 4 | 4 | 4 | 4 | 5 | 5 | 86 |
| | **b – Betriebsblatt** | 5 | 5 | 4 | 4 | 4 | 5 | **91** |
| 7 Ersteinrichtung | **a – Erster Eintrag** | 5 | 5 | 4 | 4 | 5 | 5 | **95** |
| | b – Kilometer null | 4 | 4 | 5 | 5 | 4 | 4 | 85 |

### 1. Eingang — Empfehlung **a**

| Kriterium | Begründung |
|---|---|
| A | Alle offenen Fahrten sind vergleichbar. Der Benutzer erkennt vor der Sammelbestätigung, was er bestätigt. |
| B | Das Fristlineal gibt Orientierung, die Kilometerfalze beschleunigen das Überfliegen. |
| C | Kalendarium, Fristpriorisierung und Buchzeilen sind eigenständige Aufbauelemente. |
| D | Der stärkste gemeinsame Auftritt beider Hauptmarkenzeichen. |
| E | Eine fortlaufende Liste skaliert besser als eine groß dargestellte Einzelfahrt. Lange Ortsnamen benötigen mehrzeilige Zeilen. |
| F | Ein datiertes Lineal ist ohne aufwendige Gestenerkennung oder individuelle Diagrammbibliothek umsetzbar. |

**Strenge Änderung vor Umsetzung:** Bei 40 offenen Fahrten darf das Fristlineal keine 40 einzelnen Markierungen bekommen. Pro Fälligkeitstag eine Zahl, zusätzlich eine gesonderte Gruppe „Überfällig“. Bei unvollständigen Vorschlägen muss die Sammelaktion beispielsweise **„12 vollständige bestätigen“** heißen.

Die große Schwäche von 1-b: Ausgerechnet die angenehmste Darstellung beim ersten Öffnen wird bei zehn Fahrten unnötig langsam. Für ein regelmäßig benutztes Arbeitswerkzeug ist die Übersicht wertvoller.

### 2. Einordnen — Empfehlung **a**

| Kriterium | Begründung |
|---|---|
| A | Alle geschäftlichen Pflichtangaben sind gleichzeitig erreichbar. |
| B | Die Zuordnung zwischen Strecke, Fahrtart und Geschäftspartner ist direkt erkennbar. |
| C | Eigenständige Gruppierung, aber weniger ungewöhnlich als die Buchungsprobe. Das ist hier akzeptabel. |
| D | Der Kilometerfalz setzt die Gestaltung des Eingangs sinnvoll fort. |
| E | Normale Formularzeilen vertragen lange Adressen und unterschiedliche Eingabemethoden besser als eine doppelte Vorschau. |
| F | Wiederverwendbare Eingabefelder reduzieren Aufwand und Fehlerquellen. |

**Aus 2-b übernehmen:** Die deutlich markierte Fehlstelle und den konkreten Vorschlag „Kern Druck GmbH“. Nicht übernehmen würde ich die doppelte Darstellung derselben Informationen in Vorschau und Eingabebereich.

Die drei Fahrtarten dürfen in der Implementierung kein unveränderlich breiter Dreifachschalter sein. Wenn eine Übersetzung nicht passt, wechselt die Auswahl in drei untereinanderliegende Zeilen. Bei privaten Fahrten verschwinden die geschäftlichen Pflichtfelder; die Anforderungen für Arbeitswege werden separat behandelt.

### 3. Plus — Empfehlung **a**

| Kriterium | Begründung |
|---|---|
| A | Die drei Tätigkeiten sind vollständig und unterscheidbar. |
| B | Nachtragen, Tachostand und künftig beginnende Fahrt sind sprachlich und räumlich getrennt. |
| C | Fahrzeugkontext und letzter Tachostand statt eines reinen Befehlsmenüs. |
| D | Die große Kilometerzahl gibt dem Menü eine erkennbare mechanische Anmutung. |
| E | Vollbreite Zeilen funktionieren besser als nebeneinanderliegende Befehle. |
| F | Ohne Fotoerkennung, Zeitgeber und laufende Standortdarstellung nutzbar. |

**Aber:** 3-a und 3-b sollten später nicht als zwei konkurrierende Menüs verstanden werden. Die große laufende Aufzeichnung aus 3-b ist der sinnvolle **aktive Zustand** von 3-a.

Die kleine Strichskala unter dem Tachostand in 3-a würde ich beim nächsten Entwurfsdurchgang entfernen, wenn sie keinen echten Messwert repräsentiert. Sie sieht passend aus, vermittelt aber noch keine zusätzliche Information. Das wäre sonst genau die Art von dekorativer Oberfläche, die der Auftrag vermeiden will.

### 4. Fahrten — Empfehlung **a**

| Kriterium | Begründung |
|---|---|
| A | Die Tachostände sind nicht nur vorhanden, sondern in ihrer Reihenfolge nachvollziehbar. |
| B | Der Ort einer Lücke lässt sich unmittelbar erkennen. |
| C | Die Kilometerachse mit eingehängten Korrekturen ist der stärkste eigenständige Aufbau aller 14 Entwürfe. |
| D | Die Buchkante und die fortlaufende Zahlenkolonne ergeben eine unverwechselbare Darstellungsform. |
| E | Die linke Spalte begrenzt den Platz für lange Ortsnamen; bei großen Schriftgrößen muss sie oberhalb der Fahrt erscheinen können. |
| F | Etwas aufwendiger als eine normale Liste, aber ohne neue externe Dienste realisierbar. |

**4-a ist für mich der wichtigste Produktentwurf des gesamten Auftrags.**

Der Marktführer wird in der Beschreibung als Produkt dargestellt, dessen Änderungsprotokoll vor allem im Bericht steckt. Wegbuch sollte nicht nur dasselbe Protokoll zusätzlich in einer anderen Ansicht anbieten. Es sollte den Zusammenhang zwischen Fahrt und Korrektur **direkt im Buch lesbar machen**.

Die gelbe Lücke muss dabei eine echte Abweichung bleiben. Sie darf nicht durch automatisches Verändern umliegender Kilometerstände verschwinden. Ebenfalls wichtig: Eine Prüfsummenkette kann Änderungen nachvollziehbarer machen; sie ist allein kein Beweis dafür, dass eine rein lokal gespeicherte Datenbank unangreifbar ist.

### 5. Bericht — Empfehlung **a**

| Kriterium | Begründung |
|---|---|
| A | Monat wählen, Dokument prüfen, teilen. Die eigentliche Kernaufgabe bleibt dominant. |
| B | PDF und CSV sind unmittelbar erreichbar, ohne verstecktes Download-Symbol. |
| C | Dokumentorientierter Aufbau statt eines Erstellungsassistenten. |
| D | Die Vorschau vermittelt Buchcharakter, ohne eine künstliche Büroordnergrafik zu benötigen. |
| E | Die Jahresauswertung lässt sich nach unten erweitern oder in eine Detailseite verschieben. |
| F | Die erste Testversion benötigt keinen Steuerrechner, damit der Bildschirm vollständig benutzbar ist. |

**Den Vergleich aus 5-b würde ich ausdrücklich nicht auf der Hauptseite veröffentlichen.** Er macht eine selten benötigte, fachlich anspruchsvolle Funktion beinahe so wichtig wie den eigentlichen Export.

Für die erste Testversion:

- Letztes verwendetes Fahrzeug und sinnvoller Berichtsmonat sind vorausgewählt.
- Der Bericht wird aus dem aktuellen Datenstand erzeugt.
- Offene Fahrten und ungelöste Lücken werden vor dem Export ausgewiesen.
- Die Vorschau zeigt dieselben Daten wie das anschließend erzeugte PDF.
- Der Vergleichsrechner erscheint erst, wenn er inhaltlich fertig ist.

Eine sichtbare, aber nicht funktionierende Rechnerfläche wäre kein Verkaufsargument, sondern ein unfertiges Produkt.

### 6. Mehr — Empfehlung **b**

| Kriterium | Begründung |
|---|---|
| A | Der Bildschirm macht Erfassung und Datensicherung überprüfbar, statt lediglich Einstellungsnamen aufzulisten. |
| B | Der tatsächliche Betriebszustand ist schneller erkennbar als in einem langen Menü. |
| C | Wochenplan, Betriebsstatus und Sicherungsbereich bilden eine eigenständige Hierarchie. |
| D | Der Wochenstreifen greift das Fristlineal funktional wieder auf. |
| E | Innerhalb des oberen Bereichs ist eine flexible Höhenberechnung nötig. |
| F | Statusanzeigen und Wochenübersicht sind mit vorhandenen Einstellungsdaten realisierbar. |

**Die Sicherung ist keine Nebensache.** Bei einem rein lokal gespeicherten Fahrtenbuch gehört ein nachvollziehbarer Weg zur Datensicherung und Wiederherstellung zum Kern des Vertrauensversprechens.

Die Warnung darf nur erscheinen, wenn der tatsächliche Sicherungszustand bekannt ist. Bei einer erfolgreich exportierten Sicherung beispielsweise:

> Letzte Sicherung: 10. Dezember  
> 3 neue Fahrten seitdem

Die App darf daraus nicht ableiten, dass die exportierte Datei noch vorhanden oder außerhalb des Geräts sicher aufbewahrt ist.

Für die erste Testversion ohne automatische Erfassung würde ich den oberen Betriebsbereich auf Fahrzeug und Arbeitszeiten reduzieren. Keinen funktionslosen Schalter präsentieren.

### 7. Ersteinrichtung — Empfehlung **a**

| Kriterium | Begründung |
|---|---|
| A | Kennzeichen, Kilometerstand und Ablesedatum sind eindeutig und vollständig erfassbar. |
| B | Zwei bekannte Eingabefelder verursachen weniger Lernaufwand als ein nachgebildeter mechanischer Zähler. |
| C | Fahrzeuganlage ohne Konto oder vorgelagerte Berechtigungsstrecke ist eine eigenständige Einstiegslogik. |
| D | 7-b ist visuell stärker, 7-a aber zurückhaltender und glaubwürdiger. |
| E | Standardfelder unterstützen Korrekturen, Einfügen, Bedienungshilfen und Übersetzungen besser. |
| F | Keine eigene Ziffernkomponente notwendig. |

**Den sechsstelligen Zähler aus 7-b würde ich trotz seiner Gestaltung nicht bauen.** Er legt eine Stellenzahl fest, erzwingt führende Nullen und verleitet zur Entwicklung einer unnötigen Sonderbedienung. Das kostet Zeit an der falschen Stelle.

Das Ablesedatum sollte standardmäßig auf den aktuellen Tag gesetzt werden. Der Fahrzeugname bleibt optional. Standort- und Bewegungsberechtigungen werden erst erklärt und angefragt, wenn der Benutzer die entsprechende Funktion tatsächlich einschaltet.

### Gesamtentscheidung

| Reiter bzw. Ablauf | Bauen | Gezielte Übernahme aus der anderen Variante |
|---|---|---|
| Eingang | **1-a** | Sichtbare Alternativen zur Wischgeste aus 1-b |
| Einordnen | **2-a** | Fehlstellen und letzte Geschäftspartner aus 2-b |
| Plus | **3-a** | Aktiver Aufzeichnungszustand aus 3-b |
| Fahrten | **4-a** | Zusammenfassender Kilometerabgleich aus 4-b als aufklappbare Monatsprüfung |
| Bericht | **5-a** | Vergleichsrechnung aus 5-b als spätere Detailseite |
| Mehr | **6-b** | Klare Gratisgrenzen-Beschriftung aus 6-a |
| Ersteinrichtung | **7-a** | Dynamischer Abschlussknopf „Mit 35.186 km beginnen“ aus 7-b |

**Mein abschließendes Urteil:** Wegbuch sollte nicht versuchen, durch mehr Diagramme, mehr Automatisierung oder eine auffälligere Startseite überzeugender zu wirken. Die stärkste eigene Gestaltungsidee ist das **sichtbar fortlaufende Fahrtenbuch mit einer echten Kilometerachse**. Das Fristlineal löst die tägliche Aufgabe, die Tachokette schafft Nachvollziehbarkeit, die Druckfahne liefert das Ergebnis. Diese drei Ansichten sollten die gestalterische Identität des Produkts tragen.
