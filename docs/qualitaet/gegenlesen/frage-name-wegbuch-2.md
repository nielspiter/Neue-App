# Gegenlesen: frage-name-wegbuch-2

Stand: 2026-12-14 22:10 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/name-wegbuch-runde2-auftrag.md docs/qualitaet/gegenlesen/eingabe/name-wegbuch-abstimmung-r1.md · geschätzte Kosten: 0.16 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. ViaFolio gegen Kilovia

**Zustimmung: Kilovia behalten.** ViaFolio hat genau einen Vorteil: Es erzählt zusammen mit dem Straßenbuch die vollständigere Markengeschichte. Den Einwand gegen den Binnen-Großbuchstaben halte ich für schwach, die begriffliche Vorbelegung und den schwächeren Kilometerbezug dagegen für relevant. Die 0,7 Punkte Abstand sind bei drei Bewertungen desselben Modelltyps kein belastbarer Qualitätsunterschied, aber es fehlt schlicht ein überzeugender Grund für den Umbau.

## 2. Kilovia in 8 Sprachen

**Zustimmung zum Namen, Widerspruch zur Begründung:** Dass man in allen acht Sprachen gleichermaßen „Kilometer“ und „Weg“ hört, stimmt nicht.

**Wissensstand:** Sprachkenntnisse aus dem Gedächtnis, keine aktuelle Wörterbuch-, Slang- oder Muttersprachlerprüfung; Aussprachevarianten und Risikostufen sind Einschätzungen.

| Sprache | Aussprache und mögliche Schreibfehler | Bedeutung und Umgangssprache | Risiko |
|---|---|---|---|
| DE | Ki-lo-vi-a; eventuell Kilowia | Kilo zunächst Gewicht; Via als Weg bekannt | gering |
| EN | Kee-lo-vee-ah oder Kee-lo-vy-ah; eventuell Kylovia | Kilo als Gewicht, im Kriminalitätskontext auch Drogenmenge; Kilometerbezug in Meilenmärkten schwächer | mittel |
| FR | Ki-lo-vja oder Ki-lo-vi-a | Kilo primär Gewicht; *via* als „über“ geläufig | gering |
| ES | Regulär ki-LO-bja; bei erkanntem *vía* auch ki-lo-BÍ-a; Kilobia oder Kilovía | *Vía* = Weg, Straße; ES-MX: *kilo* auch in umgangssprachlichen Mengenangaben | mittel |
| IT | Ki-lo-VI-a; eventuell Chilovia | *Chilo* = Kilo, *via* = Straße; sehr guter Bedeutungsbezug | gering |
| PT | Ki-lo-VI-a; besonders Quilovia als Hörschreibweise | *Quilo* = Kilo, *via* = Verkehrsweg; auch für PT-BR keine mir bekannte anstößige Gesamtbedeutung | mittel |
| NL | Ki-lo-vi-a; regional weicher Übergang zwischen v und f | Kilo als Gewicht, *via* als „über“ | gering |
| PL | Ki-LO-wja oder Ki-lo-WI-a; Kilowia als naheliegende Schreibweise | Kilo als Gewicht; fremdsprachliches v erschwert das Diktieren | mittel |

**Gewicht ist ein echtes, aber kleines Positionierungsrisiko; Drogen-Slang ist nach meiner Einschätzung kein ernsthaftes Markenrisiko**, weil dafür der entsprechende Kontext fehlt. Vor Veröffentlichung würde ich insbesondere ES-MX, PT-BR und PL auf die spontane Schreibweise testen – dort sehe ich das größere Problem als bei der Bedeutung.

## 3. Straßenbuch-Farbfassung

**Zustimmung zum Farbsystem, bedingter Widerspruch zur Umsetzung.** Die genannten SVGs und der Probebogen liegen mir hier nicht als Bilddaten vor, daher kann ich die tatsächliche Erkennbarkeit bei 29 px nicht bestätigen. Die aus den Farbwerten berechneten Kontraste zeigen aber eindeutig, wo das Risiko liegt:

| Farbpaar | Kontrastverhältnis | Gestalterisches Urteil bei 29 px |
|---|---:|---|
| Schwarz auf Gelb | 11,0:1 | ausgezeichnet |
| Blau auf Gelb | 5,0:1 | gut |
| Blau auf Schwarz | 2,2:1 | kritisch für schmale Streifen |
| Gelb auf Schwarz | 11,0:1 | ausgezeichnet |
| Gelb auf `#E8E8E8` | 1,3:1 | ungeeignet für schmale Streifen |

**Meine Empfehlung:** Den Mittelstreifen immer auf einer ausgesparten Fahrbahn platzieren – hell Blau auf Gelb, dunkel Gelb auf Schwarz, getönt stark kontrastierende Grauwerte statt bloßer automatischer Entsättigung.

**SVG 1 – verbesserte Hauptfassung als konstruktive Alternative**, falls der blaue Mittelstreifen bisher unmittelbar auf Schwarz liegt; nicht rastergeprüft.

`logo-platz1-strassenbuch-r2.svg`

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     width="1024" height="1024"
     viewBox="0 0 1024 1024">

  <!-- Vollflächiger Grund, keine Maske -->
  <rect width="1024" height="1024" fill="#FFC72C"/>

  <!-- Aufgeschlagenes Buch -->
  <path fill="#1B1B1B" d="
    M128 210
    C267 171 411 199 512 282
    C613 199 757 171 896 210
    V788
    C747 748 615 773 512 854
    C409 773 277 748 128 788
    Z"/>

  <!-- Perspektivische Fahrbahn -->
  <path fill="#FFC72C" d="
    M442 340
    H582
    L660 708
    Q582 722 512 770
    Q442 722 364 708
    Z"/>

  <!-- Drei kräftige Mittelstreifen -->
  <path fill="#1450A0" d="
    M486 376 H538 L540 456 H484 Z
    M482 504 H542 L544 588 H480 Z
    M478 636 H546 L548 704 H476 Z"/>

</svg>
```

| Element | Hell | Dunkel | Getönt – Vorschlag |
|---|---|---|---|
| Grund | `#FFC72C` | `#1B1B1B` | `#181818` |
| Buch | `#1B1B1B` | `#E8E8E8` | `#FFFFFF` |
| Fahrbahn | `#FFC72C` | `#1B1B1B` | `#181818` |
| Mittelstreifen | `#1450A0` | `#FFC72C` | `#FFFFFF` |

## 4. Markenidee neu

**Zustimmung zur Richtung, aber kürzer:** „Sauber im Buch“ klingt bemüht und „Kilometer auf dem Weg“ ist sprachlich redundant.

**Markenidee:** Kilovia bringt jede Fahrt von der Straße ins Buch.

| Sprache | Markenzeile |
|---|---|
| DE | **Jede Fahrt. Ein Fahrtenbuch.** |
| EN | **Every trip. One logbook.** |

## 5. Menü-Symbol Eingang

**Gestalterisch ja, semantisch nur bedingt.** Bei 25 pt unterscheiden sich ein breites, aufgeschlagenes Buch mit unterbrochener Mittellinie und ein hochformatiges Berichtsblatt mit horizontalen Textzeilen voraussichtlich ausreichend. Ein Buch bedeutet allerdings eher „Fahrtenbuch“ als „Eingang“ – deshalb würde ich hier die Textbeschriftung unbedingt beibehalten. Auf zusätzliche Straßenränder, Seitenlinien und Pfeile würde ich in dieser Größe verzichten.

**SVG 2 – `menue-eingang-strassenbuch.svg`**

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     width="24" height="24"
     viewBox="0 0 24 24"
     fill="none"
     stroke="currentColor"
     stroke-width="1.8"
     stroke-linecap="round"
     stroke-linejoin="round">

  <!-- Offenes Buch, breite Silhouette -->
  <path d="
    M2 4.5
    Q7 3 12 6.5
    Q17 3 22 4.5
    V18.5
    Q17 17 12 20.5
    Q7 17 2 18.5
    Z"/>

  <!-- Buchfalz als Straßenmittelstreifen -->
  <path d="
    M12 6.5 V8.5
    M12 12 V14
    M12 17.5 V20.5"/>

</svg>
```
