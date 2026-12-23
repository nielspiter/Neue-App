# Gegenlesen: frage-logo-manulinea-1

Stand: 2026-12-23 14:43 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/logo-manulinea-auftrag.md docs/qualitaet/gegenlesen/eingabe/logo-manulinea/tafel-blind.jpg · geschätzte Kosten: 0.31 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Blindbewertung K1–K5

**Bewertungsmaßstab:** 5 = hervorragend, 4 = gut, 3 = brauchbar mit relevantem Nachteil, 2 = deutliche Schwäche, 1 = grundsätzlich problematisch.

**Sicherheit der Aussagen:**
- **Sicher:** Sichtbare Gestaltung und Größenwirkung der fünf Entwürfe auf der gelieferten Tafel.
- **Aus dem Gedächtnis:** Gestaltungskonventionen von Scanner-, Signatur-, Übersetzer- und Dokumenten-Apps. Kein aktueller Wettbewerbsabgleich im App Store.
- **Einschätzung:** Sämtliche Punktwerte, Verwechslungsrisiken und vermuteten Nutzerassoziationen. Kein Nutzertest. Die Darstellung auf Schwarz ist außerdem kein Test einer eigenständigen iOS-Dunkelvariante.

| Symbol | A | B | C | D | E | F | Summe | Platz |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| K1 | 4 | 3 | 2 | 3 | 5 | 4 | **21/30** | 4 |
| K2 | 4 | 4 | 3 | 4 | 4 | 3 | **22/30** | 3 |
| K3 | 5 | 4 | 2 | 5 | 5 | 3 | **24/30** | 2 |
| **K4** | **5** | **5** | **4** | **4** | **5** | **4** | **27/30** | **1** |
| K5 | 4 | 3 | 1 | 4 | 4 | 4 | **20/30** | 5 |

A = Erkennbarkeit 60/40 px · B = Markenidee · C = Eigenständigkeit · D = Designstandard · E = hell/dunkel · F = international

| Symbol | Befund |
|---|---|
| **K1** | Die kräftige Farbfläche sichert Sichtbarkeit, aber die weiße Eingabefläche mit schwarzer Handschrift wirkt wie ein elektronisches Unterschriftsfeld, und die zusätzlichen hellvioletten Linien erzeugen unnötige Schwere. |
| **K2** | Die hervorgehobene Handschrift zwischen Textzeilen vermittelt die Arbeit am Dokument besser als K1, doch die grauen Segmente verlieren klein an Bedeutung und das dominante „ee“ schafft eine unbeabsichtigte zweite Buchstabenmarke. |
| **K3** | Das handschriftliche M, das in eine gerade Linie übergeht, ist die eleganteste Verdichtung des Namens, sieht allein jedoch besonders stark nach einer Marke für elektronische Unterschriften aus. |
| **K4** | Die gemeinsame Klammer macht aus Handschrift und gesetzter Zeile ein zusammengehöriges Paar und vermittelt damit als einziger Entwurf die eigentliche Produktdifferenzierung unmittelbar, wirkt aber noch etwas technisch und linksgewichtig. |
| **K5** | Die Kombination aus schwarzer Unterschrift, kräftiger Unterstreichung und grauer Zusatzzeile reproduziert nahezu ideal das visuelle Muster eines zu unterschreibenden Formulars. |

### Mein Urteil zur bisherigen Runde

**K4 gewinnt deutlich. K3 ist der schönere Einzelstrich, aber die schwächere Produktmarke.**

Der entscheidende Unterschied:

- K1, K2: **Hier befindet sich Handschrift.**
- K3: **Handschrift wird zur Linie.**
- K4: **Diese Handschrift und diese lesbare Zeile gehören zusammen.**
- K5: **Hier unterschreiben.**

ManuLinea verkauft nicht Handschrift. ManuLinea verkauft die **nachvollziehbare Zuordnung von schwer lesbarem Original und lesbarer Abschrift**. Genau diese Zuordnung sollte die Marke besitzen.

