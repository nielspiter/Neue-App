# Gegenlesen: frage-logo-rezepte-1

Stand: 2026-12-23 14:43 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/logo-rezepte-auftrag.md · geschätzte Kosten: 0.30 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## App-Symbole für CookTab

**Gestaltungsentscheidung:** Der Reiter ist das stärkste Markenelement von CookTab. Er steckt im Namen, lässt sich unabhängig von der Sprache verstehen und bietet mehr Potenzial für eine eigene Bildmarke als ein weiteres Rezeptbuch mit Besteck. Ich würde ihn deshalb nicht als Dekoration, sondern als Bestandteil der Silhouette einsetzen.

Alle vier Entwürfe sind eigenständige SVGs mit randfüllendem Hintergrund, ohne Schriftdateien, Verläufe, Schatten, Glanz oder vorab abgerundete App-Symbol-Ecken.

### 1. Register-C – der Reiter wird zum Buchstaben

**Idee:** Ein kräftiges, eigens konstruiertes C, dessen obere linke Ecke gleichzeitig der Reiter einer Rezeptkarte ist. Safran als unverwechselbare Markenfläche.

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     viewBox="0 0 1024 1024"
     width="1024" height="1024">
  <rect width="1024" height="1024" fill="#F59614"/>
  <path fill="#111111" d="
    M 190 550
    V 238
    C 190 183 225 148 280 148
    H 383
    C 422 148 445 160 467 191
    L 505 244
    H 554
    C 690 244 797 309 850 420
    L 684 502
    C 658 449 614 418 550 418
    H 515
    C 431 418 376 470 376 550
    C 376 630 431 682 515 682
    H 550
    C 614 682 658 651 684 598
    L 850 680
    C 797 791 690 856 554 856
    H 515
    C 317 856 190 734 190 550
    Z"/>
</svg>
```

**Stärke:** Zwei Bestandteile des Namens in einem einzigen Zeichen: **C**ook + **Tab**. Keine zusätzliche Illustration notwendig. Auch als einfarbiges Logo außerhalb des App-Symbols verwendbar.

**Schwäche:** Ohne App-Namen ist der Bezug zum Kochen nicht unmittelbar ersichtlich. Die Form kann zunächst auch als Dokumenten-App gelesen werden.

---

### 2. Reiterdeckel – die Rezeptkarte wird zum Kochtopf

**Idee:** Der asymmetrische Reiter einer Registerkarte bildet gleichzeitig den Griff eines Topfdeckels. Darüber keine Dampfwölkchen, darunter keine weiteren Symbole.

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     viewBox="0 0 1024 1024"
     width="1024" height="1024">
  <rect width="1024" height="1024" fill="#111111"/>
  <path fill="#FFAD3D" d="
    M 174 420
    V 387
    C 174 325 221 280 282 280
    H 290
    V 245
    C 290 200 318 172 363 172
    H 458
    C 492 172 513 185 532 213
    L 578 280
    H 742
    C 803 280 850 325 850 387
    V 420
    C 850 434 840 444 826 444
    H 198
    C 184 444 174 434 174 420
    Z"/>
  <path fill="#FFFFFF" d="
    M 142 498
    H 882
    C 897 498 908 509 908 524
    V 546
    C 908 586 881 612 841 612
    H 816
    V 629
    C 816 764 734 846 599 846
    H 425
    C 290 846 208 764 208 629
    V 612
    H 183
    C 143 612 116 586 116 546
    V 524
    C 116 509 127 498 142 498
    Z"/>
</svg>
```

**Stärke:** Der Produktbereich ist sofort verständlich. Die beiden großen Farbflächen funktionieren auch bei starker Verkleinerung. Der versetzte Deckelgriff ist der gestalterische Kniff.

**Schwäche:** Trotz des Reiters bleibt der Kochtopf ein verbreitetes Kategoriezeichen. Die Eigenständigkeit ist geringer als bei einem eigens konstruierten Buchstaben. Außerdem verspricht das Symbol eher Kochen als Wochenplanung.

