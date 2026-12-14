# Gegenlesen: frage-design-zyklus-3

Stand: 2026-12-14 22:40 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-zyklus-3-auftrag.md docs/qualitaet/gegenlesen/eingabe/zyklus-v3/Heute-a.jpg docs/qualitaet/gegenlesen/eingabe/zyklus-v3/Heute-b.jpg docs/qualitaet/gegenlesen/eingabe/zyklus-v3/Eintragen-a.jpg docs/qualitaet/gegenlesen/eingabe/zyklus-v3/Eintragen-b.jpg docs/qualitaet/gegenlesen/eingabe/zyklus-v3/Kalender-a.jpg docs/qualitaet/gegenlesen/eingabe/zyklus-v3/Kalender-b.jpg docs/qualitaet/gegenlesen/eingabe/zyklus-v3/Verlauf-a.jpg docs/qualitaet/gegenlesen/eingabe/zyklus-v3/Verlauf-b.jpg docs/qualitaet/gegenlesen/eingabe/zyklus-v3/Ich-a.jpg docs/qualitaet/gegenlesen/eingabe/zyklus-v3/Ich-b.jpg docs/qualitaet/gegenlesen/eingabe/zyklus-v3/Heute-a-dunkel.jpg docs/qualitaet/gegenlesen/eingabe/zyklus-v3/uebersicht.jpg · geschätzte Kosten: 0.81 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Bewertung je Variante und Platz 1 je Bildschirm

**Gesamturteil: Der neue Designstandard ist richtig. Die Entwürfe sind deutlich näher an einer professionellen iPhone-App als an einem gewöhnlichen Zyklus-Tracker. Für eine Spitzen-App fehlt allerdings noch eine eigene, konsequent durchgezogene Designsprache für die Daten.**

Meine Kombination wäre **Heute a · Eintragen a · Kalender a · Verlauf b · Ich a**. Allerdings würde ich keinen der fünf Bildschirme unverändert freigeben.

**Kennzeichnung der Aussagen:**

- **[Sicher]** Direkt auf den Bildern erkennbar oder rechnerisch überprüfbar.
- **[Gedächtnis]** Bekannte Gestaltungs-, Accessibility- und Plattformkonventionen, hier nicht anhand aktueller Dokumentation überprüft.
- **[Urteil]** Meine fachliche Einschätzung, einschließlich aller Bewertungen, erwarteter Bedienprobleme und Designempfehlungen. Kein empirischer Nutzertest.

### 1.1 Bewertungsmatrix

Ich vergebe direkt gewichtete Punkte. Damit beträgt die Höchstpunktzahl 100; eine weitere Gewichtung ist nicht erforderlich.

| Bildschirm | A schnell /25 | B lesbar /20 | C ehrlich /15 | D vertraut /10 | E eigenständig /20 | F baubar /10 | **Summe /100** |
|---|---:|---:|---:|---:|---:|---:|---:|
| **Heute a** | 21 | 16 | 12 | 9 | 17 | 6 | **81** |
| Heute b | 18 | 16 | 7 | 8 | 13 | 5 | **67** |
| Heute a dunkel | 21 | 17 | 12 | 9 | 17 | 6 | **82** |
| **Eintragen a** | 24 | 15 | 14 | 9 | 15 | 4 | **81** |
| Eintragen b | 17 | 17 | 14 | 9 | 12 | 6 | **75** |
| **Kalender a** | 23 | 15 | 10 | 10 | 16 | 6 | **80** |
| Kalender b | 14 | 14 | 9 | 6 | 19 | 6 | **68** |
| Verlauf a | 20 | 15 | 13 | 9 | 13 | 4 | **74** |
| **Verlauf b** | 23 | 17 | 13 | 8 | 16 | 5 | **82** |
| **Ich a** | 24 | 17 | 10 | 10 | 14 | 8 | **83** |
| Ich b | 21 | 16 | 7 | 9 | 12 | 6 | **71** |

**Bewertungsmaßstab [Urteil]:** Ab 90 außergewöhnlich gut; 80–89 überzeugende Grundlage mit konkretem Überarbeitungsbedarf; 70–79 ordentlich, aber mit strukturellen Schwächen; unter 70 als Hauptentwurf nicht empfehlenswert.

F ist bei fast allen Bildschirmen der Schwachpunkt. Die vorliegenden Bilder zeigen einen günstigen Zustand: deutsche Standardschrift, ein vollständig gefülltes Tagebuch, kurze Werte und einen regelmäßigen Zyklus. Das ist kein Nachweis für die Alltagstauglichkeit.

### 1.2 Heute – Platz 1: a

| Variante | Bewertung |
|---|---|
| **a** | Die Blickführung funktioniert: Datum → erwartete Periode → zeitliche Einordnung → letzte Einträge. Das horizontale Zyklusband ist das stärkste eigenständige Gestaltungselement der gesamten App. |
| b | Die Wochenleiste, das Histogramm und die beiden kleinen Infokarten konkurrieren. Der Bildschirm beantwortet eine einfache Frage mit zu vielen Darstellungen. |
| a dunkel | Sehr gelungen. Das Korallrot funktioniert auf dunklem Grund besser. Der weiße Hauptknopf ist allerdings optisch ausgesprochen dominant. |

**Der entscheidende Fehler von b ist nicht ästhetisch, sondern inhaltlich.**

[Sicher] Die sechs abgeschlossenen Zyklen aus Verlauf b haben die Längen 28, 27, 30, 29, 27 und 28 Tage. Bezogen auf den aktuellen Zyklus ergeben sich daraus folgende hypothetische Starttermine:

| Wiederholte Zykluslänge | Möglicher Beginn | Häufigkeit in den Beispieldaten |
|---|---|---:|
| 27 Tage | 18. Dezember | 2 |
| 28 Tage | 19. Dezember | 2 |
| 29 Tage | 20. Dezember | 1 |
| 30 Tage | 21. Dezember | 1 |

Das Balkendiagramm ist somit rechnerisch nachvollziehbar. Die Erklärung „So oft begann die Periode an diesem Tag“ ist es nicht. Die vergangenen Perioden begannen nicht an diesen Dezemberdaten. Zudem ist die historische Häufigkeit nicht automatisch eine kalibrierte Eintrittswahrscheinlichkeit.

Auch „Fruchtbare Tage vorbei“ ist zu kategorisch. Das nachgestellte „geschätzt“ repariert die große, definitive Aussage nicht ausreichend.

**Drei Verbesserungen für a:**

1. **Zeitraum statt Scheingenauigkeit.** „18.–21. Dezember“ als Hauptaussage, darunter „Voraussichtlich in 4–7 Tagen“. Das konkrete Fenster muss aus dem tatsächlich verwendeten Modell kommen. Ein einzelner riesiger Countdown widerspricht dem Versprechen ehrlicher Schätzungen.
2. **Zyklusband vereinfachen.** Die Beschriftung „fruchtbar (geschätzt)“, die Raute, die gestrichelte Fläche und die zusätzliche Legende sind zusammen zu viel. Auf Heute nur die für den aktuellen Zeitpunkt relevanten Ereignisse darstellen. Die vollständige Erklärung gehört in den Kalender.
3. **Hauptaktion nach Nutzungssituation ändern.** „Periode hat heute begonnen“ ist an den meisten Tagen nicht die Hauptaufgabe. Standardmäßig „Heute eintragen“, nach dem Eintrag „Eintrag bearbeiten“. Periodenbeginn als gut erreichbare separate Aktion.

