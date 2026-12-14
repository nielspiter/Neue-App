# Gegenlesen: frage-design-paket-entwurf-1

Stand: 2026-12-14 19:23 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-paket-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-paket-soll.md docs/qualitaet/gegenlesen/eingabe/design-paket/m-1-start.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-2-add.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-3-detail.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-4-pickup.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-5-returns.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-6-profile.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-7-welcome.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-8-menu.jpg · geschätzte Kosten: 1.08 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil

### „Schnittstelle“

**Inspiration:** Die typografische Klarheit eines Abfahrtsplans trifft auf die angeschnittenen Register und handschriftlich anmutenden Vermerke einer gut geführten Versandmappe.

| Merkmal | Entscheidung |
|---|---|
| Schriftpaar | **Barlow Condensed** für Überschriften, Termine und große Beträge; **IBM Plex Sans** für Inhalte, Bedienung und Erklärungen. Beide aus Google Fonts. |
| Farbwelt | Helles, kühles Fliederpapier, dunkle Aubergine, kräftiges Violett, kaltes Mint als Signalfarbe. |
| Markenzeichen 1 | **Schnittfahne:** eine großflächige, rechts oben schräg angeschnittene Fläche für die wichtigste Information. Keine symmetrische Karte. |
| Markenzeichen 2 | **Doppelspur:** eine schmale, doppelte senkrechte Linie zwischen Zeitangabe und Inhalt. Sie macht aus einer gewöhnlichen Liste einen lesbaren Fahrplan. |
| Markenzeichen 3 | Große, schmale Terminziffern neben deutlich kleineren, normal breiten Beschreibungen. |
| Flächen | Überwiegend ungeteilt. Weiß nur für bewusst herausgehobene Dokumente, Eingaben und Abschnitte. |
| Navigation | Schwebender dunkler Setzkasten mit fünf Positionen, mittigem Mint-Plus und unterstrichenem aktivem Reiter. |
| Schriftstufen | 42–60 px Leitinformation, 25–34 px Abschnitt, 16–19 px Inhalt, 14–15 px Zusatzinformation. |
| Statusfarben | Weinrot für Handlungsdruck, dunkles Petrol für bestätigte Erledigung. Status immer zusätzlich als Text. |

```css
:root {
  --bg: #F5F3FA;
  --card: #FFFFFF;
  --ink: #21172F;
  --sub: #554C63;
  --line: #887D96;
  --hair: #D6CDDF;
  --ac: #5922B4;
  --onac: #FFFFFF;
  --ac2: #9BF2D9;
  --warn: #991747;
  --ok: #00614E;
  --tint: #E7DDFB;
  --radius: 6px;
  --rule: 1px;
  --font: "IBM Plex Sans", sans-serif;
  --font-head: "Barlow Condensed", sans-serif;
  --font-num: "Barlow Condensed", sans-serif;
}
```

**Einordnung der Verlässlichkeit**

- **Sicher:** Die acht gelieferten Vergleichsbilder, die Anforderungen des Auftrags und die rechnerischen Zusammenhänge der Beispielbeträge. Die verbindlichen Gestaltungsverbote haben Vorrang vor dem widersprüchlichen Vorschlag `gradient`.
- **Aus dem Gedächtnis:** Verfügbarkeit der beiden Schriftfamilien bei Google Fonts, übliche iOS-Bedienkonventionen und Anforderungen an transparente Abo-Angebote. Keine aktuelle externe Prüfung der Richtlinien.
- **Entwurfsentscheidung:** Gestaltung, Gewichtung innerhalb der Varianten, Bedienabläufe und Beispielinhalte. Die Paketdaten sind ausdrücklich fiktive Demonstrationsdaten, keine behaupteten Abfrageergebnisse.
- **Noch ungeprüft:** Tatsächliche Schriftmetriken im Zielgerät, vollständige Übersetzungen, Bedienung mit vergrößerter Schrift, reale Abholcodeformate, Preisberechtigung und StoreKit-Konfiguration. Die HTML-Entwürfe sind nicht als getestete Produktionsoberflächen auszugeben.

Die Schriftdateien müssen für die Darstellung einmal im umgebenden Dokument eingebunden werden. Die folgenden Blöcke benötigen darüber hinaus nur die oben definierten Variablen. Die obere Aussparung für die iOS-Systemleiste bleibt bewusst frei.

**Widerspruch zum Soll:** Ich übernehme weder die dort bereits festgelegte Schriftkombination noch den Briefmarkenstil. Sonst wäre das kein unabhängiger Gegenentwurf. Ich behalte aber die funktionalen Anforderungen einschließlich der schwebenden Menüleiste bei.

## 2. Bildschirm-Entwürfe

### 1-a Heute zuerst: Statt einer gleichförmigen Sendungsliste stehen ein angeschnittener Handlungsauftrag, ein zweigeteilter Tagesfahrplan und eine direkt erreichbare Abholaktion im Vordergrund.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:55px 20px 0">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <div style="font:700 43px/1 var(--font-head)">Sendungen</div>
      <div style="color:var(--ac);font-size:16px;font-weight:600;padding:12px 0">Archiv</div>
    </div>
    <div style="margin-top:7px;color:var(--sub);font-size:15px">Montag, 14. Dezember · 3 Aufgaben heute</div>
    <div style="margin-top:19px;background:var(--ac);color:var(--onac);padding:17px 18px 18px;clip-path:polygon(0 0,calc(100% - 5 * var(--radius)) 0,100% calc(5 * var(--radius)),100% 100%,0 100%)">
      <div style="font-size:14px;font-weight:600;letter-spacing:1.4px;color:var(--ac2)">ABHOLFRIST HEUTE</div>
      <div style="font:700 48px/1.08 var(--font-head);margin-top:5px">Bis 18 Uhr abholen</div>
      <div style="font-size:17px;margin-top:7px">Mütze · Kiosk West</div>
      <div style="margin-top:15px;display:flex;align-items:center;justify-content:space-between">
        <span style="font-size:15px">Lindenweg 8</span>
        <b style="background:var(--ac2);color:var(--ink);padding:13px 16px;border-radius:var(--radius)">Code zeigen</b>
      </div>
    </div>
    <div style="margin:20px 0 10px;font:700 27px/1 var(--font-head)">Außerdem heute</div>
    <div style="display:grid;grid-template-columns:81px 1fr;border-top:var(--rule) solid var(--line);padding:13px 0">
      <div style="border-right:calc(4 * var(--rule)) double var(--ac);font:700 27px/1 var(--font-num)">08:14<div style="font:400 14px/1.5 var(--font);color:var(--sub)">Stand</div></div>
      <div style="padding-left:15px"><b style="font-size:18px">Leselampe</b><div style="color:var(--sub);font-size:15px;margin-top:4px">DHL · In Zustellung</div></div>
    </div>
    <div style="display:grid;grid-template-columns:81px 1fr;border-top:var(--rule) solid var(--hair);padding:13px 0">
      <div style="border-right:calc(4 * var(--rule)) double var(--warn);font:700 25px/1.1 var(--font-num);color:var(--warn)">59,90 €<div style="font:400 14px/1.4 var(--font)">offen</div></div>
      <div style="padding-left:15px"><b style="font-size:18px">Parka · Erstattung</b><div style="color:var(--sub);font-size:15px;margin-top:4px">Heute erwartet · selbst notiert</div></div>
    </div>
    <div style="margin:16px 0 10px;font:700 27px/1 var(--font-head)">Als Nächstes</div>
    <div style="display:grid;grid-template-columns:81px 1fr;border-top:var(--rule) solid var(--line);padding:13px 0">
      <div style="border-right:calc(4 * var(--rule)) double var(--ac);font:700 25px/1.1 var(--font-num)">16.12.<div style="font:400 14px/1.5 var(--font);color:var(--sub)">Mittwoch</div></div>
      <div style="padding-left:15px"><b style="font-size:18px">Jeans zurückschicken</b><div style="color:var(--sub);font-size:15px;margin-top:4px">Letzter Tag der Rücksendefrist</div></div>
    </div>
    <div style="padding:12px 0;color:var(--ac);font-size:16px;font-weight:600;border-top:var(--rule) solid var(--hair)">Alle offenen Vorgänge ansehen →</div>
  </div>
  <div style="position:absolute;bottom:28px;left:12px;width:366px;height:60px;display:grid;grid-template-columns:80px 76px 54px 104px 52px;align-items:center;text-align:center;background:var(--ink);color:var(--onac);border-radius:var(--radius);font:600 15px/1 var(--font-head)">
    <b style="color:var(--ac2);text-decoration:underline;text-underline-offset:6px">Sendungen</b><span>Abholen</span><b style="background:var(--ac2);color:var(--ink);font:600 35px/50px var(--font-head);border-radius:var(--radius)">＋</b><span>Rücksendungen</span><span>Ich</span>
  </div>