Ich würde deshalb auch nicht versuchen, die historische Herkunft durch zusätzliche grafische Hinweise zu erklären. Feder, Tintenfass, Pergament und Frakturbuchstaben würden den verbindlichen Designstandard schwächen, ohne das eigentliche Produktversprechen präziser zu machen.

**Eine Schwäche der gesamten Runde:** Alle fünf Entwürfe verwenden sehr ähnliche Handschriftgeschwünge. Die Runde untersucht fünf Kompositionen, aber noch keine fünf grundsätzlich verschiedenen Markenzeichen. Insbesondere die Unterschriftenassoziation ist daher ein systematisches Risiko.

---

## 2. Drei eigene neue Symbole

Ich untersuche drei unterschiedliche Markenrichtungen: **Zuordnung, Umwandlung und abstrakte Buchstabenmarke.**

Alle SVGs besitzen eine vollständig gefüllte quadratische Grundfläche, keine vorweggenommene iOS-Eckenmaske, keine Verläufe, Filter, Schatten oder externen Abhängigkeiten.

Die Selbstbewertungen sind **Entwurfsprognosen**. Anders als K1–K5 liegen mir die neuen SVGs nicht als tatsächlich gerenderte 40-/60-px-Vergleichstafel vor. Ich werte sie deshalb nicht allein aufgrund ihrer konzeptionellen Absicht höher.

### K6 – Zeilentandem

**Idee:** Zwei unterschiedliche handschriftliche Zeilen stehen jeweils unmittelbar ihrer geraden, orchideefarbenen Abschrift gegenüber.

Die Wiederholung ist hier entscheidend. Eine einzelne geschwungene Linie kann eine Unterschrift sein. Zwei systematisch zugeordnete Zeilenpaare vermitteln eher eine fortlaufende Transkription.

**Farben:** `#FFFFFF`, `#121318`, `#A3229E`

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     viewBox="0 0 1024 1024"
     width="1024"
     height="1024">
  <title>ManuLinea – Zeilentandem</title>

  <rect width="1024" height="1024" fill="#FFFFFF"/>

  <g fill="none"
     stroke="#121318"
     stroke-width="64"
     stroke-linecap="round"
     stroke-linejoin="round">

    <path d="
      M 134 390
      C 186 390 187 248 244 248
      C 301 248 249 409 309 409
      C 368 409 364 272 414 272
      C 465 272 419 370 502 370
    "/>

    <path d="
      M 134 700
      C 199 700 218 554 273 554
      C 337 554 271 737 367 737
      C 421 737 451 684 502 684
    "/>

  </g>

  <g fill="none"
     stroke="#A3229E"
     stroke-width="84"
     stroke-linecap="round">

    <path d="M 646 370 H 882"/>
    <path d="M 646 684 H 810"/>

  </g>
</svg>
```

| A | B | C | D | E | F | Summe |
|---:|---:|---:|---:|---:|---:|---:|
| 4 | 5 | 4 | 4 | 5 | 4 | **26/30** |

**Stärke:** Die einzige Richtung dieser acht Symbole, die das zeilenweise Arbeiten durch eine tatsächliche Wiederholung der Zuordnung ausdrückt.

**Schwäche:** Bei 40 px könnten die beiden Handschriftformen zu ähnlich oder unruhig werden. Außerdem besteht ein gewisses Risiko, dass die rechte Spalte als gewöhnliche Listenstruktur verstanden wird.

**Bewusste Designentscheidung:** Die Orchidee kennzeichnet das lesbar gemachte Ergebnis, nicht die historische Tinte. Damit bekommt die Akzentfarbe eine funktionale Bedeutung.

---

### K7 – Zeilenrücklauf

**Idee:** Ein einziger weißer Strich beginnt als Handschrift, wechselt über eine weiche Kehre die Ebene und endet als segmentierte, lesbare Textzeile.

Hier wird die Verbindung nicht durch ein zusätzliches Zuordnungssymbol erklärt. Original und Abschrift bestehen tatsächlich aus demselben Strich.

**Farben:** `#A3229E`, `#FFFFFF`

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     viewBox="0 0 1024 1024"
     width="1024"
     height="1024">
  <title>ManuLinea – Zeilenrücklauf</title>

  <rect width="1024" height="1024" fill="#A3229E"/>

  <g fill="none"
     stroke="#FFFFFF"
     stroke-width="88"
     stroke-linecap="round"
     stroke-linejoin="round">

    <path d="
      M 156 404
      C 221 404 233 245 298 245
      C 369 245 290 432 353 432
      C 413 432 443 274 500 274
      C 555 274 494 390 582 390
      H 698
      C 801 390 868 457 868 558
      C 868 659 801 726 698 726
      H 548
    "/>

    <path d="M 346 726 H 156"/>

  </g>
