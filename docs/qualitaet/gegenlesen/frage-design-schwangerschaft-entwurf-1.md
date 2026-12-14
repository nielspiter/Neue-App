# Gegenlesen: frage-design-schwangerschaft-entwurf-1

Stand: 2026-12-14 18:09 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft-soll.md docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft/m-1.jpg docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft/m-2.jpg docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft/m-3.jpg docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft/m-4.jpg docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft/m-5.jpg docs/qualitaet/gegenlesen/eingabe/design-schwangerschaft/m-6.jpg · geschätzte Kosten: 0.87 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil

**Name: Nachtfalz**

**Inspiration:** Ein sorgfältig gesetztes Wochenbuch mit gefalzten Seitenmarken, den präzisen Skalen eines Messinstruments und der zurückhaltenden Beleuchtung eines nächtlichen Lesegeräts.

| Merkmal | Entscheidung |
|---|---|
| Schriftpaar | **Figtree** für Bedienung, Zahlen und Fließtext; **Source Serif 4** für redaktionelle Überschriften und ausgewählte große Zahlen. Beide Google Fonts, nach meinem Kenntnisstand. |
| Farbwelt | Tiefes Tintenblau, kühlweißes Papierlicht, Zitronengelb für aktive Bedienung, Hellblau für Verweise. |
| Flächen | Durchgehender Hintergrund, einzelne angeschnittene Farbflächen, Trennlinien statt Kartenstapel. |
| Typografie | 14–16 px Nebeninformationen, 17–19 px Lesetext und Bedienung, 26–38 px Überschriften, 48–88 px Leitwerte. |
| Markenzeichen 1 | **Wochenfalz:** Sieben Tagesfelder mit einer eingeschnittenen, gelben Papiermarke für den aktuellen Tag. |
| Markenzeichen 2 | **Naturmaß:** Eigenständig gezeichnete Lebensmittel-Silhouette mit Messstrichen und unmittelbar zugeordneten Größenangaben. |
| Markenzeichen 3 | **Satzkante:** Kräftige gelbe Linie zur Kennzeichnung des wichtigsten Abschnitts, nicht zur Dekoration jeder Überschrift. |
| Nachtbetrieb | Dunkel als Ausgangspunkt, keine weißen Großflächen. Warnungen bleiben durch Wortlaut verständlich, auch ohne Farbwahrnehmung. |

```css
:root {
  --bg: #101A2B;
  --card: #19283D;
  --ink: #F1F4FA;
  --sub: #B1C1D6;
  --line: #41536B;
  --hair: 1px solid var(--line);
  --ac: #E9ED83;
  --onac: #19212B;
  --ac2: #91CAFF;
  --warn: #FFB68F;
  --ok: #80DDC8;
  --tint: #233B55;
  --radius: 6px;
  --rule: 3px solid var(--ac);
  --font: 'Figtree', Arial, sans-serif;
  --font-head: 'Source Serif 4', Georgia, serif;
  --font-num: 'Figtree', Arial, sans-serif;
}
```

**Einordnung der Sicherheit meiner Aussagen:**

- **Sicher:** Die vorgelegten sechs Vergleichsbilder, die Anforderungen des Soll-Konzepts, die rechnerischen Zusammenhänge der Beispieldaten und die im HTML festgelegten Gestaltungsentscheidungen.
- **Aus dem Gedächtnis:** Verfügbarkeit und Eigenschaften der Schriften sowie die allgemeinen medizinischen Ernährungshinweise. Keine aktuelle externe Quellenprüfung.
- **Entwurf bzw. Schätzung:** Die erwartete Bedienbarkeit, Markenwirkung und Wirkung der Varianten auf unterschiedliche Nutzerinnen. Keine vorgetäuschten Nutzertests.

**Drei bewusste Korrekturen am Ausgangsmaterial:**

1. Bei **23+4** befindet man sich in der **24. Schwangerschaftswoche**. Bis 40+0 sind es 115 Tage. Bei Montag, 14. Dezember 2026, ergibt sich der 8. April 2027 als errechneter Termin. Diese Angaben bleiben in meinen Entwürfen konsistent.
2. Der Wehen-Timer zeigt einen eigenen Beispielzustand bei 39+2. Bei 23+4 wäre eine unkommentierte Darstellung der 5-1-1-Regel medizinisch problematisch.
3. **m-6 zeigt eine Artikelsammlung, kein Prüfergebnis.** Ich entwerfe das tatsächlich verlangte Prüfergebnis. Eine Artikelsammlung mit geändertem Erscheinungsbild würde die Produktaufgabe verfehlen.

## 2. Bildschirmvarianten

Die Blöcke verwenden ausschließlich die Variablen aus Abschnitt 1. Die beiden Schriftfamilien müssen im umgebenden Dokument verfügbar sein. Die obere Freifläche ist für die iOS-Systemanzeige vorgesehen. Die Darstellungen sind statische Entwürfe, keine implementierten Bedienelemente. Die tatsächliche Darstellung mit geladenen Schriften, größeren Systemschriftgraden und allen acht Übersetzungen ist noch zu prüfen.

### 1-a Heute – Wochenblatt: Eine typografische Wochenanzeige mit gefalzter Tagesleiste, gezeichnetem Naturmaß und unmittelbar anschließendem Terminstreifen ersetzt Baby-Kreis, Kennzahlentrio und Artikelkarten.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:49px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:21px">Heute</b>
      <span style="color:var(--sub);font-size:15px">Montag, 14. Dezember</span>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:10px">
      <b style="font:700 76px/1 var(--font-num);letter-spacing:-4px">23+4</b>
      <div style="text-align:right">
        <div style="font-size:18px;font-weight:700">24. Woche</div>
        <div style="font-size:15px;color:var(--sub);margin-top:5px">Noch 115 Tage</div>
        <div style="font-size:15px;color:var(--sub)">Termin 8. April</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:repeat(7,1fr);text-align:center;border-top:var(--hair);font-size:15px;margin-top:12px;color:var(--sub)">
      <div style="padding:8px 0">Do<br>10</div>
      <div style="padding:8px 0">Fr<br>11</div>
      <div style="padding:8px 0">Sa<br>12</div>
      <div style="padding:8px 0">So<br>13</div>
      <b style="padding:8px 0 15px;background:var(--ac);color:var(--onac);clip-path:polygon(0 0,100% 0,100% 100%,50% 84%,0 100%)">Mo<br>14</b>
      <div style="padding:8px 0">Di<br>15</div>
      <div style="padding:8px 0">Mi<br>16</div>
    </div>
    <div style="display:flex;align-items:center;gap:16px;margin:9px 0 17px">
      <svg width="153" height="82" viewBox="0 0 153 82" style="flex-shrink:0" aria-label="Gezeichneter Maiskolben mit Maßstrichen">
        <path fill="var(--ac)" d="M15 33Q31 13 119 17Q146 18 146 30Q146 45 118 48L34 53Q13 50 15 33Z"/>
        <path fill="var(--onac)" opacity=".37" d="M36 19l3 33h2l-2-33zm15-2 3 35h2l-2-35zm15-1 3 35h2l-2-35zm15 0 3 34h2l-2-34zm15 0 3 33h2l-2-33zm15 0 3 32h2l-2-32zm15 2 3 28h2l-2-28zM18 29l124-4v2L18 31zm0 11 125-5v2L18 42z"/>
        <path fill="var(--ok)" d="M4 58Q31 37 92 48Q50 63 4 58ZM11 54Q8 23 42 8Q21 32 36 50Z"/>
        <path fill="var(--sub)" d="M7 71h139v1H7zM7 63h2v9H7zm28 4h1v5h-1zm27 0h1v5h-1zm28 0h1v5h-1zm27 0h1v5h-1zm27-4h2v9h-2z"/>
      </svg>
      <div>
        <div style="font:600 22px/1.15 var(--font-head)">Ein Maiskolben</div>
        <div style="font-size:18px;margin-top:6px">ca. 29 cm · 600 g</div>
        <div style="font-size:14px;color:var(--sub);margin-top:3px">Größenvergleich</div>
      </div>
    </div>
    <div style="background:var(--card);border-left:var(--rule);padding:13px 15px">
      <div style="color:var(--sub);font-size:15px">Nächste Vorsorge</div>
      <div style="display:flex;justify-content:space-between;align-items:center;margin-top:4px">
        <b style="font-size:21px">Do, 17. Dez. · 10:30</b>
        <span style="color:var(--ac2);font-size:23px">→</span>
      </div>
    </div>
    <div style="font-size:15px;color:var(--sub);margin-top:21px">Direkt eintragen</div>
    <div style="display:grid;grid-template-columns:1fr 1fr 1fr;margin-top:9px;border-top:var(--hair);border-bottom:var(--hair);font-size:17px;font-weight:600;line-height:1.25;color:var(--ac2)">
      <div style="padding:12px 0">Tritte<br>zählen</div>
      <div style="padding:12px;border-left:var(--hair)">Wehen<br>messen</div>
      <div style="padding:12px;border-left:var(--hair)">Gewicht<br>eintragen</div>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:21px">
      <b style="font-size:19px">Heute abhaken</b>
      <span style="font-size:14px;color:var(--sub)">1 von 2</span>
    </div>
    <div style="display:flex;gap:28px;font-size:17px;margin:14px 0 19px">
      <div style="display:flex;gap:9px;align-items:center"><b style="background:var(--ac);color:var(--onac);width:23px;height:23px;text-align:center;line-height:23px;border-radius:var(--radius)">✓</b>Folsäure</div>
      <div style="display:flex;gap:9px;align-items:center"><span style="border:var(--hair);width:21px;height:21px;border-radius:var(--radius)"></span>Jod</div>
    </div>
    <div style="display:flex;justify-content:space-between;font-size:17px"><span>Koffein heute</span><b>85 von 200 mg</b></div>
    <div style="height:8px;background:var(--tint);margin-top:10px"><div style="height:100%;width:42.5%;background:var(--ac)"></div></div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:62px;padding:0 8px 28px;background:var(--card);border-top:var(--hair);display:grid;grid-template-columns:1fr 1fr 1.15fr 1.35fr .65fr;align-items:center;text-align:center;font-size:14px;color:var(--sub)">
    <b style="color:var(--ac);border-top:var(--rule);padding:17px 0">Heute</b><span>Woche</span><span style="background:var(--tint);color:var(--ink);padding:7px 0;border-radius:var(--radius)">Essen<br>prüfen</span><span>Werkzeuge</span><span>Ich</span>
  </nav>