</div>
```

### 1-b Tagesregister: Ein anwählbares Datumsband, eine durchgehende Zeitspalte und eine eigene Geldzeile ersetzen Suchfeld, kompakte Standardliste und Werbefläche.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:55px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <div style="font:700 39px/1 var(--font-head)">Dezember</div>
      <div style="font-size:16px;color:var(--ac);font-weight:600;padding:12px 0">Archiv</div>
    </div>
    <div style="display:grid;grid-template-columns:repeat(5,1fr);margin-top:17px;border-bottom:calc(2 * var(--rule)) solid var(--ac);text-align:center">
      <div style="background:var(--ac);color:var(--onac);padding:10px 0;clip-path:polygon(0 0,calc(100% - 2 * var(--radius)) 0,100% calc(2 * var(--radius)),100% 100%,0 100%)"><div style="font-size:14px">Heute</div><b style="font:700 35px/1.15 var(--font-num)">14</b></div>
      <div style="padding:10px 0;font-size:14px">Di<div style="font:600 35px/1.15 var(--font-num)">15</div></div>
      <div style="padding:10px 0;font-size:14px;background:var(--tint)">Mi<div style="font:600 35px/1.15 var(--font-num)">16</div></div>
      <div style="padding:10px 0;font-size:14px">Do<div style="font:600 35px/1.15 var(--font-num)">17</div></div>
      <div style="padding:10px 0;font-size:14px">Fr<div style="font:600 35px/1.15 var(--font-num)">18</div></div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin:22px 0 11px">
      <b style="font:700 29px/1 var(--font-head)">Heute, Montag</b>
      <span style="color:var(--sub);font-size:15px">3 Vorgänge</span>
    </div>
    <div style="display:grid;grid-template-columns:83px 1fr;padding:15px 0;border-top:var(--rule) solid var(--line)">
      <div style="border-right:calc(4 * var(--rule)) double var(--warn);color:var(--warn);font:700 30px/1 var(--font-num)">18:00<div style="font:400 14px/1.7 var(--font)">Frist</div></div>
      <div style="padding-left:15px"><b style="font-size:18px">Mütze abholen</b><div style="font-size:15px;margin:4px 0 9px;color:var(--sub)">Kiosk West · Lindenweg 8</div><b style="color:var(--ac);font-size:16px">Abholcode öffnen →</b></div>
    </div>
    <div style="display:grid;grid-template-columns:83px 1fr;padding:15px 0;border-top:var(--rule) solid var(--hair)">
      <div style="border-right:calc(4 * var(--rule)) double var(--ac);font:700 24px/1.1 var(--font-num)">Heute<div style="font:400 14px/1.7 var(--font);color:var(--sub)">erwartet</div></div>
      <div style="padding-left:15px"><b style="font-size:18px">Leselampe</b><div style="font-size:15px;margin-top:5px;color:var(--sub)">DHL · In Zustellung</div><div style="font-size:14px;color:var(--sub)">Angabe von DHL</div></div>
    </div>
    <div style="display:grid;grid-template-columns:83px 1fr;padding:15px 0;border-top:var(--rule) solid var(--hair)">
      <div style="border-right:calc(4 * var(--rule)) double var(--ac);font:700 25px/1.1 var(--font-num)">59,90 €</div>
      <div style="padding-left:15px"><b style="font-size:18px">Parka · Erstattung</b><div style="font-size:15px;margin-top:5px;color:var(--sub)">Heute erwartet · deine Angabe</div></div>
    </div>
    <div style="margin-top:20px;padding:17px 16px;background:var(--ink);color:var(--onac);display:flex;justify-content:space-between;align-items:center;clip-path:polygon(0 0,calc(100% - 4 * var(--radius)) 0,100% calc(4 * var(--radius)),100% 100%,0 100%)">
      <div style="font-size:15px">Erstattungen offen<div style="font:700 39px/1.1 var(--font-num);color:var(--ac2)">84,90 €</div></div>
      <span style="font-size:15px">2 Rücksendungen →</span>
    </div>
    <div style="padding:17px 0;color:var(--ac);font-weight:600;font-size:16px">Alle Sendungen ohne Termin →</div>
  </div>
  <div style="position:absolute;bottom:28px;left:12px;width:366px;height:60px;display:grid;grid-template-columns:80px 76px 54px 104px 52px;align-items:center;text-align:center;background:var(--ink);color:var(--onac);border-radius:var(--radius);font:600 15px/1 var(--font-head)">
    <b style="color:var(--ac2);text-decoration:underline;text-underline-offset:6px">Sendungen</b><span>Abholen</span><b style="background:var(--ac2);color:var(--ink);font:600 35px/50px var(--font-head);border-radius:var(--radius)">＋</b><span>Rücksendungen</span><span>Ich</span>
  </div>
</div>
```

### 2-a Nummernbeleg: Eine bereits eingefügte Nummer wird als prüfbarer Beleg mit hervorgehobenem Dienst und unterer Speicheraktion statt als mehrteiliges Eingabeformular dargestellt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 21px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:16px">
      <span style="color:var(--ac);padding:13px 0">Abbrechen</span>
      <span style="color:var(--sub)">Neue Sendung</span>
    </div>
    <div style="margin-top:22px;font:700 45px/1.02 var(--font-head)">Stimmt die Nummer?</div>
    <div style="margin-top:10px;font-size:16px;color:var(--sub)">Aus der Zwischenablage eingefügt.</div>
    <div style="margin-top:25px;padding:20px 17px;background:var(--card);border-left:calc(5 * var(--rule)) solid var(--ac);clip-path:polygon(0 0,calc(100% - 4 * var(--radius)) 0,100% calc(4 * var(--radius)),100% 100%,0 100%)">
      <div style="font-size:14px;letter-spacing:1.1px;color:var(--sub)">SENDUNGSNUMMER</div>
      <div style="font:600 31px/1.2 var(--font-num);font-variant-numeric:tabular-nums;margin-top:8px;overflow-wrap:anywhere">0034 0434 1612 3456 7890</div>
      <div style="display:flex;justify-content:space-between;color:var(--ac);font-size:16px;font-weight:600;padding:15px 0 19px">
        <span>Bearbeiten</span><span>Neu scannen</span>
      </div>
      <div style="border-top:var(--rule) solid var(--hair);padding-top:16px;display:flex;align-items:center;justify-content:space-between">
        <div><div style="color:var(--ok);font-size:15px">Am Nummernmuster erkannt</div><b style="font:700 33px/1.2 var(--font-head)">DHL</b></div>
        <b style="color:var(--ac);font-size:16px">Ändern</b>
      </div>
    </div>
    <div style="margin-top:25px;font-size:16px;font-weight:600">Name <span style="font-weight:400;color:var(--sub)">· optional</span></div>
    <div style="margin-top:8px;padding:15px 0;border-bottom:var(--rule) solid var(--line);color:var(--sub);font-size:18px">Zum Beispiel Leselampe</div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:18px 0;border-bottom:var(--rule) solid var(--hair)">
      <span style="font-size:16px">Liefertag notieren</span><span style="color:var(--ac);font-size:16px">Optional →</span>
    </div>
    <div style="font-size:15px;line-height:1.45;color:var(--sub);margin-top:20px">Die Erkennung läuft auf deinem iPhone. Du kannst den Paketdienst jederzeit ändern.</div>
  </div>
  <div style="position:absolute;bottom:48px;left:21px;right:21px">
    <div style="background:var(--ac);color:var(--onac);padding:17px 19px;border-radius:var(--radius);display:flex;justify-content:space-between;align-items:center;font-size:19px;font-weight:600">
      <span>Sendung speichern</span><span>→</span>
    </div>
    <div style="margin-top:12px;color:var(--sub);font-size:14px">Der Status ist noch nicht abgefragt.</div>
  </div>
</div>
```

### 2-b Scanabschluss: Ein zweigeteilter Scanner mit großem Erkennungsergebnis und kompakter Bestätigungszone verdrängt Tastatur, Premium-Schalter und gestapelte Formularfelder.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="height:346px;background:var(--ink);color:var(--onac);padding:54px 22px 0;box-sizing:border-box">
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:16px;padding:13px 0">
      <span>Abbrechen</span><span style="color:var(--ac2)">Erneut scannen</span>
    </div>
    <div style="margin-top:26px;font:700 39px/1 var(--font-head)">Nummer gelesen.</div>
    <div style="position:relative;margin-top:21px;padding:25px 7px;text-align:center">
      <div style="position:absolute;top:0;left:0;width:25px;height:23px;border-top:calc(3 * var(--rule)) solid var(--ac2);border-left:calc(3 * var(--rule)) solid var(--ac2)"></div>
      <div style="position:absolute;bottom:0;right:0;width:25px;height:23px;border-bottom:calc(3 * var(--rule)) solid var(--ac2);border-right:calc(3 * var(--rule)) solid var(--ac2)"></div>
      <div style="font:600 33px/1 var(--font-num);font-variant-numeric:tabular-nums;overflow-wrap:anywhere">00340434161234567890</div>
      <div style="margin-top:12px;font-size:15px;color:var(--ac2)">20 Ziffern · Nummer bearbeiten</div>
    </div>
    <div style="margin-top:22px;font-size:14px">Das Kamerabild bleibt auf deinem iPhone.</div>
  </div>
  <div style="padding:25px 22px 0">
    <div style="font-size:15px;color:var(--ok);font-weight:600">Paketdienst erkannt</div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:3px">
      <b style="font:700 55px/1 var(--font-head)">DHL</b>
      <b style="padding:15px 0;color:var(--ac);font-size:16px">Anderen wählen →</b>
    </div>
    <div style="border-top:var(--rule) solid var(--line);margin-top:19px;padding:17px 0;display:flex;justify-content:space-between;align-items:center">
      <b style="font-size:17px">Name hinzufügen</b><span style="font-size:15px;color:var(--sub)">Optional ＋</span>
    </div>
    <div style="border-top:var(--rule) solid var(--hair);padding:17px 0;display:flex;justify-content:space-between;align-items:center">
      <b style="font-size:17px">Liefertag</b><span style="font-size:15px;color:var(--sub)">Noch offen →</span>
    </div>
    <div style="background:var(--tint);padding:15px 16px;margin-top:14px;font-size:15px;line-height:1.4">Noch kein Versandstatus vorhanden. Speichern legt die Sendung auf deinem Gerät an.</div>
  </div>
  <div style="position:absolute;bottom:49px;left:22px;right:22px">
    <div style="padding:17px 19px;background:var(--ac);color:var(--onac);font-size:19px;font-weight:600;display:flex;justify-content:space-between;clip-path:polygon(0 0,calc(100% - 3 * var(--radius)) 0,100% calc(3 * var(--radius)),100% 100%,0 100%)">
      <span>Als DHL-Sendung speichern</span><span>→</span>
    </div>
  </div>
</div>
```

**Wichtig für beide Varianten:** Die dargestellten Zustände folgen bereits auf Scannen oder Einfügen. Der normale Weg lautet `＋ → Einfügen → Speichern` beziehungsweise `＋ → Scannen → Speichern` bei automatischer Erfassung. Die Rückfrage bei mehrdeutigem Nummernmuster ist wichtiger als die Drei-Tipps-Grenze. In diesem Fall muss „Paketdienst erkannt“ durch eine echte Auswahl ersetzt werden.

