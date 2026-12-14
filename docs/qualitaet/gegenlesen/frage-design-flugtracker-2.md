# Gegenlesen: frage-design-flugtracker-2

Stand: 2026-12-14 22:40 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-flugtracker-2-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-flugtracker-2-soll.md docs/qualitaet/gegenlesen/eingabe/design-flugtracker-2/claude-1.jpg docs/qualitaet/gegenlesen/eingabe/design-flugtracker-2/claude-2.jpg docs/qualitaet/gegenlesen/eingabe/design-flugtracker-2/claude-3.jpg docs/qualitaet/gegenlesen/eingabe/design-flugtracker-2/claude-4.jpg docs/qualitaet/gegenlesen/eingabe/design-flugtracker-2/claude-5.jpg docs/qualitaet/gegenlesen/eingabe/design-flugtracker-2/claude-6.jpg docs/qualitaet/gegenlesen/eingabe/design-flugtracker-2/marktfuehrer-1.jpg docs/qualitaet/gegenlesen/eingabe/design-flugtracker-2/marktfuehrer-2.jpg docs/qualitaet/gegenlesen/eingabe/design-flugtracker-2/marktfuehrer-3.jpg docs/qualitaet/gegenlesen/eingabe/design-flugtracker-2/marktfuehrer-4.jpg docs/qualitaet/gegenlesen/eingabe/design-flugtracker-2/marktfuehrer-5.jpg docs/qualitaet/gegenlesen/eingabe/design-flugtracker-2/marktfuehrer-6.jpg docs/qualitaet/gegenlesen/eingabe/design-flugtracker-2/stil-lagune.jpg docs/qualitaet/gegenlesen/eingabe/design-flugtracker-2/stil-startlicht.jpg · geschätzte Kosten: 0.76 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

# Teil 1: Drei eigene Grundstile (unabhängig)

**Mein Ausgangsurteil:** Startbahn braucht nicht noch eine andere Akzentfarbe für dieselbe Bordkarte. Die drei Claude-Entwürfe sind gestalterisch näher beieinander, als ihre Namen vermuten lassen. Die eigentliche Chance liegt in einem eigenen Umgang mit Zeit, Typografie und Informationshierarchie.

**Kennzeichnung der Aussagen:**

- **[B] Belegt:** unmittelbar aus den vorgelegten Bildern und Dokumenten ersichtlich oder rechnerisch nachvollziehbar.
- **[G] Gedächtniswissen:** fachliches Wissen ohne aktuelle externe Überprüfung, insbesondere zu EU 261, Schriftarten und Plattformkonventionen.
- **[U] Urteil:** meine gestalterische Bewertung, Empfehlung oder Schätzung. Keine Nutzerstudie.

Die neuen Entwürfe folgen dem aktuellen Auftrag: fünf Menüpunkte einschließlich **Rechte**. Die ältere Vier-Punkte-Vorgabe P1 und die Festlegung auf Geist/Kobalt behandle ich als durch den aktuellen Gestaltungsauftrag überholt.

## 1.1 Grundstil „Taktlinie“

**Idee:** Eine Flug-App, deren visuelle Identität aus der Zeit selbst entsteht. Große, sehr leichte Ziffern, zwei kurze farbige Striche als Doppelpunkt und präzise Zeitachsen. Ein kräftiges Himbeerrot auf kühlem, fast weißem Grund. Keine klassische Airline-Farbwelt.

**Leitgedanke:** Die App zeigt nicht einfach, welchen Flug ich habe. Sie zeigt, wie viel Zeit ich habe.

| Merkmal | Gestaltung |
|---|---|
| Hintergrund | Fast weißes, leicht bläuliches Grau |
| Typografie | Onest für Informationen, Outfit für Zahlen und Überschriften |
| Hauptakzent | Himbeerrot, sparsam eingesetzt |
| Zweitakzent | Dunkles Grün ausschließlich für positive Zustände |
| Markenzeichen | Zweistrich-Doppelpunkt und maßstäbliche Zeitlinie |
| Bordkarte | Weiß, dezente vertikale Perforation, kaum wahrnehmbarer Schatten |
| Umstieg | Echte Zeitachse mit Zeitpunkten statt mehrfarbiger Balkenbeschriftung |
| Rechte | Große Zahl mit kleinerem Währungszeichen, offene Voraussetzungen unmittelbar darunter |
| Risiko | Zu viel Himbeerrot würde die App in Richtung Lifestyle oder Banking verschieben |

```css
:root {
  --bg:        #F7F9FC;
  --fg:        #142338;
  --mute:      #58687D;
  --ac:        #AC1357;
  --ac2:       #087052;
  --card:      #FFFFFF;
  --line:      #DCE3EC;
  --radius:    18px;
  --font:      "Onest", sans-serif;
  --font-head: "Outfit", sans-serif;
  --onac:      #FFFFFF;
}
```