---

### 3. Wochenregister – ein Tag ist ausgewählt

**Idee:** Ein kompaktes Rezeptregister mit drei seitlichen Reitern; der aktive Reiter ist safranfarben. Das weiße C verbindet das Register mit dem Namen CookTab.

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     viewBox="0 0 1024 1024"
     width="1024" height="1024">
  <rect width="1024" height="1024" fill="#F6F7F9"/>
  <path fill="#111111" d="
    M 630 206
    H 778
    C 823 206 850 233 850 278
    V 316
    C 850 361 823 388 778 388
    H 630
    Z"/>
  <path fill="#F59614" d="
    M 630 421
    H 812
    C 857 421 884 448 884 493
    V 531
    C 884 576 857 603 812 603
    H 630
    Z"/>
  <path fill="#111111" d="
    M 630 636
    H 778
    C 823 636 850 663 850 708
    V 746
    C 850 791 823 818 778 818
    H 630
    Z"/>
  <rect x="140" y="158"
        width="564" height="708"
        rx="116" fill="#111111"/>
  <path fill="#FFFFFF" d="
    M 620 390
    L 516 449
    C 496 414 466 394 424 394
    C 356 394 311 442 311 512
    C 311 582 356 630 424 630
    C 466 630 496 610 516 575
    L 620 634
    C 581 706 512 748 424 748
    C 286 748 188 648 188 512
    C 188 376 286 276 424 276
    C 512 276 581 318 620 390
    Z"/>
</svg>
```

**Stärke:** Die Markenidee „Jeder Tag bekommt seinen Reiter“ ist hier am deutlichsten sichtbar. Der aktive Reiter lässt sich als wiederkehrendes Motiv in Wochenplanung, Onboarding, Widgets und Store-Screenshots übernehmen.

**Schwäche:** Mehr Einzelteile als Entwurf 1. Das Symbol kann wie ein Adressbuch, eine Notiz-App oder ein Organizer wirken. Das C und die Reiter konkurrieren etwas um Aufmerksamkeit.

**Bewusste Abweichung:** Drei statt sieben Reiter. Sieben wären inhaltlich wörtlicher, grafisch aber schlechter. Ein App-Symbol muss die Produktidee verdichten, nicht die Benutzeroberfläche nachbilden.

---

### 4. Register-Ei – Lebensmittel statt Küchengerät

**Idee:** Die organische Silhouette eines Spiegeleis geht rechts in einen geometrischen Registerreiter über. Der Dotter übernimmt die Markenfarbe.

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     viewBox="0 0 1024 1024"
     width="1024" height="1024">
  <rect width="1024" height="1024" fill="#111111"/>
  <path fill="#FFFFFF" d="
    M 680 292
    H 808
    C 856 292 884 320 884 368
    V 458
    C 884 506 856 534 808 534
    H 789
    C 789 574 820 615 820 672
    C 820 775 743 854 635 854
    C 569 854 532 829 483 829
    C 433 829 392 849 334 836
    C 221 812 150 727 150 619
    C 150 562 177 512 177 467
    C 177 425 159 399 164 350
    C 175 241 270 166 379 166
    C 448 166 485 190 535 192
    C 605 195 650 231 680 292
    Z"/>
  <circle cx="477" cy="510" r="170" fill="#FFAD3D"/>
</svg>
```

**Stärke:** Freundlich, appetitlich, mit wenigen Formen verständlich. Der Safranfarbton ist inhaltlich begründet und nicht bloß auf ein beliebiges Symbol aufgetragen.

**Schwäche:** Das Ei kann die App unnötig auf Frühstück oder einzelne Rezepte reduzieren. Der Reiter könnte als Pfannengriff gelesen werden. Die organische Form ist außerdem weniger konsequent zum sachlich-hellen Projektstil.

---

## Empfehlung