### 3-a Laufzettel: Der aktuelle Stand wird als typografische Leitinformation mit direkter Änderungsmöglichkeit, darunter als zeitlich ausgerichtetes Ereignisprotokoll ohne Kartenfläche präsentiert.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 21px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:16px;color:var(--ac);padding:13px 0">
      <span>← Sendungen</span><span>Bearbeiten</span>
    </div>
    <div style="font:700 43px/1 var(--font-head);margin-top:12px">Leselampe</div>
    <div style="font-size:15px;color:var(--sub);margin-top:8px">DHL · 00340434161234567890</div>
    <div style="margin-top:20px;background:var(--ac);color:var(--onac);padding:18px;clip-path:polygon(0 0,calc(100% - 5 * var(--radius)) 0,100% calc(5 * var(--radius)),100% 100%,0 100%)">
      <div style="font-size:14px;color:var(--ac2);letter-spacing:1px">DHL · HEUTE, 08:14</div>
      <div style="font:700 42px/1.1 var(--font-head);margin-top:5px">In Zustellung</div>
      <div style="margin-top:8px;font-size:16px">Heute erwartet · Angabe von DHL</div>
      <div style="margin-top:17px;border-top:var(--rule) solid var(--ac2);padding-top:14px;display:flex;justify-content:space-between;font-size:16px;font-weight:600">
        <span>Stand selbst ändern</span><span>→</span>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin:22px 0 12px">
      <b style="font:700 28px/1 var(--font-head)">Verlauf</b>
      <span style="font-size:14px;color:var(--sub)">Neuester zuerst</span>
    </div>
    <div style="display:grid;grid-template-columns:79px 1fr;padding:12px 0;border-top:var(--rule) solid var(--line)">
      <div style="font:700 24px/1 var(--font-num);border-right:calc(4 * var(--rule)) double var(--ac)">08:14<div style="font:400 14px/1.5 var(--font);color:var(--sub)">14.12.</div></div>
      <div style="padding-left:15px"><b style="font-size:17px">In Zustellung</b><div style="font-size:15px;color:var(--sub);margin-top:4px">Köln</div></div>
    </div>
    <div style="display:grid;grid-template-columns:79px 1fr;padding:12px 0;border-top:var(--rule) solid var(--hair)">
      <div style="font:600 24px/1 var(--font-num);border-right:calc(4 * var(--rule)) double var(--line)">05:02<div style="font:400 14px/1.5 var(--font);color:var(--sub)">14.12.</div></div>
      <div style="padding-left:15px"><b style="font-size:17px">Zustellzentrum erreicht</b><div style="font-size:15px;color:var(--sub);margin-top:4px">Köln</div></div>
    </div>
    <div style="display:grid;grid-template-columns:79px 1fr;padding:12px 0;border-top:var(--rule) solid var(--hair)">
      <div style="font:600 24px/1 var(--font-num);border-right:calc(4 * var(--rule)) double var(--line)">22:40<div style="font:400 14px/1.5 var(--font);color:var(--sub)">13.12.</div></div>
      <div style="padding-left:15px"><b style="font-size:17px">Paketzentrum verlassen</b><div style="font-size:15px;color:var(--sub);margin-top:4px">Hagen</div></div>
    </div>
    <div style="margin-top:12px;font-size:16px;color:var(--ac);font-weight:600;padding:8px 0">Alle 4 Ereignisse anzeigen →</div>
  </div>
  <div style="position:absolute;left:21px;right:21px;bottom:46px;padding:17px 16px;background:var(--ink);color:var(--onac);border-radius:var(--radius);font-size:17px;font-weight:600;display:flex;justify-content:space-between">
    <span>Beim Paketdienst ansehen</span><span>↗</span>
  </div>
</div>
```

### 3-b Ortsprotokoll: Eine ortsweise gruppierte Zeitleiste mit großem Herkunftsnachweis und unterer Statuswahl ersetzt die kompakte Statuskarte, das Kartenbild und die gewöhnliche Ereignisliste.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 21px 23px;background:var(--ink);color:var(--onac)">
    <div style="display:flex;justify-content:space-between;align-items:center;padding:12px 0;color:var(--ac2);font-size:16px">
      <span>← Sendungen</span><span>Details ändern</span>
    </div>
    <div style="font-size:17px;margin-top:15px">Leselampe · DHL</div>
    <div style="font:700 46px/1.05 var(--font-head);margin-top:6px">In Zustellung</div>
    <div style="font-size:15px;color:var(--ac2);margin-top:10px">Letzte Meldung von DHL · 14.12., 08:14</div>
    <div style="font:600 23px/1.1 var(--font-num);margin-top:19px">00340434161234567890</div>
  </div>
  <div style="padding:19px 21px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:700 28px/1 var(--font-head)">Stationen</b>
      <span style="color:var(--sub);font-size:14px">Zeitlich geordnet</span>
    </div>
    <div style="margin-top:15px;display:grid;grid-template-columns:68px 1fr">
      <div style="font:700 24px/1.1 var(--font-num);color:var(--sub)">12.12.</div>
      <div style="border-left:calc(3 * var(--rule)) solid var(--line);padding:0 0 17px 15px">
        <div style="font-size:17px;font-weight:600">Elektronisch angekündigt</div>
        <div style="font-size:15px;color:var(--sub);margin-top:4px">16:31 · Noch kein Ort gemeldet</div>
      </div>
      <div style="font:700 24px/1.1 var(--font-num);color:var(--sub)">13.12.</div>
      <div style="border-left:calc(3 * var(--rule)) solid var(--line);padding:0 0 17px 15px">
        <b style="font-size:18px">Hagen</b>
        <div style="font-size:15px;color:var(--sub);margin-top:4px">22:40 · Paketzentrum verlassen</div>
      </div>
      <div style="font:700 24px/1.1 var(--font-num);color:var(--ac)">14.12.</div>
      <div style="border-left:calc(3 * var(--rule)) solid var(--ac);padding:0 0 3px 15px">
        <b style="font-size:18px">Köln</b>
        <div style="font-size:15px;color:var(--sub);margin-top:5px">05:02 · Zustellzentrum erreicht</div>
        <div style="font-size:16px;font-weight:600;color:var(--ac);margin-top:8px">08:14 · In Zustellung</div>
      </div>
    </div>
    <div style="margin-top:20px;padding:15px 0;border-top:var(--rule) solid var(--line);border-bottom:var(--rule) solid var(--hair);display:flex;justify-content:space-between;color:var(--ac);font-weight:600;font-size:16px">
      <span>Beim Paketdienst ansehen</span><span>↗</span>
    </div>
    <div style="margin-top:15px;font-size:15px;color:var(--sub)">Schon angekommen? Eigenen Stand eintragen.</div>
    <div style="display:grid;grid-template-columns:1.5fr 1fr;gap:10px;margin-top:12px">
      <div style="background:var(--ac);color:var(--onac);padding:16px 12px;text-align:center;font-size:16px;font-weight:600;border-radius:var(--radius)">Zugestellt</div>
      <div style="border:calc(2 * var(--rule)) solid var(--ac);color:var(--ac);padding:14px 8px;text-align:center;font-weight:600;border-radius:var(--radius)">Anderes</div>
    </div>
    <div style="margin-top:13px;color:var(--sub);font-size:14px;line-height:1.4">Dein Eintrag bleibt von den Meldungen des Paketdienstes unterscheidbar.</div>
  </div>
</div>
```

### 4-a Vorzeigeschein: Ein bildschirmbreiter numerischer Abholcode, eine besonders sichtbare Ausschlussfrist und eine direkte Erledigungsaktion ersetzen die gewöhnliche Sendungsdetailansicht.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:700 43px/1 var(--font-head)">Abholen</b>
      <span style="font-size:16px;color:var(--ac);font-weight:600;padding:13px 0">Bearbeiten</span>
    </div>
    <div style="margin-top:14px;background:var(--ink);color:var(--onac);padding:18px 19px 20px;clip-path:polygon(0 0,calc(100% - 5 * var(--radius)) 0,100% calc(5 * var(--radius)),100% 100%,0 100%)">
      <div style="font-size:15px;color:var(--ac2);letter-spacing:1.1px">MÜTZE · ABHOLCODE</div>
      <div style="font:700 76px/1.15 var(--font-num);letter-spacing:2px;margin:7px 0;font-variant-numeric:tabular-nums">48 17 26</div>
      <div style="display:flex;justify-content:space-between;align-items:center;font-size:15px;border-top:var(--rule) solid var(--line);padding-top:14px">
        <span>Selbst hinterlegt</span><b style="color:var(--ac2)">Groß anzeigen →</b>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:96px 1fr;gap:15px;align-items:center;margin-top:19px;padding-bottom:17px;border-bottom:var(--rule) solid var(--line)">
      <div style="color:var(--warn);border-right:calc(4 * var(--rule)) double var(--warn)">
        <div style="font-size:14px;font-weight:600">HEUTE</div>
        <div style="font:700 38px/1 var(--font-num)">18:00</div>
      </div>
      <div><b style="font-size:18px">Letzter Abholtag</b><div style="color:var(--sub);font-size:15px;margin-top:4px">Montag, 14. Dezember</div></div>
    </div>
    <div style="margin-top:17px;font:700 30px/1.1 var(--font-head)">Kiosk West</div>
    <div style="font-size:17px;margin-top:6px">Lindenweg 8 · 50674 Köln</div>
    <div style="margin-top:6px;color:var(--sub);font-size:15px">Paketshop · Ausweis mitnehmen</div>
    <div style="margin-top:9px;padding:12px 0;color:var(--ac);font-weight:600;font-size:16px">Adresse in Karten öffnen ↗</div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:15px 0;border-top:var(--rule) solid var(--hair);border-bottom:var(--rule) solid var(--hair)">
      <span style="font-size:16px">Erinnerung</span><b style="color:var(--ok);font-size:16px">Heute, 16:30 · Ein</b>
    </div>
    <div style="font-size:14px;line-height:1.4;margin-top:12px;color:var(--sub)">Falls der Shop den Originalcode verlangt, zeige die Nachricht des Paketdienstes.</div>
  </div>
  <div style="position:absolute;left:20px;right:20px;bottom:109px;background:var(--ac);color:var(--onac);font-size:18px;font-weight:600;padding:16px 17px;border-radius:var(--radius);display:flex;justify-content:space-between">
    <span>Als abgeholt markieren</span><span>→</span>
  </div>
  <div style="position:absolute;bottom:28px;left:12px;width:366px;height:60px;display:grid;grid-template-columns:80px 76px 54px 104px 52px;align-items:center;text-align:center;background:var(--ink);color:var(--onac);border-radius:var(--radius);font:600 15px/1 var(--font-head)">
    <span>Sendungen</span><b style="color:var(--ac2);text-decoration:underline;text-underline-offset:6px">Abholen</b><b style="background:var(--ac2);color:var(--ink);font:600 35px/50px var(--font-head);border-radius:var(--radius)">＋</b><span>Rücksendungen</span><span>Ich</span>
  </div>
