# Gegenlesen: frage-logo-verabredet-1

Stand: 2026-12-14 21:38 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/logo-verabredet-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-verabredet-soll.md docs/qualitaet/gegenlesen/eingabe/logo-verabredet/logo-verabredet-entwuerfe.png docs/qualitaet/gegenlesen/eingabe/logo-verabredet/logo-verabredet-start-A.png docs/qualitaet/gegenlesen/eingabe/logo-verabredet/logo-verabredet-start-B.png docs/qualitaet/gegenlesen/eingabe/logo-verabredet/logo-verabredet-start-C.png docs/qualitaet/gegenlesen/eingabe/logo-verabredet/logo-verabredet-start-D.png docs/qualitaet/gegenlesen/eingabe/logo-verabredet/logo-verabredet-start-E.png · geschätzte Kosten: 0.31 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Eigene App-Symbole

**Gestaltungsentscheidung:** Das App-Symbol ist das Markenzeichen, nicht die verkleinerte Benutzeroberfläche. Ich würde deshalb mit einer dominanten Silhouette arbeiten, nicht mit mehreren kleinen Programmelementen.

**Sicher:** Die folgenden SVGs verwenden die vorgegebenen Farben, eine vollständig gefüllte quadratische Fläche, keine eigene Eckrundung, keine Verläufe und keine externen Schriften.  
**Einschränkung:** Ich kann die SVG-Geometrie beurteilen, aber hier keine tatsächlichen Rasterbilder meiner Entwürfe rendern. Die Wirkung bei 60 und 29 px ist daher geschätzt.

### F · Venio – Das Programm-V

**Idee:** Ein kräftiges typografisches V, dessen linker Ansatz aus der doppelten Kopflinie eines gedruckten Programmhefts entsteht. Zusage und Programm in einem Zeichen.

**Hell**

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#0B6E4F"/>
  <path fill="#FFFFFF"
    d="M96 178H366L394 254H96Z
       M96 310H414L524 611L682 178H898
       L624 846H424L232 386H96Z"/>
</svg>
```

**Dunkel**

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#101214"/>
  <path fill="#4FC79A"
    d="M96 178H366L394 254H96Z
       M96 310H414L524 611L682 178H898
       L624 846H424L232 386H96Z"/>
</svg>
```

**Stärke:** Sehr reduzierbar, auch als Wortmarkenbestandteil verwendbar. Die asymmetrische Doppellinie gibt dem V ein eigenes Detail.

**Schwäche:** Ohne Kontext sind auch Verlag, Verkehr oder Finanzdienstleistung plausible Kategorien. Die Zusage steckt stärker im Namen als im Bild.

---

### G · Rendo – Das Eintritts-R

**Idee:** Ein eigens konstruiertes, kantiges R, dessen obere Hälfte durch zwei seitliche Ausstanzungen zur Eintrittskarte wird. Der gemeinsame Abend steckt im Buchstaben.

**Hell**

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#EEF0F1"/>
  <path fill="#0B6E4F" fill-rule="evenodd"
    d="M204 174H810V332
       A66 66 0 0 0 810 464
       V622H660L838 850H602L436 622H404
       V850H204V464
       A66 66 0 0 0 204 332Z
       M404 330H610V466H404Z"/>
</svg>
```

**Dunkel**

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#101214"/>
  <path fill="#4FC79A" fill-rule="evenodd"
    d="M204 174H810V332
       A66 66 0 0 0 810 464
       V622H660L838 850H602L436 622H404
       V850H204V464
       A66 66 0 0 0 204 332Z
       M404 330H610V466H404Z"/>
</svg>
```

**Stärke:** Buchstabe und Eintrittskarte sind tatsächlich dieselbe Form, nicht zwei übereinandergelegte Symbole. Keine Abhängigkeit von feinen Linien.

**Schwäche:** Das harte, rechteckige R kann sportlich oder nach Computerspiel wirken. Die beiden Ausstanzungen könnten bei kleinen Größen eher als typografische Eigenart denn als Eintrittskarte gelesen werden.

---

### H · Okazio – Der Tisch für zwei

**Idee:** Zwei einander zugewandte Stühle und ein gemeinsamer Tisch. Nicht zwei Profile, sondern der Ort ihrer Begegnung ist das Zeichen. Die Gelegenheit ist bereits vorbereitet.

**Hell**

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#EEF0F1"/>
  <g fill="#0B6E4F">
    <path d="M112 268H196V518H350V780H274
             V602H196V780H112Z"/>
    <path d="M912 268H828V518H674V780H750
             V602H828V780H912Z"/>
  </g>
  <path fill="#101214"
    d="M330 362H694V446H558V696H628V780
       H396V696H466V446H330Z"/>
