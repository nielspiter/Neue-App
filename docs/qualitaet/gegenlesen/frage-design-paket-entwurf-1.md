# Gegenlesen: frage-design-paket-entwurf-1

Stand: 2026-12-14 18:09 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-paket-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-paket-soll.md docs/qualitaet/gegenlesen/eingabe/design-paket/m-1-start.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-2-add.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-3-detail.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-4-pickup.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-5-returns.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-6-profile.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-7-welcome.jpg docs/qualitaet/gegenlesen/eingabe/design-paket/m-8-menu.jpg · geschätzte Kosten: 0.98 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

# 1. Eigener Grundstil: „Taktzettel“

**Inspiration:** Die typografische Ordnung eines gedruckten Fahrplans trifft auf die Randregister eines persönlichen Terminkalenders – entscheidend ist nicht, wie viele Pakete unterwegs sind, sondern was als Nächstes zu tun ist.

**Schriftpaar:** IBM Plex Sans für Lesetext und Bedienung, Barlow Condensed für Überschriften, Tageszahlen, Beträge und Abholcodes. Beide sind Google Fonts; für die App würde ich sie lokal einbinden.

Ich würde den im Soll genannten Stil „Briefmarke“ bewusst **nicht** weiterentwickeln. Insbesondere verzichte ich auf Zackenrand, Abrisskante und Briefmarkenästhetik. Sonst wäre das hier keine unabhängige gestalterische Alternative.

```css
:root {
  --bg: #F4F2F8;
  --card: #FFFFFF;
  --ink: #211A30;
  --sub: #595267;
  --line: #CBC5D5;
  --hair: 1px solid var(--line);
  --ac: #5725A5;
  --onac: #FFFFFF;
  --ac2: #D9C3FF;
  --warn: #922451;
  --ok: #17604F;
  --tint: #E9E0FA;
  --radius: 5px;
  --rule: 5px double var(--ac);
  --font: "IBM Plex Sans", sans-serif;
  --font-head: "Barlow Condensed", "Arial Narrow", sans-serif;
  --font-num: "Barlow Condensed", "Arial Narrow", sans-serif;
}
```

### Gestalterische Handschrift

| Element | Festlegung | Zweck |
|---|---|---|
| Tagesstempel | Große schmale Tageszahl neben Monat und Wochentag | Wiedererkennung; Orientierung im heutigen Tag |
| Randregister | Senkrechte, ausgeschriebene Tätigkeiten am linken Satzrand | Unterscheidung von Zustellung, Abholung und Erstattung ohne Symbolsammlung |
| Doppelregel | Zwei schmale violette Linien an entscheidenden inhaltlichen Übergängen | Wiederkehrendes typografisches Markenzeichen |
| Schriftstufen | 54–76 px für Schlüsseldaten, 30–42 px für Titel, 17–21 px für Inhalte, 14–16 px für Kontext | Blickführung |
| Farbe | Aubergine, kräftiges Violett, kühles Papierweiß | Abstand zu den Paketdienstfarben |
| Flächen | Durchgehende Satzspalten und offene Tabellen; gefüllte Flächen nur mit funktionalem Grund | Keine austauschbare Karten-App |
| Navigation | Kompakte, schwebende Satzleiste mit deutlich erkennbarem mittlerem Plus | Kurzer Daumenweg |

**Kennzeichnung des Wissensstands für alle nachfolgenden Entwürfe:**

- **[Sicher]** Die acht gelieferten Nachzeichnungen und die Anforderungen des Soll-Konzepts sind meine Vergleichsgrundlage. Die Unterschiede beziehen sich auf diese Nachzeichnungen, nicht auf eine selbst geprüfte aktuelle pkge-Version.
- **[Gedächtnis]** Die beiden Schriftfamilien sind über Google Fonts erhältlich. Die Eignung für sämtliche benötigten Schriftzeichen muss anhand der acht tatsächlich vorgesehenen Sprachen geprüft werden.
- **[Entwurf]** Namen, Sendungsnummern, Beträge, Codes, Orte und Ereignisse sind zusammenhängende Beispieldaten, keine echten Tracking-Auskünfte. Auch der dargestellte automatische Status ist ein Zielzustand nach P8.
- **[Schätzung]** Die Gebrauchstauglichkeit und die Bewertungen unter Punkt 3 sind Expertenurteile, keine Testergebnisse. Die HTML-Entwürfe sind statisch; ich habe sie nicht auf einem iPhone gerendert oder vermessen.

**Zum Rendern:** Die CSS-Variablen und beide Schriftfamilien einmal im umgebenden Dokument bereitstellen (IBM Plex Sans 400/500/600/700, Barlow Condensed 500/600/700). Die einzelnen Blöcke benötigen keine weiteren Klassenregeln. Der obere Systembereich und der untere Gestenbereich bleiben frei.

# 2. Sechzehn Bildschirmvarianten

### 1-a Tagesregister: Statt Suchfeld, gleichförmiger Paketliste und Werbefläche bestimmen Tagesstempel, senkrechte Tätigkeitsregister und eine nach Handlungsbedarf gegliederte Zeitungsspalte den Start.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 20px 0">
    <div style="display:flex;align-items:center;gap:12px">
      <div style="font:700 76px/.9 var(--font-num);color:var(--ac)">14</div>
      <div style="font:600 20px/1.1 var(--font-head);letter-spacing:1px">MONTAG<br>DEZEMBER</div>
      <div style="margin-left:auto;text-align:right;color:var(--ac);font-size:15px;font-weight:600">Archiv<br><span style="color:var(--sub);font-weight:400">Suchen</span></div>
    </div>
    <div style="border-top:var(--rule);margin-top:17px;padding-top:12px">
      <div style="font:700 35px/1.06 var(--font-head)">Das steht heute an.</div>
      <div style="font-size:15px;color:var(--sub);margin-top:6px">3 Sendungen · 2 offene Erstattungen</div>
    </div>
    <div style="display:grid;grid-template-columns:32px 1fr;margin-top:21px">
      <div style="writing-mode:vertical-rl;transform:rotate(180deg);text-align:center;background:var(--ac);color:var(--onac);font:600 16px var(--font-head);letter-spacing:1.5px;padding:6px">ANKUNFT</div>
      <div style="padding:12px 0 15px 14px;border-top:var(--hair)">
        <div style="display:flex;justify-content:space-between;align-items:baseline"><b style="font-size:21px">Sneaker</b><b style="color:var(--ac);font-size:16px">Heute erwartet</b></div>
        <div style="font-size:16px;margin-top:5px">DHL · In Zustellung</div>
        <div style="font-size:14px;color:var(--sub);margin-top:5px">Laut DHL, Stand 08:14 Uhr</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:32px 1fr;margin-top:12px">
      <div style="writing-mode:vertical-rl;transform:rotate(180deg);text-align:center;background:var(--ink);color:var(--card);font:600 16px var(--font-head);letter-spacing:1.5px;padding:6px">ABHOLEN</div>
      <div style="padding:12px 0 13px 14px;border-top:var(--hair)">
        <div style="display:flex;justify-content:space-between;align-items:baseline"><b style="font-size:21px">Kopfhörer</b><b style="color:var(--warn);font-size:16px">Bis morgen</b></div>
        <div style="font-size:16px;margin-top:5px">Paketshop · Kiosk am Park</div>
        <div style="font-size:16px;color:var(--ac);font-weight:600;margin-top:10px">Abholcode zeigen →</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:32px 1fr;margin-top:12px">
      <div style="writing-mode:vertical-rl;transform:rotate(180deg);text-align:center;background:var(--tint);color:var(--ac);font:600 16px var(--font-head);letter-spacing:1px;padding:6px">PRÜFEN</div>
      <div style="padding:10px 0 12px 14px;border-top:var(--hair)">
        <div style="display:flex;justify-content:space-between;align-items:baseline"><b style="font-size:21px">Erstattungen</b><b style="font:700 30px var(--font-num)">84,90 €</b></div>
        <div style="font-size:16px;margin-top:3px">Mantel · 64,90 € heute erwartet</div>
        <div style="font-size:14px;color:var(--sub);margin-top:5px">Außerdem offen: Buch · 20,00 €</div>
      </div>
    </div>
    <div style="margin-top:24px;border-top:var(--rule);padding-top:11px">
      <div style="color:var(--sub);font:600 16px var(--font-head);letter-spacing:1px">NOCH OHNE TERMIN</div>
      <div style="display:flex;justify-content:space-between;margin-top:9px;font-size:17px"><b>Kaffeemühle</b><span>GLS · Unterwegs</span></div>
    </div>
  </div>
  <div style="position:absolute;bottom:30px;left:10px;right:10px;height:64px;background:var(--ink);color:var(--card);border-radius:var(--radius);display:grid;grid-template-columns:86px 68px 48px 116px 44px;justify-content:center;align-items:center;text-align:center;font:600 16px var(--font-head)">
    <span style="color:var(--ac2)">Sendungen</span><span>Abholen</span><span style="background:var(--ac2);color:var(--ink);border-radius:var(--radius);font:600 35px/48px var(--font-head)">＋</span><span>Rücksendungen</span><span>Ich</span>
  </div>
