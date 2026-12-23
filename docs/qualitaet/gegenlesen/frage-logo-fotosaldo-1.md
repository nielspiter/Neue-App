# Gegenlesen: frage-logo-fotosaldo-1

Stand: 2026-12-23 14:43 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/logo-fotosaldo-1/auftrag.md docs/qualitaet/gegenlesen/eingabe/logo-fotosaldo-1/S1.png docs/qualitaet/gegenlesen/eingabe/logo-fotosaldo-1/S2.png docs/qualitaet/gegenlesen/eingabe/logo-fotosaldo-1/S3.png docs/qualitaet/gegenlesen/eingabe/logo-fotosaldo-1/S4.png · geschätzte Kosten: 0.14 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## Teil A – Blindbewertung S1–S4

**Bewertungsgrundlage:** Sichtbare Gestaltung = direkt beobachtet. Punktwerte, Wirkung bei 60 px und Verwechslungsrisiken = gestalterische Einschätzung, kein Nutzertest. Keine Annahmen über die Herkunft. Keine externen Studien oder App-Store-Regeln herangezogen.

10 bedeutet jeweils optimal, alle Kriterien gleich gewichtet.

| Symbol | (1) Klein | (2) Markenidee | (3) Eigenständig | (4) Unverwechselbar | Σ /40 |
|---|---:|---:|---:|---:|---:|
| S1 | 8 | 6 | 3 | 3 | **20** |
| S2 | 8 | 9 | 9 | 8 | **34** |
| S3 | 9 | 5 | 4 | 4 | **22** |
| S4 | 9 | 3 | 3 | 2 | **17** |

| Symbol | Stärke | Schwäche |
|---|---|---|
| **S1** | Foto und darunterliegende Buchungszeilen transportieren die Produktmechanik grundsätzlich verständlich. | Sieht eher nach einem generischen Bild-mit-Beschreibung-Platzhalter als nach einer Marke aus. |
| **S2** | Die Kombination aus Foto und Waage übersetzt als einzige den vollständigen Namen in ein eigenständiges Bildzeichen. | Der Abstand zwischen Foto und Balken ist für kleine Darstellung zu knapp, das blasse Gegengewicht wirkt unentschlossen. |
| **S3** | Die robuste Silhouette und das Minus vermitteln unmittelbar Reduktion. | Ohne Fotohinweis könnte es ebenso eine Kartenverwaltung, ein Duplikatentferner oder eine Abbuchungsfunktion sein. |
| **S4** | Die absteigenden Balken sind selbst stark verkleinert ausgezeichnet erfassbar. | Das Zeichen kommuniziert vor allem Statistik, Finanzen oder sinkende Kennzahlen – nicht FotoSaldo. |

**Klare Gegenposition:** Minimalismus allein ist keine Markenqualität. S4 ist formal sauber, strategisch aber der schwächste Entwurf. S2 besitzt als einziger bereits eine erzählbare visuelle Identität.

## Teil B – Drei eigene Entwürfe

### S5 – Der Fotobeleg

**Idee:** Ein Foto auf einem gezackten Kassenbeleg mit negativer Buchungszeile macht aus dem Aufräumen eine nachvollziehbare Abrechnung.

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#1D7CF2"/>
  <path fill="#FFFFFF" d="
    M280 136
    H744
    Q816 136 816 208
    V888
    L740 814
    L664 888
    L588 814
    L512 888
    L436 814
    L360 888
    L284 814
    L208 888
    V208
    Q208 136 280 136
    Z"/>
  <circle cx="644" cy="270" r="56" fill="#1D7CF2"/>
  <path fill="#1D7CF2" d="
    M284 514
    L434 290
    L550 436
    L628 350
    L740 514
    Z"/>
  <rect x="284" y="620" width="116" height="64"
        rx="32" fill="#0B0B0F"/>
  <rect x="448" y="620" width="292" height="64"
        rx="32" fill="#0B0B0F"/>
</svg>
```

### S6 – Das Bergminus

**Idee:** Das Minus wird zur Aussparung im Fotomotiv selbst – weniger Speicherverbrauch, ohne ein zusätzliches Löschsymbol zu benötigen.

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#FFFFFF"/>
  <circle cx="668" cy="242" r="84" fill="#0B0B0F"/>
  <path fill="#1D7CF2" d="
    M132 624
    L344 290
    Q376 240 414 286
    L552 458
    L644 368
    Q680 332 714 374
    L886 600
    Q904 624 904 658
    V718
    Q904 800 822 800
    H202
    Q120 800 120 718
    V672
    Q120 644 132 624
    Z"/>
  <rect x="348" y="598" width="328" height="80"
        rx="40" fill="#FFFFFF"/>
</svg>
```

### S7 – Die Bildauswahl

**Idee:** Drei Bildsegmente ergeben gemeinsam eine Landschaft, deren hervorgehobenes Mittelstück für die begründete Auswahl des besten Fotos steht.

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#0B0B0F"/>
  <rect x="108" y="260" width="232" height="540"
        rx="64" fill="#EAF3FE"/>
  <rect x="396" y="156" width="232" height="644"
        rx="64" fill="#1D7CF2"/>
  <rect x="684" y="260" width="232" height="540"
        rx="64" fill="#EAF3FE"/>
  <circle cx="222" cy="398" r="58" fill="#0B0B0F"/>
  <path fill="#0B0B0F" d="
    M144 704
    L340 508
    V704
    Z"/>
  <path fill="#0B0B0F" d="
    M396 452
    L482 366
    L628 512
    V704
    H396
    Z"/>
  <path fill="#0B0B0F" d="
    M684 568
    L766 486
    L880 600
    V704
    H684
    Z"/>
</svg>
```

## Teil C – Gesamtrangliste und Einreichung

Auch die eigenen SVG-Entwürfe sind gestalterisch geschätzt, nicht auf einem tatsächlichen Home-Bildschirm getestet.

| Rang | Symbol | Klein | Marke | Eigenständig | Unverwechselbar | Σ /40 |
|---:|---|---:|---:|---:|---:|---:|
| 1 | **S2 – Fotowaage** | 8 | 9 | 9 | 8 | **34** |
| 2 | **S5 – Fotobeleg** | 8 | 9 | 8 | 7 | **32** |
| 3 | S6 – Bergminus | 9 | 7 | 7 | 6 | **29** |
| 4 | S7 – Bildauswahl | 7 | 6 | 8 | 6 | **27** |
| 5 | S3 – Kartenminus | 9 | 5 | 4 | 4 | **22** |
| 6 | S1 – Fotozeilen | 8 | 6 | 3 | 3 | **20** |
| 7 | S4 – Balken | 9 | 3 | 3 | 2 | **17** |

**Einreichen würde ich S2.** Auch vor meinen eigenen Entwürfen.

S5 erklärt die Buchungsmechanik besser, riskiert aber die Verwechslung mit einem Belegscanner. S6 ist unmittelbar, jedoch weniger markenspezifisch. S7 überbetont die Serienauswahl.

Für Runde 2 würde ich S2 gezielt nachschärfen:

- Fotokarte etwa 15 % vergrößern.
- Abstand zwischen Karte und Waagebalken deutlich erhöhen.
- Gegengewicht in der definierten Tönung `#EAF3FE` ausführen und etwas kräftiger gestalten.
- Neigung und asymmetrische Komposition unbedingt erhalten.

**Entscheidend:** FotoSaldo verkauft nicht bloß Speicherbereinigung, sondern begründetes Abwägen. Genau diesen Unterschied kann die Fotowaage langfristig als Marke besetzen.