**Zum Dunkelmodus:** Kein eigener gestalterischer Neustart nötig. Die Farben und Flächen sind überzeugend. Die feine graue Zeitachse und einzelne Sekundärtexte sollten unter schlechten Lichtbedingungen geprüft werden.

### 1.3 Eintragen – Platz 1: a

| Variante | Bewertung |
|---|---|
| **a** | Fast alles ist unmittelbar auswählbar. Das ist bei einem täglich benutzten Tagebuch ein erheblicher Vorteil. Die Unterscheidung zwischen „keine“ und „nicht erfasst“ ist vorbildlich. |
| b | Auf den ersten Blick ruhiger, aber die Kacheln verstecken Auswahlmöglichkeiten. Wer Schmerzen, Stimmung, Ausfluss und Temperatur erfassen möchte, muss voraussichtlich mehrere Unteransichten öffnen. |

[Urteil] Hier würde ich ausdrücklich **nicht** die optisch ruhigere Variante bevorzugen. Das Eingabeformular ist ein Werkzeug. Es muss schnell sein, nicht wie eine Produktpräsentation aussehen.

**Drei Verbesserungen für a:**

1. **Variable Chips statt starrer Fünferreihen.** „Schmier“ ist eine unschöne Verkürzung von „Schmierblutung“. Inhalt vollständig ausschreiben, Chips bei Bedarf umbrechen lassen. Bei großer Schrift auf mehrzeilige Auswahlgruppen oder Listen wechseln.
2. **Schwarzen Speichern-Knopf aus b übernehmen.** Das vereinheitlicht die Hauptaktionen und verbessert den Kontrast erheblich. Ausgewählte Chips zusätzlich mit einem kleinen Häkchen oder einer eindeutigeren Form kennzeichnen.
3. **Kinderwunsch-Bereich funktionaler machen.** „Sichtbar, weil dein Ziel …“ entfernen. Temperaturwert eindeutig als bearbeitbares Feld darstellen, LH-Test zurücksetzbar machen. Beim Wechsel des Datums dürfen ungespeicherte Änderungen nicht still verloren gehen.

Zusätzlich sollte die Auswahl „keine“ bei Schmerzen logisch exklusiv sein. Wer anschließend „Kopf“ auswählt, darf nicht gleichzeitig „keine Schmerzen“ gespeichert haben.

### 1.4 Kalender – Platz 1: a

| Variante | Bewertung |
|---|---|
| **a** | Erwartbare Monatsansicht, gut auffindbare Daten, unmittelbarer Zugang zum Eintrag. Die Kombination aus Fläche, Schraffur, Linie und Raute ist sinnvoller als vier zusätzliche Farben. |
| b | Visuell der eigenständigste Entwurf der gesamten Serie. Als Standardkalender jedoch ungeeignet: Ein konkretes Datum zu finden oder einen vergangenen Eintrag nachzutragen ist unnötig schwierig. |

[Sicher] In Kalender a reicht die schraffierte Markierung vom 18. bis zum 22. Dezember. Darunter steht „Periode ca. 18.–20. Dez.“. Das kann ein geschätztes Startfenster gegenüber einer erwarteten Blutungsdauer sein. Der Bildschirm erklärt diese Unterscheidung aber nicht.

[Sicher] In Kalender b passt die Position des schwarzen Heute-Strichs auf der abgebildeten Skala nicht plausibel zu „Tag 24“. Solche Abweichungen sind bei einer Gesundheits-App gravierender als eine etwas zu große Karte.

**Drei Verbesserungen für a:**

1. **Startfenster und Blutungsdauer eindeutig trennen.** Beispielsweise „Beginn voraussichtlich 18.–21. Dez.“ und separat die erwartete Dauer. Keine identische Schraffur für zwei unterschiedliche Bedeutungen.
2. **Detailansicht priorisieren.** Nach der Auswahl eines Tages zuerst den Eintrag und die Bearbeitungsmöglichkeit zeigen. „Was kommt“ kompakter darstellen oder einklappbar machen.
3. **Die Zyklusansicht aus b behalten – aber als zweiten Modus.** „Monat | Zyklen“ ist sinnvoll. Alle Balken müssen dieselbe mathematisch korrekte Tagesachse verwenden, einschließlich längerer und unregelmäßiger Zyklen.

**Kalender b würde ich nicht wegwerfen.** Er enthält eine der wenigen Ideen, die dieser App langfristig ein eigenes visuelles Gesicht geben könnten.

### 1.5 Verlauf – Platz 1: b

| Variante | Bewertung |
|---|---|
| a | Gute Detailtiefe, insbesondere die Beschwerden. Die Tabelle mit vier Spalten wirkt jedoch wie ein verkleinertes Arbeitsblatt. Der kleine Balkenschmuck neben dem Durchschnitt erklärt zu wenig. |
| **b** | Die sechs abgeschlossenen Zyklen lassen sich unmittelbar vergleichen. Die Darstellung von Periode innerhalb der Zykluslänge ist verständlich und produktbezogen. |

[Sicher] Der Durchschnitt der dargestellten sechs Zykluslängen beträgt rund 28,17 Tage. Die gerundete Anzeige 28 Tage ist plausibel.

**Drei Verbesserungen für b:**

1. **Die drei Kennzahlenkarten zu einem zusammenhängenden Kopfbereich verdichten.** Durchschnitt, Spannweite und Periodendauer gehören zusammen. Drei gleichwertige Karten sind einer der stärksten generischen Dashboard-Eindrücke der Serie.
2. **Periodendauer exakt ablesbar machen.** Die korallfarbene Teilstrecke sieht gut aus, aber vier, fünf und sechs Tage sind visuell schwer zu unterscheiden. Zusätzlich die tatsächliche Dauer angeben oder beim Antippen direkt anzeigen.
3. **Beschwerden aus a übernehmen, PDF zurückstufen.** Der Verlauf sollte zuerst helfen, wiederkehrende Muster zu erkennen. Ein Arztbericht ist eine wichtige, aber normalerweise nicht tägliche Aktion. Er verdient nicht automatisch den größten schwarzen Knopf.

Mein bevorzugter Verlauf kombiniert **die Vergleichbarkeit von b mit der inhaltlichen Tiefe von a**.

### 1.6 Ich – Platz 1: a

| Variante | Bewertung |
|---|---|
| **a** | Vertraute iOS-Einstellungsstruktur, klare Gruppen, getrennte Informationen für Zyklus und Periode. Funktioniert auch ohne spektakuläres Markendesign. |
| b | Der Datenschutzblock ist grundsätzlich eine gute Idee. Die drei Kennzahlen wiederholen jedoch den Verlauf und verlängern die Seite ohne ausreichenden Nutzen. |

Der Datenschutztext ist in beiden Varianten problematisch.