</div>
```

### 1-b Heute – Tagesagenda: Der nächste reale Termin führt die Seite an, während eine senkrechte Wochenfalz den Entwicklungsstand vom untenliegenden Aktionsverzeichnis trennt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:49px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <div style="font:600 32px/1 var(--font-head)">Heute</div>
      <span style="font-size:15px;color:var(--sub)">Mo, 14. Dezember</span>
    </div>
    <div style="display:flex;align-items:center;border-top:var(--rule);border-bottom:var(--hair);margin-top:16px;padding:12px 0 14px">
      <div style="width:87px;color:var(--ac)">
        <div style="font:600 52px/1 var(--font-head)">17.</div>
        <div style="font-size:15px">Dezember</div>
      </div>
      <div style="padding-left:17px;border-left:var(--hair);flex:1">
        <div style="font-size:15px;color:var(--sub)">In drei Tagen</div>
        <b style="display:block;font-size:20px;margin-top:4px">Vorsorgetermin</b>
        <div style="margin-top:4px;font-size:17px">Donnerstag, 10:30</div>
      </div>
      <span style="font-size:25px;color:var(--ac2)">→</span>
    </div>
    <div style="display:flex;margin-top:17px;gap:22px">
      <div style="width:54px;font-size:14px;color:var(--sub);text-align:center;line-height:33px;border-right:var(--hair)">
        <div>Do 10</div>
        <div>Fr 11</div>
        <div>Sa 12</div>
        <div>So 13</div>
        <div style="background:var(--ac);color:var(--onac);font-weight:700;width:66px;clip-path:polygon(0 0,100% 0,85% 50%,100% 100%,0 100%);text-align:left;padding-left:5px">Mo 14</div>
        <div>Di 15</div>
        <div>Mi 16</div>
      </div>
      <div style="flex:1">
        <div style="display:flex;align-items:baseline;gap:13px">
          <b style="font:700 52px/1 var(--font-num);letter-spacing:-2px">23+4</b>
          <span style="font-size:17px">24. Woche</span>
        </div>
        <div style="margin-top:8px;font-size:16px;color:var(--sub)">115 Tage bis zum 8. April</div>
        <svg width="245" height="91" viewBox="0 0 245 91" style="display:block;margin:7px 0" aria-label="Maiskolben als Größenvergleich">
          <path fill="var(--ac)" d="M24 38Q37 14 189 14Q229 15 229 34Q226 53 191 55L53 61Q25 61 24 38Z"/>
          <path fill="var(--onac)" opacity=".4" d="M50 23l3 37h2l-3-37zm20-3 3 39h2l-3-39zm20-2 3 40h2l-3-40zm20-2 3 42h2l-3-42zm20-1 3 42h2l-3-42zm20-1 3 42h2l-3-42zm20 0 3 42h2l-3-42zm20 0 3 40h2l-3-40zm19 4 3 32h2l-3-32zM28 34l196-9v2L28 36zm0 14 197-9v2L28 50z"/>
          <path fill="var(--ok)" d="M5 64Q53 42 144 53Q51 76 5 64ZM16 62Q8 29 71 6Q34 33 57 56Z"/>
          <path fill="var(--sub)" d="M9 81h219v1H9zM9 74h2v8H9zm43 3h1v5h-1zm44 0h1v5h-1zm44 0h1v5h-1zm44 0h1v5h-1zm42-3h2v8h-2z"/>
        </svg>
        <b style="font-size:18px">Etwa ein Maiskolben</b>
        <div style="font-size:16px;color:var(--sub);margin-top:4px">ca. 29 cm lang · 600 g</div>
      </div>
    </div>
    <div style="margin-top:19px;background:var(--card);padding:13px 14px">
      <div style="display:flex;justify-content:space-between;font-size:17px"><b>Folsäure</b><span style="color:var(--ok)">✓ genommen</span></div>
      <div style="display:flex;justify-content:space-between;font-size:17px;margin-top:12px"><b>Jod</b><span style="color:var(--ac2)">Abhaken</span></div>
      <div style="border-top:var(--hair);margin-top:13px;padding-top:12px;display:flex;justify-content:space-between;font-size:16px"><span>Koffein heute</span><b>85 / 200 mg</b></div>
    </div>
    <div style="margin-top:20px;font-size:18px;font-weight:600">
      <div style="display:flex;justify-content:space-between;line-height:43px;border-top:var(--hair)"><span>Tritte zählen</span><span style="color:var(--ac2)">→</span></div>
      <div style="display:flex;justify-content:space-between;line-height:43px;border-top:var(--hair)"><span>Wehen messen</span><span style="color:var(--ac2)">→</span></div>
      <div style="display:flex;justify-content:space-between;line-height:43px;border-top:var(--hair)"><span>Gewicht eintragen</span><span style="color:var(--ac2)">→</span></div>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:62px;padding:0 8px 28px;background:var(--card);border-top:var(--hair);display:grid;grid-template-columns:1fr 1fr 1.15fr 1.35fr .65fr;align-items:center;text-align:center;font-size:14px;color:var(--sub)">
    <b style="color:var(--ac);border-top:var(--rule);padding:17px 0">Heute</b><span>Woche</span><span style="background:var(--tint);color:var(--ink);padding:7px 0;border-radius:var(--radius)">Essen<br>prüfen</span><span>Werkzeuge</span><span>Ich</span>
  </nav>
</div>
```

