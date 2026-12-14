# Gegenlesen: frage-logo-pictolex-1

Stand: 2026-12-14 22:10 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/logo-pictolex-auftrag.md docs/qualitaet/gegenlesen/eingabe/logo-pictolex/team2-1.png docs/qualitaet/gegenlesen/eingabe/logo-pictolex/team2-2.png docs/qualitaet/gegenlesen/eingabe/logo-pictolex/team2-3.png docs/qualitaet/gegenlesen/eingabe/logo-pictolex/team2-probe.png · geschätzte Kosten: 0.36 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Drei eigene App-Symbole für Pictolex

**Entwurfsprinzip:** Das Symbol muss nicht den gesamten Funktionsumfang erklären. Es muss eine unverwechselbare visuelle Abkürzung für Pictolex werden. Die stärkste Eigenheit der Marke ist für mich nicht das Fotografieren und auch nicht die Wiederholung, sondern das **Beschriften der eigenen Welt**.

**Kennzeichnung:**  
- **[Sicher]** Vorgaben aus dem Auftrag, geometrische Eigenschaften der SVGs und Beobachtungen an den vorgelegten Bildern.
- **[Gedächtnis]** Allgemeine Markt- und Gestaltungserfahrung, nicht aktuell recherchiert.
- **[Einschätzung]** Gestalterisches Urteil, erwartete Wirkung und Bewertung. Keine empirischen Nutzerergebnisse.

Alle drei Entwürfe sind eigenständige SVGs mit vollständig deckendem Hintergrund, ohne externe Ressourcen, Verläufe, Schatten oder installierte Schriftarten. Die Buchstaben sind als Vektorpfade gezeichnet, nicht als eingebettete Schrift. Die äußere Maskierung bleibt dem Betriebssystem überlassen.

### 1.1 Entwurf A – „Beschriftete Tasse“

**Idee:** Einen echten Alltagsgegenstand direkt mit seinem fremdsprachigen Namen verbinden. Das Symbol demonstriert Pictolex, statt die Funktion durch ein abstraktes Zeichen anzudeuten.

Die Tasse ist bewusst keine Illustration mit Details, sondern eine kräftige Silhouette. Das angeschnittene Prägeband sitzt leicht schräg auf dem Gegenstand.

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     viewBox="0 0 1024 1024"
     width="1024" height="1024">
  <title>Pictolex – Beschriftete Tasse</title>

  <rect width="1024" height="1024" fill="#1747A6"/>

  <!-- Henkel -->
  <path fill="#EDEEF0" fill-rule="evenodd"
        d="M620 320
           H748
           C850 320 906 379 906 474
           V494
           C906 611 826 684 704 684
           H620 Z

           M680 405
           H746
           C796 405 820 428 820 476
           V491
           C820 555 777 599 704 599
           H680 Z"/>

  <!-- Tassenkörper -->
  <path fill="#EDEEF0"
        d="M159 248
           H699
           Q702 248 702 251
           V580
           C702 705 626 778 508 778
           H350
           C232 778 156 705 156 580
           V251
           Q156 248 159 248 Z"/>

  <!-- Prägeband -->
  <g transform="rotate(-6 429 502)">
    <path fill="#1747A6"
          d="M242 376 H656 L616 628 H202 Z"/>

    <!-- C -->
    <path fill="#EDEEF0"
          d="M360 480 H326 V465
             Q326 451 314 451
             Q302 451 302 465
             V539
             Q302 553 314 553
             Q326 553 326 539
             V524 H360 V539
             Q360 585 314 585
             Q268 585 268 539
             V465
             Q268 419 314 419
             Q360 419 360 465 Z"/>

    <!-- U -->
    <path fill="#EDEEF0"
          d="M382 420 H416 V539
             Q416 553 429 553
             Q442 553 442 539
             V420 H476 V539
             Q476 585 429 585
             Q382 585 382 539 Z"/>

    <!-- P -->
    <path fill="#EDEEF0" fill-rule="evenodd"
          d="M498 420 H545
             Q592 420 592 467
             V488
             Q592 535 545 535
             H532 V584 H498 Z

             M532 452 V503 H544
             Q558 503 558 488
             V467
             Q558 452 544 452 Z"/>
  </g>