</div>
```

### 1-b Terminspalte: Anstelle der Paketliste stehen ein zweispaltiger Terminsatz mit dominanten Datumszahlen, ein separates Geldregister und ein eigener Bereich für undatierte Sendungen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 39px var(--font-head)">Sendungen</b>
      <span style="font-size:15px;color:var(--ac);font-weight:600">Suchen · Archiv</span>
    </div>
    <div style="border-top:var(--rule);margin-top:12px;display:grid;grid-template-columns:78px 1fr">
      <div style="padding-top:15px;color:var(--ac)">
        <div style="font:700 62px/.95 var(--font-num)">14</div>
        <div style="font:600 17px var(--font-head)">MO · DEZ</div>
      </div>
      <div style="padding:16px 0 17px 14px;border-left:var(--hair)">
        <div style="font:600 17px var(--font-head);color:var(--ac);letter-spacing:1px">HEUTE ERWARTET</div>
        <div style="font-size:23px;font-weight:700;margin-top:5px">Sneaker</div>
        <div style="font-size:16px;margin-top:5px">DHL · In Zustellung</div>
        <div style="margin-top:15px;padding-top:12px;border-top:var(--hair);font-size:17px"><b>Mantel · 64,90 €</b></div>
        <div style="color:var(--sub);font-size:15px;margin-top:4px">Erstattung laut eigener Angabe</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:78px 1fr;border-top:var(--hair)">
      <div style="padding-top:15px">
        <div style="font:700 55px/.95 var(--font-num)">15</div>
        <div style="font:600 17px var(--font-head)">DI · DEZ</div>
      </div>
      <div style="padding:15px 0 18px 14px;border-left:var(--hair)">
        <div style="color:var(--warn);font:600 17px var(--font-head);letter-spacing:1px">LETZTER ABHOLTAG</div>
        <div style="font-size:21px;font-weight:700;margin-top:5px">Kopfhörer</div>
        <div style="font-size:16px;margin-top:5px">Kiosk am Park</div>
        <div style="font-size:16px;color:var(--ac);font-weight:600;margin-top:9px">Code öffnen →</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:78px 1fr;border-top:var(--hair)">
      <div style="padding-top:13px">
        <div style="font:700 45px/1 var(--font-num)">18</div>
        <div style="font:600 16px var(--font-head)">FR · DEZ</div>
      </div>
      <div style="padding:15px 0 15px 14px;border-left:var(--hair)">
        <b style="font-size:18px">Buch · 20,00 €</b>
        <div style="color:var(--sub);font-size:15px;margin-top:5px">Erstattung erwartet</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:28px 1fr;margin-top:18px;background:var(--tint)">
      <div style="writing-mode:vertical-rl;transform:rotate(180deg);padding:7px;text-align:center;color:var(--ac);font:600 14px var(--font-head)">GELD</div>
      <div style="display:flex;justify-content:space-between;align-items:center;padding:10px 13px 10px 5px">
        <span style="font-size:16px;font-weight:600">Noch offen</span><b style="font:700 32px var(--font-num);color:var(--ac)">84,90 €</b>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;padding-top:15px;font-size:16px"><span>Kaffeemühle · GLS</span><span style="color:var(--sub)">Ohne Termin</span></div>
  </div>
  <div style="position:absolute;bottom:30px;left:10px;right:10px;height:64px;background:var(--ink);color:var(--card);border-radius:var(--radius);display:grid;grid-template-columns:86px 68px 48px 116px 44px;justify-content:center;align-items:center;text-align:center;font:600 16px var(--font-head)">
    <span style="color:var(--ac2)">Sendungen</span><span>Abholen</span><span style="background:var(--ac2);color:var(--ink);border-radius:var(--radius);font:600 35px/48px var(--font-head)">＋</span><span>Rücksendungen</span><span>Ich</span>
  </div>
</div>
```

### 2-a Nummernprüfung: Statt eines vollständigen Eingabeformulars mit Tastatur, Premium-Schalter und doppelter Speicheraktion zeigt eine Prüfseite die übernommene Nummer, den erkannten Dienst und genau eine abschließende Hauptaktion.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <span style="font-size:16px;color:var(--ac);font-weight:600">Abbrechen</span>
      <span style="font:600 16px var(--font-head);letter-spacing:1px;color:var(--sub)">NEUE SENDUNG</span>
    </div>
    <div style="font:700 43px/1.03 var(--font-head);margin-top:34px">Stimmt der<br>Paketdienst?</div>
    <div style="margin-top:25px;border-top:var(--rule);padding-top:13px">
      <div style="display:flex;justify-content:space-between;font-size:15px;color:var(--sub)">
        <span>Aus Zwischenablage</span><span style="color:var(--ac);font-weight:600">Ändern</span>
      </div>
      <div style="font:600 33px/1.25 var(--font-num);letter-spacing:1px;margin-top:8px;overflow-wrap:anywhere">00340434161234567890</div>
    </div>
    <div style="background:var(--tint);padding:20px 16px;margin-top:22px;display:grid;grid-template-columns:1fr auto;align-items:center">
      <div>
        <div style="color:var(--ok);font-size:15px;font-weight:600">Am Nummernmuster erkannt</div>
        <div style="font:700 46px/1 var(--font-head);margin-top:5px">DHL</div>
      </div>
      <div style="font-size:16px;color:var(--ac);font-weight:600">Ändern →</div>
    </div>
    <div style="margin-top:28px;border-top:var(--hair);padding:17px 0;display:flex;justify-content:space-between">
      <span style="font-size:17px;font-weight:600">Name hinzufügen</span>
      <span style="color:var(--sub);font-size:16px">Optional</span>
    </div>
    <div style="border-top:var(--hair);border-bottom:var(--hair);padding:17px 0;display:flex;justify-content:space-between">
      <span style="font-size:17px;font-weight:600">Erinnerung</span>
      <span style="color:var(--ac);font-size:16px">Später</span>
    </div>
    <div style="font-size:15px;line-height:1.45;color:var(--sub);margin-top:23px">Die Erkennung erfolgt auf diesem iPhone. Für die Statusabfrage werden nur Nummer und Paketdienst übermittelt.</div>
  </div>
  <div style="position:absolute;bottom:40px;left:22px;right:22px">
    <div style="display:flex;justify-content:space-between;font-weight:600;color:var(--ac);font-size:16px;padding:14px 2px">Erneut scannen<span>Andere Nummer</span></div>
    <div style="background:var(--ac);color:var(--onac);border-radius:var(--radius);text-align:center;padding:17px;font-size:19px;font-weight:600">Sendung speichern</div>
  </div>
</div>
```

### 2-b Dienstentscheid: Statt stiller automatischer Zuordnung und eines langen Formulars strukturiert eine nummernbezogene Entscheidungstabelle die Auswahl bei mehreren möglichen Diensten.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--card);padding:54px 22px 25px">
    <div style="display:flex;justify-content:space-between;font-size:16px;color:var(--ac2)">
      <span>Abbrechen</span><span>Neu scannen</span>
    </div>
    <div style="font:600 16px var(--font-head);letter-spacing:1.5px;margin-top:31px;color:var(--ac2)">GESCANNTE NUMMER</div>
    <div style="font:700 43px/1.15 var(--font-num);letter-spacing:2px;margin-top:7px">123456789012</div>
    <div style="margin-top:12px;font-size:15px">Nummer bearbeiten →</div>
  </div>
  <div style="padding:26px 22px 0">
    <div style="font:700 35px/1.05 var(--font-head)">Wer befördert<br>das Paket?</div>
    <div style="color:var(--sub);font-size:16px;line-height:1.4;margin-top:12px">Das Nummernmuster ist nicht eindeutig. Bitte mit der Versandmail vergleichen.</div>
    <div style="border-top:var(--rule);margin-top:23px">
      <div style="display:grid;grid-template-columns:42px 1fr auto;align-items:center;padding:16px 0;border-bottom:var(--hair)">
        <span style="font:600 23px var(--font-num);color:var(--sub)">01</span>
        <b style="font-size:20px">DHL</b>
        <span style="font-size:16px;color:var(--ac);font-weight:600">Auswählen</span>
      </div>
      <div style="display:grid;grid-template-columns:42px 1fr auto;align-items:center;padding:16px 0;border-bottom:var(--hair)">
        <span style="font:600 23px var(--font-num);color:var(--sub)">02</span>
        <b style="font-size:20px">FedEx</b>
        <span style="font-size:16px;color:var(--ac);font-weight:600">Auswählen</span>
      </div>
      <div style="display:grid;grid-template-columns:42px 1fr auto;align-items:center;padding:16px 0;border-bottom:var(--hair)">
        <span style="font:600 23px var(--font-num);color:var(--sub)">03</span>
        <span style="font-size:17px;font-weight:600">Anderer Paketdienst</span>
        <span style="font-size:17px;color:var(--ac)">→</span>
      </div>
    </div>
    <div style="margin-top:20px;color:var(--ac);font-size:16px;font-weight:600">Name ergänzen · optional</div>
  </div>
  <div style="position:absolute;bottom:40px;left:22px;right:22px">
    <div style="font-size:15px;color:var(--sub);margin-bottom:12px">Noch kein Paketdienst gewählt.</div>
    <div style="background:var(--line);color:var(--sub);border-radius:var(--radius);padding:17px;text-align:center;font-size:19px;font-weight:600">Sendung speichern</div>
  </div>
</div>
```

**Widerspruch zu P2:** Drei Tipps sind für den eindeutigen Normalfall erreichbar: Plus → Scannen/Einfügen → Speichern. Bei einem mehrdeutigen Muster ist eine zusätzliche bewusste Auswahl sinnvoll und möglicherweise erforderlich. Ich würde niemals den Sperrfehler aus dem Freigabetest riskieren, um eine pauschale Drei-Tipps-Behauptung zu retten. Die konkreten Nummernmuster im Entwurf sind illustrative Testdaten, keine validierte Erkennungslogik.

