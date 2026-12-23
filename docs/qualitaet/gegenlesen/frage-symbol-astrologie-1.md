# Gegenlesen: frage-symbol-astrologie-1

Stand: 2026-12-23 14:43 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/symbol-astrologie-auftrag.md docs/qualitaet/gegenlesen/eingabe/symbol-astrologie/aspekt-a.svg docs/qualitaet/gegenlesen/eingabe/symbol-astrologie/aspekt-linie.svg docs/qualitaet/gegenlesen/eingabe/symbol-astrologie/aspekt-winkel.svg · geschätzte Kosten: 0.30 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Eigene App-Symbole

Drei unterschiedliche Markenrichtungen: **astronomisches Zeichen, fotografisches Zeichen, Tagebuchzeichen.** Ich versuche bewusst nicht, sämtliche Produkteigenschaften in jedem Entwurf unterzubringen.

Alle drei Entwürfe verwenden ausschließlich die vorgegebenen Farben, geschlossene Hintergründe, keine Effekte und keine vorgezeichneten App-Icon-Ecken.

### Entwurf 1 – Kreissehne

**Idee:** Zwei Planeten im Abstand von 120° – der verbleibende Kreisbogen und ihre direkte Verbindung bilden ein eigenes, reduziertes Aspekt-Zeichen.

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#FFFFFF"/>
  <path d="M678 224.48 A332 332 0 1 1 180 512"
        fill="none"
        stroke="#1B2550"
        stroke-width="40"
        stroke-linecap="round"/>
  <path d="M180 512 L678 224.48"
        fill="none"
        stroke="#1B2550"
        stroke-width="52"
        stroke-linecap="round"/>
  <circle cx="180" cy="512" r="64" fill="#1B2550"/>
  <circle cx="678" cy="224.48" r="56" fill="#FF7A2F"/>
</svg>
```

**Gestalterische Entscheidung:** Der Kreis ist absichtlich nicht vollständig. Die gerade Verbindung ersetzt den kürzeren Kreisbogen. Dadurch entsteht eine eigene Silhouette statt eines gewöhnlichen Planeten- oder Horoskopsymbols.

**Auf 60 px:** Kreisbogen 2,34 px, Verbindung 3,05 px, Punkte 7,50 und 6,56 px.

**Risiko:** Kann ohne Kontext als abstraktes Messinstrument gelesen werden. Dafür ist das Zeichen als Marke gut ausbaufähig.

### Entwurf 2 – Tagesfenster

**Idee:** Zwei Ausschnitte eines fotografischen Suchers rahmen einen Aspekt von ungefähr 120° ein – der beobachtete Himmel trifft auf das festgehaltene Erlebnis.

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#F6F7F9"/>
  <g fill="none"
     stroke="#1B2550"
     stroke-width="44"
     stroke-linecap="round"
     stroke-linejoin="round">
    <path d="M400 174 H218 Q174 174 174 218 V400"/>
    <path d="M624 850 H806 Q850 850 850 806 V624"/>
  </g>
  <path d="M228 642 L468 402 L796 490"
        fill="none"
        stroke="#1B2550"
        stroke-width="44"
        stroke-linecap="round"
        stroke-linejoin="round"/>
  <circle cx="228" cy="642" r="56" fill="#1B2550"/>
  <circle cx="468" cy="402" r="54" fill="#FF7A2F"/>
  <circle cx="796" cy="490" r="56" fill="#1B2550"/>
</svg>
```

**Gestalterische Entscheidung:** Die beiden Rahmenecken stehen für das tägliche Foto. Der orange Punkt markiert den Scheitel des Aspekts. Das Symbol erzählt damit mehr über das konkrete Produkt als über Astrologie allgemein.

**Auf 60 px:** Linien 2,58 px, Punkte 6,33–6,56 px.

**Risiko:** Die Rahmenecken können eine Scanner- oder Foto-App suggerieren. Außerdem enthält das Zeichen mehr voneinander getrennte Elemente als Entwurf 1.

### Entwurf 3 – Doppelseite