[Sicher] „Nur auf diesem iPhone“, „keine Cloud“ und gleichzeitig „in deiner eigenen Geräte-Sicherung“ sind nicht ohne Weiteres miteinander vereinbar.

[Gedächtnis] iPhone-Gerätesicherungen können abhängig von den Einstellungen über iCloud erfolgen. Ob die App-Daten darin enthalten sind, hängt von der technischen Implementierung ab.

**Drei Verbesserungen für a:**

1. **Vertrauensargument nach oben verschieben**, aber nur als kurze, überprüfbare Aussage: etwa „Kein Konto. Keine Übertragung an unsere Server.“ – sofern technisch zutreffend. Keine zusätzliche Statistik.
2. **Sicherung verständlich erklären.** Was geschieht bei Geräteverlust? Was beim Wechsel des iPhones? Was ist in einem Backup enthalten? Das ist für eine lokale Tagebuch-App keine Nebensache.
3. **Löschen klar absichern.** Die getrennte Zeile aus a behalten, mit verständlicher Bestätigung und genauer Erklärung, welche Daten entfernt werden. Koralle allein darf die gefährliche Aktion nicht kennzeichnen.

### 1.7 Gesamtansicht und Designstandard

| Kriterium des Standards | Urteil |
|---|---|
| Weiß, kühles Grau, viel Weißraum | Erfüllt |
| Moderne Systemtypografie | Optisch erfüllt; die tatsächlich verwendete Schriftdatei ist anhand der Bilder nicht überprüfbar |
| Eine Akzentfarbe | Erfüllt |
| Feine Linien-Symbole | Überwiegend erfüllt |
| Ein Pillen-Hauptknopf | Formal häufig erfüllt, funktional nicht konsequent |
| Keine verbotenen Retro- oder Erdtöne | Erfüllt |
| Einheitliches Erscheinungsbild | Gut |
| Wiedererkennbare eigene Marke | Erst teilweise erreicht |
| Acht Sprachen und große Schrift | Noch nicht überzeugend nachgewiesen |

**[Urteil] Gesamtwirkung der Übersicht: 80/100.**

Der wichtigste Widerspruch zum Standard: Eine App wird nicht dadurch modern und hochwertig, dass man möglichst viele Inhalte auf weiße, abgerundete Karten setzt. Die beste eigene Idee sind die zeitlichen Darstellungen. Genau dort sollte die gestalterische Arbeit konzentriert werden.

---

## 2. Blindtest Standard

Das ist ein visueller Ersteindruck anhand der gelieferten Bilder, kein unabhängiger Test mit Personen, die weder Auftrag noch Vergleichsprodukte kennen.

| Frage | Antwort | Begründung |
|---|---|---|
| **(a) Wirkt das leicht, modern, hochwertig wie eine aktuelle Spitzen-App?** | **Ja.** | Die helle Oberfläche, Typografie, großzügigen Ränder und zurückhaltende Farbgebung vermitteln einen professionellen Ersteindruck. Im Detail fehlen noch Präzision und Hierarchie einer wirklichen Spitzen-App. |
| **(b) Wirkt es eindeutig wie ein menschliches Design-Studio statt KI-/Claude-/ChatGPT-Standard?** | **Nein.** | Besonders Heute b, Eintragen b und Verlauf b besitzen typische generische Kartenkompositionen. Die Entwürfe sind wesentlich besser als ein beliebiger KI-Erstentwurf, aber noch nicht unverwechselbar. |
| **(c) Ähnelt es Flo zu sehr?** | **Nein.** | Der prägende rosa Zykluskreis fehlt. Die horizontale Zeitdarstellung, schwarze Hauptaktion, sachliche Typografie und datenorientierte Gestaltung ergeben eine ausreichend andere visuelle Richtung. |

[Gedächtnis] Der Flo-Vergleich bezieht sich auf die bekannte visuelle Grundrichtung und das im Auftrag genannte Kreismotiv, nicht auf eine live überprüfte aktuelle Flo-Version. Aus einem Screenshot lässt sich außerdem nicht zuverlässig bestimmen, ob sein Urheber ein Mensch oder ein KI-System war.

### Was konkret nach KI-Standard aussieht

| Gestaltungsmuster | Wo vorhanden | Bessere Lösung |
|---|---|---|
| Drei gleichwertige Statistik-Kacheln | Verlauf b, Ich b | Eine redaktionell priorisierte Aussage mit ergänzenden Werten |
| Kleine Kacheln mit Überschrift, Wert und Untertext | Heute b, Eintragen b | Nur verwenden, wenn die Kacheln tatsächlich unterschiedliche Interaktionen ermöglichen |
| Große Zahl ohne ausreichende Einordnung | Heute a/b | Zeitraum und Unsicherheit als Hauptinformation |
| Dekoratives Mini-Diagramm | Verlauf a | Echtes Diagramm mit verständlicher Bedeutung oder entfernen |
| Erklärungen über die eigene Benutzeroberfläche | Eintragen a/b | Verständliche Bedienung statt „tippen zum Ändern“ und „sichtbar, weil …“ |
| Jede Information in einer separaten Karte | Mehrere Bildschirme | Karten nur für semantisch zusammengehörige Bereiche |
| Überall ein besonders auffälliger Hauptknopf | Heute, Verlauf b | Hierarchie aus der tatsächlichen Nutzung ableiten |

### Was nach einem guten menschlichen Produktteam aussieht

- Die Unterscheidung zwischen fehlenden Angaben und ausdrücklich verneinten Symptomen.
- Die visuelle Trennung zwischen dokumentierter und erwarteter Periode.
- Der Ausschluss laufender Zyklen aus abgeschlossenen Statistiken.
- Die horizontale Darstellung mehrerer Zyklen.
- Die Konzentration auf reale Einträge statt dekorativer Illustrationen.
- Die ruhige und glaubwürdige Dunkelvariante.

**Meine Empfehlung für die Markenidentität: Nicht „weiß und Koralle“ als Alleinstellungsmerkmal betrachten, sondern das Zykluslineal.**

Eine wiederkehrende, exakt skalierte horizontale Darstellung von Zeit, Beobachtungen und Schätzungen könnte diese App auf Heute, Kalender und Verlauf verbinden. Nicht noch ein eigenes Maskottchen, kein neuer Kreis, keine zusätzliche Farbe.

---

## 3. Eigener Vorschlag

### 3.1 Heute – „Wann ungefähr?“

Ich würde den Bildschirm gegenüber beiden Varianten vereinfachen.

- **Hauptinformation:** erwartetes Zeitfenster statt eines übergroßen einzelnen Tages.
- **Eigenes Gestaltungselement:** ein wiederverwendbares Datumslineal mit schraffiertem Schätzbereich.
- **Tagebuch:** unmittelbar sichtbar, was heute tatsächlich dokumentiert wurde.
- **Hauptaktion:** abhängig davon, ob bereits ein Eintrag vorhanden ist.
- **Navigation:** vier Ziele und eine kontextbezogene Hauptaktion statt eines zusätzlichen konkurrierenden Plus-Knopfs.