### 3-a Laufzettel: Statt Statuskarte, Kartenplatzhalter und vertikaler Punktlinie führt ein typografisches Ereignisprotokoll mit eigenen Zeitspalten und einer festen Bearbeitungsleiste durch die Sendung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 20px 0">
    <div style="display:flex;justify-content:space-between;color:var(--ac);font-size:16px;font-weight:600">
      <span>← Sendungen</span><span>Bearbeiten</span>
    </div>
    <div style="font:700 42px/1 var(--font-head);margin-top:24px">Sneaker</div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:9px">
      <span style="font:600 20px var(--font-num);letter-spacing:.5px">DHL · 00340434161234567890</span>
      <span style="color:var(--ac);font-size:14px">Kopieren</span>
    </div>
    <div style="margin-top:24px;border-top:var(--rule);padding-top:15px">
      <div style="font:700 35px/1.1 var(--font-head);color:var(--ac)">In Zustellung</div>
      <div style="font-size:17px;margin-top:6px">Heute erwartet · laut DHL</div>
      <div style="font-size:14px;color:var(--sub);margin-top:5px">Letzte Abfrage heute um 09:32 Uhr</div>
    </div>
    <div style="background:var(--tint);padding:14px 13px;font-size:16px;font-weight:600;color:var(--ac);margin-top:18px;display:flex;justify-content:space-between">
      <span>Beim Paketdienst ansehen</span><span>↗</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:24px">
      <b style="font:700 26px var(--font-head)">Verlauf</b><span style="color:var(--sub);font-size:14px">Neueste zuerst</span>
    </div>
    <div style="border-top:var(--hair);margin-top:9px">
      <div style="display:grid;grid-template-columns:85px 1fr;padding:12px 0;border-bottom:var(--hair)">
        <div style="font:700 23px var(--font-num);color:var(--ac)">08:14</div>
        <div style="font-size:16px"><b>In Zustellung</b><div style="color:var(--sub);font-size:14px;margin-top:3px">Heute · Köln</div></div>
      </div>
      <div style="display:grid;grid-template-columns:85px 1fr;padding:12px 0;border-bottom:var(--hair)">
        <div style="font:600 23px var(--font-num)">05:02</div>
        <div style="font-size:16px"><b>Im Zustellzentrum</b><div style="color:var(--sub);font-size:14px;margin-top:3px">Heute · Köln</div></div>
      </div>
      <div style="display:grid;grid-template-columns:85px 1fr;padding:12px 0;border-bottom:var(--hair)">
        <div style="font:600 23px var(--font-num)">22:40</div>
        <div style="font-size:16px"><b>Im Paketzentrum</b><div style="color:var(--sub);font-size:14px;margin-top:3px">13. Dez. · Hagen</div></div>
      </div>
      <div style="display:grid;grid-template-columns:85px 1fr;padding:12px 0">
        <div style="font:600 23px var(--font-num)">16:31</div>
        <div style="font-size:16px"><b>Elektronisch angekündigt</b><div style="color:var(--sub);font-size:14px;margin-top:3px">12. Dez. · DHL</div></div>
      </div>
    </div>
  </div>
  <div style="position:absolute;bottom:39px;left:20px;right:20px;display:grid;grid-template-columns:1fr 112px;gap:10px">
    <div style="background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:16px 5px;text-align:center;font-size:17px;font-weight:600">Stand eintragen</div>
    <div style="background:var(--tint);color:var(--ac);border-radius:var(--radius);padding:16px 5px;text-align:center;font-size:17px;font-weight:600">Erinnern</div>
  </div>
</div>
```

### 3-b Stationssatz: Anstelle einer Kartenfläche und eines einzigen senkrechten Verlaufs verbinden ein horizontaler Ortsvergleich, ein nach Tagen gruppiertes Logbuch und eine direkt sichtbare manuelle Statusaktion die Informationen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 20px 0">
    <div style="display:flex;justify-content:space-between;color:var(--ac);font-weight:600;font-size:16px"><span>← Zur Liste</span><span>Mehr</span></div>
    <div style="font-size:17px;font-weight:600;margin-top:24px">Sneaker · DHL</div>
    <div style="font:700 43px/1.05 var(--font-head);margin-top:5px">Heute erwartet.</div>
    <div style="font-size:16px;color:var(--sub);margin-top:6px">In Zustellung seit 08:14 Uhr · laut DHL</div>
    <div style="background:var(--ink);color:var(--card);padding:18px 16px;margin-top:22px">
      <div style="font:600 16px var(--font-head);letter-spacing:1px;color:var(--ac2)">LETZTE GEMELDETE ORTE</div>
      <div style="display:grid;grid-template-columns:1fr 45px 1fr;align-items:center;margin-top:15px">
        <div><b style="font:700 33px var(--font-head)">Hagen</b><div style="font-size:14px;margin-top:4px">13.12. · 22:40</div></div>
        <span style="font-size:30px;color:var(--ac2)">→</span>
        <div><b style="font:700 33px var(--font-head);color:var(--ac2)">Köln</b><div style="font-size:14px;margin-top:4px">14.12. · 08:14</div></div>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:17px;color:var(--ac);font-size:16px;font-weight:600">
      <span>Beim Paketdienst ansehen ↗</span><span>Nummer</span>
    </div>
    <div style="margin-top:26px;border-top:var(--rule);display:grid;grid-template-columns:65px 1fr;padding-top:14px">
      <div style="font:700 29px var(--font-num)">14.12.</div>
      <div style="border-left:var(--hair);padding-left:13px">
        <div style="font-size:16px"><b>08:14</b> · In Zustellung</div>
        <div style="font-size:16px;margin-top:14px"><b>05:02</b> · Zustellzentrum Köln</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:65px 1fr;border-top:var(--hair);margin-top:17px;padding-top:13px">
      <div style="font:700 27px var(--font-num)">13.12.</div>
      <div style="border-left:var(--hair);padding:4px 0 4px 13px;font-size:16px"><b>22:40</b> · Paketzentrum Hagen</div>
    </div>
    <div style="display:grid;grid-template-columns:65px 1fr;border-top:var(--hair);margin-top:17px;padding-top:13px">
      <div style="font:700 27px var(--font-num)">12.12.</div>
      <div style="border-left:var(--hair);padding:4px 0 4px 13px;font-size:16px"><b>16:31</b> · Angekündigt</div>
    </div>
  </div>
  <div style="position:absolute;bottom:40px;left:20px;right:20px">
    <div style="font-size:15px;color:var(--sub);margin-bottom:10px">Eigene Angabe, nicht vom Paketdienst</div>
    <div style="background:var(--tint);color:var(--ac);padding:16px 14px;display:flex;justify-content:space-between;font-size:17px;font-weight:600;border-radius:var(--radius)">
      <span>Als zugestellt markieren</span><span>→</span>
    </div>
  </div>
</div>
```

### 4-a Vorzeigefläche: Statt einer gewöhnlichen Sendungsdetailseite stehen ein großformatiges Zahlenfeld, eine getrennte Ortsanschrift und eine eigenständige Friststeuerung im Mittelpunkt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 39px var(--font-head)">Abholen</b>
      <span style="color:var(--ac);font-size:16px;font-weight:600">Bearbeiten</span>
    </div>
    <div style="font-size:17px;margin-top:6px">Kopfhörer · Paketshop</div>
    <div style="margin-top:22px;background:var(--card);padding:18px 16px 17px;border-top:var(--rule)">
      <div style="display:flex;justify-content:space-between;color:var(--sub);font-size:15px">
        <span>Abholcode</span><span>Selbst eingetragen</span>
      </div>
      <div style="font:700 75px/1.15 var(--font-num);letter-spacing:3px;margin-top:10px;text-align:center">482 619</div>
      <div style="color:var(--ac);font-size:16px;font-weight:600;text-align:center;padding-top:13px;border-top:var(--hair);margin-top:12px">Im Vollbild zeigen</div>
    </div>
    <div style="display:grid;grid-template-columns:32px 1fr;margin-top:23px">
      <div style="writing-mode:vertical-rl;transform:rotate(180deg);background:var(--ink);color:var(--card);text-align:center;padding:7px;font:600 16px var(--font-head);letter-spacing:1px">ORT</div>
      <div style="padding:3px 0 5px 14px">
        <div style="font-size:22px;font-weight:700">Kiosk am Park</div>
        <div style="font-size:16px;margin-top:5px">Parkweg 8 · 50667 Köln</div>
        <div style="font-size:16px;color:var(--ac);font-weight:600;margin-top:9px">Route öffnen ↗</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:32px 1fr;margin-top:20px">
      <div style="writing-mode:vertical-rl;transform:rotate(180deg);background:var(--tint);color:var(--ac);text-align:center;padding:7px;font:600 16px var(--font-head);letter-spacing:1px">FRIST</div>
      <div style="padding:3px 0 5px 14px">
        <div style="font:700 30px var(--font-head);color:var(--warn)">Bis morgen, 15. Dez.</div>
        <div style="font-size:16px;margin-top:4px">Erinnerung heute um 17:00 Uhr</div>
        <div style="font-size:16px;color:var(--ac);font-weight:600;margin-top:8px">Erinnerung ändern</div>
      </div>
    </div>
    <div style="margin-top:22px;background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:16px;text-align:center;font-size:18px;font-weight:600">Als abgeholt markieren</div>
    <div style="font-size:14px;color:var(--sub);margin-top:10px;line-height:1.35">Falls verlangt: Ausweis oder Originalnachricht mitbringen.</div>
  </div>
  <div style="position:absolute;bottom:30px;left:10px;right:10px;height:64px;background:var(--ink);color:var(--card);border-radius:var(--radius);display:grid;grid-template-columns:86px 68px 48px 116px 44px;justify-content:center;align-items:center;text-align:center;font:600 16px var(--font-head)">
    <span>Sendungen</span><span style="color:var(--ac2)">Abholen</span><span style="background:var(--ac2);color:var(--ink);border-radius:var(--radius);font:600 35px/48px var(--font-head)">＋</span><span>Rücksendungen</span><span>Ich</span>
  </div>