### 2-a Wehen-Timer – Messprotokoll: Ein waagerechtes Dauerdiagramm mit getrennten Startabständen, offenem Sicherheitshinweis und breitem Stoppknopf am unteren Rand ersetzt Kreistaste und einfache Verlaufstabelle.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 20px 0">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <span style="color:var(--ac2);font-size:16px">‹ Werkzeuge</span>
      <span style="font-size:15px;color:var(--sub)">39+2</span>
    </div>
    <div style="font:600 32px/1.15 var(--font-head);margin-top:13px">Wehen messen</div>
    <div style="margin:15px 0 19px;background:var(--card);padding:13px 14px;font-size:16px;line-height:1.35">
      <b style="color:var(--warn)">Sofort die Klinik anrufen</b>
      <div style="margin-top:4px">Bei Blutung, Fruchtwasserabgang oder starken Schmerzen. Bei starker Blutung oder akuter Gefahr: <b>112.</b></div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:20px">Letzte Wehen</b>
      <span style="font-size:15px;color:var(--ac2)">Verlauf</span>
    </div>
    <div style="display:grid;grid-template-columns:74px 1fr 83px;align-items:center;margin-top:12px;color:var(--sub);font-size:14px">
      <span>Beginn</span><span>Dauer</span><span style="text-align:right">Abstand¹</span>
    </div>
    <div style="font-size:17px;font-family:var(--font-num);font-variant-numeric:tabular-nums">
      <div style="display:grid;grid-template-columns:74px 1fr 83px;align-items:center;height:44px;border-bottom:var(--hair)">
        <span>09:36</span><div style="display:flex;align-items:center;gap:8px"><div style="height:12px;width:100px;background:var(--ac2)"></div><b>62 s</b></div><span style="text-align:right">6:10</span>
      </div>
      <div style="display:grid;grid-template-columns:74px 1fr 83px;align-items:center;height:44px;border-bottom:var(--hair)">
        <span>09:30</span><div style="display:flex;align-items:center;gap:8px"><div style="height:12px;width:94px;background:var(--ac2)"></div><b>58 s</b></div><span style="text-align:right">6:30</span>
      </div>
      <div style="display:grid;grid-template-columns:74px 1fr 83px;align-items:center;height:44px;border-bottom:var(--hair)">
        <span>09:24</span><div style="display:flex;align-items:center;gap:8px"><div style="height:12px;width:82px;background:var(--ac2)"></div><b>51 s</b></div><span style="text-align:right">–</span>
      </div>
    </div>
    <div style="color:var(--sub);font-size:14px;margin-top:8px">¹ Von Beginn zu Beginn, in Minuten:Sekunden.</div>
    <div style="font-size:16px;line-height:1.35;margin-top:18px">
      <b>5–1–1 ist eine Orientierung:</b> etwa alle 5 Minuten, je 1 Minute lang, seit 1 Stunde. Bei Unsicherheit früher anrufen.
    </div>
    <div style="margin-top:19px;display:flex;justify-content:space-between;align-items:end;border-top:var(--rule);padding-top:10px">
      <div>
        <div style="font-size:16px;color:var(--ac)">Aktuelle Wehe</div>
        <b style="font:700 63px/1.05 var(--font-num);letter-spacing:-2px;font-variant-numeric:tabular-nums">00:42</b>
      </div>
      <div style="font-size:15px;color:var(--sub);text-align:right;line-height:1.4;padding-bottom:5px">Start 09:42<br>Abstand 5:40</div>
    </div>
  </div>
  <div style="position:absolute;bottom:107px;left:20px;right:20px;background:var(--ac);color:var(--onac);border-radius:var(--radius);height:77px;display:flex;align-items:center;justify-content:center;gap:15px;font-weight:700;font-size:23px">
    <span style="width:19px;height:19px;background:var(--onac)"></span>Wehe beenden
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:62px;padding:0 8px 28px;background:var(--card);border-top:var(--hair);display:grid;grid-template-columns:1fr 1fr 1.15fr 1.35fr .65fr;align-items:center;text-align:center;font-size:14px;color:var(--sub)">
    <span>Heute</span><span>Woche</span><span style="background:var(--tint);color:var(--ink);padding:7px 0;border-radius:var(--radius)">Essen<br>prüfen</span><b style="color:var(--ac);border-top:var(--rule);padding:17px 0">Werkzeuge</b><span>Ich</span>
  </nav>
</div>
```

### 2-b Wehen-Timer – Zeitfenster: Eine asymmetrische Live-Anzeige und eine maßstäbliche Zeitachse zeigen das Messgeschehen gemeinsam, darunter liegen Sicherheitstext und ein zweigeteilter Aktionsbalken.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 20px 0">
    <div style="display:flex;justify-content:space-between;font-size:16px;align-items:center">
      <span style="color:var(--ac2)">‹ Werkzeuge</span>
      <span style="color:var(--sub)">39+2</span>
    </div>
    <div style="margin-top:22px;border-left:var(--rule);padding-left:15px">
      <div style="font-size:19px;font-weight:600">Wehe seit 09:42 Uhr</div>
      <div style="font:700 86px/1.08 var(--font-num);font-variant-numeric:tabular-nums;letter-spacing:-4px">00:42</div>
      <div style="font-size:17px;color:var(--sub)">5:40 Min. seit dem vorigen Beginn</div>
    </div>
    <div style="margin-top:25px;display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:19px">Letzte 20 Minuten</b>
      <span style="color:var(--ac2);font-size:15px">Alle Einträge</span>
    </div>
    <div style="margin-top:16px;font-family:var(--font-num);font-size:14px">
      <div style="position:relative;height:66px;background:var(--card);border-bottom:var(--hair)">
        <div style="position:absolute;left:5%;bottom:0;width:4.25%;height:35px;background:var(--ac2)"></div>
        <div style="position:absolute;left:37.5%;bottom:0;width:4.83%;height:35px;background:var(--ac2)"></div>
        <div style="position:absolute;left:68.33%;bottom:0;width:5.17%;height:35px;background:var(--ac2)"></div>
        <div style="position:absolute;right:0;bottom:0;width:3.5%;height:35px;background:var(--ac)"></div>
        <span style="position:absolute;left:3%;top:7px">51 s</span>
        <span style="position:absolute;left:35%;top:7px">58 s</span>
        <span style="position:absolute;left:66%;top:7px">62 s</span>
        <b style="position:absolute;right:2%;top:7px;color:var(--ac)">42 s</b>
      </div>
      <div style="display:flex;justify-content:space-between;margin-top:6px;color:var(--sub)">
        <span>09:23</span><span>09:33</span><span>09:43</span>
      </div>
      <div style="display:flex;gap:20px;margin-top:12px">
        <span style="color:var(--ac2)">Beendete Wehen</span>
        <b style="color:var(--ac)">Laufende Wehe</b>
      </div>
    </div>
    <div style="margin-top:21px;border-top:var(--hair);padding-top:13px;font-size:16px;line-height:1.4">
      <b>Wann die Klinik anrufen?</b>
      <div style="margin-top:5px">5–1–1 als Faustregel: alle 5 Minuten, etwa 1 Minute lang, seit 1 Stunde. Die Absprache mit Ihrer Klinik geht vor.</div>
    </div>
    <div style="margin-top:15px;padding:12px 14px;background:var(--card);font-size:16px;line-height:1.35">
      <b style="color:var(--warn)">Nicht auf die Faustregel warten.</b>
      <div style="margin-top:4px">Bei Blutung, Fruchtwasserabgang oder starken Schmerzen sofort die Klinik anrufen. Bei akuter Gefahr: <b>112.</b></div>
    </div>
  </div>
  <div style="position:absolute;left:0;right:0;bottom:106px;background:var(--ac);color:var(--onac);display:flex;align-items:center;height:75px">
    <div style="padding:0 20px;font:700 26px var(--font-num)">00:42</div>
    <div style="font-size:23px;font-weight:700;flex:1;text-align:center;padding-right:19px">Wehe beenden</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:62px;padding:0 8px 28px;background:var(--card);border-top:var(--hair);display:grid;grid-template-columns:1fr 1fr 1.15fr 1.35fr .65fr;align-items:center;text-align:center;font-size:14px;color:var(--sub)">
    <span>Heute</span><span>Woche</span><span style="background:var(--tint);color:var(--ink);padding:7px 0;border-radius:var(--radius)">Essen<br>prüfen</span><b style="color:var(--ac);border-top:var(--rule);padding:17px 0">Werkzeuge</b><span>Ich</span>
  </nav>
</div>
```

