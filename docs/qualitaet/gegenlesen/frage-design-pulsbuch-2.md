# Gegenlesen: frage-design-pulsbuch-2

Stand: 2026-12-14 21:38 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-pulsbuch-auftrag-2.md docs/qualitaet/gegenlesen/frage-design-pulsbuch-1.md docs/qualitaet/gegenlesen/eingabe/design-pulsbuch/r2-praxisblatt.jpg docs/qualitaet/gegenlesen/eingabe/design-pulsbuch/r2-quecksilbersaeule.jpg docs/qualitaet/gegenlesen/eingabe/design-pulsbuch/r2-marktfuehrer.jpg docs/qualitaet/gegenlesen/eingabe/design-pulsbuch/r2-grau-1.jpg docs/qualitaet/gegenlesen/eingabe/design-pulsbuch/r2-grau-2.jpg docs/qualitaet/gegenlesen/eingabe/design-pulsbuch/r2-grau-3.jpg docs/qualitaet/gegenlesen/eingabe/design-pulsbuch/r2-grau-4.jpg docs/qualitaet/gegenlesen/eingabe/design-pulsbuch/r2-grau-5.jpg · geschätzte Kosten: 0.58 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Bewertung je Bildschirm und Erledigung der Einwände aus Runde 1

**Die überarbeitete Fassung ist deutlich besser. Die Auswahl der fünf inhaltlichen Bildschirme unterstütze ich vollständig. Bei der Menüleiste und einigen fachlichen Details besteht noch keine vollständige Einigkeit.**

Kennzeichnung für die gesamte Bewertung:

- **[S] Sicher:** auf den eingereichten Bildern sichtbar oder rechnerisch überprüfbar.
- **[V] Verfasserangabe:** laut Stellungnahme umgesetzt, anhand der Bilder nicht unabhängig überprüfbar.
- **[G] Gedächtnis:** Erfahrungswissen, nicht aktuell extern überprüft.
- **[E] Einschätzung:** gestalterisches oder produktstrategisches Urteil, einschließlich sämtlicher Punktvergaben. Kein Nutzertest.

Vergleichsgrundlage ist die neue Marktführer-Nachzeichnung M1–M5, nicht eine unabhängig geprüfte aktuelle SmartBP-Version.

### 1.1 Gewichtete Bewertung

Unveränderte Gewichtung aus Runde 1:

| Kriterium | Gewicht |
|---|---:|
| A – Geschwindigkeit | 25 % |
| B – Lesbarkeit | 20 % |
| C – Vertrauen | 15 % |
| D – Vertrautheit | 10 % |
| E – Eigenständigkeit | 20 % |
| F – Robustheit | 10 % |

Die Menüleiste bewerte ich weiterhin separat, damit die Ergebnisse mit Runde 1 vergleichbar bleiben.

| Bildschirm | A | B | C | D | E | F | Summe R2 | Summe R1 | Änderung |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| P1 – Heute | 5 | 4 | 4 | 4 | 5 | 4 | **4,45** | 4,35 | +0,10 |
| P2 – Eintragen | 4 | 5 | 4 | 5 | 4 | 4 | **4,30** | 4,00 | +0,30 |
| Menüleiste | 5 | 5 | 4 | 5 | 2 | 4 | **4,15** | 4,25 | −0,10 |
| P3 – Verlauf | 4 | 4 | 4 | 5 | 4 | 3 | **4,00** | 3,85 | +0,15 |
| P4 – Bericht | 4 | 4 | 4 | 4 | 5 | 3 | **4,10** | 3,75 | +0,35 |
| P5 – Ich | 5 | 4 | 4 | 5 | 4 | 4 | **4,35** | 4,10 | +0,25 |
| **Mittelwert** | | | | | | | **4,23** | **4,05** | **+0,18** |

Punktvergaben [E], gewichtete Summen und Mittelwerte [S].

**Rechnerische Korrektur zur Stellungnahme:** Der behauptete Gleichstand bei der Startseite ergibt sich aus den mitgeteilten Zahlen nicht. Bei drei gleichgewichteten Bewertern und den angegebenen Mittelwerten der ersten beiden gilt:

| Variante | Rechnung | Ergebnis |
|---|---|---:|
| Messprotokoll | (2 × 4,40 + 4,00) ÷ 3 | **4,27** |
| Messsäule | (2 × 4,05 + 4,35) ÷ 3 | **4,15** |

Das Messprotokoll lag rechnerisch weiterhin vorne. [S] Die Entscheidung für die Messsäule unterstütze ich trotzdem. Sie ist eine begründete gestalterische Entscheidung gegen den rechnerischen Sieger, kein aufgelöster Gleichstand.

### 1.2 P1 – Heute

**4,45/5 – stärkster Bildschirm der Serie.**

Die Startseite hat jetzt eine klare Hierarchie:

1. Letzte Messung.
2. Persönliches Ziel.
3. Heutiger Messplan.
4. Nächste Handlung.

Die Messsäule ist ausreichend zurückgenommen. Anders als in Q1 konkurriert ihre Skala nicht ständig mit den wesentlich wichtigeren Zahlen.

Die beiden Statuszeilen sind gegenüber den früheren eingerahmten Statusfeldern eine deutliche Verbesserung. Die Seite wirkt weniger wie eine Sammlung von Komponenten und mehr wie ein zusammenhängendes Protokoll.