Die Beispieldaten verwenden die sechs Zykluslängen aus Verlauf b. Der Zeitraum ist eine illustrative Fortschreibung dieser Längen, kein validiertes medizinisches Vorhersagemodell.

**Statischer Entwurf, 390 × 844 px:**

```html
<div style="width:390px;height:844px;box-sizing:border-box;position:relative;overflow:hidden;background:#F6F6F6;color:#111111;font-family:-apple-system,BlinkMacSystemFont,sans-serif;-webkit-font-smoothing:antialiased;font-variant-numeric:tabular-nums;">
  <div style="height:48px;display:flex;align-items:center;justify-content:space-between;padding:0 30px 0 38px;box-sizing:border-box;">
    <span style="font-size:16px;font-weight:650;">9:41</span>
    <svg width="69" height="17" viewBox="0 0 69 17" fill="none" aria-hidden="true">
      <rect x="0" y="9" width="3" height="6" rx="1" fill="#111111"/>
      <rect x="5" y="6" width="3" height="9" rx="1" fill="#111111"/>
      <rect x="10" y="3" width="3" height="12" rx="1" fill="#111111"/>
      <rect x="15" y="0" width="3" height="15" rx="1" fill="#111111"/>
      <path d="M25 5Q33 -1 41 5M28 8Q33 4 38 8M31 11Q33 9.5 35 11" stroke="#111111" stroke-width="2" stroke-linecap="round"/>
      <circle cx="33" cy="13.5" r="1.4" fill="#111111"/>
      <rect x="46" y="2" width="20" height="12" rx="3" stroke="#888888"/>
      <rect x="48" y="4" width="16" height="8" rx="1.5" fill="#111111"/>
      <path d="M68 6V10" stroke="#888888" stroke-width="2"/>
    </svg>
  </div>

  <div style="padding:13px 24px 18px;">
    <div style="font-size:15px;line-height:20px;color:#626262;">Montag, 14. Dezember</div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:3px;">
      <div style="font-size:35px;line-height:42px;font-weight:700;letter-spacing:-1.3px;">Heute</div>
      <div style="display:flex;align-items:center;gap:7px;font-size:15px;font-weight:550;">
        <span style="width:8px;height:8px;background:#F2655A;border-radius:50%;"></span>
        Zyklustag 24
      </div>
    </div>
  </div>

  <div style="margin:0 16px;padding:21px 19px 19px;background:#FFFFFF;border:1px solid #EEEEEE;border-radius:23px;box-sizing:border-box;">
    <div style="display:flex;align-items:center;justify-content:space-between;">
      <div style="font-size:16px;line-height:21px;font-weight:550;">Geschätzter Periodenbeginn</div>
      <svg width="19" height="19" viewBox="0 0 20 20" fill="none" stroke="#686868" stroke-width="1.4" aria-label="Information zur Schätzung">
        <circle cx="10" cy="10" r="8"/>
        <path d="M10 9V14" stroke-linecap="round"/>
        <circle cx="10" cy="6" r=".9" fill="#686868" stroke="none"/>
      </svg>
    </div>
    <div style="font-size:35px;line-height:44px;font-weight:650;letter-spacing:-1.2px;margin-top:7px;">18.–21. Dezember</div>
    <div style="font-size:16px;line-height:22px;color:#5C5C5C;margin-top:2px;">Voraussichtlich in 4–7 Tagen</div>

    <svg width="100%" height="85" viewBox="0 0 318 85" style="display:block;margin-top:15px;overflow:visible;font-family:inherit;" role="img" aria-label="Heute ist der 14. Dezember. Geschätzter Beginn zwischen dem 18. und 21. Dezember.">
      <defs>
        <pattern id="today-window" patternUnits="userSpaceOnUse" width="6" height="6" patternTransform="rotate(40)">
          <rect width="6" height="6" fill="#FDEDEB"/>
          <path d="M0 0V6" stroke="#F2655A" stroke-width="2"/>
        </pattern>
      </defs>
      <g font-size="12" fill="#626262" text-anchor="middle">
        <text x="19" y="13">Mo</text>
        <text x="59" y="13">Di</text>
        <text x="99" y="13">Mi</text>
        <text x="139" y="13">Do</text>
        <text x="179" y="13">Fr</text>
        <text x="219" y="13">Sa</text>
        <text x="259" y="13">So</text>
        <text x="299" y="13">Mo</text>
      </g>
      <rect x="160" y="22" width="158" height="36" rx="12" fill="#FDEDEB"/>
      <circle cx="19" cy="40" r="17" fill="#111111"/>
      <g font-size="17" text-anchor="middle" font-weight="500" fill="#111111">
        <text x="19" y="46" fill="#FFFFFF">14</text>
        <text x="59" y="46">15</text>
        <text x="99" y="46">16</text>
        <text x="139" y="46">17</text>
        <text x="179" y="46">18</text>
        <text x="219" y="46">19</text>
        <text x="259" y="46">20</text>
        <text x="299" y="46">21</text>
      </g>
      <path d="M19 71H299" stroke="#DDDDDD" stroke-width="2" stroke-linecap="round"/>
      <path d="M19 65V77" stroke="#111111" stroke-width="2" stroke-linecap="round"/>
      <rect x="161" y="66" width="155" height="10" rx="5" fill="url(#today-window)" stroke="#F2655A" stroke-width="1"/>
    </svg>

    <div style="font-size:14px;line-height:20px;color:#565656;margin-top:9px;">
      Grundlage: 6 Zyklen mit 27–30 Tagen.<br>
      Die Periode kann auch früher oder später beginnen.
    </div>
    <div style="font-size:13px;line-height:18px;font-weight:550;color:#565656;margin-top:8px;">Nicht zur Verhütung geeignet.</div>
  </div>

  <div style="margin:16px 16px 0;padding:18px 19px 16px;background:#FFFFFF;border:1px solid #EEEEEE;border-radius:23px;box-sizing:border-box;">
    <div style="display:flex;align-items:center;justify-content:space-between;">
      <div style="font-weight:650;font-size:18px;line-height:24px;letter-spacing:-.3px;">Dein Eintrag</div>
      <div style="font-size:14px;color:#626262;">6 Angaben</div>
    </div>
    <div style="display:flex;align-items:center;gap:11px;margin-top:15px;">
      <svg width="20" height="22" viewBox="0 0 20 22" fill="none" stroke="#555555" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
        <path d="M10 2C7 6 3.5 10 3.5 14A6.5 6.5 0 0 0 16.5 14C16.5 10 13 6 10 2Z"/>
        <path d="M7 14H13"/>
      </svg>
      <span style="font-size:16px;line-height:22px;">Keine Blutung</span>
    </div>
    <div style="display:flex;align-items:center;gap:11px;margin-top:11px;">
      <svg width="20" height="22" viewBox="0 0 20 22" fill="none" stroke="#555555" stroke-width="1.5" stroke-linecap="round" aria-hidden="true">
        <circle cx="10" cy="11" r="8"/>
        <path d="M7 9V9.5M13 9V9.5M6.5 15Q10 11.5 13.5 15"/>
      </svg>
      <span style="font-size:15px;line-height:22px;">Kopfschmerzen, gereizt, cremiger Ausfluss</span>
    </div>
    <div style="display:flex;align-items:center;gap:11px;margin-top:11px;">
      <svg width="20" height="22" viewBox="0 0 20 22" fill="none" stroke="#555555" stroke-width="1.5" stroke-linecap="round" aria-hidden="true">
        <path d="M7.5 13V4A2.5 2.5 0 0 1 12.5 4V13A4.5 4.5 0 1 1 7.5 13Z"/>
        <path d="M10 7V16"/>
        <circle cx="10" cy="16" r="1.7" fill="#555555"/>
      </svg>
      <span style="font-size:16px;line-height:22px;">36,58 °C · LH-Test negativ</span>
    </div>
    <div style="height:1px;background:#ECECEC;margin:16px 0 12px;"></div>
    <div style="display:flex;align-items:center;justify-content:space-between;font-size:15px;font-weight:550;line-height:22px;">
      <span>Frühere Einträge ansehen</span>
      <svg width="10" height="16" viewBox="0 0 10 16" fill="none" stroke="#777777" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
        <path d="M2 2L8 8L2 14"/>
      </svg>
    </div>
  </div>

  <div style="position:absolute;bottom:99px;left:24px;right:24px;">
    <div style="height:38px;display:flex;align-items:center;justify-content:center;gap:8px;font-size:15px;font-weight:550;margin-bottom:6px;">
      <svg width="17" height="19" viewBox="0 0 17 19" fill="none" stroke="#111111" stroke-width="1.5" stroke-linejoin="round" aria-hidden="true">
        <path d="M8.5 1.5C6 5 2.5 9 2.5 12A6 6 0 0 0 14.5 12C14.5 9 11 5 8.5 1.5Z"/>
      </svg>
      Periodenbeginn eintragen
    </div>
    <div style="height:54px;display:flex;align-items:center;justify-content:center;gap:10px;background:#111111;color:#FFFFFF;border-radius:27px;font-size:17px;font-weight:600;">
      <svg width="19" height="19" viewBox="0 0 20 20" fill="none" stroke="#FFFFFF" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
        <path d="M3 17L4 12L14 2Q15 1 16 2L18 4Q19 5 18 6L8 16Z"/>
        <path d="M12 4L16 8"/>
      </svg>
      Eintrag bearbeiten
    </div>
  </div>

  <div style="position:absolute;bottom:0;left:0;right:0;height:82px;background:#FFFFFF;border-top:1px solid #E8E8E8;">
    <div style="display:flex;justify-content:space-around;padding:10px 10px 0;">
      <div style="width:80px;display:flex;flex-direction:column;align-items:center;gap:4px;font-size:11px;font-weight:600;">
        <svg width="25" height="25" viewBox="0 0 26 26" fill="none" stroke="#111111" stroke-width="1.7" stroke-linejoin="round" aria-hidden="true">
          <path d="M13 2C10 7 5 12 5 16A8 8 0 0 0 21 16C21 12 16 7 13 2Z"/>
          <circle cx="13" cy="16" r="3" fill="#F2655A" stroke="none"/>
        </svg>
        Heute
      </div>
      <div style="width:80px;display:flex;flex-direction:column;align-items:center;gap:4px;font-size:11px;color:#626262;">
        <svg width="25" height="25" viewBox="0 0 26 26" fill="none" stroke="#626262" stroke-width="1.6" stroke-linecap="round" aria-hidden="true">
          <rect x="3" y="5" width="20" height="18" rx="4"/>
          <path d="M3 11H23M8 3V7M18 3V7"/>
        </svg>
        Kalender
      </div>
      <div style="width:80px;display:flex;flex-direction:column;align-items:center;gap:4px;font-size:11px;color:#626262;">
        <svg width="25" height="25" viewBox="0 0 26 26" fill="none" stroke="#626262" stroke-width="1.8" stroke-linecap="round" aria-hidden="true">
          <path d="M5 21V14M10 21V5M16 21V10M21 21V13"/>
        </svg>
        Verlauf
      </div>
      <div style="width:80px;display:flex;flex-direction:column;align-items:center;gap:4px;font-size:11px;color:#626262;">
        <svg width="25" height="25" viewBox="0 0 26 26" fill="none" stroke="#626262" stroke-width="1.6" stroke-linecap="round" aria-hidden="true">
          <circle cx="13" cy="8" r="5"/>
          <path d="M4 23C4 14 22 14 22 23"/>
        </svg>
        Ich
      </div>
    </div>
    <div style="position:absolute;bottom:8px;left:128px;width:134px;height:5px;border-radius:3px;background:#111111;"></div>
  </div>
</div>
```

