# Gegenlesen: frage-logo-wortlaut-1

Stand: 2026-12-15 01:13 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/logo-wortlaut-auftrag.md docs/qualitaet/gegenlesen/eingabe/logo-wortlaut/logo-wortlaut-entwuerfe.png docs/qualitaet/gegenlesen/eingabe/logo-wortlaut/logo-wortlaut-start-A.png docs/qualitaet/gegenlesen/eingabe/logo-wortlaut/logo-wortlaut-start-B.png docs/qualitaet/gegenlesen/eingabe/logo-wortlaut/logo-wortlaut-start-C.png docs/qualitaet/gegenlesen/eingabe/logo-wortlaut/logo-wortlaut-start-D.png · geschätzte Kosten: 0.30 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Eigene Entwürfe für Fonotinta

**Gestaltungsentscheidung:** Ich würde nicht primär die Aufnahme darstellen, sondern das Ergebnis der Aufnahme: Sprache, die zu Schrift wird. Das unterscheidet Fonotinta von einem gewöhnlichen Diktiergerät.

Alle Entwürfe verwenden ausschließlich Kopiertinte `#8C1C9A`, Hellzeile `#FAFAFB` und Dunkel `#0B0B0F`. Die äußere Rundung bleibt iOS überlassen.

### E – Sprechfeder

**Idee:** Eine Sprechblase, deren unteres Ende zur geschlitzten Schreibfeder wird. Gesprochenes und Geschriebenes in einer einzigen Silhouette.

Hell:
```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#FAFAFB"/>
  <path fill="#8C1C9A" d="
    M408 176
    H616
    C776 176 890 293 890 456
    C890 619 776 736 616 736
    H492
    L208 868
    L252 688
    C176 639 134 561 134 456
    C134 293 248 176 408 176
    Z"/>
  <circle cx="416" cy="612" r="66" fill="#FAFAFB"/>
  <path d="M198 880 L416 612"
        fill="none" stroke="#FAFAFB" stroke-width="44"/>
</svg>
```

Dunkel:
```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#0B0B0F"/>
  <path fill="#8C1C9A" d="
    M408 176
    H616
    C776 176 890 293 890 456
    C890 619 776 736 616 736
    H492
    L208 868
    L252 688
    C176 639 134 561 134 456
    C134 293 248 176 408 176
    Z"/>
  <circle cx="416" cy="612" r="66" fill="#0B0B0F"/>
  <path d="M198 880 L416 612"
        fill="none" stroke="#0B0B0F" stroke-width="44"/>
</svg>
```

**Stärke:** Die Markenidee steckt unmittelbar in der Form.  
**Schwäche:** Die Sprechblase kann zunächst als Messenger wahrgenommen werden. Die Feder ist die zweite Lesart.

### F – Tintenligatur

**Idee:** Ein handgezeichnetes kleines „f“ und „t“ für **f**ono**t**inta mit gemeinsamem Querstrich – zugleich eine geschriebene Zeile.

Hell:
```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#FAFAFB"/>
  <g fill="none" stroke="#8C1C9A"
     stroke-width="112" stroke-linecap="round"
     stroke-linejoin="round">
    <path d="
      M300 790
      V386
      C300 244 376 176 494 206"/>
    <path d="M170 442 H844"/>
    <path d="
      M638 286
      V650
      C638 774 712 812 836 760"/>
  </g>
</svg>
```

Dunkel:
```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#0B0B0F"/>
  <g fill="none" stroke="#8C1C9A"
     stroke-width="112" stroke-linecap="round"
     stroke-linejoin="round">
    <path d="
      M300 790
      V386
      C300 244 376 176 494 206"/>
    <path d="M170 442 H844"/>
    <path d="
      M638 286
      V650
      C638 774 712 812 836 760"/>
  </g>
</svg>
```

**Stärke:** Ruhig, typografisch, erwachsen. Auch außerhalb der App als Wortmarkenbestandteil verwendbar.  
**Schwäche:** Erklärt die Funktion praktisch nicht. „ft“ ist keine unbelastete Buchstabenkombination.

### G – Zitatzug

**Idee:** Zwei schließende Anführungszeichen. Das zweite schreibt in einem langen Tintenzug die abschließende Zeile unter das Gesagte.