| Einwand aus Runde 1 – Gewicht hoch | Erledigt? | Befund |
|---|---|---|
| Messwerte ohne Interpretation verständlich machen | **Nein** | „Oben“, „Unten“ und „Puls“ sind vorhanden. Allerdings fehlt die Pulseinheit, während `mmHg` unmittelbar unter dem Puls steht. Die Einheitenzuordnung ist noch unnötig missverständlich. [S] |
| Tagesstatus sprachlich und funktional präzisieren | **Ja** | „Morgens – Eingetragen 7:12“ und „Abends – Erinnerung 20:00“ lösen das Problem überzeugend. [S] |
| Zielbereich wirklich persönlich halten | **Ja** | „Ihr eingetragenes Ziel“ ist die richtige Formulierung. Keine Warnfarbe und keine medizinische Bewertung. [S] Voraussetzung bleibt, dass tatsächlich kein Nutzerziel voreingestellt wird. |

**Konkrete Reständerung:**

> Oben 128 mmHg  
> Unten 82 mmHg  
> Puls 64/min  
> Ihr eingetragenes Ziel: unter 135/85

Die Einheiten müssen nicht dieselbe Schriftgröße wie die Messwerte haben. Sie müssen ihnen aber eindeutig zugeordnet sein.

Die Leerfläche über dem Eintragsknopf akzeptiere ich nach eurer Erläuterung. Ich würde sie insbesondere nicht mit Gesundheitstipps, Zusatzstatistiken oder dekorativen Elementen füllen.

### 1.3 P2 – Wert eintragen

**4,30/5 – wesentlich besser und grundsätzlich umsetzungsreif.**

Die aktive Umrandung funktioniert sogar im Graustufenvergleich gut. Einfügemarke, drei unterschiedlich beschriftete Felder, bearbeitbarer Zeitpunkt und getrennte Tageszeitwahl ergeben einen verständlichen Ablauf.

Das ist der Bildschirm, auf dem der Praxisblatt-Stil seine funktionale Qualität besonders deutlich zeigt.

| Einwand aus Runde 1 – Gewicht hoch | Erledigt? | Befund |
|---|---|---|
| Eingabeablauf eindeutig und fehlertolerant machen | **Ja** | Aktives Feld, Einfügemarke, „Weiter“ und Löschfunktion vorhanden. [S] Unvollständige Eingaben werden laut Stellungnahme nicht gespeichert. [V] |
| Zahlenfeld und notwendige Funktionen priorisieren | **Ja** | Großzügige Zahlentasten, sichtbares Abbrechen, klar priorisiertes Speichern. [S] |

**Ein verbleibender Einwand mit Gewicht mittel:** Bei Puls „6“ sieht „Speichern“ vollständig verfügbar aus. Das ist nicht zwingend falsch. Ein aktiver Knopf mit verständlicher Fehlerrückmeldung kann besser sein als ein kommentarlos deaktivierter Knopf.

Entscheidend ist, was nach dem Antippen passiert:

- Fokus bleibt beim problematischen Feld.
- Verständlicher Hinweis unmittelbar am Feld, beispielsweise „Bitte Puls vollständig eingeben.“
- Die anderen Eingaben bleiben erhalten.
- Keine automatische Veränderung des eingegebenen Werts.

Dass die Plausibilitätsprüfung existiert, akzeptiere ich als Verfasserangabe. Die tatsächliche Rückmeldung ist nicht abgebildet.

Außerdem würde ich „Weiter“ beim letzten Eingabefeld nicht unverändert stehen lassen, wenn es dort kein weiteres Feld mehr gibt.

**Warum weiterhin nur A = 4?** Die vollständige Bedienfolge einschließlich Feldwechsel und Korrektur ist in einem statischen Bild nicht nachgewiesen. Für A = 5 möchte ich einen überzeugenden interaktiven Ablauf sehen.

### 1.4 Menüleiste

**4,15/5 – funktional gut, gestalterisch näher am Marktführer als nötig.**

Die neue Menüleiste beseitigt den wichtigsten Bedienfehler der ersten Runde vollständig: Es gibt keine konkurrierenden Eintragsaktionen mehr.

Die Kombination aus Fettschrift und Strich ist auch ohne Farbe verständlich. Die sichtbaren Wortreiter sind deutlich besser lesbar als die Beschriftungen in M.

Ich akzeptiere ausdrücklich, dass vier dauerhaft sichtbare Ziele eine brauchbare Alternative zu meiner ursprünglichen Dreiernavigation sind. Der ursprünglich vorgeschlagene Zugang zu den Einstellungen oben rechts ist nicht die einzig richtige Lösung.

| Einwand aus Runde 1 – Gewicht hoch | Erledigt? | Befund |
|---|---|---|
| Eine einzige eindeutige Eintragsaktion | **Ja** | Kein Mittel-Plus. Kontextabhängige Hauptaktion auf Heute, Verlauf und Bericht. [S] |
| „Ich“ sichtbar und verständlich machen | **Ja** | Dauerhaft sichtbarer vierter Wortreiter statt eines kleinen isolierten Links. Das funktionale Ziel ist erreicht. [S] |

**Aber:** Die korrigierte Marktführer-Nachzeichnung zeigt nun besonders deutlich, wie ähnlich die beiden Navigationssysteme sind.

| Merkmal | Marktführer M | Pulsbuch P |
|---|---|---|
| Erstes Ziel | Heute | Heute |
| Zweites Ziel | Verlauf | Verlauf |
| Mittlere Handlung | Plus | Entfällt |
| Nächstes Ziel | Bericht | Bericht |
| Letztes Ziel | Ich | Ich |
| Aktive Markierung | Strich oberhalb | Strich oberhalb |
| Position | Unterer Bildschirmrand | Unterer Bildschirmrand |

Das ist kein Bedienproblem und für sich genommen auch kein Beleg für eine Kopie. Es ist aber ein Problem für eure **selbst gesetzte Aufbau-Sperrregel**. Dazu unter Aufgabe 2 mehr.

### 1.5 P3 – Verlauf