Google Fonts: [Onest](https://fonts.google.com/specimen/Onest) · [Outfit](https://fonts.google.com/specimen/Outfit)

**[U] Besonderheit:** Der Stil besitzt ein Merkmal, das auch in Schwarz-Weiß funktionieren würde. Das ist für mich wesentlich überzeugender als eine Marke, die ausschließlich durch ihren Blauton erkennbar sein soll.

---

## 1.2 Grundstil „Sichtweite“

**Idee:** Eine außergewöhnlich ruhige, präzise Reise-App. Reinweiß, dunkles Blattgrün, offene horizontale Flächen und eine durchgehende vertikale Ausrichtung der Reiseabschnitte.

Nicht an Flughafenanzeigen orientiert, sondern an hochwertigen, modernen Navigationsinstrumenten.

| Merkmal | Gestaltung |
|---|---|
| Hintergrund | Reines Weiß |
| Typografie | Public Sans für Informationen, Barlow Light für große Zahlen |
| Hauptakzent | Kräftiges Blattgrün, ausdrücklich kein Petrol |
| Zweitakzent | Gedämpftes Rot ausschließlich für Probleme |
| Markenzeichen | Eine feine vertikale Reisachse verbindet Abflug, Umstieg und Ankunft |
| Bordkarte | Fast flächenlos, nur durch Ausrichtung und eine feine Trennlinie strukturiert |
| Umstieg | Vertikale Zeitfolge mit eingerückter Pufferangabe |
| Rechte | Betrag links, daneben zweizeilige Einordnung des Ergebnisses |
| Risiko | Grün kann fälschlich als Bestätigung verstanden werden; deshalb keine grünen unbekannten Zustände |

```css
:root {
  --bg:        #FFFFFF;
  --fg:        #15271F;
  --mute:      #52665D;
  --ac:        #176639;
  --ac2:       #BB3443;
  --card:      #F5FAF7;
  --line:      #DDE8E1;
  --radius:    16px;
  --font:      "Public Sans", sans-serif;
  --font-head: "Barlow", sans-serif;
  --onac:      #FFFFFF;
}
```

Google Fonts: [Public Sans](https://fonts.google.com/specimen/Public+Sans) · [Barlow](https://fonts.google.com/specimen/Barlow)

**[U] Besonderheit:** Das wäre mein Entwurf für eine App, die auch Geschäftsreisende über mehrere Jahre täglich verwenden sollen. Er ist weniger auffällig als Taktlinie, aber möglicherweise langfristig angenehmer.

---

## 1.3 Grundstil „Luftraum“

**Idee:** Eine moderne, fast schwerelose App mit kräftigem Irisviolett und einer sehr offenen, asymmetrischen Typografie. Die Destination ist die Hauptinformation, die Uhrzeit die zweite visuelle Ebene.

Der Entwurf verzichtet bewusst auf die übliche symmetrische Darstellung zweier gleich großer Flughafencodes.

| Merkmal | Gestaltung |
|---|---|
| Hintergrund | Sehr helles, kühles Lavendelgrau |
| Typografie | Figtree für Text, Sora für große Zahlen und Ortsnamen |
| Hauptakzent | Irisviolett |
| Zweitakzent | Dunkles Rosenrot für Verspätungen |
| Markenzeichen | Großer Zielort, darunter eine schmale horizontale Flugbahn mit versetzten Zeitangaben |
| Bordkarte | Asymmetrische, helle Informationsfläche mit seitlichem Abschnitt für Gate und Sitz |
| Umstieg | Zwei Zeitmarken mit dazwischenstehendem Puffer als Zahl |
| Rechte | Betrag und Prüfgrund in einer asymmetrischen typografischen Komposition |
| Risiko | Violett ist inzwischen auch bei generischen KI- und Finanzprodukten verbreitet |

```css
:root {
  --bg:        #F8F8FE;
  --fg:        #201F35;
  --mute:      #62617A;
  --ac:        #6039CB;
  --ac2:       #B6264D;
  --card:      #FFFFFF;
  --line:      #E1E1EF;
  --radius:    20px;
  --font:      "Figtree", sans-serif;
  --font-head: "Sora", sans-serif;
  --onac:      #FFFFFF;
}
```

Google Fonts: [Figtree](https://fonts.google.com/specimen/Figtree) · [Sora](https://fonts.google.com/specimen/Sora)

**[U] Besonderheit:** Dieser Entwurf hätte vermutlich das größte Potenzial für aufmerksamkeitsstarke App-Store-Screenshots. Er ist aber nicht automatisch die beste Arbeitsoberfläche für den Flughafen.

### Vergleich der drei eigenen Richtungen

| | Taktlinie | Sichtweite | Luftraum |
|---|---|---|---|
| Wichtigste Information | Verfügbare Zeit | Reiseablauf | Zielort |
| Visuelles Grundprinzip | Horizontale Zeitachse | Vertikale Reisachse | Asymmetrische Typografie |
| Charakter | Präzise, eigenständig | Ruhig, souverän | Ausdrucksstark, leicht |
| Markenmerkmal ohne Farbe erkennbar | Ja | Ja | Eingeschränkt |
| Gefahr eines generischen KI-Looks | Gering | Gering | Mittel |
| Meine Wahl für die Ausarbeitung | **Ja** | Nein | Nein |

## 1.4 Bester eigener Stil: Taktlinie – Bildschirm 1 „Start“

Folgende Änderungen gegenüber dem vorliegenden Aufbau sind beabsichtigt:

1. **Die Abflugzeit bekommt tatsächlich Gewicht durch Größe, nicht durch Fettdruck.**
2. **Das Gate ist die zweitwichtigste Information.** Es steht unmittelbar neben der Abflugzeit.
3. Die Bordkarte wiederholt die große Abflugzeit nicht.
4. Der Umstieg zeigt nachvollziehbare Zeitpunkte statt drei unterschiedlich eingefärbter Textsegmente.
5. Der Zeitpuffer endet am angenommenen Gateschluss, nicht erst beim Abflug.
6. Bereits oben dargestellte Flüge werden unten nicht erneut vollständig aufgelistet.
7. „Beispieldaten“ ist lesbar und kein dekorativer Kleinstaufdruck.

**[B] Rechenbeispiel für den Entwurf:** 08:15 Uhr Ankunft + 32 Minuten angenommene Wegezeit = 08:47 Uhr am Gate. Bis zum beispielhaften Gateschluss um 09:45 Uhr bleiben 58 Minuten. Der Anschlussflug startet um 10:05 Uhr.

Die Wegezeit und der Gateschluss sind ausdrücklich zusätzliche **Beispielannahmen**, keine recherchierten Flugdaten.

**Technischer Hinweis:** Beide HTML-Entwürfe sind eigenständige Fragmente mit jeweils genau einem äußeren `div` von 390 × 844 px, CSS-Variablen, Inline-SVG und ohne JavaScript. Google Fonts wird über CSS geladen. Die Entwürfe sind hier nicht im Browser gerendert oder pixelweise überprüft worden. Für die native App sollten die Schriften lokal eingebunden werden.

```html
<style>
@import url('https://fonts.googleapis.com/css2?family=Onest:wght@300;400;500;600;700&family=Outfit:wght@300;400;500;600&display=swap');

body { margin: 0; }

#takt-start {
  --bg: #F7F9FC;
  --fg: #142338;
  --mute: #58687D;
  --ac: #AC1357;
  --ac2: #087052;
  --card: #FFFFFF;
  --line: #DCE3EC;
  --radius: 18px;
  --font: "Onest", sans-serif;
  --font-head: "Outfit", sans-serif;
  --onac: #FFFFFF;
  --shadow: 0 3px 13px rgba(20,35,56,.055);
  --gutter: 22px;
  --nav-height: 83px;

  position: relative;
  width: 390px;
  height: 844px;
  overflow: hidden;
  background: var(--bg);
  color: var(--fg);
  font: 400 14px/1.4 var(--font);
  font-variant-numeric: tabular-nums;
  -webkit-font-smoothing: antialiased;
}

#takt-start,
#takt-start * { box-sizing: border-box; }

#takt-start :is(h1,h2,p) { margin: 0; }

#takt-start button {
  font: inherit;
  color: inherit;
  border: 0;
  background: none;
  padding: 0;
}

#takt-start svg {
  display: block;
  flex-shrink: 0;
}

#takt-start .row {
  display: flex;
  align-items: center;
  justify-content: space-between;
}

#takt-start .status {
  height: 44px;
  padding: 0 28px;
  font-size: 14px;
  font-weight: 600;
}

#takt-start main { padding: 0 var(--gutter); }

#takt-start .top { height: 56px; }

#takt-start h1 {
  font: 600 32px/1.1 var(--font-head);
  letter-spacing: -.9px;
}

#takt-start .tools {
  display: flex;
  align-items: center;
  gap: 6px;
  margin-right: -10px;
}

#takt-start .example {
  color: var(--mute);
  font-size: 12px;
  font-weight: 500;
}

#takt-start .add {
  display: grid;
  place-items: center;
  color: var(--ac);
  width: 44px;
  height: 44px;
}

#takt-start .departure { margin-top: 20px; }

#takt-start .labels {
  color: var(--mute);
  font-size: 14px;
  font-weight: 500;
}

#takt-start .hero {
  align-items: baseline;
  margin-top: 3px;
}

#takt-start .clock {
  display: inline-flex;
  align-items: center;
  font: 300 82px/1.06 var(--font-head);
  letter-spacing: -4px;
  margin-left: -3px;
}

#takt-start .colon {
  display: flex;
  flex-direction: column;
  gap: 13px;
  margin: 7px 7px 0 10px;
}

#takt-start .colon::before,
#takt-start .colon::after {
  content: "";
  width: 8px;
  height: 3px;
  border-radius: 2px;
  background: var(--ac);
}

#takt-start .gate {
  font: 400 40px/1 var(--font-head);
  letter-spacing: -1.3px;
}

#takt-start .ticket {
  display: grid;
  grid-template-columns: 1fr 81px;
  height: 123px;
  margin-top: 17px;
  background: var(--card);
  border-radius: var(--radius);
  box-shadow: var(--shadow);
}

#takt-start .route {
  padding: 15px 17px;
  display: flex;
  flex-direction: column;
  justify-content: space-between;
}

#takt-start .iata {
  font: 400 34px/1 var(--font-head);
  letter-spacing: -.9px;
}

#takt-start .cities {
  color: var(--mute);
  font-size: 13px;
}

#takt-start .flight-meta {
  font-size: 13px;
  font-weight: 500;
}

#takt-start .stub {
  margin: 12px 0;
  border-left: 1px dashed var(--line);
  display: flex;
  flex-direction: column;
  justify-content: space-evenly;
  text-align: center;
}

#takt-start .stub small {
  display: block;
  color: var(--mute);
  font-size: 11px;
}

#takt-start .stub strong {
  display: block;
  font: 500 21px/1.15 var(--font-head);
}

#takt-start .change { margin-top: 32px; }

#takt-start h2 {
  font: 600 17px/1.3 var(--font);
  letter-spacing: -.45px;
}

#takt-start .buffer {
  font-size: 13px;
  font-weight: 600;
  color: var(--ac2);
}

#takt-start .axis { margin-top: 18px; }

#takt-start .moments {
  display: grid;
  grid-template-columns: 35.55% 1fr;
  position: relative;
  margin-top: 6px;
}

#takt-start .moment {
  display: flex;
  flex-direction: column;
  gap: 2px;
}

#takt-start .moment b {
  font: 500 19px/1.2 var(--font-head);
}

#takt-start .moment small {
  font-size: 12px;
  color: var(--mute);
  white-space: nowrap;
}

#takt-start .moment.mid {
  position: absolute;
  left: 35.55%;
  transform: translateX(-50%);
  text-align: center;
}

#takt-start .moment.end { text-align: right; }

#takt-start .note {
  color: var(--mute);
  margin-top: 12px;
  font-size: 12px;
  line-height: 1.45;
}

#takt-start .upcoming { margin-top: 28px; }

#takt-start .section-heading {
  height: 42px;
  border-bottom: 1px solid var(--line);
}

#takt-start .history {
  min-height: 42px;
  font-size: 13px;
  font-weight: 500;
  color: var(--ac);
}

#takt-start .flight {
  width: 100%;
  height: 71px;
  display: grid;
  grid-template-columns: 81px 1fr 47px 13px;
  gap: 5px;
  align-items: center;
  text-align: left;
  border-bottom: 1px solid var(--line);
}

#takt-start .flight time {
  font: 400 25px/1 var(--font-head);
  letter-spacing: -.6px;
}

#takt-start .flight strong {
  display: block;
  font-size: 15px;
  font-weight: 600;
}

#takt-start .flight small {
  display: block;
  margin-top: 3px;
  color: var(--mute);
  font-size: 12px;
}

#takt-start .date {
  color: var(--mute);
  text-align: right;
  font-size: 13px;
}

#takt-start .chevron { color: var(--mute); }

#takt-start nav {
  position: absolute;
  bottom: 0;
  left: 0;
  right: 0;
  height: var(--nav-height);
  background: var(--card);
  border-top: 1px solid var(--line);
  display: grid;
  grid-template-columns: repeat(5,1fr);
  padding: 10px 7px 21px;
}

#takt-start nav button {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: flex-start;
  gap: 5px;
  color: var(--mute);
  font-size: 11px;
  font-weight: 500;
}

#takt-start nav svg {
  width: 23px;
  height: 23px;
  fill: none;
  stroke: currentColor;
  stroke-width: 1.6;
  stroke-linecap: round;
  stroke-linejoin: round;
}

#takt-start nav [aria-current="page"] {
  color: var(--ac);
  font-weight: 600;
}
</style>

<div id="takt-start" lang="de">
  <header class="status row" aria-hidden="true">
    <span>9:41</span>
    <svg width="67" height="15" viewBox="0 0 67 15">
      <g fill="currentColor">
        <rect x="0" y="9" width="3" height="5" rx=".6"/>
        <rect x="4" y="7" width="3" height="7" rx=".6"/>
        <rect x="8" y="4" width="3" height="10" rx=".6"/>
        <rect x="12" y="1" width="3" height="13" rx=".6"/>
      </g>
      <g fill="none" stroke="currentColor" stroke-width="1.7"
         stroke-linecap="round">
        <path d="M21 5Q28-1 35 5M24 8Q28 4 32 8M27 11Q28 10 29 11"/>
      </g>
      <rect x="41" y="2" width="23" height="11" rx="3"
            fill="none" stroke="currentColor" opacity=".45"/>
      <rect x="43" y="4" width="18" height="7" rx="1.5"
            fill="currentColor"/>
      <path d="M66 6v3" stroke="currentColor" stroke-width="1.5"/>
    </svg>
  </header>

  <main>
    <section class="top row">
      <h1>Flüge</h1>
      <span class="tools">
        <span class="example">Beispieldaten</span>
        <button class="add" aria-label="Flug hinzufügen">
          <svg width="25" height="25" viewBox="0 0 24 24"
               fill="none" stroke="currentColor" stroke-width="1.8"
               stroke-linecap="round">
            <path d="M12 4v16M4 12h16"/>
          </svg>
        </button>
      </span>
    </section>

    <section class="departure">
      <p class="labels row">
        <span>Morgen · Di., 15. Dez.</span>
        <span>Gate</span>
      </p>

      <p class="hero row">
        <time class="clock" datetime="2026-12-15T06:50"
              aria-label="06:50 Uhr">
          <span>06</span>
          <i class="colon" aria-hidden="true"></i>
          <span>50</span>
        </time>
        <span class="gate">F27</span>
      </p>

      <article class="ticket" aria-label="Flug OS 111">
        <section class="route">
          <p class="iata row">
            <span>VIE</span>
            <svg width="77" height="24" viewBox="0 0 77 24"
                 aria-hidden="true">
              <path d="M0 12H26M51 12H77"
                    stroke="var(--line)" stroke-width="1.2"/>
              <path d="M28 12l8-1 4-7h2l-1 7 6 1
                       -6 1 1 7h-2l-4-7-8-1z"
                    fill="var(--ac)"/>
            </svg>
            <span>FRA</span>
          </p>

          <p class="cities row">
            <span>Wien</span>
            <span>Frankfurt</span>
          </p>

          <p class="flight-meta row">
            <span>OS 111 · A320</span>
            <span>An 08:15</span>
          </p>
        </section>

        <aside class="stub">
          <p><small>Terminal</small><strong>3</strong></p>
          <p><small>Sitz</small><strong>14A</strong></p>
        </aside>
      </article>
    </section>

    <section class="change">
      <header class="row">
        <h2>Umstieg in Frankfurt</h2>
        <span class="buffer">58 Min. Puffer · gut</span>
      </header>

      <svg class="axis" width="346" height="16"
           viewBox="0 0 346 16" role="img"
           aria-label="32 Minuten Weg, danach 58 Minuten Puffer">
        <path d="M1 8H123" stroke="var(--mute)"
              stroke-width="2" stroke-dasharray="3 4"/>
        <path d="M123 8H345" stroke="var(--ac2)"
              stroke-width="2.5"/>
        <path d="M1 3V13M345 3V13"
              stroke="var(--fg)" stroke-width="1.5"/>
        <path d="M123 1V15"
              stroke="var(--ac)" stroke-width="2"/>
      </svg>

      <section class="moments">
        <span class="moment">
          <b>08:15</b><small>Ankunft</small>
        </span>
        <span class="moment mid">
          <b>08:47</b><small>Am Gate*</small>
        </span>
        <span class="moment end">
          <b>09:45</b><small>Gateschluss</small>
        </span>
      </section>

      <p class="note">* 32 Min. für den Weg zum Gate geschätzt.</p>
    </section>

    <section class="upcoming">
      <header class="section-heading row">
        <h2>Weitere Flüge</h2>
        <button class="history">Vergangene</button>
      </header>

      <button class="flight">
        <time>10:05</time>
        <span>
          <strong>New York JFK</strong>
          <small>LH 400 · ab Frankfurt</small>
        </span>
        <span class="date">15.12.</span>
        <svg class="chevron" width="13" height="18"
             viewBox="0 0 13 18" fill="none"
             stroke="currentColor" stroke-width="1.4"
             stroke-linecap="round" stroke-linejoin="round">
          <path d="M4 4l5 5-5 5"/>
        </svg>
      </button>

      <button class="flight">
        <time>18:40</time>
        <span>
          <strong>Wien</strong>
          <small>OS 88</small>
        </span>
        <span class="date">20.12.</span>
        <svg class="chevron" width="13" height="18"
             viewBox="0 0 13 18" fill="none"
             stroke="currentColor" stroke-width="1.4"
             stroke-linecap="round" stroke-linejoin="round">
          <path d="M4 4l5 5-5 5"/>
        </svg>
      </button>
    </section>
  </main>

  <nav aria-label="Hauptmenü">
    <button aria-current="page">
      <svg viewBox="0 0 24 24">
        <path d="M3 14l7-3 7-7q2-2 3-1t-1 3l-6 7
                 -2 7-2-1v-5l-5 2z"/>
        <path d="M4 7l2-1 6 2"/>
      </svg>
      Flüge
    </button>

    <button>
      <svg viewBox="0 0 24 24">
        <circle cx="10.5" cy="10.5" r="6.5"/>
        <path d="M15.5 15.5L21 21"/>
      </svg>
      Suche
    </button>

    <button>
      <svg viewBox="0 0 24 24">
        <path d="M6 3h9l4 4v14H6zM15 3v5h4"/>
        <path d="M9 12h7M9 16h5"/>
      </svg>
      Rechte
    </button>

    <button>
      <svg viewBox="0 0 24 24">
        <rect x="5" y="3" width="14" height="18" rx="2"/>
        <path d="M9 3v18M12 8h4M12 12h4"/>
      </svg>
      Logbuch
    </button>

    <button>
      <svg viewBox="0 0 24 24">
        <circle cx="12" cy="8" r="3.7"/>
        <path d="M4 21c0-7 16-7 16 0"/>
      </svg>
      Ich
    </button>
  </nav>
</div>
```

**Strenger Einwand zum eigenen Entwurf:** Ein berechneter Umstieg ist nur dann ein Produktvorteil, wenn die erforderlichen Informationen vorliegen. Ohne zuverlässige Wegezeit, Gateschluss und aktuelle Ankunft darf die App keinen präzisen, grünen Sicherheitspuffer behaupten. Bei fehlenden Daten muss beispielsweise „Umsteigezeit 1 h 50 min · Gateschluss unbekannt“ erscheinen.

## 1.5 Bester eigener Stil: Taktlinie – Bildschirm 4 „Fluggastrechte“

Hier weiche ich bewusst stärker vom Claude-Entwurf ab.

**Der Rechte-Prüfer ist keine dekorative Zusatzfunktion. Er ist der stärkste erkennbare Differenzierungsansatz des gesamten Soll-Konzepts.** Entsprechend muss dieser Bildschirm vor allem Vertrauen erzeugen.

Drei konkrete Korrekturen an der Vorlage:

| Punkt | Problem | Konsequenz für meinen Entwurf |
|---|---|---|
| Berechnungsgrundlage | [B] Claude zeigt für Palma–Wien 1.362 km. [U] Eine überschlägige Großkreisrechnung ergibt eher rund 1.460 km. | Beispielwert als Näherung kennzeichnen. Koordinaten und Berechnung vor Freigabe verifizieren. |
| Anspruch | [G] Die Verspätungsdauer allein belegt noch keinen durchsetzbaren Zahlungsanspruch. | Unbekannte Ursache direkt unter der Summe erläutern, nicht erst im Kleingedruckten. |
| Verjährung | [G] Die deutsche Regelverjährung ist keine einheitliche EU-261-Frist. Bei Palma–Wien ist ihre Anwendung nicht allein aufgrund der App-Sprache begründet. | Kein erfundenes konkretes Fristdatum; offene Frist sichtbar ausweisen. |

Der Betrag bleibt prominent. Die App darf aber nicht optisch so tun, als seien die 250 Euro bereits zugesprochen.

```html
<style>
@import url('https://fonts.googleapis.com/css2?family=Onest:wght@300;400;500;600;700&family=Outfit:wght@300;400;500;600&display=swap');

body { margin: 0; }

#takt-rechte {
  --bg: #F7F9FC;
  --fg: #142338;
  --mute: #58687D;
  --ac: #AC1357;
  --ac2: #087052;
  --card: #FFFFFF;
  --line: #DCE3EC;
  --radius: 18px;
  --font: "Onest", sans-serif;
  --font-head: "Outfit", sans-serif;
  --onac: #FFFFFF;
  --gutter: 22px;
  --nav-height: 83px;

  position: relative;
  width: 390px;
  height: 844px;
  overflow: hidden;
  background: var(--bg);
  color: var(--fg);
  font: 400 14px/1.4 var(--font);
  font-variant-numeric: tabular-nums;
  -webkit-font-smoothing: antialiased;
}

#takt-rechte,
#takt-rechte * { box-sizing: border-box; }

#takt-rechte :is(h1,h2,p,dl,dd) { margin: 0; }

#takt-rechte button {
  padding: 0;
  font: inherit;
  color: inherit;
  background: none;
  border: 0;
}

#takt-rechte svg {
  display: block;
  flex-shrink: 0;
}

#takt-rechte .row {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

#takt-rechte .status {
  height: 44px;
  padding: 0 28px;
  font-size: 14px;
  font-weight: 600;
}

#takt-rechte main { padding: 0 var(--gutter); }

#takt-rechte .top { height: 56px; }

#takt-rechte h1 {
  font: 600 30px/1.1 var(--font-head);
  letter-spacing: -.9px;
}

#takt-rechte .example {
  color: var(--mute);
  font-size: 12px;
  font-weight: 500;
}

#takt-rechte .flight-picker {
  width: 100%;
  min-height: 45px;
  font-size: 13px;
  font-weight: 500;
  color: var(--mute);
  border-bottom: 1px solid var(--line);
  text-align: left;
}

#takt-rechte .flight-picker svg { color: var(--ac); }

#takt-rechte .result { margin-top: 24px; }

#takt-rechte .overline {
  font-size: 15px;
  font-weight: 500;
  color: var(--mute);
}

#takt-rechte .amount {
  display: flex;
  align-items: baseline;
  gap: 13px;
  margin: 0 0 0 -3px;
  font: 300 88px/1.07 var(--font-head);
  letter-spacing: -4px;
}

#takt-rechte .currency {
  color: var(--ac);
  font: 300 52px/1 var(--font-head);
  letter-spacing: -1.8px;
}

#takt-rechte .condition {
  margin-top: 13px;
}

#takt-rechte .condition-title {
  display: flex;
  align-items: center;
  gap: 9px;
  font-size: 15px;
  font-weight: 600;
}

#takt-rechte .signature {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

#takt-rechte .signature::before,
#takt-rechte .signature::after {
  content: "";
  width: 9px;
  height: 2px;
  border-radius: 1px;
  background: var(--ac);
}

#takt-rechte .explanation {
  margin-top: 6px;
  color: var(--mute);
  font-size: 13px;
  line-height: 1.48;
}

#takt-rechte .checks { margin-top: 23px; }

#takt-rechte h2 {
  font: 600 17px/1.3 var(--font);
  letter-spacing: -.35px;
}

#takt-rechte .checks-title { margin-bottom: 8px; }

#takt-rechte .law {
  font-size: 13px;
  color: var(--mute);
}

#takt-rechte dl {
  display: grid;
  grid-template-columns: 1fr auto;
  align-items: center;
}

#takt-rechte dt,
#takt-rechte dd {
  display: flex;
  align-items: center;
  min-height: 42px;
  border-top: 1px solid var(--line);
  font-size: 13px;
}

#takt-rechte dt { color: var(--mute); }

#takt-rechte dd {
  gap: 8px;
  justify-content: flex-end;
  text-align: right;
  font-weight: 500;
}

#takt-rechte dd svg {
  width: 15px;
  height: 15px;
  stroke: var(--ac2);
  fill: none;
  stroke-width: 1.8;
  stroke-linecap: round;
  stroke-linejoin: round;
}

#takt-rechte .deadline {
  border-top: 1px solid var(--line);
  padding-top: 14px;
}

#takt-rechte .deadline strong {
  font-size: 14px;
  font-weight: 600;
}

#takt-rechte .open {
  font-size: 14px;
  font-weight: 500;
  color: var(--ac);
}

#takt-rechte .deadline p {
  margin-top: 5px;
  color: var(--mute);
  font-size: 12px;
  line-height: 1.45;
}

#takt-rechte .copy {
  margin-top: 20px;
  width: 100%;
  min-height: 55px;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 10px;
  background: var(--ac);
  color: var(--onac);
  border-radius: var(--radius);
  font-weight: 600;
  font-size: 15px;
}

#takt-rechte .footer-note {
  margin-top: 10px;
  font-size: 12px;
  color: var(--mute);
  line-height: 1.45;
}

#takt-rechte nav {
  position: absolute;
  bottom: 0;
  left: 0;
  right: 0;
  height: var(--nav-height);
  background: var(--card);
  border-top: 1px solid var(--line);
  display: grid;
  grid-template-columns: repeat(5,1fr);
  padding: 10px 7px 21px;
}

#takt-rechte nav button {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: flex-start;
  gap: 5px;
  color: var(--mute);
  font-size: 11px;
  font-weight: 500;
}

#takt-rechte nav svg {
  width: 23px;
  height: 23px;
  fill: none;
  stroke: currentColor;
  stroke-width: 1.6;
  stroke-linecap: round;
  stroke-linejoin: round;
}

#takt-rechte nav [aria-current="page"] {
  color: var(--ac);
  font-weight: 600;
}
</style>

<div id="takt-rechte" lang="de">
  <header class="status row" aria-hidden="true">
    <span>9:41</span>
    <svg width="67" height="15" viewBox="0 0 67 15">
      <g fill="currentColor">
        <rect x="0" y="9" width="3" height="5" rx=".6"/>
        <rect x="4" y="7" width="3" height="7" rx=".6"/>
        <rect x="8" y="4" width="3" height="10" rx=".6"/>
        <rect x="12" y="1" width="3" height="13" rx=".6"/>
      </g>
      <g fill="none" stroke="currentColor" stroke-width="1.7"
         stroke-linecap="round">
        <path d="M21 5Q28-1 35 5M24 8Q28 4 32 8M27 11Q28 10 29 11"/>
      </g>
      <rect x="41" y="2" width="23" height="11" rx="3"
            fill="none" stroke="currentColor" opacity=".45"/>
      <rect x="43" y="4" width="18" height="7" rx="1.5"
            fill="currentColor"/>
      <path d="M66 6v3" stroke="currentColor" stroke-width="1.5"/>
    </svg>
  </header>

  <main>
    <section class="top row">
      <h1>Fluggastrechte</h1>
      <span class="example">Beispieldaten</span>
    </section>

    <button class="flight-picker row" aria-label="Anderen Flug wählen">
      <span>EW 9581 · Palma → Wien · 02.11.2026</span>
      <svg width="19" height="19" viewBox="0 0 24 24"
           fill="none" stroke="currentColor" stroke-width="1.8"
           stroke-linecap="round" stroke-linejoin="round">
        <path d="M5 9l7 7 7-7"/>
      </svg>
    </button>

    <section class="result">
      <p class="overline">Voraussichtlich pro Person</p>
      <p class="amount" aria-label="250 Euro">
        <span>250</span>
        <span class="currency">€</span>
      </p>
    </section>

    <section class="condition">
      <p class="condition-title">
        <i class="signature" aria-hidden="true"></i>
        Ursache noch offen
      </p>
      <p class="explanation">
        Die Zahlung kann entfallen, wenn die Airline
        außergewöhnliche Umstände nachweist, deren Folgen
        auch mit zumutbaren Maßnahmen nicht vermeidbar waren.
      </p>
    </section>

    <section class="checks">
      <header class="checks-title row">
        <h2>So ist die Summe berechnet</h2>
        <span class="law">EU 261</span>
      </header>

      <dl>
        <dt>Abflug in der EU</dt>
        <dd>
          Palma, Spanien
          <svg viewBox="0 0 16 16" aria-label="Erfüllt">
            <path d="M3 8l3 3 7-7"/>
          </svg>
        </dd>

        <dt>Mind. 3 Std. später am Ziel</dt>
        <dd>
          3 Std. 41 Min.
          <svg viewBox="0 0 16 16" aria-label="Erfüllt">
            <path d="M3 8l3 3 7-7"/>
          </svg>
        </dd>

        <dt>Strecke bis 1.500 km</dt>
        <dd>
          ca. 1.460 km
          <svg viewBox="0 0 16 16" aria-label="Erfüllt">
            <path d="M3 8l3 3 7-7"/>
          </svg>
        </dd>
      </dl>
    </section>

    <section class="deadline">
      <header class="row">
        <strong>Verjährungsfrist</strong>
        <span class="open">Noch zu klären</span>
      </header>
      <p>
        Die Frist richtet sich nach dem anwendbaren
        nationalen Recht. Warten Sie mit der Forderung nicht ab.
      </p>
    </section>

    <button class="copy">
      <svg width="20" height="20" viewBox="0 0 24 24"
           fill="none" stroke="currentColor" stroke-width="1.7"
           stroke-linecap="round" stroke-linejoin="round">
        <rect x="8" y="8" width="12" height="13" rx="2"/>
        <path d="M15 5V3H4v13h1"/>
      </svg>
      Schreiben an die Airline kopieren
    </button>

    <p class="footer-note">
      Das Schreiben fordert 250 € und fragt nach der Ursache.
      Unverbindliche Einschätzung, keine Rechtsberatung.
    </p>
  </main>

  <nav aria-label="Hauptmenü">
    <button>
      <svg viewBox="0 0 24 24">
        <path d="M3 14l7-3 7-7q2-2 3-1t-1 3l-6 7
                 -2 7-2-1v-5l-5 2z"/>
        <path d="M4 7l2-1 6 2"/>
      </svg>
      Flüge
    </button>

    <button>
      <svg viewBox="0 0 24 24">
        <circle cx="10.5" cy="10.5" r="6.5"/>
        <path d="M15.5 15.5L21 21"/>
      </svg>
      Suche
    </button>

    <button aria-current="page">
      <svg viewBox="0 0 24 24">
        <path d="M6 3h9l4 4v14H6zM15 3v5h4"/>
        <path d="M9 12h7M9 16h5"/>
      </svg>
      Rechte
    </button>

    <button>
      <svg viewBox="0 0 24 24">
        <rect x="5" y="3" width="14" height="18" rx="2"/>
        <path d="M9 3v18M12 8h4M12 12h4"/>
      </svg>
      Logbuch
    </button>

    <button>
      <svg viewBox="0 0 24 24">
        <circle cx="12" cy="8" r="3.7"/>
        <path d="M4 21c0-7 16-7 16 0"/>
      </svg>
      Ich
    </button>
  </nav>
</div>
```

**[U] Was ich für die Freigabe ausdrücklich nicht akzeptieren würde:** Die optisch großzügigere Darstellung darf nicht auf Kosten der rechtlichen Ergebnislogik gehen. Keine Gestaltung kann einen unvollständigen EU-261-Rechner ausreichend absichern.

Insbesondere müssen vor Veröffentlichung die Entfernung, Anspruchsvoraussetzungen, außergewöhnlichen Umstände, mögliche Kürzungen, Endzielbetrachtung und nationalen Verjährungsregeln mit geeigneten Testfällen und fachlicher Prüfung abgesichert werden.

---

# Teil 2: Blindurteil über alle Stile

## 2.1 Bewertungsgrundlage

Ein methodisch echtes Blindurteil ist in dieser Konstellation nicht möglich: Ich kenne die Herkunft der Claude-Bilder und habe meine eigenen Entwürfe selbst entwickelt.

Ich bewerte deshalb **herkunftsunabhängig nach derselben Matrix**, behaupte aber keine tatsächlich verblindete Untersuchung.

Eine zweite Einschränkung ist wichtig:

- Höhenluft liegt als vollständige Serie von sechs Bildern vor.
- Lagune und Startlicht liegen jeweils nur als Startbild vor.
- Taktlinie liegt als zwei HTML-Entwürfe ohne hier überprüfte Browserdarstellung vor.
- Sichtweite und Luftraum liegen als ausgearbeitete Stilkonzepte vor.

Mein Vergleich bewertet daher die **Grundstilqualität und das Gestaltungspotenzial**, nicht sechs gleichwertig getestete fertige Apps. Die Sicherheit der Bewertung ist bei Höhenluft am höchsten.

Die Flighty-Nachzeichnungen dienen als visuelle Abstandsreferenz und nicht als siebter Kandidat. Sie sind laut Auftrag keine verifizierten aktuellen Originalbildschirme.

Alle folgenden Punkte sind **[U] Expertenurteile**, keine gemessenen Benutzbarkeitswerte.

### Einheitliche Bewertungsmatrix

| Kriterium | Max. | Wofür ich Punkte vergebe |
|---|---:|---|
| A Eigenständigkeit | 25 | Wiedererkennbarkeit, eigene Informationsarchitektur, mehr als ein Farbwechsel |
| B Klarheit | 20 | Lesbarkeit, Priorisierung, verständliche Zustände, ausreichende Kontraste |
| C Bedienbarkeit | 15 | Erkennbare Aktionen, sinnvolle Größen, Nutzbarkeit unter Zeitdruck |
| D Thema | 10 | Flugidentität ohne Flughafen-Kitsch, Reiseablauf und Zeitbezug |
| E Abstand zu Flighty + leicht/modern | 20 | Luftigkeit, zeitgemäße Typografie, konsequente Vermeidung schwerer Gestaltung |
| F Umsetzbarkeit SwiftUI | 10 | Native Umsetzung, Anpassbarkeit, Robustheit bei anderen Bildschirm- und Schriftgrößen |
| **Gesamt** | **100** | |

Für E gewichte ich Modernität und Leichtigkeit mit zwölf und den Abstand zur vorgelegten Flighty-Referenz mit acht Punkten.

Die Frage nach dem KI-Look bewertet den **visuellen Eindruck**, nicht die tatsächliche Urheberschaft.

## 2.2 Einzelurteile zu allen sechs Grundstilen

### Höhenluft

**Leicht und modern wie eine aktuelle Spitzen-App? Ja.**  
**Sieht nach KI- oder Claude-Standarddesign aus? Ja.**

Das klingt widersprüchlich, ist es aber nicht. Ein Design kann sauber und zeitgemäß sein und trotzdem sehr generisch wirken.

**Was überzeugt:**

- Die Kombination aus Weiß, Kobalt und dunkler Grotesk funktioniert grundsätzlich.
- Die leichte Typografie bei Zeiten und Flughafenkennungen ist dem älteren, schweren Stil deutlich überlegen.
- Die Flugdetails haben eine brauchbare Informationshierarchie.
- Der Rechte-Bildschirm ist auf Anhieb verständlich.
- Die Gestaltung ist in SwiftUI vergleichsweise einfach umzusetzen.

**Was mich stört:**

- Die blaue Primärschaltfläche, die Statuspillen, die dünnen grauen Linien und die weißen Schattenflächen ergeben zusammen eine sehr vertraute Standardästhetik.
- Fast alle Bildschirme wirken oben zusammengeschoben. Darunter bleibt teilweise erheblicher ungenutzter Platz.
- Die Perforation wird auch dort eingesetzt, wo gar keine Bordkarte dargestellt wird – beispielsweise beim Jahresabo.
- Die Statuskürzel „O K“ und „– –“ sind keine überzeugende Informationsarchitektur.
- Die kleinen grauen Beschriftungen erzeugen den Eindruck einer verkleinerten Desktop-Oberfläche.
- Der schwarze Logbuchbalken widerspricht dem eigenen Verbot dunkler Bänder.

**Mein Urteil:** Der beste vollständig vorliegende Entwurf. Eine gute Grundlage für eine Veröffentlichung, aber noch keine besonders starke eigenständige Produktmarke.

**79/100 Punkte.**

---

### Lagune

**Leicht und modern wie eine aktuelle Spitzen-App? Ja.**  
**Sieht nach KI- oder Claude-Standarddesign aus? Ja.**

**Was überzeugt:**

- Die leicht getönte Hintergrundfläche trennt die Bordkarte sauberer vom restlichen Bildschirm.
- Die Schrift wirkt zugänglicher als die stärker verdichtete Startlicht-Variante.
- Der Gesamteindruck ist ruhig und freundlich.
- Petrol ist weniger unmittelbar mit den üblichen blau-weißen Flug-Apps verbunden.

**Was mich stört:**

- Die Gestaltung erinnert deutlich an moderne Gesundheits-, Versicherungs- und Wellness-Apps.
- Das Petrol der Bedienoberfläche und das Grün des positiven Reiseverlaufs liegen visuell relativ nahe beieinander.
- Die gemeinsame Struktur mit Höhenluft bleibt vollständig erkennbar.
- Die fein gezeichneten Flughafencodes und die kleinen Untertitel wirken teilweise zu zurückgenommen.

**Mein Urteil:** Angenehm und professionell, aber als eigenständige Alternative überschätzt. Das ist auf Grundlage des vorliegenden Bildes in erster Linie eine andere Farb- und Schriftbehandlung.

**77/100 Punkte.**

---

### Startlicht

**Leicht und modern wie eine aktuelle Spitzen-App? Ja.**  
**Sieht nach KI- oder Claude-Standarddesign aus? Ja.**

**Was überzeugt:**

- Der orangefarbene Akzent ist in der Kategorie Reise und Mobilität grundsätzlich brauchbar.
- Die kompakten Überschriften wirken direkt.
- Die Gestaltung ist lebendiger als Lagune.
- Die Kennzeichnung der aktiven Navigation ist schnell erkennbar.

**Was mich stört:**

- Orange konkurriert semantisch mit Warnungen, Verspätungen und knappen Umstiegen.
- Ein orangefarbenes „OK“ ist eine unnötige Mehrdeutigkeit.
- Insbesondere die orangefarbenen Kleinsttexte auf heller Fläche sind visuell problematisch.
- Die Kombination aus enger Grotesk, orangefarbenen Akzenten und weißen Karten erinnert an generische Mobilitäts- und Lieferdienst-Apps.
- Die Zeitachse mit Orange, Grau und Grün wirkt stärker nach einem zusammengestellten Dashboard als nach einer hochwertigen Reise-App.

**Mein Urteil:** Auf den ersten Blick lebendig. Im täglichen Gebrauch der schwächste der sechs Kandidaten.

**71/100 Punkte.**

---

### Taktlinie

**Leicht und modern wie eine aktuelle Spitzen-App? Ja.**  
**Sieht nach KI- oder Claude-Standarddesign aus? Nein.**

**Was überzeugt:**

- Große Zeit und Gate bilden eine eindeutige erste Informationsebene.
- Die farbige Ziffernfuge ist ein tatsächlich wiederholbares Markenmerkmal.
- Die Umsteigezeit ist eine verständliche, funktionale Grafik und kein Schmuckelement.
- Die Farbwelt ist deutlich von der vorgelegten Flighty-Referenz entfernt.
- Der Rechte-Prüfer erhält eine eigene, vertrauensbildende Informationshierarchie.
- Die Marke funktioniert ohne dunkle Hero-Fläche und ohne auffällige Illustrationen.

**Was mich stört:**

- Die Farbwelt könnte zu modisch wirken, wenn der Akzent auf jedem Bildschirm zu häufig eingesetzt wird.
- Die sehr große Zeit benötigt bei Dynamic Type kontrollierte Layoutwechsel.
- Eine maßstäbliche Zeitachse ist schwieriger umzusetzen als ein beliebiger dreifarbiger Balken. Bei extrem kurzen Segmenten entstehen Beschriftungskollisionen.
- Der Anspruch auf visuelle Überlegenheit ist noch nicht anhand tatsächlich gerenderter Bilder bewiesen.

**Mein Urteil:** Die stärkste Verbindung aus Eigenständigkeit, moderner Leichtigkeit und einem spezifischen funktionalen Vorteil für Flugreisende.

**89/100 Punkte.**

---

### Sichtweite

**Leicht und modern wie eine aktuelle Spitzen-App? Ja.**  
**Sieht nach KI- oder Claude-Standarddesign aus? Nein.**

**Was überzeugt:**

- Eine vertikale Reisachse ist eine eigenständige strukturelle Entscheidung und nicht nur ein Farbwechsel.
- Die Gestaltung würde voraussichtlich auch bei umfangreichen Reiseverläufen funktionieren.
- Eine weitgehend flächenlose Darstellung erlaubt gute Anpassungen an größere Schrift.
- Keine künstliche Konkurrenz zwischen einer dekorativen Flugkarte und dem eigentlichen Reiseablauf.

**Was mich stört:**

- Die App kann zu sachlich und unauffällig werden.
- Dunkelgrün besitzt keine besonders starke spontane Flugassoziation.
- Ohne hervorragend gesetzte Typografie könnte das Konzept wie eine nüchterne Fahrplan-App wirken.
- Im App Store dürfte der Stil mehr Mühe haben, sich auf kleinen Vorschaubildern durchzusetzen.

**Mein Urteil:** Die beste Alternative, wenn der Inhaber maximale Ruhe und langfristige Gebrauchstauglichkeit höher gewichtet als eine besonders auffällige Marke.

**84/100 Punkte.**

---

### Luftraum

**Leicht und modern wie eine aktuelle Spitzen-App? Ja.**  
**Sieht nach KI- oder Claude-Standarddesign aus? Ja.**

**Was überzeugt:**

- Die asymmetrische Anordnung bricht mit dem klassischen Bordkartenmuster.
- Große Ortsnamen sind insbesondere für weniger erfahrene Reisende hilfreich.
- Sora besitzt eine eigenständige geometrische Formensprache.
- Der Entwurf könnte in der Vermarktung visuell stark wirken.

**Was mich stört:**

- Violett und geometrische Typografie sind kein zuverlässiger Schutz vor generischer KI-Ästhetik.
- Die sehr prominente Destination ist für die Reisevorbereitung nützlich, unmittelbar vor Abflug aber weniger wichtig als Zeit und Gate.
- Lange Ortsnamen erschweren ein konsequent asymmetrisches Layout.
- Der Stil benötigt besonders sorgfältige Typografie, um nicht wie ein SaaS-Dashboard auszusehen.

**Mein Urteil:** Interessante gestalterische Richtung, aber für dieses konkrete Produkt weniger überzeugend als Taktlinie und Sichtweite.

**76/100 Punkte.**

---

## 2.3 Mein Platz 1

**Taktlinie gewinnt, weil die App mit ihrer charakteristischen Zeitdarstellung und dem nachvollziehbaren Umstieg eine eigene visuelle Identität aus dem wichtigsten Problem ihrer Nutzer entwickelt, statt lediglich eine weitere schöne Bordkarte zu gestalten.**

## 2.4 Je Claude-Bildschirm eine konkrete Verbesserung

### Bildschirm 1 – Start

**Den dreifarbigen Umsteigebalken durch eine echte Zeitachse ersetzen.**

[B] Auf dem Bild stehen gleichzeitig:

- „Umstieg Frankfurt“
- „1 h 50 min“
- „landen“
- „Weg B→Z“
- „Puffer 58 min · gut“

Was fehlt, ist die entscheidende Information: **Bis wann muss ich wo sein?**

Mein Ersatz für das vorliegende Beispiel:

| 08:15 | 08:47 | 09:45 |
|---|---|---|
| Ankunft | Am Gate, geschätzt | Gateschluss, Beispiel |

Darüber: **58 Min. Puffer**.

Die Grafik muss die zugrunde liegenden Zeiten erklären. Drei farbige Flächen allein leisten das nicht.

Nebenbei gewinnt der Bildschirm dadurch deutlich an Abstand zu gewöhnlichen Dashboard-Entwürfen.

### Bildschirm 2 – Flug hinzufügen

**Die Datumswahl als vollwertige, ausreichend große horizontale Datumsauswahl ausführen.**

[B] Die vorhandenen vier kleinen Datumsflächen wirken wie Filter-Chips. „anderes“ ist außerdem eine wenig konkrete Beschriftung.

Besser:

| Heute | Morgen | Mittwoch | Datum wählen |
|---|---|---|---|
| 14. Dez. | 15. Dez. | 16. Dez. | Kalendersymbol |

[G] Als native iOS-Orientierung würde ich Berührungsflächen von mindestens 44 × 44 pt ansetzen. Der gezeichnete Bereich muss dabei nicht vollständig farbig ausgefüllt sein.

Entscheidend ist, dass die Suche bereits nach Eingabe einer plausiblen Flugnummer und Auswahl des Datums passende Treffer liefert. Der Nutzer sollte nicht zusätzlich auf eine eigene Suchschaltfläche tippen müssen.

**Widerspruch zum Soll:** Ein statisches Bild beweist nicht, dass P2 „höchstens drei Tipps“ erfüllt ist. Insbesondere die Tastatureingabe, die Datumsauswahl und eventuell mehrere gleichartige Treffer müssen im tatsächlichen Bedienablauf getestet werden.

### Bildschirm 3 – Flugdetail

**Den viel zu schmalen rechten Bordkartenabschnitt entfernen und durch eine horizontale Informationszeile ersetzen.**

[B] Im vorliegenden Bild zerbrechen die Werte sichtbar:

- Gate: „Z“ / „50“
- Sitz: „32“ / „K“

Das ist kein kleiner Schönheitsfehler. Gerade unter Zeitdruck soll der Benutzer solche Angaben als zusammenhängende Zeichenfolge erkennen.

Besser unter den Zeiten:

| Terminal | Gate | Sitz | Gepäckband |
|---|---|---|---|
| – | **Z50** | **32K** | – |

Keine vier Kacheln. Eine einzelne ruhige Zeile mit klaren Spalten.

Zusätzlicher Nutzen: Geplante und erwartete Uhrzeiten bekommen ausreichend Platz. Identische Abflugzeiten wie „10:05 → 10:05“ müssen nicht zweimal riesig angezeigt werden. Eine große Uhrzeit mit dem Zusatz „wie geplant“ genügt.

### Bildschirm 4 – Fluggastrechte

**Die noch ungeklärten Anspruchsvoraussetzungen unmittelbar unter die 250 Euro verschieben.**

[B] Die Vorlage vermittelt durch die große rote Summe, die drei grünen Häkchen und die Formulierung „Ihnen stehen voraussichtlich zu“ bereits ein hohes Maß an Sicherheit. Der unbekannte Grund erscheint erst anschließend.

Besser:

> Voraussichtlich pro Person  
> **250 €**  
> **Ursache noch offen**  
> Die Airline kann sich unter bestimmten Voraussetzungen auf außergewöhnliche Umstände berufen.

Anschließend die berechneten Kriterien.

**[G] Zwei fachliche Sperrpunkte vor Freigabe:**

- Die deutsche Verjährungsfrist darf für das gezeigte Flugbeispiel nicht ungeprüft als feststehend ausgegeben werden.
- Die Aussage, bei Unwetter oder einem Streik der Flugsicherung entfalle der Anspruch „meist“, ist für einen Rechte-Prüfer zu pauschal. Die tatsächlichen Umstände und zumutbaren Maßnahmen sind relevant.

Eine optisch überzeugende, fachlich falsche Rechte-App wäre gefährlicher für das Produkt als gar kein Rechte-Prüfer.

### Bildschirm 5 – Logbuch

**Den schwarzen Erdumrundungsbalken vollständig entfernen.**

[B] Der Balken verstößt unmittelbar gegen das vorgegebene Verbot dunkler Bänder und Kästen.

Er wirkt darüber hinaus eher wie eine Startbahnillustration aus einer Präsentation als wie ein hochwertiges Statistikdesign.

Mein Ersatz:

> **41.300 km**  
> 1,03 Erdumrundungen  
> ─────────────────────  
> 18 Flüge · 62 Std. in der Luft

Darunter eine einzelne sehr feine horizontale Linie mit einer dezenten Markierung bei 40.075 km.

[B] Die Rechnung der Vorlage stimmt: 41.300 − 40.075 = 1.225 km. Die Idee hinter dem Vergleich ist gut. Nur ihre grafische Umsetzung ist unnötig schwer.

Außerdem fehlen im gezeigten Logbuch noch die im Soll verlangten Flughäfen, Länder und Airlines. Diese würde ich als schlichte zusätzliche Listenzeilen ergänzen, ausdrücklich nicht als weitere Zahlenkacheln.

### Bildschirm 6 – Bezahlseite

**Die Bezahlseite ausschließlich mit heute verfügbaren Leistungen und den vollständigen Kosten nach dem Test gestalten.**

Das ist für mich die wichtigste Korrektur aus kommerzieller Sicht.

[B] Der Entwurf enthält unter Plus bereits ein Häkchen für „Live-Stand*“, obwohl die Fußnote „sobald verfügbar“ lautet und laut Soll noch keine aktive Schnittstelle vorhanden ist.

**Das muss heraus.** Eine angekündigte Funktion ist keine aktuell gelieferte Aboleistung.

Der zentrale Bereich sollte bei ausgewähltem Jahresabo beispielsweise so aussehen:

|  | |
|---|---:|
| **Jährlich** | **19,99 € / Jahr** |
| Entspricht 1,67 € pro Monat | 44 % günstiger |
| Monatlich | 2,99 € / Monat |

**7 Tage kostenlos testen**

Danach 19,99 € pro Jahr. Automatische Verlängerung, sofern nicht gekündigt.

Darunter gut erreichbar: Käufe wiederherstellen · Nutzungsbedingungen · Datenschutz.

[B] Die Ersparnis von 44 % ist rechnerisch korrekt:

\[
1-\frac{19{,}99}{12 \times 2{,}99}
=44{,}29\%
\]

[G] Transparente Abo-Angaben, eine Möglichkeit zur Wiederherstellung berechtigter Käufe und zugängliche Vertrags- und Datenschutzinformationen gehören nach meinem Kenntnisstand zu den relevanten Anforderungen beziehungsweise etablierten Review-Erwartungen im Apple-Umfeld. Die konkrete aktuelle Richtlinienfassung habe ich nicht live überprüft.

Den kostenlosen Test darf die App nur dann als tatsächlich verfügbar darstellen, wenn das konfigurierte Angebot für den jeweiligen Nutzer gilt.

**Mein strenges Produkturteil:** Ohne Live-Daten und mit kostenlosem Rechte-Prüfer besteht das kostenpflichtige Angebot zunächst vor allem aus unbegrenzten Einträgen, lokalen Erinnerungen und CSV-Export. Dafür sind 19,99 € im Jahr nicht automatisch ein überzeugender Kauf. Eine schönere Bezahlseite löst diese Schwäche nicht. Ich würde die Zahlungsbereitschaft für dieses konkrete Leistungspaket als ungeprüft behandeln.

---

## 2.5 Abschließende Bewertungstabelle

**Bewertungssicherheit:** Hoch = vollständige vorgelegte Bildserie; mittel = einzelnes vorgelegtes Bild; eingeschränkt = eigener, nicht gerenderter HTML-Entwurf; gering = Stilkonzept ohne ausgearbeiteten Bildschirm. Die Punkte sind gestalterische Urteile und keine Messergebnisse.

| Platz | Grundstil | Leicht und modern? | KI-/Claude-Look? | A /25 | B /20 | C /15 | D /10 | E /20 | F /10 | **Gesamt /100** | Bewertungssicherheit |
|---:|---|:---:|:---:|---:|---:|---:|---:|---:|---:|---:|---|
| **1** | **Taktlinie** | Ja | Nein | 23 | 18 | 13 | 9 | 18 | 8 | **89** | Eingeschränkt |
| **2** | **Sichtweite** | Ja | Nein | 20 | 18 | 14 | 7 | 16 | 9 | **84** | Gering |
| **3** | **Höhenluft** | Ja | Ja | 15 | 17 | 12 | 9 | 17 | 9 | **79** | Hoch |
| **4** | **Lagune** | Ja | Ja | 15 | 16 | 12 | 8 | 17 | 9 | **77** | Mittel |
| **5** | **Luftraum** | Ja | Ja | 18 | 15 | 11 | 7 | 17 | 8 | **76** | Gering |
| **6** | **Startlicht** | Ja | Ja | 14 | 15 | 11 | 8 | 14 | 9 | **71** | Mittel |