Hell:
```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#FAFAFB"/>
  <g fill="#8C1C9A">
    <path d="
      M452 334
      C452 478 359 584 228 624
      L198 550
      Q285 506 300 450
      C230 450 174 396 174 324
      C174 246 232 188 310 188
      C394 188 452 248 452 334
      Z"/>
    <path d="
      M850 334
      C850 628 635 836 332 836
      H228
      A54 54 0 0 1 228 728
      H332
      C532 728 680 622 716 450
      C634 454 572 398 572 324
      C572 246 630 188 708 188
      C792 188 850 248 850 334
      Z"/>
  </g>
</svg>
```

Dunkel:
```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#0B0B0F"/>
  <g fill="#8C1C9A">
    <path d="
      M452 334
      C452 478 359 584 228 624
      L198 550
      Q285 506 300 450
      C230 450 174 396 174 324
      C174 246 232 188 310 188
      C394 188 452 248 452 334
      Z"/>
    <path d="
      M850 334
      C850 628 635 836 332 836
      H228
      A54 54 0 0 1 228 728
      H332
      C532 728 680 622 716 450
      C634 454 572 398 572 324
      C572 246 630 188 708 188
      C792 188 850 248 850 334
      Z"/>
  </g>
</svg>
```

**Stärke:** Die Anführungszeichen stehen für wörtliche Wiedergabe, nicht bloß für Tonaufnahme. Der ungewöhnlich lange zweite Strich gibt dem Zeichen eine eigene Handschrift.  
**Schwäche:** Kann als lächelndes Gesicht gelesen werden. Die Tonaufnahme erschließt sich nicht unmittelbar.

### Empfehlung aus Teil 1

| Platz | Entwurf | Begründung |
|---:|---|---|
| 1 | **G – Zitatzug** | Stärkste eigenständige Markenform. Gute Verbindung zu „Wort für Wort“. |
| 2 | **E – Sprechfeder** | Beste begriffliche Verschmelzung von Sprache und Schrift, aber Messenger-Nähe. |
| 3 | **F – Tintenligatur** | Typografisch sauber, für eine noch unbekannte Marke zu erklärungsbedürftig. |

**Meine unabhängige Wahl: G.** Ein Zeichen, das man nach kurzer Bekanntschaft aus dem Gedächtnis nachzeichnen kann, ist mir lieber als eine kleine Funktionsillustration.

---

## 2. Gemeinsame Blindbewertung A–G

**Methodische Ehrlichkeit:** Eine echte Verblindung ist nicht möglich, weil die fremden Entwürfe bereits im Auftrag sichtbar sind und ich die Urheberschaft kenne. Ich bewerte alle sieben nach identischen Kriterien, ohne Herkunftsbonus. Teil 1 bleibt unverändert.

- **Sicher:** Die sichtbaren Eigenschaften der gelieferten Bildschirmfotos A–D, die SVG-Geometrien E–G und die berechenbaren Farbkontraste.
- **Aus dem Gedächtnis:** Ähnlichkeiten mit bestehenden App-Symbolen und bekannten Zeichen; keine aktuelle Markenrecherche.
- **Geschätzt:** Sämtliche Gestaltungspunkte, Nutzerassoziationen und die Kleinwirkung von E–G. Für Letztere liegen keine gerenderten Vergleichsbilder vor.

### Bewertung

5 = ausgezeichnet, 4 = gut, 3 = brauchbar, 2 = schwach, 1 = ungeeignet. Alle Kriterien gleich gewichtet.

| Entwurf | A – 60 px | B – Marke | C – Eigenständig | D – Hell/dunkel | E – Gestaltung | Summe /25 | Rang |
|---|---:|---:|---:|---:|---:|---:|---:|
| A – Welle mit Punkt | 4 | 4 | 3 | 4 | 3 | **18** | 4= |
| B – Wellen-F | 3 | 4 | 4 | 4 | 3 | **18** | 4= |
| **C – Tintentropfen** | **5** | **5** | **4** | **3** | **5** | **22** | **1** |
| D – Sprecherliste | 4 | 2 | 2 | 4 | 3 | **15** | 7 |
| **E – Sprechfeder** | 4 | 5 | 3 | 3 | 4 | **19** | **3** |
| F – Tintenligatur | 5 | 3 | 2 | 3 | 4 | **17** | 6 |
| **G – Zitatzug** | **5** | 4 | **4** | 3 | 4 | **20** | **2** |