**4,00/5 – richtige Informationsarchitektur, aber der wichtigste Sonderfall ist weiterhin ungelöst.**

Zunächst die gute Nachricht: Die Daten stimmen jetzt.

| Prüfung | Ergebnis |
|---|---|
| Morgenmessungen | 922/589 geteilt durch 7 → **132/84** |
| Abendmessungen | 743/473 geteilt durch 6 → **124/79** |
| Alle Messungen | 1665/1062 geteilt durch 13 → **128/82** |
| Zeitraum | Dienstag, 8.12. bis Montag, 14.12.2026 |
| Anzahl | 7 morgens + 6 abends = **13** |
| Letzte Messung | 128/82, übereinstimmend mit Heute |

Alle genannten Rechnungen und Kalenderangaben sind korrekt. [S]

Die entfernten Unterstreichungen verbessern die Seite erheblich. Das Auswahlmittel ist klar als Durchschnitt gekennzeichnet.

**Der Stellungnahme widerspreche ich aber in einem konkreten Punkt:** P3 zeigt nicht zwei beschriftete Messzeilen pro Tag. Es zeigt eine Datumszeile und darunter zwei nebeneinanderliegende Messwerte mit Beschriftungen. [S]

Diese Anordnung ist bei normaler Schriftgröße brauchbar. Sie löst aber weder das Platzproblem bei großer Schrift noch den Fall mehrerer Messungen pro Tageszeit.

| Einwand aus Runde 1 – Gewicht hoch | Erledigt? | Befund |
|---|---|---|
| Alle Messungen nachvollziehbar erhalten | **Nein** | Kein sichtbarer Zugang zu Uhrzeit, Puls, Stichworten oder mehreren Messungen derselben Tageszeit. Keine erkennbare Detail- oder Aufklappfunktion. [S] |
| Farbmarkierungen entfernen und Datenkonsistenz herstellen | **Ja** | Unterstreichungen entfernt, Mittelwerte und Wochentage korrekt. [S] |

Hier reicht es nicht, dass die Daten intern gespeichert werden. Der Nutzer muss sie wiederfinden, prüfen und gegebenenfalls korrigieren können.

**Mein konkreter Vorschlag für einen Tag mit mehreren Messungen:**

```text
So 13.12.                                      ›
Morgens    Ø 134/85 · 3 Messungen
Abends       125/80 · 1 Messung
```

Nach dem Antippen:

```text
Morgens · 3 Messungen
07:08     136/86     Puls 64
07:11     134/85     Puls 63
07:14     132/84     Puls 62
```

Beispieldaten, keine medizinische Empfehlung.

Bei nur einer Messung darf die gegenwärtige kompakte Anordnung erhalten bleiben. Ein zusätzlicher Hinweis auf die Detailansicht genügt.

**Wichtig:** Falls Tageszeitmittel angezeigt werden, darf das Gesamtmittel nicht versehentlich als ungewichtetes Mittel dieser Tageszeitmittel berechnet werden. Die verwendete Datenbasis muss in Verlauf und Bericht identisch sein.

### 1.6 P4 – Bericht

**4,10/5 – größte Verbesserung gegenüber Runde 1.**

Der Bildschirm ist jetzt ein tatsächlicher Bericht und nicht bloß eine grafische Idee.

Die nummerierte Achse, die getrennten Referenzlinien, die Legende und die eindeutige Exportaktion lösen den Großteil meiner früheren Kritik.

Besonders gut ist, dass die beiden Durchschnittswerte jetzt untereinander stehen. Das passt besser zum Grundstil als die früheren drei gleichartig formatierten Kennzahlenspalten.

| Einwand aus Runde 1 – Gewicht hoch | Erledigt? | Befund |
|---|---|---|
| Diagramm fachlich und visuell neu ausarbeiten | **Nein** | Wesentlich verbessert. Die Zuordnung der Ziele zu den jeweiligen Messwertenden und die Unterscheidung einzelner Morgen-/Abendmessungen sind aber noch nicht vollständig selbsterklärend. |
| Bericht und Export vertrauenswürdig gestalten | **Ja** | „PDF für die Praxis · Vorschau“ und „CSV exportieren“ sind eindeutig. [S] Die Vorschau vor dem Teilen ist zugesagt. [V] |
| Zeitraum, Datenbasis und Kennzahlen verständlich machen | **Nein** | Zeitraum und Gesamtzahl vorhanden. Die Datenbasis der beiden Teilmittel fehlt. Für 30 und 90 Tage ist kein belastbarer Darstellungszustand gezeigt. [S] |

#### Was am Diagramm noch fehlt

**1. Referenzlinien unmittelbar benennen**

Die jetzige Legende lautet sinngemäß:

> Ihre Ziele 135 und 85

Besser:

> Oberer Zielwert: unter 135  
> Unterer Zielwert: unter 85

Noch besser wäre eine gut lesbare direkte Beschriftung der jeweiligen gestrichelten Linie, sofern sie die Messungen nicht überdeckt.

Das gemeinsame Zielband ist zu Recht verschwunden. Die zwei getrennten Linien sind fachlich die wesentlich bessere Lösung.

**2. Tageszeiten nicht allein durch Füllung unterscheiden**

Die Verwendung gefüllter und ungefüllter Säulen ist durch die Legende jetzt verständlicher. Bei tatsächlich vorhandenen Paaren hilft außerdem deren Position.

Bei einzelnen Messungen – im Beispiel Montag – hängt die Erkennung der Tageszeit aber weiterhin wesentlich von der Füllung ab.

Eine feste Position je Tageszeit, die auch bei fehlender Gegenmessung frei bleibt, und eine zugängliche Einzelwertanzeige würden das absichern. Eine zusätzliche Farbe ist nicht erforderlich.

