# Gegenlesen: frage-prio-design-preiswacht-entwurf-2

Stand: 2026-12-14 22:10 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-preiswacht-entwurf-2-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-preiswacht-soll.md · geschätzte Kosten: 1.00 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Drei leichte Grundstile

**Favorit: 01 – Tiefenlot.** Lowtag sollte wie ein präzises persönliches Messinstrument aussehen, nicht wie ein Einkaufsportal. Der wichtigste Unterschied: Andere Apps zeigen, was etwas kostet. Lowtag zeigt zuerst, **wie viel noch fehlt**.

Kennzeichnung für die gesamte Ausarbeitung:

- **[S] Sicher:** Vorgaben, unmittelbar ableitbare Sachverhalte und nachrechenbare Beträge.
- **[G] Gedächtniswissen:** Technische, rechtliche und regulatorische Kenntnisse ohne aktuelle Live-Prüfung der Quellen.
- **[E] Entwurf/Einschätzung:** Gestaltungsentscheidungen, Empfehlungen und erwartete Nutzerwirkung. Keine gemessenen Conversion-Daten.

### 01 – Tiefenlot · Favorit

**Inspiration [E]:** Die ruhige Präzision eines optischen Messinstruments, bei dem sich zwei feine Markierungen mit sinkendem Preis einander annähern.

| Eigenschaft | Gestaltung |
|---|---|
| Schriftpaar | DM Sans für Bedienung und Text, Plus Jakarta Sans für Zahlen und Überschriften |
| Hintergrund | Reinweiß |
| Farbführung | Tiefes Tintenblau, präzises Kobalt, zurückhaltendes Petrol für erreichte Ziele |
| Komposition | Große freistehende Differenzbeträge, asymmetrische Zeilen, horizontale Haarlinien |
| Charakter | Sachlich, vertrauenswürdig, ruhig, eigenständig |
| Hauptrisiko | Kann ohne die beiden eigenen Markenzeichen zu sehr nach Finanz-App aussehen |

```css
:root {
  --bg: #FFFFFF;
  --fg: #14243B;
  --mute: #52647A;
  --ac: #254ED1;
  --ac2: #EAF0FF;
  --card: #F5F8FC;
  --line: #D9E2EE;
  --radius: 16px;
  --font: "DM Sans", sans-serif;
  --font-head: "Plus Jakarta Sans", sans-serif;
  --ok: #007463;
  --warn: #586477;
  --bad: #AD3B55;
}
```

**Zwei eigene Markenzeichen auf dem Start:**

1. **Die Zielkerbe.** Ein offener, dünn gezeichneter Anhänger mit einer seitlichen Einkerbung und einer kurzen waagerechten Peilmarke. Keine gefüllte Etikettenfläche, keine Preiszettel-Optik.
2. **Der Zielspalt.** Zwei einander zugewandte feine Messstriche. Je geringer der Abstand zum Wunschpreis, desto kleiner der Zwischenraum. Am Ziel berühren sie sich; ein kleiner Punkt markiert den Kontakt.

Der Zielspalt ist keine dekorative Linie, sondern eine zweite, visuelle Darstellung des noch fehlenden Betrags. Im Entwurf entsprechen 30 beziehungsweise 50 Euro einem Spalt von 30 beziehungsweise 50 px. Für das Produkt würde ich eine gemeinsame, begrenzte Skalierung je sichtbarer Liste verwenden.

### 02 – Flachwasser

**Inspiration [E]:** Eine ruhige Wasserstandsablesung, bei der der aktuelle Preis als Höhenlage und der Wunschpreis als feine, feststehende Bezugsebene erscheint.

| Eigenschaft | Gestaltung |
|---|---|
| Schriftpaar | Inter für Bedienung und Text, Urbanist für Zahlen und Überschriften |
| Hintergrund | Kühles, beinahe weißes Blaugrau |
| Farbführung | Petrol mit sehr hellem Eisblau; deutlich weniger klassisches App-Blau |
| Komposition | Vertikale Ablesung, linksbündige Zahlenkolonne, viel freier Raum rechts |
| Eigenes Motiv | Zwei unterschiedlich hohe Pegelstriche, verbunden durch eine kleine waagerechte Kerbe |
| Charakter | Gelassen, zugänglich, weniger technisch |
| Hauptrisiko | Die Pegelmetapher muss eindeutig erklären, dass ein niedrigerer Wert besser ist |

```css
:root {
  --bg: #F6F9FC;
  --fg: #153239;
  --mute: #536970;
  --ac: #006D80;
  --ac2: #DCF3F7;
  --card: #FFFFFF;
  --line: #D6E4E9;
  --radius: 20px;
  --font: "Inter", sans-serif;
  --font-head: "Urbanist", sans-serif;
  --ok: #087451;
  --warn: #576771;
  --bad: #AB4051;
}
```

### 03 – Dezimal

**Inspiration [E]:** Eine moderne typografische Preisanzeige, deren präzise ausgerichtete Dezimalstellen den Preisunterschied ohne zusätzliche Illustration sichtbar machen.

| Eigenschaft | Gestaltung |
|---|---|
| Schriftpaar | Mulish für Bedienung und Text, Wix Madefor Display für Zahlen und Überschriften |
| Hintergrund | Reinweiß |
| Farbführung | Kühle Graphittöne, gezieltes Irisviolett |
| Komposition | Rechtsbündige Preisgruppen, kleine Nachkommastellen, stark unterschiedlich große Zahlen |
| Eigenes Motiv | Die Zielkerbe sitzt auf Höhe des Dezimaltrenners; ein versetztes Zahlenpaar kennzeichnet den Abstand |
| Charakter | Editorial, hochwertig, etwas modischer |
| Hauptrisiko | Zu viel Zahlentypografie kann die Lesbarkeit für weniger technikaffine Käufer beeinträchtigen |

```css
:root {
  --bg: #FFFFFF;
  --fg: #232537;
  --mute: #606479;
  --ac: #6042C2;
  --ac2: #F0EDFF;
  --card: #F7F8FC;
  --line: #E0E2ED;
  --radius: 12px;
  --font: "Mulish", sans-serif;
  --font-head: "Wix Madefor Display", sans-serif;
  --ok: #08745A;
  --warn: #616479;
  --bad: #B23B51;
}
```

**Schriftprüfung [G]:** Die sechs Familien kenne ich als Google-Fonts-Familien. Keine steht in der übermittelten Sperrliste. Das vollständige interne Stilregister, die aktuell angebotenen Schriftschnitte und die Glyphenabdeckung aller acht Sprachen kann ich ohne Zugriff nicht abschließend prüfen. Vor Freigabe insbesondere polnische Zeichen, französische Sonderzeichen, Eurozeichen und Tabellenziffern prüfen.

### Entscheidung zwischen den Grundstilen

| Kriterium [E] | Tiefenlot | Flachwasser | Dezimal |
|---|---|---|---|
| Leichtigkeit | Sehr hoch | Sehr hoch | Hoch |
| Eigenständigkeit | Sehr hoch | Hoch | Hoch |
| Verständlichkeit ohne Erklärung | Sehr hoch | Mittel | Hoch |
| Eignung für 25–60 Jahre | Sehr hoch | Hoch | Mittel bis hoch |
| Ausbau zu einer eigenständigen Designsprache | Sehr hoch | Hoch | Hoch |
| Empfehlung | **Umsetzen** | Reserve | Reserve |

Tiefenlot gewinnt nicht wegen der blauen Farbe. Es gewinnt, weil seine beiden Markenzeichen direkt aus der Kernfunktion entstehen und auf Start, Detail, Nachkauf und Bezahlseite wiederverwendbar sind.

---

## 2. Zwölf Bildschirmvarianten als statisches HTML

Alle zwölf Varianten verwenden **Tiefenlot** aus Abschnitt 1. Die CSS-Variablen müssen im umgebenden Dokument gesetzt und die beiden Schriften geladen sein. Jeder folgende Block ist eigenständig einsetzbar.

**Vier notwendige Korrekturen des Soll-Konzepts vor den Entwürfen:**

| Vorgabe | Bewertung | Konsequenz für die Entwürfe |
|---|---|---|
| Stündliche Hintergrundprüfung | **[G] Nicht zuverlässig zusicherbar.** iOS bestimmt bei BackgroundTasks den tatsächlichen Ausführungszeitpunkt. | Keine garantierte Stundenfrequenz verkaufen. |
| Jeder fotografierte Preis wird automatisch bewacht | **[S] Mit der beschriebenen Architektur nicht möglich.** Ein Foto enthält zunächst einen einzelnen Messwert, keine fortlaufende Datenquelle. | Bei Ladenpreisen zwischen manueller Aktualisierung und verknüpfter Produktseite unterscheiden. |
| 14 Tage Widerruf bedeuten Geld zurück bei Preissenkung | **[G] Falsch als allgemeines Versprechen.** Widerrufsrecht, freiwillige Rückgabe und Preisgarantie sind unterschiedliche Dinge. | Differenz anzeigen, Erstattungsmöglichkeit prüfen lassen und Fristart nennen. |
| 50 € Differenz sind 50 € gespart | **[S] Kaufmännisch falsch.** Eine mögliche Erstattung ist noch keine realisierte Ersparnis. | Nur bestätigte Ersparnisse in „Ich“ summieren. |

