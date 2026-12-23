# Gegenlesen: frage-symbol-eltern-1

Stand: 2026-12-23 14:43 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/symbol-eltern-auftrag.md · geschätzte Kosten: 0.30 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Drei App-Symbole als SVG

Alle drei Entwürfe verwenden die vorgegebene Farbpalette, eine vollständig gefüllte Grundfläche von 1024 × 1024 und keine eigene Rundung der App-Symbol-Ecken. Die Unterscheidung der beiden Zuhause ist jeweils zusätzlich geometrisch codiert.

### 1.1 „Gegentakt“ – mein Favorit

**Idee:** Zwei gleichwertige, entgegengesetzt entwertete Fahrkarten. Zuhause A hat runde Kerben, Zuhause B kantige Kerben. Die versetzten Lochreihen stehen für den regelmäßigen Wechsel.

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     width="1024" height="1024"
     viewBox="0 0 1024 1024">

  <rect width="1024" height="1024" fill="#EDEFF5"/>

  <g transform="rotate(-8 512 512)" fill-rule="evenodd">

    <!-- Zuhause A: runde Kerben, Entwertung unten -->
    <path fill="#F2512D" d="
      M184 174
      H436
      Q488 174 488 226
      V562
      A68 68 0 0 0 488 698
      V798
      Q488 850 436 850
      H184
      Q132 850 132 798
      V698
      A68 68 0 0 0 132 562
      V226
      Q132 174 184 174
      Z

      M242 630
      a26 26 0 1 0 52 0
      a26 26 0 1 0 -52 0
      Z

      M326 630
      a26 26 0 1 0 52 0
      a26 26 0 1 0 -52 0
      Z
    "/>

    <!-- Zuhause B: kantige Kerben, Entwertung oben -->
    <path fill="#2F45C9" d="
      M588 174
      H840
      Q892 174 892 226
      V306
      L812 394
      L892 482
      V798
      Q892 850 840 850
      H588
      Q536 850 536 798
      V482
      L616 394
      L536 306
      V226
      Q536 174 588 174
      Z

      M646 394
      a26 26 0 1 0 52 0
      a26 26 0 1 0 -52 0
      Z

      M730 394
      a26 26 0 1 0 52 0
      a26 26 0 1 0 -52 0
      Z
    "/>

  </g>
</svg>
```

**Gestalterischer Charakter:** Eigenständig, gegenständlich, aber nicht illustrativ. Die leichte Neigung bringt Bewegung hinein, ohne Pfeile oder andere Wechsel-Symbole zu benötigen.

---

### 1.2 „Übergabekerbe“ – die gemeinsame Zeitkarte

**Idee:** Eine einzige Fahrkarte mit zwei gleich großen Zeitabschnitten. Der stufenförmige Zwischenraum markiert die Übergabe; runde und quadratische Entwertungen unterscheiden die Zuhause.

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     width="1024" height="1024"
     viewBox="0 0 1024 1024">

  <rect width="1024" height="1024" fill="#EDEFF5"/>

  <!-- Oberer Zeitabschnitt -->
  <path fill="#F2512D" d="
    M96 520
    V238
    Q96 174 160 174
    H864
    Q928 174 928 238
    V328
    C889 328 855 354 844 390
    H597
    L405 582
    H180
    C169 546 135 520 96 520
    Z
  "/>

  <!-- Unterer Zeitabschnitt -->
  <path fill="#2F45C9" d="
    M928 504
    V786
    Q928 850 864 850
    H160
    Q96 850 96 786
    V696
    C135 696 169 670 180 634
    H427
    L619 442
    H844
    C855 478 889 504 928 504
    Z
  "/>

  <!-- Runde Entwertung: Zuhause A -->
  <g fill="#EDEFF5">
    <circle cx="248" cy="336" r="36"/>
    <circle cx="360" cy="336" r="36"/>
    <circle cx="472" cy="336" r="36"/>
  </g>

  <!-- Quadratische Entwertung: Zuhause B -->
  <g fill="#EDEFF5">
    <rect x="520" y="656" width="64" height="64"/>
    <rect x="632" y="656" width="64" height="64"/>
    <rect x="744" y="656" width="64" height="64"/>
  </g>

</svg>
```