**3. Zahlenbasis direkt bei den Durchschnittswerten ergänzen**

| Gegenwärtig | Empfohlen |
|---|---|
| Durchschnitt morgens 132/84 | Morgens · 7 Messungen 132/84 |
| Durchschnitt abends 124/79 | Abends · 6 Messungen 124/79 |

Über beiden Zeilen kann einmal „Durchschnitt“ stehen.

Die Angabe ist nicht bloß typografische Verfeinerung. Sie verhindert, dass ein Durchschnitt aus einer einzigen Abendmessung dieselbe Aussagekraft suggeriert wie ein Durchschnitt aus beispielsweise 30 Morgenmessungen.

**4. Lange Zeiträume tatsächlich gestalten**

Bei 90 Tagen und zwei Messungen täglich wären bis zu 180 Messintervalle darzustellen, bei mehreren Einträgen entsprechend mehr. [S]

Das funktioniert auf der gezeigten Diagrammbreite nicht vernünftig.

| Zeitraum | Empfohlene Darstellung [E] |
|---|---|
| 7 Tage | Einzelmessungen wie im aktuellen Entwurf |
| 30 Tage | Tagesmittel oder eine horizontal verschiebbare Einzelwertansicht |
| 90 Tage | Klar beschriftete Wochenmittel mit Zugang zu den Einzelmessungen |

Bei einer Aggregation darf die Legende nicht weiter behaupten, jede Säule stehe für eine einzelne Messung.

Ich verlange keinen neuen Diagrammtyp. Ich verlange eine definierte Darstellung der bereits angebotenen Zeiträume.

### 1.7 P5 – Ich

**4,35/5 – zweitstärkster Bildschirm der Serie.**

Das persönliche Messprofil ist jetzt wesentlich überzeugender als die übliche Sammlung von Einstellungszeilen.

Der Nutzer sieht Ziel, Messzeiten und Erinnerungsstatus, ohne drei Unterseiten öffnen zu müssen. „Abo verwalten oder kündigen“ ist sichtbar und erfreulich unaufdringlich. Die Produktgrenze „Pulsbuch misst keinen Blutdruck“ ist klar.

| Einwand aus Runde 1 – Gewicht hoch | Erledigt? | Befund |
|---|---|---|
| Ärztliche Autorität nicht vortäuschen | **Nein** | „Selbst eingetragen“ ist richtig. „Wie mit der Praxis vereinbart“ unterstellt aber weiterhin eine Vereinbarung, deren Existenz die App nicht kennt. |
| Bearbeitbarkeit und Verständlichkeit verbessern | **Ja** | „Ändern“, Erinnerungsschalter, sichtbare Abo-Verwaltung und erkennbare Detailzeilen lösen den Einwand. [S] |

Das verbleibende Problem ist mit einer einzigen Textänderung lösbar.

**Gegenwärtig:**

> Ihre Messvorgaben  
> selbst eingetragen, wie mit der Praxis vereinbart

**Empfohlen:**

> Ihre Messvorgaben  
> Von Ihnen selbst eingetragen

Beim Bearbeiten kann ergänzend stehen:

> Tragen Sie hier die mit Ihrer Praxis vereinbarten Werte ein.

Das ist ein Hinweis auf die beabsichtigte Verwendung, keine Behauptung über die Herkunft der bereits gespeicherten Werte.

Die Aussage zur lokalen Speicherung ist lesbar. Ob sie technisch vollständig zutrifft, lässt sich aus einem Entwurf nicht beurteilen.

### 1.8 Bilanz der Einwände mit Gewicht hoch

| Bildschirm | Erledigt | Offen |
|---|---:|---:|
| Heute | 2 | 1 |
| Eintragen | 2 | 0 |
| Menüleiste | 2 | 0 |
| Verlauf | 1 | 1 |
| Bericht | 1 | 2 |
| Ich | 1 | 1 |
| **Gesamt** | **9** | **5** |

Von den fünf offenen Einwänden sind zwei kleine Beschriftungskorrekturen, zwei betreffen die Ausarbeitung des Berichts und einer die Informationsarchitektur des Verlaufs.

**Der wichtigste offene Einwand ist die Nachvollziehbarkeit mehrerer Messungen im Verlauf.**

---

## 2. Sperrregeln 1–4 für die Gesamtauswahl im Stil Praxisblatt

### Sperrregel 1 – Mindestens vier von sechs sichtbaren Unterschieden

Verglichen werden jetzt ausdrücklich P und die farblich korrigierte Marktführer-Nachzeichnung M.

| Sichtbares Merkmal | Urteil | Begründung |
|---|---|---|
| Farbwelt | **Anders** | Petrol, Weiß und Senf statt Blau, hellgrauer Kartenfläche und medizinischer Ampelfarben. |
| Schrift | **Anders** | Dokumentennahe Überschriften und markante Messziffern statt durchgängiger Systemschrift. |
| Formen | **Anders** | Flache Protokollflächen, feine Linien und weitgehend rechteckige Bedienelemente statt abgerundeter Karten und farbiger Kopfleisten. |
| Symbole | **Gleich gewertet** | Der Verzicht auf zahlreiche Symbole ist kein hinreichender Beleg für eine eigene Symbolsystematik. |
| Startanordnung | **Anders** | Messsäule mit Tagesplan statt Zusammenfassung, Verlaufskurve und Liste. |
| Wortwahl | **Anders** | „Wert eintragen“, „Ihre Messvorgaben“, „PDF für die Praxis“, „Ihr eingetragenes Ziel“ statt „Messung hinzufügen“, „Grenzwerte“ und stärker technisch beziehungsweise bewertend formulierter Funktionen. |

**Ergebnis: 5/6 – bestanden.**