**Idee:** Ein aufgeschlagenes Tagebuch, über dessen beide Seiten hinweg zwei Planeten verbunden sind – Vorhersage und tatsächliches Erleben.

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#FFFFFF"/>
  <g fill="#1B2550"
     stroke="#1B2550"
     stroke-width="20"
     stroke-linejoin="round">
    <path d="M164 202 L478 306 V822 L164 718 Z"/>
    <path d="M546 306 L860 202 V718 L546 822 Z"/>
  </g>
  <path d="M312 590 L712 392"
        fill="none"
        stroke="#FFFFFF"
        stroke-width="40"
        stroke-linecap="round"/>
  <circle cx="312" cy="590" r="57" fill="#FFFFFF"/>
  <circle cx="712" cy="392" r="54" fill="#FF7A2F"/>
</svg>
```

**Gestalterische Entscheidung:** Die beiden Seiten sind gleichwertig. Keine steht über der anderen. Das passt zum ehrlichen Vergleich zwischen astrologischer Deutung und eigenem Erleben.

**Auf 60 px:** Verbindung 2,34 px, weißer Buchfalz 2,81 px, Punkte 6,33–6,68 px.

**Risiko:** Das Buch ist ein sehr bekanntes Piktogramm. Es vermittelt die Produktkategorie, ist aber weniger markenfähig als ein eigenständiges Zeichen.

---

## 2. Blindbewertung aller sechs Symbole

### Bewertungsgrundlage

**Einschränkung zur Blindbewertung:** Eine echte Blindbewertung ist hier nicht möglich. Ich kenne die drei eingereichten SVGs bereits aus dem Auftrag und weiß, welche Entwürfe ich selbst erstellt habe. Ich kann die Herkunft bei der Bewertung bewusst ausklammern, aber keine tatsächliche Verblindung behaupten. Deshalb verwende ich zunächst neutrale Kennbuchstaben und ein einheitliches Bewertungsraster.

| Kennzeichnung | Belastbarkeit |
|---|---|
| **Sicher** | SVG-Geometrie, Farben, rechnerische Strichstärken und Größenverhältnisse. |
| **Aus dem Gedächtnis** | Visuelle Positionierung von Co–Star, Nebula, CHANI und verbreiteten App-Symbolen. Kein aktueller Store-Abgleich. |
| **Einschätzung** | Wahrnehmung, Wiedererkennbarkeit, Eigenständigkeit, Markenpassung und sämtliche Punktbewertungen. |

Die SVGs beurteile ich anhand ihrer Geometrie und der rechnerischen Verkleinerung auf 60 px. Es liegt kein tatsächlich gerenderter Gerätetest vor.

### 2.1 Bewertungsmaßstab

Alle fünf Kriterien sind wie verlangt gleich gewichtet.

| Kriterium | 5 Punkte | 3 Punkte | 1 Punkt |
|---|---|---|---|
| **Erkennbar auf 60 px** | Sofort lesbare Form, alle wesentlichen Elemente bleiben erhalten | Lesbar, einzelne Details gehen verloren | Form zerfällt |
| **Name und Markenidee** | Verkörpert Aspekta unmittelbar | Passt allgemein zur Kategorie | Vermittelt das falsche Produkt |
| **Eigenständig** | Ungewöhnliches, merkfähiges Markenzeichen | Bekanntes Motiv mit eigener Ausführung | Austauschbar oder stark verwechslungsgefährdet |
| **Kein KI-Look** | Präzise, begründete, reduzierte Gestaltung | Teilweise beliebige Dekoration | Typische Effekt- und Symbolhäufung |
| **Hell und dunkel nutzbar** | Hoher Kontrast, problemlos auf beiden Umgebungen einsetzbar | Funktioniert mit sichtbaren Einschränkungen | Wesentliche Elemente verschwinden |

Mit „hell und dunkel“ bewerte ich die vorhandenen, deckenden Symbole auf unterschiedlichen Home-Screen-Hintergründen sowie ihre grundsätzliche Adaptierbarkeit. Keines der SVGs enthält bereits eine gesonderte Dunkelvariante.

### 2.2 Bewertungsmatrix

**Alle Punktwerte sind gestalterische Einschätzungen, keine gemessenen Nutzerdaten.**

| Symbol | 60 px | Marke | Eigenständig | Kein KI-Look | Hell/dunkel | Summe /25 | Rang |
|---|---:|---:|---:|---:|---:|---:|---:|
| A | 5 | 3 | 2 | 5 | 4 | **19** | 5 |
| B | 4 | 4 | 3 | 5 | 5 | **21** | 4 |
| C | 5 | 5 | 4 | 5 | 4 | **23** | **1** |
| D | 3 | 4 | 3 | 4 | 3 | **17** | 6 |
| E | 5 | 5 | 2 | 5 | 5 | **22** | **2** |
| F | 4 | 5 | 4 | 5 | 4 | **22** | **3** |

Bei Punktgleichheit entscheide ich zugunsten der Erkennbarkeit auf 60 px. Das ist die primäre Aufgabe eines App-Symbols.

### 2.3 Auflösung und Einzelkritik

| Symbol | Entwurf | Herkunft | Punkte |
|---|---|---|---:|
| A | Winkel – `aspekt-winkel.svg` | Beigefügt | 19 |
| B | Doppelseite | Eigener Entwurf 3 | 21 |
| C | Kreissehne | Eigener Entwurf 1 | 23 |
| D | Linie – `aspekt-linie.svg` | Beigefügt | 17 |
| E | Aspekt-A – `aspekt-a.svg` | Beigefügt | 22 |
| F | Tagesfenster | Eigener Entwurf 2 | 22 |

#### A – Winkel · 19/25

**Stärken:**
- Saubere, unmittelbar verständliche Geometrie.
- Gute Strichstärke und klare Flächenverteilung.
- Der Begriff „Aspekt“ lässt sich über das Winkelmotiv tatsächlich erklären.

**Schwächen:**
- Sieht eher nach Geometrieunterricht, Winkelmesser oder technischer Lern-App aus.
- Der Gradbogen ist ein etabliertes mathematisches Piktogramm, kein eigenes Markenzeichen.
- Der konkrete Winkel beträgt ungefähr 54,1°. Er nutzt weder einen der besonders geläufigen astrologischen Hauptaspekte noch eine erkennbare produktspezifische Begründung.

**Urteil:** Ein gutes Funktionssymbol für die Detailansicht eines Aspekts. Kein besonders gutes App-Symbol für Aspekta.

#### B – Doppelseite · 21/25

**Stärken:**
- Das Tagebuch ist sofort erkennbar.
- Gute Kontraste, insbesondere der orange Punkt auf Mitternachtsblau.
- Die beiden Seiten vermitteln die Gegenüberstellung zweier Perspektiven.

**Schwächen:**
- Das Buch dominiert die astrologische Bedeutung.
- Verwechslungsgefahr mit Lese-, Lern-, Bibel- und Dokumentations-Apps.
- Verbindungslinie und Buchfalz kreuzen sich weiß auf weiß. Das ist bei kleiner Darstellung weniger elegant als in der konzeptionellen Beschreibung.

**Urteil:** Produktverständlich, aber keine ausreichend unverwechselbare Marke. Ich würde meinen eigenen Entwurf hier nicht weiterverfolgen.

#### C – Kreissehne · 23/25

**Stärken:**
- Eigenständige Silhouette mit nur zwei Punkten und zwei geometrischen Verbindungen.
- Der astrologische Bezug ist konstruktiv enthalten: Die Punkte liegen tatsächlich 120° auseinander.
- Der Kreis vermittelt Himmel und Zyklus, die Gerade vermittelt den Aspekt.
- Kann als kleines Zeichen wiederholt innerhalb der App eingesetzt werden, ohne dass man dafür ein vollständiges Horoskoprad benötigt.
- Hält die helle, nüchterne Markenrichtung ein.

**Schwächen:**
- Das Tagebuch ist nicht unmittelbar ablesbar.
- Ohne Produktkontext ist eine Interpretation als Messinstrument oder abstraktes Diagramm möglich.
- Der orange Punkt auf Weiß besitzt weniger Kontrast als auf Mitternachtsblau.

**Urteil:** Der stärkste Kandidat für eine langfristige Wort-Bild-Marke. Seine Bedeutung entsteht aus der Geometrie, nicht aus hinzugefügter Dekoration.

#### D – Linie · 17/25

**Stärken:**
- Sehr gute Grundidee: zwei Körper, eine Beziehung, ein angedeuteter Himmel.
- Farblich und atmosphärisch nah am Auftrag.
- Keine astrologischen Klischees.

**Schwächen:**
- Der Bogen ist bei 60 px nur **1,29 px breit und zu 35 % deckend**. Das ist kein belastbares Hauptelement eines App-Symbols.
- Er trifft den linken Planeten nahezu exakt und verläuft zunächst beinahe parallel zur Verbindungslinie. Bei Verkleinerung droht eine optisch unsaubere Verdickung.
- Die beiden Punkte haben auf 60 px jeweils 9,14 px Durchmesser. Sie wirken gegenüber dem schwachen Bogen unverhältnismäßig dominant.
- Ohne Bogen bleiben zwei verbundene Punkte. Das ist als Marke zu wenig.

**Urteil:** Der Entwurf ist in der großen Darstellung wahrscheinlich gefälliger als in seiner tatsächlichen Anwendung. Genau darin liegt sein Problem.

#### E – Aspekt-A · 22/25

**Stärken:**
- Hervorragende Lesbarkeit.
- Direkter Bezug zum Anfangsbuchstaben von Aspekta.
- Sehr guter Hell-Dunkel-Kontrast.
- Das orangefarbene obere Element funktioniert als eindeutiger Blickfang.
- Gute Verbindung zwischen Monogramm und Linien-Punkte-Bildwelt.

**Schwächen:**
- **Erinnert deutlich an das Konstruktionsprinzip des Apple-App-Store-Symbols:** ein helles, aus einzelnen Strichen aufgebautes A auf blauem Grund. Die Ausführung ist nicht identisch, die visuelle Nachbarschaft aber unnötig.
- Allgemeine Ähnlichkeit mit Netzwerk-, Entwickler-, Bildungs- und Technologie-Apps.
- Der Kommentar im SVG behauptet „Dreieck = Trigon“. Das stimmt geometrisch nicht. Die drei Planetenpunkte bilden kein gleichseitiges Dreieck, und die untere Verbindung zwischen den beiden Planeten fehlt vollständig.
- Das dunkle Grundfeld macht Mitternachtsblau zur dominierenden Farbe statt zum Akzent. Das kann als bewusste Ausnahme funktionieren, folgt aber nicht der hellen Markenwelt.

**Urteil:** Der stärkste beigefügte Kandidat. Sehr gutes Monogramm, aber deutlich weniger eigenständig, als seine saubere Ausführung zunächst vermuten lässt.

#### F – Tagesfenster · 22/25

**Stärken:**
- Die Verbindung von fotografischem Ausschnitt und astrologischer Geometrie ist produktspezifisch.
- Der Winkel beträgt annähernd 120°.
- Passt zur Besonderheit „ein Foto pro Tag“.
- Kein typisches Horoskopzeichen.

**Schwächen:**
- Die zwei Rahmenecken konkurrieren mit dem eigentlichen Zeichen.
- Erhöhte Verwechslungsgefahr mit Scanner-, Bilderkennungs- oder Foto-Apps.
- Auf 60 px muss das Auge mehrere getrennte Formen zusammensetzen.
- Benötigt mehr Erklärung als die Kreissehne.

**Urteil:** Die interessanteste Alternative, wenn das tägliche Foto tatsächlich ein zentraler Bestandteil der Nutzung ist. Ansonsten gewichtet das Symbol die Nebenfunktion zu hoch.

### 2.4 Technische Kontrolle auf 60 px

**Sicher, aus den SVG-Werten berechnet.** Skalierungsfaktor: 60/1024 ≈ 0,05859.

| Symbol | Dünnste relevante Linie | Durchmesser orangefarbener Punkt | Technisches Risiko |
|---|---:|---:|---|
| Kreissehne | 2,34 px | 6,56 px | Gering |
| Aspekt-A | 2,11 px | 7,73 px | Gering |
| Tagesfenster | 2,58 px | 6,33 px | Mehrere getrennte Elemente |
| Doppelseite | 2,34 px | 6,33 px | Kreuzung von Linie und Buchfalz |
| Winkel | 2,34 px | 8,20 px | Gering |
| Linie | **1,29 px bei 35 % Deckkraft** | 9,14 px | **Hoch** |

Ein weiterer konkreter Punkt: Das gewählte Sonnenorange ist auf den beiden Markenuntergründen unterschiedlich wirksam.

| Farbkombination | Kontrastverhältnis, rechnerisch gerundet |
|---|---:|
| Mitternachtsblau auf Weiß | 14,7 : 1 |
| Sonnenorange auf Mitternachtsblau | 5,6 : 1 |
| Sonnenorange auf Weiß | 2,6 : 1 |
| Sonnenorange auf `#F6F7F9` | 2,4 : 1 |