### Vergleich

**Schätzung:** Eigene gestalterische Bewertung von 1 bis 5, keine Nutzerstudie und kein gemessener Conversion-Test. Bei „Kein KI-Look“ bedeutet 5 eine besonders reduzierte, bewusst konstruierte Bildmarke.

| Kriterium | 1. Register-C | 2. Reiterdeckel | 3. Wochenregister | 4. Register-Ei |
|---|---:|---:|---:|---:|
| Erkennbarkeit bei 60 px | **5** | **5** | 4 | **5** |
| Passung zum Namen | **5** | 4 | **5** | 3 |
| Passung zur Wochenidee | 4 | 3 | **5** | 2 |
| Kochbezug ohne App-Namen | 2 | **5** | 2 | **5** |
| Eigenständigkeit | **5** | 3 | 4 | 3 |
| Kein KI-Look | **5** | 4 | **5** | 4 |
| Passung zum Projektstil | **5** | 4 | **5** | 4 |
| Als eigenständige Bildmarke verwendbar | **5** | 4 | 4 | 3 |

### Meine Wahl: Entwurf 1 – Register-C

Ich würde **das schwarze Register-C auf vollflächigem Safran** als Ausgangspunkt für die finale Marke nehmen.

| Aspekt | Begründung |
|---|---|
| **Erkennbarkeit bei 60 px** | Die Hauptform belegt ungefähr 39 × 41 px. Die kräftigen Buchstabenstriche sind dort etwa 10 px stark. Keine filigranen Linien, keine kleinteilige Illustration. |
| **Name** | Der Buchstabe steht für Cook, seine charakteristische Veränderung für Tab. Beide Namensbestandteile stecken in derselben Kontur. |
| **Markenidee** | Der Reiter ist Teil der Konstruktion, kein nachträglich aufgeklebtes Kalenderzeichen. |
| **Eigenständigkeit** | Ein modifizierter Buchstabe bietet mehr gestalterischen Spielraum als eine weitere Kombination bekannter Küchenutensilien. |
| **Kein KI-Look** | Zwei Vollfarben, eine geschlossene Zeichenform, ein einzelner visueller Einfall. Keine dekorative Überproduktion. |
| **Internationalisierung** | Keine Wochentagskürzel, Zahlen oder sprachabhängigen Beschriftungen. Das C bleibt in allen acht Sprachversionen gleich, solange der Produktname CookTab bleibt. |
| **Wiederverwendung** | Die Kontur funktioniert grundsätzlich auch als monochrome Bildmarke für Website, Ladebildschirm, Widget und Marketingmaterial. |

Der entscheidende Nachteil bleibt der fehlende unmittelbare Kochbezug. Den würde ich bewusst akzeptieren. **Die App heißt CookTab, nicht nur Tab.** Der Name liefert bereits einen Kategoriehinweis. Das Symbol muss nicht noch zusätzlich Rezept, Kochmodus, Kalender und Einkaufsliste erklären.

### Helle und dunkle Ausführung

Alle gelieferten SVGs haben einen deckenden Hintergrund und sind damit unabhängig vom Hintergrund des Betriebssystems. Für zusätzliche Erscheinungsvarianten würde ich folgende Farbbelegung verwenden. Die Geometrie bleibt unverändert.

| Entwurf | Helle bzw. reguläre Variante | Dunkle Variante |
|---|---|---|
| **1. Register-C** | Hintergrund `#F59614`, Zeichen `#111111` | Hintergrund `#111111`, Zeichen `#FFAD3D` |
| 2. Reiterdeckel | Hintergrund `#F6F7F9`, Deckel `#F59614`, Topf `#111111` | Hintergrund `#111111`, Deckel `#FFAD3D`, Topf `#FFFFFF` |
| 3. Wochenregister | Wie geliefert | Hintergrund `#111111`, Register weiß, C `#111111`, aktiver Reiter `#FFAD3D` |
| 4. Register-Ei | Hintergrund `#F6F7F9`, Eiform `#111111`, Dotter `#F59614` | Wie geliefert |