Selbst wenn man die Wortwahl wegen der identischen Navigationsbegriffe konservativ nicht als Unterschied anerkennt, bleiben vier belastbare sichtbare Unterschiede.

Die Korrektur der Marktführerfarben stärkt hier beide Pulsbuch-Stile.

### Sperrregel 2 – Mindestens drei von sechs Aufbau-Unterschieden je Bildschirm

Unveränderte Kriterien:

- **a:** Hauptelement
- **b:** Anordnung
- **c:** Diagrammart
- **d:** Lage/Form der Hauptknöpfe
- **e:** Gruppierung/Menge
- **f:** Aufteilung der Bildschirme

**A = anders, G = gleich beziehungsweise kein belastbarer Unterschied.**

| Bildschirm | a | b | c | d | e | f | Anders | Ergebnis |
|---|:---:|:---:|:---:|:---:|:---:|:---:|---:|---|
| P1 – Heute | A | A | A | A | A | G | **5/6** | Bestanden |
| P2 – Eintragen | A | A | G | A | A | G | **4/6** | Bestanden |
| Menüleiste | G | G | G | A | A | G | **2/6** | **Nicht bestanden** |
| P3 – Verlauf | A | A | G | A | A | G | **4/6** | Bestanden |
| P4 – Bericht | G | G | A | A | A | G | **3/6** | Bestanden |
| P5 – Ich | A | A | G | A | A | G | **4/6** | Bestanden |

#### Begründung nach Bildschirm

| Bildschirm | Belastbare Aufbau-Unterschiede gegenüber M |
|---|---|
| **Heute** | Einzelmessung statt Kartenübersicht; Messplan statt jüngster Historie; Säule statt Verlaufslinien; Eingabe unten statt oben; Gruppierung nach Tagesaufgabe. |
| **Eintragen** | Zahlenfeld statt Rollenwähler; Werte vor den Eingabemitteln; Speichern unten statt oben; andere Gruppierung von Zeitpunkt, Tageszeit und Zusatzangaben. |
| **Menüleiste** | Kein zentraler Plusknopf, stattdessen kontextabhängige Hauptaktion; vier statt fünf sichtbare Bedienelemente innerhalb der Leiste. |
| **Verlauf** | Tagesprotokoll statt Einzelmessungsliste; Gegenüberstellung von Morgen und Abend; Zeitraum-/Stichwortauswahl und Eintragsaktion; Gruppierung mit Auswahlmittel. |
| **Bericht** | Messintervalle statt Linien; großer PDF-Vorschauknopf und gesonderter CSV-Export; Kennzahlen nach Tageszeit statt Mittel-, Höchst- und Tiefstwert. |
| **Ich** | Messprofil statt Kaufbanner; unmittelbar sichtbare Vorgaben statt ausschließlich weiterführender Menüzeilen; Bearbeitung und Erinnerungsschalter statt primärer Kaufaktion; fachliche Gruppierung. |

#### Warum die Menüleiste diesmal durchfällt

In Runde 1 hatte meine empfohlene Menüvariante drei Hauptbereiche und einen ausgelagerten Einstellungszugang. Die jetzt gewählte Variante ist eine andere Informationsarchitektur.

Die vier Wortziele des Marktführers sind in Pulsbuch vollständig vorhanden, gleich benannt, gleich geordnet und an derselben Bildschirmkante platziert. Auch die aktive Markierung folgt demselben Grundmuster. [S]

Ich rechne das Entfernen des Mittel-Plus bewusst nicht dreimal als eigenständigen Unterschied an.

- **a:** weiterhin dieselben vier Navigationsziele.
- **b:** weiterhin eine horizontale Leiste am unteren Rand in derselben Reihenfolge.
- **c:** kein Diagramm.
- **d:** andere Behandlung der Eintragsaktion.
- **e:** andere Menge und Trennung von Navigation und Handlung.
- **f:** weiterhin dieselben vier dauerhaften Hauptbereiche.

**Daraus ergeben sich streng 2/6.**

Man könnte beim Kriterium Anordnung großzügiger argumentieren und das Verschwinden der mittleren Aussparung als dritten Unterschied zählen. Das halte ich für eine zu bequeme Auslegung eurer Sperrregel.

Wichtige Unterscheidung:

- Bewertet ihr nur die fünf tatsächlich abgebildeten Inhaltsbildschirme, bestehen **5 von 5**.
- Bewertet ihr wie in Runde 1 die Menüleiste als eigenständige sechste Auswahlentscheidung, bestehen **5 von 6**.

Da Kontinuität zu Runde 1 verlangt wurde, lege ich die zweite Auslegung zugrunde.

**P4 bleibt unabhängig davon der knappste bestandene Inhaltsbildschirm.** Der Abstand ergibt sich aus Diagrammart, Exportaktion und fachlicher Gruppierung. Alle drei sollten erhalten bleiben.

### Sperrregel 3 – Geschwindigkeit A mindestens 4

| Bildschirm | A | Ergebnis |
|---|---:|---|
| Heute | 5 | Bestanden |
| Eintragen | 4 | Bestanden |
| Menüleiste | 5 | Bestanden |
| Verlauf | 4 | Bestanden |
| Bericht | 4 | Bestanden |
| Ich | 5 | Bestanden |

**Ergebnis: 6/6 – bestanden.**

Die Navigation ist ein gutes Beispiel dafür, dass eine Lösung bei Geschwindigkeit ausgezeichnet abschneiden und gleichzeitig eure eigenständige Aufbauprüfung verfehlen kann.

Ich sehe keinen Grund, die Geschwindigkeit zugunsten gestalterischer Originalität zu verschlechtern.

### Sperrregel 4 – Kein KI-Look

**Bestanden, deutlicher als in Runde 1.**

