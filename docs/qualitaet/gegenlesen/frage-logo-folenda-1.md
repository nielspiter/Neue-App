# Gegenlesen: frage-logo-folenda-1

Stand: 2026-12-15 01:13 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/logo-folenda-auftrag.md docs/qualitaet/gegenlesen/eingabe/logo-folenda-claude.png · geschätzte Kosten: 0.27 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Bewertung K1–K3

**Bewertungsgrundlage:**  
- **Sicher:** Gestaltung und Größenwirkung der drei vorgelegten Symbole auf den abgebildeten Hintergründen.  
- **Aus dem Gedächtnis:** Gestaltung der Wettbewerber; kein aktueller App-Store-Abgleich.  
- **Einschätzung:** Sämtliche Punktwerte, Markenassoziationen und Aussagen zur erwarteten Nutzerwahrnehmung. Keine empirischen Testergebnisse.

Skala: 1 = unzureichend, 3 = brauchbar, 5 = ausgezeichnet.

| Symbol | A 60 px | B Marke | C Eigenständigkeit | D Design | E Hell/Dunkel | F International | Summe |
|---|---:|---:|---:|---:|---:|---:|---:|
| K1 – F mit Akzent | 5 | 3 | 4 | 5 | 5 | 2 | **24/30** |
| K2 – Mappe mit Uhr | 4 | 5 | 4 | 4 | 5 | 5 | **27/30** |
| K3 – Dokument mit Markierung | 4 | 3 | 2 | 4 | 5 | 5 | **23/30** |

### K1 – F mit Akzent

**Befund:** Handwerklich sauber und hervorragend verkleinerbar, aber das austauschbare Buchstabenzeichen erzählt praktisch nichts über das besondere Leistungsversprechen von Folenda.

Der amethystfarbene Abschluss ist sympathisch, wirkt allerdings eher wie nachträglich hinzugefügte Markenfarbe als wie ein bedeutungstragendes Gestaltungselement. Das Symbol könnte ebenso gut zu einer Finanz-, Fitness- oder Fokus-App gehören.

K1 ist ein brauchbares **Markenzeichen für eine bereits bekannte Marke**. Folenda muss sich diese Bekanntheit erst verdienen.

### K2 – Mappe mit Uhr

**Befund:** Das einzige der drei Symbole, das beide Bestandteile der Markenidee unmittelbar verbindet, allerdings noch etwas zu sehr wie ein vergrößertes Bedienoberflächen-Piktogramm wirkt.

Die Mappe steht für Ablage, die Uhr für Termine. Das ist eine ungewöhnlich präzise Übersetzung des Produktversprechens.

Meine Kritik:

- Die schwarze Außenkontur ist bei 60 px nur ungefähr 1,5–2 px stark.
- Die Uhr nimmt relativ wenig Fläche ein.
- Die Kombination aus schwarzer Kontur, weißer Innenfläche und farbiger Uhr erzeugt drei visuelle Ebenen, obwohl zwei reichen würden.
- Eine Mappe mit Uhr kann auch „zuletzt verwendete Dateien“ bedeuten.

Trotzdem: **K2 besitzt die beste strategische Grundlage.** Ich würde das Motiv weiterentwickeln, nicht ersetzen.

### K3 – Dokument mit Markierung

**Befund:** Farblich präsent und sofort als Dokumenten-App verständlich, aber zu nah an der allgemeinen PDF- und Scanner-Symbolsprache und damit zu wenig Folenda.

Die markierte Textstelle ist konzeptionell sinnvoll: Folenda zeigt, woher eine erkannte Frist stammt. In der kleinen Darstellung bleibt davon allerdings hauptsächlich ein violetter Strich übrig. Die Bedeutung erschließt sich nicht mehr.

Aus dem Gedächtnis: Dokumentkonturen, stilisierte Seiten und Scan-Motive gehören bereits zur visuellen Grundausstattung dieser Kategorie. Die andere Hintergrundfarbe allein schafft keine ausreichende Eigenständigkeit.

**Zwischenfazit:** K1 hat die stärkste Reduktion, K2 die stärkste Idee, K3 die stärkste Farbpräsenz. Davon ist die Idee am schwersten zu ersetzen.

---

## 2. Drei eigene Symbole

### Farbentscheidung

**Ich behalte Amethyst `#9A3BD9`.**