</svg>
```

| A | B | C | D | E | F | Summe |
|---:|---:|---:|---:|---:|---:|---:|
| 4 | 4 | 3 | 5 | 5 | 4 | **25/30** |

**Stärke:** Sehr reduzierte, kontrastreiche Silhouette und hohe farbliche Wiedererkennbarkeit auf dem Home-Bildschirm; die weiße Linie ist rechnerisch bei 40 px noch rund 3,4 px stark.

**Schwäche:** Die Rückführung könnte als umgebogene Signaturlinie, stilisierte Wolke oder abstraktes Verbindungssymbol gelesen werden. Die Bedeutung ist weniger unmittelbar als bei K4.

**Bewusste Designentscheidung:** Kein Pfeil. Ein Pfeil würde zwar die Umwandlung offensichtlicher machen, das Symbol aber stärker in Richtung generischer Konverter-App verschieben.

---

### K8 – Linien-M

**Idee:** Ein geometrisches M überspannt eine eigenständige waagerechte Zeile und verbindet damit die beiden Namensbestandteile Manu und Linea ohne jede Handschriftimitation.

Das ist der bewusste Gegenentwurf zur gesamten bisherigen Runde: Kann ManuLinea eine eigenständige Marke aufbauen, ohne überhaupt eine Unterschriftsform zu verwenden?

**Farben:** `#FFFFFF`, `#A3229E`

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     viewBox="0 0 1024 1024"
     width="1024"
     height="1024">
  <title>ManuLinea – Linien-M</title>

  <rect width="1024" height="1024" fill="#FFFFFF"/>

  <g fill="none"
     stroke="#A3229E"
     stroke-linecap="round"
     stroke-linejoin="round">

    <path stroke-width="112" d="
      M 182 774
      V 250
      L 512 548
      L 842 250
      V 774
    "/>

    <path stroke-width="96" d="
      M 390 774
      H 634
    "/>

  </g>