</svg>
```

| Eigenschaft | Beurteilung |
|---|---|
| Kernbotschaft | Ein Ding aus meiner Welt bekommt ein Wort. |
| Markenbezug | Sehr hoch: Gegenstand und Prägeband bilden eine Einheit. |
| Bei 60 px | Tasse ca. 44 × 31 px, Buchstabenhöhe ca. 9,7 px. |
| Hell/dunkel | Der blaue Hintergrund trägt das Motiv unabhängig von der Umgebung. |
| Größtes Risiko | Verwechslung mit einer Kaffee-, Getränke- oder Gastronomie-App. |
| Bewusster Verzicht | Kein Rot, kein Kamerasucher, keine Wiederholungspfeile. |

**[Einschätzung]** Das ist mein stärkster konzeptioneller Entwurf. Die Tasse kann später zum wiederkehrenden Markengegenstand werden: auf der Website, im Onboarding, in Store-Screenshots und in Anzeigen. Keine Figur, kein Maskottchen erforderlich.

Der Nachteil des englischen Wortes ist real. Das Symbol positioniert die App sprachlich enger, als das Produkt mit acht Sprachen tatsächlich ist.

---

### 1.2 Entwurf B – „Das fotografische P“

**Idee:** Der Innenraum des Buchstabens P wird selbst zum Foto. Eine Bergsilhouette und eine rote Sonne ergeben zusammen mit dem angeschnittenen Buchstabenfuß eine Bildmarke.

Kein zusätzlich aufgesetztes Etikett. Das Bild ist konstruktiver Bestandteil des Buchstabens.

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     viewBox="0 0 1024 1024"
     width="1024" height="1024">
  <title>Pictolex – Das fotografische P</title>

  <rect width="1024" height="1024" fill="#EDEEF0"/>

  <!-- P mit ausgesparter Bildlandschaft -->
  <path fill="#1747A6" fill-rule="evenodd"
        d="M245 146
           H602
           C748 146 826 232 826 380
           C826 537 743 632 602 632
           H414
           V842
           L242 878
           V149
           Q242 146 245 146 Z

           M414 272
           H584
           C653 272 688 309 688 380
           Q688 423 670 452
           L612 398
           L566 444
           L499 366
           L414 462 Z"/>

  <!-- Sonne / fotografischer Akzent -->
  <circle cx="580" cy="335" r="39" fill="#D7261E"/>
</svg>
```

| Eigenschaft | Beurteilung |
|---|---|
| Kernbotschaft | Pictolex verbindet Bild und Buchstabe. |
| Markenbezug | Sehr gut zum Namen, mittel zur Prägeband-Idee. |
| Bei 60 px | P ca. 34 × 43 px, roter Punkt ca. 4,6 px Durchmesser. |
| Hell/dunkel | Dunkelblau auf geschlossenem Kühlgrau; unabhängig vom Systemhintergrund. |
| Größtes Risiko | Fotoverwaltung, Reise-App oder Parkplatz statt Sprachlernen. |
| Bewusster Verzicht | Kein ausgeschriebenes Wort, keine zweite Informationsebene außerhalb des P. |

**[Einschätzung]** Der beste Kandidat, wenn Pictolex langfristig primär über eine eigenständige Bildmarke statt über das Produktversprechen geführt werden soll.

Der Entwurf ist sprachneutral, in einer Farbe reproduzierbar und auch außerhalb des App-Stores gut einsetzbar. Allerdings ist die Berg-und-Sonne-Bildsprache sehr verbreitet. Die Integration ins P macht sie besser, aber nicht automatisch unverwechselbar.