Die Farbe wirkt frisch, ist auf Weiß ausreichend präsent und grenzt sich von den verbreiteten blauen Scanner-Symbolen ab. Gegenüber dem bereits belegten Violett `#6A4BE0` ist sie deutlich rötlicher.

Allerdings würde ich die beiden Farben einmal nebeneinander auf einem echten Homescreen prüfen. Ein freier Eintrag im Stilregister garantiert noch keine ausreichende visuelle Unterscheidbarkeit.

Alle folgenden SVGs haben:

- 1024 × 1024 Zeichenfläche mit vollflächigem, undurchsichtigem Hintergrund;
- höchstens drei Farben;
- keine Verläufe, Schatten, Glaseffekte oder eingebauten App-Icon-Außenrundungen;
- ausschließlich Vektorgeometrie, keine Schriftdateien.

**Bewertungsvorbehalt:** Die folgenden Entwürfe sind geometrisch ausgearbeitet, aber hier nicht als gerenderte 60-px-Abbildungen geprüft. Ihre Bewertungen sind deshalb Prognosen und etwas unsicherer als bei K1–K3.

### S1 – Mappenzeit

**Idee:** Eine vollflächige amethystfarbene Mappe wird durch zwei ausgesparte weiße Uhrzeiger selbst zur Uhr – Ablage und Frist sind nicht zwei aufeinandergelegte Symbole, sondern ein gemeinsames Zeichen.

Das ist meine konsequenteste Interpretation der Markenidee. Keine schwarze Kontur, kein zusätzlicher Kreis, kein separates Abzeichen. Die Mappe trägt die Markenfarbe und funktioniert als große, zusammenhängende Silhouette.

| A | B | C | D | E | F | Summe |
|---:|---:|---:|---:|---:|---:|---:|
| 4 | 5 | 4 | 5 | 5 | 5 | **28/30** |

**Schwachstelle:** Ohne Zifferblatt können die Zeiger bei flüchtiger Betrachtung auch als abstrakter Winkel gelesen werden. Das ist der entscheidende Prüfpunkt.

**`logo-folenda-s1-mappenzeit.svg`**

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     width="1024" height="1024"
     viewBox="0 0 1024 1024">

  <rect width="1024" height="1024" fill="#FFFFFF"/>

  <path fill="#9A3BD9"
        d="
          M 248 220
          H 412
          Q 446 220 469 245
          L 526 306
          H 776
          Q 870 306 870 400
          V 710
          Q 870 804 776 804
          H 248
          Q 154 804 154 710
          V 314
          Q 154 220 248 220
          Z
        "/>

  <path d="M 512 414 V 552 L 636 624"
        fill="none"
        stroke="#FFFFFF"
        stroke-width="68"
        stroke-linecap="round"
        stroke-linejoin="round"/>

  <circle cx="512" cy="552" r="44"
          fill="#FFFFFF"/>

</svg>
```

**Geometrie bei 60 px:** Mappe ca. 42 × 34 px, Zeigerstärke ca. 4 px. Damit sollten selbst bei schneller Betrachtung keine relevanten Linien wegbrechen.

---

### S2 – Falz-F

**Idee:** Das F von Folenda erhält an seinem oberen Balken einen echten Dokumentenfalz, sodass der Buchstabe selbst zum Blatt wird.

K1 ist mir zu beliebig. Deshalb bekommt der farbliche Abschluss hier eine konkrete Bedeutung. Der Falz ist nicht aufgesetzt, sondern verändert die Silhouette des Buchstabens.

| A | B | C | D | E | F | Summe |
|---:|---:|---:|---:|---:|---:|---:|
| 5 | 4 | 4 | 5 | 5 | 2 | **25/30** |

**Schwachstelle:** Die Schriftabhängigkeit bleibt bestehen. Außerdem transportiert das Zeichen Dokumente, aber keine Fristen. Es ist stärker als Markenmonogramm denn als Produktbeschreibung.

**`logo-folenda-s2-falz-f.svg`**

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     width="1024" height="1024"
     viewBox="0 0 1024 1024">

  <rect width="1024" height="1024" fill="#FFFFFF"/>

  <path fill="#9A3BD9"
        d="
          M 330 184
          H 620
          L 804 368
          H 448
          V 460
          H 618
          Q 680 460 680 522
          V 568
          Q 680 630 618 630
          H 448
          V 778
          Q 448 840 386 840
          H 326
          Q 264 840 264 778
          V 250
          Q 264 184 330 184
          Z
        "/>

  <path fill="#CE95F0"
        d="
          M 620 184
          L 804 368
          H 686
          Q 620 368 620 302
          Z
        "/>

</svg>
```