Die Abweichungen sind beabsichtigt. Eine optisch ehrliche Bezahlseite mit einem technisch unhaltbaren Leistungsversprechen wäre trotzdem unehrlich.

Die Beispiele sind unterschiedliche Bedienzustände, keine durchgehend zeitlich aufeinanderfolgende Sitzung. Die 50 € in „Ich“ sind im jeweiligen Beispiel bereits bestätigt.

### 1-a Wache – Ziel zuerst: Statt Suche und Angebotskarussell eröffnet die wichtigste erreichte Preisschwelle die Seite, gefolgt von einer offenen Differenzliste.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="margin:52px 24px 0;font-size:16px;line-height:1.4;font-variant-numeric:tabular-nums">
    <div style="display:flex;align-items:center;gap:9px">
      <svg width="30" height="36" viewBox="0 0 30 36" fill="none" stroke="currentColor" stroke-width="1.5" style="color:var(--ac)">
        <path d="M5 30V9l7-6h7l6 6v10l-5 3 5 3v5q0 3-3 3H8q-3 0-3-3Z"/>
        <circle cx="15" cy="10" r="2.5"/><path d="M10 22h10"/>
      </svg>
      <span style="font:500 25px var(--font-head);letter-spacing:-1px">Lowtag</span>
      <span style="margin-left:auto;color:var(--mute);font-size:14px">3 Wachen</span>
    </div>
    <div style="margin-top:35px;display:flex;align-items:center;justify-content:space-between;color:var(--ok);font-weight:500">
      Heute am Ziel
      <svg width="116" height="20" fill="none" stroke="currentColor" stroke-width="1.5">
        <path d="M1 10h57l-5 5M115 10H58l5-5"/><circle cx="58" cy="10" r="3"/>
      </svg>
    </div>
    <div style="font:400 55px/1.3 var(--font-head);letter-spacing:-2.5px;margin-top:6px">339,00 €</div>
    <div style="font-size:19px;font-weight:500">Kinderwagen Joolz Aer+</div>
    <div style="color:var(--mute);margin-top:5px"><s>379,90 €</s> · Ziel 340,00 €</div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin:12px 0 22px;color:var(--ok)">
      1,00 € unter Ihrem Ziel
      <span style="line-height:44px;color:var(--ac)">Ansehen</span>
    </div>
    <div style="border-top:1px solid var(--line);padding-top:21px;color:var(--mute);font-size:14px">NOCH BIS ZUM WUNSCHPREIS</div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:15px">
      <span style="font:450 32px var(--font-head)">30,00 €</span>
      <svg width="116" height="20" fill="none" stroke="currentColor" stroke-width="1.5" style="color:var(--ac)">
        <path d="M1 10h42l-5 5M115 10H73l5-5"/>
      </svg>
    </div>
    <div style="margin-top:5px;font-weight:500">Sony WH-1000XM5</div>
    <div style="font-size:14px;color:var(--mute);margin-top:4px">299,00 € · Ziel 269,00 €</div>
    <div style="border-top:1px solid var(--line);margin-top:20px;padding-top:17px;display:flex;align-items:center;justify-content:space-between">
      <span style="font:450 32px var(--font-head)">50,00 €</span>
      <svg width="116" height="20" fill="none" stroke="currentColor" stroke-width="1.5" style="color:var(--ac)">
        <path d="M1 10h32l-5 5M115 10H83l5-5"/>
      </svg>
    </div>
    <div style="margin-top:5px;font-weight:500">Kaffeevollautomat EQ.6</div>
    <div style="font-size:14px;color:var(--mute);margin-top:4px">649,00 € · Ziel 599,00 €</div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:repeat(4,1fr);padding:10px 0 26px;border-top:1px solid var(--line);text-align:center;font-size:13px;line-height:21px;color:var(--mute)">
    <span style="color:var(--ac)"><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M5 21V6l4-4h6l4 4v6l-3 2 3 2v5Z"/><circle cx="12" cy="7" r="1.5"/></svg><br>Wache</span>
    <span><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M2 20V7h5l2-3h6l2 3h5v13ZM8 13h8m-4-4v8"/></svg><br>Hinzufügen</span>
    <span><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M4 8h16l1 13H3ZM8 10V7a4 4 0 0 1 8 0v3"/></svg><br>Gekauft</span>
    <span><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><circle cx="12" cy="8" r="4"/><path d="M4 21a8 7 0 0 1 16 0"/></svg><br>Ich</span>
  </nav>
</div>
```

### 1-b Wache – Nächster Treffer: Statt einer gleichgewichteten Merkliste ordnet ein großes, ausgewähltes Preisziel die gesamte Seite und stellt weitere Wachen als kompakte Vergleichszeilen dar.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="margin:52px 24px 0;font-size:16px;line-height:1.4;font-variant-numeric:tabular-nums">
    <div style="display:flex;align-items:center;gap:10px">
      <svg width="29" height="36" viewBox="0 0 30 36" fill="none" stroke="currentColor" stroke-width="1.5" style="color:var(--ac)">
        <path d="M5 30V9l7-6h7l6 6v10l-5 3 5 3v5q0 3-3 3H8q-3 0-3-3Z"/><circle cx="15" cy="10" r="2.5"/><path d="M10 22h10"/>
      </svg>
      <span style="font:500 25px var(--font-head);letter-spacing:-1px">Lowtag</span>
      <span style="margin-left:auto;line-height:44px;color:var(--ac)">Sortieren</span>
    </div>
    <div style="margin-top:31px;font-size:15px;color:var(--mute)">Ihr nächstes offenes Ziel</div>
    <div style="font:500 23px var(--font-head);margin-top:9px">Sony WH-1000XM5</div>
    <div style="color:var(--mute);font-size:14px;margin-top:4px">Elektromarkt Mitte</div>
    <div style="margin-top:26px;color:var(--ac)">Noch</div>
    <div style="font:400 65px/1.15 var(--font-head);letter-spacing:-3px">30,00 €</div>
    <svg width="342" height="38" viewBox="0 0 342 38" fill="none" stroke="currentColor" stroke-width="1.5" style="color:var(--ac);margin-top:9px">
      <path d="M1 19h124l-7 7M341 19H217l7-7"/>
      <path d="M1 12v14M341 12v14"/>
    </svg>
    <div style="display:flex;justify-content:space-between;color:var(--mute);font-size:14px">
      <span>Heute<br><span style="font-size:20px;color:var(--fg)">299,00 €</span></span>
      <span style="text-align:right">Wunschpreis<br><span style="font-size:20px;color:var(--fg)">269,00 €</span></span>
    </div>
    <div style="margin-top:34px;padding:18px 0;border-top:1px solid var(--line);display:flex;justify-content:space-between;align-items:center">
      <div>Kinderwagen Joolz Aer+<br><span style="color:var(--mute);font-size:14px">339,00 € · Ziel 340 €</span></div>
      <div style="color:var(--ok);text-align:right;font-weight:500">Am Ziel<br><span style="font-size:13px;font-weight:400">seit heute</span></div>
    </div>
    <div style="padding:18px 0;border-top:1px solid var(--line);display:flex;justify-content:space-between;align-items:center">
      <div>Kaffeevollautomat EQ.6<br><span style="color:var(--mute);font-size:14px">649,00 € · Ziel 599 €</span></div>
      <span style="font:500 20px var(--font-head)">50 €</span>
    </div>
    <div style="color:var(--mute);font-size:14px;margin-top:16px">3 Wachen · 1 Ziel erreicht</div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:repeat(4,1fr);padding:10px 0 26px;border-top:1px solid var(--line);text-align:center;font-size:13px;line-height:21px;color:var(--mute)">
    <span style="color:var(--ac)"><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M5 21V6l4-4h6l4 4v6l-3 2 3 2v5Z"/><circle cx="12" cy="7" r="1.5"/></svg><br>Wache</span>
    <span><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M2 20V7h5l2-3h6l2 3h5v13ZM8 13h8m-4-4v8"/></svg><br>Hinzufügen</span>
    <span><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M4 8h16l1 13H3ZM8 10V7a4 4 0 0 1 8 0v3"/></svg><br>Gekauft</span>
    <span><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><circle cx="12" cy="8" r="4"/><path d="M4 21a8 7 0 0 1 16 0"/></svg><br>Ich</span>
  </nav>
</div>
```

