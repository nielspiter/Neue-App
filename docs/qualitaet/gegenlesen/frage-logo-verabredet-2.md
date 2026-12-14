# Gegenlesen: frage-logo-verabredet-2

Stand: 2026-12-14 22:10 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/logo-verabredet-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-verabredet-soll.md docs/qualitaet/gegenlesen/eingabe/logo-verabredet/logo-verabredet-entwuerfe.png docs/qualitaet/gegenlesen/eingabe/logo-verabredet/logo-verabredet-start-A.png docs/qualitaet/gegenlesen/eingabe/logo-verabredet/logo-verabredet-start-B.png docs/qualitaet/gegenlesen/eingabe/logo-verabredet/logo-verabredet-start-C.png docs/qualitaet/gegenlesen/eingabe/logo-verabredet/logo-verabredet-start-D.png docs/qualitaet/gegenlesen/eingabe/logo-verabredet/logo-verabredet-start-E.png · geschätzte Kosten: 0.32 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

# 1. Eigene App-Symbole für PlanDuo

**Gestaltungsgrundsatz:** Das Symbol soll eine Marke sein, keine verkleinerte Illustration der App-Funktionen. Bindend ist der neue, leichte Stil. Den alten Programmheft-Stil verwerfe ich vollständig.

**Kennzeichnung:** Die SVG-Geometrien und Farben sind exakt definiert. Aussagen zu Wirkung, Wiedererkennbarkeit und Markenqualität sind gestalterische Einschätzungen, keine Ergebnisse einer Nutzerstudie.

## F – Gegenüber

**Idee:** Zwei Menschen sitzen sich an einem Tisch gegenüber. Der gemeinsame Plan steht buchstäblich zwischen ihnen. Ein abstrahiertes Zeichen für ein echtes Treffen.

**Hell**
```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#FFFFFF"/>
  <g fill="#16181D">
    <circle cx="244" cy="296" r="61"/>
    <circle cx="780" cy="296" r="61"/>
  </g>
  <g fill="none" stroke="#16181D" stroke-width="54"
     stroke-linecap="round" stroke-linejoin="round">
    <path d="M220 438 V521
             Q220 600 299 600
             H325 Q374 600 374 649 V756"/>
    <path d="M804 438 V521
             Q804 600 725 600
             H699 Q650 600 650 649 V756"/>
  </g>
  <g fill="none" stroke="#5B5CF0" stroke-width="56"
     stroke-linecap="round">
    <path d="M386 458 H638"/>
    <path d="M512 458 V756"/>
  </g>
</svg>
```

**Dunkel**
```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#0F1115"/>
  <g fill="#E9EBF2">
    <circle cx="244" cy="296" r="61"/>
    <circle cx="780" cy="296" r="61"/>
  </g>
  <g fill="none" stroke="#E9EBF2" stroke-width="52"
     stroke-linecap="round" stroke-linejoin="round">
    <path d="M220 438 V521
             Q220 600 299 600
             H325 Q374 600 374 649 V756"/>
    <path d="M804 438 V521
             Q804 600 725 600
             H699 Q650 600 650 649 V756"/>
  </g>
  <g fill="none" stroke="#8B8CFF" stroke-width="54"
     stroke-linecap="round">
    <path d="M386 458 H638"/>
    <path d="M512 458 V756"/>
  </g>
</svg>
```

**Stärke:** Zeigt das Produktversprechen statt der Dating-Kategorie. Funktioniert auch bei einem Namenswechsel.

**Risiko:** Kann als Restaurantbuchung, Vorstellungsgespräch oder Besprechung verstanden werden. Die Gestaltung muss bewusst abstrakt bleiben.

---

## G – Das gespiegelte pd

**Idee:** Ein eigens konstruiertes kleines p und ein um 180° gedrehtes Gegenstück bilden gemeinsam das Monogramm von PlanDuo. Zwei gleichwertige Formen, die sich gegenüberstehen.

**Hell**
```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#FFFFFF"/>
  <g fill="none" stroke-width="58"
     stroke-linecap="round" stroke-linejoin="round">
    <path stroke="#16181D"
          d="M218 794 V436
             Q218 382 272 382 H328
             C405 382 458 435 458 512
             C458 589 405 642 328 642 H218"/>
    <path stroke="#5B5CF0"
          transform="rotate(180 512 512)"
          d="M218 794 V436
             Q218 382 272 382 H328
             C405 382 458 435 458 512
             C458 589 405 642 328 642 H218"/>
  </g>
</svg>
```