**Warum ich diesen Entwurf bevorzuge:**

Der Bildschirm beantwortet in absteigender Wichtigkeit vier Fragen:

1. Wann beginnt meine nächste Periode ungefähr?
2. Wie verlässlich ist diese Einschätzung?
3. Was habe ich heute bereits eingetragen?
4. Wie kann ich das ändern?

Die Fruchtbarkeit wird nicht dauerhaft als zusätzliche Prognose eingeblendet. Im Kinderwunschmodus würde ich während eines relevanten geschätzten Zeitraums eine entsprechende kontextbezogene Information anstelle nachrangiger Inhalte zeigen. Das System sollte nicht jeden Tag jede mathematisch verfügbare Schätzung präsentieren.

### 3.2 Verlauf – „Wie unterschiedlich sind meine Zyklen?“

Hier würde ich stärker von beiden Vorlagen abweichen.

Die sechs nahezu gleich langen Balken aus Verlauf b sehen gut aus, machen aber Unterschiede von einem Tag schwer erkennbar. Mein Entwurf verwendet ein **Vergleichslineal mit einzelnen Tagespositionen**. Es ist kein abgeschnittenes Balkendiagramm: Die Position jedes Punktes bezeichnet eine konkrete Zykluslänge.

- Jede abgeschlossene Zykluslänge ist exakt ablesbar.
- Die Periodendauer steht separat daneben.
- Der laufende Zyklus ist sichtbar, aber nicht statistisch eingerechnet.
- Beschwerden erhalten einen eigenständigen Bereich.
- Der PDF-Bericht bleibt erreichbar, ist aber nicht die dominante Handlung.

**Statischer Entwurf, 390 × 844 px:**