**Gestalterischer Charakter:** Ruhiger und kompakter als Entwurf 1. Die gemeinsame Außenform betont, dass beide Zuhause Teil desselben Zeitplans sind. Die Übergabe ist hier das eigentliche Markenzeichen.

---

### 1.3 „Lochtakt“ – der Rhythmus als Zeichen

**Idee:** Vier aufeinanderfolgende Zeitabschnitte im Rhythmus A–B–A–B. Runde und kantige Enden kennzeichnen die Zuhause; eine gemeinsame Lochreihe verbindet alle Abschnitte.

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     width="1024" height="1024"
     viewBox="0 0 1024 1024">

  <rect width="1024" height="1024" fill="#EDEFF5"/>

  <!-- Zuhause A: wiederkehrende runde Zeitabschnitte -->
  <g fill="#F2512D">
    <rect x="112" y="160"
          width="164" height="620" rx="82"/>
    <rect x="536" y="160"
          width="164" height="620" rx="82"/>
  </g>

  <!-- Zuhause B: wiederkehrende kantige Zeitabschnitte -->
  <g fill="#2F45C9">
    <rect x="324" y="244"
          width="164" height="620" rx="12"/>
    <rect x="748" y="244"
          width="164" height="620" rx="12"/>
  </g>

  <!-- Gemeinsame Entwertungslinie -->
  <g fill="#EDEFF5">
    <circle cx="194" cy="512" r="38"/>
    <circle cx="406" cy="512" r="38"/>
    <circle cx="618" cy="512" r="38"/>
    <circle cx="830" cy="512" r="38"/>
  </g>

</svg>
```

**Gestalterischer Charakter:** Am abstraktesten und am stärksten auf den Namen Alternio zugeschnitten. Der Wechsel ist unmittelbar als wiederkehrendes Muster sichtbar. Allerdings besteht eine Verwechslungsgefahr mit einer Audio- oder Gewohnheiten-App.

## 2. Dunkle Variante der Empfehlung

**„Gegentakt – Dunkel“:** Identische Geometrie, dunkler Grund aus der bestehenden Markenpalette, aufgehellte Akzentfarben. Die Wiedererkennung bleibt wichtiger als eine eigenständige Gestaltung des Dunkelmodus.

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     width="1024" height="1024"
     viewBox="0 0 1024 1024">

  <!-- Vollflächiger Hintergrund für die dunkle Vorschau -->
  <rect id="background"
        width="1024" height="1024" fill="#121521"/>

  <g transform="rotate(-8 512 512)" fill-rule="evenodd">

    <!-- Zuhause A -->
    <path fill="#FF8064" d="
      M184 174
      H436
      Q488 174 488 226
      V562
      A68 68 0 0 0 488 698
      V798
      Q488 850 436 850
      H184
      Q132 850 132 798
      V698
      A68 68 0 0 0 132 562
      V226
      Q132 174 184 174
      Z

      M242 630
      a26 26 0 1 0 52 0
      a26 26 0 1 0 -52 0
      Z

      M326 630
      a26 26 0 1 0 52 0
      a26 26 0 1 0 -52 0
      Z
    "/>

    <!-- Zuhause B -->
    <path fill="#7087FF" d="
      M588 174
      H840
      Q892 174 892 226
      V306
      L812 394
      L892 482
      V798
      Q892 850 840 850
      H588
      Q536 850 536 798
      V482
      L616 394
      L536 306
      V226
      Q536 174 588 174
      Z

      M646 394
      a26 26 0 1 0 52 0
      a26 26 0 1 0 -52 0
      Z

      M730 394
      a26 26 0 1 0 52 0
      a26 26 0 1 0 -52 0
      Z
    "/>

  </g>
</svg>
```

