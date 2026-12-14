# Gegenlesen: frage-symbol-rondaro-1

Stand: 2026-12-14 22:40 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/symbol-rondaro-auftrag.md · geschätzte Kosten: 0.39 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Eigene Symbol-Ideen

**Mein gestalterischer Ansatz:** Rondaro sollte weder wie eine Fahrzeugdatenbank noch wie eine Werkstatt-App aussehen. Das unterscheidende Produktmerkmal ist der geführte Rundgang ums eigene Kaufobjekt. Genau daraus würde ich das Markenzeichen entwickeln.

Die Schwierigkeit: Ein Auto, eine Kamera, zwölf Stationen und ein Prüfbericht zusammen ergeben kein gutes App-Symbol. Mindestens zwei dieser Informationen müssen entfallen.

**Kennzeichnung der Aussagen:**

- **[S] Sicher:** Vorgaben aus dem Auftrag, geometrische Eigenschaften der SVGs, rechnerische Werte.
- **[G] Gedächtniswissen:** Bekannte Markenauftritte und Apple-Designkonventionen, nicht aktuell nachgeschlagen.
- **[E] Einschätzung:** Gestalterisches Urteil, erwartete Erkennbarkeit und Differenzierung. Keine empirischen Nutzertests.

Alle drei SVGs verwenden ausschließlich Weiß und das verbindliche Mint `#00A88E`. Sie sind eigenständig, ohne externe Abhängigkeiten, Schriften, Schatten, Verläufe oder Transparenz im Hintergrund.

**Bewusste Abweichung von „feine Linien“:** Im App-Symbol verwende ich kräftigere Linien als innerhalb der App. Eine 16 px starke Linie im 1024er-Original ist bei 60 px nicht einmal einen Pixel breit. Das wäre keine Eleganz, sondern ein Darstellungsproblem.

### 1.1 Idee A – „Das Auto ist die Strecke“

**Beschreibung**

Draufsicht eines Autos, dessen äußere Kontur gleichzeitig der Rundgang ist. Die Linie läuft fast vollständig um das Fahrzeug herum. Am Heck bleibt eine kleine Öffnung, in der ein einzelner Mint-Punkt die Start- beziehungsweise Endstation markiert.

Zwei vereinfachte Glasflächen und Außenspiegel machen die Draufsicht lesbar. Keine Räder, Türgriffe, Scheinwerfer oder sonstigen technischen Details.

**Warum eigenständig?**

- Fahrzeug und Rundgang werden zu **einer einzigen Form**, statt zwei Symbole übereinanderzulegen.
- Die Unterbrechung mit dem Punkt ist das wiederkehrende Markendetail.
- Die Form lässt sich später im Stationsfortschritt, beim Laden der Auswertung und beim Abschluss des Rundgangs wiederverwenden.
- Der Punkt ist weder Häkchen noch Warnsignal. Er steht für den eigenen Standort im Prüfprozess.

Das ist für mich die naheliegendste visuelle Übersetzung von „Ein Rundgang. Ein Prüfbericht.“

**Risiko [E]:** Die abstrahierte Draufsicht könnte zunächst als anderes längliches Objekt gelesen werden. Deshalb sind die Außenspiegel und die unterschiedlich geformten Scheiben wichtig.