</svg>
```

**Dunkel**

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#101214"/>
  <g fill="#4FC79A">
    <path d="M112 268H196V518H350V780H274
             V602H196V780H112Z"/>
    <path d="M912 268H828V518H674V780H750
             V602H828V780H912Z"/>
  </g>
  <path fill="#EEF0F1"
    d="M330 362H694V446H558V696H628V780
       H396V696H466V446H330Z"/>
</svg>
```

**Stärke:** Menschliche Situation ohne Menschen-, Herz- oder Partnersuche-Klischee. Erwachsener, ruhiger und wärmer als ein technisches Prüfzeichen.

**Schwäche:** Restaurantreservierung, Gastronomie oder Möbel sind naheliegende Fehlassoziationen. Außerdem verengt das Motiv die möglichen Treffen unnötig auf ein bestimmtes Szenario.

### Empfehlung aus Teil 1

| Rang | Symbol | Hauptargument | Größtes Risiko |
|---|---|---|---|
| **1** | **F – Programm-V** | Als dauerhaftes Markenzeichen am belastbarsten | Kategorie unklar |
| 2 | G – Eintritts-R | Eigenständige Verbindung von Name und Bildwelt | Zu technisch |
| 3 | H – Tisch für zwei | Menschlichste Darstellung der Produktidee | Restaurant-App |

**Meine unabhängige Wahl: Venio + F.**

Ich würde bewusst auf Gelb verzichten. Die Vorgabe „Gelb nur für das, was diese Woche zählt“ ist eine sinnvolle semantische Einschränkung. Ein dauerhaft sichtbares App-Symbol ist keine wöchentliche Hervorhebung.

---

## 2. Gemeinsame Blindbewertung A–H

**Methodische Ehrlichkeit:** Eine echte Blindprüfung ist hier nicht möglich: Die fremden Entwürfe waren bereits Bestandteil derselben Nachricht, und ich kenne die Urheberschaft meiner SVGs. Ich kann allerdings alle acht nach demselben Raster bewerten, ohne die eigenen Entwürfe nachträglich anzupassen. Das tue ich hier.

- **Sicher beobachtet:** A–E anhand der gelieferten Größen, Hell-/Dunkelfassungen und Startbildschirme.
- **Geschätzt:** F–H anhand der SVG-Geometrie, ohne gerenderten Startbildschirm.
- **Werturteil:** Sämtliche Punktzahlen sind meine gestalterische Einschätzung, keine gemessenen Nutzerpräferenzen. Für B zählt jeweils der am besten passende Name.

### Bewertungstabelle

Je Kriterium 1 = schwach, 3 = ordentlich, 5 = ausgezeichnet. Gleiche Gewichtung.

| Rang | Symbol | A Erkennbar 60 px | B Name + Idee | C Eigenständig | D Hell/Dunkel | E Agenturqualität | **Σ /25** |
|---:|---|---:|---:|---:|---:|---:|---:|
| **1** | **D – Zwei Eintrittskarten** | 4 | 5 | 5 | 5 | 4 | **23** |
| **2** | **A – Uhr mit V** | 5 | 5 | 4 | 5 | 3 | **22** |
| **3** | **F – Programm-V** | 5 | 4 | 3 | 5 | 4 | **21** |
| 4 | G – Eintritts-R | 5 | 4 | 3 | 5 | 3 | **20** |
| 5 | H – Tisch für zwei | 4 | 4 | 4 | 5 | 2 | **19** |
| 6 | B – Zusage-Stempel | 4 | 4 | 3 | 4 | 3 | **18** |
| 7 | E – Programmzettel | 3 | 4 | 3 | 2 | 3 | **15** |
| 8 | C – Kalender | 4 | 3 | 1 | 3 | 2 | **13** |

### Einzelkritik