Meine Einschätzung zur Gesamtheit lautet weiterhin: **Agenturentwurf.** [E]

Diesmal wirkt er erheblich näher an einem zusammenhängenden Designsystem.

| Gestaltungsmuster | Befund R2 | Bewertung |
|---|---|---|
| Schwebende Schattenkarten | Nicht prägend | Unproblematisch |
| Gleichartige 2×2-Funktionskacheln | Nicht vorhanden | Unproblematisch |
| Dekorative Symbolkreise | Nicht vorhanden | Unproblematisch |
| Fortschrittsringe und Gesundheitsbewertungen | Nicht vorhanden | Unproblematisch |
| Austauschbare Begrüßungs- und Motivationstexte | Nicht vorhanden | Unproblematisch |
| Wiederkehrende breite Hauptknöpfe | Vorhanden | Funktional begründet |
| Wiederkehrende kleine Filterknöpfe | Vorhanden | Leichte Schablonenwirkung |
| Dokumentennahe eigene Typografie | Durchgehend vorhanden | Starker Identitätsträger |
| Fachlich begründete Messdarstellung | Durchgehend vorhanden | Starker Identitätsträger |
| Unterschiedliche Seitenkompositionen | Klar erkennbar | Positiv |

Der stärkste Fortschritt besteht darin, dass die fünf Bildschirme jetzt tatsächlich wie verschiedene Seiten **desselben Produkts** aussehen, ohne dass jede Seite aus denselben drei Karten zusammengesetzt ist.

Die großen freien Flächen sind für mich nach der Erläuterung kein KI-Indiz mehr. Ein am unteren Rand fixierter Hauptknopf und unterschiedlich lange scrollbare Inhalte sind ein nachvollziehbares Layoutkonzept.

Allerdings ist die tatsächliche Robustheit bei großen Schriftgrößen, kleinen Geräten und langen Übersetzungen noch nicht bewiesen. [G] Gerade bei individuell gestalteten Navigations- und Eingabeelementen würde ich das nicht allein aus der vorgesehenen Scrollbarkeit ableiten.

### Gesamtergebnis der Sperrregeln

| Sperrregel | Ergebnis |
|---|---|
| 1 – Sichtbar mindestens 4/6 | **Bestanden: 5/6** |
| 2 – Aufbau mindestens 3/6 je Bildschirm | **Nicht vollständig bestanden: Menüleiste 2/6** |
| 3 – Geschwindigkeit mindestens 4 | **Bestanden: 6/6** |
| 4 – Kein KI-Look | **Bestanden** |

Die Gesamtauswahl ist damit nach eurer bisherigen strengen Prüflogik noch nicht vollständig freigegeben.

Diese Sperrregeln sind interne Auswahlkriterien. Weder ihr Bestehen noch ihr Verfehlen ist gleichbedeutend mit einer App-Store-Entscheidung oder einer rechtlichen Bewertung.

---

## 3. Graustufen-Paare: dieselbe App, Kopie oder klar andere App?

Ich bewerte hier ausschließlich den visuellen Gesamteindruck der eingereichten Graustufenpaare. Die Urteile sind Einschätzungen [E], keine empirisch gemessenen Verwechslungswahrscheinlichkeiten.

| Paar | Urteil | Sicherheit | Ausschlaggebender Eindruck |
|---|---|---|---|
| r2-grau-1 – Heute | **Klar andere App** | Sehr hoch | Messsäule und gestapelte Messzahlen mit Tagesplan statt Karten, Kurven und Historie. |
| r2-grau-2 – Eintragen | **Klar andere App** | Sehr hoch | Vollständig andere Eingabemechanik und damit fundamental andere Bildkomposition. |
| r2-grau-3 – Verlauf | **Klar andere App** | Hoch | Fachlich gruppiertes Tagesprotokoll mit Morgen-/Abendvergleich statt fortlaufender Einzelmessungsliste. |
| r2-grau-4 – Bericht | **Klar andere App** | Mittel bis hoch | Vergleichbare Grundabfolge, aber deutlich andere Diagrammtechnik, Informationsdichte und Exporthandlung. |
| r2-grau-5 – Ich | **Klar andere App** | Hoch | Sichtbares persönliches Messprofil statt vorgeschaltetem Verkaufsbanner und Symbolmenü. |

**Gesamturteil: fünfmal klar andere App.**

Kein Paar würde ich als Kopie einstufen. Auch keines als bloßen Farb- oder Versionswechsel innerhalb derselben App.

### Was in Graustufen besonders gut funktioniert

**P1:** Die Identität hängt nicht von Petrol oder Senf ab. Messsäule, Ziffern und Statuszeilen reichen aus.

**P2:** Der aktive Feldrahmen und die Einfügemarke bleiben verständlich. Die Buchstaben- und Ziffernhierarchie trägt die Seite.

**P3:** Die Morgen-Abend-Struktur ist ohne farbliche Bewertungsmarkierungen erheblich sauberer als in Runde 1.

**P4:** Das Diagramm bleibt auch ohne Farbunterscheidung grundsätzlich lesbar. Die gestrichelten Referenzen sind gegenüber einem farbigen Band ein echter Fortschritt.

**P5:** Die Priorisierung des persönlichen Messprofils ist bereits an der Silhouette erkennbar.

### Was in Graustufen weiterhin auffällt

Die größte verbleibende Familienähnlichkeit zwischen M und X ist tatsächlich die Menüleiste. Besonders deutlich wird das bei r2-grau-3 und r2-grau-4: dieselben vier Wörter, dieselbe Reihenfolge und derselbe Strich über dem aktiven Wort.

Das reicht nicht aus, um den Gesamteindruck der Inhaltsseiten zu einer Kopie zu machen.