</div>
```

### 4-b Abholrunde: Statt eines einzelnen Paketverlaufs organisiert eine nach Abholorten gegliederte Arbeitsliste mehrere Fristen, eine aufgeklappte Codezeile und ortsbezogene Aktionen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 20px 0">
    <div style="font:700 38px/1.04 var(--font-head)">Zwei Wege<br>zum Abholen.</div>
    <div style="margin-top:10px;color:var(--sub);font-size:16px">Nach letzter Abholmöglichkeit sortiert</div>
    <div style="border-top:var(--rule);margin-top:22px;display:grid;grid-template-columns:70px 1fr;padding-top:14px">
      <div style="color:var(--warn)">
        <div style="font:700 49px/.95 var(--font-num)">15</div>
        <div style="font:600 17px var(--font-head)">DI · DEZ</div>
      </div>
      <div style="border-left:var(--hair);padding-left:14px">
        <div style="font-size:21px;font-weight:700">Kiosk am Park</div>
        <div style="font-size:16px;margin-top:4px">Parkweg 8 · Köln</div>
        <div style="font-size:15px;color:var(--sub);margin-top:5px">Kopfhörer · Paketshop</div>
      </div>
    </div>
    <div style="background:var(--ink);color:var(--card);padding:15px 16px;margin-top:17px">
      <div style="display:flex;justify-content:space-between;align-items:center;font-size:15px">
        <span style="color:var(--ac2)">Ihr Abholcode</span><span>Vergrößern</span>
      </div>
      <div style="font:700 62px/1.1 var(--font-num);letter-spacing:4px;margin-top:6px">482 619</div>
    </div>
    <div style="font-size:16px;margin-top:13px;display:flex;justify-content:space-between">
      <span>Heute, 17:00 Uhr erinnern</span><span style="color:var(--ok);font-weight:600">Aktiv</span>
    </div>
    <div style="display:flex;justify-content:space-between;color:var(--ac);font-size:16px;font-weight:600;padding:16px 0;border-bottom:var(--hair)">
      <span>Route öffnen ↗</span><span>Abgeholt</span>
    </div>
    <div style="display:grid;grid-template-columns:70px 1fr;margin-top:20px">
      <div><div style="font:700 44px/.95 var(--font-num)">18</div><div style="font:600 17px var(--font-head)">FR · DEZ</div></div>
      <div style="border-left:var(--hair);padding-left:14px">
        <div style="font-size:20px;font-weight:700">Filiale am Markt</div>
        <div style="font-size:16px;margin-top:4px">Marktstraße 12 · Köln</div>
        <div style="font-size:15px;color:var(--sub);margin-top:5px">Bettwäsche · Filiale</div>
        <div style="font-size:16px;color:var(--ac);font-weight:600;margin-top:12px">Abholhinweise öffnen →</div>
      </div>
    </div>
    <div style="margin-top:23px;border-top:var(--hair);padding-top:12px;color:var(--sub);font-size:14px;line-height:1.4">Codes und Hinweise stammen aus Ihren eigenen Einträgen.</div>
  </div>
  <div style="position:absolute;bottom:30px;left:10px;right:10px;height:64px;background:var(--ink);color:var(--card);border-radius:var(--radius);display:grid;grid-template-columns:86px 68px 48px 116px 44px;justify-content:center;align-items:center;text-align:center;font:600 16px var(--font-head)">
    <span>Sendungen</span><span style="color:var(--ac2)">Abholen</span><span style="background:var(--ac2);color:var(--ink);border-radius:var(--radius);font:600 35px/48px var(--font-head)">＋</span><span>Rücksendungen</span><span>Ich</span>
  </div>
</div>
```

**Produktgrenze:** Ein selbst eingetragener Zahlen- oder Textcode ist nicht automatisch ein gültiger Ersatz für einen dynamischen Code, einen erforderlichen Barcode oder eine Freigabe in der Original-App. Deshalb enthält 4-b ausdrücklich auch Abholhinweise ohne darstellbaren Code. Ein generischer Barcode aus einer geratenen Kodierung wäre ein gefährlicher Produktfehler.

### 5-a Erstattungsbuch: Statt eines Archivs zugestellter Pakete stehen ein offener Geldsaldo, eine kaufmännische Betragsaufstellung und ein getrenntes Register noch abzusendender Retouren im Vordergrund.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 36px var(--font-head)">Rücksendungen</b>
      <span style="font-size:16px;color:var(--ac);font-weight:600">Neu</span>
    </div>
    <div style="border-top:var(--rule);margin-top:15px;padding-top:15px">
      <div style="font-size:17px;font-weight:600">Noch offen</div>
      <div style="font:700 69px/1 var(--font-num);color:var(--ac);margin-top:4px">84,90 €</div>
      <div style="font-size:15px;color:var(--sub);margin-top:8px">2 abgeschickte Rücksendungen</div>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:24px;font:600 16px var(--font-head);letter-spacing:1px;color:var(--sub);padding-bottom:8px;border-bottom:var(--hair)">
      <span>ERSTATTUNG ERWARTET</span><span>BETRAG</span>
    </div>
    <div style="padding:13px 0;border-bottom:var(--hair)">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:20px">Mantel</b><b style="font:700 28px var(--font-num)">64,90 €</b>
      </div>
      <div style="margin-top:3px;font-size:15px;color:var(--sub)">Abgeschickt am 3. Dezember</div>
      <div style="display:flex;justify-content:space-between;margin-top:9px;font-size:16px;font-weight:600">
        <span style="color:var(--warn)">Bis heute erwartet</span><span style="color:var(--ac)">Prüfen →</span>
      </div>
    </div>
    <div style="padding:13px 0;border-bottom:var(--hair)">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:20px">Buch</b><b style="font:700 28px var(--font-num)">20,00 €</b>
      </div>
      <div style="margin-top:3px;font-size:15px;color:var(--sub)">Abgeschickt am 8. Dezember</div>
      <div style="display:flex;justify-content:space-between;margin-top:9px;font-size:16px">
        <span>Bis 18. Dez. erwartet</span><span style="color:var(--ac);font-weight:600">Ändern</span>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:30px 1fr;margin-top:20px;background:var(--tint)">
      <div style="writing-mode:vertical-rl;transform:rotate(180deg);text-align:center;padding:6px;font:600 15px var(--font-head);color:var(--ac)">FRIST</div>
      <div style="padding:14px 13px 14px 8px">
        <div style="font-size:18px;font-weight:700">Gürtel noch absenden</div>
        <div style="font-size:16px;margin-top:4px">Rücksendefrist: 16. Dezember</div>
        <div style="font-size:16px;font-weight:600;color:var(--ac);margin-top:9px">Als abgeschickt markieren →</div>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:18px;font-size:15px;color:var(--ac);font-weight:600"><span>Erledigte Rücksendungen</span><span>Erinnerungen</span></div>
  </div>
  <div style="position:absolute;bottom:30px;left:10px;right:10px;height:64px;background:var(--ink);color:var(--card);border-radius:var(--radius);display:grid;grid-template-columns:86px 68px 48px 116px 44px;justify-content:center;align-items:center;text-align:center;font:600 16px var(--font-head)">
    <span>Sendungen</span><span>Abholen</span><span style="background:var(--ac2);color:var(--ink);border-radius:var(--radius);font:600 35px/48px var(--font-head)">＋</span><span style="color:var(--ac2)">Rücksendungen</span><span>Ich</span>
  </div>