**Widerspruch zum naheliegenden Ansatz:** Eine helle App braucht kein weißes App-Symbol. Gerade beim Register-C würde ich den hellen UI-Hintergrund nicht übernehmen. Safran ist die wesentlich stärkere Wiedererkennungsfläche.

**Sicher, rechnerisch aus den angegebenen Farbwerten:** Der Kontrast von `#111111` auf `#F59614` beträgt nach der WCAG-Leuchtdichteformel ungefähr **8,4:1**. Weiß auf demselben Safran erreicht nur ungefähr **2,2:1**. Das ist keine behauptete App-Store-Vorgabe, sondern ein guter gestalterischer Grund für das schwarze statt eines weißen C.

### Abgrenzung zum Wettbewerb

**Aus dem Gedächtnis, nicht anhand aktuell abgerufener Store-Einträge geprüft:**

| Wettbewerber | Abgrenzung des Register-C |
|---|---|
| ReciMe | Eigenständige Buchstaben-Reiter-Konstruktion statt einer unmittelbar lebensmittelbezogenen Illustration. Die aktuelle visuelle Nähe würde ich vor Freigabe anhand der tatsächlichen Store-Symbole prüfen. |
| Pinterest | Keine rote Kreisfläche, kein weißer geschwungener Buchstabe, keine handschriftliche Anmutung. |
| Cookpad | Keine Kochmütze, keine entsprechende Umrissfigur. Bei der warmen Markenfarbe besteht dennoch eine gewisse kategorietypische Nähe. |

Eine garantierte Unverwechselbarkeit oder markenrechtliche Verfügbarkeit lässt sich daraus nicht ableiten. Insbesondere ein C und eine Ordnerform sind für sich genommen verbreitete Motive.

### Was ich vor der Freigabe noch prüfen würde

Die SVG-Geometrie ist geliefert; die tatsächliche Wirkung bei 60 px ist hier **gestalterisch eingeschätzt, nicht durch gerenderte Geräteansichten oder Nutzertests verifiziert**.

| Prüfung | Entscheidungskriterium |
|---|---|
| 60, 48 und 32 px rendern | Das C bleibt offen, der Reiter bleibt als absichtliche Form erkennbar. |
| Heller und dunkler Homescreen mit anderen Apps | Das Zeichen ist ohne Suche wiederzufinden und verschmilzt nicht mit benachbarten Symbolen. |
| Direkter Vergleich mit den drei Wettbewerbern | Keine Verwechslungsgefahr im tatsächlichen Store-Kontext. |
| Unbeschrifteter Kurztest | Wird Entwurf 1 als C mit Reiter oder überwiegend als gewöhnlicher Dateiordner gelesen? |
| Store-Test mit Entwurf 2 | Prüfen, ob der unmittelbare Kochbezug mehr qualifizierte Installationen bringt als die abstraktere Marke. |

**Aus dem Gedächtnis zu den Plattformvorgaben:** Für die finale Auslieferung sind plattformspezifische App-Icon-Assets erforderlich; insbesondere Android Adaptive Icons sollten mit getrenntem Vorder- und Hintergrund umgesetzt werden. Die SVGs sind dafür Gestaltungsvorlagen, keine bereits vollständig konfigurierten Store-Asset-Pakete. Die jeweils aktuellen Exportvorgaben würde ich vor dem Release verifizieren.

**Endentscheidung:** Entwurf **1** als Marke weiterentwickeln, Entwurf **2** als ernsthaften Gegenkandidaten für einen Store-Test behalten. Entwurf **3** liefert das stärkste Motiv für die Wochenplanung innerhalb der App. Entwurf **4** würde ich trotz seiner unmittelbaren Verständlichkeit nicht weiterverfolgen – sympathisch, aber zu wenig CookTab.