</svg>
```

| A | B | C | D | E | F | Summe |
|---:|---:|---:|---:|---:|---:|---:|
| 5 | 3 | 3 | 5 | 5 | 3 | **24/30** |

**Stärke:** Maximale Ruhe, robuste Konturen, klare Reproduzierbarkeit und praktisch keine direkte Unterschriftenassoziation.

**Schwäche:** Das M ist als Markenbasis stark besetzt und könnte ebenso zu einer Mail-, Mobilitäts- oder Finanz-App gehören. Die zusätzliche Linie reicht nicht aus, um die Produktidee selbstständig zu vermitteln.

**Mein Urteil:** Wertvoll als Kontrollentwurf, aber kein Favorit. Die Vermeidung einer falschen Assoziation ist noch keine positive Positionierung.

---

## 3. Plätze 1–3 über alle acht Symbole und Verbesserung des Siegers

### Gesamtrangliste

| Platz | Symbol | A | B | C | D | E | F | Summe | Entscheidung |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| **1** | **K4 – Zeilenklammer** | 5 | 5 | 4 | 4 | 5 | 4 | **27** | Weiterentwickeln |
| **2** | **K6 – Zeilentandem** | 4 | 5 | 4 | 4 | 5 | 4 | **26** | Gegenkandidat |
| **3** | **K7 – Zeilenrücklauf** | 4 | 4 | 3 | 5 | 5 | 4 | **25** | Alternative Markenrichtung |
| 4 | K3 | 5 | 4 | 2 | 5 | 5 | 3 | 24 | Formidee behalten |
| 4 | K8 – Linien-M | 5 | 3 | 3 | 5 | 5 | 3 | 24 | Kontrollentwurf |
| 6 | K2 | 4 | 4 | 3 | 4 | 4 | 3 | 22 | Nicht weiterverfolgen |
| 7 | K1 | 4 | 3 | 2 | 3 | 5 | 4 | 21 | Ausscheiden |
| 8 | K5 | 4 | 3 | 1 | 4 | 4 | 4 | 20 | Ausscheiden |

Die Abstände von einem Punkt sind keine belastbaren Messunterschiede. **Für den Sieg von K4 spricht vor allem die Qualität seiner Markenidee**, nicht der rechnerische Vorsprung.

### Platz 1 – K4: Zeilenklammer

K4 besitzt etwas, das den meisten App-Symbolen dieser Kategorie fehlt: ein visuelles Prinzip, das auch innerhalb des Produkts sinnvoll wiederverwendet werden kann.

Die orchideefarbene Klammer könnte in der App selbst anzeigen:

- welche Originalzeile gerade ausgewählt ist,
- welche Abschrift zu ihr gehört,
- welche beiden Darstellungen beim Prüfen zusammengehören.

Damit wäre das App-Symbol keine bloße Illustration der Tätigkeit, sondern eine Verdichtung der Bedienlogik.

**Das ist für mich der stärkste strategische Vorteil der gesamten Runde.**

### Platz 2 – K6: Zeilentandem

K6 ist der ernsthafteste Gegenkandidat, weil er dieselbe Markenidee ohne Klammer ausdrückt. Er könnte gewinnen, falls K4 im Nutzertest zu häufig mit Programmcode, Textauswahl oder OCR-Scannern assoziiert wird.

### Platz 3 – K7: Zeilenrücklauf

K7 ist die beste Alternative, falls die Marke stärker über Farbe und eine zusammenhängende Silhouette aufgebaut werden soll. Ich würde ihn unbedingt neben den beiden weißen Finalisten testen, aber nicht allein wegen seiner auffälligeren Farbfläche auswählen.

---

### Zusammengeführte Verbesserung: K4+ – Die ManuLinea-Klammer

Ich würde **K4 als Grundkonstruktion behalten, die Handschriftidee von K3 übernehmen und die geometrische Ordnung von K6 nutzen.**

Nicht alle guten Elemente zusammenlegen. Insbesondere würde ich keine zweite Handschriftzeile, keinen Rahmen und keine weitere Akzentfläche hinzufügen.

| Element | Änderung gegenüber K4 | Begründung |
|---|---|---|
| Klammer | Etwas schlanker, leicht verrundete Übergänge | Weniger technisch und weniger linksgewichtig |
| Handschrift | Abstraktes handschriftliches M statt dominanter e-Schleife | Direkter Bezug zu ManuLinea |
| Abschrift | Zwei unterschiedlich lange, weich abgeschlossene Segmente | Wirkt stärker wie gesetzter Text als wie eine Unterstreichung |
| Ausrichtung | Gemeinsame linke und rechte optische Begrenzung der beiden Zeilen | Zuordnung wird auch ohne Erklärung sichtbar |
| Hintergrund | Reines Weiß | Maximale Leichtigkeit und Kontrast |
| Farbverteilung | Ausschließlich die Klammer in Orchidee | Die Akzentfarbe bezeichnet die Verbindung – das eigentliche Alleinstellungsmerkmal |
| Strichgewicht | Klammer 80, Handschrift 74, Abschrift 70 Einheiten | Vergleichbare optische Präsenz, weniger visuelle Konkurrenz |

#### Vollständiges SVG K4+

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     viewBox="0 0 1024 1024"
     width="1024"
     height="1024">
  <title>ManuLinea – Die ManuLinea-Klammer</title>

  <rect width="1024" height="1024" fill="#FFFFFF"/>

  <!-- Verbindung zwischen Original und Abschrift -->
  <path
    d="
      M 275 193
      H 202
      Q 166 193 166 229
      V 795
      Q 166 831 202 831
      H 275
    "
    fill="none"
    stroke="#A3229E"
    stroke-width="80"
    stroke-linecap="round"
    stroke-linejoin="round"/>

  <!-- Handschriftliches Original; abstrahiertes M -->
  <path
    d="
      M 330 486
      C 400 486 401 288 477 288
      C 549 288 458 494 534 494
      C 596 494 616 316 676 316
      C 740 316 650 486 754 486
      C 805 486 831 451 878 430
    "
    fill="none"
    stroke="#121318"
    stroke-width="74"
    stroke-linecap="round"
    stroke-linejoin="round"/>

  <!-- Zugeordnete, lesbare Abschrift -->
  <g fill="none"
     stroke="#121318"
     stroke-width="70"
     stroke-linecap="round">
    <path d="M 331 700 H 575"/>
    <path d="M 718 700 H 878"/>
  </g>
</svg>
```