</div>
```

### 5-b Fristenkalender: Anders als die Archivliste des Vergleichs ordnet ein gemeinsamer Datumsplan Versand- und Erstattungsaufgaben chronologisch und weist den offenen Geldbetrag in einem eigenen Kopfband aus.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 35px var(--font-head)">Rücksendungen</b>
      <span style="font-size:16px;color:var(--ac);font-weight:600">Neu</span>
    </div>
    <div style="margin-top:16px;background:var(--ink);color:var(--card);display:flex;justify-content:space-between;align-items:center;padding:16px">
      <div style="font-size:16px;line-height:1.4">Noch offen<br><span style="color:var(--ac2);font-size:14px">2 Erstattungen</span></div>
      <b style="font:700 46px var(--font-num)">84,90 €</b>
    </div>
    <div style="margin-top:23px;font:700 30px var(--font-head)">Was wird wann fällig?</div>
    <div style="display:grid;grid-template-columns:72px 1fr;border-top:var(--rule);margin-top:12px;padding:14px 0">
      <div style="color:var(--warn)">
        <div style="font:700 48px/.95 var(--font-num)">14</div>
        <div style="font:600 17px var(--font-head)">HEUTE</div>
      </div>
      <div style="border-left:var(--hair);padding-left:13px">
        <div style="font:600 16px var(--font-head);color:var(--warn);letter-spacing:1px">GELDEINGANG PRÜFEN</div>
        <div style="font-size:20px;font-weight:700;margin-top:5px">Mantel · 64,90 €</div>
        <div style="font-size:15px;color:var(--sub);margin-top:4px">Am 3. Dez. abgeschickt</div>
        <div style="font-size:16px;color:var(--ac);font-weight:600;margin-top:10px">Erstattung eintragen →</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:72px 1fr;border-top:var(--hair);padding:15px 0">
      <div>
        <div style="font:700 48px/.95 var(--font-num)">16</div>
        <div style="font:600 17px var(--font-head)">MI · DEZ</div>
      </div>
      <div style="border-left:var(--hair);padding-left:13px">
        <div style="font:600 16px var(--font-head);color:var(--ac);letter-spacing:1px">SPÄTESTENS ABSENDEN</div>
        <div style="font-size:20px;font-weight:700;margin-top:5px">Gürtel</div>
        <div style="font-size:15px;color:var(--sub);margin-top:4px">Erinnerung morgen um 10:00 Uhr</div>
        <div style="font-size:16px;color:var(--ac);font-weight:600;margin-top:10px">Versand erfassen →</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:72px 1fr;border-top:var(--hair);padding:15px 0">
      <div>
        <div style="font:700 48px/.95 var(--font-num)">18</div>
        <div style="font:600 17px var(--font-head)">FR · DEZ</div>
      </div>
      <div style="border-left:var(--hair);padding-left:13px">
        <div style="font:600 16px var(--font-head);letter-spacing:1px;color:var(--sub)">ERSTATTUNG ERWARTET</div>
        <div style="font-size:20px;font-weight:700;margin-top:5px">Buch · 20,00 €</div>
        <div style="font-size:15px;color:var(--sub);margin-top:4px">Am 8. Dez. abgeschickt</div>
      </div>
    </div>
    <div style="font-size:15px;color:var(--ac);font-weight:600;border-top:var(--hair);padding-top:15px">Erledigte Vorgänge ansehen →</div>
  </div>
  <div style="position:absolute;bottom:30px;left:10px;right:10px;height:64px;background:var(--ink);color:var(--card);border-radius:var(--radius);display:grid;grid-template-columns:86px 68px 48px 116px 44px;justify-content:center;align-items:center;text-align:center;font:600 16px var(--font-head)">
    <span>Sendungen</span><span>Abholen</span><span style="background:var(--ac2);color:var(--ink);border-radius:var(--radius);font:600 35px/48px var(--font-head)">＋</span><span style="color:var(--ac2)">Rücksendungen</span><span>Ich</span>
  </div>
</div>
```

**Produktentscheid:** Der Gürtel gehört in beiden Varianten ausdrücklich **nicht** in die 84,90 €. Eine Rücksendeabsicht ist keine offene Erstattung. Die App sollte fehlende Beträge ebenfalls nicht als null Euro behandeln, sondern beispielsweise „84,90 € + 1 Betrag fehlt“ ausweisen. Das ist wesentlicher für das Vertrauen als jede grafische Darstellung der Summe.

### 6-a Datenblatt: Statt eines Premium-Werbeblocks über einer Sammlung gleichförmiger Einstellungsgruppen stehen Speicherort, tatsächliche Datenübermittlung und ein kompaktes Funktionsverzeichnis im Vordergrund.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 40px var(--font-head)">Ich</b>
      <span style="font-size:16px;color:var(--ac);font-weight:600">Hilfe &amp; Kontakt</span>
    </div>
    <div style="margin-top:19px;border-top:var(--rule);padding-top:14px">
      <div style="font:700 32px/1.05 var(--font-head)">Auf diesem iPhone.<br>Ohne Konto.</div>
      <div style="font-size:16px;line-height:1.4;margin-top:10px;color:var(--sub)">Namen, Notizen, Beträge und Abholcodes bleiben auf dem Gerät.</div>
    </div>
    <div style="margin-top:17px;background:var(--tint);padding:14px">
      <div style="display:flex;justify-content:space-between;font-size:17px;font-weight:600">
        <span>Statusabfrage</span><span style="color:var(--ac)">Manuell</span>
      </div>
      <div style="font-size:15px;line-height:1.4;margin-top:7px">Bei automatischer Abfrage werden Nummer und Dienst übermittelt.</div>
      <div style="margin-top:9px;color:var(--ac);font-size:15px;font-weight:600">Datenblatt ansehen →</div>
    </div>
    <div style="display:grid;grid-template-columns:31px 1fr;margin-top:22px">
      <div style="writing-mode:vertical-rl;transform:rotate(180deg);background:var(--ink);color:var(--card);text-align:center;font:600 16px var(--font-head);letter-spacing:1px;padding:6px">APP</div>
      <div style="padding-left:13px">
        <div style="display:flex;justify-content:space-between;padding:10px 0;border-bottom:var(--hair);font-size:16px"><b>Erinnerungen</b><span style="color:var(--ac)">Verwalten</span></div>
        <div style="display:flex;justify-content:space-between;padding:10px 0;border-bottom:var(--hair);font-size:16px"><b>Archiv</b><span style="color:var(--ac)">Öffnen</span></div>
        <div style="display:flex;justify-content:space-between;padding:10px 0;border-bottom:var(--hair);font-size:16px"><b>Sprache</b><span>Deutsch</span></div>
        <div style="display:flex;justify-content:space-between;padding:10px 0;font-size:16px"><b>Darstellung</b><span>System</span></div>
      </div>
    </div>
    <div style="border-top:var(--rule);padding-top:12px;margin-top:20px">
      <div style="display:flex;justify-content:space-between;align-items:baseline"><b style="font-size:18px">Paketlotse Gratis</b><span style="font-size:15px;color:var(--sub)">3 von 5 offen</span></div>
      <div style="color:var(--ac);font-weight:600;font-size:16px;margin-top:9px">Plus und Preise ansehen →</div>
    </div>
    <div style="display:flex;justify-content:space-between;color:var(--sub);margin-top:18px;font-size:14px"><span>Datenschutz</span><span>Nutzungsbedingungen</span></div>
  </div>
  <div style="position:absolute;bottom:30px;left:10px;right:10px;height:64px;background:var(--ink);color:var(--card);border-radius:var(--radius);display:grid;grid-template-columns:86px 68px 48px 116px 44px;justify-content:center;align-items:center;text-align:center;font:600 16px var(--font-head)">
    <span>Sendungen</span><span>Abholen</span><span style="background:var(--ac2);color:var(--ink);border-radius:var(--radius);font:600 35px/48px var(--font-head)">＋</span><span>Rücksendungen</span><span style="color:var(--ac2)">Ich</span>
  </div>
</div>
```

### 6-b Nutzungsübersicht: Anstelle eines Werbekopfs und gruppierter Einstellungszellen zeigt ein fünfteiliger Kapazitätsmaßstab die Gratisgrenze, gefolgt von einem gezielten Tarifvergleich und einer zweispaltigen Verwaltung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 20px 0">
    <div style="font:700 40px var(--font-head)">Meine Nutzung</div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:21px">
      <div style="font:700 42px var(--font-num);color:var(--ac)">3 von 5</div>
      <span style="font-size:16px;font-weight:600">offene Sendungen</span>
    </div>
    <div style="display:grid;grid-template-columns:repeat(5,1fr);gap:6px;height:17px;margin-top:8px">
      <div style="background:var(--ac)"></div><div style="background:var(--ac)"></div><div style="background:var(--ac)"></div><div style="background:var(--line)"></div><div style="background:var(--line)"></div>
    </div>
    <div style="font-size:15px;color:var(--sub);margin-top:11px">Gratis bleiben noch zwei Plätze frei.</div>
    <div style="border-top:var(--rule);margin-top:25px;padding-top:13px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font:700 28px var(--font-head)">Paketlotse Plus</b>
        <span style="font:600 23px var(--font-num)">9,99 € / Jahr</span>
      </div>
      <div style="font-size:16px;line-height:1.45;margin-top:7px">Unbegrenzt viele Sendungen und alle offenen Erstattungen auf einen Blick.</div>
      <div style="font-size:15px;color:var(--sub);margin-top:8px">Alternativ 1,99 € pro Monat</div>
      <div style="margin-top:15px;background:var(--tint);color:var(--ac);font-weight:600;font-size:17px;padding:14px;border-radius:var(--radius);display:flex;justify-content:space-between"><span>Tarife vergleichen</span><span>→</span></div>
    </div>
    <div style="margin-top:24px;font:700 26px var(--font-head)">Verwalten</div>
    <div style="display:grid;grid-template-columns:1fr 1fr;margin-top:8px;border-top:var(--hair);font-size:16px">
      <div style="padding:13px 10px 13px 0;border-bottom:var(--hair)">Erinnerungen</div>
      <div style="padding:13px 0 13px 13px;border-left:var(--hair);border-bottom:var(--hair)">Archiv</div>
      <div style="padding:13px 10px 13px 0;border-bottom:var(--hair)">Sprache</div>
      <div style="padding:13px 0 13px 13px;border-left:var(--hair);border-bottom:var(--hair)">Darstellung</div>
      <div style="padding:13px 10px 13px 0">Datenschutz</div>
      <div style="padding:13px 0 13px 13px;border-left:var(--hair)">Hilfe &amp; Kontakt</div>
    </div>
    <div style="margin-top:17px;padding-top:13px;border-top:var(--rule);font-size:15px;line-height:1.4">
      <b>Kein Konto. Keine Werbung.</b><br>
      <span style="color:var(--sub)">Lokaler Speicher · </span><span style="color:var(--ac);font-weight:600">Datenblatt öffnen</span>
    </div>
  </div>
  <div style="position:absolute;bottom:30px;left:10px;right:10px;height:64px;background:var(--ink);color:var(--card);border-radius:var(--radius);display:grid;grid-template-columns:86px 68px 48px 116px 44px;justify-content:center;align-items:center;text-align:center;font:600 16px var(--font-head)">
    <span>Sendungen</span><span>Abholen</span><span style="background:var(--ac2);color:var(--ink);border-radius:var(--radius);font:600 35px/48px var(--font-head)">＋</span><span>Rücksendungen</span><span style="color:var(--ac2)">Ich</span>
  </div>
</div>
```