**SVG – `rondaro-a-strecke.svg`**

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     width="1024" height="1024"
     viewBox="0 0 1024 1024">

  <rect width="1024" height="1024" fill="#FFFFFF"/>

  <!-- Fahrzeugkontur und Rundgang in einer Linie -->
  <path
    d="M 384 886
       C 306 880 266 834 266 752
       L 266 390
       C 266 294 277 220 326 174
       C 370 133 429 122 512 122
       C 595 122 654 133 698 174
       C 747 220 758 294 758 390
       L 758 752
       C 758 834 718 880 640 886"
    fill="none"
    stroke="#00A88E"
    stroke-width="60"
    stroke-linecap="round"
    stroke-linejoin="round"/>

  <!-- Außenspiegel -->
  <path
    d="M 266 374 L 186 410
       M 758 374 L 838 410"
    fill="none"
    stroke="#00A88E"
    stroke-width="58"
    stroke-linecap="round"/>

  <!-- Frontscheibe -->
  <path
    d="M 355 344
       Q 512 276 669 344
       Q 687 352 681 375
       L 654 458
       Q 648 478 627 473
       Q 512 447 397 473
       Q 376 478 370 458
       L 343 375
       Q 337 352 355 344 Z"
    fill="#00A88E"/>

  <!-- Heckscheibe -->
  <path
    d="M 389 651
       Q 512 671 635 651
       Q 655 648 661 668
       L 676 724
       Q 681 744 661 752
       Q 512 798 363 752
       Q 343 744 348 724
       L 363 668
       Q 369 648 389 651 Z"
    fill="#00A88E"/>

  <!-- Start- und Endstation -->
  <circle cx="512" cy="888" r="46" fill="#00A88E"/>

</svg>
```

---

### 1.2 Idee B – „Sucherfront“

**Beschreibung**

Eine reduzierte Fahrzeugfront innerhalb eines angedeuteten fotografischen Suchers. Die beiden oberen Ecken gehören zum Sucher. Die beiden unteren Ecken werden gleichzeitig von der Fahrzeugfront gebildet.

Der Nutzer sieht gewissermaßen bereits den ersten Arbeitsschritt: das Auto ins Bild nehmen.

**Warum eigenständig?**

- Zwei Bildideen werden geometrisch miteinander verschmolzen, statt ein Kamerasymbol neben ein Auto zu setzen.
- Die offenen Ecken geben dem Symbol Luft.
- Die Frontansicht ist unmittelbar automobil, ohne die verbotene generische Seitenansicht.
- Die Sucherecken können unmittelbar als Gestaltungselement in der geführten Kameraansicht wiederkehren.

**Risiko [E]:** Das Symbol erklärt die Fotoaufnahme hervorragend, den vollständigen Rundgang aber kaum. Es könnte auch eine App zur Fahrzeugerkennung, Kennzeichenerkennung oder automatischen Schadenerfassung sein.

Das ist der funktional verständlichste, aber nicht unbedingt der markenstärkste Entwurf.

**SVG – `rondaro-b-sucherfront.svg`**

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     width="1024" height="1024"
     viewBox="0 0 1024 1024">

  <rect width="1024" height="1024" fill="#FFFFFF"/>

  <g fill="none"
     stroke="#00A88E"
     stroke-width="60"
     stroke-linecap="round"
     stroke-linejoin="round">

    <!-- Obere Sucherecken -->
    <path
      d="M 148 344
         L 148 252
         Q 148 156 244 156
         L 336 156

         M 688 156
         L 780 156
         Q 876 156 876 252
         L 876 344"/>

    <!-- Dach und Windschutzscheibe -->
    <path
      d="M 226 520
         L 296 369
         Q 310 337 346 333
         Q 512 315 678 333
         Q 714 337 728 369
         L 798 520"/>

    <!-- Fahrzeugfront zugleich untere Sucherecken -->
    <path
      d="M 336 868
         L 244 868
         Q 148 868 148 772
         L 148 624
         Q 148 520 252 520
         L 772 520
         Q 876 520 876 624
         L 876 772
         Q 876 868 780 868
         L 688 868"/>

    <!-- Reduzierte Scheinwerfer -->
    <path
      d="M 274 658 L 384 682
         M 640 682 L 750 658"/>

  </g>
</svg>
```

---

### 1.3 Idee C – „Rundsucher“

**Beschreibung**

Ein abstraktes Markenzeichen ohne abgebildetes Auto. Vier geometrisch identische Segmente bilden außen einen Kreis und innen einen quadratischen Kamerasucher mit abgerundeten Ecken. In seiner Mitte steht der Stationspunkt.

Außen Rundgang, innen Fotoaufnahme.

Die vier Segmente stehen sinngemäß für die vier Fahrzeugseiten, nicht für die Anzahl der Stationen.

**Warum eigenständig?**