```html
<div style="width:390px;height:844px;box-sizing:border-box;position:relative;overflow:hidden;background:#F6F6F6;color:#111111;font-family:-apple-system,BlinkMacSystemFont,sans-serif;-webkit-font-smoothing:antialiased;font-variant-numeric:tabular-nums;">
  <div style="height:48px;display:flex;align-items:center;justify-content:space-between;padding:0 30px 0 38px;box-sizing:border-box;">
    <span style="font-size:16px;font-weight:650;">9:41</span>
    <svg width="69" height="17" viewBox="0 0 69 17" fill="none" aria-hidden="true">
      <rect x="0" y="9" width="3" height="6" rx="1" fill="#111111"/>
      <rect x="5" y="6" width="3" height="9" rx="1" fill="#111111"/>
      <rect x="10" y="3" width="3" height="12" rx="1" fill="#111111"/>
      <rect x="15" y="0" width="3" height="15" rx="1" fill="#111111"/>
      <path d="M25 5Q33 -1 41 5M28 8Q33 4 38 8M31 11Q33 9.5 35 11" stroke="#111111" stroke-width="2" stroke-linecap="round"/>
      <circle cx="33" cy="13.5" r="1.4" fill="#111111"/>
      <rect x="46" y="2" width="20" height="12" rx="3" stroke="#888888"/>
      <rect x="48" y="4" width="16" height="8" rx="1.5" fill="#111111"/>
      <path d="M68 6V10" stroke="#888888" stroke-width="2"/>
    </svg>
  </div>

  <div style="display:flex;align-items:center;justify-content:space-between;padding:12px 24px 17px;">
    <div style="font-size:35px;line-height:43px;font-weight:700;letter-spacing:-1.3px;">Verlauf</div>
    <div style="display:flex;align-items:center;gap:7px;font-size:15px;font-weight:550;">
      <svg width="18" height="21" viewBox="0 0 18 21" fill="none" stroke="#111111" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
        <path d="M3 1.5H11L16 6.5V19.5H3Z"/>
        <path d="M11 1.5V6.5H16M6 11H13M6 15H11"/>
      </svg>
      Bericht
    </div>
  </div>

  <div style="margin:0 16px;padding:19px 19px 16px;background:#FFFFFF;border:1px solid #EEEEEE;border-radius:23px;box-sizing:border-box;">
    <div style="font-size:15px;font-weight:550;line-height:21px;color:#565656;">6 abgeschlossene Zyklen</div>
    <div style="display:flex;align-items:baseline;gap:7px;margin-top:5px;">
      <span style="font-size:24px;font-weight:400;color:#646464;">Ø</span>
      <span style="font-size:45px;line-height:52px;font-weight:600;letter-spacing:-1.8px;">28</span>
      <span style="font-size:23px;font-weight:500;letter-spacing:-.5px;">Tage</span>
      <span style="margin-left:auto;font-size:15px;color:#555555;">27–30 Tage</span>
    </div>
    <div style="height:1px;background:#EBEBEB;margin:15px 0 16px;"></div>

    <div style="display:flex;align-items:center;justify-content:space-between;font-size:13px;color:#606060;font-weight:500;">
      <span style="width:70px;">Beginn</span>
      <span style="width:179px;text-align:center;">Zykluslänge in Tagen</span>
      <span style="width:69px;text-align:right;">Periode</span>
    </div>

    <svg width="100%" height="246" viewBox="0 0 318 246" style="display:block;margin-top:7px;font-family:inherit;" role="img" aria-label="Zykluslängen: 24. Oktober 28 Tage, 27. September 27 Tage, 28. August 30 Tage, 30. Juli 29 Tage, 3. Juli 27 Tage und 5. Juni 28 Tage.">
      <g font-size="13" font-weight="500" fill="#626262" text-anchor="middle">
        <text x="94" y="15">27</text>
        <text x="138" y="15">28</text>
        <text x="182" y="15">29</text>
        <text x="226" y="15">30</text>
      </g>
      <g stroke="#E4E4E4" stroke-width="1" stroke-dasharray="2 5">
        <path d="M94 24V237"/>
        <path d="M138 24V237"/>
        <path d="M182 24V237"/>
        <path d="M226 24V237"/>
      </g>
      <g stroke="#EFEFEF" stroke-width="1">
        <path d="M0 61H318"/>
        <path d="M0 97H318"/>
        <path d="M0 133H318"/>
        <path d="M0 169H318"/>
        <path d="M0 205H318"/>
      </g>
      <g font-size="15" fill="#222222">
        <text x="0" y="48">24. Okt.</text>
        <text x="0" y="84">27. Sep.</text>
        <text x="0" y="120">28. Aug.</text>
        <text x="0" y="156">30. Juli</text>
        <text x="0" y="192">3. Juli</text>
        <text x="0" y="228">5. Juni</text>
      </g>
      <g fill="#D0D0D0">
        <circle cx="94" cy="43" r="2.4"/>
        <circle cx="182" cy="43" r="2.4"/>
        <circle cx="226" cy="43" r="2.4"/>
        <circle cx="138" cy="79" r="2.4"/>
        <circle cx="182" cy="79" r="2.4"/>
        <circle cx="226" cy="79" r="2.4"/>
        <circle cx="94" cy="115" r="2.4"/>
        <circle cx="138" cy="115" r="2.4"/>
        <circle cx="182" cy="115" r="2.4"/>
        <circle cx="94" cy="151" r="2.4"/>
        <circle cx="138" cy="151" r="2.4"/>
        <circle cx="226" cy="151" r="2.4"/>
        <circle cx="138" cy="187" r="2.4"/>
        <circle cx="182" cy="187" r="2.4"/>
        <circle cx="226" cy="187" r="2.4"/>
        <circle cx="94" cy="223" r="2.4"/>
        <circle cx="182" cy="223" r="2.4"/>
        <circle cx="226" cy="223" r="2.4"/>
      </g>
      <g fill="#FDEDEB" stroke="#F2655A" stroke-width="1">
        <circle cx="138" cy="43" r="14"/>
        <circle cx="94" cy="79" r="14"/>
        <circle cx="226" cy="115" r="14"/>
        <circle cx="182" cy="151" r="14"/>
        <circle cx="94" cy="187" r="14"/>
        <circle cx="138" cy="223" r="14"/>
      </g>
      <g text-anchor="middle" font-size="13" font-weight="650" fill="#111111">
        <text x="138" y="48">28</text>
        <text x="94" y="84">27</text>
        <text x="226" y="120">30</text>
        <text x="182" y="156">29</text>
        <text x="94" y="192">27</text>
        <text x="138" y="228">28</text>
      </g>
      <g font-size="14" fill="#444444" text-anchor="end">
        <text x="318" y="48">5 Tage</text>
        <text x="318" y="84">5 Tage</text>
        <text x="318" y="120">6 Tage</text>
        <text x="318" y="156">4 Tage</text>
        <text x="318" y="192">5 Tage</text>
        <text x="318" y="228">5 Tage</text>
      </g>
    </svg>

    <div style="display:flex;align-items:center;gap:9px;padding:12px 0 0;border-top:1px solid #EBEBEB;font-size:14px;line-height:20px;color:#555555;">
      <span style="width:8px;height:8px;border:1.5px solid #666666;border-radius:50%;box-sizing:border-box;"></span>
      <span>Aktuell: Tag 24 · seit 21. November</span>
    </div>
  </div>

  <div style="margin:14px 16px 0;padding:17px 19px;background:#FFFFFF;border:1px solid #EEEEEE;border-radius:23px;box-sizing:border-box;">
    <div style="display:flex;align-items:center;justify-content:space-between;">
      <span style="font-size:17px;font-weight:650;letter-spacing:-.25px;line-height:22px;">Vor der Periode</span>
      <svg width="9" height="15" viewBox="0 0 10 16" fill="none" stroke="#777777" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
        <path d="M2 2L8 8L2 14"/>
      </svg>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:12px;font-size:15px;line-height:21px;">
      <span>Brustspannen</span>
      <span style="color:#555555;">In 4 von 6 Zyklen erfasst</span>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:7px;font-size:15px;line-height:21px;">
      <span>Kopfschmerzen</span>
      <span style="color:#555555;">In 3 von 6 Zyklen erfasst</span>
    </div>
  </div>

  <div style="position:absolute;left:24px;right:24px;bottom:100px;height:54px;display:flex;align-items:center;justify-content:center;gap:9px;background:#111111;color:#FFFFFF;border-radius:27px;font-size:17px;font-weight:600;">
    <svg width="20" height="20" viewBox="0 0 22 22" fill="none" stroke="#FFFFFF" stroke-width="1.6" stroke-linecap="round" aria-hidden="true">
      <circle cx="9" cy="9" r="6.5"/>
      <path d="M14 14L20 20"/>
    </svg>
    Einträge durchsuchen
  </div>

  <div style="position:absolute;bottom:0;left:0;right:0;height:82px;background:#FFFFFF;border-top:1px solid #E8E8E8;">
    <div style="display:flex;justify-content:space-around;padding:10px 10px 0;">
      <div style="width:80px;display:flex;flex-direction:column;align-items:center;gap:4px;font-size:11px;color:#626262;">
        <svg width="25" height="25" viewBox="0 0 26 26" fill="none" stroke="#626262" stroke-width="1.6" stroke-linejoin="round" aria-hidden="true">
          <path d="M13 2C10 7 5 12 5 16A8 8 0 0 0 21 16C21 12 16 7 13 2Z"/>
        </svg>
        Heute
      </div>
      <div style="width:80px;display:flex;flex-direction:column;align-items:center;gap:4px;font-size:11px;color:#626262;">
        <svg width="25" height="25" viewBox="0 0 26 26" fill="none" stroke="#626262" stroke-width="1.6" stroke-linecap="round" aria-hidden="true">
          <rect x="3" y="5" width="20" height="18" rx="4"/>
          <path d="M3 11H23M8 3V7M18 3V7"/>
        </svg>
        Kalender
      </div>
      <div style="width:80px;display:flex;flex-direction:column;align-items:center;gap:4px;font-size:11px;font-weight:600;">
        <svg width="25" height="25" viewBox="0 0 26 26" fill="none" stroke="#111111" stroke-width="1.9" stroke-linecap="round" aria-hidden="true">
          <path d="M5 21V14M16 21V10M21 21V13"/>
          <path d="M10 21V5" stroke="#F2655A" stroke-width="2.6"/>
        </svg>
        Verlauf
      </div>
      <div style="width:80px;display:flex;flex-direction:column;align-items:center;gap:4px;font-size:11px;color:#626262;">
        <svg width="25" height="25" viewBox="0 0 26 26" fill="none" stroke="#626262" stroke-width="1.6" stroke-linecap="round" aria-hidden="true">
          <circle cx="13" cy="8" r="5"/>
          <path d="M4 23C4 14 22 14 22 23"/>
        </svg>
        Ich
      </div>
    </div>
    <div style="position:absolute;bottom:8px;left:128px;width:134px;height:5px;border-radius:3px;background:#111111;"></div>
  </div>
</div>
```