### 7-a Erste echte Sendung: Statt einer vorgeschalteten Bezahlseite mit Illustration und Vorteilsaufzählung beginnt der Einstieg mit einem beschrifteten Arbeitsbeispiel, zwei gleich zugänglichen Eingabewegen und einem kostenlosen Ausweg.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:58px 23px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <span style="font:700 25px var(--font-head);letter-spacing:.5px;color:var(--ac)">Paketlotse</span>
      <span style="font-size:16px;color:var(--ac);font-weight:600">Überspringen</span>
    </div>
    <div style="font:700 47px/1.01 var(--font-head);margin-top:35px">Was kommt?<br>Was muss weg?<br>Was fehlt noch?</div>
    <div style="font-size:17px;line-height:1.4;margin-top:16px">Sendungen, Abholfristen und Rückzahlungen an einem Ort.</div>
    <div style="border-top:var(--rule);margin-top:27px;padding-top:12px">
      <div style="font:600 16px var(--font-head);letter-spacing:1px;color:var(--sub)">BEISPIEL FÜR EINEN MONTAG</div>
      <div style="display:grid;grid-template-columns:71px 1fr;margin-top:17px">
        <div style="color:var(--ac)">
          <div style="font:700 61px/.9 var(--font-num)">14</div>
          <div style="font:600 17px var(--font-head);margin-top:4px">MO · DEZ</div>
        </div>
        <div style="border-left:var(--hair);padding-left:13px">
          <div style="font-size:16px;padding:3px 0 11px"><b>Sneaker</b> · heute erwartet</div>
          <div style="font-size:16px;padding:11px 0;border-top:var(--hair)"><b>Kopfhörer</b> · bis morgen abholen</div>
          <div style="font-size:16px;padding:11px 0;border-top:var(--hair)"><b>Mantel</b> · 64,90 € offen</div>
        </div>
      </div>
    </div>
    <div style="margin-top:24px;font-size:16px;line-height:1.4;color:var(--sub)">Kein Konto. Keine Werbung.<br>Bis zu fünf offene Sendungen gratis.</div>
  </div>
  <div style="position:absolute;left:23px;right:23px;bottom:41px">
    <div style="font:700 25px var(--font-head);margin-bottom:12px">Erste Sendung hinzufügen</div>
    <div style="background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:17px 16px;display:flex;justify-content:space-between;font-size:18px;font-weight:600"><span>Nummer scannen</span><span>→</span></div>
    <div style="background:var(--tint);color:var(--ac);border-radius:var(--radius);padding:17px 16px;display:flex;justify-content:space-between;font-size:18px;font-weight:600;margin-top:10px"><span>Nummer einfügen</span><span>→</span></div>
    <div style="text-align:left;font-size:14px;margin-top:13px;color:var(--sub)">Kamerazugriff erst beim Scannen.</div>
  </div>
</div>
```

### 7-b Offener Tarifentscheid: Im Unterschied zur illustrativen Premium-Sperre vergleicht eine sachliche Leistungstabelle Gratis und Plus, stellt vollständige Abrechnungsbeträge nebeneinander und bietet eine ausdrückliche Gratisfortsetzung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <span style="font:700 24px var(--font-head);color:var(--ac)">Paketlotse</span>
      <span style="color:var(--ac);font-size:16px;font-weight:600">Schließen</span>
    </div>
    <div style="font:700 37px/1.05 var(--font-head);margin-top:22px">Wie viel verfolgen Sie?</div>
    <div style="font-size:16px;color:var(--sub);margin-top:8px">Beide Tarife ohne Konto und Werbung.</div>
    <div style="margin-top:18px;border-top:var(--rule);display:grid;grid-template-columns:1fr 62px 95px;align-items:center;font-size:15px">
      <div style="padding:10px 0;font-weight:600">Leistung</div><b style="text-align:center">Gratis</b><b style="text-align:right;color:var(--ac)">Plus</b>
      <div style="padding:10px 0;border-top:var(--hair)">Offene Sendungen</div><div style="padding:10px 0;text-align:center;border-top:var(--hair)">5</div><div style="padding:10px 0;text-align:right;border-top:var(--hair)">Unbegrenzt</div>
      <div style="padding:10px 0;border-top:var(--hair)">Abholfristen</div><div style="padding:10px 0;text-align:center;border-top:var(--hair)">Ja</div><div style="padding:10px 0;text-align:right;border-top:var(--hair)">Ja</div>
      <div style="padding:10px 0;border-top:var(--hair)">Erstattungssumme</div><div style="padding:10px 0;text-align:center;border-top:var(--hair)">Nein</div><div style="padding:10px 0;text-align:right;border-top:var(--hair)">Ja</div>
    </div>
    <div style="display:grid;grid-template-columns:1fr 1fr;gap:9px;margin-top:18px">
      <div style="background:var(--ac);color:var(--onac);padding:13px;border-radius:var(--radius)">
        <div style="font-size:15px;font-weight:600">Jahr · gewählt</div>
        <div style="font:700 35px/1.15 var(--font-num);margin-top:5px">9,99 €</div>
        <div style="font-size:14px;margin-top:5px">pro Jahr</div>
      </div>
      <div style="background:var(--card);color:var(--ink);padding:13px;border:var(--hair);border-radius:var(--radius)">
        <div style="font-size:15px;font-weight:600">Monat</div>
        <div style="font:700 35px/1.15 var(--font-num);margin-top:5px">1,99 €</div>
        <div style="font-size:14px;margin-top:5px">pro Monat</div>
      </div>
    </div>
    <div style="margin-top:18px;font-size:16px;line-height:1.4"><b>7 Tage kostenlos testen.</b><br>Danach 9,99 € pro Jahr. Automatische Verlängerung, bis Sie kündigen.</div>
    <div style="font-size:14px;line-height:1.4;color:var(--sub);margin-top:9px">Kündigung über die Apple-Abonnements. Vor Ablauf der Probezeit kündigen, um eine Zahlung zu vermeiden.</div>
    <div style="background:var(--ac);color:var(--onac);padding:16px 10px;margin-top:17px;border-radius:var(--radius);text-align:center;font-size:17px;font-weight:600">7 Tage gratis, dann 9,99 €/Jahr</div>
    <div style="text-align:center;font-size:17px;color:var(--ac);font-weight:600;padding:15px 0">Gratis weitermachen</div>
    <div style="border-top:var(--hair);padding-top:13px;font-size:15px;color:var(--ac);font-weight:600">Käufe wiederherstellen</div>
    <div style="display:flex;justify-content:space-between;font-size:14px;color:var(--sub);margin-top:13px"><span>Datenschutz</span><span>Nutzungsbedingungen</span></div>
  </div>
</div>
```

**Einordnung der Bezahlseite:**

- **[Sicher, Soll]** 9,99 €/Jahr, 1,99 €/Monat und sieben Tage Test sind vorgeschlagen, nicht als tatsächlich eingerichtete Store-Produkte belegt.
- **[Gedächtnis]** Für eine iOS-Abooberfläche sind insbesondere verständliche Leistung, Laufzeit, vollständiger Preis, automatische Verlängerung, Wiederherstellung sowie erreichbare Datenschutz- und Nutzungsbedingungen relevant. Ich habe die am 14.12.2026 gültigen Apple-Vorgaben nicht live geprüft.
- **[Entwurf]** 7-b zeigt den Zustand „Jahrestarif gewählt, für Testangebot berechtigt“. Ohne Berechtigung muss die Testaussage verschwinden. Beim Wechsel zum Monat müssen Preis, Abrechnungstext, Angebot und Kaufknopf gemeinsam wechseln. Die tatsächlich angezeigten Preise müssen vom Store kommen.
- **[Empfehlung]** 7-b nicht als obligatorischen ersten Bildschirm einsetzen. Über „Ich“ oder beim Erreichen einer verständlichen Nutzungsgrenze öffnen. Ein Abo verkaufen zu wollen, bevor der Kunde überhaupt eine einzige Nummer erfolgreich übernommen hat, halte ich hier für die falsche Priorität.