| Symbol | Was funktioniert | Was nicht funktioniert |
|---|---|---|
| **A** | V und Uhr sind unmittelbar lesbar. Das Flaschengrün trägt auf dem Startbildschirm ausgesprochen gut. | Der unterbrochene untere V-Zipfel wirkt wie ein Zeichenfehler oder eine Bleistiftspitze. Insgesamt etwas Uhrmacher-/Kompassästhetik. |
| **B** | Die Schrägstellung vermittelt einen echten Stempel. Zusage als Produktmechanik gut getroffen. | Der gelbe Unterstrich gehört optisch nicht zum Stempel. Doppelrahmen, Haken und Unterstrich konkurrieren. Behörden-, Prüf- oder Aufgaben-App. |
| **C** | Als Kalender selbst bei kleiner Darstellung verständlich. | Genau darin liegt das Problem: Man erkennt einen Kalender, keine Marke. Das Raster verliert im Dunkelmodus zusätzlich an Präsenz. |
| **D** | Zwei zusammengehörige Karten sind ein starkes Bild für einen gemeinsam wahrgenommenen Termin. Unverbrauchteste Grundidee. Sehr gute Fernwirkung. | Bei 29 px werden daraus zwei schräge Rechtecke. Der gelbe Vollgrund erinnert farblich an Bumble und widerspricht der festgelegten Gelb-Semantik. |
| **E** | Übersetzt das Programmheft am unmittelbarsten. Passt gut zur späteren Benutzeroberfläche. | Eine Miniaturansicht der App ist noch kein Logo. Dunkel verschwinden Papier und Hintergrund fast ineinander. Wirkt wie Notizen oder Aufgabenverwaltung. |
| **F** | Sehr kräftige, kompakte Buchstabenform. Die doppelte Kopflinie ist ein brauchbares Markendetail. | Initialen als App-Symbol sind ein überfülltes Feld. Das V erzählt zu wenig vom eigentlichen Treffen. |
| **G** | Die Ausstanzungen geben dem Buchstaben eine eigene Konstruktion. Hohe Kontrastreserve. | Die eckige R-Konstruktion könnte zu sehr nach Sportmannschaft oder Retrospiel aussehen. |
| **H** | Zwei Plätze für eine reale Begegnung sind ein guter Gegenentwurf zur Profilwelt. | Noch zu sehr öffentliches Piktogramm statt prägnantes Markenzeichen. Die Stuhlbeine erzeugen unnötig viele kleine Zwischenräume. |

### Was die Startbildschirme tatsächlich zeigen

| Entwurf | Wirkung zwischen den neutralen Apps |
|---|---|
| **A** | Beste Kombination aus Farbfläche und sofort lesbarem Zeichen. |
| **B** | Ordentlich, aber der Stempel erscheint kleiner und detailreicher als nötig. |
| **C** | Gut auffindbar, aber generische Systemdienstprogramm-Anmutung. |
| **D** | Größte farbliche Aufmerksamkeit. Die eigentliche Bildidee braucht einen zweiten Blick. |
| **E** | Solide Markenfarbe, jedoch zu viele kleine Informationsfragmente. |

**Wichtiger Einwand:** Die neutralen Nachbarsymbole sind praktisch einfarbige Platzhalter. Das macht die Prüfung zu leicht. Insbesondere D profitiert davon. Der nächste Vergleich muss zwischen realen, ebenfalls stark gestalteten App-Symbolen stattfinden – einschließlich Bumble, Tinder, Hinge, Kalender und Ticket-Apps.

### Gesamtplatz 1 · D – Zwei Eintrittskarten

**Warum gewonnen:** Der Entwurf bildet als einziger der vorliegenden gerenderten Vorschläge das wichtigste Wort der Produktidee unmittelbar ab: **gemeinsam**. Ein Kalender hat einen Termin. Ein Stempel bestätigt etwas. Zwei Eintrittskarten erzählen bereits von zwei Beteiligten.

**Zwei konkrete Verbesserungen:**

1. **Farbverteilung ändern:** Flaschengrüner Vollgrund, linke Karte weiß, rechte Karte gelb. Damit wird Gelb zum gezielten Terminmarker statt zur gesamten Markenfläche. Gleichzeitig sinkt die farbliche Nähe zu Bumble.
2. **Silhouette stärken:** Beide Karten zusammen um etwa 15 % vergrößern, die Innenausstanzungen deutlicher machen und die aufgedruckten Linien auf jeweils eine reduzieren. Die Trennung der beiden Karten muss auch bei 29 px erkennbar bleiben.

Die Prozentangabe ist ein gestalterischer Startwert, kein empirisch bestimmtes Optimum.

### Gesamtplatz 2 · A – Uhr mit V

**Warum so weit vorn:** Mit Venio entsteht eine außergewöhnlich direkte Verbindung zwischen Anfangsbuchstabe, Uhrzeit und Verabredung. Auf den gelieferten Startbildschirmen ist A für mich das am schnellsten lesbare Zeichen.

**Zwei konkrete Verbesserungen:**

1. **V geometrisch bereinigen:** Die dunkle Unterbrechung und das kleine gelbe Dreieck an der Spitze entfernen. Ein durchgehendes V mit sauberem Abschluss konstruieren.
2. **Uhr vereinfachen:** Die vier Stundenmarken entfernen und die Kreislinie etwas kräftiger machen. Anschließend prüfen, ob die Uhrassoziation durch V und Außenkontur allein erhalten bleibt.

Falls der Kreis ohne Stundenmarken wie ein gewöhnliches Emblem wirkt, die Markierungen bei 12 und 6 Uhr wieder aufnehmen.