### 3-a Woche – Lesebogen: Eine redaktionelle Doppelschlagzeile eröffnet vier unterschiedlich gesetzte Lesebereiche, während die Wochenwahl als blätterbare Fußzeile statt als horizontale Kopfleiste erscheint.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 21px 0">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <b style="font-size:18px;color:var(--ac)">24. Woche</b>
      <span style="font-size:15px;color:var(--sub)">23+0 bis 23+6</span>
    </div>
    <div style="font:600 38px/1.05 var(--font-head);margin:18px 0 12px;letter-spacing:-.7px">Was von außen<br>ankommt</div>
    <div style="display:flex;align-items:center;gap:13px;font-size:16px;color:var(--sub);border-bottom:var(--hair);padding-bottom:15px">
      <span>10.–16. Dezember</span><span>·</span><span>2. Trimester</span>
    </div>
    <div style="margin-top:18px">
      <b style="font-size:19px">Ihr Baby</b>
      <div style="font-size:17px;line-height:1.38;margin-top:6px">Das Gehör entwickelt sich weiter. Manche Geräusche von außen können Ihr Baby bereits erreichen – gedämpft durch Ihren Körper und das Fruchtwasser.</div>
      <div style="font-size:15px;color:var(--sub);margin-top:8px">Ungefähr 29 cm und 600 g. Das sind Richtwerte.</div>
    </div>
    <div style="margin-top:20px;padding:13px 0 13px 15px;border-left:var(--rule)">
      <div style="font-size:15px;color:var(--ac);font-weight:700">Meilenstein</div>
      <div style="font:600 23px/1.2 var(--font-head);margin-top:5px">Auch Ihre Stimme ist Teil seiner Klangwelt.</div>
    </div>
    <div style="margin-top:18px">
      <b style="font-size:19px">Ihr Körper</b>
      <div style="font-size:17px;line-height:1.38;margin-top:6px">Der wachsende Bauch verändert Ihre Haltung. Vielleicht spüren Sie das besonders nach langem Sitzen im Rücken.</div>
    </div>
    <div style="margin-top:19px;background:var(--card);padding:14px 15px">
      <b style="font-size:17px;color:var(--ac2)">Für die nächste Vorsorge</b>
      <div style="font-size:17px;line-height:1.35;margin-top:5px">Notieren Sie, was Sie beim nächsten Termin fragen möchten.</div>
    </div>
  </div>
  <div style="position:absolute;bottom:107px;left:20px;right:20px;border-top:var(--hair);height:53px;display:flex;justify-content:space-between;align-items:center;font-size:17px">
    <b style="color:var(--ac2)">‹ Woche 23</b>
    <span style="font-size:15px;color:var(--sub)">Alle 4–42</span>
    <b style="color:var(--ac2)">Woche 25 ›</b>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:62px;padding:0 8px 28px;background:var(--card);border-top:var(--hair);display:grid;grid-template-columns:1fr 1fr 1.15fr 1.35fr .65fr;align-items:center;text-align:center;font-size:14px;color:var(--sub)">
    <span>Heute</span><b style="color:var(--ac);border-top:var(--rule);padding:17px 0">Woche</b><span style="background:var(--tint);color:var(--ink);padding:7px 0;border-radius:var(--radius)">Essen<br>prüfen</span><span>Werkzeuge</span><span>Ich</span>
  </nav>
</div>
```

### 3-b Woche – Randregister: Ein senkrechtes Wochenregister am linken Seitenrand begleitet eine nach Meilenstein, Entwicklung, Körper und Tätigkeit gegliederte schmale Lesespalte.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <div style="font:600 31px/1.15 var(--font-head)">Die 24. Woche</div>
      <span style="color:var(--ac2);font-size:16px">Alle 4–42</span>
    </div>
    <div style="font-size:16px;color:var(--sub);margin-top:8px">23+0 bis 23+6 · heute 23+4</div>
  </div>
  <div style="display:flex;margin-top:22px;gap:20px;padding-right:20px">
    <div style="width:64px;flex-shrink:0;background:var(--card);text-align:center;color:var(--sub);font:500 20px/57px var(--font-num)">
      <div style="color:var(--ac2);font-size:25px">↑</div>
      <div>21</div>
      <div>22</div>
      <div>23</div>
      <div style="width:72px;background:var(--ac);color:var(--onac);font-weight:700;clip-path:polygon(0 0,100% 0,88% 50%,100% 100%,0 100%)">24</div>
      <div>25</div>
      <div>26</div>
      <div>27</div>
      <div style="color:var(--ac2);font-size:25px">↓</div>
    </div>
    <div style="flex:1">
      <div style="font-size:15px;color:var(--ac);font-weight:700">MEILENSTEIN</div>
      <div style="font:600 29px/1.12 var(--font-head);margin-top:7px">Die Welt wird hörbar.</div>
      <div style="font-size:17px;line-height:1.4;margin-top:10px">Geräusche von außen können Ihr Baby jetzt erreichen.</div>
      <div style="border-top:var(--hair);margin-top:19px;padding-top:15px">
        <b style="font-size:19px">Ihr Baby</b>
        <div style="font-size:17px;line-height:1.4;margin-top:5px">Die Lunge entwickelt sich weiter. Ihr Baby übt unter anderem das Schlucken.</div>
        <div style="font-size:16px;color:var(--sub);margin-top:8px">ca. 29 cm · 600 g</div>
      </div>
      <div style="border-top:var(--hair);margin-top:17px;padding-top:14px">
        <b style="font-size:19px">Ihr Körper</b>
        <div style="font-size:17px;line-height:1.4;margin-top:5px">Langes Sitzen kann den Rücken belasten. Wechseln Sie zwischendurch die Haltung.</div>
      </div>
      <div style="margin-top:18px;border-left:var(--rule);padding-left:13px">
        <b style="font-size:17px;color:var(--ac)">Diese Woche</b>
        <div style="font-size:17px;line-height:1.35;margin-top:5px">Fragen für die Vorsorge am Donnerstag sammeln.</div>
        <div style="color:var(--ac2);font-size:16px;margin-top:10px">Zum Termin →</div>
      </div>
    </div>
  </div>
  <div style="position:absolute;left:84px;right:20px;bottom:113px;border-top:var(--hair);padding-top:12px;font-size:15px;color:var(--sub)">10.–16. Dezember · 2. Trimester</div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:62px;padding:0 8px 28px;background:var(--card);border-top:var(--hair);display:grid;grid-template-columns:1fr 1fr 1.15fr 1.35fr .65fr;align-items:center;text-align:center;font-size:14px;color:var(--sub)">
    <span>Heute</span><b style="color:var(--ac);border-top:var(--rule);padding:17px 0">Woche</b><span style="background:var(--tint);color:var(--ink);padding:7px 0;border-radius:var(--radius)">Essen<br>prüfen</span><span>Werkzeuge</span><span>Ich</span>
  </nav>
</div>
```