### 2-a Hinzufügen – Foto prüfen: Statt Katalogsuche und Produktauswahl beginnt der Ablauf mit einer eigenen Aufnahme und einer direkt korrigierbaren Preisablesung.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="margin:49px 24px 0;font-size:16px;line-height:1.4;font-variant-numeric:tabular-nums">
    <div style="font:500 29px var(--font-head);letter-spacing:-1px">Preis hinzufügen</div>
    <div style="display:flex;gap:29px;margin-top:17px;border-bottom:1px solid var(--line);color:var(--mute)">
      <span style="color:var(--ac);border-bottom:1.5px solid var(--ac);line-height:47px">Foto</span>
      <span style="line-height:47px">Link</span>
      <span style="line-height:47px">Von Hand</span>
    </div>
    <div style="display:flex;align-items:center;gap:12px;margin-top:19px">
      <svg width="31" height="31" viewBox="0 0 32 32" stroke="currentColor" stroke-width="1.5" fill="none" style="color:var(--ac)">
        <path d="M3 25V9h6l3-4h8l3 4h6v16Z"/><circle cx="16" cy="17" r="5"/>
      </svg>
      <div style="flex:1">Foto ausgelesen<br><span style="font-size:13px;color:var(--mute)">Bitte prüfen Sie die Angaben.</span></div>
      <span style="color:var(--ac);line-height:44px">Neu</span>
    </div>
    <div style="margin-top:20px;font-size:13px;color:var(--mute)">Produkt</div>
    <div style="border-bottom:1px solid var(--line);line-height:44px;font-size:18px">Sony WH-1000XM5</div>
    <div style="margin-top:12px;font-size:13px;color:var(--mute)">Laden</div>
    <div style="border-bottom:1px solid var(--line);line-height:44px">Elektromarkt Mitte</div>
    <div style="margin-top:15px;display:flex;align-items:center;justify-content:space-between">
      <span style="color:var(--mute)">Gelesener Preis</span>
      <span style="font:450 24px/44px var(--font-head)">299,00 €</span>
    </div>
    <div style="margin-top:9px;padding:13px 16px;background:var(--card);border-radius:var(--radius)">
      <div style="font-size:14px;color:var(--mute)">Ihr Wunschpreis</div>
      <div style="font:400 39px/1.4 var(--font-head);letter-spacing:-1px">269,00 €</div>
      <div style="color:var(--ac);font-size:14px;line-height:44px">−10 % übernehmen: 269,10 €</div>
    </div>
    <div style="font-size:14px;color:var(--mute);margin-top:12px">Ladenpreis: per Foto aktualisieren oder einen Produktlink ergänzen.</div>
    <div style="background:var(--ac2);color:var(--ac);border-radius:var(--radius);text-align:center;line-height:49px;margin-top:16px;font-weight:500">Wache anlegen</div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:repeat(4,1fr);padding:10px 0 26px;border-top:1px solid var(--line);text-align:center;font-size:13px;line-height:21px;color:var(--mute)">
    <span><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M5 21V6l4-4h6l4 4v6l-3 2 3 2v5Z"/><circle cx="12" cy="7" r="1.5"/></svg><br>Wache</span>
    <span style="color:var(--ac)"><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M2 20V7h5l2-3h6l2 3h5v13ZM8 13h8m-4-4v8"/></svg><br>Hinzufügen</span>
    <span><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M4 8h16l1 13H3ZM8 10V7a4 4 0 0 1 8 0v3"/></svg><br>Gekauft</span>
    <span><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><circle cx="12" cy="8" r="4"/><path d="M4 21a8 7 0 0 1 16 0"/></svg><br>Ich</span>
  </nav>
</div>
```

### 2-b Hinzufügen – Link und Ziel: Statt eines Produktkatalogs stehen die Herkunft des Preises und die vom Nutzer festgelegte Preisdifferenz im Mittelpunkt.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="margin:50px 24px 0;font-size:16px;line-height:1.4;font-variant-numeric:tabular-nums">
    <div style="font:500 29px var(--font-head);letter-spacing:-1px">Neue Wache</div>
    <div style="display:flex;gap:28px;margin-top:16px;border-bottom:1px solid var(--line);color:var(--mute)">
      <span style="line-height:47px">Foto</span>
      <span style="color:var(--ac);border-bottom:1.5px solid var(--ac);line-height:47px">Link</span>
      <span style="line-height:47px">Von Hand</span>
    </div>
    <div style="margin-top:26px;color:var(--mute);font-size:14px">Produktseite</div>
    <div style="display:flex;align-items:center;gap:10px;border-bottom:1px solid var(--line);min-height:52px">
      <svg width="23" height="23" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" style="color:var(--ac)">
        <path d="M10 14l4-4M8 11l-3 3a4 4 0 0 0 6 6l3-3M16 13l3-3a4 4 0 0 0-6-6l-3 3"/>
      </svg>
      <span>shop-beispiel.de/eq-6</span>
      <span style="margin-left:auto;color:var(--ac);font-size:14px">Ändern</span>
    </div>
    <div style="margin-top:21px;font:500 21px var(--font-head)">Kaffeevollautomat EQ.6</div>
    <div style="color:var(--mute);margin-top:6px">Aktuell 649,00 €</div>
    <div style="margin-top:34px;color:var(--mute)">Bei welchem Preis kaufen Sie?</div>
    <div style="font:400 55px/1.5 var(--font-head);letter-spacing:-2px;border-bottom:1.5px solid var(--ac)">599,00 €</div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:54px;font-size:14px">
      <span style="color:var(--ok)">50,00 € weniger</span>
      <span style="color:var(--ac)">−10 %: 584,10 €</span>
    </div>
    <div style="margin-top:23px;border-top:1px solid var(--line);padding-top:17px">
      <div style="font-weight:500">Preis automatisch prüfen</div>
      <div style="font-size:14px;color:var(--mute);margin-top:6px">Beim Öffnen liest Lowtag den Preis direkt von dieser Produktseite.</div>
    </div>
    <div style="background:var(--ac2);color:var(--ac);border-radius:var(--radius);text-align:center;line-height:49px;margin-top:24px;font-weight:500">Wache anlegen</div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:repeat(4,1fr);padding:10px 0 26px;border-top:1px solid var(--line);text-align:center;font-size:13px;line-height:21px;color:var(--mute)">
    <span><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M5 21V6l4-4h6l4 4v6l-3 2 3 2v5Z"/><circle cx="12" cy="7" r="1.5"/></svg><br>Wache</span>
    <span style="color:var(--ac)"><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M2 20V7h5l2-3h6l2 3h5v13ZM8 13h8m-4-4v8"/></svg><br>Hinzufügen</span>
    <span><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M4 8h16l1 13H3ZM8 10V7a4 4 0 0 1 8 0v3"/></svg><br>Gekauft</span>
    <span><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><circle cx="12" cy="8" r="4"/><path d="M4 21a8 7 0 0 1 16 0"/></svg><br>Ich</span>
  </nav>
</div>
```

**Wichtiger Zustand vor 2-a [G]:** Vor der ersten externen Fotoauswertung muss der Nutzer verständlich erfahren, dass das Foto die App verlässt und an einen KI-Dienst übermittelt wird. Die erforderliche Zustimmung gehört vor die Übermittlung, nicht nachträglich in die Einstellungen. 2-a zeigt bereits das Ergebnis einer erlaubten Auswertung.

**Rechenprüfung [S]:** 299,00 € minus 10 % ergeben 269,10 €, nicht 269,00 €. Ebenso ergeben 649,00 € minus 10 % genau 584,10 €. Die Beispiele trennen deshalb ausdrücklich Vorschlag und gewählten Wunschpreis.

### 3-a Produkt – Freistehende Preistreppe: Statt Angebotsrangliste und Verlaufslinie zeigen vier getrennte Preisstufen den tatsächlichen Weg zum Wunschpreis.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="margin:43px 24px 0;font-size:16px;line-height:1.4;font-variant-numeric:tabular-nums">
    <div style="display:flex;align-items:center;justify-content:space-between;color:var(--ac);height:44px">
      <span style="display:flex;align-items:center;gap:5px"><svg width="18" height="22" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M14 3l-8 8 8 8"/></svg>Wache</span>
      <span>Bearbeiten</span>
    </div>
    <div style="font:500 24px var(--font-head);margin-top:15px">Sony WH-1000XM5</div>
    <div style="color:var(--mute);font-size:14px;margin-top:6px">Kopfhörer · Elektromarkt Mitte</div>
    <div style="font:400 57px/1.4 var(--font-head);letter-spacing:-2px;margin-top:12px">299,00 €</div>
    <div style="color:var(--ok);font-size:15px">20,00 € weniger als zuletzt</div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:21px;padding:15px 0;border-block:1px solid var(--line)">
      <span style="color:var(--mute)">Wunschpreis<br><span style="color:var(--fg);font-size:20px">269,00 €</span></span>
      <span style="text-align:right;color:var(--ac)">Noch<br><span style="font:500 24px var(--font-head)">30,00 €</span></span>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:23px">
      <span style="font:500 20px var(--font-head)">Preistreppe</span>
      <span style="font-size:13px;color:var(--mute)">4 Messungen</span>
    </div>
    <div style="display:flex;gap:8px;height:133px;margin-top:16px;text-align:center;font-size:17px">
      <div style="flex:1;padding-top:0"><div style="padding-bottom:7px;border-bottom:1.5px solid var(--mute)">349 €</div></div>
      <div style="flex:1;padding-top:28px"><div style="padding-bottom:7px;border-bottom:1.5px solid var(--mute)">329 €</div></div>
      <div style="flex:1;padding-top:42px"><div style="padding-bottom:7px;border-bottom:1.5px solid var(--mute)">319 €</div></div>
      <div style="flex:1;padding-top:70px;color:var(--ok)"><div style="padding-bottom:7px;border-bottom:1.5px solid var(--ok)">299 €</div><span style="font-size:13px">Tief</span></div>
    </div>
    <div style="display:flex;justify-content:space-between;color:var(--mute);font-size:13px"><span>Erste Messung</span><span>Heute</span></div>
    <div style="display:flex;justify-content:space-between;align-items:center;border-top:1px solid var(--line);margin-top:17px;min-height:55px;color:var(--ac)">
      <span>Messpunkte prüfen</span><span>4</span>
    </div>
    <div style="color:var(--mute);font-size:14px">Ladenpreis · mit Foto aktualisiert</div>
    <div style="color:var(--ac);line-height:45px">Produktlink ergänzen</div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:repeat(4,1fr);padding:10px 0 26px;border-top:1px solid var(--line);text-align:center;font-size:13px;line-height:21px;color:var(--mute)">
    <span style="color:var(--ac)"><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M5 21V6l4-4h6l4 4v6l-3 2 3 2v5Z"/><circle cx="12" cy="7" r="1.5"/></svg><br>Wache</span>
    <span><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M2 20V7h5l2-3h6l2 3h5v13ZM8 13h8m-4-4v8"/></svg><br>Hinzufügen</span>
    <span><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M4 8h16l1 13H3ZM8 10V7a4 4 0 0 1 8 0v3"/></svg><br>Gekauft</span>
    <span><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><circle cx="12" cy="8" r="4"/><path d="M4 21a8 7 0 0 1 16 0"/></svg><br>Ich</span>
  </nav>