**Grenzen meines eigenen Vorschlags:**

- Das Vergleichslineal funktioniert besonders gut bei einer überschaubaren Spannweite. Bei deutlich unregelmäßigeren Zyklen würde ich auf eine skalierte Punktdarstellung mit ausgewählten Achsenwerten und explizitem Zahlenwert wechseln.
- Die vier statt fünf Navigationspunkte sind eine bewusste Produkthypothese. Falls sich zeigt, dass viele Personen direkt aus Verlauf oder Ich einen neuen Eintrag beginnen, würde ich die zentrale Eingabeaktion beibehalten.
- „Einträge durchsuchen“ ist eine vorgeschlagene Funktion. Falls sie nicht vorgesehen ist, wäre eine normale Navigation zu den vollständigen Einträgen angemessener als ein künstlich erzwungener Hauptknopf.
- Beide HTML-Entwürfe sind statische Designstudien für die angeforderte Größe. Die feste Positionierung ist keine Empfehlung für die native Implementierung. Dynamic Type, andere Bildschirmgrößen und Übersetzungen benötigen adaptive, scrollbare Layouts. Die Entwürfe wurden hier nicht in einem Browser gerendert.

---

## 4. Einwände hoch/mittel/niedrig

### 4.1 Hoch – vor einer Freigabe lösen

| Nr. | Einwand | Befund und erforderliche Änderung |
|---|---|---|
| H1 | **Scheingenauigkeit der Prognose** | [Sicher] „In 4 Tagen“ dominiert die unsicherere Zeitspanne. [Urteil] Zeitraum visuell priorisieren. Die Schätzmethode muss festlegen, wann überhaupt ein belastbarer Zeitraum angezeigt werden kann. |
| H2 | **Unterschiedliche Prognosen zwischen Bildschirmen** | [Sicher] 18.–20. Dez., 18.–21. Dez. und Schraffur bis 22. Dez. sind nicht eindeutig aufeinander abgestimmt. Eine gemeinsame Datenquelle und eindeutige Begriffe für Beginn, Dauer und Schätzfenster verwenden. |
| H3 | **Zu definitive Fruchtbarkeitsaussagen** | [Sicher] „Fruchtbare Tage vorbei“ kann als Tatsachenfeststellung gelesen werden. Besser „Geschätztes Fenster: 2.–7. Dez.“. Keine Darstellung, die garantiert unfruchtbare Tage suggeriert. |
| H4 | **Falsch erklärte historische Häufigkeiten** | [Sicher] Das Histogramm von Heute b überträgt vergangene Zykluslängen auf künftige Daten. Die Beschriftung beschreibt stattdessen tatsächliche historische Kalenderdaten. Entfernen oder korrekt erklären. |
| H5 | **Kontrast der Akzentfarbe** | [Sicher] Koralle `#F2655A` auf Weiß erreicht rechnerisch nur rund 3,10:1. Für zahlreiche normale Texte, Links und den weißen Speichern-Text ist das problematisch. |
| H6 | **Datenverlust und missverständliches Datenschutzversprechen** | [Gedächtnis] Gerätesicherung und „keine Cloud“ können einander widersprechen. Tatsächliches Backup-Verhalten, Wiederherstellung, Export und Datenlöschung prüfen, dann die Texte formulieren. |
| H7 | **Große Schrift und acht Sprachen** | [Urteil] Besonders Eintragen a, Kalender a und Verlauf a sind zu eng. Flexible Höhen, Umbruch, alternative Listenansichten und reale Tests mit sämtlichen Übersetzungen sind notwendig. |
| H8 | **Fehlende Daten werden potenziell als negative Beobachtung interpretiert** | [Sicher] Im Eingabeformular wird der Unterschied erklärt, bei der Beschwerdestatistik nicht. „In 4 von 6 Zyklen erfasst“ bedeutet nicht zwangsläufig „in den anderen 2 nicht vorhanden“. |
| H9 | **Fehlende Entwürfe für unzureichende Daten** | [Urteil] Der gezeigte Idealfall darf nicht das Datenmodell bestimmen. Es braucht Zustände für den ersten Zyklus, fehlende Einträge, unregelmäßige Verläufe und Zeiträume ohne sinnvolle Schätzung. |