**Geometrie bei 60 px:** Buchstabenhöhe ca. 38,4 px, Stammstärke ca. 10,8 px, Falz ca. 10,8 × 10,8 px. Keine Abhängigkeit von feinen Details.

---

### S3 – Fundstelle

**Idee:** Eine weiße Dokumentenseite mit einem direkt aus der Oberkante ausgesparten Lesezeichen steht für wichtige Unterlagen und die jederzeit wiederauffindbare Textstelle.

Hier nehme ich die stärkste Eigenschaft von K3 auf: eine unverwechselbar große Markenfarbfläche. Statt eines kleinen markierten Textstrichs bekommt die Seite jedoch ein großes, bereits in der Silhouette erkennbares Registerzeichen.

| A | B | C | D | E | F | Summe |
|---:|---:|---:|---:|---:|---:|---:|
| 5 | 3 | 3 | 5 | 5 | 5 | **26/30** |

**Schwachstelle:** Das Zeichen kann als Lesezeichen-, Lese- oder Wissens-App verstanden werden. Es erklärt das Wiederfinden wichtiger Inhalte, aber nicht die Terminüberwachung.

**`logo-folenda-s3-fundstelle.svg`**

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     width="1024" height="1024"
     viewBox="0 0 1024 1024">

  <rect width="1024" height="1024" fill="#9A3BD9"/>

  <path fill="#FFFFFF"
        d="
          M 320 176
          H 512
          V 434
          Q 512 450 526 442
          L 590 402
          L 654 442
          Q 668 450 668 434
          V 176
          H 704
          Q 784 176 784 256
          V 768
          Q 784 848 704 848
          H 320
          Q 240 848 240 768
          V 256
          Q 240 176 320 176
          Z
        "/>

  <rect x="334" y="540"
        width="356" height="64" rx="32"
        fill="#9A3BD9"/>

  <rect x="334" y="662"
        width="236" height="64" rx="32"
        fill="#9A3BD9"/>

</svg>
```

**Geometrie bei 60 px:** Dokument ca. 32 × 39 px, Lesezeichen ca. 9 × 16 px, Textbalken ca. 3,8 px stark. Die inhaltlich wichtige Markierung bleibt damit wesentlich größer als bei K3.

---

## 3. Plätze 1–3 über alle sechs Symbole und zusammengeführte Verbesserung

### Gesamtrangliste

| Platz | Symbol | Punkte | Entscheidender Grund |
|---:|---|---:|---|
| **1** | **S1 – Mappenzeit** | **28/30** | Präzise Markenidee mit der geringsten gestalterischen Komplexität. |
| **2** | **K2 – Mappe mit Uhr** | **27/30** | Inhaltlich am eindeutigsten, in der Ausführung noch zu piktogrammhaft. |
| **3** | **S3 – Fundstelle** | **26/30** | Sehr gute Flächenwirkung und Skalierbarkeit, aber schwächere Terminassoziation. |

Der Vorsprung von S1 beträgt bewusst nur einen Punkt. Ob die freistehenden Zeiger ohne Zifferblatt tatsächlich als Uhr erkannt werden, ist nicht gesichert. Scheitert diese Lesart in 60 px, steht K2 vor S1.

### Zusammengeführte Verbesserung: M1 – Fristmappe

**Meine Empfehlung für die nächste Logo-Runde.**

Ich würde K2 und S1 miteinander verbinden:

| Element | Übernahme | Begründung |
|---|---|---|
| Grundmotiv | K2 | Mappe und Uhr erklären gemeinsam das spezifische Produktversprechen. |
| Vollflächige Mappe | S1 | Beseitigt die dünne schwarze Kontur und stärkt die Markenfarbe. |
| Weißer Hintergrund | K1/S1 | Leicht, modern, passend zur vorgesehenen Produktoberfläche. |
| Rundes Zifferblatt | K2 | Sichert die Uhr-Lesart gegenüber S1 ab. |
| Größere Uhr | Neu | Die Frist ist ein Kernnutzen, kein nebensächliches Statusabzeichen. |
| Zwei Farben | S1 | Ruhiger und konsistenter als die dreistufige Farbverteilung von K2. |

Der entscheidende Unterschied zu K2: **Nicht mehr eine schwarze Mappe mit einem violetten Uhr-Badge, sondern eine amethystfarbene Mappe, aus der eine Uhr ausgespart ist.** Das verschiebt die Wirkung vom Funktionssymbol zum App-Zeichen.

**`logo-folenda-m1-fristmappe.svg`**

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     width="1024" height="1024"
     viewBox="0 0 1024 1024">

  <rect width="1024" height="1024" fill="#FFFFFF"/>

  <path fill="#9A3BD9"
        d="
          M 248 212
          H 402
          C 431 212 448 220 467 240
          L 528 304
          H 776
          C 836 304 874 342 874 402
          V 714
          C 874 774 836 812 776 812
          H 248
          C 188 812 150 774 150 714
          V 310
          C 150 250 188 212 248 212
          Z
        "/>

  <circle cx="512" cy="558" r="184"
          fill="#FFFFFF"/>

  <path d="M 512 454 V 558 L 600 610"
        fill="none"
        stroke="#9A3BD9"
        stroke-width="46"
        stroke-linecap="round"
        stroke-linejoin="round"/>

</svg>
```