| Element | Hell | Dunkel |
|---|---|---|
| Grund | `#EDEFF5` | `#121521` |
| Zuhause A | `#F2512D` | `#FF8064` |
| Zuhause B | `#2F45C9` | `#7087FF` |
| Geometrie | Unverändert | Unverändert |
| Lochungen | Ausgestanzt | Ausgestanzt |

**Bewusste Abweichung von der Farbpalette:** Die dunklen Akzentfarben sind mein Gestaltungsvorschlag, keine bereits festgelegten Markenfarben. Insbesondere das ursprüngliche Kobalt würde auf dem dunklen Grund deutlich an Wirkung verlieren. Die beiden Zuhause sollen auch nachts optisch gleichwertig bleiben.

**Aus dem Gedächtnis (Apple, iOS-18-Asset-Catalog-Workflow):** Für die dunkle Symbolvariante empfiehlt Apple einen transparenten Hintergrund, den das System hinterlegt. Deshalb ist die Hintergrundfläche im SVG separat ausgezeichnet und kann für diesen Export entfernt werden. Die Lochungen sind bereits echte Aussparungen. Die aktuellen Vorgaben des verwendeten Xcode- beziehungsweise Icon-Composer-Workflows vor dem Produktions-Export prüfen.

## 3. Empfehlung mit Begründung

**Ich würde Entwurf 1 „Gegentakt“ als App-Symbol für Alternio weiterverfolgen.**

Entwurf 2 ist ein ernsthafter Gegenkandidat. Entwurf 3 würde ich nicht als primäres App-Symbol verwenden, wohl aber als wiederkehrendes grafisches Element innerhalb der App.

### Bewertung

Meine gestalterische Einschätzung auf einer Skala von 1 bis 5, keine Ergebnisse eines Nutzertests.

| Kriterium | 1. Gegentakt | 2. Übergabekerbe | 3. Lochtakt |
|---|:---:|:---:|:---:|
| Passung zum Namen Alternio | 5 | 4 | 5 |
| „Zwei Zuhause, ein ruhiger Takt“ | 5 | 5 | 4 |
| Passung zum Grundstil Zeitkarte | 5 | 5 | 3 |
| Erkennbarkeit bei 60 px | 5 | 4 | 5 |
| Unterscheidbarkeit in Graustufen | 5 | 3 | 5 |
| Eigenständigkeit zwischen anderen Apps | 5 | 4 | 3 |
| Ruhe und Neutralität | 4 | 5 | 4 |
| **Gesamt** | **34/35** | **30/35** | **29/35** |

### Warum „Gegentakt“ gewinnt

**Name.** Alternio bezeichnet einen Wechsel, keinen Ort und keine Person. Zwei gegensätzlich entwertete Karten übersetzen diesen Gedanken in eine wiedererkennbare Form. Ein Anfangsbuchstabe würde wesentlich weniger über das Produkt aussagen.

**Markenidee.** Beide Karten haben dieselben Außenmaße und dieselbe Anzahl an Lochungen. Keine steht vor der anderen, keine überdeckt die andere, keine ist größer. Es gibt weder einen Ausgangspunkt noch ein ausgezeichnetes Ziel. Das ist für eine App für getrennte Eltern keine Nebensache.

**Grundstil.** Kerbe, Lochung und Kartenform sind konstruktive Bestandteile des Symbols, keine nachträglich aufgesetzte Dekoration. Der Taschenfahrplan-Stil wird erkennbar, ohne einen Fahrplan in Miniatur abbilden zu müssen.

**Erkennbarkeit.** Die zwei kräftigen, leicht geneigten Farbflächen bilden eine gemeinsame Silhouette. Zwischen typischen blauen Produktivitäts-Apps, weißen Kalenderflächen und kleinteiligen Familienillustrationen dürfte das Symbol auffallen, ohne laut zu wirken.