- Die Kombination aus kreisförmiger Außen- und quadratischer Innenkontur ergibt eine prägnante Silhouette.
- Das Zeichen funktioniert ohne sprachliche oder fahrzeugtechnische Details.
- Es könnte langfristig als eigenständiges Rondaro-Logo neben der Wortmarke stehen.
- Es ist nicht davon abhängig, ob ein zukünftiger Rundgang zwölf, zehn oder sechzehn Stationen umfasst.

**Risiko [E]:** Das Zeichen kann ebenso gut als Scanner, Fokusfunktion, Rettungsring oder abstraktes Techniklogo verstanden werden. Ohne bekannte Wortmarke fehlt der Hinweis auf Autos.

Für eine etablierte Marke interessanter als für den Marktstart einer unbekannten Gebrauchtwagen-App.

**SVG – `rondaro-c-rundsucher.svg`**

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     width="1024" height="1024"
     viewBox="0 0 1024 1024">

  <rect width="1024" height="1024" fill="#FFFFFF"/>

  <defs>
    <path id="segment"
      d="M 560 145
         A 370 370 0 0 1 879 464
         L 778 464
         L 778 376
         Q 778 246 648 246
         L 560 246 Z"
      fill="#00A88E"
      stroke="#00A88E"
      stroke-width="26"
      stroke-linejoin="round"/>
  </defs>

  <!-- Vier identische Rundsuchersegmente -->
  <use href="#segment"/>
  <use href="#segment" transform="rotate(90 512 512)"/>
  <use href="#segment" transform="rotate(180 512 512)"/>
  <use href="#segment" transform="rotate(270 512 512)"/>

  <!-- Stationspunkt -->
  <circle cx="512" cy="512" r="84" fill="#00A88E"/>

</svg>
```

## 2. Prüfung je Idee

### 2.1 Erkennbarkeit bei 60 px

**[S] Rechnerischer Maßstab:** 60 ÷ 1024 = 0,05859.

| Element im Original | Bei 60 px |
|---|---:|
| 16 px Linie | 0,94 px |
| 24 px Linie | 1,41 px |
| 40 px Linie | 2,34 px |
| 58 px Linie | 3,40 px |
| 60 px Linie | 3,52 px |
| 92 px Punktdurchmesser | 5,39 px |
| 168 px Punktdurchmesser | 9,84 px |

Die Bewertung beruht auf der SVG-Geometrie und gestalterischer Einschätzung. Ich habe die Dateien hier nicht tatsächlich gerastert und auf einem iPhone betrachtet. Das ist eine konstruktive Vorprüfung, kein vorgetäuschter Sichttest.

| Prüfung | A – Strecke | B – Sucherfront | C – Rundsucher |
|---|---|---|---|
| Hauptform bei 60 px [E] | Sehr gut | Sehr gut | Ausgezeichnet |
| Fahrzeug erkennbar [E] | Gut | Sehr gut | Nein, absichtlich |
| Detailverlust [E] | Gering | Gering | Sehr gering |
| Rundgang als Idee [E] | Gut | Schwach | Mittel |
| Fotoaufnahme als Idee [E] | Schwach | Sehr gut | Gut |
| Verwechslungsgefahr [E] | Draufsicht eventuell unklar | Fahrzeugscanner | Fokus-/Technik-App |
| Gesamturteil 60 px | **4/5** | **5/5** | **5/5** |

**Wichtige Unterscheidung:** Eine bei 60 px perfekt erkennbare geometrische Form ist nicht automatisch ein bei 60 px verständliches Produktsymbol. C gewinnt geometrisch, nicht semantisch.

Bei A würde ich insbesondere kontrollieren, ob der einzelne Punkt bei kleiner Darstellung noch als eigene Station oder bereits als Teil eines unterbrochenen Stoßfängers gelesen wird.

### 2.2 Graustufen und Farbkontrast

**[S]** Mint `#00A88E` hat gegenüber Weiß einen rechnerischen Kontrast von ungefähr **2,98 : 1** nach der üblichen relativen sRGB-Luminanzberechnung.

Das ist eine brauchbare, aber keine besonders kontrastreiche Kombination.