### Erwartete Bewertung M1

| A | B | C | D | E | F | Summe |
|---:|---:|---:|---:|---:|---:|---:|
| 5 | 5 | 4 | 5 | 5 | 5 | **29/30** |

**Warum keine 30?** Eine Mappe mit Uhr ist kein exklusives Motiv. Auch Dateimanager, Backup-Apps und Anwendungen für zuletzt verwendete Dokumente können mit dieser Kombination arbeiten. Gegenüber gewöhnlichen Scanner-Symbolen ist die Abgrenzung gut, aber nicht uneinholbar.

### Größenprüfung anhand der SVG-Geometrie

Die folgenden Werte sind rechnerisch aus den Vektormaßen abgeleitet, keine Schätzungen der tatsächlichen Wahrnehmung.

| Element M1 | 1024 px | 60 px | 40 px |
|---|---:|---:|---:|
| Mappenbreite | 724 | 42,4 | 28,3 |
| Mappenhöhe | 600 | 35,2 | 23,4 |
| Zifferblattdurchmesser | 368 | 21,6 | 14,4 |
| Zeigerstärke | 46 | 2,7 | 1,8 |
| Oberer Mappensteg über der Uhr | 70 | 4,1 | 2,7 |

Die Proportionen sind bewusst so gewählt, dass auch bei 40 px keine tragende Linie rechnerisch unter einen Pixel fällt.

### Was ich vor der Freigabe noch prüfen würde

1. **M1, S1 und K2 nebeneinander rendern**, jeweils in 40, 60 und 120 px, ohne vergrößerte Vorschau als Entscheidungshilfe.
2. **Unbeschrifteter Wahrnehmungstest:** „Was macht diese App vermutlich?“ Nicht vorher erklären, dass es um Dokumente und Fristen geht. Besonders auf die Fehlinterpretationen Backup, Dateiverlauf und zuletzt geöffnet achten.
3. **Homescreen-Test mit echten Wettbewerbern**, nicht nur auf leeren grauen und schwarzen Flächen. Entscheidend ist die Wiederauffindbarkeit zwischen anderen Apps.
4. **iOS-Darstellungsvarianten separat prüfen.** Aus dem Gedächtnis unterstützt iOS seit iOS 18 unter anderem dunkle und eingefärbte App-Symbole. Die vorgelegte Darstellung eines unveränderten weißen Symbols auf schwarzem Hintergrund ist kein Nachweis dafür, dass die dunkle oder eingefärbte Systemvariante gelungen ist. Aktuelle Apple-Vorgaben habe ich nicht live überprüft.

**Mein Schlussurteil:** Folenda sollte sich nicht als weiterer Scanner präsentieren. Scannen ist der Eingang in das Produkt, nicht sein eigentlicher Wert. Der Wert ist, dass wichtige Unterlagen auffindbar bleiben und Fristen nicht vergessen werden.

Deshalb würde ich **M1 – Fristmappe** als führenden Entwurf, **S1** als minimalistische Alternative und **K2** als Kontrollentwurf in die nächste Runde nehmen. An F-Monogrammen und klassischen Dokumentseiten würde ich vorerst nicht weiterarbeiten.