### 4-a Werkzeuge – Sachregister: Ein durchgehendes, nach Aufgaben geordnetes Verzeichnis mit funktionalen Zwischenüberschriften ersetzt Kachelraster, Symbolkreise und die künstliche Trennung in kostenlose und kostenpflichtige Werkzeuge.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 20px 0">
    <div style="font:600 33px/1.1 var(--font-head)">Werkzeuge</div>
    <div style="margin-top:15px;display:flex;align-items:center;gap:12px">
      <b style="font-size:15px;color:var(--ac)">Messen und festhalten</b><div style="flex:1;border-top:var(--hair)"></div>
    </div>
    <div style="font-size:18px;line-height:44px">
      <div style="display:flex;justify-content:space-between"><b>Tritte zählen</b><span style="color:var(--ac2)">Starten</span></div>
      <div style="display:flex;justify-content:space-between"><b>Wehen messen</b><span style="color:var(--ac2)">Starten</span></div>
      <div style="display:flex;justify-content:space-between"><span>Gewicht &amp; Blutdruck</span><span style="font-size:15px;color:var(--sub)">Eintragen</span></div>
      <div>Beschwerden</div>
    </div>
    <div style="margin-top:12px;display:flex;align-items:center;gap:12px">
      <b style="font-size:15px;color:var(--ac)">Vorbereiten</b><div style="flex:1;border-top:var(--hair)"></div>
    </div>
    <div style="font-size:18px;line-height:44px">
      <div style="display:flex;justify-content:space-between"><span>Termine &amp; Erinnerungen</span><span style="font-size:15px;color:var(--sub)">17. Dez.</span></div>
      <div>Kliniktasche</div>
      <div style="display:flex;justify-content:space-between"><span>Geburtsplan</span><b style="color:var(--ac2);font-size:15px">Plus</b></div>
      <div style="display:flex;justify-content:space-between"><span>Namen</span><b style="color:var(--ac2);font-size:15px">Plus</b></div>
    </div>
    <div style="margin-top:12px;display:flex;align-items:center;gap:12px">
      <b style="font-size:15px;color:var(--ac)">Essen nachschlagen</b><div style="flex:1;border-top:var(--hair)"></div>
    </div>
    <div style="font-size:18px;line-height:44px">
      <div>Lebensmittel-Liste</div>
      <div>Geprüftes Essen</div>
    </div>
    <div style="margin-top:12px;display:flex;align-items:center;gap:12px">
      <b style="font-size:15px;color:var(--ac)">Aufbewahren und teilen</b><div style="flex:1;border-top:var(--hair)"></div>
    </div>
    <div style="font-size:18px;line-height:44px">
      <div style="display:flex;justify-content:space-between"><span>Bauchfotos</span><b style="color:var(--ac2);font-size:15px">Plus</b></div>
      <div style="display:flex;justify-content:space-between"><span>Bericht als PDF</span><b style="color:var(--ac2);font-size:15px">Plus</b></div>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:62px;padding:0 8px 28px;background:var(--card);border-top:var(--hair);display:grid;grid-template-columns:1fr 1fr 1.15fr 1.35fr .65fr;align-items:center;text-align:center;font-size:14px;color:var(--sub)">
    <span>Heute</span><span>Woche</span><span style="background:var(--tint);color:var(--ink);padding:7px 0;border-radius:var(--radius)">Essen<br>prüfen</span><b style="color:var(--ac);border-top:var(--rule);padding:17px 0">Werkzeuge</b><span>Ich</span>
  </nav>
</div>
```

### 4-b Werkzeuge – Griffleiste: Ein zweispaltiger Index mit schmalen Sachgebietsmarken und einer dauerhaft erreichbaren Messleiste am unteren Rand ersetzt die gleichgewichteten Funktionskacheln und die Premium-Liste.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 20px 0">
    <div style="font:600 33px/1.1 var(--font-head)">Werkzeuge</div>
    <div style="font-size:15px;color:var(--sub);margin-top:7px">Messen, planen und nachschlagen</div>
    <div style="display:grid;grid-template-columns:89px 1fr;border-top:var(--hair);margin-top:23px;padding:10px 0">
      <b style="color:var(--ac);font-size:15px;padding-top:12px">Körper</b>
      <div style="font-size:17px;line-height:45px">
        <div>Gewicht &amp; Blutdruck</div>
        <div>Beschwerden</div>
        <div style="display:flex;justify-content:space-between"><span>Bauchfotos</span><b style="font-size:14px;color:var(--ac2)">Plus</b></div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:89px 1fr;border-top:var(--hair);padding:10px 0">
      <b style="color:var(--ac);font-size:15px;padding-top:12px">Planung</b>
      <div style="font-size:17px;line-height:45px">
        <div>Termine mit Erinnerung</div>
        <div>Kliniktasche</div>
        <div style="display:flex;justify-content:space-between"><span>Geburtsplan</span><b style="font-size:14px;color:var(--ac2)">Plus</b></div>
        <div style="display:flex;justify-content:space-between"><span>Namen</span><b style="font-size:14px;color:var(--ac2)">Plus</b></div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:89px 1fr;border-top:var(--hair);padding:10px 0">
      <b style="color:var(--ac);font-size:15px;padding-top:12px">Essen</b>
      <div style="font-size:17px;line-height:45px">
        <div>Lebensmittel-Liste</div>
        <div>Geprüftes Essen</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:89px 1fr;border-top:var(--hair);padding:10px 0">
      <b style="color:var(--ac);font-size:15px;padding-top:12px">Export</b>
      <div style="font-size:17px;line-height:45px;display:flex;justify-content:space-between"><span>Bericht als PDF</span><b style="font-size:14px;color:var(--ac2)">Plus</b></div>
    </div>
  </div>
  <div style="position:absolute;left:0;right:0;bottom:91px;background:var(--card);border-top:var(--rule);padding:13px 20px 16px">
    <div style="font-size:14px;color:var(--sub);margin-bottom:9px">Direkt starten · kostenlos</div>
    <div style="display:flex;align-items:center;font-weight:700;font-size:18px">
      <div style="flex:1;padding:12px 0;color:var(--ac2)">Tritte zählen →</div>
      <div style="flex:1;padding:12px 0;text-align:center;color:var(--onac);background:var(--ac);border-radius:var(--radius)">Wehen messen</div>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:62px;padding:0 8px 28px;background:var(--card);border-top:var(--hair);display:grid;grid-template-columns:1fr 1fr 1.15fr 1.35fr .65fr;align-items:center;text-align:center;font-size:14px;color:var(--sub)">
    <span>Heute</span><span>Woche</span><span style="background:var(--tint);color:var(--ink);padding:7px 0;border-radius:var(--radius)">Essen<br>prüfen</span><b style="color:var(--ac);border-top:var(--rule);padding:17px 0">Werkzeuge</b><span>Ich</span>
  </nav>
</div>
```

### 5-a Ich – Terminbogen: Der errechnete Termin bildet den persönlichen Seitenkopf, darunter folgen unmittelbar bearbeitbare Angaben und erst im unteren Drittel ein sachliches Plus-Angebot ohne Kontodarstellung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:23px">Ich</b>
      <span style="color:var(--sub);font-size:15px">Ohne Konto</span>
    </div>
    <div style="margin-top:21px;border-left:var(--rule);padding-left:14px">
      <div style="font-size:15px;color:var(--sub)">Errechneter Termin</div>
      <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:5px">
        <span style="font:600 34px/1.15 var(--font-head)">8. April 2027</span>
        <span style="color:var(--ac2);font-size:16px">Ändern</span>
      </div>
    </div>
    <div style="margin-top:22px;font-size:17px">
      <div style="border-top:var(--hair);display:flex;align-items:center;justify-content:space-between;height:51px">
        <span>Ernährung</span><span style="color:var(--ac2)">Mischkost ›</span>
      </div>
      <div style="border-top:var(--hair);display:flex;align-items:center;justify-content:space-between;height:51px">
        <span>Toxoplasmose-Schutz</span><span style="color:var(--ac2)">Unbekannt ›</span>
      </div>
      <div style="border-top:var(--hair);display:flex;align-items:center;justify-content:space-between;height:51px">
        <span>Erinnerungen</span><span style="color:var(--ac2)">08:00 Uhr ›</span>
      </div>
      <div style="border-top:var(--hair);border-bottom:var(--hair);display:flex;align-items:center;justify-content:space-between;height:51px">
        <span>Sprache</span><span style="color:var(--ac2)">Deutsch ›</span>
      </div>
    </div>
    <div style="margin-top:19px;padding:15px;background:var(--card)">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:22px">Plus</b>
        <b style="font-size:16px;color:var(--ac2)">Ansehen →</b>
      </div>
      <div style="font-size:16px;line-height:1.35;margin-top:6px">Geburtsplan, Namen, Bauchfotos und PDF-Berichte.</div>
      <div style="font-size:17px;font-weight:700;color:var(--ac);margin-top:10px">7 Tage gratis für Berechtigte</div>
      <div style="font-size:16px;line-height:1.35;margin-top:4px">Danach 29,99 €/Jahr oder 5,99 €/Monat, je nach Auswahl.</div>
      <div style="font-size:14px;line-height:1.35;color:var(--sub);margin-top:8px">Woche, Tritte, Wehen, Werte und Termine bleiben kostenlos.</div>
    </div>
    <div style="margin-top:17px;font-size:15px;color:var(--sub)">Ihre Angaben bleiben auf diesem iPhone.</div>
    <div style="margin-top:15px;border-top:var(--hair);padding-top:15px;font-size:17px;color:var(--warn)">Schwangerschaft in der App beenden …</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:62px;padding:0 8px 28px;background:var(--card);border-top:var(--hair);display:grid;grid-template-columns:1fr 1fr 1.15fr 1.35fr .65fr;align-items:center;text-align:center;font-size:14px;color:var(--sub)">
    <span>Heute</span><span>Woche</span><span style="background:var(--tint);color:var(--ink);padding:7px 0;border-radius:var(--radius)">Essen<br>prüfen</span><span>Werkzeuge</span><b style="color:var(--ac);border-top:var(--rule);padding:17px 0">Ich</b>
  </nav>