| Prüfung | A – Strecke | B – Sucherfront | C – Rundsucher |
|---|---|---|---|
| Funktioniert ohne Farbinformation? | Ja | Ja | Ja |
| Abhängigkeit von Farbcodierung | Keine | Keine | Keine |
| Robustheit bei schwachem Kontrast [E] | Gut | Gut | Sehr gut |
| Gefahr verschwindender Details [E] | Gering | Gering | Sehr gering |
| Graustufenbewertung [E] | **4/5** | **4/5** | **5/5** |

**Mein Einwand gegen den Grundstil:** Das verbindliche Mint ist für kräftige Flächen und Linien gut einsetzbar. Für ausgesprochen feine Konturen auf Weiß ist es zu hell.

Ich würde deshalb nicht eigenmächtig die Markenfarbe ändern, sondern die Strichstärke an das jeweilige Medium anpassen.

Die Kontrastberechnung ist hier eine Orientierungshilfe, keine Behauptung über eine verbindliche Mindestkontrastregel für App-Symbole.

### 2.3 Abstand zu carVertical, CARFAX, Kia und SEAT

**[G] Gedächtnisstand der Vergleichsmarken:**

- **carVertical:** Auffälliger, kontrastreicher, insbesondere mit Gelb und dunklen Elementen verbundener Markenauftritt.
- **CARFAX:** Markante typografische Blockgestaltung, häufig blau-weißer Kontext, bekannte Fuchsfigur.
- **Kia:** Stark geometrisierte, zusammenhängende, winklige Wortmarke.
- **SEAT:** Kompaktes, geometrisch eingeschnittenes S-Zeichen.

Ich habe die aktuellen App-Store-Symbole dieser Marken nicht live abgeglichen. Insbesondere bei carVertical würde ich vor Freigabe einen aktuellen visuellen Vergleich verlangen.

**Bewertung [E]: 5 = sehr großer gestalterischer Abstand, 1 = bedenkliche Nähe.**

| Vergleichsmarke | A – Strecke | B – Sucherfront | C – Rundsucher |
|---|---:|---:|---:|
| carVertical | 5 | 5 | 4 |
| CARFAX | 5 | 5 | 5 |
| Kia | 5 | 5 | 5 |
| SEAT | 5 | 5 | 4 |

| Idee | Begründung |
|---|---|
| **A** | Weiche, offene Fahrzeugkontur mit Einzelpunkt. Keine Buchstabenkonstruktion, keine diagonalen Einschnitte, kein Herstelleremblem. |
| **B** | Fotografischer Sucher mit Fahrzeugfront. Große Distanz zu den genannten Marken; eher Nähe zu anderen Fahrzeugscanner-Apps. |
| **C** | Keine konkrete Ähnlichkeit zu den genannten Zeichen erkennbar. Die kompakte, segmentierte Geometrie liegt aber allgemein näher an abstrakten Hersteller- und Techniklogos. |

**Der größere Wettbewerbsfehler wäre, nur diese vier Marken zu prüfen.**

Für Rondaro ist die wahrscheinliche visuelle Verwechslungsgefahr mit folgenden App-Kategorien relevanter:

- Fahrzeugschaden-Dokumentation
- KI-Fahrzeugbewertung
- Mietwagen-Übergabeprotokolle
- VIN- und Kennzeichenscanner
- Fahrzeugdiagnose und OBD
- 360°-Fahrzeugfotografie

Ein ausreichender Abstand zu Kia und SEAT ist leicht erreichbar. Ein eigenständiger Auftritt zwischen zwanzig anderen Apps mit Auto, Scanrahmen und Kamera ist die eigentliche Aufgabe.

Die Bewertung ist keine markenrechtliche Freigabe.

### 2.4 Apple-spezifische Prüfung

**[G]** Nach meinem Kenntnisstand der Apple-Designkonventionen:

| Kriterium | Urteil |
|---|---|
| Quadratische Ausgangsfläche | Alle drei erfüllt |
| 1024 × 1024 als Mastergröße | Alle drei erfüllt |
| Keine selbst gezeichneten äußeren iOS-Rundungen | Alle drei erfüllt |
| Keine Schrift oder sprachabhängigen Elemente | Alle drei erfüllt |
| Erkennbare zentrale Silhouette | Alle drei erfüllt |
| Ausreichender Abstand zum äußeren Rand | Bei allen drei konstruktiv vorgesehen |
| Dunkle und eingefärbte Darstellung | Noch separat prüfen |
| Aktuelle Icon-Composer-/Liquid-Glass-Darstellung | Noch separat prüfen |

Die SVGs sind **Gestaltungs-Master**, keine Behauptung, dass eine einzelne SVG-Datei bereits das vollständige, einreichungsfertige iOS-App-Icon-Asset darstellt.

Effekte wie Glasreflexe, Schatten, Glanz und äußere Rundungen würde ich nicht fest in das Markenzeichen zeichnen. Die systemseitige Darstellung soll nicht mit selbst eingebauten Effekten konkurrieren.

## 3. Bewertung der Claude-Idee

> Draufsicht eines Autos als feine Mint-Kontur, umlaufend ein Kreis aus zwölf Punkten, einer gefüllt, auf Weiß.

### Gesamturteil: **3/5 in der vorgeschlagenen Ausführung, 4/5 als konzeptionelle Grundlage.**

Die Idee ist inhaltlich sehr passend. Aber sie ist noch kein ausgereiftes App-Symbol.

| Kriterium | Bewertung [E] | Begründung |
|---|---:|---|
| Bezug zum Namen Rondaro | 5/5 | Die Kreisform unterstützt den Namen unmittelbar. |
| Bezug zum Produkt | 5/5 | Auto, Rundgang und Stationen sind enthalten. |
| Bezug zur Markenidee | 5/5 | Der Rundgang wird konkret visualisiert. |
| Eigenständigkeit | 3/5 | Auto innerhalb eines Punktkreises ist eine relativ naheliegende Kombination. |
| Erkennbarkeit bei 60 px | 3/5 | Zwei konkurrierende Detailebenen. |
| Graustufen | 3/5 | Insbesondere die ungefüllten Punkte können an Klarheit verlieren. |
| Visuelle Leichtigkeit | 4/5 | In großer Darstellung voraussichtlich elegant. |
| Wiedererkennbarkeit der Silhouette | 3/5 | Von außen zunächst ein Kreis aus Punkten. |
| Langfristige Flexibilität | 3/5 | Die Zahl zwölf bindet das Logo an einen konkreten Produktstand. |
| Abstand zu den vier Vergleichsmarken | 5/5 | Keine auffällige Nähe zu erwarten. |

### Was Claude richtig sieht

Die Kombination aus Auto und umlaufenden Stationen ist keine beliebige Dekoration. Sie entsteht unmittelbar aus dem Produkt.

Das ist grundsätzlich besser als ein abstraktes KI-Zeichen, ein Fahrzeug mit Prüf-Häkchen oder die hundertste Auto-Lupe.

Auch die Kreisform passt zu Rondaro. Diesen Zusammenhang würde ich unbedingt behalten.

### Wo ich Claude widerspreche

**1. Die zwölf Stationen sind für den Nutzer wichtig, für das Logo nicht.**

Ein Käufer soll beim Blick auf das Symbol nicht zählen müssen. Er soll sich an das Symbol erinnern.

Ob der Rundgang zwölf Stationen hat, gehört in die Produktdarstellung, den geführten Rundgang und gegebenenfalls den ersten App-Store-Screenshot.

Das App-Symbol muss diese Zahl nicht beweisen.

**2. Feine ungefüllte Punkte sind technisch problematisch.**

Ein konkretes Rechenbeispiel, keine Annahme über Claudes tatsächliche Zeichnung:

| Beispielgeometrie | 1024 px | 60 px |
|---|---:|---:|
| Außendurchmesser eines Punktes | 56 px | 3,28 px |
| Konturstärke eines Punktes | 12 px | 0,70 px |
| Innendurchmesser | 32 px | 1,88 px |
| Fahrzeugkontur | 20 px | 1,17 px |