**Kein Widerspruch zu Aufgabe 2:** Eine App kann insgesamt unverwechselbar wirken und trotzdem einen einzelnen sehr ähnlich aufgebauten Bestandteil besitzen.

Die zweithöchste Nähe besteht weiterhin beim Bericht. Zeitraumwahl oben, Diagramm in der Mitte, Kennzahlen darunter sind allerdings auch eine naheliegende fachliche Reihenfolge. Ich würde sie nicht allein zur Abgrenzung künstlich verändern.

---

## 4. Grundstil endgültig: Praxisblatt oder Quecksilbersäule?

# Praxisblatt.

**Meine Entscheidung bleibt bestehen. Meine frühere Begründung zur farblichen Nähe von Quecksilbersäule zu SmartBP ziehe ich ausdrücklich zurück.**

Die Aussage beruhte auf der damals falsch eingefärbten Vergleichsgrundlage. Gegenüber dem jetzt gezeigten blauen Marktführer mit Ampelfarben sind sowohl Petrol/Senf als auch Violett/Orange ausreichend eigenständig.

Das macht die Entscheidung zwischen P und Q enger, ändert aber nicht den Sieger.

### Direkter Vergleich

| Kriterium | Praxisblatt P | Quecksilbersäule Q | Vorteil |
|---|---|---|---|
| Erkennbarkeit der Marke | Sehr hoch | Sehr hoch | Gleichstand |
| Abstand zum gezeigten Marktführer | Hoch | Hoch | Gleichstand |
| Lesbarkeit der Hauptmesswerte | Sehr gut | Sehr gut | Gleichstand |
| Hierarchie zwischen Messwert und Bedienung | Ruhig, klar abgestuft | Mehr konkurrierende kräftige Elemente | **P** |
| Technische Präzisionsanmutung | Gut | Sehr ausgeprägt | **Q** |
| Vertrauenswürdige Dokumentenanmutung | Sehr ausgeprägt | Gut | **P** |
| Lesbarkeit längerer Texte | Gut | Gut | Gleichstand |
| Eignung für tägliche wiederholte Nutzung | Ruhig und zurückhaltend | Markanter, visuell anstrengender | **P** |
| Übertragbarkeit auf Praxis-PDF | Sehr gut | Gut | **P** |
| Eignung für zurückhaltende Abo-Kommunikation | Sehr gut | Gut | **P** |
| Kraft und Auffälligkeit einzelner Screenshots | Gut | Sehr gut | **Q** |

Alle Wertungen [E].

### Vergleich nach Bildschirm

| Bildschirm | Sieger | Begründung |
|---|---|---|
| Heute | **P1** | Die reduzierte Skala lässt die Zahlen führen. Q1 besitzt zu viele feine Teilstriche für den tatsächlichen Nutzen. |
| Eintragen | **P2 knapp** | Die aktive Feldumrandung hebt sich besser von den beiden inaktiven Feldern ab. Q2 wirkt dafür etwas technischer und unmittelbarer. |
| Verlauf | **P3** | Die feinere Rahmung und leichtere Trennung der Elemente unterstützen das Lesen einer Tabelle. |
| Bericht | **P4** | Ein sachlicherer Übergang zwischen Diagramm, Durchschnittswerten und Praxisexport. Q4 ist ebenfalls überzeugend. |
| Ich | **P5 deutlich** | Q5 wirkt durch den kräftigen schwarzen Rahmen und die schweren Überschriften unnötig streng. P5 ordnet die Informationen besser. |

### Was Quecksilbersäule besser macht

Ich möchte Q nicht künstlich abwerten, nur weil ich bereits in Runde 1 Praxisblatt empfohlen habe.

Q besitzt drei echte Stärken:

- Die kondensierten Überschriften sind sehr markant.
- Die kräftigen Konturen und das Violett erzeugen eine technische Präzisionsanmutung.
- Der Gesamteindruck ist auf den ersten Blick energischer und möglicherweise in einer Reihe kleiner Store-Screenshots auffälliger. [E]

Für eine App, deren Hauptversprechen die Verbindung mit einem Messgerät, die Live-Messung oder eine umfangreiche technische Auswertung wäre, könnte ich Q bevorzugen.

Pulsbuch verspricht aber vor allem **ein zuverlässiges persönliches Blutdrucktagebuch**. Dafür ist die Dokumentenanmutung wichtiger als die Messgeräteanmutung.

### Warum Praxisblatt jetzt überzeugender ist als in Runde 1

Die Kombination der Schriften löst den ursprünglichen Zielkonflikt besonders gut:

- Dokumentennahe Überschriften schaffen Wiedererkennung.
- Die kräftigen Messziffern schaffen Präzision.
- Die proportionale Schrift für Erklärungen und Knöpfe schafft Platz und Lesbarkeit.

Damit hat Praxisblatt einen wesentlichen Vorteil von Quecksilbersäule übernommen, ohne dessen gesamte visuelle Schwere zu übernehmen.

Auch die Beschränkung von Senf auf Hauptaktionen ist richtig. Die Farbe hat jetzt eine stabile funktionale Bedeutung: **Hier führe ich die wichtigste Handlung dieser Seite aus.** Sie konkurriert nicht mehr mit einer vermeintlichen Bewertung von Blutdruckwerten.

### Produkt- und Aboperspektive

Für eine Abo-App würde ich nicht automatisch den Stil mit der größten kurzfristigen Auffälligkeit wählen.

Pulsbuch muss dem Nutzer dauerhaft vermitteln, dass seine Aufzeichnungen sorgfältig behandelt werden und dass der Export für die Praxis verlässlich ist. Ein sachliches Protokoll unterstützt dieses Versprechen besser als eine Oberfläche, die bei jedem Öffnen technische Intensität erzeugt. [E]