</div>
```

### 4-b Abholrunde: Ein nach Orten und Fristen geordnetes Mehrfachregister mit aufgeklapptem Code und getrennten Erinnerungsaktionen ersetzt die einzelne Sendungshistorie.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 20px 0">
    <div style="font:700 42px/1 var(--font-head)">Zwei Abholorte</div>
    <div style="margin-top:9px;font-size:16px;color:var(--sub)">Nach Frist sortiert · nicht nach Entfernung</div>
    <div style="margin-top:23px;border-top:calc(3 * var(--rule)) solid var(--warn);padding-top:13px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font:700 31px/1 var(--font-head)">Kiosk West</b>
        <b style="font-size:16px;color:var(--warn)">Heute bis 18 Uhr</b>
      </div>
      <div style="margin-top:8px;font-size:16px">Lindenweg 8 · Köln</div>
      <div style="margin-top:5px;font-size:15px;color:var(--sub)">Mütze · Paketshop</div>
      <div style="margin-top:15px;background:var(--ac2);padding:15px 16px 17px;clip-path:polygon(0 0,calc(100% - 4 * var(--radius)) 0,100% calc(4 * var(--radius)),100% 100%,0 100%)">
        <div style="font-size:14px;font-weight:600;letter-spacing:1px">DEIN ABHOLCODE</div>
        <div style="font:700 65px/1.1 var(--font-num);font-variant-numeric:tabular-nums">48 17 26</div>
        <div style="font-size:15px">Selbst eingetragen · Vergrößern →</div>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;padding:15px 0;font-size:16px">
        <span style="color:var(--ok);font-weight:600">Erinnerung 16:30</span>
        <span style="color:var(--ac);font-weight:600">Adresse ↗</span>
      </div>
      <div style="padding:13px 15px;background:var(--ac);color:var(--onac);font-weight:600;font-size:17px;border-radius:var(--radius);display:flex;justify-content:space-between">
        <span>Mütze abgeholt</span><span>→</span>
      </div>
    </div>
    <div style="margin-top:24px;border-top:calc(2 * var(--rule)) solid var(--ink);padding-top:14px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font:700 28px/1 var(--font-head)">Filiale am Markt</b>
        <b style="font-size:15px">17.12.</b>
      </div>
      <div style="margin-top:8px;font-size:16px">Marktstraße 21 · Köln</div>
      <div style="margin-top:5px;color:var(--sub);font-size:15px">Ladekabel · Kein Code hinterlegt</div>
      <div style="display:flex;justify-content:space-between;margin-top:8px;padding:14px 0;font-size:16px;color:var(--ac);font-weight:600">
        <span>Code ergänzen</span><span>Erinnern →</span>
      </div>
    </div>
    <div style="font-size:14px;line-height:1.4;color:var(--sub);border-top:var(--rule) solid var(--hair);padding-top:12px">Abholbedingungen stehen in der Nachricht des Paketdienstes.</div>
  </div>
  <div style="position:absolute;bottom:28px;left:12px;width:366px;height:60px;display:grid;grid-template-columns:80px 76px 54px 104px 52px;align-items:center;text-align:center;background:var(--ink);color:var(--onac);border-radius:var(--radius);font:600 15px/1 var(--font-head)">
    <span>Sendungen</span><b style="color:var(--ac2);text-decoration:underline;text-underline-offset:6px">Abholen</b><b style="background:var(--ac2);color:var(--ink);font:600 35px/50px var(--font-head);border-radius:var(--radius)">＋</b><span>Rücksendungen</span><span>Ich</span>
  </div>
</div>
```

**Produktgrenze:** Ein selbst hinterlegter Zahlencode ersetzt nicht automatisch einen vom Paketdienst erzeugten QR-Code, einen dynamischen Abholcode oder eine Identitätsprüfung. Ich würde ausdrücklich keinen vermeintlich gültigen Barcode aus einer beliebigen Nummer erzeugen. Das wäre ein gefährlicher Produktfehler am wichtigsten Nutzungsmoment.

### 5-a Offene Rechnung: Eine dominante Erstattungssumme, eine geldbetragsbezogene Buchungstabelle und ein separat priorisierter Rücksendeauftrag ersetzen das Archiv zugestellter Sendungen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:700 38px/1 var(--font-head)">Rücksendungen</b>
      <span style="font-size:15px;color:var(--ac);font-weight:600;padding:13px 0">Erledigt</span>
    </div>
    <div style="margin-top:18px;background:var(--ink);color:var(--onac);padding:17px 18px 19px;clip-path:polygon(0 0,calc(100% - 5 * var(--radius)) 0,100% calc(5 * var(--radius)),100% 100%,0 100%)">
      <div style="font-size:15px;letter-spacing:1px">NOCH OFFEN</div>
      <div style="font:700 69px/1 var(--font-num);color:var(--ac2);margin-top:5px;font-variant-numeric:tabular-nums">84,90 €</div>
      <div style="margin-top:9px;font-size:15px">2 ausstehende Erstattungen</div>
    </div>
    <div style="margin-top:21px;display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 27px/1 var(--font-head)">Noch abschicken</b>
      <span style="color:var(--warn);font-weight:600;font-size:15px">1 Frist</span>
    </div>
    <div style="display:grid;grid-template-columns:80px 1fr;gap:14px;padding:14px 0;border-top:var(--rule) solid var(--line);margin-top:10px">
      <div style="border-right:calc(4 * var(--rule)) double var(--warn);color:var(--warn)">
        <b style="font:700 28px/1 var(--font-num)">16.12.</b><div style="font-size:14px;margin-top:4px">bis Mi.</div>
      </div>
      <div><b style="font-size:18px">Jeans</b><div style="font-size:15px;color:var(--sub);margin-top:3px">Erinnerung am 15.12.</div><div style="font-size:16px;font-weight:600;color:var(--ac);margin-top:9px">Als abgeschickt eintragen →</div></div>
    </div>
    <div style="margin-top:13px;font:700 27px/1 var(--font-head)">Auf Geld warten</div>
    <div style="display:flex;justify-content:space-between;border-top:var(--rule) solid var(--line);margin-top:11px;padding:13px 0">
      <div><b style="font-size:18px">Parka</b><div style="font-size:14px;color:var(--sub);margin-top:4px">Abgeschickt am 02.12.</div><div style="font-size:15px;color:var(--warn);margin-top:4px;font-weight:600">Heute erwartet</div></div>
      <div style="text-align:right"><b style="font:700 28px/1 var(--font-num)">59,90 €</b><div style="margin-top:10px;color:var(--ac);font-size:15px;font-weight:600">Erhalten?</div></div>
    </div>
    <div style="display:flex;justify-content:space-between;border-top:var(--rule) solid var(--hair);padding:13px 0">
      <div><b style="font-size:18px">Gürtel</b><div style="font-size:14px;color:var(--sub);margin-top:4px">Abgeschickt am 04.12.</div><div style="font-size:15px;margin-top:4px">Erwartet bis 18.12.</div></div>
      <div style="text-align:right"><b style="font:700 28px/1 var(--font-num)">25,00 €</b><div style="margin-top:10px;color:var(--ac);font-size:15px;font-weight:600">Erhalten?</div></div>
    </div>
    <div style="font-size:14px;color:var(--sub);line-height:1.4;padding-top:10px;border-top:var(--rule) solid var(--hair)">Beträge und Termine nach deinen Angaben. Kein Zugriff auf dein Bankkonto.</div>
  </div>
  <div style="position:absolute;bottom:28px;left:12px;width:366px;height:60px;display:grid;grid-template-columns:80px 76px 54px 104px 52px;align-items:center;text-align:center;background:var(--ink);color:var(--onac);border-radius:var(--radius);font:600 15px/1 var(--font-head)">
    <span>Sendungen</span><span>Abholen</span><b style="background:var(--ac2);color:var(--ink);font:600 35px/50px var(--font-head);border-radius:var(--radius)">＋</b><b style="color:var(--ac2);text-decoration:underline;text-underline-offset:6px">Rücksendungen</b><span>Ich</span>
  </div>