### 8-a Einzugsfach: Statt dreier fester Reiter und eines Pluszeichens am oberen Rand öffnet das mittlere Plus der schwebenden Fünferleiste ein direkt darüberliegendes Eingabefach mit zwei großen Aktionen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 20px 0">
    <div style="display:flex;align-items:center;gap:12px">
      <div style="font:700 69px/.9 var(--font-num);color:var(--ac)">14</div>
      <div style="font:600 19px/1.1 var(--font-head);letter-spacing:1px">MONTAG<br>DEZEMBER</div>
      <span style="margin-left:auto;font-size:16px;color:var(--ac);font-weight:600">Archiv</span>
    </div>
    <div style="margin-top:17px;border-top:var(--rule);padding-top:13px;font:700 34px var(--font-head)">Das steht heute an.</div>
    <div style="display:grid;grid-template-columns:31px 1fr;margin-top:19px">
      <div style="writing-mode:vertical-rl;transform:rotate(180deg);text-align:center;background:var(--ac);color:var(--onac);font:600 15px var(--font-head);padding:6px">ANKUNFT</div>
      <div style="margin-left:13px;padding:10px 0;border-top:var(--hair)">
        <div style="display:flex;justify-content:space-between;align-items:baseline"><b style="font-size:20px">Sneaker</b><span style="color:var(--ac);font-size:16px;font-weight:600">Heute erwartet</span></div>
        <div style="margin-top:6px;font-size:16px">DHL · In Zustellung</div>
        <div style="margin-top:4px;font-size:14px;color:var(--sub)">Stand 08:14 Uhr</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:31px 1fr;margin-top:14px">
      <div style="writing-mode:vertical-rl;transform:rotate(180deg);text-align:center;background:var(--ink);color:var(--card);font:600 15px var(--font-head);padding:6px">ABHOLEN</div>
      <div style="margin-left:13px;padding:10px 0;border-top:var(--hair)">
        <div style="display:flex;justify-content:space-between;align-items:baseline"><b style="font-size:20px">Kopfhörer</b><span style="color:var(--warn);font-size:16px;font-weight:600">Bis morgen</span></div>
        <div style="margin-top:6px;font-size:16px">Kiosk am Park</div>
        <div style="margin-top:5px;font-size:15px;color:var(--ac)">Abholcode zeigen</div>
      </div>
    </div>
  </div>
  <div style="position:absolute;left:10px;right:10px;bottom:103px;background:var(--card);border-top:var(--rule);padding:17px 16px 16px">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 30px var(--font-head)">Neue Sendung</b>
      <span style="font-size:15px;color:var(--ac);font-weight:600">Schließen</span>
    </div>
    <div style="margin-top:13px;background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:16px 14px;display:flex;justify-content:space-between;font-size:18px;font-weight:600">
      <span>Nummer scannen</span><span>→</span>
    </div>
    <div style="margin-top:9px;background:var(--tint);color:var(--ac);border-radius:var(--radius);padding:16px 14px;display:flex;justify-content:space-between;font-size:18px;font-weight:600">
      <span>Nummer einfügen</span><span>→</span>
    </div>
    <div style="margin-top:13px;color:var(--ac);font-size:16px;font-weight:600;padding:4px 0">Von Hand eingeben</div>
  </div>
  <div style="position:absolute;bottom:30px;left:10px;right:10px;height:64px;background:var(--ink);color:var(--card);border-radius:var(--radius);display:grid;grid-template-columns:86px 68px 48px 116px 44px;justify-content:center;align-items:center;text-align:center;font:600 16px var(--font-head)">
    <span style="color:var(--ac2)">Sendungen</span><span>Abholen</span><span style="background:var(--ac2);color:var(--ink);border-radius:var(--radius);font:600 35px/48px var(--font-head)">＋</span><span>Rücksendungen</span><span>Ich</span>
  </div>
</div>
```

### 8-b Doppelweg: Im Unterschied zur oberen Hinzufügen-Aktion und unteren Dreiernavigation bilden zwei gleichrangige Eingabespalten und ein erhöhtes mittleres Plus eine gemeinsame helle Daumenleiste.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 39px var(--font-head)">Sendungen</b>
      <span style="color:var(--ac);font-weight:600;font-size:16px">Archiv</span>
    </div>
    <div style="border-top:var(--rule);padding-top:14px;margin-top:14px;display:grid;grid-template-columns:72px 1fr">
      <div style="color:var(--ac)"><div style="font:700 57px/.95 var(--font-num)">14</div><div style="font:600 17px var(--font-head)">MO · DEZ</div></div>
      <div style="padding-left:13px;border-left:var(--hair)">
        <div style="font-size:20px;font-weight:700">Sneaker</div>
        <div style="font-size:16px;margin-top:6px">Heute erwartet · DHL</div>
        <div style="padding-top:14px;margin-top:14px;border-top:var(--hair);font-size:17px;font-weight:600">Mantel · 64,90 €</div>
        <div style="font-size:15px;margin-top:5px;color:var(--sub)">Erstattung erwartet</div>
      </div>
    </div>
    <div style="border-top:var(--hair);padding-top:15px;margin-top:18px;display:grid;grid-template-columns:72px 1fr">
      <div><div style="font:700 50px/.95 var(--font-num)">15</div><div style="font:600 17px var(--font-head)">DI · DEZ</div></div>
      <div style="padding-left:13px;border-left:var(--hair)">
        <div style="font-size:20px;font-weight:700">Kopfhörer</div>
        <div style="font-size:16px;margin-top:5px">Bis morgen abholen</div>
        <div style="font-size:15px;margin-top:8px;color:var(--ac);font-weight:600">Code zeigen →</div>
      </div>
    </div>
    <div style="border-top:var(--hair);margin-top:21px;padding-top:13px;font-size:16px;display:flex;justify-content:space-between"><b>Kaffeemühle</b><span style="color:var(--sub)">GLS · Ohne Termin</span></div>
  </div>
  <div style="position:absolute;bottom:115px;left:12px;right:12px;background:var(--ink);color:var(--card);padding:16px">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <span style="font:700 27px var(--font-head)">Nummer übernehmen</span>
      <span style="font-size:15px;color:var(--ac2)">Schließen</span>
    </div>
    <div style="margin-top:16px;display:grid;grid-template-columns:1fr 1fr;gap:10px">
      <div style="padding:14px 12px;background:var(--ac2);color:var(--ink);border-radius:var(--radius)">
        <div style="font:700 25px var(--font-head)">Scannen</div>
        <div style="font-size:14px;margin-top:6px">Etikett oder Brief</div>
      </div>
      <div style="padding:14px 12px;background:var(--card);color:var(--ink);border-radius:var(--radius)">
        <div style="font:700 25px var(--font-head)">Einfügen</div>
        <div style="font-size:14px;margin-top:6px">Kopierte Nummer</div>
      </div>
    </div>
    <div style="font-size:15px;margin-top:15px;color:var(--ac2);font-weight:600">Nummer selbst eintippen →</div>
  </div>
  <div style="position:absolute;bottom:30px;left:10px;right:10px;height:64px;background:var(--card);border:var(--hair);color:var(--ink);border-radius:var(--radius);display:grid;grid-template-columns:86px 68px 48px 116px 44px;justify-content:center;align-items:center;text-align:center;font:600 16px var(--font-head)">
    <span style="color:var(--ac)">Sendungen</span><span>Abholen</span><span style="background:var(--ac);color:var(--onac);border-radius:var(--radius);font:600 35px/56px var(--font-head);position:relative;bottom:12px">＋</span><span>Rücksendungen</span><span>Ich</span>
  </div>
</div>
```

**Kontrolle der strukturellen Eigenständigkeit**

Die sechs Aufbaupunkte kürze ich hier mit H = Hauptelement, A = Anordnung, D = Diagrammart, K = Hauptknöpfe, G = Gruppierung und T = Bildschirm-Aufteilung ab. Ein bloßer Farbwechsel zählt nicht. Ein fehlendes Diagramm gegenüber einem ebenfalls fehlenden Diagramm ebenfalls nicht.

| Bildschirm | Variante a: erkennbare Änderungen | Variante b: erkennbare Änderungen |
|---|---|---|
| 1 Start | H, A, K, G, T · 5/6 | H, A, D, K, G, T · 6/6 |
| 2 Hinzufügen | H, A, K, G, T · 5/6 | H, A, K, G, T · 5/6 |
| 3 Detail | H, A, D, K, G, T · 6/6 | H, A, D, K, G, T · 6/6 |
| 4 Abholen | H, A, D, K, G, T · 6/6 | H, A, D, K, G, T · 6/6 |
| 5 Rücksendungen | H, A, K, G, T · 5/6 | H, A, D, K, G, T · 6/6 |
| 6 Ich | H, A, K, G, T · 5/6 | H, A, D, K, G, T · 6/6 |
| 7 Einstieg | H, A, K, G, T · 5/6 | H, A, K, G, T · 5/6 |
| 8 Menüleiste/Plus | H, A, K, G, T · 5/6 | H, A, K, G, T · 5/6 |

Das ist meine gestalterische Eigenprüfung anhand der Vorlagen, **kein unabhängiger Blindtest**. Beide Startentwürfe besitzen Tagesstempel, Doppelregel und mindestens ein senkrechtes Randregister.

# 3. Empfehlung je Bildschirm nach A–F

Im Auftrag sind die Gewichtungen genannt, aber die **Definitionen von A–F fehlen**. Ich erfinde keine angeblich vorhandene interne Bewertungsordnung. Für eine trotzdem vollständige Empfehlung verwende ich folgende ausdrücklich vorläufige Definitionen.

| Kriterium | Gewicht | Meine Arbeitsdefinition |
|---|---:|---|
| A | 25 % | Erfüllung der wichtigsten Nutzeraufgabe |
| B | 20 % | Lesbarkeit, Bedienbarkeit und Alltagstauglichkeit |
| C | 15 % | Eigenständigkeit gegenüber der gelieferten Konkurrenz |
| D | 10 % | Wiedererkennbarkeit und gestalterische Qualität |
| E | 20 % | Vertrauen, Fehlervermeidung und ehrliche Monetarisierung |
| F | 10 % | Realisierbarkeit, Lokalisierung und Robustheit |

Bewertung jeweils 1–5. Ergebnis auf 100 normiert. Alle folgenden Punktwerte sind **[Schätzung]**, keine empirischen Messungen. Eine Differenz von zwei Punkten ist keine belastbare Überlegenheit.

## Bewertungsmatrix