</div>
```

### 3-b Produkt – Messprotokoll: Statt eines separaten Zeitdiagramms verschmelzen Preisverlauf, Tiefstpreis und bearbeitbare Einzelmessungen zu einer vertikalen Preistreppe.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="margin:43px 24px 0;font-size:16px;line-height:1.4;font-variant-numeric:tabular-nums">
    <div style="display:flex;align-items:center;justify-content:space-between;height:44px;color:var(--ac)">
      <span style="display:flex;align-items:center"><svg width="20" height="22" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M14 3l-8 8 8 8"/></svg>Wache</span>
      <span>Bearbeiten</span>
    </div>
    <div style="font:500 24px var(--font-head);margin-top:15px">Sony WH-1000XM5</div>
    <div style="font-size:14px;color:var(--mute);margin-top:6px">Elektromarkt Mitte · Ladenpreis</div>
    <div style="display:flex;align-items:end;justify-content:space-between;margin-top:19px">
      <span style="font:400 46px var(--font-head);letter-spacing:-2px">299,00 €</span>
      <span style="color:var(--ac);text-align:right">Noch<br><span style="font-size:20px">30,00 €</span></span>
    </div>
    <div style="margin-top:18px;display:flex;justify-content:space-between;align-items:center;border-block:1px solid var(--line);min-height:55px">
      <span style="color:var(--mute)">Wunschpreis</span><span style="color:var(--ac)">269,00 € ändern</span>
    </div>
    <div style="margin-top:23px;font:500 20px var(--font-head)">Ihre Messpunkte</div>
    <div style="font-size:14px;color:var(--mute);margin-top:4px">Früheste Messung oben</div>
    <div style="margin-top:13px;font-size:16px">
      <div style="display:flex;align-items:center;height:53px;gap:13px">
        <span style="color:var(--mute);width:24px">01</span><span style="width:190px;border-top:1.5px solid var(--line)"></span><span>349 €</span>
      </div>
      <div style="display:flex;align-items:center;height:53px;gap:13px">
        <span style="color:var(--mute);width:24px">02</span><span style="width:142px;border-top:1.5px solid var(--line)"></span><span>329 €</span>
      </div>
      <div style="display:flex;align-items:center;height:53px;gap:13px">
        <span style="color:var(--mute);width:24px">03</span><span style="width:118px;border-top:1.5px solid var(--line)"></span><span>319 €</span>
      </div>
      <div style="display:flex;align-items:center;height:53px;gap:13px;color:var(--ok)">
        <span style="width:24px">04</span><span style="width:70px;border-top:1.5px solid var(--ok)"></span><span style="font-size:19px">299 €</span><span style="font-size:13px">Heute · Tief</span>
      </div>
    </div>
    <div style="color:var(--mute);font-size:14px;margin-top:10px">Messpunkt auswählen, um einen Preis zu korrigieren oder zu löschen.</div>
    <div style="background:var(--ac2);color:var(--ac);border-radius:var(--radius);line-height:48px;text-align:center;margin-top:16px">Neuen Preis erfassen</div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:repeat(4,1fr);padding:10px 0 26px;border-top:1px solid var(--line);text-align:center;font-size:13px;line-height:21px;color:var(--mute)">
    <span style="color:var(--ac)"><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M5 21V6l4-4h6l4 4v6l-3 2 3 2v5Z"/><circle cx="12" cy="7" r="1.5"/></svg><br>Wache</span>
    <span><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M2 20V7h5l2-3h6l2 3h5v13ZM8 13h8m-4-4v8"/></svg><br>Hinzufügen</span>
    <span><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M4 8h16l1 13H3ZM8 10V7a4 4 0 0 1 8 0v3"/></svg><br>Gekauft</span>
    <span><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><circle cx="12" cy="8" r="4"/><path d="M4 21a8 7 0 0 1 16 0"/></svg><br>Ich</span>
  </nav>
</div>
```

**Diagrammregel [E]:** Die Preistreppe darf nicht voraussetzen, dass Preise immer fallen. Steigt ein Preis, wandert die nächste Stufe nach oben beziehungsweise nach rechts und erhält die entsprechende Preisänderungsfarbe. Unveränderte Werte stehen auf derselben Höhe. Die Markierung „Tief“ bleibt beim tatsächlich niedrigsten gültigen Messwert.

Bei unregelmäßigen Abständen müssen die Einträge als Messungsfolge bezeichnet werden, nicht als gleichmäßig verlaufene Zeit. Für viele Messwerte braucht die Produktionsfassung eine zoombare oder horizontal verschiebbare Darstellung.

### 4-a Gekauft – Frist zuerst: Statt weiterer Kaufangebote bestimmt die nächste auslaufende Frist die Hierarchie, während die mögliche Erstattung als konkrete zweite Information folgt.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="margin:51px 24px 0;font-size:16px;line-height:1.4;font-variant-numeric:tabular-nums">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <span style="font:500 29px var(--font-head);letter-spacing:-1px">Gekauft</span>
      <span style="color:var(--ac);line-height:44px">Eintragen</span>
    </div>
    <div style="color:var(--mute);margin-top:28px">Ihre nächste Frist endet in</div>
    <div style="display:flex;align-items:baseline;gap:12px;margin-top:3px">
      <span style="font:400 82px/1.15 var(--font-head);letter-spacing:-4px">5</span>
      <span style="font:400 32px var(--font-head)">Tagen</span>
    </div>
    <div style="font-size:15px;color:var(--mute);margin-top:5px">19. Dezember · eingetragene Frist</div>
    <svg width="342" height="30" viewBox="0 0 342 30" fill="none" stroke="currentColor" stroke-width="1.5" style="margin-top:18px;color:var(--line)">
      <path d="M2 15h338M2 8v14M340 8v14"/>
      <path d="M219 15H2M219 5v20" style="color:var(--ac);stroke:currentColor"/>
    </svg>
    <div style="display:flex;justify-content:space-between;font-size:13px;color:var(--mute)"><span>05.12. gekauft</span><span>Heute</span><span>19.12.</span></div>
    <div style="margin-top:29px;border-top:1px solid var(--line);padding-top:20px;font:500 22px var(--font-head)">Akku-Staubsauger V12</div>
    <div style="margin-top:20px;display:flex;justify-content:space-between">
      <span style="color:var(--mute)">Bezahlt</span><span>449,00 €</span>
    </div>
    <div style="margin-top:10px;display:flex;justify-content:space-between">
      <span style="color:var(--mute)">Heute</span><span>399,00 €</span>
    </div>
    <div style="margin-top:16px;padding-top:14px;border-top:1px solid var(--line);display:flex;align-items:center;justify-content:space-between;color:var(--ok)">
      <span>Differenz</span><span style="font:450 32px var(--font-head)">50,00 €</span>
    </div>
    <div style="margin-top:20px;line-height:49px;background:var(--ac2);color:var(--ac);text-align:center;border-radius:var(--radius);font-weight:500">Erstattung prüfen</div>
    <div style="color:var(--mute);font-size:14px;margin-top:14px">Ob Sie Geld zurückerhalten, hängt von den Bedingungen des Händlers ab.</div>
    <div style="color:var(--ac);line-height:44px;font-size:15px">Frist und Erinnerung ändern</div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:repeat(4,1fr);padding:10px 0 26px;border-top:1px solid var(--line);text-align:center;font-size:13px;line-height:21px;color:var(--mute)">
    <span><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M5 21V6l4-4h6l4 4v6l-3 2 3 2v5Z"/><circle cx="12" cy="7" r="1.5"/></svg><br>Wache</span>
    <span><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M2 20V7h5l2-3h6l2 3h5v13ZM8 13h8m-4-4v8"/></svg><br>Hinzufügen</span>
    <span style="color:var(--ac)"><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M4 8h16l1 13H3ZM8 10V7a4 4 0 0 1 8 0v3"/></svg><br>Gekauft</span>
    <span><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><circle cx="12" cy="8" r="4"/><path d="M4 21a8 7 0 0 1 16 0"/></svg><br>Ich</span>
  </nav>