</div>
```

### 5-b Fristenbuch: Eine chronologische Terminschiene mit wechselnden Aufgabenarten, integrierten Beträgen und einem festen Summenabschluss tritt an die Stelle des rückwärts sortierten Zustellarchivs.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 20px 0">
    <div style="font:700 39px/1 var(--font-head)">Rücksendeplan</div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:12px">
      <span style="font-size:16px;color:var(--sub)">Montag, 14. Dezember</span>
      <b style="font-size:15px;color:var(--ac)">Erledigte →</b>
    </div>
    <div style="margin-top:23px;display:grid;grid-template-columns:71px 1fr">
      <div style="border-right:calc(4 * var(--rule)) double var(--warn);color:var(--warn);padding:3px 0 28px">
        <b style="font:700 44px/1 var(--font-num)">14</b><div style="font-size:14px;font-weight:600">HEUTE</div>
      </div>
      <div style="margin-left:16px;border-top:calc(2 * var(--rule)) solid var(--warn);padding:12px 0 24px">
        <div style="font-size:14px;color:var(--warn);font-weight:600;letter-spacing:0.7px">ERSTATTUNG ERWARTET</div>
        <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:7px">
          <b style="font-size:19px">Parka</b><b style="font:700 27px/1 var(--font-num)">59,90 €</b>
        </div>
        <div style="color:var(--sub);font-size:15px;margin-top:5px">Abgeschickt am 02.12.</div>
        <div style="color:var(--ac);font-size:16px;font-weight:600;margin-top:12px">Geldeingang eintragen →</div>
      </div>
      <div style="border-right:calc(4 * var(--rule)) double var(--ac);padding:3px 0 28px">
        <b style="font:700 44px/1 var(--font-num)">16</b><div style="font-size:14px;font-weight:600">MI.</div>
      </div>
      <div style="margin-left:16px;border-top:var(--rule) solid var(--line);padding:12px 0 24px">
        <div style="font-size:14px;color:var(--ac);font-weight:600;letter-spacing:0.7px">LETZTER RÜCKSENDETAG</div>
        <b style="font-size:19px;display:block;margin-top:7px">Jeans</b>
        <div style="color:var(--sub);font-size:15px;margin-top:5px">Erinnerung am 15.12., 09:00</div>
        <div style="color:var(--ac);font-size:16px;font-weight:600;margin-top:12px">Abschicken bestätigen →</div>
      </div>
      <div style="border-right:calc(4 * var(--rule)) double var(--line);padding:3px 0 20px">
        <b style="font:700 44px/1 var(--font-num)">18</b><div style="font-size:14px;font-weight:600">FR.</div>
      </div>
      <div style="margin-left:16px;border-top:var(--rule) solid var(--line);padding:12px 0 17px">
        <div style="font-size:14px;color:var(--sub);font-weight:600">ERSTATTUNG ERWARTET</div>
        <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:7px">
          <b style="font-size:19px">Gürtel</b><b style="font:700 27px/1 var(--font-num)">25,00 €</b>
        </div>
        <div style="color:var(--sub);font-size:15px;margin-top:5px">Abgeschickt am 04.12.</div>
      </div>
    </div>
    <div style="margin-top:22px;padding:17px;background:var(--ac);color:var(--onac);clip-path:polygon(0 0,calc(100% - 4 * var(--radius)) 0,100% calc(4 * var(--radius)),100% 100%,0 100%)">
      <div style="display:flex;align-items:baseline;justify-content:space-between">
        <span style="font-size:17px;font-weight:600">Noch offen</span>
        <b style="font:700 44px/1 var(--font-num);color:var(--ac2)">84,90 €</b>
      </div>
      <div style="font-size:14px;margin-top:9px">2 Erstattungen · deine Beträge und Termine</div>
    </div>
    <div style="padding:17px 0;font-size:16px;color:var(--ac);font-weight:600">Rücksendung hinzufügen ＋</div>
  </div>
  <div style="position:absolute;bottom:28px;left:12px;width:366px;height:60px;display:grid;grid-template-columns:80px 76px 54px 104px 52px;align-items:center;text-align:center;background:var(--ink);color:var(--onac);border-radius:var(--radius);font:600 15px/1 var(--font-head)">
    <span>Sendungen</span><span>Abholen</span><b style="background:var(--ac2);color:var(--ink);font:600 35px/50px var(--font-head);border-radius:var(--radius)">＋</b><b style="color:var(--ac2);text-decoration:underline;text-underline-offset:6px">Rücksendungen</b><span>Ich</span>
  </div>
</div>
```

### 6-a Gerätepass: Ein transparenter Datenfluss mit zweispaltigem Verzeichnis und nachgeordneter Tarifverwaltung ersetzt Premium-Werbekopf, Kontozeile und allgemeine Einstellungsgruppen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:700 43px/1 var(--font-head)">Ich</b>
      <span style="font-size:15px;color:var(--ok);font-weight:600">Ohne Konto</span>
    </div>
    <div style="margin-top:18px;background:var(--tint);padding:17px 18px 20px;clip-path:polygon(0 0,calc(100% - 5 * var(--radius)) 0,100% calc(5 * var(--radius)),100% 100%,0 100%)">
      <div style="font:700 32px/1.05 var(--font-head)">Was bleibt auf dem iPhone?</div>
      <div style="margin-top:14px;font-size:16px;line-height:1.4">Namen, Beträge, Notizen, Abholcodes und deine Sendungsverläufe.</div>
      <div style="margin-top:14px;padding-top:12px;border-top:var(--rule) solid var(--line);font-size:15px;line-height:1.4">
        <b>Bei einer Statusabfrage:</b><br>Sendungsnummer und Paketdienst gehen an den Abfragedienst.
      </div>
      <div style="margin-top:13px;color:var(--ac);font-size:16px;font-weight:600">Datenblatt ansehen →</div>
    </div>
    <div style="margin-top:21px;font:700 27px/1 var(--font-head)">Auf diesem Gerät</div>
    <div style="margin-top:10px;border-top:var(--rule) solid var(--line);display:flex;justify-content:space-between;padding:15px 0;font-size:16px">
      <span>Erinnerungen</span><b style="color:var(--ac)">Verwalten →</b>
    </div>
    <div style="border-top:var(--rule) solid var(--hair);display:flex;justify-content:space-between;padding:15px 0;font-size:16px">
      <span>Sprache</span><b style="color:var(--ac)">Deutsch →</b>
    </div>
    <div style="border-top:var(--rule) solid var(--hair);display:flex;justify-content:space-between;padding:15px 0;font-size:16px">
      <span>Archiv</span><b style="color:var(--ac)">Öffnen →</b>
    </div>
    <div style="border-top:var(--rule) solid var(--hair);display:flex;justify-content:space-between;padding:15px 0;font-size:16px">
      <span>App-Daten</span><b style="color:var(--ac)">Verwalten →</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:12px;background:var(--ink);color:var(--onac);padding:15px 16px">
      <div><b style="font:700 24px/1 var(--font-head)">Paketlotse Plus</b><div style="font-size:14px;color:var(--ac2);margin-top:5px">Jahresabo aktiv</div></div>
      <b style="font-size:15px">Verwalten ↗</b>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:14px;padding:12px 0;color:var(--ac);font-size:15px;font-weight:600">
      <span>Hilfe und Kontakt</span><span>Rechtliches</span>
    </div>
  </div>
  <div style="position:absolute;bottom:28px;left:12px;width:366px;height:60px;display:grid;grid-template-columns:80px 76px 54px 104px 52px;align-items:center;text-align:center;background:var(--ink);color:var(--onac);border-radius:var(--radius);font:600 15px/1 var(--font-head)">
    <span>Sendungen</span><span>Abholen</span><b style="background:var(--ac2);color:var(--ink);font:600 35px/50px var(--font-head);border-radius:var(--radius)">＋</b><span>Rücksendungen</span><b style="color:var(--ac2);text-decoration:underline;text-underline-offset:6px">Ich</b>
  </div>
</div>
```

### 6-b Erinnerungswerkstatt: Eine direkt bearbeitbare Erinnerungstabelle, ein ausgewiesener Systemstatus und eine schmale Verwaltungsliste machen aus der Einstellungsseite ein Arbeitswerkzeug.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 42px/1 var(--font-head)">Ich</b>
      <span style="font-size:15px;color:var(--sub)">Paketlotse Plus</span>
    </div>
    <div style="margin-top:21px;font:700 34px/1.05 var(--font-head)">Wann soll ich erinnern?</div>
    <div style="margin-top:11px;color:var(--sub);font-size:15px;line-height:1.4">Vorgaben für neue Termine. Einzelne Sendungen können davon abweichen.</div>
    <div style="margin-top:17px;background:var(--ac2);padding:12px 14px;display:flex;justify-content:space-between;align-items:center">
      <b style="font-size:15px">iOS-Mitteilungen erlaubt</b><span style="font-size:15px">Prüfen ↗</span>
    </div>
    <div style="margin-top:16px;border-top:calc(2 * var(--rule)) solid var(--ink)">
      <div style="display:grid;grid-template-columns:1fr auto;gap:10px;padding:15px 0;align-items:center">
        <div><b style="font-size:17px">Liefertag</b><div style="font-size:14px;color:var(--sub);margin-top:4px">Am selben Tag</div></div>
        <b style="font:700 28px/1 var(--font-num);color:var(--ac)">08:00 →</b>
      </div>
      <div style="display:grid;grid-template-columns:1fr auto;gap:10px;padding:15px 0;align-items:center;border-top:var(--rule) solid var(--hair)">
        <div><b style="font-size:17px">Abholfrist</b><div style="font-size:14px;color:var(--sub);margin-top:4px">Am Vortag</div></div>
        <b style="font:700 28px/1 var(--font-num);color:var(--ac)">17:00 →</b>
      </div>
      <div style="display:grid;grid-template-columns:1fr auto;gap:10px;padding:15px 0;align-items:center;border-top:var(--rule) solid var(--hair)">
        <div><b style="font-size:17px">Rücksendefrist</b><div style="font-size:14px;color:var(--sub);margin-top:4px">Am Vortag</div></div>
        <b style="font:700 28px/1 var(--font-num);color:var(--ac)">09:00 →</b>
      </div>
      <div style="display:grid;grid-template-columns:1fr auto;gap:10px;padding:15px 0;align-items:center;border-top:var(--rule) solid var(--hair)">
        <div><b style="font-size:17px">Erstattung</b><div style="font-size:14px;color:var(--sub);margin-top:4px">Am erwarteten Datum</div></div>
        <b style="font:700 28px/1 var(--font-num);color:var(--ac)">18:00 →</b>
      </div>
    </div>
    <div style="margin-top:12px;border-top:calc(2 * var(--rule)) solid var(--ink);padding-top:15px;font:700 25px/1 var(--font-head)">Verwaltung</div>
    <div style="display:flex;justify-content:space-between;padding:13px 0;font-size:16px;border-bottom:var(--rule) solid var(--hair)">
      <span>Plus und Käufe</span><b style="color:var(--ac)">Verwalten →</b>
    </div>
    <div style="display:flex;justify-content:space-between;padding:13px 0;font-size:16px;border-bottom:var(--rule) solid var(--hair)">
      <span>Datenschutz und Speicher</span><b style="color:var(--ac)">→</b>
    </div>
    <div style="display:flex;justify-content:space-between;padding:15px 0;font-size:15px;color:var(--ac);font-weight:600">
      <span>Deutsch</span><span>Hilfe</span><span>Rechtliches</span>
    </div>
  </div>
  <div style="position:absolute;bottom:28px;left:12px;width:366px;height:60px;display:grid;grid-template-columns:80px 76px 54px 104px 52px;align-items:center;text-align:center;background:var(--ink);color:var(--onac);border-radius:var(--radius);font:600 15px/1 var(--font-head)">
    <span>Sendungen</span><span>Abholen</span><b style="background:var(--ac2);color:var(--ink);font:600 35px/50px var(--font-head);border-radius:var(--radius)">＋</b><span>Rücksendungen</span><b style="color:var(--ac2);text-decoration:underline;text-underline-offset:6px">Ich</b>
  </div>
</div>
```