### Gesamtplatz 3 · F – Programm-V

**Warum auf dem Podium:** Als skalierbares Markenzeichen über App, Website, Plakat und Wortmarke hinweg vermutlich besonders belastbar. Gegen A und D verliert es jedoch bei der unmittelbaren Produkterzählung.

**Zwei konkrete Verbesserungen:**

1. **Asymmetrie präzisieren:** Den linken Kopflinienüberstand um etwa ein Fünftel kürzen. Das reduziert die mögliche Assoziation mit Geschwindigkeit oder Transport.
2. **Optische Zentrierung prüfen:** Das V anhand seiner sichtbaren Flächen statt seiner Außenmaße ausrichten und die Spitze etwas verschmälern. Ziel ist eine weniger schwere untere Hälfte.

### Entscheidung nach Einsatzort

| Entscheidungsfrage | Sieger |
|---|---|
| Welches Zeichen erzählt die eigentliche Produktidee am besten? | **D** |
| Welches funktioniert auf den gelieferten Startbildschirmen am unmittelbarsten? | **A** |
| Welches eignet sich am besten als Bestandteil einer Wortmarke? | **F** |
| Welches übersetzt die Innenansicht der App am genauesten? | **E** |
| Welches würde ich nicht weiterverfolgen? | **C** |

E würde ich nicht wegwerfen. Der Programmzettel eignet sich beispielsweise als Illustration für die Wochenübersicht oder für einen leeren Planbereich. Nur eben nicht als App-Symbol.

---

## 3. Welches Symbol passt zu welchem Namen?

| Name | Beste Wahl | Zweite Wahl | Begründung |
|---|---|---|---|
| **Venio** | **A – Uhr mit V** | F – Programm-V | „Ich komme“ plus konkrete Uhrzeit. Name, Zusage und Termin greifen unmittelbar ineinander. |
| **Rendo** | **D – Zwei Eintrittskarten** | G – Eintritts-R | Die Rendezvous-Assoziation wird durch zwei zusammengehörige Karten bildlich gestützt. Erwachsen und gemeinschaftlich. |
| **Okazio** | **H – Tisch für zwei** | D – Zwei Eintrittskarten | Eine vorbereitete Gelegenheit zur Begegnung. Das Bild gibt dem abstrakteren Namen einen menschlichen Bezug. |

### Bewertung der drei besten Paare

| Kriterium | Venio + A | Rendo + D | Okazio + H |
|---|---|---|---|
| Verbindung von Name und Zeichen | Sehr stark | Stark | Mittel |
| Vermittelt einen konkreten Termin | Sehr stark | Stark | Mittel |
| Vermittelt eine Begegnung zu zweit | Schwach | Sehr stark | Sehr stark |
| Eigenständigkeit gegenüber Dating-Apps | Stark | Sehr stark | Stark |
| Passung zum Programmheft | Stark | Sehr stark | Mittel |
| Größte Fehlassoziation | Uhr/Wecker | Ticketverkauf | Tischreservierung |
| **Gesamtrang** | **2** | **1** | **3** |

## Meine Empfehlung: Rendo + D

**Rendo mit den zwei Eintrittskarten, überarbeitet auf flaschengrünem Grund.**

Der entscheidende Unterschied:

- **Venio + A:** Ich komme zu einem bestimmten Zeitpunkt.
- **Rendo + D:** Wir haben etwas gemeinsam vor.
- **Okazio + H:** Hier könnten wir uns begegnen.

Für eine Partnersuche, die sich ausdrücklich vom Profilkatalog absetzen will, ist die zweite Aussage am stärksten.

Der Vorschlag hat allerdings eine echte Schwäche: **Zwei Eintrittskarten können eine Ticketverkaufs-App suggerieren.** Diese Verwechslung würde ich vor jeder endgültigen Festlegung testen, nicht mit einer gefälligen Markenbeschreibung wegargumentieren.

**Mein Freigabevorschlag:** Rendo + D und Venio + A als einzige Finalisten weiterführen. Beide mit den genannten Korrekturen bei 29, 60 und 180 px zwischen echten App-Symbolen zeigen. Zielpersonen zunächst ohne Beschreibung fragen: „Was erwartest du von dieser App?“ Anschließend das Konzept erklären und die Zuordnung erneut prüfen.

**Nicht geprüft:** Markenrechte, bestehende App-Namen, sprachliche Nebenbedeutungen in den acht Zielsprachen und tatsächliche Nutzerpräferenzen. Die Empfehlung ist ein gestalterisches und produktstrategisches Urteil, keine rechtliche oder marktseitige Namensfreigabe.