Das sind rechnerische Kontrastwerte, keine behaupteten App-Store-Mindestanforderungen.

**Konsequenz:** Orange sollte auf hellem Grund einen Akzent setzen, aber niemals allein für die Erkennbarkeit des Zeichens verantwortlich sein. Das ist bei der Kreissehne erfüllt: Auch ohne die Farbe bleibt ihre Silhouette bestehen.

### 2.5 Platz 1–3 und Entscheidung

| Platz | Symbol | Punkte | Entscheidender Vorteil | Entscheidender Nachteil |
|---|---|---:|---|---|
| **1** | **Kreissehne** | **23/25** | Eigene Silhouette mit tatsächlich konstruiertem astrologischem Bezug | Tagebuch nicht unmittelbar sichtbar |
| **2** | **Aspekt-A** | **22/25** | Beste unmittelbare Verbindung von Name und Lesbarkeit | Nähe zum App-Store-A und generischen Technikmarken |
| **3** | **Tagesfenster** | **22/25** | Eigenständige Verbindung von Aspekt und täglichem Foto | Gefahr der Interpretation als Scanner-App |

Der Abstand von einem Punkt ist kein belastbarer Beweis für Überlegenheit. Die Entscheidung zugunsten der Kreissehne beruht vor allem auf der strategischen Markenperspektive.