**Widerspruch zum Datenblatt:** „Nichts wird dort gespeichert“ ist eine technische und gegebenenfalls vertraglich abzusichernde Behauptung. Eine Zustimmung des Inhabers beweist das Verhalten eines externen Abfragedienstes nicht. Deshalb steht diese Aussage nicht als Versprechen in meinen Entwürfen.

### 7-a Erst benutzen: Ein gratis nutzbarer Einstieg mit konkretem Leistungsbeispiel, primärer Gratisaktion und nachgeordnetem Tarifvergleich ersetzt die unmittelbar vorgeschaltete Premium-Verkaufsseite.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:55px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:700 26px/1 var(--font-head);color:var(--ac)">Paketlotse</b>
      <span style="font-size:15px;color:var(--sub)">Ohne Konto</span>
    </div>
    <div style="font:700 46px/1.02 var(--font-head);margin-top:23px">Was kommt?<br>Was muss zurück?</div>
    <div style="margin-top:16px;background:var(--ink);color:var(--onac);padding:16px 17px;clip-path:polygon(0 0,calc(100% - 5 * var(--radius)) 0,100% calc(5 * var(--radius)),100% 100%,0 100%)">
      <div style="font-size:14px;color:var(--ac2);letter-spacing:1px">BEISPIEL AUS DEM ALLTAG</div>
      <div style="display:grid;grid-template-columns:78px 1fr;gap:13px;margin-top:15px;align-items:center">
        <div style="font:700 25px/1 var(--font-num);border-right:calc(4 * var(--rule)) double var(--ac2)">Heute</div><span style="font-size:16px">Mütze abholen</span>
        <div style="font:700 25px/1 var(--font-num);border-right:calc(4 * var(--rule)) double var(--ac2)">16.12.</div><span style="font-size:16px">Jeans zurückschicken</span>
        <div style="font:700 25px/1 var(--font-num);color:var(--ac2);border-right:calc(4 * var(--rule)) double var(--ac2)">59,90 €</div><span style="font-size:16px">Erstattung im Blick</span>
      </div>
    </div>
    <div style="font:700 28px/1 var(--font-head);margin-top:20px">Bis zu 5 offene Sendungen gratis</div>
    <div style="font-size:15px;color:var(--sub);line-height:1.4;margin-top:8px">Scannen, Abholcodes und lokale Fristerinnerungen. Ohne Werbung.</div>
    <div style="display:flex;justify-content:space-between;background:var(--ac);color:var(--onac);padding:16px;margin-top:13px;font-size:18px;font-weight:600;border-radius:var(--radius)">
      <span>Gratis anfangen</span><span>→</span>
    </div>
    <div style="margin-top:19px;border-top:var(--rule) solid var(--line);padding-top:14px">
      <b style="font:700 25px/1 var(--font-head)">Mehr mit Paketlotse Plus</b>
      <div style="font-size:15px;line-height:1.35;color:var(--sub);margin-top:6px">Unbegrenzt offene Sendungen und die Summe ausstehender Erstattungen.</div>
      <div style="display:flex;justify-content:space-between;padding:11px 0 5px;align-items:baseline">
        <b style="font-size:16px">Jahresabo</b><b style="font:700 25px/1 var(--font-num)">9,99 € / Jahr</b>
      </div>
      <div style="display:flex;justify-content:space-between;padding:7px 0;align-items:baseline">
        <span style="font-size:16px">Monatsabo</span><b style="font:600 23px/1 var(--font-num)">1,99 € / Monat</b>
      </div>
      <div style="color:var(--ac);font-size:16px;font-weight:600;padding:10px 0">Plus und Testangebot ansehen →</div>
    </div>
  </div>
  <div style="position:absolute;bottom:38px;left:22px;right:22px;border-top:var(--rule) solid var(--hair);padding-top:14px;display:flex;justify-content:space-between;align-items:center;font-size:14px;color:var(--ac)">
    <span>Datenschutz</span><span>Nutzungsbedingungen</span>
  </div>
</div>
```

### 7-b Offenes Preisblatt: Ein nüchterner Leistungsvergleich mit offen ausgewiesener Verlängerung, deutlich unterscheidbaren Tarifzeilen und sichtbarem Gratisweg ersetzt Illustration, Vorteilsversprechen und dominanten Testknopf.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 21px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;padding:10px 0">
      <b style="font:700 24px/1 var(--font-head);color:var(--ac)">Paketlotse Plus</b>
      <b style="color:var(--ac);font-size:16px">Gratis weiter →</b>
    </div>
    <div style="font:700 40px/1.03 var(--font-head);margin-top:14px">Mehr Sendungen.<br>Offenes Geld im Blick.</div>
    <div style="margin-top:18px;display:grid;grid-template-columns:1fr 65px 61px;align-items:center;font-size:15px">
      <div style="border-bottom:var(--rule) solid var(--line);padding:10px 0;color:var(--sub)">Leistung</div>
      <b style="border-bottom:var(--rule) solid var(--line);padding:10px 0;text-align:center">Gratis</b>
      <b style="border-bottom:var(--rule) solid var(--line);padding:10px 0;text-align:center;color:var(--ac)">Plus</b>
      <span style="padding:11px 0">Offene Sendungen</span><b style="text-align:center">5</b><b style="text-align:center;color:var(--ac)">Alle</b>
      <span style="padding:9px 0">Fristerinnerungen</span><span style="text-align:center">Ja</span><b style="text-align:center;color:var(--ac)">Ja</b>
      <span style="padding:9px 0">Erstattungssumme</span><span style="text-align:center">Nein</span><b style="text-align:center;color:var(--ac)">Ja</b>
    </div>
    <div style="margin-top:14px;background:var(--ac);color:var(--onac);padding:14px 16px;clip-path:polygon(0 0,calc(100% - 4 * var(--radius)) 0,100% calc(4 * var(--radius)),100% 100%,0 100%)">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font:700 25px/1 var(--font-head)">Jahr · gewählt</b>
        <b style="font:700 29px/1 var(--font-num)">9,99 € / Jahr</b>
      </div>
      <div style="font-size:15px;color:var(--ac2);margin-top:9px;font-weight:600">7 Tage gratis, danach 9,99 € jährlich</div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:15px 14px;border:var(--rule) solid var(--line);margin-top:10px;border-radius:var(--radius)">
      <div><b style="font-size:17px">Monat</b><div style="font-size:14px;color:var(--sub);margin-top:3px">Ohne Testzeitraum</div></div>
      <b style="font:700 25px/1 var(--font-num)">1,99 € / Monat</b>
    </div>
    <div style="margin-top:15px;font-size:14px;line-height:1.4;color:var(--sub)">Das Abo verlängert sich automatisch. In deinen Apple-Abos mindestens 24 Stunden vor Ende des Testzeitraums oder der Laufzeit kündigen.</div>
    <div style="margin-top:15px;padding:16px;background:var(--ink);color:var(--onac);border-radius:var(--radius);display:flex;justify-content:space-between;align-items:center;font-weight:600;font-size:17px">
      <span>7 Tage gratis testen</span><span style="color:var(--ac2)">→</span>
    </div>
    <div style="padding:14px 0;color:var(--ac);font-weight:600;font-size:16px">Käufe wiederherstellen</div>
    <div style="display:flex;justify-content:space-between;border-top:var(--rule) solid var(--hair);padding-top:14px;font-size:14px;color:var(--ac)">
      <span>Datenschutz</span><span>Nutzungsbedingungen</span>
    </div>
  </div>
</div>
```

**Preis- und Store-Einordnung:**

- **Sicher gerechnet:** 9,99 € jährlich stehen 23,88 € für zwölf einzelne Monate gegenüber. Das Jahresangebot ist damit rund 58 % günstiger als zwölf Monatszahlungen. Das ist ein großer Abstand, kein kleiner Laufzeitvorteil.
- **Meine Empfehlung, keine belegte Marktkenntnis:** Erst die Gratisnutzung ermöglichen. Den Plus-Verkauf an die sechste offene Sendung oder den tatsächlichen Bedarf an der Erstattungssumme koppeln. Sichere Fristerinnerungen nicht als Druckmittel sperren.
- **Aus dem Gedächtnis:** Preis, Laufzeit, Verlängerung, Wiederherstellung und rechtliche Links müssen beim Abo-Abschluss klar zugänglich sein. Die konkrete StoreKit-Berechtigung zum Testzeitraum muss die App verwenden. Vor Veröffentlichung aktuelle Apple-Vorgaben prüfen.
- **Entwurfsannahme:** Variante 7-b zeigt einen zum Test berechtigten Nutzer mit ausgewähltem Jahresangebot. Beim Monatsangebot oder fehlender Berechtigung müssen Knopf und Preistext wechseln. Automatische Paketabfragen, die noch nicht funktionieren, sind ausdrücklich kein beworbenes Kaufargument.