</div>
```

### 4-b Gekauft – Differenz zuerst: Statt eines verkaufsorientierten Produktvergleichs eröffnet der bereits bezahlte Mehrbetrag eine persönliche Nachkaufprüfung mit eigener Handlungsliste.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="margin:51px 24px 0;font-size:16px;line-height:1.4;font-variant-numeric:tabular-nums">
    <div style="font:500 28px var(--font-head);letter-spacing:-1px">Nachkauf-Wache</div>
    <div style="margin-top:30px;color:var(--mute)">Seit Ihrem Kauf günstiger</div>
    <div style="font:400 61px/1.4 var(--font-head);letter-spacing:-2.5px;color:var(--ok)">50,00 €</div>
    <div style="font:500 21px var(--font-head);margin-top:2px">Akku-Staubsauger V12</div>
    <div style="margin-top:25px;display:flex;align-items:center;justify-content:space-between">
      <div><span style="font-size:14px;color:var(--mute)">Bezahlt am 05.12.</span><br><span style="font-size:22px">449,00 €</span></div>
      <svg width="47" height="32" fill="none" stroke="currentColor" stroke-width="1.5" style="color:var(--ok)">
        <path d="M2 6h14v10h15v10h12m-6-6 6 6-6 6"/>
      </svg>
      <div style="text-align:right"><span style="font-size:14px;color:var(--mute)">Heute</span><br><span style="font-size:22px">399,00 €</span></div>
    </div>
    <div style="margin-top:28px;padding:17px 0;border-block:1px solid var(--line);display:flex;justify-content:space-between;align-items:center">
      <div>Ihre Frist<br><span style="font-size:14px;color:var(--mute)">Bis 19. Dezember</span></div>
      <div style="font:450 25px var(--font-head);color:var(--ac)">Noch 5 Tage</div>
    </div>
    <div style="margin-top:23px;font:500 19px var(--font-head)">Was können Sie tun?</div>
    <div style="margin-top:12px;color:var(--mute);font-size:15px">Prüfen Sie, ob der Händler die Differenz erstattet. Ein niedrigerer Preis allein begründet keinen Anspruch.</div>
    <div style="background:var(--ac2);border-radius:var(--radius);color:var(--ac);text-align:center;line-height:49px;font-weight:500;margin-top:20px">Anfrage vorbereiten</div>
    <div style="color:var(--ac);line-height:50px;text-align:center">Erstattung eintragen</div>
    <div style="color:var(--mute);font-size:13px;margin-top:5px">Noch nicht als Ersparnis gezählt.</div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:repeat(4,1fr);padding:10px 0 26px;border-top:1px solid var(--line);text-align:center;font-size:13px;line-height:21px;color:var(--mute)">
    <span><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M5 21V6l4-4h6l4 4v6l-3 2 3 2v5Z"/><circle cx="12" cy="7" r="1.5"/></svg><br>Wache</span>
    <span><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M2 20V7h5l2-3h6l2 3h5v13ZM8 13h8m-4-4v8"/></svg><br>Hinzufügen</span>
    <span style="color:var(--ac)"><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M4 8h16l1 13H3ZM8 10V7a4 4 0 0 1 8 0v3"/></svg><br>Gekauft</span>
    <span><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><circle cx="12" cy="8" r="4"/><path d="M4 21a8 7 0 0 1 16 0"/></svg><br>Ich</span>
  </nav>
</div>
```

**Produktentscheidung [E]:** „Anfrage vorbereiten“ darf nicht zu einem leeren Informationsdialog führen. Der nächste Schritt sollte eine kopierbare, sachliche Händleranfrage mit Kaufdatum, gezahltem Preis, aktuellem Preis und Differenz erzeugen. Das wäre ein echter, konkret nutzbarer Plus-Vorteil.

Die Frist muss vom Nutzer korrigierbar sein. Besonders beim Onlinekauf kann der für die Frist maßgebliche Zeitpunkt vom Kaufdatum abweichen. **[G]** Eine pauschale automatische Berechnung „Kaufdatum plus 14 Tage“ wäre deshalb keine verlässliche Rechtsauskunft.

### 5-a Ich – Bestätigte Ersparnis: Statt Kontozentrum und Rabattwerbung eröffnet eine nachvollziehbare persönliche Sparbilanz die Seite, gefolgt von einer flachen Einstellungsliste.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="margin:51px 24px 0;font-size:16px;line-height:1.4;font-variant-numeric:tabular-nums">
    <div style="font:500 29px var(--font-head);letter-spacing:-1px">Ich</div>
    <div style="color:var(--mute);margin-top:30px">Bisher gespart</div>
    <div style="font:400 58px/1.4 var(--font-head);letter-spacing:-2.5px">50,00 €</div>
    <div style="display:flex;justify-content:space-between;align-items:center">
      <span style="color:var(--ok);font-size:14px">Von Ihnen bestätigt</span>
      <span style="color:var(--ac);line-height:44px;font-size:15px">Verlauf</span>
    </div>
    <div style="margin-top:14px;padding:16px 0;border-block:1px solid var(--line);display:flex;align-items:center;gap:11px">
      <span style="font:450 26px var(--font-head)">3</span><span style="color:var(--mute)">bewacht</span>
      <span style="margin-left:23px;font:450 26px var(--font-head)">1</span><span style="color:var(--mute)">gekauft</span>
    </div>
    <div style="margin-top:25px;font:500 19px var(--font-head)">Einstellungen</div>
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:54px;border-bottom:1px solid var(--line)">
      <span>Mitteilungen</span><span style="color:var(--ac)">Ein</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:54px;border-bottom:1px solid var(--line)">
      <span>Sprache</span><span style="color:var(--ac)">Wie das iPhone</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:54px;border-bottom:1px solid var(--line)">
      <span>Lowtag Plus</span><span style="color:var(--ac)">Verwalten</span>
    </div>
    <div style="margin-top:23px;font:500 19px var(--font-head)">Ihre Daten</div>
    <div style="margin-top:9px;color:var(--mute);font-size:14px">Ihre Liste bleibt auf diesem iPhone. Für die Fotoauswertung wird das Bild an einen KI-Dienst übermittelt.</div>
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:50px;color:var(--ac)">
      <span>Datenblatt</span><span>Datenschutz</span>
    </div>
    <div style="font-size:14px;color:var(--mute);line-height:44px">Kein Konto. Keine Werbung.</div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:repeat(4,1fr);padding:10px 0 26px;border-top:1px solid var(--line);text-align:center;font-size:13px;line-height:21px;color:var(--mute)">
    <span><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M5 21V6l4-4h6l4 4v6l-3 2 3 2v5Z"/><circle cx="12" cy="7" r="1.5"/></svg><br>Wache</span>
    <span><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M2 20V7h5l2-3h6l2 3h5v13ZM8 13h8m-4-4v8"/></svg><br>Hinzufügen</span>
    <span><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M4 8h16l1 13H3ZM8 10V7a4 4 0 0 1 8 0v3"/></svg><br>Gekauft</span>
    <span style="color:var(--ac)"><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><circle cx="12" cy="8" r="4"/><path d="M4 21a8 7 0 0 1 16 0"/></svg><br>Ich</span>
  </nav>
</div>
```

### 5-b Ich – Kontrolle und Sprache: Statt eines persönlichen Shopping-Profils stehen lokale Datenhaltung, direkt sichtbare Sprachwahl und eine kompakte Sparbilanz im Vordergrund.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="margin:50px 24px 0;font-size:16px;line-height:1.4;font-variant-numeric:tabular-nums">
    <div style="font:500 29px var(--font-head);letter-spacing:-1px">Ich</div>
    <div style="margin-top:24px;display:flex;align-items:center;justify-content:space-between">
      <div><span style="font:400 39px var(--font-head);letter-spacing:-1px">50,00 €</span><br><span style="font-size:14px;color:var(--mute)">Bestätigt gespart</span></div>
      <div style="text-align:right;font-size:15px;color:var(--mute);line-height:1.8">3 bewacht<br>1 gekauft</div>
    </div>
    <div style="margin-top:25px;padding-top:19px;border-top:1px solid var(--line);font:500 20px var(--font-head)">Sprache</div>
    <div style="color:var(--ac);line-height:49px;display:flex;align-items:center;justify-content:space-between">
      <span>Wie das iPhone</span>
      <svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M4 12l5 5L20 6"/></svg>
    </div>
    <div style="display:grid;grid-template-columns:1fr 1fr;line-height:44px;font-size:15px">
      <span>Deutsch</span><span>English</span>
      <span>Français</span><span>Español</span>
      <span>Italiano</span><span>Português</span>
      <span>Nederlands</span><span>Polski</span>
    </div>
    <div style="border-top:1px solid var(--line);margin-top:10px;display:flex;justify-content:space-between;align-items:center;min-height:50px">
      <span>Mitteilungen</span><span style="color:var(--ac)">Anpassen</span>
    </div>
    <div style="border-top:1px solid var(--line);display:flex;justify-content:space-between;align-items:center;min-height:50px">
      <span>Lowtag Plus</span><span style="color:var(--ac)">Verwalten</span>
    </div>
    <div style="border-top:1px solid var(--line);padding-top:16px;font-weight:500">Auf diesem iPhone</div>
    <div style="font-size:14px;color:var(--mute);margin-top:6px">Liste, Preise und Fristen bleiben lokal. Fotos verlassen das Gerät zur KI-Auswertung.</div>
    <div style="display:flex;justify-content:space-between;color:var(--ac);line-height:46px;font-size:15px">
      <span>Datenblatt öffnen</span><span>Daten löschen</span>
    </div>
  </main>
  <nav style="position:absolute;inset:auto 0 0;display:grid;grid-template-columns:repeat(4,1fr);padding:10px 0 26px;border-top:1px solid var(--line);text-align:center;font-size:13px;line-height:21px;color:var(--mute)">
    <span><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M5 21V6l4-4h6l4 4v6l-3 2 3 2v5Z"/><circle cx="12" cy="7" r="1.5"/></svg><br>Wache</span>
    <span><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M2 20V7h5l2-3h6l2 3h5v13ZM8 13h8m-4-4v8"/></svg><br>Hinzufügen</span>
    <span><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M4 8h16l1 13H3ZM8 10V7a4 4 0 0 1 8 0v3"/></svg><br>Gekauft</span>
    <span style="color:var(--ac)"><svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><circle cx="12" cy="8" r="4"/><path d="M4 21a8 7 0 0 1 16 0"/></svg><br>Ich</span>
  </nav>
</div>
```