### Strenges Einzelurteil

| Entwurf | Was funktioniert | Was dagegen spricht |
|---|---|---|
| **A** | Verständliche Bewegung vom Ton zur geraden Schreibzeile und zum Satzpunkt. | Im Startbildschirm auffällig randnah. Wirkt eher wie ein Audioplayer, ein Messsignal oder ein Bedienelement als wie eine vollständige Marke. |
| **B** | Gute Verbindung von Initiale, Ton und Text. Eigene Idee. | Die kleine Welle ist genau das Detail, das bei 29 px verloren geht. Der obere Übergang wirkt zusammengesteckt, nicht selbstverständlich gezeichnet. |
| **C** | Beste geschlossene Silhouette. Ton und Tinte sind innerhalb einer Sekunde gemeinsam lesbar. Auch bei 29 px bleibt die Grundidee erhalten. | Tropfen allein sind generisch; Assoziationen mit Wasser, Gesundheit oder Flüssigkeit sind möglich. Die dunkle Fassung ist zu kontrastarm. |
| **D** | Passt hervorragend zu den Sprecherspuren innerhalb der App. | Als App-Symbol praktisch eine Aufzählungsliste. Könnte ebenso Kontakte, Aufgaben oder Notizen bedeuten. **Gutes UI-Zeichen, schwaches Markenzeichen.** |
| **E** | Sprache und Schreibfeder sind sinnvoll ineinandergebaut. | Die Sprechblase dominiert. Ohne Erklärtext ist die Schreibfeder nicht zwingend erkennbar. |
| **F** | Sehr einfach und robust. | „ft“ besitzt bereits starke Fremdassoziationen, unter anderem zur Financial Times. Kein unmittelbarer Bezug zur Aufnahme. |
| **G** | Persönliche, typografische Form. Das wörtliche Zitat passt zum Produktversprechen. | Kann wie ein freundliches Gesicht oder eine Zitatesammlung wirken. Weniger unmittelbar als C. |

### Was die Startbildschirme tatsächlich zeigen

**C gewinnt auch dort.** Nicht, weil es besonders dekorativ wäre, sondern weil es als einziges der vier gelieferten Zeichen eine große, zusammenhängende und schnell erfassbare Farbfläche besitzt.

- **A** ist zu breit und zu flach.
- **B** lebt von einem zu kleinen Detail.
- **C** besitzt eine eigene Silhouette.
- **D** ist optisch zu klein und zu austauschbar.

Allerdings sind die neutralen Nachbarsymbole ein zu bequemer Test. Gegen farbige Quadrate ohne Innenzeichen wirkt praktisch jedes einigermaßen gestaltete Symbol eigenständig. Der nächste Vergleich sollte zwischen echten Aufnahme-, Notiz-, Messenger- und Produktivitäts-Apps stattfinden.

### Das gemeinsame Problem der Dunkelfassungen

**Sicher, rechnerisch:** Aus den vorgegebenen sRGB-Farben ergeben sich ungefähr folgende Kontrastverhältnisse:

| Farbpaar | Kontrast |
|---|---:|
| Kopiertinte auf Weiß | 7,6 : 1 |
| Kopiertinte auf `#FAFAFB` | 7,3 : 1 |
| Kopiertinte auf `#0B0B0F` | **2,6 : 1** |

Das ist keine behauptete App-Store-Mindestanforderung, sondern ein gestalterisches Problem. Der gleiche Purpurwert wirkt vor Schwarz erheblich stumpfer. Insbesondere bei C verschwindet die innere Welle teilweise im Tropfen.

**Ich würde die Markenfarbe beibehalten, aber die Welle auch im Dunkelmodus hell zeichnen.** Die strikte Negativumkehr ist hier gestalterisch schlechter als die bewusste Ausnahme.

### Gesamtplatz 1–3: jeweils zwei Verbesserungen