---

### 1.3 Entwurf C – „Das eigene Bildwörterbuch“

**Idee:** Das Produktversprechen wörtlich nehmen: Aus Gegenständen der eigenen Welt wird ein Wörterbuch. Links der Gegenstand, rechts die zugehörigen Wort- und Satzbänder.

Die drei Bänder sind bewusst keine unlesbaren Textattrappen. Sie sind die grafische Kurzform der Pictolex-Oberfläche.

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     viewBox="0 0 1024 1024"
     width="1024" height="1024">
  <title>Pictolex – Das eigene Bildwörterbuch</title>

  <rect width="1024" height="1024" fill="#141414"/>

  <!-- Linke Buchseite -->
  <path fill="#EDEEF0"
        d="M128 228
           Q306 185 492 270
           V824
           Q311 744 128 782 Z"/>

  <!-- Rechte Buchseite -->
  <path fill="#EDEEF0"
        d="M532 270
           Q718 185 896 228
           V782
           Q713 744 532 824 Z"/>

  <!-- Ganzer Apfel -->
  <path fill="#D7261E"
        d="M310 441
           C264 412 212 431 199 487
           C184 550 221 652 267 662
           C285 666 296 655 310 655
           C325 655 338 666 355 662
           C401 651 437 550 422 487
           C409 431 357 412 310 441 Z"/>

  <!-- Blatt -->
  <path fill="#141414"
        d="M309 417
           Q310 344 391 340
           Q389 408 309 417 Z"/>

  <!-- Wort- und Satzbänder -->
  <g transform="rotate(-8 715 513)" fill="#1747A6">
    <path d="M605 374 H850 L838 438 H593 Z"/>
    <path d="M605 482 H818 L806 546 H593 Z"/>
    <path d="M605 590 H775 L763 654 H593 Z"/>
  </g>