**Datenschutzkorrektur [G]:** „Kein Konto“ und „Liste lokal“ sind gute Argumente. „Keine Daten verlassen Ihr Handy“ wäre dagegen falsch. Auch die Behauptung „nichts gespeichert“ darf erst nach Prüfung des Proxys, seiner Protokolle, des KI-Anbieters und möglicher Aufbewahrungsfristen veröffentlicht werden.

Ebenso bedeutet ein direkter Shopabruf nicht, dass keinerlei Datenübertragung stattfindet. Der Shop erhält technisch eine Anfrage. Die korrekte Einstufung im App-Store-Datenschutzformular muss sich an der tatsächlichen Implementierung orientieren.

### 6-a Bezahlseite – Ruhige Gegenüberstellung: Statt Kaufdruck, Rabattplaketten und dominanter Jahrespreiswerbung erklärt die Seite zuerst den kostenlosen Umfang und danach den konkreten Mehrwert des Abos.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="margin:42px 24px 0;font-size:16px;line-height:1.4;font-variant-numeric:tabular-nums">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <span style="display:flex;gap:9px;align-items:center;font:500 22px var(--font-head)">
        <svg width="27" height="34" viewBox="0 0 30 36" fill="none" stroke="currentColor" stroke-width="1.5" style="color:var(--ac)">
          <path d="M5 30V9l7-6h7l6 6v10l-5 3 5 3v5q0 3-3 3H8q-3 0-3-3Z"/><circle cx="15" cy="10" r="2.5"/><path d="M10 22h10"/>
        </svg>Lowtag Plus
      </span>
      <span style="display:flex;width:44px;height:44px;align-items:center;justify-content:center">
        <svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M5 5l14 14M19 5 5 19"/></svg>
      </span>
    </div>
    <div style="font:450 32px/1.25 var(--font-head);letter-spacing:-1px;margin-top:23px">Auch nach dem Kauf<br>den Preis im Blick.</div>
    <div style="margin-top:22px;color:var(--mute);font-size:15px">Gratis bleiben 3 Wachen mit Preisprüfung beim Öffnen der App.</div>
    <div style="margin-top:18px;border-top:1px solid var(--line);padding-top:15px;font-weight:500">Mit Plus erhalten Sie zusätzlich:</div>
    <div style="margin-top:12px;display:flex;align-items:center;gap:10px">
      <svg width="20" height="20" fill="none" stroke="currentColor" stroke-width="1.5" style="color:var(--ac)"><path d="M2 10l5 5L18 4"/></svg>Unbegrenzt viele Wachen
    </div>
    <div style="margin-top:12px;display:flex;align-items:center;gap:10px">
      <svg width="20" height="20" fill="none" stroke="currentColor" stroke-width="1.5" style="color:var(--ac)"><path d="M2 10l5 5L18 4"/></svg>Nachkauf-Wache mit Fristerinnerung
    </div>
    <div style="margin-top:12px;display:flex;align-items:center;gap:10px">
      <svg width="20" height="20" fill="none" stroke="currentColor" stroke-width="1.5" style="color:var(--ac)"><path d="M2 10l5 5L18 4"/></svg>Preisprüfung im Hintergrund
    </div>
    <div style="color:var(--mute);font-size:13px;margin:8px 0 19px 30px">Für unterstützte Links. iOS bestimmt die Prüfzeiten.</div>
    <div style="border:1.5px solid var(--ac);border-radius:var(--radius);padding:13px 15px;display:flex;align-items:center;justify-content:space-between">
      <div>Jährlich<br><span style="font-size:13px;color:var(--mute)">7 Tage gratis, danach</span></div>
      <span style="font:500 21px var(--font-head)">12,99 €/Jahr</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:59px;padding:0 16px">
      <span>Monatlich</span><span>1,99 €/Monat</span>
    </div>
    <div style="background:var(--ac2);color:var(--ac);text-align:center;border-radius:var(--radius);line-height:50px;font-weight:500;margin-top:8px">7 Tage kostenlos testen</div>
    <div style="font-size:13px;color:var(--mute);margin-top:12px">Danach 12,99 € jährlich. Automatische Verlängerung bis zur Kündigung. In Ihren Apple-Abos kündbar.</div>
    <div style="text-align:center;color:var(--ac);line-height:49px;font-size:15px">Gratis weiterverwenden</div>
    <div style="border-top:1px solid var(--line);display:flex;justify-content:space-between;align-items:center;min-height:48px;color:var(--ac);font-size:13px">
      <span>Wiederherstellen</span><span>Datenschutz</span><span>Bedingungen</span>
    </div>
  </main>
</div>
```

### 6-b Bezahlseite – Entscheidung zum Anlass: Statt allgemeiner Premiumwerbung erläutert eine konkrete Nachkauf-Situation den Nutzen, bevor zwei gleichberechtigte Abolaufzeiten zur Auswahl stehen.

```html
<div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <main style="margin:43px 24px 0;font-size:16px;line-height:1.4;font-variant-numeric:tabular-nums">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <span style="font:500 22px var(--font-head)">Lowtag Plus</span>
      <span style="color:var(--ac);line-height:44px">Nicht jetzt</span>
    </div>
    <div style="margin-top:23px;font:450 32px/1.25 var(--font-head);letter-spacing:-1px">Gekauft ist nicht<br>gleich erledigt.</div>
    <div style="margin-top:21px;color:var(--mute);font-size:14px">So funktioniert die Nachkauf-Wache</div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:13px">
      <div><span style="font-size:14px;color:var(--mute)">Bezahlt</span><br><span style="font:400 29px var(--font-head)">449 €</span></div>
      <svg width="94" height="32" fill="none" stroke="currentColor" stroke-width="1.5" style="color:var(--ok)">
        <path d="M1 5h30v11h31v11h30m-6-6 6 6-6 5"/>
      </svg>
      <div style="text-align:right"><span style="font-size:14px;color:var(--mute)">Später</span><br><span style="font:400 29px var(--font-head);color:var(--ok)">399 €</span></div>
    </div>
    <div style="font-size:15px;margin-top:16px">Lowtag meldet den Preisrückgang und erinnert Sie an Ihre Frist. Eine Erstattung ist nicht garantiert.</div>
    <div style="margin-top:19px;padding-top:16px;border-top:1px solid var(--line);font-size:15px">
      Außerdem: unbegrenzt viele Wachen und Hintergrundprüfungen für unterstützte Links.
    </div>
    <div style="font-size:13px;color:var(--mute);margin-top:6px">iOS legt die tatsächlichen Prüfzeiten fest.</div>
    <div style="margin-top:22px;font-weight:500">7 Tage gratis testen, danach:</div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:61px;border-bottom:1px solid var(--line);color:var(--ac)">
      <span style="display:flex;align-items:center;gap:12px">
        <svg width="20" height="20" fill="none" stroke="currentColor" stroke-width="1.5"><circle cx="10" cy="10" r="8"/><path d="M6 10l3 3 5-6"/></svg>Jährlich
      </span>
      <span style="font:500 21px var(--font-head)">12,99 €/Jahr</span>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:61px">
      <span style="display:flex;align-items:center;gap:12px">
        <svg width="20" height="20" fill="none" stroke="currentColor" stroke-width="1.5"><circle cx="10" cy="10" r="8"/></svg>Monatlich
      </span>
      <span style="font:450 20px var(--font-head)">1,99 €/Monat</span>
    </div>
    <div style="background:var(--ac2);color:var(--ac);border-radius:var(--radius);text-align:center;line-height:49px;font-weight:500;margin-top:7px">Jahresabo kostenlos testen</div>
    <div style="font-size:13px;color:var(--mute);margin-top:11px">Nach der Probe 12,99 € pro Jahr. Verlängert sich automatisch bis zur Kündigung im Apple-Account.</div>
    <div style="font-size:14px;margin-top:13px">Gratis: 3 Wachen, Prüfung beim Öffnen.</div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:50px;color:var(--ac);font-size:13px">
      <span>Wiederherstellen</span><span>Datenschutz</span><span>Bedingungen</span>
    </div>
  </main>