**Dunkel**
```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#0F1115"/>
  <g fill="none" stroke-width="56"
     stroke-linecap="round" stroke-linejoin="round">
    <path stroke="#E9EBF2"
          d="M218 794 V436
             Q218 382 272 382 H328
             C405 382 458 435 458 512
             C458 589 405 642 328 642 H218"/>
    <path stroke="#8B8CFF"
          transform="rotate(180 512 512)"
          d="M218 794 V436
             Q218 382 272 382 H328
             C405 382 458 435 458 512
             C458 589 405 642 328 642 H218"/>
  </g>
</svg>
```

**Stärke:** Reduziert, typografisch, erwachsen. Eignet sich hervorragend für eine zusammenhängende Markenidentität aus App-Symbol und Wortmarke.

**Risiko:** Wenig Aussage über das tatsächliche Treffen. Monogramme allein sind noch keine unverwechselbare Marke.

---

## H – Die Zusage

**Idee:** Zwei Personen werden durch eine gemeinsame, weich gezeichnete Zusage verbunden. Das asymmetrische Zeichen vermittelt Bewegung vom Vorschlag zum vereinbarten Treffen.

**Hell**
```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#FFFFFF"/>
  <path d="M246 548
           L410 716
           Q458 766 501 710
           L778 357"
        fill="none" stroke="#16181D"
        stroke-width="64"
        stroke-linecap="round"
        stroke-linejoin="round"/>
  <circle cx="246" cy="405" r="64" fill="#5B5CF0"/>
  <circle cx="778" cy="214" r="64" fill="#2CC7A0"/>
</svg>
```

**Dunkel**
```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#0F1115"/>
  <path d="M246 548
           L410 716
           Q458 766 501 710
           L778 357"
        fill="none" stroke="#E9EBF2"
        stroke-width="62"
        stroke-linecap="round"
        stroke-linejoin="round"/>
  <circle cx="246" cy="405" r="64" fill="#8B8CFF"/>
  <circle cx="778" cy="214" r="64" fill="#2CC7A0"/>
</svg>
```

**Stärke:** Sehr einfache Silhouette, freundlich, dynamisch, auch ohne Schrift international verständlich.

**Risiko:** Die Zusage ist leichter zu erkennen als die zwei Personen. Verwechslungsgefahr mit Aufgaben-, Gewohnheits- und Produktivitäts-Apps.

### Empfehlung aus Teil 1

| Rang | Symbol | Urteil |
|---:|---|---|
| **1** | **F – Gegenüber** | Stärkste Verbindung zum eigentlichen Produktversprechen |
| 2 | G – Gespiegeltes pd | Stärkste typografische Markenlösung |
| 3 | H – Zusage | Leichteste, dynamischste Lösung, aber unspezifischer |

**Meine Empfehlung: F.** Die Besonderheit von PlanDuo ist nicht, dass zwei Menschen zusammenkommen wollen. Das verspricht jede Dating-App. Die Besonderheit ist, dass ein konkretes gemeinsames Treffen im Mittelpunkt steht. Genau das übersetzt F in ein Zeichen.

Ich würde bewusst **nicht alle drei Markenfarben in jedes Symbol zwingen**. Eine Akzentfarbe neben Tinte und Weiß wirkt hier souveräner.

---

# 2. Gemeinsame Blindbewertung A–H

**Methodische Einschränkung:** Eine echte Blindprüfung ist in dieser Unterhaltung nicht möglich, weil mir die Fremdentwürfe bereits mit dem Auftrag vorliegen und ich die Urheberschaft kenne. Ich bewerte alle acht nach demselben Raster, ohne Herkunftsbonus. Teil 1 bleibt unverändert.

**Sicher:** A–E liegen als abgebildete Größenvarianten und Startbildschirme vor. F–H liegen als SVG-Geometrien vor, nicht als separat gerenderte Startbildschirme.

**Einschätzung:** Sämtliche Punktzahlen, insbesondere die Kleinformatwirkung von F–H. Keine gemessenen Nutzerreaktionen.

### Bewertungsmaßstab

| Kürzel | Kriterium |
|---|---|
| A | Erkennbarkeit bei 60 px |
| B | Passung zu PlanDuo und Markenidee |
| C | Eigenständigkeit gegenüber Wettbewerb und Standarddesign |
| D | Gleichwertigkeit von Hell- und Dunkelfassung |
| E | Leichtigkeit, Modernität, gestalterische Qualität |

5 = hervorragend · 4 = gut · 3 = durchschnittlich · 2 = schwach · 1 = ungeeignet. Alle Kriterien gleich gewichtet.

## 2.1 Gesamtwertung