| Bildschirm | Variante | A | B | C | D | E | F | Gesamt / 100 |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 1 Start | **a** | 5 | 5 | 5 | 5 | 5 | 4 | **98** |
| | b | 4 | 4 | 5 | 5 | 4 | 4 | 85 |
| 2 Hinzufügen | **a** | 5 | 5 | 4 | 4 | 5 | 5 | **95** |
| | b | 4 | 4 | 5 | 5 | 5 | 4 | 89 |
| 3 Detail | **a** | 5 | 5 | 5 | 4 | 5 | 5 | **98** |
| | b | 4 | 4 | 5 | 5 | 4 | 3 | 83 |
| 4 Abholen | **a** | 5 | 5 | 5 | 5 | 5 | 4 | **98** |
| | b | 4 | 4 | 5 | 5 | 4 | 4 | 85 |
| 5 Rücksendungen | **a** | 5 | 5 | 5 | 5 | 5 | 4 | **98** |
| | b | 5 | 4 | 5 | 4 | 5 | 4 | 92 |
| 6 Ich | **a** | 5 | 5 | 5 | 4 | 5 | 5 | **98** |
| | b | 4 | 4 | 4 | 4 | 4 | 4 | 80 |
| 7 Einstieg | **a** | 5 | 5 | 5 | 5 | 5 | 5 | **100** |
| | b | 3 | 4 | 4 | 4 | 5 | 3 | 77 |
| 8 Menüleiste | **a** | 5 | 5 | 5 | 4 | 5 | 4 | **96** |
| | b | 5 | 4 | 5 | 5 | 5 | 3 | 92 |

Die hohe Punktzahl von 7-a bedeutet vollständige Erfüllung meiner Entwurfskriterien, **nicht** bewiesene perfekte Conversion oder Nutzbarkeit.

## Begründung nach Bildschirm

| Nr. | Wahl | A – Aufgabe | B – Bedienung | C – Eigenständigkeit |
|---|---|---|---|---|
| 1 | **a** | Trennt Ankunft, Abholung und Geld sofort | Handlungsbedarf vor Kalenderlogik | Randregister statt Paketverzeichnis |
| 2 | **a** | Kürzester eindeutiger Normalfall | Eine abschließende Hauptaktion | Prüfseite statt Formular |
| 3 | **a** | Status, Quelle und Verlauf direkt sichtbar | Feste Zeitspalte ist schnell vergleichbar | Ereignisprotokoll statt Karte und Punktlinie |
| 4 | **a** | Code ist die entscheidende Information | Große Ziffern für die Situation am Schalter | Vorzeigemodus statt Sendungsverlauf |
| 5 | **a** | Offener Betrag wird zur Hauptaussage | Beträge lassen sich untereinander vergleichen | Eigenständiges Erstattungsbuch |
| 6 | **a** | Beantwortet Datenschutz- und Verwaltungsfragen | Einspaltige Verwaltung ist leichter zu erfassen | Datenblatt statt Premium-Schaufenster |
| 7 | **a** | Führt direkt zur ersten Sendung | Kein Kaufentscheid vor der Nutzung | Arbeitsbeispiel statt Verkaufsillustration |
| 8 | **a** | Plus führt zu beiden wichtigen Eingabewegen | Große, übereinanderliegende Ziele | Eingabefach als Teil der Navigation |

| Nr. | Wahl | D – Marke | E – Vertrauen | F – Realisierung |
|---|---|---|---|---|
| 1 | **a** | Stärkste Kombination aller drei Markenzeichen | Quellen, Fristen und Erwartungen unterscheidbar | Randregister benötigt Sonderbehandlung für lange Übersetzungen |
| 2 | **a** | Bewusst sachliche Prüfseite | Erkannter Dienst bleibt sichtbar und korrigierbar | Keine dauerhaft eingeblendete Tastatur nötig |
| 3 | **a** | Typografisch konsistent, nicht ornamental | Dienststatus und eigene Eingabe klar getrennt | Funktioniert auch ohne Ortsinformationen |
| 4 | **a** | Wiedererkennbare Codefläche | Keine Behauptung, der Code ersetze jede Original-App | Unterschiedliche Codeformate bleiben Entwicklungsaufwand |
| 5 | **a** | Große Summe als visuelles Alleinstellungsmerkmal | Noch nicht versendete Retoure nicht eingerechnet | Teilrückzahlungen und fehlende Beträge müssen modelliert werden |
| 6 | **a** | Datenschutz als sichtbarer Produktbestandteil | Kein künstlicher Verkaufsdruck | Weniger Umbruchprobleme als zweispaltige Verwaltung |
| 7 | **a** | Zeigt die tatsächliche Produktästhetik | Kostenlose Nutzung unmittelbar verständlich | Keine Angebots- oder Berechtigungslogik beim Erststart |
| 8 | **a** | Ruhiger als der erhöhte Plusknopf | Kein automatisches Lesen der Zwischenablage erforderlich | Besser für lange Aktionsbeschriftungen; Menütexte bleiben kritisch |

## Meine verbindliche Entwurfsentscheidung

**Bauen würde ich 1-a · 2-a · 3-a · 4-a · 5-a · 6-a · 7-a · 8-a.** Nicht weil „a“ grundsätzlich besser ist, sondern weil diese Kombination die konsistenteste, auf konkrete Tätigkeiten ausgerichtete Produktoberfläche ergibt. Ich würde keine schwächere Variante auswählen, nur um die Buchstaben gleichmäßiger zu verteilen.

Drei b-Varianten sind trotzdem zu wertvoll, um sie zu verwerfen:

| Variante | Tatsächlicher Einsatz |
|---|---|
| **2-b** | Verpflichtender Ausnahmezustand bei mehrdeutiger Diensterkennung |
| **4-b** | Übersichtsmodus, sobald mehrere Abholorte gleichzeitig relevant sind |
| **7-b** | Separate Bezahlseite nach bewusster Tarifauswahl oder bei erreichter Gratisgrenze |

## Was ich vor der Designfreigabe noch ändern würde

### 1. Die Menüleiste ist das größte gestalterische Risiko

**[Schätzung]** Die vorgeschriebene Fünferleiste ist auf 390 px mit schmaler Schrift in Deutsch plausibel. Eine robuste Lösung für acht Sprachen ist damit nicht bewiesen. Insbesondere „Rücksendungen“ beansprucht unverhältnismäßig viel Platz. Eine noch kleinere Schrift wäre keine gute Lösung.

Ich würde vor der Freigabe alle acht Sprachen mit den tatsächlichen Übersetzungen, größeren Systemschriftstufen und schmaleren iPhones prüfen. Falls nötig, sind kurze, verständliche lokalisierte Navigationsbegriffe oder zweizeilige Beschriftungen vorzusehen. Die fünf Bereiche und ihre Reihenfolge bleiben erhalten.

### 2. Die Statusquelle gehört zum Produkt, nicht ins Kleingedruckte

**[Sicher, Soll]** Der Schlüssel für die automatische Abfrage liegt laut Konzept noch nicht vor. Deshalb darf der dargestellte Zielzustand aus 1-a und 3-a nicht unverändert als verfügbare Leistung verkauft werden.

| Zustand | Sichtbare Formulierung |
|---|---|
| Nutzereintrag | „Von Ihnen eingetragen“ |
| Dienst meldet einen Stand | „Laut DHL · Stand 08:14 Uhr“ |
| Dienst meldet einen Termin | „Heute erwartet · laut DHL“ |
| Abfrage fehlgeschlagen | „Abruf fehlgeschlagen · letzter Stand gestern, 18:20 Uhr“ |
| Keine Abfrage eingerichtet | „Noch kein Stand eingetragen“ |

Kein erfundener Fortschritt, keine vermeintliche Echtzeit und keine aus der bisherigen Laufzeit abgeleitete Ankunftszeit.

### 3. Der Rücksende-Wächter ist der eigentliche Kaufgrund

**[Schätzung]** Die attraktivste Differenzierung ist nicht „unbegrenzt viele Pakete“. Das ist eine Kapazitätsgrenze. Die konkrete Aussage **„Dir fehlen noch 84,90 €“** beschreibt dagegen einen nachvollziehbaren Nutzen.

Ich würde deshalb die kostenlose Erfassung einzelner Rücksendungen und Fristen ermöglichen. Plus verkauft die vollständige Erstattungsübersicht, zusammengefasste offene Beträge und die unbegrenzte Nutzung. Nicht verkaufbar wären für mich die Zuverlässigkeit einer bereits eingerichteten Erinnerung oder der Zugriff auf bereits erfasste eigene Daten.

Den Vorschlag **9,99 €/Jahr beziehungsweise 1,99 €/Monat** würde ich als erste Preishypothese stehen lassen, aber keinesfalls als validierten Marktpreis behandeln. Die vorgelegten Vergleichspreise, insbesondere ein Dollarpreis mit unklarer Laufzeit, tragen diese Schlussfolgerung nicht.

### 4. Der Freigabetest ist wichtiger als die Stilwertung

**[Sicher, Soll]** Ein falsch zugeordneter Paketdienst und eine ausgebliebene Fristerinnerung sind Sperrfehler. Ein wunderschöner Screenshot kann keinen der beiden ausgleichen.

Meine Reihenfolge für den ersten echten Nutzertest wäre deshalb:

1. Nummer übernehmen, Dienst prüfen, speichern.
2. Bei Mehrdeutigkeit eine falsche Zuordnung verhindern.
3. Abholcode unmittelbar vorzeigen.
4. Rücksendung abschicken und eine offene Erstattung korrekt wiederfinden.
5. Erinnerung unter realen iPhone-Bedingungen prüfen, einschließlich fehlender Mitteilungsberechtigung.
6. Erst danach Tarifverständnis und Zahlungsbereitschaft testen.

**Schlussurteil:** „Taktzettel“ sollte keine schönere Paketliste werden. Die gestalterische und wirtschaftliche Chance liegt in einer persönlichen Arbeitsübersicht für Bestellungen, Fristen und ausstehendes Geld. Genau dafür würde ich die großen Tageszahlen, die Tätigkeitsregister und das Erstattungsbuch verteidigen – und dafür auf fast jede dekorative Zusatzfunktion verzichten.