</div>
```

**Verbindliche Umsetzungshinweise zur Bezahlseite:**

| Punkt | Umsetzung |
|---|---|
| Preisquelle [G] | Lokalisierte Preise und Laufzeiten aus StoreKit übernehmen. Keine fest eingebauten Europreise in der ausgelieferten internationalen App. |
| Probeabo [G] | „7 Tage gratis“ nur bei festgestellter Berechtigung anzeigen. Sonst regulären Preis und passende Kaufbeschriftung verwenden. |
| Tarifwechsel [S] | Bei Monatsauswahl müssen Hauptknopf, Verlängerungsbetrag, Abrechnungszeitraum und Probehinweis gemeinsam wechseln. |
| Jahrespreis [S] | 12 × 1,99 € = 23,88 €. Der Jahrestarif spart gegenüber zwölf Monatszahlungen 10,89 €, rund 45,6 %. Keine zusätzliche Ersparnis erfinden. |
| Kündigung [G] | Automatische Verlängerung und Kündigungsmöglichkeit eindeutig erklären; Wiederherstellung sowie zugängliche Nutzungsbedingungen und Datenschutzerklärung vorsehen. |
| Hintergrundprüfung [G] | Keine garantierte Frequenz. Keine gekaufte Leistung suggerieren, die technisch nicht verfügbar ist. |
| Nachkauf [S] | Eine Händlererstattung niemals als Bestandteil des Abos verkaufen. Verkauft werden Beobachtung, Erinnerung und Unterstützung. |

**Preisurteil [E]:** 1,99 € monatlich und 12,99 € jährlich sind als Einstieg plausibel, aber nicht validiert. Ich würde zu Beginn daran festhalten. Das größere wirtschaftliche Risiko liegt nicht in einem um einen Euro zu niedrigen Jahrespreis, sondern in einer App, die nach dem ersten gelungenen Kauf nicht mehr gebraucht wird.

Die Nachkauf-Wache ist deshalb wichtiger für die langfristige Zahlungsbereitschaft als die bloße Freischaltung einer vierten Wache.

### Abgrenzungsprüfung für die zwölf Entwürfe

Die übermittelte Referenzbeschreibung reicht für eine konzeptionelle Abgrenzung, nicht für eine vollständige visuelle Konkurrenzprüfung. Insbesondere liegen keine aktuellen Referenzscreens für alle sechs Bereiche vor.

**Aufbau:** H = Hauptelement, A = Anordnung, D = Diagrammart, K = Hauptknöpfe, G = Gruppierung, S = Bildschirmaufteilung.

| Variante | Eigene Aufbauentscheidungen [E] | Eigene sichtbare Merkmale |
|---|---|---|
| 1-a | H, A, D, G, S | Zielkerbe, Zielspalt, freie Zahlen, Zustandssprache, reduzierte Farbwelt |
| 1-b | H, A, D, K, S | Großes Differenzfeld, Peilstriche, zweispaltige Preisenden, eigene Typografie |
| 2-a | H, A, K, G, S | Aufnahmezustand, offene Eingabezeilen, Zielpreisfläche, Prüfungssprache |
| 2-b | H, A, K, G | Linkherkunft, große Zieleingabe, Abstandsangabe, Haarlinien |
| 3-a | H, A, D, G, S | Unterbrochene Preistreppe, Tiefmarke, Vergleichspaar, eigene Schrift |
| 3-b | H, A, D, K, G | Messpunktnummern, seitliche Stufen, Preisprotokoll, Korrektursprache |
| 4-a | H, A, D, K, G, S | Große Resttage, Fristmaß, Differenzrechnung, sachliche Handlungsaufforderung |
| 4-b | H, A, D, K, G | Differenz als Hauptzahl, Treppenpfeil, Fristzeile, Handlungsfolge |
| 5-a | H, A, K, G | Bestätigte Bilanz, offene Zahlenzeile, Datenhinweis, kontofreie Sprache |
| 5-b | H, A, K, G, S | Sprachwahl als Satzspalten, kleine Bilanz, lokale Datenverwaltung, eigene Schrift |
| 6-a | H, A, K, G, S | Gratisumfang zuerst, dünne Tarifkontur, leichte Auswahl, klare Vertragssprache |
| 6-b | H, A, D, K, G, S | Kaufbeispiel, Stufenpfeil, Tarifzeilen, anlassbezogene Überschrift |

Die Varianten sind damit auf mindestens drei unterschiedliche Aufbauentscheidungen und mindestens vier sichtbare Eigenmerkmale ausgelegt. Eine tatsächlich bestandene Blindprüfung oder die Erfüllung der Zahlen gegenüber sämtlichen aktuellen idealo-Screens würde ich ohne Sichtvergleich nicht behaupten.

**Technische Grenzen der statischen Entwürfe [E]:**

- Die 390 × 844 px sind eine feste Vergleichsfläche, keine Empfehlung für starre Produktionslayouts.
- Die Entwürfe reservieren oben und unten Raum für die iPhone-Systemoberfläche. Die Systemleisten selbst sind nicht nachgebaut.
- Für die Umsetzung bedeuten 44 pt Mindestgröße echte Trefferflächen; kleine Textbeschriftungen und SVGs erhalten entsprechend größere unsichtbare Bedienbereiche.
- Die dynamische Fassung muss bei größerer Schrift vertikal scrollen, Texte umbrechen und Preisgruppen nötigenfalls untereinander setzen.
- Bei langen Übersetzungen muss insbesondere die untere Navigation geprüft werden. Die Übersetzung von „Hinzufügen“ darf nicht durch abgeschnittene Beschriftungen gelöst werden.
- Die HTML-Blöcke sind statische Layoutentwürfe, keine getesteten Browser-Screenshots. Pixelgenaue Überlauf-, Schrift- und Kontrastprüfungen stehen vor einer Produktionsfreigabe noch aus.

---

## 3. Empfehlung je Bildschirm nach A–F

Die Gewichtungen sind vorgegeben, die inhaltlichen Definitionen von A–F dagegen nicht. Ich verwende deshalb für die Auswahl folgendes **offengelegtes Bewertungsmodell [E]**, statt ein nicht übermitteltes Bewertungsschema zu erfinden.

| Kürzel | Gewicht | Bewertungskriterium |
|---|---:|---|
| A | 25 % | Kernnutzen und unmittelbare Verständlichkeit |
| B | 20 % | Vertrauen, sachliche Richtigkeit und Erwartungsmanagement |
| C | 15 % | Lesbarkeit, visuelle Hierarchie und Leichtigkeit |
| D | 10 % | Eigenständigkeit und Wiedererkennbarkeit |
| E | 20 % | Bedienführung, Handlungswahrscheinlichkeit und Produktwirkung |
| F | 10 % | Robustheit für Übersetzungen, größere Schrift und Erweiterungen |

Bewertung von 1 bis 5. Gewichteter Gesamtwert auf 100 Punkte umgerechnet. **Die Punkte sind Designurteile, keine empirischen Messwerte.**

### Gesamtbewertung

| Bildschirm | Variante | A | B | C | D | E | F | Gesamt |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Wache | **1-a** | 5 | 5 | 5 | 5 | 5 | 4 | **98** |
| | 1-b | 4 | 4 | 5 | 5 | 3 | 4 | 81 |
| Hinzufügen | **2-a** | 5 | 5 | 4 | 5 | 5 | 4 | **95** |
| | 2-b | 5 | 5 | 5 | 3 | 4 | 4 | 90 |
| Produkt | **3-a** | 5 | 5 | 5 | 5 | 4 | 3 | **92** |
| | 3-b | 4 | 5 | 4 | 4 | 5 | 4 | 88 |
| Gekauft | 4-a | 5 | 5 | 5 | 5 | 4 | 4 | 94 |
| | **4-b** | 5 | 5 | 5 | 5 | 5 | 4 | **98** |
| Ich | **5-a** | 5 | 5 | 5 | 4 | 5 | 5 | **98** |
| | 5-b | 4 | 5 | 4 | 3 | 4 | 3 | 80 |
| Bezahlseite | **6-a** | 5 | 5 | 5 | 4 | 5 | 4 | **96** |
| | 6-b | 5 | 5 | 4 | 5 | 4 | 3 | 89 |

### 1. Wache – **1-a**

| Kriterium | Begründung |
|---|---|
| A | Das erreichte Ziel steht sofort oben. Genau dafür hat der Nutzer die Wache angelegt. |
| B | Ursprünglicher Preis, aktueller Preis und Ziel bleiben voneinander unterscheidbar. |
| C | Eine große Zahl führt, zwei kleinere Differenzen folgen. Kein visueller Wettbewerb dreier gleichartiger Karten. |
| D | Zielkerbe und Zielspalt erscheinen gemeinsam und funktional. |
| E | Die wichtigste nächste Handlung ist unmittelbar erreichbar. In 1-b wird der bereits erreichte Kinderwagen unnötig nach unten geschoben. |
| F | Bei vielen Produkten lässt sich die Liste verlängern. Mehrere Zieltreffer benötigen eine eigene gruppierte Darstellung. |

**Entscheidung:** 1-a umsetzen. 1-b sieht auf einem einzelnen Präsentationsbild möglicherweise spektakulärer aus, priorisiert aber im entscheidenden Moment das falsche Produkt.

Wichtig für den Leerzustand: Wenn kein Ziel erreicht ist, keinen großen leeren Erfolgsbereich reservieren. Dann rückt die nächste offene Wache nach oben.

### 2. Hinzufügen – **2-a**

| Kriterium | Begründung |
|---|---|
| A | Der Nutzer erkennt den eigentlichen Unterschied von Lowtag: Ein vorhandenes Preisschild genügt für den Einstieg. |
| B | Die KI-Auswertung bleibt überprüfbar. Die fehlende automatische Ladenpreisquelle wird nicht verschwiegen. |
| C | Eingabezeilen und der Wunschpreis haben klar unterschiedliche Gewichtung. |
| D | Der Fotoablauf unterscheidet sich wesentlich stärker von einem Preisvergleichsportal als das Einfügen einer URL. |
| E | Die wichtigsten Korrekturen lassen sich vor dem Speichern erledigen. Keine zusätzlichen Bestätigungsschritte nötig. |
| F | Bei langen Produktbezeichnungen müssen die Felder wachsen. Die Tastatur erfordert eine scrollbare Produktionsfassung. |

**Entscheidung:** 2-a als Standard beim normalen Öffnen von „Hinzufügen“. 2-b bleibt als logischer Zustand erhalten, wenn der Nutzer bereits einen Link aus Safari teilt oder die Linkmethode auswählt.

Das ist keine Aufforderung, zwei konkurrierende Formulare zu bauen. Beide Eingabewege müssen dieselbe gespeicherte Produktstruktur verwenden.

### 3. Produkt-Detail – **3-a**

| Kriterium | Begründung |
|---|---|
| A | 299 € aktuell, 269 € Ziel und 30 € Abstand lassen sich sofort erfassen. |
| B | Vier tatsächlich erfasste Messungen werden nicht als vollständige Markthistorie ausgegeben. |
| C | Ein ruhiges Diagramm mit vier getrennten Preisstufen ist wesentlich leichter als ein dichtes Liniennetz. |
| D | Die Preistreppe besitzt das Potenzial, neben der Zielkerbe zum wiedererkennbaren Lowtag-Motiv zu werden. |
| E | Die Korrektur der Messpunkte ist erreichbar, benötigt gegenüber 3-b allerdings einen zusätzlichen Schritt. |
| F | Der Schwachpunkt ist die horizontale Skalierung bei vielen Messwerten. Dafür braucht es eine definierte Verdichtungsregel. |

**Entscheidung:** 3-a als Hauptansicht; das Messprotokoll aus 3-b als untergeordnete Ansicht hinter „Messpunkte prüfen“.

Die Diagrammart darf nicht zur Pflichtübung werden. Wenn erst ein Messpunkt vorliegt, zeigt Lowtag den Messpunkt und erklärt knapp, dass der Verlauf mit weiteren Prüfungen entsteht. Keine erfundenen Stufen.

### 4. Gekauft – **4-b**

| Kriterium | Begründung |
|---|---|
| A | 50 € Differenz erklären den wirtschaftlichen Nutzen schneller als eine große Resttagezahl. |
| B | Die Formulierung unterscheidet ausdrücklich zwischen Preisrückgang und Anspruch. |
| C | Die beiden Originalpreise sind direkt vergleichbar, die Frist bleibt deutlich sichtbar. |
| D | Der Wechsel vom Kaufpreis zur möglichen Rückforderung ist ein eigenständiges Produktkonzept. |
| E | „Anfrage vorbereiten“ führt zu einer greifbaren Handlung; „Erstattung eintragen“ schließt den Vorgang ab. |
| F | Die einschränkende Erklärung muss auch in längeren Übersetzungen vollständig lesbar bleiben. |

**Entscheidung:** 4-b ist der stärkste eigenständige Bildschirm der App.

Allerdings braucht es eine wichtige Prioritätsregel:

- **Preissenkung vorhanden:** Differenz zuerst, wie 4-b.
- **Mehrere Käufe mit offenen Fristen:** Dringlichste Frist zuerst.
- **Frist unmittelbar vor Ablauf:** Frist prominent wie in 4-a.
- **Keine Preissenkung:** Kaufdatum, Frist und letzte erfolgreiche Prüfung zeigen; keine künstliche Erfolgsgeschichte.

Genau hier liegt der Unterschied zwischen einer hübschen Oberfläche und einem brauchbaren Nachkaufwerkzeug.

### 5. Ich – **5-a**

| Kriterium | Begründung |
|---|---|
| A | Der Nutzer sieht zuerst, welchen nachweisbaren Nutzen die App für ihn hatte. |
| B | Bestätigte Ersparnis und offene Möglichkeiten werden getrennt; die externe Fotoauswertung wird benannt. |
| C | Eine große Zahl, eine kompakte Bestandszeile und zwei klare Themenbereiche genügen. |
| D | Die Sparbilanz ersetzt typische Profilbilder, Kontokästen und Werbebanner. |
| E | Sprache, Mitteilungen und Abonnement sind schnell erreichbar. |
| F | Eine separate Sprachansicht lässt sich wesentlich einfacher internationalisieren als acht dauerhaft sichtbare Auswahlfelder. |

**Entscheidung:** 5-a umsetzen. Die Sprachwahl aus 5-b wird eine Unterseite mit sofort wirksamer Auswahl.

Die acht Sprachen gehören selbstverständlich ins Produkt. Sie verdienen aber nicht dauerhaft ein Drittel des Profilbildschirms. Eine selten geänderte Einstellung darf die häufigeren Aufgaben nicht verdrängen.

### 6. Bezahlseite – **6-a**

| Kriterium | Begründung |
|---|---|
| A | Der Unterschied zwischen Gratis und Plus ist auch ohne Kenntnis des vorherigen Bedienablaufs verständlich. |
| B | Gratisumfang, Laufzeit, vollständiger Jahrespreis und Verlängerung werden sichtbar gemacht. |
| C | Ein einziger ausgewählter Tarif erhält eine feine Kontur. Keine konkurrierenden Verkaufsflächen. |
| D | Die zurückhaltende Markenführung unterscheidet sich von aggressiven Abo-Seiten, ohne künstliche Originalität zu erzwingen. |
| E | „Kostenlos testen“ und „Gratis weiterverwenden“ geben dem Nutzer eine klare Entscheidung. |
| F | Die Tariftexte lassen sich strukturiert aus StoreKit befüllen; einzelne lange Übersetzungen benötigen dennoch mehr Höhe. |

**Entscheidung:** 6-a als allgemeine Bezahlseite. 6-b ist ein sinnvoller späterer Test speziell beim Aufruf der Nachkauf-Wache, nicht die allgemeine Standardseite.

Ich würde die Bezahlseite beim ersten Start **nicht verpflichtend vor die erste Wache setzen**. Ein Nutzer, der noch kein einziges Produkt gespeichert hat, kann die Zuverlässigkeit des Dienstes nicht beurteilen. Bei einem so konkreten Werkzeug ist die erfolgreiche erste Wache das stärkere Verkaufsargument.

### Abschließende Auswahl

| Bereich | Umsetzen | Unbedingt übernehmen |
|---|---|---|
| Grundstil | **Tiefenlot** | Zielkerbe und Zielspalt |
| Start | **1-a** | Erreichte Ziele vor offenen Wachen |
| Hinzufügen | **2-a** | Überprüfbare Fotoerkennung und ehrliche Quellenangabe |
| Detail | **3-a** | Preistreppe mit echten Messpunkten |
| Gekauft | **4-b** | Reale Handlung nach einer Preissenkung |
| Ich | **5-a** | Bestätigte statt theoretische Ersparnis |
| Bezahlseite | **6-a** | Klarer Gratisumfang und vollständiger Abopreis |

**Mein strengstes Urteil zum gesamten Vorschlag:** Das größte Problem von Lowtag ist nicht die Gestaltung. Es ist die Lücke zwischen dem Versprechen „Jeder Preis wird bewacht“ und den tatsächlich verfügbaren Preisquellen.

Ein fotografiertes Ladenschild liefert keinen zukünftigen Ladenpreis. Eine beliebige URL garantiert keine auslesbaren Produktdaten. Hintergrundprüfungen sind keine garantierten Stundenalarme. Ein niedrigerer Preis nach dem Kauf garantiert keine Erstattung.

Auch die Eigenständigkeit gegenüber anderen Apps ist **[G]** ein gutes argumentatives Fundament für Apples Prüfung nach 4.3, aber keine Zulassungsgarantie. Entscheidend ist eine tatsächlich funktionierende, eigenständige Leistung, nicht die Zahl der geänderten Gestaltungselemente.

Mein empfohlenes, mit der beschriebenen Architektur wesentlich besser vereinbares Markenversprechen lautet deshalb:

> **Lowtag merkt sich Ihre Preise. Und meldet, wenn Ihr Wunschpreis erreicht ist.**

Ergänzend im Produkt:

> **Online automatisch prüfen. Ladenpreise per Foto aktualisieren. Auch nach dem Kauf weiter beobachten.**

Das ist weniger bequem als das ursprüngliche Versprechen, aber glaubwürdiger. Und Glaubwürdigkeit ist bei einer Abo-App, die ausdrücklich beim Sparen helfen will, ein Teil des Produkts.