| Platz | Entwurf | Verbesserung 1 | Verbesserung 2 |
|---:|---|---|---|
| **1** | **C – Tintentropfen** | Die wiederholte Sinuswelle auf einen ausgeprägten Wellenzug reduzieren, der rechts in eine gerade Schriftzeile übergeht. Damit wird aus „Ton in Tinte“ tatsächlich „Ton wird zu Schrift“. | Im Dunkelmodus die innere Linie hell statt schwarz ausführen. Der Markenfarbton bleibt identisch. |
| **2** | **G – Zitatzug** | Den langen unteren Bogen früher in eine horizontale Zeile überführen, damit er weniger wie ein Mund aussieht. | Das kantige Ende des ersten Anführungszeichens leicht abrunden, passend zum Auslauf des zweiten. |
| **3** | **E – Sprechfeder** | Den Federschlitz von 44 auf 60 SVG-Einheiten verbreitern, damit er bei 29 px nicht zuläuft. | Die rechte untere Blasenkante um etwa 50 Einheiten nach oben ziehen, damit die Feder mehr eigene Fläche erhält. |

---

## 3. Gesamtplatz 1 – Fonotinta „Ton wird Tinte“

**Entscheidung: C, weiterentwickelt.**

Der Tropfen bleibt die unverwechselbare Grundform. Im Inneren beginnt das Zeichen als Tonbewegung und endet als geschriebene Zeile. Genau diese Transformation fehlt dem ursprünglichen C noch.

Keine zusätzliche Initiale, kein Satzpunkt, keine zweite Akzentfarbe.

### Finale Fassung – Hell

`fonotinta-icon-light.svg`

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     width="1024" height="1024"
     viewBox="0 0 1024 1024">
  <title>Fonotinta – Ton wird Tinte</title>

  <rect width="1024" height="1024" fill="#FAFAFB"/>

  <path fill="#8C1C9A" d="
    M512 154
    C449 244 254 428 254 610
    C254 757 365 870 512 870
    C659 870 770 757 770 610
    C770 428 575 244 512 154
    Z"/>

  <path d="
    M334 614
    C354 576 364 556 388 556
    C428 556 434 670 474 670
    C509 670 512 610 548 610
    H690"
    fill="none"
    stroke="#FAFAFB"
    stroke-width="54"
    stroke-linecap="round"
    stroke-linejoin="round"/>
</svg>
```

### Finale Fassung – Dunkel

`fonotinta-icon-dark.svg`

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     width="1024" height="1024"
     viewBox="0 0 1024 1024">
  <title>Fonotinta – Ton wird Tinte, Dunkel</title>

  <rect width="1024" height="1024" fill="#0B0B0F"/>

  <path fill="#8C1C9A" d="
    M512 154
    C449 244 254 428 254 610
    C254 757 365 870 512 870
    C659 870 770 757 770 610
    C770 428 575 244 512 154
    Z"/>

  <path d="
    M334 614
    C354 576 364 556 388 556
    C428 556 434 670 474 670
    C509 670 512 610 548 610
    H690"
    fill="none"
    stroke="#FAFAFB"
    stroke-width="54"
    stroke-linecap="round"
    stroke-linejoin="round"/>
</svg>
```

### Technische Kontrolle

Die folgenden Maße sind aus der SVG-Geometrie berechnet, nicht aus einem gerenderten Screenshot gemessen.

| Merkmal | 1024 px | 60 px | 29 px |
|---|---:|---:|---:|
| Tropfenbreite | 516 | 30,2 | 14,6 |
| Tropfenhöhe | 716 | 42,0 | 20,3 |
| Strichstärke innen | 54 | 3,2 | 1,5 |
| Gerade Schreibzeile | 142 | 8,3 | 4,0 |
| Außenrundung | keine | System | System |
| Transparenz des Gesamtbilds | keine | – | – |

**Mein Schlussurteil:** C ist der richtige Ausgangspunkt für Fonotinta. Der Tropfen verkauft die Tinte, die Welle erklärt den Ton, die gerade Linie erklärt das Ergebnis. Die drei Bestandteile brauchen weder einen Schriftzug noch eine zusätzliche Illustration.

Ich würde diese Fassung in den nächsten echten Startbildschirmtest schicken. **Keine weitere Ideenrunde, aber auch noch keine ungeprüfte Produktionsfreigabe.** Entscheidend ist jetzt, ob die neue Innenlinie bei 29 px tatsächlich sauberer wirkt als die ursprüngliche Welle.