</div>
```

### 5-b Ich – Persönlicher Satzspiegel: Ein datenschutzorientierter Titel, zweizeilige persönliche Angaben und ein eigener Preisvergleich am Seitenende ersetzen Avatar, Werbebanner und gruppierte Einstellkarten.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 20px 0">
    <div style="font:600 32px/1.1 var(--font-head)">Meine Angaben</div>
    <div style="color:var(--sub);font-size:16px;line-height:1.35;margin-top:9px">Kein Konto. Ihre Angaben bleiben auf diesem iPhone.</div>
    <div style="margin-top:21px;display:flex;align-items:center;justify-content:space-between;border-top:var(--hair);padding-top:12px">
      <div>
        <div style="font-size:15px;color:var(--sub)">Errechneter Termin</div>
        <b style="font-size:21px;display:block;margin-top:4px">Donnerstag, 8. April 2027</b>
      </div>
      <span style="font-size:22px;color:var(--ac2)">›</span>
    </div>
    <div style="margin-top:14px;display:flex;justify-content:space-between;align-items:center;border-top:var(--hair);padding-top:12px">
      <div>
        <div style="font-size:15px;color:var(--sub)">Ernährung</div>
        <div style="font-size:18px;margin-top:4px">Mischkost</div>
      </div>
      <span style="font-size:16px;color:var(--ac2)">Bearbeiten</span>
    </div>
    <div style="margin-top:14px;display:flex;justify-content:space-between;align-items:center;border-top:var(--hair);padding-top:12px">
      <div>
        <div style="font-size:15px;color:var(--sub)">Toxoplasmose-Schutz</div>
        <div style="font-size:18px;margin-top:4px">Status unbekannt</div>
      </div>
      <span style="font-size:16px;color:var(--ac2)">Bearbeiten</span>
    </div>
    <div style="margin-top:20px;border-top:var(--hair);border-bottom:var(--hair);font-size:17px">
      <div style="display:flex;justify-content:space-between;align-items:center;height:46px"><span>Erinnerungen</span><span style="color:var(--ac2)">Täglich, 08:00 ›</span></div>
      <div style="display:flex;justify-content:space-between;align-items:center;height:46px"><span>Sprache</span><span style="color:var(--ac2)">Deutsch ›</span></div>
    </div>
    <div style="margin-top:18px;display:flex;align-items:baseline;justify-content:space-between">
      <b style="font-size:20px">Plus entdecken</b>
      <b style="font-size:16px;color:var(--ac2)">Details →</b>
    </div>
    <div style="font-size:15px;color:var(--sub);margin-top:6px;line-height:1.3">Geburtsplan, Namen, Bauchfotos und PDF.</div>
    <div style="display:flex;gap:23px;align-items:baseline;margin-top:11px">
      <div><b style="font-size:23px;color:var(--ac)">29,99 €</b><span style="font-size:15px"> / Jahr</span></div>
      <div><b style="font-size:20px">5,99 €</b><span style="font-size:15px"> / Monat</span></div>
    </div>
    <div style="font-size:15px;line-height:1.35;margin-top:8px">Für Berechtigte 7 Tage gratis, danach der gewählte Preis.</div>
    <div style="font-size:14px;line-height:1.35;margin-top:7px;color:var(--sub)">Gratis bleiben Woche, Tritte, Wehen, Werte und Termine.</div>
  </div>
  <div style="position:absolute;left:20px;right:20px;bottom:108px;border-top:var(--hair);padding-top:15px;font-size:17px;color:var(--warn)">Schwangerschaft in der App beenden …</div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:62px;padding:0 8px 28px;background:var(--card);border-top:var(--hair);display:grid;grid-template-columns:1fr 1fr 1.15fr 1.35fr .65fr;align-items:center;text-align:center;font-size:14px;color:var(--sub)">
    <span>Heute</span><span>Woche</span><span style="background:var(--tint);color:var(--ink);padding:7px 0;border-radius:var(--radius)">Essen<br>prüfen</span><span>Werkzeuge</span><b style="color:var(--ac);border-top:var(--rule);padding:17px 0">Ich</b>
  </nav>
</div>
```

### 6-a Essen prüfen – Zutatenprotokoll: Ein priorisiertes Einzelurteil mit Begründungen, getrennten Erkennungssicherheiten und Quellen ersetzt die Suche, den Artikelaufmacher und die Kategorien des Vergleichsbildes.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 20px 0">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <span style="font-size:16px;color:var(--ac2)">‹ Neues Foto</span>
      <span style="font-size:15px;color:var(--sub)">Foto vom Teller</span>
    </div>
    <div style="font:600 31px/1.1 var(--font-head);margin-top:16px">Brot mit Lachs und Ei</div>
    <div style="margin-top:15px;padding:12px 14px;background:var(--card);border-left:var(--rule)">
      <b style="font-size:19px;color:var(--warn)">Lachs zuerst klären</b>
      <div style="font-size:16px;line-height:1.35;margin-top:5px">Schätzung aus dem Foto, kann sich irren. Zutaten und Zubereitung bitte prüfen.</div>
    </div>
    <div style="margin-top:19px;display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:20px">3 erkannte Zutaten</b>
      <span style="font-size:15px;color:var(--ac2)">Korrigieren</span>
    </div>
    <div style="margin-top:10px;border-top:var(--hair);padding:12px 0">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:19px">Räucherlachs?</b>
        <b style="font-size:17px;color:var(--warn)">Lieber nicht</b>
      </div>
      <div style="font-size:16px;line-height:1.35;margin-top:6px">Kalt geräucherter Fisch kann Listerien enthalten. Nur ausreichend erhitzt essen.</div>
      <div style="display:flex;justify-content:space-between;margin-top:8px;font-size:14px">
        <span style="color:var(--sub)">Fotoerkennung: unsicher</span><span style="color:var(--ac2)">Quelle 1 ↗</span>
      </div>
    </div>
    <div style="border-top:var(--hair);padding:12px 0">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:19px">Ei</b>
        <b style="font-size:17px;color:var(--warn)">Mit Vorsicht</b>
      </div>
      <div style="font-size:16px;line-height:1.35;margin-top:6px">Eiweiß und Eigelb sollten fest sein. Das lässt sich hier nicht sicher erkennen.</div>
      <div style="display:flex;justify-content:space-between;margin-top:8px;font-size:14px">
        <span style="color:var(--sub)">Fotoerkennung: hoch</span><span style="color:var(--ac2)">Quelle 1 ↗</span>
      </div>
    </div>
    <div style="border-top:var(--hair);padding:12px 0">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:19px">Brot</b>
        <b style="font-size:17px;color:var(--ok)">Passt</b>
      </div>
      <div style="font-size:16px;line-height:1.35;margin-top:6px">Durchgebackenes Brot ist grundsätzlich geeignet. Beläge separat prüfen.</div>
      <div style="display:flex;justify-content:space-between;margin-top:8px;font-size:14px">
        <span style="color:var(--sub)">Fotoerkennung: hoch</span><span style="color:var(--ac2)">Quelle 2 ↗</span>
      </div>
    </div>
    <div style="font-size:14px;color:var(--sub);line-height:1.4;border-top:var(--hair);padding-top:9px">1 · BfR: Schutz vor Lebensmittelinfektionen<br>2 · Gesund ins Leben: Ernährung in der Schwangerschaft</div>
  </div>
  <div style="position:absolute;left:20px;right:20px;bottom:106px;background:var(--tint);color:var(--ac2);height:51px;line-height:51px;text-align:center;border-radius:var(--radius);font-size:18px;font-weight:700">+ Zutat ergänzen</div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:62px;padding:0 8px 28px;background:var(--card);border-top:var(--hair);display:grid;grid-template-columns:1fr 1fr 1.15fr 1.35fr .65fr;align-items:center;text-align:center;font-size:14px;color:var(--sub)">
    <span>Heute</span><span>Woche</span><b style="background:var(--ac);color:var(--onac);padding:7px 0;border-radius:var(--radius)">Essen<br>prüfen</b><span>Werkzeuge</span><span>Ich</span>
  </nav>