#### Rechnerische Kleinformatprüfung K4+

Die folgenden Werte sind aus den SVG-Koordinaten berechnet, nicht Ergebnisse eines optischen Tests.

| Merkmal | 1024 px | 60 px | 40 px |
|---|---:|---:|---:|
| Strichstärke Klammer | 80 | 4,69 | 3,13 |
| Strichstärke Handschrift | 74 | 4,34 | 2,89 |
| Strichstärke Abschrift | 70 | 4,10 | 2,73 |
| Freiraum zwischen Abschriftsegmenten | 73 | 4,28 | 2,85 |

Damit gibt es keine tragenden Elemente, die bereits aufgrund ihrer rechnerischen Strichstärke im 40-px-Format zu Haarlinien werden. Die offenen Innenräume des handschriftlichen M müssen trotzdem gerendert geprüft werden.

**Vorläufige Selbstbewertung K4+:**

| A | B | C | D | E | F | Summe |
|---:|---:|---:|---:|---:|---:|---:|
| 5 | 5 | 4 | 5 | 5 | 4 | **28/30** |

Keine 30 Punkte: Die Nähe zu Textauswahl und OCR bleibt bestehen, und auch ein abstrahiertes lateinisches M ist nicht vollständig schriftunabhängig. Ob die neue Fassung tatsächlich besser als K4 ist, entscheidet die nächste Blindtafel.

### Abschließende Empfehlung

Für Runde 2 würde ich ausschließlich **K4, K4+, K6 und K7** auf einer identisch aufgebauten Blindtafel gegenüberstellen. K4 unbedingt unverändert als Kontrolle behalten.

Für einen anschließenden Test mit Familienforschern zwischen 45 und 75 Jahren würde ich vor jeder Produkterklärung drei offene Fragen stellen:

1. „Was vermuten Sie, kann diese App?“
2. „Was bedeuten die einzelnen Teile dieses Symbols für Sie?“
3. „Welche dieser Apps würden Sie öffnen, um einen schwer lesbaren alten Brief zu entziffern?“

Die erste Frage ist besonders wichtig. Wer vorher „alte Handschrift lesen“ erklärt, testet anschließend vor allem die Zustimmung zur bereits gelieferten Interpretation.

**Meine Entscheidung heute: K4 als Markenprinzip, K4+ als bevorzugte Ausarbeitung.** Die Orchidee sollte nicht einfach für Handschrift stehen, sondern für die Verbindung zwischen Original und lesbarer Abschrift. Genau diese Verbindung ist ManuLinea.