Damit besteht die Darstellung überwiegend aus kleinen, antialiasierten Konturen.

Das kann in der großen Vorschau ausgesprochen sauber aussehen und auf dem Homescreen deutlich schwächer wirken.

Zwölf Punkte sind nicht grundsätzlich undarstellbar. **Zwölf kleine Hohlkreise plus eine feine Fahrzeugkontur sind die problematische Kombination.**

**3. Ein gefüllter von zwölf Punkten ist semantisch nicht eindeutig.**

Mögliche Lesarten [E]:

- Startstation
- Ein Zwölftel abgeschlossen
- Fortschrittsanzeige
- Ladevorgang
- Aktuelle Position
- Uhr oder Zifferblatt

Der Nutzer kennt beim ersten Kontakt das Rondaro-Stationsmodell noch nicht. Die vermeintlich eindeutige Bedeutung existiert vor allem für den Produktentwickler.

**4. Der Punktkreis kostet das Auto Darstellungsfläche.**

Außenabstand, Punktring, Zwischenraum und schließlich die Fahrzeugkontur konkurrieren um dieselben 60 Pixel.

Die Folge: Das Fahrzeug als wichtigster unmittelbarer Kategoriehinweis wird kleiner, damit ein Detail sichtbar werden kann, dessen Bedeutung der neue Nutzer noch gar nicht kennt.

Das ist die falsche Priorisierung.

**5. Ein App-Symbol sollte nicht der verkleinerte Fortschrittsbildschirm der App sein.**

Für die Benutzeroberfläche finde ich Claudes Idee dagegen ausgesprochen gut:

- Zwölf Stationen um eine Fahrzeugdraufsicht.
- Aktuelle Station hervorgehoben.
- Erledigte Stationen gefüllt.
- Fehlende Aufnahmen offen.
- Korall ausschließlich bei tatsächlichen Mängeln beziehungsweise entsprechend der verbindlichen Farbsemantik.

**Als Fortschrittskomponente: 5/5. Als unverändertes App-Symbol: 3/5.**

Diese Unterscheidung halte ich für entscheidend.

## 4. Empfehlung

### Sieger: Idee A – „Das Auto ist die Strecke“

Ich würde **A als verbindliche Gestaltungsrichtung auswählen** und die Claude-Idee für die Fortschrittsdarstellung innerhalb der App übernehmen.

### Gesamtvergleich

Alle Bewertungen sind gestalterische Einschätzungen [E], keine gemessenen Conversion-Werte.

| Kriterium | Gewicht | A – Strecke | B – Sucherfront | C – Rundsucher | Claude |
|---|---:|---:|---:|---:|---:|
| Eigenständigkeit | 25 % | 5 | 3 | 4 | 3 |
| Erkennbarkeit bei 60 px | 20 % | 4 | 5 | 5 | 3 |
| Produktverständlichkeit | 20 % | 4 | 5 | 2 | 4 |
| Passung zu Rondaro | 15 % | 5 | 3 | 4 | 5 |
| Graustufenrobustheit | 10 % | 4 | 4 | 5 | 3 |
| Visuelle Leichtigkeit | 10 % | 5 | 4 | 4 | 4 |
| **Gewichtetes Ergebnis** | **100 %** | **4,50** | **4,00** | **3,90** | **3,60** |

Die Gewichte sind meine Priorisierung für eine neue, noch unbekannte Verbrauchermarke. Die Dezimalstellen entstehen durch die Gewichtung und stellen keine entsprechende Messgenauigkeit dar.

### Warum A gewinnt

**1. Das Symbol enthält tatsächlich eine Markenidee.**

Bei B lautet die Aussage: „Fotografiere ein Auto.“

Bei C lautet sie: „Hier geht es um einen Scan.“

Bei A lautet sie: „Gehe einmal um dieses Auto.“

Nur die letzte Aussage trifft den Kern von Rondaro und grenzt das Produkt zugleich von einer reinen VIN-Abfrage oder Fahrzeugdatenbank ab.

**2. Das Markendetail ist wiederverwendbar.**