| Symbol | Motiv | A | B | C | D | E | Summe /25 | Rang |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| **F** | **Gegenüber** | 4 | 5 | 5 | 5 | 4 | **23** | **1** |
| **B** | **P mit zwei Punkten** | 5 | 5 | 3 | 5 | 4 | **22** | **2** |
| **G** | **Gespiegeltes pd** | 5 | 4 | 3 | 5 | 4 | **21** | **3** |
| H | Zusage | 4 | 3 | 4 | 5 | 4 | 20 | 4 |
| A | Verbindungsbogen | 4 | 3 | 4 | 5 | 3 | 19 | 5 |
| D | Kalender mit zwei Punkten | 5 | 4 | 2 | 5 | 3 | 19 | 5 |
| C | Zwei Kreise mit Uhr | 4 | 4 | 2 | 4 | 3 | 17 | 7 |
| E | Zwei Punkte übereinander | 5 | 2 | 2 | 5 | 3 | 17 | 7 |

## 2.2 Strenges Einzelurteil

| Symbol | Was funktioniert | Was dagegen spricht |
|---|---|---|
| **A** | Luftig, sympathische Kurve, ordentliche Farbverteilung. | Der dritte Punkt erzeugt semantischen Ballast. Wirkt wie Netzwerk, Vermittler, Eltern-Kind-Konstellation oder Diagramm. Warum drei Punkte bei Duo? |
| **B** | Sehr gute Fernwirkung. Das P trägt die Marke, die beiden Punkte erklären Duo. Ruhig und sauber. | P-Monogramme sind verbreitet. Die Punkte im Innenraum wirken etwas hineingesetzt statt konstruktiv integriert. |
| **C** | Die gemeinsame Zeit ist eine schlüssige Produktidee. | Zwei überlappende Kreise lesen sich unmittelbar als Ringe oder Venn-Diagramm. Verstößt gestalterisch gegen das Ring-Verbot. Die Uhr wird bei 29 px nebensächlich. |
| **D** | Verständlichste Darstellung von Planung und Termin. | Sieht aus wie eine Kalender-App. Zu viel Standard-Iconografie, zu wenig eigene Marke. Eher Navigationssymbol innerhalb der App. |
| **E** | Maximale Einfachheit, gute Sichtbarkeit der Farbpunkte. | Ein Doppelpunkt ist noch keine Markenidee. Das Motiv könnte ebenso für Meditation, Ampel, Statusanzeige oder eine Menüfunktion stehen. |
| **F** | Eigenständige Silhouette, echtes Treffen statt digitaler Interaktion, erwachsen. | Gefahr eines öffentlichen Hinweisschilds oder Restaurantpiktogramms. Anspruchsvollster Entwurf bei 29 px. |
| **G** | Sehr geschlossenes geometrisches System. Die zwei Buchstaben behandeln beide Seiten gleichwertig. | Die Bedeutung ergibt sich primär aus dem Namen. Wenig emotional und potenziell problematisch in einzelnen Sprachmärkten. |
| **H** | Lebendig, freundlich, unkompliziert. Die Asymmetrie schafft Wiedererkennung. | Der Haken dominiert die Personen. Könnte problemlos das Symbol einer Aufgaben-App sein. |

**Wichtiger Einwand zu C:** Selbst wenn die Kreise technisch keine Eheringe darstellen sollen, entscheidet der visuelle Eindruck. Ich würde C wegen der verbindlichen Vorgabe nicht weiterverfolgen.

## 2.3 Was die mitgelieferten Startbildschirme tatsächlich zeigen

Unter den fünf abgebildeten Fremdentwürfen gewinnt für mich eindeutig **B**.

| Entwurf | Wirkung auf dem Startbildschirm | Verhalten bei 29 px |
|---|---|---|
| A | Etwas klein und optisch zu fragil. | Die Bedeutung des oberen Punkts verliert sich. |
| **B** | **Stärkste, geschlossenste Silhouette. Wirkt am ehesten wie eine etablierte App.** | P bleibt klar, Farbpunkte werden sekundär. |
| C | Farbig und präsent, aber komplizierter als nötig. | Uhr und Überschneidungen konkurrieren. |
| D | Sehr schnell verständlich, aber funktional statt markant. | Kalender bleibt lesbar. |
| E | Auffällig durch Leere, jedoch austauschbar. | Formal stabil, inhaltlich weiterhin schwach. |

**Kritik am Versuchsaufbau:** Die neutralen Nachbarsymbole sind lediglich einfarbige Flächen. Dadurch bekommen alle weißen Symbole mit Zeichnung einen künstlichen Aufmerksamkeitsvorteil. Das ist ein brauchbarer Größenvergleich, aber kein belastbarer Wettbewerbstest.

Für Runde 2 würde ich alle Finalisten zwischen tatsächlichen App-Symbolen mit unterschiedlich komplexen Formen, weißen Hintergründen und kräftigen Markenfarben prüfen.