#### Der Farbkonflikt ist objektiv lösbar

Die folgende Tabelle beruht auf der rechnerischen relativen Leuchtdichte der vorgegebenen Farbcodes, nicht auf aus JPEGs entnommenen Pixeln.

| Kombination | Kontrast, gerundet | Empfehlung |
|---|---:|---|
| `#F2655A` auf Weiß | 3,10:1 | Nicht als normale kleine Linkschrift |
| Weiß auf `#F2655A` | 3,10:1 | Nicht als gewöhnlicher Hauptknopftext |
| `#F2655A` auf `#FDEDEB` | 2,73:1 | Nicht als alleinige Text- oder Zustandskennzeichnung |
| Schwarz auf `#F2655A` | 6,79:1 | Gut lesbar |
| Schwarz auf Weiß | 21:1 | Sehr gut |

[Gedächtnis] Die bekannten WCAG-AA-Richtwerte betragen 4,5:1 für normalen Text und 3:1 für großen Text. Das sind hier sinnvolle Accessibility-Maßstäbe, nicht die Behauptung einer pauschalen App-Store-Ablehnungsregel.

**Ich würde Koralle nicht ersetzen. Ich würde ihre Aufgabe ändern.** Koralle ist die Farbe für Datenpunkte, Flächen, Markierungen und unterstützende Auswahlzustände. Der eigentliche Text bleibt Schwarz oder ausreichend dunkles Grau.

### 4.2 Mittel – für ein hochwertiges Produkt wesentlich

| Nr. | Einwand | Empfehlung |
|---|---|---|
| M1 | Zwei konkurrierende Hauptaktionen | Den schwarzen Periodenknopf und das ständig sichtbare schwarze Plus nicht dauerhaft gleichzeitig hervorheben. |
| M2 | Falsche Priorisierung der Periodenhandlung | Tägliches Eintragen zur Standardaktion machen; Periodenbeginn kontextabhängig hervorheben. |
| M3 | Eingabe ohne eindeutig sichtbares Abbrechen | Beim Bearbeiten von Tageseinträgen einen klaren Weg zum Verwerfen ungespeicherter Änderungen anbieten. |
| M4 | Kalender mit hoher Legendenlast | Nicht sämtliche Ereignisse und Erklärungen immer gleichrangig zeigen. Relevanz nach Ziel und ausgewähltem Datum steuern. |
| M5 | PDF-Bericht als übergroße Hauptaktion | Bericht gut erreichbar lassen, aber dem eigentlichen Erkenntnisgewinn des Verlaufs unterordnen. |
| M6 | Unklare Interaktion bei Temperatur und Symptomen | Editierbare Felder, ausgewählte Chips und reine Anzeigewerte differenzieren. |
| M7 | Unbekannte tatsächliche Trefferflächen | [Gedächtnis] Die bekannte iOS-Empfehlung von ungefähr 44 × 44 Punkten für interaktive Ziele berücksichtigen. Kleine Symbole dürfen größere unsichtbare Trefferflächen besitzen. |
| M8 | Zu kleine Sekundärinformationen | Prognosegrundlage, Einheiten und Einschränkungen nicht wie unwichtige Fußnoten behandeln. |
| M9 | Fehlende Definition „vor der Periode“ | Festlegen, welcher Zeitraum ausgewertet wird, wie fehlende Werte behandelt werden und wann ein Zyklus in die Auswertung eingeht. |
| M10 | Zu wenig Differenzierung nach Nutzerziel | Im Tagebuchmodus keine unnötigen Fruchtbarkeitsinformationen aufdrängen. Im Kinderwunschmodus die tatsächlich relevanten Beobachtungen besser erreichbar machen. |
| M11 | Bericht und sensible Daten | Vor Export eine Vorschau und verständliche Auswahl des enthaltenen Zeitraums und der Kategorien anbieten. |
| M12 | Unvollständige Accessibility der Diagramme | Zusätzlich zu Farbe und Form verständliche Beschriftungen und eine strukturierte VoiceOver-Darstellung vorsehen. |

### 4.3 Niedrig – Feinschliff

| Nr. | Einwand | Empfehlung |
|---|---|---|
| N1 | Uneinheitliche Darstellung von Datumsangaben | Lokalisierte Datumsformate systematisch verwenden, nicht manuell zusammengesetzte Monatskürzel. |
| N2 | Sehr dünne große Ziffern | Etwas kräftigere, weniger modische Zahlengewichte testen. |
| N3 | Viele gleich große Kartenradien | Große Informationsbereiche und kleine Bedienflächen geometrisch differenzieren. |
| N4 | Teilweise unnötige Schlagschatten | Bei ausreichendem Flächenkontrast reduzieren oder entfernen. |
| N5 | Begriff „Ich“ | Funktioniert, aber „Einstellungen“ oder ein passendes Symbol könnte verständlicher sein, wenn kein echtes Profil existiert. |
| N6 | „Bericht für die Frauenärztin“ | „Zyklusbericht (PDF)“ ist kürzer, neutraler und leichter übersetzbar. |
| N7 | Unnötige Meta-Erklärungen | „Tippen zum Ändern“, „sichtbar, weil …“ und ähnliche Hilfstexte möglichst durch verständliche Gestaltung ersetzen. |
| N8 | Unterschiedliche Hauptknopffarben | Schwarz im hellen Modus, Weiß im dunklen Modus grundsätzlich vereinheitlichen. |

### Abschließende Freigabeempfehlung

| Entscheidung | Empfehlung |
|---|---|
| Neuen Designstandard beibehalten? | **Ja.** |
| Wieder stärker in Richtung Flo gestalten? | **Nein.** |
| Weitere komplette A/B-Serien mit anderer Ästhetik produzieren? | **Nein.** |
| Heute a als Grundlage behalten? | **Ja, aber Prognosehierarchie und Hauptaktion ändern.** |
| Eintragen a übernehmen? | **Ja, mit adaptiven Auswahlgruppen.** |
| Kalender b verwerfen? | **Nein, als ergänzende Zyklusansicht erhalten.** |
| Verlauf b übernehmen? | **Ja, mit Beschwerden aus a und präziseren Datenwerten.** |
| Ich a übernehmen? | **Ja, nach technischer Prüfung der Datenschutzaussagen.** |
| Jetzt visuell finalisieren? | **Nein. Zuerst die hohen Einwände und fehlenden Datenzustände lösen.** |

**Mein strengstes Urteil:** Die App braucht keinen weiteren grundlegenden Stilwechsel. Sie braucht jetzt ein belastbares Informationsdesign. Gerade bei einer Zyklus-App entsteht der Eindruck von Premiumqualität nicht durch noch mehr Weißraum, sondern dadurch, dass jede Zahl stimmt, jede Schätzung als solche erkennbar bleibt und jede tägliche Eingabe mühelos funktioniert. Das ist auch die überzeugendste Differenzierung gegenüber einem marktüblichen, emotional inszenierten Zyklus-Tracker.