</div>
```

### 6-b Essen prüfen – Entscheidungsblatt: Eine konkrete Rückfrage zur nicht erkennbaren Zubereitung führt durch das Ergebnis, während die übrigen Zutaten als kompaktes Prüfverzeichnis und nicht als Artikel erscheinen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:48px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:20px">Essen prüfen</b>
      <span style="color:var(--ac2);font-size:16px">Neues Foto</span>
    </div>
    <div style="font-size:15px;color:var(--sub);margin-top:12px;line-height:1.4">Schätzung aus dem Foto, kann sich irren. Drei vermutete Zutaten auf Ihrem Teller.</div>
    <div style="margin-top:17px;border-top:var(--rule);padding-top:14px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:17px;color:var(--warn)">Lachs · vorerst lieber nicht</b>
        <span style="color:var(--sub);font-size:14px">Unsicher</span>
      </div>
      <div style="font:600 31px/1.12 var(--font-head);margin-top:9px">Wurde der Lachs durchgegart?</div>
      <div style="font-size:16px;line-height:1.4;margin-top:10px">Das Foto zeigt die Zubereitung nicht. Roher oder kalt geräucherter Fisch kann Listerien enthalten.</div>
      <div style="display:grid;grid-template-columns:1fr 1fr;gap:8px;margin-top:14px;font-size:16px;font-weight:600">
        <div style="padding:14px 5px;text-align:center;background:var(--tint);color:var(--ac2);border-radius:var(--radius)">Ja, durchgegart</div>
        <div style="padding:14px 5px;text-align:center;background:var(--tint);color:var(--ac2);border-radius:var(--radius)">Nein</div>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;height:44px">
        <span style="font-size:16px;color:var(--ac2)">Weiß ich nicht</span>
        <span style="font-size:14px;color:var(--sub)">Quelle: BfR ↗</span>
      </div>
    </div>
    <div style="margin-top:9px;background:var(--card);padding:13px 15px">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:19px">Ei</b>
        <b style="font-size:17px;color:var(--warn)">Mit Vorsicht</b>
      </div>
      <div style="font-size:16px;line-height:1.35;margin-top:5px">Nur essen, wenn Eiweiß und Eigelb fest sind.</div>
      <div style="display:flex;justify-content:space-between;font-size:14px;color:var(--sub);margin-top:7px">
        <span>Erkennung: hoch</span><span style="color:var(--ac2)">BfR ↗</span>
      </div>
      <div style="border-top:var(--hair);margin:13px 0"></div>
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:19px">Brot</b>
        <b style="font-size:17px;color:var(--ok)">Passt</b>
      </div>
      <div style="font-size:16px;line-height:1.35;margin-top:5px">Durchgebacken grundsätzlich geeignet.</div>
      <div style="display:flex;justify-content:space-between;font-size:14px;color:var(--sub);margin-top:7px">
        <span>Erkennung: hoch</span><span style="color:var(--ac2)">Gesund ins Leben ↗</span>
      </div>
    </div>
    <div style="font-size:14px;color:var(--sub);margin-top:13px;line-height:1.35">Die Erkennung beschreibt das Foto, nicht die Sicherheit des Essens.</div>
  </div>
  <div style="position:absolute;bottom:106px;left:20px;right:20px;border-top:var(--hair);height:51px;display:flex;justify-content:space-between;align-items:center;font-size:17px;color:var(--ac2)">
    <b>+ Zutat ergänzen</b><span>Korrigieren</span>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:62px;padding:0 8px 28px;background:var(--card);border-top:var(--hair);display:grid;grid-template-columns:1fr 1fr 1.15fr 1.35fr .65fr;align-items:center;text-align:center;font-size:14px;color:var(--sub)">
    <span>Heute</span><span>Woche</span><b style="background:var(--ac);color:var(--onac);padding:7px 0;border-radius:var(--radius)">Essen<br>prüfen</b><span>Werkzeuge</span><span>Ich</span>
  </nav>
</div>
```

**Wichtige Grenze der beiden Essensentwürfe:** BfR und Gesund ins Leben sind reale fachliche Anlaufstellen. Die angezeigten Quellenbezeichnungen sind redaktionelle Kurzbezeichnungen für den Entwurf, keine von mir verifizierten Einzelnachweise. Auch die Erkennungsstufen sind illustrative Beispielzustände, keine gemessenen Modellleistungen. Für die Veröffentlichung muss jede einzelne Entscheidungsregel mit einem tatsächlich geprüften, datierten Nachweis hinterlegt sein.

## 3. Empfehlung je Bildschirm

**Im Auftrag fehlen die Definitionen von A–F.** Angegeben sind nur die Gewichte. Ich erfinde deshalb keine angeblich vorgegebene Bewertungsmatrix, sondern verwende folgende ausdrücklich eigene Arbeitsdefinition. Falls andernorts eine verbindliche Definition existiert, muss die Bewertung damit neu vorgenommen werden.

| Kriterium | Gewicht | Meine Arbeitsdefinition |
|---|---:|---|
| A | 25 % | Aufgabenerfüllung und Geschwindigkeit bis zur wichtigsten Handlung |
| B | 20 % | Lesbarkeit, geringe kognitive Belastung, Nachtbedienung |
| C | 15 % | Strukturelle Eigenständigkeit gegenüber dem Marktführer |
| D | 10 % | Wiedererkennbarkeit und gestalterische Qualität |
| E | 20 % | Vertrauen, inhaltliche Sicherheit, Vollständigkeit und faire Monetarisierung |
| F | 10 % | Umsetzbarkeit, Übersetzbarkeit und Anpassbarkeit an größere Schrift |

### 3.1 Gewichtete Bewertung

Bewertungen von 1 bis 10. **Sämtliche Einzelnoten sind meine fachlichen Schätzungen**, keine Messwerte. Die gewichteten Ergebnisse sind daraus berechnet.

| Bildschirm | Variante | A | B | C | D | E | F | Gesamt / 10 |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Heute | **1-a** | 9 | 9 | 9 | 10 | 9 | 8 | **9,00** |
| | 1-b | 8 | 8 | 10 | 9 | 9 | 7 | 8,50 |
| Wehen-Timer | **2-a** | 10 | 9 | 9 | 8 | 9 | 9 | **9,15** |
| | 2-b | 9 | 8 | 10 | 9 | 8 | 7 | 8,55 |
| Woche | **3-a** | 9 | 9 | 9 | 9 | 9 | 9 | **9,00** |
| | 3-b | 8 | 7 | 10 | 9 | 9 | 6 | 8,20 |
| Werkzeuge | **4-a** | 9 | 9 | 8 | 8 | 10 | 9 | **8,95** |
| | 4-b | 9 | 8 | 10 | 9 | 9 | 7 | 8,75 |
| Ich | **5-a** | 9 | 9 | 8 | 9 | 9 | 8 | **8,75** |
| | 5-b | 8 | 8 | 9 | 8 | 9 | 8 | 8,35 |
| Essen prüfen | 6-a | 9 | 8 | 10 | 8 | 8 | 9 | 8,65 |
| | **6-b** | 9 | 9 | 10 | 9 | 10 | 8 | **9,25** |