Die offene Linie mit dem einzelnen Stationspunkt liefert ein kleines, zusammenhängendes Gestaltungssystem:

| Anwendung | Umsetzung |
|---|---|
| App-Symbol | Fahrzeugkontur mit Stationspunkt |
| Geführter Rundgang | Zwölf tatsächliche Stationen um das Auto |
| Aufnahmefortschritt | Punkt bewegt sich zur nächsten Station |
| Auswertung | Reduzierte umlaufende Bewegung |
| Fertiger Prüfbericht | Ruhende, abgeschlossene Rundgangdarstellung |
| Wortmarke / Website | Reduzierte Kontur als eigenständiges Erkennungszeichen |

So entsteht Markenwiederholung ohne zusätzliche Dekoration.

**3. A ist nicht an die aktuelle Anzahl der Stationen gebunden.**

Falls Produktdaten später zeigen, dass zehn gute Fotos zu besseren Abschlussquoten führen als zwölf oder dass einzelne Fahrzeuge zusätzliche Aufnahmen benötigen, bleibt das Markenzeichen unverändert.

Eine Produktentscheidung sollte nicht unnötig zur Logoentscheidung werden.

**4. A passt zur gewünschten Leichtigkeit, ohne beliebig zu werden.**

Weiß, Mint, klare Geometrie und großzügiger Freiraum reichen aus. Kein Verlauf, kein zusätzliches KI-Zeichen, kein Korall, kein Badge.

### Was ich vor der endgültigen Freigabe verlangen würde

| Prüfung | Konkrete Durchführung |
|---|---|
| Größenprüfung | A und B tatsächlich mit 1024, 180, 120, 60, 40 und 32 px rendern. |
| Homescreen-Prüfung | Zwischen realen App-Symbolen auf hellem, dunklem und fotografischem Hintergrund betrachten. |
| Blindtest | Personen ohne Produktkenntnis zuerst ausschließlich das Symbol zeigen. |
| Verständnisfrage | „Was erkennst du?“ – keine Antwortmöglichkeiten vorgeben. |
| Kategoriefrage | „Wofür könnte diese App sein?“ |
| Wiedererkennung | Nach kurzer Ablenkung zwischen mehreren Fahrzeug-App-Symbolen wiederfinden lassen. |
| Wettbewerbsprüfung | Aktuelle App-Store-Ergebnisse aus den wichtigsten Zielmärkten nebeneinanderstellen. |
| Apple-Darstellung | Standard-, dunkle, eingefärbte und aktuelle systemseitige Icon-Darstellungen kontrollieren. |
| Feinschliff | Bei A insbesondere Spiegel, Scheiben, Öffnung und Stationspunkt optisch ausbalancieren. |

**Abbruchkriterium für A:** Wenn unvorbereitete Betrachter die Draufsicht regelmäßig nicht als Auto erkennen, würde ich nicht versuchen, die Symbolik schönzureden. Dann wird B zur besseren Ausgangsbasis.

Anschließend kann bei ausreichendem App-Store-Traffic die Wirkung unterschiedlicher Symbole über Apples Product Page Optimization geprüft werden [G]. Eine bessere Installationsrate würde ich keinem dieser Entwürfe ohne Messung unterstellen – und eine bessere Installationsrate wäre noch kein Beweis für eine bessere Abo-Conversion.

---

**Meine endgültige Entscheidung:**

- **App-Symbol:** A – Das Auto ist die Strecke.
- **Reservevariante:** B – Sucherfront.
- **In-App-Rundgang:** Claudes zwölf Stationen.
- **Nicht weiterverfolgen zum Marktstart:** C – zu abstrakt für eine unbekannte Marke.
- **Farbgebung:** Weiß und `#00A88E`, unverändert.
- **Gestaltungsprinzip:** So wenige Elemente wie möglich, so kräftige Linien wie für kleine Darstellungen nötig.

Der wichtigste Satz für den Designer lautet:

**Nicht ein Auto mit einem Rundgang darum zeichnen. Das Auto selbst soll der Rundgang sein.**