</svg>
```

| Eigenschaft | Beurteilung |
|---|---|
| Kernbotschaft | Mein persönliches Bildwörterbuch. |
| Markenbezug | Hoch zum Produktversprechen, geringer zum Namen. |
| Bei 60 px | Buch ca. 45 × 36 px, Bänder ca. 3,8 px hoch. |
| Hell/dunkel | Sehr hoher Motivkontrast; die dunkle Außenfläche kann auf schwarzem Hintergrund optisch verschwinden. |
| Größtes Risiko | Schulbuch, Kinderlern-App, allgemeines Wörterbuch. |
| Bewusster Verzicht | Keine Schrift und keine Fotografie-Symbolik. |

**[Einschätzung]** Verständlich, aber konservativer als A und B. Der Apfel ist als Lerngegenstand international leicht verständlich, zugleich aber gestalterisch erwartbar. Ich würde diesen Entwurf nicht ohne Vergleichstest zum Hauptsymbol machen.

---

## 2. Blindbewertung aller sechs Symbole

### 2.1 Bewertungsverfahren

**Einschränkung:** Eine echte Blindbewertung ist hier nicht möglich. Ich kenne die Herkunft der Entwürfe, und die drei Fremdentwürfe waren bereits im Auftrag sichtbar. Alles andere zu behaupten wäre unehrlich.

Ich bewerte deshalb mit denselben, gleich gewichteten Kriterien, unabhängig vom Urheber. Die eigenen Entwürfe bekommen keinen Bonus für ihre konzeptionelle Begründung.

Außerdem liegt nur für Team 2 eine tatsächlich gerenderte 60-px-Probe vor. Bei meinen SVGs basiert die Kleinformatbewertung auf der Vektorgeometrie und der rechnerischen Verkleinerung, nicht auf einer vorgetäuschten Sichtprüfung.

| Kriterium | 5 Punkte | 3 Punkte | 1 Punkt |
|---|---|---|---|
| Erkennbar bei 60 px | Sofort verständliche Hauptform, alle wesentlichen Details lesbar | Hauptform erkennbar, wichtige Details gehen verloren | Motiv zerfällt |
| Name und Markenidee | Verbindet Pictolex und das konkrete Produktversprechen | Nur Name oder allgemeine Produktkategorie | Kaum Bezug |
| Eigenständigkeit | Ungewöhnliche, gut erinnerbare Zeichenkombination | Bekanntes Motiv mit eigener Ausführung | Austauschbar oder starke Fremdassoziation |
| Kein KI-Look | Präzise, bewusst reduzierte Gestaltung | Einzelne dekorative oder beliebige Elemente | Effektüberladene, generische Bildsprache |
| Zeitlosigkeit | Funktioniert unabhängig von aktuellen Gestaltungstrends | Erkennbar zeitgebundene Details | Kurzlebiger Effekt oder Modestil |

**[Gedächtnis]** Im Sprachlernmarkt sind Tierfiguren, Buchstaben, Sprechblasen, Flaggen und vereinfachte Kommunikationszeichen verbreitet. Ein fotografierter bzw. beschrifteter Alltagsgegenstand bietet entsprechend Differenzierungspotenzial. Das ist keine aktuelle vollständige Wettbewerbs- oder Markenrecherche.

### 2.2 Gesamtwertung

**[Einschätzung]** Alle Punktzahlen sind gestalterische Urteile, keine gemessenen Nutzerpräferenzen.

| Platz | Symbol | 60 px | Name & Marke | Eigenständig | Kein KI-Look | Zeitlos | Summe /25 |
|---:|---|---:|---:|---:|---:|---:|---:|
| **1** | **A – Beschriftete Tasse** | **5** | **5** | **4** | **5** | **4** | **23** |
| **2** | **B – Fotografisches P** | **5** | **4** | **3** | **5** | **5** | **22** |
| **3** | **team2-1 – Sucherecken / LEX** | **4** | **4** | **4** | **5** | **4** | **21** |
| **3** | **C – Bildwörterbuch** | **4** | **4** | **3** | **5** | **5** | **21** |
| **5** | **team2-3 – P / LA TAZZA** | **3** | **4** | **4** | **5** | **3** | **19** |
| **5** | **team2-2 – PICTO-Band** | **4** | **3** | **3** | **5** | **4** | **19** |

Die Abstände von einem oder zwei Punkten sind nicht belastbar genug, um daraus eine sichere Marktentscheidung abzuleiten.

Bemerkenswert: **Keiner der sechs Entwürfe hat ein ernsthaftes KI-Look- oder Duolingo-Problem.** Das ist hier kein sinnvolles Unterscheidungsmerkmal mehr. Die eigentliche Entscheidung fällt zwischen Produktverständlichkeit, Wiedererkennbarkeit und Kleinformatwirkung.

### 2.3 Strenge Einzelkritik

#### team2-1.png – Sucherecken, roter Punkt, LEX

**21/25 – stärkster Entwurf von Team 2.**

| Stärke | Schwäche |
|---|---|
| Die beiden Sucherecken bilden eine markante äußere Silhouette. | Die Sucherecken erinnern auch an Scanner, QR-Reader und Dokumentenerfassung. |
| Das blaue Band ist eindeutig Bestandteil des Pictolex-Stils. | „LEX“ ist ohne Kenntnis des App-Namens abstrakt. |
| Rot wird tatsächlich sparsam eingesetzt. | Der rote Punkt kann als Videoaufnahme oder Benachrichtigung gelesen werden. |
| Auf dunklem Grund auffällig und sachlich. | Die Elemente stehen etwas unverbunden nebeneinander. |

**[Sicher]** In der vorgelegten 60-px-Probe bleiben die Sucherecken und der Punkt gut sichtbar. Die Buchstabenhöhe beträgt rechnerisch ungefähr 7,7 px.

**[Einschätzung]** Das Symbol vermittelt am ehesten „Text mit Kamera erfassen“. Das liegt nah genug am Produkt, ist aber nicht dessen eigentliches Alleinstellungsmerkmal.

Mein größter Einwand: Die fotografierte Welt fehlt. Es gibt einen Sucher und ein Wort, aber nichts, was beschriftet wurde.

**Verbesserungen:**

- Bandhöhe von derzeit 180 auf etwa 215–230 SVG-Einheiten erhöhen.
- „LEX“ optisch kräftiger und größer setzen.
- Roten Punkt in einer Vergleichsvariante entfernen.
- Alternativ den Punkt bewusst in eine erkennbare Bildkomposition integrieren.
- Sucherecken nicht weiter verkleinern. Sie tragen die Wiedererkennbarkeit.

**Urteil:** Diesen Entwurf unbedingt im Rennen behalten.

---

#### team2-2.png – PICTO-Band

**19/25 – gute Markenkomponente, schwaches eigenständiges App-Symbol.**

| Stärke | Schwäche |
|---|---|
| Konsequente Verwendung des Prägeband-Stils. | Das Band ist praktisch das gesamte Konzept. |
| „PICTO“ bleibt in der Probe überraschend gut lesbar. | Der Markenname wird halbiert. |
| Wenige Farben, saubere Flächen. | Der rote Strich hat keine verständliche Funktion. |
| Gute horizontale Wortmarke. | Das quadratische Symbolformat wird schlecht ausgenutzt. |

**[Sicher]** Das blaue Band belegt ungefähr ein Viertel der Symbolhöhe. Die übrige Fläche ist weitgehend ungenutzt. Die Buchstabenhöhe liegt rechnerisch bei etwa 9,5 px.

Der beidseitig nach innen laufende Bandschnitt ergibt außerdem eher ein Trapez als ein abgeschnittenes Prägeband.

**[Einschätzung]** Die Gestaltung wirkt wie ein Ausschnitt aus einem Corporate-Design-Handbuch, nicht wie eine abgeschlossene Bildmarke. Entfernt man die Schrift, bleibt kaum Wiedererkennungswert.

Der kleine rote Balken erscheint mir besonders schwach. Er sieht aus, als hätte man Rot unterbringen wollen, weil es in der Markenpalette steht.

**Verbesserungen:**

- Roten Balken streichen.
- Parallelen schrägen Anschnitt verwenden.
- Das Band mit einem bedeutungstragenden Gegenstand verbinden.
- Als Wortmarke, Website-Element oder Bestandteil der Store-Screenshots weiterverwenden.

**Urteil:** Nicht als App-Symbol auswählen. Die zugrunde liegende Markenkomponente ist trotzdem wertvoll.

---

#### team2-3.png – P mit LA TAZZA

**19/25 – starke Grundidee, falsche Größenhierarchie.**

| Stärke | Schwäche |
|---|---|
| Das große P ist unmittelbar erkennbar. | Ein großes P allein ist keine besonders eigene Marke. |
| Das schräg aufgeklebte Band hat Charakter. | Der Bandtext ist im Kleinformat zu klein. |
| „LA TAZZA“ zeigt das Lernen mit Artikel. | Es gibt keine Tasse, auf die sich die Beschriftung bezieht. |
| Blau bildet einen guten, ruhigen Hintergrund. | Rot erhält mehr visuelles Gewicht als die eigentliche Wortfunktion verträgt. |

**[Sicher]** In der 60-px-Probe bleibt das P sichtbar, der Text auf dem roten Band wird jedoch sehr klein. Die rechnerische Buchstabenhöhe beträgt nur etwa 4,5–5 px.

Das ist für ein bedeutungstragendes Detail zu wenig. Dass ich weiß, was dort steht, weil ich die große Version gesehen habe, ist kein belastbarer Lesbarkeitstest.

**[Einschätzung]** Hier steckt die beste produktbezogene Idee von Team 2: ein fremdsprachiges Wort mit Artikel auf einem Etikett. Aber das Etikett beschriftet ausgerechnet einen Buchstaben statt eines Gegenstandes.

Hinzu kommt die Farbentscheidung: Das wichtigste Markenelement – das Prägeband – wird rot, obwohl Blau die eigentliche Prägebandfarbe sein soll.

**Verbesserungen:**

- Entweder P oder Gegenstand zur dominanten Form machen.
- Bandhöhe mindestens deutlich vergrößern.
- Auf höchstens drei bis vier kräftige Buchstaben reduzieren.
- Bei einer gegenständlichen Lösung das Band wieder blau ausführen.
- Die Komposition horizontal ausgleichen; derzeit zieht das weit nach rechts reichende Band das Motiv aus seiner Mitte.

**Urteil:** Die Idee weiterentwickeln, die vorliegende Ausführung nicht veröffentlichen.

---

#### Entwurf A – Beschriftete Tasse

**23/25 – stärkste Verbindung von Produkt und Marke.**

Die Tasse bleibt auch erkennbar, wenn man die Beschriftung zunächst nicht lesen kann. Das ist ein wesentlicher Vorteil gegenüber einer reinen Wortmarke.

Das Band erklärt zugleich, was Pictolex anders macht: Es verbindet ein sichtbares Ding mit einem Wort.

Meine Kritik am eigenen Entwurf:

- Eine Tasse ist kein exklusiver Gegenstand der Marke Pictolex.
- „CUP“ begünstigt die Interpretation als englische Vokabel-App.
- Die Tasse beansprucht als Motiv dauerhaft einen Teil der Markenbedeutung.
- Ohne Kenntnis des Produkts bleibt die Gastronomie-Assoziation bestehen.
- Die eigens konstruierten Buchstaben sind dem schmalen Markenstil angenähert, aber keine exakten Staatliches-Glyphen.

**Urteil:** Der überzeugendste Ausgangspunkt für die endgültige Bildmarke, nicht ungeprüft die endgültige Produktionsfassung.

---

#### Entwurf B – Fotografisches P

**22/25 – stärkste reine Bildmarke.**

Die Integration der Fotolandschaft in das P ist sauber und benötigt keine zweite Beschriftungsebene. Das Zeichen ist international verwendbar und gut skalierbar.

Meine Kritik am eigenen Entwurf:

- Das Foto-Piktogramm mit Berg und Sonne gehört zum Standardrepertoire digitaler Bildverwaltung.
- Der angeschnittene Buchstabenfuß reicht allein nicht, um das Prägeband-Konzept eindeutig zu vermitteln.
- Sprachlernen ist aus dem Symbol kaum abzuleiten.
- Auf den ersten Blick könnte das P an Parken oder eine Foto-App erinnern.

**Urteil:** Gute Alternative, wenn langfristige Markenbildung und Sprachneutralität wichtiger sind als die unmittelbare Produktdemonstration.

---

#### Entwurf C – Bildwörterbuch

**21/25 – verständlich, aber zu traditionell.**

Die Verbindung aus Bild und Wörterbucheintrag funktioniert ohne Schrift. Das ist ein Vorteil bei acht unterstützten Sprachen.

Meine Kritik am eigenen Entwurf:

- Das offene Buch ist eines der verbreitetsten Bildungssymbole überhaupt.
- Der Apfel verstärkt die Assoziation mit Schule oder Kinderunterricht.
- Die drei blauen Bänder könnten auch gewöhnliche Textzeilen sein.
- Die Fotofunktion und das persönliche Erlernen aus dem Alltag fehlen weitgehend.

**Urteil:** Eine solide Erklärung des Produktnutzens, aber keine herausragende, langfristig besetzbare Bildmarke.

### 2.4 Platz 1 und konkrete Weiterentwicklung

## Sieger: A – Die beschriftete Tasse

**Meine Empfehlung lautet nicht „eine Tasse als Logo“, sondern „ein beschrifteter Alltagsgegenstand als Markenzeichen“.** Das ist der entscheidende Unterschied.

Pictolex sollte eine visuelle Handlung besitzen, die andere Sprachlern-Apps nicht unmittelbar für sich beanspruchen: Dinge der eigenen Welt mit einem fremdsprachigen Prägeband versehen.

Der Entwurf A macht diese Handlung sichtbar.

| Priorität | Verbesserung | Konkrete Vorgabe |
|---|---|---|
| P0 | Kleinformat absichern | Tatsächlich bei 40, 48, 60 und 80 px rasterisieren und in Originalgröße beurteilen. |
| P0 | Lesbarkeit | Buchstabenhöhe bei 60 px möglichst um 10 px halten; keine dünnen Innenräume zulassen. |
| P0 | Gegenstand testen | Tasse gegen mindestens einen weiteren eindeutig erkennbaren Alltagsgegenstand testen, etwa einen Schlüssel mit „KEY“. |
| P0 | Sprachneutralität prüfen | Variante mit „CUP“ gegen eine Variante mit einem einzelnen, kräftigen „A“ auf demselben Band testen. |
| P1 | Typografie vereinheitlichen | Staatliches als Ausgangspunkt verwenden, in Pfade umwandeln und für das Kleinformat optisch korrigieren. |
| P1 | Band charakterisieren | Einheitliche Schräge und einheitlichen Anschnitt definieren, die anschließend auch in der App verwendet werden. |
| P1 | Optische Zentrierung | Tassenkörper und Henkel als gemeinsame Silhouette ausbalancieren, nicht mathematisch nur den Körper zentrieren. |
| P2 | Rot | Zunächst vollständig weglassen. Nur wieder einführen, wenn es eine erkennbare Aufgabe erfüllt. |
| P2 | Systemdarstellungen | Helle, dunkle und getönte Darstellungen sowie unterschiedliche Maskierungen gesondert überprüfen. |

Die genannten Größen sind **[Einschätzung]** gestalterische Zielwerte, keine behaupteten App-Store-Vorschriften.

### Was ich vor der Freigabe tatsächlich gegeneinander testen würde

| Variante | Zu prüfende Hypothese |
|---|---|
| **A – Tasse / CUP** | Die konkrete Produktdemonstration erzeugt die beste Erinnerung. |
| **B – Fotografisches P** | Eine reduzierte, sprachneutrale Bildmarke erzeugt das stärkste Markenbild. |
| **team2-1 – Sucherecken / LEX, überarbeitet** | Der Kamerabezug vermittelt die tatsächliche App-Funktion schneller. |

Für diesen Vergleich würde ich nicht bloß fragen: „Welches Symbol gefällt dir am besten?“ Das misst vor allem Geschmack.

Stattdessen:

- **Kategorieverständnis:** Was vermutest du hinter dieser App?
- **Fehlassoziation:** Sprachlernen, Kaffee, Scanner, Fotoverwaltung oder etwas anderes?
- **Wiedererkennung:** Welches Symbol findest du nach kurzer Ablenkung in einem realistischen App-Raster wieder?
- **Markenverbindung:** Welches Symbol verbindest du nach einer kurzen Produktdemonstration am stärksten mit Pictolex?
- **Kleinformat:** Was kannst du tatsächlich lesen, ohne das Symbol vorher groß gesehen zu haben?

**Abschließendes Urteil:** Von den Fremdentwürfen würde ich team2-1 weiterverfolgen. Von allen sechs würde ich A zuerst zur Produktionsreife bringen und B als ernsthaften Gegenkandidaten behalten. Das PICTO-Band allein würde ich aussortieren.

Und ich würde ausdrücklich **nicht** versuchen, die Wiederholungsintervalle, acht Sprachen, Kamera, Wörterbuch, Aussprache und Prägeband gleichzeitig im Symbol unterzubringen. Pictolex braucht ein starkes Zeichen, keine Funktionsübersicht.