Das ist eine Produktthese, keine belegte Aussage über höhere Conversion oder geringere Kündigungsraten.

**Endgültige Stilentscheidung: Praxisblatt in der jetzt vorliegenden typografischen Kombination. Keine weitere Stilrunde und keine zusätzliche Vermischung mit Q.**

---

## 5. Urteil: Sind wir einig?

**Bei der gestalterischen Richtung ja. Bei der vollständigen Freigabe nach euren eigenen Kriterien nein.**

| Entscheidung | Einigkeit? | Endgültige Empfehlung |
|---|---|---|
| Heute | **Ja** | Messsäule und Tagesplan |
| Eintragen | **Ja** | Direkte Zahlenfelder mit Zahlentasten |
| Menüleiste | **Nein, hinsichtlich Sperrregel 2** | Drei Hauptreiter und separater Einstellungszugang |
| Verlauf | **Ja** | Morgen-/Abendprotokoll |
| Bericht | **Ja** | Messbereichsdiagramm mit vorgeschalteter PDF-Vorschau |
| Ich | **Ja** | Persönliche Messvorgaben zuerst |
| Grundstil | **Ja** | Praxisblatt |
| Typografiekombination | **Ja** | Dokumentennahe Überschriften, kräftige Messziffern, proportionaler Bedien- und Fließtext |
| Farbverwendung | **Ja** | Senf für Hauptaktionen, keine farbliche Bewertung der Messwerte |

### Genau diese Änderungen fehlen noch

Ich würde keine weiteren Gestaltungsvarianten entwickeln lassen. Es fehlen sechs klar begrenzte Änderungen beziehungsweise Festlegungen.

| Nr. | Bildschirm | Gewicht | Verbindliche Änderung für meine Zustimmung |
|---|---|---|---|
| **1** | Heute | Hoch | `mmHg` eindeutig den beiden Blutdruckwerten zuordnen; Puls mit `/min` beschriften. |
| **2** | Menüleiste | Sperrregel | Unten **Heute · Verlauf · Bericht**. Dauerhaft erreichbarer, ausreichend großer Zugang „Einstellungen“ oben rechts auf den Hauptseiten. P5 als Inhalt beibehalten. Keine zusätzliche Eintragsaktion. |
| **3** | Verlauf | Hoch | Erkennbaren Zugang zu Einzelmessungen schaffen. Mehrfachmessungen mit Anzahl kennzeichnen; gegebenenfalls Mittel ausdrücklich als Mittel ausweisen. Uhrzeit, Puls, Stichworte und Einzelwerte zugänglich machen. |
| **4** | Bericht | Hoch | Beide Zielreferenzen ausdrücklich dem oberen beziehungsweise unteren Wert zuordnen. Tageszeiten auch bei fehlender Gegenmessung eindeutig erkennbar halten. |
| **5** | Bericht | Hoch | Anzahl neben beiden Tageszeitmitteln ergänzen. Verbindliche, fachlich korrekt beschriftete Darstellung für 30 und 90 Tage festlegen. |
| **6** | Ich | Hoch | Beschreibung auf „Von Ihnen selbst eingetragen“ verkürzen. Hinweis auf Vereinbarung mit der Praxis in den Bearbeitungsdialog verschieben. |

### Zur einzigen verbleibenden Auswahlabweichung: Menüleiste

Wären eure Aufbau-Sperrregeln nicht Bestandteil des Auftrags, könnte ich mit den vier Wortreitern leben. Die Bedienbarkeit ist gut.

Ich würde aber nicht versuchen, durch großzügigere Zählung nachträglich ein Bestehen zu konstruieren.

Mit drei Hauptreitern und dem separaten Einstellungszugang ergäbe sich folgende konservative Neubewertung:

| Aufbaukriterium | Unterschied gegenüber M |
|---|---|
| a – Hauptelement | Gleich gewertet |
| b – Anordnung | Anders: Einstellungen außerhalb der unteren Leiste |
| c – Diagrammart | Gleich gewertet |
| d – Hauptknöpfe | Anders: kontextbezogene Handlung statt Mittel-Plus |
| e – Gruppierung/Menge | Anders: drei statt fünf gleichrangig dargestellte Bedienelemente |
| f – Bildschirmaufteilung | Anders: drei Hauptbereiche, Einstellungen als nachgeordneter Bereich |
| **Ergebnis** | **4/6 – bestanden** |

Das ist eine begründete strukturelle Abweichung und keine dekorative Verrenkung.

### Was ich ausdrücklich nicht mehr ändern würde

- Keine Rückkehr zum Messprotokoll als Startseite.
- Keine Rückkehr zur Dokumentvorschau als primärem Berichtsbildschirm.
- Keine zusätzlichen Schattenkarten, Symbole oder Illustrationen.
- Kein künstliches Auffüllen der freien Flächen.
- Keine medizinischen Ampelfarben.
- Keine weitere Suche nach einer spektakuläreren Schrift.
- Keine stärkere Hervorhebung des Abonnements auf „Ich“.
- Keine weitere Grundstil-Abstimmung.

**Mein abschließendes Urteil:** Die grundlegende Designentscheidung ist gefallen. Praxisblatt ist überzeugend, eigenständig und für das Produkt richtig. Die verbleibenden Arbeiten sind keine Suche nach einer besseren gestalterischen Idee mehr, sondern eine begrenzte fachliche und strukturelle Nachbesserung.

Nach den sechs genannten Änderungen würde ich die Design-Abstimmung abschließen. Eine Produktionsfreigabe hinsichtlich tatsächlicher Eingabefehler, großer Schrift, Übersetzungen und Exportverhalten ist davon getrennt zu prüfen.