### 8-a Aktionsauszug: Eine schwebende Fünfernavigation öffnet über dem mittigen Plus eine angeschlossene Schnellwahl für Erfassungsarten statt eines kleinen Kopfzeilen-Plus über einer Dreierreiterleiste.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:55px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:700 42px/1 var(--font-head)">Sendungen</b>
      <span style="font-size:16px;color:var(--ac);font-weight:600">Archiv</span>
    </div>
    <div style="margin-top:10px;font-size:15px;color:var(--sub)">Montag, 14. Dezember</div>
    <div style="margin-top:18px;background:var(--tint);padding:17px;clip-path:polygon(0 0,calc(100% - 4 * var(--radius)) 0,100% calc(4 * var(--radius)),100% 100%,0 100%)">
      <div style="color:var(--warn);font-size:15px;font-weight:600">ABHOLFRIST HEUTE</div>
      <div style="font:700 39px/1.1 var(--font-head);margin-top:5px">Mütze bis 18 Uhr</div>
      <div style="color:var(--sub);font-size:16px;margin-top:6px">Kiosk West · Lindenweg 8</div>
    </div>
    <div style="display:grid;grid-template-columns:80px 1fr;margin-top:22px;border-top:var(--rule) solid var(--line);padding:14px 0">
      <div style="border-right:calc(4 * var(--rule)) double var(--ac);font:700 26px/1 var(--font-num)">08:14</div>
      <div style="padding-left:14px"><b style="font-size:18px">Leselampe</b><div style="font-size:15px;color:var(--sub);margin-top:5px">DHL · In Zustellung</div></div>
    </div>
    <div style="display:grid;grid-template-columns:80px 1fr;border-top:var(--rule) solid var(--hair);padding:14px 0">
      <div style="border-right:calc(4 * var(--rule)) double var(--ac);font:700 25px/1 var(--font-num)">59,90 €</div>
      <div style="padding-left:14px"><b style="font-size:18px">Parka</b><div style="font-size:15px;color:var(--sub);margin-top:5px">Erstattung offen</div></div>
    </div>
  </div>
  <div style="position:absolute;left:12px;right:12px;bottom:82px;background:var(--ink);color:var(--onac);padding:20px 18px 19px;clip-path:polygon(0 0,calc(100% - 5 * var(--radius)) 0,100% calc(5 * var(--radius)),100% 100%,0 100%)">
    <div style="font:700 33px/1 var(--font-head)">Was kommt dazu?</div>
    <div style="margin-top:18px;background:var(--ac2);color:var(--ink);display:flex;justify-content:space-between;align-items:center;padding:16px;font-size:18px;font-weight:600;border-radius:var(--radius)">
      <span>Sendungsnummer scannen</span><span>→</span>
    </div>
    <div style="padding:17px 2px;display:flex;justify-content:space-between;border-bottom:var(--rule) solid var(--line);font-size:17px;font-weight:600">
      <span>Nummer einfügen</span><span style="color:var(--ac2)">→</span>
    </div>
    <div style="padding:15px 2px;display:flex;justify-content:space-between;border-bottom:var(--rule) solid var(--line);font-size:16px">
      <span>Nummer eintippen</span><span>→</span>
    </div>
    <div style="padding:15px 2px 10px;display:flex;justify-content:space-between;font-size:16px">
      <span>Rücksendung anlegen</span><span>→</span>
    </div>
  </div>
  <div style="position:absolute;bottom:28px;left:12px;width:366px;height:60px;display:grid;grid-template-columns:80px 76px 54px 104px 52px;align-items:center;text-align:center;background:var(--ink);color:var(--onac);border-radius:var(--radius);font:600 15px/1 var(--font-head)">
    <b style="color:var(--ac2);text-decoration:underline;text-underline-offset:6px">Sendungen</b><span>Abholen</span><b style="background:var(--ac2);color:var(--ink);font:600 35px/50px var(--font-head);border-radius:var(--radius)">×</b><span>Rücksendungen</span><span>Ich</span>
  </div>
</div>
```

### 8-b Direktaufnahme: Der zentrale Navigationsplatz startet eine große Scanansicht mit unmittelbarer Einfügealternative und eigener Abbruchposition statt eines zusätzlichen Auswahlformulars.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 21px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:700 39px/1 var(--font-head)">Neue Sendung</b>
      <span style="font-size:16px;color:var(--ac);font-weight:600;padding:12px 0">Schließen</span>
    </div>
    <div style="font-size:16px;line-height:1.4;color:var(--sub);margin-top:10px">Halte den Strichcode der Sendungsnummer in den Ausschnitt.</div>
  </div>
  <div style="margin-top:21px;background:var(--ink);color:var(--onac);height:314px;position:relative;overflow:hidden">
    <div style="position:absolute;left:23px;top:20px;font-size:14px;color:var(--ac2);letter-spacing:1.2px">SCANNER</div>
    <div style="position:absolute;right:23px;top:18px;font-size:16px">Licht einschalten</div>
    <div style="position:absolute;top:75px;left:31px;right:31px;height:152px">
      <div style="position:absolute;left:0;top:0;width:31px;height:31px;border-left:calc(4 * var(--rule)) solid var(--ac2);border-top:calc(4 * var(--rule)) solid var(--ac2)"></div>
      <div style="position:absolute;right:0;top:0;width:31px;height:31px;border-right:calc(4 * var(--rule)) solid var(--ac2);border-top:calc(4 * var(--rule)) solid var(--ac2)"></div>
      <div style="position:absolute;left:0;bottom:0;width:31px;height:31px;border-left:calc(4 * var(--rule)) solid var(--ac2);border-bottom:calc(4 * var(--rule)) solid var(--ac2)"></div>
      <div style="position:absolute;right:0;bottom:0;width:31px;height:31px;border-right:calc(4 * var(--rule)) solid var(--ac2);border-bottom:calc(4 * var(--rule)) solid var(--ac2)"></div>
      <div style="position:absolute;left:13px;right:13px;top:76px;border-top:var(--rule) solid var(--ac2)"></div>
    </div>
    <div style="position:absolute;left:23px;bottom:21px;right:23px;font-size:15px;line-height:1.4">Die Aufnahme wird auf dem Gerät gelesen und nicht hochgeladen.</div>
  </div>
  <div style="padding:21px 21px 0">
    <div style="font:700 27px/1 var(--font-head)">Nummer schon kopiert?</div>
    <div style="background:var(--ac);color:var(--onac);padding:16px;margin-top:14px;font-weight:600;font-size:18px;display:flex;justify-content:space-between;border-radius:var(--radius)">
      <span>Nummer einfügen</span><span>→</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:17px 0;border-bottom:var(--rule) solid var(--line);font-size:16px;font-weight:600;color:var(--ac)">
      <span>Stattdessen eintippen</span><span>→</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:17px 0;font-size:16px;font-weight:600;color:var(--ac)">
      <span>Rücksendung anlegen</span><span>→</span>
    </div>
    <div style="font-size:14px;color:var(--sub);margin-top:8px">Bei mehreren möglichen Diensten entscheidest du.</div>
  </div>
  <div style="position:absolute;bottom:28px;left:12px;width:366px;height:60px;display:grid;grid-template-columns:80px 76px 54px 104px 52px;align-items:center;text-align:center;background:var(--ink);color:var(--onac);border-radius:var(--radius);font:600 15px/1 var(--font-head)">
    <span>Sendungen</span><span>Abholen</span><b style="background:var(--ac2);color:var(--ink);font:600 35px/50px var(--font-head);border-radius:var(--radius)">×</b><span>Rücksendungen</span><span>Ich</span>
  </div>
</div>
```

## 3. Empfehlung je Bildschirm

### Bewertungsgrundlage

Der Auftrag nennt die Gewichtung A–F, **aber nicht die Bedeutung der sechs Kriterien**. Diese fehlt auch im gelieferten Soll. Ich erfinde keine vermeintlich offizielle Bewertungsmatrix. Für eine dennoch entscheidungsfähige Gegenüberstellung verwende ich folgende ausdrücklich vorläufige Definition:

| Kriterium | Gewicht | Meine Arbeitsdefinition |
|---|---:|---|
| A | 25 % | Aufgabenerfüllung: Wie schnell gelingt der wichtigste Nutzungsvorgang? |
| B | 20 % | Informationshierarchie und Lesbarkeit, insbesondere draußen |
| C | 15 % | Eigenständigkeit gegenüber den Vergleichsbildern und Wiedererkennbarkeit |
| D | 10 % | Erreichbarkeit, Einhandbedienung und Zahl der Bedienschritte |
| E | 20 % | Fehlervermeidung, Vertrauen, ehrliche Zustände und Produktversprechen |
| F | 10 % | Robustheit bei Übersetzungen, technischer Umsetzung und Sonderfällen |

**Bewertung:** Geschätzte Entwurfsqualität auf einer Skala von 0 bis 10. Keine Nutzertests, keine gemessenen Konversionsraten. Die gewichteten Gesamtwerte sind aus diesen Einschätzungen berechnet.

| Bildschirm | Variante | A | B | C | D | E | F | Gewichtet / 10 |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 1 Start | **a** | 9 | 9 | 9 | 8 | 9 | 8 | **8,80** |
| | b | 8 | 8 | 9 | 8 | 8 | 7 | 8,05 |
| 2 Hinzufügen | **a** | 9 | 9 | 8 | 9 | 9 | 9 | **8,85** |
| | b | 9 | 8 | 9 | 8 | 9 | 7 | 8,50 |
| 3 Detail | **a** | 9 | 9 | 8 | 9 | 9 | 9 | **8,85** |
| | b | 8 | 8 | 9 | 9 | 8 | 7 | 8,15 |
| 4 Abholen | **a** | 10 | 10 | 9 | 9 | 9 | 8 | **9,35** |
| | b | 9 | 8 | 9 | 8 | 9 | 8 | 8,60 |
| 5 Rücksendungen | **a** | 10 | 9 | 9 | 8 | 9 | 8 | **9,05** |
| | b | 9 | 8 | 9 | 8 | 8 | 7 | 8,30 |
| 6 Ich | a | 8 | 9 | 9 | 8 | 9 | 8 | 8,55 |
| | **b** | 9 | 9 | 8 | 9 | 9 | 8 | **8,75** |
| 7 Einstieg | **a** | 10 | 9 | 9 | 9 | 10 | 9 | **9,45** |
| | b | 7 | 8 | 8 | 8 | 9 | 7 | 7,85 |
| 8 Menü / Plus | **a** | 9 | 9 | 9 | 9 | 10 | 9 | **9,20** |
| | b | 9 | 8 | 9 | 9 | 8 | 7 | 8,40 |

### Einzelentscheidungen nach A–F

#### 1. Start — **a: Heute zuerst**

| Kriterium | Begründung |
|---|---|
| A | Die wichtigste Aufgabe ist unmittelbar ausführbar. Der Nutzer muss kein Kalenderdatum interpretieren. |
| B | Eine große Frist schlägt fünf vergleichsweise kleine Datumsfelder. |
| C | Schnittfahne und Doppelspur sind bereits im ersten Blick erkennbar. |
| D | Der Abholcode ist direkt erreichbar; das Plus bleibt unten. |
| E | Tatsächlicher Stand, erwarteter Termin und selbst notierte Erstattung sind voneinander getrennt. |
| F | Eine priorisierte Liste funktioniert auch bei unbekannten Lieferdaten, langen Namen und vielen Sendungen. |

**Bedingung:** Die große Schnittfahne darf nicht zum festen Werbeplatz für irgendeine beliebige Sendung werden. Ohne dringende Aufgabe muss die Liste nach oben rücken. Bei zehn gleich wichtigen Vorgängen braucht es eine kompakte Variante.

#### 2. Hinzufügen — **a: Nummernbeleg**