### 2.6 Verbesserung des Siegers – produktionsnaher Entwurf

Ich würde die Kreissehne noch leicht kräftigen und den orangefarbenen Punkt geringfügig verkleinern. Damit tritt die geometrische Form stärker hervor und Orange bleibt tatsächlich ein kleiner Akzent.

**Helle Standardfassung:**

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#FFFFFF"/>
  <path d="M678 224.48 A332 332 0 1 1 180 512"
        fill="none"
        stroke="#1B2550"
        stroke-width="44"
        stroke-linecap="round"/>
  <path d="M180 512 L678 224.48"
        fill="none"
        stroke="#1B2550"
        stroke-width="52"
        stroke-linecap="round"/>
  <circle cx="180" cy="512" r="62" fill="#1B2550"/>
  <circle cx="678" cy="224.48" r="52" fill="#FF7A2F"/>
</svg>
```

**Dunkle Variante mit identischer Geometrie:**

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#1B2550"/>
  <path d="M678 224.48 A332 332 0 1 1 180 512"
        fill="none"
        stroke="#FFFFFF"
        stroke-width="44"
        stroke-linecap="round"/>
  <path d="M180 512 L678 224.48"
        fill="none"
        stroke="#FFFFFF"
        stroke-width="52"
        stroke-linecap="round"/>
  <circle cx="180" cy="512" r="62" fill="#FFFFFF"/>
  <circle cx="678" cy="224.48" r="52" fill="#FF7A2F"/>
</svg>
```

**Meine Empfehlung: Die verbesserte Kreissehne als Hauptkandidaten festlegen, das beigefügte Aspekt-A als Gegenkandidaten behalten.** Beide vor der endgültigen Festlegung tatsächlich auf 60, 40 und 29 px rendern und ohne Namen zwischen fremden App-Symbolen betrachten lassen.

Ich würde insbesondere nicht versuchen, die Kreissehne jetzt noch um ein A, eine Buchseite, einen Fotora hmen oder weitere Planeten zu ergänzen. Das wäre die bequeme Lösung, um intern jede Produkteigenschaft abzuhaken – und gestalterisch ein Rückschritt.

**Der Name „Aspekta – Astro-Tagebuch“ erklärt das Produkt. Das Symbol muss es wiedererkennbar machen.**