**Diskretion.** Wer das iPhone eines Nutzers sieht, erkennt nicht unmittelbar, dass dieser getrennt lebt oder eine Betreuungsregelung organisiert. Ich halte das für einen echten Produktvorteil.

### Prüfung der Erkennbarkeit bei 60 px

**Sicher, aus der SVG-Geometrie berechnet:** Bei einer proportionalen Verkleinerung von 1024 auf 60 px ergeben sich für Entwurf 1 folgende Größen, jeweils vor Berücksichtigung der Neigung und Kantenglättung:

| Merkmal | SVG-Einheiten | Bei 60 px |
|---|---:|---:|
| Breite je Karte | 356 | 20,9 px |
| Höhe je Karte | 676 | 39,6 px |
| Abstand zwischen den Karten | 48 | 2,8 px |
| Durchmesser der Lochungen | 52 | 3,0 px |
| Tiefe der runden Kerbe | 68 | 4,0 px |
| Tiefe der kantigen Kerbe | 80 | 4,7 px |
| Höhenversatz der Lochreihen | 236 | 13,8 px |

**Meine Einschätzung:** Das ist ausreichend kräftig dimensioniert. Besonders wichtig ist, dass die Identität des Symbols nicht von den kleinen Lochungen abhängt. Selbst wenn diese bei starker Verkleinerung an Schärfe verlieren, bleiben die unterschiedlichen Kerben und ihre versetzten Positionen erhalten.

Bei Entwurf 2 dagegen muss der Betrachter unter Umständen einen nur etwa vier Pixel großen Kreis von einem Quadrat unterscheiden. Das ist der wesentliche Schwachpunkt dieses Entwurfs.

Ein tatsächlicher Raster-, Graustufen- und Homescreen-Test wurde hier nicht durchgeführt. Die Erkennbarkeit ist deshalb eine begründete gestalterische Prognose, kein verifiziertes Testergebnis.

### Wo ich dem gewählten Stil widerspreche

Der Zeitkarten-Stil ist eine gute Markenentscheidung, birgt aber eine konkrete Gefahr: **Alternio kann auf den ersten Blick wie eine Fahrkarten-App aussehen.** Das sollte man nicht schönreden.

Ich würde deshalb konsequent auf folgende zusätzlichen Elemente im Symbol verzichten:

- Barcode oder QR-Code
- Fahrkartennummer und Datumsangabe
- Aufgedruckten Entwerter-Stempel mit Text
- Gestrichelte Abrisslinien zusätzlich zu den Lochungen
- Schriftzug Alternio oder Alata-Monogramm

Nicht jedes Element des visuellen Systems muss ins App-Symbol. Die Titelschrift Alata gehört in die App und die Kommunikation, nicht auf eine 60-Pixel-Fläche.

Ebenso würde ich die geometrische Unterscheidung der Zuhause verbindlich in das übrige Designsystem übernehmen:

| Bedeutung | Farbe | Form |
|---|---|---|
| Zuhause A | Koralle | Runde Kerbe |
| Zuhause B | Kobalt | Kantige Kerbe |
| Übergabe | Neutraler Zwischenraum | Unterbrechung beziehungsweise Einschnitt |
| Wiederkehrender Rhythmus | Abwechselnde Akzentfarben | Wiederholte Lochung |

Damit würde das Symbol nicht nur zum Produkt passen, sondern dessen visuelle Grammatik begründen.

**Endentscheidung: Entwurf 1 „Gegentakt“, einschließlich der dunklen Variante.** Zwei gleichwertige Karten, zwei unterschiedliche Entwertungen, ein gemeinsames Zeichen. Das ist für Alternio stärker als ein weiteres Familien-Piktogramm – und langfristig markenfähiger.