## 2.4 Gesamt-Platz 1–3 mit jeweils zwei Verbesserungen

### Platz 1 – F: Gegenüber · 23/25

| Nr. | Konkrete Verbesserung |
|---:|---|
| 1 | Beide Köpfe um jeweils 20–24 SVG-Einheiten zur Mitte verschieben. Die Personen wenden sich dadurch optisch stärker einander zu; weniger Behördenpiktogramm, mehr Begegnung. |
| 2 | Den mittleren Tischfuß um etwa 50 Einheiten kürzen und die Tischplatte leicht verbreitern. Dadurch entstehen weniger gleichlange vertikale Linien und eine klarere Hierarchie zwischen Tisch und Personen. |

**Entscheidendes Risiko:** Erst ein tatsächlicher Kleinformatvergleich kann bestätigen, dass die beiden Menschen noch als Menschen gelesen werden.

### Platz 2 – B: P mit zwei Punkten · 22/25

| Nr. | Konkrete Verbesserung |
|---:|---|
| 1 | Den P-Bauch um etwa 8–10 % verbreitern, ohne den Stamm zu verdicken. Das gibt den Punkten mehr freien Raum und dem Buchstaben einen individuelleren Charakter. |
| 2 | Die beiden Punkte minimal vergrößern und ihren Abstand so festlegen, dass bei 60 px ungefähr 2 px sichtbarer Zwischenraum bleiben. Die Punkte müssen als Paar und nicht als zweifarbiger Fleck wirken. |

**Mein Urteil:** B ist die risikoärmere Wahl. Sollte F im Kleinformat zu illustrativ wirken, würde ich ohne weitere Motivsuche B nehmen.

### Platz 3 – G: Gespiegeltes pd · 21/25

| Nr. | Konkrete Verbesserung |
|---:|---|
| 1 | Den Abstand zwischen beiden Buchstaben von derzeit 50 auf ungefähr 62 SVG-Einheiten erhöhen. Das reduziert das optische Zusammenlaufen bei 29 px. |
| 2 | Eine Variante mit stärker unterscheidbarem, großgeschriebenem D und einer eigenen gemeinsamen Kurvengeometrie entwickeln. Dadurch wird die Abkürzung bewusster als Markenmonogramm gelesen. |

**Sprachliches Risiko aus dem Gedächtnis:** Im Französischen kann „PD“ als abwertende homophobe Bezeichnung gelesen werden. Für eine europäische Dating-App ist das ein besonders ungünstiges Risiko. Vor einer Freigabe zwingend mit französischen Muttersprachlern prüfen. Ein großes D beseitigt dieses Problem nicht zuverlässig.

---

# 3. Welches Symbol passt zu welchem Namen?

| Name | Bestes Symbol | Zweite Wahl | Begründung |
|---|---|---|---|
| **PlanDuo** | **F – Gegenüber** | B – P mit zwei Punkten | Der Name nennt Planung und Paar; das Symbol zeigt das daraus entstehende Treffen. |
| **Venio** | H – Zusage | F – Gegenüber | Die angedeutete V-Form unterstützt den Namen. Bewegter, aktiver Charakter. |
| **Plado** | B – P mit zwei Punkten | F – Gegenüber | Das P gibt dem abstrakteren Namen sofort einen visuellen Anker. |
| **Randevo** | F – Gegenüber | A – Verbindungsbogen | Die Assoziation mit Rendezvous und persönlicher Begegnung wird unmittelbar unterstützt. |

## Meine endgültige Empfehlung

| Bestandteil | Entscheidung |
|---|---|
| **Name** | **PlanDuo** |
| **App-Symbol** | **F – Gegenüber** |
| **Claim** | Erst der Plan. Dann die Person. |
| Grundfläche | Weiß `#FFFFFF` |
| Personen | Tinte `#16181D` |
| Gemeinsamer Tisch | Indigo `#5B5CF0` |
| Dunkle Grundfläche | `#0F1115` |
| Dunkler Akzent | `#8B8CFF` |
| Minze | Innerhalb der App für positive Aktionen und bestätigte Treffen reservieren |
| Rückfalloption | **PlanDuo + B** |

**Warum dieses Paar?** PlanDuo erklärt das Prinzip, F zeigt das Ergebnis, der Claim erklärt die Reihenfolge. Die drei Elemente ergänzen sich, statt dieselbe Information dreimal zu wiederholen.

Meine strenge Empfehlung für Runde 2: **Nur F und B ausarbeiten und gegeneinander testen.** F ist die interessantere Markenidee, B die robustere App-Symbol-Lösung. G würde ich trotz des dritten Platzes wegen des europäischen Sprachrisikos zurückstellen. C, D und E würde ich nicht weiter verfeinern.