### 3.2 Begründung nach A–F

| Bildschirm | Empfehlung | A – Aufgabe | B – Lesbarkeit | C – Eigenständigkeit | D – Marke | E – Vertrauen | F – Umsetzung |
|---|---|---|---|---|---|---|---|
| Heute | **1-a** | Schwangerschaftsstand sofort erkennbar; Termin und Schnellwege folgen logisch. | Größter Wert eindeutig, keine seitliche Lesespalte. | Tagesfalz und Naturmaß statt zentraler Baby-Grafik. | Stärkste Kombination der beiden eigenen Markenzeichen. | Richtwerte und Termin klar getrennt. | Besser lokalisierbar als die senkrechte Tagesagenda. |
| Wehen-Timer | **2-a** | Große Stopptaste in Daumennähe. | Dauer und Abstand ohne Interpretation einer Zeitachse ablesbar. | Messbalken, Warnbereich und untere Aktion. | Sachliche Messinstrument-Ästhetik. | Notfallhinweis steht vor der Faustregel. | Einfacher als eine responsive, maßstäbliche Zeitachse. |
| Woche | **3-a** | Alle vier verlangten Inhalte direkt lesbar. | Volle Textbreite, weniger Augenbewegungen. | Redaktionelles Wochenblatt statt Baby-Schaukasten. | Serifenschlagzeile und Satzkante tragen die Identität. | Keine scheinbar exakte Entwicklungsmessung. | Besser für lange Wörter und größere Systemschrift. |
| Werkzeuge | **4-a** | Funktionen dort, wo Nutzerinnen sie inhaltlich erwarten. | Gewohnte vertikale Leserichtung. | Sachregister statt Kacheln und Premium-Block. | Zurückhaltend, nicht spektakulär. | Gratis-Funktionen nicht künstlich entwertet. | Einfach erweiterbar; eine Liste verträgt zusätzliche Zeilen. |
| Ich | **5-a** | Errechneter Termin und wichtigste Einstellungen zuerst. | Kompakte, unmittelbar vergleichbare Angaben. | Termin statt Profilbild und Konto. | Der persönliche Termin wird zum visuellen Anker. | Plus ist sichtbar, aber nicht aufdringlich. | Weniger vertikaler Platzbedarf als 5-b. |
| Essen prüfen | **6-b** | Die Nutzerin kann die entscheidende Unsicherheit auflösen. | Eine verständliche Frage statt mehrerer gleich lauter Warnungen. | Dialogisches Prüfblatt statt Sammlung von Artikeln. | Eigenständiger produktprägender Ablauf. | Trennt Erkennung von tatsächlicher Lebensmittelsicherheit. | Mehr Zustände erforderlich, aber fachlich gerechtfertigt. |

### 3.3 Kontrolle der strukturellen Mindestabstände

Hier bewerte ich ausschließlich den sichtbaren Aufbau gegenüber den jeweils vorgelegten Bildern. Ein Haken bedeutet eine wesentliche Änderung, nicht bloß andere Farben oder Schriften.

**H** = Hauptelement, **A** = Anordnung, **D** = Diagrammart, **K** = Lage/Form der Hauptknöpfe, **G** = Gruppierung, **T** = Bildschirm-Aufteilung. Ein Strich wird vorsichtshalber nicht als Unterschied gezählt.

| Variante | H | A | D | K | G | T | Unterschiede |
|---|:---:|:---:|:---:|:---:|:---:|:---:|---:|
| 1-a | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6 |
| 1-b | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6 |
| 2-a | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | 6 |
| 2-b | – | ✓ | ✓ | ✓ | ✓ | ✓ | 5 |
| 3-a | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 |
| 3-b | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 |
| 4-a | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 |
| 4-b | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 |
| 5-a | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 |
| 5-b | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 |
| 6-a | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 |
| 6-b | ✓ | ✓ | – | ✓ | ✓ | ✓ | 5 |

Alle zwölf Varianten erfüllen nach meiner gestalterischen Beurteilung die geforderten drei Unterschiede. **Das ist keine rechtliche Unbedenklichkeitsbescheinigung.** Auch eine selbst definierte Mindestzahl von Unterschieden ist kein rechtlicher Schutzmechanismus.

### 3.4 Was ich vor der Umsetzung zwingend korrigieren würde

| Priorität | Problem | Entscheidung |
|---|---|---|
| **P0** | Ein Foto kann Pasteurisierung, Kerntemperatur, Kühlkette oder versteckte Zutaten nicht zuverlässig feststellen. | **6-b umsetzen.** Keine uneingeschränkte Freigabe des gesamten Gerichts aufgrund eines Fotos. Unsicherheit aktiv auflösen; unbekannte Zubereitung als solche stehen lassen. |
| **P0** | Die 5-1-1-Regel ist keine allgemeingültige medizinische Handlungsanweisung. | Vor 37+0 einen eigenen, medizinisch geprüften Hinweiszustand verwenden. Individuelle Klinikempfehlungen und Warnzeichen haben Vorrang. Notrufnummern nach Land berücksichtigen. |
| **P0** | Der Soll-Text behandelt Folsäure und Jod wie ausnahmslos erforderliche tägliche Aufgaben. | Nur individuell aktivierte Erinnerungen anzeigen. Keine automatische Dosierungs- oder Einnahmeempfehlung, insbesondere bei Jod und Schilddrüsenerkrankungen. |
| **P0** | „Alles bleibt auf dem iPhone“ ist ein überprüfbares Produktversprechen. | Fotoauswertung, Speicherung, Backups und eingebundene Dienste technisch gegen dieses Versprechen prüfen. Kein stiller serverseitiger Foto-Upload. |
| **P1** | Acht Sprachen und ein starres 390 × 844-Layout sind kein belastbarer Produktionsentwurf. | In der App scrollbare Inhaltsbereiche, dynamische Zeilenhöhen und Dynamic Type implementieren. Insbesondere 1-a, 2-a und die Fünfernavigation mit langen Übersetzungen testen. |
| **P1** | Die Plus-Vorschau ist noch keine vollständige Kaufansicht. | Auf der eigentlichen Kaufansicht die jeweiligen Bedingungen, Preise, Laufzeiten, automatische Verlängerung, Kündigung, Wiederherstellung und erforderlichen Verweise transparent darstellen. Testberechtigung und Preise nicht fest einprogrammieren. |
| **P1** | „Schwangerschaft beenden“ kann Geburt, Verlust oder einen falschen Eintrag bedeuten. | Einen respektvollen Folgeablauf mit neutralen Auswahlmöglichkeiten und getrennter Entscheidung über Aufbewahrung beziehungsweise Löschung anbieten. Kein automatisches Löschen und kein Verkaufsangebot in diesem Ablauf. |

Die Hinweise zur Abo-Kaufansicht beruhen auf meinem **Gedächtnis** der Apple-Anforderungen, nicht auf einer aktuell geprüften Fassung der App-Store-Regeln.

**Meine endgültige Auswahl: 1-a · 2-a · 3-a · 4-a · 5-a · 6-b.**

Dass fünfmal Variante a gewinnt, ist kein Grund, künstlich für Abwechslung in der Auswahl zu sorgen. Die Varianten b sind bewusst die stärkeren strukturellen Experimente. Beim Essen ist dieses Experiment allerdings nicht bloß gestalterisch besser: Die Rückfrage verbessert die Qualität der eigentlichen Produktentscheidung.

Der wichtigste strategische Punkt ist deshalb: **Die App sollte nicht dafür bekannt werden, besonders hübsch Schwangerschaftswochen darzustellen. Sie sollte dafür bekannt werden, in einem unsicheren Moment verständlich zu sagen, was sie weiß, was sie nicht weiß und was die Nutzerin als Nächstes tun kann.**