| Kriterium | Begründung |
|---|---|
| A | Die eingefügte Nummer ist sofort speicherbar, ohne Namen oder Termin eintragen zu müssen. |
| B | Nummer und Dienst stehen in einem gemeinsamen Prüfbereich. |
| C | Der Belegcharakter ist eigenständig, auch wenn 2-b visuell auffälliger ist. |
| D | Ein einziger großer Speicherknopf unten; kein zweites „Speichern“ oben. |
| E | Erkennung wird nicht mit einer erfolgreichen Statusabfrage verwechselt. |
| F | Derselbe Beleg funktioniert nach Scan, Einfügen und manueller Eingabe. |

**Bedingung:** Nummern müssen in ihrer tatsächlichen Zeichenfolge erhalten bleiben. Die sichtbaren Abstände sind reine Lesehilfen. Lange alphanumerische Nummern dürfen weder beschnitten noch automatisch in ein vermeintliches Standardformat gezwungen werden.

#### 3. Detail — **a: Laufzettel**

| Kriterium | Begründung |
|---|---|
| A | Der Nutzer sieht zuerst den Stand und kann ihn unmittelbar ändern. |
| B | Die Zeitspalte ermöglicht schnelles Überfliegen, ohne für jedes Ereignis einen ganzen Satz lesen zu müssen. |
| C | Keine dekorative Landkarte, kein übliches Statuskärtchen. |
| D | Der externe Paketdienst ist am unteren Bildschirmrand erreichbar. |
| E | Quelle und Zeitpunkt des aktuellen Standes sind prominent. |
| F | Das Protokoll bleibt auch vollständig ohne Ortsangaben nutzbar. |

**Warum nicht b?** Die ortsweise Gruppierung ist attraktiv, setzt aber Daten voraus, die nicht jeder Dienst zuverlässig liefert. Man sollte die Informationsarchitektur nicht von der Qualität fremder Ortsdaten abhängig machen.

#### 4. Abholen — **a: Vorzeigeschein**

| Kriterium | Begründung |
|---|---|
| A | Der wichtigste Vorgang lautet: iPhone zeigen, Code lesen lassen, Paket erhalten. |
| B | Die größte einzelne Information aller Entwürfe ist ausgerechnet die, die am Schalter lesbar sein muss. Das ist richtig. |
| C | Ein eigenständiger Vorzeigeschein statt eines zweckentfremdeten Sendungsdetails. |
| D | Vorzeigen erfordert keinen zusätzlichen Weg durch Unterseiten. |
| E | Codeherkunft, Frist und Erinnerung sind getrennt sichtbar. |
| F | Die Gestaltung trägt kurze Zahlencodes sehr gut, benötigt aber weitere Zustände für andere Codeformate. |

**Bedingung:** 4-b ist der richtige Sonderzustand bei mehreren gleichzeitig abholbereiten Sendungen. Ich würde seine Ortsauswahl übernehmen, aber nicht grundsätzlich jedem Nutzer eine Mehrfachliste vor den Abholcode setzen.

#### 5. Rücksendungen — **a: Offene Rechnung**

| Kriterium | Begründung |
|---|---|
| A | Die beiden entscheidenden Fragen werden getrennt beantwortet: Was muss ich noch abschicken? Wo fehlt Geld? |
| B | Die Summe ist sofort sichtbar, die Einzelbeträge sind nachvollziehbar. |
| C | Die Oberfläche gehört eher zu einem persönlichen Forderungsbuch als zu einer kopierten Tracking-App. |
| D | „Abgeschickt“ und „Erhalten“ sind am jeweiligen Vorgang erreichbar. |
| E | Noch nicht versandte Ware fließt nicht automatisch in die Summe erwarteter Erstattungen ein. |
| F | Die getrennten Abschnitte verkraften unbekannte Beträge und fehlende Erstattungstermine besser als ein reiner Kalender. |

**Das ist der wichtigste potenziell kostenpflichtige Bildschirm der App.** Der Vorzug ist nicht eine zusätzliche Sendungsliste, sondern die Kontrolle über ausstehendes Geld.

Die Beispielrechnung stimmt:

| Vorgang | In offener Erstattung enthalten |
|---|---:|
| Parka, abgeschickt | 59,90 € |
| Gürtel, abgeschickt | 25,00 € |
| Jeans, noch nicht abgeschickt | — |
| **Noch offen** | **84,90 €** |

Vor der Umsetzung zusätzlich klären: Teilerstattungen, abweichender Erstattungsbetrag, unterschiedliche Währungen und bereits erhaltene Teilbeträge. Sie sind keine gestalterischen Nebensachen, sondern betreffen die Richtigkeit des wichtigsten Plus-Merkmals.

#### 6. Ich — **b: Erinnerungswerkstatt**

| Kriterium | Begründung |
|---|---|
| A | Der Nutzer kann etwas Wichtiges unmittelbar einstellen, statt zunächst durch ein Verzeichnis zu navigieren. |
| B | Vier klar benannte Erinnerungsarten sind leichter erfassbar als mehrere verschachtelte Einstellungsseiten. |
| C | Die Seite ist ein Werkzeug, keine übliche Profil- oder Werbeseite. |
| D | Erinnerungszeiten lassen sich direkt ansteuern. |
| E | Der Unterschied zwischen einer App-Einstellung und der tatsächlich erteilten iOS-Berechtigung wird sichtbar. |
| F | Weitere Verwaltungspunkte können unterhalb ergänzt werden, ohne den Kern umzubauen. |

**Bedingung:** Den transparenten Datenbereich aus 6-a als Unterseite übernehmen. Ebenso muss die Verwaltung von Archiv, Wiederherstellung und Löschung erreichbar bleiben.

Der größere Fehler wäre, einen grünen Schalter als Beweis für eine garantierte zukünftige Zustellung der Erinnerung zu behandeln. Berechtigung, tatsächlich geplante Erinnerung und ausgelieferte Mitteilung sind unterschiedliche Zustände.

#### 7. Einstieg — **a: Erst benutzen**

| Kriterium | Begründung |
|---|---|
| A | Der Nutzer kann die App für ihren eigentlichen Zweck starten. |
| B | Konkrete Anwendungsbeispiele sind verständlicher als generische Premium-Vorteile. |
| C | Die Gestaltung zeigt das Produkt statt einer austauschbaren Paketillustration. |
| D | Der Gratisweg ist die Hauptaktion und kein verstecktes Schließen-Symbol. |
| E | Die App verlangt keine Kaufentscheidung, bevor sie ihren Nutzen beweist. |
| F | Der Einstieg ist weniger abhängig von StoreKit-Verfügbarkeit, Testberechtigung und landesspezifischen Preisangaben. |

**Klare Entscheidung:** 7-a ist der Einstieg. 7-b ist die spätere Bezahlseite. Ich würde nicht dieselbe Oberfläche für beide Situationen erzwingen.

Der vorgeschlagene Preis von 9,99 € im Jahr ist eine **testbare Hypothese**, keine bestätigte Marktchance. Insbesondere solange automatische Statusabfragen fehlen, halte ich es für verfrüht, einen starken Abo-Abschluss unmittelbar nach dem ersten Start zu erwarten. Dafür liegt kein belastbarer Beleg vor.

#### 8. Menü / Plus — **a: Aktionsauszug**

| Kriterium | Begründung |
|---|---|
| A | Scannen, Einfügen und Rücksendung sind unmittelbar erreichbar. |
| B | Die bestehende Navigation bleibt sichtbar; die geöffnete Aktionsfläche hat einen eindeutigen Ursprung. |
| C | Die schwebende Fünferleiste mit angeschlossenem Auszug ist strukturell deutlich vom Vergleich entfernt. |
| D | Alle Hauptaktionen liegen im unteren Bildschirmbereich. |
| E | Die Kamera wird nicht ungefragt bei jedem Hinzufügen aktiviert. |
| F | Neue Erfassungsarten lassen sich ergänzen, ohne den gesamten Bildschirm neu aufzubauen. |

**Widerspruch zum Vorschlag `straightToScan`:** Eine Versandnummer aus einer E-Mail befindet sich oft bereits auf demselben iPhone. Ein Scanner ist dann gerade nicht die bequemste Erfassungsart. Ob Scannen oder Einfügen überwiegt, muss gemessen werden. Bis dahin ist ein gleichwertig erreichbarer Einstieg vernünftiger.

### Abschließende Aufbauprüfung

Bewertung anhand der gelieferten Graustufen-Nachzeichnungen, nicht anhand einer ungeprüften aktuellen Originalversion von pkge.

**H** = Hauptelement, **O** = Anordnung, **D** = Diagramm- beziehungsweise Verlaufsdarstellung, **K** = Lage/Form der Hauptknöpfe, **G** = Gruppierung, **T** = Bildschirm-Aufteilung. Bei nicht vorhandenen Diagrammen wird D nicht als Unterschied angerechnet.

| Bildschirm | Variante a: abweichende Punkte | Anzahl | Variante b: abweichende Punkte | Anzahl |
|---|---|---:|---|---:|
| 1 Start | H, O, K, G, T | 5 | H, O, K, G, T | 5 |
| 2 Hinzufügen | H, O, K, G, T | 5 | H, O, K, G, T | 5 |
| 3 Detail | H, O, D, K, G, T | 6 | H, O, D, K, G, T | 6 |
| 4 Abholen | H, O, K, G, T | 5 | H, O, K, G, T | 5 |
| 5 Rücksendungen | H, O, K, G, T | 5 | H, O, K, G, T | 5 |
| 6 Ich | H, O, K, G, T | 5 | H, O, K, G, T | 5 |
| 7 Einstieg | H, O, K, G, T | 5 | H, O, K, G, T | 5 |
| 8 Menü / Plus | H, O, K, G, T | 5 | H, O, K, G, T | 5 |

**Meine Bauauswahl: 1-a · 2-a · 3-a · 4-a · 5-a · 6-b · 7-a · 8-a.**

Die Auswahl liegt bewusst nicht bei den jeweils spektakulärsten Entwürfen. Das Produkt soll seine Eigenständigkeit durch die Kombination aus **Tagesfahrplan, Vorzeigeschein und offener Rechnung** gewinnen. Eine weitere optisch hübsche Sendungsliste allein wäre kein ausreichender Grund, dauerhaft für Paketlotse zu bezahlen.
